"""The body put to the owner's four pictures at once: MakeHuman's man (CC0) with its own targets for a beginning, then each
   part as long and as thick, each joint turned (once a picture) and each picture's camera placed so that what can be found
   in the pictures (landmarks) and his outline in each fall where they are there; and last, what is still off is taken up by
   the skin itself, smoothly (D). -> w/fit.pkl"""
import os; os.environ.setdefault('XLA_FLAGS', '--xla_cpu_multi_thread_eigen=true')
import numpy as np, jax, jax.numpy as jnp, pickle, sys, time, cv2
from scipy.optimize import minimize
import human as H, ras as R, marks as MK
from place import W, O, REF
jax.config.update('jax_enable_x64', True); jax.config.update('jax_compilation_cache_dir', W + 'jaxcache'); jax.config.update('jax_persistent_cache_min_compile_time_secs', 1.0)
m = 'macrodetails/'
both = lambda n, k: {'%s/l-%s' % tuple(n.split('/')): k, '%s/r-%s' % tuple(n.split('/')): k}
LOOK = {m + 'caucasian-male-young': .5, m + 'caucasian-male-old': .5, m + 'universal-male-young-maxmuscle-averageweight': .7, m + 'universal-male-young-maxmuscle-minweight': .3, 'stomach/stomach-tone-incr': .6, 'torso/torso-muscle-pectoral-incr': .8, 'torso/torso-muscle-dorsi-incr': .9, 'torso/torso-vshape-incr': .5,
        **both('armslegs/upperarm-muscle-incr', .8), **both('armslegs/lowerarm-muscle-incr', .8), **both('armslegs/upperleg-muscle-incr', .8), **both('armslegs/lowerleg-muscle-incr', .7), **both('armslegs/upperarm-shoulder-muscle-incr', .8),
        'head/head-fat-decr': .8, 'nose/nose-hump-incr': .6, 'nose/nose-point-down': .5, 'chin/chin-prominent-incr': .5, 'chin/chin-bones-incr': .4, **both('cheek/cheek-bones-incr', .6), **both('cheek/cheek-volume-decr', .8), **both('cheek/cheek-inner-decr', .6), 'forehead/forehead-temple-decr': .6}
NV = 13380
F4 = H.read()[2][H.group('body')]; F = R.tri(F4)
# ---- the joints he is posed by: name, MakeHuman's bones in it, its parent
J = [('hips', ('root', 'pelvis'), None), ('spine', ('spine05', 'spine04'), 'hips'), ('chest', ('spine03', 'spine02', 'spine01', 'breast'), 'spine'), ('neck', ('neck01', 'neck02'), 'chest'), ('neck2', ('neck03',), 'neck'), ('head', ('head', 'jaw', 'levator', 'oculi', 'orbicularis', 'oris', 'risorius', 'special', 'temporalis', 'tongue', 'eye'), 'neck2')]
for s in ('.L', '.R'):
    J += [('clav' + s, ('clavicle' + s, 'shoulder01' + s), 'chest'), ('ua' + s, ('upperarm01' + s, 'upperarm02' + s), 'clav' + s), ('fa' + s, ('lowerarm01' + s,), 'ua' + s), ('fat' + s, ('lowerarm02' + s,), 'fa' + s), ('hand' + s, ('wrist' + s,) + tuple('metacarpal%d%s' % (k, s) for k in (1, 2, 3, 4)), 'fa' + s)]
    for n in range(1, 6):
        for q in (1, 2, 3): J.append(('f%d%d%s' % (n, q, s), ('finger%d-%d%s' % (n, q, s),), ('f%d%d%s' % (n, q - 1, s)) if q > 1 else 'hand' + s))
    J += [('th' + s, ('upperleg01' + s, 'upperleg02' + s), 'hips'), ('sh' + s, ('lowerleg01' + s, 'lowerleg02' + s), 'th' + s), ('ft' + s, ('foot' + s,), 'sh' + s), ('toe' + s, tuple('toe%d-%d%s' % (n, q, s) for n in range(1, 6) for q in (1, 2, 3)), 'ft' + s)]
JN = [j[0] for j in J]; JI = {n: i for i, n in enumerate(JN)}; NJ = len(J); PAR = [JI[j[2]] if j[2] else -1 for j in J]
HEAD = {'hips': 'root', 'spine': 'spine05', 'chest': 'spine03', 'neck': 'neck01', 'neck2': 'neck03', 'head': 'head'}
def bone_of(n): return HEAD.get(n) or next(b for b in J[JI[n]][1] if b in H.rig()[0]['bones'])
sk = H.rig()[0]; BN = list(sk['bones'])
def owner(b):
    for i, (n, bs, p) in enumerate(J):
        if b in bs: return i
        if '.' not in n:
            for q in bs:
                if b.startswith(q) and (n == 'head' or b.split('.')[0] == q): return i
    raise KeyError(b)
OWN = {b: owner(b) for b in BN}
def weights(n=19158):
    X = np.zeros((n, NJ)); w = H.rig()[1]['weights']
    for b in BN:
        for v, k in w.get(b, []): X[v, OWN[b]] += k
    s = X.sum(1); X[s < .2, JI['head']] = 1; return X / X.sum(1, keepdims=True)
def graph():
    import scipy.sparse as sp
    e = np.concatenate([F4[:, [0, 1]], F4[:, [1, 2]], F4[:, [2, 3]], F4[:, [3, 0]]]); e = np.unique(np.sort(e, 1), axis=0); A = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (NV, NV)); A = (A + A.T).tocsr(); d = np.asarray(A.sum(1)).ravel(); d[d == 0] = 1; return sp.identity(NV, format='csr'), sp.diags(1 / d) @ A
def soften(X, n, a=.5):
    """the shares spread over n rings of neighbours; the joints' own points (behind the skin) keep theirs"""
    I, A = graph(); Y = X.copy(); S = (1 - a) * I + a * A
    for _ in range(n): Y[:NV] = S @ Y[:NV]
    return Y / Y.sum(1, keepdims=True)
W00 = weights(); WJ = soften(W00, 8); WS = soften(W00, 40)   # (for turning; for each part's own size)
# ---- scales, shared by both sides: (name, joints, number of axes: 3 = x y z, 2 = along and across, 1)
SC = [('head', ('head',), 3), ('neck', ('neck', 'neck2'), 3), ('chest', ('chest',), 3), ('spine', ('spine',), 3), ('hips', ('hips',), 3), ('clav', ('clav.L', 'clav.R'), 3), ('ua', ('ua.L', 'ua.R'), 2), ('fa', ('fa.L', 'fa.R', 'fat.L', 'fat.R'), 2), ('hand', ('hand.L', 'hand.R'), 1), ('fing', tuple(n for n in JN if n[0] == 'f' and n[1] in '12345'), 1), ('th', ('th.L', 'th.R'), 2), ('sh', ('sh.L', 'sh.R'), 2), ('ft', ('ft.L', 'ft.R'), 3), ('toe', ('toe.L', 'toe.R'), 1)]
NS = sum(s[2] for s in SC)
def rod(v):
    t2 = jnp.sum(v * v) + 1e-16; t = jnp.sqrt(t2); K = jnp.array([[0., -v[2], v[1]], [v[2], 0., -v[0]], [-v[1], v[0], 0.]]); return jnp.eye(3) + jnp.sin(t) / t * K + (1 - jnp.cos(t)) / t2 * K @ K
V0 = H.shape(LOOK) * .1; LO = V0[np.unique(F)][:, 1].min(); V0 = V0 - [0, LO, 0]
def jpos(V, b, e): return V[np.array(sk['joints'][sk['bones'][b][e]])].mean(0)
P0 = np.array([jpos(V0, bone_of(n), 'head') for n in JN]); P0[JI['toe.L']] = np.mean([jpos(V0, 'toe%d-1.L' % k, 'head') for k in range(1, 6)], 0); P0[JI['toe.R']] = np.mean([jpos(V0, 'toe%d-1.R' % k, 'head') for k in range(1, 6)], 0)
AXIS = np.zeros((NJ, 3)); AXIS[:, 1] = 1
for n, a, b in [(k + s, x + s, y + s) for s in ('.L', '.R') for k, x, y in (('ua', 'upperarm01', 'lowerarm01'), ('fa', 'lowerarm01', 'wrist'), ('fat', 'lowerarm01', 'wrist'), ('th', 'upperleg01', 'lowerleg01'), ('sh', 'lowerleg01', 'foot'))]: d = jpos(V0, b, 'head') - jpos(V0, a, 'head'); AXIS[JI[n]] = d / np.linalg.norm(d)
SIDX = np.zeros(NJ, int); SK = np.zeros(NJ, int); k = 0
for n, js, c in SC:
    for j in js: SIDX[JI[j]] = k; SK[JI[j]] = c
    k += c
def scale_mats(ls):
    o = []
    for i in range(NJ):
        s = jnp.exp(ls[SIDX[i]:SIDX[i] + SK[i]])
        if SK[i] == 3: o.append(jnp.diag(s))
        elif SK[i] == 2: a = AXIS[i]; o.append(s[1] * jnp.eye(3) + (s[0] - s[1]) * jnp.outer(a, a))
        else: o.append(s[0] * jnp.eye(3))
    return o
def rest(ls):
    """each part's own size -> (its matrices A, the joints' new places)"""
    A = scale_mats(ls); Q = [None] * NJ; Q[0] = jnp.array(P0[0])
    for i in range(1, NJ): p = PAR[i]; Q[i] = Q[p] + A[p] @ (P0[i] - P0[p])
    return jnp.stack(A), jnp.stack(Q)
def shaped(ls, V, WX):
    A, Q = rest(ls); return jnp.einsum('vj,vjk->vk', WX, jnp.einsum('jkl,vjl->vjk', A, V[:, None] - P0[None]) + Q[None]), Q
def pose(th, Q):
    """the joints turned -> (their turns in the world, where they are)"""
    G = [None] * NJ; T = [None] * NJ; G[0] = rod(th[0]); T[0] = Q[0]
    for i in range(1, NJ): p = PAR[i]; G[i] = G[p] @ rod(th[i]); T[i] = T[p] + G[p] @ (Q[i] - Q[p])
    return jnp.stack(G), jnp.stack(T)
def posed(X, WX, G, T, Q): return jnp.einsum('vj,vjk->vk', WX, jnp.einsum('jkl,vjl->vjk', G, X[:, None] - Q[None]) + T[None])
# a view's camera: eye (3), where it looks (3), log lens, roll
def project(c, X):
    d = c[3:6] - c[:3]; d = d / jnp.linalg.norm(d); r = jnp.cross(d, jnp.array([0., 1., 0.])); r = r / jnp.linalg.norm(r); u = jnp.cross(r, d); q = X - c[:3]; z = q @ d; f = jnp.exp(c[6]); cs, sn = jnp.cos(c[7]), jnp.sin(c[7]); r, u = cs * r + sn * u, -sn * r + cs * u
    return jnp.stack([750. + f * (q @ r) / z, 1000. - f * (q @ u) / z], 1)
def cam(c): return R.Cam(c[:3], c[3:6], float(np.exp(c[6])), 750., 1000., float(c[7]))
C0 = np.array([[0, -1.15, 1.25, 0, .75, .0, np.log(2400), 0], [0, 2.9, 1.35, 0, 1.05, .12, np.log(2300), 0], [0, 1.25, -4.2, 0, .93, 0, np.log(4000), 0], [-4.0, 1.25, 1.3, 0, .93, 0, np.log(4000), 0]], float)
VW = (1, 2, 3, 4)
# ---- the marks on the mesh: (points' numbers, their shares)
MIR = None
def mirror():
    """each point's opposite over the middle"""
    global MIR
    if MIR is None:
        from scipy.spatial import cKDTree
        B = H.read()[0][:NV]; d, i = cKDTree(B).query(B * [-1, 1, 1]); MIR = i; print('mirror worst', d.max())
    return MIR
def marks():
    o = {}; mi = mirror(); VP = np.load(W + 'pick_V.npy'); pk = {}
    for n, (v, x, y) in MK.PICK.items():
        if v not in pk: pk[v] = np.load(W + 'pick_%s.npz' % v)
        t, b = pk[v]['tid'], pk[v]['bc']; q = None
        for r in range(0, 14):   # (the nearest point of him to where it was pointed at)
            for dx, dy in sorted([(i, j) for i in range(-r, r + 1) for j in range(-r, r + 1) if max(abs(i), abs(j)) == r], key=lambda a: a[0] ** 2 + a[1] ** 2):
                X, Y = x + dx, y + dy
                if 0 <= Y < t.shape[0] and 0 <= X < t.shape[1] and t[Y, X] >= 0: q = (t[Y, X], b[Y, X]); break
            if q: break
        f = F[q[0]]; w = np.array([q[1][0], q[1][1], 1 - q[1].sum()])
        if n in ('nip', 'acro', 'eye_o', 'eye_i', 'lidu', 'lidl', 'browm', 'browi', 'browo', 'wing', 'wingt', 'mouth', 'ear_t', 'ear_l', 'gonion', 'cheek', 'ear_ts', 'ear_ls', 'ear_b', 'ear_f', 'tragus'): o[n + '.R'] = (f, w); o[n + '.L'] = (mi[f], w)
        else: o[n] = (f, w)
    for n, (b, e) in MK.BONE.items():
        for s in ('.L', '.R'): i = np.array(sk['joints'][sk['bones'][b + s][e]]); o[n + s] = (i, np.full(len(i), 1 / len(i)))
    return o
ML = marks()
def gather(view):
    I, S, T, Q = [], [], [], []
    for k, (n, t) in enumerate(MK.MARKS[view].items()): i, w = ML[n]; I.append(i); S.append(w); T.append(np.full(len(i), k)); Q.append((t[0], t[1], t[2] if len(t) > 2 else 1.0))
    return np.concatenate(I), np.concatenate(S), np.concatenate(T), np.array(Q, float)
GA = {v: gather(v) for v in VW}
def huber(r, k): a = jnp.abs(r); return jnp.where(a < k, .5 * a * a, k * (a - .5 * k))
CURL = [i for i, n in enumerate(JN) if n[0] == 'f' and n[1] in '12345']
PW = np.full((NJ, 3), 3.0)   # how stiff each joint is against turning
for n in ('ua', 'fa', 'hand', 'th', 'sh', 'ft'):
    for s in ('.L', '.R'): PW[JI[n + s]] = .4
for n in ('spine', 'chest', 'neck', 'neck2', 'head', 'clav.L', 'clav.R'): PW[JI[n]] = 4.0
for i in CURL: PW[i] = 1.6 if JN[i][2] == '1' else 1.2
PW[JI['hips']] = 1e3; PW[JI['toe.L']] = PW[JI['toe.R']] = 6
for s in ('.L', '.R'): PW[JI['fat' + s]] = 2.0
SREF = np.log(1.85 / 1.7327)
SPLIT = lambda p: (p[:NS], p[NS:NS + 4 * NJ * 3].reshape(4, NJ, 3), p[NS + 4 * NJ * 3:NS + 4 * NJ * 3 + 32].reshape(4, 8))
def start(): return np.concatenate([np.full(NS, SREF), np.zeros(4 * NJ * 3), C0.ravel()])
CW = np.array([.05, .05, .05, .2, .2, .2, 3.0, 20.0])
TOPV = int(np.argmax(V0[:NV, 1])); BOTV = np.unique(F)[np.argsort(V0[np.unique(F)][:, 1])[:40]]
def base_loss(p, D, con):
    ls, th, cs = SPLIT(p); E = 0.
    A, Q = rest(ls)
    for k, v in enumerate(VW):
        I, S, T, q = GA[v]; ci, cb, ct, cn, cw = con[k]
        G, Tj = pose(th[k], Q)
        def put(ix):
            wx = WJJ[ix]; ws = WSJ[ix]
            # shaped, then posed: with the same shares
            Y = jnp.einsum('vj,vjk->vk', ws, jnp.einsum('jkl,vjl->vjk', A, V0J[ix][:, None] - P0[None]) + Q[None]) + (D[ix] * (ix < NV)[:, None] if D is not None else 0.)
            return jnp.einsum('vj,vjk->vk', wx, jnp.einsum('jkl,vjl->vjk', G, Y[:, None] - Q[None]) + Tj[None])
        P = jax.ops.segment_sum(put(I) * S[:, None], T, len(q)); r = project(cs[k], P) - q[:, :2]
        E += jnp.sum(q[:, 2:3] * huber(r / 4.0, 6.0)) / 4
        if ci.shape[0]:
            X = (put(ci.reshape(-1)).reshape(-1, 3, 3) * cb[:, :, None]).sum(1); r = jnp.sum((project(cs[k], X) - ct) * cn, 1); E += jnp.sum(cw * huber(r / 3.0, 8.0)) * .04
        E += jnp.sum(PW * th[k] ** 2) * 1.2 + jnp.sum(CW * (cs[k] - C0[k]) ** 2) * 4
    E += jnp.sum((ls - SREF) ** 2) * 60
    X = V0J[jnp.array([TOPV, *BOTV])]; Y = jnp.einsum('vj,vjk->vk', WSJ[jnp.array([TOPV, *BOTV])], jnp.einsum('jkl,vjl->vjk', A, X[:, None] - P0[None]) + Q[None]); E += ((Y[0, 1] - Y[1:, 1].mean() - 1.85) * 200) ** 2
    # his two sides much alike in how they are turned
    return E
V0J = jnp.array(V0); WJJ = jnp.array(WJ); WSJ = jnp.array(WS)
def full(p, k, D=None):
    ls, th, cs = SPLIT(p); X, Q = shaped(jnp.array(ls), V0J, WSJ)
    if D is not None: X = X.at[:NV].add(D)
    G, T = pose(jnp.array(th[k]), Q); return np.asarray(posed(X, WJJ, G, T, Q)), cs[k]
NOCON = (np.zeros((0, 3), int), np.zeros((0, 3)), np.zeros((0, 2)), np.zeros((0, 2)), np.zeros(0))
def overlay(p, D=None, name='fit', s=.5):
    o = []
    for k, v in enumerate(VW):
        X, c = full(p, k, D); im = cv2.imread(REF + '%d.jpg' % v); q, mk, _, _ = R.shade(X[:NV], F, cam(c), 1500, 2000, amb=.35); a = im.copy(); a[mk] = (im[mk] * .5 + q[mk] * .5).astype(np.uint8); e = cv2.morphologyEx(mk.astype(np.uint8), cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)) > 0; a[e] = (0, 255, 0)
        I, S, T, Q = GA[v]; P = np.zeros((len(Q), 3)); np.add.at(P, T, X[I] * S[:, None]); P = cam(c)(P)
        for (x, y, w), z in zip(Q, P): cv2.line(a, (int(x), int(y)), (int(z[0]), int(z[1])), (0, 0, 255), 2); cv2.circle(a, (int(x), int(y)), 4, (255, 255, 0), -1)
        o.append(cv2.resize(a, None, fx=s, fy=s, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + name + '.jpg', np.hstack(o), [1, 88])
def solve(p, con, it=150, say=''):
    f = jax.jit(jax.value_and_grad(lambda q, c: base_loss(q, None, c))); t = time.time(); con = [tuple(jnp.array(a) for a in c) for c in con]
    r = minimize(lambda q: tuple(np.asarray(a, float) for a in f(jnp.array(q), con)), p, jac=True, method='L-BFGS-B', options={'maxiter': it, 'maxcor': 30}); print(say, 'loss %.1f after %d, %.0f s' % (r.fun, r.nit, time.time() - t), flush=True); return r.x
# ---- his outline in each picture: every point of the model's own outline to the picture's nearest that faces the same way
MASK = {v: (cv2.imread(W + 'mask%d.png' % v, 0) > 127).astype(np.uint8) for v in VW}
NC = 700
def edge(mk):
    """-> (points along the outline, the way out at each)"""
    c, _ = cv2.findContours(mk.astype(np.uint8), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE); P, N = [], []
    for q in c:
        if len(q) < 60: continue
        q = q[:, 0].astype(float); k = 6; t = np.roll(q, -k, 0) - np.roll(q, k, 0); n = np.c_[t[:, 1], -t[:, 0]]; n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9); P.append(q); N.append(n)
    P, N = np.concatenate(P), np.concatenate(N); g = cv2.GaussianBlur(mk.astype(np.float32), (0, 0), 3); a = np.clip((P + N * 4).astype(int), 0, [mk.shape[1] - 1, mk.shape[0] - 1]); b = np.clip((P - N * 4).astype(int), 0, [mk.shape[1] - 1, mk.shape[0] - 1]); s = np.where(g[a[:, 1], a[:, 0]] > g[b[:, 1], b[:, 0]], -1.0, 1.0); return P, N * s[:, None]
from scipy.spatial import cKDTree
EDGE = {v: edge(MASK[v]) for v in VW}; TREE = {v: cKDTree(np.c_[EDGE[v][0], EDGE[v][1] * 45]) for v in VW}
def contour(p, D=None, far=60, n=NC, seed=0):
    o = []; bad = []
    for k, v in enumerate(VW):
        X, c = full(p, k, D); P = cam(c)(X[:NV]); tid, zb, bc = R.raster(P, F, 1500, 2000); mk = tid >= 0; q, nn = edge(mk); rg = np.random.default_rng(seed + v); sel = rg.permutation(len(q))[:n * 2]; q, nn = q[sel], nn[sel]
        d, j = TREE[v].query(np.c_[q, nn * 45]); t = EDGE[v][0][j]; tn = EDGE[v][1][j]; ok = (np.linalg.norm(t - q, axis=1) < far) & ((tn * nn).sum(1) > .5) & (q[:, 0] > 3) & (q[:, 0] < 1496) & (q[:, 1] > 3) & (q[:, 1] < 1996)
        # (the triangle under each point of the outline, or its neighbour just inside)
        xy = np.clip((q - nn * .6).round().astype(int), 0, [1499, 1999]); ti = tid[xy[:, 1], xy[:, 0]]; ok &= ti >= 0; ti = np.where(ti < 0, 0, ti); b = bc[xy[:, 1], xy[:, 0]]; b = np.c_[b, 1 - b.sum(1)]; bad.append(np.abs(((t - q) * tn).sum(1))[ok].mean())
        i = np.flatnonzero(ok)[:n]; w = np.zeros(n); w[:len(i)] = 1; pad = np.r_[i, np.zeros(n - len(i), int)].astype(int); o.append((F[ti[pad]], b[pad], t[pad], tn[pad], w))
    print('outline off by', np.round(bad, 1), 'px'); return o

if __name__ == '__main__':
    if len(sys.argv) < 2 or sys.argv[1] == '1':
        p = np.load(W + 'fit_p2.npy') if os.path.exists(W + 'fit_p2.npy') else solve(start(), [NOCON] * 4, 200, 'marks')
        for r in range(4):
            p = solve(p, contour(p, far=(60, 45, 35, 30)[r], seed=r), 45, 'round %d' % r); np.save(W + 'fit_p2.npy', p)
        ls, th, cs = SPLIT(p); k = 0
        for n, js, c in SC: print(n, np.round(np.exp(ls[k:k + c]), 3), end=' '); k += c
        print(); print(np.round(cs, 2)); contour(p); overlay(p, name='fit2')
