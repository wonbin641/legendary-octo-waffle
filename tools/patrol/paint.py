"""격투 순찰 로봇의 그림 세 장: python paint.py <작업 폴더> → patrol_col(색), patrol_nrm(결의 기울기 둘, 그늘), patrol_mat(거칠기, 쇠붙이, 빛)
그림의 점마다 그 자리가 부품의 어디인지 알아내서, 곱게 지은 표면의 결을 가벼운 모델에 옮기고 이음선·나사·밑창의 골·모서리의 닳은 자국·때를 그 자리에서 계산해요.
사진은 색과 자리를 재는 데만 썼어요."""
import sys, os, math, time
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np, numba as nb, cv2
from multiprocessing import get_context
from scipy import ndimage
from scipy.spatial import cKDTree
from unwrap import *
model.load()   # (first: it has to be the one that brings the parts' files in)
from legs import SOLES, TOES, toe_pad
RANGE = 1.5   # the steepest lean the picture can hold; it is written as its root (fine steps where the skin is nearly flat: they show in a shine)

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

# ---------------------------------------------------------------- what each point of the picture is ----------------------------------------------------------------
_G = {}
def _bake(job):   # the finely built skin under each point: its facing, and how sharply it turns there
    i, name, off = job; w = _G['by'][i]; RV, RN, RT = raw(_G['work'], name); p, m = _G['P'][w].astype(np.float32), _G['N'][w].astype(np.float32); over = _G['centre'][i] & (p[:, 0] < 0); p[over, 0] *= -1; m[over, 0] *= -1; sc = scene_of(RV[RT]); more = bend(RV, RN, RT); du, dv = _G['dU'][w].astype(np.float32), _G['dV'][w].astype(np.float32); du[over, 0] *= -1; dv[over, 0] *= -1; n = np.zeros_like(p); ok = np.zeros(len(p), bool); k = np.zeros((len(p), 2), np.float32); c = np.zeros(len(p), np.float32)
    for a, b in ((-0.3, -0.1), (0.1, -0.3), (0.3, 0.1), (-0.1, 0.3)): q, g, e = truth(sc, RN, RT, p + du * a + dv * b, m, 2.0 * off + 1.5, more); n += np.where(g[:, None], q, 0); k += e * g[:, None]; c += g; ok |= g   # (four looks a point: its edges come out smooth)
    n = np.where(ok[:, None], n, m); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9; k /= np.maximum(c, 1)[:, None]; n[over, 0] *= -1; return i, n, ok, k[:, 0], k[:, 1]   # (what a middle piece's rim points say beyond the middle is the other side's)
def _rays(job):   # how much of its sky is open: far (a hand's breadth and more) and near
    a, b, rays = job; P, N = _G['P'][a:b] + _G['N'][a:b] * _G['up'][a:b, None], _G['Nt'][a:b]; n = len(P); D = dirs(rays); x, y = basis(N); rng = np.random.default_rng(a); th = rng.random(n) * np.pi * 2; c, s = np.cos(th)[:, None], np.sin(th)[:, None]; x, y = x * c + y * s, y * c - x * s
    d = (x[:, None] * D[None, :, :1] + y[:, None] * D[None, :, 1:2] + N[:, None] * D[None, :, 2:]).reshape(-1, 3).astype(np.float32); R = 130.0; h = _G['whole'].run(np.repeat((P + N * 0.45).astype(np.float32), rays, 0), d, np.full(len(d), R, np.float32), query='DISTANCE').reshape(n, rays)
    return a, np.where(h > R - 0.5, 1.0, np.clip(h / R, 0, 1) ** 0.75 * 0.8).mean(1).astype(np.float32), np.clip(h / 9.0, 0, 1).mean(1).astype(np.float32)
class Atlas:
    def __init__(self, work):
        z = np.load(os.path.join(work, 'atlas.npz')); self.names = [str(n) for n in z['names']]; self.n = len(self.names); by = {q['name']: q for q in model.load()}; self.q = [by[n] for n in self.names]; self.mat_of = np.array([q['mat'] for q in self.q]); g = lambda k: np.concatenate([z['%s%d' % (k, i)][z['T%d' % i]] for i in range(self.n)])
        U = g('U') * SIZE; own = np.concatenate([np.full(len(z['T%d' % i]), i) for i in range(self.n)]); P, N, G = g('V'), g('N'), g('G'); tid = -np.ones((SIZE, SIZE), np.int32); best = np.full((SIZE, SIZE), 1e9); bary = np.zeros((SIZE, SIZE, 3)); raster(U.astype(np.float64), tid, best, bary, 1.9)
        self.mask = tid >= 0; self.t = tid[self.mask]; b = bary[self.mask]; self.own = own[self.t]; self.mat = self.mat_of[self.own]; bc = np.clip(b, 0, 1); bc /= bc.sum(1)[:, None]; self.xy = np.argwhere(self.mask)
        self.P = np.einsum('ij,ijk->ik', b, P[self.t]).astype(np.float32); f = lambda A: np.einsum('ij,ijk->ik', bc, A[self.t]); self.N = f(N); self.N /= np.linalg.norm(self.N, axis=1)[:, None] + 1e-12; self.T = f(G[..., :3]); self.T -= self.N * (self.T * self.N).sum(1)[:, None]; self.T /= np.linalg.norm(self.T, axis=1)[:, None] + 1e-12; self.B = np.cross(self.N, self.T) * G[self.t, 0, 3:4]
        e1 = P[:, 1] - P[:, 0]; e2 = P[:, 2] - P[:, 0]; u1 = U[:, 1] - U[:, 0]; u2 = U[:, 2] - U[:, 0]; det = u1[:, 0] * u2[:, 1] - u2[:, 0] * u1[:, 1]; det = np.where(np.abs(det) < 1e-9, 1e-9, det)   # (how far one dot to the right and one down go on the piece)
        self.dU = ((e1 * u2[:, 1:2] - e2 * u1[:, 1:2]) / det[:, None])[self.t]; self.dV = ((e2 * u1[:, 0:1] - e1 * u2[:, 0:1]) / det[:, None])[self.t]; self.Nt = self.N.astype(np.float32).copy(); self.k = np.zeros(len(self.P), np.float32); self.up = np.zeros(len(self.P), np.float32); o = np.argsort(self.own, kind='stable'); cut_ = np.searchsorted(self.own[o], np.arange(self.n + 1)); self.by = [o[cut_[i]:cut_[i + 1]] for i in range(self.n)]
        _G.update(P=self.P, N=self.N, dU=self.dU, dV=self.dV, by=self.by, work=work, centre=[q['centre'] for q in self.q]); lost = {}; self.work = work; self.key = hashlib.md5(open(os.path.join(work, 'atlas.npz'), 'rb').read()).hexdigest(); self.kept = os.path.join(work, 'baked.npz')
        if os.path.exists(self.kept) and str(np.load(self.kept)['key']) == self.key: k = np.load(self.kept); self.Nt, self.k, self.big, self.small = k['Nt'], k['k'], k['big'], k['small']; return   # (the same model as last time)
        with get_context('fork').Pool(4) as pool:
            for i, n, ok, k, up in pool.imap_unordered(_bake, sorted([(i, self.names[i], float(z['off'][i])) for i in range(self.n)], key=lambda j: -len(self.by[j[0]])), chunksize=1): self.Nt[self.by[i]] = n; self.k[self.by[i]] = k; self.up[self.by[i]] = up; lost[self.names[i]] = (int((~ok).sum()), len(ok))
        print('  points %d, without a true skin under them %d:' % (len(self.P), sum(v[0] for v in lost.values())), sorted(((v[0], round(v[0] / v[1], 2), k) for k, v in lost.items()), reverse=True)[:12], flush=True); self.light()
    def soft(self, v, s): im = np.zeros(self.mask.shape, np.float32); im[self.mask] = v; k = self.mask.astype(np.float32); return (cv2.GaussianBlur(im, (0, 0), s) / np.maximum(cv2.GaussianBlur(k, (0, 0), s), 1e-4))[self.mask]
    def light(self, rays=28):
        A = []
        for q in self.q: d = np.load(os.path.join(self.work, 'seen', q['name'].replace(' ', '_') + '.npz')); t = d['V'][d['T']]; A += [t, (t * np.array([-1, 1, 1], np.float32))[:, ::-1]]
        _G.update(Nt=self.Nt, up=self.up, whole=scene_of(np.concatenate(A))); n = len(self.P); step = 40000; self.big = np.zeros(n, np.float32); self.small = np.zeros(n, np.float32)
        with get_context('fork').Pool(4) as pool:
            for a, b, c in pool.imap_unordered(_rays, [(i, min(n, i + step), rays) for i in range(0, n, step)]): self.big[a:a + len(b)] = b; self.small[a:a + len(b)] = c
        self.big = self.soft(self.big, 1.7); self.small = self.soft(self.small, 0.9); np.savez(self.kept, key=self.key, Nt=self.Nt, k=self.k, big=self.big, small=self.small)

# ---------------------------------------------------------------- the paint ----------------------------------------------------------------
VIEW = {'front': (0, 1, 2, 1.0), 'back': (0, 1, 2, -1.0), 'side': (2, 1, 0, 1.0), 'in': (2, 1, 0, -1.0), 'top': (0, 2, 1, 1.0), 'below': (0, 2, 1, -1.0)}   # what is right and up in the measured pictures, which way one looks along, from which side
class Paint:
    """what is being painted: colour, roughness, metal, light, and a height (px) whose slopes make the relief"""
    def __init__(self, A): n = len(A.P); self.A = A; self.col = np.zeros((n, 3), np.float32); self.rough = np.full(n, 0.5, np.float32); self.metal = np.zeros(n, np.float32); self.glow = np.zeros(n, np.float32); self.h = np.zeros(n, np.float32); self.cav = np.ones(n, np.float32)
    def of(self, *names):
        ids = [i for i, q in enumerate(self.A.names) if any(q == nm or (nm.endswith('*') and q.startswith(nm[:-1])) for nm in names)]; assert ids, names; return np.concatenate([self.A.by[i] for i in ids])
    def lay(self, view, pts, idx, step=0.4):
        """a line drawn on a picture, laid on the skin of these pieces: its places in space, every step"""
        a, b, c, s = VIEW[view]; q = np.asarray(pts, float); out = []
        for p0, p1 in zip(q, q[1:]): n = max(1, int(np.ceil(np.linalg.norm(p1 - p0) / step))); out.append(p0 + (p1 - p0) * (np.arange(n)[:, None] / n))
        q = np.concatenate(out + [q[-1:]]); P = self.A.P[idx]; w = self.A.N[idx][:, c] * s > 0.08; P = P[w]; t = cKDTree(P[:, [a, b]]); r = np.full((len(q), 3), np.nan)
        near = t.query_ball_point(q, 1.6)
        for i, m in enumerate(near):
            if len(m): m = np.array(m); d = P[m, c] * s; m = m[d > d.max() - 3.0]; r[i] = P[m].mean(0); r[i, a], r[i, b] = q[i]
        ok = np.isfinite(r[:, 0])
        if ok.sum() < 0.5 * len(r): print('  (a line found only', int(ok.sum()), 'of its', len(r), 'places:', view, pts[0], ')')
        r = r[ok]; r[:, c] = ndimage.uniform_filter1d(r[:, c], 5, mode='nearest'); return r
    def seam(self, view, pts, names, w=0.72, depth=0.75, dark=0.5, lip=0.0, fade=0):
        """a fine gap between two shells"""
        idx = self.of(*names); L = self.lay(view, pts, idx); s = VIEW[view]; d, j = cKDTree(L).query(self.A.P[idx], distance_upper_bound=w * 4 + 1.0); g = np.isfinite(d) & (self.A.N[idx][:, s[2]] * s[3] > 0.0); i, d = idx[g], d[g]; k = 1 - sst(w * 0.45, w * 1.25, d)
        if fade: k = k * np.clip(np.minimum(j[g], 1e9) / fade, 0, 1) if fade > 0 else k * np.clip((len(L) - 1 - j[g]) / -fade, 0, 1)
        self.h[i] -= depth * k; self.cav[i] *= 1 - dark * k
        if lip: self.h[i] += lip * np.exp(-((d - w * 1.6) / (w * 0.7)) ** 2)
    def flat(self, view, at, idx, reach):
        """the places round a point of a picture, laid flat on the skin there: which points, how far right and up of it each is"""
        a, b, c, s = VIEW[view]; P = self.A.P[idx]; N = self.A.Nt[idx]; w = (np.abs(P[:, a] - at[0]) < 2.0) & (np.abs(P[:, b] - at[1]) < 2.0) & (N[:, c] * s > 0.15); assert w.any(), ('nothing there', view, at); o = P[w]; o = o[o[:, c] * s > (o[:, c] * s).max() - 3.0].mean(0); m = np.linalg.norm(P - o, axis=1) < reach * 1.5; n = N[m & (N[:, c] * s > 0.1)].mean(0); n /= np.linalg.norm(n); up = np.zeros(3); up[b] = 1.0; up -= n * (up @ n); up /= np.linalg.norm(up); r = np.cross(up, n) * (1 if view != 'x' else 1)
        q = P[m] - o; g = (np.abs(q @ n) < 5.0) & (N[m] @ n > 0.45); return idx[m][g], q[g] @ r, q[g] @ up
    def screw(self, view, at, names, r=2.7, metal=None, kind='six'):
        """a screw's head let into the skin: the dark ring round it, its face, the socket"""
        i, x, y = self.flat(view, at, self.of(*names), r * 3.2); d = np.hypot(x, y); ring = np.exp(-((d - r * 1.16) / (r * 0.20)) ** 2); face = 1 - sst(r * 0.92, r * 1.08, d); self.h[i] -= 0.75 * ring; self.cav[i] *= 1 - 0.62 * ring; a = np.arctan2(y, x)
        s = 1 - sst(r * 0.34, r * 0.46, d * (1 + 0.16 * np.cos(6 * a))) if kind == 'six' else 1 - sst(r * 0.10, r * 0.2, np.minimum(np.abs(x), np.abs(y)) + np.maximum(0, d - r * 0.5)); self.h[i] -= 0.8 * s; self.cav[i] *= 1 - 0.7 * s
        if metal is not None: self.col[i] = mix(self.col[i], srgb(*metal), face[:, None]); self.metal[i] = np.maximum(self.metal[i], face); self.rough[i] = mix(self.rough[i], 0.34, face)
    def ring(self, view, at, names, r, w=0.7, depth=0.5, dark=0.35):
        i, x, y = self.flat(view, at, self.of(*names), r * 2.4); k = np.exp(-((np.hypot(x, y) - r) / w) ** 2); self.h[i] -= depth * k; self.cav[i] *= 1 - dark * k
def scratches(A, idx, n, seed, lo=5, hi=46):
    """hair lines at every slant over some pieces: how deep each point is in one"""
    rng = np.random.default_rng(seed); im = np.zeros(A.mask.shape, np.float32); xy = A.xy[idx]
    for k in range(n):
        y, x = xy[rng.integers(len(xy))]; a = rng.normal(0.6, 0.9) if rng.random() < 0.7 else rng.random() * np.pi; L = rng.uniform(lo, hi) * rng.random() ** 0.5; bd = rng.normal(0, 0.10); pts = []
        for s in np.linspace(0, 1, 7): q = a + bd * s; pts.append((x + L * s * math.cos(q), y + L * s * math.sin(q)))
        cv2.polylines(im, [np.round(np.array(pts) * 16).astype(np.int32)], False, float(rng.uniform(0.25, 1.0)), 1, cv2.LINE_AA, 4)
    return im[A.mask][idx]
# what turns on an axle was turned on a lathe: which pieces, a place on the axle, the way it runs
TURNED = [(('hip disc', 'hip drum', 'hip joint'), (95, 721, 14), (1, 0, 0)), (('knee wheels', 'knee axle'), (100, 408, 3), (1, 0, 0)), (('ankle wheels', 'ankle axle', 'ankle rings'), (117, 74, -25), (1, 0, 0)), (('elbow wheels', 'elbow axle'), (234, 935, -22), None), (('ear wheel', 'ear collar'), (57, 1301, 17), (1, 0, 0)), (('pad disc', 'shoulder drum', 'shoulder axle'), (140, 1105, -14), None), (('clavicle disc',), None, None)]
from arms import UA
RODS = [('waist piston', (80, 940, 56), (70, 833, 73), 59.8, 107, (214, 214, 212)), ('waist piston behind', (44, 916, -45), (79, 836, -25), 57.3, 81, (196, 194, 190)), ('triceps ram', UA(-1.5, 104, -33.5), UA(2.5, 172, -32), 41.4, 59.4, (200, 198, 194)), ('hip ram 1', (58, 752, 30), (86, 697, 36), 45.4, 61, (196, 194, 190)), ('hip ram 2', (44, 726, 24), (74, 672, 30), 23, 57, (180, 176, 170)), ('thigh ram 1', (31, 694, 26), (66, 566, 30), 102.4, 124, (196, 194, 190)), ('thigh ram 2', (25, 662, 0), (54, 512, 6), 103.4, 153, (196, 194, 190)), ('calf ram', (109, 256, -55), (113.5, 87, -62), 78.4, 150.2, (176, 175, 173))]   # which piece, from where to where its axle runs, where along it the bright rod begins and ends, its colour
def turned(A, idx, at=None, way=None):
    """how far each point is from the axle its piece was turned on (found from the piece itself where it is not given), and along it"""
    P, N = A.P[idx].astype(np.float64), A.Nt[idx].astype(np.float64)
    if way is None:   # (the axle is what the facings of a turned piece all lie on or stand square to: the way most of the flat faces look)
        w, v = np.linalg.eigh((N[:, :, None] * N[:, None]).mean(0)); way = max(v.T, key=lambda q: (np.abs(N @ q) > 0.985).mean())
    way = np.asarray(way, float); way /= np.linalg.norm(way)
    if at is None or True:   # (and where the side faces' lines meet)
        s = np.abs(N @ way) < 0.25; n = N[s] - (N[s] @ way)[:, None] * way; n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9; M = np.eye(3)[None] - n[:, :, None] * n[:, None] - way[:, None] * way[None]; q = P[s] - (P[s] @ way)[:, None] * way; c = np.linalg.lstsq(M.sum(0), np.einsum('ijk,ik->j', M, q), rcond=None)[0]
        if at is not None and np.linalg.norm((c - np.asarray(at, float)) - ((c - np.asarray(at, float)) @ way) * way) > 9: c = np.asarray(at, float)
    d = P - c; h = d @ way; return np.linalg.norm(d - h[:, None] * way, axis=1), h, way, c
def paint(A):
    Q = Paint(A); P, M = A.P, A.mat; n1 = noise(P, 0.012, 4, 3); n2 = noise(P, 0.075, 3, 11); n3 = noise(P, 0.42, 2, 23); edge = sst(0.10, 0.55, A.k); fold = sst(0.10, 0.5, -A.k); near = A.small; big = A.big
    def base(k, col, rough, metal, var, rv): w = np.nonzero(M == k)[0]; Q.col[w] = srgb(*col) * (1 + ((n1[w] - 0.5) * var * 3 + (n2[w] - 0.5) * var * 1.6)[:, None]); Q.rough[w] = rough + (n1[w] - 0.5) * rv * 1.6 + (n2[w] - 0.5) * rv; Q.metal[w] = metal; return w
    # the porcelain shells: a little blue, smudged where hands and boots have been, dust in the corners, hair lines
    w = base(WHITE, (208, 213, 215), 0.215, 0.0, 0.012, 0.09); pearl = noise(P[w], 0.021, 3, 61); Q.col[w] *= mix(srgb(250, 254, 259), srgb(260, 257, 248), sst(0.32, 0.68, pearl)[:, None]); s = 0.45 * scratches(A, w, 3000, 5, 5, 40); dust = np.clip((1 - near[w]) * 1.5 - 0.12, 0, 1) * (0.55 + 0.9 * n2[w]); Q.col[w] = mix(Q.col[w], srgb(150, 146, 138), np.clip(dust * 0.55, 0, 0.7)[:, None]); Q.col[w] *= (1 - 0.055 * s)[:, None]; Q.rough[w] += 0.10 * s + 0.22 * dust; low = np.clip((130 - P[w, 1]) / 130, 0, 1); Q.col[w] = mix(Q.col[w], srgb(158, 152, 142), (low ** 1.4 * 0.30 * sst(0.38, 0.72, n1[w] * 0.5 + n2[w] * 0.5))[:, None]); Q.rough[w] += low * 0.10
    e = edge[w] * sst(0.45, 0.72, n2[w] * 0.6 + n3[w] * 0.4); Q.col[w] = mix(Q.col[w], srgb(226, 229, 230), (edge[w] * 0.35)[:, None]); Q.col[w] = mix(Q.col[w], srgb(140, 136, 130), (e * 0.16)[:, None])
    # the works: dark bronze steel, brushed; bright where its edges have been rubbed, oily black in the folds
    for k, col, r, met, hi, grain in ((METAL, (118, 110, 101), 0.335, 1.0, (206, 197, 184), 0.10), (DARK, (66, 62, 58), 0.46, 0.9, (120, 113, 105), 0.08), (STEEL, (182, 177, 168), 0.25, 1.0, (225, 221, 213), 0.06), (BRIGHT, (196, 190, 180), 0.22, 1.0, (232, 228, 220), 0.05)):
        w = base(k, col, r, met, 0.045, 0.12)
        if not len(w): continue
        p = P[w]; br = noise(np.stack([p[:, 0] * 1.6, p[:, 1] * 0.09, p[:, 2] * 1.6], 1), 1.0, 2, 31 + k); mo = noise(p, 0.19, 3, 91 + k); Q.col[w] *= (1 + (br - 0.5) * grain * 0.9 + (mo - 0.5) * grain * 2.4)[:, None]; Q.rough[w] += (br - 0.5) * 0.05 + (mo - 0.5) * 0.16; e = edge[w] * (0.55 + 0.75 * n2[w]); Q.col[w] = mix(Q.col[w], srgb(*hi), np.clip(e * 0.62, 0, 0.85)[:, None]); Q.rough[w] -= 0.07 * e; g = np.clip((1 - near[w]) * 1.7 - 0.25 + fold[w] * 0.35, 0, 1) * (0.7 + 0.6 * n2[w]); Q.col[w] = mix(Q.col[w], srgb(27, 25, 23), np.clip(g * 0.78, 0, 0.86)[:, None]); Q.rough[w] += 0.24 * g; Q.metal[w] *= 1 - 0.55 * np.clip(g, 0, 1)
    # the rods that slide in the cylinders are ground bright
    for nm, a, b, s0, s1, tone in RODS:
        i = Q.of(nm); a, b = np.asarray(a, float), np.asarray(b, float); t = (b - a) / np.linalg.norm(b - a); s = (P[i] - a) @ t; k = sst(s0, s0 + 0.8, s) * (1 - sst(s1 - 0.8, s1, s)) * (0.35 + 0.65 * near[i]); ln = noise(np.stack([s * 1.9, np.zeros(len(i)), np.zeros(len(i))], 1), 1.0, 2, 17); Q.col[i] = mix(Q.col[i], srgb(*tone) * (0.97 + 0.06 * ln)[:, None], k[:, None]); Q.rough[i] = mix(Q.rough[i], 0.17 + 0.10 * ln, k); Q.metal[i] = mix(Q.metal[i], 1.0, k)
    for names, at, way in TURNED:
        for nm in names:
            i = Q.of(nm); r, h, ax, c = turned(A, i, at, way); face = np.abs(A.Nt[i] @ ax); q = np.where(face > 0.5, r, h); a = noise(np.stack([q * 2.3, np.zeros(len(i)), np.zeros(len(i))], 1), 1.0, 2, 77); Q.col[i] *= (1 + (a - 0.5) * 0.26)[:, None]; Q.rough[i] += (a - 0.5) * 0.14; Q.h[i] += (a - 0.5) * 0.05
    w = base(RUBBER, (40, 39, 38), 0.60, 0.0, 0.05, 0.10); Q.col[w] = mix(Q.col[w], srgb(82, 79, 75), np.clip(edge[w] * 0.34 + (n2[w] - 0.5) * 0.2, 0, 1)[:, None]); Q.col[w] *= (0.55 + 0.45 * near[w])[:, None]
    # the eyes: glass, lit from behind, brightest where the lamp stands
    w = np.nonzero(M == GLOW)[0]; p = P[w]; d = np.hypot((p[:, 0] - 29.0) / 1.25, (p[:, 1] - 1304.3)); Q.col[w] = mix(srgb(176, 205, 222), srgb(74, 96, 112), sst(3.0, 12.5, d)[:, None]); Q.rough[w] = 0.10; Q.metal[w] = 0.0; Q.glow[w] = 0.16 + 0.84 * (1 - sst(1.5, 10.5, d)); r = np.exp(-((d - 7.4) / 0.8) ** 2); Q.col[w] *= (1 - 0.35 * r)[:, None]; Q.glow[w] *= 1 - 0.45 * r
    # ---- the gaps between the shells, the screws (places read off the front, side and back pictures)
    H = ('face',); Q.seam('front', [(56, 1355), (45, 1368), (35, 1375), (25, 1378.5), (19.5, 1368), (0, 1367.5)], H); Q.seam('side', [(27, 1399), (25.5, 1386), (23.5, 1372)], H); Q.seam('side', [(-24, 1356.5), (-31, 1365), (-37, 1372), (-30, 1380)], H, fade=-30); Q.seam('back', [(53, 1355), (40, 1366), (25, 1373), (0, 1376)], H); Q.seam('back', [(26, 1375), (26, 1383)], H, 0.7, 0.7)
    Q.screw('back', (24, 1365.5), H, 2.2); Q.screw('back', (27, 1312.5), H + ('nape plate',), 2.2)
    C = ('chest shell',); Q.screw('front', (19, 1100), C, 2.6); Q.ring('front', (35, 1127), C, 3.4, 0.7, 0.35, 0.25); Q.seam('side', [(-93, 1110), (-84, 1113.5), (-73, 1118)], C + ('yoke',), 0.7, 0.4, 0.3); Q.seam('back', [(62.5, 1031), (57, 1018), (51.5, 1005)], C); Q.seam('back', [(116, 1025), (100, 1002), (84.5, 979)], C, 0.75, 0.5, 0.35); Q.screw('back', (62, 1112), C, 3.2)
    B = ('belly *',); Q.screw('front', (37, 911), B, 2.6, (150, 142, 131)); Q.screw('front', (32, 856), B, 2.6, (150, 142, 131)); E_ = ('pelvis shell',); Q.seam('front', [(35, 776), (44, 766), (56, 752)], E_); Q.screw('front', (28.3, 752.5), E_, 2.6); L = ('pelvis plate', 'pelvis rim'); Q.seam('front', [(33.6, 800), (29, 786), (24, 770)], L, 0.9, 1.0, 0.7, 0.25); Q.screw('front', (21, 791.5), L, 3.0, (150, 142, 131)); Q.screw('front', (45.5, 797), L, 3.0, (150, 142, 131))
    Q.seam('side', [(-60.2, 807), (-58, 795), (-54.8, 785), (-45, 777)], E_); Q.screw('side', (-61, 783), E_, 2.6)
    T = ('thigh shell',); Q.seam('side', [(13.5, 686), (13.5, 668), (13, 650)], T); Q.seam('side', [(7.5, 484), (6.5, 462), (6, 440)], T); K = ('shin shell',); Q.ring('side', (0.6, 357.6), K, 4.0, 0.8, 0.6, 0.5); Q.screw('side', (0.6, 357.6), K, 2.0); Q.seam('side', [(-23.2, 227.6), (-16.8, 207), (-14.4, 175), (-15, 123), (-24, 116), (-24.7, 100)], K); Q.screw('side', (-19.7, 112.8), K, 1.9); Q.ring('back', (102, 337.5), K, 3.0, 0.65, 0.4, 0.3); Q.seam('back', [(99.5, 275), (100, 287.5), (111.5, 287.5), (113.5, 275)], K, 0.7, 0.45, 0.32); Q.screw('back', (100.8, 357.5), ('knee cup behind',), 2.8, (150, 142, 131)); Q.screw('front', (103, 358), ('knee pad', 'kneecap', 'shin shell', 'knee cup'), 2.4)
    A_ = ('forearm shell',); Q.seam('side', [(-17, 888), (-12.9, 885.4), (-8.4, 880.9), (1.4, 879.6), (12.1, 878.2), (21, 873.8), (30, 865.7), (40.7, 851.4), (51.4, 837)], A_, 0.75, 0.6, 0.45, fade=-24); Q.seam('side', [(-31.6, 881.8), (-29, 871), (-18.2, 853.2), (-7.5, 842.5), (6.8, 837)], A_, 0.75, 0.55, 0.42, fade=-24); Q.seam('side', [(49.6, 777.3), (50, 781.8), (67.5, 789), (72, 786.3), (69.5, 778)], A_, 0.75, 0.55, 0.42)
    Q.screw('back', (262, 869), A_, 2.0); Q.screw('back', (323, 766), A_, 2.0); O = ('arm shell',); Q.seam('side', [(-7.8, 992), (-5.1, 987), (-1.1, 977.5), (2.4, 966.3), (2.6, 958)], O); Q.screw('side', (4.6, 1039.7), O, 2.2); Q.screw('side', (0.5, 996.2), O, 2.0); Q.ring('front', (169, 1050), O, 2.4, 0.6, 0.35, 0.3); Q.screw('side', (4, 1111), ('pad shell', 'pad disc'), 2.0)
    # ---- the soles: ridges across inside a rim
    for names, polys, every in ((('sole',), SOLES, 6.4), (('toe pad *',), [toe_pad(t) for t in TOES], 5.0)):
        i = Q.of(*names); p = P[i]; dn = A.Nt[i][:, 1] < -0.6; o = np.full(len(i), 1e9, np.float32)
        for q in polys: o = np.minimum(o, poly(p[:, 0], p[:, 2], q))
        g = (0.5 + 0.5 * np.cos((p[:, 2] + 0.18 * np.abs(np.mod(p[:, 0], 24) - 12)) * 2 * np.pi / every)) ; k = sst(0.42, 0.62, g) * sst(-1.6, -2.8, o) * dn; Q.h[i] -= 1.5 * k; Q.cav[i] *= 1 - 0.72 * k; Q.col[i] = mix(Q.col[i], srgb(96, 92, 86), (dn * (1 - k) * sst(0.35, 0.8, n2[i]) * 0.55)[:, None])
    Q.col *= (0.25 + 0.75 * Q.cav)[:, None]; Q.rough += (1 - Q.cav) * 0.25; Q.ao = np.clip(big ** 0.9 * (0.35 + 0.65 * near) * (0.3 + 0.7 * Q.cav) * 1.10, 0, 1); return Q
def slopes(A, h):
    """the skin's lean at each point, as the game's own axes there say it: the true skin's facing, and the painted relief on it"""
    im = np.zeros(A.mask.shape, np.float32); im[A.mask] = h; own = np.full(A.mask.shape, -1, np.int32); own[A.mask] = A.own; P3 = np.zeros(A.mask.shape + (3,), np.float32); P3[A.mask] = A.P; out = []
    for ax, d in ((1, A.dU), (0, A.dV)):
        st = np.zeros(A.mask.shape, np.float32); st[A.mask] = np.linalg.norm(d, axis=1); near = lambda k: (np.roll(own, k, ax) == own) & (np.linalg.norm(np.roll(P3, k, ax) - P3, axis=2) < st * 2.5 + 1e-6); kf, kb = near(-1), near(1); f = np.roll(im, -1, ax); b = np.roll(im, 1, ax); out.append(np.where(kf & kb, (f - b) * 0.5, np.where(kf, f - im, np.where(kb, im - b, 0)))[A.mask])
    a, b, c = (A.dU * A.dU).sum(1), (A.dU * A.dV).sum(1), (A.dV * A.dV).sum(1); det = np.maximum(a * c - b * b, 1e-9); g = ((c * out[0] - b * out[1]) / det)[:, None] * A.dU + ((a * out[1] - b * out[0]) / det)[:, None] * A.dV; n = A.Nt - g; z = np.maximum((n * A.N).sum(1), 0.12); return (n * A.T).sum(1) / z, (n * A.B).sum(1) / z
def fill(img, mask): ix = ndimage.distance_transform_edt(~mask, return_distances=False, return_indices=True); return img[ix[0], ix[1]]   # (what lies between the pieces takes the nearest one's paint)
def save(path, a): cv2.imwrite(path, cv2.cvtColor(np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8), cv2.COLOR_RGB2BGR))
def main(work):
    t0 = time.time(); A = Atlas(work); print('true skin and light %.0f s' % (time.time() - t0), flush=True); Q = paint(A); print('paint %.0f s' % (time.time() - t0), flush=True); sx, sy = slopes(A, Q.h); print('  leans over %.1f: %.2f%% of the points' % (RANGE, 100 * ((np.abs(sx) > RANGE) | (np.abs(sy) > RANGE)).mean()))
    enc = lambda s: np.sign(s) * np.sqrt(np.clip(np.abs(s) / RANGE, 0, 1)) * (127 / 255) + 128 / 255
    def full(v): im = np.zeros(A.mask.shape + (3,), np.float32); im[A.mask] = v; return fill(im, A.mask)
    save(os.path.join(work, 'patrol_col.png'), full(np.clip(Q.col, 0, 1))); save(os.path.join(work, 'patrol_nrm.png'), full(np.stack([enc(sx), enc(sy), Q.ao], 1))); m = full(np.stack([np.clip(Q.rough, 0.05, 1), np.clip(Q.metal, 0, 1), np.clip(Q.glow, 0, 1)], 1)); save(os.path.join(work, 'patrol_mat.png'), cv2.resize(m, (SIZE // 2, SIZE // 2), interpolation=cv2.INTER_AREA)); print('done %.0f s' % (time.time() - t0))
if __name__ == '__main__': main(sys.argv[1])
