# scripts/uninstall.ps1
# Uninstaller for MyOverlay
# Supports running locally from release folder, extracted zip, or via 1-line PowerShell web command.

[CmdletBinding()]
param(
    [switch]$CleanAppData = $false,
    [string]$TargetUser = ""
)

# 0. Check & Self-elevate to Administrator (required to remove C:\Windows\MyOverlay and Scheduled Task)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Elevating privileges to Administrator to remove C:\Windows\MyOverlay..." -ForegroundColor Yellow
    $currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name

    if (-not [string]::IsNullOrWhiteSpace($PSCommandPath) -and (Test-Path $PSCommandPath)) {
        $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -TargetUser `"$currentUser`""
        if ($CleanAppData) { $argList += " -CleanAppData" }
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argList
    } else {
        # Running via web 1-liner (irm ... | iex)
        $tempScript = Join-Path $env:TEMP "uninstall_myoverlay.ps1"
        $scriptUrl = "https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/uninstall.ps1"
        try {
            (New-Object System.Net.WebClient).DownloadFile($scriptUrl, $tempScript)
        } catch {
            Invoke-WebRequest -Uri $scriptUrl -OutFile $tempScript -UseBasicParsing
        }
        $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$tempScript`" -TargetUser `"$currentUser`""
        if ($CleanAppData) { $argList += " -CleanAppData" }
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argList
    }
    exit
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Runtime Broker Uninstallation         " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Stop scheduled tasks first (prevents svchost respawn) then stop running processes
Write-Host "`n[1/4] Stopping processes..." -ForegroundColor Yellow

foreach ($t in @("WindowsRuntimeBroker", "RuntimeBroker", "MyOverlay")) {
    try { Stop-ScheduledTask -TaskName $t -ErrorAction SilentlyContinue } catch { }
}

# Hardened builds run with a restrictive DACL (TERMINATE/QUERY_LIMITED/SYNCHRONIZE
# only), so Stop-Process is denied. Terminate through the granted mask instead.
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class UninstallerProcessTool {
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr OpenProcess(uint dwDesiredAccess, bool bInheritHandle, int dwProcessId);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool TerminateProcess(IntPtr hProcess, uint uExitCode);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool CloseHandle(IntPtr hObject);
}
"@

function Stop-OverlayPid {
    param([Parameter(Mandatory = $true)][int]$OverlayPid)
    # 0x0001 | 0x1000 | 0x100000
    $handle = [UninstallerProcessTool]::OpenProcess(0x101001, $false, $OverlayPid)
    if ($handle -eq [IntPtr]::Zero) { return $false }
    $terminated = [UninstallerProcessTool]::TerminateProcess($handle, 1)
    [void][UninstallerProcessTool]::CloseHandle($handle)
    return $terminated
}

$legacyTargets = @(
    (Join-Path $env:LOCALAPPDATA "Programs\MyOverlay\MyOverlay.exe"),
    "C:\Windows\MyOverlay\MyOverlay.exe"
)

# Identification of OUR instances vs the genuine system broker:
# the genuine broker ALWAYS carries C:\Windows\System32\RuntimeBroker.exe in
# Win32_Process.ExecutablePath, while our hardened builds read back EMPTY there
# (PEB masquerade signature) - so an empty path can only ever be ours.
# (Get-Process .Path also returns an empty string - no throw - on hardened
# builds, which is why path-string matching silently missed them.)
$deployTarget = "C:\Windows\RuntimeBroker\RuntimeBroker.exe"

$overlayCandidates = Get-CimInstance Win32_Process -Filter "Name='RuntimeBroker.exe' OR Name='MyOverlay.exe'"
foreach ($wp in $overlayCandidates) {
    $isOverlayInstance = $false
    if ($wp.Name -ieq "MyOverlay.exe") {
        # Legacy build name - always ours.
        $isOverlayInstance = $true
    }
    elseif ($wp.ExecutablePath -and
            ($wp.ExecutablePath -ieq $deployTarget -or $legacyTargets -contains $wp.ExecutablePath)) {
        # Path-matched ours (unhardened or pre-masquerade builds).
        $isOverlayInstance = $true
    }
    elseif (-not $wp.ExecutablePath) {
        # Empty ExecutablePath = PEB-masqueraded hardened build. The genuine
        # system broker always has a real System32 path, so this is unambiguous.
        $isOverlayInstance = $true
    }
    # Everything else (real System32 path) is the genuine broker - never touch it.

    if ($isOverlayInstance) {
        if (-not (Stop-OverlayPid -OverlayPid $wp.ProcessId)) {
            try { Stop-Process -Id $wp.ProcessId -Force -ErrorAction SilentlyContinue } catch { }
        }
        Write-Host "      Stopped overlay instance (pid $($wp.ProcessId))." -ForegroundColor Gray
    }
}
Start-Sleep -Milliseconds 600

# 2. Unregister Scheduled Tasks
Write-Host "[2/4] Removing Scheduled Tasks..." -ForegroundColor Yellow
try {
    Unregister-ScheduledTask -TaskName "WindowsRuntimeBroker" -Confirm:$false -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName "MyOverlay" -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "      Scheduled tasks removed." -ForegroundColor Green
} catch {
    # Non-critical
}

# 3. Remove Windows Defender exclusions
$targetDirs = @("C:\Windows\RuntimeBroker", "C:\Windows\MyOverlay")
Write-Host "[3/4] Removing Defender exclusions..." -ForegroundColor Yellow
foreach ($td in $targetDirs) {
    try {
        Remove-MpPreference -ExclusionPath $td -ErrorAction SilentlyContinue
    } catch { }
}

# 4. Remove installation files & shortcuts
Write-Host "[4/4] Removing installation files..." -ForegroundColor Yellow
$candidateDirs = @(
    "C:\Windows\RuntimeBroker",
    "C:\Windows\MyOverlay",
    (Join-Path $env:LOCALAPPDATA "Programs\MyOverlay")
)

foreach ($dir in $candidateDirs) {
    if (Test-Path $dir) {
        $removed = $false
        for ($rmAttempt = 0; $rmAttempt -lt 5; $rmAttempt++) {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
            if (-not (Test-Path $dir)) {
                $removed = $true
                break
            }
            Start-Sleep -Milliseconds 400
        }
        if ($removed) {
            Write-Host "      Removed $dir" -ForegroundColor Green
        } else {
            Write-Warning "Could not completely remove $dir (restart Windows and re-run if files remain locked)."
        }
    }
}

# Bundle extraction residue: single-file release builds extract runtime deps under
# %TEMP%\.net\RuntimeBroker (Hidden+System attrs). Every overlay instance is
# terminated above, so no file locks remain; clear the residue for a clean slate.
$bundleResidue = Join-Path $env:TEMP ".net\RuntimeBroker"
if (Test-Path $bundleResidue) {
    Remove-Item -Path $bundleResidue -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "      Cleared bundle extraction residue ($bundleResidue)" -ForegroundColor Gray
}

$startupFolder = [Environment]::GetFolderPath("Startup")
$shortcutPath = Join-Path $startupFolder "MyOverlay.lnk"
if (Test-Path $shortcutPath) {
    Remove-Item -Path $shortcutPath -Force -ErrorAction SilentlyContinue
}

if ($CleanAppData) {
    Write-Host "`nCleaning user settings and DPAPI keys..." -ForegroundColor Yellow
    $appDataDirs = @(
        (Join-Path $env:LOCALAPPDATA "Microsoft\RuntimeBroker"),
        (Join-Path $env:LOCALAPPDATA "MyOverlay")
    )
    foreach ($ad in $appDataDirs) {
        if (Test-Path $ad) {
            Remove-Item -Path $ad -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "      Removed user data at $ad" -ForegroundColor Green
        }
    }
} else {
    Write-Host "`nNote: Encrypted API keys and preferences preserved." -ForegroundColor Gray
    Write-Host "To remove settings completely, run: powershell -File scripts/uninstall.ps1 -CleanAppData" -ForegroundColor Gray
}

Write-Host "`n========================================================" -ForegroundColor Green
Write-Host "  Uninstallation Complete.                              " -ForegroundColor Green
Write-Host "========================================================" -ForegroundColor Green
Start-Sleep -Seconds 2
