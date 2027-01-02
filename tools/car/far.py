"""차 한 대를 게임 메시로 만들 때 함께 쓰는 것: 모서리마다의 법선, 멀리서 쓸 단계를 새로 짓는 일(Far), 점의 차례를 고쳐 바이트로 묶는 일.
비호(../biho/build.py)와 두돈반과 적의 차들(car.py)이 씁니다. 부르는 쪽이 먼저 setup으로 제 것(tool, skin, rig, MATS, SIZE)을 넘깁니다."""
import math
import struct
import numpy as np

tool = skin = rig = MATS = SIZE = None


def setup(**kw):
    globals().update(kw)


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
