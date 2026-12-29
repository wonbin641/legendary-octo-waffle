"""The pictures' own poses and lenses for the studio scene: each bone's turn from its parent, the hips' place, the lens -> w/poses.json"""
import json, numpy as np, pose as PO, base as B
from scipy.spatial.transform import Rotation as Ro
from place import *
K = 25.5; GR = .8712
Q = PO.joints(np.load(W + 'head2_c.npz')['V']); HP = np.load(W + 'head_pose.npz'); Qg = PO.joints(np.load(W + 'head4.npz')['V'].astype(float)); o = {}
import locks as LK
from scipy.optimize import least_squares as LS
HD = {'h': LK.CAM['h'][:2]}
def nodded(v, dg, c=np.array([0, .598, .043])): G, S = HD[v]; g = G @ Ro.from_rotvec([np.radians(-dg), 0, 0]).as_matrix(); HD[v] = (g, G @ c + S - g @ c)
nodded('h', 9.)   # (the band lies lower in that picture than her side's has it: her chin a little up)
def refit(v, pts):
    """the head's own turn and place in a picture, from a few places seen in it"""
    G, S, f = LK.CAM[v]; A = np.array([p for p, _ in pts]); Bp = np.array([q for _, q in pts], float); r0 = Ro.from_matrix(G).as_rotvec(); c = A.mean(0)
    def e(x): g = Ro.from_rotvec(x[:3]).as_matrix(); q = (A - c) @ g.T + G @ c + S + x[3:] * .1; return (np.stack([750 + f * q[:, 0] / -q[:, 2], 1000 - f * q[:, 1] / -q[:, 2]], 1) - Bp).ravel()
    x = LS(e, np.r_[r0, 0, 0, 0]).x; g = Ro.from_rotvec(x[:3]).as_matrix(); print(v, 'refitted, off by px', np.round(np.abs(e(x)), 1).tolist()); return g, G @ c + S + x[3:] * .1 - g @ c
FIX = {'f': [('ua.L', (0, 0, 1), 9.), ('fa.L', (0, 0, 1), 23.)]}   # (what a picture cannot tell: from her side, how far her arm hangs off her hip)
EL = np.array([.03336, .59991, .11921]); HD['c'] = refit('c', [(EL, (810, 611)), (EL * [-1, 1, 1], (685, 605)), (np.array([0, .5637, .1558]), (748, 647)), (np.array([0, .5338, .134]), (746.5, 668)), (LK.PART[-1], (768, 449)), (LK.PART[0], (769.6, 551)), (LK.BAND + LK.UPB * .019, (757, 256))])
for v in 'gahfdecb':
    try: G, S, f = PO.bones(v, Q, HP if v in 'gafde' else None)
    except Exception as e: print(v, 'no pose:', repr(e)[:90]); continue
    L = []
    for b in range(54): p = B.PAR[b]; M = G[b] if p < 0 else G[p].T @ G[b]; L.append([round(float(x), 6) for x in Ro.from_matrix(M).as_quat()])
    h = B.JI['head']; pos = {0: G[0] @ Q[0] + S[0]}
    for b in range(1, 54): a = B.PAR[b]; pos[b] = pos[a] + G[a] @ (Q[b] - Q[a])
    Hh, Sh = (G[h], S[h]) if v not in HD else HD[v]; L[h] = [round(float(x), 6) for x in Ro.from_matrix(G[B.PAR[h]].T @ Hh).as_quat()]; off = (Hh @ Q[h] + Sh - pos[h]) * K   # (the pictures do not agree with one body everywhere: how far the head they show is from where the neck puts it)
    for b, ax, dg in FIX.get(v, ()): i = B.JI[b]; L[i] = [round(float(x), 6) for x in (Ro.from_rotvec(np.radians(dg) * np.array(ax, float)) * Ro.from_quat(L[i])).as_quat()]
    root = (G[0] @ Q[0] + S[0]) * K; o[v] = dict(f=float(f), root=root.round(4).tolist(), L=L, head=off.round(4).tolist()); print(v, round(float(f), 1), root.round(2), 'det', round(float(np.linalg.det(G[0])), 4))
json.dump(o, open(W + 'poses.json', 'w'))
