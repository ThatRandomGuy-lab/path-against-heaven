#!/usr/bin/env python3
"""Path Against Heaven art generator (Civitai Orchestration, yellow Buzz).

  python3 tools/civitai_gen.py dry   <batch>          # prompts + cost estimate (free)
  python3 tools/civitai_gen.py run   <batch> [ID ...] # generate within the batch's buzz_cap
  python3 tools/civitai_gen.py fetch <batch> [ID ...] # re-download finished jobs (free)

Batches live in art/batches/<batch>.json, style in art/style_lock.json,
tag blocks ({KEY}) in art/CHARACTER_SHEETS.md. Spend is logged to art/BUZZ_LOG.md.
Auth: in the Claude Code cloud session the network proxy injects the API key. On your own PC, set the
environment variable CIVITAI_API_KEY instead (never write the key into any file in this repo).
"""
import json, os, random, re, subprocess, sys, tempfile, time
try:
    import fcntl   # Linux / macOS
except ImportError:   # Windows: no fcntl; runs are not parallel there, so the manifest lock is a no-op
    fcntl = None

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
ART = os.path.join(ROOT, "art")
API = "https://orchestration.civitai.com/v2/consumer/workflows"
STYLE = json.load(open(os.path.join(ART, "style_lock.json")))
MANIFEST = os.path.join(ART, "manifest.json")
LOG = os.path.join(ART, "BUZZ_LOG.md")


def tag_blocks():
    blocks = {}
    for line in open(os.path.join(ART, "CHARACTER_SHEETS.md")):
        cells = [c.strip() for c in line.split("|")]
        if len(cells) > 4 and re.fullmatch(r"[A-Z_]+", cells[1] or ""):
            blocks[cells[1]] = cells[3]
    return blocks


def build_prompt(job, blocks):
    p = job["prompt"]
    for k in re.findall(r"\{([A-Z_]+)\}", p):
        if k not in blocks:
            sys.exit(f"unknown tag block {{{k}}} in {job['id']}")
        p = p.replace("{" + k + "}", blocks[k])
    neg = STYLE["neg_base"] + ("" if job.get("mature") else STYLE["neg_sfw_extra"]) + job.get("neg_extra", "")
    if job.get("recipe"):
        e = STYLE["recipes"][job["recipe"]]
        return e["prefix"] + p, e["neg"] + job.get("neg_extra", "")
    if job.get("env"):
        e = STYLE["env"]
        return e["prefix"] + p, e["neg"] + job.get("neg_extra", "")
    prefix = STYLE.get("prefix_texture", STYLE["prefix"]) if job.get("texture") else STYLE["prefix"]
    return prefix + p, neg


def _auth_header_file():
    """The Authorization header in a private temp file (curl -H @file), so a real key never appears on a
    command line or in tool logs. Without CIVITAI_API_KEY the cloud proxy replaces the placeholder."""
    key = os.environ.get("CIVITAI_API_KEY", "").strip() or "proxy-injected"
    fd, path = tempfile.mkstemp(suffix=".hdr")
    with os.fdopen(fd, "w") as f:
        f.write("Authorization: Bearer %s\n" % key)
    return path


def call(method, url, body=None):
    hdr = _auth_header_file()
    cmd = ["curl", "-sS", "-m", "180", "-X", method, url,
           "-H", "@" + hdr, "-H", "Content-Type: application/json"]
    tmp = None
    if body is not None:
        data = json.dumps(body)
        if len(data) > 100000:   # big bodies (paint-over images) go through a file, not argv
            fd, tmp = tempfile.mkstemp(suffix=".json")
            with os.fdopen(fd, "w") as f:
                f.write(data)
            cmd += ["--data-binary", "@" + tmp]
        else:
            cmd += ["--data-binary", data]
    r = subprocess.run(cmd, capture_output=True, text=True)
    os.remove(hdr)
    if tmp:
        os.remove(tmp)
    try:
        return json.loads(r.stdout)
    except Exception:
        return {"_raw": r.stdout[:800], "_err": r.stderr[:400]}


def body(job, prompt, neg):
    w, h = STYLE["sizes"][job["size"]]
    e = STYLE["recipes"][job["recipe"]] if job.get("recipe") else (STYLE["env"] if job.get("env") else STYLE)
    inp = {"engine": "sdcpp", "ecosystem": e.get("ecosystem", "sdxl"), "operation": "createImage", "model": e["model"],
           "prompt": prompt, "negativePrompt": neg, "width": w, "height": h,
           "cfgScale": e["cfgScale"], "steps": e["steps"], "quantity": job.get("quantity", 1)}
    if e.get("loras"):
        inp["loras"] = dict(e["loras"])
    inp["seed"] = job["seed"]  # always explicit: the API does not report seeds back
    if job.get("init_image"):
        # paint-over (img2img): repaint a rendered pose in the style lock, keeping its composition
        import base64
        raw = open(os.path.join(ROOT, job["init_image"]), "rb").read()
        mime = "image/png" if job["init_image"].endswith(".png") else "image/jpeg"
        inp["operation"] = "createVariant"
        inp["image"] = "data:%s;base64,%s" % (mime, base64.b64encode(raw).decode())
        inp["strength"] = float(job.get("strength", 0.55))
    return {"allowMatureContent": bool(job.get("mature")), "steps": [{"$type": "imageGen", "input": inp}]}


def save_manifest(man, keys):
    """Merge this run's entries into the manifest on disk under a lock (parallel batches are safe)."""
    with open(MANIFEST + ".lock", "w") as lk:
        if fcntl:
            fcntl.flock(lk, fcntl.LOCK_EX)
        disk = json.load(open(MANIFEST)) if os.path.exists(MANIFEST) else {}
        for k in keys:
            if k in man:
                disk[k] = man[k]
        json.dump(disk, open(MANIFEST, "w"), indent=1)
        if fcntl:
            fcntl.flock(lk, fcntl.LOCK_UN)


def cost_of(r):
    c = r.get("cost") or {}
    return float(c.get("total", 0) or 0)


def images(r):
    try:
        return r["steps"][0]["output"]["images"]
    except Exception:
        return None


def download(batch, jid, imgs, wf):
    out = os.path.join(ART, "raw", batch)
    os.makedirs(out, exist_ok=True)
    saved = []
    for i, im in enumerate(imgs or []):
        if not im.get("available") or not im.get("url"):
            print("   image not available:", json.dumps(im)[:200]); continue
        path = os.path.join(out, f"{jid}_{i}.jpg")
        r = subprocess.run(["curl", "-sS", "-f", "-L", "-m", "120", "-o", path, im["url"]], capture_output=True, text=True)
        ok = r.returncode == 0 and os.path.getsize(path) > 1000
        print("   ", "saved " + os.path.relpath(path, ROOT) if ok else "DOWNLOAD FAILED", "| seed+%d" % i, "| nsfwLevel:", im.get("nsfwLevel"))
        if ok:
            saved.append({"path": os.path.relpath(path, ROOT), "seed": im.get("seed")})
    return saved


def log(batch, jid, buzz, status):
    new = not os.path.exists(LOG)
    with open(LOG, "a") as f:
        if new:
            f.write("# Buzz log\n\n| Time (UTC) | Batch | Job | Buzz | Status |\n|---|---|---|---|---|\n")
        f.write(f"| {time.strftime('%Y-%m-%d %H:%M', time.gmtime())} | {batch} | {jid} | {buzz:.1f} | {status} |\n")


def main():
    a = sys.argv[1:]
    if len(a) < 2 or a[0] not in ("dry", "run", "fetch"):
        sys.exit(__doc__)
    mode, batch, only = a[0], a[1], set(a[2:])
    spec = json.load(open(os.path.join(ART, "batches", batch + ".json")))
    man = json.load(open(MANIFEST)) if os.path.exists(MANIFEST) else {}
    blocks = tag_blocks()
    cap = float(spec["buzz_cap"])
    spent = sum(v.get("buzz", 0) for v in man.values() if v.get("batch") == batch)
    total_est = 0.0
    touched = []
    for job in spec["jobs"]:
        jid = job["id"]
        if only and jid not in only:
            continue
        prompt, neg = build_prompt(job, blocks)
        if "seed" not in job:
            job["seed"] = man.get(jid, {}).get("seed") or random.randint(1, 2**31 - 2)
        b = body(job, prompt, neg)
        touched.append(jid)
        if mode == "fetch":
            if jid in man:
                r = call("GET", f"{API}/{man[jid]['workflow']}")
                man[jid]["images"] = download(batch, jid, images(r), man[jid]["workflow"])
            continue
        est = cost_of(call("POST", API + "?whatif=true", b))
        total_est += est
        if mode == "dry":
            print(f"{jid}: ≈{est:.1f} Buzz ×{job.get('quantity', 1)}\n   + {prompt}\n   - {neg}\n")
            continue
        if man.get(jid, {}).get("status") == "succeeded":
            print(f"{jid}: already done, skipped"); continue
        if spent + est > cap:
            print(f"{jid}: STOP, would exceed batch cap ({spent:.1f}+{est:.1f} > {cap})"); break
        r = call("POST", API + "?wait=60", b)
        wid = r.get("id")
        for _ in range(8):
            if not wid or r.get("status") in ("succeeded", "failed", "canceled", "expired"):
                break
            r = call("GET", f"{API}/{wid}?wait=60")
        status = r.get("status", "error")
        buzz = cost_of(r) or est
        print(f"{jid}: {status} | {buzz:.1f} Buzz | workflow {wid} {(r.get('_raw') or '')[:200]}")
        saved = download(batch, jid, images(r), wid) if status == "succeeded" else []
        if wid:
            spent += buzz
            man[jid] = {"batch": batch, "workflow": wid, "status": status, "buzz": buzz, "seed": job["seed"],
                        "prompt": prompt, "images": saved}
            log(batch, jid, buzz, status)
        save_manifest(man, touched)
    save_manifest(man, touched)
    if mode == "dry":
        print(f"TOTAL ≈ {total_est:.1f} Buzz (cap {cap})")
    elif mode == "run":
        print(f"Batch {batch} spent: {spent:.1f} / {cap} Buzz")


if __name__ == "__main__":
    main()
