"""조각을 모으는 상자와, 겉면 함수에서 조각을 떼어 내는 함수들."""
import math
import numpy as np
import form
from kit import *


class Hold(Bag):
    """발칸의 Bag에 겉면 이름(skin)과 좌우 짝(both)을 더한 것."""
    pairs = 0

    def add(self, p, mat='paint', bone='body', share=None, tag='', uv=None, skin=None, sym=None):
        it = dict(p=p, mat=mat, bone=bone, share=share, tag=tag, uv=uv, skin=skin)
        if sym is not None:
            it['sym'] = sym
        self.items.append(it)
        return p

    def both(self, p, mat='paint', bone='body', share=None, tag='', skin=None):
        """왼쪽 것과, 그것을 뒤집은 오른쪽 것. 뼈 이름이 _l로 끝나면 오른쪽은 _r."""
        Hold.pairs += 1
        k = None if share else Hold.pairs
        self.add(p, mat, bone, share, tag, None, skin, k)
        self.add(p.copy().mirror(), mat, bone[:-2] + '_r' if bone.endswith('_l') else bone, share, tag, None, skin, k)
        return p

    def many(self, p, places, mat='paint', bone='body', share=None, tag='', skin=None):
        for R, t in places:
            q = p.copy()
            q.co = q.co @ np.asarray(R).T + np.asarray(t)
            self.add(q, mat, bone, share, tag, None, skin)

    def rivets(self, pts, d, r=0.006, h=0.003, mat='paint', bone='body'):
        d = np.asarray(d, float)
        self.many(rivet(r, h, 8), [(look(d[i] if d.ndim > 1 else d), c) for i, c in enumerate(pts)], mat, bone, 'rivet%d_%d' % (round(r * 1e4), round(h * 1e4)))

    def many2(self, p, places, mat='paint', bone='body', share=None, tag=''):
        """여러 자리에, 좌우 모두."""
        for R, t in places:
            q = p.copy()
            q.co = q.co @ np.asarray(R).T + np.asarray(t)
            self.both(q, mat, bone, share, tag)


def sheet(P, flip=False, smooth=40.0):
    """점의 격자 (m, n, 3)를 얇은 면 하나로."""
    m, n = P.shape[:2]
    fs = []
    for i in range(m - 1):
        for j in range(n - 1):
            f = (i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)
            fs.append(f[::-1] if flip else f)
    return weld(Piece(P.reshape(-1, 3), fs, smooth))


def weld(p, d=1e-6):
    """같은 자리의 점을 붙이고 찌부러진 면을 버림."""
    q = np.round(p.co / max(d, 1e-9)).astype(np.int64)
    _, at, inv = np.unique(q, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    fs = []
    for f in p.faces:
        g = []
        for v in f:
            k = int(inv[v])
            if not g or g[-1] != k:
                g.append(k)
        if len(g) > 1 and g[0] == g[-1]:
            g.pop()
        if len(set(g)) > 2:
            fs.append(tuple(g))
    return Piece(p.co[at], fs, p.smooth)


def shell(outer, inner, smooth=40.0):
    """겉과 안의 두 격자를 가장자리까지 막아 두께가 있는 판으로(닫힌 덩어리)."""
    m, n = outer.shape[:2]
    a = sheet(outer, smooth=smooth)
    co = np.vstack([outer.reshape(-1, 3), inner.reshape(-1, 3)])
    k = m * n
    fs = []
    for i in range(m - 1):
        for j in range(n - 1):
            f = (i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)
            fs.append(f)
            fs.append(tuple(k + v for v in f[::-1]))
    rim = [(0, j) for j in range(n)] + [(i, n - 1) for i in range(1, m)] + [(m - 1, j) for j in range(n - 2, -1, -1)] + [(i, 0) for i in range(m - 2, -1, -1)]
    q = [i * n + j for i, j in rim]
    for u, v in zip(q[:-1], q[1:]):
        fs.append((v, u, k + u, k + v))
    return solid(weld(Piece(co, fs, smooth)))


def solid(p):
    """닫힌 덩어리의 겉이 밖을 보게."""
    v = 0.0
    for f in p.faces:
        a = p.co[f[0]]
        for i in range(1, len(f) - 1):
            v += a @ np.cross(p.co[f[i]], p.co[f[i + 1]])
    if v < 0:
        p.faces = [f[::-1] for f in p.faces]
    return p


def ribbon(P, N, w, h=0.0012, closed=True, smooth=60):
    """면 위의 길 P(법선 N)를 따라 놓은 납작한 띠(판의 틈, 테두리). h만큼 떠 있음."""
    P, N = np.asarray(P, float), np.asarray(N, float)
    n = len(P)
    T = np.roll(P, -1, 0) - np.roll(P, 1, 0)
    if not closed:
        T[0], T[-1] = P[1] - P[0], P[-1] - P[-2]
    S = np.cross(N, T)
    S /= np.maximum(np.linalg.norm(S, axis=1), 1e-9)[:, None]
    A, B = P + S * w / 2 + N * h, P - S * w / 2 + N * h
    co = np.vstack([A, B])
    fs = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n if closed else n - 1)]
    p = Piece(co, fs, smooth)
    q = p.faces[0]
    c = np.cross(p.co[q[1]] - p.co[q[0]], p.co[q[2]] - p.co[q[0]])
    if c @ N[0] < 0:
        p.faces = [f[::-1] for f in p.faces]
    return p


def top_of(z0, belly=False):
    """동체의 등(또는 배) 가운데를 따라 놓은 자리: f(앞뒤 z, 가운데에서 옆으로 간 길이 c, 띄움 o)."""
    L = np.linalg.norm(np.diff(form.ring(z0, 385), axis=0), axis=1).sum()

    def f(z, c, o=0.0):
        z, c, o = np.broadcast_arrays(np.asarray(z, float), np.asarray(c, float), np.asarray(o, float))
        g = lambda z, c: form.body(z, np.clip(1 - np.abs(c) / L if belly else np.abs(c) / L, 0, 1)) * np.stack([np.where(c < 0, -1.0, 1.0), np.ones_like(c), np.ones_like(c)], -1)
        n = np.cross(g(z, c + 0.008) - g(z, c - 0.008), g(z + 0.01, c) - g(z - 0.01, c))
        n = unit(np.where((n[..., 1:2] < 0) != belly, -n, n))
        return g(z, c) + n * o[..., None]
    return f


def flank(z, y, o=0.0):
    """동체 왼쪽 옆면에 놓은 자리: 앞뒤 z, 높이 y, 띄움 o."""
    z, y, o = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float), np.asarray(o, float))
    return np.array([on_body(float(a), float(b), 1, float(c))[0] for a, b, c in zip(z.ravel(), y.ravel(), o.ravel())]).reshape(z.shape + (3,))


def plate(b, f, u, v, hu, hv, n=2.0, skin=None, screws=12, h=0.0028, mat='skin_edge', both=True, inset=0.016, k=36, bone='body'):
    """겉면 f(u, v, 띄움)에 나사로 붙인 둥근 판: 가운데 (u, v), 반폭 (hu, hv), 모난 정도 n(2면 타원). 둘레에 가는 틈."""
    p = lambda v_: np.sign(v_) * np.abs(v_) ** (2 / n)
    d = np.linspace(0, 2 * math.pi, 4001)                              # (둘레를 고르게 나눔: 곧은 변의 가운데도 굽은 겉면을 따라가게)
    L = np.concatenate([[0], np.cumsum(np.hypot(np.diff(hu * p(np.cos(d))), np.diff(hv * p(np.sin(d)))))])
    k = int(np.clip(round(L[-1] / 0.020), k, 84))
    t = np.interp(np.arange(k) * L[-1] / k, L, d)
    cu, cv = p(np.cos(t)), p(np.sin(t))
    q = lambda d, o: f(u + (hu + d) * cu, v + (hv + d) * cv, o)
    m = max(3, int(round(max(hu, hv) / 0.032)))
    R = [q(0.0, -0.0010), q(0.0, h - 0.0005), q(-0.0012, h)] + [f(u + hu * cu * a, v + hv * cv * a, h) for a in 1 - np.arange(1, m) / m]
    co = np.vstack(R + [f(np.array([u]), np.array([v]), h)])
    fs = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(len(R) - 1) for j in range(k)]
    fs += [((len(R) - 1) * k + j, (len(R) - 1) * k + (j + 1) % k, len(co) - 1) for j in range(k)]
    o = f(np.array([u]), np.array([v]), 0.01)[0] - f(np.array([u]), np.array([v]), 0.0)[0]
    g = fs[-1]
    if np.cross(co[g[1]] - co[g[0]], co[g[2]] - co[g[0]]) @ o < 0:
        fs = [x[::-1] for x in fs]
    P, N = q(0.0022, 0.0), unit(q(0.0022, 0.01) - q(0.0022, 0.0))
    a = np.vstack([q(-inset, 0.0), q(-inset, 0.0)[:1]])
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(a, axis=0), axis=1))])
    w = (np.arange(screws) + 0.5) * L[-1] / max(screws, 1)
    tt = np.interp(w, L, np.append(t, 2 * math.pi))
    su, sv = u + (hu - inset) * p(np.cos(tt)), v + (hv - inset) * p(np.sin(tt))
    S, M = f(su, sv, h - 0.0002), unit(f(su, sv, 0.01) - f(su, sv, 0.0))
    put = b.both if both else (lambda p_, m_, bo, sh, tg, sk: b.add(p_, m_, bo, sh, tg, None, sk))
    put(Piece(co, fs, 40), mat, bone, None, '', skin if mat.startswith('skin_edge') else None)
    put(ribbon(P, N, 0.0046, 0.0022), 'gap', bone, None, 'flat', None)
    for sd in (1, -1) if both else (1,):
        if screws:
            b.rivets(list(S * [sd, 1, 1]), M * [sd, 1, 1], 0.0052, 0.0014, 'skin_rivet' if skin else mat, bone)


def hermite(a, ta, b, tb, n):
    """a에서 ta로 떠나 b에 tb로 닿는 곡선의 점들. 배열도 됨."""
    t = np.linspace(0, 1, n).reshape((-1,) + (1,) * np.ndim(a))
    return (2 * t ** 3 - 3 * t ** 2 + 1) * a + (t ** 3 - 2 * t ** 2 + t) * ta + (-2 * t ** 3 + 3 * t ** 2) * b + (t ** 3 - t ** 2) * tb


def unit(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)


def bar(a, b, n, w=0.034, h=0.020, sink=0.35, end=0.0, bev=0.003):
    """a에서 b까지 놓은 네모 막대: 폭 w는 면을 따라, 높이 h는 법선 n 쪽으로(그 가운데 sink는 면 아래)."""
    a, b, n = np.array(a, float), np.array(b, float), np.array(n, float)
    z = unit(b - a)
    a, b = a - z * end, b + z * end
    p = box(w, h, np.linalg.norm(b - a), bev)
    y = unit(n - z * (n @ z))
    x = np.cross(y, z)
    p.co = p.co @ np.stack([x, y, z], 1).T + (a + b) / 2 + y * h * (0.5 - sink)
    return p


def on_body(Z, y, side=1, off=0.0):
    """동체 옆면의 점과 법선: 자리 Z, 높이 y."""
    s = form.side_s(Z, y)
    p = form.body(Z, s)
    e = 0.01
    dz = form.body(Z + e, s) - form.body(Z - e, s)
    ds = form.body(Z, min(s + 0.004, 1)) - form.body(Z, max(s - 0.004, 0))
    n = unit(np.cross(ds, dz))
    if n[0] < 0 and abs(n[0]) > 0.02:
        n = -n
    q = p + n * off
    return q * [side, 1, 1], n * [side, 1, 1]


def body_path(pts, side=1, off=0.0):
    """동체 옆면 위의 길 (Z, y)들을 점과 법선으로."""
    r = [on_body(z, y, side, off) for z, y in pts]
    return np.array([p for p, _ in r]), np.array([n for _, n in r])


def round_path(z0, z1, y0, y1, r, k=6, step=0.05):
    """모서리가 둥근 네모의 길 (Z, y): 곧은 데도 step마다 점을 둠."""
    c = rrect(abs(z1 - z0), abs(y1 - y0), r, k, (z0 + z1) / 2, (y0 + y1) / 2)
    out = []
    for a, b in zip(c, c[1:] + c[:1]):
        n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / step))
        out += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n)]
    return out


def superpts(a, b, n, k):
    """반지름 a(첫째), b(둘째)인 둥근 네모(초타원)의 점들."""
    t = np.linspace(0, 2 * math.pi, k + 1)[:-1]
    f = lambda v: np.sign(v) * np.abs(v) ** (2 / n)
    return list(zip(a * f(np.cos(t)), b * f(np.sin(t))))
