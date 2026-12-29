"""Her lashes, hair by hair: thin tapering threads standing on the edge of each lid, the upper ones long and swept up and out, drawn
   together a little at their tips, the lower ones short and fine; they turn with the lid as it closes."""
import numpy as np, base as B, looks as LO
from scipy.interpolate import PchipInterpolator as PI
from scipy.spatial import cKDTree
from place import *
def edge(X, PL, ring, side, c, up):
    """the lid's front edge from the inner corner to the outer (points of the fine body), its upper or its lower half"""
    r = ring if side > 0 else LO.MIR[ring]; q = PL.tocsc(); idx = []
    for p in r: a, b = q.indptr[p], q.indptr[p + 1]; idx.append(q.indices[a:b][np.argmax(q.data[a:b])])
    idx = np.array(idx); P = X[idx]; x = (P[:, 0] - c[0]) * side; ia, ib = int(np.argmin(x)), int(np.argmax(x)); n = len(r); w1 = np.arange(ia, ia + (ib - ia) % n + 1) % n; w2 = np.arange(ia, ia - (ia - ib) % n - 1, -1) % n; k = w1 if (P[w1, 1].mean() > P[w2, 1].mean()) == up else w2; return idx[k], P[k]
def make(X, S, PL, lv=0, seed=5, NX=None):
    """-> points, triangles, shares along each (0 root .. 1 tip), the fine body's point each stands on, its lid's turn (radians, blink), which eye (+1, -1), upper"""
    z = np.load(W + 'head4.npz'); V = z['V'].astype(float); rb = float(z['rb']); n_up, n_lo, seg, fat = ((104, 32, 6, 1.0), (52, 18, 4, 1.9), (20, 0, 3, 3.8))[lv]; out = [[] for _ in range(7)]; base = 0
    for side in (1, -1):
        c = z['eye'] * [side, 1, 1]; near_ = np.flatnonzero(np.linalg.norm(X - c, axis=1) < .030); tree = cKDTree(X[near_]); a = S @ LO.lids(V, side, z['eye'], rb)[:S.shape[1]]; rg = np.random.default_rng(seed)   # (both eyes alike)
        for up, n in ((True, n_up), (False, n_lo)):
            idx, P = edge(X, PL, LO.MF, side, c, up); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; s /= s[-1]; f = PI(s, P); ang = PI(s, a[idx]); t = (np.arange(n) + .5 + rg.uniform(-.3, .3, n)) / n; t = .07 + .925 * t if up else .42 + .56 * t; nc = max(int(n / 4.6), 1); cl = np.round(t * nc) / nc
            for i in range(n):
                p0 = f(t[i]); o = B.unit((p0 - c)[None])[0]; T_ = B.unit((f(min(t[i] + .02, 1)) - f(max(t[i] - .02, 0)))[None])[0]; k = np.clip((t[i] - .05) / .8, 0, 1); fan = -.42 + 1.35 * k ** 1.3; upv = np.array([0, 1., 0]); tw = (cl[i] - t[i]) * (s[-1] and np.linalg.norm(P[-1] - P[0])) * .85
                if up: L = np.interp(k, [0, .25, .55, .8, 1], [.0020, .0044, .0066, .0080, .0078]) * rg.uniform(.72, 1.08) * (1 if t[i] < .96 else .8); d1 = B.unit((o * .95 + T_ * fan * .50 - upv * .06)[None])[0]; d2 = B.unit((o * .60 + T_ * fan * .74 + upv * (.44 + .50 * k))[None])[0]; q = [p0 - o * .0002, p0 + d1 * L * .42, p0 + d1 * L * .42 + d2 * L * .62 + T_ * tw]; wd = .000070
                else: L = (.0017 + .0021 * k) * rg.uniform(.70, 1.1); d1 = B.unit((o * .75 + T_ * fan * .70 - upv * .25)[None])[0]; d2 = B.unit((o * .35 + T_ * fan * 1.1 - upv * .50)[None])[0]; q = [p0 - o * .0001, p0 + d1 * L * .45, p0 + d1 * L * .45 + d2 * L * .6 + T_ * tw * .6]; wd = .000052
                u = np.linspace(0, 1, seg + 1)[:, None]; x = (1 - u) ** 2 * q[0] + 2 * u * (1 - u) * q[1] + u * u * q[2]
                if not up and NX is not None:   # (none lies in the skin below the lid: it goes out along it)
                    for _ in range(3): j_ = tree.query(x)[1]; h_ = ((x - X[near_][j_]) * NX[near_][j_]).sum(1); x = x + NX[near_][j_] * np.clip((.00008 + .00045 * u[:, 0]) - h_, 0, .003)[:, None] * (u > 0)
                g = np.gradient(x, axis=0); g = B.unit(g); e1 = B.unit(np.cross(g, o)); e2 = np.cross(g, e1); r = wd * fat * np.clip(1.05 - u ** 1.6, .10, 1); th = np.array([0, 1, 2]) * 2 * np.pi / 3 + .5; ring = x[:, None] + r[:, None] * (np.cos(th)[None, :, None] * e1[:, None] + np.sin(th)[None, :, None] * e2[:, None]); m = (seg + 1) * 3; j = np.arange(seg)[:, None] * 3 + np.arange(3)[None]; j2 = np.arange(seg)[:, None] * 3 + (np.arange(3)[None] + 1) % 3; tr = np.concatenate([np.stack([j, j2, j2 + 3], -1).reshape(-1, 3), np.stack([j, j2 + 3, j + 3], -1).reshape(-1, 3)]) + base
                near = idx[np.argmin(np.abs(s - t[i]))]
                for a_, b_ in zip(out, (ring.reshape(-1, 3), tr, np.repeat(u[:, 0], 3), np.full(m, near), np.full(m, float(ang(t[i]))), np.full(m, side), np.full(m, up))): a_.append(b_)
                base += m
    return [np.concatenate(a) for a in out]
