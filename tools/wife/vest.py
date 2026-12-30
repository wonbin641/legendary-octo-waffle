"""Her suit slides over her skin when an arm goes up: the arm draws the skin up and out from under the armhole, the cloth stays about her chest.
   For each pose her flesh was solved in (flexed.py: w/flex/w/soft_full.npy, soft_M.npy) the suit is laid where her chest alone would carry it, then onto what lies there: a taut skin of its own
   (the body's points lifted at rest onto the suit's smooth inner face: nothing of the body's small relief is ever told to the cloth).
   Vest(...).shares: the suit's own bones; .shift(p): what each of its points must shift at rest for those bones to bring it there"""
import numpy as np, scipy.sparse as sp, pickle, base as B, pose as PO, trimesh
from place import *
from scipy.spatial import cKDTree
unit = B.unit; SS = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1)); GROUND = .8712
ARMISH = {'.L': [7, 57, 58, 59, 8, 9, 10, 60, 61], '.R': [31, 67, 68, 69, 32, 33, 34, 70, 71]}; CLAV = {'.L': 6, '.R': 30}
def joints(): return PO.joints(np.load(W + 'head4.npz')['V'].astype(float))
def itself(T, n, least):
    """the points of the cloth itself (its pieces of more than `least` points), not of the edges turned in and the tapes sewn on, which are pieces of their own"""
    from scipy.sparse.csgraph import connected_components as cc
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]]]); lab = cc(sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), directed=False)[1]; return np.bincount(lab)[lab] > least
def facing(V, N, main):
    """which way the cloth looks at each of its points: a turned-in edge and a tape look as the cloth beneath them does. By this it is told what flesh each goes with: what lies at one place moves as one and no slit opens at the edge"""
    o = np.flatnonzero(~main); d, j = cKDTree(V[main]).query(V[o], k=4); w = np.exp(-(d / np.maximum(d[:, :1] * 1.3, 2e-4)) ** 2); Nm = N[main]; F_ = N.copy(); F_[o] = np.where(d[:, :1] < 1e-6, Nm[j[:, 0]], unit((Nm[j] * w[..., None]).sum(1))); return F_
def blend(W_, M): A = np.einsum('nb,bij->nij', W_, M); return A[:, :, :3], A[:, :, 3]
put = lambda X, R, t: np.einsum('nij,nj->ni', R, X) + t
SMALL = np.array([.087, .300, .138])   # (where the body has a small relief that is not the cloth's to show; the same on the other side)
DROOP = .17   # (about as WifeArt gives it to GiantPose.Body: .22 since; a millimetre or two at the shoulder)
def drooped(M, J, betw):
    """the solved poses as the game holds them: where an arm hangs its collarbone sinks (GiantPose.hands), the arm goes down with it, and the bones between are worked out anew"""
    from scipy.spatial.transform import Rotation as Ro
    M = M.copy(); q_ = lambda R: Ro.from_matrix(R)
    for p in range(len(M)):
        for sd, k in (('.L', 1), ('.R', -1)):
            cl, ua, ha = (B.JI[n + sd] for n in ('clav', 'ua', 'hand')); f = lambda b, x: M[p, b, :, :3] @ x + M[p, b, :, 3]; Rc = M[p, 2, :, :3]; pc, ps, pw = f(cl, J[cl]), f(ua, J[ua]), f(ha, J[ha]); d = Rc.T @ (pw - ps); d /= np.linalg.norm(d); a = -DROOP * k * SS(-.30, -.92, d[1])
            if abs(a) < 1e-5: continue
            E = Rc @ Ro.from_rotvec([0, 0, a]).as_matrix() @ Rc.T; mv = E @ (ps - pc) + pc - ps; M[p, cl, :, 3] = E @ (M[p, cl, :, 3] - pc) + pc; M[p, cl, :, :3] = E @ M[p, cl, :, :3]; lo, hi = (7, 26) if k > 0 else (31, 50)
            for b in range(lo, hi): M[p, b, :, 3] += mv
            for b, g, c, s1, s2 in betw:
                if c == ua and g == cl:
                    G0, G1 = M[p, g, :, :3], M[p, c, :, :3]; r = q_(G0.T @ G1); ax = J[B.JI['fa' + sd]] - J[ua]; ax = ax / np.linalg.norm(ax); q = r.as_quat(); v = ax * (q[:3] @ ax); tw = np.r_[v, q[3]]; tw = tw / np.linalg.norm(tw); tw = Ro.from_quat(-tw if tw[3] < 0 else tw); sw = r * tw.inv(); R = G0 @ (Ro.from_rotvec(sw.as_rotvec() * s1) * Ro.from_rotvec(tw.as_rotvec() * s2)).as_matrix(); at = M[p, ua, :, :3] @ J[ua] + M[p, ua, :, 3]; M[p, b, :, :3] = R; M[p, b, :, 3] = at - R @ J[ua]
                elif c == B.JI['fa' + sd] and g == ua: M[p, b, :, 3] += mv
    return M
class Solved:
    """the solved poses, in the pictures' own place: skin(p) her points, M[p] the bones (77, 3, 4), rest(p) what each point shifts at rest"""
    def __init__(s, X, W77):
        D = W + 'flex/w/'; s.full = np.load(D + 'soft_full.npy', mmap_mode='r'); s.y0 = np.load(D + 'in.npz')['X'][:, 1].min(); s.M = np.load(D + 'soft_M.npy').astype(float); s.P = len(s.full); s.p = pickle.load(open(W + 'flexed.pkl', 'rb')); s.X = np.load(D + 'in.npz')['X'].astype(float); s.W77 = W77
        s.M[:, :, :, 3] -= s.M[:, :, :, 1] * s.y0; s.M[:, :, 1, 3] += s.y0; s.M0 = s.M; s.M = drooped(s.M0, joints(), s.p['betw']); J = joints(); s.hang = {}
        for sd in ('.L', '.R'): ua, ha = B.JI['ua' + sd], B.JI['hand' + sd]; f = lambda b: np.einsum('pij,j->pi', s.M0[:, b, :, :3], J[b]) + s.M0[:, b, :, 3]; d = np.einsum('pji,pj->pi', s.M0[:, 2, :, :3], f(ha) - f(ua)); s.hang[sd] = SS(-.30, -.92, d[:, 1] / np.linalg.norm(d, axis=1))   # (how much each arm hangs in each)
    def raw(s, p, m=slice(None)): return s.full[p][m].astype(float) + [0, s.y0, 0]
    def skin(s, p, m=slice(None)): return put(s.X[m] + s.rest(p, m), *blend(s.W77[m], s.M[p]))
    def rest(s, p, m=slice(None)):
        R, t = blend(s.W77[m], s.M0[p]); Rt = R.transpose(0, 2, 1); d = s.raw(p, m) - put(s.X[m], R, t); d = np.linalg.solve(Rt @ R + .004 * np.eye(3), (Rt @ d[:, :, None]))[:, :, 0]; d[np.linalg.norm(d, axis=1) > .12] = 0; return d
def lifted(X, N, F, hem, V, T, kd):
    """her points brought out onto the suit's smooth face where it covers them, a millimetre and a half out of the skin elsewhere"""
    m = kd <= 1; t = trimesh.Trimesh(V, T[m[T].all(1)], process=False); o = X + N * .0015; g = np.flatnonzero(hem > 1.5); q, d, _ = trimesh.proximity.closest_point(t, X[g]); D = o - X; ok = d < .016; D[g[ok]] = (q - X[g])[ok]; E = B.edges(F); n = len(X); c = np.maximum(np.bincount(E.ravel(), minlength=n), 1)[:, None]; w = (np.clip(hem / 6 + 1, 0, 1) * SS(11, 4, hem))[:, None]   # (only about the hems: a lift made even would give the body's own relief back to the cloth)
    for _ in range(14): D += .5 * w * (np.stack([np.bincount(E[:, 0], D[E[:, 1], j], n) + np.bincount(E[:, 1], D[E[:, 0], j], n) for j in range(3)], 1) / c - D)
    return X + D
class Vest:
    def __init__(s, V, N, T, kd, X, Nx, F, hem, W77, i, w, so):
        s.V, s.N, s.T, s.so = V, N, T, so; s.J = J = joints(); s.F3 = B.tri(F); s.XL = lifted(X, Nx, F, hem, V, T, kd); s.i, s.w = i, w; Wb = (W77[i] * w[..., None]).sum(1); s.q = np.zeros(len(V)); s.W = Wb.copy(); s.side = {}; k_ = np.unique(np.round(V * 2e5).astype(np.int64), axis=0, return_index=True, return_inverse=True); one = k_[1][np.asarray(k_[2]).ravel()]; E_ = np.unique(np.sort(one[np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])], 1), axis=0); E_ = E_[E_[:, 0] != E_[:, 1]]   # (points at one place count as one)
        for sd, k in (('.L', 1), ('.R', -1)):
            a = J[B.JI['ua' + sd]]; o = np.linalg.norm((V - a) * [1, .8, 1], axis=1); q = SS(.200, .125, o) * SS(.012, .045, V[:, 0] * k); g = np.flatnonzero(q > 0); Wc = Wb[g].copy(); ar = Wc[:, ARMISH[sd]].sum(1); Wc[:, ARMISH[sd]] = 0; top = SS(.375, .425, V[g][:, 1]); Wc[:, CLAV[sd]] += ar * top; Wc[:, 2] += ar * (1 - top);   # (it goes with the collarbone as the skin does everywhere: however she holds her shoulders it lies on her; the arm does not take it along)
            s.W[g] = Wb[g] + (Wc - Wb[g]) * q[g][:, None]; s.q[g] = q[g]
            near = np.flatnonzero(np.linalg.norm(X - a, axis=1) < .30); pos = np.full(len(V), -1); pos[g] = np.arange(len(g)); e = pos[E_[(pos[E_] >= 0).all(1)]]; fn = s.F3[np.isin(s.F3, near).all(1)]; r = np.full(len(X), -1); r[near] = np.arange(len(near)); s.side[sd] = (g, near, e, r[fn], pos[one[g]])
        bl = (s.XL[i] * w[..., None]).sum(1); nb = unit((B.normals(s.XL, s.F3)[i] * w[..., None]).sum(1)); s.off = np.clip(((V - bl) * nb).sum(1), -.0042, .0045 + np.load(W + 'drape.npz')['h']);   # (what is tucked under at a bound edge stays tucked under)
        s.Wb = Wb; s.kept = {}
        u = np.flatnonzero(hem > 1); r = np.full(len(X), -1); r[u] = np.arange(len(u)); e = B.edges(F); e = r[e[(r[e] >= 0).all(1)]]; s.un = (u, e, np.maximum(np.bincount(e.ravel(), minlength=len(u)), 1)[:, None], .5 * SS(2, 14, hem[u])[:, None])
        # over her front the body's points lie so close that made even from point to point nothing of its small relief goes: there it is made even by the millimetre (a bell of 10 mm, each point by the skin it stands for)
        ar = np.zeros(len(X)); fa = np.linalg.norm(np.cross(X[s.F3[:, 1]] - X[s.F3[:, 0]], X[s.F3[:, 2]] - X[s.F3[:, 0]]), axis=1) / 6
        for k in range(3): np.add.at(ar, s.F3[:, k], fa)
        far = np.minimum(np.linalg.norm(X[u] - SMALL, axis=1), np.linalg.norm(X[u] - SMALL * [-1, 1, 1], axis=1)); g = np.flatnonzero(far < .062); src = np.flatnonzero(far < .100); cell = np.unique(np.floor(X[u][src] / .003).astype(int), axis=0, return_inverse=True)[1].ravel(); m = cell.max() + 1; G1 = sp.csr_matrix((ar[u][src], (cell, src)), (m, len(u))); G1 = sp.diags(1 / np.asarray(G1.sum(1)).ravel()) @ G1; ac = np.bincount(cell, ar[u][src], m); pc = G1 @ X[u]; nc = unit(G1 @ Nx[u]); hit = cKDTree(pc).query_ball_point(X[u][g], .028); rr = np.repeat(np.arange(len(g)), [len(a) for a in hit]); cc = np.concatenate([np.array(a, int) for a in hit]); v = np.exp(-((X[u][g][rr] - pc[cc]) ** 2).sum(1) / (2 * .010 ** 2)) * ac[cc] * np.clip((Nx[u][g][rr] * nc[cc]).sum(1), 0, 1) ** 2; K_ = sp.csr_matrix((v, (rr, cc)), (len(g), m)); K_ = sp.diags(1 / np.maximum(np.asarray(K_.sum(1)).ravel(), 1e-12)) @ K_; s.bell = (g, K_, G1, SS(.062, .036, far[g])[:, None])
    def even(s, D):
        """a shift of the skin (of its points under the suit) as the suit is told of it: nothing small"""
        u, e, c, w = s.un; n = len(u); j0, j1 = e.T; g, K_, G1, k = s.bell; own = D; D = D.copy()
        if not hasattr(s, 'L_'): s.L_ = sp.coo_matrix((np.ones(2 * len(e)), (np.r_[j0, j1], np.r_[j1, j0])), (n, n)).tocsr()
        for _ in range(60): D += w * (s.L_ @ D / c - D)
        D[g] += k * (K_ @ (G1 @ own) - D[g]); return D
    def rest(s, p):
        """the skin's shifts, under the suit without anything small of their own"""
        if p not in s.kept:
            d = s.so.rest(p); u = s.un[0]; d[u] = s.even(d[u]); s.kept = {p: d}
        return s.kept[p]
    def plain(s, p):
        """the suit as the skin under it carries it"""
        d = s.rest(p); d = (d[s.i] * s.w[..., None]).sum(1); R, t = blend(s.Wb, s.so.M[p]); return put(s.V + d, R, t)
    def at(s, p, slide=True):
        S = s.plain(p)
        if not slide: return S
        for sd, (g, near, e, fn, one) in s.side.items():
            R, t = blend(s.so.W77[near], s.so.M[p]); Y = put(s.XL[near] + s.rest(p)[near], R, t); Ny = B.normals(Y, fn); R, t = blend(s.W[g], s.so.M[p]); T_ = put(s.V[g], R, t); Nt = unit(np.einsum('nij,nj->ni', R, s.N[g])); tr = cKDTree(Y); n = len(g); c = np.maximum(np.bincount(e.ravel(), minlength=n), 1)[:, None]; lone = np.bincount(e.ravel(), minlength=n) == 0; D = np.zeros_like(T_); off = s.off[g]
            for it in range(4):
                d, j = tr.query(T_ + D, k=14); ww = np.exp(-(d / np.maximum(d[:, :1] * 1.15, .006)) ** 2) * (.01 + np.clip((Ny[j] * Nt[:, None]).sum(2), 0, 1)) ** 2; ww /= ww.sum(1, keepdims=True) + 1e-15; c0 = (Y[j] * ww[..., None]).sum(1); n0 = unit((Ny[j] * ww[..., None]).sum(1)); g0 = T_ + D; Z = g0 - n0 * (((g0 - c0) * n0).sum(1) - off)[:, None]; D = Z - T_
                if it < 3:
                    for _ in range(12): D = np.where(lone[:, None], D, .5 * D + .5 * np.stack([np.bincount(e[:, 0], D[e[:, 1], j], n) + np.bincount(e[:, 1], D[e[:, 0], j], n) for j in range(3)], 1) / c)
                    D = D[one]
            q = s.q[g][:, None]; S[g] += (Z - S[g]) * q
        return S
    def shift(s, S, p, W_=None): R, t = blend(s.W if W_ is None else W_, s.so.M[p]); Rt = R.transpose(0, 2, 1); d = S - put(s.V, R, t); return np.linalg.solve(Rt @ R + .004 * np.eye(3), (Rt @ d[:, :, None]))[:, :, 0]
def rim(V, T, kd, hem, k):
    """the armhole's own edge on one side (k: 1 her left, -1 her right): its points in their order"""
    f = T[(kd[T] == 1).all(1)]; u, n = np.unique(np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1), axis=0, return_counts=True); e = u[n == 1]; e = e[(hem[e] < .05).all(1) & ((V[e][:, :, 0] * k).min(1) > .02) & (V[e][:, :, 1].min(1) > .2)]; adj = {}
    for a, b in e: adj.setdefault(a, []).append(b); adj.setdefault(b, []).append(a)
    seen, best = set(), []
    for s in adj:
        L = []
        while s is not None and s not in seen: seen.add(s); L.append(s); s = next((a for a in adj[s] if a not in seen), None)
        if len(L) > len(best) + 9: best = L
    return np.array(best)
def ribbon(V, T, kd, hem, tables, sig=.030, high=.003, wide=(.032, .012)):
    """a bound edge is drawn tight: it runs in an even line however the skin under it folds (told point by point from that skin it stuck out as a beak in the corner of the armpit when the arm hangs, and was all teeth).
       What each point near an armhole shifts is read off a curve laid through what lies `sig` along the edge to both sides of it, as far from the edge as itself"""
    for k in (1, -1):
        L = rim(V, T, kd, hem, k); p = V[L]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; tot = d[-1] + np.linalg.norm(p[-1] - p[0]); h, j = cKDTree(p).query(V, distance_upper_bound=wide[0]); n_ = np.flatnonzero((h < wide[0]) & (kd <= 1)); h, s = h[n_], d[j[n_]]; rr, cc, vv = [], [], []
        for i in range(len(n_)):
            ds = (s - s[i] + tot / 2) % tot - tot / 2; m = np.flatnonzero((np.abs(ds) < 2.4 * sig) & (np.abs(h - h[i]) < 2.5 * high)); w = np.exp(-(ds[m] / sig) ** 2 - ((h[m] - h[i]) / high) ** 2); A = np.stack([np.ones(len(m)), ds[m] / sig, (ds[m] / sig) ** 2], 1); rr.append(np.full(len(m), i)); cc.append(m); vv.append(np.linalg.solve(A.T @ (A * w[:, None]) + 1e-9 * np.eye(3), A.T * w)[0])
        O_ = sp.csr_matrix((np.concatenate(vv), (np.concatenate(rr), np.concatenate(cc))), (len(n_), len(n_))); q = SS(wide[0], wide[1], h)[:, None, None]
        for a in tables:
            if np.abs(a[n_]).max() > 1e-6: a[n_] = a[n_] * (1 - q) + (O_ @ a[n_].reshape(len(n_), -1)).reshape(a[n_].shape) * q
def under(X, hem):
    """how far under the suit the skin is still there to be drawn (mm): a little everywhere, a hand's breadth inward from the armholes, whence a raised arm draws it out"""
    J = joints(); o = np.full(len(X), 6.)
    for sd, k in (('.L', 1), ('.R', -1)): a_ = J[B.JI['ua' + sd]]; o = np.maximum(o, 6 + 44 * SS(.135, .105, np.linalg.norm((X - a_) * [1, .8, 1], axis=1)) * SS(.030, .055, X[:, 0] * k))
    return o
def holes(X):
    """how near the armholes (0..1): no shade of the hem is painted on the skin there, for the hem does not stay"""
    J = joints(); return np.maximum(*[SS(.175, .145, np.linalg.norm((X - J[B.JI['ua' + sd]]) * [1, .8, 1], axis=1)) * SS(.050, .075, X[:, 0] * k) for sd, k in (('.L', 1), ('.R', -1))])
def load():
    import pack as PK
    z0 = np.load(W + 'flex/w/in.npz'); X, F = z0['X'].astype(float), z0['F']; Nx = B.normals(X, B.tri(F)); fl = np.load(W + 'flexed.npz'); W77 = np.zeros((len(X), 77)); np.put_along_axis(W77, fl['bone'].astype(int), fl['share'].astype(float), 1); z = np.load(W + 'sewn.npz'); V, N, T, kd = z['V'].astype(float), z['N'].astype(float), z['T'], z['kind'].astype(int); N = facing(V, N, itself(T, len(V), 9000)); i, w = PK.borrow(V, N, X, Nx, 10, .005); hem = np.load(W + 'hem3.npy').astype(float); return X, Nx, F, hem, W77, V, N, T, kd, i, w
if __name__ == '__main__':
    import sys, os, cv2, clay as CL, time
    from posedlook import C
    t0 = time.time(); X, Nx, F, hem, W77, V, N, T, kd, i, w = load(); so = Solved(X, W77); ve = Vest(V, N, T, kd, X, Nx, F, hem, W77, i, w, so); F3 = ve.F3; print('taut skin made %.0f s' % (time.time() - t0)); lim = under(X, hem); vis = (hem[F] - lim[F]).min(1) < 0; vis &= (X[F][:, :, 1].min(1) > .02); fs = B.tri(F[vis]); A = [a.split('@') for a in sys.argv[2:]]; ps = sorted({int(a[0]) for a in A}); at = {p: ve.at(p) for p in ps}; print('laid %.0f s' % (time.time() - t0)); o = []; in_ = SS(3.0, 11, hem) * .0022
    for a in A:
        p = int(a[0]); v = [float(x) for x in a[1].split(',')]; Y = so.skin(p); Ny = B.normals(Y, F3); S = at[p]; Yd = Y - Ny * in_[:, None]; Nn = np.vstack([Ny, B.normals(S, T)]); cl = np.vstack([np.tile((150, 172, 214.), (len(Y), 1)), np.array([C[6 + q] for q in kd])]); o.append(CL.draw(np.vstack([Yd, S]) + [0, GROUND, 0], None, v[0], (v[2], v[3], v[4]), 420, 1., v[1], col=cl, tri=np.r_[fs, T + len(Y)], N=Nn, lamp=(.45, .55, .7)))
    k = 6; r = [np.hstack(o[j:j + k]) for j in range(0, len(o), k)]; wd = max(x.shape[1] for x in r); im = np.vstack([cv2.copyMakeBorder(x, 0, 0, 0, wd - x.shape[1], cv2.BORDER_CONSTANT) for x in r]); cv2.imwrite(O + sys.argv[1] + '.jpg', im, [1, 90]); print(im.shape, '%.0f s' % (time.time() - t0))
