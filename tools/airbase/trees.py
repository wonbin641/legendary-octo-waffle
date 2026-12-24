"""최종장1의 나무 그림: 바닷가 소나무 넷과 넓은잎나무 둘. 솔잎 하나하나를 그어 만든 나무를 옆에서 본 그림입니다.

  python3 tools/airbase/trees.py godot/art/airbase/trees.webp

여섯 칸(한 칸 256x512)이 가로로, 두 줄: 윗줄은 빛깔과 투명도, 아랫줄은 겉이 향하는 쪽(R 오른쪽, G 위, B 보는 쪽)과 투명도.
게임(airbaseart.gd의 TREE)은 이것을 멀리 선 나무의 카드에 바르고 해의 방향으로 다시 밝힙니다. 가까이에는 쓰지 않습니다.
"""
import sys, os
import numpy as np
from numba import njit
from PIL import Image

W, H, K = 256, 512, 4


@njit(fastmath=True, cache=True)
def seg(zb, im, nm, a, b, r0, r1, c, n, sh):
    h, w = zb.shape
    d = max(abs(b[0] - a[0]), abs(b[1] - a[1])); m = int(d) + 1
    for i in range(m + 1):
        t = i / m; x = a[0] + (b[0] - a[0]) * t; y = a[1] + (b[1] - a[1]) * t; z = a[2] + (b[2] - a[2]) * t; r = r0 + (r1 - r0) * t
        for yy in range(int(np.floor(y - r)), int(np.ceil(y + r)) + 1):
            if yy < 0 or yy >= h: continue
            for xx in range(int(np.floor(x - r)), int(np.ceil(x + r)) + 1):
                if xx < 0 or xx >= w: continue
                e = ((xx + 0.5 - x) ** 2 + (yy + 0.5 - y) ** 2) / (r * r + 1e-6)
                if e > 1.0: continue
                q = np.sqrt(1.0 - e); zz = z + q * r
                if zz <= zb[yy, xx]: continue
                zb[yy, xx] = zz
                nx, ny, nz = n[0], n[1], n[2]
                if sh > 0:                                   # 줄기: 둥근 겉
                    ux = (xx + 0.5 - x) / r; uy = (yy + 0.5 - y) / r
                    nx = ux * sh + nx * (1 - sh); ny = uy * sh + ny * (1 - sh); nz = q * sh + nz * (1 - sh)
                nm[yy, xx, 0] = nx; nm[yy, xx, 1] = ny; nm[yy, xx, 2] = nz
                im[yy, xx, 0] = c[0]; im[yy, xx, 1] = c[1]; im[yy, xx, 2] = c[2]


def tree(seed, kind):
    r = np.random.default_rng(seed)
    w, h = W * K, H * K
    zb = np.full((h, w), -1e9); im = np.zeros((h, w, 3)); nm = np.zeros((h, w, 3)); nm[..., 2] = 1
    cx = w / 2; ground = 6.0 * K; top = h * (0.955 if kind == 'pine' else 0.93)
    lean = r.uniform(-0.10, 0.10) * w; bend = r.uniform(-0.07, 0.07) * w
    trunk = lambda t: np.array([cx + lean * t * t + bend * np.sin(t * 3.0), ground + (top - ground) * 0.93 * t, 0.0])
    bark0, bark1 = (np.array([0.20, 0.155, 0.125]), np.array([0.40, 0.235, 0.145])) if kind == 'pine' else (np.array([0.19, 0.165, 0.14]), np.array([0.24, 0.21, 0.17]))
    R0 = w * (0.030 if kind == 'pine' else 0.036)
    ts = np.linspace(0, 1, 60)
    for a, b in zip(ts[:-1], ts[1:]):
        c = (bark0 * (1 - a) + bark1 * a) * r.uniform(0.90, 1.08)
        seg(zb, im, nm, trunk(a), trunk(b), R0 * (1 - 0.80 * a), R0 * (1 - 0.80 * b), c, np.array([0, 0, 1.0]), 1.0)
    clusters = []
    if kind == 'pine':
        n = r.integers(15, 20); lo = r.uniform(0.40, 0.52)
        for i in range(n):
            t = lo + (1.0 - lo) * (i + r.uniform(0, 0.8)) / n; o = trunk(min(t, 1))
            an = r.uniform(0, 2 * np.pi); reach = w * (0.40 * np.sqrt(max(0.05, 1.02 - (t - lo) / (1 - lo))) * r.uniform(0.55, 1.05)) * (0.55 if i < 2 else 1)
            e = o + np.array([np.cos(an) * reach, r.uniform(0.02, 0.10) * w, np.sin(an) * reach])
            m = (o + e) / 2 + np.array([0, -0.03 * w, 0])
            for p, q, a, b in ((o, m, 0.30, 0.22), (m, e, 0.22, 0.12)):
                seg(zb, im, nm, p, q, R0 * a, R0 * b, bark1 * r.uniform(0.5, 0.8), np.array([0, 0.2, 0.9]), 0.8)
            for j in range(3):
                f = 0.45 + 0.30 * j; p = o + (e - o) * f
                clusters.append((p + r.normal(0, 0.018 * w, 3), w * r.uniform(0.085, 0.13) * (1.15 - 0.3 * abs(f - 0.8))))
        clusters.append((trunk(1.0) + np.array([0, 0.012 * h, 0]), w * 0.10))
    else:
        for i in range(34):
            an = r.uniform(0, 2 * np.pi); t = r.uniform(0.24, 1.0); rr = w * 0.33 * np.sqrt(max(0.06, 1 - ((t - 0.56) / 0.46) ** 2)) * r.uniform(0.35, 1.0); o = trunk(min(t * 0.92, 1))
            e = np.array([o[0] + np.cos(an) * rr, ground + (top - ground) * t * 0.95, np.sin(an) * rr])
            seg(zb, im, nm, trunk(max(0.2, t * 0.6)), e, R0 * 0.16, R0 * 0.05, bark1 * 0.35, np.array([0, 0.2, 0.9]), 0.8)
            clusters.append((e, w * r.uniform(0.10, 0.165)))
    mid = np.mean([c for c, _ in clusters], 0); span = max(1.0, max(np.linalg.norm(c - mid) for c, _ in clusters))
    for c, R in clusters:
        nt = 150 if kind == 'pine' else 2300
        for j in range(nt):
            v = r.normal(size=3); v /= np.linalg.norm(v)
            flat = np.array([1.15, 0.42, 1.15]) if kind == 'pine' else np.array([1.0, 0.80, 1.0])
            p = c + v * R * flat * r.uniform(0.25, 1.0) ** 0.5
            up = (p[1] - (c[1] - R * flat[1])) / (2 * R * flat[1])
            out = (p - mid) / span; out[1] *= 0.6
            nn = v * 0.55 + out * 0.60 + np.array([0, 0.42, 0.16]); nn /= np.linalg.norm(nn)
            ao = 0.30 + 0.70 * np.clip(up, 0, 1) ** 0.9 * (0.55 + 0.45 * np.clip(np.linalg.norm(out) * 1.2, 0, 1))
            if kind == 'pine':
                base = np.array([0.150, 0.215, 0.085]) * r.uniform(0.75, 1.30) * ao + np.array([0.035, 0.028, 0.0]) * r.random() * ao
                for q in range(13):                        # 한 묶음의 솔잎: 위로 벌어진 부챗살
                    d = r.normal(size=3) * np.array([1, 0.7, 1]) + np.array([0, 0.75, 0]) + v * 0.6; d /= np.linalg.norm(d)
                    seg(zb, im, nm, p, p + d * w * r.uniform(0.020, 0.036), 0.95 * K / 4 + 0.15, 0.45 * K / 4 + 0.1, base * r.uniform(0.8, 1.2), nn, 0.0)
            else:
                base = np.array([0.175, 0.265, 0.085]) * r.uniform(0.70, 1.30) * ao
                d = r.normal(size=3); d /= np.linalg.norm(d)
                seg(zb, im, nm, p, p + d * w * 0.011, 2.3 * K / 4 + 0.4, 1.2 * K / 4 + 0.3, base, nn, 0.0)
    a = (zb > -1e8).astype(np.float64)[..., None]
    f = lambda q: q.reshape(H, K, W, K, -1).mean((1, 3))
    A = f(a); C = f(im * a) / np.maximum(A, 1e-6); Nn = f(nm * a) / np.maximum(A, 1e-6)
    # 빈 곳에도 이웃 빛깔을 번져 둠 (줄여 볼 때 테두리가 검어지지 않게)
    from scipy.ndimage import distance_transform_edt
    ii = distance_transform_edt(A[..., 0] < 0.02, return_distances=False, return_indices=True)
    C = C[ii[0], ii[1]]; Nn = Nn[ii[0], ii[1]]
    Nn /= np.maximum(np.linalg.norm(Nn, axis=-1, keepdims=True), 1e-6)
    return C[::-1], Nn[::-1], A[::-1]


def main():
    dst = sys.argv[1]
    cols, nrms = [], []
    for i, k in enumerate(['pine', 'pine', 'pine', 'pine', 'leaf', 'leaf']):
        c, n, a = tree(20 + i, k)
        s = np.where(c <= 0.0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - 0.055)
        cols.append(np.concatenate([s, a], -1)); nrms.append(np.concatenate([n * 0.5 + 0.5, a], -1))
        print(i, k, '덮은 곳 %.0f%%' % (a.mean() * 100), flush=True)
    im = np.concatenate([np.concatenate(cols, 1), np.concatenate(nrms, 1)], 0)
    Image.fromarray((np.clip(im, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA').save(dst, quality=90, method=6, exact=True)
    print(dst, im.shape, '%.0f KB' % (os.path.getsize(dst) / 1000))


if __name__ == '__main__':
    main()
