#!/usr/bin/env python3
"""총알 자국 그림 godot/art/fx/holes.webp (1.106.0). 네 가지를 2 x 2로 한 장에.

자국은 벽의 색을 모른 채 그 위에 검게만 얹힌다(빛을 받지 않으므로 밝은 색을 넣으면 밤에 스스로 빛난다). 그래서 검정의
진하기만 다르다: 뚫린 구멍, 깨져 떨어져 나간 자리(가장자리가 들쭉날쭉), 거기서 뻗은 금, 둘레의 그을음.

    python3 tools/make_holes.py            # numpy, scipy, Pillow
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

N = 128          # 한 칸
S = 4            # 이만큼 크게 그려서 줄임
OUT = Path(__file__).resolve().parent.parent / "godot/art/fx/holes.webp"


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ring(rng, a, waves):
    """각도에 따라 들쭉날쭉한 값 (-1..1쯤)"""
    v = np.zeros_like(a)
    for k, amp in waves:
        v += amp * np.sin(k * a + rng.uniform(0, 2 * np.pi))
    return v


def hole(seed):
    rng = np.random.default_rng(seed)
    n = N * S
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1
    r = np.hypot(x, y)
    a = np.arctan2(y, x)
    grain = ndimage.gaussian_filter(rng.standard_normal((n, n)), 5 * S / 4)
    grain /= grain.std()
    # 그을음: 가운데서 바깥으로 옅어짐
    out = 0.42 * (1 - step(0.18, 0.86, r + 0.05 * grain)) * (0.85 + 0.15 * grain).clip(0, 1.3)
    # 깨진 자리: 모난 테두리, 안쪽에 단이 하나
    corners = (np.arange(11) + rng.uniform(0.15, 0.85, 11)) / 11 * 2 * np.pi
    reach = rng.uniform(0.34, 0.6, 11)
    edge = np.interp(a % (2 * np.pi), np.r_[corners - 2 * np.pi, corners, corners + 2 * np.pi], np.tile(reach, 3)) + 0.012 * grain
    chip = 1 - step(-0.018, 0.018, r - edge)
    inner = 1 - step(-0.02, 0.02, r - edge * rng.uniform(0.58, 0.68) - 0.02 * ring(rng, a, [(5, 0.6), (9, 0.5)]))
    # (빛이 위에서 오는 듯이: 깨진 자리의 위쪽 턱이 더 어두움)
    lip = np.clip(-(y / np.maximum(r, 1e-3)), -1, 1) * step(0.55, 1.0, r / np.maximum(edge, 1e-3))
    out = np.maximum(out, chip * (0.5 + 0.16 * inner + 0.2 * lip + 0.06 * grain))
    # 금
    for _ in range(rng.integers(4, 7)):
        t0 = rng.uniform(0, 2 * np.pi)
        end = rng.uniform(0.62, 0.95)
        bend = ring(rng, r * 9, [(1, 0.05), (2.3, 0.035)])
        off = np.abs(np.angle(np.exp(1j * (a - t0 - bend)))) * r
        w = 0.013 * (1 - r / end).clip(0, 1) + 0.002
        out = np.maximum(out, 0.72 * (1 - step(w * 0.5, w * 1.6, off)) * (r < end) * step(0.1, 0.2, r))
    # 뚫린 구멍
    hr = 0.15 * (1 + 0.12 * ring(rng, a, [(3, 0.7), (5, 0.6), (8, 0.4)]))
    out = np.maximum(out, 0.97 * (1 - step(-0.02, 0.03, r - hr)))
    out *= 1 - step(0.86, 0.98, r)
    return out.reshape(N, S, N, S).mean((1, 3)).clip(0, 1)


def main():
    a = np.block([[hole(11), hole(23)], [hole(37), hole(58)]])
    rgb = np.zeros((*a.shape, 4), np.uint8)
    rgb[..., :3] = (9, 9, 11)
    rgb[..., 3] = np.round(a * 255)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgb, "RGBA").save(OUT, lossless=True, exact=True, method=6)
    print(OUT, OUT.stat().st_size, "바이트", "평균 진하기 %.3f" % a.mean())


if __name__ == "__main__":
    sys.exit(main())
