"""Where on her bones the finders' 33 places truly lie, and how their face's turn lies to her head's: told by the eight pictures, whose poses are known
   (pose.py). -> w/calib.npz: place (33, 3) in metres in the resting body's space (ground at 0), of which bone, how well they agree; ho: the head's turn"""
import warnings; warnings.filterwarnings('ignore')
import pickle, numpy as np, pose as PO, base as B, mocap as M
from scipy.optimize import least_squares as LS
from scipy.spatial.transform import Rotation as Ro
from place import *
mp = pickle.load(open(W + 'mp.pkl', 'rb')); Q = PO.joints(np.load(W + 'head2_c.npz')['V']); HP = np.load(W + 'head_pose.npz'); po = {}
for v in 'gadefh':
    if 'pose' in mp[v]: po[v] = PO.bones(v, Q, HP if v in 'gafde' else None)
NM = {5: 'head', 0: 'hips'}; print('joints here', [B.JN[i] for i in range(12)] if hasattr(B, 'JN') else '', 'pictures', list(po)); G0 = .8712; place, spread, used = np.zeros((33, 3)), np.zeros(33), np.zeros(33, int)
jb = lambda b: b if b < 54 else b   # (the same order as the game's)
for i in M.IDS:
    b = M.LM[i][0]; g = M.LM[i][1] - [0, G0, 0]; ob = []
    for v, (G, S, f) in po.items():
        p = mp[v]['pose'][i]; vis = p[3]
        if vis > .6: ob.append((G[b], S[b], f, p[:2], vis, v))
    if not ob: place[i] = g + [0, G0, 0]; spread[i] = np.nan; continue
    def e(x):
        o = [(x - g) / .030 * .35]
        for G, S, f, p, w, _ in ob: q = G @ x + S; o.append((np.array([750 + f * q[0] / -q[2], 1000 - f * q[1] / -q[2]]) - p) * (-q[2] / f) / .008 * w)
        return np.concatenate(o)
    r = LS(e, g, loss='soft_l1'); x = r.x; d = [np.linalg.norm(e(x)[3 + 2 * k:5 + 2 * k]) * 8 / o[4] for k, o in enumerate(ob)]; place[i] = x + [0, G0, 0]; spread[i] = np.median(d); used[i] = len(ob)
    print('%2d bone %2d moved from the guess mm %s; off in the pictures mm %s' % (i, b, np.round((x - g) * 1e3).astype(int).tolist(), {o[5]: int(round(k)) for o, k in zip(ob, d)}))
# both sides alike
for a, b in [(1, 4), (2, 5), (3, 6), (7, 8), (9, 10), (11, 12), (13, 14), (15, 16), (17, 18), (19, 20), (21, 22), (23, 24), (25, 26), (27, 28), (29, 30), (31, 32)]:
    if a in M.LM and b in M.LM: m = (place[a] + place[b] * [-1, 1, 1]) / 2; print(a, b, 'sides differ mm', np.round((place[a] - place[b] * [-1, 1, 1]) * 1e3).astype(int).tolist()); place[a], place[b] = m, m * [-1, 1, 1]
place[0, 0] = 0; R_ = []
for v in 'gade':
    if 'faceM' in mp[v]: R_.append(mp[v]['faceM'][:3, :3].T @ po[v][0][5]); print(v, 'the head by the face finder is turned from hers by deg', np.round(np.degrees(Ro.from_matrix(R_[-1]).as_rotvec()), 1).tolist())
ho = Ro.from_matrix(np.array([R_[k] for k in range(len(R_))])).mean().as_rotvec(); print('taken', np.round(np.degrees(ho), 1)); rel = np.zeros((33, 3))
for i in M.IDS: rel[i] = place[i] - (Q[M.LM[i][0]] + [0, G0, 0])
np.savez(W + 'calib.npz', place=place, rel=rel, spread=spread, used=used, ho=ho)
