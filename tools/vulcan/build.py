"""발칸 한 대를 게임 메시로 만듭니다: 보이지 않는 면 걷기, 펼친 그림(UV), 그늘과 모서리 굽기, 멀리서 쓸 단계.

python build.py <일터> [mesh|uv|bake|paint|pack ...]   (일터에 중간 결과를 두고 단계마다 이어 감. 아무것도 안 적으면 모두)
"""
import ctypes
import json
import math
import multiprocessing as mp
import os
import struct
import sys
import time
import numpy as np
from numba import njit, prange

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mesh
import rig

SIZE = 4096                        # 그림 한 변
PADDING = 3                        # 조각 사이의 빈 픽셀
EYE = np.array([0.0, 1.45, -0.62])    # 사수의 눈: 가까운 조각일수록 그림을 촘촘히
RAYS = 40
MATS = ['paint', 'cast', 'weld', 'wheel', 'tyre', 'rubber', 'steel', 'gun', 'chrome', 'glass', 'lens_red', 'lens', 'black', 'brass', 'tip', 'tipband', 'link', 'plank', 'rust', 'red', 'orange', 'white',
        'canvas', 'plate_red', 'plate_light', 'screen', 'strap', 'panel', 'amber', 'green', 'dial', 'tan', 'radome', 'label', 'label_panel', 'label_tyre']
T0 = time.time()


def say(*a):
    print('%5.1f초' % (time.time() - T0), *a, flush=True)


def poses():
    """면이 보일 수 있는 자세들. 그늘은 그 면이 처음 보이는 자세에서 굽습니다."""
    return [rig.pose(), rig.pose(lids=(100, 100, 100), door=-115, front=95), rig.pose(turn=90, elev=55), rig.pose(turn=200, elev=-5), rig.pose(turn=320, elev=80), rig.pose(lift=0.33, wheel=20)]


# ================================================================ 1. 메시: 삼각형, 보이는 면만
def step_mesh(D):
    items = mesh.gather()
    g = mesh.triangulate(items)
    say('조각', len(items), '삼각형', len(g['tri']))
    k = mesh.orient(items, g)
    if k:
        g = mesh.triangulate(items)
        say('안팎을 바로잡은 조각', k, '남은 것', mesh.orient(items, g))
    # 사람이 설 만한 자리에서 본 것: 뒷면이 보이는 얇은 판에는 안쪽 면을 덧대고, 좁은 틈으로만 보이는 면도 남김
    ps = poses()
    fr, bk = mesh.looked(g['co'], g['tri'], items, ps)
    n0 = len(items)
    src = mesh.line(items, g, bk.sum(0))
    old = len(g['tri'])
    g = mesh.triangulate(items)
    assert len(g['tri']) == old + len(src)
    say('안쪽 면을 덧댄 조각', len(items) - n0, '삼각형', len(src))
    first = mesh.visible(g, items, ps)
    few = np.concatenate([fr, bk[:, src]], 1) > 0
    k, w = first < 0, few.argmax(0)
    bare = np.array([it['uv'] is None and mesh.is_open(g['co'], t) for it, t in zip(items, np.split(g['tri'], np.cumsum(np.bincount(g['piece'], minlength=len(items)))[:-1]))])[g['piece']]
    w = np.where(k, w, first)
    seen = np.where(k, few.any(0), bare)
    for j in range(len(ps) - 1, -1, -1):                              # (그 이웃까지: 광선 사이로 빠진 것. 열린 조각은 보이는 면의 이웃도 모두: 가장자리가 사라지면 틈이 됨)
        v = np.zeros(len(g['co']), bool)
        v[g['tri'][seen & (w == j)]] = True
        first[k & v[g['tri']].any(1)] = j
    say('틈으로만 보이는 삼각형', int((k & few.any(0)).sum()), '이웃까지', int((k & (first >= 0)).sum()))
    late = k & (first >= 0)
    # 얇은 이름표는 언제나 남김
    lab = np.array([it['uv'] is not None for it in items])[g['piece']]
    first[lab & (first < 0)] = 0
    k = first >= 0
    say('보이는 삼각형', int(k.sum()), '자세마다', np.bincount(first[k], minlength=6).tolist())
    # 점에 딸린 것
    start = np.concatenate([[0], np.cumsum([len(it['p'].co) for it in items])])
    uvl = np.full((len(g['co']), 2), np.nan, np.float32)
    for i, it in enumerate(items):
        if it['uv'] is not None:
            uvl[start[i]:start[i + 1]] = it['uv']
    rep, flip, vao = mesh.groups(items)
    np.savez(D + '/mesh.npz', co=g['co'], tri=g['tri'][k], piece=g['piece'][k], nor=g['nor'][k].astype(np.float32), first=first[k], start=start, rep=rep, flip=flip, vao=vao, uvl=uvl,
             bone=np.array([rig.IDX[it['bone']] for it in items]), mat=np.array([MATS.index(it['mat']) for it in items]), smooth=np.array([float(it['p'].smooth) for it in items]), label=np.array([it['uv'] is not None for it in items]), near=late[k] | np.array(['lining' in it for it in items])[g['piece'][k]], feed=np.array([it['tag'] == 'belt' for it in items]), one=np.array([it['tag'] == 'one' for it in items]),
             full=g['tri'], fullpiece=g['piece'])


# ================================================================ 2. 펼치기
def weight(lo, hi):
    """조각마다 그림을 얼마나 촘촘히(1이 보통)."""
    d = np.linalg.norm(np.maximum(np.maximum(lo - EYE, EYE - hi), 0))
    return float(np.interp(d, [0.30, 0.8, 1.6, 2.6], [1.55, 1.15, 0.80, 0.62]))


def step_uv(D):
    import xatlas
    m = dict(np.load(D + '/mesh.npz'))
    tri, piece, start, rep, co = m['tri'], m['piece'], m['start'], m['rep'], m['co']
    # 대표 조각마다: 무리의 어느 조각에서든 보이는 삼각형(점 번호는 조각 안의 번호, 뒤집힌 짝은 되돌려서)
    loc = tri - start[piece][:, None]
    f = m['flip'][piece]
    loc[f] = loc[f][:, ::-1]
    lab = m['label'][piece]
    u, inv = np.unique(np.column_stack([rep[piece], loc])[~lab], axis=0, return_inverse=True)
    say('그림을 갖는 삼각형', len(u), '(모두', int((~lab).sum()), ')')
    # 조각마다 크기를 무게만큼 키워 넣어, 가까이서 보는 것일수록 촘촘하게
    w = np.ones(len(start) - 1)
    for i in np.unique(u[:, 0]):
        c = co[start[i]:start[i + 1]]
        w[i] = weight(c.min(0), c.max(0)) * (0.75 if np.ptp(c, axis=0).max() < 0.03 else 1.0)      # (볼트와 못은 덜)
    vi = u[:, 1:] + start[u[:, 0]][:, None]
    uq, idx = np.unique(vi, return_inverse=True)
    own = np.zeros(len(co), np.int64)
    own[vi] = u[:, :1]
    V = (co[uq] * w[own[uq]][:, None]).astype(np.float32)
    F = idx.reshape(-1, 3).astype(np.uint32)
    c = xatlas.ChartOptions()
    c.max_cost, c.normal_deviation_weight, c.roundness_weight, c.straightness_weight, c.normal_seam_weight, c.max_iterations = 5.0, 1.0, 0.01, 2.0, 0.5, 2
    A2 = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1).sum() / 2
    tpu = math.sqrt(SIZE * SIZE * 0.66 / A2)
    for k in range(12):
        at = xatlas.Atlas()
        at.add_mesh(V, F)
        p = xatlas.PackOptions()
        p.padding, p.texels_per_unit, p.resolution, p.bilinear, p.rotate_charts, p.bruteForce = PADDING, tpu, 0, True, True, False
        at.generate(c, p)
        big = max(at.width, at.height)
        say('펼침', at.chart_count, '조각', at.width, 'x', at.height, '넓이 %.1f' % A2, 'm마다 픽셀 %.0f' % tpu, '채움 %.2f' % at.utilization)
        if big <= SIZE and big > SIZE * 0.985:
            break
        tpu *= min(1.06, (SIZE * 0.997 / big)) if big > SIZE or k < 6 else 1.0
    vm, ind, uv = at[0]
    assert len(ind) == len(F) and at.atlas_count == 1 and big <= SIZE
    # 픽셀 좌표로(그림 한 변은 SIZE)
    px = uv[ind.astype(np.int64)].astype(np.float64) * [at.width, at.height]
    np.savez(D + '/uv.npz', u=u, inv=inv.reshape(-1), lab=lab, w=w, px=px, tpu=tpu)


# ================================================================ 3. 굽기
def shading(m):
    """그늘을 드리우는 삼각형: 붙인 글씨와, 한쪽에만 있는 얇은 판은 뺍니다(좌우가 같은 그림을 나눠 써서 반대쪽에 얼룩이 됨)."""
    return m['full'][~(m['one'] | m['label'])[m['fullpiece']]]


def step_bake(D):
    """그림 한 장: 빨강 그늘(AO), 초록 볼록한 모서리까지의 가까움(닳은 자리), 파랑 틈의 그늘."""
    import bake
    from scipy.ndimage import distance_transform_edt
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    co, start = m['co'], m['start']
    items = [dict(p=type('P', (), dict(co=co[start[i]:start[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
    u, inv, px = q['u'], q['inv'], q['px']
    r = u[:, 0]
    vi = u[:, 1:] + start[r][:, None]
    # 대표 삼각형의 법선과 처음 보이는 자세: 무리에서 처음 나온 것
    vis = np.nonzero(~q['lab'])[0]
    one = np.full(len(u), -1)
    one[inv[::-1]] = vis[::-1]
    nor = m['nor'][one].astype(float)
    fl = m['flip'][m['piece'][one]]
    nor[fl] = nor[fl][:, ::-1] * [-1, 1, 1]
    pose = np.full(len(u), 99)
    np.minimum.at(pose, inv, m['first'][vis])
    # 한 평면에 놓인 삼각형들은 같은 자세에서 봅니다(뚜껑 안쪽이 대각선으로 갈라져 보이지 않게)
    nn = np.cross(co[vi[:, 1]] - co[vi[:, 0]], co[vi[:, 2]] - co[vi[:, 0]])
    nn /= np.maximum(np.linalg.norm(nn, axis=1), 1e-12)[:, None]
    q0 = np.column_stack([r, np.round(nn * 40), np.round(np.einsum('nc,nc->n', nn, co[vi[:, 0]]) * 400)]).astype(np.int64)
    _, g = np.unique(q0, axis=0, return_inverse=True)
    lo = np.full(g.max() + 1, 99)
    np.minimum.at(lo, g.reshape(-1), pose)
    pose = lo[g.reshape(-1)]
    # 그늘은 절반 크기에서
    H = SIZE // 2
    tid, bc = bake.raster(px / 2, H)
    k = tid >= 0
    t = tid[k]
    W = np.column_stack([1 - bc[k].sum(1), bc[k]]).astype(float)
    P = np.einsum('nk,nkc->nc', W, co[vi[t]])
    N = np.einsum('nk,nkc->nc', W, nor[t])
    N /= np.linalg.norm(N, axis=1)[:, None]
    say('그늘을 볼 픽셀', len(t), '%.0f%%' % (100 * k.mean()))
    val = np.ones((len(t), 2), np.float32)
    do = ~m['vao'][r[t]]                       # 여럿이 나눠 쓰는 조각의 그늘은 점마다 굽습니다(pack)
    ps = poses()
    rest = rig.pose()
    cos = [mesh.posed(dict(co=co), items, o, rest) for o in ps]
    Pp, Np = P.copy(), N.copy()
    bn = m['bone'][r[t]]
    for j, o in enumerate(ps):
        if j == 0:
            continue
        for b in np.unique(bn[pose[t] == j]):
            s = (pose[t] == j) & (bn == b)
            M = o[rig.NAMES[b]] @ (np.linalg.inv(rest[rig.NAMES[b]]) if rig.NAMES[b].startswith('belt_') else np.eye(4))
            Pp[s] = P[s] @ M[:3, :3].T + M[:3, 3]
            Np[s] = N[s] @ M[:3, :3].T
    yy, xx = np.nonzero(k)
    key = np.stack([(xx * 0.7548776662 + yy * 0.5698402910) % 1, (xx * 0.3247179572 + yy * 0.8812714616 + 0.37) % 1], 1)
    full = shading(m)
    val[do] = bake.ao(cos, full, pose[t][do], Pp[do], Np[do], key[do], RAYS)
    say('그늘')
    im = np.ones((H, H, 2), np.float32)
    im[k] = val
    pos, nn = np.zeros((H, H, 3), np.float32), np.zeros((H, H, 3), np.float32)
    pos[k], nn[k] = P, N
    im = bake.soften(im, tid, pos, nn, 2, 0.007)
    im = bake.soften(im, tid, pos, nn, 1, 0.004)
    # 빈 곳은 가장 가까운 픽셀로 채우고 두 배로
    ix = distance_transform_edt(~k, return_distances=False, return_indices=True)
    im = im[ix[0], ix[1]]
    import cv2
    big = cv2.resize(im, (SIZE, SIZE), interpolation=cv2.INTER_CUBIC)
    np.savez(D + '/half.npz', k=k, t=t.astype(np.int32), P=P.astype(np.float32), N=N.astype(np.float32), ao=im[k], pose=pose[t].astype(np.int8), piece=r[t].astype(np.int32))
    say('고르게')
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
    g = bake.edge_near(p0, p1, pc, st, P, r[t])
    e = np.zeros((SIZE, SIZE), np.float32)
    e[k] = g
    dist, ix = distance_transform_edt(~k, return_indices=True)
    e = e[ix[0], ix[1]]
    out = np.stack([np.clip(big[..., 0], 0, 1), e, np.clip(big[..., 1], 0, 1)], -1)
    out[dist > 12] = (0.8, 0.0, 1.0)
    np.save(D + '/mask.npy', (out * 255 + 0.5).astype(np.uint8))
    from PIL import Image
    Image.fromarray(np.load(D + '/mask.npy')).save(D + '/mask.png')
    say('그림', out.shape)


# ================================================================ 4. 때와 닳은 자국
def step_paint(D):
    """빨강 그늘, 초록 닳은 정도, 파랑 때(0.5 깨끗함, 위로 먼지와 흙, 아래로 기름과 어두운 얼룩)."""
    import cv2
    import dirt
    from PIL import Image
    from scipy.ndimage import distance_transform_edt
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    h = dict(np.load(D + '/half.npz'))
    H = SIZE // 2
    k, P, N, ao, piece = h['k'], h['P'].astype(float), h['N'].astype(float), h['ao'], h['piece']
    bone, mat = m['bone'][piece], m['mat'][piece]
    cav = ao[:, 1]
    d = dirt.dust(P, N, cav, bone, h['pose'])
    o = dirt.oil(P, N, cav, bone)
    w = dirt.hand(P, N, bone, mat, MATS)
    say('먼지와 손때')
    # 빗물 자국: 세워진 면의 위쪽 가장자리와 틈에서 시작
    lab = q['lab']
    uni = ~m['vao'][m['piece']] & ~lab
    corner = np.full((len(m['tri']), 3, 2), np.nan)
    c = q['px'][q['inv']] / 2
    f = m['flip'][m['piece'][~lab]]
    c[f] = c[f][:, ::-1]
    corner[~lab] = c
    corner[~uni] = np.nan
    rng = np.random.default_rng(9)
    vert = (np.abs(N[:, 1]) < 0.55) & (h['pose'] != 1) & ~m['vao'][piece]
    pr = vert * (0.06 + 1.6 * (1 - cav) ** 1.5) * (dirt.NZ.rough(P + 41, 6.0) > 0.42)
    s = rng.choice(len(P), 9000, replace=False, p=pr / pr.sum())
    st = dirt.streaks(m['co'], m['tri'][~lab], corner[~lab], P[s], N[s], H)
    st = np.stack([cv2.GaussianBlur(a, (0, 0), 0.7) for a in st])
    say('빗물 자국')
    lite, dark = st[0][k], st[1][k]
    d = np.clip(d + 0.42 * lite * (1 - d) - 0.10 * dark, 0, 1)
    o = np.clip(np.maximum(o, 0.55 * dark), 0, 1)
    v = m['vao'][piece]                         # 여럿이 나눠 쓰는 조각의 때는 점마다(pack)
    b = np.where(v, 0.5, np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1))
    a = np.where(v, 1.0, ao[:, 0] * (0.55 + 0.45 * cav))
    w = np.where(v, 0.0, w)
    im = np.zeros((H, H, 3), np.float32)
    im[k] = np.stack([a, w, b], 1)
    ix = distance_transform_edt(~k, return_distances=False, return_indices=True)
    im = im[ix[0], ix[1]]
    big = np.clip(cv2.resize(im, (SIZE, SIZE), interpolation=cv2.INTER_CUBIC), 0, 1)
    e = np.load(D + '/mask.npy')[..., 1].astype(np.float32) / 255
    big[..., 1] = np.maximum(e, big[..., 1])
    out = (big * 255 + 0.5).astype(np.uint8)
    np.save(D + '/paint.npy', out)
    Image.fromarray(out).save(D + '/paint.png', compress_level=1)
    say('그림', out.shape, '평균', (out.reshape(-1, 3).mean(0) / 255).round(3))


# ================================================================ 5. 게임 메시
FAR = (0.0014, 0.0050, 0.0160)      # 멀리서 쓸 단계마다 어긋나도 되는 크기(m). 게임은 이것이 한 픽셀보다 작아질 때 갈아탑니다
SHADE = 0.0030                               # 그림자만 만드는 가벼운 메시
SHADE_LOW = 0.0200                           # 낮음과 웹판의 것((다음 버전)): 거기서 그림자 그림의 한 칸은 7.8 cm(80 m를 1024칸에)


def slim(idx, co, at, wt, err, prune=True, rims=False):
    """err m 안에서 삼각형을 줄임. rims: 열린 가장자리의 점은 그대로 둠(판과 판의 사이가 벌어지지 않게)."""
    import meshoptimizer as mo
    from meshoptimizer.simplifier import lib
    # (이 묶음은 이 함수의 인자 꼴을 적어 두지 않아 큰 수가 깨짐: 여기서 적음)
    F, U, Z = ctypes.POINTER(ctypes.c_float), ctypes.POINTER(ctypes.c_uint), ctypes.c_size_t
    lib.meshopt_simplifyWithAttributes.argtypes = [U, U, Z, F, Z, Z, F, Z, F, Z, ctypes.POINTER(ctypes.c_ubyte), Z, ctypes.c_float, ctypes.c_uint, F]
    lib.meshopt_simplifyWithAttributes.restype = Z
    out = np.zeros(len(idx), np.uint32)
    ex = float(np.ptp(co, axis=0).max())
    n = mo.simplify_with_attributes(out, idx, co, at, (np.asarray(wt) / ex).astype(np.float32), target_index_count=0, target_error=err, options=mo.SIMPLIFY_ERROR_ABSOLUTE | (mo.SIMPLIFY_PRUNE if prune else 0) | (mo.SIMPLIFY_LOCK_BORDER if rims else 0))
    return out[:n].copy()


def order(idx, n):
    import meshoptimizer as mo
    o = np.zeros_like(idx)
    mo.optimize_vertex_cache(o, idx, vertex_count=n)
    return o


def cast(m, lab, rest, err):
    """그림자 메시: 자리만 남기고(꺾인 모서리와 그림의 이음매를 붙여서) err m 안에서 줄임. 이름표는 뺌. 점, 점마다의 뼈, 삼각형."""
    co = m['co']
    sh = slim(m['tri'][~lab].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], err)
    sa, si = np.unique(sh, return_inverse=True)
    si = order(si.reshape(-1).astype(np.uint32), len(sa)).astype(np.int32)
    vb = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))[sa]
    sb = m['bone'][vb]
    SP = co[sa].copy()
    for b in np.unique(sb):
        nm = rig.NAMES[b]
        if nm.startswith('belt_'):
            M = np.linalg.inv(rest[nm])
            SP[sb == b] = SP[sb == b] @ M[:3, :3].T + M[:3, 3]
    return SP, (sb + 4096 * m['feed'][vb]).astype(np.float32), si


def step_pack(D):
    import bake
    import dirt
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    co, tri, piece, nor, lab = m['co'], m['tri'], m['piece'], m['nor'], q['lab']
    # 모서리마다의 그림 자리
    uv = np.zeros((len(tri), 3, 2))
    c = q['px'][q['inv']] / SIZE
    f = m['flip'][piece[~lab]]
    c[f] = c[f][:, ::-1]
    uv[~lab] = c
    uv[lab] = m['uvl'][tri[lab]]
    # 같은 점끼리 묶기
    key = np.column_stack([tri.reshape(-1), np.round(nor.reshape(-1, 3) * 500).astype(np.int64), np.round(uv.reshape(-1, 2) * SIZE * 32).astype(np.int64)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp = tri.reshape(-1)[at], np.repeat(piece, 3)[at]
    P, N, U = co[vi].copy(), nor.reshape(-1, 3)[at].astype(float), uv.reshape(-1, 2)[at]
    N /= np.linalg.norm(N, axis=1)[:, None]
    say('점', len(P), '삼각형', len(idx) // 3)
    # 여럿이 나눠 쓰는 조각과 이름표는 그늘과 때를 점마다
    col = np.tile(np.array([1.0, 0.5, 0.0, 0.5]), (len(P), 1))
    own = m['vao'][vp] | m['label'][vp]
    pose = np.full(len(P), 99)
    np.minimum.at(pose, idx, np.repeat(m['first'], 3))
    items = [dict(p=type('P', (), dict(co=co[m['start'][i]:m['start'][i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
    ps, rest = poses(), rig.pose()
    cos = [mesh.posed(dict(co=co), items, o, rest) for o in ps]
    Pp, Np = P.copy(), N.copy()
    bn = m['bone'][vp]
    for j in range(1, len(ps)):
        for b in np.unique(bn[pose == j]):
            s = (pose == j) & (bn == b)
            nm = rig.NAMES[b]
            M = ps[j][nm] @ (np.linalg.inv(rest[nm]) if nm.startswith('belt_') else np.eye(4))
            Pp[s], Np[s] = P[s] @ M[:3, :3].T + M[:3, 3], N[s] @ M[:3, :3].T
    rng = np.random.default_rng(2)
    a = bake.ao(cos, shading(m), pose[own], Pp[own], Np[own], rng.random((int(own.sum()), 2)), 48)
    a = np.where(m['label'][vp[own], None], np.maximum(a, 0.35), a)
    d, o = dirt.dust(P[own], N[own], a[:, 1], bn[own], pose[own]), dirt.oil(P[own], N[own], a[:, 1], bn[own])
    col[own, 0] = a[:, 0] * (0.55 + 0.45 * a[:, 1])
    col[own, 1] = np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1)
    col[own, 2] = dirt.hand(P[own], N[own], bn[own], m['mat'][vp[own]], MATS)
    # 조각마다의 작은 색 차이
    col[:, 3] = rng.random(len(m['start']))[vp]
    say('점마다의 그늘', int(own.sum()))
    code = (bn + 64 * m['mat'][vp] + 4096 * m['feed'][vp]).astype(np.float32)
    # 탄띠의 조각은 제 틀 안의 좌표로
    for b in np.unique(bn):
        nm = rig.NAMES[b]
        if nm.startswith('belt_'):
            s = bn == b
            M = np.linalg.inv(rest[nm])
            P[s], N[s] = P[s] @ M[:3, :3].T + M[:3, 3], N[s] @ M[:3, :3].T
    # 줄이기는 쉬는 자세의 자리에서(탄띠도)
    R = co[vi].astype(np.float32)
    A = np.column_stack([nor.reshape(-1, 3)[at], U, col[:, :3]]).astype(np.float32)
    wt = [0.003] * 3 + [1.2] * 2 + [0.002] * 3
    l0 = slim(idx, R, A, wt, 0.00025)
    say('0단계', len(l0) // 3)
    lods = []
    only = np.ones(len(P), bool)                                      # 틈으로만 보이는 면과 덧댄 안쪽 면만 쓰는 점: 가장 먼 단계에서는 뺌(거기서는 틈이 한 픽셀보다 작음)
    only[idx.reshape(-1, 3)[~m['near']]] = False
    for e in FAR:
        lods.append(slim(l0[np.repeat(~only[l0.reshape(-1, 3)].any(1), 3)] if e == FAR[-1] else l0, R, A, wt, e))
        say('어긋남 %.1f mm' % (e * 1000), len(lods[-1]) // 3)
    casts = [cast(m, lab, rest, e) for e in (SHADE, SHADE_LOW)]
    l0 = order(l0, len(P))
    use = np.full(len(P), -1, np.int64)
    first = np.unique(l0, return_index=True)
    o = first[0][np.argsort(first[1])]
    use[o] = np.arange(len(o))
    P, N, U, col, code = P[o], N[o], U[o], col[o], code[o]
    l0 = use[l0].astype(np.int32)
    lods = [order(use[x].astype(np.uint32), len(o)).astype(np.int32) for x in lods]
    say('게임 점', len(P), '그림자 삼각형', [len(c[2]) // 3 for c in casts], '점', [len(c[0]) for c in casts])
    # 게임의 뼈 표: 도는 자리, 탄띠의 틀(고각마다), 견줄 자세
    ev = np.arange(rig.ELEV[0], rig.ELEV[1] + 0.01, 2.5)
    row = lambda M: [float(x) for x in np.asarray(M)[:3].reshape(-1)]
    ref = [dict(turn=0.0, elev=0.0), dict(turn=37.0, elev=62.5, spin=21.0, lids=(100, 0, 40), door=-80, front=60, grip=14, wheel=30, lift=0.12, kick=0.01), dict(turn=-140.0, elev=-5.0, spin=300.0, lift=0.30, grip=-10)]
    info = dict(names=rig.NAMES, pivots=[[float(x) for x in rig.pivots()[n]] if n in rig.pivots() else [0.0] * 3 for n in rig.NAMES], elev=[float(e) for e in ev], belt=[sum((row(f) for f in rig.belt_frames(e)), []) for e in ev],
                ref=[dict(at={k: (list(v) if isinstance(v, tuple) else v) for k, v in r.items()}, rows=sum((row(rig.pose(**r)[n]) for n in rig.NAMES), [])) for r in ref], mats=MATS, limits=[rig.ELEV[0], rig.ELEV[1], rig.RADAR_TOP], far=list(FAR))
    # 모든 자세가 닿는 상자
    lo, hi = np.full(3, 9.0), np.full(3, -9.0)
    for t_ in range(0, 360, 30):
        for e in (-5, 30, 80):
            w = mesh.posed(dict(co=co), items, rig.pose(turn=t_, elev=e, lids=(100, 100, 100), door=-115), rest)
            lo, hi = np.minimum(lo, w.min(0)), np.maximum(hi, w.max(0))
    info['box'] = [[float(x) for x in lo], [float(x) for x in hi]]
    js = json.dumps(info).encode()
    with open(D + '/vulcan.bin', 'wb') as fo:
        fo.write(b'VLC1')
        fo.write(struct.pack('<I', len(js)) + js)
        fo.write(struct.pack('<III', len(P), len(l0), len(lods)))
        T = np.cross(N, np.where(np.abs(N[:, 1:2]) < 0.9, [[0.0, 1, 0]], [[1.0, 0, 0]]))
        T /= np.linalg.norm(T, axis=1)[:, None]
        for a_ in (P, N, np.column_stack([T, np.ones(len(T))]), U):
            fo.write(a_.astype('<f4').tobytes())
        fo.write((np.clip(col, 0, 1) * 255 + 0.5).astype(np.uint8).tobytes())
        fo.write(code.astype('<f4').tobytes())
        turned = lambda x: x.reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()        # (Godot는 겉에서 볼 때 시계 방향)
        fo.write(turned(l0))
        for e, x in zip(FAR, lods):
            fo.write(struct.pack('<fI', e, len(x)) + turned(x))
        for SP, sc, si in casts:
            fo.write(struct.pack('<II', len(SP), len(si)))
            fo.write(SP.astype('<f4').tobytes() + sc.astype('<f4').tobytes() + turned(si))
    say('파일', os.path.getsize(D + '/vulcan.bin') / 1e6, 'MB')


if __name__ == '__main__':
    D = sys.argv[1]
    os.makedirs(D, exist_ok=True)
    for s in sys.argv[2:] or ['mesh', 'uv', 'bake', 'paint', 'pack']:
        globals()['step_' + s](D)
        say(s, '끝')
