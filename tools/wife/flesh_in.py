"""What tools/giant/flex.py asks for, of her: her points, quads, shares and joints, her lowest at nought. -> w/flex/w/in.npz"""
import os, numpy as np, colour as C, pose as PO, base as B
from place import *
from scipy.spatial import cKDTree
D = Y + '/w/flex/w/'; os.makedirs(D, exist_ok=True)
X, P, F, U, Q, Wm = C.load(2); J = PO.joints(np.load(W + 'head4.npz')['V']); W54 = np.asarray(Wm.todense()); W54 = np.clip(W54, 0, None); W54 /= W54.sum(1, keepdims=True); t = cKDTree(X); ji = B.JI
unit = lambda a: a / np.linalg.norm(a)
def middle(p, a, r=.09, h=.006):
    """the middle of what a cut square to a through p shows"""
    d = (X - p) @ a; m = (np.abs(d) < h) & (np.linalg.norm(X - p, axis=1) < r); q = X[m] - np.outer((X[m] - p) @ a, a); e1 = unit(np.cross(a, [0, 0, 1.])); e2 = np.cross(a, e1); u, v = (q - p) @ e1, (q - p) @ e2; return p + e1 * (u.min() + u.max()) / 2 + e2 * (v.min() + v.max()) / 2, np.ptp(u), np.ptp(v)
print('tall', np.ptp(X[:, 1]), 'lowest', X[:, 1].min())
J2 = J.copy()
for s in ('.L', '.R'):
    for n, a, b in (('fa', 'ua', 'fa'), ('hand', 'fa', 'hand'), ('sh', 'th', 'sh'), ('ft', 'sh', 'ft')):
        p = J[ji[n + s]]; ax = unit(J[ji[b + s]] - J[ji[a + s]]); c, w1, w2 = middle(p, ax); print(n + s, 'joint', p.round(4), 'to the skin %.1f mm' % (t.query(p)[0] * 1e3), 'middle off', ((c - p) * 1e3).round(1), 'across %.0f x %.0f' % (w1 * 1e3, w2 * 1e3))
    for n in ('ua', 'th', 'clav'): p = J[ji[n + s]]; print(n + s, p.round(4), 'to the skin %.1f mm' % (t.query(p)[0] * 1e3))
for n in ('hips', 'spine', 'chest', 'neck', 'neck2', 'head'): print(n, J[ji[n]].round(4))
np.savez(D + 'in.npz', X=X, F=F, W=W54.astype(np.float32), J=J)
