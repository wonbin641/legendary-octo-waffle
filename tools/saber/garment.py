"""His coat's cloth as one sheet of points: the old man's (tools/elder/garment.py) cut to this man's measures, taken from
   the outlines of the three pictures: longer, the shoulders sloping more, the sleeves wide and to below the elbow."""
import place, numpy as np
exec(open(place.ELDER + 'garment.py', encoding='utf8').read().split("if __name__ ==")[0])   # (its functions, reading the measures below)
HEM, ARMPIT, TIP = .690, 1.235, 1.483
A = Pc([.66, .690, .724, .765, .807, .849, .90, .933, .972, .994, 1.034, 1.058, 1.10, 1.16, 1.235, 1.3], [.2205, .2200, .2180, .2145, .2120, .2090, .2065, .2030, .1920, .1845, .1845, .1955, .2050, .2085, .2095, .2090])
ZF = Pc([.66, .690, .724, .765, .807, .849, .90, .945, .985, 1.034, 1.058, 1.10, 1.142, 1.226, 1.309], [.149, .150, .155, .162, .168, .171, .167, .156, .1455, .1455, .1580, .1650, .1660, .1560, .1400])
ZB = Pc([.66, .690, .724, .807, .849, .90, .945, .985, 1.034, 1.058, 1.10, 1.142, 1.226, 1.309, 1.351], [-.158, -.158, -.160, -.163, -.161, -.154, -.1455, -.1385, -.1385, -.1500, -.1590, -.1680, -.1865, -.1945, -.1985])
NE = 2.3; BELT = 1.014; KNOT = .078   # (the sash's middle at the back and sides, and how far to his left it is tied)
def droop(x, z): return .040 * np.clip((z + .03) / .16, 0, 1) ** 1.5 * np.exp(-((x - KNOT * .7) / .17) ** 2)
YS = Pc([0, .05, .085, .132, .17, .20, .2165, .24], [1.549, 1.549, 1.546, 1.5195, 1.5015, 1.4860, 1.4765, 1.455]); ZS = Pc([0, .08, .2095, .3], [-.075, -.060, -.042, -.038])
VB = np.array([-.020, 1.262]); VT = .080
AW = .247
def zfront(x, y):
    a = AW; s = np.clip((YS(np.abs(x)) - y) / (YS(np.abs(x)) - ARMPIT), 0, 1); p = 1.9; g = (1 - (1 - s) ** p) ** (1 / p); full = -.01 + (ZF(np.clip(y, ARMPIT, 1.30)) + .01) * np.clip(1 - (np.abs(x) / a) ** NE, 0, 1) ** (1 / NE); r = ZS(np.abs(x)); return r + (full - r) * g
def zback(x, y):
    a = AW; s = np.clip((YS(np.abs(x)) - y) / (YS(np.abs(x)) - ARMPIT), 0, 1); p = 2.7; g = (1 - (1 - s) ** p) ** (1 / p); full = -.01 + (ZB(np.clip(y, ARMPIT, 1.351)) + .01) * np.clip(1 - (np.abs(x) / a) ** NE, 0, 1) ** (1 / NE); r = ZS(np.abs(x)); return r + (full - r) * g
AHX = .2095   # (how far out the armholes are)
CO, CI = np.array([.410, .996, .012]), np.array([.250, .945, .012])
ST = Pc([0, .06, .14, .24, .36, .52, .70, .86, 1.0], np.array([[AHX, 1.4800, -.042], [.2350, 1.4560, -.041], [.2620, 1.4140, -.039], [.2860, 1.3680, -.036], [.3060, 1.3040, -.030], [.3340, 1.2280, -.020], [.3680, 1.1420, -.008], [.3940, 1.0620, .004], CO]))
SB = Pc([0, .25, .6, .85, 1.0], np.array([[AHX, 1.235, -.012], [.2100, 1.165, -.008], [.2130, 1.065, .002], [.2220, .985, .010], CI]))
SW = Pc([0, .12, .35, .7, 1.0], np.array([[.082, -.118], [.080, -.110], [.084, -.098], [.090, -.090], [.0930, -.0900]]))
SLEEVE_END = .150   # (how far along the forearm the sleeve goes, the arm half raised: it has slid back, as in the films)
def _lines():
    S, E, Q = fit.SHO, fit.ELB_B, fit.WRI_B; u, f = fit.UA_D, fit.FA_D; up = lambda d: fit.unit(*(np.array([0, 1., 0]) - d * d[1])); m = fit.unit(*(u + f)); end = E + f * SLEEVE_END
    top = np.array([[AHX, 1.4800, -.042], S + u * .080 + up(u) * .060, S + u * .18 + up(u) * .055, E + up(m) * .055, E + f * .11 + up(f) * .053, end + up(f) * .051]); hang = np.array([.245, .236, .226, .212, .206, .203])
    ax = np.array([[1., 0, 0], fit.unit(*(u + [.75, 0, 0])), fit.unit(*(u + [.12, 0, 0])), m, f, f]); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(top, axis=0), axis=1))]; t /= t[-1]; return t, top, hang, ax
_t, _top, _hang, _ax = _lines(); BT, BH, BA = Pc(_t, _top), Pc(_t, _hang), Pc(_t, _ax); BW = Pc([0, .3, .65, 1], np.array([[.106, -.084], [.093, -.087], [.087, -.085], [.085, -.085]]))
# (raised, the arm turns in its sleeve: what lay outside, the hanging arm's, is up and outside on the upper arm and outside by the hand)
TW = Pc([0, .12, .38, .62, 1], [0, .12, .62, 1.10, 1.25]); _tube, _hang_tube = sleeve_b, sleeve; REST = 1.0
def sleeve(s, psi): return _hang_tube(np.asarray(s) * REST, psi)   # (REST: how much of the sleeve is cloth to be draped)
def sleeve_b(s, psi): return _tube(s, psi - TW(s))
NF, NU, NR, NT, NS = 24, 4, 9, 18, 13
def rows_y(k):
    n = NT * k; t = np.linspace(0, 1, n + 1); d = Pc([0, .09, .30, .46, .53, .61, .80, 1], [HEM, .738, .860, .966, 1.014, 1.066, 1.150, ARMPIT]); return d(t)
if __name__ == '__main__':
    import cv2, rast as R, human as H; from place import O, PH; import view as VW
    g = grid(2); V, F = g['V'], g['F']; gb = grid(2, True); T = R.tri(F); print('points', len(V), 'faces', len(F)); n = R.normals(V, T); print('outward', np.mean((n * (V - [0, 1.1, -.02])).sum(1) > 0)); o = []
    for v in ('front', 'back', 'side'):
        im = cv2.imread(PH + v + '.png'); q, m = R.shade(V, T, v); a = im.copy(); a[m] = (im[m] * .4 + q[m] * .6).astype(np.uint8); o.append(cv2.resize(a[110:1330, 320:1180], None, fx=.62, fy=.62, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + 'garment.jpg', np.hstack(o), [1, 88])
    VW.start(8); B, *_ = fit.body(bind=True); VW.put(gb['V'], F, VW.clay((.35, .3, .28), .9)); VW.put(B, H.read()[2][H.group('body')], VW.clay()); c = (0, 1.12, 0); a = [VW.shot((x, 1.35, z), c, 24, 400, 480) for x, z in ((0, 2.6), (1.7, 2.0), (2.6, 0), (0, -2.6))]; cv2.imwrite(O + 'garment3.jpg', np.hstack(a), [1, 88])
