"""What he wears, as surfaces: the coat as it fell (its outside, and its inside where one can look in), the band of its
   collar down to the hem, the pink sash with its knot and two ends, the shorts. As the old man's (tools/elder/cloth.py),
   whose helpers these are: each a dict of P (where it is in the pictures), B (in the pose he is made in), F, uv (metres on
   the cloth), W (weights), kind, look."""
import place, numpy as np
exec(open(place.ELDER + 'cloth.py', encoding='utf8').read().split("if __name__ ==")[0])
@lru_cache(None)
def sheet(learnt=True):
    """the coat's one sheet, k = 3: (grid, where it fell, where it is in the pictures, weights, how far along each sleeve, where round it, which)"""
    g = G.grid(3); d = np.load(WD + 'coat_3.npz'); P, V0 = d['P'].copy(), g['V']; F = g['F']; T = R.tri(F); ix = g['idx']; k = 3
    if P.shape != V0.shape: raise SystemExit('drape.py 3 first')
    seam = np.array([ix[('s', sx, i, 0)] for sx in (1, -1) for i in range(g['ring'])]); ds = cKDTree(V0[seam]).query(V0)[0]; y = V0[:, 1]; n = len(P); on = np.zeros(n, bool); on[np.unique(F[g['part'] < 2])] = True
    low = ss(.985, .93, y) * on; P = P + (V0 - P) * low[:, None] * .45; P = smooth(P, T, np.clip(1 - ds / .03, 0, 1), 4); P = smooth(P, T, .5, 2)      # (the skirt's folds less even)
    X = np.zeros((n, NB)); h = ss(1.05, .96, y); c = ss(1.06, 1.22, y); X[:, ID['hips']] = h; X[:, ID['chest']] = c; X[:, ID['spine']] = np.maximum(0, 1 - h - c)
    # the skirt: six corners of it, each more of the lower part of it
    q = ss(.975, .78, y) * .94; q[~on] = 0; ph = np.degrees(np.arctan2(V0[:, 0], V0[:, 2] + .01)); C = [(38, 'skFL'), (92, 'skSL'), (146, 'skBL'), (214, 'skBR'), (268, 'skSR'), (322, 'skFR')]; X *= (1 - q)[:, None]
    for i, (a, b) in enumerate(C):
        lo, hi = C[i - 1][0], C[(i + 1) % 6][0]; r = (ph - a + 180) % 360 - 180; l, u = (a - lo) % 360, (hi - a) % 360; X[:, ID[b]] += np.where(r < 0, np.clip(1 + r / l, 0, 1), np.clip(1 - r / u, 0, 1)) * q
    te = float(G._t[3]); ring = g['ring']; ns = G.NS * k; S = np.zeros(n); psi = np.zeros(n); arm = np.zeros(n, int)
    for sx in (1, -1):
        for j in range(ns + 1):
            for i in range(ring): v = ix[('s', sx, i, j)]; S[v] = j / ns; psi[v] = i / ring; arm[v] = sx
    for sx, s in ((1, 'L'), (-1, 'R')):
        d = cKDTree(V0[[ix[('s', sx, i, 0)] for i in range(ring)]]).query(V0)[0]; b = on & (V0[:, 0] * sx > 0); hi = ss(1.24, 1.42, y); pit = np.exp(-(np.linalg.norm((V0 - np.array([.195 * sx, 1.23, -.012])) * [1, .75, 1], axis=1) / .085) ** 2)
        cl = np.clip(1 - d / .14, 0, 1) ** 1.2 * (.15 + .85 * hi) * .60; sh = np.clip(1 - d / .08, 0, 1) ** 1.2 * .45 * (.3 + .7 * hi); pt = pit * .72 * (1 - hi); tot = cl + sh + pt; X[b] *= (1 - tot)[b][:, None].clip(0, 1); X[b, ID['clav' + s]] += cl[b]; X[b, ID['sho' + s]] += sh[b]; X[b, ID['pit' + s]] += pt[b]
        m = arm == sx; t = S[m]; an = psi[m] * 2 * np.pi - G.TW(t); u = .5 - .5 * np.cos(an); low = ss(.30, .95, u); sho = ss(.34, .0, t) * .85; fa = ss(te - .15, te + .13, t); ua = np.clip(1 - sho - fa, 0, 1); far = ss(te + .02, 1.0, t); A = np.zeros((m.sum(), NB)); A[:, ID['sho' + s]] = sho
        A[:, ID['ua' + s]] = ua * (1 - .8 * low); A[:, ID['uah' + s]] = ua * .8 * low; A[:, ID['fa' + s]] = fa * (1 - .92 * low); A[:, ID['slv' + s]] = fa * .92 * low * (1 - far); A[:, ID['cuf' + s]] = fa * .92 * low * far
        f = ss(.0, .24, t)[:, None]; base = np.zeros((m.sum(), NB)); hh = ss(1.24, 1.42, V0[m, 1]); pp = .72 * (1 - hh); base[:, ID['pit' + s]] = pp; base[:, ID['sho' + s]] = .45 * (.3 + .7 * hh); base[:, ID['clav' + s]] = .60 * (.15 + .85 * hh); r = 1 - base.sum(1); base[:, ID['chest']] = r.clip(0, 1); X[m] = base * (1 - f) + A / A.sum(1, keepdims=True) * f
    X = np.maximum(X, 0); X /= X.sum(1, keepdims=True); X = smooth(X, T, np.maximum(np.clip(1 - ds / .09, 0, 1) * .9, .2), 20); X /= X.sum(1, keepdims=True); f = WD + 'coat_weights.npy'      # (learn.py's, if they are there)
    if learnt and os.path.exists(f): w = np.load(f); X = w if w.shape == X.shape else X
    return g, P, V0, X, S, psi, arm
import os
def hanten():
    g, B, P, X, S, psi, arm = sheet(); ix = g['idx']; k = 3; nf, nu, nr, nt, ns, na, ring = G.NF * k, G.NU * k, G.NR * k, G.NT * k, G.NS * k, g['na'], g['ring']; o = []; half = nu // 2; T = R.tri(g['F']); NB_, NP_ = R.normals(B, T), R.normals(P, T)
    def cut(name, at, n, m, uvs=None, flip=False, off=0.0, rows=None, cols=None, sn=1.0, **kw):   # (off: so far out from the sheet; sn: -1 where the sheet's own normals look inwards, the sleeves)
        rows = rows if rows is not None else range(n); cols = cols if cols is not None else range(m); I = np.array([[at(i, j) for j in cols] for i in rows]); _, u, v = arcs(P, at, n, m) if uvs is None else uvs; f = I.ravel()
        of = np.asarray(off(np.array(list(rows)), len(list(cols))) if callable(off) else off); of = sn * np.broadcast_to(of.reshape(-1, 1) if of.ndim == 1 else of, I.shape).ravel()[:, None]; rr, cc = np.array(list(rows)), np.array(list(cols))
        o.append(part(name, P[f] + NP_[f] * of, B[f] + NB_[f] * of, quads(len(rr), len(cc), flip=flip), np.stack([u[np.ix_(rr, cc)], v[np.ix_(rr, cc)]], -1).reshape(-1, 2), X[f], 'cloth', sp=np.stack([S[f], np.broadcast_to(np.array(cc, float), I.shape).ravel() / max(m - 1, 1)], 1), **kw)); return u, v
    def fr(i, j):   # row i from the hem, column j 0..nf+nu over the front from his right to his left
        c = j - half
        return ix[('t', c % na, i)] if i <= nt else ix[('f', min(max(c, 0), nf), i - nt)]
    def bk(i, j):
        c = j - half
        return ix[('t', (2 * nf + nu - c) % na, i)] if i <= nt else ix[('b', min(max(c, 0), nf), i - nt)]
    m = nf + nu + 1
    for nm, at in (('front', fr), ('back', bk)):
        c = range(half, half + nf + 1); cut(nm, at, nt + 1, m, flip=nm == 'back', look='sheet', view=nm); A, u2, v2 = arcs(P, at, nt + nr + 1, m); cut(nm + ' upper', at, nt + nr + 1, m, uvs=(A, u2, v2), flip=nm == 'back', rows=range(nt, nt + nr + 1), cols=c, look='sheet', view=nm)
        cut(nm + ' in', at, nt + 1, m, flip=nm != 'back', off=-.0035, rows=range(0, nt // 2, 3), cols=range(0, m, 3), look='lining', dark=1); cut(nm + ' edge', at, nt + 1, m, flip=nm != 'back', off=lambda r, c: np.array([0, -.0035]), rows=[0, 0], cols=range(0, m), look='lining')      # (its hem's thickness, and inside up to the sash)
        cut(nm + ' upper in', at, nt + nr + 1, m, uvs=(A, u2, v2), flip=nm != 'back', off=-.0035, rows=range(nt + nr % 2, nt + nr + 1, 2), cols=range(half, half + nf + 1, 2), look='lining', dark=1)      # (and round the neck, where one looks down into it)
    # the sleeves, opened along their lowest line; both on the same place of the picture
    c0 = ring // 2
    for sx, s in ((1, 'L'), (-1, 'R')):
        at = lambda i, j: ix[('s', sx, (j + c0) % ring, i)]; A, u, v = arcs(P, at, ns + 1, ring + 1); um = u - u[:, [c0]]; vm = np.repeat(v[:, [c0]] - v[0, c0], ring + 1, 1);      # (in true lengths: round the arm from its top, along it from the armhole)
        uv = (A, um, vm); f = np.array([[at(i, j) for j in range(ring + 1)] for i in range(ns + 1)]).ravel(); sn = np.sign((R.normals(B[f], quads(ns + 1, ring + 1, flip=sx < 0)) * NB_[f]).sum(1).mean())
        cut('sleeve' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx < 0, look='sleeve', view='sleeve', side=sx, sn=sn); cut('lip' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx < 0, off=lambda r, c: np.array([0, -.0042]), rows=[ns, ns], look='lining', side=sx, sn=sn)
        cut('sleeve in' + s, at, ns + 1, ring + 1, uvs=uv, flip=sx > 0, off=lambda r, c: -.0042 - .003 * ss(ns, ns - 8, r), rows=range(0, ns + 1), cols=range(0, ring + 1), look='lining', dark=2, side=sx, sn=sn)
    return o
# the collar's band: its free edge and its sewn one, from the hem of the left panel up and round the neck and down the right
IN = np.array([[-.1095, .6925], [-.1080, .780], [-.1025, .900], [-.0910, 1.000], [-.0745, 1.090], [-.0540, 1.150], [-.0225, 1.260], [-.0060, 1.320], [.0220, 1.400], [.0450, 1.460], [.0580, 1.500], [.0680, 1.562]])
OUT = np.array([[-.0445, .6925], [-.0425, .780], [-.0375, .900], [-.0280, 1.000], [-.0040, 1.090], [.0165, 1.150], [.0500, 1.260], [.0745, 1.320], [.0955, 1.400], [.1070, 1.460], [.1125, 1.495], [.1140, 1.525]])
IN2 = np.array([[-.0680, 1.562], [-.0600, 1.500], [-.0500, 1.460], [-.0280, 1.400], [-.0010, 1.320], [.0140, 1.260], [.0300, 1.190]]); OUT2 = np.array([[-.1140, 1.525], [-.1130, 1.495], [-.1080, 1.460], [-.0960, 1.400], [-.0760, 1.320], [-.0530, 1.250], [-.0340, 1.190]])
NECK_I = np.array([[.0700, 1.5745, -.030], [.0680, 1.5835, -.056], [.0480, 1.5900, -.089], [0, 1.5920, -.1060]]); NECK_O = np.array([[.1140, 1.5285, -.064], [.1060, 1.5270, -.096], [.0650, 1.5230, -.1290], [0, 1.5210, -.1420]])
def band():
    z = front_z(); M = 7; w = np.linspace(0, 1, M); lift = np.array([.0066, .0080, .0084, .0080, .0072, .0056, .0022])
    def run(I, O_, n):
        t = np.r_[0, np.cumsum(np.linalg.norm(np.diff((I + O_) / 2, axis=0), axis=1))]; t /= t[-1]; a, b = Pc(t, I), Pc(t, O_); return a(np.linspace(0, 1, n)), b(np.linspace(0, 1, n))
    def on(L_):   # (its height over the cloth: smooth along it, as it is stiffer than the coat)
        zz = z(L_[..., 0], L_[..., 1]); raw = zz.copy()
        for _ in range(14): zz[1:-1] = zz[1:-1] * .5 + (zz[:-2] + zz[2:]) * .25
        t = np.abs(L_[..., 1] - (G.BELT - G.droop(L_[..., 0], raw))); k = ss(.062, .030, t); return zz * (1 - k) + (np.minimum(raw, zz) - .0045) * k   # (drawn in under the sash)
    a, b = run(IN, OUT, 84); L_ = a[:, None] * (1 - w)[None, :, None] + b[:, None] * w[None, :, None]; L3 = np.dstack([L_, on(L_) + lift]); a, b = run(IN2, OUT2, 40); R2 = a[:, None] * (1 - w)[None, :, None] + b[:, None] * w[None, :, None]; low = ss(-.004, .010, R2[..., 0] - np.interp(R2[..., 1], IN[:, 1], IN[:, 0])); R3 = np.dstack([R2, on(R2) + lift * (1 - low) * .8 - low * .006])      # (under the left one)
    ni, no = np.r_[NECK_I, NECK_I[-2::-1] * [-1, 1, 1]], np.r_[NECK_O, NECK_O[-2::-1] * [-1, 1, 1]]; ends = (L3[-1], R3[0]); I = np.r_[ends[0][:1], ni, ends[1][:1]]; O_ = np.r_[ends[0][-1:], no, ends[1][-1:]]; t = np.r_[0, np.cumsum(np.linalg.norm(np.diff((I + O_) / 2, axis=0), axis=1))]; t /= t[-1]; q = np.linspace(0, 1, 36)[1:-1]; a, b = Pc(t, I)(q), Pc(t, O_)(q)
    N3 = a[:, None] * (1 - w)[None, :, None] + b[:, None] * w[None, :, None]; mid = np.sin(np.pi * w)[None, :, None] * .0075 * (np.sin(np.pi * q) ** .5)[:, None, None]; nn = np.cross(np.gradient(N3, axis=0), np.gradient(N3, axis=1)); nn /= np.linalg.norm(nn, axis=2, keepdims=True); nn *= np.sign((nn * (N3 - [0, 1.52, -.04])).sum(2, keepdims=True)); N3 = N3 + nn * mid
    A = np.r_[L3, N3, R3]
    for _ in range(4): A[1:-1] = A[1:-1] * .5 + (A[:-2] + A[2:]) * .25
    n = len(A); v = np.r_[0, np.cumsum(np.linalg.norm(np.diff(A[:, M // 2], axis=0), axis=1))]; W_ = .066; uv = np.stack([np.broadcast_to(w * W_, (n, M)), np.broadcast_to(v[:, None], (n, M))], -1); V = A.reshape(-1, 3); X = near_weights(V); F = quads(n, M); nz = R.normals(V, F)
    if (nz[: 60 * M, 2]).mean() < 0: F = F[:, ::-1]; nz = -nz
    side = np.r_[np.zeros(len(L3)), np.linspace(0, 1, len(N3)), np.ones(len(R3))]; tag = np.repeat(side, M); o = [part('band', V, V, F, uv.reshape(-1, 2), X, 'cloth', look='sheet', view='band', sp=np.stack([tag, np.tile(w, n)], 1))]
    # its free edge, as thick as it is, and what of its inside one sees standing by the neck
    e = A[:, 0]; ne = nz.reshape(n, M, 3)[:, 0]; inn = e - ne * .0075 + (A[:, 1] - A[:, 0]) * .12; E = np.stack([e, inn], 1); f = quads(n, 2); G_ = E.reshape(-1, 3); k = R.normals(G_, f); want = (A[:, 0] - A[:, 1])
    if ((k.reshape(n, 2, 3)[:, 0] * want).sum(1)).mean() < 0: f = f[:, ::-1]
    o.append(part('band edge', G_, G_, f, np.stack([np.broadcast_to([0, .008], (n, 2)), np.broadcast_to(v[:, None], (n, 2))], -1).reshape(-1, 2), X.reshape(n, M, NB)[:, [0, 0]].reshape(-1, NB), 'cloth', look='lining'))
    s0, s1 = 72, len(L3) + len(N3) + 8; q = np.arange(s0, s1); mm = M // 2; I = np.stack([A[q, 0] - ne[q] * .0075, A[q, mm] - ne[q] * .010, A[q, -1] - ne[q] * .010], 1); f = quads(len(q), 3); V = I.reshape(-1, 3); k = R.normals(V, f)
    if ((k.reshape(len(q), 3, 3)[:, 1] * ne[q]).sum(1)).mean() > 0: f = f[:, ::-1]
    o.append(part('band in', V, V, f, np.stack([np.broadcast_to([0, .033, .066], (len(q), 3)), np.broadcast_to(v[q][:, None], (len(q), 3))], -1).reshape(-1, 2), X.reshape(n, M, NB)[q][:, [0, mm, -1]].reshape(-1, NB), 'cloth', look='lining', dark=1))
    # below, the end of the band at the hem
    e0 = A[0]; f0 = e0 - nz.reshape(n, M, 3)[0] * .0070; V = np.r_[e0, f0]; f = quads(2, M); k = R.normals(V, f)
    if k[:, 1].mean() > 0: f = f[:, ::-1]
    o.append(part('band end', V, V, f, np.stack([np.tile(w * W_, 2), np.repeat([0, .007], M)], 1), np.tile(X.reshape(n, M, NB)[0], (2, 1)), 'cloth', look='lining')); return o
KN = np.array([G.KNOT, .977])
def belt():
    """the sash (6 cm wide, drawn together at its knot), the knot and its two ends; sp: (along it in metres from the knot, across it 0..1), for its woven pattern"""
    g, B, P, X, *_ = sheet(); o = []; n = 120; k0 = np.arctan2(KN[0] / G.A(BELT_Y), .95); ph = k0 + np.linspace(0, 2 * np.pi, n + 1); r = G.ring(ph, np.full(n + 1, G.BELT)); r[:, 1] = G.BELT - G.droop(r[:, 0], r[:, 2]); out = (r - [0, 0, -.01]) * [1, 0, 1]; out /= np.linalg.norm(out, axis=1, keepdims=True)
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(r, axis=0), axis=1))]; to = np.minimum(s, s[-1] - s); pull = np.exp(-(to / .052) ** 1.5); w = np.linspace(0, 1, 13); half = .0305 * (1 - .56 * pull); y = np.array([0, 1., 0]); cy = r[:, 1] + (KN[1] - r[:, 1]) * pull
    pr = np.interp(w, [0, .04, .14, .5, .86, .96, 1], [-.0015, .0040, .0068, .0074, .0068, .0040, -.0015]); lay = .0022 * ss(0, .03, s - .02) * ss(s[-1], s[-1] - .25, s); fold = .0036 * pull[:, None] * np.cos(w[None] * 2 * np.pi * 2.5 + .6) + .0010 * np.sin(s[:, None] * 34 + w[None] * 5) * ss(.02, .10, to)[:, None]; tw = np.stack([np.broadcast_to(np.sign(s[-1] / 2 - s)[:, None] * 0, (n + 1, len(w))), ((w[None] - .5) * 2 * half[:, None])], -1)
    A = r[:, None] * [1, 0, 1] + y * (cy[:, None] + tw[..., 1])[..., None] + out[:, None] * (pr[None] + lay[:, None] + fold + .0030 + .0055 * pull[:, None])[..., None]; m = len(w); V = A.reshape(-1, 3); F = quads(n + 1, m); q = R.normals(V, F)
    if (q * np.repeat(out, m, 0)).sum(1).mean() < 0: F = F[:, ::-1]
    W = near_weights(V); W[:] = W.reshape(n + 1, m, NB).mean(1, keepdims=True).repeat(m, 1).reshape(-1, NB); u = w * .061; o.append(part('belt', V, V, F, np.stack([np.broadcast_to(s[:, None], (n + 1, m)), np.broadcast_to(u, (n + 1, m))], -1).reshape(-1, 2), W, 'cloth', look='sash', sp=np.stack([np.broadcast_to(s[:, None], (n + 1, m)), np.broadcast_to(w, (n + 1, m))], -1).reshape(-1, 2)))
    zf = front_z(); c = np.array([KN[0], KN[1], float(zf(KN[0], KN[1])) + .0175]); bw = np.zeros((1, NB)); bw[0, ID['spine']] = .35; bw[0, ID['hips']] = .65
    # the knot: one turn of the sash over the rest, wider than high, its folds slanting
    a = np.linspace(-1, 1, 15); b = np.linspace(0, 2 * np.pi, 33); q = np.stack([np.broadcast_to(a[:, None] * .0245 * (1 - .10 * np.cos(b)[None] ** 2), (15, 33)), np.cos(b)[None] * (.0225 - .0085 * np.abs(a[:, None]) ** 3), np.sin(b)[None] * (.0165 - .0060 * np.abs(a[:, None]) ** 3)], -1); q = q + np.stack([np.zeros((15, 33)), np.cos(b)[None] * .0013 * np.sin(a[:, None] * 9 + b[None]), np.sin(b)[None] * .0016 * np.sin(a[:, None] * 9 + 1 + b[None])], -1); t = np.radians(-28); q = np.stack([q[..., 0] * np.cos(t) - q[..., 1] * np.sin(t), q[..., 0] * np.sin(t) + q[..., 1] * np.cos(t), q[..., 2]], -1); V = q.reshape(-1, 3); F = quads(15, 33); k = R.normals(V, F)
    if (k * V).sum(1).mean() < 0: F = F[:, ::-1]
    capA = [[0 * 33 + i, 0 * 33 + (i + 1) % 32, len(V)] for i in range(32)]; capB = [[14 * 33 + (i + 1) % 32, 14 * 33 + i, len(V) + 1] for i in range(32)]; V2 = np.r_[V, V[:32].mean(0)[None], V[14 * 33:14 * 33 + 32].mean(0)[None]]; F2 = np.r_[F, capA, capB]; k = R.normals(V2, F2)
    for i, f in ((-2, 0), (-1, 1)):
        if (k[i] @ V2[i]) < 0: j = slice(len(F) + 32 * f, len(F) + 32 * f + 32); F2[j] = F2[j][:, ::-1]
    sp_ = np.r_[np.stack([np.broadcast_to(b[None] * .02, (15, 33)), np.broadcast_to((a[:, None] + 1) / 2, (15, 33))], -1).reshape(-1, 2), [[0, 0], [0, 1]]]; o.append(part('belt knot', V2 + c, V2 + c, F2, np.r_[np.stack([np.broadcast_to(b[None] * .02, (15, 33)), np.broadcast_to(a[:, None] * .03, (15, 33))], -1).reshape(-1, 2), [[.06, -.036], [.06, .036]]], np.repeat(bw, len(V2), 0), 'cloth', look='sash', sp=sp_))
    def ribbon(name, C, w_, t, up, bone, fold_, far):
        """a strip of the sash, doubled, along C, swinging from its beginning"""
        C = np.asarray(C, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; s /= s[-1]; nn = 17; q = np.linspace(0, 1, nn); C = Pc(s, C)(q); w_ = np.interp(q, np.linspace(0, 1, len(w_)), w_); U = np.array(up, float); U = Pc(np.linspace(0, 1, len(U)), U)(q); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); U -= T * (U * T).sum(1, keepdims=True); U /= np.linalg.norm(U, axis=1, keepdims=True); N = np.cross(U, T); N *= np.sign(N[:, 2:3]); e = np.linspace(-1, 1, 11); k = (1 - q) ** 2
        bend = (.0048 * k[:, None] * np.cos(e[None] * 6.5) + fold_ * (np.abs(e[None]) ** 1.6 - .4) * (.35 + .65 * q[:, None])); top = C[:, None] + U[:, None] * (e[None, :, None] * w_[:, None, None] / 2) + N[:, None] * (bend + t / 2 * np.sqrt(np.clip(1 - e[None] ** 6, 0, 1)))[..., None]; bot = C[:, None] + U[:, None] * (e[None, :, None] * w_[:, None, None] / 2 * .985) + N[:, None] * (bend - t / 2 * np.sqrt(np.clip(1 - e[None] ** 6, 0, 1)))[..., None]; ring_ = np.concatenate([top, bot[:, ::-1]], 1); ring_ = np.concatenate([ring_, ring_[:, :1]], 1); m = ring_.shape[1]; V = ring_.reshape(-1, 3); F = quads(nn, m); kn = R.normals(V, F); ctr = np.repeat(C, m, 0)
        if (kn.reshape(nn, m, 3)[:, 1:10] * N[:, None]).sum(2).mean() < 0: F = F[:, ::-1]
        i0 = (nn - 1) * m; cap = np.array([[i0 + a_, i0 + a_ + 1, i0 + 21 - a_] for a_ in range(10)] + [[i0 + a_ + 1, i0 + 20 - a_, i0 + 21 - a_] for a_ in range(10)]); cn = np.cross(V[cap[0, 1]] - V[cap[0, 0]], V[cap[0, 2]] - V[cap[0, 0]])
        if cn @ T[-1] < 0: cap = cap[:, ::-1]
        d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; x = np.r_[(e + 1) / 2, (e[::-1] + 1) / 2, 0]; W = np.repeat(bw, len(V), 0); h = np.repeat(ss(.02, .55, q), m)[:, None]; W = W * (1 - h); W[:, ID[bone]] += h[:, 0]; o.append(part(name, V, V, np.r_[F, cap], np.stack([np.broadcast_to(d[:, None], (nn, m)), np.broadcast_to(np.r_[e, 2 - e[::-1], 3] * .03, (nn, m))], -1).reshape(-1, 2), W, 'cloth', look='sash', sp=np.stack([np.broadcast_to(far + d[:, None], (nn, m)), np.broadcast_to(x, (nn, m))], -1).reshape(-1, 2)))
    x, y0, z0 = c; on_ = lambda a, b, d: [a, b, float(zf(a, b)) + d]
    ribbon('belt end in', [[x - .010, y0 - .004, z0 + .004], on_(x - .032, y0 - .018, .019), on_(x - .058, y0 - .034, .013), on_(x - .079, y0 - .0475, .0095)], [.026, .040, .049, .052], .0050, [[.45, .85, .1], [.62, .80, .1], [.62, .80, .0]], 'endI', .0022, .33)
    ribbon('belt end out', [[x + .011, y0 - .006, z0 + .003], on_(x + .030, y0 - .020, .018), on_(x + .052, y0 - .037, .013), on_(x + .077, y0 - .0535, .0105)], [.026, .038, .045, .046], .0050, [[-.45, .85, .1], [-.62, .80, .1], [-.62, .80, .0]], 'endO', .0022, .71)
    return o
BELT_Y = G.BELT
def shorts():
    o = []; n, m = 19, 40; ys = np.r_[np.linspace(.80, .715, 5), np.linspace(.715, .5985, 15)[1:]]; th = np.linspace(0, 2 * np.pi, m + 1)
    xo = Pc([.5985, .64, .682, .74, .80], [.1990, .2085, .2085, .2010, .1940]); xi = Pc([.5985, .62, .64, .66, .682, .715, .80], [.0400, .0310, .0205, .0110, .0040, -.004, -.006]); zf = Pc([.5985, .66, .70, .80], [.1080, .1090, .106, .102]); zb = Pc([.5985, .66, .70, .80], [-.1110, -.1190, -.124, -.126])
    for sx, s in ((1, 'L'), (-1, 'R')):
        def tube_(off, rows=None):
            yy = ys if rows is None else ys[rows]; A = []
            for y in yy:
                a, b, f, r = float(xo(y)), float(xi(y)), float(zf(y)), float(zb(y)); c = np.array([(a + b) / 2, y, (f + r) / 2]); e = 2 / 2.7; p = np.stack([c[0] + ((a - b) / 2 + off) * G.sg(np.sin(th), e), np.full(m + 1, y), c[2] + ((f - r) / 2 + off) * G.sg(np.cos(th), e)], -1); fo = (.0034 * np.sin(5 * th + 9 * (y - .5) * 6) + .0022 * np.sin(8 * th - 30 * y + 1)) * ss(.70, .60, y) + .0032 * np.sin(3 * th - 40 * y); d = (p - c) * [1, 0, 1]; d /= np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9); A.append(p + d * fo[:, None])
            A = np.array(A) * [sx, 1, 1]; V = A.reshape(-1, 3); y = V[:, 1]; W = np.zeros((len(V), NB)); t = ss(.80, .66, y); hh = ss(.84, .74, y); W[:, ID['hips']] = 1 - hh; W[:, ID['hip' + s]] = hh * (1 - t); W[:, ID['th' + s]] = hh * t; return A, V, W / W.sum(1, keepdims=True)
        A, V, W = tube_(0.0); F = quads(n, m + 1); k = R.normals(V, F); c = np.array([.115 * sx, 0, 0])
        if ((k * ((V - c) * [1, 0, 1])).sum(1)).mean() < 0: F = F[:, ::-1]
        r = np.r_[0, np.cumsum(np.linalg.norm(np.diff(A[-1], axis=0), axis=1))]; h = .80 - ys; uv = np.stack([np.broadcast_to(r, (n, m + 1)), np.broadcast_to(-h[:, None], (n, m + 1))], -1).reshape(-1, 2); sp_ = np.stack([np.broadcast_to(th[None] / (2 * np.pi), (n, m + 1)), np.broadcast_to((ys - ys[-1])[:, None], (n, m + 1))], -1).reshape(-1, 2); o.append(part('shorts' + s, V, V, F, uv, W, 'cloth', look='shorts', side=sx, sp=sp_))
        rows = [18, 18, 17, 16, 15, 14, 12, 10]; A, V, W = tube_(-.0040, rows=rows); A[0] = tube_(0.0, rows=[18])[0][0]; V = A.reshape(-1, 3); F2 = quads(8, m + 1)
        if ((R.normals(V, F2) * ((V - c) * [1, 0, 1])).sum(1)).mean() > 0: F2 = F2[:, ::-1]
        o.append(part('shorts in' + s, V, V, F2, np.stack([np.broadcast_to(r, (8, m + 1)), np.broadcast_to(np.array([0, .004, .012, .020, .028, .037, .053, .070])[:, None] - .24, (8, m + 1))], -1).reshape(-1, 2), W, 'cloth', look='shorts', dark=1, side=sx, sp=np.stack([np.broadcast_to(th[None] / (2 * np.pi), (8, m + 1)), np.full((8, m + 1), .05)], -1).reshape(-1, 2)))
    return o
if __name__ == '__main__':
    import view as VW, cv2; from place import O
    o = hanten() + band() + belt() + shorts(); print(len(o), 'parts', sum(len(p['F']) for p in o), 'triangles'); C = {'sheet': (.60, .60, .57), 'sleeve': (.60, .60, .57), 'lining': (.45, .45, .43), 'sash': (.72, .36, .42), 'shorts': (.55, .55, .53)}
    V, *_ = K.body(); hf = H.read()[2][H.group('body')]; hy = V[hf].mean(1); hf = hf[((hy[:, 1] > 1.3) & (np.abs(hy[:, 0]) < .1)) | ((np.abs(hy[:, 0]) > .2) & (hy[:, 2] > .20)) | (hy[:, 1] < .66)]; VW.start(8, key=3.6, world=.4)
    for p in o: VW.put(p['B'], p['F'], VW.clay(tuple(a * .8 for a in C[p['look']]) if p['name'].startswith('band') else C[p['look']], .9))
    VW.put(V, hf, VW.clay((.5, .34, .26))); a = [VW.shot(e, t, f, 520, 600) for e, t, f in (((0, 1.3, 2.6), (0, 1.1, 0), 26), ((.10, 1.10, .75), (.06, .96, .1), 26), ((1.0, 1.8, 1.4), (0, 1.35, 0), 26), ((.3, 1.75, -1.2), (0, 1.45, 0), 26))]; cv2.imwrite(O + 'cloth.jpg', np.hstack(a), [1, 90])
