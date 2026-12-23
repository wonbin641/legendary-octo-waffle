"""His briefs: where the four pictures show their border on his skin, laid on the fitted man and drawn smooth: the waist as a
   height all round him, each leg's hem as a height all round the thigh. From these how far a point lies inside the cloth from
   each border (metres), for the band, the hems, the seams and the stitches. -> w/cloth.pkl"""
import numpy as np, cv2, pickle, sys
import align as AL, fit as T, ras as R, dense as DN, comp as CP
from place import W, O, REF
def lifted(L, st):
    o = []
    for k, v in enumerate(T.VW):
        b = (cv2.imread(W + 'briefs%d.png' % v, 0) > 127).astype(np.uint8); fig = T.MASK[v] > 0; Y, M, cam = CP.posed(k, L, st); Ft = R.tri(L['F']); q = cam(Y); tid, zb, bc = R.raster(q, Ft, 1500, 2000); zz = np.where(zb > 1e8, 9., zb).astype(np.float32); jump = (cv2.dilate(zz, np.ones((5, 5))) - cv2.erode(zz, np.ones((5, 5)))) > .03; far = cv2.distanceTransform((~jump).astype(np.uint8), cv2.DIST_L2, 5)
        cs, _ = cv2.findContours(b, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE); dist = cv2.distanceTransform(b, cv2.DIST_L2, 5) - cv2.distanceTransform(1 - b, cv2.DIST_L2, 5); dist = cv2.GaussianBlur(dist, (0, 0), 3); gx, gy = cv2.Sobel(dist, cv2.CV_32F, 1, 0) / 8, cv2.Sobel(dist, cv2.CV_32F, 0, 1) / 8
        for c in cs:
            if len(c) < 200: continue
            for x, y in c[:, 0][::2]:
                n = np.array([gx[y, x], gy[y, x]]); n = n / max(np.linalg.norm(n), 1e-6); a = (np.array([x, y]) - n * 9).astype(int)
                if not (5 < x < 1494 and 5 < y < 1994) or tid[y, x] < 0 or far[y, x] < 9 or not fig[a[1].clip(0, 1999), a[0].clip(0, 1499)]: continue
                f = Ft[tid[y, x]]
                if L['W'][f][:, ARM].sum(1).max() > .3: continue
                u = np.r_[bc[y, x], 1 - bc[y, x].sum()]; p = u @ L['P0'][f]; N = R_N[f].T @ u; vw = (cam.eye - u @ Y[f]); vw /= np.linalg.norm(vw); Nk = u @ NK[k][f]; o.append(np.r_[p, 1.0 if n[1] > 0 else -1.0, v, max(0., (Nk @ vw))])
    return np.array(o)
def four(a, n): return np.stack([np.ones_like(a)] + [f(a * i) for i in range(1, n + 1) for f in (np.cos, np.sin)], 1)
def fourc(a, n): return np.stack([np.cos(a * i) for i in range(n + 1)], 1)
def robust(B, y, w, reg):
    ww = w.copy()
    for _ in range(12): x = np.linalg.solve(B.T @ (B * ww[:, None]) + np.diag(reg) * w.sum(), B.T @ (y * ww)); r = np.abs(B @ x - y); ww = w / (1 + (r / .008) ** 2)
    return x, r
ARM = [i for i, n in enumerate(T.JN) if n[:2] in ('ha', 'fa', 'ua') or (n[0] == 'f' and n[1] in '12345')]
class Cut:
    """the cut of the briefs, in his own pose"""
    def __init__(s, L, pts):
        J = T.JI; s.zc = L['T'][J['hips']][2] + .02; s.hip = L['T'][J['th.L']].copy(); a = L['T'][J['sh.L']] - s.hip; s.ax = -a / np.linalg.norm(a); s.ex = np.cross(s.ax, [0, 0, 1.]); s.ex /= np.linalg.norm(s.ex); s.ex *= np.sign(s.ex[0]); s.ez = np.cross(s.ex, s.ax); s.ez *= np.sign(s.ez[2])
        p = pts.copy(); p[:, 0] = np.abs(p[:, 0]); up = p[:, 3] > 0; ph = np.degrees(np.arctan2(p[:, 0], p[:, 2] - s.zc)); v = p[:, 4]; w = p[up & (p[:, 1] > .88) & (((v == 1) & (ph < 42)) | (v == 4) | ((v == 3) & (ph > 100)))]; b = fourc(np.arctan2(w[:, 0], w[:, 2] - s.zc), 5); s.wc, r = robust(b, w[:, 1], w[:, 5] + .05, [0] + [1e-4 * i ** 2 for i in range(1, 6)]); print('waist', len(w), 'points, off by', np.round(np.percentile(r, [50, 80, 95]) * 1e3, 1), 'mm')
        ps = np.degrees(s.leg(p[:, :3])[0]); g = p[(~up) & (p[:, 1] < 1.0) & (((v == 1) & (ps < 12) & (ps > -100)) | ((v == 4) & (ps > 15) & (ps < 100)) | ((v == 3) & ((ps > 95) | (ps < -95))))]; C = L['P0'][(np.abs(L['P0'][:, 0]) < .004) & (np.abs(L['P0'][:, 2]) < .09) & (L['P0'][:, 1] < .9)]; low = C[:, 1].min(); print('crotch', low); q = np.array([[.034 + .004 * abs(z) / .05, low - .020 + .10 * z * z / .05 ** 2 * .05, z, -1, 0, 1.] for z in np.linspace(-.045, .045, 60)]); g = np.r_[g, q]; psi, h = s.leg(g[:, :3]); s.lc, r = robust(four(psi, 5), h, g[:, 5] + .05, [0] + [2e-5 * i ** 2 for i in range(1, 6) for _ in (0, 1)]); print('leg', len(g), 'points, off by', np.round(np.percentile(r, [50, 80, 95]) * 1e3, 1), 'mm'); s.raw = (w, g)
    def leg(s, P): d = P - s.hip; return np.arctan2(d @ s.ex, d @ s.ez), d @ s.ax
    def waist(s, P):
        """how far under the waist's line (metres along the skin, about)"""
        a = np.arctan2(np.abs(P[:, 0]), P[:, 2] - s.zc); y = fourc(a, 5) @ s.wc; r = np.maximum(np.hypot(P[:, 0], P[:, 2] - s.zc), .05); dy = np.stack([-i * np.sin(a * i) for i in range(6)], 1) @ s.wc / r; return (y - P[:, 1]) / np.sqrt(1 + dy ** 2)
    def hem(s, P):
        """how far above this side's hem of the leg"""
        Q = np.c_[np.abs(P[:, 0]), P[:, 1:]]; a, h = s.leg(Q); d = Q - s.hip; r = np.maximum(np.hypot(d @ s.ex, d @ s.ez), .03); y = four(a, 5) @ s.lc; dy = np.stack([np.zeros_like(a)] + [f for i in range(1, 6) for f in (-i * np.sin(a * i), i * np.cos(a * i))], 1) @ s.lc / r; return (h - y) / np.sqrt(1 + dy ** 2)
if __name__ == '__main__':
    st = pickle.load(open(W + 'align3.pkl', 'rb')); L = pickle.load(open(W + 'carve2.pkl', 'rb')); R_N = R.normals(L['P0'], R.tri(L['F'])); NK = []
    for k in range(4): Y, M, cam = CP.posed(k, L, st); NK.append(R.normals(Y, R.tri(L['F'])))
    pts = lifted(L, st); c = Cut(L, pts); P = L['P0']; dw, dh = c.waist(P), c.hem(P); near = (P[:, 1] > .70) & (P[:, 1] < 1.1) & (np.abs(P[:, 0]) < .27) & (L['W'][:, [i for i, n in enumerate(T.JN) if n[:2] in ('ha', 'fa', 'ua') or (n[0] == 'f' and n[1] in '12345')]].sum(1) < .2); ins = np.where(near, np.minimum(dw, dh), -1); pickle.dump(dict(cut=c, pts=pts, dw=dw, dh=dh, ins=ins), open(W + 'cloth.pkl', 'wb'))
    import look as LK
    LK.VIEWS.update(bf=((0, .75, 1.5), (0, .92, 0), 3000, 1000, 760), bs=((-1.5, .85, .3), (0, .92, 0), 3000, 1000, 760), bb=((0, .85, -1.5), (0, .9, 0), 3000, 1000, 760), bu=((-.2, .15, .75), (0, .86, 0), 2100, 1000, 760))
    col = np.where(ins[:, None] > 0, [70, 74, 72], [150, 175, 205.]); col = np.where((dw[:, None] > 0) & (dw[:, None] < .038) & (ins[:, None] > 0), [90, 96, 94], col); col = np.where((np.abs(dw[:, None]) < .002) & near[:, None], [40, 40, 240], col); col = np.where((np.abs(dh[:, None]) < .002) & near[:, None] & (dw[:, None] > 0), [40, 200, 40], col); a = []
    for n in ('bf', 'bs', 'bb', 'bu'):
        e, at, f, w, h = LK.VIEWS[n]; cam = R.Cam(e, at, f, w / 2, h / 2); im = LK.pic(L['X'], L['F'], n, vcol=col); q = cam(pts[:, :3]); tid, zb, _ = R.raster(cam(P), R.tri(L['F']), w, h)
        for (x, y, z), t in zip(q, pts):
            if 0 <= x < w and 0 <= y < h and z < zb[int(y), int(x)] + .02: cv2.circle(im, (int(x), int(y)), 2, [(255, 120, 0), (0, 160, 255), (255, 0, 255), (0, 255, 255)][int(t[4]) - 1], -1)
        a.append(im)
    cv2.imwrite(O + 'cloth.jpg', np.vstack([LK.row(a[:2]), LK.row(a[2:])]), [1, 88])
