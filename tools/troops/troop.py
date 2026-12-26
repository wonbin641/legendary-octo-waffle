"""두 병사를 게임에 넣을 메시와 그림으로 만듭니다: python troop.py <사람> [mesh uv bake paint pack]   (단계는 tools/singung/people.py와 같음)

신궁 군인과 다른 점:
  - 메시는 소총을 비껴 든 자세(look.py)로 저장하고, 뼈 37개는 그 자세에서 얼마나 돌았는지로 움직임. 손이 총에 붙은 자세가 바탕이라 어느 몸짓에서도 덜 일그러짐
  - 끄고 켜는 장비(suit.PART)가 점마다 적혀 있어, 게임이 그 병과가 걸친 것만 그림
  - 보이는 세모는 차림마다, 자세마다(비껴 든 자세, 팔다리를 벌린 자세, 앉은 자세) 따로 찾아 모두 남김"""
import json
import multiprocessing as mp
import os
import struct
import sys
import numpy as np
import look
import suit
import form
import gear
import hands
import mesh
import people as P
import poses
import props
import skin
import uniform
from uniform import ramp

P.WHO = {w: (w + '_ready',) for w in look.WHO}
P.dressed, P.MATS = suit.dressed, suit.MATS
P.SEWN.update(kneepad=(0.0045,), cap=(0.0030, 0.0085), scarf=(), packback=(), roll=(0.0030,))
say = P.say

# ================================================================ 뼈
MID = ['HIPS', 'SPINE', 'CHEST', 'NECK', 'HEAD']
ARM = ['CLAV', 'SHO', 'UA', 'FA', 'FAT', 'HAND', 'F1', 'F2', 'THUMB', 'TRIG']
LEG = ['HIP', 'TH', 'KNEE', 'SH', 'FT', 'TOE']
BONES = MID + [b + e for e in 'LR' for b in ARM] + [b + e for e in 'LR' for b in LEG] + ['GUN']
UP = dict(SPINE='HIPS', CHEST='SPINE', NECK='CHEST', HEAD='NECK', CLAV='CHEST', SHO='CLAV', UA='CLAV', FA='UA', FAT='FA', HAND='FA', F1='HAND', F2='F1', THUMB='HAND', TRIG='HAND', HIP='HIPS', TH='HIPS', KNEE='TH', SH='TH', FT='SH', TOE='FT')
AT = {b: i for i, b in enumerate(BONES)}


def up(b):
    if b == 'HIPS':
        return -1
    if b == 'GUN':
        return AT['HANDR']
    if b in MID:
        return AT[UP[b]]
    q = UP[b[:-1]]
    return AT[q] if q in MID else AT[q + b[-1]]


def reduced(m):
    """163개의 뼈마다 남긴 뼈의 번호."""
    o = []
    for i, n in enumerate(m.B):
        b, e = (n[:-2], n[-1]) if n[-2:] in ('.L', '.R') else (n, '')
        r = None
        if b in ('root', 'pelvis'):
            r = 'HIPS'
        elif b in ('spine05', 'spine04'):
            r = 'SPINE'
        elif b.startswith('spine') or b == 'breast':
            r = 'CHEST'
        elif b.startswith('neck'):
            r = 'NECK'
        elif b in ('clavicle', 'shoulder01', 'upperarm01', 'upperarm02', 'lowerarm01', 'lowerarm02', 'wrist'):
            r = dict(clavicle='CLAV', shoulder01='SHO', upperarm01='UA', upperarm02='UA', lowerarm01='FA', lowerarm02='FAT', wrist='HAND')[b] + e
        elif b.startswith('metacarpal'):
            r = 'HAND' + e
        elif b.startswith('finger1'):
            r = 'THUMB' + e
        elif b.startswith('finger2') and e == 'R':
            r = 'TRIGR'
        elif b.startswith('finger'):
            r = ('F1' if b.endswith('-1') else 'F2') + e
        elif b in ('upperleg01', 'upperleg02', 'lowerleg01', 'lowerleg02', 'foot'):
            r = dict(upperleg01='HIP', upperleg02='TH', lowerleg01='SH', lowerleg02='SH', foot='FT')[b] + e
        elif b.startswith('toe'):
            r = 'TOE' + e
        o.append(AT['HEAD' if r is None else r])
    return np.array(o)


def joints(ps, G, who):
    """뼈마다의 자리(비껴 든 자세), 그리고 게임이 몸짓을 셈할 때 쓰는 것들."""
    m = ps.m
    at = lambda *n: np.mean([ps.at(G, b) for b in n], 0)
    J = np.zeros((len(BONES), 3))
    J[AT['HIPS']] = at('upperleg01.L', 'upperleg01.R') + [0, 0.012, 0]
    J[AT['SPINE']], J[AT['CHEST']], J[AT['NECK']], J[AT['HEAD']] = at('spine04'), at('spine02'), at('neck01'), at('head')
    info = {}
    for e in 'LR':
        s = '.' + e
        J[AT['CLAV' + e]] = at('clavicle' + s)
        J[AT['SHO' + e]] = J[AT['UA' + e]] = at('upperarm01' + s) * 0.72 + at('shoulder01' + s) * 0.28       # (두 뼈가 나눠 도는 어깨의 가운데)
        J[AT['FA' + e]], J[AT['HAND' + e]] = at('lowerarm01' + s), at('wrist' + s)
        J[AT['FAT' + e]] = (J[AT['FA' + e]] + J[AT['HAND' + e]]) / 2
        f = [2, 3, 4, 5] if e == 'L' else [3, 4, 5]
        J[AT['F1' + e]], J[AT['F2' + e]] = at(*['finger%d-1%s' % (i, s) for i in f]), at(*['finger%d-2%s' % (i, s) for i in f])
        J[AT['THUMB' + e]], J[AT['TRIG' + e]] = at('finger1-1' + s), at('finger2-1' + s)
        J[AT['HIP' + e]] = J[AT['TH' + e]] = at('upperleg01' + s)
        J[AT['KNEE' + e]] = J[AT['SH' + e]] = at('lowerleg01' + s)
        J[AT['FT' + e]], J[AT['TOE' + e]] = at('foot' + s), at(*['toe%d-1%s' % (i, s) for i in range(1, 6)])
        k, a, n, f = ps.hand(G, s)
        R = lambda b: G[m.i[b]][:3, :3]
        toe = R('foot' + s) @ np.array([0, 0, 1.0])
        info['hand' + e] = [*k, *a, *n, *f]                                              # 주먹 마디의 가운데, 새끼에서 검지 쪽, 손바닥이 보는 쪽, 손가락 쪽
        info['toe' + e] = float(np.arctan2(toe[0], toe[2]))                              # 발끝이 보는 쪽
        info['kneecap' + e] = [float(x) for x in R('upperleg02' + s) @ np.array([0, 0, 1.0])]
    g, R = look.rifle(m)
    J[AT['GUN']] = g
    info['gun'] = [*g, *R[:, 0], *R[:, 1], *R[:, 2]]                                      # 손잡이의 가운데, 총의 왼쪽·위·총구 쪽
    info['eye'] = [float(x) for x in np.mean([ps.eye(G, s)[0] for s in ('.L', '.R')], 0)]
    info['height'] = float(m.height)
    info['sole'] = float(poses.SOLE)
    return J, info


def weights(D):
    """점마다 남긴 뼈 넷과 그 몫."""
    mp_ = reduced(D.m)
    W = np.zeros((sum(len(i['p'].co) for i in D.items), len(BONES)), np.float32)
    k = 0
    for it in D.items:
        w = it['W']
        n = len(w)
        if it.get('gun'):
            W[k:k + n, AT['GUN']] = 1
        else:
            for b in np.nonzero(w.any(0))[0]:
                W[k:k + n, mp_[b]] += w[:, b]
        k += n
    # 무릎: 넓적다리와 정강이가 나눠 가진 곳은 반만 도는 뼈가 받음(깊이 굽혀도 오그라들지 않게)
    for e in 'LR':
        a, b = W[:, AT['TH' + e]].copy(), W[:, AT['SH' + e]].copy()
        s = a + b
        x = np.where(s > 0, b / np.maximum(s, 1e-9), 0)
        W[:, AT['TH' + e]], W[:, AT['SH' + e]], W[:, AT['KNEE' + e]] = s * np.clip(1 - 2 * x, 0, 1), s * np.clip(2 * x - 1, 0, 1), s * (1 - np.abs(2 * x - 1))
    o = np.argsort(-W, 1)[:, :4]
    w = np.take_along_axis(W, o, 1)
    w /= w.sum(1, keepdims=True)
    o[w == 0] = 0
    return o.astype(np.int16), w


def rot(ax, deg):
    ax = np.asarray(ax, float) / np.linalg.norm(ax)
    a = np.radians(deg)
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K


def posed(co, bi, bw, J, turn, move=(0, 0, 0)):
    """남긴 뼈로 자세를 잡음(turn: 뼈 -> 부모에서 본 회전). 반만 도는 뼈는 알아서 따라감."""
    n = len(BONES)
    R, T = np.tile(np.eye(3), (n, 1, 1)), J.copy()
    T[0] += move
    R[0] = turn.get('HIPS', np.eye(3))
    order = [b for b in BONES if b != 'HIPS']
    order.sort(key=lambda b: 0 if b in MID else 1)
    depth = lambda b: 0 if up(b) < 0 else 1 + depth(BONES[up(b)])
    for b in sorted(order, key=depth):
        i, u = AT[b], up(b)
        T[i] = T[u] + R[u] @ (J[i] - J[u])
        R[i] = R[u] @ turn.get(b, np.eye(3))
    from scipy.spatial.transform import Rotation as Q, Slerp
    for e in 'LR':
        for h, a, b in (('SHO', 'CLAV', 'UA'), ('KNEE', 'TH', 'SH')):
            R[AT[h + e]], T[AT[h + e]] = Slerp([0, 1], Q.from_matrix([R[AT[a + e]], R[AT[b + e]]]))(0.5).as_matrix(), T[AT[b + e]]
        R[AT['HIP' + e]], T[AT['HIP' + e]] = Slerp([0, 1], Q.from_matrix([R[0], R[AT['TH' + e]]]))(0.5).as_matrix(), T[AT['TH' + e]]
    o = np.zeros_like(co)
    for j in range(4):
        b = bi[:, j]
        o += bw[:, j:j + 1] * (np.einsum('vij,vj->vi', R[b], co - J[b]) + T[b])
    return o


X, Y, Z = np.eye(3)
WIDE = dict(UAL=rot(Z, 62) @ rot(Y, 30), UAR=rot(Z, -70) @ rot(Y, -40), FAL=rot(Y, 25), FAR=rot(Y, -30), THL=rot(Z, 28) @ rot(X, -18), THR=rot(Z, -24) @ rot(X, 26), SHR=rot(X, 40), CHEST=rot(Y, 14), HEAD=rot(X, -28), NECK=rot(X, -12) @ rot(Y, 24))
SIT = dict(THL=rot(X, -84), THR=rot(X, -76), SHL=rot(X, 88), SHR=rot(X, 80), UAL=rot(X, 34), UAR=rot(X, 40), HEAD=rot(X, 24) @ rot(Y, -30), SPINE=rot(X, 12), FAR=rot(Z, 30))


def _open(a):
    return mesh._open_job(a)


def seen(cos, tri, left, both):
    """left 가운데 어느 자세에서든 밖이 보이는 세모."""
    ok = np.zeros(len(tri), bool)
    ctx = mp.get_context('fork')
    for co in cos:
        for t, use in ((tri, np.ones(len(tri), bool)), (tri[:, ::-1], both)):
            for nr, seed in ((20, 0.3), (72, 1.7)):
                q = np.nonzero(left & ~ok & use)[0]
                if not len(q):
                    break
                ch = np.array_split(q, 8)
                full = t if t is tri else np.ascontiguousarray(t)
                with ctx.Pool(4) as pool:
                    r = pool.map(_open, [(co, full, c, nr, seed) for c in ch])
                for c, s in zip(ch, r):
                    ok[c[s]] = True
    return ok


# ================================================================ 1. 메시
THIN = ['jacket', 'trousers', 'vest', 'flap', 'collar', 'shirt', 'lens', 'cuff', 'holster', 'glovecuff', 'veil', 'scarf', 'mask', 'loop']


def step_mesh(who, O):
    D = suit.dressed(who + '_ready')
    say('조각', len(D.items))
    it = [dict(p=i['p'], mat=i['mat'], bone='base', share=None, tag=i['tag'], uv=None) for i in D.items]
    g = mesh.triangulate(it)
    f0 = [i['p'].faces[0] for i in it]
    n = mesh.orient(it, g)
    if n:
        for a, i, f in zip(D.items, it, f0):
            if i['p'].faces[0] != f and a.get('uvc') is not None:
                a['uvc'] = [None if u is None else np.asarray(u)[::-1] for u in a['uvc']]
        g = mesh.triangulate(it)
    say('안팎을 바로잡은 조각', n, sorted({i['tag'] for i, f in zip(it, f0) if i['p'].faces[0] != f}), '세모', len(g['tri']))
    co, tri, piece, face = g['co'], g['tri'], g['piece'], g['face']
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
    wi, ww = P.weights(D)
    bi, bw = weights(D)
    J, info = joints(D.ps, D.G, who)
    part = np.array([i['part'] for i in D.items])
    tag = np.array([i['tag'] for i in D.items])
    test = [co, posed(co, bi, bw, J, WIDE), posed(co, bi, bw, J, SIT)]
    thin = np.isin(tag, THIN)[piece]
    ok = np.zeros(len(tri), bool)
    for s in suit.SETS[who]:
        on = np.isin(part[piece], [0] + [suit.PART.index(p) for p in s])
        k = np.nonzero(on)[0]
        r = seen(test, np.ascontiguousarray(tri[k]), ~ok[k], thin[k])
        ok[k[r]] = True
        say(s, '보이는 세모', int(ok.sum()))
    for g_ in props.OWN[who]:                 # 손에 든 것은 저 혼자서
        k = np.nonzero(part[piece] == suit.PART.index(g_))[0]
        ok[k[seen([co], np.ascontiguousarray(tri[k]), np.ones(len(k), bool), thin[k])]] = True
        say(g_, '보이는 세모', int(ok[k].sum()), '/', len(k))
    tg = tag[piece]
    ok |= np.isin(tg, ['collar', 'veil'])
    ring = np.isin(tg, ['jacket', 'trousers', 'vest', 'face', 'hand', 'pouch', 'flap', 'glove', 'cuff', 'glovecuff', 'helmet', 'strap', 'chin', 'mask', 'loop', 'scarf', 'shirt', 'cap'])
    for _ in range(3):
        v = np.zeros(len(co), bool)
        v[tri[ok]] = True
        ok |= ring & v[tri].any(1)
    say('보이는 세모', int(ok.sum()), '/', len(ok))
    print('  ', {str(t): (int(((tg == t) & ok).sum()), int((tg == t).sum())) for t in np.unique(tg)})
    F = P.frames(D)
    A = P.blend(F, wi, ww)
    r0 = np.linalg.solve(A[:, :3, :3], (co - A[:, :3, 3])[..., None])[..., 0]
    np.savez(O + '/mesh.npz', co=co, co2=co, tri=tri[ok], nor=g['nor'][ok], nor2=g['nor'][ok], piece=piece[ok], uv=uv[ok], full=tri, fullpiece=piece, fulluv=uv, vis=np.nonzero(ok)[0], r0=r0, kind=kind, tag=tag,
             mat=np.array([P.MATS.index(i['mat']) for i in D.items]), start=v0[:-1], smooth=np.array([float(i['p'].smooth) for i in it]), wi=wi, ww=ww, G=F, G2=F, part=part, bi=bi, bw=bw, J=J, info=json.dumps(info))


# ================================================================ 3. 그늘
def step_bake(who, O):
    """그늘. 몸통은 팔의 그늘을 받지 않고(팔은 움직이므로), 늘 걸친 것은 방탄모와 탄창 주머니만 걸친 모습에서, 끄고 켜는 것은 저마다 제 차림에서 잽니다."""
    import bake
    m, q = dict(np.load(O + '/mesh.npz')), dict(np.load(O + '/uv.npz'))
    co, tri, nor, piece, full, part = m['co'], m['tri'], m['nor'].astype(float), m['piece'], m['full'], m['part']
    arm = np.isin(m['bi'], [AT['GUN']] + [AT[b + e] for b in ('FA', 'FAT', 'HAND', 'F1', 'F2', 'THUMB', 'TRIG') for e in 'LR'])
    arm = (m['bw'] * arm).sum(1)
    glass = np.isin(m['tag'][m['fullpiece']], ['lens', 'lash', 'veil'])
    fp = part[m['fullpiece']]
    ix = suit.PART.index
    held = [ix(g_) for g_ in props.OWN[who]]
    def cover(p, a):
        if p in held:
            return np.ascontiguousarray(full[~glass & (fp == p)])
        on = [0, ix('helmet'), ix('mags')] if p == 0 else [0, p] + ([ix('helmet')] if p in (ix('goggles'), ix('mask'), ix('veil')) else [])
        k = ~glass & np.isin(fp, on)
        return np.ascontiguousarray(full[k & (arm[full].mean(1) < 0.4)] if not a else full[k])
    grp = part[piece] * 2 + (arm[tri].mean(1) > 0.4)
    def ao(P_, N, g, key, rays):
        o = np.ones((len(P_), 2), np.float32)
        for k in np.unique(g):
            s = g == k
            o[s] = bake.ao([co], cover(int(k) // 2, int(k) % 2), np.zeros(int(s.sum()), int), P_[s], N[s], key[s], rays)
        return o
    out = {}
    for K, S in ((1, P.SIZE // 2), (2, P.SKIN)):
        t = np.nonzero(q['kind'] == K)[0]
        tid, bc = bake.raster(q['px'][t] * (S / (P.SIZE if K == 1 else P.SKIN)), S)
        k = tid >= 0
        i = t[tid[k]]
        W = np.column_stack([1 - bc[k].sum(1), bc[k]]).astype(float)
        X_ = np.einsum('nk,nkc->nc', W, co[tri[i]])
        N = np.einsum('nk,nkc->nc', W, nor[i])
        N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]
        yy, xx = np.nonzero(k)
        key = np.stack([(xx * 0.7548776662 + yy * 0.5698402910) % 1, (xx * 0.3247179572 + yy * 0.8812714616 + 0.37) % 1], 1)
        v = ao(X_, N, grp[i], key, P.RAYS)
        say('그늘', K, len(i))
        im = np.ones((S, S, 2), np.float32)
        im[k] = v
        pos, nn = np.zeros((S, S, 3), np.float32), np.zeros((S, S, 3), np.float32)
        pos[k], nn[k] = X_, N
        im = bake.soften(im, tid, pos, nn, 2, 0.007 if K == 1 else 0.004)
        im = bake.soften(im, tid, pos, nn, 1, 0.004 if K == 1 else 0.002)
        out.update({'k%d' % K: k, 't%d' % K: i.astype(np.int32), 'w%d' % K: W.astype(np.float32), 'P%d' % K: X_.astype(np.float32), 'N%d' % K: N.astype(np.float32), 'ao%d' % K: im[k]})
    t = np.nonzero(q['kind'] == 0)[0]
    vi = tri[t].reshape(-1)
    v = ao(co[vi], nor[t].reshape(-1, 3), np.repeat(grp[t], 3), np.random.default_rng(2).random((len(vi), 2)), 48)
    out.update(tv=t, av=v.reshape(-1, 3, 2))
    say('점마다', len(vi))
    np.savez(O + '/ao.npz', **out)


# ================================================================ 4. 칠
_paint = skin.paint


def paint(D, Q, N, uv, eye):
    """살의 그림. 공수부대원은 그 위에 검댕과 풀빛을 비스듬히 바름(눈과 입술은 남기고)."""
    c = _paint(D, Q, N, uv, eye)
    if D.who != 'para':
        return c
    from noise import NZ
    nz = lambda q, wave, o=3: 2 * NZ.rough(q + 3.7, 1.0 / wave, o) - 1
    e = D.eye
    x, y, z = Q[:, 0], Q[:, 1] - e[1], Q[:, 2]
    s = x * 0.42 + y + 0.0075 * nz(Q, 0.035) + 0.0025 * nz(Q + 7, 0.009)            # 이마에서 볼로 비스듬히 내려가는 줄
    def band(at, half, soft=0.0035):
        return ramp(half - np.abs(s - at), -soft, soft)
    thin = np.clip(0.80 + 0.32 * nz(Q + 2, 0.007) + 0.18 * nz(Q + 4, 0.0022, 2), 0, 1)
    face = ~eye & (y > -0.150) & (z > -0.02)
    lid = np.minimum(np.hypot((np.abs(x) - 0.0325) / 0.019, (y - 0.001) / 0.0095), 2.0)
    free = ramp(lid, 0.85, 1.25) * (1 - np.exp(-((np.abs(x) / 0.026) ** 4 + ((y + 0.071) / 0.0085) ** 4)))
    for at, half, ink, k in ((0.046, 0.011, (0.075, 0.082, 0.058), 0.86), (0.012, 0.0075, (0.215, 0.225, 0.125), 0.74), (-0.028, 0.0120, (0.080, 0.080, 0.060), 0.88), (-0.066, 0.0085, (0.200, 0.205, 0.115), 0.74), (-0.100, 0.0110, (0.085, 0.080, 0.060), 0.84)):
        a = (band(at, half) * thin * k * free * face)[:, None]
        lum = (c * [0.30, 0.59, 0.11]).sum(1, keepdims=True)
        c = c * (1 - a) + np.array(ink) * (0.55 + 0.9 * lum) * a
    # 얼룩진 땀과 흙
    d = np.clip(nz(Q + 11, 0.030) * 0.5 + 0.1, 0, 1) * 0.16 * face * free
    return np.clip(c * (1 - d[:, None] * np.array([0.7, 0.9, 1.1])), 0, 1)


skin.paint = paint

# ================================================================ 5. 게임 메시
ERR0, FAR = 0.00050, (0.0016, 0.0032, 0.0065, 0.0140, 0.0320)
# 그 거리부터 그리지 않는 잔 조각(화면에서 한 픽셀이 안 됨)
GONE = {0.0016: ['tooth', 'lcd'], 0.0032: ['eyelet', 'lace', 'button', 'wbtn', 'capcord', 'boardstar', 'beltstar', 'capstar', 'dring', 'stud'], 0.0065: ['snap', 'slider', 'buckle', 'net', 'earpad', 'lash', 'bezel', 'tab', 'sweat', 'capbadge', 'cappipe', 'loop', 'handle', 'zipper'],
        0.0140: ['gun_rib', 'gun_magrib', 'gun_guard', 'gun_handle', 'gun_knob', 'gun_vent', 'gun_mount', 'gun_latch', 'gun_label', 'gun_scopeglass', 'gun_port', 'trim', 'hem', 'molle', 'strap', 'facing', 'boottop', 'watchband', 'chin', 'magband', 'rollband', 'kneeband', 'board', 'inside', 'eye', 'web', 'holsterband', 'tongue', 'armflap', 'flag', 'star', 'goggle_lens'],
        0.0320: ['gun_sight', 'gun_sling', 'gun_gas', 'gun_brake', 'gun_leg', 'gun_block', 'gun_carry', 'gun_cheek', 'gun_veil', 'cargo', 'cargoflap', 'armpocket', 'elbow', 'knee', 'cuff', 'glovecuff', 'band', 'shoulder', 'belt', 'cross', 'shirt', 'holster', 'flap', 'goggle_band', 'kneecap']}


def far(vb, l0, e, R, N, U, vp, chart, tag, part):
    """멀리서 쓸 메시: 잔 조각을 빼고, 그림의 이음매를 잊은 채 자리만으로 줄인 뒤, 모서리마다 그림 자리가 맞는 점을 골라 돌려줌."""
    gone = [g for k in GONE for g in GONE[k] if k <= e]
    f = l0.reshape(-1, 3)
    f = f[~np.isin(tag[vp[f[:, 0]]], gone)]
    key = np.column_stack([np.round(R * 20000).astype(np.int64), vp])
    _, w = np.unique(key, axis=0, return_inverse=True)
    w = w.reshape(-1)
    n = w.max() + 1
    Q = np.zeros((n, 3), np.float32)
    Q[w] = R
    M = np.zeros((n, 3))
    np.add.at(M, w, N)
    M /= np.maximum(np.linalg.norm(M, axis=1), 1e-9)[:, None]
    g = w[f].astype(np.uint32)
    g = g[(g[:, 0] != g[:, 1]) & (g[:, 1] != g[:, 2]) & (g[:, 0] != g[:, 2])]
    o = vb.slim(g.reshape(-1), Q, M.astype(np.float32), [0.0010] * 3, e).reshape(-1, 3)
    # 붙인 점마다 원래의 점들
    used = np.unique(f)
    s = np.argsort(w[used], kind='stable')
    of, at = used[s], np.searchsorted(w[used][s], np.arange(n + 1))
    fn = np.cross(Q[o[:, 1]] - Q[o[:, 0]], Q[o[:, 2]] - Q[o[:, 0]])
    fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-20)[:, None]
    out = np.zeros_like(o)
    for i, (a, b, c) in enumerate(o.tolist()):
        C = [of[at[x]:at[x + 1]] for x in (a, b, c)]
        S = [set(chart[x].tolist()) for x in C]
        m = S[0] & S[1] & S[2]
        if not m:
            cnt = {}
            for x in S:
                for y in x:
                    cnt[y] = cnt.get(y, 0) + 1
            m = {max(cnt, key=lambda y: (cnt[y], -y))}
        pick = min(m)
        for j in range(3):
            x = C[j]
            y = x[chart[x] == pick]
            y = y if len(y) else x
            out[i, j] = y[np.argmax(N[y] @ fn[i])]
    return out.reshape(-1).astype(np.uint32)
SHADE = 0.0070
BIG = ['jacket', 'trousers', 'vest', 'pouch', 'flap', 'helmet', 'boot', 'sole', 'face', 'glove', 'collar', 'cuff', 'cap', 'roll', 'scarf', 'veil', 'packback', 'visor', 'goggle', 'gun_body', 'gun_hand', 'gun_stock', 'gun_mag', 'gun_barrel', 'gun_drum', 'gun_scope', 'gun_box']


def step_pack(who, O):
    import importlib.util
    f = importlib.util.spec_from_file_location('vbuild', os.path.join(os.path.dirname(os.path.abspath(mesh.__file__)), 'build.py'))
    vb = importlib.util.module_from_spec(f)
    f.loader.exec_module(vb)
    m, q, b = dict(np.load(O + '/mesh.npz')), dict(np.load(O + '/uv.npz')), dict(np.load(O + '/ao.npz'))
    w3 = np.round(m['bw'][:, 1:] * 255) / 255
    m['bw'] = np.column_stack([1 - w3.sum(1), w3])
    tri, piece, co = m['tri'], m['piece'], m['co']
    uv = np.full((len(tri), 3, 2), -1.0)
    for K, S in ((1, P.SIZE), (2, P.SKIN)):
        k = q['kind'] == K
        uv[k] = q['px'][k] / S
    col = np.tile([1.0, 0.5, 0.0], (len(tri), 3, 1))
    col[b['tv'], :, 0] = b['av'][..., 0] * (0.55 + 0.45 * b['av'][..., 1])
    key = np.column_stack([tri.reshape(-1), np.round(m['nor'].reshape(-1, 3) * 400).astype(np.int64), np.round(uv.reshape(-1, 2) * 2 ** 16).astype(np.int64)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp = tri.reshape(-1)[at], np.repeat(piece, 3)[at]
    n = len(at)
    mean = lambda a: np.stack([np.bincount(idx, a.reshape(len(idx), -1)[:, j], n) for j in range(a.reshape(len(idx), -1).shape[1])], 1) / np.bincount(idx, minlength=n)[:, None]
    un = lambda x: x / np.maximum(np.linalg.norm(x, axis=1), 1e-9)[:, None]
    U, C = uv.reshape(-1, 2)[at], mean(col)
    R, N = co[vi].astype(np.float32), un(mean(m['nor']))
    A = np.column_stack([N, U, C]).astype(np.float32)
    wt = [0.0032] * 3 + [1.0] * 2 + [0.002] * 3
    say('점', n, '세모', len(idx) // 3)
    l0 = vb.slim(idx, R, A, wt, ERR0)
    ch = np.repeat(q['chart'], 3)[at] if 'chart' in q else np.full(n, -1)
    lods = [vb.slim(l0.reshape(-1, 3)[~np.isin(m['tag'][vp[l0.reshape(-1, 3)[:, 0]]], GONE[FAR[0]])].reshape(-1), R, A, wt, FAR[0])] + [far(vb, l0, e, R, N, U, vp, ch, m['tag'], m['part']) for e in FAR[1:]]
    say('단계', len(l0) // 3, [len(x) // 3 for x in lods])
    pt = m['part'][vp[l0.reshape(-1, 3)[:, 0]]]
    print('  ', {suit.PART[p] or '늘': int((pt == p).sum()) for p in np.unique(pt)})
    code = lambda bi, mat, prt: np.column_stack([bi[:, 0] + 64 * mat + 2048 * prt, bi[:, 1:]]).astype('<f4')
    # 그림자만 만드는 메시(끄고 켜는 것이 섞여 줄지 않게, 부위마다 따로 줄임)
    big = np.isin(m['tag'][piece], BIG)
    sh = []
    for p in np.unique(m['part'][piece[big]]):
        k = big & (m['part'][piece] == p)
        sh.append(vb.slim(tri[k].reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], SHADE))
    sh = np.concatenate(sh)
    vpart = np.zeros(len(co), int)
    vpart[tri.reshape(-1)] = np.repeat(m['part'][piece], 3)
    l0 = vb.order(l0, n)
    f = np.unique(l0, return_index=True)
    o = f[0][np.argsort(f[1])]
    use = np.full(n, -1, np.int64)
    use[o] = np.arange(len(o))
    l0 = use[l0].astype(np.int32)
    lods = [vb.order(use[x].astype(np.uint32), len(o)).astype(np.int32) for x in lods]
    sa, si = np.unique(sh, return_inverse=True)
    si = vb.order(si.reshape(-1).astype(np.uint32), len(sa)).astype(np.int32)
    rng = np.random.default_rng(2)
    C = np.column_stack([C, rng.random(len(m['start']))[vp]])
    info = json.loads(str(m['info']))
    info.update(haft=list(map(float, look.haft())), hold=list(map(float, look.HOLD * [1, 1, info['height'] / 1.727])), can=props.CAN,      # (총의 틀에서) 손잡이가 선 쪽, 왼손이 받친 자리
                points={k: [list(map(float, v)) for v in props.POINTS[k]] for k in props.OWN[who] if k in props.POINTS})
    info.update(bones=BONES, up=[up(b) for b in BONES], joint=[[float(x) for x in j] for j in m['J']], mats=P.MATS, part=suit.PART, tile=[P.SIZE / q['tpu1'] / 0.6144, P.SIZE / q['tpu1'] / 0.3072])
    js = json.dumps(info).encode()
    say('게임 점', len(o), '그림자', len(si) // 3)
    turned = lambda x: x.reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()
    with open(O + '/%s.bin' % who, 'wb') as fo:
        fo.write(b'TRP1' + struct.pack('<I', len(js)) + js + struct.pack('<III', len(o), len(l0), len(lods)))
        for a_ in (R[o], N[o], U[o]):
            fo.write(a_.astype('<f4').tobytes())
        fo.write((np.clip(C[o], 0, 1) * 255 + 0.5).astype(np.uint8).tobytes())
        fo.write(code(m['bi'][vi[o]], m['mat'][vp[o]], m['part'][vp[o]]).tobytes() + (m['bw'][vi[o]] * 255 + 0.5).astype(np.uint8).tobytes())
        fo.write(turned(l0))
        for e, x in zip(FAR, lods):
            fo.write(struct.pack('<fI', e, len(x)) + turned(x))
        fo.write(struct.pack('<II', len(sa), len(si)) + co[sa].astype('<f4').tobytes() + code(m['bi'][sa], 0, vpart[sa]).tobytes() + (m['bw'][sa] * 255 + 0.5).astype(np.uint8).tobytes() + turned(si))
    say('파일 %.1f MB' % (os.path.getsize(O + '/%s.bin' % who) / 1e6))


if __name__ == '__main__':
    who = sys.argv[1]
    O = os.path.join(form.WORK, who)
    os.makedirs(O, exist_ok=True)
    for s in sys.argv[2:] or ['mesh', 'uv', 'bake', 'paint', 'pack']:
        (globals().get('step_' + s) or getattr(P, 'step_' + s))(who, O)
        say(s, '끝')
