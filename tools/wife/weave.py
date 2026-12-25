"""What her clothes are woven of, near enough to see the threads: three pictures that go on in every direction: wool in twill, linen
   in plain weave, a knitted shawl. red, green: how the surface leans, blue: how high (its hollows are darker). -> w/wife_{wool,linen,knit}.webp"""
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates
import woman as M
N = 1024
def wave(r, n, k=3): f = np.fft.fftfreq(n) * n; w = np.exp(-(np.abs(f) / k) ** 2) * (f != 0); x = np.real(np.fft.ifft(np.fft.fft(r.normal(size=n)) * w)); return x / x.std()
def soft(r, s): a = gaussian_filter(r.normal(size=(N, N)), s, mode='wrap'); return a / a.std()
def threads(nx, ny, over, slub, r, ply=0.):
    """threads up (nx) and across (ny); over(i, j): the one across lies on top. -> height"""
    y, x = np.mgrid[0:N, 0:N] / N; X, Y = x * nx, y * ny; dx = np.stack([wave(r, N) for _ in range(nx)]) * .035; dy = np.stack([wave(r, N) for _ in range(ny)]) * .035; wx = 1 + slub * np.stack([wave(r, N, 7) for _ in range(nx)]); wy = 1 + slub * np.stack([wave(r, N, 7) for _ in range(ny)]); best = np.full((N, N), -9.); row, col = np.arange(N)[:, None], np.arange(N)[None]
    up = np.stack([over(np.arange(nx)[:, None], np.arange(ny)[None])]).reshape(nx, ny).astype(float)   # 1: across on top
    for way in (0, 1):
        P, Q, n, m, d, w, al, ac = (X, Y, nx, ny, dx, wx, row, col) if way == 0 else (Y, X, ny, nx, dy, wy, col, row); i0 = np.floor(P).astype(int)
        for o in (-1, 0, 1):
            i = (i0 + o) % n; al_ = np.broadcast_to(al, (N, N)); u = (P - i0 - o - .5 - d[i, al_]) / (.56 * w[i, al_]); q = Q - .5; j = np.floor(q).astype(int); f = q - j; f = f * f * (3 - 2 * f); a = up[i, j % m] if way == 0 else up[j % m, i]; b = up[i, (j + 1) % m] if way == 0 else up[(j + 1) % m, i]; lev = a * (1 - f) + b * f; lev = lev if way == 1 else 1 - lev; h = np.where(np.abs(u) < 1, np.sqrt(np.clip(1 - u * u, 0, 1)) * .62 + lev * .62 + ply * np.sin((Q * 2.6 + u * 1.2) * 2 * np.pi), -9.); best = np.maximum(best, h)
    return np.where(best < -1, 0, best)
def knit(nw, nc, r):
    """stitches: nw rows of them up the picture side by side, nc one over the other, each a V of two strands"""
    y, x = np.mgrid[0:N, 0:N] / N; X, Y = x * nw, y * nc; jit = np.stack([wave(r, N) for _ in range(nw)]) * .03; best = np.zeros((N, N)); i0 = np.floor(X).astype(int); j0 = np.floor(Y).astype(int)
    for oi in (-1, 0, 1):
        i = i0 + oi; cx = X - i - .5 - jit[i % nw, np.broadcast_to(np.arange(N)[:, None], (N, N))]
        for oj in (-1, 0, 1, 2):
            v = Y - (j0 + oj)   # (from the foot of the V up, a stitch and a half long)
            for s in (-1, 1):
                t = np.clip((v + .15) / 1.62, 0, 1); mx = s * (.06 + .235 * np.sin(t * 1.9)); sl = s * .235 * 1.9 * np.cos(t * 1.9) / 1.62 * nc / nw; u = (cx - mx) / (.265 * np.sqrt(1 + sl * sl)); arch = np.sin(np.pi * np.clip(t, .02, .98)) ** .6; tw = .055 * np.sin(2 * np.pi * (v * 2.1 - s * u * .55)) + .03 * np.sin(2 * np.pi * (v * 4.2 - s * u * 1.1)); h = np.where((np.abs(u) < 1) & (v > -.15) & (v < 1.47), np.sqrt(np.clip(1 - u * u, 0, 1)) * (.55 + .45 * arch) + .25 * arch + tw * (1 - u * u), 0); best = np.maximum(best, h)
    return best
def save(h, name, deep):
    from PIL import Image; h = (h - h.mean()) / h.std(); gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * deep; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * deep; l = np.sqrt(gx * gx + gy * gy + 1); o = np.stack([-gx / l * .5 + .5, gy / l * .5 + .5, np.clip(.5 + .19 * h, 0, 1)], -1); o = o.reshape(N // 2, 2, N // 2, 2, 3).mean((1, 3)); Image.fromarray((np.clip(o, 0, 1) * 255).round().astype(np.uint8)).save(M.W + 'wife_%s.webp' % name, quality=86, method=6)
def fibres(r, n, ln, h):
    """loose fibres that lie on the cloth"""
    o = np.zeros((N, N)); a = r.uniform(0, 6.283, n); x, y = r.uniform(0, N, n), r.uniform(0, N, n); k = r.normal(0, .02, n)
    for _ in range(int(ln)): x += np.cos(a); y += np.sin(a); a += k; o[y.astype(int) % N, x.astype(int) % N] = h
    return gaussian_filter(o, .8, mode='wrap')
if __name__ == '__main__':
    r = np.random.default_rng(4)
    save(gaussian_filter(threads(72, 72, lambda i, j: (i + j) % 4 < 2, .05, r, .05), 1.1, mode='wrap') + .10 * soft(r, 2) + 1.6 * fibres(r, 900, 60, .5), 'wool', .55)
    save(gaussian_filter(threads(60, 60, lambda i, j: (i + j) % 2 == 0, .15, r, .04), .9, mode='wrap') + .06 * soft(r, 3), 'linen', .60)
    save(gaussian_filter(knit(14, 20, r), 1.2, mode='wrap') + .05 * soft(r, 1.5) + 1.0 * fibres(r, 700, 70, .4), 'knit', .55)
