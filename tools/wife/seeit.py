"""The head with its colours, in the light and by the camera of one of the pictures, beside it"""
import sys, numpy as np, cv2, base as B, ras as R, colour as C, eye as E, bigger as G, scipy.sparse as sp
from scipy.spatial.transform import Rotation as Ro
from place import *
def scene(which='P', lv=3):
    z = np.load(W + 'whole%d.npz' % lv); X = z[which].astype(float); F = z['F']; hd = C.isle(z['U'].astype(float), z['Q']); h4 = np.load(W + 'head4.npz'); eye, rb = (h4['eye0'], float(h4['rb0'])) if which == 'P' else (h4['eye'], float(h4['rb'])); uv = C.headuv(z['U'][hd].astype(float)); return X, F, F[hd], uv, eye, rb
def draw(v='g', box=(655, 235, 840, 415), H=900, which='P', name='seeit', q=None, f=None, light=None, ssaa=2, gaze=None, sc=None, picture=True, col='head_col.png'):
    X, F, Fh, uv, eye, rb = sc or scene(which); P = np.load(W + 'head_pose.npz'); k = list(P['who']).index(v); q = P['q'][k] if q is None else q; fo = P['f'][k] if f is None else f; Rm = Ro.from_rotvec(q[:3]).as_matrix(); x0, y0, x1, y1 = box; s = H * ssaa / (y1 - y0); w, h = int((x1 - x0) * s), H * ssaa
    def cam(A): Y_ = A @ Rm.T + q[3:6]; z = -Y_[:, 2]; return np.c_[(750 + fo * Y_[:, 0] / z - x0) * s, (1000 - fo * Y_[:, 1] / z - y0) * s, z]
    N = B.normals(X, B.tri(F)); n4 = Fh.reshape(-1); i = np.arange(len(n4)).reshape(-1, 4); T1 = np.r_[i[:, :3], i[:, [0, 2, 3]]]; PX, PN, PU = [X[n4]], [N[n4]], [uv.reshape(-1, 2)]; TT, MT = [T1], [np.zeros(len(T1), int)]; base = len(n4); eyec = -(Rm.T @ q[3:6])
    for sd in (1, -1): c = eye * [sd, 1, 1]; g = (eyec - c if gaze is None else np.array(gaze, float) - c); Xe, Ne, ue, Te = E.ball(c, rb, g); PX.append(Xe); PN.append(Ne); PU.append(ue); TT.append(Te + base); MT.append(np.ones(len(Te), int)); base += len(Xe)
    PX, PN, PU, TT, MT = np.vstack(PX), np.vstack(PN), np.vstack(PU), np.vstack(TT), np.concatenate(MT); tid, zb, bc = R.raster(cam(PX), TT, w, h); m = tid >= 0; t = tid[m]; b = np.c_[bc[m], 1 - bc[m].sum(1)][..., None]; f3 = TT[t]; n = B.unit((PN[f3] * b).sum(1)); u = (PU[f3] * b).sum(1); mt = MT[t]; A = np.zeros((m.sum(), 3)); 
    for mi, fn in ((0, col), (1, 'eye_col.png')): a = cv2.imread(W + fn)[..., ::-1].astype(np.float32) / 255; j = mt == mi; A[j] = C.lin(R.samp(a, u[j] * [a.shape[1], a.shape[0]] - .5))
    vd = B.unit(eyec - (PX[f3] * b).sum(1)); L = light if light is not None else np.array([[1., 1, 1], [.22, .25, .25], [.32, .46, .5], [.05, .05, .05], [0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0]]); Lk = B.unit(np.array([[.45, .55, .75]]))[0]; hv = B.unit(vd + Lk); sp_ = np.where(mt == 0, .035 * np.clip((n * hv).sum(1), 0, 1) ** 24, .9 * np.clip((n * hv).sum(1), 0, 1) ** 900); I = A * np.maximum(C.sh(n) @ L, .15) + sp_[:, None]; im = np.full((h, w, 3), .60, np.float32); im[m] = I; im = cv2.resize(im, (w // ssaa, H), interpolation=cv2.INTER_AREA); o = (C.srgb(np.clip(im, 0, 1)) * 255).astype(np.uint8)[..., ::-1]
    if picture: a = cv2.imread(W + 'big_%s.png' % v); bx, by = G.BOX[v][:2]; a = a[int((y0 - by) * 4):int((y1 - by) * 4), int((x0 - bx) * 4):int((x1 - bx) * 4)]; o = np.hstack([cv2.resize(a, (o.shape[1], H), interpolation=cv2.INTER_AREA if a.shape[0] > H else cv2.INTER_CUBIC), o])
    cv2.imwrite(O + name + '.jpg', o, [1, 92]); return o
if __name__ == '__main__': draw()
