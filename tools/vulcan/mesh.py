"""조각들을 삼각형으로 나누고, 매끈한 법선을 달고, 보이지 않는 면을 걷어냅니다."""
import importlib
import multiprocessing as mp
import os
import sys
import numpy as np
from numba import njit, prange

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
PARTS = ('carriage', 'turret', 'gun', 'sight', 'radar', 'labels')
UNDER = (-0.60, -0.72)               # 이보다 아래로는 보지 않음(땅속에서 올려다보는 일은 없음). 나는 것은 (-2, -2)로 바꿔 씀


def gather(parts=PARTS):
    from kit import Bag
    b = Bag()
    for p in parts:
        importlib.import_module(p).build(b)
    return b.items


def triangulate(items):
    """{co, tri, piece, face, nor}: 점, 삼각형, 삼각형의 조각과 면 번호, 모서리마다의 법선."""
    import bpy
    co, fs, po, off = [], [], [], 0
    for i, it in enumerate(items):
        p = it['p']
        co.append(np.asarray(p.co, float))
        fs += [tuple(int(k) + off for k in f) for f in p.faces]
        po += [i] * len(p.faces)
        off += len(p.co)
    co = np.vstack(co)
    rep, flip, _ = groups(items)
    me = bpy.data.meshes.new('all')
    me.from_pydata(co.tolist(), [], fs)
    me.calc_loop_triangles()
    n = len(me.loop_triangles)
    tri = np.empty(n * 3, np.int32)
    face = np.empty(n, np.int32)
    me.loop_triangles.foreach_get('vertices', tri)
    me.loop_triangles.foreach_get('polygon_index', face)
    tri = tri.reshape(-1, 3)
    bpy.data.meshes.remove(me)
    po = np.array(po, np.int32)
    # 모양이 같은 조각은 같은 자리에서 자르기: 대표의 삼각형을 그대로(뒤집힌 짝은 도는 쪽만 바꿔) 씀
    v0 = np.concatenate([[0], np.cumsum([len(it['p'].co) for it in items])])
    f0 = np.concatenate([[0], np.cumsum([len(it['p'].faces) for it in items])])
    tp = po[face]
    cut = np.searchsorted(tp, np.arange(len(items) + 1))
    T, F = [], []
    for i in range(len(items)):
        r = rep[i]
        a = tri[cut[r]:cut[r + 1]] - v0[r] + v0[i]
        T.append(a[:, ::-1] if flip[i] else a)
        F.append(face[cut[r]:cut[r + 1]] - f0[r] + f0[i])
    tri, face = np.vstack(T).astype(np.int32), np.concatenate(F).astype(np.int32)
    # 면마다의 법선과 넓이(삼각형의 합)
    c = np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]])
    fn = np.zeros((len(fs), 3))
    np.add.at(fn, face, c)
    fa = np.linalg.norm(fn, axis=1)
    fn /= np.maximum(fa, 1e-20)[:, None]
    smooth = np.array([np.cos(np.radians(float(it['p'].smooth))) for it in items])
    # 점마다 둘레의 면
    ff = np.repeat(np.arange(len(fs)), [len(f) for f in fs])
    fv = np.concatenate([np.array(f, np.int32) for f in fs])
    o = np.argsort(fv, kind='stable')
    start = np.searchsorted(fv[o], np.arange(len(co) + 1))
    nor = _normals(tri, face, fn, fa, start, ff[o], smooth[po])
    ok = np.linalg.norm(c, axis=1) > 1e-12          # 넓이가 없는 삼각형은 버림
    return dict(co=co, tri=tri[ok], face=face[ok], piece=po[face[ok]], nor=nor[ok])


def orient(items, g):
    """안팎이 뒤집힌 조각을 바로잡음(고친 수). 닫힌 조각은 부피의 부호로, 열린 조각은 앞뒤 어느 쪽이 밖으로 트였는지로 봅니다."""
    co, tri, pc, n = g['co'], g['tri'], g['piece'], len(items)
    e = np.sort(np.vstack([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), 1)
    k = e[:, 0].astype(np.int64) * len(co) + e[:, 1]
    _, inv, c = np.unique(k, return_inverse=True, return_counts=True)
    open_ = np.bincount(np.tile(pc, 3), c[inv.reshape(-1)] != 2, minlength=n) > 0
    p = co[tri] - np.array([it['p'].co.mean(0) for it in items])[pc][:, None]
    vol = np.bincount(pc, np.einsum('nc,nc->n', p[:, 0], np.cross(p[:, 1], p[:, 2])), minlength=n)
    bad = ~open_ & (vol < 0)
    # 열린 조각: 앞면과 뒷면에서 밖이 보이는 넓이
    t = np.nonzero(open_[pc])[0]
    q = co[tri[t]]
    m, nn = q.mean(1), np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0])
    a = np.linalg.norm(nn, axis=1)
    nn /= np.maximum(a, 1e-20)[:, None]
    s = scene(co, tri)
    see = np.zeros((2, n))
    for d in sphere_dirs(40, 0.7):
        for j, sg in enumerate((1, -1)):
            w = np.nonzero((nn @ d) * sg > 0.05)[0]
            if d[1] > UNDER[0] and len(w):
                h = np.asarray(s.run((m[w] + sg * nn[w] * 4e-4).astype(np.float32), np.tile(d, (len(w), 1)).astype(np.float32), query='OCCLUDED')) < 0
                see[j] += np.bincount(pc[t[w[h]]], a[w[h]], minlength=n)
    bad |= open_ & (see[1] > see[0] * 1.5) & (see[1] > 0.002)
    done = set()
    for i in np.nonzero(bad)[0]:
        q = items[i]['p']
        if items[i].get('uv') is None and id(q) not in done:
            done.add(id(q))
            q.faces = [f[::-1] for f in q.faces]
    return len(done)


def groups(items):
    """(대표 조각, 뒤집힌 짝인지, 그늘을 점마다 구울지): 모양이 같은 조각끼리 그림 자리를 나눠 씁니다.

    share: 여기저기 놓인 같은 조각(볼트, 타이어). sym: 왼쪽을 뒤집은 오른쪽(그늘도 왼쪽 것을 그대로 씀).
    """
    n = len(items)
    rep, flip, key = np.arange(n), np.zeros(n, bool), {}
    fs = [[tuple(int(j) for j in f) for f in it['p'].faces] for it in items]
    for i, it in enumerate(items):
        if it.get('uv') is not None or (not it['share'] and 'sym' not in it):
            continue
        k = (it['share'] or 'sym%d' % it['sym'], len(it['p'].co), len(fs[i]))
        for r in key.setdefault(k, []):
            if fs[r] == fs[i]:
                rep[i] = r
                break
            if all(a == b[::-1] for a, b in zip(fs[r], fs[i])):
                rep[i], flip[i] = r, True
                break
        else:
            key[k].append(i)
    shared = np.array([bool(it['share']) and it.get('uv') is None for it in items])
    m = np.bincount(rep, minlength=n)
    return rep, flip, shared & (m[rep] > 1)


@njit(parallel=True, cache=True)
def _normals(tri, face, fn, fa, start, ff, cosl):
    out = np.zeros((len(tri), 3, 3))
    for t in prange(len(tri)):
        f = face[t]
        for k in range(3):
            v = tri[t, k]
            s = np.zeros(3)
            for j in range(start[v], start[v + 1]):
                g = ff[j]
                if g == f or fn[g, 0] * fn[f, 0] + fn[g, 1] * fn[f, 1] + fn[g, 2] * fn[f, 2] >= cosl[f]:
                    s += fn[g] * fa[g]
            l = np.sqrt(s[0] ** 2 + s[1] ** 2 + s[2] ** 2)
            out[t, k] = s / l if l > 1e-20 else fn[f]
    return out


# ---------------------------------------------------------------- 자세마다 옮긴 점
def posed(g, items, o, rest):
    """자세 o에서의 모든 점."""
    co = np.empty_like(g['co'])
    a = 0
    import rig
    for it in items:
        n = len(it['p'].co)
        co[a:a + n] = rig.world(g['co'][a:a + n], it['bone'], o, rest)
        a += n
    return co


def scene(co, tri):
    from embreex import rtcore_scene as rtcs
    from embreex.mesh_construction import TriangleMesh
    from embreex import rtcore
    s = rtcs.EmbreeScene()
    TriangleMesh(s, co[tri].astype(np.float32))
    return s


def sphere_dirs(n, seed=0):
    """둥글게 고른 방향 n개."""
    i = np.arange(n) + 0.5
    ph = np.arccos(1 - 2 * i / n)
    th = np.pi * (1 + 5 ** 0.5) * i + seed
    return np.stack([np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)], 1)


def _open_job(a):
    """삼각형마다 밖이 보이는 방향이 있는지."""
    co, tri, idx, nr, seed = a
    s = scene(co, tri)
    p = co[tri[idx]]
    n = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-20)[:, None]
    D = sphere_dirs(nr, seed)
    D = D[D[:, 1] > UNDER[1]]
    seen = np.zeros(len(idx), bool)
    W = np.array([[1 / 3, 1 / 3, 1 / 3], [0.8, 0.1, 0.1], [0.1, 0.8, 0.1], [0.1, 0.1, 0.8]])
    for w in W:
        q = np.einsum('k,nkc->nc', w, p) + n * 0.0004
        left = np.nonzero(~seen)[0]
        if not len(left):
            break
        for a0 in range(0, len(left), 4000):
            L = left[a0:a0 + 4000]
            f = (n[L] @ D.T) > 0.02
            r, d = np.nonzero(f)
            if not len(r):
                continue
            hit = s.run(q[L][r].astype(np.float32), D[d].astype(np.float32), query='OCCLUDED')
            free = np.asarray(hit) < 0
            seen[L[np.unique(r[free])]] = True
    return seen


# ---------------------------------------------------------------- 사람이 설 만한 자리에서 바라보기
def eyes(n, seed=0.0):
    """둘러보는 자리와 보는 곳: 1.3 m부터 5 m까지 여러 높이에서, 그리고 사수 자리 둘레에서."""
    out = []
    for i in range(n):
        a, q = i * 2.399963 + seed, (i * 0.7548777 + seed) % 1
        r = 1.5 + 3.5 * ((i * 0.5698403 + seed) % 1) ** 1.5
        out.append((np.array([np.sin(a) * r * 0.85, 0.35 + 2.9 * q, 0.35 + np.cos(a) * r]), np.array([0.0, 0.45 + 0.75 * ((i * 0.3819660) % 1), 0.35 * np.cos(a)])))
    for i in range(n // 4):
        a = i * 2.399963 + seed
        out.append((np.array([0.35 * np.sin(a), 1.25 + 0.5 * ((i * 0.618) % 1), -0.75 + 0.3 * np.cos(a)]), np.array([0.25 * np.sin(a * 1.7), 1.0 + 0.3 * np.cos(a * 1.3), 0.35])))
    return out


def rays(e, t, n):
    """눈 e에서 t 쪽으로 n x n 광선(60도)."""
    f = (t - e) / np.linalg.norm(t - e)
    q = np.cross(f, [0.0, 1.0, 0.0])
    q /= np.linalg.norm(q)
    x, y = np.meshgrid(*[(np.arange(n) + 0.5) / n * 2 - 1] * 2)
    d = f + (x.reshape(-1, 1) * q + y.reshape(-1, 1) * np.cross(q, f)) * 0.575
    return (d / np.linalg.norm(d, axis=1)[:, None]).astype(np.float32)


def shoot(s, o, d):
    """광선마다 처음 맞은 삼각형(없으면 -1)과 거리. o는 점 하나이거나 광선마다의 점."""
    r = s.run(np.broadcast_to(np.asarray(o, np.float32), d.shape).copy(), d, query='INTERSECT', output=True)
    return np.asarray(r['primID']).astype(np.int64), np.asarray(r['tfar'])


def facing(co, tri):
    return np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]])


def outside(s, n, e):
    """눈이 조각 속에 들거나 14 cm 안에 닿지 않았는지(거기서는 누구나 안쪽을 봄). s, n: 걷어 내기 전의 메시와 그 법선."""
    d = sphere_dirs(600).astype(np.float32)
    h, x = shoot(s, e, d)
    k = h >= 0
    return not k.any() or (x[k].min() > 0.14 and (np.einsum('nc,nc->n', n[h[k]], d[k]) > 0).mean() < 0.02)


def _look_job(a):
    """한 자세를 자리마다 보고, 삼각형마다 앞면과 뒷면이 보인 점의 수."""
    co, tri, es, n = a
    s, nn = scene(co, tri), facing(co, tri)
    front, back = np.zeros(len(tri), np.int64), np.zeros(len(tri), np.int64)
    for e, t in es:
        if not outside(s, nn, e):
            continue
        d = rays(e, t, n)
        h = shoot(s, e, d)[0]
        k = h >= 0
        b = np.einsum('nc,nc->n', nn[h[k]], d[k]) > 0
        front += np.bincount(h[k][~b], minlength=len(tri))
        back += np.bincount(h[k][b], minlength=len(tri))
    return front, back


def looked(co, tri, items, poses, n=200, px=420, procs=4):
    """자세마다 (앞면, 뒷면)이 보인 점의 수: 두 배열 (자세, 삼각형)."""
    import rig
    rest, E = rig.pose(), eyes(n)
    jobs = []
    for o in poses:
        c = posed(dict(co=co), items, o, rest)
        jobs += [(c, tri, E[i::2], px) for i in range(2)]
    with mp.get_context('fork').Pool(procs) as pool:
        r = pool.map(_look_job, jobs, chunksize=1)
    return [np.array([r[i][k] + r[i + 1][k] for i in range(0, len(r), 2)]) for k in (0, 1)]


def is_open(co, t):
    """가장자리가 열린 조각인지(삼각형 하나만 쓰는 모서리가 있음)."""
    w = np.unique(np.round(co[t.reshape(-1)] * 1e5), axis=0, return_inverse=True)[1].reshape(-1, 3)
    e = np.sort(w[:, [0, 1, 1, 2, 2, 0]].reshape(-1, 2), axis=1)
    return bool((np.unique(e, axis=0, return_counts=True)[1] == 1).any())


def line(items, g, back):
    """두께 없이 열린 조각 가운데 뒷면이 보인 것에 안쪽 면을 덧댑니다(0.5 mm 안쪽). 덧댄 삼각형들의 원래 번호를 차례대로 돌려줍니다."""
    from kit import Piece
    out = []
    for i in np.nonzero(np.bincount(g['piece'], back, minlength=len(items)) > 2)[0]:
        k = np.nonzero(g['piece'] == i)[0]
        t = g['tri'][k]
        if items[i].get('uv') is not None or not is_open(g['co'], t):
            continue
        v, idx = np.unique(t, return_inverse=True)
        idx = idx.reshape(-1, 3)
        n, m = facing(g['co'], t), np.zeros((len(v), 3))
        for c in range(3):
            np.add.at(m, idx[:, c], n)
        m /= np.maximum(np.linalg.norm(m, axis=1), 1e-20)[:, None]
        items.append(dict(p=Piece(g['co'][v] - m * 0.0005, [f[::-1] for f in idx.tolist()], items[i]['p'].smooth), mat=items[i]['mat'], bone=items[i]['bone'], share=None, tag=items[i]['tag'], uv=None, lining=True))
        out.append(k)
    return np.concatenate(out) if out else np.zeros(0, int)


def visible(g, items, poses, rays=96, procs=4):
    """자세들 가운데 어디서든 밖에서 보이는 삼각형. 보이는 첫 자세의 번호(없으면 -1)."""
    import rig
    rest = rig.pose()
    first = np.full(len(g['tri']), -1, np.int8)
    ctx = mp.get_context('fork')
    for k, q in enumerate(poses):
        co = posed(g, items, q, rest)
        for nr, seed in ((24, 0.3), (rays, 1.7)):
            left = np.nonzero(first < 0)[0]
            if not len(left):
                break
            ch = np.array_split(left, procs * 2)
            with ctx.Pool(procs) as pool:
                r = pool.map(_open_job, [(co, g['tri'], c, nr, seed) for c in ch])
            for c, s in zip(ch, r):
                first[c[s]] = k
    return first
