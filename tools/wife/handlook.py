import sys, numpy as np, cv2, base as B, ras as R, pose as PO
from place import *
def frame(J, s='.L'):
    """the back of her hand: origin, along the fingers, across (toward the thumb), out of the back"""
    j = lambda n: J[B.JI[n + s]]; o = j('hand'); a = B.unit((j('f31') - o)[None])[0]; c = j('f21') - j('f51'); n = np.cross(a, c); n /= np.linalg.norm(n); c = np.cross(n, a); return o, a, c, n * (1 if s == '.L' else -1)
def draw(X, Fq, J, name, back=1, H=1100, W_=900, span=.2, wire=True, s='.L', col=None, off=(.095, 0)):
    o, a, c, n = frame(J, s); n = n * back; P = X - (o + a * off[0] + c * off[1]); q = np.c_[P @ c * (1 if back > 0 else -1), P @ a, -P @ n]; k = H / span; p = np.c_[W_ / 2 + q[:, 0] * k, H / 2 + q[:, 1] * k, q[:, 2] + 1]; T3 = B.tri(Fq); tid, zb, bc = R.raster(p, T3, W_, H); m = tid >= 0; N = B.normals(X, T3); b = np.c_[bc[m], 1 - bc[m].sum(1)][..., None]; nn = B.unit((N[T3[tid[m]]] * b).sum(1)); l = np.clip(nn @ B.unit((n * .8 + c * .5 - a * .4)[None])[0], 0, 1) * .75 + .2; im = np.full((H, W_, 3), 40, np.float32); im[m] = (l[:, None] * [200, 210, 225]) if col is None else l[:, None] * (col[T3[tid[m]]] * b).sum(1); im = im.clip(0, 255).astype(np.uint8)
    if wire:
        fz = p[Fq].mean(1); fn = (N[Fq].mean(1) @ n) > .1; zz = R.samp(np.where(zb < 1e8, zb, 9).astype(np.float32), np.clip(fz[:, :2], 0, [W_ - 2, H - 2]))[:, 0]
        for i in np.flatnonzero(fn & (fz[:, 2] < zz + .003) & (fz[:, 0] > 0) & (fz[:, 0] < W_) & (fz[:, 1] > 0) & (fz[:, 1] < H)): cv2.polylines(im, [np.round(p[Fq[i]][:, :2] * 8).astype(np.int32)], True, (60, 60, 160), 1, cv2.LINE_AA, 3)
    cv2.imwrite(O + name + '.jpg', im, [1, 90]); return im
if __name__ == '__main__':
    b = B.read(); Fq = b[2][b[4]['body']]; z = np.load(W + 'head4.npz'); X = z['V'][:B.NV] + np.load(W + 'clean_D.npy'); J = PO.rests(z['V']); a = draw(X, Fq, J, 'h1'); c = draw(X, Fq, J, 'h2', back=-1); cv2.imwrite(O + 'handwire.jpg', np.hstack([a, c]), [1, 90])
