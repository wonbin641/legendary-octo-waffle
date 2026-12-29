"""What the network read of the lean, what the model has, and how far apart they are (in degrees: black 0, white 40)"""
import sys, numpy as np, cv2, base as B, ras as R, bigger as G
from scipy.spatial.transform import Rotation as Ro
from place import *
def draw(V, views='gade', name='lean', H=560, rn=None, names=None):
    P = np.load(W + 'head_pose.npz'); who = list(P['who']); f4 = B.read()[2][B.read()[4]['body']]; f4 = f4[(V[f4].mean(1)[:, 1] > V[:B.NV, 1].max() - .30)]; S, _, f, _ = B.fine(f4, np.zeros(f4.shape + (2,)), len(V), 2); X = S @ V; T = B.tri(f); N = B.normals(X, T); o = []
    for v in views:
        k = who.index(v); q, fo = P['q'][k], P['f'][k]; x0, y0, x1, y1 = G.BOX[v]; s = H / (y1 - y0); w = int((x1 - x0) * s); Rm = Ro.from_rotvec(q[:3]).as_matrix(); Y_ = X @ Rm.T + q[3:6]; z = -Y_[:, 2]; Q = np.c_[(750 + fo * Y_[:, 0] / z - x0) * s, (1000 - fo * Y_[:, 1] / z - y0) * s, z]; tid, zb, bc = R.raster(Q, T, w, H); mk = tid >= 0; fa = T[tid[mk]]; b_ = np.c_[bc[mk], 1 - bc[mk].sum(1)]; n = np.zeros((H, w, 3)); n[mk] = B.unit((N[fa] * b_[..., None]).sum(1) @ Rm.T)
        m = np.load(W + 'nrm/face_%s.npz' % v)['n'].astype(np.float32) * [-1, 1, 1]; m = cv2.resize(m.astype(np.float32), (w, H), interpolation=cv2.INTER_AREA); m /= np.maximum(np.linalg.norm(m, axis=2, keepdims=True), 1e-6)
        if rn is not None: m = m @ Ro.from_rotvec(rn[list(names).index('face_' + v)]).as_matrix().T
        d = np.degrees(np.arccos(np.clip((m * n).sum(2), -1, 1))) * mk; c = lambda a: ((a[..., ::-1] * .5 + .5) * 255).clip(0, 255).astype(np.uint8); e = (np.dstack([d] * 3) / 40 * 255).clip(0, 255).astype(np.uint8); o.append(np.vstack([c(m), np.where(mk[..., None], c(n), 200), e]))
    cv2.imwrite(O + name + '.jpg', np.hstack(o).astype(np.uint8), [1, 90])
if __name__ == '__main__': z = np.load(W + 'head2.npz'); draw(z['V'], rn=z['rn'], names=z['names'], views='gadf')
