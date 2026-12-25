"""His body for the man he was before he drank (tools/wife/man.py sews that man's clothes): MakeHuman's own points, those of its nets
   for clothes among them, fitted to him and as he stands in his model; his joints, the shares of the bones, how each bone is turned
   there; and the skin of his finished head. -> w/man_base.npz"""
import numpy as np, pickle
import dense as DN, align as AL, fit as T, ras as R
from place import W
if __name__ == '__main__':
    h = pickle.load(open(W + 'head.pkl', 'rb')); X = h['X'].astype(float); y0 = X[:, 1].min(); X = X - [0, y0, 0]; st = pickle.load(open(W + 'align3.pkl', 'rb')); th = DN.mpose(st); G, P = AL.fk(th, st['Q']); V = st['X'].copy(); V[:T.NV] += st['D']; w = np.asarray(T.WJ, float); w = w / w.sum(1, keepdims=True); Y, _, _ = AL.lbs(V, w, G, P, st['Q'])
    N = R.normals(X, R.tri(h['F'])); hd = np.flatnonzero(h['W'][:, T.JI['head']] > .5); np.savez(W + 'man_base.npz', V=Y - [0, y0, 0], W=w, Q=P - [0, y0, 0], G=G, HX=X[hd], HN=N[hd]); print('man_base', len(Y), 'points, head', len(hd))
