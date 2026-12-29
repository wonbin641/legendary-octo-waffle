"""겉면의 삼각형마다 위장 무늬 지도(form.AREA)의 어느 면, 어느 자리인지. 큰 판은 겉이 보는 쪽으로 정하고, 볼트와 손잡이 같은 작은 것은 붙어 있는 판의 자리를 그대로 씁니다(칠은 달린 채로 뿌리므로)."""
import numpy as np
from form import *

CAMO = ('skin', 'grip', 'grip2', 'fit', 'low', 'belly', 'under', 'weld')
PLATE = ('skin', 'grip', 'grip2', 'belly', 'under', 'low')
NAMES = list(AREA) + ['green']
ID = {n: i for i, n in enumerate(NAMES)}
GREEN = (1000.0 / MAP[0], 1000.0 / MAP[1])                             # 지도에서 비어 있는 곳(온통 초록)
BIG = 0.55                                                            # 이보다 큰 판은 삼각형마다 면을 고름(m)


def body(bone, c):
    """조각의 뼈와 가운데 -> 덩어리."""
    if bone == 'hull' or bone.startswith('arm'):
        return 'hull'
    if bone == 'tur':
        return 'mast' if c[1] > 2.80 and c[2] < -1.75 and abs(c[0]) < 0.45 else 'tur'
    return {'guns': 'gun', 'pods': 'pod', 'radar': 'mast'}.get(bone, 'green')


def pick(bd, n, x):
    """덩어리와 법선(t, 3), 가운데의 x -> 면 번호."""
    s = np.where(x >= 0, 1, -1)
    lr = np.where(np.abs(n[:, 0]) > 0.3, np.sign(n[:, 0]), s)
    out = np.empty(len(n), int)
    if bd == 'green':
        out[:] = ID['green']
    elif bd in ('gun', 'pod'):
        out[:] = np.where(n[:, 1] > 0.7, np.where(s > 0, ID[bd + '_tl'], ID[bd + '_tr']), np.where(s > 0, ID[bd + '_l'], ID[bd + '_r']))
    elif bd == 'mast':
        out[:] = np.where(lr > 0, ID['mast_l'], ID['mast_r'])
        out[n[:, 2] > 0.72], out[n[:, 2] < -0.72] = ID['mast_f'], ID['mast_k']
    else:
        side = np.where(lr > 0, ID[bd + '_l'], ID[bd + '_r'])
        out[:] = side
        z = np.abs(n[:, 2]) > np.abs(n[:, 0])
        out[z & (n[:, 2] > 0)], out[z & (n[:, 2] < 0)] = ID[bd + '_f'], ID[bd + '_k']
        out[n[:, 1] > 0.55] = ID[bd + '_t']
        if bd == 'hull':
            out[n[:, 1] < -0.70] = ID['hull_b']
    return out


def place(area, p):
    """면 번호(t,)와 점(t, 3, 3) -> 지도의 자리(t, 3, 2)."""
    out = np.empty((len(p), 3, 2))
    for i, n in enumerate(NAMES):
        m = area == i
        if m.any():
            out[m] = GREEN if n == 'green' else spot(n, p[m])
    return out


def lay(items, co, tri, piece):
    """삼각형마다의 지도 자리(t, 3, 2)와 면 번호. 위장 무늬가 없는 것은 nan과 -1."""
    from scipy.spatial import cKDTree
    n = len(items)
    P = co[tri]
    N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    A = np.linalg.norm(N, axis=1) / 2
    N /= np.maximum(2 * A, 1e-20)[:, None]
    C = P.mean(1)
    cen = np.array([(it['p'].co.min(0) + it['p'].co.max(0)) / 2 for it in items])
    size = np.array([np.ptp(it['p'].co, axis=0).max() for it in items])
    camo = np.array([it['mat'] in CAMO for it in items])
    bd = np.array([body(it['bone'], c) for it, c in zip(items, cen)])
    big = camo & np.array([it['mat'] in PLATE and it['tag'] != 'wheel' for it in items]) & (size > BIG)
    area = np.full(len(tri), -1)
    rng = np.random.default_rng(4)
    for b in np.unique(bd[camo]):
        k = np.nonzero(big[piece] & (bd[piece] == b))[0]
        if len(k):
            area[k] = pick(b, N[k], C[k, 0])
        m = np.nonzero(camo & ~big & (bd == b))[0]
        if not len(m):
            continue
        if b == 'green' or not len(k):
            t = np.isin(piece, m)
            area[t] = pick(b, N[t], C[t, 0])
            continue
        # 큰 판 위에 고르게 뿌린 점들 가운데 가장 가까운 것의 면
        q = np.minimum((A[k] / 0.0020).astype(int) + 1, 4000)
        i = np.repeat(k, q)
        r = np.sort(rng.random((len(i), 2)), 1)
        w = np.stack([r[:, 0], r[:, 1] - r[:, 0], 1 - r[:, 1]], 1)
        T = cKDTree(np.einsum('nk,nkc->nc', w, P[i]))
        _, J = T.query(cen[m], k=min(12, len(i)))                      # (가까운 점들 가운데, 조각이 그 겉쪽에 얹힌 판의 것: 얇은 판의 뒷면은 반대쪽 옆의 무늬라서)
        J = J.reshape(len(m), -1)
        out = np.einsum('nkc,nkc->nk', cen[m][:, None] - T.data[J], N[i[J]]) > -0.004
        j = J[np.arange(len(J)), np.where(out.any(1), out.argmax(1), 0)]
        own = np.full(n, -1)
        own[m] = area[i[j]]
        t = np.isin(piece, m)
        area[t] = own[piece[t]]
    for i, it in enumerate(items):                                     # 조각이 스스로 정해 둔 면(짐칸의 관: 온통 초록)
        if it.get('skin') in ID and camo[i]:
            area[piece == i] = ID[it['skin']]
    uv = np.full((len(tri), 3, 2), np.nan)
    m = area >= 0
    uv[m] = place(area[m], P[m])
    return uv, area


def beneath(co, tri, uv, area, on):
    """판에 얹힌 조각(on: 글씨)의 점마다, 바로 밑의 판이 그 자리에서 쓰는 지도의 자리(t, 3, 2). 스스로 셈하면 어긋남: 판의 끝은 지도의 끝에 맞춰 조금 눌려 있음."""
    P = co[tri]
    N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    A = np.linalg.norm(N, axis=1) / 2
    N /= np.maximum(2 * A, 1e-20)[:, None]
    plate = np.nonzero(~on & (area >= 0) & (A > 0.002))[0]
    out = np.empty((int(on.sum()), 3, 2))
    for i, t in enumerate(np.nonzero(on)[0]):
        k = plate[(N[plate] @ N[t] > 0.98) & (np.abs((P[plate, 0] - P[t, 0]) @ N[t]) < 0.020)]
        assert len(k), ('밑에 판이 없는 글씨', P[t].mean(0))
        a, e, f = P[k, 0], P[k, 1] - P[k, 0], P[k, 2] - P[k, 0]
        ee, ef, ff = (e * e).sum(1), (e * f).sum(1), (f * f).sum(1)
        for j in range(3):
            r = P[t, j] - a
            re, rf = (r * e).sum(1), (r * f).sum(1)
            w = np.stack([ff * re - ef * rf, ee * rf - ef * re], 1) / (ee * ff - ef * ef)[:, None]
            b = np.minimum(w.min(1), 1 - w.sum(1)).argmax()                # (그 점을 품은 삼각형, 없으면 가장 가까운 것)
            q = uv[k[b]]
            out[i, j] = q[0] + w[b, 0] * (q[1] - q[0]) + w[b, 1] * (q[2] - q[0])
    return out
