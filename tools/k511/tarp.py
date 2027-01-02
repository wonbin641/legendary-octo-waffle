"""천: 짐칸 덮개(살 사이가 처지고 주름진 두꺼운 천, 밑단의 줄과 고리, 뒤 덮개는 말아 올림)와 운전실의 천 지붕."""
from hold import *
from form import *


def noise(x, y, seed=0.0):
    """부드러운 주름: 방향이 다른 물결 몇 개."""
    o = 0.0
    for i, (k, a, w) in enumerate(((3.1, 0.35, 1.0), (4.7, -0.62, 0.8), (7.9, 0.18, 0.5), (11.3, -0.25, 0.35), (17.0, 0.70, 0.2))):
        o = o + w * np.sin(k * (x * np.cos(a) + y * np.sin(a)) + seed * (i + 1.7) + 1.3 * np.sin(0.9 * k * (y * np.cos(a) - x * np.sin(a)) + seed + i))
    return o / 2.85


def outline(n=46):
    """단면을 길이로 고르게 나눈 점들(왼쪽 밑 -> 꼭대기 -> 오른쪽 밑)과 그 법선."""
    P = spline([(x, y, 0) for x, y in HOOP] + [(-x, y, 0) for x, y in HOOP[-2::-1]], 0.02)[:, :2]
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    t = np.linspace(0, L[-1], n)
    P = np.stack([np.interp(t, L, P[:, i]) for i in range(2)], 1)
    d = np.gradient(P, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    return P, np.stack([d[:, 1], -d[:, 0]], 1), t


FOLD = 2.600                                                         # 주름이 퍼져 나가는 높이(천장이 옆으로 꺾이는 곳)


def folds(z, y, seed):
    """살 하나의 꺾인 곳에서 아래로 부채처럼 퍼지는 당김 주름(옆면): +면 밖으로. z는 살에서의 거리."""
    rng = np.random.default_rng(seed)
    dz, dy = np.abs(z), FOLD - y
    r = np.hypot(dz, dy)
    th = np.degrees(np.arctan2(dz, np.maximum(dy, 1e-3)))
    o = np.zeros(np.broadcast(z, y).shape)
    for side in (1, -1):
        k = (z * side >= 0)
        for c in (9, 21, 34, 48, 63, 77):
            c = c + rng.uniform(-4, 4)
            w, h, l = rng.uniform(3.2, 5.5), rng.uniform(0.5, 1.0), rng.uniform(0.45, 0.95)
            bend = 7.0 * np.sin(r * 4.0 + rng.uniform(0, 6))
            o = o + k * h * np.exp(-((th + bend - c) / w) ** 2) * smooth(0.02, 0.14, r) * (1 - smooth(l * 0.55, l, r))
    return o * (y < FOLD + 0.05)


def cargo(b):
    m = 168
    P, N, t = outline(m)
    N = np.where((N * (P - [0, 2.1])).sum(1)[:, None] < 0, -N, N)
    L = t[-1]
    zs = np.unique(np.round(np.concatenate([np.linspace(a, c, 31) for a, c in zip(BOWS[:-1], BOWS[1:])] + [[Z0 - 0.045, Z0 - 0.010, Z0 + 0.04, Z0 + 0.08, Z1 - 0.018, Z1 + 0.012]]), 4))
    BB = np.array([Z0 - 0.045] + BOWS + [Z1 + 0.012])
    top = smooth(2.42, 2.72, P[:, 1])                                    # 천장에서 1, 옆에서 0
    low = smooth(1.95, 1.62, P[:, 1]) if False else 1 - smooth(1.62, 1.95, P[:, 1])      # 밑단에서 1
    sgn = np.sign(P[:, 0])
    G = np.zeros((len(zs), m, 3))
    D = np.zeros((len(zs), m))
    for j_, z in enumerate(zs):
        i = int(np.clip(np.searchsorted(BB, z) - 1, 0, len(BB) - 2))
        span = BB[i + 1] - BB[i]
        u = (z - BB[i]) / span
        sag = max(0.0, 4 * u * (1 - u)) ** 0.85 * min(1.0, span / 0.85)
        d = -sag * (0.050 * top + 0.030 * (1 - top) * (1 - 0.7 * low))
        # (천장의 세로 주름 몇 줄: 살 쪽으로 모임)
        d = d + top * sag * 0.006 * np.sin(P[:, 0] * 23.0 + 3.0 * np.sin(z * 2.3 + P[:, 0] * 2.0))
        for q, zb in enumerate(BOWS):
            if abs(z - zb) < 0.95:
                for sd in (1, -1):
                    k = sgn == sd
                    d = d + k * 0.0150 * folds(z - zb, P[:, 1], 11 * q + (3 if sd > 0 else 57)) * min(1.0, sag * 1.6 + 0.08)
        d = d + 0.0035 * noise(z * 2.2, t * 2.6, 1.0) * (0.25 + 0.75 * sag) + (1 - top) * 0.0018 * noise(z * 9.0, t * 9.0, 2.0)
        # 살에 눌린 자리: 2 cm 폭으로 살짝 솟음
        zb = min(BOWS, key=lambda v: abs(v - z))
        d = d + 0.006 * math.exp(-((z - zb) / 0.022) ** 2) + low * 0.004
        keep = P[:, 1] < 1.740                                         # (짐칸 턱보다 안으로 들어가지 않게)
        d = np.where(keep, np.maximum(d, BX + 0.012 - np.abs(P[:, 0])), d)
        D[j_] = d
        G[j_] = np.column_stack([P + N * d[:, None], np.full(m, z)])
    b.add(sheet(G, flip=_flip(G, N), smooth=70), 'canvas', 'canvas')
    # 속면(성긴 그물)
    from scipy.ndimage import minimum_filter
    Dm = minimum_filter(D, (13, 11), mode='nearest') - 0.006           # (주름의 골보다 안쪽에 있게: 겉면의 뒤가 비치지 않음)
    ri, rj = np.unique(np.append(np.arange(0, len(zs), 5), len(zs) - 1)), np.unique(np.append(np.arange(0, m, 4), m - 1))
    I = np.stack([np.column_stack([P[rj] + N[rj] * Dm[i, rj][:, None], np.full(len(rj), zs[i])]) for i in ri])
    b.add(sheet(I, flip=not _flip(G, N), smooth=70), 'canvas', 'canvas')
    at = lambda z: np.array([np.interp(z, zs, D[:, j]) for j in range(m)])
    def band(z0, z1, h, n=3, keep=None, puck=0.0):
        """천 위에 덧꿰맨 띠."""
        zz = np.linspace(z0, z1, n)
        a = np.array([[(*(P[j] + N[j] * (at(z)[j] + h * (1 if 0 < i < n - 1 else 0.55) + puck * math.sin(t[j] * 46.0 + z * 30.0) * (1 if 0 < i < n - 1 else 0.2)))[:2], z) for j in range(m)] for i, z in enumerate(zz)])
        e0, e1 = a[0].copy(), a[-1].copy()
        e0[:, :2] -= N * 0.010
        e1[:, :2] -= N * 0.010
        a = np.concatenate([e0[None], a, e1[None]])
        b.add(sheet(a, flip=_flip(a, N), smooth=60), 'canvas', 'canvas')
    for z in BOWS[1:-1]:
        band(z - 0.036, z + 0.036, 0.0040)
    band(Z1 - 0.070, Z1 + 0.012, 0.0045)
    band(Z0 - 0.046, Z0 + 0.105, 0.0065, 7, puck=0.0016)
    # 뒤의 테 안쪽으로 접혀 들어간 천
    lip = np.array([[(*(P[j] + N[j] * (D[0, j] - o)), z) for j in range(m)] for z, o in ((Z0 - 0.046, 0.000), (Z0 - 0.052, 0.010), (Z0 - 0.050, 0.090), (Z0 - 0.030, 0.165), (Z0 + 0.010, 0.175))])
    lip[:, :, 1] = np.maximum(lip[:, :, 1], P[:, 1].min())
    b.add(sheet(lip, flip=not _flip(lip, N), smooth=60), 'canvas', 'canvas')
    b.add(sheet(lip + [0, 0, 0.006], flip=_flip(lip, N), smooth=60), 'canvas', 'canvas')
    for s in (1, -1):                                                  # 밑단: 두 겹으로 접혀 박음질한 띠
        j = 0 if s > 0 else -1
        e = G[:, j]
        b.add(solid(loft([[(p[0] + s * q, p[1] + r, p[2]) for q, r in ((-0.003, -0.010), (0.0060, -0.010), (0.0068, 0.020), (0.0060, 0.060), (-0.003, 0.060))] for p in e[::2]], smooth=40)), 'canvas', 'canvas')
        for z in np.linspace(Z0 + 0.12, Z1 - 0.12, 9):
            k = int(np.argmin(np.abs(zs - z)))
            b.add(ring(0.0150, 0.0085, 0.004, 'x', 0.001, 16).at(*(G[k, j] + [s * 0.007, 0.024, z - zs[k]])), 'steel_dark', 'canvas')
        # 덮개를 아래로 당겨 맨 짧은 줄(기둥 자리)
        for z in [(a + c) / 2 for a, c in POSTS]:
            b.add(tube([(s * 1.182, 1.610, z), (s * 1.186, 1.560, z), (s * 1.180, 1.470, z + 0.02)], 0.0045, 6), 'strap', 'canvas')
    # 앞을 막은 천과 창 하나
    inner = P + N * (D[-1] - 0.012)[:, None]
    mm = [(x, max(y, 1.700)) for x, y in inner[::4]]
    M = []
    for k in np.linspace(1.0, 0.0, 7):
        M.append([(x * k, 2.10 + (y - 2.10) * k, Z1 - 0.006 + 0.010 * noise(x * k * 2.2, y * 2.0, 2.0) * (1 - k ** 6)) for x, y in mm])
    M = np.array(M)
    b.add(shell(M, M - [0, 0, 0.004], 60), 'canvas', 'canvas')
    b.add(box(0.900, 0.300, 0.004, 0.001).at(0, 2.190, Z1 + 0.010), 'pane', 'canvas')
    b.add(box(0.900, 0.300, 0.004, 0.001).at(0, 2.190, Z1 - 0.022), 'pane', 'canvas')
    b.add(solid(prism(rrect(0.960, 0.360, 0.03), 0.010, [rrect(0.880, 0.280, 0.02)], b=0.002)).at(0, 2.190, Z1 + 0.011), 'canvas', 'canvas')


def _flip(G, N):
    """그물의 겉이 법선 쪽을 보게 하려면 뒤집어야 하는지."""
    i, j = G.shape[0] // 2, G.shape[1] // 3
    n = np.cross(G[i + 1, j] - G[i, j] if i + 1 < G.shape[0] else G[i, j] - G[i - 1, j], G[i, j + 1] - G[i, j])
    w = np.append(N[j if G.shape[1] == len(N) else j * 4], 0)
    return bool((n * w).sum() < 0)


def cab(b):
    """운전실의 천 지붕: 뒤쪽이 높은 천막 꼴, 옆과 뒤로 늘어진 자락, 뒤창."""
    zs = np.concatenate([[ZB - 0.030, ZB - 0.010], np.linspace(ZB + 0.03, ZW + 0.015, 22), [ZW + 0.050, ZW + 0.058]])
    w = CX - 0.010
    us = np.concatenate([np.linspace(-1, 1, 35)])
    def roof(z):
        return float(np.interp(z, [ZB - 0.03, ZB + 0.02, 0.731, 1.10, 1.45, ZW, ZW + 0.06], [2.395, 2.425, Y_PEAK, Y_PEAK - 0.040, Y_PEAK - 0.078, 2.425, 2.410]))
    def grid(o):
        out = []
        for z in zs:
            row = []
            y = roof(z)
            for u in us:
                a = abs(u)
                edge = 1 - (1 - min(1.0, (1 - a) / 0.16)) ** 2.4 if a > 0.84 else 1.0
                k = math.exp(-((z - 0.731) / 0.05) ** 2)
                sag = 0.022 * (1 - (2 * ((z - 0.731) / (ZW - 0.731)) - 1) ** 2) * (1 - a ** 2) if 0.731 < z < ZW else 0.0
                yy = (2.345 + (y - 2.345) * edge) - sag + 0.0045 * noise(u * 5.0, z * 6.0, 3.0) * (1 - k) * min(1, (1 - a) * 8)
                row.append((u * (w + 0.016) * (1 - o / w), yy - o, z))
            out.append(row)
        return np.array(out)
    b.add(shell(grid(0.0), grid(0.004), 60), 'canvas', 'top')
    for s in (1, -1):                                                  # 옆 자락의 접힌 단
        rows = np.array([[(s * (w + 0.016 + 0.003 * math.sin(z * 31.0) * k + 0.006 * k), 2.352 - 0.070 * k, z) for k in np.linspace(0, 1, 5)] for z in zs[1:]])
        b.add(shell(rows, rows - [s * 0.0045, 0, 0], 60), 'canvas', 'top')
    # 뒤와 뒤 모서리를 덮는 천: 문 뒤에서 돌아 뒤판 위까지
    r = 0.100
    path = [(w + 0.006, ZD0 - 0.008)] + [(w + 0.006 - r + r * math.cos(a), ZB - 0.012 + r - r * math.sin(a)) for a in np.linspace(0, math.pi / 2, 9)] + [(x, ZB - 0.012) for x in np.linspace(w - r - 0.08, 0, 10)]
    path = np.array(path + [(-x, z) for x, z in path[-2::-1]])
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
    t = np.linspace(0, L[-1], 54)
    path = np.stack([np.interp(t, L, path[:, i]) for i in range(2)], 1)
    d = np.gradient(path, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    nn = np.stack([d[:, 1], -d[:, 0]], 1)
    nn = np.where((nn * (path - [0, 1.1])).sum(1)[:, None] < 0, -nn, nn)
    ys = np.linspace(1.800, 2.400, 19)
    def wall(o):
        return np.array([[(p[0] + n[0] * (0.010 * noise(q * 3.0, y * 5.0, 6.0) * math.sin(math.pi * (y - 1.8) / 0.6) - o), y, p[1] + n[1] * (0.010 * noise(q * 3.0, y * 5.0, 6.0) * math.sin(math.pi * (y - 1.8) / 0.6) - o)) for p, n, q in zip(path, nn, t)] for y in ys])
    b.add(shell(wall(0.0), wall(0.0045), 60), 'canvas', 'top')
    b.add(box(0.640, 0.230, 0.004, 0.001).at(0, 2.130, ZB - 0.026), 'pane', 'top')
    b.add(solid(prism(rrect(0.700, 0.290, 0.03), 0.010, [rrect(0.620, 0.210, 0.02)], b=0.002)).at(0, 2.130, ZB - 0.027), 'canvas', 'top')
    for s in (1, -1):
        b.add(join([box(0.030, 0.090, 0.006, 0.002).at(s * x, 1.790, ZB - 0.020) for x in (0.20, 0.55)]), 'strap', 'top')
    # 지붕을 받치는 쇠살(안)
    b.add(tube([(w - 0.02, 1.86, 0.731), (w - 0.02, 2.30, 0.731), (w - 0.12, 2.480, 0.731), (0.0, Y_PEAK - 0.030, 0.731), (-w + 0.12, 2.480, 0.731), (-w + 0.02, 2.30, 0.731), (-w + 0.02, 1.86, 0.731)], 0.0125, 10, bend=0.05), 'fit', 'top')


def build(b):
    cargo(b)
    cab(b)
