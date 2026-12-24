"""Recordings of the CMU Graphics Lab Motion Capture Database (free for any use; mocap.cs.cmu.edu) as Bruce Hahne's BVH files:
   take(name) -> a dict of names, joints' turns and places by frame, scaled to a leg of 0.80 m, mirrored left to right if wished"""
import place, numpy as np
from functools import lru_cache
from place import MO
MIR = np.array([-1., 1, 1])
def rot(ax, a):
    c, s = np.cos(a), np.sin(a); o, i = np.zeros_like(a), np.ones_like(a); M = {'X': [[i, o, o], [o, c, -s], [o, s, c]], 'Y': [[c, o, s], [o, i, o], [-s, o, c]], 'Z': [[c, -s, o], [s, c, o], [o, o, i]]}[ax]; return np.moveaxis(np.array(M), (0, 1), (-2, -1))
@lru_cache(None)
def read(name):
    """(names, parents, turns in the world [frame, joint, 3, 3], places [frame, joint, 3], frames a second); frame 0 stands with its arms out"""
    L = open(MO + name + '.bvh', encoding='latin1').read().split('\n'); names, par, off, ch, st = [], [], [], [], []; i = 0
    while not L[i].startswith('MOTION'):
        k = L[i].split(); i += 1
        if not k: continue
        if k[0] in ('ROOT', 'JOINT', 'End'): names.append(k[1] if k[0] != 'End' else names[st[-1]] + '_end'); par.append(st[-1] if st else -1); off.append(None); ch.append([]); cur = len(names) - 1
        elif k[0] == '{': st.append(cur)
        elif k[0] == '}': st.pop()
        elif k[0] == 'OFFSET': off[cur] = [float(a) for a in k[1:4]]
        elif k[0] == 'CHANNELS': ch[cur] = k[2:]
    n = int(L[i + 1].split()[1]); dt = float(L[i + 2].split()[2]); X = np.array([[float(a) for a in l.split()] for l in L[i + 3:i + 3 + n]]); off = np.array(off); par = np.array(par); R = np.zeros((n, len(names), 3, 3)); P = np.zeros((n, len(names), 3)); c = 0
    for j in range(len(names)):
        q = np.repeat(np.eye(3)[None], n, 0); t = np.repeat(off[j][None], n, 0)
        for a in ch[j]:
            v = X[:, c]; c += 1
            if a.endswith('position'): t = t.copy(); t[:, 'XYZ'.index(a[0])] = v
            else: q = q @ rot(a[0], np.radians(v))
        R[:, j] = q if par[j] < 0 else R[:, par[j]] @ q; P[:, j] = t if par[j] < 0 else P[:, par[j]] + np.einsum('nij,j->ni', R[:, par[j]], off[j])
    return names, par, R, P, 1 / dt
def other(k):
    if 'Left' in k: return k.replace('Left', 'Right')
    if 'Right' in k: return k.replace('Right', 'Left')
    if k.startswith(('LHip', 'LThumb')): return 'R' + k[1:]
    return 'L' + k[1:] if k.startswith(('RHip', 'RThumb')) else k
@lru_cache(None)
def take(name, mirror=False):
    n, par, R, P, fps = read(name); ix = {k: i for i, k in enumerate(n)}; leg = sum(np.linalg.norm(P[0, ix[a]] - P[0, ix[b]]) for a, b in (('LeftLeg', 'LeftUpLeg'), ('LeftFoot', 'LeftLeg'))); P = P * .80 / leg
    if mirror: S = np.diag(MIR); sw = [ix[other(k)] for k in n]; P = (P * MIR)[:, sw]; R = (S @ R @ S)[:, sw]
    return dict(ix=ix, R=R[1:], P=P[1:], R0=R[0], P0=P[0], fps=fps)
