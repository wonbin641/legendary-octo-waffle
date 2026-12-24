"""옷감을 그림 위에 펼칩니다: 이음매를 따라 나누고, 늘어나지 않게 펴고(ARAP), 그림 한 장에 채워 넣음(칸 채우기).

펼친 자리의 단위는 m입니다. 무늬는 이 자리로 읽으므로 어느 조각에서나 네모의 크기가 같고, 조각이 갈리는 곳은 진짜 옷처럼 이음매입니다."""
import numpy as np
from numba import njit
from scipy.sparse import coo_matrix, csc_matrix
from scipy.sparse.csgraph import connected_components
from scipy.sparse.linalg import splu


def edges(F):
    """(변(작은 번호 먼저), 세모마다 세 변의 번호: 0-1, 1-2, 2-0, 변마다의 세모 수)."""
    F = np.asarray(F)
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1)
    E, i, n = np.unique(e, axis=0, return_inverse=True, return_counts=True)
    return E, i.reshape(3, -1).T, n


class Split:
    """면을 이음매의 선(c = 0)을 따라 나눔. 새 점은 변 위의 점(i, j, t)이라, 점마다의 어떤 값에도 똑같이 쓸 수 있음."""

    def __init__(s, V, F):
        s.V, s.F = np.asarray(V, float), np.asarray(F)
        s.n = len(V)
        s.M = csc_matrix((np.ones(s.n), (np.arange(s.n), np.arange(s.n))), (s.n, s.n)).tocsr()
        s.lab = np.zeros(len(F), int)

    def by(s, c, only=None, snap=0.25):
        """c: 점마다의 값을 내는 함수. only: 나눌 무리(lab)들. 음수 쪽은 제 번호, 양수 쪽은 새 번호를 받음."""
        F, V = s.F, s.V
        on = np.ones(len(F), bool) if only is None else np.isin(s.lab, only)
        c = np.array(c(V), float)
        E, fe, _ = edges(F)
        used = np.zeros(len(E), bool)
        used[fe[on].ravel()] = True
        a, b = E[:, 0], E[:, 1]
        for _ in range(2):                     # 점 가까이를 지나면 그 점을 지나는 것으로
            x = used & (c[a] * c[b] < 0)
            t = np.where(x, c[a] / np.where(x, c[a] - c[b], 1), 0.5)
            c[a[x & (t < snap)]] = 0
            c[b[x & (t > 1 - snap)]] = 0
        x = used & (c[a] * c[b] < 0)
        t = c[a[x]] / (c[a[x]] - c[b[x]])
        new = np.full(len(E), -1)
        new[x] = len(V) + np.arange(x.sum())
        r = np.arange(x.sum())
        A = coo_matrix((np.r_[1 - t, t], (np.r_[r, r], np.r_[a[x], b[x]])), (len(r), len(V))).tocsr()
        from scipy.sparse import identity, vstack
        s.M = (vstack([identity(len(V), format='csr'), A]).tocsr() @ s.M).tocsr()
        s.V = np.vstack([V, V[a[x]] * (1 - t)[:, None] + V[b[x]] * t[:, None]])
        c = np.r_[c, np.zeros(x.sum())]
        o, src = [], []
        m = new[fe]                            # 세모마다 세 변의 새 점(-1: 없음)
        k = (m >= 0).sum(1)
        o.append(F[k == 0])
        src.append(np.nonzero(k == 0)[0])
        for j in range(3):                     # 한 변이 갈림
            q = np.nonzero((k == 1) & (m[:, j] >= 0))[0]
            p0, p1, p2, n = F[q, j], F[q, (j + 1) % 3], F[q, (j + 2) % 3], m[q, j]
            o += [np.stack([p0, n, p2], 1), np.stack([n, p1, p2], 1)]
            src += [q, q]
            q = np.nonzero((k == 2) & (m[:, j] < 0))[0]          # 두 변이 갈림: 마주 보는 점에서
            p0, p1, p2 = F[q, j], F[q, (j + 1) % 3], F[q, (j + 2) % 3]
            n1, n2 = m[q, (j + 1) % 3], m[q, (j + 2) % 3]
            o += [np.stack([n1, p2, n2], 1), np.stack([p0, p1, n1], 1), np.stack([p0, n1, n2], 1)]
            src += [q, q, q]
        assert (k < 3).all()
        F, src = np.vstack(o), np.concatenate(src)
        lab, on = s.lab[src], on[src]
        up = on & (c[F].sum(1) > 0)
        top = s.lab.max() + 1
        out = lab.copy()
        for g in np.unique(lab[up]):
            out[up & (lab == g)] = top
            top += 1
        s.F, s.lab = F, out
        return s

    def __call__(s, a):
        return s.M @ a


def corners(F, lab, V=None, glue=None):
    """무리의 경계에서 갈라진 점: (모서리마다의 펼친 점 번호 (m,3), 조각 번호 (m,)). glue(자리): 무리가 달라도 붙여 둘 변."""
    F = np.asarray(F)
    E, fe, n = edges(F)
    o = np.argsort(fe.ravel(), kind='stable')
    k = fe.ravel()[o]
    p = np.nonzero(k[1:] == k[:-1])[0]
    f0, j0, f1, j1 = o[p] // 3, o[p] % 3, o[p + 1] // 3, o[p + 1] % 3
    q = lab[f0] == lab[f1]
    if glue is not None:
        q |= glue((V[F[f0, j0]] + V[F[f0, (j0 + 1) % 3]]) / 2)
    f0, j0, f1, j1 = f0[q], j0[q], f1[q], j1[q]
    A, B = [], []
    for d in (0, 1):                           # 같은 변의 두 끝점끼리 붙임
        a, v = f0 * 3 + (j0 + d) % 3, F[f0, (j0 + d) % 3]
        b = np.where(F[f1, j1] == v, f1 * 3 + j1, f1 * 3 + (j1 + 1) % 3)
        A.append(a)
        B.append(b)
    A, B = np.concatenate(A), np.concatenate(B)
    N = len(F) * 3
    _, c = connected_components(coo_matrix((np.ones(len(A)), (A, B)), (N, N)), directed=False)
    c = c.reshape(-1, 3)
    _, g = connected_components(coo_matrix((np.ones(len(f0)), (f0, f1)), (len(F),) * 2), directed=False)
    return c, g


def rims(T):
    """가장자리의 고리들(면이 도는 차례)."""
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    S = set(map(tuple, e.tolist()))
    nx = {a: b for a, b in S if (b, a) not in S}
    out = []
    while nx:
        a = next(iter(nx))
        r = []
        while a in nx:
            r.append(a)
            a = nx.pop(a)
        out.append(r)
    return sorted(out, key=len, reverse=True)


def arap(P, T, uv=None, it=40):
    """P(n,3), T: 세모(한 장으로 이어진 원판). -> (n,2) 늘어남이 가장 적게 펼친 자리(m)."""
    n = len(P)
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    e1, e2 = b - a, c - a
    l = np.maximum(np.linalg.norm(e1, axis=1), 1e-9)
    x2 = (e1 * e2).sum(1) / l
    y2 = np.maximum(np.linalg.norm(np.cross(e1, e2), axis=1) / l, 1e-7)
    X = np.zeros((len(T), 3, 2))
    X[:, 1, 0], X[:, 2, 0], X[:, 2, 1] = l, x2, y2
    ct = np.zeros((len(T), 3))                 # 변 (k, k+1)을 마주 보는 각의 코탄젠트
    for k in range(3):
        o = (k + 2) % 3
        u, v = X[:, k] - X[:, o], X[:, (k + 1) % 3] - X[:, o]
        ct[:, k] = (u * v).sum(1) / np.maximum(np.abs(u[:, 0] * v[:, 1] - u[:, 1] * v[:, 0]), 1e-12)
    ct = np.clip(ct, 0.02, 20)
    i, j = T.ravel(), np.roll(T, -1, 1).ravel()
    w = ct.ravel()
    L = coo_matrix((np.r_[w, w, -w, -w], (np.r_[i, j, i, j], np.r_[i, j, j, i])), (n, n)).tocsc()
    if uv is None:                             # 처음: 가장자리를 동그라미에 놓고 속은 고르게
        r = rims(T)[0]
        d = np.r_[0, np.cumsum(np.linalg.norm(P[r] - P[np.roll(r, -1)], axis=1))]
        t = d[:-1] / d[-1] * 2 * np.pi
        R = np.sqrt(np.linalg.norm(np.cross(e1, e2), axis=1).sum() / 2 / np.pi)
        fix = np.zeros(n, bool)
        fix[r] = True
        U = np.zeros((n, 2))
        U[r] = np.stack([np.cos(t), np.sin(t)], 1) * R
        k = ~fix
        Lk = L[k][:, k]
        U[k] = splu(Lk.tocsc()).solve(-(L[k][:, fix] @ U[fix]))
        uv = U
    uv = np.array(uv, float)
    pin = L[1:][:, 1:]
    lu = splu(pin.tocsc())
    dX = X - np.roll(X, -1, 1)
    for _ in range(it):
        U = uv[T]
        dU = U - np.roll(U, -1, 1)
        S = np.einsum('tk,tka,tkb->tab', ct, dU, dX)
        p, q = S[:, 0, 0] + S[:, 1, 1], S[:, 1, 0] - S[:, 0, 1]
        h = np.maximum(np.hypot(p, q), 1e-12)
        p, q = p / h, q / h
        g = np.stack([dX[..., 0] * p[:, None] - dX[..., 1] * q[:, None], dX[..., 0] * q[:, None] + dX[..., 1] * p[:, None]], -1) * ct[..., None]
        r = np.zeros((n, 2))
        np.add.at(r, i, g.reshape(-1, 2))
        np.add.at(r, j, -g.reshape(-1, 2))
        uv = np.vstack([np.zeros((1, 2)), lu.solve(r[1:])])
    return uv


def flips(uv, T):
    a, b, c = uv[T[:, 0]], uv[T[:, 1]], uv[T[:, 2]]
    k = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0])
    return int((k <= 0).sum())


def square(uv, up=None):
    """가장 작은 네모에 맞춰 돌림. up: 점마다의 높이(주면 그쪽이 그림의 위)."""
    q = uv - uv.mean(0)
    best = None
    for d in np.arange(0, 90, 1.5):
        t = np.radians(d)
        r = q @ np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]])
        s = np.ptp(r, axis=0)
        if best is None or s[0] * s[1] < best[0]:
            best = (s[0] * s[1], r)
    q = best[1]
    if up is not None:
        g = np.linalg.lstsq(np.c_[q, np.ones(len(q))], up, rcond=None)[0][:2]
        k = int(np.round(np.degrees(np.arctan2(g[0], -g[1])) / 90)) % 4       # 높은 쪽이 -v
        t = -k * np.pi / 2
        q = q @ np.array([[np.cos(t), np.sin(t)], [-np.sin(t), np.cos(t)]])
        g = np.linalg.lstsq(np.c_[q, np.ones(len(q))], up, rcond=None)[0][:2]
    return q


def sheet(V, F, lab, up=None, say=None, glue=None):
    """무리마다 이음매로 잘라 펼침 -> (모서리마다의 자리 (m,3,2), 조각 번호)."""
    c, g = corners(F, lab, V, glue)
    o = np.zeros((len(F), 3, 2))
    for k in range(g.max() + 1):
        t = np.nonzero(g == k)[0]
        u, i = np.unique(c[t], return_inverse=True)
        T = i.reshape(-1, 3)
        P = np.zeros((len(u), 3))
        P[T.ravel()] = V[F[t].ravel()]
        if len(t) < 3:
            q = np.zeros((len(u), 2))
            e = P[T[0, 1]] - P[T[0, 0]]
            e /= max(np.linalg.norm(e), 1e-9)
            n = np.cross(e, P[T[0, 2]] - P[T[0, 0]])
            f = np.cross(n / max(np.linalg.norm(n), 1e-12), e)
            q = np.stack([(P - P[T[0, 0]]) @ e, (P - P[T[0, 0]]) @ f], 1)
        else:
            q = arap(P, T)
            h = None
            if up is not None:
                h = np.zeros(len(u))
                h[T.ravel()] = up[F[t].ravel()]
            q = square(q, h)
        o[t] = q[T]
        if say and len(t) > 60:
            a3 = np.linalg.norm(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]), axis=1).sum() / 2
            U = q[T]
            a2 = ((U[:, 1, 0] - U[:, 0, 0]) * (U[:, 2, 1] - U[:, 0, 1]) - (U[:, 1, 1] - U[:, 0, 1]) * (U[:, 2, 0] - U[:, 0, 0]))
            e3 = np.linalg.norm(P[T] - P[np.roll(T, -1, 1)], axis=2)
            e2 = np.linalg.norm(U - np.roll(U, -1, 1), axis=2)
            r = e2 / np.maximum(e3, 1e-9)
            say('   조각 %d: 세모 %d  크기 %.2f x %.2f m  뒤집힘 %d  넓이 %.3f  늘어남 %.2f~%.2f' % (k, len(t), *np.ptp(q, axis=0), (a2 <= 0).sum(), a2.sum() / 2 / a3, *np.percentile(r, [2, 98])))
    return o, g


def grid(p, m, rcut=0.36, ccut=0.36):
    """줄마다 점이 m개씩인 조각(sweep, loft, ribbon)의 펼친 자리: 면마다 (k,2), 마구리는 None. 너무 길면 도막 냄."""
    co = p.co
    n = len(co) // m
    G = co[:n * m].reshape(n, m, 3)
    c = np.r_[0, np.cumsum(np.linalg.norm(G - np.roll(G, -1, 1), axis=2).mean(0))]
    r = np.r_[0, np.cumsum(np.linalg.norm(G - np.roll(G, -1, 0), axis=2).mean(1))]
    kc, kr = max(1, int(np.ceil(c[-2] / ccut))), max(1, int(np.ceil(r[-2] / rcut)))
    pc, pr = c[-1] / kc, r[-1] / kr
    o = []
    for f in p.faces:
        if len(f) > 4 or max(f) >= n * m:
            o.append(None)
            continue
        i, j = np.array(f) // m, np.array(f) % m
        if len(set(i.tolist())) < 2 or len(set(j.tolist())) < 2:
            o.append(None)
            continue
        if j.max() - j.min() > 1:
            j = np.where(j == 0, m, j)
        if i.max() - i.min() > 1:
            i = np.where(i == 0, n, i)
        a = int((c[j].min() + 1e-9) / pc) if kc > 1 else 0             # 도막마다 멀찍이 떼어 놓음
        b = int((r[i].min() + 1e-9) / pr) if kr > 1 else 0
        o.append(np.stack([c[j] + a * 1.0, r[i] + b * 1.0], 1))
    return o


def soft(p, up=(0, 1)):
    """원판 꼴의 조각(주머니, 덮개)을 늘어나지 않게 펼친 자리. 처음은 x, y를 그대로."""
    T = np.array([(f[0], f[i], f[i + 1]) for f in p.faces for i in range(1, len(f) - 1)])
    uv = arap(p.co, T, p.co[:, :2])
    g = np.linalg.lstsq(np.c_[uv, np.ones(len(uv))], p.co[:, 1], rcond=None)[0][:2]
    t = np.arctan2(g[0], g[1])
    uv = uv @ np.array([[np.cos(t), np.sin(t)], [-np.sin(t), np.cos(t)]]) * [1, -1]
    return [uv[list(f)] for f in p.faces]


def turns(uvc):
    """세모의 자리(m,3,2)를 왼쪽으로 도는 쪽으로 맞춤(거울로 보이지 않게): 조각마다 뒤집을지."""
    a, b, c = uvc[:, 0], uvc[:, 1], uvc[:, 2]
    return (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0])


# ================================================================ 채워 넣기
@njit(cache=True)
def _mask(tri, W, H, pad):
    """세모들이 지나는 칸(테두리로 pad칸)."""
    m = np.zeros((H, W), np.uint8)
    for t in range(len(tri)):
        ax, ay, bx, by, cx, cy = tri[t, 0, 0], tri[t, 0, 1], tri[t, 1, 0], tri[t, 1, 1], tri[t, 2, 0], tri[t, 2, 1]
        x0, x1 = max(0, int(np.floor(min(ax, bx, cx)))), min(W - 1, int(np.floor(max(ax, bx, cx))))
        y0, y1 = max(0, int(np.floor(min(ay, by, cy)))), min(H - 1, int(np.floor(max(ay, by, cy))))
        s = 1.0 if (bx - ax) * (cy - ay) - (by - ay) * (cx - ax) >= 0 else -1.0
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                ok = True                      # 칸과 세모가 닿는지: 세 변의 바깥에 칸이 온통 있으면 닿지 않음
                for k in range(3):
                    if k == 0:
                        px, py, qx, qy = ax, ay, bx, by
                    elif k == 1:
                        px, py, qx, qy = bx, by, cx, cy
                    else:
                        px, py, qx, qy = cx, cy, ax, ay
                    ex, ey = (qx - px) * s, (qy - py) * s
                    # 칸의 네 모서리 가운데 가장 안쪽
                    gx = x + (0.0 if ey > 0 else 1.0)
                    gy = y + (1.0 if ex > 0 else 0.0)
                    if ex * (gy - py) - ey * (gx - px) < 0:
                        ok = False
                        break
                if ok:
                    m[y, x] = 1
    if pad:
        o = m.copy()
        for y in range(H):
            for x in range(W):
                if m[y, x]:
                    for j in range(max(0, y - pad), min(H, y + pad + 1)):
                        for i in range(max(0, x - pad), min(W, x + pad + 1)):
                            o[j, i] = 1
        return o
    return m


@njit(cache=True)
def _seek(occ, ys, xs, h, w, y0):
    """빈자리 가운데 가장 위(같으면 왼쪽). ys, xs: 섞어 둔 칸들."""
    S = occ.shape[0]
    n = len(ys)
    for y in range(y0, S - h + 1):
        x = 0
        while x <= S - w:
            hit = False
            for k in range(n):
                if occ[y + ys[k], x + xs[k]]:
                    hit = True
                    break
            if not hit:
                return y, x
            x += 1
    return -1, -1


def fill(charts, SIZE, cell=4, pad=1, tpu=None, goal=0.995, tries=9, say=None, turn=(0, 1, 2, 3)):
    """charts: (m,3,2) 자리(m)들. -> ([(돌림 수, 옮김 px)], m마다 픽셀). 모두 들어가는 가장 촘촘한 눈금을 찾음. 자리는 place()로."""
    A = sum(np.abs(turns(c)).sum() / 2 for c in charts)
    S = SIZE // cell
    lo, hi, best = None, None, None
    first = tpu = tpu or SIZE * np.sqrt(0.70 / A)
    rng = np.random.default_rng(3)
    for go in range(tries):
        occ = np.zeros((S, S), np.uint8)
        sz = [np.ptp(c.reshape(-1, 2), axis=0) for c in charts]
        order = sorted(range(len(charts)), key=lambda i: -(max(sz[i]) * 0.6 + min(sz[i])))
        out, ok, low = [None] * len(charts), True, {}
        for i in order:
            c = charts[i] * tpu / cell
            q = None
            for r in turn:
                d = c
                for _k in range(r):
                    d = np.stack([-d[..., 1], d[..., 0]], -1)
                o = d.reshape(-1, 2).min(0) - 1 - pad
                d = d - o
                w, h = (np.ceil(d.reshape(-1, 2).max(0)) + 1 + pad).astype(int)
                if w > S or h > S:
                    continue
                m = _mask(d, w, h, pad)
                ys, xs = np.nonzero(m)
                k = rng.permutation(len(ys))
                key = (min(w, h) // 2, max(w, h) // 2)
                y, x = _seek(occ, ys[k], xs[k], h, w, low.get(key, 0))
                if y >= 0 and (q is None or (y + h * 0.5, x) < q[0]):
                    q = ((y + h * 0.5, x), y, x, r, o, m)
            if q is None:
                ok = False
                break
            _, y, x, r, o, m = q
            occ[y:y + m.shape[0], x:x + m.shape[1]] |= m
            out[i] = (r, (np.array([x, y]) - o) * cell)
        if say:
            say('  채우기 %.0f px/m %s 찬 곳 %.2f' % (tpu, '들어감' if ok else '넘침', occ.mean()))
        if ok:
            best, lo = (out, tpu), tpu
        else:
            hi = tpu
        if lo and hi:
            if hi / lo < 1.012:
                break
            tpu = (lo * hi) ** 0.5
        else:
            tpu = tpu * (1.05 if ok else 0.94 if tpu < first * 0.75 or go < 2 else 0.88)
    return best


def place(uv, to, tpu):
    """펼친 자리(m) -> 그림의 자리(px)."""
    r, o = to
    d = uv * tpu
    for _ in range(r):
        d = np.stack([-d[..., 1], d[..., 0]], -1)
    return d + o


if __name__ == '__main__':
    # 스스로 살피기: 반 원통과 둥근 천을 펼쳐 봄
    t, z = np.meshgrid(np.linspace(0, np.pi, 31), np.linspace(0, .5, 26), indexing='ij')
    V = np.stack([np.cos(t) * .1, np.sin(t) * .1, z], -1).reshape(-1, 3)
    F = np.array([q for i in range(30) for j in range(25) for q in ((i * 26 + j, (i + 1) * 26 + j, (i + 1) * 26 + j + 1), (i * 26 + j, (i + 1) * 26 + j + 1, i * 26 + j + 1))])
    s = Split(V, F).by(lambda p: p[:, 2] - .3).by(lambda p: p[:, 0], [0])
    print('무리', np.unique(s.lab, return_counts=True), '점', len(V), len(s.V))
    uv, g = sheet(s.V, s.F, s.lab, s.V[:, 2], print)
    r = fill([uv[g == k] for k in range(g.max() + 1)], 1024, say=print)
