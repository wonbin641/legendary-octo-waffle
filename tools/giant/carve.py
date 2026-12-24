"""The normals of the four pictures (comp.py) carved into the fitted man, cut fine: each point moves only along its own normal, so
   that the surface leans as the pictures say where the shape is small, and stays where the outlines put it where it is broad.
   carve.py <level> [align3.pkl] -> w/carve<level>.pkl"""
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, pickle, sys, time, concurrent.futures as cf
import align as AL, fit as T, ras as R, dense as DN, comp as CP
from place import W, O
JI = T.JI; unit = DN.unit
SYM = dict(permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True))
def rise(L, P0, N, w, lam, mu):
    """how far each point rises along its own normal for the edges to lie square to N"""
    n = len(P0); E = L['E']; N0 = R.normals(P0, R.tri(L['F'])); a, b = E.T; e0 = P0[b] - P0[a]; le = np.maximum(np.linalg.norm(e0, axis=1), 1e-5); ne = unit(N[a] + N[b]); c = np.sqrt(np.minimum(w[a], w[b])) / le; r = np.arange(len(E)); kb, ka = np.clip((ne * N0[b]).sum(1), .25, 1), np.clip((ne * N0[a]).sum(1), .25, 1)
    A = sp.csr_matrix((np.r_[kb * c, -ka * c], (np.r_[r, r], np.r_[b, a])), (len(E), n)); rhs = -(ne * e0).sum(1) * c; G = sp.csr_matrix((np.r_[1 / le, -1 / le], (np.r_[r, r], np.r_[b, a])), (len(E), n)); K = (A.T @ A + mu * (G.T @ G) + sp.diags(lam)).tocsc(); return sl.splu(K, **SYM).solve(A.T @ rhs), N0
def pits(L):
    """where the plain bending of the arm folds the skin under it: that much to be smoothed away (0..1)"""
    P = L['P0']; o = np.zeros(len(P))
    for s in 'LR': j = L['T'][JI['ua.' + s]]; c = j + np.array([-.018 if s == 'L' else .018, -.085, -.005]); q = (P - c) / [.055, .075, .075]; o = np.maximum(o, np.clip(1.25 - np.linalg.norm(q, axis=1), 0, 1))
    o = np.maximum(o, np.clip(1.3 - np.linalg.norm((P - [0, L['T'][JI['th.L']][1] - .085, -.005]) / [.05, .055, .10], axis=1), 0, 1) * .9); return np.clip(o * 1.6, 0, 1)
def run(lv, src='align3.pkl'):
    t0 = time.time(); st = pickle.load(open(W + src, 'rb')); L = DN.level(st, lv); n = len(L['P0']); C = [np.load(W + 'comp%d.npy' % v).astype(np.float32) for v in T.VW]; sg = {1: 5.0, 2: 2.4, 3: 1.0}[lv]; C = [CP.unit3(CP.mblur(c, (np.linalg.norm(c, axis=2) > .5).astype(np.float32), sg)) * (np.linalg.norm(c, axis=2) > .5)[:, :, None] for c in C]; print('level', lv, n, 'points %.0f s' % (time.time() - t0), flush=True)
    with cf.ThreadPoolExecutor(4) as ex: V = list(ex.map(lambda k: CP.sees(k, T.VW[k], L, st, C[k]), range(4)))
    A, d = DN.graph(L['E'], n); el = np.linalg.norm(L['P0'][L['E'][:, 0]] - L['P0'][L['E'][:, 1]], axis=1); hl = np.bincount(L['E'].ravel(), np.repeat(el, 2), n) / d; t = lambda cm: np.clip((cm / 100 / hl) ** 2 / 2, .3, 9000)
    pt = pits(L); PS = DN.heat(L['P0'], A, d, 1e-3 + pt * t(4.5)); L['P0'] = L['P0'] * (1 - pt[:, None]) + PS * pt[:, None]; mi = L['mir']; F3 = R.tri(L['F']); wt = [CP.soft(L, V[k][1] * CP.OWN[k], A, d, hl) for k in range(4)]; print('read %.0f s' % (time.time() - t0), flush=True)
    s = np.zeros((n, 3)); w = np.zeros(n)
    for k in range(4): a = wt[k] ** 3; s += V[k][0] * a[:, None]; w += a
    g = .015 + .985 * np.clip(1 - w / .03, 0, 1); s = s + s[mi] * [-1, 1, 1] * g[:, None]; w = w + w[mi] * g; N = unit(s + 1e-12); seen = np.clip(w / .008, 0, 1) * (1 - pt); seen = np.minimum(seen, DN.heat(seen[:, None], A, d, t(1.2))[:, 0] * 1.3).clip(0, 1); sc = DN.body_scale(L)
    ex = DN.heat(np.c_[N * seen[:, None], seen], A, d, t(1.3)); cf_ = np.clip((ex[:, 3] - .10) / .20, 0, 1) * (1 - pt); N = unit(N * seen[:, None] + unit(ex[:, :3] + 1e-12) * (1 - seen)[:, None] + 1e-12); seen = np.maximum(seen, cf_)   # (small gaps: what lies about them goes on)
    for c, r, cm in (((.0520, 1.590, .160), (.020, .030, .024), 1.5), ((.058, 1.566, .105), (.022, .022, .026), 1.6)):   # (the cheek under its bone and the corner of the jaw: what the plain bending of the neck creased)
        for sd in (-1, 1): q = np.clip(1.35 - np.linalg.norm((L['P0'] - np.array(c) * [sd, 1, 1]) / r, axis=1), 0, 1) * L['W'][:, [JI['head'], JI['neck2'], JI['neck']]].sum(1); PS = DN.heat(L['P0'], A, d, 1e-3 + q * t(cm)); L['P0'] = L['P0'] * (1 - q[:, None]) + PS * q[:, None]
    N0 = R.normals(L['P0'], F3); lg = L['W'][:, [JI[q] for q in ('ft.L', 'ft.R', 'sh.L', 'sh.R')]].sum(1); yy = L['P0'][:, 1] - L['P0'][:, 1].min(); hs = np.linalg.norm(N0 - unit(DN.heat(N0, A, d, t(1.4))), axis=1); hs = np.clip((hs - .16) / .2, 0, 1) * lg * np.clip((yy - .055) / .02, 0, 1) * np.clip((.27 - yy) / .05, 0, 1); hs = np.clip(DN.heat(hs[:, None], A, d, t(1.0))[:, 0] * 2.6, 0, 1); PS = DN.heat(L['P0'], A, d, 1e-3 + hs * t(1.5)); L['P0'] = L['P0'] * (1 - hs[:, None]) + PS * hs[:, None]; seen = seen * (1 - .95 * hs)   # (the sinew over the heel: an edge too sharp to be carved)
    N0 = R.normals(L['P0'], F3); hd = L['W'][:, [JI['head'], JI['neck2']]].sum(1); rim = np.linalg.norm(N0 - unit(DN.heat(N0, A, d, t(.45))), axis=1); rim = DN.heat(np.clip((rim - .10) / .12, 0, 1)[:, None], A, d, t(.35))[:, 0]; ear = np.clip((np.abs(L['P0'][:, 0]) - .068) / .006, 0, 1) * (np.abs(L['P0'][:, 1] - 1.655) < .055) * (np.abs(L['P0'][:, 2] - .10) < .075); fz = L['fine']; rim = np.clip(np.maximum(rim * 1.5 * fz, ear * fz), 0, 1); L['rim'] = rim
    top = np.clip((L['P0'][:, 1] - 1.70) / .03, 0, 1) * np.clip((.115 - L['P0'][:, 2]) / .03, 0, 1) * hd; PS = DN.heat(L['P0'], A, d, 1e-3 + top * t(3.2)); L['P0'] = L['P0'] * (1 - top[:, None]) + PS * top[:, None]; seen = seen * (1 - .6 * top) * (1 - .75 * rim)
    lid = np.clip(L['S'] @ st['lid'], 0, 1); L['lid'] = lid; seen = seen * (1 - lid); rim = np.maximum(np.maximum(rim, lid), hs * .8)   # (the lids stay as they are about the ball)
    X = L['P0']; X0 = X
    for r in range(3):   # (each time from the shape it has reached, the lean of the broad taken from there)
        N0 = R.normals(X, F3); bl = np.clip((sc * .30 / hl) ** 2, 1, 4000); B0 = R.normals(X0, F3); hs = DN.heat(np.c_[N * seen[:, None], B0 * seen[:, None], seen], A, d, bl); a, b = unit(hs[:, :3]), unit(hs[:, 3:6]); c = np.cross(a, b); k = (a * b).sum(1)[:, None]; N2 = unit(N + np.cross(c, N) + np.cross(c, np.cross(c, N)) / np.maximum(1 + k, .1)); N2 = unit(N2 * seen[:, None] + N0 * (1 - seen)[:, None])
        off = ((X0 - X) * N0).sum(1); lam = 1.6 * (2 * np.pi / (sc * 1.5)) ** 2 * (1 + 400 * rim ** 2); h, N0 = rise(L, X, N2, .05 + .95 * seen, lam, .012); X = X + N0 * h[:, None] * (1.0 if r else .9); print('rise', r, 'mean %.2f most %.1f mm, lean off by %.1f deg, %.0f s' % (np.abs(h).mean() * 1e3, np.abs(h).max() * 1e3, np.degrees(np.arccos(np.clip((R.normals(X, F3) * N2).sum(1), -1, 1)))[seen > .5].mean(), time.time() - t0), flush=True)
    for sd in (-1, 1): q = np.clip(1.7 - np.linalg.norm((X - np.array([.0495 * sd, 1.5738, .140])) / [.018, .022, .026], axis=1), 0, 1); X = DN.heat(X, A, d, 1e-3 + np.clip((.012 * q * q * (3 - 2 * q) / hl) ** 2 / 2, 0, 400))   # (the corner of the jaw over the neck: the furrow under it came out in lumps)
    L.update(X=X, N2=N2, seen=seen, hl=hl, pt=pt, views=[(wt[k].astype(np.float32), V[k][2].astype(np.float32)) for k in range(4)]); pickle.dump(L, open(W + 'carve%d.pkl' % lv, 'wb')); return L
if __name__ == '__main__': run(int(sys.argv[1]), *(sys.argv[2:3]))
