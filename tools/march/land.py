"""최종장3 「두돈반 북진」의 땅을 짓습니다: 구간마다 높낮이, 길, 그늘, 나무와 풀이 나는 자리.

    PYTHONPATH=<numba가 있는 곳> python land.py <나올 곳> [구간 번호...]

나오는 것(구간마다): land<n>.h.webp(가까운 땅의 높이 1024², 2.5 m), .far.webp(먼 땅 512², 20 m), .mask.webp(해, 나무 사이로 든 해, 하늘,
둘째 재질), .wide.webp(먼 땅의 해, 숲, 하늘), .grow.webp(나무, 종류, 덤불과 풀; 5 m), .json(길과 수). pack.gd가 하나로 묶습니다.
높이는 16비트를 두 칸에 나눠 적습니다: 높이 = low + (256 x 빨강 + 초록) x step.
"""
import json
import math
import os
import sys
import time
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, zoom
from field import beside, line, rain, scramble, settle, smoothstep as ss, splat, sunlit, sunlit2, through
from places import PLACES
import numba as nb

BOX, N, CELL = 1280.0, 1024, 2.5
FAR, M, WIDE = 5120.0, 512, 20.0
TREE = 5.0                        # 나무 하나가 날 수 있는 칸(m)
G = 512


def grid(n, box):
    c = (np.arange(n) + .5) * (2 * box / n) - box
    return np.meshgrid(c, c)


@nb.njit(parallel=True)
def chance(seed, n):
    """칸마다 난수 넷(0..1): 나무가 나는지, 칸 안의 자리 둘, 크기."""
    o = np.empty((4, n, n), np.float64)
    for i in nb.prange(n):
        for j in range(n):
            a, b = scramble(j, i, seed), scramble(j, i, seed + 1)
            o[0, i, j] = (a & 0xFFFF) / 65536.0
            o[1, i, j] = (b & 0xFFF) / 4096.0
            o[2, i, j] = ((b >> 12) & 0xFFF) / 4096.0
            o[3, i, j] = (b >> 24) / 256.0
    return o


def hidden(h, cell, soft=(3, 9, 27, 80)):
    """움푹한 곳이 하늘을 덜 보는 정도(1은 다 봄)."""
    v = np.ones_like(h)
    for s in soft:
        v *= 1 - .22 * np.clip((gaussian_filter(h, s / cell) - h) / (s * .22), 0, 1)
    return v


def slopes(h, cell):
    gz, gx = np.gradient(h, cell)
    return np.hypot(gx, gz)


def two(h, step):
    low = math.floor(h.min() / 8) * 8.0 - 8
    q = np.clip(np.round((h - low) / step), 0, 65535).astype(np.uint16)
    return np.dstack([(q >> 8).astype(np.uint8), (q & 255).astype(np.uint8), np.zeros(q.shape, np.uint8)]), low


def make(p, out, n):
    t0 = time.time()
    P, D = line(p.road, 1.0, 900)
    s = np.arange(len(P)) * 1.0
    R = p.road_level(P, s) if hasattr(p, 'road_level') else 20.0 + p.rise(s)
    for _ in range(40):
        R[1:-1] = R[1:-1] * .5 + (R[:-2] + R[2:]) * .25
    # 먼 땅까지 길을 곧게 늘임(골짜기가 이어지게)
    def ends(P, D, R):
        k = np.arange(1, 4200)[:, None] * 1.0
        turn = np.stack([np.sin(k[:, 0] / 900.0) * 260 * ss(0, 900, k[:, 0]), 0 * k[:, 0]], 1)
        a, b = P[0] - D[0] * k + turn, P[-1] + D[-1] * k - turn
        PP = np.vstack([a[::-1], P, b])
        DD = np.gradient(PP, axis=0)
        DD /= np.linalg.norm(DD, axis=1)[:, None]
        w = 9.0 * np.sin(k[:, 0] / 400.0) * ss(0, 500, k[:, 0])
        return PP, DD, np.concatenate([(R[0] + w)[::-1], R, R[-1] + w]), len(k)
    PP, DD, RR, off = ends(P, D, R)
    L = len(P) - 1

    def field_of(X, Z):
        u, q = beside(PP, DD, X, Z)
        h = np.interp(q, np.arange(len(RR)), RR)
        k = ss(45, 260, np.abs(u))                    # 굽은 길의 안쪽 멀리서는 길을 따른 자리가 갑자기 바뀜: 거기서는 남북의 자리로 봄
        o = np.argsort(PP[:, 1])
        q2 = np.interp(Z, PP[o, 1][::8], gaussian_filter(o.astype(float), 60, mode='nearest')[::8])
        h2 = np.interp(Z, PP[o, 1][::8], gaussian_filter(RR[o], 90, mode='nearest')[::8])
        x2 = np.interp(Z, PP[o, 1][::8], gaussian_filter(PP[o, 0], 260, mode='nearest')[::8])
        u = u * (1 - k) + (X - x2) * k
        return u, q * (1 - k) + q2 * k - off, h * (1 - k) + h2 * k
    X, Z = grid(M, FAR)
    U, S, Rs = field_of(X, Z)
    W = p.shape(X, Z, U, S, Rs)
    if p.drops[0]:
        W = rain(W, p.drops[0], p.seed, WIDE, hard=ss(60, 260, np.abs(U)))
    W = settle(W, WIDE, np.full(W.shape, 1.25), 12, ss(40, 160, np.abs(U)))
    Fx, Fz, FU = X, Z, U
    X, Z = grid(N, BOX)
    U, S, Rs = field_of(X, Z)
    H = p.shape(X, Z, U, S, Rs)
    if p.drops[1]:
        H = rain(H, p.drops[1], p.seed + 5, CELL, hard=ss(p.hold[0], p.hold[1], np.abs(U)) * .8, life=70, rad=2, deep=9.0, most_up=3.0)
    if p.key == 'sand':
        H = settle(H, CELL, np.full(H.shape, .66), 40, ss(8, 30, np.abs(U)))
    else:
        H = settle(H, CELL, np.full(H.shape, 2.4), 6, ss(5, 14, np.abs(U)))
    k = ss(3.9, 5.2, np.abs(U))
    if p.level is None:
        H = Rs * (1 - k) + H * k
    slope = slopes(gaussian_filter(H, .8), CELL)
    fslope = slopes(W, WIDE)
    # 나무
    gx, gz = grid(G, BOX)
    sub = lambda a: a.reshape(G, 2, G, 2).mean((1, 3))
    d, kind, low = p.trees(gx, gz, sub(U), sub(S), sub(H), sub(slope))
    dq = np.round(np.clip(d, 0, 1) * 31).astype(np.uint8)
    kq = np.round(np.clip(kind, 0, 1) * 15).astype(np.uint8)
    lq = np.round(np.clip(low, 0, 1) * 15).astype(np.uint8)
    c = chance(p.seed * 100, G)
    on = c[0] < dq / 31.0
    tx = (gx - TREE / 2 + (c[1] * .8 + .1) * TREE)[on]
    tz = (gz - TREE / 2 + (c[2] * .8 + .1) * TREE)[on]
    size = (.78 + .5 * c[3])[on]
    leaf = splat(N, CELL, BOX, tx, tz, 2.3 * size, np.full(len(tx), .85))
    leaf = gaussian_filter(leaf, .6)
    # 해
    az, el = math.radians(p.sun[0]), math.radians(p.sun[1])
    dx, dz, tan = math.sin(az), -math.cos(az), math.tan(el)
    big = sunlit(W, WIDE, dx, dz, tan, .035, 7000.0)
    sun = sunlit2(H, CELL, W, WIDE, dx, dz, tan, .035)
    wood = through(leaf.astype(np.float64), H, CELL, dx, dz, tan, *p.leaf) if len(tx) else np.ones_like(H)
    cover = gaussian_filter(leaf, 1.6)
    sky = hidden(H, CELL) * (1 - .55 * cover) * (1 - .25 * gaussian_filter(leaf, 6))
    second = np.clip(p.ground(X, Z, U, S, H, slope), 0, 1)
    mask = np.dstack([sun, wood, sky, second])
    fd, fk, fl = p.trees(Fx, Fz, FU, field_of(Fx, Fz)[1], W, fslope)
    wide = np.dstack([big, np.clip(fd, 0, 1), hidden(W, WIDE, (30, 90, 270)), np.clip(fk, 0, 1)])
    h16, hl = two(H, 1 / 32)
    f16, fl_ = two(W, 1 / 24)
    os.makedirs(out, exist_ok=True)
    f = f'{out}/land{n}'
    size_ = {}

    def save(a, name, **kw):
        Image.fromarray(a).save(f'{f}.{name}.webp', method=6, **kw)
        size_[name] = os.path.getsize(f'{f}.{name}.webp') // 1024
    save(h16, 'h', lossless=True, exact=True, quality=100)
    save(f16, 'far', lossless=True, exact=True, quality=100)
    b8 = lambda a: np.clip(a * 255 + .5, 0, 255).astype(np.uint8)
    save(b8(mask), 'mask', quality=72, alpha_quality=40)
    save(b8(wide), 'wide', quality=74, alpha_quality=40)
    save(np.dstack([dq * 8, kq * 16, lq * 16]), 'grow', lossless=True, exact=True, quality=100)
    st = 2
    info = dict(key=p.key, seed=p.seed, sun=list(p.sun), level=p.level, low=hl, step=1 / 32, flow=fl_, fstep=1 / 24, long=float(L), wide=p.wide,
                road=[round(float(v), 3) for a in range(0, L + 1, st) for v in (P[a, 0], R[a], P[a, 1])], trees=int(on.sum()))
    if hasattr(p, 'stream'):
        Q, _ = line(p.stream, 2.0, 300)
        keep = (np.abs(Q) < BOX + 40).all(1)
        info['stream'] = [round(float(v), 2) for a in Q[keep][::4] for v in a]
    json.dump(info, open(f + '.json', 'w'), ensure_ascii=False)
    bend = np.abs(np.gradient(np.unwrap(np.arctan2(D[:, 0], -D[:, 1]))))
    print(f'{n} {p.key}: 길 {L} m, 가장 굽은 곳 반지름 {1 / max(bend[5:-5].max(), 1e-9):.0f} m, 기울기 {np.abs(np.gradient(R)).max() * 100:.1f} %, 높이 {H.min():.0f}~{H.max():.0f} (먼 땅 {W.min():.0f}~{W.max():.0f}), '
          f'나무 {on.sum()}, 길가에 드는 해 {(sun * wood)[np.abs(U) < 4].mean():.2f}, KB {size_}, {time.time() - t0:.0f}초', flush=True)
    np.savez_compressed(f + '.npz', H=H.astype(np.float32), W=W.astype(np.float32), mask=mask.astype(np.float32), U=U.astype(np.float32), S=S.astype(np.float32), leaf=leaf.astype(np.float32), P=P, R=R)


if __name__ == '__main__':
    which = [int(a) for a in sys.argv[2:]] or range(1, len(PLACES) + 1)
    for n in which:
        make(PLACES[n - 1], sys.argv[1], n)
