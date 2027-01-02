#!/usr/bin/env python3
"""The yard's yellow lines and the number on its ground, worn ((다음 버전), C-ㅁ-15, the owner's "노란 선과 바닥의 07도 낡게 해. 하지만 스테이지1이니까 바닥
숫자는01로 바꾸고"): two pictures for YardUltra.LINE_SHADER.

    python3 tools/stage1_ultra/worn_lines.py godot/art/stage1 [preview.jpg]

line_worn.webp   no colours, three measures of 2.7 m of ground, going on over its edges: how long the paint holds there (it goes from the tops of the
                 stones, along the cracks and in flakes; every value as common as every other, so a threshold is a share of the paint), how light its
                 face is (stones, pores), how dirty (rubber, oil, tread)
stencil_01.webp  the number over the 10 x 5 m it lies in: how far inside its outline a point is (a half on the outline, 0 and 1 at 0.1 m from it)

Its lines and its number are the owner's file's, the same size at the same places; only the 07 has become a 01. numpy, scipy, Pillow, OpenCV.
"""
import os, sys
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage
from scipy.spatial import cKDTree

from worn import EXACT, HEAVY, LOSSY, even, save, sm, tiled

N = 1024
TILE = 2.7   # (m across; the shader's too)


def stones(r, n, wobble=None):
    """a floor of n random cells that goes on over its edges: how far from the nearest cell's middle, and how far on the next one's is (0: on the
    border between two), both in dots, and which cell"""
    p = r.random((n, 2)) * N; q = np.concatenate([p + [i * N, j * N] for i in (-1, 0, 1) for j in (-1, 0, 1)]); y, x = np.mgrid[0:N, 0:N].astype(np.float32); at = np.stack([y, x], -1)
    if wobble is not None: at = at + wobble
    d, i = cKDTree(q).query(at.reshape(-1, 2), k=2, workers=-1); return d[:, 0].reshape(N, N), (d[:, 1] - d[:, 0]).reshape(N, N), (i[:, 0] % n).reshape(N, N)


def line_worn(out):
    r = np.random.default_rng(1501); big = even(tiled(N, N / 4.0, 6, r, 0.60)); flake = even(tiled(N, N / 22.0, 5, r, 0.66)); wob = lambda s, o, a: np.stack([tiled(N, s, o, r), tiled(N, s, o, r)], -1) * a
    # the cracks: plates of old paint about 30 cm across, and in places small ones of 7 cm (the ground worked under the wheels)
    _, b, _ = stones(r, 90, wob(N / 9.0, 4, 46.0)); wide = 0.7 + 1.9 * even(tiled(N, N / 7.0, 3, r)); crack = 1.0 - sm(0.5, 1.0, b / (wide * 1.6)); _, b2, _ = stones(r, 1500, wob(N / 40.0, 3, 14.0)); where = sm(0.50, 0.80, even(tiled(N, N / 3.0, 3, r))); small = (1.0 - sm(0.3, 1.0, b2 / 1.9)) * where
    near = np.exp(-b / 9.0) + 0.7 * where * np.exp(-b2 / 4.0)   # (along a crack its lips go first)
    # the stones of the asphalt under it: 6 to 11 mm, the tops of the high ones rubbed bare
    d, _, i = stones(r, 60000); high = r.random(60000).astype(np.float32)[i]; top = high * np.clip(1.0 - d / 2.4, 0.0, 1.0)
    # swept thin by wheels: long strokes, along x and along y
    y = np.tile(even(np.tile(tiled(N, N / 34.0, 3, r, 0.8)[:1], (N, 1)))[:1], (N, 1)); sweep = even(0.6 * y + 0.4 * even(tiled(N, N / 3.5, 3, r)))
    hold = even(0.95 * big + 0.42 * flake - 0.42 * near - 0.34 * top - 0.22 * sweep + 0.05 * tiled(N, 3.0, 1, r)); hold = hold * (1.0 - 0.96 * np.maximum(crack, small))
    face = np.clip(0.52 + 0.34 * (even(tiled(N, N / 60.0, 4, r, 0.75)) - 0.5) + 0.30 * (high - 0.5) * np.clip(1.0 - d / 3.2, 0, 1) - 0.16 * np.exp(-d * 0.0) * (high < 0.10) - 0.5 * np.maximum(crack, small), 0.0, 1.0)
    dirt = even(0.55 * even(tiled(N, N / 3.0, 5, r, 0.62)) + 0.30 * sweep + 0.35 * even(tiled(N, N / 90.0, 3, r, 0.8)) + 0.5 * np.exp(-b / 12.0)) ** 1.25
    save(out, "line_worn.webp", np.dstack([hold, face, dirt]), LOSSY); return hold, face, dirt


def stencil_01(out):
    """the file's 07 stood 2.54 m high in the middle of its 10 x 5 m (its picture: rows 66 to 196 of 256, columns 143 to 366 of 512)"""
    k = 4; w, h = 1024, 512; M = Image.new("L", (w * k, h * k), 0); d = ImageDraw.Draw(M); f = ImageFont.truetype(HEAVY, 1000); x0, y0, x1, y1 = d.textbbox((0, 0), "01", font=f); f = ImageFont.truetype(HEAVY, round(1000 * 260 * k / (y1 - y0))); x0, y0, x1, y1 = d.textbbox((0, 0), "01", font=f)
    d.text((w * k / 2 - (x0 + x1) / 2, (132 + 392) / 2 * k - (y0 + y1) / 2), "01", font=f, fill=255); on = np.asarray(M) > 127; far = ndimage.distance_transform_edt(on) - ndimage.distance_transform_edt(~on)
    a = np.clip(0.5 + far / k * (10.0 / w) / 0.2, 0, 1); a = a.reshape(h, k, w, k).mean((1, 3)); save(out, "stencil_01.webp", np.dstack([a] * 3), EXACT); return a


def main():
    out = sys.argv[1]; h, f, d = line_worn(out); s = stencil_01(out)
    if len(sys.argv) > 2:
        on = sm(0.42, 0.47, h); c = np.dstack([(0.60 * f + 0.25) * v for v in (1.0, 0.85, 0.52)]) * (1 - 0.45 * d[..., None]); g = np.dstack([0.16 + 0.16 * f] * 3); p = g + (c - g) * on[..., None]; p = np.concatenate([np.concatenate([p, np.dstack([h] * 3)], 1), np.concatenate([np.dstack([f] * 3), np.dstack([d] * 3)], 1)], 0); Image.fromarray((np.clip(p, 0, 1) * 255).astype(np.uint8)).resize((1400, 1400), Image.LANCZOS).save(sys.argv[2], quality=90)
        print("the number: %.2f x %.2f m" % (np.ptp(np.where((s > 0.5).any(0))[0]) * 10 / 1024, np.ptp(np.where((s > 0.5).any(1))[0]) * 5 / 512))


if __name__ == "__main__":
    main()
