"""최종장1에서 아직 안 산 발칸을 덮는 방수포 ((다음 버전)).

판판한 천을 발칸 위에 놓고 제 무게로 늘어지게 둔 뒤(점과 점 사이의 길이를 지키는 셈, 4천 걸음), 허리와 포신에 끈을 매어 조입니다.
쓰는 법: cover.py <gun.bin> <cover.bin> [again]   (gun.bin은 cover.gd가 뽑은 발칸 겉의 점; 앞쪽이 +z, 땅이 y = 0.
again: 늘어뜨리는 셈은 지난번 것(cover.bin 옆의 .npy)을 쓰고 끈과 그늘만 다시)
"""
import os
import struct
import sys
import time

import numpy as np
from numba import njit
from scipy import ndimage as nd

W, L, STEP = 5.3, 7.30, 0.062                  # 천의 너비(x), 길이(z), 점 사이 (m)
MID_Z = 0.68                                    # 천의 한가운데가 놓이는 곳
NECK, SLEEVE = 1.85, 0.90                       # 여기보다 앞은 포신만 덮게 좁게 마름질함(반 너비)
VOX, THICK = 0.025, 0.034                       # 발칸을 담는 칸의 크기, 천과 겉 사이
ROPE_Y, ROPE_Z = 0.47, 2.28                     # 허리의 끈이 지나는 높이, 포신의 끈이 지나는 자리
T0 = time.time()


def say(*a):
    print('%5.1fs' % (time.time() - T0), *a, flush=True)


def field(p):
    """발칸의 겉까지의 거리(칸마다)와 그 거리가 커지는 쪽. 좁은 틈은 메워 둠(천은 거기까지 들어가지 않음)."""
    lo, hi = p.min(0) - 0.45, p.max(0) + 0.45
    lo[1] = -0.2
    n = np.ceil((hi - lo) / VOX).astype(int) + 1
    full = np.zeros(n, bool)
    i = ((p - lo) / VOX + 0.5).astype(int)
    full[i[:, 0], i[:, 1], i[:, 2]] = True
    r = int(round(0.11 / VOX))
    b = np.stack(np.meshgrid(*[np.arange(-r, r + 1)] * 3, indexing='ij'), -1)
    b = (b ** 2).sum(-1) <= r * r
    full = nd.binary_closing(np.pad(full, r), b)[r:-r, r:-r, r:-r] | full
    d = nd.distance_transform_edt(~full).astype(np.float32) * VOX - nd.distance_transform_edt(full).astype(np.float32) * VOX
    d = nd.gaussian_filter(d, 0.8)
    g = np.stack(np.gradient(d, VOX), -1).astype(np.float32)
    return lo, d, g


@njit(cache=True, fastmath=True)
def look(d, g, lo, x, y, z):
    a, b, c = (x - lo[0]) / VOX, (y - lo[1]) / VOX, (z - lo[2]) / VOX
    i, j, k = int(a), int(b), int(c)
    if i < 0 or j < 0 or k < 0 or i >= d.shape[0] - 1 or j >= d.shape[1] - 1 or k >= d.shape[2] - 1:
        return 1.0, 0.0, 1.0, 0.0
    a, b, c = a - i, b - j, c - k
    s = gx = gy = gz = 0.0
    for u in range(2):
        for v in range(2):
            for w in range(2):
                q = (a if u else 1 - a) * (b if v else 1 - b) * (c if w else 1 - c)
                s += q * d[i + u, j + v, k + w]
                gx += q * g[i + u, j + v, k + w, 0]
                gy += q * g[i + u, j + v, k + w, 1]
                gz += q * g[i + u, j + v, k + w, 2]
    m = max(1e-6, (gx * gx + gy * gy + gz * gz) ** 0.5)
    return s, gx / m, gy / m, gz / m


@njit(cache=True, fastmath=True)
def hold(x, a, b, rest, k):
    dx, dy, dz = x[b, 0] - x[a, 0], x[b, 1] - x[a, 1], x[b, 2] - x[a, 2]
    n = (dx * dx + dy * dy + dz * dz) ** 0.5
    if n < 1e-9:
        return
    s = 0.5 * k * (n - rest) / n
    x[a, 0] += dx * s
    x[a, 1] += dy * s
    x[a, 2] += dz * s
    x[b, 0] -= dx * s
    x[b, 1] -= dy * s
    x[b, 2] -= dz * s


@njit(cache=True, fastmath=True)
def fall(x, ok, nx, nz, d, g, lo, steps, tie, its):
    """ok: 마름질하고 남은 점. tie: 0에서 1로, 끈을 얼마나 조였는지(걸음마다)."""
    old = x.copy()
    dt = 1 / 240.0
    diag, two = STEP * 2 ** 0.5, STEP * 2
    for t in range(steps):
        for i in range(len(x)):
            if not ok[i]:
                continue
            for c in range(3):
                v = (x[i, c] - old[i, c]) * 0.985
                lim = 0.012
                v = min(lim, max(-lim, v))
                old[i, c] = x[i, c]
                x[i, c] += v - (9.8 * dt * dt if c == 1 else 0.0)
        for it in range(its):
            for i in range(nx):
                for j in range(nz):
                    a = i * nz + j
                    if not ok[a]:
                        continue
                    if j + 1 < nz and ok[a + 1]:
                        hold(x, a, a + 1, STEP, 1.0)
                    if i + 1 < nx and ok[a + nz]:
                        hold(x, a, a + nz, STEP, 1.0)
                    if i + 1 < nx and j + 1 < nz and ok[a + 1] and ok[a + nz] and ok[a + nz + 1]:
                        hold(x, a, a + nz + 1, diag, 0.35)
                        hold(x, a + 1, a + nz, diag, 0.35)
                    if j + 2 < nz and ok[a + 2]:
                        hold(x, a, a + 2, two, 0.10)
                    if i + 2 < nx and ok[a + 2 * nz]:
                        hold(x, a, a + 2 * nz, two, 0.10)
            pull = tie[t]
            for a in range(len(x)):
                if not ok[a]:
                    continue
                px, py, pz = x[a, 0], x[a, 1], x[a, 2]
                s, gx, gy, gz = look(d, g, lo, px, py, pz)
                if pull > 0:
                    w = max(0.0, 1.0 - abs(py - ROPE_Y) / 0.06) if pz < 1.25 else 0.0      # 허리의 끈: 옆으로 몸에 붙게
                    if w > 0 and s > THICK * 1.3:
                        h = (gx * gx + gz * gz) ** 0.5
                        if h > 0.2:
                            m = min(0.0016, s - THICK) * w * pull
                            x[a, 0] -= gx / h * m
                            x[a, 2] -= gz / h * m
                    w = max(0.0, 1.0 - abs(pz - ROPE_Z) / 0.07) if py > 0.35 else 0.0       # 포신의 끈: 포신 쪽으로 모이게
                    if w > 0 and s > THICK * 1.3:
                        h = (gx * gx + gy * gy) ** 0.5
                        if h > 0.2:
                            m = min(0.0022, s - THICK) * w * pull
                            x[a, 0] -= gx / h * m
                            x[a, 1] -= gy / h * m
                    s, gx, gy, gz = look(d, g, lo, x[a, 0], x[a, 1], x[a, 2])
                if s < THICK:
                    m = min(THICK - s, 0.02)
                    x[a, 0] += gx * m
                    x[a, 1] += gy * m
                    x[a, 2] += gz * m
                    for c in range(3):                       # 닿은 곳은 미끄러지지 않으려 함
                        old[a, c] += (x[a, c] - old[a, c]) * 0.6
                far = (x[a, 0] * x[a, 0] + x[a, 2] * x[a, 2]) ** 0.5         # 바닥, 그리고 둘레의 모래주머니 위
                low = 0.012 + 0.16 * min(1.0, max(0.0, (far - 3.10) / 0.16))
                if x[a, 1] < low:
                    x[a, 1] = low
                    old[a, 0] += (x[a, 0] - old[a, 0]) * 0.5
                    old[a, 2] += (x[a, 2] - old[a, 2]) * 0.5
    return x


def normals(p, tri):
    e = np.cross(p[tri[:, 1]] - p[tri[:, 0]], p[tri[:, 2]] - p[tri[:, 0]])
    n = np.zeros_like(p)
    for c in range(3):
        np.add.at(n, tri[:, c], e)
    return n / np.maximum(1e-12, np.linalg.norm(n, axis=1))[:, None]


def tube(path, r=0.011, sides=6):
    """끈: 닫힌 길을 따라 도는 가는 관."""
    path = np.asarray(path)
    n = len(path)
    t = np.roll(path, -1, 0) - np.roll(path, 1, 0)
    t /= np.linalg.norm(t, axis=1)[:, None]
    up = np.array([0.0, 1.0, 0.0]) if np.abs(t[:, 1]).mean() < 0.5 else np.array([0.0, 0.0, 1.0])
    u = np.cross(t, up)
    u /= np.linalg.norm(u, axis=1)[:, None]
    v = np.cross(u, t)
    a = np.arange(sides) * 2 * np.pi / sides
    no = np.cos(a)[None, :, None] * u[:, None] + np.sin(a)[None, :, None] * v[:, None]
    p = (path[:, None] + no * r).reshape(-1, 3)
    i, j = np.meshgrid(np.arange(n), np.arange(sides), indexing='ij')
    k, m = (i + 1) % n, (j + 1) % sides
    q = np.stack([i * sides + j, k * sides + j, k * sides + m, i * sides + m], -1).reshape(-1, 4)
    return p, no.reshape(-1, 3), np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])


def hull_loop(pts, step=0.05, out=0.012):
    """천을 자른 자리를 팽팽히 두르는 고리(볼록 껍질), 고르게 나눈 점으로."""
    from scipy.spatial import ConvexHull
    h = pts[ConvexHull(pts).vertices]
    mid = h.mean(0)
    h = h + (h - mid) / np.linalg.norm(h - mid, axis=1)[:, None] * out
    q = np.vstack([h, h[:1]])
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
    n = int(s[-1] / step)
    at = np.arange(n) * s[-1] / n
    return np.stack([np.interp(at, s, q[:, 0]), np.interp(at, s, q[:, 1])], -1)


def rays(p, tri):
    """그 메시에 빛살을 쏘아 닿기까지의 거리(안 닿으면 큰 수)를 재는 함수."""
    from embreex import rtcore_scene as rs
    from embreex.mesh_construction import TriangleMesh
    sc = rs.EmbreeScene()
    TriangleMesh(sc, np.asarray(p, np.float32), np.asarray(tri, np.int32))
    return lambda o, d: np.asarray(sc.run(np.ascontiguousarray(o, np.float32), np.ascontiguousarray(d, np.float32), query='DISTANCE'))


def section(p, tri, axis, at):
    """메시를 한 축에 곧은 판으로 자른 자리의 점들."""
    e = np.unique(np.sort(np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), axis=1), axis=0)
    a, b = p[e[:, 0]], p[e[:, 1]]
    k = (a[:, axis] - at) * (b[:, axis] - at) < 0
    a, b = a[k], b[k]
    return a + (b - a) * ((at - a[:, axis]) / (b[:, axis] - a[:, axis]))[:, None]


def shade(p, tri, ask, ask_n):
    """천의 주름 속이 얼마나 어두운지: 점마다 하늘 쪽으로 96갈래를 쏘아 막히지 않은 몫."""
    ray = rays(np.vstack([p, [[-9, 0, -9], [9, 0, -9], [9, 0, 9], [-9, 0, 9]]]), np.vstack([tri, [[len(p), len(p) + 2, len(p) + 1], [len(p), len(p) + 3, len(p) + 2]]]))
    k = np.arange(96) + 0.5
    z, a = 1 - k / 96, k * 2.399963
    r = np.sqrt(1 - z * z)
    ball = np.stack([r * np.cos(a), r * np.sin(a), z], -1)
    t = np.cross(ask_n, np.where(np.abs(ask_n[:, 1:2]) < 0.9, [[0, 1.0, 0]], [[1.0, 0, 0]]))
    t /= np.linalg.norm(t, axis=1)[:, None]
    b = np.cross(ask_n, t)
    out = np.zeros(len(ask))
    for v in ball:
        d = t * v[0] + b * v[1] + ask_n * v[2]
        far = ray(ask + ask_n * 0.008, d)
        out += (1 - np.where(far < 50, np.exp(-np.minimum(far, 50) / 0.9), 0)) * v[2]
    return out / ball[:, 2].sum()


def main():
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'vulcan'))
    import build
    gun = np.fromfile(sys.argv[1], np.float32).reshape(-1, 3)
    say('발칸의 점', len(gun), gun.min(0).round(2), gun.max(0).round(2))
    lo, d, g = [a.astype(np.float64) for a in field(gun)]
    nx, nz = int(round(W / STEP)) + 1, int(round(L / STEP)) + 1
    R = np.random.default_rng(11)
    i, j = np.meshgrid(np.arange(nx), np.arange(nz), indexing='ij')
    x = np.stack([(i - (nx - 1) / 2) * STEP, np.full(i.shape, gun[:, 1].max() + 0.10), (j - (nz - 1) / 2) * STEP + MID_Z], -1).reshape(-1, 3).astype(np.float64)
    ok = (x[:, 2] < NECK) | (np.abs(x[:, 0]) < SLEEVE)
    x[:, 1] += R.normal(0, 0.003, len(x))
    say('천의 점', ok.sum(), '칸', d.shape)
    steps = 2600
    tie = np.clip((np.arange(steps) - 1250) / 500.0, 0, 1)
    keep = sys.argv[2] + '.npy'
    if len(sys.argv) > 3 and sys.argv[3] == 'again':
        x = np.load(keep)
    else:
        x = fall(x, ok, nx, nz, d, g, lo, steps, tie, 9)
        np.save(keep, x)
    q = (np.arange(nx * nz).reshape(nx, nz))
    a, b, c, e = q[:-1, :-1].ravel(), q[1:, :-1].ravel(), q[1:, 1:].ravel(), q[:-1, 1:].ravel()
    k = ok[a] & ok[b] & ok[c] & ok[e]
    a, b, c, e = a[k], b[k], c[k], e[k]
    new = np.cumsum(ok) - 1
    x, a, b, c, e = x[ok], new[a], new[b], new[c], new[e]
    tri = np.concatenate([np.stack([a, c, b], -1), np.stack([a, e, c], -1)])
    n = normals(x, tri)
    if n[:, 1].mean() < 0:
        tri = tri[:, ::-1]
        n = -n
    ln = np.linalg.norm(x[b] - x[a], axis=1) / STEP
    say('늘어남 가운데 %.3f, 가장 큰 %.3f; 가장 낮은 %.3f, 앞뒤 %.2f..%.2f, 옆 %.2f..%.2f' % (np.median(ln), ln.max(), x[:, 1].min(), x[:, 2].min(), x[:, 2].max(), x[:, 0].min(), x[:, 0].max()))
    inside = np.array([look(d, g, lo, *p)[0] for p in x[::7]])
    say('겉 안으로 들어간 점의 몫 %.4f' % (inside < 0.0).mean())
    # 천이 발칸을 다 덮는지: 발칸의 점에서 위로 쏘아 천에 닿는 몫
    s = gun[R.choice(len(gun), 20000)]
    far = rays(x, tri)(s, np.tile([[0, 1.0, 0]], (len(s), 1)))
    say('위가 덮인 몫 %.4f' % (far < 50).mean(), '안 덮인 곳', s[far > 50].mean(0).round(2) if (far > 50).any() else '-')
    # 끈
    parts = []
    cut = section(x, tri, 1, ROPE_Y)
    cut = cut[cut[:, 2] < 1.15]
    lp = hull_loop(cut[:, [0, 2]])
    parts.append(tube(np.stack([lp[:, 0], np.full(len(lp), ROPE_Y) + 0.012 * np.sin(np.arange(len(lp)) * 0.7), lp[:, 1]], -1)))
    cut = section(x, tri, 2, ROPE_Z)
    cut = cut[cut[:, 1] > 0.5]
    lp = hull_loop(cut[:, [0, 1]], 0.035)
    parts.append(tube(np.stack([lp[:, 0], lp[:, 1], np.full(len(lp), ROPE_Z)], -1)))
    say('끈의 고리', [len(p[0]) // 6 for p in parts], '포신의 고리 너비 %.2f 높이 %.2f' % tuple(np.ptp(lp, axis=0)))
    ao = shade(x, tri, x, n)
    P, N, C, T = [x], [n], [np.stack([ao, np.zeros(len(x))], -1)], [tri]
    k = len(x)
    for p, no, t in parts:
        P.append(p)
        N.append(no)
        C.append(np.stack([np.full(len(p), 0.85), np.ones(len(p))], -1))
        T.append(t + k)
        k += len(p)
    P, N, C, T = np.vstack(P).astype(np.float32), np.vstack(N).astype(np.float32), np.vstack(C), np.vstack(T)
    e = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    flip = (e * N[T[:, 0]]).sum(1) > 0       # (Godot의 앞면은 시계 방향)
    T[flip] = T[flip][:, ::-1]
    idx = build.order(T.reshape(-1).astype(np.uint32), len(P))
    at = np.ascontiguousarray(np.hstack([N, C]).astype(np.float32))
    lods = [(err, build.order(build.slim(idx, P, at, [0.02, 0.02, 0.02, 0.03, 0.05], err), len(P))) for err in (0.004, 0.014, 0.045)]
    say('점', len(P), '삼각형', len(idx) // 3, '단계', [len(q) // 3 for _, q in lods], '그늘 %.2f..%.2f 평균 %.2f' % (ao.min(), ao.max(), ao.mean()))
    col = np.zeros((len(P), 4), np.uint8)
    col[:, :2] = np.clip(C * 255 + 0.5, 0, 255)
    col[:, 3] = 255
    with open(sys.argv[2], 'wb') as f:
        f.write(b'TRP1' + struct.pack('<III', len(P), len(idx), len(lods)) + P.tobytes() + N.tobytes() + col.tobytes() + idx.astype(np.int32).tobytes())
        for err, q in lods:
            f.write(struct.pack('<fI', err, len(q)) + q.astype(np.int32).tobytes())
    say('됨')


main()
