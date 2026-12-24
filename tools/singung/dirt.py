"""신궁의 때와 손때: 먼지가 앉는 곳, 기름이 번진 곳, 만져서 칠이 닳은 곳. 자리와 방향만 보고 정합니다."""
import numpy as np
import rig
from form import *
from launcher import AXIS, SPARES, CRATE
from noise import NZ, ball, sm, streaks


def dust(P, N, cav, bone, pose):
    y = P[:, 1]
    up = sm(0.15, 0.95, N[:, 1])
    n1, n2 = NZ.rough(P, 7.0), NZ.rough(P + 3.1, 23.0)
    crev = 1 - cav
    b = lambda n: bone == rig.IDX[n]
    d = 0.04 + 0.20 * up * (0.5 + 0.9 * n1) + 0.36 * crev * (0.35 + 0.65 * up) * (0.4 + n2)
    # 다리와 발판: 흙이 튀고 묻음
    h = sm(0.30, 0.01, y)
    d = np.where(b('base'), d + 0.40 * h * (0.35 + 0.9 * n1 * (0.5 + n2)), d)
    d = np.where(b('spare'), d + 0.10 * up * n1 + 0.30 * sm(0.09, 0.0, y) * (0.4 + n2), d)
    # 위쪽(손이 가는 것)은 닦아 씀
    d = np.where(b('tilt') | b('tube'), d * 0.75, d)
    return np.clip(d, 0, 1)


def oil(P, N, cav, bone):
    n1 = NZ.rough(P + 11.0, 14.0)
    o = np.zeros(len(P))
    for c, r, k in (((0, 0.850 + UP, 0), 0.085, 0.75), (tuple(PV), 0.075, 0.8), ((0, 0.222, 0), 0.080, 0.5), ((-0.06, 0.4225, 0), 0.05, 0.6)):
        o = np.maximum(o, k * ball(P, c, r))
    o = np.where(np.isin(bone, [rig.IDX['spare']]), 0, o) * sm(0.30, 0.62, n1 * 0.75 + (1 - cav) * 0.55)
    return np.clip(o, 0, 1)


def hand(P, N, bone, mat, MATS):
    """앉고 잡고 들어서 닳는 곳 0..1."""
    n1, n2 = NZ.rough(P + 21.0, 10.0), NZ.rough(P + 27.0, 50.0)
    b = lambda n: bone == rig.IDX[n]
    seat = b('turn') & (np.hypot(P[:, 0] - SEAT[0], P[:, 2] - SEAT[2]) < 0.24) & (np.abs(P[:, 1] - SEAT[1]) < 0.05)
    h = np.where(seat, 0.45 * sm(0.2, 0.9, N[:, 1]) * (0.3 + 0.7 * n2) * sm(0.35, 0.75, n1), 0)
    r = np.hypot(P[:, 0] - AXIS[0], P[:, 1] - AXIS[1])
    pipe = b('tube') & (r < 0.075)
    ends = np.maximum(sm(0.60, 0.74, P[:, 2]), sm(-0.72, -0.84, P[:, 2]))
    h = np.where(pipe, np.maximum(h, (0.16 + 0.34 * ends) * n2 * sm(0.4, 0.75, n1)), h)
    leg = b('base') & (P[:, 1] < 0.21)
    h = np.where(leg, np.maximum(h, 0.42 * n2 * sm(0.45, 0.8, n1)), h)
    box_ = b('tilt') & (r > 0.09)
    h = np.where(box_, np.maximum(h, 0.22 * n2 * sm(0.5, 0.8, n1)), h)
    crate = b('spare') & (P[:, 2] < -0.9)
    h = np.where(crate, np.maximum(h, 0.40 * n2 * sm(0.45, 0.8, n1)), h)
    return np.clip(h, 0, 1)
