<!-- Included in the generated DCTelnet.guide by tools/sync_docs.py -->
# Using DCTelnet

**Contents**

- [DC Telnet menu](#dc-telnet-menu)
- [Edit menu](#edit-menu)
- [Transfer menu](#transfer-menu)
- [Connection menu](#connection-menu)
- [Terminal menu](#terminal-menu)
- [Display menu](#display-menu)
- [Login menu](#login-menu)
- [ARexx port](#arexx-port)

Press the right mouse button to show DCTelnet's menus: **DC Telnet**, **Edit**, **Transfer**, **Connection**, **Terminal**, **Display** and **Login**. Each section below describes one menu. The keyboard shortcut of a menu item, when it has one, is given in parentheses.

Many Terminal, Display, Keyboard and Transfer settings can also be set for a single BBS: see **Address Book**, *Settings...* in the [Connection menu](#connection-menu).

## DC Telnet menu

### About (Right-*𝔸*+A)

Opens a window showing the version, the build date, the compiler used and other information. Click **OK** to close it.

### Scrollback window (Right-*𝔸*+X)

Opens a window to review the text the BBS has sent.

- **Cursor Up**: scrolls backwards in the buffer.
- **Cursor Down**: scrolls forwards in the buffer.
- **F1**: clears the Scroll Back buffer.
- **F2**: finds text. The next line holding it (upper and lower case alike) is scrolled to the top. Press **F2** and **Return** again to find the next one.
- **F3**: prints the Scroll Back buffer.
- **F5**: saves the buffer to a file. Enter a volume and file name; the file is plain ASCII text, so any text viewer can show it.

The number of lines kept is set with **ScrollBack Lines..** in the [Terminal menu](#terminal-menu).

### Capture to File...

Everything the BBS sends from now on is written to a file, as it arrives: colours, cursor codes and all (an `.ans` file). Choose the item again to stop. The menu shows a check mark while capturing.

### Save Screen...

Saves the terminal screen as it is, with its colours, as an ANSI file (`.ans`). Needs ibmcon.device 1.11 or later.

### Iconify (Right-*𝔸*+&)

Closes the screen and puts an icon on the Workbench screen. DCTelnet keeps running; double-click the icon to bring it back.

### Display Speed Test (Right-*𝔸*+Y)

Measures the speed of the renderer.

If a `test-speed.ans` file is in the program drawer, it is rendered, which gives test conditions closer to real-world display. Otherwise, a set of lines is displayed. In both cases, the time needed to render the output is measured.

Speed varies with PAL/NTSC mode and with toolbar/menu visibility, as more visible lines slow down scrolling. The result does not include the time spent processing the network protocol.

**Warning:** the XEM library may hang the terminal window during this test. If this happens, use **Reset Screen**.

### Finger (Right-*𝔸*+@)

Asks for an address such as `user@host`, connects to the Finger service (port 79) of that host and shows its answer. A current connection is closed first.

### Reset Screen (Right-*𝔸*+Z)

Closes and reopens DCTelnet's display. Use it when the terminal shows garbage or stops responding, for example after a problem with an XEM library.

### Quit (Right-*𝔸*+Q)

Quits DCTelnet immediately.

## Edit menu

### Selecting text

Drag over the terminal with the left mouse button: the text is shown inverted until the next click or until new text arrives.

### Copy (Right-*𝔸*+C)

Copies the selected text to the clipboard, as in a Shell window. Line-drawing characters of BBS screens are copied as the closest ASCII characters (`+ - | #`).

### Paste (Right-*𝔸*+V)

Types the text in the clipboard, as if you typed it: each line ends with Return (see **Return key send CR+LF** in the [Terminal menu](#terminal-menu)).

### Copy Screen

Copies the whole terminal screen to the clipboard.

**Note:** selecting and copying need ibmcon.device 1.11 or later. They are not available with an XEM library.

## Transfer menu

### Upload (Right-*𝔸*+U)

Opens a file requester to select the files to send to the BBS. To send several files, hold down a **Shift** key while selecting them.

### Download (Right-*𝔸*+D)

Starts receiving a file from the BBS. A transfer protocol must be selected first (see **Transfer Protocol..**), and the download must have been started on the BBS. With ZModem, downloads usually start automatically.

### ASCII Send (Right-*𝔸*+%)

Sends a text file to the BBS as if you typed it, without a transfer protocol. Line feeds are sent as Returns. Useful to paste a prepared message into a BBS editor.

### Download Path.. (Right-*𝔸*+O)

Opens a requester to choose the drawer where downloaded files are saved.

### Transfer Protocol.. (Right-*𝔸*+T)

Opens a requester to choose the XPR library used to upload and download files, for example `xprzmodem.library` for ZModem transfers. Any standard XPR protocol library can be used.

### Protocol Options.. (Right-*𝔸*+\*)

Sets the options of the selected XPR library. See the documentation of that library for the available options.

## Connection menu

### Connect (Right-*𝔸*+M)

Opens a window to enter the host name and port of the site to connect to, for example `bbs.example.com,23` or `bbs.example.com:23`.

### Connect (New instance) (Right-*𝔸*+G)

Connects to another site at the same time: a new DCTelnet is started for this connection, and the current one stays open.

### Disconnect (Right-*𝔸*+H)

Disconnects from the current site, or stops a waiting redial. This does not quit DCTelnet.

### Address Book (Right-*𝔸*+B)

Opens the list of saved sites.

- **Connect**: connects to the selected site. Double-clicking a site name also connects to it.
- **Edit**: edits the selected site: its name, address, port, username and password, and also:
  - **Comment**: a note about the site.
  - **Login Macro**: text sent after connecting. `\u` sends the Username, `\p` the Password, `\r` a Return, `\d` waits one second, `\w"text"` waits until the BBS sent text (at most 30 seconds) and `\\` sends a backslash. Example: `\w"Name:"\u\r\w"Password:"\p\r`
  - **Settings...**: the settings for this site, in four groups: Screen (font and palette), Terminal (PETSCII Mode, renderer, XEM library, terminal type, raw connection, local echo), Keyboard (BS/DEL swap, Return = CR+LF, function keys) and Transfer (XPR library and its options). Set a group to "This Entry" to give the site its own values; "Use Current" copies the values in use now. Groups left on "Global" use the global settings.
  - **Use Global Settings**: removes the site's own settings.

  The site's settings are used while you are connected to it. After disconnecting, the global settings come back.
- **Add**: adds a new site. Enter its name, address, port, username and password.
- **Delete**: deletes the selected sites.
- **Sort**: sorts the sites by Name, Reverse Name or Last Connect.

To close the window, double-click a site name, select a site and click **Connect**, or click the close gadget.

### Import Address Book...

Adds the entries of a SyncTERM phone book (`syncterm.lst`) to the Address Book. Entries already in the Address Book (the same host and port) and ones DCTelnet cannot connect to (modem, serial, TLS) are left out; Rlogin and SSH entries get Rlogin or SSH in their own settings.

### Save Settings to Address Book Entry

While connected to a site from the Address Book: saves the settings you changed during this connection into that site's entry, so they are used the next time you connect to it. See **Address Book**, *Settings...* above.

### Connection Options..

- **Redial Attempts**: how often a connect that was refused, timed out or found no route is tried again.
- **Seconds Between Attempts**: the wait before each new try.
- **Keep Alive After Minutes**: after this long without a key sent, a telnet "no operation" goes to the BBS (it shows nothing) so it does not hang up on you.
- **Connect Timeout, Seconds**: how long a connect may take before it is stopped (then it counts as a failed try).

0 turns a setting off. **Disconnect** stops a waiting redial.

### Information (Right-*𝔸*+^)

While connected: shows the host name, IP address and port, the time online, and the number of bytes sent and received.

## Terminal menu

### Telnet terminal type.. (Right-*𝔸*+9)

Sets the terminal type DCTelnet sends when the host asks for it, usually only Unix hosts. Some valid types are `DEC-VT100`, `ANSI`, `DUMB` and `ASCII` (and there are hundreds more).

### Raw Connection (Right-*𝔸*+7)

DCTelnet sends no telnet negotiation data at all. Only for non-telnet hosts.

### Rlogin

Connects with the rlogin protocol (usually port 513) instead of telnet. BBSes such as Synchronet log you in directly: DCTelnet sends the Address Book entry's Username as the user name and its Password as the password (no password: the user name twice; no user name: "guest").

Also in the Terminal group of an Address Book entry's Settings...

### SSH

Connects with SSH (usually port 22; set the entry's port) instead of telnet: everything sent both ways is encrypted, the password too. Also in the Terminal group of an Address Book entry's Settings...

The user name and password come from the Address Book entry; without them DCTelnet asks when the login starts (the password field shows stars). BBSes that ask their own questions (keyboard-interactive) get a requester per question.

The first connection to a server shows the fingerprint of its key. **Trust** keeps it in `PROGDIR:KnownHosts`, so the next connection goes straight in; **Just This Time** trusts it for this connection only. If a known server shows a different key, DCTelnet warns: the server may have been reinstalled, or another machine is pretending to be it. Trust the new key only if the sysop announced it.

SSH is slow to start on a classic Amiga: the key exchange takes about 5 seconds on a 68020 at 14 MHz and half a minute to a minute on a 68000 at 7 MHz, most of it checking the server's key (the terminal says what it is doing). After that the connection is as fast as telnet. On a 68000 DCTelnet uses only curve25519, so it cannot log in to a server that offers nothing else (Synchronet: use telnet or Rlogin there).

Supported: curve25519-sha256 and diffie-hellman-group14-sha256 key exchange, RSA host keys (rsa-sha2-256), aes128-ctr, hmac-sha2-256; password and keyboard-interactive login. Not supported: public key login, ed25519 and ECDSA host keys.

### PETSCII Mode

For Commodore 64 BBSes. DCTelnet tells the BBS it is a PETSCII terminal and shows the BBS with the C64 character set, colours and reverse video in a 40-column terminal. The cursor keys, F1-F8, Backspace/Delete and the keys you type are sent as C64 codes.

The C64 display is used only while connected; DCTelnet's own messages use the normal font.

PETSCII Mode needs the Petscii and PetsciiLower fonts (included). Without them, lookalike characters of the IBM character set are used and a notice is shown on connect.

**Tip:** turn it on in the Terminal group of an Address Book entry's Settings..., so it is only used for C64 BBSes.

### Character Set

What the BBS sends:

- **IBM PC (CP437)**: PC BBSes (the default). Shown as it comes; use an IBM font (IBM, P0T-IBM, HyperANSI).
- **Amiga (ISO-8859-1)**: Amiga BBSes. Copied text keeps its accented letters.
- **UTF-8**: modern BBSes and Unix hosts that send UTF-8. The text is shown in the IBM character set (box drawing exact); accented letters you type or paste are sent as UTF-8.

Also "Characters" in the Terminal group of an Address Book entry's Settings...

### Bell

What the BBS's bell (Ctrl-G) does: **Flash** the screen (the default), play a short **Sound**, or nothing (**Off**).

### ANSI Music

Plays the tunes some BBSes send (ANSI music, as SyncTERM plays it) instead of showing them as garbage. Off by default.

### Local Echo (Right-*𝔸*+6)

Shows what you type straight on the screen. Only for non-telnet hosts (for example, a login to a POP3 server).

**Note:** if you enable this option while connected to a telnet site, you will see what you type twice.

### Swap BackSpace & Del keys (Right-*𝔸*+/)

Swaps the Delete and Backspace keys. Useful on Unix hosts.

### Return key send CR+LF (Right-*𝔸*+5)

When enabled, the Return key sends a Carriage Return and a Line Feed. Only for non-telnet hosts.

### VT Keys

Chooses what Home, End, Page Up, Page Down and Insert send. Off: the codes BBSes expect (SyncTERM): `ESC[H`, `ESC[K`, `ESC[V`, `ESC[U`, `ESC[@`. On: VT codes for Unix hosts: `ESC[1~`, `ESC[4~`, `ESC[5~`, `ESC[6~`, `ESC[2~`.

Keyboards without these keys: Shift+Cursor Up/Down are Page Up/Down, Shift+Cursor Left/Right are Home/End. When the host asks for cursor key mode (as vi and less do), the cursor keys send `ESC O A-D`.

Also in the Keyboard group of an Address Book entry's Settings...

### Packet Window (Right-*𝔸*+2)

Opens a box at the bottom of the screen where you can type a whole line before sending it to the host. Ideal for chatting with a sysop or writing a message. Not available on the Workbench.

### Scrollback History (Right-*𝔸*+E)

Keeps the text the BBS sends for the **Scrollback window**. Turn it off to save memory; you will then not be able to review the text.

### ScrollBack Lines.. (Right-*𝔸*+0)

Sets the maximum number of lines kept in the scrollback buffer. When it is full, the oldest line is deleted.

### Function Keys.. (Right-*𝔸*+K)

Defines the text sent by each function key (macros). In the text:

- `\r` sends a Carriage Return
- `\n` sends a Line Feed
- `\e` sends an Escape code

Example: `zED\r` sends "zED" followed by a Return.

## Display menu

### Renderer

Chooses how the terminal is drawn:

- **Built-in (experimental)** (Right-*𝔸*+1): the most advanced ANSI rendering. Selected by default on first launch on systems with a 68020 or later.
- **AmigaOS console.device**: available on every Amiga. Used as a fallback when no other renderer can be started.
- **External XEM Library** (Right-*𝔸*+3): uses the XEM library chosen with **XEM Library path..**, for terminal emulations other than ANSI (for example VT340, or Viewdata with `xemviewdata.library`).
- **Zed's ibmcon.device**: a responsive renderer for classic Amigas with slower CPUs. Selected by default on first launch on a 68000.

Also in the submenu:

- **Fast Scroll (ibmcon.device)** (Right-*𝔸*+8): scrolls by jumps instead of smoothly, which is faster. Only with the ibmcon.device renderer.
- **XEM Library path..** (Right-*𝔸*+#): chooses the external XEM terminal emulation library. XEM libraries are optional, but provide more terminal emulations.
- **XEM Lib Options..** (Right-*𝔸*++): sets the options of the XEM library. See the documentation of that library.

**Note:** an XEM library may draw over the window border on the Workbench.

### Screen Mode.. (Right-*𝔸*+S)

Chooses the screen mode DCTelnet opens: any Amiga screen mode (PAL, NTSC, SuperHiRes, etc.).

With 32 or more colours (AGA 256 colours, or an RTG mode of Picasso96 or CyberGraphX), the menus and windows keep the system colours and the 16 ANSI colours get pens of their own.

On a screen wider than 80 columns, the terminal is 80 columns wide and centred, with black around it.

The screen mode is global: an Address Book entry does not change it.

### Screen Font.. (Right-*𝔸*+F)

Chooses the font DCTelnet uses; the default is topaz.font, but any Amiga font of any size can be used.

On square-pixel screen modes (every RTG mode, for example) topaz is replaced by TopazPro, which is drawn for square pixels. A font that cannot be opened falls back to topaz or TopazPro; the start-up screen names the font in use.

With the ibmcon.device and console.device renderers the font changes in place, without closing the screen or the window; the built-in and XEM renderers reopen the display. The BBS is told the new terminal size.

While connected, a font or palette you choose is used for the rest of the session, but is not saved. To keep it for this BBS, use **Save Settings to Address Book Entry**.

### Screen Palette.. (Right-*𝔸*+-)

Opens the palette editor for the 16 ANSI colours: the colours in ANSI order with their names and Red, Green and Blue sliders. The terminal shows the change at once.

- **Use**: keeps the new colours.
- **Default**: sets the standard ANSI colours.
- **Cancel**: restores the colours from before.

On the Workbench the editor needs the ibmcon.device renderer and Kickstart 3.0 (V39).

### Full-screen (Right-*𝔸*+W)

When on, DCTelnet opens its own screen. When off, it opens a window on the Workbench screen.

The Workbench window opens 80x25 characters in size, unless **Snapshot Windows** saved a size. You can resize it, but not wider than 80 columns (40 in PETSCII Mode): BBS screens are drawn for 80 columns. The BBS is told the new size after every resize.

This option is global: an Address Book entry does not change it.

**Note:** the Packet Window and the LEDs cannot be used on the Workbench.

### Title Bar (Right-*𝔸*+R)

Shows or hides the title bar at the top of DCTelnet's screen. The menus stay available with the right mouse button.

### Tool Bar (Right-*𝔸*+4)

Shows icons at the top of the window for quick access to Connect, Disconnect, Address Book, Information, Upload, Download and Quit.

The icons are in the `SCIcons` (full screen) and `WBIcons` (Workbench) drawers and use standard file names. They are Project icons, so you can edit them with any icon editor.

### 132 Columns

Makes the terminal 132 columns wide instead of 80 (Unix hosts, wide BBS menus). The Workbench window widens as far as the screen allows; on DCTelnet's own screen the terminal is centred. The BBS is told the width. Needs the ibmcon.device renderer: with another renderer the item is disabled and the terminal stays 80 columns.

### LEDs (Right-*𝔸*+I)

Shows LEDs in the top right corner of the screen, emulating the carrier detect and receive lights of a modem.

### Response Time

Shows in the title bar the time between your last key press and the BBS's answer, in milliseconds, and the size of that answer in bytes. Useful to compare renderers and connections.

### Snapshot Windows (Right-*𝔸*+$)

Saves the position and size of the windows, so they open in the same place next time.

## Login menu

### Send Username (Right-*𝔸*+N)

Sends the username of the current Address Book entry to the site.

### Send Password (Right-*𝔸*+P)

Sends the password of the current Address Book entry to the site.

## ARexx port

DCTelnet has an ARexx port named **DCTELNET.1** (a second DCTelnet running at the same time is DCTELNET.2, and so on). Commands:

- `CONNECT host [port]`: connects (port 23 when left out).
- `DISCONNECT`: disconnects, or stops a waiting redial.
- `SEND text`: sends text as it is. `\r` is Return, `\e` ESC.
- `SENDLN text`: sends text and Return.
- `WAITFOR text [secs]`: returns when the BBS has sent text (colour codes in it do not matter). RC 5 when it did not come in secs seconds (30 when left out).
- `CAPTURE file | OFF`: starts or stops Capture to File.
- `GETSTATUS`: RESULT is "CONNECTED host port" or "DISCONNECTED" (use OPTIONS RESULTS).
- `QUIT`: quits DCTelnet.

In a PETSCII session, SEND and SENDLN send letters as a C64 keyboard types them, the same as Send Password and the login macro, so text written in ordinary capitals and lower case arrives as typed.

Text with spaces goes in double quotes. RC 10: an unknown command, a missing argument, or SEND without a connection.

Example (DCTelnet's `Rexx` drawer has `Login.rexx`):

```rexx
options results
address 'DCTELNET.1'
'CONNECT bbs.example.com 23'
'WAITFOR "Name:"'
'SENDLN "guest"'
```
