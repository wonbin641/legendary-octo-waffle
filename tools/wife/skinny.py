"""Her skin in any pose, coarse (the third fineness of w/wife.bin): to see in numbers whether a hand or an arm goes into her body."""
import os, re, struct, numpy as np
from place import *
K = 25.5; _s = open(W + 'wifebones.gd').read(); vec = lambda s: np.array([[float(x) for x in a.split(',')] for a in re.findall(r'Vector3\(([^)]*)\)', s)])
REST = vec(re.search(r'const REST := \[(.*?)\]\n', _s, re.S).group(1)); ALONG = {int(a): np.array([float(x) for x in b.split(',')]) for a, b in re.findall(r'(\d+): Vector3\(([^)]*)\)', re.search(r'const ALONG := \{(.*?)\}', _s, re.S).group(1))}
_g = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../godot/scripts/giant/giant_bones.gd')).read(); PAR = [int(x) for x in re.search(r'const PARENT := \[(.*?)\]', _g).group(1).split(',')]; BETW = [[float(x) for x in q.split(',')] for q in re.findall(r'\[([\d., ]+)\]', re.search(r'const BETWEEN := \[(.*)\]\n', _g).group(1))]
def read(lv=2, surfs=(1, 4)):
    f = open(W + 'wife.bin', 'rb'); assert f.read(4) == b'WIF3'; u = lambda n=1: struct.unpack('<%dI' % n, f.read(4 * n)); fl = lambda n, k: np.frombuffer(f.read(n * k * 4), np.float32).reshape(n, k); out = []; base = 0
    for l in range(u()[0]):
        for s in range(u()[0]):
            n, ni = u(2); V, N, T, U, C, G, b, w, R = (fl(n, k) for k in (3, 3, 4, 2, 4, 2, 4, 4, 2)); F = np.frombuffer(f.read(ni * 4), np.uint32).reshape(-1, 3)
            if l == lv and s in surfs: out.append((V, N, b.astype(int), w, np.round(C[:, 1] * 32).astype(int), F.astype(int) + base, np.full(n, s))); base += n
    return [np.concatenate([o[i] for o in out]) for i in range(7)]
def quat(R):
    from scipy.spatial.transform import Rotation as Ro; q = Ro.from_matrix(R).as_quat(); return np.where(q[..., 3:] < 0, -q, q)
def between(G, P):
    """G (F, 77, 3, 3), P (F, 77, 3) with the 57 filled: the 20 between them"""
    from scipy.spatial.transform import Rotation as Ro
    for h, a, c, sw_, tw_ in BETW:
        h, a, c = int(h), int(a), int(c); r = quat(np.einsum('fba,fbc->fac', G[:, a], G[:, c])); ax = ALONG[c]; d = r[:, :3] @ ax; t = np.c_[d[:, None] * ax, r[:, 3]]; t /= np.linalg.norm(t, axis=1, keepdims=True) + 1e-12; t = np.where(t[:, 3:] < 0, -t, t); T = Ro.from_quat(t); S = Ro.from_quat(r) * T.inv(); G[:, h] = np.einsum('fab,fbc->fac', G[:, a], (Ro.from_rotvec(S.as_rotvec() * sw_) * Ro.from_rotvec(T.as_rotvec() * tw_)).as_matrix()); P[:, h] = P[:, c]
    return G, P
def skin(V, N, b, w, G, P):
    """one frame"""
    T = P - np.einsum('bij,bj->bi', G, REST[:77]); A = np.einsum('vk,vkij->vij', w, G[b]); return np.einsum('vij,vj->vi', A, V) + np.einsum('vk,vki->vi', w, T[b]), np.einsum('vij,vj->vi', A, N)
