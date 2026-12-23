"""The man cut out of each picture (his outline, for measuring and for what may be painted from it)."""
import cv2, numpy as np
from place import PH, W, O
FILES = {'front': 'front.png', 'side': 'side.jpg', 'back': 'back.jpg'}
def photo(v): return cv2.imread(PH + FILES[v])
def cut(v):
    im = photo(v); h, w = im.shape[:2]; k = 2; s = cv2.resize(im, (w // k, h // k), interpolation=cv2.INTER_AREA); lab = cv2.cvtColor(s, cv2.COLOR_BGR2LAB).astype(np.float32)
    # the wall behind him: a smooth surface through what is surely wall, row by row and column by column
    y, x = np.mgrid[0:h // k, 0:w // k]; box = {'front': (195, 60, 670, 1080), 'side': (330, 60, 560, 1140), 'back': (195, 60, 670, 1120)}[v]; far = (x < box[0]) | (x > box[2]) | (y < box[1] - 10)
    A = np.stack([np.ones_like(x), x / 800, y / 1000, (x / 800) ** 2, (y / 1000) ** 2, x * y / 8e5, (y / 1000) ** 3, (x / 800) * (y / 1000) ** 2, (y / 1000) ** 4], -1).astype(np.float64)
    bg = np.stack([A @ np.linalg.lstsq(A[far][::37], lab[..., c][far][::37], rcond=None)[0] for c in range(3)], -1); d = np.abs(lab - bg); d = d[..., 0] * .7 + d[..., 1] * 2.2 + d[..., 2] * 2.2
    g = np.full(s.shape[:2], cv2.GC_PR_BGD, np.uint8); g[far] = cv2.GC_BGD; m = (~far) & (d > 26) & ((y < 960) | (lab[..., 2] - bg[..., 2] > 5) | (lab[..., 0] > bg[..., 0] + 26)); g[m] = cv2.GC_PR_FGD; core = cv2.erode(m.astype(np.uint8), np.ones((9, 9))) > 0; g[core] = cv2.GC_FGD
    a = np.zeros((1, 65)); b = np.zeros((1, 65)); cv2.grabCut(s, g, None, a, b, 4, cv2.GC_INIT_WITH_MASK); r = ((g == 1) | (g == 3)).astype(np.uint8)
    n, l, st, _ = cv2.connectedComponentsWithStats(r); r = (l == 1 + np.argmax(st[1:, 4])).astype(np.uint8); r = cv2.resize(r * 255, (w, h), interpolation=cv2.INTER_CUBIC); r = cv2.GaussianBlur(r, (0, 0), 1.2); return (r > 127).astype(np.uint8) * 255
if __name__ == '__main__':
    o = []
    for v in FILES:
        m = cut(v); cv2.imwrite(W + 'mask_%s.png' % v, m); im = photo(v); im = np.where(m[..., None] > 0, im, (im * .25 + np.array([160, 60, 200]) * .75)).astype(np.uint8); o.append(cv2.resize(im, None, fx=.42, fy=.42, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + 'masks.jpg', np.hstack(o))
