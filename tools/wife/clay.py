"""Her figure from any side, dressed: the bare body itself is never drawn, only what her clothes leave free (shown) and her clothes"""
import sys, numpy as np, cv2, base as B, ras as R
from place import *
def shown(Q):
    """which quads of the body may be drawn at all: head, neck, arms, hands"""
    import fit as T; ok = [i for i, n in enumerate(T.JN) if n.split('.')[0] in ('head', 'neck', 'neck2', 'ua', 'fa', 'fat', 'hand') or (n[0] == 'f' and n[1] in '12345')]; return (T.WJ[:B.NV][:, ok].sum(1)[T.F4].min(1) > .5)[Q]
def draw(X, F, yaw=0, box=None, H=1000, asp=.5, pitch=0, name=None, col=None, lamp=(.45, .6, .7), N=None, tri=None, dist=4.):
    """orthographic-ish picture; box = (cx, cy, height) in metres"""
    a, e = np.radians(yaw), np.radians(pitch); Ry = np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]]); Rx = np.array([[1, 0, 0], [0, np.cos(e), -np.sin(e)], [0, np.sin(e), np.cos(e)]]); M = Rx @ Ry; Y_ = X @ M.T; T3 = B.tri(F) if tri is None else tri; N = B.normals(X, T3) if N is None else N; n_ = N @ M.T; cx, cy, h = box or ((Y_[:, 0].max() + Y_[:, 0].min()) / 2, (Y_[:, 1].max() + Y_[:, 1].min()) / 2, np.ptp(Y_[:, 1]) * 1.04); W_ = int(H * asp); k = H / h; z = dist - Y_[:, 2]; p = np.c_[W_ / 2 + (Y_[:, 0] - cx) * k * dist / z, H / 2 - (Y_[:, 1] - cy) * k * dist / z, z]; tid, zb, bc = R.raster(p, T3, W_, H); m = tid >= 0; b = np.c_[bc[m], 1 - bc[m].sum(1)][..., None]; f = T3[tid[m]]; nn = B.unit((n_[f] * b).sum(1)); L = B.unit(np.array([lamp]))[0]; l = np.clip(nn @ L, 0, 1) * .72 + .16 * (nn[:, 1] * .5 + .5) + .08; im = np.full((H, W_, 3), 45, np.float32); c = np.array([205, 212, 225.]) if col is None else (col[f] * b).sum(1); im[m] = l[:, None] * c; im = im.clip(0, 255).astype(np.uint8)
    if name: cv2.imwrite(O + name + '.jpg', im, [1, 90])
    return im
if __name__ == '__main__': raise SystemExit('the bare body is not drawn: dress her first, then call draw() with her clothes')
