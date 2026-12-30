"""Where her feet stand in the owner's pictures: both shoes flat on one ground, laid on the pictures' outlines of them (places read off with a grid, dots of the 1500 x 2000 picture)
   -> w/feet.json: for each picture and foot how it is turned and where its ankle is, the lens's place at 0 (metres). posejson.py stands her on them (run it before this for w/poses_raw.json, and again after). python feet.py [g,a,..]"""
import sys, os, json, time, numpy as np, cv2, posed as P, skinny as S, shoe as SH, scipy.ndimage as ND
from multiprocessing import Pool
from scipy.optimize import least_squares
from place import *
cv2.setNumThreads(0); K = 25.5; Z = 3; X0 = np.array([.158, -.8712, .09])
_G = [(634.5, 1905), (634, 1912), (637, 1916), (650, 1920.5), (670, 1922), (700, 1922.5), (715, 1921.5), (730, 1918), (734, 1912), (735, 1900), (748, 1840), (747.5, 1825), (747, 1810), (636, 1892), (641, 1878), (649, 1862), (655, 1846), (662, 1827)]
PT = dict(
    g=dict(right=_G, left=[(869.5, 1905), (869, 1913), (864, 1918), (850, 1921), (820, 1922.5), (800, 1922.5), (785, 1921), (773, 1917), (769, 1912), (768, 1900), (757, 1840), (757.5, 1825), (758, 1812), (867, 1892), (861, 1876), (855, 1861), (848, 1845), (841, 1826)]),
    h=dict(left=[(661, 1905), (663, 1913), (668, 1918), (680, 1920), (700, 1920), (725, 1919.5), (737, 1917), (740, 1911), (740, 1897), (742, 1850), (743, 1830), (642, 1877), (641, 1868), (643, 1858), (648, 1845), (655, 1830)],
           right=[(757, 1912), (760, 1917), (770, 1919.5), (800, 1920), (820, 1919.5), (831, 1916), (837, 1909), (757, 1897), (755, 1845), (754, 1830), (858, 1876), (858, 1865), (856, 1855), (852, 1841), (845, 1826)]),
    a=dict(left=[(690, 1905), (689, 1915), (693, 1921.5), (700, 1923.5), (720, 1927), (740, 1929), (760, 1930), (780, 1928.5), (800, 1924), (815, 1917), (830, 1907), (845, 1898), (857, 1891), (862, 1885), (863, 1875), (861, 1862), (861, 1850), (862, 1830), (692, 1895), (697, 1885), (703, 1875), (712, 1866)],
           right=[(589, 1890), (588.5, 1896), (592, 1900), (600, 1903), (620, 1906), (640, 1908), (655, 1907.5), (670, 1905), (685, 1901), (590, 1882), (592, 1872), (598, 1862), (607, 1856), (620, 1849)]),
    f=dict(left=[(599, 1885), (598.5, 1893), (601, 1900), (607, 1908), (625, 1918), (650, 1924.5), (670, 1927), (700, 1927), (730, 1925), (760, 1922.5), (800, 1920.5), (835, 1919), (845, 1917), (853, 1913), (857, 1907), (859, 1900), (858.5, 1885), (856, 1860), (852, 1842), (851, 1830), (850, 1815), (601, 1878), (606, 1871), (613, 1867), (625, 1862), (640, 1857), (655, 1852)],
           right=[(598, 1855), (597.5, 1862), (600, 1867), (599, 1846), (602, 1838), (607, 1832), (615, 1828), (630, 1825), (645, 1822)]),
    d=dict(right=[(636.5, 1860), (637, 1870), (641, 1880), (648, 1889), (658, 1895), (670, 1899), (685, 1900.5), (700, 1899.5), (712, 1896), (722, 1890), (730, 1881), (734, 1870), (735, 1860), (734, 1845), (733, 1830), (733, 1815), (735, 1795), (637, 1845), (640, 1830), (644, 1815), (649, 1800), (655, 1785)],
           left=[(865, 1860), (864.5, 1870), (861, 1880), (854, 1889), (844, 1895), (830, 1898.5), (812, 1900.5), (800, 1899.5), (789, 1896), (779, 1890), (771, 1881), (768, 1870), (767, 1860), (768, 1845), (769, 1830), (769.5, 1815), (767, 1795), (864, 1845), (861, 1830), (857, 1815), (852, 1800)]),
    c=dict(right=[(634, 1840), (635, 1855), (639, 1867), (646, 1878), (656, 1887), (668, 1892), (685, 1895.5), (700, 1894.5), (712, 1890), (722, 1882), (729, 1870), (733, 1855), (733.5, 1840), (733, 1825), (732.5, 1810), (733, 1790), (735, 1765), (739, 1740), (743, 1715), (635, 1825), (637, 1810), (641, 1792), (646, 1770)],
           left=[(866, 1840), (865, 1855), (861, 1867), (854, 1878), (845, 1886), (832, 1892), (815, 1894.5), (800, 1893), (789, 1888.5), (779, 1881), (772, 1870), (768, 1855), (767, 1840), (768, 1825), (769, 1810), (769, 1790), (766, 1765), (761, 1740), (757, 1715), (865, 1825), (863, 1810), (859, 1792)]))
YAW = dict(g=0, h=np.pi, a=-np.radians(34), f=-np.radians(90), d=0, c=0); DOWN = dict(d=.27, c=.60)   # (about how each picture sees her; how far it looks down, radians; the others are level)
def coarse(): q, *_ = SH.upper(140, 18); n = SH.sole(140); a = SH.grid(q, (0, 0), (1, 1), True); return SH.world(np.vstack([a[0], n[0]])) - X0, np.vstack([a[2], n[2] + len(a[0])])
def ry(a): c, s = np.cos(a), np.sin(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def tilt(p, r): u = np.array([-r, 1, p]); u /= np.linalg.norm(u); x = np.array([1, 0, 0]) - u * u[0]; x /= np.linalg.norm(x); return np.stack([x, u, np.cross(x, u)], 1)
def stood(p, i): t = tilt(p[0], p[1]); u = t[:, 1]; x, z, yaw = p[3 + 3 * i:6 + 3 * i]; return t @ ry(yaw), np.array([x, (p[2] - u[0] * x - u[2] * z) / u[1], z])
def far(A, T, f, box, pts):
    """how far (dots) the points lie outside the outline of a thing seen by the lens"""
    zc = -A[:, 2]; px = np.stack([750 + f * A[:, 0] / zc - box[0], 1000 - f * A[:, 1] / zc - box[1]], 1) * Z; im = np.zeros((box[3] * Z, box[2] * Z), np.uint8); t = np.round(px[T] * 16).astype(np.int32); a = np.cross(px[T[:, 1]] - px[T[:, 0]], px[T[:, 2]] - px[T[:, 0]])
    for q in t[np.abs(a) > .02]: cv2.fillConvexPoly(im, q, 255, shift=4)
    d = cv2.distanceTransform(255 - im, cv2.DIST_L2, 3) - cv2.distanceTransform(im, cv2.DIST_L2, 3); return ND.map_coordinates(d, [(pts[:, 1] - box[1]) * Z, (pts[:, 0] - box[0]) * Z], order=1, mode='nearest') / Z
def ankles(d, root): return {nm: np.asarray(d['P'][j]) / K + (0 if d['P'][j][2] < -20 else np.array(root) / K) for nm, j in (('left', 28), ('right', 52), ('hip left', 26), ('hip right', 50))}
def ankle(p, i): m = 1 if i == 0 else -1; G, at = stood(p, i); return G, G @ (S.REST[28 if i == 0 else 52] / K - [0, .8712, 0] - X0 * [m, 1, 1]) + at
def fit(a):
    v, an, f = a; q, T = coarse(); al = np.array(PT[v]['left'] + PT[v]['right']); box = [int(al[:, 0].min()) - 60, int(al[:, 1].min()) - 50, int(np.ptp(al[:, 0])) + 120, int(np.ptp(al[:, 1])) + 100]; dn = DOWN.get(v, 0.); sg = .10 if v in DOWN else .03
    def res(p, full=False):
        o = []; k = []; px = lambda q: np.array([f * q[0] / -q[2], -f * q[1] / -q[2]])
        for i, (nm, m) in enumerate((('left', 1), ('right', -1))): R, at = stood(p, i); k.append((px(ankle(p, i)[1]) - px(an[nm])) / ([25., 25.] if v == 'f' else [2.5, 15.])); o.append(far((q * [m, 1, 1]) @ R.T + at, T, f, box, np.array(PT[v][nm])))
        return o if full else np.concatenate(o + [np.array([(p[0] - dn) / sg, p[1] / .010, *((np.linalg.norm(ankle(p, i)[1] - an['hip ' + n]) - np.linalg.norm(an[n] - an['hip ' + n])) / .0025 for i, n in enumerate(('left', 'right')))])] + k)   # (and her ankles near where her legs end, in f less so, where one leg hides the other; her legs as straight as they are)
    st = np.array([.01, .01, .001, .001, .004, .015, .001, .004, .015]); I = np.eye(9); J = lambda p: np.stack([(res(p + I[i] * s) - res(p - I[i] * s)) / (2 * s) for i, s in enumerate(st)], 1); best = None
    for dy, up_ in [(a, b) for a in ((-.2, 0, .2) if v in 'af' else (0,)) for b in ((25, 90) if v in DOWN else (25,))]:   # (from more than one start: it can stop short)
        y = YAW[v] + dy; u = tilt(dn, 0)[:, 1]; z0 = (an['left'][2] + an['right'][2]) / 2 + .06 * np.cos(y); s = [dn, 0, np.array([0, (al[:, 1].max() - up_ - 1000) / f * z0, z0]) @ u - .02, an['left'][0] + .06 * np.sin(y), an['left'][2] + .06 * np.cos(y), y + .2, an['right'][0] + .06 * np.sin(y), an['right'][2] + .06 * np.cos(y), y - .2]; r = least_squares(res, s, x_scale=[.03, .02, .01, .01, .03, .05, .01, .03, .05], loss='soft_l1', f_scale=2., jac=J, max_nfev=40)
        if best is None or r.cost < best.cost: best = r
    return v, best.x, res(best.x, True)
if __name__ == '__main__':
    t0 = time.time(); vs = sys.argv[1].split(',') if len(sys.argv) > 1 else list(PT); poses = json.load(open(W + 'poses_raw.json')); D = P.dump(','.join('st:' + v for v in vs), W + 'feet_poses.json', 'poses_raw.json'); an = {v: ankles(D['st:' + v], poses[v]['root']) for v in vs}; out = json.load(open(W + 'feet.json')) if os.path.exists(W + 'feet.json') and len(sys.argv) > 1 else {}
    with Pool(4) as pool: R = pool.map(fit, [(v, an[v], poses[v]['f']) for v in vs], 1)
    for v, p, o in R:
        w = {}
        for i, nm in enumerate(('left', 'right')): G, w[nm] = ankle(p, i); out.setdefault(v, {})[nm] = dict(R=G.tolist(), at=w[nm].tolist())
        out[v]['up'] = tilt(p[0], p[1])[:, 1].tolist(); f = poses[v]['f']; px = lambda q: np.array([750 + f * q[0] / -q[2], 1000 - f * q[1] / -q[2]]); print(v, 'looks down %.1f, the shoes point out %.0f and %.0f, off the outlines by %.1f and %.1f dots' % (np.degrees(p[0]), np.degrees(p[5] - YAW[v]), -np.degrees(p[8] - YAW[v]), np.abs(o[0]).mean(), np.abs(o[1]).mean()), '| ankles from where the legs have them (dots)', *(np.round(px(w[n]) - px(an[v][n])).astype(int).tolist() for n in ('left', 'right')))
    json.dump(out, open(W + 'feet.json', 'w')); print('%.0f s' % (time.time() - t0))
