"""A small z-buffer: the model drawn where the pictures have it (they are all but without perspective), to lay over them,
   to know what each picture sees of it, and to look at it."""
import numpy as np, numba as nb
S = 1.87 / (2200 - 140); Y0 = 2200.0; X0 = 876.0; WW, HH = 1752, 2336   # (a pixel of the pictures in metres; where the floor and the middle are)
SIDE = 876.0; YAW = np.radians(19.0); CY, SY = np.cos(YAW), np.sin(YAW)   # (the side picture: he stands turned 19 degrees to it)
@nb.njit(cache=True, fastmath=True)
def _r(P, F, W, H, tid, zb, bc):
    for f in range(F.shape[0]):
        a, b, c = F[f, 0], F[f, 1], F[f, 2]; ax, ay, az = P[a, 0], P[a, 1], P[a, 2]; bx, by, bz = P[b, 0], P[b, 1], P[b, 2]; cx, cy, cz = P[c, 0], P[c, 1], P[c, 2]
        ar = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        if ar == 0.0 or not (ar == ar): continue
        x0 = int(max(0, np.floor(min(ax, bx, cx)))); x1 = int(min(W - 1, np.ceil(max(ax, bx, cx)))); y0 = int(max(0, np.floor(min(ay, by, cy)))); y1 = int(min(H - 1, np.ceil(max(ay, by, cy))))
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                w0 = ((bx - x) * (cy - y) - (by - y) * (cx - x)) / ar; w1 = ((cx - x) * (ay - y) - (cy - y) * (ax - x)) / ar; w2 = 1.0 - w0 - w1
                if w0 < -1e-6 or w1 < -1e-6 or w2 < -1e-6: continue
                z = w0 * az + w1 * bz + w2 * cz
                if z < zb[y, x]: zb[y, x] = z; tid[y, x] = f; bc[y, x, 0] = w0; bc[y, x, 1] = w1
def raster(P, F, W, H):
    tid = np.full((H, W), -1, np.int32); zb = np.full((H, W), 1e9, np.float32); bc = np.zeros((H, W, 2), np.float32); _r(P.astype(np.float64), np.ascontiguousarray(F).astype(np.int32), W, H, tid, zb, bc); return tid, zb, bc
def project(V, view):
    """-> (the picture's x, y, how far from the camera)"""
    x, y, z = V[:, 0], V[:, 1], V[:, 2]; v = Y0 - y / S
    if view == 'front': return np.c_[X0 + x / S, v, -z]
    if view == 'back': return np.c_[X0 - x / S, v, z]
    if view == 'side': return np.c_[SIDE + (z * CY + x * SY) / S, v, x * CY - z * SY]      # (his right side, his front to the picture's right)
    if view == 'left': return np.c_[SIDE - z / S, v, -x]
def normals(V, F):
    n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
    for k in range(3):
        for c in range(3): N[:, c] += np.bincount(F[:, k], n[:, c], len(V))
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
AX = {'front': (0, 0, 1), 'back': (0, 0, -1), 'side': (-CY, 0, SY), 'left': (1, 0, 0)}
def shade(V, F, view, col=(190, 205, 215), N=None, W=WW, H=HH):
    P = project(V, view); tid, zb, bc = raster(P, F, W, H); N = normals(V, F) if N is None else N; m = tid >= 0; f = F[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; n = (N[f] * b[..., None]).sum(1); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    l = np.array(AX[view], float) * .7 + np.array([0, .6, 0]) + np.array([-.35, 0, .1]); l /= np.linalg.norm(l); k = np.clip(n @ l, 0, 1) * .8 + .22; im = np.zeros((H, W, 3), np.uint8); im[m] = np.clip(np.array(col)[None] * k[:, None], 0, 255); return im, m
def tri(F): F = np.asarray(F); return np.r_[F[:, :3], F[:, [0, 2, 3]]] if F.shape[1] == 4 else F
def samp(im, uv):
    h, w = im.shape[:2]; x = np.clip(uv[:, 0], 0, w - 1.001); y = np.clip(uv[:, 1], 0, h - 1.001); i = x.astype(int); j = y.astype(int); fx = (x - i)[:, None]; fy = (y - j)[:, None]; a = im.reshape(h, w, -1).astype(np.float32)
    return a[j, i] * (1 - fx) * (1 - fy) + a[j, i + 1] * fx * (1 - fy) + a[j + 1, i] * (1 - fx) * fy + a[j + 1, i + 1] * fx * fy
