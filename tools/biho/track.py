"""궤도: 마디 하나의 모양, 마디가 지나가는 길, 짓는 중에 늘어놓아 보기.

마디의 좌표: x 가로(바깥이 +), y 바퀴 쪽이 +(핀의 축이 0), z 나아가는 쪽. 조각마다 두 갈래: 'shoe'는 마디의 몸(핀 사이의 가운데가 원점), 'horn'은 이웃 마디와 잇는 양 끝의 이음쇠(이음의 가운데가 원점).
게임의 셰이더는 갈래마다 핀 둘의 자리를 길에서 찾아 그 가운데와 방향으로 놓습니다(place와 똑같음)."""
from hold import *
from form import *

PIN = 0.026                                                           # 이음의 가운데에서 핀까지
HK = {'shoe': PITCH / 2 - PIN, 'horn': PIN}                             # 갈래마다의 반길이
UNDER_ = 0.045                                                        # 핀의 축에서 땅까지
OVER = TRACK_T - UNDER_                                               # 핀의 축에서 바퀴가 닿는 면까지
N = 256                                                               # 길을 나눈 수


def link():
    """[(조각, 재질, 갈래)]"""
    ps = []
    h = HK['shoe']
    add = lambda p, m='link', k='shoe': ps.append((p, m, k))
    # 핀이 지나는 두 통
    for s in (1, -1):
        add(cyl(0.0225, 0.352, 'x', 0.003, 14).at(0, 0, s * h))
    # 몸판: 가운데가 막히고 양 끝에 창이 난 판
    w, d = 0.348, h * 2 - 0.018
    win = lambda c: [(c - 0.019, -d * 0.36), (c + 0.019, -d * 0.36), (c + 0.019, d * 0.36), (c - 0.019, d * 0.36)]
    plate_ = prism([(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)], 0.026, [win(0.146), win(-0.146)], b=0.003, axis='y').at(0, -0.004, 0)
    add(plate_)
    # 땅에 닿는 여덟모 고무와 그 쇠 테
    oct_ = lambda a, c, k: [(-a + k, -c), (a - k, -c), (a, -c + k), (a, c - k), (a - k, c), (-a + k, c), (-a, c - k), (-a, -c + k)]
    a, c = 0.120, 0.0615
    top = [(x, -0.012, z) for x, z in oct_(a, c, 0.030)]
    mid = [(x, -0.038, z) for x, z in oct_(a - 0.003, c - 0.003, 0.030)]
    bot = [(x, -UNDER_, z) for x, z in oct_(a - 0.010, c - 0.010, 0.028)]
    add(solid(loft([top, mid, bot], smooth=30)), 'pad')
    add(prism(oct_(a + 0.010, c + 0.005, 0.032), 0.016, [oct_(a + 0.0005, c - 0.0005, 0.030)], b=0.003, axis='y').at(0, -0.020, 0))
    # 바퀴가 구르는 안쪽 고무 둘
    for s in (1, -1):
        add(box(0.110, 0.012, 0.098, 0.004).at(s * 0.098, OVER - 0.006, 0), 'pad')
    # 가운데의 길잡이 이빨
    t = lambda y, x, z: [(-x, y, -z), (x, y, -z), (x, y, z), (-x, y, z)]
    add(solid(bevel(loft([t(0.000, 0.032, 0.044), t(0.030, 0.026, 0.038), t(OVER + 0.055, 0.013, 0.022), t(OVER + 0.078, 0.008, 0.013)], smooth=30), 0.004, angle=35)), 'guide')
    # 이음쇠: 두 핀을 품는 둥근 상자, 가운데의 쐐기 볼트
    for s in (1, -1):
        q = [(PIN + 0.026 * math.cos(u), 0.026 * math.sin(u)) for u in np.linspace(-math.pi / 2, math.pi / 2, 7)] + [(-PIN + 0.026 * math.cos(u), 0.026 * math.sin(u)) for u in np.linspace(math.pi / 2, 3 * math.pi / 2, 7)]
        p = prism([(y, z) for z, y in q], 0.040, b=0.005, axis='x')                       # (축 'x': 첫째가 y, 둘째가 z)
        add(solid(p).at(s * 0.200, 0, 0), 'link', 'horn')
        for e in (1, -1):
            add(lathe([(0, 0.0), (0.0125, 0.0), (0.0145, -0.002), (0.0145, -0.010), (0, -0.010)], 12, 'x', smooth=34).scale(s, 1, 1).at(s * 0.2215, 0, e * PIN), 'pin', 'horn')
        add(box(0.020, 0.012, 0.024, 0.002).at(s * 0.200, -0.030, 0), 'link', 'horn')
        add(hexbolt(0.0085, 0.008, False).rot('x', 90).at(s * 0.200, -0.036, 0), 'pin', 'horn')
    return [(solid(p), m, k) if m != 'none' else (p, m, k) for p, m, k in ps]


def path(n=N):
    """핀의 축이 지나는 닫힌 길: 고르게 나눈 (z, y) n개와 길이. 나아가는 쪽이 +: 땅에서는 뒤로, 위에서는 앞으로."""
    c = lambda q, r: (np.array(q, float), r)
    wr = WHEEL_R + OVER
    rear, front = c((WHEEL_Z[5], WHEEL_Y), wr), c((WHEEL_Z[0], WHEEL_Y), wr)
    idl, spr = c(IDLER, IDLER_R + OVER), c(SPROCKET, SPR)
    # 돌아가는 쪽: 위에서 보면 모두 같은 쪽(안쪽이 왼편이 아니라 오른편)으로 감김
    def tan(a, b_):
        """두 원의 바깥 접선(길의 오른쪽에 원이 있음): 닿는 두 점."""
        (p, r), (q, s) = a, b_
        d = q - p
        L = np.linalg.norm(d)
        d = d / L
        k = (r - s) / L
        m = np.array([-d[1], d[0]])                                   # 나아가는 쪽의 왼편(밖)
        nn = d * k + m * math.sqrt(1 - k * k)
        return p + nn * r, q + nn * s
    def arc(ci, a, e):
        """원을 따라 a에서 e까지(시계 방향: z가 오른쪽, y가 위일 때)."""
        p, r = ci
        t0, t1 = math.atan2(*(a - p)[::-1]), math.atan2(*(e - p)[::-1])
        while t1 > t0 + 1e-9:
            t1 -= 2 * math.pi
        if t0 - t1 > math.radians(300):                                # (받침 바퀴 위에서 거의 곧게 지나는 곳)
            return [a, e]
        k = max(2, int(abs(t1 - t0) * r / 0.004))
        return [p + r * np.array([math.cos(t), math.sin(t)]) for t in np.linspace(t0, t1, k)]
    def line(a, e, dip=0.0):
        k = max(2, int(np.linalg.norm(e - a) / 0.004))
        return [a + (e - a) * t - np.array([0, dip * 4 * t * (1 - t)]) for t in np.linspace(0, 1, k)]
    seq = [front, rear, idl] + [c(q, ROLLER_R + OVER) for q in ROLLERS[::-1]] + [spr]
    tn = [tan(seq[i], seq[(i + 1) % len(seq)]) for i in range(len(seq))]
    dips = [0, 0, 0.010, 0.016, 0.016, 0.012, 0]
    out = []
    for i in range(len(seq)):
        out += arc(seq[i], tn[i - 1][1], tn[i][0])[:-1]
        out += line(*tn[i], dips[i])[:-1]
    P = np.array(out)
    P = np.vstack([P, P[:1]])
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    s = np.arange(n) * L[-1] / n
    return np.stack([np.interp(s, L, P[:, 0]), np.interp(s, L, P[:, 1])], 1), L[-1]


def at(P, L, s):
    """길의 자리 s(m)."""
    u = (np.asarray(s, float) / L * len(P)) % len(P)
    i = np.floor(u).astype(int)
    f = (u - i)[..., None]
    return P[i % len(P)] * (1 - f) + P[(i + 1) % len(P)] * f


def place(p, kind, s, P, L, side=1):
    """마디의 조각을 길의 자리 s에 놓은 점들."""
    h = HK[kind]
    s = s + (PITCH_ if kind == 'horn' else 0.0)
    a, c = at(P, L, s - h), at(P, L, s + h)
    d = (c - a) / np.linalg.norm(c - a)
    m = (a + c) / 2
    n = np.array([d[1], -d[0]])
    q = np.empty_like(p)                                              # (마디의 +z는 길이 나아가는 쪽의 반대: 땅에 깔린 곳에서 차의 앞. 뒤집히지 않고 돌기만 함)
    q[:, 0] = side * TX + p[:, 0]
    q[:, 2] = m[0] - d[0] * p[:, 2] + n[0] * p[:, 1]
    q[:, 1] = m[1] - d[1] * p[:, 2] + n[1] * p[:, 1]
    return q


PATH, LEN = path()
LINKS = int(round(LEN / PITCH))
STEP = LEN / LINKS                                                    # 실제 마디 사이(길이를 마디 수로 나눔)
PITCH_ = STEP / 2


def laid(roll=(0.0, 0.0), links=None):
    """늘어놓은 궤도 두 줄(짓는 중에 보기와 그늘 굽기에 씀)."""
    from collections import OrderedDict
    out = []
    for p, m, k in link():
        for si, side in enumerate((1, -1)):
            co = []
            for i in (links or range(LINKS)):
                co.append(place(p.co, k, i * STEP + roll[si], PATH, LEN, side))
            fs = [tuple(f) for f in p.faces]
            n = len(p.co)
            q = Piece(np.vstack(co), [tuple(v + j * n for v in f) for j in range(len(co)) for f in fs], p.smooth)
            out.append(dict(p=q, mat=m, bone='none', share=None, tag='track', uv=None, skin=None, sym=None))
    return out


def build(b):
    pass


if __name__ == '__main__':
    print('길이 %.3f m, 마디 %d, 사이 %.4f m (본디 %.4f)' % (LEN, LINKS, STEP, PITCH))
    ps = link()
    print('마디 하나의 삼각형', sum(sum(len(f) - 2 for f in p.faces) for p, _, _ in ps))
