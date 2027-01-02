"""두돈반의 때: 바퀴가 튀긴 흙과 길의 먼지, 바퀴통과 엔진 밑의 기름, 배기구의 그을음, 밟고 만져서 닳은 곳. 자리와 방향만 보고 정합니다."""
import numpy as np
import rig
from form import *
from noise import NZ, ball, sm, streaks

_of = lambda bone, *n: np.isin(bone, [i for i, k in enumerate(rig.NAMES) if k.startswith(n)])
AXLES = (FZ, MZ, RZ)


def _r(P, bone):
    """바퀴의 축에서 떨어진 거리(바퀴가 아니면 9)."""
    r = np.full(len(P), 9.0)
    for n, z in zip(rig.WHEELS, (FZ, FZ, MZ, MZ, RZ, RZ)):
        m = _of(bone, n)
        r[m] = np.hypot(P[m, 1] - AY, P[m, 2] - z)
    return r


def behind(P, a=0.55, b=1.5):
    """바퀴 뒤로 튀는 흙이 닿는 자리 0..1(바퀴마다 뒤쪽의 부채꼴)."""
    o = np.zeros(len(P))
    for z in AXLES:
        d = z - P[:, 2]
        o = np.maximum(o, sm(a * 0.3, a, d) * sm(b + 0.5, b * 0.6, d) * sm(1.45, 0.75, P[:, 1]))
    return o


def dust(P, N, cav, bone):
    """먼지와 흙 0..1."""
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    n1, n2, n3 = NZ.rough(P, 1.5), NZ.rough(P + 3.1, 8.0), NZ.rough(P * [1, 0.30, 1] + 7.7, 12.0)
    up, crev = sm(0.25, 0.95, N[:, 1]), 1 - cav
    wheel = _of(bone, 'wheel')
    d = 0.05 + 0.22 * up * (0.25 + 1.2 * n1) + 0.36 * crev * (0.40 + 0.9 * n2) * sm(2.2, 1.2, y)
    d = d + sm(1.55, 0.45, y) * (0.14 + 0.40 * n2 * (0.5 + 0.9 * n1))                       # 아래일수록 흙
    d = d + 0.42 * behind(P) * sm(0.35, 0.75, x) * (0.10 + 1.1 * n3) * (0.45 + 0.8 * n2)     # 바퀴가 뒤로 튀긴 것
    q = sm(-2.6, -3.3, z) * sm(1.9, 0.9, y)                                                   # 뒷면: 빨려 올라온 먼지
    d = d + 0.34 * q * (0.30 + 0.9 * n3)
    q = sm(2.9, 3.25, z) * sm(1.5, 0.8, y)                                                    # 앞: 앞차가 튀긴 것
    d = d + 0.20 * q * (0.15 + 1.0 * n2)
    d = np.where(wheel, 0.16 + 0.46 * crev * (0.4 + 0.9 * n2) + 0.28 * n2 * n1 + 0.10 * sm(0.10, 0.28, _r(P, bone)), d)
    d = np.where(_of(bone, 'canvas', 'top'), 0.04 + 0.20 * up * (0.2 + 1.1 * n1) + 0.10 * sm(1.95, 1.62, y) * (0.3 + n2), d)
    d = np.where(_of(bone, 'bed') & (np.abs(y - FLOOR) < 0.03) & (N[:, 1] > 0.5), 0.34 + 0.45 * n1 * n2 + 0.2 * sm(0.75, 1.1, x), d)
    return np.clip(d, 0, 1)


def oil(P, N, cav, bone):
    """기름과 그을음 0..1."""
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    n1, n2 = NZ.rough(P + 11.3, 10.0), NZ.rough(P + 5.0, 34.0)
    r = _r(P, bone)
    o = np.where(r < 5, 0.55 * sm(0.14, 0.06, r) * sm(0.30, 0.75, n1), 0)
    for zz in AXLES:                                                   # 축의 기어 집과 이음
        q = np.exp(-((z - zz) / 0.20) ** 2 - (x / 0.30) ** 2)
        o = np.maximum(o, np.where(_of(bone, 'axle'), 0.60 * q * sm(0.35, 0.8, n1) * sm(0.2, -0.6, N[:, 1]), 0))
    o = np.maximum(o, np.where(_of(bone, 'body') & (x < 0.36) & (y < 1.1) & (z > 0.3), 0.45 * sm(0.35, 0.8, n1), 0))      # 엔진과 변속기 밑
    o = np.maximum(o, 0.55 * ball(P, (-0.805, 0.93, 0.25), 0.13) * sm(0.30, 0.7, n1))        # 연료 주입구 둘레
    o = np.maximum(o, 0.62 * ball(P, (0.38, 0.745, -3.12), 0.22) * (0.35 + 0.75 * n1))       # 배기구 둘레의 그을음
    o = np.maximum(o, np.where(_of(bone, 'canvas', 'top', 'wheel'), 0, 0.62 * sm(0.72, 0.35, np.abs(N[:, 1])) * sm(1.0, 1.3, y) * sm(0.12, 0.60, 1 - cav) * (0.62 + 0.45 * n2)))      # 선 면의 부속 둘레의 검은 때
    return np.clip(o, 0, 1)


def hand(P, N, bone, mat, MATS):
    """닳아서 칠이 벗겨진 곳 0..1."""
    n1, n2 = NZ.rough(P + 21.0, 4.0), NZ.rough(P + 27.0, 30.0)
    x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
    up = N[:, 1] > 0.8
    h = np.zeros(len(P))
    step = up & (np.abs(y - 0.985) < 0.03) & (x > 0.58)                # 문 밑의 발판
    h = np.maximum(h, np.where(step, 0.75 * sm(0.30, 0.7, n1) * (0.35 + 0.9 * n2), 0))
    h = np.maximum(h, np.where(_of(bone, 'bed') & up & (np.abs(y - FLOOR) < 0.03), 0.62 * sm(1.1, 0.5, x) * sm(0.35, 0.75, n1) * (0.3 + 0.9 * n2), 0))      # 짐칸 바닥
    h = np.maximum(h, np.where(_of(bone, 'mount') & up, 0.70 * sm(0.35, 0.72, n1) * (0.3 + 0.95 * n2), 0))
    h = np.maximum(h, np.where(_of(bone, 'gate') & (y > BTOP - 0.02), 0.60 * sm(0.35, 0.75, n1) * (0.3 + 0.9 * n2), 0))      # 뒷문의 위
    h = np.maximum(h, np.where(_of(bone, 'bump'), 0.50 * sm(0.48, 0.80, n1) * (0.2 + 0.9 * n2), 0))
    h = np.maximum(h, 0.55 * ball(P, (0.868, 1.680, 0.80), 0.13) * (0.3 + 0.9 * n2))
    h = np.maximum(h, 0.55 * ball(P, (-0.868, 1.680, 0.80), 0.13) * (0.3 + 0.9 * n2))
    h = np.maximum(h, np.where(_of(bone, 'canvas', 'top'), 0.30 * sm(0.50, 0.82, n1) * (0.2 + 0.9 * n2), 0))                   # 덮개의 쓸린 자리
    h = np.maximum(h, np.where(_of(bone, 'wheel') & (_r(P, bone) > 0.255) & (_r(P, bone) < 0.305), 0.45 * sm(0.40, 0.8, n1), 0))
    return np.clip(h, 0, 1)
