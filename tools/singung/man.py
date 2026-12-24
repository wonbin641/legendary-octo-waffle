"""두 군인의 바탕이 되는 몸: MakeHuman의 바탕 메시와 모양 값(CC0)을 읽고, 뼈를 돌려 자세를 잡습니다.

얼굴은 누구의 것도 아닙니다. LOOK의 값들을 섞어 지어낸 스물한두 살의 젊은이 둘이고, 사진 속 사람을 닮게 하지 않았습니다.
좌표는 게임과 같습니다(m, y가 위, +z가 앞, +x가 그 사람의 왼쪽). MakeHuman의 단위는 10 cm라 0.1을 곱합니다."""
import json
import os
from functools import lru_cache
import numpy as np
import form

MH = os.environ.get('SINGUNG_MH', os.path.join(form.WORK, 'mh')) + '/makehuman/data/'
CC0 = os.environ.get('SINGUNG_CC0', os.path.join(form.WORK, 'cc0')) + '/'
NB = 13380                                   # 몸의 점(그 뒤는 눈, 이, 관절 표시 같은 도우미)
BODY = {'macrodetails/asian-male-young': 1.0, 'macrodetails/universal-male-young-averagemuscle-averageweight': 1.0}


def both(n, k):
    a, b = n.split('/')
    return {a + '/l-' + b: k, a + '/r-' + b: k}


LOOK = {
    # 사수: 갸름하고 눈매가 순한 얼굴(안경은 gear.py)
    'gunner': {**BODY, 'macrodetails/height/male-young-averagemuscle-averageweight-maxheight': 0.13, 'head/head-oval': 0.45, 'head/head-fat-decr': 0.25, 'head/head-scale-horiz-decr': 0.12,
               **both('eyes/eye-scale-incr', 0.10), **both('eyes/eye-epicanthus-in', 0.55), **both('eyes/eye-eyefold-down', 0.18), **both('eyes/eye-height2-incr', 0.12), **both('eyes/eye-corner2-down', 0.12), **both('eyes/eye-trans-in', 0.05),
               'nose/nose-hump-decr': 0.10, 'nose/nose-width2-decr': 0.28, 'nose/nose-width3-decr': 0.32, 'nose/nose-scale-vert-incr': 0.12, 'nose/nose-point-up': 0.10, 'nose/nose-greek-incr': 0.15,
               'mouth/mouth-scale-horiz-decr': 0.10, 'mouth/mouth-upperlip-volume-decr': 0.15, 'mouth/mouth-angles-up': 0.10,
               'chin/chin-width-decr': 0.35, 'chin/chin-height-incr': 0.10, 'chin/chin-prominent-incr': 0.12, **both('cheek/cheek-bones-decr', 0.15), **both('cheek/cheek-volume-decr', 0.20), 'neck/neck-scale-horiz-decr': 0.15, **both('ears/ear-wing-decr', 0.4)},
    # 관측병: 턱이 넓고 광대가 있는 둥근 얼굴, 조금 큰 키
    'helper': {**BODY, 'macrodetails/height/male-young-averagemuscle-averageweight-maxheight': 0.22, 'head/head-square': 0.30, 'head/head-round': 0.18, 'head/head-fat-incr': 0.05,
               **both('eyes/eye-epicanthus-in', 0.65), **both('eyes/eye-eyefold-down', 0.30), **both('eyes/eye-height2-decr', 0.12), **both('eyes/eye-corner2-up', 0.18), **both('eyes/eye-trans-out', 0.05),
               'nose/nose-width3-incr': 0.05, 'nose/nose-width2-incr': 0.05, 'nose/nose-hump-incr': 0.12, 'nose/nose-scale-depth-incr': 0.10, 'nose/nose-point-width-decr': 0.15,
               'mouth/mouth-scale-horiz-incr': 0.12, 'mouth/mouth-lowerlip-volume-incr': 0.15, 'mouth/mouth-philtrum-volume-incr': 0.10,
               'chin/chin-width-incr': 0.25, 'chin/chin-bones-incr': 0.12, 'chin/chin-cleft-decr': 0.1, **both('cheek/cheek-bones-incr', 0.30), **both('cheek/cheek-inner-incr', 0.10), 'eyebrows/eyebrows-trans-down': 0.12, 'forehead/forehead-scale-vert-decr': 0.10, **both('ears/ear-wing-decr', 0.4)},
}


@lru_cache(None)
def read():
    """(점, 그림 자리, 면, 면마다의 그림 자리 번호, 무리)."""
    V, T, F, FT, G, g = [], [], [], [], {}, ''
    for l in open(MH + '3dobjs/base.obj', encoding='utf8'):
        k = l.split()
        if not k:
            continue
        if k[0] == 'v':
            V.append([float(a) for a in k[1:4]])
        elif k[0] == 'vt':
            T.append([float(a) for a in k[1:3]])
        elif k[0] == 'g':
            g = k[1]
        elif k[0] == 'f':
            q = [a.split('/') for a in k[1:]]
            i, t = [int(a[0]) - 1 for a in q], [int(a[1]) - 1 for a in q]
            if len(i) == 3:
                i.append(i[2])
                t.append(t[2])
            G.setdefault(g, []).append(len(F))
            F.append(i)
            FT.append(t)
    return np.array(V), np.array(T), np.array(F), np.array(FT), G


@lru_cache(None)
def target(name):
    I, X = [], []
    for l in open(MH + 'targets/' + name + '.target', encoding='utf8'):
        if l[0] == '#' or not l.strip():
            continue
        a = l.split()
        I.append(int(a[0]))
        X.append([float(b) for b in a[1:4]])
    return np.array(I, int), np.array(X, float).reshape(-1, 3)


def shape(what):
    V = read()[0].copy()
    for n, k in what.items():
        i, x = target(n)
        if len(i):
            V[i] += x * k
    return V * 0.1


@lru_cache(None)
def skeleton():
    sk = json.load(open(MH + 'rigs/default.mhskel'))
    w = json.load(open(MH + 'rigs/default_weights.mhw'))['weights']
    B = list(sk['bones'])
    # 부모가 먼저 오는 차례
    order, done = [], set()
    while len(order) < len(B):
        for b in B:
            if b not in done and (sk['bones'][b]['parent'] is None or sk['bones'][b]['parent'] in done):
                order.append(b)
                done.add(b)
    X = np.zeros((19158, len(order)), np.float32)
    for i, b in enumerate(order):
        for v, k in w.get(b, []):
            X[v, i] = k
    s = X.sum(1, keepdims=True)
    head = order.index('head')
    X = np.where(s > 0.5, X / np.maximum(s, 1e-9), 0)
    X[s[:, 0] <= 0.5, head] = 1.0            # (도우미는 머리를 따름)
    return sk, order, X


class Man:
    """한 사람: 쉬는 자세의 점 V, 뼈마다의 머리와 꼬리(H, T), 뼈를 돌려 얻는 자세."""

    def __init__(s, who, scale=1.0):
        s.who = who
        s.V = shape(LOOK[who])
        s.V[:, 1] -= s.V[:NB, 1].min()
        s.V *= scale
        s.sk, s.B, s.X = skeleton()
        J = s.sk['joints']
        at = lambda n: s.V[J[n]].mean(0)
        s.H = np.array([at(s.sk['bones'][b]['head']) for b in s.B])
        s.T = np.array([at(s.sk['bones'][b]['tail']) for b in s.B])
        s.i = {b: k for k, b in enumerate(s.B)}
        s.up = [s.i[s.sk['bones'][b]['parent']] if s.sk['bones'][b]['parent'] else -1 for b in s.B]
        s.height = s.V[:NB, 1].max()

    def pose(s, turns, move=(0, 0, 0)):
        """turns: 뼈 이름 -> 제자리에서의 돌림(3x3, 온 세상 축; 부모의 돌림에 더해짐). -> 뼈마다의 4x4(쉬는 자리에서 옮겨 감)."""
        n = len(s.B)
        G = np.zeros((n, 4, 4))
        for k, b in enumerate(s.B):
            p = s.up[k]
            P = G[p] if p >= 0 else np.block([[np.eye(3), np.reshape(move, (3, 1))], [np.zeros((1, 3)), 1]])
            R = turns.get(b)
            if R is None:
                G[k] = P
            else:                             # 부모와 함께 간 자리에서 R만큼 더 돌림
                L = np.eye(4)
                L[:3, :3] = R
                L[:3, 3] = s.H[k] - R @ s.H[k]
                G[k] = P @ L
        return G

    def skin(s, G, V=None, X=None):
        V = s.V if V is None else V
        X = s.X if X is None else X
        M = np.einsum('vb,bij->vij', X, G)
        return np.einsum('vij,vj->vi', M[:, :3, :3], V) + M[:, :3, 3]

    def head(s, G, b):
        k = s.i[b]
        return G[k][:3, :3] @ s.H[k] + G[k][:3, 3]

    def tail(s, G, b):
        k = s.i[b]
        return G[k][:3, :3] @ s.T[k] + G[k][:3, 3]


def proxy(path, V):
    """몸에 맞춰지는 조각(.mhclo: 눈썹, 속눈썹, 눈알): (점, 그림 자리, 면, 면의 그림 자리 번호)."""
    sc, rows, on = {}, [], False
    for l in open(path, encoding='utf8'):
        k = l.split()
        if not k or k[0][0] == '#':
            continue
        if k[0] in ('x_scale', 'y_scale', 'z_scale'):
            sc['xyz'.index(k[0][0])] = (int(k[1]), int(k[2]), float(k[3]))
        elif k[0] == 'verts':
            on = True
        elif on and (k[0].isdigit()):
            if len(k) == 1:
                rows.append((int(k[0]),) * 3 + (1.0, 0.0, 0.0, 0.0, 0.0, 0.0))
            else:
                rows.append(tuple(int(a) for a in k[:3]) + tuple(float(a) for a in k[3:9]))
        elif on and k[0] in ('weights', 'delete_verts', 'material'):
            on = False
    I = np.array([r[:3] for r in rows])
    W = np.array([r[3:6] for r in rows])
    D = np.array([r[6:9] for r in rows])
    U = V * 10.0
    S = np.array([abs(U[sc[a][0], a] - U[sc[a][1], a]) / sc[a][2] if a in sc else 1.0 for a in range(3)])
    P = np.einsum('rk,rkc->rc', W, U[I]) + D * S
    o = os.path.join(os.path.dirname(path), [l.split()[1] for l in open(path, encoding='utf8') if l.startswith('obj_file')][0])
    T, F, FT = [], [], []
    for l in open(o, encoding='utf8'):
        k = l.split()
        if not k:
            continue
        if k[0] == 'vt':
            T.append([float(a) for a in k[1:3]])
        elif k[0] == 'f':
            q = [a.split('/') for a in k[1:]]
            F.append([int(a[0]) - 1 for a in q])
            FT.append([int(a[1]) - 1 for a in q])
    return P * 0.1, np.array(T), F, FT


def rot(v):
    """돌림 벡터(rad)를 3x3으로."""
    v = np.asarray(v, float)
    a = np.linalg.norm(v)
    if a < 1e-9:
        return np.eye(3)
    k = v / a
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K


if __name__ == '__main__':
    for w in LOOK:
        m = Man(w)
        print(w, '키 %.3f' % m.height, {b: m.H[m.i[b]].round(3).tolist() for b in ('root', 'spine01', 'neck01', 'head', 'upperarm01.L', 'lowerarm01.L', 'wrist.L', 'finger3-1.L', 'upperleg01.L', 'upperleg02.L', 'lowerleg01.L', 'foot.L', 'eye.L')})
