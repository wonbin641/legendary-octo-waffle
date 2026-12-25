"""Her as the game reads her: the skin with her eyes, teeth, lashes and brows; the clothes and all that hangs on them; the glass; the
   hair (which only her head carries). Each in two or three finenesses, with the shares of the giant's 57 bones, the shade in her
   folds, and a table of shifts: her six looks, and how her clothes lie when she sits, strides, stands in a storm, holds her arms
   forward. -> w/wife.bin (pack.gd makes Godot's own files of it), w/wifebones.gd, w/wife_skin.webp, w/wife_bump.webp, w/wife_hair.webp"""
import numpy as np, struct, time, sys, pickle, os
import ctypes as C
from meshoptimizer._loader import lib as LIB
import meshoptimizer as mo
from scipy.ndimage import gaussian_filter, gaussian_filter1d
import woman as M, bits as B, hair as H, dress as D, shapes as SH
K = 25.5; unit = M.unit   # (the giant's measure: she is built in his size and drawn a twenty-fifth-and-a-half of it)
FP, UP = C.POINTER(C.c_float), C.POINTER(C.c_uint); LIB.meshopt_simplifyWithAttributes.restype = C.c_size_t; LIB.meshopt_simplifyWithAttributes.argtypes = [UP, UP, C.c_size_t, FP, C.c_size_t, C.c_size_t, FP, C.c_size_t, FP, C.c_size_t, C.POINTER(C.c_ubyte), C.c_size_t, C.c_float, C.c_uint, FP]
def simp(V, F, at, aw, n, opt=0):
    """fewer triangles, the points among those there were (tools/giant/game.py)"""
    fp = lambda a: a.ctypes.data_as(FP); up = lambda a: a.ctypes.data_as(UP); I = np.ascontiguousarray(F, np.uint32).ravel().copy(); d = np.zeros(len(I), np.uint32); V = np.ascontiguousarray(V, np.float32).copy(); at = np.ascontiguousarray(at, np.float32).copy(); aw = np.ascontiguousarray(aw, np.float32).copy(); e = C.c_float(0)
    k = LIB.meshopt_simplifyWithAttributes(up(d), up(I), len(I), fp(V), len(V), 12, fp(at), 4 * at.shape[1], fp(aw), at.shape[1], None, int(n) * 3, .3, int(opt), C.byref(e)); return d[:k].reshape(-1, 3).astype(int)
def corners(F, U):
    """a point for every place in the picture it has: faces' corners (n,k) with their places (n,k,2) -> which point, its place, faces"""
    q = np.round(U.reshape(-1, 2) * 65536).astype(np.int64); key = np.stack([F.ravel(), q[:, 0], q[:, 1]], 1); u, i, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); return u[:, 0].astype(int), U.reshape(-1, 2)[i], np.asarray(inv).reshape(F.shape)
def tang(P, N, UV, F):
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]; a, b = UV[F[:, 1]] - UV[F[:, 0]], UV[F[:, 2]] - UV[F[:, 0]]; d = a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]; s = np.sign(d)[:, None]; tu, tv = (e1 * b[:, 1:2] - e2 * a[:, 1:2]) * s, (e2 * a[:, 0:1] - e1 * b[:, 0:1]) * s; T_, B_ = np.zeros_like(P), np.zeros_like(P)
    for k in range(3):
        for i in range(3): T_[:, i] += np.bincount(F[:, k], tu[:, i], len(P)); B_[:, i] += np.bincount(F[:, k], tv[:, i], len(P))
    T_ = T_ - N * (T_ * N).sum(1, keepdims=True); l = np.linalg.norm(T_, axis=1, keepdims=True); alt = np.cross(N, [.3, .2, .93]); T_ = np.where(l > 1e-14, T_ / np.maximum(l, 1e-14), unit(alt)); w = np.sign((np.cross(N, T_) * B_).sum(1)); w[w == 0] = 1; return T_, w
class Shade:
    """how open a point is to the short rays about it, in the midst of all of her"""
    def __init__(s, V, F):
        from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
        s.sc = rs.EmbreeScene(); TriangleMesh(s.sc, V[M.tri(F)].astype(np.float32))
    def __call__(s, X, N, rays=64, far=.16, lift=.0016, both=False):
        rg = np.random.default_rng(1); o = np.zeros(len(X)); u = unit(np.cross(N, np.where(np.abs(N[:, :1]) > .8, [[0, 1., 0]], [[1., 0, 0]]))); v = np.cross(N, u); p = (X + N * lift).astype(np.float32)
        for r in range(rays): a = 2 * np.pi * ((r * .618034 + rg.random(len(X)) * .15) % 1); c = np.sqrt((r + rg.random(len(X))) / rays); d = u * (c * np.cos(a))[:, None] + v * (c * np.sin(a))[:, None] + N * np.sqrt(np.clip(1 - c * c, 1e-4, 1))[:, None]; q = s.sc.run(p, d.astype(np.float32), dists=np.full(len(X), far, np.float32), query='INTERSECT', output=1); hit = q['primID'] >= 0; o += np.where(hit, 1 - (q['tfar'] / far) ** .7, 0)
        return 1 - o / rays
def best4(W): i = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, i, 1); w = np.where(w < .004, 0, w); w /= np.maximum(w.sum(1, keepdims=True), 1e-9); q = np.round(w * 255).astype(int); q[:, 0] += 255 - q.sum(1); return i, q
# ---- her pictures: the skin's places packed anew (only head and hands are seen), the scalp dark under the hair, how the skin leans
SZ = (1152, 1408); RECT = [((.641, .149), (.994, .818), (4, 4), 1.0), ((.361, .012), (.554, .197), (736, 4), 1.0), ((.570, .011), (.763, .196), (736, 392), 1.0), ((.257, .886), (.504, .974), (736, 780), .80), ((.758, .012), (.924, .136), (736, 932), .80), ((.012, .547), (.077, .633), (1020, 932), .5), ((.086, .547), (.151, .633), (1088, 932), .5), ((.005, .81), (.02, .845), (1020, 1030), .5), ((.742, .81), (.757, .845), (1056, 1030), .5)]
IRIS = (736, 1150, 240)
def repack(U):
    """MakeHuman's places in the picture -> hers (0..1); U: corners (n,4,2)"""
    c = U.mean(1); o = np.full(U.shape, np.nan)
    for (a, b, at, s) in RECT: a, b = np.array(a), np.array(b); k = ((c >= a - .004) & (c <= b + .004)).all(1) & np.isnan(o[:, 0, 0]); uv = U[k]; px = np.stack([(uv[..., 0] - a[0]) * 2048 * s + at[0], (b[1] - uv[..., 1]) * 2048 * s + at[1]], -1); o[k] = px / SZ
    assert not np.isnan(o).any(), c[np.isnan(o[:, 0, 0])][:5]; return o
def raster(px, val, F, size):
    """values at the points laid out over a picture"""
    import numba as nb
    @nb.njit(cache=True)
    def go(P, F, X, o, m, W, Hh):
        for f in range(len(F)):
            a, b, c = F[f]; ax, ay, bx, by, cx, cy = P[a, 0], P[a, 1], P[b, 0], P[b, 1], P[c, 0], P[c, 1]; ar = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
            if ar == 0: continue
            for y in range(max(int(min(ay, by, cy)) - 1, 0), min(int(max(ay, by, cy)) + 2, Hh)):
                for x in range(max(int(min(ax, bx, cx)) - 1, 0), min(int(max(ax, bx, cx)) + 2, W)):
                    qx, qy = x + .5, y + .5; w0 = ((bx - qx) * (cy - qy) - (by - qy) * (cx - qx)) / ar; w1 = ((cx - qx) * (ay - qy) - (cy - qy) * (ax - qx)) / ar; w2 = 1 - w0 - w1; e = min(w0, w1, w2)
                    if e > -.03 and (e >= 0 or m[y, x] == 0):
                        m[y, x] = 1
                        for k in range(X.shape[1]): o[y, x, k] = w0 * X[a, k] + w1 * X[b, k] + w2 * X[c, k]
    o = np.zeros((size[1], size[0], val.shape[1]), np.float32); m = np.zeros((size[1], size[0]), np.uint8); go(px.astype(np.float64), M.tri(F), val.astype(np.float64), o, m, size[0], size[1]); return o, m
srgb = lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055); lin = lambda c: np.where(c < .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def pictures(ui, uv, F):
    """ui, uv, F: the skin's points as the game has them (which of the body's fine points, their places, faces), in MakeHuman's rest"""
    import glob, cv2; from PIL import Image
    a = np.asarray(Image.open(glob.glob(M.CC0 + 'skins/middleage_asian_female/*.png')[0]).convert('RGB'), float) / 255; b = np.asarray(Image.open(glob.glob(M.CC0 + 'skins/young_asian_female/*.png')[0]).convert('RGB').resize(a.shape[1::-1]), float) / 255; src = a * .45 + b * .55; n = src.shape[0]; im = np.zeros((SZ[1], SZ[0], 3)); im[:] = srgb(np.array([.56, .33, .22]))
    for (p, q, at, s) in RECT:
        x0, x1, y0, y1 = int(p[0] * n) - 4, int(q[0] * n) + 4, int((1 - q[1]) * n) - 4, int((1 - p[1]) * n) + 4; c = src[max(y0, 0):y1, max(x0, 0):x1]; c = cv2.resize(c, None, fx=s, fy=s, interpolation=cv2.INTER_AREA) if s != 1 else c; ox, oy = at[0] - int(4 * s), at[1] - int(4 * s); hh, ww = min(c.shape[0], SZ[1] - max(oy, 0)), min(c.shape[1], SZ[0] - max(ox, 0)); im[max(oy, 0):max(oy, 0) + hh, max(ox, 0):max(ox, 0) + ww] = c[:hh, :ww]
    X = ui; o, m = raster(uv * SZ, X, F, SZ); p = o.astype(float); d = unit(p - H.C); az, el = H.angs(d); rng = np.random.default_rng(3); nz = gaussian_filter(rng.normal(size=az.shape), (5, 1.2)); nz /= nz.std(); fine_ = gaussian_filter(rng.normal(size=az.shape), (3, .8)); fine_ /= fine_.std(); ear = np.hypot((np.abs(az) - H.EAR[0]) / 15, (el - H.EAR[1]) / 22) < 1
    L = lin(im); face = (m > 0) & (p[..., 1] > 1.36); hl = H.hairline(az); streak = gaussian_filter(rng.normal(size=az.shape), (.7, 9)); streak /= streak.std(); k = np.clip((el - hl + 2.2 + nz * .8 + streak * 1.3) / 4.8, 0, 1) * face * ~ear; k = k * k * (3 - 2 * k); under = np.clip((el - hl + 3) / 4, 0, 1) * face * ~ear   # (first the shaved look of the picture's scalp taken off, then the hair's roots)
    calm = np.array([.565, .335, .225]) * (1 + .03 * nz[..., None]); L = L * (1 - under[..., None] * .85) + calm * under[..., None] * .85; L = L * (1 - .93 * k[..., None]) + np.array([.034, .0150, .0080]) * (.8 + .5 * np.clip(fine_, -1, 1)[..., None] * .5) * .93 * k[..., None]
    q = lambda c, r: np.exp(-(((p - np.array(c)) / np.array(r)) ** 2).sum(-1)) * face; blush = np.maximum(q((.040, 1.488, .115), (.020, .014, .04)), q((-.040, 1.488, .115), (.020, .014, .04))); L = L * (1 - blush[..., None] * np.array([.0, .13, .10])); red = np.clip((L[..., 0] / np.maximum(L[..., 1], 1e-4) - 2.05) / .5, 0, 1) * q((0, 1.462, .135), (.026, .012, .04)) * 1.6; lips = gaussian_filter(np.clip(red, 0, 1), 1.2); L = L * (1 - lips[..., None] * np.array([.10, .30, .26])); L = L * np.array([1.04, 1.0, .97])
    lum = (L * [.3, .59, .11]).sum(-1); lum = np.log(np.maximum(lum, .01)); hi = gaussian_filter(lum, .7) - gaussian_filter(lum, 9); hi = hi * (1 - k) * (m > 0); gy, gx = np.gradient(hi); sc = 3.2; nx, ny = -gx * sc, gy * sc; l = np.sqrt(nx ** 2 + ny ** 2 + 1); gl = np.clip(.42 + .38 * lips + .16 * q((0, 1.50, .15), (.012, .03, .03)) - .25 * k, 0, 1); bump = np.stack([nx / l * .5 + .5, ny / l * .5 + .5, gl], -1)
    e = np.asarray(Image.open(M.CC0 + 'eyes/materials/brownlight_eye.png').convert('RGB'), float) / 255; h = e.shape[0]; cx, cy, r = .292 * h, .7035 * h, .135 * h; x0, y0, s = IRIS; g = (np.arange(s) + .5) / s * 2 - 1; gx_, gy_ = np.meshgrid(g, g); mx, my = (cx + gx_ * r).astype(np.float32), (cy + gy_ * r).astype(np.float32); ei = lin(np.stack([cv2.remap(e[..., c].astype(np.float32), mx, my, cv2.INTER_LINEAR) for c in range(3)], -1)); L[y0:y0 + s, x0:x0 + s] = ei
    from scipy.ndimage import distance_transform_edt; far = distance_transform_edt(m == 0); used = np.clip((14 - far) / 4, 0, 1); used[y0 - 4:y0 + s + 4, x0 - 4:x0 + s + 4] = 1; L = L * used[..., None] + np.array([.50, .28, .18]) * (1 - used[..., None]); bump = bump * used[..., None] + np.array([.5, .5, .42]) * (1 - used[..., None])   # (what no point of hers has is plain)
    out = (np.clip(srgb(np.clip(L, 0, 1)), 0, 1) * 255).astype(np.uint8); Image.fromarray(out).save(M.W + 'wife_skin.webp', quality=93, method=6); Image.fromarray((np.clip(bump, 0, 1) * 255).astype(np.uint8)).save(M.W + 'wife_bump.webp', quality=90, method=6)
def hairpic():
    """the strands, and beside them her lashes and her brows"""
    from PIL import Image; s = H.strands(); o = np.zeros((1024, 1536, 4), np.uint8); o[:, :1024] = s; b = Image.open(M.CC0 + 'eyebrows/eyebrow001/eyebrow001.png'); l = Image.open(M.CC0 + 'eyelashes/eyelashes01/eyelashes01.png')
    for i, q in enumerate((b, l)): a = np.asarray(q.convert('RGBA'))[..., 3]; o[i * 512:i * 512 + 512, 1024:, 3] = a; o[i * 512:i * 512 + 512, 1024:, :3] = [190, 230, 128]
    Image.fromarray(o).save(M.W + 'wife_hair.webp', quality=92, method=6, exact=True)
LOOKS = {   # her six looks, in the order of the giant's: how much of each of MakeHuman's units (his "rage" is her worry, his "roar" her round lips; her mouth opens by these alone, no jaw bone turns)
    'worry': {'eyebrows-left-inner-up': 1.0, 'eyebrows-right-inner-up': 1.0, 'eyebrows-left-down': .25, 'eyebrows-right-down': .25, 'mouth-depression': .45, 'eye-left-slit': .18, 'eye-right-slit': .18},
    'open': {'mouth-part-later': .22, 'mouth-open': .42}, 'round': {'mouth-protusion': .55, 'mouth-pursing': .50, 'mouth-open': .05},
    'smile': {'mouth-corner-puller': .52, 'mouth-retraction': .10, 'eye-left-slit': .30, 'eye-right-slit': .30, 'mouth-elevation': .08},
    'blink': {'eye-left-closure': 1.0, 'eye-right-closure': 1.0}, 'wide': {'eye-left-opened-up': 1.0, 'eye-right-opened-up': 1.0, 'eyebrows-left-up': .7, 'eyebrows-right-up': .7}}
def units(mix):
    """a look's shift of all of the body's points (metres, MakeHuman's rest); the units are given for three kinds of face, hers between two"""
    o = np.zeros_like(M.read()[0])
    for n, k in mix.items():
        for race, w in (('asian', .55), ('caucasian', .45)): o += M.shift({'expression/units/%s/%s' % (race, n): k * w})
    return o
# ---- everything of her, piece by piece: points as she stands, normals, shares of the bones, places, the shifts
ONE = lambda b: np.eye(M.NJ)[M.JI[b]]
def smoothstep(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
class Piece:
    def __init__(s, name, surf, V, F, W, kind, N=None, U=None, FU=None, sh=None, grp=0, col=None, flat=False):
        """U: a place a point, or FU: one a face's corner; sh: (slots, points, 3) shifts with their normals [(shift, normal)]"""
        s.name, s.surf, s.V, s.F, s.W, s.kind, s.grp = name, surf, V, np.asarray(F), W, kind, grp; s.N = M.normals(V, F) if N is None else N; s.U = np.zeros((len(V), 2)) if U is None else U; s.FU = FU; s.sh = sh or []; s.col = col   # (col: red shade (put in later), green kind, blue and alpha its own)
def lean(V, F, N): return M.normals(V, F) - N
def outward(V, F):
    """each part of a small thing turned so that its outside faces out (by the room it takes up)"""
    import networkx as nx; g = nx.Graph(); g.add_edges_from(np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]]].tolist() if F.shape[1] == 4 else np.r_[F[:, [0, 1]], F[:, [1, 2]]].tolist()); F = F.copy(); lab = np.zeros(len(V), int)
    for i, c in enumerate(nx.connected_components(g)): lab[list(c)] = i
    t = M.tri(F); o = np.stack([np.bincount(lab, V[:, k]) / np.maximum(np.bincount(lab), 1) for k in range(3)], 1)[lab[t[:, 0]]]; a, b, c = (V[t[:, k]] - o for k in range(3)); vol = np.bincount(lab[t[:, 0]], (a * np.cross(b, c)).sum(1), lab.max() + 1); bad = vol[lab[F[:, 0]]] < 0; F[bad] = F[bad][:, ::-1]; return F
def waist():
    """the shares of the bones of all that is tied about her waist"""
    V = M.stand()[0]; W = M.weights(); b = np.unique(M.read()[2][M.read()[4]['body']]); k = b[(np.abs(V[b, 1] - 1.10) < .02) & (D.arm()[b] < .1)]; w = W[k].mean(0); w[w < .02] = 0; return w / w.sum()
def skin(lv=1):
    V0, _, _ = M.body(); V, P, G = M.stand(); _, T, F, FT, Gr = M.read(); W = M.weights(); f = Gr['body']; hand = W[:, [i for i, n in enumerate(M.JN) if n[:2] == 'ha' or (n[0] == 'f' and n[1] in '12345')]].sum(1); f = f[(V[F[f]][:, :, 1].min(1) > 1.405) | (hand[F[f]].min(1) > .30)]
    S1, P1, F1, U1 = M.fine(F[f], T[FT[f]], len(V), lv); S2, _, F2, _ = M.fine(F[f], T[FT[f]], len(V), lv + 1); n = S1.shape[0]; X = S1 @ V; N = M.normals(S2 @ V, F2)[:n]; Gh = G[M.JI['head']]; sh = []
    for nm, mix in LOOKS.items(): d = units(mix) @ Gh.T; sh.append((S1 @ d, M.normals(S2 @ (V + d), F2)[:n] - N))
    lips = np.zeros(len(V)); return Piece('skin', 'skin', X, F1, P1 @ W, 0, N, None, repack(U1), sh, 1), S1 @ V0
def eyes():
    V, P, G = M.stand(); out = []; Gr = M.read()[4]
    for i, s in enumerate('lr'):
        q = V[np.unique(M.read()[2][Gr['helper-%s-eye' % s]])]; c = q.mean(0); r = np.linalg.norm(q - c, axis=1).max() * 1.0; a = np.r_[0, np.linspace(.06, .50, 7), np.linspace(.60, 1.75, 10)]; w = np.linspace(0, 2 * np.pi, 33); rr = r * (1 + .055 * np.sqrt(np.clip(1 - (a / .50) ** 2, 0, 1))); v = np.stack([np.outer(np.sin(a) * rr, np.cos(w)), np.outer(np.sin(a) * rr, np.sin(w)), np.outer(np.cos(a) * rr, np.ones(33))], -1).reshape(-1, 3) + c; u = np.stack(np.meshgrid(a / np.pi, w / (2 * np.pi), indexing='ij'), -1).reshape(-1, 2); f = B.grid(len(a), 33, False); W = np.zeros((len(v), 57)); W[:, 55 + i] = 1; n = v - c; n = unit(n); f = f if (M.normals(v, f) * n).sum() > 0 else f[:, ::-1]; out.append(Piece('eye' + s, 'parts', v, f, W, 31, M.normals(v, f), u)); out[-1].at = c
    return out
def mouth():
    from PIL import Image; V, P, G = M.stand(); g = G[M.JI['head']][None].repeat(len(V), 0); out = []; Gh = G[M.JI['head']]; im = np.asarray(Image.open(M.CC0 + 'teeth/teeth_base/teeth.png').convert('RGB'), float) / 255; W57 = lambda n: np.tile(np.r_[ONE('head'), 0, 0, 0], (n, 1)); sh = {n: units(m) @ Gh.T for n, m in LOOKS.items()}
    for kind, name, k in (('teeth', 'teeth_base', 29), ('tongue', 'tongue01', 28)):
        p = M.Proxy(kind, name); x = p.on(V, g); u = p.T
        if kind == 'teeth':   # (brought down to her lips, the lower row a little more: a little of the upper ones shows as she speaks, less of the lower)
            import networkx as nx; gr = nx.Graph(); gr.add_edges_from(np.r_[p.F[:, [0, 1]], p.F[:, [1, 2]], p.F[:, [2, 3]]].tolist()); mid = (x[:, 1].min() + x[:, 1].max()) / 2 + .003; low = np.zeros(len(x), bool)
            for q in nx.connected_components(gr): q = list(q); low[q] = x[q, 1].mean() < mid
            x[:, 1] += np.where(low, -.0085, -.0062); x[:, 2] += np.where(low, -.0012, .0008)
        else: x[:, 1] -= .0075
        uv = np.zeros((len(x), 2)); uv[p.F.ravel()] = u[p.FT.ravel()]; c = lin(im[np.clip(((1 - uv[:, 1]) * im.shape[0]).astype(int), 0, im.shape[0] - 1), np.clip((uv[:, 0] * im.shape[1]).astype(int), 0, im.shape[1] - 1)]) if kind == 'teeth' else np.tile([.42, .13, .11], (len(x), 1)); f0 = p.F if kind == 'teeth' else p.F; pc = Piece(name, 'parts', x, f0, W57(len(x)), k, None, None, None, [(p.P @ d, np.zeros((len(x), 3))) for d in sh.values()], 1, c); out.append(pc)
    return out
def hairs():
    V, P, G = M.stand(); g = G[M.JI['head']][None].repeat(len(V), 0); Gh = G[M.JI['head']]; out = []; sh = {n: units(m) @ Gh.T for n, m in LOOKS.items()}
    for i, (kind, name) in enumerate((('eyebrows', 'eyebrow001'), ('eyelashes', 'eyelashes01'))): p = M.Proxy(kind, name); x = p.on(V, g); u = p.uv(); u = np.stack([(1024 + u[..., 0] * 512) / 1536, (i * 512 + (1 - u[..., 1]) * 512) / 1024], -1); n = M.normals(x, p.F); n = n if n[:, 2].mean() > 0 else -n; pc = Piece(name, 'fringe', x + n * (.0006 if i == 0 else 0), p.F, np.tile(np.r_[ONE('head'), 0, 0, 0], (len(x), 1)), i, n, None, u, [(p.P @ d, np.zeros((len(x), 3))) for d in sh.values()], 1); out.append(pc)
    return out
def cloths():
    V, P, G = M.stand(); out = []; ww = waist(); L = lambda n: {k: v for k, v in np.load(M.W + n + '.npz').items()}; sk, ap, bo, sw = (L(n) for n in ('skirt', 'apron', 'bodice', 'shawl')); shp = lambda n, p: L('shape_%s_%s' % (n, p)); hang = lambda v: (1 - smoothstep(0, .20, 1.108 - v))[:, None] * ww + smoothstep(0, .20, 1.108 - v)[:, None] * ONE('hips')
    def even(q, nr, nc, round_, n=3):   # (the teeth taken off a sharp fold: there and back, along the threads)
        q = q.reshape(nr, nc, 3).copy(); f = q.copy()
        for i in range(2 * n):
            k = .5 if i % 2 == 0 else -.52; m = q.copy(); m[1:-1] += k * .25 * (q[:-2] + q[2:] - 2 * q[1:-1])
            if round_: m += k * .25 * (np.roll(q, 1, 1) + np.roll(q, -1, 1) - 2 * q)
            else: m[:, 1:-1] += k * .25 * (q[:, :-2] + q[:, 2:] - 2 * q[:, 1:-1])
            q = m
        q[0] = f[0]; return q.reshape(-1, 3)
    def five(p, V0, F, N): q = [shp(n, p)['V'] for n in ('sit', 'left', 'right')]; q[0] = even(q[0], 70, 208, True) if p == 'skirt' else even(q[0], 58, 72, False); k = shp('wind', p)['keys'].astype(float); q += [k[-3] if p == 'skirt' else k[0], k[-1]]; return [(x - V0, lean(x, F, N)) for x in q]
    x, f = sk['V'], sk['F']; nc, nr = 208, 70; u, v = np.meshgrid(np.arange(nc + 1) / nc * 2.85, np.linspace(0, 1.03, nr)); idx = lambda c, r: r * nc + c % nc; N = M.normals(x, f); r, c = np.divmod(f, nc); c = np.where((c == 0) & (c.max(1, keepdims=True) == nc - 1), nc, c); FU = np.stack([c / nc * 2.85, r / (nr - 1) * 1.03], -1); out.append(Piece('skirt', 'cloth', x, f, hang(x[:, 1]), B.WOOL, N, None, FU, five('skirt', x, f, N), 2, np.repeat(1.03 - np.linspace(0, 1.03, nr), nc)))
    x, f = ap['V'], ap['F']; nc, nr = 72, 58; N = M.normals(x, f); u, v = np.meshgrid(np.linspace(-.27, .27, nc), np.linspace(0, .70, nr)); out.append(Piece('apron', 'cloth', x, f, hang(x[:, 1]), B.LINEN, N, np.stack([u.ravel(), v.ravel()], 1), None, five('apron', x, f, N), 2, np.minimum(np.minimum(.27 - np.abs(u), .70 - v), 9).ravel()))
    nc, nr = 168, 44
    def soft(q, n=5):   # (its small creases taken out: the points a centimetre apart cannot hold them)
        q = q.reshape(nr, nc, 3).copy()
        for i in range(2 * n): k = .5 if i % 2 == 0 else -.52; m = q.copy(); m[1:-1] += k * .25 * (q[:-2] + q[2:] - 2 * q[1:-1]); m[:, 1:-1] += k * .25 * (q[:, :-2] + q[:, 2:] - 2 * q[:, 1:-1]); q = m
        d = np.minimum(np.arange(nc), nc - 1 - np.arange(nc)); k = np.exp(-(d / 6.) ** 2)[None, :, None]; s = gaussian_filter1d(np.pad(q, ((24, 24), (0, 0), (0, 0)), mode='reflect', reflect_type='odd'), 6, axis=0)[24:-24]; q = q * (1 - k) + s * k   # (its two edges before her fall in one line: the wrinkles that run out through them made teeth of them)
        return q.reshape(-1, 3)
    from scipy.spatial import cKDTree
    def off(q, v, d=.0065):   # (kept clear of the dress under it: v the dress's points as they are then)
        nb = M.normals(v, bo['F']); t_ = cKDTree(v)
        for _ in range(3): dd_, ii_ = t_.query(q, 6); up = np.einsum('kij,kij->ki', q[:, None] - v[ii_], nb[ii_]).min(1); q = q + unit(nb[ii_].mean(1)) * np.where(dd_[:, 0] < .03, np.clip(d - up, 0, .012), 0)[:, None]
        return q
    x, f = off(soft(sw['V']), bo['V']), sw['F'][:, ::-1]   # (its outside out)
    N = M.normals(x, f); t = cKDTree(bo['V']); dd, ii = t.query(x, 40); w = bo['W'][ii].mean(1); E = M.edges(f); a, b = np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]]; dg = np.bincount(a, minlength=len(x))[:, None]
    for _ in range(24): w = .5 * w + .5 * np.stack([np.bincount(a, w[b, j], len(x)) for j in range(w.shape[1])], 1) / dg
    top = np.exp(-(np.repeat(np.arange(nr), nc) / 5.) ** 2)[:, None]; w = w * (1 - top * .8) + top * .8 * ONE('chest'); sh = []; G2, T2, _ = M.bend(SH.turns('arms')); A = np.einsum('vj,jab->vab', w, G2); tr = w @ T2; Ai = np.linalg.inv(A); q = off(soft(shp('arms', 'shawl')['V']), SH.posed('arms', 1.0, bo['V'], bo['W'])[0]); y = np.einsum('vab,vb->va', Ai, q - tr); nn = unit(np.einsum('vba,vb->va', A, M.normals(q, f))); sh.append((y - x, nn - N)); k = shp('wind', 'shawl')['keys'].astype(float); sh += [(q - x, lean(q, f, N)) for q in (off(soft(k[0]), bo['V']), off(soft(k[-1]), bo['V']))]
    u, v = np.meshgrid(np.linspace(-.85, .85, nc), np.linspace(0, .42, nr)); out.append(Piece('shawl', 'cloth', x, f, w, B.KNIT, N, np.stack([u.ravel(), v.ravel()], 1), None, sh, 3, np.minimum(.42 - v, (.85 - np.abs(u))).ravel()))
    x, f = bo['V'], bo['F']; w = bo['W'].copy(); k = (1 - smoothstep(1.11, 1.17, x[:, 1]))[:, None] * (bo['arm'] < .3)[:, None]; w = w * (1 - k) + k * ww; an = np.zeros(len(x)); vv = x[:, 1].copy(); rad = np.ones(len(x)); a = bo['arm']
    for s, g in (('.L', 1), ('.R', -1)): ua, fa, ha = (P[M.JI[b + s]] for b in ('ua', 'fa', 'hand')); on = (a > .5) & (x[:, 0] * g > 0); d1, d2 = unit(fa - ua), unit(ha - fa); p = x[on]; lo = (p - fa) @ d2 > 0; o = np.where(lo[:, None], fa, ua); d = np.where(lo[:, None], d2, d1); al = ((p - o) * d).sum(1); q = p - o - al[:, None] * d; e1 = unit(np.cross(d, [0, 0, 1.])); e2 = np.cross(d, e1); an[on] = np.arctan2((q * e1).sum(1) * g, (q * e2).sum(1)); vv[on] = np.where(lo, np.linalg.norm(fa - ua) + al, al); rad[on] = .052
    tr = a <= .5; an[tr] = np.arctan2(x[tr, 0], x[tr, 2] - .05); rad[tr] = .13; fa_ = an[f]; wrap = np.ptp(fa_, axis=1) > np.pi; fa_ = np.where(wrap[:, None] & (fa_ < 0), fa_ + 2 * np.pi, fa_); FU = np.stack([fa_ * rad[f].mean(1, keepdims=True), vv[f]], -1); out.append(Piece('bodice', 'cloth', x, f, w, B.WOOL, None, None, np.round(FU, 4)))
    for b in pickle.load(open(M.W + 'bits.pkl', 'rb')) + pickle.load(open(M.W + 'boots.pkl', 'rb')):
        x, n = b['V'], len(b['V']); bn = b['bone']
        if b['W'] is not None: w = np.tile(b['W'], (n, 1))
        elif bn == 'waist': w = np.tile(ww, (n, 1))
        elif bn[:4] == 'boot': s = bn[4:]; up = smoothstep(.085, .165, x[:, 1])[:, None]; to = (smoothstep(.150, .185, x[:, 2]) * (x[:, 1] < .11))[:, None]; w = up * ONE('sh' + s) + (1 - up) * (to * ONE('toe' + s) + (1 - to) * ONE('ft' + s))
        else: w = np.tile(ONE(bn), (n, 1))
        out.append(Piece(b['name'], 'glass' if b['kind'] in (B.GLASS, B.LENS) else 'cloth', x, outward(x, np.asarray(b['F'])), w, b['kind']))
    return out
GROUPS = {1: 6, 2: 5, 3: 3}   # whose shifts: the face's six looks, the skirt's and the apron's (sitting, left leg, right leg, storm, storm), the shawl's (arms forward, storm, storm)
SURF = ['skin', 'parts', 'fringe', 'cloth', 'glass']; KEEP = {'skin': (46000, 13000, 3600), 'parts': (99999, 2600, 700), 'fringe': (99999, 99999, 300), 'cloth': (999999, 34000, 9000), 'glass': (99999, 1200, 300)}
def build():
    t0 = time.time(); sk, rest = skin(); P = [sk] + eyes() + mouth() + hairs() + cloths(); w57 = lambda w: w if w.shape[1] == 57 else np.c_[w, np.zeros((len(w), 57 - w.shape[1]))]; print('pieces', len(P), 'points', sum(len(p.V) for p in P), '%.0f s' % (time.time() - t0), flush=True)
    Hj = M.JI['head']; St, Pj, Gj = M.stand(); TH = Pj[Hj] - Gj[Hj] @ M.rest()[Hj]; hr = H.make(.35, 12); occ = [(p.V, M.tri(p.F)) for p in P if p.surf in ('skin', 'parts', 'cloth')] + [(hr['V'] @ Gj[Hj].T + TH, M.tri(hr['F']))]; ov, of = B.merge(occ); shade = Shade(ov, of); tabs = {g: [] for g in GROUPS}; surf = {s: [] for s in SURF}
    for p in P:
        ao = shade(p.V, p.N, far=.10 if p.surf in ('skin', 'parts') else .22); p.ao = ao
        if p.surf == 'cloth' and p.name in ('skirt', 'apron', 'shawl', 'bodice'): 
            E = M.edges(p.F); a, b = np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]]; dg = np.maximum(np.bincount(a, minlength=len(ao)), 1)
            for _ in range(8 if p.name == 'bodice' else 1): p.ao = .4 * p.ao + .6 * np.bincount(a, p.ao[b], len(ao)) / dg
            if p.name == 'bodice': p.ao = .5 + .5 * p.ao   # (what the shawl lies over is seen when it blows aside, and through its opening)
        row = np.full(len(p.V), -1.); ns = len(p.sh)
        if ns: big = np.max([np.linalg.norm(d, axis=1) for d, _ in p.sh], 0) > 4e-5; row[big] = sum(len(q) for q in tabs[p.grp]) // (ns * 2) + np.arange(big.sum()); tabs[p.grp].append(np.stack([np.stack([d[big] * K, l[big]], 1) for d, l in p.sh], 1).reshape(-1, 3)); assert ns == GROUPS[p.grp]
        U = p.FU if p.FU is not None else p.U[p.F]; tri = M.tri(p.F); UT = np.concatenate([U[:, :3], U[:, [0, 2, 3]]]) if U.shape[1] == 4 else U; bad = (tri[:, 0] == tri[:, 1]) | (tri[:, 1] == tri[:, 2]) | (tri[:, 0] == tri[:, 2]); vi, uv, fi = corners(tri[~bad], UT[~bad]); x, n = p.V[vi], p.N[vi]; T_, tw = tang(x, n, uv, fi); i4, w4 = best4(w57(p.W)[vi]); c = np.zeros((len(vi), 4)); c[:, 0] = p.ao[vi]; c[:, 1] = p.kind / 32.; c[:, 2] = 1; c[:, 3] = 1 if p.FU is not None or np.ptp(p.U) > 0 else 0   # (alpha: whether it has places of its own in the weave's picture)
        if p.name in ('skirt', 'apron', 'shawl'): c[:, 2] = np.clip(p.col[vi] / .06, 0, 1)
        if p.surf == 'parts' and p.col is not None: c[:, :3] = p.col[vi] * (.35 + .65 * p.ao[vi][:, None]); c[:, 3] = p.kind / 32.
        elif p.surf == 'parts': c[:, :3] = p.ao[vi][:, None]; c[:, 3] = 1.
        surf[p.surf].append(dict(x=x, n=n, t=T_, tw=tw, uv=uv, c=c, uv2=np.stack([row[vi], np.full(len(vi), float(p.grp) if ns else 0.)], 1), i=i4, w=w4, f=fi, name=p.name))
        if p.name == 'skin': pictures(rest[vi], uv, fi)
    out = []
    for s in SURF:
        L = surf[s]; q = {k: np.concatenate([a[k] for a in L]) for k in ('x', 'n', 't', 'tw', 'uv', 'c', 'uv2', 'i', 'w')}; off = np.cumsum([0] + [len(a['x']) for a in L]); fs = [a['f'] + o for a, o in zip(L, off)]; tot = sum(len(f) for f in fs); lods = []
        for k in range(3):
            want = KEEP[s][k]
            if want >= tot: lods.append(np.concatenate(fs)); continue
            ff = []
            for a, f in zip(L, fs):   # (each piece its share, what is small and what is looked at a larger one)
                share = max(want * len(f) / tot, min(len(f), 60 if k == 2 else 160)); x = a['x'] * K; at = np.c_[a['n'], a['uv'] * (6 if s == 'skin' else 1), a['c'][:, [0, 2]]]; g = a['f']; to = f.min() - g.min()
                aw = [.35, .35, .35, .4, .4, .15, .9 if a['name'] in ('skirt', 'apron', 'shawl') else 0.]
                if a['name'] in ('skirt', 'apron'): T_ = np.concatenate(tabs[2]); r_ = a['uv2'][:, 0].astype(int); at = np.c_[at, np.where(r_[:, None] >= 0, T_[np.maximum(r_, 0) * GROUPS[2] * 2], 0)]; aw = aw + [.05] * 3   # (true to how it lies when she sits as well)
                ff.append((simp(x, g, at, aw, share) if share < len(g) else g) + to)
            lods.append(np.concatenate(ff))
        out.append((s, q, lods)); print('  %-6s points %6d triangles %s' % (s, len(q['x']), [len(f) for f in lods]), flush=True)
    tabs = {g: np.concatenate(t) for g, t in tabs.items()}; print('  rows of shifts', {g: len(t) // (GROUPS[g] * 2) for g, t in tabs.items()}); return P, out, tabs, (Hj, Pj, Gj, TH), shade
def write():
    t0 = time.time(); P, S, tab, (Hj, Pj, Gj, TH), shade = build(); f = open(M.W + 'wife.bin', 'wb'); u32 = lambda *a: f.write(struct.pack('<%dI' % len(a), *a)); fl = lambda a: f.write(np.asarray(a, np.float32).tobytes()); f.write(b'WIF1'); u32(3)
    for k in range(3):
        u32(len(S))
        for s, q, lods in S:
            F = lods[k]; u, inv = np.unique(F.ravel(), return_inverse=True); idx = np.asarray(inv).reshape(-1, 3)[:, ::-1].astype(np.uint32); idx = mo.optimize_vertex_cache(idx.ravel().copy(), len(u)) if False else idx.ravel(); u32(len(u), len(idx)); fl(q['x'][u] * K); fl(q['n'][u]); fl(np.c_[q['t'][u], q['tw'][u]]); fl(q['uv'][u]); f.write((np.clip(q['c'][u], 0, 1) * 255).round().astype(np.uint8).tobytes()); fl(q['uv2'][u]); f.write(q['i'][u].astype(np.uint8).tobytes()); f.write(q['w'][u].astype(np.uint8).tobytes()); f.write(idx.astype(np.uint32).tobytes())
    u32(sum(len(t) for t in tab.values())); [fl(t) for t in tab.values()]; u32(3)
    for k, (kk, n) in enumerate(((1.0, 15), (.6, 11), (.32, 8))):   # the hair: from the head's joint, as it is held when she stands
        h = H.make(kk, n); x = h['V'] @ Gj[Hj].T + TH; nn = h['N'] @ Gj[Hj].T; tt = h['T'] @ Gj[Hj].T; fs = M.tri(h['F']); ao = np.clip(shade(x, nn, rays=40, far=.05, lift=.0012), 0, 1); uv = h['U'] * [1024 / 1536., 1.]; c = np.c_[ao, h['C'][:, 1], h['C'][:, 0], np.ones(len(x))]; idx = fs[:, ::-1].astype(np.uint32).ravel(); u32(len(x), len(idx)); fl((x - Pj[Hj]) * K); fl(nn); fl(np.c_[tt, np.ones(len(x))]); fl(uv); f.write((np.clip(c, 0, 1) * 255).round().astype(np.uint8).tobytes()); f.write(idx.tobytes()); print('  hair', len(x), len(idx) // 3)
    f.close(); hairpic(); bones(Pj, Gj, [p for p in P if p.name in ('eyel', 'eyer')], tab); print('%.0f s, %.1f MB raw' % (time.time() - t0, os.path.getsize(M.W + 'wife.bin') / 1e6))
def bones(P, G, ey, tab):
    """w/wifebones.gd: her measures, as GiantBones has the giant's"""
    q = np.r_[P, [P[M.JI['head']]], [ey[0].at], [ey[1].at]] * K; v = lambda a: 'Vector3(%.5f, %.5f, %.5f)' % tuple(a); hands = []
    for s in ('.L', '.R'):
        h, a, b = P[M.JI['hand' + s]], P[M.JI['f31' + s]], P[M.JI['f21' + s]]; e = P[M.JI['f51' + s]]; k = unit(a - h); pn = np.cross(b - h, e - h) * (1 if s == '.R' else -1); pn = unit(pn - (pn @ k) * k); c = []
        for n in range(1, 6): p1, p2, p3 = (P[M.JI['f%d%d%s' % (n, j, s)]] for j in (1, 2, 3)); d = unit(p2 - p1); ax = np.cross(d, pn if n > 1 else unit(pn * .45 + unit(b - p1) * .9)); c.append(unit(ax))
        hands.append((k, pn, c))
    V = M.stand()[0]; b = np.unique(M.read()[2][M.read()[4]['body']]); o = ['class_name WifeBones', 'extends RefCounted', "## The measures of the giant's wife (WifeArt), made by tools/wife/game.py: not to be changed by hand. The giant's own 57 bones (GiantBones), hers", '## where REST has them as the model stands, in his size (drawn a twenty-fifth-and-a-half of it: K).', 'const K := %.2f' % K, 'const TALL := %.3f' % (V[b, 1].max() * K), 'const REST := [%s]' % ', '.join(v(a) for a in q)]
    for n, (k, pn, c) in zip('LR', hands): o += ['const HAND_%s := [%s, %s]' % (n, v(k), v(pn)), 'const CURL_%s := [%s]' % (n, ', '.join(v(a) for a in c))]
    a, h, t = (P[M.JI[n + '.L']] * K for n in ('ft', 'th', 'toe')); o += ['## a left foot: the ball it rolls over, the heel; hip to ankle with a leg nearly straight', 'const BALL := %s' % v([t[0], .35, t[2] - .3]), 'const HEEL := %s' % v([a[0], .2, a[2] - 1.0]), 'const REACH := %.3f' % (np.linalg.norm(h - a) * .9996), '## how much of each bone her waist has: all that is tied about it goes with these', 'const WAIST := {%s}' % ', '.join('%d: %.3f' % (i, x) for i, x in enumerate(waist()) if x > 0)]; at = np.cumsum([0] + [len(t) for t in tab.values()]); o += ['## where the shifts of each of the three begin in their table, how many each point of it has, which is the first (GiantArt has the like)', 'const SHIFTS := [%s]' % ', '.join('[%d, %d, %d]' % (at[i], GROUPS[g], sum(list(GROUPS.values())[:i])) for i, g in enumerate(GROUPS))]; open(M.W + 'wifebones.gd', 'w').write('\n'.join(o) + '\n')
if __name__ == '__main__': write()
