"""What is seen from close by once his wife is no bigger than a thumb's breadth (GiantTiny): the 주인공's gloved hand, laid open for
   her, and an ear with the side of the head it is on. MakeHuman's base mesh (CC0) with its own targets, a grown man's, nobody's
   likeness. A hundred times life-size (a centimetre is 1): so she keeps her own size and it is everything else that is big.
   python near.py hand|ear|write (near.bin, for pack_near.gd)"""
import sys, os
import numpy as np, scipy.sparse as sp
import woman as W
from scipy.spatial import cKDTree

YOUNG = 'macrodetails/%s-male-young'
W.LOOK = {YOUNG % 'asian': .7, YOUNG % 'caucasian': .3, 'macrodetails/universal-male-young-averagemuscle-averageweight': 1.0}; W.TALL = 1.76
O = W.WORK + 'w/'; unit = W.unit

def region(keep):
    """the quads all of whose points are kept -> quads (new numbers), their points' old numbers"""
    F = W.read()[2][W.read()[4]['body']]; F = F[keep[F].all(1)]; used = np.unique(F); new = -np.ones(len(keep), int); new[used] = np.arange(len(used)); return new[F], used
def smooth(V, F, k, n, w=None):
    """shrinks nothing much (Taubin's way): n rounds; w: how much of it each point takes"""
    E = W.edges(F); A = sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (len(V),) * 2); A = (A + A.T).tocsr(); S = sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A; w = np.ones(len(V)) if w is None else w
    for _ in range(n):
        for q in (k, -k * 1.04): V = V + (S @ V - V) * (q * w)[:, None]
    return V

def hand():
    """the left one, its palm up, its fingers toward +z, the thumb toward +x (its own middle at 0)"""
    V = W.body()[0]; Q = W.rest(); X = W.weights(2); J = W.JI; j = lambda n: Q[J[n + '.L']]; ha = j('hand'); fa = j('fa')
    names = ['hand.L', 'fa.L', 'fat.L'] + ['f%d%d.L' % (a, b) for a in range(1, 6) for b in (1, 2, 3)]; own = X[:, [J[n] for n in names]].sum(1); arm = unit(ha - fa); down = (V - ha) @ arm
    keep = (own > .5) & (down > -.115); F, used = region(keep); P = V[used]; w = X[used]
    # its own frame: along the middle finger, across from the little one to the first, out of the palm
    along = unit(j('f31') - ha); acr = j('f21') - j('f51'); acr = unit(acr - along * (acr @ along)); out_ = np.cross(along, acr)   # (left hand: +z along, +x across to the first finger, so +y = z x x)
    B = np.stack([acr, out_, along])
    # which side is the palm: the fingers bend toward it in MakeHuman's own rest
    tip = j('f33') - j('f31'); s = np.sign((B @ tip)[1]); print('palm side', s, 'bend', B @ tip)
    turns = {}; ax = lambda a, b: unit(b - a)
    flex = {2: (.16, .30, .20), 3: (.20, .34, .22), 4: (.26, .40, .24), 5: (.32, .44, .26)}; spread = {2: .10, 3: .015, 4: -.06, 5: -.15}
    for f in (2, 3, 4, 5):
        d = ax(j('f%d1' % f), j('f%d2' % f)); hinge = unit(np.cross(d, out_ * s))   # (about this it bends toward the palm)
        rest_ = [j('f%d%d' % (f, b)) for b in (1, 2, 3)]; tipw = V[W.read()[2][W.read()[4]['body']]].reshape(-1, 3)
        now = [np.arcsin(np.clip(ax(rest_[0], rest_[1]) @ (out_ * s), -1, 1)), 0., 0.]; now[1] = np.arcsin(np.clip(ax(rest_[1], rest_[2]) @ (out_ * s), -1, 1)) - now[0]
        for b in (1, 2, 3): turns['f%d%d.L' % (f, b)] = W.about(hinge, flex[f][b - 1] - (now[b - 1] if b < 3 else now[1] * .7))
        turns['f%d1.L' % f] = turns['f%d1.L' % f] @ W.about(out_, spread[f] - np.arctan2(d @ acr, d @ along))
    d = ax(j('f11'), j('f12')); turns['f11.L'] = W.about(along, -.10 * s) @ W.about(out_, .10); turns['f12.L'] = W.about(np.cross(d, out_ * s), -.10); turns['f13.L'] = W.about(np.cross(d, out_ * s), -.16)
    G, T, JP = W.carry(turns); P = W.lbs(P, w, G, T); mid = (JP[J['hand.L']] + JP[J['f31.L']]) * .5
    R = np.stack([acr, out_ * s, along]) if s > 0 else np.stack([-acr, out_ * s, along]); print('det', np.linalg.det(R)); q = lambda p: (p - mid) @ R.T * 100
    return q(P), F, {n: q(JP[J[n]]) for n in names}, w[:, [J[n] for n in names]], names
def ear():
    """the right one and what is round it: x out of the head, y up, z the way he looks away from (0 at the bottom of its hollow)"""
    V = W.body()[0]; i, d = W.target('ears/r-ear-scale-incr'); on = i[np.linalg.norm(d, axis=1) > .02]; on = on[on < W.NV]; c = V[on].mean(0); keep = np.zeros(len(V), bool); keep[:W.NV] = np.linalg.norm(V[:W.NV] - c, axis=1) < .105; keep[:W.NV] &= V[:W.NV, 0] < -.012
    F, used = region(keep); P = (V[used] - c) * [-1, 1, -1] * 100; isear = np.isin(used, on); return P, F, isear
smooth01 = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def spline(K, n=60):
    """a smooth way through places"""
    from scipy.interpolate import CubicSpline
    K = np.asarray(K, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(K[:, :2], axis=0), axis=1))]; return CubicSpline(s, K)(np.linspace(0, s[-1], n))
def along(P, K):
    """how far each place is from a way (its nearest point), and which point that is"""
    d, i = cKDTree(K[:, :2]).query(P); return d, i
def sculpt(V, F, e):
    """an ear as ears are, out of the plain one: its rolled rim and the groove within it, the two-legged fold, the deep hollow with
    the way in, the flap before it and the one across (z, y, how much in centimetres, how wide)"""
    P = V.copy()
    for step in STROKES:
        N = W.normals(P, F); front = smooth01(-.15, .35, N[:, 0]); q = P[:, [2, 1]]; K = spline(step['way']) if len(step['way']) > 1 else np.array(step['way'], float); d, i = along(q, K); amt, r = K[i, 2], K[i, 3]
        w = np.exp(-(d / r) ** 2 * step.get('hard', 1.)) if not step.get('flat') else 1 - smooth01(r * .55, r * 1.35, d); w = w * (front if step.get('front', True) else 1) * (P[:, 0] > step.get('from', -9)); P = P + np.asarray(step.get('dir', (1, 0, 0)), float) * (w * amt)[:, None]
        if step.get('soft'): P = smooth(P, F, .5, step['soft'], np.clip(w * 1.6, 0, 1))
    d, i = along(P[:, [2, 1]], spline([(.86, -.86, 0, 0), (.45, -1.12, 0, 0), (.05, -1.32, 0, 0), (-.12, -1.42, 0, 0)])); w = smooth01(.34, .12, d); E = W.edges(F); A = sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (len(P),) * 2); A = (A + A.T).tocsr(); S = sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
    for _ in range(60): P = P + (S @ P - P) * (w * .7)[:, None]
    N = W.normals(P, F); on = smooth01(.9, .5, np.abs(P[:, 1] + .3) / 3.6) * smooth01(1.0, .6, np.abs(P[:, 2] - .4) / 2.4); return smooth(P, F, .5, 6, on)
STROKES = [
    # the hollow: wider and deeper, its floor even; its upper part above the root of the rim
    {'way': [(.58, .02, -.24, .50), (.42, -.58, -.38, .58), (.12, -.92, -.30, .46)], 'flat': True, 'soft': 10},
    {'way': [(.44, .50, -.20, .34), (.80, .22, -.16, .34)], 'flat': True, 'soft': 10},
    # the root of the rim, running into the hollow
    {'way': [(-.26, .58, .06, .22), (.05, .28, .20, .20), (.50, .00, .15, .18), (.86, -.08, .0, .16)], 'soft': 3},
    # the way in, forward and down behind the flap
    {'way': [(-.02, -.70, -.75, .23)], 'dir': (1, 0, .30), 'flat': True, 'soft': 5},
    # the flap before it
    {'way': [(-.46, -.28, .08, .26), (-.42, -.68, .30, .27), (-.46, -1.08, .10, .24)], 'dir': (1, 0, .62), 'soft': 4},
    # the fold across from it, and the notch between the two
    {'way': [(.62, -1.36, .16, .26), (.34, -1.52, .20, .24)], 'dir': (1, .3, -.1)},
    {'way': [(-.02, -1.42, -.30, .20), (-.10, -1.75, -.12, .18)]},
    # the inner fold with its two legs, and the shallow between them
    {'way': [(.92, -1.05, .08, .24), (1.16, -.35, .20, .26), (1.12, .45, .24, .26), (.86, 1.05, .22, .24), (.62, 1.52, .12, .22)]},
    {'way': [(.90, .92, .14, .20), (.45, .92, .20, .19), (-.02, .92, .12, .18)]},
    {'way': [(.52, 1.28, -.20, .20), (.18, 1.36, -.24, .20)]},
    # the groove inside the rim, and the rim rolled over it
    {'way': [(.36, 2.02, -.16, .15), (.98, 1.72, -.24, .16), (1.42, 1.02, -.28, .17), (1.54, .25, -.26, .17), (1.40, -.55, -.18, .17), (1.10, -1.25, -.08, .16)]},
    {'way': [(-.36, 1.25, .16, .20), (-.16, 1.92, .22, .20), (.42, 2.36, .20, .20), (1.10, 2.14, .22, .21), (1.62, 1.42, .24, .21), (1.82, .50, .22, .21), (1.68, -.35, .16, .20), (1.34, -1.15, .10, .20)]},
    # the lobe: full, a crease where it is joined on
    {'way': [(.22, -2.32, .16, .42)]}, {'way': [(-.42, -1.95, -.05, .14), (-.40, -2.60, -.10, .14)]},
]
def noise(P, size, seed=3):
    """soft lumps: values at the corners of a grid, smoothly between them (-1..1)"""
    q = P / size + 40.; i = np.floor(q).astype(int); f = q - i; f = f * f * (3 - 2 * f); R = np.random.default_rng(seed).uniform(-1, 1, (96, 96, 96)); o = 0.
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1): o = o + R[(i[:, 0] + a) % 96, (i[:, 1] + b) % 96, (i[:, 2] + c) % 96] * np.where(a, f[:, 0], 1 - f[:, 0]) * np.where(b, f[:, 1], 1 - f[:, 1]) * np.where(c, f[:, 2], 1 - f[:, 2])
    return o
PATCH = [(-3.35, 2.6), (-1.9, 3.35), (.2, 3.75), (2.0, 3.65), (2.75, 2.7), (2.45, 1.3), (1.35, .2), (.75, -1.4), (.95, -3.2), (.2, -4.5), (-1.5, -4.65), (-2.75, -3.6), (-3.35, -1.2), (-3.6, 1.0)]   # (the second leather on the palm: x, z)
def outline(n=700):
    from scipy.interpolate import CubicSpline
    K = np.array(PATCH + PATCH[:1], float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(K, axis=0), axis=1))]; q = CubicSpline(s, K, bc_type='periodic')(np.linspace(0, s[-1], n, endpoint=False)); return q
def within(q, C):
    """how far inside a closed line (outside: less than nothing)"""
    d = cKDTree(C).query(q)[0]; x, y = C[:, 0], C[:, 1]; x2, y2 = np.roll(x, -1), np.roll(y, -1); on = np.zeros(len(q), bool)
    for a, b, c, e in zip(x, y, x2, y2): k = (b > q[:, 1]) != (e > q[:, 1]); on ^= k & (q[:, 0] < (c - a) * (q[:, 1] - b) / np.where(e == b, 1e-9, e - b) + a)
    return np.where(on, d, -d)
FOLDS = [([(2.9, 3.3), (1.2, 1.9), (.15, .2), (-.05, -1.9), (.35, -4.4)], .10, .17), ([(3.0, 4.0), (.9, 2.9), (-1.4, 1.7), (-3.1, .4)], .055, .15), ([(1.3, 5.0), (-.7, 4.2), (-3.9, 3.3)], .07, .16), ([(4.6, .9), (3.4, -.6), (2.7, -2.4)], .08, .16), ([(5.3, .2), (4.2, -1.4), (3.3, -3.2)], .07, .15)]   # (where it folds as it closes: x, z; how deep, how wide)
def glove():
    """their left hand in its glove -> points, faces, normals, what each point is (AO, creases, which stuff, how rubbed), how far inside the patch and the strap, and the threads"""
    V, F, J, w, names = hand(); S, PL, F2, _ = W.fine(F, np.zeros((len(F), 4, 2)), len(V), 3); P = S @ V; X = PL @ w; N = W.normals(P, F2); P = P + N * .085; top = smooth01(-.15, .35, N[:, 1]); crease = np.zeros(len(P)); q = P[:, [0, 2]]
    arm = smooth01(-5.4, -6.6, P[:, 2]); palm = X[:, 0] * (1 - arm)
    for K, deep, wide in FOLDS: d, i = along(q, spline(K, 200)); e = np.minimum(1, np.minimum(i, 199 - i) / 22.); a = np.exp(-(d / wide) ** 2) * e * top; b = np.exp(-((d - wide * 2.1) / (wide * 1.5)) ** 2) * e * top; P = P + N * (b * deep * .45 - a * deep)[:, None]; crease = np.maximum(crease, a * deep / .10)
    for f in range(1, 6):
        own = smooth01(.35, .75, X[:, 3 * f:3 * f + 3].sum(1))
        for b in (1, 2, 3):
            if (f, b) == (1, 1): continue
            c = J['f%d%d.L' % (f, b)]; nxt = J['f%d%d.L' % (f, b + 1)] if b < 3 else c + (c - J['f%d%d.L' % (f, b - 1)]); prev = J['f%d%d.L' % (f, b - 1)] if b > 1 else J['hand.L']; ax = unit(unit(nxt - c) + unit(c - prev)); s = (P - c - ax * (.85 if b == 1 and f > 1 else 0)) @ ax; near_ = smooth01(1.7, 1.2, np.linalg.norm(P - c - ax * (.85 if b == 1 and f > 1 else 0) - s[:, None] * ax, axis=1)); s = s + .06 * noise(P, .5, 5)
            a = np.exp(-(s / .11) ** 2); a2 = np.exp(-((s - .24) / .08) ** 2) * .45 if b > 1 else 0; bulge = np.exp(-((np.abs(s) - .40) / .22) ** 2); back = 1 - top; k = own * near_; P = P + N * (k * top * (bulge * .055 - (a + a2) * .10) + k * back * np.sin(np.clip(s, -.6, .6) * 21) * .03 * np.exp(-(s / .5) ** 2))[:, None]; crease = np.maximum(crease, k * top * np.minimum(a + a2, 1))
    P = P + N * (.030 * noise(P, 1.1, 7) + .016 * noise(P, .42, 8))[:, None] * (1 - arm * .5)[:, None]
    N = W.normals(P, F2); C = outline(); pin = np.where((top > .02) & (P[:, 2] > -6), within(P[:, [0, 2]], C), -9.); P = P + N * (.075 * smooth01(-.05, .06, pin) * top)[:, None]
    # the wrist: gathered under a strap, the hem past it, and the sleeve it goes into
    ax = np.array([J['hand.L'], J['fat.L']]); u = np.clip((P[:, 2] - ax[0, 2]) / (ax[1, 2] - ax[0, 2]), 0, 1); mid = ax[0] + u[:, None] * (ax[1] - ax[0]); rad = P - mid; rad[:, 2] = 0; r = np.linalg.norm(rad, axis=1, keepdims=True); out_ = rad / np.maximum(r, 1e-6); z = P[:, 2]; ang = np.arctan2(out_[:, 1], out_[:, 0])
    strap = np.minimum(z + 8.35, -6.75 - z); hem = smooth01(-9.55, -9.35, z) * smooth01(-9.05, -9.25, z); sleeve = smooth01(-9.52, -9.60, z)
    fold = np.sin(z * 5.2 + 1.3 * np.sin(ang * 2)) * .05 * smooth01(-6.0, -6.6, z) * smooth01(-9.0, -8.6, z); P = P + out_ * (fold * (1 - smooth01(-.05, .08, strap)) + .16 * smooth01(-.05, .05, strap) + .10 * hem + sleeve * (.55 + .10 * np.sin(z * 2.6 + 2 * np.sin(ang)) + .05 * np.sin(z * 6.1 + ang * 3)))[:, None]
    P = smooth(P, F2, .5, 1); N = W.normals(P, F2); import game as Gm
    stuff = np.where(sleeve > .5, 1.0, np.where(strap > 0, .66, .33)); stuff = np.where(pin > 0, 0., stuff); ao = Gm.Shade(P, F2)(P, N, 72, 2.4, .02); rub = np.clip(.5 + noise(P, 1.6, 11) * .5, 0, 1) * smooth01(.2, .9, N[:, 1])
    return P, F2, N, np.stack([ao, np.clip(crease, 0, 1), stuff, rub], 1), np.stack([np.clip(pin, -.9, .9), np.clip(strap, -.9, .9)], 1), threads(P, F2, C, J)
def threads(P, F, C, J):
    """the stitches: [from, to, the way out of the leather]"""
    import trimesh; from trimesh.ray.ray_pyembree import RayMeshIntersector
    T = W.tri(F); m = trimesh.Trimesh(P, T, process=False); R = RayMeshIntersector(m); N = W.normals(P, F); o = []
    def hit(a, d):
        i, ray, loc = R.intersects_id(a, d, multiple_hits=False, return_locations=True)[0:3]; ok = np.zeros(len(a), bool); X = np.zeros((len(a), 3)); Y = np.zeros((len(a), 3)); ok[ray] = True; X[ray] = loc; Y[ray] = unit(N[T[i]].mean(1)); return ok, X, Y
    def row(X, Y, ok, each=.36, long=.25):
        s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(X, axis=0), axis=1))]; at = np.arange(.1, s[-1] - each, each)
        for a in at:
            i, j = np.searchsorted(s, a), np.searchsorted(s, a + long)
            if j < len(X) and ok[i:j + 1].all(): o.append(np.r_[X[i], X[j], unit(Y[i] + Y[j])])
    ctr = np.gradient(C, axis=0); nrm = unit(np.stack([-ctr[:, 1], ctr[:, 0]], 1)); nrm *= np.sign(within(C + nrm * .1, C).mean())
    for d in (.17, .36): c = C + nrm * d; c = np.r_[c, c[:12]]; ok, X, Y = hit(np.c_[c[:, 0], np.full(len(c), 9.), c[:, 1]], np.tile([0, -1., 0], (len(c), 1))); row(X, Y, ok)
    for f in range(1, 6):
        K = np.array([J['f%d%d.L' % (f, b)] for b in (1, 2, 3)]); K = np.r_[K, [K[2] + (K[2] - K[1]) * .80]]; s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(K, axis=0), axis=1))]; t = np.linspace(s[1] * (.42 if f > 1 else .55), s[-1], 220); A = np.stack([np.interp(t, s, K[:, i]) for i in range(3)], 1); d = unit(np.gradient(A, axis=0)); d = np.stack([np.convolve(np.pad(d[:, i], 20, 'edge'), np.ones(41) / 41, 'valid') for i in range(3)], 1); up = np.array([0, 1., 0]) if f > 1 else unit(np.array([-.5, .7, .3])); side = unit(np.cross(d, up)); u = np.cross(side, d)
        for x in (1, -1): ok, X, Y = hit(A, unit(side * x + u * .50)); row(X, Y, ok & (np.linalg.norm(X - A, axis=1) < 1.5))
    for z in (-8.18, -6.92):
        a = np.linspace(0, 2 * np.pi, 400); c = np.array([J['hand.L'][0] * .8 + J['fat.L'][0] * .2, 1.0 * J['hand.L'][1] + .15, z]); ok, X, Y = hit(np.tile(c, (400, 1)) + np.stack([np.cos(a), np.sin(a), 0 * a], 1) * 9, -np.stack([np.cos(a), np.sin(a), 0 * a], 1)); row(X, Y, ok)
    o = np.array(o); return o[np.linalg.norm(o[:, 3:6] - o[:, :3], axis=1) > .12]
def cord(T, r=.034, n=6, m=5):
    """a thread each: round, up out of the one hole and down into the next -> points, faces, normals"""
    P, F, N = [], [], []; k = 0
    for q in T:
        a, b, y = q[:3], q[3:6], q[6:]; d = b - a; l = np.linalg.norm(d); d = d / l; x = unit(np.cross(y, d)); u = np.linspace(0, 1, m); h = -.045 + .085 * np.sin(np.pi * u) ** .6; c = a + np.outer(u, d * l) + np.outer(h, y); rr = r * np.interp(u, np.linspace(0, 1, 5), [.7, 1, 1.05, 1, .7]); t = 2 * np.pi * np.arange(n) / n
        ring = np.cos(t)[None, :, None] * x + np.sin(t)[None, :, None] * y; P.append((c[:, None] + ring * rr[:, None, None]).reshape(-1, 3)); N.append(np.broadcast_to(ring, (m, n, 3)).reshape(-1, 3))
        for i in range(m - 1):
            for j in range(n): e = k + i * n + j; g = k + i * n + (j + 1) % n; F += [[e, g, e + n], [g, g + n, e + n]]
        k += m * n
    return np.concatenate(P), np.array(F), np.concatenate(N)
def look(V, F, out, cams, col=(.10, .11, .13), rough=.6, at=(-.12, .22, -.10)):
    import view as Vw
    Vw.clear(); m = Vw.material('g', col, rough=rough); Vw.mesh('h', V * .01, F, None, m); c = np.array(cams[0][1]) * .01; Vw.lights(.30, .55 if col[0] > .3 else 1.6, tuple(c + (np.array([.16, .16, .10]) if col[0] > .3 else np.array([-.25, .5, .25]))), .05 if col[0] > .3 else .3, tuple(c))
    for i, (e, a, f) in enumerate(cams): Vw.shoot('%s_%d.png' % (out, i), tuple(np.array(e) * .01), tuple(np.array(a) * .01), f, (700, 700), 20)
HAIRLINE = [(-3.6, 12), (-3.3, 4.0), (-2.7, 1.4), (-2.35, -.2), (-2.0, -.95), (-1.25, -1.0), (-1.0, .4), (-.75, 1.9), (-.1, 2.95), (.8, 3.15), (1.7, 2.85), (2.4, 1.9), (2.65, .6), (2.55, -.8), (2.6, -2.2), (3.4, -4.2), (5.2, -5.6), (8, -6.6), (13, -7.4), (13, 12)]   # (what of the side of the head has hair on it: z, y)
def side():
    """the ear and round it as they go into the game -> points, faces, normals, what each is (AO, how thin, hair or beard, how red), how far into the hair"""
    V, F, e = ear(); S, PL, F2, _ = W.fine(F, np.zeros((len(F), 4, 2)), len(V), 3); P = sculpt(S @ V, F2, None); on = PL @ e.astype(float); N = W.normals(P, F2); import game as Gm; sh = Gm.Shade(P, F2); ao = sh(P, N, 72, 1.8, .02)
    q = sh.sc.run((P - N * .02).astype(np.float32), (-N).astype(np.float32), dists=np.full(len(P), 3, np.float32), query='INTERSECT', output=1); thin = np.where(q['primID'] >= 0, np.exp(-np.maximum(q['tfar'] - .08, 0) / .34), 0) * on; E = W.edges(F2); A = sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (len(P),) * 2); A = (A + A.T).tocsr(); L = sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
    for _ in range(10): thin = .5 * thin + .5 * (L @ thin)
    zy = P[:, [2, 1]]; hair = within(zy, np.array(HAIRLINE, float)) + .16 * noise(P, .6, 4) + .10 * noise(P, .22, 6); hair = np.where((on > .3) & (N[:, 0] > -.9) & (P[:, 0] > .25), -1., hair); beard = smooth01(-1.6, -3.4, P[:, 2]) * smooth01(-.6, -2.4, P[:, 1]); what = np.maximum(smooth01(-.10, .35, hair), .5 * beard); red = np.clip(on * (.55 + .45 * noise(P, 1.0, 9)) + thin * .4, 0, 1)
    return P, F2, N, np.stack([ao, thin, what, red], 1), np.stack([np.clip(hair, -1, 3), on], 1)
def roots(P, F, N, uv, n=5600):
    """where hairs grow on it: evenly over what has any, none far from the ear -> places, ways out, (how long, chance)"""
    T = W.tri(F); h = uv[T, 0].mean(1); c = P[T].mean(1); k = smooth01(-.12, .30, h) * smooth01(7.6, 5.6, np.linalg.norm(c - [0, .8, .6], axis=1)); a = np.linalg.norm(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]), axis=1) * k; rg = np.random.default_rng(4); i = rg.choice(len(T), n, p=a / a.sum()); u, v = rg.random(n), rg.random(n); s = u + v > 1; u[s], v[s] = 1 - u[s], 1 - v[s]; w = np.stack([1 - u - v, u, v], 1)
    X = (P[T[i]] * w[:, :, None]).sum(1); Y = unit((N[T[i]] * w[:, :, None]).sum(1)); L = np.clip(.26 + .52 * (uv[T[i], 0] * w).sum(1), .22, 1.15) * rg.uniform(.78, 1.12, n); return X, Y, np.stack([L, rg.random(n)], 1)
def lay(f, P, F, N, col, uv, n):
    """one of them made light enough, and written: points, triangles; places, ways, two numbers, four"""
    import game as Gm; T = W.tri(F); at = np.c_[N, col, uv]; aw = np.r_[[.9] * 3, [.5, .4, .3, .1], [.4] * uv.shape[1]]
    if n: T = Gm.simp(P, T, at, aw, n)
    u, i = np.unique(T, return_inverse=True); T = np.asarray(i).reshape(-1, 3); P, N, col, uv = P[u], unit(N[u]), col[u], uv[u]; f.write(np.array([len(P), T.size], np.uint32).tobytes()); f.write(P.astype(np.float32).tobytes()); f.write(N.astype(np.float32).tobytes()); f.write(uv.astype(np.float32).tobytes()); f.write(np.round(np.clip(col, 0, 1) * 255).astype(np.uint8).tobytes()); f.write(T[:, [0, 2, 1]].astype(np.int32).tobytes()); print(len(P), 'points', len(T), 'triangles', P.min(0).round(2), P.max(0).round(2))
if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'hand':
        P, F, N, col, uv, T = glove(); np.savez(O + 'hand.npz', V=P, F=F, N=N, col=col, uv=uv, T=T); print(len(P), 'points', P.min(0), P.max(0), len(T), 'stitches'); a, b, c = cord(T); Fq = np.c_[b, b[:, 2]]; look(np.r_[P, a], np.r_[F, Fq + len(P)], O + 'hand', [((-3, 30, -16), (.8, 1, 1.5), 34), ((-7, 6.5, 9), (0, 2.0, 0), 30), ((3.5, 5.2, -6.5), (-.2, 2.2, 1.4), 38)][:int((sys.argv[2:] or ['3'])[0])], (.055, .06, .068), .55)
    if what == 'ear':
        V, F, e = ear(); S, PL, F2, _ = W.fine(F, np.zeros((len(F), 4, 2)), len(V), 3); P = sculpt(S @ V, F2, None); np.savez(O + 'ear.npz', V=P, F=F2, plain=S @ V); print(len(P), 'points', P.min(0), P.max(0)); k = sys.argv[2:] or ['0', '1', '2']
        cams = [((20, 1, 1), (0, -.2, .4), 17), ((14, 1, -13), (0, -.2, .4), 17), ((8.5, 1.2, 5.5), (0.3, -.5, .3), 26), ((10, -6, -4), (0, -.4, .3), 22)]; look(P, F2, O + 'ear', [cams[int(a)] for a in k], (.72, .50, .40), .5)
    if what == 'write':
        P, F, N, col, uv, T = glove(); E = side(); X, Y, L = roots(*E[:3], E[4])
        with open(O + 'near.bin', 'wb') as f:
            f.write(b'NEAR')
            for hide, sides, rings, skin, few in ((44000, 6, 5, 36000, 1), (13000, 4, 3, 12000, 2)):   # (as fine as it is on a computer; and light, for the web version, the app and the lowest quality)
                lay(f, P, F, N, col, uv, hide); a, b, c = cord(T, n=sides, m=rings); lay(f, a, b, c, np.tile([.9, 0, 0, .5], (len(a), 1)), np.zeros((len(a), 2)), 0); lay(f, *E, skin); f.write(np.array([len(X[::few]), 0], np.uint32).tobytes())
                for q in (X, Y, L): f.write(q[::few].astype(np.float32).tobytes())
                f.write(np.zeros((len(X[::few]), 4), np.uint8).tobytes())
