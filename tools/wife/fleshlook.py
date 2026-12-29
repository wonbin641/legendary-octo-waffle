"""The solved poses of her flesh themselves (after flexed.py's softening), dressed, before they are packed: fleshlook.py OUT pose@yaw,pitch,cx,cy,h ... [ARM pose numbers; seen from her chest]
   (the arms of pose k: FX.ARM[k]; skin and suit are carried along by the points of the fine body they lie on)"""
import os, sys, pickle, numpy as np, cv2, posed, clay as CL, skinny as S
from place import *
from posedlook import C; unit = lambda a: a / np.maximum(np.linalg.norm(a, axis=1, keepdims=True), 1e-12)
from scipy.spatial import cKDTree
A = [a.split('@') for a in sys.argv[2:]]; M = posed.Model(int(os.environ.get('LV', 1)), (0, 1, 4)); fw = Y + '/w/flex/w/' if 'Y' in globals() else W + 'flex/w/'; Yf = np.load(fw + 'soft_full.npy', mmap_mode='r'); Ms = np.load(fw + 'soft_M.npy'); X0 = np.load(fw + 'in.npz')['X'].astype(float); y0 = X0[:, 1].min(); X0 = X0 - [0, y0, 0]; V = M.V / 25.5 - [0, .8712 + y0, 0]
F = np.load(fw + 'in.npz')['F']; import base as B; F3 = B.tri(F); N0 = B.normals(X0, F3); d, i = cKDTree(X0).query(V, k=6); w = np.exp(-(d / np.maximum(d[:, :1] * 1.2, .0035)) ** 2) * (.02 + np.clip((N0[i] * M.N[:, None]).sum(2), 0, 1)) ** 2; one = (M.surf != 4) & (d[:, 0] < .0004); w[one] = [1, 0, 0, 0, 0, 0]; w /= w.sum(1, keepdims=True) + 1e-12; base_ = (X0[i] * w[..., None]).sum(1); off = ((V - base_) * M.N).sum(1)
o = []; col = np.array([C.get(int(q), (150, 172, 214.)) for q in M.kind])
for a in A:
    p = int(a[0]); v = [float(x) for x in a[1].split(',')]; Yp = Yf[p].astype(float); Np = B.normals(Yp, F3); X = (Yp[i] * w[..., None]).sum(1); N = unit((Np[i] * w[..., None]).sum(1)); X = X + N * off[:, None]; m = np.isin(M.surf, (0, 1, 4)); im = CL.draw(X + [0, .8712 + y0, 0], None, v[0], (v[2], v[3], v[4]), int(os.environ.get('HH', 420)), 1., v[1], col=col, tri=M.F, N=N, lamp=(.45, .55, .7)); cv2.putText(im, a[0], (8, 26), 0, .8, (255, 255, 255), 2); o.append(im)
k = int(os.environ.get('ROW', 6)); r = [np.hstack(o[j:j + k]) for j in range(0, len(o), k)]; wd = max(x.shape[1] for x in r); im = np.vstack([cv2.copyMakeBorder(x, 0, 0, 0, wd - x.shape[1], cv2.BORDER_CONSTANT) for x in r]); cv2.imwrite(O + sys.argv[1] + '.jpg', im, [1, 90]); print(im.shape)
