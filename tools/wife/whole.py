"""The whole of her, finely cut, once as the pictures have her (PRE: their colours are read with it) and once as the game will (POST: the
   grown look). -> w/whole<level>.npz: X (post), P (pre), F quads, U (each corner's place in MakeHuman's own picture), Q (the coarse quad)"""
import sys, numpy as np, scipy.sparse as sp, base as B, fit as T
from scipy.spatial import cKDTree
from place import *
NV = B.NV
def cutq(F, lv): return np.tile(np.arange(len(F)), 4 ** lv)   # (each cut lays the four quarters of all quads one after the other)
def matrix(lv): b = B.read(); f = b[4]['body']; return B.fine(b[2][f], b[1][b[3][f]], NV, lv)
def whole(lv):
    S, PL, F, U = matrix(lv); S = S.tocsr(); PL = PL.tocsr(); z = np.load(W + 'head4.npz'); Vp = np.load(W + 'head2_c.npz')['V'][:NV]; Vq = z['V'][:NV]; dH = np.load(W + 'clean_D.npy'); Vp = Vp + dH; Vq = Vq + dH; k4 = z['quads']; L3 = int(z['lv']); Sh, Ph, Fh, _ = B.fine(T.F4[k4], np.zeros((len(k4), 4, 2)), NV, L3); b0 = B.read()[0][:NV]; key = lambda P_: P_ @ b0
    P = S @ Vp; X = S @ Vq; dP = z['PRE'].astype(float) - Sh @ Vp; dX = z['X'].astype(float) - Sh @ Vq
    d, i = cKDTree(key(Ph)).query(key(PL)); own = d < 1e-7; rim_ = np.zeros(NV, bool); e = np.concatenate([T.F4[k4][:, [0, 1]], T.F4[k4][:, [1, 2]], T.F4[k4][:, [2, 3]], T.F4[k4][:, [3, 0]]]); q = np.sort(e, 1) @ np.array([NV, 1]); u, c = np.unique(q, return_counts=True); bd = u[c == 1]; rim_[bd // NV] = True; rim_[bd % NV] = True; hw = np.asarray(PL @ T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1)); fade = np.clip((hw - .34) / .2, 0, 1); fade = fade * fade * (3 - 2 * fade)
    P[own] += dP[i[own]] * fade[own][:, None]; X[own] += dX[i[own]] * fade[own][:, None]; print('level', lv, len(X), 'points', len(F), 'quads; the head has', own.sum()); return X, P, F, U, S, PL
CREST = [[.050, .459, -.004], [.062, .454, -.006], [.080, .450, -.008], [.100, .448, -.008], [.118, .447, -.006], [.130, .446, -.004]]
OUTSIDE = [[.128, .4480, -.002], [.1429, .4418, .0015], [.1541, .4355, .004], [.1653, .4235, .0011], [.1787, .4049, -.0015], [.1864, .3934, -.0003], [.1940, .3819, .0014], [.2066, .3626, .0045], [.2200, .3380, .0040]]
def shoulders(X, F):
    """over the top of each shoulder and down its outside ran an edge like a roof's, where what the pictures from the front show of it met what those from behind do: drawn round"""
    import grown as GR; E = B.edges(F); q = X * np.where(X[:, :1] < 0, [-1, 1, 1], [1, 1, 1]); ss = lambda a, b, t: (lambda u: u * u * (3 - 2 * u))(np.clip((t - a) / (b - a), 0, 1)); o = X
    def by(l, st, r0, r1): l = np.array(l); p = np.vstack([np.linspace(a, b, 24) for a, b in zip(l[:-1], l[1:])]); return ss(r1, r0, cKDTree(p * st).query(q * st)[0])
    for l, st, r0, r1, bl in ((CREST, [1, .8, .8], .025, .052, .018), (OUTSIDE, [1, 1, 1], .014, .034, .016), (OUTSIDE, [1, 1, 1], .010, .026, .012)): o = GR.rounded(o, E, by(l, np.array(st), r0, r1), bl)
    print('shoulders drawn round, most %.1f mm' % (np.linalg.norm(o - X, axis=1).max() * 1e3)); return o
if __name__ == '__main__':
    for lv in (3, 2):   # (the finer one first: the coarser one's points are its first ones, and move as those do)
        X, P, F, U, S, PL = whole(lv); by = shoulders(X, F) - X if lv == 3 else by[:len(X)]; X, P = X + by, P + by; np.savez(W + 'whole%d.npz' % lv, X=X.astype(np.float32), P=P.astype(np.float32), F=F.astype(np.int32), U=U.astype(np.float32), Q=cutq(T.F4, lv).astype(np.int32)); w = (PL @ sp.csr_matrix(T.WJ[:NV])).tocsr(); sp.save_npz(W + 'whole%d_w.npz' % lv, w)
