"""The skin the game wears: the carved giant drawn over with a cloth that does not go into the holes between the ropes (they are
   painted and shaded in), then made of as few triangles as it is worth; how much each point goes with each bone.
   hull() -> points, triangles;  low() -> dict(V, N, F, W);  simp: meshoptimizer's own"""
import numpy as np, ctypes as C, time, sys, os, pickle, clay, form, sinew, sculpt, look
from meshoptimizer._loader import lib as LIB
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix, diags
from place import WK
FP, UP = C.POINTER(C.c_float), C.POINTER(C.c_uint); LIB.meshopt_simplifyWithAttributes.restype = C.c_size_t; LIB.meshopt_simplifyWithAttributes.argtypes = [UP, UP, C.c_size_t, FP, C.c_size_t, C.c_size_t, FP, C.c_size_t, FP, C.c_size_t, C.POINTER(C.c_ubyte), C.c_size_t, C.c_float, C.c_uint, FP]
WANT = 96000
def simp(V, F, at, aw, n, lock=None, opt=0, err=.2):
    """n triangles at most of the mesh, minding what each point carries (at, by the weights aw) -> (triangles, how far off, metres)"""
    fp = lambda a: a.ctypes.data_as(FP); up = lambda a: a.ctypes.data_as(UP); I = np.ascontiguousarray(F, np.uint32).ravel().copy(); d = np.zeros(len(I), np.uint32); V = np.ascontiguousarray(V, np.float32).copy(); at = np.ascontiguousarray(at, np.float32).copy(); aw = np.ascontiguousarray(aw, np.float32).copy(); e = C.c_float(0); lk = None if lock is None else np.ascontiguousarray(lock, np.uint8).copy()
    k = LIB.meshopt_simplifyWithAttributes(up(d), up(I), len(I), fp(V), len(V), 12, fp(at), 4 * at.shape[1], fp(aw), at.shape[1], None if lk is None else lk.ctypes.data_as(C.POINTER(C.c_ubyte)), int(n) * 3, err, int(opt), C.byref(e)); return d[:k].reshape(-1, 3).astype(int), float(e.value) * float(np.ptp(V, axis=0).max())
def tidy(V, F, *more):
    u, i = np.unique(F, return_inverse=True); return (V[u], i.reshape(-1, 3)) + tuple(m[u] for m in more)
def ring(F, n):
    """the mesh's neighbours, evened: a matrix that takes each point to the mean of those round it"""
    i = np.r_[F[:, 0], F[:, 1], F[:, 2]]; j = np.r_[F[:, 1], F[:, 2], F[:, 0]]; A = coo_matrix((np.ones(len(i) * 2, np.float32), (np.r_[i, j], np.r_[j, i])), shape=(n, n)).tocsr(); A.data[:] = 1; return diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
FACE = form.HC + [0, -.78, .62]
def swell(V):
    """his face and hands made greater than they are: what is measured on this gives them more triangles and more of the picture"""
    V = np.asarray(V, float); d = V - FACE; r = np.linalg.norm(d, axis=1); g = np.interp(r, np.linspace(0, 3, 61), np.r_[0, np.cumsum(1 + .95 * sinew.smooth(1.7, .75, np.linspace(.025, 2.975, 60))) * .05]); o = FACE + d * (g / np.maximum(r, 1e-9))[:, None]; J = form.joints()
    for S in 'LR': c = J['hand' + S] * .3 + J['f3b' + S] * .7; d = V - c; r = np.linalg.norm(d, axis=1); g = np.interp(r, np.linspace(0, 2, 41), np.r_[0, np.cumsum(1 + .35 * sinew.smooth(1.5, .9, np.linspace(.025, 1.975, 40))) * .05]); k = r < 2; o[k] = c + d[k] * (g / np.maximum(r, 1e-9))[k, None]
    return o
def hull(S, h=.026, r=.036):
    g = S.carve(h, bare=True, dense=True); D = g.a; box = ndi.find_objects((D < r).astype(np.int8))[0]; box = tuple(slice(max(0, b.start - 4), b.stop + 4) for b in box); D = D[box]; o = g.o + np.array([box[2].start, box[1].start, box[0].start]) * h
    shut = r - ndi.distance_transform_edt(D < r).astype(np.float32) * h; shut = ndi.gaussian_filter(shut, .8); D = np.minimum(np.clip(D, -.2, .2), np.clip(shut, -.2, .2) + .35 * h); D = ndi.gaussian_filter(D, .55)
    lab, n = ndi.label(D >= 0); out = lab == lab[0, 0, 0]; D[(D >= 0) & ~out] = -.01          # (no bubbles inside)
    from skimage.measure import marching_cubes
    V, F, *_ = marching_cubes(D, 0, spacing=(h,) * 3); V = V[:, ::-1] + o; F = F[:, ::-1]
    from scipy.sparse.csgraph import connected_components
    i = np.r_[F[:, 0], F[:, 1]]; j = np.r_[F[:, 1], F[:, 2]]; _, lab = connected_components(coo_matrix((np.ones(len(i), np.int8), (i, j)), shape=(len(V),) * 2), directed=False); F = F[lab[F[:, 0]] == np.bincount(lab).argmax()]; return tidy(V, F)
def jawed(P):
    """how much a point of his head goes with the jaw: by how near it is to what is the jaw's and what is not"""
    q = P - form.HC
    # below the line between the two gums, in front of the hinge
    ang = np.degrees(np.arctan2(-(q[:, 1] - form.HINGE[1]), q[:, 2] - form.HINGE[2]))          # from the hinge: 0 straight ahead, 90 straight down
    up_, lo_ = 22., 22. + form.GAPE * .62; k = sinew.smooth(up_ + 2, lo_ + 2, ang) * sinew.smooth(112, 78, ang); far = np.hypot(q[:, 1] - form.HINGE[1], q[:, 2] - form.HINGE[2]); return k * sinew.smooth(.02, .22, far) * sinew.smooth(.66, .52, np.abs(q[:, 0])) * sinew.smooth(-.10, .10, q[:, 2]) * sinew.smooth(-1.98, -1.84, q[:, 1])
def weigh(V, F, S):
    """bones: his own body's where the point grows from, evened out; whoever is grown on goes with one place"""
    w = sinew.owner(V, 8); ix = form.ID; A = ring(F, len(V))
    # his neck and head: along the line from the neck's root to the skull's
    J = form.joints(); a, b = J['neck'], J['head']; d = b - a; t = ((V - a) @ d) / (d @ d); near = sinew.smooth(1.75, 1.15, np.linalg.norm(V - (a + b) / 2 - [0, .3, .3], axis=1)) ; hd = sinew.smooth(.35, 1.25, t) * sinew.smooth(-.55, .35, V[:, 2] - .15 * (V[:, 1] - 10)); hd = np.maximum(hd, sinew.smooth(1.30, 1.02, np.linalg.norm((V - form.HC - [0, -.3, 0]) * [1, .82, 1], axis=1))) * (V[:, 2] > -.3); nk = sinew.smooth(-.55, .45, t) * near * (1 - hd)
    own = 1 - np.clip(hd + nk, 0, 1); rest = w.copy(); 
    for n in ('head', 'jaw'): rest[:, ix['hump']] += rest[:, ix[n]]; rest[:, ix[n]] = 0
    w = rest * own[:, None]; w[:, ix['neck']] += nk; w[:, ix['head']] += hd
    for _ in range(14): w = A @ w * .7 + w * .3
    j = jawed(V) * sinew.smooth(.5, .9, w[:, ix['head']] + w[:, ix['neck']]); 
    for _ in range(2): j = .5 * j + .5 * (A @ j)
    take = w * j[:, None]; w = w - take; w[:, ix['jaw']] += take.sum(1); return w / w.sum(1, keepdims=True)
def main():
    t = time.time(); S = sculpt.Stuff(); V, F = hull(S); print('hull', len(V), len(F), '%.0f s' % (time.time() - t)); np.savez(WK + 'hull.npz', V=V.astype(np.float32), F=F.astype(np.int32)); N = look.normals(V, F)
    # his face, hands and feet are worth more than his calves
    f, e = simp(swell(V), F, N, np.full(3, .035), WANT); V, F, N = tidy(V, f, N); print('low', len(V), len(F), '%.1f cm off' % (e * 100), '%.0f s' % (time.time() - t)); N = look.normals(V, F); W = weigh(V, F, S); np.savez(WK + 'low.npz', V=V.astype(np.float32), F=F.astype(np.int32), N=N.astype(np.float32), W=W.astype(np.float32)); print('%.0f s' % (time.time() - t))
if __name__ == '__main__':
    main(); import look as L
    if len(sys.argv) > 1: sys.exit()
    from place import O
    z = np.load(WK + 'low.npz'); V, F, W = z['V'], z['F'], z['W']; rng = np.random.default_rng(3); c = rng.uniform(.15, .95, (form.NB, 3)); col = W @ c; s = L.Scene(V, F, C=col); g = L.Scene(V, F); at = (0, 5.9, 0); a = L.shoot(s, 0, 0, at, 13, 1000, 900, ao=4); L.save(O + 'low.jpg', a, L.shoot(g, 0, 0, at, 13, 1000, 900, ao=4)); L.save(O + 'low_h.jpg', L.shoot(s, 40, 0, form.HC + [0, -.6, 0], 4, 900, 900, ao=4), L.shoot(g, 20, 0, form.HC + [0, -.6, 0], 4, 900, 900, ao=6))
