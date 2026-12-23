"""The one picture he wears: what he has on is taken from the owner's pictures (their light taken out of it), his skin,
   hair, the cloth round his head, the glasses and the pistol are painted here. -> w/col.png, w/bump.png (r, g: how the
   surface leans; b: how much light gets into it)"""
import numpy as np, cv2, pickle, sys, time
import rast_e as R, bones as K, human as H, fit, gear
from place import W as WD, O, PH, MH
from scipy import ndimage as nd
from scipy.interpolate import Akima1DInterpolator as Akima
S = R.S; ss = K.ss; SIZE = 2048
rng = np.random.default_rng(24)
def hexs(r, g, b): return np.array([r, g, b]) / 255.
CLOTH, PRINT, NAVY = hexs(76, 65, 60), hexs(226, 217, 200), hexs(47, 47, 54)
SKIN, LIMB = hexs(202, 152, 124), hexs(186, 134, 106)
def noise(p, f, seed=0, o=3, st=(1, 1, 1)):
    """soft noise in space, -1..1 (value noise over a small table)"""
    g = np.random.default_rng(seed).random((32, 32, 32)).astype(np.float32) * 2 - 1; r = 0; a = 1.0; t = 0
    for i in range(o): q = (p * np.array(st) * f * 2 ** i + 11.3 * i).T; r = r + a * nd.map_coordinates(g, q % 32, order=1, mode='grid-wrap'); t += a; a *= .5
    return r / t * 1.6
def blur(a, m, s):
    if s > 12:   # (wide ones on a small copy: the same to the eye and many times quicker)
        q = int(s // 5); h, w = m.shape; f = lambda b: cv2.resize(b.astype(np.float32), (w // q, h // q), interpolation=cv2.INTER_AREA); mm = f(m); aa = f(a * (m[..., None] if a.ndim == 3 else m)); k = cv2.GaussianBlur(mm, (0, 0), s / q); r = cv2.GaussianBlur(aa, (0, 0), s / q) / np.maximum(k[..., None] if a.ndim == 3 else k, 1e-4); return cv2.resize(r, (w, h), interpolation=cv2.INTER_LINEAR)
    k = cv2.GaussianBlur(m.astype(np.float32), (0, 0), s); q = cv2.GaussianBlur((a * (m[..., None] if a.ndim == 3 else m)).astype(np.float32), (0, 0), s); return q / np.maximum(k[..., None] if a.ndim == 3 else k, 1e-4)
def pictures():
    """each of the three pictures without its light: cloth and print, and skin, each brought to one colour with its own small ups and downs"""
    out = {}
    for v, fn in (('front', 'front.png'), ('back', 'back.jpg'), ('side', 'side.jpg')):
        im = cv2.imread(PH + fn)[..., :3][..., ::-1].astype(np.float32) / 255; man = cv2.imread(WD + 'mask_%s.png' % v, 0) > 127; val = im.max(2); L = im.mean(2); warm = im[..., 0] - im[..., 2]
        pr = ss(.33, .52, cv2.GaussianBlur(val, (0, 0), .6)) * (warm < .22); pr = pr * ((np.arange(im.shape[0])[:, None] < 1150) | (np.abs(np.arange(im.shape[1])[None] - 876) < 190) | (v == 'side')); er = cv2.erode(man.astype(np.uint8), np.ones((5, 5))) > 0
        cl = er & (val < .36) & (warm < .13); soft = lambda a, k: np.exp(k * np.tanh(np.log(np.maximum(a, .05)) / k)); lb = blur(L, cl, 10); lbb = blur(L, cl, 90); d = soft((L + .012) / (np.maximum(lb, .02) + .012), .34) * soft((lb / np.maximum(lbb, .03)) ** .5, .16)
        pm = er & (pr > .8); pb = blur(L, pm, 30); dp = np.clip(L / np.maximum(pb, .1), .7, 1.25); c = CLOTH * d[..., None] * (1 - pr[..., None]) + PRINT * dp[..., None] * pr[..., None]
        nv = er & (val < .30) & (im[..., 2] >= im[..., 0] - .012); nb_ = blur(L, nv, 10); nbb = blur(L, nv, 90); navy = NAVY * (soft((L + .012) / (np.maximum(nb_, .015) + .012), .34) * soft((nb_ / np.maximum(nbb, .02)) ** .5, .18))[..., None]
        sk = er & (warm > .10) & (val > .22); sb = blur(im, sk, 34); skin = np.clip(im / np.maximum(sb, .03), .5, 1.6); tone = sb / np.maximum(sb.mean(2, keepdims=True), .03); skin = LIMB * skin * np.clip(tone / (LIMB / LIMB.mean()), .94, 1.08) ** .5
        e3 = lambda m: cv2.erode(cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5))), np.ones((5, 5))) > 0; out[v] = dict(iscloth=e3(er & (((val < .38) & (warm < .115) & ~((im[..., 2] > im[..., 0] + .004) & (np.arange(im.shape[0])[:, None] > 1380))) | (pr > .5))), isnavy=e3(nv), cloth=c.astype(np.float32), navy=navy.astype(np.float32), skin=skin.astype(np.float32), man=er, issk=sk, lum=L, detail=(L / np.maximum(blur(L, er, 3.0), .02)).astype(np.float32)); 
    return out
def look_at(pic, zbs, P, N, what, tol=.007, mirror=True, sides=('front', 'back', 'side'), ok=None, side_min=.12):
    """the pictures' colours at places P facing N -> (colour, how surely it is seen)"""
    c = np.zeros((len(P), 3)); w = np.zeros(len(P)); det = np.zeros(len(P))
    for v in sides:
        for mir in ((1, -1) if v == 'side' and mirror else (1,)):
            q, n = P * [mir, 1, 1], N * [mir, 1, 1]; p = R.project(q, v); f = n @ np.array(R.AX[v], float); z = R.samp(zbs[v], p[:, :2])[:, 0]; vis = (p[:, 2] < z + tol) & (f > (side_min if v == 'side' else .12)); k = np.clip(f, 0, 1) ** 3 * vis * (.8 if v == 'side' else 1); k = k * R.samp((pic[v]['man'] if ok is None else pic[v][ok]).astype(np.float32), p[:, :2])[:, 0] ** 2; c += R.samp(pic[v][what], p[:, :2]) * k[:, None]; det += R.samp(pic[v]['detail'], p[:, :2])[:, 0] * k; w += k
    return c / np.maximum(w, 1e-6)[:, None], w, det / np.maximum(w, 1e-6)
def patch(pic, v, x0, x1, y0, y1):
    a = pic[v]['cloth'][y0:y1, x0:x1].mean(2) / CLOTH.mean(); a = a / cv2.GaussianBlur(a, (0, 0), 30); a = np.vstack([np.hstack([a, a[:, ::-1]]), np.hstack([a[::-1], a[::-1, ::-1]])]); return a
def wrap(t, u, v): h, w = t.shape; return nd.map_coordinates(t, [v % (h - 1), u % (w - 1)], order=1, mode='grid-wrap')
def groove(p, pts, w, d, taper=True):
    """a crease along the points (x, y), w wide and d deep -> how deep each p is in it"""
    pts = np.asarray(pts, float); u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))]; pts = Akima(u, pts)(np.linspace(0, u[-1], 6 * len(pts))) if len(pts) > 2 else pts; best = np.full(len(p), 9.); at = np.zeros(len(p)); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))]
    for i in range(len(pts) - 1): a, b = pts[i], pts[i + 1]; e = b - a; t = np.clip(((p - a) @ e) / (e @ e), 0, 1); q = np.linalg.norm(p - a - t[:, None] * e, axis=1); m = q < best; best[m] = q[m]; at[m] = (L[i] + t[m] * (L[i + 1] - L[i])) / L[-1]
    k = np.exp(-(best / w) ** 2) - .35 * np.exp(-((best - 2.1 * w) / (1.1 * w)) ** 2); return d * k * ((np.sin(np.pi * np.clip(at, .04, .96)) ** .6) if taper else 1)
def face(P, N, mpt):
    """an old man's face: (colour, height in metres)"""
    x, y, z = P.T; ax = np.abs(x); f2 = np.stack([ax, y], 1); fr = ss(.0, .35, N[:, 2]) * (z > .02); h = np.zeros(len(P)); wob = noise(P, 60, 3)[:, None] * .0012
    def g(pts, w, d, both=True): 
        q = (f2 if both else P[:, :2]) + wob * [.4, 1]; return groove(q, pts, w, d) * fr
    ye = 1.7155; cr = np.zeros(len(P))
    # the brow
    for k, (dy, d) in enumerate(((.0325, .0007), (.0415, .0009), (.0500, .0009), (.0575, .0006))): cr += g([[-.046, ye + dy - .004], [-.022, ye + dy + .001], [0, ye + dy - .0008 * k], [.024, ye + dy + .0012], [.048, ye + dy - .005]], .0013, d, False)
    cr += g([[.0052, ye + .004], [.0062, ye + .014], [.0070, ye + .025]], .0013, .0011) + g([[0, ye - .002], [.012, ye - .003]], .0010, .0006)
    # round the eyes: the lids' fold, the bags, the crow's feet
    cr += g([[.0165, ye + .0050], [.025, ye + .0105], [.036, ye + .0105], [.047, ye + .0035], [.053, ye - .003]], .0010, .0007) + g([[.0160, ye - .0075], [.024, ye - .0145], [.034, ye - .0165], [.044, ye - .0125], [.050, ye - .005]], .0014, .0008) + g([[.014, ye - .008], [.021, ye - .020], [.032, ye - .0245], [.045, ye - .020]], .0016, .0008)
    for a, b in ((.013, .010), (.004, .004), (-.007, -.005), (-.017, -.012)): cr += g([[.0515, ye - .001 + b * .4], [.060, ye + b * .8], [.071, ye + a * 1.2]], .0010, .0008)
    # from the nose to the mouth, beside it, the cheeks and the chin
    cr += g([[.0165, 1.6600], [.0235, 1.6500], [.0290, 1.6370], [.0325, 1.6250], [.0330, 1.6130]], .0017, .0018) + g([[.0275, 1.6215], [.0300, 1.6110], [.0305, 1.5990], [.0280, 1.5900]], .0014, .0014) + g([[.040, 1.650], [.0465, 1.632], [.0465, 1.612], [.041, 1.597]], .0018, .0009) + g([[-.016, 1.6035], [0, 1.6055], [.016, 1.6035]], .0020, .0010, False)
    for q in np.linspace(-.02, .02, 9): cr += g([[q, 1.6335], [q * 1.05, 1.6425]], .0006, .00035, False)
    h -= cr * .85
    # the neck: rings and two cords
    nk = (y < 1.585) * ss(-.03, .03, z)
    for yy, d in ((1.566, .0012), (1.552, .0014), (1.535, .0010), (1.515, .0008)): h -= nk * d * np.exp(-((y - yy - .010 * (ax / .05) ** 2 - noise(P, 40, 9) * .0015) / .0016) ** 2)
    h += nk * .0020 * np.exp(-((ax - .013 - .25 * (y - 1.50).clip(0)) / .0055) ** 2) * ss(1.49, 1.52, y)
    n1, n2, n3 = noise(P, 55, 1), noise(P, 170, 2), noise(P, 520, 4, 2); h += n2 * .00012 + n3 * .00013 - .00010 * np.maximum(0, noise(P, 900, 7, 1)) ** 2
    # colours
    c = np.repeat(SKIN[None], len(P), 0); red = np.zeros(len(P)); red += .75 * np.exp(-(((ax - .040) / .016) ** 2 + ((y - 1.672) / .015) ** 2)) * fr; red += .9 * np.exp(-((ax / .014) ** 2 + ((y - 1.658) / .014) ** 2)) * fr; red += .8 * ss(.079, .090, ax) * ss(1.645, 1.675, y) * ss(1.745, 1.72, y) * ss(-.06, -.03, z) * ss(.035, .01, z); red += .09 * n1; dark = .55 * np.exp(-(((ax - .033) / .018) ** 2 + ((y - (ye - .010)) / .0075) ** 2)) * fr + .20 * np.exp(-(((ax - .033) / .020) ** 2 + ((y - (ye + .007)) / .006) ** 2)) * fr
    c = c * (1 + red[:, None] * np.array([.02, -.12, -.12])) * (1 - dark[:, None] * np.array([.20, .26, .20])); c *= (1 + .035 * n1 + .020 * n2 + .022 * n3)[:, None]
    lips = np.exp(-(np.maximum(0, np.abs(y - 1.6235 + .0012 * (ax / .024) ** 2) - .0022) / .0032) ** 2) * ss(.0275, .022, ax) * fr; c = c * (1 - lips[:, None]) + lips[:, None] * hexs(168, 104, 92) * (1 + .06 * n3)[:, None]; sl = np.exp(-((y - 1.6236 + .0012 * (ax / .024) ** 2) / .0009) ** 2) * ss(.0285, .024, ax) * fr; c *= (1 - .62 * sl)[:, None]
    c *= (1 - np.clip(cr / .0016, 0, 1)[:, None] * np.array([.13, .17, .17]))
    # spots of age, on the temples and the cheeks most
    for i in range(20):
        r = np.random.default_rng(100 + i); a = r.uniform(-1.35, 1.35); q = np.array([np.sin(a) * .078, r.choice([r.uniform(1.60, 1.70), r.uniform(1.74, 1.81)]), 0]); d = np.hypot(np.arctan2(x, z + .02) - a, (y - q[1]) / .085) * .085; s = r.uniform(.0010, .0042) * (1 if i % 3 else 1.3); k = ss(s, s * .55, d + noise(P, 200, 20 + i, 2) * s * .28) * r.uniform(.12, .36) * (z > -.02); c = c * (1 - k[:, None] * np.array([.34, .44, .52]))
    # brows and stubble, grey
    t = (ax - .012) / .044; by = ye + .0205 + .0045 * np.sin(np.clip(t, 0, 1) * 2.4) - .007 * np.clip(t, 0, 1) ** 2; bw = .0052 * (1 - .55 * np.clip(t, 0, 1)); k = ss(1.15, .45, np.abs(y - by) / bw) * ss(-.03, .08, t) * ss(1.05, .75, t) * fr; st = ss(-.1, .5, np.sin((ax * .9 - (y - by) * 1.3) * 5200 + 5 * noise(P, 260, 12)) + .6 * noise(P, 700, 13, 1)); c = c * (1 - (k * (.25 + .6 * st))[:, None]) + (k * (.25 + .6 * st))[:, None] * hexs(104, 98, 94); h += k * st * .0005
    b = ss(1.648, 1.638, y) * ss(1.555, 1.580, y) * ss(.074, .05, ax) * (z > .01) * (1 - lips) + ss(1.70, 1.67, y) * ss(1.57, 1.59, y) * ss(.045, .062, ax) * ss(-.005, .02, z) * .55; b = np.clip(b, 0, 1) * (.42 + .30 * noise(P, 1100, 15, 1)); c = c * (1 - b[:, None] * .38) + b[:, None] * .38 * hexs(138, 132, 130)
    # hair roots on the scalp
    l = gear.line(P); k = ss(-.010, .012, l + noise(P, 300, 16) * .004); c = c * (1 - k[:, None] * .85) + k[:, None] * .85 * hexs(118, 114, 112) * (1 + .12 * n3)[:, None]
    # the chest: sun and a few hairs
    ch = ss(1.50, 1.44, y); c = c * (1 - ch[:, None] * np.array([.02, .05, .05])); return c, h
def limb_skin(P, N, B):
    n1, n2, n3 = noise(B, 40, 1), noise(B, 150, 2), noise(B, 480, 4, 2); c = LIMB * (1 + .035 * n1 + .018 * n2 + .02 * n3)[:, None] * (1 + .025 * noise(B, 25, 8)[:, None] * np.array([0, -1, -1])); return c, n2 * .00012 + n3 * .00012
def hands(B, h, c, W, side):
    """creases over the knuckles, veins on the back, nails: by the hand's own joints"""
    V, jo, *_ = K.body(); s = '.L' if side == 'L' else '.R'; w = jo['wrist' + s][0]; k2, k5, k3 = (jo['finger%d-1' % n + s][0] for n in (2, 5, 3)); f = fit.unit(*(k3 - w)); u = k2 - k5; u = fit.unit(*(u - f * (u @ f))); pl = np.cross(u, f); pl *= np.sign(pl @ (jo['finger1-3' + s][1] - (k2 + k5) / 2)); d = B - w; a, b, e = d @ f, d @ u, d @ pl; back = ss(.006, -.004, e)
    red = np.zeros(len(B)); cr = np.zeros(len(B))
    for n in range(1, 6):
        for j in (1, 2, 3):
            q, r = jo['finger%d-%d%s' % (n, j, s)]; ax = fit.unit(*(r - q)); t = B - q; l = t @ ax; dist = np.linalg.norm(t - l[:, None] * ax, axis=1); m = (dist < .0135) & (np.abs(l) < .012)
            if j > 1 or n == 1: cr += m * sum(.00040 * np.exp(-((l - o) / .0008) ** 2) for o in (-.0032, 0, .0032)); 
            red += m * np.exp(-(l / .007) ** 2) * .5
            if j == 3:   # the nail: at the tip, on the side away from the palm
                L = np.linalg.norm(r - q); o = np.cross(ax, np.cross(pl, ax)); o = -o / max(np.linalg.norm(o), 1e-6) if n > 1 else -fit.unit(*(np.cross(ax, np.cross(pl - u * .8, ax)))); k = ss(.35, .75, (t - l[:, None] * ax) @ o / np.maximum(dist, 1e-6)) * ss(L * .42, L * .52, l) * ss(L * 1.02, L * .90, l) * (dist < .012); c = c * (1 - .55 * k[:, None]) + .55 * k[:, None] * hexs(214, 176, 158); h = h + k * .0004
    vein = sum(np.exp(-((b - x0 - .010 * np.sin(a * 38 + p) - sl * a) / .0016) ** 2) for x0, p, sl in ((.010, 0, .06), (-.004, 2, -.05), (-.017, 4, -.1), (.024, 1, .0))) * back * ss(-.02, .01, a) * ss(.085, .06, a); h = h + vein * .0007 - cr; c = c * (1 - .10 * vein[:, None] * np.array([1.0, .5, .2])) * (1 + red[:, None] * np.array([.03, -.07, -.07])) * (1 - cr[:, None] / .00045 * .06)
    for i in range(6): r = np.random.default_rng(300 + i); q0 = w + f * r.uniform(-.06, .08) + u * r.uniform(-.03, .03); dd = np.linalg.norm(np.stack([a, b], 1) - [(q0 - w) @ f, (q0 - w) @ u], axis=1); z = r.uniform(.0012, .0036); k = ss(z, z * .5, dd) * back * r.uniform(.15, .4); c = c * (1 - k[:, None] * np.array([.34, .44, .52]))
    return c, h
def hair(P, N):
    x, y, z = P.T; a, along = gear.comb(P); q = lambda f, g, i: np.stack([a * f, along * g, a * 0 + i], 1) / 60; n = noise(q(900, 46, 3), 60, 31, 3); fine = noise(q(2600, 95, 0), 60, 32, 2); lock = noise(q(130, 15, 2), 60, 33, 2)   # (short: no long strands)
    g = .52 + .09 * lock + .15 * n + .17 * fine + .10 * ss(1.80, 1.86, y) + .06 * ss(.03, .09, z) - .20 * ss(1.72, 1.64, y) * ss(-.02, -.06, z); g = np.clip(g, .10, .95); c = np.array([.98, .985, 1.0]) * g[:, None] * .86
    cr = np.exp(-(((x / .040) ** 2) + ((z + .050) / .046) ** 2)) * ss(1.785, 1.83, y); t = np.clip(cr * 1.2 - .42 * (n * .5 + fine * .6 + .1), 0, 1) * .84;   # (the crown, where it is thin)
    c = c * (1 - t[:, None]) + t[:, None] * SKIN * .92; return c, (n * .00045 + fine * .00035 + lock * .0004) * (1 - .5 * t)
def tenugui(P, N, tw, uv):
    n = noise(P, 420, 41, 2); c = np.repeat(hexs(232, 232, 234)[None], len(P), 0)
    if tw is not None: q = np.stack([np.sin(tw[:, 0]) * .9 + tw[:, 1] * 6, np.cos(tw[:, 0]) * .9, tw[:, 1] * 16], 1) / 30
    else: q = np.stack([uv[:, 0] * 34, uv[:, 1] * 30, uv[:, 0] * 0 + 1.3], 1) / 30
    a = noise(q, 30, 45, 3); b = noise(q, 58, 46, 2); m = ss(.16, .22, a) * ss(-.42, -.34, b); m = np.maximum(m, ss(.50, .54, b) * ss(-.1, .0, a)); c = c * (1 - m[:, None]) + m[:, None] * hexs(38, 44, 92); return c * (1 + .04 * n)[:, None], n * .00012 + .0002 * np.sin((tw[:, 0] * 6) if tw is not None else uv[:, 0] * 900) * .5
def boot(P, N, v0):
    f = gear.TOE_OUT; d = P - [fit.ANK[0], 0, fit.ANK[2]]; x = d[:, 0] * f[2] - d[:, 2] * f[0]; z = d[:, 0] * f[0] + d[:, 2] * f[2]; y = P[:, 1]; n1, n2 = noise(P, 50, 51), noise(P, 400, 52, 2); c = np.repeat(hexs(222, 219, 211)[None], len(P), 0); h = n2 * .00010
    dirt = np.clip(ss(.060, .018, y + n1 * .012) * .5 + ss(.13, .19, z + n1 * .02) * ss(.05, .02, y) * .45 + .12 * n1, 0, 1); c = c * (1 - dirt[:, None] * np.array([.20, .25, .34])) * (1 + .035 * n2)[:, None]
    seam = np.zeros(len(P))
    for k in (np.abs(x + .003) + 9 * (z < .0) + 9 * (z > .118) + 9 * (N[:, 1] * .3 + N[:, 2] < .1), np.abs(x) + 9 * (z > -.02), np.abs(z - .010 - (y - .02) * .1) + 9 * (x > 0) + 9 * (y > .152)): seam += np.exp(-(k / .0011) ** 2); h -= .0006 * np.exp(-(k / .0011) ** 2) - .00035 * np.exp(-((k - .0032) / .0012) ** 2)
    toe = np.exp(-((z - .128 - .10 * np.abs(x)) / .0010) ** 2) * (N[:, 1] > .1); seam += toe; h -= .0004 * toe; zip_ = np.exp(-((z - .010 - (y - .02) * .1) / .0024) ** 2) * (x < 0) * (y > .03) * (N[:, 0] * f[2] - N[:, 2] * f[0] < -.4); c = c * (1 - .30 * np.clip(seam, 0, 1)[:, None]) * (1 - zip_[:, None] * .34 * (.6 + .4 * np.sign(np.sin(y * 3000)))[:, None]); cuff = np.exp(-((y - .148) / .0009) ** 2); h -= .0004 * cuff; c *= (1 - .15 * cuff)[:, None]; tw = np.sin((x + y) * 2600) * .5; h += tw * .00005; c *= (1 + .025 * tw)[:, None]; return c, h
def sole(P, N):
    y = P[:, 1]; n = noise(P, 120, 61); c = np.where((y < .0088)[:, None], hexs(152, 106, 60), hexs(206, 200, 187)); g = np.zeros(len(P)); side = np.abs(N[:, 1]) < .6
    for q in (.0088, .0122, .0156): g += np.exp(-((y - q) / .0007) ** 2) * side
    c = c * (1 - .35 * g[:, None]) * (1 + .08 * n)[:, None]; c = c * (1 - np.clip(.30 + .35 * n, 0, 1)[:, None] * np.array([.22, .26, .32])); return c, -.0006 * g
def steel(L, N, bone):
    x, y, z = L.T; n1, n2 = noise(L, 60, 71), noise(L, 500, 72, 2); c = np.repeat(hexs(136, 139, 145)[None], len(L), 0) * (1 + .07 * n1 + .05 * n2)[:, None]; h = np.zeros(len(L)); sl = bone == 'slide'
    ser = sl & (z > .008) & (z < .040) & (np.abs(x) > .0135) & (y > -.004) & (y < .012); q = np.sin(z * 2 * np.pi / .0032) * ser; h += q * .00035; c *= (1 + .22 * q)[:, None]
    grip = (~sl) & (y < -.036) & (y > -.108) & (np.abs(x) > .0128) & (z < .043); k = np.maximum(np.sin((z + y) * 2 * np.pi / .0030), np.sin((z - y) * 2 * np.pi / .0030)) * grip; c = np.where(grip[:, None], hexs(38, 36, 36) * (1 + .20 * k[:, None]), c); h -= .0003 * k * grip
    port = sl & (z > .070) & (z < .112) & (x < -.004) & (y > .0045); c = np.where(port[:, None], hexs(168, 170, 174) * (1 + .05 * n2)[:, None], c); line = np.exp(-((np.abs(z - .091) - .021) / .0006) ** 2) * (x < .0) * (y > .002) * sl; c *= (1 - .6 * line)[:, None]; e = np.exp(-((y + .0065) / .0006) ** 2) * (np.abs(x) > .012) * (z < .15); c *= (1 - .55 * e)[:, None]
    hole = (z > .186) & (np.hypot(x, y - .0055) < .0066); c = np.where(hole[:, None], hexs(12, 12, 13), c); return c, h
def stripes(c, was, u, v, wv, base):
    """the two stripes on either side of his front drawn on, from above his name tags to the seam over the shoulder, on plain
    cloth: the picture sees them there more and more from the side, so that they blur and thin. The way the inner one's inner
    edge runs is measured in the picture; how wide the two are, and the gap, are the front picture's (26 : 12 : 38)"""
    for sd in (1, -1):
        a = u * sd; pale = was.mean(1) > .49; E = []
        for v0 in np.arange(.735, .786, .0025):
            m = (np.abs(v - v0) < .0025) & (a > .225 + (v0 - .735) * .9) & (a < .42); b = np.arange(.20, .42, .002); n, _ = np.histogram(a[m], b); t, _ = np.histogram(a[m], b, weights=pale[m] * 1.); t = np.interp(b[:-1], b[:-1][n > 0], (t / np.maximum(n, 1))[n > 0]); r = [i for i in range(len(t) - 5) if (t[i:i + 5] > .5).all()]
            if r: E.append((v0, b[r[0]]))
        assert len(E) > 12, 'the stripes were not found'
        E = np.array(E); f = np.polyfit(E[:, 0], E[:, 1], 1); r = np.abs(np.polyval(f, E[:, 0]) - E[:, 1]); f = np.polyfit(*E[r <= np.median(r) * 2 + 1e-4].T, 1); x0 = np.polyval(f, v); k = np.hypot(1, f[0]); L = [x0, x0 + .0165 * k, x0 + .0240 * k, x0 + (.0415 + .0065 * ss(.735, .80, v)) * k]   # (across the stripe: 16.5 mm, a gap of 7.5, 24; by the tag as narrow as the picture leaves it)
        on_ = lambda p, q, e=.0006: ss(-e, e, a - p) * ss(e, -e, a - q); on = on_(L[0], L[1]) + on_(L[2], L[3]); top = ss(.733, .741, v) * (a > 0); plain = top * ss(-.004, -.002, a - L[0])
        ink = np.median(was[pale & (np.abs(v - .76) < .02) & (a > L[0] + .004) & (a < L[1] - .004)], 0); c = c + (base - c) * plain[:, None]; near = (top > .5) & (a > L[0] - .012) & (a < L[0] - .002) & (c.mean(1) > CLOTH.mean() * 1.06); c = np.where(near[:, None], base * 1.03, c); on = (on * top)[:, None]; c = c * (1 - on) + on * ink * (1 + (wv - 1) * .5)[:, None]
        print('stripes', sd, len(E), 'measures; slope %.3f, inner edge at .76 %.4f, at the seam %.4f' % (f[0], np.polyval(f, .76), np.polyval(f, .87)))
    return c
def main():
    t0 = time.time(); o = pickle.load(open(WD + 'dense.pkl', 'rb')); q = np.load(WD + 'texel.npz'); pid, tid, bc = q['pid'], q['tid'], q['bc']; pic = pictures(); print('pictures %.0f s' % (time.time() - t0)); V, F, k = [], [], 0
    for p in o:
        if p['kind'] == 'steel': continue
        V.append(p['P']); F.append(p['F'] + k); k += len(p['P'])
    V, F = np.concatenate(V), np.concatenate(F); zbs = {v: np.minimum(R.raster(R.project(V, v), F, R.WW, R.HH)[1], 50) for v in ('front', 'back', 'side')}; col = np.zeros((SIZE, SIZE, 3), np.float32); hgt = np.zeros((SIZE, SIZE), np.float32); mpt = np.full((SIZE, SIZE), 1e-3, np.float32); flat = np.zeros((SIZE, SIZE), bool); weave = patch(pic, 'back', 660, 1090, 1150, 1330)
    for i, p in enumerate(o):
        if not p['own']: continue
        m = pid == i
        if not m.any(): continue
        f = p['F'][tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)][..., None]; at = lambda a: (a[f] * b).sum(1); P, B, uv = at(p['P']), at(p['B']), at(p['uv']); Np = R.normals(p['P'], p['F']); N = at(Np); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); lk = p['look']; h = np.zeros(len(P)); mpt[m] = p['mpt']
        if lk in ('sheet', 'sleeve', 'shorts'):
            if lk in ('sleeve', 'shorts'): P = P * [-1, 1, 1]; N = N * [-1, 1, 1]
            wv = wrap(weave, uv[:, 0] / S, uv[:, 1] / S); Q = P.copy(); Q[:, 1] = np.maximum(Q[:, 1], .757 + .018 * ss(.07, .15, np.abs(Q[:, 0]))) if lk != 'shorts' else np.clip(Q[:, 1], .575, .70); M = N.copy()
            if lk == 'sheet': M[:, 0] = np.where(np.abs(N[:, 0]) > .55, M[:, 0], 0) if False else M[:, 0]
            c, w, d = look_at(pic, zbs, Q, M, 'navy' if lk == 'shorts' else 'cloth', mirror=lk == 'sheet', tol=.012, ok='isnavy' if lk == 'shorts' else 'iscloth', side_min=.62 if lk == 'sheet' and p['name'] != 'band' else .12); base = (NAVY if lk == 'shorts' else CLOTH) * (1 + (wv - 1) * 1.0)[:, None]; k = ss(.004, .05, w)[:, None]; k = k * np.where((Q[:, 1] > P[:, 1] + .001) & (lk != 'shorts'), ss(.36, .5, c.mean(1)), 1)[:, None]; c = base * (1 - k) + c * k
            if lk != 'shorts':
                # what is left of the light in the pictures: its darks and its pales half as deep. And no print where he has
                # none (the sides, where an arm hid the coat, up the sleeves, round the crest on his back, over the
                # shoulders, which the pictures see too much from the side): nothing paler there than the cloth
                l = c.mean(1); pr = ss(.33, .48, l); r = l / CLOTH.mean(); c = c * (pr + (1 - pr) * (1 + (r - 1) * .5) / np.maximum(r, .05))[:, None]; nm = p['name'].split()[0]; u, v = uv.T
                bare = np.maximum(ss(.150, .160, np.abs(P[:, 0])) if nm in ('front', 'back') else 0, 1.0 * (p['name'].startswith('sleeve') | ((np.abs(P[:, 0]) > .135) & (P[:, 1] < 1.10) & (nm in ('front', 'back')))))
                if nm == 'back': bare = np.maximum(bare, ss(.151, .156, np.hypot(u, v - .636)))
                if p['name'] == 'front upper': bare = np.maximum(bare, ss(.788, .800, v))
                was = c; q = c.mean(1) / CLOTH.mean(); t = 1 + np.clip(q - 1, 0, .24) * .25; to = np.where((q > 1)[:, None], c * (t / np.maximum(q, 1))[:, None], c); to = to + (base * t[:, None] - to) * ss(1.1, 1.6, q)[:, None]; c = c + (to - c) * np.broadcast_to(bare, len(c))[:, None]
                if p['name'] == 'front upper': c = stripes(c, was, u, v, wv, base)
            h = (np.clip(d, .5, 1.5) - 1) * k[:, 0] * .00028 + (wv - 1) * (1 - k[:, 0]) * .00028
        elif lk == 'face': c, h = face(at(p['P0']), N, p['mpt'])
        elif lk == 'skin':
            leg = p['name'].startswith('leg'); 
            if leg: P = P * [-1, 1, 1]; N = N * [-1, 1, 1]
            c, h = limb_skin(P, N, B); a, w, d = look_at(pic, zbs, P, N, 'skin', mirror=False, tol=.02, ok='issk'); k = ss(.02, .2, w)
            if not leg: s = p['name'][-1]; hd = at(p['W'])[:, [K.ID[n] for n in ('handL', 'f1L', 'f2L', 'thumb', 'handR', 'trig')]].sum(1); k = k * ss(.45, .1, hd) * ss(.955, .925, P[:, 1]); c, h = hands(B, h, c, None, s)
            a = c + (a - c) * (.42 if leg else .6)   # (the pictures' own reds and pales, less of them: over the whole leg they came out as blotches)
            c = c * (1 - k[:, None]) + a * k[:, None]; h = h + k * (np.clip(d, .7, 1.3) - 1) * .0003
        elif lk == 'eye':
            e = p['at'][0]; d = B - e; d /= np.linalg.norm(d, axis=1, keepdims=True); g = fit.unit(-.035 * np.sign(e[0]), -.05, 1); a = np.arccos(np.clip(d @ g, -1, 1)); t = np.arctan2(d[:, 1], d[:, 0]); n = noise(np.stack([t * 3, a * 0, a * 4], 1), 1.6, 81, 2); ir = ss(.415, .385, a); pu = ss(.165, .145, a); rim_ = np.exp(-((a - .39) / .030) ** 2); c = hexs(226, 214, 200) * (1 - .10 * ss(.5, 1.0, a))[:, None] * (1 - ss(.55, 1.2, a)[:, None] * np.array([.02, .16, .18])); c = c * (1 - ir[:, None]) + ir[:, None] * hexs(74, 48, 32) * (1 + .5 * n * ss(.16, .3, a))[:, None]; c = c * (1 - .55 * rim_[:, None]) * (1 - .93 * pu[:, None]); gl = np.exp(-(np.linalg.norm(d - fit.unit(.22, .30, 1), axis=1) / .055) ** 2); c = c * (1 - gl[:, None]) + gl[:, None]
        elif lk == 'hair': c, h = hair(at(p['P0']), N)
        elif lk == 'tenugui': c, h = tenugui(at(p['P0']), N, at(p['tw']) if 'tw' in p else None, uv)
        elif lk == 'boot': c, h = boot(P, N, None)
        elif lk == 'sole': c, h = sole(P, N)
        elif lk == 'gold': c = np.repeat(hexs(206, 168, 96)[None], len(P), 0)
        elif lk == 'steel': c, h = steel(at(p['local']), N, p['bone'][f[:, 0]])
        col[m] = c; hgt[m] = h
    used = pid >= 0; print('painted %.0f s' % (time.time() - t0))
    # the height's lean, texel by texel, only between texels of one piece
    lx = np.zeros_like(hgt); ly = np.zeros_like(hgt); same = lambda a, b: (a == b) & (a >= 0)
    r, l = np.roll(hgt, -1, 1), np.roll(hgt, 1, 1); okr, okl = same(pid, np.roll(pid, -1, 1)), same(pid, np.roll(pid, 1, 1)); lx = np.where(okr & okl, (r - l) / 2, np.where(okr, r - hgt, np.where(okl, hgt - l, 0))) / mpt; r, l = np.roll(hgt, -1, 0), np.roll(hgt, 1, 0); okr, okl = same(pid, np.roll(pid, -1, 0)), same(pid, np.roll(pid, 1, 0)); ly = np.where(okr & okl, (r - l) / 2, np.where(okr, r - hgt, np.where(okl, hgt - l, 0))) / mpt
    lap = cv2.GaussianBlur(hgt, (0, 0), 4) - hgt; k = cv2.GaussianBlur(used.astype(np.float32), (0, 0), 4); cav = np.clip(lap / np.maximum(mpt, 1e-5) * (k > .9) * 1.6, -.25, .6)
    bump = np.stack([np.clip(-lx, -1, 1) * .5 + .5, np.clip(-ly, -1, 1) * .5 + .5, np.clip(.85 - cav * .8, 0, 1)], -1).astype(np.float32)
    # beyond the edges of each piece its own colours go on
    idx = nd.distance_transform_edt(~used, return_distances=False, return_indices=True); col = col[idx[0], idx[1]]; bump = bump[idx[0], idx[1]]; cv2.imwrite(WD + 'col.png', (np.clip(col, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8)); cv2.imwrite(WD + 'bump.png', (bump[..., ::-1] * 255 + .5).astype(np.uint8)); cv2.imwrite(O + 'col.jpg', cv2.resize((np.clip(col, 0, 1)[..., ::-1] * 255).astype(np.uint8), (1100, 1100), interpolation=cv2.INTER_AREA), [1, 88]); print('done %.0f s' % (time.time() - t0))
if __name__ == '__main__': main()
