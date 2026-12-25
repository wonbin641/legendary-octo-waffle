"""두 군인이 쓴 흰 마스크: 콧등에서 턱 밑까지 세 폭, 폭 사이의 접힌 줄, 콧대에 든 심, 눌러 붙인 가장자리, 귀에 거는 끈.

모양은 주인이 준 사진에서 눈으로 본 것입니다. 쉬는 자세의 얼굴에 맞춰 짓고(눈높이에서 잰 자리), 얼굴에 파묻힌 곳은 밖으로 밀어냅니다.
뼈의 무게는 밑의 살갗에서 가져와 고르게 펴므로, 말할 때 아래쪽이 턱을 따라 움직입니다. 턱끈은 마스크 위로 지나갑니다(over)."""
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.ndimage import gaussian_filter, gaussian_filter1d
import cloth
import flat
from kit import *

# 가운데(0)에서 옆 끝(1)까지의 자리들: 윗단, 위의 접힌 줄, 아래의 접힌 줄, 아랫단. (x, 눈높이에서 잰 y, z)
AT = (0.0, 0.10, 0.21, 0.36, 0.54, 0.72, 0.87, 1.0)
TOP = [(0, -.0130, .1500), (.0075, -.0150, .1465), (.0150, -.0195, .1430), (.0270, -.0250, .1405), (.0410, -.0305, .1385), (.0540, -.0370, .1320), (.0625, -.0435, .1215), (.0690, -.0500, .1030)]
UP = [(0, -.0465, .1680), (.0070, -.0467, .1672), (.0150, -.0475, .1640), (.0270, -.0495, .1580), (.0410, -.0520, .1480), (.0545, -.0560, .1340), (.0640, -.0595, .1170), (.0705, -.0625, .0960)]
LOW = [(0, -.1000, .1610), (.0070, -.0998, .1604), (.0145, -.0990, .1580), (.0260, -.0970, .1520), (.0390, -.0930, .1410), (.0520, -.0870, .1255), (.0615, -.0810, .1085), (.0680, -.0765, .0910)]
END = [(0, -.1310, .1120), (.0070, -.1308, .1112), (.0145, -.1300, .1090), (.0255, -.1270, .1040), (.0375, -.1200, .0980), (.0500, -.1080, .0920), (.0590, -.0970, .0880), (.0655, -.0890, .0860)]
ROWS = (20, 24, 24)                # 폭마다의 줄
COLS = 56                          # 가운데에서 옆 끝까지의 칸
WIRE = 0.047                       # 콧대에 든 심의 반 길이


def _curve(P):
    P = np.array(P, float)
    c = [CubicSpline(AT, P[:, k], bc_type=((1, 0.0), 'not-a-knot') if k else ((2, 0.0), 'not-a-knot')) for k in range(3)]
    return lambda s: np.stack([np.sign(s) * c[0](np.abs(s)), c[1](np.abs(s)), c[2](np.abs(s))], -1)


def _steps(n, a, b):
    """0..1을 n칸으로: 양 끝은 접힌 줄과 단을 새길 만큼 촘촘히(a, b: 끝의 칸 너비)."""
    t = np.linspace(0, 1, n + 1)
    f = lambda x: x + (a - 1.0 / n) * n * x * (1 - x) ** 4 - (b - 1.0 / n) * n * (1 - x) * x ** 4
    t = f(t)
    assert (np.diff(t) > 0).all()
    return t


def _noise(P, wave, seed):
    import gear
    return gear.wob(P, wave, seed)


def shape(D):
    """-> 밖의 겉을 이루는 점(줄, 칸, 3), 폭이 바뀌는 줄, 단에서 잰 길이(위, 아래, 옆)."""
    head = D.face
    e, k = D.eye, D.k
    s = np.concatenate([-_steps(COLS, 0.018, 0.010)[::-1], _steps(COLS, 0.018, 0.010)[1:]])
    lift = lambda P: P * [k, k, 1.0] + [0, e[1], e[2] - 0.1230]
    top = np.array(TOP)
    if D.who == 'gunner':                                         # (조준경의 고무에 눌려 콧등에서 내려와 있음)
        top[:, 1] -= 0.0075 * np.exp(-(top[:, 0] / 0.021) ** 2)
    L = [lift(_curve(c)(s)) for c in (top, UP, LOW, END)]
    # 단은 살갗에 붙음(콧등 옆은 콧대의 심이 코와 볼 사이를 조금 건너뜀)
    a = np.abs(s)
    for i, h, w in ((0, 0.0011, np.interp(a, [0, .06, .12, .22, .36], [1.0, .9, .35, .55, 1.0])), (3, 0.0016, np.interp(a, [0, .12, .30], [.55, .7, 1.0]))):
        q, n, _ = head.to(L[i], h)
        L[i] += (q - L[i]) * w[:, None]
    for i in (1, 2):
        q, _, _ = head.to(L[i], 0.0012)
        L[i] += (q - L[i]) * (np.clip((a - 0.86) / 0.14, 0, 1) ** 1.5)[:, None]
    for i in range(4):
        L[i] = np.stack([gaussian_filter1d(L[i][:, j], 1.2, mode='nearest') for j in range(3)], 1)
    rows, cut = [], [0]
    for i, n in enumerate(ROWS):
        t = _steps(n, 0.55 / n, 0.55 / n)
        d = L[i + 1] - L[i]
        ln = np.linalg.norm(d, axis=1, keepdims=True)
        sd = np.gradient(L[i], axis=0) + np.gradient(L[i + 1], axis=0)
        o = np.cross(d, sd)                                       # 밖을 보는 쪽
        o /= np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-9)
        o *= np.sign((o * ((L[i] + L[i + 1]) / 2 - [0, e[1] - 0.06, 0.02])).sum(1, keepdims=True))
        for q in t[0 if i == 0 else 1:]:
            rows.append(L[i] + d * q + o * ln * (0.050, 0.034, 0.055)[i] * 4 * q * (1 - q))
        cut.append(len(rows) - 1)
    P = np.array(rows)
    # 주름: 옆에서 모여 퍼지는 줄, 폭마다의 눌린 자리, 잔 구김
    n = _normals(P)
    v = np.linspace(-1, 1, len(P))[:, None]
    u = np.broadcast_to(s, P.shape[:2])
    edge = _edge(P)
    fan = np.sin(v * 9.5 + 2.2 * np.sin(u * 4.0 + (1.3 if D.who == 'gunner' else 0.2)) + (u > 0) * 1.7) * np.exp(-((np.abs(u) - 0.80) / 0.20) ** 2)
    pre = _noise(P * [1, 1, 1], 0.052, 3 if D.who == 'gunner' else 8)
    w = 0.0016 * fan + 0.0019 * np.where(pre > 0, pre * 0.35, pre) + 0.00065 * _noise(P, 0.021, 5) + 0.00022 * _noise(P, 0.0095, 1)
    P = P + n * (w * np.clip(edge / 0.012, 0, 1))[..., None]
    # 접힌 줄은 눌러 붙여 도드라짐, 콧대의 심
    r = np.arange(len(P))
    ridge = np.zeros(P.shape[:2])
    along = _along(P)
    for c in cut[1:3]:
        d = np.abs(along - along[c])
        ridge += 0.00075 * np.exp(-(d / 0.0011) ** 2) - 0.00035 * np.exp(-((d - 0.0032) / 0.0016) ** 2)
    x = np.abs(P[..., 0])
    ridge += 0.00055 * np.exp(-((along - 0.0062) / 0.0021) ** 4) * np.clip((WIRE - x) / 0.004, 0, 1)
    P = P + n * ridge[..., None]
    P = _out(head, P)
    return P, cut, s


def _along(P):
    """윗단에서 아래로 잰 길이."""
    return np.concatenate([np.zeros((1, P.shape[1])), np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=2), 0)])


def _edge(P):
    """가까운 단까지의 길이."""
    a = _along(P)
    b = np.concatenate([np.zeros((P.shape[0], 1)), np.cumsum(np.linalg.norm(np.diff(P, axis=1), axis=2), 1)], 1)
    return np.minimum(np.minimum(a, a[-1:] - a), np.minimum(b, b[:, -1:] - b))


def _normals(P):
    n = np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0))
    n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-12)
    c = P.mean((0, 1)) - [0, 0, 0.06]
    return n * (1 if (n * (P - c)).sum(2).mean() > 0 else -1)


def _out(head, P, least=0.0011):
    """얼굴에 닿거나 파묻힌 곳을 밖으로: 고르게 밀고, 마지막에 남은 것만 그 자리에서."""
    S = P.shape
    need = np.minimum(least + 0.0009 * np.clip(_edge(P) / 0.010, 0, 1), 0.002)
    B, Q = P, P
    for i in range(14):
        q, n, _ = head.to(Q.reshape(-1, 3), 0.0)
        d = ((Q.reshape(-1, 3) - q) * n).sum(1).reshape(S[:2])
        m = np.maximum(need - d, 0)
        if m.max() < 2e-5:
            break
        g = (Q - B) + n.reshape(S) * (m * 1.05)[..., None]
        if i < 11:
            f = np.stack([gaussian_filter(g[..., k], 1.3, mode='nearest') for k in range(3)], -1)
            g = np.where((m > 0)[..., None], g, f)
        Q = B + g
    return Q


def _jaw(D, q):
    """밑의 살갗이 턱을 따라 움직이는 정도(턱에 딸린 작은 뼈까지: 아랫입술과 혀)."""
    j = np.zeros(D.nb, bool)
    for b in range(D.nb):
        k = b
        while k >= 0 and D.m.B[k] != 'jaw':
            k = D.m.up[k]
        j[b] = k >= 0
    return np.clip(D.face.to(q, 0.0)[2][:, j].sum(1), 0, 1)


def _share(D, j):
    """턱을 j만큼, 나머지는 머리를 따르는 무게."""
    w = np.zeros((j.size, D.nb), np.float32)
    w[:, D.m.i['jaw']], w[:, D.m.i['head']] = j.ravel(), 1 - j.ravel()
    return w


def _weights(D, P):
    """밑의 살갗에서 가져온 뼈의 무게를 고르게: 머리와 턱만."""
    return _share(D, gaussian_filter(_jaw(D, P.reshape(-1, 3)).reshape(P.shape[:2]), (5.0, 5.0), mode='nearest'))


def follow(D, q):
    """턱끈의 무게: 턱 밑에서는 턱을 따라감."""
    return _share(D, gaussian_filter1d(_jaw(D, q), 2.0, mode='nearest'))


def wear(D):
    """마스크를 씌우고, 턱끈이 위로 지나가게 그 겉을 남김(D.mask)."""
    P, cut, s = shape(D)
    n = _normals(P)
    nr, nc = P.shape[:2]
    # 단에서 안으로 접혀 들어감: 바로 안쪽(G1)과 거기서 몇 칸 들어간 자리(G2). 그 안은 보이지 않음
    iu, iv, thick = np.clip(np.arange(nr), 3, nr - 4), np.clip(np.arange(nc), 3, nc - 4), 0.0010
    G1, G2 = P - n * thick, P[iu][:, iv] - n[iu][:, iv] * thick * 0.9
    r = np.clip(np.arange(-2, nr + 2), 0, nr - 1)
    c = np.clip(np.arange(-2, nc + 2), 0, nc - 1)
    deep = np.maximum(np.abs(np.arange(-2, nr + 2) - r)[:, None], np.abs(np.arange(-2, nc + 2) - c)[None])
    A = np.where((deep == 0)[..., None], P[r][:, c], np.where((deep == 1)[..., None], G1[r][:, c], G2[r][:, c]))
    m = nc + 4
    F = [(i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j) for i in range(nr + 3) for j in range(m - 1)]
    if ((np.cross(A[nr // 2, m // 2 + 1] - A[nr // 2, m // 2], A[nr // 2 + 1, m // 2] - A[nr // 2, m // 2])) @ n[nr // 2 - 2, m // 2 - 2]) < 0:
        F = [f[::-1] for f in F]
    p = Piece(A.reshape(-1, 3), F, 30)
    # 세 폭을 따로 펼침: 접힌 줄이 폭의 가장자리가 되어 박은 자국이 그려짐
    al = _along(A)
    ac = np.concatenate([np.zeros((A.shape[0], 1)), np.cumsum(np.linalg.norm(np.diff(A, axis=1), axis=2), 1)], 1)
    ac -= ac[:, [m // 2]]
    p.uvc = [None] * len(F)
    fi = np.array([min(f) // m for f in F])
    lim = [0, cut[1] + 2, cut[2] + 2, nr + 3]
    for i in range(3):
        t = np.nonzero((fi >= lim[i]) & (fi < lim[i + 1]))[0]
        ids = np.unique(np.array([F[j] for j in t]))
        at = np.full(len(p.co), -1)
        at[ids] = np.arange(len(ids))
        T = np.array([(at[F[j][0]], at[F[j][a]], at[F[j][a + 1]]) for j in t for a in (1, 2)])
        q = np.stack([ac.ravel()[ids], al.ravel()[ids]], 1)
        if flat.turns(q[T]).sum() < 0:                            # (거울로 뒤집힌 자리에서 시작하면 접힌 채로 펼쳐짐)
            q[:, 0] *= -1
        uv = flat.arap(p.co[ids], T, q, 60)
        g = np.linalg.lstsq(np.c_[uv, np.ones(len(uv))], al.ravel()[ids], rcond=None)[0][:2]
        th = np.arctan2(g[0], g[1])
        uv = uv @ np.array([[np.cos(th), np.sin(th)], [-np.sin(th), np.cos(th)]])
        for j in t:
            p.uvc[j] = uv[at[list(F[j])]]
    w = _weights(D, P)
    W = w.reshape(nr, nc, -1)[r][:, c].reshape(-1, D.nb)
    D.skin(p, 'mask', W, 'mask')
    k = np.arange(nr * nc).reshape(nr, nc)
    T = np.concatenate([np.stack([k[:-1, :-1], k[:-1, 1:], k[1:, 1:]], -1).reshape(-1, 3), np.stack([k[:-1, :-1], k[1:, 1:], k[1:, :-1]], -1).reshape(-1, 3)])
    D.mask = (P.reshape(-1, 3), T)
    _loops(D, P, n, w.reshape(nr, nc, -1))


def _loops(D, P, n, w):
    """귀에 거는 끈: 옆단의 위아래 귀퉁이에서 귀 뒤로."""
    import gear
    e, k = D.eye, D.k
    nr, nc = P.shape[:2]
    up, dn = 4, nr - 6                                            # (끈이 붙는 줄)
    for sx, c in ((1, nc - 1), (-1, 0)):
        g = lambda q: np.array([[sx * x * k, e[1] + y * k, z + e[2] - 0.1230] for x, y, z in q])
        a, b = P[up, c - sx * 4] + n[up, c - sx * 4] * 0.0007, P[dn, c - sx * 4] + n[dn, c - sx * 4] * 0.0007
        a1, b1 = P[up, c] + n[up, c] * 0.0004, P[dn, c] + n[dn, c] * 0.0004
        path = np.vstack([a, a1, g([(.0745, -.0390, .0830), (.0775, -.0180, .0640), (.0800, .0020, .0440), (.0800, .0070, .0300), (.0755, .0010, .0190), (.0720, -.0170, .0150), (.0690, -.0340, .0190), (.0680, -.0480, .0310), (.0660, -.0600, .0470), (.0655, -.0720, .0660)]), b1, b])
        q = spline(path, 0.0030)
        s, m, W = D.face.to(q, 0.0010)
        ln = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
        f = np.clip(np.minimum(ln, ln[-1] - ln) / 0.012 - 0.7, 0, 1)[:, None]            # (끝은 마스크 위에, 그 밖은 살갗에)
        q = q * (1 - f) + s * f
        for j in range(3):
            q[:, j] = gaussian_filter1d(q[:, j], 1.4, mode='nearest')
            m[:, j] = gaussian_filter1d(m[:, j], 2.0, mode='nearest')
        r = gear.ribbon(q, m, 0.0032, 0.0010)
        jw = np.zeros((len(q), D.nb), np.float32)
        ja, jb = w[up, c, D.m.i['jaw']], w[dn, c, D.m.i['jaw']]
        x = ln / ln[-1]
        jw[:, D.m.i['jaw']] = ja * np.clip(1 - x * 6, 0, 1) + jb * np.clip(1 - (1 - x) * 6, 0, 1)
        jw[:, D.m.i['head']] = 1 - jw[:, D.m.i['jaw']]
        D.skin(r, 'mask', np.repeat(jw, 6, 0), 'loop')


def over(D, q, n, reach=0.040):
    """살갗의 점 q에서 밖(n)으로 마스크의 겉까지의 길이(마스크가 없는 곳은 0)."""
    if getattr(D, 'mask', None) is None:      # 마스크를 쓰지 않은 사람(tools/troops)
        return np.zeros(len(q))
    V, T = D.mask
    a, e1, e2 = V[T[:, 0]], V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]
    o = np.zeros(len(q))
    for i, (p, d) in enumerate(zip(q - n * 0.004, n)):
        h = np.cross(d, e2)
        det = (e1 * h).sum(1)
        ok = np.abs(det) > 1e-14
        f = np.where(ok, 1 / np.where(ok, det, 1), 0)
        s = p - a
        u = f * (s * h).sum(1)
        c = np.cross(s, e1)
        v = f * (c @ d)
        t = f * (e2 * c).sum(1)
        k = ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 0) & (t < reach)
        if k.any():
            o[i] = max(0.0, t[k].max() - 0.004)
    return o
