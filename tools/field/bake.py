"""지은 것에 빛을 굽습니다: 점마다 하늘빛과 되비친 빛(세 색), 해가 닿는지(0에서 1).

하늘은 게임의 반구 빛과 같은 세기이고, 되비친 빛은 두 번까지 셉니다. 방 안은 켜진 형광등의 빛도 받습니다.
가까운 해 그늘은 게임이 그리고, 먼 데서는 여기서 구운 것을 씁니다.
"""
import os
import sys
import time
from multiprocessing import get_context
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'vulcan'))
from mesh import scene, sphere_dirs
from stuff import GLASS, LAMP, rgb

# 게임의 빛(world.gd의 스테이지 24): 위를 보는 면의 하늘빛, 해의 빛, 해의 자리
UP = np.array([0xbc, 0xd3, 0xee]) / 255 * 0.92
SUN = np.array([0xff, 0xe2, 0xbb]) / 255 * 2.05
TO_SUN = np.array([0.8066, 0.4067, -0.4289])
TO_SUN = TO_SUN / np.linalg.norm(TO_SUN)
RISE = 1.35                 # 되비친 빛을 조금 더(세 번째부터의 되비침 몫)
FULL = 2.5                  # 점의 색에 담는 가장 센 빛
EDGE = {0: 2.4, 1: 1.7, 2: 9.0, 3: 1.7, 4: 9.0}
ROOM = 0.85
PROCS = 4


def lin(c):
    c = np.asarray(c, float)
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def sky(d):
    """그 방향의 하늘 밝기(위를 보는 면이 받는 빛이 UP이 되게)."""
    y = np.clip(d[..., 1], 0, 1)
    s = np.clip(d @ TO_SUN, 0, 1)[..., None]
    g = (.86 + .34 * (1 - y) ** 2)[..., None] + np.array([.55, .42, .22]) * s ** 6
    return g * UP * NORM


_d = sphere_dirs(4000)
_d = _d[_d[:, 1] > 0]
NORM = 1.0
NORM = UP / ((sky(_d) * _d[:, 1:2]).sum(0) / _d[:, 1].sum())


def _zip(k1, k2):
    """꼭짓점 하나에서 뻗은 긴 두 변을 k1, k2 토막으로 나눈 점들을 지퍼처럼 이음: 삼각형마다 (변, 몇째) 셋."""
    out, i, j = [((0, 1), (0, 0), (1, 1))], 1, 1
    while i < k1 or j < k2:
        if j >= k2 or (i < k1 and (i + 1) / k1 <= (j + 1) / k2):
            out.append(((0, i + 1), (0, i), (1, j)))
            i += 1
        else:
            out.append(((0, i), (1, j), (1, j + 1)))
            j += 1
    return out


def strips(T):
    """두 변만 긴 길쭉한 삼각형을 한 번에 토막냄. 반씩 나누기를 되풀이하면 한 번에 셋이 되어 길쭉한 것은 필요한 것보다 스무 배 넘게 많아짐.
    변의 점들은 반씩 나눈 것과 같은 자리라 이웃과 어긋나지 않음."""
    v = T['v']
    e = np.linalg.norm(np.roll(v, -1, 1) - v, axis=2)
    lg = e > T['lim'][:, None]
    two = lg.sum(1) == 2
    if not two.any():
        return T
    q = {k: a[two] for k, a in T.items()}
    r = (np.argmin(lg[two], 1) + 1) % 3
    ix = (np.arange(3)[None] + r[:, None]) % 3
    for k in CORNER:
        a = q[k]
        q[k] = np.take_along_axis(a, ix.reshape(ix.shape + (1,) * (a.ndim - 2)), 1) if a.ndim > 2 else np.take_along_axis(a, ix, 1)
    n = np.linalg.norm(np.roll(q['v'], -1, 1) - q['v'], axis=2)[:, :2] / q['lim'][:, None]
    ks = 2 ** np.ceil(np.log2(np.maximum(n, 1.0)) - 1e-9).astype(int)
    out = [{k: a[~two] for k, a in T.items()}]
    for k1, k2 in {tuple(x) for x in ks.tolist()}:
        w = (ks[:, 0] == k1) & (ks[:, 1] == k2)
        g = {k: a[w] for k, a in q.items()}

        def at(k, c):
            s, m = c
            f = m / (k1, k2)[s]
            return g[k][:, 1] * (1 - f) + g[k][:, 0 if s == 0 else 2] * f
        for t in _zip(k1, k2):
            o = {k: np.stack([at(k, c) for c in t], 1) for k in CORNER}
            o['n'] /= np.maximum(1e-9, np.linalg.norm(o['n'], axis=2, keepdims=True))
            for k, a in g.items():
                if k not in CORNER:
                    o[k] = a
            out.append(o)
    return {k: np.concatenate([o[k] for o in out]) for k in T}


def split(T, lim):
    """긴 변을 반으로(변마다 그 길이로만 정하므로 이웃한 삼각형과 어긋나지 않음)."""
    v = T['v']                       # 가는 것(기둥, 가로대, 철사)은 빛이 천천히 바뀌므로 성기게
    e = np.linalg.norm(np.roll(v, -1, 1) - v, axis=2).max(1)
    alt = np.linalg.norm(np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0]), axis=1) / np.maximum(e, 1e-9)
    T['lim'] = np.where(alt < .08, np.maximum(T['lim'], np.where(T['in'], 2.0, 5.0)), T['lim'])
    T = strips(T)
    keep = []
    for _ in range(9):
        v = T['v']
        e = np.linalg.norm(np.roll(v, -1, 1) - v, axis=2)
        mk = e > T['lim'][:, None]
        c = mk.sum(1)
        keep.append({k: a[c == 0] for k, a in T.items()})
        if not (c > 0).any():
            break
        out = []
        for want in (1, 2, 3):
            i = np.nonzero(c == want)[0]
            if not len(i):
                continue
            q = {k: a[i] for k, a in T.items()}
            m = mk[i]
            if want < 3:         # 돌려서: 하나면 변 0이, 둘이면 변 0과 1이 긴 변
                r = np.argmax(m, 1) if want == 1 else (np.argmin(m, 1) + 1) % 3
                ix = (np.arange(3)[None] + r[:, None]) % 3
                for k, a in q.items():
                    if a.ndim >= 2 and a.shape[1] == 3 and k in CORNER:
                        q[k] = np.take_along_axis(a, ix.reshape(ix.shape + (1,) * (a.ndim - 2)), 1) if a.ndim > 2 else np.take_along_axis(a, ix, 1)
            P = {k: a for k, a in q.items() if k in CORNER}
            M = {k: (a + np.roll(a, -1, 1)) / 2 for k, a in P.items()}
            nn = np.linalg.norm(M['n'], axis=2, keepdims=True)
            M['n'] = M['n'] / np.maximum(nn, 1e-9)
            tri = {1: [('p0', 'm0', 'p2'), ('m0', 'p1', 'p2')], 2: [('m0', 'p1', 'm1'), ('p0', 'm0', 'm1'), ('p0', 'm1', 'p2')],
                   3: [('p0', 'm0', 'm2'), ('m0', 'p1', 'm1'), ('m2', 'm1', 'p2'), ('m0', 'm1', 'm2')]}[want]
            for t in tri:
                o = {k: np.stack([(P if w[0] == 'p' else M)[k][:, int(w[1])] for w in t], 1) for k in P}
                for k, a in q.items():
                    if k not in CORNER:
                        o[k] = a
                out.append(o)
        T = {k: np.concatenate([o[k] for o in out]) for k in T}
    return {k: np.concatenate([o[k] for o in keep]) for k in T}


CORNER = ('v', 'n', 't', 's')


# ---------------------------------------------------------------- 빛살
_G = {}


def _setup(co, tri, lum):
    _G['s'] = scene(co, tri)
    p = co[tri]
    n = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
    _G['n'] = (n / np.maximum(np.linalg.norm(n, axis=1), 1e-20)[:, None]).astype(np.float32)
    _G['lum'] = lum


def _shoot(o, d):
    r = _G['s'].run(o.astype(np.float32), d.astype(np.float32), query='INTERSECT', output=True)
    return np.asarray(r['primID']).astype(np.int64), np.asarray(r['tfar'])


def _gather(a):
    """점마다: 받는 빛(3), 뒷면에 막힌 몫."""
    p, n, D, lum = a
    m = len(D)
    E, bad = np.zeros((len(p), 3)), np.zeros(len(p))
    for i0 in range(0, len(p), 1500):
        P, N = p[i0:i0 + 1500], n[i0:i0 + 1500]
        c = N @ D.T
        r, k = np.nonzero(c > .02)
        w = c[r, k]
        h, x = _shoot(P[r], D[k])
        L = np.empty((len(r), 3))
        up = h < 0
        L[up] = np.where(D[k[up], 1:2] > 0, sky(D[k[up]]), 0)
        hh = h[~up]
        back = np.einsum('nc,nc->n', _G['n'][hh], D[k[~up]]) > 0
        q = lum[hh]
        q[back] = 0
        L[~up] = q
        tot = np.bincount(r, w, len(P))
        for j in range(3):
            E[i0:i0 + 1500, j] = np.bincount(r, w * L[:, j], len(P)) / tot
        b = np.zeros(len(r))
        b[~up] = back & ((x[~up] < 1.2))
        bad[i0:i0 + 1500] = np.bincount(r, b * w, len(P)) / tot
    return E, bad


def _sun(a):
    p, n, k = a
    f = n @ TO_SUN > .01
    o = np.zeros(len(p))
    if f.any():
        a1 = np.cross(TO_SUN, [0, 1, 0])
        a1 /= np.linalg.norm(a1)
        a2 = np.cross(TO_SUN, a1)
        for i in range(k):
            t = 2.399963 * i
            r = .012 * np.sqrt((i + .5) / k)
            d = TO_SUN + a1 * r * np.cos(t) + a2 * r * np.sin(t)
            h, _ = _shoot(p[f], np.broadcast_to(d, (f.sum(), 3)))
            o[f] += (h < 0) / k
    return o


def _lamp(a):
    p, n, lamps = a
    E = np.zeros((len(p), 3))
    for x, y, z, pw, tint in lamps:
        d = np.array([x, y, z]) - p
        r = np.linalg.norm(d, axis=1)
        i = np.nonzero((r < 11) & (np.einsum('nc,nc->n', d, n) > 0))[0]
        if not len(i):
            continue
        u = d[i] / r[i][:, None]
        h, q = _shoot(p[i], u)
        ok = (h < 0) | (q > r[i] - .14)
        c = np.einsum('nc,nc->n', u, n[i]) * (.35 + .65 * np.clip(u[:, 1], 0, 1))
        E[i] += (ok * c * pw * 1.15 / (r[i] ** 2 + .35))[:, None] * lin(rgb(tint))
    return E


def pmap(f, jobs):
    with get_context('fork').Pool(PROCS) as po:
        return po.map(f, jobs, chunksize=1)


def chunks(n, k):
    return [slice(i * n // k, (i + 1) * n // k) for i in range(k)]


def bake(T, extra, ground, lamps, rays=360, log=print):
    """T: 삼각형들(v n t s 그리고 alb: 되비치는 색, kind). extra: 그늘만 드리우는 삼각형(k x 3 x 3)과 그 색.
    ground: 땅의 삼각형과 그 색. 돌려주는 것: 점마다(k x 3) 빛 k x 3 x 3, 해 k x 3, 그리고 아무 자리에서나 재는 함수."""
    t0 = time.time()
    # 유리는 막는 것으로, 빛나는 것은 빼고
    use = (T['kind'] != LAMP) & (T['l'] != 4)       # (등급 4는 3의 자리에 서는 것이라 막지 않음)
    V = np.concatenate([T['v'][use], extra[0], ground[0]]).astype(np.float32)
    A = np.concatenate([T['alb'][use], extra[1], ground[1]])
    co, tri = V.reshape(-1, 3), np.arange(len(V) * 3).reshape(-1, 3)
    n = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]).astype(float)
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]
    _setup(co, tri, None)
    cen = V.mean(1) + n * .02
    sun = np.concatenate(pmap(_sun, [(cen[s], n[s], 3) for s in chunks(len(cen), 16)]))
    direct = SUN * (np.maximum(n @ TO_SUN, 0) * sun)[:, None]
    lamp = np.concatenate(pmap(_lamp, [(cen[s], n[s], lamps) for s in chunks(len(cen), 16)])) if lamps else 0
    E = UP * (.30 + .25 * n[:, 1:2])
    D = sphere_dirs(150)
    for i in range(2):
        lum = A * (direct + lamp + E) * (RISE if i else 1.0)
        E = np.concatenate([e for e, _ in pmap(_gather, [(cen[s], n[s], D, lum) for s in chunks(len(cen), 24)])])
        log(f'  되비침 {i + 1}: {time.time() - t0:.0f}초, 삼각형 {len(V)}')
    lum = A * (direct + lamp + E) * RISE

    def at(p, nn, k=rays, suns=6):
        """자리와 법선에서: 빛, 해, 뒷면에 막힌 몫."""
        d = sphere_dirs(k)
        s = chunks(len(p), max(1, min(48, len(p) // 400)))
        g = pmap(_gather, [(p[c], nn[c], d, lum) for c in s])
        e, b = np.concatenate([q[0] for q in g]), np.concatenate([q[1] for q in g])
        z = np.concatenate(pmap(_sun, [(p[c], nn[c], suns) for c in s]))
        if lamps:
            e = e + np.concatenate(pmap(_lamp, [(p[c], nn[c], lamps) for c in s]))
        return e, z, b
    # 점마다: 자리와 법선이 같으면 한 번만
    v, nn = T['v'], T['n']
    c = v.mean(1, keepdims=True)
    P, N = v.reshape(-1, 3), nn.reshape(-1, 3)
    C = np.broadcast_to(c, v.shape).reshape(-1, 3)
    key = np.concatenate([np.round(P / .002), np.round(N * 20)], 1).astype(np.int64)
    _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    cnt = np.bincount(inv)
    mid = np.stack([np.bincount(inv, C[:, j]) / cnt for j in range(3)], 1)
    p, q = P[first], N[first]
    d = mid - p
    d -= np.minimum(0, (d * q).sum(1))[:, None] * q          # (둥근 것의 점은 이웃 면들의 가운데가 살 속에 있음: 그쪽으로는 옮기지 않음)
    l = np.linalg.norm(d, axis=1)
    far = np.repeat(T['l'] == 4, 3)[first]
    p = p + d * (np.minimum(.07, .3 * l) / np.maximum(l, 1e-9))[:, None] + q * np.where(far, .06, .015)[:, None]
    e, z, b = at(p, q)
    log(f'  점 {len(p)}: {time.time() - t0:.0f}초')
    # 얇은 것(이음매의 살, 표지판)에 덮인 점은 그 위에서 한 번 더
    w = np.flatnonzero(b >= .35)
    if len(w):
        e2, z2, b2 = at(p[w] + q[w] * .055, q[w])
        g = b2 < .35
        e[w[g]], z[w[g]], b[w[g]] = e2[g], z2[g], b2[g]
        log(f'  묻힌 점 {len(w)} 가운데 {int(g.sum())}은 바로 위에서: {time.time() - t0:.0f}초')
    # 다른 것 속에 묻힌 점은 이웃의 빛을
    ok = b < .35
    F = inv.reshape(-1, 3)
    for _ in range(4):
        w = ok[F].astype(float)
        s = w.sum(1)
        me = (e[F] * w[:, :, None]).sum(1) / np.maximum(s, 1e-9)[:, None]
        mz = (z[F] * w).sum(1) / np.maximum(s, 1e-9)
        g = s > 0
        num = np.bincount(F[g].ravel(), minlength=len(ok))
        for j in range(3):
            e[~ok, j] = (np.bincount(F[g].ravel(), np.repeat(me[g, j], 3), len(ok)) / np.maximum(num, 1))[~ok]
        z[~ok] = (np.bincount(F[g].ravel(), np.repeat(mz[g], 3), len(ok)) / np.maximum(num, 1))[~ok]
        ok = ok | (num > 0)
    # 둥글게 이어진 면은 둘레 면들의 해와 고르게: 점마다 들거나 안 들거나이면 그늘의 가장자리가 면의 모서리를 따라 톱니가 됨
    c = use & ((nn * nn[:, [1, 2, 0]]).sum(2).min(1) < .9999)
    st, to = np.zeros(len(v)), np.zeros(len(v), bool)
    st[use], to[use] = sun[:use.sum()], n[:use.sum()] @ TO_SUN > .01
    c &= to                                       # (해를 등진 면은 셈에 넣지 않음)
    w = np.bincount(F[c].ravel(), minlength=len(z))
    s = np.bincount(F[c].ravel(), np.repeat(st[c], 3), len(z))
    z = np.where(w > 0, .3 * z + .7 * s / np.maximum(w, 1), z)
    return e[inv].reshape(-1, 3, 3), z[inv].reshape(-1, 3), at


def pack_light(e):
    return np.clip(np.sqrt(np.clip(e, 0, FULL) / FULL) * 255 + .5, 0, 255).astype(np.uint8)
