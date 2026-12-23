"""때와 손때: 먼지가 앉는 곳, 빗물이 흘러내린 자국, 기름이 번진 곳, 밟고 만져 칠이 닳은 곳. 자리와 방향만 보고 정합니다."""
import numpy as np
import carriage
import gun
import rig
import turret as T
from noise import NZ, ball, sm, streaks


def dust(P, N, cav, bone, pose):
    """먼지와 진흙 0..1."""
    y = P[:, 1]
    up = sm(0.15, 0.95, N[:, 1])
    down = sm(-0.2, -0.8, N[:, 1])
    n1, n2 = NZ.rough(P, 5.0), NZ.rough(P + 3.1, 17.0)
    crev = 1 - cav
    low = np.isin(bone, [rig.IDX[k] for k in ('base', 'leg_l', 'leg_r', 'foot_l', 'foot_r', 'axle_l', 'axle_r', 'wheel_l', 'wheel_r')])
    d = 0.05 + 0.26 * up * (0.65 + 0.7 * n1) + 0.46 * crev * (0.35 + 0.65 * up) * (0.5 + n2)
    # 발판이 되는 회전대 윗면: 신발에 묻어온 흙
    deck = (bone == rig.IDX['turn']) & (y > 0.745) & (y < 0.80)
    d = d + np.where(deck, up * (0.12 + 0.20 * n1 + 0.30 * crev), 0)
    # 아래쪽일수록 흙이 튐
    h = sm(0.72, 0.03, y)
    d = np.where(low, d + 0.30 * h * (0.5 + 0.6 * n1) + 0.14 * h * down, d)
    # 바퀴 뒤쪽으로 튄 흙
    side = np.where(P[:, 0] >= 0, 1.0, -1.0)
    w = np.stack([side * 1.10, np.full(len(P), 0.40), np.full(len(P), -0.45)], 1)
    q = np.exp(-(((P - w) / np.array([0.35, 0.42, 0.55])) ** 2).sum(1))
    d = np.where(low, d + 0.36 * q * sm(0.42, 0.78, n2 * 0.6 + n1 * 0.4), d)
    # 받침 다리의 발과 견인 고리: 땅에 닿음
    foot = np.isin(bone, [rig.IDX['foot_l'], rig.IDX['foot_r']])
    d = np.where(foot, d + 0.30 * sm(0.14, 0.0, y) + 0.1, d)
    # 닫혀 있던 속은 깨끗함
    d = np.where(pose == 1, d * 0.35, d)
    # 도는 포신 묶음은 손질해 둠
    d = np.where(np.isin(bone, [rig.IDX['rotor']]), d * 0.35, d)
    return np.clip(d, 0, 1)


def oil(P, N, cav, bone):
    """기름과 그을음 0..1(어둡고 번들거림)."""
    n1 = NZ.rough(P + 11.0, 12.0)
    crev = 1 - cav
    o = np.zeros(len(P))
    for c, r, k in (((0.17, gun.TR[0], gun.TR[1]), 0.075, 0.9), ((-0.17, gun.TR[0], gun.TR[1]), 0.075, 0.9), ((0.0, gun.BORE, 0.60), 0.16, 0.55), ((*T.OIL[:1], T.OIL[1] - 0.05, T.OIL[2]), 0.10, 0.8),
                    ((0.214, 1.19, 0.32), 0.09, 0.7), ((0.0, *gun.EQB), 0.10, 0.6), ((0.0, *gun.EQA), 0.09, 0.6), (T.DOOR, 0.05, 0.4)):
        o = np.maximum(o, k * ball(P, c, r))
    for s in (1, -1):
        h = np.array([s * 1.02, carriage.HUB[1], carriage.HUB[2]])
        o = np.maximum(o, 0.7 * ball(P, h, 0.10))
        o = np.maximum(o, 0.7 * ball(P, carriage.polar(0.80, carriage.AZ * s, 0.418), 0.07))
    o = o * sm(0.30, 0.62, n1 * 0.75 + crev * 0.55)
    return np.clip(o, 0, 1)


def hand(P, N, bone, mat, MATS):
    """밟고 만져서 닳는 곳 0..1."""
    n1, n2 = NZ.rough(P + 21.0, 9.0), NZ.rough(P + 27.0, 45.0)
    up = sm(0.6, 0.95, N[:, 1])
    y = P[:, 1]
    deck = (bone == rig.IDX['turn']) & (y > 0.745) & (y < 0.80)
    # 사수가 드나드는 뒤쪽과 발 놓는 자리
    way = np.maximum.reduce([ball(P, (0.02, 0.77, -0.30), 0.30), ball(P, (-0.10, 0.77, -0.80), 0.28), 0.7 * ball(P, (0.0, 0.77, 0.35), 0.22)])
    h = np.where(deck, up * way * (0.25 + 0.60 * n2) * sm(0.25, 0.7, n1), 0)
    # 뚜껑 위와 손잡이
    lid = np.isin(bone, [rig.IDX['lid_%d' % i] for i in range(3)] + [rig.IDX['door']])
    h = np.where(lid, np.maximum(h, 0.22 * n2 * sm(0.35, 0.8, n1)), h)
    grip = bone == rig.IDX['grip']
    h = np.where(grip, np.maximum(h, 0.35 + 0.25 * n2), h)
    # 끄는 틀 위(밟고 다님)와 받침 다리
    low = np.isin(bone, [rig.IDX['base'], rig.IDX['leg_l'], rig.IDX['leg_r']])
    h = np.where(low, np.maximum(h, up * (0.10 + 0.40 * n2) * sm(0.35, 0.8, n1)), h)
    return np.clip(h, 0, 1)
