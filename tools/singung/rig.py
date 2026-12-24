"""신궁의 움직이는 부위(뼈)와 자세. godot/scripts/singungart.gd와 같은 셈을 합니다(시험이 둘을 견줌).

쉬는 자세는 지은 그대로: 발사관은 수평, 앞을 봄. 뼈마다 거기서 옮겨 가는 행렬 하나입니다."""
import math
import numpy as np
import form
from kit import RAD

NAMES = ['base', 'turn', 'tilt', 'tube', 'spare']
IDX = {n: i for i, n in enumerate(NAMES)}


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
    """발사관이 a도 들리는 돌림(앞쪽 +z가 위로)."""
    c, s = math.cos(a * RAD), math.sin(a * RAD)
    return np.array([[1, 0, 0], [0, c, s], [0, -s, c]])


def ry(a):
    c, s = math.cos(a * RAD), math.sin(a * RAD)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def pose(turn=0.0, elev=0.0, kick=0.0, out=0.0):
    """뼈마다 4x4. turn: 왼쪽으로 돌린 각, elev: 들린 각(도), kick: 쏠 때 뒤로 밀린 길이(m), out: 발사관을 앞으로 뺀 길이(m, 갈아 끼울 때)."""
    o = {n: np.eye(4) for n in NAMES}
    o['turn'] = M(ry(turn))
    o['tilt'] = o['turn'] @ about(form.PV, rx(elev)) @ M(t=(0, 0, -kick))
    o['tube'] = o['tilt'] @ M(t=(0, 0, out))
    return o


def world(p, bone, o, rest):
    """조각의 점들을 자세 o로 옮김."""
    m = o[bone]
    return p @ m[:3, :3].T + m[:3, 3]
