"""The rest of him: his skin (MakeHuman's, where it shows, rounded once more), his eyes, the split-toed boots and his
   short hair. Each part as in cloth.py; those without a cloth's own places get uv by xatlas. What the old man has as
   well (tools/elder/gear.py) is his."""
import place, re, numpy as np
_s = open(place.ELDER + 'gear.py', encoding='utf8').read().split("# the cloth round his head")[0]
def _r(a, b):
    global _s; assert _s.count(a) == 1, a; _s = _s.replace(a, b)
# his boots are a little higher and closer round the shin
_r("n = np.array([72, 86, 160])", "n = np.array([72, 98, 160])"); _r("cone((-.001, .085, .000), (0, .180, .004), .0365, .0440, (1, 1, 1.17))", "cone((-.001, .085, .000), (0, .195, .003), .0372, .0402, (1, 1, 1.12))")
_r("f = np.maximum(f, y - .157)", "f = np.maximum(f, y - (.1775 - .0085 * ss(-.012, .036, z)))"); _r("m, t2, uv = unwrap(v, t, cost=6.0)", "m, t2, uv = unwrap(v, t, cost=22.0)"); _r("k * .0016 * np.sin(y * 330", "k * .0021 * np.sin(y * 330"); _r("t.astype(np.uint32).ravel(); dst = np.zeros_like(i); k = mo.simplify(dst, i, v.astype(np.float32).copy(), target_index_count=6000 * 3", "t.astype(np.uint32).ravel(); dst = np.zeros_like(i); k = mo.simplify(dst, i, v.astype(np.float32).copy(), target_index_count=9000 * 3")
exec(compile(_s, place.ELDER + 'gear.py', 'exec')); TOE_OUT = np.array([.28, 0, 1.0]) / np.hypot(.28, 1)
def _halve(q, n):
    e = np.sort(np.r_[q[:, [0, 1]], q[:, [1, 2]], q[:, [2, 3]], q[:, [3, 0]]], 1); ue, ie = np.unique(e, axis=0, return_inverse=True); ie = ie.reshape(4, -1).T; E = ie + n; c = np.arange(len(q)) + n + len(ue)
    return np.r_[np.c_[q[:, 0], E[:, 0], c, E[:, 3]], np.c_[E[:, 0], q[:, 1], E[:, 1], c], np.c_[c, E[:, 1], q[:, 2], E[:, 2]], np.c_[E[:, 3], c, E[:, 2], q[:, 3]]], ue, ie
def refine(q, qt, A, T):
    """four quads for each, rounded as Catmull and Clark have it: what the points carry (A), and their places on the picture (T, only halved)"""
    n = len(A); Q, ue, ie = _halve(q, n); fp = A[q].mean(1); cnt = np.bincount(ie.ravel(), minlength=len(ue)); es = np.zeros((len(ue), A.shape[1])); np.add.at(es, ie.ravel(), np.repeat(fp, 4, 0)); mid = A[ue].mean(1); ep = np.where(cnt[:, None] == 2, (mid * 2 + es) / 4, mid)
    val = np.bincount(q.ravel(), minlength=n); v = np.maximum(val, 1)[:, None]; fa = np.zeros_like(A); np.add.at(fa, q.ravel(), np.repeat(fp, 4, 0)); ra = np.zeros_like(A); deg = np.zeros(n); b = np.zeros(n, bool); ba = np.zeros_like(A)
    for k in (0, 1): np.add.at(ra, ue[:, k], mid); np.add.at(deg, ue[:, k], 1)
    r = ue[cnt == 1]; b[r.ravel()] = True; np.add.at(ba, r[:, 0], A[r[:, 1]]); np.add.at(ba, r[:, 1], A[r[:, 0]]); vp = (fa / v + 2 * ra / np.maximum(deg, 1)[:, None] + (v - 3) * A) / v; vp = np.where(b[:, None], .75 * A + .125 * ba, vp); vp[val == 0] = A[val == 0]
    QT, ut, _ = _halve(qt, len(T)); return Q, QT, np.r_[vp, ep, fp], np.r_[T, T[ut].mean(1), T[qt].mean(1)]
def skin():
    V, jo, B, X = K.body(); P = K.body(bind=False, hands=False)[0]; W = K.skin(); _, T, F, FT, _ = H.read(); f = H.group('body'); q, qt = F[f], FT[f]; V = V.copy(); P = P.copy(); o = []; g = lambda A, *n: A[:, [ID[b] for b in n]].sum(1)
    for sx, s in ((1, 'L'), (-1, 'R')):   # the arm inside the sleeve a little thinner, so that the cloth never shows it
        fa = g(W, 'fa' + s, 'fat' + s) > .5; arm = g(W, 'sho' + s, 'ua' + s, 'uat' + s, 'fa' + s, 'fat' + s) > .5
        for U, E, Q in ((V, fit.ELB_B, fit.WRI_B), (P, fit.ELB, fit.WRI)):
            E, Q, S = E * [sx, 1, 1], Q * [sx, 1, 1], fit.SHO * [sx, 1, 1]
            for a, b, m in ((E, Q, arm & fa), (S, E, arm & ~fa)): t = np.clip(((U[m] - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); c = a + (b - a) * t[:, None]; k = 1 - .28 * ss(.44, .06, t) if b is Q else np.full(len(t), .72); U[m] = c + (U[m] - c) * k[:, None]
    for U in (V, P):   # the shin inside the boot likewise, and the thigh inside the shorts
        for sx, s in ((1, 'L'), (-1, 'R')):
            m = (U[:, 0] * sx > 0) & (g(W, 'sh' + s, 'ft' + s, 'knee' + s, 'th' + s, 'hip' + s) > .5) & (np.arange(len(U)) < 13380); a = fit.ANK * [sx, 0, 1] + [0, 0, .004]; k = 1 - .20 * ss(.195, .160, U[m][:, 1]); U[m] = np.c_[a[0] + (U[m][:, 0] - a[0]) * k, U[m][:, 1], a[2] + (U[m][:, 2] - a[2]) * k]
            k = 1 - .07 * ss(.605, .66, U[m][:, 1]); a = np.array([.112 * sx, 0, -.004]); U[m] = np.c_[a[0] + (U[m][:, 0] - a[0]) * k, U[m][:, 1], a[2] + (U[m][:, 2] - a[2]) * k]
    c = P[q].mean(1); w = W[q].mean(1); head = (g(w, 'head', 'neck', 'jaw', 'lids', 'brow', 'eyeL', 'eyeR') > .35) | ((np.abs(c[:, 0]) < .125) & (c[:, 1] > 1.25) & (c[:, 2] > .0)) | ((np.abs(c[:, 0]) < .11) & (c[:, 1] > 1.49)); cb = V[q].mean(1); down = lambda s: ((cb - fit.SHO * [s, 1, 1]) @ ((fit.ELB_B - fit.SHO) * [s, 1, 1])) / ((fit.ELB_B - fit.SHO) @ (fit.ELB_B - fit.SHO)); arm = lambda s: (g(w, 'uat' + s, 'fa' + s, 'fat' + s, 'hand' + s, 'f1' + s, 'f2' + s, 'thb' + s) > .6) & (down(1 if s == 'L' else -1) > .84)      # (from just above the elbow: the rest is never seen, and came through the coat)
    for name, m, r in (('head', head, 1), ('armL', arm('L'), 1), ('armR', arm('R'), 1), ('legL', (c[:, 0] > 0) & (c[:, 1] < .69) & (c[:, 1] > .125) & (g(w, 'hipL', 'thL', 'kneeL', 'shL', 'ftL') > .5), 1)):
        u, inv = np.unique(q[m], return_inverse=True); q1 = inv.reshape(-1, 4); ut, it = np.unique(qt[m], return_inverse=True); t1 = it.reshape(-1, 4); A = np.c_[P[u], V[u], W[u]]; T1 = T[ut]
        for _ in range(r): q1, t1, A, T1 = refine(q1, t1, A, T1)
        v, t, tr = split(q1, t1); PP, VV, WW = A[v, :3], A[v, 3:6], np.maximum(A[v, 6:], 0); WW /= WW.sum(1, keepdims=True); uv = T1[t]; a3 = np.linalg.norm(np.cross(PP[tr[:, 1]] - PP[tr[:, 0]], PP[tr[:, 2]] - PP[tr[:, 0]]), axis=1).sum(); e1, e2 = uv[tr[:, 1]] - uv[tr[:, 0]], uv[tr[:, 2]] - uv[tr[:, 0]]; a2 = np.abs(e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]).sum(); o.append(part(name, PP, VV, tr, uv * np.sqrt(a3 / a2) * [1, -1], WW, 'skin', look='face' if name == 'head' else 'skin', mh=uv))
    l = o[-1]; W2 = l['W'].copy()   # (the right leg is the left one's mirror image, on the same place of the picture)
    for n in ('hip', 'th', 'knee', 'sh', 'ft', 'toe'): W2[:, [ID[n + 'L'], ID[n + 'R']]] = l['W'][:, [ID[n + 'R'], ID[n + 'L']]]
    o.append(part('legR', l['P'] * [-1, 1, 1], l['B'] * [-1, 1, 1], l['F'][:, ::-1], l['uv'], W2, 'skin', look='skin', mh=l['mh'])); return o
def eyes():
    """each a ball with its cornea, turning by its own bone; only its front"""
    V, *_ = K.body(); F = H.read()[2]; o = []
    for s, n in (('L', 'helper-l-eye'), ('R', 'helper-r-eye')):
        e = K.EYE(V, n[7]); r = np.linalg.norm(V[np.unique(F[H.group(n)])] - e, axis=1).max(); a = np.r_[np.linspace(0, .52, 7), np.linspace(.52, 1.62, 8)[1:]]; t = np.linspace(0, 2 * np.pi, 29); R_ = r * (1 + .050 * np.clip(1 - (a / .50) ** 2, 0, 1) ** .8); d = np.stack([np.sin(a)[:, None] * np.cos(t), np.sin(a)[:, None] * np.sin(t), np.broadcast_to(np.cos(a)[:, None], (len(a), len(t)))], -1); v = (e + d * R_[:, None, None]).reshape(-1, 3); f = quads(len(a), len(t))
        if (R.normals(v, f) * (v - e)).sum(1).mean() < 0: f = f[:, ::-1]
        uv = np.stack([a[:, None] * np.cos(t), a[:, None] * np.sin(t)], -1).reshape(-1, 2) * r; o.append(part('eye' + s, v, v, f, uv, one('eye' + s, len(v)), 'eye', look='eye', at=np.repeat(e[None], len(v), 0)))
    return o
INSIDE = .1425      # (MakeHuman's picture: below this the head's skin is the inside of his mouth)
def _laid(name, V):
    """a thing MakeHuman gives with a body (its .obj and .mhclo), laid on V as it says there -> points, quads, places on its picture, the body's point each is laid by"""
    v, t, f, ft = [], [], [], []
    for l in open(place.MX + name + '.obj', encoding='utf8', errors='ignore'):
        a = l.split()
        if not a: continue
        if a[0] == 'vt': t.append([float(x) for x in a[1:3]])
        elif a[0] == 'v': v.append(0)
        elif a[0] == 'f': q = [x.split('/') for x in a[1:]]; q = q + q[2:3] * (4 - len(q)); f.append([int(x[0]) - 1 for x in q]); ft.append([int(x[1]) - 1 for x in q])
    k = np.ones(3); P = []; by = []; on = False
    for l in open(place.MX + name + '.mhclo', encoding='utf8', errors='ignore'):
        a = l.split()
        if not a or a[0][0] == '#': continue
        if a[0][1:] == '_scale': i = 'xyz'.index(a[0][0]); k[i] = abs(V[int(a[1]), i] - V[int(a[2]), i]) / float(a[3])
        elif a[0] == 'verts': on = True
        elif on and re.match(r'-?[0-9]', a[0]) and len(P) < len(v):
            i = [int(x) for x in a[:3]] if len(a) > 3 else [int(a[0])] * 3; w = [float(x) for x in a[3:6]] if len(a) > 3 else [1, 0, 0]; d = np.array([float(x) for x in a[6:9]] if len(a) > 8 else [0, 0, 0]); P.append(sum(V[j] * x for j, x in zip(i, w)) + d * k); by.append(i[0])
        elif on: break
    return np.array(P), np.array(f), np.array(t), np.array(ft), np.array(by)
def mouth():
    """his teeth in their gums, the upper ones going with his head and the lower ones with his jaw, and his tongue"""
    V, *_ = K.body(); F = H.read()[2]; low = np.unique(F[H.group('helper-lower-teeth')]); o = []
    for n, f in (('teeth', 'teeth/teeth_base/teeth_base'), ('tongue', 'tongue/tongue01/tongue01')):
        P, q, T, qt, by = _laid(f, V); P = P - np.where((n == 'teeth') & ~np.isin(by, low), .0030, 0)[:, None] * [0, 1, 0];      # (the upper ones a little lower: seen as he bares them)
        v, t, tr = split(q, qt); uv = T[t]; p = P[v]; a3 = np.linalg.norm(np.cross(p[tr[:, 1]] - p[tr[:, 0]], p[tr[:, 2]] - p[tr[:, 0]]), axis=1).sum(); e1, e2 = uv[tr[:, 1]] - uv[tr[:, 0]], uv[tr[:, 2]] - uv[tr[:, 0]]; a2 = np.abs(e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]).sum(); W = one('head', len(v)); W[(np.isin(by, low) if n == 'teeth' else by >= 0)[v]] = one('jaw', 1); m = p[tr].mean(1); nn = np.cross(p[tr[:, 1]] - p[tr[:, 0]], p[tr[:, 2]] - p[tr[:, 0]]); nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
        if n == 'teeth': tr = tr[(nn * (m - [0, 1.606, .062]) * [1, .25, 1]).sum(1) > -.004]      # (the backs of them are never seen)
        u, i = np.unique(tr, return_inverse=True); o.append(part(n, p[u], p[u], i.reshape(-1, 3), uv[u] * np.sqrt(a3 / a2) * [1, -1], W[u], 'wet', look=n, mh=uv[u]))
    return o
# ---- his hair: a short crop, black, its sides cut away to the skin, the top combed forward and to his left from the crown
CROWN = np.array([-.004, 1.800, -.066])
def around(p): return np.arctan2(p[..., 2], np.abs(p[..., 0]))      # (pi/2 before, 0 the side, -pi/2 behind)
_lo = Pc([-1.60, -1.10, -.80, -.62, -.50, -.10, .02, .10, .26, .41, .54, .66, .77, .88, 1.00, 1.27, 1.60], [1.598, 1.600, 1.612, 1.640, 1.686, 1.690, 1.672, 1.652, 1.652, 1.657, 1.677, 1.698, 1.717, 1.740, 1.760, 1.774, 1.773])
def line(p): return p[..., 1] - _lo(np.clip(around(p), -1.6, 1.6))      # (how far inside the hair a place of the head is, metres up from its lower edge)
_full = Pc([-1.60, -.90, -.55, .0, .35, .60, .77, .90, 1.10, 1.60], [1.688, 1.706, 1.734, 1.742, 1.726, 1.730, 1.749, 1.768, 1.784, 1.786])
def thick(p): return ss(0, 1, (p[..., 1] - _lo(np.clip(around(p), -1.6, 1.6))) / np.maximum(_full(np.clip(around(p), -1.6, 1.6)) - _lo(np.clip(around(p), -1.6, 1.6)), .004))      # (0 at the edge, 1 where it is as dense as on top: how the clippers left it)
def long_(p):
    """how long it is there (m)"""
    y = p[..., 1]; t = around(p); side = ss(1.735, 1.792, y); top = .0275 * ss(-.7, .9, t) + .021 * (1 - ss(-.7, .9, t)); return thick(p) * (.0035 + (top - .0035) * side)
def flow(p, n):
    """the way it lies, along the skin"""
    d = p - CROWN; d = d + np.array([.026, 0, .012]) * ss(1.76, 1.80, p[..., 1])[..., None]; r = np.linalg.norm(d[..., [0, 2]], axis=-1); d = d + np.array([0, -.10, 0]) * ss(1.79, 1.72, p[..., 1])[..., None]; up = (ss(.70, 1.15, around(p)) * ss(1.750, 1.772, p[..., 1]) * (.25 + .75 * ss(-.062, -.022, p[..., 0])))[..., None]; d = d / np.maximum(r, .03)[..., None]; d = d * (1 - up) + up * np.array([.62, .62, .30]); s = np.exp(-(r / .020) ** 2)[..., None]; d = d * (1 - s) + s * np.stack([d[..., 2], d[..., 1] * 0, -d[..., 0]], -1); d = d - n * (d * n).sum(-1, keepdims=True); return d / np.maximum(np.linalg.norm(d, axis=-1, keepdims=True), 1e-9)
@lru_cache(None)
def scalp():
    """the skin under his hair, finer: (points, normals, quads)"""
    V, *_ = K.body(); W = K.skin(); _, T, F, FT, _ = H.read(); f = H.group('body'); q = F[f]; c = V[q].mean(1); m = (W[q].mean(1)[:, [ID['head'], ID['brow']]].sum(1) > .3) & (c[:, 1] > 1.575) & (line(c) > -.016); u, inv = np.unique(q[m], return_inverse=True); q1 = inv.reshape(-1, 4); A = np.c_[V[u]]; T1 = A[:, :2]; t1 = q1
    for i in range(3): q1, t1, A, T1 = refine(q1, t1, A, T1)
    n = R.normals(A, R.tri(q1)); n = smooth(n, R.tri(q1), 1.0, 6); n /= np.linalg.norm(n, axis=1, keepdims=True); return A, n, q1
def hair():
    """the bulk of it, a cap that ends in the skin; and the locks standing out of it (two lots: many for near by, a quarter of them for farther off)"""
    v, n, q = scalp(); o = []; g = np.random.default_rng(77); L = long_(v); k = thick(v); keep = k[q].max(1) > .34; th = L * (.30 + .20 * ss(1.76, 1.80, v[:, 1])) * ss(.34, .8, k) + .0010 * k - .0014 * (1 - ss(.34, .62, k)); fl = flow(v, n); across = np.cross(n, fl); a = (v * across).sum(1); al = (v * fl).sum(1); lock = np.sin(a * 420 + 1.7 * np.sin(al * 90) + 1.1 * np.sin(a * 133)) * .5 + np.sin(a * 900 + 2 * np.sin(al * 70)) * .25; p = v + n * (th + k * lock * (.0004 + .06 * L))[:, None] + fl * (L * .25)[:, None]
    qq = q[keep]; u, inv = np.unique(qq, return_inverse=True); t = R.tri(inv.reshape(-1, 4)); p = p[u]; p = smooth(p, t, 1.0, 1); d = p - np.array([0, 1.715, .012]); d /= np.linalg.norm(d, axis=1, keepdims=True); ax_ = np.array([0, .94, -.34]); ax_ /= np.linalg.norm(ax_); e2 = np.cross(ax_, [1., 0, 0]); th_ = np.arccos(np.clip(d @ ax_, -1, 1)); ph_ = np.arctan2(d @ e2, d[:, 0]); uv = np.stack([th_ * np.cos(ph_), th_ * np.sin(ph_)], 1) * .098; o.append(part('hair', p, p, t, uv, one('head', len(p)), 'hair', look='hair'))      # (spread out flat from the crown: one piece)
    # the locks: narrow leaves, each from its root along the way the hair lies, up and over
    c = v[q].mean(1); nn = n[q].mean(1); nn /= np.linalg.norm(nn, axis=1, keepdims=True); ar = np.linalg.norm(np.cross(v[q[:, 1]] - v[q[:, 0]], v[q[:, 3]] - v[q[:, 0]]), axis=1); Lc = np.maximum(long_(c), .017 * ss(.80, 1.15, around(c)) * ss(.04, .40, thick(c))); w = ar * ss(.0060, .014, Lc) * (.45 + .9 * ss(1.77, 1.80, c[:, 1])); w /= w.sum()
    for lv, (N, wd, seg) in enumerate(((2300, .0033, 4), (460, .0085, 3))):
        i = g.choice(len(c), N, p=w, replace=False); r = c[i] + (g.random((N, 3)) - .5) * .0016; m = nn[i]; l = Lc[i] * g.uniform(.85, 1.30, N) * 1.42; f = flow(r, m); clump = np.stack([np.sin(r @ np.array([310., 90, 170]) + 1), np.sin(r @ np.array([-130., 240, 210]) + 4), np.sin(r @ np.array([190., -160, 280]))], 1); f = f + clump * .15 + g.normal(0, .06, (N, 3)); f -= m * (f * m).sum(1, keepdims=True); f /= np.linalg.norm(f, axis=1, keepdims=True); fr = ss(.60, 1.25, around(r)); top = ss(1.755, 1.80, r[:, 1]); sd = ss(.040, .066, np.abs(r[:, 0])) * (1 - .6 * fr); lift = (.10 + .26 * top + .30 * fr) * g.uniform(.7, 1.3, N) * (1 - .85 * sd); l = l * (1 - .30 * sd); s = np.linspace(0, 1, seg + 1); pts = []; pos = r + m * (Lc[i] * .12)[:, None]
        for j in range(seg + 1):
            pts.append(pos.copy()); e = s[j]; d = m * (lift * (1.5 - 1.75 * e))[:, None] + f + np.array([0, -.10, 0]) * e * e + sd[:, None] * (-m * .30 * e + np.array([0, -.35, 0]) * e); d /= np.linalg.norm(d, axis=1, keepdims=True); pos = pos + d * (l / seg)[:, None]
        C = np.stack(pts, 1); Tn = np.gradient(C, axis=1); Tn /= np.linalg.norm(Tn, axis=2, keepdims=True); tilt = g.normal(0, .38, N); S = np.cross(Tn, m[:, None]); S /= np.maximum(np.linalg.norm(S, axis=2, keepdims=True), 1e-9); S = S * np.cos(tilt)[:, None, None] + np.cross(Tn, S) * np.sin(tilt)[:, None, None]; W_ = wd * g.uniform(.7, 1.35, N)[:, None] * np.array([.80, 1.0, .85, .55, .0] if seg == 4 else [.85, 1.0, .70, .0])[None]; A, B_ = C - S * W_[..., None] / 2, C + S * W_[..., None] / 2; nr = np.cross(S, Tn); nr *= np.sign((nr * m[:, None]).sum(2, keepdims=True))
        # (two points across, the last one its tip)
        V_ = np.concatenate([np.stack([A[:, :-1], B_[:, :-1]], 2).reshape(N, -1, 3), C[:, -1:]], 1); per = V_.shape[1]; f0 = []
        for j in range(seg - 1): a_, b_, c_, d_ = j * 2, j * 2 + 1, j * 2 + 3, j * 2 + 2; f0 += [[a_, b_, c_], [a_, c_, d_]]
        f0.append([(seg - 1) * 2, (seg - 1) * 2 + 1, per - 1]); f0 = np.array(f0); F_ = (f0[None] + np.arange(N)[:, None, None] * per).reshape(-1, 3); VV = V_.reshape(-1, 3); fn = np.cross(VV[F_[:, 1]] - VV[F_[:, 0]], VV[F_[:, 2]] - VV[F_[:, 0]]); bad = (fn * np.repeat(m, len(f0), 0)).sum(1).reshape(N, -1).mean(1) < 0; j = np.repeat(bad, len(f0)); F_[j] = F_[j][:, ::-1]
        nv = np.repeat(nr[:, :-1], 2, 1) + (np.array([-.6, .6])[None, None, :, None] * S[:, :-1, None]).reshape(N, -1, 3); nv = np.concatenate([nv, nr[:, -1:]], 1); nv = nv * .5 + m[:, None] * .8; nv /= np.linalg.norm(nv, axis=2, keepdims=True); u0 = g.uniform(.002, .038 - wd, N); x = np.r_[np.tile([0, 1], seg), .5]; y = np.r_[np.repeat(s[:-1], 2), 1]; uv = np.stack([u0[:, None] + x[None] * wd, .003 + y[None] * .034 * np.ones((N, 1))], -1).reshape(-1, 2); root = np.tile(.34 + .66 * ss(0, .7, y), N) * np.repeat(.80 + .20 * g.random(N), per)
        o.append(part('locks%d' % lv, VV, VV, F_, uv, one('head', len(VV)), 'hair', look='lock', N0=nv.reshape(-1, 3), ao0=root))
    x, y = np.meshgrid(np.linspace(0, .040, 5), np.linspace(0, .040, 5)); V = np.stack([x.ravel() - .02, y.ravel() + 2.4, 0 * x.ravel()], 1); o.append(part('swatch', V, V, quads(5, 5), np.stack([x.ravel(), y.ravel()], 1), one('head', 25), 'hair', look='swatch')); return o      # (what the locks are painted with: a piece of the picture only)
def all_(): return skin() + eyes() + mouth() + boots() + hair()
if __name__ == '__main__':
    import view as VW, cv2, cloth, time, sys; from place import O; t = time.time(); o = all_(); print({p['name']: len(p['F']) for p in o}, round(time.time() - t, 1)); v = scalp()[0]; print('scalp top %.4f back %.4f side %.4f' % (v[:, 1].max(), v[:, 2].min(), np.abs(v[v[:, 1] > 1.72][:, 0]).max())); C = {'skin': (.52, .33, .24), 'boot': (.72, .72, .70), 'hair': (.030, .028, .028), 'eye': (.75, .73, .70)}; L = {'sash': (.72, .36, .42), 'shorts': (.55, .55, .53), 'lining': (.45, .45, .43), 'sole': (.5, .32, .16)}; VW.start(12)
    for p in o + cloth.hanten() + cloth.band() + cloth.belt() + cloth.shorts():
        if p['name'] in ('locks1', 'swatch'): continue
        VW.put(p['B'], p['F'], VW.clay(L.get(p['look'], C.get(p['kind'], (.60, .60, .57))), .5 if p['kind'] == 'hair' else .75))
    a = [VW.shot(e, c, f, 500, 620) for e, c, f in (((0, 1.3, 3.2), (0, .93, 0), 34), ((0, 1.72, .95), (0, 1.70, .02), 20), ((-.95, 1.74, .22), (0, 1.70, 0), 20), ((.55, 1.95, -.80), (0, 1.70, 0), 20), ((.75, .45, .75), (.16, .10, .03), 22))]; cv2.imwrite(O + 'gear.jpg', np.hstack(a), [1, 90])
