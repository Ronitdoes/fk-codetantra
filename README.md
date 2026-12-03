# fk-codetantra

A lightweight, screen-capture-excluded AI desktop overlay for Windows supporting **Groq** and **Gemini (Google AI Studio)** with Normal Mode, minimal **Exam Mode**, Sun Icon collapse, Calculator decoy mode, and configurable system prompts.

---

## Installation

Open **PowerShell** and run:

```powershell
irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/install.ps1 | iex
```

*The script downloads and verifies the latest release package against `SHA256SUMS.txt`, deploys the application, configures auto-start on login, and launches it.*

---

## First-Time Setup

On first launch (when no API key is saved yet), the **LLM Settings** dialog opens automatically:

1. **Provider**: Select **Groq** or **Gemini (Google AI Studio)**.
2. **Model id**: Keep the default (`openai/gpt-oss-120b` for Groq, `gemini-3.8-flash` for Gemini) or enter any supported model id.
3. **API Key**: Paste your key (encrypted per-user with Windows DPAPI). You can reopen Preferences anytime by clicking the **⚙ Groq / ⚙ Gemini** badge in the overlay header.
4. **Prompt Preset / System Prompt**: Choose a built-in preset or write a custom system prompt (see [System Prompt Presets](#system-prompt-presets)).
5. **Use hookless Raw-Input hotkeys**: Enable this checkbox if another application blocks standard global hotkeys (`RegisterHotKey`), or launch with `--raw-hotkeys`.

You can also store a key from the command line without opening the UI:

```powershell
RuntimeBroker.exe --setkey <your-api-key> --provider groq
```

---

## How to Use

### 1. Normal Mode
- **Show / Hide**: Press `Ctrl + Alt + Space` (or move the mouse to the extreme bottom-right corner of the screen for ~1.25s).
- **Capture Screen / Page Text**: Press `Ctrl + Shift + C` (or click **📋 Copy Screen**). The extracted text is attached to your next prompt and briefly placed on the clipboard (auto-cleared after 20s).
- **Ask a Question**:
  - Click the input box (`Ask anything...`) and type your question. Typing uses focusless input so the active browser/application beneath does not lose keyboard focus.
  - Press `Enter` to stream the answer.
  - Typing mode automatically ends when you press `Enter` or `Esc`, click anywhere outside the overlay, switch foreground windows, or press `Alt` / `Win`.
  - If you attached screen context via `Ctrl + Shift + C` without typing a question, pressing `Enter` automatically asks the assistant to explain/solve what was captured.
- **Move & Resize**: Drag the header or card background to move; drag any edge or corner to resize. Geometry is saved per user.
- **Always On Pin**: Click **📌 Always On** to toggle whether the overlay starts visible and stays pinned on desktop.
- **Sun Icon Collapse**: Click **Sun Icon** in the header to shrink the overlay into a small floating sun badge. Drag to move it, or single-click it to expand back.

---

### 2. Exam Mode (`Ctrl + Shift + E`)

Designed for minimal visual footprint on screen:

1. **Enter Exam Mode**: Press `Ctrl + Shift + E`. The full card disappears, leaving only a small **light-gray status dot** (`Idle`).
2. **Reposition Anywhere**: Drag the dot anywhere on screen — its position is saved separately from Normal Mode.
3. **Capture**: Press `Ctrl + Shift + C` while viewing a question. The dot **blinks green once** and returns to light gray to confirm capture without stealing focus.
4. **Submit**: Click the dot once. It **blinks green once** to confirm submission, and displays a **compact, low-opacity answer** directly below the dot (automatically kept inside screen bounds).
   - With the default Exam preset, multiple-choice questions return **only** the correct option letter/number and its answer text (e.g., `B. Mitosis`).
5. **Toggle Answer Visibility**: Click the dot again (when no new capture is pending) to collapse or re-open the answer card.
6. **Clear & Reset**: Press `Ctrl + Shift + Z` to wipe the displayed answer, any queued capture, and input history so the previous question never leaks into the next one.
7. **Exit Exam Mode**: Press `Ctrl + Shift + E` again to restore the full Normal Mode card.

---

### 3. Privacy & Emergency Modes

- **Calculator Decoy (Boss Key)**: Rapidly tap `Shift` **3 times** within 900 ms to switch immediately into a working dark-themed Calculator window in the same position. Tap `Shift` 3 times again to restore your overlay.
- **Emergency Wipe & Quit**: Rapidly tap `Esc` **3 times** within 1000 ms to immediately clear in-memory conversation turns, captured context, clipboard contents (if owned), volatile keys, and terminate immediately.

---

## System Prompt Presets

Configure in Preferences (**⚙** badge in header):

| Preset | Behavior |
| :--- | :--- |
| **Exam: MCQ + Minimal Answer (Default)** | Returns only the correct option letter/number and exact answer text for MCQs, or minimal code/direct answer with zero filler. |
| **Exam: Single-Line Answer Only** | Forces a single-line option/answer with zero explanation. |
| **Exam: Code / Technical Only** | Returns only minimal working code or exact technical answer with no commentary. |
| **Concise Desktop Assistant** | Standard concise assistant prompt. |
| **Custom** | Uses whatever custom system prompt you enter in the **System Prompt** box. |

Check **Also apply selected system prompt in Normal Mode** if you want the active preset/custom prompt applied to Normal Mode chats as well.

---

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| <kbd>Ctrl</kbd> + <kbd>Alt</kbd> + <kbd>Space</kbd> | Toggle overlay visibility |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>C</kbd> | Capture active screen text & attach context (in Exam Mode: queue capture & blink dot green once) |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>E</kbd> | Toggle Exam Mode (repositionable status dot + compact low-opacity response; click dot to submit) |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>Z</kbd> | Clear everything (generated output, captured context, and prompt input) |
| <kbd>Enter</kbd> | Submit prompt |
| <kbd>Esc</kbd> | Exit typing mode / hide overlay / expand from Sun Icon |
| Tap <kbd>Shift</kbd> 3x | Toggle Calculator decoy mode |
| Tap <kbd>Esc</kbd> 3x | Emergency wipe & immediate exit |
| <kbd>Ctrl</kbd> + <kbd>N</kbd> | Clear conversation history & prompt |
| <kbd>Ctrl</kbd> + <kbd>Q</kbd> | Quit application |

---

## Optional Launch Flags

| Flag | Purpose |
| :--- | :--- |
| `--raw-hotkeys` | Handle global shortcuts via Raw Input without registering OS-wide `RegisterHotKey` bindings |
| `--always-on` | Start visible and pinned |
| `--hotkey-mode` | Start hidden until toggled via `Ctrl + Alt + Space` |
| `--no-hotkey` | Start visible without binding the show/hide hotkey |
| `--ephemeral` | Keep all keys/state strictly in RAM for the current run with no settings saved to disk |
| `--setkey <key> --provider <groq\|gemini>` | Store an API key cleanly and exit |
| `--proxy <url>` | Route API requests through a custom relay endpoint |

---

## Uninstallation

Open **PowerShell** and run:

```powershell
irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/uninstall.ps1 | iex
```

To also remove stored API keys and user preferences (`%LOCALAPPDATA%\Microsoft\RuntimeBroker`):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Ronitdoes/fk-codetantra/main/scripts/uninstall.ps1))) -CleanAppData
```

---

## License

Copyright &copy; 2026 fk-codetantra. All Rights Reserved.  
Proprietary closed-source software. Unauthorized reverse engineering, decompilation, or redistribution is strictly prohibited.
