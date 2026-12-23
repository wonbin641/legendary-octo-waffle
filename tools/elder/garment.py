"""The hanten's cloth as one sheet of points, before it is let fall: its outline from the pictures' own (front, back and
   side), its corners laid out in rows and columns so that a coarse one and a fine one are the same sheet (every k-th
   corner of the fine one is one of the coarse). grid(k) -> a dict: V points, F quads, part (which piece each face is of),
   cu, cv where each corner lies in its piece (its place in the picture painted for it)."""
import numpy as np
from scipy.interpolate import PchipInterpolator as Pc
HEM, ARMPIT, TIP = .735, 1.235, 1.512
# half the width without the sleeves; the front's and the back's depth at the middle
A = Pc([.7, .735, .80, .87, .925, .972, .996, 1.046, 1.07, 1.1, 1.15, 1.235, 1.3], [.2245, .2245, .2235, .2185, .2115, .202, .191, .191, .199, .2045, .2065, .2065, .206])
ZF = Pc([.7, .735, .82, .9, .966, .996, 1.046, 1.072, 1.107, 1.144, 1.253, 1.3], [.150, .150, .150, .149, .147, .143, .143, .155, .160, .154, .136, .126])
ZB = Pc([.7, .735, .82, .9, .966, .996, 1.046, 1.072, 1.107, 1.144, 1.253, 1.3], [-.170, -.170, -.173, -.171, -.164, -.157, -.157, -.171, -.181, -.187, -.19, -.193])
NE = 2.2
BELT = 1.021; KNOT = -.077   # (the belt's middle at the back and sides, and how far to his right it is tied)
def droop(x, z): return .036 * np.clip((z + .03) / .16, 0, 1) ** 1.5 * np.exp(-((x - KNOT * .6) / .17) ** 2)   # (how much lower it is in front, by the knot)
def sg(a, p): return np.sign(a) * np.abs(a) ** p
def ring(phi, y):
    """round the body at height y: phi 0 its front, pi/2 its left, pi its back"""
    a = A(y); f = ZF(y); b = ZB(y); c = -.01; s, k = np.sin(phi), np.cos(phi); d = np.where(k > 0, f - c, c - b); return np.stack([a * sg(s, 2 / NE), np.broadcast_to(y, np.shape(phi)) * 1.0, c + d * sg(k, 2 / NE)], -1)
# the ridge of the shoulders seen from the front, how far back it is, and the neck's edge
YS = Pc([0, .05, .085, .14, .19, .2065, .23], [1.56, 1.56, 1.558, 1.540, 1.518, 1.510, 1.49]); ZS = Pc([0, .08, .2065, .3], [-.07, -.058, -.045, -.04])
VB = np.array([-.004, 1.318]); VT = .078     # the V's lowest point, and half the neck's width at the ridge
def yv(x):   # the front's upper edge: up the V to the ridge, then along the ridge
    x = np.abs(x); return np.where(x < VT, VB[1] + (YS(VT) - VB[1]) * (x / VT) ** .92, YS(x))
def yb(x):   # the back's: low behind the neck
    x = np.abs(x); t = np.clip(x / VT, 0, 1); return np.where(x < VT, YS(VT) - .005 * (1 - t ** 2.4) ** .7, YS(x))
AW = .243   # (the chest with the shoulders' own round, cut off at the armhole)
def zfront(x, y):
    a = AW; s = np.clip((YS(np.abs(x)) - y) / (YS(np.abs(x)) - ARMPIT), 0, 1); p = 1.75; g = (1 - (1 - s) ** p) ** (1 / p); full = -.01 + (ZF(ARMPIT) + .01) * np.clip(1 - (np.abs(x) / a) ** NE, 0, 1) ** (1 / NE); r = ZS(np.abs(x)); return r + (full - r) * g
def zback(x, y):
    a = AW; s = np.clip((YS(np.abs(x)) - y) / (YS(np.abs(x)) - ARMPIT), 0, 1); p = 3.0; g = (1 - (1 - s) ** p) ** (1 / p); full = -.01 + (ZB(ARMPIT) + .01) * np.clip(1 - (np.abs(x) / a) ** NE, 0, 1) ** (1 / NE); r = ZS(np.abs(x)); return r + (full - r) * g
# the sleeve's four lines from the armhole to the cuff's lower edge (his left; s along it 0..1): over the arm, under it, before it, behind it
CO, CI = np.array([.409, 1.027, .02]), np.array([.241, .960, .02])   # (the cuff's lower edge, out and in)
ST = Pc([0, .09, .2, .4, .7, 1.0], np.array([[.2065, 1.510, -.045], [.2465, 1.474, -.043], [.277, 1.421, -.038], [.320, 1.301, -.022], [.3675, 1.151, .002], CO]))
SB = Pc([0, .25, .6, 1.0], np.array([[.2065, 1.235, -.012], [.2075, 1.170, -.006], [.2115, 1.075, .008], CI]))
SW = Pc([0, .12, .35, .7, 1.0], np.array([[.082, -.118], [.078, -.108], [.080, -.092], [.083, -.080], [.0805, -.0805]]))   # (how far before and behind the middle it goes)
def sleeve(s, psi):
    """s along it, psi round it: 0 over, pi/2 before, pi under, 3pi/2 behind"""
    t, b, w = ST(s), SB(s), SW(s); c = (t + b) / 2; h = (t - b) / 2; k = 2 / 2.15; cz = np.where(np.sin(psi) > 0, w[..., 0], -w[..., 1]); o = c + h * sg(np.cos(psi), k)[..., None]; o[..., 2] += cz * sg(np.sin(psi), k); return o
# the same sleeve on the arm half raised (the pose he is made in): along the top of the arm, the rest hanging under it
import fit
def _lines():
    S, E, Q = fit.SHO, fit.ELB_B, fit.WRI_B; u, f = fit.UA_D, fit.FA_D; up = lambda d: fit.unit(*(np.array([0, 1., 0]) - d * d[1])); m = fit.unit(*(u + f)); end = E + f * .195
    top = np.array([[.2065, 1.510, -.045], S + u * .085 + up(u) * .066, S + u * .18 + up(u) * .058, E + up(m) * .057, E + f * .1 + up(f) * .055, end + up(f) * .052]); hang = np.array([.275, .245, .222, .2, .188, .180])
    ax = np.array([[1., 0, 0], fit.unit(*(u + [.75, 0, 0])), fit.unit(*(u + [.12, 0, 0])), m, f, f]); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(top, axis=0), axis=1))]; t /= t[-1]; return t, top, hang, ax
_t, _top, _hang, _ax = _lines(); BT, BH, BA = Pc(_t, _top), Pc(_t, _hang), Pc(_t, _ax); BW = Pc([0, .3, .65, 1], np.array([[.108, -.082], [.092, -.086], [.085, -.083], [.0815, -.0815]]))
def sleeve_b(s, psi):
    a = BA(s); a /= np.linalg.norm(a, axis=-1, keepdims=True); up = np.array([0, 1., 0]) - a * a[..., 1:2]; up /= np.linalg.norm(up, axis=-1, keepdims=True); sd = np.cross(a, up); h = BH(s)[..., None] / 2; w = BW(s); k = 2 / 2.1; c = BT(s) - up * h
    return c + up * h * sg(np.cos(psi), k)[..., None] + sd * (np.where(np.sin(psi) > 0, w[..., 0], -w[..., 1]) * sg(np.sin(psi), k))[..., None]
# ---- how many: across the front (and the back), under each arm, up from the armpit, down the body, along the sleeve ----
NF, NU, NR, NT, NS = 24, 4, 9, 16, 12
def rows_y(k):
    """the heights of the rows from the hem to the armpit: closer at the belt"""
    n = NT * k; t = np.linspace(0, 1, n + 1); d = Pc([0, .1, .3, .42, .5, .62, .8, 1], [HEM, .782, .885, .972, 1.021, 1.075, 1.155, ARMPIT]); return d(t)
def eased(V, F, seam, k):
    """the turn at the armholes rounded off: each point drawn to the middle of its neighbours, less the farther from the seam"""
    from scipy.spatial import cKDTree as T; import scipy.sparse as sp
    d = T(V[seam]).query(V)[0]; w = np.clip(1 - d / .095, 0, 1) ** .8; e = np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]; e = np.r_[e, e[:, ::-1]]; n = len(V); a = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)).tocsr(); a.data[:] = 1; a = sp.diags(1 / np.maximum(np.asarray(a.sum(1)).ravel(), 1)) @ a
    keep = np.abs(V[:, 0]) < .1; w[keep] = 0; w = w[:, None]
    U = V
    for _ in range(14 * k * k): U = U + (a @ U - U) * w * .6
    # (what that took off the shoulders is given back, softly: they stay as high and as wide as the pictures have them)
    r = np.flatnonzero((np.abs(V[:, 0]) > .1) & (np.abs(V[:, 0]) < .225) & (V[:, 1] > YS(np.minimum(np.abs(V[:, 0]), .23)) - .006)); D = (V - U)[r]; t = T(U[r]); q = np.exp(-(np.linalg.norm(U[:, None] - U[r][None, ::max(1, len(r) // 60)], axis=2) / .045) ** 2); q = (q @ D[::max(1, len(r) // 60)]) / np.maximum(q.sum(1, keepdims=True), 1e-9); f = np.exp(-(t.query(U)[0] / .06) ** 2)[:, None]; return U + q * f * .85
def grid(k=1, bind=False):
    sleeve_ = sleeve_b if bind else sleeve; under = BT(0) - [0, BH(0), 0] if bind else SB(0)
    nf, nu, nr, nt, ns = NF * k, NU * k, NR * k, NT * k, NS * k; V = []; idx = {}
    def add(key, p):
        if key not in idx: idx[key] = len(V); V.append(p)
        return idx[key]
    na = 2 * (nf + nu); dphi = .26   # (under each arm: this much of the way round to either side)
    def phi(i):   # i 0..na-1: from the front's right edge... over the front to the left, under the arm, over the back, under the other
        i = np.asarray(i, float); F0 = np.pi / 2 - dphi; e = lambda t: np.clip(t, 0, 1)
        return np.select([i <= nf, i <= nf + nu, i <= 2 * nf + nu], [-F0 + 2 * F0 * i / nf, F0 + 2 * dphi * (i - nf) / nu, np.pi / 2 + dphi + 2 * F0 * (i - nf - nu) / nf], np.pi * 1.5 - dphi + 2 * dphi * (i - 2 * nf - nu) / nu)
    # even steps along the cloth rather than even angles
    ph = []; 
    for a, b in ((0, nf), (nf, nf + nu), (nf + nu, 2 * nf + nu), (2 * nf + nu, na)):
        t = np.linspace(phi(a), phi(b), 2001); p = ring(t, 1.12); l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; ph += list(np.interp(np.linspace(0, l[-1], b - a + 1)[:-1], l, t))
    ph = np.array(ph); ys = rows_y(k)
    for j, y in enumerate(ys):
        P = ring(ph, y); P[:, 1] -= droop(P[:, 0], P[:, 2]) * np.exp(-((y - 1.012) / .1) ** 2)
        for i in range(na): add(('t', i, j), P[i])
    arm = {}   # the armhole's edge from the sleeve's own first ring, so that both meet
    # where round the sleeve each point of the armhole is: up the front edge, over, down the back edge, under
    for sx in (1, -1):
        a0, b0 = (nf, nf + nu) if sx > 0 else (0, 2 * nf + nu)
    def upper(front):
        G = np.zeros((nf + 1, nr + 1, 3)); base = (lambda i: ('t', i, nt)) if front else (lambda i: ('t', (nf + nu + (nf - i)) % na, nt))
        X0 = np.array([V[idx[base(i)]] for i in range(nf + 1)]); u = np.linspace(-1, 1, nf + 1); xt = np.sign(u) * np.interp(np.abs(u), [0, .36, 1], [0, VT, .2065]); yt = (yv if front else yb)(xt)
        for j in range(nr + 1):
            t = j / nr; e = t ** 1.0; x = X0[:, 0] * (1 - e) + xt * e; y = X0[:, 1] * (1 - e) + yt * e; z = (zfront if front else zback)(x, y); w = max(0.0, 1 - t * 2.2) ** 1.6; z = z * (1 - w) + X0[:, 2] * w; G[:, j] = np.stack([x, y, z], -1)
        return G
    Gf, Gb = upper(True), upper(False)
    for j in range(1, nr + 1):
        for i in range(nf + 1):
            top = j == nr and abs(Gf[i, nr, 0]) >= VT - 1e-6; add(('f', i, j), Gf[i, j]); 
            if top: idx[('b', i, j)] = idx[('f', i, j)]
            else: add(('b', i, j), Gb[i, j])
    for i in range(nf + 1):
        idx[('f', i, 0)] = idx[('t', i, nt)]; idx[('b', i, 0)] = idx[('t', (nf + nu + (nf - i)) % na, nt)]
    # the sleeves: their first ring is the armhole's edge, eased into the tube over the first rows
    nring = 2 * nr + nu
    for sx in (1, -1):
        e = nf if sx > 0 else 0; keys = [('f', e, nr - j) for j in range(nr)] + [('f', e, 0)]; und = [('t', (nf + m) if sx > 0 else (na - m) % na, nt) for m in range(1, nu)]; keys += und + [('b', e, j) for j in range(nr)]
        P0 = np.array([V[idx[q]] for q in keys]) * [sx, 1, 1]
        # how far round the tube each lies, by the angle about the armhole's middle
        c = np.array([(1.510 + 1.235) / 2, -.03]); an = np.unwrap(np.arctan2((P0[:, 2] - c[1]) / .1, (P0[:, 1] - c[0]) / .1375)); an -= an[0]; even = np.linspace(0, 2 * np.pi, nring + 1)[:-1]
        for j in range(1, ns + 1):
            s = j / ns; m = min(1.0, s / .5); psi = an * (1 - m) + even * m; q = sleeve_(np.full(nring, s), psi); w = max(0.0, 1 - s / .3) ** 2; off = P0 - sleeve_(np.zeros(nring), an); q = q + off * w
            for i in range(nring): add(('s', sx, i, j), q[i] * [sx, 1, 1])
        for i in range(nring): idx[('s', sx, i, 0)] = idx[keys[i]]
    F = []; part = []; cu = []; cv = []
    def quad(a, b, c, d, p, uv): F.append([idx[a], idx[b], idx[c], idx[d]]); part.append(p); cu.append([q[0] for q in uv]); cv.append([q[1] for q in uv])
    half = nu // 2
    for j in range(nt):
        for i in range(na):
            fr = i < nf + half or i >= na - half; p = 0 if fr else 1; x = (i if i < nf + half else i - na) if fr else (2 * nf + nu - i)   # (columns from the wearer's right to his left, on the front and on the back)
            dx = 1 if fr else -1; quad(('t', i, j), ('t', (i + 1) % na, j), ('t', (i + 1) % na, j + 1), ('t', i, j + 1), p, [(x, j), (x + dx, j), (x + dx, j + 1), (x, j + 1)])
    for j in range(nr):
        for i in range(nf):
            quad(('f', i, j), ('f', i + 1, j), ('f', i + 1, j + 1), ('f', i, j + 1), 0, [(i, nt + j), (i + 1, nt + j), (i + 1, nt + j + 1), (i, nt + j + 1)])
            quad(('b', i + 1, j), ('b', i, j), ('b', i, j + 1), ('b', i + 1, j + 1), 1, [(i + 1, nt + j), (i, nt + j), (i, nt + j + 1), (i + 1, nt + j + 1)])
    for sx in (1, -1):
        for j in range(ns):
            for i in range(nring):
                a, b = ('s', sx, i, j), ('s', sx, (i + 1) % nring, j); c, d = ('s', sx, (i + 1) % nring, j + 1), ('s', sx, i, j + 1); q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
                quad(*((a, b, c, d) if sx < 0 else (b, a, d, c)), 2 if sx > 0 else 3, q if sx < 0 else [q[1], q[0], q[3], q[2]])
    V = np.array(V); F = np.array(F)
    if bind: V = eased(V, F, np.array([idx[('s', sx, i, 0)] for sx in (1, -1) for i in range(nring)]), k)
    return dict(V=V, F=F, part=np.array(part), cu=np.array(cu, float) / k, cv=np.array(cv, float) / k, idx=idx, k=k, na=na, ring=nring)
if __name__ == '__main__':
    import view as VW, cv2, sys; from place import O, PH; import rast_e as R; import fit, human as H
    g = grid(2); V, F = g['V'], g['F']; gb = grid(2, True); T = R.tri(F); print('points', len(V), 'faces', len(F)); n = R.normals(V, T); print('outward', np.mean((n * (V - [0, 1.1, -.02])).sum(1) > 0))
    B, *_ = fit.body(); bf = R.tri(H.read()[2][H.group('body')]); o = []
    for v, fn in (('front', 'front.png'), ('back', 'back.jpg'), ('side', 'side.jpg')):
        im = cv2.imread(PH + fn); q, m = R.shade(V, T, v); a = im.copy(); a[m] = (im[m] * .35 + q[m] * .65).astype(np.uint8); o.append(cv2.resize(a[90:1550, 380:1370], None, fx=.6, fy=.6, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + 'garment.jpg', np.hstack(o), [1, 90])
    VW.start(12); B, *_ = fit.body(bind=True); VW.put(gb['V'], F, VW.clay((.35, .3, .28), .9)); VW.put(B, H.read()[2][H.group('body')], VW.clay()); c = (0, 1.12, 0); a = [VW.shot((x, 1.35, z), c, 24, 560, 640) for x, z in ((0, 2.6), (1.7, 2.0), (2.6, 0), (1.6, -2.0), (0, -2.6))]; cv2.imwrite(O + 'garment3.jpg', np.hstack(a), [1, 90])
