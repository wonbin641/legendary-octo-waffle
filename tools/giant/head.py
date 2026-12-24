"""What his face needs to live: the bags of the mouth and the eyes joined to the fine skin again, his looks as shifts of every
   point (from MakeHuman's own units, which its data gives freely), the eyeballs, the jaw's hinge, teeth, gums and tongue of my
   own making. -> w/head.pkl"""
import numpy as np, pickle, sys, time, cv2
from scipy.spatial import cKDTree
import align as AL, fit as T, ras as R, dense as DN, human as H
from place import W, O
NV, JI = T.NV, T.JI; U = 'expression/units/caucasian/'
LOOKS = {   # his faces: how much of each unit
    'rage': {'mouth-upward-retraction': 1.1, 'mouth-depression': 1.0, 'mouth-depression-retraction': .75, 'mouth-retraction': -.3, 'mouth-parling': 1.05, 'mouth-corner-puller': -.5, 'nose-compression': 1.4, 'nose-left-elevation': 1.1, 'nose-right-elevation': 1.1, 'nose-left-dilatation': .8, 'nose-right-dilatation': .8, 'eyebrows-left-down': 1.3, 'eyebrows-right-down': 1.3, 'eye-left-slit': .45, 'eye-right-slit': .45, 'neck-platysma': .9},
    'open': {'mouth-open': 1.0},
    'roar': {'mouth-upward-retraction': .9, 'mouth-depression': .5, 'mouth-depression-retraction': .8, 'mouth-retraction': .1, 'mouth-corner-puller': -.3, 'nose-compression': 1.2, 'nose-left-elevation': .9, 'nose-right-elevation': .9, 'nose-left-dilatation': .9, 'nose-right-dilatation': .9, 'eyebrows-left-down': 1.0, 'eyebrows-right-down': 1.0, 'eye-left-slit': .3, 'eye-right-slit': .3, 'neck-platysma': 1.0},
    'smile': {'mouth-corner-puller': .75, 'mouth-elevation': .15, 'eyebrows-left-up': .9, 'eyebrows-right-up': .9, 'eyebrows-left-inner-up': 1.2, 'eyebrows-right-inner-up': 1.2, 'eye-left-slit': .35, 'eye-right-slit': .35},
    'blink': {'eye-left-closure': 1.0, 'eye-right-closure': 1.0},
    'wide': {'eye-left-opened-up': 1.3, 'eye-right-opened-up': 1.3, 'eyebrows-left-up': .4, 'eyebrows-right-up': .4}}
def cut_of(F, uv, lv):
    import scipy.sparse as sp
    S = PL = sp.identity(NV, format='csr')
    for _ in range(lv): s, p, F2 = DN.cut(F, S.shape[0]); S = s @ S; PL = p @ PL; F = F2; uv = DN.cutuv(uv)
    used = np.zeros(S.shape[0], bool); used[F.ravel()] = True; new = np.cumsum(used) - 1; return S[used], PL[used], new[F], uv
def shifts(L, st, lv):
    """each look's shift of the plain points, in his own pose (metres)"""
    k = .1; V = H.read()[0]; Mv = np.einsum('vj,jab->vab', T.WJ[:NV], L['G']); eyes = (V[14598:14670].mean(0), V[14670:14742].mean(0)); o = {}
    for n, mix in LOOKS.items():
        d = np.zeros((NV, 3))
        for u, a in mix.items(): i, v = H.target(U + u); m = i < NV; d[i[m]] += v[m] * a * k
        o[n] = np.einsum('vab,vb->va', Mv, d)
        if n in ('rage', 'roar', 'smile'): A, dg = DN.graph(DN.edges(AL.F4S), NV); sm = DN.heat(o[n], A, dg, np.where(dg > 0, 5.0, .001)); ld = np.clip(st['lid'] * 1.5, 0, 1)[:, None]; o[n] = o[n] * ld + sm * (1 - ld)   # (drawn out over the cheeks, so that no fold is pressed into a step)
    return o
def rigid(A, B): ma, mb = A.mean(0), B.mean(0); Us, _, Vt = np.linalg.svd((B - mb).T @ (A - ma)); Q = Us @ np.diag([1, 1, np.sign(np.linalg.det(Us @ Vt))]) @ Vt; return Q, mb - Q @ ma
def ball(P, r, c0, mid):
    """the middle of an eyeball of radius r that lies behind these points of the lids' rims: close to the middle of the lids, nowhere through them"""
    c = c0.copy(); wm = np.exp(-(np.abs(P[:, 0] - mid[0]) / .008) ** 4)
    for _ in range(120): d = P - c; l = np.linalg.norm(d, axis=1); e = l - (r + .0003); J = -d / l[:, None]; w = np.where(e < 0, 12.0, wm + .01); c = c - np.linalg.solve(J.T @ (J * w[:, None]) + np.eye(3) * .5, J.T @ (e * w) + .02 * (c - c0))
    return c
# ---- teeth: each a rounded block along an arch, its biting edge toward y = 0, its root up in the gum
SIZE_U = [(9.2, 12.4, 7.0), (7.4, 11.0, 6.2), (8.3, 12.8, 8.0), (7.4, 10.4, 9.0), (7.2, 9.8, 9.0), (10.2, 9.0, 10.6), (9.6, 8.6, 10.4)]   # (the middle first: width, height, depth; mm)
SIZE_L = [(6.0, 11.0, 6.0), (6.5, 11.0, 6.2), (7.4, 12.2, 7.6), (7.3, 10.6, 7.8), (7.4, 10.0, 8.2), (11.0, 9.0, 10.2), (10.6, 8.6, 10.0)]
def tooth(w, h, d, kind, m=10, n=9, seed=0):
    """-> verts (x along the arch, y toward the root, z out), quads, how white each is"""
    rg = np.random.default_rng(seed); V = []; C = []; r = np.linspace(0, 1, n)
    for j, t in enumerate(r):
        y = h * (t * 1.35); nk = 1 - .22 * np.clip((t - .55) / .45, 0, 1) ** 1.5; edge = np.sqrt(np.clip(1 - (1 - np.clip(t / .16, 0, 1)) ** 2, 0, 1)); thin = {'i': .30 + .70 * np.clip(t / .8, 0, 1) ** .8, 'c': .35 + .65 * np.clip(t / .55, 0, 1) ** .8, 'm': .86 + .14 * np.clip(t / .3, 0, 1)}[kind]; wide = {'i': 1.0 - .03 * t, 'c': .52 + .48 * np.clip(t / .42, 0, 1) ** .7, 'm': .95 + .05 * np.clip(t / .3, 0, 1)}[kind]
        for a in np.linspace(0, 2 * np.pi, 2 * m, endpoint=False):
            c, s = np.cos(a), np.sin(a); p = 3.4; q = (np.abs(c) ** p + np.abs(s) ** p) ** (-1 / p); e = .55 + .45 * edge; x = c * q * w / 2 * nk * wide * (.90 + .10 * edge); z = s * q * d / 2 * nk * thin * e + (0 if kind == 'm' else .82 * d / 2 * (1 - nk * thin * e)); bulge = .35 * np.sin(np.pi * np.clip(t, 0, 1)) * (s > 0); V.append([x, y + (0 if kind != 'm' else .9 * np.cos(c * 6.28) * np.cos(s * 3.14) * (1 - np.clip(t / .3, 0, 1)) * .5), z + bulge]); C.append(np.clip(.93 - .34 * np.clip((t - .45) / .55, 0, 1) - .05 * (s < 0) - .05 * np.abs(c) ** 8, 0, 1))
    F = []; k = 2 * m
    for j in range(n - 1):
        for i in range(k): F.append([j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i])
    b = len(V); V.append([0, h * .015 + (.35 if kind == 'm' else 0), 0]); C.append(.95)
    for i in range(0, k, 2): F.append([b, (i + 2) % k, (i + 1) % k, i])
    return np.array(V), np.array(F), np.array(C)
def arch(s, wd, dp): """a point of the arch s metres along it from the middle, and the way it goes there (the plane x, z)"""; t = np.linspace(0, 1.45, 400); x = wd * np.sin(t); z = dp * (np.cos(t) - 1) * 1.0; l = np.r_[0, np.cumsum(np.hypot(np.diff(x), np.diff(z)))]; a = np.interp(np.abs(s), l, t); return np.array([np.sign(s) * wd * np.sin(a), dp * (np.cos(a) - 1)]), np.array([wd * np.cos(a), -np.sign(s) * dp * np.sin(a)]) / np.hypot(wd * np.cos(a), dp * np.sin(a))
def jaw(upper, wd, dp):
    """one row of teeth with its gum: in metres, the arch's middle in front at the origin, y toward the root"""
    V, F, C, n0 = [], [], [], 0; S = SIZE_U if upper else SIZE_L; at = []; rg = np.random.default_rng(3 + upper)
    for side in (1, -1):
        s = 0.0
        for i, (w, h, d) in enumerate(S):
            w, h, d = w / 1000, h / 1000, d / 1000; c = s + w / 2; s += w * .985; q, tg = arch(c * side, wd, dp); v, f, k = tooth(w * 1000, h * 1000, d * 1000, 'i' if i < 2 else 'c' if i == 2 else 'm', seed=i); v = v / 1000; tl = rg.normal(0, .03); v = v @ np.array([[np.cos(tl), np.sin(tl), 0], [-np.sin(tl), np.cos(tl), 0], [0, 0, 1]]); tx = np.array([tg[0], 0, tg[1]]); out = np.array([-tg[1], 0, tg[0]]); out = out if out[2] > 0 or i > 2 else -out
            if side < 0 and np.dot(out, [0, 0, 1]) < 0: out = -out
            if out @ np.array([q[0], 0, q[1] + dp]) < 0: out = -out
            lean = np.array([0, 1, 0]) - out * (.10 if upper else .06); P = q[0] * np.array([1, 0, 0]) + q[1] * np.array([0, 0, 1]) + v[:, :1] * tx + v[:, 1:2] * lean + (v[:, 2:] - d * .5) * out; P[:, 1] += rg.normal(0, .00025) + (.0006 if i == 1 else 0) + .00025 * i; fl = np.cross(tx, lean) @ out; f = f if fl < 0 else f[:, ::-1]; V.append(P); F.append(f + n0); n0 += len(P); C.append(np.c_[k[:, None] * np.array([[.66, .605, .49]]) * (1 - .07 * i), np.full((len(k), 1), 1.0)]); at.append((c * side, h, w))
    # the gum: a soft ridge along the arch, rising between the teeth
    at.sort(); lim = max(a[0] for a in at) + .006; ss = np.linspace(-lim, lim, 150); cr = [a[0] - a[2] / 2 for a in at] + [at[-1][0] + at[-1][2] / 2]; G = []; m = 12
    for s in ss:
        q, tg = arch(s, wd, dp); out = np.array([-tg[1], 0, tg[0]]); out = out if out @ np.array([q[0], 0, q[1] + dp]) > 0 else -out; hh = np.interp(s, [a[0] for a in at], [a[1] for a in at]); dd = np.interp(np.abs(s), [0, .012, .022, .045], [.0072, .0085, .0098, .0116]); gap = min(abs(s - c) for c in cr); pap = np.exp(-(gap / .0016) ** 2); y0 = hh * .86 - .0022 * pap; bul = .0008 * (1 - np.exp(-(gap / .0022) ** 2))
        for a in np.linspace(0, 1, m):
            t = a * np.pi; z = np.cos(t) * (dd / 2 + .0011 + bul * (np.cos(t) > 0) + .0006 * np.sin(t)); y = y0 + .0115 * np.sin(t * .5) ** .8 * (1 if a > .5 else 1) if a > .5 else y0 + .0125 * np.sin(t); G.append([0, 0, 0]); r = .0135; y = y0 + (r * np.sin(np.pi * a)) if 0 < a < 1 else y0 - .0002; G[-1] = q[0] * np.array([1., 0, 0]) + q[1] * np.array([0, 0, 1.]) + np.array([0, y, 0]) + out * (z - dd * .5)
    G = np.array(G); k = len(ss); Q = np.array([[i * m + j, (i + 1) * m + j, (i + 1) * m + j + 1, i * m + j + 1] for i in range(k - 1) for j in range(m - 1)]); fn = np.cross(G[Q[0, 1]] - G[Q[0, 0]], G[Q[0, 3]] - G[Q[0, 0]]); mid = Q[(k // 2) * (m - 1)]; fn = np.cross(G[mid[1]] - G[mid[0]], G[mid[3]] - G[mid[0]]); Q = Q if fn[2] > 0 else Q[:, ::-1]; V.append(G); F.append(Q + n0); n0 += len(G); C.append(np.tile([.33, .115, .105, 1.0], (len(G), 1))); return np.concatenate(V), np.concatenate(F), np.concatenate(C)
def tongue(n=22, m=16):
    V = []
    for i in range(n):
        t = i / (n - 1); z = -.050 * (1 - t); w = .0215 * np.sqrt(np.clip(1 - np.clip((t - .55) / .46, 0, 1) ** 2.2, 0, 1)); h = .0095 * np.sqrt(np.clip(1 - np.clip((t - .5) / .51, 0, 1) ** 2, .02, 1))
        for j in range(m): a = 2 * np.pi * j / m; c, s = np.cos(a), np.sin(a); V.append([w * c, h * s * (1.0 if s > 0 else .7) - .0030 * np.exp(-(c / .22) ** 2) * (s > 0) * np.clip(1.4 - t, 0, 1) + .004 * np.sin(t * 2.4), z])
    F = [[i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j] for i in range(n - 1) for j in range(m)]; V = np.array(V); F = np.array(F); mid = F[(n // 2) * m + m // 4]; fn = np.cross(V[mid[1]] - V[mid[0]], V[mid[3]] - V[mid[0]]); F = F if fn[1] > 0 else F[:, ::-1]; return V, F, np.tile([.36, .125, .115, 1.0], (len(V), 1))
def eyeball(r, n=26, m=32):
    """its pole in front (+z); uv: how far from the pole (0..1 of half round), which way"""
    V = []; UV = []
    for i in range(n + 1):
        t = np.pi * .62 * i / n
        for j in range(m + 1): a = 2 * np.pi * j / m; k = r * (1 + .045 * np.exp(-(t / .42) ** 4)); V.append([k * np.sin(t) * np.cos(a), k * np.sin(t) * np.sin(a), k * np.cos(t)]); UV.append([t / np.pi, j / m])
    F = [[i * (m + 1) + j, (i + 1) * (m + 1) + j, (i + 1) * (m + 1) + j + 1, i * (m + 1) + j + 1] for i in range(n) for j in range(m)]; return np.array(V), np.array(F), np.array(UV)
def build(lv=2):
    t0 = time.time(); st = pickle.load(open(W + 'align3.pkl', 'rb')); L = pickle.load(open(W + 'carve%d.pkl' % lv, 'rb')); import bake as BK; US = pickle.load(open(W + 'uvs.pkl', 'rb')); uv0 = np.zeros((len(AL.BAG), 4, 2))
    for c, (m, q) in US['head'].items(): uv0[m] = q
    F0 = T.F4[AL.BAG]; S, PL, FB, uvb = cut_of(F0, uv0[AL.BAG], lv); W1 = PL @ T.WJ[:NV]; WB = W1 / W1.sum(1, keepdims=True); PB, _, _ = AL.lbs(S @ (st['X'][:NV] + st['D']), WB, L['G'], L['T'], st['Q']); d, i = cKDTree(L['P0']).query(PB); ring = d < 1e-6; print('bags', len(PB), 'points, on the skin\'s rims', ring.sum(), '%.0f s' % (time.time() - t0)); P0s = AL.lbs(L['S'] @ (st['X'][:NV] + st['D']), L['W'], L['G'], L['T'], st['Q'])[0]; d, i = cKDTree(P0s).query(PB); ring = d < 1e-6; print('rims', ring.sum())
    # the rims go where the carving moved the skin, the bags after them
    E = DN.edges(FB); A, dg = DN.graph(E, len(PB)); mv = np.where(ring[:, None], L['X'][i] - PB, 0); hs = DN.heat(np.c_[mv * 1e4, ring * 1e4], A, dg, np.where(ring, 1e-6, 60.)); mv = hs[:, :3] / np.maximum(hs[:, 3:], 1e-3) * np.clip(hs[:, 3:] / 1e4 * 3, 0, 1); XB = np.where(ring[:, None], L['X'][i], PB + mv); new = np.where(ring, i, len(L['X']) + np.cumsum(~ring) - 1); F = np.r_[L['F'], new[FB]]; X = np.r_[L['X'], XB[~ring]]; Wt = np.r_[L['W'], WB[~ring]]; sh = shifts(L, st, lv); MO = {}
    for n, dl in sh.items(): a = L['S'] @ dl; b = S @ dl; MO[n] = np.r_[a, b[~ring]].astype(np.float32)
    wh, uv = BK.layout(lv); uv = np.r_[uv, uvb]; wh = np.r_[wh, np.full(len(FB), 1)]; bk = np.r_[np.zeros(len(L['F']), int), np.tile(np.where(np.isin(AL.ISL[AL.BAG], [u for u, c in zip(*np.unique(AL.ISL, return_counts=True)) if c == 398]), 1, 2), 4 ** lv)]; print('joined', len(X), 'points', len(F), 'quads; mouth', (bk == 1).sum(), 'eyes', (bk == 2).sum())
    # the eyes: behind the rims of their lids
    V = H.read()[0]; eyes = []; rh = L['G'][JI['head']]
    gh, th_ = L['G'][JI['head']], L['T'][JI['head']]; wear = lambda p: gh @ (p - st['Q'][JI['head']]) + th_
    for c, r in st['eyes']: c = wear(np.asarray(c)); r = r * .985; s = np.sign(c[0]); P = L['X'][(L['lid'] > .5) & (np.sign(L['X'][:, 0]) == s)]; l = np.linalg.norm(P - c, axis=1); rm = P[np.linalg.norm(P - c, axis=1) < r + .0022]; rm = rm[np.abs(rm[:, 0] - c[0]) < .010]; g = DN.unit(((rm.max(0) + rm.min(0)) / 2 - c)[None])[0]; eyes.append((c, r, g)); print('looks', g.round(2), end=' '); print('eye', s, np.round(c, 4), 'r %.4f' % r, 'nearest skin %.1f mm' % ((l - r).min() * 1e3))
    # the jaw: how MakeHuman's own opening turns the lower teeth
    iL = np.arange(14992, 15060); ti, tv = H.target(U + 'mouth-open'); dl = np.zeros((len(V), 3)); dl[ti] = tv; Q, tr = rigid(V[iL] * .1, (V[iL] + dl[iL]) * .1); ang = np.arccos(np.clip((np.trace(Q) - 1) / 2, -1, 1)); piv = np.linalg.lstsq(np.eye(3) - Q + 1e-4 * np.outer([1, 0, 0], [1, 0, 0]), tr, rcond=None)[0]; piv[0] = 0; print('jaw opens %.1f degrees about' % np.degrees(ang), np.round(piv, 3), 'axis', np.round(np.array([Q[2, 1] - Q[1, 2], Q[0, 2] - Q[2, 0], Q[1, 0] - Q[0, 1]]) / (2 * np.sin(ang)), 2)); Mh = L['G'][JI['head']]; head = lambda p: Mh @ (p - st['Q'][JI['head']]) + L['T'][JI['head']]
    near = np.argsort(np.linalg.norm(V[:NV] * .1 - np.array([0, V[iL][:, 1].mean() * .1, V[iL][:, 2].max() * .1]), axis=1))[:400]; X0 = st['X']; at = lambda p: p + 0
    # MakeHuman's plain head to his: by the points about the mouth
    lips = np.flatnonzero(np.linalg.norm((V[:NV] - [0, V[iL][:, 1].mean(), V[iL][:, 2].max()]) * [.6, 1, 1], axis=1) < .45); A0 = V[lips] * .1; B0 = (np.einsum('vj,jab->vab', T.WJ[lips], L['G']) @ (X0[lips] + st['D'][lips] - 0)[:, :, None])[:, :, 0]; B0 = AL.lbs((st['X'][:NV] + st['D'])[lips], T.WJ[lips], L['G'], L['T'], st['Q'])[0]; Qm, tm = rigid(A0, B0); r = np.linalg.norm(A0 @ Qm.T + tm - B0, axis=1); print('mouth set by', len(lips), 'points, off by %.1f mm' % (np.median(r) * 1e3)); put = lambda p: p @ Qm.T + tm
    uB, lB = V[15060:15128] * .1, V[iL] * .1; print('teeth boxes', np.round(uB.min(0), 4), np.round(uB.max(0), 4), np.round(lB.min(0), 4), np.round(lB.max(0), 4)); parts = []; wd, dp = .0290, .0440
    back = lambda p: (p - tm) @ Qm; mb = np.unique(F[bk == 1]); rg = mb[mb < len(L['X'])]; rl = back(X[rg]); m = np.abs(rl[:, 0]) < .004; yl = np.median(rl[m, 1]); sk = back(L['X']); m = (np.abs(sk[:, 0]) < .003) & (np.abs(sk[:, 1] - yl) < .010); zl = np.percentile(sk[m & (sk[:, 2] > .10), 2], 40); ye = yl - .0012; zf = zl - .0075; print('lips at y %.4f z %.4f; the bite at y %.4f z %.4f' % (yl, zl, ye, zf))
    # no look takes the lips into the teeth: outside the arch they stay
    Eh = DN.edges(F[(wh == 1)]); uu = np.unique(Eh); nw = np.full(len(X), -1); nw[uu] = np.arange(len(uu)); A3, d3 = DN.graph(nw[Eh], len(uu)); bagp = np.arange(len(X)) >= len(L['X'])
    def keep(D, name, low=True):
        D = D.astype(float).copy(); D0 = D.copy(); act = np.linalg.norm(D, axis=1) > 2e-4
        for it in range(4):
            p = back(X + D); ii = np.flatnonzero(~bagp & act & (p[:, 1] < ye + .034) & (p[:, 1] > ye - (.034 if low else .001)) & (p[:, 2] > zf - .050) & (np.abs(p[:, 0]) < .050)); q = p[ii]; ang = np.arctan2(q[:, 0] / wd, (q[:, 2] - (zf - dp)) / dp); rad = np.hypot(q[:, 0] / wd, (q[:, 2] - (zf - dp)) / dp); need = 1 + .0052 / np.hypot(wd * np.sin(ang), dp * np.cos(ang)) * np.clip(1.25 - np.abs(ang) / 1.5, 0, 1); need = np.where(np.abs(ang) < 1.4, need, 0); up = np.clip((.034 - np.abs(q[:, 1] - ye)) / .010, 0, 1); k = 1 + (np.clip(np.where(rad < need, need / np.maximum(rad, .2), 1), 1, 1.6) - 1) * up; z = q.copy(); z[:, 0] = q[:, 0] * k; z[:, 2] = (q[:, 2] - (zf - dp)) * k + (zf - dp); mv = np.zeros_like(X); mv[ii] = (z - q) @ Qm.T
            if it < 3: s3 = DN.heat(mv[uu], A3, d3, np.full(len(uu), 10. / (it + 1))); r = np.linalg.norm(mv[uu], axis=1, keepdims=True); mv[uu] = np.where(r > 1e-6, np.maximum(1, .0) * mv[uu] * .7 + s3 * .6, s3 * .9)
            D = D + mv
        print('  %s pushed out most %.1f mm' % (name, np.linalg.norm(D - D0, axis=1).max() * 1e3)); return D
    # the bag of the mouth drawn in from the cheeks, so that it comes through nowhere
    inn = np.setdiff1d(mb, rg); pi = back(X[inn]); sh1 = np.clip((np.abs(pi[:, 0]) - .012) / .015, 0, 1); pi[:, 0] *= 1 - .30 * sh1; pi[:, 2] -= .0025 * sh1 + .0045 * np.clip((pi[:, 2] - (zf - .022)) / .012, 0, 1); X[inn] = put(pi)
    for nm in ('rage', 'smile'): MO[nm] = keep(MO[nm], nm).astype(np.float32)
    MO['roar'] = (keep(MO['roar'] + MO['open'], 'roar', False) - MO['open']).astype(np.float32)
    for up in (1, 0): v, f, c = jaw(up, wd * (1 if up else .955), dp * (1 if up else .975)); v = v * [1, 1 if up else -1, 1]; f = f if up else f[:, ::-1]; v = v + [0, ye + (-.0016 if up else -.0002), zf + (.0004 if up else -.0030)]; parts.append(('teeth_up' if up else 'teeth_low', put(v), f, c))
    v, f, c = tongue(); parts.append(('tongue', put(v + [0, ye - .0135, zf - .0120]), f, c))
    out = dict(X=X, F=F, W=Wt, uv=uv, wh=wh, bk=bk, looks=MO, eyes=eyes, jaw=dict(piv=put(piv[None])[0], ang=ang, ax=Qm @ np.array([1., 0, 0])), Rm=Qm, tm=tm, parts=parts, n_skin=len(L['X'])); uT, lT = put(V[15060:15128] * .1), put(V[iL] * .1); out['mh_teeth'] = (uT, lT); out['tongue0'] = put(V[13380:13606] * .1); pickle.dump(out, open(W + 'head.pkl', 'wb')); print('%.0f s' % (time.time() - t0)); return out, L
if __name__ == '__main__': build()
