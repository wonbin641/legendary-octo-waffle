"""His pictures as webp: the skin's two (4096), the heads' and arms' two (2048), and one small one that repeats all over him (grain: the
   pores, creases and mottling no picture of all of him is fine enough for).  -> w/*.webp, which pack.gd puts in with the meshes
   (so there is no importer's copy of each with its mipmaps: the game makes those, and a phone takes them at half the size)"""
import numpy as np, os
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
from scipy.spatial import cKDTree
from place import WK
def grain(S=512, seed=5):
    """red, green: how it slopes; blue: how light it is (.5: as it was)"""
    rng = np.random.default_rng(seed); y, x = np.mgrid[:S, :S] / S; P = np.stack([x.ravel(), y.ravel()], 1); f = np.hypot(np.fft.fftfreq(S)[:, None], np.fft.rfftfreq(S)[None]) * S
    def cloud(lo, hi): a = np.fft.irfft2(np.fft.rfft2(rng.normal(size=(S, S))) * np.exp(-(f / hi) ** 2) * (1 - np.exp(-(f / lo) ** 2)), s=(S, S)); return a / a.std()
    def cells(n): d = cKDTree(rng.random((n, 2)), boxsize=1).query(P, 2)[0] * np.sqrt(n); return (d[:, 1] - d[:, 0]).reshape(S, S), d[:, 0].reshape(S, S)
    a, _ = cells(420); b, _ = cells(2600); _, c = cells(900); crease = np.exp(-(a / .10) ** 2); fine = np.exp(-(b / .16) ** 2); pore = np.exp(-(c / .16) ** 2); vein = np.exp(-(cloud(3, 9) / .10) ** 2) * (cloud(1, 3) > 0); m = cloud(3, 14); h = -1.5 * crease - .55 * fine - 1.3 * pore + .8 * vein + .35 * cloud(20, 90) + .5 * m
    g = lambda k: (np.roll(h, -1, k) - np.roll(h, 1, k)) * .5; k = .55; l = .5 + .10 * m + .06 * cloud(18, 60) - .16 * crease - .07 * fine - .18 * pore - .08 * vein; I = np.stack([.5 - .5 * np.tanh(g(1) * k), .5 - .5 * np.tanh(g(0) * k), l], 2); return np.clip(I * 255 + .5, 0, 255).astype(np.uint8)
def one(j):
    a, to, q = j; Image.MAX_IMAGE_PIXELS = None; I = Image.fromarray(grain()) if a is None else Image.open(WK + a + '.png').convert('RGB'); I.save(WK + to + '.webp', 'WEBP', quality=q, method=6); return to, I.size[0], '%.2f MB' % (os.path.getsize(WK + to + '.webp') / 1e6)
if __name__ == '__main__':
    with ThreadPoolExecutor(4) as ex: print(list(ex.map(one, [('col', 'skin', 80), ('bump', 'bump', 74), ('pcol', 'folk', 82), ('pbump', 'folkbump', 82), (None, 'grain', 84)])))
