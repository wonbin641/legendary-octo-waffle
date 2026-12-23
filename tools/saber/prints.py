"""What is printed and woven on his coat and sash. The big letters: only their shapes, taken from the owner's three pictures
   (black or not, drawn over again four times as fine, so none of a picture's own colours or grain comes along) and laid on
   the cloth where each picture sees it best. The squares on the sleeves, the borders and the sash's weave are drawn here."""
import place, numpy as np, cv2
import rast as RS, rast_e as R, bones as K
from place import PH, W as WD, O
from functools import lru_cache
ss = K.ss; Q = 4
@lru_cache(None)
def ink(view):
    """that picture's print, four times as fine: 0 cloth .. 1 black"""
    im = cv2.imread(PH + view + '.png').astype(np.float32); L = im.max(2); sat = (im.max(2) - im.min(2)) / np.maximum(im.max(2), 1); cl = ((L > 78) & (sat < .14)).astype(np.float32); lit = cv2.GaussianBlur(L * cl, (0, 0), 26) / np.maximum(cv2.GaussianBlur(cl, (0, 0), 26), 1e-3); r = L / np.clip(lit, 90, 210); r = np.where(sat > .24, 1.0, r)      # (skin and sash are not print)
    big = cv2.resize(r, None, fx=Q, fy=Q, interpolation=cv2.INTER_CUBIC); big = cv2.GaussianBlur(big, (0, 0), 2.2); m = (big < .52).astype(np.uint8); n, lab, st, _ = cv2.connectedComponentsWithStats(m); keep = st[:, 4] > 420; keep[0] = False; m = keep[lab]; n, lab, st, _ = cv2.connectedComponentsWithStats((~m).astype(np.uint8)); hole = st[:, 4] < 90; hole[0] = False; m = m | hole[lab]
    f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 3.0); return ss(.36, .64, f).astype(np.float32)
def at(view, P):
    p = RS.project(P, view)[:, :2]; return R.samp(ink(view)[..., None], p * Q + (Q - 1) / 2)[:, 0]
@lru_cache(None)
def depth(view, key):
    """how near that picture sees the man himself (his clothes and arms as they hang there)"""
    V, F = SOLID[key]; return np.minimum(R.raster(RS.project(V, view), F, RS.WW, RS.HH)[1], 50)
SOLID = {}
def seen(view, P, key='all', tol=.016): p = RS.project(P, view); return p[:, 2] < R.samp(depth(view, key)[..., None], p[:, :2])[:, 0] + tol
def waist(P, N):
    """the broad band of letters round his waist, between two black borders: which picture sees what, by the way round him"""
    x, y, z = P.T; a = np.degrees(np.arctan2(x, z + .005)); f = (a > -74) & (a < 80); s = (a <= -74) & (a > -128); b = ~(f | s); o = np.zeros(len(P), np.float32); inside = (y > .806) & (y < 1.112)
    for v, m in (('front', f), ('side', s), ('back', b)):
        m = m & inside
        if m.any(): o[m] = at(v, P[m]) * seen(v, P[m])
    w = .0022 * np.sin(a / 7.3) + .0016 * np.sin(a / 2.9 + 1); lo = ss(.8145, .8155, y + w * .3) * ss(.848, .8465, y - w); hid = (a < -76) & (a > -122); m = b & (y > 1.043) & inside; hi0 = np.interp(np.abs(a), [0, 120, 150, 166, 180], [1.048, 1.048, 1.052, 1.063, 1.071]); hi1 = np.interp(np.abs(a), [0, 40, 80, 120, 180], [1.104, 1.098, 1.086, 1.0845, 1.0895]); up = ss(hi0 - .0006, hi0 + .0006, y) * ss(hi1 + .0006, hi1 - .0006, y)
    o[m] = up[m]      # (behind, the picture has it torn by the folds and the shade over the sash)
    return np.maximum(o, np.where(hid, np.maximum(lo, up), 0)) * inside
def hooks(p, q, e):
    """the sleeve's square seen by its own two sides (each -1..1): two hooks, back to back, either side of a slit; e: how soft its edge"""
    def box(a, lo, hi): return ss(lo - e, lo + e, a) * ss(hi + e, hi - e, a)
    p, q = np.abs(p), np.abs(q); return np.maximum.reduce([box(q, .085, .42) * box(p, -1, 1), box(q, .085, 1) * box(p, .60, 1), box(q, .70, 1) * box(p, .27, 1)])
def square(u, v, half, e):   # (standing on a corner: half its height; the slit from the upper left to the lower right)
    k = 1 / half; p, q = (u - v) * k, (u + v) * k; return hooks(p, q, e * k * 1.4) * (np.maximum(np.abs(p), np.abs(q)) < 1.05)
def squares_along(s, c, start, pitch, n, half, e):
    """n of them in a row: s along it, c across it"""
    i = np.clip(np.round((s - start) / pitch), 0, n - 1); return square(c, s - start - i * pitch, half, e)
ROSE, PALE = np.array([186, 104, 124]) / 255., np.array([236, 213, 215]) / 255.
def sash(s, w, e=.00035):
    """its weave: s along it (m), w across it (0..1) -> colours, and how the threads stand"""
    d = np.abs(w - .5) * .060; p = .00966; x = np.abs((s / p) % 1 - .5) * p; x2 = np.abs((s / p + .5) % 1 - .5) * p; dia = lambda x, dc, hw, hh: ss(e / hw * 1.2, -e / hw * 1.2, np.abs(x) / hw + np.abs(d - dc) / hh - 1)
    white = dia(x, .0174, .0045, .0082); ground = ss(.0136, .0130, d); m = np.maximum(ground, white); m = m * (1 - dia(x2, .0096, .0039, .0043)); m = m * (1 - ss(.00060 + e, .00060 - e, np.abs(d - .0022))); lace = white * (.5 + .5 * np.sin(d * 2 * np.pi / .0021 + 2.2 * np.cos(x / .0045 * np.pi * 2))) * ss(.0072, .0050, np.abs(d - .0174)); m = m * (1 - .26 * lace)
    return ROSE * (1 - m[:, None]) + PALE * m[:, None], m
if __name__ == '__main__':
    a = [cv2.resize((255 - ink(v)[int(1892 - 1.62 / RS.S) * Q:int(1892 - .66 / RS.S) * Q, (750 - 330) * Q:(750 + 330) * Q] * 230).astype(np.uint8), None, fx=.30, fy=.30, interpolation=cv2.INTER_AREA) for v in ('front', 'side', 'back')]; h = a[0].shape[0]
    g = np.linspace(-.06, .06, 480); X, Y = np.meshgrid(g, g); c, _ = sash(X.ravel(), (Y.ravel() / .06 + .5)); c = c.reshape(480, 480, 3) * (np.abs(Y) < .03)[..., None]; sq = 1 - np.maximum(squares_along(Y.ravel(), X.ravel(), -.067, .067, 3, .033, .0004), 0).reshape(480, 480); r = np.hstack([c[..., ::-1] * 255, np.repeat(sq[..., None] * 230, 3, 2)]).astype(np.uint8); r = np.vstack([r, np.zeros((max(h - 480, 0), 960, 3), np.uint8)])[:h]; cv2.imwrite(O + 'prints.jpg', np.hstack([cv2.cvtColor(np.hstack(a), cv2.COLOR_GRAY2BGR), r]), [1, 90])
