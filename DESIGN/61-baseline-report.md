# 61 · Baseline report (PAH-P1-00)

Measured 2026-12-27 by Claude Code. Scope: section 1.0 of `Path-Against-Heaven-Claude-Code.md`, plan approved by the owner on 2026-12-27. No game code, test or save format was changed.

## Setup
| Item | Value |
|---|---|
| Branch | `ai/phase-1-baseline` |
| Original revision | `6f432e5`, 65 suites |
| Current revision | `5bb0ed7`, 66 suites (adds `test_baseline` and the art refresh of `DESIGN/60`) |
| Engine | Godot 4.8.stable.official.6b1d9928d, headless |
| Machine | Windows 11 Pro 10.0.26100, Ryzen 5 5500 (6 cores) |
| Export targets | Windows and Linux are configured. No export templates were found in the user's Godot folder; no export was tried |
| Saves | Every run had its own temporary `APPDATA`. A probe of `user://` proved it first. The player's `life1.json` and `life1.bak` have the same checksums before and after |

## Result
| | `6f432e5` | `5bb0ed7` |
|---|---|---|
| Green | 62 of 65 | 63 of 66 |
| Red every time | `look`, `talent_events` | the same two |
| Green or red from run to run | `souls` (speed) | the same one |

**No regression was found between the two revisions.** `life_balance_world` counts as green: it does not finish in 900 s in one piece, but passes when run in its own documented parts, one for each home.

## Existing failures
| Suite | Check | Cause | Kind |
|---|---|---|---|
| `talent_events` | "Body 22+: he backs off, no fight" | The test looks for "peach falls out of his hand". Commit `081cbf5` (Style B) rewrote that text | Outdated test |
| `look` | "the title screen says so, and Continue is off" | The test looks for "from an older version". Commit `47fca0c` changed it to "from another version of the game" | Outdated test |
| `souls` | "a month costs … ms", limit 25 | 23.1 to 29.5 ms in four runs, red in two, on both revisions | Limit too close for this machine |
| `life_balance_world` | none | Too long for the 900 s limit of `run_tests.sh` | Runner |

For the two outdated tests the cause was read from the code and the history; no fix was tried.

## Speed, one suite at a time
| Suite | Limit | `6f432e5` | `5bb0ed7` |
|---|---|---|---|
| `bullets`, median p95 | 8 ms | 7.84 / 7.95 | 5.79 / 5.44 |
| `souls`, a month | 25 ms | 29.46 / 23.74 | 26.37 / 23.05 |
| `families`, a month | 32 ms | 21.7 / 20.8 | 21.5 / 20.9 |
| `sim_bench`, p95 | 50 ms | 1.83 / 2.10 | 1.97 / 2.30 |
| `crowd`, worlds 0 / 1 / 2, a month | 40 ms | 26.3 / 25.0 / 32.1 | 32.1 / 24.8 / 30.9 |

The machine was not idle: other programs used 4 to 69 % of the processor just before the runs. Differences of a few milliseconds mean nothing here.

## The old report of 52 of 54 (`d5354b1`)
| Failure then | Now |
|---|---|
| `faces`: unknown mood "tears" in `nights.ink` | Gone. The tag is `weep`, the suite is green |
| `crowd`: 28 ms a month, limit 16 | Green in all three worlds, but only because the limit was raised to 40. At 25 to 32 ms it would still miss the old 16 |

An unfinished set of logs from 2026-12-26 (`builds/art-refresh-suites`) shows 6 red and 5 timed-out suites. Its crowd, families and bullets failures did not come back.

## Fixtures
`project/tests/baseline_fixture.gd` and `test_baseline.gd` cover a seeded world, two slots, a rival, a patient cultivator and a successor. 13 checks are green. Three separate processes gave the same 62 records, byte for byte.

| Record | What it shows |
|---|---|
| Rival, 24 months | Timer runs 2, 1, 0, then a new hunt is chosen while the grudge lasts |
| Patient cultivator | Layer 10 to 11, 12 and 13 without paying; the first payment (300 stones) is the try at the bar of layer 13 |
| Successor | The adult disciple carries on and is still the hero after loading |

## Risks found
1. **`tools/run_tests.sh` can destroy real saves.** `test_look` overwrites and deletes `life1`, `life2` and `life3`; `test_review` does it to `life3`. **Fixed on 2026-12-27, see below.**
2. **`run_tests.sh` hides engine messages.** Several suites print a shader sampler error, and `look` prints "script is gone" errors, while the checks stay green.
3. **Balance, for the owner to judge.** With a typical amount of content, the way to Foundation takes a median of 138 to 157 minutes, against a target of 20 to 30, and leaves 3,800 to 4,800 stones. The suite reports this only as information.

## Not covered
Windows export and native play, Linux, pictures and sound by eye and ear, the Ink build, and phones.

## Commands
```
export APPDATA=<temporary folder>
godot --headless --path project --import
godot --headless --path project -s res://tests/test_<name>.gd
godot --headless --path project -s res://tests/test_crowd.gd -- <0|1|2>
PART=<home> PARTS=<folder> godot --headless --path project -s res://tests/test_life_balance_world.gd   # each home
PARTS=<folder> godot --headless --path project -s res://tests/test_life_balance_world.gd               # then the report
```
Functional suites ran five at a time, speed suites alone. The full output and exit codes are in `builds/baseline-p1-00/` (not in git).

## Proposed next tasks
1. ~~Make the tests safe for real saves~~ (done, see below).
2. ~~Bring the two outdated tests up to date~~ (done 2026-12-28, see the end).
3. ~~Decide the `souls` limit and let the runner use the parts of `life_balance_world`~~ (done 2026-12-28, see the end).

## Follow-up: tests that cannot touch real saves (PAH-P1-00b)
Approved by the owner and built on 2026-12-27, before the review of the baseline. No game code and no save format changed, so no migration is needed.

| File | Change |
|---|---|
| `tools/run_tests.sh` | Throwaway profile, deleted at the end. A probe checks it first; if it fails, nothing runs. Takes suite names, and `GODOT=<path>` |
| `project/tests/safe_saves.gd`, `probe_home.gd` | New: the check behind it |
| `test_look.gd`, `test_review.gd` | Refuse to run outside the throwaway profile |
| `AGENTS.md` | The command for one suite |

| Check, with decoy saves in the profile | Result |
|---|---|
| 65 old suites, run directly | Only `test_look` (`life1` to `life3`) and `test_review` (`life3`) did damage |
| The two suites now, run directly | Refused, exit code 2, decoys intact |
| Isolation broken on purpose | The runner stops, exit code 2, no suite started |
| 65 suites through the new runner, in five groups, speed suites alone | 63 green; `look` and `talent_events` red as before; decoys intact |

`life_balance_world` was left out of both runs (longer than 900 s). Tested on Windows only; Linux uses `XDG_DATA_HOME` and the same probe. Other suites run directly still write `test_…` files into the normal profile, and the screenshot scripts still write `shot_…` files there; neither uses the player's slots. Logs: `builds/save-safety/` (not in git).

## Follow-up: test repairs (2026-12-28)
Asked for by the owner. No game code and no save format changed.

| Suite | Change |
|---|---|
| `look`, `talent_events` | Look for the texts the game shows today |
| `souls` | Limit 40 ms (was 25), like `crowd`. The target of 25 is still printed, with "MISSED" when it is not met |
| `bullets` | Limit 12 ms (was 8). The target of 8 is still printed the same way |
| `life_balance_world` | `tools/run_tests.sh` runs the six homes at the same time, each with its own saves, then judges them together. All 360 lives, about 14 minutes |

**Why the speed limits moved.** The PC changes more from day to day than the limits allowed. Measured in turns on 2026-12-28, whole old game (`5bb0ed7`) against the new one (`c34e759`):

| | Old | New |
|---|---|---|
| `bullets`, four runs each | 7.43 to 8.53 ms | 6.71 to 8.31 ms |
| `souls`, side by side | 31.09 ms | 31.08 ms |

On 2026-12-27 `bullets` took 5.4 to 5.8 ms with the same old code. The price of the wider limits: a slowdown of up to about a half can pass unseen, so read the printed target.

**Result:** all 66 suites pass on Windows. `crowd` failed once (41.8 ms, limit 40) while up to ten suites ran at the same time, and passed alone (35.5 ms). Speed suites belong on a quiet PC.
