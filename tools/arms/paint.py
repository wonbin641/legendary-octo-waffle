"""장갑의 그림: 칸마다 손의 어디인지 재고, 조각(천·가죽·고무)과 솔기·바늘땀·주름을 높이로 새겨 기울기 그림과 색 그림을 만든다"""
from unfold import *
import cv2, rast, sys
from scipy.ndimage import map_coordinates, distance_transform_edt as edt, gaussian_filter
S_ = 2048; mm = 1e-3
def noise(P, scale, seed=0, oct=1, gain=.5):
    """3차원 물결 잡음(-1..1쯤): scale은 무늬 하나의 크기(m)"""
    rng = np.random.default_rng(seed); g = rng.normal(size=(48, 48, 48)).astype(np.float32); o = np.zeros(len(P), np.float32); a = 1.; t = 0
    for k in range(oct): o += a * map_coordinates(g, (P / scale * 2 ** k + 17.3 * k).T, order=1 if oct > 2 else 3, mode='grid-wrap').astype(np.float32); t += a * a; a *= gain
    return o / np.sqrt(t) / .62
def cells(P, scale, seed=0):
    """가죽 결: 가까운 씨앗 둘까지의 거리 차(0이면 골, 클수록 알갱이의 한가운데)"""
    from scipy.spatial import cKDTree; rng = np.random.default_rng(seed); lo, hi = P.min(0) - scale, P.max(0) + scale; n = int(np.prod((hi - lo) / scale)); n = min(n, 4000000); p = lo + rng.random((n, 3)) * (hi - lo); t = cKDTree(p); d, _ = t.query(P, k=2, workers=1); return ((d[:, 1] - d[:, 0]) / scale).astype(np.float32)
def poly_sdf(pts, X, Z, r=.1, box=(-90, 90, -70, 210), smooth=True):
    """평면(mm)에 그린 닫힌 곡선까지의 거리(안쪽이 +, mm)"""
    from scipy.interpolate import CubicSpline; q = np.array(pts, float)
    if smooth: c = np.r_[q, q[:1]]; s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1) ** .5)]; q = CubicSpline(s, c, bc_type='periodic')(np.linspace(0, s[-1], 600))
    w, h = int((box[1] - box[0]) / r), int((box[3] - box[2]) / r); im = np.zeros((h, w), np.uint8); cv2.fillPoly(im, [np.round((q - [box[0], box[2]]) / r).astype(np.int32)], 1); d = (edt(im) - edt(1 - im)) * r; return map_coordinates(d.astype(np.float32), [(Z - box[2]) / r, (X - box[0]) / r], order=1, mode='nearest')
def uvlow():
    """그림에 앉힌 자리: 0단계 네모의 모서리마다. 한 번 만들어 적어 둠"""
    fn = 'w/uv.npz'
    import os
    if os.path.exists(fn) and '--uv' not in sys.argv: return dict(np.load(fn))
    L = labels(); E = extras(); g = np.load('w/sleeve.npz') if os.path.exists('w/sleeve.npz') else None; parts = [('glove', skin(CX, 1)[:len(U)] * 0 + CX, Q0, L, None, {0: 1., 1: .74})]
    for k, dens in (('guard', .95), ('strap', .75), ('tab', .95), ('pull', 1.)):
        on, H, q, i = E[k]; P = lift(on, H, REST); nu = {'guard': 88, 'strap': 120, 'tab': 64, 'pull': 26}[k]; nv = len(H) // nu; X = P.reshape(nv, nu, 3)
        if k == 'strap': X = np.concatenate([X, X[:, :1]], 1); nu += 1; q = grid(nu, nv, False, True)
        lu = np.linalg.norm(np.diff(X, axis=1), axis=2).mean(0); lv = np.percentile(np.linalg.norm(np.diff(X, axis=0), axis=2), 80, axis=1); uu = np.broadcast_to(np.r_[0, np.cumsum(lu)], (nv, nu)).ravel(); vv = np.broadcast_to(np.r_[0, np.cumsum(lv)][:, None], (nv, nu)).ravel(); parts.append((k, X.reshape(-1, 3), q, None, (nu, nv, 1., 1., uu, vv), dens))
    nu, nv = 65, 88; uu = np.broadcast_to(np.linspace(0, .245, nu), (nv, nu)).ravel(); vv = np.broadcast_to(np.linspace(0, .340, nv)[:, None], (nv, nu)).ravel(); X = np.c_[uu, vv, uu * 0]; parts.append(('sleeve', X + [1, 0, 0], grid(nu, nv), None, (nu, nv, 1., 1., uu, vv), .56))
    o = unwrap(parts); np.savez(fn, L=L, **o); return dict(np.load(fn))
def sub(uv):
    """네모를 넷으로 나눌 때 모서리의 uv도 나눔(cc와 같은 차례)"""
    m = (uv + np.roll(uv, -1, 1)) / 2; c = np.repeat(uv.mean(1, keepdims=True), 4, 1); return np.stack([uv, m, c, np.roll(m, 1, 1)], 2).reshape(-1, 4, 2)
def rasterise(uv, V, N, q, S=S_, more=()):
    """uv(네모마다 네 모서리)를 그림에 놓고 칸마다 자리·법선(과 더한 것)을 냄"""
    c = uv.reshape(-1, 2) * [S, -S] + [0, S] - .5; T = np.concatenate([np.stack([4 * np.arange(len(q)) + k for k in t], 1) for t in ((0, 1, 2), (0, 2, 3))]); tid, _, bc = rast.raster(np.c_[c, np.zeros(len(c))], T, S, S); m = tid >= 0; t = T[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; ix = q.ravel()[t]; f = lambda A: (A[ix] * (b[..., None] if np.ndim(A) > 1 else b)).sum(1)
    n = f(N); n /= np.linalg.norm(n, axis=1, keepdims=True); return m, f(V), n, [f(A) for A in more], (tid[m] % len(q))
def smin(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def seam(d, run, puff=.32, cut=.42, st=1.7, both=True, seed=0):
    """솔기: d는 솔기까지의 거리(mm, 부호 있음), run은 솔기를 따라 간 길이(mm). 높이와 바늘땀의 자리(0..1)"""
    a = np.abs(d); h = puff * np.exp(-((a - 1.0) / .95) ** 2) - cut * np.exp(-(a / .34) ** 2); s = (np.abs(d - st) if not both else np.abs(a - st)); L = 2.5; t = (run / L) % 1.; on = ss(.0, .16, t) * ss(1., .84, t) if False else np.clip(np.minimum(t, .72 - t) / .10, 0, 1); k = np.clip(1 - (s / .36) ** 2, 0, 1) * on; h = h + .30 * np.sqrt(k) - .16 * np.exp(-(s / .5) ** 2) * (1 - on); return h, np.sqrt(k)
BACK = [(-20, 19), (-28, 36), (-32.5, 54), (-33.5, 72), (-32, 88), (-22, 94), (0, 96), (20, 91), (36, 82), (41, 72), (39.5, 58), (34.5, 40), (29, 26), (20, 20), (2, 17)]      # 손등의 천
HEEL = [(-26, 22), (-38, 40), (-44, 56), (-36, 62), (-24, 50), (-10, 40), (6, 40), (22, 48), (34, 62), (42, 60), (37, 38), (28, 20), (10, 14), (-10, 14)]                  # 손바닥 아래의 덧댄 곳
srgb = lambda *c: np.array(c, np.float32) / 255.
def polar(P):
    """칸마다 가장 가까운 손가락과 그 위의 자리"""
    best = None; out = {}
    for f in range(1, 6):
        s, up, sd, r = along(P, f); d = r + np.where(s < 0, 1., 0) * .03 + np.maximum(-s, 0)
        if best is None: best = d.copy(); F = np.full(len(P), f); O = [s, up, sd, r]; continue
        m = d < best; best[m] = d[m]; F[m] = f; O = [np.where(m, a, b) for a, b in zip((s, up, sd, r), O)]
    return F, *O
def strokes(P, N, seed, items):
    """주름: (한가운데, 길이 방향, 깊이 방향(법선), 길이, 폭, 높이) 하나마다 골 하나와 그 옆의 언덕 둘"""
    from scipy.spatial import cKDTree; t = cKDTree(P); h = np.zeros(len(P), np.float32); rng = np.random.default_rng(seed)
    for c, d, n, l, w, a in items:
        i = np.asarray(t.query_ball_point(c, l * .62), int)
        if not len(i): continue
        v = P[i] - c; n = nz(n); d = nz(d - n * (d @ n)); x = v @ d; ac = np.cross(n, d); y = v @ ac; y = y - .35 * (x * x) / l * rng.choice([-1, 1]) * rng.random(); m = (N[i] @ n > .25); e = np.clip(1 - (2 * x / l) ** 2, 0, 1) ** 1.5; q = y / w; h[i] += (a * e * (.75 * np.exp(-((np.abs(q) - 1.25) / .75) ** 2) - np.exp(-(q / .62) ** 2)) * m).astype(np.float32)
    return h
def folds(P, N, F, s, up, sd):
    """관절과 엄지 밑, 손목의 주름을 뿌림"""
    rng = np.random.default_rng(11); it = []; bon = lambda f, k: S('finger%d-%d' % (f, k))
    def drop(sel, n, dirf, l, w, a):
        i = np.where(sel)[0]
        if not len(i): return
        for j in rng.choice(i, n): it.append((P[j], dirf(j) + rng.normal(size=3) * .16, N[j], l * rng.uniform(.6, 1.35), w * rng.uniform(.7, 1.4), a * rng.uniform(.5, 1.2)))
    for f in range(1, 6):
        o = [0, LEN[f][0], sum(LEN[f][:2])]
        for k in (1, 2):
            a = AX[bon(f, k + 1)][0]; drop((F == f) & (np.abs(s - o[k]) < .0055) & (up < .35), 13 if f > 1 else 18, lambda j, a=a: a * (1 if abs(sd[j]) < .8 else .3) + AX[bon(f, k + 1)][1] * (0 if abs(sd[j]) < .8 else 1.), .013, .00075, .00042)
    z = np.array([0, 0, 1.]); drop((F == 1) & (s < .012) & (s > -.02), 34, lambda j: nz(np.cross(N[j], AX[bon(1, 1)][2])) , .021, .0011, .00055)
    web = np.array([-.040, .008, .074]); r = np.linalg.norm(P - web, axis=1); drop((r < .026) & (r > .006), 30, lambda j: nz(np.cross(N[j], P[j] - web)), .019, .0011, .00055)
    drop(np.abs(P[:, 2] - .020) < .009, 44, lambda j: nz(np.cross(N[j], z)), .026, .0012, .00060); drop((P[:, 2] < -.017) & (P[:, 2] > -.05), 46, lambda j: nz(np.cross(N[j], z)) + z * rng.normal() * .3, .030, .0017, .00080)
    drop((N[:, 1] > .5) & (P[:, 2] > .035) & (P[:, 2] < .1) & (np.abs(P[:, 0]) < .04), 40, lambda j: np.array([1., 0, .5 * rng.normal()]), .024, .0010, .00040); return it
def glove_maps(P, N, lab):
    """장갑의 칸마다 높이(mm), 색, 윤기"""
    n = len(P); X, Y, Z = P.T / mm; dors = lab == 0; F, s, up, sd, r = polar(P); wf = ss(.0, .010, s) * (F > 0); th = np.arctan2(np.abs(sd), up); arc = th * r / mm; sm = s / mm; fin = (F > 1) & (sm > 6) | (F == 1) & (sm > 2)
    H = np.zeros(n, np.float32); C = np.tile(srgb(41, 42, 46), (n, 1)); G = np.full(n, .36, np.float32); ST_ = np.zeros(n, np.float32)
    grain = cells(P, 1.15 * mm, 1); n1 = noise(P, 14 * mm, 2, 4); n2 = noise(P, 2.2 * mm, 3, 3); n3 = noise(P, .55 * mm, 4, 1)
    H += (.060 * np.clip(grain * 2.2, 0, 1) - .030).astype(np.float32)                                         # 가죽 결
    # 손등의 천: 신축성 있는 짜임
    d = np.where(N[:, 1] < .35, poly_sdf(BACK, X, Z), -30.); a = ss(-.15, .25, d); w1 = np.sin(2 * np.pi * (X + .5 * Z) / 1.05) * np.sin(2 * np.pi * (.5 * X - Z) / 1.05); knit = .085 * w1 + .02 * n3
    H = H * (1 - a) + (knit - .30 + .34 * np.exp(-(np.clip(d, 0, 9) / 2.6) ** 1.5) * 0) * a; C = C * (1 - a)[:, None] + (srgb(70, 74, 80) * (1 + .13 * w1 + .05 * n1)[:, None]) * a[:, None]; G = G * (1 - a) + .10 * a
    e = np.gradient(np.zeros(2)); run = np.arctan2(Z - 57, X - 2) * 42; h, st = seam(d + 1.15, run); k = (np.abs(d) < 6); H += h * k * (np.abs(d + 1.15) < 5); ST_ = np.maximum(ST_, st * k)
    # 손가락 옆 솔기: 등 조각과 손바닥 조각이 만나는 곳
    side = (np.pi / 2 - th) * r / mm + np.where(F == 1, .4, .2); gate = ss(6, 11, sm) * (sm < 200); Lf = np.array([0] + [sum(LEN[f]) for f in range(1, 6)])[F] / mm; h, st = seam(side, sm, .26, .40); gate = gate * ss(Lf + 1.5, Lf - 5, sm); H += h * gate * (np.abs(side) < 5); ST_ = np.maximum(ST_, st * gate * (np.abs(side) < 5) * .9)
    # 손바닥 쪽: 부드러운 스웨이드
    pal = np.where(fin, ss(.3, -.3, side), ss(-.05, .22, N[:, 1])); pal = pal * (1 - a); C = C * (1 - pal)[:, None] + srgb(63, 58, 54) * (1 + .05 * n1 + .05 * n2)[:, None] * pal[:, None]; G = G * (1 - pal) + .10 * pal; H += (.05 * n2) * pal
    d = np.where(N[:, 1] > -.1, poly_sdf(HEEL, X, Z), -30.); H += .75 * ss(-.5, 1.1, d) * (d > -3); h, st = seam(d - 1.6, np.arctan2(Z - 30, X) * 30, .10, .12, both=False); H += h * (np.abs(d - 1.6) < 4); ST_ = np.maximum(ST_, st * (np.abs(d - 1.6) < 4) * .8); q = ss(-.2, .4, d); C = C * (1 - q)[:, None] + srgb(50, 47, 45) * (1 + .06 * n1)[:, None] * q[:, None]
    # 손가락 등의 고무판(첫째·둘째 마디)과 관절의 주름 골
    for f in range(1, 6):
        o = [0, LEN[f][0] / mm, sum(LEN[f][:2]) / mm, sum(LEN[f]) / mm]; m = F == f; sc = {1: 1.12, 2: 1., 3: 1.04, 4: .98, 5: .82}[f]
        for k in ((1, 2) if f > 1 else ()):
            c = (o[k - 1] * .42 + o[k] * .58) if k == 1 and f > 1 else (o[k - 1] + o[k]) / 2; hl = {1: 7.4, 2: 5.6}[k] * sc if f > 1 else 8.0; hw = {1: 5.3, 2: 4.6}[k] * sc; u = sm - c; v = arc; rr_ = 2.2; q = np.maximum(np.abs(u) - hl + rr_, 0); w = np.maximum(np.abs(v) - hw + rr_ + .16 * np.clip(u, 0, 9), 0); d = np.where(m & (up > -.2), rr_ - np.hypot(q, w), -9.); a = ss(-.12, .2, d); H = H * (1 - a) + a * (1.15 * rnd(np.maximum(d, 0), 1.0) + .32 * np.clip(1 - np.abs(np.abs(u) - hl * .36) / 1.0, 0, 1) * 0 - .34 * np.exp(-((np.abs(v) - hw * .42) / .42) ** 2) * (np.abs(u) < hl * .66)); C = C * (1 - a)[:, None] + srgb(29, 30, 33) * (1 + .05 * n1)[:, None] * a[:, None]; G = G * (1 - a) + .46 * a
        for k in (1, 2):
            u = sm - o[k]; a = m * ss(.02, .4, up) * ss(5.8, 4.2, np.abs(u)) * (1 if f > 1 else 1.); H = H * (1 - a) + a * (.42 * (np.cos(2 * np.pi * u / 2.45)) * ss(5.8, 3.2, np.abs(u)) + .02 * n2); C = C * (1 - .85 * a)[:, None] + srgb(60, 62, 67) * (1 + .04 * n1)[:, None] * (.85 * a)[:, None]; G = G * (1 - a) + .16 * a
    # 엄지와 검지 사이의 덧댄 가죽
    web = np.array([-41.5, 7., 74.]); d = 22. + 1.3 * n1 * 0 - np.linalg.norm((P / mm - web) * [1., 1.05, .92], axis=1); a = ss(-.1, .5, d); H += .50 * a; q = np.cross(np.array([.78, 0, -.62]), [0, 1, 0]); run = np.arctan2(P[:, 1] / mm - 7, (P / mm - web) @ q) * 21; h, st = seam(d - 1.7, run, .10, .10, both=False); H += h * (np.abs(d - 1.7) < 4); ST_ = np.maximum(ST_, st * (np.abs(d - 1.7) < 4)); C = C * (1 - a)[:, None] + srgb(58, 54, 51) * (1 + .06 * n1 + .05 * n2)[:, None] * a[:, None]; G = G * (1 - a) + .13 * a
    # 손목 덮개: 네오프렌
    a = ss(15, 11.5, Z + 1.5 * np.sin(X / 9)); H = H * (1 - a) + a * (.02 * n3 + .03 * np.sin(2 * np.pi * Z / 1.3) * np.sin(2 * np.pi * np.arctan2(Y - 8, X) * 26 / 1.3 / 6.2832 * 6.2832)); C = C * (1 - a)[:, None] + srgb(52, 54, 59) * (1 + .05 * n1)[:, None] * a[:, None]; G = G * (1 - a) + .10 * a; d = Z + 1.5 * np.sin(X / 9) - 13.2; h, st = seam(d, np.arctan2(Y - 8, X) * 27, .30, .45); H += h * (np.abs(d) < 5); ST_ = np.maximum(ST_, st * (np.abs(d) < 5))
    H += strokes(P, N, 5, folds(P, N, F, s, up, sd)) / mm * (1 - .75 * ss(.15, .3, G) * (G > .42))
    C = C * (1 - .8 * ST_)[:, None] + srgb(126, 124, 118) * (.8 * ST_)[:, None]; return H.astype(np.float32), C, G, ST_
def slope(m, P, N, H, isl, S=S_):
    """높이(mm)의 기울기를 겉면의 접선 좌표로: 칸마다 (nx, ny)와 접선"""
    I = np.full((S, S), -1, np.int64); I[m] = np.arange(m.sum()); K = np.full((S, S), -1, np.int16); K[m] = isl; y, x = np.where(m); i = np.arange(len(y))
    def nb(dy, dx): yy, xx = np.clip(y + dy, 0, S - 1), np.clip(x + dx, 0, S - 1); j = I[yy, xx]; ok = (j >= 0) & (K[yy, xx] == isl); ok &= np.linalg.norm(P[np.where(ok, j, i)] - P, axis=1) < 1.2e-3; return np.where(ok, j, i)
    r, l, d, u = nb(0, 1), nb(0, -1), nb(1, 0), nb(-1, 0); Pu, Pv = P[r] - P[l], P[d] - P[u]; h = H * mm; hu, hv = h[r] - h[l], h[d] - h[u]; a, b, c = (Pu * Pu).sum(1), (Pu * Pv).sum(1), (Pv * Pv).sum(1); D_ = a * c - b * b; ok = D_ > 1e-22; D_ = np.where(ok, D_, 1); g = ((c * hu - b * hv) / D_)[:, None] * Pu + ((a * hv - b * hu) / D_)[:, None] * Pv; g[~ok] = 0; k = np.linalg.norm(g, axis=1, keepdims=True); g *= np.minimum(1, 2.2 / np.maximum(k, 1e-9))
    n = N - g; n /= np.linalg.norm(n, axis=1, keepdims=True); T = Pu - N * (Pu * N).sum(1, keepdims=True); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9); B = np.cross(N, T); return (n * T).sum(1), (n * B).sum(1), T
def sleeve_geo():
    """소매의 겉면(이음매를 한 번 더 넣은 격자): 자리, 법선, 네모, 둘레·길이(m), 스스로 가리는 그늘"""
    g = np.load('w/sleeve.npz'); nu, nv = int(g['NU']), int(g['NV']); P = g['P']; i = np.arange(nu * nv).reshape(nv, nu); qc = grid(nu, nv, False, False); wrap = np.stack([i[:-1, -1], i[:-1, 0], i[1:, 0], i[1:, -1]], 1); qc = np.concatenate([qc, wrap]); n = vn(P, qc); c = n * np.c_[P[:, :2], 0 * P[:, 2]]
    if c.sum() < 0: n = -n
    from ray import rtcs, TriangleMesh
    sc = rtcs.EmbreeScene(); TriangleMesh(sc, P[tri(qc)].astype(np.float32)); k = 128; ph = np.pi * (3 - np.sqrt(5)) * np.arange(k); r = np.sqrt((np.arange(k) + .5) / k); d0 = np.c_[r * np.cos(ph), r * np.sin(ph), np.sqrt(1 - r * r)]; t = np.cross(n, np.where(np.abs(n[:, 2:]) < .9, [[0, 0, 1.]], [[1., 0, 0]])); t /= np.linalg.norm(t, axis=1, keepdims=True); b = np.cross(n, t); d = d0[None, :, 0, None] * t[:, None] + d0[None, :, 1, None] * b[:, None] + d0[None, :, 2, None] * n[:, None]; o = np.repeat((P + n * 6e-4)[:, None], k, 1).reshape(-1, 3); far = np.asarray(sc.run(o.astype(np.float32), d.reshape(-1, 3).astype(np.float32), dists=np.full(len(o), .05, np.float32), query='OCCLUDED')).reshape(-1, k); ao = (far == -1).mean(1)
    f = lambda A: np.concatenate([A.reshape((nv, nu) + A.shape[1:]), A.reshape((nv, nu) + A.shape[1:])[:, :1]], 1).reshape((-1,) + A.shape[1:]); uu = np.broadcast_to(np.linspace(0, .245, nu + 1), (nv, nu + 1)).ravel(); vv = np.broadcast_to(np.linspace(0, .340, nv)[:, None], (nv, nu + 1)).ravel(); return f(P), f(n), grid(nu + 1, nv), uu, vv, f(ao), nu + 1, nv
def sleeve_maps(P, N, u, v, ao):
    """소매의 천: 능직 바탕에 립스톱 격자, 소맷부리의 단과 여밈 띠, 아래쪽 솔기"""
    n = len(P); U_, V_ = u / mm, v / mm; H = np.zeros(n, np.float32); n1 = noise(P, 22 * mm, 31, 4); n2 = noise(P, 2.4 * mm, 32, 3); n3 = noise(P, .7 * mm, 33, 1); st = np.zeros(n, np.float32)
    g = 6.0; a = np.minimum(np.abs((U_ / g) % 1 - .5), 9) * g; b = np.abs((V_ / g) % 1 - .5) * g; rip = np.maximum(np.exp(-((a - g / 2) / .34) ** 2), np.exp(-((b - g / 2) / .34) ** 2)); H += .055 * rip + .030 * np.sin(2 * np.pi * (U_ + V_) / .98) + .02 * n3; C = srgb(38, 44, 55) * (1 + .09 * n1 + .05 * n2 + .10 * rip)[:, None]; G = np.full(n, .16, np.float32)
    def line(d, run, puff=.22, cut=.34): h, s = seam(d, run, puff, cut); k = np.abs(d) < 6; return h * k, s * k
    d = V_ - 21.; pk = .22 * np.sin(2 * np.pi * U_ / 7.3 + 2.2 * n1) * np.exp(-np.clip(d, 0, 99) / 7.) * (d > 0); H += pk; h, s = line(d, U_); H += h; st = np.maximum(st, s); H += .55 * ss(23.5, 20.5, V_); H -= .55 * np.exp(-((V_) / .9) ** 2)                                    # 소맷부리의 단
    d = (np.minimum(U_, 245 - U_)) * np.where(U_ < 122, 1, -1.); q = ss(18, 26, V_); h, s = line(d, V_); H += h * q; st = np.maximum(st, s * q); H += .20 * np.sin(2 * np.pi * V_ / 8.1 + 2 * n1) * np.exp(-np.abs(d) / 6.) * q       # 밑솔기
    c0, w = 128., 27.; x, y = np.abs(U_ - c0) - w, np.abs(V_ - 11.) - 8.4; r = 2.6; d = r - np.hypot(np.maximum(x + r, 0), np.maximum(y + r, 0)); d = np.where((x < -r) & (y < -r), -np.maximum(x, y), d); k = ss(-.2, .35, d); H = H * (1 - .6 * k) + k * .95; hs, s = seam(d - 1.9, np.where(x > y, V_, U_), .08, .10, both=False); s = s * (d > .4); H += hs * (d > .4); st = np.maximum(st * (1 - k), s); C = C * (1 - .22 * k)[:, None]             # 여밈 띠
    wear = ss(.25, 1.2, n1) * .06; C = C * (1 + wear)[:, None]; C = C * (1 - .55 * st)[:, None] + srgb(92, 100, 116) * (.55 * st)[:, None]; return H.astype(np.float32), C, G
def fill(im, m, S=S_):
    i = edt(~m, return_distances=False, return_indices=True); return im[i[0], i[1]]
def cavity(m, H, S=S_, px=6.8):
    """파인 곳의 그늘: 둘레의 평균보다 낮은 만큼"""
    a = np.zeros((S, S), np.float32); a[m] = H; w = m.astype(np.float32); o = np.ones(m.sum(), np.float32)
    for q, k in ((.5, .55), (1.6, .40)): s = q * px; b = gaussian_filter(a, s) / np.maximum(gaussian_filter(w, s), 1e-3); o *= np.clip(1 - k * np.clip(b[m] - H, 0, 9) / (.25 + .35 * q), .35, 1.) * np.clip(1 + .10 * np.clip(H - b[m], 0, .6), 1, 1.06)
    return o
def paint(S=S_):
    uv = uvlow(); import time; t = time.time(); U1, U2 = sub(uv['glove']), sub(sub(uv['glove'])); lab2 = np.repeat(np.repeat(uv['L'], 4), 4) if False else np.concatenate([uv['L']] * 1)
    P2 = REST; N2 = vn(P2, Q2); cor = np.broadcast_to(np.arange(len(Q0))[:, None], (len(Q0), 4)); m, P, N, _, qi = rasterise(U2, P2, N2, Q2, S); lab = uv['L'][qi // 16]; H, C, G, st = glove_maps(P, N, lab); print('장갑 칸 %d, %.0fs' % (m.sum(), time.time() - t))
    HH = np.zeros((S, S), np.float32); CC = np.zeros((S, S, 3), np.float32); GG = np.zeros((S, S), np.float32); NX = np.zeros((S, S, 2), np.float32); AA = np.ones((S, S), np.float32); M = np.zeros((S, S), bool)
    def put(m, P, N, H, C, G, isl): x, y, _ = slope(m, P, N, H, isl, S); NX[m] = np.c_[x, y]; AA[m] = cavity(m, H, S, 6.8 * S / 2048); HH[m] = H; CC[m] = C; GG[m] = G; M[m] = True
    put(m, P, N, H, C, G, lab)
    E = extras()
    for k in ('guard', 'strap', 'tab', 'pull'):
        on, Hh, q, inf = E[k]; P0 = lift(on, Hh, REST); nu = {'guard': 88, 'strap': 120, 'tab': 64, 'pull': 26}[k]; nv = len(Hh) // nu; keys = [i for i in inf if i != 'L']; A = [np.asarray(inf[i], float).reshape(nv, nu) for i in keys]; X = P0.reshape(nv, nu, 3)
        if k == 'strap': X = np.concatenate([X, X[:, :1]], 1); A = [np.concatenate([a, a[:, :1] + (2 * np.pi if i == 'ph' else 0)], 1) for i, a in zip(keys, A)]; nu += 1; q = grid(nu, nv, False, True)
        V = X.reshape(-1, 3); Nn = vn(V, q); m, P, N, more, _ = rasterise(uv[k], V, Nn, q, S, [a.ravel() for a in A] + [Hh.reshape(nv, -1)[:, :nu].ravel() if k != 'strap' else np.concatenate([Hh.reshape(nv, -1), Hh.reshape(nv, -1)[:, :1]], 1).ravel()]); q_ = dict(zip(keys, more)); n1 = noise(P, 9 * mm, 21, 4); n3 = noise(P, .6 * mm, 22, 1); z0 = np.zeros(m.sum(), np.float32)
        if k == 'guard': d = q_['d'] / mm; H = .010 * n3 + .05 * noise(P, 5 * mm, 23, 2) - .26 * np.exp(-((d - 2.5) / .34) ** 2) * (np.abs(q_['v']) < 2); C = srgb(30, 31, 34) * (1 + .06 * n1)[:, None] + (.045 * ss(.2, 1.2, n1 + 1.5 * ss(3.2, 5., more[-1] / mm)) * ss(2.6, 4.2, more[-1] / mm))[:, None]; G = np.full(m.sum(), .44) - .08 * np.clip(n1, 0, 1)
        elif k == 'strap': s = q_['s'] * 12.5; a = q_['ph'] * 27.; H = .11 * np.sin(2 * np.pi * s / 1.55) * (.6 + .4 * np.sin(2 * np.pi * a / 1.1 + np.pi * np.floor(s / 1.55 + .25))) + .02 * n3; C = srgb(37, 39, 43) * (1 + .07 * n1 + .10 * np.sin(2 * np.pi * s / 1.55))[:, None]; G = np.full(m.sum(), .18)
        elif k == 'tab': s = q_['s'] / mm; a = q_['a'] / mm; Lm = inf['L'] / mm; e = np.minimum(10.8 - np.abs(s), Lm - a); hs, st = seam(e - 2.0, np.where(10.8 - np.abs(s) < Lm - a, a, s), .10, .10, both=False); H = .07 * np.sin(2 * np.pi * (a + s) / 1.0) * np.sin(2 * np.pi * (a - s) / 1.0) + hs * (e > .6) + .02 * n3; C = srgb(48, 50, 55) * (1 + .07 * n1)[:, None]; C = C * (1 - .8 * st)[:, None] + srgb(126, 124, 118) * (.8 * st)[:, None]; G = np.full(m.sum(), .20)
        else: s = q_['s'] / mm; a = q_['a'] / mm; H = .22 * np.cos(2 * np.pi * a / 1.9) * (np.abs(s) < 3.4) + .02 * n3; C = srgb(196, 88, 26) * (1 + .06 * n1)[:, None]; G = np.full(m.sum(), .30)
        put(m, P, N, H.astype(np.float32), C, G, np.zeros(m.sum(), np.int16))
    V, Nn, q, uu, vv, ao, _, _ = sleeve_geo(); m, P, N, more, _ = rasterise(uv['sleeve'], V, Nn, q, S, [uu, vv, ao]); H, C, G = sleeve_maps(P, N, *more); put(m, P, N, H, C, G, np.zeros(m.sum(), np.int16)); AA[m] *= np.clip(.25 + .85 * more[2], 0, 1)
    print('얹은 것까지 %.0fs' % (time.time() - t)); return dict(M=M, NX=NX, C=CC, G=GG, A=AA, H=HH, uv=uv)
def save(R, fn='w/tex.npz'):
    M = R['M']; ao = fill(R['A'], M); C = fill(R['C'], M); G = fill(R['G'], M); NX = fill(R['NX'], M); np.savez(fn, C=C.astype(np.float32), G=G.astype(np.float32), NX=NX.astype(np.float32), A=ao.astype(np.float32), M=M); cv2.imwrite('w/tex_c.jpg', (np.clip(C, 0, 1) * 255)[..., ::-1].astype(np.uint8)); cv2.imwrite('w/tex_n.jpg', (np.clip(np.dstack([ao * .5, NX[..., 1] * .5 + .5, NX[..., 0] * .5 + .5]), 0, 1) * 255).astype(np.uint8))
if __name__ == '__main__': R = paint(); save(R)
