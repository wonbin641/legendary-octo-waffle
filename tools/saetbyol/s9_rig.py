"""샛별-9의 뼈와 자세.

자세(pose)의 값:
  spin 프로펠러 각(도)   ail 에일러론(양수: 왼쪽으로 기울게)   flap 플랩(0..30도)   pitch 꼬리날개(양수: 기수가 올라가게)   yaw 꼬리날개와 방향타(양수: 기수가 왼쪽으로)
  gear 바퀴다리(0 접음 .. 1 내림)   steer 앞바퀴 조향(도)   roll 바퀴 각(도)   pan, tilt 카메라(좌우로, 아래로; 도)   flex 날개 끝이 휘어 올라간 높이(m)
"""
import math
import numpy as np
import form
from form import WINGS, HINGE

NAMES = ['wing_l', 'wing_r', 'ail_l', 'ail_r', 'flap_l', 'flap_r'] + ['ms%d_%s' % (i, s) for i in range(1, 5) for s in 'lr'] + ['body', 'prop', 'rud_l', 'rud_r', 'vrud', 'cam', 'eye',
         'nleg', 'nfork', 'nwheel', 'ndoor_l', 'ndoor_r', 'mleg_l', 'mleg_r', 'mfoot_l', 'mfoot_r', 'mwheel_l', 'mwheel_r', 'mdoor_l', 'mdoor_r']
LIMBER = 14
BEND = (1.0, 10.4)
OPEN = dict(ndoor=-88.0, mdoor=56.0)
_A = {}


def _axis():
    import s9_gear as G
    from s9_body import NOSEBAY, BALL
    from rig import unit, pairs
    x, y, z = np.eye(3)
    A = {}

    def hinge(w, H, a, b, side=0):
        p, q = [(w.at(t, H, 1) + w.at(t, H, -1)) / 2 if side == 0 else w.at(t, H, side) for t in (a, b)]
        return p, unit(q - p)
    W, T, V = WINGS['wing'], WINGS['tail'], WINGS['fin']
    A['ail_l'] = hinge(W, HINGE['wing'] + 0.022, *form.SHAPE.AIL)
    A['flap_l'] = hinge(W, HINGE['wing'] + 0.012, 0.3, 5.40, -1)
    A['rud_l'] = hinge(T, HINGE['tail'] + 0.022, 0.2, 3.14)
    A['vrud'] = hinge(V, HINGE['fin'] + 0.022, 0.15, 0.80)
    A['prop'] = (np.array([0, form.SHAPE.AXIS, form.NOSE - form.SHAPE.PROP]), z)
    A['cam'] = (BALL, y)
    A['eye'] = (BALL, x)
    A['nleg'] = (G.NP, x)
    A['nfork'] = (G.NC, y)
    A['nwheel'] = (G.NW, x)
    w, d0, d1 = NOSEBAY
    A['ndoor_l'] = (np.array([w, -0.352, form.NOSE - d0]), z)
    A['mleg_l'] = (G.P0, G.swing()[0])
    A['mfoot_l'] = (G.K0, y)
    A['mwheel_l'] = (G.W0, x)
    A['mdoor_l'] = (np.array([0.226, -0.318, form.NOSE - 5.7]), z)
    return pairs(A)


def axes():
    if not _A:
        _A.update(_axis())
    return _A


def pose(spin=0.0, ail=0.0, flap=0.0, pitch=0.0, yaw=0.0, gear=1.0, steer=0.0, roll=0.0, pan=0.0, tilt=0.0, flex=0.0):
    import s9_gear as G
    from rig import turn, move, put
    A = axes()
    o = {n: np.eye(4) for n in NAMES}
    o['flex'] = flex
    o['prop'] = turn(*A['prop'], spin)
    o['vrud'] = turn(*A['vrud'], yaw)
    c = o['cam'] = turn(*A['cam'], pan)
    o['eye'] = c @ turn(*A['eye'], tilt)
    dr = min(1.0, gear / 0.3)
    lg = min(1.0, max(0.0, (gear - 0.2) / 0.8))
    f = 1 - lg * lg * (3 - 2 * lg)                            # 접힌 정도
    q = o['nleg'] = turn(*A['nleg'], G.FOLD * f)
    o['nfork'] = q @ turn(*A['nfork'], steer * (1 - f))
    o['nwheel'] = o['nfork'] @ turn(*A['nwheel'], roll * G.R / G.NR)
    for s, e in ((1, '_l'), (-1, '_r')):
        m = np.array([s, 1, 1])
        o['ail' + e] = turn(*A['ail' + e], ail)
        o['flap' + e] = turn(*A['flap' + e], -flap * s)
        o['rud' + e] = turn(*A['rud' + e], pitch * s - yaw)
        o['ndoor' + e] = turn(*A['ndoor' + e], OPEN['ndoor'] * dr * s)
        o['mdoor' + e] = turn(*A['mdoor' + e], OPEN['mdoor'] * dr * s)
        # (거울 쪽 회전: 축의 x를 뒤집고 각의 부호도 뒤집음)
        p, d = A['mleg_l']
        q = o['mleg' + e] = turn(p * m, d * m, G.swing()[1] * f * s)
        k = put(q, G.K0 * m)
        o['mfoot' + e] = move(k - G.K0 * m) @ turn(G.K0 * m, np.array([1.0, 0, 0]), 35.0 * f) @ turn(G.K0 * m, np.array([0, 1.0, 0]), 90.0 * f * s)
        c = k + ((G.W0 - G.K0) * (1 - f) + (G.W1 - G.P0 - (G.K1 - G.P0) / np.linalg.norm(G.K1 - G.P0) * np.linalg.norm(G.K0 - G.P0)) * f) * m
        o['mwheel' + e] = move(c - G.W0 * m) @ turn(G.W0 * m, np.array([1.0, 0, 0]), 90.0 * f + roll)
    return o
