#!/bin/sh
# Host-side test of the session hotkeys (hotKey), the lone Ctrl logic
# (CtrlWait), the lines of the session window (sessRow) and the choice of a
# free slot (freeSlot). The code is cut straight out of ESP3270.ino between
# the BEGIN/END SESSION KEY LOGIC markers, so the test always runs what the
# board runs.
# Usage: sh tests/session_keys_test.sh
set -e
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed -n '/BEGIN SESSION KEY LOGIC/,/END SESSION KEY LOGIC/p' "$here/../ESP3270.ino" > "$work/logic.h"
[ -s "$work/logic.h" ] || { echo "FAIL: logic block not found"; exit 1; }
cat > "$work/t.cpp" <<'CPP'
#include <cstdio>
#include <cstring>
#include <string>
#include "logic.h"
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)

// Types keys and writes down what is done: L / R the function of a lone left
// / right Ctrl, k another key, h a hotkey.
static CtrlWait w;
static std::string done;
static void key(int which, bool pressed, bool ctrl, bool hot = false) {
  int act = w.step(which, pressed, ctrl, hot);
  if (act & KA_LEFT) done += 'L';
  if (act & KA_RIGHT) done += 'R';
  if (act & KA_SELF) done += hot ? 'h' : 'k';
}
static void start() { w = CtrlWait(); done = ""; }
static const int L = 0, R = 1, K = -1;

static std::string row(int num, bool here, const char* name, const char* host, unsigned port, bool tls, const char* st, bool bell) {
  char b[SW_TEXT + 1];
  memset(b, '#', sizeof b);
  sessRow(b, num, here, name, host, port, tls, st, bell);
  return b;
}

int main() {
  const int limits[] = {1, 4, 8};
  for (int max : limits) {
    for (int d = 1; d <= 8; d++) {
      CHECK(hotKey(true, false, false, d, max) == (d <= max ? d : HK_UNUSED));
      CHECK(hotKey(false, false, false, d, max) == HK_NONE);   // a plain digit
      CHECK(hotKey(false, true, false, d, max) == HK_NONE);    // Alt+digit: PA key
      CHECK(hotKey(true, true, false, d, max) == HK_NONE);     // Ctrl+Alt+digit too
    }
    CHECK(hotKey(false, true, true, 0, max) == HK_WINDOW);     // Alt+F5
    CHECK(hotKey(false, false, true, 0, max) == HK_NONE);      // F5 is PF5
    CHECK(hotKey(true, false, true, 0, max) == HK_NONE);       // Ctrl+F5
    CHECK(hotKey(true, false, false, 0, max) == HK_NONE);      // Ctrl+letter
  }

  // Alone: on release, once, however long it is held
  start(); key(R, true, true); CHECK(done == ""); key(R, false, false); CHECK(done == "R");
  start(); key(L, true, true); key(L, false, false); CHECK(done == "L");
  start(); for (int i = 0; i < 5; i++) key(R, true, true);
  key(R, false, false); CHECK(done == "R");
  // Ctrl+2: only the hotkey, with either Ctrl, also twice in a row
  start(); key(R, true, true); key(K, true, true, true); key(K, false, true); key(R, false, false); CHECK(done == "h");
  start(); key(L, true, true); key(K, true, true, true); key(R, true, true); key(K, true, true, true);
  key(L, false, true); key(R, false, false); CHECK(done == "hh");
  start(); key(R, true, true); key(K, true, true, true); key(K, false, true); key(K, true, true, true); key(R, true, true);
  key(R, false, false); CHECK(done == "hh");               // a repeat after the hotkey does not arm it again
  // Typing fast: ENTER goes first, then the next key
  start(); key(R, true, true); key(K, true, true); key(R, false, false); key(K, false, false); CHECK(done == "Rk");
  // Key up of an earlier key does not count as another key
  start(); key(K, true, false); key(R, true, true); key(K, false, true); key(R, false, false); CHECK(done == "kR");
  // Both Ctrls, in the order typed
  start(); key(R, true, true); key(L, true, true); key(R, false, true); key(L, false, false); CHECK(done == "RL");
  // A missed release does not block the key for good
  start(); key(R, true, true); key(K, true, false); CHECK(done == "Rk");
  key(R, true, true); key(R, false, false); CHECK(done == "RkR");

  // Window lines: always the same width, nothing runs into the next field
  CHECK(strlen(SW_HEAD) == SW_TEXT);
  std::string r = row(2, true, "MVS-TK5", "tk5.example.com", 3270, true, "Connected", true);
  CHECK(r.size() == SW_TEXT);
  CHECK(r == " * 2  MVS-TK5               tk5.example.com:3270      TLS  Connected  bell");
  std::string head(SW_HEAD);
  CHECK(head.find('#') == 3 && r[3] == '2');
  CHECK(head.find("Name") == r.find("MVS") && head.find("Host") == r.find("tk5."));
  CHECK(head.find("TLS") == r.find("TLS") && head.find("State") == r.find("Connected"));
  std::string lng = row(4, false, "a-name-of-23-characters", "a.very.long.host.name.that.does.not.fit.example.com", 65535, true, "Connecting", true);
  CHECK(lng.size() == SW_TEXT);
  CHECK(lng.find(":65535 TLS  Connecting bell") != std::string::npos);   // the port stays visible
  CHECK(lng.substr(26, 2) == "  ");
  std::string none = row(3, false, "", "old.host", 23, false, "Empty", false);
  CHECK(none.size() == SW_TEXT && none.find("old") == std::string::npos && none[6] == '-');

  // Slot for a new connection
  const bool no[4] = {false, false, false, false};
  const bool e2[4] = {false, false, true, true}, d0[4] = {true, false, false, false};
  CHECK(freeSlot(e2, d0, 4) == 2);                         // an empty one before a dropped one
  CHECK(freeSlot(no, d0, 4) == 0);
  CHECK(freeSlot(no, no, 4) == -1);
  CHECK(freeSlot(e2, no, 2) == -1);                        // only the slots in use count
  if (fails) { printf("%d failure(s)\n", fails); return 1; }
  printf("session keys and window: all tests passed\n");
  return 0;
}
CPP
c++ -std=c++11 -Wall -Wextra -Werror -I"$work" -o "$work/t" "$work/t.cpp"
"$work/t"
