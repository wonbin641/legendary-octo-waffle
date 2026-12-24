"""AN-2의 때: 바퀴가 튀긴 흙, 엔진에서 배를 따라 뒤로 흐른 기름, 연료 뚜껑 뒤의 얼룩, 닳은 앞전과 발판. 자리와 방향만 보고 정합니다(오른쪽 배기 그을음은 게임의 셰이더가 그림)."""
import numpy as np
import rig
from noise import NZ, ball, sm, streaks

_is = lambda bone, *n: np.isin(bone, [rig.IDX[k] for k in n])


def _long(P, f, k=0.10, off=0.0):
    """앞뒤로 길게 늘어난 잡음(바람에 흐른 자국)."""
    return NZ.rough(P * [1, 1, k] + off, f)


def dust(P, N, cav, bone):
    """먼지와 흙 0..1."""
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    n1, n2, n3 = NZ.rough(P, 2.2), NZ.rough(P + 3.1, 11.0), _long(P, 9.0, 0.14, 7.7)
    up = sm(0.2, 0.95, N[:, 1])
    crev = 1 - cav
    d = 0.04 + 0.11 * up * (0.4 + 1.1 * n1) + 0.40 * crev * (0.45 + 0.8 * n2)
    # 바퀴 뒤로 튄 흙: 동체의 아래 옆구리와 배, 아랫날개의 밑면
    b = _is(bone, 'body', 'flapl_l', 'flapl_r')
    q = np.exp(-((x - 1.15) / 1.15) ** 2) * sm(1.3, 0.4, z) * sm(-4.6, -0.8, z) * sm(0.10, -0.62, y)      # (넓게 퍼져 옅어짐: 판 하나만 갈색이 되지 않게)
    d = d + np.where(b, 0.40 * q * (0.25 + 1.0 * n3) * (0.55 + 0.6 * n2), 0)
    # 꼬리 아래
    q = np.exp(-((z + 7.3) / 0.55) ** 2) * sm(0.55, -0.15, y)
    d = d + np.where(_is(bone, 'body', 'rudder'), 0.35 * q * (0.3 + n2), 0)
    # 다리와 바퀴
    leg = _is(bone, 'leg_l', 'leg_r', 'wheel_l', 'wheel_r', 'rod_l', 'rod_r', 'tfork', 'twheel')
    d = np.where(leg, d + 0.20 + 0.34 * n2 * (0.35 + 0.9 * crev), d)
    return np.clip(d, 0, 1)


def oil(P, N, cav, bone):
    """기름 0..1."""
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    n1, n2 = NZ.rough(P + 11.3, 14.0), NZ.rough(P + 5.0, 40.0)
    s1, s2 = _long(P, 16.0, 0.06, 2.2), _long(P, 34.0, 0.05, 4.4)
    b = _is(bone, 'body')
    # 엔진 덮개의 아래와 배
    a = np.exp(-(x / 0.42) ** 2) * sm(-0.35, -0.70, y) * sm(-3.6, 1.6, z) * sm(3.65, 3.0, z)
    o = np.where(b, 0.85 * a * sm(0.42, 0.80, 0.6 * s1 + 0.4 * s2), 0)
    # 덮개의 여닫이판 뒤
    r = np.hypot(P[:, 0], y - 0.015)
    a = np.exp(-((z - 2.35) / 0.42) ** 2) * sm(0.60, 0.72, r) * (z < 2.80)
    o = np.maximum(o, np.where(b, 0.42 * a * sm(0.46, 0.84, 0.55 * s1 + 0.45 * s2), 0))
    # 날개 위 연료 뚜껑의 뒤
    for cx in (1.74, 3.97, 4.31):
        a = np.exp(-((x - cx) / 0.075) ** 2) * sm(0.02, -0.10, z) * sm(-1.35, -0.25, z) * (y > 1.0) * sm(0.3, 0.8, N[:, 1])
        o = np.maximum(o, np.where(b, 0.55 * a * (0.35 + 0.8 * s2), 0))
    # 다리의 기름 피스톤
    o = np.maximum(o, np.where(_is(bone, 'oleo_l', 'oleo_r', 'rod_l', 'rod_r'), 0.35 * sm(0.45, 0.85, n1) * sm(-0.9, -1.35, y), 0))
    # 엔진은 온통
    m = b & (z > 2.75) & (r < 0.70)
    o = np.where(m, np.maximum(o, 0.18 + 0.50 * sm(0.35, 0.85, n1) + 0.25 * (1 - cav)), o)
    return np.clip(o, 0, 1)


def hand(P, N, bone, prop, le):
    """닳아서 칠이 벗겨진 곳 0..1. prop: 프로펠러인지, le: 날개 앞전까지의 거리(m, 날개가 아니면 큰 값)."""
    n1, n2 = NZ.rough(P + 21.0, 6.0), NZ.rough(P + 27.0, 38.0)
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    h = 0.40 * np.exp(-np.maximum(le, 0) / 0.018) * sm(0.30, 0.75, n1) * (0.35 + 0.8 * n2)
    # 밟고 오르는 아랫날개의 뿌리
    w = (y < -0.35) & (N[:, 1] > 0.8) & (x < 1.55) & (x > 0.72) & (z < 0.45) & (z > -1.25)
    h = np.where(w, np.maximum(h, 0.55 * sm(1.55, 1.10, x) * sm(0.30, 0.75, n1) * (0.30 + 0.9 * n2)), h)
    # 문턱
    w = np.exp(-((y + 0.62) / 0.05) ** 2) * ((z > -2.95) & (z < -2.05) & (P[:, 0] > 0.6))
    h = np.maximum(h, 0.6 * w * (0.4 + 0.8 * n2))
    # 프로펠러: 끝으로 갈수록 앞전이 모래에 갈림
    r = np.hypot(P[:, 0], y)
    h = np.where(prop, np.maximum(h, sm(0.5, 1.75, r) * (0.15 + 0.5 * n2)), h)
    return np.clip(h, 0, 1)
