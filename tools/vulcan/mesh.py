"""조각들을 삼각형으로 나누고, 매끈한 법선을 달고, 보이지 않는 면을 걷어냅니다."""
import importlib
import multiprocessing as mp
import os
import sys
import numpy as np
from numba import njit, prange

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
PARTS = ('carriage', 'turret', 'gun', 'sight', 'radar', 'labels')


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
            if d[1] > -0.6 and len(w):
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
    D = D[D[:, 1] > -0.72]                 # 땅속에서 올려다보는 일은 없음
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
