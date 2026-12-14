# ESP3270

**A real IBM 3270 terminal you can build for the price of a pizza.**

ESP3270 turns a small ESP32 VGA board into a standalone TN3270
terminal. Plug in a VGA monitor and a PS/2 keyboard, join your WiFi,
and you are logged on to a mainframe: a Hercules MVS or z/OS system,
MVS-TK5, a TN3270 gateway, or a 3270 BBS such as Forum3270. No PC
and no emulator software are needed.

It looks and feels like the real thing: IBM 3483 and 3472 terminal
fonts, the 3270 colours, PF and PA keys, and a setup screen modelled
on the IBM 3483.

> ESP3270 was originally developed by
> [Centar2007](https://github.com/centar2007/ESP3270).
> This version adds the extensions by Moshix: TLS, SSH, the IBM
> fonts, the setup screens, AID key mapping and much more.

Current version: **3.1.3 (Build 73)**

---

## Contents

1. [What it can do](#what-it-can-do)
2. [What you need](#what-you-need)
3. [Installing the firmware](#installing-the-firmware)
4. [First start](#first-start)
5. [Connecting to a host](#connecting-to-a-host)
6. [Setup and Utility](#setup-and-utility)
7. [Keyboard](#keyboard)
8. [Extra tools (Alt+F keys)](#extra-tools-altf-keys)
9. [Security](#security)
10. [Troubleshooting](#troubleshooting)
11. [Limits](#limits)
12. [Credits](#credits)

---

## What it can do

- **TN3270 terminal** that identifies as an IBM 3278 model 2, 3 or 4
  (24, 32 or 43 rows by 80 columns).
- **Eight 3270 colours**, reverse video, underlining and hidden
  (non-display) fields, plus a status line at the bottom.
- **IBM 3483 and IBM 3472 fonts**, as well as the standard FabGL font.
- **Up to 16 saved hosts**, chosen from a list at start-up.
- **TLS** for each saved host, with the server's certificate
  remembered on first use.
- **VT100 screen** for SSH (Alt+F6) or telnet (Alt+F8) sessions to
  Unix hosts, alongside your 3270 session.
- **SSH admin server**, so you can manage the board remotely.
- **AID key mapping**: decide which 3270 key each PC key sends.
- **Handy tools**: ping, an RPN calculator, session info and a small
  game, each in a pop-up window over your session.
- **Sound**: bell and key click, with adjustable volume, pitch and
  length.
- **Admin password** to lock the settings.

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

The host list appears at every start. The host you used last is
already selected.

| Key | Action |
|-----|--------|
| Up / Down | Choose a host |
| Enter | Connect |
| A | Add a host |
| E | Edit the selected host |
| D or Delete | Delete the selected host (confirm with Y) |

Each host has a name, a host name or IP address, a port and a
*Use TLS* box. **Forum3270** (`www.moshix.tech`, port 2300) is
already in the list, and you can edit it.

When a session ends or a connection fails, you return to the host
list. You can also get there during a session through Setup and
Utility.

---

## Setup and Utility

Press **Alt+F12** (or **Ctrl+Alt+W**) at any time, even during a
session. Like on an IBM 3483, you move the cursor to an item and
press **Enter**. **F3** takes you back.

| Item | What it does |
|------|--------------|
| Setup display | Screen size, font, cursor, dots in input fields |
| Setup sound | Bell and key click |
| Setup WiFi | Change or forget the WiFi network |
| Set password | Set or remove the admin password |
| AID key mapping | Choose which 3270 key each PC key sends |
| Keyboard map | Show the keyboard layout |
| Help | List all keys |
| Connect to a host | Back to the host list |
| Resume / Disconnect session | Only while a session is open |

### Customization (display and sound)

*Setup display* and *Setup sound* are the two pages of
Customization (F8 goes to the next page, F7 to the previous one).
Each setting shows its choices in a row, and the current choice is
yellow. The arrow keys move the cursor, and **Space** selects the
choice under it. Each change is saved at once.

**Display**

- **Screen size:** 24, 32 (default) or 43 rows by 80 columns. A new
  size applies from the next connection.
- **Font:** IBM 3483 (default), IBM 3472 or FabGL.
- **Cursor:** block or underscore, blinking or steady.
- **Dots** in the empty places of input fields: on or off.

**Sound**

- **Alarm:** a beep, or a flash of the screen.
- **Bell volume:** 0, 25, 50, 75 or 100 %.
- **Key click:** on or off, with its own volume, pitch
  (250 to 2000 Hz) and length (2 to 20 ms).

Selecting a sound setting plays it, so you hear what you chose.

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

You can change all of these under **AID key mapping** in Setup and
Utility. All keys are on one screen in two columns. **Space** picks
the next function and **Backspace** the previous one, **D** restores
a key's default and **R** resets all keys. A changed key is shown in
yellow.

### Editing keys

| PC key | Action |
|--------|--------|
| Tab / Shift+Tab | Next / previous input field |
| Home | First input field |
| End | Erase to the end of the field |
| Insert | Insert mode on or off |
| Backspace | Delete the character to the left |
| Delete | Delete the character at the cursor |
| Arrow keys | Move the cursor |

---

## Extra tools (Alt+F keys)

These open over your 3270 session, and the session keeps running.

| Key | Tool |
|-----|------|
| Alt+F1 | **Drone Picket**, a small shooting game (Left/Right move, Space fires, P pauses, Esc quits) |
| Alt+F2 | **AID keypad:** pick any 3270 key with the arrows and send it with Enter |
| Alt+F3 | **Cursor:** shape, blinking and input-field dots |
| Alt+F6 | **SSH** VT100 screen |
| Alt+F8 | **Telnet** VT100 screen |
| Alt+F9 | **Ping** |
| Alt+F10 | **RPN calculator** |
| Alt+F11 | **Session info** |
| Alt+F12 | **Setup and Utility** |

On the SSH or telnet screen, press the same key once to go back to
the 3270 screen, or twice quickly to close the session.

---

## Security

- **TLS:** tick *Use TLS* on a saved host. On the first connection
  the board remembers the server's certificate. If the certificate
  changes later, the board refuses to connect until you edit the
  host and tick *New cert*.
- **Admin password:** set one under *Set password* (type it twice;
  leave both empty to remove it). From then on, any change to the
  settings asks for the password once after each start.
- **SSH admin server:** with an admin password set, you can log on
  with `ssh admin@<board IP address>` and type `help` for the
  commands.
- The WiFi password is stored on the board without encryption.
  Plain TN3270 connections are not encrypted either, so use them
  only on networks you trust.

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
| TLS refused after a server update | Edit the host and tick *New cert*. |

---

## Limits

ESP3270 does not support TN3270E, blinking text, APL and graphic
characters, light pen, printing, partitions or graphics.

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
