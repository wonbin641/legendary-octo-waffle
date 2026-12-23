"""The one picture he wears, 4096 x 2048: his skin from MakeHuman's CC0 skin brought to the tone of the owner's pictures, the
   coat's linen and its print (prints.py), the sash, the boots, his hair and eyes, all painted here.
   -> w/col.png, w/bump.png (r, g: how the surface leans; b: how much light gets into it)"""
import place, numpy as np, cv2, pickle, time, sys
import rast as RS, rast_e as R, bones as K, human as H, fit, gear, folds, prints as PR
from place import W as WD, O, MX, PH
from scipy import ndimage as nd
from build import SW, SH
ss = K.ss
def hexs(r, g, b): return np.array([r, g, b]) / 255.
LINEN, INK, SHORTS = hexs(184, 184, 179), hexs(36, 35, 39), hexs(177, 176, 171)      # (light grey, not white: in the owner's pictures and films the boots are the white of him)
FACE, ARM, LEG = hexs(202, 146, 115), hexs(195, 140, 110), hexs(186, 132, 104)
HAIR = hexs(33, 29, 29)
SKIN = MX + 'skins/middleage_asian_male/middleage_lightskinned_male_diffuse2.png'
_T = {}
def noise(p, f, seed=0, o=3, st=(1, 1, 1)):
    """soft noise in space, -1..1 (value noise over a small table)"""
    if seed not in _T: _T[seed] = np.random.default_rng(seed).random((32, 32, 32)).astype(np.float32) * 2 - 1
    r = 0; a = 1.0; t = 0; p = np.asarray(p, np.float32) * np.asarray(st, np.float32) * f
    for i in range(o): q = (p * 2 ** i + 11.3 * i).T; r = r + a * nd.map_coordinates(_T[seed], q % 32, order=1, mode='grid-wrap'); t += a; a *= .5
    return r / t * 1.6
def groove(d, w): return np.exp(-(d / w) ** 2) - .35 * np.exp(-((np.abs(d) - 2.1 * w) / (1.1 * w)) ** 2)      # (a crease w wide at d = 0, its lips a little raised)
def linen(u, v, seed=1):
    """plain weave with its uneven threads: (how light, how high)"""
    q = np.stack([u, v, u * 0 + seed * .37], 1); a = noise(q, 1, 40 + seed, 2, (950, 44, 1)); b = noise(q, 1, 50 + seed, 2, (44, 950, 1)); c = noise(q, 1, 60 + seed, 2, (620, 120, 1)); d = noise(q, 1, 61 + seed, 2, (120, 620, 1)); g = noise(q, 9, 3, 3); fine = noise(q, 1500, 7, 1)
    return 1 + .020 * (a + b) + .019 * (c + d) + .020 * g + .022 * fine, .000035 * (a + b) + .00003 * (c + d) + .00002 * fine
def creases(p, k=1.0):
    """linen that has been worn a day: small soft folds"""
    a = 1 - np.abs(noise(p, 13, 21, 2)); b = 1 - np.abs(noise(p, 31, 22, 2)); return k * (.00075 * a ** 3 + .00028 * b ** 3)
def stitches(d, along, w=.0006, pitch=.0042): return np.exp(-(d / w) ** 2) * (.55 + .45 * np.sign(np.sin(along * 2 * np.pi / pitch)))
_sk = None
def skin_at(mh, target, mean, even=0.0):
    global _sk
    if _sk is None: im = cv2.imread(SKIN)[..., :3][..., ::-1].astype(np.float32) / 255; l = im.mean(2); _sk = im, np.dstack([l / np.maximum(cv2.GaussianBlur(l, (0, 0), k), .02) for k in (5, 18)])
    im, det = _sk; h, w = det.shape[:2]; p = np.stack([mh[:, 0] * w - .5, (1 - mh[:, 1]) * h - .5], 1); c = R.samp(im, p); d = R.samp(det, p); return c * (target / mean) / np.clip(d[:, 1:], .6, 1.5) ** even, d[:, 0]
def dark(p, s=1.0):
    """how much of the skin the cut hair hides there: from none at its edge to nearly all"""
    t = gear.thick(p); n = noise(p, 95, 16, 2) * .06 + noise(p, 1, 17, 2, (900, 240, 900)) * .11; return ss(.02, 1.04, t + n * ss(.0, .25, t) * (1 - ss(.7, 1, t))) * .95
def face(P, B, N, mh, mean, eyes, ao):
    x, y, z = B.T; ax = np.abs(x); c, det = skin_at(mh, FACE, mean, .55); h = np.clip(det - 1, -.3, .3) * .0011; fr = ss(.0, .35, N[:, 2]) * (z > .02); n1, n2, n3 = noise(B, 55, 1), noise(B, 190, 2), noise(B, 620, 4, 2); c = c * (1 + .022 * n1 + .014 * n2 + .016 * n3)[:, None]; h = h + n2 * .00005 + n3 * .00007
    # a man past forty: a little red in the cheeks, the nose and the ears, a little brown under the eyes
    lum = c.mean(1, keepdims=True); c = c * .45 + .55 * FACE * lum / FACE.mean(); red = .30 * np.exp(-(((ax - .045) / .018) ** 2 + ((y - 1.655) / .016) ** 2)) * fr + .35 * np.exp(-((ax / .015) ** 2 + ((y - 1.645) / .013) ** 2)) * fr + .45 * ss(.080, .092, ax) * ss(1.61, 1.63, y); c = c * (1 + red[:, None] * np.array([.02, -.08, -.09]))
    lip = np.exp(-(np.maximum(0, np.abs(y - 1.6015 + .0004 * (ax / .03) ** 2) - np.where(y < 1.6015, .0078, .0052) * (1 - (ax / .034) ** 2).clip(0)) / .0022) ** 2) * ss(.0345, .029, ax) * fr; c = c * (1 - .80 * lip[:, None]) + .80 * lip[:, None] * hexs(166, 90, 80) * (1 + .05 * n3)[:, None]; mid = np.exp(-((y - 1.6018 - .0002 * (ax / .03) ** 2) / .0010) ** 2) * ss(.0350, .031, ax) * fr; c = c * (1 - .55 * mid)[:, None]
    nos = np.exp(-(((ax - .0098) / .0043) ** 2 + ((z - .1275) / .0055) ** 2) ** 1.5) * ss(-.10, -.45, N[:, 1]) * ss(1.6460, 1.6410, y) * ss(1.6210, 1.6250, y); c = c * (1 - .78 * nos[:, None]) + .78 * nos[:, None] * hexs(66, 34, 27)
    ey = eyes['L'][1]; bag = np.exp(-(((ax - .036) / .017) ** 2 + ((y - (ey - .013)) / .0065) ** 2)) * fr; c = c * (1 - bag[:, None] * np.array([.07, .11, .10]))
    # the forehead's lines, the fold over the eyes, the one between the brows
    wob = noise(B, 60, 3) * .0010; cr = 0; f2 = np.stack([ax, y], 1) + wob[:, None] * [.4, 1]
    def crease(pts, w, d):   # (along a line drawn on his face, deepest in its middle: how deep it is, and the soft shade that lies about it)
        pts = np.asarray(pts, float); u_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))]; q = gear.Pc(u_, pts)(np.linspace(0, u_[-1], 40)); from scipy.spatial import cKDTree; dd, i = cKDTree(q).query(f2); k = d * np.sin(np.pi * np.clip(i / 39., .04, .96)) ** .9 * fr; return np.stack([k * groove(dd, w * 1.5), k * np.exp(-(dd / (w * 2.7)) ** 2)], 1)
    fold = .62 * crease([[.0225, 1.6480], [.0285, 1.6350], [.0345, 1.6200], [.0385, 1.6050]], .0019, 1.0) + .45 * crease([[.0190, 1.6520], [.0225, 1.6450], [.0225, 1.6350], [.0195, 1.6300]], .0011, 1.0) + .55 * crease([[.0190, 1.6800], [.0270, 1.6725], [.0390, 1.6700], [.0510, 1.6760]], .0014, 1.0) + .30 * crease([[.0540, 1.6880], [.0620, 1.6900], [.0690, 1.6955]], .0009, 1.0) + .30 * crease([[.0540, 1.6850], [.0620, 1.6830], [.0690, 1.6810]], .0009, 1.0) + .70 * crease([[.0200, 1.6890], [.0290, 1.6962], [.0420, 1.6962], [.0530, 1.6900]], .0009, 1.0) + .5 * crease([[.0010, 1.5790], [.0100, 1.5800], [.0200, 1.5765]], .0018, 1.0); h = h - fold[:, 0] * .00040; c = c * (1 - np.clip(fold[:, 1], 0, 1.3)[:, None] * np.array([.075, .110, .115]))
    cs = 0
    for yy, d, bend in ((1.737, .35, .9), (1.748, .55, 1.2), (1.759, .35, 1.4)): q = y + wob - (yy - bend * ax ** 2 * 1.2); k = d * ss(.052, .030, ax) * fr; cr = cr + k * groove(q, .0015); cs = cs + k * np.exp(-(q / .0030) ** 2)
    q = ax - .0068 - .10 * (y - 1.70) + wob; k = .55 * ss(1.692, 1.702, y) * ss(1.724, 1.712, y) * fr; cr = cr + k * groove(q, .0014); cs = cs + k * np.exp(-(q / .0026) ** 2); h = h - cr * .00028; c = c * (1 - np.clip(cs, 0, 1)[:, None] * np.array([.040, .062, .064]))
    # brows: thick and straight, falling off outwards
    t = (ax - .0145) / .0485; tc = np.clip(t, 0, 1); by = 1.7002 + .0034 * np.sin(tc * 2.3) - .0056 * tc ** 3; bw = .0061 * (1 - .62 * tc ** 1.5) * (.82 + .18 * ss(0, .2, t)); s = (y - by) / bw; k = ss(1.18, .50, np.abs(s)) * ss(-.02, .10, t) * ss(1.03, .82, t) * (z > .03); st = noise(np.stack([ax * (1.0 - .35 * tc) - (y - by) * (.9 - .55 * tc), (y - by) + ax * .5, ax * 0], 1), 1, 12, 2, (1500, 260, 1)); k = np.clip(k * (.82 + .36 * st), 0, 1) * .90; c = c * (1 - k[:, None]) + k[:, None] * HAIR * 1.25; h = h + k * (.00035 + .00025 * st)
    # lashes: a dark line along the lids' edges
    for e, r in ((eyes['L'], eyes['r']), (eyes['R'], eyes['r'])):
        d = np.linalg.norm(B - e, axis=1) - r; m = (np.abs(x - e[0]) < .021) & (np.abs(y - e[1]) < .013) & (z > e[2] - .002); up = y > e[1] - .0002; k = np.where(m, ss(.00155, .00055, d) * np.where(up, .88, .42), 0); c = c * (1 - k[:, None]) + k[:, None] * hexs(38, 27, 25)
    # shaved this morning
    b = ss(1.640, 1.628, y) * ss(1.535, 1.565, y) * ss(.078, .055, ax) * ss(.000, .038, z) + ss(1.665, 1.64, y) * ss(1.565, 1.59, y) * ss(.052, .068, ax) * ss(-.005, .02, z) * .6; b = np.clip(b * (1 - np.clip(lip, 0, 1)), 0, 1) * (.20 + .11 * noise(B, 1300, 15, 1)); c = c * (1 - b[:, None] * .8) + b[:, None] * .8 * hexs(106, 88, 80)
    k = dark(B) * (y > 1.58); c = c * (1 - k[:, None]) + k[:, None] * HAIR * (1 + .3 * n3)[:, None]
    c = c * (.76 + .24 * ss(.12, .75, ao))[:, None]      # (down in his ears, his nostrils and under his lids no lamp shines as brightly)
    k = mh[:, 1] < gear.INSIDE; q = ss(.1285, .112, z[k])[:, None]; w = ss(.112, .060, z[k])[:, None]; c[k] = ((hexs(158, 86, 78) * (1 - q) + hexs(122, 46, 46) * q) * (1 - w) + hexs(52, 16, 18) * w) * (1 + .10 * n1 + .05 * n2)[k][:, None]; h[k] = n2[k] * .0001; return np.clip(c, 0, 1), h      # (the inside of his mouth)
_wt = {}
def wet(mh, look):
    """his teeth in their gums, and his tongue: MakeHuman's pictures of them, a little warmer"""
    if look not in _wt: im = cv2.imread(place.MX + {'teeth': 'teeth/teeth_base/teeth.png', 'tongue': 'tongue/tongue01/tongue01_diffuse.png'}[look])[..., 2::-1].astype(np.float32) / 255; _wt[look] = im
    im = _wt[look]; c = R.samp(im, np.stack([mh[:, 0] * im.shape[1] - .5, (1 - mh[:, 1]) * im.shape[0] - .5], 1)); return np.clip(c * (np.array([1.22, 1.13, 1.00]) if look == 'teeth' else np.array([.80, .70, .70])), 0, 1), c[:, 0] * 0
def limb(P, B, N, mh, mean, target, leg):
    c, det = skin_at(mh, target, mean); h = np.clip(det - 1, -.3, .3) * .0011; n1, n2, n3 = noise(B, 40, 1), noise(B, 170, 2), noise(B, 560, 4, 2); c = c * (1 + .03 * n1 + .015 * n2 + .016 * n3)[:, None]; h = h + n2 * .00006 + n3 * .00007
    if leg:   # the hair on his shins, thin
        k = ss(.17, .22, B[:, 1]) * ss(.58, .44, B[:, 1]) * ss(.34, .70, noise(np.stack([B[:, 0] * 1.0 + B[:, 1] * .18, B[:, 1], B[:, 2]], 1), 1, 18, 2, (1350, 150, 1350))) * .20; c = c * (1 - k[:, None]) + k[:, None] * hexs(60, 44, 38)
    return np.clip(c, 0, 1), h
def hair(B, uv):
    f = gear.flow(B, B - [0, 1.72, .01]); a = np.arctan2(B[:, 0] - gear.CROWN[0], B[:, 2] - gear.CROWN[2]) * .09; r = np.linalg.norm(B - gear.CROWN, axis=1); q = np.stack([a, r, a * 0], 1); s1 = noise(q, 1, 31, 3, (1100, 60, 1)); s2 = noise(q, 1, 32, 2, (2300, 110, 1)); lo = noise(q, 1, 33, 2, (260, 26, 1)); c = HAIR * (1 + .40 * s1 + .28 * s2 + .22 * lo)[:, None]; k = np.clip(dark(B) / .95, 0, 1)[:, None]; return np.clip(FACE * .96 * (1 - k) + c * k, 0, 1), (s1 * .00040 + s2 * .00026 + lo * .0004) * k[:, 0]
def swatch(uv):
    u, v = uv.T; q = np.stack([u, v, u * 0], 1); s1 = noise(q, 1, 34, 2, (1250, 24, 1)); s2 = noise(q, 1, 35, 2, (2800, 40, 1)); t = v / .04; c = HAIR * (1 + .50 * s1 + .36 * s2)[:, None] * (.80 + .55 * t)[:, None]; return np.clip(c + .035 * np.maximum(s1, 0)[:, None] * t[:, None], 0, 1), s1 * .0003 + s2 * .0002
def boot(P, N):
    f = gear.TOE_OUT; d = P - [fit.ANK[0], 0, fit.ANK[2]]; x = d[:, 0] * f[2] - d[:, 2] * f[0]; z = d[:, 0] * f[0] + d[:, 2] * f[2]; y = P[:, 1]; nx = N[:, 0] * f[2] - N[:, 2] * f[0]; w, wh = linen(z, y + x * .7, 5); n1 = noise(P, 50, 51); c = hexs(226, 224, 219) * (1 + (w - 1) * .55)[:, None]; h = wh * .8 + creases(P, .35); top = .1775 - .0085 * ss(-.012, .036, z)
    dirt = np.clip(ss(.050, .016, y + n1 * .012) * .40 + ss(.13, .19, z + n1 * .02) * ss(.05, .02, y) * .35 + .06 * n1, 0, 1); c = c * (1 - dirt[:, None] * np.array([.16, .20, .27])); g = np.zeros(len(P)); st = np.zeros(len(P))
    front = (np.abs(x + .003) + 9 * (z > .121) + 9 * (z < .0)) ; heel = np.abs(x) + 9 * (z > -.02); arc = np.abs(y - (.060 - 24 * (z + .062) ** 2)) + 9 * (z > -.006) + 9 * (z < -.075); cuff = np.abs(y - top + .0050)
    for q in (front, heel, arc): g += np.exp(-(q / .0009) ** 2); st += np.exp(-((q - .0028) / .0006) ** 2)
    zip_ = (nx < -.35) & (x < 0); zd = np.abs(z + .012 + (y - .10) * .05); tape = ss(.0050, .0044, zd) * zip_ * ss(.052, .056, y); teeth = ss(.0019, .0015, zd) * zip_ * ss(.052, .056, y); c = c * (1 - tape[:, None] * .10) * (1 - teeth[:, None] * (.38 + .22 * np.sign(np.sin(y * 2 * np.pi / .0022)))[:, None]); h = h - tape * .0004 + teeth * .0005
    g += np.exp(-(cuff / .0007) ** 2) * .7; h = h - .0006 * g - .00022 * st; c = c * (1 - .22 * np.clip(g, 0, 1))[:, None] * (1 - .07 * np.clip(st, 0, 1))[:, None]; return np.clip(c, 0, 1), h
def sole(P, N):
    f = gear.TOE_OUT; d = P - [fit.ANK[0], 0, fit.ANK[2]]; z = d[:, 0] * f[0] + d[:, 2] * f[2]; y = P[:, 1] - .007 * ss(.12, .20, z); n = noise(P, 120, 61); lim = .0075 + .0100 * ss(.150, .176, z) + .0085 * ss(-.030, -.050, z); k = ss(lim + .0006, lim - .0006, y)[:, None]; c = hexs(222, 219, 212) * (1 - k) + hexs(176, 122, 66) * k; rib = np.sin(P[:, 1] * 2 * np.pi / .0030) * k[:, 0] * (np.abs(N[:, 1]) < .6); c = c * (1 + .07 * rib + .05 * n)[:, None]; g = np.exp(-((y - lim) / .0006) ** 2); c = c * (1 - .28 * g)[:, None] * (1 - np.clip(.12 + .16 * n, 0, 1)[:, None] * np.array([.2, .24, .3])); return np.clip(c, 0, 1), -.0005 * g + rib * .0002
def eye(B, e):
    d = B - e; d /= np.linalg.norm(d, axis=1, keepdims=True); a = np.arccos(np.clip(d[:, 2], -1, 1)); t = np.arctan2(d[:, 1], d[:, 0]); q = np.stack([np.cos(t) * 2.2, np.sin(t) * 2.2, a * 1.2], 1); n = noise(q, 5.5, 81, 2); v = noise(np.stack([t * 2, a * 5, a * 0], 1), 3.0, 82, 3); ir = ss(.475, .445, a); pu = ss(.185, .165, a); lim = np.exp(-((a - .455) / .036) ** 2); c = hexs(222, 208, 198) * (1 - .10 * ss(.5, 1.0, a))[:, None] * (1 - ss(.55, 1.2, a)[:, None] * np.array([.03, .20, .22])); vein = ss(.35, .7, 1 - np.abs(v) * 4) * ss(.6, .95, a) * .22; c = c * (1 - vein[:, None] * np.array([.1, .55, .55])); i = hexs(58, 34, 21) * (1 + .55 * n * ss(.18, .34, a) + .35 * ss(.22, .40, a))[:, None]; c = c * (1 - ir[:, None]) + ir[:, None] * i; return np.clip(c * (1 - .62 * lim[:, None]) * (1 - .95 * pu[:, None]), 0, 1), a * 0
def shoulder():
    """the seam over his shoulders, from the neck out to the armhole, in the pictures' pose (his left): points, and how far along"""
    g, B, P, *_ = cloth_sheet(); k = 3; import garment as G; L = np.array([P[g['idx'][('f', i, G.NR * k)]] for i in range(G.NF * k // 2 + G.NU * k // 4, G.NF * k + 1)]); L = L[L[:, 0] > .02]; return L, np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]
def cloth_sheet(): import cloth; return cloth.sheet()
def sleeve():
    """the sleeve's own lengths: along the top of the arm from the armhole, and round it, row by row"""
    g, B, P, *_ = cloth_sheet(); import garment as G; ns = G.NS * 3; ring = g['ring']; ix = g['idx']; top = np.array([P[ix[('s', 1, 0, j)]] for j in range(ns + 1)]); al = np.r_[0, np.cumsum(np.linalg.norm(np.diff(top, axis=0), axis=1))]; c0 = ring // 2; Q_ = np.array([[P[ix[('s', 1, (i + c0) % ring, j)]] for i in range(ring + 1)] for j in range(ns + 1)]); u = np.c_[np.zeros(ns + 1), np.cumsum(np.linalg.norm(np.diff(Q_, axis=1), axis=2), 1)]; u = u - u[:, [ring - c0]]; rd = np.array([sum(np.linalg.norm(P[ix[('s', 1, (i + 1) % ring, j)]] - P[ix[('s', 1, i, j)]]) for i in range(ring)) for j in range(ns + 1)]); return {'S': np.linspace(0, 1, ns + 1), 'al': al, 'ring': np.convolve(np.pad(rd, 3, mode='edge'), np.ones(7) / 7, 'valid'), 'len': al[-1], 'c': u}
def coat(p, P, B, N, uv, sp, info):
    """the coat's cloth, colour and height, with its print, its seams and stitches"""
    u, v = uv.T; nm = p['name'].split(' upper')[0].rstrip('LR'); w, h = linen(u, v, {'front': 1, 'back': 2, 'sleeve': 3, 'band': 4}.get(nm, 5)); h = h + creases(np.stack([u, v, u * 0 + {'front': 0, 'back': .7, 'sleeve': 1.3}.get(nm, 2)], 1), .35 if nm != 'band' else .30) + (folds.height(nm, u, v + (0 if nm == 'sleeve' else .690)) if nm != 'band' else 0); ink = np.zeros(len(P)); g = np.zeros(len(P)); st = np.zeros(len(P)); x, y, z = P.T
    if nm in ('front', 'back'):
        ink = PR.waist(P, N); L, s = info['shoulder']; ax = np.abs(x); m = (y > 1.36) & (ax > .085)
        if m.any():   # the squares along the shoulder: from the neck out
            q = np.c_[ax[m], y[m], z[m]]; from scipy.spatial import cKDTree; fine = np.linspace(0, s[-1], 400); Lf = np.stack([np.interp(fine, s, L[:, i]) for i in range(3)], 1); d, i = cKDTree(Lf).query(q); al = fine[i]; c = d * (1 if nm == 'front' else -1); ink[m] = np.maximum(ink[m], PR.squares_along(al, c * np.sign(x[m]), info['first'], info['pitch'], info['n0'], info['half'], .0005))
        if nm == 'back': m = (np.abs(x) < .115) & (y > 1.135) & (y < 1.50); ink[m] = np.maximum(ink[m], PR.at('back', P[m])); g += groove(x, .0010) * .8; st += stitches(np.abs(x) - .0035, y)      # (the letters down his back; the seam down the middle)
        e = v - info['hem'][nm]; st += stitches(e - .0665, u) * 1.0; g += .5 * groove(e - .0680, .0010)
    elif nm == 'sleeve':
        S_, a = sp.T; L = info['len']; al = v; round_ = np.interp(S_, info['S'], info['ring']); c = u; ink = PR.squares_along(al, c, info['s_first'], info['pitch'], info['n1'], info['half'], .0005); n = int(round(info['ring'][-6] / .0540)); t = a * n; i = np.floor(t); ink = np.maximum(ink, PR.square((t - i - .5) * round_ / n, al - (L - .0425), .0262, .0005)); g += .9 * groove(al - .118, .0012) + .9 * groove(al - (L - .0790), .0012); st += stitches(al - .1225, c) + stitches(al - (L - .0835), c) + .8 * stitches(al - (L - .0050), c)
    elif nm == 'band':
        m = (y > 1.17) & (y < 1.475) & (N[:, 2] > .15) & (sp[:, 0] < .02) | ((y > 1.17) & (y < 1.475) & (N[:, 2] > .15) & (sp[:, 0] > .98)); vis = PR.seen('front', P[m], tol=.010); ink[m] = PR.at('front', P[m]) * vis; e = np.minimum(u, .066 - u); edge = ss(.0030, .0042, e); ink = ink * edge; st += stitches(e - .0026, v, .0005) * .9
    ink = np.clip(ink * (1 - .10 * (noise(np.stack([u, v, u * 0], 1), 1, 71, 2, (700, 700, 1)) > .55)), 0, 1); c = LINEN * w[:, None]; dye = INK * (1 + (w - 1) * 2.2)[:, None]; c = c * (1 - ink[:, None]) + dye * ink[:, None]; h = h - g * .00055 - st * .00016; c = c * (1 - np.clip(g, 0, 1) * .16 - np.clip(st, 0, 1) * .055)[:, None]; return np.clip(c, 0, 1), h
def main():
    t0 = time.time(); o = pickle.load(open(WD + 'dense.pkl', 'rb')); q = np.load(WD + 'texel.npz'); pid, tid, bc = q['pid'], q['tid'], q['bc']; V, F, k = [], [], 0; by = {p['name']: p for p in o}
    for p in o:
        if p['look'] in ('lock', 'swatch', 'linen', 'lining', 'eye', 'teeth', 'tongue'): continue
        V.append(p['P']); F.append(p['F'] + k); k += len(p['P'])
    PR.SOLID['all'] = (np.concatenate(V), np.concatenate(F)); hd = by['head']; hd['B0'] = hd.get('B0', hd['B']); m = (np.abs(hd['B'][:, 0]) < .055) & (hd['B'][:, 1] > 1.63) & (hd['B'][:, 1] < 1.765) & (hd['B'][:, 2] > .05); fmean = skin_at(hd['mh'][m], np.ones(3), np.ones(3))[0].mean(0); lm = skin_at(by['legL']['mh'], np.ones(3), np.ones(3))[0].mean(0); m = by['armL']['W'][:, [K.ID['faL'], K.ID['fatL']]].sum(1) > .6; am = skin_at(by['armL']['mh'][m], np.ones(3), np.ones(3))[0].mean(0); print('the skin picture: face', np.round(fmean * 255), 'leg', np.round(lm * 255), 'arm', np.round(am * 255))
    EV = K.body()[0]; eyes = {'L': K.EYE(EV, 'l'), 'R': K.EYE(EV, 'r')}; eyes['r'] = np.linalg.norm(EV[np.unique(H.read()[2][H.group('helper-l-eye')])] - eyes['L'], axis=1).max()
    L, s = shoulder(); sl = by['sleeveL']; pitch, half = .0660, .0318; first = s[-1] - .0330 - pitch * int((s[-1] - .035 - .10) / pitch + .5) * 0; info = {'shoulder': (L, s), 'pitch': pitch, 'half': half, 'hem': {n: by[n]['uv'][:, 1].min() for n in ('front', 'back')}, **sleeve()}
    # the squares run on from the shoulder into the sleeve: the cloth's own length from the neck to above the cuff's row, evenly parted
    neck = np.interp(.118, L[:, 0], s); total = s[-1] - neck + info['len'] - .090; n = int(round(total / .0700)); pitch = total / n; info['pitch'] = pitch; info['half'] = pitch * .475; info['first'] = neck + pitch / 2; info['n0'] = int(np.floor((s[-1] - info['first']) / pitch + .5)) + 1; info['s_first'] = info['first'] - s[-1]; info['n1'] = n; print('squares: %d of %.1f mm from the neck; the shoulder %.3f, the sleeve %.3f long, %.3f to %.3f round' % (n, pitch * 1e3, s[-1] - neck, info['len'], info['ring'][0], info['ring'][-1]))
    col = np.zeros((SH, SW, 3), np.float32); hgt = np.zeros((SH, SW), np.float32); mpt = np.full((SH, SW), 1e-3, np.float32)
    for i, p in enumerate(o):
        if not p['own']: continue
        m = pid == i
        if not m.any(): continue
        f = p['F'][tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)][..., None].astype(np.float32); at = lambda a: (np.asarray(a, np.float32)[f] * b).sum(1); P, B, uv = at(p['P']), at(p['B']), at(p['uv']); N = at(p['N']); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); lk = p['look']; mpt[m] = p['mpt']
        if lk in ('face', 'hair', 'eye'): B = at(p['B0'])
        if lk == 'face': c, h = face(P, B, N, at(p['mh']), fmean, eyes, at(np.asarray(p['ao'])[:, None])[:, 0])
        elif lk == 'skin': leg = p['name'].startswith('leg'); c, h = limb(P, B, N, at(p['mh']), lm if leg else am, LEG if leg else ARM, leg)
        elif lk == 'hair': c, h = hair(B, uv)
        elif lk == 'swatch': c, h = swatch(uv)
        elif lk == 'eye': c, h = eye(B, p['at'][0])
        elif lk in ('teeth', 'tongue'): c, h = wet(at(p['mh']), lk)
        elif lk == 'boot': c, h = boot(P, N)
        elif lk == 'sole': c, h = sole(P, N)
        elif lk == 'linen': w, h = linen(*uv.T, 1); c = LINEN * .93 * w[:, None]
        elif lk == 'sash': sp = at(p['sp']); c, w = PR.sash(sp[:, 0], sp[:, 1]); q = np.stack([uv[:, 0], uv[:, 1], uv[:, 0] * 0], 1); t = noise(q, 1, 44, 2, (900, 900, 1)); c = np.clip(c * (1 + .05 * t)[:, None], 0, 1); h = (w - .5) * .00018 + t * .00004
        elif lk == 'shorts':
            w, h = linen(*uv.T, 6); c = SHORTS * w[:, None]; h = h + creases(np.stack([*uv.T, uv[:, 0] * 0 + 3], 1), .4) + folds.height('shorts', uv[:, 0] - .32, uv[:, 1] + .20); a, up = at(p['sp']).T; st = stitches(up - .0225, uv[:, 0]) + .8 * stitches(np.abs(a - .25) * .62 - .0035, uv[:, 1]) + .8 * stitches(np.abs(a - .75) * .62 - .0035, uv[:, 1]); g = .8 * groove((a - .25) * .62, .0010) + .8 * groove((a - .75) * .62, .0010) + .5 * groove(up - .0238, .0010); h = h - g * .0005 - st * .00015; c = c * (1 - np.clip(g, 0, 1) * .15 - np.clip(st, 0, 1) * .05)[:, None]
        else: c, h = coat(p, P, B, N, uv, at(p['sp']), info)
        col[m] = c; hgt[m] = h
    used = pid >= 0; print('painted %.0f s' % (time.time() - t0), flush=True)
    # the height's lean, texel by texel, only between texels of one piece
    same = lambda a, b: (a == b) & (a >= 0)
    def lean(ax):
        r, l = np.roll(hgt, -1, ax), np.roll(hgt, 1, ax); okr, okl = same(pid, np.roll(pid, -1, ax)), same(pid, np.roll(pid, 1, ax)); return np.where(okr & okl, (r - l) / 2, np.where(okr, r - hgt, np.where(okl, hgt - l, 0))) / mpt
    lx, ly = lean(1), lean(0); lap = cv2.GaussianBlur(hgt, (0, 0), 4) - hgt; k = cv2.GaussianBlur(used.astype(np.float32), (0, 0), 4); cav = np.clip(lap / np.maximum(mpt, 1e-5) * (k > .9) * 1.6, -.25, .6); bump = np.stack([np.clip(-lx, -1, 1) * .5 + .5, np.clip(-ly, -1, 1) * .5 + .5, np.clip(.85 - cav * .8, 0, 1)], -1).astype(np.float32)
    # beyond the edges of each piece its own colours go on
    idx = nd.distance_transform_edt(~used, return_distances=False, return_indices=True); col = col[idx[0], idx[1]]; bump = bump[idx[0], idx[1]]; cv2.imwrite(WD + 'col.png', (np.clip(col, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 2]); cv2.imwrite(WD + 'bump.png', (bump[..., ::-1] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 2]); cv2.imwrite(O + 'col.jpg', cv2.resize((np.clip(col, 0, 1)[..., ::-1] * 255).astype(np.uint8), (2000, 1000), interpolation=cv2.INTER_AREA), [1, 88]); print('done %.0f s' % (time.time() - t0))
if __name__ == '__main__': main()
