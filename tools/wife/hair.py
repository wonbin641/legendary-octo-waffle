"""Her hair: chestnut with a streak of silver, parted a little to her left, combed back over the tops of her ears into a low bun
   that a brass pin holds. Strips of strands laid over the skull (each a row of points with a width), several hundred of them,
   on their picture of strands (strands()). -> w/hair.npz (all on the head's bone, in woman.body()'s place)"""
import numpy as np, trimesh, sys
import woman as M
C = np.array([0, 1.545, .025])                       # the head's middle, from which every point of the skull is seen
BUN = np.array([0, 1.500, -.0385]); BUN_N = np.array([0, -.10, -1.]) / np.hypot(.10, 1)
HAIR = [(0, 20.2), (8, 20.4), (15, 19.4), (21, 17.6), (27, 15.0), (33, 11.2), (39, 6.2), (44, .6), (48, -5), (52, -10), (56, -13.5), (60, -6.5), (68, -3), (76, -5), (84, -13), (91, -28), (102, -42), (125, -52), (150, -57), (180, -58)]   # the hairline: turned from the front, up from level (degrees)
EAR = (69., -26., 14.5, 21.)                         # the ear seen from there: its middle, its half axes
rng = np.random.default_rng(16)
def dirs(az, el): az, el = np.radians(az), np.radians(el); return np.stack([np.sin(az) * np.cos(el), np.sin(el), np.cos(az) * np.cos(el)], -1)
def angs(d): return np.degrees(np.arctan2(d[..., 0], d[..., 2])), np.degrees(np.arcsin(np.clip(d[..., 1], -1, 1)))
def hairline(az):
    """where the hair begins: nobody's is drawn with a ruler (a small peak in front, over the forehead a few millimetres up and down)"""
    a = np.abs(az); return np.interp(a, [h[0] for h in HAIR], [h[1] for h in HAIR]) + np.clip((60 - a) / 14, 0, 1) * (1.1 * np.sin(az * .155 + .9) + .8 * np.sin(az * .37 + 2.3) + .5 * np.sin(az * .83 + .4) - 1.7 * np.exp(-((az - 2) / 7.5) ** 2))
class Skull:
    """how far out the head is each way, the ears smoothed away"""
    def __init__(s):
        V = M.body()[0].copy(); _, T, F, FT, G = M.read(); f = F[G['body']]; E = M.edges(f); a = np.r_[E[:, 0], E[:, 1]]; b = np.r_[E[:, 1], E[:, 0]]; n = len(V); deg = np.maximum(np.bincount(a, minlength=n), 1); ear = np.zeros(n, bool)
        for q in 'lr': i, x = M.target('ears/%s-ear-wing-incr' % q); ear[i[np.linalg.norm(x, axis=1) > .005]] = True
        ear[a[ear[b]]] = True   # (and one ring round it)
        for _ in range(600): W = np.stack([np.bincount(a, V[b, k], n) for k in range(3)], 1) / deg[:, None]; V[ear] = W[ear]
        keep = V[:, 1] > 1.36; f = f[keep[f].all(1)]; s.me = trimesh.Trimesh(V, M.tri(f), process=False); s.grid()
    def grid(s):
        s.A = np.linspace(-180, 180, 361); s.E = np.linspace(-80, 90, 171); a, e = np.meshgrid(s.A, s.E); d = dirs(a.ravel(), e.ravel()); R = np.zeros(len(d)); loc, ri, _ = s.me.ray.intersects_location(np.repeat(C[None], len(d), 0), d)
        np.maximum.at(R, ri, np.linalg.norm(loc - C, axis=1)); R[R == 0] = np.median(R); s.R = R.reshape(a.shape)
        from scipy.ndimage import gaussian_filter; s.R = gaussian_filter(s.R, 1.6, mode=('nearest', 'wrap'))
    def __call__(s, d):
        a, e = angs(d); x = (a + 180) % 360; y = np.clip(e + 80, 0, 169.999); i = np.floor(x).astype(int) % 360; j = np.floor(y).astype(int); fx, fy = x - np.floor(x), y - j; R = s.R; return (R[j, i] * (1 - fx) + R[j, i + 1] * fx) * (1 - fy) + (R[j + 1, i] * (1 - fx) + R[j + 1, i + 1] * fx) * fy
    def at(s, d, h): return C + d * (s(d) + h)[..., None]
SK = None
COLS = 9.0   # the columns in the picture of strands
PART = .20   # the parting: how far to her left (the way's x), from the hairline to a little behind the crown
AXIS = M.unit(BUN - BUN_N * .012 - C); UP = M.unit(np.array([0, 1., 0]) - AXIS[1] * AXIS)   # (the ways run like a globe's meridians, the bun at one pole)
LANES = [(0, 84), (8, 74), (18, 60), (28, 44), (37, 25), (45, 6), (52, -8), (58, -12)]   # over which meridian the hair of the hairline goes: 90 over the crown, 0 level, -12 just over the ear
def comb(d0, n=34, wild=1.0, seed=0, end=17.0):
    """paths over the skull (ways from its middle) from the roots d0 (k,3) to the bun: from the front over the crown and over the ears, from the nape up"""
    r = np.random.default_rng(seed); k = len(d0); az, el = angs(d0); x = d0[:, 0] - PART * np.clip((d0[:, 2] + .55) / 1.2, 0, 1); side = np.where(x >= 0, 1., -1.); th0 = np.degrees(np.arccos(np.clip(d0 @ AXIS, -1, 1))); own = np.degrees(np.arctan2(d0 @ UP, d0[:, 0] * side))
    aa = np.abs(np.degrees(np.arctan2(x, d0[:, 2]))); front = np.interp(aa, [l[0] for l in LANES], [l[1] for l in LANES]); own = np.where((np.abs(az) < 86) & (el > -25), np.maximum(own, -11), own); own = np.where(own > 90, 180 - own, own); own = own - 15 * np.exp(-((90 - own) / 16) ** 2); f = np.clip((th0 - 112) / 30, 0, 1); f = f * f * (3 - 2 * f); ph = own * (1 - f) + front * f + r.normal(0, 1.6, k)
    t = np.linspace(0, 1, n)[None]; th = np.minimum(th0, 158)[:, None] + (end + r.normal(0, 2.0, k) - np.minimum(th0, 158))[:, None] * t; th, pr = np.radians(th), np.radians(ph)[:, None]; lane = np.cos(th)[..., None] * AXIS + np.sin(th)[..., None] * (np.sin(pr)[..., None] * UP + (np.cos(pr) * side[:, None])[..., None] * np.array([1., 0, 0]))
    w = np.clip(t / (.28 + .22 * f[:, None]), 0, 1); w = (w * w * (3 - 2 * w))[..., None]; p = M.unit(d0[:, None] * (1 - w) + lane * w)
    fr = r.uniform(.7, 1.7, k)[:, None]; pa = r.uniform(0, 6.283, k)[:, None]; am = (r.normal(0, .020, k) * wild)[:, None]; q = am * np.sin(6.283 * fr * t + pa) * np.sin(np.pi * t) ** .7; tg = np.gradient(p, axis=1); sd = M.unit(np.cross(p, tg)); p = M.unit(p + sd * q[..., None])
    for _ in range(5):   # (round the ear, over it)
        a, q = angs(p); s = np.sign(a); x = (np.abs(a) - EAR[0]) / EAR[2]; y = (q - EAR[1]) / EAR[3]; ins = (np.hypot(x, y) < 1) & (q > -40); y2 = np.sqrt(np.clip(1 - np.clip(x, -1, 1) ** 2, 0, 1)); y = np.where(ins, y + (y2 - y) * .9, y); p = np.where(ins[..., None], dirs(a, EAR[1] + y * EAR[3]), p); m = p.copy(); m[:, 1:-1] = (p[:, :-2] + 2 * p[:, 1:-1] + p[:, 2:]) / 4; p = M.unit(m)
    return p
def lay(p, base, gain, crown, seed=0):
    """paths lifted off the skull: a hair that comes from further in front lies over those behind it"""
    r = np.random.default_rng(seed + 7); n = p.shape[1]; t = np.linspace(0, 1, n)[None]; q = SK.at(p, np.zeros(p.shape[:2])); run = np.cumsum(np.r_['1', np.zeros((len(p), 1)), np.linalg.norm(np.diff(q, axis=1), axis=2)], axis=1)
    az, el = angs(p); h = base * np.minimum(run / .012, 1) + gain * (1 - np.exp(-run / .055)) + crown * np.exp(-((el - 62) / 26) ** 2) * np.minimum(run / .05, 1); h = h + r.normal(0, .0006, len(p))[:, None] * np.minimum(run / .02, 1) + (r.normal(0, .0007, len(p))[:, None] * np.sin(t * 9 + r.uniform(0, 6, len(p))[:, None])) * np.minimum(run / .02, 1)
    h = h * (1 - .45 * np.clip((t - .82) / .18, 0, 1)); return SK.at(p, h), run
def strips(Q, nrm, w, col, tone, seed=0, vs=None, taper=(.55, 1., .75), bow=.16, wide=3):
    """rows of points -> strips three points wide (or two), a little bowed. -> points, normals, the way of the strands, place in the picture, tone, quads"""
    k, n, _ = Q.shape; t = np.linspace(0, 1, n); T = M.unit(np.gradient(Q, axis=1)); B = M.unit(np.cross(nrm, T)); N = M.unit(np.cross(T, B)); ww = (w[:, None] * np.interp(t, [0, .25, 1], taper)[None])[..., None]; o = []; us = []
    for s in ((-1., 0., 1.) if wide == 3 else (-1., 1.)): o.append(Q + B * ww * s * .5 - N * ww * bow * (abs(s) if wide == 3 else .3)); us.append(s)
    V = np.stack(o, 2); nn = np.stack([M.unit(N + B * s * .55) for s in us], 2); u0 = col / COLS; UV = np.zeros((k, n, wide, 2)); UV[..., 0] = (u0[:, None, None] + (np.array(us)[None, None] * .485 + .5) / COLS); v0 = np.zeros(k) if vs is None else vs[0]; v1 = np.ones(k) if vs is None else vs[1]; UV[..., 1] = (v0[:, None] + (v1 - v0)[:, None] * t[None])[..., None]
    TT = np.repeat(T[:, :, None], wide, 2); tn = np.broadcast_to(np.asarray(tone)[:, None, None, :], (k, n, wide, np.shape(tone)[1])); i = np.arange(k * n * wide).reshape(k, n, wide); F = np.concatenate([np.stack([i[:, :-1, a], i[:, 1:, a], i[:, 1:, a + 1], i[:, :-1, a + 1]], -1).reshape(-1, 4) for a in range(wide - 1)])
    return dict(V=V.reshape(-1, 3), N=nn.reshape(-1, 3), T=TT.reshape(-1, 3), U=UV.reshape(-1, 2), C=np.array(tn).reshape(-1, np.shape(tone)[1]), F=F)
def join(L): o = {k: [] for k in ('V', 'N', 'T', 'U', 'C', 'F')}; b = 0; [([o[k].append(q[k]) for k in o if k != 'F'], o['F'].append(q['F'] + b), (b := b + len(q['V']))) for q in L]; return {k: np.concatenate(v) for k, v in o.items()}
def silver(d0, r):
    """how silver a strip is: a streak that starts at the hairline on the left of the parting, a few hairs at the temples"""
    az, el = angs(d0); near = np.clip((58 - el) / 14, 0, 1); s = np.exp(-((az - 20.5) / 5.4) ** 2) * near; return np.clip(s * r.uniform(.45, 1.1, len(d0)) + (r.random(len(d0)) < .035) * .30 + .22 * np.exp(-((np.abs(az) - 47) / 6) ** 2) * (r.random(len(d0)) < .3), 0, 1)
def tones(d0, seed, how=.20): r = np.random.default_rng(seed + 3); return np.stack([np.clip(r.normal(.5, how, len(d0)), 0, 1), silver(d0, r)], 1)
def roots():
    """where the strips begin: [ways from the head's middle, width, column of the picture, base, gain, crown]"""
    r = np.random.default_rng(5); out = []
    def line(n, inn, jit): a = np.linspace(-178, 178, n) + r.normal(0, jit, n); return dirs(a, np.minimum(hairline(a) + inn + r.normal(0, .8, n), 88))
    out.append(('under', scalp(230, 3, 1.0, front=6.5), (.021, .028), (7,), .0010, .0020, .0040))   # (the shut ones stay well behind the hairline of the forehead, which grows denser little by little)
    for name, inn, n, w, c, g in (('line', 1.4, 190, (.005, .009), (5, 5, 4), .0050), ('line', 3.4, 200, (.007, .011), (4, 4, 5), .0055), ('line', 5.4, 130, (.007, .011), (3, 4), .0057), ('in', 7.0, 130, (.009, .014), (0, 1, 2), .0060), ('in', 10.6, 110, (.010, .015), (0, 1, 2), .0062)): out.append((name, line(n, inn, 1.2), w, c, .0011, g, .0090))
    for inn, n in ((-.3, 190), (.9, 190)): out.append(('baby', line(n, inn, .8), (.004, .007), (8, 8, 6), .0006, .0028, .003))
    p = np.linspace(0, 1, 92); y = p * 122; pd = []   # (along the parting, both sides of it)
    for s in (-1, 1): e = np.radians(28.5 + y); x = PART * np.clip((np.cos(e) + .55) / 1.2, 0, 1) + s * (.030 + r.uniform(0, .03, len(p))); pd.append(M.unit(np.stack([x, np.sin(e), np.cos(e)], 1)))
    out.append(('part', np.concatenate(pd), (.009, .014), (0, 1, 2), .0012, .0070, .0085)); out.append(('top', scalp(230, 6, 4.0, lo=20), (.009, .014), (0, 1, 2), .0022, .0070, .0088)); out.append(('fly', scalp(64, 9, 0.5), (.006, .010), (5, 6), .0016, .0078, .0095)); return out
def scalp(n, seed, inn, lo=-90, front=0.):
    """points spread evenly over where hair grows (front: how much further in over the forehead)"""
    r = np.random.default_rng(seed); i = np.arange(n * 5) + .5; el = np.degrees(np.arcsin(1 - 2 * i / (n * 5))); az = (i * 137.50776) % 360 - 180; ok = (el > hairline(az) + inn + front * np.clip((66 - np.abs(az)) / 18, 0, 1)) & (el > lo); d = dirs(az[ok], el[ok]); return d[r.permutation(len(d))[:n]]
def bun(k_=1.0):
    """a coil of two ropes wound flat round its middle, each rope of strips that turn about it"""
    L = []; r = np.random.default_rng(11); ax = BUN_N; x = np.array([1., 0, 0]); y = np.cross(ax, x); turns = 2.35; n = int(26 + 34 * k_)
    for rope, (rad0, rad1, th, lift) in enumerate((((.0275), .0090, .0135, 0.0), )):
        t = np.linspace(0, 1, n); a = -2.2 + t * turns * 6.283; R = rad0 + (rad1 - rad0) * t ** .85; c = BUN + (np.cos(a) * R * 1.16)[:, None] * x + (np.sin(a) * R * .98)[:, None] * y + ax * (.0035 + .0135 * t ** 1.2)[:, None]; T = M.unit(np.gradient(c, axis=0)); N0 = M.unit(ax - (T @ ax)[:, None] * T); B0 = np.cross(T, N0); tw = 1.15
        for layer, (g, w, cols) in enumerate(((.90, .0125, (7,)), (1.0, .0095, (0, 1, 2)), (1.045, .0070, (3, 4, 5)))):
            k = max(int((12, 27, 21)[layer] * (.35 + .65 * k_)), 9); w = w * (34 / k if layer == 0 else (30 / k) ** .8);
            ph = (np.arange(k) + r.uniform(-.3, .3, k)) / k * 6.283; s0 = r.uniform(-.03, .0, k); q = np.zeros((k, n, 3)); nr = np.zeros((k, n, 3)); fat = th * g * (np.interp(t, [0, .06, .85, 1], [.70, 1, 1, .55]))
            for i in range(k): u = ph[i] + tw * t * turns * 2.2 + .10 * np.sin(t * 17 + i); nn = np.cos(u)[:, None] * N0 + np.sin(u)[:, None] * B0; q[i] = c + nn * (fat * (1 + r.normal(0, .02)))[:, None]; nr[i] = nn
            d0 = np.stack([np.sin(ph) * .5, np.full(k, .6), np.cos(ph)], 1); tn = np.stack([np.clip(r.normal(.48, .20, k), 0, 1), np.clip(np.exp(-((ph - 2.1) / .33) ** 2) * .9 + (r.random(k) < .06) * .3, 0, 1)], 1); L.append(strips(q, nr, np.full(k, w), r.choice(cols, k).astype(float), tn, taper=(1., 1., 1.), bow=.10, vs=(np.zeros(k), np.full(k, 1.0)), wide=3 if layer == 1 else 2))
    return join(L)
def loose():
    """a few locks that have come free: two before the ears, some at the nape"""
    r = np.random.default_rng(21); L = []; n = 22; t = np.linspace(0, 1, n)
    for s in (1., -1.):
        for i in range(5):   # (thin ones: seen from the side, broad strips looked scratched onto her cheek)
            a0 = s * (56 + r.uniform(-2.5, 3)); d = dirs(np.array(a0), np.array(hairline(a0) + 3.0 + i * 1.1)); p0 = SK.at(d[None], np.array([.001]))[0]; ln = (.098 if i < 3 else .065) * r.uniform(.8, 1.1); out = M.unit(np.array([s * 1.0, 0, .35])); q = p0 + out * (.010 * np.sin(np.minimum(t * 2.2, 1.57)) + .008 * np.sin(t * 3.6 + i * .3))[:, None] + np.array([0, -1, 0]) * (ln * t)[:, None] + np.array([0, 0, 1.]) * (.010 * np.sin(t * 4.2 + i * .25) - .012 * t)[:, None] + np.array([s, 0, 0]) * (-.010 * t ** 2)[:, None]
            nr = np.repeat(out[None], n, 0); L.append(strips(q[None], nr[None], np.array([r.uniform(.0028, .0048)]), np.array([6.]), np.array([[r.uniform(.65, 1.), .30 * (r.random() < .3)]]), taper=(.6, 1., .25)))
    for i in range(16):
        a0 = r.uniform(125, 235); a0 = a0 - 360 if a0 > 180 else a0; d = dirs(np.array(a0), np.array(hairline(a0) + r.uniform(0, 3))); p0 = SK.at(d[None], np.array([.0005]))[0]; ln = r.uniform(.020, .045); out = M.unit(np.array([d[0], 0, d[2]])); q = p0 + out * (.004 * np.sin(t * 2.5) + .002)[:, None] + np.array([0, -1, 0]) * (ln * t)[:, None] + np.array([np.sign(d[0]), 0, 0]) * (.006 * t ** 2 * r.uniform(-1, 1))[:, None]; L.append(strips(q[None], np.repeat(out[None], n, 0)[None], np.array([r.uniform(.003, .006)]), np.array([6.]), np.array([[r.uniform(.3, .7), 0.]]), taper=(.7, 1., .2)))
    return join(L)
def strands(size=1024, seed=3, sup=2):
    """the picture of strands: nine columns (0-2 thick, 3-4 half, 5 thin, 6 single hairs, 7 shut, 8 the short hairs of the hairline). red: how bright each is, green: how deep
       it lies, blue: a number of its own, alpha"""
    import numba as nb
    r = np.random.default_rng(seed); S = size * sup; cw = S // int(COLS); col = np.zeros((S, S, 3), np.float32); al = np.zeros((S, S), np.float32)
    @nb.njit(cache=True)
    def draw(col, al, x0, x1, xs, w, a, br, dp, idn, S):
        for y in range(S):
            if a[y] <= 0: continue
            c = xs[y]; h = w[y]
            for x in range(max(x0, int(c - h - 1)), min(x1, int(c + h + 2))):
                d = abs(x + .5 - c); k = min(max(h - d + .5, 0.), 1.) * a[y]
                if k <= 0: continue
                e = 1 - .45 * (d / max(h, .5)) ** 2; al[y, x] = al[y, x] + (1 - al[y, x]) * k; col[y, x, 0] += (br * e - col[y, x, 0]) * k; col[y, x, 1] += (dp - col[y, x, 1]) * k; col[y, x, 2] += (idn - col[y, x, 2]) * k
    y = np.linspace(0, 1, S)
    for c, (n, wd, root, tip, edge) in enumerate(((150, (1.5, 3.2), .05, .03, .10),) * 3 + ((92, (1.4, 2.8), .060, .06, .10), (70, (1.3, 2.6), .075, .06, .10), (32, (1.2, 2.3), .10, .12, .10), (9, (1.2, 2.1), .10, .25, .16), (260, (1.8, 3.6), .0, .0, -.02), (17, (1.0, 1.7), .18, .45, .12))):
        x0, x1 = c * cw, (c + 1) * cw; dep = np.sort(r.random(n))
        for i in range(n):
            u = r.uniform(edge, 1 - edge) if c != 7 else r.uniform(-.02, 1.02); u = u if c == 7 else .5 + (u - .5) * (1 - .15 * r.random()); wob = r.normal(0, .010) * np.sin(y * r.uniform(2, 6) + r.uniform(0, 6)) + r.normal(0, .004) * np.sin(y * r.uniform(9, 18) + r.uniform(0, 6)) + r.normal(0, .03) * (y - .5); xs = (x0 + (u + wob) * cw).astype(np.float32); w = np.full(S, r.uniform(*wd), np.float32) * sup * .5
            a = np.ones(S, np.float32)
            if root: s = r.uniform(0, root); a *= np.clip((y - s) / .03, 0, 1).astype(np.float32); w = w * np.clip((y - s) / .06, .35, 1).astype(np.float32)
            if tip: e = 1 - r.uniform(0, tip) if c < 5 else 1 - abs(r.normal(0, tip)); a *= np.clip((e - y) / .05, 0, 1).astype(np.float32); w = w * np.clip((e - y) / .25, .3, 1).astype(np.float32)
            draw(col, al, x0 + (2 if c != 7 else 0), x1 - (2 if c != 7 else 0), xs, w.astype(np.float32), a, float(.42 + .58 * r.random()), float(.25 + .75 * dep[i]), float(r.random()), S)
    al = al.reshape(size, sup, size, sup).mean((1, 3)); col = col.reshape(size, sup, size, sup, 3).mean((1, 3)); from scipy.ndimage import gaussian_filter, distance_transform_edt   # (the colour carried out past the strands' edges, so that small copies of the picture do not darken)
    near = distance_transform_edt(al < .35, return_distances=False, return_indices=True); col = np.where((al < .35)[..., None], col[near[0], near[1]], col); return np.clip(np.concatenate([col, al[..., None]], 2) * 255, 0, 255).astype(np.uint8)
def make(k=1.0, n=26):
    """k: how many of the strips (the rest are made wider)"""
    global SK
    SK = SK or Skull(); L = []
    for i, (name, d, w, cols, base, gain, crown) in enumerate(roots()):
        r = np.random.default_rng(i * 13 + 1); m = max(int(len(d) * k), 4); d = d[np.linspace(0, len(d) - 1, m).round().astype(int)]; p = comb(d, wild=1.8 if name == 'fly' else 1.0 if name != 'under' else .5, seed=i, n=n * 3 if name == 'baby' else n); p = p[:, :n] if name == 'baby' else p; Q, run = lay(p, base, gain, crown, seed=i); c = r.choice(cols, len(d)).astype(float); w0 = r.uniform(*w, len(d)) * min(k ** -.8, 1.8)
        L.append(strips(Q, p, w0, c, tones(d, i, .09 if name in ('line', 'baby') else .20), taper=(.75 if name == 'line' else .9, 1., .70), vs=(np.zeros(len(d)) if name in ('line', 'part', 'fly', 'baby') else np.full(len(d), .12), np.ones(len(d))), wide=2 if name in ('line', 'fly', 'baby') or k < .5 else 3))
    L += [bun(min(k, 1.)), loose()]; return join(L)
if __name__ == '__main__':
    from PIL import Image
    Image.fromarray(strands()).save(M.W + 'strands.png'); q = make(); np.savez(M.W + 'hair.npz', **q); print('points', len(q['V']), 'triangles', len(q['F']) * 2)
