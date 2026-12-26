"""총마다 두 팔: 자세를 잡은 장갑과 얹은 것, 소매의 자리, 서로 가리는 그늘. 게임에 넣을 메시(높음·낮음)로 냄"""
from show import *
import pickle, json, struct
from pose import S as BI
MX = np.array([-1., 1, 1]); ALL = ('pistol', 'shotgun', 'rifle', 'smg', 'sniper', 'gl', 'lmg', 'rocket')
def posed(g, s):
    """자세 -> (틀의 점(손의 좌표), 손 -> 총의 R, t, 아래팔의 돌림)"""
    p = pickle.load(open('w/pose_%s_%s.pkl' % (g, s), 'rb')); R, t = p['R'], p['t']; el = np.asarray(p['el'], float); most = p.get('most', 38.); e = nz_(-((el - t) @ R)); an = np.degrees(np.arccos(np.clip(e[2], -1, 1)))
    if an > most: ax = nz_(np.cross([0, 0, 1.], e)); e = rot(ax, np.radians(most)) @ np.array([0, 0, 1.])
    ax = np.cross([0, 0, 1.], e); sn = np.linalg.norm(ax); Rf = rot(ax / max(sn, 1e-9), np.arctan2(sn, e[2])); G = chain(dict(p['ang']))
    for b in ('lowerarm01', 'lowerarm02'): G[BI(b)] = (Rf, np.zeros(3))
    return MUSH(lbs(X0, W0, G))[U], R, t, Rf
_E = None
def ext():
    global _E
    if _E is None: _E = extras()
    return _E
KEEP = {'guard': (88, 4, 3), 'strap': (120, 6, 4), 'tab': (64, 4, 4), 'pull': (26, 3, 3)}
def thin(n, k): i = np.arange(0, n, k); return i if i[-1] == n - 1 else np.r_[i, n - 1]
def arm(g, s, lo=False):
    """(장갑과 얹은 것 [(V, N, T, uv, F)], 소매 [같음]) 총의 좌표로(왼팔은 뒤집힌 채가 아니라 제자리)"""
    C, R, t, Rf = posed(g, s); uv = uvlow(); P = skin(C); Nn = vn(P, Q2); o = []
    if lo: n = len(C); o.append(corners(P[:n], Q0, uv['glove'], Nn[:n]))
    else: n = len(S1 @ C); o.append(corners(P[:n], Q1, sub(uv['glove']), Nn[:n]))
    for k in ('guard', 'strap', 'tab', 'pull'):
        on, H, q, inf = ext()[k]; X = lift(on, H, P); nu, ku, kv = KEEP[k]; nv = len(H) // nu; m = vn(X, q); f = lambda a: a.reshape(nv, nu, 3)
        A, B = f(X), f(m)
        if k == 'strap': A, B = np.concatenate([A, A[:, :1]], 1), np.concatenate([B, B[:, :1]], 1); nu += 1
        full = grid(nu, nv, False, True) if k == 'strap' else grid(nu, nv); c = np.zeros((nv, nu, 2)); c.reshape(-1, 2)[full.ravel()] = uv[k].reshape(-1, 2)
        iu, iv = (thin(nu, ku), thin(nv, kv)) if lo else (np.arange(nu), np.arange(nv)); A, B, c = A[iv][:, iu], B[iv][:, iu], c[iv][:, iu]; q = grid(len(iu), len(iv), False, True) if k == 'strap' else grid(len(iu), len(iv)); q = turned(A.reshape(-1, 3), B.reshape(-1, 3), q); o.append(corners(A.reshape(-1, 3), q, c.reshape(-1, 2)[q], B.reshape(-1, 3)))
    V, n, q, uu, vv, ao, nu, nv = sleeve_geo(); c = np.zeros((nv * nu, 2)); c[q.ravel()] = uv['sleeve'].reshape(-1, 2); V, n, c = V.reshape(nv, nu, 3), n.reshape(nv, nu, 3), c.reshape(nv, nu, 2)
    if lo: iu, iv = thin(nu, 2), thin(nv, 2); V, n, c = V[iv][:, iu], n[iv][:, iu], c[iv][:, iu]
    q = turned(V.reshape(-1, 3), n.reshape(-1, 3), grid(V.shape[1], V.shape[0])); sl = [corners(V.reshape(-1, 3), q, c.reshape(-1, 2)[q], n.reshape(-1, 3))]
    mv = lambda pt, A, b: [(v @ A.T + b, nn @ A.T, tt @ A.T, u, f) for v, nn, tt, u, f in pt]; A = R @ Rf @ RS; b = R @ (Rf @ OS) + t; o, sl = mv(o, R, t), mv(sl, A, b)
    if s == 'L': fl = lambda pt: [(v * MX, nn * MX, tt * MX, u, f[:, ::-1]) for v, nn, tt, u, f in pt]; o, sl = fl(o), fl(sl)
    return o, sl, A, b
def turned(P, N, q):
    """법선이 바깥을 보게 네모의 도는 차례를 맞춤"""
    a = np.cross(P[q[:, 2]] - P[q[:, 0]], P[q[:, 3]] - P[q[:, 1]]); return q if (a * N[q].mean(1)).sum() > 0 else q[:, ::-1]
def shade_(parts, others, far=.10, k=96, own=True):
    """점마다 둘레에 가려진 만큼(1이면 트임)"""
    from ray import rtcs, TriangleMesh
    V = np.concatenate([p[0] for p in parts]); N = np.concatenate([p[1] for p in parts]); T = [p[0][p[4]] for p in others] + ([p[0][p[4]] for p in parts] if own else []); sc = rtcs.EmbreeScene(); TriangleMesh(sc, np.concatenate(T).astype(np.float32)); ph = np.pi * (3 - np.sqrt(5)) * np.arange(k); r = np.sqrt((np.arange(k) + .5) / k); d0 = np.c_[r * np.cos(ph), r * np.sin(ph), np.sqrt(1 - r * r)]; t = np.cross(N, np.where(np.abs(N[:, 2:]) < .9, [[0, 0, 1.]], [[1., 0, 0]])); t /= np.linalg.norm(t, axis=1, keepdims=True); b = np.cross(N, t); d = d0[None, :, 0, None] * t[:, None] + d0[None, :, 1, None] * b[:, None] + d0[None, :, 2, None] * N[:, None]; o = np.repeat((V + N * 1.2e-3)[:, None], k, 1).reshape(-1, 3); q = np.asarray(sc.run(o.astype(np.float32), d.reshape(-1, 3).astype(np.float32), dists=np.full(len(o), far, np.float32), query='OCCLUDED')).reshape(-1, k); a = (q == -1).mean(1); out = []; i = 0
    for p in parts: out.append(p[:5] + (np.clip(.12 + 1.02 * a[i:i + len(p[0])], 0, 1),)); i += len(p[0])
    return out
HIP = {"pistol": (0.16, -0.165, -0.4, .35), "shotgun": (0.19, -0.17, -0.47, 0), "rifle": (0.19, -0.18, -0.46, 0), "smg": (0.17, -0.17, -0.42, 0), "sniper": (0.19, -0.18, -0.48, 0), "gl": (0.19, -0.17, -0.45, 0), "lmg": (0.2, -0.19, -0.5, .42), "rocket": (0.22, -0.16, -0.22, .22)}
def eye(g, parts, gun, W=960, H=540, aim=False, fov=74):
    """들고 있는 사람의 눈에서(총의 좌표계로 눈을 옮김)"""
    x, y, z, yaw = HIP[g]; c, s = np.cos(yaw), np.sin(yaw); Ry = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]); e = -np.array([x, y, z]) @ Ry; f = np.array([0, 0, -1.]) @ Ry; return draw(parts, e, e + f, (0, 1, 0), fov, W, H, key=tuple(np.array([.35, .8, .45]) @ Ry), solid=[gun])
if __name__ == '__main__':
    import sys, time
    for g in (sys.argv[1:] or ALL):
        t0 = time.time(); V, F = ray.gun(g); gun = (V, F, (.05, .05, .055)); a, b = arm(g, 'R'), arm(g, 'L'); gg = [(V, None, None, None, F)]; L_ = shade_(b[0], gg + a[0] + b[1]); R_ = shade_(a[0], gg + b[0] + a[1]); im = eye(g, L_ + R_ + a[1] + b[1], gun); cv2.imwrite('w/eye_%s.png' % g, im); print(g, '%.0fs' % (time.time() - t0), [len(p[0]) for p in a[0]], len(a[1][0][0]))
