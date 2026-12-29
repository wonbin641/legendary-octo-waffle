import sys, numpy as np, cv2, base as B, ras as R, bigger as G, fit as T
from scipy.spatial.transform import Rotation as Ro
from place import *
def draw(X, F, v='f', box=(728, 246, 806, 346), s=11, name='ear', pts=None):
    P = np.load(W + 'head_pose.npz'); k = list(P['who']).index(v); q, fo = P['q'][k], P['f'][k]; Rm = Ro.from_rotvec(q[:3]).as_matrix(); x0, y0, x1, y1 = box; w, h = int((x1 - x0) * s), int((y1 - y0) * s); Y_ = X @ Rm.T + q[3:6]; z = -Y_[:, 2]; uv = np.c_[750 + fo * Y_[:, 0] / z, 1000 - fo * Y_[:, 1] / z]; Q = np.c_[(uv - [x0, y0]) * s, z]; T3 = B.tri(F); tid, zb, bc = R.raster(Q, T3, w, h); N = B.normals(X, T3); mk = tid >= 0; fa = T3[tid[mk]]; b_ = np.c_[bc[mk], 1 - bc[mk].sum(1)]; n = B.unit((N[fa] * b_[..., None]).sum(1) @ Rm.T); l = .2 + .65 * np.clip(n @ B.unit(np.array([[-.5, .6, .65]]))[0], 0, 1) + .2 * np.clip(n @ B.unit(np.array([[.9, .1, .4]]))[0], 0, 1); im = np.full((h, w, 3), 205, np.uint8); im[mk] = np.clip(np.array([176., 196, 226]) * l[:, None], 0, 255)
    a = cv2.imread(W + 'big_%s.png' % v); bx, by = G.BOX[v][:2]; a = cv2.resize(a[int((y0 - by) * 4):int((y1 - by) * 4), int((x0 - bx) * 4):int((x1 - bx) * 4)], (w, h), interpolation=cv2.INTER_CUBIC)
    for m in (a, im):
        for g in range(int(x0) // 10 * 10, int(x1) + 1, 10): cv2.line(m, (int((g - x0) * s), 0), (int((g - x0) * s), h), (255, 255, 0) if g % 50 else (0, 0, 255), 1); cv2.putText(m, str(g), (int((g - x0) * s) + 2, 12), 0, .42, (0, 0, 255), 1)
        for g in range(int(y0) // 10 * 10, int(y1) + 1, 10): cv2.line(m, (0, int((g - y0) * s)), (w, int((g - y0) * s)), (255, 255, 0) if g % 50 else (0, 0, 255), 1); cv2.putText(m, str(g), (2, int((g - y0) * s) - 2), 0, .42, (0, 0, 255), 1)
    if pts is not None:
        for i in pts:
            c = (int(Q[i, 0]), int(Q[i, 1])); cv2.circle(im, c, 2, (0, 200, 0), -1); cv2.putText(im, str(i), (c[0] + 2, c[1] + 3), 0, .36, (120, 0, 0), 1)
    cv2.imwrite(O + name + '.jpg', np.hstack([a, im]), [1, 90])
if __name__ == '__main__':
    import face as FC; V = np.load(W + 'head2_b.npz')['V'][:B.NV]; hw = T.WJ[:B.NV][:, T.JI['head']]; f = T.F4[(hw[T.F4] > .5).all(1)]; c = (V[FC.EART].mean(0) + V[FC.EARB].mean(0)) / 2; i = np.flatnonzero((np.linalg.norm(V - c, axis=1) < .045) & (V[:, 0] > 0)); draw(V, f, pts=i)
