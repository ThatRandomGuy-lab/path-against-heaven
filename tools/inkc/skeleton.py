#!/usr/bin/env python3
"""After rewriting the words of an event file: is everything that works still there?  Compares the working parts (tags, effects,
conditions, fights, jumps) of project/ink/events/<name>.ink with the last commit.  python3 tools/inkc/skeleton.py name ..."""
import re, subprocess, sys, collections
def parts(t):
    out = collections.Counter(); knot = ""
    for l in t.split("\n"):
        s = l.strip(); m = re.match(r"=== *(\w+)", s)
        if m: knot = m.group(1); out[(knot, "knot")] += 1; continue
        if s.startswith("//"): continue
        if re.match(r"# *\w+", s) and not s.startswith("# mood"): out[(knot, s)] += 1; continue
        for m in re.finditer(r"# fight: *\w+|# cg: *\w+|# cast: *\w+|-> *\w+", s): out[(knot, m.group(0).replace(" ", ""))] += 1
        if s.startswith("~"): out[(knot, re.sub(r'(log|rumour|remember)\(.*', r"\1", s))] += 1
        m = re.match(r"([+*-] *)+(\{[^}]*\})?", s)
        if m and s[0] in "+*": out[(knot, "choice " + re.sub(r"\s", "", m.group(0)))] += 1
        for m in re.finditer(r"§lock:([^§]*)§", s): out[(knot, "lock " + m.group(1))] += 1
        for m in re.finditer(r"\{(\w[^{}:]*):", s):
            if s[0] not in "+*" and not re.match(r"(male|soul)", m.group(1)): out[(knot, "if " + m.group(1).replace(" ", ""))] += 1
    return out
bad = 0
for n in sys.argv[1:]:
    p = "project/ink/events/%s.ink" % n; a = parts(subprocess.run(["git", "show", "HEAD:" + p], capture_output=True, text=True).stdout); T = open(p).read(); b = parts(T)
    for k in (a - b): print(n, "LOST ", *k, (a - b)[k]); bad += 1
    for k in (b - a): print(n, "NEW  ", *k, (b - a)[k]); bad += 1
    old = subprocess.run(["git", "show", "HEAD:" + p], capture_output=True, text=True).stdout; print(n, "words", len(old.split()), "->", len(T.split()))
sys.exit(1 if bad else 0)
