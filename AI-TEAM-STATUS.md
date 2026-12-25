# AI Team Status

The handoff board for Codex, Claude Code and Gemini: who has the task now, and what comes next.
Rules and roles are in `AGENTS.md`. Game status is in `PROGRESS.md`, the plan in `ROADMAP.md`. Do not copy them here.

**Last updated:** 2026-12-26 by Claude Code

## Now
| Field | Value |
|---|---|
| Mode | AI Team (steps: `AGENTS.md`, "Workflow") |
| Active task | None yet; A.1 is proposed |
| Current writer | None |
| Branch / last commit | `main` / `fc14a3c` (paused, unfinished) |
| Uncommitted changes | Yes. Check `git status` before starting |
| Waiting for | Owner: confirm A.1 as the first task, then Gemini starts the research |

## Candidate next task
From `PROGRESS.md` and `DESIGN/43`; not yet confirmed by the owner.

**A.1: all tests green on the PC.** Not started. Research (Gemini) and plan (Codex) come first, then the owner's approval, then Claude Code builds.

## Handoff
Replace this section at each handoff. Use the format in `AGENTS.md`.

| Step | Who | State | Report |
|---|---|---|---|
| Research | Gemini | Not started | – |
| Plan | Codex | Not started | – |
| Story / art, if needed | Codex | Not started | – |
| Plan approval | Owner | Not started | – |
| Implementation and tests | Claude Code | Not started | – |
| Review | Codex | Not started | – |
| Fixes and retest | Claude Code | Not started | – |
| Final approval | Owner | Not started | – |
| Commit and merge | GitHub | Not started | – |

## Open questions for the owner
1. Is A.1 the first task?

## Log
| Date | Who | What |
|---|---|---|
| 2026-12-26 | Claude Code | Created this file. No game files changed, no tests run |
| 2026-12-26 | Claude Code | Removed DeepSeek (owner's decision); its open tasks go to Claude Code |
| 2026-12-26 | Claude Code | Recorded the owner's workflow; Codex replaces Opus in `DESIGN/43` |

## How to use it
- Read this file before work. Only the current writer edits it; read-only agents hand their report to the owner or the writer.
- One writer at a time. Update "Now", "Handoff" and "Log" when you hand off.
- No keys or other secrets here.
