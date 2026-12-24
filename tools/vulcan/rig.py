"""움직이는 부위(뼈)의 자리와 자세. godot/scripts/vulcanart.gd와 같은 표를 씁니다(시험이 둘을 견줌).

뼈마다 쉬는 자세에서 옮겨 가는 행렬 하나입니다. 쉬는 자세는 모델을 만든 그대로: 포는 수평, 뚜껑은 닫힘.
탄띠(belt_00...)만 다릅니다: 그 조각들은 제 틀 안의 좌표로 내보내고, 뼈가 그 틀의 자리를 통째로 가집니다.
"""
import math
import numpy as np
from kit import RAD, spline
import carriage
import gun
import radar
import sight
import turret

SEG = 22                          # 탄띠 길의 마디 수
NAMES = ['base', 'leg_l', 'leg_r', 'foot_l', 'foot_r', 'axle_l', 'axle_r', 'wheel_l', 'wheel_r', 'turn', 'lid_0', 'lid_1', 'lid_2', 'door', 'front', 'grip', 'cradle', 'rotor',
         'eqin_l', 'eqin_r', 'eqout_l', 'eqout_r', 'sight', 'link_l', 'link_r', 'radar'] + ['belt_%02d' % i for i in range(SEG)]
IDX = {n: i for i, n in enumerate(NAMES)}
ELEV = (-5.0, 80.0)               # 포가 오르내리는 범위(도)
RADAR_TOP = 60.0                  # 레이더는 여기까지만 들림(받침에 닿음)


def pivots():
    """부위마다 도는 자리(게임의 표와 같음)."""
    P = {n: (0.0, 0.0, 0.0) for n in NAMES[:26]}
    for s, k in ((1, 'l'), (-1, 'r')):
        h = carriage.polar(0.80, carriage.AZ * s, 0.418)
        P['leg_' + k] = tuple(h)
        P['foot_' + k] = (carriage.FOOT[0] * s, 0.052, carriage.FOOT[2])
        P['axle_' + k] = carriage.PIV
        P['wheel_' + k] = carriage.HUB
        P['eqin_' + k] = (0.0, *gun.EQB)
        P['eqout_' + k] = (0.0, *gun.EQA)
        P['link_' + k] = (0.0, *gun.YOKE)
    for i in range(3):
        P['lid_%d' % i] = (turret.AX0 - 0.007, turret.AY1 + 0.001, 0.0)
    P['door'] = turret.DOOR
    P['front'] = turret.FRONT
    P['grip'] = turret.GRIP
    P['cradle'] = (0.0, *gun.TR)
    P['rotor'] = (0.0, gun.BORE, 0.0)
    P['sight'] = (0.0, *sight.Q)
    P['radar'] = (0.0, *radar.RP)
    return P


def M(R=np.eye(3), t=(0, 0, 0)):
    m = np.eye(4)
    m[:3, :3] = R
    m[:3, 3] = t
    return m


def about(c, R):
    """점 c를 가운데로 돌림."""
    c = np.asarray(c, float)
    return M(R, c - R @ c)


def rx(a):
    """포가 a도 들리는 돌림(앞쪽 +z가 위로)."""
    c, s = math.cos(a * RAD), math.sin(a * RAD)
    return np.array([[1, 0, 0], [0, c, s], [0, -s, c]])


def ry(a):
    c, s = math.cos(a * RAD), math.sin(a * RAD)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def rz(a):
    c, s = math.cos(a * RAD), math.sin(a * RAD)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


# ------------------------------------------------ 탄띠 길: 앞 반원통 위에서 포의 급탄구까지
B_PTS = [(0.604, 1.352, 0.425), (0.604, 1.369, 0.345), (0.596, 1.379, 0.270), (0.560, 1.386, 0.208), (0.500, 1.388, 0.182)]     # 움직이지 않는 부분
B_END = (0.214, 1.196, 0.318)                                        # 포(요람)에 붙은 끝
B_DIR = np.array([-0.70, -0.71, 0.04]) / np.linalg.norm([-0.70, -0.71, 0.04])


def belt_path(elev=0.0):
    c = np.array([0.0, *gun.TR])
    R = rx(elev)
    e = R @ (np.array(B_END) - c) + c
    d = R @ B_DIR
    p = [np.array(q, float) for q in B_PTS]
    a, u = p[-1], np.array([-1.0, 0.03, -0.12])
    u /= np.linalg.norm(u)
    k = np.linalg.norm(e - a)
    head = spline(p, 0.004)
    t = np.linspace(0, 1, 60)[1:, None]
    h = (2 * t ** 3 - 3 * t ** 2 + 1) * a + (t ** 3 - 2 * t ** 2 + t) * u * k * 1.05 + (-2 * t ** 3 + 3 * t ** 2) * e + (t ** 3 - t ** 2) * d * k * 1.05
    return np.vstack([head, h])


def belt_frames(elev=0.0, n=SEG):
    """마디마다의 틀 4x4: x는 길의 옆(탄의 축), z는 나아가는 쪽."""
    P = belt_path(elev)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    out = []
    side0 = None
    for i in range(n):
        s = (i + 0.5) / n * L[-1]
        c = np.array([np.interp(s, L, P[:, j]) for j in range(3)])
        d = np.array([np.interp(min(s + 0.012, L[-1]), L, P[:, j]) - np.interp(max(s - 0.012, 0), L, P[:, j]) for j in range(3)])
        d /= np.linalg.norm(d)
        side = np.cross(d, [0, 1, 0]) if side0 is None else side0 - d * (side0 @ d)
        side /= np.linalg.norm(side)
        side0 = side
        out.append(M(np.stack([side, np.cross(d, side), d], 1), c))
    return out


def pose(turn=0.0, elev=0.0, spin=0.0, lids=(0, 0, 0), door=0.0, front=0.0, grip=0.0, wheel=0.0, lift=0.0, kick=0.0):
    """뼈마다 4x4. lift는 몸이 들린 높이(m, 끌고 갈 때 0.3쯤)."""
    P = pivots()
    o = {n: np.eye(4) for n in NAMES}
    base = M(t=(0, lift, 0))
    for n in ('base', 'leg_l', 'leg_r', 'foot_l', 'foot_r'):
        o[n] = base.copy()
    # 바퀴 팔: 몸이 들린 만큼 돌아서 바퀴는 땅에 남음
    a = np.array(carriage.HUB[1:]) - np.array(carriage.PIV[1:])
    r = np.linalg.norm(a)
    a0 = math.asin(a[0] / r)
    ang = (a0 - math.asin(max(-0.99, (a[0] - lift) / r))) / RAD
    for k in 'lr':
        o['axle_' + k] = base @ about(carriage.PIV, rx(ang))
        o['wheel_' + k] = o['axle_' + k] @ about(carriage.HUB, rx(wheel))
    t = base @ M(ry(turn))
    o['turn'] = t
    for i in range(3):
        o['lid_%d' % i] = t @ about(P['lid_%d' % i], rz(lids[i]))
    o['door'] = t @ about(P['door'], ry(door))
    o['front'] = t @ about(P['front'], rx(front))
    o['grip'] = t @ about(P['grip'], rx(grip))
    e = about(P['cradle'], rx(elev))
    o['cradle'] = t @ e
    o['rotor'] = t @ e @ about(P['rotor'], rz(spin)) @ M(t=(0, 0, -kick))
    B, A = np.array(gun.EQB), np.array(gun.EQA)
    A2 = (e @ np.array([0, *A, 1]))[1:3]
    da = (math.atan2(A2[0] - B[0], A2[1] - B[1]) - math.atan2(A[0] - B[0], A[1] - B[1])) / RAD
    for k in 'lr':
        o['eqin_' + k] = t @ about((0, *B), rx(da))
        o['eqout_' + k] = t @ M(t=(0, *(A2 - A))) @ about((0, *A), rx(da))
        y = np.array([0, *gun.YOKE, 1])
        o['link_' + k] = t @ M(t=(e @ y - y)[:3])
    o['sight'] = t @ about(P['sight'], rx(elev))
    o['radar'] = t @ about(P['radar'], rx(min(elev, RADAR_TOP)))
    for i, f in enumerate(belt_frames(elev)):
        o['belt_%02d' % i] = t @ f
    return o


def world(p, bone, o, rest):
    """조각의 점들을 자세 o로 옮김(탄띠는 제 틀을 거침)."""
    m = o[bone] @ np.linalg.inv(rest[bone]) if bone.startswith('belt_') else o[bone]
    return p @ m[:3, :3].T + m[:3, 3]
