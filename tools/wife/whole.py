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
if __name__ == '__main__':
    for lv in (2, 3):
        X, P, F, U, S, PL = whole(lv); np.savez(W + 'whole%d.npz' % lv, X=X.astype(np.float32), P=P.astype(np.float32), F=F.astype(np.int32), U=U.astype(np.float32), Q=cutq(T.F4, lv).astype(np.int32)); w = (PL @ sp.csr_matrix(T.WJ[:NV])).tocsr(); sp.save_npz(W + 'whole%d_w.npz' % lv, w)
