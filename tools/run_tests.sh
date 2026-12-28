#!/usr/bin/env bash
# Headless test runner: every tests/test_*.gd must exit 0.
#   bash tools/run_tests.sh              all suites
#   bash tools/run_tests.sh look review  only these
# GODOT=<path> names the engine when "godot" is not on the PATH.
# The suites write, overwrite and delete saves, so they get a throwaway profile. If it does not work, nothing runs.
cd "$(dirname "$0")/../project" || exit 1
godot=${GODOT:-godot}
command -v "$godot" >/dev/null || { echo "Godot was not found. Put it on the PATH or set GODOT=<path>."; exit 2; }
box=$(mktemp -d) && [ -d "$box" ] || { echo "No temporary folder for the test saves."; exit 2; }
trap 'rm -rf "$box"' EXIT
home=$box
command -v cygpath >/dev/null && home=$(cygpath -m "$box")   # Godot on Windows wants C:/...
export PAH_TEST_HOME=$home APPDATA=$home LOCALAPPDATA=$home XDG_DATA_HOME=$home XDG_CONFIG_HOME=$home XDG_CACHE_HOME=$home
timeout 120 "$godot" --headless -s res://tests/probe_home.gd 2>&1 | grep "SAVES ARE SAFE" || { echo "The test saves would not go to $home. Nothing was run."; exit 2; }
if [ $# -gt 0 ]; then suites=("${@/#/tests/test_}"); suites=("${suites[@]/%/.gd}"); else suites=(tests/test_*.gd); fi
fail=0
for t in "${suites[@]}"; do
  [ -f "$t" ] || { echo "== $t does not exist"; fail=1; continue; }
  echo "== $t"; timeout 900 "$godot" --headless -s "res://$t" 2>&1 | grep -E "PASS|FAIL|RESULT|SCRIPT ERROR" ; [ "${PIPESTATUS[0]}" -eq 0 ] || fail=1
done
exit $fail
