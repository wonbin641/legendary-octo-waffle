"""The fine grain of his skin as one tile: small cells parted by creases, pores at some of their corners, faint blotches.
   Red and green: how the surface leans; blue: how light it is. -> w/giant_pore.webp"""
import numpy as np, cv2
from scipy.spatial import cKDTree
from place import W
S = 512
def cells(n, seed, st=(1.0, 1.0)):
    rg = np.random.default_rng(seed); g = int(round(np.sqrt(n))); y, x = np.mgrid[:g, :g]; p = np.stack([x + .5 + rg.uniform(-.42, .42, x.shape) + .5 * (y % 2), y + .5 + rg.uniform(-.42, .42, x.shape)], 2).reshape(-1, 2) / g % 1; q = np.concatenate([p + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)]); yy, xx = np.mgrid[:S, :S]; u = np.c_[(xx.ravel() + .5) / S, (yy.ravel() + .5) / S]; d, i = cKDTree(q * st).query(u * st, k=3); return (d[:, 1] - d[:, 0]).reshape(S, S) * g, (d[:, 2] - d[:, 0]).reshape(S, S) * g, i[:, 0].reshape(S, S) % len(p), p
def wrapblur(a, s): k = int(s * 4) + 1; b = cv2.copyMakeBorder(a.astype(np.float32), k, k, k, k, cv2.BORDER_WRAP); return cv2.GaussianBlur(b, (0, 0), s)[k:-k, k:-k]
def run():
    rg = np.random.default_rng(7); e1, c1, i1, _ = cells(34 ** 2, 1); e2, c2, i2, p2 = cells(15 ** 2, 2); h = -1.0 * np.exp(-(e1 / .13) ** 1.3) - .9 * np.exp(-(e2 / .10) ** 1.3) + .25 * rg.random(i1.max() + 1)[i1]; pore = np.exp(-(c2 / .28) ** 2) * (rg.random(i2.max() + 1)[i2] < .8); h = h - 1.6 * pore; h = wrapblur(h, 1.3); dx, dy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2; k = .30 / np.percentile(np.hypot(dx, dy), 95)
    b = wrapblur(rg.normal(size=(S, S)), 24); b /= b.std(); b2 = wrapblur(rg.normal(size=(S, S)), 7); b2 /= b2.std(); lt = np.clip(.62 + .10 * b + .05 * b2 + .16 * (h - h.mean()) / h.std() * .5, 0, 1); o = np.stack([np.clip(.5 - dx * k, 0, 1), np.clip(.5 - dy * k, 0, 1), lt], 2); cv2.imwrite(W + 'giant_pore.webp', (o[:, :, ::-1] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 92])
if __name__ == '__main__': run()
