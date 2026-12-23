"""Pictures of a mesh, lit as the owner's studio pictures are (one lamp high in front, one on each side behind), traced by embree."""
import numpy as np, cv2
from embreex import rtcore_scene as rs
from embreex.mesh_construction import TriangleMesh
def normals(V, F):
    n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
    for k in range(3):
        for c in range(3): N[:, c] += np.bincount(F[:, k], n[:, c], len(V))
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
class Scene:
    def __init__(s, V, F, N=None, C=None):
        s.V = np.asarray(V, np.float32); s.F = np.asarray(F, np.int32); s.N = normals(s.V, s.F) if N is None else N; s.C = C
        s.sc = rs.EmbreeScene(); s.m = TriangleMesh(s.sc, s.V, s.F)
    def hit(s, o, d, far=1e6):
        r = s.sc.run(o.astype(np.float32), d.astype(np.float32), output=1, dists=np.full(len(o), far, np.float32)); return r['geomID'] >= 0, r['primID'], r['u'], r['v'], r['tfar']
    def shut(s, o, d, far):
        return s.sc.run(o.astype(np.float32), d.astype(np.float32), query='OCCLUDED', dists=np.full(len(o), far, np.float32)) != -1
def camera(yaw, pitch, at, high, w, h, persp=0.):
    """yaw 0 from the front, 90 from its left (+x), 180 behind; high: how many metres the picture is tall; persp: the eye's distance (0: none)"""
    y, p = np.radians(yaw), np.radians(pitch); f = -np.array([np.sin(y) * np.cos(p), np.sin(p), np.cos(y) * np.cos(p)]); r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f)
    j, i = np.mgrid[0:h, 0:w]; a = ((i + .5) / h - .5 * w / h) * high; b = (.5 - (j + .5) / h) * high; at = np.asarray(at, float)
    p0 = at + a[..., None] * r + b[..., None] * u
    if persp: e = at - f * persp; d = p0 - e; d /= np.linalg.norm(d, axis=-1, keepdims=True); o = np.broadcast_to(e, d.shape)
    else: o = p0 - f * 60; d = np.broadcast_to(f, o.shape)
    return o.reshape(-1, 3), d.reshape(-1, 3).copy(), (r, u, f)
def shoot(sc, yaw, pitch, at, high, w=900, h=900, persp=0., ao=12, col=None, seed=1, reach=1.2, back=(38, 38, 38)):
    o, d, (r, u, f) = camera(yaw, pitch, at, high, w, h, persp); hit, pr, bu, bv, t = sc.hit(o, d); im = np.tile(np.array(back, float) / 255, (len(o), 1)); q = np.nonzero(hit)[0]
    if len(q):
        F = sc.F[pr[q]]; b = np.stack([1 - bu[q] - bv[q], bu[q], bv[q]], 1)[..., None]; N = (sc.N[F] * b).sum(1); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); P = o[q] + d[q] * t[q, None]
        G = np.cross(sc.V[F[:, 1]] - sc.V[F[:, 0]], sc.V[F[:, 2]] - sc.V[F[:, 0]]); G /= np.maximum(np.linalg.norm(G, axis=1, keepdims=True), 1e-12); s = np.sign((G * -d[q]).sum(1))[:, None]; G *= s; N *= np.where((N * -d[q]).sum(1) < -.2, -1, 1)[:, None]; e = P + G * high * 4e-4
        base = np.full((len(q), 3), .62) if col is None and sc.C is None else (sc.C[F] * b).sum(1) if col is None else col(P, N, F, b)
        L = np.zeros((len(q), 3)); rng = np.random.default_rng(seed)
        for way, c, sh in (((-.25, .75, .8), (1.0, .97, .93), 1), ((-.95, .35, -.55), (.55, .62, .75), 1), ((.95, .4, -.5), (.6, .62, .7), 1)):
            l = np.array(way, float); l = l[0] * r + l[1] * u - l[2] * f; l /= np.linalg.norm(l); k = np.maximum(N @ l, 0)
            if sh: k *= ~sc.shut(e, np.tile(l, (len(e), 1)), 30)
            hv = l - d[q]; hv /= np.linalg.norm(hv, axis=1, keepdims=True); L += (k[:, None] * base * 1.05 + (k > 0)[:, None] * .16 * (np.maximum((N * hv).sum(1), 0) ** 38)[:, None]) * np.array(c)
        a = np.zeros(len(q))
        for _ in range(ao):
            z = rng.normal(size=(len(q), 3)); z /= np.linalg.norm(z, axis=1, keepdims=True); z = N + z * .98; z /= np.linalg.norm(z, axis=1, keepdims=True); a += ~sc.shut(e, z, reach)
        a = a / max(ao, 1) if ao else np.ones(len(q)); L += base * (.36 * a * (.6 + .4 * (N @ u)))[:, None]; im[q] = np.clip(L * (.35 + .65 * a)[:, None], 0, 1)
    return (np.clip(im, 0, 1) ** (1 / 2.0) * 255).astype(np.uint8).reshape(h, w, 3)[..., ::-1]
def save(fn, *ims, q=90): cv2.imwrite(fn, np.hstack(ims) if len({i.shape[0] for i in ims}) == 1 else ims[0], [1, q])
