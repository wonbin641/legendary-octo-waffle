"""손가락을 쥔 것에 닿을 때까지 접습니다. 마디마다의 손바닥 쪽 살이 물건의 겉에 닿고 파고들지 않게(최소 제곱).

물건은 겉까지의 거리를 주는 함수입니다: 손잡이(둥근 네모 기둥), 무전기(둥근 상자), 쌍안경(둥근 통 둘), 사수의 어깨(몸 + 옷 두께)."""
import numpy as np
from scipy.optimize import least_squares
from scipy.spatial import cKDTree
import form
import man
import poses
from man import rot
from poses import unit


def normals(V, F):
    T = np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]])
    n = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]])
    o = np.zeros_like(V)
    for k in range(3):
        np.add.at(o, T[:, k], n)
    return o / np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-12)


# ---------------------------------------------------------------- 물건
def bar(c, R, hx, hz, half, e=2.5):
    """R의 열: 가로, 축, 앞. 둥근 네모 기둥(반지름 hx, hz)."""
    def f(p):
        q = (p - c) @ R
        k = ((np.abs(q[:, 0]) / hx) ** e + (np.abs(q[:, 2]) / hz) ** e) ** (1 / e)
        r = np.hypot(q[:, 0], q[:, 2])
        d = r * (1 - 1 / np.maximum(k, 1e-6))
        return np.where(np.abs(q[:, 1]) > half, np.maximum(d, np.abs(q[:, 1]) - half), d)
    return f


def block(c, R, h, r=0.006):
    h = np.asarray(h) - r
    def f(p):
        q = np.abs((p - c) @ R) - h
        return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0) - r
    return f


def rods(parts):
    def f(p):
        d = np.full(len(p), 9.0)
        for a, b, r in parts:
            t = np.clip((p - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
            d = np.minimum(d, np.linalg.norm(p - a - t[:, None] * (b - a), axis=1) - r)
        return d
    return f


def body(V, N, thick):
    t = cKDTree(V)
    def f(p):
        d, i = t.query(p, k=4)
        w = 1 / np.maximum(d, 1e-4) ** 2
        w /= w.sum(1, keepdims=True)
        return (((p[:, None] - V[i]) * N[i]).sum(2) * w).sum(1) - thick
    return f


# ---------------------------------------------------------------- 접기
def close(ps, p, e, thing, tip=1.0, base=None, thumb=(0.0, 0.0, 0.0), stiff=0.0, off=None):
    """-> {뼈 이름: 3x3}. base: 손가락마다의 처음 굽힘(rad), tip: 끝마디가 닿으려는 힘, off: 엄지가 넘어가면 안 되는 것까지의 거리."""
    m = ps.m
    F = man.read()[2][man.read()[4]['body']]
    N0 = normals(m.V[:man.NB], F)
    h = ps.h[e]
    _, a, n, f = ps.hand(ps.G(np.zeros(poses.N)), e)
    K = unit(np.cross(f, n))                  # +돌면 손가락이 손바닥 쪽으로
    out = {}
    T0 = ps.turns(p)
    for g in range(1, 6):
        B = ['finger%d-%d%s' % (g, k, e) for k in (1, 2, 3)]
        I = [m.i[b] for b in B]
        w = m.X[:man.NB][:, I]
        own = np.nonzero(w.sum(1) > 0.5)[0]
        seg = np.argmax(w[own], 1)
        d = [unit(m.T[i] - m.H[i]) for i in I]
        if g == 1:
            ax = unit(np.cross(d[1], d[2])) if np.linalg.norm(np.cross(d[1], d[2])) > 0.03 else K
            if np.cross(ax, d[1]) @ (n * 0.6 + a * 0.4) < 0:
                ax = -ax
        else:
            ax = unit(K - d[0] * (K @ d[0]))
        pad = np.cross(ax, np.array(d)[seg])  # 살이 있는 쪽
        onpad = (N0[own] * pad).sum(1) > 0.25
        q0 = np.zeros(6)
        if g == 1:
            q0[:3] = thumb
            q0[3:5] = 0.25, 0.25
        else:
            q0[0], q0[3], q0[4] = base[g - 2] if base is not None else (0.75, 0.85, 0.5)

        def turn(q):
            if g == 1:
                r = {B[0]: rot(q[:3]), B[1]: rot(ax * q[3]), B[2]: rot(ax * q[4])}
            else:
                r = {B[0]: rot(n * q[1]) @ rot(ax * q[0]), B[1]: rot(ax * q[3]), B[2]: rot(ax * q[4])}
            return r

        def res(q):
            G = ps.m.pose({**T0, **turn(q)}, p[poses.AT['move']])
            V = m.skin(G, m.V[own], m.X[own])
            s = thing(V) * 1000              # mm
            o = [np.maximum(0, -s - 0.6) * 0.55]
            for k in range(3):
                j = (seg == k) & onpad
                v = np.sort(s[j])[:max(3, j.sum() // 6)].mean()
                o.append([np.clip(v, -20, 25) * (0.16, 0.42, 0.50 * tip)[k]])
            lo, hi = (0.0, 1.75) if g > 1 else (-0.15, 1.1)
            o.append([max(0, lo - q[3]) * 9, max(0, q[3] - hi) * 9, max(0, lo - q[4]) * 9, max(0, q[4] - 1.25) * 9, max(0, -0.25 - q[0]) * 9 if g > 1 else 0.0, max(0, q[0] - 1.6) * 9 if g > 1 else 0.0])
            o.append([(q[4] - 0.62 * q[3]) * 0.9, (q[1] * 2.2 if g > 1 else 0.0)] + (list((q[:3] - np.array(thumb)) * 1.1) if g == 1 else [(q[3] - 1.05 * q[0]) * 0.35]))
            o.append((q - q0) * stiff)
            if off is not None and g == 1:
                o.append(np.maximum(0, -off(V) * 1000) * 0.45)
            return np.concatenate([np.ravel(x) for x in o])
        r = least_squares(res, q0, max_nfev=60, x_scale=0.3, diff_step=1e-3)
        out.update(turn(r.x))
    return out


def frame(up, side):
    """축(열 1)과 옆(열 0)에서 돌림 3x3."""
    y = unit(up)
    x = unit(side - y * (side @ y))
    return np.stack([x, y, np.cross(x, y)], 1)


RADIO = np.array([0.0290, 0.0640, 0.0175])   # 무전기의 반(너비, 길이, 두께)


def radio_at(ps, G):
    """무전기의 자리: (가운데, 돌림: 열이 너비, 길이, 앞면이 보는 쪽=입)."""
    k, ax, pn, f = ps.hand(G, '.L')
    c = k + pn * (poses.PALM[0] + 0.004) + f * (poses.PALM[1] + 0.004)
    return c, np.stack([np.cross(ax, pn), ax, pn], 1)


def fingers(name, p, ps, gun=None):
    G = ps.G(p)
    if name == 'aim':
        _, R = poses.lift(form.EYE, poses.E0)
        S = R @ np.stack([np.array([1.0, 0, 0]), form.GAXIS, np.cross([1.0, 0, 0], form.GAXIS)], 1)
        o = {}
        for e, g in (('.L', 0), ('.R', 1)):
            c, _ = poses.lift(form.GRIPS[g], poses.E0)
            o.update(close(ps, p, e, bar(c, S, 0.0160, 0.0215, 0.062)))
        return o
    if name == 'radio':
        c, R = radio_at(ps, G)
        o = close(ps, p, '.L', block(c, R, RADIO), base=[(0.45, 0.75, 0.5)] * 4)
        gp, gg = gun
        V = gp.m.skin(gg)[:man.NB]
        F = man.read()[2][man.read()[4]['body']]
        k = (V[:, 1] > 0.8) & (np.linalg.norm(V - ps.hand(G, '.R')[0], axis=1) < 0.3)
        N = normals(V, F)
        o.update(close(ps, p, '.R', body(V[k], N[k], 0.014), base=[(0.30, 0.34, 0.2), (0.34, 0.36, 0.2), (0.34, 0.34, 0.2), (0.28, 0.32, 0.2)], stiff=9.0))
        return o
    c, R = poses.binocular(G, ps)
    a = lambda s, z: c + R @ np.array([s * 0.036, -0.006, z])
    nose = lambda q: (q - c) @ R[:, 2] - 0.036    # (엄지는 코와 마스크 앞에 둠)
    o = {}
    for e, s in (('.L', 1), ('.R', -1)):
        o.update(close(ps, p, e, rods([(a(s, 0.0), a(s, 0.115), 0.0300)]), base=[(0.55, 0.65, 0.40)] * 4, stiff=1.5, off=nose))
    return o


def load(name, ps=None):
    """저장한 자세: (Poser, 뼈마다의 4x4)."""
    d = np.load(poses.path(name), allow_pickle=False)
    ps = ps or poses.Poser('gunner' if name == 'aim' else 'helper')
    t = ps.turns(d['p'])
    if 'fn' in d:
        t.update({str(b): r for b, r in zip(d['fn'], d['fr'])})
    return ps, ps.m.pose(t, d['p'][poses.AT['move']])


if __name__ == '__main__':
    import time
    t = time.time()
    ps, G = load('aim')
    gun = None
    for n in ('aim', 'radio', 'look'):
        d = np.load(poses.path(n))
        q = ps if n == 'aim' else poses.Poser('helper')
        o = fingers(n, d['p'], q, gun)
        np.savez(poses.path(n), p=d['p'], fn=np.array(list(o)), fr=np.array(list(o.values())))
        if n == 'aim':
            gun = load('aim', ps)
        print(n, '%.1f초' % (time.time() - t))
