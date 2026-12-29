"""How his flesh goes when he moves. The body is filled with a web of points, each keeping its place among its neighbours as
   stiffly as may be (Sorkine and Alexa's way, on Zhou and others' web that fills the volume), the points at the bones carried
   along, and so solved for a row of poses, a step at a time from rest. From these: each point's shares of the bones (the best
   four for all the poses at once), and what is still missing after that, as a few shifts for each shoulder and each hip, mixed
   by where the limb points, and for each elbow and each knee, by how far it is bent (both in game.py). -> w/flex.pkl"""
import os, numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, pickle, time, sys, numba as nb, concurrent.futures as cf, multiprocessing as mp
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
import fit as T, ras as R, dense as DN
from place import W
JI, JN, PAR, unit = T.JI, T.JN, T.PAR, DN.unit
# ---- the bones between two: how much of the child's swing and of its turn about itself each takes
HELP = {'ua': [(.5, 0.), (1., 0.), (1., .5)], 'th': [(.5, 0.), (1., .15), (1., .55)], 'fa': [(1 / 3, 1 / 3), (2 / 3, 2 / 3)], 'sh': [(1 / 3, 1 / 3), (2 / 3, 2 / 3)]}
PAIRS = [('clav', 'ua'), ('ua', 'fa'), ('hips', 'th'), ('th', 'sh')]
NAMES = list(JN) + ['jaw', 'eye.L', 'eye.R']; PARENT = [int(p) for p in PAR] + [JI['head']] * 3; BETW = []
for s_ in 'LR':
    for a_, b_ in PAIRS:
        for i_, (sw, tw) in enumerate(HELP[b_]): BETW.append((len(NAMES), NAMES.index(a_ if a_ == 'hips' else a_ + '.' + s_), NAMES.index(b_ + '.' + s_), sw, tw)); NAMES.append('%s%d.%s' % (b_, i_ + 1, s_)); PARENT.append(BETW[-1][1])
NB = len(NAMES)
def axis(Q, c): k = {'ua': 'fa', 'fa': 'hand', 'th': 'sh', 'sh': 'ft'}; n = NAMES[c]; return unit((Q[JI[k[n[:2]] + n[2:]]] - Q[c])[None])[0]
def split(r, a):
    """a turn as a swing after a turn about a"""
    q = r.as_quat(); q = q * (1 if q[3] >= 0 else -1); v = a * (q[:3] @ a); n = np.hypot(np.linalg.norm(v), q[3]); t = Ro.from_quat(np.r_[v, q[3]] / n) if n > 1e-6 else Ro.identity(); return r * t.inv(), t
def bones(Q, L):
    """where each bone is, and how it is turned from rest, for the turns L {bone: Rotation} from the parents"""
    G = [None] * NB; P = np.zeros((NB, 3))
    for j in range(54): p = int(PAR[j]); l = L.get(JN[j], Ro.identity()); G[j] = l if p < 0 else G[p] * l; P[j] = Q[j] if p < 0 else P[p] + G[p].apply(Q[j] - Q[p])
    for j in range(54, 57): G[j] = G[JI['head']]; P[j] = P[JI['head']]
    for i, p, c, sw, tw in BETW: s, t = split(G[p].inv() * G[c], axis(Q, c)); G[i] = G[p] * Ro.from_rotvec(s.as_rotvec() * sw) * Ro.from_rotvec(t.as_rotvec() * tw); P[i] = P[c]
    return P, np.stack([g.as_matrix() for g in G])
def rest(Q): return np.r_[Q, [Q[JI['head']]] * 3, [Q[c] for _, _, c, _, _ in BETW]]
# ---- the poses: where the upper arm points (his left; x out, y up, z forward) and its turn about itself, the elbow, the thigh, its turn, the knee
D = np.deg2rad
# ---- whose body it is: the measures below are his (metres); another's (flesh.py) are put in their place
SIZE = dict(pelvis=(1.115, .12), armpit=(.185, 1.365, .045), hollow=(.075, .085, .10), pressed=((.055, .85, .45), (.030, .85, .5)), upper=(1.25, .08), arm=.24, leg=.20, reach=(.30, .34), edge=.09, near=(.2, .1, .22, .12))
ARM = [((.25, -.72, .66), 0, 20), ((.12, -.05, .99), 0, 60), ((.10, .68, .72), 0, 10), ((.08, .97, .22), 0, 30), ((.76, -.64, .05), 0, 90), ((.99, .0, .10), 0, 10), ((.72, .69, .08), 0, 120), ((.22, -.80, -.56), 0, 45), ((-.52, -.25, .82), 0, 100), ((.70, .02, .71), 0, 135), ((.80, -.05, -.60), 0, 30), ((.12, -.05, .99), 60, 90), ((.99, .0, .10), 65, 60), ((.95, .1, .10), -65, 80), ((.10, .95, .25), 65, 70), ((.10, .95, .25), -65, 110), ((.2, -.97, .05), 55, 100), ((.2, -.97, .05), -55, 130),
       # (his film: the fists by the head with the elbows out, over the head, right back behind it; the roar; an arm drawn back, cocked for a blow; the way up)
       ((.94, -.17, -.28), -130, 110), ((.90, .38, .02), -112, 95), ((.25, .95, -.15), -130, 92), ((.55, -.76, -.35), -55, 60), ((.57, -.44, -.69), -48, 70), ((.50, -.42, -.76), 24, 104), ((.72, -.55, -.42), -90, 110)]
LEG = [((.06, -.72, .69), 0, 30), ((.10, -.05, .99), 0, 90), ((.12, .38, .92), 0, 130), ((.62, -.78, .05), 0, 10), ((.05, -.90, -.43), 0, 60), ((.72, -.18, .66), -50, 120), ((.10, -.10, .99), 35, 60), ((.10, -.10, .99), -35, 100), ((.45, -.55, .70), 0, 70), ((.05, -1., .05), 35, 20), ((.05, -1., .05), -35, 40), ((-.25, -.75, .62), 0, 45), ((.40, .15, .90), -30, 140), ((.30, -.85, -.30), 0, 85), ((.05, -.97, .2), 0, 110), ((.55, -.70, .40), -30, 90), ((.06, -.35, .93), 0, 50), ((.05, -.99, .1), 0, 0),
       # (a leg before the other in a turn, the foot held where it stands)
       ((-.27, -.70, .66), 60, 40), ((-.46, -.73, .51), 55, 26), ((.35, -.77, .53), 49, 67), ((.27, -.63, .73), 55, 65), ((-.27, -.86, .43), 75, 65), ((.30, -.35, .89), 45, 90), ((.60, -.72, -.35), 20, 40)]
def mir(r): q = r.as_quat(); return Ro.from_quat(q * [1, -1, -1, 1])
def swing(a, b): c = np.cross(a, b); s = np.linalg.norm(c); return Ro.from_rotvec(c / max(s, 1e-9) * np.arctan2(s, a @ b))
def clav(d, k=1.0): t = np.clip((d[1] + .35) / 1.35, 0, 1); up = t * t * (3 - 2 * t) * .70; fw = np.clip(d[2], -.6, 1) * .30 * (1 - max(d[1], 0) * .6); return Ro.from_rotvec([0, 0, up * k]) * Ro.from_rotvec([0, -fw * k, 0])   # (as GiantPose has it; his left)
def hinge(Q, a, m, w, s, knee): u = unit((Q[JI[w + s]] - Q[JI[a + s]])[None])[0]; e = Q[JI[m + s]] - Q[JI[a + s]]; p = unit((e - u * (e @ u))[None])[0]; p = unit((p + [0, 0, .6])[None])[0] if knee else p; d = unit(e[None])[0]; p = unit((p - d * (p @ d))[None])[0]; return np.cross(p, d)
def pose(Q, i, k=1.0):
    """the turns of pose i, k of the way from rest"""
    L = {}
    for s in ('.L', '.R'):
        m = np.array([1., 1, 1]) if s == '.L' else np.array([-1., 1, 1]); f = (lambda r: r) if s == '.L' else mir
        d, tw, el = ARM[i]; d = unit(np.array([d], float))[0]; c = clav(d); a0 = axis(Q, JI['ua' + s]); tgt = c.inv().apply(d); sw = swing(a0 * m, tgt); r = sw * Ro.from_rotvec(a0 * m * D(tw)); L['clav' + s] = f(Ro.from_rotvec(c.as_rotvec() * k)); L['ua' + s] = f(Ro.from_rotvec(sw.as_rotvec() * k) * Ro.from_rotvec(a0 * m * D(tw) * k)); L['fa' + s] = Ro.from_rotvec(hinge(Q, 'ua', 'fa', 'hand', s, False) * D(el) * k)
        d, tw, kn = LEG[i]; d = unit(np.array([d], float))[0]; a0 = axis(Q, JI['th' + s]); sw = swing(a0 * m, d); L['th' + s] = f(Ro.from_rotvec(sw.as_rotvec() * k) * Ro.from_rotvec(a0 * m * D(tw) * k)); L['sh' + s] = Ro.from_rotvec(hinge(Q, 'th', 'sh', 'ft', s, True) * D(kn) * k)
    return L
AL_ = .8
# ---- the web
@nb.njit(parallel=True, fastmath=True, cache=True)
def winding(P, A, B, C_):
    o = np.zeros(len(P))
    for i in nb.prange(len(P)):
        s = 0.0; px, py, pz = P[i, 0], P[i, 1], P[i, 2]
        for k in range(len(A)):
            ax, ay, az = A[k, 0] - px, A[k, 1] - py, A[k, 2] - pz; bx, by, bz = B[k, 0] - px, B[k, 1] - py, B[k, 2] - pz; cx, cy, cz = C_[k, 0] - px, C_[k, 1] - py, C_[k, 2] - pz
            la, lb, lc = np.sqrt(ax * ax + ay * ay + az * az), np.sqrt(bx * bx + by * by + bz * bz), np.sqrt(cx * cx + cy * cy + cz * cz)
            det = ax * (by * cz - bz * cy) - ay * (bx * cz - bz * cx) + az * (bx * cy - by * cx); s += np.arctan2(det, la * lb * lc + (ax * bx + ay * by + az * bz) * lc + (bx * cx + by * cy + bz * cz) * la + (cx * ax + cy * ay + cz * az) * lb)
        o[i] = s / (2 * np.pi)
    return o
def blocked(sc, a, b, eps=.0006):
    d = b - a; l = np.linalg.norm(d, axis=1); q = sc.run(a.astype(np.float32), (d / np.maximum(l, 1e-9)[:, None]).astype(np.float32), dists=np.maximum(l - eps, 1e-5).astype(np.float32), query='INTERSECT', output=1); return q['primID'] >= 0
def seg(p, a, b): d = b - a; t = np.clip(((p - a) @ d) / (d @ d), 0, 1); return np.linalg.norm(p - a - t[:, None] * d, axis=1), t
def web(X, F3, N, W54, Q, h=.0165, want=30000):
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    import game as GM
    f, e = GM.simp(np.round(X / 1e-6) * 1e-6, F3, N, [.004] * 3, want); us, iv = np.unique(f, return_inverse=True); f = iv.reshape(-1, 3); S = X[us]; w = W54[us]; g = lambda *n: sum(w[:, JI[j]] for j in n); hands = sum(w[:, j] for j, n in enumerate(JN) if n[:4] == 'hand' or (n[0] == 'f' and n[1] in '12345')); ends = g('head') + hands + g('ft.L', 'ft.R', 'toe.L', 'toe.R')
    # (only what moves: head, hands and feet hold as they are)
    keep = ends < .97; new = np.cumsum(keep) - 1; ed = np.unique(np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1), axis=0); ed = new[ed[keep[ed].all(1)]]; ns = keep.sum(); sid = us[keep]; Sk = X[sid]; Nk = N[sid]
    lo, hi = Sk.min(0) - h, Sk.max(0) + h; gr = np.stack(np.meshgrid(*[np.arange(a, b, h) for a, b in zip(lo, hi)], indexing='ij'), -1).reshape(-1, 3); gr += .22 * h * np.random.default_rng(3).uniform(-1, 1, gr.shape); d, i = cKDTree(X).query(gr, distance_upper_bound=.35, workers=4); ok = (d > .0062) & np.isfinite(d); gr, d, i = gr[ok], d[ok], i[ok]; ok = (W54[i][:, [JI['head']]].sum(1) < .9); gr, d, i = gr[ok], d[ok], i[ok]
    wn = np.abs(winding(gr, S[f[:, 0]], S[f[:, 1]], S[f[:, 2]])); ok = (wn > .5) & (wn < 1.5); I, dep, near = gr[ok], d[ok], i[ok]; sc = rs.EmbreeScene(); TriangleMesh(sc, S[f].astype(np.float32)); t = cKDTree(I); e1 = t.query_pairs(h * 1.62, output_type='ndarray'); e1 = e1[~blocked(sc, I[e1[:, 0]], I[e1[:, 1]])]
    dd, ii = t.query(Sk, k=14, distance_upper_bound=h * 2.1); a = np.repeat(np.arange(ns), 14); b = ii.ravel(); ok = np.isfinite(dd.ravel()); a, b = a[ok], b[ok]; ok = ~blocked(sc, I[b], Sk[a] - Nk[a] * .0004, .0002); e2 = np.c_[a[ok], b[ok] + ns]; V = np.r_[Sk, I]; E = np.r_[ed, e2, e1 + ns]
    # what hangs together with nothing is let go
    nc, lab = sp.csgraph.connected_components(sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (len(V),) * 2), directed=False); big = np.bincount(lab) > 200; kv = big[lab]; print('web: %d on the skin, %d within, %d threads; let go %d' % (ns, len(I), len(E), (~kv).sum()), flush=True); wi = W54[near]
    return dict(V=V, E=E, ns=ns, sid=sid, dep=np.r_[np.zeros(ns), dep], W=np.r_[W54[sid], wi], keep=kv, f=new[f[keep[f].all(1)]])
def holds(w, Q):
    """which of the web's points a bone carries: (bone, how firmly)"""
    V, dep, W54 = w['V'], w['dep'], w['W']; n = len(V); k = np.zeros(n); b = np.zeros(n, int); q = lambda s: Q[JI[s]]
    def put(m, bone, f): m = m & (f > k); k[m] = f; b[m] = JI[bone]
    top = np.argmax(W54, 1); ends = [j for j, m in enumerate(JN) if m in ('head', 'neck2') or m[:4] == 'hand' or m[:2] == 'ft' or m[:3] == 'toe' or (m[0] == 'f' and m[1] in '12345')]
    for j in ends: m = W54[:, j] > .9; put(m, JN[j], 1.0)
    for j in ('hips', 'spine', 'chest', 'neck'):   # (the ribs, the spine, the pelvis: what lies deep in the trunk, away from the joints)
        m = (W54[:, [JI[x] for x in ('hips', 'spine', 'chest', 'neck')]].sum(1) > .55) & (dep > .019)
        for s in ('.L', '.R'): m &= (np.linalg.norm(V - q('ua' + s), axis=1) > .105) & (np.linalg.norm(V - q('th' + s), axis=1) > .075)
        put(m & (top == JI[j]), j, .35)
    out = {}
    for s in ('.L', '.R'):
        sd = 1 if s == '.L' else -1
        for a, c, bone, r, t0, t1 in (('ua', 'fa', 'ua', .020, .0, .97), ('ua', 'fa', 'ua', .040, .10, .55), ('fa', 'hand', 'fa', .017, .06, .55), ('fa', 'hand', 'fat', .017, .55, 1.), ('th', 'sh', 'th', .026, .0, .97), ('sh', 'ft', 'sh', .020, .05, 1.)):
            d, t = seg(V, q(a + s), q(c + s)); put((d < r) & (t >= t0) & (t <= t1), bone + s, 1.0)
        d, t = seg(V, q('clav' + s) + [0, .012, .0], q('ua' + s) + [-.034 * sd, .024, 0]); put((d < .014) & (t > .12), 'clav' + s, .8)   # the collarbone, to the shoulder's roof
        # the shoulder blade: a plate on the ribs behind
        o = q('ua' + s); A, B, C_ = o + [-.012 * sd, .012, -.018], np.array([o[0] * .42, o[1] + .035, o[2] - .075]), np.array([o[0] * .52, o[1] - .125, o[2] - .085]); u, v = B - A, C_ - A; nn = np.cross(u, v); nn /= np.linalg.norm(nn); d = np.abs((V - A) @ nn); M = np.linalg.pinv(np.c_[u, v]); st = (V - A) @ M.T; m = (st[:, 0] > 0) & (st[:, 1] > 0) & (st.sum(1) < 1) & (d < .012) & (dep > .008); put(m, 'clav' + s, .30); out[s] = m.sum()
    return b, k, out
@nb.njit(parallel=True, fastmath=True, cache=True)
def turns(ptr, nbr, wt, X, Y, q, it, sc, al, lo, hi):
    """each point's own turn: the one that best takes its neighbours from where they lay to where they are; and how much it is drawn together or out (al: how readily)"""
    for i in nb.prange(len(X)):
        A = np.zeros((3, 3))
        for k in range(ptr[i], ptr[i + 1]):
            j = nbr[k]; w = wt[k]
            for a in range(3):
                for b in range(3): A[a, b] += w * (Y[i, a] - Y[j, a]) * (X[i, b] - X[j, b])
        x, y, z, s = q[i]
        for _ in range(it):
            r = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * s), 2 * (x * z + y * s)], [2 * (x * y + z * s), 1 - 2 * (x * x + z * z), 2 * (y * z - x * s)], [2 * (x * z - y * s), 2 * (y * z + x * s), 1 - 2 * (x * x + y * y)]])
            ox = oy = oz = dn = 0.0
            for c in range(3): ox += r[1, c] * A[2, c] - r[2, c] * A[1, c]; oy += r[2, c] * A[0, c] - r[0, c] * A[2, c]; oz += r[0, c] * A[1, c] - r[1, c] * A[0, c]; dn += r[0, c] * A[0, c] + r[1, c] * A[1, c] + r[2, c] * A[2, c]
            dn = abs(dn) + 1e-12; ox /= dn; oy /= dn; oz /= dn; l = np.sqrt(ox * ox + oy * oy + oz * oz)
            if l < 1e-7: break
            sn, cs = np.sin(l / 2) / l, np.cos(l / 2); ax, ay, az = ox * sn, oy * sn, oz * sn; x, y, z, s = cs * x + ax * s + ay * z - az * y, cs * y - ax * z + ay * s + az * x, cs * z + ax * y - ay * x + az * s, cs * s - ax * x - ay * y - az * z; m = 1 / np.sqrt(x * x + y * y + z * z + s * s); x *= m; y *= m; z *= m; s *= m
        q[i, 0], q[i, 1], q[i, 2], q[i, 3] = x, y, z, s; r = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * s), 2 * (x * z + y * s)], [2 * (x * y + z * s), 1 - 2 * (x * x + z * z), 2 * (y * z - x * s)], [2 * (x * z - y * s), 2 * (y * z + x * s), 1 - 2 * (x * x + y * y)]]); u = 0.0; v = 1e-12
        for a in range(3):
            for b in range(3): u += r[a, b] * A[a, b]
        for k in range(ptr[i], ptr[i + 1]):
            j = nbr[k]
            for a in range(3): v += wt[k] * (X[i, a] - X[j, a]) ** 2
        g = 1 + al * (u / v - 1); sc[i] = min(max(g, lo), hi)
@nb.njit(parallel=True, fastmath=True, cache=True)
def side(ptr, nbr, wt, X, q, sc):
    n = len(X); M = np.zeros((n, 3, 3)); o = np.zeros((n, 3))
    for i in nb.prange(n): x, y, z, s = q[i]; M[i] = sc[i] * np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * s), 2 * (x * z + y * s)], [2 * (x * y + z * s), 1 - 2 * (x * x + z * z), 2 * (y * z - x * s)], [2 * (x * z - y * s), 2 * (y * z + x * s), 1 - 2 * (x * x + y * y)]])
    for i in nb.prange(n):
        for k in range(ptr[i], ptr[i + 1]):
            j = nbr[k]; w = wt[k] * .5
            for a in range(3):
                for b in range(3): o[i, a] += w * (M[i, a, b] + M[j, a, b]) * (X[i, b] - X[j, b])
    return o
def solve(a):
    i, steps, its, last = a; nb.set_num_threads(1); Z = pickle.load(open(W + 'web.pkl', 'rb')); X, E, Q, b, k = Z['V'], Z['E'], Z['Q'], Z['b'], Z['k']; n = len(X); t0 = time.time()
    l = np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1); w = np.clip(.0165 / l, .5, 2.5); w[(E < Z['ns']).all(1)] *= .6; A = sp.coo_matrix((np.r_[w, w], (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), (n, n)).tocsr(); A.sort_indices(); dg = np.asarray(A.sum(1)).ravel(); kk = k * 60; lu = sl.splu((sp.diags(dg + kk + 1e-6) - A).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True)); RQ = rest(Q); Y = X.copy(); q = np.tile([0., 0, 0, 1], (n, 1)); ptr, nbr, wt = A.indptr, A.indices, A.data; mv = 0; sc = np.ones(n)
    for s in range(1, steps + 1):
        P, G = bones(Q, pose(Q, i, s / steps)); H = np.einsum('nab,nb->na', G[b], X - RQ[b]) + P[b]
        for r in range(its if s < steps else last):
            turns(ptr, nbr, wt, X, Y, q, 4, sc, AL_, .45, 1.3); o = Y; Y = lu.solve(side(ptr, nbr, wt, X, q, sc) + kk[:, None] * H + 1e-6 * Y); mv = np.abs(Y - o).max()
            if mv < 2e-5: break
    return i, Y, '%d: %.0f s, still moving %.2f mm, bones off by %.1f mm' % (i, time.time() - t0, mv * 1e3, np.linalg.norm((Y - H)[k > .5], axis=1).max() * 1e3)
def joints(Q, X):
    """the joints put where they are in a man of flesh: the head of the arm 5 cm under the skin outside and above, the hip's by the middle, the others in the middle of what is about them"""
    Q = Q.copy()
    for s in ('.L', '.R'):
        k = 1 if s == '.L' else -1; m = (np.abs(X[:, 0] * k - .222) < .012) & (np.abs(X[:, 1] - 1.483) < .012); z = X[m, 2]; Q[JI['ua' + s]] = [.222 * k, 1.483, (z.min() + z.max()) / 2 + .002]; Q[JI['th' + s]] = [.101 * k, .975, .018]
        for n, d in (('fa', (-.006, 0, .008)), ('hand', (.002, -.003, -.010)), ('sh', (-.010, 0, .0)), ('ft', (.005, 0, .003))): Q[JI[n + s]] += np.array(d) * [k, 1, 1]
        e, w = Q[JI['fa' + s]], Q[JI['hand' + s]]; Q[JI['fat' + s]] = e + (w - e) * .5
    return Q
def body():
    """him at rest as game.py has him: points, triangles, shares, joints"""
    L = pickle.load(open(W + 'carve2.pkl', 'rb')); h = pickle.load(open(W + 'head.pkl', 'rb')); X = h['X'].astype(float); W54 = np.clip(h['W'], 0, None); W54 /= W54.sum(1, keepdims=True); y0 = X[:, 1].min(); X = X - [0, y0, 0]; return X, h['F'], W54, joints(L['T'] - [0, y0, 0], X), h
def smooth(w, Y):
    """where his skin is pressed together into a fold, the fold drawn flat: the muscle under it is short and round there"""
    ns, F = w['ns'], w['f']; X, Y = w['V'][:ns], Y[:ns].copy(); E = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); A, dg = DN.graph(E, ns); hl = np.bincount(E.ravel(), np.repeat(np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1), 2), ns) / dg; hl = np.maximum(hl, 1e-4)
    def area(P): a = np.linalg.norm(np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]), axis=1); return np.bincount(F.ravel(), np.repeat(a, 3), ns)
    for r, lo, hi in SIZE['pressed']:
        a = DN.heat(np.c_[area(Y), area(X)], A, dg, np.clip((.012 / hl) ** 2 / 2, .1, 60)); m = np.clip((lo - a[:, 0] / np.maximum(a[:, 1], 1e-12)) / (lo - hi), 0, 1); m = np.clip(DN.heat(m[:, None], A, dg, np.clip((.022 / hl) ** 2 / 2, .1, 60))[:, 0] * 1.35, 0, 1); up = np.clip((X[:, 1] - SIZE['upper'][0]) / SIZE['upper'][1], 0, 1) * .75 + .25; Y = DN.heat(Y, A, dg, 1e-3 + np.clip((r * up * m * m * (3 - 2 * m) / hl) ** 2 / 2, 0, 3000))
    for s in ('.L', '.R'):   # the hollow under the arm, where front and back of it meet: a fold too sharp for so coarse a web
        k = 1 if s == '.L' else -1; c = np.array(SIZE['armpit']) * [k, 1, 1]; q = np.clip(1.5 - np.linalg.norm((X - c) / SIZE['hollow'], axis=1), 0, 1); q = q * q * (3 - 2 * q); Y = DN.heat(Y, A, dg, 1e-3 + np.clip((.020 * q / hl) ** 2 / 2, 0, 400))
    return Y, m
# ---- from the solved poses: the shares, and what they cannot do
def prior(W54):
    """the shares as the fitted man had them, spread over the bones between"""
    n = len(W54); w = np.zeros((n, NB)); w[:, :54] = W54; anc = lambda k: [] if k < 0 else [k] + anc(int(PAR[k])); by = {}
    for q in BETW: by.setdefault((q[1], q[2]), []).append(q[0])
    for (p, c), hs in by.items():
        D = np.array([b < 54 and c in anc(b) for b in range(NB)]); own = np.isin(np.arange(NB), hs); d = w[:, D].sum(1); u = w[:, ~D].sum(1); m = (d > 1e-4) & (u > 1e-4); K_ = len(hs) + 1; x = K_ * np.clip(d[m] / (d[m] + u[m]), 0, 1); a = w[m]; a[:, ~D] *= (np.clip(1 - x, 0, 1) / u[m])[:, None]; a[:, D] *= (np.clip(x - K_ + 1, 0, 1) / d[m])[:, None]
        for i, h in enumerate(hs): a[:, h] = np.clip(1 - np.abs(x - 1 - i), 0, 1)
        w[m] = a
    return w
def moves(Q, i): P, G = bones(Q, pose(Q, i)); RQ = rest(Q); return np.concatenate([G, (P - np.einsum('bij,bj->bi', G, RQ))[:, :, None]], 2)   # (3 by 4: from rest)
GROUP = {s: ['clav' + s, 'ua1' + s, 'ua2' + s, 'ua3' + s, 'ua' + s, 'fa1' + s, 'fa2' + s, 'fa' + s, 'fat' + s, 'hand' + s] for s in ('.L', '.R')}; LGROUP = {s: ['th1' + s, 'th2' + s, 'th3' + s, 'th' + s, 'sh1' + s, 'sh2' + s, 'sh' + s, 'ft' + s] for s in ('.L', '.R')}; TRUNK = ['hips', 'spine', 'chest', 'neck', 'neck2', 'head']
def where(Q, i, s, limb):
    """how the limb lies in pose i: which way it points, seen from the trunk, and its turn about itself"""
    P, G = bones(Q, pose(Q, i)); c = NAMES.index(limb + s); p = PARENT[c]; a = axis(Q, c); t = NAMES.index('chest' if limb == 'ua' else 'hips'); u = G[t].T @ G[c] @ a; _, tw = split(Ro.from_matrix(G[p].T @ G[c]), a); return np.r_[u, tw.as_rotvec() @ a]
def best4(w):
    """the four most; what the fifth has taken off each, so that none comes or goes at once from one point to the next"""
    t = np.argsort(-w, 1); v = np.take_along_axis(w, t, 1); q = np.maximum(v[:, :4] - v[:, 4:5], 0); q[:, 0] += 1e-9; o = np.zeros_like(w); np.put_along_axis(o, t[:, :4], q, 1); return o / o.sum(1, keepdims=True)
FING = ['f%d%d' % (i, j) for i in range(1, 6) for j in range(1, 4)]; CROSS = (('fa1', 'fa2', ['fa', 'fat', 'hand'] + FING), ('sh1', 'sh2', ['sh', 'ft', 'toe']))
def chained(w):
    """across an elbow and a knee a point follows the two neighbours in the row of bones there that give it its share of the bend (a share of the first and one of the last draw it in as the joint closes, and lean it wrong)"""
    w = w.copy(); ix = NAMES.index
    for s in ('.L', '.R'):
        for a, b, full in CROSS:
            A, B, L = ix(a + s), ix(b + s), [ix(q + s) for q in full]; O_ = [i for i in range(NB) if i not in [A, B] + L]; f = w[:, L].sum(1); low = w[:, A] + w[:, B] + f; t = 3 * (w[:, A] / 3 + w[:, B] * 2 / 3 + f); m = np.flatnonzero((low > 1e-4) & (t < 2.9997))
            t, up, f = t[m], 1 - low[m], f[m]; w[np.ix_(m, O_)] *= (np.clip(1 - t, 0, 1) / np.maximum(up, 1e-9))[:, None]; w[np.ix_(m, L)] *= (np.clip(t - 2, 0, 1) / np.maximum(f, 1e-9))[:, None]; w[m, A] = np.clip(1 - np.abs(t - 1), 0, 1); w[m, B] = np.clip(1 - np.abs(t - 2), 0, 1)
    return w / w.sum(1, keepdims=True)
BEND = 2.4; NJ = 3
def bent_by(a):
    """how much of each of an elbow's or a knee's three shifts when it is bent by a (radians): as the game has it (GiantPose.flex)"""
    x = np.maximum(np.asarray(a, float), 0)[:, None] / BEND; return np.concatenate([x ** (i + 1) for i in range(NJ)], 1)
@nb.njit(parallel=True, fastmath=True, cache=True)
def settle(D, cand, w, W0, ptr, nbr, near, r0, sweeps):
    """every point's shares at once: right in all the poses, never below nothing, near what they were (r0), and like its neighbours' (near)"""
    n, K_ = cand.shape; H = np.zeros((n, K_, K_)); m = D.shape[2]
    for i in nb.prange(n):
        for a in range(K_):
            if cand[i, a] < 0: continue
            for b in range(K_):
                if cand[i, b] < 0: continue
                s = 0.0
                for q in range(m): s += D[i, a, q] * D[i, b, q]
                H[i, a, b] = s + .2 + (r0 + near if a == b else 0.0)
    for sw in range(sweeps):
        old = w.copy()
        for i in nb.prange(n):
            g = np.zeros(K_); c = 1.0 / (ptr[i + 1] - ptr[i])
            for a in range(K_):
                b = cand[i, a]
                if b < 0: continue
                s = 0.0
                for k in range(ptr[i], ptr[i + 1]): s += old[nbr[k], b]
                g[a] = .2 + r0 * W0[i, b] + near * s * c
            x = np.zeros(K_)
            for a in range(K_):
                if cand[i, a] >= 0: x[a] = old[i, cand[i, a]]
            for it in range(12):
                for a in range(K_):
                    if cand[i, a] < 0: continue
                    s = g[a]
                    for b in range(K_):
                        if b != a: s -= H[i, a, b] * x[b]
                    x[a] = max(s / H[i, a, a], 0.0)
            t = x.sum() + 1e-12; w[i] = 0
            for a in range(K_):
                if cand[i, a] >= 0: w[i, cand[i, a]] = x[a] / t
    return w
def shares(w, Ys, Ms, A, near=.05, r0=.0010, sweeps=240):
    X, P0 = w['V'][:w['ns']], prior(w['W'][:w['ns']]); Q = w['Q']; n = len(X); H = np.c_[X, np.ones(n)]; NP = len(Ys); cand = -np.ones((n, 16), int); ix = lambda g: [NAMES.index(q) for q in g]; rows = [[] for _ in range(n)]
    # (in none of the poses does the trunk bend: its bones are one here, else they cannot be told apart and the groin may come to hang on the head; whose of them it is, is said afterwards)
    tr = ix(TRUNK); T0 = tr[0]; W0 = P0.copy(); own = P0[:, tr]; W0[:, tr] = 0; W0[:, T0] = own.sum(1)
    for i in range(n): rows[i] = [T0]
    for s in ('.L', '.R'):
        for on, limb, knee, up, mid, low in ((ARMS[s], 'ua', 'fa', ['clav' + s, 'ua1' + s], ['ua2' + s, 'ua3' + s, 'ua' + s], ['fa1' + s, 'fa2' + s, 'fa' + s, 'fat' + s, 'hand' + s]), (LEGS[s], 'th', 'sh', ['th1' + s], ['th2' + s, 'th3' + s, 'th' + s], ['sh1' + s, 'sh2' + s, 'sh' + s, 'ft' + s])):
            d, t = seg(X, Q[JI[limb + s]], Q[JI[knee + s]]); inn = W0[:, ix(up + mid + low)].sum(1)
            for i in np.flatnonzero(on):
                far = t[i] > .62 and inn[i] > .5; rows[i] = ([] if far else rows[i] + ix(up)) + ix(mid) + (ix(low) if t[i] > .5 and inn[i] > .5 else [])   # (no trunk in an elbow, no forearm in a shoulder)
    for i in range(n): r = list(dict.fromkeys(rows[i])); r = sorted(r, key=lambda b: -W0[i, b])[:16] if len(r) > 16 else r; cand[i, :len(r)] = r
    T_ = np.einsum('pbij,nj->nbpi', Ms, H).reshape(n, NB, NP * 3); Yn = np.stack(Ys, 1).reshape(n, 1, -1); D = np.take_along_axis(T_, np.maximum(cand, 0)[:, :, None], 1) - Yn; x = np.zeros_like(W0); np.put_along_axis(x, np.maximum(cand, 0), np.where(cand >= 0, np.take_along_axis(W0, np.maximum(cand, 0), 1), 0), 1); x /= np.maximum(x.sum(1, keepdims=True), 1e-9); A = A.tocsr(); x = settle(D, cand, x, W0, A.indptr, A.indices, near, r0, sweeps)
    # his trunk's part of each point shared out among the trunk's bones as it was about there (carried on smoothly to where it had none), two of them at most;
    # what lies about the pelvis goes with the pelvis (MakeHuman's lowest bone of the spine, which begins right there, had most of it: bending his back pushed his groin along)
    own = own.copy(); low = np.clip((SIZE['pelvis'][0] - X[:, 1]) / SIZE['pelvis'][1], 0, 1); low = low * low * (3 - 2 * low); own[:, 0] += low * own[:, 1:].sum(1); own[:, 1:] *= (1 - low)[:, None]; k = sp.diags(own.sum(1) + 1e-7) + .02 * (sp.diags(np.asarray(A.sum(1)).ravel()) - A); d = np.clip(sl.splu(k.tocsc()).solve(own), 0, None); d /= d.sum(1, keepdims=True); d = np.maximum(d - np.sort(d, 1)[:, -3:-2], 0); d /= d.sum(1, keepdims=True); x[:, tr] = x[:, [T0]] * d; return x, P0
def fit():
    global ARMS, LEGS
    t0 = time.time(); w = pickle.load(open(W + 'web.pkl', 'rb')); Q, ns = w['Q'], w['ns']; X = w['V'][:ns]; ids = [i for i in range(len(ARM)) if os.path.exists(W + 'pose_%d.npy' % i)]; Ys = [smooth(w, np.load(W + 'pose_%d.npy' % i))[0] for i in ids]; Ms = np.stack([moves(Q, i) for i in ids]); W0 = prior(w['W'][:ns]); F = w['f']; E = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); A, dg = DN.graph(E, ns); hl = np.bincount(E.ravel(), np.repeat(np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1), 2), ns) / dg; hl = np.maximum(hl, 1e-4)   # (a point by itself at the edge of what moves)
    g = lambda G: W0[:, [NAMES.index(q) for q in G]].sum(1); ARMS = {s: (g(GROUP[s]) > .02) | ((np.linalg.norm(X - Q[JI['ua' + s]], axis=1) < SIZE['arm']) & (g(LGROUP[s]) < .01)) for s in GROUP}; LEGS = {s: (g(LGROUP[s]) > .02) | (np.linalg.norm(X - Q[JI['th' + s]], axis=1) < SIZE['leg']) for s in LGROUP}
    ends = w['W'][:ns][:, [JI[j] for j in JN if j in ('head', 'neck2') or j[:4] == 'hand' or j[:2] == 'ft' or j[:3] == 'toe' or (j[0] == 'f' and j[1] in '12345')]].sum(1)
    w1, W0 = shares(w, Ys, Ms, A); w1 = best4(DN.heat(w1, A, dg, np.clip((.008 / hl) ** 2 / 2, .02, 6)).clip(0)); k = np.clip((.95 - ends) / .25, 0, 1)[:, None]; w1 = best4(w1 * k + W0 * (1 - k)); print('shares %.0f s' % (time.time() - t0), flush=True)
    H = np.c_[X, np.ones(ns)]; err = lambda q: np.stack([np.linalg.norm(np.einsum('nb,bij,nj->ni', q, M, H) - Y, axis=1) for M, Y in zip(Ms, Ys)]) * 1e3; e0, e1 = err(best4(W0)), err(w1); rg = lambda q: ' '.join('%s %.1f/%.0f' % (nm, q[:, m].mean(), np.percentile(q[:, m], 99)) for nm, m in (('shoulder', np.linalg.norm(X - Q[JI['ua.L']], axis=1) < .2), ('elbow', np.linalg.norm(X - Q[JI['fa.L']], axis=1) < .1), ('hip', np.linalg.norm(X - Q[JI['th.L']], axis=1) < .22), ('knee', np.linalg.norm(X - Q[JI['sh.L']], axis=1) < .12))); print('before', rg(e0), '| now', rg(e1)); print('off, mm: as it was mean %.1f, worst of 99%% %.0f; now mean %.1f, %.0f' % (e0.mean(), np.percentile(e0, 99), e1.mean(), np.percentile(e1, 99)))
    inv = []
    for M, Y in zip(Ms, Ys): B = np.einsum('nb,bij->nij', w1, M); inv.append(np.linalg.solve(B[:, :, :3] + 1e-4 * np.eye(3), (Y - B[:, :, 3])[:, :, None])[:, :, 0] - X)
    C = np.stack(inv); out = dict(Ys=np.stack(Ys), Ms=Ms, ids=ids, W=w1, W0=W0, sid=w['sid'], X=X, F=F, off=C, Q=Q, reg={})
    for limb, knee, R_ in (('ua', 'fa', SIZE['reach'][0]), ('th', 'sh', SIZE['reach'][1])):
        for s in ('.L', '.R'):
            a, b = Q[JI[limb + s]], Q[JI[knee + s]]; d, t = seg(X, a, b); own = g(GROUP[s] if limb == 'ua' else LGROUP[s]); o = np.linalg.norm(X - a, axis=1); m = np.clip((R_ - o) / SIZE['edge'], 0, 1); m = m * m * (3 - 2 * m)
            if limb == 'th': m = m * np.clip(.5 + X[:, 0] * (1 if s == '.L' else -1) / .05, 0, 1)
            else: m = m * np.clip((X[:, 0] * (1 if s == '.L' else -1) - .02) / .05, 0, 1)
            R1 = (C * m[None, :, None]).reshape(len(ids), -1); U, S, Vt = np.linalg.svd(R1, full_matrices=False); sg = np.sqrt((S ** 2).cumsum() / (S ** 2).sum()); nc = 6; left = np.linalg.norm((R1 - (U[:, :nc] * S[:nc]) @ Vt[:nc]).reshape(len(ids), ns, 3), axis=2)[:, m > .01] * 1e3; big = np.linalg.norm(R1.reshape(len(ids), ns, 3), axis=2)[:, m > .01] * 1e3; print(limb + s, 'shift mean %.1f, 99%% %.0f, most %.0f mm; six of them leave mean %.2f, 99%% %.1f mm' % (big.mean(), np.percentile(big, 99), big.max(), left.mean(), np.percentile(left, 99)), 'share', sg[:7].round(3)); out['reg'][limb + s] = dict(m=m, at=np.array([where(Q, i, s, limb) for i in ids]))
    pickle.dump(out, open(W + 'flex.pkl', 'wb')); print('fit %.0f s' % (time.time() - t0))
def make():
    t0 = time.time(); X, F, W54, Q, h = body(); F3 = R.tri(F); w = web(X, F3, unit(R.normals(X, F3)), W54, Q); kv = w['keep']; nw = np.cumsum(kv) - 1; E = w['E'][kv[w['E']].all(1)]; ns = int(kv[:w['ns']].sum()); sid = w['sid'][kv[:w['ns']]]; fk = w['f'][kv[w['f']].all(1)]; w = dict(V=w['V'][kv], E=nw[E], ns=ns, sid=sid, dep=w['dep'][kv], W=w['W'][kv], f=nw[fk]); b, k, o = holds(w, Q); print('held', (k > 0).sum(), {n: int((b[k > 0] == JI[n]).sum()) for n in ('hips', 'spine', 'chest', 'clav.L', 'ua.L', 'fa.L', 'fat.L', 'th.L', 'sh.L')}, o, 'web %.0f s' % (time.time() - t0), flush=True); w.update(Q=Q, b=b, k=k); pickle.dump(w, open(W + 'web.pkl', 'wb'))
def poses(which):
    t0 = time.time(); D_ = {}
    with cf.ProcessPoolExecutor(4, mp_context=mp.get_context('spawn')) as ex:
        for i, Y, s in ex.map(solve, [(i, 9, 10, 60) for i in which]): print(s, flush=True); np.save(W + 'pose_%d.npy' % i, Y)
    print('done %.0f s' % (time.time() - t0))
if __name__ == '__main__':
    if sys.argv[1] == 'web': make()
    if sys.argv[1] == 'poses': poses([int(q) for q in sys.argv[2:]] or range(len(ARM)))
    if sys.argv[1] == 'fit': fit()
