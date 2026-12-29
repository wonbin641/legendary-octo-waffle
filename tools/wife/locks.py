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
BORDER_F = [(700, 138), (704, 146), (709, 158), (714, 172), (719, 190), (723, 210), (727, 232), (732, 252), (742, 262), (756, 258), (772, 254), (788, 262), (795, 280), (795, 300), (796, 320), (800, 338), (806, 350)]   # where the back hair begins, her left side: behind the front hair, over the ear, behind it, the nape
def skin(v, x, y):
    """the skin of the head seen at a place of a picture"""
    o, d = ray(v, x, y); a = np.linspace(2.4, 3.9, 3000); q = o + a[:, None] * d; r = np.linalg.norm(q - C0, axis=1); u = (q - C0) / r[:, None]; m = np.flatnonzero(r < .3); k = np.flatnonzero(r[m] < rs_(u[m])); return q[m[k[0]]] if len(k) else q[m[(r[m] - rs_(u[m])).argmin()]]
BORDER = np.array([skin('f', *p) for p in BORDER_F]); BORDER[0, 0] = 0; BORDER = np.vstack([BORDER, [skin('f', 817, 358) * [0, 1, 1]]])   # (to the middle of the nape)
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
PART_G = [(764.8, 187.5, .0006), (765, 180, .0007), (764.6, 172, .0011), (764.0, 165, .0018), (764.4, 157.5, .0030)]; _p = np.array([on_skull('g', x, y, h) for x, y, h in PART_G] + [mid(685, 150.5) - [.0012, 0, 0], mid(698, 144.5) - [.0016, 0, 0]]); _s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(_p, axis=0), axis=1))]; PART = smoothed_(PchipInterpolator(_s, _p, axis=0)(np.linspace(0, _s[-1], 15)))   # (the parting, forehead to crown: a line on her scalp, where the front picture has it; its end as high as her side shows it)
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
    U_, T_ = [], []
    for p in F_FRONT:
        for at, dz in ((-.006, 0), (-.026, .0012), (-.045, .0050), (-.060, .0125), (.044, .0016), (.060, .0125)): o, d = ray('f', *p); q = o + d * ((at - o[0]) / d[0]) - [0, 0, dz]; r = np.linalg.norm(q - C0); u = (q - C0) / r; put(u, r - rs_(u[None])[0], False)   # (it rises gently from the parting: only a thumb's breadth off is it as full as her side shows it)
    for p in G_LEFT + G_RIGHT: u, t = touch('g', *p); put(u, t)
    for p in A_LEFT: u, t = touch('a', *p); put(u, t)
    for q in PART[::2]: r = np.linalg.norm(q - C0); u = (q - C0) / r; put(u, r - rs_(u[None])[0] + .002, False)
    print('front hair off the skull: most %.0f mm; the parting raised %.0f mm at the crown' % (max(T_) * 1e3, (np.linalg.norm(PART[-1] - C0) - rs_(unit((PART[-1] - C0)[None]))[0]) * 1e3))
    fr = Shell(U_, T_, 2e-5); sp = lambda p: C0 + unit(p - C0) * rs_(unit(p - C0))[:, None]; pt = PchipInterpolator(np.linspace(0, 1, len(PART)), PART, axis=0)(np.linspace(0, 1, 160)); d, i = cKDTree(sp(pt)).query(C0 + SU * SR[:, None]); hp = (np.linalg.norm(pt - C0, axis=1) - rs_(unit(pt - C0)))[i] + .0008; x = np.clip(d / .040, 0, 1); k = x * x * (3 - 2 * x); fr.t = np.where(x < 1, np.minimum(fr.t, hp + (np.maximum(fr.t, hp) - hp) * k), fr.t)   # (from the parting it rises gently, no steeper than hair combed over: full three fingers' breadth off)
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
L = []   # the locks: dict(p (n,3), n outward, w half breadth along it, h half depth, kind, chain, at (node), tone, count)
def lock(p, n, w, h, kind, chain=-1, node=None, tone=0., count=1., wave=0.): L.append(dict(p=p, n=n, w=np.broadcast_to(w, len(p)).copy(), h=np.broadcast_to(h, len(p)).copy(), kind=kind, chain=chain, node=np.full(len(p), -1.) if node is None else node, tone=tone, count=count, wave=wave))
T16 = np.linspace(0, 1, NP)
# ---- a: combed back
def cap():
    """what is seen; under it; under that: from behind the front hair, fanning out from the end of the parting, over the full back to the band"""
    n = 0; wn = np.random.default_rng(8)
    for sd in (1, -1):
        B_ = BORDER * [sd, 1, 1]; B_[0] = PART[-1]
        if sd < 0: B_ = np.vstack([B_[:1], [BORDER[0] * [0, 1, 1] + [0, .0012, 0]], B_[1:]])   # (on her right it first goes over the middle)
        s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(B_, axis=0), axis=1))]; bc = PchipInterpolator(s, B_, axis=0); L0 = s[-1]; print('the border %.0f mm this side' % (L0 * 1e3)); fr = np.fft.irfft(np.fft.rfft(wn.normal(0, 1, 512)) * np.exp(-(np.arange(257) / 26.) ** 2)); fr = fr / fr.std(); lump = lambda a: np.interp(a / L0 * 470, np.arange(512), fr)   # (gentle waves across it, a finger broad)
        be_ = np.r_[0, np.cumsum(wn.uniform(.0085, .0140, 80))]; bt_ = wn.normal(0, 1, 81); bd_ = wn.normal(0, .0007, 81)   # (the hair lies in bunches a finger broad, each round of its own)
        for lay, (N, inn, drop) in enumerate(((150, .000, 1.), (84, .016, .86), (52, .034, .70))):
            N = int(N * L0 / .328)
            for k in range(N):
                a = (k + .5 + rng.uniform(-.35, .35)) / N * L0; q = np.clip(a / L0, 0, 1); low = ss(.62, .80, q); a0 = a * (.50 + .50 * ss(.34, .64, q)); r0, rb = bc(a0), bc(np.clip(a, 0, L0))
                if lay: g_ = (BAND - r0) * inn * 6 * rng.uniform(.6, 1.3); r0, rb = r0 + g_, rb + g_
                f_ = np.array([0, .10, 1.]) * .013 * (1 - ss(.30, .46, q)) * ss(.015, .11, q); r0, rb = r0 + f_, rb + f_; u0, ub = unit((r0 - C0)[None])[0], unit((rb - C0)[None])[0]; om = np.arccos(np.clip(ub @ UB, -1, 1)); t = np.linspace(0, 1, 60)[:, None]; u = (np.sin((1 - t) * om) * ub + np.sin(t * om) * UB) / np.sin(om) + (u0 - ub) * (1 - t) ** 2.4; u[:, 1] -= (np.sin(np.pi * t[:, 0]) * .10 * low); u = unit(u); sk = rs_(u); th = rs_(u, BACK.t); t = t[:, 0]
                lift = 1 - (1 - np.clip((t + .012) / (.20 + .06 * rng.random()), 0, 1)) ** 1.9; up = (.06 + .94 * lift) * drop; lp = lump(a); r = sk + .0015 + th * up + lp * .0021 * np.sin(np.pi * np.clip(t * 1.12, 0, 1)) ** .8 * ss(0, .010, th) + rng.normal(0, .0005); p = C0 + u * r[:, None]
                # into the band, each from its own side
                v = p[52] - BAND; v = v - AX * (v @ AX); e = BAND + unit(v[None])[0] * RB * (.88 - .22 * lay) * rng.uniform(.92, 1.02) - AX * .004; m = ss(.58, 1.0, t)[:, None]; p = p * (1 - m) + (e + (p - p[-1]) * .12) * m; p[-1] = e; p = smoothed(p, 2.6)
                q_ = along(p, NP, T16 ** 1.22); o = unit(q_ - C0); acr, o = side_of(q_, o); tb = 0.
                if lay == 0: ib = np.searchsorted(be_, a) - 1; ub_ = np.clip((a - (be_[ib] + be_[ib + 1]) / 2) / (be_[ib + 1] - be_[ib]) * 2, -1, 1); sg = np.sign(acr[2] @ (bc(min(a + .002, L0)) - bc(max(a - .002, 0)))); env = ss(0, .14, T16) * (1 - .6 * ss(.80, 1., T16)); q_ = q_ + o * ((bd_[ib] - .0015 * ub_ ** 2 + .0004) * env)[:, None]; o = unit(o + acr * (sg * ub_ * .60 * env)[:, None]); _, o = side_of(q_, o); tb = .55 * bt_[ib] - .35 * ub_ ** 2
                w = np.interp(T16, [0, .12, .45, .8, 1], [.0032, .0042, .0050, .0028, .0010]) * (1.1 if lay else 1.) * rng.uniform(.85, 1.2); lock(q_, o, w, w * .15, 0, tone=.30 * lp + .30 * rng.normal() + tb, wave=.3); n += 1
    print('combed back', n)
# ---- b: the front hair, from the parting
KEY = {  # name: (what it hangs on, half breadth in the picture, places); her right side is the picture's left
    'R1': (7, 3.0, [(763, 187), (752, 181.5), (746.5, 193), (743.4, 205), (741.2, 218), (740.4, 233), (741.2, 250), (743.3, 270)]),
    'R2': (7, 5.5, [(763, 180), (745, 181), (731, 197), (723, 222), (724, 248), (728, 272)]),
    'R3': (7, 7.5, [(763, 170), (738, 172), (717, 188), (704, 215), (698, 242), (694.5, 270)]),
    'R4': (7, 7.0, [(763, 162), (728, 164), (703, 182), (688, 210), (679, 240), (675, 274)]),
    'R5': (3, 13., [(763, 155), (720, 157), (691, 176), (673, 205), (664, 240), (665, 275, 690), (673, 315, 696), (687, 351, 697)]),
    'R6': (3, 12.5, [(763, 150), (713, 152), (683, 170), (664, 200), (652, 240), (647, 285, 699), (651, 336, 702)]),
    'RM': (4, 11., [(763, 147), (709, 148, 703), (678, 167, 706), (657, 198, 708), (643, 238, 709), (635, 279, 711), (643, 322, 712)]),
    'R7': (4, 11.5, [(763, 144), (706, 144, 703), (675, 162, 708), (654, 195, 712), (638, 232, 715), (627, 265, 717), (630, 303, 717)]),
    'R8': (5, 7.5, [(763, 148), (704, 150, 704), (672, 176, 710), (657, 228, 712), (655, 285, 712), (657, 330, 716), (667, 370, 714), (689, 398, 706)]),
    'R9': (5, 8.5, [(763, 142), (707, 143, 706), (674, 169, 714), (655, 226, 720), (650, 285, 716), (653, 335, 718), (660, 382, 714), (675, 417, 708), (694, 439, 702)]),
    'L1': (8, 3.2, [(763, 186), (780, 182, 656), (790, 196, 648), (797, 212, 646), (800.6, 228, 648), (801, 246, 655), (798.6, 263, 661)]),
    'L2': (8, 5.0, [(763, 180), (780, 181, 662), (799, 200, 655), (809, 230, 654), (813, 256, 672), (815, 277, 686)]),
    'L3': (1, 10., [(763, 170), (789, 166, 675), (813, 188, 683), (826, 228, 690), (829.5, 268, 700), (828, 292, 702), (824, 312, 703), (811.5, 346, 694)]),
    'L4': (2, 6.5, [(763, 160), (797, 156, 697), (823, 182, 706), (835, 228, 716), (838, 275, 731), (836.5, 310, 736), (833, 345, 737), (826, 375, 733), (817, 398, 727)]),
    'L5': (2, 6.0, [(763, 145), (803, 146, 707), (830, 174, 716), (842, 220, 726), (843, 268, 738), (841, 302, 745), (838.5, 332, 748), (836, 354, 749), (831.5, 378, 748), (822, 407, 740), (811, 431, 728)])}
ROOT = {}
PCP = PchipInterpolator(np.linspace(0, 1, len(PART)), PART, axis=0); _gy = proj('g', PCP(np.linspace(0, 1, 200)))[:, 1]
def share(y):
    """how far along the parting it is so high in the front picture"""
    return float(np.interp(-y, -_gy, np.linspace(0, 1, 200)))
def front():
    kc = {}; mm = .895e-3; n = 0
    for k, (ch, w, P_) in KEY.items():
        q = np.array([p3(p) for p in P_]); y = P_[0][1]; q[0] = PCP(share(y)) + unit((PART[6] - C0)[None])[0] * .001; kc[k] = along(off(along(q, 40), (.0052 if k in ('L4', 'L5', 'R8', 'R9', 'RM', 'R7') else .0046 if k in ('L3', 'R5', 'R6') else .0030) * ss(0, .12, np.linspace(0, 1, 40)), 9), 40)
    # the sheet of hair under the locks that are seen: from one of these curves to the next (over her brow so short that her skin shows between their points)
    SHORT = {'R1R2': .52, 'R2R3': .80, 'R3R4': .82, 'L1L2': .74, 'L2L3': .86}
    for sd, names in ((-1, ['R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'RM', 'R7']), (1, ['L1', 'L2', 'L3', 'L4', 'L5'])):
        for a, b in zip(names[:-1], names[1:]):
            m = 10 if a in ('R1', 'R2', 'L1') else 13
            for i in range(m * 3 if a not in ('R1', 'L1') else m * 2):
                lay = i // m; i = i % m
                x = (i + rng.uniform(.2, .8)) / m; edge_ = a in ('R1', 'L1'); x = .16 + .84 * x if edge_ else x; A, B_ = kc[a], kc[b]; ea = min(1., .92 if a not in ('R5', 'R6', 'RM', 'L3', 'L4') else .74); eb = .92 if b not in ('R5', 'R6', 'RM', 'R7', 'L3', 'L4', 'L5') else .72; ea, eb = (ea * SHORT.get(a + b, 1.), eb * SHORT.get(a + b, 1.)); end = (ea * (1 - x) + eb * x) * (rng.uniform(.72, .88) if not lay else rng.uniform(.50, .66) if lay == 1 else rng.uniform(.34, .48)); la, lb = [np.linalg.norm(np.diff(c, axis=0), axis=1).sum() for c in (A, B_)]
                p = along(A, NP, np.linspace(0, ea, NP)) * (1 - x) + along(B_, NP, np.linspace(0, eb, NP)) * x; p = along(p, NP, np.linspace(0, min(end / max(ea * (1 - x) + eb * x, .1), 1), NP)); o = unit(p - C0); h_ = np.linalg.norm(p - C0, axis=1) - rs_(o); p = p - o * np.clip((.0022 + .0010 * lay if edge_ else .0030 + .0075 * lay) * ss(.02, .25, T16), 0, np.maximum(h_ - .0012 - .0008 * (2 - lay), 0))[:, None] + rng.normal(0, .0008, 3) * ss(0, .1, T16)[:, None];   # (never into her scalp)
                p[:, 0] += sd * .0007 * (1 - ss(0, .1, T16)); _, o = side_of(p, o); w = np.interp(T16, [0, .2, .55, .85, 1], [.0030, .0045, .0040, .0018, .0003]); ch = KEY[a][0] if x < .5 else KEY[b][0]; lock(p, o, w, w * .5, 1, chain=ch, tone=-1.10 + .22 * rng.normal(), wave=.4); n += 1
    # the locks that are seen: each of several, spread over its flat round, drawn together to a point; their roots side by side all along the parting
    pc = PchipInterpolator(np.linspace(0, 1, len(PART)), PART, axis=0); at = {k: share(P_[0][1]) for k, (_, _, P_) in KEY.items()}; seen = []
    for k, (ch, w0, P_) in KEY.items():
        sd = [q for q in KEY if q[0] == k[0] and q not in ('R8', 'R9')]; be = sorted(at[q] for q in sd if at[q] < at[k] - .01); af = sorted(at[q] for q in sd if at[q] > at[k] + .01); s0 = (at[k] + be[-1]) / 2 if be else 0.; s1 = (at[k] + af[0]) / 2 if af else 1.
        if k in ('R8', 'R9'): s0, s1 = .74, 1.
        seen.append((k, ch, w0, kc[k], max(s0, at[k] - .16), min(s1, at[k] + .16), 1.))
    # (smaller ones between them, each to its own point, some before and some behind)
    for a, b, xs in (('R2', 'R3', (.36,)), ('R3', 'R4', (.30, .66)), ('R4', 'R5', (.28, .60)), ('R5', 'R6', (.5,)), ('L1', 'L2', (.5,)), ('L2', 'L3', (.34, .66)), ('L3', 'L4', (.5,))):
        for x in xs:
            ea, eb = (.95 if q[1] in '1234' and q not in ('L3', 'L4') else .60 for q in (a, b)); q = along(kc[a], 40, np.linspace(0, ea, 40)) * (1 - x) + along(kc[b], 40, np.linspace(0, eb, 40)) * x; e = rng.uniform(.88, 1.); q = along(q, 40, np.linspace(0, e, 40)); a_, o_ = side_of(q, unit(q - C0)); tt = np.linspace(0, 1, 40); q = q + a_ * (rng.normal(0, .0016) * tt ** 2)[:, None] + o_ * (rng.uniform(-.0012, .0022) * ss(.1, .6, tt))[:, None]; m_ = at[a] * (1 - x) + at[b] * x; seen.append((a[0] + '~', KEY[a][0] if x < .5 else KEY[b][0], rng.uniform(3.4, 5.2), q, m_ - .05, m_ + .05, .8))
    for k, ch, w0, c, s0, s1, many in seen:
        atk = (s0 + s1) / 2 if k not in at else at[k]; m = int(np.clip(w0 * 1.3 * many, 4, 16)); o = unit(c - C0); a_, o_ = side_of(c, o); tt = np.linspace(0, 1, 40); pr = np.interp(tt, [0, .18, .5, .66, .82, .93, 1], [.55, .85, 1., .86, .46, .16, .01]); lift = .0012 if k in ('R1', 'R2', 'L1') else .0020; low = k in ('R8', 'R9', 'L5'); fat = .85 if k in ('RM', 'R7', 'R8', 'R9', 'L4', 'L5') else .42
        dr = np.sign(a_[0] @ pc(atk, 1)); wr = 1 - ss(0, .42, tt); up = ss(0, .30, tt); sx = -1. if k[0] == 'R' else 1.
        for i in range(m):
            r = np.sqrt((i + .5) / m); th = i * 2.399 + .7; u, v = r * np.cos(th), r * np.sin(th); e = 1 - .07 * abs(u) ** 1.5 - .03 * rng.random() ** 1.5; s_ = np.clip((s0 + s1) / 2 + dr * u * (s1 - s0) * .56 + rng.normal(0, .008), 0, 1); root = pc(s_) + np.array([sx * .0007, 0, 0]) + np.array([rng.normal(0, .00022), 0, 0]); q0 = c + a_ * (u * w0 * mm * pr)[:, None]; q = q0 + (root - q0[0]) * wr[:, None]
            dep = v * w0 * mm * (.42 + (fat - .42) * ss(.15, .5, tt)) * pr * (1 - .6 * ss(.2, 1., dr * u) * (atk > .9)) + lift - (.0050 * (1 - ss(.30, .62, tt)) if low else 0.); q = q + o_ * (dep * up)[:, None]; dv = rng.normal(0, 1, 2) * w0 * mm * .10; q = q + a_ * (dv[0] * np.sin(np.pi * tt) * tt)[:, None] + o_ * (dv[1] * .6 * np.sin(np.pi * tt) * tt)[:, None]
            p = along(q, NP, np.linspace(0, e, NP)); out = (o_ * .85 + a_ * u * .6)[np.clip((np.linspace(0, e, NP) * 39).round().astype(int), 0, 39)]; _, out = side_of(p, unit(out)); w = np.interp(T16, [0, .15, .55, .75, .90, 1], [.75, .9, 1., .80, .40, .03]) * w0 * mm * .56; h = w * (.45 if fat < .5 else .8) * np.interp(T16, [0, .10, .3], [.25, .6, 1.]); lock(p, out, w, h, 2, chain=ch, tone=.6 * rng.normal() + .25 * v, wave=.3); n += 1
    print('front', n); return kc
# ---- c: the tail
TAIL_F = [(884, 229), (899, 233), (912, 246), (921, 271), (924, 302), (916, 350), (908, 400), (909, 450), (917, 500), (921, 540), (918, 578), (914, 615), (910, 650), (907, 677)]   # its middle, her side's picture
TAIL_A = [18, 20, 24, 28, 31, 36, 43, 47, 49, 45, 39, 31, 23, 15]; TAIL_B = [15, 17, 21, 27, 34, 41, 47, 54, 60, 56, 48, 38, 27, 15]   # half its depth there, half its breadth from behind
def tail():
    mm = .915e-3; o = []
    for p in TAIL_F: a, d = ray('f', *p); o.append(a + d * (-a[0] / d[0]))
    c = along(np.array(o), 60); t = np.linspace(0, 1, 60); ln = np.linalg.norm(np.diff(c, axis=0), axis=1).sum(); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.array(o), axis=0), axis=1))]; s /= s[-1]; A = np.interp(t, s, TAIL_A) * mm; Bb = np.interp(t, s, TAIL_B) * mm; X_ = np.array([1., 0, 0]); T = unit(np.gradient(c, axis=0)); E2 = unit(np.cross(T, X_)); n = 0; print('tail %.0f mm' % (ln * 1e3))
    for ring, (N, rr, sub) in enumerate(((19, .86, 9), (12, .52, 6), (5, .2, 5))):
        for k in range(N):
            th = (k + rng.uniform(-.22, .22)) / N * 2 * np.pi + ring; e0 = rng.uniform(.78, 1.0) if ring else np.clip(rng.normal(.90, .07), .74, 1.); bow = rng.normal(0, 1, 3); w0 = (.0082 if ring == 0 else .0095) * rng.uniform(.8, 1.25); tone0 = rng.normal(0, .6)
            cv = rr * (1 + .10 * bow[0] * np.sin(np.pi * t)) ; ang = th + .24 * bow[1] * np.sin(np.pi * t * .9) + .20 * bow[2] * np.sin(2.6 * np.pi * t) * t; mid = c + X_ * (np.cos(ang) * cv * Bb)[:, None] + E2 * (np.sin(ang) * cv * A)[:, None]; out = unit(X_ * (np.cos(ang) / Bb)[:, None] + E2 * (np.sin(ang) / A)[:, None]); acr, out = side_of(mid, out); pr = np.interp(t, [0, .06, .3, .62 * e0, .86 * e0, e0], [.36, .55, 1., .95, .50, .05])
            for j in range(sub):
                r = np.sqrt((j + .5) / sub); f = j * 2.399 + k; u, v = r * np.cos(f), r * np.sin(f); e = e0 * (1 - .10 * rng.random()); q = mid + acr * (u * w0 * pr)[:, None] + out * (v * w0 * .45 * pr)[:, None]; dv = rng.normal(0, 1, 2) * .0014; q = q + acr * (dv[0] * np.sin(np.pi * t * 1.4) * t)[:, None] + out * (dv[1] * np.sin(np.pi * t) * t)[:, None]; tt = np.linspace(0, e, NP); p = along(q, NP, tt); ii = np.clip((tt * 59).round().astype(int), 0, 59); oo = unit(out[ii] * .85 + acr[ii] * u * .6); _, oo = side_of(p, oo); w = np.interp(T16, [0, .06, .3, .7, .9, 1], [.40, .6, 1., .95, .5, .08]) * w0 * .50; lock(p, oo, w, w * .6, 3, chain=0, tone=tone0 * .6 + .4 * rng.normal(), wave=.5); n += 1
    print('tail', n); return c
# ---- d: loose hairs: over the crown, at the nape, about the tail
def loose(c):
    n = 0
    for k in range(20):   # (over the back's shape, a finger's breadth off at most)
        s = rng.integers(0, 2) * 2 - 1; r0 = BORDER[0] * .8 + BORDER[2] * .2 if k % 3 else BORDER[rng.integers(1, 8)]; r0 = r0 * [s, 1, 1]; u0 = unit((r0 + rng.normal(0, .004, 3) - C0)[None])[0]; u1 = unit((UB + rng.normal(0, .10, 3))[None])[0]; om = np.arccos(u0 @ u1); t = T16[:, None] * rng.uniform(.5, .95); u = (np.sin((1 - t) * om) * u0 + np.sin(t * om) * u1) / np.sin(om); th = rs_(u, BACK.t); p = C0 + u * (rs_(u) + th * ss(-.02, .2, T16) + .0006 + np.abs(rng.normal(0, .0014)) * np.sin(np.pi * T16))[:, None]; lock(p, side_of(p, u)[1], .0022, .0008, 4, tone=-.4, count=.04, wave=.35); n += 1
    for k in range(26):   # (the nape: short ones that hang)
        s = rng.integers(0, 2) * 2 - 1; r0 = BORDER[-1 - rng.integers(0, 5)] * [s, 1, 1] + rng.normal(0, .003, 3); d = np.array([-s * .12 + rng.normal(0, .12), -1., -.38 + rng.normal(0, .12)]); ln = rng.uniform(.018, .046); cu = rng.normal(0, .6, 2); p = r0 + unit(d[None]) * (T16 * ln)[:, None] + np.stack([cu[0] * .007 * T16 ** 2, 0 * T16, (.004 + .007 * cu[1]) * T16 ** 2], 1); o = np.tile(unit(np.array([[s * .3, .2, -1.]])), (NP, 1)); lock(p, side_of(p, o)[1], np.interp(T16, [0, .5, 1], [.0014, .0022, .0014]), .0012, 4, tone=-.2, count=.06, wave=.5); n += 1
    for k in range(9):   # (beside the front locks)
        nm = [q for q in KEY if q not in ('R1', 'R2', 'L1')][rng.integers(0, len(KEY) - 3)]; q = along(KC[nm], NP, np.linspace(rng.uniform(.0, .2), 1, NP)); o = unit(q - C0); a, o = side_of(q, o); p = q + a * (rng.normal(0, .0034) * T16)[:, None] + o * (np.abs(rng.normal(0, .004)) * np.sin(np.pi * T16 * .8))[:, None]; lock(p, o, np.interp(T16, [0, .6, 1], [.0010, .0016, .0008]), .0008, 4, chain=KEY[nm][0], tone=.2, count=.08, wave=1.); n += 1
    for k in range(34):   # (about the tail)
        t0 = rng.uniform(0, .5); q = along(c, NP, np.linspace(t0, rng.uniform(t0 + .3, 1.), NP)); th = rng.uniform(0, 6.283); r = np.interp(np.linspace(t0, 1, NP), [0, .1, .4, .8, 1], [.012, .020, .040, .044, .020]) * (.45 + rng.uniform(.45, .72) * ss(0, .40, T16)); d = np.array([np.cos(th), 0, np.sin(th)]); p = q + d * r[:, None] + rng.normal(0, .004, 3) * T16[:, None]; lock(p, side_of(p, np.tile(d, (NP, 1)))[1], np.interp(T16, [0, .6, 1], [.0014, .0022, .0008]), .0010, 4, chain=0, tone=.2, count=.10, wave=1.); n += 1
    print('loose', n)
# ---- what they hang on: rows of points that swing (WifeHair), each lock's points told off along them
HL_G = [(781, 198), (797, 203), (811, 212), (822, 226), (830, 243)]; HL_F = [(726, 262), (733, 284), (741, 276)]   # the hairline, her left: over the brow (from before), by the temple and before the ear (from her side); then as the back hair begins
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
    s = np.where(inn, d, -d) * .092; r = np.linalg.norm(P - C0, axis=1); m = (r < .17) & (P[:, 1] > .50); s = np.where(m, s, -.1); dp = cKDTree(along(PART, 200)).query(P)[0]; dark = ss(-.0015, .0050, s) * (1 - .80 * np.exp(-(dp / .0011) ** 2) * (P[:, 2] > PART[-1][2] - .002)); tf, tb = rs_(u, FRONT.t), rs_(u, BACK.t); bz = ss(-.012, .012, P[:, 2] - PART[-1][2] + (PART[-1][1] - P[:, 1]) * .32); T = tf * bz + tb * .75 * (1 - bz); near = 1 - ss(.002, .014, dp); up = np.clip(T - .002 - .0075 * (1 - near), 0, .024) * ss(.0005, .024, s); return s, dark, u * up[:, None]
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
    cap(); KC = front(); c = tail(); loose(c); nodes, base, ids = chains(c); g = grown_(); A = lambda k: np.stack([l[k] for l in L]); P = A('p'); o = dict(p=P, n=A('n'), w=A('w'), h=A('h'), node=A('node'), kind=A('kind'), chain=A('chain'), tone=A('tone'), count=A('count'), wave=A('wave'), seed=rng.random(len(L)), nodes=nodes, base=base, ids=np.array(ids), band=BAND, axis=AX, upb=UPB, part=PART, border=BORDER)
    fr = np.isin(o['kind'], (1, 2)) | ((o['kind'] == 4) & (o['chain'] > 0)); q_ = off(o['p'][fr], (.0009 + .5 * np.minimum(o['h'][fr], .003)) * ss(0, .12, T16), 3); print('front locks moved off her skin: most %.1f mm, of them over 1 mm %d' % (1e3 * np.linalg.norm(q_ - o['p'][fr], axis=-1).max(), (np.linalg.norm(q_ - o['p'][fr], axis=-1).max(1) > .001).sum())); o['p'][fr] = q_
    sk_ = np.zeros(len(L)); fk = np.flatnonzero(np.isin(o['kind'], (1, 2))); pl = along(PART, 400); pd = unit(np.gradient(pl, axis=0)); e_ = pd[cKDTree(pl).query(o['p'][fk, 0])[1]]; Tr = unit(o['p'][fk, 1] - o['p'][fk, 0]); ar = unit(np.cross(Tr, o['n'][fk, 0])); al, be = (ar * e_).sum(1), (Tr * e_).sum(1); sk_[fk] = np.clip(be / np.where(np.abs(al) < .3, np.inf, al), -1.5, 1.5); print('the parting askew to its locks: median %.2f most %.2f' % (np.median(np.abs(sk_[fk])), np.abs(sk_).max())); o['askew'] = sk_; o['long'] = np.linalg.norm(np.diff(o['p'], axis=1), axis=2).sum(1)
    q = {k: g(o[k]) for k in ('p', 'nodes', 'band', 'part', 'border')}; tl = o['chain'] == 0; k0 = base[0]; b1 = q['band'] - BAND; q['p'][tl] = o['p'][tl] + b1; q['nodes'][k0[0]:k0[0] + k0[1]] = o['nodes'][k0[0]:k0[0] + k0[1]] + b1   # (the tail is as long and hangs as far off as the pictures have it, though her head is a little smaller)
    np.savez(W + 'locks.npz', **{('pic_' + k if k in q else k): v for k, v in o.items()}, **q); print(len(L), 'locks')
