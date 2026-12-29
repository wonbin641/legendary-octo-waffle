"""움직이는 부위(뼈)의 이름, 축, 자세. 게임(bihoart.gd)이 이것과 똑같이 계산합니다. 궤도의 마디는 뼈가 아니라 길을 따라 셰이더가 놓습니다(track.py).

자세(pose)의 값:
  turn 포탑이 돈 각(도, +가 왼쪽)   up 포가 들린 각   pod 유도탄 상자가 들린 각(없으면 up과 같음)   radar 레이더가 돈 각   look 둘째 조준경이 돈 각
  kick 왼쪽과 오른쪽 포신이 밀린 거리(m)   roll 왼쪽과 오른쪽 궤도가 간 거리(m)   sag 바퀴 열둘이 오르내린 높이(m; 왼쪽 여섯, 오른쪽 여섯)   sway 채찍 안테나 둘이 기운 각
"""
import math
import numpy as np
import form
from form import *

NAMES = ['hull', 'tur', 'guns', 'bar_l', 'bar_r', 'pods', 'radar', 'look', 'whip_l', 'whip_r'] + ['arm%d_%s' % (i, s) for s in 'lr' for i in range(6)] + ['wheel%d_%s' % (i, s) for s in 'lr' for i in range(6)] \
    + ['spr_l', 'spr_r', 'idl_l', 'idl_r'] + ['rol%d_%s' % (i, s) for s in 'lr' for i in range(3)]
IDX = {n: i for i, n in enumerate(NAMES)}
LOOK = (-0.330, -0.775)                                               # 둘째 조준경의 축 (x, z)
LEAN = 16.0                                                           # 채찍 안테나가 뒤로 누운 각(도)
WHIP = (0.830, 2.735, -2.290)                                         # 채찍 안테나의 뿌리(왼쪽)


def turn(p, d, deg):
    """점 p를 지나는 축 d로 돌림(4x4)."""
    a = math.radians(deg)
    x, y, z = d
    c, s = math.cos(a), math.sin(a)
    Q = np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s, x * z * (1 - c) + y * s], [y * x * (1 - c) + z * s, c + y * y * (1 - c), y * z * (1 - c) - x * s], [z * x * (1 - c) - y * s, z * y * (1 - c) + x * s, c + z * z * (1 - c)]])
    M = np.eye(4)
    M[:3, :3], M[:3, 3] = Q, np.asarray(p, float) - Q @ np.asarray(p, float)
    return M


def move(v):
    M = np.eye(4)
    M[:3, 3] = v
    return M


X, Y = (1.0, 0, 0), (0, 1.0, 0)


def axes():
    """축들: (지나는 점, 방향)."""
    A = {'tur': ((0, 0, TZ), Y), 'guns': ((0, GUN[1], GUN[0]), (-1.0, 0, 0)), 'pods': ((0, POD[1], POD[0]), (-1.0, 0, 0)), 'radar': ((0, 0, RADAR), Y), 'look': ((LOOK[0], 0, LOOK[1]), Y),
         'bar_l': ((GX, GY, 0), (0, 0, -1.0)), 'bar_r': ((-GX, GY, 0), (0, 0, -1.0))}
    for s, k in ((1, 'l'), (-1, 'r')):
        A['whip_' + k] = ((WHIP[0] * s, WHIP[1], WHIP[2]), (-1.0, 0, 0))
        for i in range(6):
            A['arm%d_%s' % (i, k)] = ((s * TX, ARM_Y, WHEEL_Z[i] + ARM), X)
            A['wheel%d_%s' % (i, k)] = ((s * TX, WHEEL_Y, WHEEL_Z[i]), X)
        A['spr_' + k] = ((s * TX, SPROCKET[1], SPROCKET[0]), X)
        A['idl_' + k] = ((s * TX, IDLER[1], IDLER[0]), X)
        for i in range(3):
            A['rol%d_%s' % (i, k)] = ((s * TX, ROLLERS[i][1], ROLLERS[i][0]), X)
    return {k: (np.array(p, float), np.array(d, float)) for k, (p, d) in A.items()}


AX = axes()


def world(p, bone, o, rest=None):
    M = o[bone]
    return p @ M[:3, :3].T + M[:3, 3]


def pose(turn_=0.0, up=0.0, pod=None, radar=0.0, look=0.0, kick=(0.0, 0.0), roll=(0.0, 0.0), sag=(0.0,) * 12, sway=(LEAN, LEAN)):
    o = {n: np.eye(4) for n in NAMES}
    T_ = turn(*AX['tur'], turn_)
    o['tur'] = T_
    o['guns'] = T_ @ turn(*AX['guns'], up)
    o['pods'] = T_ @ turn(*AX['pods'], min(PODMAX, up if pod is None else pod))
    o['radar'] = T_ @ turn(*AX['radar'], radar)
    o['look'] = T_ @ turn(*AX['look'], look)
    for i, k in enumerate('lr'):
        o['bar_' + k] = o['guns'] @ move(np.array([0, 0, -kick[i]]))
        o['whip_' + k] = T_ @ turn(*AX['whip_' + k], sway[i])
        # 궤도가 r m 가면 앞으로 구르는 바퀴는 r / 반지름만큼(+x 축으로 양의 각이면 위가 앞으로)
        g = lambda R_: math.degrees(roll[i] / R_)
        for j in range(6):
            q = sag[i * 6 + j]
            # 팔: 바퀴가 q만큼 올라오게 축을 돌아(바퀴는 축의 뒤쪽 아래)
            y0, z0 = WHEEL_Y - ARM_Y, -ARM
            L = math.hypot(y0, z0)
            a0 = math.atan2(y0, z0)
            a1 = math.pi - math.asin(max(-1.0, min(1.0, (y0 + q) / L)))
            a1 = a1 - 2 * math.pi if a1 > math.pi else a1
            d = math.degrees(a0 - a1)                                # (+x 축의 양의 회전은 y를 z 쪽으로 보냄)
            n = '%d_%s' % (j, k)
            arm = turn(*AX['arm' + n], d)
            o['arm' + n] = arm
            c = AX['wheel' + n][0]
            o['wheel' + n] = move((arm @ np.append(c, 1))[:3] - c) @ turn(*AX['wheel' + n], g(WHEEL_R))
        o['spr_' + k] = turn(*AX['spr_' + k], g(PITCH * TEETH / (2 * math.pi)))
        o['idl_' + k] = turn(*AX['idl_' + k], g(IDLER_R))
        for j in range(3):
            o['rol%d_%s' % (j, k)] = turn(*AX['rol%d_%s' % (j, k)], g(ROLLER_R))
    return o
