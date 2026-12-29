"""How her head stands in each frame of a film: the face finder's 478 places put on the same places of her head as the pictures have it (facefit.py),
   those that no look moves, and turned as the pictures show the finder errs (see: off). -> w/hp_<film>.npz: R (frames, 3, 3), t (metres before the lens), err (dots), ok"""
import warnings; warnings.filterwarnings('ignore')
import sys, pickle, numpy as np, pose as PO
from scipy.optimize import least_squares as LS
from scipy.spatial.transform import Rotation as Ro
from place import *
z = np.load(W + 'facemarks.npz'); V = np.load(W + 'head2_c.npz')['V']; Q = PO.joints(V); HJ = Q[5]; X = np.einsum('mk,mkc->mc', z['S'], V[z['I']]) - HJ
LIPS = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 185, 40, 39, 37, 0, 267, 269, 270, 409, 78, 95, 88, 178, 87, 14, 317, 402, 318, 324, 308, 191, 80, 81, 82, 13, 312, 311, 310, 415, 76, 77, 90, 180, 85, 16, 315, 404, 320, 307, 306, 184, 74, 73, 72, 11, 302, 303, 304, 408, 62, 96, 89, 179, 86, 15, 316, 403, 319, 325, 292, 183, 42, 41, 38, 12, 268, 271, 272, 407]
JAW = [152, 148, 176, 149, 150, 136, 172, 58, 132, 93, 234, 377, 400, 378, 379, 365, 397, 288, 361, 323, 454, 199, 200, 201, 208, 171, 175, 396, 369, 428, 421, 18, 313, 406, 335, 273, 422, 424, 418, 194, 204, 211, 32, 262, 431, 430, 434, 416, 83, 182, 106, 43, 202, 210, 214, 192, 57, 212, 216, 207, 187, 147, 213, 138, 135, 169, 170, 140, 287, 432, 436, 427, 411, 376, 433, 367, 364, 394, 395]
LIDS = [246, 161, 160, 159, 158, 157, 173, 7, 163, 144, 145, 153, 154, 155, 466, 388, 387, 386, 385, 384, 398, 249, 390, 373, 374, 380, 381, 382, 470, 469, 471, 472, 475, 474, 476, 477, 468, 473] + list(range(222, 226)) + list(range(27, 31)) + list(range(442, 446)) + list(range(257, 261)) + [56, 190, 243, 112, 26, 22, 23, 24, 110, 25, 286, 414, 463, 341, 256, 252, 253, 254, 339, 255, 247, 467, 113, 342]
BROW = [70, 63, 105, 66, 107, 55, 65, 52, 53, 46, 300, 293, 334, 296, 336, 285, 295, 282, 283, 276]
w = np.where(z['ok'], 1., .25); w[JAW] *= .25; w[LIPS] = 0; w[LIDS] = 0; w[BROW] *= .15; w[[61, 291]] = 0
def solve(p2, f, c, x0, wt=w):
    k = wt > 0; A = X[k]; b = p2[k]; s = wt[k]
    def e(x): q = A @ Ro.from_rotvec(x[:3]).as_matrix().T + x[3:]; return (((np.stack([c[0] + f * q[:, 0] / -q[:, 2], c[1] - f * q[:, 1] / -q[:, 2]], 1) - b) * s[:, None]).ravel())
    r = LS(e, x0, loss='soft_l1', f_scale=1.5, max_nfev=60); return r.x, float(np.sqrt((e(r.x) ** 2).sum() / (2 * s ** 2).sum()))
def off():
    """the finder's places never lie quite as a head does (two or three degrees, otherwise from every side): where the pictures looked, how they turned it there (in the head's own space)"""
    mp = pickle.load(open(W + 'mp.pkl', 'rb')); hp = np.load(W + 'head_pose.npz'); o = []
    for v in 'gade':
        G, S, f = PO.bones(v, Q, hp); i = list(hp['who']).index(v); f = float(hp['f'][i]); x, e = solve(mp[v]['face'][:, :2], f, (750., 1000.), np.r_[Ro.from_matrix(G[5]).as_rotvec(), G[5] @ HJ + S[5]]); R = Ro.from_rotvec(x[:3]).as_matrix(); o.append((Ro.from_matrix(R).as_euler('YXZ', degrees=True)[:2], Ro.from_matrix(G[5].T @ R).as_rotvec(), v, e))
    return o
def right(R, t, p, f, c, seen, near=6.):
    """a head turned back by so much where it looks as one of the pictures does, and put on its places again"""
    e = Ro.from_matrix(R).as_euler('YXZ', degrees=True)[:2]; w_ = np.array([np.exp(-((e - a[0]) ** 2).sum() / (2 * near ** 2)) for a in seen]); C = (w_[:, None] * np.array([a[1] for a in seen])).sum(0) / (w_.sum() + .05); R = R @ Ro.from_rotvec(-C).as_matrix(); k = w > 0; A = X[k] @ R.T
    def q(x): y = A + x; return (np.stack([c[0] + f * y[:, 0] / -y[:, 2], c[1] - f * y[:, 1] / -y[:, 2]], 1) - p[k]).ravel() * np.repeat(w[k], 2)
    return R, LS(q, t, loss='soft_l1', f_scale=1.5, max_nfev=40).x
def film(n, f=None):
    d = pickle.load(open(W + n + '.pkl', 'rb')); fr = d['f']; w_, h_ = d['size']; f = f or {'v1': 2076., 'v3': 2044.}[n]; F = len(fr); seen = off(); R_, t, er, ok = np.tile(np.eye(3), (F, 1, 1)), np.zeros((F, 3)), np.full(F, np.nan), np.zeros(F, bool); x = None
    for i, q in enumerate(fr):
        if 'face' not in q: continue
        p = q['face'][:, :2]; m0 = q['faceM'][:3, :3]; c0 = p.mean(0); z0 = f * .115 / np.ptp(p[:, 1]) if x is None else -x[5]; st = np.r_[Ro.from_matrix(m0).as_rotvec(), (c0[0] - w_ / 2) / f * z0, -(c0[1] - h_ / 2) / f * z0 - .01, -z0] if x is None or er[i - 1] != er[i - 1] else x; a = [solve(p, f, (w_ / 2, h_ / 2), s0) for s0 in ((st,) if x is not None and np.isfinite(er[i - 1]) else (st, np.r_[Ro.from_matrix(m0 @ Ro.from_euler('y', 12, degrees=True).as_matrix()).as_rotvec(), st[3:]]))]; x, er[i] = min(a, key=lambda k: k[1]); R_[i] = Ro.from_rotvec(x[:3]).as_matrix(); t[i] = x[3:]; ok[i] = True
    for i in np.flatnonzero(ok): R_[i], t[i] = right(R_[i], t[i], fr[i]['face'][:, :2], f, (w_ / 2, h_ / 2), seen)
    np.savez(W + 'hp_%s.npz' % n, R=R_, t=t, err=er, ok=ok); e = Ro.from_matrix(R_).as_euler('YXZ', degrees=True); m = np.array([Ro.from_matrix(q['faceM'][:3, :3]).as_euler('YXZ', degrees=True) if 'faceM' in q else [np.nan] * 3 for q in fr])
    print(n, 'found', ok.sum(), 'off by dots (median, 95 %%) %.2f %.2f' % tuple(np.nanpercentile(er, [50, 95])), 'face height dots %.0f' % np.median([np.ptp(q['face'][:, 1]) for q in fr if 'face' in q])); k = [i for i in range(0, F, 16)]; print('  yaw ours ', np.where(ok, e[:, 0], np.nan)[k].round(0).tolist(), '\n  the finder', m[k, 0].round(0).tolist(), '\n  pitch ours', np.where(ok, e[:, 1], np.nan)[k].round(0).tolist(), '\n  the finder', m[k, 1].round(0).tolist(), '\n  jumps deg a frame (95 %, most)', np.round(np.nanpercentile([np.degrees(np.linalg.norm(Ro.from_matrix(R_[i].T @ R_[i + 1]).as_rotvec())) if ok[i] and ok[i + 1] else np.nan for i in range(F - 1)], [50, 95, 100]), 1).tolist(), 'depth', t[k, 2].round(2).tolist())
if __name__ == '__main__':
    for a, r, v, e in off(): print('picture', v, 'off by %.1f dots; turned from the fit by deg' % e, np.round(np.degrees(r), 1).tolist())
    for n in sys.argv[1:] or ('v1', 'v3'): film(n)
