"""해안의 땅: 바닷가의 굽이, 언덕과 비탈, 모래사장, 바위 곶. 어디나 높이를 셈할 수 있고, 그것으로 그물과 지도를 만듭니다.

좌표는 게임과 같습니다: x는 오른쪽, z는 바다에서 멀어지는 쪽(바다는 -z, 북동쪽), y는 위. 바닷물의 높이가 0이고 발칸포대 언덕의 꼭대기가 15 m.
곳의 모양은 모두 지어낸 것입니다: 실제 해안이나 부대의 배치가 아닙니다.
"""
import numpy as np
from numba import njit, prange

TOP = 15.0                                   # 언덕 꼭대기(주인의 말: 해수면으로부터 15 m정도)
GUNS = [(-17.906, 1.5, .16), (-6.0, 0.0, .05), (6.0, 0.0, -.05), (17.906, 1.5, -.16)]                      # 발칸 네 대: x, z, 돌아선 만큼. 이웃끼리 꼭 12 m
PAD, PAD_R = .24, 3.15                       # 발칸이 선 자리는 이만큼 돋움(1 m의 모래주머니가 낮게 쏘는 것을 막지 않게)
BLOCK = (0.0, 20.0, 2.5, 2.5, 6.0)            # 신궁포대: 가운데(x, z), 반너비 둘, 높이(5 x 5 x 6 m)
ROAD = [(-420, 62), (-300, 56), (-190, 47), (-110, 42), (-40, 40.5), (30, 41), (90, 43), (160, 50), (250, 66), (340, 92), (460, 128), (640, 190)]      # 뒤의 길(비호가 올 길)
DRIVE = [(-55, 41.2), (-47, 39.2), (-39, 36.6), (-31, 35.0), (-22, 33.4), (-13, 31.3), (-6, 29.9), (0, 29.5), (6, 29.4)]           # 길에서 비탈을 비스듬히 올라 닫힌 문 앞에 닿는 흙길(비호 둘이 이리로 올라옴)
DRIVE_W = 2.4, 5.2                           # 그 반너비: 고른 데까지, 둘레의 땅과 다 이어지는 데까지
FLAT = (2.0, 10.0, 31.0, 18.0, 5.0)          # 꼭대기의 평평한 데: 가운데, 반너비(x, z), 모서리의 둥글기
SHORE = [(-2600, -560), (-1900, -640), (-1420, -620), (-1190, -520), (-1085, -395), (-1010, -270), (-880, -165), (-700, -88), (-520, -42), (-360, -18),
         (-240, -14), (-140, -26), (-70, -39), (-20, -46), (24, -47), (62, -44), (92, -50), (116, -72), (134, -97), (149, -115), (163, -111), (167, -92), (171, -70),
         (184, -51), (210, -38), (244, -31), (290, -30), (350, -36), (430, -40), (520, -48), (660, -78), (860, -150), (1060, -262), (1330, -372), (1800, -470), (2600, -560)]
SPUR = [(28, -1, 14.6, 9.0), (56, -9, 12.6, 8.5), (84, -30, 9.8, 8.0), (108, -55, 7.6, 7.0), (128, -80, 5.6, 6.0), (146, -99, 3.4, 4.5), (158, -109, 1.2, 3.0)]      # 오른쪽의 바위 곶: x, z, 높이, 등마루의 반너비
SHOULDER = [(-26, 8, 14.4, 11.0), (-62, 15, 11.0, 11.0), (-112, 21, 8.2, 12.0), (-180, 31, 6.4, 14.0), (-260, 40, 5.4, 16.0)]                                   # 왼쪽으로 낮아지는 벼랑
HILLS = [(-1290, -400, 300, 62), (-1560, -330, 420, 88), (1440, -170, 420, 74), (1850, -220, 520, 105), (-700, 420, 420, 34), (-1500, 700, 700, 95), (820, 560, 480, 46), (1700, 900, 800, 120), (120, 980, 520, 26)]      # 먼 곶과 야산: x, z, 반지름, 높이


def ramp(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return a + (b - a) * t


def smax(a, b, k):
    """매끈하게 이은 큰 쪽."""
    h = np.clip(.5 + .5 * (a - b) / k, 0, 1)
    return mix(b, a, h) + k * h * (1 - h)


def curve(p, n=12):
    """점들을 지나는 매끈한 줄."""
    p = np.asarray(p, float)
    q = np.concatenate([[2 * p[0] - p[1]], p, [2 * p[-1] - p[-2]]])
    out = []
    for i in range(len(p) - 1):
        a, b, c, d = q[i:i + 4]
        for t in np.arange(n) / n:
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out + [p[-1]])


_T = np.random.default_rng(5).random((64, 64))


def noise(x, z, s, seed=0):
    """값 잡음 0..1(s미터마다 하나)."""
    x, z = np.asarray(x, float) / s + 17.3 * seed, np.asarray(z, float) / s - 9.1 * seed
    i, j = np.floor(x).astype(int), np.floor(z).astype(int)
    u, v = x - i, z - j
    u, v = u * u * u * (u * (u * 6 - 15) + 10), v * v * v * (v * (v * 6 - 15) + 10)

    def at(a, b):
        return _T[(b + 13 * seed) % 64, (a + 29 * seed) % 64]
    return mix(mix(at(i, j), at(i + 1, j), u), mix(at(i, j + 1), at(i + 1, j + 1), u), v)


def fbm(x, z, s, n=4, seed=0):
    a, k, t = 0.0, .5, 0.0
    for o in range(n):
        a = a + k * noise(x * np.cos(o * .7) - z * np.sin(o * .7), x * np.sin(o * .7) + z * np.cos(o * .7), s / 2 ** o, seed + o)
        t += k
        k *= .5
    return a / t


@njit(parallel=True, cache=True, fastmath=True)
def _near(P, x, z):
    """꺾은선까지의 거리, 가장 가까운 토막과 그 안의 자리, 위로 그은 금이 꺾은선을 넘는 횟수."""
    n = len(x)
    D, K, F, C = np.empty(n), np.empty(n, np.int64), np.empty(n), np.zeros(n, np.int64)
    for i in prange(n):
        b, k, f, c = 1e18, 0, 0.0, 0
        for j in range(len(P) - 1):
            ax, az, dx, dz = P[j, 0], P[j, 1], P[j + 1, 0] - P[j, 0], P[j + 1, 1] - P[j, 1]
            t = min(1.0, max(0.0, ((x[i] - ax) * dx + (z[i] - az) * dz) / (dx * dx + dz * dz)))
            r = (x[i] - ax - dx * t) ** 2 + (z[i] - az - dz * t) ** 2
            if r < b:
                b, k, f = r, j, t
            if (ax <= x[i]) != (ax + dx <= x[i]) and az + dz * (x[i] - ax) / dx < z[i]:
                c += 1
        D[i], K[i], F[i], C[i] = np.sqrt(b), k, f, c
    return D, K, F, C


def along(P, x, z):
    """꺾은선까지의 거리와, 가장 가까운 자리의 값들(높이, 반너비). P: (x, z, 값…)."""
    d, k, f, _ = _near(P, x, z)
    return d, P[k, 2:] + (P[k + 1, 2:] - P[k, 2:]) * f[:, None]


class Coast:
    def __init__(self):
        self.shore = curve(SHORE)
        self.spur, self.arm = curve(SPUR, 5), curve(SHOULDER, 5)
        q = curve(ROAD, 8)
        self.road = np.concatenate([q, np.zeros((len(q), 1))], 1)
        self.road[:, 2] = -1e9
        self.drive = None
        y = self.parts(q[:, 0], q[:, 1])[0]                               # (길의 높이: 그 자리의 땅을 고르게 이은 것)
        k = np.exp(-np.linspace(-2, 2, 13) ** 2)
        self.road[:, 2] = np.convolve(np.pad(y, 6, mode='edge'), k / k.sum(), 'valid')
        q = curve(DRIVE, 8)                                               # (문 앞의 길: 큰길의 높이에서 꼭대기까지 고르게 오르고, 두 끝은 부드럽게)
        l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
        a, b = (l[np.argmin(np.abs(q[:, 0] - x))] for x in (-37.0, -5.0))
        t = np.clip((l - a) / (b - a), 0, 1)
        t = np.clip(np.where(t < .2, t * t / .32, np.where(t > .8, 1 - (1 - t) ** 2 / .32, (t - .1) / .8)), 0, 1)
        y = np.minimum(self.parts(q[:, 0], q[:, 1])[0], 11.2)
        y = np.convolve(np.pad(y, 6, mode='edge'), k / k.sum(), 'valid')
        self.drive = np.concatenate([q, (y + (TOP - y) * t)[:, None]], 1)

    def inland(self, x, z):
        """물가까지의 거리: 땅이 +."""
        x, z = np.atleast_1d(np.asarray(x, float)), np.atleast_1d(np.asarray(z, float))
        d, _, _, c = _near(self.shore, x.ravel(), z.ravel())
        return (d * np.where(c % 2 == 1, 1, -1)).reshape(x.shape)

    @staticmethod
    def flat(x, z):
        """꼭대기의 평평한 데까지의 거리(안이 -)와 그쪽 방향."""
        cx, cz, hx, hz, r = FLAT
        qx, qz = np.abs(x - cx) - hx + r, np.abs(z - cz) - hz + r
        d = np.hypot(np.maximum(qx, 0), np.maximum(qz, 0)) + np.minimum(np.maximum(qx, qz), 0) - r
        nx, nz = np.maximum(qx, 0) * np.sign(x - cx), np.maximum(qz, 0) * np.sign(z - cz)
        l = np.maximum(np.hypot(nx, nz), 1e-9)
        return d, nx / l, nz / l

    def parts(self, x, z):
        """높이와, 그것을 이루는 것들."""
        x, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float))
        sh = x.shape
        x, z = x.ravel(), z.ravel()
        d = self.inland(x, z)
        big, mid, fine = fbm(x, z, 60, 4, 1) - .5, fbm(x, z, 14, 4, 2) - .5, fbm(x, z, 3.2, 3, 3) - .5
        # 바닥에서 모래사장으로, 모래 언덕으로, 솔밭으로
        D = d + 5 * big
        b = np.where(D < 0, np.maximum(-7.5, D * .062), .085 * np.minimum(D, 11) + .15 * np.clip(D - 11, 0, 9) + .035 * np.clip(D - 20, 0, 14))
        dune = ramp(26, 44, D) * (2.2 + 3.2 * big + 1.5 * mid) + ramp(60, 260, D) * 2.2 + ramp(260, 900, D) * 3.5
        for hx, hz, hr, hh in HILLS:
            q = np.clip(1 - ((x - hx) ** 2 + (z - hz) ** 2) / hr ** 2, 0, 1)
            dune = dune + hh * q * q * (3 - 2 * q) * (.75 + .5 * fbm(x, z, 130, 3, 9)) * ramp(0, 90, D)
        base = b + dune * ramp(0, 8, D) + ramp(4, 26, D) * mid * .5 + fine * .10 * ramp(-4, 6, D)
        # 길이 지나는 언덕 뒤의 넓은 등
        m = mix(-30, 12.0 * np.exp(-((x / 118) ** 2) ** 1.3 - ((z - 46) / 58) ** 2), ramp(-6, 30, D))
        base = smax(base, m + .5 * mid, 3.0)
        # 발칸포대의 언덕
        e, nx, nz = self.flat(x, z)
        e = e - (1.0 + 3.4 * noise(x, z, 11, 8) + 1.2 * noise(x, z, 4, 9)) * ramp(-1.5, 1.5, e)          # (가장자리는 밖으로 들쭉날쭉)
        front, back = np.clip(-nz, 0, 1), np.clip(nz, 0, 1)
        W = 27 - 8.0 * front - 6 * back                                    # 다 내려가는 데까지
        t = np.maximum(e / W, 0)
        rough = np.clip(e / 6, 0, 1)
        hill = TOP - 12.4 * np.where(t < 1, t * (1.62 - .62 * t), 1 + (t - 1) * .5) + rough * (2.0 * mid + .55 * fine) * (1 - .6 * back)
        # 바위 곶과 낮은 벼랑
        r, v = along(self.spur, x, z)
        crag = 1 - np.abs(2 * fbm(x, z, 11, 4, 4) - 1)                     # 뾰족한 등이 서는 잡음
        o = np.maximum(0, r - v[:, 1] * (.75 + .6 * noise(x, z, 9, 5)))
        spur = v[:, 0] + (crag - .62) * 5.0 * ramp(0, 5, np.maximum(e, 0)) - o * 1.25 + fine * 1.1 * ramp(0, 4, np.maximum(e, 0))
        q, u = along(self.arm, x, z)
        o2 = np.maximum(0, q - u[:, 1] * (.8 + .4 * noise(x, z, 17, 6)))
        land = ramp(-5, 5, z - np.interp(x, self.arm[::-1, 0], self.arm[::-1, 1]))                      # (뒤쪽은 완만하게)
        arm = u[:, 0] + 1.6 * mid * ramp(0, 6, np.maximum(e, 0)) - o2 * (.62 + .5 * noise(x, z, 23, 7)) * mix(1.0, .16, land)
        h = smax(base, arm, 1.2)
        h = smax(h, spur, .8)
        h = smax(h, hill, 1.6)
        # 뒤의 길: 둘레를 반듯하게
        r, v = along(self.road, x, z)
        h = np.where(v[:, 0] > -1e8, mix(h, v[:, 0], ramp(8.5, 4.4, r)), h)
        # 꼭대기는 반듯하게(발밑의 잔 굽이만), 발칸 자리는 조금 돋움
        top = ramp(1.2, -1.2, e)
        h = mix(h, TOP + (fine * .07 + mid * .05) * ramp(0, -3, e), top)
        if self.drive is not None:                                        # 문 앞으로 오르는 흙길: 위쪽은 깎고 아래쪽은 돋움
            r, v = along(self.drive, x, z)
            h = mix(h, v[:, 0] + fine * .05, ramp(DRIVE_W[1], DRIVE_W[0], r) * ramp(3.4, 4.8, along(self.road, x, z)[0]) * ramp(27.4, 28.8, z))      # (큰길과 울타리는 그대로)
        for gx, gz, _ in GUNS:
            g = np.hypot(x - gx, z - gz)
            h = np.where(g < 6.0, mix(h, TOP + PAD * ramp(PAD_R + .85, PAD_R, g), ramp(6.0, 4.6, g)), h)
        rock = np.clip(ramp(-1.0, 1.5, spur - np.maximum(np.maximum(base, arm), hill)) + 0, 0, 1)
        return h.reshape(sh), dict(d=d.reshape(sh), D=D.reshape(sh), e=e.reshape(sh), rock=rock.reshape(sh), big=big.reshape(sh), mid=mid.reshape(sh), fine=fine.reshape(sh), front=front.reshape(sh))

    def height(self, x, z):
        return self.parts(x, z)[0]

    def normal(self, x, z, e=.12):
        gx = (self.height(np.asarray(x) + e, z) - self.height(np.asarray(x) - e, z)) / (2 * e)
        gz = (self.height(x, np.asarray(z) + e) - self.height(x, np.asarray(z) - e)) / (2 * e)
        n = np.stack([-gx, np.ones_like(gx), -gz], -1)
        return n / np.linalg.norm(n, axis=-1, keepdims=True)

    def mesh(self):
        """점과 삼각형: 가까이는 촘촘하게, 멀리는 성기게(들로네라 이음매가 벌어지지 않음)."""
        from scipy.spatial import Delaunay
        rng = np.random.default_rng(8)
        # (칸의 너비, 덮는 네모, 그 안에서 뺄 네모)
        rings = [(.55, (-46, -58, 50, 44)), (1.4, (-120, -74, 176, 84)), (4.0, (-330, -140, 340, 190)), (13.0, (-1020, -430, 1020, 560)), (45.0, (-2600, -760, 2600, 2600))]
        P, cut = [], None
        for i, (s, b) in enumerate(rings):
            X, Z = np.meshgrid(np.arange(b[0], b[2] + s / 2, s), np.arange(b[1], b[3] + s / 2, s))
            X = X + (np.arange(X.shape[0])[:, None] % 2) * s / 2
            p = np.stack([X.ravel(), Z.ravel()], 1)
            if cut is not None:
                k = s * .55
                p = p[~((p[:, 0] > cut[0] - k) & (p[:, 0] < cut[2] + k) & (p[:, 1] > cut[1] - k) & (p[:, 1] < cut[3] + k))]
            e = (p[:, 0] > b[0] + s) & (p[:, 0] < b[2] - s) & (p[:, 1] > b[1] + s) & (p[:, 1] < b[3] - s)
            p[e] += rng.uniform(-.18, .18, (e.sum(), 2)) * s
            P.append(p)
            cut = b
        P = np.concatenate(P)
        h, q = self.parts(P[:, 0], P[:, 1])
        far = np.hypot(P[:, 0], P[:, 1])
        P = P[(q['d'] > -np.maximum(26, far * .12))]                      # (물 밑은 물가 가까이만)
        # 평평한 데의 점은 덜어 냄
        T = Delaunay(P).simplices
        c = P[T].mean(1)
        L = np.linalg.norm(np.roll(P[T], -1, 1) - P[T], axis=2).max(1)
        keep = (self.inland(c[:, 0], c[:, 1]) > -np.maximum(24, np.hypot(c[:, 0], c[:, 1]) * .12)) & (L < 260)
        T = T[keep]
        a = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
        T = T[np.abs(a) > 1e-6]
        a = a[np.abs(a) > 1e-6]
        T[a > 0] = T[a > 0][:, ::-1]                                      # (위에서 볼 때 시계 반대 방향)
        used = np.unique(T)
        re = np.full(len(P), -1)
        re[used] = np.arange(len(used))
        P, T = P[used], re[T]
        v = np.stack([P[:, 0], self.height(P[:, 0], P[:, 1]), P[:, 1]], 1)
        far = np.hypot(P[:, 0], P[:, 1])
        n = self.normal(P[:, 0], P[:, 1])
        for lo, e in ((90, .7), (260, 2.5), (900, 9.0)):                    # (멀리서는 그물의 굵기에 맞춘 기울기)
            w = far > lo
            if w.any():
                n[w] = self.normal(P[w, 0], P[w, 1], e)
        return v, T, n

    # ---- 무엇이 깔렸는지
    def masks(self, x, z, dirt=None):
        """모래, 바위, 흙(다져진 데): 0..1."""
        x, z = np.asarray(x, float), np.asarray(z, float)
        h, q = self.parts(x, z)
        far = np.hypot(x, z)
        n = self.normal(x, z, .35)
        w = far > 200
        if w.any():
            n[w] = self.normal(x[w], z[w], 4.0)
        steep = 1 - n[..., 1]
        s = ramp(5.2, 3.0, h + 1.8 * q['mid'] + 1.6 * q['big']) * ramp(.34, .16, steep) * ramp(70, 40, q['D'] + 24 * q['mid'])
        k = ramp(.20, .36, steep + .22 * q['mid'] + .10 * q['fine'])
        r = np.clip(q['rock'] * ramp(.02, .16, steep + .2 * q['mid']) + k * ramp(2.0, 8.0, np.maximum(q['e'], 0)) * (.35 + .65 * ramp(.2, .9, q['front'])), 0, 1) * ramp(420, 260, far)
        o = np.zeros_like(h) if dirt is None else dirt
        bank = ramp(.12, .30, steep + .3 * q['mid']) * ramp(.4, 3.0, q['e']) * .55 * (1 - r)                # 비탈의 드러난 흙
        return np.clip(s * (1 - r), 0, 1), r, np.clip(np.maximum(o, bank), 0, 1)


if __name__ == '__main__':
    import sys
    import cv2
    G = Coast()
    for nm, b, k in (('far', (-1700, -760, 1700, 900), 560), ('near', (-120, -130, 190, 110), 560)):
        w = int(k)
        hh = int(k * (b[3] - b[1]) / (b[2] - b[0]))
        X, Z = np.meshgrid(np.linspace(b[0], b[2], w), np.linspace(b[1], b[3], hh))
        H = G.height(X, Z)
        s, r, o = G.masks(X.ravel(), Z.ravel())
        s, r, o = s.reshape(H.shape), r.reshape(H.shape), o.reshape(H.shape)
        px = (b[2] - b[0]) / w
        gy, gx = np.gradient(H, px)
        l = np.clip((.55 * -gx * .6 + .8 + .4 * gy) / np.sqrt(1 + gx * gx + gy * gy), .15, 1.4)
        C = np.array([.33, .36, .22]) * np.ones(H.shape + (1,))
        for m, c in ((s, (.80, .72, .55)), (o, (.50, .41, .29)), (r, (.50, .47, .43))):
            C = C * (1 - m[..., None]) + np.array(c) * m[..., None]
        C = C * l[..., None]
        C[H < 0] = np.array([.12, .26, .32]) * (1 + .06 * H[H < 0][:, None])
        for lv in np.arange(1, 15, 1.0):
            e = np.abs(H - lv) < np.hypot(gx, gy) * px * .5
            C[e & (H > 0)] *= .82
        cv2.imwrite(f'{sys.argv[1]}/land_{nm}.png', np.clip(C[..., ::-1] ** (1 / 1.3) * 255, 0, 255).astype(np.uint8))
        print(nm, H.min(), H.max())
    v, t, n = G.mesh()
    print('점', len(v), '삼각형', len(t))
