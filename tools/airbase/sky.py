"""최종장1의 하늘: 이른 아침, 동쪽 바다 위의 뭉게구름과 새털구름, 등 뒤의 산줄기. 한 바퀴를 빙 둘러 그린 그림 한 장으로 만듭니다.

  python3 tools/airbase/sky.py godot/art/airbase/sky.webp [배율]      # 배율 0.25이면 미리보기

게임은 이 그림을 하늘 둥근 천장에 그대로 바르므로(godot/scripts/final/airbaseart.gd의 SKY) 구름을 빛까지 셈해 가며 두껍게 그려도 게임이
느려지지 않습니다. 구름은 부피가 있는 것(높이 1.1~2.6 km)을 광선으로 뚫고 가며 해 쪽으로 다시 재어 밝히고, 산은 지어낸 높이 지도를 광선으로
짚어 숲 빛깔을 입힌 다음 거리만큼 안개에 묻습니다. 산도 바다도 실제 강릉의 지형을 본뜬 것이 아닙니다.

자리: 가로는 방위(가운데가 앞 -z, 오른쪽이 +x, 이음매는 등 뒤), 두 줄로 나눠 담습니다(윗줄이 앞쪽 반 바퀴, 아랫줄이 뒤쪽 반 바퀴).
세로는 고도 e(도)를 v = 1 - ((e + 2) / 92)^0.7로 놓아, 자주 보는 지평선 가까이를 촘촘히 담습니다. 지평선 아래(e < 0)에는 그 방위의 안개 빛깔만
담습니다: 땅과 바다가 멀어지며 묻히는 빛깔로 게임이 그대로 씁니다.
"""
import sys, os, time
import numpy as np
from numba import njit, prange
from PIL import Image

SUN_AZ, SUN_EL = 62.0, 24.0        # 해: 앞에서 오른쪽으로 62도, 높이 24도 (게임의 sunOff와 같아야 함)
R_E = 6.371e6


def rng_noise(n, seed):
    return np.random.default_rng(seed).random((n, n, n), np.float32)


def tile_fbm(n, octaves, seed, base=4):
    """n^3짜리 이어 붙는 3차원 잡음(0..1)."""
    from scipy.ndimage import map_coordinates
    out = np.zeros((n, n, n), np.float32)
    amp, tot = 1.0, 0.0
    g = (np.arange(n) + 0.5) / n
    for o in range(octaves):
        f = base << o
        if f > n:
            break
        r = np.random.default_rng(seed + o).random((f, f, f), np.float32)
        c = g * f - 0.5
        i = np.floor(c).astype(int)
        t = c - i
        t = t * t * (3 - 2 * t)
        a, b = i % f, (i + 1) % f
        z0 = r[a] * (1 - t)[:, None, None] + r[b] * t[:, None, None]
        y0 = z0[:, a] * (1 - t)[None, :, None] + z0[:, b] * t[None, :, None]
        x0 = y0[:, :, a] * (1 - t)[None, None, :] + y0[:, :, b] * t[None, None, :]
        out += x0 * amp
        tot += amp
        amp *= 0.5
    return out / tot


def tile_worley(n, cells, seed):
    """이어 붙는 뒤집은 세포 잡음(덩어리 가운데가 1): 뭉게구름의 몽글몽글함."""
    from scipy.spatial import cKDTree
    rr = np.random.default_rng(seed)
    p = (np.stack(np.meshgrid(*[np.arange(cells)] * 3, indexing='ij'), -1).reshape(-1, 3) + rr.random((cells ** 3, 3))) / cells
    t = cKDTree(np.concatenate([p + [i, j, k] for i in (-1, 0, 1) for j in (-1, 0, 1) for k in (-1, 0, 1)]))
    g = (np.arange(n) + 0.5) / n
    q = np.stack(np.meshgrid(g, g, g, indexing='ij'), -1).reshape(-1, 3)
    d = t.query(q, workers=4)[0].reshape(n, n, n) * cells
    return np.clip(1 - d, 0, 1).astype(np.float32)


@njit(fastmath=True, cache=True)
def samp(v, x, y, z):
    n = v.shape[0]
    x *= n; y *= n; z *= n
    i = int(np.floor(x)); j = int(np.floor(y)); k = int(np.floor(z))
    a = x - i; b = y - j; c = z - k
    i0 = i % n; j0 = j % n; k0 = k % n
    i1 = (i0 + 1) % n; j1 = (j0 + 1) % n; k1 = (k0 + 1) % n
    return ((v[i0, j0, k0] * (1 - c) + v[i0, j0, k1] * c) * (1 - b) + (v[i0, j1, k0] * (1 - c) + v[i0, j1, k1] * c) * b) * (1 - a) + \
           ((v[i1, j0, k0] * (1 - c) + v[i1, j0, k1] * c) * (1 - b) + (v[i1, j1, k0] * (1 - c) + v[i1, j1, k1] * c) * b) * a


@njit(fastmath=True, cache=True)
def sstep(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


C0, C1 = 1150.0, 2650.0            # 뭉게구름의 밑과 꼭대기
COVER = 0.435                      # 얼마나 끼었나
SX2, SY2 = np.sin(np.radians(SUN_AZ)), np.cos(np.radians(SUN_AZ))


@njit(fastmath=True, cache=True)
def cloud(shape, worl, det, x, y, h, fine):
    """(x 오른쪽, y 앞, h 높이) m의 구름 짙기."""
    if h <= C0 or h >= C1:
        return 0.0
    t = (h - C0) / (C1 - C0)
    big = samp(shape, x / 15500.0 + 0.13, y / 15500.0 + 0.57, 0.37)
    mid = samp(shape, x / 5600.0 + 0.71, y / 5600.0 + 0.21, h / 9000.0)
    # 어디에 얼마나: 앞바다 가운데는 드문드문, 옆과 뒤(산 쪽)는 더 많이. 해가 비쳐 드는 길은 틔워 둠
    d = np.sqrt(x * x + y * y) + 1.0
    front = max(0.0, y / d)
    cover = COVER - 0.055 * sstep(0.35, 0.95, front) + 0.045 * sstep(0.1, 0.9, -y / d) + 0.05 * sstep(9000.0, 26000.0, d)
    al = x * SX2 + y * SY2; pe = x * SY2 - y * SX2
    cover -= 0.26 * np.exp(-(pe / 1700.0) ** 2) * sstep(900.0, 2200.0, al) * (1.0 - sstep(7000.0, 9500.0, al))
    w = 0.55 * big + 0.45 * mid
    base = sstep(1.0 - cover - 0.09, 1.0 - cover + 0.13, w + 0.06)
    if base <= 0.0:
        return 0.0
    top = 0.25 + 0.75 * sstep(0.30, 0.75, samp(shape, x / 5200.0 + 0.3, y / 5200.0 + 0.9, 0.7))      # 덩어리마다 꼭대기의 높이가 다름
    prof = sstep(0.0, 0.07, t) * (1.0 - sstep(top * 0.45, top, t))
    if prof <= 0.0:
        return 0.0
    lump = 0.62 * samp(worl, x / 1900.0, y / 1900.0, h / 1900.0) + 0.38 * samp(worl, x / 760.0 + 0.4, y / 760.0, h / 760.0)
    q = base * prof * 1.35 - (1.0 - lump) * (0.62 - 0.22 * prof)
    if q <= 0.0:
        return 0.0
    if fine > 0.0:
        q -= (1.0 - samp(det, x / 410.0, y / 410.0, h / 410.0)) * 0.24 * fine * (1.0 - min(1.0, q * 1.6))
        if q <= 0.0:
            return 0.0
    return min(1.0, q * 1.7) * 0.021


@njit(fastmath=True, cache=True)
def hg(c, g):
    return (1 - g * g) / (4 * np.pi * (1 + g * g - 2 * g * c) ** 1.5)


@njit(fastmath=True, cache=True)
def height(nz, x, y, no):
    """지어낸 땅의 높이(m): 바다 쪽은 평평하고, 등 뒤로 갈수록 들판, 언덕, 큰 산줄기."""
    d = -y                                        # 바다에서 멀어지는 쪽
    side = abs(x)
    inland = d + 0.16 * side - 900.0              # 바닷가를 따라 멀어져도 조금씩 산이 다가옴
    if inland <= 0.0:
        return -5.0
    # 물길이 파인 듯 구불구불하게: 자리를 살짝 비틂
    wx = samp(nz, x / 16000.0 + 0.31, y / 16000.0 + 0.77, 0.21) - 0.5; wy = samp(nz, x / 16000.0 + 0.83, y / 16000.0 + 0.05, 0.63) - 0.5
    fx = (x + wx * 2600.0) / 19000.0 + 0.37; fy = (y + wy * 2600.0) / 19000.0 + 0.11
    n = 0.0; a = 1.0; s = 0.0; w = 1.0
    for o in range(no):
        v = 1.0 - abs(samp(nz, fx, fy, 0.13 + 0.17 * o) * 2.0 - 1.0)      # 산등성이는 뾰족하고 골은 둥긂
        v = v ** 1.35 * (1.0 - 0.22 * v * v) * 1.2                          # (꼭대기는 조금 뭉툭하게: 오래된 산)
        n += v * a * w; s += a
        w = min(1.0, max(0.15, v * 1.35))
        a *= 0.40; fx *= 2.07; fy *= 2.07
    n /= s
    r1 = sstep(700.0, 3600.0, inland) * 120.0
    r2 = sstep(2800.0, 7500.0, inland) * 330.0
    r3 = sstep(7000.0, 14500.0, inland) * 880.0
    return n * 1.75 * (r1 + r2 + r3) + (r1 * 0.05 + r2 * 0.08 + r3 * 0.22) - 4.0


@njit(fastmath=True, cache=True)
def air(dx, dy, dz, dist, sx, sy, sz):
    """그쪽 하늘빛(고도와 해와의 각)과 dist까지의 안개: (빛깔 셋)."""
    e = max(0.0, dz)
    mu = dx * sx + dy * sy + dz * sz
    m = 1.0 / (e + 0.10 * np.exp(-e * 9.0) + 0.012)                     # 두꺼운 정도(지평선 쪽이 두꺼움)
    # 레일리: 높이는 파랗고 지평선은 옅음
    tr = np.exp(-0.0195 * m); tg = np.exp(-0.0430 * m); tb = np.exp(-0.0980 * m)
    r = 0.060 * (1 - tr) / 0.0195 * 0.0130; g = 0.060 * (1 - tg) / 0.0430 * 0.0400; b = 0.060 * (1 - tb) / 0.0980 * 0.1000
    ph = 0.75 * (1 + mu * mu)
    k = 6.9 * ph
    r = r * k; g = g * k; b = b * k
    # 물기: 지평선의 희뿌연 띠와 해 둘레의 환함
    haze = np.exp(-e * 11.0)
    r += haze * 0.300; g += haze * 0.335; b += haze * 0.365
    g1 = hg(mu, 0.76); g2 = hg(mu, 0.965)
    warm = 0.20 + 0.80 * np.exp(-e * 3.0)
    r += (g1 * 0.155 + g2 * 0.017) * (1.00); g += (g1 * 0.137 + g2 * 0.0155) * (0.93 - 0.05 * warm); b += (g1 * 0.110 + g2 * 0.0125) * (0.84 - 0.14 * warm)
    return r + 0.020, g + 0.036, b + 0.066


@njit(fastmath=True, parallel=True, cache=True)
def render(W, H, half, shape, worl, det, land, sx, sy, sz, out, ss):
    c1 = C1 + 200.0
    for j in prange(H):
        for i in range(W):
            acc0 = 0.0; acc1 = 0.0; acc2 = 0.0
            for q in range(ss):
                ox = 0.5 if ss == 1 else (0.25 + 0.5 * (q % 2)); oy = 0.5 if ss == 1 else (0.25 + 0.5 * (q // 2))
                v = (j + oy) / H
                ed = 92.0 * (1 - v) ** (1.0 / 0.7) - 2.0
                e = np.radians(max(ed, 0.0))
                az = np.radians(-90.0 + 180.0 * (i + ox) / W + 180.0 * half)
                dx = np.sin(az) * np.cos(e); dy = np.cos(az) * np.cos(e); dz = np.sin(e)
                r, g, b = air(dx, dy, dz, 0.0, sx, sy, sz)
                mu = dx * sx + dy * sy + dz * sz
                # ---- 새털구름: 9 km 위의 얇은 한 겹, 바람에 길게 쓸림
                if dz > 0.02:
                    t = 9000.0 / (dz + 0.04 * np.exp(-dz * 14.0))
                    px = dx * t; py = dy * t
                    a1 = samp(shape, px / 62000.0 + 0.2, py / 23000.0 + 0.1, 0.55)
                    wx = (samp(land, px / 90000.0, py / 90000.0, 0.2) - 0.5) * 7000.0
                    a2 = samp(shape, (px * 0.94 + py * 0.34 + wx) / 60000.0, (py * 0.94 - px * 0.34 + wx * 0.6) / 9500.0, 0.15)
                    a3 = samp(shape, (px * 0.94 + py * 0.34 + wx) / 17000.0 + 0.3, (py * 0.94 - px * 0.34 + wx * 0.6) / 2600.0, 0.75)
                    ci = sstep(0.46, 0.86, a1) * sstep(0.30, 1.0, 0.66 * a2 + 0.34 * a3) * sstep(0.02, 0.20, dz)
                    ci *= 0.58
                    lit = 0.78 + 1.35 * hg(mu, 0.72)
                    r = r * (1 - ci) + ci * lit * 0.86; g = g * (1 - ci) + ci * lit * 0.865; b = b * (1 - ci) + ci * lit * 0.88
                # ---- 뭉게구름
                T = 1.0; cr = 0.0; cg = 0.0; cb = 0.0; far = 0.0; fw = 0.0
                if dz > 0.012:
                    # 땅이 둥근 만큼 멀리 있는 구름은 낮아짐
                    bb = dz * R_E
                    t0 = -bb + np.sqrt(bb * bb + 2 * R_E * C0 + C0 * C0)
                    t1 = -bb + np.sqrt(bb * bb + 2 * R_E * C1 + C1 * C1)
                    if t0 < 52000.0:
                        t1 = min(t1, 60000.0)
                        st = max(26.0, (t1 - t0) / 150.0)
                        jt = ((i * 0.7548776662 + j * 0.5698402910 + q * 0.31) % 1.0)
                        t = t0 + st * jt
                        ph = 0.55 * hg(mu, 0.55) + 0.30 * hg(mu, 0.86) + 0.15 * hg(mu, -0.25)
                        while t < t1 and T > 0.012:
                            fn = np.exp(-(t / 13000.0) ** 2)          # (멀리서는 잔결을 재지 않음: 점점이 튀므로)
                            x = dx * t; y = dy * t; h = dz * t + (dx * dx + dy * dy) * t * t / (2 * R_E)
                            d = cloud(shape, worl, det, x, y, h, fn)
                            if d <= 0.0:
                                t += st * 1.6
                                continue
                            # 해 쪽으로 얼마나 두꺼운가
                            od = 0.0; l = 34.0; s = 0.0
                            for m in range(6):
                                s += l * 0.5
                                od += cloud(shape, worl, det, x + sx * s, y + sy * s, h + sz * s, fn if m < 3 else 0.0) * l
                                s += l * 0.5; l *= 1.75
                            sun = 0.0; a = 1.0; bk = 1.0
                            for m in range(3):       # 안에서 여러 번 튄 빛
                                sun += a * np.exp(-od * bk) * (ph if m == 0 else 0.0796 + 0.55 * ph * (0.4 if m == 1 else 0.12))
                                a *= 0.56; bk *= 0.36
                            tt = (h - C0) / (C1 - C0)
                            pow_ = 1.0 - 0.62 * np.exp(-d * 260.0)
                            sr = sun * 21.5 * pow_
                            sk = 0.30 + 0.42 * tt
                            er = sr * 1.00 + sk * 0.62; eg = sr * 0.915 + sk * 0.72; eb = sr * 0.79 + sk * 0.90
                            dt = np.exp(-d * st * 1.05)
                            k = T * (1 - dt)
                            cr += er * k * 0.36; cg += eg * k * 0.36; cb += eb * k * 0.36
                            far += t * k; fw += k
                            T *= dt
                            t += st
                if fw > 0.0:                          # 먼 구름은 안개에 묻힘
                    far /= fw
                    f = 1.0 - np.exp(-(far / 23000.0) ** 1.35)
                    al = 1.0 - T
                    cr = cr * (1 - f) + r * al * f; cg = cg * (1 - f) + g * al * f; cb = cb * (1 - f) + b * al * f
                    r = r * T + cr; g = g * T + cg; b = b * T + cb
                # ---- 산: 광선으로 짚어 감
                if ed > 0.0 and dz < 0.16 and dy < 0.35:
                    t = 900.0; hit = -1.0; pt = t; no = 7
                    while t < 34000.0:
                        z = 18.0 + dz * t + t * t / (2 * R_E)
                        no = 7 if t < 3500.0 else (6 if t < 9000.0 else 5)
                        hh = height(land, dx * t, dy * t, no)
                        if z < hh:
                            lo = pt; hi = t
                            for m in range(9):
                                md = 0.5 * (lo + hi)
                                if 18.0 + dz * md + md * md / (2 * R_E) < height(land, dx * md, dy * md, no):
                                    hi = md
                                else:
                                    lo = md
                            hit = hi
                            break
                        pt = t
                        t += max(12.0, min(420.0, (z - hh) * 0.55)) + t * 0.0016
                    if hit > 0.0:
                        x = dx * hit; y = dy * hit; es = 14.0 + hit * 0.0022
                        h0 = height(land, x, y, no)
                        nx = height(land, x - es, y, no) - height(land, x + es, y, no); ny = height(land, x, y - es, no) - height(land, x, y + es, no); nn = 2 * es
                        ln = np.sqrt(nx * nx + ny * ny + nn * nn); nx /= ln; ny /= ln; nn /= ln
                        lam = max(0.0, nx * sx + ny * sy + nn * sz)
                        # 숲의 결: 멀수록 고름
                        tx = samp(det, x / 620.0, y / 620.0, h0 / 620.0); ty = samp(det, x / 170.0, y / 170.0, 0.4)
                        k = 0.50 + 0.62 * tx + 0.38 * (ty - 0.5) * np.exp(-hit / 6000.0)
                        rock = sstep(0.62, 0.80, 1.0 - nn + (tx - 0.5) * 0.5) * 0.55
                        ar = (0.036 * (1 - rock) + 0.11 * rock) * k; ag = (0.062 * (1 - rock) + 0.105 * rock) * k; ab = (0.030 * (1 - rock) + 0.095 * rock) * k
                        lr = lam * 3.10 + 0.34 * (0.5 + 0.5 * nn); lg = lam * 2.72 + 0.44 * (0.5 + 0.5 * nn); lb = lam * 2.15 + 0.60 * (0.5 + 0.5 * nn)
                        mr = ar * lr; mg = ag * lg; mb = ab * lb
                        # 골짜기에 깔린 아침 안개
                        low = np.exp(-max(0.0, h0) / 95.0) * sstep(1500.0, 5200.0, hit) * 0.70
                        f = 1.0 - np.exp(-hit / 21000.0) * (1.0 - low)
                        hr, hg_, hb = air(dx, dy, 0.012, 0.0, sx, sy, sz)
                        # 멀어질수록 푸르스름하게
                        bl = np.exp(-hit / 16000.0)
                        hr = hr * (0.50 + 0.30 * (1 - bl)); hg_ = hg_ * (0.58 + 0.24 * (1 - bl)); hb = hb * (0.70 + 0.17 * (1 - bl))
                        r = mr * (1 - f) + hr * f; g = mg * (1 - f) + hg_ * f; b = mb * (1 - f) + hb * f
                acc0 += r; acc1 += g; acc2 += b
            out[j, i, 0] = acc0 / ss; out[j, i, 1] = acc1 / ss; out[j, i, 2] = acc2 / ss


def tone(c, ex=1.0):
    """빛 -> 화면 빛깔(0..1): 밝은 데를 부드럽게 눌러 구름의 결이 하얗게 날아가지 않게."""
    c = c * ex
    x = np.maximum(0, c)
    y = (x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14)
    y = np.clip(y, 0, 1)
    return np.where(y <= 0.0031308, y * 12.92, 1.055 * np.maximum(y, 1e-9) ** (1 / 2.4) - 0.055)


def main():
    dst = sys.argv[1]; k = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
    W, H = int(4096 * k), int(1024 * k)
    t0 = time.time()
    shape = tile_fbm(128, 5, 11, 4); worl = 0.60 * tile_worley(96, 6, 5) + 0.40 * tile_worley(96, 12, 6); det = tile_fbm(128, 5, 77, 8)
    worl = (worl - worl.min()) / (worl.max() - worl.min())
    for v in (shape, det):                             # 0..1에 고르게 펴 놓음
        a, b = np.percentile(v, [1, 99]); v -= a; v *= 1 / (b - a); np.clip(v, 0, 1, out=v)
    land = tile_fbm(128, 1, 41, 8); land = np.clip((land - land.min()) / (land.max() - land.min()), 0, 1)
    print('잡음 %.1f초' % (time.time() - t0), flush=True)
    a, e = np.radians(SUN_AZ), np.radians(SUN_EL)
    s = (np.sin(a) * np.cos(e), np.cos(a) * np.cos(e), np.sin(e))
    rows = []
    for half in (0, 1):
        o = np.zeros((H, W, 3), np.float32)
        render(W, H, half, shape, worl.astype(np.float32), det, land, s[0], s[1], s[2], o, 1 if k < 1 else 2)
        rows.append(o); print('반 바퀴 %d %.1f초' % (half, time.time() - t0), flush=True)
    im = np.concatenate(rows, 0)
    os.makedirs(os.path.dirname(os.path.abspath(dst)), exist_ok=True)
    np.save(os.path.splitext(dst)[0] + '_raw.npy', im.astype(np.float16)) if '--raw' in sys.argv else None
    out = tone(im, 0.86)
    out = np.clip(out * 255 + np.random.default_rng(1).random(out.shape) - 0.5, 0, 255).astype(np.uint8)
    Image.fromarray(out).save(dst, quality=93, method=6)
    print(dst, out.shape, '%.0f KB' % (os.path.getsize(dst) / 1000), '빛 평균', im.mean((0, 1)).round(3), '%.1f초' % (time.time() - t0))


if __name__ == '__main__':
    main()
