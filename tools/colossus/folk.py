"""The dead who are grown together: gaunt people of MakeHuman's, nobody's faces.  heads(): eight of them, screaming; arms():
   six ways an arm reaches (its left; the right ones are these in a mirror); torsos(): bodies without head and arms, bent
   several ways, as clay.  Each piece lies in its own space: a head's joint at nought, its face to +z, its crown to +y; an
   arm's shoulder at nought, the upper arm along +x, bending towards +y."""
import numpy as np, human as H, clay
from functools import lru_cache
m = 'macrodetails/'; X = 'expression/units/caucasian/'
def both(n, k): a, b = n.split('/'); return {a + '/l-' + b: k, a + '/r-' + b: k}
def thin(kind, age): return {m + kind + '-' + age: 1., m + 'universal-' + kind.split('-')[1] + '-' + age + '-minmuscle-minweight': 1.}
def mix(*q):
    o = {}
    for d, k in q:
        for n, v in d.items(): o[n] = o.get(n, 0) + v * k
    return o
GAUNT = {'head/head-fat-decr': 1., **both('cheek/cheek-volume-decr', 1.), **both('cheek/cheek-inner-decr', .9), **both('cheek/cheek-bones-incr', .8), **both('eyes/eye-bag-in', .7), **both('eyes/eye-push1-in', .7), **both('eyes/eye-scale-incr', .55), X + 'eye-left-opened-up': .9, X + 'eye-right-opened-up': .9, 'nose/nose-volume-decr': .8}
# eight faces: who, how old, what is odd about each; how far its mouth hangs open as it is made (degrees)
FACES = [
    (mix((thin('caucasian-male', 'old'), 1.)), {'head/head-oval': .6, 'nose/nose-hump-incr': .4}, 25),
    (mix((thin('caucasian-male', 'young'), .55), (thin('caucasian-male', 'old'), .45)), {'head/head-rectangular': .7, 'chin/chin-width-incr': .5, **both('eyes/eye-scale-incr', .5)}, 29),
    (mix((thin('asian-male', 'old'), 1.)), {'head/head-square': .6, 'nose/nose-width3-incr': .5, 'mouth/mouth-scale-horiz-incr': .6}, 22),
    (mix((thin('african-male', 'old'), .7), (thin('caucasian-male', 'young'), .3)), {'head/head-diamond': .7, 'nose/nose-width2-incr': .4}, 27),
    (mix((thin('caucasian-female', 'old'), 1.)), {'head/head-triangular': .5, 'nose/nose-point-up': .5, X + 'eyebrows-left-inner-up': 1., X + 'eyebrows-right-inner-up': 1.}, 24),
    (mix((thin('asian-female', 'young'), .5), (thin('asian-female', 'old'), .5)), {'head/head-round': .7, X + 'eyebrows-left-inner-up': 1., X + 'eyebrows-right-inner-up': 1.}, 20),
    (mix((thin('caucasian-male', 'old'), .8), (thin('african-male', 'young'), .2)), {'head/head-invertedtriangular': .9, 'nose/nose-scale-vert-decr': 1., 'nose/nose-scale-depth-decr': 1., 'nose/nose-point-up': 1., 'mouth/mouth-upperlip-height-decr': 1.}, 31),    # (hardly a nose left)
    (mix((thin('african-female', 'old'), .6), (thin('caucasian-male', 'old'), .4)), {'head/head-scale-vert-incr': .8, 'nose/nose-scale-depth-decr': .8, X + 'eyebrows-left-down': 1., X + 'eyebrows-right-down': 1.}, 17)]
HEADISH = ('head', 'jaw', 'levator', 'oculi', 'orbicularis', 'oris', 'risorius', 'special', 'temporalis', 'tongue', 'eye')
def has(b, *p): return b.split('.')[0].rstrip('0123456789-') in p or any(b.startswith(q) for q in p)
def of(W, B, *p): return W[:, [i for i, b in enumerate(B) if has(b, *p)]].sum(1)

def cut(P, Q, QT, keep, more=()):
    """the quads all of whose corners are kept -> points, quads, each quad's corners in the unfolded map, which points they were"""
    k = keep[Q].all(1); q = np.concatenate([Q[k]] + [H.read()[2][H.read()[4][n]] for n in more]); t = np.concatenate([QT[k]] + [H.read()[3][H.read()[4][n]] for n in more]); u, i = np.unique(q, return_inverse=True); return P[u], i.reshape(-1, 4), t, u

@lru_cache(None)
def heads():
    V, T, Q, QT, G = H.read(); out = []
    for who, odd, gape in FACES:
        b = H.Body(mix((who, 1.), (GAUNT, 1.), (odd, 1.))); W = b.W; hj = b.J[b.ix['head'], 0]; jj = b.J[b.ix['jaw'], 0]
        P, M = b.pose({'jaw': H.rot((1, 0, 0), gape)}); keep = of(W, b.B, 'neck02', 'neck03', *HEADISH) > .5; q = np.isin(np.arange(len(Q)), G['body'])
        for n in ('helper-lower-teeth', 'helper-tongue'):     # (they go with the jaw)
            i = np.unique(Q[G[n]]); a = np.c_[b.P[i], np.ones(len(i))] @ M[b.ix['jaw']].T; P[i] = a[:, :3]
        # the lips drawn back from the teeth
        lip = of(W, b.B, 'oris'); P[:, 2] -= .0035 * np.clip(lip, 0, 1) * (b.P[:, 2] > jj[2] + .02)
        v, f, t, u = cut(P, Q[q], QT[q], keep, ('helper-l-eye', 'helper-r-eye', 'helper-upper-teeth', 'helper-lower-teeth', 'helper-tongue')); s = P[u]; kind = np.zeros(len(u), np.uint8)
        for k, n in ((1, 'helper-l-eye'), (1, 'helper-r-eye'), (2, 'helper-upper-teeth'), (2, 'helper-lower-teeth'), (3, 'helper-tongue')): kind[np.isin(u, np.unique(Q[G[n]]))] = k
        # how much each point goes with the jaw, and with the skull (none of it down at the cut)
        jw = W[:, b.ix['jaw']] + of(W, b.B, 'tongue') + sum(W[:, b.ix[n]] for n in ('oris05', 'oris06', 'oris06.L', 'oris06.R', 'oris07.L', 'oris07.R', 'special04')) + .45 * sum(W[:, b.ix[n]] for n in ('risorius02.L', 'risorius02.R', 'risorius03.L', 'risorius03.R', 'levator05.L', 'levator05.R')); jw = np.clip(jw, 0, 1)[u]; jw[np.isin(u, np.unique(Q[G['helper-lower-teeth']])) | np.isin(u, np.unique(Q[G['helper-tongue']]))] = 1
        sk = np.clip((b.P[u, 1] - (hj[1] - .055)) / .06, 0, 1); sk = np.maximum(sk, np.clip((b.P[u, 2] - hj[2] - .02) / .03, 0, 1))
        c = H.rot((1, 0, 0), gape) @ (b.J[b.ix['jaw'], 1] - jj) + jj
        out.append(dict(V=(v - hj), Q=f, T=t, u=u, kind=kind, jaw=jw, skull=sk, hinge=jj - hj, gape=gape, chin=c - hj, top=float((v - hj)[:, 1].max()), wide=float(np.ptp(v[kind == 0][:, 0]))))
    return out

LEAN = mix((thin('caucasian-male', 'old'), .5), (thin('caucasian-male', 'young'), .5))
# an arm's six ways: the elbow's bend, the forearm's turn, the wrist's bend back, how far the four fingers are closed (each joint), spread; the thumb out
WAYS = [(8, 0, 12, (6, 14, 10), 13, 10), (26, 40, 22, (22, 34, 30), 10, 6), (58, 20, 26, (10, 26, 18), 12, 8), (92, -20, 8, (14, 22, 16), 8, 0), (18, 60, -38, (18, 26, 18), 4, 0), (40, -40, 34, (2, 16, 22), 16, 14)]
@lru_cache(None)
def arms():
    V, T, Q, QT, G = H.read(); b = H.Body(LEAN); W = b.W; J = lambda n: b.J[b.ix[n + '.L'], 0]; out = []; g = np.isin(np.arange(len(Q)), G['body'])
    keep = of(W, b.B, 'upperarm', 'lowerarm', 'wrist', 'finger', 'metacarpal') * (b.P[:, 0] > 0) > .5
    s, e, w = J('upperarm01'), J('lowerarm01'), J('wrist'); ua = e - s; fa = w - e; hinge = np.cross(ua, fa); hinge /= np.linalg.norm(hinge); fx = fa / np.linalg.norm(fa)
    across = J('finger2-1') - J('finger5-1'); mid = J('finger3-1') - w; back = np.cross(mid, across); back /= np.linalg.norm(back); th = b.J[b.ix['finger1-3.L'], 1] - (J('finger2-1') + J('finger5-1')) / 2; back *= -np.sign(back @ th); wa = np.cross(mid, back); wa /= np.linalg.norm(wa)     # (back: the way the back of the hand faces; about wa the hand bends back)
    a0 = np.degrees(np.arccos(ua @ fa / np.linalg.norm(ua) / np.linalg.norm(fa)))
    for bend, tw, wr, cl, sp, th_ in WAYS:
        R = {'lowerarm01.L': H.rot(hinge, bend - a0), 'lowerarm02.L': H.rot(fx, tw * .5), 'wrist.L': H.rot(fx, tw * .5) @ H.rot(wa, wr)}
        for f in range(1, 6):
            for j in range(1, 4):
                n = 'finger%d-%d.L' % (f, j); d = b.J[b.ix[n], 1] - b.J[b.ix[n], 0]; ax = np.cross(back, d); ax /= np.linalg.norm(ax); c = cl[j - 1] * (1 + .12 * (f - 3)) if f > 1 else (th_ * .2, 10, 14)[j - 1]; r = H.rot(ax, -c)
                if j == 1: r = r @ H.rot(back, (sp * (f - 3.2) if f > 1 else -sp - th_) * -1.)
                R[n] = r
        P, M = b.pose(R); v, f, t, u = cut(P, Q[g], QT[g], keep); at = lambda n: (M[b.ix[n + '.L']] @ np.r_[b.J[b.ix[n + '.L'], 0], 1])[:3]; e1, w1, h1 = at('lowerarm01'), at('wrist'), at('finger3-2')
        x = (e1 - s) / np.linalg.norm(e1 - s); y = w1 - e1; y = y - x * (x @ y); y /= np.linalg.norm(y); A = np.stack([x, y, np.cross(x, y)])
        fw = of(W, b.B, 'lowerarm', 'wrist', 'finger', 'metacarpal')[u]; hw = of(W, b.B, 'wrist', 'finger', 'metacarpal')[u]
        out.append(dict(V=(v - s) @ A.T, Q=f, T=t, u=u, fore=fw, hand=hw, elbow=A @ (e1 - s), wrist=A @ (w1 - s), palm=A @ (h1 - s), back=A @ (M[b.ix['wrist.L']][:3, :3] @ back), long=float(np.linalg.norm(e1 - s))))
    return out

@lru_cache(None)
def arm_grids(h=.0065, band=.045):
    """the same arms as clay, their shoulders drawn shut"""
    o = []
    for q in arms(): V = q['V'].copy(); r = q['V'][:, 0] < .02; V[r] = V[r] * [1, .25, .25] * [1, 1, 1] + [0, 0, 0]; F = H.tris(q['Q']); e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); k = np.sort(e, 1); u, i, c = np.unique(k[:, 0] * len(V) + k[:, 1], return_index=True, return_counts=True); rim = e[i[c == 1]]; F = np.concatenate([F, np.c_[rim[:, 1], rim[:, 0], np.full(len(rim), len(V))]]); V = np.concatenate([V, [V[np.unique(rim)].mean(0) - [.01, 0, 0]]]); o.append(clay.mesh_grid(V, F, h, band))
    return o
# how the bodies are bent: the spine's five joints forward (-: back), aside, turned; then the legs: each thigh forward, out, the knee
BENT = [(-6, 0, 0, None, None), (-13, 8, 10, None, None), (3, -10, -10, None, (10, 20, 25)), (7, -6, -8, (70, 30, 95), (50, 25, 90)), (4, 12, 14, (25, 12, 40), (45, 25, 70)), (11, 4, -14, (95, 20, 120), (80, 15, 100))]     # (no legs: sunk in from the hips down)
@lru_cache(None)
def torsos(h=.0085, band=.06):
    V, T, Q, QT, G = H.read(); out = []; F = H.tris(H.quads('body'))
    for n, (fw, sd, tw, l, r) in enumerate(BENT):
        b = H.Body(mix((LEAN, 1.)) if n % 2 else mix((thin('caucasian-male', 'old'), .7), (thin('caucasian-female', 'old'), .3))); R = {}
        for k in range(1, 6): R['spine0%d' % k] = H.rot((1, 0, 0), fw) @ H.rot((0, 0, 1), sd * .5) @ H.rot((0, 1, 0), tw * .5)
        for S, q, sx in (('.L', l, 1), ('.R', r, -1)):
            if q: R['upperleg01' + S] = H.rot((0, 0, 1), q[1] * sx) @ H.rot((1, 0, 0), -q[0]); R['lowerleg01' + S] = H.rot((1, 0, 0), q[2])
        P, M = b.pose(R); W = b.W; P = P.copy(); at = lambda q, e=0: (M[b.ix[q]] @ np.r_[b.J[b.ix[q], e], 1])[:3]; root = at('spine01')
        for g in (of(W, b.B, 'neck02', 'neck03', *HEADISH), of(W, b.B, 'upperarm', 'lowerarm', 'wrist', 'finger', 'metacarpal') * (b.P[:, 0] > 0), of(W, b.B, 'upperarm', 'lowerarm', 'wrist', 'finger', 'metacarpal') * (b.P[:, 0] < 0)):
            ring = (g > .3) & (g < .7); P[g > .6] = P[ring].mean(0)      # (where head and arms were, the skin is drawn together)
        for q, sx in ((l, 1), (r, -1)):
            if q is None: g = of(W, b.B, 'upperleg', 'lowerleg', 'foot', 'toe') * (b.P[:, 0] * sx > 0); ring = (g > .3) & (g < .7); P[g > .6] = P[ring].mean(0) + [0, -.02, 0]
        gr = clay.mesh_grid(P - root, F, h, band)
        # ribs and a backbone under the skin: round cones, bent with the spine
        bones = []; sp = [i for i, q in enumerate(b.B) if q.startswith('spine')]
        def on(p):
            d = np.array([np.linalg.norm(b.J[i].mean(0) - p) for i in sp]); w = np.exp(-(d / .09) ** 2); w /= w.sum(); return sum(k * (M[i] @ np.r_[p, 1])[:3] for k, i in zip(w, sp)) - root
        P0 = b.P.copy()
        for sx in (1, -1): g = of(W, b.B, 'upperarm', 'lowerarm', 'wrist', 'finger', 'metacarpal') * (b.P[:, 0] * sx > 0); ring = (g > .3) & (g < .7); P0[g > .45] = P0[ring].mean(0) * [.86, 1, 1]
        g0 = clay.mesh_grid(P0, F, .012, .05)      # (the trunk alone: ribs do not run on into the arms)
        def skin(p, d):
            p = np.array(p, float)
            for _ in range(30): p = p + d * clay.sample(g0.a, g0.o, g0.h, p[None], .05)[0] * -.9
            return p
        for k in range(11):
            y = .585 - k * .0275
            for sx in (1, -1):
                c = []
                for q in range(9):
                    a = np.radians(168 - q * 19.5); dr = np.array([np.sin(a) * sx, 0, np.cos(a)]); yy = y - .035 * np.sin(np.clip(q / 8., 0, 1) * np.pi * .62) - (.03 * max(0, k - 6) / 4 * q / 8); p = skin(np.array([0, yy, .01]) + dr * .16, dr); c.append(on(p - dr * .0052))
                r_ = [.0062, .0068, .0070, .0070, .0068, .0064, .0060, .0055, .0050]
                for q in range(8 if k < 7 else 12 - k): bones.append((*c[q], r_[q], *c[q + 1], r_[q + 1]))
        for k in range(17):
            y = .64 - k * .031; dr = np.array([0, 0, -1.]); p = skin(np.array([0, y, -.06]), dr); a = on(p + [0, .006, .004]); q = on(p + [0, -.006, .003]); bones.append((*a, .0085, *q, .0080))
        for sx in (1, -1):                                          # (the collar bones, the shoulder blades' edges)
            a, c = skin(np.array([.02 * sx, .60, .02]), np.array([0, .3, .95])), skin(np.array([.13 * sx, .60, .02]), np.array([0, .6, .8])); bones.append((*on(a - [0, 0, .003]), .0085, *on(c - [0, .003, .003]), .0075))
            a, c = skin(np.array([.062 * sx, .57, -.03]), np.array([0, 0, -1.])), skin(np.array([.085 * sx, .46, -.03]), np.array([0, 0, -1.])); bones.append((*on(a), .010, *on(c), .010))
        S = {}
        for q in ('.L', '.R'): S[q] = at('upperarm01' + q) - root
        nk = at('neck02') - root; hd = at('head') - root
        out.append(dict(grid=gr, bones=np.array(bones), shoulder=S, neck=nk, head=hd, up=M[b.ix['neck02']][:3, :3] @ np.array([0, 1., 0]), ahead=M[b.ix['spine01']][:3, :3] @ np.array([0, 0, 1.]), chest=at('spine01', 1) - root))
    return out
if __name__ == '__main__':
    import look as L, time, cv2
    from place import O
    from skimage.measure import marching_cubes
    t = time.time(); a = []
    for q in heads():
        s = L.Scene(q['V'], H.tris(q['Q'])); a.append(np.vstack([L.shoot(s, 0, 0, (0, .035, .03), .32, 300, 330, ao=10, reach=.05), L.shoot(s, 50, 4, (0, .035, .03), .32, 300, 330, ao=10, reach=.05)]))
    cv2.imwrite(O + 'heads.jpg', np.hstack(a), [1, 92]); print('heads', time.time() - t, [len(q['V']) for q in heads()]); t = time.time()
    a = [np.vstack([L.shoot(L.Scene(q['V'], H.tris(q['Q'])), 0, 0, (.30, .08, 0), .75, 420, 420, ao=10, reach=.05), L.shoot(L.Scene(q['V'], H.tris(q['Q'])), 0, -89, (.30, 0, 0), .75, 420, 420, ao=10, reach=.05)]) for q in arms()]; cv2.imwrite(O + 'arms.jpg', np.hstack(a), [1, 92]); print('arms', time.time() - t, len(arms()[0]['V'])); t = time.time()
    a = []
    for q in torsos():
        g = q['grid']; D = g.a.copy(); z, y, x = np.mgrid[0:D.shape[0], 0:D.shape[1], 0:D.shape[2]]; P = np.stack([x, y, z], -1) * g.h + g.o
        for c in q['bones']:
            lo = np.minimum(c[:3], c[4:7]) - .03; hi = np.maximum(c[:3], c[4:7]) + .03; i = np.clip(((lo - g.o) / g.h).astype(int), 0, None); j = ((hi - g.o) / g.h).astype(int) + 1; sl = (slice(i[2], j[2]), slice(i[1], j[1]), slice(i[0], j[0])); p = P[sl]; ab = c[4:7] - c[:3]; tt = np.clip(((p - c[:3]) @ ab) / (ab @ ab), 0, 1); d = np.linalg.norm(p - c[:3] - tt[..., None] * ab, axis=-1) - (c[3] + (c[7] - c[3]) * tt); k = .012; h = np.maximum(k - np.abs(D[sl] - d), 0) / k; D[sl] = np.minimum(D[sl], d) - h * h * k * .25
        v, f, *_ = marching_cubes(D, 0, spacing=(g.h,) * 3); s = L.Scene(v[:, ::-1] + g.o, f[:, ::-1]); a.append(np.vstack([L.shoot(s, 0, 0, (0, -.35, 0), 1.5, 400, 560, ao=8, reach=.1), L.shoot(s, 180, 0, (0, -.35, 0), 1.5, 400, 560, ao=8, reach=.1)]))
    cv2.imwrite(O + 'torsos.jpg', np.hstack(a), [1, 92]); print('torsos', time.time() - t)
