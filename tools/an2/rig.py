"""움직이는 부위(뼈)의 이름, 축, 그리고 자세를 만드는 계산. 게임(an2art.gd)이 이것과 똑같이 계산합니다.

자세(pose)의 값:
  spin 프로펠러 각(도)   rud 방향타   elev 승강타   ail 에일러론   flap 플랩(0..40도)   slat 슬랫(0..1)
  squat 앞다리가 눌린 깊이(m, 왼쪽과 오른쪽)   roll 바퀴 각(도)   tail 꼬리바퀴가 눌린 깊이(m)   cast 꼬리바퀴가 돈 각   troll 꼬리바퀴 각
  door 문(0..1)   gun 왼쪽과 오른쪽 총의 (좌우, 위아래, 밀림 m)   head 두 조종사 머리의 각
"""
import math
import numpy as np
import form
from form import UP, LO, TP, HINGE, FLAP

NAMES = ['body', 'prop', 'rudder', 'elev_l', 'elev_r', 'ail_l', 'ail_r', 'flapu_l', 'flapu_r', 'flapl_l', 'flapl_r', 'slat_l', 'slat_r',
         'leg_l', 'leg_r', 'oleo_l', 'oleo_r', 'rod_l', 'rod_r', 'wheel_l', 'wheel_r', 'tfork', 'twheel', 'door', 'guny_l', 'guny_r', 'gunp_l', 'gunp_r', 'head_l', 'head_r']
IDX = {n: i for i, n in enumerate(NAMES)}

_u = lambda v: np.asarray(v, float) / np.linalg.norm(v)


def _axis():
    """축들: (지나는 점, 방향)."""
    import gear
    import body
    A = {}
    A['prop'] = (np.array([0, 0, form.PROP]), np.array([0, 0, 1.0]))
    A['rudder'] = (np.array([0, 0, float(form.gap(0.0)) - 0.030]), _u([0, 1.0, 0.110]))
    def hinge(w, H, x0, x1, eta=0.0):
        a, b = w.place(x0, H, eta + float(w.camber(H / w.chord)) * w.chord), w.place(x1, H, eta + float(w.camber(H / w.chord)) * w.chord)
        return a, _u(b - a)
    A['elev_l'] = hinge(TP, HINGE['TP'] + 0.055, *FLAP['TP'][:2])
    A['ail_l'] = hinge(UP, HINGE['UP'] + 0.060, *FLAP['UP'][1:])
    A['flapu_l'] = hinge(UP, HINGE['UP'] + 0.020, *FLAP['UP'][:2], -0.070)
    A['flapl_l'] = hinge(LO, HINGE['LO'] + 0.020, FLAP['LO'][0], FLAP['LO'][2], -0.060)
    a, b = UP.place(1.2, 0.0, 0.0), UP.place(8.5, 0.0, 0.0)
    A['slat_l'] = (a, _u(b - a))
    A['leg_l'] = (gear.PIV[0], _u(gear.PIV[0] - gear.PIV[1]))
    A['oleo_l'] = (gear.TOP, np.array([0, 0, 1.0]))
    A['rod_l'] = (gear.LOW, np.array([0, 0, 1.0]))
    A['wheel_l'] = (gear.WHEEL, np.array([1.0, 0, 0]))
    A['tfork'] = (gear.TTOP, gear.UPW)
    A['twheel'] = (gear.TAIL, np.array([1.0, 0, 0]))
    z = body.DOOR[1]
    p, q = body.on_body(z, body.DOOR[2] + 0.1, 1, -0.02)[0], body.on_body(z, body.DOOR[3] - 0.1, 1, -0.02)[0]
    A['door'] = (p, _u(q - p))
    c = np.array([0.952, body.WIN_Y, body.GUN_Z])
    A['guny_l'] = (c, np.array([0, 1.0, 0]))
    A['gunp_l'] = (c, np.array([0, 0, 1.0]))
    import crew
    A['head_l'] = (np.array([crew.PX, crew.PY + 0.56, crew.PZ - 0.06]), np.array([0, 1.0, 0]))
    for k in list(A):
        if k.endswith('_l'):
            p, d = A[k]
            A[k[:-2] + '_r'] = (p * [-1, 1, 1], d * [-1, 1, 1])
    return A


_A = {}


def axes():
    if not _A:
        _A.update(_axis())
    return _A


def turn(p, d, deg):
    """점 p를 지나는 축 d로 돌림(4x4)."""
    a = math.radians(deg)
    x, y, z = d
    c, s = math.cos(a), math.sin(a)
    R = np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s, x * z * (1 - c) + y * s], [y * x * (1 - c) + z * s, c + y * y * (1 - c), y * z * (1 - c) - x * s], [z * x * (1 - c) - y * s, z * y * (1 - c) + x * s, c + z * z * (1 - c)]])
    M = np.eye(4)
    M[:3, :3], M[:3, 3] = R, p - R @ p
    return M


def move(v):
    M = np.eye(4)
    M[:3, 3] = v
    return M


def _aim(p, a, b, to):
    """점 p에 있던 (a -> b) 방향을 (a -> to) 방향으로 돌림."""
    u, v = _u(b - a), _u(to - a)
    x = np.cross(u, v)
    s = np.linalg.norm(x)
    return np.eye(4) if s < 1e-9 else turn(p, x / s, math.degrees(math.atan2(s, u @ v)))


def world(p, bone, o, rest=None):
    """뼈 bone에 붙은 점들이 자세 o에서 있는 곳(쉬는 자세의 뼈는 모두 제자리)."""
    M = o[bone]
    return p @ M[:3, :3].T + M[:3, 3]


def pose(spin=0.0, rud=0.0, elev=0.0, ail=0.0, flap=0.0, slat=0.0, squat=(0.0, 0.0), roll=0.0, tail=0.0, cast=0.0, troll=0.0, door=0.0, gun=((0, 0, 0), (0, 0, 0)), head=(0.0, 0.0)):
    import gear
    A = axes()
    o = {n: np.eye(4) for n in NAMES}
    o['prop'] = turn(*A['prop'], spin)
    o['rudder'] = turn(*A['rudder'], rud)
    for s, k in ((1, '_l'), (-1, '_r')):
        # (축의 방향이 왼쪽은 +x, 오른쪽은 -x라서 부호를 맞춤: 양수면 뒷전이 내려감)
        o['elev' + k] = turn(*A['elev' + k], -elev * s)
        o['ail' + k] = turn(*A['ail' + k], -(ail * s + flap * 0.45) * s)
        o['flapu' + k] = turn(*A['flapu' + k], -flap * s)
        o['flapl' + k] = turn(*A['flapl' + k], -flap * s)
        o['slat' + k] = move(np.array([0, -0.030, 0.085]) * slat) @ turn(*A['slat' + k], -9.0 * slat * s)
        i = 0 if s > 0 else 1
        m = np.array([s, 1, 1])
        low, top, piv = gear.LOW * m, gear.TOP * m, gear.PIV[0] * m
        # 다리: 배의 축을 돌아 바퀴가 squat만큼 올라옴
        r = np.linalg.norm((gear.WHEEL - gear.PIV[0])[:2])
        a0 = math.atan2(gear.WHEEL[1] - gear.PIV[0][1], gear.WHEEL[0] - gear.PIV[0][0])
        a1 = math.asin(max(-1, min(1, (gear.WHEEL[1] + squat[i] - gear.PIV[0][1]) / r)))
        leg = turn(*A['leg' + k], math.degrees(a1 - a0))
        if s < 0:
            leg = turn(*A['leg' + k], -math.degrees(a1 - a0) * 1.0)
        o['leg' + k] = leg
        lo = (leg @ np.append(low, 1))[:3]
        o['oleo' + k] = _aim(top, top, low, lo)
        o['rod' + k] = move(lo - low) @ _aim(low, low, top, low + (top - lo))
        o['wheel' + k] = leg @ turn(*A['wheel' + k], roll * s)
        y, p, kick = gun[i]
        gy = turn(*A['guny' + k], y * s)
        o['guny' + k] = gy
        o['gunp' + k] = gy @ turn(*A['gunp' + k], p * s) @ move([-kick * s, 0, 0])
        o['head' + k] = turn(*A['head' + k], head[i])
    f = move(A['tfork'][1] * tail) @ turn(*A['tfork'], cast)
    o['tfork'] = f
    o['twheel'] = f @ turn(*A['twheel'], troll)
    o['door'] = turn(*A['door'], -96.0 * door)                          # (안쪽으로: 불룩한 문짝이 나가는 길을 가리지 않는 만큼)
    return o
