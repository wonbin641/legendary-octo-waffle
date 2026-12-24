"""펼친 그림에 굽기: 그늘(AO), 닳기 쉬운 볼록한 모서리까지의 거리, 틈의 그늘. 여럿이 나눠 쓰는 조각의 그늘은 점마다."""
import multiprocessing as mp
import numpy as np
from numba import njit, prange
import mesh
import rig


@njit(cache=True)
def raster(uv, S):
    """픽셀마다 삼각형 번호(없으면 -1)와 무게중심 좌표. uv는 픽셀 단위. 가장자리는 0.8픽셀까지 넓힘."""
    tid = np.full((S, S), -1, np.int32)
    own = np.zeros((S, S), np.uint8)
    bc = np.zeros((S, S, 2), np.float32)
    for t in range(len(uv)):
        ax, ay, bx, by, cx, cy = uv[t, 0, 0], uv[t, 0, 1], uv[t, 1, 0], uv[t, 1, 1], uv[t, 2, 0], uv[t, 2, 1]
        det = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
        if abs(det) < 1e-9:
            continue
        x0, x1 = max(0, int(np.floor(min(ax, bx, cx) - 1))), min(S - 1, int(np.ceil(max(ax, bx, cx) + 1)))
        y0, y1 = max(0, int(np.floor(min(ay, by, cy) - 1))), min(S - 1, int(np.ceil(max(ay, by, cy) + 1)))
        la = np.hypot(cx - bx, cy - by)
        lb = np.hypot(cx - ax, cy - ay)
        lc = np.hypot(bx - ax, by - ay)
        for y in range(y0, y1 + 1):
            py = y + 0.5
            for x in range(x0, x1 + 1):
                px = x + 0.5
                v = ((px - ax) * (cy - ay) - (cx - ax) * (py - ay)) / det
                w = ((bx - ax) * (py - ay) - (px - ax) * (by - ay)) / det
                u = 1 - v - w
                if u >= -1e-5 and v >= -1e-5 and w >= -1e-5:
                    tid[y, x] = t
                    own[y, x] = 1
                    bc[y, x, 0] = v
                    bc[y, x, 1] = w
                elif own[y, x] == 0 and tid[y, x] < 0:
                    ad = abs(det)
                    # 변에서 밖으로 나간 거리(픽셀)
                    e = max(-u * ad / max(la, 1e-9), -v * ad / max(lb, 1e-9), -w * ad / max(lc, 1e-9))
                    if e < 0.8:
                        u, v, w = max(u, 0.0), max(v, 0.0), max(w, 0.0)
                        s = u + v + w
                        tid[y, x] = t
                        bc[y, x, 0] = v / s
                        bc[y, x, 1] = w / s
    return tid, bc


# ---------------------------------------------------------------- 그늘
def _dirs(n, r1, r2):
    """코사인으로 모은 반구 방향. r1, r2로 점마다 돌림. (m, n, 3)"""
    i = np.arange(n)
    u = (((i + 0.5) / n)[None] + r1[:, None]) % 1.0
    b = np.zeros(n)
    k, f = i.copy(), 0.5
    while k.any():
        b += (k & 1) * f
        k >>= 1
        f *= 0.5
    v = (b[None] + r2[:, None]) % 1.0
    r, a = np.sqrt(u), 2 * np.pi * v
    return np.stack([r * np.cos(a), r * np.sin(a), np.sqrt(np.maximum(0, 1 - u))], -1)


def _smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


_S = {}


def _ao_job(a):
    k, p, n, r1, r2, rays = a
    co, tri = _S['co'][k], _S['tri']
    if _S.get('k') != k:
        _S['sc'] = mesh.scene(co, tri)
        _S['k'] = k
    s = _S['sc']
    out = np.empty((len(p), 2), np.float32)
    for i0 in range(0, len(p), 6000):
        P, N = p[i0:i0 + 6000], n[i0:i0 + 6000]
        m = len(P)
        h = np.where(np.abs(N[:, 1:2]) < 0.9, np.array([[0.0, 1, 0]]), np.array([[1.0, 0, 0]]))
        T = np.cross(h, N)
        T /= np.linalg.norm(T, axis=1)[:, None]
        B = np.cross(N, T)
        L = _dirs(rays, r1[i0:i0 + 6000], r2[i0:i0 + 6000])
        d = (L[..., 0:1] * T[:, None] + L[..., 1:2] * B[:, None] + L[..., 2:3] * N[:, None]).reshape(-1, 3)
        o = np.repeat(P + N * 0.0005, rays, 0)
        t = np.asarray(s.run(o.astype(np.float32), d.astype(np.float32), np.full(len(o), 1.5, np.float32), query='DISTANCE'))
        t = np.where((t < 0) | (t > 1.5), 9.0, t)
        far = 1 - _smooth(0.25, 1.4, t)
        with np.errstate(divide='ignore', invalid='ignore'):
            tg = np.where(d[:, 1] < -1e-4, -o[:, 1] / d[:, 1], 9.0)
        far = np.maximum(far, np.where(t < 8, 0, 0.6 * (1 - _smooth(0.05, 1.2, np.maximum(tg, 0)))))
        near = 1 - _smooth(0.004, 0.040, t)
        out[i0:i0 + 6000, 0] = 1 - far.reshape(m, rays).mean(1)
        out[i0:i0 + 6000, 1] = 1 - near.reshape(m, rays).mean(1)
    return out


def ao(cos, tri, pose, p, n, key, rays, procs=4):
    """cos: 자세마다의 모든 점. pose: 점마다의 자세 번호. key: 점마다의 고른 난수 둘."""
    _S.clear()
    _S.update(co=cos, tri=tri)
    out = np.empty((len(p), 2), np.float32)
    jobs, at = [], []
    for k in np.unique(pose):
        ix = np.nonzero(pose == k)[0]
        for c in np.array_split(ix, max(1, len(ix) // 60000)):
            jobs.append((int(k), p[c], n[c], key[c, 0], key[c, 1], rays))
            at.append(c)
    with mp.get_context('fork').Pool(procs) as pool:
        for c, r in zip(at, pool.imap(_ao_job, jobs)):
            out[c] = r
    return out


@njit(parallel=True, cache=True)
def soften(v, tid, pos, nor, R, sig):
    """같은 면에서 가까운 픽셀끼리만 고르게."""
    S = v.shape[0]
    o = v.copy()
    for y in prange(S):
        for x in range(S):
            if tid[y, x] < 0:
                continue
            sw = 0.0
            s0 = 0.0
            s1 = 0.0
            for j in range(max(0, y - R), min(S, y + R + 1)):
                for i in range(max(0, x - R), min(S, x + R + 1)):
                    if tid[j, i] < 0:
                        continue
                    dx, dy, dz = pos[j, i, 0] - pos[y, x, 0], pos[j, i, 1] - pos[y, x, 1], pos[j, i, 2] - pos[y, x, 2]
                    c = nor[j, i, 0] * nor[y, x, 0] + nor[j, i, 1] * nor[y, x, 1] + nor[j, i, 2] * nor[y, x, 2]
                    if c < 0.5:
                        continue
                    w = np.exp(-(dx * dx + dy * dy + dz * dz) / (2 * sig * sig)) * c * c * c * c
                    sw += w
                    s0 += w * v[j, i, 0]
                    s1 += w * v[j, i, 1]
            o[y, x, 0] = s0 / sw
            o[y, x, 1] = s1 / sw
    return o


# ---------------------------------------------------------------- 볼록한 모서리
def edges(co, tri, face_n, piece, smooth):
    """볼록하게 꺾인 모서리들: (끝점 둘, 조각, 세기). 좁은 폭에서 많이 꺾일수록 셉니다."""
    e = np.vstack([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]])
    t = np.tile(np.arange(len(tri)), 3)
    op = np.concatenate([tri[:, 2], tri[:, 0], tri[:, 1]])
    k = np.sort(e, 1)
    o = np.lexsort((k[:, 1], k[:, 0]))
    k, t, op = k[o], t[o], op[o]
    same = (k[1:] == k[:-1]).all(1)
    i = np.nonzero(same)[0]
    a, b = t[i], t[i + 1]
    c = np.clip((face_n[a] * face_n[b]).sum(1), -1, 1)
    ang = np.arccos(c)
    p0, p1 = co[k[i, 0]], co[k[i, 1]]
    # 맞은편 점이 상대 면보다 안쪽이면 볼록
    convex = ((co[op[i + 1]] - p0) * face_n[a]).sum(1) < 1e-7
    d = (p1 - p0) / np.maximum(np.linalg.norm(p1 - p0, axis=1), 1e-9)[:, None]
    def width(q):
        r = q - p0
        return np.linalg.norm(r - d * (r * d).sum(1)[:, None], axis=1)
    w = np.minimum(np.minimum(width(co[op[i]]), width(co[op[i + 1]])), 0.004)
    kap = ang / np.maximum(w, 0.0008)
    s = _smooth(60, 170, kap) * _smooth(0.12, 0.35, ang)
    sm = smooth[piece[a]]
    s = np.where((np.degrees(ang) < sm) & (sm >= 50), s * 0.45, s)
    ok = convex & (s > 0.05)
    return p0[ok], p1[ok], piece[a][ok], s[ok]


def edge_near(p0, p1, pc, st, q, qp, R=0.010, workers=4):
    """점 q마다 가장 가까운 볼록 모서리가 얼마나 가까운지(붙어 있으면 1, R에서 0)."""
    from scipy.spatial import cKDTree
    L = np.linalg.norm(p1 - p0, axis=1)
    n = np.maximum(2, np.ceil(L / 0.0016).astype(int) + 1)
    i = np.repeat(np.arange(len(n)), n)
    j = np.arange(len(i)) - np.repeat(np.cumsum(n) - n, n)
    f = (j / (n[i] - 1))[:, None]
    P = p0[i] * (1 - f) + p1[i] * f
    # 세기가 다른 모서리는 두 무리로 나눠 봄
    out = np.zeros(len(q), np.float32)
    for lo, hi in ((0.05, 0.35), (0.35, 0.7), (0.7, 1.01)):
        m = (st[i] >= lo) & (st[i] < hi)
        if not m.any():
            continue
        T = cKDTree(np.column_stack([P[m], pc[i][m] * 0.5]))
        d, _ = T.query(np.column_stack([q, qp * 0.5]), distance_upper_bound=R, workers=workers)
        v = np.clip(1 - np.where(np.isfinite(d), d, R) / R, 0, 1) * min(1.0, (lo + hi) / 2 * 1.15)
        out = np.maximum(out, v.astype(np.float32))
    return out
