# Path Against Heaven | AI team setup

**Start here.** This kit is designed for your existing Windows VS Code / Godot / Git project. It provides automatic, sequential handoffs among Gemini (Antigravity CLI), Codex and Claude Code with owner approval before any gameplay edits. No shared memory or cloud service is required beyond the three authenticated coding agents. The scripts are local and do not create commits or push.

## 1. Get the kit through GitHub

After the owner approves and merges the automation pull request, open the existing repository in VS Code. Save any current work first. Fetch the approved changes through your normal Git workflow. The new folder is `PAH-AI-Team/`; no existing root instruction or gameplay files are replaced. If you already extracted an older kit locally, back it up outside the repository and reconcile any conflicts before pulling.

The orchestration prompts explicitly load the root project rules and the kit's role documents. You do not need separate root CLAUDE.md or GEMINI.md files to run this launcher.

## 2. Install prerequisites (once)

1. Install [Git for Windows](https://git-scm.com/download/win), [Python 3.9 or newer](https://www.python.org/downloads/windows/) (select Add Python to PATH), and [VS Code](https://code.visualstudio.com/Download) if missing.
2. In VS Code open the game repository root. Press Ctrl+Shift+X. Install the official OpenAI Codex, Claude Code (Anthropic), and Google Antigravity extensions if you want their editor panels. These are optional for the scripted CLI workflow.
3. Open Terminal > New Terminal (PowerShell). Install the missing CLIs using the official vendor setup commands below, one at a time. Skip commands for tools already on PATH. These commands download and run installers from the vendors; only run them if you trust the official source.
   ```powershell
   irm https://chatgpt.com/codex/install.ps1 | iex
   irm https://claude.ai/install.ps1 | iex
   irm https://antigravity.google/cli/install.ps1 | iex
   ```
   If your system blocks an installer, use the relevant vendor’s documented installation method.
4. Restart VS Code. In the repository-root terminal, run:
   ```powershell
   .\PAH-AI-Team\CHECK-SETUP.cmd
   ```
   Each version should be reported. This does not check subscription eligibility or authentication.
5. Run `codex`, `claude`, and `agy` separately; sign into each vendor, choose your intended account and trust the repository. Exit each interactive session before starting the next. Check that all have sufficient usage capacity. Never put credentials in this kit or your public repository.
6. Run `agy models`. Note a Gemini model slug available to your account. The launcher asks for it. Google is migrating the legacy Gemini CLI to Antigravity; this kit targets the newer `agy` command.

## 3. Prepare the first task

Open `PAH-AI-Team/TASK.md`. It already assigns Phase 1 section 1.0 (baseline and tests), based on the existing root review. Keep this first task to one small, measurable objective. Verify prior findings against current code; the existing review is a static historical review and not proof that all listed defects still exist.

The kit uses a snapshot of the task for each run, so changing TASK.md later does not change that run's approved task.

Save or safely commit any current work in the game (do not discard it). In VS Code's terminal, from the repository root, run:

```powershell
git status
git switch -c ai/phase-1-baseline
```

If the branch already exists, use a new branch name or switch to it explicitly after checking its status. The launcher refuses main, master, detached HEAD, and Git-visible uncommitted changes outside this kit. The kit is tracked; local TASK.md changes are allowed. Review them before staging anything. Run one collaboration session at a time; do not edit game files in another agent while the workflow runs.

## 4. Start the collaboration

From the same terminal:

```powershell
.\PAH-AI-Team\START-AI-TEAM.cmd
```

Enter your Gemini model slug. The program automatically runs Gemini's research, then Codex's technical plan. Read the plan (printed in the terminal) and research report (path printed in the terminal). When satisfied, type YES at the approval prompt. Claude starts in interactive permission mode. Work with Claude; exit the Claude session when its task and tests are complete. Codex will automatically inspect the changes and return an independent review. If Claude did not finish, any review is only a review of partial work.

The final code review does not automatically merge or push. Review the actual changes and tests yourself.

### Alternative launches

Research and plan only:
```powershell
.\PAH-AI-Team\START-AI-TEAM.cmd --plan-only
```

Automatic Claude implementation (optional, for small trusted tasks only):
```powershell
.\PAH-AI-Team\START-AI-TEAM.cmd --auto-implement
```

Even here the plan approval remains mandatory. Claude uses acceptEdits and at most 12 agentic turns, with native permission rules. Shell commands/tests requiring additional approval may be denied, so incomplete work is possible. Inspect its output and stderr logs; a zero exit code is not proof of successful implementation or passing tests. Use interactive mode for complex changes, permissions or tests. The turn cap is not a budget cap.

You may pass `--gemini-model YOUR_AVAILABLE_MODEL_SLUG` to avoid entering the model on every run.

Python-direct launch (also useful on macOS/Linux with installed CLIs and Python):
```powershell
py -3 PAH-AI-Team/ai_team.py run
```

## 5. Understand the reports

Each run gets its own directory under `PAH-AI-Team/runs/`, ignored by the kit's .gitignore.

| Report | Purpose |
|---|---|
| TASK.md | Snapshot of your task |
| baseline.json | Initial branch and Git commit |
| RESEARCH.md | Gemini's findings |
| PLAN.md | Codex implementation proposal |
| APPROVED.txt | Confirmation you approved that plan |
| IMPLEMENTATION.md | Claude's report in optional non-interactive mode; interactive output stays in terminal |
| REVIEW-*.md | Independent Codex review |
| *.stderr.log / *.partial | Diagnostics or failed agent output |

Read these with the VS Code Explorer. Reports might contain proprietary code or other data; do not publish them indiscriminately. No automatic credentials are stored in reports.

## 6. Respond to the review

If the review reports issues, use Claude interactively to fix the confirmed findings under the same approved scope. Then return to the normal terminal and run:

```powershell
.\PAH-AI-Team\REVIEW-CHANGES.cmd
```

This reruns Codex review without repeating Gemini research or Claude implementation, provided the branch and HEAD match the most recent approved run on that baseline. Inspect Git diff, test outcomes and actual gameplay. Only when satisfied, commit and push through your normal Git workflow. Then update TASK.md from templates/TASK-TEMPLATE.md for the next checklist item and use a clean development branch.

## 7. Safety and limitations

- Gemini is launched in plan mode, Codex in read-only sandbox mode, Claude with normal interactive permissions by default. The runner never uses a permission bypass. Existing provider configs and workspace policies still apply.
- Run exactly one launcher at a time and close other AI sessions before starting. The runner detects unexpected Git-visible game changes during research and planning/review stages and branch/HEAD changes throughout. It cannot detect all effects (ignored files, files outside the repo, or changes inside the kit), nor does it provide an operating-system sandbox of its own. Use provider protections, disposable saves and Git checkpoints.
- No continuous background loop, auto-merge, auto-push, auto-install of project dependencies, or automated fixes beyond a single approved task. Model usage is billed/limited under the applicable provider/account; check usage before starting. Do not use unattended tasks with paid API keys unless you understand the charges.
- Agents share Markdown reports and repository files, not conversation histories. Treat outputs as suggestions; review the plan before authorizing edits.
- If a CLI exits nonzero, a report is empty, or a Git guard fails, the runner stops instead of starting the next stage. No automatic retries. Check terminal messages and run logs. Some CLI permission soft-denials still allow exit code 0, so read the reports.
- If the CLI says command not found, restart VS Code and check PATH. If login/quota fails, open that CLI interactively, resolve the issue, and retry only after checking Git status. If Python is missing, install it and restart.
- Do not circumvent company or account restrictions. Codex and Claude subscription access varies by account and setting; separate APIs may charge separately.
- Tested using local fake CLI programs in a temporary Git repository on Linux. Actual Windows CLI authentication, Godot runtime, vendor models and quotas are not tested. Run the plan-only smoke test first.

## Official documentation

- [Codex CLI](https://learn.chatgpt.com/docs/codex/cli)
- [Codex scripting and sandbox modes](https://learn.chatgpt.com/docs/non-interactive-mode)
- [Claude Code quickstart](https://code.claude.com/docs/en/quickstart)
- [Claude Code CLI options](https://code.claude.com/docs/en/cli-reference)
- [Antigravity getting started](https://antigravity.google/docs/getting-started/)
- [Antigravity CLI headless](https://antigravity.google/docs/cli/headless/)
- [Antigravity CLI execution modes](https://antigravity.google/docs/cli/modes/)

Kit version 1.1 — prepared for Path Against Heaven, December 2026.
