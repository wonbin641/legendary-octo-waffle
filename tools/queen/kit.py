"""여왕벌을 짓는 데 함께 쓰는 것: 점마다의 자료(자리, 법선, 재질, 그늘, 뼈)를 모으는 그릇과, 식으로 된 겉면을 그물로 바꾸는 함수들.
틀: +z가 앞, +x가 여왕벌의 왼쪽, y가 위. 길이는 게임의 1.25배 전 단위(머리 너비 0.69)."""
import numpy as np

def nz(v):
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)
def sm(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def smin(a, b, k):
    """둘을 부드럽게 합친 거리"""
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)
def rot(axis, a):
    x, y, z = nz(np.asarray(axis, float)); c, s = np.cos(a), np.sin(a); C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])

class Mesh:
    """한 벌: 점의 자료를 이어 붙여요. c: 재질 번호, 그늘, 남는 둘 · b, w: 뼈 넷과 그 몫 · x: 부위마다 뜻이 다른 넷"""
    def __init__(s): s.P, s.N, s.U, s.C, s.B, s.W, s.X, s.I, s.g, s.n = [], [], [], [], [], [], [], [], [], 0
    def add(s, P, N, U, I, kind, bones, w=None, x=None, a=0.0, b=0.0, group=0):
        P = np.asarray(P, float).reshape(-1, 3); n = len(P); N = nz(np.asarray(N, float).reshape(-1, 3)); U = np.asarray(U, float).reshape(-1, 2); I = np.asarray(I, int).reshape(-1, 3)
        # every triangle turned the way its points' normals look (counter-clockwise seen from outside; pack.py turns them for Godot), the empty ones left out
        fn = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); ok = np.linalg.norm(fn, axis=1) > 1e-10; I, fn = I[ok], fn[ok]
        turn = (fn * (N[I[:, 0]] + N[I[:, 1]] + N[I[:, 2]])).sum(1) < 0; I = I.copy(); I[turn] = I[turn][:, ::-1]
        c = np.zeros((n, 4)); c[:, 0] = kind; c[:, 1] = 1.0; c[:, 2] = a; c[:, 3] = b
        B = np.zeros((n, 4)); W = np.zeros((n, 4)); bones = np.atleast_1d(bones)
        for k in range(len(bones)): B[:, k] = bones[k]
        if w is None: W[:, 0] = 1.0
        else: w = np.asarray(w, float).reshape(n, -1); W[:, :w.shape[1]] = w; W /= W.sum(1, keepdims=True) + 1e-12
        X = np.zeros((n, 4));
        if x is not None: x = np.asarray(x, float).reshape(n, -1); X[:, :x.shape[1]] = x
        for l, v in ((s.P, P), (s.N, N), (s.U, U), (s.C, c), (s.B, B), (s.W, W), (s.X, X)): l.append(v)
        s.I.append(I + s.n); s.g.append(np.full(n, group)); s.n += n
    def done(s):
        return {k: np.concatenate(v) for k, v in dict(P=s.P, N=s.N, U=s.U, C=s.C, B=s.B, W=s.W, X=s.X, I=s.I, g=s.g).items()}

def quads(nu, nv):
    i, j = np.meshgrid(np.arange(nu - 1), np.arange(nv - 1), indexing='ij'); a = (i * nv + j).ravel(); return np.concatenate([np.stack([a, a + nv, a + nv + 1], 1), np.stack([a, a + nv + 1, a + 1], 1)])
def surface(f, us, vs, e=1e-4):
    """식 f(u, v) -> 자리 를 그물로: 자리, 법선, (u, v), 삼각형. 극점처럼 눌린 곳의 법선은 바로 옆에서 가져와요"""
    us, vs = np.asarray(us, float), np.asarray(vs, float); U, V = np.meshgrid(us, vs, indexing='ij'); P = f(U, V)
    def nrm(U, V): return np.cross(f(U + e, V) - f(U - e, V), f(U, V + e) - f(U, V - e))
    N = nrm(U, V); l = np.linalg.norm(N, axis=-1); bad = l < 1e-3 * np.median(l) + 1e-16
    if bad.any():
        for A, B in ((U, V + np.sign(vs.mean() - V) * (vs.max() - vs.min()) * 3e-3), (U + np.sign(us.mean() - U) * (us.max() - us.min()) * 3e-3, V)): N2 = nrm(A, B); ok = bad & (np.linalg.norm(N2, axis=-1) > 1e-3 * np.median(l)); N[ok] = N2[ok]; bad = bad & ~ok
    return P, nz(N), np.stack([U, V], -1), quads(len(us), len(vs))
def facing(P, N, c):
    """법선이 점 c의 바깥을 보게"""
    return N * np.sign(((P - c) * N).sum(-1, keepdims=True) + 1e-15)

def spline(pts, n, closed=False):
    """점들을 지나는 매끈한 곡선 위의 n점 (길이로 고르게)"""
    from scipy.interpolate import CubicSpline
    pts = np.asarray(pts, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1) ** 0.5)]; cs = CubicSpline(d, pts, bc_type='natural'); t = np.linspace(0, d[-1], 2000); q = cs(t); l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
    return cs(np.interp(np.linspace(0, l[-1], n), l, t)), l[-1]
def tube(path, rad, sides, flat=None, caps=True, up=(0, 0, 1)):
    """곡선을 따라가는 관: 틀이 비틀리지 않게 옮겨 가요. rad: 점마다의 굵기(하나면 둥글게, 둘이면 납작하게: 옆, 위). 끝은 둥글게 여며요"""
    path = np.asarray(path, float); n = len(path); T = nz(np.gradient(path, axis=0)); rad = np.asarray(rad, float); rad = np.full(n, float(rad)) if rad.ndim == 0 else rad; rad = np.stack([rad, rad], 1) if rad.ndim == 1 else rad
    a = np.asarray(up, float); x = nz(np.cross(a, T[0]) if abs(nz(a) @ T[0]) < 0.95 else np.cross([1.0, 0.2, 0], T[0])); X = [x]
    for i in range(1, n): x = X[-1] - T[i] * (X[-1] @ T[i]); X.append(nz(x))
    X = np.array(X); Y = np.cross(T, X); rings = [(path[i], X[i], Y[i], T[i], rad[i], 0.0) for i in range(n)]
    if caps:   # (a round end: three smaller rings and a point)
        def cap(i, s): return [(path[i] + s * T[i] * rad[i].min() * np.sin(q), X[i], Y[i], T[i], rad[i] * np.cos(q), s * np.sin(q)) for q in (0.55, 1.05, 1.4, np.pi / 2)]
        rings = cap(0, -1)[::-1] + rings + cap(n - 1, 1)
    th = np.linspace(0, 2 * np.pi, sides + 1); P, N, U = [], [], []; l = 0.0; was = rings[0][0]; mr = float(rad.mean())
    slope = np.gradient(rad.mean(1)) / (np.linalg.norm(np.gradient(path, axis=0), axis=1) + 1e-9); k0 = 4 if caps else 0
    for k, (c, x, y, t, r, e) in enumerate(rings):
        l += np.linalg.norm(c - was); was = c; d = np.cos(th)[:, None] * x + np.sin(th)[:, None] * y; P.append(c + np.cos(th)[:, None] * x * r[0] + np.sin(th)[:, None] * y * r[1])
        q = np.cos(th)[:, None] * x / max(r[0], 1e-6) + np.sin(th)[:, None] * y / max(r[1], 1e-6); q = nz(q); i = k - k0; s = slope[i] if 0 <= i < n else 0.0
        N.append(nz(q * np.sqrt(max(0.0, 1 - e * e)) + t * (e if abs(e) > 0 else -s))); U.append(np.stack([np.full(sides + 1, l), th * mr], 1))
    return np.concatenate(P), np.concatenate(N), np.concatenate(U), quads(len(rings), sides + 1), np.array([r[0] for r in rings])
def ball(c, r, nu=20, nv=12):
    r = np.asarray(r, float) * np.ones(3); P, N, U, I = surface(lambda u, v: np.stack([np.cos(u) * np.sin(v), np.cos(v), np.sin(u) * np.sin(v)], -1), np.linspace(0, 2 * np.pi, nu + 1), np.linspace(0, np.pi, nv + 1)); d = P.copy(); return np.asarray(c) + P * r, nz(d / r), U, I
def lathe(prof, n, ratio=1.0, arc=None):
    """옆선(반지름, 높이)을 y축으로 돌린 것. ratio: 앞뒤로 납작한 정도"""
    prof = np.asarray(prof, float); th = np.linspace(0, 2 * np.pi, n + 1); d = np.gradient(prof, axis=0); nn = np.stack([d[:, 1], -d[:, 0]], 1); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(prof, axis=0), axis=1))]
    c, s = np.sin(th), np.cos(th); P = np.stack([prof[:, :1] * c, np.repeat(prof[:, 1:2], n + 1, 1), prof[:, :1] * s * ratio], -1); N = nz(np.stack([nn[:, :1] * c, np.repeat(nn[:, 1:2], n + 1, 1), nn[:, :1] * s / ratio], -1))
    U = np.stack([np.repeat(th[None], len(prof), 0) * max(prof[:, 0].mean(), 0.01), np.repeat(L[:, None], n + 1, 1)], -1); return P, N, U, quads(len(prof), n + 1)

CUBE = [((0, 0, 1), (1, 0, 0), (0, 1, 0)), ((0, 0, -1), (-1, 0, 0), (0, 1, 0)), ((1, 0, 0), (0, 0, -1), (0, 1, 0)), ((-1, 0, 0), (0, 0, 1), (0, 1, 0)), ((0, 1, 0), (1, 0, 0), (0, 0, -1)), ((0, -1, 0), (1, 0, 0), (0, 0, 1))]
def cubed(F, c, n, R, faces=range(6), lo=0.02, hi=1.2):
    """가운데 c에서 보아 별 모양인 덩어리(안쪽이 음수인 식 F)의 겉면을, 주사위 여섯 면에서 쏜 살로 찾아요: 털이 고르게 나도록 어디서나 비슷한 크기의 칸. 면마다 제 (u, v)"""
    out = []
    for f in faces:
        a, x, y = [np.array(q, float) for q in CUBE[f]]; t = np.tan(np.linspace(-1, 1, n + 1) * np.pi / 4); X, Y = np.meshgrid(t, t, indexing='ij'); D = nz(a + X[..., None] * x + Y[..., None] * y); A = np.full(X.shape, lo); B = np.full(X.shape, hi)
        for _ in range(44): m = (A + B) / 2; ins = F(c + D * m[..., None]) < 0; A = np.where(ins, m, A); B = np.where(ins, B, m)
        P = c + D * A[..., None]; e = 1e-4; N = np.stack([F(P + e * np.eye(3)[k]) - F(P - e * np.eye(3)[k]) for k in range(3)], -1)
        s = np.linspace(-1, 1, n + 1) * np.pi / 4 * R; U = np.stack(np.meshgrid(s, s, indexing='ij'), -1) + np.array([f * 1.37, f * 0.71]); out.append((P, nz(N), U, quads(n + 1, n + 1), f))
    return out
