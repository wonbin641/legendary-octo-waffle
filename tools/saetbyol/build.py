"""드론 한 대를 게임 메시로 만듭니다: 보이지 않는 면 걷기, 펼친 그림(UV)과 겉면 지도의 자리(UV2), 그늘 굽기, 때, 멀리서 쓸 단계.

SAETBYOL=s4 python build.py <일터> [mesh|uv|bake|paint|pack ...]   (일터에 중간 결과를 두고 단계마다 이어 감. 아무것도 안 적으면 모두)
펼치기와 굽기는 AN-2의 것(../an2/build.py)을 그대로 씁니다.
"""
import importlib
import importlib.util
import json
import math
import os
import re
import struct
import sys
import time
import numpy as np
import form
import rig                                   # (발칸의 rig보다 먼저: 뒤에 부르는 mesh와 bake가 이것을 씀)
import hold
import mesh
import bake
import wear
import skin

_s = importlib.util.spec_from_file_location('an2_build', os.path.join(form.HERE, '..', 'an2', 'build.py'))
an2 = importlib.util.module_from_spec(_s)
sys.modules['an2_build'] = an2             # (나눠 돌릴 때 이름으로 찾음)
_s.loader.exec_module(an2)                   # (이 도구의 poses, eyes, 크기로 바꿔 끼워 씀)
tool = an2.tool

KIND = form.KIND
S4 = KIND == 's4'
SIZE = 2048                                  # 그림 한 변
PADDING, FILL = 4, 0.50                      # 펼친 조각 사이(픽셀; 멀리서 쓰는 절반 크기의 그림에서도 이웃의 색이 번지지 않을 만큼)와 첫 어림
PARTS = ('body', 'wings', 'gear', 'bits') if S4 else ('body', 'wings', 'gear', 'arms', 'bits')
MATS = ['skin', 'skin_edge', 'skin_rivet', 'wing', 'wing_edge', 'wing_rivet', 'missile', 'gap', 'white', 'grey', 'black', 'dark', 'well', 'duct', 'lip', 'fan', 'fanblade', 'steel', 'steel_dark', 'hot', 'titan', 'soot', 'lens', 'lensgrey',
        'navred', 'navgreen', 'lampwhite', 'gear', 'hub', 'tyre', 'chrome', 'red', 'panel', 'tan', 'radome', 'propeller', 'yellow', 'spinner', 'bronze', 'rack', 'band', 'seeker']
WING = {dict(tail='tailw').get(n, n): w for n, w in form.WINGS.items()}          # 날개의 구역 이름(샛별-4는 동체의 꼬리도 tail이라 V자 꼬리는 tailw)
SKINS = list(form.HULLS) + list(WING) + ([] if S4 else ['ms'])
MAPM = np.array(form.MAP) * form.CELL        # 겉면 지도의 크기(m)
FAR = (0.002, 0.008, 0.030, 0.100, 0.300)    # 멀리서 쓸 단계마다 어긋나도 되는 크기(m)
FINEST = 0.0006
SHADE = 0.012                                # 그림자만 만드는 가벼운 메시
FLEX = 0.6 if S4 else 0.35                   # 나는 동안 날개 끝이 올라간 높이(m)
mesh.UNDER = (-2.0, -2.0)                    # 나는 것이라 밑에서도 봄
say = an2.say
Z = lambda d: form.NOSE - d


def poses():
    """면이 보일 수 있는 자세들. 그늘은 그 면이 처음 보이는 자세에서 굽습니다. 첫째는 나는 자세, 둘째는 바퀴를 내린 자세."""
    if S4:
        return [rig.pose(gear=0.0), rig.pose(gear=1.0, flap=30), rig.pose(gear=0.55, flap=12, spoil=45, ail=18, pitch=16, steer=30), rig.pose(gear=0.80, spoil=20, ail=-18, pitch=-16, yaw=8, steer=-30)]
    return [rig.pose(gear=0.0), rig.pose(gear=1.0, flap=30, pan=35, tilt=25), rig.pose(gear=0.50, flap=12, ail=18, pitch=16, yaw=9, pan=150, tilt=60), rig.pose(gear=0.78, ail=-18, pitch=-16, yaw=-9, steer=30, pan=-90, tilt=-20)]


# ================================================================ 둘러보는 자리
def eyes(n, seed=0.0):
    """드론을 둘러보는 자리와 보는 곳: 둘레 몇 m에서 멀리까지, 위와 아래에서, 그리고 볼거리마다 가까이에서."""
    out = []
    D = mesh.sphere_dirs(n, seed)
    R, c, a = ((14.8, 2.4, 7.6), (0, 0.5, -0.4), (9.0, 5.0)) if S4 else ((10.8, 1.9, 5.8), (0, 0.1, -0.1), (6.5, 4.0))
    for i, d in enumerate(D):
        q = (i * 0.7548777 + seed) % 1
        out.append((d * (np.array(R) + (0.8 + 9.0 * q * q)) + c, np.array([d[0] * a[0] * ((i * 0.38) % 1), c[1], c[2] + d[2] * a[1]])))
    if S4:
        near = [((0, 1.62, Z(6.8)), 1.4, (0, 0.3, 1)), ((0, 1.62, Z(6.8)), 1.0, (0.1, 0, 1)), ((0, 1.33, Z(12.1)), 1.3, (0.1, 0.1, -1)), ((0, 1.33, Z(12.1)), 1.0, (-0.4, 0.4, -1)), ((0, -0.7, Z(2.4)), 1.2, (0.5, -0.5, 0.7)), ((0, -0.6, Z(2.4)), 0.9, (-0.4, -0.8, -0.3)),
                ((0.9, 1.0, Z(8.4)), 0.9, (1, -0.3, 0.2)), ((-0.9, 1.0, Z(8.4)), 0.9, (-1, -0.3, 0.2)), ((0, -0.8, Z(9.9)), 1.2, (0.4, -1, 0.3)), ((0, 2.1, Z(9.2)), 1.2, (0.4, 1, 0.3))]
        both = [((1.885, -0.5, Z(7.5)), 1.3, (0.7, -0.4, 0.6)), ((1.885, -0.6, Z(7.6)), 1.1, (0.3, -0.6, -0.9)), ((1.95, -0.5, Z(7.5)), 1.0, (-0.6, -0.5, 0.5)), ((2.30, -0.2, Z(7.55)), 0.9, (0.2, -1, 0.2)), ((2.3, -1.2, Z(7.57)), 0.9, (0.8, -0.1, 0.7)),
                ((4.5, 0.1, Z(8.2)), 1.3, (0.2, 0.6, -0.8)), ((4.5, 0.1, Z(8.2)), 1.3, (0.2, -0.7, -0.7)), ((10.0, 0.3, Z(7.9)), 1.3, (0.1, 0.6, -0.8)), ((1.6, 1.5, Z(12.9)), 1.2, (0.6, 0.4, -0.7)), ((1.6, 1.2, Z(12.7)), 1.2, (0.3, -0.7, -0.5)), ((1.0, 0.2, Z(6.4)), 1.3, (0.7, 0.5, 0.6))]
    else:
        near = [((0, -0.45, Z(1.16)), 0.9, (0.5, -0.6, 0.7)), ((0, -0.45, Z(1.16)), 0.8, (-0.6, -0.5, -0.4)), ((0, -0.4, Z(4.0)), 1.0, (0.3, -1, 0.2)), ((0, -0.35, Z(3.3)), 0.9, (-0.4, -1, 0.6)), ((0, -1.3, Z(2.65)), 0.9, (0.7, -0.1, 0.6)), ((0, 0.80, Z(7.7)), 0.9, (0, 0.3, 1)),
                ((0, 0.25, Z(10.2)), 1.3, (0.5, 0.2, -1)), ((0, 0.25, Z(10.2)), 1.2, (-0.7, -0.2, -0.3)), ((0, -0.3, Z(6.8)), 1.1, (0.1, -1, 0.1)), ((0, 0.7, Z(5.0)), 1.3, (0.5, 0.8, 0.4)), ((0, -0.7, Z(8.9)), 1.0, (0.8, -0.2, -0.2))]
        both = [((0.36, -0.25, Z(6.9)), 0.9, (0.5, -1, 0)), ((0.36, -0.25, Z(6.2)), 0.8, (-0.3, -1, 0.4)), ((1.8, -1.4, Z(6.12)), 0.9, (0.8, -0.1, 0.6)), ((0.22, 0.72, Z(9.0)), 0.9, (0.6, 0.6, -0.6)), ((2.65, -0.7, Z(5.3)), 1.3, (0.5, -0.4, 0.9)), ((2.65, -0.7, Z(5.6)), 1.1, (0.2, -0.9, -0.5)), ((1.58, -0.7, Z(5.3)), 1.2, (-0.5, -0.5, 0.8)),
                ((2.1, -0.6, Z(5.2)), 1.2, (0, 0.2, 1)), ((1.9, 1.2, Z(9.7)), 1.2, (0.7, 0.4, -0.6)), ((1.5, 0.9, Z(9.6)), 1.2, (0.3, -0.7, -0.5)), ((3.5, 0.1, Z(6.6)), 1.3, (0.1, 0.6, -0.8)), ((3.5, 0.1, Z(6.6)), 1.3, (0.1, -0.7, -0.7)), ((7.5, 0.2, Z(6.2)), 1.2, (0.1, 0.6, -0.8))]
    for c, r, d in both:
        near += [(c, r, d), ((-c[0], c[1], c[2]), r, (-d[0], d[1], d[2]))]
    for k, (c, r, d) in enumerate(near):
        d = np.array(d, float) / np.linalg.norm(d)
        for i in range(max(3, n // 24)):
            v = mesh.sphere_dirs(97, seed)[(i * 31 + k * 7) % 97]
            w = d + v * 0.75
            out.append((np.array(c) + w / np.linalg.norm(w) * r * (0.8 + 0.6 * ((i * 0.618) % 1)), np.array(c, float) + v * 0.12))
    return out


def views():
    """게임에서 보는 도구(saetbyol_show.gd)의 정해진 자리들: 이름 -> 눈, 보는 곳, 렌즈 mm(가로 36 mm 화면)."""
    s = open(os.path.join(form.HERE, '..', '..', 'godot', 'tests', 'saetbyol_show.gd'), encoding='utf-8').read()
    s = s[s.index('const VIEWS%s' % KIND[1]):].split('}')[0]
    return {k: [float(x) for x in v.split(',')] for k, v in re.findall(r'"(\w+)": \[([^\]]+)\]', s)}


for _n in ('SIZE', 'PADDING', 'FILL', 'PARTS', 'MATS', 'SKINS', 'MAPM', 'poses', 'eyes', 'views'):
    setattr(an2, _n, globals()[_n])
mesh.eyes, mesh.outside = eyes, an2.outside


# ================================================================ 1. 메시: 삼각형, 보이는 면만
def weight(it):
    """조각마다 그림을 얼마나 촘촘히(1이 보통)."""
    c, m = it['p'].co, it['mat']
    big = np.ptp(c, axis=0).max()
    if it['skin'] in WING:
        w = 0.72 if it['skin'] == 'wing' else 0.95
    elif it['skin']:
        w = 1.0
    else:
        w = {'well': 0.75, 'duct': 0.70, 'lip': 1.2, 'gear': 1.7, 'hub': 1.8, 'tyre': 1.3, 'chrome': 1.0, 'lens': 1.6, 'propeller': 1.2, 'spinner': 1.2, 'hot': 1.2, 'titan': 1.2}.get(m, 1.25)
        if it['bone'] in ('cam', 'eye'):
            w = 2.0
        if big < 0.05:
            w *= 0.8
    return w


def lay2(name, P, N):
    """삼각형마다 겉면 지도의 자리 (t, 3, 2) m. 좌우와 위아래는 삼각형 하나가 함께 정함."""
    c, n, q = P.mean(1), len(P), P.reshape(-1, 3)
    left = c[:, 0] >= 0
    out = np.zeros((n, 3, 2))

    def put(area, k, u, v):
        k3 = np.repeat(k, 3)
        out[k] = form.CHART.spot(area, u[k3], v[k3]).reshape(-1, 3, 2)
    if name == 'ms':
        # 미사일: 코에서 뒤로, 그리고 옆구리에서 아래로. 어느 쪽에서 보아도 글씨가 바로 읽히게 두 옆면이 같은 자리를 나눠 씀
        M = np.array(form.SHAPE.MS)
        M = np.vstack([M, M * [-1, 1, 1]])
        i = np.argmin(((c[:, None, :2] - M[None, :, :2]) ** 2).sum(2), 1)
        s = np.where(c[:, 0] >= M[i, 0], 1.0, -1.0)
        i, s3 = np.repeat(i, 3), np.repeat(s, 3)
        u, a = M[i, 2] - q[:, 2], np.arctan2(M[i, 1] - q[:, 1], (q[:, 0] - M[i, 0]) * s3)
        put('ms', np.ones(n, bool), np.where(s3 > 0, u, 1.74 - u), a * form.SHAPE.MSR)
        return out
    if name in form.HULLS:
        h = form.HULLS[name]
        z, t, _ = h.find(q)
        v = h.v(z, t)
        put(name + '_l', left, z, v)
        put(name + '_r', ~left, z, v)
        return out
    w, a = WING[name], name
    R = max(float(w.c(0)), float(w.c(w.L)))
    F = lambda p: np.column_stack([np.where(np.repeat(left, len(p) // n), p[:, 0], -p[:, 0]), p[:, 1:]])
    fin = w.o[0] == 0
    x, k, eta = w.back(q)
    nn = N if fin else F(N)
    xc, kc, ec = w.back(c)
    mid = (w.eta(np.clip(xc, 0, w.L), np.clip(kc, 0, 1), 1) + w.eta(np.clip(xc, 0, w.L), np.clip(kc, 0, 1), -1)) / 2
    e = nn @ w.N
    up = np.where(np.abs(e) > 0.30, e > 0, ec > mid)
    for f, m in (('t', up), ('b', ~up)):
        if fin:
            put('%s_%sl' % (a, f), m, x, k * R)
        else:
            put('%s_%sl' % (a, f), m & left, x, k * R)
            put('%s_%sr' % (a, f), m & ~left, x, k * R)
    return out


def step_mesh(D):
    items, _ = _gather()
    g = mesh.triangulate(items)
    say('조각', len(items), '삼각형', len(g['tri']))
    k = mesh.orient(items, g)
    if k:
        g = mesh.triangulate(items)
        say('안팎을 바로잡은 조각', k, '남은 것', mesh.orient(items, g))
    ps = poses()
    fr, bk = mesh.looked(g['co'], g['tri'], items, ps, 150, 400)
    say('둘러봄')
    n0 = len(items)
    src = mesh.line(items, g, bk.sum(0))
    for it in items[n0:]:
        it['skin'] = None
        it['mat'] = {'skin': 'well', 'wing': 'well', 'skin_edge': 'well', 'wing_edge': 'well'}.get(it['mat'], it['mat'])       # (겉판의 안쪽은 바퀴 자리의 색)
    old = len(g['tri'])
    g = mesh.triangulate(items)
    assert len(g['tri']) == old + len(src)
    say('안쪽 면을 덧댄 조각', len(items) - n0, '삼각형', len(src))
    first = mesh.visible(g, items, ps, 80)
    few = np.concatenate([fr, bk[:, src]], 1) > 0
    # 다른 자리에서 한 번 더, 그리고 게임의 화면 그대로: 좁은 틈으로 잠깐 보이는 면이 빠지면 그리로 뒤가 비침
    mesh.eyes = lambda n: eyes(n, 0.61)
    few[:2] |= mesh.looked(g['co'], g['tri'], items, ps[:2], 200, 420)[0] > 0
    mesh.eyes = eyes
    few[:2] |= an2.viewed(g, items, ps[:2]) > 0
    say('한 번 더 둘러봄')
    k, w = first < 0, few.argmax(0)
    w = np.where(k, w, first)
    seen = np.where(k, few.any(0), False)
    for j in range(len(ps) - 1, -1, -1):                              # (그 이웃까지: 광선 사이로 빠진 것)
        v = np.zeros(len(g['co']), bool)
        v[g['tri'][seen & (w == j)]] = True
        first[k & v[g['tri']].any(1)] = j
    late = k & (first >= 0)
    say('틈으로만 보이는 삼각형', int((k & few.any(0)).sum()), '이웃까지', int(late.sum()))
    k = first >= 0
    say('보이는 삼각형', int(k.sum()), '자세마다', np.bincount(first[k], minlength=len(ps)).tolist())
    # 겉면 지도의 자리와, 줄을 그릴 만한 면인지
    pc, tri = g['piece'][k], g['tri'][k]
    P = g['co'][tri]
    N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    A = np.linalg.norm(N, axis=1)
    N /= np.maximum(A, 1e-20)[:, None]
    uv2 = np.full((len(tri), 3, 2), np.nan)
    mat = np.array([MATS.index(it['mat']) for it in items])[pc]
    sk = np.array([SKINS.index(it['skin']) if it['skin'] else -1 for it in items])[pc]
    for i, n in enumerate(SKINS):
        m = sk == i
        if m.any():
            uv2[m] = lay2(n, P[m], N[m])
    e = uv2 - uv2[:, :1]
    a2 = np.abs(e[:, 1, 0] * e[:, 2, 1] - e[:, 1, 1] * e[:, 2, 0])
    r = a2 / np.maximum(A, 1e-20)
    plain = (sk >= 0) & ((r < 0.33) | (r > 4.5))
    for a, b in (('skin', 'skin_edge'), ('wing', 'wing_edge')):
        mat[plain & (mat == MATS.index(a))] = MATS.index(b)
    say('겉면의 삼각형', int((sk >= 0).sum()), '줄 없는 것', int(plain.sum()), '넓이 %.2f / %.2f m²' % (A[plain].sum() / 2, A[sk >= 0].sum() / 2))
    start = np.concatenate([[0], np.cumsum([len(it['p'].co) for it in items])])
    rep, flip, vao = mesh.groups(items)
    # 그늘을 구울 자세: 조각마다(짝은 함께) 가장 많이 보이는 자세. 처음 보인 자세로 하면, 닫힌 문틈으로 언뜻 보인 바퀴 자리가 문이 닫힌 채로 구워져 새까맣게 됨
    own = np.where(vao, np.arange(len(items)), rep)
    C = np.array([np.bincount(own[g['piece']], c, minlength=len(items)) for c in np.concatenate([fr, bk[:, src]], 1).astype(float)])
    best = np.where(C[0] >= 0.4 * C.max(0), 0, C.argmax(0))[own[pc]]
    pose = np.where(C.max(0)[own[pc]] >= 3, best, first[k])
    say('그늘을 구울 자세마다', np.bincount(pose, minlength=len(ps)).tolist(), '바뀐 것', int((pose != first[k]).sum()))
    np.savez(D + '/mesh.npz', co=g['co'], tri=tri, piece=pc, nor=g['nor'][k].astype(np.float32), first=pose, start=start, rep=rep, flip=flip, vao=vao, uv2=uv2.astype(np.float32), mat=mat, skin=sk,
             bone=np.array([rig.IDX[it['bone']] for it in items]), smooth=np.array([float(it['p'].smooth) for it in items]), near=late[k] | np.array(['lining' in it for it in items])[pc],
             inside=np.array([it['tag'] == 'one' for it in items]), flat=np.array([it['tag'] == 'flat' for it in items]), w=np.array([weight(it) for it in items]), full=g['tri'], fullpiece=g['piece'])


def _gather():
    b = hold.Hold()
    for p in PARTS:
        importlib.import_module(KIND + '_' + p).build(b)
    return b.items, None


def part(D, gap=2.4):
    """한 조각 안에서 맞붙은 틈을 벌림. 몸통과 배기구 사이의 골처럼 겉면이 갈라지는 곳은 펼치면 두 쪽이 나란히 닿는데(겉면에서는 한 뼘씩 떨어진 곳),
    그대로 두면 게임이 그림을 읽을 때 가장자리에서 옆쪽의 그늘이 비쳐 듦. 닿은 가장자리의 점을 제 조각 안으로 한 픽셀쯤 들임."""
    from scipy.spatial import cKDTree
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    u, px = q['u'], q['px'].astype(float)
    X = m['co'][u[:, 1:] + m['start'][u[:, 0]][:, None]]                                 # 모서리마다 겉면에서의 자리
    reach = 5.0 / (float(q['tpu']) * m['w'][u[:, 0]])
    _, first, vid = np.unique(np.round(px.reshape(-1, 2) * 64).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    uv, vid = px.reshape(-1, 2)[first], vid.reshape(-1, 3)
    e = np.concatenate([vid[:, [0, 1]], vid[:, [1, 2]], vid[:, [2, 0]]])
    t = np.tile(np.arange(len(vid)), 3)
    c = np.repeat([0, 1, 2], len(vid))
    key = e.min(1).astype(np.int64) * len(uv) + e.max(1)
    _, at, n = np.unique(key, return_index=True, return_counts=True)
    b = at[n == 1]                                                                       # 조각의 가장자리(삼각형 하나만 쓰는 변)
    e, t, c = e[b], t[b], c[b]
    area = lambda w: (w[:, 1, 0] - w[:, 0, 0]) * (w[:, 2, 1] - w[:, 0, 1]) - (w[:, 1, 1] - w[:, 0, 1]) * (w[:, 2, 0] - w[:, 0, 0])
    a0 = area(uv[vid])
    d = uv[e[:, 1]] - uv[e[:, 0]]
    L = np.maximum(np.linalg.norm(d, axis=1), 1e-9)
    inn = np.column_stack([-d[:, 1], d[:, 0]]) / L[:, None] * np.sign(a0[t])[:, None]        # 안쪽
    k = np.maximum(2, np.ceil(L / 0.7).astype(int) + 1)
    own = np.repeat(np.arange(len(e)), k)
    f = np.concatenate([np.linspace(0, 1, i) for i in k])[:, None]
    A = uv[e[own, 0]] * (1 - f) + uv[e[own, 1]] * f
    B = X[t[own], c[own]] * (1 - f) + X[t[own], (c[own] + 1) % 3] * f
    pr = cKDTree(A).query_pairs(gap, output_type='ndarray')
    far = np.linalg.norm(B[pr[:, 0]] - B[pr[:, 1]], axis=1) > np.maximum(reach[t[own[pr[:, 0]]]], reach[t[own[pr[:, 1]]]])
    pr = pr[far]
    need = np.zeros(len(uv))
    miss = (gap - np.linalg.norm(A[pr[:, 0]] - A[pr[:, 1]], axis=1)) / 2
    for s in (0, 1):
        for j in (0, 1):
            np.maximum.at(need, e[own[pr[:, s]], j], miss)
    way = np.zeros((len(uv), 2))
    for j in (0, 1):
        np.add.at(way, e[:, j], inn)
    ln = np.linalg.norm(way, axis=1)
    way /= np.maximum(ln, 1e-9)[:, None]
    go = np.where(ln > 0.35, need, 0.0)
    for _ in range(6):                                                                   # 삼각형이 뒤집히거나 바늘처럼 눌리지 않을 만큼만
        a1 = area((uv + way * go[:, None])[vid])
        bad = (a1 * np.sign(a0) < 0.3 * np.abs(a0)) & (np.abs(a0) > 1e-9)
        if not bad.any():
            break
        go[np.unique(vid[bad])] *= 0.5
    else:
        go[np.unique(vid[bad])] = 0
    q['px'] = (uv + way * go[:, None])[vid].astype(q['px'].dtype)
    np.savez(D + '/uv.npz', **q)
    say('맞붙은 틈', len(pr), '벌린 점', int((go > 0.05).sum()), '바란 만큼 %.2f 벌린 만큼 %.2f 픽셀' % (need[need > 0].mean() if len(pr) else 0, go[need > 0].mean() if len(pr) else 0))


def step_uv(D):
    an2.step_uv(D)
    for _ in range(3):                                                                   # (한 번에 다 벌어지지 않은 곳은 다시)
        part(D)


step_bake = an2.step_bake


# ================================================================ 4. 때와 이음매
def lead(P, sk):
    """날개와 꼬리날개의 앞전까지의 거리(m)."""
    d = np.full(len(P), 9.0)
    for n, w in WING.items():
        m = sk == SKINS.index(n)
        if m.any():
            x, k, _ = w.back(P[m])
            x = np.clip(x, 0, w.L)
            d[m] = k * w.c(x) + w.sweep * x - w.edges(x)[0]
    return d


def dirt(P, N, cav, bn, mt, sk):
    return wear.dust(P, N, cav, bn), wear.oil(P, N, cav, bn), wear.hand(P, N, bn, mt == MATS.index('propeller'), lead(P, sk))


def enlarge(im, k, P, kk, Q, reach, piece, piece2):
    """절반 크기의 그림을 온 크기로, 겉면에서 정말로 가까운 픽셀끼리만 섞어서(P, Q: 픽셀마다의 자리, reach: 섞을 만큼 가까운 거리).
    펼친 그림에서는 겉면에서 먼 곳이 나란히 놓임: 다른 조각도 그렇고, 한 조각에서도 몸통과 배기구 사이의 골처럼 갈라진 틈의 두 쪽이 맞붙음.
    그런 곳의 값이 가장자리로 새면 겉면에 금이 간 것처럼 보임."""
    from scipy.spatial import cKDTree
    H = len(k)
    at = np.full((H, H), -1, np.int32)
    at[k] = np.arange(len(P))
    v0 = im[k]
    y, x = np.nonzero(kk)
    fx, fy = (x + 0.5) / 2 - 0.5, (y + 0.5) / 2 - 0.5
    x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int)
    v, sw = np.zeros((len(x), 3), np.float32), np.zeros(len(x), np.float32)
    for dy in (-1, 0, 1, 2):
        for dx in (-1, 0, 1, 2):
            i = at[np.clip(y0 + dy, 0, H - 1), np.clip(x0 + dx, 0, H - 1)]
            w = (np.clip(1.4 - np.abs(fx - x0 - dx), 0, None) * np.clip(1.4 - np.abs(fy - y0 - dy), 0, None)).astype(np.float32)
            w *= (i >= 0) & (((P[i] - Q) ** 2).sum(1) < reach ** 2)
            v += v0[i] * w[:, None]
            sw += w
    lost = np.nonzero(sw <= 1e-3)[0]
    v /= np.maximum(sw, 1e-3)[:, None]
    for q in np.unique(piece2[lost]):                                 # (둘레에 제 짝이 없는 좁은 조각의 픽셀: 같은 부품에서 가장 가까운 것)
        a, b = np.nonzero(piece == q)[0], lost[piece2[lost] == q]
        if len(a):
            v[b] = v0[a[cKDTree(P[a]).query(Q[b])[1]]]
    say('겉면에서 가까운 것끼리만 섞어 키움', '짝이 없던 픽셀', len(lost))
    out = np.zeros((SIZE, SIZE, 3), np.float32)
    out[kk] = v
    return out


def step_paint(D):
    """빨강 그늘, 초록 닳은 정도, 파랑 때(0.5 깨끗함, 위로 먼지와 흙, 아래로 기름과 그을음)."""
    import cv2
    from PIL import Image
    from scipy.ndimage import distance_transform_edt
    m, q, h = (dict(np.load(D + '/%s.npz' % n)) for n in ('mesh', 'uv', 'half'))
    H = SIZE // 2
    k, P, N, ao, piece = h['k'], h['P'].astype(float), h['N'].astype(float), h['ao'], h['piece']
    one = np.full(len(q['u']), -1)
    one[q['inv'][::-1]] = np.arange(len(q['inv']))[::-1]
    t0 = h['t']
    bone, mt, sk = m['bone'][piece], m['mat'][one][t0], m['skin'][one][t0]
    cav = ao[:, 1]
    d, o, w = dirt(P, N, cav, bone, mt, sk)
    say('때')
    # 흘러내린 자국: 옆면은 아래로(서 있을 때), 모든 면은 뒤로(날 때)
    corner = np.full((len(m['tri']), 3, 2), np.nan)
    c = q['px'][q['inv']] / 2
    f = m['flip'][m['piece']]
    c[f] = c[f][:, ::-1]
    corner[~m['vao'][m['piece']]] = c[~m['vao'][m['piece']]]
    rng = np.random.default_rng(9)
    ext = (sk >= 0) & (h['pose'] == 0) & (~np.isin(sk, [SKINS.index('ms')]) if 'ms' in SKINS else True)
    uv2 = m['uv2'][one]
    f = m['flip'][m['piece'][one]]                                     # (뒤집힌 짝에서 온 것은 모서리의 차례를 대표에 맞춤)
    uv2[f] = uv2[f][:, ::-1]
    st = np.zeros((2, H, H), np.float32)
    for g, pr, n, sc, sd in (((0, -1.0, 0), ext * (np.abs(N[:, 1]) < 0.6) * (0.05 + 1.6 * (1 - cav)) * (wear.NZ.rough(P + 41, 3.0) > 0.5), 2600, 1.6, 3), ((0, 0.0, -1.0), ext * (0.05 + 1.2 * (1 - cav)) * (wear.NZ.rough(P + 51, 2.0) > 0.5), 4200, 1.9, 5)):
        s = rng.choice(len(P), n, replace=False, p=pr / pr.sum())
        a = wear.streaks(m['co'], m['tri'], corner, P[s], N[s], H, sd, 0.005, sc, g, 0.45)
        st = np.maximum(st, np.stack([cv2.GaussianBlur(x, (0, 0), 0.7) for x in a]))
    say('흐른 자국')
    lite, dark = st[0][k], st[1][k]
    d = np.clip(d + 0.16 * lite * (1 - d) - 0.06 * dark, 0, 1)
    o = np.clip(np.maximum(o, 0.26 * dark), 0, 1)
    v, ins = m['vao'][piece], m['inside'][piece]
    b = np.where(v, 0.5, np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1))
    a = np.where(v, 1.0, an2.lift(ao[:, 0], ins) * (0.55 + 0.45 * cav))
    im = np.zeros((H, H, 3), np.float32)
    im[k] = np.stack([a, np.where(v, 0.0, w), b], 1)
    # 온 크기: 닳은 모서리, 이음매와 리벳(멀리서 보일 부드러운 것), 이음매를 따라 낀 때
    h = dict(np.load(D + '/fine.npz'))
    kk, t = h['k'], h['t']
    W = np.column_stack([1 - h['bc'].sum(1), h['bc']])
    p2 = q['u'][t, 0]
    Q = np.einsum('nk,nkc->nc', W, m['co'][q['u'][t, 1:] + m['start'][p2][:, None]])
    big = enlarge(im, k, P, kk, Q, 5.4 / (float(q['tpu']) * m['w'][p2]), piece, p2)
    big[..., 1][kk] = np.maximum(big[..., 1][kk], h['e'])
    s = np.nonzero(np.isin(m['mat'][one][t], [MATS.index('skin'), MATS.index('wing')]))[0]
    at = np.einsum('nk,nkc->nc', W[s], uv2[t[s]].astype(np.float32))
    L, _ = skin.run()
    seam, riv = skin.soft(L, at.astype(float), 0.0052)
    grime = skin.soft(L, at.astype(float), 0.030)[0]
    x = big[kk]
    nz = wear.NZ.rough(np.column_stack([at, np.zeros(len(at))]) + 70.0, 3.0)
    x[s, 0] *= 1 - 0.30 * seam - 0.10 * riv
    x[s, 2] = np.clip(x[s, 2] - 0.08 * grime * (0.2 + nz) - 0.03 * riv, 0, 1)
    big[kk] = x
    dist, ix = distance_transform_edt(~kk, return_indices=True)
    big = big[ix[0], ix[1]]
    big[dist > 12] = (0.8, 0.0, 0.5)
    out = (big * 255 + 0.5).astype(np.uint8)
    np.save(D + '/paint.npy', out)
    Image.fromarray(out).save(D + '/paint.png', compress_level=1)
    say('그림', out.shape, '평균', (out.reshape(-1, 3).mean(0) / 255).round(3))


# ================================================================ 5. 게임 메시
turned = lambda x: x.reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()        # (Godot는 겉에서 볼 때 시계 방향)


def _write(fo, P, N, U, U2, col, code, l0, lods, SP, sc, si):
    fo.write(struct.pack('<III', len(P), len(l0), len(lods)))
    T = np.cross(N, np.where(np.abs(N[:, 1:2]) < 0.9, [[0.0, 1, 0]], [[1.0, 0, 0]]))
    T /= np.linalg.norm(T, axis=1)[:, None]
    for a_ in (P, N, np.column_stack([T, np.ones(len(T))]), U, U2):
        fo.write(a_.astype('<f4').tobytes())
    fo.write((np.clip(col, 0, 1) * 255 + 0.5).astype(np.uint8).tobytes())
    fo.write(code.astype('<f4').tobytes())
    fo.write(turned(l0))
    for e, x in lods:
        fo.write(struct.pack('<fI', e, len(x)) + turned(x))
    fo.write(struct.pack('<II', len(SP), len(si)))
    fo.write(SP.astype('<f4').tobytes() + sc.astype('<f4').tobytes() + turned(si))


def _part(P, N, U, U2, col, code, l0, lods, SP, sc, si, bone, at):
    """한 뼈의 것만 떼어 at을 원점으로(발사한 미사일)."""
    k = (code.astype(int) % 64) == bone
    u = np.full(len(P), -1, np.int64)
    u[k] = np.arange(int(k.sum()))
    f = lambda x: u[x[np.repeat(k[x.reshape(-1, 3)].all(1), 3)]].astype(np.int32)
    ks = sc.astype(int) == bone
    us = np.full(len(SP), -1, np.int64)
    us[ks] = np.arange(int(ks.sum()))
    sj = us[si[np.repeat(ks[si.reshape(-1, 3)].all(1), 3)]].astype(np.int32)
    L = [(e, f(x)) for e, x in lods]
    return P[k] - at, N[k], U[k], U2[k], col[k], code[k] - bone, f(l0), [(e, x) for e, x in L if len(x)], SP[ks] - at, sc[ks] * 0, sj


def step_pack(D):
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    co, tri, piece, nor = m['co'], m['tri'], m['piece'], m['nor']
    c = q['px'][q['inv']] / SIZE
    f = m['flip'][piece]
    c[f] = c[f][:, ::-1]
    uv, uv2 = c, m['uv2'] / MAPM
    uv2 = np.where(np.isfinite(uv2), uv2, 0.0)
    key = np.column_stack([tri.reshape(-1), np.round(nor.reshape(-1, 3) * 500).astype(np.int64), np.round(uv.reshape(-1, 2) * SIZE * 32).astype(np.int64), np.round(uv2.reshape(-1, 2) * MAPM * 4000).astype(np.int64), np.repeat(m['mat'], 3)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp, vm = tri.reshape(-1)[at], np.repeat(piece, 3)[at], np.repeat(m['mat'], 3)[at]
    P, N, U, U2 = co[vi].copy(), nor.reshape(-1, 3)[at].astype(float), uv.reshape(-1, 2)[at], uv2.reshape(-1, 2)[at]
    N /= np.linalg.norm(N, axis=1)[:, None]
    say('점', len(P), '삼각형', len(idx) // 3)
    col = np.tile(np.array([1.0, 0.5, 0.0, 0.5]), (len(P), 1))
    own = m['vao'][vp]
    pose = np.full(len(P), 99)
    np.minimum.at(pose, idx, np.repeat(m['first'], 3))
    bn = m['bone'][vp]
    rng = np.random.default_rng(2)
    at_ = an2.At(m)
    a = at_.ao(P[own], N[own], bn[own], pose[own], rng.random((int(own.sum()), 2)), 48)
    d, o, w = dirt(P[own], N[own], a[:, 1], bn[own], vm[own], np.full(int(own.sum()), -1))
    col[own, 0] = an2.lift(a[:, 0], m['inside'][vp[own]]) * (0.55 + 0.45 * a[:, 1])
    col[own, 1] = np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1)
    col[own, 2] = w
    col[:, 3] = rng.random(len(m['start']))[vp]
    say('점마다의 그늘', int(own.sum()))
    # 문짝의 겉은 닫힌 채로 구웠는데(날 때 훤함), 열리면 한쪽 끝이 바퀴 자리 속으로 들어감: 바퀴를 내렸을 때 얼마나 어두워지는지를 따로 적음(0 .. 63)
    low = np.zeros(len(P), np.int64)
    doors = [rig.IDX[n] for n in rig.NAMES if n[:-2] in ('ndoor', 'mdoor', 'mfold', 'odoor')]
    k = np.nonzero(np.isin(bn, doors) & (pose == 0) & ~own)[0]
    if len(k):
        r2, x = rng.random((len(k), 2)), []
        for j in (0, 1):
            a = at_.ao(P[k] + N[k] * 0.001, N[k], bn[k], np.full(len(k), j), r2, 96)
            x.append(an2.lift(a[:, 0], np.zeros(len(k), bool)) * (0.55 + 0.45 * a[:, 1]))
        low[k] = np.round(np.clip(1 - x[1] / np.maximum(x[0], 0.05), 0, 1) * 63).astype(np.int64)
        say('문짝의 겉', len(k), '내리면 어두워지는 정도', np.percentile(low[k] / 63, [10, 50, 90]).round(2).tolist())
    code = (bn + 64 * vm + 4096 * low).astype(np.float32)
    R = P.astype(np.float32)
    # 마지막 것은 날개가 휜 만큼: 줄여도 휜 모양이 부드럽게
    lift_ = np.where(bn < rig.LIMBER, rig.bend(P[:, 0]) * FLEX, 0.0)
    A = np.column_stack([N, U, U2 * MAPM, col[:, :3], lift_]).astype(np.float32)
    wt = [0.006] * 3 + [2.4] * 2 + [0.35] * 2 + [0.004] * 3 + [1.0]
    l0 = tool.slim(idx, R, A, wt, FINEST, rims=True)
    say('0단계', len(l0) // 3)
    lods = []
    only = np.ones(len(P), bool)                                      # 틈으로만 보이는 면: 먼 단계에서는 뺌
    only[idx.reshape(-1, 3)[~m['near']]] = False
    ins, flat = m['inside'][vp], m['flat'][vp]                         # (flat: 면 위에 놓인 얇은 띠. 가까운 단계에서는 줄이지 않고, 먼 단계에서는 뺌)
    for i, e in enumerate(FAR):
        s = l0
        t = l0.reshape(-1, 3)
        if i == 0:
            k = np.repeat(flat[t].all(1), 3)
            lods.append(np.concatenate([tool.slim(l0[~k], R, A, wt, e), l0[k]]))
        else:
            if i >= 2:
                s = l0[np.repeat(~(only[t].any(1) | flat[t].all(1) | (ins[t].any(1) if i >= 3 else False)), 3)]
            lods.append(tool.slim(s, R, A, wt, e))
        say('어긋남 %.0f mm' % (e * 1000), len(lods[-1]) // 3)
    keep = (~m['inside'][piece] | np.isin(m['bone'][piece], doors)) & ~m['flat'][piece]      # (열린 문짝도 그림자를 드리움)
    sa3 = np.where(m['bone'][np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))] < rig.LIMBER, rig.bend(co[:, 0]) * FLEX, 0.0)
    sh = tool.slim(tri[keep].reshape(-1).astype(np.uint32), co.astype(np.float32), sa3[:, None].astype(np.float32), [1.0], SHADE)
    # 점의 차례를 쓰는 차례로
    l0 = tool.order(l0, len(P))
    use = np.full(len(P), -1, np.int64)
    first = np.unique(l0, return_index=True)
    o = first[0][np.argsort(first[1])]
    use[o] = np.arange(len(o))
    P, N, U, U2, col, code = P[o], N[o], U[o], U2[o], col[o], code[o]
    l0 = use[l0].astype(np.int32)
    lods = [(e, tool.order(use[x].astype(np.uint32), len(o)).astype(np.int32)) for e, x in zip(FAR, lods)]
    sa, si = np.unique(sh, return_inverse=True)
    si = tool.order(si.reshape(-1).astype(np.uint32), len(sa)).astype(np.int32)
    vb = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))[sa]
    sc, SP = m['bone'][vb].astype(np.float32), co[sa]
    say('게임 점', len(P), '그림자 삼각형', len(si) // 3, '점', len(sa))
    info = info_()
    lo, hi = np.full(3, 99.0), np.full(3, -99.0)
    for c_ in at_.cos:
        lo, hi = np.minimum(lo, c_.min(0)), np.maximum(hi, c_.max(0))
    if not S4:                                                        # (프로펠러가 도는 자리까지)
        y, z, r = form.SHAPE.AXIS, form.NOSE - form.SHAPE.PROP, form.SHAPE.RADIUS + 0.02
        lo, hi = np.minimum(lo, [-r, y - r, z - 0.3]), np.maximum(hi, [r, y + r, z + 0.3])
    lo[1] -= 0.3
    hi[1] += FLEX * 1.6                                               # (날개가 휘어 올라간 만큼)
    info['box'] = [[float(x) for x in lo], [float(x) for x in hi]]
    info['far'] = list(FAR)
    all_ = (P, N, U, U2, col, code, l0, lods, SP, sc, si)
    info['parts'] = 0 if S4 else 1
    if not S4:
        info['msc'] = [float(x) for x in np.array(form.SHAPE.MS[0]) - [0, 0, form.SHAPE.MSL / 2]]
    js = json.dumps(info).encode()
    f_ = '%s/%s.bin' % (D, KIND)
    with open(f_, 'wb') as fo:
        fo.write(b'SAET' + struct.pack('<I', len(js)) + js)
        _write(fo, *all_)
        if not S4:                                                    # 발사한 미사일 한 발: 가운데가 원점, 코가 +z
            p = _part(*all_, rig.IDX['ms1_l'], np.array(info['msc']))
            _write(fo, *p)
            say('미사일 한 발: 점', len(p[0]), '삼각형', len(p[6]) // 3, [len(x) // 3 for _, x in p[7]], '그림자', len(p[10]) // 3)
    say('파일', os.path.getsize(f_) / 1e6, 'MB')


REFS = dict(s4=[dict(gear=1.0), dict(fan=37, ail=11, flap=22, spoil=30, pitch=9, yaw=-5, gear=0.62, steer=14, roll=70, flex=0.45), dict(fan=211, ail=-16, flap=4, spoil=6, pitch=-12, yaw=7, gear=0.31, steer=-20, roll=-25, flex=0.62), dict(gear=0.0, flex=0.6)],
            s9=[dict(gear=1.0), dict(spin=37, ail=11, flap=22, pitch=9, yaw=-5, gear=0.62, steer=14, roll=70, pan=40, tilt=25, flex=0.25), dict(spin=211, ail=-16, flap=4, pitch=-12, yaw=7, gear=0.31, steer=-20, roll=-25, pan=-120, tilt=60, flex=0.4), dict(gear=0.0, flex=0.35)])[KIND]


def info_():
    """게임이 읽는 표: 뼈 이름과 축, 다리의 자리, 견줄 자세, 표식."""
    import marks
    row = lambda M: [float(x) for x in np.asarray(M)[:3].reshape(-1)]
    v = lambda p: [float(x) for x in np.asarray(p).reshape(-1)]
    A = rig.axes()
    G = importlib.import_module(KIND + '_gear')
    K = importlib.import_module(KIND + '_rig')
    if S4:
        import s4_wings as S
        legs = dict(nknee=v(G.NKNEE), nanch=v(G.NANCH), knee=v(G.KNEE), anch=v(G.ANCH), wheel=v(S.WHEEL), nwheel=v(G.NAX), r=G.R, nr=G.NR, open=K.OPEN, pipe=[form.SHAPE.RIMY, form.NOSE - form.SHAPE.RIM, form.SHAPE.RIMR, 0.0])
    else:
        legs = dict(p0=v(G.P0), k0=v(G.K0), w0=v(G.W0), k1=v(G.K1), w1=v(G.W1), swing=float(G.swing()[1]), fold=float(G.FOLD), wheel=v(G.W0), nwheel=v(G.NW), r=G.R, nr=G.NR, open=K.OPEN,
                    msl=form.SHAPE.MSL, ms=v([np.array(p) - [0, 0, form.SHAPE.MSL / 2] for p in form.SHAPE.MS]))
    return dict(names=rig.NAMES, mats=MATS, limber=rig.LIMBER, bend=[float(x) for x in rig.BEND], axes=[v(A[n][0]) + v(A[n][1]) if n in A else [0.0] * 6 for n in rig.NAMES], legs=legs, chart=[float(x) for x in MAPM],
                marks=[v(np.concatenate([(t['M'] * np.array(t['uv'][2:])[:, None]).reshape(-1), np.array(t['uv'][:2]) - (t['M'] @ t['c']) * np.array(t['uv'][2:]), [1.0 / math.sqrt(abs(np.linalg.det(t['M'])))], np.array(t['uv'])])) for t in marks.table()],
                ref=[dict(at=r, rows=sum((row(rig.pose(**r)[n]) for n in rig.NAMES), [])) for r in REFS])


if __name__ == '__main__':
    D = sys.argv[1]
    os.makedirs(D, exist_ok=True)
    for s in sys.argv[2:] or ['mesh', 'uv', 'bake', 'paint', 'pack']:
        globals()['step_' + s](D)
        say(s, '끝')
