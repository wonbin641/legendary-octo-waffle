"""두 군인의 자세를 풉니다: 손이 손잡이에, 눈이 접안부에, 엉덩이가 안장에, 발이 땅에 닿게 관절을 돌림(최소 제곱).

자세는 셋입니다. aim: 앉아서 겨누는 사수. radio: 옆에 서서 한 손을 사수의 어깨에 얹고 무전기를 든 관측병. look: 쌍안경을 든 관측병.
천은 쉬는 자세(두 팔을 비스듬히 내린 바탕 메시의 자세)에서 입혀 이 자세까지 움직이며 주름을 잡으므로, 그 사이의 자세도 here(t)로 냅니다."""
import os
import sys
import numpy as np
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation as Ro
import form
import man
from man import rot

unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)
# 매개 변수의 자리: 이름 -> 몇 개. 'x.L'과 'x.R'은 따로
PARTS = [('move', 3), ('root', 3), ('low', 3), ('high', 3), ('neck', 3), ('head', 3)] + [(n + s, k) for s in ('.L', '.R') for n, k in (('clav', 3), ('arm', 3), ('elbow', 1), ('roll', 1), ('wrist', 3), ('hip', 3), ('knee', 1), ('foot', 3))]
AT, _k = {}, 0
for n_, w_ in PARTS:
    AT[n_] = slice(_k, _k + w_)
    _k += w_
N = _k


class Poser:
    def __init__(s, who):
        s.m = m = man.Man(who)
        s.h = {e: {b: m.H[m.i[b + e]] for b in ('clavicle', 'upperarm01', 'lowerarm01', 'wrist', 'upperleg01', 'upperleg02', 'lowerleg01', 'foot', 'finger2-1', 'finger3-1', 'finger4-1', 'finger5-1', 'finger1-1')} for e in ('.L', '.R')}
        s.axis = {}
        for e in ('.L', '.R'):
            h = s.h[e]
            u, f = unit(h['lowerarm01'] - h['upperarm01']), unit(h['wrist'] - h['lowerarm01'])
            s.axis['elbow' + e] = unit(np.cross(u, f))            # 이 축으로 +돌면 더 굽음
            s.axis['fore' + e] = f
            t, c = unit(h['lowerleg01'] - h['upperleg02']), unit(h['foot'] - h['lowerleg01'])
            s.axis['knee' + e] = np.array([1.0, 0, 0])            # +돌면 정강이가 뒤로 접힘
            s.axis['arm' + e] = u
        s.nb = len(m.B)

    def turns(s, p):
        g = lambda n: p[AT[n]]
        o = {'root': rot(g('root'))}
        for b in ('spine05', 'spine04'):
            o[b] = rot(g('low') / 2)
        for b in ('spine03', 'spine02', 'spine01'):
            o[b] = rot(g('high') / 3)
        for b in ('neck01', 'neck02', 'neck03'):
            o[b] = rot(g('neck') / 3)
        o['head'] = rot(g('head'))
        for e in ('.L', '.R'):
            o['clavicle' + e] = rot(g('clav' + e))
            a = g('arm' + e)
            o['shoulder01' + e] = rot(a * 0.25)
            o['upperarm01' + e] = rot(a * 0.75)
            o['lowerarm01' + e] = rot(s.axis['elbow' + e] * g('elbow' + e)[0])
            r = g('roll' + e)[0]
            o['lowerarm02' + e] = rot(s.axis['fore' + e] * r * 0.55)
            o['wrist' + e] = rot(g('wrist' + e)) @ rot(s.axis['fore' + e] * r * 0.45)
            h = g('hip' + e)
            o['upperleg01' + e] = rot(h * 0.45)
            o['upperleg02' + e] = rot(h * 0.55)
            o['lowerleg01' + e] = rot(s.axis['knee' + e] * g('knee' + e)[0])
            o['foot' + e] = rot(g('foot' + e))
        return o

    def G(s, p):
        return s.m.pose(s.turns(p), p[AT['move']])

    def at(s, G, b, q=None):
        k = s.m.i[b]
        q = s.m.H[k] if q is None else q
        return G[k][:3, :3] @ q + G[k][:3, 3]

    def hand(s, G, e):
        """손의 틀: (주먹 마디 가운데, 새끼에서 검지 쪽, 손바닥이 보는 쪽, 손가락이 뻗은 쪽)."""
        h = s.h[e]
        k = s.m.i['wrist' + e]
        R = G[k][:3, :3]
        a = unit(h['finger2-1'] - h['finger5-1'])
        f = (h['finger3-1'] + h['finger4-1']) / 2 - h['wrist']
        f = unit(f - a * (a @ f))
        n = np.cross(f, a) * (1 if e == '.L' else -1)            # 손바닥 쪽
        c = (h['finger3-1'] + h['finger4-1']) / 2
        return R @ c + G[k][:3, 3], R @ a, R @ n, R @ f

    def eye(s, G, e):
        """눈알의 앞(각막), 그리고 머리가 보는 쪽과 머리 위쪽."""
        k = s.m.i['head']
        q = s.m.H[s.m.i['eye' + e]] + np.array([0, 0, 0.0125])
        return G[k][:3, :3] @ q + G[k][:3, 3], G[k][:3, :3] @ np.array([0, 0, 1.0]), G[k][:3, :3] @ np.array([0, 1.0, 0])


REG = {'move': 0.0, 'root': 0.3, 'low': 1.0, 'high': 1.0, 'neck': 1.1, 'head': 1.0, 'clav': 1.1, 'arm': 0.06, 'elbow': 0.03, 'roll': 0.12, 'wrist': 0.35, 'hip': 0.03, 'knee': 0.01, 'foot': 0.05}


def solve(ps, res, start, reg=None, rest=None, it=60):
    w = np.zeros(N)
    for n, _ in PARTS:
        w[AT[n]] = {**REG, **(reg or {})}[n.split('.')[0]]
    r0 = np.zeros(N) if rest is None else rest
    f = lambda p: np.concatenate([np.concatenate([np.atleast_1d(a) * 1.0 for a in res(ps.G(p))]), (p - r0) * w * 0.12])
    o = least_squares(f, start, max_nfev=it, x_scale=1.0, ftol=1e-7, xtol=1e-7)
    return o.x, f(o.x)


SEATH = 0.171                                # 앉았을 때 안장 윗면에서 root 관절까지(엉덩이 살이 7 mm쯤 눌림)
PALM = (0.0285, -0.012)                      # 쥔 막대의 가운데: 마디에서 손바닥 쪽으로, 손가락 반대쪽으로


def grip(ps, G, e, c, a, n, wn=0.06, palm=PALM):
    """막대(가운데 c, 위쪽 a)를 쥔 손. n: 손바닥이 볼 쪽."""
    k, ax, pn, f = ps.hand(G, e)
    q = k + pn * palm[0] + f * palm[1]
    return [(q - c) * 12, (ax - unit(a)) * 0.55, (pn - unit(n)) * wn]


def lift(p, elev, turn=0.0):
    """신궁의 자리 p를 elev도 든 자리로."""
    import rig
    R = rig.rx(elev)
    return R @ (np.asarray(p, float) - form.PV) + form.PV, R


FEET = {'.L': np.array([0.455, 0.0, 0.130]), '.R': np.array([-0.265, 0.0, 0.150])}
PELVIS = 0.16                                # 앉은 골반이 뒤로 누운 각(rad)
SOLE = 0.027                                 # 군화 밑창의 두께: 맨발의 바닥이 이만큼 떠 있음
E0 = 22.0                                    # 이 각도로 든 자세에서 만듦(사진의 각)


def bottom(ps, G):
    """엉덩이가 닿는 자리: 가장 낮은 점들의 (가운데 x, 높이, 가운데 z)."""
    m = ps.m
    k = np.zeros(man.NB, bool)
    w = m.X[:man.NB]
    k = w[:, [m.i[b] for b in ('root', 'pelvis.L', 'pelvis.R', 'upperleg01.L', 'upperleg01.R')]].sum(1) > 0.55
    V = m.skin(G)[:man.NB][k]
    c = ps.at(G, 'root')
    V = V[np.abs(V[:, 2] - c[2]) < 0.17]
    y = V[:, 1].min()
    q = V[V[:, 1] < y + 0.012]
    return np.array([q[:, 0].mean(), y, (q[:, 2].min() + q[:, 2].max()) / 2])


def aim(elev=E0, start=None, ps=None, palms=None):
    """안장에 앉아 겨눔. palms: 두 손바닥이 보는 쪽(발사관의 틀에서; 주면 손이 손잡이를 돌지 않고 그대로 쥠)."""
    ps = ps or Poser('gunner')
    m = ps.m
    S = form.SEAT
    T0, T1 = lift((form.TX, form.TY, form.Z0), elev)[0], lift((form.TX, form.TY, form.Z1), elev)[0]
    TD = unit(T1 - T0)
    goal = np.array([S[0], S[1] + SEATH, S[2]])
    eye, R = lift(form.EYE, elev)
    look = R @ np.array([0, 0, 1.0])
    gl, _ = lift(form.GRIPS[0], elev)
    gr, _ = lift(form.GRIPS[1], elev)
    ax = R @ form.GAXIS
    p0 = np.zeros(N)
    p0[AT['move']] = np.array([S[0], S[1] + SEATH, S[2]]) - m.H[m.i['root']]
    for e, sx in (('.L', 1), ('.R', -1)):
        p0[AT['hip' + e]] = (-1.45, sx * 0.55, 0)
        p0[AT['knee' + e]] = 1.45
        p0[AT['arm' + e]] = (-0.75, -sx * 0.35, 0.0)
        p0[AT['elbow' + e]] = 0.2
        p0[AT['foot' + e]] = (0.0, 0, 0)
    if start is not None:
        p0 = start

    def res(G):
        o = [(ps.at(G, 'root') - goal) * [6, 14, 6]]
        sh = ps.at(G, 'upperarm01.R')         # 오른어깨는 발사관에서 떨어져 있어야 함(살 5 cm, 옷 2.5 cm)
        o.append(np.array([max(0.0, 0.0475 + 0.074 - np.linalg.norm(sh - T0 - TD * ((sh - T0) @ TD)))]) * 9)
        k = m.i['root']
        o += [(G[k][:3, :3] @ np.array([1.0, 0, 0]) - unit([1, 0, 0.0])) * 0.25, (G[k][:3, :3] @ np.array([0, 1.0, 0]) - [0, np.cos(PELVIS), -np.sin(PELVIS)]) * 0.55]
        q, f, u = ps.eye(G, '.R')
        o += [(q - (eye - look * 0.0165)) * 14, (f - unit(look + np.array([-0.02, 0.0, 0]))) * 0.55, (u @ unit([1.0, 0.0, 0.0]) + 0.05) * 0.4]
        if palms is None:
            o += grip(ps, G, '.L', gl, ax, (-1.0, 0.05, 0.25)) + grip(ps, G, '.R', gr, ax, (1.0, 0.05, 0.25))
        else:
            o += grip(ps, G, '.L', gl, ax, R @ palms['.L'], 0.8) + grip(ps, G, '.R', gr, ax, R @ palms['.R'], 0.8)
        for e, sx in (('.L', 1), ('.R', -1)):
            a = ps.at(G, 'foot' + e)
            o.append((a - (FEET[e] + [0, m.H[m.i['foot' + e]][1] + SOLE, 0])) * 9)
            k = m.i['foot' + e]
            yaw = 0.42 * sx
            o += [(G[k][:3, :3] @ np.array([0, 1.0, 0]) - [0, 1, 0]) * 0.8, (G[k][:3, :3] @ np.array([0, 0, 1.0]) - [np.sin(yaw), 0, np.cos(yaw)]) * 0.25]
            kn = ps.at(G, 'lowerleg01' + e)
            o.append((kn - (np.array([0.410, 0.50, 0.115]) if sx > 0 else np.array([-0.245, 0.50, 0.135]))) * 1.6)
            el = ps.at(G, 'lowerarm01' + e)       # 팔꿈치는 아래, 조금 밖으로
            sh = ps.at(G, 'upperarm01' + e)
            o.append((el - (sh + [0.065 * sx, -0.205, 0.140])) * 0.55)
        return o
    z = np.zeros(N)                          # (앉은 등: 골반은 뒤로 눕고 허리는 둥글게)
    z[AT['low']], z[AT['high']], z[AT['neck']] = (0.26, 0, 0), (0.16, 0, 0), (-0.05, 0, 0)
    for k in range(4):
        p, r = solve(ps, res, p0, reg={'root': 0.0}, rest=z)
        d = np.array([S[0], S[1] - 0.007, S[2]]) - bottom(ps, ps.G(p))        # 닿는 자리를 안장 가운데로
        if np.abs(d[1]) < 0.001 and abs(d[2]) < 0.012:
            break
        goal += d * [0, 1, 0.7]
        p0 = p
    return ps, p, r


def clear(ps, p, elev, r=0.0475):
    """몸(머리, 목, 가슴, 팔)의 점이 발사관의 겉에서 얼마나 떨어졌는지(m, 음수면 파고듦)와 그 점의 자리."""
    V = ps.m.skin(ps.G(p))[:man.NB]
    a, R = lift((form.TX, form.TY, form.Z0), elev)
    b, _ = lift((form.TX, form.TY, form.Z1), elev)
    d = (b - a) / np.linalg.norm(b - a)
    t = np.clip((V - a) @ d, 0, np.linalg.norm(b - a))
    q = np.linalg.norm(V - a - t[:, None] * d, axis=1) - r
    i = int(np.argmin(q))
    return q[i], V[i], q


STAND = np.array([0.560, 0.0, -0.745])       # 관측병이 선 자리(두 발의 가운데)


def shoulder(gun):
    """사수의 왼어깨 뒤쪽 윗면: 관측병의 오른손이 닿는 자리."""
    ps, p = gun
    G = ps.G(p)
    a, b = ps.at(G, 'upperarm01.L'), ps.at(G, 'neck01')
    return a * 0.66 + b * 0.34 + np.array([0.004, 0.060, -0.040])


def legs(ps, G, feet, yaws, bend):
    """딛고 선 두 다리. 무릎은 발끝이 향한 쪽으로만 굽음(bend: 엉덩이와 발목을 이은 줄에서 앞으로 나온 만큼)."""
    m, o = ps.m, []
    for e in ('.L', '.R'):
        a = ps.at(G, 'foot' + e)
        o.append((a - (feet[e] + np.array([0, m.H[m.i['foot' + e]][1] + SOLE, 0]))) * 9)
        k = m.i['foot' + e]
        d, s = np.array([np.sin(yaws[e]), 0, np.cos(yaws[e])]), np.array([np.cos(yaws[e]), 0, -np.sin(yaws[e])])
        o += [(G[k][:3, :3] @ np.array([0, 1.0, 0]) - [0, 1, 0]) * 0.8, (G[k][:3, :3] @ np.array([0, 0, 1.0]) - d) * 0.6]
        h, kn = ps.at(G, 'upperleg01' + e), ps.at(G, 'lowerleg01' + e)
        H = ps.h[e]
        r0 = H['lowerleg01'] - (H['upperleg01'] + H['foot']) / 2        # (쉬는 자세의 무릎도 줄에서 조금 벗어나 있음)
        r = kn - (h + a) / 2
        o += [[(r @ d - bend[e]) * 3.0, (r @ s - r0[0]) * 6.0], (G[m.i['lowerleg01' + e]][:3, :3] @ np.array([1.0, 0, 0]) - s) * 0.35]
    return o


YAW = -0.16                                  # 몸이 향한 쪽(살짝 오른쪽: 사수와 하늘을 함께 봄)
HFEET = {'.L': STAND + [0.150, 0, 0.060], '.R': STAND + [-0.125, 0, -0.045]}
HYAW = {'.L': 0.24 + YAW, '.R': -0.20 + YAW}
BEND = {'.L': 0.040, '.R': 0.022}             # 오른다리에 몸을 싣고 왼다리는 조금 풀어 둠


def stand(ps, G, back=0.0):
    m = ps.m
    k = m.i['root']
    f = np.array([np.sin(YAW), 0, np.cos(YAW)])
    c = ps.at(G, 'root')
    return [(c - (STAND + [-0.004, m.H[m.i['root']][1] - 0.007 + SOLE, -0.045])) * [4, 9, 4], (G[k][:3, :3] @ np.array([0, 0, 1.0]) - f) * 0.5] + legs(ps, G, HFEET, HYAW, BEND)


def radio(gun, ps=None):
    """한 손은 사수의 어깨에, 한 손은 입 앞의 무전기에."""
    ps = ps or Poser('helper')
    m = ps.m
    q = shoulder(gun)
    p0 = np.zeros(N)
    p0[AT['move']] = STAND + [0, 0, -0.05] - m.H[m.i['root']] * [1, 0, 1]
    p0[AT['root']] = (0, YAW, 0)
    p0[AT['arm.R']] = (-0.5, 0.1, 0.2)
    p0[AT['elbow.R']] = -0.5
    p0[AT['arm.L']] = (-0.55, -0.5, -0.4)
    p0[AT['elbow.L']] = 1.35

    def res(G):
        o = stand(ps, G)
        # 오른손: 손바닥을 어깨 윗면에, 손가락은 앞으로
        k, ax, pn, f = ps.hand(G, '.R')
        o += [(k + pn * 0.016 - q) * 10, (pn - unit([0.05, -1.0, 0.18])) * 0.45, (f - unit([-0.45, -0.05, 1.0])) * 0.25]
        # 윗몸은 곧게: 어깨에 손을 얹느라 기울지 않음
        c = G[m.i['spine01']][:3, :3] @ np.array([0, 1.0, 0])
        o.append((c - unit([-0.03, 1.0, 0.05])) * 0.8)
        # 머리: 앞의 하늘을 살짝 올려다봄
        e, fw, up = ps.eye(G, '.L')
        o += [(fw - unit([-0.16, 0.14, 1.0])) * 0.6, (up - unit([0.03, 1.0, -0.13])) * 0.3]
        # 왼손의 무전기: 입 앞, 위쪽이 귀 쪽으로 누움
        mouth = ps.at(G, 'head', m.V[MOUTH].mean(0))
        R = G[m.i['head']][:3, :3]
        c = mouth + R @ np.array([0.040, -0.030, 0.062])
        o += grip(ps, G, '.L', c, R @ unit([0.52, 0.80, -0.10]), R @ unit([-0.55, 0.25, -0.75]), 0.22)
        el, sh = ps.at(G, 'lowerarm01.L'), ps.at(G, 'upperarm01.L')
        o.append((el - (sh + [0.095, -0.235, 0.130])) * 0.8)
        return o
    p, r = solve(ps, res, p0)
    return ps, p, r


def binocular(G, ps):
    """쌍안경의 자리: (가운데, 돌림 3x3: 열이 왼쪽, 위, 앞). 두 눈 앞."""
    m = ps.m
    a, f, u = ps.eye(G, '.L')
    b, _, _ = ps.eye(G, '.R')
    R = G[m.i['head']][:3, :3]
    return (a + b) / 2 + f * 0.0140, R


def look(ps=None, start=None):
    """두 손으로 쌍안경을 눈에 댐."""
    ps = ps or Poser('helper')
    m = ps.m
    p0 = np.zeros(N) if start is None else start.copy()
    if start is None:
        p0[AT['move']] = STAND + [0, 0, -0.05] - m.H[m.i['root']] * [1, 0, 1]
        p0[AT['root']] = (0, YAW, 0)
    for e, sx in (('.L', 1), ('.R', -1)):
        p0[AT['arm' + e]] = (-0.8, -sx * 0.45, -sx * 0.1)
        p0[AT['elbow' + e]] = 1.35
        p0[AT['wrist' + e]] = 0

    def res(G):
        o = stand(ps, G)
        e, fw, up = ps.eye(G, '.L')
        o += [(fw - unit([-0.10, 0.30, 1.0])) * 0.6, (up - unit([0.0, 1.0, -0.30])) * 0.3]
        c, R = binocular(G, ps)
        for e, sx in (('.L', 1), ('.R', -1)):
            # 통을 바깥에서 감싸 쥠: 엄지는 밑, 손가락은 위
            q = c + R @ np.array([sx * 0.036, -0.006, 0.088])
            o += grip(ps, G, e, q, R @ unit([0.0, 0.10, -1.0]), R @ unit([-sx * 0.96, -0.26, 0.0]), 0.3, (0.0435, -0.016))
            el, sh = ps.at(G, 'lowerarm01' + e), ps.at(G, 'upperarm01' + e)
            o.append((el - (sh + [0.075 * sx, -0.225, 0.165])) * 0.8)
        return o
    p, r = solve(ps, res, p0)
    return ps, p, r


def _mouth():
    """입술 가운데의 점들(바탕 메시의 번호)."""
    V = man.shape(man.LOOK['helper'])
    j = man.skeleton()[0]['joints']
    F, G = man.read()[2], man.read()[4]
    b = V[:man.NB]
    e = V[np.unique(F[G['joint-mouth']])].mean(0) if 'joint-mouth' in G else None
    k = np.abs(b[:, 0]) < 0.012
    return np.nonzero(k & (np.linalg.norm(b - e, axis=1) < 0.03))[0] if e is not None else np.nonzero(k)[0][:1]


MOUTH = _mouth()


def path(name):
    return os.path.join(form.WORK, 'pose_%s.npz' % name)


def saved(name):
    d = np.load(path(name))
    return d['p']


if __name__ == '__main__':
    os.makedirs(form.WORK, exist_ok=True)
    import time
    t = time.time()
    ps, p, r = aim()
    np.savez(path('aim'), p=p)
    G = ps.G(p)
    V = ps.m.skin(G)
    print('aim %.1f초' % (time.time() - t), '발사관까지 mm', round(clear(ps, p, E0)[0] * 1000), clear(ps, p, E0)[1].round(2), '눈 어긋남 mm', ((ps.eye(G, '.R')[0] - (lift(form.EYE, E0)[0] - lift(form.EYE, E0)[1] @ np.array([0, 0, 0.0165]))) * 1000).round(1), '엉덩이', bottom(ps, G).round(3), '발 y', V[:man.NB, 1].min().round(3))
    for e, g in (('.L', 0), ('.R', 1)):
        k, a, n, f = ps.hand(G, e)
        print('손', e, ((k + n * PALM[0] + f * PALM[1] - lift(form.GRIPS[g], E0)[0]) * 1000).round(1), '축', (a @ (lift(form.GRIPS[g], E0)[1] @ form.GAXIS)).round(3), '바닥', n.round(2), '손가락', f.round(2))
    hs, h, r = radio((ps, p))
    np.savez(path('radio'), p=h)
    G = hs.G(h)
    print('radio %.1f초' % (time.time() - t), '오른손 mm', ((lambda k, a, n, f: k + n * .013)(*hs.hand(G, '.R')) - shoulder((ps, p))).round(3) * 1000, '발 y', hs.m.skin(G)[:man.NB, 1].min().round(3))
    hs, l, r = look(start=h)
    np.savez(path('look'), p=l)
    G = hs.G(l)
    print('look %.1f초' % (time.time() - t), '발 y', hs.m.skin(G)[:man.NB, 1].min().round(3))
