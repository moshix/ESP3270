#!/bin/sh
# Host-side test of the add/edit host form logic (hfStep, hfCheck).
# The code is cut straight out of ESP3270.ino between the BEGIN/END HOST
# FORM LOGIC markers, so the test always runs what the board runs.
# Usage: sh tests/host_form_test.sh
set -e
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed -n '/BEGIN HOST FORM LOGIC/,/END HOST FORM LOGIC/p' "$here/../ESP3270.ino" > "$work/logic.h"
[ -s "$work/logic.h" ] || { echo "FAIL: logic block not found"; exit 1; }
cat > "$work/t.cpp" <<'CPP'
#include <cstdio>
#include <cstring>
#include "logic.h"
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)
int main() {
  // Field order, with and without the "New cert" row
  CHECK(hfStep(HF_NAME, 1, false) == HF_HOST);
  CHECK(hfStep(HF_TLS, 1, false) == HF_SAVE);      // New cert skipped
  CHECK(hfStep(HF_TLS, 1, true) == HF_NEWCERT);
  CHECK(hfStep(HF_SAVE, -1, false) == HF_TLS);
  CHECK(hfStep(HF_SAVE, -1, true) == HF_NEWCERT);
  CHECK(hfStep(HF_CANCEL, 1, false) == HF_NAME);   // wraps forward
  CHECK(hfStep(HF_NAME, -1, false) == HF_CANCEL);  // wraps back
  // A full lap visits every shown field once
  int n = 0, s = HF_NAME; do { s = hfStep(s, 1, false); n++; } while (s != HF_NAME);
  CHECK(n == HF_COUNT - 1);

  int port = 0; const char* err = nullptr;
  CHECK(hfCheck("Forum", "www.moshix.tech", "2300", &port, &err) == -1 && port == 2300);
  CHECK(hfCheck("", "h", "23", &port, &err) == HF_NAME && err);
  CHECK(hfCheck("n", "", "23", &port, &err) == HF_HOST);
  CHECK(hfCheck("n", "h", "", &port, &err) == HF_PORT);
  CHECK(hfCheck("n", "h", "0", &port, &err) == HF_PORT);
  CHECK(hfCheck("n", "h", "65536", &port, &err) == HF_PORT);
  CHECK(hfCheck("n", "h", "99999", &port, &err) == HF_PORT);
  CHECK(hfCheck("n", "h", "65535", &port, &err) == -1 && port == 65535);
  CHECK(hfCheck("n", "h", "1", &port, &err) == -1 && port == 1);
  CHECK(hfCheck("n", "h", "12a", &port, &err) == HF_PORT);
  // Error texts fit the window line (hfErr[48])
  const char* e[3]; hfCheck("", "h", "1", &port, &e[0]); hfCheck("n", "", "1", &port, &e[1]); hfCheck("n", "h", "0", &port, &e[2]);
  for (int i = 0; i < 3; i++) CHECK(strlen(e[i]) < 48);
  if (fails) { printf("%d failure(s)\n", fails); return 1; }
  printf("host form logic: all tests passed\n");
  return 0;
}
CPP
c++ -std=c++11 -Wall -Wextra -Werror -I"$work" -o "$work/t" "$work/t.cpp"
"$work/t"
