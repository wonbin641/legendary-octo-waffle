"""What she wears besides the suit: ribbed ankle socks, the sneakers on both feet, two thin silver bangles on her left wrist -> w/trim.npz
   (V, N, T, UV, kind, W as in sewn.npz; kind: 4 sock, 5 leather, 6 lining, 7 sole, 8 lace, 9 tongue, 10 silver)"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, base as B, suit as SU, colour as C, pose as PO, shoe as SH
from place import *
ss = SU.ss
TOPS = -.7500   # (the socks' upper edge)
def sock(X, T3, Wd, N, TW):
    """one sock from her left ankle: the skin's own net, a little outside of it, its edge turned in"""
    s = -(X[:, 1] - TOPS) * 1e3; nd = np.array([SH.D[1], -SH.D[0]]); fwd = lambda P: (P[:, [0, 2]] - SH.HEEL) @ SH.D * 1e3; side = X[:, 0] > 0; use = side[T3].all(1) & (s[T3].max(1) > -9) & (s[T3].min(1) < 60) & (fwd(X)[T3].min(1) < 106); T3 = T3[use]; u, i = np.unique(T3, return_inverse=True); T3 = i.reshape(-1, 3); V = np.hstack([X[u], s[u][:, None], N[u], Wd[u]]); q = s[u]
    for at in (0., 1.0, 7.2, 8.0, 54.): V, T3, q = SU.cut(V, T3, q, at)
    f_ = fwd(V); V, T3, f_ = SU.cut(V, T3, f_, 100.); q = V[:, 3]; T3 = T3[(q[T3].mean(1) > 0) & (q[T3].mean(1) < 54) & (f_[T3].mean(1) < 100)]; u, i = np.unique(T3, return_inverse=True); T3 = i.reshape(-1, 3); V = V[u]; q = V[:, 3]; P, n = V[:, :3], B.unit(V[:, 4:7]); up = np.interp(q, [0, .4, 1., 7.2, 8., 12, 80], [.0006, .0014, .0019, .0019, .0015, .0016, .0016]); Ph = P + n * up[:, None]
    a = np.arctan2(P[:, 0] - .1655, P[:, 2] - .028); uv = np.c_[a / (2 * np.pi), q / 1e3]
    jump = np.ptp(a[T3], axis=1) > np.pi; w = np.where(a[T3[jump]] < 0, 1, 0); k = len(Ph); add = np.unique(T3[jump][w > 0]); mp = {int(v): k + r for r, v in enumerate(add)}; T3 = T3.copy(); tj = T3[jump]; tj[w > 0] = [mp[int(v)] for v in tj[w > 0]]; T3[jump] = tj; idx = np.r_[np.arange(k), add]; uv = np.vstack([uv, uv[add] + [1, 0]]); out = [Ph[idx], None, T3, uv, np.full(len(idx), 4), V[idx, 7:]]
    nn = B.normals(Ph, i.reshape(-1, 3)); out[1] = nn[idx]
    l = [np.array(c) for c, _ in SU.loops(i.reshape(-1, 3), q < 1e-3)][0]; k = len(l); j = np.arange(k); j2 = (j + 1) % k; r = np.vstack([Ph[l], P[l] - n[l] * .0015]); T = np.vstack([np.c_[j, j + k, j2 + k], np.c_[j, j2 + k, j2]]); fn = np.cross(r[T[:, 1]] - r[T[:, 0]], r[T[:, 2]] - r[T[:, 0]]); T = T if fn[:, 1].sum() > 0 else T[:, ::-1]; rim = [r, B.normals(r, T), T, np.c_[np.tile(np.arctan2(P[l, 0] - .1655, P[l, 2] - .028) / 2 / np.pi, 2), np.repeat([0, -.002], k)], np.full(2 * k, 4), np.tile(V[l, 7:], (2, 1))]; return out, rim
def ring(c, ax, start, R_=.0238, r=.0019, gap=.16, wob=.0, n=132, m=14):
    """an open bangle: a round bar bent to a ring, a small ball at each end"""
    ax = B.unit(ax); e1 = start - (start @ ax) * ax; e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1); t = np.linspace(gap / 2, 2 * np.pi - gap / 2, n); p = c + R_ * (np.cos(t)[:, None] * e1 + np.sin(t)[:, None] * e2 * .94) + ax * wob * np.sin(t)[:, None]; d = B.unit(np.gradient(p, axis=0)); o = B.unit(p - c - ((p - c) @ ax)[:, None] * ax); b = np.cross(d, o); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; L = s[-1]; e = np.minimum(s, L - s); rr = r * np.ones(n); a = np.linspace(0, 2 * np.pi, m + 1); P = p[:, None] + (o[:, None] * np.cos(a)[None, :, None] + b[:, None] * np.sin(a)[None, :, None]) * rr[:, None, None]; V, u, T = SH.grid(P, (0, 0), (1, 1), True); parts = [(V, u, T)]
    for q, sg in ((p[0], -d[0]), (p[-1], d[-1])):   # (the balls, and a fine collar before each)
        th = np.linspace(0, np.pi, 13); x = B.unit(np.cross(sg, ax)); y = np.cross(sg, x); S = q + sg * .0012 + .0031 * (np.cos(th)[:, None, None] * sg + np.sin(th)[:, None, None] * (np.cos(a)[None, :, None] * x + np.sin(a)[None, :, None] * y)); parts.append(SH.grid(S, (0, 0), (1, 1), True))
    V, u, T, k = [], [], [], 0
    for v, w, t_ in parts:
        g = np.cross(v[t_[:, 1]] - v[t_[:, 0]], v[t_[:, 2]] - v[t_[:, 0]]); near = p[np.linalg.norm(v[t_].mean(1)[:, None] - p[None, ::4], axis=2).argmin(1) * 4]; near = near if len(v) > 400 else np.tile(v.mean(0), (len(t_), 1)); t_ = t_ if (g * (v[t_].mean(1) - near)).sum() > 0 else t_[:, ::-1]; V.append(v); u.append(w); T.append(t_ + k); k += len(v)
    V, u, T = np.vstack(V), np.vstack(u), np.vstack(T); N = np.zeros_like(V); nr = B.normals(V, T); key = np.round(V * 1e6 / 20).astype(int); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); s_ = np.zeros((inv.max() + 1, 3)); np.add.at(s_, inv, nr); return V, B.unit(s_[inv]), T, u
if __name__ == '__main__':
    X, P_, F, U, Q, Wm = C.load(2); T3 = B.tri(F); N = B.normals(X, T3); Wd = np.asarray(Wm.todense()); J = PO.joints(np.load(W + 'head4.npz')['V']); ji = B.JI; parts = []
    a, rim = sock(X, T3, Wd, N, None); parts += [a, rim]
    z = np.load(W + 'shoe.npz'); q = z['Q']; w = np.zeros((len(q), B.NJ)); toe = ss(138, 178, q[:, 0]) * .92; up = .22 * ss(70, 125, q[:, 2]) * (z['kind'] < 2) + .15 * ss(80, 125, q[:, 2]) * (z['kind'] > 2); w[:, ji['toe.L']] = toe; w[:, ji['sh.L']] = up * (1 - toe); w[:, ji['ft.L']] = (1 - up) * (1 - toe); parts.append([z['V'].astype(float), z['N'].astype(float), z['T'], z['UV'].astype(float), np.array([5, 6, 7, 9, 8])[z['kind']], w])
    # the right foot: the same mirrored
    mj = np.array([B.JI.get(n[:-2] + ('.R' if n.endswith('.L') else '.L'), i) if n.endswith(('.L', '.R')) else i for i, n in enumerate(B.JN)])
    for p in list(parts): parts.append([p[0] * [-1, 1, 1], p[1] * [-1, 1, 1], p[2][:, ::-1], p[3], p[4], p[5][:, mj]])
    # the bangles on her left wrist
    fa, hd = J[ji['fa.L']], J[ji['hand.L']]; ax = B.unit(hd - fa); back = N[(np.linalg.norm(X - hd, axis=1) < .03)]; sec = lambda d: (lambda i: X[i])(np.flatnonzero((np.abs((X - (hd - ax * d)) @ ax) < .002) & (np.linalg.norm(X - hd, axis=1) < .07)))
    for d, tilt, ga, R_ in ((.0105, .20, .3, .0262), (.0265, -.10, .75, .0257)):
        s = sec(d); c = s.mean(0); e = s - c; u, sv, vt = np.linalg.svd(e - (e @ ax)[:, None] * ax, full_matrices=False); wide, thick = vt[0], vt[1]; print('wrist %.0f mm up: %.0f x %.0f mm' % (d * 1e3, np.ptp(e @ wide) * 1e3, np.ptp(e @ thick) * 1e3)); dors = thick if thick[1] + thick[2] * .3 > 0 else -thick; wide = np.cross(ax, dors); axis = ax + wide * tilt + dors * tilt * .6; st = dors * np.cos(ga) + wide * np.sin(ga); V, n, T, uv = ring(c + dors * .0008, axis, st, R_=R_); w = np.zeros((len(V), B.NJ)); w[:, ji['fat.L']] = 1.; parts.append([V, n, T, uv, np.full(len(V), 10), w])
    O_ = [[] for _ in range(6)]; off = 0
    for p in parts:
        for o, a in zip(O_, (p[0], p[1], p[2] + off, p[3], p[4], p[5])): o.append(a)
        off += len(p[0])
    V, n, T, uv, kd, w = (np.concatenate(o) for o in O_); np.savez(W + 'trim.npz', V=V.astype(np.float32), N=n.astype(np.float32), T=T.astype(np.int32), UV=uv.astype(np.float32), kind=kd.astype(np.int8), W=w.astype(np.float32)); print('trim', len(V), 'points', len(T), 'triangles', dict(zip(*np.unique(kd, return_counts=True))))
    import clay as CL, cv2
    z = np.load(W + 'whole2.npz'); s = np.load(W + 'hem2.npy').astype(float); free = F[(s[F].min(1) < 5) & (X[F][..., 1].min(1) > TOPS - .004)]; sw = np.load(W + 'sewn.npz'); PAL = np.array([[62, 58, 58.], [84, 80, 80.], [190, 186, 184.], [26, 24, 24.], [225, 228, 230], [232, 234, 236], [205, 208, 212], [222, 226, 230], [238, 240, 242], [226, 228, 232], [170, 175, 180]]); A = np.vstack([X, sw['V'], V]).astype(float); NN = np.vstack([N, sw['N'], n]).astype(float); TT = np.vstack([B.tri(free), sw['T'] + len(X), T + len(X) + len(sw['V'])]); col = np.vstack([np.tile([150, 172, 214.], (len(X), 1)), PAL[sw['kind']], PAL[kd]])
    mid = np.array([.17, -.795, .075]); a = [CL.draw(A - mid, None, y, (0, 0, .24), 640, 1.1, p, col=col, tri=TT, N=NN, lamp=(-.4, .8, .5)) for y, p in ((-10, 14), (-88, 12), (180, 12))]; b = [CL.draw(A - hd, None, y, (0, 0, .15), 640, 1.1, 8, col=col, tri=TT, N=NN, lamp=(-.4, .8, .5)) for y in (0, -70, 60)]; cv2.imwrite(O + 'trim.jpg', np.vstack([np.hstack(a), np.hstack(b)]), [1, 90])
