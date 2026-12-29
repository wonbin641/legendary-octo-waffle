"""The grain of a glove's leather, a tile of it: small swellings with creases between them (leans in r and g, how high in b).
   python grain.py <out.webp>"""
import sys, numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter
from PIL import Image
n = 512; rg = np.random.default_rng(9); C = []
while len(C) < 620:   # (none too near another: the edges of the tile are one another's neighbours)
    q = rg.random((30, 2)); d = [np.min(np.linalg.norm((np.array(C) - a + .5) % 1 - .5, axis=1)) if C else 1 for a in q]; C.append(q[int(np.argmax(d))] if len(C) % 3 else q[0])
C = np.array(C); A = np.concatenate([C + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)]); y, x = np.mgrid[0:n, 0:n] / n; F = np.fft.fftfreq(n)[:, None] ** 2 + np.fft.fftfreq(n)[None] ** 2
lump = lambda s, seed: (lambda q: q / q.std())(np.real(np.fft.ifft2(np.fft.fft2(np.random.default_rng(seed).standard_normal((n, n))) * np.exp(-F * (s * n) ** 2))))
wx, wy = lump(.05, 1) * .008, lump(.05, 2) * .008; d, _ = cKDTree(A).query(np.stack([x + wx, y + wy], -1).reshape(-1, 2), k=2); e = (d[:, 1] - d[:, 0]).reshape(n, n); h = 1 - np.exp(-e / .010); h = h * (1 + .16 * lump(.02, 3)) + .10 * lump(.004, 4); h = gaussian_filter(h, .8, mode='wrap'); gy, gx = np.gradient(np.pad(h, 1, mode='wrap')); k = 6.5
s = np.stack([.5 - gx[1:-1, 1:-1] * k * .5, .5 - gy[1:-1, 1:-1] * k * .5, (h - h.min()) / (h.max() - h.min())], -1); Image.fromarray((np.clip(s, 0, 1) * 255).round().astype(np.uint8)).save(sys.argv[1], quality=88, method=6)
