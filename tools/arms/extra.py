"""장갑에 얹는 것: 손등 마디 보호대와 손목의 찍찍이 띠. 쉬는 자세의 겉면에서 만들고, 겉면의 어느 자리에 붙어 있는지로 자세를 따라간다"""
from glove import *
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
F2 = tri(Q2); REST = skin(CX); 
class On:
    """겉면의 삼각형에 붙은 점들: 쉬는 자세의 (삼각형, 무게중심 좌표) + 높이"""
    def __init__(s, P0, F, O, Dn):
        sc = rtcs.EmbreeScene(); TriangleMesh(sc, P0[F].astype(np.float32)); r = sc.run(O.astype(np.float32), Dn.astype(np.float32), output=1); s.t = r['primID']; s.b = np.c_[1 - r['u'] - r['v'], r['u'], r['v']]; s.F = F; s.ok = s.t >= 0; s.far = r['tfar']
        if not s.ok.all():                                                      # 빗나간 광선은 가까운 겉면에
            from scipy.spatial import cKDTree; i = np.where(~s.ok)[0]; good = np.where(s.ok)[0]; h = np.zeros_like(O); h[good] = (P0[F[s.t[good]]] * s.b[good][..., None]).sum(1); j = good[cKDTree(O[good]).query(O[i])[1]]; s.t[i] = s.t[j]; s.b[i] = s.b[j]
    def at(s, P): return (P[s.F[s.t]] * s.b[..., None]).sum(1)
def grid(nu, nv, wrap=False, flip=False):
    i = np.arange(nu * nv).reshape(nv, nu); j = np.roll(i, -1, 1) if wrap else None; a = i[:-1] if wrap else i[:-1, :-1]; b = j[:-1] if wrap else i[:-1, 1:]; c = j[1:] if wrap else i[1:, 1:]; d = i[1:] if wrap else i[1:, :-1]
    q = np.stack([a.ravel(), b.ravel(), c.ravel(), d.ravel()], 1); return q[:, ::-1] if flip else q
def rnd(d, r): x = np.clip(d / r, 0, 1); return np.sqrt(np.clip(1 - (1 - x) ** 2, 0, 1))
def spline(t, P, k=(0, 0)):
    from scipy.interpolate import CubicSpline; s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; s /= s[-1]; return CubicSpline(s, P)(t), CubicSpline(s, P)(t, 1)
KN = np.array([[-34.0, 97.0], [-27.5, 100.5], [-1.0, 103.0], [20.0, 98.0], [38.0, 88.5], [44.5, 82.5]]) * .001
def guard(nu=88, nv=30):
    """손등 마디 보호대: 네 마디 위의 둥근 봉우리, 사이의 골, 둘레는 둥글게 눌러 붙인 고무"""
    u = np.linspace(0, 1, nu); C, T = spline(u, KN); T /= np.linalg.norm(T, axis=1, keepdims=True); M = np.stack([-T[:, 1], T[:, 0]], 1); L = np.linalg.norm(np.diff(spline(np.linspace(0, 1, 400), KN)[0], axis=0), axis=1).sum(); a = u * L; hw = .0125 * (1 - .18 * np.abs(2 * u - 1) ** 3); hw = hw * np.sqrt(np.clip(1 - (1 - np.minimum(np.minimum(a, L - a) / .0075, 1)) ** 2.6, .0, 1)) + 1e-5
    v = np.sin(np.linspace(-1, 1, nv) * np.pi / 2 * .98) / np.sin(np.pi / 2 * .98); X = C[None] + M[None] * (hw[None, :, None] * v[:, None, None]); O = np.stack([X[..., 0], np.full(X.shape[:2], -.08), X[..., 1]], -1).reshape(-1, 3); on = On(REST, F2, O, np.broadcast_to([0, 1., 0], O.shape).copy())
    d = np.minimum((1 - np.abs(v))[:, None] * hw[None], np.minimum(a, L - a)[None] + (1 - np.abs(v))[:, None] * 0); pk = [np.argmin(np.hypot(*(C - k).T)) for k in KN[1:5]]; ua = a[pk]; g = np.stack([np.exp(-((a - q) / .0066) ** 2) for q in ua]).max(0); w = v[:, None] * hw[None] / .0125 + .28 * v[:, None] * 0 ; wk = (v[:, None] * hw[None] - .0042) / .0125
    H = .0030 * rnd(d, .0026) + .0021 * g[None] * np.clip(1 - (wk / 1.25) ** 2, 0, 1) ** .8 * rnd(d, .007)
    gap = np.stack([np.exp(-((a - (p + q) / 2) / .0012) ** 2) for p, q in zip(ua[:-1], ua[1:])]).max(0); H = H - .0011 * gap[None] * rnd(d, .005)
    H = np.where(d <= 1e-9, -.0006, H); return on, H.ravel(), grid(nu, nv), dict(a=np.broadcast_to(a, H.shape).ravel(), v=np.broadcast_to(w, H.shape).ravel(), d=d.ravel(), L=L)
def strap(nu=120, nv=13):
    """손목의 띠: 폭 25 mm, 손등 쪽에서 엄지 쪽으로 겹쳐 붙인 끝"""
    ph = np.linspace(0, 2 * np.pi, nu, endpoint=False); s = np.array([-1.0, -.93, -.78, -.5, -.25, 0, .25, .5, .78, .93, 1.0]) if nv == 11 else np.r_[-1.0, -.95, -.84, np.linspace(-.62, .62, nv - 6), .84, .95, 1.0]; hw = .0125
    c0 = np.array([-.0015, .008]); dr = np.stack([np.cos(ph), np.sin(ph)], 1); z0 = -.004 + .003 * np.sin(ph + .6); O = np.stack([np.broadcast_to(c0[0], (len(s), nu)), np.broadcast_to(c0[1], (len(s), nu)), z0[None] + s[:, None] * hw], -1).reshape(-1, 3); Dn = np.broadcast_to(np.stack([dr[:, 0], dr[:, 1], 0 * ph], 1)[None], (len(s), nu, 3)).reshape(-1, 3).copy()
    on = On(REST, F2, O, Dn); d = (1 - np.abs(s))[:, None] * hw; H = np.broadcast_to(.0019 * rnd(d, .0011), (len(s), nu)).copy(); H[[0, -1]] = -.0006; return on, H.ravel(), grid(nu, len(s), True, True), dict(ph=np.broadcast_to(ph, (len(s), nu)).ravel(), s=np.broadcast_to(s[:, None], (len(s), nu)).ravel())
def tab(p0=338., p1=214., hw=.0108, top=.0036, nu=64, nv=13, end=.0062, z1=-.0005, low=.0016):
    """띠 위에 겹쳐 붙은 끝: 손등을 지나 엄지 쪽에서 둥글게 끝남"""
    t = np.r_[np.linspace(0, .86, nu - 14), .86 + .14 * np.sin(np.linspace(0, 1, 15)[1:] * np.pi / 2)]; ph = np.radians(p0 + (p1 - p0) * t); L = np.radians(abs(p1 - p0)) * .031; a = t * L; s = np.r_[-1.0, -.94, -.82, np.linspace(-.6, .6, nv - 6), .82, .94, 1.0]
    e = np.clip((L - a) / end, 0, 1); w = hw * (1 - .35 * (1 - np.sqrt(np.clip(1 - (1 - e) ** 2, 0, 1)))) ; w = np.where(e >= 1, hw, hw * (.42 + .58 * np.sqrt(np.clip(1 - (1 - e) ** 2, 0, 1)))); c0 = np.array([-.0015, .008]); dr = np.stack([np.cos(ph), np.sin(ph)], 1); z0 = -.004 + .003 * np.sin(ph + .6) + z1
    O = np.stack([np.broadcast_to(c0[0], (len(s), nu)), np.broadcast_to(c0[1], (len(s), nu)), z0[None] + s[:, None] * w[None]], -1).reshape(-1, 3); Dn = np.broadcast_to(np.stack([dr[:, 0], dr[:, 1], 0 * ph], 1)[None], (len(s), nu, 3)).reshape(-1, 3).copy(); on = On(REST, F2, O, Dn)
    d = np.minimum((1 - np.abs(s))[:, None] * w[None], np.minimum(L - a, a + .004)[None]); H = low + (top - low) * rnd(d, .0009); H[[0, -1]] = low - .001; H[:, -1] = low - .001; return on, H.ravel(), grid(nu, len(s), False, False), dict(a=np.broadcast_to(a, H.shape).ravel(), s=np.broadcast_to(s[:, None] * w[None], H.shape).ravel(), L=L)
def extras():
    return dict(guard=guard(), strap=strap(), tab=tab(), pull=tab(p0=224., p1=199., hw=.0046, top=.0029, nu=26, nv=9, end=.0012, low=.0013))
def lift(on, H, P, k=6):
    """자세를 잡은 겉면 P에서 붙은 것의 점: 매끄럽게 고른 법선을 따라 올림"""
    N = vn(P, Q2)
    for _ in range(k): N = N + .6 * (L2 @ N - N)
    N /= np.linalg.norm(N, axis=1, keepdims=True); n = on.at(N); n /= np.linalg.norm(n, axis=1, keepdims=True); return on.at(P) + n * H[:, None]
if __name__ == '__main__':
    E = extras(); print({k: (len(v[1]), len(v[2]), int((~v[0].ok).sum())) for k, v in E.items()}); P = skin(bend(MILD)); COL = dict(guard=(.09, .09, .10), strap=(.13, .13, .14), tab=(.17, .17, .18), pull=(.62, .22, .05))
    look([(P, F2, (.34, .35, .38))] + [(lift(v[0], v[1], P), tri(v[2]), COL[k]) for k, v in E.items()], 'w/gl2.png', views=[((0, -.30, .0), (0, 0, 1)), ((-.10, -.26, .16), (0, 0, 1)), ((-.30, .0, .02), (0, 0, 1)), ((-.24, -.20, -.12), (0, 0, 1))])
