"""Him as the game reads him: three meshes (near, middle, far) out of the fine one, their bones, the shade in his hollows, his looks as
   a table of shifts, and the two pictures' normals laid relative to the smooth skin. -> w/giant.bin (pack.gd makes Godot's
   meshes of it), w/giantbones.gd, w/<body|head>_<skin|bump>.webp"""
import numpy as np, cv2, pickle, struct, time, sys, ctypes as C, concurrent.futures as cf
from meshoptimizer._loader import lib as LIB
import meshoptimizer as mo
import fit as T, ras as R, dense as DN, bake as BK, head as HD, tex as TX
from place import W, O
K = 23.8; JI = T.JI; unit = DN.unit   # (K: how many times a man he is; the game's metres)
FP, UP = C.POINTER(C.c_float), C.POINTER(C.c_uint); LIB.meshopt_simplifyWithAttributes.restype = C.c_size_t; LIB.meshopt_simplifyWithAttributes.argtypes = [UP, UP, C.c_size_t, FP, C.c_size_t, C.c_size_t, FP, C.c_size_t, FP, C.c_size_t, C.POINTER(C.c_ubyte), C.c_size_t, C.c_float, C.c_uint, FP]
def simp(V, F, at, aw, n, opt=0):
    fp = lambda a: a.ctypes.data_as(FP); up = lambda a: a.ctypes.data_as(UP); I = np.ascontiguousarray(F, np.uint32).ravel().copy(); d = np.zeros(len(I), np.uint32); V = np.ascontiguousarray(V, np.float32).copy(); at = np.ascontiguousarray(at, np.float32).copy(); aw = np.ascontiguousarray(aw, np.float32).copy(); e = C.c_float(0)
    k = LIB.meshopt_simplifyWithAttributes(up(d), up(I), len(I), fp(V), len(V), 12, fp(at), 4 * at.shape[1], fp(aw), at.shape[1], None, int(n) * 3, .3, int(opt), C.byref(e)); return d[:k].reshape(-1, 3).astype(int), float(e.value) * float(np.ptp(V, axis=0).max())
# ---- the bones: the fitted man's, the jaw, the eyes, and between the two of each big joint two or three more (flex.py)
import flex as FX
from flex import NAMES, PARENT, BETW, NB
class Heat:
    """DN.heat, kept: spread over the surface again and again"""
    def __init__(s, A, d, t): import scipy.sparse as sp, scipy.sparse.linalg as sl; s.k = (d / np.maximum(t, 1e-3))[:, None]; s.lu = sl.splu((sp.diags(s.k[:, 0]) @ (sp.diags(1 + t) - sp.diags(t / d) @ A)).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True))
    def __call__(s, X): return s.lu.solve(s.k * X)
class Spread:
    """what is known at the web's points on the skin carried to all the fine ones"""
    def __init__(s, A, d, sid, hl, tau=.25): import scipy.sparse as sp, scipy.sparse.linalg as sl; n = len(d); m = np.zeros(n); m[sid] = 1; s.sid = sid; s.n = n; s.lu = sl.splu((sp.diags(m + 1e-9 + tau * d) - tau * A).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True)); s.h = Heat(A, d, np.clip((.0075 / hl) ** 2 / 2, .05, 200))
    def __call__(s, f): b = np.zeros((s.n, f.shape[1])); b[s.sid] = f; return s.h(s.lu.solve(b))
REG = ['ua.L', 'ua.R', 'th.L', 'th.R']; NC = 8; JNT = ['fa.L', 'fa.R', 'sh.L', 'sh.R']; NJ = FX.NJ
def flexed(X, F3, W54, Q, A, dg, hl, Ns, hN, face, t0):
    """his shares of the bones out of the solved poses, for each shoulder and hip eight shifts (of place and of lean) with how much of each in each pose, and for each elbow and knee three, by how far it is bent"""
    fl = pickle.load(open(W + 'flex.pkl', 'rb')); sid = fl['sid']; sp_ = Spread(A, dg, sid, hl); W0 = FX.prior(W54); ends = W54[:, [JI[j] for j in T.JN if j in ('head', 'neck2') or j[:4] == 'hand' or j[:2] == 'ft' or j[:3] == 'toe' or (j[0] == 'f' and j[1] in '12345')]].sum(1); k = np.clip((.95 - ends) / .25, 0, 1)[:, None]; w = np.clip(sp_(fl['W']), 0, None); W4 = FX.best4(FX.best4(w) * k + W0 * (1 - k)); near = np.zeros(len(X))
    for r in JNT: o = np.clip(((.15 if r[:2] == 'fa' else .20) - np.linalg.norm(X - Q[JI[r]], axis=1)) / .07, 0, 1); near = np.maximum(near, o * o * (3 - 2 * o))
    near = (near * k[:, 0])[:, None]; W4 = FX.chained(W4)
    W4 = W4 * (1 - near) + np.clip(Heat(A, dg, np.clip((.02 / hl) ** 2 / 2, .05, 400))(W4), 0, None) * near   # (from one bone to the next gently there: a sharp step would ask for as sharp a shift, and the fold would lie over itself)
    W4 = FX.best4(FX.chained(W4)); print('shares carried over %.0f s' % (time.time() - t0), flush=True)
    Ms, Ys = fl['Ms'], fl['Ys']; wc = W4[sid]; Xc = X[sid]; C_ = []
    for M, Y in zip(Ms, Ys): B = np.einsum('nb,bij->nij', wc, M); R_ = B[:, :, :3]; Rt = R_.transpose(0, 2, 1); d = Y - B[:, :, 3] - np.einsum('nij,nj->ni', R_, Xc); C_.append(np.linalg.solve(Rt @ R_ + .02 * np.eye(3), (Rt @ d[:, :, None]))[:, :, 0])   # (where the bones pull so far apart that they flatten him, not more than need be)
    C_ = np.stack(C_); P = len(Ys); own = np.clip(1 - face[sid] * 1.0, 0, 1); out = {}; tot = np.zeros((P, len(X), 3))
    for r in REG:
        limb, sd = r[:2], 1 if r[-1] == 'L' else -1; o = np.linalg.norm(Xc - Q[JI[r]], axis=1); R_ = .30 if limb == 'ua' else .32; m = np.clip((R_ - o) / .10, 0, 1); m = m * m * (3 - 2 * m) * own * k[sid, 0]
        m = m * (np.clip((Xc[:, 0] * sd - .02) / .05, 0, 1) if limb == 'ua' else np.clip(.5 + Xc[:, 0] * sd / .12, 0, 1) * np.clip((1.17 - Xc[:, 1]) / .09, 0, 1)); R1 = (C_ * m[None, :, None]).reshape(P, -1); U, S, Vt = np.linalg.svd(R1, full_matrices=False); a = U[:, :NC] * S[:NC]; e = Vt[:NC].reshape(NC, -1, 3); sc = np.abs(a).max(0); a, e = a / sc, e * sc[:, None, None]; ef = sp_(e.transpose(1, 0, 2).reshape(len(sid), -1)).reshape(-1, NC, 3); out[r] = dict(a=a, e=ef, m=np.clip(sp_(m[:, None])[:, 0], 0, 1), at=fl['reg'][r]['at']); tot += np.einsum('pk,nkj->pnj', a, ef)
    for r in JNT:   # (what is left over there)
        a = np.deg2rad([(FX.ARM if r[:2] == 'fa' else FX.LEG)[i][2] for i in fl['ids']]); b = FX.bent_by(a); o = np.linalg.norm(Xc - Q[JI[r]], axis=1); m = np.clip(((.17 if r[:2] == 'fa' else .22) - o) / .07, 0, 1); m = m * m * (3 - 2 * m) * k[sid, 0]; bi = np.linalg.solve(b.T @ b + 1e-3 * np.eye(NJ), b.T); ef = np.zeros((len(X), NJ, 3))
        for it in range(6): e = (bi @ ((C_ - tot[:, sid]) * m[None, :, None]).reshape(P, -1)).reshape(NJ, -1, 3); d = sp_(e.transpose(1, 0, 2).reshape(len(sid), -1)).reshape(-1, NJ, 3); ef += d; tot += np.einsum('pk,nkj->pnj', b, d)   # (again for what the smoothing took away)
        out[r] = dict(a=b, e=ef, m=np.clip(sp_(m[:, None])[:, 0], 0, 1))
    print('shifts %.0f s' % (time.time() - t0), flush=True); dn = np.zeros((P, len(X), 3), np.float32)
    bent = {}
    def lean(p): B = np.einsum('nb,bij->nij', W4, Ms[p]); Y = np.einsum('nij,nj->ni', B[:, :, :3], X + tot[p]) + B[:, :, 3]; n = unit(hN(R.normals(Y, F3))); q = np.linalg.solve(B[:, :, :3] + 1e-4 * np.eye(3), n[:, :, None])[:, :, 0]; dn[p] = unit(q) - Ns; bent[p] = Y
    with cf.ThreadPoolExecutor(4) as ex: list(ex.map(lean, range(P)))
    for r in REG: q = out[r]; pi = np.linalg.pinv(q['a']); q['n'] = np.einsum('kp,pnj->nkj', pi, dn) * np.clip(np.linalg.norm(q['e'], axis=2).max(1) / .0006, 0, 1)[:, None, None]; dn -= np.einsum('pk,nkj->pnj', q['a'], q['n']).astype(np.float32)
    for r in JNT: q = out[r]; b = q['a']; q['n'] = np.einsum('kp,pnj->nkj', np.linalg.solve(b.T @ b + 1e-3 * np.eye(NJ), b.T), dn) * np.clip(np.linalg.norm(q['e'], axis=2).max(1) / .0006, 0, 1)[:, None, None]
    er = [np.linalg.norm(bent[p][sid] - Ys[p], axis=1) * 1e3 * k[sid, 0] for p in range(P)]; print('in the solved poses off by mean %.1f, 99%% %.1f mm; the worst pose %s' % (np.mean(er), np.percentile(er, 99), [round(float(np.percentile(q, 99)), 1) for q in er])); print('shifts most', {r: round(float(np.linalg.norm(np.einsum('pk,nkj->pnj', out[r]['a'], out[r]['e']), axis=2).max() * 1e3)) for r in REG + JNT}); near = lambda r, d: np.linalg.norm(Xc - Q[JI[r]], axis=1) < d; print('elbow, knee: off by mean, 99% mm', [(round(float(np.mean([q[near(r, d)].mean() for q in er])), 1), round(float(np.percentile(np.stack(er)[:, near(r, d)], 99)), 1)) for r, d in (('fa.L', .10), ('fa.R', .10), ('sh.L', .13), ('sh.R', .13))])
    print('leans %.0f s' % (time.time() - t0), flush=True); return W4, out, [bent[p] - bent[p].mean(0) for p in range(P)]
def rbf(q, a0, sig=.8, tw=.5):
    """how much of each shift for how the limb lies: round bumps about the solved poses, right in each of them; at rest nothing"""
    f = lambda z: np.c_[z[:, :3], z[:, 3:] * tw]; c = f(np.r_[[np.r_[a0, 0]], q['at']]); a = np.r_[np.zeros((1, NC)), q['a']]; d2 = ((c[:, None] - c[None]) ** 2).sum(2); G = np.exp(-d2 / 2 / sig ** 2)
    for lam in (4e-3, 8e-3, 1.6e-2, 3.2e-2, 6.4e-2):   # (two poses nearly alike are not to pull against each other: as exact as goes with small numbers)
        m = np.linalg.solve(G + lam * np.eye(len(c)), a)
        if np.abs(m).max() < 12: break
    print('between the poses: %.3f, most %.0f, off by mean %.3f most %.2f' % (lam, np.abs(m).max(), np.abs(G @ m - a).mean(), np.abs(G @ m - a).max())); return c, m
def worth(X, W54, Q):
    """the shape as the simplifier is to see it: head, hands and feet larger than they are, for they are looked at more"""
    s = np.ones(54); big = {'head': 2.3, 'neck2': 1.5, 'hand': 1.9, 'ft': 1.5, 'toe': 1.7}
    for n, k in big.items():
        for q in ((n,) if n in JI else (n + '.L', n + '.R')): s[JI[q]] = k
    for n in T.JN:
        if n[0] == 'f' and n[1] in '12345': s[JI[n]] = 2.2
    J = Q.copy(); J2 = np.zeros_like(J); J2[0] = J[0]
    for j in range(1, 54): p = int(T.PAR[j]); J2[j] = J2[p] + (J[j] - J[p]) * s[p]
    return (W54 @ s)[:, None] * X + W54 @ (J2 - s[:, None] * J)
def tang(P, N, UV, F):
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]; a, b = UV[F[:, 1]] - UV[F[:, 0]], UV[F[:, 2]] - UV[F[:, 0]]; d = a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]; s = np.sign(d)[:, None]; tu, tv = (e1 * b[:, 1:2] - e2 * a[:, 1:2]) * s, (e2 * a[:, 0:1] - e1 * b[:, 0:1]) * s; T_, B_ = np.zeros_like(P), np.zeros_like(P)   # (each triangle by its size)
    for k in range(3):
        for i in range(3): T_[:, i] += np.bincount(F[:, k], tu[:, i], len(P)); B_[:, i] += np.bincount(F[:, k], tv[:, i], len(P))
    T_ = T_ - N * (T_ * N).sum(1, keepdims=True); l = np.linalg.norm(T_, axis=1, keepdims=True); alt = np.cross(N, [.3, .2, .93]); T_ = np.where(l > 1e-12, T_ / np.maximum(l, 1e-12), unit(alt)); w = np.sign((np.cross(N, T_) * B_).sum(1)); w[w == 0] = 1; return T_, w
def shade(X, N, F3, part, idx, rays=96, far=.13, seed=1):
    """how open each of the points idx is to the short rays about its normal (what belongs to another limb counts only when it is close: the arms move away), and how thin he is there"""
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    sc = rs.EmbreeScene(); TriangleMesh(sc, X[F3].astype(np.float32)); rg = np.random.default_rng(seed); o = np.zeros(len(idx)); n = N[idx]; p = X[idx] + n * .0012; u = unit(np.cross(n, np.where(np.abs(n[:, :1]) > .8, [[0, 1., 0]], [[1., 0, 0]]))); v = np.cross(n, u); pt = part[idx]; fp = part[F3].max(1)
    for r in range(rays):
        a = 2 * np.pi * ((r * .618034 + rg.random(len(idx)) * .15) % 1); c = np.sqrt((r + rg.random(len(idx))) / rays); d = u * (c * np.cos(a))[:, None] + v * (c * np.sin(a))[:, None] + n * np.sqrt(np.clip(1 - c * c, 1e-4, 1))[:, None]; q = sc.run(p.astype(np.float32), d.astype(np.float32), dists=np.full(len(idx), far, np.float32), query='INTERSECT', output=1); hit = q['primID'] >= 0; t = q['tfar']; same = fp[np.maximum(q['primID'], 0)] == pt; o += np.where(hit, (1 - (t / far)) ** .7 * np.where(same, 1, np.clip(1.0 - t / .012, 0, 1)), 0)
    th = np.zeros(len(idx)); q0 = (X[idx] - n * .0008).astype(np.float32)
    for k in range(6): d = -n + .45 * rg.normal(size=n.shape); d = unit(d); q = sc.run(q0, d.astype(np.float32), query='INTERSECT', output=1); th += np.exp(-np.where(q['primID'] >= 0, q['tfar'], 1) / .011)
    return np.clip(1 - o / rays * 1.15, 0, 1), th / 6
def graze(X, N, F3, part, rays=40, far=.22):
    """how much of the light from behind that grazes him can get to each point: a hollow (the crook of an elbow, the base of the neck) lies behind the flesh about it"""
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    sc = rs.EmbreeScene(); TriangleMesh(sc, X[F3].astype(np.float32)); n = len(X); rg = np.random.default_rng(3); p = (X + N * .0015).astype(np.float32); u = unit(np.cross(N, np.where(np.abs(N[:, :1]) > .8, [[0, 1., 0]], [[1., 0, 0]]))); v = np.cross(N, u); fp = part[F3].max(1); o = np.zeros(n)
    for r in range(rays):
        a = 2 * np.pi * ((r * .618034 + rg.random(n) * .1) % 1); e = .06 + .30 * rg.random(n); c = np.sqrt(1 - e * e); d = u * (c * np.cos(a))[:, None] + v * (c * np.sin(a))[:, None] + N * e[:, None]; q = sc.run(p, d.astype(np.float32), dists=np.full(n, far, np.float32), query='INTERSECT', output=1); t = q['tfar']; same = fp[np.maximum(q['primID'], 0)] == part; o += np.where(q['primID'] >= 0, np.sqrt(np.clip(1 - t / far, 0, 1)) * np.where(same, 1, np.clip(1 - t / .012, 0, 1)), 0)
    return 1 - o / rays
def opened(X, F3, part, ao, fx, posed, soft, ex):
    """how much less (or more) open his points are as the limbs bend (the crook of an elbow, the back of a knee, an armpit): the same rays in each solved pose, shared out over the shifts as their leans are"""
    ix = np.flatnonzero(np.stack([np.linalg.norm(fx[r]['e'], axis=2).max(1) for r in REG + JNT]).max(0) > 1e-4); d = np.zeros((len(posed), len(X)))
    for p, q in enumerate([ex.submit(lambda Y, i: shade(Y, unit(R.normals(Y, F3)), F3, part, ix, 72, .13, 40)[0], Y, i) for i, Y in enumerate(posed)]): d[p, ix] = np.maximum(q.result(), np.minimum(ao[ix], .30)) - ao[ix]   # (flesh lets some light through: a fold is dark, no hole)
    d = soft(d.T).T
    for r in JNT + REG: a = fx[r]['a']; g = fx[r]['m']; pi = np.linalg.pinv(a) if r in REG else np.linalg.solve(a.T @ a + 1e-3 * np.eye(NJ), a.T); fx[r]['o'] = (pi @ d) * g; d -= a @ fx[r]['o']   # (what goes with the bend of an elbow is the elbow's, not the shoulder's that happened to lie so)
    print('what is left of the shade: mean %.3f, 99%% %.3f' % (np.abs(d[:, ix]).mean(), np.percentile(np.abs(d[:, ix]), 99)))
def fill(a, g):
    """what lies between the islands filled from about them, coarse to fine"""
    lv = [(a * g[:, :, None], g.astype(np.float32))]
    while lv[-1][0].shape[0] > 4: q, m = lv[-1]; lv.append((cv2.resize(q, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA), cv2.resize(m, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA)))
    q, m = lv[-1]; c = q / np.maximum(m, 1e-6)[:, :, None]
    for q, m in lv[-2::-1]: c = cv2.resize(c, (q.shape[1], q.shape[0]), interpolation=cv2.INTER_LINEAR); k = np.clip(m * 4, 0, 1)[:, :, None]; c = c * (1 - k) + q / np.maximum(m, 1e-6)[:, :, None] * k
    return c
def mend(name, Z, g, nm):
    """slivers along the edges of the four pictures, where a lean near upright was read off his outline: filled from about them, their colour too"""
    S = g.shape[0]; z = np.zeros((S, S, 3), np.float32); z[g] = nm; al = np.zeros((S, S, 3), np.float32); al[g] = Z['alb'][g].astype(np.float32); ok = g.copy()
    if name == 'body': ok &= ~(cv2.dilate((Z['cl'] > .01).astype(np.uint8), np.ones((9, 9))) > 0)
    m = g.astype(np.float32); bl = lambda q, s: cv2.GaussianBlur(q * m[:, :, None], (0, 0), s) / np.maximum(cv2.GaussianBlur(m, (0, 0), s), 1e-3)[:, :, None]; av = unit(bl(z, 5.0)); off = np.degrees(np.arccos(np.clip((av * z).sum(2), -1, 1))); st = np.degrees(np.arccos(np.clip(z[:, :, 2], -1, 1))); bad = ok & (((st > 50) & (off > 22)) | (st > 66)) if name == 'body' else ok & (off > 42) & (st > 58)
    bad = (cv2.dilate(bad.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))) > 0) & ok; q = fill(np.dstack([z, al]), g & ~bad); k = cv2.GaussianBlur(bad.astype(np.float32), (0, 0), 1.0); k = np.maximum(k, bad)[:, :, None]; z = z * (1 - k) + q[:, :, :3] * k; al = al * (1 - k) + q[:, :, 3:] * k; Z['alb'] = al; return unit(z[g]), bad.sum() / g.sum()
def pictures(name, i, Z, uF, Pn, PT, Pw, h, bagc):
    S = 2048; g = Z['tid'] >= 0; f = R.tri(uF[Z['faces']])[Z['tid'][g]]; b = Z['bc'][g].astype(np.float32); b = np.c_[b, 1 - b.sum(1)]; ip = lambda q: np.einsum('mk,mkc->mc', b, q[f].astype(np.float32)); n, t = ip(Pn), ip(PT); w = Pw[f[:, 0]][:, None]; bi = np.cross(n, t) * w; M = np.stack([t, bi, n], 2); d = unit(Z['nrm'][g].astype(np.float32)); nm = unit(np.linalg.solve(M, d[:, :, None])[:, :, 0]); nm, bd = mend(name, Z, g, nm); print(name, 'mended %.2f%%' % (bd * 100)); low = nm[:, 2] < .12; nm[low, 2] = .12; nm = unit(nm)
    alb = np.zeros((S, S, 3), np.float32); alb[g] = Z['alb'][g]; bm = np.zeros((S, S, 3), np.float32); bm[g] = np.c_[nm[:, 0] * .5 + .5, nm[:, 1] * .5 + .5, gloss(Z, g)]
    if name == 'head':   # (the bags of the mouth and the eyes: dark red, smooth)
        q = np.flatnonzero((h['wh'] == 1) & (h['bk'] > 0)); uv = h['uv'][q] * S - .5; P2 = np.c_[uv.reshape(-1, 2), np.ones(len(uv) * 4)]; ti, _, _ = R.raster(P2, R.tri(np.arange(len(uv) * 4).reshape(-1, 4)), S, S); m = (ti >= 0) & ~g; alb[m] = bagc; bm[m] = [.5, .5, .8]; g = g | m
    alb, bm = fill(alb, g), fill(bm, g); a8 = (np.clip(BK.srgb(np.clip(alb, 0, 1)), 0, 1) * 255 + .5).astype(np.uint8); b8 = (np.clip(bm, 0, 1) * 255 + .5).astype(np.uint8); cv2.imwrite(W + 'giant_%s_skin.webp' % name, a8[:, :, ::-1], [cv2.IMWRITE_WEBP_QUALITY, 95]); cv2.imwrite(W + 'giant_%s_bump.webp' % name, b8[:, :, ::-1], [cv2.IMWRITE_WEBP_QUALITY, 96]); bk = cv2.imread(W + 'giant_%s_bump.webp' % name)[:, :, ::-1][Z['tid'] >= 0].astype(np.float32) / 127.5 - 1; dz = np.sqrt(np.clip(1 - bk[:, 0] ** 2 - bk[:, 1] ** 2, 0, 1)); er = np.degrees(np.arccos(np.clip(bk[:, 0] * nm[:, 0] + bk[:, 1] * nm[:, 1] + dz * nm[:, 2], -1, 1))); return '%s: leans most %.0f deg, too steep %.2f%%, webp off by %s deg' % (name, np.degrees(np.arccos(nm[:, 2])).max(), low.mean() * 100, np.round(np.percentile(er, [50, 95]), 1))
def gloss(Z, g):
    """how much of a gleam: less in the creases, by the fine tone of the finished colour"""
    l = np.log(np.maximum(Z['alb'].astype(np.float32) @ BK.LUM, 1e-3)) * (Z['tid'] >= 0); m = (Z['tid'] >= 0).astype(np.float32); bl = lambda q: cv2.GaussianBlur(q, (0, 0), 14); d = l - bl(l) / np.maximum(bl(m), 1e-3); return np.clip(.62 + d[g] * 1.1, 0, 1)
def run():
    t0 = time.time(); L = pickle.load(open(W + 'carve2.pkl', 'rb')); y0 = pickle.load(open(W + 'head.pkl', 'rb'))['X'][:, 1].min().astype(float); X, F, W54, Q, h = FX.body(); n = len(X); E = DN.edges(F); A, dg = DN.graph(E, n); hl = np.bincount(E.ravel(), np.repeat(np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1), 2), n) / dg; F3 = R.tri(F); hd = W54[:, [JI['head'], JI['neck2']]].sum(1); hands = W54[:, [i for i, q in enumerate(T.JN) if q[:4] == 'hand' or (q[0] == 'f' and q[1] in '12345')]].sum(1); r = .0055 - .0032 * np.clip(hd + hands, 0, 1); hN = Heat(A, dg, np.clip((r / hl) ** 2 / 2, .05, 400)); Ns = unit(hN(R.normals(X, F3))); print('smooth %.0f s' % (time.time() - t0), flush=True)
    mvd = np.stack([h['looks'][k] for k in h['looks']], 1); act = np.linalg.norm(mvd, axis=2).max(1) > 5e-5; face = np.clip(DN.heat(act[:, None].astype(float), A, dg, np.clip((.03 / hl) ** 2 / 2, .1, 400))[:, 0] * 1.6 + act, 0, 1); W4, fx, posed = flexed(X, F3, W54, Q, A, dg, hl, Ns, hN, face, t0); bent = [posed[p] for p in (3, 1, 5, 12)]
    # one point for each place it has in the pictures
    key = np.c_[F.ravel(), np.round(h['uv'].reshape(-1, 2) * 16384).astype(int), np.repeat(h['wh'], 4)]; u, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = np.asarray(inv).ravel(); uF = inv.reshape(-1, 4); pi = u[:, 0]; UV = h['uv'].reshape(-1, 2)[first]; wh = u[:, 3]; uF3 = R.tri(uF); P = X[pi]; Pn = Ns[pi]; PT, Pw = tang(P, Pn, UV, uF3); inside = np.zeros(n); inside[np.unique(F[h['bk'] > 0])] = 1; inside[np.unique(F[h['bk'] == 0])] = 0; print('points', len(u), '%.0f s' % (time.time() - t0), flush=True)
    ex = cf.ThreadPoolExecutor(4); Zs = [dict(np.load(W + 'tex_%s.npz' % q)) for q in ('body', 'head')]; jobs = [ex.submit(pictures, q, i, Zs[i], uF, Pn, PT, Pw, h, np.array([.16, .035, .032])) for i, q in enumerate(('body', 'head'))]
    # the simplifier's own view of him, and how many triangles each of the three may have
    Vw = np.round(worth(X, W54, Q) / 1e-6) * 1e-6; Vw = Vw[pi]; at = np.c_[Pn, UV * [[1, 1]] + wh[:, None] * 2, inside[pi], np.concatenate(bent, 1)[pi] / np.ptp(X, axis=0).max()]; LV = []
    def lod(nt): f, e = simp(Vw, uF3, at, [.012, .012, .012, .10, .10, .05] + [.8] * (3 * len(bent)), nt); a = np.linalg.norm(np.cross(P[f[:, 1]] - P[f[:, 0]], P[f[:, 2]] - P[f[:, 0]]), axis=1); return f[a > 1e-11], e
    LV = [q.result() for q in [ex.submit(lod, nt) for nt in (100000, 34000, 11000)]]; print('cut to', [(len(f), '%.2f mm' % (e * 1e3)) for f, e in LV], '%.0f s' % (time.time() - t0), flush=True)
    used = np.unique(np.concatenate([np.unique(pi[f]) for f, _ in LV])); g_ = lambda q: W54[:, [i for i, k in enumerate(T.JN) if q(k)]].sum(1); part = np.argmax(np.c_[g_(lambda k: k in ('hips', 'spine', 'chest', 'neck', 'neck2', 'head') or k[:4] == 'clav'), g_(lambda k: k.endswith('.L') and (k[:2] in ('ua', 'fa', 'ha') or (k[0] == 'f' and k[1] in '12345'))), g_(lambda k: k.endswith('.R') and (k[:2] in ('ua', 'fa', 'ha') or (k[0] == 'f' and k[1] in '12345'))), g_(lambda k: k in ('th.L', 'sh.L', 'ft.L', 'toe.L')), g_(lambda k: k in ('th.R', 'sh.R', 'ft.R', 'toe.R'))], 1); ch = np.array_split(np.arange(n), 4); rs = [ex.submit(shade, X, unit(R.normals(X, F3)), F3, part, c, 96, .13, i) for i, c in enumerate(ch)]; ao = np.ones(n); thin = np.zeros(n)
    for c, q in zip(ch, rs): ao[c], thin[c] = q.result()
    print('shade', np.round(np.percentile(ao[used], [5, 25, 50, 75]), 2), '%.0f s' % (time.time() - t0), flush=True); soft = Heat(A, dg, np.clip((.011 / hl) ** 2 / 2, .05, 400)); opened(X, F3, part, ao, fx, posed, soft, ex); far = np.clip(soft(graze(X, unit(R.normals(X, F3)), F3, part)[:, None])[:, 0], 0, 1); print('shade as he bends %.0f s' % (time.time() - t0), flush=True)
    # his looks: for the points that move at all, a row in the table
    LK = list(h['looks']); row = np.full(n, -1); grp = np.zeros(n, int); T1 = []; now = 0; fc = used[act[used]]; row[fc] = np.arange(len(fc)); D = np.zeros((len(fc), NC, 7), np.float32); T1.append(D); now = len(fc)
    def turned(k): Xk = X + h['looks'][k]; Nk = unit(hN(R.normals(Xk, F3))); return np.c_[h['looks'][k][fc] * K, (Nk - Ns)[fc]]
    for i, q in enumerate([ex.submit(turned, k) for k in LK]): D[:, i, :6] = q.result()
    RG = REG + JNT; sz = np.stack([np.linalg.norm(fx[r]['e'], axis=2).max(1) for r in RG], 1); sz[sz <= 2.5e-4] = 0; free = np.zeros(n, bool); free[used] = True; free[fc] = False; sz[~free] = 0; top = np.argsort(-sz, axis=1)[:, :2]; one = np.flatnonzero(sz.max(1) > 0); two = sz[one, top[one, 1]] > 0   # (whose shifts a point has: one's or two's, both hips' or a shoulder's and an elbow's, a row for each)
    at = now + np.cumsum(1 + two) - (1 + two); row[one] = at; grp[one] = top[one, 0] + 1 + 10 * (top[one, 1] + 1) * two; q = np.zeros((int((1 + two).sum()), NC, 7), np.float32)
    for j in (0, 1):
        for g_i, r in enumerate(RG): m = (top[one, j] == g_i) & (two if j else True); p = one[m]; e = np.concatenate([fx[r]['e'][p] * K, fx[r]['n'][p], fx[r]['o'].T[p][:, :, None]], 2); q[at[m] - now + j, :e.shape[1]] = e; print(r, ('first', 'second')[j], len(p), 'points')
    T1.append(q); now += len(q); D = np.concatenate(T1).astype(np.float32); tab = np.arange(now)
    print('looks', len(tab), 'points', LK, '%.0f s' % (time.time() - t0), flush=True)
    out = []
    for lv, (f, e) in enumerate(LV):
        sf = []
        for s in (0, 1):
            fs = f[wh[f[:, 0]] == s]; us, iv = np.unique(fs, return_inverse=True); q = pi[us]; top = np.argsort(-W4[q], axis=1)[:, :4]; w = np.take_along_axis(W4[q], top, 1); w /= w.sum(1, keepdims=True); by = np.floor(w * 255 + .5).astype(int); by[:, 0] += 255 - by.sum(1); top[by == 0] = 0; sf.append(dict(V=P[us] * K, N=Pn[us], T=np.c_[PT[us], Pw[us]], U=UV[us], C=np.c_[ao[q], inside[q], thin[q], far[q]], R=np.c_[row[q], grp[q]].astype(float), b=top, w=by, F=order(iv.reshape(-1, 3), len(us))))
        if lv < 2: sf.append(parts(h, lv, y0, L))
        out.append(sf); print('level', lv, [(len(s['V']), len(s['F'])) for s in sf])
    with open(W + 'giant.bin', 'wb') as o:
        o.write(b'GNT1' + struct.pack('<I', len(out)))
        for sf in out:
            o.write(struct.pack('<I', len(sf)))
            for s in sf:
                o.write(struct.pack('<II', len(s['V']), s['F'].size))
                for k, ty in (('V', '<f4'), ('N', '<f4'), ('T', '<f4'), ('U', '<f4')): o.write(np.asarray(s[k]).astype(ty).tobytes())
                o.write((np.clip(s['C'], 0, 1) * 255 + .5).astype(np.uint8).tobytes()); o.write(np.asarray(s['R']).astype('<f4').tobytes()); o.write(s['b'].astype(np.uint8).tobytes()); o.write(s['w'].astype(np.uint8).tobytes()); o.write(s['F'][:, [0, 2, 1]].astype('<i4').tobytes())   # (Godot's fronts go round the other way)
        o.write(struct.pack('<II', len(tab), NC)); o.write(D.transpose(1, 0, 2).astype('<f4').tobytes())
    for j in jobs: print(j.result())
    bones(h, L, Q, y0, LK, X, fx); print('written %.0f s' % (time.time() - t0))
def order(F, n):
    d = np.zeros(F.size, np.uint32); mo.optimize_vertex_cache(d, F.astype(np.uint32).ravel(), F.size, n); return d.reshape(-1, 3).astype(int)
def parts(h, lv, y0, L):
    """teeth, gums, tongue (their colour in the points) and the two eyes (the place on the ball in uv; alpha 1)"""
    V, N, U, Cc, b, F, n = [], [], [], [], [], [], 0; B = {'teeth_up': NAMES.index('head'), 'teeth_low': NAMES.index('jaw'), 'tongue': NAMES.index('jaw')}
    def add(v, f3, c, bone, uv, want):
        nonlocal n
        nn = R.normals(v, f3)
        if want and len(f3) > want: f3, _ = simp(np.round(v / 1e-7) * 1e-7, f3, np.c_[nn, c[:, :1]], [.0008] * 3 + [.002], want)
        us, iv = np.unique(f3, return_inverse=True); V.append(v[us]); N.append(nn[us]); U.append(uv[us]); Cc.append(c[us]); b.append(np.full(len(us), bone)); F.append(iv.reshape(-1, 3) + n); n += len(us)
    for nm, v, f, c in h['parts']: teeth = c[:, 0] > .55; k = np.c_[c[:, :3], np.where(teeth, .5, 0)]; f3 = R.tri(f); add(v, f3, k, B[nm], np.zeros((len(v), 2)), {'tongue': (500, 160)}.get(nm, (3600, 900))[lv])
    for i, (c, r, g) in enumerate(h['eyes']):
        v, f, uv = HD.eyeball(r, *((26, 32) if lv == 0 else (10, 16))); gx = unit(np.cross([[0, 1., 0]], g[None]))[0]; v = v @ np.stack([gx, np.cross(g, gx), g]) + c; f3 = R.tri(f); fn = np.cross(v[f3[:, 1]] - v[f3[:, 0]], v[f3[:, 2]] - v[f3[:, 0]]); fl = ((v[f3].mean(1) - c) * fn).sum(1) < 0; f3[fl] = f3[fl][:, ::-1]; f3 = f3[np.linalg.norm(fn, axis=1) > 1e-12]; add(v, f3, np.tile([.8, .78, .74, 1.0], (len(v), 1)), NAMES.index('eye.L' if c[0] > 0 else 'eye.R'), uv, 0)
    V, N, U, Cc, b, F = (np.concatenate(q) for q in (V, N, U, Cc, b, F)); N = unit(N); t = unit(np.cross(N, np.where(np.abs(N[:, 1:2]) > .9, [[1., 0, 0]], [[0, 1., 0]]))); return dict(V=(V - [0, y0, 0]) * K, N=N, T=np.c_[t, np.ones(len(V))], U=U, C=Cc, R=np.c_[np.full(len(V), -1.0), np.zeros(len(V))], b=np.c_[b, np.zeros((len(V), 3), int)], w=np.tile([255, 0, 0, 0], (len(V), 1)), F=order(F, len(V)))
def bones(h, L, Q, y0, LK, X, fx):
    v3 = lambda v: 'Vector3(%.5f, %.5f, %.5f)' % tuple(np.asarray(v, float)); up = lambda p: (np.asarray(p, float) - [0, y0, 0]) * K; rest = [p * K for p in Q] + [up(h['jaw']['piv'])] + [up(e[0]) for e in h['eyes']] + [Q[c] * K for _, _, c, _, _ in BETW]
    s = ['class_name GiantBones', 'extends RefCounted', '## The bones of the giant of lightning (GiantArt), made by tools/giant/game.py: not to be changed by hand. Each is where REST has', '## it in the pose the model is made in (the game\'s metres, his soles at 0, +z his front, +x his left), its own axes the world\'s there.', 'const K := %.2f   # (how many times a man of flesh he is)' % K]
    s += ['const B_%s := %d' % (n.replace('.', '').upper(), i) for i, n in enumerate(NAMES)] + ['const NB := %d' % NB, 'const PARENT := [%s]' % ', '.join(map(str, PARENT)), 'const REST := [%s]' % ', '.join(v3(p) for p in rest), '## the bones between two: which, whose parent, whose child, how much of its swing and of its turn about itself', 'const BETWEEN := [%s]' % ', '.join('[%d, %d, %d, %.4f, %.4f]' % b for b in BETW), '## the way the limb of each lies at rest (its turn about itself is about this)', 'const ALONG := {%s}' % ', '.join('%d: %s' % (c, v3(FX.axis(Q, c))) for c in sorted({b[2] for b in BETW}))]
    q = lambda a: ', '.join('%.4f' % x for x in np.asarray(a).ravel()); s += ['## how the flesh about shoulders and hips shifts with the limb (left arm, right arm, left leg, right leg): [the limb\'s bone, the trunk\'s, the', '## places that were solved (which way the limb points, half its turn about itself), how much of the eight shifts each gives]; as far as they reach', 'const FLEX_N := %d' % NC, 'const FLEX_REACH := %.3f' % .8, 'const FLEX_TURN := %.3f' % .5, 'const FLEX := ['] + ['\t[%d, %d, [%s], [%s]],' % (NAMES.index(r), NAMES.index('chest' if r[:2] == 'ua' else 'hips'), *[q(z) for z in rbf(fx[r], FX.axis(Q, NAMES.index(r)))]) for r in REG] + [']', '## an elbow\'s and a knee\'s shifts (left and right elbow, left and right knee) go by how far it is bent, in so many radians: by that, its square and its cube', 'const FLEX_BENT := %d' % NJ, 'const FLEX_BEND := %.2f' % FX.BEND]
    s += ['## his looks, in the order of the table', 'const LOOKS := [%s]' % ', '.join('"%s"' % k for k in LK), 'const JAW_AXIS := %s' % v3(h['jaw']['ax']), 'const JAW_OPEN := %.4f' % h['jaw']['ang'], '## where each eye looks at rest (left, right)', 'const GAZE := [%s]' % ', '.join(v3(e[2]) for e in h['eyes'])]
    # the hands: the way the knuckles lie from the wrist, the way the palm faces, and about what each finger's joints bend
    J = {n: Q[i] for i, n in enumerate(T.JN)}
    for sd in 'LR':
        w = J['hand.' + sd]; k2, k3, k5 = J['f21.' + sd], J['f31.' + sd], J['f51.' + sd]; f = unit(((k2 + k3 + k5) / 3 - w)[None])[0]; a = k2 - k5; a = unit((a - f * (a @ f))[None])[0]; p = np.cross(a, f); p *= np.sign(p @ (J['f13.' + sd] - (k2 + k5) / 2)); ax = []
        for i in range(1, 6): d1 = J['f%d2.%s' % (i, sd)] - J['f%d1.%s' % (i, sd)]; d1 = unit(d1[None])[0]; c = np.cross(d1, p if i > 1 else unit((p * .5 + unit((k5 - J['f12.' + sd])[None])[0])[None])[0]); ax.append(unit(c[None])[0])
        s += ['const HAND_%s := [%s, %s]' % (sd, v3(f), v3(p)), 'const CURL_%s := [%s]' % (sd, ', '.join(v3(c) for c in ax))]
    def tip(j, d): i = np.flatnonzero(h['W'][:, JI[j]] > .6); return X[i[np.argmax(X[i] @ d)]]
    s += ['## his height, the soles\' places: heel, ball, toes (left)', 'const TALL := %.3f' % (X[:, 1].max() * K)] + ['const HEEL := %s' % v3(tip('ft.L', np.array([0, -.4, -1.0])) * K), 'const TOES := %s' % v3(tip('toe.L', np.array([.2, -.2, 1.0])) * K)]
    open(W + 'giantbones.gd', 'w').write('\n'.join(s) + '\n')
if __name__ == '__main__': run()
