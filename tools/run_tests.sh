#!/usr/bin/env bash
# Headless test runner: every tests/test_*.gd must exit 0.
cd "$(dirname "$0")/../project" || exit 1
fail=0
for t in tests/test_*.gd; do
  echo "== $t"; timeout 300 godot --headless -s "res://$t" 2>&1 | grep -E "PASS|FAIL|RESULT|SCRIPT ERROR" ; [ "${PIPESTATUS[0]}" -eq 0 ] || fail=1
done
exit $fail
