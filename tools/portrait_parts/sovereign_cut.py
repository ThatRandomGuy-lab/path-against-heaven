#!/usr/bin/env python3
"""DESIGN/33: the Sovereign's jade mask and crown, cut from art/people_raw/sovereign.jpg into parts of the people kit.
  python3 tools/portrait_parts/sovereign_cut.py [--sheet out.jpg]
Writes project/art/people/female/mark_jade_mask.png and jewel_jade_crown.png (624x912)."""
import os, sys
import cv2
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "project", "art", "people", "female")
im = cv2.imread(os.path.join(ROOT, "art", "people_raw", "sovereign.jpg"))
Z = 2
big = cv2.resize(im[0:700, 180:700], None, fx=Z, fy=Z, interpolation=cv2.INTER_CUBIC)
H, W = big.shape[:2]
hsv = cv2.cvtColor(big, cv2.COLOR_BGR2HSV)
b, g, r = [big[..., i].astype(int) for i in range(3)]


def poly(pts, grow=0):
    m = np.zeros((H, W), np.uint8)
    cv2.fillPoly(m, [np.array(pts, np.int32)], 255)
    if grow:
        m = cv2.dilate(m, np.ones((grow, grow), np.uint8))
    return m


def grab(sure, maybe, never, rounds=5):
    m = np.full((H, W), cv2.GC_BGD, np.uint8)
    m[maybe > 0] = cv2.GC_PR_FGD
    m[sure > 0] = cv2.GC_FGD
    m[never > 0] = cv2.GC_BGD
    a, c = np.zeros((1, 65)), np.zeros((1, 65))
    cv2.grabCut(big, m, None, a, c, rounds, cv2.GC_INIT_WITH_MASK)
    return ((m == cv2.GC_FGD) | (m == cv2.GC_PR_FGD)).astype(np.uint8) * 255


# ---- crown
outline = [(495, 60), (522, 165), (512, 205), (560, 435), (540, 500), (560, 610), (600, 605), (625, 575), (570, 520), (622, 380), (632, 480), (700, 440), (740, 250), (775, 215), (770, 285), (735, 420),
           (740, 540), (755, 590), (740, 520), (885, 345), (925, 280), (900, 370), (835, 520), (800, 600), (830, 640), (870, 480), (890, 520), (985, 405), (905, 570), (835, 660), (835, 755), (820, 785), (760, 748),
           (560, 712), (505, 770), (510, 830), (487, 862), (465, 830), (470, 770), (425, 715), (230, 750), (162, 780), (145, 720), (160, 670), (22, 375), (60, 420), (130, 560), (120, 470), (165, 520), (180, 600), (150, 420), (92, 240), (150, 320),
           (260, 520), (270, 600), (285, 540), (250, 270), (245, 205), (290, 270), (330, 430), (375, 520), (365, 470), (378, 378), (410, 440), (440, 530), (380, 530), (390, 600), (430, 600), (445, 500), (420, 435), (478, 200), (467, 165)]
never = ((hsv[..., 1] < 105) & (hsv[..., 2] > 165)).astype(np.uint8) * 255   # moon and hair
gem = ((hsv[..., 0] > 70) & (hsv[..., 0] < 96) & (hsv[..., 1] > 90)).astype(np.uint8) * 255
reg = poly(outline, 13)
gold = ((hsv[..., 0] > 10) & (hsv[..., 0] < 34) & (hsv[..., 1] > 135)).astype(np.uint8) * 255
sure = cv2.erode(cv2.bitwise_and(cv2.bitwise_or(gold, gem), poly(outline)), np.ones((5, 5), np.uint8))
crown = grab(sure, cv2.bitwise_and(reg, cv2.bitwise_not(never)), cv2.bitwise_or(cv2.bitwise_not(reg), cv2.erode(never, np.ones((7, 7), np.uint8))))
tip = poly([(495, 62), (524, 165), (510, 196), (482, 196), (467, 165)])
crown = cv2.bitwise_or(crown, tip)
band = poly([(165, 672), (430, 625), (560, 625), (828, 672), (832, 735), (812, 776), (760, 742), (560, 706), (487, 855), (425, 708), (230, 742), (168, 772)])
crown = cv2.bitwise_or(crown, band)
# ---- mask: jade white against skin
mreg = poly([(214, 735), (430, 712), (470, 770), (487, 862), (505, 770), (560, 712), (758, 745), (755, 850), (728, 880), (706, 885), (700, 945), (708, 1035), (650, 1040), (640, 1085), (605, 1080), (600, 1035), (560, 1040), (485, 1088),
             (420, 1040), (365, 1030), (352, 1082), (322, 1075), (308, 1035), (270, 1030), (275, 960), (272, 880), (238, 850)])
jade = ((b - r > -14) & (hsv[..., 2] > 95)).astype(np.uint8) * 255
eyes = cv2.bitwise_or(poly([(278, 872), (380, 868), (445, 985), (440, 1000), (330, 980), (278, 975), (240, 915)]), poly([(702, 875), (600, 868), (527, 985), (530, 1000), (650, 980), (700, 965), (740, 915)]))
mask = cv2.bitwise_and(cv2.bitwise_and(jade, mreg), cv2.bitwise_not(eyes))
mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
n, lab, st, _ = cv2.connectedComponentsWithStats(mask)
mask = np.isin(lab, [i for i in range(1, n) if st[i, 4] > 4000]).astype(np.uint8) * 255
mask = cv2.bitwise_and(cv2.dilate(mask, np.ones((7, 7), np.uint8)), cv2.bitwise_and(cv2.dilate(mreg, np.ones((5, 5), np.uint8)), cv2.bitwise_not(cv2.erode(eyes, np.ones((9, 9), np.uint8)))))   # with its dark line


def place(alpha, k, cx, cy, x, y):
    """scale k (kit pixels per big pixel); big point (cx, cy) comes to kit point (x, y)"""
    a = cv2.GaussianBlur(alpha, (0, 0), 1.6)
    src = np.dstack([big, a])
    pre = src.astype(np.float32); pre[..., :3] *= pre[..., 3:4] / 255.0
    M = np.float32([[k, 0, x - cx * k], [0, k, y - cy * k]])
    out = cv2.warpAffine(cv2.GaussianBlur(pre, (0, 0), 0.6 / k * 0.5), M, (624, 912), flags=cv2.INTER_AREA)
    al = out[..., 3:4]
    out[..., :3] = np.where(al > 0, out[..., :3] / np.maximum(al / 255.0, 1e-3), 0)
    return np.clip(out, 0, 255).astype(np.uint8)


K = 153.0 / 268.0   # the distance of the eyes
m = place(mask, K, 484, 935, 320.5, 408)
c = place(crown, K * 0.8, 490, 760, 320.5, 292)
cv2.imwrite(os.path.join(OUT, "mark_jade_mask.png"), m)
cv2.imwrite(os.path.join(OUT, "jewel_jade_crown.png"), c)
if len(sys.argv) > 2:
    bg = np.full((912, 624, 3), 90, np.float32)
    for p in (m, c):
        a = p[..., 3:4] / 255.0
        bg = bg * (1 - a) + p[..., :3] * a
    cv2.imwrite(sys.argv[2], bg[0:620].astype(np.uint8))
