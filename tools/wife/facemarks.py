"""Which point of the mesh each of the finder's 478 is: from the plain views of her head (faceview.py) and what it found in them (facefind.py). -> w/facemarks.npz (three of the body's points and their shares each)"""
import numpy as np
import base as B, ras as R, faceview as FV
from place import *
from scipy.spatial import cKDTree
def main():
    V = np.load(W + 'fv_V.npy'); M = np.load(W + 'fv_marks.npy'); P, T, _ = FV.scene(V); nb = len(B.tri(B.read()[2][B.read()[4]['body']][V[B.read()[2][B.read()[4]['body']]].mean(1)[:, 1] > V[:B.NV, 1].max() - .34])); N = B.normals(V, B.read()[2][B.read()[4]['body']]); L = []
    for c, q in zip(FV.cams(V), M):
        tid, zb, bc = R.raster(c(P), T, 900, 900); o = np.full((478, 4), np.nan)
        for i, (x, y, _) in enumerate(q):
            if not np.isfinite(x): continue
            X, Y_ = int(round(x)), int(round(y)); best = None
            for r in range(0, 5):
                w = [(a, b) for a in range(-r, r + 1) for b in range(-r, r + 1) if max(abs(a), abs(b)) == r]
                for a, b in w:
                    if 0 <= Y_ + b < 900 and 0 <= X + a < 900 and tid[Y_ + b, X + a] >= 0: best = (X + a, Y_ + b); break
                if best: break
            if not best: continue
            t = tid[best[1], best[0]]; f = T[t]; s = bc[best[1], best[0]]; s = np.r_[s, 1 - s.sum()]; p = (P[f] * s[:, None]).sum(0)
            fn = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]]); fn /= np.linalg.norm(fn) + 1e-12; o[i] = [*p, max((c.eye - p) @ fn / np.linalg.norm(c.eye - p), .02)]
        L.append(o)
    L = np.array(L); w = np.where(np.isfinite(L[..., 3]), L[..., 3] ** 2, 0); X = np.nan_to_num(L[..., :3]); m = (X * w[..., None]).sum(0) / np.maximum(w.sum(0), 1e-9)[:, None]
    for _ in range(5): d = np.linalg.norm(X - m, axis=2); u = w / (1 + (d / .002) ** 2); m = (X * u[..., None]).sum(0) / np.maximum(u.sum(0), 1e-9)[:, None]
    sd = np.sqrt((np.linalg.norm(X - m, axis=2) ** 2 * u).sum(0) / np.maximum(u.sum(0), 1e-9))
    # on to the skin
    F = B.tri(B.read()[2][B.read()[4]['body']]); import trimesh; me = trimesh.Trimesh(V, F, process=False); q, dist, ti = trimesh.proximity.closest_point(me, m); bc = trimesh.triangles.points_to_barycentric(V[F[ti]], q)
    ok = (w.sum(0) > .3) & (dist < .006); np.savez(W + 'facemarks.npz', I=F[ti], S=np.clip(bc, 0, 1), sd=sd, ok=ok, X=q); print('of 478:', ok[:468].sum(), 'on the skin; spread (mm) median %.2f worst %.2f' % (np.median(sd[:468]) * 1e3, sd[:468].max() * 1e3))
if __name__ == '__main__': main()
