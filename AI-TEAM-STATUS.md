# AI Team Status

The handoff board for Codex, Claude Code and Gemini: who has the task now, and what comes next.
Rules, roles and the nine steps are in `AGENTS.md`. Game status is in `PROGRESS.md`, the plan in `ROADMAP.md` and `DESIGN/56`. Do not copy them here.

**Last updated:** 2026-12-29 by Claude Code

## Now
| Field | Value |
|---|---|
| Mode | AI Team, with the launcher in `PAH-AI-Team/` (start with `README-FIRST.md`) |
| Current task | `PAH-P1-00`, a reliable baseline (`PAH-AI-Team/TASK.md`) |
| Current writer | None |
| Revision | `096ec38` on `ai/phase-1-baseline` (pushed), plus the changes of 2026-12-29 in the working tree (**not committed**) |
| Waiting for | Owner: may the changes be committed and pushed to the branch? Then Codex: independent review of `DESIGN/61-baseline-report.md`, all its follow-ups included |

## Before a run
- The launcher refuses to work on `main` or with uncommitted game changes. Use a branch of its own, for example `ai/phase-1-baseline`.
- Close other AI sessions that can edit this folder.

## Handoff
Replace this section at each handoff. Use the format in `AGENTS.md`. The launcher keeps its reports in `PAH-AI-Team/runs/`, which is not in git.

| Step | Who | State | Report |
|---|---|---|---|
| Research | Gemini | Done 2026-12-26 | `runs/20261226-092752-935302/RESEARCH.md` |
| Plan | Codex | Done 2026-12-26 | `runs/20261226-092752-935302/PLAN.md` |
| Story / art, if needed | Codex | Not needed | – |
| Plan approval | Owner | Approved 2026-12-27 | – |
| Implementation and tests | Claude Code | Done 2026-12-27; follow-ups done 2026-12-29, 66 of 66 suites pass | `DESIGN/61-baseline-report.md` |
| Review | Codex | Not started | – |
| Fixes and retest | Claude Code | Not started | – |
| Final approval | Owner | Not started | – |
| Commit and merge | GitHub | Three commits pushed to the branch on 2026-12-28 (`d596d04`, `c34e759`, `096ec38`). Merge into `main` not started | – |

## Log
| Date | Who | What |
|---|---|---|
| 2026-12-29 | Claude Code | Fixed the hidden script and shader errors, made the runner strict, checked the art by eye and played the packed game. Not committed yet |
| 2026-12-28 | Claude Code | Test repairs and the refined art, committed and pushed to the branch |
| 2026-12-27 | Claude Code | `PAH-P1-00b`: made the tests safe for real saves, approved by the owner (`d596d04`) |
| 2026-12-27 | Claude Code | Measured the baseline on both revisions (`d596d04`) |
| 2026-12-26 | Claude Code | Recorded the owner's workflow and removed DeepSeek (owner's decision) |
| 2026-12-26 | Claude Code | Updated the PC from GitHub and added the AI Team kit. The older local state is on the branch `backup/local-2026-12-26` on the owner's PC |

## How to use it
- Read this file before work. Only the current writer edits it; read-only agents hand their report to the owner or the writer.
- One writer at a time. Update "Now", "Handoff" and "Log" when you hand off.
- No keys or other secrets here.
