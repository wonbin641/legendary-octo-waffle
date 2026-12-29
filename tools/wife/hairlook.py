"""The locks of locks.py drawn strand by strand over the pictures, to see how near they come. python hairlook.py [views] -> out/hair_look.jpg"""
import sys, numpy as np, numba as nb, cv2, colour as C, base as B, locks as LK, ras as R
from place import *
def strands(z, n, K=26, seed=3, pic_=True):
    """n strands of each lock (as the game makes them): points (S, K, 3), tangents, normals, the lock of each, the share of the way"""
    rg = np.random.default_rng(seed); P, Nn, w, h = z['pic_p' if pic_ else 'p'], z['n'], z['w'], z['h']; M = len(P); keep = np.maximum(np.round(n * z['count']).astype(int), 1); l = np.repeat(np.arange(M), keep); S = len(l); r = np.sqrt(rg.random(S)); a = rg.random(S) * 2 * np.pi; u, v = r * np.cos(a), r * np.sin(a); kd = z['kind'][l]; e = 1 - np.where(kd == 0, .0, np.where(kd == 4, .3, np.where(kd == 2, .07, .20))) * rg.random(S) ** 1.6; t = np.linspace(0, 1, K)[None] * e[:, None]
    x = t * (P.shape[1] - 1); i = np.clip(x.astype(int), 0, P.shape[1] - 2); f = (x - i)[..., None]; g = lambda A, k: A[l[:, None], np.clip(i + k, 0, P.shape[1] - 1)]
    def cr(A): p0, p1, p2, p3 = g(A, -1), g(A, 0), g(A, 1), g(A, 2); p0 = np.where((i == 0)[..., None], 2 * p1 - p2, p0); p3 = np.where((i == P.shape[1] - 2)[..., None], 2 * p2 - p1, p3); return .5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f ** 2 + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)
    q = cr(P); nn = LK.unit(g(Nn, 0) * (1 - f) + g(Nn, 1) * f); T = LK.unit(np.gradient(q, axis=1)); ac = LK.unit(np.cross(T, nn)); W_ = (g(w[..., None], 0) * (1 - f) + g(w[..., None], 1) * f); H_ = (g(h[..., None], 0) * (1 - f) + g(h[..., None], 1) * f); wv = z['wave'][l][:, None, None] * .0005; ph = rg.random((S, 2)) * 6.283; s1 = np.sin(t * 7 + ph[:, :1])[..., None] * wv * np.sin(np.pi * np.minimum(t * 1.3, 1))[..., None]; s2 = np.sin(t * 5 + ph[:, 1:])[..., None] * wv
    q = q + ac * (u[:, None, None] * W_ + s1) + nn * (v[:, None, None] * H_ + s2 * .5); N_ = LK.unit(nn * (.75 + .35 * v[:, None, None]) + ac * u[:, None, None] * .75); return q, LK.unit(np.gradient(q, axis=1)), N_, l, t, rg.random(S)
@nb.njit(cache=True)
def lines(p, z, c, wd, img, zb):
    H, W_ = zb.shape
    for s in range(p.shape[0]):
        for k in range(p.shape[1] - 1):
            x0, y0, x1, y1 = p[s, k, 0], p[s, k, 1], p[s, k + 1, 0], p[s, k + 1, 1]; dx, dy = x1 - x0, y1 - y0; n = int(max(abs(dx), abs(dy))) + 1; w = wd[s, k]
            for i in range(n):
                t = i / n; x = x0 + dx * t; y = y0 + dy * t; zz = z[s, k] * (1 - t) + z[s, k + 1] * t; steep = abs(dy) > abs(dx); m = max(int(w + .5), 1)
                for j in range(m):
                    o = j - (m - 1) / 2.; xi = int(x + (o if steep else 0) + .5); yi = int(y + (0 if steep else o) + .5)
                    if 0 <= xi < W_ and 0 <= yi < H and zz < zb[yi, xi]:
                        zb[yi, xi] = zz
                        for b in range(3): img[yi, xi, b] = c[s, k, b] * (1 - t) + c[s, k + 1, b] * t
def shade(q, T, N_, l, t, rn, z, cam, kind):
    """a plain likeness of the light in the pictures: from the front and above, soft"""
    G, S, f = cam; V = LK.unit(-(q @ G.T + S)); Tn, Nc = T @ G.T, N_ @ G.T; out = np.zeros(q.shape); tone = z['tone'][l][:, None]
    for d, a in (((-.35, .75, .85), 1.), ((.8, .5, .45), .35), ((0., .9, -.5), .5)):
        Ld = np.array(d) / np.linalg.norm(d); nl = np.clip(Nc @ Ld, 0, 1); wr = np.clip((Nc @ Ld + .35) / 1.35, 0, 1); H_ = LK.unit(V + Ld); th = (Tn * H_).sum(-1); s1 = np.sqrt(np.clip(1 - (th + .10) ** 2, 0, 1)) ** 90; s2 = np.sqrt(np.clip(1 - (th - .16) ** 2, 0, 1)) ** 22; out += a * (wr[..., None] * np.array([.020, .017, .016]) + (s1 * nl)[..., None] * np.array([.16, .16, .165]) + (s2 * wr)[..., None] * np.array([.070, .060, .054]))
    return out * np.exp(tone * .30 + (rn[:, None] - .5) * .7)[..., None]
def draw(v, z, n=40, box=None, k=2):
    cam = LK.CAM[v]; X, P, F, U, Q, Wm = C.load(2); G, S, f = cam; h = np.asarray(Wm.todense())[:, B.JI['head']]; im = pic(v)[:, :, :3]; Hh, Ww = im.shape[:2]; x0, y0, x1, y1 = box or (560, 80, 1000, 720)
    q = P @ G.T + S; px = np.c_[LK.proj(v, P), -q[:, 2]]; T3 = B.tri(F); T3 = T3[(h[T3] > .02).all(1)]; W2, H2 = (x1 - x0) * k, (y1 - y0) * k; sc = np.c_[(px[:, 0] - x0) * k, (px[:, 1] - y0) * k, px[:, 2]]; tid, zb, bc = R.raster(sc, T3, W2, H2); zb = np.where(tid >= 0, zb, 1e9).astype(np.float64); Nn = B.normals(P, T3) @ G.T; img = np.zeros((H2, W2, 3)); m = tid >= 0; nn = (Nn[T3[tid[m]]] * np.c_[bc[m], 1 - bc[m].sum(1)][:, :, None]).sum(1); img[m] = np.array([.80, .60, .50]) * (.35 + .5 * np.clip(nn @ LK.unit(np.array([[-.3, .5, .8]]))[0], 0, 1))[:, None]; img[~m] = .82
    q, T, N_, l, t, rn = strands(z, n); c = shade(q, T, N_, l, t, rn, z, cam, z['kind']); pq = LK.proj(v, q); zz = -(q @ G.T + S)[..., 2]; pq = np.stack([(pq[..., 0] - x0) * k, (pq[..., 1] - y0) * k], -1); wd = np.full(zz.shape, 1.4 * k / 2); lines(pq, zz, c, wd, img, zb); o = (np.clip(img, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8); src = cv2.resize(im[y0:y1, x0:x1], (W2, H2), interpolation=cv2.INTER_CUBIC); return np.hstack([src, o[:, :, ::-1]])
if __name__ == '__main__':
    z = dict(np.load(W + 'locks.npz')); vs = sys.argv[1] if len(sys.argv) > 1 else 'gf'; BX = dict(g=(590, 90, 900, 470), f=(600, 90, 990, 710), h=(610, 90, 890, 710), a=(590, 90, 900, 470), c=(560, 60, 960, 600)); r = [draw(v, z, box=BX[v]) for v in vs]; Hm = max(a.shape[0] for a in r); cv2.imwrite(O + 'hair_look.jpg', np.hstack([np.vstack([a, np.zeros((Hm - a.shape[0], a.shape[1], 3), np.uint8)]) for a in r]), [1, 88]); print([a.shape for a in r])
