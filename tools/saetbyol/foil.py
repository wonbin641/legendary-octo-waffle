"""날개를 짓는 함수들(두 드론이 함께 씀): 닫힌 상자, 둥근 코가 달린 조종면, 틈을 덮는 판."""
import math
import numpy as np
from hold import *

GAP = 0.010                        # 조종면 앞의 틈


def spread(a, b, step, at=()):
    n = max(1, int(round((b - a) / step)))
    x = np.concatenate([np.linspace(a, b, n + 1), [v for v in at if a < v < b]])
    return np.unique(np.round(x, 5))


def tipx(w, a, step):
    """끝까지: 둥글게 얇아지는 곳은 촘촘히."""
    e = w.tipe
    t = w.L - e * (1 - np.sin(np.linspace(0, math.pi / 2, 12))) - 0.0004
    c = [w.L - w.tip[0][0] * k for k in (1.0, 0.75, 0.5, 0.3)] + [w.L - w.tip[1][0] * k for k in (1.0, 0.6)]
    x = np.concatenate([spread(a, w.L - e, step), t[1:], [v for v in c if a < v < w.L - e]])
    x = np.unique(np.round(x, 5))
    return x[np.concatenate([[True], np.diff(x) > 0.002])]


def front(n):
    """앞전 쪽이 촘촘한 0..1."""
    return np.linspace(0, 1, n) ** 2.1


def box_(w, xs, cu, cl, n=30, dip=None):
    """앞전에서 윗면 cu, 아랫면 cl까지의 닫힌 덩어리. dip(c): 윗면을 낮출 깊이."""
    u, l = cu * front(n), cl * front(n)
    if dip:
        u = np.unique(np.concatenate([u, dip[0]]))
        l = cl * front(len(u))
    R = [np.vstack([w.at(x, u[::-1], 1, -(dip[1](u[::-1]) if dip else 0.0)), w.at(x, l[1:], -1)]) for x in xs]
    return loft(R, smooth=34)


def rear(w, xs, H, tuck=None, n=11):
    """둥근 코가 달린 조종면. tuck: (비율, 깊이) 윗면의 앞쪽이 고정판 아래로 들어가는 자리."""
    R = []
    for x in xs:
        k = float(w.c(x))
        a = H + GAP / k
        if tuck is None:
            t, u = w.at(x, a, 1), w.at(x, a, -1)
            r = np.linalg.norm(t - u) / 2
            q = min(0.9 * r, 0.10 * k)
            th = np.linspace(math.pi / 2, -math.pi / 2, 9)
            c1 = a + q / k
            t, u = w.at(x, c1, 1), w.at(x, c1, -1)
            m, v = (t + u) / 2, (t - u) / 2
            nose = m - np.outer(np.cos(th), w.B) * q + np.outer(np.sin(th), v)
            s = np.linspace(0, 1, n)[1:]
            up, lo = w.at(x, c1 + (1 - c1) * s, 1), w.at(x, c1 + (1 - c1) * s, -1)
            R.append(np.vstack([up[::-1], nose, lo]))
        else:
            c0, d = tuck
            s = np.linspace(0, 1, 7)
            up = w.at(x, 1 + (c0 - 1) * s, 1)
            st = [w.at(x, c0 - e, 1, -d)[None] for e in (0.001, 0.025, 0.055)]
            U, L = st[-1][0], w.at(x, a + 0.004, -1)
            t = np.linspace(0, 1, 9)[1:-1, None]
            p1, p2 = U - w.B * 0.10 * k - w.N * 0.004, L - w.B * 0.035 * k + w.N * 0.045 * k
            nose = (1 - t) ** 3 * U + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t * t * p2 + t ** 3 * L
            lo = w.at(x, a + 0.004 + (1 - a - 0.004) * np.linspace(0, 1, 13), -1)
            R.append(np.vstack([up] + st + [nose, lo]))
    return loft(R, smooth=34)


def lip(b, w, xs, c0, c1, side, skin, mat, bone, th=0.0016):
    """틈을 덮는 얇은 판의 끝."""
    c = np.linspace(0, 1, 4)
    k = [c0 + (c1 / float(w.c(x)) + 0.0) * c if c1 > 0 else c0 + c * 0 for x in xs]
    O = np.array([w.at(x, q, side, 0.0004) for x, q in zip(xs, k)])
    I = np.array([w.at(x, q, side, -th) for x, q in zip(xs, k)])
    b.both(shell(O, I, 30), mat, bone, skin=skin)


def prism_y(poly, y0, y1):
    """위에서 본 다각형(x, z)을 y0에서 y1(z의 함수여도 됨)까지."""
    q = np.array(poly, float)
    t = y1(q[:, 1]) if callable(y1) else np.full(len(q), y1)
    return solid(loft([np.column_stack([q[:, 0], np.full(len(q), y0), q[:, 1]]), np.column_stack([q[:, 0], t, q[:, 1]])], smooth=30))


def face_to(p, d):
    n = np.zeros(3)
    for f in p.faces:
        n += np.cross(p.co[f[1]] - p.co[f[0]], p.co[f[2]] - p.co[f[0]])
    if n @ np.asarray(d, float) < 0:
        p.faces = [f[::-1] for f in p.faces]
    return p


def out_from(p, c):
    s = 0.0
    for f in p.faces:
        n = np.cross(p.co[f[1]] - p.co[f[0]], p.co[f[2]] - p.co[f[0]])
        s += n @ (p.co[list(f)].mean(0) - c)
    if s < 0:
        p.faces = [f[::-1] for f in p.faces]
    return p


def clip(poly, k, v, keep):
    """볼록한 다각형을 축 k의 값 v에서 잘라 냄. keep이 +1이면 큰 쪽을 남김."""
    q, out = [np.array(p, float) for p in poly], []
    for a, b in zip(q, q[1:] + q[:1]):
        s, t = (a[k] - v) * keep, (b[k] - v) * keep
        if s >= 0:
            out.append(a)
        if s * t < 0:
            out.append(a + (b - a) * s / (s - t))
    return np.array(out)
