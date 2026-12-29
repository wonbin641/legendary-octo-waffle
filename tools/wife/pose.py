"""Her whole body as each picture has it: the bones' turns of the body's fit (fit.py), the head as the face's fit has it (facefit.py),
   everything in that picture's own camera (x right, y up, looking down -z), and where a point falls on the picture."""
import numpy as np, torch
from scipy.spatial.transform import Rotation as Ro
import base as B, fit as T
from place import *
p2 = np.load(W + 'fit_p2.npy'); x2, th2, cs2 = (a.numpy() for a in T.split(torch.tensor(p2))); NV = B.NV; HB, N2, NK = T.JI['head'], T.JI['neck2'], T.JI['neck']
def joints(V):
    """where the bones are, told by the coarse points at rest"""
    return T.JM @ V
def rests(V):
    """the same, the fingers' joints where they lie in her clean hands (hands.py)"""
    return joints(V) + np.load(W + 'clean_J.npy')
def bones(v, Q, head=None):
    """each bone's turn and shift for picture v, in its camera: y = G x + S"""
    k = T.VW.index(v); G, Tr = T.chain(torch.tensor(th2[k:k + 1]), torch.tensor(Q)); G, Tr = G[0].numpy(), Tr[0].numpy(); Rm = Ro.from_rotvec(cs2[k][:3]).as_matrix(); G = np.einsum('ab,jbc->jac', Rm, G); S = (Tr - T.C0) @ Rm.T + cs2[k][3:6]; f = np.exp(cs2[k][6])
    if head is not None and v in list(head['who']):
        q = head['q'][list(head['who']).index(v)]; fh = head['f'][list(head['who']).index(v)]; R1 = Ro.from_rotvec(q[:3]).as_matrix(); a0 = G[HB] @ Q[HB] + S[HB]; a1 = R1 @ Q[HB] + q[3:6]; rel = Ro.from_matrix(R1 @ G[HB].T).as_rotvec(); d = a1 - a0
        # the neck shares the head's extra turn and shift: a third, two thirds, the whole
        for b, s in ((NK, .33), (N2, .66)): r = Ro.from_rotvec(rel * s).as_matrix(); c = G[b] @ Q[b] + S[b]; G[b] = r @ G[b]; S[b] = c + d * (s - .33) / .67 - G[b] @ Q[b]
        G[HB] = R1; S[HB] = q[3:6]; bones.off = (np.degrees(np.linalg.norm(rel)), d * 1e3, fh / f)
    return G, S, f
def put(V, Wt, G, S): return np.einsum('vj,jab,vb->va', Wt, G, V, optimize=True) + Wt @ S
def pix(Y, f): z = -Y[:, 2]; return np.c_[750 + f * Y[:, 0] / z, 1000 - f * Y[:, 1] / z, z]
if __name__ == '__main__':
    import sys, cv2, ras as R
    z = np.load(W + 'head2_b.npz'); V = z['V']; h = np.load(W + 'head_pose_b.npz'); Q = joints(V); o = []
    for v in 'gadefhbc':
        G, S, f = bones(v, Q, h); Y = put(V[:NV], T.WJ[:NV], G, S); P = pix(Y, f)
        if v in 'gadef': print(v, 'head turned %.1f, shifted %s mm, lens x%.3f' % (bones.off[0], np.round(bones.off[1], 1), bones.off[2]))
        s = 1.6; x0, y0 = 520, 60; Qp = np.c_[(P[:, :2] - [x0, y0]) * s, P[:, 2]]; w, hh = 640, 800; tid, zb, bc = R.raster(Qp, T.F, w, hh); mk = tid >= 0; N = B.normals(Y, T.F); fa = T.F[tid[mk]]; b = np.c_[bc[mk], 1 - bc[mk].sum(1)]; n = B.unit((N[fa] * b[..., None]).sum(1)); l = .25 + .75 * np.clip(n @ B.unit(np.array([-.3, .5, .8])), 0, 1); a = cv2.resize(pic(v)[y0:y0 + 500, x0:x0 + 400], (w, hh)); m = a.copy(); sk = T.SKINV[fa].mean(1)[:, None]; m[mk] = (.35 * a[mk] + .65 * (np.array([150, 185, 215.]) * sk + np.array([70, 62, 58.]) * (1 - sk)) * l[:, None]).astype(np.uint8); e = cv2.morphologyEx(mk.astype(np.uint8), cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)) > 0; a[e] = (0, 255, 0); o.append(np.hstack([a, m]))
    cv2.imwrite(O + 'pose.jpg', cv2.resize(np.vstack([np.hstack(o[:4]), np.hstack(o[4:])]), None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA), [1, 88])
