"""Offline integration checks; no real model calls or game changes. Designed for POSIX."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

KIT = Path(__file__).resolve().parents[1]

@unittest.skipUnless(os.name == "posix", "fake executable test harness uses POSIX")
class TestTeam(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name) / "repo"
        self.root.mkdir()
        self.bin = Path(self.temp.name) / "bin"
        self.bin.mkdir()
        self.trace = Path(self.temp.name) / "trace"
        self.env = dict(os.environ, PATH=str(self.bin) + os.pathsep + os.environ["PATH"],
                        PAH_TRACE=str(self.trace), PAH_FAKE="normal")
        self.git("init", "-b", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.invalid")
        (self.root / "game.gd").write_text("original\n")
        self.git("add", "game.gd")
        self.git("commit", "-m", "baseline")
        self.git("switch", "-c", "ai/test")
        self.kit = self.root / KIT.name
        shutil.copytree(KIT, self.kit, ignore=shutil.ignore_patterns("__pycache__", "runs"))
        fake = '''#!/usr/bin/env python3
import os,sys
from pathlib import Path
name = Path(sys.argv[0]).name
with open(os.environ["PAH_TRACE"],"a") as f: f.write(name+"\\n")
mode=os.environ["PAH_FAKE"]
if name=="agy" and mode=="failure": sys.exit(7)
if name=="agy" and mode=="mutate": Path("game.gd").write_text("bad")
if name=="claude": Path("game.gd").write_text("approved change")
print("# fake "+name+" report")
'''
        for n in ("agy", "codex", "claude"):
            f = self.bin / n
            f.write_text(fake)
            f.chmod(0o755)

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.root, check=True, capture_output=True)

    def run_team(self, *args, answer="YES\n"):
        return subprocess.run([sys.executable, str(self.kit / "ai_team.py"), *args],
                              cwd=self.root, env=self.env, text=True, input=answer, capture_output=True)

    def calls(self):
        return self.trace.read_text().splitlines() if self.trace.exists() else []

    def test_approved_automatic_handoff_and_rereview(self):
        r = self.run_team("run", "--gemini-model", "gemini-test", "--auto-implement")
        self.assertEqual(r.returncode, 0, r.stderr + r.stdout)
        self.assertEqual(self.calls(), ["agy", "codex", "claude", "codex"])
        self.assertEqual((self.root / "game.gd").read_text(), "approved change")
        self.assertTrue(list((self.kit / "runs").glob("*/IMPLEMENTATION.md")))
        r = self.run_team("review")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(self.calls()[-1], "codex")

    def test_interactive_handoff(self):
        r = self.run_team("run", "--gemini-model", "gemini-test")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(self.calls(), ["agy", "codex", "claude", "codex"])

    def test_declined_approval(self):
        r = self.run_team("run", "--gemini-model", "gemini-test", answer="NO\n")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(self.calls(), ["agy", "codex"])
        self.assertEqual((self.root / "game.gd").read_text(), "original\n")

    def test_plan_only(self):
        r = self.run_team("run", "--gemini-model", "gemini-test", "--plan-only", answer="")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(self.calls(), ["agy", "codex"])

    def test_failed_stage_stops(self):
        self.env["PAH_FAKE"] = "failure"
        r = self.run_team("run", "--gemini-model", "gemini-test")
        self.assertEqual(r.returncode, 1)
        self.assertEqual(self.calls(), ["agy"])

    def test_readonly_mutation_stops(self):
        self.env["PAH_FAKE"] = "mutate"
        r = self.run_team("run", "--gemini-model", "gemini-test")
        self.assertEqual(r.returncode, 1)
        self.assertIn("read-only stage changed", r.stderr)
        self.assertEqual(self.calls(), ["agy"])

    def test_main_guard(self):
        self.git("switch", "main")
        r = self.run_team("run", "--gemini-model", "gemini-test")
        self.assertEqual(r.returncode, 1)
        self.assertEqual(self.calls(), [])

    def test_dirty_guard(self):
        (self.root / "game.gd").write_text("old edits")
        r = self.run_team("run", "--gemini-model", "gemini-test")
        self.assertEqual(r.returncode, 1)
        self.assertEqual(self.calls(), [])

if __name__ == "__main__":
    unittest.main()
