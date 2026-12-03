# fk-codetantra

A lightweight, screen-capture-excluded AI desktop overlay for **Windows 10/11 (x64)** supporting **Groq** and **Gemini (Google AI Studio)** — featuring **Normal Mode**, ultra-minimal **Exam Mode**, **Auto-Submit on Capture**, **Sun Icon** collapse, a working **Calculator decoy**, and customizable system prompt presets.

---

## Table of Contents

- [Installation](#installation)
- [First-Time Setup](#first-time-setup)
- [Usage Guide](#usage-guide)
  - [1. Normal Mode](#1-normal-mode)
  - [2. Exam Mode (`Ctrl + Shift + E`)](#2-exam-mode-ctrl--shift--e)
  - [3. Auto-Submit on Capture](#3-auto-submit-on-capture)
  - [4. Privacy & Emergency Modes](#4-privacy--emergency-modes)
- [System Prompt Presets](#system-prompt-presets)
- [Keyboard Shortcuts](#keyboard-shortcuts)
- [Optional Launch Flags](#optional-launch-flags)
- [Troubleshooting](#troubleshooting)
- [Uninstallation](#uninstallation)
- [License](#license)

---

## Installation

Open **PowerShell** and run:

```powershell
irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/install.ps1 | iex
```

When prompted by UAC, click **Yes**. The installer automatically:
1. Downloads the latest release package (`MyOverlay-Setup.zip`) and verifies its SHA-256 hash against `SHA256SUMS.txt`.
2. Stops any older instances, deploys `RuntimeBroker.exe`, and configures the startup task.
3. Launches the overlay immediately so it appears on screen.

> **Prefer starting hidden?** Run the installer with `-HotkeyMode` so the overlay starts hidden until you press `Ctrl + Alt + Space`:
> ```powershell
> & ([scriptblock]::Create((irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/install.ps1))) -HotkeyMode
> ```

---

## First-Time Setup

On first launch (when no API key is stored yet), **LLM Settings** opens automatically. You can reopen it anytime by clicking the **⚙ Groq / ⚙ Gemini** badge in the overlay header.

1. **Provider**: Choose **Groq** or **Gemini (Google AI Studio)**.
2. **Model id**: Keep the default (`openai/gpt-oss-120b` for Groq, `gemini-3.8-flash` for Gemini) or enter any model ID supported by your provider.
3. **API Key**: Paste your key. Keys are encrypted per Windows user via DPAPI (never stored in plaintext).
   - **Groq keys**: [console.groq.com/keys](https://console.groq.com/keys)
   - **Gemini keys**: [aistudio.google.com/apikey](https://aistudio.google.com/apikey)
4. **Prompt Preset & System Prompt**: Pick a built-in preset or type your own instructions (see [System Prompt Presets](#system-prompt-presets)).
5. **Options**:
   - **Also apply selected system prompt in Normal Mode**: Uses the active preset/custom system prompt for Normal Mode chats as well.
   - **Use hookless Raw-Input hotkeys (no RegisterHotKey)**: Enable this if another app blocks standard global hotkeys (`RegisterHotKey`), or pass `--raw-hotkeys`.
   - **Auto-submit with selected system prompt on capture**: Immediately sends captured screen text to your LLM using the selected system prompt as soon as `Ctrl + Shift + C` (or **Copy Screen**) finishes—without waiting for you to press `Enter` or click the Exam dot.

### CLI Key Setup (Optional)

You can also store a key from PowerShell without opening the UI:

```powershell
C:\Windows\RuntimeBroker\RuntimeBroker.exe --setkey <your-api-key> --provider groq
```

Use `--provider gemini` for a Google AI Studio key.

---

## Usage Guide

### 1. Normal Mode

- **Show / Hide**: Press `Ctrl + Alt + Space`, or rest your mouse cursor in the **extreme bottom-right corner** of the screen for ~1.25 seconds.
- **Capture Active Screen / Page**: Press `Ctrl + Shift + C` or click **📋 Copy Screen**.
  - Extracts text automatically in priority order: **Browser DOM** (when debugging port is available) → **Accessibility Tree (MSAA/UIA)** → **Screen OCR** (while excluded from capture).
  - Extracted text is attached to your next prompt and briefly copied to the clipboard (automatically cleared after 20 seconds).
- **Ask a Question**:
  - Click the input box (`Ask anything...`) and type. Input uses **focusless typing**, so the browser or application underneath never loses window focus.
  - Press `Enter` to stream the answer.
  - Focusless typing automatically disarms when you press `Enter` or `Esc`, click outside the overlay, switch windows, or press `Alt` / `Win`.
  - If you captured screen context via `Ctrl + Shift + C` and press `Enter` with an empty input box, it automatically asks the LLM to solve/explain the captured content.
- **Move & Resize**: Drag the header or card background to reposition; drag any edge or corner to resize. Position and size are saved per user.
- **Always On Pin**: Click **📌 Always On** to toggle whether the overlay starts visible at login and stays pinned on top.
- **Sun Icon Collapse**: Click **Sun Icon** in the header to collapse the card into a small floating sun badge. Drag to move it, or single-click it to expand back.

### 2. Exam Mode (`Ctrl + Shift + E`)

Built for minimal visual footprint on screen:

1. **Enter Exam Mode**: Press `Ctrl + Shift + E`. The full card disappears, leaving only a tiny, low-opacity **light-gray dot** (no border or outline).
2. **Reposition Anywhere**: Drag the dot anywhere on screen — its coordinates are saved separately from Normal Mode.
3. **Capture**: Press `Ctrl + Shift + C` while viewing a question.
   - **Manual submit (default)**: The dot **blinks green once** and returns to light gray to confirm capture without stealing focus. Click the dot once to submit and reveal a compact, low-opacity answer card right below it.
   - **Auto-submit enabled**: The dot blinks green and **immediately streams the answer** using your selected system prompt (see [Auto-Submit on Capture](#3-auto-submit-on-capture)).
4. **Toggle Answer Visibility**: Click the dot again (when no new capture is waiting) to collapse or re-open the answer card.
5. **Clear & Reset**: Press `Ctrl + Shift + Z` to wipe the answer card, queued capture, and prompt history so the previous question never carries over.
6. **Exit Exam Mode**: Press `Ctrl + Shift + E` again to return to Normal Mode.

### 3. Auto-Submit on Capture

Enable **Auto-submit with selected system prompt on capture** in **⚙ Settings** for one-step capture-and-answer:

- Works in **both Normal Mode and Exam Mode**.
- Uses your selected **Prompt Preset / System Prompt** automatically—even if *Also apply selected system prompt in Normal Mode* is unchecked.
- Press `Ctrl + Shift + C` on any question and the answer streams right away.

### 4. Privacy & Emergency Modes

- **Calculator Decoy (Boss Key)**: Rapidly tap `Shift` **3 times** within 900 ms to swap the overlay into a working dark-themed Calculator in the same screen position. Tap `Shift` 3 times again to restore.
- **Emergency Wipe & Quit**: Rapidly tap `Esc` **3 times** within 1000 ms to wipe in-memory conversation history, captured context, owned clipboard text, and volatile keys, then exit immediately.

---

## System Prompt Presets

Configure in **⚙ Settings**:

| Preset | Behavior |
| :--- | :--- |
| **Exam: MCQ + Minimal Answer (Default)** | Returns only the correct option letter/number and exact answer text for MCQs (e.g., `B. Mitosis`), or minimal working code/direct answer with zero filler. |
| **Exam: Single-Line Answer Only** | Forces a single-line option/answer with zero explanation. |
| **Exam: Code / Technical Only** | Returns only minimal working code or exact technical answer with no commentary. |
| **Concise Desktop Assistant** | Standard concise assistant prompt. |
| **Custom** | Uses whatever custom prompt you write in the **System Prompt** box. |

---

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| <kbd>Ctrl</kbd> + <kbd>Alt</kbd> + <kbd>Space</kbd> | Toggle overlay visibility |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>C</kbd> | Capture screen/page text (and auto-submit if enabled) |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>E</kbd> | Toggle Exam Mode (tiny low-opacity status dot + compact response) |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>Z</kbd> | Clear everything (output, captured context, and input) |
| <kbd>Enter</kbd> | Submit prompt |
| <kbd>Esc</kbd> | Disarm typing / hide overlay / collapse Exam response / expand Sun Icon |
| Tap <kbd>Shift</kbd> 3x | Toggle Calculator decoy mode |
| Tap <kbd>Esc</kbd> 3x | Emergency wipe & immediate quit |
| <kbd>Ctrl</kbd> + <kbd>N</kbd> | Clear conversation history & prompt |
| <kbd>Ctrl</kbd> + <kbd>Q</kbd> | Quit application |

---

## Optional Launch Flags

| Flag | Purpose |
| :--- | :--- |
| `--raw-hotkeys` | Handle global shortcuts via Raw Input instead of OS `RegisterHotKey` |
| `--always-on` | Start visible and pinned |
| `--hotkey-mode` | Start hidden until toggled via `Ctrl + Alt + Space` |
| `--no-hotkey` | Start visible without binding the show/hide hotkey |
| `--ephemeral` | Keep all keys and state strictly in RAM with nothing saved to disk |
| `--setkey <key> --provider <groq\|gemini>` | Save an API key to encrypted local storage and exit |
| `--key <key> --provider <groq\|gemini>` | Use a volatile in-memory API key for the current run only |
| `--proxy <url>` | Route API requests through a custom relay endpoint |

---

## Troubleshooting

- **Overlay does not appear after install**: Re-run the install command (accept the UAC prompt), or press `Ctrl + Alt + Space` / dwell in the bottom-right screen corner for ~1.25s.
- **Hotkeys don't trigger in fullscreen/locked apps**: Open **⚙ Settings** and enable **Use hookless Raw-Input hotkeys (no RegisterHotKey)**, then click **Save**.
- **Capture says "No text found on screen"**:
  - Press `Ctrl + Shift + C` a second time—many browsers initialize their Accessibility tree lazily on the first query.
  - If using a Chromium-based browser with remote debugging enabled (`--remote-debugging-port=9222 --remote-allow-origins=*`), DOM extraction reads the page directly.
- **Provider returns an error**: Open **⚙ Settings** and verify that your **API Key** matches the selected **Provider** (`gsk_...` for Groq, `AIza...` for Gemini) and that the **Model id** is valid for your account.

---

## Uninstallation

Open **PowerShell** and run:

```powershell
irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/uninstall.ps1 | iex
```

To also delete stored API keys and preferences (`%LOCALAPPDATA%\Microsoft\RuntimeBroker`):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/uninstall.ps1))) -CleanAppData
```

---

## License

Copyright &copy; 2026 fk-codetantra. All Rights Reserved.  
Proprietary closed-source software. Unauthorized reverse engineering, decompilation, or redistribution is strictly prohibited.
