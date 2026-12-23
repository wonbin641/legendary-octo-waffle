"""The rest of him: his skin (MakeHuman's, where it shows), eyes, the split-toed boots, the twisted cloth round his head,
   his hair, the glasses and the pistol. Each part as in cloth.py; those without a cloth's own places get uv by xatlas."""
import bpy   # (for its mathutils)
import numpy as np, bones as K, fit, garment as G, rast_e as R, human as H
from cloth import part, quads, smooth
from scipy.interpolate import PchipInterpolator as Pc
from scipy.spatial import cKDTree
from scipy import ndimage as nd
from functools import lru_cache
ID, NB, ss = K.ID, K.NB, K.ss
def one(b, n): W = np.zeros((n, NB)); W[:, ID[b]] = 1; return W
def split(q, qt):
    """points used with more than one place on the picture made into as many -> (which point, which place, triangles)"""
    k = q.astype(np.int64) * 100000 + qt; u, inv = np.unique(k, return_inverse=True); return u // 100000, u % 100000, R.tri(inv.reshape(q.shape))
def skin():
    V, jo, B, X = K.body(); P = K.body(bind=False, hands=False)[0]; W = K.skin(); _, T, F, FT, _ = H.read(); f = H.group('body'); q, qt = F[f], FT[f]; V = V.copy(); P = P.copy(); rs = K.rest(); o = []
    # the arm inside the sleeve drawn in towards its bone, so that the cloth never shows it
    for sx, s in ((1, 'L'), (-1, 'R')):
        arm = W[:, [ID[b + s] for b in ('sho', 'ua', 'fa', 'fat')]].sum(1) > .5
        for U, E, Q in ((V, fit.ELB_B, fit.WRI_B), (P, fit.ELB, fit.WRI)):
            E, Q, S = E * [sx, 1, 1], Q * [sx, 1, 1], fit.SHO * [sx, 1, 1]
            for a, b, m in ((E, Q, W[:, ID['fa' + s]] + W[:, ID['fat' + s]] > .5), (S, E, W[:, ID['fa' + s]] + W[:, ID['fat' + s]] <= .5)):
                m = m & arm; t = np.clip(((U[m] - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); c = a + (b - a) * t[:, None]; k = 1 - .30 * ss(.72, .40, t) if b is Q else np.full(len(t), .70); U[m] = c + (U[m] - c) * k[:, None]
    # the shin inside the boot likewise
    for U in (V, P):
        for sx in (1, -1): m = (U[:, 0] * sx > 0) & (W[:, [ID[b + ('L' if sx > 0 else 'R')] for b in ('sh', 'ft', 'knee')]].sum(1) > .5) & (np.arange(len(U)) < 13380); a = fit.ANK * [sx, 0, 1] + [0, 0, .004]; k = 1 - .16 * ss(.185, .150, U[m][:, 1]); U[m] = np.c_[a[0] + (U[m][:, 0] - a[0]) * k, U[m][:, 1], a[2] + (U[m][:, 2] - a[2]) * k]
    c = P[q].mean(1); w = W[q].mean(1); g = lambda *n: w[:, [ID[b] for b in n]].sum(1); head = (g('head', 'neck') > .35) | ((np.abs(c[:, 0]) < .105) & (c[:, 1] > 1.27) & (c[:, 2] > .0)) | ((np.abs(c[:, 0]) < .10) & (c[:, 1] > 1.50))
    for name, m in (('head', head), ('armL', g('faL', 'fatL', 'handL', 'f1L', 'f2L', 'thumb') > .6), ('armR', g('faR', 'fatR', 'handR', 'trig') > .6), ('legL', (c[:, 0] > 0) & (c[:, 1] < .70) & (c[:, 1] > .125) & (g('hipL', 'thL', 'kneeL', 'shL', 'ftL') > .5))):
        v, t, tr = split(q[m], qt[m]); a3 = np.linalg.norm(np.cross(P[v][tr[:, 1]] - P[v][tr[:, 0]], P[v][tr[:, 2]] - P[v][tr[:, 0]]), axis=1).sum(); uv = T[t]; e1, e2 = uv[tr[:, 1]] - uv[tr[:, 0]], uv[tr[:, 2]] - uv[tr[:, 0]]; a2 = np.abs(e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]).sum(); o.append(part(name, P[v], V[v], tr, uv * np.sqrt(a3 / a2), W[v], 'skin', look='skin', src=v, mh=t))
    l = o[-1]; W2 = l['W'].copy()   # (the right leg is the left one's mirror image, on the same place of the picture)
    for n in ('hip', 'th', 'knee', 'sh', 'ft', 'toe'): W2[:, [ID[n + 'L'], ID[n + 'R']]] = l['W'][:, [ID[n + 'R'], ID[n + 'L']]]
    o.append(part('legR', l['P'] * [-1, 1, 1], l['B'] * [-1, 1, 1], l['F'][:, ::-1], l['uv'], W2, 'skin', look='skin', src=l['src'], mh=l['mh']))
    for s, n in (('L', 'helper-l-eye'), ('R', 'helper-r-eye')):
        f = F[H.group(n)]; e = V[np.unique(f)]; e = (e.max(0) + e.min(0)) / 2; f = f[V[f].mean(1)[:, 2] > e[2] + .002]; v, tr = np.unique(R.tri(f), return_inverse=True); o.append(part('eye' + s, P[v], V[v], tr.reshape(-1, 3), (V[v] - e)[:, :2] * [1, -1], one('head', len(v)), 'eye', look='eye', at=np.repeat(e[None], len(v), 0)))   # (their front halves, painted straight from before)
    return o
def unwrap(P, F, **k):
    """-> (which point each new one is, triangles, places in metres)"""
    import xatlas; a = xatlas.Atlas(); a.add_mesh(P.astype(np.float32), F.astype(np.uint32)); c = xatlas.ChartOptions(); c.max_cost = k.get('cost', 4.0); c.normal_seam_weight = 1.0; q = xatlas.PackOptions(); q.bilinear = False; q.padding = 0; q.create_image = False; a.generate(c, q); m, t, uv = a[0]; uv = uv.astype(float) * [a.width, a.height]
    e1, e2 = uv[t[:, 1]] - uv[t[:, 0]], uv[t[:, 2]] - uv[t[:, 0]]; p = P[m]; a3 = np.linalg.norm(np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]), axis=1).sum(); a2 = np.abs(e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]).sum(); return m.astype(int), t.astype(int), uv * np.sqrt(a3 / a2)
def wrapped(name, P, B, F, W, kind, **k): c = k.pop('cost', 4.0); m, t, uv = unwrap(P, F, cost=c); return part(name, P[m], B[m], t, uv, W[m], kind, **k)
TOE_OUT = np.array([.36, 0, 1.0]) / np.hypot(.36, 1)
def afoot(v):   # from the foot's own place (x outwards, z to its toes, under the ankle) to his left foot
    f = TOE_OUT; return np.stack([v[..., 0] * f[2] + v[..., 2] * f[0], v[..., 1], -v[..., 0] * f[0] + v[..., 2] * f[2]], -1) + [fit.ANK[0], 0, fit.ANK[2]]
@lru_cache(None)
def boot():
    """his left boot in its own place: rounded pieces run together, the big toe by itself"""
    from skimage.measure import marching_cubes; h = .0018; lo = np.array([-.062, .010, -.078]); n = np.array([72, 86, 160]); g = np.stack(np.meshgrid(*[lo[i] + np.arange(n[i]) * h for i in range(3)], indexing='ij'), -1)
    def cone(a, b, r0, r1, sc=(1, 1, 1)):
        a, b, sc = (np.array(q, float) for q in (a, b, sc)); p = (g - a) / sc; d = (b - a) / sc; t = np.clip((p @ d) / (d @ d), 0, 1); return (np.linalg.norm(p - t[..., None] * d, axis=-1) - (r0 + (r1 - r0) * t)) * sc.min()
    def join(*f):
        o = f[0]
        for q, k in f[1:]: e = np.clip(.5 + .5 * (o - q) / k, 0, 1); o = o * (1 - e) + q * e - k * e * (1 - e)
        return o
    body = join(cone((0, .044, -.026), (0, .046, -.018), .0345, .0350, (1, 1.12, 1.02)), (cone((-.008, .040, -.02), (-.020, .031, .128), .031, .0245), .014), (cone((.008, .036, -.02), (.024, .028, .100), .030, .0235), .014), (cone((-.002, .090, .006), (-.008, .044, .105), .0345, .0245, (1, 1, 1)), .020), (cone((-.001, .085, .000), (0, .180, .004), .0365, .0440, (1, 1, 1.17)), .018))
    big = join(cone((-.022, .031, .118), (-.0290, .0275, .177), .0245, .0200, (1, .92, 1)), (body, .012)); small = join(cone((.000, .029, .118), (.0110, .0245, .170), .0230, .0160, (1, .95, 1)), (cone((.018, .028, .108), (.0225, .0235, .158), .0215, .0155, (1, .95, 1)), .010), (cone((.031, .027, .095), (.0345, .0225, .141), .0185, .0145, (1, .95, 1)), .010), (body, .012))
    x, y, z = g[..., 0], g[..., 1], g[..., 2]; xs = -.0072 + .02 * np.clip(z - .13, 0, 1); cut = .0021 * ss(.128, .150, z); f = np.minimum(np.where(x < xs, big, 9), np.where(x >= xs, small, 9)); f = np.where((np.abs(x - xs) < .012) & (z > .11), np.maximum(np.where(x < xs, big, small), cut * 1.0 - np.abs(x - xs)), f)
    # the cloth's folds round the ankle, and what of it is over the sole only
    k = np.exp(-((y - .083) / .030) ** 2) * ss(-.03, .035, z + .01); f = f - k * .0016 * np.sin(y * 330 + z * 70 + 2.2 * np.sin(x * 60)); f = np.maximum(f, y - .157); f = np.maximum(f, .0130 - y); f = nd.gaussian_filter(f, .9); v, t, _, _ = marching_cubes(f, 0.0, spacing=(h, h, h)); v = v + lo
    import trimesh, meshoptimizer as mo
    if trimesh.Trimesh(v, t, process=False).volume < 0: t = t[:, ::-1]
    global _OUT; _OUT = (f < 0)[:, (y[0, :, 0] < .050)].any(1), lo, h
    v = smooth(v, t, 1.0, 5); i = t.astype(np.uint32).ravel(); dst = np.zeros_like(i); k = mo.simplify(dst, i, v.astype(np.float32).copy(), target_index_count=6000 * 3, target_error=.01); t = dst[:k].reshape(-1, 3).astype(int); u, inv = np.unique(t, return_inverse=True); return v[u], inv.reshape(-1, 3)
def sole():
    """the rubber under it, a finger thick, with the split between the toes"""
    from skimage.measure import find_contours; boot(); M, lo, h = _OUT; D = nd.gaussian_filter(nd.distance_transform_edt(~M) - nd.distance_transform_edt(M), 1.5) * h; c = max(find_contours(np.pad(D, 3, constant_values=1), .0024), key=len)[:-1] - 3; c = c * h + [lo[0], lo[2]]; l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.r_[c, c[:1]], axis=0), axis=1))]; n = 72; q = np.linspace(0, l[-1], n, endpoint=False); p = np.stack([np.interp(q, l, np.r_[c[:, k], c[:1, k]]) for k in (0, 1)], 1); a = .5 * np.sum(p[:, 0] * np.roll(p[:, 1], -1) - np.roll(p[:, 0], -1) * p[:, 1]); p = p if a > 0 else p[::-1]
    d = np.roll(p, -1, 0) - np.roll(p, 1, 0); d /= np.linalg.norm(d, axis=1, keepdims=True); nn = np.c_[d[:, 1], -d[:, 0]]; up = .007 * ss(.12, .20, p[:, 1]); rows = [(-.0050, 0), (-.0010, .0010), (0, .0045), (-.0003, .0165), (-.0016, .0205), (-.0080, .0215)]; V = np.concatenate([np.c_[p[:, 0] + nn[:, 0] * o, y + up * (1 - .35 * y / .02), p[:, 1] + nn[:, 1] * o] for o, y in rows]); F = []
    for r in range(len(rows) - 1):
        for i in range(n): j = (i + 1) % n; a, b, c_, d_ = r * n + i, r * n + j, (r + 1) * n + j, (r + 1) * n + i; F += [[a, c_, b], [a, d_, c_]]
    from mathutils.geometry import tessellate_polygon; from mathutils import Vector; t = [list(f) for f in tessellate_polygon([[Vector((*q, 0)) for q in p]])]; F = np.array(F + t); N = R.normals(V, F[: 2 * n * (len(rows) - 1)]); r = V - np.r_[V.mean(0)]
    if (N[2 * n: 4 * n, [0, 2]] * nn[np.tile(np.arange(n), 2)]).sum(1).mean() < 0: F[: 2 * n * (len(rows) - 1)] = F[: 2 * n * (len(rows) - 1), ::-1]
    k = np.cross(V[F[-len(t):, 1]] - V[F[-len(t):, 0]], V[F[-len(t):, 2]] - V[F[-len(t):, 0]])[:, 1]; F[-len(t):][k > 0] = F[-len(t):][k > 0][:, ::-1]; return V, F
def boots():
    v, t = boot(); v = afoot(v); o = []; r = K.rest(); y, z = v[:, 1], v[:, 2]; m, t2, uv = unwrap(v, t, cost=6.0); a, b = r['toeL'], r['ftL']; ax = np.array([a[0] - b[0], 0, a[2] - b[2]]); ax /= np.linalg.norm(ax); d = (v - [a[0], 0, a[2]]) @ ax; toe = ss(-.022, .022, d); sh = ss(.085, .135, y) * .85; W = np.zeros((len(v), NB)); W[:, ID['toeL']] = toe * (1 - sh); W[:, ID['shL']] = sh; W[:, ID['ftL']] = np.maximum(0, 1 - toe * (1 - sh) - sh)
    vs, ts = sole(); vs = afoot(vs); d = (vs - [a[0], 0, a[2]]) @ ax; toe = ss(-.022, .022, d); Ws = np.zeros((len(vs), NB)); Ws[:, ID['toeL']] = toe; Ws[:, ID['ftL']] = 1 - toe; ms, t3, u3 = unwrap(vs, ts, cost=6.0)
    o.append(part('soleL', vs[ms], vs[ms], t3, u3, Ws[ms], 'boot', look='sole', side=1)); W3 = np.zeros_like(Ws); W3[:, ID['toeR']] = Ws[:, ID['toeL']]; W3[:, ID['ftR']] = Ws[:, ID['ftL']]; q = vs * [-1, 1, 1]; o.append(part('soleR', q[ms], q[ms], t3[:, ::-1], u3, W3[ms], 'boot', look='sole', side=-1))
    o.append(part('bootL', v[m], v[m], t2, uv, W[m], 'boot', look='boot', side=1)); W2 = np.zeros_like(W)
    for n in ('toe', 'sh', 'ft'): W2[:, ID[n + 'R']] = W[:, ID[n + 'L']]
    q = v * [-1, 1, 1]; o.append(part('bootR', q[m], q[m], t2[:, ::-1], uv, W2[m], 'boot', look='boot', side=-1)); return o
# the cloth round his head: the middle of the rope
def ring(t):
    """t 0 before, pi/2 his left, pi behind"""
    x = .1035 * np.sin(t); c = np.cos(t); z = np.where(c > 0, .1085 * c, .1110 * c) - .0005; return np.stack([x, 1.7855 - (.1075 - z) * .285 + .006 * np.abs(np.sin(t)) ** 3, z], -1)
def headband():
    o = []; n, m = 96, 12; t = np.linspace(0, 2 * np.pi, n + 1); C = ring(t); T = np.gradient(ring(np.linspace(0, 2 * np.pi, n + 1)), axis=0); T[0] = T[-1] = T[0] + T[-1]; T /= np.linalg.norm(T, axis=1, keepdims=True); Y = np.array([0, 1., 0]); N = np.cross(np.repeat(Y[None], n + 1, 0), T); N /= np.linalg.norm(N, axis=1, keepdims=True); N *= np.sign((N * (C - [0, 1.75, 0])).sum(1, keepdims=True)); U = np.cross(T, N); U *= np.sign(U[:, 1:2]); a = np.linspace(np.pi, 3 * np.pi, m + 1);   # (its seam on the inside)
    th = .0128 - .0022 * ss(2.2, 3.1, np.minimum(t, 2 * np.pi - t)); tw = 11 * t
    r = th[:, None] * (1 + .13 * np.cos(2 * (a[None] - tw[:, None])) + .05 * np.cos(3 * a[None] - 2 * tw[:, None] + 1)) * (1 + .05 * np.sin(5 * t + 1))[:, None]; A = C[:, None] + N[:, None] * (np.cos(a)[None, :, None] * r[..., None] * .86) + U[:, None] * (np.sin(a)[None, :, None] * r[..., None] * 1.12); V = A.reshape(-1, 3); F = quads(n + 1, m + 1); k = R.normals(V, F)
    if (k * (V - np.repeat(C, m + 1, 0))).sum(1).mean() < 0: F = F[:, ::-1]
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; o.append(part('headband', V, V, F, np.stack([np.broadcast_to((a[None] - np.pi) * .0125, (n + 1, m + 1)), np.broadcast_to(s[:, None], (n + 1, m + 1))], -1).reshape(-1, 2), one('head', len(V)), 'boot', look='tenugui', tw=np.stack(np.broadcast_arrays((a[None] - tw[:, None]), s[:, None]), -1).reshape(-1, 2)))
    c = K.rest()['knot'] + [0, .000, -.008]; p, q = np.meshgrid(np.linspace(-np.pi / 2, np.pi / 2, 12), np.linspace(0, 2 * np.pi, 17), indexing='ij'); V = np.stack([np.cos(p) * np.cos(q) * .0165, np.sin(p) * .0185, np.cos(p) * np.sin(q) * .013], -1).reshape(-1, 3); V *= (1 + .10 * np.sin(np.arctan2(V[:, 1], V[:, 0]) * 3 + V[:, 2] * 120))[:, None]; F = quads(12, 17)
    if (R.normals(V, F) * V).sum(1).mean() < 0: F = F[:, ::-1]
    o.append(wrapped('head knot', V + c, V + c, F, one('head', len(V)), 'boot', look='tenugui'))
    # its two ends, hanging out and down behind
    for i, (sx, C_, wd) in enumerate(((-1, [[-.004, -.002, -.004], [-.022, -.010, -.017], [-.044, -.024, -.021], [-.066, -.042, -.017], [-.071, -.047, -.016]], [.013, .024, .032, .037, .037]), (1, [[.004, -.002, -.004], [.022, -.012, -.018], [.044, -.030, -.022], [.064, -.050, -.018], [.068, -.055, -.016]], [.013, .023, .030, .034, .034]))):
        C = np.array(C_); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; s /= s[-1]; q = np.linspace(0, 1, 12); C = Pc(s, C)(q); w = Pc(np.linspace(0, 1, 5), wd)(q); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); U = np.cross(T, [0, .15, -1.]); U /= np.linalg.norm(U, axis=1, keepdims=True); N = np.cross(U, T); N *= np.sign(-N[:, 2:3]); e = np.linspace(-1, 1, 7); A = C[:, None] + U[:, None] * (e[None, :, None] * w[:, None, None] / 2) + N[:, None] * ((.0035 * np.cos(e * 5.5 + 1 + i)[None] * (.4 + q[:, None]))[..., None]); f = quads(12, 7); V = A.reshape(-1, 3)
        if (R.normals(V, f)[:, 2]).mean() > 0: f = f[:, ::-1]
        bk = V - np.repeat(N, 7, 0) * .0016; V2 = np.r_[V, bk]; F = np.r_[f, f[:, ::-1] + len(V)]; W = np.zeros((len(V2), NB)); h = np.tile(np.repeat(ss(.05, .7, q), 7), 2); W[:, ID['head']] = 1 - h; W[:, ID['knot']] = h; uv = np.tile(np.stack([np.broadcast_to((e + 1) * .018 + i * .045, (12, 7)), np.broadcast_to((q * .08)[:, None], (12, 7))], -1).reshape(-1, 2), (2, 1)); o.append(part('head end%d' % i, V2 + c, V2 + c, F, uv, W, 'boot', look='tenugui'))
    return o
def hair():
    """a shell over the scalp: high and combed back on top, close at the sides and the neck"""
    V, *_ = K.body(); W = K.skin(); _, T, F, FT, _ = H.read(); f = H.group('body'); q = F[f]; c = V[q].mean(1); ears = np.zeros(len(V), bool)
    N = R.normals(V[:13380], R.tri(q)); m = (W[:, ID['head']][q].mean(1) > .3) & (c[:, 1] > 1.60) & (line(c) > -.012); q = q[m]; u, inv = np.unique(q, return_inverse=True); v = V[u]; n = N[u]; tq = inv.reshape(-1, 4)
    # twice as fine, rounded
    def sub(v, n, q):
        e = np.sort(np.r_[q[:, [0, 1]], q[:, [1, 2]], q[:, [2, 3]], q[:, [3, 0]]], 1); ue, ie = np.unique(e, axis=0, return_inverse=True); ie = ie.reshape(4, -1).T + len(v); mv = np.r_[v, v[ue].mean(1), v[q].mean(1)]; mn = np.r_[n, n[ue].mean(1), n[q].mean(1)]; c = np.arange(len(q)) + len(v) + len(ue); return mv, mn, np.r_[np.c_[q[:, 0], ie[:, 0], c, ie[:, 3]], np.c_[ie[:, 0], q[:, 1], ie[:, 1], c], np.c_[c, ie[:, 1], q[:, 2], ie[:, 2]], np.c_[ie[:, 3], c, ie[:, 2], q[:, 3]]]
    v, n, q2 = sub(v, n, tq); v, n, q2 = sub(v, n, q2); t = R.tri(q2); v = smooth(v, t, 1.0, 4); n = smooth(n, t, 1.0, 12); n /= np.linalg.norm(n, axis=1, keepdims=True)
    l = line(v); e = ss(-.002, .022, l); x, y, z = v.T; ring_y = 1.7855 - (.1075 - z) * .285; top = ss(-.004, .050, y - ring_y); th = .0060 + .0065 * top + .0285 * top * ss(-.005, .088, z) * ss(.080, .025, np.abs(x)); th = th * (1 - .45 * ss(-.03, -.10, z)); band = np.exp(-((y - ring_y) / .013) ** 2); th = th * (1 - .55 * band)
    # combed back from the brow in locks: ridges along the way it lies
    th = th * (1 - .62 * ss(.060, .078, np.abs(x)) * ss(1.765, 1.735, y) * ss(-.03, .01, z)); ac, al = comb(v); lock = np.sin(ac * 175 + 1.3 * np.sin(al * 24) + 1.7 * np.sin(ac * 61)) * .5 + np.sin(ac * 420 + 1.6 * np.sin(al * 31) + 2) * .3
    th = th + e * lock * (.0005 + .0009 * top); p = v + n * (th * e - .0045 * (1 - e))[:, None] + np.array([0, .25, -1.])  * (e * top * .004)[:, None]
    p = smooth(p, t, 1.0, 1); return [wrapped('hair', p, p, t, one('head', len(p)), 'hair', look='hair', cost=8.0)]
def comb(p):
    """the way his hair lies -> (across it, along it), metres: back over the top, back and down at the sides, down behind"""
    x, y, z = p.T; top = x * (1 + .9 * ss(.05, -.02, z) * 0) * .105 / np.maximum(.105 - .25 * np.clip(z - .02, 0, .1), .05); back = np.arctan2(x, .05 - np.minimum(z, 0)) * .115; side = np.sign(x) * (y * .86 + z * .51 - 1.52); ws = ss(.052, .078, np.abs(x)) * ss(-.085, -.045, z) * ss(1.835, 1.80, y); wb = ss(-.02, -.07, z) * (1 - ws); q = top * (1 - wb) + back * wb
    return np.where(ws > .5, side, q), np.where(ws > .5, z * .86 - y * .51, z * .8 + y * .6)
def line(p):
    """how far inside the hair a place of the head is (m; less than 0: skin): the brow's line, the temples, before the ears, the neck"""
    x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]; t = np.arctan2(z + .012, x)   # (pi/2 before, 0 the side, -pi/2 behind)
    lo = Pc([-1.6, -1.1, -.75, -.45, -.12, .02, .12, .30, .48, .62, .80, 1.05, 1.3, 1.6], [1.640, 1.640, 1.650, 1.668, 1.722, 1.735, 1.706, 1.702, 1.735, 1.778, 1.797, 1.812, 1.820, 1.8225]); return y - lo(np.clip(t, -1.6, 1.6))
def pipe(C, r, m=6, closed=False):
    C = np.asarray(C, float); n = len(C); T = (np.roll(C, -1, 0) - np.roll(C, 1, 0)) if closed else np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); a0 = np.array([0, 0, 1.]) if abs(T[0, 2]) < .8 else np.array([0, 1., 0]); U = a0 - T[0] * (a0 @ T[0]); U /= np.linalg.norm(U); A = []; r = np.broadcast_to(r, n)
    for i in range(n): U = U - T[i] * (U @ T[i]); U /= np.linalg.norm(U); S = np.cross(T[i], U); a = np.linspace(0, 2 * np.pi, m, endpoint=False); A.append(C[i] + (np.cos(a)[:, None] * U + np.sin(a)[:, None] * S) * r[i])
    V = np.array(A).reshape(-1, 3); F = []
    for i in range(n if closed else n - 1):
        for j in range(m): a, b = i * m + j, i * m + (j + 1) % m; c, d = ((i + 1) % n) * m + (j + 1) % m, ((i + 1) % n) * m + j; F += [[a, b, c], [a, c, d]]
    return V, np.array(F)
LENS = np.array([.0425, 1.7125, .1165])
def rim(k=1.0, n=28):
    """the edge of his left lens (x, y): a big pilot's drop, flat above"""
    a = np.linspace(0, 2 * np.pi, n, endpoint=False); e = 2 / 2.7; x = G.sg(np.cos(a), e) * .0335; y = G.sg(np.sin(a), e) * .0265; x = x + .0035 * (y / .0265) * -.4 + (y < 0) * (-y / .0265) ** 2 * .003; y = y + .0015 * x / .0335; return np.stack([x * k, y * k], -1)
def curve(q, sx=1):   # onto the glasses' slight wrap
    x = q[:, 0] + LENS[0]; return np.stack([x * sx, q[:, 1] + LENS[1], LENS[2] + .004 - 1.9 * (x - .012) ** 2 - .10 * (q[:, 1] + .01)], -1)
def glasses():
    P, F = [], []; n = 0
    def add(c, r, m=6, closed=False):
        nonlocal n; v, f = pipe(c, r, m, closed); P.append(v); F.append(f + n); n += len(v)
    for sx in (1, -1):
        add(curve(rim(), sx), .00125, 6, True); a = curve(np.array([[.034, .012]]), sx)[0]; ear = np.array([.0880 * sx, 1.7265, .004]); add(Pc([0, .08, .16, .75, 1], [a, a + [.0085 * sx, .001, -.004], [a[0] + .0125 * sx, a[1] + .001, a[2] - .014], ear, ear + [-.001 * sx, -.017, -.026]])(np.linspace(0, 1, 14)), np.linspace(.0017, .0013, 14), 6); p = curve(np.array([[-.030, -.004]]), sx)[0]; add([p, p + [-.0035 * sx, -.001, -.006], p + [-.002 * sx, -.006, -.011]], .0009, 5); add([p + [-.002 * sx, -.002, -.0115], p + [-.0015 * sx, -.0065, -.0125], p + [-.001 * sx, -.011, -.012]], [.0018, .0028, .0018], 6)
    for y, u in ((.0225, .0012), (.0085, .0022)): a, b = curve(np.array([[-.0310 if y < .02 else -.024, y]]), 1)[0], curve(np.array([[-.0310 if y < .02 else -.024, y]]), -1)[0]; m = (a + b) / 2 + [0, u, .0022]; add(Pc([0, .5, 1], [a, m, b])(np.linspace(0, 1, 7)), .0011, 6)
    P, F = np.concatenate(P), np.concatenate(F); return [wrapped('glasses', P, P, F, one('head', len(P)), 'gold', look='gold', cost=20.0)]
def settle(v, ramp=None):
    """the last of the fit to the pictures' outlines, measured height by height: the head a centimetre further forward, the
    jaw, the ears and the neck about as much wider either side (the eyes and the glasses left as they are)"""
    v = np.array(v, float); x, y, z = v.T; ax = np.abs(x); side = Pc([1.47, 1.54, 1.58, 1.60, 1.62, 1.64, 1.66, 1.68, 1.70, 1.73, 1.765, 1.79], [0, .0070, .0125, .0140, .0100, .0090, .0115, .0125, .0110, .0065, .0005, 0])(np.clip(y, 1.47, 1.79))
    a, b = ramp if ramp else (np.interp(y, [1.60, 1.66], [0, .052]), np.interp(y, [1.60, 1.66], [.055, .086])); v[:, 0] += np.sign(x) * side * ss(a, b, ax); v[:, 2] += .010 * ss(1.53, 1.625, y); return v
def shin(v):
    """the same for his legs: the calves an eighth thinner than MakeHuman's old man has them, the knee a little broader and flatter"""
    v = np.array(v, float); x, y, z = v.T; ax = np.abs(x); Y = [.19, .22, .26, .30, .34, .38, .42, .46, .50, .54, .58]; f = lambda q: Pc(Y, q)(np.clip(y, .19, .58)); cx = np.interp(y, [.20, .32, .40, .44, .48, .56, .60], [.1534, .1493, .1468, .1435, .1310, .1244, .1243]); cz = np.interp(y, [.20, .26, .32, .40, .44, .48, .56, .60], [-.0144, -.0225, -.0225, -.0158, -.0077, .0067, .0075, .0130])
    v[:, 0] = np.sign(x) * (cx + (ax - cx) * f([1, .92, .92, .94, .91, .88, .89, .98, 1.05, 1.02, 1]) - .003 * ss(.20, .26, y) * ss(.60, .54, y)); v[:, 2] = cz + (z - cz) * f([1, .92, .90, .91, .89, .87, .83, .87, .93, .97, 1]); return v
def lenses():
    V, F, n = [], [], 0
    for sx in (1, -1):
        for k in (1.0,):
            r = curve(rim(.985), sx); c = curve(np.zeros((1, 2)), sx) + [0, 0, .0006]; v = np.r_[c, r]; f = np.array([[0, 1 + i, 1 + (i + 1) % len(r)] for i in range(len(r))]); f = f if sx > 0 else f[:, ::-1]; V.append(v); F.append(f + n); n += len(v)
    return np.concatenate(V), np.concatenate(F)
def slab(poly, hw, bev, z=None):
    """a side view (z forward, y up; counter-clockwise from his right... either way) made hw thick to either side with its edges cut off"""
    from mathutils.geometry import tessellate_polygon; from mathutils import Vector
    p = np.asarray(poly, float); a = .5 * np.sum(p[:, 0] * np.roll(p[:, 1], -1) - np.roll(p[:, 0], -1) * p[:, 1]); p = p if a > 0 else p[::-1]; n = len(p); hw = np.broadcast_to(np.asarray(hw, float), n) if np.ndim(hw) == 0 else (np.asarray(hw, float) if a > 0 else np.asarray(hw, float)[::-1]); d0 = p - np.roll(p, 1, 0); d1 = np.roll(p, -1, 0) - p; d0 /= np.linalg.norm(d0, axis=1, keepdims=True); d1 /= np.linalg.norm(d1, axis=1, keepdims=True); n0, n1 = np.c_[-d0[:, 1], d0[:, 0]], np.c_[-d1[:, 1], d1[:, 0]]; b = n0 + n1; b /= np.maximum((b * n0).sum(1, keepdims=True), .35); inn = p + b * bev
    rings = [np.c_[-hw, inn[:, 1], inn[:, 0]], np.c_[-(hw - bev), p[:, 1], p[:, 0]], np.c_[hw - bev, p[:, 1], p[:, 0]], np.c_[hw, inn[:, 1], inn[:, 0]]]; V = np.concatenate(rings); F = []
    for r in range(3):
        for i in range(n): j = (i + 1) % n; q = [r * n + i, r * n + j, (r + 1) * n + j, (r + 1) * n + i]; F += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]
    t = np.array(tessellate_polygon([[Vector((*q, 0)) for q in inn]])); F += [list(f) for f in t] + [[c + 3 * n for c in f[::-1]] for f in t]; F = np.array(F); import trimesh; m = trimesh.Trimesh(V, F, process=False); m.fix_normals(multibody=False); return np.asarray(m.vertices), np.asarray(m.faces)
def gun_frame():
    """-> (origin: where the bore's line passes over the web of his right hand, axes as columns: his left, up, forward)"""
    V, jo, *_ = K.body(); w = jo['wrist.R'][0]; k2, k3, k4, k5 = (jo['finger%d-1.R' % n][0] for n in (2, 3, 4, 5)); fwd = k3 - w; fwd /= np.linalg.norm(fwd); up = k2 - k5; up -= fwd * (up @ fwd); up /= np.linalg.norm(up); left = np.cross(up, fwd); left /= np.linalg.norm(left); return w, k2, k3, k4, k5, fwd, up, left
def pistol():
    """the video's big steel pistol, in metres: z forward from the back of the slide, y up from the bore, x his left"""
    o = []; S = []
    def add(v, f, bone): S.append((v, f, bone))
    add(*slab([[0, -.0065], [0, .0135], [.010, .0165], [.150, .0165], [.156, .0145], [.156, .004], [.150, -.0065]], .0148, .0022), 'slide')                     # the slide
    add(*slab([[.150, -.0060], [.150, .0165], [.205, .0165], [.216, .0140], [.219, .0095], [.219, -.0060], [.214, -.0095], [.150, -.0095]], .0142, .0026), 'gun')     # the heavy barrel before it
    add(*slab([[.020, .0160], [.020, .0205], [.034, .0205], [.034, .0160]], .0035, .0007), 'slide'); add(*slab([[.196, .0160], [.199, .0215], [.206, .0215], [.212, .0160]], .0018, .0005), 'gun')   # sights
    add(*slab([[.030, .0162], [.030, .0180], [.140, .0180], [.140, .0162]], .0050, .0006), 'slide')                                                              # the rib
    add(*slab([[.004, -.0065], [.150, -.0065], [.214, -.0095], [.212, -.0190], [.205, -.0225], [.112, -.0235], [.040, -.0300], [.012, -.0270], [-.008, -.0180], [-.010, -.0110]], .0125, .0020), 'gun')   # the frame
    v, f = pipe(Pc([0, .2, .42, .6, .78, 1], [[0, -.0215, .1085], [0, -.0400, .1085], [0, -.0555, .1005], [0, -.0580, .0830], [0, -.0545, .0640], [0, -.0420, .0480]])(np.linspace(0, 1, 13)), .0036, 6); add(v * [1.35, 1, 1], f, 'gun')   # the guard
    add(*slab([[.079, -.0250], [.086, -.0250], [.0835, -.0370], [.0865, -.0480], [.0825, -.0485], [.077, -.0370]], .0032, .0009), 'gun')                              # the trigger
    add(*slab([[-.006, -.0170], [.052, -.0290], [.047, -.0500], [.0405, -.0850], [.0370, -.1170], [-.0200, -.1130], [-.0170, -.0900], [-.0085, -.0550], [-.0080, -.0380], [-.0150, -.0240]], .0150, .0045), 'gun')   # the grip
    add(*slab([[-.0205, -.1120], [.0380, -.1165], [.0385, -.1235], [-.0215, -.1190]], .0135, .0020), 'gun')                                                          # the magazine's foot
    add(*slab([[-.004, -.0080], [.004, .0060], [-.003, .0125], [-.012, .0130], [-.013, .0085], [-.008, .0020], [-.012, -.0120]], .0040, .0010), 'gun')                 # the hammer
    v, f = pipe([[0, .0055, .2175], [0, .0055, .2196]], [.0074, .0074], 14); add(v, f, 'gun'); v, f = pipe([[0, .0055, .2196], [0, .0055, .190]], [.0062, .0058], 14); add(v, f[:, ::-1] if True else f, 'gun')
    return S
BORE = np.array([0, .0055, 0])
def gun():
    w, k2, k3, k4, k5, fwd, up, left = gun_frame(); f = fit.unit(*(fwd * 1.0 + up * .10 + left * .045)); u = up - f * (up @ f); u /= np.linalg.norm(u); l = np.cross(u, f); M = np.stack([l, u, f], 1)
    grip = (k3 + k4) / 2 + left * .021 - fwd * .012; org = grip - M @ np.array([.005, -.076, .030]); o = []   # (back into the palm, its frame down on the finger at the trigger, the other three round before it)
    V, F, B, n = [], [], [], 0
    for v, t, b in pistol(): V.append(v @ M.T + org); F.append(t + n); B += [b] * len(v); n += len(v)
    V, F = np.concatenate(V), np.concatenate(F); W = np.zeros((len(V), NB)); W[np.arange(len(V)), [ID[b] for b in B]] = 1; L = (V - org) @ M; m, t, uv = unwrap(V, F, cost=3.0); return [part('gun', V[m], V[m], t, uv, W[m], 'steel', look='steel', local=L[m], bone=[B[i] for i in m])], org, M
def all_(): return skin() + boots() + headband() + hair() + glasses() + gun()[0]
if __name__ == '__main__':
    import view as VW, cv2, cloth, time; from place import O; t = time.time(); o = all_(); print({p['name']: len(p['F']) for p in o}, round(time.time() - t, 1)); C = {'skin': (.52, .33, .24), 'boot': (.7, .7, .68), 'hair': (.33, .33, .34), 'gold': (.6, .45, .2), 'steel': (.25, .26, .28), 'eye': (.8, .8, .8), 'cloth': (.10, .08, .075)}
    VW.start(12)
    for p in o + cloth.hanten() + cloth.band() + cloth.belt() + cloth.shorts(): VW.put(p['B'], p['F'], VW.clay(C[p['kind']], .35 if p['kind'] in ('gold', 'steel') else .75, metal=.8 if p['kind'] in ('gold', 'steel') else 0), smooth=p['kind'] != 'steel')
    g = K.rest()['handR'] + [0, -.03, .09]; a = [VW.shot(e, c, f, 560, 620) for e, c, f in (((0, 1.3, 3.0), (0, .95, 0), 38), ((.35, 1.72, .62), (0, 1.72, .02), 26), ((-.62, 1.78, .2), (0, 1.73, 0), 26), ((.25, 1.8, -.62), (0, 1.72, 0), 28), (g + [-.40, .12, .22], g, 30), (g + [.40, .16, .10], g, 30), ((.55, .35, .6), (.16, .08, .02), 24))]; cv2.imwrite(O + 'gear.jpg', np.hstack(a), [1, 90])
