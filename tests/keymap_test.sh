#!/bin/sh
# Host-side test of the AID key mapping: factory functions, AID codes and
# loading a saved map (aidDefault, aidCode, keymapKeys, keymapFill). The code
# is cut straight out of ESP3270.ino between the BEGIN/END KEYMAP LOGIC
# markers, so the test always runs what the board runs.
# Usage: sh tests/keymap_test.sh
set -e
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed -n '/BEGIN KEYMAP LOGIC/,/END KEYMAP LOGIC/p' "$here/../ESP3270.ino" > "$work/logic.h"
[ -s "$work/logic.h" ] || { echo "FAIL: logic block not found"; exit 1; }
cat > "$work/t.cpp" <<'CPP'
#include <cstdint>
#include <cstdio>
#include <cstring>
#include "logic.h"
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)
static bool factory(int from, int to) {
  for (int i = from; i < to; i++) if (keyAid[i] != aidDefault(i)) return false;
  return true;
}
int main() {
  // Factory functions
  CHECK(aidDefault(0) == 6 && aidDefault(23) == 29);      // F1 = PF1, Shift+F12 = PF24
  CHECK(aidDefault(31) == 2 && aidDefault(32) == 1);      // Esc = CLEAR, Right Ctrl = ENTER
  CHECK(!strcmp(AK_NAME[33], "Insert") && aidDefault(33) == AIDC_INS);
  CHECK(!strcmp(AK_NAME[34], "End") && aidDefault(34) == AIDC_EEOF);
  CHECK(!strcmp(AK_NAME[35], "Ctrl+I") && aidDefault(35) == AIDC_INS);
  CHECK(!strcmp(AK_NAME[36], "Ctrl+K") && aidDefault(36) == AIDC_EEOF);
  for (int i = 0; i < AK_COUNT; i++) CHECK(aidDefault(i) < AIDC_COUNT);

  // Names: one per choice, at most 5 characters (the column on the screen)
  for (int c = 0; c < AIDC_COUNT; c++) CHECK(AIDC_NAME[c] && strlen(AIDC_NAME[c]) <= 5);
  CHECK(!strcmp(AIDC_NAME[AIDC_INS], "INS") && !strcmp(AIDC_NAME[AIDC_EEOF], "EEOF"));

  // AID codes: INS and EEOF are no AIDs and must not read past AID_PF
  CHECK(aidCode(1) == AID_ENTER && aidCode(2) == AID_CLEAR && aidCode(4) == AID_PA2);
  CHECK(aidCode(6) == AID_PF[0] && aidCode(29) == AID_PF[23]);
  CHECK(aidCode(0) == AID_NONE);
  for (int c = AIDC_INS; c < 256; c++) CHECK(aidCode((uint8_t)c) == AID_NONE);

  // Sizes of saved maps
  CHECK(keymapKeys(33) == 33 && keymapKeys(35) == 35 && keymapKeys(37) == 37);
  CHECK(keymapKeys(0) == 0 && keymapKeys(32) == 0 && keymapKeys(34) == 0 && keymapKeys(36) == 0 && keymapKeys(38) == 0);

  // A map from before 3.2.0: every key kept, the four editing keys added
  memset(keyAid, 0xEE, sizeof keyAid);
  for (int i = 0; i < 33; i++) keyAid[i] = (uint8_t)(29 - i % 30);
  keymapFill(keyAid, 33);
  for (int i = 0; i < 33; i++) CHECK(keyAid[i] == 29 - i % 30);
  CHECK(factory(33, AK_COUNT));
  // A map from build 74: Insert and End kept, Ctrl+I and Ctrl+K added
  keyAid[33] = 0; keyAid[34] = 6; keyAid[35] = keyAid[36] = 0xEE;
  keymapFill(keyAid, 35);
  CHECK(keyAid[33] == 0 && keyAid[34] == 6 && factory(35, AK_COUNT));
  // A full map, with the new functions on other keys
  for (int i = 0; i < AK_COUNT; i++) keyAid[i] = 0;
  keyAid[0] = AIDC_EEOF; keyAid[34] = 6;
  keymapFill(keyAid, AK_COUNT);
  CHECK(keyAid[0] == AIDC_EEOF && keyAid[1] == 0 && keyAid[33] == 0 && keyAid[34] == 6 && keyAid[36] == 0);
  // One damaged value: only that key goes back
  keyAid[5] = AIDC_COUNT; keyAid[6] = 0xFF;
  keymapFill(keyAid, AK_COUNT);
  CHECK(keyAid[5] == aidDefault(5) && keyAid[6] == aidDefault(6) && keyAid[0] == AIDC_EEOF);
  // Nothing saved or an unknown size: the factory map
  memset(keyAid, 1, sizeof keyAid);
  keymapFill(keyAid, 0);
  CHECK(factory(0, AK_COUNT));
  if (fails) { printf("%d failure(s)\n", fails); return 1; }
  printf("key mapping: all tests passed\n");
  return 0;
}
CPP
c++ -std=c++11 -Wall -Wextra -Werror -I"$work" -o "$work/t" "$work/t.cpp"
"$work/t"
