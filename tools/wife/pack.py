"""All of her for the game: skin (the head with its own picture, the rest with another), eyes, teeth, tongue, lashes, the sewn suit, socks, shoes,
   bangles, the band in her hair; each in three finenesses made of the same points, with the shares of the bones, how her face and her
   flesh shift (a table), how shut in each place lies; the hair's locks; her bones' places. -> w/wife.bin (pack.gd makes Godot's own files of it),
   w/wifebones.gd, w/wife_locks.bin"""
import warnings; warnings.filterwarnings('ignore')
import sys, os, time, struct, pickle, numpy as np, scipy.sparse as sp, base as B, colour as C, bodypic as BP, looks as LO, mouth as MO, eye as E, lash as LA, whole as WH, pose as PO, locks as LK, vest as VS, unfold as UF, tuck as TK
from scipy.ndimage import gaussian_filter1d as gf1
from scipy.spatial import cKDTree
from simp import simp
from place import *
K = 25.5; GROUND = .8712; unit = B.unit; ss = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))
FACE = list(LO.LOOKS); REG = ['ua.L', 'ua.R', 'th.L', 'th.R']; JNT = ['fa.L', 'fa.R', 'sh.L', 'sh.R']
GROUPS = [('face', 8), ('ua.L', 8), ('ua.R', 8), ('th.L', 8), ('th.R', 8), ('fa.L', 3), ('fa.R', 3), ('sh.L', 3), ('sh.R', 3), ('face2', 8), ('caps', 4)]   # (which shifts a point can have, how many of each; the order of `looks` in the shader is this)
SURF = ['face', 'skin', 'parts', 'lash', 'cloth']; T0 = time.time(); say = lambda *a: print(*a, '%.0f s' % (time.time() - T0), flush=True)
class Piece:
    """V, N, UV a point, its bones (4) and shares, kind, colour (green kind/32, blue, alpha its own; red: how shut in, put in later), what shifts it: {group: (place (n, k, 3), lean (n, k, 3))}; F: triangles of each fineness"""
    def __init__(s, name, surf, V, N, U, b, w, F, kind=0, blue=None, alpha=None, sh=None, rows=None, tang=None): s.name, s.surf, s.V, s.N, s.U, s.b, s.w, s.F, s.sh = name, surf, V, N, U, b.astype(np.uint8), w, F, sh or {}; n = len(V); s.kind = np.full(n, kind) if np.isscalar(kind) else kind; s.blue = np.zeros(n) if blue is None else blue; s.alpha = np.ones(n) if alpha is None else alpha; s.ao = np.ones(n); s.src = np.arange(n) if rows is None else rows; s.tang = tang   # (src: which row of the shifts a point has)
def tangents(V, N, U, F):
    """the way the picture's x runs on the skin, and its hand"""
    a, b, c = (F[:, i] for i in range(3)); e1, e2 = V[b] - V[a], V[c] - V[a]; u1, u2 = U[b] - U[a], U[c] - U[a]; r = u1[:, 0] * u2[:, 1] - u2[:, 0] * u1[:, 1]; r = np.where(np.abs(r) < 1e-14, 1e-14, r); s = (e1 * u2[:, 1:] - e2 * u1[:, 1:]) / r[:, None]; t = (e2 * u1[:, :1] - e1 * u2[:, :1]) / r[:, None]; ar = np.linalg.norm(np.cross(e1, e2), axis=1)[:, None]; s, t = unit(s) * ar, unit(t) * ar; o, q = np.zeros_like(V), np.zeros_like(V)
    for k in (a, b, c):
        for i in range(3): o[:, i] += np.bincount(k, s[:, i], len(V)); q[:, i] += np.bincount(k, t[:, i], len(V))
    T = o - N * (o * N).sum(1, keepdims=True); bad = np.linalg.norm(T, axis=1) < 1e-12; T[bad] = np.cross(N[bad], [0, 1, .013]); T = unit(T); w = np.where((np.cross(N, T) * q).sum(1) < 0, -1., 1.); return np.c_[T, w]
def square(T, N):
    """the ways at right angles to the leans again (a lean changed since, or none at all): Godot packs the two together as one turn, and of a pair that is not square it makes, near half a turn, one that points anywhere (bright scratches on her shoulder blades)"""
    T = np.where(np.isfinite(T), T, 0.); t = T[:, :3] - N * (T[:, :3] * N).sum(1, keepdims=True); no = np.linalg.norm(t, axis=1) < 1e-3; t[no] = np.cross(N[no], np.where(np.abs(N[no, :1]) > .8, [[0., 1., 0.]], [[1., 0., 0.]])); return np.c_[unit(t), np.where(T[:, 3] < 0, -1., 1.)]
def four(W_):
    """the four strongest of a point's bones, without a jump where one takes another's place: the fifth's share is taken off all four"""
    i = np.argsort(-W_, 1)[:, :5]; v = np.take_along_axis(W_, i, 1); w = np.clip(v[:, :4] - v[:, 4:5], 0, None); return i[:, :4], w / np.maximum(w.sum(1, keepdims=True), 1e-9)
UP = (-.80, -.20); FILL = (-.92, -.66)   # (how far down the upper arm points where the lift of the shoulder begins to go, where it is gone; and where the hollow behind the armpit begins to fill, where it is full)
SEEN = (34, 6, 11, 16, 22, 3); HOW = .6   # (six of the solved poses: arms up before her and straight up, an arm across, forward, back, a leg drawn up)
def seen(V, Wb, tab, so, rows=slice(None)):
    """where the points lie in those poses, as the game draws them. A net is thinned by these too and not only by how she lies at rest: a shoulder that is flat at rest has a deep valley beside the strap when the arm is up, and a wide triangle laid across it hid the strap"""
    return np.hstack([VS.put(V[rows] + sum(np.einsum('k,nkj->nj', so.p['out'][g]['a'][p], tab[g][0][rows]) for g in REG + JNT) + np.einsum('k,nkj->nj', so.caps[p], tab['caps'][0][rows]), *VS.blend(Wb[rows], so.M[p])) for p in SEEN])
def ladder(V, F, N, ns, lock=None, at=None, aw=(), err=(.00004, .0015, .008), pz=None):
    """three finenesses out of the same points, and a fourth, light one (the second's, with six in ten of its triangles) for the web version, the app and 낮음"""
    a = np.c_[N] if at is None else np.c_[N, at]; w = [.0012] * 3 + list(aw); o = []; f = F; L = np.ptp(V, axis=0).max(); wz = [] if pz is None else [HOW / L] * pz.shape[1]; a = a if pz is None else np.c_[a, pz]
    for n, e, i in zip(ns, err, range(3)): f, d = (f, 0) if n is None else simp(V, f, a, [k * (1, 1.6, 2.5)[i] for k in w] + wz, n, 0, lock if i == 0 else None, e / L); o.append(f)
    o.append(o[1] if len(o[1]) < 1200 else simp(V, o[1], a, [k * 2 for k in w] + wz, int(len(o[1]) * .6), 0, None, .004 / L)[0]); return o
def round_chin(X, F, Q, c):
    """her chin round under its point: it had a ledge there"""
    import grown as GR; il = BP.islands()[Q]; inn = np.zeros(len(X), bool); inn[np.unique(F[il == BP.MOUTH])] = True; return GR.fair(X, B.edges(F), SS(.022, .009, np.linalg.norm(X - (np.array(c) + [0, -.0012, -.002]), axis=1)) * ~inn, .0056)
def spread(X, F, Q, at, r):
    """where the net is drawn together in a row (the middle of her chin, the backs of her wrists) its points moved apart along the skin they lie on"""
    import trimesh; il = BP.islands()[Q]; n = len(X); inn = np.zeros(n, bool); inn[np.unique(F[il == BP.MOUTH])] = True; E = B.edges(F); X = X.copy()
    for c in at:
        d = np.linalg.norm(X - c, axis=1); w = SS(r, r * .55, d) * ~inn; g = np.flatnonzero(w > 0); fc = F[(d[F] < r * 1.6).all(1) & (il != BP.MOUTH)]; M = trimesh.Trimesh(X.copy(), B.tri(fc), process=False); e = E[np.isin(E, g).any(1) & ~inn[E].any(1)]
        for k in range(120):
            m, q = np.zeros((n, 3)), np.zeros(n)
            for i, j in ((0, 1), (1, 0)): np.add.at(m, e[:, i], X[e[:, j]]); np.add.at(q, e[:, i], 1)
            X[g] += (w[g] * .6)[:, None] * (m[g] / np.maximum(q[g], 1)[:, None] - X[g])
            if k % 4 == 3: X[g] = trimesh.proximity.closest_point(M, X[g])[0]
        l = np.linalg.norm(X[e[:, 0]] - X[e[:, 1]], axis=1); print('spread at', np.round(np.array(c) * 1e3, 1).tolist(), len(g), 'points; edges now %.2f..%.2f mm' % (l.min() * 1e3, l.max() * 1e3))
    return X
SS = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))
def even(A, F, k=2):
    """the net's own rows (every other one a hair higher) taken out: what is as fine as the net goes, what is broader stays"""
    E = B.edges(F); n = len(A); c = np.maximum(np.bincount(E.ravel(), minlength=n), 1)[:, None]
    def mean(P): return np.stack([np.bincount(E[:, 0], P[E[:, 1], j], n) + np.bincount(E[:, 1], P[E[:, 0], j], n) for j in range(3)], 1) / c
    for _ in range(k): A = A + .5 * (mean(A) - A); A = A - .53 * (mean(A) - A)
    return A
def slim(X, P):
    """her jaw narrower toward the chin and her ears standing out a little more, as the picture from the front has them"""
    X = X.copy(); y, z = X[:, 1], X[:, 2]; X[:, 0] *= 1 - .15 * SS(.556, .510, y) * SS(.472, .492, y) * SS(.026, .078, z)
    u = LK.unit(P - LK.C0); off = np.linalg.norm(P - LK.C0, axis=1) - LK.rs_(u); m = (np.abs(P[:, 0]) > .058) & (P[:, 1] > .53) & (P[:, 1] < .665) & (P[:, 2] < .06); w = SS(.0010, .0075, off) * m; e = w > .5; z0 = np.quantile(X[e, 2], .97) - .006; x0 = np.abs(X[e, 0]).min() + .001; a = np.radians(15) * w; sd = np.sign(X[:, 0]); dx, dz = np.abs(X[:, 0]) - x0, np.minimum(X[:, 2] - z0, 0); print('ears', e.sum(), 'points, turned about', round(float(x0 * 1e3), 1), round(float(z0 * 1e3), 1), 'their edge out by %.1f mm' % ((-dz * np.sin(a))[e].max() * 1e3)); X[:, 0] += sd * (-dz * np.sin(a) - np.maximum(dx, 0) * (1 - np.cos(a))); X[:, 2] += dz * (np.cos(a) - 1) + np.maximum(dx, 0) * np.sin(a) * .5
    return X
def arms(X, F):
    """her arms drawn smooth from below the shoulder to the wrist: where what the pictures show of them met what they do not, a fold ran down the inside of each forearm"""
    import grown as GR; J = PO.joints(np.load(W + 'head4.npz')['V'].astype(float)); w = np.zeros(len(X)); rd = np.full(len(X), 1.)
    for s in ('.L', '.R'):
        a, e, h = (J[B.JI[n + s]] for n in ('ua', 'fa', 'hand')); k = 1 if s == '.L' else -1
        def by(p, q):
            u = q - p; L = np.linalg.norm(u); u = u / L; t = np.clip((X - p) @ u, 0, L); return np.linalg.norm(X - p - t[:, None] * u, axis=1), (X - p) @ u, L
        d1, t1, L1 = by(a, e); d2, t2, L2 = by(e, h); m = (X[:, 0] * k > .10) & (np.minimum(d1, d2) < .062); up = d1 < d2; q = np.where(up, SS(.055, .095, t1), SS(L2 - .004, L2 - .030, t2)); near = np.exp(-(np.linalg.norm(X - e, axis=1) / .034) ** 2 / 2); w = np.where(m, q * (1 - .82 * near), w)
    Y_ = GR.fair(X, B.edges(F), np.clip(w, 0, 1), .0115); E_ = B.edges(F); cn = np.maximum(np.bincount(E_.ravel(), minlength=len(X)), 1).astype(float)
    # each of the four long parts laid on a round of its own: how far from its middle line, told by few waves about it and slow ones along it (three for a forearm, two for an upper arm: outlines alone had made that three-cornered, and lifted, a furrow ran down the inside of it); the net's points spread evenly on that
    for s in ('.L', '.R'):
        a, e, h = (J[B.JI[n + s]] for n in ('ua', 'fa', 'hand')); k = 1 if s == '.L' else -1
        for p, q, t0, t1, t2, t3 in ((e, h, .004, .030, -.030, -.004), (a, e, .060, .095, -.034, -.008)):
            u = q - p; L = np.linalg.norm(u); u = u / L; f = np.cross(u, [0, 0, 1.]); f /= np.linalg.norm(f); g = np.cross(u, f); r = Y_ - p; t = r @ u; oth = np.linalg.norm(Y_ - (a if p is e else h), axis=1); g_ = np.flatnonzero((X[:, 0] * k > .10) & (t > t0) & (t < L + t3) & (np.linalg.norm(r - t[:, None] * u, axis=1) < .062)); hh = np.linspace(t0, L + t3, 15); x, y = r @ f, r @ g; mid = np.array([[(lambda v: (v.min() + v.max()) / 2 if len(v) else 0.)(c[g_][np.abs(t[g_] - z) < .008]) for c in (x, y)] for z in hh]); pc = [np.polyfit(hh, m, 3) for m in mid.T]
            cx = lambda z: np.polyval(pc[0], np.clip(z, t0, L + t3)); cy = lambda z: np.polyval(pc[1], np.clip(z, t0, L + t3)); th = np.arctan2(y - cy(t), x - cx(t)); ra = np.hypot(x - cx(t), y - cy(t)); nk = max(int((L + t3 - t0) / .036), 3); wd = (L + t3 - t0) / nk
            def basis(z, o): v = np.clip((z - t0) / wd, 0, nk - 1e-4); T = np.stack([(lambda d: np.where(d < 1, 2 / 3 - d ** 2 + d ** 3 / 2, np.where(d < 2, (2 - d) ** 3 / 6, 0.)))(np.abs(v - j)) for j in range(-1, nk + 2)], 1); H = np.stack([np.ones(len(z))] + [fn(m * o) for m in range(1, 4 if p is e else 3) for fn in (np.cos, np.sin)], 1); return (T[:, :, None] * H[:, None]).reshape(len(z), -1)
            A = basis(t[g_], th[g_]); wt = np.ones(len(g_))
            for _ in range(4): M_ = A.T @ (A * wt[:, None]) + 1e-3 * np.eye(A.shape[1]); co = np.linalg.solve(M_, A.T @ (wt * ra[g_])); er = ra[g_] - A @ co; wt = 1 / (1 + (er / .0012) ** 2)
            c_, s_, z_ = np.cos(th), np.sin(th), t.copy(); wg = np.zeros(len(X)); wg[g_] = SS(t0, t1, t[g_]) * SS(L + t3, L + t2, t[g_]); inn = np.flatnonzero(wg > 0); e2 = E_[np.isin(E_, inn).any(1)]
            for _ in range(60):
                for v in (c_, s_, z_): m = np.bincount(e2[:, 0], v[e2[:, 1]], len(X)) + np.bincount(e2[:, 1], v[e2[:, 0]], len(X)); v[inn] += .5 * wg[inn] * (m[inn] / cn[inn] - v[inn])
            o = np.arctan2(s_[g_], c_[g_]); z = z_[g_]; R_ = basis(z, o) @ co; new = p + u * z[:, None] + f * (cx(z) + np.cos(o) * R_)[:, None] + g * (cy(z) + np.sin(o) * R_)[:, None]; Y_[g_] += (new - Y_[g_]) * wg[g_, None]; print('  ', s, 'round: off by median %.2f 99%% %.2f mm' % (np.median(np.abs(er)) * 1e3, np.percentile(np.abs(er), 99) * 1e3))
    d = np.linalg.norm(Y_ - X, axis=1); print('arms drawn smooth:', int((w > .01).sum()), 'points, by 99%% %.1f mm, most %.1f' % (np.percentile(d[w > .5], 99) * 1e3, d.max() * 1e3)); return Y_
def throat(X, F):
    """where the long muscle of the neck comes out under the corner of the jaw there was a finger's pit, and in front, under her chin, furrows two millimetres deep that a lamp drew as fingers: the pictures have one smooth neck there"""
    import grown as GR; r = np.linalg.norm((X * np.where(X[:, :1] < 0, [-1, 1, 1], [1, 1, 1]) - [.035, .493, .040]) * [1, .62, .9], axis=1); o = GR.fair(X, B.edges(F), SS(.027, .011, r), .013); o = GR.fair(o, B.edges(F), SS(1., .45, np.linalg.norm((o - [0, .483, .062]) / [.036, .028, .030], axis=1)), .009); print('her neck drawn smooth, most %.1f mm' % (1e3 * np.linalg.norm(o - X, axis=1).max())); return o
def calm(D, F, w, bl, X):
    """a way of her skin (or the skin itself) made to change slowly over it where w is: waves shorter than about 2 pi * bl gone, as fair in grown.py; how far the points lie apart is told by X"""
    import scipy.sparse as sp, scipy.sparse.linalg as sl; E = B.edges(F); n = len(X); i, j = E.T; A = sp.coo_matrix((np.ones(2 * len(E)), (np.r_[i, j], np.r_[j, i])), (n, n)).tocsr(); dg = np.maximum(np.asarray(A.sum(1)).ravel(), 1); L = sp.diags(1 / dg) @ A - sp.identity(n); le = np.linalg.norm(X[i] - X[j], axis=1); el = np.maximum(np.bincount(np.r_[i, j], np.r_[le, le], n) / dg, 1e-6); g = np.flatnonzero(w > .0001); near = np.unique(np.r_[g, A[g].indices]); K = sp.diags(np.sqrt(w[near]) / el[near] ** 2 * bl ** 2) @ L[near]; lu = sl.splu((K[:, g].T @ K[:, g] + sp.identity(len(g))).tocsc()); bo = np.setdiff1d(np.arange(n), g); o = D.copy()
    for c in range(3): o[g, c] = lu.solve(D[g, c] - K[:, g].T @ (K[:, bo] @ D[bo, c]))
    return o
FACED = []   # (where the skin of her cheeks, jaw and chin is, and what lies inside her mouth: told once, by body())
def cheeks(X, P, F, Q):
    """her cheeks, jaw and chin one smooth round, as in the pictures: folds stood there where the shade of her locks had been read as shape and where her jaw was made slimmer; and the wings of her nose as wide as in the picture from the front (grown.py had made them wider). P: her as the pictures have her (which points are her ears)"""
    il = BP.islands()[Q]; inn = np.zeros(len(X), bool); inn[np.unique(F[il == BP.MOUTH])] = True; eye = np.load(W + 'head4.npz')['eye'].astype(float); x, y, z = X.T; ax = np.abs(x); far = lambda c, r: np.linalg.norm((X - c) / r, axis=1); w = SS(.95, 2.2, far([0, .5345, .131], [.0270, .0115, .030])) * SS(.95, 2.2, far([0, .569, .135], [.0165, .0185, .030])) * SS(.018, .046, np.linalg.norm(np.c_[ax, y, z] - eye, axis=1)) * SS(.612, .570, y) * SS(.458, .490, y) * SS(-.004, .034, z)
    off = np.linalg.norm(P - LK.C0, axis=1) - LK.rs_(LK.unit(P - LK.C0)); ear = np.flatnonzero((np.abs(P[:, 0]) > .058) & (P[:, 1] > .53) & (P[:, 1] < .665) & (P[:, 2] < .06) & (off > .0025)); w = w * SS(.004, .016, cKDTree(X[ear]).query(X)[0]) * (ax < .09); w[inn] = 0; FACED[:] = [w, inn]; o = calm(X, F, w ** 3, .0085, X); n = SS(1.15, .55, np.hypot(x / .030, (y - .5625) / .018)) * SS(.112, .124, z) * ~inn; o[:, 0] *= 1 - .045 * n; d = np.linalg.norm(o - X, axis=1); print('her cheeks and jaw drawn smooth: most %.2f mm, at the point of her chin %.2f' % (d.max() * 1e3, d[np.argmin(np.linalg.norm(X - [0, .5, .127], axis=1))] * 1e3)); return o
def fuller(X, s):
    """a smile that leaves the flesh beside her chin where it is: drawn back and in with the corners of her mouth it left her chin standing out as a wedge"""
    x, y, z = X.T; ax, sg = np.abs(x), np.sign(x); w = SS(.535, .519, y) * SS(.484, .498, y) * SS(.054, .040, ax) * SS(0, .03, z) * ~FACED[1]; o = s.copy(); o[:, 0] += sg * np.maximum(-s[:, 0] * sg, 0) * w; o[:, 2] -= s[:, 2] * np.where(s[:, 2] < 0, .70, .60) * w; o[:, 1] *= 1 - .40 * w * SS(.004, .016, ax); return o
def smiles(X, F, d):
    """a smile's way shared out evenly over cheeks and chin (they stood in facets from the corners of her mouth down), and what is left of an edge drawn smooth over the smiling face itself"""
    d = {**d, 'smile': fuller(X, d['smile'])}; w = FACED[0]; a = 1.13, .84; b = 1.15, .85, .73; k = lambda o: {**d, **o}; s, g = calm(d['smile'], F, w ** 2, .012, X), calm(d['grin'], F, w ** 2, .012, X); q = X + a[0] * s + a[1] * d['cheek']; s = s + (calm(q, F, w ** 3, .005, X) - q) / a[0]; q = X + b[0] * s + b[1] * d['cheek'] + b[2] * g; g = g + (calm(q, F, w ** 3, .005, X) - q) / b[2]; print('her smiles shared out: changed by most %.2f and %.2f mm' % (np.linalg.norm(s - d['smile'], axis=1).max() * 1e3, np.linalg.norm(g - d['grin'], axis=1).max() * 1e3)); return k(dict(smile=s, grin=g))
def body():
    X, P, F, U, Q, _ = C.load(2); z3 = np.load(W + 'whole3.npz'); X3 = even(z3['X'].astype(float), z3['F']); N = B.normals(X3, B.tri(z3['F']))[:len(X)]; X = spread(X3[:len(X)], F, Q, ([0, .5021, .1276], [.3997, .1324, .1334], [-.3997, .1324, .1334]), .017); X = round_chin(X, F, Q, [0, .5021, .1276]); X = spread(X, F, Q, ([0, .5021, .1276],), .020); X = round_chin(X, F, Q, [0, .5021, .1276]); mv = np.linalg.norm(X - X3[:len(X)], axis=1) > 1e-7; mv[np.unique(F[mv[F].any(1)])] = True; N = np.where(mv[:, None], B.normals(X, B.tri(F)), N); jn = [i for i, m in enumerate(B.JN) if m in ('neck', 'neck2')] if hasattr(B, 'JN') else [B.JI['neck'], B.JI['neck2']]; thin = np.asarray(C.load(2)[5][:, jn].sum(1)).ravel(); X[:, 0] *= 1 - .075 * SS(.05, .95, thin); X0_ = X; X = slim(X, P); X = cheeks(throat(arms(X, F), F), P, F, Q); X, _ = UF.unfold(X, F, (lambda il: (il != BP.MOUTH) & ~LO.pocket()[Q])(BP.islands()[Q])); mv = np.linalg.norm(X - X0_, axis=1) > 1e-6; mv[np.unique(F[mv[F].any(1)])] = True; N = np.where(mv[:, None], B.normals(X, B.tri(F)), N); N = even(N, F, 1); N /= np.linalg.norm(N, axis=1, keepdims=True); f = B.read()[4]['body']; S, PL, _, _ = WH.matrix(2); hem = np.load(W + 'hem3.npy'); vis = BP.visible(X, F, Q, hem); return X, N, F, U, Q, S.tocsr(), PL.tocsr(), vis
def sill(X, F, d, r0=.0015, r1=.0045, n=12):
    """at the lower rim of her nostrils the skin of the lip, drawn up in a smile, folded over itself (a tick under her nose): there the smiling skin is drawn smooth"""
    c = np.linalg.norm(np.c_[np.abs(X[:, 0]) - .0056, X[:, 1] - .5520, X[:, 2] - .1385], axis=1); far = np.flatnonzero(c < r1 + .002); w = SS(r1, r0, c[far])[:, None]; ix = np.full(len(X), -1); ix[far] = np.arange(len(far)); T3 = B.tri(F); T_ = T3[(ix[T3] >= 0).all(1)]; e = np.unique(np.sort(np.vstack([T_[:, [0, 1]], T_[:, [1, 2]], T_[:, [2, 0]]]), 1), axis=0); l = 1 / np.maximum(np.linalg.norm(X[e[:, 0]] - X[e[:, 1]], axis=1), 5e-5); a, b = ix[e[:, 0]], ix[e[:, 1]]; A = sp.coo_matrix((np.r_[l, l], (np.r_[a, b], np.r_[b, a])), (len(far),) * 2).tocsr(); g = np.asarray(A.sum(1)).ravel()[:, None]
    def even_(P):
        q = P[far].copy()
        for _ in range(n): q = q + w * (A @ q / g - q)
        P = P.copy(); P[far] = q; return P
    P1 = even_(X + d['smile']); P2 = even_(P1 + .8 * d['grin']); d = dict(d); d['smile'], d['grin'] = P1 - X, (P2 - P1) / .8; return d
def shifts(X, S, F, fl):
    """for the fine body: {group: (places, leans)}; the face's sixteen in two groups"""
    F3 = B.tri(F); N0 = B.normals(X, F3); d = smiles(X, F, sill(X, F, LO.carried(X, S))); near = np.flatnonzero(max((np.linalg.norm(q, axis=1) for q in d.values()), key=lambda a: (a > 1e-6).sum()) > -1); o = {}
    for g, names in (('face', FACE[:8]), ('face2', FACE[8:])): e = np.stack([d[n] for n in names], 1); ln = np.stack([(B.normals(X + d[n], F3) - N0) * (np.linalg.norm(d[n], axis=1) > 1e-7)[:, None] if np.abs(d[n]).max() > 0 else np.zeros_like(X) for n in names], 1); o[g] = (e, ln)
    for r in REG + JNT: o[r] = (fl['e_' + r].astype(float), fl['n_' + r].astype(float))
    return o, d
def folds(X, F, Q, d):
    """none of the ways she moves her mouth may fold the skin of her chin over itself (it did where the skin under the jaw stayed behind)"""
    T = B.tri(F[BP.islands()[Q] != BP.MOUTH]); m = X[T].mean(1); T = T[(np.abs(m[:, 0]) < .055) & (m[:, 1] > .46) & (m[:, 1] < .522) & (m[:, 2] > .05)]; fn = lambda P: unit(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])); n = fn(X)
    o = {k: float(np.degrees(np.arccos(np.clip((fn(X + d[k]) * n).sum(1), -1, 1))).max()) for k in ('open', 'round', 'smile', 'grin', 'ee', 'pout', 'sad', 'press')}; print('the skin of her chin turns by most', {k: round(v) for k, v in o.items()}, 'degrees'); assert max(o.values()) < 80, o
def sack(v, F, Q, S, X):
    """the mouth's inside drawn in, away from cheeks and chin: a moving lip never lays it bare (v: the points as they are drawn; X: all of them at rest)"""
    import filmed as FI, scipy.sparse.csgraph as cg; from loops import both as LB
    G = FI.net()[3]; d = cg.dijkstra(G, indices=LB(7264, 7265)[0], min_only=True); d = np.where(np.isfinite(d), d, .1); d = S @ np.minimum(d, .1)[:S.shape[1]]; il = BP.islands()[Q]; q = np.zeros(len(X), bool); q[F[il == BP.MOUTH]] = True; q[F[il != BP.MOUTH]] = False; k = SS(.0015, .008, d) * q; o = v.copy(); o[:, 0] *= 1 - .20 * k; o[:, 2] -= .0036 * k; lo = q & (o[:, 1] < .520); o[lo, 1] = .520 - (.520 - o[lo, 1]) * (1 - .72 * k[lo]); return o
def skin(bd, sh, fl):
    X, N, F, U, Q, S, PL, vis = bd; il = BP.islands()[Q]; hd = vis & ((il == BP.HEAD) | (il == BP.MOUTH)); bo = vis & ~hd; out = []; eye = np.load(W + 'head4.npz')['eye']; s_, dk, up_ = scalp(X, bd); hem = np.load(W + 'hem3.npy').astype(float); under = SS(3.0, 11, hem) * .0022 + sh['vest'].sunk; N = unit(N + B.normals(X - N * sh['vest'].sunk[:, None], B.tri(F)) - B.normals(X, B.tri(F))); X1 = X - N * under[:, None]; got = []; o = 0
    for name, m in (('face', hd), ('skin', bo)):
        f = F[m]; mouth = (il[m] == BP.MOUTH)
        if name == 'face': uv = C.headuv(U[m]); uv[mouth] = [.5, .25]
        else: uv, _ = BP.places(U[m], il[m])
        key = np.round(uv.reshape(-1, 2) * 200000).astype(np.int64); mo = np.repeat(mouth, 4); k = np.unique(np.c_[f.ravel(), key, mo], axis=0, return_index=True, return_inverse=True); i, inv = k[1], np.asarray(k[2]).ravel(); src = f.ravel()[i]; quad = inv.reshape(-1, 4); got.append((name, src, B.tri(quad), mo[i], uv.reshape(-1, 2)[i])); o += len(src)
    Xr = X1 + up_; k_ = np.linalg.norm(up_, axis=1) > 1e-6; Nr = B.normals(Xr, B.tri(F)); N1 = np.where(k_[:, None], Nr, N); src = np.concatenate([g[1] for g in got]); n0 = len(got[0][1]); T3 = np.vstack([got[0][2], got[1][2] + n0]); Uv = np.vstack([got[0][4], got[1][4]]); wh = np.arange(len(src)) >= n0; V = Xr[src]; Nn = N1[src]; both = np.zeros(len(X), bool); both[np.intersect1d(got[0][1], got[1][1])] = True
    e_ = np.minimum(np.linalg.norm(V - eye, axis=1), np.linalg.norm(V - eye * [-1, 1, 1], axis=1)); lp = np.linalg.norm(V - [0, .5338, .134], axis=1); lock = ((e_ < .021) | (lp < .026)).astype(np.uint8); join = both[src].astype(np.uint8); uw = np.where(wh[:, None], 1.2, 1.) * Uv; big = np.where(wh, 1., 1.)[:, None]
    so = sh['vest'].so; pz = seen(shoulder(Xr, N1)[0], so.W77, sh, so, src); L = np.ptp(V, axis=0).max(); at = np.c_[Nn, uw, pz]; wz = [HOW / L] * pz.shape[1]
    F0, e0 = simp(V, T3, at, [.0012] * 3 + [.02, .02] + wz, 300000, 0, lock | join, .00005 / L); F1, _ = simp(V, F0, at, [.0019] * 3 + [.03, .03] + wz, 32000, 0, join, .0015 / L); F2, _ = simp(V, F1, at, [.003] * 3 + [.05, .05] + wz, 7000, 0, None, .008 / L); F4, _ = simp(V, F1, at, [.0024] * 3 + [.04, .04] + wz, 18000, 0, join, .004 / L)
    for (name, sr, t3, isin, uv), lo in zip(got, (0, n0)):
        n = len(sr); of = lambda f: f[(f[:, 0] >= lo) & (f[:, 0] < lo + n)] - lo; Fs = [of(f) for f in (F0, F1, F2, F4)]; v = V[lo:lo + n]; nn = Nn[lo:lo + n]; blue = dk[sr] if name == 'face' else np.maximum(np.clip(-hem[sr] / 25., 0, 1), VS.holes(X)[sr]); v = np.where(isin[:, None], v + (sack(X, F, Q, S, X) - X)[sr], v); T = tangents(v, nn, uv, t3); like = None
        if name == 'face':   # (the face and the body's skin meet in the very same points, but the game rounds each one's places to a grid of its own: between them single dots of the dark within shone through. The face goes on under the body's skin: that one's first row of triangles, sunk)
            row = [f[(f >= n0).all(1) & join[f].any(1)] for f in (F0, F1, F2, F4)]; row[2] = row[2][:0]; k = np.unique(np.concatenate([r.ravel() for r in row])); on = join[k].astype(bool); j0 = np.flatnonzero(join[:n0]); j0 = j0[np.unique(sr[j0], return_index=True)[1]]; to = np.zeros(len(V), int); to[k[on]] = j0[np.searchsorted(sr[j0], src[k[on]])]; assert (sr[to[k[on]]] == src[k[on]]).all(); k = k[~on]; to[k] = n + np.arange(len(k)); near = j0[cKDTree(v[j0]).query(V[k])[1]]
            Fs = [np.vstack([a, to[r]]) for a, r in zip(Fs, row)]; v = np.vstack([v, V[k] - Nn[k] * .0004]); nn = np.vstack([nn, Nn[k]]); uv = np.vstack([uv, uv[near]]); T = np.vstack([T, T[near]]); blue = np.r_[blue, blue[near]]; isin = np.r_[isin, np.zeros(len(k), bool)]; sr = np.r_[sr, src[k]]; like = (n + np.arange(len(k)), near); print('the face goes on under the skin of her neck:', len(k), 'points,', [len(r) for r in row], 'triangles')
        out.append(Piece(name, name, v, nn, uv, fl['bone'][sr], fl['share'][sr], Fs, np.where(isin, 1, 0), blue, None, {g: sh[g] for g in sh if g != 'vest'}, sr, T)); out[-1].like = like; say(name, len(v), 'points', [len(a) for a in Fs])
    return out
def scalp(X, bd):
    """how dark the head's skin is with the roots of her hair and how far it is raised under it (never so high as the lowest strand over it), for the grown head (the locks were traced on the head as the pictures have it)"""
    P = np.load(W + 'whole2.npz')['P'].astype(float); h = P[:, 1] > .50; s = np.full(len(X), -.1); dk = np.zeros(len(X)); up = np.zeros_like(X); s[h], dk[h], up[h] = LK.scalp(P[h]); up *= .95; far = np.linalg.norm(up, axis=1); k = np.flatnonzero(far > 1e-6); L = np.load(W + 'locks.npz'); m = L['kind'] <= 2; from scipy.interpolate import CubicSpline as CS; t = np.linspace(0, 1, 61); G = CS(np.linspace(0, 1, 16), L['p'][m], axis=1)(t); H_ = CS(np.linspace(0, 1, 16), L['h'][m], axis=1)(t); G = G[:, :].reshape(-1, 3); H_ = H_.reshape(-1); d_ = up[k] / far[k, None]
    tr = cKDTree(G); room = np.full(len(k), 1.)
    for a in np.arange(0, .034, .003):   # (walking out from the skin: the first strands near the line)
        q = X[k] + d_ * a; dd, ii = tr.query(q, k=6); r = G[ii] - X[k][:, None]; al = (r * d_[:, None]).sum(2); si = np.linalg.norm(r - al[..., None] * d_[:, None], axis=2); hit = np.where((si < .0045) & (al > -.004), al - H_[ii] * .9, 1.); room = np.minimum(room, hit.min(1))
    new = np.clip(np.minimum(far[k], room - .0012), 0, None); f_ = np.zeros(len(X)); f_[k] = new; E_ = B.edges(bd[2]); c = np.bincount(E_.ravel(), minlength=len(X)).astype(float)
    for _ in range(14): a = np.zeros(len(X)); np.add.at(a, E_[:, 0], f_[E_[:, 1]]); np.add.at(a, E_[:, 1], f_[E_[:, 0]]); a /= np.maximum(c, 1); q = np.minimum(f_, np.where(far > 1e-6, .5 * f_ + .5 * a, 0)); f_ = q
    print('scalp raised', len(k), 'points; was mean %.1f mm, is %.1f' % (far[k].mean() * 1e3, f_[k].mean() * 1e3)); o = np.zeros_like(X); o[k] = d_ * f_[k, None]; return s, dk, o
def eyes():
    z = np.load(W + 'head4.npz'); out = []
    for sd, b in ((1, 55), (-1, 56)):
        c = z['eye'] * [sd, 1, 1]; V, N, U, F, o = [], [], [], [], 0; Fs = []
        for n in (56, 24, 10): v, nn, u, f = E.ball(c, float(z['rb']), (0, 0, 1), n); V.append(v); N.append(nn); U.append(u); Fs.append(f + o); o += len(v)
        V, N, U = np.vstack(V), np.vstack(N), np.vstack(U); out.append(Piece('eye', 'parts', V, N, U, np.tile([b, 0, 0, 0], (o, 1)), np.tile([1., 0, 0, 0], (o, 1)), Fs, 2, np.full(o, .5 + .5 * sd)))
    return out
def sockets(bd, d):
    """the wet flesh between each lid's own edge and the ball of the eye (the pocket behind her lids is not drawn: past the ball one looked into the dark of the head)"""
    X, F, Q = bd[0], bd[2], bd[4]; pk = LO.pocket()[Q]; z = np.load(W + 'head4.npz'); rb = float(z['rb']); f = F[pk]; e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 3]], f[:, [3, 0]]]); k, inv, c_ = np.unique(np.sort(e, 1), axis=0, return_inverse=True, return_counts=True); e = e[c_[np.asarray(inv).ravel()] == 1]; V, N, U, A, F3, o = [], [], [], [], [], 0; sh = {n: [] for n in FACE}
    for sd in (1, -1):
        c = z['eye'] * [sd, 1, 1]; m = e[X[e[:, 0], 0] * sd > 0]; nx = dict(m.tolist()); lp = [int(m[0, 0])]
        while nx[lp[-1]] != lp[0]: lp.append(nx[lp[-1]])
        assert len(lp) == len(m), 'the edge of the lids is not one ring'; n = len(lp); T = np.array([0, .12, .55, 1.]); rows = lambda L: np.concatenate([L * (1 - t) + (c + unit(L - c) * rb * .972) * t - unit(L - c) * (.0005 * np.sin(np.pi * t)) for t in T]); L0 = X[lp]; v = rows(L0)
        i = np.arange(n); j = np.roll(i, -1); q = np.concatenate([np.c_[i + a * n, j + a * n, j + (a + 1) * n, i + (a + 1) * n] for a in range(len(T) - 1)]); q = B.tri(q); nn = B.normals(v, q); fl_ = (nn[:n] * (L0.mean(0) - L0)).sum() < 0;   # (they look into the opening)
        q = q[:, ::-1] if fl_ else q; nn = -nn if fl_ else nn
        for g in FACE: sh[g].append(rows(L0 + d[g][lp]) - v)
        V.append(v); N.append(nn); F3.append(q + o); A.append(ss(.004, -.010, (v[:, 0] - c[0]) * sd)); o += len(v)
    V, N, A, F3 = np.vstack(V), np.vstack(N), np.concatenate(A), np.vstack(F3); n = len(V); e_ = lambda names: (np.stack([np.vstack(sh[k]) for k in names], 1), np.zeros((n, 8, 3))); say('sockets', n)
    return [Piece('socket', 'parts', V, N, np.full((n, 2), .5), np.tile([B.JI['head'], 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1)), [F3, F3, F3[:0]], 18, None, A, {'face': e_(FACE[:8]), 'face2': e_(FACE[8:])})]
def mouth(sh):
    out = []; head = B.JI['head']
    for p in MO.make():
        V, F3 = p['X'].copy(), B.tri(p['F']); q_ = V[:, 1] < .515; V[q_, 1] = .515 - (.515 - V[q_, 1]) * .30; N = B.normals(V, F3); n = len(V); lin = p['col']; srg = C.srgb(np.clip(lin, 0, 1)); e = lambda names: (np.stack([p['sh'].get(k, np.zeros_like(V)) if k not in ('blink', 'lids', 'blinkL') else np.zeros_like(V) for k in names], 1), np.zeros((n, len(names), 3))); Fs = ladder(V, F3, N, (None, 2600, 700) if p['name'] == 'teeth' else (None, 700, 200), err=(1, .003, .01)); kind = np.where(p['tooth'], 3, 4) if p['name'] == 'teeth' else np.full(n, 5)
        out.append(Piece(p['name'], 'parts', V, N, np.zeros((n, 2)), np.tile([head, 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1)), Fs, kind, np.clip(srg[:, 1] / np.maximum(srg[:, 0], .01), 0, 1), np.clip(srg.max(1), 0, 1), {'face': e(FACE[:8]), 'face2': e(FACE[8:])})); say(p['name'], n, [len(a) for a in Fs])
    return out
def lashes(bd, d):
    X, S, PL = bd[0], bd[5], bd[6]; z = np.load(W + 'head4.npz'); rb = float(z['rb']); V, F, U, A, Sd, Up, Nr, o, Fs = [], [], [], [], [], [], [], 0, []
    for lv in range(3): x, f, u, near, a, sd, up = LA.make(X, S, PL, lv, NX=bd[1]); V.append(x); Fs.append(f + o); U.append(u); Nr.append(near); A.append(a); Sd.append(sd); Up.append(up); o += len(x)
    V, U, Nr, A, Sd, Up = (np.concatenate(q) for q in (V, U, Nr, A, Sd, Up)); N = np.zeros_like(V)
    for f in Fs: k = np.unique(f); q = B.normals(V, f); N[k] = q[k]
    sh = {n: d[n][Nr].copy() for n in FACE}; one = np.zeros_like(V); half = np.zeros_like(V)
    for sd in (1, -1): m = Sd == sd; c = z['eye'] * [sd, 1, 1]; rot = lambda w: (lambda q, ca, sa: c + np.stack([q[:, 0], ca * q[:, 1] + sa * q[:, 2], -sa * q[:, 1] + ca * q[:, 2]], 1))(V[m] - c, np.cos(A[m] * w), np.sin(A[m] * w)); one[m] = rot(1.) - V[m]; half[m] = rot(.5) - V[m] - one[m] / 2
    for sd in (1, -1):   # (and each goes with the skin it stands on where that is held off the ball)
        m = Sd == sd; c = z['eye'] * [sd, 1, 1]; x0 = X[Nr[m]] - c; rot = lambda w: np.stack([x0[:, 0], np.cos(A[m] * w) * x0[:, 1] + np.sin(A[m] * w) * x0[:, 2], -np.sin(A[m] * w) * x0[:, 1] + np.cos(A[m] * w) * x0[:, 2]], 1) - x0; one[m] += d['blink'][Nr[m]] - rot(1.); half[m] += d['lids'][Nr[m]] - (rot(.5) - rot(1.) / 2)
    sh['blink'] = one; sh['lids'] = half; sh['blinkL'] = one * (Sd == 1)[:, None]; e = lambda names: (np.stack([sh[k] for k in names], 1), np.zeros((len(V), 8, 3))); say('lashes', len(V), [len(f) for f in Fs]); return [Piece('lash', 'lash', V, N, np.c_[U, Up], np.tile([B.JI['head'], 0, 0, 0], (len(V), 1)), np.tile([1., 0, 0, 0], (len(V), 1)), Fs, 0, U, None, {'face': e(FACE[:8]), 'face2': e(FACE[8:])})]
def borrow(V, N, X, Nx, k=8, r=.004):
    """for points of cloth: which of the body's points they go with, by how much (near, and facing the same way)"""
    d, i = cKDTree(X).query(V, k=k); w = np.exp(-(d / np.maximum(d[:, :1] * 1.2, r)) ** 2) * (.02 + np.clip((Nx[i] * N[:, None]).sum(2), 0, 1)) ** 2; return i, w / w.sum(1, keepdims=True)
def vest(bd, sh, fl):
    """the suit slides over her skin when an arm goes up (vest.py): its own bones, its shifts told by the same weights as the flesh's (ve.table); the skin that comes out from under it is let out again to where it was before it was sunk (sh of the skin itself)"""
    X, Nx, F = bd[:3]; hem = np.load(W + 'hem3.npy').astype(float); W77 = np.zeros((len(X), 77)); np.put_along_axis(W77, fl['bone'].astype(int), fl['share'].astype(float), 1); z = np.load(W + 'sewn.npz'); V, N, T, kd = z['V'].astype(float), z['N'].astype(float), z['T'], z['kind'].astype(int); N = VS.facing(V, N, VS.itself(T, len(V), 9000)); i, w = borrow(V, N, X, Nx, 10, .005); so = VS.Solved(X, W77); ve = VS.Vest(V, N, T, kd, X, Nx, F, hem, W77, i, w, so); F3 = ve.F3
    # nothing small of the flesh's own is told to the cloth
    u = ve.un[0]; ve.table = {}
    for g in REG + JNT:
        o = []
        for a in sh[g]:
            q = a[u].reshape(len(u), -1).copy()
            if np.abs(q).max() > 1e-6: q = ve.even(q)
            b = a.copy(); b[u] = q.reshape(a[u].shape); o.append((b[i] * w[..., None, None]).sum(1))
        ve.table[g] = tuple(o)
    A = {sd: so.p['out']['ua' + sd]['a'] for sd in ('.L', '.R')}; D = {}; Ds = {}; zh = z['hem'].astype(float); soft = np.flatnonzero(kd <= 1); at = {}
    for p in range(so.P):
        S = ve.at(p); at[p] = S; own = (ve.rest(p)[i] * w[..., None]).sum(1); d = ve.shift(S, p); tr = cKDTree(S[soft])
        for sd, (g, near, *_) in ve.side.items():
            D.setdefault(sd, []).append(d[g] - own[g]); n_ = near[(hem[near] > -30) & (np.linalg.norm(X[near] - ve.J[B.JI['ua' + sd]], axis=1) < .20)]; Rt = VS.blend(W77[n_], so.M[p]); y = VS.put(X[n_] + so.rest(p)[n_], *Rt); dd, jj = tr.query(y); now = SS(3.0, 11, zh[soft][jj]) * SS(.014, .007, dd); Ds.setdefault(sd, (n_, []))[1].append(((SS(3.0, 11, hem[n_]) - now) * .0022)[:, None] * Nx[n_])
    for sd in A:
        a = A[sd]; wp = .5 + 3.5 * so.hang[sd]; pi = np.linalg.solve(a.T @ (a * wp[:, None]) + 1e-4 * np.eye(a.shape[1]), a.T * wp); g = ve.side[sd][0]; d = np.stack(D[sd]); e_ = np.einsum('kp,pnj->nkj', pi, d); er = np.linalg.norm(np.einsum('pk,nkj->pnj', a, e_) - d, axis=2) * 1e3; ve.table['ua' + sd][0][g] += e_; print('   the suit about', sd, 'moves most %.0f mm, told within mean %.2f 99%% %.1f most %.1f mm' % (np.linalg.norm(d, axis=2).max() * 1e3, er.mean(), np.percentile(er, 99), er.max()), 'worst pose', int(er.max(1).argmax())); n_, q = Ds[sd]; e2 = np.einsum('kp,pnj->nkj', pi, np.stack(q)); sh['ua' + sd][0][n_] += e2
    # (and what it is told is made even on the cloth itself, along its armholes' edges and away from them; the tapes go where the cloth under them goes)
    VS.ribbon(V, T, kd, zh, [a for g in REG + JNT for a in ve.table[g]])
    kc = np.flatnonzero(kd == 0); ps = np.full(len(V), -1); ps[kc] = np.arange(len(kc)); ec = ps[np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0)]; ec = ec[(ec >= 0).all(1)]; Lc = sp.coo_matrix((np.ones(2 * len(ec)), (np.r_[ec[:, 0], ec[:, 1]], np.r_[ec[:, 1], ec[:, 0]])), (len(kc), len(kc))).tocsr(); cc = np.maximum(np.bincount(ec.ravel(), minlength=len(kc)), 1)[:, None]; wc = .5 * SS(12, 22, zh[kc])[:, None]; tp = np.flatnonzero(kd >= 2); dt, jt = cKDTree(V[kc]).query(V[tp], k=6); wt = 1 / (dt + 2e-4) ** 2; wt /= wt.sum(1, keepdims=True)
    for g in REG + JNT:
        for a in ve.table[g]:
            q = a[kc].reshape(len(kc), -1).copy()
            if np.abs(q).max() < 1e-6: continue
            for _ in range(24): q += wc * (Lc @ q / cc - q)
            a[kc] = q.reshape(a[kc].shape); a[tp] = (a[kc][jt] * wt[..., None, None]).sum(1)
    # how the cloth faces then: leans, out of the places as they are told
    n0 = B.normals(V, T); L_ = {sd: [] for sd in A}
    for p in range(so.P):
        d = sum(np.einsum('k,nkj->nj', so.p['out'][g]['a'][p], ve.table[g][0]) for g in REG + JNT); R, t = VS.blend(ve.W, so.M[p]); n1 = B.normals(VS.put(V + d, R, t), T); q = unit(np.linalg.solve(R + 1e-4 * np.eye(3), n1[:, :, None])[:, :, 0]) - n0
        for g in REG + JNT:
            if g[:2] != 'ua': q = q - np.einsum('k,nkj->nj', so.p['out'][g]['a'][p], ve.table[g][1])
        for sd in A: L_[sd].append(q[ve.side[sd][0]])
    for sd in A: a = A[sd]; wp = .5 + 3.5 * so.hang[sd]; pi = np.linalg.solve(a.T @ (a * wp[:, None]) + 1e-4 * np.eye(a.shape[1]), a.T * wp); g = ve.side[sd][0]; k_ = SS(0, .15, ve.q[g])[:, None, None]; T_ = ve.table['ua' + sd][1]; T_[g] = T_[g] * (1 - k_) + np.einsum('kp,pnj->nkj', pi, np.stack(L_[sd])) * k_
    sh['vest'] = ve; say('the suit laid over her'); return ve
def cloths(bd, sh, fl):
    X, Nx = bd[0], bd[1]; W77 = np.zeros((len(X), 77)); np.put_along_axis(W77, fl['bone'].astype(int), fl['share'].astype(float), 1); out = []
    z = np.load(W + 'sewn.npz'); V, N, F, U, kd = z['V'].astype(float), z['N'].astype(float), z['T'], z['UV'].astype(float), z['kind'].astype(int); ve = sh.pop('vest'); b4, w4 = four(ve.W); cl = ve.table
    Fs = ladder(V, F, N, (None, 17000, 4000), None, np.c_[U[:, 0] * 0 + kd], (.05,), pz=seen(shoulder(V, N)[0], ve.W, cl, ve.so)); out.append(Piece('suit', 'cloth', V, N, U, b4, w4, Fs, 6 + kd, np.clip(z['hem'] / 25., 0, 1), None, cl)); say('suit', len(V), [len(a) for a in Fs])
    z = np.load(W + 'trim.npz'); V, N, F, U, kd, W5 = z['V'].astype(float), z['N'].astype(float), z['T'], z['UV'].astype(float), z['kind'].astype(int), z['W'].astype(float); W7 = np.zeros((len(V), 77)); W7[:, :54] = W5; so = kd == 4; i, w = borrow(V[so], VS.facing(V, N, VS.itself(F, len(V), 1500) & so)[so], X, Nx); W7[so] = (W77[i] * w[..., None]).sum(1); b4, w4 = four(W7); Fs = ladder(V, F, N, (None, 14000, 3200), None, np.c_[U[:, 0] * 0 + kd], (.05,)); U = U.copy(); la = kd == 8; U[la, 1] /= 16.; out.append(Piece('trim', 'cloth', V, N, U, b4, w4, Fs, 6 + kd, None, None, {})); say('trim', len(V), [len(a) for a in Fs])
    # the black band her hair is drawn through
    L = np.load(W + 'locks.npz'); c, ax, ub = L['band'], L['axis'], L['upb']; e2 = np.cross(ax, ub); n1, n2, R1, R2 = 72, 14, .0150, .0044; a, q = np.meshgrid(np.arange(n1) * 2 * np.pi / n1, np.arange(n2) * 2 * np.pi / n2, indexing='ij'); wv = 1 + .05 * np.sin(a * 9 + 2 * np.sin(q)); rad = np.cos(a)[..., None] * ub + np.sin(a)[..., None] * e2; nn = rad * np.cos(q)[..., None] + ax * np.sin(q)[..., None]; V = (c + rad * R1 + nn * (R2 * wv)[..., None] + ax * .0035 * np.cos(2 * a)[..., None] * 0).reshape(-1, 3); g = np.arange(n1 * n2).reshape(n1, n2); qd = np.stack([g, np.roll(g, -1, 0), np.roll(np.roll(g, -1, 0), -1, 1), np.roll(g, -1, 1)], -1).reshape(-1, 4); f = B.tri(qd); N = B.normals(V, f); f = f if (N * nn.reshape(-1, 3)).sum() > 0 else f[:, ::-1]; N = B.normals(V, f); n = len(V)
    out.append(Piece('band', 'cloth', V, N, np.c_[a.ravel() / (2 * np.pi), q.ravel() / (2 * np.pi)], np.tile([B.JI['head'], 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1)), ladder(V, f, N, (None, 500, 160), err=(1, .003, .01)), 17))
    # her parting: a line of her scalp between the roots, now a little broader, now nearly shut
    from scipy.interpolate import CubicSpline as CS; from scipy.ndimage import gaussian_filter1d as gf, maximum_filter1d; g_ = np.random.default_rng(11); P_ = L['part']; m = 120; Q_ = CS(np.linspace(0, 1, len(P_)), P_)(np.linspace(0, 1, m)); up_ = unit(Q_ - [0, .626, .042]); ac = unit(np.cross(unit(np.gradient(Q_, axis=0)), up_)); nz = lambda s_: (lambda q_: q_ / q_.std())(gf(g_.normal(0, 1, m), s_)); hw = .00034 * np.clip(1 + .30 * nz(2.) + .20 * nz(7.), .50, 1.6) * np.interp(np.arange(m), [0, 3, 8, m - 14, m - 5, m - 1], [.3, 1., 1.1, 1.1, .8, .1]); mi_ = Q_ + ac * (.00028 * nz(5.))[:, None] + up_ * np.interp(np.arange(m), [0, 8, m - 20, m - 1], [.0007, .0017, .0017, .0004])[:, None]; Xs = X + scalp(X, bd)[2]; hd_ = np.flatnonzero(X[:, 1] > .60); rise = np.zeros(m)
    for _ in range(3): d_, j_ = cKDTree(Xs[hd_]).query(mi_ + up_ * rise[:, None], k=4); rise = rise + np.clip(.0007 - (((mi_ + up_ * rise[:, None])[:, None] - Xs[hd_[j_]]) * Nx[hd_[j_]]).sum(-1).min(1), 0, .004)
    k_ = np.isin(L['kind'], (1, 2)); q_ = L['p'][k_][:, :3]; t_ = unit(np.gradient(L['p'][k_], axis=1))[:, :3]; a_ = unit(np.cross(t_, L['n'][k_][:, :3])); d_, j_ = cKDTree(Q_).query(q_); e_ = q_ - Q_[j_]; on = (np.abs((e_ * ac[j_]).sum(-1)) - L['w'][k_][:, :3] * np.abs((a_ * ac[j_]).sum(-1)) < .0008) & (d_ < .008); top = np.zeros(m); np.maximum.at(top, j_[on], np.minimum((e_ * up_[j_]).sum(-1)[on], .0045)); first = j_[:, 0][on[:, 0]].min() + 4; high = ((mi_ - Q_) * up_).sum(1); rise = np.maximum(gf(maximum_filter1d(rise, 7), 2., mode='nearest'), gf(maximum_filter1d(top, 9), 2.) + .0003 - high); say('her parting raised over her scalp and the roots beside it: most %.1f mm; it begins at %d of %d' % (1e3 * rise.max(), first, m)); mi_ = mi_ + up_ * rise[:, None]; hw = hw * 1.25 * np.interp(np.arange(m), [first, first + 7], [0., 1.]); V = np.stack([mi_ - ac * hw[:, None], mi_ + ac * hw[:, None]], 1).reshape(-1, 3); i_ = np.arange(first, m - 1) * 2; f = np.r_[np.c_[i_, i_ + 1, i_ + 3], np.c_[i_, i_ + 3, i_ + 2]]; N = np.repeat(up_, 2, 0); f = f if (np.cross(V[f[:, 1]] - V[f[:, 0]], V[f[:, 2]] - V[f[:, 0]]) * N[f[:, 0]]).sum() > 0 else f[:, ::-1]; n = len(V)
    out.append(Piece('parting', 'cloth', V, N, np.c_[np.tile([0., 1.], m), np.repeat(np.linspace(0, 1, m), 2)], np.tile([B.JI['head'], 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1)), [f, f, f], 19, None, np.repeat(np.clip(.036 + .010 * nz(1.6), .016, .06) * np.interp(np.arange(m), [0, 8, 24, 60, m - 20, m - 1], [1.6, 1.3, 1.05, .95, .45, .35]), 2))); return out
class Shade:
    def __init__(s, V, F):
        from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; s.sc = rs.EmbreeScene(robust=1); s.m = TriangleMesh(s.sc, np.ascontiguousarray(V[F], np.float32))
    def __call__(s, X, N, rays=56, far=.09, lift=.0007, seed=1):
        g = np.random.default_rng(seed); n = len(X); t = unit(np.cross(N, np.where(np.abs(N[:, 1:2]) > .9, [[1., 0, 0]], [[0, 1., 0]]))); b = np.cross(N, t); o = np.zeros(n); rot = g.random(n) * 6.2832
        for r in range(rays): u = (r + .5) / rays; ph = rot + r * 2.39996; sn = np.sqrt(u); d = t * (np.cos(ph) * sn)[:, None] + b * (np.sin(ph) * sn)[:, None] + N * np.sqrt(1 - u); q = s.sc.run((X + N * lift).astype(np.float32), d.astype(np.float32), query='DISTANCE'); q = np.where(q > 1e10, far, q); o += np.clip(q / far, 0, 1) ** .5
        return o / rays
def lone(a, Fs):
    """a point whose shade is out of keeping with that of every one of its neighbours (its rays began within a crease) takes theirs: such a one stood as a dark speck on her throat"""
    for F in Fs:
        E_ = B.edges(np.c_[F, F[:, 2]]); E_ = np.r_[E_, E_[:, ::-1]]; n = len(a); lo, hi, s, c = np.full(n, 9.), np.full(n, -9.), np.zeros(n), np.zeros(n); q = a[E_[:, 1]]; np.minimum.at(lo, E_[:, 0], q); np.maximum.at(hi, E_[:, 0], q); np.add.at(s, E_[:, 0], q); np.add.at(c, E_[:, 0], 1); a = np.where((c > 2) & ((a < lo - .08) | (a > hi + .08)), s / np.maximum(c, 1), a)
    return a
def hairs():
    """the locks of the cap and the front as flat ribbons: what shuts the skin in"""
    L = np.load(W + 'locks.npz'); P, N, w, kd = L['p'], L['n'], L['w'], L['kind']; m = kd <= 2; P, N, w = P[m], N[m], w[m]; T = unit(np.gradient(P, axis=1)); a = unit(np.cross(T, N)) * w[..., None]; V = np.stack([P - a, P + a], 2).reshape(-1, 3); n, k = P.shape[:2]; i = (np.arange(n)[:, None] * k + np.arange(k - 1)) * 2; i = i.ravel(); return V, np.r_[np.c_[i, i + 1, i + 3], np.c_[i, i + 3, i + 2]]
def brow(V):
    """how much of the light her front hair takes from her brow: by its edge, most where it falls to her left (how near its locks are)"""
    from scipy.interpolate import CubicSpline as CS
    L = np.load(W + 'locks.npz'); t = np.linspace(0, 1, 91); u = np.linspace(0, 1, 16); m_ = np.isin(L['kind'], (1, 2)); C = CS(u, L['p'][m_], axis=1)(t).reshape(-1, 3); w = np.stack([np.interp(t, u, a) for a in L['w'][m_]]).ravel(); ok = (C[:, 1] < .665) & (C[:, 1] > .590) & (C[:, 2] > .055); C, w = C[ok], w[ok]; up = SS(.598, .612, V[:, 1]) * SS(.055, .070, V[:, 2]); m = np.flatnonzero(up > 0); o = np.zeros(len(V)); tr = cKDTree(C)
    for i, nb in zip(m, tr.query_ball_point(V[m], .024)):   # (the light comes from her left: what hangs there takes more, and farther)
        if len(nb): d = C[nb] - V[i]; far = np.sqrt((np.where(d[:, 0] > 0, d[:, 0] * .85, -d[:, 0] * 2.4)) ** 2 + d[:, 1] ** 2 + (d[:, 2] * .5) ** 2) - w[nb] * .8; o[i] = .64 * np.exp(-(max(far.min(), 0) / .0070) ** 2) * up[i]
    return o
def shoulder(V, N):
    """how she stands with her arms down. The caps of her shoulders a finger's breadth higher, as the pictures have them; and in front of her armpits, where the
    edge of the suit turns in under the arm, half a centimetre nearer to her: its corner stood out beside her chest (a smooth pull at all that lies there: skin, cloth and seams alike)"""
    def D(q): x = np.abs(q[:, 0]); c = np.exp(-(((np.c_[x, q[:, 1:]] - CORNER) / (.016, .017, .020)) ** 2).sum(1) / 2); return np.c_[-.0056 * c * np.sign(q[:, 0]), .0112 * SS(.070, .124, x) * SS(.318, .425, q[:, 1]) * SS(.520, .470, q[:, 1]), -.0022 * c]
    G = np.stack([(D(V + d) - D(V - d)) / 2e-4 for d in np.eye(3) * 1e-4], 2) + np.eye(3); return V + D(V), unit(np.linalg.solve(G.transpose(0, 2, 1), N[:, :, None])[:, :, 0])
CORNER = (.1310, .3490, .0790)   # (where the suit's edge turns in under her arm, her left side, metres)
def taut(V, N, hem):
    """her suit is stretched across her front, as the pictures and the films show it: the light falls on it as on a cloth that spans the hollow in the middle of her chest (the points stay where they are, only the way they face is that of the span; hem: how far from an edge of the suit, millimetres)"""
    from scipy.interpolate import griddata; from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc; f = np.flatnonzero((V[:, 2] > .02) & (N[:, 2] > .02) & (np.abs(V[:, 0]) < .125) & (V[:, 1] > .18) & (V[:, 1] < .41)); st = .002; xs, ys = np.arange(-.112, .1121, st), np.arange(.196, .3961, st); z = griddata(V[f, :2], V[f, 2], tuple(np.meshgrid(xs, ys))); on = np.isfinite(z); q = np.where(on, z, 0.)
    for r, o in zip(q, on):
        h = []
        for i in np.flatnonzero(o):   # (the hull of each level's outline, seen from the front)
            while len(h) > 1 and (r[h[-1]] - r[h[-2]]) * (i - h[-2]) <= (r[i] - r[h[-2]]) * (h[-1] - h[-2]): h.pop()
            h.append(i)
        if len(h) > 1: r[o] = np.interp(np.flatnonzero(o), h, r[h])
    s = 4.; q = gf(q * on, s, mode='constant') / np.maximum(gf(on.astype(float), s, mode='constant'), 1e-3); gy, gx = np.gradient(q, st); c = np.stack([(V[f, 1] - ys[0]) / st, (V[f, 0] - xs[0]) / st]); n = unit(np.c_[-mc(gx, c, order=1, mode='nearest'), -mc(gy, c, order=1, mode='nearest'), np.ones(len(f))])
    w = SS(.106, .078, np.abs(V[f, 0])) * SS(.206, .240, V[f, 1]) * SS(.368, .342, V[f, 1]) * SS(3., 14., hem[f]); m = N.copy(); m[f] = unit(N[f] + (n - N[f]) * w[:, None]); a = np.degrees(np.arccos(np.clip((m[f] * N[f]).sum(1), -1, 1))); print('   her suit taut across her front: %d points turned, half of them under %.0f, at most %.0f degrees' % ((a > 1).sum(), np.median(a[a > 1]), a.max())); return m
def lowered(bd, sh):
    """that lift is hers with her arms down. With an arm up it turned with the arm, stood out toward her neck and lay over the strap: a shift of its own for each side takes it back as the arm goes up (skin and cloth alike; how much, the game tells by the arm: WifeArt.Rig.upload). And one more for each: under()"""
    ve = sh['vest']; so = ve.so; J = ve.J; c = []; e = []
    for sd in ('.L', '.R'): ua, fa = B.JI['ua' + sd], B.JI['fa' + sd]; f = lambda b, j: np.einsum('pij,j->pi', so.M[:, b, :, :3], J[j]) + so.M[:, b, :, 3]; y = np.einsum('pj,pj->p', so.M[:, 2, :, 1], unit(f(fa, fa) - f(ua, ua))); c.append(SS(*UP, y)); e.append(SS(*FILL, y))
    so.caps = np.stack(c + e, 1)
    for V, N, tab in ((bd[0], bd[1], sh), (ve.V, ve.N, ve.table)): V2, N2 = shoulder(V, N); V3, N3 = under(V, N, J); m = np.stack([V[:, 0] > 0, V[:, 0] < 0], 1)[:, :, None]; tab['caps'] = tuple(np.concatenate([a[:, None] * m, b[:, None] * m], 1) for a, b in ((V - V2, V3 - V), (N - N2, N3 - N)))
UNDER = ((8., .048, .022, .026, 140, 38), (-1.2, .100, .014, .014, 145, 40))   # (millimetres outward; how far down the upper arm, metres, how gently toward the shoulder, toward the elbow; about which side of it, degrees from the front by way of her body, and how broad)
def under(V, N, J):
    """and with an arm up the flesh behind her armpit goes on in one line to the elbow, as the films show it: from pictures with her arms down there is a hollow, four fingers under the joint. It is full as soon as the arm leaves her side (a smooth push away from the arm's own middle at all that lies there)"""
    def D(q):
        o = np.zeros_like(q)
        for sd, k in (('.L', 1), ('.R', -1)): a = J[B.JI['ua' + sd]]; u = unit(J[B.JI['fa' + sd]] - a); f = unit(np.array([0, 0, 1.]) - u * u[2]); g = np.cross(u, f) * k; r = q - a; t = r @ u; w = r - t[:, None] * u; ra = np.linalg.norm(w, axis=1); an = np.degrees(np.arctan2(w @ g, w @ f)); s = sum(mm * np.exp(-((t - at) / np.where(t < at, up, dn)) ** 2 / 2) * np.exp(-(((an - c + 180) % 360 - 180) / wd) ** 2 / 2) for mm, at, up, dn, c, wd in UNDER); o += (s * SS(.062, .045, ra) * (q[:, 0] * k > 0) * 1e-3 / np.maximum(ra, 1e-4))[:, None] * w
        return o
    G = np.stack([(D(V + d) - D(V - d)) / 2e-4 for d in np.eye(3) * 1e-4], 2) + np.eye(3); return V + D(V), unit(np.linalg.solve(G.transpose(0, 2, 1), N[:, :, None])[:, :, 0])
PIT = (.1435, .3363, .030)   # (the top of her armpit's hollow at rest, metres; the other side alike)
def pits(bd, sh, n=40):
    """there her skin is folded on itself when the arm hangs; told in so few weights the fold came out crumpled: what its points shift is made even from each to the next, only there"""
    X, F = bd[0], bd[2]; far = np.minimum(np.linalg.norm(X - np.array(PIT), axis=1), np.linalg.norm(X - np.array(PIT) * [-1, 1, 1], axis=1)); u = np.flatnonzero(far < .056); q = np.full(len(X), -1); q[u] = np.arange(len(u)); e = q[B.edges(F)]; e = e[(e >= 0).all(1)]; L = sp.coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (len(u), len(u))).tocsr(); c = np.maximum(np.asarray(L.sum(1)).ravel(), 1)[:, None]; w = .5 * SS(.036, .018, far[u])[:, None]
    for g in REG + JNT + ['caps']:
        for a in sh[g]:
            x = a[u].reshape(len(u), -1)
            if np.abs(x).max() < 1e-7: continue
            for _ in range(n): x = x + w * (L @ x / c - x)
            a[u] = x.reshape(a[u].shape)
def tucked(bd, sh, fl):
    """where one of the film's own poses would still bring her skin over an edge of the suit, it goes in under it (tuck.py)"""
    X, N, F = bd[:3]; ve = sh['vest']; z = np.load(W + 'sewn.npz'); hem = np.load(W + 'hem3.npy').astype(float); V, Nn = shoulder(X - N * (SS(3.0, 11, hem) * .0022)[:, None], N); cV, cN = shoulder(ve.V, z['N'].astype(float)); b4, w4 = four(ve.W); ve.sunk, E = TK.tuck(V, Nn, B.tri(F[bd[7]]), hem, fl['bone'].astype(int), fl['share'].astype(float), sh, cV, cN, ve.T, z['kind'].astype(int), z['hem'].astype(float), b4, w4, ve.table, GROUPS); F3 = B.tri(F); n0 = B.normals(X, F3)
    for g, e in E.items():
        for k in range(e.shape[1]):
            if np.abs(e[:, k]).max() < 1e-6: continue
            q = min(1., .001 / np.abs(e[:, k]).max()); sh[g][0][:, k] -= e[:, k, None] * N; sh[g][1][:, k] += (B.normals(X - q * e[:, k, None] * N, F3) - n0) / q
    say('drawn in under the edges')
TAPE = (0, .00050, .0015, .00100)   # (the coarser the cloth under them the higher the seams' tapes lie on it, metres: they sank in it here and there)
def write():
    bones(); bd = body(); fl = np.load(W + 'flexed.npz'); fl = {k: fl[k] for k in fl.files if k != 'bent'}; mend(fl, bd[0]); say('read'); sh, d = shifts(bd[0], bd[5], bd[2], fl); folds(bd[0], bd[2], bd[4], d); say('shifts'); vest(bd, sh, fl); lowered(bd, sh); pits(bd, sh); tucked(bd, sh, fl); P = skin(bd, sh, fl) + eyes() + sockets(bd, d) + mouth(sh) + lashes(bd, d) + cloths(bd, sh, fl)
    for p in P:
        if len(p.F) == 3: p.F = list(p.F) + [p.F[1]]
        if p.V[:, 1].min() < .5 and p.V[:, 1].max() > .30: p.V, p.N = shoulder(p.V, p.N)
        if p.name == 'suit': p.N = taut(p.V, p.N, np.load(W + 'sewn.npz')['hem'].astype(float))
    oV, oF, o = [], [], 0
    for p in P:
        if p.name in ('lash', 'eye', 'socket'): continue
        f1 = p.F[1] if p.name != 'trim' else p.F[1][p.kind[p.F[1]].max(1) != 16]; k, inv = np.unique(f1, return_inverse=True); oV.append(p.V[k]); oF.append(np.asarray(inv).reshape(-1, 3) + o); o += len(k)
    hv, hf = hairs(); body_ = Shade(np.vstack(oV + [hv]), np.vstack(oF + [hf + o])); bare = Shade(np.vstack(oV), np.vstack(oF)); FAR = dict(face=.17, skin=.17)
    for p in P:
        if p.name in ('lash',): continue
        if p.name == 'socket': p.ao = np.full(len(p.V), .8); continue
        if p.name in ('teeth', 'tongue'): p.ao = ss(.095, .135, p.V[:, 2]) * .75 + .08; continue
        q = body_ if p.surf in ('face', 'skin') or p.name in ('band', 'suit') else bare; p.ao = q(p.V, p.N, lift=.0009 if p.surf != 'cloth' else .0012, far=FAR.get(p.surf, .09)) if p.name != 'eye' else np.ones(len(p.V))
    # her shoes: the leather goes down behind the sole's edge; the points hidden there take the shade of the open leather above them (dark spots stood along the edge)
    import shoe as SH; p = [p for p in P if p.name == 'trim'][0]; q = SH.local(np.c_[np.abs(p.V[:, 0]), p.V[:, 1:]]); lea = p.kind == 11; hid = lea & (q[:, 2] < SH.tops(np.clip(q[:, 0], -14, 230)) + SH.bump(q) + .9); E_ = B.edges(np.c_[p.F[0], p.F[0][:, 2]]); E_ = E_[lea[E_].all(1)]; w0 = (lea & ~hid).astype(float); a0 = p.ao * w0
    for _ in range(24):
        m, w = np.zeros(len(a0)), np.zeros(len(a0))
        for i, j in ((0, 1), (1, 0)): np.add.at(m, E_[:, i], a0[E_[:, j]] * w0[E_[:, j]]); np.add.at(w, E_[:, i], w0[E_[:, j]])
        k = hid & (w0 == 0) & (w > 0); a0[k] = m[k] / w[k]; w0[k] = 1
    print('   leather behind the sole\'s edge', int(hid.sum()), 'points, shade %.2f -> %.2f' % (p.ao[hid].mean(), a0[hid].mean())); p.ao = np.where(hid & (w0 > 0), a0 * .92, p.ao)
    p = [p for p in P if p.surf == 'face' and p.name == 'face'][0]; p.ao = p.ao * (1 - brow(p.V)); p.alpha = np.where(p.kind == 0, LO.lidcode(bd[0], bd[5], bd[6], d['blink'])[p.src], 1.)
    # the shade along her hems drawn from the open skin beside them (told at each point of the net it was a row of teeth): the shader lays the cloth's own shade there
    X, F = bd[0], bd[2]; hem = np.load(W + 'hem3.npy').astype(float); p = [p for p in P if p.surf == 'skin'][0]; a = np.full(len(X), np.nan); a[p.src] = p.ao; ok = np.isfinite(a) & (hem < -5); E_ = B.edges(F); E_ = E_[(hem[E_] > -9).all(1) & np.isfinite(a[E_]).all(1)]; fill = np.isfinite(a) & ~ok; a0 = np.where(ok, a, 0.); w0 = ok.astype(float)
    for _ in range(40):
        m, w = np.zeros(len(X)), np.zeros(len(X))
        for i, j in ((0, 1), (1, 0)): np.add.at(m, E_[:, i], a0[E_[:, j]] * w0[E_[:, j]]); np.add.at(w, E_[:, i], w0[E_[:, j]])
        k = fill & (w > 0); a0[k] = m[k] / w[k]; w0[k] = 1
    p.ao = np.where(np.isfinite(a0[p.src]) & (w0[p.src] > 0), a0[p.src], p.ao)
    fa = [p for p in P if p.surf == 'face'][0]; ie = np.asarray(bd[6] @ np.load(W + 'head2_c.npz')['ineye'][:bd[6].shape[1]].astype(float)).ravel()[fa.src]; fa.ao = np.maximum(fa.ao, .62 * np.clip(ie * 12, 0, 1))   # (within her lids, past the ball: flesh, not a black hole)
    fa.ao[fa.like[0]] = fa.ao[fa.like[1]]
    for p in P:
        if p.surf in ('face', 'skin', 'cloth') and p.name not in ('eye', 'lash', 'socket', 'teeth', 'tongue'): a = lone(p.ao, p.F); print('   shade of single points', p.name, int((np.abs(a - p.ao) > 1e-6).sum())); p.ao = a
    say('shut in'); table = {g: [] for g, _ in GROUPS}; count = {g: 0 for g, _ in GROUPS}; level = {g: [] for g, _ in GROUPS}
    for p in P:
        n = len(p.V); p.g = np.zeros((n, 2), int); p.row = np.full((n, 2), -1); p.g[:] = 0; used = [np.unique(f) for f in p.F]; lv = np.full(n, 3); lv[used[0]] = 0; lv[used[1]] = 0; lv[used[2]] = 0; lv[used[3]] = 1; have = lv < 3
        if not p.sh: continue
        gs = [g for g, _ in GROUPS if g in p.sh]; size = np.stack([np.linalg.norm(p.sh[g][0], axis=2).max(1)[p.src] for g in gs], 1); size[size < (.00006 if p.surf != 'cloth' else .00015)] = 0; size[~have] = 0; top = np.argsort(-size, 1)[:, :2]
        for j in (0, 1):
            for gi, g in enumerate(gs):
                m = np.flatnonzero((top[:, j] == gi) & (size[np.arange(n), top[:, j]] > 0))
                if not len(m): continue
                s_, inv = np.unique(p.src[m], return_inverse=True); inv = np.asarray(inv).ravel(); lm = np.full(len(s_), 3); np.minimum.at(lm, inv, np.where(lv[m] == 1, 0, 1)); p.row[m, j] = count[g] + inv; p.g[m, j] = [k for k, _ in GROUPS].index(g); table[g].append(np.concatenate([p.sh[g][0][s_] * K, p.sh[g][1][s_]], 2)); level[g].append(lm); count[g] += len(s_)
        drop = (size > 0).sum(1) > 2; print('  ', p.name, 'rows', [int((p.row[:, j] >= 0).sum()) for j in (0, 1)], 'left out', int(drop.sum()), 'most %.2f mm' % ((np.sort(size, 1)[:, -3].max() * 1e3) if size.shape[1] > 2 else 0))
    # the rows the light mesh needs come first (the light table has only those)
    few = {}; f = open(W + 'wife.bin', 'wb'); u32 = lambda *a: f.write(struct.pack('<%dI' % len(a), *a)); fl32 = lambda a: f.write(np.ascontiguousarray(a, np.float32).tobytes()); f.write(b'WIF3'); tabs = []
    for gi, (g, k) in enumerate(GROUPS):
        if not count[g]: few[g] = 0; tabs.append(np.zeros((0, k, 2, 3), np.float16)); continue
        lm = np.concatenate(level[g]); od = np.argsort(lm, kind='stable'); new = np.empty(len(od), int); new[od] = np.arange(len(od)); few[g] = int((lm == 0).sum()); t = np.concatenate(table[g])[od]; tabs.append(np.stack([t[..., :3], t[..., 3:]], 2).astype(np.float16))
        for p in P:
            for j in (0, 1): m = (p.g[:, j] == gi) & (p.row[:, j] >= 0); p.row[m, j] = new[p.row[m, j]]
    u32(4)
    for lv in range(4):
        u32(len(SURF)); tot = [0, 0]
        for s in SURF:
            q = [p for p in P if p.surf == s]; a = {k: [] for k in 'VNTUCGRbwF'}; o = 0
            for p in q:
                k, inv = np.unique(p.F[lv], return_inverse=True); T = p.tang[k] if p.tang is not None else tangents(p.V, p.N, p.U[:, :2], p.F[0] if p.name not in ('eye', 'lash') else p.F[lv])[k]; T = square(T, p.N[k]); a['V'].append((p.V[k] + p.N[k] * (np.isin(p.kind[k], (8, 9)) * TAPE[lv])[:, None] + [0, GROUND, 0]) * K); a['N'].append(p.N[k]); a['T'].append(T); a['U'].append(p.U[k, :2]); a['C'].append(np.c_[p.ao[k], p.kind[k] / 32., p.blue[k], p.alpha[k]]); a['G'].append(p.g[k]); a['R'].append(p.row[k]); a['b'].append(p.b[k]); w8 = np.floor(p.w[k] * 255 + .5); w8[:, 0] += 255 - w8.sum(1); a['w'].append(w8 / 255.); a['F'].append(np.asarray(inv).reshape(-1, 3)[:, ::-1] + o); o += len(k)
            a = {k: np.concatenate(v) for k, v in a.items()}; u32(o, a['F'].size)
            for k in 'VNTU': fl32(a[k])
            fl32(np.clip(a['C'], 0, 1))
            for k in 'GbwR': fl32(a[k])
            f.write(a['F'].astype(np.uint32).tobytes()); tot[0] += o; tot[1] += len(a['F'])
        say('fineness', lv, tot[0], 'points', tot[1], 'triangles')
    # the table of shifts, whole and only what the light mesh needs, told as finely as shows (.04 mm and .2 degrees; the light one .16 mm and .9: it packs that much smaller): rows of 1024 texels; for each group where it begins, how many shifts a row has, which of `looks` is its first
    u32(2)
    for light in (False, True):
        of, at, first, q = [], 0, 0, []
        for (g, k), t in zip(GROUPS, tabs): t = t[:few[g]] if light else t; of += [at, k, first]; at += len(t) * k * 2; first += k; q.append(t.reshape(-1, 3))
        q = np.vstack(q); h = -(-len(q) // 1024); im = np.zeros((h * 1024, 3), np.float16); q = q.astype(np.float32); a, b = (.004, 64) if light else (.001, 256); q[0::2] = np.round(q[0::2] / a) * a; q[1::2] = np.round(q[1::2] * b) / b; im[:len(q)] = q + 0.; u32(h, len(of), *of); f.write(im.tobytes()); print('  table', 'light' if light else 'whole', h, 'rows', im.nbytes // 1024, 'KiB')
    f.close(); locks(); say('written', '%.1f MB raw' % (os.path.getsize(W + 'wife.bin') / 1e6))
def mend(fl, X):
    """the shares of hand and foot kept to wrist and ankle (they were learned from poses in which neither turned, so they had crept up forearm and calf: a bent wrist
       swelled the elbow); along the forearm the turn about itself grows evenly from the elbow to the wrist"""
    J = PO.joints(np.load(W + 'head4.npz')['V'].astype(float)); b, w = fl['bone'].astype(int), fl['share'].astype(float).copy(); n = len(X); W_ = np.zeros((n, 77)); np.put_along_axis(W_, b, w, 1); q = 0.
    for s in (0, 24):
        sh, ft = 27 + s, 28 + s; y = X[:, 1] + GROUND; k = ss(.150, .096, y); f = W_[:, ft] * (1 - k); W_[:, ft] -= f; W_[:, sh] += f; q += (f > .02).sum()
        fa, fat, ha = 8 + s, 9 + s, 10 + s; e, h = J[fa], J[ha]; L = np.linalg.norm(h - e); t = (X - e) @ ((h - e) / L); arm = W_[:, [fa, fat, ha]].sum(1) > .02; f = W_[:, ha] * (1 - ss(L - .034, L + .004, t)) * arm; W_[:, ha] -= f; tot = W_[:, fa] + W_[:, fat] + f; g = np.clip((t - .015) / (L - .020), 0, 1); W_[arm, fat] = (tot * g)[arm]; W_[arm, fa] = (tot * (1 - g))[arm]; q += (f > .02).sum()
    i, v = four(W_); fl['bone'], fl['share'] = i[:, :fl['bone'].shape[1]].astype(fl['bone'].dtype), v[:, :fl['share'].shape[1]]; print('shares of hands and feet mended at', int(q), 'points')
def rbf(q, a0, sig=.8, tw=.5, NC=8):
    f = lambda z: np.c_[z[:, :3], z[:, 3:] * tw]; c = f(np.r_[[np.r_[a0, 0]], q['at']]); a = np.r_[np.zeros((1, NC)), q['a']]; d2 = ((c[:, None] - c[None]) ** 2).sum(2); G = np.exp(-d2 / 2 / sig ** 2)
    for lam in (4e-3, 8e-3, 1.6e-2, 3.2e-2, 6.4e-2):
        m = np.linalg.solve(G + lam * np.eye(len(c)), a)
        if np.abs(m).max() < 12: break
    print('between the poses: %.3f, most %.0f, off by mean %.3f most %.2f' % (lam, np.abs(m).max(), np.abs(G @ m - a).mean(), np.abs(G @ m - a).max())); return c, m
def bones():
    p = pickle.load(open(W + 'flexed.pkl', 'rb')); NM = p['names']; V = np.load(W + 'head4.npz')['V'].astype(float); J = PO.joints(V); Jf = PO.rests(V); z = np.load(W + 'head4.npz'); up = lambda q: (np.asarray(q, float) + [0, GROUND, 0]) * K; v3 = lambda v: 'Vector3(%.5f, %.5f, %.5f)' % tuple(np.asarray(v, float) + 0.); rest = [up(q) for q in Jf] + [up(J[B.JI['head']]), up(z['eye']), up(z['eye'] * [-1, 1, 1])] + [up(J[c]) for _, _, c, _, _ in p['betw']]; q_ = lambda a: ', '.join('%.4f' % x for x in np.asarray(a).ravel()); X = np.load(W + 'whole2.npz')['X']
    kid = {n: c for n, c in (('ua', 'fa'), ('fa', 'hand'), ('th', 'sh'), ('sh', 'ft'))}; axis = lambda c: unit((J[B.JI[kid[NM[c][:2]] + NM[c][-2:]]] - J[c])[None])[0]; cs = sorted({b[2] for b in p['betw']})
    s = ['class_name WifeBones', 'extends RefCounted', "## The measures of the giant's wife (WifeArt), made by tools/wife/pack.py: not to be changed by hand. She has the giant's own 77 bones (GiantBones:", '## the same names, parents and bones between); REST is where hers lie in the pose she is made in (arms a little out from her sides, elbows bent),', '## in his size: she is drawn a twenty-fifth-and-a-half of it (K). Her soles at 0, +z her front, +x her left.', 'const K := %.2f' % K, 'const TALL := %.3f   # (to the top of her head, in her shoes)' % ((X[:, 1].max() + GROUND) * K), 'const REST := [%s]' % ', '.join(v3(r) for r in rest), '## the way each limb lies at rest', 'const ALONG := {%s}' % ', '.join('%d: %s' % (c, v3(axis(c))) for c in cs)]
    s += ["## how her flesh shifts about shoulders and hips (as GiantBones.FLEX)", 'const FLEX := ['] + ['\t[%d, %d, [%s], [%s]],' % (NM.index(r), NM.index('chest' if r[:2] == 'ua' else 'hips'), *[q_(a) for a in rbf(p['out'][r], axis(NM.index(r)))]) for r in REG] + [']', '## her face: what each shift of the table is', 'const FACE := [%s]' % ', '.join('"%s"' % n for n in FACE)]
    for sd in 'LR':
        g = lambda n: J[B.JI[n + '.' + sd]]; w, k2, k3, k5 = g('hand'), g('f21'), g('f31'), g('f51'); f = unit(((k2 + k3 + k5) / 3 - w)[None])[0]; a = k2 - k5; a = unit((a - f * (a @ f))[None])[0]; n = np.cross(a, f); fr = BP.nails()[3 if sd == 'L' else 8]; n = n * -np.sign(n @ fr[3]); ax = []; g = lambda n_: Jf[B.JI[n_ + '.' + sd]]   # (the hand's own two ways stay as the clips were set by them: told by the old knuckles)
        for i in range(1, 6): d1 = unit((g('f%d2' % i) - g('f%d1' % i))[None])[0]; c = np.cross(d1, n if i > 1 else unit((n * .5 + unit((k5 - g('f12'))[None])[0])[None])[0]); ax.append(unit(c[None])[0])
        s += ['const HAND_%s := [%s, %s]' % (sd, v3(f), v3(n)), 'const CURL_%s := [%s]' % (sd, ', '.join(v3(c) for c in ax))]
    a, h, t = (up(J[B.JI[n + '.L']]) for n in ('ft', 'th', 'toe')); D = np.array([-.123, 0, .992]); D /= np.linalg.norm(D); s += ['## a left foot in its shoe: where its toes bend, over the ball that stays on the ground with its heel up; the back edge of the heel; hip to ankle with a leg nearly straight', 'const BALL := %s' % v3(up(J[B.JI['toe.L']])), 'const HEEL := %s' % v3(np.array([.1710, .010, -.0050]) * K), 'const REACH := %.3f' % (np.linalg.norm(h - a) * .9996)]
    import json, os; e = json.load(open(W + 'easyhand.json')) if os.path.exists(W + 'easyhand.json') else dict(bend=[[0., 0, 0]] * 5, spread=[0.] * 5); s += ["## a left hand hanging at ease, as the owner's pictures have it (handfit.py): the fingers' fifteen bends, then how far each leans over", 'const EASY := [%s]' % ', '.join('%.4f' % x for x in np.r_[np.array(e['bend']).ravel(), e['spread']])]; open(W + 'wifebones.gd', 'w').write('\n'.join(s) + '\n')
FAR = dict(lo=(-3.2, -3.2, -1.0), step=.2, n=(33, 31, 24))   # (game's size, from the head's joint: the front and the sides of her head, down to under her jaw)
def about():
    """how far each place about her head is from her skin (below nought: in it), so that her hair slides over her cheek and does not swing into it: numbers in a box (FAR), x quickest"""
    import posed as PD; from scipy.ndimage import gaussian_filter
    M = PD.Model(0, (0, 1)); F = M.F[:, ::-1]; F = F[(np.where(M.b == B.JI['head'], M.w, 0).sum(1)[F] > .5).all(1)]; T = M.V[F]; n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]; X = T.mean(1); hd = (PO.joints(np.load(W + 'head4.npz')['V'].astype(float))[B.JI['head']] + [0, GROUND, 0]) * K
    g = np.stack(np.meshgrid(*[FAR['lo'][i] + np.arange(FAR['n'][i]) * FAR['step'] for i in (2, 1, 0)], indexing='ij'), -1)[..., ::-1]; q = g.reshape(-1, 3) + hd; d, i = cKDTree(X).query(q, 6); r = ((q[:, None] - X[i]) * n[i]).sum(2); w = 1 / (d + .02) ** 2; r = (r * w).sum(1) / w.sum(1); o = np.where(d[:, 0] < .10, r, np.copysign(d[:, 0], r))   # (close by, how high over the skin's own plane; further off, how far from its nearest place)
    for e in (55, 56): c = np.array(PD.S.REST[e]); o = np.minimum(o, np.linalg.norm(q - c, axis=1) - .374)   # (her eyes are not of her skin)
    o = gaussian_filter(o.reshape(g.shape[:3]), .5, mode='nearest'); print('about her head: %s places, from %.2f to %.2f' % (o.shape, o.min(), o.max())); return o.astype(np.float16)
def locks():
    """her hair's locks for the shader (floats): a row each: 16 places and where on its chain, 16 ways out and half breadths, then depth to breadth, kind, chain, tone; how much of the strands, wave, seed; how much light gets to each of the 16 places (left, middle, right; widely). The chains' joints. All from the head's joint, in her size"""
    L = dict(np.load(W + 'locks.npz')); h = PO.joints(np.load(W + 'head4.npz')['V'].astype(float))[B.JI['head']]; n = len(L['p']); fine = np.round(L['soft']) >= 2; cb = np.flatnonzero(fine | (L['kind'] == 0) | ((L['kind'] == 4) & (L['chain'] < 0)))
    if os.path.exists(W + 'wife.bin'):   # her combed-back hair and the fine hairs on her neck go with the skin under them, that slides nearly four centimetres along under her head as she turns it: how much of each place is the neck's, told in the joint's place as -2 less that (her upper neck bone goes .714 of the way: fitted to fourteen moments of the films, right to a millimetre)
        import posed as PD; M = PD.Model(0, (0, 1)); part = lambda b: np.where(M.b == b, M.w, 0).sum(1); own = np.clip(1 - part(B.JI['head']) - .286 * part(B.JI['neck2']), 0, 1); q = L['p'][cb]; i = cKDTree(M.V).query((q.reshape(-1, 3) + [0, GROUND, 0]) * K, k=4)[1]; k_ = gf1(own[i].mean(1).reshape(q.shape[:2]), 1., axis=1, mode='nearest'); on = k_.max(1) > .003; L['node'][cb[on]] = -2 - k_[on]; print('combed-back locks and fine hairs that go with her neck %d of %d; the neck has of them, where they start, %.2f to %.2f' % (on.sum(), len(cb), *np.percentile(k_[on, 0], [5, 95])))
    od = np.lexsort((np.random.default_rng(2).random(n), L['kind'] == 4)); A = np.zeros((n, 52, 4), np.float32); A[:, :16, :3] = (L['p'] - h) * K; A[:, :16, 3] = L['node']; A[:, 16:32, :3] = L['n']; A[:, 16:32, 3] = L['w'] * K; A[:, 32] = np.c_[(L['h'] / np.maximum(L['w'], 1e-9)).mean(1), L['kind'], L['chain'], L['tone']]; A[:, 33] = np.c_[L['count'], L['wave'], L['seed'], L['h'][:, 0] * K]; A[:, 34:36] = 0; A[:, 34, :] = (L['h'][:, [0, 5, 10, 15]] * K); A[:, 35, 0] = L['long'] * K; A[:, 35, 1] = L['askew']; A[:, 35, 2] = L['soft']; A[:, 36:] = L['light']; A = A[od]; f = open(W + 'wife_locks.bin', 'wb'); f.write(b'LOCK'); nd = (L['nodes'] - h) * K; ch = L['base']; f.write(struct.pack('<4I', n, 52, len(nd), len(ch))); f.write(A.tobytes()); f.write(nd.astype(np.float32).tobytes()); f.write(ch.astype(np.uint32).tobytes()); f.write(((L['band'] - h) * K).astype(np.float32).tobytes()); f.write(L['axis'].astype(np.float32).tobytes()); f.write(L['upb'].astype(np.float32).tobytes()); f.write(struct.pack('<3I4f', *FAR['n'], *FAR['lo'], FAR['step'])); f.write(about().tobytes()); f.close(); print('locks', n, 'most %.2f' % np.abs(A[:, :16, :3]).max())
if __name__ == '__main__': write()
