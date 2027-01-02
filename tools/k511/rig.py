"""움직이는 부위(뼈)의 이름, 축, 자세. 게임(k511art.gd)이 이것과 똑같이 계산합니다.

자세(pose)의 값:
  roll 바퀴 여섯이 구른 거리(m; 앞 왼쪽·오른쪽, 가운데, 뒤)   steer 앞바퀴가 꺾인 각(도, +가 왼쪽)   lift 축 셋의 왼쪽과 오른쪽이 오르내린 높이(m)
  hood 보닛이 열린 각   door 두 문이 열린 각   gate 뒷문이 내려간 각   wipe 와이퍼가 돈 각
가진 것을 빼는 일(덮개, 살, 난간, 받침, 유리)은 게임이 그 뼈를 0으로 줄여서 합니다. 터질 때는 뼈마다 따로 날아갑니다."""
import math
import numpy as np
from form import *

WHEELS = ['wheel_fl', 'wheel_fr', 'wheel_ml', 'wheel_mr', 'wheel_rl', 'wheel_rr']
NAMES = ['body', 'hood', 'door_l', 'door_r', 'glass', 'top', 'bows', 'canvas', 'rack_l', 'rack_r', 'rack_f', 'gate', 'bed', 'mount', 'axle_f', 'axle_m', 'axle_r', 'hub_l', 'hub_r'] + WHEELS + ['helm', 'wipe_l', 'wipe_r', 'tank', 'bump', 'fen_l', 'fen_r']
IDX = {n: i for i, n in enumerate(NAMES)}
WIPE = (0.400, 2.335, ZW + 0.030)        # 와이퍼가 도는 축(왼쪽)
HELM = ((0.420, 1.700, 1.395), (0.0, 0.80, -0.60))     # 운전대의 가운데와 축


def turn(p, d, deg):
    """점 p를 지나는 축 d로 돌림(4x4)."""
    a = math.radians(deg)
    x, y, z = np.asarray(d, float) / np.linalg.norm(d)
    c, s = math.cos(a), math.sin(a)
    Q = np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s, x * z * (1 - c) + y * s], [y * x * (1 - c) + z * s, c + y * y * (1 - c), y * z * (1 - c) - x * s], [z * x * (1 - c) - y * s, z * y * (1 - c) + x * s, c + z * z * (1 - c)]])
    M = np.eye(4)
    M[:3, :3], M[:3, 3] = Q, np.asarray(p, float) - Q @ np.asarray(p, float)
    return M


def move(v):
    M = np.eye(4)
    M[:3, 3] = v
    return M


X, Y, Z = (1.0, 0, 0), (0, 1.0, 0), (0, 0, 1.0)


def axes():
    """축들: (지나는 점, 방향)."""
    A = {'hood': ((0, 1.800, ZC), (-1.0, 0, 0)), 'door_l': ((CX, 0, ZD1), (0, -1.0, 0)), 'door_r': ((-CX, 0, ZD1), (0, 1.0, 0)), 'gate': ((0, 1.245, Z0), (-1.0, 0, 0)), 'helm': HELM,
         'axle_f': ((0, AY, FZ), Z), 'axle_m': ((0, AY, MZ), Z), 'axle_r': ((0, AY, RZ), Z), 'hub_l': ((KING, AY, FZ), Y), 'hub_r': ((-KING, AY, FZ), Y),
         'wipe_l': (WIPE, Z), 'wipe_r': ((-WIPE[0], WIPE[1], WIPE[2]), (0, 0, -1.0))}
    for n, x, z in zip(WHEELS, (FX, -FX, DX[0], -DX[0], DX[0], -DX[0]), (FZ, FZ, MZ, MZ, RZ, RZ)):
        A[n] = ((x, AY, z), X)
    return {k: (np.array(p, float), np.array(d, float)) for k, (p, d) in A.items()}


AX = axes()
TRACK = dict(axle_f=FX, axle_m=sum(DX) / 2, axle_r=sum(DX) / 2)          # 축마다 바퀴가 서 있는 x(왼쪽과 오른쪽의 높이로 기울기를 셈)


def world(p, bone, o, rest=None):
    M = o[bone]
    return p @ M[:3, :3].T + M[:3, 3]


def pose(roll=(0.0,) * 6, steer=0.0, lift=(0.0,) * 6, hood=0.0, door=(0.0, 0.0), gate=0.0, wipe=0.0):
    o = {n: np.eye(4) for n in NAMES}
    o['hood'] = turn(*AX['hood'], hood)
    o['door_l'], o['door_r'] = turn(*AX['door_l'], door[0]), turn(*AX['door_r'], door[1])
    o['gate'] = turn(*AX['gate'], gate)
    o['helm'] = turn(*AX['helm'], steer * 12.0)
    o['wipe_l'], o['wipe_r'] = turn(*AX['wipe_l'], wipe), turn(*AX['wipe_r'], wipe)
    for i, a in enumerate(('axle_f', 'axle_m', 'axle_r')):
        l, r = lift[2 * i], lift[2 * i + 1]
        o[a] = move((0, (l + r) / 2, 0)) @ turn(*AX[a], math.degrees(math.atan2(l - r, 2 * TRACK[a])))
    for s in 'lr':
        o['hub_' + s] = o['axle_f'] @ turn(*AX['hub_' + s], steer)
    for i, n in enumerate(WHEELS):
        o[n] = o[('hub_' + n[-1]) if i < 2 else ('axle_m' if i < 4 else 'axle_r')] @ turn(*AX[n], math.degrees(roll[i] / R))
    return o
