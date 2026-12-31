"""Her hair as a few hundred locks, each a curve in space: a parting from the forehead to the crown; the front hair falling from it to
   both sides, in pointed locks down to the brows, longer ones before the ears; all behind that combed back over a full shape to a
   band high at the back of her head; the tail that hangs from it; loose hairs. The curves are read off the pictures (the front one,
   her left side, her back), each point where two of them see it, or on the shape the outlines give. The strands themselves are only
   made in the game (WifeHair): a lock says where its middle runs, how broad it is, which way is out, and what it hangs on.
   In the space of her head before it was made a grown woman's (as the pictures show it), then carried over. -> w/locks.npz"""
import numpy as np, sys, cv2, colour as C, base as B, pose as PO, ras as R
from place import *
from scipy.spatial import cKDTree
from scipy.interpolate import RBFInterpolator, PchipInterpolator, CubicSpline
unit = lambda a: a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-12); ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))
HTOP = .019   # (how much higher the picture from behind is held than her ears say: her crown is as high there as from the side)
C0 = np.array([0, .630, .042]); NP = 16; rng = np.random.default_rng(5)
# ---- the pictures' cameras, for what is fast to her head
HP = np.load(W + 'head_pose.npz'); _V = np.load(W + 'head2_c.npz')['V']; CAM = {}
for v in 'gfhac': G, S, f = PO.bones(v, PO.joints(_V), HP); CAM[v] = (G[B.JI['head']], S[B.JI['head']], float(f))
from scipy.spatial.transform import Rotation as Ro
def _behind():
    G, S, f = CAM['f']; yaw, pit, rol = Ro.from_matrix(G).as_euler('YXZ'); fh = CAM['h'][2]; Gh = Ro.from_euler('YXZ', [np.pi, pit, 0]).as_matrix(); X, P, F, U, Q, Wm = C.load(2); h = np.asarray(Wm.todense())[:, B.JI['head']]; m = (h > .9) & (np.abs(P[:, 0]) > .080) & (P[:, 1] < .66); e = P[m].mean(0) * [0, 1, 1]; z = 3.17; c = Gh @ e; print('her ears at', e.round(3), 'the head nods %.1f' % np.degrees(pit)); return Gh, np.array([(747 - 750) * z / fh, (1000 - 301) * z / fh + HTOP, -z]) - c, fh
CAM['h'] = _behind()
def proj(v, p): G, S, f = CAM[v]; q = p @ G.T + S; z = -q[..., 2]; return np.stack([750 + f * q[..., 0] / z, 1000 - f * q[..., 1] / z], -1)
def ray(v, x, y): G, S, f = CAM[v]; d = np.array([(x - 750) / f, (1000 - y) / f, -1.]); return -S @ G, unit(d @ G)
# ---- the skull without ears: how far it is from the middle, every way
def skull():
    X, P, F, U, Q, Wm = C.load(2); h = np.asarray(Wm.todense())[:, B.JI['head']]; from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    n = 40000; i = np.arange(n) + .5; ph = np.arccos(1 - 2 * i / n); th = np.pi * (1 + 5 ** .5) * i; u = np.stack([np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)], 1); sc = rs.EmbreeScene(); T3 = B.tri(F); T3 = T3[(h[T3] > .45).all(1)]; TriangleMesh(sc, P[T3].astype(np.float32)); o = (C0 + u * .4).astype(np.float32); d = sc.run(o, (-u).astype(np.float32), dists=np.full(n, .39, np.float32), query='DISTANCE'); r = .4 - d; t = cKDTree(u); bad = ~(d < .385) | (r < .04)
    for _ in range(60):   # (where the neck goes on: as it is about there)
        if not bad.any(): break
        i = t.query(u[bad], k=9)[1]; g = ~bad[i]; k = g.sum(1); r[bad] = np.where(k > 0, (r[i] * g).sum(1) / np.maximum(k, 1), r[bad]); b2 = np.flatnonzero(bad); bad[b2[k > 0]] = False
    # (an ear stands out from what is about it: there the head goes on beneath)
    ear = (np.abs(u[:, 0]) > .70) & (np.abs(u @ unit(np.array([0, -.35, .12])[None])[0]) < 2); nb = t.query_ball_point(u, .30); lo = np.array([r[k].min() for k in nb]); op = np.array([lo[k].max() for k in nb]); r2 = np.where(ear, np.minimum(r, op), r)
    for _ in range(12): r2 = r2[t.query(u, k=13)[1]].mean(1)
    return u, r2, t, np.where(ear, r2, r)
SU, SR, ST, SRAW = skull()
def rs_(u, tab=None): d, i = ST.query(u, k=6); w = 1 / (d + 1e-3) ** 2; return ((SR if tab is None else tab)[i] * w).sum(-1) / w.sum(-1)
def touch(v, x, y, at=None):
    """where the line of sight through a place in a picture comes nearest to the skull: which way from the middle, how far off the skin; or where it has x = at"""
    o, d = ray(v, x, y); s = np.linspace(2.4, 3.9, 1500); q = o + s[:, None] * d; r = np.linalg.norm(q - C0, axis=1); u = (q - C0) / r[:, None]
    if at is not None: k = np.abs(q[:, 0] - at).argmin(); return u[k], r[k] - rs_(u[k][None])[0]
    m = np.flatnonzero(r < .30); t = r[m] - rs_(u[m]); k = m[t.argmin()]; return u[k], t.min()
class Shell:
    """a smooth shape over the skull, given in places"""
    def __init__(s, U_, T_, sm=2e-5): U_, T_ = np.array(U_), np.array(T_); s.f = RBFInterpolator(U_, T_, kernel='thin_plate_spline', smoothing=sm, neighbors=None); s.t = np.clip(s.f(SU), .001, .075)
    def __call__(s, u): return rs_(u) + rs_(u, s.t)
    def hit(s, v, x, y, off=0.):
        """the point of it seen in a picture; at its edge the nearest"""
        o, d = ray(v, x, y); a = np.linspace(2.4, 3.9, 1500); q = o + a[:, None] * d; r = np.linalg.norm(q - C0, axis=1); u = (q - C0) / r[:, None]; m = np.flatnonzero(r < .32); g = r[m] - s(u[m]) - off; k = np.flatnonzero(g < 0); return q[m[k[0]]] if len(k) else q[m[g.argmin()]]
mir = np.array([-1., 1, 1])
# ---- the outlines, picture's places
F_TOP = [(706, 128), (712, 123), (720, 119), (735, 115), (755, 113), (775, 114), (800, 120), (820, 129), (840, 145), (855, 165), (865, 184), (874, 203)]
F_LOW = [(822, 361), (833, 357), (845, 350), (858, 335), (867, 318), (871, 300), (872, 280), (872, 262)]
H_SIDE = [(703, 120), (690, 130), (680, 140), (668, 150), (660, 160), (655, 170), (651, 180), (648, 190), (645, 200), (640, 212), (637, 225), (636, 240), (637, 252), (640, 266), (780, 120), (795, 130), (808, 140), (820, 150), (828, 160), (836, 170), (842, 180), (848, 190), (852, 200), (856, 215), (857, 230), (857, 245), (855, 262)]
A_BACK = [(780, 113), (800, 118), (820, 128), (835, 142), (848, 160), (858, 180), (866, 200), (872, 220)]
F_FRONT = [(690, 141), (675, 147), (660, 156), (645, 170), (633, 188), (625, 207), (621, 228), (622, 248), (628, 267)]
G_LEFT = [(690, 139), (674, 151), (660, 164), (651, 180), (647, 194), (645, 210), (644, 226), (644, 244)]; G_RIGHT = [(790, 141), (808, 150), (823, 164), (834, 180), (842, 197), (847, 215), (849, 235), (849, 258)]
A_LEFT = [(700, 131), (680, 143), (664, 159), (650, 176), (640, 195), (633, 215), (629, 235), (628, 255)]
BORDER_F = [(700, 138), (704, 146), (709, 158), (713, 172), (716, 190), (719, 210), (722, 232), (727, 252), (736, 270.5), (748, 272.5), (759, 266), (773, 260), (787, 265), (795, 280), (795, 300), (796, 321), (796, 342)]   # where the back hair begins, her left side: behind the front hair, over the ear, behind it, the nape
def skin(v, x, y):
    """the skin of the head seen at a place of a picture"""
    o, d = ray(v, x, y); a = np.linspace(2.4, 3.9, 3000); q = o + a[:, None] * d; r = np.linalg.norm(q - C0, axis=1); u = (q - C0) / r[:, None]; m = np.flatnonzero(r < .3); k = np.flatnonzero(r[m] < rs_(u[m])); return q[m[k[0]]] if len(k) else q[m[(r[m] - rs_(u[m])).argmin()]]
def hits(o, d):
    """where a line first meets the real head and neck (the shape by directions knows no neck)"""
    z = np.load(W + 'head4.npz'); X = z['PRE'].astype(float); T = B.tri(z['F']); Y = C.load(2); y = Y[0].astype(float); U = B.tri(Y[2]); U = U[(y[U, 1] > .40).all(1) & (y[U, 1] < .545).all(1)]; a, b, c = [np.vstack([X[T[:, i]], y[U[:, i]]]) for i in range(3)]; e, f = b - a, c - a; h = np.cross(d, f); k = (e * h).sum(1); k = np.where(np.abs(k) < 1e-14, 1e-14, k); s = o - a; u = (s * h).sum(1) / k; q = np.cross(s, e); v = (q @ d) / k; t = (f * q).sum(1) / k; m = (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 0); return o + d * t[m].min()
BORDER = np.array([skin('f', *p) for p in BORDER_F]); BORDER[0, 0] = 0; BORDER[-2:] = [hits(*ray('f', *p)) for p in BORDER_F[-2:]]
BORDER = np.vstack([BORDER, [hits(*ray('f', 801, 352.5))], [hits(np.array([0, y, .045]) + (_d := np.array([np.sin(np.radians(a)), 0, -np.cos(np.radians(a))])) * .3, -_d) for a, y in ((48.4, .5240), (30, .5218), (14, .5215), (0, .5215))]])   # (and round the back of her neck to its middle: slantwise down from her ear, as the pictures from her side and from behind have it)
BAND = np.mean([skin('f', 700, 138)] * 0 + [ray('f', 881, 229)[0] + ray('f', 881, 229)[1] * ((0 - ray('f', 881, 229)[0][0]) / ray('f', 881, 229)[1][0])], 0); _t, _b = [(lambda o, d: o + d * (-o[0] / d[0]))(*ray('f', *p)) for p in ((889, 209), (880, 250))]; AX = np.cross(unit((_t - _b)[None])[0], [1., 0, 0]); AX = AX * np.sign(-AX[2]); UPB = unit((_t - _b)[None])[0]; RB = .0175
UB = unit((BAND - C0)[None])[0]
def on_skull(v, x, y, h):
    """the place so far over the skull seen at a place of a picture"""
    o, d = ray(v, x, y); a = np.linspace(2.4, 3.9, 3000); q = o + a[:, None] * d; r = np.linalg.norm(q - C0, axis=1); u = (q - C0) / r[:, None]; m = np.flatnonzero(r < .3); g = r[m] - rs_(u[m]) - h; k = np.flatnonzero(g < 0); return q[m[k[0]]] if len(k) else q[m[g.argmin()]]
def smoothed_(p):
    for _ in range(3): p = np.vstack([p[:1], p[1:-1] * .5 + (p[:-2] + p[2:]) * .25, p[-1:]])
    return p
PX = .0195   # (her parting: so far to her left of the middle, in all three pictures from before)
def mid(x, y): o, d = ray('f', x, y); return o + d * ((PX - o[0]) / d[0])
PART_G = [(764.8, 193, .0005), (765, 182, .0007), (764.6, 172, .0011), (764.0, 165, .0018), (764.4, 157.5, .0030)]; _p = np.array([on_skull('g', x, y, h) for x, y, h in PART_G] + [mid(685, 150.5) - [.0012, 0, 0], mid(698, 144.5) - [.0016, 0, 0]]); _s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(_p, axis=0), axis=1))]; PART = smoothed_(PchipInterpolator(_s, _p, axis=0)(np.linspace(0, _s[-1], 15)))   # (the parting, forehead to crown: a line on her scalp, where the front picture has it; its end as high as her side shows it)
BORDER[0] = PART[-1]
def shells():
    U_, T_ = [], []
    def put(u, t, both=True):
        U_.append(u); T_.append(t)
        if both: U_.append(u * mir); T_.append(t)
    for p in F_TOP + F_LOW: u, t = touch('f', *p); u = unit((u * [0, 1, 1])[None])[0]; put(u, t, False)
    for p in H_SIDE: u, t = touch('h', 747 + (p[0] - 747) * .90, p[1]); put(u, t)
    for p in A_BACK: u, t = touch('a', *p); put(u, t)
    for p in BORDER: q = unit((p - C0)[None])[0]; put(q, .005, abs(q[0]) > .02)
    q = np.linalg.norm(BAND - C0) - rs_(UB[None])[0]; put(UB, q, False); print('band %.0f mm off the skull; the cap most %.0f mm off' % (q * 1e3, max(T_) * 1e3)); back = Shell(U_, T_)
    back.t = np.clip(back.t - .0026 * np.exp(-(SU[:, 0] / .38) ** 2) * ss(.006, .015, back.t), .001, .075)   # (its own locks lie on it)
    for v, x, y, dt, wd in (('g', 704, 123, .0074, .28), ('g', 778, 110, -.0014, .20), ('g', 866, 194, -.0050, .22)): u, _ = touch(v, x, y); back.t = np.clip(back.t + dt * np.exp(-((SU - u) ** 2).sum(1) / 2 / wd ** 2) * ss(.004, .014, back.t), .001, .075)   # (the two sides are not quite alike in the picture from before)
    U_, T_ = [], []
    for p in F_FRONT:
        for at, dz in ((-.006, 0), (-.026, .0012), (-.045, .0050), (-.060, .0125), (.044, .0016), (.060, .0125)): o, d = ray('f', *p); q = o + d * ((at - o[0]) / d[0]) - [0, 0, dz]; r = np.linalg.norm(q - C0); u = (q - C0) / r; put(u, r - rs_(u[None])[0], False)   # (it rises gently from the parting: only a thumb's breadth off is it as full as her side shows it)
    for p in G_LEFT + G_RIGHT: u, t = touch('g', *p); put(u, t)
    for p in A_LEFT: u, t = touch('a', *p); put(u, t)
    for q in PART[::2]: r = np.linalg.norm(q - C0); u = (q - C0) / r; put(u, r - rs_(u[None])[0] + .002, False)
    print('front hair off the skull: most %.0f mm; the parting raised %.0f mm at the crown' % (max(T_) * 1e3, (np.linalg.norm(PART[-1] - C0) - rs_(unit((PART[-1] - C0)[None]))[0]) * 1e3))
    fr = Shell(U_, T_, 2e-5); sp = lambda p: C0 + unit(p - C0) * rs_(unit(p - C0))[:, None]; pt = PchipInterpolator(np.linspace(0, 1, len(PART)), PART, axis=0)(np.linspace(0, 1, 160)); d, i = cKDTree(sp(pt)).query(C0 + SU * SR[:, None]); hp = (np.linalg.norm(pt - C0, axis=1) - rs_(unit(pt - C0)))[i] + .0008; x = np.clip(d / .032, 0, 1); k = x * x * (3 - 2 * x); fr.t = np.where(x < 1, np.minimum(fr.t, hp + (np.maximum(fr.t, hp) - hp) * k), fr.t); fr.t = fr.t - .0020 * ss(.006, .018, fr.t) * ss(.7, 1.5, d / .032)   # (from the parting it rises gently, no steeper than hair combed over: full three fingers' breadth off)
    return back, fr
BACK, FRONT = shells(); 
def p3(q):
    """a place of the front picture, (x, y), on the front hair's shape; or (x, y, x in her side's picture): where the two meet"""
    if len(q) == 2: return FRONT.hit('g', *q)
    o, d = ray('g', q[0], q[1]); a = np.linspace(2.4, 3.9, 3000); w = o + a[:, None] * d; m = np.flatnonzero(np.linalg.norm(w - C0, axis=1) < .36); return w[m[np.abs(proj('f', w[m] * ([1, 1, 1] if q[0] > 763 else mir))[:, 0] - q[2]).argmin()]]
def along(P, n, t=None):
    """n points along a smooth curve through P, evenly by its length (or at the shares t of it)"""
    P = np.asarray(P, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1) ** .5)]; c = CubicSpline(s, P, bc_type='natural'); f = c(np.linspace(0, s[-1], 400)); l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(f, axis=0), axis=1))]; t = np.linspace(0, 1, n) if t is None else np.asarray(t); return np.stack([np.interp(t * l[-1], l, f[:, k]) for k in range(3)], 1)
def side_of(Pc, out):
    """the way across a lock, from which way it runs and which way is out; and out made square to it"""
    T = unit(np.gradient(Pc, axis=0)); a = unit(np.cross(T, out)); return a, unit(np.cross(a, T))
_SK = []
def skinned(p):
    """how far places lie off the skin of her head (as the pictures show it), and which way is out of it there"""
    if not _SK: z = np.load(W + 'head4.npz'); X = z['PRE'].astype(float); _SK.extend((X, B.normals(X, B.tri(z['F'])), cKDTree(X)))
    X, N, t = _SK; d, i = t.query(p, k=5); w = 1 / (d + 3e-4) ** 2; n = unit((N[i] * w[..., None]).sum(-2)); s = (((p[..., None, :] - X[i]) * N[i]).sum(-1) * w).sum(-1) / w.sum(-1); return np.where(d[..., 0] < .035, s, .05), n
from scipy.ndimage import gaussian_filter1d as gf1, maximum_filter1d as mf1
def off(q, need, wide):
    """a curve pushed off her skin where it comes nearer than need, gently along it"""
    for _ in range(5): s, n = skinned(q); g = np.clip(need - s, 0, .02); g = gf1(mf1(g, int(wide * 1.5) | 1, axis=-1), wide / 2, axis=-1, mode='nearest'); n = unit(gf1(n, wide / 2, axis=-2, mode='nearest')); q = q + n * g[..., None]
    return q
def smoothed(p, s):
    """a curve's corners rounded, its ends kept"""
    k = int(4 * s); e = np.concatenate([2 * p[:1] - p[k:0:-1], p, 2 * p[-1:] - p[-2:-k - 2:-1]]); return gf1(e, s, axis=0)[k:-k]
def light(p, n, w, h, kind, X, T):
    """how much light gets to each place of each lock (n,16,4): at its left, its middle and its right from close by, and widely about it: rays from just over it against all other locks and her head"""
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    N, M = p.shape[:2]; a = unit(np.cross(unit(np.gradient(p, axis=1)), n)); b = unit(np.cross(n, a)); k = np.flatnonzero(kind != 4); v = np.stack([p[k] - a[k] * w[k][..., None], p[k] + n[k] * h[k][..., None] * .8, p[k] + a[k] * w[k][..., None]], 2).reshape(-1, 3); q = np.arange(len(k) * M * 3).reshape(len(k), M, 3); f = np.vstack([np.stack(t, -1).reshape(-1, 3) for c in (0, 1) for t in ((q[:, :-1, c], q[:, :-1, c + 1], q[:, 1:, c]), (q[:, :-1, c + 1], q[:, 1:, c + 1], q[:, 1:, c]))]); sc = rs.EmbreeScene(); TriangleMesh(sc, v[f].astype(np.float32)); TriangleMesh(sc, X[T].astype(np.float32)); m = 48; i = np.arange(m) + .5; r = np.sqrt(i / m); ph = i * 2.399963; loc = np.stack([r * np.cos(ph), r * np.sin(ph), np.sqrt(1 - r * r)], 1); D = (a[..., None, :] * loc[:, 0, None] + b[..., None, :] * loc[:, 1, None] + n[..., None, :] * loc[:, 2, None]).reshape(-1, 3); o = []
    for s, over, far in ((-.75, .0012, .022), (0., .0012, .022), (.75, .0012, .022), (0., .0045, .070)): O = p + n * (h * (1 - abs(s) * .5) * .8 + over)[..., None] + a * (w * s)[..., None]; d = sc.run(np.repeat(O.reshape(-1, 3), m, 0).astype(np.float32), D.astype(np.float32), dists=np.full(len(D), far, np.float32), query='DISTANCE'); o.append((np.minimum(np.where(d < 0, far, d), far) / far).reshape(N, M, m).mean(-1))
    o = np.stack(o, -1); e = np.concatenate([o[:, :1], o, o[:, -1:]], 1); return e[:, :-2] * .25 + e[:, 1:-1] * .5 + e[:, 2:] * .25
L = []   # the locks: dict(p (n,3), n outward, w half breadth along it, h half depth, kind, chain, at (node), tone, count, soft (1: its start is seen on her skin, so its hairs rise one by one; 2: a fine one that lies on her skin))
def lock(p, n, w, h, kind, chain=-1, node=None, tone=0., count=1., wave=0., soft=0.): L.append(dict(soft=float(soft), p=p, n=n, w=np.broadcast_to(w, len(p)).copy(), h=np.broadcast_to(h, len(p)).copy(), kind=kind, chain=chain, node=np.full(len(p), -1.) if node is None else node, tone=tone, count=count, wave=wave))
T16 = np.linspace(0, 1, NP); TB = PchipInterpolator([0, .38, .80, 1], [0, .17, .74, 1])(T16)   # (the combed-back hair: closer where it rises from her skin and turns back, or its outline from behind has corners)
def lie(tab):
    """which way is out of a shape over the skull (not from the head's middle: from behind it is steep, and locks laid flat to the middle made stairs of its outline)"""
    q = C0 + SU * (SR + tab)[:, None]; i = ST.query(SU, k=25)[1]; d = q[i] - q[i].mean(1, keepdims=True); v = np.linalg.eigh(np.einsum('nki,nkj->nij', d, d))[1][..., 0]; v = v * np.sign((v * SU).sum(1, keepdims=True)); i = ST.query(SU, k=40)[1]
    for _ in range(2): v = unit(v[i].mean(1))
    def f(p): u = unit(p - C0); d, i = ST.query(u, k=6); w = 1 / (d + 1e-3) ** 2; return unit((v[i] * w[..., None]).sum(-2))
    return f
OUT = lie(BACK.t); NECK = [11, 15, 20, 26, 33, 41, 50, 59]
# ---- a: combed back
def cap():
    """what is seen; under it; under that: from behind the front hair, fanning out from the end of the parting, over the full back to the band"""
    n = 0; wn = np.random.default_rng(8)
    for sd in (1, -1):
        B_ = BORDER * [sd, 1, 1]; B_[0] = PART[-1]
        if sd < 0: B_ = np.vstack([B_[:1], [BORDER[0] * [0, 1, 1] + [0, .0012, 0]], B_[1:]])   # (on her right it first goes over the middle)
        s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(B_, axis=0), axis=1))]; bc = PchipInterpolator(s, B_, axis=0); L0 = s[-1]; Lh = s[-7] / L0; print('the border %.0f mm this side' % (L0 * 1e3)); fr = np.fft.irfft(np.fft.rfft(wn.normal(0, 1, 512)) * np.exp(-(np.arange(257) / 26.) ** 2)); fr = fr / fr.std(); lump = lambda a: np.interp(a / L0 * 470, np.arange(512), fr)   # (gentle waves across it, a finger broad)
        be_ = np.r_[0, np.cumsum(wn.uniform(.0085, .0140, 80))] * (L0 / (.35741 if sd > 0 else .36687)); bt_ = wn.normal(0, 1, 81); bd_ = wn.normal(0, .0007, 81)   # (the hair lies in bunches a finger broad, each round of its own)
        for lay, (N, inn, drop) in enumerate(((163 if sd > 0 else 167, .000, 1.), (91 if sd > 0 else 93, .016, .86), (56 if sd > 0 else 58, .034, .70))):   # (so many, however long the border: with one more, each later throw of the dice would fall to another lock, her bangs' too)
            for k in range(N):
                a = (k + .5 + rng.uniform(-.35, .35)) / N * L0; q = np.clip(a / L0, 0, 1); low = ss(.62, .80, q); a0 = a * (.50 + .50 * ss(.34, .64, q)); r0, rb = bc(a0), bc(np.clip(a, 0, L0))
                if lay: g_ = (BAND - r0) * inn * 6 * rng.uniform(.6, 1.3); r0, rb = r0 + g_, rb + g_
                f_ = np.array([0, .10, 1.]) * .013 * (1 - ss(.43, .52, q)) * ss(.015, .11, q); r0, rb = r0 + f_, rb + f_; o_ = r0 - BAND; n_ = unit((r0 - C0)[None])[0]; o_ = unit((o_ - n_ * (o_ @ n_))[None])[0]; r0 = r0 + o_ * (-.0022 - .0024 * ss(.42, .50, q) + rng.uniform(-.0032, .0026)) * ss(.33, .42, q); u0, ub = unit((r0 - C0)[None])[0], unit((rb - C0)[None])[0]; om = np.arccos(np.clip(ub @ UB, -1, 1)); t = np.linspace(0, 1, 60)[:, None]; u = (np.sin((1 - t) * om) * ub + np.sin(t * om) * UB) / np.sin(om) + (u0 - ub) * (1 - t) ** 2.4; u[:, 1] -= (np.sin(np.pi * t[:, 0]) * .10 * low); u = unit(u); sk = rs_(u); th = rs_(u, BACK.t); t = t[:, 0]
                lift = 1 - (1 - np.clip((t + .012) / (.215 + .012 * rng.random() + .03 * bt_[min(np.searchsorted(be_, a), 80)] * .5), 0, 1)) ** 1.9; up = (.06 + .94 * lift) * drop; lp = lump(a); r = sk + .0015 + th * up + lp * (.0009 + .0012 * ss(.10, .42, t)) * np.sin(np.pi * np.clip(t * 1.12, 0, 1)) ** .8 * ss(0, .010, th) + rng.normal(0, .0004); r = sk - .0006 + (r - sk + .0006) * ss(-.03, .055, t); p = C0 + u * r[:, None]; nk = ss(Lh - .03, Lh + .02, q); p = p if nk == 0 else p * (1 - nk) + nk * CubicSpline(np.r_[0, t[NECK]], np.vstack([r0, p[NECK]]), axis=0, bc_type='natural')(t)   # (at her neck: from where her hairline really runs)
                # into the band, each from its own side
                v = p[52] - BAND; v = v - AX * (v @ AX); e = BAND + unit(v[None])[0] * RB * (.88 - .22 * lay) * rng.uniform(.92, 1.02) - AX * .004; m = ss(.58, 1.0, t)[:, None]; p = p * (1 - m) + (e + (p - p[-1]) * .12) * m; p[-1] = e; p = smoothed(p, 2.6)
                q_ = along(p, NP, TB); o = OUT(q_); acr, o = side_of(q_, o); tb = 0.
                if lay == 0: ib = np.searchsorted(be_, a) - 1; ub_ = np.clip((a - (be_[ib] + be_[ib + 1]) / 2) / (be_[ib + 1] - be_[ib]) * 2, -1, 1); sg = np.sign(acr[2] @ (bc(min(a + .002, L0)) - bc(max(a - .002, 0)))); env = ss(.03, .34, TB) * (1 - .6 * ss(.80, 1., TB)); q_ = q_ + o * ((bd_[ib] - .0015 * ub_ ** 2 + .0004) * env)[:, None]; o = unit(o + acr * (sg * ub_ * .36 * env)[:, None]); _, o = side_of(q_, o); tb = .24 * bt_[ib] - .20 * ub_ ** 2
                w = np.interp(TB, [0, .04, .10, .40, .8, 1], [.0026, .0034, .0042, .0050, .0028, .0010]) * (1.1 if lay else 1.) * rng.uniform(.85, 1.2); lock(q_, o, w, w * .15, 0, tone=.16 * lp + .15 * rng.normal() + tb, wave=.17, soft=(lay == 0) * ss(.46, .505, q)); n += 1
    print('combed back', n)
# ---- b: the front hair, from the parting
KEY = {  # name: (what it hangs on, half breadth in the picture, places: across, down, and across in her side's picture); her right side is the picture's left. (Read along the strands themselves in both: nearly all rise from the back half of the parting, go over sideways and forward, and only then fall)
    'R0': (7, 2.4, [(764, 184), (757, 180), (750.5, 185), (745.5, 195), (742, 208), (740.5, 222)]),
    'R1': (7, 3.6, [(764, 173), (757.5, 172), (751, 180), (745, 192), (741.5, 205), (739.8, 219), (739.3, 233), (740.4, 250), (743.0, 270)]),
    'R2': (7, 7.4, [(764, 163), (757, 158.5), (747, 160), (738, 170), (731, 185), (726.5, 203), (725, 222), (726, 248), (728.5, 272)]),
    'R3': (7, 8.2, [(764, 153.5), (754, 147.5, 671), (741, 147.5, 668), (727, 154.5, 656), (715, 169, 649), (707, 187, 645), (701.5, 204, 643), (698, 222, 643), (695.5, 243, 647), (694.5, 270, 657)]),
    'R4': (7, 7.0, [(764, 149), (752, 141.5, 681), (736, 142, 678), (720, 151, 669), (706.5, 168, 662), (696, 187, 659), (688, 210, 659), (679.5, 240, 664.5), (675, 274, 675)]),
    'R5': (3, 13., [(764, 144.5), (750, 136.5, 691), (735, 135, 693), (718, 141.5, 691), (702, 154.5, 686.5), (688, 171, 683), (677.5, 190, 682), (669.5, 212, 683.5), (664, 240, 687), (665, 275, 693), (673, 315, 699), (686, 350, 700)]),
    'R6': (3, 12.5, [(764, 141), (750, 133, 694), (735, 131.5, 697), (716, 138, 696), (697.5, 152, 692), (682, 170, 688.5), (670.5, 190, 687), (661.5, 214, 688), (655, 240, 691), (651, 285, 698), (655, 336, 703)]),
    'RM': (4, 9.5, [(764, 138.5), (750, 131, 698), (735, 129, 702), (715, 135, 702), (695.5, 148, 699), (678.5, 164, 697), (665.5, 184, 696.5), (656.5, 207, 698.5), (649, 238, 704), (643, 279, 711), (649, 324, 716)]),
    'R7': (4, 6.2, [(764, 137), (750, 129.5, 703), (735, 127, 707), (711.5, 132, 711), (689.5, 145, 712), (671.5, 161, 711.5), (656.5, 183, 712.5), (645.5, 208, 714.5), (636.5, 232, 717.5), (625.5, 265, 721.5), (627.5, 309, 726)]),
    'R8': (5, 7.0, [(763, 145), (707, 143, 701), (675, 172, 703.5), (662, 228, 709), (663, 285, 718), (667, 330, 725), (673.5, 370, 724.5), (687, 399, 721)]),
    'R9': (5, 8.0, [(763, 139), (709, 136, 704), (678, 164, 704.5), (660, 226, 716), (658, 285, 726.5), (662, 335, 732), (670.5, 382, 730), (681.5, 417, 724), (695.5, 441, 719)]),
    'L0': (8, 2.4, [(764, 184), (771, 180.5, 654), (780, 185, 652), (788, 196, 650.5), (794, 210, 650), (797, 225, 651)]),
    'L1': (8, 3.2, [(764, 175), (770, 171, 651), (777, 174, 650.5), (785, 185, 648.5), (792.5, 200, 649.5), (798, 216, 652), (800.5, 232, 653.5), (800.5, 247, 657), (798.6, 263, 659)]),
    'L2': (8, 5.4, [(764, 159), (771, 155.5, 665), (780, 161, 660), (790, 173, 657), (799, 190, 655), (806.5, 208, 656), (811, 228, 660.5), (814, 248, 670), (815.3, 264, 678), (814, 277, 680)]),
    'LM': (8, 7.0, [(764, 153), (773, 150, 673), (784, 155.5, 672.5), (795, 167, 673), (805, 184, 673), (812.5, 204, 676), (817.5, 226, 680), (820.5, 248, 684.5), (821.5, 270, 687.5), (820.5, 290, 689), (817, 314, 687.5)]),
    'L3': (1, 9.0, [(764, 147.5), (774, 144.5, 675), (787, 150, 676.5), (800, 162, 680), (811.5, 180, 684), (819, 202, 689), (824, 226, 692.5), (827, 248, 695.5), (827.5, 268, 698), (826, 292, 699.5), (822, 316, 698), (811.5, 346, 690)]),
    'LN': (1, 7.2, [(764, 143), (776, 140, 686.5), (790, 146, 692.5), (805, 158.5, 696), (817, 177, 700), (825.5, 200, 703), (830.5, 225, 704), (832.5, 248, 704.5), (832.5, 270, 704.5), (830.5, 304, 703), (824.5, 324, 699), (814.5, 344, 692)]),
    'L4': (2, 5.0, [(764, 137), (781, 133.5, 701), (799, 140.5, 709.5), (815, 153, 713), (828.5, 170.5, 718), (838, 192, 723), (843.5, 218, 727.5), (846, 245, 732), (846.5, 272, 740), (845, 304, 746), (842.5, 340, 749), (838, 374, 747.5), (830, 402, 743)]),
    'L5': (2, 7.2, [(764, 139.5), (779, 136, 696), (795, 142, 705), (811, 154.5, 707), (824.5, 172, 710), (833, 193, 713.5), (838.5, 220, 716), (840, 245, 718.5), (840, 270, 721.5), (838.5, 302, 725.5), (836, 340, 727.5), (832, 372, 727.5), (825, 404, 724), (813, 432, 718)])}
ROOT = {}
PCP = PchipInterpolator(np.linspace(0, 1, len(PART)), PART, axis=0); _gy = proj('g', PCP(np.linspace(0, 1, 200)))[:, 1]
APART_ = np.random.default_rng(5).uniform(-.00028, .00016, 15)   # (no ruled line: here and there it is nearly shut)
def apart(s):
    """how far from the parting's line the roots stand (metres; below nothing: over it, so that it is shut where it begins at her brow)"""
    return .00055 + np.interp(s, np.linspace(0, 1, 15), APART_) - .0004 * (1 - ss(.02, .12, s))
def share(y):
    """how far along the parting it is so high in the front picture"""
    return float(np.interp(-y, -_gy, np.linspace(0, 1, 200)))
def front():
    kc = {}; mm = .895e-3; n = 0
    for k, (ch, w, P_) in KEY.items():
        q = np.array([p3(p) for p in P_]); y = P_[0][1]; q[0] = PCP(share(y)) + unit((PART[6] - C0)[None])[0] * .001; kc[k] = along(off(along(q, 40), (.0052 if k in ('R8', 'R9', 'RM', 'R7') else .0012 if k in ('R0', 'L0') else .0022 if k in ('L3', 'L4', 'L5') else .0046 if k in ('R5', 'R6') else .0030) * ss(0, .12, np.linspace(0, 1, 40)), 9), 40)
    # the sheet of hair under the locks that are seen: from one of these curves to the next (over her brow so short that her skin shows between their points)
    BETW = {'R2R3': (.40,), 'R3R4': (), 'R4R5': (.28, .60), 'R5R6': (.5,), 'L1L2': (), 'L2LM': (.4,), 'LML3': (.5,), 'L3LN': (), 'LNL5': ()}; SHORT = {'R0R1': .60, 'R1R2': .66, 'L0L1': .60, 'L1L2': .56}; SPLIT = {'R3R4': .30, 'L3LN': .5, 'LNL5': .5}; LATE = {'L3LN': .85, 'LNL5': .82, 'R2R3': .70, 'R3R4': .72, 'R4R5': .74, 'L2LM': .60}; FULL = ('R2R3', 'R3R4', 'R4R5', 'L2LM', 'LML3', 'L3LN', 'LNL5')   # (between these the picture shows no brow for a long way: there the sheet goes down as far as the picture has hair, but for the last of its points, and ends just over the brows)
    import fit as T_; HM = cv2.morphologyEx((T_.LAB['g'] == 3).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)) > 0
    def reach(p):
        q = proj('g', along(p, 200)); x, y = q[:, 0], q[:, 1]; ok = HM[np.clip(y.round().astype(int), 0, 1999), np.clip(x.round().astype(int), 0, 1499)] | (y < 192); ok &= y < np.where(x < 748, 252., 248.) + 1.2 * np.maximum(x - 806, 0) + 1.2 * np.maximum(x - 826, 0); bad = np.flatnonzero(~ok); return (bad[0] if len(bad) else 200) / 200.
    for sd, names in ((-1, ['R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'RM', 'R7']), (1, ['L0', 'L1', 'L2', 'LM', 'L3', 'LN', 'L5', 'L4'])):
        for a, b in zip(names[:-1], names[1:]):
            m = 10 if a in ('R0', 'L0', 'R1', 'R2', 'L1') else 13; full_ = a + b in FULL; m += 5 * full_
            for i in range(m * 3 if a not in ('R0', 'L0', 'R1', 'L1') else m * 2):
                lay = i // m; i = i % m
                x = (i + rng.uniform(.2, .8)) / m; edge_ = a in ('R0', 'L0', 'R1', 'L1'); x = .16 + .84 * x if a in ('R0', 'L0') else x; A, B_ = kc[a], kc[b]; ea = min(1., .92 if a not in ('R5', 'R6', 'RM', 'L3', 'L4') else .74); eb = .92 if b not in ('R5', 'R6', 'RM', 'R7', 'L3', 'L4', 'L5') else .72; ea, eb = (ea * SHORT.get(a + b, 1.), eb * SHORT.get(a + b, 1.)); end = (ea * (1 - x) + eb * x) * (rng.uniform(.72, .88) if not lay else rng.uniform(.50, .66) if lay == 1 else rng.uniform(.34, .48)); la, lb = [np.linalg.norm(np.diff(c, axis=0), axis=1).sum() for c in (A, B_)]
                if full_: ea = eb = 1.; tp = np.array([0., *BETW[a + b], 1.]); j_ = np.abs(tp - x).argmin(); g_ = np.abs(np.delete(tp, j_) - tp[j_]).min() / 2; sp = SPLIT.get(a + b); j_, g_ = (j_, g_) if sp is None else (int(x > sp), sp if x <= sp else 1 - sp); away = min(abs(x - tp[j_]) / g_, 1.); rt = reach(along(A, NP) * (1 - tp[j_]) + along(B_, NP) * tp[j_]); x_ = (x + (tp[j_] - x) * .97 * ss(LATE.get(a + b, .48) * rt, rt, T16))[:, None]   # (drawn together to the points of the locks over it, and shorter between them)
                else: x_ = x; away = 0.
                p = along(A, NP, np.linspace(0, ea, NP)) * (1 - x_) + along(B_, NP, np.linspace(0, eb, NP)) * x_; end = rt * (rng.uniform(.97, 1.) if not lay else rng.uniform(.66, .76) if lay == 1 else rng.uniform(.46, .58)) * (1 - .10 * away ** 1.4) if full_ else end; p = along(p, NP, np.linspace(0, min(end / max(ea * (1 - x) + eb * x, .1), 1), NP)); o = unit(p - C0); h_ = np.linalg.norm(p - C0, axis=1) - rs_(o); p = p - o * np.clip((.0022 + .0010 * lay if edge_ else .0030 + .0075 * lay) * ss(.02, .25, T16), 0, np.maximum(h_ - .0012 - .0008 * (2 - lay), 0))[:, None] + rng.normal(0, .0003 if full_ else .0008, 3) * ss(0, .1, T16)[:, None];   # (never into her scalp)
                p[:, 0] += sd * apart(cKDTree(PCP(np.linspace(0, 1, 200))).query(p[0])[1] / 199) * (1 - ss(0, .1, T16)); _, o = side_of(p, o); w = np.interp(T16, [0, .2, .55, .85, 1], [.0030, .0045, .0040, .0018, .0003]) if not full_ else np.interp(T16, [0, .2, .70, .90, 1], [.0030, .0043, .0043, .0026, .0004]); ch = KEY[a][0] if x < .5 else KEY[b][0]; lock(p, o, w, w * .5 * np.interp(T16, [0, .10, .32], [.10, .25, 1.]), 1, chain=ch, tone=-1.10 + .22 * rng.normal(), wave=.4); n += 1
    # the locks that are seen: each of several, spread over its flat round, drawn together to a point; their roots side by side all along the parting
    pc = PchipInterpolator(np.linspace(0, 1, len(PART)), PART, axis=0); at = {k: share(P_[0][1]) for k, (_, _, P_) in KEY.items()}; seen = []
    for k, (ch, w0, P_) in KEY.items():
        if k in ('R0', 'L0'): continue   # (only dark hair beneath)
        sd = [q for q in KEY if q[0] == k[0] and q not in ('R8', 'R9', 'R0', 'L0')]; be = sorted(at[q] for q in sd if at[q] < at[k] - .01); af = sorted(at[q] for q in sd if at[q] > at[k] + .01); s0 = (at[k] + be[-1]) / 2 if be else 0.; s1 = (at[k] + af[0]) / 2 if af else 1.
        if k in ('R8', 'R9'): s0, s1 = .74, 1.
        seen.append((k, ch, w0, kc[k], max(s0, at[k] - (.27 if k in ('R1', 'L1') else .16)), min(s1, at[k] + .16), 2.4 if k in ('R1', 'L1') else 1.))
    # (smaller ones between them, each to its own point, some before and some behind)
    for (a, b), xs in {(q[:2], q[2:]): v for q, v in BETW.items()}.items():
        for x in xs:
            ea, eb = ((.99 if a == 'R2' else .95) if q[1] in '1234' and q not in ('L3', 'L4') else .60 for q in (a, b)); q = along(kc[a], 40, np.linspace(0, ea, 40)) * (1 - x) + along(kc[b], 40, np.linspace(0, eb, 40)) * x; e = rng.uniform(.88, 1.) if a != 'R2' else .985; q = along(q, 40, np.linspace(0, e, 40)); a_, o_ = side_of(q, unit(q - C0)); tt = np.linspace(0, 1, 40); q = q + a_ * (rng.normal(0, .0016) * tt ** 2)[:, None] + o_ * (rng.uniform(-.0012, .0022) * ss(.1, .6, tt))[:, None]; m_ = at[a] * (1 - x) + at[b] * x; seen.append((a[0] + '~', KEY[a][0] if x < .5 else KEY[b][0], rng.uniform(3.4, 5.2) if a != 'R2' else 5.2, q, m_ - .05, m_ + .05, .8))
    for k, ch, w0, c, s0, s1, many in seen:
        atk = (s0 + s1) / 2 if k not in at else at[k]; m = int(np.clip(w0 * 1.3 * many, 4, 16)); o = unit(c - C0); a_, o_ = side_of(c, o); tt = np.linspace(0, 1, 40); pr = np.interp(tt, [0, .18, .5, .66, .82, .93, 1], [.55, .85, 1., .86, .46, .16, .01] if k not in ('R1', 'R2', 'R3', 'R4', 'L2') and not (k[1] == '~' and ch == 7) else [.55, .85, 1., .96, .70, .36, .02]); lift = .0012 if k in ('R1', 'R2', 'L1') else .0020; low = k in ('R8', 'R9'); fat = .85 if k in ('RM', 'R7', 'R8', 'R9') else .42
        dr = np.sign(a_[0] @ pc(atk, 1)); wr = 1 - ss(0, .42, tt); up = ss(0, .30, tt); sx = -1. if k[0] == 'R' else 1.
        for i in range(m):
            r = np.sqrt((i + .5) / m); th = i * 2.399 + .7; u, v = r * np.cos(th), r * np.sin(th); e = 1 - .07 * abs(u) ** 1.5 - .03 * rng.random() ** 1.5; s_ = np.clip((s0 + s1) / 2 + dr * u * (s1 - s0) * .56 + rng.normal(0, .008), .075 if k in ('R1', 'L1') else 0, 1); root = pc(s_) + np.array([sx * apart(s_), 0, 0]) + np.array([rng.normal(0, .00022), 0, 0]); q0 = c + a_ * (u * w0 * mm * pr)[:, None]; q = q0 + (root - q0[0]) * wr[:, None]
            dep = v * w0 * mm * (.42 + (fat - .42) * ss(.15, .5, tt)) * pr * (1 - .6 * ss(.2, 1., dr * u) * (atk > .9)) - (.0050 * (1 - ss(.30, .62, tt)) if low else 0.); q = q + o_ * (dep * up + lift * (up if low else ss(0, .07, tt)))[:, None]; dv = rng.normal(0, 1, 2) * w0 * mm * .10; q = q + a_ * (dv[0] * np.sin(np.pi * tt) * tt)[:, None] + o_ * (dv[1] * .6 * np.sin(np.pi * tt) * tt)[:, None]
            p = along(q, NP, np.linspace(0, e, NP)); out = (o_ * .85 + a_ * u * .6)[np.clip((np.linspace(0, e, NP) * 39).round().astype(int), 0, 39)]; _, out = side_of(p, unit(out)); w = np.interp(T16, [0, .15, .55, .75, .90, 1], [.75, .9, 1., .80, .40, .03]) * w0 * mm * .56; h = w * (.45 if fat < .5 else .8) * np.interp(T16, [0, .10, .3], [.25, .6, 1.]); lock(p, out, w, h, 2, chain=ch, tone=.6 * rng.normal() + .25 * v, wave=.3); n += 1
    print('front', n); return kc
def parted(p, n, w):
    """no lock lies over the line of her parting: each stays on the side of it where it goes to, and is no broader there than it has room, until it has risen well over her scalp (its strands begin along the line, whichever way it runs: `askew`)"""
    pl = along(PART, 400); tg = unit(np.gradient(pl, axis=0)); up = unit(pl - C0); ac = unit(np.cross(tg, up)); t = cKDTree(pl); p, w = p.copy(), w.copy(); k = np.flatnonzero(t.query(p[:, 0])[0] < .006); q0, w0 = p[k].copy(), w[k].copy(); _, i = t.query(q0[:, 1:5]); sd = np.sign(((q0[:, 1:5] - pl[i]) * ac[i]).sum((1, 2)))[:, None]; T = unit(np.gradient(q0, axis=1)); a = unit(np.cross(T, n[k])); q = q0.copy()
    def at(q): _, i = t.query(q); v = q - pl[i]; h = (v * up[i]).sum(-1); return i, (v * ac[i]).sum(-1) * sd, .0005 + .10 * np.clip(h, 0, .006), (1 - ss(.008, .020, h)) * ((i > 0) & (i < 399))
    for _ in range(3): i, c, need, on = at(q); g = np.clip(need + .0004 - c, 0, .003) * on; g[:, 1:] = np.maximum(g, gf1(g, 1., axis=1, mode='nearest'))[:, 1:]; q = q + ac[i] * (sd * g)[..., None]
    i, c, need, on = at(q); room = np.where(on > .02, (c - need) / np.maximum(np.abs((a * ac[i]).sum(-1)) * ss(.02, .12, T16), .05) / np.maximum(on, .02), 1.); f = np.clip(room / w0, .04, 1.); f = np.minimum(f, gf1(-mf1(-f, 3, axis=1), .8, axis=1, mode='nearest')); most = np.linalg.norm(q - q0, axis=-1).max(1) * 1e3; print('locks kept off the line of her parting: %d of %d moved over half a millimetre, most %.1f; %d made slimmer there, to a half or less %d' % ((most > .5).sum(), len(k), most.max(), (f.min(1) < .95).sum(), (f.min(1) < .5).sum())); p[k] = q; w[k] = w0 * f; return p, w
# ---- c: the tail
TAIL_F = [(884, 229), (899, 233), (913, 246), (923, 271), (926, 302), (918, 350), (910, 400), (911, 450), (918, 500), (921, 540), (918, 578), (914, 615), (910, 650), (907, 677)]   # its middle, her side's picture
TAIL_A = [18, 20, 24, 28, 31, 35, 39, 41, 40, 37, 32, 26, 19, 12]; TAIL_B = [15, 17, 22, 29, 37, 43, 46, 48, 49, 47, 43, 36, 27, 14]; TAIL_X = [0, 0, 1, 3, 7, 13, 18, 22, 24, 25, 25, 25, 25, 25]   # half its depth there, half its breadth from behind, how far it hangs to her left (mm: 40 in the picture from before, 25 in the one from her left, none from behind)
TIPS = [(-14, -6, 1.03), (22, 5, 1.0), (2, 3, .99), (-27, 11, .955), (28, -11, .91), (24, 14, .935), (-4, -27, .90), (-3, 27, .91)]   # the few points its end is drawn together to: how far behind its middle (mm), how far to her left, how far along it
ASTRAY = [(-1.45, .02, .62, 9, 2), (-1.75, .40, .93, 9, -7), (1.45, .20, .80, 8, -3), (1.75, .46, .95, 8, 3), (.12, .14, .84, 9, 0), (2.98, .16, .86, 10, -1), (-2.6, .52, .97, 5, 5), (.8, .56, .99, 4, 6)]   # what strays: which way (0 her left, a quarter turn on her front), from where to where along it, how far it bows out and ends out (mm)
def tail():
    mm = .915e-3; o = []
    for p in TAIL_F: a, d = ray('f', *p); o.append(a + d * (-a[0] / d[0]))
    o = [q + [x * 1e-3, 0, 0] for q, x in zip(o, TAIL_X)]; c = along(np.array(o), 60); t = np.linspace(0, 1, 60); ln = np.linalg.norm(np.diff(c, axis=0), axis=1).sum(); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.array(o), axis=0), axis=1))]; s /= s[-1]; A = np.interp(t, s, TAIL_A) * mm; Bb = np.interp(t, s, TAIL_B) * mm; X_ = np.array([1., 0, 0]); T = unit(np.gradient(c, axis=0)); E2 = unit(np.cross(T, X_)); n = 0; print('tail %.0f mm' % (ln * 1e3))
    r_ = np.random.default_rng(21); cl = []; many = np.zeros(len(TIPS)); tip = np.array([(x * 1e-3, -z * 1e-3) for z, x, _ in TIPS]); far = np.array([q[2] for q in TIPS])
    for ring, (N, rr, sub) in enumerate(((19, .86, 9), (12, .52, 6), (5, .2, 5))):
        for k in range(N):
            th = (k + r_.uniform(-.22, .22)) / N * 2 * np.pi + ring; bow = r_.normal(0, 1, 3); cv = rr * (1 + .10 * bow[0] * np.sin(np.pi * t)); ang = th + .24 * bow[1] * np.sin(np.pi * t * .9) + .20 * bow[2] * np.sin(2.6 * np.pi * t) * t
            at = np.stack([np.cos(ang) * cv * Bb, np.sin(ang) * cv * A], 1); g = int(np.argmin(((at[33] - 1.25 * tip) ** 2).sum(1) + many * (.0042 if ring == 0 else .0030) ** 2 * 6)); many[g] += (1, .6, .4)[ring]; cl.append((ring, k, sub, at, ang, g))   # (each lock goes to one of the few points its end is drawn together to: the nearest that has not too many yet)
    root = np.array([np.mean([q[3][33] for q in cl if q[5] == g] or [tip[g] * 1.25], axis=0) for g in range(len(TIPS))])
    sway = np.stack([-tip[:, 1], tip[:, 0]], 1); sway = tip / np.linalg.norm(tip, axis=1)[:, None] * -.0045 + sway / np.linalg.norm(sway, axis=1)[:, None] * r_.choice([-1, 1], len(TIPS))[:, None] * .0045   # (each sways out, in and out again on its way)
    for ring, k, sub, at, ang, g in cl:
        u_ = t / far[g]; v_ = np.clip((u_ - .52) / .48, 0, 1)[:, None]; way = root[g] * (1 - v_) ** 2 + 2 * v_ * (1 - v_) * (root[g] * .66 + tip[g] * .06) + tip[g] * v_ ** 2 + sway[g] * np.sin(4.4 * v_) * v_; s_ = (ss(.56, .96, u_) * .92)[:, None]; at = at * (1 - s_) + way * s_; e0 = far[g] * r_.uniform(.95, 1.); w0 = (.0082 if ring == 0 else .0095) * r_.uniform(.8, 1.25); tone0 = r_.normal(0, .8)
        mid = c + X_ * at[:, :1] + E2 * at[:, 1:]; out = unit(X_ * (np.cos(ang) / Bb)[:, None] + E2 * (np.sin(ang) / A)[:, None]); acr, out = side_of(mid, out); pr = np.interp(t, [0, .06, .3, .70 * e0, .90 * e0, e0], [.36, .55, 1., .95, .52, .04])
        for j in range(sub):
            r = np.sqrt((j + .5) / sub); f = j * 2.399 + k; u, v = r * np.cos(f), r * np.sin(f); e = min(e0 * (1 - .07 * r_.random()), 1.); q = mid + acr * (u * w0 * pr)[:, None] + out * (v * w0 * .45 * pr)[:, None]; dv = r_.normal(0, 1, 2) * .0014; q = q + acr * (dv[0] * np.sin(np.pi * t * 1.4) * t)[:, None] + out * (dv[1] * np.sin(np.pi * t) * t)[:, None]; tt = np.linspace(0, e, NP); p = along(q, NP, tt); ii = np.clip((tt * 59).round().astype(int), 0, 59); oo = unit(out[ii] * .85 + acr[ii] * u * .6); _, oo = side_of(p, oo); w = np.interp(T16, [0, .06, .3, .76, .92, 1], [.40, .6, 1., .96, .55, .07]) * w0 * .50; lock(p, oo, w, w * .6, 3, chain=0, tone=tone0 * .36 + .24 * r_.normal() - .12, wave=.5); n += 1
    for k, (th, t0, t1, bw, en) in enumerate(ASTRAY):   # (a few narrow ones that leave its round, bow out and come back to it, or end away from it)
        v = T16; tt = t0 + (t1 - t0) * v; q = along(c, NP, tt); rx, ry = np.interp(tt, t, Bb), np.interp(tt, t, A); out_ = (bw * np.sin(np.pi * v ** .85) + en * v ** 3) * .6e-3; d = X_ * np.cos(th) + E2[(tt * 59).round().astype(int)] * np.sin(th); p = q + X_ * (np.cos(th) * rx * .90)[:, None] + (d - X_ * np.cos(th)) * (ry * .90)[:, None] + d * out_[:, None]; w = np.interp(v, [0, .12, .45, .8, 1], [.35, .8, 1., .62, .05]) * r_.uniform(.0026, .0036); lock(p, side_of(p, d)[1], w, w * .5, 3, chain=0, tone=.3 * r_.normal() + .1, count=r_.uniform(.75, 1.), wave=.2); n += 1
    print('tail', n); return c
# ---- d: loose hairs: over the crown, at the nape, about the tail
def loose(c):
    n = 0
    for k in range(12):   # (over the back's shape, hardly off it)
        s = rng.integers(0, 2) * 2 - 1; r0 = BORDER[0] * .8 + BORDER[2] * .2 if k % 3 else BORDER[rng.integers(1, 8)]; r0 = r0 * [s, 1, 1]; u0 = unit((r0 + rng.normal(0, .004, 3) - C0)[None])[0]; u1 = unit((UB + rng.normal(0, .10, 3))[None])[0]; om = np.arccos(u0 @ u1); t = T16[:, None] * rng.uniform(.5, .95); u = (np.sin((1 - t) * om) * u0 + np.sin(t * om) * u1) / np.sin(om); th = rs_(u, BACK.t); p = C0 + u * (rs_(u) + th * ss(-.02, .2, T16) + .0006 + np.abs(rng.normal(0, .0006)) * np.sin(np.pi * T16))[:, None]; lock(p, side_of(p, u)[1], .0022, .0008, 4, tone=-.4, count=.04, wave=.25); n += 1
    for k in range(12):   # (from the point her hairline runs down to: they leave it backwards and fall)
        x = rng.normal(0, .011); r0 = BORDER[-1] * (1 - min(abs(x) / .03, 1)) + BORDER[-4] * [np.sign(x), 1, 1] * min(abs(x) / .03, 1) + rng.normal(0, .0015, 3); ln = 1.5 * rng.uniform(.012, .046); a1, a2, b1, b2, b3 = rng.normal(0, .25), rng.uniform(0, 1), rng.normal(0, .12), rng.uniform(.55, .95), rng.uniform(0, 1); p = r0 + ln * np.stack([(x * 14 + a1) * .5 * T16 + b1 * T16 ** 2, -b2 * (1.05 - .35 * a2) * T16 ** 1.4, -(.34 + .50 * a2) * (1 - (1 - T16) ** 2) + .24 * b3 * T16 ** 2], 1); o = np.tile(unit(np.array([[np.sign(x) * .3, .2, -1.]])), (NP, 1)); lock(p, side_of(p, o)[1], np.interp(T16, [0, .5, 1], [.0010, .0018, .0010]), .0010, 4, tone=.3, count=.022 if k % 3 else .043, wave=.15, soft=3); n += 1
    for k in range(46):   # (fine ones that hang from her hairline behind the ear and lie on her neck)
        s = k % 2 * 2 - 1; q = 13.4 + 4.3 * rng.random() ** .8; i = int(q); r0 = (BORDER[i] * (1 - q + i) + BORDER[min(i + 1, len(BORDER) - 1)] * (q - i)) * [s, 1, 1] + [0, 0, rng.uniform(.0012, .0052)]; ln = .006 + .034 * rng.random() ** 2.6; fw = rng.normal(.30, .34); p = r0 + ln * (unit(np.array([[0, -1., fw]])) * T16[:, None] + np.array([0, 0, -1.]) * (rng.uniform(.10, .55) * T16 ** 2)[:, None]); o = np.tile(np.array([[s * 1., 0, -.25]]), (NP, 1)); lock(p, side_of(p, unit(o))[1], .0016, .0002, 4, tone=.5, count=.022, wave=.12, soft=2); n += 1
    for k in range(9):   # (beside the front locks)
        nm = [q for q in KEY if q not in ('R0', 'L0', 'R1', 'R2', 'L1')][rng.integers(0, len(KEY) - 5)]; q = along(KC[nm], NP, np.linspace(rng.uniform(.0, .2), 1, NP)); o = unit(q - C0); a, o = side_of(q, o); p = q + a * (rng.normal(0, .0034) * T16)[:, None] + o * (np.abs(rng.normal(0, .004)) * np.sin(np.pi * T16 * .8))[:, None]; lock(p, o, np.interp(T16, [0, .6, 1], [.0010, .0016, .0008]), .0008, 4, chain=KEY[nm][0], tone=.2, count=.08, wave=1.); n += 1
    for k in range(6):   # (about the tail)
        t0 = rng.uniform(0, .5); q = along(c, NP, np.linspace(t0, rng.uniform(t0 + .3, 1.), NP)); th = rng.uniform(0, 6.283); r = np.interp(np.linspace(t0, 1, NP), [0, .1, .4, .8, 1], [.012, .020, .040, .044, .020]) * (.45 + rng.uniform(.34, .50) * ss(0, .40, T16)); d = np.array([np.cos(th), 0, np.sin(th)]); p = q + d * r[:, None] + rng.normal(0, .004, 3) * T16[:, None]; lock(p, side_of(p, np.tile(d, (NP, 1)))[1], np.interp(T16, [0, .6, 1], [.0014, .0022, .0008]), .0010, 4, chain=0, tone=.2, count=.06, wave=1.); n += 1
    own = np.random.default_rng(31); q = C0 + SU * (SR + BACK.t)[:, None]; bx = np.linspace(-.076, .076, 39); ridge = PchipInterpolator(bx, gf1(np.array([(lambda m: q[m][q[m][:, 1].argmax()])(np.abs(q[:, 0] - x) < .003) for x in bx]), 1.5, axis=0, mode='nearest'), axis=0)   # (where her head is highest, from one side to the other)
    for k in range(24):   # (over the crown, a few thin ones together, each lot a way of its own and standing off it a little: against the light they make its outline soft)
        x = (k + own.random()) / 24 * .112 - .056; a = np.clip(own.normal(0, .26), -.6, .6); v = np.linspace(-1, 1, NP); u = unit(ridge(x) + np.array([np.sin(a), 0, -np.cos(a)]) * (own.uniform(.022, .046) * v)[:, None] - C0); p = C0 + u * (rs_(u) + rs_(u, BACK.t) + .0004 + own.uniform(.0003, .0013) * (1 - v ** 2) - .0024 * v ** 4)[:, None]; lock(p, side_of(p, u)[1], .0062, .0013 * (1 - .9 * v ** 2), 4, tone=-.2, count=.08, wave=.08); n += 1
    print('loose', n)
# ---- what they hang on: rows of points that swing (WifeHair), each lock's points told off along them
HL_G = [(781, 198), (797, 203), (811, 212), (822, 226), (830, 243)]; HL_F = [(726, 256), (732, 275), (739, 276)]   # the hairline, her left: over the brow (from before), by the temple and before the ear (from her side); then as the back hair begins
UC = unit(np.array([[0, .60, -.80]]))[0]; E1 = np.array([1., 0, 0]); E2_ = np.cross(UC, E1)
def flat(u):
    """the head laid out flat about its back: ways from the middle to places on a plane (radians)"""
    c = np.clip(u @ UC, -1, 1); a = np.arccos(c); x, y = u @ E1, u @ E2_; h = np.maximum(np.hypot(x, y), 1e-9); return np.stack([x / h * a, y / h * a], -1)
def _line():
    q = [PART[0]] + [skin('g', *p) for p in HL_G] + [skin('f', *p) for p in HL_F] + list(BORDER[8:]); q = flat(unit(np.array(q) - C0)); return np.vstack([q, q[-2:0:-1] * [-1, 1]])
def scalp(P):
    """for points of the skin (in the pictures' space): how far within the hairline (metres, about), how dark with roots, and where they go to stand under the hair"""
    u = unit(P - C0); f = flat(u); pg = _line(); pg2 = np.vstack([pg, pg[:1]]); a, b = pg2[:-1], pg2[1:]; d = np.full(len(f), 9.); inn = np.zeros(len(f), bool)
    for p, q in zip(a, b): cr = (p[1] > f[:, 1]) != (q[1] > f[:, 1]); inn ^= cr & (f[:, 0] < p[0] + (q[0] - p[0]) * (f[:, 1] - p[1]) / (q[1] - p[1] if q[1] != p[1] else 1e-9)); e = q - p; t = np.clip(((f - p) @ e) / (e @ e), 0, 1); d = np.minimum(d, np.linalg.norm(f - p - t[:, None] * e, axis=1))
    s = np.where(inn, d, -d) * .092; r = np.linalg.norm(P - C0, axis=1); m = (r < .17) & (P[:, 1] > .50); s = np.where(m, s, -.1); dp, ip = cKDTree(along(PART, 200)).query(P); bl = along(BORDER[6:], 400); far = cKDTree(np.vstack([bl, bl * [-1, 1, 1]])).query(P)[0]; s = np.where((s < 0) & (P[:, 1] < .632) & (P[:, 2] < .090), np.minimum(s, -far), s); si = ss(.090, .078, P[:, 2]) * ss(.644, .622, P[:, 1]); s0 = .0022 * (1 - si) + si * (.0014 - .0072 * ss(.036, .048, P[:, 2])); dark = np.interp((s - s0) * 1e3, [-7.5, -5.4, -3.6, -1.8, 0, 1.8, 3.6], [0, .06, .14, .28, .5, .83, 1.]) * (1 - .80 * np.exp(-(dp / .0011) ** 2) * (P[:, 2] > PART[-1][2] - .002) * ss(.05, .20, ip / 199.)); tf, tb = rs_(u, FRONT.t), rs_(u, BACK.t); bz = ss(-.012, .012, P[:, 2] - PART[-1][2] + (PART[-1][1] - P[:, 1]) * .32); T = tf * bz + tb * .75 * (1 - bz); near = 1 - ss(.002, .014, dp); up = np.clip(T - .002 - .0075 * (1 - near), 0, .024) * ss(.0005, .024, s); return s, dark, u * up[:, None]
def chains(c):
    CH = {0: (c, 14, 0.)}
    for i, (nm, y0) in {1: ('L3', 200), 2: ('L4', 210), 3: ('R5', 205), 4: ('R7', 200), 5: ('R9', 215), 7: ('R3', 190), 8: ('L2', 190)}.items(): q = KC[nm]; k = int(np.abs(proj('g', q)[:, 1] - y0).argmin()); CH[i] = (q[k:], 8 if i in (2, 5) else 6 if i in (1, 3, 4) else 4, 0.)
    nodes, base, o = [], {}, 0
    for i, (q, n, _) in CH.items(): p = along(q, n); base[i] = (o, n); nodes.append(p); o += n
    for l in L:
        if l['chain'] < 0: continue
        b, n = base[l['chain']]; q = nodes[list(CH).index(l['chain'])]; f = along(q, (n - 1) * 20 + 1); k = cKDTree(f).query(l['p'])[1] / 20.; k = np.maximum.accumulate(k); l['node'] = b + np.clip(k, 0, n - 1.001)
    return np.vstack(nodes), np.array([base[i] for i in CH]), list(CH)
def grown_():
    """from the head of the pictures to the grown one (grown.py)"""
    import warnings; warnings.filterwarnings('ignore'); import grown as GR, face as FC, fit as T; z = np.load(W + 'head3.npz'); V = np.load(W + 'head2_c.npz')['V']; X = z['X'].astype(float); eye = z['eye'].astype(float); mou = V[FC.FM['I'][13]].mean(0); mou[0] = 0; PRE = np.load(W + 'head4.npz')['PRE'].astype(float); mid = np.abs(PRE[:, 0]) < .002; m = mid & (PRE[:, 1] < mou[1] - .02) & (PRE[:, 2] > mou[2] - .035); chin = PRE[m][PRE[m][:, 1].argmin()]; piv = np.array([0, *(T.JM @ FC.BODY)[T.JI['head']][1:]])
    def f(p): q = p.reshape(-1, 3); y = (eye[1] - .004 - q[:, 1]) / (eye[1] - chin[1]); D = np.zeros_like(q); D[:, 1] -= .0034 * ss(0, 1, y) * (np.abs(q[:, 1] - eye[1]) < .25); q = q + D; return (q + (q - piv) * (GR.HEADK - 1)).reshape(p.shape)
    return f
if __name__ == '__main__':
    cap(); KC = front(); c = tail(); loose(c); nodes, base, ids = chains(c); g = grown_(); A = lambda k: np.stack([l[k] for l in L]); P = A('p'); o = dict(p=P, n=A('n'), w=A('w'), h=A('h'), node=A('node'), kind=A('kind'), chain=A('chain'), tone=A('tone'), count=A('count'), wave=A('wave'), soft=A('soft'), seed=rng.random(len(L)), nodes=nodes, base=base, ids=np.array(ids), band=BAND, axis=AX, upb=UPB, part=PART, border=BORDER)
    fr = np.isin(o['kind'], (1, 2)) | ((o['kind'] == 4) & (o['chain'] > 0)); q_ = off(o['p'][fr], (.0009 + .5 * np.minimum(o['h'][fr], .003)) * ss(0, .12, T16), 3); print('front locks moved off her skin: most %.1f mm, of them over 1 mm %d' % (1e3 * np.linalg.norm(q_ - o['p'][fr], axis=-1).max(), (np.linalg.norm(q_ - o['p'][fr], axis=-1).max(1) > .001).sum())); o['p'][fr] = q_; fr = np.isin(o['kind'], (1, 2)); o['p'][fr], o['w'][fr] = parted(o['p'][fr], o['n'][fr], o['w'][fr])
    sk_ = np.zeros(len(L)); fk = np.flatnonzero(np.isin(o['kind'], (1, 2))); pl = along(PART, 400); pd = unit(np.gradient(pl, axis=0)); e_ = pd[cKDTree(pl).query(o['p'][fk, 0])[1]]; Tr = unit(o['p'][fk, 1] - o['p'][fk, 0]); ar = unit(np.cross(Tr, o['n'][fk, 0])); al, be = (ar * e_).sum(1), (Tr * e_).sum(1); sk_[fk] = np.clip(be / np.where(np.abs(al) < .3, np.inf, al), -1.5, 1.5); print('the parting askew to its locks: median %.2f most %.2f' % (np.median(np.abs(sk_[fk])), np.abs(sk_).max())); o['askew'] = sk_; o['long'] = np.linalg.norm(np.diff(o['p'], axis=1), axis=2).sum(1)
    q = {k: g(o[k]) for k in ('p', 'nodes', 'band', 'part', 'border')}; tl = o['chain'] == 0; k0 = base[0]; b1 = q['band'] - BAND; q['p'][tl] = o['p'][tl] + b1; q['nodes'][k0[0]:k0[0] + k0[1]] = o['nodes'][k0[0]:k0[0] + k0[1]] + b1   # (the tail is as long and hangs as far off as the pictures have it, though her head is a little smaller)
    bd = C.load(2); up_ = bd[0][:, 1] > .43; ix = np.full(len(up_), -1); ix[up_] = np.arange(up_.sum()); T3 = B.tri(bd[2]); T3 = ix[T3[up_[T3].all(1)]]; X_ = bd[0][up_].astype(float); _SK[:] = [X_, B.normals(X_, T3), cKDTree(X_)]; cb = (o['kind'] == 0) | ((o['kind'] == 4) & (o['chain'] < 0)); q_ = off(q['p'][cb], (.0008 + .5 * np.minimum(o['h'][cb], .003)) * ss(-.02, .06, T16), 3); mv = np.linalg.norm(q_ - q['p'][cb], axis=-1).max(1); print('the combed-back hair moved off the grown head: most %.1f mm, of them over 1 mm %d' % (1e3 * mv.max(), (mv > .001).sum())); q['p'][cb] = q_; hg = A('soft') > 1.5; ph = q['p'][hg]
    fe = A('soft')[hg] > 2.5
    for _ in range(6): s_, n_ = skinned(ph); m_ = n_ * np.where(s_ < .045, np.clip(s_ - .0007, -.004, .004), 0)[..., None]; m_[fe] = m_[fe][:, :1] + (n_ * np.where(s_ < .045, np.clip(s_ - .0007 - .003 * T16, -.004, 0) * (T16 > 0), 0)[..., None])[fe]; ph = ph - m_   # (the fine ones lie on her neck; of those that fall free from the lowest point of her hairline only the root stands on it, and none goes into it)
    ph = gf1(np.concatenate([2 * ph[:, :1] - ph[:, 3:0:-1], ph, 2 * ph[:, -1:] - ph[:, -2:-5:-1]], 1), 1.6, axis=1)[:, 3:-3]; q['p'][hg] = ph   # (the neck stays as it is where the head is made a little smaller)
    q['light'] = light(q['p'], o['n'], o['w'], o['h'], o['kind'], X_, T3)
    np.savez(W + 'locks.npz', **{('pic_' + k if k in q else k): v for k, v in o.items()}, **q); print(len(L), 'locks')
