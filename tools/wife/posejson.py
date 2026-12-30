"""The pictures' own poses and lenses for the studio scene: each bone's turn from its parent, the hips' place, the lens -> w/poses.json (her shoes as feet.py found them: run this, feet.py, and this again)"""
import json, os, sys, numpy as np, pose as PO, base as B
from scipy.spatial.transform import Rotation as Ro
from place import *
K = 25.5; GR = .8712
TAIL = dict(g=(.03, .06), a=(.10, -.04), h=(-.12, 0), f=(0, -.065), c=(-.12, -.15))   # (her tail of hair hangs a little elsewhere in every picture: pushed there by so much of its weight, to her left and forward)
RAISED = dict(c=11.)   # (seen from above her neck is bent so many degrees less than her body's fit has it, her head facing as before: only so does her head lie where that picture has it)
LOOK = dict(c=dict(lids=1., blink=.45), d=dict(lids=.5))   # (her eyes are cast down in the two from above)
Q = PO.joints(np.load(W + 'head2_c.npz')['V']); HP = np.load(W + 'head_pose.npz'); Qg = PO.joints(np.load(W + 'head4.npz')['V'].astype(float)); o = {}; raw = {}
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
HF = json.load(open(W + 'poses_hands.json')) if os.path.exists(W + 'poses_hands.json') and '--bare' not in sys.argv else {}   # (her hands, once handfit.py has found them)
FE = json.load(open(W + 'feet.json')) if os.path.exists(W + 'feet.json') else {}   # (how her shoes stand in the pictures: feet.py, which itself reads the poses this writes without it)
def frame(a, n): a = a / np.linalg.norm(a); n = n - a * (n @ a); n = n / np.linalg.norm(n); return np.stack([a, n, np.cross(a, n)], 1)
def stood(v, G, pos):
    """her shoes as they stand in the picture, and her legs bent so far that her ankles come there (or as near as they reach)"""
    say = []
    if v not in FE:   # (seen from low down her soles hide the ground: both level with each other, her toes a little out as in the other pictures)
        up = G[28][:, 1] + G[52][:, 1]; up /= np.linalg.norm(up); fw = G[28][:, 2] + G[52][:, 2]; fw = fw - up * (fw @ up); fw /= np.linalg.norm(fw); lv = np.stack([np.cross(up, fw), up, fw], 1); R = {28: lv @ Ro.from_euler('y', 12.5, degrees=True).as_matrix(), 52: lv @ Ro.from_euler('y', -12.5, degrees=True).as_matrix()}; at = {28: pos[28], 52: pos[52]}
    else: R = {28: np.array(FE[v]['left']['R']), 52: np.array(FE[v]['right']['R'])}; at = {28: np.array(FE[v]['left']['at']), 52: np.array(FE[v]['right']['at'])}
    for t, k, a in ((26, 27, 28), (50, 51, 52)):
        T, K0, A0 = pos[t], pos[k], pos[a]; l1, l2 = np.linalg.norm(Q[k] - Q[t]), np.linalg.norm(Q[a] - Q[k]); r = at[a] / np.linalg.norm(at[a]); b = r @ T; e = np.sqrt(max(b * b - T @ T + ((l1 + l2) * .9985) ** 2, 0)); w = r * np.clip(np.linalg.norm(at[a]), b - e, b + e) - T; d = np.linalg.norm(w); u = w / d; d = min(d, (l1 + l2) * .9985); A1 = T + u * d; u0 = (A0 - T) / np.linalg.norm(A0 - T); n = np.cross(u0, K0 - T); n = Ro.align_vectors([u], [u0])[0].as_matrix() @ (n / np.linalg.norm(n)); side = np.cross(n, u); x = (l1 * l1 + d * d - l2 * l2) / (2 * d); K1 = T + u * x + side * np.sqrt(max(l1 * l1 - x * x, 0)); n0 = np.cross(K0 - T, A0 - K0)
        if n0 @ np.cross(u0, K0 - T) < 0: n0 = -n0
        G[t] = frame(K1 - T, n) @ frame(K0 - T, n0).T @ G[t]; G[k] = frame(A1 - K1, n) @ frame(A0 - K0, n0).T @ G[k]; tw = G[a].T @ G[a + 1]; G[a] = R[a]; G[a + 1] = R[a] @ tw; say.append((round(float(np.linalg.norm(A1 - at[a])) * 1e3), round(float(np.linalg.norm(A1 - A0)) * 1e3)))
    print(v, 'her ankles: mm from where the shoes want them, moved', say)
def leaned(v, G, pos, L, at):
    """her neck leant to the side until her head stands where the picture has it (its turn stays): the shoulders and the head of a picture were found one by one"""
    n3, n4, h = (B.JI[k] for k in ('neck', 'neck2', 'head')); want = at[0] / at[2] * pos[h][2] - pos[h][0]; H = G[n4] @ Ro.from_quat(L[h]).as_matrix(); lo, up = Q[n4] - Q[n3], Q[h] - Q[n4]; u = pos[h] - pos[n3]; ax = np.cross(u, [1., 0, 0]); ax /= np.linalg.norm(ax); put = lambda t: pos[n3] + Ro.from_rotvec(ax * t * .8).as_matrix() @ G[n3] @ lo + Ro.from_rotvec(ax * t).as_matrix() @ G[n4] @ up; t = 0.
    for _ in range(12): e = want - (put(t)[0] - pos[h][0]); t = float(np.clip(t + e / ((put(t + .01)[0] - put(t)[0]) / .01), -.24, .24))
    G3, G4 = Ro.from_rotvec(ax * t * .8).as_matrix() @ G[n3], Ro.from_rotvec(ax * t).as_matrix() @ G[n4]; q = lambda M: [round(float(x), 6) for x in Ro.from_matrix(M).as_quat()]; L[n3], L[n4], L[h] = q(G[B.PAR[n3]].T @ G3), q(G3.T @ G4), q(G4.T @ H); d = put(t) - pos[h]; print(v, 'her neck leant %+.1f degrees: her head comes %+.1f mm to the side (wanted %+.1f), %+.1f up' % (np.degrees(t), d[0] * 1e3, want * 1e3, d[1] * 1e3)); return d
for v in 'gahfdecb':
    try: G, S, f = PO.bones(v, Q, HP if v in 'gafde' else None)
    except Exception as e: print(v, 'no pose:', repr(e)[:90]); continue
    h = B.JI['head']; pos = {0: G[0] @ Q[0] + S[0]}
    for b in range(1, 54): a = B.PAR[b]; pos[b] = pos[a] + G[a] @ (Q[b] - Q[a])
    G = [np.array(g) for g in G]; turns = lambda: [[round(float(x), 6) for x in Ro.from_matrix(G[b] if B.PAR[b] < 0 else G[B.PAR[b]].T @ G[b]).as_quat()] for b in range(54)]; was = turns(); stood(v, G, pos); L = turns()
    Hh, Sh = (G[h], S[h]) if v not in HD else HD[v]; L[h] = [round(float(x), 6) for x in Ro.from_matrix(G[B.PAR[h]].T @ Hh).as_quat()]; off = (Hh @ Q[h] + Sh - pos[h]) * K   # (the pictures do not agree with one body everywhere: how far the head they show is from where the neck puts it)
    off = off - leaned(v, G, pos, L, Hh @ Q[h] + Sh) * K
    for b, ax, dg in FIX.get(v, ()): i = B.JI[b]; L[i] = [round(float(x), 6) for x in (Ro.from_rotvec(np.radians(dg) * np.array(ax, float)) * Ro.from_quat(L[i])).as_quat()]
    for b, q in HF.get(v, {}).items(): L[int(b)] = q
    if v in RAISED: n3, n4, x, p = B.JI['neck'], B.JI['neck2'], Ro.from_rotvec([np.radians(RAISED[v]), 0, 0]), lambda M: [round(float(t), 6) for t in M.as_quat()]; q4 = Ro.from_quat(L[n4]); L[n3], L[h] = p(Ro.from_quat(L[n3]) * x.inv()), p(q4.inv() * x * q4 * Ro.from_quat(L[h]))
    root = (G[0] @ Q[0] + S[0]) * K; o[v] = dict(f=float(f), root=root.round(4).tolist(), L=L, head=off.round(4).tolist(), tail=TAIL.get(v, (0, 0)), **({'look': LOOK[v]} if v in LOOK else {})); raw[v] = dict(o[v], L=[was[b] if b in (26, 27, 28, 29, 50, 51, 52, 53) else L[b] for b in range(54)]); print(v, round(float(f), 1), root.round(2), 'det', round(float(np.linalg.det(G[0])), 4))
json.dump(o, open(W + 'poses.json', 'w')); json.dump(raw, open(W + 'poses_raw.json', 'w'))   # (the second: with her shoes as the legs alone have them, for feet.py)
