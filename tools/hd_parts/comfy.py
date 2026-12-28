"""Paints parts for the kit on the ComfyUI of this PC, in two passes: 832x1216 (or the size given) over a drawn guide,
then the same picture again at 1.5 times the size, where the lines and the shading get their final detail.
A portrait comes out at 1248x1824: exactly twice the 624x912 frame of the people kit."""
import io, json, os, sys, time, urllib.parse, urllib.request, uuid
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RAW = os.path.join(ROOT, "art", "raw", "hd1")
URL = os.environ.get("COMFY_URL", "http://127.0.0.1:8188")
CKPT = "Illustrious\\Illustrious_WAI_v17.safetensors"
STYLE = json.load(open(os.path.join(ROOT, "art", "style_lock.json"), encoding="utf8"))["recipes"]["manhua"]
HTTP = urllib.request.build_opener(urllib.request.ProxyHandler({}))

def _get(path, body=None, head=None):
    r = urllib.request.Request(URL + path, data=body, headers=head or {"Content-Type": "application/json"})
    with HTTP.open(r, timeout=120) as f:
        return f.read()

def upload(path):
    b, name = uuid.uuid4().hex, "pah_hd_" + os.path.basename(path)
    body = (f'--{b}\r\nContent-Disposition: form-data; name="overwrite"\r\n\r\ntrue\r\n--{b}\r\nContent-Disposition: form-data; '
            f'name="image"; filename="{name}"\r\nContent-Type: image/png\r\n\r\n').encode() + open(path, "rb").read() + f"\r\n--{b}--\r\n".encode()
    return json.loads(_get("/upload/image", body, {"Content-Type": "multipart/form-data; boundary=" + b}))["name"]

def graph(j):
    """j: name, prompt, neg, seed, size (w, h), [init (file), d1], [d2], [final (w, h)], [prefix, neg_all]"""
    w, h = j.get("size", (832, 1216)); fw, fh = j.get("final", (w * 3 // 2, h * 3 // 2)); g = {}
    def n(k, c, **i): g[k] = {"class_type": c, "inputs": i, "_meta": {"title": k}}
    n("ckpt", "CheckpointLoaderSimple", ckpt_name=CKPT)
    n("pos", "CLIPTextEncode", text=j.get("prefix", STYLE["prefix"]) + j["prompt"], clip=["ckpt", 1])
    n("neg", "CLIPTextEncode", text=j.get("neg_all", STYLE["neg"]) + ", " + j.get("neg", ""), clip=["ckpt", 1])
    if j.get("init"):
        n("load", "LoadImage", image=upload(j["init"])); n("fit", "ImageScale", image=["load", 0], upscale_method="lanczos", width=w, height=h, crop="disabled")
        n("lat", "VAEEncode", pixels=["fit", 0], vae=["ckpt", 2])
    else:
        n("lat", "EmptyLatentImage", width=w, height=h, batch_size=1)
    k = dict(model=["ckpt", 0], positive=["pos", 0], negative=["neg", 0], steps=28, cfg=j.get("cfg", 6), sampler_name="euler_ancestral", scheduler="normal")
    n("paint", "KSampler", latent_image=["lat", 0], seed=j["seed"], denoise=j.get("d1", .6) if j.get("init") else 1.0, **{**k, "steps": 22 if j.get("init") else 28})
    n("small", "VAEDecode", samples=["paint", 0], vae=["ckpt", 2])
    if j.get("d2") == 0:   # one pass is enough for what is small on the screen
        n("save", "SaveImage", images=["small", 0], filename_prefix="pah_hd/" + j["name"]); return g
    n("big", "ImageScale", image=["small", 0], upscale_method="lanczos", width=fw, height=fh, crop="center")
    n("lat2", "VAEEncodeTiled", pixels=["big", 0], vae=["ckpt", 2], tile_size=768, overlap=64, temporal_size=64, temporal_overlap=8)
    n("refine", "KSampler", latent_image=["lat2", 0], seed=j["seed"] + 1, denoise=j.get("d2", .34), **{**k, "steps": 12})
    n("out", "VAEDecodeTiled", samples=["refine", 0], vae=["ckpt", 2], tile_size=768, overlap=64, temporal_size=64, temporal_overlap=8)
    n("save", "SaveImage", images=["out", 0], filename_prefix="pah_hd/" + j["name"])
    return g

def make(j):
    out = os.path.join(RAW, j["name"] + ".png")
    if os.path.exists(out): return 0.0
    t = time.time(); pid = json.loads(_get("/prompt", json.dumps({"prompt": graph(j), **({"front": True} if j.get("front") else {})}).encode()))["prompt_id"]
    while time.time() - t < 1500:
        e = json.loads(_get("/history/" + pid)).get(pid)
        if e:
            if e["status"]["status_str"] == "error":
                raise RuntimeError([m[1].get("exception_message") for m in e["status"]["messages"] if m[0] == "execution_error"])
            for o in e["outputs"].values():
                for im in o.get("images", []):
                    open(out, "wb").write(_get("/view?" + urllib.parse.urlencode(im))); return time.time() - t
        time.sleep(1)
    raise RuntimeError("timed out")

def run(jobs):
    os.makedirs(RAW, exist_ok=True)
    for j in jobs:
        try: print(j["name"], "%.0fs" % make(j), flush=True)
        except Exception as e: print(j["name"], "FAILED", e, flush=True)


def done():
    """End this program at once: closing normally (even os._exit) can hang in the maths library of ComfyUI's Python."""
    import ctypes, sys
    sys.stdout.flush(); sys.stderr.flush()
    k = ctypes.windll.kernel32; k.TerminateProcess.argtypes = [ctypes.c_void_p, ctypes.c_uint]; k.TerminateProcess(ctypes.c_void_p(-1), 0)
