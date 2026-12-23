"""The heads and the arms that move: eight faces and six arms, each in three finenesses, on one picture (2048) they share.
   -> w/pieces.pkl (meshes), w/pcol.png, w/pbump.png"""
import numpy as np, numba as nb, cv2, pickle, time, clay, folk, human as H, low, look as L, bake, paint
from paint import noise, fb, st, vein, relief
from place import WK
S = 2048; CELL = 512
WANT = {'head': (640, 230, 84), 'arm': (400, 160, 56)}
def islands(T, uv):
    """which piece of the flat map each quad is on"""
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    n = len(uv); i = np.r_[T[:, 0], T[:, 1], T[:, 2]]; j = np.r_[T[:, 1], T[:, 2], T[:, 3]]; _, lab = connected_components(coo_matrix((np.ones(len(i), np.int8), (i, j)), shape=(n, n)), directed=False); u, k = np.unique(lab[T[:, 0]], return_inverse=True); return k.ravel(), len(u)
def lay(T, uv, size, plan):
    """the map's pieces laid in a cell: plan: [(which, from the largest on: its height in spots, x, y, turned)]"""
    k, n = islands(T, uv); box = [(uv[T[k == i]].reshape(-1, 2).min(0), uv[T[k == i]].reshape(-1, 2).max(0)) for i in range(n)]; order = np.argsort([-np.prod(b - a) for a, b in box]); out = np.zeros((*T.shape, 2))
    for r, i in enumerate(order):
        h, x, y = plan[min(r, len(plan) - 1)] if r < len(plan) else (6, size[0] - 8, size[1] - 8); a, b = box[i]; s = h / (b - a)[1]; q = (uv[T[k == i]] - [a[0], b[1]]) * [s, -s]; out[k == i] = q + [x, y]
    return out, [(np.round((b - a) * 900)).astype(int).tolist() for a, b in (box[i] for i in order)]
def mesh(V, Q, UV, *per):
    """quads with their corners' places on the picture -> points split at the cuts, triangles"""
    k = np.c_[Q.reshape(-1), np.round(UV.reshape(-1, 2) * 64).astype(np.int64)]; u, first, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); q = inv.reshape(-1, 4); i = Q.reshape(-1)[first]; return V[i], H.tris(q), UV.reshape(-1, 2)[first], i, [p[i] for p in per]
def finer(V, F, N):
    """each triangle in four, the new points bowed out as the normals say (PN)"""
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, inv = np.unique(e, axis=0, return_inverse=True); a, b = V[u[:, 0]], V[u[:, 1]]; na, nb_ = N[u[:, 0]], N[u[:, 1]]; m = (a + b) / 2 + ((((a - b) * nb_).sum(1, keepdims=True) * nb_) - (((a - b) * na).sum(1, keepdims=True) * na)) / 8; M = na + nb_; M /= np.maximum(np.linalg.norm(M, axis=1, keepdims=True), 1e-9); k = inv.ravel().reshape(3, -1).T + len(V); return np.concatenate([V, m]), np.concatenate([np.c_[F[:, 0], k[:, 0], k[:, 2]], np.c_[k[:, 0], F[:, 1], k[:, 1]], np.c_[k[:, 2], k[:, 1], F[:, 2]], k]), np.concatenate([N, M]), u
def levels(kind, V, F, UV, N, per, aw):
    """the three finenesses -> [dict(V, N, T, w, U, per, F)]"""
    out = []; W = np.stack(per, 1); at = np.c_[N, UV / S, W]; f0, v0 = F, np.round(V / 1e-6) * 1e-6
    for n in WANT[kind]: f, e = low.simp(v0, f0, at, np.r_[np.full(3, .010), np.full(2, .20), np.full(W.shape[1], aw)], n, opt=0, err=1.); u, i = np.unique(f, return_inverse=True); f = i.reshape(-1, 3); T, w = bake.frame(V[u], f, N[u], UV[u] / S); out.append(dict(V=V[u], N=N[u], T=T, w=w, U=UV[u] / S, per=W[u], F=f)); print(kind, n, '->', len(f), len(u), '%.1f mm' % (e * 1000), end='; ')
    print(); return out
@nb.njit(parallel=True, cache=True, fastmath=True)
def face(Q, K, nr, fr, C, id, eyes, mouth, nose, top, col, h):
    """a head's colours: the same dead skin, sunk black round the eyes, blood round the mouth; eyes white (they shine)"""
    n = len(Q); o = id * 7.3
    for i in nb.prange(n):
        near = nr[i]; far = fr[i]; x, y, z = float(Q[i, 0]), float(Q[i, 1]), float(Q[i, 2]); X, Y, Z = x * 1.6 + o, y * 1.6 - o, z * 1.6 + o * .5; a = st(-.25, .45, fb(X, Y, Z, 2.2, 141, 3) + (.35 if id % 3 == 0 else -.1)); b = .5 * st(.05, .6, fb(X, Y, Z, 4., 142, 3)); c = .6 * st(-.05, .55, fb(X, Y, Z, 5.2, 143, 3) + (.25 if id % 4 == 1 else 0)); d = .7 * st(.25, .7, fb(X, Y, Z, 3.4, 144, 3)); g = .55 if id in (2, 7) else 0.; df = fb(X, Y, Z, 30., 145, 3); r = np.empty(3); k = K[i]
        for q in range(3): v = C[0, q] + (C[1, q] - C[0, q]) * a; v += (C[2, q] - v) * g; v += (C[3, q] - v) * b; v += (C[4, q] - v) * c; v += (C[7, q] - v) * d; v += (C[8, q] - v) * (.46 - .12 * d); r[q] = v * (1 + .20 * df) * 1.04
        e = 9.
        for j in range(2): e = min(e, np.sqrt(((x - eyes[j, 0]) * .85) ** 2 + ((y - eyes[j, 1]) * 1.15) ** 2 + ((z - eyes[j, 2]) * .7) ** 2))
        m = np.sqrt((x * .9) ** 2 + ((y - mouth[1]) * .8) ** 2 + ((z - mouth[2]) * .8) ** 2); sock = st(.040, .020, e + .006 * df); run = st(.10, .02, m + .028 * fb(X * 1.3, Y * .5, Z * 1.3, 9., 146, 2)) * st(-.25, .25, fb(X, Y * .35, Z, 9., 147, 2)); ve = vein(X * 1.2, Y * 1.2, Z * 1.2); red = st(.62, .22, near + .14 * df); dk = st(.50, .12, near * .5 + far * .5); neck = st(-.052, -.092, y - .45 * max(z, 0.) + .012 * df)
        scab = st(.42, .62, fb(X, Y, Z, 6.5, 148, 3)) * st(.0, .08, y)
        for q in range(3): v = r[q]; v += (C[7, q] * .75 - v) * ve * .5; v += ((.115, .045, .042)[q] - v) * sock * .88; v += (C[5, q] * (1 + .3 * df) - v) * max(red * .42, max(run * .60, max(neck * .85, scab * .6))); v += (C[10, q] - v) * run * .45; v += (C[6, q] - v) * dk * .55; r[q] = v
        if k == 1:
            for q in range(3): r[q] = (.97, .95, .88)[q] - (.10, .32, .34)[q] * st(.30, .62, abs(fb(X, Y, Z, 26., 149, 2)))
        if k == 2:
            w = st(-.3, .5, df)
            for q in range(3): r[q] = (.74, .66, .47)[q] * (.72 + .3 * w); r[q] += (C[10, q] - r[q]) * st(-.05, .5, fb(X, Y, Z, 14., 150, 2)) * .7
        if k == 3:
            for q in range(3): r[q] = (.42, .13, .14)[q] * (1 + .35 * df)
        ao = (.40 + .60 * far) * (.55 + .45 * near); ao = max(ao, .8) if k == 1 else ao
        for q in range(3): col[i, q] = min(.90 if k != 1 else 1., max(0., r[q] * (.50 + .50 * ao)))
        # wrinkles: across the brow, round the eyes and the mouth; pores
        w = np.sin((y + .008 * noise(x * 24 + o, y * 9, z * 24, 151)) * 560) * st(.035, .075, y - nose[1]) * st(.0, .05, top - y) * st(-.02, .05, z) * .5; w += np.sin(e * 520 + df) * st(.052, .03, e) * st(.017, .026, e) * .6; w += np.sin(m * 420 + 2 * df) * st(.085, .05, m) * st(.03, .045, m) * .5
        h[i] = 0. if k == 1 else .62 * relief(X, Y, Z, min(1., red + run * .5), 1., 0.) + .00075 * w
@nb.njit(parallel=True, cache=True, fastmath=True)
def limb(Q, nr, fr, along, C, id, col, h):
    n = len(Q); o = id * 5.7 + 3
    for i in nb.prange(n):
        near = nr[i]; far = fr[i]; x, y, z = float(Q[i, 0]), float(Q[i, 1]), float(Q[i, 2]); X, Y, Z = x * 1.5 + o, y * 1.5 - o, z * 1.5 + o; df = fb(X, Y, Z, 28., 161, 3); a = st(-.2, .45, fb(X, Y, Z, 2.4, 162, 3) + (.3 if id == 1 else -.1)); c = .65 * st(-.1, .5, fb(X, Y, Z, 3.7, 163, 3) + (.3 if id == 2 else 0)); d = .6 * st(.2, .7, fb(X, Y, Z, 3.1, 164, 3)); u = along[i]; ve = vein(X * 1.3, Y * 1.3, Z * 1.3); red = st(.55, .2, near + .14 * df); raw = st(.13, .0, u + .05 * fb(X, Y, Z, 11., 165, 2)); hand = st(.68, .84, u); wound = st(.38, .55, fb(X, Y, Z, 5., 166, 3)); r = np.empty(3)
        for q in range(3): v = C[0, q] + (C[1, q] - C[0, q]) * a; v += (C[4, q] - v) * c; v += (C[7, q] - v) * d; v *= 1 + .20 * df; v += (C[7, q] * .75 - v) * ve * .6; v += ((.43, .30, .23)[q] - v) * hand * (.36 + .3 * df); v += (C[5, q] * (1 + .3 * df) - v) * max(red * .75, max(raw * .9, wound * .8)); v += (C[10, q] - v) * hand * st(.15, .6, fb(X, Y, Z, 8., 167, 2)) * .5; r[q] = v
        ao = (.45 + .55 * far) * (.6 + .4 * near)
        for q in range(3): col[i, q] = min(.90, max(0., r[q] * (.5 + .5 * ao)))
        h[i] = .7 * relief(X, Y, Z, min(1., raw + wound), 1., 0.)
def shade(s, V, N, rays=40, a=.045, b=.30, seed=1):
    rng = np.random.default_rng(seed); near = np.zeros(len(V)); far = np.zeros(len(V)); e = V + N * .0008
    for _ in range(rays): d = rng.normal(size=V.shape); d /= np.linalg.norm(d, axis=1, keepdims=True); d = N + d * .98; d /= np.linalg.norm(d, axis=1, keepdims=True); hit, _, _, _, t = s.hit(e, d, b); t = np.where(hit, t, 9.); near += np.clip(t / a, 0, 1); far += np.clip(t / b, 0, 1)
    return near / rays, far / rays
def onto(P, fine, extra, put):
    """the finest of the three on the picture: each spot's place on the fine surface; put(Q, N, extras) -> colours, relief, light"""
    V, F, N, U = P['V'], P['F'], P['N'], P['U'] * S; fV, fF, fN, X = fine; T, A = bake.raster(U.astype(float), F.astype(np.int64), S); m = np.flatnonzero(T.ravel() >= 0); f = F[T.ravel()[m]]; b = A.reshape(-1, 2)[m].astype(float); b = np.c_[1 - b.sum(1), b]; mix = lambda Y: (Y[f] * b[..., None]).sum(1); nrm = lambda Y: Y / np.maximum(np.linalg.norm(Y, axis=1, keepdims=True), 1e-9); p, nl, tl = mix(V), nrm(mix(N)), mix(P['T']); tl = nrm(tl - nl * (tl * nl).sum(1, keepdims=True)); sc = L.Scene(fV, fF, N=fN); kind = P['per'][f[:, 0], 0] if extra else np.zeros(len(m)); Q = p.copy(); Nh = nl.copy(); Xh = np.zeros((len(m), X.shape[1])); todo = np.arange(len(m))
    from scipy.spatial import cKDTree; tr = cKDTree(fV); Xh[:] = X[tr.query(p)[1]]
    for off, reach in ((.004, .03), (.012, .05), (.0, .03)):
        hit, pr, bu, bv, t = sc.hit(p[todo] + nl[todo] * off, -nl[todo], reach); c = fF[np.where(hit, pr, 0)]; w = np.c_[1 - bu - bv, bu, bv]; n = nrm((fN[c] * w[..., None]).sum(1)); ok = hit & ((n * nl[todo]).sum(1) > .15) & ((X[c[:, 0], 0] == kind[todo]) if extra else True); j = todo[ok]; Q[j] = (fV[c[ok]] * w[ok][..., None]).sum(1); Nh[j] = n[ok]; Xh[j] = (X[c[ok]] * w[ok][..., None]).sum(1); todo = todo[~ok]
    col, h, ao = put(Q, Nh, Xh); at = np.full(S * S, -1, np.int64); at[m] = np.arange(len(m)); bump = np.empty((len(m), 3), np.float32); paint.lay(m, at, Q.astype(np.float32), Nh.astype(np.float32), nl.astype(np.float32), tl.astype(np.float32), P['w'][f[:, 0]].astype(np.float32), h, ao.astype(np.float32), S, bump); return m, col, bump, len(todo) / len(m)
HEADPLAN = [(500, 4, 506), (96, 300, 104), (62, 300, 180), (74, 420, 104), (74, 464, 200), (56, 300, 250), (56, 380, 250)]
def main():
    t = time.time(); uv = H.read()[1]; col = np.zeros((S * S, 3), np.float32); bump = np.zeros((S * S, 3), np.float32); bump[:] = (.5, .5, 1); done = np.zeros(S * S, bool); out = dict(head=[], arm=[])
    def put(m, c, b): col[m] = np.nan_to_num(c); bump[m] = np.nan_to_num(b, nan=.5); done[m] = True
    for id, q in enumerate(folk.heads()):
        k, n = islands(q['T'], uv); sizes = [uv[q['T'][k == i]].reshape(-1, 2) for i in range(n)]; order = sorted(range(n), key=lambda i: -np.prod(np.ptp(sizes[i], 0))); UV = np.zeros((*q['T'].shape, 2)); x = 292; y = 6; row = 0
        for r, i in enumerate(order):                          # (the face large, the rest in rows beside it; the eyes larger than they are)
            a, b = sizes[i].min(0), sizes[i].max(0); kd = int(q['kind'][q['Q'][k == i]].min()); s = 500 / (b - a)[1] if r == 0 else {0: 700, 1: 2600, 2: 1500, 3: 1300}[kd]; w, h = (b - a) * s; p = (uv[q['T'][k == i]] - [a[0], b[1]]) * [s, -s]
            if r == 0: UV[k == i] = p + [6, 6]; continue
            if x + w > CELL - 5: x = 292; y += row + 7; row = 0
            UV[k == i] = p + [x, y]; x += w + 7; row = max(row, h)
        assert y + row < CELL, (y, row); UV += [CELL * (id % 4), CELL * (id // 4)]; N0 = L.normals(q['V'], H.tris(q['Q'])); V, F, U, i, (kd, jaw, sk, N) = mesh(q['V'], q['Q'], UV, q['kind'], q['jaw'], q['skull'], N0)
        N = np.where((kd == 1)[:, None], N, N); P = levels('head', V, F, U, N, [kd.astype(float), jaw, sk], .012); fV, fF, fN = q['V'], H.tris(q['Q']), N0; X = np.stack([q['kind'].astype(float), q['jaw']], 1)
        for _ in range(2): fV, fF, fN, u = finer(fV, fF, fN); X = np.concatenate([X, np.stack([X[u[:, 0], 0], X[u].mean(1)[:, 1]], 1)])
        fN = L.normals(fV, fF); near, far = shade(L.Scene(fV, fF, N=fN), fV, fN, 28, seed=id); X = np.c_[X, near, far]; eyes = np.stack([q['V'][(q['kind'] == 1) & (q['V'][:, 0] * s > 0)].mean(0) for s in (1, -1)]); tt = q['V'][q['kind'] == 2]; mo = tt.mean(0) * [0, 1, 1] + [0, 0, .01]; nose = q['V'][q['V'][:, 2].argmax()]
        def paint_(Q, Nh, Xh): c = np.empty((len(Q), 3), np.float32); h = np.empty(len(Q), np.float32); face(Q.astype(np.float32), np.round(Xh[:, 0]).astype(np.int64), Xh[:, 2].astype(np.float32), Xh[:, 3].astype(np.float32), paint.C_, id, eyes, mo, nose, float(q['top']), c, h); return c, h, np.maximum((.40 + .60 * Xh[:, 3]) * (.55 + .45 * Xh[:, 2]), .8 * (np.round(Xh[:, 0]) == 1))
        m, c, b, miss = onto(P[0], (fV, fF, fN, X), True, paint_); put(m, c, b); out['head'].append(dict(lod=P, hinge=q['hinge'], gape=q['gape'], eyes=eyes, mouth=mo, top=q['top'], wide=q['wide'])); print('head', id, 'missed %.3f' % miss, '%.0f s' % (time.time() - t))
    for id, q in enumerate(folk.arms()):
        k, n = islands(q['T'], uv); sizes = [uv[q['T'][k == i]].reshape(-1, 2) for i in range(n)]; order = sorted(range(n), key=lambda i: -np.prod(np.ptp(sizes[i], 0))); UV = np.zeros((*q['T'].shape, 2)); x = 6
        for r, i in enumerate(order[:2]): a, b = sizes[i].min(0), sizes[i].max(0); s = 1500.; UV[k == i] = (uv[q['T'][k == i]] - [a[0], b[1]]) * [s, -s] + [x, 6]; x += (b - a)[0] * s + 8
        assert n == 2 and x < 700, (n, x); UV += [682 * (id % 3), 1026 + 340 * (id // 3)]; N0 = L.normals(q['V'], H.tris(q['Q'])); V, F, U, i, (fo, ha, N) = mesh(q['V'], q['Q'], UV, q['fore'], q['hand'], N0); root = np.clip((V[:, 0] - .02) / .06, 0, 1); P = levels('arm', V, F, U, N, [np.zeros(len(V)), fo, root], .012); fV, fF, fN = q['V'], H.tris(q['Q']), N0; al = np.where(q['hand'] > .5, .8, np.where(q['fore'] > .5, .45, np.clip(q['V'][:, 0] / q['long'], 0, 1) * .42)); d = np.linalg.norm(q['V'] - q['elbow'], axis=1) / np.linalg.norm(q['wrist'] - q['elbow']); al = np.where(q['fore'] > .5, .42 + .33 * np.minimum(d, 1.6), al); X = np.stack([np.zeros(len(fV)), al], 1)
        fV, fF, fN, u = finer(fV, fF, fN); X = np.concatenate([X, X[u].mean(1)]); fN = L.normals(fV, fF); near, far = shade(L.Scene(fV, fF, N=fN), fV, fN, 28, a=.03, seed=id); X = np.c_[X, near, far]
        def paint_(Q, Nh, Xh): c = np.empty((len(Q), 3), np.float32); h = np.empty(len(Q), np.float32); limb(Q.astype(np.float32), Xh[:, 2].astype(np.float32), Xh[:, 3].astype(np.float32), Xh[:, 1].astype(np.float32), paint.C_, id, c, h); return c, h, (.45 + .55 * Xh[:, 3]) * (.6 + .4 * Xh[:, 2])
        m, c, b, miss = onto(P[0], (fV, fF, fN, X), False, paint_); put(m, c, b); out['arm'].append(dict(lod=P, elbow=q['elbow'], wrist=q['wrist'], palm=q['palm'])); print('arm', id, 'missed %.3f' % miss, '%.0f s' % (time.time() - t))
    pickle.dump(out, open(WK + 'pieces.pkl', 'wb'))
    for a, fn in ((col, 'pcol'), (bump, 'pbump')): I = np.clip(a * 255 + .5, 0, 255).astype(np.uint8).reshape(S, S, 3); I = paint.spread(I, np.flatnonzero(done), S); cv2.imwrite(WK + fn + '.png', I[..., ::-1], [cv2.IMWRITE_PNG_COMPRESSION, 1])
    print('%.0f s' % (time.time() - t))
if __name__ == '__main__': main()
