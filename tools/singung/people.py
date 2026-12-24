"""두 군인을 게임에 넣을 메시와 그림으로 만듭니다: python people.py <사람> [mesh uv bake paint pack]

  mesh   조각을 모아 세모로 나누고, 어느 자세에서도 밖에서 보이지 않는 세모(조끼 밑의 웃옷, 방탄모 속)를 버림
  uv     옷감의 펼친 자리를 그림 한 장(2048)에, 살과 눈은 살 그림(1024)에 채워 넣음
  bake   그늘(AO)
  paint  옷의 그림(빨강 그늘, 초록 밝기, 파랑 흙먼지)과 살의 그림(색, 알파는 그늘)
  pack   뼈 43개, 점마다 뼈 넷, 멀리서 쓸 메시, 자세의 표 -> 사람.bin (godot은 crewpack.gd)"""
import json
import multiprocessing as mp
import os
import struct
import sys
import time
import numpy as np
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'vulcan'))
import flat
import form
import gear
import man
import poses
import rig                                   # (tools/singung의 것)
import skin
import uniform
import mesh
from uniform import ramp

T0 = time.time()
SIZE, SKIN = 2048, 1536
RAYS = 64
SIDE = ['clavicle', 'shoulder01', 'upperarm01', 'upperarm02', 'lowerarm01', 'lowerarm02', 'wrist', 'upperleg01', 'upperleg02', 'lowerleg01', 'lowerleg02', 'foot']
BONES = ['root', 'spine05', 'spine04', 'spine03', 'spine02', 'spine01', 'neck01', 'neck02', 'neck03', 'head', 'jaw', 'eye.L', 'eye.R', 'orbicularis03.L', 'orbicularis03.R', 'orbicularis04.L', 'orbicularis04.R'] + [b + e for e in ('.L', '.R') for b in SIDE] + ['radio', 'bino']
MATS = ['camo', 'webcamo', 'web', 'strap', 'mesh', 'shirt', 'lining', 'zip', 'red', 'leather', 'sole', 'lace', 'rubber', 'glove', 'glove2', 'plastic', 'black', 'steel_dark', 'steel', 'brass', 'snap', 'blue', 'white', 'olive', 'lcd', 'lens', 'glass', 'frame', 'lash', 'skin', 'eye', 'mask']
WHO = {'gunner': ('aim',), 'helper': ('radio', 'look')}


def say(*a):
    print('[%5.1f]' % (time.time() - T0), *a, flush=True)


def merged(m):
    """163개의 뼈마다 남길 뼈의 번호(손가락은 손을, 얼굴의 작은 뼈는 머리를 따름)."""
    o = []
    for b in range(len(m.B)):
        k = b
        while m.B[k] not in BONES:
            k = m.up[k]
        o.append(BONES.index(m.B[k]))
    return np.array(o)


def frames(D):
    """남긴 뼈마다의 4x4(쉬는 자리에서 지금 자리로)."""
    G = np.tile(np.eye(4), (len(BONES), 1, 1))
    for i, b in enumerate(BONES[:-2]):
        G[i] = D.G[D.m.i[b]]
    for i, b in ((-2, 'radio'), (-1, 'bino')):
        if hasattr(D, 'fr'):
            G[i] = D.fr[b]
    return G


def dressed(name):
    D = gear.build(name)
    skin.items(D)
    return D


def weights(D):
    mp_ = np.r_[merged(D.m), len(BONES) - 2, len(BONES) - 1]
    W = np.zeros((sum(len(i['p'].co) for i in D.items), len(BONES)), np.float32)
    k = 0
    for it in D.items:
        w = it['W']
        n = len(w)
        for b in np.nonzero(w.any(0))[0]:
            W[k:k + n, mp_[b]] += w[:, b]
        k += n
    o = np.argsort(-W, 1)[:, :4]
    w = np.take_along_axis(W, o, 1)
    w /= w.sum(1, keepdims=True)
    o[w == 0] = 0
    return o.astype(np.int16), w


def blend(G, o, w):
    return np.einsum('vk,vkij->vij', w, G[o])


def _open(a):
    return mesh._open_job(a)


def seen(cos, tri, both):
    """어느 자세에서든 밖이 보이는 세모. both: 뒷면으로도 보일 수 있는 것(홑겹 천)."""
    ok = np.zeros(len(tri), bool)
    ctx = mp.get_context('fork')
    for co in cos:
        for t, use in ((tri, np.ones(len(tri), bool)), (tri[:, ::-1], both)):
            for nr, seed in ((20, 0.3), (72, 1.7)):
                left = np.nonzero(~ok & use)[0]
                if not len(left):
                    break
                ch = np.array_split(left, 8)
                full = t if t is tri else np.ascontiguousarray(t)
                with ctx.Pool(4) as pool:
                    r = pool.map(_open, [(co, full, c, nr, seed) for c in ch])
                for c, s in zip(ch, r):
                    ok[c[s]] = True
    return ok


# ================================================================ 1. 메시
def step_mesh(who, O):
    Ds = [dressed(n) for n in WHO[who]]
    D = Ds[0]
    say('조각', len(D.items))
    for a, b in zip(D.items, Ds[-1].items):
        assert a['p'].faces == b['p'].faces or len(a['p'].co) == len(b['p'].co) and a['tag'] == b['tag'], a['tag']
    it = [dict(p=i['p'], mat=i['mat'], bone='base', share=None, tag=i['tag'], uv=None) for i in D.items]
    g = mesh.triangulate(it)
    f0 = [i['p'].faces[0] for i in it]
    made = [i['p'].faces for i in it]
    n = mesh.orient(it, g)
    for i, f in zip(it, made):                 # 무전기와 쌍안경은 지을 때부터 안팎이 맞음(통 속에 들어앉은 유리는 밖이 잘 안 보여 거꾸로 뒤집히곤 했음)
        if i['tag'] in ('radio', 'bino'):
            i['p'].faces = f
    if n:
        for a, i, f in zip(D.items, it, f0):
            if i['p'].faces[0] != f and a.get('uvc') is not None:
                a['uvc'] = [None if u is None else np.asarray(u)[::-1] for u in a['uvc']]
        g = mesh.triangulate(it)
    say('안팎을 바로잡은 조각', n, sorted({i['tag'] for i, f in zip(it, f0) if i['p'].faces[0] != f}), '세모', len(g['tri']))
    co, tri, piece, face = g['co'], g['tri'], g['piece'], g['face']
    cos, nors = [co], [g['nor']]
    for E in Ds[1:]:
        jt = [dict(i, p=gear.Piece(e['p'].co, i['p'].faces, i['p'].smooth)) for i, e in zip(it, E.items)]
        h = mesh.triangulate(jt)
        c2 = h['co']
        if len(h['tri']) != len(tri):          # (넓이가 없는 세모가 한쪽에서만 버려졌을 때)
            key = lambda q: q['piece'].astype(np.int64) * 10 ** 12 + q['face'].astype(np.int64) * 10 ** 3 + 0
            a = {tuple(t): k for k, t in enumerate(map(tuple, h['tri'].tolist()))}
            j = np.array([a.get(tuple(t), -1) for t in tri.tolist()])
            nn = np.where((j >= 0)[:, None, None], h['nor'][np.maximum(j, 0)], g['nor'])
        else:
            nn = h['nor']
        cos.append(c2)
        nors.append(nn)
    # 모서리마다의 펼친 자리
    fs = np.r_[0, np.cumsum([len(i['p'].faces) for i in it])]
    v0 = np.r_[0, np.cumsum([len(i['p'].co) for i in it])]
    uv = np.full((len(tri), 3, 2), np.nan)
    kind = np.array([0 if i.get('uvc') is None else 2 if i['mat'] in ('skin', 'eye') else 1 for i in D.items])
    loc = tri - v0[piece][:, None]
    for t in np.nonzero(kind[piece] > 0)[0]:
        i = piece[t]
        k = face[t] - fs[i]
        u = D.items[i]['uvc'][k]
        if u is not None:
            f = it[i]['p'].faces[k]
            for j in range(3):
                uv[t, j] = u[f.index(int(loc[t, j]))]
    ix = [weights(E) for E in Ds]
    assert np.abs(ix[0][1] - ix[-1][1]).max() < 1e-3 or len(ix) == 1
    # 보이는 것만
    test = list(cos)
    if who == 'gunner':
        G = frames(D)
        for e in (0.0, 55.0):
            d = np.load(poses.path('aim'))
            p = poses.aim(e, d['p'], D.ps)
            p = next(q for q in (p if isinstance(p, tuple) else (p,)) if isinstance(q, np.ndarray) and q.ndim == 1 and len(q) == poses.N)
            t = D.ps.turns(p)
            t.update({str(b): r for b, r in zip(d['fn'], d['fr'])})
            H = D.ps.m.pose(t, p[poses.AT['move']])
            K = G.copy()
            for i, b in enumerate(BONES[:-2]):
                K[i] = H[D.m.i[b]]
            A, B = blend(G, *ix[0]), blend(K, *ix[0])
            r = np.linalg.solve(A[:, :3, :3], (co - A[:, :3, 3])[..., None])[..., 0]
            test.append(np.einsum('vij,vj->vi', B[:, :3, :3], r) + B[:, :3, 3])
    thin = np.isin([i['tag'] for i in D.items], ['jacket', 'trousers', 'vest', 'flap', 'collar', 'shirt', 'lens', 'cuff', 'holster', 'glovecuff'])
    ok = seen(test, tri, thin[piece])
    # 광선이 드물어 놓친 틈(목깃 속, 주머니 밑): 보이는 세모에 닿은 세모를 네 겹 더 남김. 목깃과 속옷은 모두
    tg = np.array([i['tag'] for i in D.items])[piece]
    ok |= np.isin(tg, ['collar', 'shirt'])
    ring = np.isin(tg, ['jacket', 'trousers', 'vest', 'face', 'hand', 'pouch', 'flap', 'glove', 'cuff', 'glovecuff', 'helmet', 'strap', 'chin', 'mask', 'loop'])
    for _ in range(4):
        v = np.zeros(len(co), bool)
        v[tri[ok]] = True
        ok |= ring & v[tri].any(1)
    say('보이는 세모', int(ok.sum()), '/', len(ok))
    tags = np.array([i['tag'] for i in D.items])
    c = {}
    for t in np.unique(tags):
        q = tags[piece] == t
        c[t] = (int((q & ok).sum()), int(q.sum()))
    print('  ', c)
    np.savez(O + '/mesh.npz', co=co, co2=cos[-1], tri=tri[ok], nor=g['nor'][ok], nor2=nors[-1][ok], piece=piece[ok], uv=uv[ok], full=tri, fullpiece=piece, fulluv=uv, vis=np.nonzero(ok)[0], r0=np.linalg.solve(blend(frames(D), *ix[0])[:, :3, :3], (co - blend(frames(D), *ix[0])[:, :3, 3])[..., None])[..., 0], start=v0, mat=np.array([MATS.index(i['mat']) for i in D.items]), kind=kind, tag=tags,
             smooth=np.array([float(i['p'].smooth) for i in it]), wi=ix[0][0], ww=ix[0][1], G=frames(D), G2=frames(Ds[-1]))


# ================================================================ 2. 채워 넣기
def charts(tri, uv):
    """같은 점에서 자리도 같은 모서리로 이어진 세모들의 조각 번호."""
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    k = np.column_stack([tri.reshape(-1), np.round(uv.reshape(-1, 2) * 1e6).astype(np.int64)])
    _, c = np.unique(k, axis=0, return_inverse=True)
    c = c.reshape(-1)
    t = np.repeat(np.arange(len(tri)), 3)
    n = len(tri)
    _, g = connected_components(coo_matrix((np.ones(len(t)), (t, n + c)), (n + c.max() + 1,) * 2), directed=False)
    _, g = np.unique(g[:n], return_inverse=True)
    return g.reshape(-1)


def pick(g, k):
    return [np.nonzero(g == i)[0] for i in range(k)]


def step_uv(who, O):
    m = dict(np.load(O + '/mesh.npz'))
    tri, uv, piece = m['tri'], m['uv'], m['piece']
    kind = np.where(np.isnan(uv[:, 0, 0]), 0, m['kind'][piece])
    px = np.full(uv.shape, np.nan)
    out = dict(kind=kind)
    chart = np.full(len(tri), -1)
    for K, S, cell in ((1, SIZE, 4), (2, SKIN, 3)):
        t = np.nonzero(kind == K)[0]
        g = charts(tri[t], uv[t])
        lab = pick(g, g.max() + 1)
        c, up = [], []
        for q in lab:
            u = uv[t[q]].copy()
            if K == 2:                        # 바탕 그림의 자리(0..1) -> m. 얼굴은 촘촘히, 목은 성기게
                P = m['co'][tri[t[q]]]
                a3 = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1).sum()
                u = u * (a3 / max(np.abs(flat.turns(u)).sum(), 1e-12)) ** 0.5 * [1, -1]
                tg = m['tag'][piece[t[q[0]]]]
                y = P[..., 1].mean()
                f = {'eye': 2.4, 'hand': 0.72}.get(tg, 1.0)
                if tg == 'face':               # 얼굴의 앞은 촘촘히, 귀 뒤와 목은 성기게
                    f = 1.0 if uv[t[q], :, 0].max() < 5 and uv[t[q], :, 0].min() > 0.55 else 0.6
                u *= f
            c.append(u)
        # 한두 칸짜리 부스러기는 넣되 성기게
        (to, tpu) = flat.fill(c, S, cell, 1, say=say, tries=14)
        for q, u, w in zip(lab, c, to):
            px[t[q]] = flat.place(u, w, tpu)
            chart[t[q]] = len(up)
            up.append(w)
        a = np.abs(flat.turns(px[t])).sum() / 2
        say({1: '옷', 2: '살'}[K], '조각', len(lab), 'm마다 %.0f 픽셀' % tpu, '채움 %.2f' % (a / S / S))
        out['tpu%d' % K] = tpu
    np.savez(O + '/uv.npz', px=px, chart=chart, **out)


# ================================================================ 3. 그늘
ARM = ['lowerarm01', 'lowerarm02', 'wrist']


def step_bake(who, O):
    """그림의 픽셀마다(옷은 절반 크기에서), 그림이 없는 작은 것은 점마다."""
    import bake
    from scipy.ndimage import distance_transform_edt
    m, q = dict(np.load(O + '/mesh.npz')), dict(np.load(O + '/uv.npz'))
    co, tri, nor, piece, full = m['co'], m['tri'], m['nor'].astype(float), m['piece'], m['full']
    # 가리는 것: 관측병의 몸통과 얼굴은 움직이는 팔과 무전기, 쌍안경의 그늘을 받지 않음(자세가 바뀌면 얼룩으로 남으므로)
    arm = np.zeros(len(co))
    for b in [x + e for x in ARM for e in ('.L', '.R')] + ['radio', 'bino']:
        arm += (m['ww'] * (m['wi'] == BONES.index(b))).sum(1)
    if who == 'gunner':
        arm[:] = 0
    glass = np.isin(m['tag'][m['fullpiece']], ['lens', 'lash'])
    cover = [full[~glass & (arm[full].mean(1) < 0.4)], full[~glass]]
    grp = (arm[tri].mean(1) > 0.4).astype(int)
    def ao(P, N, g, key, rays):
        o = np.ones((len(P), 2), np.float32)
        for k in (0, 1):
            s = g == k
            if s.any():
                o[s] = bake.ao([co], np.ascontiguousarray(cover[k]), np.zeros(int(s.sum()), int), P[s], N[s], key[s], rays)
        return o
    out = {}
    for K, S in ((1, SIZE // 2), (2, SKIN)):
        t = np.nonzero(q['kind'] == K)[0]
        tid, bc = bake.raster(q['px'][t] * (S / (SIZE if K == 1 else SKIN)), S)
        k = tid >= 0
        i = t[tid[k]]
        W = np.column_stack([1 - bc[k].sum(1), bc[k]]).astype(float)
        P = np.einsum('nk,nkc->nc', W, co[tri[i]])
        N = np.einsum('nk,nkc->nc', W, nor[i])
        N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]
        yy, xx = np.nonzero(k)
        key = np.stack([(xx * 0.7548776662 + yy * 0.5698402910) % 1, (xx * 0.3247179572 + yy * 0.8812714616 + 0.37) % 1], 1)
        v = ao(P, N, grp[i], key, RAYS)
        say('그늘', K, len(i))
        im = np.ones((S, S, 2), np.float32)
        im[k] = v
        pos, nn = np.zeros((S, S, 3), np.float32), np.zeros((S, S, 3), np.float32)
        pos[k], nn[k] = P, N
        im = bake.soften(im, tid, pos, nn, 2, 0.007 if K == 1 else 0.004)
        im = bake.soften(im, tid, pos, nn, 1, 0.004 if K == 1 else 0.002)
        out.update({'k%d' % K: k, 't%d' % K: i.astype(np.int32), 'w%d' % K: W.astype(np.float32), 'P%d' % K: P.astype(np.float32), 'N%d' % K: N.astype(np.float32), 'ao%d' % K: im[k]})
    # 점마다
    t = np.nonzero(q['kind'] == 0)[0]
    vi = tri[t].reshape(-1)
    nn = nor[t].reshape(-1, 3)
    key = np.random.default_rng(2).random((len(vi), 2))
    v = ao(co[vi], nn, np.repeat(grp[t], 3), key, 48)
    out.update(tv=t, av=v.reshape(-1, 3, 2))
    say('점마다', len(vi))
    np.savez(O + '/ao.npz', **out)


# ================================================================ 4. 칠
SEWN = {'jacket': (0.0024, 0.0082), 'trousers': (0.0024, 0.0082), 'collar': (0.0050,), 'armpocket': (0.0022, 0.0075), 'armflap': (0.0030,), 'cuff': (0.0030, 0.0085), 'elbow': (0.0026, 0.0080), 'cargo': (0.0022, 0.0078), 'cargoflap': (0.0032, 0.0085), 'knee': (0.0026, 0.0080), 'helmet': (0.0030,), 'vest': (), 'mask': (0.0021,)}


def rim_points(full, fulluv, g):
    """펼친 조각마다의 가장자리를 0.5 mm마다 찍은 점: (자리, 조각, 따라 잰 길이)."""
    k = np.column_stack([full.reshape(-1), np.round(fulluv.reshape(-1, 2) * 1e6).astype(np.int64)])
    _, c = np.unique(k, axis=0, return_inverse=True)
    c = c.reshape(-1, 3)
    E, fe, n = flat.edges(c)
    U = np.zeros((c.max() + 1, 2))
    U[c.reshape(-1)] = fulluv.reshape(-1, 2)
    t, j = np.nonzero(n[fe] == 1)
    a, b = c[t, j], c[t, (j + 1) % 3]
    nx = dict(zip(a.tolist(), zip(b.tolist(), g[t].tolist())))
    P, G, S = [], [], []
    while nx:
        v = next(iter(nx))
        s = 0.0
        while v in nx:
            w, h = nx.pop(v)
            l = np.linalg.norm(U[w] - U[v])
            q = max(1, int(l / 0.0005))
            f = (np.arange(q) + 0.5) / q
            P.append(U[v] + (U[w] - U[v]) * f[:, None])
            G.append(np.full(q, h))
            S.append(s + l * f)
            s += l
            v = w
    return np.vstack(P), np.concatenate(G), np.concatenate(S)


def bends(co, tri):
    """점마다의 굽음(1/m): 볼록한 곳이 +."""
    from scipy.sparse import coo_matrix
    n = len(co)
    e = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]])
    A = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (n, n)).tocsr()
    d = np.maximum(np.asarray(A.sum(1)).ravel(), 1)
    c = np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]])
    nn = np.zeros((n, 3))
    for j in range(3):
        np.add.at(nn, tri[:, j], c)
    nn /= np.maximum(np.linalg.norm(nn, axis=1), 1e-20)[:, None]
    L = (A @ co) / d[:, None] - co
    r2 = np.asarray(A.multiply(0).sum(1)).ravel()
    ln = np.linalg.norm(co[e[:, 0]] - co[e[:, 1]], axis=1) ** 2
    np.add.at(r2, e[:, 0], ln)
    np.add.at(r2, e[:, 1], ln)
    h = -(L * nn).sum(1) / np.maximum(r2 / d, 1e-9) * 2
    for _ in range(2):
        h = h * 0.5 + (A @ h) / d * 0.5
    return h


def rough(r, wave, o=3):
    from noise import NZ
    return NZ.rough(r + 3.7, 1.0 / wave, o)


def dusty(tag, r, N, z):
    """흙먼지가 앉는 정도(0..1). r: 쉬는 자리."""
    k = 1.0
    y = r[:, 1]
    n1, n2 = rough(r, 0.10), rough(r + 5, 0.030)
    o = 0.10 * n1 * np.clip(N[:, 1], 0, 1)
    leg = np.isin(tag, ['trousers', 'knee', 'cargo', 'cargoflap'])
    o += leg * (0.34 * ramp(-y, -0.34, -0.10) * (0.35 + 0.65 * n1) + 0.30 * np.exp(-((y - 0.50) / 0.075) ** 2) * (r[:, 2] > 0.02) * n1 * n2 * 1.8)
    arm = np.isin(tag, ['jacket', 'elbow', 'cuff'])
    o += arm * 0.10 * n1 * n2
    boot = np.isin(tag, ['boot', 'sole', 'tongue', 'facing'])
    o += boot * (0.045 + 0.30 * ramp(-y, -0.070, 0.0)) * (0.25 + 1.5 * n1 * n2)
    o += (tag == 'sole') * 0.10 * n1
    o += (tag == 'helmet') * 0.14 * n1 * np.clip(N[:, 1], 0, 1)
    return np.clip(o, 0, 1)


def step_paint(who, O):
    import cv2
    from PIL import Image
    from scipy.ndimage import distance_transform_edt
    from scipy.spatial import cKDTree
    m, q, b = dict(np.load(O + '/mesh.npz')), dict(np.load(O + '/uv.npz')), dict(np.load(O + '/ao.npz'))
    tri, tag = m['tri'], m['tag'][m['piece']]
    # ---- 옷
    k, t, w, ao = b['k1'], b['t1'], b['w1'].astype(float), b['ao1']
    N = b['N1'].astype(float)
    r = np.einsum('nk,nkc->nc', w, m['r0'][tri[t]])
    tg = tag[t]
    uv = np.einsum('nk,nkc->nc', w, m['uv'][t])
    h = np.zeros(len(m['co']))
    soft = np.isin(m['tag'][m['fullpiece']], ['jacket', 'trousers', 'vest', 'collar', 'cuff', 'elbow', 'knee', 'cargo', 'cargoflap', 'armpocket', 'armflap', 'pouch', 'flap', 'glove', 'boot', 'mask'])
    h = bends(m['co'], m['full'][soft])
    curv = np.einsum('nk,nk->n', w, h[tri[t]]) * np.isin(tg, ['jacket', 'trousers', 'vest', 'collar', 'cuff', 'elbow', 'knee', 'cargo', 'cargoflap', 'armpocket', 'armflap', 'pouch', 'flap', 'glove', 'boot', 'mask'])
    wear = np.tanh(curv / 60.0)
    lit = 0.10 * wear * (wear > 0) + 0.16 * wear * (wear < 0) + 0.09 * (rough(r + 1, 0.16) - 0.5) + 0.05 * (rough(r + 2, 0.045) - 0.5)
    lit -= 0.16 * (1 - ao[:, 1])
    # 이음매와 박음질: 조각의 가장자리까지의 거리로
    f1 = np.nonzero(~np.isnan(m['fulluv'][:, 0, 0]) & (m['kind'][m['fullpiece']] == 1))[0]
    g = charts(m['full'][f1], m['fulluv'][f1])
    of = np.full(len(m['full']), -1)
    of[f1] = g
    B, Bg, Bs = rim_points(m['full'][f1], m['fulluv'][f1], g)
    tree = cKDTree(np.c_[B, Bg * 5.0])
    for nm, rows in SEWN.items():
        j = np.nonzero(tg == nm)[0]
        if not len(j):
            continue
        d, i = tree.query(np.c_[uv[j], of[m['vis'][t[j]]] * 5.0], k=1, distance_upper_bound=0.030, workers=4)
        ok = np.isfinite(d)
        i = np.where(ok, i, 0)
        d, s = np.where(ok, d, 0.03), Bs[i]
        v = -0.26 * np.exp(-(d / 0.0011) ** 2) + 0.07 * np.exp(-((d - 0.0022) / 0.0014) ** 2)
        v += 0.050 * np.sin(s / 0.0115 * 6.283 + 2.0 * np.sin(s * 47)) * np.exp(-d / 0.0065) * (d > 0.0012)          # 박음질에 당겨 운 자국
        for x in rows:
            on = np.clip((np.abs(((s / 0.0034) % 1) - 0.42) < 0.32).astype(float), 0, 1)
            v += np.exp(-((d - x) / 0.00055) ** 2) * (0.13 * on - 0.13)
        lit[j] += v * (0.45 if nm == 'mask' else 1.0)                # (흰 마스크의 눌러 붙인 줄은 옅게)
    boot = np.isin(tg, ['boot'])
    lit += boot * (0.30 * np.clip(rough(r * [1, 0.45, 1], 0.007) - 0.62, 0, 1) * ramp(r[:, 2], 0.10, 0.17))      # 코의 긁힌 자국
    du = dusty(tg, r, N, 0)
    a = ao[:, 0] * (0.55 + 0.45 * ao[:, 1])
    H = SIZE // 2
    im = np.zeros((H, H, 3), np.float32)
    im[k] = np.stack([a, np.clip(0.5 + lit, 0, 1), du], 1)
    dist, ix = distance_transform_edt(~k, return_indices=True)
    im = im[ix[0], ix[1]]
    im[dist > 8] = (1.0, 0.5, 0.0)
    big = np.clip(cv2.resize(im, (SIZE, SIZE), interpolation=cv2.INTER_CUBIC), 0, 1)
    out = (big * 255 + 0.5).astype(np.uint8)
    # 그늘과 먼지는 눈에 띄지 않을 만큼 단계를 줄여 파일을 가볍게(255단계 가운데 짝수만)
    Image.fromarray(out).save(O + '/mask.png', compress_level=1)
    say('옷의 그림', out.reshape(-1, 3).mean(0).round(1))
    # ---- 살
    k, t, w, ao = b['k2'], b['t2'], b['w2'].astype(float), b['ao2']
    r = np.einsum('nk,nkc->nc', w, m['r0'][tri[t]])
    uv = np.einsum('nk,nkc->nc', w, m['uv'][t])
    uv[:, 0] = np.where(uv[:, 0] > 5, uv[:, 0] - 10, uv[:, 0])
    D = gear.Dress(WHO[who][0])
    G = blend(m['G'], m['wi'], m['ww'])
    nr = np.linalg.solve(np.einsum('nk,nkij->nij', w, G[tri[t]][..., :3, :3]), b['N2'].astype(float)[..., None])[..., 0]
    nr /= np.linalg.norm(nr, axis=1, keepdims=True)
    eye = tag[t] == 'eye'
    c = skin.paint(D, r, nr, uv, eye)
    a = np.clip(ao[:, 0] ** 0.9 * (0.62 + 0.38 * ao[:, 1]), 0, 1)
    im = np.zeros((SKIN, SKIN, 4), np.float32)
    im[k] = np.c_[c, a]
    dist, ix = distance_transform_edt(~k, return_indices=True)
    im = im[ix[0], ix[1]]
    mean = c[~eye].mean(0)
    f = np.clip((dist - 6) / 10, 0, 1)[..., None]
    im = im * (1 - f) + np.r_[mean, 1.0] * f
    Image.fromarray((np.clip(im, 0, 1) * 255 + 0.5).astype(np.uint8)).save(O + '/skin.png', compress_level=1)
    say('살의 그림', (mean * 255).round(0))


# ================================================================ 5. 게임 메시
FAR = (0.0012, 0.0045, 0.0150)
SHADE = 0.0045


def step_pack(who, O):
    import types
    import importlib.util
    f = importlib.util.spec_from_file_location('vbuild', os.path.join(os.path.dirname(os.path.abspath(mesh.__file__)), 'build.py'))
    vb = importlib.util.module_from_spec(f)
    f.loader.exec_module(vb)
    m, q, b = dict(np.load(O + '/mesh.npz')), dict(np.load(O + '/uv.npz')), dict(np.load(O + '/ao.npz'))
    two = len(WHO[who]) > 1
    # 파일이 잘 눌리게 값을 성기게: 뼈의 몫은 255분의 1(합은 그대로 1). 아래에서 쉬는 자리를 이 몫으로 되짚으므로 자세를 잡은 모양은 그대로
    w3 = np.round(m['ww'][:, 1:] * 255) / 255
    m['ww'] = np.column_stack([1 - w3.sum(1), w3])
    see = m['mat'][m['piece']] == MATS.index('glass')          # 안경알: 비쳐 보이므로 따로
    lens = m['tri'][see]
    b['tv'], b['av'] = (np.cumsum(~see) - 1)[b['tv'][~see[b['tv']]]], b['av'][~see[b['tv']]]
    for a_ in (m, q):
        for k in ('tri', 'nor', 'nor2', 'piece', 'uv', 'px', 'kind'):
            if k in a_ and len(a_[k]) == len(see):
                a_[k] = a_[k][~see]
    tri, piece, co = m['tri'], m['piece'], m['co']
    uv = np.full((len(tri), 3, 2), -1.0)
    for K, S in ((1, SIZE), (2, SKIN)):
        k = q['kind'] == K
        uv[k] = q['px'][k] / S
    col = np.tile([1.0, 0.5, 0.0], (len(tri), 3, 1))
    av = b['av']
    col[b['tv'], :, 0] = av[..., 0] * (0.55 + 0.45 * av[..., 1])
    key = np.column_stack([tri.reshape(-1), np.round(m['nor'].reshape(-1, 3) * 400).astype(np.int64), np.round(uv.reshape(-1, 2) * 2 ** 16).astype(np.int64)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp = tri.reshape(-1)[at], np.repeat(piece, 3)[at]
    n = len(at)
    mean = lambda a: np.stack([np.bincount(idx, a.reshape(len(idx), -1)[:, j], n) for j in range(a.reshape(len(idx), -1).shape[1])], 1) / np.bincount(idx, minlength=n)[:, None]
    U, C = uv.reshape(-1, 2)[at], mean(col)
    R = co[vi].astype(np.float32)
    wi, ww = m['wi'][vi], m['ww'][vi]
    un = lambda x: x / np.maximum(np.linalg.norm(x, axis=1), 1e-9)[:, None]
    def rest(G, x, nn):
        A = blend(G, wi, ww)
        return np.linalg.solve(A[:, :3, :3], (x - A[:, :3, 3])[..., None])[..., 0], un(np.linalg.solve(A[:, :3, :3], nn[..., None])[..., 0])
    P, N = rest(m['G'], co[vi], un(mean(m['nor'])))
    P2, N2 = rest(m['G2'], m['co2'][vi], un(mean(m['nor2']))) if two else (P, N)
    A = [un(mean(m['nor'])), U * 1.0, C]
    wt = [0.0032] * 3 + [1.0] * 2 + [0.002] * 3
    if two:
        A.append(P2 - P)
        wt += [0.7] * 3
    A = np.column_stack(A).astype(np.float32)
    say('점', n, '세모', len(idx) // 3)
    l0 = vb.slim(idx, R, A, wt, 0.00022)
    lods = [vb.slim(l0, R, A, wt, e) for e in FAR]
    say('단계', len(l0) // 3, [len(x) // 3 for x in lods])
    # 그림자만 만드는 메시: 자리만(몸의 큰 조각들)
    big = np.isin(m['tag'][piece], ['jacket', 'trousers', 'vest', 'pouch', 'flap', 'helmet', 'boot', 'sole', 'face', 'hand', 'glove', 'collar', 'holster', 'radio', 'bino', 'cuff'])
    sh = vb.slim(tri[big].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], SHADE)
    l0 = vb.order(l0, n)
    f = np.unique(l0, return_index=True)
    o = f[0][np.argsort(f[1])]
    use = np.full(n, -1, np.int64)
    use[o] = np.arange(len(o))
    l0 = use[l0].astype(np.int32)
    lods = [vb.order(use[x].astype(np.uint32), len(o)).astype(np.int32) for x in lods]
    sa, si = np.unique(sh, return_inverse=True)
    si = vb.order(si.reshape(-1).astype(np.uint32), len(sa)).astype(np.int32)
    Ga = blend(m['G'], m['wi'][sa], m['ww'][sa])
    SP = np.linalg.solve(Ga[:, :3, :3], (co[sa] - Ga[:, :3, 3])[..., None])[..., 0]
    Gb = blend(m['G2'], m['wi'][sa], m['ww'][sa])
    SQ = np.linalg.solve(Gb[:, :3, :3], (m['co2'][sa] - Gb[:, :3, 3])[..., None])[..., 0] - SP
    code = wi.astype(np.float32)
    code[:, 0] += 64 * m['mat'][vp]
    rng = np.random.default_rng(2)
    C = np.column_stack([C, rng.random(len(m['start']))[vp]])
    ms = dict(np.load(os.path.join(form.WORK, who + '_moves.npz'))) if os.path.exists(os.path.join(form.WORK, who + '_moves.npz')) else {}
    D = gear.Dress(WHO[who][0])
    joint = [[float(x) for x in D.m.H[D.m.i[b]]] for b in BONES[:-2]] + [[0.0] * 3] * 2
    up = []
    for x in BONES[:-2]:
        p = D.m.up[D.m.i[x]]
        while p >= 0 and D.m.B[p] not in BONES:
            p = D.m.up[p]
        up.append(BONES.index(D.m.B[p]) if p >= 0 else -1)
    info = dict(bones=BONES, up=up + [-1, -1], joint=joint, mats=MATS, two=two, tile=[SIZE / q['tpu1'] / 0.6144, SIZE / q['tpu1'] / 0.3072], bind=[float(x) for x in m['G'][:, :3].reshape(-1)],
                moves={k: dict(shape=list(v.shape), data=[round(float(x), 6) for x in v.reshape(-1)]) for k, v in ms.items()})
    js = json.dumps(info).encode()
    say('게임 점', len(o), '그림자', len(si) // 3)
    with open(O + '/%s.bin' % who, 'wb') as fo:
        fo.write(b'CRW1' + struct.pack('<I', len(js)) + js)
        fo.write(struct.pack('<IIII', len(o), len(l0), len(lods), int(two)))
        for a_ in (P[o], N[o], U[o]):
            fo.write(a_.astype('<f4').tobytes())
        fo.write((np.clip(C[o], 0, 1) * 255 + 0.5).astype(np.uint8).tobytes())
        fo.write(code[o].astype('<f4').tobytes() + ww[o].astype('<f4').tobytes())
        if two:
            fo.write(np.round((P2 - P)[o], 4).astype('<f4').tobytes() + np.round(N2[o], 2).astype('<f4').tobytes())       # (0.1 mm, 0.3도까지: 역시 잘 눌리게)
        turned = lambda x: x.reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()
        fo.write(turned(l0))
        for e, x in zip(FAR, lods):
            fo.write(struct.pack('<fI', e, len(x)) + turned(x))
        fo.write(struct.pack('<II', len(SP), len(si)) + SP.astype('<f4').tobytes() + m['wi'][sa].astype('<f4').tobytes() + m['ww'][sa].astype('<f4').tobytes())
        if two:
            fo.write(SQ.astype('<f4').tobytes())
        fo.write(turned(si))
        la, li = np.unique(lens, return_inverse=True)            # 안경알(없으면 0)
        fo.write(struct.pack('<II', len(la), li.size))
        if len(la):
            Gl = blend(m['G'], m['wi'][la], m['ww'][la])
            LP = np.linalg.solve(Gl[:, :3, :3], (co[la] - Gl[:, :3, 3])[..., None])[..., 0]
            nn = np.zeros((len(la), 3))
            c = np.cross(LP[li.reshape(-1, 3)[:, 1]] - LP[li.reshape(-1, 3)[:, 0]], LP[li.reshape(-1, 3)[:, 2]] - LP[li.reshape(-1, 3)[:, 0]])
            for j in range(3):
                np.add.at(nn, li.reshape(-1, 3)[:, j], c)
            fo.write(LP.astype('<f4').tobytes() + un(nn).astype('<f4').tobytes() + m['wi'][la].astype('<f4').tobytes() + m['ww'][la].astype('<f4').tobytes() + turned(li))
    say('파일 %.1f MB' % (os.path.getsize(O + '/%s.bin' % who) / 1e6))


if __name__ == '__main__':
    who = sys.argv[1]
    O = os.path.join(form.WORK, who)
    os.makedirs(O, exist_ok=True)
    for s in sys.argv[2:] or ['mesh', 'uv', 'bake', 'paint', 'pack']:
        globals()['step_' + s](who, O)
        say(s, '끝')
