#!/usr/bin/env python3
"""Run the Civitai art batches on a rented GPU (ComfyUI), with no Buzz.

  python3 tools/gpu_gen.py pack BATCH... [-o bundle.zip]   # in the repo: zip what the GPU machine needs
  python3 tools/gpu_gen.py dry  BATCH...                   # list the images that would be made
  python3 tools/gpu_gen.py run  BATCH... [--takes N] [--ids ID,ID] [--sampler NAME]
  PAH_PORT=8189 python3 tools/gpu_gen.py run BATCH...      # a second run beside the first

`run` is the only command for the GPU machine. It installs ComfyUI, downloads the checkpoints, makes
the images into art/raw/gpu/<batch>/ and zips them as gpu_results.zip. Run it again to resume.
Unzip the results in the repo root: they never overwrite the Civitai originals in art/raw/<batch>/.

The same seed does not give the same picture as on Civitai, so compare before moving a batch over.
Covers the SDXL recipes without LoRAs (default, manhua, env, prop). Jobs marked "mature" are skipped.
"""
import argparse, atexit, hashlib, json, os, shutil, subprocess, sys, time, urllib.error, urllib.parse, urllib.request
import zipfile, zlib

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import civitai_gen  # same prompts and tag blocks as the Civitai runs

COMFY = os.path.join(ROOT, ".comfyui")
COMFY_TAG = "v0.49.0"
PORT = os.environ.get("PAH_PORT", "8188")   # another port runs a second ComfyUI beside the first
URL = "http://127.0.0.1:" + PORT
OUT = os.path.join(ROOT, "art", "raw", "gpu")
# Civitai model versions whose download needs no API key, with the sampler for each.
MODELS = {
    "2883731": ("euler_ancestral", "normal"),  # WAI-illustrious: characters and scenes
    "354657": ("dpmpp_sde", "karras"),         # DreamShaper XL Lightning: places and props
}
HTTP = urllib.request.build_opener(urllib.request.ProxyHandler({}))  # localhost: never through a proxy


def load_jobs(batches, only=None):
    """Return (jobs, skipped). Each job holds everything needed to make its images."""
    style = civitai_gen.STYLE
    blocks = civitai_gen.tag_blocks()
    man = json.load(open(civitai_gen.MANIFEST)) if os.path.exists(civitai_gen.MANIFEST) else {}
    jobs, skipped = [], []
    for batch in batches:
        spec = json.load(open(os.path.join(ROOT, "art", "batches", batch + ".json")))
        for j in spec["jobs"]:
            jid = j["id"]
            if only and jid not in only:
                continue
            recipe = style["recipes"][j["recipe"]] if j.get("recipe") else (style["env"] if j.get("env") else style)
            version = recipe["model"].split("@")[-1]
            if j.get("mature"):
                skipped.append((batch, jid, "marked mature"))
            elif recipe.get("ecosystem", "sdxl") != "sdxl" or recipe.get("loras") or version not in MODELS:
                skipped.append((batch, jid, "recipe %s is not supported here" % j.get("recipe")))
            else:
                prompt, neg = civitai_gen.build_prompt(j, blocks)
                seed = j.get("seed") or man.get(jid, {}).get("seed") or zlib.crc32(jid.encode())
                w, h = style["sizes"][j["size"]]
                jobs.append({"batch": batch, "id": jid, "prompt": prompt, "neg": neg, "width": w, "height": h,
                             "steps": recipe["steps"], "cfg": recipe["cfgScale"], "version": version,
                             "seed": int(seed), "quantity": int(j.get("quantity", 1)),
                             "init": j.get("init_image"), "strength": float(j.get("strength", 0.55)),
                             "mask": j.get("mask") if j.get("init_image") else None})
    return jobs, skipped


def workflow(job, seed, sampler=None, init_name=None, mask_name=None):
    """The ComfyUI graph for one image. With init_name it paints over that picture; with mask_name only where the
    mask is white, and everything else stays exactly as it was."""
    name, scheduler = MODELS[job["version"]]
    g = {
        "ckpt": ("CheckpointLoaderSimple", {"ckpt_name": "civitai_%s.safetensors" % job["version"]}),
        "pos": ("CLIPTextEncode", {"text": job["prompt"], "clip": ["ckpt", 1]}),
        "neg": ("CLIPTextEncode", {"text": job["neg"], "clip": ["ckpt", 1]}),
        "sample": ("KSampler", {"model": ["ckpt", 0], "positive": ["pos", 0], "negative": ["neg", 0],
                                "latent_image": ["latent", 0], "seed": seed, "steps": job["steps"],
                                "cfg": job["cfg"], "sampler_name": sampler or name, "scheduler": scheduler,
                                "denoise": job["strength"] if init_name else 1.0}),
        "decode": ("VAEDecode", {"samples": ["sample", 0], "vae": ["ckpt", 2]}),
        "save": ("SaveImage", {"images": ["decode", 0], "filename_prefix": "pah"}),
    }
    if init_name:
        g["load"] = ("LoadImage", {"image": init_name})
        g["scale"] = ("ImageScale", {"image": ["load", 0], "upscale_method": "lanczos", "width": job["width"],
                                     "height": job["height"], "crop": "disabled"})
        g["latent"] = ("VAEEncode", {"pixels": ["scale", 0], "vae": ["ckpt", 2]})
        if mask_name:
            g["mask"] = ("LoadImageMask", {"image": mask_name, "channel": "red"})
            g["masked"] = ("SetLatentNoiseMask", {"samples": ["latent", 0], "mask": ["mask", 0]})
            g["sample"][1]["latent_image"] = ["masked", 0]
            g["paste"] = ("ImageCompositeMasked", {"destination": ["scale", 0], "source": ["decode", 0], "x": 0, "y": 0,
                                                   "resize_source": False, "mask": ["mask", 0]})
            g["save"][1]["images"] = ["paste", 0]
    else:
        g["latent"] = ("EmptyLatentImage", {"width": job["width"], "height": job["height"], "batch_size": 1})
    return {k: {"class_type": c, "inputs": i} for k, (c, i) in g.items()}


def api(path, body=None):
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(URL + path, data=data, headers={"Content-Type": "application/json"})
    try:
        with HTTP.open(req, timeout=60) as r:
            return r.read()
    except urllib.error.HTTPError as e:
        raise RuntimeError("ComfyUI %s: %s" % (e.code, e.read().decode(errors="replace")[:600]))


def sh(*cmd):
    print("$", " ".join(cmd), flush=True)
    subprocess.run(cmd, check=True)


def fetch_model(version):
    path = os.path.join(COMFY, "models", "checkpoints", "civitai_%s.safetensors" % version)
    if os.path.exists(path):
        return
    part = path + ".part"
    sh("curl", "-L", "--fail", "--retry", "3", "-C", "-", "-o", part,
       "https://civitai.com/api/download/models/" + version)
    try:
        r = subprocess.run(["curl", "-sS", "--fail", "-m", "60",
                            "https://civitai.com/api/v1/model-versions/" + version],
                           capture_output=True, text=True, check=True)
        want = json.loads(r.stdout)["files"][0]["hashes"]["SHA256"].lower()
    except Exception as e:
        want = None
        print("warning: could not read the checksum (%s); not verified" % e)
    if want:
        h = hashlib.sha256()
        with open(part, "rb") as f:
            for chunk in iter(lambda: f.read(1 << 22), b""):
                h.update(chunk)
        if h.hexdigest() != want:
            os.remove(part)
            sys.exit("checksum mismatch for model %s: run again to download it afresh" % version)
    os.replace(part, path)


def setup(versions):
    if not os.path.exists(os.path.join(COMFY, "main.py")):
        sh("git", "clone", "--depth", "1", "--branch", COMFY_TAG, "https://github.com/comfyanonymous/ComfyUI", COMFY)
    done = os.path.join(COMFY, ".deps-ok")
    if not os.path.exists(done):
        sh(sys.executable, "-m", "pip", "install", "-q", "-r", os.path.join(COMFY, "requirements.txt"))
        open(done, "w").close()
    for v in versions:
        fetch_model(v)


def start_server(extra=()):
    try:
        api("/system_stats")
        return
    except (OSError, RuntimeError):
        pass
    log = os.path.join(ROOT, "comfyui.log" if PORT == "8188" else "comfyui_%s.log" % PORT)
    proc = subprocess.Popen([sys.executable, "main.py", "--listen", "127.0.0.1", "--port", PORT,
                             "--disable-auto-launch", *extra],
                            cwd=COMFY, stdout=open(log, "w"), stderr=subprocess.STDOUT)
    atexit.register(proc.terminate)
    for _ in range(300):
        time.sleep(1)
        if proc.poll() is not None:
            break
        try:
            api("/system_stats")
            return
        except (OSError, RuntimeError):
            pass
    sys.exit("ComfyUI did not start. End of %s:\n%s" % (log, open(log).read()[-3000:]))


def make(graph):
    """Queue one graph and return the PNG bytes of its image."""
    pid = json.loads(api("/prompt", {"prompt": graph}))["prompt_id"]
    for _ in range(1800):
        entry = json.loads(api("/history/" + pid)).get(pid)
        if entry:
            if entry.get("status", {}).get("status_str") == "error":
                errs = [m[1].get("exception_message", "") for m in entry["status"].get("messages", [])
                        if m[0] == "execution_error"]
                raise RuntimeError("; ".join(errs)[:600] or "generation failed")
            for out in entry.get("outputs", {}).values():
                for im in out.get("images", []):
                    return api("/view?" + urllib.parse.urlencode(im))
            if entry.get("status", {}).get("completed"):
                raise RuntimeError("no image in the result")
        time.sleep(1)
    raise RuntimeError("timed out after 30 minutes")


def save_jpg(png, path):
    """The cut tools expect .jpg, like the Civitai downloads."""
    import io
    from PIL import Image
    tmp = path + ".tmp"
    Image.open(io.BytesIO(png)).convert("RGB").save(tmp, "JPEG", quality=95)
    os.replace(tmp, path)


def run(jobs, takes, sampler):
    todo, missing = [], set()
    for job in jobs:
        lost = [f for f in (job["init"], job["mask"]) if f and not os.path.exists(os.path.join(ROOT, f))]
        if lost:
            missing.update(lost)
            continue
        for t in range(job["quantity"] * takes):
            path = os.path.join(OUT, job["batch"], "%s_%d.jpg" % (job["id"], t))
            if not os.path.exists(path):
                todo.append((job, t, path))
    for m in sorted(missing):
        print("missing source picture, job skipped:", m)
    if not todo:
        print("nothing to make")
        return 0
    setup(sorted({job["version"] for job, _, _ in todo}))
    start_server()
    in_dir = os.path.join(COMFY, "input")
    os.makedirs(in_dir, exist_ok=True)
    failed, in_a_row, start = 0, 0, time.time()
    for n, (job, t, path) in enumerate(todo, 1):
        init_name = mask_name = None
        if job["init"]:
            init_name = "%s_%s%s" % (job["batch"], job["id"], os.path.splitext(job["init"])[1])
            shutil.copy(os.path.join(ROOT, job["init"]), os.path.join(in_dir, init_name))
            if job["mask"]:
                mask_name = os.path.basename(job["mask"])
                shutil.copy(os.path.join(ROOT, job["mask"]), os.path.join(in_dir, mask_name))
        os.makedirs(os.path.dirname(path), exist_ok=True)
        try:
            save_jpg(make(workflow(job, job["seed"] + t, sampler, init_name, mask_name)), path)
        except RuntimeError as e:
            failed, in_a_row = failed + 1, in_a_row + 1
            print("%d/%d %s take %d FAILED: %s" % (n, len(todo), job["id"], t, e), flush=True)
            if in_a_row == 3:
                print("3 failures in a row: stopping so the machine time is not wasted")
                break
            continue
        in_a_row = 0
        with open(os.path.join(os.path.dirname(path), "results.jsonl"), "a") as f:
            f.write(json.dumps({"file": os.path.basename(path), "id": job["id"], "seed": job["seed"] + t,
                                "sampler": sampler or MODELS[job["version"]][0], "prompt": job["prompt"]}) + "\n")
        each = (time.time() - start) / n
        print("%d/%d %s take %d | %.0fs each, about %.0f min left"
              % (n, len(todo), job["id"], t, each, each * (len(todo) - n) / 60), flush=True)
    return failed


def zip_results():
    if not os.path.isdir(OUT):
        return
    target = os.path.join(ROOT, "gpu_results.zip" if PORT == "8188" else "gpu_results_%s.zip" % PORT)
    with zipfile.ZipFile(target, "w") as z:
        for d, _, files in os.walk(OUT):
            for f in sorted(files):
                p = os.path.join(d, f)
                z.write(p, os.path.relpath(p, ROOT))
    print("\nDownload this before you stop the machine:", target)


def pack(batches, target):
    jobs, skipped = load_jobs(batches)
    files = ["tools/gpu_gen.py", "tools/civitai_gen.py", "art/style_lock.json", "art/CHARACTER_SHEETS.md"]
    if os.path.exists(civitai_gen.MANIFEST):
        files.append("art/manifest.json")
    files += ["art/batches/%s.json" % b for b in batches]
    missing = []
    for i in sorted({j[k] for j in jobs for k in ("init", "mask") if j[k]}):
        (files if os.path.exists(os.path.join(ROOT, i)) else missing).append(i)
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        for f in files:
            z.write(os.path.join(ROOT, f), f)
    print("packed %d files into %s: %d jobs, %d skipped" % (len(files), target, len(jobs), len(skipped)))
    for m in missing:
        print("MISSING source picture (pack on the PC that has art/raw):", m)
    return len(missing)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("mode", choices=["pack", "dry", "run"])
    ap.add_argument("batches", nargs="+", help="names from art/batches, without .json")
    ap.add_argument("-o", "--output", default="pah_bundle.zip")
    ap.add_argument("--takes", type=int, default=1, help="pictures per job, seeds counting up from the job's seed")
    ap.add_argument("--ids", help="only these job ids, comma separated")
    ap.add_argument("--sampler", help="ComfyUI sampler name instead of the model's default")
    a = ap.parse_args()
    batches = [os.path.basename(b).replace(".json", "") for b in a.batches]
    if a.mode == "pack":
        sys.exit(1 if pack(batches, a.output) else 0)
    jobs, skipped = load_jobs(batches, set(a.ids.split(",")) if a.ids else None)
    for batch, jid, why in skipped:
        print("skipped %s/%s: %s" % (batch, jid, why))
    if a.mode == "dry":
        for j in jobs:
            n = j["quantity"] * a.takes
            print("%s/%s %dx%d x%d%s" % (j["batch"], j["id"], j["width"], j["height"], n,
                                          " paint-over %.2f" % j["strength"] if j["init"] else ""))
        print("TOTAL %d images" % sum(j["quantity"] * a.takes for j in jobs))
        return
    try:
        failed = run(jobs, a.takes, a.sampler)
    finally:
        zip_results()
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
