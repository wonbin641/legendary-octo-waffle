"""What the fine carving looks like, brought onto the game skin's picture.  fine(): how shut in each of its points is (near, and
   far), how it bulges, what it is made of; texels(size): for each spot of the picture the place on the carving it shows."""
import numpy as np, numba as nb, time, sys, clay, form, sculpt, look as L, grow, low
from concurrent.futures import ThreadPoolExecutor
from place import WK
KIND = sculpt.KIND
def carving():
    """the carving and his fangs, one mesh -> V, F, what, who, along the fang"""
    z = np.load(WK + 'skin_12.npz'); V, F, what, who = (z[k] for k in ('V', 'F', 'what', 'who')); T, TF, _, a = form.teeth(26, 22); n = len(V); return np.concatenate([V, T.astype(np.float32)]), np.concatenate([F, (TF + n).astype(np.int32)]), np.concatenate([what, np.full(len(T), KIND['fang'], np.uint8)]), np.concatenate([who, np.zeros(len(T), who.dtype)]), np.concatenate([np.zeros(n, np.float32), a.astype(np.float32)])
@nb.njit(cache=True)
def _round(F, X, n):
    """each point's neighbours' mean"""
    s = np.zeros_like(X); c = np.zeros(len(X), np.float32)
    for t in range(len(F)):
        a, b, d = F[t]
        for k in range(X.shape[1]): s[a, k] += X[b, k] + X[d, k]; s[b, k] += X[a, k] + X[d, k]; s[d, k] += X[a, k] + X[b, k]
        c[a] += 2; c[b] += 2; c[d] += 2
    for i in range(len(X)):
        for k in range(X.shape[1]): s[i, k] = s[i, k] / c[i] if c[i] > 0 else X[i, k]
    return s
def even(F, X, times): 
    for _ in range(times): X = .5 * X + .5 * _round(F, X, len(X))
    return X
def fine(rays=14):
    t = time.time(); V, F, what, who, fa = carving(); N = L.normals(V, F).astype(np.float32); import pickle; pl = pickle.load(open(WK + 'plan.pkl', 'rb')); pv, pf = grow.pieces(dict(pl, arms=[a for a in pl['arms'] if a[5] != 'c'])); s = L.Scene(np.concatenate([V, pv]), np.concatenate([F, pf + len(V)]), N=np.zeros((1, 3))); print('scene %.0f s' % (time.time() - t))
    def one(k):
        a = k * 250000; o = V[a:a + 250000]; n = N[a:a + 250000]; rng = np.random.default_rng(k); near = np.zeros(len(o), np.float32); far = np.zeros(len(o), np.float32); e = o + n * .006
        for _ in range(rays): d = rng.normal(size=(len(o), 3)).astype(np.float32); d /= np.linalg.norm(d, axis=1, keepdims=True); d = n + d * .98; d /= np.linalg.norm(d, axis=1, keepdims=True); r = s.sc.run(e, d, output=1, dists=np.full(len(o), 1.1, np.float32)); t_ = np.where(r['primID'] >= 0, r['tfar'], 9.); near += np.clip(t_ / .16, 0, 1); far += np.clip(t_ / 1.1, 0, 1)
        return near / rays, far / rays
    with ThreadPoolExecutor(4) as ex: R = list(ex.map(one, range((len(V) + 249999) // 250000)))
    near, far = np.concatenate([r[0] for r in R]), np.concatenate([r[1] for r in R]); print('shade %.0f s' % (time.time() - t)); g0 = form.load(); deep = clay.sample(g0.a, g0.o, g0.h, V.astype(float), .45)
    meat = np.array([0, .95, 0, .5, 0, .05, 0, 0, .35, 0, .25, 0, 0], np.float32)[what]; meat = np.where(what == 0, np.clip((-deep - .02) / .05, 0, 1), meat); body = np.isin(what, (6, 7, 9)).astype(np.float32); bone = np.array([0, 0, 0, 0, 0, .8, 0, .35, 0, 0, 0, 0, 0], np.float32)[what]; k = what.astype(np.int64) * 100003 + who; a, b = np.modf(np.sin(k * 12.9898) * 43758.5453)[0], np.modf(np.sin(k * 78.233 + 1.7) * 12543.123)[0]
    X = even(F, np.stack([near, far, meat, body, bone, np.abs(a), np.abs(b), (what == 3).astype(float)], 1).astype(np.float32), 3); m = even(F, V.copy(), 5); bulge = ((V - m) * N).sum(1) / .012; np.savez(WK + 'fine.npz', N=N, X=X.astype(np.float16), bulge=np.clip(even(F, bulge[:, None].astype(np.float32), 1)[:, 0], -3, 3).astype(np.float16), deep=deep.astype(np.float16)); print('%.0f s' % (time.time() - t))
@nb.njit(parallel=True, cache=True)
def raster(U, F, S):
    """which triangle covers each spot, and how it lies in it (his picture's rows from the top)"""
    T = np.full((S, S), -1, np.int32); A = np.zeros((S, S, 2), np.float32); n = 32
    for s in nb.prange(n):
        r0, r1 = S * s // n, S * (s + 1) // n
        for t in range(len(F)):
            a, b, c = U[F[t, 0]], U[F[t, 1]], U[F[t, 2]]; y0 = max(r0, int(np.floor(min(a[1], b[1], c[1]) - 1))); y1 = min(r1 - 1, int(np.ceil(max(a[1], b[1], c[1]) + 1)))
            if y0 > y1: continue
            x0 = max(0, int(np.floor(min(a[0], b[0], c[0]) - 1))); x1 = min(S - 1, int(np.ceil(max(a[0], b[0], c[0]) + 1))); d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
            if abs(d) < 1e-12: continue
            for y in range(y0, y1 + 1):
                for x in range(x0, x1 + 1):
                    px, py = x + .5 - a[0], y + .5 - a[1]; v = (px * (c[1] - a[1]) - (c[0] - a[0]) * py) / d; w = ((b[0] - a[0]) * py - px * (b[1] - a[1])) / d
                    if v >= 0 and w >= 0 and v + w <= 1: T[y, x] = t; A[y, x, 0] = v; A[y, x, 1] = w
                    elif T[y, x] < 0:
                        # a rim one spot wide round every piece
                        v = max(0., min(1., v)); w = max(0., min(1. - v, w)); qx = a[0] + v * (b[0] - a[0]) + w * (c[0] - a[0]) - x - .5; qy = a[1] + v * (b[1] - a[1]) + w * (c[1] - a[1]) - y - .5
                        if qx * qx + qy * qy < 1.3: T[y, x] = t; A[y, x, 0] = v; A[y, x, 1] = w
    return T, A
def frame(V, F, N, uv):
    """each point's own way along the picture (tangent) and which way round the other goes"""
    e1, e2 = V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]; a, b = uv[F[:, 1]] - uv[F[:, 0]], uv[F[:, 2]] - uv[F[:, 0]]; d = a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]; s = np.where(np.abs(d) < 1e-14, 0, 1 / np.where(np.abs(d) < 1e-14, 1, d))[:, None]; tu, tv = (e1 * b[:, 1:2] - e2 * a[:, 1:2]) * s, (e2 * a[:, 0:1] - e1 * b[:, 0:1]) * s; w = np.linalg.norm(np.cross(e1, e2), axis=1, keepdims=True); l = np.linalg.norm(tu, axis=1, keepdims=True); tu = tu / np.maximum(l, 1e-9); tv = tv / np.maximum(np.linalg.norm(tv, axis=1, keepdims=True), 1e-9); T, B = np.zeros_like(V), np.zeros_like(V)
    for k in range(3):
        for c in range(3): T[:, c] += np.bincount(F[:, k], tu[:, c] * w[:, 0], len(V)); B[:, c] += np.bincount(F[:, k], tv[:, c] * w[:, 0], len(V))
    T = T - N * (T * N).sum(1, keepdims=True); l = np.linalg.norm(T, axis=1, keepdims=True); alt = np.cross(N, [.3, .2, .93]); T = np.where(l > 1e-9, T / np.maximum(l, 1e-9), alt / np.linalg.norm(alt, axis=1, keepdims=True)); q = np.sign((np.cross(N, T) * B).sum(1)); q[q == 0] = 1; return T, q
def texels(size=4096):
    t = time.time(); z = np.load(WK + 'uv.npz'); V, F, N, uv = z['V'].astype(float), z['F'], z['N'].astype(float), z['uv']; Tn, q = frame(V, F, N, uv * [1, 1]); np.savez(WK + 'frame.npz', T=Tn.astype(np.float32), q=q.astype(np.float32)); T, A = raster((uv * size).astype(np.float64), F, size); m = np.flatnonzero(T.ravel() >= 0); f = F[T.ravel()[m]]; b = A.reshape(-1, 2)[m]; b = np.c_[1 - b.sum(1), b].astype(np.float32); print('spots', len(m), '%.2f of the picture' % (len(m) / size / size), '%.0f s' % (time.time() - t))
    mix = lambda X: (X[f].astype(np.float32) * b[..., None]).sum(1); nrm = lambda X: X / np.maximum(np.linalg.norm(X, axis=1, keepdims=True), 1e-9); P, Nl, Tl = mix(V), nrm(mix(N)), mix(Tn); ql = q[f[:, 0]].astype(np.float32); Tl = nrm(Tl - Nl * (Tl * Nl).sum(1, keepdims=True)); tooth = z['tooth'][f[:, 0]]
    CV, CF, what, who, fa = carving(); fz = np.load(WK + 'fine.npz'); s = L.Scene(CV, CF, N=np.zeros((1, 3))); print('scene %.0f s' % (time.time() - t)); X = np.c_[fz['X'], fz['bulge'], fz['deep'], fa].astype(np.float32); NF = fz['N']; n = len(m); Q = np.empty((n, 3), np.float32); Nh = np.empty((n, 3), np.float32); Xh = np.empty((n, X.shape[1]), np.float32); Kh = np.empty(n, np.uint8); ok_ = np.zeros(n, bool); step = 400000
    def one(k):
        i = slice(k * step, (k + 1) * step); p, nl = P[i], Nl[i]; g = np.zeros(len(p), np.int64); best = np.full(len(p), -1, np.int64); bu = np.zeros(len(p)); bv = np.zeros(len(p)); todo = np.arange(len(p))
        for off, reach in ((.035, .40), (.09, .5), (.012, .4), (.0, .5), (.18, .7)):
            if not len(todo): break
            r = s.sc.run((p[todo] + nl[todo] * off).astype(np.float32), (-nl[todo]).astype(np.float32), output=1, dists=np.full(len(todo), reach, np.float32)); h = r['primID']; ok = h >= 0; c = CF[np.where(ok, h, 0)]; gn = np.cross(CV[c[:, 1]] - CV[c[:, 0]], CV[c[:, 2]] - CV[c[:, 0]]); ok &= (gn * nl[todo]).sum(1) > 0; ok &= (what[c[:, 0]] == KIND['fang']) == tooth[i][todo]; j = todo[ok]; best[j] = h[ok]; bu[j] = r['u'][ok]; bv[j] = r['v'][ok]; todo = todo[~ok]
        ok = best >= 0; c = CF[np.where(ok, best, 0)]; w = np.c_[1 - bu - bv, bu, bv].astype(np.float32); Q[i] = np.where(ok[:, None], (CV[c] * w[..., None]).sum(1), p); Nh[i] = np.where(ok[:, None], nrm((NF[c] * w[..., None]).sum(1)), nl); Xh[i] = (X[c] * w[..., None]).sum(1); Kh[i] = what[c[np.arange(len(c)), w.argmax(1)]]; ok_[i] = ok
    with ThreadPoolExecutor(4) as ex: list(ex.map(one, range((n + step - 1) // step)))
    print('found %.4f' % ok_.mean(), 'off by %.1f cm, 99%% %.1f cm' % (np.median(np.linalg.norm(Q - P, axis=1)) * 100, np.percentile(np.linalg.norm(Q - P, axis=1), 99) * 100), '%.0f s' % (time.time() - t))
    for k, a in dict(m=m, Q=Q, N=Nh, X=Xh.astype(np.float16), K=Kh, Nl=Nl.astype(np.float32), Tl=Tl.astype(np.float32), ql=ql, ok=ok_).items(): np.save(WK + 'tx_%s.npy' % k, a)
    print('%.0f s' % (time.time() - t))
if __name__ == '__main__': dict(fine=fine, texels=lambda: texels(int(sys.argv[2]) if len(sys.argv) > 2 else 4096))[sys.argv[1]]()
