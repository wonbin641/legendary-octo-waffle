"""Where her hair and the hair of a picture do not lie on each other: red ours alone, blue the picture's alone, grey both (the picture's eyes and brows count as hair: its labels say so).
   hairdiff.py gafh [locks.npz] [--grid: each three times as large with the picture's places marked] -> out/hairdiff.jpg, out/hairgrid_g.jpg ..."""
import sys, numpy as np, cv2, hairlook as H, locks as LK, colour as C, base as B, ras as R, fit as T
from place import *
BOX = dict(g=(610, 90, 890, 470), f=(600, 90, 990, 470), h=(610, 90, 890, 470), a=(600, 90, 980, 470))
def marked(im, x0, y0, k=3.):
    q = cv2.resize(im, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    for y in range((y0 // 50 + 1) * 50, y0 + im.shape[0], 50): p = int((y - y0) * k); cv2.line(q, (0, p), (q.shape[1], p), (0, 0, 200), 1); cv2.putText(q, str(y), (2, p - 3), 0, .45, (0, 0, 255), 1)
    for x in range((x0 // 20 + 1) * 20, x0 + im.shape[1], 20): p = int((x - x0) * k); cv2.line(q, (p, 0), (p, q.shape[0]), (0, 150, 0), 1); cv2.putText(q, str(x), (p + 1, 12), 0, .4, (200, 0, 0), 1)
    return q
if __name__ == '__main__':
    ar = [a for a in sys.argv[1:] if a[0] != '-']; z = dict(np.load(ar[1] if len(ar) > 1 else W + 'locks.npz')); o = []; X, P, F, U, Q, Wm = C.load(2); hd = np.asarray(Wm[:, B.JI['head']].todense()).ravel(); T3 = B.tri(F); T3 = T3[(hd[T3] > .02).all(1)]; s, t_, N_, l, t, rn = H.strands(z, 40)
    for v in ar[0]:
        k = 2; G, S, f = LK.CAM[v]; x0, y0, x1, y1 = BOX[v]; w2, h2 = (x1 - x0) * k, (y1 - y0) * k; q = LK.proj(v, P); tid, zb, _ = R.raster(np.c_[(q - [x0, y0]) * k, -(P @ G.T + S)[:, 2]], T3, w2, h2); zb = np.where(tid >= 0, zb, 1e9).astype(np.float64); img = np.zeros((h2, w2, 3)); q = LK.proj(v, s); H.lines((q - [x0, y0]) * k, -(s @ G.T + S)[..., 2], np.ones(s.shape), np.full(s.shape[:2], 1.4), img, zb)
        a = cv2.resize(img[..., 0].astype(np.float32), (x1 - x0, y1 - y0), interpolation=cv2.INTER_AREA) > .5; b = T.LAB[v][y0:y1, x0:x1] == 3; im = pic(v)[y0:y1, x0:x1, :3]; c = (im * .45 + 110).astype(np.uint8); c[a & ~b] = (60, 60, 235); c[b & ~a] = (235, 130, 40); o.append(np.hstack([im, c])); print(v, 'ours alone %d, the picture alone %d, both %d: %.1f %% of the two together' % ((a & ~b).sum(), (b & ~a).sum(), (a & b).sum(), 100 * (a & b).sum() / (a | b).sum()))
        if '--grid' in sys.argv: cv2.imwrite(O + 'hairgrid_%s.jpg' % v, np.hstack([marked(i, x0, y0) for i in (im, c)]), [1, 92])
    m = max(a.shape[1] for a in o); cv2.imwrite(O + 'hairdiff.jpg', np.vstack([np.hstack([a, np.zeros((a.shape[0], m - a.shape[1], 3), np.uint8)]) for a in o]), [1, 90])
