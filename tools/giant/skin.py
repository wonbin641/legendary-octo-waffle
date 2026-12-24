"""What is still off after fit.py taken up by the skin: every point of the model moved a little (D), smoothly and alike on both
   sides, so that his outline and the landmarks fall where the pictures have them; and for each picture a little more (DV), for
   the four pictures are not quite of one man: only for reading the colours off it. -> w/skin.pkl"""
import concurrent.futures as cf, numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, pickle, sys, time, cv2, os
import fit as T, ras as R, marks as MK
from place import W, O, REF
NV, F, F4 = T.NV, T.F, T.F4
def lap(X):
    """a graph's Laplacian over the quads' edges, each point's own weights summing to 1"""
    e = np.concatenate([F4[:, [0, 1]], F4[:, [1, 2]], F4[:, [2, 3]], F4[:, [3, 0]]]); e = np.unique(np.sort(e, 1), axis=0); A = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (NV, NV)); A = (A + A.T).tocsr(); d = np.asarray(A.sum(1)).ravel(); d[d == 0] = 1; return sp.identity(NV, format='csr') - sp.diags(1 / d) @ A
L = lap(None); el = np.concatenate([F4[:, [0, 1]], F4[:, [1, 2]], F4[:, [2, 3]], F4[:, [3, 0]]]); HL = np.bincount(el.ravel(), np.repeat(np.linalg.norm(T.V0[el[:, 0]] - T.V0[el[:, 1]], axis=1), 2), NV) / np.bincount(el.ravel(), minlength=NV)
def ear():
    m = np.zeros(NV)
    for n in ('ears/l-ear-scale-incr', 'ears/r-ear-scale-incr'):
        i, d = T.H.target(n); k = i < NV; m[i[k]] = np.maximum(m[i[k]], np.linalg.norm(np.asarray(d)[k], axis=1))
    return np.clip(m / m.max() * 3, 0, 1)
EAR = ear(); L2 = (sp.diags(np.clip(.018 / HL, .6, 12) * (1 + 6 * EAR)) @ L).tocsr();   # (a bend costs the same for the same bend in space, however fine the mesh is there)
MI = T.mirror(); FL = np.array([-1., 1, 1])
def frames(p):
    """for each picture: each point's matrix and place, so that posed = M (rest + D) + t"""
    import jax.numpy as jnp
    ls, th, cs = T.SPLIT(p); X, Q = T.shaped(jnp.array(ls), T.V0J, T.WSJ); o = []
    for k in range(4): G, J = T.pose(jnp.array(th[k]), Q); M = np.einsum('vj,jab->vab', T.WJ, np.asarray(G)); t = np.einsum('vj,jb->vb', T.WJ, np.asarray(J) - np.einsum('jab,jb->ja', np.asarray(G), np.asarray(Q))); o.append((M, t))
    return np.asarray(X), o, cs
def jac(cam, X):
    """d(pixel)/d(point): (n, 2, 3)"""
    h = 1e-5; q = cam(X)[:, :2]; return np.stack([(cam(X + h * e)[:, :2] - q) / h for e in np.eye(3)], 2), q
def rows(view, k, X, MT, cam, con, marks=True, wc=.35, wm=1.0):
    """linear rows A D = b (D the 3 NV unknowns) of one picture's outline and landmarks"""
    M, t = MT; I, J, S, B = [], [], [], []; n = 0
    def add(idx, w, J2, r):   # idx (m,c) points, w (m,c) shares, J2 (m,3) the row over the posed point, r (m)
        nonlocal n
        m, c = idx.shape; a = np.einsum('mk,mckl->mcl', J2, M[idx]) * w[:, :, None]; I.append(np.repeat(np.arange(n, n + m), c * 3)); J.append((idx[:, :, None] * 3 + np.arange(3)).ravel()); S.append(a.ravel()); B.append(r); n += m
    Y = np.einsum('vab,vb->va', M, X) + t
    if con is not None:
        ti, b, tt, tn, w = con; m = w > 0; ti, b, tt, tn = ti[m], b[m], tt[m], tn[m]; P = (Y[ti] * b[:, :, None]).sum(1); JJ, q = jac(cam, P); r = ((tt - q) * tn).sum(1); rob = wc / np.sqrt(1 + (r / 14) ** 2); add(ti, b, np.einsum('mk,mkl->ml', tn, JJ) * rob[:, None], r * rob)
    if marks:
        for nm, tg in MK.MARKS[view].items():
            ix, s = T.ML[nm]
            if (ix >= NV).any() or nm.split('.')[0] in ('sho', 'elb', 'wri', 'hip', 'kne', 'ank', 'k3', 'acro'): continue
            P = (Y[ix] * s[:, None]).sum(0)[None]; JJ, q = jac(cam, P); w = wm * (tg[2] if len(tg) > 2 else 1.0)
            for a in (0, 1): add(ix[None], s[None], JJ[:, a] * w, (np.array(tg[:2]) - q[0])[a:a + 1] * w)
    return sp.coo_matrix((np.concatenate(S), (np.concatenate(I), np.concatenate(J))), (n, NV * 3)).tocsr(), np.concatenate(B)
K3 = lambda A: sp.kron(A, sp.identity(3), format='csr')
# what must not be bent much: ears, lips, lids, fingers and toes stay as finely made as they are
STIFF = np.ones(NV)
for b in ('oculi', 'orbicularis', 'oris', 'levator'): pass
SY = sp.identity(NV * 3, format='csr') - sp.csr_matrix((np.tile(FL, NV), (np.arange(NV * 3), (MI[:, None] * 3 + np.arange(3)).ravel())), (NV * 3, NV * 3))
K1 = (L2.T @ L2).tocsr(); SYS = (SY.T @ SY).tocsr(); PC = {}
def step(As, bs, D, kl, k0, ks, x0=None, tol=2e-4, it=400):
    """the best D: As D = bs, bending little (kl), staying small (k0), alike on both sides (ks): conjugate gradients, led by
       the bending's own matrix taken apart once for each kl"""
    A = sp.vstack(As).tocsr(); b = np.concatenate(bs); At = A.T.tocsr(); dg = np.asarray(A.multiply(A).sum(0)).ravel().reshape(NV, 3).mean(1); m = float(dg[dg > 0].mean()) if (dg > 0).any() else 0.
    P = sl.splu((kl * K1 + sp.diags(k0 + 1.0 * ks + dg)).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True))
    def N(x): y = At @ (A @ x); X = x.reshape(NV, 3); y = y + (kl * (K1 @ X)).ravel() + k0 * x; return y + ks * (SYS @ x) if ks else y
    r = At @ b; x = np.zeros(NV * 3) if x0 is None else x0.ravel().copy(); r = r - (N(x) if x0 is not None else 0); r0 = np.linalg.norm(At @ b); z = P.solve(r.reshape(NV, 3)).ravel(); d = z.copy(); rz = r @ z
    for i in range(it):
        q = N(d); al = rz / (d @ q); x += al * d; r -= al * q
        if np.linalg.norm(r) < tol * r0: break
        z = P.solve(r.reshape(NV, 3)).ravel(); n = r @ z; d = z + n / rz * d; rz = n
    return x.reshape(NV, 3)
def errs(X, D, fr, cs, say):
    o = []
    for k, v in enumerate(T.VW):
        Y = np.einsum('vab,vb->va', fr[k][0], X[:NV] + (D[k] if isinstance(D, list) else D)) + fr[k][1]; P = T.cam(cs[k])(Y); mk = R.raster(P, F, 1500, 2000)[0] >= 0; a = T.MASK[v] > 0; o.append((mk ^ a).sum() / a.sum() * 100)
    print(say, 'outside or missing, % of him:', np.round(o, 2), flush=True)
def contour(X, D, fr, cs, far, n, seed):
    o = []
    for k, v in enumerate(T.VW):
        Dk = D[k] if isinstance(D, list) else D; Y = np.einsum('vab,vb->va', fr[k][0], X[:NV] + Dk) + fr[k][1]; P = T.cam(cs[k])(Y); tid, zb, bc = R.raster(P, F, 1500, 2000); q, nn = T.edge(tid >= 0); rg = np.random.default_rng(seed + v); sel = rg.permutation(len(q))[:n]; q, nn = q[sel], nn[sel]
        d, j = T.TREE[v].query(np.c_[q, nn * 45]); t = T.EDGE[v][0][j]; tn = T.EDGE[v][1][j]; ok = (np.linalg.norm(t - q, axis=1) < far) & ((tn * nn).sum(1) > .5) & (q[:, 0] > 3) & (q[:, 0] < 1496) & (q[:, 1] > 3) & (q[:, 1] < 1996)
        xy = np.clip((q - nn * .6).round().astype(int), 0, [1499, 1999]); ti = tid[xy[:, 1], xy[:, 0]]; ok &= ti >= 0; ti = np.where(ti < 0, 0, ti); b = bc[xy[:, 1], xy[:, 0]]; b = np.c_[b, 1 - b.sum(1)]; o.append((F[ti], b, t, tn, ok.astype(float)))
    return o
def solve(p, rounds=6, D=None):
    X, fr, cs = frames(p); fr = [(M[:NV], t[:NV]) for M, t in fr]; D = np.zeros((NV, 3)) if D is None else D; errs(X, D, fr, cs, 'before')
    for r in range(rounds):
        con = contour(X, D, fr, cs, max(40 - r * 5, 14), 5000, r); A, b = zip(*[rows(v, k, X[:NV], fr[k], T.cam(cs[k]), con[k]) if False else rows(v, k, X[:NV] + D, fr[k], T.cam(cs[k]), con[k]) for k, v in enumerate(T.VW)])
        b = [bb + aa @ D.ravel() for aa, bb in zip(A, b)]; kl = 3e6 * .55 ** r; D = step(A, b, D, kl, 60., 4e3, D)
    errs(X, D, fr, cs, 'one shape'); DV = [D.copy() for _ in range(4)]
    for r in range(4):
        con = contour(X, DV, fr, cs, 16, 7000, 50 + r)
        def one(k): a, bb = rows(T.VW[k], k, X[:NV] + DV[k], fr[k], T.cam(cs[k]), con[k], wc=.6); bb = bb + a @ (DV[k] - D).ravel(); return D + step([a], [bb], None, 2.5e5 * .6 ** r, 300., 0, DV[k] - D)
        with cf.ThreadPoolExecutor(4) as ex: DV = list(ex.map(one, range(4)))
    errs(X, DV, fr, cs, 'each its own'); return X, D, DV, fr, cs
def look(X, D, fr, cs, name, s=.5, amb=.35):
    o = []
    for k, v in enumerate(T.VW):
        Y = np.einsum('vab,vb->va', fr[k][0], X[:NV] + (D[k] if isinstance(D, list) else D)) + fr[k][1]; im = cv2.imread(REF + '%d.jpg' % v); q, mk, _, _ = R.shade(Y, F, T.cam(cs[k]), 1500, 2000, amb=amb); o.append(cv2.resize(np.vstack([im, q]), None, fx=s, fy=s, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + name + '.jpg', np.hstack(o), [1, 88])
if __name__ == '__main__':
    t = time.time(); p = np.load(W + 'fit_p2.npy'); X, D, DV, fr, cs = solve(p); print('%.0f s' % (time.time() - t), 'D: mean %.1f mm, most %.1f mm' % (np.linalg.norm(D, axis=1).mean() * 1e3, np.linalg.norm(D, axis=1).max() * 1e3))
    pickle.dump(dict(p=p, X=X, D=D, DV=DV, fr=fr, cs=cs), open(W + 'skin.pkl', 'wb')); look(X, D, fr, cs, 'skin1')
