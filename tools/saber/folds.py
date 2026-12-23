"""The folds of his coat and shorts, as heights (m) over the flat cloth: each a long soft ridge with a hollow beside it, laid
   where cloth like this folds: up out of the sash, away from the armpits, down the hanging sleeves, across the crook of the
   elbow, down the skirt; and small ones anywhere, as linen creases once it is worn. All of them low (Cloth.k), as the owner's
   pictures have them: stiff linen, nearly smooth over his chest and back. field(kind) -> (heights, x0, y0, step)"""
import numpy as np
from functools import lru_cache
STEP = .0012
class Cloth:
    def __init__(s, x0, x1, y0, y1, seed, k=1.0): s.x0, s.y0, s.k = x0, y0, k; s.nx, s.ny = int((x1 - x0) / STEP) + 1, int((y1 - y0) / STEP) + 1; s.h = np.zeros((s.ny, s.nx), np.float32); s.g = np.random.default_rng(seed)
    def fold(s, x, y, a, L, w, h, bend=0.0, skew=1.0):
        """one, its middle at (x, y), running the way a (radians from +x), L its half length, w its width, h its height"""
        r = L * 1.5 + w * 4; i0, i1 = max(0, int((x - r - s.x0) / STEP)), min(s.nx, int((x + r - s.x0) / STEP) + 1); j0, j1 = max(0, int((y - r - s.y0) / STEP)), min(s.ny, int((y + r - s.y0) / STEP) + 1)
        if i1 <= i0 or j1 <= j0: return
        X, Y = np.meshgrid(s.x0 + np.arange(i0, i1) * STEP - x, s.y0 + np.arange(j0, j1) * STEP - y); t = X * np.cos(a) + Y * np.sin(a); q = -X * np.sin(a) + Y * np.cos(a) - bend * t * t / L; k = w * (1 + .5 * np.clip(t / L, -1, 1) * skew); z = q / k; s.h[j0:j1, i0:i1] += (h * s.k * np.exp(-np.abs(t / L) ** 2.6) * (np.exp(-z * z) - .55 * np.exp(-((z - 1.55) / .95) ** 2) - .15 * np.exp(-((z + 1.8) / 1.1) ** 2))).astype(np.float32)
    def many(s, n, box, a, L, w, h, sd=.25, bend=.12):
        x0, x1, y0, y1 = box; g = s.g
        for i in range(n): x = x0 + (x1 - x0) * (i + g.uniform(.1, .9)) / n; f = -1 if g.random() < .5 else 1; s.fold(x, g.uniform(y0, y1), (a(x) if callable(a) else a) + g.normal(0, sd) + (np.pi if f < 0 else 0), g.uniform(*L), g.uniform(*w), g.uniform(*h), g.normal(0, bend), g.uniform(-1, 1))
    def small(s, n, h=(.0004, .0010), a=np.pi / 2, sd=.7):
        g = s.g
        for i in range(n): s.fold(s.x0 + g.random() * s.nx * STEP, s.y0 + g.random() * s.ny * STEP, a + g.normal(0, sd), g.uniform(.016, .050), g.uniform(.0040, .0095), g.uniform(*h), g.normal(0, .10), g.uniform(-1, 1))
UP = np.pi / 2
@lru_cache(None)
def field(kind):
    """'front' / 'back': x metres from the middle of him along the cloth (his left +), y the height it hangs at; 'sleeve': x round the arm from its top (the front +), y along it from the armhole; 'shorts': as they are laid out"""
    if kind in ('front', 'back'):
        s = Cloth(-.36, .36, .66, 1.56, 5 if kind == 'front' else 8, .38); g = s.g; fr = kind == 'front'
        s.many(22, (-.30, .30, 1.10, 1.15), lambda x: UP - x * 1.1, (.030, .075), (.0075, .0130), (.0014, .0028), .22)                       # gathered into the sash
        s.many(9, (-.27, .27, 1.16, 1.24), lambda x: UP - x * 1.9, (.070, .120), (.012, .019), (.0014, .0024), .20)                          # (and the longer of them, blousing over it)
        s.many(13, (-.29, .29, .87, .97), lambda x: UP + x * .5, (.060, .110), (.011, .018), (.0011, .0022), .13)                            # down the skirt from under it
        for sg in (-1, 1):
            for i in range(9): a = g.uniform(-1.05, .75); r = g.uniform(.060, .125); s.fold(sg * (.255 - r * np.cos(a)), 1.285 + r * np.sin(a), np.pi - a if sg > 0 else a, g.uniform(.040, .080), g.uniform(.007, .013), g.uniform(.0012, .0024), g.normal(0, .15), g.uniform(-1, 1))      # away from the armpits
            for i in range(3): x = g.uniform(.10, .20); s.fold(sg * x, g.uniform(1.33, 1.43), UP + sg * g.uniform(.15, .55), g.uniform(.07, .11), g.uniform(.013, .020), g.uniform(.0012, .0020), g.normal(0, .1))      # hanging from the shoulder
        s.small(120)
    elif kind == 'sleeve':
        s = Cloth(-.40, .40, -.02, .57, 12, .58); g = s.g
        for sg in (-1, 1): s.many(9, (sg * .10, sg * .34, .16, .40), UP, (.080, .150), (.012, .020), (.0015, .0028), .13)                    # down what hangs
        for sg in (-1, 1):
            for i in range(8): s.fold(sg * g.uniform(.02, .20), g.uniform(.17, .33), g.normal(0, .28), g.uniform(.035, .075), g.uniform(.0060, .0110), g.uniform(.0012, .0023), g.normal(0, .13), g.uniform(-1, 1))   # across the crook of the elbow
            for i in range(7): x = g.uniform(.14, .33); s.fold(sg * x, g.uniform(.03, .10), UP + sg * g.uniform(.2, .8), g.uniform(.040, .080), g.uniform(.009, .014), g.uniform(.0013, .0024), g.normal(0, .15))       # from under the arm
        s.many(8, (-.12, .12, .05, .14), UP, (.040, .075), (.011, .017), (.0009, .0016), .3); s.small(130)
    else:
        s = Cloth(-.70, .70, -.10, .50, 23, .62); g = s.g; s.many(70, (-.70, .70, .02, .30), UP, (.025, .070), (.0070, .0130), (.0010, .0021), .30); s.small(140, (.0003, .0008))
    return s.h, s.x0, s.y0
def height(kind, x, y):
    """how high the cloth stands there"""
    import scipy.ndimage as nd
    h, x0, y0 = field(kind); return nd.map_coordinates(h, [(np.asarray(y) - y0) / STEP, (np.asarray(x) - x0) / STEP], order=1, mode='nearest')
if __name__ == '__main__':
    import cv2; from place import O; o = []
    for k in ('front', 'back', 'sleeve'):
        h, x0, y0 = field(k); gy, gx = np.gradient(h, STEP); n = np.stack([-gx, -gy, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); l = np.array([-.45, .55, .70]); s = np.clip((n @ (l / np.linalg.norm(l))), 0, 1); im = (np.clip(s * .95 + .05, 0, 1) * 255).astype(np.uint8)[::-1]; o.append(cv2.resize(im, (int(im.shape[1] * 700 / im.shape[0]), 700))); print(k, 'steepest', np.round(np.percentile(np.hypot(gx, gy), [50, 90, 99]), 3), 'height', np.round(np.percentile(h, [1, 99]) * 1e3, 2))
    cv2.imwrite(O + 'folds.jpg', np.hstack(o), [1, 90])
