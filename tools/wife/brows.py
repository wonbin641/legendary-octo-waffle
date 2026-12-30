"""How high her brows stand in the takes, measured in the pictures themselves (brows.py v1 v3). The finder guesses a brow that is half hidden under a fringe from what faces are like, and laid hers
   1.5 mm too high: she looked troubled as she smiled. So the dark line over her left eye (the one the fringe leaves free) is looked for in the film and in the game's own picture of the same frame
   (wife_show.tscn --box=face, as for mpgame.py; every sixth frame will do), over the middle of the eye's dark, both through the film's lens. What the game's stands too high it is let down.
   Picture g and the first frame of video 3 are one picture, and paint.py lays her brows as far over her (smaller) eyes as that picture's: what the film's blur and the game's darker lashes do
   to the measure (BLUR) is known by that; after her brows were painted elsewhere it has to be read anew, off the first frame. -> browup, browdown in w/smiled_*.npz, taken in by takes.py"""
import sys, os, json, pickle, numpy as np, cv2
from place import *
from scipy.ndimage import gaussian_filter1d as gf, median_filter
BLUR, UP, DOWN, MOST = -1.16, 2.2, 1.0, .7   # (dots of the film; so far does the whole of browup lift her brow, so far does the whole of browdown let it down; no more of that than this: a whole one scowls)
def height(m, e, s, R=22):
    """m: a picture, e: about where the eye is in it, s: so many of its dots to one of the film -> how high the brow lies over the eye's dark, how thick it is, how dark (dots of the film)"""
    k = 8 / s; M = np.float32([[k, 0, -e[0] * k + R * 8], [0, k, -e[1] * k + R * 8]]); a = cv2.warpAffine(m, M, (2 * R * 8, 2 * R * 8), flags=cv2.INTER_CUBIC).astype(float) @ [.114, .587, .299]; c = cv2.GaussianBlur(a, (0, 0), 6); w = c[R * 8 - 40:R * 8 + 40, R * 8 - 40:R * 8 + 40]
    q = np.exp(-((w - w.min()) / 14) ** 2); y, x = np.mgrid[:80, :80]; ey, ex = ((q * t).sum() / q.sum() + R * 8 - 40 for t in (y, x)); o = []
    for dx in (-3, 0, 3):
        z = gf(cv2.blur(a, (9, 1))[:, int(ex + dx * 8)], 2.5)[max(int(ey - R * 8), 0):int(ey - 76)]; j = [t for t in range(6, len(z) - 6) if z[t] == z[t - 6:t + 7].min()]
        if not j: continue
        t = max(j); base = max(z[t:t + 60].max(), 1); half = (base + z[t]) / 2; u, d = t, t
        while u > 0 and z[u] < half: u -= 1
        while d < len(z) - 1 and z[d] < half: d += 1
        if u > 0 and 2.4 < (d - u) / 8 < 7.5 and z[t] < base * .62: o.append(((ey - max(int(ey - R * 8), 0) - (u + d) / 2) / 8, (d - u) / 8, z[t] / base))
    return np.median(o, 0) if o else np.full(3, np.nan)
if __name__ == '__main__':
    of = os.environ.get('HEADS', O + 'f_H%s_%04d.jpg')
    for n in sys.argv[1:] or ('v1', 'v3'):
        f = pickle.load(open(W + n + '.pkl', 'rb'))['f']; g = pickle.load(open(W + 'gface_%s.pkl' % n, 'rb')); lk = g['looks']; g = g['face']; box = json.load(open(W + 'cams.json'))[n]['face']; cap = cv2.VideoCapture(os.environ['WIFE_WORK'] + '/vid/%s.mp4' % n); F = len(f); h = np.full((F, 2), np.nan)
        for i in range(F):
            ok, film = cap.read()
            if not ok or i not in g or 'face' not in f[i] or not os.path.exists(of % (n, i)): continue
            q = f[i]['face']; a, b = q[362, :2], q[263, :2]
            if abs(q[1, 0] - (q[33, 0] + b[0]) / 2) > .22 * np.linalg.norm(b - q[33, :2]): continue
            m = cv2.imread(of % (n, i)); k = m.shape[0] / (box[i][2] - box[i][0]); h[i, 0] = height(film, (a + b) / 2, 1)[0]; h[i, 1] = height(m, ((g[i][362, :2] + g[i][263, :2]) / 2 - box[i][:2]) * k, k)[0]
        t = np.arange(F); ok = np.isfinite(h).all(1); d = h[ok, 0] + BLUR - h[ok, 1]; far = np.abs(t[:, None] - t[ok]).min(1); near = np.exp(-np.clip(far - 6, 0, None) / 10); d = median_filter(np.interp(t, t[ok], d), 13, mode='nearest') * near + np.median(d) * (1 - near); u = lk[:, 8] - lk[:, 9]; at = gf(np.where(u > 0, u * UP, u * DOWN) + gf(d, 5, mode='nearest'), 3, mode='nearest'); u = np.where(at > 0, at / UP, -MOST * np.tanh(-at / DOWN / MOST))   # (seen too much from the side to be measured: as the finder read it, less what it is wrong by on the whole)
        z = dict(np.load(W + 'smiled_%s.npz' % n)); z['browup'], z['browdown'] = np.clip(u, 0, 1), np.clip(-u, 0, 1); np.savez(W + 'smiled_%s.npz' % n, **z); print(n, 'measured in', int(ok.sum()), 'frames; the film less the game, dots: median %.2f, from %.2f to %.2f' % (np.median(h[ok, 0] + BLUR - h[ok, 1]), *np.percentile(h[ok, 0] + BLUR - h[ok, 1], [10, 90]))); [print('%4d film %.1f game %.1f  brow %.2f -> %.2f' % (i, *h[i], lk[i, 8] - lk[i, 9], u[i])) for i in t[ok][::3]]
