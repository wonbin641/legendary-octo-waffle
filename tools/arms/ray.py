"""조각을 눈으로 보는 작은 그림기: embree로 빛을 쏘아 부드러운 명암과 가림을 그린다"""
import numpy as np, cv2
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
def normals(V, F):
    n = np.zeros_like(V); a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]; m = np.cross(b - a, c - a)
    for k in range(3): np.add.at(n, F[:, k], m)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
def cam(eye, at, up=(0, 1, 0), fov=35.):
    f = np.subtract(at, eye).astype(float); f /= np.linalg.norm(f); r = np.cross(f, up); r /= np.linalg.norm(r); return np.array(eye, float), r, np.cross(r, f), f, np.tan(np.radians(fov / 2))
def shot(parts, C, W=640, H=640, ao=24, bg=(.86, .87, .9), key=(-.45, .75, .5), dist=.04, ss=1):
    """parts: [(V, F, colour or per-vertex colours[, smooth])]"""
    W *= ss; H *= ss; eye, r, u, f, t = C; Vs = []; Fs = []; Cs = []; Ns = []; k = 0; flat = []
    for p in parts:
        V, F, col = p[0].astype(float), p[1], np.asarray(p[2], float); Vs.append(V); Fs.append(F + k); k += len(V); Cs.append(np.broadcast_to(col, (len(V), 3))); Ns.append(normals(V, F)); flat.append(np.full(len(F), len(p) > 3 and not p[3]))
    V, F, Cc, N, fl = np.concatenate(Vs), np.concatenate(Fs), np.concatenate(Cs), np.concatenate(Ns), np.concatenate(flat)
    sc = rtcs.EmbreeScene(); TriangleMesh(sc, V[F].astype(np.float32)); x = ((np.arange(W) + .5) / W * 2 - 1) * t * W / H; y = (1 - (np.arange(H) + .5) / H * 2) * t; X, Y = np.meshgrid(x, y)
    D = (f + X[..., None] * r + Y[..., None] * u).reshape(-1, 3); D /= np.linalg.norm(D, axis=1, keepdims=True); O = np.broadcast_to(eye, D.shape).astype(np.float32)
    q = sc.run(O, D.astype(np.float32), output=1, query='INTERSECT'); pid = q['primID']; ok = pid >= 0; img = np.tile(np.array(bg, float), (W * H, 1)); i = np.where(ok)[0]; tri = F[pid[i]]; uu, vv = q['u'][i][:, None], q['v'][i][:, None]; w0 = 1 - uu - vv
    P = V[tri[:, 0]] * w0 + V[tri[:, 1]] * uu + V[tri[:, 2]] * vv; n = N[tri[:, 0]] * w0 + N[tri[:, 1]] * uu + N[tri[:, 2]] * vv; g = np.cross(V[tri[:, 1]] - V[tri[:, 0]], V[tri[:, 2]] - V[tri[:, 0]]); g /= np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-12)
    n = np.where(fl[pid[i]][:, None], g, n); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); s = np.sign(-(n * D[i]).sum(1, keepdims=True)); n = n * np.where(s == 0, 1, s); col = Cc[tri[:, 0]] * w0 + Cc[tri[:, 1]] * uu + Cc[tri[:, 2]] * vv
    L = np.array(key, float); L /= np.linalg.norm(L); rng = np.random.default_rng(1); A = np.ones(len(i))
    if ao:
        A[:] = 0; P1 = (P + n * 2e-4).astype(np.float32)
        for a in range(ao):
            d = rng.normal(size=(len(i), 3)); d /= np.linalg.norm(d, axis=1, keepdims=True); d = n + d * .98; d /= np.linalg.norm(d, axis=1, keepdims=True); h = sc.run(P1, d.astype(np.float32), dists=np.full(len(i), dist, np.float32), query='OCCLUDED'); A += h != 0 if False else np.where(np.asarray(h) == -1, 1., 0.)
        A /= ao
    sh = np.asarray(sc.run((P + n * 3e-4).astype(np.float32), np.broadcast_to(L, P.shape).astype(np.float32).copy(), query='OCCLUDED')) == -1
    R = 2 * (n * L).sum(1)[:, None] * n - L; sp = np.clip(-(R * D[i]).sum(1), 0, 1) ** 24
    li = (.34 + .22 * n[:, 1] + .1 * n[:, 0]) * A + .62 * np.clip((n * L).sum(1), 0, 1) * sh; img[i] = col * li[:, None] * 1.25 + (sp * sh * .12)[:, None]
    im = (np.clip(img, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8).reshape(H, W, 3)[..., ::-1]
    return cv2.resize(im, (W // ss, H // ss), interpolation=cv2.INTER_AREA) if ss > 1 else im
def gun(name, d='w/'):
    T = np.fromfile(d + name + '.f32', np.float32).reshape(-1, 3); return T.astype(float), np.arange(len(T)).reshape(-1, 3)[:, ::-1].copy()   # Godot 의 앞면은 시계 방향이라 뒤집어야 안팎이 맞음
