"""What he wears, as surfaces: the hanten as it fell (its outside, its inside where one can look in, the cuffs turned up),
   the band of its collar down to the hem, the belt with its knot, the shorts. Each: a dict of P (where it is in the
   pictures), B (in the pose he is made in), F, uv (metres on the cloth), W (weights), kind, look."""
import numpy as np, garment as G, bones as K, fit, rast_e as R, human as H
from scipy.interpolate import PchipInterpolator as Pc, LinearNDInterpolator, NearestNDInterpolator
from scipy.spatial import cKDTree
from scipy import sparse as sp
from place import W as WD
from functools import lru_cache
ID, NB, ss = K.ID, K.NB, K.ss
def part(name, P, B, F, uv, W, kind, **k): return dict(name=name, P=np.asarray(P, float), B=np.asarray(B, float), F=np.asarray(F, int), uv=np.asarray(uv, float), W=np.asarray(W, float), kind=kind, **k)
def quads(n, m, closed=False, flip=False, at=None):
    """rows n (along) x columns m (across) of corners -> triangles"""
    at = at or (lambda i, j: i * m + j % m); F = []
    for i in range(n - 1):
        for j in range(m if closed else m - 1):
            a, b, c, d = at(i, j), at(i, j + 1), at(i + 1, j + 1), at(i + 1, j); F += [[a, b, c], [a, c, d]] if not flip else [[a, c, b], [a, d, c]]
    return np.array(F)
def smooth(V, F, w, n, lam=.5):
    e = np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]; e = np.r_[e, e[:, ::-1]]; a = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(V), len(V))).tocsr(); a.data[:] = 1; a = sp.diags(1 / np.maximum(np.asarray(a.sum(1)).ravel(), 1)) @ a; w = np.broadcast_to(np.asarray(w, float).reshape(-1, 1), (len(V), 1))
    for _ in range(n): V = V + (a @ V - V) * w * lam
    return V
@lru_cache(None)
def sheet():
    """the hanten's one sheet, k = 3: (grid, where it fell, where it is in the pictures, weights)"""
    g = G.grid(3); d = np.load(WD + 'hanten_3.npz'); P, V0 = d['P'].copy(), d['V0']; F = g['F']; T = R.tri(F); ix = g['idx']; k = 3
    seam = np.array([ix[('s', sx, i, 0)] for sx in (1, -1) for i in range(g['ring'])]); ds = cKDTree(V0[seam]).query(V0)[0]
    y = V0[:, 1]; low = ss(1.0, .93, y); low[np.unique(F[g['part'] >= 2])] = 0; P = P + (V0 - P) * low[:, None] * .55      # (the skirt's folds less even)
    P = smooth(P, T, np.clip(1 - ds / .035, 0, 1), 10); P = smooth(P, T, .5, 2)
    if P.shape != V0.shape: raise SystemExit('drape.py 3 first')
    # weights
    n = len(P); X = np.zeros((n, NB)); r = K.rest(); on = np.zeros(n, bool); on[np.unique(F[g['part'] < 2])] = True
    h = ss(1.07, .98, y); c = ss(1.08, 1.24, y); X[:, ID['hips']] = h; X[:, ID['chest']] = c; X[:, ID['spine']] = np.maximum(0, 1 - h - c)
    # the skirt: four corners of it, each more of the lower part of it
    q = ss(.985, .80, y) * .9; a = np.stack([ss(-.12, .12, V0[:, 0]) * ss(-.1, .1, V0[:, 2]), ss(.12, -.12, V0[:, 0]) * ss(-.1, .1, V0[:, 2]), ss(-.12, .12, V0[:, 0]) * ss(.1, -.1, V0[:, 2]), ss(.12, -.12, V0[:, 0]) * ss(.1, -.1, V0[:, 2])], 1); a /= a.sum(1, keepdims=True); q[~on] = 0
    X *= (1 - q)[:, None]
    for i, b in enumerate(('skFL', 'skFR', 'skBL', 'skBR')): X[:, ID[b]] += a[:, i] * q
    # by the shoulders and along the sleeves
    te = float(G._t[3]); ring = g['ring']; ns = G.NS * k; S = np.zeros(n); psi = np.zeros(n); arm = np.full(n, 0)
    for sx in (1, -1):
        for j in range(ns + 1):
            for i in range(ring): v = ix[('s', sx, i, j)]; S[v] = j / ns; psi[v] = i / ring; arm[v] = sx
    under = .5 - .5 * np.cos(2 * np.pi * np.interp(psi, [0, .5, 1], [0, .5, 1]))   # (1 at the lowest, hanging side)
    for sx, s in ((1, 'L'), (-1, 'R')):
        d = cKDTree(V0[[ix[('s', sx, i, 0)] for i in range(ring)]]).query(V0)[0]; b = on & (V0[:, 0] * sx > 0); hi = ss(1.24, 1.42, y)
        cl = b * np.clip(1 - d / .13, 0, 1) ** 1.3 * (.25 + .75 * hi); sh = b * np.clip(1 - d / .07, 0, 1) ** 1.2 * .45
        w1 = cl * .6; X[b] *= (1 - w1 - sh)[b][:, None].clip(0, 1); X[b, ID['clav' + s]] += w1[b]; X[b, ID['sho' + s]] += sh[b]
        m = arm == sx; t = S[m]; u = under[m]; at0 = np.zeros((m.sum(), NB)); sho = ss(.30, .0, t) * .9 + .1 * ss(.5, .1, t); fa = ss(te - .16, te + .13, t); low = ss(.35, 1, u); sl = low * ss(te - .12, te + .22, t) * .85; ua = np.clip(1 - sho - fa, 0, 1)
        at0[:, ID['sho' + s]] = sho; at0[:, ID['ua' + s]] = ua; at0[:, ID['fa' + s]] = fa * (1 - sl); at0[:, ID['slv' + s]] = fa * sl
        # (its first rows take what the body has there, so that nothing opens at the seam)
        f = ss(.0, .26, t)[:, None]; base = np.zeros((m.sum(), NB)); base[:, ID['sho' + s]] = .45; base[:, ID['clav' + s]] = .6 * .55; base[:, ID['chest']] = 1 - .45 - .33; X[m] = base * (1 - f) + at0 / at0.sum(1, keepdims=True) * f
    X = np.maximum(X, 0); X /= X.sum(1, keepdims=True); w = np.clip(1 - ds / .09, 0, 1) * .9; X = smooth(X, T, np.maximum(w, .15), 24); X /= X.sum(1, keepdims=True); return g, P, g['V'], X, S, psi, arm
def arcs(V, at, n, m):
    """a grid of points at(i, j) (n rows, m columns) -> along the rows from the middle, up the columns"""
    A = np.array([[V[at(i, j)] for j in range(m)] for i in range(n)]); du = np.linalg.norm(np.diff(A, axis=1), axis=2); u = np.c_[np.zeros(n), np.cumsum(du, 1)]; c = m // 2; u = u - u[:, c:c + 1]; dv = np.linalg.norm(np.diff(A, axis=0), axis=2); v = np.r_[np.zeros((1, m)), np.cumsum(dv, 0)]; return A, u, v
def hanten():
    g, B, P, X, S, psi, arm = sheet(); ix = g['idx']; k = 3; nf, nu, nr, nt, ns, na, ring = G.NF * k, G.NU * k, G.NR * k, G.NT * k, G.NS * k, g['na'], g['ring']; o = []; half = nu // 2; T = R.tri(g['F']); NB_, NP_ = R.normals(B, T), R.normals(P, T)
    def cut(name, at, n, m, uvs=None, flip=False, off=0.0, rows=None, cols=None, sn=1.0, **kw):   # (off: so far out from the sheet; sn: -1 where the sheet's own normals look inwards, the sleeves)
        rows = rows if rows is not None else range(n); cols = cols if cols is not None else range(m); I = np.array([[at(i, j) for j in cols] for i in rows]); _, u, v = arcs(P, at, n, m) if uvs is None else uvs; f = I.ravel()
        of = np.asarray(off(np.array(list(rows)), len(list(cols))) if callable(off) else off); of = sn * np.broadcast_to(of.reshape(-1, 1) if of.ndim == 1 else of, I.shape).ravel()[:, None]
        rr, cc = np.array(list(rows)), np.array(list(cols)); o.append(part(name, P[f] + NP_[f] * of, B[f] + NB_[f] * of, quads(len(rr), len(cc), flip=flip), np.stack([u[np.ix_(rr, cc)], v[np.ix_(rr, cc)]], -1).reshape(-1, 2), X[f], 'cloth', **kw)); return u, v
    # the front and the back, each up to the sides' seams and the shoulders' ridge
    def fr(i, j):   # row i from the hem, column j 0..nf+nu over the front from his right to his left
        c = j - half
        if i <= nt: return ix[('t', c % na, i)]
        return ix[('f', min(max(c, 0), nf), i - nt)]
    def bk(i, j):
        c = j - half
        if i <= nt: return ix[('t', (2 * nf + nu - c) % na, i)]
        return ix[('b', min(max(c, 0), nf), i - nt)]
    m = nf + nu + 1
    for nm, at in (('front', fr), ('back', bk)):
        c = range(half, half + nf + 1); u, v = cut(nm, at, nt + 1, m, flip=nm == 'back', look='sheet', view=nm)
        A, u2, v2 = arcs(P, at, nt + nr + 1, m); cut(nm + ' upper', at, nt + nr + 1, m, uvs=(A, np.r_[np.repeat(u[-1:], nt + nr + 1, 0)] * 0 + u2, np.maximum(v2, v2[nt:nt + 1]) if False else v2), flip=nm == 'back', rows=range(nt, nt + nr + 1), cols=c, look='sheet', view=nm)
        # inside, by the hem and (seen from below) up to the belt
        cut(nm + ' in', at, nt + 1, m, flip=nm != 'back', off=-.0035, rows=range(0, nt // 2, 3), cols=range(0, m, 3), look='lining', dark=1)
        cut(nm + ' edge', at, nt + 1, m, flip=nm != 'back', off=lambda r, c: np.array([0, -.0035]), rows=[0, 0], cols=range(0, m), look='lining')
    # the sleeves, opened along their lowest line; both on the same place of the picture
    c0 = ring // 2
    for sx, s in ((1, 'L'), (-1, 'R')):
        at = lambda i, j: ix[('s', sx, (j + c0) % ring, i)]; A, u, v = arcs(P, at, ns + 1, ring + 1); um = np.repeat(np.median(u, 0)[None], ns + 1, 0); vm = np.repeat(np.median(v, 1)[:, None], ring + 1, 1); uv = (A, um, vm); q = 6; e = .0042; f = np.array([[at(i, j) for j in range(ring + 1)] for i in range(ns + 1)]).ravel(); sn = np.sign((R.normals(B[f], quads(ns + 1, ring + 1, flip=sx < 0)) * NB_[f]).sum(1).mean())
        cut('sleeve' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx < 0, rows=range(0, ns - q + 1), look='sleeve', view='sleeve', side=sx, sn=sn)
        cut('cuff' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx < 0, off=lambda r, c: np.where(r >= ns - q, e, 0) + 0 * r, rows=range(ns - q, ns + 1), look='sleeve', view='sleeve', side=sx, sn=sn)
        cut('rim' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx < 0, off=lambda r, c: np.array([0, e]), rows=[ns - q, ns - q], look='lining', side=sx, sn=sn)
        cut('lip' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx < 0, off=lambda r, c: np.array([e, -.003]), rows=[ns, ns], look='lining', side=sx, sn=sn)
        cut('sleeve in' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx > 0, off=lambda r, c: -.003 - .004 * ss(ns, ns - 8, r), rows=range(0, ns + 1), cols=range(0, ring + 1), look='lining', dark=2, side=sx, sn=sn)
    return o
@lru_cache(None)
def front_z():
    """the front of the hanten as it fell, as a height over (x, y); and as it is cut"""
    g, B, P, X, *_ = sheet(); f = np.unique(g['F'][g['part'] == 0]); f = f[(R.normals(B, R.tri(g['F']))[f, 2] > .05)]; q = B[f]; a, b = LinearNDInterpolator(q[:, :2], q[:, 2]), NearestNDInterpolator(q[:, :2], q[:, 2])
    def z(x, y): r = a(x, y); return np.where(np.isnan(r), b(x, y), r)
    return z
def near_weights(p, k=6):
    g, B, P, X, *_ = sheet(); d, i = cKDTree(B).query(p, k=k); w = 1 / (d + 1e-4) ** 2; w /= w.sum(1, keepdims=True); return (X[i] * w[..., None]).sum(1)
# the collar's band: its free edge and its sewn one, from the hem of the left panel up and round the neck and down the right
IN = np.array([[-.124, .738], [-.099, .965], [-.088, 1.008], [-.052, 1.140], [-.004, 1.318], [.0135, 1.362], [.040, 1.444], [.0600, 1.526], [.0690, 1.575]])
OUT = np.array([[-.066, .738], [-.045, .965], [-.037, 1.008], [.010, 1.140], [.066, 1.318], [.0800, 1.362], [.1000, 1.444], [.1170, 1.526], [.1235, 1.5515]])
IN2 = np.array([[-.0690, 1.575], [-.0555, 1.507], [-.0327, 1.417], [-.0036, 1.318], [.026, 1.24], [.046, 1.17]]); OUT2 = np.array([[-.1235, 1.5515], [-.113, 1.507], [-.096, 1.417], [-.075, 1.318], [-.056, 1.24], [-.038, 1.17]])
NECK_I = np.array([[.0690, 1.590, -.022], [.0660, 1.603, -.047], [.0450, 1.6155, -.080], [0, 1.6185, -.0945]]); NECK_O = np.array([[.1255, 1.5525, -.060], [.1200, 1.550, -.090], [.0720, 1.547, -.1225], [0, 1.545, -.1325]])
def band():
    z = front_z(); M = 5; w = np.linspace(0, 1, M); lift = np.array([.0062, .0072, .0068, .0056, .0022]); pts = []; tag = []
    def run(I, O, n):
        t = np.r_[0, np.cumsum(np.linalg.norm(np.diff((I + O) / 2, axis=0), axis=1))]; t /= t[-1]; a, b = Pc(t, I), Pc(t, O); return a(np.linspace(0, 1, n)), b(np.linspace(0, 1, n))
    a, b = run(IN, OUT, 46); L_ = a[:, None] * (1 - w)[None, :, None] + b[:, None] * w[None, :, None]; zz = z(L_[..., 0], L_[..., 1]); 
    # (its free edge hangs over the V: there it lies as far out as the cloth beside it)
    L3 = np.dstack([L_, zz + lift]); a, b = run(IN2, OUT2, 34); R2 = a[:, None] * (1 - w)[None, :, None] + b[:, None] * w[None, :, None]; low = ss(-.001, .011, R2[..., 0] - np.interp(R2[..., 1], IN[:, 1], IN[:, 0]));   # (under the left one)
    R3 = np.dstack([R2, z(R2[..., 0], R2[..., 1]) + lift * (1 - low) * .8 - low * .005])
    ni, no = np.r_[NECK_I, NECK_I[-2::-1] * [-1, 1, 1]], np.r_[NECK_O, NECK_O[-2::-1] * [-1, 1, 1]]; ends = (L3[-1], R3[0]); I = np.r_[ends[0][:1], ni, ends[1][:1]]; O = np.r_[ends[0][-1:], no, ends[1][-1:]]; t = np.r_[0, np.cumsum(np.linalg.norm(np.diff((I + O) / 2, axis=0), axis=1))]; t /= t[-1]; q = np.linspace(0, 1, 26)[1:-1]; a, b = Pc(t, I)(q), Pc(t, O)(q)
    N3 = a[:, None] * (1 - w)[None, :, None] + b[:, None] * w[None, :, None]; mid = np.sin(np.pi * w)[None, :, None] * .007 * (np.sin(np.pi * q) ** .5)[:, None, None]; nn = np.cross(np.gradient(N3, axis=0), np.gradient(N3, axis=1)); nn /= np.linalg.norm(nn, axis=2, keepdims=True); nn *= np.sign((nn * (N3 - [0, 1.55, -.04])).sum(2, keepdims=True)); N3 = N3 + nn * mid
    A = np.r_[L3, N3, R3]
    for _ in range(3): A[1:-1] = A[1:-1] * .5 + (A[:-2] + A[2:]) * .25
    n = len(A); v = np.r_[0, np.cumsum(np.linalg.norm(np.diff(A[:, 2], axis=0), axis=1))]; u = w * .0; uv = np.stack([np.broadcast_to(np.cumsum(np.r_[0, np.full(M - 1, .066 / (M - 1))]), (n, M)), np.broadcast_to(v[:, None], (n, M))], -1); V = A.reshape(-1, 3); X = near_weights(V); F = quads(n, M); nz = R.normals(V, F)
    if (nz[: 40 * M, 2]).mean() < 0: F = F[:, ::-1]; nz = -nz
    o = [part('band', V, V, F, uv.reshape(-1, 2), X, 'cloth', look='sheet', view='band')]
    # its free edge, as thick as it is, and what of its inside one sees standing by the neck
    e = A[:, 0]; ne = nz.reshape(n, M, 3)[:, 0]; inn = e - ne * .0075 + (A[:, 1] - A[:, 0]) * .12; E = np.stack([e, inn], 1); f = quads(n, 2); G_ = E.reshape(-1, 3); k = R.normals(G_, f); want = (A[:, 0] - A[:, 1]); 
    if ((k.reshape(n, 2, 3)[:, 0] * want).sum(1)).mean() < 0: f = f[:, ::-1]
    o.append(part('band edge', G_, G_, f, np.stack([np.broadcast_to([0, .008], (n, 2)), np.broadcast_to(v[:, None], (n, 2))], -1).reshape(-1, 2), X.reshape(n, M, NB)[:, [0, 0]].reshape(-1, NB), 'cloth', look='lining'))
    s0, s1 = 40, len(L3) + len(N3) + 6; q = np.arange(s0, s1); I = np.stack([A[q, 0] - ne[q] * .0075, A[q, 2] - ne[q] * .010, A[q, 4] - ne[q] * .010], 1); f = quads(len(q), 3); f = f[:, ::-1] if np.mean((np.cross(I[1:, 0] - I[:-1, 0], I[:-1, 1] - I[:-1, 0]) * -ne[q][:-1]).sum(1)) > 0 else f; V = I.reshape(-1, 3); k = R.normals(V, f)
    if ((k.reshape(len(q), 3, 3)[:, 1] * ne[q]).sum(1)).mean() > 0: f = f[:, ::-1]
    o.append(part('band in', V, V, f, np.stack([np.broadcast_to([0, .033, .066], (len(q), 3)), np.broadcast_to(v[q][:, None], (len(q), 3))], -1).reshape(-1, 2), X.reshape(n, M, NB)[q][:, [0, 2, 4]].reshape(-1, NB), 'cloth', look='lining', dark=1)); return o
def tube(C, up, prof, closed=False, uvr=None):
    """a strip swept along C: prof (across, out) points round it, `up` one way across at each station"""
    n = len(C); T = np.gradient(C, axis=0) if not closed else np.roll(C, -1, 0) - np.roll(C, 1, 0); T /= np.linalg.norm(T, axis=1, keepdims=True); U = up - T * (up * T).sum(1, keepdims=True); U /= np.linalg.norm(U, axis=1, keepdims=True); N = np.cross(U, T); return C[:, None] + U[:, None] * prof[None, :, :1] + N[:, None] * prof[None, :, 1:2]
def belt():
    g, B, P, X, *_ = sheet(); o = []; n = 72; ph = np.linspace(0, 2 * np.pi, n + 1); r = G.ring(ph, np.full(n + 1, G.BELT)); r[:, 1] = G.BELT - G.droop(r[:, 0], r[:, 2]); out = r - [0, 0, -.01]; out = out * [1, 0, 1]; out /= np.linalg.norm(out, axis=1, keepdims=True)
    pr = np.array([[-.0235, -.001], [-.0225, .0062], [-.010, .0082], [.010, .0082], [.0225, .0062], [.0235, -.001]]); y = np.array([0, 1., 0]); lay = .0025 * ss(0, .5, np.abs(((ph - 5.85 + np.pi) % (2 * np.pi)) - np.pi))   # (two turns of it, one over the other)
    A = r[:, None] + y * pr[None, :, :1] + out[:, None] * (pr[None, :, 1:2] + .001)
    v = np.r_[0, np.cumsum(np.linalg.norm(np.diff(r, axis=0), axis=1))]; u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pr, axis=0), axis=1))]; m = len(pr); V = A.reshape(-1, 3); F = quads(n + 1, m); k = R.normals(V, F)
    if (k * np.repeat(out, m, 0)).sum(1).mean() < 0: F = F[:, ::-1]
    W = near_weights(V); W[:] = W.reshape(n + 1, m, NB).mean(1, keepdims=True).repeat(m, 1).reshape(-1, NB); o.append(part('belt', V, V, F, np.stack([np.broadcast_to(v[:, None], (n + 1, m)), np.broadcast_to(u, (n + 1, m))], -1).reshape(-1, 2), W, 'cloth', look='plain'))
    c = np.array([G.KNOT, 0, 0]); c[1] = .986; zz = front_z()(c[0], 1.0); c[2] = zz + .012; bw = np.zeros((1, NB)); bw[0, ID['spine']] = .35; bw[0, ID['hips']] = .65
    def blob(ctr, half, e=3.2, n=14, m=18):
        a = np.linspace(-np.pi / 2, np.pi / 2, n)[:, None]; b = np.linspace(0, 2 * np.pi, m + 1)[None]; p = 2 / e; q = np.stack([np.broadcast_to(G.sg(np.cos(a), p) * G.sg(np.cos(b), p), (n, m + 1)), np.broadcast_to(G.sg(np.sin(a), p), (n, m + 1)), np.broadcast_to(G.sg(np.cos(a), p) * G.sg(np.sin(b), p), (n, m + 1))], -1) * half; V = q.reshape(-1, 3); F = quads(n, m + 1); k = R.normals(V, F)
        if (k * V).sum(1).mean() < 0: F = F[:, ::-1]
        return V + ctr, F, np.stack([np.broadcast_to(b * .02, (n, m + 1)), np.broadcast_to((a + 1.6) * .018, (n, m + 1))], -1).reshape(-1, 2)
    V, F, uv = blob(c, np.array([.0265, .0225, .0135])); V[:, 2] += .004 * np.sin((V[:, 0] - c[0]) * 150) * (V[:, 2] > c[2]); o.append(part('belt knot', V, V, F, uv, np.repeat(bw, len(V), 0), 'cloth', look='plain'))
    def ribbon(name, C, w, t, up, bone, base):
        """a flat strip with thickness along C, swinging from its beginning"""
        C = np.asarray(C, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; s /= s[-1]; q = np.linspace(0, 1, 11); C = Pc(s, C)(q); w = np.interp(q, np.linspace(0, 1, len(w)), w); U = np.repeat(np.array(up, float)[None], 11, 0); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); U -= T * (U * T).sum(1, keepdims=True); U /= np.linalg.norm(U, axis=1, keepdims=True); N = np.cross(U, T)
        pr = np.array([[-1, 0], [-.96, 1], [-.33, 1.15], [.33, 1.15], [.96, 1], [1, 0], [.96, -1], [-.96, -1], [-1, 0]]); A = C[:, None] + U[:, None] * (pr[None, :, :1] * w[:, None, None] / 2) + N[:, None] * pr[None, :, 1:2] * t / 2; m = len(pr); V = A.reshape(-1, 3); F = quads(11, m); k = R.normals(V, F); ctr = np.repeat(C, m, 0)
        if (k * (V - ctr)).sum(1).mean() < 0: F = F[:, ::-1]
        cap = [];
        for e in (0, 10): i0 = e * m; f = np.array([[i0 + a, i0 + a + 1, i0 + 7 - a] for a in range(0, 3)] + [[i0 + a + 1, i0 + 6 - a, i0 + 7 - a] for a in range(0, 3)]); cap.append(f if e else f[:, ::-1])
        d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; uu = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pr * [np.mean(w) / 2, t / 2], axis=0), axis=1))]; W = np.repeat(base, len(V), 0); h = np.repeat(ss(0, .45, q), m)[:, None]; W = W * (1 - h); W[:, ID[bone]] += h[:, 0]; o.append(part(name, V, V, np.r_[F, cap[1], cap[0]], np.stack([np.broadcast_to(d[:, None], (11, m)), np.broadcast_to(uu, (11, m))], -1).reshape(-1, 2), W, 'cloth', look='plain'))
    x, y0, z0 = c; zf = front_z(); on = lambda a, b, d: [a, b, float(zf(a, b)) + d]
    ribbon('belt loop', [[x - .012, y0 + .002, z0 + .003], on(x - .045, y0 + .010, .021), on(x - .083, y0 + .010, .020), on(x - .088, y0 + .008, .014), on(x - .05, y0 - .002, .006), [x - .01, y0 - .002, z0 - .006]], [.026, .037, .042, .042, .036, .026], .0045, (0, 1, .1), 'bow', bw)
    ribbon('belt end', [[x - .010, y0 - .008, z0 - .004], on(x - .030, y0 - .016, .011), on(x - .056, y0 - .022, .009), on(x - .070, y0 - .025, .009)], [.020, .034, .040, .040], .0042, (.25, 1, 0), 'bow', bw)
    return o
def shorts():
    o = []; n, m = 15, 30; ys = np.r_[np.linspace(.80, .715, 5), np.linspace(.715, .553, 11)[1:]]; th = np.linspace(0, 2 * np.pi, m + 1)
    xo = Pc([.5475, .62, .70, .80], [.2215, .2190, .2070, .1930]); xi = Pc([.5475, .60, .66, .70, .715, .80], [.0370, .0300, .0190, .0070, -.002, -.006]); zf = Pc([.5475, .62, .70, .80], [.098, .100, .098, .095]); zb = Pc([.5475, .62, .70, .80], [-.090, -.100, -.116, -.120])
    for sx, s in ((1, 'L'), (-1, 'R')):
        def tube_(off, k=1, rows=None):
            yy = ys if rows is None else ys[rows]; A = []
            for y in yy:
                a, b, f, r = float(xo(y)), float(xi(y)), float(zf(y)), float(zb(y)); c = np.array([(a + b) / 2, y, (f + r) / 2]); e = 2 / 2.7; p = np.stack([c[0] + ((a - b) / 2 + off) * G.sg(np.sin(th), e), np.full(m + 1, y), c[2] + ((f - r) / 2 + off) * G.sg(np.cos(th), e)], -1); fo = .0035 * np.sin(5 * th + 9 * (y - .5) * 6) * ss(.72, .56, y) + .003 * np.sin(3 * th - 40 * y); d = (p - c) * [1, 0, 1]; d /= np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9); p = p + d * fo[:, None] * (1 if off > -.001 else 1); A.append(p)
            A = np.array(A) * [sx, 1, 1]; V = A.reshape(-1, 3); y = V[:, 1]; W = np.zeros((len(V), NB)); t = ss(.80, .65, y); hh = ss(.84, .74, y); W[:, ID['hips']] = 1 - hh; W[:, ID['hip' + s]] = hh * (1 - t); W[:, ID['th' + s]] = hh * t; out = p; return A, V, W / W.sum(1, keepdims=True)
        A, V, W = tube_(0.0); F = quads(n, m + 1); k = R.normals(V, F); c = np.array([.115 * sx, 0, 0])
        if ((k * ((V - c) * [1, 0, 1])).sum(1)).mean() < 0: F = F[:, ::-1]
        r = np.r_[0, np.cumsum(np.linalg.norm(np.diff(A[-1], axis=0), axis=1))]; h = .80 - ys; uv = np.stack([np.broadcast_to(r, (n, m + 1)), np.broadcast_to(-h[:, None], (n, m + 1))], -1).reshape(-1, 2); o.append(part('shorts' + s, V, V, F, uv, W, 'cloth', look='shorts', side=sx))
        rows = [14, 14, 13, 12, 11, 10, 9, 8]; A, V, W = tube_(-.0035, rows=rows); A[0] = tube_(0.0, rows=[14])[0][0]; V = A.reshape(-1, 3); F2 = quads(8, m + 1)
        if ((R.normals(V, F2) * ((V - c) * [1, 0, 1])).sum(1)).mean() > 0: F2 = F2[:, ::-1]
        o.append(part('shorts in' + s, V, V, F2, np.stack([np.broadcast_to(r, (8, m + 1)), np.broadcast_to(np.array([0, .003, .017, .034, .05, .067, .084, .1])[:, None] - .24, (8, m + 1))], -1).reshape(-1, 2), W, 'cloth', look='shorts', dark=1, side=sx))
    return o
if __name__ == '__main__':
    import view as VW, cv2; from place import O; import sys
    o = hanten() + band() + belt() + shorts(); print(len(o), 'parts', sum(len(p['F']) for p in o), 'triangles'); C = {'sheet': (.30, .25, .23), 'sleeve': (.33, .27, .25), 'lining': (.5, .3, .25), 'plain': (.42, .36, .30), 'shorts': (.16, .17, .24)}
    V, *_ = K.body(); hf = H.read()[2][H.group('body')]; hy = V[hf].mean(1); hf = hf[((hy[:, 1] > 1.3) & (np.abs(hy[:, 0]) < .1)) | ((np.abs(hy[:, 0]) > .2) & (hy[:, 2] > .15)) | (hy[:, 1] < .66)]; VW.start(12)
    for p in o: VW.put(p['B'], p['F'], VW.clay((.62, .3, .28) if p['name'].startswith('band') else C[p['look']], .9))
    VW.put(V, hf, VW.clay()); a = [VW.shot(e, t, f, 600, 660) for e, t, f in (((0, 1.3, 2.6), (0, 1.1, 0), 26), ((1.0, 1.7, 1.6), (0, 1.35, 0), 26), ((-.35, 1.15, .95), (-.07, 1.0, .1), 26), ((.3, 1.75, -1.2), (0, 1.45, 0), 26), ((.55, .85, 1.3), (.25, 1.15, .2), 30))]; cv2.imwrite(O + 'cloth.jpg', np.hstack(a), [1, 90])
