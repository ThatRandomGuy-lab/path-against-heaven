# Path Against Heaven: rules for every agent

All agents working in this repo (the OpenCode `pah-orchestrator` and its executors, and Claude Code) follow this file. Role-specific rules are in `.opencode/agents/` (OpenCode) and `.claude/agents/` (Claude Code: `claude --agent pah-orchestrator`); change both copies together.

## The game
- **What it is:** an 18+ top-down xianxia action RPG with a cultivation life loop, built in **Godot 4.8** (GDScript) for PC.
- **Where things stand:** the status lives in `ROADMAP.md` (plan, phases, backlog) and `PROGRESS.md` (status, decisions log, Buzz spend, forbidden list). The latest build report is the newest `DESIGN/M*-report.md`.
- **Design docs:** `DESIGN/NN-*.md`, numbered. For versions 1 to 3 the user gave full control (2026-12-23): write the design doc or decision first, then build without waiting for approval. Report every decision in `PROGRESS.md`.
- **Naming (the user's rule):** world-building, plot, events, places, systems and UI text use xianxia / donghua / manhua terms ("secret realm", not "ruin"; "cave abode", "inheritance", "Mission Hall", "contribution points"). The glossary and every fixed name are in `DESIGN/16-xianxia-glossary.md`; add new names there.

| Path | Contents |
|---|---|
| `project/` | The Godot project: `scripts/core` (rules), `scripts/combat`, `scripts/ui`, `scenes/`, `tests/`, `ink/` (story events), `art/` (game-ready art) |
| `tools/` | Python/Node helpers: art generator, icon cutters, Ink compiler, test runner |
| `art/` | Art pipeline: `batches/` (generation jobs), `manifest.json` (every generated image, its batch and Buzz), `style_lock.json`. `art/raw/` is not in git. |
| `DESIGN/` | Design docs, build reports, screenshots |
| `builds/` | Exported builds (not in git) |

## Commands (run from the repo root unless noted)
| What | Command |
|---|---|
| All tests (must pass before any task is "done") | `bash tools/run_tests.sh` (`life_balance_world` alone takes about 14 minutes and six processor cores). Speed suites (`bullets`, `souls`, `families`, `crowd`, `sim_bench`) need a quiet PC |
| One test suite | `bash tools/run_tests.sh <name>` (look for `RESULT: OK`). It uses throwaway saves; `test_look` and `test_review` refuse to run any other way |
| Read the results | Full logs and `summary.tsv` are kept in `builds/test-logs/<time>-<revision>/` (`LOGS=<folder>` picks another; not in git). **A suite with green checks still fails if the engine reports a script, shader or other error.** Fix the error; only a wanted one goes into `tools/test_expected_errors.txt`. A "target … MISSED" line passes, but report it |
| Load every script, shader and scene | `tests/probe_code.gd`; `run_tests.sh` without a name runs it first |
| Re-import (after a new `class_name` or new art) | `cd project && godot --headless --import` |
| Compile-check one script | `cd project && godot --headless --check-only -s <path.gd>` (no `SCRIPT ERROR` = OK) |
| Screenshots | `cd project && SHOT_TAG=x SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_<name>.gd` (on Linux servers wrap it in `xvfb-run -a`) |
| Compile Ink events | `node tools/inkc/ink_build.js` |
| Art cost estimate (free) | `python3 tools/civitai_gen.py dry <batch>` |
| Make a picture (no Buzz) | `python3 tools/places/pictures.py <place>`, `events.py`, `story.py`; people come from the parts kit (`person_look.gd`). **No whole pictures from image generation (the user, 2026-12-23):** all art, CGs and images are made by mix and match from the parts we have and from drawn shapes. |
| Export builds | `cd project && godot --headless --export-release "Windows"` (or `"Linux"`); needs Godot export templates |

On Windows: run the `.sh` scripts in **Git Bash**, use `python` if `python3` is missing, and screenshots land in `%APPDATA%\Godot\app_userdata\Path Against Heaven\`.

## GDScript pitfalls that have bitten this project
- `:=` cannot infer a type from a Variant expression (dictionary values, `get()`, untyped arrays). Write the type: `var x: float = d.hp`.
- A test function cannot declare the same variable name twice. Prefix new test blocks' variables (`f_`, `g_`…).
- A texture loaded inside `_draw()` with no member keeping it alive is freed and draws as a white square. Keep it in a member.
- After adding a `class_name` script or new art, run `godot --headless --import`, or other scripts will not find it.
- Text sizes go through `Ui.fs(size)` (the user's text-size setting). Full-window backgrounds use `Ui.fill()`; centred panels use `Ui.fit_stage()`.
- Text on parchment uses dark ink. Never use pale text on light panels.
- A script error in a headless test makes Godot stop in the debugger, so the suite looks like a timeout. Send the output to a file and search it for `SCRIPT ERROR`.
- In Ink, a `# fight:` tag alone on a knot's first line becomes a knot tag and the fight never starts. Write it on a line of text (`The boars charge. # fight: x`). The Ink build rejects the bare form.
- A hidden child of a `GridContainer` gives up its cell, so every later cell shifts. Hide grid cells with `modulate.a = 0` instead.
- Saves are versioned (`scripts/core/save_system.gd`). A data-model change needs a migration in `from_dict`, or an explicit "new game required" decision.

## Content rules (hard; the user cannot override them)
- Every character in romantic or sexual content is clearly an adult (18+). No minors, no loli/shota, nothing depicted or implied under 18, no ageplay.
- No incest. No bestiality.
- The protagonist starts at 15–16: no romance, flirting, sexual content or dual cultivation until 18. Both participants must be 18+, **enforced by an age check in code**.
- Non-consensual or coercive content only on optional dark paths, behind an off-by-default toggle.
- Sex scenes stay sensual (fade at the peak) until the user switches the project to explicit.
- If a request crosses these lines, refuse only that element and offer the closest adult, consensual alternative.

## Secrets and spending
- **Civitai API key:** it lives only in the `CIVITAI_API_KEY` environment variable on the user's PC, or is injected by the cloud proxy in Claude Code. Never write it into a file, a commit, a message or a command line, and never print it.
- **Buzz:** the art budget is 20,000 Buzz in total.
  - Every batch has a `buzz_cap`.
  - **New pictures only as parts.** The user, 2026-12-23: "i want all art, cg and image is from mix and match creation not from new image generation. you can create new image but it need to turn into mix and match part." So: no whole paintings; first try existing parts (free); buy a new part only when none fits, with `dry` first. The user, later that day: "never mind on buzz just keep generate image/art. buzz is not a problem dont skip on it." So no question before each batch; still `dry` first, log and report; stop at the total budget.
  - Log the spend in `PROGRESS.md`.

## Git
- Never commit `builds/`, `project/.godot/`, `art/raw/` or anything with a secret.
- The orchestrator commits after its final review. The executor does not commit or push.
- `git pull` before starting work and `git push` after a reviewed milestone: the user also works on this repo from a Claude Code cloud session.
- Commit messages: imperative summary line, then what changed and why.

## Writing for the user
- Plain English, short sentences. Tables and lists for anything with three or more parts.
- End every substantial piece of work with **done / next steps**.


<!-- PAH-AI-TEAM: STEP-6 BEGIN -->
## Three-AI collaboration (when the owner selects the AI Team workflow)

**One project, one task, one implementation writer.** This section supplements the
existing rules above. It does not replace the existing OpenCode or Claude custom
agent workflow. Outside AI Team mode, the existing orchestrator/executor rules apply.
In AI Team mode the workflow below controls handoffs, scope and repository writes.

| Role | Responsibility |
|---|---|
| Owner | Game director; approves priorities, scope, creative decisions and final merge. |
| Codex / ChatGPT | Technical director, independent reviewer, creative director, lead artist and lead creative writer. Investigate and plan first. |
| Claude Code | Lead gameplay engineer; implement approved tasks, tests, Godot integration and regression fixes. |
| Gemini | Research, architecture alternatives, performance and technical-art advice; read-only by default. |

### Workflow (set by the owner, 2026-12-26)
Every AI Team task goes through these steps in order. Nobody skips a step without the owner's word.

| # | Who | Step |
|---|---|---|
| 1 | Owner | Sets the task |
| 2 | Gemini | Research |
| 3 | Codex | Planning and design |
| 4 | Owner | **Approves the plan.** No implementation before this |
| 5 | Claude Code | Implementation and testing |
| 6 | Codex | Independent code review |
| 7 | Claude Code | Fixes the remaining issues and tests again |
| 8 | Owner | **Final approval** |
| 9 | GitHub | Commit and merge, only after step 8 |

In AI Team mode, steps 4 and 8 replace "build without waiting for approval" and the orchestrator's commit rule above.

### Working agreement
- Start from the current branch and actual repository. Read this file, applicable nested instructions, ROADMAP.md, PROGRESS.md, relevant DESIGN docs and the review checklist (Path-Against-Heaven-Claude-Code.md). Verify evidence before acting.
- Work through critical stability fixes before feature expansion. Confirm current behavior, define measurable acceptance criteria, and fix only the agreed scope; do not treat an old review as automatically correct.
- Use one writer at a time. By default, Codex creates the art and writes the story, Claude handles gameplay code and integration, and Gemini researches. Hand off mixed tasks in sequence. The owner can reassign any task.
- Codex creates sprites, UI and HUD artwork, icons, animations, visual effects, environment art and other visual assets using the modular art pipeline.
- Codex writes plotlines, character arcs, events, quests, dialogue, narration, lore and other story content.
- Use the existing PAH-AI-Team/TASK.md and PAH-AI-Team/roles/ if the starter kit is present. That launcher owns automatic handoffs; agents must not recursively invoke it or each other. In manual mode, hand off a written report instead.
- Do not stage, commit, push, merge, switch branches, install tools or purchase assets in AI Team mode without the owner's approval. The owner reviews the diff and decides whether to commit. Do not bypass git or tool protections.
- Do not start a second agent that edits the same working tree; use sequential handoffs. If another writer's changes appear unexpectedly, stop and report them without reverting them.
- Respect existing save migrations, deterministic simulation where applicable, performance, UI text scaling, local/offline gameplay and xianxia naming. Follow the existing GDScript pitfalls and testing commands above.
- Keep the existing visual identity and modular mix-and-match art pipeline: build from approved reusable parts first; new artwork should be reusable parts, not replacement whole paintings. Follow the existing budget and secret rules. No credentials in logs, prompts, or commits.
- Consult story canon and the glossary before writing. Give NPCs individual goals, voices, memories, relationships and believable reactions. Use choice consequences, delayed payoffs and stateful events. Avoid repetitive exposition, generic cultivation dialogue and retcons. Honor the existing age and content constraints. Claude integrates approved Ink and event content. Gemini can audit continuity and research.
- Verify UI/art visually when applicable, and run the project's tests (Git Bash on Windows). Never imply a runtime, visual or platform check passed if it was not run.
- Record approved decisions and milestone evidence in PROGRESS.md, and keep ROADMAP.md aligned. Only the assigned writer updates these to avoid overwriting progress.

### Handoff format (use for every task)
1. Task ID, owner-approved scope, branch and starting commit.
2. Research: evidence with paths/functions, severity, alternatives and open questions.
3. Plan: small implementation steps, expected changed files, tests and acceptance criteria.
4. Implementation: actual changed paths, exact test commands/results, save compatibility and known limitations.
5. Review: APPROVE / CHANGES REQUIRED / BLOCKED; prioritized findings and evidence.
6. Owner decision and next task. Stop at the agreed milestone.

Use the starter kit's reports when installed; otherwise supply these fields in a Markdown
handoff or the conversation. Reports are evidence, not permission to expand scope.
<!-- PAH-AI-TEAM: STEP-6 END -->
