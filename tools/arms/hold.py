"""쥐는 자세: 손의 자리는 정해 준 데서 조금만 움직이고, 손가락과 엄지는 각도를 모두 대 보고 가장 잘 닿는 것을 고른다"""
from fit import *
from scipy.ndimage import map_coordinates
SINK = np.full(len(XU), .0012); SINK[own(['wrist'] + ['metacarpal%d' % k for k in range(1, 5)] + ['finger1-1']) > .5] = .007; SINK[own(['finger%d-1' % f for f in range(2, 6)]) > .5] = .0035; SINK[own('finger1-2') > .5] = .002
BN = lambda f: [S('finger%d-%d' % (f, k)) for k in (1, 2, 3)]
def rots(a, t):
    """축 하나, 각도 여럿 -> (N, 3, 3)"""
    c, s = np.cos(t), np.sin(t); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]]); return np.eye(3)[None] + s[:, None, None] * K[None] + (1 - c)[:, None, None] * (K @ K)[None]
class Digit:
    """손가락 하나: 각도 여럿을 한꺼번에"""
    def __init__(s, f):
        s.f = f; s.b = BN(f); s.i = np.where(own(['finger%d-%d' % (f, k) for k in (1, 2, 3)]) > .5)[0]; s.X = XU[s.i]; s.w = np.stack([WU[s.i, IX[b]] for b in s.b], 1); s.rest = 1 - s.w.sum(1); s.sink = SINK[s.i]
        inv = np.full(len(XU), -1); inv[s.i] = np.arange(len(s.i)); s.pad = [inv[PAD[(f, k)]] for k in (1, 2, 3)] if f > 1 else [np.zeros(0, int), inv[PAD['t2']], inv[PAD['t3']]]; s.pad = [q[q >= 0] for q in s.pad]
    def mats(s, A):
        """A: (N, 5) = [굽힘1, 벌림1, 비틂1, 굽힘2, 굽힘3] 도"""
        r = np.radians(A); ax = [AX[b] for b in s.b]; R1 = rots(ax[0][1], r[:, 1]) @ rots(ax[0][0], r[:, 0]) @ rots(ax[0][2], r[:, 2]); h = [J[b][0] for b in s.b]; t1 = h[0] - R1 @ h[0]
        r2 = rots(ax[1][0], r[:, 3]); t2 = h[1] - r2 @ h[1]; R2 = R1 @ r2; T2 = np.einsum('nij,nj->ni', R1, t2) + t1; r3 = rots(ax[2][0], r[:, 4]); t3 = h[2] - r3 @ h[2]; R3 = R2 @ r3; T3 = np.einsum('nij,nj->ni', R2, t3) + T2; return [(R1, t1), (R2, T2), (R3, T3)]
    def pts(s, A):
        Y = np.repeat((s.X * s.rest[:, None])[None], len(A), 0)
        for k, (R, t) in enumerate(s.mats(A)): Y += s.w[None, :, k, None] * (np.einsum('nij,mj->nmi', R, s.X) + t[:, None])
        return Y
DG = {f: Digit(f) for f in range(1, 6)}
class Hold:
    def __init__(s, V, F, c, r=.13): s.sol = Solid(V, F, np.asarray(c), r)
    def d(s, P): q = (P.reshape(-1, 3) - s.sol.g.o) / s.sol.g.h; return map_coordinates(s.sol.a, q.T[::-1], order=1, mode='nearest').reshape(P.shape[:-1])
    def digit(s, f, R, t, w=(.3, 1., 1.3), nat=None, trig=None, ab=(0.,), tw=(0.,), lo=None, hi=None, fine=2, ban=None):
        D_ = DG[f]
        if f > 1: g = [np.arange(-6, 86, 11.), np.array(ab, float), np.zeros(1), np.arange(-2, 100, 13.), np.arange(-2, 64, 13.)]; lo = np.array([-8, -14, 0, -4, -4]) if lo is None else lo; hi = np.array([86, 14, 0, 104, 66]) if hi is None else hi; st = np.array([11, 6, 0, 13, 13.])
        else: g = [np.arange(-20, 46, 13.), np.arange(-12, 52, 12.), np.array([-18, 0, 18.]), np.array([-5, 15, 35.]), np.array([-10, 12, 34.])]; lo = np.array([-25, -20, -35, -15, -20]) if lo is None else lo; hi = np.array([48, 55, 35, 50, 60]) if hi is None else hi; st = np.array([13, 12, 18, 20, 22.])
        nat = np.asarray(nat if nat is not None else ([48, 0, 0, 55, 30] if f > 1 else [8, 22, 0, 15, 12]), float); A = np.stack(np.meshgrid(*g, indexing='ij'), -1).reshape(-1, 5); best = None
        for q in range(fine + 1):
            A = A[((A >= lo - .01) & (A <= hi + .01)).all(1)]; Y = D_.pts(A) @ R.T + t; d = s.d(Y); e = np.zeros(len(A)); p = np.minimum(d + D_.sink, 0) * 1000; e += .5 * (p * p).mean(1) * (12 if f > 1 else 9) + .02 * p.min(1) ** 2 * 6
            for k in range(3):
                if len(D_.pad[k]) and w[k]: c = np.clip(d[:, D_.pad[k]] - GL + D_.sink[D_.pad[k]] * .5, 0, .025) * 1000; e += w[k] * (c * c).mean(1) * .12
            if trig is not None: tip = Y[:, D_.pad[2]].mean(1); e += (((tip - trig) * 1000) ** 2).sum(1) * .10
            if ban is not None: e += ban(A, Y)
            e += (((A - nat) / np.array([45, 12, 30, 45, 30])) ** 2).sum(1) * .5 + ((A[:, 4] - A[:, 3] * .55) / 22) ** 2 * (.6 if f > 1 else 0); i = int(e.argmin())
            if best is None or e[i] < best[0]: best = (float(e[i]), A[i].copy())
            if q < fine: st = st * .45; off = np.stack(np.meshgrid(*[np.array([-1, 0, 1.]) * x if x else np.zeros(1) for x in st], indexing='ij'), -1).reshape(-1, 5); A = best[1] + off
        return best
    def palm(s, R, t, w): 
        i = HAND; d = s.d(XU[i] @ R.T + t); p = np.minimum(d + SINK[i], 0) * 1000; e = .5 * (p * p).mean() * 14 + .1 * p.min() ** 2
        for k, v in w.items(): c = np.clip(s.d(XU[PAD[k]] @ R.T + t) - GL + .003, 0, .03) * 1000; e += v * (c * c).mean() * .12
        return e
    def solve(s, R, t, wp={'web': .5, 'palm': 1., 'heel': .35}, fs=(2, 3, 4, 5), opt=None, th=None, passes=2, step=(.004, 5.), say='', keep=1.):
        """자리를 조금씩 옮겨 보며 모두 합친 값이 가장 작은 곳"""
        opt = opt or {}; pc = XU[PAD['palm']].mean(0); R0, c0 = R, R @ pc + t; t_ = time.time()
        def ev(u, fine=0):
            R1 = rv(np.radians(u[3:])) @ R0; t1 = c0 + u[:3] - R1 @ pc; e = s.palm(R1, t1, wp) + keep * ((u[:3] / .008) ** 2).sum() * .5 + keep * ((u[3:] / 12) ** 2).sum() * .5; a = {}
            for f in fs: q = s.digit(f, R1, t1, fine=fine, **opt.get(f, {})); e += q[0]; a[f] = q[1]
            if th is not None: q = s.digit(1, R1, t1, fine=fine, **th); e += q[0]; a[1] = q[1]
            return e, a, R1, t1
        u = np.zeros(6); b = ev(u, 1)[0]; e0 = b; sm, sr = step
        for _ in range(passes):
            for k in range(6):
                for sg in (1, -1):
                    v = u.copy(); v[k] += sg * (sm if k < 3 else sr); e = ev(v, 1)[0]
                    if e < b - 1e-6: u, b = v, e; break
            sm *= .55; sr *= .55
        e, a, R1, t1 = ev(u, 2); ang = {}
        for f, q in a.items(): ang[S('finger%d-1' % f)] = tuple(q[:3]); ang[S('finger%d-2' % f)] = (q[3], 0, 0); ang[S('finger%d-3' % f)] = (q[4], 0, 0)
        d = s.d(lbs(XU, WU, chain(ang)) @ R1.T + t1); near = {'%s' % ''.join(str(x) for x in (k if isinstance(k, tuple) else (k,))): round(float(np.clip(d[v], -.02, .05).mean() * 1000), 1) for k, v in PAD.items()}
        print(say, '%.1f -> %.1f' % (e0, e), 'u', np.round(u[:3] * 1000, 1), np.round(u[3:], 1), near, '깊이 %.1f' % (-d.min() * 1000), {f: [int(round(x)) for x in q] for f, q in a.items()}, '%.1fs' % (time.time() - t_)); return dict(R=R1, t=t1, ang=ang, e=e)
HAND = np.where((own(['wrist'] + ['metacarpal%d' % k for k in range(1, 5)]) > .6) & (XU[:, 2] > .005))[0]
def body(p, el=None, most=38.):
    """온 손: 아래팔은 el 쪽으로, 손목은 most 도까지만 꺾임"""
    q = dict(p); Rf = None
    if el is not None:
        e = nz(-((np.asarray(el) - p['t']) @ p['R'])); an = np.degrees(np.arccos(np.clip(e[2], -1, 1))); q['want'] = an
        if an > most: ax = nz(np.cross([0, 0, 1.], e)); e = rot(ax, np.radians(most)) @ np.array([0, 0, 1.]); el = p['t'] - (p['R'] @ e) * .3
    return full(q, el), q.get('want')
MID = (XU[PAD[(3, 1)]].mean(0) + XU[PAD['palm']].mean(0)) / 2
def grip(top, back, L, ph, half, dn=.030, fwd=0., tilt=0.):
    """권총 손잡이: top 손잡이가 총몸에서 나오는 곳의 한가운데, L 뒤로 기운 각, ph 손바닥이 보는 각, half (옆, 앞뒤)의 반, dn 가운뎃손가락의 높이"""
    Lh = np.radians(L - tilt); L, p = np.radians(L), np.radians(ph); a = np.array([0, -np.cos(L), np.sin(L)]); y = np.array([-np.cos(p), 0, -np.sin(p)]); R = frame(np.array([0, -np.cos(Lh), np.sin(Lh)]), y); c = np.asarray(top, float) + a * dn; n = R[:, 1]; dep = half[0] * abs(n[0]) + half[1] * np.linalg.norm(n[1:]) - .35 * min(half)
    h = np.array([J[S('finger3-1')][0][0], MID[1], MID[2] - fwd]); return R, c - n * dep - R @ h
def frame(x, y): x = nz(np.array(x, float)); y = np.array(y, float); y = nz(y - x * (x @ y)); return np.stack([x, y, np.cross(x, y)], 1)
def pic(V, F, hands, c, name, es=((-1, .25, .35), (1, .2, .2), (-.35, .8, 1), (.1, .1, -1)), W=420, r=.55, fov=30):
    import cv2; im = np.hstack([ray.shot([(V, F, (.36, .37, .4), False)] + [(Y, F1, col) for Y, col in hands], ray.cam(c + np.array(e) * r / np.linalg.norm(e), c, (0, 1, 0), fov), W, W, ao=12) for e in es]); cv2.imwrite(name, im); return im
def slices(g, V, F, c, name):
    """총의 단면 치수: 높이마다 옆과 앞뒤"""
    m = trimesh.Trimesh(V, F, process=False)
    for y in c:
        s = m.section((0, 1, 0), (0, y, 0)); 
        if s is None: print(y, '-'); continue
        P = np.asarray(s.vertices); print('%s y %.3f' % (g, y), 'x', np.round([P[:, 0].min(), P[:, 0].max()], 4), 'z', np.round([P[:, 2].min(), P[:, 2].max()], 4))
if __name__ == '__main__':
    g = 'rifle'; V, F = ray.gun(g); H = [np.array(h[:3]) for h in json.load(open('w/%s.json' % g))['hands']]; print(H, MID, XU[PAD['palm']].mean(0))
    k = (V[:, 2] > .06) & (V[:, 2] < .2) & (V[:, 1] < -.045) & (np.abs(V[:, 0]) < .03)
    for y in np.arange(-.14, -.045, .01): q = V[k & (np.abs(V[:, 1] - y) < .006)]; print('%.3f' % y, len(q), np.round([q[:, 0].min(), q[:, 0].max(), q[:, 2].min(), q[:, 2].max()], 4) if len(q) else '')
