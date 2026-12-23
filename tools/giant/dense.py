"""The fitted man cut fine (Catmull and Clark's way) and what the network read of his surface in the four pictures carved into
   him: his places from align.py where the shape is broad, the normals where it is fine (Nehab and others' way of putting the
   two together), in one pose of his own, the mean of the four pictures'. -> w/dense<level>.pkl"""
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, pickle, sys, time, cv2, os, concurrent.futures as cf
import align as AL, fit as T, skin as K, ras as R, human as H
from place import W, O, REF
NV, NJ, PAR, JI, JN = T.NV, T.NJ, T.PAR, T.JI, T.JN
# ---- cutting: one level's matrix (new points from old), its quads; what the shares (weights, uv) want, plainly halved
def cut(F, n):
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]); s = np.sort(e, 1); u, inv, cnt = np.unique(s[:, 0].astype(np.int64) * n + s[:, 1], return_inverse=True, return_counts=True); E = np.c_[u // n, u % n]; ne, nf = len(E), len(F); inv = inv.reshape(4, nf).T
    FP = sp.csr_matrix((np.full(nf * 4, .25), (np.repeat(np.arange(nf), 4), F.ravel())), (nf, n)); EM = sp.csr_matrix((np.full(ne * 2, .5), (np.repeat(np.arange(ne), 2), E.ravel())), (ne, n)); bd = cnt == 1
    EF = sp.csr_matrix((np.ones(nf * 4), (inv.ravel(), np.repeat(np.arange(nf), 4))), (ne, nf)); EP = sp.diags(np.where(bd, 0, .25)) @ EF @ FP + sp.diags(np.where(bd, 1., .5)) @ EM
    val = np.bincount(F.ravel(), minlength=n).astype(float); isb = np.zeros(n, bool); isb[E[bd].ravel()] = True; v1 = np.maximum(val, 1)
    VF = sp.csr_matrix((np.ones(nf * 4), (F.ravel(), np.repeat(np.arange(nf), 4))), (n, nf)); VE = sp.csr_matrix((np.ones(ne * 2), (E.ravel(), np.repeat(np.arange(ne), 2))), (n, ne)); I = sp.identity(n, format='csr'); k = np.where(isb, 0, 1.0)
    VP = sp.diags(k / v1 ** 2) @ VF @ FP + sp.diags(2 * k / v1 ** 2) @ VE @ EM + sp.diags(k * (v1 - 3) / v1) @ I
    VB = sp.csr_matrix((np.ones(bd.sum() * 2), (E[bd].ravel(), np.repeat(np.flatnonzero(bd), 2))), (n, ne)); cb = np.maximum(np.asarray(VB.sum(1)).ravel(), 1); VP = VP + sp.diags(np.where(isb, .5, 0)) @ I + sp.diags(np.where(isb, .5 / cb, 0)) @ VB @ EM   # (an edge's points: half their own, half the mean of the edge's two middles)
    S = sp.vstack([VP, EP, FP]).tocsr(); PL = sp.vstack([I, EM, FP]).tocsr(); a, b, c, d = (F[:, i] for i in range(4)); m = n + inv; o = n + ne + np.arange(nf); return S, PL, np.concatenate([np.c_[a, m[:, 0], o, m[:, 3]], np.c_[m[:, 0], b, m[:, 1], o], np.c_[o, m[:, 1], c, m[:, 2]], np.c_[m[:, 3], o, m[:, 2], d]])
def cutuv(FT): return np.concatenate([np.stack([FT[:, 0], (FT[:, 0] + FT[:, 1]) / 2, FT.mean(1), (FT[:, 0] + FT[:, 3]) / 2], 1), np.stack([(FT[:, 0] + FT[:, 1]) / 2, FT[:, 1], (FT[:, 1] + FT[:, 2]) / 2, FT.mean(1)], 1), np.stack([FT.mean(1), (FT[:, 1] + FT[:, 2]) / 2, FT[:, 2], (FT[:, 2] + FT[:, 3]) / 2], 1), np.stack([(FT[:, 0] + FT[:, 3]) / 2, FT.mean(1), (FT[:, 2] + FT[:, 3]) / 2, FT[:, 3]], 1)])   # (each quad's four uv, as many quads as cut() makes)
MZ = np.array([1., -1, -1])
def mpose(st, share=(1, 1, 1.5, 1)):
    """his own pose: the mean of the four pictures', and alike on both sides"""
    th = np.average(st['th'], axis=0, weights=share); o = th.copy()
    for j, n in enumerate(JN): m = JI[n[:-1] + ('R' if n[-1] == 'L' else 'L')] if n[-2:] in ('.L', '.R') else j; o[j] = (th[j] + th[m] * MZ) / 2
    o[0] = 0; return o
def edges(F): e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]); return np.unique(np.sort(e, 1), axis=0)
def graph(E, n): A = sp.coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (n, n)); A = (A + A.T).tocsr(); d = np.asarray(A.sum(1)).ravel(); return A, np.maximum(d, 1)
def heat(X, A, d, t):
    """spread over the surface; t (n): how far, in edges squared"""
    M = sp.diags(1 + t * 1.0) - sp.diags(t / d) @ A; Mt = sp.diags(d / np.maximum(t, 1e-3)) @ M; lu = sl.splu(Mt.tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True)); return lu.solve((d / np.maximum(t, 1e-3))[:, None] * X)
unit = lambda n: n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
def pieces():
    import nrm; o = {v: [] for v in (1, 2, 3, 4)}
    for n in nrm.PIECES:
        if os.path.exists(W + 'nrm/' + n + '.npz'): z = np.load(W + 'nrm/' + n + '.npz'); o[int(z['at'][0])].append((n, z['at'][1:], z['n'].astype(np.float32) * np.array([-1, 1, 1], np.float32)))
    return o
def read_view(k, v, st, L, PCS):
    """what picture v shows of each fine point: its normal there (the world's axes, his own pose), how far it is to be trusted, where"""
    G, P = AL.fk(st['th'][k], st['Q']); S, WX, Fq = L['S'], L['W'], L['F']; B = S @ (st['X'][:NV] + st['DV'][k]); Y, M, _ = AL.lbs(B, WX, G, P, st['Q']); cam = T.cam(st['cs'][k]); Ft = R.tri(Fq); N = R.normals(Y, Ft); q = cam(Y); s = 2.0; tid, zb, _ = R.raster(np.c_[q[:, :2] * s, q[:, 2]], Ft, 3000, 4000)
    x, y = (q[:, 0] * s).round().astype(int), (q[:, 1] * s).round().astype(int); inn = (x > 2) & (x < 2997) & (y > 2) & (y < 3997); z = np.full(len(q), 1e9); z[inn] = np.max([zb[np.clip(y[inn] + a, 0, 3999), np.clip(x[inn] + b, 0, 2999)] * (zb[np.clip(y[inn] + a, 0, 3999), np.clip(x[inn] + b, 0, 2999)] < 1e8) for a in (-1, 0, 1) for b in (-1, 0, 1)], 0)
    see = inn & (q[:, 2] < z + .004); d = unit(cam.eye - Y); cosv = (N * d).sum(1)
    # not near where one part of him lies before another, nor near the ground: the network blurs the two together there
    zz = np.where(zb > 1e8, 9., zb).astype(np.float32); step = (cv2.dilate(zz, np.ones((3, 3))) - zz) > .012; far = cv2.distanceTransform((~step).astype(np.uint8), cv2.DIST_L2, 5) / s; near = np.where(inn, far[np.clip(y, 0, 3999), np.clip(x, 0, 2999)], 0)
    wv = see * np.clip((cosv - .08) / .5, 0, 1) ** 1.5 * np.clip((near - .7) / 3.0, 0, 1); ppm = cam.f / np.maximum(q[:, 2], .1)   # (pixels a metre)
    acc = np.zeros((len(q), 3)); wa = np.zeros(len(q)); Nc = np.c_[N @ cam.R[0], -(N @ cam.R[1]), -(N @ cam.R[2])]
    for n, (x0, y0, x1, y1), im in PCS[v]:
        h, w = im.shape[:2]; kx, ky = w / (x1 - x0), h / (y1 - y0); px, py = (q[:, 0] - x0) * kx, (q[:, 1] - y0) * ky; edge = np.minimum(np.minimum(q[:, 0] - x0, x1 - q[:, 0]), np.minimum(q[:, 1] - y0, y1 - q[:, 1])); u = (edge > 1) & (wv > 0)
        if u.sum() < 200: continue
        m = unit(R.samp(im, np.c_[px[u], py[u]])); a = wv[u][:, None]; U, _, Vt = np.linalg.svd((m * a).T @ Nc[u]); D = np.diag([1, 1, np.sign(np.linalg.det(U @ Vt))]); Rt = U @ D @ Vt; m = m @ Rt; ang = np.degrees(np.arccos(np.clip((np.trace(Rt) - 1) / 2, -1, 1))); ww = np.clip(edge[u] / (.12 * min(x1 - x0, y1 - y0)), 0, 1) * kx ** 2 * (.05 if n.endswith('all') else 1); L.setdefault('log', []).append('%s %.0f' % (n, ang)); acc[u] += m * ww[:, None]; wa[u] += ww
    ok = wa > 0; n = np.zeros_like(acc); n[ok] = unit(acc[ok]); nw = n[:, :1] * cam.R[0] - n[:, 1:2] * cam.R[1] - n[:, 2:] * cam.R[2]; A = np.einsum('vab,vbc->vac', M, L['Mi']); nm = unit(np.einsum('vba,vb->va', A, nw)); return nm, wv * ok * np.clip(ppm / 1000, .3, 3) , q
def fuse(L, views, own=(1., 1.25, 1.1, 1.0), sharp=2.0):
    """one normal for each point: the pictures that see it best, and where his other side was seen better, that, turned over"""
    n = len(L['P0']); s = np.zeros((n, 3)); t = np.zeros(n); mi = L['mir']
    for k, (nm, w, _) in enumerate(views): a = (w * own[k]) ** sharp; s += nm * a[:, None]; t += a
    ms, mt = s[mi] * [-1, 1, 1], t[mi]; g = .02 + .98 * np.clip(1 - t / .06, 0, 1); s = s + ms * g[:, None]; t = t + mt * g; return unit(s + 1e-12), t
def solve(L, N, w, P0, lam, mu, x0=None, it=250, tol=1e-4):
    """the places whose edges lie square to the normals N (each trusted w), near P0 (lam) and each edge near its own (mu)"""
    n = len(P0); E = L['E']; e0 = P0[E[:, 1]] - P0[E[:, 0]]; le = np.maximum(np.linalg.norm(e0, axis=1), 1e-5); r = np.arange(len(E)); I = []; J = []; V = []
    for a, k in ((0, 0), (1, 1)):
        c = np.sqrt(w[E[:, k]]) / le; nn = N[E[:, k]] * c[:, None]
        for q in range(3): I += [r + a * len(E)] * 2; J += [E[:, 1] * 3 + q, E[:, 0] * 3 + q]; V += [nn[:, q], -nn[:, q]]
    A = sp.csr_matrix((np.concatenate(V), (np.concatenate(I), np.concatenate(J))), (2 * len(E), n * 3)); LG = sp.csr_matrix((np.r_[1 / le, -1 / le], (np.r_[r, r], np.r_[E[:, 1], E[:, 0]])), (len(E), n)); LG = (LG.T @ LG).tocsr(); At = A.T.tocsr()
    Kp = sl.splu((LG * (mu + .55) + sp.diags(lam)).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True))
    f = lambda x: At @ (A @ x) + ((mu * (LG @ x.reshape(n, 3))) + lam[:, None] * x.reshape(n, 3)).ravel(); b = ((mu * (LG @ P0)) + lam[:, None] * P0).ravel(); x = (P0 if x0 is None else x0).ravel().copy(); r = b - f(x); z = Kp.solve(r.reshape(n, 3)).ravel(); d = z.copy(); rz = r @ z; r0 = np.linalg.norm(r)
    for i in range(it):
        q = f(d); al = rz / (d @ q); x += al * d; r -= al * q
        if np.linalg.norm(r) < tol * r0: break
        z = Kp.solve(r.reshape(n, 3)).ravel(); k = r @ z; d = z + k / rz * d; rz = k
    return x.reshape(n, 3), i
def level(st, lv):
    """the mesh cut lv times: its matrix from the plain one, quads, shares, uv, edges, his own pose"""
    F = AL.F4S; S = PL = sp.identity(NV, format='csr'); g = H.group('body'); V, TX, FF, FT, G = H.read(); uv = TX[FT[g]][~AL.BAG]
    for _ in range(lv): s, p, F2 = cut(F, S.shape[0]); S = s @ S; PL = p @ PL; F = F2; uv = cutuv(uv)
    used = np.zeros(S.shape[0], bool); used[F.ravel()] = True; new = np.cumsum(used) - 1; S = S[used]; PL = PL[used]; F = new[F]; W1 = PL @ T.WJ[:NV]; L = dict(S=S, PL=PL, F=F, W=W1 / W1.sum(1, keepdims=True), uv=uv); L['E'] = edges(F); th = mpose(st); G, P = AL.fk(th, st['Q']); L['P0'], M, _ = AL.lbs(S @ (st['X'][:NV] + st['D']), L['W'], G, P, st['Q']); L['Mi'] = np.linalg.inv(M); L['M'] = M; L['G'], L['T'], L['th'] = G, P, th
    from scipy.spatial import cKDTree
    B = PL @ H.read()[0][:NV]; d, i = cKDTree(B).query(B * [-1, 1, 1]); L['mir'] = i; L['mird'] = d.max(); return L
def body_scale(L):
    """how broad a thing has to be for its place to be trusted before the normals: metres, at each point"""
    w = L['W']; g = lambda *n: sum(w[:, JI[j]] for j in n); hd = g('head') + .5 * g('neck2'); hf = sum(w[:, j] for j, n in enumerate(JN) if n[0] == 'f' and n[1] in '12345'); hn = g('hand.L', 'hand.R'); ft = g('ft.L', 'ft.R', 'toe.L', 'toe.R'); r = 1 - np.clip(hd + hf + hn + ft, 0, 1); return hd * .10 + hf * .03 + hn * .07 + ft * .08 + r * .22
if __name__ == '__main__':
    lv = int(sys.argv[1]) if len(sys.argv) > 1 else 1; t0 = time.time(); st = pickle.load(open(W + 'align.pkl', 'rb')); L = level(st, lv); print('level', lv, len(L['P0']), 'points', len(L['F']), 'quads; mirror', L['mird'], '%.0f s' % (time.time() - t0), flush=True); PCS = pieces()
    with cf.ThreadPoolExecutor(4) as ex: views = list(ex.map(lambda k: read_view(k, T.VW[k], st, L, PCS), range(4)))
    print(' '.join(L.pop('log')), '(degrees each piece was turned) %.0f s' % (time.time() - t0), flush=True); N, w = fuse(L, views); A, d = graph(L['E'], len(N)); el = np.linalg.norm(L['P0'][L['E'][:, 0]] - L['P0'][L['E'][:, 1]], axis=1); hl = np.bincount(L['E'].ravel(), np.repeat(el, 2), len(N)) / d; sc = body_scale(L); N0 = R.normals(L['P0'], R.tri(L['F']))
    seen = np.clip(w / .05, 0, 1); t = np.clip((sc * .28 / hl) ** 2, 1, 4000); hs = heat(np.c_[N * seen[:, None], N0 * seen[:, None], seen], A, d, t); a, b = unit(hs[:, :3]), unit(hs[:, 3:6]); c = np.cross(a, b); k = (a * b).sum(1)[:, None]; N2 = unit(N + np.cross(c, N) + np.cross(c, np.cross(c, N)) / np.maximum(1 + k, .1))   # (the broad lean of the normals taken from the places)
    N2 = unit(N2 * seen[:, None] + N0 * (1 - seen)[:, None]); wt = .08 + .92 * seen; lam = 3 * (2 * np.pi / sc) ** 2 * .35 * hl ** 0; print('fused, seen %.2f of him, %.0f s' % (seen.mean(), time.time() - t0), flush=True)
    X, i = solve(L, N2, wt, L['P0'], lam, .03); print('carved in %d steps: moved mean %.1f most %.1f mm, %.0f s' % (i, np.linalg.norm(X - L['P0'], axis=1).mean() * 1e3, np.linalg.norm(X - L['P0'], axis=1).max() * 1e3, time.time() - t0)); L.update(X=X, N2=N2, seen=seen, views=[(v[1].astype(np.float32), v[2].astype(np.float32)) for v in views]); pickle.dump(L, open(W + 'dense%d.pkl' % lv, 'wb'))
