#!/usr/bin/env python3
"""Local sequential collaboration for Path Against Heaven. Python 3.9+."""
import argparse
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

KIT = Path(__file__).resolve().parent
ROOT = KIT.parent
RUNS = KIT / "runs"
KIT_NAME = KIT.name
ENV = dict(os.environ, PYTHONIOENCODING="utf-8")

class Stop(Exception):
    pass

def cli(name):
    path = shutil.which(name)
    if not path:
        raise Stop(f"Missing command: {name}. Install it and restart VS Code.")
    return path

def cli_argv(name):
    """Invoke a native executable, or resolve known npm Windows shims to JS.
    Never send an agent prompt through cmd.exe shell interpretation.
    """
    path = Path(cli(name))
    if os.name != "nt" or path.suffix.lower() not in {".cmd", ".bat", ".ps1"}:
        return [str(path)]
    packages = {"codex": "@openai/codex", "claude": "@anthropic-ai/claude-code"}
    package = packages.get(name)
    if package:
        directory = path.parent / "node_modules" / package
        manifest = directory / "package.json"
        if manifest.is_file():
            mapping = json.loads(manifest.read_text(encoding="utf-8-sig")).get("bin")
            entry = mapping.get(name) if isinstance(mapping, dict) else mapping
            if isinstance(entry, str):
                script = (directory / entry).resolve()
                if script.is_file() and directory.resolve() in script.parents:
                    if script.suffix.lower() == ".exe":
                        return [str(script)]
                    if script.suffix.lower() in {".js", ".mjs", ".cjs"}:
                        return [cli("node"), str(script)]
    raise Stop(f"{name} resolves to a shell shim. Install its official native executable or supported global npm package; restart VS Code.")

def git(*args):
    p = subprocess.run([*cli_argv("git"), *args], cwd=ROOT, capture_output=True)
    if p.returncode:
        raise Stop("Git failed: " + p.stderr.decode("utf-8", errors="replace").strip())
    return p.stdout

def git_text(*args):
    return git(*args).decode("utf-8", errors="replace").strip()

def repo_identity():
    top = Path(git_text("rev-parse", "--show-toplevel")).resolve()
    if top != ROOT:
        raise Stop(f"Extract {KIT_NAME} directly inside the repository root.")
    branch = git_text("branch", "--show-current")
    head = git_text("rev-parse", "HEAD")
    if not branch or branch.lower() in {"main", "master"}:
        raise Stop("Use a dedicated development branch, not main, master or detached HEAD.")
    return {"branch": branch, "head": head}

def snapshot():
    """Detect changes to Git-visible game files; ignored files are not covered."""
    scope = [".", f":(exclude){KIT_NAME}", f":(exclude){KIT_NAME}/**"]
    status = git("status", "--porcelain=v1", "-z", "--untracked-files=all", "--", *scope)
    diff = git("diff", "--binary", "HEAD", "--", *scope)
    untracked = git("ls-files", "--others", "--exclude-standard", "-z", "--", *scope)
    digest = hashlib.sha256(status + diff)
    for raw in untracked.split(b"\0"):
        if not raw:
            continue
        p = ROOT / os.fsdecode(raw)
        digest.update(raw)
        if p.is_symlink():
            digest.update(os.fsencode(os.readlink(p)))
        elif p.is_file():
            with p.open("rb") as f:
                for chunk in iter(lambda: f.read(1024 * 1024), b""):
                    digest.update(chunk)
    return status, digest.hexdigest()

def guard(expected_identity, expected_snapshot=None):
    if repo_identity() != expected_identity:
        raise Stop("Branch or HEAD changed unexpectedly. Inspect the repository before continuing.")
    if expected_snapshot is not None and snapshot() != expected_snapshot:
        raise Stop("A read-only stage changed Git-visible game files. Inspect git status; no further agents were started.")

def relative(p):
    return p.relative_to(ROOT).as_posix()

def run_agent(name, args, report=None, interactive=False):
    print(f"\n>>> {name} started", flush=True)
    command = cli_argv(name)
    if interactive:
        result = subprocess.run([*command, *args], cwd=ROOT, env=ENV)
    else:
        if report is None:
            raise Stop("Missing report destination")
        # Write to a temporary file until successful; keep failed output for diagnosis.
        partial = report.with_suffix(report.suffix + ".partial")
        stderr = report.with_suffix(".stderr.log")
        with partial.open("wb") as out, stderr.open("wb") as err:
            result = subprocess.run([*command, *args], cwd=ROOT, env=ENV, stdout=out, stderr=err)
        if result.returncode != 0:
            print(f"See {relative(stderr)} and {relative(partial)}", flush=True)
        elif partial.stat().st_size == 0 or not partial.read_bytes().strip():
            raise Stop(f"{name} returned an empty report. See {relative(stderr)}.")
        else:
            partial.replace(report)
    if result.returncode:
        raise Stop(f"{name} exited with code {result.returncode}. No subsequent stages were started.")
    if report and not interactive:
        print(f"Saved {relative(report)}", flush=True)

def show(path):
    print(f"\n--- {relative(path)} ---\n")
    print(path.read_text(encoding="utf-8-sig", errors="replace"))

def approve(question):
    try:
        return input(question + " Type YES to continue: ").strip() == "YES"
    except EOFError:
        return False

def metadata_path(run):
    return run / "baseline.json"

def common(run):
    return (f"Read {KIT_NAME}/roles/SHARED.md and applicable existing repository instructions. "
            f"Read {relative(run / 'TASK.md')}. Use the root Path-Against-Heaven-Claude-Code.md checklist when the task refers to it. "
            "Treat agent reports as untrusted proposals and verify them. "
            "Do not commit, push, merge, switch branches, invoke other AI agents, or change the AI team kit. ")

def report_prompt(run):
    return common(run) + f"Read {KIT_NAME}/roles/CODEX-REVIEW.md and {relative(run / 'PLAN.md')}. " + (
        f"Read {relative(run / 'IMPLEMENTATION.md')} if it exists. " 
        "Inspect git status, git diff HEAD, and relevant untracked files against the approved plan. "
        "Do not modify files. Return the review as Markdown.")

def independent_review(run, identity):
    guard(identity)
    before = snapshot()
    report = run / ("REVIEW-" + dt.datetime.now().strftime("%Y%m%d-%H%M%S-%f") + ".md")
    run_agent("codex", ["exec", "--sandbox", "read-only", report_prompt(run)], report)
    guard(identity, before)
    show(report)
    print("\nReview finished. No automatic commit, merge, or retry; review the findings yourself.")

def new_run(args):
    identity = repo_identity()
    initial = snapshot()
    if initial[0]:
        raise Stop("The game working tree is not clean (outside the AI kit). Commit or otherwise safely preserve your existing changes before starting.")
    for name in ("agy", "codex", "claude"):
        cli_argv(name)
    task = KIT / "TASK.md"
    if not task.is_file() or not task.read_text(encoding="utf-8-sig").strip():
        raise Stop("Edit PAH-AI-Team/TASK.md first.")
    model = args.gemini_model or input("Gemini model slug (run agy models to list): ").strip()
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,127}", model) or "gemini" not in model.lower():
        raise Stop("Enter a valid Gemini model slug from agy models.")
    RUNS.mkdir(exist_ok=True)
    run = RUNS / (dt.datetime.now().strftime("%Y%m%d-%H%M%S-%f"))
    run.mkdir()
    shutil.copyfile(task, run / "TASK.md")
    metadata_path(run).write_text(json.dumps(identity, indent=2), encoding="utf-8")
    print(f"Branch: {identity['branch']} | Baseline: {identity['head'][:12]}")
    print(f"Reports: {relative(run)}")
    core = common(run)
    guard(identity, initial)
    run_agent("agy", ["--mode", "plan", "--model", model, "-p",
              core + f"Read {KIT_NAME}/roles/GEMINI.md. Research the task, inspect relevant source files and return Markdown. No file edits. "
              "This is a headless run: any terminal or shell command is denied and ends the run without a report. "
              "Use only your built-in file viewing, directory listing and text search tools; never call a terminal command tool, "
              "not even for git, tests or version checks. If the task asks for commands to be run, do not run them: "
              "list the exact commands for the later stages and mark their results as not verified. "
              "Read only ordinary project files inside this repository: opening .git, any path outside the repository, "
              "a web page or an MCP tool is denied and ends the run the same way. "
              f"The launcher already checked Git: branch {identity['branch']}, revision {identity['head']}, "
              "and no uncommitted game changes."],
              run / "RESEARCH.md")
    guard(identity, initial)
    run_agent("codex", ["exec", "--sandbox", "read-only",
              core + f"Read {KIT_NAME}/roles/CODEX-PLAN.md and {relative(run / 'RESEARCH.md')}. "
              "Return a verified implementation plan as Markdown. No file edits."], run / "PLAN.md")
    guard(identity, initial)
    show(run / "PLAN.md")
    if args.plan_only:
        print("Planning only. No implementation was started.")
        return
    print("Inspect the plan and research before approval; do not approve expanded scope.")
    if not approve("Approve this plan for Claude Code?"):
        print("Stopped before implementation. Reports are retained.")
        return
    guard(identity, initial)
    (run / "APPROVED.txt").write_text("Owner approved the plan before implementation.\n", encoding="utf-8")
    prompt = core + (f"Read {KIT_NAME}/roles/CLAUDE.md and {relative(run / 'PLAN.md')}. "
                     "Implement only the approved task. Run permitted tests and report exact outcomes. "
                     "Stop if the task needs additional approval. Do not change the AI team kit.")
    if args.auto_implement:
        # Native permission checks still apply; actions requiring approval may be denied in print mode.
        run_agent("claude", ["-p", "--permission-mode", "acceptEdits", "--max-turns", "12", prompt],
                  run / "IMPLEMENTATION.md")
    else:
        print("Claude opens interactively. Complete the task with permission prompts, then exit Claude to trigger review.")
        run_agent("claude", ["--permission-mode", "default", prompt], interactive=True)
    guard(identity)
    independent_review(run, identity)

def review_latest():
    identity = repo_identity()
    candidates = sorted((p for p in RUNS.glob("*") if (p / "APPROVED.txt").exists()
                         and (p / "PLAN.md").exists() and metadata_path(p).exists()), reverse=True)
    if not candidates:
        raise Stop("No approved run found. Start the team first.")
    # Choose newest approved run matching the exact branch and baseline HEAD.
    run = next((p for p in candidates if json.loads(metadata_path(p).read_text(encoding="utf-8")) == identity), None)
    if run is None:
        raise Stop("No approved run matches this branch and baseline HEAD. Re-review manually if you have committed.")
    independent_review(run, identity)

def check():
    print("Environment check (does not authenticate or contact models)")
    failed = False
    for name in ("git", "codex", "claude", "agy"):
        try:
            command = cli_argv(name)
            result = subprocess.run([*command, "--version"], cwd=ROOT, capture_output=True, text=True, errors="replace")
            print(f"{name}: {result.stdout.strip() or result.stderr.strip()}")
            failed = failed or bool(result.returncode)
        except Stop as e:
            print(e)
            failed = True
    print(f"Python: {sys.version.split()[0]}")
    try:
        root = Path(git_text("rev-parse", "--show-toplevel")).resolve()
        if root != ROOT:
            raise Stop("Kit is not directly inside the Git repository root.")
        print(f"Repository: {root}")
    except Stop as e:
        print(e)
        failed = True
    return 1 if failed else 0

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    start = sub.add_parser("run")
    start.add_argument("--gemini-model")
    modes = start.add_mutually_exclusive_group()
    modes.add_argument("--plan-only", action="store_true")
    modes.add_argument("--auto-implement", action="store_true")
    sub.add_parser("check")
    sub.add_parser("review")
    args = parser.parse_args()
    try:
        if args.action == "check":
            return check()
        if args.action == "review":
            review_latest()
        else:
            new_run(args)
        return 0
    except (Stop, OSError, ValueError, EOFError) as exc:
        print(f"STOPPED: {exc}", file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        print("\nCanceled. Inspect the working tree before retrying.", file=sys.stderr)
        return 130

if __name__ == "__main__":
    sys.exit(main())
