"""Her head drawn plainly from several sides, for the finder of faces (facemarks.py) to say which point of the mesh each of its 478 is"""
import sys, numpy as np, cv2, pickle
import base as B, ras as R
from place import *
def paint(V):
    """a plain face on the mesh: skin, lips, brows, and the eyes"""
    n = len(V); C = np.tile(np.array([168., 190., 226.]), (n, 1))
    lip = np.zeros(n)
    for t in ('mouth/mouth-upperlip-volume-incr', 'mouth/mouth-lowerlip-volume-incr'): i, x = B.target(t); lip[i] = np.maximum(lip[i], np.linalg.norm(x, axis=1))
    k = np.clip(lip / lip.max() * 2.2 - .5, 0, 1)[:, None]; C = C * (1 - k) + np.array([110., 105., 190.]) * k
    return C
def eyes(V):
    """the two balls, cut fine and painted"""
    _, _, F, FT, G = B.read(); out = []
    for q in 'lr':
        f = F[G['helper-%s-eye' % q]]; S, _, f2, _ = B.fine(f, np.zeros(f.shape + (2,)), len(V), 3); X = S @ V; c = X.mean(0); r = np.linalg.norm(X - c, axis=1); X = c + (X - c) * (np.median(r) / r)[:, None]; d = B.unit(X - c); a = np.degrees(np.arccos(np.clip(d @ np.array([0, 0, 1.]), -1, 1))); col = np.where((a < 11)[:, None], [15., 12, 12], np.where((a < 29)[:, None], [35., 55, 85], [225., 228, 232])); out.append((X, f2, col))
    return out
def scene(V):
    F = B.read()[2][B.read()[4]['body']]; F = F[V[F].mean(1)[:, 1] > V[:B.NV, 1].max() - .34]; P, T, C = [V], [B.tri(F)], [paint(V)]; b = len(V)
    for X, f, c in eyes(V): P.append(X); T.append(B.tri(f) + b); C.append(c); b += len(X)
    return np.concatenate(P), np.concatenate(T), np.concatenate(C)
VIEWS = [(0, 0), (22, 0), (-22, 0), (0, 14), (0, -14), (38, 5), (-38, 5)]
def cams(V, size=900):
    hd = V[B.read()[4]['helper-l-eye']] if False else V[np.unique(B.read()[2][B.read()[4]['helper-l-eye']])].mean(0) * [0, 1, 1] + [0, -.025, -.04]; o = []
    for y, p in VIEWS: y, p = np.radians([y, p]); d = np.array([np.sin(y) * np.cos(p), np.sin(p), np.cos(y) * np.cos(p)]); o.append(R.Cam(hd + d * 1.1, hd, size * 3.6, size / 2, size / 2))
    return o
if __name__ == '__main__':
    V = np.load(sys.argv[1]) if len(sys.argv) > 1 else B.raw({B.m + 'asian-female-young': .75, B.m + 'caucasian-female-young': .25, B.m + 'universal-female-young-averagemuscle-averageweight': 1.}); P, T, C = scene(V); L = []
    for i, c in enumerate(cams(V)): im, mk, _, _ = R.shade(P, T, c, 900, 900, vcol=C, amb=.45, key=(-.2, .6, .8), back=(190, 190, 190)); L.append(im)
    np.save(W + 'fv_V.npy', V); np.save(W + 'fv.npy', np.array(L)); cv2.imwrite(O + 'fv.jpg', np.hstack([cv2.resize(a, (400, 400)) for a in L[:4]]), [1, 85])
