#!/bin/sh
# Host-side test of the WiFi / admin password / unlock window logic
# (formStep, wfCheck, apCheck, cfgKey). The code is cut straight out of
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

  // Which keys on the connection list need the admin password
  CHECK(cfgKey(-3, 'a', false, false, false));            // add host
  CHECK(cfgKey(5, 'A', false, false, false));
  CHECK(cfgKey(-1, 'e', false, false, false));            // edit a host
  CHECK(!cfgKey(2, 'e', false, false, false));            // E off a host does nothing
  CHECK(cfgKey(-1, 'd', false, false, false));            // delete
  CHECK(cfgKey(-1, 0, false, false, true));               // Delete key
  CHECK(cfgKey(0, 'w', false, false, false));             // WiFi
  CHECK(!cfgKey(-1, 0, true, false, false));              // Enter on a host connects
  for (int f = 0; f <= 11; f++) CHECK(cfgKey(f, 0, true, false, false));   // add .. AID mapping
  CHECK(!cfgKey(12, 0, true, false, false));              // keyboard map
  CHECK(!cfgKey(13, 0, true, false, false));              // resume
  CHECK(!cfgKey(14, 0, true, false, false));              // disconnect
  for (int f = 4; f <= 9; f++) CHECK(cfgKey(f, 0, false, true, false));    // Left/Right settings
  CHECK(!cfgKey(3, 0, false, true, false));
  CHECK(!cfgKey(-1, 0, false, true, false));
  CHECK(!cfgKey(-1, 'k', false, false, false));           // keyboard map, help: view only
  CHECK(!cfgKey(2, 0, false, false, false));              // Up/Down etc.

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
