"""The heavenly sky without its foreign castle: the cloud bank on the right, mirrored, laid over it at the same height.  -> cut/scene/sky_heaven_gate.jpg"""
import numpy as np
from PIL import Image, ImageFilter
import comfy
a = np.asarray(Image.open(comfy.RAW + "/sky_heaven_gate-0.png").convert("RGB")).astype(np.float32); H, W = a.shape[:2]; x0, x1, y0, y1 = 590, 1262, 440, 770
src = a[:, 1244:1244 + (x1 - x0)][:, ::-1]; m = np.zeros((H, W), np.uint8); m[y0:y1, x0 + 40:x1 - 24] = 255; m = np.asarray(Image.fromarray(m).filter(ImageFilter.GaussianBlur(16))).astype(np.float32)[..., None] / 255
m = m * np.clip((np.arange(W) - x0) / 230, 0, 1)[None, :, None]   # a long, soft left side
b = a.copy(); b[:, x0:x1] = a[:, x0:x1] * (1 - m[:, x0:x1]) + src * m[:, x0:x1]; Image.fromarray(b.clip(0, 255).astype("uint8")).save(comfy.RAW + "/cut/scene/sky_heaven_gate.jpg", quality=93)
