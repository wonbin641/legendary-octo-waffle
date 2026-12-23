"""The body put into the pictures' pose and size, and into the pose he is made in: each of MakeHuman's bones carried from its
   own joints to where they are to be, longer or thicker as measured, blended by its CC0 weights. The face is nobody's: a man
   of about forty made of the targets below, of the same kind as the one in the pictures (broad jaw, straight brows)."""
import place, numpy as np, human as H
from functools import lru_cache
m = 'macrodetails/'
LOOK = {m + 'asian-male-young': .72, m + 'asian-male-old': .28, m + 'universal-male-young-averagemuscle-averageweight': .42, m + 'universal-male-young-maxmuscle-averageweight': .16, m + 'universal-male-young-averagemuscle-maxweight': .18, m + 'universal-male-old-averagemuscle-averageweight': .24}
def both(n, k): return {'%s/l-%s' % tuple(n.split('/')): k, '%s/r-%s' % tuple(n.split('/')): k}
FACE = {'head/head-square': .30, 'head/head-fat-incr': .10, 'head/head-back-scale-depth-decr': .35, 'mouth/mouth-laugh-lines-in': .35, 'mouth/mouth-cupidsbow-incr': .2, **both('eyes/eye-bag-incr', .35), **both('eyes/eye-eyefold-down', .3), **both('ears/ear-lobe-incr', .3), 'chin/chin-bones-incr': .15}
# and then drawn to these places: a point of MakeHuman's: where it is to be (the middle line's: y, z; the rest his left side's, both sides alike)
MID = {879: (1.8150, .0100), 1013: (1.8010, .0830), 983: (1.7745, .1120), 5192: (1.7480, .1255), 237: (1.7200, .1345), 227: (1.7055, .1360), 132: (1.6860, .1300), 164: (1.6590, .1395), 294: (1.6440, .1465), 317: (1.6310, .1290), 466: (1.6105, .1345), 540: (1.6025, .1290), 495: (1.5945, .1305), 724: (1.5830, .1220), 5162: (1.5690, .1235), 5296: (1.5545, .1120), 780: (1.5490, .0990),
       962: (1.7370, -.0830), 955: (1.6990, -.0830), 969: (1.7850, -.0610), 5266: (1.6470, -.0680), 853: (1.6000, -.0610), 856: (1.5380, -.0800), 787: (1.5310, .0600), 803: (1.4750, .0290), 1496: (1.4850, -.1000)}
SIDE = {7583: (.0485, 1.8040, .0080), 7582: (.0735, 1.7770, .0110), 7673: (.0800, 1.7590, .0140), 7705: (.0805, 1.7450, .0500), 12002: (.0850, 1.7080, .0290), 7566: (.0630, 1.7830, -.0240), 11851: (.0785, 1.6205, .0660), 11850: (.0765, 1.6050, .0680), 11849: (.0700, 1.5905, .0720), 11899: (.0235, 1.5570, .1070), 7028: (.0655, 1.6665, .1110),
        11753: (.0218, 1.6380, .1270), 7054: (.0115, 1.6310, .1290), 10378: (.0345, 1.6032, .1140), 6983: (.0175, 1.7030, .1355), 6996: (.0370, 1.7070, .1315), 11870: (.0655, 1.7030, .1030), 6849: (.0188, 1.6848, .1255), 7833: (.0522, 1.6875, .1080), 6785: (.0357, 1.6911, .1280), 6828: (.0357, 1.6823, .1255),
        7570: (.0855, 1.7095, .0000), 12038: (.1050, 1.6880, -.0130), 12115: (.0865, 1.6500, .0080), 12271: (.0800, 1.6710, .0040), 7465: (.0625, 1.5821, .0150), 7531: (.0665, 1.5256, -.0380), 7533: (.0825, 1.5043, -.0515)}
# where the joints are in the pictures (m; his left side's)
NECK0 = np.array([0, 1.505, -.050]); CHIN_Y = 1.553
SHO = np.array([.187, 1.430, -.035]); ELB = np.array([.262, 1.160, -.050]); WRI = np.array([.303, .918, .045])
HIP = np.array([.100, .885, -.008]); KNE = np.array([.1330, .478, -.004]); ANK = np.array([.1520, .090, -.037])
def unit(*v): v = np.array(v, float); return v / np.linalg.norm(v)
# the pose he is made in: the arms out and forward and half raised, so that hanging and overhead are both as far from it
UA_D, FA_D = unit(.62, -.42, .60), unit(-.10, -.10, 1.0)
ELB_B = SHO + UA_D * np.linalg.norm(ELB - SHO); WRI_B = ELB_B + FA_D * np.linalg.norm(WRI - ELB)
def turn(a, b):
    """the shortest turn from the way a to the way b"""
    a, b = unit(*a), unit(*b); v = np.cross(a, b); c = a @ b; K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / max(1 + c, 1e-6)
# where the front of the upper arm and the thumb's side of the forearm look, hanging and in the pose he is made in
UA_0, FA_0 = unit(*(ELB - SHO)), unit(*(WRI - ELB)); UP_U, UP_F = turn(UA_0, UA_D) @ [0, 0, 1.], turn(FA_0, FA_D) @ [0, 0, 1.]
def arm(ua, fa, sho=SHO):
    """his left arm any way -> (shoulder, elbow, wrist, the two sides' ways): turned from the pose he is made in the shortest way"""
    ua, fa = unit(*ua), unit(*fa); E = np.asarray(sho) + ua * np.linalg.norm(ELB - SHO); return np.asarray(sho), E, E + fa * np.linalg.norm(WRI - ELB), turn(UA_D, ua) @ UP_U, turn(FA_D, fa) @ UP_F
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
HEAD_K = (1.165, 1.165, 1.10); HEAD_Z = .042
def body(look=None, face=None, bind=False, arms=None):
    """arms: (left, right) as arm() gives them, the right one's mirrored. -> (the whole of MakeHuman's points in the pictures' pose, its joints there {bone: (head, tail)}, weights)"""
    P = H.shape({**(look or LOOK), **(FACE if face is None else face)}) * .1; sk, _ = H.rig(); J = sk['joints']; jp = lambda n: P[J[n]].mean(0); bh = lambda b: jp(sk['bones'][b]['head']); bt = lambda b: jp(sk['bones'][b]['tail'])
    B, X = weights(); fb = P[:13380]; M = {}; chin = min(v[1] for v in fb[(np.abs(fb[:, 0]) < .01) & (fb[:, 2] > .095) & (fb[:, 1] > .5)])
    A = np.diag(HEAD_K); T = np.eye(4); T[:3, :3] = A; T[:3, 3] = np.array([0, CHIN_Y, HEAD_Z]) - A @ np.array([0, chin, .052]); M['head'] = T
    n0 = bh('neck01'); A = np.diag([1.09, 1.09, 1.08]); T = np.eye(4); T[:3, :3] = A; T[:3, 3] = NECK0 - A @ n0; M['chest'] = T
    hd = (M['head'] @ np.r_[bh('head'), 1])[:3]; M['neck'] = limb(n0, bh('head'), NECK0, hd, 1.16)
    A = np.diag([1.1, 1.1, 1.1]); T = np.eye(4); T[:3, :3] = A; T[:3, 3] = np.array([0, .945, -.02]) - A @ np.array([0, .013, -.015]); M['belly'] = T
    for s, sx in (('.L', 1), ('.R', -1)):
        f = np.array([sx, 1, 1]); a = (arms[0 if sx > 0 else 1] if arms else (arm(UA_D, FA_D) if bind else (SHO, ELB, WRI, (0, 0, 1), (0, 0, 1)))); S, E, Q, u1, u2 = [np.asarray(q, float) * f for q in a]; Hh, K, N = [q * f for q in (HIP, KNE, ANK)]; hang = not (bind or arms)   # (raised, the arm's front turns up with it)
        M['ua' + s] = limb(bh('upperarm01' + s), bt('upperarm02' + s), S, E, 1.12, up1=u1); M['fa' + s] = limb(bh('lowerarm01' + s), bt('lowerarm02' + s), E, Q, 1.22, up1=u2)
        w0 = bh('wrist' + s); mid = bh('finger3-1' + s); d1 = np.array([.02 * sx, -1, .20]) if hang else (Q - E); d1 /= np.linalg.norm(d1); th0 = bh('finger2-1' + s) - bh('finger5-1' + s)
        k = 1.24; M['ha' + s] = limb(w0, mid, Q, Q + d1, k, up0=th0, up1=np.array([-.62 * sx, 0, 1.0]) if hang else u2, along=k)
        M['th' + s] = limb(bh('upperleg02' + s), bt('upperleg02' + s), Hh, K, 1.16); M['sh' + s] = limb(bh('lowerleg01' + s), bt('lowerleg02' + s), K, N, 1.20)
        a0 = bh('foot' + s); b0 = bt('foot' + s); d = np.array([.30 * sx, 0, 1.0]); d /= np.linalg.norm(d); M['ft' + s] = limb(np.array([a0[0], -.8167, a0[2]]), np.array([b0[0], -.8167, b0[2]]), np.array([N[0], 0, N[2]]), np.array([N[0], 0, N[2]]) + d, 1.12, up0=(0, 1, 0), up1=(0, 1, 0), along=1.12)
    Ms = np.stack([M[coarse(b)] for b in B]); h = np.c_[P, np.ones(len(P))]; used = X.sum(1) > .5
    out = np.einsum('vb,bij,vj->vi', X, Ms, h)[:, :3]; jo = {b: tuple((Ms[i] @ np.r_[q, 1])[:3] for q in (bh(b), bt(b))) for i, b in enumerate(B)}
    rest = ~used; out[rest] = (h[rest] @ M['head'].T)[:, :3]   # (what has no weights of its own, eyes and teeth, goes with the head)
    if face is None: out, jo = drawn(out, jo)
    return out, jo, B, X
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
@lru_cache(None)
def _warp():
    from scipy.interpolate import RBFInterpolator; P = body(face=FACE, bind=False)[0]; a, b = [], []
    for v, (y, z) in MID.items(): a.append(P[v]); b.append([0, y, z])
    for v, q in SIDE.items(): a += [P[v], P[v] * [-1, 1, 1]]; b += [q, np.array(q) * [-1, 1, 1]]
    a, b = np.array(a, float), np.array(b, float); a[:len(MID), 0] = 0; return RBFInterpolator(a, b - a, kernel='linear', smoothing=.0002, degree=1)
def drawn(V, jo):
    """the head drawn to MID and SIDE; the eyeballs moved whole"""
    f = _warp(); V = V.copy(); near = (V[:, 1] > 1.47) & (np.abs(V[:, 0]) < .15) & ((V[:, 1] > 1.52) | (np.abs(V[:, 0]) < .10)); w = lambda p: f(p) * ss(1.485, 1.56, p[:, 1])[:, None]; eyes = {}
    for n in ('l', 'r'): i = np.unique(H.read()[2][H.group('helper-%s-eye' % n)]); c = (V[i].max(0) + V[i].min(0)) / 2; eyes[n] = (i, V[i] - c, c + w(c[None])[0])
    V[near] = V[near] + w(V[near])
    for i, d, c in eyes.values(): V[i] = c + d
    q = {}
    for b, (h, t) in jo.items(): q[b] = tuple(np.asarray(p, float) + (w(np.asarray(p, float)[None])[0] if p[1] > 1.485 and abs(p[0]) < .12 and coarse(b) in ('head', 'neck') else 0) for p in (h, t))
    return V, q
if __name__ == '__main__':
    import cv2, rast as R
    from place import O, PH
    P, jo, B, X = body(); F = R.tri(H.read()[2][H.group('body')]); o = []
    for v in ('front', 'back', 'side'):
        im = cv2.imread(PH + v + '.png'); q, m_ = R.shade(P, F, v); a = im.copy(); a[m_] = (im[m_] * .45 + q[m_] * .55).astype(np.uint8); o.append(cv2.resize(a[110:1960, 320:1180], None, fx=.62, fy=.62, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + 'fit.jpg', np.hstack(o), [1, 88])
