"""The whole giant carved as one skin: his form, eaten away between the ropes; the bodies, their ribs, the stumps their heads and
   arms grow from; the ropes, threads and cords; the arms that only cling.  Block by block, each at its own time.
   carve(h) -> points, triangles, what each point belongs to (KIND), whose (a rope's or a body's number)"""
import numpy as np, numba as nb, clay, form, folk, sinew, grow, pickle, time, os
from concurrent.futures import ThreadPoolExecutor
from place import WK
B = 64; HC = form.HC
KIND = dict(base=0, deep=1, rope=2, thread=3, cord=4, bone=5, body=6, rib=7, stub=8, arm=9, head=10, nail=11, fang=12)
@nb.njit(fastmath=True, nogil=True, cache=True)
def _base(D, E, K, I, o, h, A, ao, ah, R, ro, rh):
    n = D.shape[0]
    for c in range(n):
        for b in range(n):
            for a in range(n):
                x, y, z = o[0] + a * h, o[1] + b * h, o[2] + c * h; d = clay.btap(A, (x - ao[0]) / ah, (y - ao[1]) / ah, (z - ao[2]) / ah, .45); d += max(clay.tap(R, (x - ro[0]) / rh, (y - ro[1]) / rh, (z - ro[2]) / rh, 0.), 0.) if d < .44 else 0.; D[c, b, a] = d; E[c, b, a] = d; K[c, b, a] = 0; I[c, b, a] = 0
@nb.njit(fastmath=True, nogil=True, cache=True)
def _told(D, E, K, I, o, h, R, kind):
    n = D.shape[0]
    for c in range(n):
        for b in range(n):
            for a in range(n):
                d = clay.told(9., o[0] + a * h, o[1] + b * h, o[2] + c * h, R)
                if d < E[c, b, a]: E[c, b, a] = d; K[c, b, a] = kind; I[c, b, a] = 0
                D[c, b, a] = clay.smin(D[c, b, a], d, .10)
@nb.njit(fastmath=True, nogil=True, cache=True)
def _grid(D, E, K, I, o, h, A, ao, ah, R, at, s, k, kind, id, lim):
    n = D.shape[0]; e = np.zeros((8, 3)); m = ((A.shape[2] - 1) * ah, (A.shape[1] - 1) * ah, (A.shape[0] - 1) * ah)
    for q in range(8):
        u, v, w = ao[0] + (q & 1) * m[0], ao[1] + (q >> 1 & 1) * m[1], ao[2] + (q >> 2) * m[2]
        for r in range(3): e[q, r] = (R[r, 0] * u + R[r, 1] * v + R[r, 2] * w) * s + at[r]
    lo = [max(0, int((e[:, r].min() - o[r]) / h)) for r in range(3)]; hi = [min(n, int((e[:, r].max() - o[r]) / h) + 2) for r in range(3)]
    for c in range(lo[2], hi[2]):
        for b in range(lo[1], hi[1]):
            for a in range(lo[0], hi[0]):
                x, y, z = o[0] + a * h - at[0], o[1] + b * h - at[1], o[2] + c * h - at[2]; u = (R[0, 0] * x + R[1, 0] * y + R[2, 0] * z) / s; v = (R[0, 1] * x + R[1, 1] * y + R[2, 1] * z) / s; w = (R[0, 2] * x + R[1, 2] * y + R[2, 2] * z) / s
                d = clay.btap(A, (u - ao[0]) / ah, (v - ao[1]) / ah, (w - ao[2]) / ah, 1.) * s
                if d < lim * s:                                   # (farther than that the grid does not know)
                    if d < E[c, b, a]: E[c, b, a] = d; K[c, b, a] = kind; I[c, b, a] = id
                    D[c, b, a] = clay.smin(D[c, b, a], d, k)
@nb.njit(fastmath=True, nogil=True, cache=True)
def _cones(D, E, K, I, T, o, h, C, own, kind, soft, m, more):
    """ropes: each one's cones are one shape (no bulge where they meet), then pressed in"""
    n = D.shape[0]; q = 0
    while q < len(C):
        r = q; l0 = l1 = l2 = n; h0 = h1 = h2 = 0; big = 0.
        while r < len(C) and own[r] == own[q]:
            c = C[r]; g = max(c[3], c[7]) + .02 + soft * max(c[3], c[7]) + more; big = max(big, max(c[3], c[7])); a0 = max(0, int((min(c[0], c[4]) - g - o[0]) / h)); a1 = min(n, int((max(c[0], c[4]) + g - o[0]) / h) + 2); b0 = max(0, int((min(c[1], c[5]) - g - o[1]) / h)); b1 = min(n, int((max(c[1], c[5]) + g - o[1]) / h) + 2); c0 = max(0, int((min(c[2], c[6]) - g - o[2]) / h)); c1 = min(n, int((max(c[2], c[6]) + g - o[2]) / h) + 2)
            if a0 < a1 and b0 < b1 and c0 < c1:
                l0 = min(l0, a0); l1 = min(l1, b0); l2 = min(l2, c0); h0 = max(h0, a1); h1 = max(h1, b1); h2 = max(h2, c1)
                for z in range(c0, c1):
                    for y in range(b0, b1):
                        for x in range(a0, a1):
                            d = clay.cone(o[0] + x * h, o[1] + y * h, o[2] + z * h, c)
                            if d < T[z, y, x]: T[z, y, x] = d
            r += 1
        k = m + soft * big
        for z in range(l2, h2):
            for y in range(l1, h1):
                for x in range(l0, h0):
                    d = T[z, y, x]
                    if d < 9:
                        T[z, y, x] = 9.
                        if d < E[z, y, x]: E[z, y, x] = d; K[z, y, x] = kind[q]; I[z, y, x] = own[q]
                        D[z, y, x] = clay.smin(D[z, y, x], d, k)
        q = r
@nb.njit(fastmath=True, nogil=True, cache=True)
def _nets(D, K, I, bx, by, bz, NX, NY):
    """surface nets of one block: its cells' points (key, place in cells, what, whose), the quads of its edges (four cells' keys each)"""
    n = D.shape[0] - 1; keys = []; pts = []; ks = []; ids = []; Q = []
    for k in range(n):
        for j in range(n):
            for i in range(n):
                m = 0
                for q in range(8):
                    if D[k + (q >> 2), j + (q >> 1 & 1), i + (q & 1)] < 0: m |= 1 << q
                if m == 0 or m == 255: continue
                sx = sy = sz = 0.; c = 0
                for ax in range(3):
                    for q in range(8):
                        if q >> ax & 1: continue
                        p = q | (1 << ax); a = D[k + (q >> 2), j + (q >> 1 & 1), i + (q & 1)]; b = D[k + (p >> 2), j + (p >> 1 & 1), i + (p & 1)]
                        if (a < 0) != (b < 0): t = a / (a - b); sx += (q & 1) + (t if ax == 0 else 0); sy += (q >> 1 & 1) + (t if ax == 1 else 0); sz += (q >> 2) + (t if ax == 2 else 0); c += 1
                keys.append(((bz + k) * NY + by + j) * NX + bx + i); pts.append((bx + i + sx / c, by + j + sy / c, bz + k + sz / c)); r = (k + (sz / c > .5), j + (sy / c > .5), i + (sx / c > .5)); ks.append(K[r]); ids.append(I[r])
                a = D[k, j, i] < 0; g = ((bz + k) * NY + by + j) * NX + bx + i
                if a != (D[k, j, i + 1] < 0): Q.append((g, g - NX, g - NX - NX * NY, g - NX * NY) if a else (g, g - NX * NY, g - NX - NX * NY, g - NX))
                if a != (D[k, j + 1, i] < 0): Q.append((g, g - NX * NY, g - 1 - NX * NY, g - 1) if a else (g, g - 1, g - 1 - NX * NY, g - NX * NY))
                if a != (D[k + 1, j, i] < 0): Q.append((g, g - 1, g - 1 - NX, g - NX) if a else (g, g - NX, g - 1 - NX, g - 1))
    return keys, pts, ks, ids, Q
class Stuff:
    """everything he is made of, and which block needs what"""
    def __init__(s, pl=None, ropes=None):
        s.pl = pl or pickle.load(open(WK + 'plan.pkl', 'rb')); s.g0 = form.load(); s.gb = form.load(.03, False); z = ropes or np.load(WK + 'ropes.npz'); s.C, s.own, s.K = z['C'].astype(float), z['own'].astype(np.int64), z['K'].astype(np.int64); s.T = folk.torsos(); s.AG = folk.arm_grids(); s.still = [a for a in s.pl['arms'] if a[5] == 'c']
        # how deep he is eaten away between the ropes: not where the skin is whole
        fn = WK + 'eaten.npz'
        if os.path.exists(fn) and os.path.getmtime(fn) > os.path.getmtime(sinew.__file__) and os.path.getmtime(fn) > os.path.getmtime(form.__file__): z = np.load(fn); s.eat, s.eo, s.eh = z['a'], z['o'], float(z['h'])
        else:
            q = 4; A = s.g0.a[::q, ::q, ::q]; k, j, i = np.nonzero(np.abs(A) < .44); P = s.g0.o + np.stack([i, j, k], 1) * s.g0.h * q; w = sinew.smoothness(P); e = np.zeros(A.shape, np.float32); e[k, j, i] = (.085 + .035 * clay.cloud(P, 1.6, 2, 9)) * (1 - sinew.smooth(.15, .75, w)); s.eat, s.eo, s.eh = e, s.g0.o, s.g0.h * q; np.savez(fn, a=s.eat, o=s.eo, h=s.eh)
        s.skull = form.skull(); st = np.asarray(s.pl['stubs'], float); s.st = st; s.sto = np.arange(len(st)) + 10 ** 6
        # his nails: worn plates, bowed across
        z, y, x = np.mgrid[-1.3:1.31:.05, -.7:.71:.05, -1.5:1.51:.05]; e = np.sqrt((x / 1.15) ** 2 + ((y + .30 * z * z) / .20) ** 2 + (z / .86) ** 2); s.NG = clay.Grid(np.clip((e - 1) * .16, -.3, .3).astype(np.float32), np.array([-1.5, -.7, -1.3]), .05); s.nails = form.nails()
        R = []; O = []
        for i, (w, R3, at, k, part) in enumerate(s.pl['bodies']): b = s.T[w]['bones'].copy(); b[:, :3] = b[:, :3] * k @ R3.T + at; b[:, 4:7] = b[:, 4:7] * k @ R3.T + at; b[:, [3, 7]] *= k; R.append(b); O.append(np.full(len(b), i))
        s.R, s.Ro = np.concatenate(R), np.concatenate(O)
    def carve(s, h, lo=None, hi=None, soft=.40, say=False, bare=False, dense=False):
        """bare: without threads (for the coarse skin the game wears)"""
        t = time.time(); o = np.array([-8.4, -.25, -3.1]) if lo is None else np.array(lo, float); e = np.array([8.4, 13.4, 3.9]) if hi is None else np.array(hi, float); n = np.ceil((e - o) / h / B).astype(int); size = B * h; NX, NY = int(n[0] * B + 4), int(n[1] * B + 4); far = .05; box = lambda c, m=.03: (np.minimum(c[:, :3] - c[:, 3:4], c[:, 4:7] - c[:, 7:8]) - m - .5 * np.maximum(c[:, 3:4], c[:, 7:8]), np.maximum(c[:, :3] + c[:, 3:4], c[:, 4:7] + c[:, 7:8]) + m + h + .5 * np.maximum(c[:, 3:4], c[:, 7:8]))
        C, own, K = (s.C, s.own, s.K) if not bare else (q[s.K != 3] for q in (s.C, s.own, s.K))
        lists = [clay.bins(*box(c), o, size, n) for c in (C, s.st, s.R)]
        def gbox(L, G):
            a = []; b = []
            for k, R3, at, sc in L: g = G(k); m = np.array(g.a.shape[::-1]) - 1; c = np.array([[i, j, l] for i in (0, 1) for j in (0, 1) for l in (0, 1)]) * m * g.h + g.o; c = c * sc @ R3.T + at; a.append(c.min(0)); b.append(c.max(0) + h)
            return clay.bins(np.array(a), np.array(b), o, size, n)
        bl = gbox([b[:4] for b in s.pl['bodies']], lambda k: s.T[k]['grid']); al = gbox([b[:4] for b in s.still], lambda k: s.AG[k])
        # the blocks the skin can pass through
        q = np.stack(np.meshgrid(*[np.arange(k) for k in n], indexing='ij'), -1).reshape(-1, 3); c = o + (q + .5) * size; d = clay.sample(s.g0.a, s.g0.o, s.g0.h, c, .45); ids = (q[:, 2] * n[1] + q[:, 1]) * n[0] + q[:, 0]; more = sum(np.diff(l[0])[ids] for l in (*lists, bl, al)); go = np.nonzero((np.abs(d) < min(size * .87 + .16, .449)) | (more > 0))[0]
        if size * .87 + .16 > .449: go = np.nonzero(((d < .449) & (d > -.449)) | (more > 0) | np.array([(np.abs(clay.sample(s.g0.a, s.g0.o, s.g0.h, c[i] + (np.stack(np.meshgrid(*[np.linspace(-.5, .5, 5)] * 3), -1).reshape(-1, 3)) * size, .45)) < .449).any() for i in range(len(c))]))[0]
        import threading; mine = threading.local()
        def one(i):
            if not hasattr(mine, 'D'): m = (B + 1,) * 3; mine.D = np.zeros(m, np.float32); mine.E = np.zeros(m, np.float32); mine.K = np.zeros(m, np.uint8); mine.I = np.zeros(m, np.int32); mine.T = np.full(m, 9., np.float32)
            D, E, K_, I, T = mine.D, mine.E, mine.K, mine.I, mine.T; b0 = o + q[i] * size; id = ids[i]; of = lambda l: l[1][l[0][id]:l[0][id + 1]]
            _base(D, E, K_, I, b0, h, s.gb.a, s.gb.o, s.gb.h, s.eat, s.eo, s.eh)
            if abs(b0[0] + size / 2) < 1.6 + size and b0[1] + size > HC[1] - 1.9 and b0[2] + size > HC[2] - 1.5: _told(D, E, K_, I, b0, h, s.skull, KIND['head'])
            for a in of(bl): w, R3, at, k, part = s.pl['bodies'][a]; g = s.T[w]['grid']; _grid(D, E, K_, I, b0, h, g.a, g.o, g.h, R3, at, k, .05, KIND['body'], a, .058)
            a = of(lists[2]); a = np.sort(a); _cones(D, E, K_, I, T, b0, h, s.R[a], a, np.full(len(a), KIND['rib']), 0., .010, .02) if len(a) else None; I[K_ == KIND['rib']] = s.Ro[np.clip(I[K_ == KIND['rib']], 0, len(s.Ro) - 1)] if len(a) else 0
            a = np.sort(of(lists[1])); _cones(D, E, K_, I, T, b0, h, s.st[a], s.sto[a], np.full(len(a), KIND['stub']), soft, .03, .03) if len(a) else None
            a = np.sort(of(lists[0])); _cones(D, E, K_, I, T, b0, h, C[a], own[a], K[a], soft, .006, .0) if len(a) else None
            for a in of(al): w, R3, at, k, *_ = s.still[a]; g = s.AG[w]; _grid(D, E, K_, I, b0, h, g.a, g.o, g.h, R3, at, k, .018, KIND['arm'], a, .043)
            for a, (R3, at, k) in enumerate(s.nails):
                if (np.abs(at - b0 - size / 2) < size / 2 + .35).all(): _grid(D, E, K_, I, b0, h, s.NG.a, s.NG.o, s.NG.h, R3, at, k, .012, KIND['nail'], a, .28)
            if dense: i, j, k = q[i] * B; A = whole[k:k + B, j:j + B, i:i + B]; A[:] = D[:B, :B, :B]; return None
            if D.min() >= 0 or D.max() < 0: return None
            r = _nets(D, K_, I, *(int(v) * B + 2 for v in q[i]), NX, NY); return None if not len(r[0]) else (np.array(r[0], np.int64), np.array(r[1], np.float32), np.array(r[2], np.uint8), np.array(r[3], np.int32), np.array(r[4], np.int64).reshape(-1, 4))
        if dense:                                                # (every block's distances in one grid; where no block was needed, only inside or outside)
            whole = np.empty(n[::-1] * B, np.float32); z, y, x = (o[c] + np.arange(n[c] * B) * h for c in (2, 1, 0)); st = 4; c = np.stack(np.meshgrid(z[::st], y[::st], x[::st], indexing='ij')[::-1], -1); a = clay.sample(s.g0.a, s.g0.o, s.g0.h, c.reshape(-1, 3), .45).reshape(c.shape[:3]); whole[:] = np.repeat(np.repeat(np.repeat(a, st, 0), st, 1), st, 2)
        with ThreadPoolExecutor(4) as ex: R = [r for r in ex.map(one, go) if r is not None]
        if dense: return clay.Grid(whole, o, h)
        key = np.concatenate([r[0] for r in R]); P = o + (np.concatenate([r[1] for r in R]) - 2) * h; what = np.concatenate([r[2] for r in R]); who = np.concatenate([r[3] for r in R]); Q = np.concatenate([r[4] for r in R]); a = np.argsort(key); sk = key[a]; j = np.searchsorted(sk, Q); j = np.clip(j, 0, len(sk) - 1); ok = (sk[j] == Q).all(1); Q = a[j[ok]]
        # each quad cut along its shorter way
        d0 = ((P[Q[:, 0]] - P[Q[:, 2]]) ** 2).sum(1); d1 = ((P[Q[:, 1]] - P[Q[:, 3]]) ** 2).sum(1); w = (d0 <= d1)[:, None]; F = np.concatenate([np.where(w, Q[:, [0, 1, 2]], Q[:, [0, 1, 3]]), np.where(w, Q[:, [0, 2, 3]], Q[:, [1, 2, 3]])])
        # only the outside: what air does not reach is thrown away
        from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
        nc, lab = connected_components(coo_matrix((np.ones(len(Q) * 3, np.int8), (np.r_[Q[:, 0], Q[:, 1], Q[:, 2]], np.r_[Q[:, 1], Q[:, 2], Q[:, 3]])), shape=(len(P), len(P))), directed=False); cnt = np.bincount(lab); big = lab == cnt.argmax(); F = F[big[F[:, 0]]]; u = np.zeros(len(P), bool); u[np.unique(F)] = True; new = np.cumsum(u) - 1
        if say: print('blocks', len(go), 'of', len(q), 'points', int(u.sum()), 'triangles', len(F), 'shells thrown away', nc - 1, '%.0f s' % (time.time() - t))
        return P[u].astype(np.float32), new[F].astype(np.int32), what[u], who[u]
if __name__ == '__main__':
    import sys, look as L
    from place import O
    h = float(sys.argv[1]) if len(sys.argv) > 1 else .025; t = time.time(); S = Stuff(); print("%.0f s" % (time.time() - t)); V, F, what, who = S.carve(h, say=True); np.savez(WK + "skin_%d.npz" % round(h * 1000), V=V, F=F, what=what, who=who); print("%.0f s" % (time.time() - t))
    col = np.array([(.42, .20, .19), (.45, .16, .16), (.66, .58, .48), (.62, .32, .30), (.64, .55, .46), (.72, .66, .54), (.66, .62, .52), (.74, .70, .60), (.60, .50, .43), (.68, .62, .52), (.62, .42, .38), (.55, .48, .30), (.8, .75, .6)])[what]
    if len(sys.argv) > 2 and sys.argv[2] == '-': sys.exit()
    pv, pf = grow.pieces(dict(S.pl, arms=[a for a in S.pl['arms'] if a[5] != 'c'])); s = L.Scene(np.concatenate([V, pv]), np.concatenate([F, pf + len(V)]), C=np.concatenate([col, np.tile((.70, .64, .54), (len(pv), 1))])); at = (0, 5.9, 0); v = sys.argv[2] if len(sys.argv) > 2 else 'fbsh'
    if 'f' in v: L.save(O + 'skin_f.jpg', L.shoot(s, 0, 0, at, 13, 1400, 1260, ao=6))
    if 'b' in v: L.save(O + 'skin_b.jpg', L.shoot(s, 180, 0, at, 13, 1400, 1260, ao=6))
    if 's' in v: L.save(O + 'skin_s.jpg', L.shoot(s, 90, 0, at, 13, 900, 1260, ao=6))
    if 'h' in v: L.save(O + 'skin_h.jpg', L.shoot(s, 0, 0, HC + [0, -.6, 0], 4.2, 1000, 1000, ao=8), L.shoot(s, 55, 5, HC + [0, -.6, 0], 4.2, 1000, 1000, ao=8))
    print('%.0f s' % (time.time() - t))
