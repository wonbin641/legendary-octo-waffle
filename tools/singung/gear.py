"""두 군인이 걸친 것: 깃, 조끼의 띠와 주머니, 방탄모, 턱끈, 안경, 장갑, 시계, 군화, 무전기, 쌍안경(흰 마스크는 mask.py).

모양은 모두 쉬는 자세의 몸에 맞춰 짓고, 단단한 것은 뼈 하나를 따라, 옷에 붙은 것은 주름 잡힌 옷의 겉을 따라 옮깁니다.
그래서 자세(aim, radio, look)가 달라도 점과 면의 차례가 같습니다."""
import math
import os
import numpy as np
from scipy.ndimage import gaussian_filter1d, maximum_filter1d
from scipy.spatial import cKDTree
import cloth
import flat
import form
import hands
import man
import mask
import poses
import uniform
from cloth import Cloth, vnormals
from kit import *
from poses import unit
from uniform import ramp

rngs = np.random.default_rng(7)
_K = rngs.normal(size=(40, 3))
_K /= np.linalg.norm(_K, axis=1, keepdims=True)
_PH = rngs.uniform(0, 6.283, 40)


def wob(p, wave, seed=0, n=9):
    """매끈한 흔들림(-1..1쯤). wave: 물결의 길이(m)."""
    p = np.asarray(p, float)
    o = np.zeros(p.shape[:-1])
    for i in range(n):
        j = (i * 7 + seed * 11) % 40
        o += np.sin(p @ _K[j] * (6.283 / wave) * (0.7 + 0.6 * ((i * 0.618) % 1)) + _PH[(j + seed) % 40])
    return o / math.sqrt(n) * 0.95


class Cover:
    """재단한 옷(V, F)이 주름 잡힌 뒤의 자리(x). 쉬는 자세의 자리를 주름 위의 자리로 옮김."""

    def __init__(s, V, F, x, W, soft=0):
        s.V, s.F, s.W = V, np.asarray(F), W
        C = Cloth(V, s.F)
        s.edge, s.C = C.edge, C
        s.x = C.smooth(x, soft) if soft else x
        s.n = vnormals(s.x, s.F)
        if soft:
            s.n = C.smooth(s.n, soft)
            s.n /= np.linalg.norm(s.n, axis=1, keepdims=True)
        s.tree = cKDTree(V[s.F].mean(1))
        s.nr = vnormals(V, s.F)

    def bary(s, q, k=12):
        q = np.asarray(q, float).reshape(-1, 3)
        _, I = s.tree.query(q, k=k, workers=4)
        T = s.V[s.F[I]]
        a, b, c = T[:, :, 0], T[:, :, 1], T[:, :, 2]
        p = q[:, None]
        ab, ac, ap = b - a, c - a, p - a
        d00, d01, d11 = (ab * ab).sum(2), (ab * ac).sum(2), (ac * ac).sum(2)
        d20, d21 = (ap * ab).sum(2), (ap * ac).sum(2)
        den = np.maximum(d00 * d11 - d01 * d01, 1e-20)
        v, w = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
        B = np.stack([1 - v - w, v, w], 2)
        out = B.min(2) < 0
        def seg(e0, e1):
            t = np.clip(((p - e0) * (e1 - e0)).sum(2) / np.maximum(((e1 - e0) ** 2).sum(2), 1e-20), 0, 1)
            return t, np.linalg.norm(p - e0 - (e1 - e0) * t[..., None], axis=2)
        t0, r0 = seg(a, b)
        t1, r1 = seg(b, c)
        t2, r2 = seg(c, a)
        z = np.zeros_like(t0)
        S = np.stack([np.stack([1 - t0, t0, z], 2), np.stack([z, 1 - t1, t1], 2), np.stack([t2, z, 1 - t2], 2)], 0)
        j = np.argmin(np.stack([r0, r1, r2], 0), 0)
        Bc = np.take_along_axis(S, j[None, ..., None], 0)[0]
        B = np.where(out[..., None], Bc, B)
        d = np.linalg.norm((T * B[..., None]).sum(2) - p, axis=2)
        i = np.argmin(d, 1)
        r = np.arange(len(q))
        return s.F[I[r, i]], B[r, i]

    def to(s, q, h=0.0, rest=False):
        """-> (주름 위의 자리(겉에서 h만큼 뜸), 바깥쪽, 뼈 무게)."""
        t, b = s.bary(q)
        g = lambda a: (a[t] * b[..., None]).sum(1)
        n = g(s.n)
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        return g(s.x) + n * np.reshape(h, (-1, 1)), n, g(s.W)


class Wrap:
    """몸통을 두른 겉의 (가로로 잰 길이 s, 높이 y) -> 쉬는 자세의 자리. s는 앞 가운데가 0, 왼쪽이 +."""

    def __init__(s, V, F, y0, y1, n=70):
        s.y = np.linspace(y0, y1, n)
        s.a = np.linspace(-np.pi, np.pi, 721)
        s.zc = 0.0
        E = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0)
        A, B = V[E[:, 0]], V[E[:, 1]]
        R = []
        for y in s.y:
            k = (A[:, 1] - y) * (B[:, 1] - y) < 0
            t = ((y - A[k, 1]) / (B[k, 1] - A[k, 1]))[:, None]
            p = A[k] * (1 - t) + B[k] * t
            a, r = np.arctan2(p[:, 0], p[:, 2] - s.zc), np.hypot(p[:, 0], p[:, 2] - s.zc)
            b = np.round((a + np.pi) / (2 * np.pi) * 180).astype(int) % 180
            m = np.zeros(180)
            np.maximum.at(m, b, r)
            j = np.nonzero(m)[0]
            m = np.interp(np.arange(180), np.r_[j - 180, j, j + 180], np.r_[m[j]] .repeat(1).tolist() * 3)
            m = gaussian_filter1d(m, 2.0, mode='wrap')
            R.append(np.interp((s.a + np.pi) / (2 * np.pi) * 180, np.arange(181), np.r_[m, m[0]]))
        s.R = np.array(R)
        x, z = s.R * np.sin(s.a), s.R * np.cos(s.a)
        d = np.hypot(np.diff(x, axis=1), np.diff(z, axis=1))
        S = np.concatenate([np.zeros((n, 1)), np.cumsum(d, 1)], 1)
        s.S = S - S[:, 360:361]

    def at(s, u, y):
        u, y = np.broadcast_arrays(np.asarray(u, float), np.asarray(y, float))
        f = np.clip((y.ravel() - s.y[0]) / (s.y[1] - s.y[0]), 0, len(s.y) - 1.001)
        i, t = f.astype(int), f - f.astype(int)
        o = np.zeros((u.size, 3))
        U = u.ravel()
        for l in np.unique(np.r_[i, i + 1]):
            for off, w in ((0, 1 - t), (1, t)):
                k = i + off == l
                if k.any():
                    lo, hi = s.S[l, 0], s.S[l, -1]        # 등 가운데를 넘으면 반대쪽으로 이어짐
                    a = np.interp(lo + (U[k] - lo) % (hi - lo), s.S[l], s.a)
                    r = np.interp(a, s.a, s.R[l])
                    o[k] += w[k, None] * np.stack([r * np.sin(a), np.zeros(k.sum()), s.zc + r * np.cos(a)], 1)
        o[:, 1] = y.ravel()
        return o

    def half(s, y):
        """그 높이의 반 둘레."""
        i = int(np.argmin(np.abs(s.y - y)))
        return float(s.S[i, -1])


class Dress:
    def __init__(s, name, who=None):
        s.name = name
        s.who = who or ('gunner' if name == 'aim' else 'helper')
        s.ps, s.G = hands.load(name)
        s.m = s.ps.m
        s.L = uniform.Land(s.m)
        s.k = s.L.k
        s.items = []
        nb = len(s.m.B)
        s.nb = nb
        s.V = s.m.V[:man.NB]
        s.X = s.m.X[:man.NB]
        s.bodyF = man.read()[2][man.read()[4]['body']]
        s.cov = {}
        for n in ('trousers', 'jacket', 'vest'):
            c = np.load(uniform.file(s.who, n + '_cut'))
            x = np.load(uniform.file(name, n))['x']
            s.cov[n] = Cover(c['V'], c['F'], x, c['W'], 3 if n == 'vest' else 0)
        s.cov['soft'] = Cover(s.cov['vest'].V, s.cov['vest'].F, s.cov['vest'].x, s.cov['vest'].W, 14)
        s.eye = (s.m.H[s.m.i['eye.L']] + s.m.H[s.m.i['eye.R']]) / 2
        s.face = Cover(s.V, cloth.tris(s.bodyF), s.V, s.X)          # (쉬는 자세의 살갗)

    # ------------------------------------------------------------ 담기
    def put(s, co, F, mat, W, smooth=40, tag='', share=None, uvc=None):
        """uvc: 면마다의 펼친 자리(m)들. 없으면(또는 그 면이 None이면) 그림 없이 점마다의 그늘만."""
        s.items.append(dict(p=Piece(co, F, smooth), mat=mat, W=np.asarray(W, np.float32), bone='base', share=share, tag=tag, uv=None, uvc=uvc))

    def cloth(s, n):
        """재단한 옷: 이음매를 따라 나눠 펼친 자리와 함께."""
        c, f = s.cov[n], uniform.file(s.who, n + '_flat')
        if not os.path.exists(f) or os.path.getmtime(f) < os.path.getmtime(uniform.file(s.who, n + '_cut')):
            sp, glue = seams(s, n)
            uv, g = flat.sheet(sp.V, sp.F, sp.lab, sp.V[:, 1], print, glue)
            M = sp.M.tocoo()
            np.savez(f, F=sp.F, uv=uv, r=M.row, c=M.col, d=M.data, n=len(sp.V))
        z = np.load(f)
        from scipy.sparse import coo_matrix
        M = coo_matrix((z['d'], (z['r'], z['c'])), (int(z['n']), len(c.V))).tocsr()
        s.put(M @ c.x, z['F'].tolist(), 'camo', M @ c.W, 75, n, uvc=z['uv'])

    def one(s, b, n):
        W = np.zeros((n, s.nb), np.float32)
        W[:, s.m.i[b]] = 1
        return W

    def rigid(s, p, b, mat, tag='', share=None):
        """쉬는 자세에서 지은 단단한 조각을 뼈 b에."""
        M = s.G[s.m.i[b]]
        s.put(p.co @ M[:3, :3].T + M[:3, 3], p.faces, mat, s.one(b, len(p.co)), p.smooth, tag, share, getattr(p, 'uvc', None))

    def skin(s, p, mat, W, tag=''):
        s.put(s.m.skin(s.G, p.co, W), p.faces, mat, W, p.smooth, tag, uvc=getattr(p, 'uvc', None))

    def on(s, cov, p, rest, h, mat, tag=''):
        """옷의 겉에 붙는 조각: 점마다의 쉬는 자리(rest)와 뜬 높이(h)."""
        x, n, W = s.cov[cov].to(rest, h)
        s.put(x, p.faces, mat, W, p.smooth, tag, uvc=getattr(p, 'uvc', None))

    # ------------------------------------------------------------ 조끼 위
    def lay(s, p, u0, y0, mat, lift=0.0, tag='', cov='soft', tilt=0.0):
        """평평하게 지은 조각(x 가로, y 세로, z 밖)을 조끼의 (u0, y0)에 휘어 붙임."""
        c, t = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
        x, y = p.co[:, 0] * c - p.co[:, 1] * t, p.co[:, 0] * t + p.co[:, 1] * c
        s.on(cov, p, s.wrap.at(u0 + x, y0 + y), p.co[:, 2] + lift, mat, tag)

    def strip(s, pts, w, mat, lift=0.0015, t=0.0016, cov='soft', tag='web', wave=0.0, step=0.010, arch=0.0):
        """겉을 따라가는 납작한 띠. pts: (s, y) 점들."""
        P = spline(np.c_[np.array(pts, float), np.zeros(len(pts))], step)[:, :2]
        d = np.gradient(P, axis=0)
        d /= np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9)
        q = np.stack([-d[:, 1], d[:, 0]], 1)
        prof = [(-.5, 0.0), (-.5, .8), (-.47, 1.0), (-.17, 1.06), (.17, 1.06), (.47, 1.0), (.5, .8), (.5, 0.0)]
        co, F, m = [], [], len(prof)
        L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]
        for i in range(len(P)):
            for a, b in prof:
                co.append((*(P[i] + q[i] * a * w), b * t + (wave * (0.5 - 0.5 * math.cos(L[i] / 0.038 * 6.283)) if b > 0.5 else 0) + arch * math.sin(math.pi * L[i] / L[-1]) ** 0.7))
        for i in range(len(P) - 1):
            for j in range(m - 1):
                F.append((i * m + j, i * m + j + 1, i * m + m + j + 1, i * m + m + j))
        F += [tuple(range(m))[::-1], tuple(range((len(P) - 1) * m, len(P) * m))]
        co = np.array(co)
        p = grided(Piece(co, F, 35), m)
        s.on(cov, p, s.wrap.at(co[:, 0], co[:, 1]), co[:, 2] + lift, mat, tag)

    def hem(s, cov, w, mat, t=0.0022, keep=None, back=0.004, tag='hem'):
        """옷 가장자리를 감싼 띠: 가장자리의 고리마다 단면을 밀어 감."""
        c = s.cov[cov]
        for loop in loops(c.F):
            if keep is not None and not keep(c.V[loop]).mean() > 0.5:
                continue
            x = c.x[loop]
            for _ in range(3):
                x = x * 0.5 + (np.roll(x, 1, 0) + np.roll(x, -1, 0)) * 0.25
            n = c.n[loop]
            n = n + np.roll(n, 1, 0) + np.roll(n, -1, 0)
            n /= np.linalg.norm(n, axis=1, keepdims=True)
            d = np.roll(x, -1, 0) - np.roll(x, 1, 0)
            d /= np.linalg.norm(d, axis=1, keepdims=True)
            q = np.cross(n, d)                # 옷의 안쪽을 봄
            q /= np.linalg.norm(q, axis=1, keepdims=True)
            sect = [(back, -t), (-0.6 * t, -t), (-1.2 * t, -t * 0.3), (-1.2 * t, t * 0.6), (-0.4 * t, t * 1.2), (w * 0.12, t * 1.35), (w * 0.88, t * 1.3), (w, t * 0.9), (w, 0.0)]
            m, N = len(sect), len(loop)
            co = np.concatenate([x + q * a + n * b for a, b in sect]).reshape(m, N, 3).transpose(1, 0, 2).reshape(-1, 3)
            F = [(i * m + j, i * m + j + 1, ((i + 1) % N) * m + j + 1, ((i + 1) % N) * m + j) for i in range(N) for j in range(m - 1)]
            s.put(co, F, mat, np.repeat(c.W[loop], m, 0), 50, tag, uvc=flat.grid(Piece(co, F), m))


def grided(p, m, **k):
    p.uvc = flat.grid(p, m, **k)
    return p


def softly(p):
    p.uvc = flat.soft(p)
    return p


def sleeve(L, e):
    """팔의 축에서 잰 (따라간 길이, 앞뒤, 위아래, 거리)를 내는 함수."""
    a, b, w = L.sho[e], L.elb[e], L.wri[e]
    d0, d1 = unit(b - a), unit(w - b)
    def f(p):
        t0, t1 = (p - a) @ d0, (p - b) @ d1
        m = ramp(t1, -0.04, 0.04)[:, None]
        q = (p - a - np.outer(t0, d0)) * (1 - m) + (p - b - np.outer(t1, d1)) * m
        d = d0 * (1 - m) + d1 * m
        u = np.array([0, 1.0, 0]) - d * d[:, 1:2]
        u /= np.linalg.norm(u, axis=1, keepdims=True)
        v = np.cross(d, u)
        return t0, (q * v).sum(1), (q * u).sum(1), np.linalg.norm(q, axis=1)
    return f


def seams(D, n):
    """옷의 이음매: (나눈 면, 붙여 둘 곳)."""
    c, L, k = D.cov[n], D.L, D.k
    s = flat.Split(c.V, c.F)
    if n == 'jacket':
        labs = [0]
        T = {e: sleeve(L, e) for e in ('.L', '.R')}
        for e, sx in (('.L', 1), ('.R', -1)):
            def hole(p):
                t, _, _, r = T[e](p)
                return np.where(p[:, 0] * sx > 0.05, np.minimum(t - 0.022, 0.5 * (0.118 * k - r)), -0.05)
            s.by(hole, [0])
            labs.append(s.lab.max())
        for e, l in zip(('.L', '.R'), labs[1:]):
            s.by(lambda p: T[e](p)[1], [l])
        s.by(lambda p: p[:, 2] + 0.004, [0])   # 옆선과 어깨선
        s.by(lambda p: p[:, 0] - 0.002, [s.lab.max()])
        def glue(p):                           # 소매는 밑에서만 갈림
            o = np.zeros(len(p), bool)
            for e, sx in (('.L', 1), ('.R', -1)):
                t, _, u, r = T[e](p)
                o |= (p[:, 0] * sx > 0.05) & (np.minimum(t - 0.026, 0.5 * (0.114 * k - r)) > 0) & (u > 0)
            return o
        return s, glue
    if n == 'trousers':
        s.by(lambda p: p[:, 0])
        y = np.array([L.ank['.L'][1], L.knee['.L'][1], L.hip['.L'][1], 1.2])
        z = np.array([L.ank['.L'][2], L.knee['.L'][2], L.hip['.L'][2], 0.0]) - 0.006
        s.by(lambda p: p[:, 2] - np.interp(p[:, 1], y, z))
        return s, None
    s.by(lambda p: p[:, 2] + 0.010)
    s.by(lambda p: p[:, 0], [s.lab.max()])
    return s, None


def loops(F):
    """가장자리의 고리들(점 번호, 면이 도는 차례)."""
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    S = set(map(tuple, e.tolist()))
    nx = {a: b for a, b in S if (b, a) not in S}
    out = []
    while nx:
        a = next(iter(nx))
        r = []
        while a in nx:
            r.append(a)
            a = nx.pop(a)
        if len(r) > 8:
            out.append(np.array(r))
    return out


# ================================================================ 천 주머니
def pillow(w, h, d, nx=22, ny=22, p=5.0, bulge=0.35, seed=1, crease=0.0016, floor=0.0):
    """통통한 천 주머니: 앞은 부풀고 옆은 곧음. 밑(z=0)은 열림."""
    gx = np.sin(np.linspace(-1, 1, nx + 1) * np.pi / 2 * 0.98) / math.sin(np.pi / 2 * 0.98)
    gy = np.sin(np.linspace(-1, 1, ny + 1) * np.pi / 2 * 0.98) / math.sin(np.pi / 2 * 0.98)
    X, Y = np.meshgrid(gx, gy, indexing='ij')
    r = (np.abs(X) ** p + np.abs(Y) ** p) ** (1 / p)
    m = np.maximum(np.maximum(np.abs(X), np.abs(Y)), 1e-9)
    k = m / np.maximum(r, 1e-9)               # 네모를 둥근 네모로
    U, V = X * k, Y * k
    z = d * (1 - np.clip(m, 0, 1) ** (2 + 6 * (1 - bulge))) ** 0.42
    co = np.stack([U * w / 2, V * h / 2, z + floor], -1).reshape(-1, 3)
    co[:, 2] += wob(co * [1, 1, 0], 0.045, seed) * crease * np.clip(z.ravel() / d, 0, 1) * 1.4 + wob(co * [1, 1, 0], 0.02, seed + 3) * crease * 0.5 * np.clip(z.ravel() / d, 0, 1)
    co[:, 0] += wob(co, 0.05, seed + 5) * 0.0012
    co[:, 1] += wob(co, 0.05, seed + 6) * 0.0012
    F = [((i * (ny + 1) + j), ((i + 1) * (ny + 1) + j), ((i + 1) * (ny + 1) + j + 1), (i * (ny + 1) + j + 1)) for i in range(nx) for j in range(ny)]
    return softly(Piece(co, F, 60))


def flapped(D, u, y, w, h, d, cover=0.45, round_=0.5, trim='web', mat='camo', snap=True, seed=1, strap=False, tilt=0.0):
    """덮개 달린 주머니를 조끼의 (u, y)에: 몸통, 둥근 덮개, 덮개 가장자리의 띠, 똑딱이."""
    D.lay(pillow(w, h, d, seed=seed), u, y, mat, 0.0005, 'pouch', tilt=tilt)
    fh = h * cover
    W, T = w * 1.04, h / 2 + 0.006
    n = 28
    def edge(a):                               # 덮개의 아랫선(a: -1..1)
        return T - fh - 0.012 + (abs(a) ** 2.6) * fh * round_
    def zed(x, yy):                            # 덮개는 주머니 겉을 덮음
        q = np.clip(np.maximum(np.abs(x) / (w / 2), np.abs(yy) / (h / 2)), 0, 1)
        z = d * (1 - np.clip(q, 0, 0.985) ** 5.5) ** 0.42
        return z * ramp(T - yy, -0.002, 0.012) + 0.0022 + 0.0016 * ramp(T - yy, fh * 0.6, fh * 1.1)
    gx = np.linspace(-1, 1, n + 1)
    rows = np.linspace(0, 1, 12)
    co = []
    for a in gx:
        for r in rows:
            yy = T + (edge(a) - T) * r
            x = a * W / 2 * (1 - 0.02 * r)
            co.append((x, yy, zed(x * 0.96, min(yy, h / 2 * 0.97)) + 0.0010 * wob(np.array([x, yy, 0.0]), 0.05, seed + 9)))
    m = len(rows)
    F = [(i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j) for i in range(n) for j in range(m - 1)]
    co = np.array(co)
    p = softly(Piece(co, F, 60))
    D.lay(p, u, y, mat, 0.0006, 'flap', tilt=tilt)
    # 덮개의 두께와 테두리 띠
    b = np.array([co[i * m + m - 1] for i in range(n + 1)])
    side = lambda i: np.array([co[i * m + j] for j in range(m)])
    path = np.vstack([side(0)[::1], b[1:-1], side(n)[::-1]])
    path = path[np.r_[True, np.linalg.norm(np.diff(path, axis=0), axis=1) > 1e-5]]
    t = sweep(path + [0, 0, 0.0002], [(-0.0060, 0.0014), (-0.0056, 0.0022), (0.0014, 0.0022), (0.0024, 0.0008), (0.0024, -0.0016), (0.0010, -0.0024)], up=(0, 0, 1), smooth=50)
    grided(t, 6)
    D.lay(t, u, y, trim, 0.0008, 'trim', tilt=tilt)
    if snap:
        c = np.array([0.0, edge(0) + 0.015])
        s_ = lathe([(0, 0.0030), (0.0035, 0.0030), (0.0060, 0.0018), (0.0068, 0.0004), (0.0068, -0.001)], 18, 'z').at(c[0], c[1], float(zed(np.array(0.0), c[1])) + 0.0012)
        D.lay(s_, u, y, 'snap', 0.0006, 'snap', tilt=tilt)
    if strap:
        z0 = float(zed(np.array(0.0), edge(0) + 0.02))
        for sx in (-1, 1):
            x = sx * w * 0.27
            pp = [(x, T - 0.004, 0.0045), (x, T - 0.030, float(zed(np.array(x), T - 0.030)) + 0.002), (x, 0.0, float(zed(np.array(x), 0.0)) + 0.002), (x, -h * 0.34, d * 0.96 + 0.002)]
            D.lay(grided(sweep(spline(pp, 0.008), rrect(0.0200, 0.0018, 0.0006, 2), up=(0, 0, 1), smooth=40), len(rrect(0.0200, 0.0018, 0.0006, 2))), u, y, trim, 0.0008, 'strap', tilt=tilt)
            D.lay(buckle().at(x, -h * 0.10, d + 0.0045), u, y, 'plastic', 0.0008, 'buckle', tilt=tilt)


def buckle():
    """옆으로 누르는 플라스틱 죔쇠."""
    a = prism(round2([(-0.0125, -0.016), (0.0125, -0.016), (0.0135, 0.004), (0.0100, 0.016), (-0.0100, 0.016), (-0.0135, 0.004)], 0.003), 0.0060, [slot2(0.012, 0.004, 0.0, 0.0105)], b=0.0012, axis='z')
    b = box(0.0150, 0.0100, 0.0074, 0.0012).at(0, -0.006, 0)
    return a + b


# ================================================================ 저마다
def collar(D):
    """세웠다가 접힌 깃: 뒤는 목을 두르고 앞은 벌어져 뾰족함."""
    L, k = D.L, D.k
    c = D.cov['jacket']
    ring = [l for l in loops(c.F) if (c.V[l][:, 1] > 1.40 * k).any() and (np.abs(c.V[l][:, 0]) < 0.14).all()][0]
    P = c.V[ring]
    ctr = np.array([0, 0, L.neck[2] + 0.004])
    a = np.arctan2(P[:, 0], P[:, 2] - ctr[2])
    k_ = np.abs(a) > 0.36                     # V자로 벌어진 앞은 뺌
    o = np.argsort(a[k_])
    A, Q = a[k_][o], P[k_][o]
    n, m = 64, 0
    ang = np.concatenate([np.linspace(0.40, np.pi, n // 2 + 1), np.linspace(-np.pi, -0.40, n // 2 + 1)[1:]])
    A3, Q3 = np.r_[A - 2 * np.pi, A, A + 2 * np.pi], np.r_[Q, Q, Q]
    base = np.stack([np.interp(ang, A3, Q3[:, j]) for j in range(3)], 1)
    for _ in range(4):
        base[1:-1] = base[1:-1] * 0.5 + (base[:-2] + base[2:]) * 0.25
    out = base - ctr * [1, 0, 1]
    out[:, 1] = 0
    out /= np.linalg.norm(out, axis=1, keepdims=True)
    f = 1 - np.abs(np.linspace(-1, 1, len(ang)))         # 0 앞끝, 1 뒤 가운데
    b = ramp(f, 0.0, 0.5)
    up = unit([0, 1.0, 0.16])
    rows = []
    stand = 0.030 + 0.004 * b
    for t, (hh, oo) in enumerate(((-0.010, -0.002), (0.004, -0.0015), (0.55, -0.0035), (0.92, -0.004), (1.0, -0.0015), (1.0, 0.0030), (0.93, 0.0070))):
        h = hh if t < 2 else hh * stand
        rows.append(base + up * np.reshape(h, (-1, 1)) + out * (oo + 0.002))
    top = rows[-1]
    leaf = 0.046 + 0.017 * (1 - ramp(f, 0.0, 0.35))       # 앞으로 갈수록 긴 깃
    fwd = np.gradient(base, axis=0)
    fwd /= np.linalg.norm(fwd, axis=1, keepdims=True)
    sgn = np.sign(np.linspace(1, -1, len(ang)))[:, None]
    tip = (1 - ramp(f, 0.0, 0.30))[:, None]
    for t, u in enumerate((0.18, 0.40, 0.65, 0.88, 1.0)):
        fall = top - up * np.reshape(leaf * u, (-1, 1)) + out * (0.004 + 0.016 * u * (1 - 0.25 * u))
        fall = fall - fwd * sgn * tip * 0.018 * u
        rows.append(fall)
    back = [r - out * 0.0022 + up * 0.0006 for r in rows[:6:-1]]           # 두께: 깃의 안쪽 면
    rows = rows + [rows[-1] - up * 0.0012 - out * 0.0010] + back
    N = len(ang)
    co = np.stack(rows, 1).reshape(-1, 3)
    M = len(rows)
    co += np.stack([wob(co, 0.07, 3), wob(co, 0.06, 4), wob(co, 0.07, 5)], 1) * 0.0011
    F = [(i * M + j, i * M + j + 1, (i + 1) * M + j + 1, (i + 1) * M + j) for i in range(N - 1) for j in range(M - 1)]
    F = [q[::-1] for q in F]
    F += [tuple(range(M)), tuple(range((N - 1) * M, N * M))[::-1]]
    # 뼈 무게: 깃 밑의 웃옷에서
    _, _, W = c.to(np.repeat(base, M, 0))
    D.skin(grided(Piece(co, F, 50), M, rcut=0.7), 'camo', W, 'collar')
    # 속에 받쳐 입은 짙은 셔츠의 목
    r = []
    aa = np.linspace(-np.pi, np.pi, 97)[:-1]
    Vn = D.V[(D.V[:, 1] > L.neck[1] - 0.09) & (D.V[:, 1] < L.neck[1] + 0.09) & (np.abs(D.V[:, 0]) < 0.13)]
    for dy, e in ((-0.075, 0.004), (-0.058, 0.004), (-0.042, 0.0038), (-0.026, 0.0035), (-0.012, 0.0032), (0.002, 0.0030), (0.008, 0.0026), (0.0095, 0.0012), (0.004, 0.0004)):
        cc = L.neck + np.array([0, dy, 0.012 + dy * 0.1])
        nn = unit([0, 1, 0.40])
        d = (Vn - cc) @ nn
        q = Vn[np.abs(d) < 0.012] - cc
        an, ra = np.arctan2(q[:, 0], q[:, 2]), np.linalg.norm(q, axis=1)
        o = np.argsort(an)
        rr = np.interp(aa, np.r_[an[o] - 2 * np.pi, an[o], an[o] + 2 * np.pi], np.r_[ra[o]].tolist() * 3)
        rr = gaussian_filter1d(rr, 2, mode='wrap')
        dr = np.stack([np.sin(aa), np.zeros(len(aa)), np.cos(aa)], 1)
        dr -= nn * (dr @ nn)[:, None]
        dr /= np.linalg.norm(dr, axis=1, keepdims=True)
        q = cc + dr * (rr + e)[:, None]
        if dy < 0:                           # (앞섶이 벌어진 V자에서만 겉으로 나오고, 웃옷이 덮은 데서는 살 밑으로 물러남)
            w = np.maximum(0.30 * (q[:, 1] - 1.375 * k), 0) + 0.006
            hid = 1 - (1 - ramp(np.abs(q[:, 0]), w, w + 0.012)) * (q[:, 2] > L.neck[2] + 0.02) * ramp(q[:, 1], 1.358 * k, 1.372 * k)
            q = q - dr * (hid * (e + np.interp(-dy, [0.012, 0.026, 0.042, 0.058], [0.0035, 0.008, 0.015, 0.022])))[:, None]        # (가슴은 비스듬해서 아래로 갈수록 더 깊이)
        r.append(q)
    p = grided(loft(r, caps=False, smooth=60), len(aa), ccut=0.7)
    d_, i = cKDTree(D.V).query(p.co, k=4)
    D.skin(p, 'shirt', D.X[i].mean(1), 'shirt')


def helmet(D):
    """방탄모와 얼룩무늬 덮개, 두른 띠, 안쪽의 띠와 턱끈. 머리뼈를 따름."""
    e, V = D.eye, D.V
    tilt = -9.0 if D.who == 'gunner' else 2.0  # 사수는 접안부에 걸리지 않게 뒤로 젖혀 씀
    yc = e[1] + 0.028
    zc = 0.043 * D.k
    a, bf, bb, c = 0.1085, 0.1300, 0.1370, V[:, 1].max() - yc + 0.027
    def rim(t):                                # t: 앞이 0, 왼쪽 90도
        d = np.degrees(np.abs((t + np.pi) % (2 * np.pi) - np.pi))
        return np.interp(d, [0, 30, 48, 62, 78, 100, 125, 150, 180], [0.0165, 0.0150, 0.0060, -0.0230, -0.0520, -0.0560, -0.0470, -0.0400, -0.0400]) - 0.0
    def surf(t, f, grow=0.0):                  # f: 0 꼭대기, 1 가장자리
        yr = rim(t)
        ph0 = np.arcsin(np.clip(yr / c, -0.8, 0.8))
        ph = np.pi / 2 + (ph0 - np.pi / 2) * f
        z = np.cos(t)
        b = np.where(z > 0, bf, bb)
        q = np.maximum(np.cos(ph), 0) ** 0.93
        y = np.sin(ph) * c
        fl = np.clip((0.030 - y) / 0.085, 0, 1) ** 1.6
        side = np.abs(np.sin(t))
        out = 1 + fl * (0.085 * side + 0.09 * (z < 0) * np.abs(z) + 0.02) + 0.085 * (z > 0.35) * np.clip((z - 0.35) / 0.65, 0, 1) ** 1.2 * np.clip((f - 0.80) / 0.20, 0, 1) ** 1.8
        x, zz = np.sin(t) * a * q * out, z * b * q * out
        n = np.stack([x / a ** 2, y / c ** 2, zz / b ** 2], -1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True)
        return np.stack([x, y, zz], -1) + n * np.reshape(grow, (-1, 1) if np.ndim(grow) else (1,)), n
    H = rot('x', tilt)
    place = lambda p: (p @ H.T) + np.array([0, yc + (0.004 if D.who == 'gunner' else 0.0), zc])
    nt, nf = 128, 44
    T, Fv = np.meshgrid(np.linspace(-np.pi, np.pi, nt + 1)[:-1], np.linspace(0.012, 1.0, nf), indexing='ij')
    P, N = surf(T.ravel(), Fv.ravel())
    f = Fv.ravel()
    t = T.ravel()
    # 덮개의 주름: 가장자리로 갈수록 세로로 모임, 띠 자리에서 눌림
    pleat = np.sin(t * 17 + 1.3 * np.sin(t * 3)) * 0.5 + np.sin(t * 29 + 0.7) * 0.35
    w_ = 0.0010 * wob(P, 0.055, 2) + 0.0006 * wob(P, 0.024, 6) + 0.0011 * pleat * np.clip((f - 0.70) / 0.3, 0, 1) ** 1.3
    band = np.exp(-((f - 0.745) / 0.045) ** 4)
    P = P + N * (0.0024 + w_ * (1 - 0.8 * band) - 0.0008 * band)[:, None]
    co = [np.array([[0, c + 0.0026, 0.0]]), P]
    # 가장자리에서 안으로 말려 들어감
    k = nf
    tt = np.linspace(-np.pi, np.pi, nt + 1)[:-1]
    E, En = surf(tt, np.ones(nt))
    inw = np.stack([-np.sin(tt), np.zeros(nt), -np.cos(tt)], 1)
    for dy, di, wv in ((-0.0035, 0.0010, 1), (-0.0050, 0.0050, 1), (-0.0020, 0.0095, 0.8), (0.0090, 0.0110, 0.5), (0.0330, 0.0120, 0.0)):
        co.append(E + inw * di + [0, dy, 0] + inw * (0.0012 * np.sin(tt * 23) * wv)[:, None])
    F = [(0, 1 + ((i + 1) % nt) * nf, 1 + i * nf) for i in range(nt)]
    at = lambda i, j: 1 + (i % nt) * nf + j if j < nf else 1 + nt * nf + (j - nf) * nt + (i % nt)
    F += [(at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1)) for i in range(nt) for j in range(nf + 4)]
    rim_ = np.array([len(q) == 4 and min(q) > 0 and (q[2] > nt * nf) for q in F])
    p = Piece(place(np.vstack(co)), [q[::-1] for q in F], 70)
    if signed(p) < 0:
        p.faces = [q[::-1] for q in p.faces]
    T3 = np.array([(q[0], q[i], q[i + 1]) for q in p.faces for i in range(1, len(q) - 1)])
    sp = flat.Split(p.co, T3)                 # 덮개는 가운데 폭과 두 옆폭으로 재단
    sp.lab = np.concatenate([[int(r)] * (len(q) - 2) for r, q in zip(rim_, p.faces)])
    sp.by(lambda q: np.abs(q[:, 0]) - 0.050, [0, 1])
    uv, _ = flat.sheet(sp.V, sp.F, sp.lab, sp.V[:, 1])
    p = Piece(sp.V, sp.F.tolist(), 70)
    p.uvc = uv
    D.rigid(p, 'head', 'camo', 'helmet')
    # 두른 띠
    rows = []
    for ff, g in ((0.705, 0.0022), (0.708, 0.0042), (0.725, 0.0050), (0.765, 0.0050), (0.782, 0.0042), (0.785, 0.0022)):
        q, _ = surf(tt, np.full(nt, ff), g)
        rows.append(place(q))
    D.rigid(grided(loft(rows, caps=False, smooth=40), nt), 'head', 'webcamo', 'band')
    # 앞의 작은 파란 표
    q0, n0 = surf(np.array([0.10]), np.array([0.60]), 0.0036)
    x_ = unit(np.cross([0, 1, 0], n0[0]))
    y_ = np.cross(n0[0], x_)
    s_ = prism(rrect(0.022, 0.0105, 0.0010, 3), 0.0016, b=0.0004, axis='z').mat3(np.stack([x_, y_, n0[0]], 1) @ rot('z', 8)).at(*q0[0])
    s_.co = place(s_.co)
    D.rigid(s_, 'head', 'blue', 'mark')
    # 안쪽: 껍데기의 속(어두움)
    rows = []
    for ff, g in ((1.0, -0.0100), (0.86, -0.0085), (0.62, -0.0080), (0.35, -0.0080), (0.08, -0.0080)):
        q, _ = surf(tt, np.full(nt, ff), g)
        rows.append(place(q))
    p = loft(rows[::-1], caps=False, smooth=60)
    p.faces = [q[::-1] for q in p.faces]
    if ((np.cross(p.co[p.faces[0][1]] - p.co[p.faces[0][0]], p.co[p.faces[0][2]] - p.co[p.faces[0][0]])) @ (p.co[p.faces[0][0]] - np.array([0, yc, zc]))) > 0:
        p.faces = [q[::-1] for q in p.faces]
    D.rigid(p, 'head', 'lining', 'inside')
    # 이마의 띠(땀받이)
    rows = []
    for dy, g in ((0.062, 0.0045), (0.060, 0.0060), (0.036, 0.0055), (0.034, 0.0038)):
        hd = V[(np.abs(V[:, 1] - e[1] - 0.045) < 0.012)]
        an, ra = np.arctan2(hd[:, 0], hd[:, 2] - zc), np.hypot(hd[:, 0], hd[:, 2] - zc)
        o = np.argsort(an)
        rr = gaussian_filter1d(np.interp(tt, np.r_[an[o] - 2 * np.pi, an[o], an[o] + 2 * np.pi], ra[o].tolist() * 3), 3, mode='wrap') + g
        rows.append(np.stack([np.sin(tt) * rr, np.full(nt, e[1] + dy), zc + np.cos(tt) * rr], 1))
    D.rigid(loft(rows[::-1], caps=False, smooth=50), 'head', 'lining', 'sweat')
    # 턱끈: 양쪽 귀 앞에서 턱 밑으로(한 줄), 귀 뒤에서 그 줄로(양쪽에 하나씩). 마스크가 있는 곳은 그 위로
    head = D.face
    g = lambda q, sx: np.array([[sx * x, e[1] + y, z] for x, y, z in q])
    f_ = [(0.088, 0.000, 0.060), (0.080, -0.030, 0.066), (0.070, -0.060, 0.076), (0.056, -0.090, 0.092), (0.034, -0.116, 0.112), (0.012, -0.128, 0.124), (0.0, -0.130, 0.126)]
    r_ = [(0.092, -0.012, -0.020), (0.082, -0.040, 0.006), (0.074, -0.060, 0.040), (0.069, -0.064, 0.074)]
    for path, w, both in ((np.vstack([g(f_, 1), g(f_[-2::-1], -1)]), 0.0185, True), (g(r_, 1), 0.0170, False), (g(r_, -1), 0.0170, False)):
        P = spline(path, 0.006)
        t_, b_ = head.bary(P)
        q = (D.V[t_] * b_[..., None]).sum(1)
        n = (head.nr[t_] * b_[..., None]).sum(1)
        n /= np.linalg.norm(n, axis=1, keepdims=True)
        q = q + n * (0.0026 + gaussian_filter1d(maximum_filter1d(mask.over(D, q, n), 3), 1.5, mode='nearest'))[:, None]
        u = np.linspace(0, 1, len(q))
        keep = (np.minimum(u, 1 - u) * 2 if both else u) < 0.12     # 위쪽은 방탄모 속으로
        q = np.where(keep[:, None], P, q)
        for j in range(3):
            q[:, j] = gaussian_filter1d(q[:, j], 1.6, mode='nearest')
            n[:, j] = gaussian_filter1d(n[:, j], 2.5, mode='nearest')
        D.skin(ribbon(q, n, w, 0.0016), 'strap', np.repeat(mask.follow(D, P), 6, 0), 'chin')
    for sx in (1, -1):
        # 귀 밑의 천 조각과 놋쇠 똑딱이
        i = np.array([[sx * 0.0745, e[1] - 0.056, 0.060]])
        t_, b_ = head.bary(i)
        q, n = (D.V[t_[0]] * b_[0][:, None]).sum(0), unit((head.nr[t_[0]] * b_[0][:, None]).sum(0))
        u = unit(np.array([0, 1.0, -0.25]) - n * (np.array([0, 1.0, -0.25]) @ n))
        R = np.stack([np.cross(u, n), u, n], 1)
        D.rigid(prism(rrect(0.030, 0.044, 0.004, 3), 0.0026, b=0.0007, axis='z').mat3(R).at(*(q + n * 0.0052)), 'head', 'strap', 'earpad')
        D.rigid(lathe([(0, 0.0030), (0.0030, 0.0030), (0.0055, 0.0020), (0.0064, 0.0004), (0.0064, -0.001)], 20, 'z').mat3(R).at(*(q + n * 0.0066 + u * -0.006)), 'head', 'brass', 'snap')


def signed(p):
    c = p.co
    o = 0.0
    for f in p.faces:
        for i in range(1, len(f) - 1):
            o += np.dot(c[f[0]], np.cross(c[f[i]], c[f[i + 1]]))
    return o


def ribbon(q, n, w, t, W=None):
    """길 q를 따라 놓인 납작한 띠. n: 바깥쪽."""
    q = np.asarray(q, float)
    d = np.gradient(q, axis=0)
    d /= np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9)
    n = n - d * (n * d).sum(1, keepdims=True)
    n /= np.linalg.norm(n, axis=1, keepdims=True)
    s = np.cross(d, n)
    sec = [(-.5, -.5), (.5, -.5), (.5, .25), (.45, .5), (-.45, .5), (-.5, .25)]
    m = len(sec)
    co = np.stack([q + s * a * w + n * b * t for a, b in sec], 1).reshape(-1, 3)
    F = [(i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j) for i in range(len(q) - 1) for j in range(m)]
    F += [tuple(range(m))[::-1], tuple(range((len(q) - 1) * m, len(q) * m))]
    return grided(Piece(co, F, 40), m)


def glasses(D):
    e = D.eye
    ex = float(D.m.H[D.m.i['eye.L']][0])
    z = e[2] + 0.0125 + 0.0135
    def outline(k=1.0, n=48):
        t = np.linspace(0, 2 * np.pi, n + 1)[:-1]
        c, s = np.cos(t), np.sin(t)
        r = (np.abs(c) ** 3.2 + np.abs(s) ** 3.2) ** (-1 / 3.2)
        return np.stack([c * r * 0.0262 * k, s * r * 0.0172 * k - 0.002], 1)
    bend = lambda x: -0.0045 * (np.abs(x) / 0.06) ** 2
    for sx in (1, -1):
        o = outline()
        P = np.stack([sx * ex + o[:, 0] + sx * 0.0015, e[1] + o[:, 1], z + bend(sx * ex + o[:, 0])], 1)
        D.rigid(sweep(P, circle(0.0013, 8), closed=True, smooth=60), 'head', 'frame', 'glasses')
        i = outline(0.985)
        q = np.stack([sx * ex + i[:, 0] + sx * 0.0015, e[1] + i[:, 1], z + bend(sx * ex + i[:, 0]) + 0.0002], 1)
        cc = q.mean(0) + [0, 0, 0.0016]
        mid = q * 0.5 + cc * 0.5 + [0, 0, 0.0005]
        n = len(q)
        F = [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)] + [(n + k, n + (k + 1) % n, 2 * n) for k in range(n)]
        D.rigid(Piece(np.vstack([q, mid, cc[None]]), F, 80), 'head', 'glass', 'lens')
        # 다리: 귀 위로
        s = np.array([[sx * (ex + 0.0285), e[1] + 0.006, z + bend(ex + 0.0285)], [sx * (ex + 0.0345), e[1] + 0.007, z - 0.004], [sx * 0.0775, e[1] + 0.008, z - 0.030], [sx * 0.0835, e[1] + 0.009, 0.075], [sx * 0.0850, e[1] + 0.011, 0.040], [sx * 0.0830, e[1] + 0.004, 0.022], [sx * 0.0810, e[1] - 0.014, 0.012]])
        D.rigid(sweep(spline(s, 0.004), rrect(0.0014, 0.0034, 0.0006, 2), up=(0, 1, 0), smooth=50), 'head', 'frame', 'temple')
        D.rigid(sweep(spline(np.array([[sx * (ex - 0.0215), e[1] - 0.004, z], [sx * (ex - 0.0195), e[1] - 0.006, z - 0.006], [sx * 0.0100, e[1] - 0.008, z - 0.0075]]), 0.002), circle(0.0007, 6), smooth=60), 'head', 'frame', 'nosepad')
    D.rigid(sweep(spline(np.array([[ex - 0.0245, e[1] + 0.004, z], [0.0045, e[1] + 0.0075, z + 0.0022], [-0.0045, e[1] + 0.0075, z + 0.0022], [-ex + 0.0245, e[1] + 0.004, z]]), 0.002), circle(0.0012, 8), smooth=60), 'head', 'frame', 'bridge')


def forearm(D, e, up):
    """손목에서 up만큼 팔꿈치 쪽의 틀: (가운데, 폭 쪽, 손등 쪽, 손 쪽)."""
    a, b = D.L.elb[e], D.L.wri[e]
    d = unit(b - a)
    _, ax, pn, f = D.ps.hand(D.ps.G(np.zeros(poses.N)), e)
    x = unit(ax - d * (ax @ d))
    y = np.cross(d, x)
    y = y if y @ pn < 0 else -y
    return b - d * up, x, y, d


def watch(D):
    c, x, y, d = forearm(D, '.L', 0.020)
    j = (np.abs((D.V - c) @ d) < 0.010) & (np.linalg.norm(D.V - c, axis=1) < 0.06)
    q = D.V[j] - c
    an, ra = np.arctan2(q @ x, q @ y), np.linalg.norm(q - np.outer(q @ d, d), axis=1)
    o = np.argsort(an)
    t = np.linspace(-np.pi, np.pi, 65)[:-1]
    r = gaussian_filter1d(np.interp(t, np.r_[an[o] - 2 * np.pi, an[o], an[o] + 2 * np.pi], ra[o].tolist() * 3), 3, mode='wrap')
    R = np.stack([x, y, d], 1)                # 가로, 손등 밖, 손 쪽
    up = float(np.interp(0, t, r))
    rows = []
    for w, h in ((-0.0095, 0.0008), (-0.0100, 0.0022), (-0.0092, 0.0036), (0.0092, 0.0036), (0.0100, 0.0022), (0.0095, 0.0008)):
        k = 1 - 0.18 * ramp(np.abs(t), 0.6, 2.4)
        rows.append(c + np.stack([np.sin(t) * (r + h), np.cos(t) * (r + h), np.full(len(t), 0.0) + w * k], 1) @ R.T)
    W = 'lowerarm02.L'
    p = loft(rows, caps=False, smooth=35)
    D.rigid(p, W, 'rubber', 'watchband')
    F = np.stack([d, -x, y], 1)               # 화면의 틀: 위쪽이 손 쪽
    at = lambda p, h: p.mat3(F).at(*(c + y * (up + h)))
    D.rigid(at(prism(round2([(-0.0190, -0.0125), (-0.0125, -0.0210), (0.0125, -0.0210), (0.0190, -0.0125), (0.0190, 0.0125), (0.0125, 0.0210), (-0.0125, 0.0210), (-0.0190, 0.0125)], 0.004), 0.0100, b=0.0020, seg=2, axis='z'), 0.0050), W, 'rubber', 'watch')
    D.rigid(at(prism(rrect(0.0290, 0.0300, 0.0060, 5), 0.0030, [rrect(0.0205, 0.0160, 0.0020, 3)], b=0.0009, axis='z'), 0.0108), W, 'black', 'bezel')
    D.rigid(at(prism(rrect(0.0205, 0.0160, 0.0020, 3), 0.0010, b=0.0, axis='z'), 0.0100), W, 'lcd', 'lcd')
    for sx in (1, -1):
        for yy in (-0.009, 0.009):
            D.rigid(at(cyl(0.0021, 0.0030, 'x', 0.0005, 12).at(sx * 0.0200, yy, 0.0), 0.0050), W, 'steel_dark', 'button', 'wbtn')


def hand_faces(D, e, above):
    """손과 손목(팔꿈치 쪽으로 above m까지)의 면."""
    c, x, y, d = forearm(D, e, 0.0)
    sx = 1 if e == '.L' else -1
    V = D.V
    k = ((V - c) @ d > -above) & (np.linalg.norm(V - c, axis=1) < 0.25) & (V[:, 0] * sx > 0.25)
    return k[D.bodyF].all(1)


def mapped(D, k):
    """몸의 면(고른 것)과 그 그림 자리: (점, 면, 무게, 면마다의 자리(바탕 그림의 0..1))."""
    _, T, _, FT, G = man.read()
    F, f = D.bodyF[k], T[FT[np.array(G['body'])[k]]]
    uv = [f[i][[g.index(a) for a in dict.fromkeys(g)]] for i, g in enumerate(F.tolist())]
    return (*compact(D.V, F.tolist(), D.X), uv)


def finer(V, F, W, uv, n=1):
    """subdivide와 함께 그림 자리도 나눔."""
    for _ in range(n):
        V, F2, W = subdivide(V, F, W, 1)
        o = []
        for u in uv:
            m = len(u)
            c = u.mean(0)
            o += [np.array([u[j], (u[j] + u[(j + 1) % m]) / 2, c, (u[j - 1] + u[j]) / 2]) for j in range(m)]
        F, uv = F2, o
    return V, F, W, uv


def metric(V, F, uv):
    """그림 자리를 m로(넓이가 같게)."""
    a = lambda P, f: 0.5 * np.linalg.norm(sum(np.cross(P[f[i]] - P[f[0]], P[f[i + 1]] - P[f[0]]) for i in range(1, len(f) - 1)))
    A = sum(a(V, f) for f in F)
    B = sum(a(np.c_[u, np.zeros(len(u))], range(len(u))) for u in uv)
    return [u * (A / B) ** 0.5 for u in uv]


def subdivide(V, F, W, n=1):
    """캣멀-클라크로 매끈하게 잘게."""
    for _ in range(n):
        F = [tuple(dict.fromkeys(f)) for f in F]
        ed, ef = {}, {}
        for i, f in enumerate(F):
            for j in range(len(f)):
                a, b = f[j], f[(j + 1) % len(f)]
                k = (min(a, b), max(a, b))
                if k not in ed:
                    ed[k] = len(ed)
                ef.setdefault(ed[k], []).append(i)
        nv, ne = len(V), len(ed)
        A = np.hstack([V, W])
        fp = np.array([A[list(f)].mean(0) for f in F])
        E = np.array(list(ed))
        mid = (A[E[:, 0]] + A[E[:, 1]]) / 2
        ep = mid.copy()
        cnt = np.array([len(ef[i]) for i in range(ne)])
        for i in np.nonzero(cnt == 2)[0]:
            ep[i] = (mid[i] * 2 + fp[ef[i][0]] + fp[ef[i][1]]) / 4
        q, r, deg = np.zeros_like(A), np.zeros_like(A), np.zeros(nv)
        fc = np.zeros(nv)
        for i, f in enumerate(F):
            for a in f:
                q[a] += fp[i]
                fc[a] += 1
        np.add.at(r, E[:, 0], mid)
        np.add.at(r, E[:, 1], mid)
        np.add.at(deg, E[:, 0], 1)
        np.add.at(deg, E[:, 1], 1)
        vp = A.copy()
        k = fc > 0
        n_ = np.maximum(deg, 1)[:, None]
        vp[k] = ((q / np.maximum(fc, 1)[:, None] + 2 * r / n_ + (n_ - 3) * A) / n_)[k]
        b = np.nonzero(cnt == 1)[0]
        bs, bc = np.zeros_like(A), np.zeros(nv)
        for c in (0, 1):
            np.add.at(bs, E[b, c], mid[b])
            np.add.at(bc, E[b, c], 1)
        j = bc == 2
        vp[j] = (A[j] * 2 + bs[j]) / 4
        A = np.vstack([vp, ep, fp])
        o = []
        for i, f in enumerate(F):
            m = len(f)
            es = [ed[(min(f[j], f[(j + 1) % m]), max(f[j], f[(j + 1) % m]))] + nv for j in range(m)]
            for j in range(m):
                o.append((f[j], es[j], nv + ne + i, es[j - 1]))
        V, W, F = A[:, :3], A[:, 3:], o
    return V, F, W


def compact(V, F, W):
    u = np.unique([i for f in F for i in f])
    m = np.full(len(V), -1)
    m[u] = np.arange(len(u))
    return V[u], [tuple(int(m[i]) for i in dict.fromkeys(f)) for f in F], W[u]


def gloves(D):
    for e, mat in (('.R', 'glove'), ('.L', 'glove2')):
        V, F, W, uv = mapped(D, hand_faces(D, e, 0.034))
        T = cloth.tris(np.array([f if len(f) == 4 else (*f, f[2]) for f in F]))
        n = vnormals(V, T)
        c, x, y, d = forearm(D, e, 0.0)
        t = (V - c) @ d
        k = Cloth(V, T)
        V2 = k.smooth(V, 2, 0.35) + n * (0.0017 + 0.0012 * ramp(-t, -0.03, 0.01))[:, None]
        V2, F2, W2, uv = finer(V2, F, W, uv, 1)
        nn = wob(V2, 0.018, 3) * 0.0004 + wob(V2, 0.035, 5) * 0.0005
        tt = cloth.tris(np.array([f if len(f) == 4 else (*f, f[2]) for f in F2]))
        V2 = V2 + vnormals(V2, tt) * nn[:, None]
        p = Piece(V2, F2, 70)
        p.uvc = metric(V2, F2, uv)
        D.skin(p, mat, W2, 'glove')
        # 손목의 여밈: 조금 부푼 띠와 찍찍이
        j = (np.abs((D.V - (c - d * 0.022)) @ d) < 0.010) & (np.linalg.norm(D.V - c, axis=1) < 0.06)
        q = D.V[j] - (c - d * 0.022)
        an, ra = np.arctan2(q @ x, q @ y), np.linalg.norm(q - np.outer(q @ d, d), axis=1)
        o = np.argsort(an)
        t_ = np.linspace(-np.pi, np.pi, 49)[:-1]
        r = gaussian_filter1d(np.interp(t_, np.r_[an[o] - 2 * np.pi, an[o], an[o] + 2 * np.pi], ra[o].tolist() * 3), 3, mode='wrap')
        R = np.stack([x, y, d], 1)
        rows = []
        for w, h in ((-0.0170, 0.0012), (-0.0175, 0.0040), (-0.0150, 0.0050), (-0.0060, 0.0046), (0.0060, 0.0050), (0.0110, 0.0046), (0.0125, 0.0025)):
            rr = r + h + 0.0004 * np.sin(t_ * 14) * (abs(w) < 0.016)
            rows.append(c - d * 0.022 + np.stack([np.sin(t_) * rr, np.cos(t_) * rr, np.full(len(t_), w)], 1) @ R.T)
        D.rigid(grided(loft(rows, caps=False, smooth=45), len(t_)), 'lowerarm02' + e, mat, 'glovecuff')
        up = float(np.interp(0, t_, r))
        F_ = np.stack([x, d, y], 1)
        D.rigid(prism(rrect(0.026, 0.020, 0.004, 3), 0.0022, b=0.0006, axis='z').mat3(F_ if np.linalg.det(F_) > 0 else np.stack([-x, d, y], 1)).at(*(c - d * 0.022 + y * (up + 0.0058))), 'lowerarm02' + e, 'black', 'velcro')


def boots(D):
    """목 긴 검은 군화: 발을 두른 겉, 두꺼운 밑창과 뒷굽, 코의 이음, 끈과 구멍쇠."""
    k = D.k
    for e, sx in (('.L', 1), ('.R', -1)):
        a, f = D.L.ank[e], uniform.file(D.who, 'boot' + e)
        z = np.load(f)
        V, F, W = z['V'].copy(), z['F'], z['W'].copy()
        foot = [i for i, b in enumerate(D.m.B) if b.endswith(e) and b.startswith('toe')]       # 발가락은 발을 따름
        W[:, D.m.i['foot' + e]] += W[:, foot].sum(1)
        W[:, foot] = 0
        W /= W.sum(1, keepdims=True)
        n = vnormals(V, F)
        # 발끝 쪽: 발목에서 발끝으로(조금 밖을 봄)
        toe = V[np.argmax(V[:, 2] + V[:, 0] * sx * 0.1)]
        d = unit((toe - a) * [1, 0, 1])
        s_ = np.array([d[2], 0, -d[0]])
        u = (V - a) @ d
        # 코와 뒤꿈치의 단단한 덧가죽: 조금 도드라짐, 발목의 접힌 주름
        cap = ramp(u, 0.105, 0.112) * ramp(-V[:, 1], -0.075, -0.060)
        heel = ramp(-u, 0.026, 0.032) * ramp(-V[:, 1], -0.082, -0.074)
        cr = 0.0012 * np.sin((V[:, 1] * 0.9 - u * 0.55) / 0.0115 * 2.2 + 1.2 * wob(V, 0.05, 4)) * np.exp(-((V[:, 1] - 0.115) / 0.040) ** 2) * ramp(u, -0.03, 0.03)
        cr2 = 0.0010 * np.sin(u / 0.0105 * 2.4 + wob(V, 0.04, 8)) * np.exp(-((u - 0.082) / 0.016) ** 2) * ramp(V[:, 1], 0.035, 0.055)
        V = V + n * (cap * 0.0014 + heel * 0.0014 + cr + cr2 + 0.0005 * wob(V, 0.03, 7))[:, None]
        sp = flat.Split(z['V'], F).by(lambda q: (q - a) @ s_)
        p = Piece(sp(V), sp.F.tolist(), 60)
        p.uvc, _ = flat.sheet(sp.V, sp.F, sp.lab, sp.V[:, 1])
        D.skin(p, 'leather', sp(W), 'boot')
        # 목 위의 두툼한 테
        l = max(loops(F), key=lambda q: V[q][:, 1].mean())
        x = V[l]
        for _ in range(4):
            x = x * 0.5 + (np.roll(x, 1, 0) + np.roll(x, -1, 0)) * 0.25
        D.skin(sweep(x, rrect(0.0070, 0.0160, 0.003, 3), closed=True, smooth=60), 'leather', np.repeat(W[l].mean(0)[None], len(l) * len(rrect(0.0070, 0.0160, 0.003, 3)), 0), 'boottop')
        # 밑창: 발 모양의 테두리를 조금 키워 두 층, 뒷굽과 골
        q = V[(V[:, 1] < 0.030)]
        U, T = (q - a) @ d, (q - a) @ s_
        gu = np.linspace(U.min() - 0.003, U.max() + 0.003, 40)
        lo, hi = [], []
        for g in gu:
            w = np.abs(U - np.clip(g, U.min() + 0.006, U.max() - 0.006)) < 0.012
            lo.append(T[w].min())
            hi.append(T[w].max())
        lo, hi = gaussian_filter1d(lo, 2), gaussian_filter1d(hi, 2)
        c0, r0 = (lo + hi) / 2, (hi - lo) / 2
        t = (gu - gu[0]) / (gu[-1] - gu[0])
        end = np.clip(1 - np.abs(2 * t - 1) ** 7, 0, 1) ** 0.5
        ring_ = np.concatenate([np.stack([gu, c0 + r0 * end + 0.0028], 1), np.stack([gu[::-1], (c0 - r0 * end)[::-1] - 0.0028], 1)])
        keep = np.r_[True, np.linalg.norm(np.diff(ring_, axis=0), axis=1) > 0.0012]
        ring_ = ring_[keep]
        world = lambda pp, y: a * [1, 0, 1] + pp[:, :1] * d + pp[:, 1:] * s_ + np.array([0, 1.0, 0]) * np.reshape(y, (-1, 1))
        cen = ring_.mean(0)
        S0 = -poses.SOLE
        lug = 0.0010 * np.sign(np.sin(np.arange(len(ring_)) * 1.9))
        arch = lambda pp: 0.0075 * np.exp(-((pp[:, 0] - 0.030) / 0.017) ** 4)      # 발허리는 뒷굽보다 얕음
        rows = []
        for y, g, l_ in ((0.0100, -0.0160, 0), (0.0125, -0.0040, 0), (0.0135, 0.0010, 0), (0.0120, 0.0026, 0), (0.0040, 0.0030, 0), (0.0030, 0.0016, 0), (0.0010, 0.0030, 0), (-0.0120, 0.0030, 1), (S0 + 0.0020, 0.0026, 1), (S0, 0.0006, 1), (S0, -0.010, 0)):
            r = np.linalg.norm(ring_ - cen, axis=1, keepdims=True)
            pp = ring_ + (ring_ - cen) / r * (g + (lug[:, None] if l_ else 0))
            rows.append(world(pp, y + (arch(pp) if y < -0.02 else 0)))
        sole = loft(rows, caps=False, smooth=30)
        F_ = sole.faces + [tuple(range(len(sole.co) - len(ring_), len(sole.co)))]
        sole = grided(Piece(sole.co, F_, 30), len(ring_))
        b = 'foot' + e
        if signed(sole) < 0:
            sole.faces = [g[::-1] for g in sole.faces]
            grided(sole, len(ring_))
        D.rigid(sole, b, 'sole', 'sole')
        # 끈: 앞 가운데를 따라 오르며 엇갈림
        cov = Cover(z['V'], F, V, W)
        mid = []
        for uu, yy in ((0.098, 0.058), (0.084, 0.070), (0.069, 0.083), (0.055, 0.098), (0.045, 0.116), (0.040, 0.135), (0.038, 0.155), (0.038, 0.176), (0.037, 0.195)):
            mid.append(a * [1, 0, 1] + d * uu + np.array([0, yy * k, 0]))
        mid = np.array(mid)
        # 혀: 앞섶 사이의 도톰한 가죽
        lat = np.linspace(-1, 1, 9)
        M = spline(mid, 0.008)
        G_ = np.array([[m_ + s_ * (0.0125 * w_) for w_ in lat] for m_ in M])
        def onboot(q, h):
            t_, b_ = cov.bary(q.reshape(-1, 3))
            g = lambda A: (A[t_] * b_[..., None]).sum(1)
            nn = g(vnormals(V, F))
            nn /= np.linalg.norm(nn, axis=1, keepdims=True)
            return g(V) + nn * np.reshape(h, (-1, 1)), nn, g(W)
        x, nn, w_ = onboot(G_, np.tile(0.0024 * (1 - np.abs(lat) ** 4), len(M)))
        F9 = [(i * 9 + j, i * 9 + j + 1, (i + 1) * 9 + j + 1, (i + 1) * 9 + j) for i in range(len(M) - 1) for j in range(8)]
        pc = Piece(x, F9, 60)
        if np.cross(x[1] - x[0], x[9] - x[0]) @ nn[0] < 0:
            pc.faces = [g[::-1] for g in pc.faces]
        D.skin(grided(pc, 9), 'leather', w_, 'tongue')
        L_, _, _ = onboot(mid + s_ * 0.0165, 0.0022)
        R_, nm, wm = onboot(mid - s_ * 0.0165, 0.0022)
        for g in (1, -1):                      # 끈이 꿰이는 가죽 단
            q = spline(mid + s_ * 0.0165 * g, 0.006)
            x, nn, w_ = onboot(q, 0.0010)
            D.skin(ribbon(x, nn, 0.0135, 0.0030), 'leather', np.repeat(w_, 6, 0), 'facing')
        for i in range(len(mid)):
            for q, g in ((L_[i], 1), (R_[i], -1)):
                _, nn, w_ = onboot(mid[i:i + 1] + s_ * 0.0165 * g, 0.0)
                D.skin(ring(0.0036, 0.0019, 0.0016, 'z', 0.0004, 14).mat3(look(nn[0])).at(*(q + nn[0] * 0.0012)), 'steel_dark', np.repeat(w_, len(ring(0.0036, 0.0019, 0.0016, 'z', 0.0004, 14).co), 0), 'eyelet')
        for i in range(len(mid) - 1):
            for A, B in ((L_[i], R_[i + 1]), (R_[i], L_[i + 1])):
                c_ = (A + B) / 2
                x, nn, w_ = onboot(c_[None], 0.0062 if A is L_[i] else 0.0078)
                q = spline(np.array([A, A * 0.75 + x[0] * 0.25 + nn[0] * 0.001, x[0], B * 0.75 + x[0] * 0.25 + nn[0] * 0.001, B]), 0.004)
                s = circle(0.0015, 6)
                D.skin(sweep(q, s, smooth=60), 'lace', np.repeat(w_, len(q) * len(s), 0), 'lace')


# ================================================================ 조끼의 것들
def vest(D):
    k = D.k
    s = uniform.torso(D.m, cloth.Skin(D.m), D.L) if not os.path.exists(uniform.file(D.who, 'torso')) else None
    if s:
        np.savez(uniform.file(D.who, 'torso'), V=s[0], F=s[1])
    t = np.load(uniform.file(D.who, 'torso'))
    D.wrap = Wrap(t['V'], t['F'], 0.90 * k, 1.36 * k)
    half = lambda y: D.wrap.half(y * k)
    D.cloth('vest')
    D.hem('vest', 0.0145, 'web')
    # 앞 가운데의 지퍼: 두 띠, 이, 손잡이
    for sx in (1, -1):
        D.strip([(sx * 0.0125, 0.985 * k), (sx * 0.0125, 1.15 * k), (sx * 0.0125, 1.298 * k)], 0.0170, 'web', 0.0010, 0.0020, 'vest')
    D.strip([(0, 0.984 * k), (0, 1.15 * k), (0, 1.296 * k)], 0.0100, 'zip', 0.0012, 0.0016, 'vest', 'zipper')
    y = 0.990 * k
    n = int((1.292 * k - y) / 0.0046)
    tooth = box(0.0060, 0.0024, 0.0020, 0.0004)
    for i in range(n):
        D.lay(tooth.copy(), 0.0006 * (-1) ** i, y + i * 0.0046, 'steel_dark', 0.0032, 'tooth', 'vest')
    D.lay(box(0.0085, 0.0160, 0.0046, 0.0010) + prism(rrect(0.0070, 0.0300, 0.002, 3), 0.0018, [rrect(0.0036, 0.0070, 0.001, 2, 0, -0.009)], b=0.0004, axis='z').at(0, -0.020, 0.0035), 0, 1.288 * k, 'steel_dark', 0.0042, 'slider', 'vest')
    # 가로로 두른 띠(38 mm마다 박음질해 고리가 됨)
    for yy, a0 in ((1.005, 0.155), (1.052, 0.155), (1.099, 0.150), (1.146, 0.165)):
        h = half(yy)
        for sx in (1, -1):
            pts = [(sx * (a0 + (h - 0.004 - a0) * f), yy * k) for f in np.linspace(0, 1, 9)]
            D.strip(pts, 0.0250, 'web', 0.0008, 0.0018, 'vest', 'molle', wave=0.0016, step=0.0095)
    for yy, a, b in ((1.196, 0.225, 1.0), (1.243, 0.255, 1.0)):
        h = half(yy)
        for sx in (1, -1):
            D.strip([(sx * (a + (h - 0.004 - a) * f), yy * k) for f in np.linspace(0, 1, 7)], 0.0250, 'web', 0.0008, 0.0018, 'vest', 'molle', wave=0.0016, step=0.0095)
    # 가슴의 둥근 덮개 주머니, 배의 주머니, 허리 옆의 큰 주머니
    g = D.who == 'gunner'
    for sx in (1, -1):
        flapped(D, sx * 0.0780, 1.232 * k, 0.106, 0.118, 0.034, 0.50, 0.55, seed=3 + sx)
        flapped(D, sx * 0.0860, 1.058 * k, 0.118, 0.142, 0.046, 0.40, 0.25, seed=7 + sx, strap=True)
        flapped(D, sx * 0.2350, 1.005 * k, 0.150, 0.190, 0.066, 0.46, 0.35, seed=11 + sx, strap=not g)
    flapped(D, half(1.03) * 0.99, 1.040 * k, 0.190, 0.150, 0.050, 0.45, 0.30, seed=17, strap=True)
    if not g:                                 # 무전기 집: 위가 트인 천 통
        u, y, w_, d_, h_ = 0.150, 1.135 * k, 0.0700, 0.0440, 0.0900
        o = rrect(w_, d_, 0.010, 4)
        i = rrect(w_ - 0.0050, d_ - 0.0050, 0.008, 4)
        rows = [[(a * 0.96, -h_ / 2, b * 0.94 + d_ / 2 + 0.003) for a, b in o], [(a, -h_ / 2 + 0.005, b + d_ / 2 + 0.003) for a, b in o], [(a * 1.01, 0.0, b * 1.02 + d_ / 2 + 0.003) for a, b in o], [(a, h_ / 2, b + d_ / 2 + 0.003) for a, b in o],
                [(a, h_ / 2 + 0.0012, b + d_ / 2 + 0.003) for a, b in i], [(a, h_ / 2 - 0.004, b + d_ / 2 + 0.003) for a, b in i], [(a * 0.97, -h_ / 2 + 0.006, b * 0.96 + d_ / 2 + 0.003) for a, b in i]]
        q = loft(rows, caps=True, smooth=45)
        if signed(q) < 0:
            q.faces = [f[::-1] for f in q.faces]
        grided(q, len(o))
        D.lay(q, u, y, 'camo', 0.0, 'holster')
        t = [(-w_ / 2 * 1.02, h_ / 2 - 0.010, 0.003), (-w_ / 2 * 1.03, h_ / 2 - 0.010, d_ * 0.75), (-w_ / 2 * 0.75, h_ / 2 - 0.010, d_ + 0.0050), (w_ / 2 * 0.75, h_ / 2 - 0.010, d_ + 0.0050), (w_ / 2 * 1.03, h_ / 2 - 0.010, d_ * 0.75), (w_ / 2 * 1.02, h_ / 2 - 0.010, 0.003)]
        D.lay(sweep(spline(np.array(t), 0.005), rrect(0.0022, 0.0190, 0.0006, 2), up=(0, 1, 0), smooth=45), u, y, 'web', 0.0, 'holsterband')
    # 등 위의 손잡이 고리와 물주머니 자리의 그물 판
    h = half(1.30)
    D.strip([(h - 0.052, 1.314 * k), (h - 0.024, 1.327 * k), (h, 1.331 * k), (h + 0.024, 1.327 * k), (h + 0.052, 1.314 * k)], 0.0240, 'web', 0.0012, 0.0026, 'soft', arch=0.0120)
    D.lay(pillow(0.215, 0.105, 0.0065, 24, 14, 7.0, 0.1, 21, 0.0008), half(1.22) * 0.999, 1.215 * k, 'mesh', 0.0006, 'net')
    if g:                                     # 붉은 끈과 고리쇠
        u, y = 0.150, 1.150 * k
        P = [(u, y, 0.012), (u + 0.004, y - 0.030, 0.034), (u + 0.002, y - 0.075, 0.056), (u - 0.004, y - 0.125, 0.058)]
        D.lay(sweep(spline(P, 0.006), rrect(0.0120, 0.0020, 0.0006, 2), up=(0, 0, 1), smooth=40), 0, 0, 'red', 0.0, 'redstrap')
        q = lambda z0: [(u - 0.004 + a, y + 0.012 + b, z0) for a, b in ((-0.009, 0.0), (-0.012, 0.020), (-0.010, 0.040), (0.0, 0.048), (0.010, 0.040), (0.011, 0.018), (0.006, 0.0), (-0.002, -0.006))]
        D.lay(sweep(spline(q(0.016), 0.004, True), circle(0.0024, 9), closed=True, smooth=60), 0, 0, 'steel', 0.0, 'carabiner')
    # 어깨끈 위의 덧댄 판과 고리
    for sx in (1, -1):
        c = []
        for y_, x_, z_ in ((1.375, 0.093, 0.10), (1.415, 0.098, 0.075), (1.448, 0.103, 0.035), (1.462, 0.106, -0.005), (1.452, 0.105, -0.045), (1.420, 0.100, -0.075), (1.375, 0.095, -0.095)):
            c.append((sx * x_ * k, y_ * k, z_))
        q = spline(np.array(c), 0.009)
        x, n_, W = D.cov['vest'].to(q, 0.0034)
        for j in range(3):
            x[:, j] = gaussian_filter1d(x[:, j], 1.5, mode='nearest')
        r = ribbon(x, n_, 0.0400, 0.0030)
        D.put(r.co, r.faces, 'web', np.repeat(W, 6, 0), 40, 'shoulder', uvc=r.uvc)
        i = len(q) // 4
        D.put(*(lambda r: (r.co, r.faces))(sweep(np.array([x[i] + n_[i] * 0.003 + np.cross(n_[i], unit(x[i + 1] - x[i])) * a + unit(x[i + 1] - x[i]) * b for a, b in ((-0.014, 0.0), (0.014, 0.0), (0.014, -0.012), (0.006, -0.020), (-0.006, -0.020), (-0.014, -0.012))]), circle(0.0016, 7), closed=True, smooth=60)), 'steel_dark', np.repeat(W[i:i + 1], 42, 0), 60, 'dring')


def patches(D):
    """군복의 덧댄 것: 소매 주머니와 그 덮개, 팔꿈치와 무릎의 덧천, 허벅지 주머니, 소맷부리."""
    c = D.cov['jacket']
    ta, on = D.L.arm(c.V)
    def lift(cov, keep, h, mat, tag, hw=0.0088, seam=None, glue=None):
        V, F = cloth.clip(cov.V, cov.F, keep, hw)
        V, F = cloth.big(V, F)
        sp = flat.Split(V, F)
        if seam:
            sp.by(seam)
        V, F = sp.V, sp.F
        uv, _ = flat.sheet(V, F, sp.lab, V[:, 1], None, glue)
        x, n, W = cov.to(V, 0.0)
        FF, uvc = [tuple(f) for f in F.tolist()], list(uv)
        at = {(int(F[i, j]), int(F[i, (j + 1) % 3])): (uv[i, j], uv[i, (j + 1) % 3]) for i in range(len(F)) for j in range(3)}
        co, WW = [x + n * h], [W]
        for l in loops(F):                    # 옆을 내려 닫음
            b = sum(len(a) for a in co)
            co.append(x[l] - n[l] * 0.0006)
            WW.append(W[l])
            m = len(l)
            for i in range(m):
                p, q = int(l[i]), int(l[(i + 1) % m])
                FF.append((q, p, b + i, b + (i + 1) % m))
                u, v = at[p, q]
                d = v - u
                o = np.array([d[1], -d[0]]) / max(np.linalg.norm(d), 1e-9) * (h + 0.0006)
                uvc.append(np.array([v, u, u + o, v + o]))
        D.put(np.vstack(co), FF, mat, np.vstack(WW), 45, tag, uvc=uvc)
    for e, sx in (('.L', 1), ('.R', -1)):
        a, b, w = D.L.sho[e], D.L.elb[e], D.L.wri[e]
        d = unit(b - a)
        out = unit(np.array([sx, 0.35, 0.0]) - d * (np.array([sx, 0.35, 0.0]) @ d))
        side = np.cross(d, out)
        L_ = np.linalg.norm(b - a)
        def pocket(p, t0, t1, wide, sl=0.10):
            q = p - a
            t, s, o = q @ d, q @ side, q @ out
            t = t + sl * s
            m = np.maximum(np.maximum(t0 - t, t - t1), np.abs(s) - wide)
            return np.maximum(m, -o)
        lift(c, lambda p: pocket(p, 0.075, 0.075 + 0.125, 0.052), 0.0024, 'camo', 'armpocket')
        lift(c, lambda p: pocket(p, 0.066, 0.066 + 0.046, 0.055), 0.0046, 'camo', 'armflap')
        # 소맷부리
        dw = unit(w - b)
        f = sleeve(D.L, e)
        lift(c, lambda p: np.where((p[:, 0] * sx > 0.2), -0.030 - (p - w) @ dw, 0.05), 0.0014, 'camo', 'cuff', 0.0088, lambda p: f(p)[1], lambda p: f(p)[2] > 0)
        # 팔꿈치
        back = unit(-(unit(w - b) - d) * 1.0)
        def elbow(p):
            q = p - b
            t = q @ unit(d + dw)
            s = np.linalg.norm(np.cross(q, unit(d + dw)), axis=1)
            sd = q @ np.cross(unit(d + dw), back)
            return np.maximum(np.maximum(np.abs(t) - 0.075, np.abs(sd) - 0.042), -(q @ back))
        lift(c, elbow, 0.0013, 'camo', 'elbow')
    c = D.cov['trousers']
    for e, sx in (('.L', 1), ('.R', -1)):
        h, n_ = D.L.hip[e], D.L.knee[e]
        k = D.k
        def cargo(p, y0, y1, z0, z1):
            m = np.maximum(np.maximum(y0 * k - p[:, 1], p[:, 1] - y1 * k), np.maximum(z0 - p[:, 2], p[:, 2] - z1))
            return np.maximum(m, n_[0] * sx + 0.012 - p[:, 0] * sx)
        lift(c, lambda p: cargo(p, 0.560, 0.735, -0.075, 0.075), 0.0040, 'camo', 'cargo')
        lift(c, lambda p: cargo(p, 0.690, 0.742, -0.079, 0.079), 0.0068, 'camo', 'cargoflap')
        lift(c, lambda p: np.maximum(np.maximum(np.abs(p[:, 1] - n_[1] - 0.01) - 0.105, np.abs(p[:, 0] - n_[0]) - 0.060), n_[2] + 0.012 - p[:, 2]), 0.0014, 'camo', 'knee')


# ================================================================ 무전기와 쌍안경
def radio():
    """검은 휴대 무전기(가운데가 원점, x 너비, y 길이, z 앞=입 쪽)."""
    b = Bag()
    b.add(prism(round2([(-0.0290, -0.0640), (0.0290, -0.0640), (0.0290, 0.0540), (0.0250, 0.0620), (-0.0250, 0.0620), (-0.0290, 0.0540)], 0.0060, 3), 0.0350, b=0.0040, seg=2, axis='z'), 'plastic')
    b.add(prism(rrect(0.0480, 0.0400, 0.0050, 4), 0.0020, b=0.0007, axis='z').at(0, -0.028, 0.0178), 'black')
    for i in range(7):
        b.add(box(0.036, 0.0018, 0.0016, 0.0003).at(0, -0.043 + i * 0.0050, 0.0190), 'plastic', share='grill')
    b.add(prism(rrect(0.0400, 0.0230, 0.0030, 3), 0.0022, [rrect(0.0340, 0.0170, 0.0015, 2)], b=0.0005, axis='z').at(0, 0.0290, 0.0178), 'black')
    b.add(prism(rrect(0.0340, 0.0170, 0.0015, 2), 0.0010, b=0.0, axis='z').at(0, 0.0290, 0.0178), 'lcd')
    for i in range(3):
        b.add(prism(rrect(0.0105, 0.0055, 0.0015, 2), 0.0022, b=0.0005, axis='z').at(-0.0135 + 0.0135 * i, 0.0110, 0.0182), 'rubber', share='key')
    b.add(cyl(0.0085, 0.0140, 'y', 0.0014, 22).at(-0.0130, 0.0690, 0.0), 'black')
    for i in range(12):
        a = i * math.pi / 6
        b.add(box(0.0014, 0.0120, 0.0010, 0.0002).rot('y', math.degrees(a)).at(-0.0130 + 0.0086 * math.sin(a), 0.0690, 0.0086 * math.cos(a)), 'black', share='kn')
    b.add(cyl(0.0050, 0.0080, 'y', 0.0010, 18).at(0.0025, 0.0655, 0.0), 'red')
    b.add(lathe([(0.0068, 0.060), (0.0068, 0.0720), (0.0060, 0.0750), (0.0054, 0.0780), (0.0051, 0.0900), (0.0038, 0.0945), (0, 0.0955)], 20, 'y').at(0.0190, 0, 0), 'rubber')
    b.add(prism(rrect(0.0300, 0.0110, 0.0040, 3), 0.0040, b=0.0010, axis='x').at(-0.0302, 0.0080, 0.0), 'rubber')
    b.add(prism(rrect(0.0420, 0.0700, 0.0040, 3), 0.0030, b=0.0010, axis='z').at(0, -0.0100, -0.0185), 'black')
    b.add(sweep([(0.0, 0.040, -0.0195), (0.0, 0.034, -0.0265), (0.0, 0.000, -0.0275), (0.0, -0.030, -0.0225)], rrect(0.0170, 0.0022, 0.0008, 2), up=(0, 0, 1), smooth=50), 'steel_dark')
    return b


def binoculars():
    """풀빛 고무를 두른 쌍안경. 눈이 닿는 쪽 가운데가 원점, z가 보는 쪽, y가 위."""
    b = Bag()
    for sx in (1, -1):
        x = sx * 0.0330
        # 눈을 대는 고무와 맞추는 고리
        b.add(lathe([(0.0165, 0.0), (0.0200, 0.0004), (0.0208, 0.0030), (0.0200, 0.0100), (0.0186, 0.0130), (0.0186, 0.0160), (0.0150, 0.0160), (0.0140, 0.0100), (0.0140, 0.0040), (0.0165, 0.0)], 40).at(x, 0, 0), 'rubber')
        b.add(prism([((0.0190 - 0.0007 * (i % 2)) * math.cos(i * math.pi / 24), (0.0190 - 0.0007 * (i % 2)) * math.sin(i * math.pi / 24)) for i in range(48)], 0.0100, b=0.0008, axis='z').at(x, 0, 0.0215), 'olive')
        b.add(lathe([(0, 0.0065), (0.0100, 0.0060), (0.0141, 0.0050)], 30, smooth=80).at(x, 0, 0), 'lens')        # (눈 쪽을 봄)
        # 프리즘 집: 옆으로 볼록한 몸
        P = round2([(sx * 0.0120, -0.0205), (sx * 0.0560, -0.0255), (sx * 0.0745, -0.0150), (sx * 0.0745, 0.0150), (sx * 0.0560, 0.0255), (sx * 0.0120, 0.0205)][:: sx], 0.0090, 4)
        b.add(prism(P, 0.0500, b=0.0050, seg=2, axis='z').at(0, 0, 0.0510), 'olive')
        b.add(prism([(a * 1.012 - sx * 0.0004, c * 1.03) for a, c in P], 0.0030, b=0.0008, axis='z').at(0, 0, 0.0500), 'olive')
        # 대물 통: 앞으로 갈수록 굵음
        o = sx * 0.0430
        b.add(lathe([(0.0240, 0.0720), (0.0265, 0.0760), (0.0275, 0.0800), (0.0275, 0.1080), (0.0300, 0.1130), (0.0308, 0.1160), (0.0308, 0.1330), (0.0296, 0.1350), (0.0272, 0.1350), (0.0262, 0.1300), (0.0258, 0.1180)], 48).at(o, 0, 0), 'olive')
        b.add(lathe([(0.0260, 0.1190), (0.0140, 0.1208), (0, 0.1215)], 40, smooth=80).at(o, 0, 0), 'lens')        # (앞을 봄)
        for i in range(9):                    # 고무의 미끄럼 막는 골
            a = math.radians(-60 + i * 15)
            b.add(box(0.0016, 0.0024, 0.0200, 0.0005).at(0, 0, 0).rot('z', math.degrees(-a) if sx > 0 else math.degrees(a)).at(o + sx * 0.0277 * math.cos(a), 0.0277 * math.sin(a), 0.0940), 'olive', share='rib')
        b.add(box(0.0060, 0.0100, 0.0060, 0.0014).at(sx * 0.0760, 0.0060, 0.0400), 'olive', share='lug')
        b.add(torus(0.0052, 0.0012, 'x', 20, 7).at(sx * 0.0790, 0.0130, 0.0400), 'steel_dark', share='lugring')
    # 가운데 경첩과 다리
    b.add(cyl(0.0085, 0.0820, 'z', 0.0014, 28).at(0, -0.0030, 0.0660), 'olive')
    b.add(cyl(0.0060, 0.0980, 'z', 0.0010, 24).at(0, -0.0030, 0.0660), 'black')
    for z in (0.0380, 0.0900):
        b.add(prism(round2([(-0.0260, -0.0110), (0.0260, -0.0110), (0.0260, 0.0060), (-0.0260, 0.0060)], 0.004), 0.0100, b=0.0014, axis='z').at(0, 0, z), 'olive', share='bridge')
    b.add(prism(rrect(0.0340, 0.0110, 0.0010, 2), 0.0010, b=0.0002, axis='z').mat3(np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]]).T).at(0.0430, 0.0262, 0.0560), 'white')
    b.add(prism(rrect(0.0300, 0.0100, 0.0010, 2), 0.0008, b=0.0002, axis='z').mat3(np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]]).T).at(-0.0430, 0.0262, 0.0560), 'black')
    return b


def frames(D):
    """무전기와 쌍안경의 자리(4x4): 자세마다."""
    def mk(c, R):
        M = np.eye(4)
        M[:3, :3], M[:3, 3] = R, c
        return M
    v, k = D.cov['soft'], D.k
    # 가슴에 걸린 쌍안경: 눈 쪽이 위
    q, n, _ = v.to(D.wrap.at([0.004], [1.170 * k]), 0.0)
    up = unit(v.to(D.wrap.at([0.004], [1.24 * k]), 0.0)[0][0] - v.to(D.wrap.at([0.004], [1.10 * k]), 0.0)[0][0])
    n = unit(n[0] - up * (n[0] @ up))
    R = np.stack([np.cross(n, -up), n, -up], 1)
    chest = mk(q[0] + n * 0.0720 + up * 0.066, R @ rot('x', 9.0))
    # 배 왼쪽 주머니에 꽂힌 무전기
    q, n, _ = v.to(D.wrap.at([0.150], [1.150 * k]), 0.0)
    up2 = unit(v.to(D.wrap.at([0.150], [1.22 * k]), 0.0)[0][0] - v.to(D.wrap.at([0.150], [1.10 * k]), 0.0)[0][0])
    n = unit(n[0] - up2 * (n[0] @ up2))
    stow = mk(q[0] + n * 0.0252 + up2 * 0.012, np.stack([np.cross(n, up2), up2, -n], 1))           # (앞면이 몸 쪽: 왼손에 쥔 채로 꽂으면 이렇게 됨)
    if D.name == 'radio':
        c, R = hands.radio_at(D.ps, D.G)
        return dict(bino=chest, radio=mk(c, R), stow=stow, chest=chest)
    c, R = poses.binocular(D.G, D.ps)
    return dict(bino=mk(c, R), radio=stow, stow=stow, chest=chest)


def props(D, fr):
    """무전기와 쌍안경, 목에 거는 끈. 저마다의 뼈(radio, bino)를 따름."""
    for nm, make in (('radio', radio), ('bino', binoculars)):
        M = fr[nm]
        for it in make().items:
            p = it['p']
            W = np.zeros((len(p.co), D.nb + 2), np.float32)
            W[:, D.nb + (nm == 'bino')] = 1
            D.items.append(dict(p=Piece(p.co @ M[:3, :3].T + M[:3, 3], p.faces, p.smooth), mat=it['mat'], W=W, bone='base', share=it['share'], tag=nm, uv=None, uvc=None))
    # 목끈: 쌍안경의 고리에서 가슴을 타고 깃 밑을 돌아 반대쪽으로
    B, k = fr['bino'], D.k
    pt = lambda x, y, z: B[:3, :3] @ np.array([x, y, z]) + B[:3, 3]
    c = D.cov['jacket']
    path = [(0.052, 1.395, 0.080), (0.074, 1.440, 0.048), (0.080, 1.476, 0.006), (0.062, 1.492, -0.036), (0.030, 1.496, -0.062), (0.0, 1.497, -0.068)]
    full = path + [(-a, b, z) for a, b, z in path[-2::-1]]
    q, n, W = c.to(spline(np.array(full) * [k, k, 1], 0.010), 0.0095)
    for j in range(3):
        q[:, j] = gaussian_filter1d(q[:, j], 2.0, mode='nearest')
        n[:, j] = gaussian_filter1d(n[:, j], 3.0, mode='nearest')
    n /= np.linalg.norm(n, axis=1, keepdims=True)
    nb = D.nb
    We = np.hstack([W, np.zeros((len(W), 2))])
    ends = []
    m = 26
    for sx, i in ((1, 0), (-1, -1)):
        a, b = pt(sx * 0.0790, 0.0180, 0.0400), q[i]
        t = np.linspace(0, 1, m)[:, None]
        s = a * (1 - t) + b * t
        ln = np.linalg.norm(b - a)
        sag = max(0.0, 0.31 - ln)              # 눈에 댈 때는 끈이 남아 늘어짐
        s = s + np.array([0, -1.0, 0]) * (np.sin(np.pi * t) * sag * 0.55) + np.array([sx * 0.4, 0, 0.6]) * (np.sin(np.pi * t ** 0.8) * (0.034 + sag * 0.20))
        w = np.zeros((m, nb + 2))
        w[:, nb + 1] = (1 - t[:, 0])
        w += We[i] * t
        nn = np.array([0, 0, 1.0]) * (1 - t) + n[i] * t
        ends.append((s, nn, w))
    P = np.vstack([ends[0][0][:-1], q, ends[1][0][::-1][1:]])
    N = np.vstack([ends[0][1][:-1], n, ends[1][1][::-1][1:]])
    Ww = np.vstack([ends[0][2][:-1], We, ends[1][2][::-1][1:]])
    for j in range(3):
        P[:, j] = gaussian_filter1d(P[:, j], 1.2, mode='nearest')
        N[:, j] = gaussian_filter1d(N[:, j], 2.0, mode='nearest')
    N /= np.linalg.norm(N, axis=1, keepdims=True)
    r = ribbon(P, N, 0.0250, 0.0022)
    D.items.append(dict(p=r, mat='strap', W=np.repeat(Ww, 6, 0).astype(np.float32), bone='base', share=None, tag='neckstrap', uv=None, uvc=r.uvc))


def build(name):
    D = Dress(name)
    for n in ('trousers', 'jacket'):
        D.cloth(n)
    vest(D)
    collar(D)
    patches(D)
    mask.wear(D)
    helmet(D)
    boots(D)
    watch(D)
    if D.who == 'gunner':
        gloves(D)
        glasses(D)
    else:
        D.fr = frames(D)
        props(D, D.fr)
    return D


if __name__ == '__main__':
    import sys
    import time
    for n in sys.argv[1:]:
        t = time.time()
        D = build(n)
        print(n, '조각', len(D.items), '삼각형', sum(sum(len(f) - 2 for f in i['p'].faces) for i in D.items), '%.1f초' % (time.time() - t))
        c = {}
        for i in D.items:
            c[i['tag']] = c.get(i['tag'], 0) + sum(len(f) - 2 for f in i['p'].faces)
        print('  ', c)
