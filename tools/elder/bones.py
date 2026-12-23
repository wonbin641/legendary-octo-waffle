"""His bones for the game: where each is in the pose he is made in (metres; every bone's own axes are the world's there),
   whose child it is, and MakeHuman's own bones handed over to them. Also the fingers: the right hand closed round the
   pistol for good, the left one half open."""
import numpy as np, fit, human as H
from functools import lru_cache
L, R_ = np.array([1., 1, 1]), np.array([-1., 1, 1])
NAMES = ['hips', 'spine', 'chest', 'neck', 'head']
for s in 'LR': NAMES += [n + s for n in ('clav', 'sho', 'ua', 'fa', 'fat', 'slv', 'hand')]
NAMES += ['f1L', 'f2L', 'thumb', 'trig', 'gun', 'slide']
for s in 'LR': NAMES += [n + s for n in ('hip', 'th', 'knee', 'sh', 'ft', 'toe')]
NAMES += ['skFL', 'skFR', 'skBL', 'skBR', 'bow', 'knot']
ID = {n: i for i, n in enumerate(NAMES)}; NB = len(NAMES); assert len(ID) == NB   # (no two of one name)
PARENT = {'spine': 'hips', 'chest': 'spine', 'neck': 'chest', 'head': 'neck', 'f1L': 'handL', 'f2L': 'f1L', 'thumb': 'handL', 'trig': 'handR', 'gun': 'handR', 'slide': 'gun', 'bow': 'spine', 'knot': 'head', 'skFL': 'hips', 'skFR': 'hips', 'skBL': 'hips', 'skBR': 'hips'}
for s in 'LR': PARENT.update({'clav' + s: 'chest', 'sho' + s: 'clav' + s, 'ua' + s: 'clav' + s, 'fa' + s: 'ua' + s, 'fat' + s: 'fa' + s, 'slv' + s: 'fa' + s, 'hand' + s: 'fa' + s, 'hip' + s: 'hips', 'th' + s: 'hips', 'knee' + s: 'th' + s, 'sh' + s: 'th' + s, 'ft' + s: 'sh' + s, 'toe' + s: 'ft' + s})
def rot(axis, a):
    k = np.asarray(axis, float); k = k / np.linalg.norm(k); K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]]); return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
# how far each finger's three joints are bent, and spread at the first (degrees): thumb first
GRIP = {1: (8, 22, 34, 0), 2: (14, 42, 26, 0), 3: (58, 78, 42, 0), 4: (62, 80, 44, 0), 5: (64, 78, 44, 0)}
OPEN = {1: (0, 10, 14, 0), 2: (16, 20, 12, 0), 3: (20, 24, 14, 0), 4: (22, 26, 16, 0), 5: (24, 26, 16, 0)}
@lru_cache(None)
def body(bind=True, hands=True):
    """-> (points of MakeHuman's mesh, joints, bones, weights) with the fingers as they are to be"""
    V, jo, B, X = fit.body(bind=bind); V = V.copy(); jo = {k: (v[0].copy(), v[1].copy()) for k, v in jo.items()}
    if not hands: return V, jo, B, X
    for s, plan in (('.L', OPEN), ('.R', GRIP)):
        w = jo['wrist' + s][0]; k2, k5, k3 = (jo['finger%d-1' % n + s][0] for n in (2, 5, 3)); fwd = k3 - w; fwd /= np.linalg.norm(fwd); side = k2 - k5; side -= fwd * (side @ fwd); side /= np.linalg.norm(side); palm = np.cross(side, fwd) * (1 if s == '.R' else -1)
        # (the palm's side is where the thumb's tip is)
        t = jo['finger1-3' + s][1] - (k2 + k5) / 2
        if palm @ t < 0: palm = -palm
        for n, (a1, a2, a3, sp) in plan.items():
            ids = [B.index('finger%d-%d%s' % (n, j, s)) for j in (1, 2, 3)]; J = [jo['finger%d-%d%s' % (n, j, s)] for j in (1, 2, 3)]
            d = J[2][1] - J[0][0]; d /= np.linalg.norm(d); ax = np.cross(d, palm) if n > 1 else np.cross(d, palm - side * .45); ax /= np.linalg.norm(ax)
            for q, a in enumerate((a1, a2, a3)):
                M = rot(ax, np.radians(a)); c = J[q][0].copy(); w_ = X[:, ids[q:]].sum(1)[:, None]
                V[:] = V + ((V - c) @ M.T + c - V) * w_
                for m in range(q, 3): J[m] = (c + M @ (J[m][0] - c), c + M @ (J[m][1] - c)); jo['finger%d-%d%s' % (n, m + 1, s)] = J[m]
            if s == '.R' and n == 1:   # (his right thumb laid along the pistol's side, forward)
                for q, to in ((1, fwd * .93 + palm * .36 - side * .02), (2, fwd * .97 - palm * .10 - side * .20)):
                    d = J[q][1] - J[q][0]; d /= np.linalg.norm(d); to = to / np.linalg.norm(to); ax = np.cross(d, to); M = rot(ax, np.arctan2(np.linalg.norm(ax), d @ to)); c = J[q][0].copy(); w_ = X[:, ids[q:]].sum(1)[:, None]; V[:] = V + ((V - c) @ M.T + c - V) * w_
                    for m in range(q, 3): J[m] = (c + M @ (J[m][0] - c), c + M @ (J[m][1] - c)); jo['finger%d-%d%s' % (n, m + 1, s)] = J[m]
    return V, jo, B, X
@lru_cache(None)
def rest():
    """-> {bone: its joint in the pose he is made in}"""
    V, jo, *_ = body(); r = {'hips': (0, .955, -.015), 'spine': (0, 1.04, -.03), 'chest': (0, 1.215, -.045), 'neck': fit.NECK0, 'head': jo['head'][0]}
    for s, m, q in (('L', '.L', L), ('R', '.R', R_)):
        r.update({'clav' + s: np.array([.03, 1.455, .0]) * q, 'sho' + s: fit.SHO * q, 'ua' + s: fit.SHO * q, 'fa' + s: fit.ELB_B * q, 'fat' + s: (fit.ELB_B + fit.WRI_B) / 2 * q, 'slv' + s: fit.ELB_B * q, 'hand' + s: fit.WRI_B * q, 'hip' + s: fit.HIP * q, 'th' + s: fit.HIP * q, 'knee' + s: fit.KNE * q, 'sh' + s: fit.KNE * q, 'ft' + s: fit.ANK * q})
        b = jo['foot' + m][1]; a = fit.ANK * q; d = np.array([b[0] - a[0], 0, b[2] - a[2]]); d *= .112 / np.linalg.norm(d); r['toe' + s] = np.array([a[0] + d[0], .022, a[2] + d[2]])   # (the ball of the foot, seven tenths of the way along it)
    kn = lambda j, s: np.mean([jo['finger%d-%d%s' % (n, j, s)][0] for n in (2, 3, 4, 5)], 0)
    r.update({'f1L': kn(1, '.L'), 'f2L': kn(2, '.L'), 'thumb': jo['finger1-2.L'][0], 'trig': jo['finger2-1.R'][0], 'gun': jo['wrist.R'][0], 'slide': jo['wrist.R'][0], 'bow': np.array([-.077, .986, .16]), 'knot': np.array([0, 1.7235, -.1075])})
    for n, x, z in (('skFL', .1, .1), ('skFR', -.1, .1), ('skBL', .1, -.11), ('skBR', -.1, -.11)): r[n] = np.array([x, 1.0, z])
    return {k: np.asarray(v, float) for k, v in r.items()}
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
@lru_cache(None)
def skin():
    """MakeHuman's weights as ours: (its points, our bones)"""
    V, jo, B, X = body(); W = np.zeros((len(V), NB)); r = rest()
    def to(b, name, k=1.0): W[:, ID[name]] += X[:, B.index(b)] * k
    for b in B:
        s = b[-1] if b[-2:-1] == '.' else ''; n = b.split('.')[0]
        if any(n.startswith(q) for q in fit.GROUPS['head']): to(b, 'head')
        elif n == 'neck01': to(b, 'neck', .45); to(b, 'chest', .55)
        elif n.startswith('neck'): to(b, 'neck')
        elif n in ('spine01', 'spine02', 'breast'): to(b, 'chest')
        elif n.startswith('spine'): to(b, 'spine')
        elif n in ('root', 'pelvis'): to(b, 'hips')
        elif n in ('clavicle', 'shoulder01'): to(b, 'clav' + s)
        elif n == 'upperarm01': to(b, 'sho' + s, .5); to(b, 'ua' + s, .5)
        elif n == 'upperarm02': to(b, 'ua' + s)
        elif n == 'lowerarm01': to(b, 'fa' + s)
        elif n == 'lowerarm02': to(b, 'fat' + s)
        elif n == 'upperleg01': to(b, 'hip' + s, .5); to(b, 'th' + s, .5)
        elif n == 'upperleg02': to(b, 'th' + s)
        elif n.startswith('lowerleg'): to(b, 'sh' + s)
        elif n == 'foot': to(b, 'ft' + s)
        elif n.startswith('toe'): to(b, 'toe' + s)
        elif s == 'L' and n.startswith('finger1') and n != 'finger1-1': to(b, 'thumb')
        elif s == 'L' and n.startswith('finger') and n[6] in '2345': to(b, 'f1L' if n.endswith('-1') else 'f2L')
        elif s == 'R' and n.startswith('finger2'): to(b, 'trig')
        else: to(b, 'hand' + s)
    # the knees: half of the turn for what is near them
    for s, q in (('L', L), ('R', R_)):
        side = np.sign(V[:, 0]) == q[0]; k = np.exp(-((V[:, 1] - fit.KNE[1]) / .045) ** 2) * side * (W[:, ID['th' + s]] + W[:, ID['sh' + s]]) * .75; tot = np.maximum(W[:, ID['th' + s]] + W[:, ID['sh' + s]], 1e-9)
        for b in ('th', 'sh'): W[:, ID[b + s]] *= 1 - np.minimum(k / tot, 1)
        W[:, ID['knee' + s]] += k
    lost = W.sum(1) < .5; W[lost] = 0; W[lost, ID['head']] = 1; return W / W.sum(1, keepdims=True)
if __name__ == '__main__':
    import view as VW, cv2; from place import O
    V, jo, B, X = body(); F = H.read()[2][H.group('body')]; print(NB, 'bones'); print({k: tuple(np.round(v, 3)) for k, v in rest().items() if k in ('head', 'handR', 'gun', 'f1L', 'f2L', 'thumb', 'trig', 'toeL', 'faR')})
    VW.start(12); VW.put(V, F, VW.clay()); c = rest()['handR'] + [0, -.02, .05]; a = [VW.shot(c + np.array(d), c, 26, 520, 520) for d in ((.55, .1, .1), (-.55, .1, .1), (0, .1, .6), (0, .6, .1))]; c = rest()['handL'] + [0, -.02, .05]; b = [VW.shot(c + np.array(d), c, 26, 520, 520) for d in ((.55, .1, .1), (-.55, .1, .1), (0, .1, .6), (0, .6, .1))]
    cv2.imwrite(O + 'hands.jpg', np.vstack([np.hstack(a), np.hstack(b)]), [1, 90])
