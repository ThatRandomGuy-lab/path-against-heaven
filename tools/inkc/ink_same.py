#!/usr/bin/env python3
"""Rewrite check (DESIGN/30): the new text of an event file must keep the old bones.
  python3 tools/inkc/ink_same.py <file.ink> [<git revision, default HEAD>]
Compares, knot by knot and in order: tags (except title), every ~ call (its words may change, its numbers and ids may
not), choices with their conditions and locks, diverts, gathers and fights. Also prints the style numbers of the prose."""
import re, statistics as st, subprocess, sys, os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
WORDS = {"log", "rumour", "remember", "grudge"}      # calls whose last string is prose
BANNED = ["like a cook", "vegetable", "laundry", "which is worse", "which makes it worse", "You let him wonder", "You let her wonder",
          "black seed", "Black Seed", "man in black", "okay", "customer", "gentleman", "chess"]


def knots(text):
    out, cur = {}, None
    for ln in text.split("\n"):
        m = re.match(r"^===+\s*(\w+)", ln) or re.match(r"^=\s*(\w+)\s*$", ln)
        if m:
            cur = (ln.count("=") > 1 and m.group(1)) or (cur.split(".")[0] + "." + m.group(1) if cur else m.group(1))
            out[cur] = []
        elif cur:
            out[cur].append(ln)
    return out


def bones(lines):
    b = []
    for ln in lines:
        s = ln.strip()
        if not s or s.startswith("//"):
            continue
        for t in re.findall(r"#\s*([a-z_]+(?::[^#]*)?)", s):
            if not t.startswith(("title", "mood")):
                b.append("#" + re.sub(r"\s+", " ", t).strip())
        s = re.sub(r"\s#\s*[a-z_]+.*$", "", s)
        if s.startswith("#"):
            continue
        m = re.match(r"^([+*-](?:\s*[+*])*)\s*(?:\((\w+)\))?\s*((?:\{[^}]*\}\s*)*)(.*)$", s)
        if m and not s.startswith("->"):
            cond = re.sub(r"\s+", "", m.group(3)) if m.group(1)[0] != "-" else ""
            lock = re.findall(r"§(lock|fate):([^§]*)§", m.group(4))
            b.append("%s%s%s%s" % (m.group(1).replace(" ", ""), m.group(2) or "", cond, "".join("§" + (l[1] if l[0] == "lock" else "fate") for l in lock)))
            s = m.group(4)
        for c in re.findall(r"~\s*(.+)$", s) if s.lstrip().startswith("~") else []:
            fn = re.match(r"(\w+)\(", c)
            if fn and fn.group(1) in WORDS:
                c = re.sub(r'"[^"]*"\s*\)\s*$', '"…")', c) if fn.group(1) != "grudge" else c
            b.append("~" + re.sub(r"\s+", "", c))
        b += ["->" + d for d in re.findall(r"->\s*([\w.]+)", s)]
    return b


def style(text):
    prose = []
    for ln in text.split("\n"):
        s = ln.strip()
        if not s or s[0] in "#~=/{}" or s.startswith("VAR") or s.startswith("->"):
            continue
        s = re.sub(r"^[+*\-]\s*(\(\w+\))?\s*(\{[^}]*\})*\s*(\[[^\]]*\])?", "", s)
        s = re.sub(r"\{[^{}]*:|\}|\||->\s*\w+|#.*$", " ", s).strip()
        if len(s.split()) > 2:
            prose.append(s)
    sents = [x for p in prose for x in re.split(r'(?<=[.!?…])["”]?\s+', p) if x.split()]
    if not sents:
        return ""
    w = [len(x.split()) for x in sents]
    return "%d words, middle sentence %.0f, sentences under 5 words %d%%, middle paragraph %.0f" % (
        sum(w), st.median(w), 100 * sum(x < 5 for x in w) / len(w), st.median(len(p.split()) for p in prose))


def main():
    path = os.path.relpath(os.path.abspath(sys.argv[1]), ROOT)
    rev = sys.argv[2] if len(sys.argv) > 2 else "HEAD"
    new = open(os.path.join(ROOT, path), encoding="utf8").read()
    old = subprocess.run(["git", "show", "%s:%s" % (rev, path)], cwd=ROOT, capture_output=True, text=True).stdout
    a, b = knots(old), knots(new)
    bad = 0
    for k in list(a) + [k for k in b if k not in a]:
        if k not in a or k not in b:
            print("KNOT %s: %s" % (k, "new" if k not in a else "missing")); bad += 1; continue
        x, y = bones(a[k]), bones(b[k])
        if x != y:
            bad += 1
            i = next((i for i in range(min(len(x), len(y))) if x[i] != y[i]), min(len(x), len(y)))
            print("KNOT %s differs at step %d:\n   old %s\n   new %s" % (k, i, x[i:i + 3], y[i:i + 3]))
    for w in BANNED:
        for m in re.finditer(re.escape(w), re.sub(r"(?m)^#.*$", "", new)):
            print("WORD '%s' in line %d" % (w, new.count("\n", 0, m.start()) + 1)); bad += 1
    print("old:", style(old)); print("new:", style(new))
    print("SAME BONES" if not bad else "%d PROBLEMS" % bad)
    sys.exit(1 if bad else 0)


main()
