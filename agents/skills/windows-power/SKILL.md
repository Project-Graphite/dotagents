---
name: windows-power
description: "Saved Windows power commands - turn the displays off now, the hotkey for it, and the powercfg sleep and display timeouts. Use when changing sleep or display power behaviour."
---

# Windows power

`(Add-Type '[DllImport("user32.dll")] public static extern int SendMessage(int hWnd, int hMsg, int wParam, int lParam);' -Name a -Pas)::SendMessage(-1, 0x0112, 0xF170, 2)`
Turn the displays off now without sleeping; any mouse move or key press wakes them.

`Ctrl+Alt+O`
Hotkey that runs the same command, via `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Display Off.lnk`. It uses PostMessage with a 500 ms delay so it can't hang and the key release doesn't wake the screen. Change the hotkey in the shortcut's Properties → Shortcut key.

`powercfg /change standby-timeout-ac 0`
Never sleep on AC power (`-dc` for battery).

`powercfg /change monitor-timeout-ac 5`
Turn the display off after 5 idle minutes on AC power (`-dc` for battery).
