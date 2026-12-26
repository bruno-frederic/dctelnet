# Changelog

## DCTelnet 2.5-dev

**New Features:**

-
-
-

**Bug Fixes:**

-
-
-

**Internal Improvements**

-
-
-

**Build & Packaging**

-
-
-

**Documentation**

-
-
-

## DCTelnet 2.1-dev

**New Features:**

-
-
-

**Bug Fixes:**

-
-
-

**Internal Improvements**

-
-
-

**Build & Packaging**

-
-
-

**Documentation**

-
-
-

## DCTelnet 2.0

**New Features:**
- Display > Renderer menu to choose between the four renderers: Built-in, AmigaOS console.device, Zed's ibmcon.device and an external XEM library
- New preferences file format: the DCTelnet.Prefs file of DCTelnet 1.x is converted automatically the first time DCTelnet 2.0 starts. DCTelnet 1.x cannot read the new format: keep a copy of the old file if you may go back to DCTelnet 1.x.
- With new preferences, the tool bar is hidden
- PETSCII Mode for Commodore 64 BBSes, with the Petscii and PetsciiLower fonts (Terminal menu)
- XemViewdata (Prestel) library, which allows connections to Prestel-style services and renders pages as they would appear on a real Viewdata terminal.
- Per-BBS settings: each Address Book entry can override four groups of settings (Screen, Terminal, Keyboard, Transfer), and has a comment and a login macro. Connection > Save Settings to Address Book Entry saves what was changed during a connection.
- 256-colour AGA and RTG (Picasso96/CyberGraphX) screen modes; the 16 ANSI colours get their own pens, also on the Workbench
- Palette editor for the 16 ANSI colours, with live preview (also on true-colour screens)
- TopazPro font for square-pixel screen modes
- 80-column terminal: the Workbench window opens 80x25 and does not grow wider than 80 columns; on a wider screen the terminal is centred
- The BBS is told the real text area (NAWS), and again after every resize or font change
- Screen Font changes in place (ibmcon.device and console.device renderers), without closing the screen or the window
- Select text with the mouse; Edit > Copy (Right-Amiga+C), Paste (Right-Amiga+V) and Copy Screen; Reset Screen is now Right-Amiga+Z
- Capture to File and Save Screen (DCTelnet menu); find text in the Scroll Back (F2)
- Redial, keep alive and connect timeout (Settings > Connection Options); the login macro's waits no longer freeze the window
- Rlogin connections (Terminal > Rlogin), with automatic login on Synchronet
- SSH connections (Terminal > SSH), with known server keys in PROGDIR:KnownHosts
- Character Set: UTF-8 BBSes and hosts, Amiga BBS text copied as it is
- Bell as a sound or off; ANSI music
- 132 Columns
- Import a SyncTERM phone book into the Address Book
- An ARexx port (DCTELNET.1) with CONNECT, SEND, WAITFOR and more; the login macro can wait for a text (`\w"Password:"`)
- Blinking text (ibmcon.device 1.11)
- Home, End, Page Up, Page Down and Insert keys (VT Keys option), and the cursor keys follow the host's cursor key mode
- DCTelnet uses the newest ibmcon.device and libraries from its own drawer or from DEVS: / LIBS:
- The start-up screen shows the display engine, screen and text area

**Bug Fixes:**
- Menu items were grey, as if disabled, on screens with 32+ colours
- Deleting the first Address Book entry left no selection
- Typing in a field entered with Tab now replaces its text
- Finger replies are no longer shown as a staircase
- F1 in PETSCII Mode sent the code of F2
- Shift+F1-F10 sent the macro of the next key and a "~"; Shift+Cursor keys and Help sent stray characters
- Text requesters (Connect, Find ...) needed Return twice
- Codes such as CSI ?25h left "25h" in the Scroll Back
- The tool bar icons were drawn for fixed pens and showed pink, cyan and blue on most screens. New flat, antialiased icons carry their own colours and are matched to every screen, in a square and a wide set.

## DCTelnet 1.10

The ANSI renderer 'ibmcon.device' has received a major update. The version 1.11 of this device is now included with DCTelnet.

**Many thanks to spotUP** for the tremendous work on 'ibmcon.device'. Starting from the disassembled v1.4 source published by Sante Nocciolino, spotUP and his AI assistants thoroughly documented and labelled the assembly code, and fixed its long-standing bugs.

The device's changelog is as follows:

- 1.5: pens for the ANSI colours (IBMCMD_SETPENS)
- 1.6: deferred wrap at the last column; CTerm 24-bit colour ignored
- 1.7: Insert Lines fixed (issue #9)
- 1.8: closing the console no longer frees the opener's signal (issue #3)
- 1.9: cursor position for DSR answers; Cursor Backward/Forward stop at the margins (issue #11)
- 1.10: iCE colours (bright backgrounds), erase characters (CSI X), ESC 7 / ESC 8, application cursor key mode reported to DCTelnet
- 1.11: blinking text; a copy of the screen DCTelnet can read back

**Build & Packaging**
- Switched to VBCC Docker builder image: walkero/docker4amigavbcc (simplify reproducibility, help automate builds workflows)
- Alternative build toolchain added: Bebbo's Amiga-GCC 6.5.0b

## DCTelnet 1.9.1

**New Features:**
- Refreshed toolbar icons for fullscreen mode
- Added three IBM CP437 fonts for improved PC BBS display:
    - ANSEY
    - P0T-IBM
    - IBM
- Reset Screen action in the DCTelnet menu
- Address Book improvements:
    - The Address Book now sorts entries by most recent connection by default.
    - Entry order now remains consistent with the selected default sort mode, and changing the sort order no longer rewrites the Address Book file unnecessarily.
- The Connect dialog now accepts ":" as a host/port separator
  Example: bbs.example.com:23
- Displays the name of the active display engine at startup (e.g., ibmcon.device, console.device, xemvt340.library)

**Bug Fixes**
- Fixed Function Keys window not saving changes when switching fields with the mouse.
- Improved DNS resolution robustness when establishing TCP connections
- The Speed Test is now reliable on very fast machines.
- DCTelnet now notifies the user when XEmulator.library is not configured.
- The installer now warns when attempting to create a "DCTelnet" subdrawer inside an existing DCTelnet directory.

**Internal Improvements**
- Refactored menu handling for improved maintainability.
- Improved string-safety throughout the application with strlcpy() and strlcat().
- Improved date and time handling, including protection against the Year 2038 limitation for last connection timestamps.

**Build & Packaging**
- Updated installer to follow Installer v42 naming guidelines.

## DCTelnet 1.9

**Features:**
- **Improved Telnet Support**
  The Telnet protocol engine has been completely reworked and now uses a state machine compliant with RFC 854 and RFC 1143. Telnet commands are correctly recognized even when split across multiple TCP packets. Supported Telnet options now include: BINARY ; SGA (Suppress Go Ahead) ; TTYPE (Terminal Type) ; ECHO & NAWS (Negotiate About Window Size)

  As part of this redesign, several legacy compatibility options have been removed: Simple Telnet Negotiation ; Strip Colour & CRLF Correction

- **ReqTools optional at startup**
  DCTelnet no longer requires reqtools.library during startup.
  The external library is now loaded only when one of these specific functions is used:
    - Screen Palette settings
    - Screen Mode Selection (on systems prior to AmigaOS 2.1)

  This improves compatibility on minimal Amiga setups and reduces external requirements.

- **XEmulator Library Settings Panel**
  Added a new settings panel to configure XEmulator.library options directly from the DCTelnet user interface. Settings are currently session-only and are not saved between DCTelnet runs.

**Internal Refactoring:**
- More robust library opening and closing logic.
- Refactored screen, display, windows and console initialization and shutdown code.
- Refactored XEmulator.library integration.
- Improved maintainability and internal code structure.

**Bug Fixes:**
- The "Use XEM Library" menu option is now automatically unchecked when XEmulator.library cannot be opened.
- Fixed a progress gauge overflow that could occur during file transfers larger than approximately 4.36 MB.
- Fixed several issues occurring when DCTelnet was iconified to Workbench.
- DCTelnet can now correctly spawn additional instances regardless of the executable filename. Previously, some functionality only worked when the executable was named exactly "DCTelnet".

**Libraries & Packaging:**
- The installer no longer renames an existing phone book in the destination drawer, preventing accidental loss of user settings.

**Build & Toolchain:**
- Added a Docker/Podman container running telnetd for testing purposes.

## DCTelnet 1.8.1

- Fix ZModem up/download bug introduced in v1.8: transfers could enter an infinite loop
- Prevent potential out-of-bounds buffer access with "Strip Colour" option
- Properly skip IAC commands received after initial Telnet negotiation
- Correct handling of character ÿ (0xFF) on raw TCP connections

## DCTelnet 1.8

- **Fix Address Book Profile save bug**
  Changes in Address Book profiles are now correctly saved even when fields are edited using the mouse. This bug has been present at least since the original version 1.1 release (December 1997).
- Fix garbage displayed in Finger 'Enter Email Address' input field, an issue introduced in v1.4 along with the Finger function.
- Added a workaround for a long-standing connection freeze issue occurring after changing display settings. This issue has existed since DCTelnet 1.1 and occurs when using certain versions of "bsdsocket.library", notably UAE bsdsocket.library 4.1 (WinUAE) and Amiberry's built-in library.
- Update all package icons to Glowicons including 4-color planar variant
- Added ReqTools and XPRZModem libraries to the package:
  - reqtools.library 2.9a (38.1436 20/02/97) for AmigaOS 2.04+
  - reqtools.library 2.2c (38.390 20/09/93) for AmigaOS 2.00 & 2.02
  - XPRZModem.library 3.1 (03/10/93) for AmigaOS 2.00 & 2.02
  (The XPRZModem.library 3.1 version for OS 2.04+ has already been part of the package since
  DCTelnet v1.1.)
- Added startup checks for required libraries (e.g., ReqTools.library)
  DCTelnet will show a proper message instead of exiting silently.
- Install script: fixed incompatibilities with Installer v44 as found in AmigaOS 3.5 & 3.9 and with the legacy Commodore Installer v2.
- Switched to VBCC for compilation (cross-compilation and improved long-term maintainability). The codebase is now C99-compliant, and remains build-compatible with SAS/C 6.58.
- Upgrade NDK to AmigaOS NDK 3.2R4

## DCTelnet 1.7

- 68000 CPU support is back! Dual-target build: 68000 & 68020
- Optional **GlowIcons** set for modern, polished icons
- Updated Amiga Guide
- Add starter address book
- Install script improvements (checks reqtools.library)
- Source code on Github

## DCTelnet 1.6

- Original DCTelnet 1.6 source code released by Zed (October 2000) on Aminet :
  https://aminet.net/package/comm/tcp/dct16_src

## DCTelnet 1.5

- 68000 CPU support dropped
- Transfer upload window could inadvertently popup - fixed.
- It's now possible to abort a connection attempt.
- Using XEM libraries while in WB mode works better now.
- DCTelnet doesn't close and reopen the screen when changing simple prefs.

## DCTelnet 1.4

- Transfer Window uses proper dri_pens
- Can use arrow keys to move through scrollback.
- Scrollback now uses boopsi gadgets.
- Connection Information window added.
- Program saves your last upload directory.
- XEM Library support added. Allows you to use external XEM libraries for ansi/vtxxx emulation.
  Note: this will trash your window border if in Workbench screen.
- It's possible to change max number of lines in the Scrollback (preferences menu).
- Clearing Scrollback now possible (F1 key in Scrollback window).
- It's now possible to change the Telnet DisplayID string. This text is sent to the remote host on request (usually only when connecting to a unix host).
- Proper pulldown menu colors in Workbench mode.
- Tool Window option added.
- "Return = CR + LF" option added.
- "Local Echoback" option added.
- "Raw Connection" option added.
- Invisible "screen-to-back" gadget (when titlebar hidden) now works even during a transfer.
- "Jump Scroll" option added (only works in NOT workbench mode and NOT XEM Library mode).

## DCTelnet 1.3

- 'Simple Telnet' option added for logging in to certain types of unix machines. If you connect but get no login prompt, try this option.
- 'Strip Color' option added. Good for 1bit screens or WB mode.
- 'Packet Window' feature added (screen mode only).
- Username & Password can be saved in address book and then sent to remote host via the menus.
- ScrollBack won't scroll away while you're reading it.
- Invisible screen-to-back gadget added when in 'Hide Titlebar' mode (just like NComm).
- Print Scrollback feature added.
- Iconify option added.

## DCTelnet 1.2

- ScrollBack (Review Buffer) feature added.
- It's possible to snapshot the window pos/size while in workbench mode (also snapshots ScrollBack window if it's open).
- Function Keys (macros) feature added.
- ibmcon.device 1.2 can now handle any sized fonts when in screen mode!
- DCTelnet now identifies itself as DEC-VT100 - good for shells.
- The transfer window text no longer screws up on different fonts.

## DCTelnet 1.1

- Small glitch in parameter passing fixed.
- You can no longer move windows behind the invisible ansi window.
- Download path prefs uses a file requester instead.
- Sorting the address book now works.
- After deleting entry in address book it doesn't move to the top but to the next site (cosmetic change only :)
- It's now possible to double click entries in the address book to connect to them.
- "BackSpace/DEL Swap" option added (good for unix).
- Remembers your last used upload directory for the filereq.
- LEDs are refreshed after transfers.
- It's now possible to use workbench screen.
  (Note: This uses console.device for ansi emulation and may be a bit slower and less accurate.)
- File Transfers improved! Far less errors now!
