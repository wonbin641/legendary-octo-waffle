"""Who has grown where: the dead pressed into the giant, each by hand or strewn (the same every time), their heads and arms.
   plan() -> dict(bodies: [(which, turn 3x3, place, size)], heads: [(which face, 3x3, place, size, part)], arms: [...], stubs: round cones)
   A place is told by a part of him, how far along it, and from which side: 0 the front, 90 his outer side, 180 the back."""
import numpy as np, clay, form, folk, human as H
from functools import lru_cache
HC = form.HC
def unit(v): v = np.asarray(v, float); return v / max(np.linalg.norm(v), 1e-9)
class Skin:
    """a grid to feel one's way over"""
    def __init__(s, g): s.g = g
    def d(s, p): return clay.sample(s.g.a, s.g.o, s.g.h, np.atleast_2d(np.asarray(p, float)), .45)
    def n(s, p): return clay.slope(s.g, np.atleast_2d(np.asarray(p, float)))
    def out(s, a, way):
        """from inside, along `way`, to the skin"""
        p = np.array(a, float); way = unit(way)
        for _ in range(60):
            d = float(s.d(p)[0])
            if d > -.004: break
            p = p + way * max(-d * .9, .01)
        return p
def spine_z(y): return np.interp(y, [4.6, 5.4, 6.4, 7.4, 8.3, 9.2, 10.0, 10.6], [-.1, -.08, .12, .1, .05, -.1, .2, .5])
def limb(part):
    """-> the joints along it, its front, its outer side"""
    J = form.joints(); S = part[-1]; sx = 1 if S == 'L' else -1
    if part[:3] == 'arm': q = [J['uarm' + S], J['farm' + S], J['hand' + S], J['f3a' + S]]; f = np.array([0, .15, 1.]); o = np.array([.7 * sx, .72, 0])
    else: q = [J['thigh' + S], J['shin' + S], J['foot' + S] + [0, -.2, 0]]; f = np.array([.1 * sx, 0, 1.]); o = np.array([sx, 0, 0.])
    return q, f, o
def spot(sk, part, u, ang):
    """-> the place on the skin, the way out of it, the way `up` the part (towards what it hangs from)"""
    a = np.radians(ang)
    if part == 'trunk': c = np.array([0, u, spine_z(u)]); way = np.array([np.sin(a), 0, np.cos(a)]); up = np.array([0, 1., 0])
    elif part == 'head': b = np.radians(u); c = HC; way = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)]); up = np.array([0, 1., 0])
    else:
        q, f, o = limb(part); i = min(int(u), len(q) - 2); c = q[i] + (q[i + 1] - q[i]) * (u - i); ax = unit(q[i + 1] - q[i]); f = unit(f - ax * (f @ ax)); o = unit(o - ax * (o @ ax) - f * (o @ f)); way = f * np.cos(a) + o * np.sin(a); up = -ax
    p = sk.out(c, way); n = sk.n(p)[0]; return p, n, up
def lie(n, up, turn, roll, lean):
    """a body's own axes (columns: its left, its crown, its front) lying on the skin: crown `turn` from up, its front outward (roll 180: its back), its head lifted `lean`"""
    t = unit(up - n * (up @ n)); s = np.cross(t, n); h = t * np.cos(np.radians(turn)) + s * np.sin(np.radians(turn)); f = H.rot(h, roll) @ n; x = np.cross(h, f); ax = np.cross(h, n); R = H.rot(ax, lean); return np.stack([R @ x, R @ h, R @ f], 1)

# (part, along, side, turn, roll, lean, how deep it is sunk, which body, its two arms: r reaching, c clinging, d hanging, - none, head: 1 or 0)
BY_HAND = [
    # the chest: one on each side with an arm bent over, as the pictures have them
    ('trunk', 8.72, -24, 74, 10, 14, .10, 0, 'c-', 1), ('trunk', 8.80, 20, -66, -12, 16, .10, 1, 'c-', 1), ('trunk', 9.25, 44, -28, 30, 22, .06, 2, 'rc', 1), ('trunk', 9.22, -46, 30, -20, 26, .06, 1, 'cr', 1),
    # the belly: a man struggling out of it, others under him
    ('trunk', 6.02, -7, 8, 0, 30, .05, 0, 'cc', 1), ('trunk', 6.55, 24, -30, 25, 20, .10, 2, '-c', 1), ('trunk', 6.75, -34, 40, -30, 18, .08, 1, 'c-', 1),
    # the flanks and hips
    ('trunk', 7.3, 78, 160, 20, 22, .07, 0, 'dd', 1), ('trunk', 7.4, -80, 170, -15, 24, .07, 1, 'dd', 1), ('trunk', 6.1, 74, 24, 10, 34, .03, 0, 'rd', 1), ('trunk', 6.2, -66, -16, -10, 34, .03, 1, 'dr', 1), ('trunk', 5.5, 46, 12, 30, 24, .06, 2, 'dc', 1), ('trunk', 5.45, -48, -20, -20, 26, .06, 0, 'cd', 1),
    # the back: backbones and shoulder blades, heads thrown back
    ('trunk', 9.75, 158, 28, 180, 10, .02, 3, 'rr', 1), ('trunk', 9.72, -156, -34, 180, 12, .02, 4, 'rr', 1), ('trunk', 9.0, 170, -52, 180, 8, .03, 4, 'cr', 1), ('trunk', 8.75, -150, 24, 172, 10, .02, 5, 'rc', 1), ('trunk', 8.45, 146, 14, 8, 24, .04, 0, 'dr', 1), ('trunk', 7.75, -156, 66, -10, 20, .04, 1, 'dc', 1), ('trunk', 7.65, 158, 150, 14, 20, .05, 2, 'dd', 1),
    ('trunk', 7.0, -128, 8, 176, 14, .03, 3, 'cd', 1), ('trunk', 6.9, 126, -14, 186, 14, .03, 5, 'dc', 1), ('trunk', 5.6, 150, -26, 180, 16, .03, 4, 'cr', 1), ('trunk', 5.55, -150, 26, 180, 16, .03, 3, 'rc', 1),
    # the hump and the shoulders
    ('trunk', 10.15, 62, -58, 20, 34, .02, 0, 'rr', 1), ('trunk', 10.1, -60, 60, -20, 36, .02, 1, 'rr', 1), ('trunk', 9.85, 104, -74, 40, 34, .02, 2, 'rr', 1), ('trunk', 9.8, -106, 82, -40, 34, .02, 0, 'rr', 1),
    # the arms (his left, his right): heads towards the shoulder, towards the hand, across
    ('armL', .10, 62, 20, 14, 36, .02, 1, 'rr', 1), ('armL', .28, 128, -30, 170, 18, .03, 3, 'rc', 1), ('armL', .62, 84, 8, 0, 30, .03, 0, 'rd', 1), ('armL', .80, 8, 170, 10, 22, .06, 2, 'dd', 1), ('armL', 1.12, 70, 12, 20, 32, .03, 1, 'dr', 1), ('armL', 1.30, 178, 176, -10, 20, .05, 0, 'dc', 1), ('armL', 1.55, 88, 4, 175, 22, .03, 5, 'rd', 1),
    ('armR', .08, 66, -16, -10, 36, .02, 0, 'rr', 1), ('armR', .34, 140, 34, 176, 18, .03, 4, 'cr', 1), ('armR', .60, 78, -20, 10, 32, .03, 1, 'rr', 1), ('armR', .74, 78, 14, 0, 30, .04, 2, 'dr', 1), ('armR', 1.05, 12, 172, 0, 22, .06, 0, 'dd', 1), ('armR', 1.22, 92, -8, 14, 32, .03, 0, 'rd', 1), ('armR', 1.52, 74, 178, 10, 22, .04, 1, 'dd', 1), ('armR', 1.35, 172, 10, 180, 16, .03, 3, 'dc', 1),
    # the thighs, knees, calves
    ('legL', .22, 40, 16, 10, 28, .04, 0, 'dd', 1), ('legL', .42, 86, -8, -10, 32, .03, 1, 'rd', 1), ('legL', .55, 4, 176, 14, 18, .07, 2, 'dd', 1), ('legL', .40, 176, 10, 12, 20, .04, 1, 'dd', 1), ('legL', 1.12, 176, 174, 180, 14, .02, 3, 'dd', 1), ('legL', 1.35, 62, 0, 10, 26, .05, 0, 'dc', 1), ('legL', .62, 140, 160, 0, 22, .05, 0, 'd-', 1),
    ('legR', .16, 22, -14, -10, 26, .04, 1, 'dc', 1), ('legR', .34, 70, 10, 0, 32, .03, 0, 'dr', 1), ('legR', .52, 10, 178, 186, 12, .02, 4, 'dd', 1), ('legR', .44, -178, -12, -8, 20, .04, 0, 'dd', 1), ('legR', .70, 80, 170, 20, 22, .04, 2, 'dd', 1), ('legR', 1.10, -176, -176, 180, 14, .02, 5, 'dd', 1), ('legR', 1.30, 78, 6, 0, 28, .04, 1, 'rd', 1)]
# heads with no body to be seen: (part, along, side)
LOOSE = [('trunk', 9.12, -9), ('trunk', 9.0, 34), ('trunk', 8.5, 40), ('trunk', 8.55, -10), ('trunk', 8.35, 12), ('trunk', 9.45, -28), ('trunk', 9.4, 30), ('trunk', 6.5, -18), ('trunk', 6.35, 9), ('trunk', 6.85, 6), ('trunk', 6.15, 22), ('trunk', 7.15, 14), ('trunk', 5.85, 34), ('trunk', 7.75, 62), ('trunk', 7.9, -64), ('trunk', 6.7, -60),
         ('trunk', 9.95, 130), ('trunk', 10.0, -132), ('trunk', 9.4, -168), ('trunk', 8.1, 172), ('trunk', 8.3, -128), ('trunk', 9.45, 120), ('trunk', 6.35, 172), ('trunk', 9.6, 82), ('trunk', 9.55, -84),
         ('armL', .45, 44), ('armL', .95, 110), ('armL', 1.42, 30), ('armR', .46, 28), ('armR', .92, 118), ('armR', 1.38, 50), ('legL', .72, 48), ('legL', .30, 120), ('legL', 1.55, 110), ('legR', .30, 124), ('legR', .74, 30), ('legR', 1.50, 40), ('legR', .60, -40), ('legL', .60, -44)]
# arms with no body: (part, along, side, r or d or c)
ARMS = [('head', 34, -72, 'r'), ('head', 30, 78, 'r'), ('head', 20, 112, 'r'), ('head', 62, -30, 'c'), ('head', 40, 36, 'c'), ('head', 24, -128, 'r'), ('head', -34, -34, 'c'), ('head', -30, -52, 'c'), ('trunk', 9.3, -20, 'c'), ('trunk', 8.95, 52, 'c'), ('trunk', 8.1, -30, 'c'), ('trunk', 7.55, -34, 'c'), ('trunk', 7.25, -28, 'c'), ('trunk', 7.8, 40, 'c'), ('trunk', 5.3, 12, 'c'), ('trunk', 5.7, -26, 'c'),
        ('trunk', 10.3, 116, 'r'), ('trunk', 10.25, -122, 'r'), ('trunk', 9.3, 140, 'r'), ('trunk', 8.2, -142, 'c'), ('armL', 1.68, 40, 'c'), ('armR', 1.70, 30, 'c'), ('armL', .5, 200, 'd'), ('armR', .52, 196, 'd'), ('legL', .15, -30, 'd'), ('legR', .2, -24, 'd'), ('legL', 1.2, 20, 'c'), ('legR', 1.35, 10, 'c'), ('legL', .85, 100, 'd'), ('legR', .9, 104, 'd')]

def strewn(sk, rng, have, n=44):
    """[(place, way out, up, turn, roll, lean, sink, which, two, head, part)]"""
    from skimage.measure import marching_cubes
    import sinew
    g = sk.g; v, f, *_ = marching_cubes(g.a[::2, ::2, ::2], 0, spacing=(g.h * 2,) * 3); V = v[:, ::-1] + g.o; F = f[:, ::-1]; a = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1); c = V[F].mean(1); N = sk.n(c); w = sinew.owner(c); ix = form.ID; q = lambda *m: sum(w[:, ix[k + S]] for S in 'LR' for k in m); sx = np.sign(c[:, 0]); out = N[:, 0] * sx
    up = np.clip(N[:, 1] * 1.2 + .25, 0, 1) * (c[:, 1] > 8.6) * (N[:, 2] < .55); back = np.clip(-N[:, 2], 0, 1) * (c[:, 1] > 6.2) * .55; arm = q('uarm', 'farm') * np.clip(out * .8 + N[:, 1] * .9, 0, 1) * 1.1; leg = q('thigh', 'shin') * np.clip(out + .1, 0, 1) * (c[:, 1] > 1.7) * .9; front = np.clip(N[:, 2], 0, 1) * (c[:, 1] > 5.2) * .18
    k = a * (np.maximum.reduce([up, back, arm, leg, front]) + .02) * (q('hand', 'foot', 'toes', 'f2a', 'f3a', 'f4a', 'f5a', 'th1', 'th2') < .3) * (w[:, ix['head']] + w[:, ix['jaw']] < .3) * (np.linalg.norm(c - HC, axis=1) > 1.45); i = rng.choice(len(c), 4000, p=k / k.sum()); X = [np.array(p) for p in have]; o = []
    for t in i:
        p = c[t]
        if min(np.linalg.norm(p - x) for x in X) < .80: continue
        X.append(p); b = int(np.argmax(w[t])); nm = form.NAMES[b]; part = 'trunk' if nm in ('hips', 'belly', 'chest', 'hump', 'neck', 'head') or nm[:4] == 'clav' else ('arm' if nm[:4] in ('uarm', 'farm') else 'leg') + nm[-1]; n_ = N[t]; u = np.array([0, 1., 0]) if part == 'trunk' else -unit(limb(part)[0][1] - limb(part)[0][0]) + [0, .3, 0]; r = 180 if rng.random() < .3 else 0
        o.append((p, n_, unit(u), rng.normal() * 38, r + rng.normal() * 14, rng.uniform(20, 38) if r == 0 else rng.uniform(8, 20), rng.uniform(.0, .05), int(rng.integers(0, 3) if r == 0 else rng.integers(3, 6)), ('rr', 'rd', 'dr', 'rr', 'rc', 'cr')[int(rng.integers(6))], 1, part))
        if len(o) == n: break
    return o
def dome(sk, n=60, seed=3):
    """places for the heads his own head is made of: over the dome, not over the nose and the mouth"""
    rng = np.random.default_rng(seed); R = np.array([.76, .74, .90]); mid = np.array([0, .02, -.08]); P = rng.normal(size=(6000, 3)); P /= np.linalg.norm(P, axis=1, keepdims=True); Q = P * R + mid
    ok = ~((np.abs(Q[:, 0]) < .24) & (Q[:, 2] > .3) & (Q[:, 1] < -.16)) & (Q[:, 1] > -.46 - .12 * (np.abs(Q[:, 0]) > .45)) & ~((Q[:, 2] < -.35) & (Q[:, 1] < -.05)) & ~((np.abs(Q[:, 0]) < .42) & (Q[:, 2] > .3) & (Q[:, 1] < -.36)); Q = Q[ok]; S = np.array([1 / .80, 1 / 1.16, 1 / .86]); D = np.full(len(Q), 9.); out = []; i = np.argmin(np.linalg.norm(Q - [.15, .02, .80], axis=1))
    for _ in range(n): out.append(Q[i]); D = np.minimum(D, np.linalg.norm((Q - Q[i]) * S, axis=1)); i = np.argmax(D)
    X = np.array(out)
    for _ in range(40):                         # (spread evenly)
        near = np.argmin(np.linalg.norm((Q[:, None] - X) * S, axis=2), 1); X = np.array([Q[near == k].mean(0) if (near == k).any() else X[k] for k in range(n)]); X = (X - mid) / np.linalg.norm((X - mid) / R, axis=1, keepdims=True) + mid
    return X + HC

@lru_cache(None)
def plan(verbose=False):
    rng = np.random.default_rng(11); g0 = form.base(); sk = Skin(g0); T = folk.torsos(); Hd = folk.heads(); Ar = folk.arms(); bodies = []; heads = []; arms = []; stubs = []; wish = []; faces = list(range(8)); bag = []
    def face():
        if not bag: bag.extend(rng.permutation(faces))
        return int(bag.pop())
    BY = [(*spot(sk, q[0], q[1], q[2]), *q[3:], q[0]) for q in BY_HAND]; BY += strewn(sk, rng, [q[0] for q in BY])
    for p, n, up, turn, roll, lean, sink, which, two, hd, part in BY:
        R = lie(n, up, turn, roll, lean); s = 1.38 * rng.uniform(.93, 1.09); at = p - n * sink + R[:, 1] * .0; bodies.append((which, R, at, s, part)); w = T[which]; tr = lambda q: at + R @ (np.asarray(q) * s)
        if hd: wish.append(('head', part, tr(w['neck']), R @ w['up'], R @ w['ahead'], n, s, tr(w['chest'])))
        for k, S in zip(two, ('.L', '.R')):
            if k != '-': wish.append((k, part, tr(w['shoulder'][S]), R[:, 0] * (1 if S == '.L' else -1), R[:, 1], n, s, tr(w['shoulder'][S] * [.55, 1, .9])))
    # everything so far as one coarse skin, to feel the arms' way over
    g1 = clay.Grid(g0.a.copy(), g0.o, g0.h); press(g1, bodies, T); s1 = Skin(g1)
    for kind, part, at, a, b, n, s, root in wish:
        if kind == 'head':
            best = None; f = face(); up = unit(a); d = Hd[f]; s_ = s * rng.uniform(.98, 1.1)
            for _ in range(160):
                look = unit(n * rng.uniform(.3, 1.) + b * rng.uniform(-.2, .8) + rng.normal(size=3) * .45); top = unit(up * rng.uniform(.4, 1.) + np.array([0, .7, 0]) * rng.uniform(0, 1) + n * rng.uniform(-.2, .5) + rng.normal(size=3) * .25); x = unit(np.cross(top, look)); y = np.cross(look, x); y = unit(y); R = np.stack([x, y, look], 1); c = at + unit(up + y) * .055 * s_
                q = np.array([[0, .03, .13], [0, -.06, .12], [.06, .06, .06], [-.06, .06, .06], [0, .16, .0], [0, .1, -.1]]) * s_ @ R.T + c; dd = s1.d(q); v = (look @ n) * .8 + .35 * y[1] + .5 * (y @ up) - 6 * np.maximum(.035 - dd[:4], 0).sum() - 2 * max(.02 - dd[4], 0) - .35 * max(0, dd.min() - .05) * 10
                if best is None or v > best[0]: best = (v, R, c)
            heads.append((f, best[1], best[2], s_, part)); stubs.append((*(root * .4 + at * .6), .060 * s, *(best[2] + best[1] @ np.array([0, -.03, -.012]) * s_), .040 * s))
        else: arms.append(arm(rng, s1, Ar, kind, part, at, a, b, n, s, root, stubs))
    for i, p in enumerate(dome(sk)):            # his own head's
        n = unit((p - HC) / [.80 ** 2, .74 ** 2, .92 ** 2]); q = p - HC; f = face(); s_ = rng.uniform(1.62, 1.98); ahead = np.array([0, -.1, .85]) * np.clip(q[2] * .9 + .2, 0, 1); look = unit(n * [1, .55, 1] + ahead * .8 + rng.normal(size=3) * .13); top = unit(np.array([0, 1., 0]) + n * [.25, 0, .1] + rng.normal(size=3) * .14 + np.array([0, 0, -.8]) * max(0, q[1] - .45)); x = unit(np.cross(top, look)); y = unit(np.cross(look, x)); R = np.stack([x, y, look], 1)
        c = p + n * rng.uniform(.0, .075) - R @ np.array([0, .045, .035]) * s_; heads.append((f, R, c, s_, 'skull')); stubs.append((*(c - n * .19 + R @ np.array([0, -.08, -.03]) * s_), .058 * s_, *(c + R @ np.array([0, -.02, -.012]) * s_), .043 * s_))
    for part, u, ang in LOOSE:
        p, n, up = spot(s1, part, u, ang + rng.normal() * 3); f = face(); s_ = 1.36 * rng.uniform(.92, 1.12); look = unit(n + np.array([0, .1, .25]) * (n[2] > -.2) + rng.normal(size=3) * .28); top = unit(np.array([0, 1., 0]) * .9 + unit(up) * .5 + rng.normal(size=3) * .35); x = unit(np.cross(top, look)); y = unit(np.cross(look, x)); R = np.stack([x, y, look], 1); c = p + n * rng.uniform(.0, .04) - R @ np.array([0, .04, .04]) * s_
        heads.append((f, R, c, s_, part)); stubs.append((*(c - n * .10 + R @ np.array([0, -.08, -.02]) * s_), .058 * s_, *(c + R @ np.array([0, -.02, -.012]) * s_), .042 * s_))
    for part, u, ang, kind in ARMS:
        p, n, up = spot(s1, part, u, ang); s = 1.38 * rng.uniform(.93, 1.1) * (1.12 if part == 'head' else 1); t = unit(np.cross(n, up) + rng.normal(size=3) * .5); arms.append(arm(rng, s1, Ar, kind, part if part != 'head' else 'skull', p - n * .02, n if kind == 'r' else unit(t + n * .4), t, n, s, p - n * .09, stubs))
    from skimage.measure import marching_cubes
    import sinew
    g = s1.g; v, f, *_ = marching_cubes(g.a[::2, ::2, ::2], 0, spacing=(g.h * 2,) * 3); V = v[:, ::-1] + g.o; F = f[:, ::-1]; P = sinew.strew(rng, V, F, 135, .55, lambda c: (1 - .8 * sinew.smoothness(c)) * (c[:, 1] > 1.2) * (np.linalg.norm(c - HC, axis=1) > 1.25)); N = s1.n(P); w = sinew.owner(P); D = sinew.flow(P, N, w)
    for p, n, d, w_ in zip(P, N, D, w): nm = form.NAMES[int(np.argmax(w_))]; part = 'trunk' if nm[-1] not in 'LR' or nm[:4] == 'clav' else ('arm' if nm[:4] in ('uarm', 'farm', 'hand') else 'leg') + nm[-1]; arms.append(arm(rng, s1, Ar, 'c', part, p - n * .015, d, np.cross(n, d), n, 1.38 * rng.uniform(.93, 1.12), p - n * .06 - d * .12, stubs, 160))
    return dict(bodies=bodies, heads=heads, arms=arms, stubs=np.array(stubs), grid=g1)

def arm(rng, sk, Ar, kind, part, at, a, b, n, s, root, stubs, tries=420):
    """an arm laid from its shoulder: many tried, the best kept: reaching out, lying on the skin, or hanging"""
    likes = int(rng.choice((1, 1, 5, 5, 4, 0, 2))); want = unit(n + np.cross(n, rng.normal(size=3)) * .9 + b * .3); up = rng.uniform(-.25, .25); best = None; down = np.array([0, -1., 0]) if part not in ('armL', 'armR') else unit(np.array([.35 * (1 if part[-1] == 'L' else -1), -1., 0]))
    for _ in range(tries):
        k = int(rng.integers(6)); w = Ar[k]; m = rng.integers(2)
        if kind == 'r': d = unit(a * rng.uniform(.2, 1) + n * rng.uniform(.3, 1.2) + b * rng.uniform(-.2, .8) + rng.normal(size=3) * .4)
        elif kind == 'c': d = unit(a * rng.uniform(.2, 1) + b * rng.uniform(-1, 1) + rng.normal(size=3) * .6)
        else: d = unit(a * rng.uniform(.1, .8) + down * rng.uniform(.4, 1.4) + n * rng.uniform(.1, .8) + rng.normal(size=3) * .35)
        o = unit(np.cross(d, rng.normal(size=3))); R = np.stack([d, np.cross(o, d), o * (1 if m == 0 else -1)], 1)
        q = np.array([w['elbow'] * .55, w['elbow'], (w['elbow'] + w['wrist']) / 2, w['wrist'], w['palm'], w['palm'] * 1.09 - w['wrist'] * .09]) * s @ R.T + at; dd = sk.d(q); hand = unit(q[4] - q[0])
        if kind == 'r': v = 1.2 * min(dd[4], .42) + .25 * (hand @ n) + .55 * (hand @ want) + up * hand[1] - 9 * np.maximum(.05 - dd[1:], 0).sum() + (k == likes) * .3
        elif kind == 'c': v = -7 * np.abs(dd[1:5] - [.045, .05, .055, .05]).sum() - 14 * np.maximum(.02 - dd[1:], 0).sum() + (k in (2, 3)) * .15
        else: v = .9 * (hand @ down) + .4 * min(dd[4], .2) - 9 * np.maximum(.045 - dd[1:], 0).sum() + (k in (1, 4)) * .15
        if best is None or v > best[0]: best = (v, k, R)
    v, k, R = best; e = at + R @ (Ar[k]['elbow'] * s); stubs.append((*root, .060 * s, *at, .046 * s)); stubs.append((*at, .046 * s, *(at + (e - at) * .30), .026 * s)); return (k, R, at, s, part, kind)

def press(g, bodies, T, k=.05):
    """bodies pressed into a grid, coarsely"""
    for which, R, at, s, part in bodies:
        w = T[which]['grid']; n = np.array(w.a.shape[::-1]); c = np.array([[i, j, l] for i in (0, 1) for j in (0, 1) for l in (0, 1)]) * (n - 1) * w.h + w.o; q = c * s @ R.T + at; lo = np.clip(np.floor((q.min(0) - g.o) / g.h).astype(int), 0, np.array(g.a.shape[::-1]) - 1); hi = np.clip(np.ceil((q.max(0) - g.o) / g.h).astype(int) + 1, 1, np.array(g.a.shape[::-1])); _press(g.a, g.o, g.h, lo, hi, w.a, w.o, w.h, R, at, s, k)
import numba as nb
@nb.njit(parallel=True, cache=True, fastmath=True)
def _press(D, o, h, lo, hi, A, ao, ah, R, at, s, k):
    for c in nb.prange(lo[2], hi[2]):
        for b in range(lo[1], hi[1]):
            for a in range(lo[0], hi[0]):
                x = o[0] + a * h - at[0]; y = o[1] + b * h - at[1]; z = o[2] + c * h - at[2]; u = (R[0, 0] * x + R[1, 0] * y + R[2, 0] * z) / s; v = (R[0, 1] * x + R[1, 1] * y + R[2, 1] * z) / s; w = (R[0, 2] * x + R[1, 2] * y + R[2, 2] * z) / s
                d = clay.tap(A, (u - ao[0]) / ah, (v - ao[1]) / ah, (w - ao[2]) / ah, .06) * s
                if d < .08: D[c, b, a] = clay.smin(D[c, b, a], d, k)
def pieces(pl):
    """the heads and arms as they are, for a look: points, triangles"""
    V = []; F = []; n = 0; Hd = folk.heads(); Ar = folk.arms(); hq = [H.tris(q['Q']) for q in Hd]; aq = [H.tris(q['Q']) for q in Ar]
    for L_, S_, Q_ in ((pl['heads'], Hd, hq), (pl['arms'], Ar, aq)):
        for k, R, at, s, part, *_ in L_: v = S_[k]['V'] * s @ R.T + at; f = Q_[k] + n; V.append(v); F.append(f if np.linalg.det(R) > 0 else f[:, ::-1]); n += len(v)
    return np.concatenate(V), np.concatenate(F)
if __name__ == '__main__':
    import look as L, time, cv2, pickle
    from place import O, WK
    from skimage.measure import marching_cubes
    t = time.time(); pl = plan(); print('bodies', len(pl['bodies']), 'heads', len(pl['heads']), 'arms', len(pl['arms']), 'of them still', sum(a[5] == 'c' for a in pl['arms']), 'stubs', len(pl['stubs']), '%.0f s' % (time.time() - t)); pickle.dump(pl, open(WK + 'plan.pkl', 'wb')); g = pl['grid']; v, f, *_ = marching_cubes(g.a, 0, spacing=(g.h,) * 3); v = v[:, ::-1] + g.o; f = f[:, ::-1]; pv, pf = pieces(pl); s = L.Scene(np.concatenate([v, pv]), np.concatenate([f, pf + len(v)])); at = (0, 5.9, 0)
    L.save(O + 'grow.jpg', L.shoot(s, 0, 0, at, 13, 1000, 900, ao=6), L.shoot(s, 90, 0, at, 13, 560, 900, ao=6), L.shoot(s, 180, 0, at, 13, 1000, 900, ao=6)); L.save(O + 'grow_head.jpg', L.shoot(s, 0, 0, HC + [0, -.4, 0], 3.4, 900, 900, ao=10), L.shoot(s, 50, 5, HC + [0, -.4, 0], 3.4, 900, 900, ao=10)); print('%.0f s' % (time.time() - t))
