"""A small z-buffer with a camera of its own: the model drawn as a picture's camera sees it, to lay over the owner's
   pictures, to know what each of them sees of it, and to look at it."""
import numpy as np, numba as nb
@nb.njit(cache=True, fastmath=True)
def _r(P, F, W, H, tid, zb, bc):
    for f in range(F.shape[0]):
        a, b, c = F[f, 0], F[f, 1], F[f, 2]
        if P[a, 2] <= 1e-3 or P[b, 2] <= 1e-3 or P[c, 2] <= 1e-3: continue
        ax, ay = P[a, 0], P[a, 1]; bx, by = P[b, 0], P[b, 1]; cx, cy = P[c, 0], P[c, 1]; az, bz, cz = 1.0 / P[a, 2], 1.0 / P[b, 2], 1.0 / P[c, 2]
        ar = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        if ar == 0.0 or not (ar == ar): continue
        x0 = int(max(0, np.floor(min(ax, bx, cx)))); x1 = int(min(W - 1, np.ceil(max(ax, bx, cx)))); y0 = int(max(0, np.floor(min(ay, by, cy)))); y1 = int(min(H - 1, np.ceil(max(ay, by, cy))))
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                w0 = ((bx - x) * (cy - y) - (by - y) * (cx - x)) / ar; w1 = ((cx - x) * (ay - y) - (cy - y) * (ax - x)) / ar; w2 = 1.0 - w0 - w1
                if w0 < -1e-6 or w1 < -1e-6 or w2 < -1e-6: continue
                iz = w0 * az + w1 * bz + w2 * cz; z = 1.0 / iz
                if z < zb[y, x]: zb[y, x] = z; tid[y, x] = f; bc[y, x, 0] = w0 * az * z; bc[y, x, 1] = w1 * bz * z   # (the corners' shares in space, not on the picture)
def raster(P, F, W, H):
    tid = np.full((H, W), -1, np.int32); zb = np.full((H, W), 1e9, np.float32); bc = np.zeros((H, W, 2), np.float32); _r(P.astype(np.float64), np.ascontiguousarray(F).astype(np.int32), W, H, tid, zb, bc); return tid, zb, bc
class Cam:
    """at `eye` looking at `at` (metres), `f` its lens in pixels, the middle of its picture (cx, cy), rolled by `roll`"""
    def __init__(s, eye, at, f, cx, cy, roll=0.0, up=(0, 1, 0)):
        s.eye = np.array(eye, float); d = np.array(at, float) - s.eye; d /= np.linalg.norm(d); r = np.cross(d, np.array(up, float)); r /= np.linalg.norm(r); u = np.cross(r, d); c, q = np.cos(roll), np.sin(roll); s.R = np.stack([c * r + q * u, -(-q * r + c * u), d]); s.f = f; s.c = np.array([cx, cy], float)
    def __call__(s, V):
        q = (np.asarray(V, float) - s.eye) @ s.R.T; z = q[:, 2]; k = s.f / np.where(np.abs(z) < 1e-6, 1e-6, z); return np.c_[s.c[0] + q[:, 0] * k, s.c[1] + q[:, 1] * k, z]
def tri(F): F = np.asarray(F); return np.r_[F[:, :3], F[:, [0, 2, 3]]] if F.shape[1] == 4 else F
def normals(V, F):
    F = tri(F); n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
    for k in range(3):
        for c in range(3): N[:, c] += np.bincount(F[:, k], n[:, c], len(V))
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
def shade(V, F, cam, W, H, col=(170, 190, 215), key=(-.45, .75, .55), N=None, vcol=None, amb=.25, back=(40, 40, 40), fixed=False):
    """-> (picture, its mask, tid, bc): clay under a key light (in the camera's own axes unless fixed), a rim behind"""
    F = tri(F); P = cam(V); tid, zb, bc = raster(P, F, W, H); N = normals(V, F) if N is None else N; m = tid >= 0; f = F[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; n = (N[f] * b[..., None]).sum(1); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    q = n if fixed else np.c_[n @ cam.R[0], -(n @ cam.R[1]), -(n @ cam.R[2])]; l = np.array(key, float); l /= np.linalg.norm(l); k = np.clip(q @ l, 0, 1) * .75 + amb + np.clip(q[:, 1], 0, 1) * .12; c = np.array(col, float)[None] if vcol is None else (vcol[f] * b[..., None]).sum(1)
    im = np.zeros((H, W, 3), np.uint8); im[:] = back; im[m] = np.clip(c * k[:, None], 0, 255); return im, m, tid, bc
def samp(im, uv):
    h, w = im.shape[:2]; x = np.clip(uv[:, 0], 0, w - 1.001); y = np.clip(uv[:, 1], 0, h - 1.001); i = x.astype(int); j = y.astype(int); fx = (x - i)[:, None]; fy = (y - j)[:, None]; a = im.reshape(h, w, -1).astype(np.float32)
    return a[j, i] * (1 - fx) * (1 - fy) + a[j, i + 1] * fx * (1 - fy) + a[j + 1, i] * (1 - fx) * fy + a[j + 1, i + 1] * fx * fy
