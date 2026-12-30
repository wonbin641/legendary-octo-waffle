"""Her sneaker, made here: a plain white low shoe with a thick stitched sole, laces and a bow; no maker's mark. Its measures from the pictures
   (length, heights of sole, collar, tongue); its shape its own. In the shoe's own millimetres: t forward from the back of the foot's heel,
   w outward (her left foot), y up from the ground. -> w/shoe.npz (the left one, at rest in the body's place), w/shoe_h.npz (the relief of its panels)"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, base as B
from scipy.interpolate import CubicSpline, PchipInterpolator as PI
from place import *
D = np.array([-.123, .992]); D = D / np.linalg.norm(D); HEEL = np.array([.1908, -.0112]); GROUND = -.8462 - .025   # (its way and place under her left foot; the ground 25 mm under the foot)
def world(q):
    """(t, w, y) mm -> the body's place, metres"""
    q = np.asarray(q, float) / 1e3; n = np.array([D[1], -D[0]]); xz = HEEL + q[..., :1] * D + q[..., 1:2] * n; return np.stack([xz[..., 0], GROUND + q[..., 2], xz[..., 1]], -1)
def local(X):
    """the way back: the body's place (her left foot; for the right one x turned about) -> (t, w, y) mm"""
    X = np.asarray(X, float); n = np.array([D[1], -D[0]]); d = X[..., [0, 2]] - HEEL; return np.stack([d @ D, d @ n, X[..., 1] - GROUND], -1) * 1e3
PLAN = np.array([(-11.9, -17.1), (-8.9, -3.3), (0, 8.5), (15.9, 15.6), (44.7, 17.9), (79.5, 19.1), (109.4, 23.2), (139.2, 29.4), (164, 31.4), (186.9, 26.5), (204.8, 14), (216.7, -0.5), (222.2, -18.9), (219.2, -35.3), (208.8, -47.8), (193.9, -54.6), (169, -57.5), (139.2, -56.5), (109.4, -53.2), (79.5, -50.1), (44.7, -52.1), (15.9, -49.8), (0, -42.8), (-8.9, -31)], float)
def ring(P, n, close=True):
    q = np.vstack([P, P[:1]]); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; c = CubicSpline(d, q, bc_type='periodic'); u = np.linspace(0, d[-1], n + 1)[:-1] if close else np.linspace(0, d[-1], n + 1); return c(u), u / d[-1], c(u, 1)
grd = lambda t: np.interp(t, [-12, -6, 0, 150, 170, 190, 210, 228], [2.2, .6, 0, 0, .5, 2.4, 5.8, 10.])   # (the ground side: a little up at the heel's end, more at the toe)
tops = PI([-14, 0, 40, 80, 120, 160, 200, 230], [30.5, 30.5, 28.5, 25, 21, 17.5, 16.5, 19.])   # (the sole's upper edge)
def bump(p): return 7.5 * np.exp(-(np.maximum(np.abs(p[:, 1] + 19) - 13, 0) / 5.) ** 2) * (p[:, 0] > 180)   # (the bumper before the toe)
def grid(P, uv0, uv1, wrap):
    """a net of points (rows, columns, 3): points, places, triangles; the last column again the first where it goes round"""
    r, c = P.shape[:2]; i = np.arange(r * c).reshape(r, c); a, b, d, e = i[:-1, :-1], i[:-1, 1:], i[1:, 1:], i[1:, :-1]; T = np.concatenate([np.stack([a, b, d], -1).reshape(-1, 3), np.stack([a, d, e], -1).reshape(-1, 3)]); u = np.stack(np.meshgrid(np.linspace(uv0[0], uv1[0], c), np.linspace(uv0[1], uv1[1], r)), -1).reshape(-1, 2); return P.reshape(-1, 3), u, T
def sole(n=300):
    p, u, d = ring(PLAN, n, False); p[-1] = p[0]; o = np.c_[d[:, 1], -d[:, 0]]; o /= np.linalg.norm(o, axis=1, keepdims=True); o = o * np.sign(((p - PLAN.mean(0)) * o).sum(1).mean()); g = grd(p[:, 0]); h = tops(p[:, 0]) + bump(p); H = h - g; bf = bump(p) / 7.5; rows = []   # (outward mm, how high: a share of the wall and mm)
    for out, k, mm in ((-9, 1, -1.0), (-4.0, 1, -.2), (-1.6, 1, 0), (-.5, 1, -.5), (0, 1, -1.5), (.1, 1, -3.0), (-.45, 1, -3.7), (-.45, 1, -4.4), (.2, 1, -5.1), (.35, .62, 0), (.15, .42, 0), (.4, .24, 0), (.7, .12, .6), (.3, 0, 1.2), (-1.4, 0, .1), (-4, 0, 0), (-14, 0, 0), (-26, 0, 0)):
        ou = out + bf * (.7 if out > -3 else 0); y = g + H * k + mm; y = np.maximum(y, g + (0 if k == 0 else .5)); rows.append(np.c_[p + o * np.broadcast_to(ou, len(p))[:, None], y])
    P = np.stack(rows); return grid(P, (0, .74), (1, .98), True)
def under(n=300):
    """the ground side of the sole, from where its edge ends to the middle"""
    v, uv, _ = sole(n); r = v.reshape(-1, n + 1, 3)[-1]; t = np.clip(r[:, 0], 22, 196); mid = np.c_[t, MIDW(t), grd(t)]; P = np.stack([r + (mid - r) * k for k in (0, .35, .7, 1.)]); return grid(P, (0, .978), (1, .98), True)
OPEN = np.array([(-0.8, 0, 103), (-0.3, 9, 102.5), (2.3, 16.9, 98.5), (9.8, 24.9, 90), (23.8, 28.8, 82.5), (38.3, 30.2, 80), (52.7, 28.8, 85.5), (64.6, 25.3, 94), (72.6, 22.3, 97.4), (79.5, 20.8, 95.1), (94.4, 20.3, 86.6), (117.3, 19.8, 75), (139.2, 19.3, 62), (154.1, 18.3, 54.6), (158.6, 15.9, 53.2), (160.6, 7.9, 52.9), (161.1, 0, 52.9)], float)
RISE = np.array([(-11.9, 30), (29.8, 13.6), (79.5, 11.5), (129.2, 16.5), (164, 21.8), (188.9, 22.7), (208.8, 24.7), (226.7, 25.7)], float); BULGE = np.array([(-11.9, 0.8), (0, 1.8), (39.8, 2.7), (99.4, 3.7), (149.1, 4.2), (188.9, 4.5), (226.7, 3.5)], float)   # (how steeply the upper leaves the sole and how far it swells over it, along the foot)
def opening(n):
    """the edge of the opening: collar from the heel's back round and the throat: left and right halves by their own points (t, half width, y)"""
    k = OPEN; L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(k, axis=0), axis=1))]; return PI(L / L[-1], k)
MIDW = lambda t: np.interp(t, [-12, 40, 110, 162, 228], [-17, -17, -14, -14, -19])   # (the shoe's own middle line)
def upper(n=360, m=46):
    """from the sole's edge up to the opening: every curve leaves the sole steeply and comes to the opening along the foot"""
    p, u, d = ring(PLAN, n, False); p[-1] = p[0]; o = np.c_[d[:, 1], -d[:, 0]]; o /= np.linalg.norm(o, axis=1, keepdims=True); o = o * np.sign(((p - PLAN.mean(0)) * o).sum(1).mean()); lat = u < .5; i_toe = np.argmax(p[:, 0]); ut = u[i_toe]; k = np.where(np.arange(n + 1) <= i_toe, u / ut, (1 - u) / (1 - ut)); sd = np.where(np.arange(n + 1) <= i_toe, 1., -1.)
    s_t = np.interp(k, [0, .10, .22, .36, .50, .66, .80, .92, 1], [0, .13, .27, .42, .56, .72, .85, .95, 1]); e = opening(0)(s_t); O_ = np.c_[e[:, 0], MIDW(e[:, 0]) + sd * e[:, 1], e[:, 2]]; S0 = np.c_[p - o * 3.2, tops(p[:, 0]) - 2.5]; ln = np.linalg.norm(O_ - S0, axis=1)
    toe = np.clip((p[:, 0] - 150) / 60, 0, 1); toe = toe * toe * (3 - 2 * toe); a = np.interp(p[:, 0], *RISE.T); bul = np.interp(p[:, 0], *BULGE.T); T0 = np.c_[o * bul[:, None] * 1.4, a]; back = np.c_[np.where(e[:, 0] < 60, 0, 1.) * np.interp(e[:, 0], [60, 80, 125, 162], [0, .25, .62, 1.]), sd * np.interp(e[:, 0], [-9, 0, 20, 60, 80, 130, 155, 162], [.0, .15, .35, .6, .9, .95, .55, .0]), -np.interp(e[:, 0], [-9, 40, 68, 90, 130, 155, 162], [1., 1., 1., .72, .50, .26, .13])]; back[:, 0] += np.where(e[:, 0] < 5, -.22, 0); back = back / np.linalg.norm(back, axis=1, keepdims=True); b = ln * np.interp(e[:, 0], [-9, 40, 90, 130, 162], [.36, .34, .40, .45, .56]); T1 = back * b[:, None]
    v = np.linspace(0, 1, m)[:, None, None]; P = (1 - v) ** 3 * S0 + 3 * (1 - v) ** 2 * v * (S0 + T0) + 3 * (1 - v) * v ** 2 * (O_ + T1) + v ** 3 * O_; return P, O_, k, sd
def dist(f, X):
    """how far (mm) from the line f = 0 on the net X (rows, columns, 3)"""
    du, dv = np.gradient(f, axis=1), np.gradient(f, axis=0); xu, xv = np.gradient(X, axis=1), np.gradient(X, axis=0); a, b, c = (xu * xu).sum(-1), (xu * xv).sum(-1), (xv * xv).sum(-1); dt = np.maximum(a * c - b * b, 1e-9); return f / np.sqrt(np.maximum((c * du * du - 2 * b * du * dv + a * dv * dv) / dt, 1e-12))
ss = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))
def relief(P, O_):
    """the panels laid on the upper: how high (mm) at each point of a fine net"""
    t, w, y = P[..., 0], P[..., 1], P[..., 2]; side = w - MIDW(t); from_top = np.cumsum(np.r_[np.linalg.norm(np.diff(P[::-1], axis=0), axis=2), np.zeros((1, P.shape[1]))][::1], 0)[::-1]; h = np.zeros_like(t); thr = O_[None, :, 0]; panels = []
    step = lambda d, up=1.6: up * ss(-.45, .45, d); stitch = lambda d, at, s: -.26 * np.exp(-((d - at) / .42) ** 2) * (.55 + .45 * np.cos(s * 2 * np.pi / 2.6)); run = np.cumsum(np.r_['1', np.zeros((P.shape[0], 1)), np.linalg.norm(np.diff(P, axis=1), axis=2)], 1)
    d = PI([50, 57, 60, 64, 70, 80, 100, 150, 162], [-9, -6, -3, 3, 11, 14.6, 14.4, 13.5, 11.])(np.clip(thr, 50, 162)) - from_top; d = np.where(thr > 57, d, -6 - .5 * (57 - thr)); h += step(d); panels.append(d); h += stitch(d, 2.2, run)   # (round the laces, its lower edge straight along her foot; it ends at the collar)
    ed = PI([100, 130, 150, 168, 186, 200, 209, 215, 219, 230], [36, 36, 36.2, 37.6, 38.8, 38.2, 36.2, 33.8, 32.2, 30.5])(np.clip(t, 100, 230)); q = (y - ed, t - 141.5 - 2.5 * np.sin(np.clip((y - 40) / 18, 0, 1) * np.pi)); r_ = 9.; a_, b_ = np.maximum(r_ - q[0], 0), np.maximum(r_ - q[1], 0); f = np.where((q[0] < r_) & (q[1] < r_), r_ - np.hypot(a_, b_), np.minimum(q[0], q[1])); d = np.clip(-dist(f, P), -40, 40); h += step(d, 1.3); h += stitch(d, 1.9, run + y) + stitch(d, 3.4, run + y); panels.append(d)   # (the piece round the toe: it goes back along her foot and leaves the toe's top open, turning up to the laces with a round corner)
    f = PI([0, 20, 32, 58, 81, 110], [38, 42.5, 47.5, 64, 82, 98])(np.clip(y, 0, 110)) - t; dh = dist(f, P); on = ss(0., 2.0, -panels[0]) * (np.abs(side) > 12); h -= .80 * np.exp(-(dh / .42) ** 2) * on; h += stitch(dh, 1.9, y) * on; panels.append(np.where(on > .5, dh, -9.))   # (the seam before the heel)
    f = PI([0, 15, 30, 44, 58, 70, 84, 110], [95, 96, 99, 106.5, 117.5, 126, 133, 142])(np.clip(y, 0, 110)) - t; d = dist(f, P); on = ss(-.45, .45, -panels[0]) * ss(.5, -.5, dh); h += step(d, .55) * on; h += (stitch(d, 1.9, y * 1.3) + stitch(d, 3.4, y * 1.3)) * on; panels.append(np.where(on > .5, d, -9.))   # (the side's front edge, two rows of stitches; the side ends at that seam)
    al = np.abs(side); q = (y - (70.5 - 10.5 * np.exp(-(side / 12.) ** 4) + 2. * np.exp(-((al - 17.) / 6.) ** 2)), 21 - t); r_ = 6.; a_, b_ = np.maximum(r_ - q[0], 0), np.maximum(r_ - q[1], 0); f = np.where((q[0] < r_) & (q[1] < r_), r_ - np.hypot(a_, b_), np.minimum(q[0], q[1])); d = np.clip(dist(f, P), -40, 40); h += step(d, 1.4); h += stitch(d, 2.2, run); panels.append(d)   # (the piece at the top of her heel: deepest in the middle, it ends at the collar)
    d2 = np.clip(dist(np.minimum(8.5 - al, 26 - t), P), -40, 40); bk = (t < 22) * ss(1.0, 3.0, -d); h += step(d2, .5) * bk; h += stitch(d2, 1.6, y) * bk; panels.append(np.where(bk > .5, d2, -9.))   # (the strip down the back)
    pad = np.where(thr < 58, 1, ss(74, 58, thr)); h += 2.1 * pad * np.exp(-((from_top - 5.5) / 5.) ** 2) - .5 * pad * np.exp(-((from_top - 12.5) / 1.) ** 2)   # (the padded collar)
    return h
def strap(line, up, wid, thick, h=2., taper=None, uv=(.0, .02), nn=10):
    """a flat lace along a line; up: which way its flat side looks"""
    from scipy.interpolate import splprep, splev; line = np.asarray(line, float); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))]; c = CubicSpline(L, line) if len(line) > 2 else (lambda s, k=0: line[0] + (line[1] - line[0]) * (np.asarray(s)[:, None] / L[-1]) if k == 0 else np.tile((line[1] - line[0]) / L[-1], (len(s), 1))); s = np.linspace(0, L[-1], max(6, int(L[-1] / h))); q, d = c(s), c(s, 1); d /= np.linalg.norm(d, axis=1, keepdims=True); up = np.asarray(up, float); up = np.stack([np.interp(s, np.linspace(0, L[-1], len(up)), up[:, k]) for k in range(3)], 1) if up.ndim == 2 else np.tile(up, (len(s), 1)); b = np.cross(d, up); b /= np.linalg.norm(b, axis=1, keepdims=True); n = np.cross(b, d); a = np.linspace(0, 2 * np.pi, nn + 1); ex = lambda x, p: np.sign(x) * np.abs(x) ** p; tp = np.ones(len(s)) if taper is None else np.interp(s / L[-1], *taper); P = q[:, None] + b[:, None] * (ex(np.cos(a), .75)[None, :, None] * wid / 2 * tp[:, None, None]) + n[:, None] * (ex(np.sin(a), .8)[None, :, None] * thick / 2); p, u, T = grid(P, (0, 0), (1, 1), True); u = np.c_[u[:, 0], np.repeat(s, nn + 1) / 6.]; return p, u, T
def tongue():
    """a padded tongue laid round her instep, thin under the laces, thick over them, its sides drawn down under the leather's edge: its front and its back (points, places, triangles), the sheet in its middle, which way that looks and how thick it is"""
    TL = 114.6; ys = np.r_[np.linspace(0, .9, 44), .9 + .1 * np.sin(np.linspace(0, np.pi / 2, 17)[1:])]; k = [0, .24, .567, .73, .834, 1]; t, y = PI(k, [168, 145, 113, 99.5, 93, 84.5]), PI(k, [50.5, 65.5, 85, 98, 108, 125]); d = np.c_[t(ys, 1), y(ys, 1)]; d /= np.linalg.norm(d, axis=1, keepdims=True); t, y = t(ys), y(ys); inn = np.c_[-d[:, 1], d[:, 0]]
    hw = np.interp(ys, [0, .3, .6, .8], [19, 23, 25, 25.5]); c = np.clip((ys - .904) / .096, 0, 1); hw = np.where(ys > .904, 14.5 + 11 * np.sqrt(1 - c * c), hw); a = np.sin(np.pi / 2 * np.linspace(-1, 1, 35)); w = hw[:, None] * a; o = OPEN[OPEN[:, 0] > 79]; ye = lambda q: np.interp(q, o[:, 0], o[:, 2]); we = np.interp(t, [79.5, 94.4, 117.3, 139.2, 154.1], [20.8, 20.3, 19.8, 19.3, 18.3]); e = np.zeros(len(t))
    for _ in range(40): e = .5 * e + .5 * np.maximum(y - ye(t + inn[:, 0] * e) + 3., 0) / np.maximum(-inn[:, 1], .3)   # (how far its sides go down to pass 3 mm under the edge of the leather)
    fr = ss(.70, .86, ys)[:, None]; q = (1 - fr) * e[:, None] * (np.abs(w) / we[:, None]) ** 2.6 + fr * .0175 * w * w; P = np.stack([t[:, None] + inn[:, :1] * q, MIDW(t)[:, None] + w, y[:, None] + inn[:, 1:] * q], -1); n = np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0)); n /= np.linalg.norm(n, axis=2, keepdims=True); n *= -np.sign((n[..., 0] * inn[:, :1] + n[..., 2] * inn[:, 1:]).sum())
    T = np.interp(ys, [0, .6, .74, .84, 1], [3.6, 4.0, 5.2, 8.0, 8.4]); rnd = lambda x: np.sqrt(np.maximum(1 - (1 - np.clip(x, 0, 1)) ** 2, 0)); h = (T[:, None] / 2) * rnd((hw[:, None] - np.abs(w)) / (T[:, None] / 2)) * rnd((1 - ys) * TL / (T / 2))[:, None]; uv = np.stack([.5 + w / 54, np.repeat(ys[:, None], len(a), 1)], -1); A, C_ = grid(P + n * h[..., None], (0, 0), (1, 1), False), grid((P - n * h[..., None])[:, ::-1], (0, 0), (1, 1), False)
    return (A[0], uv.reshape(-1, 2), A[2]), (C_[0], uv[:, ::-1].reshape(-1, 2), C_[2]), P, n, h
def laces(P, Pt, Nt, ht):
    """four crossings over the tongue, a keeper sewn on it, the knot, two loops and two ends. P: the upper; every lace goes into its leather"""
    from scipy.interpolate import LinearNDInterpolator as LI; r_ = P[P.shape[0] // 2:].reshape(-1, 3); lea = LI(r_[:, :2] + np.random.RandomState(1).rand(len(r_), 2) * 1e-3, r_[:, 2])
    e = opening(0); L = np.linspace(0, 1, 400); q = e(L); thr = q[(q[:, 0] > 74) & (L > .5)]; hole = lambda t, s: (lambda r: np.array([r[0], MIDW(r[0]) + s * (r[1] + 6.2), float(lea(r[0], MIDW(r[0]) + s * (r[1] + 6.2)))]))(thr[np.abs(thr[:, 0] - t).argmin()]); mc = Pt.shape[1] // 2; top = lambda t, w=0: (lambda r: Pt[r, mc] + Nt[r, mc] * (ht[r, mc] + 1.1))(np.abs(Pt[:, mc, 0] - t).argmin()); out = []; rows = [152.5, 138, 123.5, 109, 95]; up = np.array([.45, 0, .9])
    def over(a, b, hi, wid=6.8): m1, m2 = a + (b - a) * .27, a + (b - a) * .73; mt = top((a[0] + b[0]) / 2, 0); m1 = m1 * [1, 1, 0] + [0, 0, max(m1[2], np.interp(.27, [0, .5], [a[2], mt[2]])) + 2.0]; m2 = m2 * [1, 1, 0] + [0, 0, max(m2[2], np.interp(.27, [0, .5], [b[2], mt[2]])) + 2.0]; mt = mt + [0, 0, hi]; nu = np.array([.45, 0, .9]); return strap([a + [0, 0, -2.8], a + (m1 - a) * .06 + [0, 0, .5], a + (m1 - a) * .35 + [0, 0, 1.6], m1, mt, m2, b + (m2 - b) * .35 + [0, 0, 1.6], b + (m2 - b) * .06 + [0, 0, .5], b + [0, 0, -2.8]], [nu + [0, .8 * np.sign(a[1] + 14), 0], nu, nu + [0, .8 * np.sign(b[1] + 14), 0]], wid, 1.5)
    out.append(over(hole(rows[0], 1), hole(rows[0], -1), .2))
    for i in range(4): out.append(over(hole(rows[i], 1), hole(rows[i + 1], -1), 1.6)); out.append(over(hole(rows[i], -1), hole(rows[i + 1], 1), 3.1))
    n_ = Nt[np.abs(Pt[:, mc, 0] - 115).argmin(), mc]; out.append(strap([top(124) - n_ * 2, top(121.5) + n_ * 2.6, top(116.5) + n_ * 4.9, top(111) + n_ * 3.0, top(108) - n_ * 2], [n_], 8.0, 1.2))
    K = top(99) + [2, 0, 4.0]
    for s in (1, -1):
        out.append(strap([hole(80, s) + [0, 0, -2.8], hole(80, s) + [1.2, -s * .8, 1.0], hole(80, s) + [4, -s * 4, 4.2], K * .5 + hole(80, s) * .5 + [0, 0, 5], K + [0, s * 3, 0]], [up, up, up], 6.0, 1.6))
        a = K; out.append(strap([a + [0, s * 1, .5], a + [3, s * 12, 3.5], a + [7, s * 25, 1], a + [13, s * 33, -9], a + [18, s * 31, -18], a + [16, s * 22, -16], a + [9, s * 11, -6], a + [3, s * 2, -.5]], [[.2, 0, 1], [.5, s * .1, .9], [.7, s * .6, .3], [.9, s * .5, -.3], [.8, -.2 * s, -.6], [.4, 0, .9], [.3, 0, 1]], 5.6, 1.7))
        out.append(strap([a + [1, s * 1.5, 0], a + [10, s * 9, -2], a + [22, s * 19, -12], a + [34, s * 28, -27], a + [45, s * 34, -43]], [[.3, 0, 1], [.5, s * .3, .8], [.6, s * .5, .7], [.6, s * .6, .6]], 5.4, 1.6, taper=([0, .9, .97, 1], [1, 1, .8, .55])))
    out.append(strap([K + [-3.5, -4.5, -2.0], K + [-2, -2, 2.4], K + [0, 0, 3.4], K + [2, 2, 2.4], K + [3.5, 4.5, -2.0]], [[.3, 0, .9]] * 3, 8.5, 3.2, h=.8, taper=([0, .3, .7, 1], [.75, 1, 1, .75])))
    return out
def build(n=300, m=40):
    from scipy.ndimage import map_coordinates; parts = []; fineP, O_, k, sd = upper(2047, 1099); hf = relief(fineP, O_); np.savez_compressed(W + 'shoe_h.npz', h=hf.astype(np.float16)); P, O2, k2, sd2 = upper(n, m); ij = np.stack(np.meshgrid(np.linspace(0, 1098, m), np.linspace(0, 2047, n + 1), indexing='ij')); from scipy.ndimage import gaussian_filter as GF; soft = GF(hf, (14, 7), mode=('nearest', 'wrap')); hm = map_coordinates(soft, ij, order=1, mode='nearest'); nn = np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0)); nn /= np.maximum(np.linalg.norm(nn, axis=2, keepdims=True), 1e-9); nn *= np.sign((nn[m // 2, n // 4] * [0, 1, 0]).sum()); P = P + nn * hm[..., None]; P[:, -1] = P[:, 0]; parts.append((*grid(P, (0, .0), (1, .70), True), 0))
    e = P[-1]; inw = np.c_[(MIDW(e[:, 0])[:, None] - e[:, 1:2]) * 0, np.sign(MIDW(e[:, 0]) - e[:, 1]), np.zeros(len(e))]; c = np.array([40, MIDW(40), 0]); r = c - e; r[:, 2] = 0; r[:, 0] = np.where(e[:, 0] > 60, 0, r[:, 0]); r /= np.maximum(np.linalg.norm(r, axis=1, keepdims=True), 1e-6); lin_ = np.stack([e, e + r * 1.6 + [0, 0, .8], e + r * 3.4 + [0, 0, .2], e + r * 4.6 + [0, 0, -3], e + r * 4.8 + [0, 0, -14], e + r * 4 + [0, 0, -34]]); lin_[..., 2] = np.maximum(lin_[..., 2], 28); parts.append((*grid(lin_, (0, .70), (1, .735), True), 1))
    parts.append((*sole(n), 2)); parts.append((*under(n), 2)); A, C_, Pt, Nt, ht = tongue(); parts.append((*A, 3)); parts.append((*C_, 3)); parts += [(*q, 4) for q in laces(P, Pt, Nt, ht)]; V, UV, T_, K = [], [], [], []; off = 0
    for p, u, t, kd in parts: V.append(p); UV.append(u); T_.append(t + off); K.append(np.full(len(p), kd)); off += len(p)
    return np.vstack(V), np.vstack(UV), np.vstack(T_), np.concatenate(K), parts
def outward(V, T_, parts):
    """all triangles turned so that they look away from what they cover"""
    off = 0; o = []
    for p, u, t, kd in parts:
        fn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); c = p[t].mean(1)
        if kd == 0: ref = c - np.array([100, -14, 25.]); ref[:, 0] *= .35
        elif kd == 1: ref = np.array([40, -17, 95.]) - c
        elif kd == 2: ref = c - np.array([110, -14, 14.]); ref[:, 0] *= .4
        else: ref = None
        if kd == 3: ok = None
        if ref is not None: t = t if (fn * ref).sum() > 0 else t[:, ::-1]
        elif kd == 4: v6 = (p[t[:, 0]] * np.cross(p[t[:, 1]], p[t[:, 2]])).sum(); q0 = p.mean(0); v6 = ((p[t[:, 0]] - q0) * np.cross(p[t[:, 1]] - q0, p[t[:, 2]] - q0)).sum(); t = t if v6 > 0 else t[:, ::-1]
        o.append(t + off); off += len(p)
    a = len(parts); i3 = [i for i, q in enumerate(parts) if q[3] == 3]
    for i, w_ in zip(i3, (1, -1)): p, u, t, kd = parts[i]; fn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); o[i] = o[i] if fn[:, 2].sum() * w_ > 0 else o[i][:, ::-1]
    return np.vstack(o)
if __name__ == '__main__':
    V, UV, T_, K, parts = build(); T_ = outward(V, T_, parts); X = world(V); N = np.zeros_like(X); off = 0
    for p, u, t, kd in parts:   # (its two edges that meet again made one for the light)
        n = len(p); tt = T_[(T_[:, 0] >= off) & (T_[:, 0] < off + n)] - off; nr = B.normals(X[off:off + n], tt); key = np.round(p * 50).astype(int); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); s = np.zeros((inv.max() + 1, 3)); np.add.at(s, inv, nr); N[off:off + n] = B.unit(s[inv]); off += n
    np.savez(W + 'shoe.npz', V=X.astype(np.float32), Q=V.astype(np.float32), N=N.astype(np.float32), T=T_.astype(np.int32), UV=UV.astype(np.float32), kind=K.astype(np.int8)); print('shoe', len(X), 'points', len(T_), 'triangles; y', np.round(V.min(0)), np.round(V.max(0)))
    import clay as CL, cv2; col = np.array([[232, 234, 236.], [205, 208, 212], [222, 226, 230], [226, 228, 232], [238, 240, 242]])[K]; a = []
    for yaw, pit in ((97, 4), (7, 14), (-83, 4), (45, 28)):
        a.append(CL.draw(X - world([108, -14, 60]), None, yaw, (0, 0, .30), 640, 1.05, pit, col=col, tri=T_, N=N, lamp=(-.4, .8, .5)))
    cv2.imwrite(O + 'shoe.jpg', np.vstack([np.hstack(a[:2]), np.hstack(a[2:])]), [1, 90])
