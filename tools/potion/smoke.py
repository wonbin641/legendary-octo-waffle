#!/usr/bin/env python3
"""The blue smoke of 작아지는 약 (scripts/potion_fx.gd): two puffs, each 32 frames, worked out as a real fluid in the plane (a warm
blob of dye let go at the foot, rising into its mushroom and curling up on itself), drawn as thin sheets are seen: bright
where they are edge on. No picture is used.

    python3 tools/potion/smoke.py          writes godot/art/potion/potion_smoke.webp (8 x 8 frames, 128 px each)
    python3 tools/potion/smoke.py --look   ...and a sheet to look at beside it (in /tmp)
"""
import argparse, os, sys
import numpy as np
from multiprocessing import Pool
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image

N = 256                      # cells a side
OUT = 128; FRAMES = 32; COLS = 8
HERE = os.path.dirname(os.path.abspath(__file__))
DEST = os.path.join(HERE, '..', '..', 'godot', 'art', 'potion', 'potion_smoke.webp')

ky = np.fft.fftfreq(N)[:, None] * 2j * np.pi; kx = np.fft.rfftfreq(N)[None, :] * 2j * np.pi
k2 = (kx * kx + ky * ky).real; k2[0, 0] = 1.0
Y, X = np.mgrid[0:N, 0:N].astype(np.float64)


def take(f, x, y, order=1):
    return map_coordinates(f, [y, x], order=order, mode='nearest', prefilter=order > 1)


def carry(f, u, v, dt, order=1):
    """f carried along by (u, v), its sharpness put back (MacCormack), kept between what it was made of"""
    bx = X - dt * u; by = Y - dt * v; g = take(f, bx, by, order)
    back = take(g, X + dt * u, Y + dt * v, order); out = g + 0.5 * (f - back)
    x0 = np.clip(np.floor(bx), 0, N - 2).astype(int); y0 = np.clip(np.floor(by), 0, N - 2).astype(int)
    c = np.stack([f[y0, x0], f[y0, x0 + 1], f[y0 + 1, x0], f[y0 + 1, x0 + 1]])
    return np.clip(out, c.min(0), c.max(0))


def project(u, v):
    U = np.fft.rfft2(u); V = np.fft.rfft2(v); d = (kx * U + ky * V) / k2; d[0, 0] = 0
    return np.fft.irfft2(U - kx * d, s=(N, N)), np.fft.irfft2(V - ky * d, s=(N, N))


def puff(seed, lean, twin):
    """the frames of one puff: v upward is -y"""
    R = np.random.default_rng(seed); u = np.zeros((N, N)); v = np.zeros((N, N)); d = np.zeros((N, N)); heat = np.zeros((N, N))
    wob = gaussian_filter(R.standard_normal((N, N)), 9); wob /= np.abs(wob).max()
    frames = []; dt = 1.0; steps = 9; cx = N * (0.5 - lean * 0.12)
    for f in range(FRAMES):
        for s in range(steps):
            n = f * steps + s
            if n < 150:   # the dye let in: a round mouth at the foot, a second a moment later beside it
                for i, (ox, t0, r) in enumerate([(0.0, 0, 1.0), (twin * N * 0.17, 40, 0.72)]):
                    if n < t0: continue
                    k = np.exp(-(((X - cx - ox) / (N * 0.088 * r)) ** 2 + ((Y - N * 0.84) / (N * 0.058 * r)) ** 2) ** 2) * np.exp(-(n - t0) / 60.0)
                    d = np.maximum(d, k * (0.85 + 0.45 * wob)); heat = np.maximum(heat, k * (1.0 + 0.5 * wob))
            v -= heat * 0.080 * dt; u += heat * lean * 0.014 * dt
            w = np.gradient(v, axis=1) - np.gradient(u, axis=0); m = np.abs(w); gy, gx = np.gradient(gaussian_filter(m, 1.0)); L = np.hypot(gx, gy) + 1e-4
            u += 0.045 * (gy / L) * w; v -= 0.045 * (gx / L) * w                        # (its small curls kept alive)
            u = gaussian_filter(u, 0.45); v = gaussian_filter(v, 0.45); u, v = project(u, v); u, v = carry(u, u, v, dt), carry(v, u, v, dt)
            d = carry(d, u, v, dt, 1) * 0.9985; heat = carry(heat, u, v, dt) * 0.989
            edge = np.minimum(np.minimum(X, N - 1 - X), np.minimum(Y, N - 1 - Y)) / 10.0; keep = np.clip(edge, 0, 1); u *= keep; v *= keep
        q = gaussian_filter(d, 1.1); gy, gx = np.gradient(q); g = np.hypot(gx, gy)
        lit = np.clip(q, 0, 1) * 0.42 + np.clip(g * 7.0, 0, 1.1) * (0.30 + 0.70 * np.clip(q * 1.6, 0, 1)); lit = gaussian_filter(lit, 0.9)   # a sheet edge on is bright, face on is a veil
        soft = gaussian_filter(d, 7.0)
        frames.append((lit + soft * 0.30, d.sum()))
    return frames


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--look', action='store_true'); a = ap.parse_args()
    atlas = np.zeros((OUT * COLS, OUT * COLS))
    with Pool(2) as pool: both = pool.starmap(puff, [(11, 0.55, 1.0), (29, -0.8, -0.9)])
    for i, frames in enumerate(both):
        for f, (img, _) in enumerate(frames):
            m = img.reshape(OUT, N // OUT, OUT, N // OUT).mean((1, 3)); q = np.linspace(-1, 1, OUT); e = np.clip((1.0 - np.maximum(np.abs(q)[:, None], np.abs(q)[None, :])) * 9.0, 0, 1)
            c = i * FRAMES + f; y, x = divmod(c, COLS); atlas[y * OUT:(y + 1) * OUT, x * OUT:(x + 1) * OUT] = m * e
    atlas = np.clip(atlas / np.quantile(atlas[atlas > 0.05], 0.992), 0, 1); im = Image.fromarray((atlas * 255 + 0.5).astype(np.uint8), 'L')
    os.makedirs(os.path.dirname(DEST), exist_ok=True); im.convert('RGB').save(DEST, quality=90, method=6); print(DEST, os.path.getsize(DEST))
    if a.look: im.save('/tmp/claude-0/s/453444927785/scratchpad/pill/f/smoke.png')


if __name__ == '__main__': main()
