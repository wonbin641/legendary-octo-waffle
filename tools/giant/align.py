"""The second fitting (after fit.py): turn about, each picture's camera and his joints in it (Gauss and Newton, by hand) and the
   skin itself (one offset D for every point, smooth, alike on both sides), against his outline, the lines where one part of
   him lies before another, the marks and the ties (marks.py). -> w/align.pkl"""
import numpy as np, pickle, cv2, sys, time, concurrent.futures as cf
import scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree
import fit as T, skin as K, ras as R, marks as MK, human as H
from place import W, O, REF
NV, NJ, PAR, JI = T.NV, T.NJ, T.PAR, T.JI
# ---- the skin that shows: not the bag of the mouth nor the eyes'
def islands():
    import scipy.sparse.csgraph as cg
    V, TX, F, FT, G = H.read(); g = H.group('body'); t = FT[g]; n = len(TX); a = np.r_[t[:, 0], t[:, 1], t[:, 2], t[:, 3]]; b = np.r_[t[:, 1], t[:, 2], t[:, 3], t[:, 0]]; k, l = cg.connected_components(sp.coo_matrix((np.ones(len(a)), (a, b)), (n, n))); return l[t[:, 0]]
ISL = islands(); _u, _c = np.unique(ISL, return_counts=True); BAG = np.isin(ISL, [u for u, c in zip(_u, _c) if c in (398, 293)]); F4S = T.F4[~BAG]; FS = R.tri(F4S)
PART = {'head': ('head', 'neck2'), 'arm.R': [n for n in T.JN if n.endswith('.R') and (n[:2] in ('ua', 'fa', 'ha') or n[0] == 'f' and n[1] in '12345')], 'leg.R': ('th.R', 'sh.R', 'ft.R', 'toe.R'), 'foot.R': ('ft.R', 'toe.R'), 'foot.L': ('ft.L', 'toe.L')}
PF = {k: FS[(T.W00[:NV][:, [JI[j] for j in v]].sum(1)[FS] > .5).all(1)] for k, v in PART.items()}
FACE = ('nose', 'nasion', 'glab', 'subn', 'lip', 'lipt', 'lipb', 'lip2', 'chin', 'chinb', 'eye_o', 'eye_i', 'lidu', 'lidl', 'brow', 'wing', 'mouth', 'ear', 'tragus')
MID = ('sho', 'elb', 'wri', 'hip', 'kne', 'ank', 'k3', 'acro', 'gonion', 'c7', 'occ', 'top')   # (judged by eye: they only lead)
def subtree():
    S = np.eye(NJ)
    for i in range(NJ - 1, 0, -1): S[PAR[i]] += S[i]
    return S
SUB = subtree(); rod = lambda v: cv2.Rodrigues(np.asarray(v, float))[0]; unrod = lambda M: cv2.Rodrigues(M)[0].ravel()
def fk(th, Q):
    G = np.zeros((NJ, 3, 3)); P = np.zeros((NJ, 3)); G[0] = rod(th[0]); P[0] = Q[0]
    for i in range(1, NJ): p = PAR[i]; G[i] = G[p] @ rod(th[i]); P[i] = P[p] + G[p] @ (Q[i] - Q[p])
    return G, P
def lbs(X, WX, G, P, Q): M = np.einsum('vj,jab->vab', WX, G); t = WX @ (P - np.einsum('jab,jb->ja', G, Q)); return np.einsum('vab,vb->va', M, X) + t, M, t
# how far each joint is to be thought to turn (radians)
SG = np.full((NJ, 3), .5)
for n in T.JN:
    b = n.split('.')[0]; SG[JI[n]] = {'hips': .02, 'spine': .15, 'chest': .15, 'neck': .25, 'neck2': .2, 'head': .4, 'clav': .15, 'ua': .9, 'fa': .7, 'fat': .5, 'hand': .5, 'th': .4, 'sh': .4, 'ft': .4, 'toe': .12}.get(b, .35)
def cross_rows(arm): z = np.zeros(arm.shape[:-1]); x, y, w = arm[..., 0], arm[..., 1], arm[..., 2]; return np.stack([np.stack([z, -w, y], -1), np.stack([w, z, -x], -1), np.stack([-y, x, z], -1)], -2)   # rows: turned about x, y, z
def camj(c, P):
    q = T.cam(c)(P)[:, :2]; o = []
    for i in range(8): d = np.zeros(8); d[i] = 1e-5; o.append((T.cam(c + d)(P)[:, :2] - q) / 1e-5)
    return q, np.stack(o, 2)
CS = np.array([.06, .06, .06, .1, .1, .1, .12, .05])
def match(k, v, Y, cam, tm, n, far, seed, ties):
    """what is to fall where: (points' numbers (m, c), shares, target, the way it counts (or None: both ways), weight)"""
    P = cam(Y); tid, zb, bc = R.raster(P, FS, 1500, 2000); q, nn = T.edge(tid >= 0); rg = np.random.default_rng(seed + v); sel = rg.permutation(len(q))[:n]; q, nn = q[sel], nn[sel]
    d, j = T.TREE[v].query(np.c_[q, nn * 45]); t = T.EDGE[v][0][j]; tn = T.EDGE[v][1][j]; ok = (np.linalg.norm(t - q, axis=1) < far) & ((tn * nn).sum(1) > .5) & (q[:, 0] > 3) & (q[:, 0] < 1496) & (q[:, 1] > 3) & (q[:, 1] < 1996)
    def under(q, nn, tid, bc, F): xy = np.clip((q - nn * .6).round().astype(int), 0, [1499, 1999]); ti = tid[xy[:, 1], xy[:, 0]]; b = bc[xy[:, 1], xy[:, 0]]; return ti >= 0, F[np.maximum(ti, 0)], np.c_[b, 1 - b.sum(1)]
    g, f, b = under(q, nn, tid, bc, FS); ok &= g; out = [(f[ok], b[ok], t[ok], tn[ok], np.full(ok.sum(), .25 * np.sqrt(2000 / n)))]
    for lv, part, way, pts in MK.LINES:
        if lv != v: continue
        L = np.array(pts, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]; u = np.arange(0, s[-1], 4.0); L = np.c_[np.interp(u, s, L[:, 0]), np.interp(u, s, L[:, 1])]; tg = np.gradient(L, axis=0); nr = np.c_[tg[:, 1], -tg[:, 0]]; nr /= np.maximum(np.linalg.norm(nr, axis=1, keepdims=True), 1e-9)
        w = np.array(way, float)[None] if way is not None else L - [750, 470]; nr *= np.sign((nr * w).sum(1, keepdims=True) + 1e-12); ti2, _, bc2 = R.raster(P, PF[part], 1500, 2000); q, nn = T.edge(ti2 >= 0); d, j = cKDTree(np.c_[q, nn * 45]).query(np.c_[L, nr * 45]); q, nn = q[j], nn[j]; ok = (np.linalg.norm(q - L, axis=1) < far + 15) & ((nn * nr).sum(1) > .4); g, f, b = under(q, nn, ti2, bc2, PF[part]); ok &= g; out.append((f[ok], b[ok], L[ok], nr[ok], np.full(ok.sum(), .6)))
    mk = []
    for nm, tg in MK.MARKS[v].items():
        ix, s = T.ML[nm]; b = nm.split('.')[0]; w = (tg[2] if len(tg) > 2 else 1.0) * (.08 if b in MID else 1.0 if b.startswith(FACE) else .5); mk.append((ix, s, np.array(tg[:2], float), w))
    for nm, (ix, s) in ties.items():
        if v in MK.TIES[nm]: mk.append((ix, s, np.array(MK.TIES[nm][v], float), .5))
    return out, mk, tid, bc
def ties_of(tids):
    o = {}
    for nm, at in MK.TIES.items():
        v = next(iter(at)); tid, bc = tids[v]; x, y = (int(round(a)) for a in at[v])
        if tid[y, x] >= 0: b = bc[y, x]; o[nm] = (FS[tid[y, x]], np.r_[b, 1 - b.sum()])
    return o
def gn(k, v, st, it=4, n=1500, far=40, seed=0):
    """this picture's camera and joints a few steps better"""
    th, c = st['th'][k].copy(), st['cs'][k].copy(); X = st['X'].copy(); X[:NV] += st['DV'][k] if st.get('own') else st['D']; Q = st['Q']; lam = 1e-3
    for r in range(it):
        G, P = fk(th, Q); Y = lbs(X, T.WJ, G, P, Q)[0]; cam = T.cam(c); out, mk, _, _ = match(k, v, Y[:NV], cam, 0, n, far, seed + r, st['ties'])
        m = max([a[0].shape[1] for a in out] + [len(a[0]) for a in mk]); I, S, TG, NR, WT, ONE = [], [], [], [], [], []
        for f, b, t, tn, w in out: I.append(np.pad(f, ((0, 0), (0, m - f.shape[1])))); S.append(np.pad(b, ((0, 0), (0, m - b.shape[1])))); TG.append(t); NR.append(tn); WT.append(w)
        for ix, s, t, w in mk:
            for a in ((1., 0.), (0., 1.)): I.append(np.pad(ix, (0, m - len(ix)))[None]); S.append(np.pad(s, (0, m - len(ix)))[None]); TG.append(t[None]); NR.append(np.array([a])); WT.append(np.array([w]))
        I, S, TG, NR, WT = (np.concatenate(a) for a in (I, S, TG, NR, WT)); u, inv = np.unique(I, return_inverse=True); inv = inv.reshape(I.shape)
        PJ = np.einsum('jab,vjb->vja', G, X[u][:, None] - Q[None]) + P[None]; w = T.WJ[u]; WP = PJ * w[:, :, None]; A = np.einsum('ji,vic->vjc', SUB, WP); B = w @ SUB.T; arm = A - B[:, :, None] * P[None]; dY = cross_rows(arm)   # (v, j, axis, xyz)
        pt = (Y[I] * S[:, :, None]).sum(1); dP = np.zeros((len(I), NJ, 3, 3))
        for a in range(m): dP += dY[inv[:, a]] * S[:, a][:, None, None, None]
        JP, q = K.jac(cam, pt); _, JC = camj(c, pt); nj = np.einsum('mk,mkl->ml', NR, JP); J1 = np.einsum('mjal,ml->mja', dP, nj).reshape(len(I), -1); J2 = np.einsum('mk,mkc->mc', NR, JC); J = np.c_[J1, J2]; r0 = ((q - TG) * NR).sum(1); ww = WT / np.sqrt(1 + (r0 / 12) ** 2); J = J * ww[:, None]; rr = r0 * ww
        # what is thought of the joints: near their rest (a turn about the world's axes is one about the parent's)
        HH = J.T @ J; g = J.T @ rr
        for j in range(NJ): Gp = G[PAR[j]] if PAR[j] >= 0 else np.eye(3); Wj = np.diag(3.0 / SG[j] ** 2); a = Gp @ Wj; HH[j * 3:j * 3 + 3, j * 3:j * 3 + 3] += a @ Gp.T; g[j * 3:j * 3 + 3] += a @ th[j]
        i = np.arange(NJ * 3, NJ * 3 + 8); HH[i, i] += 1.0 / CS ** 2 * 3; g[i] += (c - T.C0[k]) / CS ** 2 * 3 * .02; d = np.linalg.solve(HH + lam * np.diag(np.diag(HH)), -g); dt = np.clip(d[:NJ * 3].reshape(NJ, 3), -.25, .25)
        for j in range(NJ): Gp = G[PAR[j]] if PAR[j] >= 0 else np.eye(3); th[j] = unrod(Gp.T @ rod(dt[j]) @ Gp @ rod(th[j]))
        c = c + d[NJ * 3:]
    return th, c, float((np.abs(r0) * WT).sum() / WT.sum())
def rowsof(k, v, st, Dk, n, far, seed, wface=6.0):
    """the lines of the picture's equations over the skin's offsets"""
    G, P = fk(st['th'][k], st['Q']); Y, M, t = lbs(st['X'][:NV] + Dk, T.WJ[:NV], G, P, st['Q']); cam = T.cam(st['cs'][k]); out, mk, tid, bc = match(k, v, Y, cam, 0, n, far, seed, st['ties']); I, J, S, B = [], [], [], []; m0 = 0
    def add(ix, s, J2, r): nonlocal m0; m, c = ix.shape; a = np.einsum('mk,mckl->mcl', J2, M[ix]) * s[:, :, None]; I.append(np.repeat(np.arange(m0, m0 + m), c * 3)); J.append((ix[:, :, None] * 3 + np.arange(3)).ravel()); S.append(a.ravel()); B.append(r); m0 += m
    for f, b, tt, tn, w in out: p = (Y[f] * b[:, :, None]).sum(1); JJ, q = K.jac(cam, p); r = ((tt - q) * tn).sum(1); ww = w * 1.4 / np.sqrt(1 + (r / 12) ** 2); add(f, b, np.einsum('mk,mkl->ml', tn, JJ) * ww[:, None], r * ww)
    for ix, s, tt, w in mk:
        if (ix >= NV).any() or w < .1: continue
        p = (Y[ix] * s[:, None]).sum(0)[None]; JJ, q = K.jac(cam, p); r = tt - q[0]; ww = w * wface / np.sqrt(1 + (r @ r) / 200)
        for a in (0, 1): add(ix[None], s[None], JJ[:, a] * ww, r[a:a + 1] * ww)
    A = sp.coo_matrix((np.concatenate(S), (np.concatenate(I), np.concatenate(J))), (m0, NV * 3)).tocsr(); return A, np.concatenate(B) + A @ Dk.ravel(), (tid, bc)
def score(st, own):
    o = []; ms = []
    for k, v in enumerate(T.VW):
        G, P = fk(st['th'][k], st['Q']); Y = lbs(st['X'][:NV] + (st['DV'][k] if own else st['D']), T.WJ[:NV], G, P, st['Q'])[0]; c = T.cam(st['cs'][k]); a = T.MASK[v] > 0; o.append(((R.raster(c(Y), FS, 1500, 2000)[0] >= 0) ^ a).sum() / a.sum() * 100); e = []
        for nm, tg in MK.MARKS[v].items():
            ix, s = T.ML[nm]
            if (ix < NV).all() and nm.split('.')[0].startswith(FACE): e.append(np.linalg.norm(c((Y[ix] * s[:, None]).sum(0)[None])[0, :2] - tg[:2]))
        ms.append(np.mean(e))
    return 'outline %s %% | face marks %s px' % (np.round(o, 2), np.round(ms, 1))
def run(rounds=5):
    t0 = time.time(); p = np.load(W + 'fit_p2.npy'); ls, th, cs = T.SPLIT(p); import jax.numpy as jnp
    X, Q = T.shaped(jnp.array(ls), T.V0J, T.WSJ); st = dict(X=np.array(X), Q=np.array(Q), th=np.array(th), cs=np.array(cs), D=np.zeros((NV, 3)), ties={}, ls=np.array(ls)); st['DV'] = [st['D']] * 4; print('start', score(st, 0), flush=True)
    with cf.ThreadPoolExecutor(4) as ex:
        for r in range(rounds):
            far = (45, 35, 28, 22, 18, 16)[min(r, 5)]; z = list(ex.map(lambda k: gn(k, T.VW[k], st, 3, 900, far, r * 10), range(4)))
            for k in range(4): st['th'][k], st['cs'][k] = z[k][0], z[k][1]
            a = list(ex.map(lambda k: rowsof(k, T.VW[k], st, st['D'], 4000, far, r * 7), range(4))); st['ties'] = ties_of({v: a[k][2] for k, v in enumerate(T.VW)})
            st['D'] = K.step([q[0] for q in a], [q[1] for q in a], None, 1.2e6 * .45 ** r, 40., 3e3, st['D']); print('round %d' % r, 'off %s' % np.round([q[2] for q in z], 2), score(st, 0), '%.0f s' % (time.time() - t0), flush=True)
        st['DV'] = [st['D'].copy() for _ in range(4)]
        for r in range(3):
            def one(k): A, b, _ = rowsof(k, T.VW[k], st, st['DV'][k], 5000, 14, 90 + r); return st['D'] + K.step([A], [b - A @ st['D'].ravel()], None, 1.2e5 * .5 ** r, 200., 0, st['DV'][k] - st['D'])
            st['DV'] = list(ex.map(one, range(4)))
    print('own', score(st, 1), '%.0f s' % (time.time() - t0)); fr = []
    for k in range(4): G, P = fk(st['th'][k], Q := st['Q']); fr.append(lbs(st['X'][:NV], T.WJ[:NV], G, P, Q)[1:])
    st['fr'] = fr; pickle.dump(st, open(W + 'align.pkl', 'wb')); print('D: mean %.1f most %.1f mm' % (np.linalg.norm(st['D'], axis=1).mean() * 1e3, np.linalg.norm(st['D'], axis=1).max() * 1e3)); return st
if __name__ == '__main__': st = run(); K.look(st['X'], st['D'], st['fr'], st['cs'], 'align1')
