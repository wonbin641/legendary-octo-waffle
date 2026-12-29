"""Her suit: the body's surface drawn taut like cloth (small relief gone, hollows bridged, a millimetre and a half out), cut along the hems
   the pictures show, a bound edge all round each opening. -> w/suit.npz (points, triangles, normals, how far from the hem, weights' source)"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, time, scipy.sparse as sp, base as B, colour as C, grown as GR, hem as HM
from scipy.spatial import cKDTree
from place import *
OFF = .0015; ss = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))
def sub(F, keep):
    """the part of the net with these quads: its points' numbers, its quads"""
    q = F[keep]; u, i = np.unique(q, return_inverse=True); return u, i.reshape(q.shape)
def plate(X, E, free):
    """the free points laid as a thin plate would lie between the others: round, without any relief of their own"""
    n = len(X); i, j = E.T; l = np.maximum(np.linalg.norm(X[i] - X[j], axis=1), 1e-4); A = sp.coo_matrix((np.r_[1 / l, 1 / l], (np.r_[i, j], np.r_[j, i])), (n, n)).tocsr(); tl = np.bincount(np.r_[i, j], np.r_[l, l], n); L = sp.diags(2 / np.maximum(tl, 1e-9)) @ (A - sp.diags(np.asarray(A.sum(1)).ravel())); f = np.flatnonzero(free); near = np.unique(np.r_[f, A[f].indices]); ar = (tl / np.maximum(np.diff(A.indptr), 1)) ** 2; K = sp.diags(np.sqrt(ar[near])) @ L[near]; bo = ~free; H = (K[:, f].T @ K[:, f]).tocsc(); import scipy.sparse.linalg as sl; lu = sl.splu(H + 1e-9 * sp.identity(len(f)) * H.diagonal().mean()); o = X.copy(); Kb = K[:, np.flatnonzero(bo)]
    for c in range(3): o[f, c] = lu.solve(-K[:, f].T @ (Kb @ X[bo, c]))
    return o
def taut(X, F, s, MI=None, it=1500):
    """X where s > -30: the cloth's surface"""
    n = len(X); E = B.edges(F); w = ss(-22, -4, s); X0 = GR.fair(X, E, w * .9, .0062); N = B.normals(X0, B.tri(F)); y = X0[:, 1]; chest = (y > .16) & (y < .34) & (N[:, 2] > .2) & (np.abs(X0[:, 0]) > .03) & (s > 0); w2 = np.zeros(n)
    el = np.linalg.norm(X0[E[:, 0]] - X0[E[:, 1]], axis=1); ml = np.bincount(E.ravel(), np.repeat(el, 2), n) / np.bincount(E.ravel(), minlength=n)
    for sd in (1, -1): i = np.flatnonzero(chest & (X0[:, 0] * sd > 0)); a = X0[i[np.argsort(ml[i])[:40]]].mean(0); X0 = plate(X0, E, np.linalg.norm(X0 - a, axis=1) < .034); print('the finest of the net at', np.round(a * 1e3).tolist())
    mid = np.exp(-(X0[:, 0] / .045) ** 2) * ss(.12, .04, y) * ss(-.16, -.06, y); w2 = np.clip(w2 + mid, 0, 1) * w; X1 = GR.fair(X0, E, w2, .0165); back = np.exp(-(X0[:, 0] / .07) ** 2) * ss(.10, .03, y) * ss(-.17, -.10, y) * (N[:, 2] < .1) * w; X1 = GR.fair(X1, E, back, .024)
    for k_ in range(3): X1 = GR.fair(X1, E, w2, .0165)
    if MI is not None: X1 = (X1 + X1[MI] * [-1, 1, 1]) / 2
    N = B.normals(X1, B.tri(F)); L, A = HM.lap(F, n); u = np.flatnonzero(s > -28); Lu = L[u][:, u].tocsr(); off = OFF * ss(-3, 2, s[u]) - .0010 * ss(2, -6, s[u]); Xb = X1[u]; Nb = N[u]; Y_ = Xb + Nb * off[:, None]; free = ss(-2, 6, s[u]); d = off.copy()
    for k in range(it): Y_ = Y_ + .55 * (Lu @ Y_) * free[:, None]; d = np.clip(((Y_ - Xb) * Nb).sum(1), off, .030); Y_ = Xb + Nb * d[:, None]
    d = off + (d - off) * .92; O_ = X1.copy(); O_[u] = Xb + Nb * d[:, None]; g = np.zeros(n); g[u] = d; return O_, X1, g
def cut(V, T3, s, at):
    """triangles cut along s = at: new points on the crossed edges. V: every number a point carries (n, k), s among them. A point that lies on the line itself (s = at) is used as it is"""
    a = s[T3] - at; zero = np.abs(a) < 1e-9; pos = a >= 1e-9; neg = a <= -1e-9; same = ~pos.any(1) | ~neg.any(1); out = [T3[same]]; k1 = ~same & ~zero.any(1); k2 = ~same & zero.any(1); n = len(V)
    t = T3[k1]; p = pos[k1]; lone = np.where(p.sum(1) == 1, p.argmax(1), (~p).argmax(1)); r = np.arange(len(t)); A = t[r, lone]; Bv = t[r, (lone + 1) % 3]; Cv = t[r, (lone + 2) % 3]
    u2 = T3[k2]; z = zero[k2].argmax(1); r2 = np.arange(len(u2)); A2, B2, C2 = u2[r2, z], u2[r2, (z + 1) % 3], u2[r2, (z + 2) % 3]
    ed = np.r_[np.c_[A, Bv], np.c_[A, Cv], np.c_[B2, C2]]; es = np.sort(ed, 1); key = es[:, 0].astype(np.int64) * n + es[:, 1]; _, i0, inv = np.unique(key, return_index=True, return_inverse=True); e = es[i0]; w = ((at - s[e[:, 0]]) / (s[e[:, 1]] - s[e[:, 0]]))[:, None]; new = V[e[:, 0]] * (1 - w) + V[e[:, 1]] * w; m = len(t); P, Q, O = n + inv[:m], n + inv[m:2 * m], n + inv[2 * m:]
    out += [np.c_[A, P, Q], np.c_[P, Bv, Cv], np.c_[P, Cv, Q], np.c_[A2, B2, O], np.c_[A2, O, C2]]; return np.vstack([V, new]), np.vstack(out), np.r_[s, np.full(len(new), at)]
def loops(T3, on):
    """the closed lines of edges that only one triangle has, between points where `on`"""
    e = np.r_[T3[:, [0, 1]], T3[:, [1, 2]], T3[:, [2, 0]]]; n = T3.max() + 1; k = np.sort(e, 1) @ np.array([n, 1]); u, i, c = np.unique(k, return_index=True, return_counts=True); b = e[i[c == 1]]; b = b[on[b].all(1)]; nx = dict(b.tolist()); o = []
    while nx:
        a = next(iter(nx)); l = [a]
        while l[-1] in nx: l.append(nx.pop(l[-1]))
        o.append((np.array(l[:-1]) if l[-1] == l[0] else np.array(l), l[-1] == l[0]))
    return sorted(o, key=lambda q: -len(q[0]))
def smooth_loop(p, L=.012, closed=True):
    """a closed line resampled every 2 mm and its small waves taken out"""
    q = np.vstack([p, p[:1]]) if closed else p; t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; n = max(24, int(t[-1] / .002)); u = np.linspace(0, t[-1], n, endpoint=not closed); r = np.stack([np.interp(u, t, q[:, c]) for c in range(3)], 1); f = np.fft.rfft(r, axis=0); w = 2 * np.pi * np.arange(len(f)) / t[-1]; f *= np.exp(-(w * L) ** 2 / 2)[:, None]; return np.fft.irfft(f, n, axis=0)
if __name__ == '__main__':
    t0 = time.time(); z = np.load(W + 'whole2.npz'); X = z['X'].astype(float); F = z['F']; s = np.load(W + 'hem.npy').astype(float); MI = np.load(W + 'mirror2.npy'); Y_, X1, g = taut(X, F, s, MI); print('taut %.0f s' % (time.time() - t0), 'bridged most %.1f mm' % (g.max() * 1e3))
    # the hems drawn smooth: the distance from the smoothed lines takes the place of the field near them
    q = (s[F] > -20).any(1); T3 = B.tri(F[q]); V = np.c_[Y_, s]; V2, T2, s2 = cut(V, T3, s, 0.); keep = s2[T2].max(1) > 1e-6; lp = loops(T2[keep], np.abs(s2) < 1e-6); print('openings', [(len(l), c, np.round(V2[l][:, :3].mean(0), 3).tolist()) for l, c in lp]); ln = [smooth_loop(V2[l][:, :3], .010) for l, c in lp if c and len(l) > 40]; al = np.vstack(ln); d, i = cKDTree(al).query(Y_); tg = np.vstack([np.roll(l, -1, 0) - np.roll(l, 1, 0) for l in ln]); tg = B.unit(tg); N = B.normals(Y_, B.tri(F)); inw = np.cross(N, tg[i]); sg = np.sign(((Y_ - al[i]) * inw).sum(1)); chk = (np.abs(s) > 6) & (np.abs(s) < 13) & (d < .02); fl = np.sign((sg[chk] * np.sign(s[chk])).mean()); print('side agrees %.3f' % np.abs((sg[chk] * np.sign(s[chk])).mean())); sm = np.where(d < .022, sg * fl, np.sign(s)); s3 = sm * np.minimum(d * 1e3, 60.); s3 = (s3 + s3[MI]) / 2; np.savez(W + 'hemlines.npz', n=len(ln), **{'l%d' % j: q for j, q in enumerate(ln)}); np.save(W + 'hem2.npy', s3.astype(np.float32)); np.savez(W + 'taut.npz', Y=Y_.astype(np.float32), X1=X1.astype(np.float32), g=g.astype(np.float32)); print('%.0f s' % (time.time() - t0))
