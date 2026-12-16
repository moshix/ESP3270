# ESP3270

**A real IBM 3270 terminal you can build for the price of a pizza.**

![Version](https://img.shields.io/badge/version-3.2.1-blue)
![Sessions](https://img.shields.io/badge/live_sessions-4-brightgreen)
![TLS](https://img.shields.io/badge/TLS-yes-yellow)
![SSH](https://img.shields.io/badge/SSH-client_%26_admin-ff69b4)
![Colors](https://img.shields.io/badge/3270_colors-8-red)

<p align="center">
  <img src="docs/img/terminal.png" width="640" alt="A 3270 screen in color on ESP3270">
</p>

Plug in a VGA monitor and a PS/2 keyboard, join your WiFi, and you are
logged on to a mainframe: Hercules MVS or z/OS, MVS-TK5, a TN3270
gateway, or a 3270 BBS such as Forum3270. No PC and no emulator
software are needed.

It looks and feels like the real thing: IBM 3483 and 3472 terminal
fonts, the 3270 colors, PF and PA keys, and a setup screen modelled on
the IBM 3483.

> ESP3270 was originally developed by
> [Centar2007](https://github.com/centar2007/ESP3270).
> This version adds the extensions by Moshix.

Current version: **3.2.1 (Build 76)**

---

## Contents

- [Four hosts at once](#four-hosts-at-once)
- [Tools at your fingertips](#tools-at-your-fingertips)
- [Make it yours](#make-it-yours)
- [Secure when you need it](#secure-when-you-need-it)
- [What you need](#what-you-need)
- [Installing the firmware](#installing-the-firmware)
- [First start](#first-start)
- [Connecting to a host](#connecting-to-a-host)
- [Keyboard](#keyboard)
- [Troubleshooting](#troubleshooting)
- [Limits](#limits)
- [Credits](#credits)

---

## Four hosts at once

Stay logged on to up to **four hosts** and jump between them with one
key. The sessions you are not looking at stay connected and keep
receiving.

<p align="center">
  <img src="docs/img/sessions.png" width="640" alt="The Sessions window, opened with Alt+F5">
</p>

| Key | Action |
|-----|--------|
| **Ctrl+1** to **Ctrl+4** | Go straight to that session |
| **Alt+F5** | Open the Sessions window: see all sessions, switch or disconnect |

- **Open another session:** press the number of an empty one, for
  example Ctrl+2. The host list appears; pick a host. Esc takes you
  back to where you were.
- **Never miss a message:** when a host rings the bell in another
  session, the status line shows which one, for example `S2 bell`.
- **Dropped connections wait for you:** a session that loses its host
  is marked *Dropped*. Switch to it and press Enter to connect again.
- **Connecting doesn't interrupt you:** you can keep working in one
  session while another one connects.
- **Mix and match:** each session can have its own screen size, with
  or without TLS.

---

## Tools at your fingertips

Press **Alt** and a function key. Each tool opens over your session,
and your sessions keep running behind it.

| | |
|:---:|:---:|
| <img src="docs/img/keypad.png" width="400" alt="AID keypad"><br>**Alt+F2: AID keypad**<br>Send any 3270 key, even ones your keyboard lacks | <img src="docs/img/ping.png" width="400" alt="Ping window"><br>**Alt+F9: Ping**<br>Is the host up? Find out without leaving your session |
| <img src="docs/img/calculator.png" width="400" alt="RPN calculator"><br>**Alt+F10: RPN calculator**<br>HP style, with a four-level stack | <img src="docs/img/info.png" width="400" alt="Session information"><br>**Alt+F11: Session info**<br>Address, security, traffic, free memory and your other active sessions |
| <img src="docs/img/game.png" width="400" alt="Drone Picket game"><br>**Alt+F1: Drone Picket**<br>A small shooter for when the batch job takes longer | <img src="docs/img/cursor.png" width="400" alt="Cursor settings"><br>**Alt+F3: Cursor**<br>Block or underscore, blinking, dots in input fields |

| Key | Opens |
|-----|-------|
| Alt+F1 | Drone Picket (Left/Right move, Space fires, P pauses, Esc quits) |
| Alt+F2 | AID keypad |
| Alt+F3 | Cursor and input-field dots |
| **Alt+F5** | **Sessions window** |
| Alt+F6 | **SSH** to a Unix host, on a full VT100 screen |
| Alt+F8 | **Telnet** to a Unix host, on a full VT100 screen |
| Alt+F9 | Ping |
| Alt+F10 | RPN calculator |
| Alt+F11 | Session info |
| **Alt+F12** | **Setup and Utility** |

> [!TIP]
> An SSH or telnet session runs beside your 3270 sessions. Press its
> key once to return to the 3270 screen, or twice quickly to close it.
> Ctrl+1 to Ctrl+4 and Alt+F5 work from there too.

---

## Make it yours

Press **Alt+F12** for Setup and Utility. As on an IBM 3483, move the
cursor to an item and press **Enter**; **F3** takes you back. Each
change is saved at once.

| | |
|:---:|:---:|
| <img src="docs/img/setup.png" width="400" alt="Setup and Utility"><br>**Setup and Utility** | <img src="docs/img/custom-display.png" width="400" alt="Display settings"><br>**Display settings** |
| <img src="docs/img/aidmap.png" width="400" alt="AID key mapping"><br>**AID key mapping** | <img src="docs/img/keymap.png" width="400" alt="Keyboard map"><br>**Keyboard map** |

- **Screen size:** 24, 32 (default) or 43 rows by 80 columns. A new
  size applies from the next connection.
- **Fonts:** IBM 3483 (default), IBM 3472 or FabGL.
- **Cursor:** block or underscore, blinking or steady.
- **Sound:** a bell (or a flash of the screen) and a key click, with
  adjustable volume, pitch and length. You hear each choice as you
  make it.
- **Keys:** decide what each key does. A mappable key can send a PF,
  PA, ENTER or CLEAR key, switch **insert mode**, or **erase to the
  end of the field**. The keyboard map shows your layout in color.

In *AID key mapping*, **Space** picks the next function and
**Backspace** the previous one. **D** restores one key and **R** resets
them all. A key you changed is shown in yellow.

---

## Secure when you need it

- **TLS** for each saved host. On the first connection the board
  remembers the server's certificate. If it changes later, the board
  refuses to connect until you edit the host and tick *New cert*.
- **Admin password** to lock the settings. Once set, any change asks
  for it once after each start. Set it under *Set password*; leave both
  fields empty to remove it.
- **SSH admin:** with an admin password set, manage the board with
  `ssh admin@<board IP address>` and type `help` for the commands.

> [!IMPORTANT]
> The WiFi password is stored on the board without encryption. Plain
> TN3270 and telnet connections aren't encrypted either, so use them
> only on networks you trust.

---

## What you need

| Part | Notes |
|------|-------|
| TTGO VGA32 board, v1.2 or v1.4 | Both versions are tested. It has a VGA port, PS/2 ports, an audio jack and PSRAM. |
| VGA monitor | The picture is 640 × 480 at 60 Hz. |
| PS/2 keyboard | Plug it into keyboard port 0. |
| Speaker or headphones | Optional, for the bell and key click. |
| USB cable | To flash the firmware and power the board. |
| WiFi network | 2.4 GHz. |

---

## Installing the firmware

> [!IMPORTANT]
> **Enable PSRAM** when you build. Without it, the board has too little
> memory left after WiFi starts, and host connections fail.

<details>
<summary><b>Build and upload steps</b></summary>

### With the Arduino IDE

1. Install the **ESP32 board package 2.0.x** (2.0.17 works).
   FabGL does **not** build on version 3.x or later.
2. Install these libraries:
   - **FabGL 1.0.9**
   - **LibSSH-ESP32** (5.10.0 works)
3. Open `ESP3270.ino`.
4. In the **Tools** menu choose:
   - Board: **ESP32 Dev Module**
   - Partition Scheme: **Huge APP (3MB No OTA)**
   - PSRAM: **Enabled**
5. Upload. If the upload fails at the default speed, set
   Upload Speed to **460800**.

### With arduino-cli

The sketch must sit in a folder called `ESP3270`.

```sh
arduino-cli compile \
  --fqbn esp32:esp32:esp32:PSRAM=enabled,PartitionScheme=huge_app \
  --output-dir out .

arduino-cli upload \
  --fqbn esp32:esp32:esp32:PSRAM=enabled,PartitionScheme=huge_app,UploadSpeed=460800 \
  -p <serial port> --input-dir out .
```

> **Important: enable PSRAM.** Without it, the board has too little
> memory left after WiFi starts, and host connections fail. When the
> board starts, the serial log (115200 baud) should show
> `PSRAM: <some number> bytes`, and the number must not be 0.

</details>

---

## First start

1. A short boot screen appears.
2. **The first time only**, the WiFi window opens:
   - Choose **Scan** and pick your network, or type its name
     (hidden networks work too).
   - Type the password (F2 or the *Show* box shows it). Open
     networks need no password.
   - Choose **Connect**. The board remembers the network.
3. The **Connect to a Host** list appears.

---

## Connecting to a host

<p align="center">
  <img src="docs/img/hostlist.png" width="640" alt="The host list">
</p>

The board saves up to **16 hosts**. The list appears at every start,
with the host you used last already selected.

| Key | Action |
|-----|--------|
| Up / Down | Choose a host |
| Enter | Connect |
| A | Add a host |
| E | Edit the selected host |
| D or Delete | Delete the selected host (confirm with Y) |
| F3 or Esc | Back to your session, if one is open |

Each host has a name, a host name or IP address, a port and a
*Use TLS* box. **Forum3270** (`www.moshix.tech`, port 2300) is already
in the list, and you can edit it.

---

## Keyboard

### 3270 keys

| PC key | 3270 function |
|--------|---------------|
| Right Ctrl | ENTER |
| Enter / keypad Enter | New Line (first input field on the next line) |
| Left Ctrl | RESET (unlocks the keyboard) |
| Esc | CLEAR |
| F1 – F12 | PF1 – PF12 |
| Shift + F1 – F12 | PF13 – PF24 |
| Page Up / Page Down | PF7 / PF8 (with Shift: PF19 / PF20) |
| Alt+1 / Alt+2 / Alt+3 | PA1 / PA2 / PA3 |
| Insert or Ctrl+I | Insert mode on or off |
| End or Ctrl+K | Erase to the end of the field |

You can change all of these except Enter and Left Ctrl under
[AID key mapping](#make-it-yours). The Ctrl keys act when you let go of
them, so Ctrl+1 to Ctrl+4 never send ENTER by accident.

### Editing keys

| PC key | Action |
|--------|--------|
| Tab / Shift+Tab | Next / previous input field |
| Home | First input field |
| Backspace | Delete the character to the left |
| Delete | Delete the character at the cursor |
| Arrow keys | Move the cursor |

---

## Troubleshooting

| Problem | What to try |
|---------|-------------|
| Connections fail or drop right away | Make sure the firmware was built with **PSRAM enabled** (see [Installing](#installing-the-firmware)). |
| The upload fails ("serial data stream stopped") | Use upload speed 460800 instead of 921600. |
| The build fails inside FabGL | Use ESP32 board package 2.0.x, not 3.x. |
| The host won't connect | Check the address, the port and the TLS box. Watch the serial log at 115200 baud. |
| The screen always shows 24 rows | Some Hercules consoles force 24 rows; choose 24 rows under Setup display. |
| The keyboard is locked (X in the status line) | Press Left Ctrl (RESET). |
| A session is marked *Dropped* | The host or the network ended it. Switch to it and press Enter to connect again. |
| "Not enough memory" | Disconnect a session with Alt+F5, then try again. |
| TLS refused after a server update | Edit the host and tick *New cert*. |

---

## Limits

- Up to four 3270 sessions, plus one SSH or telnet session.
- SSH needs a lot of memory. With several 3270 sessions open, the board
  may ask you to close one first.
- If WiFi is lost for more than 30 seconds, all sessions are dropped.
- Not supported: TN3270E, blinking text, APL and graphic characters,
  light pen, printing, partitions and graphics.

---

## Credits

- **Original ESP3270:**
  [Centar2007](https://github.com/centar2007/ESP3270)
- **Extensions:** [Moshix](https://github.com/moshix)
- **Graphics and keyboard library:**
  [FabGL](https://github.com/fdivitto/FabGL) by Fabrizio Di Vittorio
- **SSH:** [LibSSH-ESP32](https://github.com/ewpa/LibSSH-ESP32)
- **IBM terminal fonts:**
  [moshix/ibm3483](https://github.com/moshix/ibm3483) (bitmaps taken
  from IBM terminal ROMs; whether they may be redistributed has not
  been checked)

The screenshots were drawn on a computer by ESP3270's own display code.
The hosts, addresses and data in them are made up.
