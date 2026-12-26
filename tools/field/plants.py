"""나무와 풀: 실물을 찍은 솔가지·잎·풀포기(Poly Haven, CC0)를 가지에 붙여 가까이서 볼 나무를 만들고, 멀리서 쓸 그 옆모습도 찍습니다.

    python plants.py <받은 곳(dl)> <일하는 곳> <나올 곳>

나오는 것: plants.webp(솔가지 받침, 잎가지, 울타리 잎, 풀포기, 나무껍질을 모은 한 장), trees.webp(여섯 나무의 옆모습: 윗줄 빛깔,
아랫줄 겉이 향하는 쪽; 게임의 AirbaseArt.TREE가 읽는 모양 그대로), 일하는 곳에 plants.npz(모양). 나무는 키 1로 지어 놓고 게임이 키웁니다.
"""
import math
import os
import sys
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.join(HERE, '..', 'vulcan'))
W, H = 2048, 1024
# 한 장 안의 칸: x, y, 너비, 높이
CELL = dict(pad1=(0, 0, 512, 512), pad2=(512, 0, 512, 512), twig=(1024, 0, 512, 512), hedge=(1536, 0, 512, 512),
            bark=(0, 512, 256, 512), bark2=(256, 512, 256, 256), leaves=(256, 768, 256, 256),
            tuft1=(512, 512, 256, 256), tuft2=(768, 512, 256, 256), tuft3=(1024, 512, 256, 256), dry1=(512, 768, 256, 256), dry2=(768, 768, 256, 256), dry3=(1024, 768, 256, 256),
            tall=(1280, 512, 384, 512), weed=(1664, 512, 384, 256), weed2=(1664, 768, 384, 256))
MEAN = np.array([.20, .20, .20])          # 풀포기 그림의 가운데 빛깔(게임의 FieldArt.GRASS도 같은 수)
KINDS = ['pine', 'pine', 'pine', 'pine', 'leaf', 'leaf']


# ---------------------------------------------------------------- 그림
def load(c, a):
    c = cv2.cvtColor(cv2.imread(c), cv2.COLOR_BGR2RGB).astype(np.float32) / 255
    m = cv2.imread(a, 0).astype(np.float32) / 255
    if m.shape != c.shape[:2]:
        m = cv2.resize(m, (c.shape[1], c.shape[0]))
    return np.dstack([c, np.clip((m - .35) / .4, 0, 1)])


def crop(im, x, y, w, h, pad=4):
    x0, y0 = max(0, x - pad), max(0, y - pad)
    q = im[y0:y + h + pad, x0:x + w + pad].copy()
    q[..., :3] = bleed(q[..., :3], q[..., 3])
    return q


def parts(im, op, least):
    """따로 떨어진 잎들."""
    m = (im[..., 3] > .5).astype(np.uint8)
    if op:
        m = cv2.morphologyEx(m, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (op, op)))
    k, l, s, _ = cv2.connectedComponentsWithStats(m, connectivity=4)
    o = []
    for i in range(1, k):
        if s[i][4] > least:
            q = im.copy()
            q[..., 3] *= cv2.dilate((l == i).astype(np.uint8), np.ones((3, 3), np.uint8))
            o.append(crop(q, *s[i][:4]))
    return o


def bleed(c, a):
    """빈 곳에도 이웃 빛깔을 번져 둠(줄여 볼 때 테두리가 검거나 희어지지 않게)."""
    from scipy.ndimage import distance_transform_edt
    if not (a > .6).any():
        return c
    i = distance_transform_edt(a < .6, return_distances=False, return_indices=True)
    return c[i[0], i[1]]


class Card:
    """그림 한 칸: 뒤에서 앞으로 붙여 나감."""
    def __init__(self, w, h, k=2):
        self.w, self.h, self.k = w, h, k
        self.im = np.zeros((h * k, w * k, 4), np.float32)

    def put(self, q, x, y, size, ang, tint=(1, 1, 1), root=(.5, 1.0), flip=False):
        """q를 뿌리(root: 조각 안의 자리)가 (x, y)에 오게. size: 조각의 높이(칸의 픽셀), ang: 위에서 시계 방향."""
        k = self.k
        h, w = q.shape[:2]
        s = size * k / h
        c, n = math.cos(ang), math.sin(ang)
        f = -1.0 if flip else 1.0
        M = np.array([[c * s * f, -n * s], [n * s * f, c * s]])
        t = np.array([x * k, y * k]) - M @ np.array([root[0] * w, root[1] * h])
        m3 = np.hstack([M, t[:, None]]).astype(np.float32)
        src = q
        if s < .5:                               # 먼저 줄여 놓고
            z = max(s * 1.6, .1)
            src = cv2.resize(q, None, fx=z, fy=z, interpolation=cv2.INTER_AREA)
            m3 = np.hstack([M / z, t[:, None]]).astype(np.float32)
        P = src.copy()
        P[..., :3] = P[..., :3] * np.array(tint, np.float32) * P[..., 3:]
        o = cv2.warpAffine(P, m3, (self.w * k, self.h * k), flags=cv2.INTER_LINEAR)
        a = o[..., 3:]
        self.im = self.im * (1 - a) + o

    def stick(self, pts, r0, r1, col):
        k = self.k
        p = np.array(pts, float) * k
        for i in range(len(p) - 1):
            r = (r0 + (r1 - r0) * i / max(1, len(p) - 1)) * k
            c = tuple(float(v) for v in col) + (1.0,)
            cv2.line(self.im, tuple(int(v * 16) for v in p[i]), tuple(int(v * 16) for v in p[i + 1]), c, max(1, int(round(2 * r))), cv2.LINE_AA, 4)

    def out(self):
        q = cv2.resize(self.im, (self.w, self.h), interpolation=cv2.INTER_AREA)
        a = np.clip(q[..., 3], 0, 1)
        c = q[..., :3] / np.maximum(a, 1e-4)[..., None]
        return np.dstack([bleed(np.clip(c, 0, 1), a), a])


def pine_pad(sp, rng):
    """솔가지 받침 하나를 위에서 본 것: 가지가 아래 가운데에서 나와 갈라지고 끝마다 솔잎 다발."""
    C = Card(512, 512)
    J = []
    axis = [(256 + 26 * math.sin(t * 2.6), 508 - 430 * t) for t in np.linspace(0, 1, 12)]
    for i in range(13):
        t = .16 + .80 * i / 12
        x, y = np.interp(t, np.linspace(0, 1, 12), [p[0] for p in axis]), np.interp(t, np.linspace(0, 1, 12), [p[1] for p in axis])
        sd = 1 if i % 2 else -1
        a = sd * rng.uniform(.75, 1.15) * (1.1 - .6 * t)
        L = 205 * (1 - t) ** .55 * rng.uniform(.75, 1.05) + 26
        e = (x + math.sin(a) * L, y - math.cos(a) * L)
        J.append(((x, y), e, a))
    G = []
    for (x, y), e, a in J:
        n = max(2, int(math.hypot(e[0] - x, e[1] - y) / 30))
        for j in range(n + 1):
            f = (j + 1) / (n + 1)
            G.append((x + (e[0] - x) * f, y + (e[1] - y) * f, a + rng.normal(0, .55) * (1.3 - .5 * f), f))
    for t in np.linspace(.25, 1, 10):
        G.append((np.interp(t, np.linspace(0, 1, 12), [p[0] for p in axis]), np.interp(t, np.linspace(0, 1, 12), [p[1] for p in axis]), rng.normal(0, .5), t))
    lay = rng.permutation(len(G))
    m = len(G)
    for w, (k0, dark) in enumerate(((0, .40), (1, .66), (2, 1.0))):
        if w == 1:
            C.stick(axis, 4.2, 1.6, (.20, .15, .11))
            for (x, y), e, a in J:
                C.stick([(x, y), ((x + e[0]) / 2 + rng.normal(0, 4), (y + e[1]) / 2 + rng.normal(0, 4)), e], 2.2, 1.1, (.21, .16, .115))
        for i in lay[k0 * m // 3:(k0 + 1) * m // 3] if w else lay:
            x, y, a, f = G[i]
            g = dark * rng.uniform(.86, 1.14)
            C.put(sp[rng.integers(len(sp))], x + rng.normal(0, 6), y + rng.normal(0, 6) + 14, rng.uniform(88, 118), a + rng.normal(0, .2), (g * 1.14, g * 1.30, g * .82), (.5, .93), rng.random() < .5)
    return C.out()


def leaf_twig(lv, rng, n, size, spread, tint):
    """잎가지 하나: 갈라지는 잔가지마다 잎."""
    C = Card(512, 512)
    br = []

    def grow(p, a, l, d):
        q = (p[0] + math.sin(a) * l, p[1] - math.cos(a) * l)
        br.append((p, q, d))
        if d < 3:
            for s in (-1, 1):
                grow((p[0] + (q[0] - p[0]) * rng.uniform(.45, .7), p[1] + (q[1] - p[1]) * rng.uniform(.45, .7)), a + s * rng.uniform(.5, .95), l * rng.uniform(.55, .72), d + 1)
            grow(q, a + rng.normal(0, .25), l * rng.uniform(.6, .75), d + 1)
    grow((256, 510), 0.0, 196 * spread, 0)
    for w, dark in enumerate((.42, .68, 1.0)):
        if w == 1:
            for p, q, d in br:
                C.stick([p, q], 3.4 / (d + 1) + .5, 2.4 / (d + 1) + .4, (.22, .19, .14))
        for i in range(n):
            p, q, d = br[rng.integers(len(br))]
            if d == 0 and rng.random() < .7:
                continue
            f = rng.random()
            x, y = p[0] + (q[0] - p[0]) * f + rng.normal(0, 7), p[1] + (q[1] - p[1]) * f + rng.normal(0, 7)
            a = math.atan2(q[0] - p[0], -(q[1] - p[1])) + rng.choice([-1, 1]) * rng.uniform(.3, 1.4)
            g = dark * rng.uniform(.80, 1.18)
            C.put(lv[rng.integers(len(lv))], x, y, size * rng.uniform(.75, 1.2), a, (g * tint[0], g * tint[1], g * tint[2]), (.5, .98), rng.random() < .5)
    return C.out()


def fan(bl, rng, w, h, n, tall, wide, tint=(1, 1, 1), size=1.0):
    """한자리에서 부챗살로 벌어진 풀잎."""
    C = Card(w, h)
    for i in range(n):
        d = .5 + .5 * i / n
        g = d * rng.uniform(.85, 1.15)
        a = rng.normal(0, wide)
        C.put(bl[rng.integers(len(bl))], w / 2 + rng.normal(0, w * .06), h * .995, h * tall * rng.uniform(.55, 1.0) * size, a, (g * tint[0], g * tint[1], g * tint[2]), (.5, 1.0), rng.random() < .5)
    return C.out()


def upright(q):
    """잎을 세움: 긴 쪽이 위아래로, 넓은 쪽(뿌리)이 아래로."""
    ys, xs = np.nonzero(q[..., 3] > .5)
    p = np.stack([xs, ys], 1).astype(float)
    c = p.mean(0)
    w, v = np.linalg.eigh(np.cov((p - c).T))
    a = math.atan2(v[0, 1], v[1, 1])
    h = int(math.hypot(*q.shape[:2])) + 4
    M = cv2.getRotationMatrix2D((float(c[0]), float(c[1])), -math.degrees(a), 1.0)
    M[:, 2] += [h / 2 - c[0], h / 2 - c[1]]
    P = q.copy()
    P[..., :3] *= P[..., 3:]
    o = cv2.warpAffine(P, M, (h, h))
    y, x = np.nonzero(o[..., 3] > .3)
    o = o[y.min():y.max() + 1, x.min():x.max() + 1]
    o[..., :3] /= np.maximum(o[..., 3:], 1e-3)
    return o


def pictures(dl):
    P, M = dl + '/plants/', dl + '/models/'

    def diff(n):
        import glob
        return sorted(glob.glob(f'{M}{n}/**/*diff*', recursive=True))[0]
    rng = np.random.default_rng(7)
    pt = load(P + 'pine_tree_01/twig_diff.jpg', P + 'pine_tree_01/twig_alpha.png')
    s1, s2 = crop(pt, 36, 45, 189, 408), crop(pt, 667, 350, 292, 180)
    s2 = np.rot90(s2, 1).copy()                       # (뿌리가 왼쪽인 것을 아래로)
    sp = [s1[:int(s1.shape[0] * .80)], s2]
    lv = [upright(q) for q in parts(load(P + 'tree_small_02/leaves_diff.jpg', P + 'tree_small_02/leaves_alpha.png'), 13, 2500) if q.shape[0] < 220 and q.shape[1] < 260]
    gm = load(diff('grass_medium_01'), P + 'grass_medium_01/Alpha.png')
    gd = load(P + 'grass_medium_01/dry_diff.jpg', P + 'grass_medium_01/Alpha.png')
    boxes = [(203, 762, 318, 150), (588, 768, 330, 114), (20, 896, 178, 126), (246, 911, 266, 112), (612, 900, 190, 122)]
    b2, d2 = load(diff('grass_medium_02'), P + 'grass_medium_02/Alpha.png'), load(P + 'grass_medium_02/dry_diff.jpg', P + 'grass_medium_02/Alpha.png')
    bl = [crop(b2, *b) for b in ((880, 24, 123, 1000), (33, 17, 144, 970), (152, 169, 154, 826), (687, 176, 161, 739), (461, 58, 166, 723))]
    bd = [crop(d2, *b) for b in ((880, 24, 123, 1000), (33, 17, 144, 970), (152, 169, 154, 826), (687, 176, 161, 739), (461, 58, 166, 723))]
    dl_ = load(diff('dandelion_01'), P + 'dandelion_01/Alpha.png')
    da = [upright(crop(dl_, 23, 227, 150, 724)), upright(crop(dl_, 201, 189, 210, 627))]
    wd = load(diff('weed_plant_02'), P + 'weed_plant_02/Alpha.png')
    wl = [upright(crop(wd, *b)) for b in ((146, 500, 600, 297), (270, 0, 420, 270), (768, 164, 256, 400))]
    A = np.zeros((H, W, 4), np.float32)

    def cell(n, im):
        x, y, w, h = CELL[n]
        A[y:y + h, x:x + w] = im if im.shape[:2] == (h, w) else cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)
    cell('pad1', pine_pad(sp, np.random.default_rng(1)))
    cell('pad2', pine_pad(sp, np.random.default_rng(2)))
    cell('twig', leaf_twig(lv, np.random.default_rng(3), 210, 50, 1.0, (1.04, .90, .70)))
    cell('hedge', leaf_twig(lv, np.random.default_rng(4), 330, 34, 1.0, (.98, .92, .68)))
    # 빈틈없이 잎으로 찬 칸(울타리 나무의 속): 이어 붙여도 되게 가장자리를 넘어온 것은 맞은편에도
    r, C = np.random.default_rng(12), Card(256, 256)
    C.im[...] = (.05, .065, .03, 1)
    for i in range(760):
        x, y, a, g = r.uniform(0, 256), r.uniform(0, 256), r.uniform(0, 6.28), .30 + .62 * i / 760
        k, z = r.integers(len(lv)), 30 * r.uniform(.8, 1.2)
        for dx in (-256, 0, 256):
            for dy in (-256, 0, 256):
                if -30 < x + dx < 286 and -30 < y + dy < 286:
                    C.put(lv[k], x + dx, y + dy, z, a, (g * .98, g * .92, g * .68), (.5, .5))
    cell('leaves', C.out())
    for i, n in enumerate(('tuft1', 'tuft2', 'tuft3')):
        for k, (src, nm, tn) in enumerate(((gm, n, (.98, .98, .92)), (gd, 'dry' + n[-1], (.93, .95, .90)))):
            C = Card(256, 256)
            r = np.random.default_rng(50 + i)
            for j in range(9):
                q = crop(src, *boxes[r.integers(5)], pad=2)
                g = .55 + .45 * j / 8
                C.put(q, 128 + r.normal(0, 30) * (1.2 - j / 9), 256, r.uniform(120, 205) * (1.1 if j < 5 else .9), r.normal(0, .12), (g * tn[0], g * tn[1], g * tn[2]), (.5, .97), r.random() < .5)
            # 풀포기의 빛깔은 게임이 그 자리 땅의 빛깔로 정함: 여기서는 가운데 값을 MEAN으로 맞춰 둠
            q = C.out()
            l = np.where(q[..., :3] <= .04045, q[..., :3] / 12.92, ((q[..., :3] + .055) / 1.055) ** 2.4)
            # (위아래로도 고르게: 뿌리는 허옇고 잎은 어두워, 그냥 두면 멀리서 땅보다 어두운 덩이로 보임. 빛깔의 치우침은 조금만 남김)
            from scipy.ndimage import gaussian_filter1d
            l = l / ((l * q[..., 3:]).sum((0, 1)) / q[..., 3].sum())
            y = l @ np.array([.2126, .7152, .0722])
            l = (l / np.maximum(y, 1e-3)[..., None]) ** .30
            wy, ws = gaussian_filter1d((y * q[..., 3]).sum(1), 14), gaussian_filter1d(q[..., 3].sum(1), 14)
            y = (y / np.maximum(wy / np.maximum(ws, 1e-3), .05)[:, None]) ** .80
            l = l * y[..., None]
            l = np.clip(l / ((l * q[..., 3:]).sum((0, 1)) / q[..., 3].sum()) * MEAN, 0, 1)
            e = np.minimum(np.arange(256), 255 - np.arange(256))
            q[..., 3] *= np.clip((e - 2) / 5.0, 0, 1)[None, :] * np.clip((np.arange(256) - 2) / 5.0, 0, 1)[:, None]
            cell(nm, np.dstack([np.where(l <= .0031308, l * 12.92, 1.055 * np.maximum(l, 1e-9) ** (1 / 2.4) - .055).astype(np.float32), q[..., 3]]))
    cell('tall', fan(bd + bl[:2], np.random.default_rng(8), 384, 512, 34, .98, .20, (.98, 1.0, .86)))
    cell('weed', fan(da, np.random.default_rng(9), 384, 256, 12, .92, .75, (1.30, 1.30, 1.6)))
    cell('weed2', fan(wl, np.random.default_rng(10), 384, 256, 9, .90, .62, (1.45, 1.40, 1.5)))
    for n, f, x in (('bark', 'pine_tree_01/bark_diff.jpg', 0), ('bark2', 'searsia_burchellii/Diffuse.jpg', 674)):
        b = cv2.cvtColor(cv2.imread(P + f), cv2.COLOR_BGR2RGB).astype(np.float32) / 255
        q = b[:1024, x:x + 512] if n == 'bark' else b[330:1020, x:x + 336]
        q = q / q.mean((0, 1)) * np.array([.44, .40, .36], np.float32)         # (빛깔은 점의 색이 정함)
        h = CELL[n][3]
        cell(n, np.dstack([np.clip(cv2.resize(q, (256, h), interpolation=cv2.INTER_AREA), 0, 1), np.ones((h, 256), np.float32)]))
    return A


# ---------------------------------------------------------------- 모양
class Mesh:
    def __init__(self):
        self.v, self.n, self.t, self.c = [], [], [], []

    def tri(self, v, n, t, c):
        self.v.append(np.asarray(v, float).reshape(-1, 3, 3))
        self.n.append(np.asarray(n, float).reshape(-1, 3, 3))
        self.t.append(np.asarray(t, float).reshape(-1, 3, 2))
        self.c.append(np.asarray(c, float).reshape(-1, 3, 4))

    def done(self):
        return [np.concatenate(q) for q in (self.v, self.n, self.t, self.c)]


def uvc(n, s, t):
    """칸 안의 자리(0..1, t는 위가 1)를 그림의 자리로. 가장자리에서 조금 안쪽."""
    x, y, w, h = CELL[n]
    e = 2.5
    return np.stack([(x + e + (w - 2 * e) * np.asarray(s)) / W, (y + e + (h - 2 * e) * (1 - np.asarray(t))) / H], -1)


def limb(M, pts, r0, r1, cell, c0, c1, n=8, span=.18, sway=(0, 0)):
    """줄기와 가지: 껍질 그림을 거울처럼 되돌려 이음매를 없앰."""
    p = np.array(pts, float)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    d = np.gradient(p, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    u = np.cross(d[0], [0, 0, 1.0])
    if np.linalg.norm(u) < .1:
        u = np.cross(d[0], [1.0, 0, 0])
    a = np.arange(n + 1) / n * 2 * math.pi
    R, N, T, C = [], [], [], []
    for i in range(len(p)):
        u = u - d[i] * (u @ d[i])
        u /= np.linalg.norm(u)
        w = np.cross(d[i], u)
        f = L[i] / L[-1]
        r = r0 + (r1 - r0) * f
        nn = np.cos(a)[:, None] * u + np.sin(a)[:, None] * w
        R.append(p[i] + r * nn)
        N.append(nn)
        s = 1 - np.abs(1 - 2 * a / (2 * math.pi))
        v = L[i] / span
        v = 1 - abs(1 - (v % 2))
        T.append(uvc(cell, s, np.full(n + 1, v)))
        C.append(np.tile([*(np.array(c0) + (np.array(c1) - c0) * f), sway[0] + (sway[1] - sway[0]) * f], (n + 1, 1)))
    R, N, T, C = map(np.array, (R, N, T, C))
    for i in range(len(p) - 1):
        for j in range(n):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            for t in ((0, 1, 2), (0, 2, 3)):
                ix = [q[k] for k in t]
                v = [R[k] for k in ix]
                nn = np.cross(v[1] - v[0], v[2] - v[0])
                if nn @ N[ix[0]] < 0:
                    ix = ix[::-1]
                M.tri([R[k] for k in ix], [N[k] for k in ix], [T[k] for k in ix], [C[k] for k in ix])


def card(M, o, up, side, w, h, cell, nrm, col, sway, bow=.10, div=2):
    """잎 카드 하나: 뿌리 o에서 up 쪽으로. bow: 가운데가 솟고 끝이 처지는 만큼. nrm(p): 그 자리의 법선, col(p): 빛깔."""
    up, side = up / np.linalg.norm(up), side / np.linalg.norm(side)
    f = np.cross(side, up)
    g = np.linspace(0, 1, div + 1)
    P, T = {}, {}
    for i, s in enumerate(g):
        for j, t in enumerate(g):
            b = bow * (1 - (2 * s - 1) ** 2 - .9 * t * t)
            P[i, j] = o + side * (s - .5) * w + up * t * h + f * b * h
            T[i, j] = uvc(cell, s, t)
    for i in range(div):
        for j in range(div):
            for q in (((i, j), (i + 1, j), (i + 1, j + 1)), ((i, j), (i + 1, j + 1), (i, j + 1))):
                p = [P[k] for k in q]
                M.tri(p, [nrm(x) for x in p], [T[k] for k in q], [[*col(x), sway * (.4 + .6 * k[1] / div)] for x, k in zip(p, q)])


def unit(v):
    return v / max(1e-9, np.linalg.norm(v))


def pine(seed):
    """소나무: 곧지 않은 긴 줄기, 위쪽 절반에 층층이 펼친 가지 받침. 키 1."""
    r = np.random.default_rng(seed)
    M = Mesh()
    lean, bend, ph = r.uniform(-.05, .05, 2), r.uniform(-.022, .022, 2), r.uniform(0, 6, 2)
    tr = lambda t: np.array([lean[0] * t * t + bend[0] * math.sin(t * 5 + ph[0]) - bend[0] * math.sin(ph[0]), t * .93, lean[1] * t * t + bend[1] * math.sin(t * 5 + ph[1]) - bend[1] * math.sin(ph[1])])
    B0, B1 = np.array([.50, .42, .36]), np.array([.92, .56, .36])
    R0 = .0165
    limb(M, [tr(t) for t in np.linspace(0, 1, 15)], R0, R0 * .22, 'bark', B0, B1, 9, .19, (0, .25))
    limb(M, [tr(0) + [0, -.012, 0], tr(.012), tr(.04)], R0 * 1.75, R0 * .99, 'bark', B0 * .8, B0, 9, .19)
    n = int(r.integers(15, 19))
    lo = r.uniform(.42, .50)
    pads, twigs = [], []
    a0 = r.uniform(0, 6.28)
    for i in range(n):
        t = lo + (1 - lo) * (i + r.uniform(.1, .8)) / n
        o = tr(min(t, .985))
        a = a0 + i * 2.4 + r.uniform(-.4, .4)
        q = (t - lo) / (1 - lo)
        reach = .205 * math.sqrt(max(.05, 1.02 - q)) * r.uniform(.60, 1.05) * (.6 if i < 2 else 1)
        dr = np.array([math.cos(a), 0, math.sin(a)])
        e = o + dr * reach + [0, r.uniform(.004, .045) + .03 * q, 0]
        m = o + dr * reach * .5 + [0, r.uniform(-.012, .006), 0]
        side = np.cross(dr, [0, 1, 0]) * r.normal(0, .02)
        pt = [o, o * .75 + m * .25 + side * .3, m + side, (m + e) / 2 + side * .8 + [0, .004, 0], e]
        limb(M, pt, R0 * (.34 - .14 * q), R0 * .07, 'bark', B1 * .72, B1 * .60, 6, .19, (.1, .6))
        k = 2 + int(reach > .1) + int(reach > .15)
        for j in range(k):
            f = .42 + .60 * j / max(1, k - 1)
            c = o + (e - o) * min(f, 1.02) + [r.normal(0, .010), .006 + r.uniform(0, .008), r.normal(0, .010)]
            pads.append((c, r.uniform(.050, .070) * (1.12 - .35 * abs(f - .8)), a))
    pads.append((tr(1.0) + [0, .012, 0], .052, 0.0))
    pads.append((tr(.95) + [.02, .012, .01], .056, 2.0))
    C = np.array([p[0] for p in pads])
    mid = C.mean(0)
    span = np.linalg.norm(C - mid, axis=1).max()
    for c, R, a in pads:
        def nrm(x):
            return unit(unit((x - c) * [1, 1.6, 1]) * .50 + (x - mid) / span * [.6, .4, .6] + [0, .62, 0])

        def col(x):
            u = np.clip((x[1] - c[1]) / (R * .55) * .5 + .5, 0, 1)
            out = np.clip(np.linalg.norm((x - mid) / span) * 1.1, 0, 1)
            over = np.exp(-np.maximum(0, ((C - x)[:, 1] - .02)) * 18) if False else 1.0
            g = (.36 + .64 * u ** .8) * (.62 + .38 * out) * over
            return np.array([1.0, 1.0, .96]) * g
        for j in range(7):
            b = a + j * 2 * math.pi / 7 + r.uniform(-.3, .3)
            d = np.array([math.cos(b), r.uniform(-.05, .42), math.sin(b)])
            s = np.cross(d, [0, 1.0, 0]) + r.normal(0, .22, 3)
            h = R * r.uniform(1.35, 1.75)
            card(M, c - unit(d) * h * .30 + [0, r.uniform(-.004, .012), 0], unit(d), s, h * 1.0, h, 'pad1' if r.random() < .5 else 'pad2', nrm, col, .8, .14)
        for j in range(2):                          # 옆에서 볼 때의 두께
            b = r.uniform(0, 6.28)
            d = np.array([math.cos(b) * .55, 1.0, math.sin(b) * .55])
            h = R * r.uniform(1.0, 1.3)
            card(M, c - [0, R * .22, 0], unit(d), np.cross(d, [math.cos(b + .6), 0, math.sin(b + .6)]) + r.normal(0, .1, 3), h * 1.25, h, 'pad2', nrm, col, .8, .05, 1)
    return M.done()


def leafy(seed):
    """넓은잎나무: 낮게 갈라져 둥글게 퍼진 나무. 키 1."""
    r = np.random.default_rng(seed)
    M = Mesh()
    B0, B1 = np.array([.54, .50, .44]), np.array([.50, .46, .40])
    lean = r.uniform(-.04, .04, 2)
    F = r.uniform(.26, .32)
    base = [np.array([lean[0] * t * t, F * t, lean[1] * t * t]) for t in np.linspace(0, 1, 5)]
    limb(M, base, .0235, .0175, 'bark2', B0, B1, 9, .22)
    limb(M, [base[0] + [0, -.012, 0], [0, .012, 0], [0, .045, 0]], .038, .0232, 'bark2', B0 * .85, B0, 9, .22)
    top = base[-1]
    cl = []
    n = 6
    for i in range(n):
        a = i * 2 * math.pi / n + r.uniform(-.35, .35)
        rise = r.uniform(.24, .50) if i else .56
        out = r.uniform(.11, .17) if i else .02
        e = top + [math.cos(a) * out, rise, math.sin(a) * out]
        m = top + (e - top) * .5 + np.array([math.cos(a), 0, math.sin(a)]) * out * .22
        pt = [top - [0, .012, 0], top + (m - top) * .45 + [0, .01, 0], m, (m + e) / 2 + r.normal(0, .008, 3), e]
        limb(M, pt, .0125, .0030, 'bark2', B1, B1 * .85, 7, .22, (0, .5))
        for j in range(5):
            f = r.uniform(.35, 1.0)
            o = top + (e - top) * f + (m - (top + e) / 2) * (1 - abs(2 * f - 1))
            b = a + r.normal(0, 1.0)
            l = r.uniform(.05, .11)
            q = o + [math.cos(b) * l, r.uniform(-.01, .07), math.sin(b) * l]
            limb(M, [o, (o + q) / 2 + [0, .008, 0], q], .0040, .0014, 'bark2', B1 * .85, B1 * .75, 5, .22, (.3, .7))
            cl.append((q, r.uniform(.050, .072)))
        cl.append((e + [0, .012, 0], r.uniform(.055, .070)))
    C = np.array([c for c, _ in cl])
    mid = C.mean(0) - [0, .03, 0]
    span = np.linalg.norm(C - mid, axis=1).max()
    for c, R in cl:
        def nrm(x):
            return unit(unit(x - c) * .45 + (x - mid) / span * .75 + [0, .35, 0])

        def col(x):
            q = (x - mid) / span
            g = .34 + .66 * np.clip(.42 + .55 * q[1] + .35 * np.linalg.norm(q), 0, 1)
            return np.array([1.0, 1.0, .95]) * g
        for j in range(9):
            d = unit(r.normal(size=3) + [0, .30, 0] + (c - mid) / span * .5)
            s = np.cross(d, unit(r.normal(size=3)))
            h = R * r.uniform(1.35, 1.8)
            card(M, c - d * h * .18, d, s, h * 1.05, h, 'twig', nrm, col, .8, .12, 2 if j < 6 else 1)
    return M.done()


def hedge(seed):
    """다듬은 울타리 나무 한 토막: 1.2 x 0.75 x 0.95 m. 잎으로 찬 속과, 겉에 삐죽삐죽 나온 잎가지."""
    r = np.random.default_rng(seed)
    M = Mesh()
    X, Z, Y = .57, .30, .80
    n = 5
    g = np.linspace(-1, 1, n)

    def body(a, b, ax):                      # 속: 살짝 울퉁불퉁한 네모
        p = {'z': [a * X, (b + 1) / 2 * Y, Z], 'Z': [-a * X, (b + 1) / 2 * Y, -Z], 'x': [X, (b + 1) / 2 * Y, -a * Z], 'X': [-X, (b + 1) / 2 * Y, a * Z], 'y': [a * X, Y, -b * Z]}[ax]
        p = np.array(p, float)
        s = 1 + .05 * math.sin(p[0] * 9 + seed) * math.cos(p[1] * 7) + .04 * math.sin(p[2] * 11 + p[1] * 5)
        return p * [1, 1 + .05 * math.sin(p[0] * 7 + seed * 2), s]
    for ax, nn, wu, wv in (('z', (0, .25, 1), X, Y / 2), ('Z', (0, .25, -1), X, Y / 2), ('x', (1, .25, 0), Z, Y / 2), ('X', (-1, .25, 0), Z, Y / 2), ('y', (0, 1, 0), X, Z)):
        nn = unit(np.array(nn, float))
        for i in range(n - 1):
            for j in range(n - 1):
                c = [(g[i], g[j]), (g[i + 1], g[j]), (g[i + 1], g[j + 1]), (g[i], g[j + 1])]
                p = [body(*k, ax) for k in c]
                t = [uvc('leaves', (k[0] + 1) / 2 * min(1, wu / .5), (k[1] + 1) / 2 * min(1, wv / .5)) for k in c]
                k = [[*(np.array([1, 1, .96]) * (.42 + .58 * min(1, max(0, q[1]) / Y) ** .8)), .02] for q in p]
                for q in ((0, 1, 2), (0, 2, 3)):
                    M.tri([p[k_] for k_ in q], [nn] * 3, [t[k_] for k_ in q], [k[k_] for k_ in q])
    F = [((0, 0, 1), 15, (X, Y), 'z', Z), ((0, 0, -1), 15, (X, Y), 'z', -Z), ((1, 0, 0), 5, (Z, Y), 'x', X), ((-1, 0, 0), 5, (Z, Y), 'x', -X), ((0, 1, 0), 18, (X, Z), 'y', Y)]
    for n_, c, (a, h), ax, o in F:
        nn = np.array(n_, float)
        for i in range(c):
            u = r.uniform(-1, 1)
            w = (i + r.uniform(0, 1)) / c
            p = {'z': [u * a, .02 + w * (h - .06), o], 'x': [o, .02 + w * (h - .06), u * a], 'y': [(2 * w - 1) * a, o - .02, u * h]}[ax]
            up = unit(np.array([0, 1.0, 0]) * (ax != 'y') + nn * r.uniform(.25, .7) + r.normal(0, .38, 3))
            s = np.cross(up, nn) + r.normal(0, .25, 3)
            z = r.uniform(.24, .34)
            q = np.array(p, float)

            def nrm(x, nn=nn):
                return unit(nn * .8 + [0, .5, 0] + r.normal(0, .05, 3))

            def col(x):
                return np.array([1, 1, .96]) * (.46 + .60 * np.clip(x[1] / Y, 0, 1))
            card(M, q - up * z * .35 - nn * .02, up, s, z, z, 'hedge', nrm, col, .10, .08, 1)
    return M.done()


def fit(m):
    """키 .985, 너비 .49 안에 들게(멀리서 쓸 그림의 칸이 그만함)."""
    v = m[0]
    k = min(.985 / v[..., 1].max(), .245 / np.abs(v[..., [0, 2]]).max())
    m[0] = v * [k, .985 / v[..., 1].max(), k]
    return m


# ---------------------------------------------------------------- 풀이 나는 자리
def grow(G, cov, boxes, trees, M=1024, bare=()):
    """풀의 지도(M x M): R 얼마나 빽빽한지, G 얼마나 제멋대로인지(벽과 울타리와 나무 밑: 키 큰 풀과 잡초).
    게임이 풀포기를 흩어 놓을 때 이 지도를 보고, 땅의 높이는 land(512 x 512, 반 정밀도)에서 읽습니다."""
    from scipy.ndimage import distance_transform_edt, gaussian_filter
    BOX, N = 180.0, cov.shape[0]
    c = (np.arange(M) + .5) / M * 2 * BOX - BOX
    X, Z = np.meshgrid(c, c)
    k = N // M
    cv = cov.reshape(M, k, M, k, 4)
    d = np.ones((M, M), np.float32)
    for ch, lim in ((0, -.10), (1, -.10), (3, -.10), (2, .10)):
        d[cv[..., ch].max((1, 3)) > lim] = 0
    a = np.abs(X)
    d[((Z > -136) & (Z < np.where(a < 56, -100.5, -68.5)) & (a < 176)) | ((Z > -66.5) & (Z < -2.5) & (a > 61.5)) | (np.abs(Z + 145) < 10.6) | (np.abs(Z - 66) < 3.7)] = 0
    for cx, cz, R in G.craters:
        q = np.hypot(X - cx, Z - cz) / R
        d *= np.clip((q - 1.0) / .8, 0, 1)
    ridge = np.hypot(np.maximum(0, a - 21), Z)
    d *= np.clip((ridge - 10.5) / 5, 0, 1)
    px = lambda v: (v + BOX) / (2 * BOX) * M
    hit = np.zeros((M, M), np.uint8)
    for b in boxes:                              # 건물과 물건 밑에는 나지 않음
        if b[1] < .3 and b[4] > .12:
            cv2.rectangle(hit, (int(px(b[0])), int(px(b[2]))), (max(int(px(b[0])), int(px(b[3]) - .5)), max(int(px(b[2])), int(px(b[5]) - .5))), 1, -1)
    foot = np.exp(-np.maximum(0, distance_transform_edt(hit == 0) * 2 * BOX / M - .2) / .45)
    for t in trees:
        foot = np.maximum(foot, .8 * np.exp(-np.maximum(0, np.hypot(X - t[0], Z - t[1]) - .3) / .5))
    foot = np.maximum(foot, np.exp(-np.abs(a - 173.4) / .5))
    foot = np.maximum(foot, np.exp(-np.abs(Z - 168.6) / .5))
    d[hit > 0] = 0
    for x, z, r in bare:                         # 땅에 깔린 천 밑
        d[np.hypot(X - x, Z - z) < r] = 0
    far = np.clip((np.maximum(a, np.abs(Z)) - 150) / 25, 0, 1)
    wild = np.clip(foot + .35 * far * (Z > 0) + .22 * ((ridge < 40) & (ridge > 12)), 0, 1)
    out = np.dstack([gaussian_filter(d, .6) * (d > 0), wild * (d > 0), np.zeros_like(d), np.ones_like(d)])
    s = (np.arange(512) + .5) / 512 * 2 * BOX - BOX
    H = G.height(*np.meshgrid(s, s)).astype(np.float16)
    return np.round(out * 15) / 15, H


# ---------------------------------------------------------------- 옆모습 찍기
def portrait(mesh, atlas, k=3):
    """나무를 앞에서 본 그림: 빛깔과 투명도, 겉이 향하는 쪽. 256 x 512(키 1, 너비 0.5)."""
    from mesh import scene
    v, n, t, c = mesh
    s = scene(v.reshape(-1, 3), np.arange(len(v) * 3).reshape(-1, 3))
    w, h = 256 * k, 512 * k
    X, Y = np.meshgrid((np.arange(w) + .5) / w * .5 - .25, 1 - (np.arange(h) + .5) / h - .012)
    o = np.stack([X.ravel(), Y.ravel(), np.full(w * h, 2.0)], 1).astype(np.float32)
    d = np.broadcast_to(np.array([0, 0, -1], np.float32), o.shape).copy()
    C, N, A = np.zeros((w * h, 3)), np.zeros((w * h, 3)), np.zeros(w * h)
    live = np.arange(w * h)
    for _ in range(40):
        r = s.run(o[live], d[live], query='INTERSECT', output=True)
        pr = np.asarray(r['primID']).astype(np.int64)
        hit = pr >= 0
        live, pr = live[hit], pr[hit]
        if not len(live):
            break
        u, q, z = np.asarray(r['u'])[hit], np.asarray(r['v'])[hit], np.asarray(r['tfar'])[hit]
        b = np.stack([1 - u - q, u, q], 1)
        uv = (t[pr] * b[..., None]).sum(1)
        px = atlas[np.clip((uv[:, 1] * H).astype(int), 0, H - 1), np.clip((uv[:, 0] * W).astype(int), 0, W - 1)]
        on = px[:, 3] > .45
        i = live[on]
        lin = np.where(px[on, :3] <= .04045, px[on, :3] / 12.92, ((px[on, :3] + .055) / 1.055) ** 2.4)
        C[i] = lin * (c[pr[on]][..., :3] * b[on][..., None]).sum(1)
        N[i] = (n[pr[on]] * b[on][..., None]).sum(1)
        A[i] = 1
        o[live[~on], 2] = o[live[~on], 2] - z[~on] - 1e-4
        live = live[~on]
    f = lambda q: q.reshape(512, k, 256, k, -1).mean((1, 3))
    a = f(A)
    c2, n2 = f(C) / np.maximum(a, 1e-4), f(N) / np.maximum(a, 1e-4)
    c2, n2 = bleed(c2.astype(np.float32), a[..., 0] * 9), bleed(n2.astype(np.float32), a[..., 0] * 9)
    n2 /= np.maximum(np.linalg.norm(n2, axis=-1, keepdims=True), 1e-6)
    n2[..., 2] = np.maximum(n2[..., 2], .05)
    return np.concatenate([np.where(c2 <= .0031308, c2 * 12.92, 1.055 * np.maximum(c2, 1e-9) ** (1 / 2.4) - .055), a], -1), np.concatenate([n2 * .5 + .5, a], -1)


def main(dl, work, out):
    from PIL import Image
    A = pictures(dl)
    Image.fromarray((np.clip(A, 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').save(out + '/plants.webp', quality=92, method=6, exact=True)
    print('plants.webp', os.path.getsize(out + '/plants.webp') // 1000, 'KB')
    S = {}
    for i, k in enumerate(KINDS):
        S[f'tree{i}'] = fit(pine(60 + i) if k == 'pine' else leafy(70 + i))
    for i in range(2):
        S[f'hedge{i}'] = hedge(80 + i)
    for k, m in S.items():
        print(f'{k:8s} 삼각형 {len(m[0]):5d}  너비 {np.abs(m[0][..., [0, 2]]).max() * 2:.2f}  키 {m[0][..., 1].max():.2f}')
    P = [portrait(S[f'tree{i}'], A) for i in range(6)]
    im = np.concatenate([np.concatenate([p[0] for p in P], 1), np.concatenate([p[1] for p in P], 1)], 0)
    Image.fromarray((np.clip(im, 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').save(out + '/trees.webp', quality=90, method=6, exact=True)
    print('trees.webp', os.path.getsize(out + '/trees.webp') // 1000, 'KB', [f'{p[0][..., 3].mean():.2f}' for p in P])
    np.savez_compressed(work + '/plants.npz', **{f'{k}_{q}': np.asarray(a, np.float32) for k, m in S.items() for q, a in zip('vntc', m)})


if __name__ == '__main__':
    main(*sys.argv[1:4])
