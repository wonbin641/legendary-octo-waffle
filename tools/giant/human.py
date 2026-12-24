"""MakeHuman's base mesh (its assets are CC0) with its own targets on it: a body to begin from, in metres, y up, +z its
   front, +x its own left. read() -> verts, quads, uvs, groups, joints; shape(dict of target: how much) -> verts."""
import numpy as np, re, os, json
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
    return np.array(V), np.array(T), np.array(F), np.array(FT), G

@lru_cache(None)
def target(name):
    I = []; X = []
    for l in open(D + 'targets/' + name + '.target', encoding='utf8'):
        if l[0] == '#' or not l.strip(): continue
        a = l.split(); I.append(int(a[0])); X.append([float(b) for b in a[1:4]])
    return np.array(I, int), np.array(X, float).reshape(-1, 3)

def shape(what):
    V = read()[0].copy()
    for n, k in what.items():
        i, x = target(n)
        if len(i): V[i] += x * k
    return V

def group(*names):
    V, T, F, FT, G = read(); return np.concatenate([G[n] for n in names])

def joint(V, name):
    _, _, F, _, G = read(); return V[np.unique(F[G['joint-' + name]])].mean(0)

@lru_cache(None)
def rig(): return json.load(open(D + 'rigs/default.mhskel')), json.load(open(D + 'rigs/default_weights.mhw'))
