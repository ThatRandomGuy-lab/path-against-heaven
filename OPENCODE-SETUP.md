# Using OpenCode on this project: Opus plans, DeepSeek builds

## How it works
1. **You** talk to `pah-orchestrator` (Claude Opus 5.5, high reasoning). It is the senior game developer:
   - asks you rounds of questions before every step;
   - writes the design docs, `ROADMAP.md`, `PROGRESS.md` and the Ink story text itself.
2. For medium and large tasks, it first sends `pah-executor` (DeepSeek V4.1 Flash, max reasoning) a **REVIEW** task.
   - DeepSeek reads the code and pushes back (objections, risks, ideas) without changing anything.
   - Opus accepts or rejects each point and writes down why. Anything that changes the game, the scope or the cost comes to you as a question.
3. Opus sends a **BUILD** task. DeepSeek writes the code, runs the tests and reports back. Its report also carries pushback and suggestions.
4. Opus does the **final review** itself:
   - reads the full diff;
   - reruns the tests and looks at screenshots;
   - checks the content rules and the art spend.

   Then it commits, or sends DeepSeek a list of fixes.

The files:

| File | What it is |
|---|---|
| `AGENTS.md` | Shared rules for both agents: commands, GDScript pitfalls, content rules, secrets, git |
| `.opencode/agents/pah-orchestrator.md` | The planner (Opus) |
| `.opencode/agents/pah-executor.md` | The builder (DeepSeek) |

## One-time setup on your PC
1. **Install the tools:**
   - Git for Windows (includes Git Bash);
   - Godot 4.8 stable: put the console exe on your PATH as `godot`;
   - in Godot, Editor → Manage Export Templates → install the 4.8 templates (needed for builds);
   - Python 3, then `pip install pillow`;
   - Node.js (the Ink compiler's packages are already in the repo).
2. **Clone the repo** in Git Bash, then check that it runs:
   ```bash
   git clone https://github.com/ThatRandomGuy-lab/path-against-heaven.git
   cd path-against-heaven
   cd project && godot --headless --import && cd ..
   bash tools/run_tests.sh
   ```
   All 14 suites should end with `RESULT OK`.
3. **Art key:** to let the tools generate art, set the key as a Windows user environment variable, then restart OpenCode:
   ```
   setx CIVITAI_API_KEY "your-key-here"
   ```
   Type that in a terminal yourself. Never paste the key into a chat with any AI.
4. **Check the model IDs.** Run `opencode` in the repo folder, type `/models`, and find the exact IDs.
   - The agent files use `claude-agent/claude-opus-5.5#high` and `opencode-go/deepseek-v4.1-flash#max`.
   - If `/models` shows different IDs, for example `claude-agent/opus` or a dated name like `deepseek-v4.1-flash-1214`, change the `model:` line in each agent file.
   - If DeepSeek has no `max` variant, use the highest one listed.
5. **Pick the planner.** Press `Tab`, or use `/agents`, and choose **pah-orchestrator**. Start a **new session** so the session uses Opus.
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
| Permissions seem ignored | The `permissions:` blocks use the same format your OpenCode wrote for your global agents. If your version uses another format, ask OpenCode to convert these two files; the rules are: Opus edits only DESIGN/ROADMAP/PROGRESS/ink, DeepSeek edits everything else but never commits or pushes, and paid art runs ask first. |
| DeepSeek refuses story text | It shouldn't need to write any: story text is Opus's job. DeepSeek only wires Ink conditions and tags. |
| `python3` not found | Use `python`. |
