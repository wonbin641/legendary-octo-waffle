"""차 한 대(두돈반, 적의 차들)를 게임 메시로 만드는 길: 보이지 않는 면 걷기, 펼친 그림(UV)과 위장 무늬 지도의 자리(UV2), 그늘 굽기, 때, 멀리서 쓸 단계.

차마다의 폴더에 form, rig, hold, skin, dirt, marks와 build.py가 있고, 그 build.py가 run(globals())로 부릅니다. 펼치기와 굽기는 AN-2의 것(../an2/build.py),
멀리서 쓸 단계는 비호와 함께 쓰는 것(far.py)입니다. 부르는 쪽이 정하는 것: PARTS(부분들), MATS(재질의 차례), SIZE(그림 한 변), FAR와 FINEST(단계마다 어긋나도 되는 크기 m), SHADE(그림자용 메시 둘), K(그늘을 볼 때의 줄임),
POSES(면이 보일 수 있는 자세들), BAKES(그늘만 보는 자세들)와 stand(뼈의 이름 -> 그 번째 것에서 그늘을 봄), HALF(차의 반 크기와 가운데 높이), NEAR(가까이서 볼 자리), weight, info."""
import importlib
import importlib.util
import json
import math
import multiprocessing as mp
import os
import struct
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
V = {}


def _load(name, *path):
    s = importlib.util.spec_from_file_location(name, os.path.join(HERE, '..', *path))
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    return m


def setup(g):
    """부르는 쪽의 모듈들을 받아 둠."""
    global form, rig, hold, skin, dirt, mesh, bake, an2, far, tool, say, lift
    V.update(FILL=0.62, K=0.6, FINEST=0.0005, GROUND=(2.4, 4.6), HALF=(1.3, 1.5, 3.4), NEAR=[], SHADE=[(0.013, 0.03), (0.045, 0.14)], occluders=lambda: [], clean=lambda P, mt: np.ones(len(P)), weight=lambda it: 1.0, info=lambda m: {}, REFS=[dict()], rolling=())
    V.update(g)
    form, rig, hold, skin, dirt = (sys.modules[n] for n in ('form', 'rig', 'hold', 'skin', 'dirt'))
    import mesh, bake
    sys.modules['wear'] = dirt
    an2 = _load('an2_build', 'an2', 'build.py')
    far = _load('car_far', 'car', 'far.py')
    tool, say, lift = an2.tool, an2.say, an2.lift
    far.setup(tool=tool, skin=skin, rig=rig, MATS=V['MATS'], SIZE=V['SIZE'])
    sys.path.insert(0, form.HERE)            # (위의 것들이 제 폴더를 맨 앞에 넣으므로 다시)
    mesh.eyes, mesh.UNDER = eyes, (-0.42, -0.42)
    an2.SIZE, an2.FILL, an2.At = V['SIZE'], V['FILL'], At


def poses():
    return V['POSES'] + V['BAKES']


def eyes(n, seed=0.0):
    """차를 둘러보는 자리와 보는 곳: 땅에서 언덕 위까지, 바로 곁에서 멀리까지, 그리고 볼거리마다 가까이에서."""
    out = []
    hx, hy, hz = V['HALF']
    for i, d in enumerate(mesh.sphere_dirs(n, seed)):
        q = (i * 0.7548777 + seed) % 1
        e = d * (np.array([hx, hy, hz]) * 1.15 + 0.4 + 9.0 * q * q) + [0, hy, 0]
        e[1] = max(e[1], 0.22 + 0.9 * ((i * 0.5698) % 1))
        out.append((e, np.array([d[0] * hx * 0.7 * ((i * 0.38) % 1), hy * (0.3 + 1.5 * ((i * 0.618) % 1)), d[2] * hz * 0.85])))
    for k, (c, r, d) in enumerate(V['NEAR']):
        d = np.array(d, float) / np.linalg.norm(d)
        for i in range(max(3, n // 20)):
            v = mesh.sphere_dirs(97, seed)[(i * 31 + k * 7) % 97]
            w = d + v * 0.75
            e = np.array(c) + w / np.linalg.norm(w) * r * (0.8 + 0.6 * ((i * 0.618) % 1))
            e[1] = max(e[1], 0.20)
            out.append((e, np.array(c, float) + v * 0.12))
    return out


def gather():
    b = hold.Hold()
    for p in V['PARTS']:
        importlib.import_module(p).build(b)
    for it in b.items:
        assert it['mat'] in V['MATS'], it['mat']
    n = len(b.items)
    for it in V['occluders']():                                        # (가리는 것으로만 쓰고 게임에는 따로 넘기는 것: 궤도)
        it.update(uv=0)
        b.items.append(it)
    return b.items, n


def weight(it):
    w = V['weight'](it)
    return w * 0.80 if np.ptp(it['p'].co, axis=0).max() < 0.05 else w


def visible(g, items, ps, todo, rays):
    """todo인 삼각형 가운데 어느 자세에서든 밖에서 보이는 것의 첫 자세(없으면 -1)."""
    first = np.full(len(g['tri']), -1, np.int8)
    ctx = mp.get_context('fork')
    for k, q in enumerate(ps):
        co = mesh.posed(g, items, q, ps[0])
        for nr, seed in ((24, 0.3), (rays, 1.7)):
            left = np.nonzero(todo & (first < 0))[0]
            if not len(left):
                break
            ch = np.array_split(left, 8)
            with ctx.Pool(4) as pool:
                r = pool.map(mesh._open_job, [(co, g['tri'], c, nr, seed) for c in ch])
            for c, s in zip(ch, r):
                first[c[s]] = k
    return first


# ================================================================ 1. 메시: 삼각형, 보이는 면만
def step_mesh(D):
    MATS = V['MATS']
    items, own = gather()
    g = mesh.triangulate(items)
    say('조각', own, '삼각형', int((g['piece'] < own).sum()))
    k = mesh.orient(items, g)
    if k:
        g = mesh.triangulate(items)
        say('안팎을 바로잡은 조각', k, '남은 것', mesh.orient(items, g))
    ps = V['POSES']
    fr, bk = mesh.looked(g['co'], g['tri'], items, ps, 130, 400)
    say('둘러봄')
    n0 = len(items)
    src = mesh.line(items, g, bk.sum(0))
    old = len(g['tri'])
    if len(items) > n0:
        g = mesh.triangulate(items)
        assert len(g['tri']) == old + len(src)
        fr = np.concatenate([fr, bk[:, src]], 1)
    say('안쪽 면을 덧댄 조각', len(items) - n0, '삼각형', len(src))
    isown = np.ones(len(items), bool)
    isown[own:n0] = False
    todo = isown[g['piece']]
    first = visible(g, items, ps, todo, 72)
    mesh.eyes = lambda n: eyes(n, 0.61)
    fr += mesh.looked(g['co'], g['tri'], items, ps, 130, 420)[0]
    mesh.eyes = eyes
    say('한 번 더 둘러봄')
    few = fr > 0
    late = np.zeros(len(first), bool)
    k = todo & (first < 0)
    w = few.argmax(0)
    seen = k & few.any(0)
    for j in range(len(ps) - 1, -1, -1):                               # (틈으로만 보인 것과 그 이웃)
        v = np.zeros(len(g['co']), bool)
        v[g['tri'][seen & (w == j)]] = True
        a = k & v[g['tri']].any(1)
        first[a] = j
        late |= a
    # 똑같은 바퀴들은 하나에서 보인 것이면 모두에(구르면 다 보임)
    rep, flip, vao = mesh.groups(items)
    wheel = np.array([it['tag'] == 'wheel' for it in items])[g['piece']]
    start = np.concatenate([[0], np.cumsum([len(it['p'].co) for it in items])])
    t = np.nonzero(wheel)[0]
    if len(t):
        loc = np.sort(g['tri'][t] - start[g['piece'][t]][:, None], 1)
        _, inv = np.unique(np.column_stack([rep[g['piece'][t]], loc]), axis=0, return_inverse=True)
        inv = inv.reshape(-1)
        best = np.full(inv.max() + 1, 99)
        np.minimum.at(best, inv, np.where(first[t] >= 0, first[t], 99))
        m = first[t] < 0
        first[t] = np.where(best[inv] < 99, best[inv], -1)
        late[t[m]] = True
    k = first >= 0
    say('보이는 삼각형', int(k.sum()), '틈으로만', int((late & k).sum()), '자세마다', np.bincount(first[k], minlength=len(ps)).tolist())
    pc, tri = g['piece'][k], g['tri'][k]
    uv2, area = skin.lay(items, g['co'], tri, pc)
    # 글씨 조각은 제 그림의 자리를 UV2에, 밑에 비칠 무늬의 자리를 UV에
    tagged = np.array([it.get('uv') is not None for it in items])
    val = np.full((len(g['co']), 2), np.nan)
    for i in np.nonzero(tagged & isown)[0]:
        val[start[i]:start[i + 1]] = items[i]['uv']
    lab = tagged[pc]
    uv2[lab] = val[tri[lab]]
    uvl = np.zeros((len(tri), 3, 2), np.float32)
    ink = np.isin(np.array([it['mat'] for it in items])[pc], ('letters', 'number'))
    if ink.any():
        uvl[ink] = skin.beneath(g['co'], tri, uv2, area, ink)
    bone = np.array([rig.IDX[it['bone']] for it in items])
    at = np.array([V['stand'](n) for n in rig.NAMES]) + len(ps)
    rd, rs = [], []
    for i, it in enumerate(items):
        q = getattr(it['p'], 'turned', None)
        if q and it['tag'] != 'flat':
            assert q[2][-1] + (1 if q[3][-1] else q[0]) == len(it['p'].co), (i, it['mat'])
            rd.append((i, q[0], int(q[1]), len(rs), len(q[2])))
            rs += [(start[i] + a, int(b)) for a, b in zip(q[2], q[3])]
    say('돌려 깎은 조각', len(rd))
    say('무늬를 입는 삼각형', int((area >= 0).sum()), {n: int((area == i).sum()) for n, i in skin.ID.items() if (area == i).any()})
    np.savez(D + '/mesh.npz', co=g['co'], tri=tri, piece=pc, nor=g['nor'][k].astype(np.float32), first=at[bone[pc]].astype(np.int64), start=start, rep=rep, flip=flip, vao=vao | tagged, uv2=np.nan_to_num(uv2).astype(np.float32), uvl=uvl, lab=lab,
             mat=np.array([MATS.index(it['mat']) for it in items])[pc], bone=bone, smooth=np.array([float(it['p'].smooth) for it in items]), near=late[k], flat=np.array([it['tag'] == 'flat' for it in items]), rod=np.array([it['tag'] == 'rod' for it in items]), w=np.array([weight(it) for it in items]),
             full=g['tri'], fullpiece=g['piece'], own=isown, area=area, rd=np.array(rd).reshape(-1, 5), rs=np.array(rs).reshape(-1, 2))


# ================================================================ 2와 3. 펼치기, 굽기 (AN-2의 것)
class At:
    """자세마다의 모든 점과, 점을 그 자세로 옮기는 일."""

    def __init__(s, m):
        s.m, s.ps = m, poses()
        st = m['start']
        s.items = [dict(p=type('P', (), dict(co=m['co'][st[i]:st[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
        s.cos = [mesh.posed(dict(co=m['co']), s.items, o, None) for o in s.ps]

    def move(s, P, N, bone, pose):
        return an2_move(s, P, N, bone, pose)

    def ao(s, P, N, bone, pose, key, rays, tri=None):
        P, N = s.move(P, N, bone, pose)
        k = V['K']
        return bake.ao([c * k for c in s.cos], s.m['full'][~s.m['flat'][s.m['fullpiece']]] if tri is None else tri, pose, P * k, N, key, rays)


def an2_move(s, P, N, bone, pose):
    P, N = P.copy(), N.copy()
    for j in range(len(s.ps)):
        for b in np.unique(bone[pose == j]):
            k = (pose == j) & (bone == b)
            M = s.ps[j][rig.NAMES[b]]
            P[k], N[k] = P[k] @ M[:3, :3].T + M[:3, 3], N[k] @ M[:3, :3].T
    return P, N


def step_uv(D):
    an2.step_uv(D)


def step_bake(D):
    an2.step_bake(D)


def step_ground(D):
    """차가 땅에 드리우는 그늘. 가장자리로 갈수록 그늘이 없는 곳(1)으로 이어지게."""
    m = dict(np.load(D + '/mesh.npz'))
    at = At(m)
    G = V['GROUND']
    h = 208
    w = int(round(h * G[0] / G[1] / 16)) * 16
    z, x = np.meshgrid((np.arange(h) + 0.5) / h * 2 * G[1] - G[1], (np.arange(w) + 0.5) / w * 2 * G[0] - G[0], indexing='ij')
    P = np.stack([x, np.full_like(x, 0.004), z], -1).reshape(-1, 3)
    rng = np.random.default_rng(6)
    n = len(V['POSES'])                                                # (그늘만 보는 자세의 첫째: 온전히 서 있는 차)
    a = at.ao(P, np.tile([0.0, 1.0, 0.0], (len(P), 1)), np.zeros(len(P), int), np.full(len(P), n), rng.random((len(P), 2)), 256)[:, 0].reshape(h, w)
    e = np.minimum(G[0] - np.abs(x), G[1] - np.abs(z))
    a = np.minimum(a / np.percentile(a[e < 0.1], 60), 1)
    a = 1 - (1 - a) * np.clip(e / 0.8, 0, 1) ** 1.5
    np.save(D + '/ground.npy', a.astype(np.float32))
    say('땅에 드리우는 그늘', a.min().round(3), a.mean().round(3))


# ================================================================ 4. 때
def step_paint(D):
    """빨강 그늘, 초록 닳은 정도, 파랑 때(0.5 깨끗함, 위로 먼지와 흙, 아래로 기름)."""
    import cv2
    from PIL import Image
    from scipy.ndimage import distance_transform_edt
    SIZE, MATS = V['SIZE'], V['MATS']
    m, q, h = (dict(np.load(D + '/%s.npz' % n)) for n in ('mesh', 'uv', 'half'))
    H = SIZE // 2
    k, P, N, ao, piece = h['k'], h['P'].astype(float), h['N'].astype(float), h['ao'], h['piece']
    one = np.full(len(q['u']), -1)
    one[q['inv'][::-1]] = np.arange(len(q['inv']))[::-1]
    bone, mt = m['bone'][piece], m['mat'][one][h['t']]
    cav = ao[:, 1]
    d, o, w = dirt.dust(P, N, cav, bone), dirt.oil(P, N, cav, bone), dirt.hand(P, N, bone, mt, MATS)
    say('때')
    corner = np.full((len(m['tri']), 3, 2), np.nan)                    # 빗물에 흘러내린 자국: 옆면과 비스듬한 면
    c = q['px'][q['inv']] / 2
    f = m['flip'][m['piece']]
    c[f] = c[f][:, ::-1]
    corner[~m['vao'][m['piece']]] = c[~m['vao'][m['piece']]]
    rng = np.random.default_rng(9)
    still = ~np.isin(bone, [rig.IDX[n] for n in V['rolling']])
    pr = still * (np.abs(N[:, 1]) < 0.75) * (0.05 + 1.5 * (1 - cav)) * (dirt.NZ.rough(P + 41, 2.0) > 0.42)
    s = rng.choice(len(P), min(15000, int((pr > 0).sum())), replace=False, p=pr / pr.sum())
    st = np.stack([cv2.GaussianBlur(x, (0, 0), 0.7) for x in dirt.streaks(m['co'], m['tri'], corner, P[s], N[s], H, 3, 0.004, 1.5, (0, -1.0, 0), 0.40)])
    say('흐른 자국')
    lite, dark = st[0][k], st[1][k]
    d = np.clip(d + 0.24 * lite * (1 - d) - 0.10 * dark, 0, 1) * V['clean'](P, mt)
    o = np.clip(np.maximum(o, 0.40 * dark), 0, 1)
    v = m['vao'][piece]
    b = np.where(v, 0.5, np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1))
    a = np.where(v, 1.0, lift(ao[:, 0], np.zeros(len(P), bool)) * (0.55 + 0.45 * cav))
    w = np.where(v, 0.0, w)
    im = np.zeros((H, H, 3), np.float32)
    im[k] = np.stack([a, w, b], 1)
    ix = distance_transform_edt(~k, return_distances=False, return_indices=True)
    im = im[ix[0], ix[1]]
    big = np.clip(cv2.resize(im, (SIZE, SIZE), interpolation=cv2.INTER_CUBIC), 0, 1)
    h = dict(np.load(D + '/fine.npz'))
    kk = h['k']
    big[..., 1][kk] = np.maximum(big[..., 1][kk], h['e'])
    dist, ix = distance_transform_edt(~kk, return_indices=True)
    big = big[ix[0], ix[1]]
    big[dist > 12] = (0.8, 0.0, 0.5)
    out = (big * 255 + 0.5).astype(np.uint8)
    np.save(D + '/paint.npy', out)
    say('그림', out.shape, '평균', (out.reshape(-1, 3).mean(0) / 255).round(3))


# ================================================================ 5. 게임 메시
def step_pack(D):
    SIZE, MATS, FAR = V['SIZE'], V['MATS'], V['FAR']
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    co, tri, piece, nor = m['co'], m['tri'], m['piece'], m['nor']
    c = q['px'][q['inv']] / SIZE
    f = m['flip'][piece]
    c[f] = c[f][:, ::-1]
    uv, uv2 = np.where(m['lab'][:, None, None], m['uvl'], c), m['uv2']
    M10 = np.array(form.MAP) * form.CELL
    key = np.column_stack([tri.reshape(-1), np.round(nor.reshape(-1, 3) * 500).astype(np.int64), np.round(uv.reshape(-1, 2) * SIZE * 32).astype(np.int64), np.round(uv2.reshape(-1, 2) * 40000).astype(np.int64), np.repeat(m['mat'], 3)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp, vm = tri.reshape(-1)[at], np.repeat(piece, 3)[at], np.repeat(m['mat'], 3)[at]
    P, N, U, U2 = co[vi].copy(), nor.reshape(-1, 3)[at].astype(float), uv.reshape(-1, 2)[at], uv2.reshape(-1, 2)[at].astype(float)
    N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]
    say('점', len(P), '삼각형', len(idx) // 3)
    col = np.tile(np.array([1.0, 0.5, 0.0, 0.5]), (len(P), 1))
    own = m['vao'][vp]
    pose = np.full(len(P), 99)
    np.minimum.at(pose, idx, np.repeat(m['first'], 3))
    bn = m['bone'][vp]
    rng = np.random.default_rng(2)
    a = At(m).ao(P[own], N[own], bn[own], pose[own], rng.random((int(own.sum()), 2)), 48)
    a = np.where(np.repeat(m['lab'], 3)[at][own, None], np.maximum(a, 0.5), a)
    d, o, w = dirt.dust(P[own], N[own], a[:, 1], bn[own]) * V['clean'](P[own], vm[own]), dirt.oil(P[own], N[own], a[:, 1], bn[own]), dirt.hand(P[own], N[own], bn[own], vm[own], MATS)
    col[own, 0] = lift(a[:, 0], np.zeros(int(own.sum()), bool)) * (0.55 + 0.45 * a[:, 1])
    col[own, 1] = np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1)
    col[own, 2] = w
    rnd = rng.random(len(m['start']))                                  # (조각마다 조금씩 다른 밝기: 모든 단계가 같은 것을 씀)
    col[:, 3] = rnd[vp]
    say('점마다의 그늘', int(own.sum()))
    code = (bn + 64 * vm).astype(np.float32)
    R = P.astype(np.float32)
    A = np.column_stack([N, U, U2 * M10, col[:, :3]]).astype(np.float32)
    wt = [0.006] * 3 + [2.4] * 2 + [0.30] * 2 + [0.004] * 3
    flat = [0.60] * 3 + wt[3:]                                         # (줄일 때는 법선을 무겁게)
    l0 = tool.slim(idx, R, A, wt, V['FINEST'], rims=True)
    say('0단계', len(l0) // 3)
    lods = []
    size = np.array([np.ptp(co[m['start'][i]:m['start'][i + 1]], axis=0).max() for i in range(len(m['start']) - 1)])
    k = np.repeat(m['flat'][vp][l0.reshape(-1, 3)].all(1), 3)
    lods.append(np.concatenate([tool.slim(l0[~k], R, A, flat, FAR[0]), l0[k]]))
    fr = far.Far(D, m, uv, col[:, :3][idx].reshape(-1, 3, 3))
    lods.append(tool.slim(l0[np.repeat(~(size[vp] < FAR[1])[l0.reshape(-1, 3)].any(1) & ~fr.round[vp][l0.reshape(-1, 3)].any(1), 3)], R, A, flat, FAR[1]))
    for e in FAR[1:]:                                                  # (둘째 단계에는 둥근 것만 새로)
        q = fr.make(e, 1.0 if e == FAR[1] else 1.8, rnd, e == FAR[1])
        new = q[6] + len(P)
        if e == FAR[1]:
            lods[1] = np.concatenate([lods[1], new.astype(np.uint32)])
        else:
            lods.append(new)
        P, N, U, U2, col, code = (np.concatenate([a_, b_]) for a_, b_ in zip((P, N, U, U2, col, code), q[:6]))
    for e, x in zip(FAR, lods):
        say('어긋남 %.0f mm' % (e * 1000), len(x) // 3)
    casts = []
    for e, small in V['SHADE']:
        keep = ~m['flat'][piece] & (size[piece] > small)
        thin = lambda k_, e_: tool.slim(tri[k_].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], e_)
        sh = thin(keep, e)
        sa, si = np.unique(sh, return_inverse=True)
        vb = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))[sa]
        SP, sc, si = co[sa], m['bone'][vb].astype(np.float32), si.reshape(-1).astype(np.uint32)
        if 'belts' in V:                                               # (그림자용 궤도: 길을 따라 두른 띠)
            bc, bt = V['belts']()
            SP, sc, si = np.vstack([SP, bc]), np.concatenate([sc, np.zeros(len(bc), np.float32)]), np.concatenate([si, bt.reshape(-1).astype(np.uint32) + len(sa)])
        casts.append((SP, sc, tool.order(si, len(SP))))
    body, n = far.packed(P, N, U, U2, col, code, l0, lods, FAR)
    say('게임 점', n, '그림자 삼각형', [len(q[2]) // 3 for q in casts], '점', [len(q[0]) for q in casts])
    its = At(m).items
    lo, hi = co.min(0), co.max(0)
    for o in V['POSES']:
        for i in range(0, len(its), 5):
            if m['own'][i]:
                p = rig.world(its[i]['p'].co, its[i]['bone'], o)
                if np.abs(p).max() < 30:
                    lo, hi = np.minimum(lo, p.min(0)), np.maximum(hi, p.max(0))
    lo, hi = np.minimum(lo, 0) - 0.05, hi + 0.05
    mt_ = np.zeros(len(m['start']) - 1, int)
    mt_[piece] = m['mat']
    row = lambda M: [float(x) for x in np.asarray(M)[:3].reshape(-1)]
    v = lambda p: [float(x) for x in p]
    lamp = {}
    for i in np.nonzero(m['own'])[0]:                                  # 등마다의 가운데
        k = MATS[mt_[i]]
        if k in ('headlamp', 'taillamp'):
            c_ = co[m['start'][i]:m['start'][i + 1]]
            lamp.setdefault(k + ('_l' if c_[:, 0].mean() > 0 else '_r'), []).append(((c_.min(0) + c_.max(0)) / 2, np.ptp(c_, axis=0).max()))
    lamp = {k: v(max(q, key=lambda y: y[1])[0]) for k, q in lamp.items()}
    cen = {n: v((co[c_].min(0) + co[c_].max(0)) / 2) for n in rig.NAMES for c_ in [np.isin(np.repeat(np.arange(len(its)), np.diff(m['start'])), np.nonzero((m['bone'] == rig.IDX[n]) & m['own'])[0])] if c_.any()}
    info = dict(lamp=lamp, ground=[2 * V['GROUND'][0], 2 * V['GROUND'][1]], names=rig.NAMES, mats=MATS, axes=[v(rig.AX[n][0]) + v(rig.AX[n][1]) if n in rig.AX else [0.0] * 6 for n in rig.NAMES], box=[v(lo), v(hi)], middle=[cen.get(n, [0.0, 0.0, 0.0]) for n in rig.NAMES],
                more=V['info'](m), ref=[dict(at=json.loads(json.dumps(r)), rows=sum((row(rig.pose(**r)[n]) for n in rig.NAMES), [])) for r in V['REFS']])
    js = json.dumps(info).encode()
    with open(D + '/car.bin', 'wb') as fo:
        fo.write(b'CAR1' + struct.pack('<I', len(js)) + js + body)
        for SP, sc, si in casts:
            fo.write(struct.pack('<II', len(SP), len(si)) + SP.astype('<f4').tobytes() + sc.astype('<f4').tobytes() + far.turned(si))
    say('파일', os.path.getsize(D + '/car.bin') / 1e6, 'MB')


STEPS = ['mesh', 'uv', 'bake', 'ground', 'paint', 'pack']


def run(g, argv=None):
    setup(g)
    a = sys.argv[1:] if argv is None else argv
    os.makedirs(a[0], exist_ok=True)
    for s in a[1:] or STEPS:
        globals()['step_' + s](a[0])
        say(s, '끝')
