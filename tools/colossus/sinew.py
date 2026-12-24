"""The sinews: ropes of flesh that run over the giant the way his muscles do, fork, and knit into webs with holes between them;
   three lots: deep ones, great ones on top, and threads that cross everything, the bodies too.  And the cords laid by hand:
   his neck, his cheeks, the ridge down his breastbone, his own backbone.
   ropes(g0, g1) -> round cones [m, 8], whose each is, what each is (KIND)"""
import numpy as np, clay, form, human as H
from scipy.spatial import cKDTree
from functools import lru_cache
KIND = dict(deep=1, rope=2, thread=3, cord=4, bone=5)
HC = form.HC
def unit(v): v = np.asarray(v, float); return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
@lru_cache(None)
def tree(): P, W = form.weights(); i = np.unique(H.quads('body')); return cKDTree(P[i]), W[i]
def owner(P, k=6):
    """how much of each of his bones every point goes with"""
    t, W = tree(); d, i = t.query(P, k); w = 1 / (d + .05) ** 2; w /= w.sum(1, keepdims=True); return (W[i] * w[..., None]).sum(1)
# where he is smooth: great muscles under whole skin (the pictures: under the breast, behind the shoulders, the buttocks, the backs of the arms, knees, hands, feet)
BARE = [((.95, 7.95, 1.3), (.75, .42, .8), 1), ((1.75, 9.05, -1.1), (.75, .55, .6), 1), ((.75, 4.95, -1.2), (.70, .62, .7), 1), ((2.75, 8.0, -.7), (.45, .75, .5), .9), ((1.0, 8.0, -1.35), (.5, .6, .5), .7), ((1.38, 3.05, .95), (.42, .40, .5), .9), ((1.35, 4.2, .9), (.3, .5, .4), .5), ((4.35, 6.4, -.3), (.35, .5, .4), .6), ((1.55, 1.7, -.8), (.35, .5, .4), .7)]
def smoothness(P, w=None):
    """1 where the skin is whole, 0 where he is all ropes"""
    w = owner(P) if w is None else w; q = P * [1, 1, 1]; q[:, 0] = np.abs(q[:, 0]); s = np.zeros(len(P))
    for c, r, k in BARE: s = np.maximum(s, k * smooth(1.15, .75, np.linalg.norm((q - c) / r, axis=1)))
    ix = form.ID; hand = sum(w[:, ix[n + S]] for S in 'LR' for n in ('hand', 'th1', 'th2', 'f2a', 'f2b', 'f3a', 'f3b', 'f4a', 'f4b', 'f5a', 'f5b')); foot = sum(w[:, ix[n + S]] for S in 'LR' for n in ('foot', 'toes'))
    s = np.maximum(s, .82 * smooth(.45, .9, hand)); s = np.maximum(s, .85 * smooth(.5, .95, foot) * smooth(1.15, .7, P[:, 1])); s = np.maximum(s, smooth(.5, .8, w[:, ix['jaw']]) * (P[:, 2] > HC[2])); s = np.maximum(s, .9 * (np.abs(P[:, 0]) < .62) * (P[:, 2] > HC[2] + .35) * (P[:, 1] > HC[1] - 1.7)); n = clay.cloud(P, .9, 3, 5)
    return np.clip(s + .55 * smooth(.28, .75, n) * (s < .3), 0, 1)
def flow(P, N, w):
    """the way his muscles run"""
    J = form.joints(); ix = form.ID; d = np.zeros_like(P)
    for S in 'LR':
        for a, b, more in (('uarm', 'farm', ()), ('farm', 'hand', ()), ('hand', 'f3a', ('th1', 'th2', 'f2a', 'f2b', 'f3a', 'f3b', 'f4a', 'f4b', 'f5a', 'f5b')), ('thigh', 'shin', ()), ('shin', 'foot', ()), ('foot', 'toes', ('toes',))):
            k = w[:, ix[a + S]] + sum(w[:, ix[m + S]] for m in more); d += k[:, None] * unit(J[b + S] - J[a + S])
    t = sum(w[:, ix[n]] for n in ('hips', 'belly', 'chest', 'hump', 'neck', 'clavL', 'clavR')); x, y = P[:, 0], P[:, 1]; sx = np.tanh(x / .22); o = np.zeros_like(x); fr = smooth(-.35, .25, N[:, 2])[:, None]
    up = np.stack([sx, .55 * np.clip(y - 8.35, -.8, 1.3) + .05, o], 1); lo = np.stack([sx * .35, o - 1, o], 1); k = smooth(7.0, 7.7, y)[:, None]; front = unit(up) * k + lo * (1 - k); k = smooth(6.6, 7.6, y)[:, None]; back = unit(np.stack([sx, .42 * np.clip(y - 8.3, -1.2, 1.2) + .1, o], 1)) * k + np.stack([sx * .55, o - 1, o], 1) * (1 - k)
    nk = (w[:, ix['neck']] + w[:, ix['head']])[:, None]; d = d + t[:, None] * (unit(front) * fr + unit(back) * (1 - fr)); d = d * (1 - nk) + nk * np.stack([sx * .5, o - 1, o - .1], 1); d -= N * (d * N).sum(1, keepdims=True); return unit(d)
def tangent(d, N, a):
    """turned by a (radians) about the way out"""
    return d * np.cos(a)[:, None] + np.cross(N, d) * np.sin(a)[:, None]
def strew(rng, V, F, n, thick, keep):
    """n places on a skin, more where keep is more, no two nearer than thick"""
    a = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1); c = V[F].mean(1); a = a * np.maximum(keep(c), 0); i = rng.choice(len(F), n * 6, p=a / a.sum()); b = rng.dirichlet((1, 1, 1), n * 6); p = (V[F[i]] * b[..., None]).sum(1); t = cKDTree(p); ok = np.ones(len(p), bool)
    for q in range(len(p)):
        if ok[q]:
            for r in t.query_ball_point(p[q], thick):
                if r > q: ok[r] = False
    return p[ok][:n]
def run(rng, g, P, R, long, off, veer, sway, step=.055, forks=.4, kind=2, start=0, avoid=None):
    """ropes laid from places P along the flow of the skin g: R thick, so long, so far off the skin"""
    n = len(P); m = int(max(long) / step) + 2; w = owner(P); N = clay.slope(g, P, .06); th = rng.normal(size=n) * veer + rng.integers(0, 2, n) * np.pi; path = np.zeros((m, n, 3)); path[0] = P; live = np.ones((m, n), bool); d0 = flow(P, N, w); d0 = tangent(d0, N, th); ph = rng.uniform(0, 50, n); wave = rng.uniform(.5, 1.3, n); p = P - N * (clay.sample(g.a, g.o, g.h, P, .45) - off)[:, None]; path[0] = p
    for k in range(1, m):
        N = clay.slope(g, p, .06)
        if k % 3 == 1: w = owner(p, 3)
        f = flow(p, N, w); f = f * np.where((f * d0).sum(1) < 0, -1, 1)[:, None]; bend = sway * clay.cloud(np.stack([ph, np.full(n, k * step * 1.6), ph * .37], 1), 1., 2, 3) * 1.6; d = unit(tangent(f, N, bend + rng.normal(size=n) * .04 + np.clip(((np.cross(f, d0) * N).sum(1)), -.6, .6) * .82)); d = unit(d0 * .45 + d * .55); d = unit(d - N * (d * N).sum(1, keepdims=True)); p = p + d * step; d0 = d
        o = off + .55 * R * np.sin(k * step * 6.3 / wave + ph); p = p - N * np.clip(clay.sample(g.a, g.o, g.h, p, .45) - o, -.05, .05)[:, None]; path[k] = p; live[k] = live[k - 1] & (k * step < long) & ((avoid(p) < rng.uniform(.35, 1.1, n)) if avoid is not None else True)
    C = []; own = []; sons = []; id = start
    for i in range(n):
        l = int(live[:, i].sum())
        if l < 5: continue
        q = path[:l, i]; t = np.linspace(0, 1, l); r = R[i] * (.28 + .72 * np.sin(np.pi * np.clip(t * .94 + .03, 0, 1)) ** .55) * (1 + .16 * np.sin(t * long[i] * 9 + ph[i]) + .10 * np.sin(t * long[i] * 23 + ph[i] * 3)); C.append(np.c_[q[:-1], r[:-1], q[1:], r[1:]]); own.append(np.full(l - 1, id)); id += 1
        if rng.random() < forks and l > 9: a = int(l * rng.uniform(.25, .6)); sons.append((q[a], r[a] * rng.uniform(.6, .85), long[i] * rng.uniform(.4, .8), rng.choice((-1, 1)) * rng.uniform(.3, .62), q[a + 1] - q[a]))
    if not C: return np.zeros((0, 8)), np.zeros(0, int), sons
    return np.concatenate(C), np.concatenate(own), sons
def cords(g):
    """laid by hand -> [(points along it, how thick at each, kind)]"""
    o = []; J = form.joints(); on = lambda p, off: np.array(p, float) - clay.slope(g, np.array([p], float), .06)[0] * (clay.sample(g.a, g.o, g.h, np.array([p], float), .45)[0] - off)
    def line(pts, r0, r1, off=.01, k='cord', n=14, wob=.02, seed=0):
        q = np.array(pts, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; t = np.linspace(0, s[-1], n); q = np.stack([np.interp(t, s, q[:, c]) for c in range(3)], 1); rng = np.random.default_rng(seed); w = np.cumsum(rng.normal(size=(n, 3)) * wob, 0); w -= np.linspace(0, 1, n)[:, None] * w[-1]; q = q + w
        if off is not None:
            for _ in range(5): q = np.array([on(p, off) if abs(clay.sample(g.a, g.o, g.h, p[None], .45)[0]) < .42 else p for p in q])
        o.append((q, np.linspace(r0, r1, n) * (1 + .1 * np.sin(np.arange(n) * 1.7 + seed)), KIND[k]))
    for sx in (1, -1):
        m = np.array([sx, 1, 1.])
        line(np.array([(.10, 9.0, 1.45), (.75, 9.12, 1.3), (1.45, 9.35, .95), (2.2, 9.55, .5)]) * m, .10, .13, .03, seed=3 + sx); line(np.array([(.08, 8.75, 1.5), (.8, 8.72, 1.55), (1.6, 8.85, 1.2), (2.35, 9.05, .8)]) * m, .06, .11, .02, seed=5 + sx)       # from the breastbone to the shoulders
        for k in range(7): y = 8.95 - k * .20; line(np.array([(.03, y, 1.5), (.28 + .05 * (k % 3), y - .05 + .02 * k, 1.5), (.62 + .1 * (k % 2), y + .06 - .03 * k, 1.5)]) * m, .045, .018, .012, n=9, seed=20 + k * 2 + sx)
        for k in range(12):                                      # his neck: from the jaw and the skull down to the breast and the shoulders
            a = k / 11.; top = np.array([.44 - .06 * abs(a - .4) + .10 * a, HC[1] - .92 + .16 * a, HC[2] + .12 - a * .85]); bot = np.array([.08 + 1.55 * a, 8.95 + .65 * a, 1.42 - 1.15 * a]); line([top * m, (top * .5 + bot * .5 + [.03, -.05, -.03 + .05 * a]) * m, bot * m], .034 + .016 * (k % 3), .062, None, n=18, wob=.017, seed=40 + k * 2 + sx)
            if k % 2: line([(top * .55 + bot * .45) * m, (top * .3 + bot * .7 + [.09, 0, .05]) * m, (bot + [.24, .05, .02]) * m], .026, .04, None, n=10, wob=.015, seed=140 + k * 2 + sx)
        # cheeks: strings from the cheekbones and the upper jaw to the lower, the mouth between
        for k in range(10):
            z = .56 - k * .075; a = HC + np.array([.285 + .024 * k, -.80 + .022 * k, z]); b = HC + form.drop((.225 + .021 * k, -1.02 + .004 * k, z * 1.0 + .22)); c = (a + b) / 2 + [.030 + .016 * (k % 3), 0, -.02 * (k % 2)]; line([a * m, c * m, b * m], .019 + .007 * (k % 3), .024, None, n=9, wob=.007, seed=60 + k * 2 + sx)
            if k % 3 == 1: line([(a * .5 + c * .5) * m, (c + [.02, 0, -.06]) * m, (b + [.02, 0, -.09]) * m], .013, .018, None, n=7, wob=.006, seed=160 + k * 2 + sx)
        for k in range(8): a = HC + np.array([.045 + .042 * k, -.30 - .012 * k, .83 - .045 * k]); b = HC + np.array([.12 + .034 * k, -.80 + .02 * k, .76 - .045 * k]); line([a * m, (a * .5 + b * .5 + [.045 + .01 * (k % 2), .02, .02]) * m, b * m], .024 + .006 * (k % 2), .019, .010, n=10, wob=.008, seed=80 + k * 2 + sx)      # (drawn down from where his eyes would be)
        for k in range(7): a = HC + form.drop((.10 + .045 * k, -1.02, .93 - .09 * k)); b = HC + form.drop((.03 + .05 * k, -1.26 + .01 * k, .90 - .12 * k)); line([a * m, b * m], .022, .018, .006, n=6, wob=.006, seed=95 + k * 2 + sx)
    line([(0, 9.1, 1.5), (.03, 8.5, 1.55), (-.03, 7.9, 1.55), (0, 7.55, 1.45)], .085, .05, .02, seed=1)
    # his own backbone: knuckles from the skull to the hips, each with its two short arms
    y = np.linspace(10.35, 5.75, 27); z = [];
    for v in y: q = on((0, v, -1.75 + .35 * abs(v - 9.2) ** 1.2 * .5), .0); q = on(q, .0); z.append(q)
    z = np.array(z); z[:, 0] = .10 * np.sin(y * 1.1); z = np.array([on(on(q, .015), .015) for q in z])
    for i, q in enumerate(z):
        s = .072 - .02 * abs(i / 26. - .4); n = clay.slope(g, q[None], .06)[0]; o.append((np.array([q - n * .05, q + n * .035, q + n * .055 + [0, -.03, 0]]), np.array([s, s * .72, s * .5]), KIND['bone']))
        for sx in (1, -1): o.append((np.array([q - n * .02, q + [sx * .12, -.015, 0] - n * .0, q + [sx * .20, -.045, 0] - n * .03]), np.array([s * .62, s * .5, s * .32]), KIND['bone']))
    return o
def ropes(g0, g1, seed=7):
    from skimage.measure import marching_cubes
    rng = np.random.default_rng(seed); s = lambda g: (lambda v, f: (v[:, ::-1] + g.o, f[:, ::-1]))(*marching_cubes(g.a[::2, ::2, ::2], 0, spacing=(g.h * 2,) * 3)[:2]); V0, F0 = s(g0); V1, F1 = s(g1); own = {}; C = []; O_ = []; K = []; top = 0
    dens = lambda c: (1 - .92 * smoothness(c)) * (c[:, 1] > .25) * ~((c[:, 2] > HC[2] + .3) & (c[:, 1] > HC[1] - 1.6) & (np.abs(c[:, 0]) < .75)); shy = lambda p: smoothness(p) * 1.15
    def lay(g, V, F, n, thick, r, l, off, veer, sway, forks, kind, keep=dens, avoid=shy):
        nonlocal top
        P = strew(rng, V, F, n, thick, keep); R = np.exp(rng.uniform(np.log(r[0]), np.log(r[1]), len(P))); L = rng.uniform(*l, len(P)) * (R / r[1]) ** .25; c, o, sons = run(rng, g, P, R, L, off[0] + (off[1] - off[0]) * rng.random(len(P)), veer, sway, forks=forks, kind=kind, start=top, avoid=avoid); C.append(c); O_.append(o); K.append(np.full(len(c), kind)); top = int(o.max()) + 1 if len(o) else top
        if sons:
            P = np.array([q[0] for q in sons]); R = np.array([q[1] for q in sons]); L = np.maximum([q[2] for q in sons], .35); c, o, _ = run(rng, g, P, R, L, off[0] + (off[1] - off[0]) * rng.random(len(P)), .5, sway * 1.3, forks=0, kind=kind, start=top, avoid=avoid); C.append(c); O_.append(o); K.append(np.full(len(c), kind)); top = int(o.max()) + 1 if len(o) else top
    lay(g0, V0, F0, 1300, .13, (.016, .038), (.7, 2.0), (-.065, -.025), .6, .5, .5, 1); lay(g0, V0, F0, 420, .22, (.045, .075), (1.2, 2.9), (-.015, .02), .22, .34, .6, 2); lay(g0, V0, F0, 1500, .115, (.017, .040), (.7, 2.4), (-.008, .035), .34, .42, .6, 2)
    lay(g1, V1, F1, 1100, .15, (.0075, .015), (.4, 1.3), (.003, .012), .8, .9, .5, 3, keep=lambda c: .35 + dens(c), avoid=None)
    for q, r, k in cords(g0): C.append(np.c_[q[:-1], r[:-1], q[1:], r[1:]]); O_.append(np.full(len(q) - 1, top)); K.append(np.full(len(q) - 1, k)); top += 1
    return np.concatenate(C), np.concatenate(O_), np.concatenate(K)
if __name__ == '__main__':
    import time, pickle
    from place import WK
    t = time.time(); g0 = form.load(); pl = pickle.load(open(WK + 'plan.pkl', 'rb')); C, own, K = ropes(g0, pl['grid']); print(len(C), 'cones', own.max() + 1, 'ropes', np.bincount(K), '%.0f s' % (time.time() - t)); np.savez(WK + 'ropes.npz', C=C, own=own, K=K)
