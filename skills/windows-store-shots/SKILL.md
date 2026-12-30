---
name: windows-store-shots
description: Make Microsoft Store screenshots of a desktop app from a Mac -- capture the window without taking focus, then add a Windows 11 title bar, with a frameless copy too. Use whenever Windows screenshots, Store listing pictures or framed window shots are asked for, in any repo.
---

# Windows Store screenshots from a Mac

The Store wants desktop screenshots of at least 1366x768, as PNG. Make five or
more, and give both a framed and a frameless set.

1. **Capture the window's content at 2x**, at 1120x739 logical or larger. Use
   the repo's own capture script if it has one. If not, open the window off
   screen and capture it alone, by its window id
   (`screencapture -x -o -l <id> shot.png` on macOS), or use the app's own grab.
   Never capture the whole screen, take focus or click.
2. **Use stand-in data** that is fine to publish: no real files, names, keys or
   copyrighted covers.
3. **Add the title bar:**
   `scripts/frame.sh "App name" icon.png out/framed light a.png dark b.png`
   The script is in this skill's folder. It needs Google Chrome and macOS.
4. **Open every picture.** Look for Mac-only parts (window buttons, ⌘), labels
   that are wrong for the Store build, and unreadable text.

Tell the owner that the title bar is drawn, not captured on Windows. For an
exact copy of Windows fonts and controls, capture on a Windows machine or a
Windows CI runner.
