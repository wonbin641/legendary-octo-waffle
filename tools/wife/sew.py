"""Her suit sewn: the taut cloth cut at its hems, a bound edge a centimetre wide round every opening (raised, with its groove, and a rim that
   goes down to the skin), the light flat seams and the thin dark ones laid on. -> w/sewn.npz: V, N, T, UV (metres), kind, hem (mm), W
   (weights of the 54 bones). kind: 0 cloth, 1 bound edge, 2 light seam, 3 dark seam"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, time, scipy.sparse as sp, trimesh, base as B, suit as SU, colour as C
from scipy.interpolate import interp1d
from scipy.ndimage import gaussian_filter1d
from place import *
ss = SU.ss; BIND = 8.2
def onto(M, P):
    """the nearest places on a net: where, which triangle, its shares"""
    q, d, t = trimesh.proximity.closest_point(M, P); b = trimesh.triangles.points_to_barycentric(M.triangles[t], q); return q, t, np.clip(b, 0, 1) / np.clip(b, 0, 1).sum(1, keepdims=True)
def resample(p, h, s=0.):
    t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; n = max(4, int(round(t[-1] / h)) + 1); u = np.linspace(0, t[-1], n); q = interp1d(t, p, axis=0)(u)
    if s: a, b = q[0].copy(), q[-1].copy(); q = gaussian_filter1d(q, s / h, axis=0, mode='nearest'); k = np.minimum(np.arange(n), np.arange(n)[::-1]) * h; w = np.exp(-(k / (s * 1.5)) ** 2)[:, None]; e = np.where((np.arange(n) < n / 2)[:, None], a - q[0], b - q[-1]); q = q + e * w
    return q
def ribbon(line, M, Nv, prof, h=.003):
    """a strip laid along a line on the cloth; prof: (across mm, up mm) -> points, normals, triangles, places (across 0..1, along m), and where each comes from"""
    line = onto(M, line)[0]; line = resample(line, h, .006); q, t, b = onto(M, line); n = B.unit((Nv[M.faces[t]] * b[..., None]).sum(1)); n = B.unit(gaussian_filter1d(n, 2, axis=0, mode='nearest')); d = B.unit(np.gradient(q, axis=0)); s = B.unit(np.cross(n, d)); prof = np.array(prof) / 1e3; k = len(prof); m = len(q); L_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; pts = (q[:, None] + s[:, None] * prof[None, :, :1]).reshape(-1, 3); q2, t2, b2 = onto(M, pts); n2 = B.unit((Nv[M.faces[t2]] * b2[..., None]).sum(1)); P = q2 + n2 * np.tile(prof[:, 1], m)[:, None]; i = np.arange(m * k).reshape(m, k); a, b_, c, e = i[:-1, :-1], i[:-1, 1:], i[1:, 1:], i[1:, :-1]; T = np.concatenate([np.stack([a, b_, c], -1).reshape(-1, 3), np.stack([a, c, e], -1).reshape(-1, 3)]); fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); fl = (fn * n2[T[:, 0]]).sum() < 0; T = T[:, ::-1] if fl else T
    w = np.ptp(prof[:, 0]); uv = np.c_[np.tile((prof[:, 0] - prof[:, 0].min()) / w, m), np.repeat(L_, k)]; return P, B.normals(P, T), T, uv, t2, b2
LINE = []
def hemline(X, F, s, reach=30.):
    """how far each place is from the hems (mm, + inside the suit), the hems drawn as smooth lines -> w/hem3.npy"""
    from scipy.spatial import cKDTree; X1 = np.load(W + 'taut.npz')['X1'].astype(float); T3 = B.tri(F[(s[F] > -20).any(1)]); V2, T2, s2 = SU.cut(np.c_[X1, s], T3, s, 0.); lp = SU.loops(T2[s2[T2].max(1) > 1e-6], np.abs(s2) < 1e-6); al, tg = [], []; M_ = trimesh.Trimesh(X1, B.tri(F[(s[F] > -28).any(1) & (s[F] < 28).any(1)]), process=False)
    for l, c in lp:
        if not c or len(l) < 40: continue
        q = SU.smooth_loop(V2[l][:, :3], .011); q = trimesh.proximity.closest_point(M_, q)[0]; q = SU.smooth_loop(q, .004); q = trimesh.proximity.closest_point(M_, q)[0]; q = np.vstack([q, q[:1]]);   # (smoothed, a line sinks into the body: laid on the skin again, or nothing is nearer to it than it is deep and the cut goes in steps)
        t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; u = np.arange(0, t[-1], .00025); p = np.stack([np.interp(u, t, q[:, j]) for j in range(3)], 1); al.append(p); tg.append(B.unit(np.roll(p, -4, 0) - np.roll(p, 4, 0)))
    ids = np.repeat(np.arange(len(al)), [len(a) for a in al]); al = np.vstack(al); tg = np.vstack(tg); LINE.append(al); d, i = cKDTree(al).query(X1); N = B.normals(X1, B.tri(F)); r = X1 - al[i]; sd = np.sign((r * np.cross(N, tg[i])).sum(1)); o = np.where(s > 0, 1., -1.) * reach * 2
    for k in range(ids.max() + 1): m = (ids[i] == k) & (d < .012) & (np.abs(s) > 3); a = (sd[m] * np.sign(s[m])).mean(); near = (ids[i] == k) & (d < reach / 1e3); o[near] = (sd * np.sign(a) * d * 1e3)[near]; print('hem', k, 'sides agree %.3f' % abs(a))
    far = np.abs(s) > 9; o = np.where(far & (np.sign(o) != np.sign(s)), np.sign(s) * np.abs(o), o); np.save(W + 'hem3.npy', o.astype(np.float32)); return o
def level(X, F, s):
    """the taut cloth's surface, everywhere as far out as over the open body: also where it ends"""
    t = np.load(W + 'taut.npz'); X1, g = t['X1'].astype(float), t['g'].astype(float); h = np.load(W + 'hem.npy').astype(float); N = B.normals(X1, B.tri(F)); off = SU.OFF * ss(-3, 2, h) - .0010 * ss(2, -6, h); more = np.clip(g - off, 0, None) * ss(-2, 8, s); E = B.edges(F); n = len(X); c = np.maximum(np.bincount(E.ravel(), minlength=n), 1); near = (s > -30) & (s < 40)
    out = np.maximum(((X - X1) * N).sum(1), 0) * ss(-20, 0, s) * ss(24, 10, s)   # (never under the skin itself where that is seen, by the hems; further in only the taut cloth's own shape)
    for k in range(10):
        for a in (more, out): m = np.zeros(n); np.add.at(m, E[:, 0], a[E[:, 1]]); np.add.at(m, E[:, 1], a[E[:, 0]]); a[near] = (.5 * a + .5 * m / c)[near]
    import grown as GR; Y_ = X1 + N * (SU.OFF + more + out)[:, None]; w = ss(10, 22, s) * ss(.13, .17, Y_[:, 1]) * ss(.40, .36, Y_[:, 1]) * ss(.02, .05, Y_[:, 2]); Y_ = GR.fair(Y_, E, w, .012)   # (over her front a sports cloth lies flat: only the broad shape stays)
    w = ss(-14, -8, s) * ss(26, 14, s)
    for k in range(6):   # (and the cloth is as smooth along its hems as it is in the open)
        for lam in (.5, -.52): m = np.zeros((n, 3)); np.add.at(m, E[:, 0], Y_[E[:, 1]]); np.add.at(m, E[:, 1], Y_[E[:, 0]]); Y_ = Y_ + (lam * w)[:, None] * (m / c[:, None] - Y_)
    return Y_
def frame(P):
    """a place on the cloth in metres: round her and down (torso and arms' openings by the torso's axis, each leg by its own)"""
    leg = P[:, 1] < -.14; c = np.where(leg, np.sign(P[:, 0]) * np.interp(-P[:, 1], [.14, .45, .75], [.085, .125, .165]), 0.); zc = np.interp(-P[:, 1], [-.45, -.2, 0, .3, .75], [-.01, .0, -.01, .03, .02]); a = np.arctan2(P[:, 0] - c, P[:, 2] - zc); r = np.where(leg, .065, .125); return np.c_[a * r, -P[:, 1]]
if __name__ == '__main__':
    t0 = time.time(); X, P_, F, U, Q, Wm = C.load(2); s = hemline(X, F, np.load(W + 'hem2.npy').astype(float)); Y_ = level(X, F, s); T3 = B.tri(F); use = s[T3].max(1) > -12; T3 = T3[use]; u, i = np.unique(T3, return_inverse=True); T3 = i.reshape(-1, 3); Yu, su = Y_[u], s[u]; N0 = B.normals(Y_, B.tri(F))[u]; Wd = np.asarray(Wm[u].todense()); V = np.hstack([Yu, su[:, None], N0, Wd])
    for at in (0., BIND): V, T3, su = SU.cut(V, T3, su, at); V[np.abs(su - at) < 1e-7, 3] = at
    T3 = T3[su[T3].mean(1) > 0]; u, i = np.unique(T3, return_inverse=True); T3 = i.reshape(-1, 3); V = V[u]; su = V[:, 3]; P = V[:, :3]; N = B.unit(V[:, 4:7]); up = ss(14, 6, su) * .0007; Ph = P + N * up[:, None]; 
    from scipy.spatial import cKDTree as KD
    for l, c in SU.loops(T3, su < 1e-4):   # (the very edge put on the smooth line itself)
        q = LINE[0][KD(LINE[0]).query(P[l])[1]]; h = gaussian_filter1d(((P[l] - q) * N[l]).sum(1), 8, mode='wrap'); N[l] = B.unit(np.stack([gaussian_filter1d(N[l][:, j], 3, mode='wrap') for j in range(3)], 1)); P[l] = q + N[l] * h[:, None]
    Ph = P + N * up[:, None]; base = trimesh.Trimesh(P, T3, process=False); print('cloth', len(P), 'points', len(T3), 'triangles %.0f s' % (time.time() - t0))
    lp = SU.loops(T3, su < 1e-4); print('edges', [(len(l), c) for l, c in lp]); parts = [(Ph, N, T3, frame(P), np.where(su < BIND, 1, 0), su, V[:, 7:])]
    # (vertices of the bound edge's border twice: the groove stays sharp)
    for l, c in lp:   # the rim, down to the skin
        a = Ph[l]; dn = [a, a - N[l] * .0010, P[l] - N[l] * .0036]; q = np.vstack(dn); k = len(l); j = np.arange(k); j2 = (j + 1) % k; T = np.vstack([np.vstack([np.c_[r * k + j, (r + 1) * k + j, (r + 1) * k + j2], np.c_[r * k + j, (r + 1) * k + j2, r * k + j2]]) for r in range(2)]); fn = np.cross(q[T[:, 1]] - q[T[:, 0]], q[T[:, 2]] - q[T[:, 0]]); mid = base.vertices[l].mean(0); tg = B.unit(np.roll(P[l], -1, 0) - np.roll(P[l], 1, 0)); outw = np.cross(tg, N[l]); inn = np.zeros_like(outw); own = {int(v): r for r, v in enumerate(l)}; e = T3[(su[T3] < 1e-4).sum(1) == 2]; ce = P[e].mean(1); from scipy.spatial import cKDTree; nn = cKDTree(ce).query(P[l])[1]; inn = ce[nn] - P[l]; outw = outw * -np.sign((outw * inn).sum(1))[:, None]; fl = (fn * outw[T[:, 0] % k]).sum() < 0; T = T[:, ::-1] if fl else T; L_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P[l], axis=0), axis=1))]; parts.append((q, None, T, np.c_[np.repeat([0, .0009, .003], k), np.tile(L_, 3)], np.ones(3 * k, int), np.zeros(3 * k), np.tile(V[l, 7:], (3, 1))))
    # the seams
    S = {k: v.astype(float) for k, v in np.load(W + 'seams.npz').items()}; A, Bk = S['A'], S['B']; at = lambda ln, y: ln[np.abs(ln[:, 1] - y).argmin()]; hem = lambda q: su[onto_i(q)]; from scipy.spatial import cKDTree; tr = cKDTree(P); onto_i = lambda q: tr.query(q)[1]
    def join(ln, start, end):
        """a crossing line from one seam to another"""
        k = ln[(np.linalg.norm(ln - start, axis=1) > .012) & (np.linalg.norm(ln - end, axis=1) > .012)] if len(ln) else ln; return np.vstack([start, k, end])
    c1 = S['C1']; a1 = at(A, .212); c1 = c1[np.arctan2(c1[:, 0], c1[:, 2] + .01) > np.arctan2(a1[0], a1[2] + .01) + .1]; c1 = np.vstack([a1, c1])
    # (the pictures do not agree about the heights at her flank: one even rise from the front seam to the back)
    from scipy.interpolate import PchipInterpolator as PI
    deg = lambda q: np.degrees(np.arctan2(q[:, 0], q[:, 2] + .01))
    def level(c, t, y):
        c = c.copy(); d = deg(c); k = (d >= t[0]) & (d <= t[-1]); c[k, 1] = PI(t, y)(d[k]); return c
    d0 = deg(a1[None])[0]; c1 = level(c1, [d0, 48, 62, 80, 95, 106, 117, 129, 141], [a1[1], .2225, .2310, .2385, .2445, .2525, .2635, .2755, .2880]); e = c1[-1]; top = np.array([[.021, .318, -.075], [.0215, .345, -.075], [.026, .372, -.072], [.036, .398, -.065]]); c1 = np.vstack([c1, top])
    a2 = at(A, .103); b2 = at(Bk, .118); c2 = S['C2']; th = lambda q: np.arctan2(q[..., 0], q[..., 2] + .01); c2 = c2[(th(c2) > th(a2) + .22) & (th(c2) < th(b2) - .1)]; c2 = np.vstack([a2, c2, b2]); c2 = level(c2, [deg(a2[None])[0], 54, 64, 74, 84, deg(b2[None])[0] + .01], [a2[1], .1135, .1215, .1255, .1235, b2[1]]); a3 = at(A, .048); b3 = at(Bk, .082); k3 = a3 + (b3 - a3) * np.linspace(0, 1, 12)[:, None]; k3[:, 0] += .03 * np.sin(np.pi * np.linspace(0, 1, 12)); w3 = S['W']; w3 = np.vstack([a2, w3[th(w3) < th(a2) - .1][::-1], w3[0] * [0, 1, 1]]); v3 = S['V']; v3 = np.vstack([b2, v3[(th(v3) > th(b2) + .06)], v3[np.abs(v3[:, 0]).argmin()] * [0, 1, 1]])
    lite = [(-2.6, 0.), (-2.25, .32), (-1.05, .42), (0, .36), (1.05, .42), (2.25, .32), (2.6, 0.)]; dark = [(-1.1, .02), (-.5, .10), (0, .03), (.5, .10), (1.1, .02)]
    for nm, ln, pf, kd in (('A', A, lite, 2), ('B', Bk, lite, 2), ('C1', c1, lite, 2), ('C2', c2, lite, 2), ('K', k3, dark, 3), ('W', w3, dark, 3), ('V', v3, dark, 3)):
        for sd in (1, -1): p, n, T, uv, t2, b2_ = ribbon(ln * [sd, 1, 1], base, N, pf); w = (V[:, 7:][base.faces[t2]] * b2_[..., None]).sum(1); h_ = (su[base.faces[t2]] * b2_).sum(1); lift = ss(14, 6, h_) * .0007; p = p + (N[base.faces[t2]] * b2_[..., None]).sum(1) * lift[:, None]; good = h_[T].min(1) > (BIND - .3 if kd == 2 else BIND); parts.append((p, n, T[good], uv, np.full(len(p), kd), h_, w))
        print(nm, 'length %.2f m' % np.ptp(uv[:, 1]))
    off = 0; O_ = [[] for _ in range(7)]
    for p, n, T, uv, k, h_, w in parts:
        n = B.normals(p, T) if n is None else n
        for o, a in zip(O_, (p, n, T + off, uv, k, h_, w)): o.append(a)
        off += len(p)
    p, n, T, uv, k, h_, w = (np.concatenate(o) for o in O_); np.savez(W + 'sewn.npz', V=p.astype(np.float32), N=n.astype(np.float32), T=T.astype(np.int32), UV=uv.astype(np.float32), kind=k.astype(np.int8), hem=h_.astype(np.float32), W=w.astype(np.float32)); print('suit', len(p), 'points', len(T), 'triangles %.0f s' % (time.time() - t0))
