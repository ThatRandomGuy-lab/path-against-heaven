"""Brings the kit closer to the owner's mature sheet (ref/mature_2.png), measured on it: a lower hairline and a jaw with a corner.
(The third difference, a head about 5% narrower, is done where portraits are drawn: PersonLook.SLIM.)   Used by install.py; hair() also on the older hairstyles."""
import numpy as np
from PIL import Image
AXIS = {"male": 324, "female": 320}; LOW = 24   # how far the hairline comes down, in rows of the 912 frame
def rows(im, dy=None, fx=None, y0=0, x0=0, ax=0, k=1):
    """moves whole rows: dy(y) = where row y comes from, fx(y) = stretch from the middle line (frame units)"""
    a = np.asarray(im.convert("RGBa")).astype(np.float32); h, w = a.shape[:2]; y = np.arange(h) / k + y0
    if dy is not None: s = np.clip((dy(y) - y0) * k, 0, h - 1); i = np.floor(s).astype(int); f = (s - i)[:, None, None]; a = a[i] * (1 - f) + a[np.minimum(i + 1, h - 1)] * f
    if fx is not None:
        c = (ax - x0) * k; x = c + (np.arange(w)[None] - c) / fx(y)[:, None]; i = np.floor(x).astype(int); f = (x - i)[..., None]; r = np.arange(h)[:, None]; on = lambda j: np.where(((j >= 0) & (j < w))[..., None], a[r, np.clip(j, 0, w - 1)], 0); a = on(i) * (1 - f) + on(i + 1) * f
    return Image.fromarray(a.clip(0, 255).astype("uint8"), "RGBa").convert("RGBA")
def hair(im):   # crowns and buns above row 130 stay, the hairline comes down, below the eyes nothing moves
    y = np.linspace(0, 912, 3649); t = np.where(y < 238, np.clip((y - 130) / 108, 0, 1), np.clip((430 - y) / 192, 0, 1)); to = y + LOW * t * t * (3 - 2 * t)
    return rows(im, dy=lambda q: np.interp(q, to, y), k=im.height / 912)
def jaw(im, rect, g, much):
    b = lambda y: np.where(y < 552, np.clip((y - 455) / 97, 0, 1), np.clip((600 - y) / 48, 0, 1)); s = lambda t: t * t * (3 - 2 * t)
    return rows(im, fx=lambda y: 1 + much * s(b(y)), y0=rect[1], x0=rect[0], ax=AXIS[g], k=im.height / rect[3])
def corner(f, rect):
    """widens a pointed jaw until it is .8 of the cheeks; square ones stay"""
    im = Image.open(f).convert("RGBA"); a = np.asarray(im)[..., 3] > 128; k = im.height / rect[3]; wide = lambda y: np.ptp(np.flatnonzero(a[round((y - rect[1]) * k)])); q = .8 * wide(470) / wide(548) - 1
    if q > .01: jaw(im, rect, "male", min(q, .1)).save(f)
