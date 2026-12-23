"""때와 손때: 먼지가 앉는 곳, 빗물이 흘러내린 자국, 기름이 번진 곳, 밟고 만져 칠이 닳은 곳. 자리와 방향만 보고 정합니다."""
import numpy as np
from numba import njit, prange
import carriage
import gun
import rig
import turret as T


def sm(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


@njit(parallel=True, cache=True, fastmath=True)
def _noise(p, v, f, oct):
    n = v.shape[0]
    o = np.empty(len(p), np.float32)
    for m in prange(len(p)):
        s = 0.0
        a = 1.0
        w = 0.0
        for k in range(oct):
            x, y, z = (p[m, 0] + 7.3 * k) * f * 2 ** k, (p[m, 1] + 7.3 * k) * f * 2 ** k, (p[m, 2] + 7.3 * k) * f * 2 ** k
            i, j, l = int(np.floor(x)), int(np.floor(y)), int(np.floor(z))
            x, y, z = x - i, y - j, z - l
            x, y, z = x * x * (3 - 2 * x), y * y * (3 - 2 * y), z * z * (3 - 2 * z)
            q = 0.0
            for c in range(8):
                a1, b1, c1 = c & 1, c >> 1 & 1, c >> 2 & 1
                q += (x if a1 else 1 - x) * (y if b1 else 1 - y) * (z if c1 else 1 - z) * v[(i + a1) % n, (j + b1) % n, (l + c1) % n]
            s += a * q
            w += a
            a *= 0.55
        o[m] = min(1.0, max(0.0, (s / w - 0.5) * 1.9 + 0.5))
    return o


class Noise:
    """자리마다의 부드러운 잡음(0..1, 평균 0.5쯤)."""

    def __init__(self, seed, n=64):
        self.v = np.random.default_rng(seed).random((n, n, n)).astype(np.float32)

    def rough(self, p, f, oct=4):
        return _noise(np.asarray(p, np.float64), self.v, float(f), oct)


NZ = Noise(5)


def ball(p, c, r):
    """점 c 둘레 r m: 가운데 1, 밖 0."""
    return np.exp(-(((p - np.asarray(c)) / r) ** 2).sum(1))


def dust(P, N, cav, bone, pose):
    """먼지와 진흙 0..1."""
    y = P[:, 1]
    up = sm(0.15, 0.95, N[:, 1])
    down = sm(-0.2, -0.8, N[:, 1])
    n1, n2 = NZ.rough(P, 5.0), NZ.rough(P + 3.1, 17.0)
    crev = 1 - cav
    low = np.isin(bone, [rig.IDX[k] for k in ('base', 'leg_l', 'leg_r', 'foot_l', 'foot_r', 'axle_l', 'axle_r', 'wheel_l', 'wheel_r')])
    d = 0.05 + 0.26 * up * (0.65 + 0.7 * n1) + 0.46 * crev * (0.35 + 0.65 * up) * (0.5 + n2)
    # 발판이 되는 회전대 윗면: 신발에 묻어온 흙
    deck = (bone == rig.IDX['turn']) & (y > 0.745) & (y < 0.80)
    d = d + np.where(deck, up * (0.12 + 0.20 * n1 + 0.30 * crev), 0)
    # 아래쪽일수록 흙이 튐
    h = sm(0.72, 0.03, y)
    d = np.where(low, d + 0.30 * h * (0.5 + 0.6 * n1) + 0.14 * h * down, d)
    # 바퀴 뒤쪽으로 튄 흙
    side = np.where(P[:, 0] >= 0, 1.0, -1.0)
    w = np.stack([side * 1.10, np.full(len(P), 0.40), np.full(len(P), -0.45)], 1)
    q = np.exp(-(((P - w) / np.array([0.35, 0.42, 0.55])) ** 2).sum(1))
    d = np.where(low, d + 0.36 * q * sm(0.42, 0.78, n2 * 0.6 + n1 * 0.4), d)
    # 받침 다리의 발과 견인 고리: 땅에 닿음
    foot = np.isin(bone, [rig.IDX['foot_l'], rig.IDX['foot_r']])
    d = np.where(foot, d + 0.30 * sm(0.14, 0.0, y) + 0.1, d)
    # 닫혀 있던 속은 깨끗함
    d = np.where(pose == 1, d * 0.35, d)
    # 도는 포신 묶음은 손질해 둠
    d = np.where(np.isin(bone, [rig.IDX['rotor']]), d * 0.35, d)
    return np.clip(d, 0, 1)


def oil(P, N, cav, bone):
    """기름과 그을음 0..1(어둡고 번들거림)."""
    n1 = NZ.rough(P + 11.0, 12.0)
    crev = 1 - cav
    o = np.zeros(len(P))
    for c, r, k in (((0.17, gun.TR[0], gun.TR[1]), 0.075, 0.9), ((-0.17, gun.TR[0], gun.TR[1]), 0.075, 0.9), ((0.0, gun.BORE, 0.60), 0.16, 0.55), ((*T.OIL[:1], T.OIL[1] - 0.05, T.OIL[2]), 0.10, 0.8),
                    ((0.214, 1.19, 0.32), 0.09, 0.7), ((0.0, *gun.EQB), 0.10, 0.6), ((0.0, *gun.EQA), 0.09, 0.6), (T.DOOR, 0.05, 0.4)):
        o = np.maximum(o, k * ball(P, c, r))
    for s in (1, -1):
        h = np.array([s * 1.02, carriage.HUB[1], carriage.HUB[2]])
        o = np.maximum(o, 0.7 * ball(P, h, 0.10))
        o = np.maximum(o, 0.7 * ball(P, carriage.polar(0.80, carriage.AZ * s, 0.418), 0.07))
    o = o * sm(0.30, 0.62, n1 * 0.75 + crev * 0.55)
    return np.clip(o, 0, 1)


def hand(P, N, bone, mat, MATS):
    """밟고 만져서 닳는 곳 0..1."""
    n1, n2 = NZ.rough(P + 21.0, 9.0), NZ.rough(P + 27.0, 45.0)
    up = sm(0.6, 0.95, N[:, 1])
    y = P[:, 1]
    deck = (bone == rig.IDX['turn']) & (y > 0.745) & (y < 0.80)
    # 사수가 드나드는 뒤쪽과 발 놓는 자리
    way = np.maximum.reduce([ball(P, (0.02, 0.77, -0.30), 0.30), ball(P, (-0.10, 0.77, -0.80), 0.28), 0.7 * ball(P, (0.0, 0.77, 0.35), 0.22)])
    h = np.where(deck, up * way * (0.25 + 0.60 * n2) * sm(0.25, 0.7, n1), 0)
    # 뚜껑 위와 손잡이
    lid = np.isin(bone, [rig.IDX['lid_%d' % i] for i in range(3)] + [rig.IDX['door']])
    h = np.where(lid, np.maximum(h, 0.22 * n2 * sm(0.35, 0.8, n1)), h)
    grip = bone == rig.IDX['grip']
    h = np.where(grip, np.maximum(h, 0.35 + 0.25 * n2), h)
    # 끄는 틀 위(밟고 다님)와 받침 다리
    low = np.isin(bone, [rig.IDX['base'], rig.IDX['leg_l'], rig.IDX['leg_r']])
    h = np.where(low, np.maximum(h, up * (0.10 + 0.40 * n2) * sm(0.35, 0.8, n1)), h)
    return np.clip(h, 0, 1)


@njit(cache=True)
def _most(out, k, y, x, v):
    for i in range(len(k)):
        if v[i] > out[k[i], y[i], x[i]]:
            out[k[i], y[i], x[i]] = v[i]


def streaks(co, tri, corner, seeds, sn, S, seed=3, step=0.003, scale=1.0):
    """빗물이 흘러내린 자국을 그림에: seeds에서 겉면을 따라 아래로. (연한 자국, 어두운 자국) 두 장.

    corner: 삼각형마다 그림 자리(픽셀, S 기준), 없으면 nan.
    """
    import mesh
    rng = np.random.default_rng(seed)
    s = mesh.scene(co, tri)
    fn = np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]])
    fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-20)[:, None]
    n = len(seeds)
    p, nn = seeds.copy(), sn.copy()
    life = np.clip(rng.gamma(2.0, 0.045, n), 0.03, 0.42)
    dark = rng.random(n) < 0.22
    k = rng.uniform(0.35, 1.0, n)
    drift = rng.normal(0, 0.05, n)
    out = np.zeros((2, S, S), np.float32)
    gone = np.zeros(n)
    live = np.arange(n)
    g = np.array([0, -1.0, 0])
    for it in range(int(0.42 / step)):
        if not len(live):
            break
        N = nn[live]
        t = g - N * (N @ g)[:, None]
        l = np.linalg.norm(t, axis=1)
        side = np.cross(N, g)
        drift[live] = drift[live] * 0.96 + rng.normal(0, 0.035, len(live))
        q = p[live] + t / np.maximum(l, 1e-6)[:, None] * step + side * (drift[live] * step)[:, None]
        r = s.run((q + N * 0.004).astype(np.float32), (-N).astype(np.float32), np.full(len(q), 0.011, np.float32), query='INTERSECT', output=True)
        hit, u, v, tf = r['primID'], r['u'], r['v'], r['tfar']
        ok = (hit >= 0) & (l > 0.35)
        ok[ok] &= (fn[hit[ok]] * N[ok]).sum(1) > 0.55
        gone[live] += step
        ok &= gone[live] < life[live]
        L, h = live[ok], hit[ok]
        p[L] = q[ok] + N[ok] * (0.004 - tf[ok])[:, None]
        nn[L] = fn[h]
        c = corner[h]
        good = np.isfinite(c[:, 0, 0])
        uu, vv = u[ok][good, None], v[ok][good, None]
        c = c[good]
        x = c[:, 0] * (1 - uu - vv) + c[:, 1] * uu + c[:, 2] * vv
        a = (k[L] * (1 - gone[L] / life[L]) ** 0.7 * np.minimum(1, gone[L] / 0.012))[good]
        x = x - 0.5
        i = np.floor(x).astype(int)
        f = x - i
        for dx in (0, 1):
            for dy in (0, 1):
                w = np.abs(1 - dx - f[:, 0]) * np.abs(1 - dy - f[:, 1])
                X, Y = np.clip(i[:, 0] + dx, 0, S - 1), np.clip(i[:, 1] + dy, 0, S - 1)
                _most(out, dark[L][good].astype(np.int64), Y, X, (a * w * 1.6).astype(np.float32))
        live = L
    return np.clip(out, 0, 1)
