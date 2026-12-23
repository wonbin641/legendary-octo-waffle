"""The body put into the pictures' pose and size: each of MakeHuman's bones carried from its own joints to where the
   pictures have them (his arms a little out, his feet apart), longer or thicker as measured, blended by its CC0 weights.
   The face is nobody's: an old man made of the targets below (not taken from the pictures, which have a real man's)."""
import numpy as np, human as H
m = 'macrodetails/'
LOOK = {m + 'asian-male-old': .84, m + 'asian-male-young': .16, m + 'universal-male-old-averagemuscle-averageweight': .8, m + 'universal-male-young-averagemuscle-averageweight': .2}
def both(n, k): return {'%s/l-%s' % tuple(n.split('/')): k, '%s/r-%s' % tuple(n.split('/')): k}
FACE = {'head/head-back-scale-depth-decr': .9, 'head/head-age-incr': .75, 'head/head-square': .25, 'head/head-fat-decr': .12, **both('eyes/eye-bag-incr', .8), **both('eyes/eye-eyefold-down', .45), **both('eyes/eye-height2-decr', .35), **both('eyes/eye-corner2-down', .3), **both('cheek/cheek-bones-incr', .35), **both('cheek/cheek-volume-decr', .3), **both('cheek/cheek-inner-decr', .25),
        'nose/nose-hump-incr': .35, 'nose/nose-width3-incr': .3, 'nose/nose-point-down': .25, 'nose/nose-scale-depth-incr': .2, 'mouth/mouth-angles-down': .5, 'mouth/mouth-laugh-lines-in': .7, 'mouth/mouth-upperlip-height-decr': .35, 'mouth/mouth-scale-horiz-incr': .25, 'neck/neck-double-incr': .3, 'chin/chin-width-incr': .3, 'chin/chin-prominent-incr': .2, 'eyebrows/eyebrows-trans-down': .25}
# where the joints are in the pictures (m; his left side's)
NECK0 = np.array([0, 1.538, -.045]); CHIN_Y = 1.576
SHO = np.array([.19, 1.462, -.03]); ELB = np.array([.248, 1.178, -.045]); WRI = np.array([.2955, .925, .062])
HIP = np.array([.102, .905, -.005]); KNE = np.array([.1365, .49, .008]); ANK = np.array([.1585, .092, -.028])
# the pose he is made in: the arms half raised, out and forward, so that hanging and aiming are both as far from it
def unit(*v): v = np.array(v, float); return v / np.linalg.norm(v)
UA_D, FA_D = unit(.44, -.70, .56), unit(.27, -.46, .845)
ELB_B = SHO + UA_D * np.linalg.norm(ELB - SHO); WRI_B = ELB_B + FA_D * np.linalg.norm(WRI - ELB)
GROUPS = {'head': ('head', 'jaw', 'levator', 'oculi', 'orbicularis', 'oris', 'risorius', 'special', 'temporalis', 'tongue', 'eye'), 'neck': ('neck',), 'chest': ('spine01', 'spine02', 'breast', 'clavicle', 'shoulder01'), 'belly': ('spine03', 'spine04', 'spine05', 'root', 'pelvis'),
          'ua': ('upperarm',), 'fa': ('lowerarm',), 'ha': ('wrist', 'metacarpal', 'finger'), 'th': ('upperleg',), 'sh': ('lowerleg',), 'ft': ('foot', 'toe')}
def coarse(b):
    for g, p in GROUPS.items():
        if any(b.startswith(q) for q in p): return g + (b[-2:] if g in ('ua', 'fa', 'ha', 'th', 'sh', 'ft') else '')
    raise KeyError(b)
def weights(n=19158):
    sk, w = H.rig(); B = list(sk['bones']); X = np.zeros((n, len(B)), np.float32)
    for i, b in enumerate(B):
        for v, k in w['weights'].get(b, []): X[v, i] = k
    s = X.sum(1, keepdims=True); return B, X / np.maximum(s, 1e-9)
def frame(d, up):
    x = d / np.linalg.norm(d); z = np.cross(x, up); z /= np.linalg.norm(z); return np.stack([x, np.cross(z, x), z], 1)
def limb(a0, b0, a1, b1, across, up0=(0, 0, 1), up1=(0, 0, 1), along=None):
    """from the bone a0-b0 to a1-b1: turned the shortest way, as long as it has to be, `across` as thick"""
    R0 = frame(b0 - a0, np.array(up0, float)); R1 = frame(b1 - a1, np.array(up1, float)); k = np.linalg.norm(b1 - a1) / np.linalg.norm(b0 - a0) if along is None else along
    c = (across, across) if np.isscalar(across) else across
    A = R1 @ np.diag([k, c[0], c[1]]) @ R0.T; M = np.eye(4); M[:3, :3] = A; M[:3, 3] = a1 - A @ a0; return M
def body(look=None, face=None, bind=False):
    """-> (the whole of MakeHuman's points in the pictures' pose, its joints there {bone: (head, tail)}, weights)"""
    P = H.shape({**(look or LOOK), **(FACE if face is None else face)}) * .1; sk, _ = H.rig(); J = sk['joints']; jp = lambda n: P[J[n]].mean(0); bh = lambda b: jp(sk['bones'][b]['head']); bt = lambda b: jp(sk['bones'][b]['tail'])
    B, X = weights(); fb = P[:13380]; M = {}
    face_ = fb[(np.abs(fb[:, 0]) < .012) & (fb[:, 2] > .06) & (fb[:, 1] > .5) & (fb[:, 1] < .6)]; chin = face_[:, 1].min() if len(face_) else .545
    chin = min(v[1] for v in fb[(np.abs(fb[:, 0]) < .01) & (fb[:, 2] > .095) & (fb[:, 1] > .5)])
    k = 1.135; A = np.diag([k, k * 1.07, k * 1.03]); T = np.eye(4); T[:3, :3] = A; T[:3, 3] = np.array([0, CHIN_Y, .012]) - A @ np.array([0, chin, .052]); M['head'] = T
    n0 = bh('neck01'); A = np.diag([1.09, 1.09, 1.08]); T = np.eye(4); T[:3, :3] = A; T[:3, 3] = NECK0 - A @ n0; M['chest'] = T
    hd = (M['head'] @ np.r_[bh('head'), 1])[:3]; M['neck'] = limb(n0, bh('head'), NECK0, hd, 1.12)
    A = np.diag([1.1, 1.1, 1.1]); T = np.eye(4); T[:3, :3] = A; T[:3, 3] = np.array([0, .965, -.02]) - A @ np.array([0, .013, -.015]); M['belly'] = T
    for s, sx in (('.L', 1), ('.R', -1)):
        f = np.array([sx, 1, 1]); S, E, Q, Hh, K, N = [q * f for q in (SHO, ELB_B if bind else ELB, WRI_B if bind else WRI, HIP, KNE, ANK)]
        u1 = (0, 0, 1) if not bind else (-.35 * sx, .75, 1)   # (raised, the arm's front turns up with it)
        M['ua' + s] = limb(bh('upperarm01' + s), bt('upperarm02' + s), S, E, 1.1, up1=u1); M['fa' + s] = limb(bh('lowerarm01' + s), bt('lowerarm02' + s), E, Q, 1.2, up1=u1)
        # the hand: straight on from the forearm, a little forward, the thumb's side to the front
        w0 = bh('wrist' + s); mid = bh('finger3-1' + s); d1 = np.array([.02 * sx, -1, .24]) if not bind else FA_D * f; d1 /= np.linalg.norm(d1); th0 = bh('finger2-1' + s) - bh('finger5-1' + s)
        k = 1.27; M['ha' + s] = limb(w0, mid, Q, Q + d1, k, up0=th0, up1=np.array([-.62 * sx, 0, 1.0]) if not bind else np.array([-.75 * sx, .75, .4]), along=k)
        M['th' + s] = limb(bh('upperleg02' + s), bt('upperleg02' + s), Hh, K, 1.2); M['sh' + s] = limb(bh('lowerleg01' + s), bt('lowerleg02' + s), K, N, 1.27)
        a0 = bh('foot' + s); b0 = bt('foot' + s); d = np.array([.36 * sx, 0, 1.0]); d /= np.linalg.norm(d); M['ft' + s] = limb(np.array([a0[0], -.8167, a0[2]]), np.array([b0[0], -.8167, b0[2]]), np.array([N[0], 0, N[2]]), np.array([N[0], 0, N[2]]) + d, 1.12, up0=(0, 1, 0), up1=(0, 1, 0), along=1.12)
    Ms = np.stack([M[coarse(b)] for b in B]); h = np.c_[P, np.ones(len(P))]; used = X.sum(1) > .5
    out = np.einsum('vb,bij,vj->vi', X, Ms, h)[:, :3]; jo = {b: tuple((Ms[i] @ np.r_[q, 1])[:3] for q in (bh(b), bt(b))) for i, b in enumerate(B)}
    # what has no weights of its own (eyes, teeth: helpers) goes with the head
    rest = ~used; out[rest] = (h[rest] @ M['head'].T)[:, :3]
    return out, jo, B, X
if __name__ == '__main__':
    import cv2, rast_e as R
    from place import O, PH
    P, jo, B, X = body(); F = H.read()[2][H.group('body')]; F = np.r_[F[:, :3], F[:, [0, 2, 3]]]; o = []
    for v, fn in (('front', 'front.png'), ('back', 'back.jpg'), ('side', 'side.jpg')):
        im = cv2.imread(PH + fn); q, m = R.shade(P, F, v); a = im.copy(); a[m] = (im[m] * .45 + q[m] * .55).astype(np.uint8); o.append(cv2.resize(a[90:2250, 380:1370], None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + 'fit.jpg', np.hstack(o), [1, 90])
