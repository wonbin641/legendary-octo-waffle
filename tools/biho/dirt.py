"""비호의 때: 바퀴가 튀긴 흙과 갑판의 먼지, 바퀴통의 기름, 배기구 둘레의 그을음, 밟고 만져서 닳은 곳. 자리와 방향만 보고 정합니다."""
import numpy as np
import rig
from form import *
from noise import NZ, ball, sm, streaks

_of = lambda bone, *n: np.isin(bone, [i for i, k in enumerate(rig.NAMES) if k.startswith(n)])
HUBS = [('wheel%d' % i, WHEEL_Y, WHEEL_Z[i]) for i in range(6)] + [('spr', SPROCKET[1], SPROCKET[0]), ('idl', IDLER[1], IDLER[0])] + [('rol%d' % i, ROLLERS[i][1], ROLLERS[i][0]) for i in range(3)]


def _r(P, bone):
    """바퀴마다의 축에서 떨어진 거리(바퀴가 아니면 9)."""
    r = np.full(len(P), 9.0)
    for n, y, z in HUBS:
        m = _of(bone, n)
        r[m] = np.hypot(P[m, 1] - y, P[m, 2] - z)
    return r


def upright(P, N, bone):
    """치마보다 높은 선 면(차체와 포탑의 옆과 앞뒤) 0..1."""
    return sm(0.75, 0.45, np.abs(N[:, 1])) * (sm(1.12, 1.24, P[:, 1]) * _of(bone, 'hull') + _of(bone, 'tur', 'guns', 'pods', 'look', 'radar'))


def dust(P, N, cav, bone):
    """먼지와 흙 0..1."""
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    n1, n2, n3 = NZ.rough(P, 1.5), NZ.rough(P + 3.1, 8.0), NZ.rough(P * [1, 0.30, 1] + 7.7, 12.0)
    up = sm(0.25, 0.95, N[:, 1])
    crev = 1 - cav
    # (선 면의 부속 둘레에는 마른 흙보다 검은 때가 낌: oil의 끝)
    d = 0.05 + 0.24 * up * (0.25 + 1.2 * n1) + 0.44 * crev * (0.40 + 0.9 * n2) * (1 - 0.65 * upright(P, N, bone))
    hull = _of(bone, 'hull', 'arm')
    # 아래일수록 흙: 아랫차체와 바퀴 팔
    d = d + np.where(hull, sm(1.35, 0.35, y) * (0.16 + 0.42 * n2 * (0.5 + 0.9 * n1)), 0)
    # 궤도가 튀긴 흙: 치마의 아래와 옆면의 뒤쪽, 앞 흙받이, 뒷면의 양쪽
    side = np.exp(-((y - 0.95) / 0.42) ** 2) * (x > 1.45) * (0.35 + 0.65 * sm(1.0, -3.0, z))
    d = d + np.where(hull, 0.42 * side * (0.10 + 1.1 * n3) * (0.45 + 0.8 * n2), 0)
    q = sm(2.75, 3.2, z) * sm(1.45, 0.75, y)
    d = d + np.where(hull, 0.36 * q * (0.15 + 1.0 * n2), 0)
    q = sm(-3.05, -3.30, z) * sm(1.75, 0.70, y) * (0.35 + 0.65 * sm(0.75, 1.15, x))
    d = d + np.where(hull, 0.46 * q * (0.12 + 1.05 * n3) * (0.5 + 0.8 * n2), 0)
    # 바퀴: 오목한 데마다
    r = _r(P, bone)
    w = r < 5
    d = np.where(w, 0.14 + 0.46 * crev * (0.4 + 0.9 * n2) + 0.30 * n2 * n1 + 0.10 * sm(0.10, 0.28, r), d)
    # 포탑은 덜함
    d = np.where(_of(bone, 'tur', 'guns', 'pods', 'look', 'radar', 'bar', 'whip'), d * 0.80, d)
    return np.clip(d, 0, 1)


def oil(P, N, cav, bone):
    """기름과 그을음 0..1."""
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    n1, n2 = NZ.rough(P + 11.3, 10.0), NZ.rough(P + 5.0, 34.0)
    o = np.zeros(len(P))
    # 바퀴통에서 번진 기름
    r = _r(P, bone)
    o = np.maximum(o, np.where(r < 5, 0.62 * sm(0.135, 0.05, r) * sm(0.30, 0.75, n1), 0))
    # 완충기와 팔의 굴대
    for c in WHEEL_Z:
        q = np.exp(-(((z - c - ARM) / 0.10) ** 2 + ((y - ARM_Y) / 0.10) ** 2))
        o = np.maximum(o, np.where(_of(bone, 'hull', 'arm'), 0.55 * q * sm(0.35, 0.8, n1), 0))
    # 포가 드나드는 자리와 포탑이 도는 둘레
    o = np.maximum(o, np.where(_of(bone, 'guns'), 0.40 * np.exp(-((z - 0.14) / 0.10) ** 2) * sm(0.35, 0.8, n1), 0))
    q = np.hypot(P[:, 0], z - TZ)
    o = np.maximum(o, np.where(_of(bone, 'hull') & (y > 1.85), 0.42 * np.exp(-((q - RING) / 0.06) ** 2) * sm(0.40, 0.8, 0.6 * n1 + 0.4 * n2), 0))
    # 갑판의 몇 군데 흘린 자리
    for c, s in (((0.95, DECK, 1.05), 0.16), ((-0.55, DECK, -2.75), 0.20), ((1.10, DECK, -2.35), 0.14)):
        o = np.maximum(o, np.where(_of(bone, 'hull'), 0.50 * ball(P, c, s) * sm(0.38, 0.72, n1), 0))
    # 배기 격자의 그을음: 오른쪽 앞 갑판과 그 옆면의 위
    g = np.exp(-(((z - 1.30) / 0.42) ** 2)) * np.where(P[:, 0] < 0, sm(-0.70, -1.05, P[:, 0]), 0) * sm(1.35, 1.75, y)
    o = np.maximum(o, np.where(_of(bone, 'hull'), 0.62 * g * (0.35 + 0.75 * n1), 0))
    # 볼트와 부속의 둘레에 낀 검은 때
    o = np.maximum(o, 0.80 * upright(P, N, bone) * sm(0.12, 0.60, 1 - cav) * (0.62 + 0.45 * n2))
    return np.clip(o, 0, 1)


def hand(P, N, bone, mat, MATS):
    """닳아서 칠이 벗겨진 곳 0..1."""
    n1, n2 = NZ.rough(P + 21.0, 4.0), NZ.rough(P + 27.0, 30.0)
    x, y, z = P[:, 0], P[:, 1], P[:, 2]
    up = N[:, 1] > 0.8
    # 사람이 밟는 갑판: 운전병 자리 둘레, 포탑 앞, 뒤로 가는 길
    w = np.where(_of(bone, 'hull') & up & (y > 1.88), 1.0, 0.0)
    q = np.maximum.reduce([ball(P, (0.95, DECK, 1.15), 0.55), ball(P, (0.1, DECK, 1.35), 0.60), ball(P, (1.15, DECK, -2.6), 0.55), ball(P, (-1.2, DECK, -2.7), 0.50)])
    h = 0.62 * w * q * sm(0.35, 0.78, n1) * (0.25 + 0.95 * n2)
    # 포탑 지붕의 뚜껑 둘레
    q = np.maximum(ball(P, (0.0, ROOF, -0.70), 0.45), ball(P, (0.35, ROOF, -0.1), 0.35))
    h = np.maximum(h, np.where(_of(bone, 'tur') & up & (y > 2.70), 0.50 * q * sm(0.40, 0.8, n1) * (0.25 + 0.9 * n2), 0))
    # 톱니와 바퀴의 쇠 테는 궤도에 갈려 반들거림
    t = np.isin(mat, [MATS.index(n) for n in ('tooth',)])
    r = _r(P, bone)
    h = np.where(t, np.maximum(h, sm(0.20, 0.285, r) * (0.55 + 0.45 * n2)), h)
    return np.clip(h, 0, 1)
