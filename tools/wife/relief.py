"""The face's relief: how the skin leans in the pictures (lean.py), all pictures' readings joined on the finely cut head, both sides alike,
   and the head's points raised or sunk along their own way until it leans so; the fit (facefit.py) holds the broad shape. Where hair hides
   the skin it is drawn smooth between. -> w/head3.npz (points of the head cut LV times, its quads, the coarse mesh's quads it came from)"""
import warnings; warnings.filterwarnings('ignore')
import sys, os, time, numpy as np, cv2, scipy.sparse as sp, scipy.sparse.linalg as sl; sp.linalg = sl
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
import base as B, ras as R, fit as T
from place import *
NV = B.NV; LV = int(os.environ.get('LV', '3')); K = 3.0   # (samples to a picture's pixel)
def lean(n, soft=1.0):
    z = np.load(W + 'nrm/%s.npz' % n); m = z['n'].astype(np.float32); m = np.dstack([-m[..., 0], m[..., 1], m[..., 2]]); at = z['at']; w, h = int((at[2] - at[0]) * K), int((at[3] - at[1]) * K); m = cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA if m.shape[1] > w else cv2.INTER_CUBIC); m = cv2.GaussianBlur(m, (0, 0), soft); return str(z['v']), at, m / np.maximum(np.linalg.norm(m, axis=2, keepdims=True), 1e-6)
def turn(m, n, w):
    """the turn that takes the read leans to the model's best"""
    for _ in range(4): U, s, Vt = np.linalg.svd((n * w[:, None]).T @ m); r = U @ np.diag([1, 1, np.sign(np.linalg.det(U @ Vt))]) @ Vt; d = 1 - (n * (m @ r.T)).sum(1); w = w / (1 + (d / .03) ** 2)
    return r
BROW = ([70, 63, 105, 66, 107, 55, 65, 52, 53, 46], [300, 293, 334, 296, 336, 285, 295, 282, 283, 276]); EYES = ([263, 249, 390, 373, 374, 380, 381, 382, 362, 398, 384, 385, 386, 387, 388, 466], [33, 7, 163, 144, 145, 153, 154, 155, 133, 173, 157, 158, 159, 160, 161, 246])
def hidden(v):
    """hair in the picture, brows and eyes: no skin to be read there"""
    import face as FC; l = (T.LAB[v] == 3).astype(np.uint8); n, c, st, _ = cv2.connectedComponentsWithStats(l); l[st[c, cv2.CC_STAT_AREA] < 40] = 0
    if v in FC.F2:
        pt = lambda r: np.round(FC.F2[v][r, :2]).astype(np.int32); m = np.zeros_like(l); cv2.fillPoly(m, [cv2.convexHull(pt([61, 291, 0, 17, 37, 267, 84, 314]))], 1); cv2.fillPoly(m, [cv2.convexHull(pt([129, 358, 2, 1, 98, 327]))], 1); l[cv2.dilate(m, np.ones((5, 5), np.uint8)) > 0] = 0
        for r in EYES: cv2.fillPoly(l, [pt(r)], 1)
        for r in BROW: cv2.fillPoly(l, [cv2.convexHull(pt(r))], 1)
    ear = dict(f=[(761, 270), (768, 262), (780, 261), (790, 270), (795, 285), (794, 298), (786, 314), (775, 327), (762, 331), (750, 329), (745, 312), (746, 285)], a=[(833, 262), (842, 261), (852, 263), (860, 272), (861, 285), (855, 305), (840, 326), (826, 333), (824, 322), (826, 290)]).get(v)
    if ear: cv2.fillPoly(l, [np.array(ear, np.int32)], 0)
    if v == 'f': cv2.fillPoly(l, [np.array([(655, 276), (663, 275), (684, 283), (661, 296), (654, 290)], np.int32), np.array([(650, 248), (668, 246), (690, 252), (690, 262), (668, 257), (650, 257)], np.int32)], 1)
    return l
def read(X, F3, N, q, f, piece, k=1.):
    """what one picture says of each point: how it leans, and how surely"""
    v, at, m = piece; Rm = Ro.from_rotvec(q[:3]).as_matrix(); Y_ = X @ Rm.T + q[3:6]; z = -Y_[:, 2]; Q = np.c_[(750 + f * Y_[:, 0] / z - at[0]) * K, (1000 - f * Y_[:, 1] / z - at[1]) * K, z]; H, Wd = m.shape[:2]; tid, zb, bc = R.raster(Q, F3, Wd, H); on = tid >= 0; fa = F3[tid[on]]; b_ = np.c_[bc[on], 1 - bc[on].sum(1)]; nm = np.zeros((H, Wd, 3)); nm[on] = B.unit((N[fa] * b_[..., None]).sum(1) @ Rm.T)
    lab = T.LAB[v].copy(); hd = hidden(v); lab[(hd == 0) & (lab == 3)] = 2; far = np.minimum(cv2.distanceTransform((hd == 0).astype(np.uint8), cv2.DIST_L2, 5) - 1., 1.8 * cv2.distanceTransform(((lab == 2) | (hd == 1) | (lab == 3)).astype(np.uint8), cv2.DIST_L2, 5) - 1); tr = np.clip(far / 5.5, 0, 1).astype(np.float32); tr = cv2.resize(tr[at[1]:at[3], at[0]:at[2]], (Wd, H), interpolation=cv2.INTER_LINEAR)
    gx, gy = np.meshgrid(np.arange(Wd), np.arange(H)); a, b = (gx / K + at[0] - 750) / f, -(gy / K + at[1] - 1000) / f; fac = -(nm[..., 0] * a + nm[..., 1] * b - nm[..., 2]); w = on * tr * np.clip((fac - .3) / .4, 0, 1); i = np.flatnonzero(w.ravel() > .1)[::7]; r = turn(m.reshape(-1, 3)[i], nm.reshape(-1, 3)[i], w.ravel()[i]); off = np.degrees(np.arccos(np.clip(((m @ r.T) * nm).sum(2), -1, 1)))
    x, y = np.clip(Q[:, 0], 0, Wd - 1.01), np.clip(Q[:, 1], 0, H - 1.01); inn = (Q[:, 0] > 1) & (Q[:, 1] > 1) & (Q[:, 0] < Wd - 2) & (Q[:, 1] < H - 2); zz = R.samp(cv2.dilate(np.where(on, zb, 0).astype(np.float32), np.ones((3, 3), np.uint8)), np.c_[x, y])[:, 0]; vis = inn & (z < zz + .0010); c = -((N @ Rm.T) * B.unit(Y_)).sum(1); w_ = vis * R.samp(tr, np.c_[x, y])[:, 0] * np.clip((c - .12) / .55, 0, 1) ** 1.5 * k; n = B.unit(R.samp(m, np.c_[x, y]) @ r.T) @ Rm
    print('%s %.1f°' % (v, (off * w).sum() / w.sum()), end=' '); return n, w_
def rise(X, E, v, Nh, c, Nb, lam, bend, mu=.01, it=700):
    """how far each point goes along v so that the edges lie square to Nh (as surely as c), its own leans Nb held a little, no further than lam lets it; where `bend`, drawn smooth"""
    i, j = E.T; d = X[i] - X[j]; le = np.linalg.norm(d, axis=1); m = len(E); n = len(X); r0 = np.arange(m); rows = []; rhs = []
    for Q_, w in ((Nh, np.sqrt(np.minimum(c[i], c[j]))), (Nb, np.sqrt(mu * (1.02 - np.minimum(c[i], c[j]))))):
        q = B.unit(Q_[i] + Q_[j]); a = w / le; rows.append(sp.csr_matrix((np.r_[a * (q * v[i]).sum(1), -a * (q * v[j]).sum(1)], (np.r_[r0, r0], np.r_[i, j])), (m, n))); rhs.append(-a * (q * d).sum(1))
    A_ = sp.coo_matrix((np.ones(2 * m), (np.r_[i, j], np.r_[j, i])), (n, n)).tocsr(); dg = np.asarray(A_.sum(1)).ravel(); L = sp.diags(1 / dg) @ A_ - sp.identity(n); el = np.bincount(np.r_[i, j], np.r_[le, le], n) / dg; k = np.sqrt(bend) / el ** 2; C = sp.csr_matrix(n * [0.] if False else (n, n)); LX = L @ X
    for a in range(3): C = C + sp.diags(v[:, a]) @ L @ sp.diags(v[:, a])
    rows.append(sp.diags(k) @ C); rhs.append(-k * (LX * v).sum(1)); G = sp.vstack(rows).tocsr(); A = (G.T @ G + sp.diags(lam)).tocsr(); h, bad = sl.cg(A, G.T @ np.concatenate(rhs), rtol=3e-4, maxiter=it, M=sp.diags(1 / A.diagonal())); return h
def shut(X, S, V, LE, dm, inn):
    """the lips' inner edges laid on one another, the skin about them going along"""
    import facefit as FF; k4 = (T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1)[T.F4] > .3).all(1); PL = B.fine(T.F4[k4], np.zeros((k4.sum(), 4, 2)), NV, LV)[1].tocsr(); PL.eliminate_zeros(); MIc = B.mirror()[:NV]; o = np.zeros_like(X); fixed = np.zeros(len(X), bool)
    for sd in (0, 1):
        up, lo = (FF.up_, FF.lo_) if not sd else (MIc[FF.up_], MIc[FF.lo_]); hv = []
        for r in (up, lo):
            adj = {(min(a, b), max(a, b)) for a, b in zip(r[:-1], r[1:])}; inr = np.zeros(NV, bool); inr[r] = True; nn = np.diff(PL.indptr); cand = np.flatnonzero((PL @ (~inr).astype(float) < 1e-9) & (nn <= 2)); hv.append(np.array([i for i in cand if nn[i] == 1 or tuple(sorted(PL.indices[PL.indptr[i]:PL.indptr[i + 1]])) in adj]))
        U, L = hv; ax = lambda i: np.abs(X[i, 0]); U, L = U[np.argsort(ax(U))], L[np.argsort(ax(L))]; at = lambda x, I: np.stack([np.interp(x, ax(I), X[I, c]) for c in range(3)], 1)
        for I, J, dy in ((U, L, -.00012), (L, U, .00012)): m = (X[I] + at(ax(I), J)) / 2; m[:, 0] = X[I, 0]; m[:, 1] += dy * np.clip((ax(U).max() - ax(I)) / .004, 0, 1); m[:, 2] = np.maximum(X[I, 2], at(ax(I), J)[:, 2]) - .0004; o[I] = m - X[I]; fixed[I] = True
    ring = np.flatnonzero(fixed); out = np.flatnonzero(~inn & ~fixed & (dm < .003)); tr_ = cKDTree(X[out][:, :2]); Y1 = X + o
    for i in ring: q = out[tr_.query_ball_point(Y1[i, :2], .0014)]; o[i, 2] = (min(Y1[i, 2], X[q, 2].min() - .0005) if len(q) else Y1[i, 2]) - X[i, 2]
    k_ = np.argsort(X[ring, 0]); o[ring[k_], 2] = np.convolve(np.pad(o[ring[k_], 2], 6, 'edge'), np.ones(13) / 13, 'valid')
    print(' lips were open by up to %.2f mm' % (2e3 * np.abs(o[fixed, 1]).max())); fr = np.flatnonzero(((dm < .0013) & ~inn | (dm < .03) & inn & (X[:, 1] < V[7264, 1] + .03)) & ~fixed); bo = np.flatnonzero(fixed); o[fr] = sl.spsolve((LE[fr][:, fr] + 1e-9 * sp.identity(len(fr))).tocsc(), -(LE[fr][:, bo] @ o[bo])); return X + o
def setting():
    import facefit as FF, face as FC, torch
    z = np.load(W + (sys.argv[1] if len(sys.argv) > 1 else 'head2_c.npz')); V = z['V']; P = np.load(W + 'head_pose.npz'); hw = T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1); F4 = T.F4; k4 = (hw[F4] > .3).all(1); S, _, F, _ = B.fine(F4[k4], np.zeros((k4.sum(), 4, 2)), NV, LV); X = S @ V[:NV]; F3 = B.tri(F); BX = S @ B.read()[0][:NV]; MI = cKDTree(BX).query(BX * [-1, 1, 1])[1]; E = B.edges(F); h1 = S @ hw
    line = lambda p: np.vstack([p, (p + np.roll(p, -1, 0)) / 2]); lidr = np.vstack([line((m @ torch.tensor(V[FF.SUB])).numpy()) for m in FF.RING.values()]); dl = cKDTree(lidr).query(X)[0]; lp = V[np.r_[FF.up_, FF.lo_]]; lp = np.vstack([lp, (lp[1:] + lp[:-1]) / 2]); lp = np.vstack([lp, lp * [-1, 1, 1]]); dm = cKDTree(lp).query(X)[0]; ec = (V[FC.EART].mean(0) + V[FC.EARB].mean(0)) / 2; ear = np.minimum(*[np.linalg.norm(X * [s, 1, 1] - ec, axis=1) for s in (1, -1)])
    mk = lambda ix: (V[FC.FM['I'][ix].reshape(-1)].reshape(-1, 3, 3) * FC.FM['S'][ix][..., None]).sum(1); no = mk(np.array([98, 327, 97, 326])); dn = cKDTree(no).query(X)[0]
    return z, V, P, X, F, F3, MI, E, h1, dl, dm, dn, ear, ec, k4, S
if __name__ == '__main__':
    t0 = time.time(); z, V, P, X, F, F3, MI, E, h1, dl, dm, dn, ear, ec, k4, S_ = setting(); X0 = X.copy(); print(len(X), 'points,', len(F3), 'triangles; %.0f s' % (time.time() - t0)); M1 = np.array([-1., 1, 1]); st = lambda d, a, b: np.clip((d - a) / b, 0, 1)
    use = st(dl, .0010, .0022) * st(dm, .0006, .0012) * st(ear, .030, .010) * st(h1, .75, .2); inn = (S_ @ (z['ineye'] | z['inmouth']).astype(float)) > .02; use = use * ~inn; g_ = sp.csr_matrix((np.r_[np.ones(len(E)), -np.ones(len(E))], (np.tile(np.arange(len(E)), 2), np.r_[E[:, 0], E[:, 1]])), (len(E), len(X))); LE = (g_.T @ g_).tocsr(); fr = np.flatnonzero(inn); bo = np.flatnonzero(~inn); LI = sp.linalg.splu((LE[fr][:, fr] + 1e-9 * sp.identity(len(fr))).tocsc())   # (lids' and lips' very edges, the ears, the neck: as the fit has them)
    mou = V[7264 if False else 0, 1] * 0 + X0[dm < .001][:, 1].mean()
    _m = (np.abs(X0[:, 0]) < .002) & (X0[:, 1] < mou - .02) & (X0[:, 2] > X0[dm < .001][:, 2].mean() - .035); chn = X0[_m][X0[_m][:, 1].argmin()] + [0, .004, .002]; chn[0] = 0; print('chin', np.round(chn * 1e3, 1))
    face_ = np.clip((X[:, 2] - ec[2]) / .012, 0, 1) * st(h1, .75, .2) * st(dl, .004, .004) * st(dm, .003, .004) * st(dn, .006, .004) * st(ear, .032, .01)
    PC = [('face_g', .5), ('near_g', 1.), ('near_a', .7), ('face_a', .4), ('face_f', .7), ('face_d', .2), ('face_e', .35)]; who = list(P['who'])
    for r, (soft, ell) in enumerate(((2.5, .014), (1.0, .010), (.7, .008))):
        N = B.normals(X, F3); sn, sw = np.zeros_like(X), np.zeros(len(X)); LP_ = {n: lean(n, soft) for n, _ in PC}
        for n, k in PC: v = LP_[n][0]; m, w = read(X, F3, N, P['q'][who.index(v)], P['f'][who.index(v)], LP_[n], k); sn += m * w[:, None]; sw += w
        sn = sn + sn[MI] * M1; sw = sw + sw[MI]; Nh = B.unit(sn + 1e-6 * N); agree = np.linalg.norm(sn, axis=1) / np.maximum(sw, 1e-9); c = np.clip(sw * 1.3, 0, 1) * use * np.clip((agree - .85) / .1, 0, 1); v = N.copy(); A_ = B.around(F, len(X))
        for _ in range(12): v = v + A_ @ v
        v = B.unit(v); un = np.clip((-v[:, 1] - .25) / .25, 0, 1) * st(-X[:, 1], -(mou - .012), .008) * st(ear, .030, .012) * st(np.linalg.norm(X - chn, axis=1), .021, .014); c = c * (1 - un); lam = 1 / ell ** 2 * (1 + 30. * (1 - st(h1, .7, .2)) + 40. * (1 - st(ear, .026, .008)) + 3 * (1 - st(dl, .0006, .002)) + 3 * (1 - st(dm, .0004, .002))) * (1 - .75 * face_ * (1 - c)); side = face_ * np.clip(1 - 1.6 * (N[:, 2] - .15), 0, 1); bend = (.0045 ** 2) * face_ * (1 - c) ** 2 + (.0022 ** 2) * side + (.006 ** 2) * un * st(h1, .7, .2) + 1e-9; h = rise(X, E, v, Nh, c, N, lam, bend); h = (h + h[MI]) / 2; mv = h[:, None] * v; mv[fr] = np.stack([LI.solve(-(LE[fr][:, bo] @ mv[bo, a_])) for a_ in range(3)], 1); X = X + mv; print('\n round', r, 'moved %.2f, most %.1f mm; %.0f s' % (1e3 * np.abs(h).mean(), 1e3 * np.abs(h).max(), time.time() - t0), flush=True)
    X = shut(X, S_, V, LE, dm, inn)
    np.savez(W + 'head3.npz', X=X.astype(np.float32), X0=X0.astype(np.float32), F=F.astype(np.int32), quads=np.flatnonzero(k4), lv=LV, eye=z['eye'], rb=z['rb'], inn=inn); import close as CL; sn_ = 0; import earlook as EL; EL.draw(X, F, name='ear3'); e = dict(eye=z['eye'], rb=float(z['rb']), F=F3); CL.draw(X, **e); CL.draw(X, 'a', (610, 235, 830, 415), name='close_3a', **e); CL.draw(X, 'f', (610, 210, 830, 410), name='close_3f', **e)
