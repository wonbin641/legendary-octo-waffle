"""Her face near by, beside the picture: clay under one soft light from the front and above"""
import sys, numpy as np, cv2, base as B, ras as R, bigger as G, faceview as FV
from scipy.spatial.transform import Rotation as Ro
from place import *
def draw(V, v='g', box=(655, 235, 840, 415), H=900, lv=3, name='close', eye=None, rb=None, F=None, extra=None):
    P = np.load(W + 'head_pose.npz'); k = list(P['who']).index(v); q, fo = P['q'][k], P['f'][k]; Rm = Ro.from_rotvec(q[:3]).as_matrix()
    if F is None: f4 = B.read()[2][B.read()[4]['body']]; f4 = f4[(V[f4].mean(1)[:, 1] > V[:B.NV, 1].max() - .30)]; S, _, f, _ = B.fine(f4, np.zeros(f4.shape + (2,)), len(V), lv); X, T = S @ V, B.tri(f)
    else: X, T = V, F
    N = B.normals(X, T); C = np.tile([176., 196, 226], (len(X), 1))
    if eye is not None:
        for sd in (1, -1):
            c = eye * [sd, 1, 1]; u, w = np.meshgrid(np.linspace(0, np.pi, 61), np.linspace(0, 2 * np.pi, 121), indexing='ij'); s = np.stack([np.sin(u) * np.cos(w), np.sin(u) * np.sin(w), np.cos(u)], 2).reshape(-1, 3); i = np.arange(60 * 121).reshape(60, 121)[:, :120]; tr = np.concatenate([np.stack([i, i + 1, i + 122], 2).reshape(-1, 3), np.stack([i, i + 122, i + 121], 2).reshape(-1, 3)]); eyec = -(Rm.T @ q[3:6]); d = B.unit((eyec - c)[None])[0]; a = np.degrees(np.arccos(np.clip(s @ d, -1, 1))); T = np.vstack([T, tr[:, [0, 2, 1]] + len(X)]); C = np.vstack([C, np.where(a[:, None] < 12, [15., 15, 15], np.where(a[:, None] < 32.5, [45., 70, 95], [235., 235, 240]))]); X = np.vstack([X, c + s * rb]); N = np.vstack([N, s])
    x0, y0, x1, y1 = box; s = H / (y1 - y0); w = int((x1 - x0) * s); Y_ = X @ Rm.T + q[3:6]; z = -Y_[:, 2]; Q = np.c_[(750 + fo * Y_[:, 0] / z - x0) * s, (1000 - fo * Y_[:, 1] / z - y0) * s, z]; tid, zb, bc = R.raster(Q, T, w, H); mk = tid >= 0; fa = T[tid[mk]]; b_ = np.c_[bc[mk], 1 - bc[mk].sum(1)]; n = B.unit((N[fa] * b_[..., None]).sum(1) @ Rm.T); c = (C[fa] * b_[..., None]).sum(1); l = .22 + .62 * np.clip(n @ B.unit(np.array([[-.25, .55, .8]]))[0], 0, 1) + .22 * np.clip(n @ B.unit(np.array([[.9, .2, .5]]))[0], 0, 1) + .10 * np.clip(n[:, 1] * -1, 0, 1); im = np.full((H, w, 3), 205, np.uint8); im[mk] = np.clip(c * l[:, None], 0, 255); a = cv2.imread(W + 'big_%s.png' % v); bx, by = G.BOX[v][:2]; a = a[int((y0 - by) * 4):int((y1 - by) * 4), int((x0 - bx) * 4):int((x1 - bx) * 4)]; a = cv2.resize(a, (w, H), interpolation=cv2.INTER_AREA if s < 4 else cv2.INTER_CUBIC); r = np.hstack([a, im]); cv2.imwrite(O + name + '.jpg', r, [1, 90]); return r
if __name__ == '__main__': z = np.load(W + (sys.argv[1] if len(sys.argv) > 1 else 'head2.npz')); draw(z['V'], eye=z['eye'], rb=float(z['rb']))
