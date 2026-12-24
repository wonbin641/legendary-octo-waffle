"""His bones for the game: where each is in the pose he is made in (metres; every bone's own axes are the world's there),
   whose child it is, and MakeHuman's own bones handed over to them. Both hands are closed round a hilt."""
import place, numpy as np, fit, human as H
from functools import lru_cache
L, R_ = np.array([1., 1, 1]), np.array([-1., 1, 1])
NAMES = ['hips', 'spine', 'chest', 'neck', 'head', 'jaw', 'eyeL', 'eyeR', 'lids', 'brow']
# (sho: half the upper arm's turn, for the shoulder's cap; uat, fat: half of the arm's own twist; uah, slv, cuf: what of the sleeve hangs from the upper arm, the elbow and the forearm; pit: the coat under the arm)
for s in 'LR': NAMES += [n + s for n in ('clav', 'sho', 'ua', 'uat', 'fa', 'fat', 'hand', 'f1', 'f2', 'thb', 'uah', 'slv', 'cuf', 'pit')]
for s in 'LR': NAMES += [n + s for n in ('hip', 'th', 'knee', 'sh', 'ft', 'toe')]
NAMES += ['skFL', 'skFR', 'skSL', 'skSR', 'skBL', 'skBR', 'bowO', 'bowI', 'endO', 'endI']      # (the skirt's six corners; the sash's loops and ends, outer and inner)
ID = {n: i for i, n in enumerate(NAMES)}; NB = len(NAMES); assert len(ID) == NB   # (no two of one name)
PARENT = {'spine': 'hips', 'chest': 'spine', 'neck': 'chest', 'head': 'neck', 'jaw': 'head', 'eyeL': 'head', 'eyeR': 'head', 'lids': 'head', 'brow': 'head'}
for s in 'LR': PARENT.update({'clav' + s: 'chest', 'sho' + s: 'clav' + s, 'ua' + s: 'clav' + s, 'uat' + s: 'ua' + s, 'fa' + s: 'ua' + s, 'fat' + s: 'fa' + s, 'hand' + s: 'fa' + s, 'f1' + s: 'hand' + s, 'f2' + s: 'f1' + s, 'thb' + s: 'hand' + s, 'uah' + s: 'ua' + s, 'slv' + s: 'fa' + s, 'cuf' + s: 'fa' + s, 'pit' + s: 'chest', 'hip' + s: 'hips', 'th' + s: 'hips', 'knee' + s: 'th' + s, 'sh' + s: 'th' + s, 'ft' + s: 'sh' + s, 'toe' + s: 'ft' + s})
for n in NAMES[-10:]: PARENT[n] = 'hips'
def rot(axis, a):
    k = np.asarray(axis, float); k = k / np.linalg.norm(k); K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]]); return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
# how far each finger's three joints are bent (degrees), and which way the thumb's three parts go, laid over the fingers' tips (along the knuckles, to the thumb's side, out of the palm)
GRIP = {2: (58, 74, 40, 0), 3: (64, 80, 44, 0), 4: (68, 82, 46, 0), 5: (72, 80, 46, 0)}; THUMB = ((.40, .40, .82), (.74, -.06, .67), (.50, -.85, .10))
@lru_cache(None)
def body(bind=True, hands=True):
    """-> (points of MakeHuman's mesh, joints, bones, weights) with the fingers as they are to be"""
    V, jo, B, X = fit.body(bind=bind); V = V.copy(); jo = {k: (v[0].copy(), v[1].copy()) for k, v in jo.items()}
    if not hands: return V, jo, B, X
    for s in ('.L', '.R'):
        w = jo['wrist' + s][0]; k2, k5, k3 = (jo['finger%d-1' % n + s][0] for n in (2, 5, 3)); fwd = k3 - w; fwd /= np.linalg.norm(fwd); side = k2 - k5; side -= fwd * (side @ fwd); side /= np.linalg.norm(side); palm = np.cross(side, fwd) * (1 if s == '.R' else -1)
        t = jo['finger1-3' + s][1] - (k2 + k5) / 2
        if palm @ t < 0: palm = -palm      # (the palm's side is where the thumb's tip is)
        for n, (a1, a2, a3, sp) in GRIP.items():
            ids = [B.index('finger%d-%d%s' % (n, j, s)) for j in (1, 2, 3)]; J = [jo['finger%d-%d%s' % (n, j, s)] for j in (1, 2, 3)]
            d = J[2][1] - J[0][0]; d /= np.linalg.norm(d); ax = np.cross(d, palm); ax /= np.linalg.norm(ax)
            for q, a in enumerate((a1, a2, a3)):
                M = rot(ax, np.radians(a)); c = J[q][0].copy(); w_ = X[:, ids[q:]].sum(1)[:, None]; V[:] = V + ((V - c) @ M.T + c - V) * w_
                for m in range(q, 3): J[m] = (c + M @ (J[m][0] - c), c + M @ (J[m][1] - c)); jo['finger%d-%d%s' % (n, m + 1, s)] = J[m]
        ids = [B.index('finger1-%d%s' % (j, s)) for j in (1, 2, 3)]; J = [jo['finger1-%d%s' % (j, s)] for j in (1, 2, 3)]
        for q, (a, b, c) in enumerate(THUMB):
            M = fit.turn(J[q][1] - J[q][0], fwd * a + side * b + palm * c); o = J[q][0].copy(); w_ = X[:, ids[q:]].sum(1)[:, None]; V[:] = V + ((V - o) @ M.T + o - V) * w_
            for m in range(q, 3): J[m] = (o + M @ (J[m][0] - o), o + M @ (J[m][1] - o)); jo['finger1-%d%s' % (m + 1, s)] = J[m]
    return V, jo, B, X
@lru_cache(None)
def hold(s='L'):
    """the hilt in that hand: (its middle, the way of the blade), from the ring the bent fingers make, first to last"""
    V, jo, *_ = body(); m = '.' + s; c = []
    for n in (2, 3, 4, 5):
        a, b, d, e = jo['finger%d-1' % n + m][0], jo['finger%d-2' % n + m][0], jo['finger%d-3' % n + m][0], jo['finger%d-3' % n + m][1]; u = b - a; v = e - a; k = np.cross(u, v); k /= np.linalg.norm(k); x = u / np.linalg.norm(u); y = np.cross(k, x); P = np.array([[(q - a) @ x, (q - a) @ y] for q in (a, b, d, e)]); A = np.c_[2 * P, np.ones(4)]; o = np.linalg.lstsq(A, (P ** 2).sum(1), rcond=None)[0]; c.append(a + x * o[0] + y * o[1])   # (the middle of the round through its joints)
    c = np.array(c); mid = c.mean(0); d = np.linalg.svd(c - mid)[2][0]; d *= np.sign(d @ (c[0] - c[3])); return mid, d
def lower(v):
    """the head as it stands in the pictures: they are taken from the height of his belt, so that a face near the camera seems a centimetre higher than it is"""
    v = np.array(v, float); v[..., 1] -= .0105 * ss(1.44, 1.56, v[..., 1]); return v
EYE = lambda V, n: (lambda e: (e.max(0) + e.min(0)) / 2)(V[np.unique(H.read()[2][H.group('helper-%s-eye' % n)])])
@lru_cache(None)
def rest():
    """-> {bone: its joint in the pose he is made in}"""
    V, jo, *_ = body(); eL, eR = EYE(V, 'l'), EYE(V, 'r'); r = {'hips': (0, .930, -.012), 'spine': (0, 1.02, -.025), 'chest': (0, 1.200, -.045), 'neck': fit.NECK0, 'head': jo['head'][0], 'jaw': np.array([0, 1.640, .020]), 'eyeL': eL, 'eyeR': eR, 'lids': (eL + eR) / 2, 'brow': np.array([0, 1.712, .120])}
    for s, m, q in (('L', '.L', L), ('R', '.R', R_)):
        kn = lambda j: np.mean([jo['finger%d-%d%s' % (n, j, m)][0] for n in (2, 3, 4, 5)], 0)
        r.update({'clav' + s: np.array([.028, 1.440, .005]) * q, 'sho' + s: fit.SHO * q, 'ua' + s: fit.SHO * q, 'uat' + s: (fit.SHO + fit.ELB_B) / 2 * q, 'uah' + s: (fit.SHO * .6 + fit.ELB_B * .4) * q, 'fa' + s: fit.ELB_B * q, 'slv' + s: fit.ELB_B * q, 'fat' + s: (fit.ELB_B + fit.WRI_B) / 2 * q, 'cuf' + s: (fit.ELB_B * .55 + fit.WRI_B * .45) * q, 'hand' + s: fit.WRI_B * q, 'f1' + s: kn(1), 'f2' + s: kn(2), 'thb' + s: jo['finger1-2' + m][0], 'pit' + s: np.array([.175, 1.265, -.02]) * q})
        r.update({'hip' + s: fit.HIP * q, 'th' + s: fit.HIP * q, 'knee' + s: fit.KNE * q, 'sh' + s: fit.KNE * q, 'ft' + s: fit.ANK * q}); b = jo['foot' + m][1]; a = fit.ANK * q; d = np.array([b[0] - a[0], 0, b[2] - a[2]]); d *= .118 / np.linalg.norm(d); r['toe' + s] = np.array([a[0] + d[0], .022, a[2] + d[2]])   # (the ball of the foot)
    for n, x, z in (('skFL', .10, .10), ('skFR', -.10, .10), ('skSL', .19, .0), ('skSR', -.19, .0), ('skBL', .10, -.11), ('skBR', -.10, -.11)): r[n] = np.array([x, .985, z])
    r.update({'bowO': np.array([.092, .980, .165]), 'bowI': np.array([.064, .980, .170]), 'endO': np.array([.090, .968, .168]), 'endI': np.array([.066, .968, .170])}); return {k: lower(v) if k in ('neck', 'head', 'jaw', 'eyeL', 'eyeR', 'lids', 'brow') else np.asarray(v, float) for k, v in r.items()}
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
@lru_cache(None)
def skin():
    """MakeHuman's weights as ours: (its points, our bones)"""
    V, jo, B, X = body(); W = np.zeros((len(V), NB)); V0 = fit.body()[0]
    def to(b, name, k=1.0): W[:, ID[name]] += X[:, B.index(b)] * k
    for b in B:
        s = b[-1] if b[-2:-1] == '.' else ''; n = b.split('.')[0]
        if n == 'jaw' or n in ('oris02', 'oris06', 'oris07') or n.startswith(('special04', 'tongue')): to(b, 'jaw')
        elif n in ('oris01', 'special01', 'special03'): to(b, 'jaw', 0 if n == 'special03' else .5 if n == 'special01' else 1.0); to(b, 'head', 1 if n == 'special03' else .5 if n == 'special01' else 0)
        elif n in ('oris03', 'oris04', 'risorius03', 'risorius02', 'levator06'): to(b, 'jaw', .45); to(b, 'head', .55)
        elif n == 'orbicularis03': to(b, 'lids')
        elif n in ('oculi01', 'oculi02', 'temporalis01'): to(b, 'brow', .8); to(b, 'head', .2)
        elif any(n.startswith(q) for q in fit.GROUPS['head']): to(b, 'head')
        elif n == 'neck01': to(b, 'neck', .45); to(b, 'chest', .55)
        elif n.startswith('neck'): to(b, 'neck')
        elif n in ('spine01', 'spine02', 'breast'): to(b, 'chest')
        elif n.startswith('spine'): to(b, 'spine')
        elif n in ('root', 'pelvis'): to(b, 'hips')
        elif n in ('clavicle', 'shoulder01'): to(b, 'clav' + s)
        elif n == 'upperarm01': to(b, 'sho' + s, .5); to(b, 'ua' + s, .5)
        elif n == 'upperarm02': to(b, 'uat' + s)
        elif n == 'lowerarm01': to(b, 'fa' + s)
        elif n == 'lowerarm02': to(b, 'fat' + s)
        elif n == 'upperleg01': to(b, 'hip' + s, .5); to(b, 'th' + s, .5)
        elif n == 'upperleg02': to(b, 'th' + s)
        elif n.startswith('lowerleg'): to(b, 'sh' + s)
        elif n == 'foot': to(b, 'ft' + s)
        elif n.startswith('toe'): to(b, 'toe' + s)
        elif n.startswith('finger1') and n != 'finger1-1': to(b, 'thb' + s)
        elif n.startswith('finger') and n[6] in '2345': to(b, ('f1' if n.endswith('-1') else 'f2') + s)
        else: to(b, 'hand' + s)
    for s, q in (('L', L), ('R', R_)):
        side = np.sign(V[:, 0]) == q[0]; k = np.exp(-((V[:, 1] - fit.KNE[1]) / .045) ** 2) * side * (W[:, ID['th' + s]] + W[:, ID['sh' + s]]) * .75; tot = np.maximum(W[:, ID['th' + s]] + W[:, ID['sh' + s]], 1e-9)      # (the knees: half of the turn for what is near them)
        for b in ('th', 'sh'): W[:, ID[b + s]] *= 1 - np.minimum(k / tot, 1)
        W[:, ID['knee' + s]] += k
        # (the forearm's twist grows evenly from the elbow to the wrist)
        a, b = fit.ELB_B * q, fit.WRI_B * q; m = W[:, ID['fa' + s]] + W[:, ID['fat' + s]]; t = np.clip((V - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1); u = ss(.1, .62, t); v = ss(.72, 1.0, t) * .6; W[:, ID['fa' + s]] = m * (1 - u); W[:, ID['fat' + s]] = m * u * (1 - v); W[:, ID['hand' + s]] += m * u * v
    lost = W.sum(1) < .5; W[lost] = 0; W[lost, ID['head']] = 1; return W / W.sum(1, keepdims=True)
if __name__ == '__main__':
    import view as VW, cv2; from place import O
    V, jo, B, X = body(); F = H.read()[2][H.group('body')]; r = rest(); print(NB, 'bones'); print({k: tuple(np.round(v, 3)) for k, v in r.items() if k in ('head', 'handR', 'f1L', 'f2L', 'thbL', 'toeL', 'faR', 'eyeL')}, 'hilt', [np.round(q, 3) for q in hold('L')])
    VW.start(10); VW.put(V, F, VW.clay()); c0, d = hold('L'); t = np.linspace(0, 2 * np.pi, 24, endpoint=False); x = np.cross(d, [0, 0, 1.]); x /= np.linalg.norm(x); y = np.cross(d, x); P = np.concatenate([c0 + d * h + (x * np.cos(t)[:, None] + y * np.sin(t)[:, None]) * .0175 for h in (-.10, .16)]); VW.put(P, np.array([[i, (i + 1) % 24, 24 + (i + 1) % 24, 24 + i] for i in range(24)]), VW.clay((.1, .1, .12), .3, metal=.8))
    c = r['handL'] + [0, -.01, .06]; b = [VW.shot(c + np.array(q), c, 26, 480, 480) for q in ((.55, .1, .1), (-.55, .1, .1), (0, .1, .6), (0, .6, .1))]; cv2.imwrite(O + 'hands.jpg', np.hstack(b), [1, 90])
