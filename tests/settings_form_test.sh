#!/bin/sh
# Host-side test of the WiFi / admin password / unlock window logic and the
# Setup / Customization screens (formStep, wfCheck, apCheck, hostKeyNeedsPw,
# setupItemNeedsPw, czNearest, czStep, the CZ layout table). The code is cut straight out of
# ESP3270.ino between the BEGIN/END SETTINGS FORM LOGIC markers, so the test
# always runs what the board runs. It also checks that every fixed text the
# windows print fits their 60-column text area (column 10..69, inside 79).
# Usage: sh tests/settings_form_test.sh
set -e
here=$(cd "$(dirname "$0")" && pwd)
ino="$here/../ESP3270.ino"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed -n '/BEGIN SETTINGS FORM LOGIC/,/END SETTINGS FORM LOGIC/p' "$ino" > "$work/logic.h"
[ -s "$work/logic.h" ] || { echo "FAIL: logic block not found"; exit 1; }
cat > "$work/t.cpp" <<'CPP'
#include <cstdio>
#include <cstring>
#include "logic.h"
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)
int main() {
  // Field order wraps both ways
  CHECK(formStep(WF_SSID, 1, WF_COUNT) == WF_PASS);
  CHECK(formStep(WF_CANCEL, 1, WF_COUNT) == WF_SSID);
  CHECK(formStep(WF_SSID, -1, WF_COUNT) == WF_CANCEL);
  CHECK(formStep(PW_PASS, -1, PW_COUNT) == PW_CANCEL);
  CHECK(formStep(AP_CANCEL, 1, AP_COUNT) == AP_NEW);

  const char* err = nullptr;
  CHECK(wfCheck("Home", "", &err) == -1);                 // open network
  CHECK(wfCheck("Home", "12345678", &err) == -1);
  CHECK(wfCheck("", "12345678", &err) == WF_SSID && err);
  CHECK(wfCheck("Home", "1234567", &err) == WF_PASS);     // WPA minimum is 8
  CHECK(wfCheck("Home", "x", &err) == WF_PASS);

  CHECK(apCheck("", "", &err) == -1);                     // both empty: server off
  CHECK(apCheck("secret", "secret", &err) == -1);
  CHECK(apCheck("secret", "secreT", &err) == AP_AGAIN);
  CHECK(apCheck("secret", "", &err) == AP_AGAIN);

  // Which keys need the admin password
  CHECK(hostKeyNeedsPw('a', false, false, false));        // add, even with no hosts
  CHECK(hostKeyNeedsPw('A', false, true, false));
  CHECK(hostKeyNeedsPw('e', false, true, false));         // edit a host
  CHECK(!hostKeyNeedsPw('e', false, false, false));       // nothing to edit
  CHECK(hostKeyNeedsPw('d', false, true, false));         // delete
  CHECK(hostKeyNeedsPw(0, true, true, false));            // Delete key
  CHECK(!hostKeyNeedsPw(0, false, true, false));          // arrows: move
  CHECK(!hostKeyNeedsPw('w', false, true, false));        // WiFi is in Setup now
  CHECK(hostKeyNeedsPw('\r', false, false, true));        // Enter on an empty list adds a host
  CHECK(!hostKeyNeedsPw('\r', false, true, true));        // Enter on a host only connects
  CHECK(!hostKeyNeedsPw(0, false, false, false));         // a move key on an empty list
  CHECK(setupItemNeedsPw(SU_WIFI) && setupItemNeedsPw(SU_PASSWORD) && setupItemNeedsPw(SU_AIDMAP));
  CHECK(!setupItemNeedsPw(SU_DISPLAY) && !setupItemNeedsPw(SU_SOUND));   // only SPACEBAR changes there
  CHECK(!setupItemNeedsPw(SU_KEYS) && !setupItemNeedsPw(SU_HELP) && !setupItemNeedsPw(SU_HOSTS));
  CHECK(!setupItemNeedsPw(SU_RESUME) && !setupItemNeedsPw(SU_DISCONNECT));

  // Nearest choice for saved values that are not one of the choices
  CHECK(czNearest(100, CZ_VOL, 5) == 4);
  CHECK(czNearest(60, CZ_VOL, 5) == 2);
  CHECK(czNearest(0, CZ_VOL, 5) == 0);
  CHECK(czNearest(450, CZ_HZ, 5) == 1);
  CHECK(czNearest(100, CZ_HZ, 5) == 0);
  CHECK(czNearest(1900, CZ_HZ, 5) == 4);
  CHECK(czNearest(6, CZ_MS, 5) == 2);
  CHECK(czNearest(13, CZ_MS, 5) == 3);

  // Cursor moves skip headings and stay on their page
  CHECK(czFirst(0) == CZ_ROWS && czFirst(1) == CZ_ALARM);
  CHECK(czStep(CZ_FONT, 1) == CZ_CURSHAPE);               // over the "Cursor" heading
  CHECK(czStep(CZ_CURSHAPE, -1) == CZ_FONT);
  CHECK(czStep(CZ_CURBLINK, 1) == CZ_FLDDOTS);
  CHECK(czStep(CZ_FLDDOTS, 1) == CZ_FLDDOTS);             // last on page 0
  CHECK(czStep(CZ_ROWS, -1) == CZ_ROWS);                  // first on page 0
  CHECK(czStep(CZ_ALARM, -1) == CZ_ALARM);                // page 1 does not go back to page 0
  CHECK(czStep(CZ_CLICKMS, 1) == CZ_CLICKMS);

  // AID key mapping: two columns, every key on its own place, no scrolling
  for (int i = 0; i < AKM_KEYS; i++) {
    CHECK(akRow(i) >= 5 && akRow(i) <= 28);
    for (int j = 0; j < i; j++) CHECK(!(akCol(i) == akCol(j) && akRow(i) == akRow(j)));
  }
  CHECK(akMove(0, 0, 1) == 1);                            // F1 down: F2
  CHECK(akMove(11, 0, 1) == 24);                          // F12 down: PgUp (over the heading)
  CHECK(akMove(32, 0, 1) == 0);                           // Right Ctrl down: wraps to F1
  CHECK(akMove(0, 0, -1) == 32);                          // F1 up: wraps to Right Ctrl
  CHECK(akMove(24, 0, -1) == 11);                         // PgUp up: F12
  CHECK(akMove(23, 0, 1) == 33);                          // Shift+F12 down: Insert (over the heading)
  CHECK(akMove(36, 0, 1) == 12);                          // Ctrl+K down: wraps to Shift+F1
  CHECK(akMove(12, 0, -1) == 36);
  CHECK(akMove(3, 1, 0) == 15);                           // F4 right: Shift+F4
  CHECK(akMove(15, -1, 0) == 3);                          // and back
  CHECK(akMove(30, 1, 0) == 36);                          // Alt+3 right: nearest is Ctrl+K
  for (int i = 0; i < AKM_KEYS; i++) {                    // a full lap down visits every key of the column
    int n = 0, k = i;
    do { k = akMove(k, 0, 1); n++; } while (k != i && n < 100);
    CHECK(n == (akCol(i) ? 16 : 21));
  }

  // Customization layout: every entry fits inside column 78, choices do
  // not touch each other, labels end before their dots, rows are free.
  for (int i = 0; i < CZ_COUNT; i++) {
    const CzItem& c = CZ[i];
    CHECK(c.page >= 0 && c.page < CZ_PAGES);
    CHECK(c.row >= 4 && c.row <= 27);                     // between instruction and message line
    CHECK(4 + c.indent + (int)strlen(c.label) < CZ_COL - 2);
    for (int k = 0; k < c.n; k++) {
      CHECK((int)strlen(c.ch[k]) < c.cw);                 // at least one blank before the next
      CHECK(CZ_COL + k * c.cw + (int)strlen(c.ch[k]) <= 78);
    }
    for (int j = 0; j < i; j++) CHECK(!(CZ[j].page == c.page && CZ[j].row == c.row));
  }

  // Error texts fit the window message line (60 columns)
  const char* e[4];
  wfCheck("", "", &e[0]); wfCheck("n", "1", &e[1]); apCheck("a", "b", &e[2]);
  e[3] = "Could not connect - check the password and signal";
  for (int i = 0; i < 4; i++) CHECK(strlen(e[i]) <= 60);
  if (fails) { printf("%d failure(s)\n", fails); return 1; }
  printf("settings form logic: all tests passed\n");
  return 0;
}
CPP
c++ -std=c++11 -Wall -Wextra -Werror -I"$work" -o "$work/t" "$work/t.cpp"
"$work/t"

# Fixed strings given to dlgLine() / dlgTitle() / dlgButton(): text area is
# 60 columns (title 65), so nothing reaches past column 72 of the window.
bad=0
grep -o 'dlgLine([^"]*"[^"]*"' "$ino" | sed 's/^[^"]*"//; s/"$//' > "$work/lines"
grep -o ': "[^"]*", Color::BrightCyan)' "$ino" | sed 's/^: "//; s/", Color.*//' >> "$work/lines"
while IFS= read -r l; do
  n=$(printf '%s' "$l" | wc -c | tr -d ' ')
  if [ "$n" -gt 60 ]; then echo "FAIL: $n columns: $l"; bad=1; fi
done < "$work/lines"
[ $bad -eq 0 ] || exit 1
echo "settings window texts: all fit in 60 columns ($(wc -l < "$work/lines" | tr -d ' ') checked)"

# Menu lines (mline) and screen frames (mframe) start in column 1 and must
# end by column 78: 78 characters at most.
grep -o 'mline([^"]*"[^"]*"' "$ino" | sed 's/^[^"]*"//; s/"$//' > "$work/mlines"
grep -o 'mframe([^;]*' "$ino" | grep -o '"[^"]*"' | sed 's/^"//; s/"$//' >> "$work/mlines"
while IFS= read -r l; do
  n=$(printf '%s' "$l" | wc -c | tr -d ' ')
  if [ "$n" -gt 78 ]; then echo "FAIL: $n columns: $l"; bad=1; fi
done < "$work/mlines"
[ $bad -eq 0 ] || exit 1
echo "menu screen texts: all fit in 78 columns ($(wc -l < "$work/mlines" | tr -d ' ') checked)"
