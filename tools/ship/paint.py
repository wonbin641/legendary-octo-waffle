"""the ship's materials close up: eight squares of a picture (godot/art/ship/mats.webp), each a surface by itself: how it leans (r, g) and
how light and how worn it is there (b: half as it is). Made here from noise and simple shapes; nothing photographed.
    python paint.py <out.webp> [size]      (and <out>_low.webp beside it)
Squares, in shipart.gd's order: 0 paint (2 m), 1 cast metal (1 m), 2 floor plate (1 m), 3 leather (0.8 m), 4 the padded door (whole), 5 brushed brass (0.5 m),
6 the ceiling's panel (1 m), 7 the runner's weave (0.5 m)"""
import sys
import cv2
import numpy as np

rng = np.random.default_rng(41)
def noise(n, lo, hi=None, slope=1.0, ax=(1.0, 1.0)):
    """noise that repeats, its waves between lo and hi to the square, the short ones weaker by slope; ax: stretched along an axis"""
    f = np.fft.fftfreq(n) * n; fx, fy = np.meshgrid(f * ax[0], f * ax[1]); r = np.hypot(fx, fy); hi = hi or n / 2
    a = np.where((r >= lo) & (r <= hi), np.maximum(r, 1e-6) ** -slope, 0.0); z = np.fft.ifft2(np.fft.fft2(rng.normal(size=(n, n))) * a).real; return z / z.std()
def blur(z, s): return cv2.GaussianBlur(np.pad(z, 64, mode='wrap').astype(np.float32), (0, 0), s)[64:-64, 64:-64] if s > 0 else z
def lean(h, size):   # h: heights in metres on a square so wide; how far it leans along u and along v (v up the picture's columns)
    n = h.shape[0]; d = size / n; return (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / (2 * d), (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / (2 * d)
def cells(n, k, jitter=0.9):
    """a pebbled skin: the distance to the nearest and the next of k x k points, wrapped"""
    p = np.stack(np.meshgrid(np.arange(k), np.arange(k)), -1).reshape(-1, 2) + 0.5 + rng.uniform(-jitter / 2, jitter / 2, (k * k, 2)); p = p / k * n; y, x = np.mgrid[0:n, 0:n].astype(np.float32); d1 = np.full((n, n), 1e9, np.float32); d2 = d1.copy()
    r = int(np.ceil(1.8 * n / k)); idx = np.zeros((n, n), np.int32)
    for i, (a, b) in enumerate(p):
        ys = np.arange(int(b) - r, int(b) + r + 1); xs = np.arange(int(a) - r, int(a) + r + 1); Y, X = np.meshgrid(ys, xs, indexing='ij'); d = np.hypot(X + .5 - a, Y + .5 - b).astype(np.float32); yy, xx = Y % n, X % n; o1 = d1[yy, xx]; o2 = d2[yy, xx]
        d2[yy, xx] = np.where(d < o1, o1, np.minimum(o2, d)); d1[yy, xx] = np.minimum(o1, d); idx[yy, xx] = np.where(d < o1, i, idx[yy, xx])
    return d1 / n * k, d2 / n * k, idx
def scratches(n, m, L=(0.02, 0.18), w=1, ang=None, a=(0.3, 1.0)):
    z = np.zeros((n, n), np.float32)
    for _ in range(m):
        x, y = rng.uniform(0, n, 2); t = rng.uniform(0, np.pi) if ang is None else rng.normal(ang[0], ang[1]); l = rng.uniform(*L) * n; k = rng.uniform(*a); c = rng.normal(0, 0.25); pts = []
        for s in np.linspace(0, 1, 9): pts.append((x + np.cos(t + c * s) * l * s, y + np.sin(t + c * s) * l * s))
        for ox in (-n, 0, n):
            for oy in (-n, 0, n):
                q = np.array([(px + ox, py + oy) for px, py in pts]); 
                if q.max(0).min() < 0 or q.min(0).max() > n: continue
                cv2.polylines(z, [np.round(q * 16).astype(np.int32)], False, float(k), w, cv2.LINE_AA, 4)
    return z
def pack(h, size, d, gain=1.0):
    gx, gy = lean(h, size); return np.stack([np.clip(0.5 + 0.5 * gx * gain, 0, 1), np.clip(0.5 + 0.5 * gy * gain, 0, 1), np.clip(d, 0, 1)], -1)

def paint(n, k_=1.0):   # a sprayed coat: hardly any grain, faint brushing by hands and cloths, thin scratches, a few chips
    m = noise(n, 1, 6, 1.0); f = noise(n, 60, 260, 0.6); s = scratches(n, 90, (0.01, 0.10), 1, None, (0.15, 0.6)); run = noise(n, 2, 90, 0.9, (1.0, 8.0))
    h = f * 5e-6 + noise(n, 8, 40, 1.0) * 2.2e-5 - s * 1.0e-5; return pack(h, 2.0, 0.5 + m * 0.013 + run * 0.007 + f * 0.008 - s * 0.07, k_)
def cast(n, k_=1.0):   # painted cast iron: a fine pimpled skin, darker in its hollows, rubbed on its heights
    a = noise(n, 40, 200, 0.7); b = noise(n, 6, 40, 1.0); s = scratches(n, 60, (0.02, 0.2), 1, None, (0.2, 0.9)); h = a * 3.4e-5 + b * 4e-5 - s * 2e-5; return pack(h, 1.0, 0.5 + a * 0.045 + noise(n, 1, 8, 1.0) * 0.025 + s * 0.16, k_)
def floor(n, k_=1.0):   # a plate of hard rubber, rows of small raised lozenges, scuffed where people walk
    y, x = np.mgrid[0:n, 0:n] / n; k = 20; r = (y * k) % 1.0; row = np.floor(y * k); u = (x * k / 2 + 0.5 * (row % 2)) % 1.0
    dx = np.abs(u - 0.5) * 2.0; dy = np.abs(r - 0.5); d = np.maximum(dx / 0.72, dy / 0.17); t = blur(np.clip((1 - d) * 5 + 0.5, 0, 1).astype(np.float32), n / 1024 * 1.2)
    m = noise(n, 1, 9, 1.0); f = noise(n, 60, 300, 0.5); s = scratches(n, 120, (0.02, 0.22), 1, None, (0.2, 0.8)); h = t * 7e-4 + f * 1.2e-5 - s * 3e-5; return pack(h, 1.0, 0.47 + m * 0.022 + f * 0.018 + (t - 0.3) * 0.06 + s * 0.07, k_)
def hide(n, k, size, wrinkle=1.0):
    d1, d2, i = cells(n, k); e = np.clip((d2 - d1) * 1.5, 0, 1); peb = blur((1 - (1 - e) ** 2).astype(np.float32), n / 1024 * 0.9); big = noise(n, 3, 14, 1.0); crease = 1 - np.exp(-np.abs(noise(n, 5, 40, 1.0, (1.0, 2.2))) * 7.0); crease = 1 - (1 - crease) * np.clip(noise(n, 2, 6, 1.0) * 0.9, 0, 1); tone = rng.normal(0, 1, i.max() + 1)[i]
    h = peb * 1.0e-4 * (size / k / 0.006) ** 0.5 + big * 1.0e-4 * wrinkle + crease * 1.3e-4 * wrinkle; return h, 0.5 + (peb - 0.7) * 0.09 + big * 0.030 + (crease - 0.95) * 0.09 * wrinkle + tone * 0.007
def leather(n, k_=1.0): h, d = hide(n, 200, 0.8, 0.3); return pack(h, 0.8, d, k_)
def padded(n, k_=1.0):   # a store's door in leather: padded flutes between two seams, a border, stitches along every seam (1.54 x 1.93 m)
    W, H = 1.538, 1.928; y, x = np.mgrid[0:n, 0:n]; u = (x + .5) / n * W; v = (y + .5) / n * H; hh, d = hide(n, 300, 1.0, 0.35); h = hh * 0.9
    e = np.minimum(np.minimum(u, W - u), np.minimum(v, H - v)); st = np.zeros((n, n)); low = np.zeros((n, n)); dark = np.zeros((n, n))
    def seam(dist, along, on):   # a groove with thread either side of it
        g = np.exp(-(dist / 0.0045) ** 2) * on; low[:] = np.maximum(low, g)
        for s in (-1, 1):
            p = (along / 0.013) % 1.0; t = np.clip((0.36 - np.abs(p - 0.5)) * 12, 0, 1) * np.clip((0.0017 - np.abs(dist - s * 0.0105)) / 0.0008, 0, 1) * on; st[:] = np.maximum(st, t); dark[:] = np.maximum(dark, np.exp(-((dist - s * 0.0105) / 0.004) ** 2) * on * 0.5)
    b = 0.115; inx = (u > b - 0.02) & (u < W - b + 0.02); iny = (v > b - 0.02) & (v < H - b + 0.02)
    for q, on in [(u - b, iny), (u - (W - b), iny)]: seam(q, v, on * 1.0)
    for q, on in [(v - b, inx), (v - (H - b), inx)]: seam(q, u, on * 1.0)
    # the flutes: upright rolls inside the border, down to a plain band where the pull is
    band = H - 0.47; m = 9; w = (W - 2 * b) / m; ins = (u > b) & (u < W - b) & (v > b) & (v < band); p = (u - b) / w; r = np.abs(p - np.round(p)) * w
    seam(v - band, u, inx * 1.0); g = np.exp(-(r / 0.0042) ** 2) * ins; low[:] = np.maximum(low, g); roll = np.sqrt(np.clip(1 - (2 * (p % 1.0) - 1) ** 2, 0, 1)) * ins; h = h + roll * 0.0075 * np.clip(np.minimum(v - b, band - v) / 0.03, 0, 1)
    h = h - low * 0.0030 + st * 0.0010; gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / (2 * W / n); gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / (2 * H / n)
    d = d - low * 0.30 - dark * 0.10 + st * 0.42 + (roll - 0.7) * 0.05 * ins; rim = np.clip(e / 0.02, 0, 1); d = d * (0.75 + 0.25 * rim)
    return np.stack([np.clip(0.5 + 0.5 * gx * k_, 0, 1), np.clip(0.5 + 0.5 * gy * k_, 0, 1), np.clip(d, 0, 1)], -1)
def brass(n, k_=1.0):   # brushed along u, with fingers' marks and darker spots of tarnish
    b = noise(n, 1, 400, 0.35, (50.0, 1.0)); m = noise(n, 1, 10, 1.1); s = scratches(n, 50, (0.02, 0.15), 1, None, (0.2, 0.7)); return pack(b * 2.2e-6 - s * 5e-6, 0.5, 0.52 + b * 0.030 + m * 0.010 - s * 0.10, k_)
def ceil(n, k_=1.0):   # sheet metal pierced with rows of small holes in the middle of each half metre
    y, x = np.mgrid[0:n, 0:n] / n; k = 40; u = (x * k) % 1 - .5; row = np.floor(y * k); u = ((x * k + 0.5 * (row % 2)) % 1) - .5; v = (y * k) % 1 - .5; hole = np.clip((0.21 - np.hypot(u, v)) * 12, 0, 1); px = (x * 2) % 1; py = (y * 2) % 1; on = (np.abs(px - .5) < .39) & (np.abs(py - .5) < .39); hole = blur((hole * on).astype(np.float32), n / 1024 * 0.8)
    a = noise(n, 50, 220, 0.6); return pack(-hole * 9e-4 + a * 1.1e-5, 1.0, 0.5 + noise(n, 1, 8, 1.0) * 0.02 - hole * 0.42 + a * 0.02, k_)
def runner(n, k_=1.0):   # a hard-wearing woven runner: a basket weave of thick yarn
    y, x = np.mgrid[0:n, 0:n] / n; k = 64; X = x * k; Y = y * k; c = (np.floor(X) + np.floor(Y)) % 2; fx = X % 1 - .5; fy = Y % 1 - .5
    a = np.where(c > 0, np.sqrt(np.clip(1 - (fy * 2.1) ** 2, 0, 1)) * (0.75 + 0.25 * np.cos(fx * np.pi)), np.sqrt(np.clip(1 - (fx * 2.1) ** 2, 0, 1)) * (0.75 + 0.25 * np.cos(fy * np.pi))); a = blur(a.astype(np.float32), n / 1024 * 0.8); f = noise(n, 100, 400, 0.3); m = noise(n, 1, 8, 1.0)
    return pack(a * 6.5e-4 + f * 1.6e-5, 0.5, 0.40 + a * 0.16 + f * 0.030 + m * 0.010, k_)

MAPS = [paint, cast, floor, leather, padded, brass, ceil, runner]
RELIEF = [40, 6, 3, 12, 1, 40, 2.5, 2]   # how many times as steep each is drawn as it is (shipart.gd's RELIEF undoes it): a coat of paint leans by thousandths, which a picture's 256 steps and its packing would make squares of
def main(out, n=1024):
    ims = []
    for m, k in zip(MAPS, RELIEF): q = m(n, k); ims.append(q)
    sheet = np.concatenate(ims, 0); cv2.imwrite(out, cv2.cvtColor((sheet * 255).round().astype(np.uint8), cv2.COLOR_RGB2BGR), [cv2.IMWRITE_WEBP_QUALITY, 90])
    # half the size for the lowest quality, where nothing leans: only how light and how worn (b)
    low = np.concatenate([cv2.resize(q[..., 2], (n // 2, n // 2), interpolation=cv2.INTER_AREA) for q in ims], 0); cv2.imwrite(out.replace('.webp', '_low.webp'), cv2.merge([(low * 255).round().astype(np.uint8)] * 3), [cv2.IMWRITE_WEBP_QUALITY, 90]); return ims
if __name__ == '__main__':
    import os
    n = int(sys.argv[2]) if len(sys.argv) > 2 else 1024; ims = main(sys.argv[1], n); print([[round(float(x.mean()), 2) for x in np.moveaxis(i, -1, 0)] + [round(float(i[..., 0].std()), 3), round(float(i[..., 2].std()), 3)] for i in ims], os.path.getsize(sys.argv[1]) // 1024, 'KB')
