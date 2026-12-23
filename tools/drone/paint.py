"""드론 A의 그림 세 장: python paint.py <폴더> → drone_col(색), drone_nrm(결의 기울기 둘, 그늘), drone_mat(거칠기, 쇠붙이, 빛)
그림의 점마다 그 자리가 부품의 어디인지 알아내서, 파인 줄·나사·섬유 무늬·긁힘·벗겨짐·때를 그 자리에서 계산해요. 사진은 색과 자리를 재는 데만 썼어요."""
import sys, os, math, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, numba as nb, cv2
from multiprocessing import get_context
from scipy import ndimage
from PIL import Image, ImageDraw, ImageFont
from unwrap import *
FONT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'fonts')

@nb.njit(cache=True)
def raster(U, tid, best, bary, pad):
    """each triangle's points on the picture, and `pad` beyond its rims (there its flat goes on): the nearest triangle keeps a point"""
    H, W = tid.shape
    for t in range(U.shape[0]):
        a = U[t]; x0 = max(0, int(math.floor(a[:, 0].min() - pad))); x1 = min(W - 1, int(math.ceil(a[:, 0].max() + pad))); y0 = max(0, int(math.floor(a[:, 1].min() - pad))); y1 = min(H - 1, int(math.ceil(a[:, 1].max() + pad)))
        d = (a[1, 0] - a[0, 0]) * (a[2, 1] - a[0, 1]) - (a[2, 0] - a[0, 0]) * (a[1, 1] - a[0, 1])
        if abs(d) < 1e-9: continue
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px = x + 0.5 - a[0, 0]; py = y + 0.5 - a[0, 1]; v = (px * (a[2, 1] - a[0, 1]) - (a[2, 0] - a[0, 0]) * py) / d; w = ((a[1, 0] - a[0, 0]) * py - px * (a[1, 1] - a[0, 1])) / d; u = 1 - v - w
                far = 0.0
                if u < 0 or v < 0 or w < 0:   # how far outside
                    far = 1e9
                    for k in range(3):
                        q = (k + 1) % 3; ex = a[q, 0] - a[k, 0]; ey = a[q, 1] - a[k, 1]; L2 = ex * ex + ey * ey + 1e-12; s = min(1.0, max(0.0, ((x + 0.5 - a[k, 0]) * ex + (y + 0.5 - a[k, 1]) * ey) / L2)); dx = x + 0.5 - a[k, 0] - ex * s; dy = y + 0.5 - a[k, 1] - ey * s; far = min(far, math.sqrt(dx * dx + dy * dy))
                    if far > pad: continue
                if far < best[y, x]: best[y, x] = far; tid[y, x] = t; bary[y, x, 0] = u; bary[y, x, 1] = v; bary[y, x, 2] = w

@nb.njit(cache=True)
def _h(x, y, z, s):
    n = (x * 374761393 + y * 668265263 + z * 2147483647 + s * 1274126177) & 0xffffffff; n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff; return ((n ^ (n >> 16)) & 0xffff) / 65535.0
@nb.njit(cache=True, parallel=True)
def noise(P, f, octv, seed):
    """soft noise, 0 to 1 about a half, in as many finer layers"""
    out = np.zeros(P.shape[0], np.float32)
    for i in nb.prange(P.shape[0]):
        a = 0.5; tot = 0.0; s = 0.0; k = f
        for o in range(octv):
            x = P[i, 0] * k + 71.3; y = P[i, 1] * k + 19.7; z = P[i, 2] * k + 43.1; ix = int(math.floor(x)); iy = int(math.floor(y)); iz = int(math.floor(z)); fx = x - ix; fy = y - iy; fz = z - iz
            ux = fx * fx * fx * (fx * (fx * 6 - 15) + 10); uy = fy * fy * fy * (fy * (fy * 6 - 15) + 10); uz = fz * fz * fz * (fz * (fz * 6 - 15) + 10); v = 0.0
            for dx in range(2):
                for dy in range(2):
                    for dz in range(2): v += _h(ix + dx, iy + dy, iz + dz, seed + o) * (ux if dx else 1 - ux) * (uy if dy else 1 - uy) * (uz if dz else 1 - uz)
            s += v * a; tot += a; a *= 0.5; k *= 2.03
        out[i] = s / tot
    return out
def sst(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a + (b - a) * t
def srgb(*c): return np.array(c, np.float32) / 255.0

# ---------------------------------------------------------------- light and edges, by rays ----------------------------------------------------------------
_G = {}
def _rays(job):
    a, b, rays = job; P, N, own = _G['P'][a:b], _G['N'][a:b], _G['own'][a:b]; n = len(P); D = dirs(rays); x, y = basis(N); rng = np.random.default_rng(a); th = rng.random(n) * np.pi * 2; c, s = np.cos(th)[:, None], np.sin(th)[:, None]; x, y = x * c + y * s, y * c - x * s
    d = (x[:, None] * D[None, :, :1] + y[:, None] * D[None, :, 1:2] + N[:, None] * D[None, :, 2:]).reshape(-1, 3).astype(np.float32); o = np.repeat((P + N * 0.0004).astype(np.float32), rays, 0)
    h = _G['whole'].run(o, d, np.full(len(d), 0.30, np.float32), query='DISTANCE').reshape(n, rays); t = np.where(h > 0.299, 1.0, np.clip(h / 0.30, 0, 1)); big = np.where(h > 0.299, 1.0, t ** 0.8 * 0.75).mean(1); small = np.clip(h / 0.010, 0, 1).mean(1)
    # its edges: looking in from just beneath the surface, how much of what is inside is near (only its own piece counts)
    k = rays // 2; D2 = dirs(k, 2); d2 = (x[:, None] * D2[None, :, :1] * 1.25 + y[:, None] * D2[None, :, 1:2] * 1.25 - N[:, None] * D2[None, :, 2:] * 0.55); d2 = (d2 / np.linalg.norm(d2, axis=2)[..., None]).reshape(-1, 3).astype(np.float32); o2 = np.repeat((P - N * 0.00008).astype(np.float32), k, 0); e = np.zeros(n)
    for q in np.unique(own):
        w = own == q; ww = np.repeat(w, k); h2 = _G['parts'][q].run(o2[ww], d2[ww], np.full(int(ww.sum()), 0.0022, np.float32), query='OCCLUDED').reshape(-1, k); e[w] = (h2 >= 0).mean(1)
    return a, big.astype(np.float32), small.astype(np.float32), e.astype(np.float32)

class Atlas:
    def __init__(self, path):
        z = np.load(path); self.names = [str(n) for n in z['names']]; self.mat = z['mat']; self.n = len(self.names); S2 = SIZE
        U = np.concatenate([z['U%d' % i] for i in range(self.n)]); own = np.concatenate([np.full(len(z['U%d' % i]), i) for i in range(self.n)]); P = np.concatenate([z['P%d' % i] for i in range(self.n)]); N = np.concatenate([z['N%d' % i] for i in range(self.n)]); W = np.concatenate([z['W%d' % i] for i in range(self.n)])
        tid = -np.ones((S2, S2), np.int32); best = np.full((S2, S2), 1e9); bary = np.zeros((S2, S2, 3)); raster(U.astype(np.float64), tid, best, bary, 2.2)
        self.mask = tid >= 0; self.inside = self.mask & (best <= 0); self.t = tid[self.mask]; b = bary[self.mask]; self.own = own[self.t]; bc = np.clip(b, 0, 1); bc /= bc.sum(1)[:, None]
        self.P = np.einsum('ij,ijk->ik', b, P[self.t]); n = np.einsum('ij,ijk->ik', bc, N[self.t]); self.N = n / (np.linalg.norm(n, axis=1)[:, None] + 1e-12); self.W = np.einsum('ij,ijk->ik', b, W[self.t]); self.xy = np.argwhere(self.mask)
        # where the picture's right and down point on the piece, and how many pixels a metre it has there
        e1 = P[:, 1] - P[:, 0]; e2 = P[:, 2] - P[:, 0]; u1 = U[:, 1] - U[:, 0]; u2 = U[:, 2] - U[:, 0]; det = u1[:, 0] * u2[:, 1] - u2[:, 0] * u1[:, 1]; det = np.where(np.abs(det) < 1e-9, 1e-9, det)
        self.dU = ((e1 * u2[:, 1:2] - e2 * u1[:, 1:2]) / det[:, None])[self.t]; self.dV = ((e2 * u1[:, 0:1] - e1 * u2[:, 0:1]) / det[:, None])[self.t]
        self.xf = [z['M%d' % i] for i in range(self.n)]; self.bone = [z['B%d' % i] for i in range(self.n)]; self.z = z
    def light(self, rays=32):
        allT = []; bones = []; parts = {}
        for i in range(self.n):
            T0 = self.z['P%d' % i]; first = None
            for m, b in zip(self.xf[i], self.bone[i]):
                T = T0 @ m[:3, :3].T + m[:3, 3]; first = T if first is None else first
                allT.append(T); bones.append(np.full(len(T), b))
            parts[i] = scene_of(first)
        allT = np.concatenate(allT); bones = np.concatenate(bones); still = ~np.isin(bones, [b for a in PROP for b in a])
        M = np.stack([m[0] for m in self.xf]); R = M[self.own]; Pw = np.einsum('ijk,ik->ij', R[:, :3, :3], self.P) + R[:, :3, 3]; Nw = np.einsum('ijk,ik->ij', R[:, :3, :3], self.N); self.Pw = Pw; self.Nw = Nw
        _G.update(P=Pw, N=Nw, own=self.own, whole=scene_of(allT[still]), parts=parts); n = len(Pw); step = 60000; big = np.zeros(n, np.float32); small = np.zeros(n, np.float32); edge = np.zeros(n, np.float32)
        with get_context('fork').Pool(4) as pool:
            for a, b, c, e in pool.imap_unordered(_rays, [(i, min(n, i + step), rays) for i in range(0, n, step)]): big[a:a + len(b)] = b; small[a:a + len(b)] = c; edge[a:a + len(b)] = e
        # one light blur, within the picture's pieces
        def soft(v, s): im = np.zeros(self.mask.shape, np.float32); im[self.mask] = v; k = self.mask.astype(np.float32); return (cv2.GaussianBlur(im, (0, 0), s) / np.maximum(cv2.GaussianBlur(k, (0, 0), s), 1e-4))[self.mask]
        self.big = soft(big, 1.6); self.small = soft(small, 0.9); self.edge = soft(edge, 0.7)

# ---------------------------------------------------------------- the paint ----------------------------------------------------------------
class Paint:
    """what is being painted: colour, roughness, metal, light, and a height (metres) whose slopes make the relief"""
    def __init__(self, A):
        n = len(A.t); self.A = A; self.col = np.zeros((n, 3), np.float32); self.rough = np.full(n, 0.5, np.float32); self.metal = np.zeros(n, np.float32); self.glow = np.zeros(n, np.float32); self.h = np.zeros(n, np.float32); self.cav = np.ones(n, np.float32); self.wear_k = np.ones(n, np.float32)
    def part(self, *names):
        w = np.zeros(len(self.A.t), bool)
        for nm in names: ids = [i for i, q in enumerate(self.A.names) if q == nm or (nm.endswith('*') and q.startswith(nm[:-1]))]; assert ids, nm; w |= np.isin(self.A.own, ids)
        return np.nonzero(w)[0]
def groove(P_, idx, d, w, depth, dark=0.55):
    """a line cut where |d| < w: its walls steep, its floor dark"""
    k = 1 - sst(w * 0.55, w * 1.15, np.abs(d)); P_.h[idx] -= depth * k; P_.cav[idx] *= 1 - dark * k
def pit(P_, idx, sd, depth, soft, dark=0.5):
    """a hollow where sd < 0 (sd: how far outside its rim), its walls `soft` wide"""
    k = 1 - sst(-soft, 0.0, sd); P_.h[idx] -= depth * k; P_.cav[idx] *= 1 - dark * k * 0.8
def bump(P_, idx, sd, height, soft): k = 1 - sst(-soft, 0.0, sd); P_.h[idx] += height * k
def sd_rrect(x, y, hx, hy, r): qx = np.abs(x) - hx + r; qy = np.abs(y) - hy + r; return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r
def sd_seg(x, y, ax, ay, bx, by): px, py = x - ax, y - ay; dx, dy = bx - ax, by - ay; t = np.clip((px * dx + py * dy) / (dx * dx + dy * dy), 0, 1); return np.hypot(px - dx * t, py - dy * t)
def hexd(x, y): a = np.abs(x); b = np.abs(y); return np.maximum(b, a * 0.8660254 + b * 0.5)
def head(P_, idx, x, y, r, tone=0.42):
    """a screw's head painted flat: its rim, its six-sided socket"""
    d = np.hypot(x, y); w = d < r * 1.35; i = idx[w]; d = d[w]; q = 1 - sst(r * 0.95, r * 1.2, d); P_.h[i] += r * 0.28 * (1 - sst(r * 0.6, r, d)) - r * 0.25 * (sst(r * 0.95, r * 1.05, d) * (1 - sst(r * 1.12, r * 1.3, d)))
    s = 1 - sst(r * 0.36, r * 0.46, hexd(x[w], y[w])); P_.h[i] -= r * 0.5 * s; P_.col[i] = mix(P_.col[i], np.full(3, tone, np.float32), (q * (1 - sst(r * 0.9, r, d)))[:, None]); P_.metal[i] = np.maximum(P_.metal[i], 1 - sst(r * 0.9, r, d)); P_.rough[i] = np.where(d < r, 0.36, P_.rough[i]); P_.cav[i] *= (1 - 0.75 * s) * (1 - 0.5 * sst(r * 0.92, r * 1.04, d) * (1 - sst(r * 1.1, r * 1.35, d)))
def letters(text, px, font='NotoSansKR-Bold.woff2', track=0):
    """a line of small print as a picture"""
    f = None
    for nm in sorted(os.listdir(FONT)):
        if nm.lower().endswith(('.ttf', '.otf')):
            try: f = ImageFont.truetype(os.path.join(FONT, nm), px); f.getmask('0'); break
            except Exception: f = None
    f = f or ImageFont.load_default(px); x0, y0, x1, y1 = f.getbbox(text); im = Image.new('L', (x1 - x0 + 4, y1 - y0 + 4)); ImageDraw.Draw(im).text((2 - x0, 2 - y0), text, 255, font=f); return np.asarray(im, np.float32) / 255
def stamp(P_, idx, x, y, w, img):
    """a picture laid over (x, y), w wide about its middle: how much of it is on each point"""
    h = w * img.shape[0] / img.shape[1]; u = (x / w + 0.5) * img.shape[1] - 0.5; v = (0.5 - y / h) * img.shape[0] - 0.5; return ndimage.map_coordinates(img, [v, u], order=1, mode='constant')

def weave(P_, idx, a, b, tow=0.0021, lo=(24, 25, 27), hi=(66, 68, 71), rough=0.34, deep=0.00012):
    """carbon cloth: each tow over two and under two, the light running along its fibres one way or the other"""
    i = np.floor(a / tow); j = np.floor(b / tow); fa = a / tow - i; fb = b / tow - j; over = np.mod(i + j, 4) < 2
    across = np.where(over, fa, fb); along = np.where(over, fb, fa); run = np.where(over, np.mod(i + j, 4), np.mod(i + j, 4) - 2)   # (where along its float it is)
    q = 1 - (2 * across - 1) ** 2; arch = np.sin(np.pi * np.clip((run + along) / 2, 0, 1)); P_.h[idx] += (deep * (0.62 * q + 0.38 * arch)).astype(np.float32)
    key = np.stack([np.where(over, i, j) * 0.61, np.where(over, j, i) * 0.37, over * 5.0], 1); tone = noise(np.stack([key[:, 0] * 3.1, key[:, 1] * 2.7, key[:, 2]], 1).astype(np.float64), 1.0, 1, 11)
    fib = noise(np.stack([np.where(over, a, b) * 5200, np.where(over, b, a) * 260, over * 9.0], 1).astype(np.float64), 1.0, 2, 5)
    k = np.where(over, 0.78, 0.26) + (tone - 0.5) * 0.22 + (fib - 0.5) * 0.34; k *= 0.55 + 0.45 * np.minimum(1.0, q * 1.8)
    P_.col[idx] = mix(srgb(*lo), srgb(*hi), np.clip(k, 0, 1)[:, None]); P_.rough[idx] = rough + (fib - 0.5) * 0.10; P_.metal[idx] = 0.0; P_.wear_k[idx] = 0.5

def base(P_, idx, col, rough, metal=0.0, var=0.05, grain=0.00001, seed=1, big=9.0):
    p = P_.A.P[idx]; a = noise(p, big, 4, seed); b = noise(p, 130.0, 3, seed + 7); f = noise(p, 1500.0, 1, seed + 3)
    P_.col[idx] = srgb(*col) * (1 + (a - 0.5)[:, None] * var * 4 + (b - 0.5)[:, None] * var * 2); P_.rough[idx] = rough + (a - 0.5) * 0.16 + (b - 0.5) * 0.14; P_.metal[idx] = metal; P_.h[idx] += (f - 0.5) * grain

def scratches(A, idx, n, seed, lo=5, hi=46, only=None):
    """hair lines at every slant over some pieces: how deep each point is in one"""
    rng = np.random.default_rng(seed); im = np.zeros(A.mask.shape, np.float32); xy = A.xy[idx]
    for k in range(n):
        y, x = xy[rng.integers(len(xy))]; a = rng.normal(0.6, 0.9) if rng.random() < 0.7 else rng.random() * np.pi; L = rng.uniform(lo, hi) * rng.random() ** 0.5; bend = rng.normal(0, 0.10); pts = []
        for s in np.linspace(0, 1, 7): q = a + bend * s; pts.append((x + L * s * math.cos(q), y + L * s * math.sin(q)))
        cv2.polylines(im, [np.round(np.array(pts) * 16).astype(np.int32)], False, float(rng.uniform(0.25, 1.0)) , 1, cv2.LINE_AA, 4)
    return im[A.mask][idx]

def paint(A):
    Q = Paint(A); P, N, W = A.P, A.N, A.W; M = A.mat[A.own]; ang = lambda i: np.arctan2(P[i, 0], P[i, 1] - POD_Y)
    def of(m): return np.nonzero(M == m)[0]
    base(Q, of(OLIVE), (92, 91, 80), 0.50, 0, 0.055, 0.000014, 1); base(Q, of(DARK), (66, 65, 58), 0.47, 0.12, 0.06, 0.000012, 2); base(Q, of(ANOD), (42, 43, 46), 0.40, 0.45, 0.06, 0.000010, 3); base(Q, of(BLUE), (76, 81, 93), 0.46, 0, 0.05, 0.000010, 4)
    base(Q, of(LIGHT), (158, 159, 161), 0.47, 0, 0.022, 0.000008, 5); base(Q, of(RUBBER), (30, 31, 33), 0.60, 0, 0.07, 0.000014, 6); base(Q, of(BRONZE), (112, 103, 86), 0.42, 0.62, 0.07, 0.000012, 7); base(Q, of(STEEL), (150, 149, 146), 0.36, 1.0, 0.05, 0.000006, 8)
    base(Q, of(COPPER), (168, 92, 54), 0.40, 0.85, 0.10, 0.00001, 9); base(Q, of(BLADE), (62, 64, 67), 0.50, 0, 0.05, 0.000012, 10, 22.0); base(Q, of(WEB), (34, 35, 37), 0.88, 0, 0.06, 0.00002, 11); base(Q, of(RED), (150, 24, 20), 0.40, 0, 0.06, 0.00001, 12)
    base(Q, of(BOARD), (30, 40, 34), 0.55, 0, 0.08, 0.00001, 13); base(Q, of(CASE), (50, 51, 54), 0.55, 0, 0.05, 0.000030, 14); base(Q, of(BRASS), (190, 152, 84), 0.32, 1.0, 0.07, 0.000006, 15); base(Q, of(GLASS), (9, 8, 13), 0.05, 0, 0, 0, 16)
    Q.wear_k[of(RUBBER)] = 0.25; Q.wear_k[of(WEB)] = 0.0; Q.wear_k[of(GLASS)] = 0.0; Q.wear_k[of(CASE)] = 0.35; Q.wear_k[of(COPPER)] = 0.2; Q.wear_k[of(LIGHT)] = 0.35; Q.wear_k[of(RED)] = 0.1; Q.wear_k[of(BLADE)] = 0.45; Q.wear_k[of(BOARD)] = 0.2

    # ---- carbon: the cloth runs along each tube, square on the flat pieces
    for nm in [q for q, m in zip(A.names, A.mat) if m == CARBON]:
        i = Q.part(nm)
        if nm in ('deck', 'battery top'): c = math.cos(0.7853982); weave(Q, i, (P[i, 0] - P[i, 2]) * c, (P[i, 0] + P[i, 2]) * c, 0.0026)
        else: weave(Q, i, W[i, 0], W[i, 1], 0.0021)

    # ---- the pod
    i = Q.part('pod'); h = NOSE_Z - P[i, 2]; a = ang(i); r = np.hypot(P[i, 0], P[i, 1] - POD_Y); out = N[i, 2] > -0.8
    groove(Q, i, h - 0.0590, 0.00045, 0.0004); groove(Q, i, h - 0.1880, 0.00042, 0.0004); groove(Q, i, np.where(h > 0.1500, h - 0.1470, 1), 0.0003, 0.0003)
    for q in (45, 135, -45, -135): s = (np.mod(a - math.radians(q) + math.pi, 2 * math.pi) - math.pi) * r; groove(Q, i, np.where((h > 0.0395) & (h < 0.0905), s, 1.0), 0.00036, 0.0003, 0.45)
    for q in (90, -90, 0):   # a cover with three slots on each side and on its back
        s = (np.mod(a - math.radians(q) + math.pi, 2 * math.pi) - math.pi) * r; u = h - 0.0540; hw = 0.0118 + 0.0036 * np.clip((h - 0.0200) / 0.068, 0, 1); d = sd_rrect(u, s * 0.0136 / hw, 0.0335, 0.0136, 0.0032); groove(Q, i, d, 0.00048, 0.0005, 0.6)
        for k, c in enumerate((-0.0165, -0.0015, 0.0140)): pit(Q, i, sd_rrect(u - c, s, 0.0017, 0.0088 + 0.0008 * k, 0.0014), 0.0014, 0.0011, 0.62)
        for x in (-0.0296, 0.0296):
            for y in (-0.0088, 0.0088) if x < 0 else (-0.0112, 0.0112): head(Q, i, u - x, s - y, 0.0021)
    for q in (45, 135, -45, -135):   # and a drop-shaped hollow between them
        s = (np.mod(a - math.radians(q) + math.pi, 2 * math.pi) - math.pi) * r; u = h - 0.0290; d = np.hypot(u / 1.0, s * (2.4 + 60.0 * np.clip(u, -0.01, 0.01))) - 0.0066; pit(Q, i, d, 0.0021, 0.0022, 0.72)
    for q in (90, -90): s = (np.mod(a - math.radians(q) + math.pi, 2 * math.pi) - math.pi) * r; pit(Q, i, sd_rrect(h - 0.1330, s + 0.004, 0.0068, 0.0021, 0.0008), 0.0009, 0.0006, 0.5); bump(Q, i, sd_rrect(h - 0.1385, s + 0.004, 0.0021, 0.0026, 0.0006), 0.0010, 0.0005)
    for q, z in ((20, 0.2030), (-75, 0.1700), (110, 0.1960), (160, 0.1370), (62, 0.2380), (-118, 0.2380)): s = (np.mod(a - math.radians(q) + math.pi, 2 * math.pi) - math.pi) * r; head(Q, i, h - z, s, 0.0013, 0.36)
    back = N[i, 2] < -0.7; j = i[back & (h[...] > 0.250)]; Q.col[j] = srgb(58, 58, 53)

    # ---- the collar and its foot, the yoke
    for nm in ('collar front', 'collar back'):
        i = Q.part(nm); x = P[i, 0]; y = P[i, 1] - POD_Y; rr = np.hypot(x, y); th = np.degrees(np.arctan2(y, np.abs(x))); groove(Q, i, np.where(rr > 0.0480, (th - 24) * 0.0175 * rr, 1), 0.0004, 0.0005); face = np.abs(N[i, 2]) > 0.8
        groove(Q, i, np.where(face & (th > 26), rr - 0.0612, 1), 0.0003, 0.0002, 0.35)
    i = Q.part('collar foot'); groove(Q, i, np.where(N[i, 1] > 0.8, sd_rrect(P[i, 0], P[i, 2] - (NOSE_Z - 0.1087), 0.0605, 0.0232, 0.003), 1), 0.0003, 0.0002, 0.35)
    i = Q.part('yoke'); y = P[i, 1] - BALL_AT[1]; z = P[i, 2] - BALL_AT[2]; side = np.abs(N[i, 0]) > 0.75; outer = side & (np.abs(P[i, 0]) > 0.060)
    groove(Q, i, np.where(outer, y - 0.0515, 1), 0.00035, 0.0003, 0.4); groove(Q, i, np.where(outer & (np.abs(z) < 0.0275), y - 0.0345, 1), 0.0003, 0.00025, 0.4)
    for s in (-1, 1): d = np.hypot(z - s * 0.026, y - 0.0115) - 0.0190; groove(Q, i, np.where(outer & (y > 0.012) & (y < 0.0335) & (np.abs(z) < 0.024), d, 1), 0.00028, 0.0002, 0.35)
    groove(Q, i, np.where((np.abs(N[i, 2]) > 0.8) & (np.abs(P[i, 0]) > 0.0525), y - 0.0345, 1), 0.0003, 0.00025, 0.4)

    # ---- the ball: the round cover facing forward and a little up, dark screws round it, a seam behind, slots beneath
    i = Q.part('ball'); C = np.array(BALL_AT); p = (P[i] - C); p /= np.linalg.norm(p, axis=1)[:, None]; f = np.array([0, math.sin(math.radians(20)), math.cos(math.radians(20))]); th = np.arccos(np.clip(p @ f, -1, 1)); groove(Q, i, (th - math.radians(50.0)) * BALL_R, 0.00042, 0.0006, 0.8)
    inn = th < math.radians(50); Q.rough[i[inn]] -= 0.05; Q.col[i[inn]] *= 1.03
    def hole(x, y, r=0.0017, z=1):
        d = np.array([x, y, z * math.sqrt(max(0, BALL_R ** 2 - x * x - y * y))]) / BALL_R; e = np.arccos(np.clip(p @ d, -1, 1)) * BALL_R; pit(Q, i, e - r, 0.0012, 0.0006, 0.95)
    for s in (-1, 1):
        for x, y in ((0.0405, 0.0225), (0.0425, 0.0030), (0.0180, 0.0455)): hole(s * x, y)
        for x, y in ((0.0290, 0.0320), (0.0310, -0.0290)): hole(s * x, y, 0.0019, -1)
        groove(Q, i, np.where(p[:, 2] * BALL_R > -0.030, P[i, 0] - s * 0.0462, 1), 0.0003, 0.0003, 0.6)
        q = np.abs(P[i, 0] - s * 0.0135) < 0.0045; pit(Q, i, sd_rrect(P[i, 0] - s * 0.0135, (P[i, 1] - C[1] + 0.0405), 0.0040, 0.0009, 0.0006) + (p[:, 2] < 0) * 1.0, 0.0007, 0.0006, 0.3)
    groove(Q, i, np.where(p[:, 2] < -0.05, P[i, 1] - C[1], 1), 0.00035, 0.0004, 0.7); groove(Q, i, np.where((p[:, 1] < -0.55), P[i, 2] - C[2] - 0.012, 1), 0.0003, 0.0004, 0.6)
    for k in range(4): groove(Q, i, np.where((p[:, 1] < -0.7) & (np.abs(P[i, 0]) < 0.013), P[i, 2] - C[2] + 0.004 + 0.0026 * k, 1), 0.0006, 0.0008, 0.75)

    # ---- the glasses: rings of the lens in the dark, a violet and a green sheen (the shader lays the room's light over them)
    def glass(nm, o, d, r, hue, glow=0.0):
        i = Q.part(nm); d = np.array(d) / np.linalg.norm(d); v = P[i] - np.array(o); v = v - (v @ d)[:, None] * d; q = np.linalg.norm(v, axis=1) / r; t = np.arctan2(v @ np.array([0, 1.0, 0]), v[:, 0])
        c = mix(srgb(3, 3, 5), srgb(*hue), (sst(0.16, 0.42, q) * (1 - sst(0.50, 0.74, q)))[:, None]); ring = lambda a, w: np.exp(-((q - a) / w) ** 2)
        c = c + srgb(70, 62, 78) * (ring(0.46, 0.012) * 0.5 + ring(0.78, 0.014) * 0.45 + ring(0.92, 0.02) * 0.35)[:, None] + srgb(*hue) * (ring(0.62, 0.06) * (0.6 + 0.4 * np.cos(t * 2 + 0.7)))[:, None]
        leaf = np.abs(np.mod(t / (2 * math.pi) * 7 + q * 0.35, 1) - 0.5); c += srgb(20, 19, 24) * ((q < 0.40) & (q > 0.17))[:, None] * (0.5 + leaf[:, None]); Q.col[i] = np.clip(c, 0, 1); Q.rough[i] = 0.05; Q.glow[i] = glow * (np.exp(-(q / 0.42) ** 2) + 0.35 * ring(0.62, 0.05))
    glass('lens', (0, POD_Y, 0), (0, 0, 1), 0.0201, (64, 34, 84), 1.0)
    for nm, x, y, r, hue, gl in (('eye left glass', 0.0290, -0.0245, 0.0100, (58, 40, 34), 0.0), ('eye right glass', -0.0295, -0.0255, 0.0112, (22, 46, 30), 0.0), ('eye low glass', 0.0, -0.0425, 0.0076, (46, 40, 58), 0.7)): d = np.array([x, y, math.sqrt(BALL_R ** 2 - x * x - y * y)]); glass(nm, C, d, r, hue, gl)
    d = np.array([0.0, -0.0262, math.sqrt(BALL_R ** 2 - 0.0262 ** 2)])
    for s in (-1, 1): i = Q.part('lamp %+d' % s); Q.col[i] = srgb(52, 48, 56); Q.rough[i] = 0.12; Q.glow[i] = 0.55
    for k, x in enumerate((-0.0215, -0.0010)): glass('sensor glass %d' % k, (-0.1010 + x, -0.0030, 0), (0, 0, 1), 0.0053, (40, 44, 60) if k else (56, 40, 40))

    # ---- the plates: the lower one cut with shallow pockets between its ribs, as a milled one is
    for nm, s in (('plate low', -1), ('plate top', 1)):
        i = Q.part(nm); x, z = P[i, 0], P[i, 2]; f = N[i, 1] * s > 0.8
        for cx, cz, hx, hz in ((0.060, 0.171, 0.0070, 0.030), (0.0715, 0.0, 0.0085, 0.022), (0.0560, -0.1720, 0.0050, 0.020)): d = sd_rrect(np.abs(x) - cx, z - cz, hx, hz, 0.003); pit(Q, i, np.where(f, d, 1), 0.0009, 0.0007, 0.35)
        if s < 0:
            for cz, hz in ((0.0985, 0.0085), (-0.0065, 0.0215), (-0.0575, 0.0150)): d = sd_rrect(np.abs(x) - 0.0370, z - cz, 0.0125, hz, 0.003); pit(Q, i, np.where(f, d, 1), 0.0009, 0.0007, 0.35)
        for sx, sz in ((1, 1), (-1, 1), (1, -1), (-1, -1)): u = (np.abs(x) - 0.103) * 0.84 + (np.abs(z) - 0.0925) * 0.543; v = -(np.abs(x) - 0.103) * 0.543 + (np.abs(z) - 0.0925) * 0.84; groove(Q, i, np.where(f, sd_rrect(u - 0.002, v, 0.0135, 0.0165, 0.003), 1), 0.0003, 0.0002, 0.3)
    # ---- the side panel with the knob: the stepped line milled in it, its print
    i = Q.part('panel left'); u = 0.014 - P[i, 2]; y = P[i, 1]; f = N[i, 0] > 0.8; line = np.full(len(i), 1.0)
    for a_, b_ in (((-0.0135, 0.0130), (-0.0095, 0.0065)), ((-0.0095, 0.0065), (0.0300, 0.0065)), ((0.0300, 0.0065), (0.0320, 0.0085)), ((0.0320, 0.0085), (0.0320, 0.0165)), ((-0.0135, -0.0125), (-0.0050, -0.0170))): line = np.minimum(line, sd_seg(u, y, *a_, *b_))
    groove(Q, i, np.where(f, line, 1), 0.00055, 0.0005, 0.5); t = stamp(Q, i, u - 0.0125, y + 0.0030, 0.0110, letters('USB  HDMI', 34)) * f; Q.col[i] = mix(Q.col[i], srgb(176, 176, 170), (t * 0.75)[:, None])
    i = Q.part('panel right'); u = P[i, 2] - 0.014; y = P[i, 1]; f = N[i, 0] < -0.8; groove(Q, i, np.where(f, sd_rrect(u, y, 0.0385, 0.0160, 0.003), 1), 0.0004, 0.0004, 0.45); t = stamp(Q, i, u + 0.0265, y + 0.0115, 0.0110, letters('DC 24V', 34)) * f; Q.col[i] = mix(Q.col[i], srgb(176, 176, 170), (t * 0.7)[:, None])
    i = Q.part('side cover'); groove(Q, i, np.where(N[i, 0] < -0.8, sd_rrect(P[i, 2] - 0.004, P[i, 1], 0.0135, 0.0078, 0.002), 1), 0.0004, 0.0004)
    for x in (-0.0140, 0.0140):
        for y in (-0.0080, 0.0080): w = N[i, 0] < -0.8; head(Q, i[w], P[i[w], 2] - 0.004 - x, P[i[w], 1] - y, 0.0014)
    i = Q.part('knob'); c = np.array([0.0825, 0, 0.0385]); u = P[i, 2] - c[2]; y = P[i, 1] - 0.004; groove(Q, i, np.where(np.hypot(u, y) < 0.0056, u * 0.5 + y * 0.866, 1), 0.0007, 0.0009, 0.5)
    i = Q.part('ports'); u = P[i, 2]; y = P[i, 1]
    for x in (-0.0060, 0.0060): zc = 0.014 - 0.0125 - x; groove(Q, i, sd_rrect(u - zc, y + 0.0112, 0.0032, 0.0016, 0.0008), 0.00045, 0.0004, 0.1); w = np.abs(sd_rrect(u - zc, y + 0.0112, 0.0032, 0.0016, 0.0008)) < 0.0005; Q.col[i[w]] = srgb(120, 122, 124)
    i = Q.part('back cover'); groove(Q, i, np.where(N[i, 2] < -0.8, sd_rrect(P[i, 0], P[i, 1], 0.0330, 0.0145, 0.004), 1), 0.0004, 0.0003, 0.35)
    t = stamp(Q, i, -P[i, 0], P[i, 1] - 0.004, 0.030, letters('FLIGHT CTRL', 30)) * (N[i, 2] < -0.8); Q.col[i] = mix(Q.col[i], srgb(150, 150, 142), (t * 0.55)[:, None])
    # the wing in front: brushed along
    i = Q.part('wing'); b = noise(np.stack([P[i, 0] * 60, P[i, 1] * 2600, P[i, 2] * 60], 1), 1.0, 3, 41); Q.h[i] += (b - 0.5) * 0.000030; Q.rough[i] += (b - 0.5) * 0.2; Q.col[i] *= (0.86 + 0.28 * b)[:, None]

    # ---- the arms' blocks: a machined line, their turned faces
    i = Q.part('arm block'); x, y, z = P[i, 0], P[i, 1], P[i, 2]; f = np.abs(N[i, 2]) > 0.75; groove(Q, i, np.where(f & (x < -0.026), x + 0.0285, 1), 0.0003, 0.0003, 0.4); f = np.abs(N[i, 1]) > 0.8; groove(Q, i, np.where(f, np.hypot(x, z) - 0.0238, 1), 0.0004, 0.0003, 0.4)
    # ---- the bells: turned, a bright thin line round them
    i = Q.part('motor bell'); a = np.arctan2(P[i, 0], P[i, 2]); b = noise(np.stack([np.cos(a) * 3, np.sin(a) * 3, P[i, 1] * 6000], 1), 1.0, 2, 43); Q.h[i] += (b - 0.5) * 0.000016; Q.rough[i] = 0.27 + (b - 0.5) * 0.16; Q.col[i] = srgb(30, 31, 33) * (0.9 + 0.3 * b)[:, None]; w = (P[i, 1] > 0.0163) & (P[i, 1] < 0.0177); Q.col[i[w]] = srgb(96, 97, 100); Q.metal[i[w]] = 0.9
    i = Q.part('motor coils'); b = np.sin(np.hypot(P[i, 0], P[i, 2]) * 2 * math.pi / 0.0009); Q.h[i] += b * 0.00006; Q.col[i] *= (0.78 + 0.22 * b)[:, None]
    # ---- the blades: their moulded print, scuffed leading edges
    i = Q.part('prop blades'); r = np.abs(P[i, 0]); z = P[i, 2] * np.sign(P[i, 0]); t = stamp(Q, i, (r - 0.0720), z - 0.004, 0.026, letters('CF 17 x 5.8', 34)) * (N[i, 1] > 0.3); Q.h[i] += t * 0.00016; Q.col[i] *= (1 + 0.30 * t)[:, None]
    sc = noise(np.stack([P[i, 0] * 90, P[i, 1] * 500, P[i, 2] * 1500], 1), 1.0, 3, 44); Q.col[i] *= (0.90 + 0.22 * sc)[:, None]; Q.rough[i] += (sc - 0.5) * 0.16; Q.h[i] += (sc - 0.5) * 0.00003
    tip = sst(0.196, 0.202, r) * (1 - sst(0.2075, 0.2095, r)); Q.col[i] = mix(Q.col[i], srgb(168, 132, 38), (tip * 0.0)[:, None])

    # ---- the battery: grooves along its sides, its plate of print, two straps with their sewing
    i = Q.part('battery low', 'battery lid'); x, y, z = P[i, 0], P[i, 1] - BY, P[i, 2] - BZ; f = np.abs(N[i, 0]) > 0.75
    for yy in (0.0085, 0.0480): groove(Q, i, np.where(f & (z > -0.066) & (z < 0.072), y - yy, 1), 0.0006, 0.0008, 0.5)
    pl = np.where(f, sd_rrect(z - 0.004, y - 0.0215, 0.0265, 0.0042, 0.0008), 1); pit(Q, i, pl, 0.0005, 0.0004, 0.2)
    t = stamp(Q, i, -(z - 0.004) * np.sign(x), y - 0.0215, 0.049, letters('LI-ION 6S1P 22.2V 16000mAh', 40)) * f; Q.col[i] = mix(Q.col[i], srgb(172, 172, 168), (t * 0.8)[:, None])
    f = (np.abs(N[i, 2]) > 0.75) & (z < 0); groove(Q, i, np.where(f, sd_rrect(x, y - 0.0165, 0.0460, 0.0115, 0.003), 1), 0.0005, 0.0005, 0.4); j = i[(np.abs(N[i, 2]) > 0.75) & (z < 0) & (y > 0.032) & (y < 0.055) & (np.abs(x) < 0.050)]; hold = Q.h[j].copy(); weave(Q, j, (P[j, 0] - P[j, 1]) * 0.7071, (P[j, 0] + P[j, 1]) * 0.7071, 0.0026)
    for nm in ('strap 0', 'strap 1'):
        i = Q.part(nm); z = P[i, 2] - (-0.0185 if nm[-1] == '0' else -0.1110); s = np.where(np.abs(N[i, 0]) > 0.6, P[i, 1], P[i, 0]); rib = np.sin(z * 2 * math.pi / 0.0016) * np.sin(s * 2 * math.pi / 0.0016); Q.h[i] += rib * 0.00007; Q.col[i] *= (0.86 + 0.28 * (rib * 0.5 + 0.5))[:, None]
        for sg in (-1, 1):
            f = (N[i, 0] * sg > 0.7); y = P[i, 1] - BY - 0.0470; d = np.minimum(np.abs(sd_rrect(z, y, 0.0080, 0.0062, 0.0005)), np.minimum(np.abs(z * 0.61 - y * 0.79), np.abs(z * 0.61 + y * 0.79)) + (np.maximum(np.abs(z) - 0.0080, np.abs(y) - 0.0062) > 0) * 1.0); st = (d < 0.00045) & f & (np.sin((z + y) * 2 * math.pi / 0.0021) > -0.25); Q.col[i[st]] = srgb(96, 97, 98); Q.h[i[st]] += 0.00015
    i = Q.part('strap end*'); y = P[i, 1] - BY - 0.0120; zc = np.where(P[i, 2] > -0.065, -0.0185, -0.1110); z = P[i, 2] - zc; rib = np.sin(z * 2 * math.pi / 0.0016) * np.sin(y * 2 * math.pi / 0.0016); Q.h[i] += rib * 0.00007; d = np.abs(sd_rrect(z, y - 0.001, 0.0080, 0.0060, 0.003)); st = (d < 0.00045) & (np.sin((z * 1.7 + y) * 2 * math.pi / 0.0021) > -0.25); Q.col[i[st]] = srgb(96, 97, 98)
    i = Q.part('puck'); x, z = P[i, 0], P[i, 2] - (BZ + 0.006); f = N[i, 1] > 0.8; groove(Q, i, np.where(f, sd_rrect(x, z, 0.0225, 0.0370, 0.006), 1), 0.0003, 0.0003, 0.35); t = stamp(Q, i, -x, z - 0.018, 0.022, letters('RTK GNSS', 34)) * f; Q.col[i] = mix(Q.col[i], srgb(92, 94, 98), (t * 0.8)[:, None])
    i = Q.part('sensor box'); groove(Q, i, np.where(np.abs(N[i, 2]) < 0.5, P[i, 2] - 0.2085, 1), 0.0003, 0.0004, 0.6); groove(Q, i, np.where(N[i, 2] > 0.8, sd_rrect(P[i, 0] + 0.1010 - 0.0195, P[i, 1] + 0.003, 0.0095, 0.0085, 0.002), 1), 0.0003, 0.0004, 0.4)

    # ---- the controllers: a dark board with its parts, orange sockets with black mouths
    for s, n_ in ((1, 'left'), (-1, 'right')):
        i = Q.part('board ' + n_); x, z = P[i, 0], P[i, 2]; f = N[i, 1] > 0.7; g = np.floor(np.stack([x / 0.0052, z / 0.0046], 1)); k = noise(np.stack([g[:, 0] * 7.7, g[:, 1] * 5.3, g[:, 0] * 0], 1), 1.0, 1, 51); u = np.abs(np.mod(x / 0.0052, 1) - 0.5); v = np.abs(np.mod(z / 0.0046, 1) - 0.5); chip = f & (u < 0.34) & (v < 0.32) & (k > 0.42); Q.col[i[chip]] = np.where((k[chip] > 0.72)[:, None], srgb(170, 166, 150), srgb(18, 18, 20)); Q.h[i[chip]] += 0.0006; pad = f & ~chip & ((u > 0.40) | (v > 0.40)) & (np.mod(x / 0.0013 + z / 0.0013, 1) < 0.4); Q.col[i[pad]] = srgb(150, 122, 66); Q.metal[i[pad]] = 0.8
        i = Q.part('sockets ' + n_); f = N[i, 1] > 0.6; Q.col[i] = srgb(196, 92, 26); u = P[i, 0] - s * 0.0145; v = np.mod(P[i, 2] + 0.0240 + 0.0040, 0.0080) - 0.0040; m = f & (np.abs(u) < 0.0028) & (np.abs(v) < 0.0014); Q.col[i[m]] = srgb(10, 9, 9); Q.cav[i[m]] = 0.3
        i = Q.part('terminals ' + n_); f = N[i, 1] > 0.6; v = np.mod(P[i, 2] / 0.0056, 1) - 0.5; pit(Q, i, np.where(f, sd_rrect(P[i, 0] + s * 0.0130, v * 0.0056, 0.0082, 0.0019, 0.0006), 1), 0.0012, 0.0006, 0.75); w = f & (np.abs(np.abs(P[i, 0] + s * 0.0130) - 0.0060) < 0.0012) & (np.abs(v) < 0.22); Q.col[i[w]] = srgb(170, 168, 160); Q.metal[i[w]] = 1.0; Q.cav[i[w]] = 0.9
        i = Q.part('tray ' + n_); groove(Q, i, np.where(np.abs(N[i, 0]) > 0.7, P[i, 1] + 0.0005, 1), 0.0004, 0.0004, 0.4)
    i = Q.part('keys'); Q.col[i] = srgb(190, 88, 24)
    i = Q.part('regulator'); f = N[i, 1] < -0.8
    for k in range(9): pit(Q, i, np.where(f, sd_rrect(P[i, 0], P[i, 2] + 0.1620 - 0.0060 * (k - 4), 0.0300, 0.0016, 0.0012), 1), 0.0022, 0.0010, 0.55)
    f = N[i, 2] < -0.8; t = stamp(Q, i, -(P[i, 0] + 0.026), P[i, 1] + 0.036, 0.030, letters('BEC 12V 20A', 34)) * f; Q.h[i] += t * 0.0003; Q.col[i] *= (1 + 0.5 * t)[:, None]
    i = Q.part('pan'); f = N[i, 1] < -0.6
    for k in range(4): groove(Q, i, np.where(f, sd_rrect(P[i, 0], P[i, 2] + 0.0850 + 0.030, 0.0380 - 0.0060 * k, 0.0235 - 0.0050 * k, 0.004), 1), 0.0005, 0.0005, 0.35)
    # ---- the old pipe: rust breaking through its black
    i = Q.part('pipe'); k = sst(0.50, 0.66, noise(P[i], 34.0, 5, 61)); g = noise(P[i], 260.0, 3, 62); Q.col[i] = mix(srgb(44, 43, 42) * (0.8 + 0.5 * g)[:, None], srgb(98, 66, 46) * (0.6 + 0.8 * g)[:, None], (k * 0.75)[:, None]); Q.metal[i] = 0.55 * (1 - k); Q.rough[i] = 0.42 + 0.4 * k + (g - 0.5) * 0.2; Q.h[i] += k * (g - 0.4) * 0.00016
    # ---- a screw's head, once for them all
    i = Q.part('screw'); x, z = P[i, 0], P[i, 2]; d = np.hypot(x, z); hx = hexd(x, z); s = 1 - sst(0.00112, 0.00130, hx); Q.h[i] -= s * 0.0009; Q.cav[i] *= 1 - 0.86 * s; Q.col[i] = srgb(118, 117, 114) * (0.9 + 0.35 * sst(0.0016, 0.0024, d))[:, None]; Q.col[i] = mix(Q.col[i], srgb(16, 16, 17), (s * 0.85)[:, None]); Q.rough[i] = 0.34; Q.metal[i] = 1 - 0.7 * s; Q.wear_k[i] = 0
    i = Q.part('lean bolt'); d = np.hypot(P[i, 0], P[i, 2])
    i = Q.part('skid'); s = (P[i, 2] > 0.2150) | (P[i, 2] < -0.2000); Q.col[i[s]] *= 0.9

    # ================ what the years have done: dirt in the corners, paint gone from the edges, hair lines, dust on top ================
    n1 = noise(A.Pw, 60.0, 4, 71); n2 = noise(A.Pw, 420.0, 3, 72); screwed = np.isin(A.own, Q.part_ids(['screw']))
    big = np.where(screwed, 1.0, A.big); small = np.where(screwed, 1.0, A.small); e = np.where(screwed, 0.0, A.edge)
    wear = sst(0.30, 0.62, e * 0.95 + (n1 - 0.5) * 0.55 + (n2 - 0.5) * 0.30) * Q.wear_k; bare = {OLIVE: (146, 146, 138), DARK: (132, 130, 122), ANOD: (112, 113, 116), BLUE: (142, 148, 158), BRONZE: (176, 168, 150), CASE: (92, 93, 96), LIGHT: (206, 207, 208), CARBON: (96, 98, 101), BLADE: (112, 114, 117), RUBBER: (70, 71, 73), STEEL: (190, 190, 188), BRASS: (216, 186, 124)}
    for m, c in bare.items(): i = np.nonzero((M == m) & (wear > 0.002))[0]; k = wear[i] * (0.85 if m in (OLIVE, DARK, BLUE, ANOD, BRONZE) else 0.6); Q.col[i] = mix(Q.col[i], srgb(*c), k[:, None]); Q.metal[i] = np.maximum(Q.metal[i], k * (0.9 if m in (OLIVE, DARK, BLUE, ANOD, BRONZE) else 0.0)); Q.rough[i] = mix(Q.rough[i], 0.36, k * 0.6)
    painted = np.nonzero(np.isin(M, [OLIVE, DARK, BLUE, LIGHT, ANOD, CASE, BRONZE]) & ~screwed)[0]; s1 = scratches(A, painted, 5200, 81); s2 = scratches(A, painted, 700, 82, 18, 90); k = np.clip(s1 * 0.30 + s2 * 0.42, 0, 1) * (0.35 + 0.9 * n1[painted]); lt = np.isin(M[painted], [LIGHT]); Q.col[painted] = np.where(lt[:, None], Q.col[painted] * (1 - 0.35 * k)[:, None], mix(Q.col[painted], srgb(158, 158, 152), (k * 0.62)[:, None])); Q.h[painted] -= k * 0.00003; Q.rough[painted] += k * 0.05
    chips = sst(0.735, 0.775, noise(A.Pw, 210.0, 3, 83)) * np.isin(M, [OLIVE, BLUE, DARK]) * sst(0.42, 0.62, noise(A.Pw, 16.0, 2, 84)); Q.col = mix(Q.col, srgb(150, 150, 143)[None], (chips * 0.6)[:, None]); Q.metal = np.maximum(Q.metal, chips * 0.6); Q.h -= chips * 0.00006
    glassy = M == GLASS; dirt = np.clip((1 - small) * 1.15 + (n1 - 0.52) * 0.5, 0, 1) * ~glassy * ~screwed; Q.col = Q.col * (1 - 0.52 * dirt)[:, None]; Q.rough = np.clip(Q.rough + dirt * 0.16, 0.04, 1)
    dust = np.clip(sst(0.35, 0.95, A.Nw[:, 1]) * sst(0.42, 0.72, n1 * 0.7 + n2 * 0.3) * big, 0, 1) * ~glassy * ~screwed; Q.col = mix(Q.col, srgb(126, 120, 108)[None], (dust * 0.16)[:, None]); Q.rough = np.clip(Q.rough + dust * 0.12, 0.04, 1)
    Q.col *= (0.55 + 0.45 * Q.cav)[:, None]; Q.ao = np.clip(np.power(np.clip(big, 0, 1), 0.85) * (0.45 + 0.55 * np.clip(small * 1.25, 0, 1)) * (0.35 + 0.65 * Q.cav), 0, 1); return Q
Paint.part_ids = lambda self, names: [i for i, q in enumerate(self.A.names) if q in names]

def slopes(A, h):
    """the height's slope along the picture's right and down, true to size: each point against its neighbours of the same chart"""
    im = np.zeros(A.mask.shape, np.float32); im[A.mask] = h; ok = A.mask; own = np.full(A.mask.shape, -1, np.int32); own[A.mask] = A.own; cu = np.zeros(A.mask.shape + (3,), np.float32); cu[A.mask] = A.dU
    out = []
    for ax, d in ((1, A.dU), (0, A.dV)):
        f = np.roll(im, -1, ax); b = np.roll(im, 1, ax); P3 = np.zeros(A.mask.shape + (3,), np.float32); P3[A.mask] = A.P; st = np.zeros(A.mask.shape, np.float32); st[A.mask] = np.linalg.norm(d, axis=1)
        near = lambda k: np.roll(ok, k, ax) & (np.roll(own, k, ax) == own) & (np.linalg.norm(np.roll(P3, k, ax) - P3, axis=2) < st * 2.5 + 1e-6)
        kf, kb = near(-1), near(1); g = np.where(kf & kb, (f - b) * 0.5, np.where(kf, f - im, np.where(kb, im - b, 0))); out.append(g[A.mask] / np.maximum(st[A.mask], 1e-6))
    return out
def fill(img, mask):
    """what lies between the pieces takes the nearest one's paint (so that nothing bleeds in from far off)"""
    ix = ndimage.distance_transform_edt(~mask, return_distances=False, return_indices=True); return img[ix[0], ix[1]]
def save(path, a): cv2.imwrite(path, cv2.cvtColor(np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8), cv2.COLOR_RGB2BGR))
def main(out):
    t0 = time.time(); A = Atlas(os.path.join(out, 'atlas.npz')); print('points', len(A.t), '%.1f s' % (time.time() - t0), flush=True); A.light(32); print('light %.1f s' % (time.time() - t0), flush=True)
    Q = paint(A); print('paint %.1f s' % (time.time() - t0), flush=True); sx, sy = slopes(A, Q.h); L = np.sqrt(1 + sx * sx + sy * sy); full = lambda v: (lambda im: (im.__setitem__(A.mask, v), fill(im, A.mask))[1])(np.zeros(A.mask.shape + (3,), np.float32))
    save(os.path.join(out, 'drone_col.png'), full(np.clip(Q.col, 0, 1))); save(os.path.join(out, 'drone_nrm.png'), full(np.stack([sx / L * 0.5 + 0.5, sy / L * 0.5 + 0.5, Q.ao], 1))); m = full(np.stack([np.clip(Q.rough, 0.04, 1), np.clip(Q.metal, 0, 1), np.clip(Q.glow, 0, 1)], 1)); save(os.path.join(out, 'drone_mat.png'), cv2.resize(m, (SIZE // 2, SIZE // 2), interpolation=cv2.INTER_AREA)); print('done %.1f s' % (time.time() - t0))
if __name__ == '__main__': main(sys.argv[1])
