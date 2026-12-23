# DCTelnet
[![Latest Release](https://img.shields.io/github/v/release/bruno-frederic/dctelnet?color=green)](https://github.com/bruno-frederic/dctelnet/releases)
![AmigaOS 2.0+](https://img.shields.io/badge/AmigaOS-2.0+-blue)
![Motorola CPU 68000+](https://img.shields.io/badge/CPU-68000+-blue)
[![Aminet package](https://img.shields.io/badge/aminet-comm/tcp/DCTelnet-green)](https://aminet.net/package/comm/tcp/DCTelnet)

<!-- BEGIN: synced to Amiga docs by tools/sync_docs.py -->
**DCTelnet** is a Telnet, SSH and Rlogin client for classic **Amiga** computers. It runs on a **7 MHz 68000 with just 2 MB of RAM** and Kickstart 2.0, and scales up to accelerated and RTG systems. For SSH, a faster CPU is recommended.

![DCTelnet screenshot](assets/screenshot.png)

**No external dependencies:** no MUI, ClassAct, ReAction or telser.device required. All required libraries are included in the archive; you only need a TCP/IP stack.

In fullscreen mode, DCTelnet connects to **Internet-accessible BBS systems** and supports **file transfers via ZModem**. It displays Amiga and PC BBSes in ANSI, and Commodore 64 BBSes thanks to its PETSCII mode.

For regular Telnet and SSH sessions, it can also run in a **window on the Workbench**.

<!-- END: synced to Amiga docs by tools/sync_docs.py -->
**[⬇️ Download the latest release](https://github.com/bruno-frederic/dctelnet/releases/latest)** · also available on [Aminet](https://aminet.net/package/comm/tcp/DCTelnet)
<!-- BEGIN: synced to Amiga docs by tools/sync_docs.py -->

---

## 🆕 What's new in 2.0

- **SSH** and **Rlogin** connections
- New **built-in ANSI renderer**
- **PETSCII mode** for Commodore 64 BBSes
- **RTG / 256-colour** support with a palette editor
- **Per-BBS settings**

For the full list of changes, see the [Changelog](docs/CHANGELOG.md) or the [release notes](https://github.com/bruno-frederic/dctelnet/releases).

---

## ⭐ Features

**Connections**
- **Telnet**, **SSH**, **Rlogin** and **raw** TCP connections
- **Multiple simultaneous** connections
- **ZModem** upload & download using XPR libraries
- Address book with username & password entries and **per-BBS settings**

**Terminal emulation**
- New **built-in ANSI renderer**
- **PETSCII mode** for Commodore 64 BBSes
- **Viewdata / Prestel** emulation via XemViewdata library
- Additional terminal emulations via **XEM libraries**

**Display**
- Flexible display modes: fullscreen, windowed on Workbench or minimizable/iconifiable
- User-definable screen modes & fonts
- **RTG / 256-colour** support with a palette editor

**Lightweight & compatible**
- **68000** compatible
- Fast and efficient design: DCTelnet accesses the TCP/IP stack directly
- **No** MUI, ClassAct or ReAction required
- **No** `telser.device` required

---

## 🖥️ Requirements

- Kickstart / Workbench **v2.00 (V36)** or higher
- 2 MB of total RAM required; Fast RAM recommended
- SSH works on a 68000, but an accelerated Amiga is recommended for comfortable SSH sessions
- A TCP/IP stack: **AmiTCP**, **Roadshow**, **Miami**, UAE bsdsocket.library or compatible

**Optional:**

- Kickstart / Workbench **3.0 (V39)** for 256-colour screens, ANSI colours on the Workbench and the palette editor on the Workbench
- **Picasso96** or **CyberGraphX** for RTG screen modes. On a true-colour screen, cybergraphics.library also lets the palette editor recolour the text already on screen.

---

## 📥 Installation

1. Download the DCTelnet package either from Aminet:
   [comm/tcp/DCTelnet](https://aminet.net/package/comm/tcp/DCTelnet)
   or from the [GitHub releases section](https://github.com/bruno-frederic/dctelnet/releases).

2. The DCTelnet archive includes an **Installer** script.
   When available, using the *Installer* tool is the recommended installation method.

---

### Manual installation

On older AmigaOS versions where the *Installer* tool is not present (for example, pre-3.1.4 systems), DCTelnet can be installed **manually**. In this case, copy the required files to their respective system directories:

- `DCTelnet/Devs/ibmcon.device` → `DEVS:`
- Libraries from `DCTelnet/Libs` → `LIBS:`
- Fonts from `DCTelnet/Fonts` → `FONTS:`

DCTelnet also works without these copies: it looks in its own `Devs`, `Libs` and `Fonts` drawers. When ibmcon.device or a library is in both its own drawer and `DEVS:` or `LIBS:`, DCTelnet opens the newer version.

On AmigaOS / Kickstart **2.00 & 2.02**, the default versions of reqtools.library and xprzmodem.library fail to load.
Replace them with the following compatible versions:
- `DCTelnet/Libs-r36/reqtools.library` → `LIBS:`
- `DCTelnet/Libs-r36/xprzmodem.library` → `LIBS:`

---

## ▶️ Getting started

1. Make sure your TCP/IP stack is running, then launch **DCTelnet**.
2. Open **Connection > Address Book...**, select a BBS and click **Connect**.

To add more BBSes, use **Add** in the Address Book or import an existing **SyncTERM** phone book (`syncterm.lst`).

Looking for more BBSes to visit? Browse the [Telnet BBS Guide directory](https://www.telnetbbsguide.com/).

For detailed usage instructions, see [Using DCTelnet](docs/USAGE.md).

---

## 🩺 Common problems

**Note:** Known bugs are tracked in the DCTelnet repository's [Issues tab](https://github.com/bruno-frederic/dctelnet/issues).

### Character display issues and font selection

If some characters appear incorrect or garbled after connecting to a BBS, the issue is usually related to the selected terminal font. Make sure the font matches the character set expected by the remote system.

Many PC-based BBSes require an **IBM Code Page 437 (CP437)** font to display line-drawing characters and ANSI artwork correctly. In such cases, select one of the bundled IBM/ANSI fonts: *HyperANSI*, *IBM*, or *P0T-IBM*.

On **Amiga-based BBSes**, graphics are often designed for the classic **Topaz** font. This is the case, for example, on *Retro 32 BBS*.

<!-- END: synced to Amiga docs by tools/sync_docs.py -->
---

## 🛠️ Building from source

The official build procedure, toolchain requirements and development environment are described in [CONTRIBUTING.md](CONTRIBUTING.md).

---

## 📜 Origin and third-party code

**DCTelnet** was originally written by **Zed**. His latest releases (v1.5-1.6, published between 1998 and 2000) were compiled **for 68020+ CPUs only**.

Starting with the v1.7 release in 2026, this repository provides recompiled versions of DCTelnet, including a **68000‑compatible binary** for classic Amiga systems (A500, A600, A2000 with KS 2.0 or higher), as well as an **optimized 68020 build**. These releases also offer **simplified installation**, **improved documentation** and **bug fixes**.

This repository was created in January 2026, initially from the DCTelnet 1.5 / 1.6 source code publicly available on Aminet: [comm/tcp/dct16_src](https://aminet.net/package/comm/tcp/dct16_src)

The required third-party source code dependencies are also included in this repository:

- **ReqTools 2.9** from Aminet: [util/libs/ReqToolsDev](https://aminet.net/package/util/libs/ReqToolsDev)
- **retro32-term** engine from the [Copperline GitHub repository](https://github.com/CopperlineHQ/retro32-term)
- **XEM 2.0** from Aminet: [comm/term/XEM2_0](https://aminet.net/package/comm/term/XEM2_0)
- **XemViewdata** library from the [Trotter73 GitHub repository](https://github.com/Trotter73/XEM-ViewData-Library)
- **XPRZModem 3.1** library and sources from the `comm/misc/xprz31.lha` package on Aminet CD 2


<!-- BEGIN: synced to Amiga docs by tools/sync_docs.py -->
---

## 💬 Contact & Discussion

Want to chat, give feedback, or share your ideas about DCTelnet?

Join the discussion on the [EAB forum thread](https://eab.abime.net/showthread.php?t=121939).

---

## 🙏 Credits

- **DCTelnet** was originally written by **Zed**.
- New 68000-compatible build by **Bruno FREDERIC**
- PETSCII Mode, per-BBS settings, RTG/256-colour support, the palette
  editor, ssh.library and ibmcon.device 1.5-1.11 by [**spotUP**](https://github.com/spotUP).
  The PETSCII key and fallback tables are from SyncTERM by Rob Swindell (LGPL).
- retro32-term engine by [**Andrew Hutchings**](https://linuxjedi.co.uk/)
- XemViewdata (Prestel) library by [**Trotter73**](https://github.com/Trotter73).
- VBCC Docker builder image by [**George Sokianos**](https://github.com/walkero-gr)
- Sante Nocciolino for publishing the disassembled ibmcon.device 1.4 source.
- Ray Akey for his help with the file transfer code.
- RaMoNsTeR for his previous contribution to the installer script.
- sHANe for putting together the original documentation.
- LoOnY for creating the original icons.
- ReqTools is Copyright © Nico François and Magnus Holmgren

---

## ⚖️ License

The original **DCTelnet** code by Zed was released without an explicit license and remains *all rights reserved*. See [LICENSE file](LICENSE) for details.
<!-- END: synced to Amiga docs by tools/sync_docs.py -->