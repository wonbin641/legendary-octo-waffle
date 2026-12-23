"""MakeHuman's base mesh (its assets are CC0) with its own shapes (targets) on it, and its bones: a body to begin from,
   in metres, y up, +z its front, +x its own left.  body(targets) -> a Body; Body.pose({bone: turn}) -> its points, bent."""
import numpy as np, json
from functools import lru_cache
from place import MH
D = MH + 'makehuman/data/'

@lru_cache(None)
def read():
    V = []; T = []; F = []; FT = []; G = {}; g = ''
    for l in open(D + '3dobjs/base.obj', encoding='utf8'):
        k = l.split()
        if not k: continue
        if k[0] == 'v': V.append([float(a) for a in k[1:4]])
        elif k[0] == 'vt': T.append([float(a) for a in k[1:3]])
        elif k[0] == 'g': g = k[1]
        elif k[0] == 'f':
            q = [a.split('/') for a in k[1:]]; G.setdefault(g, []).append(len(F)); i = [int(a[0]) - 1 for a in q]; t = [int(a[1]) - 1 for a in q]
            if len(i) == 3: i.append(i[2]); t.append(t[2])
            F.append(i); FT.append(t)
    return np.array(V), np.array(T), np.array(F), np.array(FT), {k: np.array(v) for k, v in G.items()}

@lru_cache(None)
def target(name):
    I = []; X = []
    for l in open(D + 'targets/' + name + '.target', encoding='utf8'):
        if l[0] == '#' or not l.strip(): continue
        a = l.split(); I.append(int(a[0])); X.append([float(b) for b in a[1:4]])
    return np.array(I, int), np.array(X, float).reshape(-1, 3)

@lru_cache(None)
def rig():
    s = json.load(open(D + 'rigs/default.mhskel')); w = json.load(open(D + 'rigs/default_weights.mhw'))['weights']; n = len(read()[0])
    B = []; todo = list(s['bones'])
    while todo:                                                   # (parents first)
        for b in list(todo):
            p = s['bones'][b]['parent']
            if p is None or p in B: B.append(b); todo.remove(b)
    W = np.zeros((n, len(B)), np.float32)
    for i, b in enumerate(B):
        for v, k in w.get(b, []): W[v, i] = k
    t = W.sum(1, keepdims=True); bare = t[:, 0] < 1e-6; W /= np.maximum(t, 1e-9)
    return s, B, [B.index(s['bones'][b]['parent']) if s['bones'][b]['parent'] else -1 for b in B], W, bare

def quads(*names):
    G = read()[4]; return read()[2][np.concatenate([G[n] for n in names])]
def tris(q):
    q = np.asarray(q); a = q[:, [0, 1, 2]]; b = q[:, [0, 2, 3]]; return np.concatenate([a, b[(b[:, 1] != b[:, 2])]])

def rot(axis, deg):
    a = np.asarray(axis, float); a = a / np.linalg.norm(a); t = np.radians(deg); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K
def turn(a, b):
    """the shortest turn that carries the way a to the way b"""
    a = np.asarray(a, float) / np.linalg.norm(a); b = np.asarray(b, float) / np.linalg.norm(b); c = np.cross(a, b); s = np.linalg.norm(c); d = a @ b
    if s < 1e-9: return np.eye(3) if d > 0 else rot(np.cross(a, [1, 0, 0]) if abs(a[0]) < .9 else np.cross(a, [0, 1, 0]), 180)
    return rot(c, np.degrees(np.arctan2(s, d)))

class Body:
    """a shaped body; P its points (m), J each bone's head and tail"""
    def __init__(s, targets):
        P = read()[0].copy()
        for n, k in targets.items():
            i, x = target(n)
            if len(i): P[i] += x * k
        s.P = P * .1; s.sk, s.B, s.par, s.W, s.bare = rig(); jp = lambda n: s.P[s.sk['joints'][n]].mean(0)
        s.J = np.array([[jp(s.sk['bones'][b]['head']), jp(s.sk['bones'][b]['tail'])] for b in s.B]); s.ix = {b: i for i, b in enumerate(s.B)}
    def pose(s, turns, root=None):
        """turns: {bone: 3x3 in the rest frame's axes, about the bone's head}; -> all points, each bone's 4x4 from rest"""
        M = np.zeros((len(s.B), 4, 4))
        for i, b in enumerate(s.B):
            R = turns.get(b); L = np.eye(4)
            if R is not None: h = s.J[i, 0]; L[:3, :3] = R; L[:3, 3] = h - R @ h
            M[i] = (M[s.par[i]] if s.par[i] >= 0 else (np.eye(4) if root is None else root)) @ L
        h = np.c_[s.P, np.ones(len(s.P))]; W = s.W.copy(); W[s.bare, s.ix['head']] = 1
        return np.einsum('vb,bij,vj->vi', W, M, h, optimize=True)[:, :3], M
