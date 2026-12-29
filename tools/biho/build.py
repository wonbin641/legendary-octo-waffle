"""비호 복합 한 대를 게임 메시로 만듭니다: 보이지 않는 면 걷기, 펼친 그림(UV)과 위장 무늬 지도의 자리(UV2), 그늘 굽기, 때, 멀리서 쓸 단계, 궤도의 마디.

python build.py <일터> [mesh|uv|bake|roof|paint|link|pack ...]   (일터에 중간 결과를 두고 단계마다 이어 감. 아무것도 안 적으면 모두)
펼치기와 굽기는 AN-2의 것(../an2/build.py)을 그대로 쓰고, 여기서는 자세와 보는 자리, 재질의 차례, 때, 게임으로 넘기는 표를 정합니다.

움직이는 것의 그늘: 차체는 포탑이 없는 채로 굽고 포탑이 드리우는 그늘은 따로 한 장(지도의 네째 칸)에 구워 게임의 셰이더가 포탑을 따라 돌려 덧입힙니다.
구르는 것(바퀴, 톱니바퀴, 유동륜, 받침 바퀴)은 저마다 혼자 있는 채로 굽고, 치마 밑의 어둠은 셰이더가 높이로 더합니다."""
import importlib.util
import json
import math
import multiprocessing as mp
import os
import struct
import sys
import numpy as np
import form
import rig                                   # (발칸과 AN-2의 것보다 먼저: 뒤에 부르는 mesh와 bake가 이것을 씀)
import hold
import dirt
import skin
import marks
import track
import turret
import mesh
import bake

sys.modules['wear'] = dirt
_s = importlib.util.spec_from_file_location('an2_build', os.path.join(form.HERE, '..', 'an2', 'build.py'))
an2 = importlib.util.module_from_spec(_s)
_s.loader.exec_module(an2)
sys.path.insert(0, form.HERE)                # (위의 것들이 제 폴더를 맨 앞에 넣으므로 다시)
tool, say, lift = an2.tool, an2.say, an2.lift

SIZE = 4096
PARTS = ('hull', 'gear', 'deck', 'tail', 'turret', 'guns', 'radar', 'marks')
MATS = ['skin', 'grip', 'grip2', 'fit', 'low', 'belly', 'under', 'weld', 'wheel_g', 'wheel_b', 'brown', 'tooth', 'red', 'white', 'can', 'sign', 'panel', 'crate', 'lampin', 'black', 'gun', 'boot', 'antenna',
        'steel', 'steel_dark', 'pin', 'link', 'guide', 'exhaust', 'tyre', 'pad', 'skirt', 'cable', 'tarp', 'strap', 'mesh', 'headlamp', 'amber', 'lampred', 'taillamp', 'lens', 'mirror', 'periscope', 'pane_blue', 'pane_grey', 'dark', 'gap',
        'letters', 'number', 'label']
FAR = (0.002, 0.010, 0.018, 0.040, 0.100, 0.240)    # 멀리서 쓸 단계마다 어긋나도 되는 크기(m). 셋째부터는 새로 지음(Far)
FINEST = 0.0005
SHADE = [(0.013, 0.03), (0.045, 0.14)]       # 그림자만 만드는 가벼운 메시와 낮음의 것: 어긋남, 이보다 작은 조각은 뺌(m)
def clean(P, mt):
    """고무 치마와 흙받이의 고무에는 흙이 덜 앉음(그림의 것은 거의 검고, 아랫단만 누렇게 바램)."""
    y = P[:, 1]
    return np.where(mt == MATS.index('skirt'), np.interp(y, [0.890, 0.935, 1.02, 1.15], [1.05, 0.72, 0.30, 0.16]), 1.0)
FARL = (0.0012, 0.0040, 0.0120, 0.0300)      # 궤도의 마디
SPAN = 7.2                                   # 포탑이 드리우는 그늘을 담은 네모의 한 변(m), 포탑 축이 가운데
K = 0.6                                      # 그늘을 볼 때의 줄임(2.5 m까지의 것이 가림)
TURRET = ('tur', 'guns', 'bar_l', 'bar_r', 'pods', 'radar', 'look', 'whip_l', 'whip_r')
ROLLING = [n for n in rig.NAMES if n.startswith(('wheel', 'spr', 'idl', 'rol'))]
BARE, APART = 4, 5                           # 그늘만 볼 때의 자세: 포탑을 들어낸 것, 구르는 것을 하나씩 떼어 놓은 것


def poses():
    """면이 보일 수 있는 자세 넷, 그리고 그늘만 보는 자세 둘."""
    o = [rig.pose(), rig.pose(90, 47, 47, 60, 90, roll=(0.21, 0.66)), rig.pose(-120, -5, -5, 150, -120, (0.06, 0.03), (0.42, 0.93)), rig.pose(180, 24, 24, 240, 180, roll=(0.63, 1.23))]
    rest = o[0]
    o.append({n: rig.move((0, 60.0, 0)) @ rest[n] if n in TURRET else rest[n] for n in rig.NAMES})
    o.append({n: rig.move((30.0 + 6.0 * ROLLING.index(n), 40.0, 0)) @ rest[n] if n in ROLLING else rest[n] for n in rig.NAMES})
    return o


# ================================================================ 둘러보는 자리
NEAR = [((1.3, 1.45, 3.1), 1.2, (0.5, 0.2, 1)), ((-1.3, 1.45, 3.1), 1.2, (-0.5, 0.2, 1)), ((0, 1.2, 3.1), 1.3, (0, 0.3, 1)), ((1.0, 2.0, 1.1), 1.2, (0.5, 1, 0.6)), ((-1.2, 1.95, 1.4), 1.1, (-0.6, 1, 0.5)), ((0, 1.95, 1.3), 1.2, (0, 1, 0.8)),
        ((1.6, 0.6, 1.8), 1.4, (1, 0.05, 0.3)), ((1.6, 0.6, 0.0), 1.4, (1, 0.05, 0)), ((1.6, 0.6, -1.9), 1.4, (1, 0.05, -0.3)), ((-1.6, 0.6, 1.0), 1.4, (-1, 0.05, 0.2)), ((-1.6, 0.6, -1.4), 1.4, (-1, 0.05, -0.2)), ((1.4, 0.75, 2.7), 1.0, (0.8, 0.1, 0.8)), ((1.4, 0.75, -2.9), 1.0, (0.8, 0.1, -0.8)),
        ((0, 1.2, -3.35), 1.3, (0, 0.2, -1)), ((0.9, 1.2, -3.35), 1.0, (0.3, 0.2, -1)), ((-0.9, 1.2, -3.35), 1.0, (-0.3, 0.2, -1)), ((0.9, 1.95, -2.6), 1.2, (0.5, 1, -0.7)), ((-0.9, 1.95, -2.6), 1.2, (-0.5, 1, -0.7)),
        ((0, 2.75, 0.3), 1.1, (0.2, 0.9, 0.8)), ((-0.33, 2.9, -0.8), 1.0, (-0.6, 0.6, 0.5)), ((0.3, 2.8, -0.9), 1.0, (0.7, 0.8, 0)), ((0, 2.45, 0.9), 1.0, (0, 0.3, 1)), ((0.9, 2.45, 0.0), 1.2, (1, 0.3, 0.8)), ((-0.9, 2.45, 0.0), 1.2, (-1, 0.3, 0.8)), ((1.4, 2.5, -1.6), 1.2, (1, 0.3, 0.2)), ((-1.4, 2.5, -1.6), 1.2, (-1, 0.3, 0.2)),
        ((0.8, 2.1, -1.9), 1.0, (0.7, 0.3, -0.8)), ((-0.8, 2.1, -1.9), 1.0, (-0.7, 0.3, -0.8)), ((0, 2.5, -2.4), 1.2, (0.2, 0.3, -1)), ((0, 3.2, -2.1), 1.1, (0.7, 0.2, 0.4)), ((0, 3.2, -2.3), 1.1, (-0.6, 0.2, -0.8)), ((0, 3.85, -2.2), 1.4, (0, 0.2, 1)), ((0, 3.85, -2.2), 1.4, (0.3, 0.3, -1))]


def eyes(n, seed=0.0):
    """차를 둘러보는 자리와 보는 곳: 땅에서 언덕 위까지, 바로 곁에서 멀리까지, 그리고 볼거리마다 가까이에서."""
    out = []
    D = mesh.sphere_dirs(n, seed)
    for i, d in enumerate(D):
        q = (i * 0.7548777 + seed) % 1
        e = d * (np.array([2.0, 2.4, 3.9]) + 0.4 + 9.0 * q * q) + [0, 1.9, 0]
        e[1] = max(e[1], 0.22 + 0.9 * ((i * 0.5698) % 1))
        out.append((e, np.array([d[0] * 1.2 * ((i * 0.38) % 1), 0.9 + 2.2 * ((i * 0.618) % 1), d[2] * 2.8])))
    for k, (c, r, d) in enumerate(NEAR):
        d = np.array(d, float) / np.linalg.norm(d)
        for i in range(max(3, n // 20)):
            v = mesh.sphere_dirs(97, seed)[(i * 31 + k * 7) % 97]
            w = d + v * 0.75
            e = np.array(c) + w / np.linalg.norm(w) * r * (0.8 + 0.6 * ((i * 0.618) % 1))
            e[1] = max(e[1], 0.20)
            out.append((e, np.array(c, float) + v * 0.12))
    return out


mesh.eyes, mesh.UNDER = eyes, (-0.42, -0.42)


def gather():
    b = hold.Hold()
    for p in PARTS:
        importlib.import_module(p).build(b)
    for it in b.items:
        assert it['mat'] in MATS, it['mat']
    n = len(b.items)
    for it in track.laid():                                            # (궤도: 가리는 것으로만 쓰고, 게임에는 마디 하나를 따로 넘김)
        it.update(bone='hull', uv=0)
        b.items.append(it)
    return b.items, n


def weight(it):
    """조각마다 그림을 얼마나 촘촘히(1이 보통)."""
    w = {'belly': 0.35, 'under': 0.40, 'dark': 0.35, 'low': 0.86, 'skirt': 0.75, 'tyre': 0.75, 'gap': 0.35, 'weld': 0.60, 'mesh': 0.50, 'can': 0.8}.get(it['mat'], 1.0)
    if it['bone'] in TURRET:
        w *= 1.10
    if np.ptp(it['p'].co, axis=0).max() < 0.05:
        w *= 0.80
    return w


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
    items, own = gather()
    g = mesh.triangulate(items)
    say('조각', own, '삼각형', int((g['piece'] < own).sum()), '궤도', int((g['piece'] >= own).sum()))
    k = mesh.orient(items, g)
    if k:
        g = mesh.triangulate(items)
        say('안팎을 바로잡은 조각', k, '남은 것', mesh.orient(items, g))
    ps = poses()[:4]
    fr, bk = mesh.looked(g['co'], g['tri'], items, ps, 150, 400)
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
    first = visible(g, items, ps, todo, 80)
    mesh.eyes = lambda n: eyes(n, 0.61)
    fr[:2] += mesh.looked(g['co'], g['tri'], items, ps[:2], 200, 420)[0]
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
    loc = np.sort(g['tri'][t] - start[g['piece'][t]][:, None], 1)
    _, inv = np.unique(np.column_stack([rep[g['piece'][t]], loc]), axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    best = np.full(inv.max() + 1, 99)
    np.minimum.at(best, inv, np.where(first[t] >= 0, first[t], 99))
    m = first[t] < 0
    first[t] = np.where(best[inv] < 99, best[inv], -1)
    late[t[m]] = True
    k = first >= 0
    say('보이는 삼각형', int(k.sum()), '틈으로만', int((late & k).sum()), '자세마다', np.bincount(first[k], minlength=4).tolist())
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
    ink = np.isin(np.array([it['mat'] for it in items])[pc], ('letters', 'number'))      # (칠한 글씨. 표지는 밑이 비치지 않음)
    uvl[ink] = skin.beneath(g['co'], tri, uv2, area, ink)
    bone = np.array([rig.IDX[it['bone']] for it in items])
    pose = first[k].astype(np.int64)
    name = np.array([it['bone'] for it in items])[pc]
    pose[~np.isin(name, TURRET)] = BARE
    pose[np.isin(name, ROLLING)] = APART
    rd, rs = [], []
    for i, it in enumerate(items):
        q = getattr(it['p'], 'turned', None)
        if q and it['tag'] != 'flat':
            assert q[2][-1] + (1 if q[3][-1] else q[0]) == len(it['p'].co), (i, it['mat'])
            rd.append((i, q[0], int(q[1]), len(rs), len(q[2])))
            rs += [(start[i] + a, int(b)) for a, b in zip(q[2], q[3])]
    say('돌려 깎은 조각', len(rd))
    say('무늬를 입는 삼각형', int((area >= 0).sum()), {n: int((area == i).sum()) for n, i in skin.ID.items() if (area == i).any()})
    np.savez(D + '/mesh.npz', co=g['co'], tri=tri, piece=pc, nor=g['nor'][k].astype(np.float32), first=pose, start=start, rep=rep, flip=flip, vao=vao | tagged, uv2=np.nan_to_num(uv2).astype(np.float32), uvl=uvl, lab=lab,
             mat=np.array([MATS.index(it['mat']) for it in items])[pc], bone=bone, smooth=np.array([float(it['p'].smooth) for it in items]), near=late[k], flat=np.array([it['tag'] == 'flat' for it in items]), rod=np.array([it['tag'] == 'rod' for it in items]), w=np.array([weight(it) for it in items]),
             full=g['tri'], fullpiece=g['piece'], own=isown, area=area, rd=np.array(rd), rs=np.array(rs))


# ================================================================ 2와 3. 펼치기, 굽기 (AN-2의 것)
class At:
    """자세마다의 모든 점과, 점을 그 자세로 옮기는 일."""

    def __init__(s, m):
        s.m, s.ps = m, poses()
        st = m['start']
        s.items = [dict(p=type('P', (), dict(co=m['co'][st[i]:st[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
        s.cos = [mesh.posed(dict(co=m['co']), s.items, o, None) for o in s.ps]

    move = an2.At.move

    def ao(s, P, N, bone, pose, key, rays, tri=None):
        P, N = s.move(P, N, bone, pose)
        return bake.ao([c * K for c in s.cos], s.m['full'][~s.m['flat'][s.m['fullpiece']]] if tri is None else tri, pose, P * K, N, key, rays)


an2.SIZE, an2.FILL, an2.At = SIZE, 0.62, At
step_uv = an2.step_uv


step_bake = an2.step_bake
GROUND = (3.2, 5.2)                          # 땅에 드리운 그늘을 담은 네모의 반(x, z)


def step_roof(D):
    # 포탑이 갑판에 드리우는 그늘: 갑판 높이의 판에서 위를 본 것(포탑과 그에 딸린 것만 가림)
    m = dict(np.load(D + '/mesh.npz'))
    at = At(m)
    n = 192
    q = (np.arange(n) + 0.5) / n * SPAN - SPAN / 2
    z, x = np.meshgrid(q, q)                                           # (가로가 z, 세로가 x)
    P = np.stack([x, np.full_like(x, form.DECK + 0.010), z + form.TZ], -1).reshape(-1, 3)
    N = np.tile([0.0, 1.0, 0.0], (len(P), 1))
    rng = np.random.default_rng(6)
    t = np.isin(m['bone'][m['fullpiece']], [rig.IDX[k] for k in TURRET]) & ~m['flat'][m['fullpiece']]
    a = at.ao(P, N, np.zeros(len(P), int), np.zeros(len(P), int), rng.random((len(P), 2)), 256, m['full'][t])[:, 0].reshape(n, n)
    np.save(D + '/roof.npy', a.astype(np.float32))
    say('포탑이 드리우는 그늘', a.min().round(3), a.mean().round(3))
    # 차가 땅에 드리우는 그늘: 바퀴와 궤도까지 모두 가림. 가장자리로 갈수록 그늘이 없는 곳(1)으로 이어지게
    h, w = 208, 128
    z, x = np.meshgrid((np.arange(h) + 0.5) / h * 2 * GROUND[1] - GROUND[1], (np.arange(w) + 0.5) / w * 2 * GROUND[0] - GROUND[0], indexing='ij')
    P = np.stack([x, np.full_like(x, 0.004), z], -1).reshape(-1, 3)
    a = at.ao(P, np.tile([0.0, 1.0, 0.0], (len(P), 1)), np.zeros(len(P), int), np.zeros(len(P), int), rng.random((len(P), 2)), 256)[:, 0].reshape(h, w)
    e = np.minimum(GROUND[0] - np.abs(x), GROUND[1] - np.abs(z))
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
    m, q, h = (dict(np.load(D + '/%s.npz' % n)) for n in ('mesh', 'uv', 'half'))
    H = SIZE // 2
    k, P, N, ao, piece = h['k'], h['P'].astype(float), h['N'].astype(float), h['ao'], h['piece']
    one = np.full(len(q['u']), -1)
    one[q['inv'][::-1]] = np.arange(len(q['inv']))[::-1]
    bone, mt = m['bone'][piece], m['mat'][one][h['t']]
    cav = ao[:, 1]
    d, o, w = dirt.dust(P, N, cav, bone), dirt.oil(P, N, cav, bone), dirt.hand(P, N, bone, mt, MATS)
    say('때')
    # 빗물에 흘러내린 자국: 옆면과 비스듬한 면
    corner = np.full((len(m['tri']), 3, 2), np.nan)
    c = q['px'][q['inv']] / 2
    f = m['flip'][m['piece']]
    c[f] = c[f][:, ::-1]
    corner[~m['vao'][m['piece']]] = c[~m['vao'][m['piece']]]
    rng = np.random.default_rng(9)
    still = ~np.isin(bone, [rig.IDX[n] for n in ROLLING])
    pr = still * (np.abs(N[:, 1]) < 0.75) * (0.05 + 1.5 * (1 - cav)) * (dirt.NZ.rough(P + 41, 2.0) > 0.42)
    s = rng.choice(len(P), 15000, replace=False, p=pr / pr.sum())
    st = np.stack([cv2.GaussianBlur(x, (0, 0), 0.7) for x in dirt.streaks(m['co'], m['tri'], corner, P[s], N[s], H, 3, 0.004, 1.5, (0, -1.0, 0), 0.40)])
    say('흐른 자국')
    lite, dark = st[0][k], st[1][k]
    d = np.clip(d + 0.24 * lite * (1 - d) - 0.10 * dark, 0, 1) * clean(P, mt)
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
    Image.fromarray(out).save(D + '/paint.png', compress_level=1)
    say('그림', out.shape, '평균', (out.reshape(-1, 3).mean(0) / 255).round(3))


# ================================================================ 5. 게임 메시
def belts():
    """그림자용 궤도: 길을 따라 두른 납작한 띠 둘(점, 삼각형)."""
    n = 96
    s = np.arange(n) * track.LEN / n
    c = track.at(track.PATH, track.LEN, s)
    d = np.roll(c, -1, 0) - np.roll(c, 1, 0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    o = np.stack([d[:, 1], -d[:, 0]], 1)                               # (안쪽: 바퀴 쪽)
    co, tri = [], []
    for side in (1, -1):
        for h, x in ((-track.UNDER_, -0.20), (-track.UNDER_, 0.20), (track.OVER, 0.20), (track.OVER, -0.20)):
            p = c + o * h
            co.append(np.column_stack([np.full(n, side * form.TX + x), p[:, 1], p[:, 0]]))
        b0 = (0 if side > 0 else 4) * n
        for j in range(4):
            a, e = b0 + j * n, b0 + (j + 1) % 4 * n
            for i in range(n):
                k = (i + 1) % n
                tri += [(a + i, a + k, e + k), (a + i, e + k, e + i)]
    co, tri = np.vstack(co), np.array(tri)
    v = np.einsum('nc,nc->n', co[tri[:, 0]], np.cross(co[tri[:, 1]], co[tri[:, 2]])).sum()
    return co, tri if v > 0 else tri[:, ::-1]


def tangents(N):
    T = np.cross(N, np.where(np.abs(N[:, 1:2]) < 0.9, [[0.0, 1, 0]], [[1.0, 0, 0]]))
    T /= np.linalg.norm(T, axis=1)[:, None]
    return np.column_stack([T, np.ones(len(T))])


def creased(co, tri, deg=36.0):
    """모서리마다의 법선: 같은 점을 쓰는 면 가운데 deg보다 덜 꺾인 것끼리 고르게."""
    n = np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]])
    u = n / np.maximum(np.linalg.norm(n, axis=1), 1e-20)[:, None]
    v = tri.reshape(-1)
    o = np.argsort(v, kind='stable')
    f = o // 3
    cut = np.concatenate([[0], np.nonzero(np.diff(v[o]))[0] + 1, [len(o)]])
    out, c = np.empty((len(v), 3)), math.cos(math.radians(deg))
    for a, e in zip(cut[:-1], cut[1:]):
        q = f[a:e]
        out[o[a:e]] = (u[q] @ u[q].T > c) @ n[q]
    return (out / np.maximum(np.linalg.norm(out, axis=1), 1e-20)[:, None]).reshape(-1, 3, 3), u


class Far:
    """멀리서 쓸 단계를 새로 짓는 일. 펼친 그림의 이음매와 꺾인 모서리에 매인 채로는 잘 줄지 않으므로(한 대에 4만 넘게 남음), 자리만으로 줄인 뒤
    법선과 무늬의 자리를 다시 정하고, 그늘과 때는 둘레의 것을 고르게 섞어 점에 적음(펼친 그림은 쓰지 않음). 돌려 깎은 것(바퀴, 축, 관)은
    둘레를 고르게 나눠 다시 지음(rings): 둥근 것은 둥글게 줄어야 함."""

    def __init__(s, D, m, uv, wt):
        from scipy.spatial import cKDTree
        s.m, s.size = m, np.array([np.ptp(m['co'][m['start'][i]:m['start'][i + 1]], axis=0).max() for i in range(len(m['start']) - 1)])
        s.clean = uv[m['vao'][m['piece']] & ~m['lab']][0, 0]
        im = np.load(D + '/paint.npy')
        P = m['co'][m['tri']]
        A = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1)
        k = ~m['flat'][m['piece']]
        rng = np.random.default_rng(12)
        t = rng.choice(len(A), 500000, p=np.sqrt(A) * k / (np.sqrt(A) * k).sum())
        w = rng.dirichlet((1, 1, 1), len(t))
        s.P, s.W = np.einsum('tc,tcx->tx', w, P[t]), np.sqrt(A[t])
        n = np.cross(P[t, 1] - P[t, 0], P[t, 2] - P[t, 0])
        s.N, s.pc = n / np.maximum(np.linalg.norm(n, axis=1), 1e-20)[:, None], m['piece'][t]
        c = np.einsum('tc,tcx->tx', w, uv[t]) * SIZE
        a = im[np.clip(c[:, 1].astype(int), 0, SIZE - 1), np.clip(c[:, 0].astype(int), 0, SIZE - 1)] / 255.0
        v = m['vao'][m['piece'][t]]
        col = np.einsum('tc,tcx->tx', w, wt[t])                         # (제 그림이 없는 조각은 점에 적힌 것: 그늘, 때, 닳음)
        s.V = np.where(v[:, None], col[:, :3], np.stack([a[:, 0], a[:, 2], a[:, 1]], 1))
        s.tree = cKDTree(s.P)

        # 조각마다의 무늬 면(하나뿐이면 그것, 여럿이면 -1: 그때는 보는 쪽으로 고름)
        n = len(m['start']) - 1
        lo, hi = np.full(n, 99), np.full(n, -1)
        np.minimum.at(lo, m['piece'], m['area'])
        np.maximum.at(hi, m['piece'], m['area'])
        s.area = np.where(lo == hi, lo, -1)
        s.round = np.zeros(n, bool)
        s.round[m['rd'][:, 0]] = True

    def rings(s, e, i, n, close, rs):
        """돌려 깎은 조각 하나를 성기게: 둘레를 고르게 나누고 단면의 점을 줄임. -> 점의 번호(t, 3), 법선(t, 3, 3), 면의 법선(t, 3).
        (모서리를 하나씩 줄이는 법으로는 둥근 것이 울퉁불퉁해짐. 법선은 둥근 것의 제 것을 씀)"""
        m, co = s.m, s.m['co']
        st, pole = rs[:, 0], rs[:, 1] > 0
        M = len(st)
        R = [co[a:a + (1 if p else n)] for a, p in zip(st, pole)]
        c = np.array([q.mean(0) for q in R])
        w = np.cross(R[int(np.argmin(pole))][0] - c[int(np.argmin(pole))], R[int(np.argmin(pole))][n // 4] - c[int(np.argmin(pole))])
        w /= np.linalg.norm(w)
        r = np.array([np.linalg.norm(q - a, axis=1).mean() for q, a in zip(R, c)])
        h = (c - c[0]) @ w
        t = m['tri'][m['piece'] == i]
        k = np.searchsorted(st, t, side='right') - 1
        lo, hi = k.min(1), k.max(1)
        pair = np.where((lo == 0) & (hi == M - 1) & (M > 2), M - 1, lo)          # (닫힌 단면의 마지막과 처음 사이)
        seen = np.bincount(pair[lo != hi], minlength=M) > 0
        if not seen.any():
            return None
        # 단면의 이어진 토막마다
        q, runs = [j for j in range(M) if seen[j]], []
        for j in q:
            if runs and runs[-1][-1] == j:
                runs[-1].append((j + 1) % M)
            else:
                runs.append([j, (j + 1) % M])
        if close and len(runs) > 1 and runs[-1][-1] == runs[0][0]:
            runs[0] = runs.pop() + runs[0][1:]
        F = np.cross(co[t[:, 1]] - co[t[:, 0]], co[t[:, 2]] - co[t[:, 0]])
        C = co[t].mean(1)
        out = []
        for run in runs:
            p = np.column_stack([r[run], h[run]])
            if np.linalg.norm(np.diff(p, axis=0), axis=1).sum() < e:
                continue
            keep = {0, len(run) - 1}
            if run[0] == run[-1]:
                keep.add(int(np.argmax(np.linalg.norm(p - p[0], axis=1))))
            todo = list(zip(sorted(keep)[:-1], sorted(keep)[1:]))
            while todo:                                                # (더글러스-포이커)
                a, b = todo.pop()
                if b - a < 2:
                    continue
                d = p[b] - p[a]
                l = np.linalg.norm(d)
                f = np.abs(np.cross(d, p[a + 1:b] - p[a])) / l if l > 1e-9 else np.linalg.norm(p[a + 1:b] - p[a], axis=1)
                x = int(np.argmax(f))
                if f[x] > e * 0.45:
                    keep.add(a + 1 + x)
                    todo += [(a, a + 1 + x), (a + 1 + x, b)]
            keep = sorted(keep)
            top = r[[run[j] for j in keep]].max()
            step = max([d for d in range(1, n // 5 + 1) if n % d == 0 and top * (1 - math.cos(math.pi * d / n)) <= e * 0.7] or [1])
            # 단면 토막의 법선: 겉을 보는 쪽은 원래 면에서
            g = [(p[b] - p[a]) for a, b in zip(keep[:-1], keep[1:])]
            g = [np.array([d[1], -d[0]]) / max(np.linalg.norm(d), 1e-12) for d in g]
            mine = np.isin(pair, [run[j] for j in range(len(run) - 1)]) & (lo != hi)
            rad = C[mine] - c[0] - np.outer((C[mine] - c[0]) @ w, w)
            rad /= np.maximum(np.linalg.norm(rad, axis=1), 1e-9)[:, None]
            of = {run[j]: x for x in range(len(keep) - 1) for j in range(keep[x], keep[x + 1])}
            gg = np.array([g[of[v]] for v in pair[mine]])
            sg = np.sign((F[mine] * (rad * gg[:, :1] + w * gg[:, 1:])).sum())
            g = [v * sg for v in g]
            ln = [np.linalg.norm(p[b] - p[a]) for a, b in zip(keep[:-1], keep[1:])]
            soft = math.cos(math.radians(max(float(m['smooth'][i]), 40.0)))
            for x in range(len(g)):
                a, b = run[keep[x]], run[keep[x + 1]]
                ends = []
                for y, z in ((x - 1, x), (x + 1, x)):                  # (이웃 토막과 덜 꺾였으면 고르게)
                    if run[0] == run[-1]:
                        y %= len(g)
                    ends.append(g[x] * ln[x] + g[y] * ln[y] if 0 <= y < len(g) and g[y] @ g[x] > soft else g[x])
                na, nb = (v / max(np.linalg.norm(v), 1e-12) for v in ends)
                u = np.arange(0, n, step)
                v = np.roll(u, -1)
                ring = R[int(np.argmin(pole))]
                dr = (ring - c[int(np.argmin(pole))])
                dr /= np.linalg.norm(dr, axis=1)[:, None]
                mid = dr[u] + dr[v]
                mid /= np.linalg.norm(mid, axis=1)[:, None]
                nn = lambda q2, d3: d3 * q2[0] + w * q2[1]
                cap = lambda q2: np.tile(w * np.sign(q2[1]), (len(u), 1)) if abs(q2[1]) > 0.7 else nn(q2, mid)
                quad = []
                if not pole[a] and not pole[b]:
                    quad = [((st[a] + u, nn(na, dr[u])), (st[a] + v, nn(na, dr[v])), (st[b] + v, nn(nb, dr[v]))), ((st[a] + u, nn(na, dr[u])), (st[b] + v, nn(nb, dr[v])), (st[b] + u, nn(nb, dr[u])))]
                elif pole[a] and not pole[b]:
                    quad = [((np.full(len(u), st[a]), cap(na)), (st[b] + v, nn(nb, dr[v])), (st[b] + u, nn(nb, dr[u])))]
                elif pole[b] and not pole[a]:
                    quad = [((st[a] + u, nn(na, dr[u])), (st[a] + v, nn(na, dr[v])), (np.full(len(u), st[b]), cap(nb)))]
                for tr in quad:
                    T, N = np.stack([q2[0] for q2 in tr], 1), np.stack([q2[1] for q2 in tr], 1)
                    f = np.cross(co[T[:, 1]] - co[T[:, 0]], co[T[:, 2]] - co[T[:, 0]])
                    bad = np.einsum('tc,tc->t', f, nn(g[x], mid)) < 0
                    T[bad], N[bad] = T[bad][:, ::-1], N[bad][:, ::-1]
                    out.append((T, N, np.where(bad[:, None], -f, f)))
        if not out:
            return None
        T, N, f = (np.concatenate(z) for z in zip(*out))
        return T, N, f / np.maximum(np.linalg.norm(f, axis=1), 1e-20)[:, None]

    def make(s, e, ks, rnd, only=False):
        """e만큼 어긋나도 되는 단계. only면 돌려 깎은 것만(나머지는 부른 쪽이 가까운 것에서 줄임)."""
        m = s.m
        co = m['co']
        sel = (s.size > e * ks) & ~m['flat']
        got = []
        if not only:
            k = sel[m['piece']] & ~m['near'] & ~s.round[m['piece']]
            sh = tool.slim(m['tri'][k].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], e)
            tri = sh.reshape(-1, 3).astype(np.int64)
            P = co[tri]
            k = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1) > e * e * 0.02      # (바늘 같은 것)
            tri = tri[k]
            got.append((tri, *creased(co, tri), np.zeros(len(tri), bool)))
        hid = np.zeros(len(m['start']) - 1, bool)                      # (틈으로만 보이는 조각은 멀리서는 빼도 됨)
        for i in m['rd'][:, 0]:
            q = m['piece'] == i
            hid[i] = not q.any() or m['near'][q].all()
        for i, n, close, a, c in m['rd']:
            if sel[i] and not hid[i]:
                q = s.rings(e, i, n, close, m['rs'][a:a + c])
                if q:
                    got.append((*q, np.ones(len(q[0]), bool)))
        tri, N, u, rnd_ = (np.concatenate(z) for z in zip(*got))
        P = co[tri]
        pc = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))[tri[:, 0]]
        mt = np.zeros(len(m['start']) - 1, int)
        mt[m['piece']] = m['mat']
        mt = mt[pc]
        U2 = np.zeros((len(tri), 3, 2))
        cen = np.array([(co[m['start'][i]:m['start'][i + 1]].min(0) + co[m['start'][i]:m['start'][i + 1]].max(0)) / 2 for i in range(len(m['start']) - 1)])
        bd = np.array([skin.body(rig.NAMES[m['bone'][i]], cen[i]) for i in range(len(cen))])[pc]
        camo = np.isin(mt, [MATS.index(x) for x in skin.CAMO])
        for b in np.unique(bd[camo]):
            q = camo & (bd == b)
            U2[q] = skin.place(np.where(s.area[pc[q]] >= 0, s.area[pc[q]], skin.pick(b, u[q], P[q].mean(1)[:, 0])), P[q])
        # 그늘과 때: 가까운 곳의 것을 고르게(같은 조각, 같은 쪽을 보는 것끼리. 둥근 것은 단면의 결이 보이게 더 가까이에서)
        r = np.repeat(np.where(rnd_, max(0.018, 1.2 * e), max(0.10, 2.5 * e)), 3)
        Q = (P * 0.82 + P.mean(1, keepdims=True) * 0.18).reshape(-1, 3)
        nn = np.where(rnd_[:, None, None], N, u[:, None]).reshape(-1, 3)
        V = np.empty((len(Q), 3))
        for g in (True, False):
            k = np.repeat(rnd_, 3) == g
            if k.any():
                d, ix = s.tree.query(Q[k], 48, distance_upper_bound=r[k].max() * 3)
                ok = ix < len(s.P)
                ix = np.where(ok, ix, 0)
                w = np.where(ok, s.W[ix] * np.exp(-(d / r[k][:, None]) ** 2) * (np.einsum('nkc,nc->nk', s.N[ix], nn[k]) > 0.6) * np.where(s.pc[ix] == np.repeat(pc, 3)[k][:, None], 1.0, 0.02), 0)
                z = np.einsum('nk,nkc->nc', w, s.V[ix]) / np.maximum(w.sum(1), 1e-12)[:, None]
                V[k] = np.where(w.sum(1)[:, None] > 1e-9, z, s.V[ix[:, 0]])      # (둘레에 아무것도 없으면 가장 가까운 것)
        V[np.repeat(rnd_, 3), 2] *= 0.45                               # (닳은 것은 모서리의 가는 띠에만 있음: 성긴 면에서는 넓게 번지므로 줄임)
        code = np.repeat(m['bone'][pc] + 64 * mt, 3)
        col = np.column_stack([V, rnd[np.repeat(pc, 3)]])
        # 같은 점은 하나로
        key = np.column_stack([tri.reshape(-1), np.round(N.reshape(-1, 3) * 40).astype(np.int64), np.round(U2.reshape(-1, 2) * 4000).astype(np.int64)])
        _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
        return P.reshape(-1, 3)[at], N.reshape(-1, 3)[at], np.tile(s.clean, (len(at), 1)), U2.reshape(-1, 2)[at], col[at], code[at].astype(np.float32), idx.reshape(-1).astype(np.uint32)


turned = lambda x: np.asarray(x).reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()        # (Godot는 겉에서 볼 때 시계 방향)


def packed(P, N, U, U2, col, code, l0, lods, fars):
    """점의 차례를 쓰는 차례로 고쳐 바이트로."""
    l0 = tool.order(np.asarray(l0, np.uint32), len(P))
    use = np.full(len(P), -1, np.int64)
    first = np.unique(np.concatenate([l0] + [np.asarray(x, np.uint32) for x in lods]), return_index=True)      # (먼 단계만 쓰는 점은 뒤에)
    o = first[0][np.argsort(first[1])]
    use[o] = np.arange(len(o))
    lods = [tool.order(use[x].astype(np.uint32), len(o)) for x in lods]
    out = struct.pack('<III', len(o), len(l0), len(lods))
    for a in (P[o], N[o], tangents(N[o]), U[o], U2[o]):
        out += a.astype('<f4').tobytes()
    out += (np.clip(col[o], 0, 1) * 255 + 0.5).astype(np.uint8).tobytes() + code[o].astype('<f4').tobytes() + turned(use[l0])
    for e, x in zip(fars, lods):
        out += struct.pack('<fI', e, len(x)) + turned(x)
    return out, len(o)


def step_pack(D):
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
    N /= np.linalg.norm(N, axis=1)[:, None]
    say('점', len(P), '삼각형', len(idx) // 3)
    col = np.tile(np.array([1.0, 0.5, 0.0, 0.5]), (len(P), 1))
    own = m['vao'][vp]
    pose = np.full(len(P), 99)
    np.minimum.at(pose, idx, np.repeat(m['first'], 3))
    bn = m['bone'][vp]
    rng = np.random.default_rng(2)
    a = At(m).ao(P[own], N[own], bn[own], pose[own], rng.random((int(own.sum()), 2)), 48)
    a = np.where(np.repeat(m['lab'], 3)[at][own, None], np.maximum(a, 0.5), a)
    d, o, w = dirt.dust(P[own], N[own], a[:, 1], bn[own]) * clean(P[own], vm[own]), dirt.oil(P[own], N[own], a[:, 1], bn[own]), dirt.hand(P[own], N[own], bn[own], vm[own], MATS)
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
    flat = [0.60] * 3 + wt[3:]                                         # (줄일 때는 법선을 무겁게: 가벼우면 큰 판의 모서리에서 법선이 기울어 비스듬한 빛 얼룩이 짐)
    l0 = tool.slim(idx, R, A, wt, FINEST, rims=True)
    say('0단계', len(l0) // 3)
    lods = []
    size = np.array([np.ptp(co[m['start'][i]:m['start'][i + 1]], axis=0).max() for i in range(len(m['start']) - 1)])
    k = np.repeat(m['flat'][vp][l0.reshape(-1, 3)].all(1), 3)
    lods.append(np.concatenate([tool.slim(l0[~k], R, A, flat, FAR[0]), l0[k]]))
    far = Far(D, m, uv, col[:, :3][idx].reshape(-1, 3, 3))
    lods.append(tool.slim(l0[np.repeat(~(size[vp] < FAR[1])[l0.reshape(-1, 3)].any(1) & ~far.round[vp][l0.reshape(-1, 3)].any(1), 3)], R, A, flat, FAR[1]))
    lab = np.repeat(m['lab'], 3)[at]
    for e in FAR[1:]:                                                  # (둘째 단계에는 둥근 것만 새로)
        q = far.make(e, 1.0 if e == FAR[1] else 1.8, rnd, e == FAR[1])
        new = q[6] + len(P)
        if e == FAR[1]:
            say('둘째 단계의 둥근 것', len(new) // 3)
            lods[1] = np.concatenate([lods[1], new.astype(np.uint32)])
        else:
            lods.append(new)
        P, N, U, U2, col, code = (np.concatenate([a_, b_]) for a_, b_ in zip((P, N, U, U2, col, code), q[:6]))
    for e, x in zip(FAR, lods):
        say('어긋남 %.0f mm' % (e * 1000), len(x) // 3)
    casts = []
    for e, small in SHADE:
        keep = ~m['flat'][piece] & (size[piece] > small)
        thin = lambda k_, e_: tool.slim(tri[k_].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], e_)
        rod = m['rod'][piece]                                          # (거울의 가는 대: 함께 줄이면 사라져 거울의 그림자만 땅에 떠 보임)
        sh = np.concatenate([thin(keep & ~rod, e), thin(keep & rod, 0.004)]) if not casts else thin(keep, e)
        sa, si = np.unique(sh, return_inverse=True)
        vb = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))[sa]
        bc, bt = belts()
        SP, sc = np.vstack([co[sa], bc]), np.concatenate([m['bone'][vb], np.zeros(len(bc))]).astype(np.float32)
        casts.append((SP, sc, tool.order(np.concatenate([si.reshape(-1), bt.reshape(-1) + len(sa)]).astype(np.uint32), len(SP))))
    body, n = packed(P, N, U, U2, col, code, l0, lods, FAR)
    say('게임 점', n, '그림자 삼각형', [len(q[2]) // 3 for q in casts], '점', [len(q[0]) for q in casts])
    lo, hi = np.full(3, 99.0), np.full(3, -99.0)
    its, ps = At(m).items, []
    for t in range(0, 360, 20):
        for e in (form.UPMIN, 20, form.UPMAX):
            o = rig.pose(t, e, e, t * 1.7, t)
            mine = [i for i in range(len(its)) if m['own'][i]]
            for i in mine[::7]:
                p = rig.world(its[i]['p'].co, its[i]['bone'], o)
                lo, hi = np.minimum(lo, p.min(0)), np.maximum(hi, p.max(0))
    lo, hi = np.minimum(lo, np.minimum(co.min(0), [0, 0, 0])) - 0.05, np.maximum(hi, co.max(0)) + 0.05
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
    info = dict(lamp=lamp, ground=[2 * GROUND[0], 2 * GROUND[1]], names=rig.NAMES, mats=MATS, axes=[v(rig.AX[n][0]) + v(rig.AX[n][1]) if n in rig.AX else [0.0] * 6 for n in rig.NAMES], box=[v(lo), v(hi)], span=SPAN, num=marks.NUM,
                wheel=dict(r=form.WHEEL_R, arm=form.ARM, arm_y=form.ARM_Y, y=form.WHEEL_Y, spr=form.PITCH * form.TEETH / (2 * math.pi), idl=form.IDLER_R, rol=form.ROLLER_R), mouth=[form.GX, form.GY, 2.412], limits=[form.UPMIN, form.UPMAX, form.PODMAX],
                path=v(track.PATH.reshape(-1)), length=float(track.LEN), links=track.LINKS, half=[track.HK['shoe'], track.HK['horn']], tx=form.TX, wheels=v(form.WHEEL_Z), ends=[form.SPROCKET[0], form.IDLER[0]],
                ref=[dict(at=json.loads(json.dumps(r)), rows=sum((row(rig.pose(**r)[n]) for n in rig.NAMES), [])) for r in REFS])
    js = json.dumps(info).encode()
    link = open(D + '/link.part', 'rb').read()
    with open(D + '/biho.bin', 'wb') as fo:
        fo.write(b'BIHO' + struct.pack('<I', len(js)) + js + body)
        for SP, sc, si in casts:
            fo.write(struct.pack('<II', len(SP), len(si)) + SP.astype('<f4').tobytes() + sc.astype('<f4').tobytes() + turned(si))
        fo.write(link)
    say('파일', os.path.getsize(D + '/biho.bin') / 1e6, 'MB')


REFS = [dict(), dict(turn_=37.0, up=22.0, pod=22.0, radar=130.0, look=-40.0, kick=(0.05, 0.02), roll=(1.37, -0.45), sag=(0.03, 0.02, 0.0, -0.01, 0.04, 0.05, -0.02, 0.0, 0.01, 0.03, 0.02, -0.01), sway=(4.0, -3.0)),
        dict(turn_=-141.0, up=46.0, pod=12.0, radar=-75.0, look=200.0, kick=(0.0, 0.06), roll=(-3.1, 8.2), sag=(-0.03, 0.05, 0.02, 0.01, -0.04, 0.02, 0.06, 0.01, -0.02, 0.0, 0.03, 0.04), sway=(-9.0, 6.0))]


# ================================================================ 6. 궤도의 마디 하나
# 멀리서 쓸 마디: 상자들 (x0, x1, y0, y1, z0, z1, 위쪽이 좁아지는 정도, 재질, 갈래)
_H = track.HK['shoe']
PROXY = [[(-0.176, 0.176, -0.044, 0.028, -_H - 0.016, _H + 0.016, 1.0, 'link', 0), (-0.032, 0.032, 0.028, 0.100, -0.043, 0.043, 0.55, 'guide', 0), (0.180, 0.222, -0.027, 0.027, -0.051, 0.051, 1.0, 'link', 1), (-0.222, -0.180, -0.027, 0.027, -0.051, 0.051, 1.0, 'link', 1)],
         [(-0.218, 0.218, -0.042, 0.026, -_H - 0.026, _H + 0.026, 1.0, 'link', 0), (-0.030, 0.030, 0.026, 0.098, -0.041, 0.041, 0.55, 'guide', 0)]]


def step_link(D):
    ps = track.link()
    poses_ = []
    for s0 in (0.25 * 3.9, None, 'idl'):                               # 땅에 깔린 곳, 톱니바퀴에 감긴 곳, 유동륜에 감긴 곳
        c = track.PATH
        i = int(s0 / track.LEN * len(c)) if isinstance(s0, float) else int(np.argmin(np.abs(c - ((form.SPROCKET[0] + form.SPR, form.SPROCKET[1]) if s0 is None else (form.IDLER[0] - form.IDLER_R - 0.03, form.IDLER[1]))).sum(1)))
        poses_.append(i * track.LEN / len(c))
    items = [dict(p=p, mat=mt, bone='hull', share=None, tag='', uv=None, skin=None, kind=k) for p, mt, k in ps]
    g = mesh.triangulate(items)
    if mesh.orient(items, g):
        g = mesh.triangulate(items)
    kind = np.array([it['kind'] for it in items])
    start = np.concatenate([[0], np.cumsum([len(it['p'].co) for it in items])])
    def at(s, j):
        return np.vstack([track.place(it['p'].co, it['kind'], s + j * track.STEP, track.PATH, track.LEN) for it in items])
    tri, n = g['tri'], len(g['co'])
    first = np.full(len(tri), False)
    for s in poses_:
        c = np.vstack([at(s, j) for j in (0, -2, -1, 1, 2)]) + [0, 5.0, 0]
        t = np.vstack([tri + j * n for j in range(5)])
        first |= mesh._open_job((c, t, np.arange(len(tri)), 160, 0.9))
    k = first
    say('마디의 삼각형', len(tri), '보이는 것', int(k.sum()))
    tri, nor, pc = tri[k], g['nor'][k], g['piece'][k]
    key = np.column_stack([tri.reshape(-1), np.round(nor.reshape(-1, 3) * 500).astype(np.int64)])
    _, a, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp = tri.reshape(-1)[a], np.repeat(pc, 3)[a]
    P, N = g['co'][vi], nor.reshape(-1, 3)[a].astype(float)
    N /= np.linalg.norm(N, axis=1)[:, None]
    # 그늘: 땅에 깔린 곳의 이웃들과 함께
    s = poses_[0]
    c = np.vstack([at(s, j) for j in (0, -2, -1, 1, 2)]) + [0, 5.0, 0]
    W = c[vi]
    # (놓인 방향: 길의 접선에 맞춰 법선도 돌림)
    d = track.at(track.PATH, track.LEN, s + 0.05) - track.at(track.PATH, track.LEN, s - 0.05)
    d /= np.linalg.norm(d)
    NW = np.column_stack([N[:, 0], -d[1] * N[:, 2] - d[0] * N[:, 1], -d[0] * N[:, 2] + d[1] * N[:, 1]])
    rng = np.random.default_rng(3)
    ao = bake.ao([c * 2.0], np.vstack([g['tri'] + j * n for j in range(5)]), np.zeros(len(P), int), W * 2.0, NW, rng.random((len(P), 2)), 128)
    mt = np.array([MATS.index(it['mat']) for it in items])[vp]
    kd = (kind[vp] == 'horn').astype(int)
    n1, n2 = dirt.NZ.rough(P * 1.0 + 3.0, 9.0), dirt.NZ.rough(P + 9.0, 40.0)
    pad = np.isin(mt, [MATS.index('pad')])
    du = np.clip(0.18 + 0.62 * (1 - ao[:, 1]) * (0.4 + 0.9 * n2) + 0.30 * n1 * n2, 0, 1) * np.where(pad & (P[:, 1] < -0.03), 0.6, 1.0)
    # 깎인 모서리는 땅과 바퀴에 갈려 반들거림(셰이더가 0.8부터 밝은 쇠로 그림)
    q = np.sort(np.abs(N), 1)[:, 1]
    rub = np.where(np.array([it['p'].barrel for it in items])[vp], (np.abs(N[:, 0]) > 0.35) & (np.abs(N[:, 0]) < 0.94), q > 0.35) & (mt == MATS.index('link'))
    wear = np.where(rub, 0.82 + 0.18 * n2, np.where(mt == MATS.index('guide'), 0.75, np.where(kd == 1, 0.25 + 0.4 * n2, 0.12)))
    col = np.column_stack([lift(ao[:, 0], np.zeros(len(P), bool)) * (0.55 + 0.45 * ao[:, 1]), np.clip(0.5 + 0.5 * du, 0, 1), wear, rng.random(len(items))[vp]])
    code = (mt + 64 * kd).astype(np.float32)
    A = np.column_stack([N, col[:, :3]]).astype(np.float32)
    wt = [0.003] * 3 + [0.003] * 3
    l0 = tool.slim(idx, P.astype(np.float32), A, wt, 0.0002)
    lods = [tool.slim(l0, P.astype(np.float32), A, wt, e) for e in FARL[:2]]
    # 먼 두 단계는 줄여서 얻지 않고 상자 몇 개로 새로 지음(모난 것은 모서리가 많아 잘 줄지 않음)
    for boxes in PROXY:
        t = []
        for x0, x1, y0, y1, z0, z1, top, mt_, kd_ in boxes:
            for ax in range(3):
                for sg in (1, -1):
                    lo, hi = np.array([x0, y0, z0]), np.array([x1, y1, z1])
                    u, v = (ax + 1) % 3, (ax + 2) % 3
                    q = []
                    for a_, b_ in ((0, 0), (1, 0), (1, 1), (0, 1)):
                        c_ = np.empty(3)
                        c_[ax] = (hi if sg > 0 else lo)[ax]
                        c_[u], c_[v] = (hi if a_ else lo)[u], (hi if b_ else lo)[v]
                        if c_[1] == y1:                                # (위로 갈수록 좁아지는 이빨)
                            c_[0], c_[2] = (x0 + x1) / 2 + (c_[0] - (x0 + x1) / 2) * top, (z0 + z1) / 2 + (c_[2] - (z0 + z1) / 2) * top
                        q.append(c_)
                    q = np.array(q)
                    nn = np.cross(q[1] - q[0], q[2] - q[0])
                    nn = nn / np.linalg.norm(nn) * sg
                    k0 = len(P)
                    P, N = np.vstack([P, q]), np.vstack([N, np.tile(nn, (4, 1))])
                    mm = np.full(4, MATS.index(mt_ if not (ax == 1 and mt_ == 'link' and kd_ == 0) else 'pad'))
                    shade = 0.62 if ax == 1 else (0.50 if ax == 2 else 0.80)
                    col = np.vstack([col, np.tile([shade, 0.62, 0.7 if mt_ == 'guide' else 0.2, 0.5], (4, 1))])
                    code = np.concatenate([code, (mm + 64 * kd_).astype(np.float32)])
                    t += [k0, k0 + 1, k0 + 2, k0, k0 + 2, k0 + 3] if sg > 0 else [k0, k0 + 2, k0 + 1, k0, k0 + 3, k0 + 2]
        lods.append(np.array(t, np.uint32))
    say('마디', len(l0) // 3, [len(x) // 3 for x in lods])
    Z = np.zeros((len(P), 2))
    body, n = packed(P, N, Z, Z, col, code, l0, lods, FARL)
    open(D + '/link.part', 'wb').write(body)
    say('마디의 점', n)


if __name__ == '__main__':
    D = sys.argv[1]
    os.makedirs(D, exist_ok=True)
    for s in sys.argv[2:] or ['mesh', 'uv', 'bake', 'roof', 'paint', 'link', 'pack']:
        globals()['step_' + s](D)
        say(s, '끝')
