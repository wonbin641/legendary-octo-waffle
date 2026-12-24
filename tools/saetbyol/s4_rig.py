"""샛별-4의 뼈와 자세.

자세(pose)의 값:
  fan 날개바퀴 각(도)   ail 에일러론(양수: 왼쪽으로 기울게 왼쪽 것이 올라감)   flap 플랩(0..30도)   spoil 스포일러(0..50도)
  pitch 꼬리날개(양수: 기수가 올라가게 뒷전이 올라감)   yaw 꼬리날개(양수: 기수가 왼쪽으로)   gear 바퀴다리(0 접음 .. 1 내림)
  steer 앞바퀴 조향(도)   roll 바퀴 각(도)   flex 날개 끝이 휘어 올라간 높이(m)
"""
import math
import numpy as np
import form
from form import WINGS, HINGE

NAMES = ['wing_l', 'wing_r', 'ail_l', 'ail_r', 'flap_l', 'flap_r', 'spoil_l', 'spoil_r', 'body', 'fan', 'rud_l', 'rud_r',
         'nleg', 'nfork', 'nwheel', 'nbrace', 'nrod', 'ndoor_l', 'ndoor_r',
         'mleg_l', 'mleg_r', 'mwheel_l', 'mwheel_r', 'mbrace_l', 'mbrace_r', 'mrod_l', 'mrod_r', 'mdoor_l', 'mdoor_r', 'mfold_l', 'mfold_r', 'odoor_l', 'odoor_r']
LIMBER = 8
BEND = (3.0, form.SHAPE.SPAN / 2)
FOLD = 90.0                                                   # 큰 다리가 접히는 각
OPEN = dict(ndoor=78.0, mdoor=82.0, mfold=-164.0, odoor=-118.0)          # 문짝이 열리는 각(왼쪽)
_A = {}


def _axis():
    import s4_gear as G
    import s4_wings as S
    from rig import unit, pairs
    from s4_body import NOSEBAY
    x, z = np.array([1.0, 0, 0]), np.array([0, 0, 1.0])
    A = {}

    def hinge(w, H, a, b, side=0):
        p, q = [(w.at(t, H, 1) + w.at(t, H, -1)) / 2 if side == 0 else w.at(t, H, side) for t in (a, b)]
        return p, unit(q - p)
    W, T = WINGS['wing'], WINGS['tail']
    A['ail_l'] = hinge(W, HINGE['wing'] + 0.030, *form.SHAPE.AIL)
    A['flap_l'] = hinge(W, 0.715, 2.60, form.SHAPE.FLAPS[1][1], -1)
    A['flap_l'] = (A['flap_l'][0] + [0, -0.035, 0], A['flap_l'][1])
    A['spoil_l'] = hinge(W, form.SHAPE.SPOIL[0], 2.04, form.SHAPE.FLAPS[1][1], 1)
    A['rud_l'] = hinge(T, HINGE['tail'] + 0.030, 0.3, 3.66)
    zf, yf, _ = form.SHAPE.FAN
    A['fan'] = (np.array([0, yf, zf]), z)
    A['nleg'] = (G.NPIV, x)
    A['nfork'] = (G.NYAW, unit(G.NPIV - G.NYAW))
    A['nwheel'] = (G.NAX, x)
    w, d0, d1 = NOSEBAY
    A['ndoor_l'] = (np.array([w + 0.001, -0.548, form.NOSE - d0]), z)
    A['mleg_l'] = (S.PIV, z)
    A['mwheel_l'] = (S.WHEEL, x)
    f = lambda d: S.pod_ring(d, 720)
    lo = lambda d, X: min((abs(p[0] - X), p[1]) for p in f(d) if p[1] < -0.2)[1]
    A['mdoor_l'] = (np.array([S.HOLE[0] - S.ROUND[0] + 0.012, -0.300, S.HOLE[1]]), z)
    m = S.HOLE[0] - 0.03
    A['mfold_l'] = (np.array([m, lo(7.574, m) + 0.034, S.HOLE[1]]), z)          # (겉에서 이만큼 위라야 접힌 두 짝의 안쪽 가로대가 서로 뚫지 않음)
    A['odoor_l'] = (np.array([S.SLOT[1] + 0.002, -0.108, S.HOLE[1]]), z)
    return pairs(A)


def axes():
    if not _A:
        _A.update(_axis())
    return _A


def pose(fan=0.0, ail=0.0, flap=0.0, spoil=0.0, pitch=0.0, yaw=0.0, gear=1.0, steer=0.0, roll=0.0, flex=0.0):
    import s4_gear as G
    from rig import turn, move, aim, put
    A = axes()
    o = {n: np.eye(4) for n in NAMES}
    o['flex'] = flex
    o['fan'] = turn(*A['fan'], fan)
    # 문은 먼저 열리고, 다리는 그 뒤에 내려옴
    dr = min(1.0, gear / 0.35)
    lg = min(1.0, max(0.0, (gear - 0.25) / 0.75))
    lg = lg * lg * (3 - 2 * lg)
    q = o['nleg'] = turn(*A['nleg'], -92.5 * (1 - lg))
    o['nfork'] = q @ turn(*A['nfork'], steer)
    o['nwheel'] = o['nfork'] @ turn(*A['nwheel'], roll * 1.62)
    k = put(q, G.NKNEE)
    o['nbrace'] = aim(G.NANCH, G.NANCH, G.NKNEE, k)
    o['nrod'] = move(k - G.NKNEE) @ aim(G.NKNEE, G.NKNEE, G.NANCH, G.NKNEE + (G.NANCH - k))
    for s, e in ((1, '_l'), (-1, '_r')):
        m = np.array([s, 1, 1])
        # (축의 방향이 왼쪽은 +x, 오른쪽은 -x라서 부호를 맞춤: 양수면 뒷전이 내려감)
        o['ail' + e] = turn(*A['ail' + e], ail)
        o['flap' + e] = turn(*A['flap' + e], -flap * s)
        o['spoil' + e] = turn(*A['spoil' + e], spoil * s)
        o['rud' + e] = turn(*A['rud' + e], pitch * s - yaw)
        o['ndoor' + e] = turn(*A['ndoor' + e], OPEN['ndoor'] * dr * s)
        q = o['mleg' + e] = turn(*A['mleg' + e], -FOLD * (1 - lg) * s)
        o['mwheel' + e] = q @ turn(*A['mwheel' + e], roll * s)
        kn, an = G.KNEE * m, G.ANCH * m
        k = put(q, kn)
        o['mbrace' + e] = aim(an, an, kn, k)
        o['mrod' + e] = move(k - kn) @ aim(kn, kn, an, kn + (an - k))
        d = o['mdoor' + e] = turn(*A['mdoor' + e], -OPEN['mdoor'] * dr * s)
        o['mfold' + e] = d @ turn(*A['mfold' + e], -OPEN['mfold'] * dr * s)
        o['odoor' + e] = turn(*A['odoor' + e], -OPEN['odoor'] * dr * s)
    return o
