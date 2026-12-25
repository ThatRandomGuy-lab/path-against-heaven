# 43 · Build 7, then finish L7 (work plan)

**Status:** started 2026-12-23. You: "opus plan then let deepseek executor do it" **(you)**. Everything else here is *proposed* and decided under your full control for versions 1 to 3 (`AGENTS.md`).
**Who does what (you, 2026-12-26):** Gemini researches, Codex plans, writes the story text and reviews, Claude Code builds and tests, one task at a time. You approve each plan before building and each result before the commit. Steps: `AGENTS.md`, "Workflow". Before that day Opus planned and DeepSeek built.
**Start point:** `fc14a3c`, the paused and unreviewed state. The last version tested as a whole is `d5354b1`.

## 1. What I found before planning
| Finding | What it means | Decision |
|---|---|---|
| `companions.ink` (Hua Yeying 1 to 8) was never compiled into the game | The next Ink build would switch on eight unreviewed scenes, and her route would stop dead after scene 8 | Moved to `DESIGN/drafts/companions.ink` until both routes are complete (done) |
| `nights.ink` used the mood "tears", which does not exist | `test_faces` fails | Now "moved" (wet eyes, no sobbing) (done); needs an Ink build |
| `test_town` still expects the old page in places that are clickable now | Two failing checks | A.1 |
| Great days have code, but no scenes | The button stays hidden while a scene is missing, so nothing is broken | Stays as it is until B.5 |
| Sound has code, but no files | A missing file is silence by design | A.1 checks it; the files come in C |
| The title still says "M1b.2c · greybox build" | Wrong name on the title screen | A.3 |
| `own_sect.ink` is named in `DESIGN/42`, but does not exist | Your own sect works without its scenes | Later, with P1 |

**Build 7 comes from the newest version, not from `d5354b1`.** The fixes land on the newest version, and the unfinished parts are either hidden or checked in A.2. If A.1 or A.2 shows deeper trouble, we go back to `d5354b1`.

## 2. Tasks
### A · A version you can play
| # | Task | Who | Needs | Size |
|---|---|---|---|---|
| A.1 | All 62 suites green on this PC; every failure explained and fixed at its cause | Claude Code | – | M |
| A.2 | The two new clickable places, Qingxu Sect and Hunters' Camp: a test that every service of the old page can be reached, screenshots, fixes | Claude Code | A.1 | M |
| A.R | Read all code between `d5354b1` and now, and every path into romance against the hard rules (18+ on both sides, no relatives, nobody you raised) | Codex | A.1 | M |
| A.S | **Small sound set (you):** about 20 effects and 3 to 5 background loops for the places the code already names; free licences only (CC0 first), every file listed with its source; `test_sound` | Claude Code | A.1 | M |
| A.3 | Name on the title, Windows export, start the real `.exe` on this PC, zip | Claude Code | A.2, A.R, A.S | S |

**Then you play build 7** (`DESIGN/L6-playtest7.md`): best two lives, one that follows the story and one that ignores it. **L7 goes on meanwhile (you)**; your notes go first when they come.

### B · Finish L7 (`DESIGN/41`)
| # | Task | Who | Needs | Size |
|---|---|---|---|---|
| B.1 | Cloudmist Town, clickable | Claude Code | A.2 | M |
| B.2 | Puppet Village, clickable | Claude Code | B.1 | M |
| B.3 | Xuanji Sect, then Xuesha Sect, clickable | Claude Code | A.2 | M |
| B.4 | Wanbao City, three districts | Claude Code | B.1 | L |
| B.5 | Story: Hua Yeying 9 and 10, Ye Wuhen 1 to 10, the great days, the hidden places, the door of the secret realm | Codex | – | XL |
| B.6 | Put the story into the game, play every choice in a test | Claude Code | B.5 | M |

| B.7 | **The twelve grow old (you):** they age and die like everybody, and a successor takes over their part and their secret. Design first: it touches the story, the sect heads, 60 scenes and saves | Codex, then Claude Code | build 7 | L |

### C · The rest of the sound (L8)
Music and the remaining effects (`DESIGN/jobs/SOUND.md`). Comes after B.

### D · Audit by the co-developer
Stopped before it had results. It continues when your new API works; its findings are sorted into A, B or C.

## 3. Accepted when
- **A.1:** `bash tools/run_tests.sh` ends with exit code 0 on this PC. No limit was raised, no check removed or weakened. A check that describes an old design is replaced by one that describes the new design.
- **A.2:** a test compares the old page with the picture in both places, for a member, an outsider and a hurt hero. Nothing is cut off or hidden at 1920×1080 and 2560×1080, at all three text sizes.
- **A.R:** every path into romance is listed with the line that checks it. One gap stops the build.
- **A.3:** the exported game starts on this PC, shows the right name, and a new life reaches the first month without a script error.
- **B:** the list in `DESIGN/41` §6.

## 4. Risks
| Risk | What we do |
|---|---|
| Unreviewed code (about 3,000 lines) in a playtest build | A.R before A.3 |
| Speed tests fail because the PC is busy | Run alone up to three times; a real slowdown is reported, and the limit stays |
| Two sessions edit the same files again | The cloud session stays paused until A is pushed |
| Tests touch real saves | Saves were backed up on 2026-12-23; tests use slots of their own |

**Art cost:** A costs 0 Buzz. B uses the parts we have first; a new part needs `dry` and stays inside the 6,000 Buzz for version 1 (626 spent).

## 5. Co-dev review (Gemini, external, 2026-12-23)
It read an older state (before L6 and L7). Checked against the code at `fc14a3c`.

| Point | Answer |
|---|---|
| Nobody has played L4 to L6; freeze after build 7 | The debt is **accepted**: build 7 comes first. The freeze is **rejected by you**: L7 goes on while you play |
| Versions 2 and 3 stay locked until version 1 is fun | **Accepted.** The own sect (P1) stays in as it is and gets no more work |
| Sound comes too late | **Accepted (you):** A.S |
| The story people never die | **Accepted (you):** B.7. In `people.gd` nobody dies of age. In `sects.gd` `_head` Qin Wuya and Ku Rong keep the seat until `settled_qin` / `settled_ku`, and `settle_choice` allows only one of the three villains, so at least one head stays for ever |
| Money has too little use | **Accepted, after the playtest:** the leftover stones come from test players who never buy equipment |
| Long stretch from Core to Nascent Soul | **Playtest question** |
| Clicking through small events | **Accepted:** small events could show their text at once; the setting exists for all events only. After build 7 |
| Event scenes repeat | **Partly:** limits exist (`arcs.gd` EVENTS); playtest question |
| Auto-battle empties the fights | **Partly:** auto-battle stays; playtest question whether playing by hand is worth it |
| `DESIGN/21` says explicit, `DESIGN/40` and `AGENTS.md` say sensual | **Decided by you:** sensual for build 7, decide again after playing. All rules for adults stay |