"""최종장의 병사 둘: 우리 공군 병사(airman)와 북한 공수부대원(para)의 얼굴과 선 자세를 신궁 군인의 도구(tools/singung)에 더합니다.

얼굴은 누구의 것도 아닙니다. MakeHuman의 모양 값(CC0)을 섞어 지어낸 것이고, 사진 속 사람도 실제 인물도 닮게 하지 않았습니다.
두 사람은 자세 하나(ready: 다리를 벌리고 서서 소총을 가슴 앞에 비껴 듦)로 옷의 주름을 잡습니다. 게임에서 하는 몸짓(겨누기, 달리기,
앉기, 쓰러지기)의 한가운데쯤이라 어느 쪽으로 움직여도 옷이 덜 늘어납니다. 게임의 뼈도 이 자세를 쉬는 자세로 삼습니다.

  python look.py            두 사람의 자세를 풀고 손가락을 접음(30초쯤)
좌표는 게임과 같습니다(m, y가 위, +z가 앞, +x가 그 사람의 왼쪽)."""
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
os.environ['SINGUNG_WORK'] = WORK = os.environ.get('TROOPS_WORK', os.path.join(ROOT, 'build', 'troops'))
sys.path[1:1] = [os.path.join(HERE, '..', 'singung'), os.path.join(HERE, '..', 'vulcan')]
import form
import hands
import man
import poses
import skin
from man import both
from poses import unit

WHO = ('airman', 'para')
YOUNG = {**man.BODY}
form.OF.update({w + '_ready': w for w in WHO})
man.LOOK.update({
    # 공군 병사: 스물한 살쯤, 둥근 데 없이 순한 얼굴
    'airman': {**YOUNG, 'macrodetails/height/male-young-averagemuscle-averageweight-maxheight': 0.19, 'head/head-oval': 0.30, 'head/head-round': 0.15, 'head/head-fat-decr': 0.10,
               **both('eyes/eye-scale-incr', 0.06), **both('eyes/eye-epicanthus-in', 0.60), **both('eyes/eye-eyefold-down', 0.24), **both('eyes/eye-corner2-up', 0.06),
               'nose/nose-width2-decr': 0.16, 'nose/nose-width3-decr': 0.14, 'nose/nose-scale-vert-incr': 0.06, 'nose/nose-hump-decr': 0.06,
               'mouth/mouth-lowerlip-volume-incr': 0.08, 'mouth/mouth-scale-horiz-incr': 0.05,
               'chin/chin-width-decr': 0.10, 'chin/chin-bones-incr': 0.08, 'chin/chin-prominent-incr': 0.10, **both('cheek/cheek-volume-decr', 0.12), 'neck/neck-scale-horiz-incr': 0.05},
    # 공수부대원: 서른 가까운, 마르고 광대가 선 얼굴
    'para': {**YOUNG, 'macrodetails/height/male-young-averagemuscle-averageweight-maxheight': 0.10, 'head/head-rectangular': 0.30, 'head/head-diamond': 0.18, 'head/head-fat-decr': 0.42, 'head/head-age-incr': 0.22,
             **both('eyes/eye-scale-decr', 0.08), **both('eyes/eye-epicanthus-in', 0.62), **both('eyes/eye-eyefold-down', 0.34), **both('eyes/eye-height2-decr', 0.22), **both('eyes/eye-corner2-up', 0.16),
             'nose/nose-hump-incr': 0.20, 'nose/nose-width2-decr': 0.10, 'nose/nose-width3-incr': 0.06, 'nose/nose-scale-depth-incr': 0.12, 'nose/nose-scale-vert-incr': 0.14,
             'mouth/mouth-angles-down': 0.22, 'mouth/mouth-upperlip-volume-decr': 0.18, 'mouth/mouth-lowerlip-volume-decr': 0.10, 'mouth/mouth-scale-horiz-incr': 0.08,
             'chin/chin-bones-incr': 0.34, 'chin/chin-width-incr': 0.12, 'chin/chin-prominent-incr': 0.12, **both('cheek/cheek-bones-incr', 0.55), **both('cheek/cheek-volume-decr', 0.55), 'eyebrows/eyebrows-trans-down': 0.25, 'forehead/forehead-temple-decr': 0.12},
})
skin.BROW.update(airman='eyebrow008', para='eyebrow012')
skin.TONE.update(airman=(0.95, 0.925, 0.895), para=(0.86, 0.80, 0.735))

# ---- 두 발과 소총이 있는 자리(키 1.73 m인 사람의 것; 키만큼 늘림) ----
FEET = {'.L': np.array([0.140, 0.0, 0.115]), '.R': np.array([-0.140, 0.0, -0.080])}
YAWS = {'.L': 0.17, '.R': -0.30}
BEND = {'.L': 0.056, '.R': 0.052}
GRIP = np.array([-0.118, 1.196, 0.268])      # 권총 손잡이의 가운데
BORE = unit([0.44, 0.02, 0.90])              # 총구가 향한 쪽(왼쪽 앞)
TOP = unit([0.10, 1.0, -0.06])               # 총의 위쪽
# 총의 틀(x 왼쪽, y 위, z 총구; 원점은 손잡이의 가운데)에서: 손잡이가 뒤로 누운 각, 총열 덮개를 받친 왼손의 자리
SLANT = 17.0
HOLD = np.array([0.0, 0.066, 0.312])
LPALM = (0.0405, -0.020)                     # 덮개는 굵어서 손바닥에서 더 멀리


def axes(d=BORE, up=TOP):
    z = unit(d)
    y = unit(up - z * (up @ z))
    return np.stack([np.cross(y, z), y, z], 1)


def rifle(m):
    """(손잡이의 가운데, 총의 틀 3x3)."""
    return GRIP * (m.height / 1.727), axes()


def haft():
    a = np.radians(SLANT)
    return np.array([0.0, np.cos(a), np.sin(a)])


def ready(who):
    ps = poses.Poser(who)
    m = ps.m
    k = m.height / 1.727
    g, R = rifle(m)
    feet = {e: v * k for e, v in FEET.items()}
    p0 = np.zeros(poses.N)
    p0[poses.AT['move']] = [0, -0.03, 0]
    for e, sx in (('.L', 1), ('.R', -1)):
        p0[poses.AT['arm' + e]] = (-0.50, -sx * 0.35, -sx * 0.35)
        p0[poses.AT['elbow' + e]] = 1.2

    def res(G):
        r = m.i['root']
        c = ps.at(G, 'root')
        o = [(c - np.array([0.0, m.H[r][1] - 0.030 + poses.SOLE, -0.012])) * [5, 9, 5], (G[r][:3, :3] @ np.array([0, 0, 1.0]) - [0, 0, 1.0]) * 0.6]
        o += poses.legs(ps, G, feet, YAWS, BEND)
        c = G[m.i['spine01']][:3, :3]
        o += [(c @ np.array([0, 1.0, 0]) - unit([0.0, 1.0, 0.055])) * 1.2, (c @ np.array([0, 0, 1.0]) - unit([0.05, -0.05, 1.0])) * 0.6]
        e, fw, up = ps.eye(G, '.L')
        o += [(fw - np.array([0.0, 0.0, 1.0])) * 0.9, (up - np.array([0.0, 1.0, 0.0])) * 0.4]
        # 오른손: 손잡이를 감싸 쥠. 왼손: 덮개를 밑에서 받침
        o += poses.grip(ps, G, '.R', g, R @ haft(), R @ unit([0.98, -0.06, 0.16]), 0.60)
        o += poses.grip(ps, G, '.L', g + R @ (HOLD * [1, 1, k]), R @ unit([0.50, 0.08, 0.86]), R @ unit([-0.30, 0.94, 0.05]), 0.60, LPALM)
        for e, q in (('.R', (-0.085, -0.265, -0.035)), ('.L', (0.050, -0.245, 0.125))):
            o.append((ps.at(G, 'lowerarm01' + e) - ps.at(G, 'upperarm01' + e) - np.array(q) * k) * 0.9)
        return o
    p, r = poses.solve(ps, res, p0, it=80)
    return ps, p


def fingers(ps, p):
    """쥔 손가락. 오른손의 검지만 방아쇠울 앞쪽(손잡이보다 앞)에 얹음."""
    g, R = rifle(ps.m)
    k = ps.m.height / 1.727
    a = haft()
    S = R @ np.stack([np.array([1.0, 0, 0]), a, np.cross([1.0, 0, 0], a)], 1)
    o = hands.close(ps, p, '.R', hands.bar(g, S, 0.0150, 0.0225, 0.060))
    t = hands.close(ps, p, '.R', hands.bar(g + R @ np.array([0.0, 0.030, 0.034]), S, 0.0105, 0.0120, 0.050), base=[(0.45, 0.70, 0.40)] * 4)
    o.update({b: r for b, r in t.items() if b.startswith('finger2')})
    B = R @ np.stack([np.array([1.0, 0, 0]), np.array([0, 0, 1.0]), np.array([0, -1.0, 0])], 1)      # (가로, 총열을 따라, 아래)
    o.update(hands.close(ps, p, '.L', hands.bar(g + R @ (HOLD * [1, 1, k]), B, 0.0245, 0.0270, 0.16), base=[(0.55, 0.60, 0.35)] * 4))
    return o


if __name__ == '__main__':
    import time
    os.makedirs(WORK, exist_ok=True)
    t = time.time()
    for who in sys.argv[1:] or WHO:
        ps, p = ready(who)
        fr = fingers(ps, p)
        np.savez(poses.path(who + '_ready'), p=p, fn=np.array(list(fr)), fr=np.array(list(fr.values())))
        G = ps.G(p)
        g, R = rifle(ps.m)
        k = ps.m.height / 1.727
        V = ps.m.skin(G)
        print(who, '키 %.3f' % ps.m.height, '발 y', V[:man.NB, 1].min().round(3), '%.1f초' % (time.time() - t))
        for e, c, pl in (('.R', g, poses.PALM), ('.L', g + R @ (HOLD * [1, 1, k]), LPALM)):
            q, a, n, f = ps.hand(G, e)
            print('  손', e, 'mm', ((q + n * pl[0] + f * pl[1] - c) * 1000).round(1), '축', (R.T @ a).round(2), '바닥', (R.T @ n).round(2), '손가락', (R.T @ f).round(2))
        print('  관절', {b: ps.at(G, b).round(3).tolist() for b in ('root', 'spine01', 'head', 'upperarm01.R', 'lowerarm01.R', 'wrist.R', 'upperarm01.L', 'lowerarm01.L', 'wrist.L', 'upperleg01.L', 'lowerleg01.L', 'foot.L', 'lowerleg01.R', 'foot.R')})
