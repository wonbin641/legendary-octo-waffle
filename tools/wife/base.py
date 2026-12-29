"""What she is begun from: MakeHuman's base mesh (CC0) with its own targets on it, a grown woman; the 57 bones of the giant's own
   skeleton (tools/giant) laid in her, so that all that moves him moves her. Metres, y up, +z her front, +x her own left."""
import json
from functools import lru_cache
import numpy as np, scipy.sparse as sp
from place import *
NV = 13380                    # the body's own points (after them the helpers: eyes, teeth, lashes, tights, skirt)
m = 'macrodetails/'; both = lambda n, k: {'%s/l-%s' % tuple(n.split('/')): k, '%s/r-%s' % tuple(n.split('/')): k}
@lru_cache(None)
def read():
    """-> points, places in the pictures, quads, those of each quad's corners, groups"""
    V, T, F, FT, G, g = [], [], [], [], {}, ''
    for l in open(MH + '3dobjs/base.obj', encoding='utf8'):
        k = l.split()
        if not k: continue
        if k[0] == 'v': V.append([float(a) for a in k[1:4]])
        elif k[0] == 'vt': T.append([float(a) for a in k[1:3]])
        elif k[0] == 'g': g = k[1]
        elif k[0] == 'f':
            q = [a.split('/') for a in k[1:]]; i = [int(a[0]) - 1 for a in q]; t = [int(a[1]) - 1 for a in q]
            if len(i) == 3: i.append(i[2]); t.append(t[2])
            G.setdefault(g, []).append(len(F)); F.append(i); FT.append(t)
    return np.array(V), np.array(T), np.array(F), np.array(FT), {k: np.array(v) for k, v in G.items()}
@lru_cache(None)
def target(name):
    I, X = [], []
    for l in open(MH + 'targets/' + name + '.target', encoding='utf8'):
        if l[0] == '#' or not l.strip(): continue
        a = l.split(); I.append(int(a[0])); X.append([float(b) for b in a[1:4]])
    return np.array(I, int), np.array(X, float).reshape(-1, 3)
def move(what):
    """what a mix of targets moves each point by (metres)"""
    V = np.zeros_like(read()[0])
    for n, k in what.items():
        i, x = target(n)
        if len(i): V[i] += x * k
    return V * .1
def raw(what): return read()[0] * .1 + move(what)
# ---- the bones: tools/giant/fit.py's (name, MakeHuman's bones in it, its parent), in the same order
J = [('hips', ('root', 'pelvis'), None), ('spine', ('spine05', 'spine04'), 'hips'), ('chest', ('spine03', 'spine02', 'spine01', 'breast'), 'spine'), ('neck', ('neck01', 'neck02'), 'chest'), ('neck2', ('neck03',), 'neck'),
     ('head', ('head', 'jaw', 'levator', 'oculi', 'orbicularis', 'oris', 'risorius', 'special', 'temporalis', 'tongue', 'eye'), 'neck2')]
for s in ('.L', '.R'):
    J += [('clav' + s, ('clavicle' + s, 'shoulder01' + s), 'chest'), ('ua' + s, ('upperarm01' + s, 'upperarm02' + s), 'clav' + s), ('fa' + s, ('lowerarm01' + s,), 'ua' + s), ('fat' + s, ('lowerarm02' + s,), 'fa' + s), ('hand' + s, ('wrist' + s,) + tuple('metacarpal%d%s' % (k, s) for k in (1, 2, 3, 4)), 'fa' + s)]
    for n in range(1, 6):
        for q in (1, 2, 3): J.append(('f%d%d%s' % (n, q, s), ('finger%d-%d%s' % (n, q, s),), ('f%d%d%s' % (n, q - 1, s)) if q > 1 else 'hand' + s))
    J += [('th' + s, ('upperleg01' + s, 'upperleg02' + s), 'hips'), ('sh' + s, ('lowerleg01' + s, 'lowerleg02' + s), 'th' + s), ('ft' + s, ('foot' + s,), 'sh' + s), ('toe' + s, tuple('toe%d-%d%s' % (n, q, s) for n in range(1, 6) for q in (1, 2, 3)), 'ft' + s)]
JN = [j[0] for j in J]; JI = {n: i for i, n in enumerate(JN)}; NJ = len(J); PAR = [JI[j[2]] if j[2] else -1 for j in J]
HEAD = {'hips': 'root', 'spine': 'spine05', 'chest': 'spine03', 'neck': 'neck01', 'neck2': 'neck03', 'head': 'head'}
@lru_cache(None)
def rig(): return json.load(open(MH + 'rigs/default.mhskel')), json.load(open(MH + 'rigs/default_weights.mhw'))
def _owner(b):
    for i, (n, bs, p) in enumerate(J):
        if b in bs: return i
        if '.' not in n:
            for q in bs:
                if b.startswith(q) and (n == 'head' or b.split('.')[0] == q): return i
    raise KeyError(b)
@lru_cache(None)
def jrows():
    """where each of the 57 is, told by the mesh's own points: (57, all points)"""
    sk = rig()[0]; o = sp.lil_matrix((NJ, len(read()[0])))
    def row(b, e='head'): i = np.array(sk['joints'][sk['bones'][b][e]]); r = np.zeros(len(read()[0])); np.add.at(r, i, 1 / len(i)); return r
    for k, (n, bs, _) in enumerate(J): o[k] = row(HEAD.get(n) or next(b for b in bs if b in sk['bones']))
    for s in ('.L', '.R'): o[JI['toe' + s]] = np.mean([row('toe%d-1%s' % (k, s)) for k in range(1, 6)], 0)
    return o.tocsr()
def edges(F): e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]); e = np.unique(np.sort(e, 1), axis=0); return e[e[:, 0] != e[:, 1]]
def around(F, n):
    """each point's neighbours' mean, as a matrix"""
    E = edges(F); A = sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (n, n)); A = (A + A.T).tocsr(); d = np.maximum(np.asarray(A.sum(1)).ravel(), 1); return sp.diags(1 / d) @ A
@lru_cache(None)
def weights(rings=4):
    X = np.zeros((len(read()[0]), NJ)); w = rig()[1]['weights']
    for b in rig()[0]['bones']:
        for v, k in w.get(b, []): X[v, _owner(b)] += k
    X[X.sum(1) < .2, JI['head']] = 1; X /= X.sum(1, keepdims=True); S = around(read()[2], len(X))
    for _ in range(rings): X = .5 * X + .5 * (S @ X)
    return X / X.sum(1, keepdims=True)
@lru_cache(None)
def mirror():
    """each point's opposite over the middle"""
    from scipy.spatial import cKDTree
    B = read()[0]; d, i = cKDTree(B).query(B * [-1, 1, 1]); return i
# ---- cut fine (Catmull and Clark's way): one level's matrix (new points from old), the same plainly halved (shares, places in a picture), its quads
def cut(F, n):
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]); s = np.sort(e, 1); u, inv, cnt = np.unique(s[:, 0].astype(np.int64) * n + s[:, 1], return_inverse=True, return_counts=True); E = np.c_[u // n, u % n]; ne, nf = len(E), len(F); inv = np.asarray(inv).reshape(4, nf).T
    FP = sp.csr_matrix((np.full(nf * 4, .25), (np.repeat(np.arange(nf), 4), F.ravel())), (nf, n)); EM = sp.csr_matrix((np.full(ne * 2, .5), (np.repeat(np.arange(ne), 2), E.ravel())), (ne, n)); bd = cnt == 1
    EF = sp.csr_matrix((np.ones(nf * 4), (inv.ravel(), np.repeat(np.arange(nf), 4))), (ne, nf)); EP = sp.diags(np.where(bd, 0, .25)) @ EF @ FP + sp.diags(np.where(bd, 1., .5)) @ EM
    val = np.bincount(F.ravel(), minlength=n).astype(float); isb = np.zeros(n, bool); isb[E[bd].ravel()] = True; v1 = np.maximum(val, 1)
    VF = sp.csr_matrix((np.ones(nf * 4), (F.ravel(), np.repeat(np.arange(nf), 4))), (n, nf)); VE = sp.csr_matrix((np.ones(ne * 2), (E.ravel(), np.repeat(np.arange(ne), 2))), (n, ne)); I = sp.identity(n, format='csr'); k = np.where(isb, 0, 1.0)
    VP = sp.diags(k / v1 ** 2) @ VF @ FP + sp.diags(2 * k / v1 ** 2) @ VE @ EM + sp.diags(k * (v1 - 3) / v1) @ I
    VB = sp.csr_matrix((np.ones(bd.sum() * 2), (E[bd].ravel(), np.repeat(np.flatnonzero(bd), 2))), (n, ne)); cb = np.maximum(np.asarray(VB.sum(1)).ravel(), 1); VP = VP + sp.diags(np.where(isb, .5, 0)) @ I + sp.diags(np.where(isb, .5 / cb, 0)) @ VB @ EM
    S = sp.vstack([VP, EP, FP]).tocsr(); PL = sp.vstack([I, EM, FP]).tocsr(); a, b, c, d = (F[:, i] for i in range(4)); mi = n + inv; o = n + ne + np.arange(nf); return S, PL, np.concatenate([np.c_[a, mi[:, 0], o, mi[:, 3]], np.c_[mi[:, 0], b, mi[:, 1], o], np.c_[o, mi[:, 1], c, mi[:, 2]], np.c_[mi[:, 3], o, mi[:, 2], d]])
def cutuv(U): return np.concatenate([np.stack(q, 1) for q in ([U[:, 0], (U[:, 0] + U[:, 1]) / 2, U.mean(1), (U[:, 0] + U[:, 3]) / 2], [(U[:, 0] + U[:, 1]) / 2, U[:, 1], (U[:, 1] + U[:, 2]) / 2, U.mean(1)], [U.mean(1), (U[:, 1] + U[:, 2]) / 2, U[:, 2], (U[:, 2] + U[:, 3]) / 2], [(U[:, 0] + U[:, 3]) / 2, U.mean(1), (U[:, 2] + U[:, 3]) / 2, U[:, 3]])])
def fine(F, U, n, lv):
    """`lv` times cut -> the matrix for places, the one for shares, quads, each corner's place in the picture; only the points in use"""
    S = PL = sp.identity(n, format='csr')
    for _ in range(lv): s_, p, F2 = cut(F, S.shape[0]); S = s_ @ S; PL = p @ PL; F = F2; U = cutuv(U)
    used = np.zeros(S.shape[0], bool); used[F.ravel()] = True; new = np.cumsum(used) - 1; return S[used], PL[used], new[F], U
def tri(F): F = np.asarray(F); return np.r_[F[:, :3], F[:, [0, 2, 3]]] if F.shape[1] == 4 else F
def normals(V, F):
    F = tri(F); n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
    for k in range(3):
        for c in range(3): N[:, c] += np.bincount(F[:, k], n[:, c], len(V))
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def rod(a, b):
    """the least turn that takes the way a to the way b"""
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); v = np.cross(a, b); c = a @ b; K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / (1 + c)
def about(ax, t): ax = np.asarray(ax, float) / np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K
def carry(turns, Q):
    """bones turned (name -> 3x3, the world's axes, from rest; each on top of its parent's) -> each bone's turn and shift, where it is"""
    G = np.zeros((NJ, 3, 3)); T = np.zeros((NJ, 3)); P = np.zeros((NJ, 3))
    for j, n in enumerate(JN):
        p = PAR[j]; g = np.eye(3) if p < 0 else G[p]; P[j] = Q[j] if p < 0 else P[p] + g @ (Q[j] - Q[p]); G[j] = turns[n] @ g if n in turns else g; T[j] = P[j] - G[j] @ Q[j]
    return G, T, P
def lbs(V, X, G, T): M = np.einsum('vj,jab->vab', X, G); return np.einsum('vab,vb->va', M, V) + X @ T
