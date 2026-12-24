"""AN-2 한 대를 게임 메시로 만듭니다: 보이지 않는 면 걷기, 펼친 그림(UV)과 겉면 지도의 자리(UV2), 그늘 굽기, 때, 멀리서 쓸 단계.

python build.py <일터> [mesh|uv|bake|paint|pack ...]   (일터에 중간 결과를 두고 단계마다 이어 감. 아무것도 안 적으면 모두)
"""
import importlib.util
import json
import math
import multiprocessing as mp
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

_s = importlib.util.spec_from_file_location('vulcan_build', os.path.join(form.HERE, '..', 'vulcan', 'build.py'))
tool = importlib.util.module_from_spec(_s)
_s.loader.exec_module(tool)                  # (줄이기와 차례 바꾸기는 발칸의 것을 씀)

SIZE = 4096                                  # 그림 한 변
PADDING = 3
FILL = 0.62                                  # 펼친 조각들이 그림에서 차지하는 넓이의 첫 어림(맞을 때까지 고쳐 감)
RAYS = 40
PARTS = ('body', 'nose', 'wings', 'tail', 'gear', 'crew')
MATS = ['skin', 'skin_edge', 'skin_rivet', 'skin_green', 'skin_dark', 'frame', 'blue', 'olive', 'olive_green', 'tstrut', 'mast', 'pod', 'grey', 'ochre', 'lining', 'floor', 'lamp', 'gap', 'wire', 'propeller', 'yellow', 'engine', 'enblue',
        'exhaust', 'soot', 'chrome', 'steel', 'steel_dark', 'brass', 'pipe', 'dark', 'black', 'rubber', 'tyre', 'lampglass', 'lampback', 'navred', 'navgreen', 'white', 'strap', 'leather', 'fur', 'glove', 'cloth', 'face', 'helmet', 'panel', 'dial', 'gunring', 'lip']
SKINS = ['body', 'UP', 'LO', 'TP', 'fin', 'cowl']
MAPM = np.array(form.MAP) * form.CELL        # 겉면 지도의 크기(m)
FAR = (0.002, 0.008, 0.030, 0.100)           # 멀리서 쓸 단계마다 어긋나도 되는 크기(m)
FINEST = 0.0006
SHADE = 0.012                                # 그림자만 만드는 가벼운 메시
T0 = time.time()
mesh.UNDER = (-2.0, -2.0)                    # 나는 것이라 밑에서도 봄


def say(*a):
    print('%5.1f초' % (time.time() - T0), *a, flush=True)


def poses():
    """면이 보일 수 있는 자세들. 그늘은 그 면이 처음 보이는 자세에서 굽습니다."""
    return [rig.pose(), rig.pose(door=1.0, flap=40, slat=1.0, squat=(0.10, 0.10), gun=((45, 18, 0), (-45, -25, 0)), cast=35, tail=0.05),
            rig.pose(rud=25, elev=24, ail=18, squat=(-0.08, 0.0), gun=((-45, -28, 0), (45, 20, 0)), slat=0.5), rig.pose(rud=-25, elev=-24, ail=-18, flap=15, squat=(0.0, 0.16), gun=((0, -40, 0), (0, 40, 0)), cast=-60)]


# ================================================================ 둘러보는 자리
def eyes(n, seed=0.0):
    """비행기를 둘러보는 자리와 보는 곳: 둘레 몇 m에서 멀리까지, 위와 아래에서, 그리고 볼거리마다 가까이에서."""
    out = []
    D = mesh.sphere_dirs(n, seed)
    for i, d in enumerate(D):
        q = (i * 0.7548777 + seed) % 1
        r = np.array([9.5, 1.6, 6.5]) + (0.8 + 9.0 * q * q)
        out.append((d * r + [0, 0.4, -1.8], np.array([d[0] * 5.0 * ((i * 0.38) % 1), 0.4, -1.8 + d[2] * 3.5])))
    near = [((0, 0.0, 3.3), 1.5, (0, 0, 1)), ((0, 0.0, 3.3), 1.0, (0, 0, 1)), ((0.9, -0.1, 2.9), 1.2, (1, 0, 0.3)), ((-0.9, -0.1, 2.7), 1.2, (-1, 0, 0.2)), ((0.5, 0.95, 1.5), 1.1, (1, 0.5, 0.6)), ((-0.5, 0.95, 1.5), 1.1, (-1, 0.5, 0.6)), ((0, 1.0, 1.9), 1.2, (0, 0.6, 1)),
            ((0.8, 0.1, -2.5), 1.4, (1, 0.1, 0)), ((0.8, 0.1, -2.5), 1.0, (1, -0.2, 0.1)), ((0.95, 0.38, -0.5), 1.0, (1, 0, 0)), ((-0.95, 0.38, -0.5), 1.0, (-1, 0, 0)), ((0.95, 0.38, -1.13), 0.8, (1, 0.1, 0)), ((-0.95, 0.38, -1.13), 0.8, (-1, 0.1, 0)), ((1.5, -1.3, 1.1), 1.2, (0.7, -0.2, 0.6)), ((-1.5, -1.3, 1.1), 1.2, (-0.7, -0.2, 0.6)),
            ((0, -0.6, -6.6), 1.0, (0.7, -0.2, -0.3)), ((0, 1.6, -7.2), 1.8, (0.7, 0.3, -0.6)), ((0.8, 1.2, 0.0), 1.4, (0.8, 0.6, 0.3)), ((5.5, 0.3, -0.4), 1.4, (0.2, -0.3, 0.9))]
    for k, (c, r, d) in enumerate(near):
        d = np.array(d, float) / np.linalg.norm(d)
        for i in range(max(3, n // 20)):
            v = mesh.sphere_dirs(97, seed)[(i * 31 + k * 7) % 97]
            w = d + v * 0.75
            out.append((np.array(c) + w / np.linalg.norm(w) * r * (0.8 + 0.6 * ((i * 0.618) % 1)), np.array(c, float) + v * 0.12))
    return out


mesh.eyes = eyes


def outside(s, n, e):
    """눈이 물건 속에 있지 않은지(속이 빈 얇은 판이 많아 뒷면은 5%까지 봐 줌)."""
    d = mesh.sphere_dirs(600).astype(np.float32)
    h, x = mesh.shoot(s, e, d)
    k = h >= 0
    return not k.any() or (x[k].min() > 0.10 and (np.einsum('nc,nc->n', n[h[k]], d[k]) > 0).mean() < 0.05)


mesh.outside = outside


def views():
    """게임에서 보는 도구(an2_show.gd)의 정해진 자리들: 이름 -> 눈, 보는 곳, 렌즈 mm(가로 36 mm 화면)."""
    s = open(os.path.join(form.HERE, '..', '..', 'godot', 'tests', 'an2_show.gd'), encoding='utf-8').read()
    s = s[s.index('const VIEWS'):].split('\nvar ')[0]
    return {k: [float(x) for x in v.split(',')] for k, v in re.findall(r'"(\w+)": \[([^\]]+)\]', s)}


def lens(c, w=1600, h=1000):
    """그 자리에서 화면의 점마다의 광선."""
    e, o = np.array(c[:3]), np.array(c[3:6])
    f = (o - e) / np.linalg.norm(o - e)
    r = np.cross(f, [0, 1.0, 0] if abs(f[1]) < 0.99 else [0, 0, 1.0])
    r /= np.linalg.norm(r)
    x, y = (np.arange(w) + 0.5) / w * 2 - 1, (1 - (np.arange(h) + 0.5) / h * 2) * h / w
    d = (f + (x[None, :, None] * r + y[:, None, None] * np.cross(r, f)) * 18.0 / c[6]).reshape(-1, 3)
    return e, (d / np.linalg.norm(d, axis=1)[:, None]).astype(np.float32)


def _view_job(a):
    co, tri, cs = a
    s, n, c = mesh.scene(co, tri), mesh.facing(co, tri), np.zeros(len(tri), np.int64)
    for v in cs:
        e, d = lens(v)
        h, _ = mesh.shoot(s, e, d)
        k = np.nonzero(h >= 0)[0]
        c += np.bincount(h[k[np.einsum('nc,nc->n', n[h[k]], d[k]) < 0]], minlength=len(tri))
    return c


def viewed(g, items, ps):
    """자세마다, 게임의 그 화면들에서 앞면이 보인 점의 수 (자세, 삼각형)."""
    V, rest = list(views().values()), rig.pose()
    jobs = [(mesh.posed(g, items, o, rest), g['tri'], V[i::2]) for o in ps for i in range(2)]
    with mp.get_context('fork').Pool(4) as pool:
        r = pool.map(_view_job, jobs, chunksize=1)
    return np.array([r[i] + r[i + 1] for i in range(0, len(r), 2)])


# ================================================================ 1. 메시: 삼각형, 보이는 면만
def gather():
    b = hold.Hold()
    for p in PARTS:
        importlib.import_module(p).build(b)
    glass = [it for it in b.items if it['mat'] == 'glass']
    return [it for it in b.items if it['mat'] != 'glass'], glass


def weight(it):
    """조각마다 그림을 얼마나 촘촘히(1이 보통)."""
    c, t = it['p'].co, it['tag']
    w = 1.0
    if it['skin'] is None:
        w = {'one': 0.80, 'wire': 0.6, 'pipein': 0.8}.get(t, 1.15)
        if it['mat'] in ('lining', 'floor'):
            w = 0.62
        elif it['mat'] in ('engine', 'enblue', 'pipe'):
            w = 0.85
        if np.ptp(c, axis=0).max() < 0.05:
            w *= 0.75
    return w


def lay2(name, P, N):
    """삼각형마다 겉면 지도의 자리 (t, 3, 2) m. 좌우와 위아래는 삼각형 하나가 함께 정함."""
    c = P.mean(1)
    sg = np.where(c[:, 0] >= 0, 1.0, -1.0)
    n = len(P)
    q = P.reshape(-1, 3)
    if name == 'body':
        Z, s = form.body_at(q)
        return form.spot('body', Z, np.repeat(sg, 3) * s * form.GIRTH).reshape(n, 3, 2)
    if name == 'cowl':
        a0 = np.arctan2(c[:, 0], c[:, 1] - 0.015)
        a = np.arctan2(q[:, 0], q[:, 1] - 0.015)
        r = np.repeat(a0, 3)
        a = r + (a - r + math.pi) % (2 * math.pi) - math.pi
        return form.spot('cowl', a * 0.768, q[:, 2] + 0.075 * q[:, 1] * form.smooth(2.8, 3.5, q[:, 2])).reshape(n, 3, 2)
    if name == 'fin':
        sg = np.where(np.abs(N[:, 0]) > 0.2, np.sign(N[:, 0]), sg)
        k = np.repeat(sg > 0, 3)
        u = form.fin_u(q[:, 1], q[:, 2])
        return np.where(k[:, None], form.spot('fin_l', u, q[:, 1]), form.spot('fin_r', u, q[:, 1])).reshape(n, 3, 2)
    w = form.WINGS[name]
    x, zeta, eta = w.back(q)
    ce = w.back(c)
    e = ce[2] - w.camber(np.clip(ce[1] / w.chord, 0, 1)) * w.chord
    up = np.where(np.abs(N[:, 1]) > 0.30, N[:, 1] > 0, e > 0)
    u = x * np.repeat(sg, 3)
    k = np.repeat(up, 3)[:, None]
    a = name.lower()
    return np.where(k, form.spot(a + '_t', u, zeta), form.spot(a + '_b', u, zeta)).reshape(n, 3, 2)


def step_mesh(D):
    items, glass = gather()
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
        if it['mat'] == 'skin':
            it['mat'] = 'lining'                                      # (겉판의 안쪽은 밑칠한 색)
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
    few[:2] |= viewed(g, items, ps[:2]) > 0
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
        uv2[m] = lay2(n, P[m], N[m])
    e = uv2 - uv2[:, :1]
    a2 = np.abs(e[:, 1, 0] * e[:, 2, 1] - e[:, 1, 1] * e[:, 2, 0])
    r = a2 / np.maximum(A, 1e-20)
    slat = np.array([it['tag'] == 'slat' for it in items])[pc]           # (슬랫은 코끝까지 골이 이어짐: 그 골은 지도의 눌린 쪽과 상관없음)
    plain = (sk >= 0) & ((r < np.where(slat, 0.04, 0.33)) | (r > 3.2))
    mat[plain & (mat == MATS.index('skin'))] = MATS.index('skin_edge')
    for i, n in enumerate(SKINS):                                      # (조종면 앞, 틈 안쪽의 막힌 면: 지도에 놓을 수 없으니 어두운 색)
        m = np.nonzero((sk == i) & plain)[0]
        if n in form.WINGS:
            w = form.WINGS[n]
            z = w.back(P[m].reshape(-1, 3))[1].reshape(-1, 3)
            m = m[(np.ptp(z, axis=1) < 0.004) & (np.abs(z.mean(1) - form.HINGE[n]) < 0.03)]
        elif n == 'fin':
            m = m[np.abs(N[m][:, 2]) > 0.93]
            y = P[m].mean(1)
            m = m[np.minimum(np.abs(y[:, 2] - form.gap(y[:, 1])), np.abs(y[:, 2] - form.gap(y[:, 1]) - 0.32)) < 0.03]
        else:
            continue
        mat[m] = MATS.index('skin_dark')
        sk[m] = -1
    say('겉면의 삼각형', int((sk >= 0).sum()), '줄 없는 것', int(plain.sum()), '넓이 %.2f / %.2f m²' % (A[plain].sum() / 2, A[sk >= 0].sum() / 2))
    # 못 머리는 가장 가까운 겉면의 자리(색만 씀)
    from scipy.spatial import cKDTree
    s = np.nonzero(sk >= 0)[0]
    cen = P.mean(1)
    T = cKDTree(np.vstack([cen[s], P[s, 0], P[s, 1], P[s, 2]]))
    m = np.nonzero(mat == MATS.index('skin_rivet'))[0]
    if len(m):
        pp = np.array([it['p'].co.mean(0) for it in items])
        _, j = T.query(pp[pc[m]])
        q = np.concatenate([uv2[s].mean(1), uv2[s, 0], uv2[s, 1], uv2[s, 2]])[j]
        uv2[m] = q[:, None]
    # 유리: 한 장씩, 뒤집지 않음
    gg = mesh.triangulate(glass)
    start = np.concatenate([[0], np.cumsum([len(it['p'].co) for it in items])])
    rep, flip, vao = mesh.groups(items)
    np.savez(D + '/mesh.npz', co=g['co'], tri=tri, piece=pc, nor=g['nor'][k].astype(np.float32), first=first[k], start=start, rep=rep, flip=flip, vao=vao, uv2=uv2.astype(np.float32), mat=mat, skin=sk,
             bone=np.array([rig.IDX[it['bone']] for it in items]), smooth=np.array([float(it['p'].smooth) for it in items]), near=late[k] | np.array(['lining' in it for it in items])[pc],
             inside=np.array([it['tag'] == 'one' for it in items]), flat=np.array([it['tag'] == 'flat' for it in items]), w=np.array([weight(it) for it in items]), full=g['tri'], fullpiece=g['piece'],
             gco=gg['co'], gtri=gg['tri'], gnor=gg['nor'], gbone=np.array([rig.IDX[it['bone']] for it in glass])[gg['piece']])


# ================================================================ 2. 펼치기
def step_uv(D):
    import xatlas
    m = dict(np.load(D + '/mesh.npz'))
    tri, piece, start, rep, co = m['tri'], m['piece'], m['start'], m['rep'], m['co']
    loc = tri - start[piece][:, None]
    f = m['flip'][piece]
    loc[f] = loc[f][:, ::-1]
    u, inv = np.unique(np.column_stack([rep[piece], loc]), axis=0, return_inverse=True)
    say('그림을 갖는 삼각형', len(u), '(모두', len(tri), ')')
    w = m['w']
    vi = u[:, 1:] + start[u[:, 0]][:, None]
    uq, idx = np.unique(vi, return_inverse=True)
    own = np.zeros(len(co), np.int64)
    own[vi] = u[:, :1]
    V = (co[uq] * w[own[uq]][:, None]).astype(np.float32)
    F = idx.reshape(-1, 3).astype(np.uint32)
    # 세 점이 거의 한 줄에 놓인 실 같은 삼각형은 펼치지 않고, 이웃의 자리를 빌려 씀(펼치면 끝없이 늘어남)
    q = V[F]
    n2 = np.linalg.norm(np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]), axis=1)
    e = np.max([np.linalg.norm(q[:, i] - q[:, j], axis=1) for i, j in ((0, 1), (1, 2), (2, 0))], 0)
    ok = n2 / np.maximum(e, 1e-12) > 4e-5
    F0, F = F, F[ok]
    say('실 같은 삼각형', int((~ok).sum()))
    c = xatlas.ChartOptions()
    c.max_cost, c.normal_deviation_weight, c.roundness_weight, c.straightness_weight, c.normal_seam_weight, c.max_iterations = 6.0, 1.0, 0.01, 2.0, 0.5, 2
    A2 = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1).sum() / 2
    tpu = math.sqrt(SIZE * SIZE * FILL / A2)
    best = None
    for k in range(9):
        at = xatlas.Atlas()
        at.add_mesh(V, F)
        p = xatlas.PackOptions()
        p.padding, p.texels_per_unit, p.resolution, p.bilinear, p.rotate_charts, p.bruteForce = PADDING, tpu, 0, True, True, False
        at.generate(c, p)
        big = max(at.width, at.height)
        say('펼침', at.chart_count, '조각', at.width, 'x', at.height, '넓이 %.1f' % A2, 'm마다 픽셀 %.0f' % tpu, '채움 %.2f' % at.utilization)
        if big <= SIZE and at.atlas_count == 1 and (best is None or tpu > best[0]):
            best = (tpu, at)
        if best and best[0] == tpu and big > SIZE * 0.985:
            break
        tpu *= min(1.06, (SIZE * 0.997 / big)) if big > SIZE or k < 5 else 1.0
        if best and big > SIZE and tpu <= best[0] * 1.004:
            break
    tpu, at = best
    vm, ind, uv = at[0]
    assert len(ind) == len(F)
    got = uv[ind.astype(np.int64)].astype(np.float64) * [at.width, at.height]
    near = np.zeros((len(V), 2))
    near[F.reshape(-1)] = got.reshape(-1, 2)
    px = np.repeat(near[F0[:, :1]], 3, 1)                              # (셋 다 한 점에: 그림을 덮지 않게)
    px[ok] = got
    say('고른 것: m마다 픽셀 %.0f' % tpu)
    np.savez(D + '/uv.npz', u=u, inv=inv.reshape(-1), px=px, tpu=tpu)


# ================================================================ 3. 굽기
class At:
    """자세마다의 모든 점과, 점을 그 자세로 옮기는 일."""

    def __init__(s, m):
        s.m, s.ps = m, poses()
        st = m['start']
        s.items = [dict(p=type('P', (), dict(co=m['co'][st[i]:st[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
        s.cos = [mesh.posed(dict(co=m['co']), s.items, o, None) for o in s.ps]

    def move(s, P, N, bone, pose):
        P, N = P.copy(), N.copy()
        for j in range(1, len(s.ps)):
            for b in np.unique(bone[pose == j]):
                k = (pose == j) & (bone == b)
                M = s.ps[j][rig.NAMES[b]]
                P[k], N[k] = P[k] @ M[:3, :3].T + M[:3, 3], N[k] @ M[:3, :3].T
        return P, N

    def ao(s, P, N, bone, pose, key, rays):
        """그늘 둘(넓은 것, 틈). 비행기는 커서 절반으로 줄여 보고(3 m까지의 것이 가림), 땅은 없음."""
        P, N = s.move(P, N, bone, pose)
        k = 0.5
        up = np.array([0, 100.0, 0])
        return bake.ao([c * k + up for c in s.cos], s.m['full'][~s.m['flat'][s.m['fullpiece']]], pose, P * k + up, N, key, rays)


def lift(a, inside):
    """창과 문으로 들어온 빛이 안에서 되비치는 만큼 밝힘."""
    r = np.where(inside, 0.62, 0.30)
    return a / (1 - r * (1 - a)) * (1 - 0.10 * inside) + 0.10 * inside


def room(m, vp, N):
    """점마다 객실 안(조종석 칸막이의 뒤)인지. 게임은 이 표시를 보고 하늘빛을 덜고 해는 열린 문으로만 들임(an2art.gd의 let_in): 그림자가 닿지 않는 먼 곳에서도, 그림자가 없는 웹판에서도 문 안이 어두움."""
    co, st = m['co'], m['start']
    zs, ys = np.linspace(-3.70, 0.66, 219), np.linspace(-1.0, 1.5, 251)
    T = np.array([np.interp(-ys, -r[:, 1], r[:, 0], left=0, right=0) for r in (form.ring(z, 193) for z in zs)])
    i, j = (np.clip(np.round((co[:, k] - a[0]) / (a[1] - a[0])).astype(int), 0, len(a) - 1) for k, a in ((2, zs), (1, ys)))
    deep = np.where((co[:, 2] > zs[0]) & (co[:, 2] < zs[-1]), T[i, j] - np.abs(co[:, 0]), -1.0)      # (동체의 겉에서 안으로 들어온 깊이)
    lo = np.minimum.reduceat(deep, st[:-1])
    z = (np.minimum.reduceat(co[:, 2], st[:-1]) + np.maximum.reduceat(co[:, 2], st[:-1])) / 2
    k = (m['inside'] | np.isin(m['bone'], [rig.NAMES.index(n) for n in ('gunp_l', 'gunp_r')])) & (lo > 0.02)
    return (k & (z < 0.55))[vp] | ((k & (z >= 0.55) & (z < 0.62))[vp] & (N[:, 2] < -0.5))             # (칸막이는 뒤를 보는 면만)


def step_bake(D):
    from scipy.ndimage import distance_transform_edt
    import cv2
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    co, start = m['co'], m['start']
    u, inv, px = q['u'], q['inv'], q['px']
    r = u[:, 0]
    vi = u[:, 1:] + start[r][:, None]
    one = np.full(len(u), -1)
    one[inv[::-1]] = np.arange(len(inv))[::-1]
    nor = m['nor'][one].astype(float)
    fl = m['flip'][m['piece'][one]]
    nor[fl] = nor[fl][:, ::-1] * [-1, 1, 1]
    pose = np.full(len(u), 99)
    np.minimum.at(pose, inv, m['first'])
    H = SIZE // 2
    tid, bc = bake.raster(px / 2, H)
    k = tid >= 0
    t = tid[k]
    W = np.column_stack([1 - bc[k].sum(1), bc[k]]).astype(float)
    P = np.einsum('nk,nkc->nc', W, co[vi[t]])
    N = np.einsum('nk,nkc->nc', W, nor[t])
    N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]
    say('그늘을 볼 픽셀', len(t), '%.0f%%' % (100 * k.mean()))
    at = At(m)
    val = np.ones((len(t), 2), np.float32)
    do = ~m['vao'][r[t]]
    bn = m['bone'][r[t]]
    yy, xx = np.nonzero(k)
    key = np.stack([(xx * 0.7548776662 + yy * 0.5698402910) % 1, (xx * 0.3247179572 + yy * 0.8812714616 + 0.37) % 1], 1)
    val[do] = at.ao(P[do], N[do], bn[do], pose[t][do], key[do], RAYS)
    say('그늘')
    im = np.ones((H, H, 2), np.float32)
    im[k] = val
    pos, nn = np.zeros((H, H, 3), np.float32), np.zeros((H, H, 3), np.float32)
    pos[k], nn[k] = P, N
    im = bake.soften(im, tid, pos, nn, 2, 0.014)
    im = bake.soften(im, tid, pos, nn, 1, 0.008)
    np.savez(D + '/half.npz', k=k, t=t.astype(np.int32), P=P.astype(np.float32), N=N.astype(np.float32), ao=im[k], pose=pose[t].astype(np.int8), piece=r[t].astype(np.int32))
    # 닳은 모서리는 온 크기에서
    tid, bc = bake.raster(px, SIZE)
    k = tid >= 0
    t = tid[k]
    W = np.column_stack([1 - bc[k].sum(1), bc[k]]).astype(np.float32)
    P = np.einsum('nk,nkc->nc', W, co[vi[t]].astype(np.float32))
    ft, fp = m['full'], m['fullpiece']
    keep = np.isin(fp, np.unique(r))
    ft, fp = ft[keep], fp[keep]
    fn = np.cross(co[ft[:, 1]] - co[ft[:, 0]], co[ft[:, 2]] - co[ft[:, 0]])
    fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-20)[:, None]
    p0, p1, pc, st = bake.edges(co, ft, fn, fp, m['smooth'])
    say('볼록한 모서리', len(p0), '픽셀', len(t))
    e = np.zeros((SIZE, SIZE), np.float32)
    e[k] = bake.edge_near(p0, p1, pc, st, P, r[t], 0.013)
    np.savez(D + '/fine.npz', t=t.astype(np.int32), bc=bc[k].astype(np.float32), k=k, e=e[k])
    say('모서리')


# ================================================================ 4. 때와 이음매
def lead(P, sk, bone):
    """날개와 꼬리날개의 앞전까지의 거리(m)."""
    d = np.full(len(P), 9.0)
    for n in ('UP', 'LO', 'TP'):
        m = sk == SKINS.index(n)
        x, zeta, _ = form.WINGS[n].back(P[m])
        d[m] = zeta - form.WINGS[n].edges(x)[0]
    m = sk == SKINS.index('fin')
    d[m] = np.maximum(form._zf(np.clip(P[m, 1], 0.6, 3.534)) - P[m, 2], 0)
    return d


def dirt(P, N, cav, bn, mt, sk):
    d, o = wear.dust(P, N, cav, bn), wear.oil(P, N, cav, bn)
    w = wear.hand(P, N, bn, mt == MATS.index('propeller'), lead(P, sk, bn))
    return d, o, w


def step_paint(D):
    """빨강 그늘, 초록 닳은 정도, 파랑 때(0.5 깨끗함, 위로 먼지와 흙, 아래로 기름)."""
    import cv2
    from PIL import Image
    from scipy.ndimage import distance_transform_edt
    m, q, h = (dict(np.load(D + '/%s.npz' % n)) for n in ('mesh', 'uv', 'half'))
    H = SIZE // 2
    k, P, N, ao, piece = h['k'], h['P'].astype(float), h['N'].astype(float), h['ao'], h['piece']
    one = np.full(len(q['u']), -1)
    one[q['inv'][::-1]] = np.arange(len(q['inv']))[::-1]
    bone, mt, sk = m['bone'][piece], m['mat'][one][h['t']], m['skin'][one][h['t']]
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
    ext = (sk >= 0) & (h['pose'] == 0)
    L = skin.run()
    pp = P / 1.0
    uv2 = m['uv2'][one]
    f = m['flip'][m['piece'][one]]                                     # (뒤집힌 짝에서 온 것은 모서리의 차례를 대표에 맞춤)
    uv2[f] = uv2[f][:, ::-1]
    st = np.zeros((2, H, H), np.float32)
    g0 = np.array([0.0, -math.cos(math.radians(form.PARK)), -math.sin(math.radians(form.PARK))])
    for g, pr, n, sc, sd in ((g0, ext * (np.abs(N[:, 1]) < 0.6) * (0.05 + 1.6 * (1 - cav)) * (wear.NZ.rough(P + 41, 3.0) > 0.45), 6000, 1.7, 3), ((0, 0.0, -1.0), ext * (0.05 + 1.2 * (1 - cav)) * (wear.NZ.rough(P + 51, 2.0) > 0.45), 7000, 1.8, 5)):
        s = rng.choice(len(P), n, replace=False, p=pr / pr.sum())
        a = wear.streaks(m['co'], m['tri'], corner, P[s], N[s], H, sd, 0.005, sc, g, 0.45)
        st = np.maximum(st, np.stack([cv2.GaussianBlur(x, (0, 0), 0.7) for x in a]))
    say('흐른 자국')
    lite, dark = st[0][k], st[1][k]
    d = np.clip(d + 0.26 * lite * (1 - d) - 0.10 * dark, 0, 1)
    o = np.clip(np.maximum(o, 0.42 * dark), 0, 1)
    v = m['vao'][piece]
    ins = m['inside'][piece]
    b = np.where(v, 0.5, np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1))
    a = np.where(v, 1.0, lift(ao[:, 0], ins) * (0.55 + 0.45 * cav))
    w = np.where(v, 0.0, w)
    im = np.zeros((H, H, 3), np.float32)
    im[k] = np.stack([a, w, b], 1)
    ix = distance_transform_edt(~k, return_distances=False, return_indices=True)
    im = im[ix[0], ix[1]]
    big = np.clip(cv2.resize(im, (SIZE, SIZE), interpolation=cv2.INTER_CUBIC), 0, 1)
    # 온 크기: 닳은 모서리, 이음매와 리벳(멀리서 보일 부드러운 것), 이음매를 따라 낀 때
    h = dict(np.load(D + '/fine.npz'))
    kk, t = h['k'], h['t']
    W = np.column_stack([1 - h['bc'].sum(1), h['bc']])
    big[..., 1][kk] = np.maximum(big[..., 1][kk], h['e'])
    s = np.nonzero(m['mat'][one][t] == MATS.index('skin'))[0]
    at = np.einsum('nk,nkc->nc', W[s], uv2[t[s]].astype(np.float32))
    seam, riv = skin.soft(L, at.astype(float), 0.0052)
    grime = skin.soft(L, at.astype(float), 0.030)[0]
    x = big[kk]
    nz = wear.NZ.rough(np.column_stack([at, np.zeros(len(at))]) + 70.0, 3.0)
    x[s, 0] *= 1 - 0.34 * seam - 0.16 * riv
    x[s, 2] = np.clip(x[s, 2] - 0.10 * grime * (0.3 + nz) - 0.05 * riv, 0, 1)
    big[kk] = x
    dist, ix = distance_transform_edt(~kk, return_indices=True)
    big = big[ix[0], ix[1]]
    big[dist > 12] = (0.8, 0.0, 0.5)
    out = (big * 255 + 0.5).astype(np.uint8)
    np.save(D + '/paint.npy', out)
    Image.fromarray(out).save(D + '/paint.png', compress_level=1)
    say('그림', out.shape, '평균', (out.reshape(-1, 3).mean(0) / 255).round(3))


# ================================================================ 5. 게임 메시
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
    a = At(m).ao(P[own], N[own], bn[own], pose[own], rng.random((int(own.sum()), 2)), 48)
    d, o, w = dirt(P[own], N[own], a[:, 1], bn[own], vm[own], np.full(int(own.sum()), -1))
    col[own, 0] = lift(a[:, 0], m['inside'][vp[own]]) * (0.55 + 0.45 * a[:, 1])
    col[own, 1] = np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1)
    col[own, 2] = w
    col[:, 3] = rng.random(len(m['start']))[vp]
    say('점마다의 그늘', int(own.sum()))
    cab = room(m, vp, N)
    say('객실 안의 점', int(cab.sum()), '조각', len(np.unique(vp[cab])))
    code = (bn + 64 * vm + 4096 * cab).astype(np.float32)
    R = P.astype(np.float32)
    A = np.column_stack([N, U, U2 * MAPM, col[:, :3]]).astype(np.float32)
    wt = [0.006] * 3 + [2.4] * 2 + [0.35] * 2 + [0.004] * 3
    l0 = tool.slim(idx, R, A, wt, FINEST, rims=True)                  # (열린 가장자리를 붙들어 둠: 판의 끝이 물러나 그 틈으로 뒤가 비쳤음)
    say('0단계', len(l0) // 3)
    lods = []
    only = np.ones(len(P), bool)                                      # 틈으로만 보이는 면: 먼 두 단계에서는 뺌
    only[idx.reshape(-1, 3)[~m['near']]] = False
    ins = m['inside'][vp]
    area = np.bincount(piece, np.linalg.norm(np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]]), axis=1) / 2, len(m['start']))
    wall = m['inside'][vp] & (area[vp] > np.where(cab, 1.5, 0.10))     # (객실의 벽과 바닥, 조종석의 벽과 조종사의 몸: 가장 먼 단계에도 남김. 빼면 열린 문과 유리로 하늘이 비침)
    only, ins = only & ~wall, ins & ~wall
    flat = m['flat'][vp]                                              # (면 위에 놓인 얇은 띠: 가까운 단계에서는 줄이지 않음)
    for i, e in enumerate(FAR):
        s = l0
        if i == 0:
            k = np.repeat(flat[l0.reshape(-1, 3)].all(1), 3)
            lods.append(np.concatenate([tool.slim(l0[~k], R, A, wt, e), l0[k]]))
            say('어긋남 %.0f mm' % (e * 1000), len(lods[-1]) // 3)
            continue
        if i >= 2:
            s = l0[np.repeat(~(only[l0.reshape(-1, 3)].any(1) | (ins[l0.reshape(-1, 3)].any(1) if i == 3 else False)), 3)]
        lods.append(tool.slim(s, R, A, wt, e))
        say('어긋남 %.0f mm' % (e * 1000), len(lods[-1]) // 3)
    keep = ~m['inside'][piece] & ~m['flat'][piece]
    sh = tool.slim(tri[keep].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], SHADE)
    # 점의 차례를 쓰는 차례로
    l0 = tool.order(l0, len(P))
    use = np.full(len(P), -1, np.int64)
    first = np.unique(l0, return_index=True)
    o = first[0][np.argsort(first[1])]
    use[o] = np.arange(len(o))
    P, N, U, U2, col, code = P[o], N[o], U[o], U2[o], col[o], code[o]
    l0 = use[l0].astype(np.int32)
    lods = [tool.order(use[x].astype(np.uint32), len(o)).astype(np.int32) for x in lods]
    sa, si = np.unique(sh, return_inverse=True)
    si = tool.order(si.reshape(-1).astype(np.uint32), len(sa)).astype(np.int32)
    vb = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))[sa]
    sc = m['bone'][vb].astype(np.float32)
    SP = co[sa]
    say('게임 점', len(P), '그림자 삼각형', len(si) // 3, '점', len(sa))
    # 유리: 점마다 뼈
    gk = np.column_stack([m['gtri'].reshape(-1), np.round(m['gnor'].reshape(-1, 3) * 500).astype(np.int64)])
    _, ga, gi = np.unique(gk, axis=0, return_index=True, return_inverse=True)
    GP, GN, GB = m['gco'][m['gtri'].reshape(-1)[ga]], m['gnor'].reshape(-1, 3)[ga], np.repeat(m['gbone'], 3)[ga].astype(np.float32)
    say('유리 삼각형', len(gi) // 3)
    info = info_()
    lo, hi = np.full(3, 99.0), np.full(3, -99.0)
    for c_ in At(m).cos:
        lo, hi = np.minimum(lo, c_.min(0)), np.maximum(hi, c_.max(0))
    r = 1.86                                                          # (프로펠러가 도는 자리까지)
    lo, hi = np.minimum(lo, [-r, -r, 3.6]), np.maximum(hi, [r, r, 4.1])
    info['box'] = [[float(x) for x in lo], [float(x) for x in hi]]
    info['far'] = list(FAR)
    js = json.dumps(info).encode()
    turned = lambda x: x.reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()        # (Godot는 겉에서 볼 때 시계 방향)
    with open(D + '/an2.bin', 'wb') as fo:
        fo.write(b'ANT2')
        fo.write(struct.pack('<I', len(js)) + js)
        fo.write(struct.pack('<III', len(P), len(l0), len(lods)))
        T = np.cross(N, np.where(np.abs(N[:, 1:2]) < 0.9, [[0.0, 1, 0]], [[1.0, 0, 0]]))
        T /= np.linalg.norm(T, axis=1)[:, None]
        for a_ in (P, N, np.column_stack([T, np.ones(len(T))]), U, U2):
            fo.write(a_.astype('<f4').tobytes())
        fo.write((np.clip(col, 0, 1) * 255 + 0.5).astype(np.uint8).tobytes())
        fo.write(code.astype('<f4').tobytes())
        fo.write(turned(l0))
        for e, x in zip(FAR, lods):
            fo.write(struct.pack('<fI', e, len(x)) + turned(x))
        fo.write(struct.pack('<II', len(SP), len(si)))
        fo.write(SP.astype('<f4').tobytes() + sc.astype('<f4').tobytes() + turned(si))
        fo.write(struct.pack('<II', len(GP), len(gi)))
        fo.write(GP.astype('<f4').tobytes() + GN.astype('<f4').tobytes() + GB.astype('<f4').tobytes() + turned(gi.reshape(-1)))
    say('파일', os.path.getsize(D + '/an2.bin') / 1e6, 'MB')


REFS = [dict(), dict(spin=37, rud=18, elev=-14, ail=11, flap=30, slat=0.8, squat=(0.12, -0.04), roll=70, tail=0.04, cast=50, troll=33, door=0.7, gun=((30, -20, 0.03), (-42, 25, 0.0)), head=(25, -18)),
        dict(spin=211, rud=-22, elev=20, ail=-16, flap=0, slat=0.0, squat=(-0.06, 0.15), roll=-20, tail=0.0, cast=-35, troll=-60, door=1.0, gun=((-12, 40, 0.0), (8, -33, 0.05)), head=(-40, 30))]


def info_():
    """게임이 읽는 표: 뼈 이름과 축, 다리의 자리, 견줄 자세, 표식."""
    import body
    import crew
    import gear
    import marks
    row = lambda M: [float(x) for x in np.asarray(M)[:3].reshape(-1)]
    v = lambda p: [float(x) for x in p]
    A = rig.axes()
    return dict(names=rig.NAMES, mats=MATS, axes=[v(A[n][0]) + v(A[n][1]) if n in A else [0.0] * 6 for n in rig.NAMES],
                gear=dict(low=v(gear.LOW), top=v(gear.TOP), piv=v(gear.PIV[0]), wheel=v(gear.WHEEL), tail=v(gear.TAIL), r=float(gear.R), tr=float(gear.TR)),
                door=[float(x) for x in body.DOOR], gun=v(A['guny_l'][0]),
                marks=[v(np.concatenate([(t['M'] * np.array(t['uv'][2:])[:, None]).reshape(-1), np.array(t['uv'][:2]) - (t['M'] @ t['c']) * np.array(t['uv'][2:]), [t['side']]])) for t in marks.table()],
                ref=[dict(at={k: json.loads(json.dumps(x)) for k, x in r.items()}, rows=sum((row(rig.pose(**r)[n]) for n in rig.NAMES), [])) for r in REFS])


if __name__ == '__main__':
    D = sys.argv[1]
    os.makedirs(D, exist_ok=True)
    for s in sys.argv[2:] or ['mesh', 'uv', 'bake', 'paint', 'pack']:
        globals()['step_' + s](D)
        say(s, '끝')
