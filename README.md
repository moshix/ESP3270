ESP3270
USER GUIDE  •  Version 3.0.5 / Build 69  •  by Moshix
A standalone Wi-Fi TN3270 terminal for Hercules, MVS-TK5 and other TN3270 hosts, using a VGA display and PS/2 keyboard.
1. Hardware and installation
TTGO VGA32 v1.2 or v1.4 (both tested), VGA monitor, PS/2 keyboard in port 0; optional speaker or headphones on the audio jack. PSRAM is not required.
Open ESP3270.ino in Arduino IDE. Select ESP32 Dev Module, ESP32 core 2.0.x, FabGL 1.0.9 and the LibSSH-ESP32 library, with Partition Scheme "Huge APP (3MB No OTA)" (the SSH code needs the room). Disable PSRAM on boards without it. Keep FabGL’s default minimum free block of 40000; no library edits are required. Compile and upload. Serial diagnostics: 115200 baud.
2. Connect to a host
On first boot the WiFi window opens over the connection list. Choose Scan to pick a network from the list, or type the network name (hidden networks too); type the password (F2 or the Show tick box shows it) and choose Connect. Open networks need no password. Forget removes the saved WiFi network; credentials are stored in flash in plain text.
Press Alt+F12 (or Ctrl+Alt+W) for the connection menu. Use Up/Down to select and Enter to connect. A adds, E edits, D/Delete removes (confirm with Y), W opens Wi-Fi settings. Save up to eight named hosts with hostname/IP and port. Forum3270 (www.moshix.tech:2300) is supplied as an editable entry.
Subsequent boots connect to the last-used host, or the first saved host. After a crash, connection failure or 30-second Wi-Fi timeout, the menu is available. During a session use Resume session, Esc or Alt+F12 to return; Disconnect session closes it.
3. Display and fonts
640 × 480 VGA at 60 Hz, eight colours, 80 columns and 24, 32 (default) or 43 rows. In Screen size, press Enter to cycle; reconnect to apply. Terminal font is directly below Screen size: Enter or Left/Right cycles IBM 3483 (default), IBM 3472 and FabGL Standard. Preferences are saved. IBM ROM-derived glyphs are adapted to eight-pixel cells; height is automatic. Menus retain FabGL.
Supports reverse video, underlining, aligned input cursor and single-character fields; non-display fields hide text and underlining. Status line shows lock, insert mode, connection, cursor position and errors. Blinking text is not supported.

4. Sound settings
Alarm	Enter toggles bell / screen flash. Left/Right changes bell volume (0–100%, default 100%). Bell alternates 1200/800 Hz for 240 ms.
Key click	Enter toggles on/off (default on). Left/Right changes volume (0–100%, default 100%). Sounds on accepted keystrokes.
Click frequency	100–2000 Hz, 50 Hz steps; default 450 Hz.
Click duration	2–20 ms, 1 ms steps; default 6 ms.
Use Left/Right to adjust and hear an immediate preview; Enter also advances frequency and duration. Audio settings are saved.
5. Keyboard reference
Right Ctrl	ENTER
Enter / KP Enter	New Line (first input field of the next line)
Left Ctrl / Esc	RESET (unlock) / CLEAR
F1–F12 / Shift+F1–F12	PF1–PF12 / PF13–PF24
PgUp / PgDn	PF7 / PF8 (Shift: PF19 / PF20)
Alt+1 / 2 / 3	PA1 / PA2 / PA3
Tab / Shift+Tab / Home	Next / previous / first input field
End / Insert	Erase to end of field / toggle insert
Backspace / Delete	Delete left / at cursor
Arrow keys	Move cursor
Alt+F12 / Ctrl+Alt+W	Open connection menu
Alt+F6 / Alt+F8	SSH / telnet VT100 screen (once: back to 3270, twice quickly: close)
Alt+F9 / F10 / F11	Ping / RPN calculator / session info
Alt+F1	Drone Picket: a small original shooter game (Left/Right, Space fires, P pauses, Esc quits); sessions keep running
Alt+F2	AID keypad: choose any AID key with the arrows, Enter sends it
Alt+F3	Cursor: green block or underscore, blinking or steady; small dots in empty input-field positions
AID key mapping	Setup menu: choose which AID each F-key, PgUp/PgDn, Alt+1-3, Esc and right Ctrl sends
TLS	Per saved host ("Use TLS"). The host certificate is remembered on the first connection; a changed certificate is refused until the host is edited and "New cert" ticked
SSH admin server	Set a password under "SSH admin server" in the menu (a window: type it twice; both empty removes it), then: ssh admin@<board IP> (type help)
Admin password	When an admin password is set, changing any setting in the menu (hosts, WiFi, screen, font, sound, aspect, password, AID key mapping) first asks for it. It is asked once per boot: once typed, settings stay unlocked until the board restarts
6. Protocol and troubleshooting
Advertises IBM-3278-2-E, -3-E or -4-E according to screen size. The 24-row extended identification resolves the tested MVS-TK5 login issue. Some Hercules consoles force 24 rows. Supports TN3270 Telnet binary/EOR, standard read/write commands, structured-field queries and extended colour/highlight attributes.
TLS and TN3270E are not implemented in this build. APL/graphic escape, light pen, printing, partitions and graphics are unsupported. Use a trusted network. If a host fails, verify address, port and screen mode; inspect serial diagnostics.
Font source: https://github.com/moshix/ibm3483 (ROM-derived bitmaps; redistribution permissions not verified).
