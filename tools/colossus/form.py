"""The giant's great shapes, as clay: his own body (giant.py) and the masses the pictures have on it: the hump that runs from the
   skull down his back, shoulders like hills, a barrel of a chest, knees like swollen faces; and his head: a dome (for the
   heads to sit on), a nose that is only a hole, and the mouth.  bones(): the rig the game moves him by."""
import numpy as np, human as H, giant, clay
from scipy import ndimage as ndi
from functools import lru_cache
from place import WK
# his bones, a side's own after the middle's; which of MakeHuman's go with each
MID = [('hips', ('root', 'pelvis', 'spine05')), ('belly', ('spine04', 'spine03')), ('chest', ('spine02',)), ('hump', ('spine01',)), ('neck', ('neck01', 'neck02', 'neck03')), ('head', ('head',)), ('jaw', ('jaw',))]
SIDE = [('clav', ('clavicle', 'shoulder01', 'breast')), ('uarm', ('upperarm01', 'upperarm02')), ('farm', ('lowerarm01', 'lowerarm02')), ('hand', ('wrist', 'metacarpal1', 'metacarpal2', 'metacarpal3', 'metacarpal4')), ('th1', ('finger1-1',)), ('th2', ('finger1-2', 'finger1-3'))] + [q for f in range(2, 6) for q in (('f%da' % f, ('finger%d-1' % f,)), ('f%db' % f, ('finger%d-2' % f, 'finger%d-3' % f)))] + [('thigh', ('upperleg01', 'upperleg02')), ('shin', ('lowerleg01', 'lowerleg02')), ('foot', ('foot',)), ('toes', tuple('toe%d-%d' % (a, b) for a in range(1, 6) for b in range(1, 4)))]
NAMES = [n for n, _ in MID] + [n + S for S in ('L', 'R') for n, _ in SIDE]; ID = {n: i for i, n in enumerate(NAMES)}; NB = len(NAMES)
PARENT = {'belly': 'hips', 'chest': 'belly', 'hump': 'chest', 'neck': 'hump', 'head': 'neck', 'jaw': 'head'}
for S in 'LR':
    PARENT.update({'clav' + S: 'hump', 'uarm' + S: 'clav' + S, 'farm' + S: 'uarm' + S, 'hand' + S: 'farm' + S, 'th1' + S: 'hand' + S, 'th2' + S: 'th1' + S, 'thigh' + S: 'hips', 'shin' + S: 'thigh' + S, 'foot' + S: 'shin' + S, 'toes' + S: 'foot' + S})
    for f in range(2, 6): PARENT['f%da%s' % (f, S)] = 'hand' + S; PARENT['f%db%s' % (f, S)] = 'f%da%s' % (f, S)
# his head: the dome's middle; everything of it is told from here
HC = np.array([0, 11.10, 1.42]); HINGE = np.array([.50, -.60, -.06])
GAPE = 35.                                        # (how far the mouth hangs open as he is made)
@lru_cache(None)
def giant_body(): return giant.body(True)
@lru_cache(None)
def joints():
    """each bone's own joint, in the pose he is made in"""
    P, J, M, B = giant_body(); o = {}
    for n, m in MID: o[n] = J[m[0]][0]
    for S, s in (('L', '.L'), ('R', '.R')):
        for n, m in SIDE: o[n + S] = J[m[0] + s][0]
        o['uarm' + S] = J['upperarm01' + s][0]; o['toes' + S] = np.mean([J['toe%d-1%s' % (k, s)][0] for k in range(1, 6)], 0)
    o['hips'] = np.array([0, 5.25, -.08]); o['neck'] = np.array([0, 9.45, .55]); o['head'] = np.array([0, 10.35, 1.05]); o['jaw'] = HC + HINGE * [0, 1, 1]; o['toesL'][1] = o['toesR'][1] = .22; return o
@lru_cache(None)
def weights():
    """MakeHuman's points of the body, and how much of each of his bones each goes with"""
    P, J, M, B = giant_body(); W = np.zeros((len(P), NB)); own = {}
    for n, m in MID:
        for q in m: own[q] = ID[n]
    for S, s in (('L', '.L'), ('R', '.R')):
        for n, m in SIDE:
            for q in m: own[q + s] = ID[n + S]
    for i, b in enumerate(B.B):
        k = b; j = i
        while k not in own: j = B.par[j]; k = B.B[j]
        W[:, own[k]] += B.W[:, i]
    return P, W

MIRROR = np.array([-1, 1, 1.]); egg, rod = clay.egg, clay.rod
def masses():
    o = [egg((0, 9.25, -.42), (2.05, 1.32, 1.22), .6), egg((0, 10.1, .30), (1.18, .78, 1.0), .5), egg((0, 8.1, .10), (2.0, 1.7, 1.42), .5), egg((0, 6.45, .22), (1.5, 1.35, 1.12), .5), egg((0, 5.35, -.05), (1.6, .95, 1.05), .45), rod((0, 9.75, .7), HC + [0, -.55, -.45], .80, .62, .4)]; j = joints()
    for m, S in ((np.ones(3), 'L'), (MIRROR, 'R')):
        o += [egg(np.array(c) * m, r, k) for c, r, k in (((2.15, 9.05, -.05), (.95, .92, .90), .5), ((1.05, 9.72, .0), (1.15, .72, .85), .5), ((.72, 5.0, -.72), (.80, .74, .70), .35), ((1.18, 4.1, .05), (.86, 1.0, .88), .4), ((1.40, 3.02, .42), (.66, .56, .52), .22), ((1.46, 2.1, -.22), (.68, .95, .68), .4), ((1.5, 1.1, -.18), (.62, .7, .6), .35))]
        s, e, w = j['uarm' + S], j['farm' + S], j['hand' + S]; o += [rod(s, e, .74, .58, .35), rod(e, e + (w - e) * .8, .62, .50, .3), rod(e + (w - e) * .6, w, .5, .42, .25)]
    return np.array(o)
def drop(p, gape=GAPE):
    """a point of the lower jaw (told with the mouth shut, from the dome's middle), the mouth open so far"""
    p = np.asarray(p, float) - HINGE * [0, 1, 1]; a = np.radians(gape); c, s = np.cos(a), np.sin(a); return np.array([p[0], p[1] * c - p[2] * s, p[1] * s + p[2] * c]) + HINGE * [0, 1, 1]
BOW = [np.radians(k * 14.) for k in range(-6, 7)]
def upper(t, dy=0., out=0.): return np.array([(.262 + out) * np.sin(t), -.865 + dy, .40 + (.40 + out) * np.cos(t)])          # along the upper gum, t from its middle
def lower(t, dy=0., out=0.): return drop([(.232 + out) * np.sin(t), -.965 + dy, .52 + (.40 + out) * np.cos(t)])
def skull():
    """the head's bone and meat, its mouth hollow, step by step"""
    o = []; E = lambda c, r, k, cut=0: o.append(egg(HC + c, r, k, cut)); C = lambda a, b, ra, rb, k, cut=0: o.append(rod(HC + a, HC + b, ra, rb, k, cut))
    E((0, .02, -.08), (.70, .68, .84), .1); E((0, -.50, -.15), (.60, .55, .60), .25); E((0, -.60, .36), (.40, .32, .46), .20)          # the dome; behind the mouth; the upper jaw
    C((0, -.20, .70), (0, -.50, .88), .10, .135, .12); C((-.085, -.60, .84), (.085, -.60, .84), .088, .088, .09); C((0, -.66, .72), (0, -.80, .74), .13, .11, .10)           # the nose, its two wings, what is under it
    for x in (1, -1): C((.36 * x, -.48, .52), (.52 * x, -.55, -.02), .10, .12, .12); C((.10 * x, -.30, .80), (.36 * x, -.47, .54), .065, .08, .08)                          # cheekbones; the brow drawn down
    E(drop((0, -1.17, .86)), (.235, .125, .155), .07); E(drop((0, -1.08, .90)), (.21, .07, .10), .06)       # the chin, the lip under the teeth
    for x in (1, -1): C(drop((.17 * x, -1.13, .84)), drop((.40 * x, -1.04, .22)), .085, .10, .09); C(drop((.40 * x, -1.04, .22)), (.50 * x, -.56, -.08), .10, .13, .12)
    for a, b in zip(BOW[:-1], BOW[1:]): C(lower(a, -.03), lower(b, -.03), .055, .055, .035)           # its gums: a bow of flesh the fangs stand in
    E((0, -1.02, .42), (.20, .17, .50), .05, 1); C((0, -1.0, .40), (0, -1.02, -.35), .20, .13, .10, 1); E(drop((0, -.93, .55)), (.185, .09, .38), .05, 1)          # hollowed: the mouth, the throat, above the tongue
    for a, b in zip(BOW[:-1], BOW[1:]): C(upper(a, .03), upper(b, .03), .052, .052, .035)
    for x in (1, -1): C((.068 * x, -.635, .985), (.050 * x, -.50, .72), .056, .050, .02, 1)                       # (the nose's two holes)
    C(drop((0, -1.03, .25)), drop((0, -.985, .74)), .105, .085, .05); return np.array(o)                          # the tongue
def fangs():
    """[(root, tip, how thick, 'head' or 'jaw')]"""
    o = []; rng = np.random.default_rng(5)
    for i in range(14):
        t = np.radians((i - 6.5) * 12.2); big = (.105, .125, .15, .13, .115, .10, .085)[int(abs(i - 6.5))] * rng.uniform(.88, 1.15); p = upper(t, .0); o.append((HC + p, HC + p + [-.012 * np.sin(t) + rng.normal() * .006, -big, -.012 * np.cos(t) + rng.normal() * .008], .017 + .075 * big, 'head'))
    for i in range(14):
        t = np.radians((i - 6.5) * 12.2); big = (.075, .085, .105, .12, .10, .09, .075)[int(abs(i - 6.5))] * rng.uniform(.88, 1.15); c, s = np.cos(np.radians(GAPE)), np.sin(np.radians(GAPE)); p = lower(t, .0); up = np.array([-.01 * np.sin(t) + rng.normal() * .005, big, .010 * np.cos(t) + rng.normal() * .006]); up = np.array([up[0], up[1] * c - up[2] * s, up[1] * s + up[2] * c]); o.append((HC + p, HC + p + up, .018 + .085 * big, 'jaw'))
    return o
def fang(root, tip, r, sides, rings):
    """one of them: a cone, thicker one way than the other, a little bowed"""
    root, tip = np.asarray(root, float), np.asarray(tip, float); d = tip - root; l = np.linalg.norm(d); d /= l; root = root - d * .035; l += .035; out = root - HC; out = out - d * (out @ d); out[1] *= .2; x = out / np.linalg.norm(out); y = np.cross(d, x); V = []; F = []
    for i in range(rings):
        t = i / rings; w = r * (1 - t ** 1.7) * (.80 + .35 * min(t * 4, 1)); c = root + d * l * t + x * .10 * l * np.sin(np.pi * t) * .35
        for k in range(sides): a = 2 * np.pi * k / sides; V.append(c + w * (x * np.cos(a) * .82 + y * np.sin(a)))
    V.append(root + d * l); n = len(V) - 1
    for i in range(rings - 1):
        for k in range(sides): a, b = i * sides + k, i * sides + (k + 1) % sides; F += [(a, b, b + sides), (a, b + sides, a + sides)]
    for k in range(sides): F.append(((rings - 1) * sides + k, (rings - 1) * sides + (k + 1) % sides, n))
    return np.array(V), np.array(F)
def teeth(sides, rings):
    """all his fangs -> points, triangles, how much each goes with the jaw, how far along its fang each is"""
    V = []; F = []; J = []; T = []; n = 0
    for a, b, r, m in fangs(): v, f = fang(a, b, r, sides, rings); V.append(v); F.append(f + n); n += len(v); J.append(np.full(len(v), float(m == 'jaw'))); T.append(np.r_[np.repeat(np.arange(rings) / rings, sides), 1.])
    return np.concatenate(V), np.concatenate(F), np.concatenate(J), np.concatenate(T)
def nails():
    """[(3x3: along, back, across; middle; half its length)] of fingers and toes"""
    P, J, M, B = giant_body(); o = []
    for S in ('.L', '.R'):
        for f in range(1, 6):
            a, b, c, e = J['finger%d-1%s' % (f, S)][0], J['finger%d-2%s' % (f, S)][0], J['finger%d-3%s' % (f, S)][0], J['finger%d-3%s' % (f, S)][1]; d = giant.unit(e - c); q = giant.unit(c - b); k = q - d; k = k - d * (k @ d); k = giant.unit(k); r = (.118, .098, .102, .096, .084)[f - 1]; o.append((np.stack([d, k, np.cross(d, k)], 1), c + d * np.linalg.norm(e - c) * .62 + k * r * .92, r * 1.02))
        for t in range(1, 6):
            c, e = J['toe%d-%d%s' % (t, 2 if t == 1 else 3, S)]; d = giant.unit((e - c) * [1, .3, 1]); k = giant.unit(np.array([0, 1., 0]) - d * d[1]); r = (.135, .085, .080, .074, .068)[t - 1]; o.append((np.stack([d, k, np.cross(d, k)], 1), c + d * np.linalg.norm(e - c) * .60 + k * r * .95, r * 1.05))
    return o
def base(h=.04, band=.45, head=True):
    """his whole form without what grows on it -> a Grid"""
    P0, J, M, B = giant_body(); V = P0.copy(); W = weights()[1]; hd = W[:, ID['head']] + W[:, ID['jaw']]; V[hd > .5] = np.array([0, 10.3, .95]); F = H.tris(H.quads('body')); g = clay.mesh_grid(V, F, h, band, pad=.75)
    lo = np.minimum(g.o, [-7.6, -.3, -2.6]); hi = np.maximum(g.o + np.array(g.a.shape[::-1]) * h, [7.6, 12.6, 3.3]); o = g.o - np.ceil((g.o - lo) / h) * h; n = np.ceil((hi - o) / h).astype(int); D = np.full(n[::-1], band, np.float32); i = np.round((g.o - o) / h).astype(int); s = g.a.shape; D[i[2]:i[2] + s[0], i[1]:i[1] + s[1], i[0]:i[0] + s[2]] = g.a
    clay.tell(D, o, h, masses()); S = ndi.gaussian_filter(D, 1.6); j = joints(); k = np.zeros(D.shape, np.float32)           # (pinches smoothed away, but for the hands and the feet)
    zz, yy, xx = (o[i] + np.arange(n[i]) * h for i in (2, 1, 0))
    for q in 'LR': c = j['hand' + q] + (j['f3a' + q] - j['hand' + q]) * 1.2; k = np.maximum(k, np.clip(1.9 - np.sqrt((zz[:, None, None] - c[2]) ** 2 + (yy[:, None] - c[1]) ** 2 + (xx - c[0]) ** 2), 0, .5) * 2)
    k = np.maximum(k, np.clip((.75 - yy[:, None]) / .3, 0, 1)).astype(np.float32); D = S * (1 - k) + ndi.gaussian_filter(D, .7) * k
    if head: clay.tell(D, o, h, skull())
    return clay.Grid(np.ascontiguousarray(D.astype(np.float32)), o, h)
def load(h=.04, head=True):
    """base(), kept"""
    import os
    fn = WK + 'form_%d%s.npz' % (round(h * 1000), '' if head else '_nohead')
    if not os.path.exists(fn) or os.path.getmtime(fn) < max(os.path.getmtime(m) for m in (giant.__file__, H.__file__, __file__)): g = base(h, head=head); np.savez(fn, a=g.a, o=g.o, h=g.h)
    z = np.load(fn); return clay.Grid(z['a'], z['o'], float(z['h']))
if __name__ == '__main__':
    import look as L, time, cv2
    from place import O, PH
    from skimage.measure import marching_cubes
    t = time.time(); g = base(); print(g.a.shape, time.time() - t); v, f, *_ = marching_cubes(g.a, 0, spacing=(g.h,) * 3); s = L.Scene(v[:, ::-1] + g.o, f[:, ::-1]); at = (0, 5.9, 0)
    L.save(O + 'form.jpg', L.shoot(s, 0, 0, at, 13, 1000, 900, ao=6), L.shoot(s, 90, 0, at, 13, 560, 900, ao=6), L.shoot(s, 180, 0, at, 13, 1000, 900, ao=6)); L.save(O + 'form_head.jpg', L.shoot(s, 0, 0, HC + [0, -.4, 0], 3.2, 700, 700, ao=10), L.shoot(s, 40, 0, HC + [0, -.4, 0], 3.2, 700, 700, ao=10), L.shoot(s, 90, 0, HC + [0, -.4, 0], 3.2, 700, 700, ao=10)); print(time.time() - t)
