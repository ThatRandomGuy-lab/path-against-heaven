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
trap 'kill $(jobs -p) 2>/dev/null; wait; rm -rf "$box"' EXIT
home=$box
command -v cygpath >/dev/null && home=$(cygpath -m "$box")   # Godot on Windows wants C:/...
export PAH_TEST_HOME=$home APPDATA=$home LOCALAPPDATA=$home XDG_DATA_HOME=$home XDG_CONFIG_HOME=$home XDG_CACHE_HOME=$home
timeout 120 "$godot" --headless -s res://tests/probe_home.gd 2>&1 | grep "SAVES ARE SAFE" || { echo "The test saves would not go to $home. Nothing was run."; exit 2; }
if [ $# -gt 0 ]; then suites=("${@/#/tests/test_}"); suites=("${suites[@]/%/.gd}"); else suites=(tests/test_*.gd); fi
show() { grep -E "PASS|FAIL|RESULT|SCRIPT ERROR"; }

# life_balance_world lives 360 lives, over an hour in one piece. Each home runs by itself, all at the same time and with
# saves of its own, then one last run reads the parts and judges them. Same seeds, same result.
in_parts() {
  local bad=0 part pids=() homes
  homes=$(sed -n 's/^const STARTS := \[\(.*\)\].*/\1/p' tests/balance_bot.gd | tr -d '",')
  [ -n "$homes" ] || { echo "FAIL the homes were not found in balance_bot.gd"; return 1; }
  mkdir -p "$box/parts"
  for part in $homes; do
    mkdir -p "$box/$part"
    ( export APPDATA="$home/$part" LOCALAPPDATA="$home/$part" XDG_DATA_HOME="$home/$part" PART=$part PARTS="$home/parts"
      exec timeout 1500 "$godot" --headless -s "res://$1" > "$box/$part.log" 2>&1 ) &
    pids+=($!)
  done
  for part in "${pids[@]}"; do wait "$part" || bad=1; done
  for part in $homes; do
    show < "$box/$part.log"
    grep -q "RESULT: OK" "$box/$part.log" || { echo "FAIL the part $part did not finish"; bad=1; }
  done
  PART= PARTS="$home/parts" timeout 300 "$godot" --headless -s "res://$1" 2>&1 | grep -E "PASS|FAIL|INFO|RESULT|SCRIPT ERROR"
  [ "${PIPESTATUS[0]}" -eq 0 ] || bad=1
  return $bad
}

fail=0
for t in "${suites[@]}"; do
  [ -f "$t" ] || { echo "== $t does not exist"; fail=1; continue; }
  echo "== $t"
  if [ "$t" = tests/test_life_balance_world.gd ]; then in_parts "$t" || fail=1; continue; fi
  timeout 900 "$godot" --headless -s "res://$t" 2>&1 | show ; [ "${PIPESTATUS[0]}" -eq 0 ] || fail=1
done
exit $fail
