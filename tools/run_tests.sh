#!/usr/bin/env bash
# Headless test runner. A suite passes when it exits 0, prints "RESULT OK" and Godot reports no error on the way.
#   bash tools/run_tests.sh              all suites
#   bash tools/run_tests.sh look review  only these
# GODOT=<path> names the engine when "godot" is not on the PATH. LOGS=<folder> names the place for the logs.
# The full output of every suite is kept: builds/test-logs/<time>-<revision>/<suite>.log, with summary.tsv beside it.
# Errors a suite causes on purpose are listed in tools/test_expected_errors.txt; every other one fails the suite.
# The suites write, overwrite and delete saves, so they get a throwaway profile. If it does not work, nothing runs.
cd "$(dirname "$0")/../project" || exit 1
godot=${GODOT:-godot}
command -v "$godot" >/dev/null || { echo "Godot was not found. Put it on the PATH or set GODOT=<path>."; exit 2; }
rev=$(git rev-parse --short HEAD 2>/dev/null || echo norev); [ -z "$(git status --porcelain 2>/dev/null)" ] || rev=$rev-changed
logs=${LOGS:-../builds/test-logs/$(date +%Y%m%d-%H%M%S)-$rev}
mkdir -p "$logs" && logs=$(cd "$logs" && pwd) || { echo "No folder for the logs."; exit 2; }
box=$(mktemp -d) && [ -d "$box" ] || { echo "No temporary folder for the test saves."; exit 2; }
trap 'kill $(jobs -p) 2>/dev/null; wait; rm -rf "$box"' EXIT
home=$box
command -v cygpath >/dev/null && home=$(cygpath -m "$box")   # Godot on Windows wants C:/...
export PAH_TEST_HOME=$home APPDATA=$home LOCALAPPDATA=$home XDG_DATA_HOME=$home XDG_CONFIG_HOME=$home XDG_CACHE_HOME=$home
timeout 120 "$godot" --headless -s res://tests/probe_home.gd > "$logs/_probe_home.log" 2>&1
grep "SAVES ARE SAFE" "$logs/_probe_home.log" || { echo "The test saves would not go to $home. Nothing was run."; exit 2; }
echo "Logs: $logs (revision $rev, $(head -1 "$logs/_probe_home.log" | cut -d- -f1))"
show() { grep -aE "PASS|FAIL|RESULT|SCRIPT ERROR"; }

# judge <suite> <exit code> <seconds> <log>...: the last word on one suite, and its line in summary.tsv
judge() {
  local name=$1 code=$2 secs=$3 why="" allowed errors n; shift 3
  allowed=$(awk -F'\t' -v s="$name" '!/^#/ && $1 == s { print $2 }' ../tools/test_expected_errors.txt)
  errors=$(cat "$@" | grep -aE '^ *((SCRIPT|SHADER|USER|USER SCRIPT|USER SHADER) )?ERROR:|Parse Error|Compile Error' | tr -d '\r')
  [ -z "$allowed" ] || errors=$(grep -avF -- "$allowed" <<< "$errors")
  n=$(grep -c . <<< "$errors")
  [ "$code" -eq 0 ] || why="exit code $code"
  [ "$code" -ne 124 ] || why="out of time"
  tail -n 200 "${@: -1}" | grep -aqE '^RESULT:? OK' || [ "$name" = _probe_code ] || why="${why:+$why, }no RESULT OK"
  [ "$n" -eq 0 ] || why="${why:+$why, }$n engine errors"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$name" "$([ -z "$why" ] && echo OK || echo FAIL)" "$secs" "$(cat "$@" | grep -acE '^ *PASS')" "$n" "$why" >> "$logs/summary.tsv"
  [ -z "$why" ] && return 0
  echo "FAIL suite $name: $why"
  [ "$n" -eq 0 ] || sort <<< "$errors" | uniq -c | sort -rn | head -5
  return 1
}

# life_balance_world lives 360 lives, over an hour in one piece. Each home runs by itself, all at the same time and with
# saves of its own, then one last run reads the parts and judges them. Same seeds, same result.
in_parts() {
  local bad=0 code part pids=() homes files=()
  homes=$(sed -n 's/^const STARTS := \[\(.*\)\].*/\1/p' tests/balance_bot.gd | tr -d '",')
  [ -n "$homes" ] || { echo "FAIL the homes were not found in balance_bot.gd"; return 1; }
  mkdir -p "$box/parts"
  for part in $homes; do
    mkdir -p "$box/$part"
    files+=("$logs/life_balance_world.$part.log")
    ( export APPDATA="$home/$part" LOCALAPPDATA="$home/$part" XDG_DATA_HOME="$home/$part" PART=$part PARTS="$home/parts"
      exec timeout 1500 "$godot" --headless -s "res://$1" > "$logs/life_balance_world.$part.log" 2>&1 ) &
    pids+=($!)
  done
  for part in "${pids[@]}"; do wait "$part" || bad=$?; done
  for part in $homes; do
    show < "$logs/life_balance_world.$part.log"
    grep -q "RESULT: OK" "$logs/life_balance_world.$part.log" || { echo "FAIL the part $part did not finish"; [ $bad -ne 0 ] || bad=1; }
  done
  PART= PARTS="$home/parts" timeout 300 "$godot" --headless -s "res://$1" > "$logs/life_balance_world.log" 2>&1; code=$?
  grep -aE "PASS|FAIL|INFO|RESULT|SCRIPT ERROR" "$logs/life_balance_world.log"
  [ $code -eq 0 ] || bad=$code
  judge life_balance_world $bad $(( $(date +%s) - $2 )) "${files[@]}" "$logs/life_balance_world.log"
}

fail=0
if [ $# -gt 0 ]; then suites=("${@/#/tests/test_}"); suites=("${suites[@]/%/.gd}"); else
  suites=(tests/test_*.gd)
  echo "== every script, shader and scene loads"
  start=$(date +%s); timeout 300 "$godot" --headless -s res://tests/probe_code.gd > "$logs/_probe_code.log" 2>&1; code=$?
  show < "$logs/_probe_code.log"; judge _probe_code $code $(( $(date +%s) - start )) "$logs/_probe_code.log" || fail=1
fi
for t in "${suites[@]}"; do
  name=${t#tests/test_}; name=${name%.gd}
  [ -f "$t" ] || { echo "== $t does not exist"; fail=1; continue; }
  echo "== $t"
  start=$(date +%s)
  if [ "$name" = life_balance_world ]; then in_parts "$t" "$start" || fail=1; continue; fi
  timeout 900 "$godot" --headless -s "res://$t" > "$logs/$name.log" 2>&1; code=$?
  show < "$logs/$name.log"
  judge "$name" $code $(( $(date +%s) - start )) "$logs/$name.log" || fail=1
done
echo "== $(grep -c "$(printf '\tOK\t')" "$logs/summary.tsv") of $(wc -l < "$logs/summary.tsv") passed. Full logs: $logs"
grep -ah "MISSED" "$logs"/*.log | sed 's/^/   over target: /'
exit $fail
