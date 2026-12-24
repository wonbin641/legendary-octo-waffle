"""두 사람의 살: 얼굴과 목, 손(관측병), 눈알과 속눈썹. 그리고 얼굴 그림을 칠하는 일(눈썹, 짧은 머리, 수염 자리, 입술).

바탕 그림과 눈썹, 눈동자의 그림은 MakeHuman의 CC0 자료입니다. 얼굴은 LOOK의 값으로 지어낸 것이라 누구의 얼굴도 아닙니다."""
import cv2
import numpy as np
from scipy.interpolate import LinearNDInterpolator, NearestNDInterpolator
from scipy.spatial import cKDTree
import cloth
import gear
import man
from kit import Piece
from poses import unit
from uniform import ramp

SKIN = man.CC0 + 'skins/young_asian_male/young_lightskinned_male_diffuse3.png'
IRIS = man.CC0 + 'eyes/materials/brown_eye.png'
BROW = {'gunner': 'eyebrow008', 'helper': 'eyebrow012'}
# 살빛에 곱할 색, 볕에 탄 정도
TONE = {'gunner': (0.97, 0.955, 0.93), 'helper': (0.93, 0.895, 0.86)}


def head(D):
    V = D.V
    q = V[D.bodyF]
    y, x = q[:, :, 1].mean(1), np.abs(q[:, :, 0]).max(1)
    P, F, W, uv = gear.mapped(D, (y > D.L.neck[1] - 0.075) & (x < 0.16))
    c = np.array([u.mean(0) for u in uv])     # 입속과 눈구멍 속(바탕 그림의 붉은 자리)은 보이지 않으므로 뺌
    k = ~((c[:, 0] < 0.16) & (c[:, 1] > 0.53) & (c[:, 1] < 0.66)) & ~((c[:, 0] > 0.74) & (c[:, 0] < 0.94) & (c[:, 1] < 0.145))
    P, F, W = gear.compact(P, [f for f, q in zip(F, k) if q], W)
    P, F, W, uv = gear.finer(P, F, W, [u for u, q in zip(uv, k) if q], 1)
    p = Piece(P, F, 80)
    c = np.array([P[list(f)].mean(0) for f in F])
    back = (c[:, 2] < 0.004) & (c[:, 1] > D.L.neck[1])       # 귀 뒤는 따로 떼어 성기게(자리를 멀리 옮겨 두면 다른 조각이 됨)
    p.uvc = [u + [10.0 * b, 0] for u, b in zip(uv, back)]
    D.skin(p, 'skin', W, 'face')


def palms(D):
    for e in ('.L', '.R'):
        P, F, W, uv = gear.mapped(D, gear.hand_faces(D, e, 0.085))
        P, F, W, uv = gear.finer(P, F, W, uv, 1)
        p = Piece(P, F, 80)
        p.uvc = uv
        D.skin(p, 'skin', W, 'hand')


def eyes(D):
    """눈알: 볼록한 겉(각막까지)에 안쪽 눈알의 그림 자리를 옮김."""
    P, T, F, FT = man.proxy(man.CC0 + 'eyes/high-poly/high-poly.mhclo', D.m.V)
    F, FT = [list(dict.fromkeys(f)) for f in F], [list(t) for t in FT]
    uvm = np.array([T[t].mean(0) for t in FT])
    shell = (uvm[:, 0] > 0.87) & (uvm[:, 1] < 0.13)
    cen = np.array([P[f].mean(0) for f in F])
    for e, sx in (('.L', 1), ('.R', -1)):
        side = cen[:, 0] * sx > 0
        inner = [i for i in np.nonzero(side & ~shell)[0]]
        outer = [i for i in np.nonzero(side & shell)[0]]
        c = D.m.H[D.m.i['eye' + e]]
        at = {}
        for i in inner:
            for a, t in zip(F[i], FT[i]):
                at[a] = T[t]
        k = np.array(list(at))
        d = P[k] - c
        ang = lambda d: np.stack([d[:, 0], d[:, 1]], 1) / np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-9)[:, None] * np.arctan2(np.hypot(d[:, 0], d[:, 1]), d[:, 2])[:, None]
        front = d[:, 2] > -0.003
        U = np.array([at[a] for a in k])
        f, g = LinearNDInterpolator(ang(d[front]), U[front]), NearestNDInterpolator(ang(d[front]), U[front])
        V2, F2, W2 = gear.compact(P, [tuple(F[i]) for i in outer if len(F[i]) > 2], np.zeros((len(P), 1)))
        V2, F2, _ = gear.subdivide(V2, F2, np.zeros((len(V2), 1)), 1)
        a = ang(V2 - c)
        uv = f(a)
        uv = np.where(np.isfinite(uv), uv, g(a))
        F2 = [q for q in F2 if (V2[list(q), 2] - c[2]).min() > 0.0015]          # 앞쪽만(뒤는 머릿속)
        W = D.one('eye' + e, len(V2))
        p = Piece(V2, F2, 80)
        p.uvc = [uv[list(q)] for q in F2]
        D.skin(p, 'eye', W, 'eye')


def lashes(D):
    """속눈썹: 눈꺼풀 가장자리에서 휘어 나온 가는 올. 그리고 가장자리의 어두운 줄."""
    P, T, F, FT = man.proxy(man.CC0 + 'eyelashes/eyelashes01/eyelashes01.mhclo', D.m.V)
    q = D.V[D.bodyF]
    near = cKDTree(D.V)
    at = {}
    for f, t in zip(F, FT):
        for a, b in zip(f, t):
            at[a] = T[b]
    U = np.array([at.get(i, (0, 0)) for i in range(len(P))])
    # 조각(위아래, 왼쪽 오른쪽)마다: 뿌리 쪽(살에 가까운 줄)과 끝 쪽
    par = np.arange(len(P))
    def root(i):
        while par[i] != i:
            par[i] = par[par[i]]
            i = par[i]
        return i
    for f in F:
        for a in f[1:]:
            par[root(a)] = root(f[0])
    r = np.array([root(i) for i in range(len(P))])
    d, _ = near.query(P)
    rng = np.random.default_rng(4)
    for g in np.unique(r):
        i = np.nonzero(r == g)[0]
        if len(i) < 6:
            continue
        # 그림 자리에서 뿌리-끝 쪽을 찾음: 살과의 거리가 가장 크게 늘어나는 쪽
        A = np.c_[U[i], np.ones(len(i))]
        s = np.linalg.lstsq(A, d[i], rcond=None)[0][:2]
        ax = 0 if abs(s[0]) > abs(s[1]) else 1
        v = U[i, ax] * np.sign(s[ax])
        h = U[i, 1 - ax]
        lo = v < np.median(v)
        o = i[lo][np.argsort(P[i[lo], 0])]
        t = i[~lo][np.argsort(P[i[~lo], 0])]
        x = np.linspace(0.02, 0.98, 46)
        cur = lambda k, q: np.stack([np.interp(q, np.linspace(0, 1, len(k)), P[k][:, c]) for c in range(3)], 1)
        R, E = cur(o, x), cur(t, np.clip(x + rng.normal(0, 0.012, len(x)), 0, 1))
        up = P[i, 1].mean() > D.eye[1]
        ln = 0.80 if up else 0.55
        co, fs = [], []
        for a, b in zip(R, E):
            dv = (b - a) * ln * rng.uniform(0.75, 1.05)
            wd = unit(np.cross(dv, [0, 1.0, 0.2])) * 0.00022
            m = a + dv * 0.55 + np.array([0, -0.0007 if up else 0.0004, 0.0004])
            k = len(co)
            co += [a - wd, a + wd, m + wd * 0.7, m - wd * 0.7, a + dv]
            fs += [(k, k + 1, k + 2, k + 3), (k + 3, k + 2, k + 4), (k + 3, k + 2, k + 1, k)[:0] or (k + 2, k + 1, k, k + 3), (k + 2, k + 3, k + 4)]
        n = len(co)
        _, j = near.query(np.array(co))
        D.skin(Piece(co, fs, 80), 'lash', D.X[j], 'lash')


def items(D):
    """몸의 살을 D.items에 더함."""
    n = len(D.items)
    head(D)
    if D.who == 'helper':
        palms(D)
    eyes(D)
    lashes(D)
    return D.items[n:]


# ================================================================ 얼굴 칠하기
def sample(im, uv):
    """uv(0..1, 위가 1) 자리의 색(두 겹 선형)."""
    h, w = im.shape[:2]
    x, y = uv[:, 0] * w - 0.5, (1 - uv[:, 1]) * h - 0.5
    o = cv2.remap(im, x.astype(np.float32).reshape(-1, 1).reshape(-1, 1), y.astype(np.float32).reshape(-1, 1), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE) if len(x) < 32000 else np.vstack([sample(im, uv[i:i + 30000]) for i in range(0, len(uv), 30000)])
    return o.reshape(len(uv), -1)


def brows(D, P, N, col):
    """눈썹 그림을 살 위로 옮김(P: 픽셀마다의 쉬는 자리, col: 색 0..1)."""
    b = BROW[D.who]
    B, T, F, FT = man.proxy(man.CC0 + 'eyebrows/%s/%s.mhclo' % (b, b), D.m.V)
    im = cv2.imread(man.CC0 + 'eyebrows/%s/%s.png' % (b, b), -1).astype(np.float32) / 255
    tri, tt = [], []
    for f, t in zip(F, FT):
        for i in range(1, len(f) - 1):
            tri.append((f[0], f[i], f[i + 1]))
            tt.append((t[0], t[i], t[i + 1]))
    tri, tt = np.array(tri), np.array(tt)
    near = np.nonzero((np.abs(P[:, 1] - B[:, 1].mean()) < 0.035) & (P[:, 2] > 0.05))[0]
    c = gear.Cover.__new__(gear.Cover)
    c.V, c.F = B, tri
    c.tree = cKDTree(B[tri].mean(1))
    # 가장 가까운 세모와 그 안의 자리
    _, I = c.tree.query(P[near], k=6)
    best = np.full(len(near), 9.0)
    uv = np.zeros((len(near), 2))
    for j in range(6):
        t = I[:, j]
        a, e, g = B[tri[t, 0]], B[tri[t, 1]], B[tri[t, 2]]
        ab, ac, ap = (e - a)[:, :2], (g - a)[:, :2], (P[near] - a)[:, :2]      # 앞에서 본 자리로
        den = ab[:, 0] * ac[:, 1] - ab[:, 1] * ac[:, 0]
        den = np.where(np.abs(den) < 1e-14, 1e-14, den)
        v, w = (ap[:, 0] * ac[:, 1] - ap[:, 1] * ac[:, 0]) / den, (ab[:, 0] * ap[:, 1] - ab[:, 1] * ap[:, 0]) / den
        o = np.maximum(0, np.maximum(np.maximum(-v, -w), v + w - 1))
        k = o < best
        best[k] = o[k]
        uv[k] = ((1 - v - w)[:, None] * T[tt[t, 0]] + v[:, None] * T[tt[t, 1]] + w[:, None] * T[tt[t, 2]])[k]
    ok = best < 1e-3
    a = np.zeros(len(near))
    a[ok] = np.clip(sample(im, uv[ok])[:, 3] * 1.6, 0, 1)
    # 그림에서는 자리와 모양만 빌리고(3 mm로 부드럽게), 털은 한 올씩 새로 그림: 안쪽은 위로, 바깥으로 갈수록 옆으로 누움
    d, j = cKDTree(P[near]).query(P[near], k=60, workers=4)
    w = np.exp(-(d / 0.0013) ** 2)
    a = (a[j] * w).sum(1) / w.sum(1)
    x = np.abs(P[near][:, 0])
    t = np.clip((x - 0.016) / 0.034, 0, 1)
    sx = np.sign(P[near][:, 0])
    f = np.stack([sx * (0.30 + 1.1 * t), 1.0 - 1.35 * t, np.zeros(len(t))], 1)
    rng = np.random.default_rng(31)
    k = ramp(a, 0.10, 0.60)
    st = strands(P[near], N[near], k ** 1.5 * (1 - 0.45 * t), f, rng, 0.0062, 3000 if D.who == 'gunner' else 3600, 0.00013)
    ink = np.array([0.105, 0.080, 0.068])
    m = np.clip(0.34 * k + 0.62 * st * ramp(a, 0.02, 0.30), 0, 0.88)[:, None]
    col[near] = col[near] * (1 - m) + ink * m
    return col


def strands(P, N, dens, flow, rng, length, n, width=0.00016, tree=None):
    """살 위의 짧은 털: 밀도(dens)대로 뿌리를 고르고 flow 쪽으로 누인 가는 줄. -> 픽셀마다의 진하기."""
    tree = tree or cKDTree(P)
    pr = np.clip(dens, 0, 1)
    if pr.sum() <= 0:
        return np.zeros(len(P))
    r = rng.choice(len(P), n, p=pr / pr.sum())
    L = length * rng.uniform(0.6, 1.25, n)
    f = flow[r] + rng.normal(0, 0.22, (n, 3))
    f -= N[r] * (f * N[r]).sum(1, keepdims=True)
    f /= np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-9)
    o = np.zeros(len(P))
    st = np.linspace(0, 1, 9)
    Q = P[r][:, None] + f[:, None] * (L[:, None] * st)[..., None]
    a = (1 - st * 0.75) * rng.uniform(0.5, 1.0, n)[:, None]
    d, i = tree.query(Q.reshape(-1, 3), k=5, distance_upper_bound=0.0012, workers=4)
    w = np.exp(-(np.where(np.isfinite(d), d, 1) / (width * 1.6)) ** 2) * a.reshape(-1, 1)
    k = np.isfinite(d) & (i < len(P))
    np.maximum.at(o, i[k], w[k])
    return o


def paint(D, P, N, uv, eye):
    """살 그림: P, N 픽셀마다의 쉬는 자리와 겉, uv 바탕 그림의 자리, eye: 눈알인 픽셀. -> 색(0..1, sRGB)."""
    from noise import NZ
    nz = lambda q, wave, o=3: 2 * NZ.rough(q + 3.7, 1.0 / wave, o) - 1
    rng = np.random.default_rng(11 if D.who == 'gunner' else 12)
    base = cv2.cvtColor(cv2.imread(SKIN), cv2.COLOR_BGR2RGB).astype(np.float32) / 255
    base = cv2.cvtColor(base, cv2.COLOR_RGB2BGR)[..., ::-1]
    iris = cv2.imread(IRIS, -1)[..., 2::-1].astype(np.float32) / 255
    col = np.zeros((len(P), 3))
    s = ~eye
    col[s] = sample(base, uv[s])
    if eye.any():
        q = np.clip(sample(iris, uv[eye]), 0, 1)
        lum = q.mean(1, keepdims=True)
        sat = np.clip((q.max(1) - q.min(1)) * 3.2 - 0.35, 0, 1)[:, None]           # 눈동자: 붉은 갈색을 짙은 갈색으로
        dark = np.array([0.23, 0.145, 0.095]) * (0.35 + 2.3 * lum)
        white = (0.86 * q + 0.14 * lum) * np.array([0.93, 0.915, 0.90])
        col[eye] = white * (1 - sat) + dark * sat
        col[eye] = np.where(lum < 0.16, np.minimum(col[eye], 0.03 + lum * 0.7), col[eye])
    k, H = D.k, D.m
    e = D.eye
    ex = abs(H.H[H.i['eye.L']][0])
    x, y, z = np.abs(P[:, 0]), P[:, 1] - e[1], P[:, 2]
    tone = np.array(TONE[D.who])
    c = col[s]
    # 바탕 그림의 붉은 기를 조금 빼고 살빛을 맞춤
    lum = (c * [0.30, 0.59, 0.11]).sum(1, keepdims=True)
    c = lum + (c - lum) * 0.90
    # 머리가 난 곳(바탕 그림에서 밝게 칠해진 머리 자리)은 살빛으로 되돌린 뒤 털을 그림
    col[s] = np.clip(c * tone, 0, 1)
    face = s & (P[:, 1] > D.L.neck[1] - 0.10) & (x < 0.13)
    yy = np.where(face, y, 9)
    # 입술: 차분한 색
    m = D.m
    mouth = np.array([0.0, m.H[m.i['oris05']][1] if 'oris05' in m.i else e[1] - 0.075, 0.0])
    r_, g_ = col[:, 0], col[:, 1]
    lip = np.clip(((col[:, 0] - col[:, 1]) - 0.20) / 0.10, 0, 1) * (np.abs(yy + 0.070) < 0.024) * (x < 0.032) * (z > e[2] - 0.02)
    L = (col * [0.30, 0.59, 0.11]).sum(1, keepdims=True)
    calm = L * 0.98 + (np.array([0.70, 0.50, 0.44]) - 0.555) * 0.80
    col = col * (1 - 0.62 * lip[:, None]) + calm * 0.62 * lip[:, None]
    # 볼과 코끝, 귀의 붉은 기
    red = 0.05 * np.exp(-(((x - 0.040) / 0.020) ** 2 + ((yy + 0.038) / 0.018) ** 2)) + 0.06 * np.exp(-((x / 0.014) ** 2 + ((yy + 0.040) / 0.012) ** 2)) * (z > e[2]) + 0.035 * ramp(x, 0.070, 0.082) * face
    col = col * (1 + red[:, None] * np.array([0.35, -0.75, -0.80]))
    # 살결의 얼룩과 잔 점
    if face.any():
        col *= (1 + 0.040 * nz(P, 0.014) + 0.030 * nz(P + 9, 0.0016, 2))[:, None]
    sk = np.nonzero(face)[0]
    tree = cKDTree(P[sk])
    for _ in range(26):
        i = sk[rng.integers(len(sk))]
        if z[i] > 0.05 and yy[i] < 0.03:
            d = np.linalg.norm(P - P[i], axis=1)
            col *= 1 - (rng.uniform(0.10, 0.42) * np.exp(-(d / rng.uniform(0.0003, 0.0008)) ** 2))[:, None]
    # 짧게 깎은 머리: 관자놀이에서 귀 위를 지나 목덜미로
    ear = np.abs(x - 0.083) < 0.02
    line_front = z < 0.088 - 0.35 * np.maximum(0, 0.02 - yy)                  # 관자놀이의 앞선
    side = ramp(yy, -0.004, 0.010) * ramp(-z, -0.090, -0.078) * (x > 0.045)
    burn = ramp(-np.abs(z - 0.070), -0.012, -0.007) * ramp(yy, -0.030, -0.018) * (x > 0.060) * (z > 0.055)      # 귀 앞의 짧은 구레나룻
    nape = ramp(-z, 0.004, 0.020) * ramp(yy, -0.098, -0.060) * ramp(0.075 - x, 0.0, 0.02)
    beh = ramp(-z, -0.012, 0.006) * ramp(yy, -0.052, -0.030)
    hair = np.clip(np.maximum(np.maximum(side, burn), np.maximum(nape, beh)), 0, 1) * face
    # 귀는 뺌: 귀 둘레의 면은 옆으로 튀어나와 있음
    earbone = np.hypot((yy + 0.012) / 0.034, (z - 0.030) / 0.024) < 1.0
    hair = np.where(earbone & (x > 0.070), 0, hair)
    ink = np.array([0.055, 0.046, 0.042])
    shade = hair * (0.80 + 0.12 * nz(P, 0.006))
    col = col * (1 - shade[:, None] * 0.86) + ink * shade[:, None] * 0.86
    flow = np.tile([0.0, -1.0, -0.35], (len(P), 1))
    if len(sk):
        st = strands(P[sk], N[sk], hair[sk] ** 1.2, flow[sk], rng, 0.0050, 30000, tree=tree)
        col[sk] = col[sk] * (1 - 0.70 * st[:, None]) + ink * 0.70 * st[:, None]
        # 면도한 수염 자리: 코밑과 턱
        up = np.exp(-(((x[sk]) / 0.020) ** 2 + ((yy[sk] + 0.060) / 0.007) ** 2))
        ch = np.exp(-((x[sk] / 0.030) ** 2 + ((yy[sk] + 0.100) / 0.018) ** 2))
        b = np.clip(up * 0.9 + ch * 0.75, 0, 1) * (z[sk] > 0.075) * (1 - lip[sk])
        k_ = 0.10 if D.who == 'gunner' else 0.17
        col[sk] = col[sk] * (1 - k_ * b[:, None] * np.array([1.0, 0.86, 0.72]))
        st = strands(P[sk], N[sk], b, flow[sk], rng, 0.0008, 6000, 0.00010, tree)
        col[sk] *= 1 - 0.13 * st[:, None]
    # 눈가: 속눈썹 뿌리의 어두운 선, 눈두덩의 얕은 그늘
    hq = D.m.H[[D.m.i['eye.L'], D.m.i['eye.R']]]
    for h in hq:
        d = np.hypot((P[:, 0] - h[0]) / 0.0165, (P[:, 1] - h[1]) / 0.0085)
        a = np.exp(-((d - 0.92) / 0.16) ** 2) * s * (z > e[2] - 0.03)
        col *= 1 - 0.16 * a[:, None] * np.array([0.7, 1.0, 1.0])
    col = brows(D, P, N, col)
    return np.clip(col, 0, 1)
