"""(The wife the game had before; man.py and near.py ask this for MakeHuman's mesh, its helpers and the bones' names.) The giant's wife
   before she is dressed: MakeHuman's base mesh (CC0) with its own targets on it, a grown woman of about forty,
   nobody's likeness; the 57 bones of the giant's own skeleton (tools/giant) laid in her, so that all that moves him moves her.
   Metres, y up, +z her front, +x her own left, her soles at 0."""
import json, os
from functools import lru_cache
import numpy as np, scipy.sparse as sp

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '../..'))
WORK = os.path.abspath(os.environ.get('MAN_WORK', ROOT + '/build/man')) + '/'
MH = os.path.abspath(os.environ.get('GIANT_MH', ROOT + '/build/giant/mh')) + '/makehuman/data/'
CC0 = os.path.abspath(os.environ.get('MAN_CC0', WORK + 'cc0')) + '/'
W = WORK + 'w/'; O = WORK + 'out/'
for d in (W, O): os.makedirs(d, exist_ok=True)
NV = 13380                    # the body's own points (after them the helpers: eyes, teeth, lashes, tights, skirt)
TALL = 1.645
m = 'macrodetails/'; both = lambda n, k: {'%s/l-%s' % tuple(n.split('/')): k, '%s/r-%s' % tuple(n.split('/')): k}
OLD = .30                     # (MakeHuman's young is 25, its old 90)
LOOK = {m + 'asian-female-young': .55 * (1 - OLD), m + 'asian-female-old': .55 * OLD, m + 'caucasian-female-young': .45 * (1 - OLD), m + 'caucasian-female-old': .45 * OLD,
        m + 'universal-female-young-averagemuscle-averageweight': 1 - OLD, m + 'universal-female-old-averagemuscle-averageweight': OLD,
        # a calm, clever face: a slender oval of it, a high clear forehead, eyes a little deep, a straight nose, a fine chin, the corners of the mouth ready to smile
        'head/head-oval': .62, 'head/head-invertedtriangular': .30, 'head/head-fat-decr': .50, 'head/head-age-incr': .10, 'head/head-scale-horiz-decr': .38, 'head/head-scale-vert-decr': .10,
        **both('eyes/eye-scale-incr', .32), **both('eyes/eye-epicanthus-in', .18), **both('eyes/eye-height2-incr', .22), **both('eyes/eye-corner2-up', .10), **both('eyes/eye-bag-decr', .25), **both('eyes/eye-eyefold-up', .22),
        'nose/nose-width2-decr': .30, 'nose/nose-width3-decr': .34, 'nose/nose-point-width-decr': .22, 'nose/nose-hump-decr': .10, 'nose/nose-scale-depth-incr': .12, 'nose/nose-point-up': .08, 'nose/nose-greek-incr': .12,
        'mouth/mouth-scale-horiz-incr': .08, 'mouth/mouth-lowerlip-volume-incr': .16, 'mouth/mouth-upperlip-volume-incr': .10, 'mouth/mouth-angles-up': .60, 'mouth/mouth-cupidsbow-incr': .15, 'mouth/mouth-laugh-lines-in': .10,
        'chin/chin-width-decr': .60, 'chin/chin-bones-decr': .30, **both('cheek/cheek-bones-incr', .26), **both('cheek/cheek-volume-decr', .46), 'neck/neck-scale-horiz-decr': .22, 'neck/neck-scale-vert-incr': .16, **both('ears/ear-wing-decr', .45), **both('ears/ear-scale-decr', .12)}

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

def raw(what):
    V = read()[0].copy()
    for n, k in what.items():
        i, x = target(n)
        if len(i): V[i] += x * k
    return V * .1

@lru_cache(None)
def body():
    """all points of her as she stands with her arms held off (MakeHuman's own rest), and what one metre of MakeHuman's is"""
    V = raw(LOOK); y0 = V[:NV, 1].min(); k = TALL / (V[:NV, 1].max() - y0); V = (V - [0, y0, 0]) * k; return V, k, y0

def shift(units):
    """what a mix of targets moves each point by (metres)"""
    d = np.zeros_like(read()[0]); k = body()[1] * .1
    for n, a in units.items(): i, x = target(n); d[i] += x * a * k
    return d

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
def joint(V, b, e='head'): sk = rig()[0]; return V[np.array(sk['joints'][sk['bones'][b][e]])].mean(0)
@lru_cache(None)
def rest():
    """where each of the 57 is"""
    V = body()[0]; sk = rig()[0]; o = []
    for n, bs, _ in J: o.append(joint(V, HEAD.get(n) or next(b for b in bs if b in sk['bones'])))
    for s in ('.L', '.R'): o[JI['toe' + s]] = np.mean([joint(V, 'toe%d-1%s' % (k, s)) for k in range(1, 6)], 0)
    return np.array(o)
def edges(F): e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]); e = np.unique(np.sort(e, 1), axis=0); return e[e[:, 0] != e[:, 1]]
@lru_cache(None)
def weights(rings=4):
    X = np.zeros((len(read()[0]), NJ)); w = rig()[1]['weights']
    for b in rig()[0]['bones']:
        for v, k in w.get(b, []): X[v, _owner(b)] += k
    X[X.sum(1) < .2, JI['head']] = 1; X /= X.sum(1, keepdims=True); E = edges(read()[2]); n = len(X); A = sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (n, n)); A = (A + A.T).tocsr(); d = np.maximum(np.asarray(A.sum(1)).ravel(), 1); S = sp.diags(1 / d) @ A
    for _ in range(rings): X = .5 * X + .5 * (S @ X)
    return X / X.sum(1, keepdims=True)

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
    for _ in range(lv): s, p, F2 = cut(F, S.shape[0]); S = s @ S; PL = p @ PL; F = F2; U = cutuv(U)
    used = np.zeros(S.shape[0], bool); used[F.ravel()] = True; new = np.cumsum(used) - 1; return S[used], PL[used], new[F], U
def tri(F): F = np.asarray(F); return np.r_[F[:, :3], F[:, [0, 2, 3]]] if F.shape[1] == 4 else F
def normals(V, F):
    F = tri(F); n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
    for k in range(3):
        for c in range(3): N[:, c] += np.bincount(F[:, k], n[:, c], len(V))
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)

# ---- how she stands in the model: her arms hanging, as the giant's do in his (what is laid on her then hangs as it mostly will)
def rod(a, b):
    """the least turn that takes the way a to the way b"""
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); v = np.cross(a, b); c = a @ b; K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / (1 + c)
def about(ax, t): ax = np.asarray(ax, float) / np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K
ARM = (np.array([.262, -.955, -.060]), np.array([.150, -.955, .255]))   # (the upper arm's way, the forearm's: her left)
def carry(turns, Q=None):
    """bones turned (name -> 3x3, the world's axes, from rest; each on top of its parent's) -> each bone's turn and shift"""
    Q = rest() if Q is None else Q; G = np.zeros((NJ, 3, 3)); T = np.zeros((NJ, 3)); P = np.zeros((NJ, 3))
    for j, n in enumerate(JN):
        p = PAR[j]; g = np.eye(3) if p < 0 else G[p]; P[j] = Q[j] if p < 0 else P[p] + g @ (Q[j] - Q[p]); G[j] = turns.get(n, np.eye(3)) @ g if n in turns else g; T[j] = P[j] - G[j] @ Q[j]
    return G, T, P
def lbs(V, X, G, T): M = np.einsum('vj,jab->vab', X, G); return np.einsum('vab,vb->va', M, V) + X @ T
LEGS = np.array([-.020, -1., .012])   # (the way of her left leg from the hip: her feet under her)
SOLE = .020                           # (what her boots lift her by)
def bend(turns): return carry(turns, stand()[1])   # bones turned from how she stands in the model
@lru_cache(None)
def stand():
    """-> her points as the model has them (arms down, feet under her, on her soles), where the 57 bones are then, each bone's turn from MakeHuman's rest"""
    V = body()[0]; Q = rest(); turns = {}
    for s, x in (('.L', 1.), ('.R', -1.)):
        ua, fa, ha = Q[JI['ua' + s]], Q[JI['fa' + s]], Q[JI['hand' + s]]; a = ARM[0] * [x, 1, 1]; b = ARM[1] * [x, 1, 1]
        cl = about([0, 0, 1], -.10 * x); r0 = rod(cl @ (fa - ua), a); g0 = r0 @ cl; r1 = rod(g0 @ (ha - fa), b); tw = about(b, -.55 * x)   # (the shoulder down a little; the hand turned so that its back is to the side)
        turns['clav' + s] = cl; turns['ua' + s] = r0; turns['fa' + s] = r1; turns['fat' + s] = about(b, -.30 * x); turns['hand' + s] = tw
        th, sh, ft = Q[JI['th' + s]], Q[JI['sh' + s]], Q[JI['ft' + s]]; l = LEGS * [x, 1, 1]; k = rod(ft - th, l); turns['th' + s] = k; turns['ft' + s] = k.T @ about([0, 1, 0], -.10 * x)
    G, T, P = carry(turns); X = lbs(V, weights(), G, T); up = SOLE - X[:NV, 1].min(); return X + [0, up, 0], P + [0, up, 0], G
# ---- what MakeHuman lays on a body (eyes, brows, lashes, teeth: CC0): each point is told by three of the body's and a shift
class Proxy:
    def __init__(s, kind, name, file=None):
        d = CC0 + kind + '/' + name + '/'; f = file or name; s.V, s.T, s.F, s.FT = [], [], [], []
        for l in open(d + f + '.obj', encoding='utf8'):
            k = l.split()
            if not k: continue
            if k[0] == 'v': s.V.append([float(a) for a in k[1:4]])
            elif k[0] == 'vt': s.T.append([float(a) for a in k[1:3]])
            elif k[0] == 'f':
                q = [a.split('/') for a in k[1:]]; i = [int(a[0]) - 1 for a in q]; t = [int(a[1]) - 1 for a in q]
                if len(i) == 3: i.append(i[2]); t.append(t[2])
                s.F.append(i); s.FT.append(t)
        s.T, s.F, s.FT = np.array(s.T), np.array(s.F), np.array(s.FT); s.V = np.array(s.V); sc = np.ones(3); I, K, D = [], [], []; on = False; s.scale = [None] * 3
        for l in open(d + f + '.mhclo', encoding='utf8'):
            k = l.split()
            if not k: on = on and True; continue
            if k[0] in ('x_scale', 'y_scale', 'z_scale'): s.scale['xyz'.index(k[0][0])] = (int(k[1]), int(k[2]), float(k[3]))
            elif k[0] == 'verts': on = True
            elif on:
                if not k[0].lstrip('-').isdigit(): on = False; continue
                if len(k) == 1: I.append([int(k[0])] * 3); K.append([1, 0, 0]); D.append([0, 0, 0])
                else: I.append([int(a) for a in k[:3]]); K.append([float(a) for a in k[3:6]]); D.append([float(a) for a in k[6:9]])
        s.I, s.K, s.D = np.array(I), np.array(K), np.array(D); assert len(s.I) == len(s.V), (name, len(s.I), len(s.V)); s.P = sp.csr_matrix((s.K.ravel(), (np.repeat(np.arange(len(s.I)), 3), s.I.ravel())), (len(s.I), len(read()[0])))
    def on(s, V, G=None):
        """laid on the body V (metres; G: how each of the body's points is turned from MakeHuman's rest)"""
        R0 = body()[0]; k = np.array([abs(R0[a, i] - R0[b, i]) / q for i, (a, b, q) in enumerate(s.scale)]); d = s.D * k
        if G is not None: d = np.einsum('vab,vb->va', G[s.I[:, 0]], d)
        return s.P @ V + d
    def uv(s): return s.T[s.FT]
