"""드론의 때: 배기 그을음, 바퀴가 튀긴 흙, 경첩과 점검창에서 흐른 기름, 닳은 앞전. 자리와 방향만 보고 정합니다(드론은 새것에 가까워 옅게)."""
import os
import sys
import numpy as np
import form
import rig

sys.path.append(os.path.join(form.HERE, '..', 'vulcan'))
from noise import NZ, sm, streaks                                       # noqa: E402

N0 = form.NOSE
_is = lambda bone, *n: np.isin(bone, [i for k, i in rig.IDX.items() if any(k == a or k.startswith(a + '_') for a in n)])


def _long(P, f, k=0.10, off=0.0):
    """앞뒤로 길게 늘어난 잡음(바람에 흐른 자국)."""
    return NZ.rough(P * [1, 1, k] + off, f)


def dust(P, N, cav, bone):
    """먼지와 흙 0..1."""
    x, y, d = np.abs(P[:, 0]), P[:, 1], N0 - P[:, 2]
    n1, n2, n3 = NZ.rough(P, 1.7), NZ.rough(P + 3.1, 11.0), _long(P, 9.0, 0.14, 7.7)
    up = sm(0.2, 0.95, N[:, 1])
    crev = 1 - cav
    v = 0.02 + 0.09 * up * (0.3 + 1.1 * n1) + 0.34 * crev * (0.40 + 0.8 * n2)
    # 바퀴 뒤로 튄 흙: 배와 아래 옆구리, 날개 밑
    g = (3.4, 7.8, 2.3) if form.KIND == 's4' else (3.0, 6.3, 1.8)
    low = sm(0.05, -0.55, y) if form.KIND == 's4' else sm(0.05, -0.42, y)
    q = np.exp(-((x - 0.25) / 0.45) ** 2) * sm(g[0] - 0.8, g[0] + 0.5, d) * sm(g[0] + 3.0, g[0] + 0.9, d) + np.exp(-((x - g[2] * 0.8) / 0.75) ** 2) * sm(g[1] - 0.2, g[1] + 0.7, d) * sm(g[1] + 2.8, g[1] + 0.9, d)
    v = v + np.where(_is(bone, 'body', 'wing', 'flap'), 0.26 * q * low * (0.2 + 1.0 * n3) * (0.5 + 0.6 * n2), 0)
    leg = _is(bone, 'nleg', 'nfork', 'nwheel', 'mleg', 'mfoot', 'mwheel', 'nbrace', 'nrod', 'mbrace', 'mrod')
    return np.clip(np.where(leg, v + 0.10 + 0.30 * n2 * (0.3 + 0.9 * crev), v), 0, 1)


def oil(P, N, cav, bone):
    """기름과 그을음 0..1."""
    x, y, d = np.abs(P[:, 0]), P[:, 1], N0 - P[:, 2]
    n1 = NZ.rough(P + 11.3, 14.0)
    s1, s2 = _long(P, 16.0, 0.06, 2.2), _long(P, 34.0, 0.05, 4.4)
    b = _is(bone, 'body', 'rud', 'vrud')
    streak = sm(0.40, 0.80, 0.6 * s1 + 0.4 * s2)
    if form.KIND == 's4':
        # 노즐 둘레의 그을음과 엔진실 배의 기름
        r = np.hypot(P[:, 0], y - 1.33)
        a = sm(10.9, 12.1, d) * sm(0.95, 0.50, r) * (y > 0.7)
        o = np.where(b, 0.55 * a * (0.30 + 0.75 * s1), 0)
        a = np.exp(-(x / 0.30) ** 2) * sm(-0.20, -0.60, y) * sm(8.6, 9.2, d) * sm(12.6, 11.2, d)
        o = np.maximum(o, np.where(b, 0.40 * a * streak, 0))
        a = np.exp(-((x - 0.55) / 0.30) ** 2) * sm(10.4, 11.2, d) * sm(12.6, 11.9, d) * (y > 0.6)
        o = np.maximum(o, np.where(b, 0.22 * a * streak, 0))
    else:
        # 배기구 뒤의 그을음, 프로펠러 뿌리의 기름, 엔진실 배
        a = np.exp(-((x - 0.20) / 0.26) ** 2) * sm(8.85, 9.10, d) * sm(10.3, 9.35, d) * sm(0.15, 0.50, y)
        o = np.where(b, 0.55 * a * (0.25 + 0.85 * s1), 0)
        a = np.exp(-(x / 0.22) ** 2) * sm(0.05, -0.16, y) * sm(8.3, 8.8, d) * sm(10.2, 9.2, d)
        o = np.maximum(o, np.where(b, 0.45 * a * streak, 0))
        o = np.maximum(o, np.where(_is(bone, 'prop'), 0.25 * sm(0.45, 0.15, np.hypot(P[:, 0], y - form.SHAPE.AXIS)) * (0.3 + n1), 0))
    # 착륙 장치의 피스톤 둘레
    leg = _is(bone, 'nleg', 'nfork', 'mleg', 'mfoot')
    return np.clip(np.maximum(o, np.where(leg, 0.32 * sm(0.45, 0.85, n1) * (0.4 + 0.9 * (1 - cav)), 0)), 0, 1)


def hand(P, N, bone, prop, le):
    """닳아서 칠이 벗겨진 곳 0..1. prop: 프로펠러인지, le: 날개 앞전까지의 거리(m, 날개가 아니면 큰 값)."""
    n1, n2 = NZ.rough(P + 21.0, 6.0), NZ.rough(P + 27.0, 38.0)
    h = 0.26 * np.exp(-np.maximum(le, 0) / 0.014) * sm(0.35, 0.80, n1) * (0.30 + 0.8 * n2)
    if form.KIND == 's9':
        r = np.hypot(P[:, 0], P[:, 1] - form.SHAPE.AXIS)
        h = np.where(prop, np.maximum(h, sm(0.5, 1.45, r) * (0.10 + 0.45 * n2)), h)
    return np.clip(h, 0, 1)
