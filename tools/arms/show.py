"""그림을 입힌 장갑을 게임과 비슷한 빛으로 그려 봄"""
from paint import *
TEX = None
def tex():
    global TEX
    if TEX is None: TEX = dict(np.load('w/tex.npz')); TEX['uv'] = uvlow()
    return TEX
def bil(im, uv):
    S = im.shape[0]; x = np.clip(uv[:, 0] * S - .5, 0, S - 1.001); y = np.clip((1 - uv[:, 1]) * S - .5, 0, S - 1.001); i, j = x.astype(int), y.astype(int); a, b = x - i, y - j; e = (lambda t: t[:, None]) if im.ndim == 3 else (lambda t: t); return im[j, i] * e((1 - a) * (1 - b)) + im[j, i + 1] * e(a * (1 - b)) + im[j + 1, i] * e((1 - a) * b) + im[j + 1, i + 1] * e(a * b)
def corners(P, q, uv, N=None):
    """그릴 점: 네모의 모서리마다 (자리, 법선, 접선, uv) - 같은 점·같은 uv끼리 묶음"""
    N = vn(P, q) if N is None else N; k = q.ravel(); key = np.c_[k, np.round(uv.reshape(-1, 2) * 1e5).astype(np.int64)]; _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1); V = P[k[first]]; Nn = N[k[first]]; U_ = uv.reshape(-1, 2)[first]; F = tri(inv.reshape(-1, 4)); e1, e2 = V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]; d1, d2 = U_[F[:, 1]] - U_[F[:, 0]], U_[F[:, 2]] - U_[F[:, 0]]; dt = d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]; t = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) * np.sign(dt)[:, None]; T = np.zeros_like(V)
    for i in range(3): np.add.at(T, F[:, i], t)
    T -= Nn * (T * Nn).sum(1, keepdims=True); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-12); return V, Nn, T, U_, F
G_ = np.load('w/sleeve.npz'); RS = G_['R']; OS = J[S('wrist')][0]
def hand_parts(C, uv, E, sleeve=True):
    """틀 C의 자세에서 장갑과 얹은 것: [(V, N, T, uv, F)]"""
    P = skin(C); o = [corners(P, Q2, sub(sub(uv['glove'])))]
    for k in ('guard', 'strap', 'tab', 'pull'):
        on, H, q, inf = E[k]; X = lift(on, H, P); n = vn(X, q)
        if k == 'strap': nu = 120; nv = len(H) // nu; f = lambda a: np.concatenate([a.reshape(nv, nu, 3), a.reshape(nv, nu, 3)[:, :1]], 1).reshape(-1, 3); X, n = f(X), f(n); q = grid(nu + 1, nv, False, True)
        o.append(corners(X, q, uv[k], n))
    if C is not None and sleeve: V, n, q = sleeve_geo()[:3]; o.append(corners(V @ RS.T + OS, q, uv['sleeve'], n @ RS.T))
    return o
def draw(parts, eye, at, up=(0, 0, 1), fov=35, W=700, H=700, key=(-.45, .6, .5), ss_=2, solid=(), bg=(.62, .66, .72), sun=1.9, sky=.62):
    """parts: 그림을 입힌 것, solid: [(V, F, 색)]"""
    W *= ss_; H *= ss_; e, r, u, f, t = ray.cam(eye, at, up, fov); V = np.concatenate([p[0] for p in parts] + [s[0] for s in solid]); o = 0; F = []; kind = []
    for p in parts: F.append(p[4] + o); o += len(p[0]); kind.append(np.zeros(len(p[4]), int))
    for s in solid: F.append(s[1] + o); o += len(s[0]); kind.append(np.ones(len(s[1]), int))
    F, kind = np.concatenate(F), np.concatenate(kind); d = V - e; z = d @ f; near = (z[F] > .03).all(1); F, kind = F[near], kind[near]; z = np.where(np.abs(z) < 1e-6, 1e-6, z); q = np.c_[(d @ r / z / t / (W / H) * .5 + .5) * W - .5, (.5 - d @ u / z / t * .5) * H - .5, z]; tid, zb, bc = rast.raster(q, F, W, H); m = tid >= 0; tr = F[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; b = b / z[tr]; b /= b.sum(1, keepdims=True)
    ns = [ray.normals(s[0], s[1]) if len(s[0]) != 3 * len(s[1]) else np.repeat(nz_(np.cross(s[0][s[1][:, 1]] - s[0][s[1][:, 0]], s[0][s[1][:, 2]] - s[0][s[1][:, 0]])), 3, 0)[np.argsort(s[1].ravel())] for s in solid]
    N = np.concatenate([p[1] for p in parts] + ns); T = np.concatenate([p[2] for p in parts] + [np.zeros_like(s[0]) for s in solid]); UV = np.concatenate([p[3] for p in parts] + [np.zeros((len(s[0]), 2)) for s in solid]); col = np.concatenate([np.zeros_like(p[0]) for p in parts] + [np.broadcast_to(np.array(s[2], float), s[0].shape) for s in solid]); AOv = np.concatenate([p[5] if len(p) > 5 else np.ones(len(p[0])) for p in parts] + [np.ones(len(s[0])) for s in solid])
    f_ = lambda A: (A[tr] * (b[..., None] if A.ndim > 1 else b)).sum(1); P = f_(V); n = nz_(f_(N)); tg = f_(T); uv = f_(UV); k = kind[tid[m]] == 0; X = tex(); c = f_(col); g = np.full(len(P), .3); ao = f_(AOv)
    tg = tg - n * (tg * n).sum(1, keepdims=True); tg /= np.maximum(np.linalg.norm(tg, axis=1, keepdims=True), 1e-9); bt = np.cross(n, tg); a = bil(X['NX'], uv[k]); nn = n.copy(); nn[k] = n[k] * np.sqrt(np.clip(1 - (a ** 2).sum(1), .05, 1))[:, None] + tg[k] * a[:, :1] + bt[k] * a[:, 1:]; nn = nz_(nn); c[k] = np.clip(bil(X['C'], uv[k]), 0, 1) ** 2.2; g[k] = bil(X['G'], uv[k]); ao[k] *= bil(X['A'], uv[k])
    L = nz_(np.array([key], float))[0]; v = nz_(e - P); h = nz_(L + v); sc = rtcs.EmbreeScene(); TriangleMesh(sc, V[F].astype(np.float32)); fl = nz_(np.cross(V[tr[:, 1]] - V[tr[:, 0]], V[tr[:, 2]] - V[tr[:, 0]])); fl *= np.sign((fl * n).sum(1, keepdims=True)); sh = np.asarray(sc.run((P + fl * 4e-4).astype(np.float32), np.broadcast_to(L, P.shape).astype(np.float32).copy(), query='OCCLUDED')) == -1
    upv = np.array([0, 1., 0]) if abs(up[1]) > .5 else np.array(up, float); hemi = .5 + .5 * nn @ upv; dif = np.clip(nn @ L, 0, 1) * sh; pw = 4 + 90 * g ** 1.5; spc = np.clip((nn * h).sum(1), 0, 1) ** pw * (pw + 2) / 8 * .04 * (.3 + 1.6 * g) * dif; fr = .04 + .96 * (1 - np.clip((nn * v).sum(1), 0, 1)) ** 5
    li = c * (sun * dif + sky * (.45 + .55 * hemi) * ao)[:, None] + (spc * sun * 3.1)[:, None] + (fr * g * .35 * (.4 + .6 * hemi) * ao)[:, None]; im = np.tile(np.array(bg) ** 2.2, (H, W, 1)); im[m] = li; im = np.clip(im, 0, 1) ** (1 / 2.2); im = cv2.resize(im, (W // ss_, H // ss_), interpolation=cv2.INTER_AREA); return (im[..., ::-1] * 255).astype(np.uint8)
nz_ = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
if __name__ == '__main__':
    E = extras(); pt = hand_parts(bend(MILD), uvlow(), E); at = np.array([0, .012, .0]); ims = [draw(pt, at + np.array(e) * 1.45, at, u, 36, key=k, H=900) for e, u, k in (((0, -.34, .0), (0, 0, 1), (-.5, -.7, .4)), ((-.30, -.16, -.02), (0, 0, 1), (-.4, -.8, .4)), ((-.26, .16, .10), (0, 0, 1), (-.5, .3, .6)))]; cv2.imwrite('w/show1.png', np.hstack(ims))
