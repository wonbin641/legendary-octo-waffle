"""Where the skin of her arms, shoulders, neck and hands lies in its own picture (4096 x 3328): MakeHuman's islands laid out anew"""
import numpy as np, base as B, scipy.sparse as sp, scipy.sparse.csgraph as cg
from functools import lru_cache
from place import *
BW, BH = 4096, 3328; PAD = 14
@lru_cache(None)
def islands():
    """for each of the body's quads (its own order) which island of the picture it is in"""
    f = B.read()[4]['body']; FT = B.read()[3][f]; n = len(B.read()[1]); e = np.concatenate([FT[:, [0, 1]], FT[:, [1, 2]], FT[:, [2, 3]]]); l = cg.connected_components(sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), False)[1][FT[:, 0]]; return np.unique(l, return_inverse=True)[1]
HEAD, MOUTH, TRUNK, HANDR, HANDL, FOOTR, FOOTL = 0, 1, 2, 4, 7, 5, 8
def visible(X, F, Q, hem):
    """the quads that are to be drawn: what neither suit nor sock nor shoe covers (a little of what lies under their edges, too)"""
    import looks as LO, vest as VS; il = islands()[Q]; v = ((hem - VS.under(X, hem))[F].min(1) < 0) & ((X[F][:, :, 1].max(1) > -.762)); return v & ~LO.pocket()[Q]
def places(U, il):
    """MakeHuman's places of the corners (n, 4, 2) and islands -> places in this picture (0..1, y down); what is low on the leg gets one place of plain skin"""
    p = U * 1400; o = np.zeros_like(U); lo = np.array([13., 1008.]); hi = np.array([1053., 1363.5]); k = (BW - 2 * PAD) / (hi - lo)[0]; h1 = (hi - lo)[1] * k; m = il == TRUNK; o[m] = np.stack([PAD + (p[m][..., 0] - lo[0]) * k, PAD + (hi[1] - p[m][..., 1]) * k], -1); y0 = h1 + 3 * PAD
    for i, (isl, a) in enumerate(((HANDR, (506., 16.)), (HANDL, (798., 15.)))): k2 = min((BW / 2 - 2 * PAD) / 270.5, (BH - y0 - PAD) / 261.); m = il == isl; o[m] = np.stack([PAD + i * BW / 2 + (p[m][..., 0] - a[0]) * k2, y0 + (a[1] + 260.5 - p[m][..., 1]) * k2], -1)
    # what the armholes show of her back lies lower in MakeHuman's own picture: two pieces, in the empty middle
    back = (il == TRUNK) & (p[..., 1].max(1) < 1000) & (p[..., 1].min(1) > 900)
    for i, (m, x0) in enumerate(((back & (p[..., 0].mean(1) > 532), 695.), (back & (p[..., 0].mean(1) <= 532), 188.))): o[m] = np.stack([1640 + (p[m][..., 0] - x0) * k, 1270 + i * 330 + (1000 - p[m][..., 1]) * k], -1)
    low = ((il == FOOTL) | (il == FOOTR) | ((il == TRUNK) & (p[..., 1].max(1) < 1000))) & ~back; o[low] = [BW * .5, PAD + 150]; return o / [BW, BH], low
NAIL = {1: (.0045, .00525, .0012), 2: (.0036, .0059, 0.), 3: (.0033, .00535, -.0004), 4: (.0032, .0058, .00035), 5: (.0027, .00355, -.0002)}   # (where that ring lies in her own hand: half the nail's breadth and length, how far off the middle; tried with nailring.py)
@lru_cache(None)
def nails():
    """each finger's end, 1..5 left, 6..10 right: its tip, the ways along it (out), across it and out of its back, half its breadth, where its last joint is, half the nail's breadth and length, how far off the middle it lies. The back is told by the net: it has a narrow ring about each nail"""
    import pose as PO; V = np.load(W + 'head4.npz')['V'].astype(float); Vb = V[:B.NV] + np.load(W + 'clean_D.npy'); J = PO.rests(V); f = B.read()[2][B.read()[4]['body']]; w = B.weights()[:B.NV]; c = Vb[f].mean(1); n = B.unit(np.cross(Vb[f[:, 2]] - Vb[f[:, 0]], Vb[f[:, 3]] - Vb[f[:, 1]])); el = np.stack([np.linalg.norm(Vb[f[:, k]] - Vb[f[:, (k + 1) % 4]], axis=1) for k in range(4)], 1); thin = np.minimum(np.minimum(el[:, 0], el[:, 2]), np.minimum(el[:, 1], el[:, 3])); fr = {}
    for si, s in enumerate('LR'):
        for fi in range(1, 6):
            wj = w[:, B.JI['f%d3.%s' % (fi, s)]]; a, b = J[B.JI['f%d2.%s' % (fi, s)]], J[B.JI['f%d3.%s' % (fi, s)]]; k = np.flatnonzero(wj > .5); d = B.unit((b - a)[None])[0]
            for _ in range(3): q = (Vb[k] - b) @ d; tip = Vb[k][q > q.max() - .0012].mean(0); d = B.unit((tip - b)[None])[0]
            L = np.linalg.norm(tip - b); al = (c - b) @ d / L; t = np.flatnonzero((wj[f].mean(1) > .5) & (thin < .0009) & (al > .4) & (al < .98)); m = n[t].mean(0); nb = B.unit((m - d * (m @ d))[None])[0]; sd = np.cross(nb, d); r = (Vb[k] - b) @ d / L; hw = np.abs((Vb[k][(r > .45) & (r < .8)] - tip) @ sd).max(); x, y, m = NAIL[fi]; fr[si * 5 + fi] = (tip, d, sd, nb, hw, b, x, y, m * (1, -1)[si])
    return fr
def nail(X, N):
    """for points: how far (metres) within a nail's edge (+), which finger's end is nearest, places along and across it (1 = its rim)"""
    o = np.full(len(X), -1.); who = np.zeros(len(X), int); pa = np.zeros((len(X), 2))
    for i, (tip, d, sd, nb, hw, b, hwn, hl, mid) in nails().items():
        q = X - tip; m = np.flatnonzero((np.abs(q) < .03).all(1)); a, s = q[m] @ d, q[m] @ sd - mid; r = ((np.abs(s) / hwn) ** 2.5 + (np.abs(a + hl + .0002) / hl) ** 2.5) ** (1 / 2.5); v = (1 - r) * hwn; v = np.where(N[m] @ nb > .1, v, -1); k = v > o[m]; o[m[k]] = v[k]; who[m[k]] = i; pa[m[k]] = np.stack([(a + hl) / hl, s / hwn], 1)[k]
    return o, who, pa
if __name__ == '__main__': print({k: (v[3].round(2).tolist(), [round(q * 1e3, 1) for q in (v[4], *v[6:])]) for k, v in nails().items()})
