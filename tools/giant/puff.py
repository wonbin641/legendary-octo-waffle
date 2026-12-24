"""The clouds his steam, the dust and the smoke are drawn with, sixteen of them: ten billows, each a heap of soft balls upon
   balls seen from the front, and six thin wisps (a soft spot of smoke drawn out by eddies): which way each point leans
   (red, green), how deep in the folds it lies (blue), how thick it is there (alpha). -> w/giant_puff.webp, four by four"""
import numpy as np, cv2, concurrent.futures as cf
from scipy.ndimage import map_coordinates
from place import W, O
S = 160; N = S * 2
def out(f, al, x, y, lean):
    gx = cv2.Sobel(f, cv2.CV_64F, 1, 0, ksize=5) / 128 * N / 2; gy = -cv2.Sobel(f, cv2.CV_64F, 0, 1, ksize=5) / 128 * N / 2; g = lean; nn = np.sqrt((gx * g) ** 2 + (gy * g) ** 2 + 1); nx, ny = -gx * g / nn, -gy * g / nn
    fold = np.clip(.62 + (f - cv2.GaussianBlur(f, (0, 0), 16)) * 2.6 + (f - cv2.GaussianBlur(f, (0, 0), 40)) * 1.0, 0, 1); r = np.sqrt(x * x + y * y); al = np.clip(al * np.clip((1 - r) / .25, 0, 1) ** .7, 0, 1)
    return cv2.resize(np.dstack([fold, .5 + .5 * ny, .5 + .5 * nx, al]), (S, S), interpolation=cv2.INTER_AREA)
def billow(seed):
    rng = np.random.default_rng(100 + seed); y, x = np.mgrid[0:N, 0:N]; x = (x + .5) / N * 2 - 1; y = 1 - (y + .5) / N * 2; f = np.full((N, N), -.6); T = np.zeros((N, N)); B = []
    for i in range(6): a = (i + rng.uniform(-.35, .35)) * 2 * np.pi / 6; r = rng.uniform(.26, .44) if i else 0; B.append((r * np.cos(a) * 1.1, r * np.sin(a) * .9, rng.uniform(-.1, .1), rng.uniform(.30, .42), 0))
    for lv, (n, lo, hi) in enumerate(((7, .34, .56), (4, .36, .55)), 1):
        for (cx, cy, cz, r, _) in [b for b in B if b[4] == lv - 1]:
            for k in range(n): d = rng.normal(size=3); d[2] = abs(d[2]) * .9 + .15; d /= np.linalg.norm(d); B.append((cx + d[0] * r * .80, cy + d[1] * r * .80, cz + d[2] * r * .72, r * rng.uniform(lo, hi), lv))
    k = .030
    for (cx, cy, cz, r, lv) in B:
        d2 = (x - cx) ** 2 + (y - cy) ** 2; h = np.sqrt(np.maximum(r * r - d2, 0)); T += 2 * h; zz = np.where(d2 < r * r, cz + h, cz - (np.sqrt(d2) - r) * 2.2); f = np.maximum(f, zz) + k * np.log1p(np.exp(-np.abs(f - zz) / k))
    f = cv2.GaussianBlur(np.maximum(f, -.35), (0, 0), 3.0); al = 1 - np.exp(-cv2.GaussianBlur(T, (0, 0), 6) * 2.4); al = np.clip((al - .10) / .80, 0, 1); al = al * al * (3 - 2 * al); return out(f, al, x, y, .62)
def noise(rng, n, oct):
    a = np.zeros((n, n))
    for o in oct: g = rng.normal(size=(o + 3, o + 3)); c = np.linspace(1, o + 1, n); a += map_coordinates(g, np.meshgrid(c, c, indexing='ij'), order=3) / o ** .9
    return a
def wisp(seed):
    rng = np.random.default_rng(300 + seed); y, x = np.mgrid[0:N, 0:N]; x = (x + .5) / N * 2 - 1; y = 1 - (y + .5) / N * 2; u, v = x.copy(), y.copy()
    for o, s in ((2, .42), (4, .30), (8, .16)):   # (drawn out by eddies, the great first)
        p = noise(rng, N, (o,)) * o ** .9; dy, dx = np.gradient(p, 2 / N); sc = s / (np.abs(dx).mean() + np.abs(dy).mean()); u, v = u + dy * sc, v - dx * sc
    d = np.exp(-((u / .40) ** 2 + (v / .62) ** 2) ** 1.0); t = noise(rng, N, (4, 8, 16)); t = (t - t.mean()) / t.std(); d = d * np.clip(.80 + .28 * t, .12, 1.4); d = cv2.GaussianBlur(d, (0, 0), 2.2); al = np.clip(d * 1.05 - .04, 0, 1); return out(d * .55, al, x, y, .8)
def one(i): return billow(i) if i < 10 else wisp(i)
def run():
    A = np.zeros((S * 4, S * 4, 4))
    with cf.ProcessPoolExecutor(4) as ex:
        for i, im in enumerate(ex.map(one, range(16))): A[i // 4 * S:(i // 4 + 1) * S, i % 4 * S:(i % 4 + 1) * S] = im
    cv2.imwrite(W + 'giant_puff.webp', (A.clip(0, 1) * 255 + .5).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 90])
    n = A[:, :, [2, 1]] * 2 - 1; L = np.clip(.50 + .5 * (n[:, :, 0] * .5 + n[:, :, 1] * .8), 0, 1.1)[:, :, None] * (.55 + .5 * A[:, :, :1]) * np.array([.94, .97, 1.0]) + .12; bg = np.array([.30, .26, .24]); cv2.imwrite(O + 'puff.png', ((bg * (1 - A[:, :, 3:]) + L * A[:, :, 3:]) * 255).clip(0, 255).astype(np.uint8))
if __name__ == '__main__': run()
