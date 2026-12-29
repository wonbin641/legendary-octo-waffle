"""The suit's cloth spans what is hollow: where its surface bends inward more sharply than taut cloth would (under the bust, down the middle of her back below the waist) it is
   filled from outside until no hollow is tighter than a hand's breadth. Out: w/sewn.npz (from w/sewn0.npz, the seamstress's own, kept), w/drape.npz (how far each point was carried out)"""
import os, shutil, numpy as np, base as B, trimesh
from trimesh.ray.ray_pyembree import RayMeshIntersector as RI
from scipy.ndimage import gaussian_filter as GF, map_coordinates as MC
from place import *
ss = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1)); H = .001
def field(V, T, side, box, c0, mask, it=6000):
    """heights on a grid of millimetres seen from in front (side +1) or behind (-1) -> how far to carry each place outward"""
    x = np.arange(box[0], box[1], H); y = np.arange(box[2], box[3], H); gx, gy = np.meshgrid(x, y); o = np.stack([gx.ravel(), gy.ravel(), np.full(gx.size, side * 1.)], 1); d = np.tile([0, 0, -side * 1.], (len(o), 1)); m = trimesh.Trimesh(V, T, process=False); r = RI(m); loc, ir, _ = r.intersects_location(o, d, multiple_hits=False); z = np.full(gx.size, np.nan); z[ir] = loc[:, 2] * side; z = z.reshape(gx.shape); ok = np.isfinite(z); z0 = np.where(ok, z, np.nanmin(z)); M = mask(gx, gy) * GF(ok.astype(float), 6) ** 4; zs = GF(z0, 1.5); u = zs.copy()
    for k in range(it): l = np.zeros_like(u); l[1:-1, 1:-1] = (u[2:, 1:-1] + u[:-2, 1:-1] + u[1:-1, 2:] + u[1:-1, :-2] - 4 * u[1:-1, 1:-1]) / H ** 2; u = u + .22 * H ** 2 * np.clip(l - c0, 0, None) * M
    l0 = lambda q: (lambda a: a[M > .5])((np.roll(q, 1, 0) + np.roll(q, -1, 0) + np.roll(q, 1, 1) + np.roll(q, -1, 1) - 4 * q) / H ** 2); h = GF(u - zs, 2.); print('side', side, 'tightest hollow (1/m)', np.percentile(l0(GF(z0, 3)), [99, 99.9]).round(1), '->', np.percentile(l0(GF(z0 + h, 3)), [99, 99.9]).round(1), 'filled most %.1f mm' % (h.max() * 1e3)); return x, y, h
def soft(V, N, z):
    """over her front the light falls on it as on one broad shape: the leans there made even over two fingers' breadth"""
    from scipy.spatial import cKDTree as KD
    N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); w = ss(.140, .175, V[:, 1]) * ss(.360, .325, V[:, 1]) * ss(.15, .40, N[:, 2]) * ss(12, 26, z['hem']) * (V[:, 2] > 0); g = np.flatnonzero(w > 0); src = np.flatnonzero((z['kind'] == 0) & (V[:, 2] > 0) & (N[:, 2] > 0) & (V[:, 1] > .08) & (V[:, 1] < .42)); t = KD(V[src]); o = N.copy(); r = .021
    for a in range(0, len(g), 4000):
        i = g[a:a + 4000]; d, j = t.query(V[i], k=900, distance_upper_bound=r); k = np.where(np.isfinite(d), np.exp(-(d / .009) ** 2), 0); j = np.minimum(j, len(src) - 1); m = (N[src][j] * k[..., None]).sum(1); m /= np.linalg.norm(m, axis=1, keepdims=True); q = N[i] * (1 - w[i, None]) + m * w[i, None]; o[i] = q / np.linalg.norm(q, axis=1, keepdims=True)
    print('leans made even at', len(g), 'points, turned most %.0f degrees' % np.degrees(np.arccos(np.clip((o * N).sum(1), -1, 1)).max())); return o
def pressed(V, z):
    """the bound edges about neck and arms lie on her: a millimetre and more nearer the skin than the open cloth, their rims in it"""
    from scipy.spatial import cKDTree as KD
    b = np.load(W + 'flex/w/in.npz'); X, F = b['X'].astype(float), b['F']; Nx = B.normals(X, B.tri(F)); g = np.flatnonzero((z['hem'] < 13) & (V[:, 1] > .10)); d, j = KD(X).query(V[g], k=12); w = np.exp(-(d / .006) ** 2) + 1e-9; n = (Nx[j] * w[..., None]).sum(1); n /= np.linalg.norm(n, axis=1, keepdims=True); V = V.copy(); V[g] -= n * (.0013 * ss(13, 4, z['hem'][g]))[:, None]; return V
if __name__ == '__main__':
    if not os.path.exists(W + 'sewn0.npz'): shutil.copy(W + 'sewn.npz', W + 'sewn0.npz')
    z = dict(np.load(W + 'sewn0.npz')); V, N, T = z['V'].astype(float), z['N'].astype(float), z['T']; h = np.zeros(len(V)); body = z['kind'] == 0; T0 = T[body[T].all(1)] if body.sum() > 100 else T
    for side, box, c0, mask in ((1, (-.17, .17, .13, .36), 7., lambda x, y: ss(.135, .175, y) * ss(.335, .300, y) * ss(.118, .092, np.abs(x))), (-1, (-.13, .13, -.20, .16), 16., lambda x, y: ss(-.170, -.120, y) * ss(.130, .080, y) * ss(.085, .055, np.abs(x)))):
        x, y, f = field(V, T0, side, box, c0, mask); q = MC(f, [(V[:, 1] - y[0]) / H, (V[:, 0] - x[0]) / H], order=1, mode='constant', cval=0.); h = np.maximum(h, 0); a = q * ss(.15, .45, N[:, 2] * side) * (V[:, 2] * side > -.05); V[:, 2] += side * a; h = np.maximum(h, a)
    # the leans go with it: how the surface turned, laid on the seamstress's own
    V0 = z['V'].astype(float); n0, n1 = B.normals(V0, T), B.normals(V, T); u = lambda a: a / np.maximum(np.linalg.norm(a, axis=1, keepdims=True), 1e-9); k = h > 2e-5; near = np.zeros(len(V), bool); near[np.unique(T[k[T].any(1)])] = True; N2 = N.copy(); N2[near] = u(N[near] + u(n1)[near] - u(n0)[near]); N2 = soft(V, N2, z); V = pressed(V, z)
    z['V'] = V.astype(z['V'].dtype); z['N'] = N2.astype(z['N'].dtype); np.savez(W + 'sewn.npz', **z); np.savez(W + 'drape.npz', h=h.astype(np.float32)); print('carried out', k.sum(), 'points of', len(V), 'most %.1f mm' % (h.max() * 1e3))
