# Using OpenCode on this project: Opus leads, Neon co-develops, Sonnet/Helium build

## How it works
1. **You** talk to `pah-orchestrator` (Claude Opus 5.5, high reasoning). It is the senior game developer:
   - asks you rounds of questions before every step;
   - writes the design docs, `ROADMAP.md`, `PROGRESS.md` and the Ink story text itself.
2. For medium and large tasks (or architecture/design trade-offs), Opus discusses and stress-tests the plan with `pah-codev` (Gemini 4 Neon, high reasoning).
   - Neon reads the design docs and code and pushes back (challenges, alternatives, risks) without editing anything.
   - Opus accepts or rejects each point, runs a follow-up round if needed, and records the outcome. Anything that changes the game, scope or cost comes to you as a question.
3. Opus sends a **BUILD** task (with an optional **REVIEW** pre-check for M/L tasks) to one of two executors:
   - `pah-executor-sonnet` (Claude Sonnet 5.6, high): standard gameplay features, test suites, tooling scripts, complex GDScript architecture, tricky refactors, save migrations, or Ink/code integration.
   - `pah-executor-helium` (Gemini Helium, high): fast/smaller tasks, UI/layout tweaks, art pipeline batches, or fallback if another executor fails a round or hits limits.
   The chosen executor writes the code, runs the tests and reports back. Its report also carries pushback and suggestions.
4. Opus does the **final review** itself:
   - reads the full diff;
   - reruns the tests and looks at screenshots;
   - checks the content rules and the art spend.

   Then it commits, or sends the executor a list of fixes.

The files:

| File | What it is |
|---|---|
| `AGENTS.md` | Shared rules for all agents: commands, GDScript pitfalls, content rules, secrets, git |
| `.opencode/EXECUTOR_RULES.md` | Shared REVIEW/BUILD rules, verification steps, and report formats for both executors |
| `.opencode/agents/pah-orchestrator.md` | The lead planner (Claude Opus 5.5) |
| `.opencode/agents/pah-codev.md` | The read-only co-developer / sparring partner (Gemini 4 Neon) |
| `.opencode/agents/pah-executor-sonnet.md` | Builder — Claude Sonnet 5.6 |
| `.opencode/agents/pah-executor-helium.md` | Builder — Gemini Helium |

## One-time setup on your PC (Windows)
Commands marked **PowerShell** go in PowerShell; commands marked **Git Bash** go in the Git Bash app from the Start menu. Close and reopen your terminals after each install, so the new PATH is seen.

1. **Install the tools** (PowerShell):
   ```powershell
   git --version          # Git for Windows is already there if this works; it includes Git Bash
   winget install Python.Python.3.12 --override "/quiet PrependPath=1"
   winget install OpenJS.NodeJS.LTS
   ```
   Then, in a new PowerShell: `python -m pip install pillow` (or `py -m pip install pillow`).
   No Git Bash in the Start menu? Run `winget install Git.Git`.
2. **Install Godot 4.8 exactly.** A newer Godot would try to upgrade the project files.
   1. Download `Godot_v4.8-stable_win64.exe.zip` from https://github.com/godotengine/godot/releases/tag/4.8-stable.
   2. Unzip it into `C:\Tools\Godot`. You get `Godot_v4.8-stable_win64.exe` and `Godot_v4.8-stable_win64_console.exe`.
   3. Make the command `godot` work in both PowerShell and Git Bash (PowerShell):
      ```powershell
      $g = "C:\Tools\Godot"
      '@echo off' + "`r`n" + '"%~dp0Godot_v4.8-stable_win64_console.exe" %*' | Set-Content -Encoding ascii "$g\godot.cmd"
      [IO.File]::WriteAllText("$g\godot", "#!/bin/sh`nexec `"`$(dirname `"`$0`")/Godot_v4.8-stable_win64_console.exe`" `"`$@`"`n")
      [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "User") + ";$g", "User")
      ```
   4. In a **new** PowerShell, `godot --version` should print `4.8.stable.official…`.
   5. Export templates (only needed to make builds): open the project in Godot, then Editor → Manage Export Templates → Download and Install.
3. **First run** (Git Bash, in the folder you cloned into):
   ```bash
   cd /c/Users/<you>/path-against-heaven     # your clone folder
   git pull
   rm tools/run_tests.sh && git checkout -- tools/run_tests.sh   # refresh it with Linux line endings
   cd project && godot --headless --import && cd ..               # first import takes a few minutes
   bash tools/run_tests.sh
   ```
   All 14 suites should end with `RESULT OK` (some print `RESULT: OK`).
4. **Art key** (PowerShell). Type the key at the prompt, so it is never saved in your command history:
   ```powershell
   $k = Read-Host "Paste your Civitai API key"
   [Environment]::SetEnvironmentVariable("CIVITAI_API_KEY", $k, "User"); Remove-Variable k
   ```
   Restart your terminals and OpenCode afterwards. Never paste the key into a chat with any AI.
5. **Check the model IDs.** Run `opencode` in the repo folder, type `/models`, and verify the exact IDs.
   - The agent files currently use:
     - `pah-orchestrator`: `claude-agent/claude-opus-5.5#high`
     - `pah-codev`: `google/gemini-4-neon#high`
     - `pah-executor-sonnet`: `claude-agent/claude-sonnet-5.6#high`
     - `pah-executor-helium`: `google/gemini-helium#high`
   - If `/models` shows slightly different slugs (for example, a dated suffix or variant name), update the `model:` line in the matching agent file.
   - If a model has no `#max` / `#high` variant, use the highest one listed.
6. **Pick the planner.** Press `Tab`, or use `/agents`, and choose **pah-orchestrator**. Start a **new session** so the session uses Opus.
   - Your global `orchestrator` and `executor` agents have different names, so they don't clash. Keep them for other projects, or delete them.

## Day to day
- Start with something like: **"Read the plan and start M1b.2c."** Opus asks questions, writes the design doc and waits for your approval before anything is built.
- **Paid art:** every `civitai_gen.py run` asks for your permission first. The cost estimate (`dry`) comes before it.
- **Two places, one repo:** this repo is also used from the Claude Code cloud session.
  - Before you switch between OpenCode and Claude Code: **commit and push** on one side, **pull** on the other.
  - Don't work on the game in both at the same time.

## If something doesn't behave
| Problem | What to do |
|---|---|
| The agents don't appear | Check that OpenCode was started in the repo folder (the one with `.opencode/`). |
| Permissions seem ignored | The `permissions:` blocks use the same format your OpenCode wrote for your global agents. If your version uses another format, ask OpenCode to convert these two files; the rules are: Opus edits only DESIGN/ROADMAP/PROGRESS/ink, the executors edit everything else but never commit or push, and paid art runs ask first. |
| An executor refuses story text | It shouldn't need to write any: story text is Opus's job. Executors only wire Ink conditions and tags. |
| `python3` not found | Use `python`. |
