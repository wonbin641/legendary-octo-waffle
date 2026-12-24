"""움직이는 부위(뼈)의 계산: 지금 만드는 드론의 것을 고릅니다(발칸의 mesh.py와 bake.py가 rig라는 이름으로 부름). 게임(saetbyolart.gd)이 이것과 똑같이 계산합니다."""
import importlib
import math
import numpy as np
import form

unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)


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


def aim(p, a, b, to):
    """점 p에 있던 (a -> b) 방향을 (a -> to) 방향으로 돌림."""
    u, v = unit(b - a), unit(to - a)
    x = np.cross(u, v)
    s = np.linalg.norm(x)
    return np.eye(4) if s < 1e-9 else turn(p, x / s, math.degrees(math.atan2(s, u @ v)))


def put(M, p):
    return M[:3, :3] @ p + M[:3, 3]


def pairs(A):
    """왼쪽 축(_l)에서 오른쪽 축(_r)을 만듦."""
    for k in list(A):
        if k.endswith('_l'):
            p, d = A[k]
            A[k[:-2] + '_r'] = (p * [-1, 1, 1], d * [-1, 1, 1])
    return A


_m = importlib.import_module(form.KIND + '_rig')
NAMES, LIMBER, BEND, pose, axes = _m.NAMES, _m.LIMBER, _m.BEND, _m.pose, _m.axes          # LIMBER: 날개와 함께 휘는 뼈의 수, BEND: (휘기 시작하는 x, 끝의 x)
IDX = {n: i for i, n in enumerate(NAMES)}


def bend(x):
    """날개를 따라 휘는 정도(끝에서 1)."""
    t = np.clip((np.abs(x) - BEND[0]) / (BEND[1] - BEND[0]), 0, None)
    return t * t


def world(p, bone, o, rest=None):
    """뼈 bone에 붙은 점들이 자세 o에서 있는 곳(쉬는 자세의 뼈는 모두 제자리). 날개의 뼈는 휜 만큼 올라감."""
    M = o[bone]
    q = p @ M[:3, :3].T + M[:3, 3]
    if IDX[bone] < LIMBER and o.get('flex', 0.0):
        q[:, 1] += bend(p[:, 0]) * o['flex']
    return q
