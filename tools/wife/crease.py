"""How shut in each place of her lips and nostrils is, finely (rays of a few millimetres), and whether it is seen from before her: laid out in the
   head's picture. The shader's own shade is told at the net's points, too far apart for the line where the lips meet. -> w/crease.npz"""
import numpy as np, base as B, lash as LA, looks as LO, ras as R, facelook as FL, pack as PK, colour as C
from place import *
AREA = dict(mouth=(1380, 1700, 1800, 2290), nose=(1240, 1400, 1840, 2250), eyeA=(950, 1310, 1560, 2000), eyeB=(950, 1310, 2088, 2528))   # (rows, columns)
def bake(TW=C.TW, TH=C.TH):
    P = FL.parts() if hasattr(FL, 'parts') else FL.rest(); X, T, uv, mo = P['X'], P['T'], P['uv'], P['mo']; N = B.normals(X, T); sh = PK.Shade(X, T); keep = ~mo; f = T[keep]; c = uv[keep].reshape(-1, 2) * [TW, TH] - .5; o = {}
    for k, (y0, y1, x0, x1) in AREA.items():
        q = c - [x0, y0]; inside = ((q.reshape(-1, 3, 2) > -40) & (q.reshape(-1, 3, 2) < [x1 - x0 + 40, y1 - y0 + 40])).all((1, 2)); g = np.flatnonzero(inside); tr = np.arange(len(c)).reshape(-1, 3)[g]; tid, _, bc = R.raster(np.c_[q, np.ones(len(q))], tr, x1 - x0, y1 - y0); m = tid >= 0; t = f[g[tid[m]]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; p = (X[t] * b[..., None]).sum(1); n = B.unit((N[t] * b[..., None]).sum(1))
        a = np.ones(m.shape, np.float32); a[m] = sh(p, n, rays=72, far=.0060 if k == 'mouth' else .012, lift=.00006); s = np.zeros(len(p)); rg = np.random.default_rng(2); rays = 40
        for i in range(rays): an, r = i * 2.39996, np.sqrt((i + .5) / rays) * .42; d = np.tile([np.cos(an) * r, np.sin(an) * r + .05, 1.], (len(p), 1)); d /= np.linalg.norm(d, axis=1)[:, None]; h = sh.sc.run((p + n * .00008).astype(np.float32), d.astype(np.float32), query='DISTANCE'); s += h > .08
        v = np.ones(m.shape, np.float32); v[m] = s / rays; o[k + '_ao'], o[k + '_seen'], o[k + '_m'] = a, v, m; pp = np.zeros(m.shape + (3,), np.float32); pp[m] = p; o[k + '_p'] = pp; print(k, m.shape, 'texels', m.sum(), 'shut in more than half: %.1f %%' % (100 * (a[m] < .5).mean()), 'mm a texel %.2f' % (1e3 * np.median(np.linalg.norm(np.diff(pp, axis=1), axis=2)[m[:, 1:] & m[:, :-1]])))
    # how far from the front edge of the upper and the lower lid (mm)
    from scipy.spatial import cKDTree; import whole as WH; PL = WH.matrix(2)[1].tocsr(); z = np.load(W + 'head4.npz')
    for k in ('eyeA', 'eyeB'):
        p, m = o[k + '_p'], o[k + '_m']; side = 1 if p[m][:, 0].mean() > 0 else -1; o[k + '_side'] = side
        for up in (True, False):
            _, E_ = LA.edge(X, PL, LO.MF, side, z['eye'] * [side, 1, 1], up); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(E_, axis=0), axis=1))]; t = np.linspace(0, 1, 600); Q = np.stack([np.interp(t, L / L[-1], E_[:, i]) for i in range(3)], 1); d, i = cKDTree(Q).query(p[m]); a = np.full(m.shape, 99., np.float32); a[m] = d * 1e3; b = np.zeros(m.shape, np.float32); b[m] = t[i]; o[k + '_' + 'lu'[up]], o[k + '_t' + 'lu'[up]] = a, b
    # how far from where her lips shut (mm)
    import loops as LP; ring = np.zeros(PL.shape[1]); ring[LP.both(7264, 7265)[0]] = 1; on = PL @ ring > .999; E_ = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0); E_ = E_[(E_ < len(on)).all(1)]; E_ = E_[on[E_].all(1)]; Q = np.concatenate([X[E_[:, 0]] * (1 - t) + X[E_[:, 1]] * t for t in np.linspace(0, 1, 6)]); p, m = o['mouth_p'], o['mouth_m']; a = np.full(m.shape, 99., np.float32); a[m] = cKDTree(Q).query(p[m])[0] * 1e3; o['mouth_dl'] = a; print('the line of her lips: points', on.sum(), 'texels within a millimetre', (a < 1).sum())
    np.savez(W + 'crease.npz', **o); return o
if __name__ == '__main__':
    import cv2, time; t = time.time(); o = bake(); c = cv2.imread(W + 'head_col.png'); r = []
    for k, (y0, y1, x0, x1) in AREA.items(): g = lambda q: cv2.cvtColor((q * 255).astype(np.uint8), cv2.COLOR_GRAY2BGR); r.append(np.hstack([c[y0:y1, x0:x1], g(o[k + '_ao']), g(o[k + '_seen'])]))
    w = max(a.shape[1] for a in r); cv2.imwrite(O + 'crease.jpg', np.vstack([np.pad(a, ((0, 0), (0, w - a.shape[1]), (0, 0))) for a in r]), [1, 90]); print('%.0f s' % (time.time() - t))
