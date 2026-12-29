"""Her eye's picture: the front of the ball seen straight on (2048 x 2048, the ball's edge at 1/1.04): brown iris with its fibres, a dark
   ring, the pupil; the white with a warm shade and faint veins. -> w/eye_col.png; where the iris ends: IRIS of the ball's radius"""
import numpy as np, cv2, colour as C
from place import *
IRIS = .545; PUP = .30; SZ = 2048; EXT = 1.04
def paint(seed=3):
    rg = np.random.default_rng(seed); y, x = np.mgrid[0:SZ, 0:SZ]; x = (x + .5) / SZ * 2 - 1; y = 1 - (y + .5) / SZ * 2; x, y = x * EXT, y * EXT; r = np.hypot(x, y); a = np.arctan2(y, x); k = r / IRIS; ss = lambda p, q, t: (lambda u: u * u * (3 - 2 * u))(np.clip((t - p) / (q - p), 0, 1)); lin = lambda *c: C.lin(np.array(c, float) / 255.)
    def ring_noise(n, sm, sd): v = np.random.default_rng(sd).normal(0, 1, n); f = np.fft.rfft(v); f *= np.exp(-(np.arange(len(f)) / sm) ** 2); v = np.fft.irfft(f, n); return v / v.std()
    u = (a / (2 * np.pi)) % 1; samp = lambda v, q: np.interp(q % 1, np.linspace(0, 1, len(v) + 1), np.r_[v, v[:1]]); f1 = samp(ring_noise(4096, 260, 1), u + .012 * np.sin(k * 5)); f2 = samp(ring_noise(4096, 700, 2), u + .02 * k); f3 = samp(ring_noise(4096, 90, 4), u); wob = samp(ring_noise(2048, 22, 9), u)
    c0, c1, c2 = lin(74, 54, 38), lin(104, 81, 60), lin(94, 72, 53); m = k[..., None]; c = c0 + (c1 - c0) * ss(PUP + .02, .66 + .03 * 1, k + .02 * wob)[..., None]; c = c + (c2 - c) * ss(.66, .92, k)[..., None]; c = c * (1 + .10 * f1 * ss(PUP, .55, k) * ss(1., .8, k) + .05 * f2 * ss(PUP, .5, k) + .07 * f3)[..., None].clip(.45, 1.7); c = c * (1 - .07 * np.exp(-((k - .56 - .02 * wob) / .05) ** 2))[..., None]; c = c * (1.0 - .30 * y / IRIS * np.clip(k, 0, 1))[..., None]   # (lighter below, as the light falls through it)
    c = c + (lin(44, 33, 25) - c) * (.70 * ss(.84, 1.03, k + .012 * wob))[..., None]; c = c + (lin(22, 11, 7) - c) * ss(PUP + .17, PUP - .10, k + .008 * wob)[..., None]
    w = lin(222, 207, 200) * (1 - .26 * ss(.60, 1.0, r))[..., None]; w = w + (lin(204, 146, 134) - w) * (.60 * ss(.66, .97, np.abs(x)))[..., None]; v = np.zeros((SZ, SZ), np.float32)
    for i in range(46):
        s = 1 if i % 2 else -1; p = np.array([s * rg.uniform(.86, .99), rg.uniform(-.45, .45)]); d = np.array([-s, rg.normal(0, .35)]); q = []
        for j in range(rg.integers(14, 30)): q.append(p.copy()); d += rg.normal(0, .28, 2); d /= np.linalg.norm(d); p = p + d * .012
        q = np.round((np.array(q) / EXT * [1, -1] + 1) / 2 * SZ * 8).astype(np.int32); cv2.polylines(v, [q], False, float(rg.uniform(.15, .5)), int(rg.integers(1, 4)), cv2.LINE_AA, 3)
    v = cv2.GaussianBlur(v, (0, 0), 1.6) * ss(.58, .75, r); w = w + (lin(190, 90, 84) - w) * (v * .5)[..., None]; o = w + (c - w) * ss(1.065, 1.012, k)[..., None]; o = o * (1 - .08 * np.exp(-((k - 1.03) / .05) ** 2) * (k > .99))[..., None]; return np.clip(o, 0, 1).astype(np.float32)
def ball(c, rb, look, n=64, bulge=.055):
    """the ball about c, looking along `look`: points, normals, places in its picture, triangles (its clear front bulges a little)"""
    look = np.array(look, float) / np.linalg.norm(look); rt = np.cross([0, 1, 0], look); rt /= np.linalg.norm(rt); up = np.cross(look, rt); th = np.linspace(0, np.pi * .62, n + 1); ph = np.linspace(0, 2 * np.pi, 2 * n + 1)[:-1]; t, p = np.meshgrid(th, ph, indexing='ij'); b = 1 + bulge * np.clip(1 - (np.sin(t) / (IRIS * 1.08)) ** 2, 0, 1) ** 1.2 * (t < np.pi / 2); d = np.stack([np.sin(t) * np.cos(p), np.sin(t) * np.sin(p), np.cos(t)], -1); V = (d * b[..., None]).reshape(-1, 3); uv = np.stack([d[..., 0], -d[..., 1]], -1).reshape(-1, 2) / EXT / 2 + .5; i = np.arange((n + 1) * 2 * n).reshape(n + 1, 2 * n); a0, a1, b0, b1 = i[:-1], np.roll(i, -1, 1)[:-1], i[1:], np.roll(i, -1, 1)[1:]; Tn = np.concatenate([np.stack([a0, b0, b1], -1).reshape(-1, 3), np.stack([a0, b1, a1], -1).reshape(-1, 3)]); M = np.stack([rt, up, look]); X = V @ M * rb + c; N = np.zeros_like(X)
    fn = np.cross(X[Tn[:, 1]] - X[Tn[:, 0]], X[Tn[:, 2]] - X[Tn[:, 0]])
    for k in range(3): np.add.at(N, Tn[:, k], fn)
    return X, N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12), uv, Tn
if __name__ == '__main__': a = paint(); cv2.imwrite(W + 'eye_col.png', (C.srgb(a) * 255).round().astype(np.uint8)[..., ::-1]); cv2.imwrite(O + 'eye.jpg', cv2.resize((C.srgb(a) * 255).astype(np.uint8)[..., ::-1], (700, 700), interpolation=cv2.INTER_AREA))
