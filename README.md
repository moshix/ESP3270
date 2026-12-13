ESP3270
USER GUIDE  •  Version 3.1.3 / Build 73  •  by Moshix
A standalone Wi-Fi TN3270 terminal for Hercules, MVS-TK5 and other TN3270 hosts, using a VGA display and PS/2 keyboard.
1. Hardware and installation
TTGO VGA32 v1.2 or v1.4 (both tested), VGA monitor, PS/2 keyboard in port 0; optional speaker or headphones on the audio jack. PSRAM is not required.
Open ESP3270.ino in Arduino IDE. Select ESP32 Dev Module, ESP32 core 2.0.x, FabGL 1.0.9 and the LibSSH-ESP32 library, with Partition Scheme "Huge APP (3MB No OTA)" (the SSH code needs the room). Disable PSRAM on boards without it. Keep FabGL’s default minimum free block of 40000; no library edits are required. Compile and upload. Serial diagnostics: 115200 baud.
2. Connect to a host
On first boot the WiFi window opens over the host list. Choose Scan to pick a network from the list, or type the network name (hidden networks too); type the password (F2 or the Show tick box shows it) and choose Connect. Open networks need no password. Forget removes the saved WiFi network; credentials are stored in flash in plain text.
After the boot screen the board shows Connect to a Host: the saved hosts, the last-used one selected. Up/Down chooses and Enter connects; A adds, E edits, D/Delete removes (confirm with Y). Save up to 16 named hosts with hostname/IP and port. Forum3270 (www.moshix.tech:2300) is supplied as an editable entry. The host list comes back when a session ends or cannot connect; during a session F3 there returns to it.
All other settings are in Setup and Utility: press Alt+F12 (or Ctrl+Alt+W) at any time. It is laid out like the IBM 3483 setup: move the cursor to a selection and press ENTER; F3 exits (back to the session, or to the host list). Its items: Setup display, Setup sound, Setup WiFi, Set password, AID key mapping, Keyboard map, Help, Connect to a host, and with a session Resume session and Disconnect session.
Setup display and Setup sound are the two pages of Customization (F8 forward, F7 backward). Each setting shows its choices in a row, the current one in yellow. Up/Down and Left/Right only move the cursor; SPACEBAR selects the choice under it, which is saved at once.
3. Display and fonts
640 × 480 VGA at 60 Hz (the monitor's own aspect; there is no aspect setting), eight colours, 80 columns and 24, 32 (default) or 43 rows. Setup display (Customization page 1): Screen rows x columns (applies from the next connection), Terminal font (IBM 3483 default, IBM 3472, FabGL), Cursor shape and blinking, and dots in empty input-field places. IBM ROM-derived glyphs are adapted to eight-pixel cells; height is automatic. Menus retain FabGL.
Supports reverse video, underlining, aligned input cursor and single-character fields; non-display fields hide text and underlining. Status line shows lock, insert mode, connection, cursor position and errors. Blinking text is not supported.

4. Sound settings
Setup sound (Customization page 2): Alarm (bell or screen flash), Bell volume (0, 25, 50, 75, 100%), Key click (yes/no), Key click volume (0–100% in the same steps), Key click frequency (250, 450, 800, 1200, 2000 Hz) and duration (2, 4, 6, 10, 20 ms). Selecting a sound choice plays it. The bell alternates 1200/800 Hz for 240 ms.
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
Alt+F12 / Ctrl+Alt+W	Setup and Utility
Alt+F6 / Alt+F8	SSH / telnet VT100 screen (once: back to 3270, twice quickly: close)
Alt+F9 / F10 / F11	Ping / RPN calculator / session info
Alt+F1	Drone Picket: a small original shooter game (Left/Right, Space fires, P pauses, Esc quits); sessions keep running
Alt+F2	AID keypad: choose any AID key with the arrows, Enter sends it
Alt+F3	Cursor: green block or underscore, blinking or steady; small dots in empty input-field positions (SPACEBAR changes; locked while the admin password is not yet typed)
AID key mapping	Setup and Utility: choose which AID each F-key, PgUp/PgDn, Alt+1-3, Esc and right Ctrl sends (all keys on one screen in two columns; Up/Down within a column, Left/Right between columns; SPACEBAR next AID, Backspace previous, D default, R reset all; a changed key shows in yellow)
TLS	Per saved host ("Use TLS"). The host certificate is remembered on the first connection; a changed certificate is refused until the host is edited and "New cert" ticked
SSH admin server	Set a password with Set password in Setup and Utility (a window: type it twice; both empty removes it), then: ssh admin@<board IP> (type help)
Admin password	When an admin password is set, changing any setting (adding, editing or deleting hosts; WiFi; any Customization choice; the password; AID key mapping; Alt+F3) first asks for it. It is asked once per boot: once typed, settings stay unlocked until the board restarts
6. Protocol and troubleshooting
Advertises IBM-3278-2-E, -3-E or -4-E according to screen size. The 24-row extended identification resolves the tested MVS-TK5 login issue. Some Hercules consoles force 24 rows. Supports TN3270 Telnet binary/EOR, standard read/write commands, structured-field queries and extended colour/highlight attributes.
TLS and TN3270E are not implemented in this build. APL/graphic escape, light pen, printing, partitions and graphics are unsupported. Use a trusted network. If a host fails, verify address, port and screen mode; inspect serial diagnostics.
Font source: https://github.com/moshix/ibm3483 (ROM-derived bitmaps; redistribution permissions not verified).
