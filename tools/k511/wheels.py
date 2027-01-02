"""바퀴 열 개: 앞바퀴 한 짝(가운데가 볼록한 원판)과 뒤의 겹바퀴 한 벌(바깥 원판이 깊이 들어간 것). 축은 x, 바깥이 +x."""
from hold import *
from form import *

LUGS = 42                                                             # 한쪽 어깨의 고무 토막 수
DEPTH = 0.0155                                                        # 홈의 깊이


def tyre(back=True):
    """타이어 하나: 몸통과, 좌우 어깨에서 어긋나게 물린 고무 토막들(군용 차의 앞뒤가 없는 무늬)."""
    w = TW / 2
    r = R - DEPTH
    half = [(RIM + 0.0010, 0.0780), (RIM + 0.0080, 0.0930), (RIM + 0.0200, 0.1010), (RIM + 0.0330, 0.1050), (RIM + 0.0360, 0.1095), (RIM + 0.0410, 0.1100), (RIM + 0.0440, 0.1085), (0.3580, 0.1230), (0.3600, 0.1262), (0.3650, 0.1265), (0.3680, 0.1252),
            (0.3950, w - 0.0012), (0.4150, w), (0.4350, w - 0.0016), (0.4560, 0.1235), (0.4740, 0.1140), (r - 0.0060, 0.1010), (r - 0.0008, 0.0860), (r, 0.0600), (r + 0.0010, 0.0)]
    prof = half + [(a, -b) for a, b in half[-2::-1]] + [(RIM - 0.010, -0.070), (RIM - 0.010, 0.070)]
    body = lathe(prof, 84, 'x', close=True, smooth=46)
    # 토막 하나(오른쪽 어깨): 옆벽을 타고 내려온 뿌리에서 가운데를 조금 넘는 둥근 끝까지. 위에서 보면 비스듬히 좁아짐
    out = []
    da = 2 * math.pi / LUGS
    for s in (1, -1):
        for i in range(LUGS):
            a = (i + (0.5 if s < 0 else 0.0)) * da
            k = 0.018 * s * math.sin(i * 2.4)                          # (조금씩 다르게)
            rows = []
            # (x, 반폭(각의 몫), 겉 반지름, 밑 반지름)
            for x, hw, ro, ri in ((0.1235, 0.235, 0.4555, 0.4460), (0.1180, 0.250, 0.4790, 0.4560), (0.1060, 0.255, R - 0.0080, 0.4700), (0.0950, 0.255, R - 0.0022, 0.4820), (0.0700, 0.265, R, r - 0.004), (0.0330, 0.275, R + 0.0006, r - 0.004), (0.0060, 0.265, R + 0.0008, r - 0.004), (-0.0100, 0.150, R + 0.0008, r - 0.004)):
                sk = k * 0.1 + 0.020 * (x - 0.05) / 0.07 * (1 if s > 0 else -1)
                rows.append([(s * x, q * math.cos(a + sk + u * hw * da), q * math.sin(a + sk + u * hw * da)) for u, q in ((-1.12, ri), (-1.0, ro - 0.0022), (-0.88, ro), (0.88, ro), (1.0, ro - 0.0022), (1.12, ri))])
            out.append(solid(loft(rows, smooth=32)))
    return [(body, 'tyre'), (join(out), 'tyre')]


def rim(disc, hub):
    """테: 바깥의 접힌 턱, 통, 안쪽 턱. disc와 hub는 단면."""
    q = [(RIM + 0.0040, 0.0790), (RIM + 0.0150, 0.0860), (RIM + 0.0190, 0.0935), (RIM + 0.0175, 0.0990), (RIM + 0.0110, 0.1010), (RIM + 0.0030, 0.0985), (RIM - 0.0030, 0.0900), (RIM - 0.0080, 0.0780), (RIM - 0.0105, 0.0740), (RIM - 0.0150, 0.0725), (RIM - 0.0190, 0.0690), (RIM - 0.0250, 0.0500), (RIM - 0.0265, 0.0300),
         (RIM - 0.0265, -0.0700), (RIM - 0.0060, -0.0900), (RIM + 0.0150, -0.0960), (RIM + 0.0150, -0.0880), (RIM - 0.0140, -0.0740), (RIM - 0.0140, 0.0620)]
    return lathe(q, 72, 'x', close=True, smooth=38)


def holes(n, r, w, h, a0=0.0):
    """원둘레에 놓은 길쭉한 손구멍 n개."""
    o = []
    for i in range(n):
        a = math.radians(a0 + 360.0 * i / n)
        o.append([(r * math.cos(a) + u * math.cos(a) - v * math.sin(a), r * math.sin(a) + u * math.sin(a) + v * math.cos(a)) for u, v in slot2(h, w, k=5)])
    return o


def bowl(rings, hole, n=72, t=0.0100):
    """구멍이 뚫린 오목하거나 볼록한 원판: rings [(반지름, x)]을 따라 휘게 한 판. hole: (수, 반지름, 너비, 높이, 처음 각).
    둘레와 구멍의 점에 동심원의 점을 더해 삼각형으로 나누고(들로네), 겉과 속 두 장을 둘레와 구멍에서 막음."""
    from scipy.spatial import Delaunay
    q = np.array(rings, float)[::-1]
    r1, r0 = q[0, 0], q[-1, 0]
    loops = [disc2(r0, n), disc2(r1, 36)[::-1]] + [h[::-1] for h in holes(*hole)]
    pts, edge = [], []
    for lp in loops:
        k = len(pts)
        pts += [tuple(v) for v in lp]
        edge += [(k + i, k + (i + 1) % len(lp)) for i in range(len(lp))]
    rim_ = len(pts)
    H = [np.array(h) for h in holes(*hole)]
    far = lambda x, y, d: all(np.hypot(h[:, 0] - x, h[:, 1] - y).min() > d for h in H) and not any(inside(h, x, y) for h in H)
    for r in np.linspace(r1, r0, 11)[1:-1]:
        m = int(2 * math.pi * r / 0.019)
        for i in range(m):
            a = 2 * math.pi * (i + 0.5 * (int(r * 1000) % 2)) / m
            x, y = r * math.cos(a), r * math.sin(a)
            if far(x, y, 0.0085):
                pts.append((x, y))
    P = np.array(pts)
    T = Delaunay(P).simplices
    c = P[T].mean(1)
    k = np.hypot(c[:, 0], c[:, 1]) > r1 * 0.995
    k &= np.array([not any(inside(h, x, y) for h in H) for x, y in c])
    T = T[k]
    ar = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    T = T[np.abs(ar) > 1e-9]
    ar = ar[np.abs(ar) > 1e-9]
    T[ar < 0] = T[ar < 0][:, ::-1]
    x = np.interp(np.hypot(P[:, 0], P[:, 1]), q[:, 0], q[:, 1])
    f = lambda o: np.column_stack([x + o, P[:, 0], P[:, 1]])          # (y, z)면이 원판
    co = np.vstack([f(t / 2), f(-t / 2)])
    N = len(P)
    fs = [tuple(v) for v in T] + [tuple(N + v for v in w[::-1]) for w in T] + [(a, a + N, b + N, b) for a, b in edge]
    return solid(Piece(co, fs, 38))


def inside(h, x, y):
    """점이 다각형 안에 있는지."""
    a, b = h, np.roll(h, -1, 0)
    k = (a[:, 1] > y) != (b[:, 1] > y)
    return bool((k & (x < (b[:, 0] - a[:, 0]) * (y - a[:, 1]) / np.where(b[:, 1] == a[:, 1], 1e-12, b[:, 1] - a[:, 1]) + a[:, 0])).sum() % 2)


def nuts(n, r, x, a0=0.0, s=0.0155, h=0.0200):
    nut = loft([[(q * math.cos(t), q * math.sin(t), z) for t in [2 * math.pi * i / 6 for i in range(6)]] for q, z in ((s, 0.0), (s, h * 0.80), (s * 0.84, h))]) + lathe([(s * 1.5, -0.001), (s * 1.45, 0.0035), (s * 1.10, 0.0055), (0, 0.0055)], 16) + cyl(s * 0.52, h * 0.5, n=12, b=0.0012).at(0, 0, h * 1.12)
    return join([nut.copy().rot('z', i * 23.0).rot('y', 90).at(*v) for i, v in enumerate(around(n, r, 'x', a0, (x, 0, 0)))])


def front():
    ps = tyre()
    ps.append((rim(None, None), 'wheel'))
    # 원판: 테의 안쪽에서 시작해 바깥으로 볼록
    ps.append((bowl([(RIM - 0.0245, 0.0120), (0.2420, 0.0300), (0.2200, 0.0480), (0.1950, 0.0600), (0.1700, 0.0660), (0.1500, 0.0690), (0.0820, 0.0700)], (6, 0.2130, 0.078, 0.034, 30)), 'wheel'))
    ps.append((lathe([(0.1620, 0.0690), (0.1610, 0.0770), (0.1560, 0.0790), (0.1000, 0.0800), (0.0985, 0.0700)], 48, 'x', close=True), 'wheel'))
    ps.append((nuts(6, 0.1290, 0.0785, 0.0), 'nut'))
    # 축통과 구동 덮개
    ps.append((lathe([(0.0950, 0.0600), (0.0950, 0.1010), (0.0925, 0.1050), (0.0860, 0.1070), (0.0860, 0.1240), (0.0840, 0.1265), (0.0560, 0.1290), (0.0530, 0.1310), (0.0520, 0.1500), (0.0490, 0.1580), (0.0410, 0.1630), (0, 0.1640)], 48, 'x', smooth=34), 'wheel'))
    ps.append((join([hexbolt(0.0078, 0.0070).rot('y', 90).at(*v) for v in around(10, 0.0720, 'x', 9, (0.1262, 0, 0))]), 'wheel'))
    ps.append((cyl(0.0180, 0.020, 'x', 0.004, 20).at(0.1700, 0, 0), 'steel'))
    # 뒤쪽: 북 모양 제동통
    ps.append((lathe([(0, -0.120), (0.190, -0.120), (0.198, -0.112), (0.204, -0.060), (0.204, -0.010), (0.190, 0.010), (0.120, 0.030), (0, 0.030)], 56, 'x', smooth=34), 'low'))
    return ps


def rear():
    """겹바퀴: 가운데(x = 0)가 바깥 타이어, 안쪽 타이어는 DX의 차이만큼 안에."""
    g = DX[0] - DX[1]
    ps = []
    for q, m in tyre():
        ps.append((q, m))
        ps.append((q.copy().scale(x=-1).at(-g, 0, 0), m))
    ps.append((rim(None, None), 'wheel'))
    ps.append((rim(None, None).scale(x=-1).at(-g, 0, 0), 'wheel'))
    # 바깥 원판: 통의 안쪽 깊이 들어가 있음
    ps.append((bowl([(RIM - 0.0245, -0.0580), (0.2400, -0.0760), (0.2180, -0.0960), (0.1900, -0.1080), (0.1600, -0.1120), (0.0850, -0.1130)], (6, 0.2100, 0.074, 0.034, 30)), 'wheel'))
    ps.append((bowl([(RIM - 0.0245, -g + 0.0580), (0.2400, -g + 0.0760), (0.2180, -g + 0.0960), (0.1900, -g + 0.1080), (0.0850, -g + 0.1130)], (6, 0.2100, 0.074, 0.034, 30)), 'low'))
    ps.append((lathe([(0.1600, -0.1080), (0.1590, -0.1000), (0.1540, -0.0980), (0.1000, -0.0970), (0.0980, -0.1080)], 48, 'x', close=True), 'wheel'))
    ps.append((nuts(6, 0.1270, -0.0985, 0.0), 'nut'))
    ps.append((lathe([(0.0920, -0.1100), (0.0920, -0.0560), (0.0900, -0.0520), (0.0900, -0.0420), (0.0880, -0.0390), (0.0620, -0.0370), (0.0590, -0.0340), (0.0560, 0.0060), (0.0500, 0.0150), (0.0380, 0.0190), (0, 0.0200)], 48, 'x', smooth=34), 'wheel'))
    ps.append((join([hexbolt(0.0078, 0.0070).rot('y', 90).at(*v) for v in around(8, 0.0750, 'x', 0, (-0.0395, 0, 0))]), 'wheel'))
    ps.append((cyl(0.0120, 0.012, 'x', 0.003, 16).at(0.0230, 0, 0), 'steel'))
    ps.append((lathe([(0.0, -g - 0.0900), (0.190, -g - 0.0900), (0.200, -g - 0.0820), (0.204, -g + 0.0300), (0.196, -g + 0.0500), (0.120, -g + 0.0700), (0.120, -0.1160), (0, -0.1160)], 56, 'x', smooth=34), 'low'))
    return ps


def build(b):
    f = front()
    b.same([(p, m) for p, m in f], [((FX, AY, FZ), False), ((-FX, AY, FZ), True)], ['wheel_fl', 'wheel_fr'], 'front')
    r = rear()
    b.same([(p, m) for p, m in r], [((DX[0], AY, MZ), False), ((-DX[0], AY, MZ), True), ((DX[0], AY, RZ), False), ((-DX[0], AY, RZ), True)], ['wheel_ml', 'wheel_mr', 'wheel_rl', 'wheel_rr'], 'rear')
