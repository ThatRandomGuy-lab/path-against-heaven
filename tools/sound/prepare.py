#!/usr/bin/env python3
"""Sound for the game: from downloaded files to res://audio (L8, DESIGN/08 §5).

sources.json names every sound the game asks for (Sound.files() in project/scripts/ui/sound.gd) and what is wanted.
Put the downloads into art/raw/sound/ (not in git), fill in file, title, author, licence and page, then run this script. It
  - refuses a file without a clear free licence (LICENCES), without an author or without its page,
  - cuts, turns effects into mono, levels them, makes loops without a seam, and writes OGG Vorbis,
  - measures the finished files and complains about what is out of the limits,
  - writes project/audio/LICENSES.md and project/data/credits.json.

  python3 tools/sound/prepare.py            all entries that have a file
  python3 tools/sound/prepare.py --list     what is still missing
Options of an entry: start, end (seconds of the source), blend (seconds, how long the end of a loop melts into its beginning;
0 = the piece loops by itself), db (louder or softer than usual), changes (words for the licence list).
Needs ffmpeg and numpy.
"""
import argparse, json, pathlib, re, subprocess, sys
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[2]
RATE = 44100
LICENCES = {"CC0 1.0", "CC-BY 3.0", "CC-BY 4.0", "OGA-BY 3.0", "OGA-BY 4.0"}
LOUD = {"music": -20.0, "ambience": -28.0}   # LUFS
PEAK = -4.0          # dBFS before encoding; the limit for the finished file is -3
LIMIT = -3.0
LENGTH = {"music": (90, 240), "ambience": (15, 180), "effects": (0.03, 6)}   # seconds
CODE = {"music": ["-b:a", "104k"], "ambience": ["-b:a", "80k"], "effects": ["-q:a", "5"]}


def ff(*args, data=None):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostdin" if data is None else "-y", *map(str, args)], input=data, capture_output=True)
    if r.returncode:
        raise RuntimeError(r.stderr.decode(errors="replace")[-600:])
    return r


def read(path, channels):
    raw = ff("-v", "error", "-i", path, "-map", "0:a:0", "-ac", channels, "-ar", RATE, "-f", "f32le", "-").stdout
    return np.frombuffer(raw, np.float32).reshape(-1, channels).astype(np.float64)


def write(path, x, kind):
    path.parent.mkdir(parents=True, exist_ok=True)
    ff("-v", "error", "-f", "f32le", "-ar", RATE, "-ac", x.shape[1], "-i", "-", "-c:a", "libvorbis", *CODE[kind], "-map_metadata", "-1", path,
       data=x.astype(np.float32).tobytes())


def lufs(x):
    log = ff("-f", "f32le", "-ar", RATE, "-ac", x.shape[1], "-i", "-", "-af", "ebur128", "-f", "null", "-", data=x.astype(np.float32).tobytes()).stderr.decode()
    return float(re.findall(r"I:\s+(-?[\d.]+|-inf) LUFS", log)[-1])


def db(v):
    return 20 * np.log10(max(float(v), 1e-9))


def trim(x, floor=-50.0):
    """Cut the silence before and after."""
    loud = np.flatnonzero(np.abs(x).max(axis=1) > 10 ** (floor / 20) * np.abs(x).max())
    return x[max(0, loud[0] - 64):loud[-1] + 1]


def melt(x, seconds):
    """A loop without a seam: the last seconds fade into the first ones, so the end runs on into the beginning."""
    n = min(int(seconds * RATE), len(x) // 3)
    if n < 2:
        return x
    k = np.linspace(0, np.pi / 2, n)[:, None]
    return np.concatenate([x[:n] * np.sin(k) + x[-n:] * np.cos(k), x[n:-n]])


def level(x, kind, extra):
    if kind == "effects":
        return x * 10 ** ((PEAK + min(extra, 0.0) - db(np.abs(x).max())) / 20)
    x = x * 10 ** ((LOUD[kind] + extra - lufs(x)) / 20)
    top = 10 ** (PEAK / 20)
    if np.abs(x).max() > top:   # only the tips: a soft knee from 70% of the limit
        knee = 0.7 * top
        a = np.abs(x)
        x = np.sign(x) * np.where(a > knee, knee + (top - knee) * np.tanh((a - knee) / (top - knee)), a)
    return x


def seam(x):
    """The jump from the last sample to the first, against the usual step from sample to sample."""
    usual = np.percentile(np.abs(np.diff(x, axis=0)), 99) + 1e-6
    return float(np.abs(x[0] - x[-1]).max() / usual)


def make(e, src, out):
    kind = e["name"].split("/")[0]
    x = read(src / e["file"], 1 if kind == "effects" else 2)
    x = x[int(e.get("start", 0) * RATE):int(e["end"] * RATE) if e.get("end") else None]
    if not len(x) or np.abs(x).max() < 1e-4:
        raise RuntimeError("the source is silent")
    x = trim(x)
    if kind == "effects":
        n = min(len(x) // 4, int(0.03 * RATE))
        if n:
            x[-n:] *= np.linspace(1, 0, n)[:, None]
    else:
        x = melt(x, float(e.get("blend", 4.0)))
    x = level(x, kind, float(e.get("db", 0.0)))
    path = out / (e["name"] + ".ogg")
    for _ in range(3):   # the encoder may push a tip over the limit
        write(path, x, kind)
        y = read(path, x.shape[1])
        if db(np.abs(y).max()) <= LIMIT - 0.1:
            break
        x *= 0.9
    lo, hi = LENGTH[kind]
    s = len(y) / RATE
    bad = [w for ok, w in [(lo <= s <= hi, f"length {s:.1f} s, wanted {lo} to {hi}"), (db(np.abs(y).max()) <= LIMIT, "too loud a peak"),
                           (kind == "effects" or seam(y) < 6, f"a click where it loops ({seam(y):.0f}x)")] if not ok]
    print(f"{e['name']:26} {s:7.1f} s  peak {db(np.abs(y).max()):6.1f} dB" + (f"  {lufs(y):6.1f} LUFS  seam {seam(y):.1f}" if kind != "effects" else "")
          + f"  {path.stat().st_size / 1024:6.0f} KB" + ("   !! " + "; ".join(bad) if bad else ""))
    return not bad


def refuse(e):
    if e.get("licence") not in LICENCES:
        return f"licence {e.get('licence')!r} is not one of {', '.join(sorted(LICENCES))}"
    for k in ("title", "author", "page"):
        if not str(e.get(k, "")).strip():
            return f"no {k}"
    return "" if str(e["page"]).startswith("https://") else "the page is no https:// address"


def papers(done, out, data):
    rows = "\n".join(f"| {e['name']}.ogg | [{e['title']}]({e['page']}) | {e['author']} | {e['licence']} | {changes(e)} |" for e in done)
    (out / "LICENSES.md").write_text("# Licences of all sound files\n\nWritten by `tools/sound/prepare.py` from `tools/sound/sources.json`; change it there.\n\n"
        + (f"| File | Source | Author | Licence | Changed |\n|---|---|---|---|---|\n{rows}\n" if done else "There are no sound files yet.\n"), encoding="utf-8")
    seen, thanks = set(), []
    for e in done:
        if (e["page"], e["title"]) not in seen:
            seen.add((e["page"], e["title"]))
            thanks.append({k: e[k] for k in ("title", "author", "licence", "page")} | {"changes": changes(e)})
    data.parent.mkdir(parents=True, exist_ok=True)
    data.write_text(json.dumps({"sound": thanks}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def changes(e):
    return e.get("changes") or ("cut, mono, level, OGG" if e["name"].startswith("effects/") else "cut, level, loop, OGG")


def main():
    p = argparse.ArgumentParser(description="Prepare the sound files of the game.")
    p.add_argument("--list", action="store_true", help="only show what is missing")
    p.add_argument("--sources", type=pathlib.Path, default=pathlib.Path(__file__).with_name("sources.json"))
    p.add_argument("--raw", type=pathlib.Path, default=ROOT / "art/raw/sound")
    p.add_argument("--out", type=pathlib.Path, default=ROOT / "project/audio")
    p.add_argument("--credits", type=pathlib.Path, default=ROOT / "project/data/credits.json")
    a = p.parse_args()
    entries = json.loads(a.sources.read_text(encoding="utf-8"))
    if a.list:
        for e in entries:
            if not e.get("file"):
                print(f"{e['name']:26} {e['wanted']}")
        return 0
    done, bad = [], 0
    for e in entries:
        if not e.get("file"):
            continue
        no = refuse(e)
        try:
            if no:
                raise RuntimeError(no)
            bad += not make(e, a.raw, a.out)
            done.append(e)
        except (RuntimeError, OSError) as err:
            bad += 1
            print(f"{e['name']:26} left out: {err}")
    papers(done, a.out, a.credits)
    print(f"{len(done)} files, {len(entries) - len(done)} still missing, {bad} to look at")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
