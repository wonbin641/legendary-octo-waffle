"""The giant's colours and the small relief of his skin, made up in space (no photograph is in them): dead skin, pale and green
   and bruised in patches, each rope and each body its own; raw meat in the holes between; veins, folds, pores, blood, dirt.
   -> w/col.png (colour), w/bump.png (red, green: the way the skin faces; blue: how open to the light it is)"""
import numpy as np, numba as nb, cv2, time, sys, clay, form
from place import WK
# (called, not written out in full at each of their hundred places: that took the compiler minutes)
@nb.njit(fastmath=True, inline='never', cache=True)
def noise(x, y, z, s): return clay.noise(x, y, z, s)
@nb.njit(fastmath=True, inline='never', cache=True)
def cells(x, y, z, s): return clay.cells(x, y, z, s)
@nb.njit(fastmath=True, inline='always')
def st(a, b, x):
    t = (x - a) / (b - a); t = min(1., max(0., t)); return t * t * (3 - 2 * t)
@nb.njit(fastmath=True, inline='never', cache=True)
def fb(x, y, z, f, s, n):
    a = 1.; t = 0.
    for o in range(n): t += a * noise(x * f, y * f, z * f, s + o * 7); a *= .5; f *= 2.03
    return t
@nb.njit(fastmath=True, inline='never', cache=True)
def vein(x, y, z):
    """thin branching lines: where a warped noise passes nought"""
    u = noise(x * 2.1, y * 2.1, z * 2.1, 71) * .22; v = noise(x * 2.1, y * 2.1, z * 2.1, 72) * .22; a = abs(noise((x + u) * 4.6, (y + v) * 4.6, (z - u) * 4.6, 73)); b = abs(noise((x - v) * 9.5, (y + u) * 9.5, (z + v) * 9.5, 74)); g = st(-.05, .30, noise(x * 1.3, y * 1.3, z * 1.3, 75)); return max(1 - st(.0, .050, a), .7 * (1 - st(.0, .055, b))) * g
@nb.njit(fastmath=True, inline='never', cache=True)
def relief(x, y, z, meat, skin, thread):
    """how far the skin stands out here (metres): folds, pores, veins; fibres where it is meat"""
    w = noise(x * 5, y * 5, z * 5, 31) * .05; a, b, _ = cells(x * 34 + w * 9, y * 34, z * 34 - w * 9, 32); c, d, _ = cells(x * 88, y * 88, z * 88, 33); fold = 1 - abs(noise((x + w) * 13, (y - w) * 13, (z + w) * 13, 34)) * 2.2; fold = max(fold, 0.) ** 3
    h = skin * (.0030 * min(b - a, .5) + .0011 * min(d - c, .4) - .0034 * fold + .0022 * noise(x * 21, y * 21, z * 21, 35) + .0040 * vein(x, y, z))
    f = 1 - abs(noise((x + w * 2) * 30, (y + w) * 24, (z - w * 2) * 30, 36)) * 2; h += meat * (.0042 * max(f, 0.) + .0030 * noise(x * 46, y * 46, z * 46, 37)); return h
PALE, OLIVE, ASH, OCHRE, ROSE = (.705, .635, .545), (.545, .510, .420), (.560, .540, .505), (.625, .520, .390), (.640, .450, .405); RAW, DEEP, BRUISE, BONE, DIRT, BLOOD = (.430, .118, .108), (.120, .018, .022), (.375, .262, .292), (.800, .735, .620), (.225, .180, .135), (.240, .026, .028)
C_ = np.array([PALE, OLIVE, ASH, OCHRE, ROSE, RAW, DEEP, BRUISE, BONE, DIRT, BLOOD])
@nb.njit(parallel=True, cache=True, fastmath=True)
def daub(Q, X, K, C, gum, col, ao_, h):
    n = len(Q)
    for i in nb.prange(n):
        x, y, z = float(Q[i, 0]), float(Q[i, 1]), float(Q[i, 2]); near, far, meat, body, bone, t1, t2, thr, bulge, deep, fa = X[i]; k = K[i]; r = np.empty(3); skin = max(0., 1 - meat)
        def_ = fb(x, y, z, 26., 51, 3); big = fb(x, y, z, .85, 41, 3); mid = fb(x, y, z, 2.3, 42, 3)
        # the skin: patches of several deaths, each rope and body a little its own
        a = st(-.05, .55, big + (t1 - .5) * .9); b = .55 * st(.10, .65, fb(x, y, z, 1.6, 43, 3) + (t2 - .5) * .5); c = .60 * st(.0, .60, mid + (t2 - .5) * 1.1); d = .65 * st(.30, .75, fb(x, y, z, 1.25, 44, 3) + body * (t1 - .6) * .5); g = .7 * body * st(.55, .95, t2)
        for q in range(3):
            v = C[0, q] + (C[1, q] - C[0, q]) * a; v += (C[2, q] - v) * g; v += (C[3, q] - v) * b; v += (C[4, q] - v) * c; v += (C[7, q] - v) * d; r[q] = v
        light = (1 + .17 * def_ + .11 * mid) * (.90 + .22 * t1) * (1 + .10 * body)
        ve = vein(x, y, z) * skin; bl = st(.02, .5, bulge) * .42 * (1 - meat)
        for q in range(3): v = r[q] * light; v += (C[7, q] * .8 - v) * ve * .55; v += (C[8, q] - v) * max(bl, bone * .62); r[q] = v
        # raw where it is shut in, darker the deeper
        red = st(.80, .22, near + .16 * mid) * .92; red = max(red, meat * (.86 + .14 * def_)); red = min(1., red + .30 * st(.2, .7, fb(x, y, z, 5.5, 45, 2)) * skin * (1 - bone)); dk = st(.62, .10, near * .55 + far * .45 + .10 * mid)
        for q in range(3): v = r[q]; v += (C[5, q] * (1 + .30 * def_ + .22 * mid) - v) * red * (1 - .55 * bone); v += (C[6, q] - v) * dk * (.62 + .34 * meat); v += (.62 * (q == 0) + .30 * (q == 1) + .27 * (q == 2) - v) * thr * .45; r[q] = v
        # blood that ran and dried; dirt on what touches the ground
        bs = st(.30, .62, noise(x * 5.2, y * .9, z * 5.2, 46) + .5 * noise(x * 13, y * 2.2, z * 13, 47)) * st(-.1, .4, noise(x * .7, y * .7, z * .7, 48) + .35 * (abs(x) < .8 and y > 8.2 and z > .6)); dt = max(st(2.6, .1, y + .8 * mid) * .72, .40 * st(.25, .7, fb(x, y, z, 3.1, 49, 3)) * st(3., 5., abs(x)))
        for q in range(3): v = r[q]; v += (C[10, q] - v) * bs * .62; v += (C[9, q] - v) * dt * (.55 + .45 * st(.9, .4, near)); r[q] = v
        # his mouth: gums and tongue wet and dark
        if k == 10 or gum[i] > 0:
            u = gum[i]
            for q in range(3): r[q] += ((.345, .070, .072)[q] * (1 + .45 * def_ + .35 * noise(x * 11, y * 11, z * 11, 65)) * (.22 + .78 * near) - r[q]) * u * .88
        if k == 11:
            w = .5 + .5 * noise(x * 9, y * 9, z * 9, 61)
            for q in range(3): r[q] = (.46, .37, .22)[q] * (.55 + .6 * w) * (1 + .3 * noise(x * 60, y * 60, z * 60, 62))
        if k == 12:
            w = st(.12, .85, fa + .12 * noise(x * 40, y * 12, z * 40, 63)); s_ = 1 + .16 * noise(x * 120, y * 14, z * 120, 64)
            for q in range(3): v = (.42, .20, .12)[q] + ((.83, .75, .56)[q] - (.42, .20, .12)[q]) * w; r[q] = v * s_; r[q] += ((.40, .05, .05)[q] - r[q]) * st(.26, .04, fa) * .8
        ao = (.40 + .60 * far ** .8) * (.58 + .42 * near)
        for q in range(3): col[i, q] = min(1., max(0., r[q] * (.52 + .48 * ao)))
        ao_[i] = ao; h[i] = 0. if k == 12 else relief(x, y, z, meat, skin * (1 - .5 * (k == 11)), thr) * 1.15
@nb.njit(parallel=True, cache=True, fastmath=True)
def lay(m, at, Q, Nf, Nl, Tl, ql, h, ao, S, bump):
    """the small relief laid over the way the carving faces: its slope from spot to spot of the picture"""
    n = len(m)
    for i in nb.prange(n):
        g = np.zeros(2)
        for d in range(2):
            p = m[i]; o = 1 if d == 0 else S; u = at[p - o] if p >= o else -1; v = at[p + o] if p + o < S * S else -1; u = np.int64(i) if u < 0 else u; v = np.int64(i) if v < 0 else v
            if u == v: continue
            q = np.sqrt((Q[u, 0] - Q[v, 0]) ** 2 + (Q[u, 1] - Q[v, 1]) ** 2 + (Q[u, 2] - Q[v, 2]) ** 2)
            if q < .03: g[d] = (h[v] - h[u]) / max(q, .002)
        fx, fy, fz = Nf[i]; lx, ly, lz = Nl[i]; tx, ty, tz = Tl[i]; bx, by, bz = (ly * tz - lz * ty) * ql[i], (lz * tx - lx * tz) * ql[i], (lx * ty - ly * tx) * ql[i]; a = fx * tx + fy * ty + fz * tz; b = fx * bx + fy * by + fz * bz; c = fx * lx + fy * ly + fz * lz; k = max(c, .35); a -= g[0] * k; b -= g[1] * k; l = np.sqrt(a * a + b * b + c * c); a /= l; b /= l; c /= l
        if c < .12: w = np.sqrt((1 - .0144) / max(a * a + b * b, 1e-9)); a *= w; b *= w
        bump[i, 0] = .5 + .5 * a; bump[i, 1] = .5 + .5 * b; bump[i, 2] = ao[i]
def spread(I, m, S, by=6):
    """the colours at the rims carried out into the gaps"""
    from scipy import ndimage as ndi
    mask = np.zeros(S * S, bool); mask[m] = True; mask = mask.reshape(S, S); d, (j, i) = ndi.distance_transform_edt(~mask, return_indices=True); return I[j, i]
def main():
    t = time.time(); ld = lambda k: np.load(WK + 'tx_%s.npy' % k); m, Q, N, X, K, Nl, Tl, ql = (ld(k) for k in ('m', 'Q', 'N', 'X', 'K', 'Nl', 'Tl', 'ql')); S = int(sys.argv[1]) if len(sys.argv) > 1 else 4096; n = len(m); col = np.empty((n, 3), np.float32); bump = np.empty((n, 3), np.float32); ao = np.empty(n, np.float32); h = np.empty(n, np.float32)
    # how near each spot is to a gum or the tongue
    g = np.zeros(n, np.float32); k = np.flatnonzero(np.linalg.norm(Q - form.HC - [0, -1, .5], axis=1) < 1.0); q = Q[k].astype(float); d = np.full(len(k), 9.)
    rods = [(form.upper(a, .03), form.upper(b, .03), .058) for a, b in zip(form.BOW[:-1], form.BOW[1:])] + [(form.lower(a, -.03), form.lower(b, -.03), .060) for a, b in zip(form.BOW[:-1], form.BOW[1:])] + [(form.drop((0, -1.03, .25)), form.drop((0, -.985, .74)), .105)]
    for a, b, r in rods: a, b = form.HC + a, form.HC + b; ab = b - a; u = np.clip((q - a) @ ab / (ab @ ab), 0, 1); d = np.minimum(d, np.linalg.norm(q - a - u[:, None] * ab, axis=1) - r)
    e = q - form.HC; hole = np.clip((.62 - np.linalg.norm((e - [0, -1.08, .35]) / [.30, .32, .62], axis=1) * .62) / .12, 0, 1); g[k] = np.maximum(np.clip((.035 - d) / .035, 0, 1), hole); print('mouth %.0f s' % (time.time() - t)); daub(Q, X.astype(np.float32), K, C_, g, col, ao, h); print('daubed %.0f s' % (time.time() - t)); at = np.full(S * S, -1, np.int64); at[m] = np.arange(n); lay(m, at, Q, N, Nl, Tl, ql, h, ao, S, bump); print('laid %.0f s' % (time.time() - t))
    for a, fn in ((col, 'col'), (bump, 'bump')):
        I = np.zeros((S * S, 3), np.uint8); I[m] = np.clip(a * 255 + .5, 0, 255).astype(np.uint8); I = spread(I.reshape(S, S, 3), m, S); cv2.imwrite(WK + fn + '.png', I[..., ::-1], [cv2.IMWRITE_PNG_COMPRESSION, 1])
    print('%.0f s' % (time.time() - t))
if __name__ == '__main__': main()
