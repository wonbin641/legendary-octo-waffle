"""Tiny folds in her fine net (triangles that look the wrong way: the game does not draw those, so one looked through a hair's breadth of her): found and drawn even"""
import numpy as np, scipy.sparse as sp, base as B, bodypic as BP
from place import *
def turned(X, T, n, rings=3):
    """which triangles look against the skin about them"""
    fn = np.cross(X[T[:, 1]] - X[T[:, 0]], X[T[:, 2]] - X[T[:, 0]]); un = B.unit(fn); N = np.zeros((n, 3))
    for k in range(3): np.add.at(N, T[:, k], un * np.minimum(np.linalg.norm(fn, axis=1), 1e-6)[:, None])
    N = B.unit(N); E = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0); A = sp.coo_matrix((np.ones(2 * len(E)), (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), (n, n)).tocsr()
    for _ in range(rings): N = B.unit(N + A @ N)
    return (un * N[T].mean(1)).sum(1), A
def unfold(X, F, m, most=60, say=True):
    """m: the quads that are drawn and are open skin"""
    X = X.copy(); T = B.tri(F[m]); n = len(X); X0 = X.copy(); c = None
    for it in range(most):
        d, A = turned(X, T, n) if it % 3 == 0 else (d, A); bad = d < .05
        if it % 3 == 0:
            if c is None: c = np.maximum(np.asarray(A.sum(1)).ravel(), 1)[:, None]; first = int(bad.sum()); where = X[T[bad]].mean(1)
            if not bad.any(): break
            w = np.zeros(n); w[T[bad].ravel()] = 1; w = np.maximum(w, .6 * (A @ w > 0)); w = np.maximum(w, .3 * (A @ w > 0))
        X += .5 * w[:, None] * (A @ X / c - X)
    if say: print('folds in the net: %d triangles, now %d; points moved most %.2f mm' % (first, int(bad.sum()), np.linalg.norm(X - X0, axis=1).max() * 1e3))
    return X, where
