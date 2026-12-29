"""A piece of a picture at many times its size, with a scale in the picture's own pixels (and marks)"""
import cv2, os, numpy as np, sys, pickle
from place import *
import bigger as G
def crop(v, x0, y0, x1, y1, s, marks=None, grid=True, step=10):
    a = cv2.imread(W + 'big_%s.png' % v); bx, by = G.BOX[v][:2]; c = a[int((y0 - by) * 4):int((y1 - by) * 4), int((x0 - bx) * 4):int((x1 - bx) * 4)]; c = cv2.resize(c, None, fx=s / 4, fy=s / 4, interpolation=cv2.INTER_CUBIC if s > 4 else cv2.INTER_AREA); w = lambda q: (int((q[0] - x0) * s), int((q[1] - y0) * s))
    if grid:
        for x in range(int(np.ceil(x0 / step) * step), int(x1) + 1, step): cv2.line(c, (w((x, y0))[0], 0), (w((x, y0))[0], c.shape[0]), (120, 120, 255), 1); cv2.putText(c, str(x), (w((x, y0))[0] + 2, 11), 0, .38, (0, 0, 255), 1)
        for y in range(int(np.ceil(y0 / step) * step), int(y1) + 1, step): cv2.line(c, (0, w((x0, y))[1]), (c.shape[1], w((x0, y))[1]), (120, 120, 255), 1); cv2.putText(c, str(y), (2, w((x0, y))[1] - 2), 0, .38, (0, 0, 255), 1)
    for q, col, t in marks or []:
        cv2.circle(c, w(q), 3, col, -1)
        if t: cv2.putText(c, str(t), (w(q)[0] + 4, w(q)[1] + 4), 0, .34, col, 1)
    return c
EYEL = [263, 249, 390, 373, 374, 380, 381, 382, 362, 398, 384, 385, 386, 387, 388, 466]; EYER = [33, 7, 163, 144, 145, 153, 154, 155, 133, 173, 157, 158, 159, 160, 161, 246]; LIPO = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 409, 270, 269, 267, 0, 37, 39, 40, 185]; LIPI = [78, 95, 88, 178, 87, 14, 317, 402, 318, 324, 308, 415, 310, 311, 312, 13, 82, 81, 80, 191]
if __name__ == '__main__':
    F2 = pickle.load(open(W + 'face2d.pkl', 'rb'))['g']; m = [(F2[i, :2], (0, 255, 0), i) for i in EYEL + EYER] + [(F2[i, :2], (255, 255, 0), i) for i in LIPO] + [(F2[i, :2], (0, 200, 255), i) for i in LIPI]
    a = crop('g', 768, 262, 826, 298, 24, m); b = crop('g', 675, 266, 733, 302, 24, m); c = crop('g', 715, 345, 789, 385, 18.8, m); h = np.vstack([a[:, :1390], b[:, :1390]]); cv2.imwrite(O + 'z_eyes.jpg', h, [1, 90]); cv2.imwrite(O + 'z_lips.jpg', c, [1, 90])
