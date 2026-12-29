"""The light seams on her dark suit brought out of a picture (for tracing them by eye)"""
import sys, cv2, numpy as np
from place import *
def ridge(v):
    a = pic(v).astype(np.float32); g = a.min(2); lab = cv2.imread(W + 'lab_%s.png' % v, 0)[:a.shape[0], :a.shape[1]]; lab = cv2.copyMakeBorder(lab, 0, a.shape[0] - lab.shape[0], 0, a.shape[1] - lab.shape[1], cv2.BORDER_REPLICATE); b = cv2.GaussianBlur(g, (0, 0), 1.2) - cv2.GaussianBlur(cv2.medianBlur(np.minimum(g, 160).astype(np.uint8), 25).astype(np.float32), (0, 0), 3); b[cv2.erode((lab == 1).astype(np.uint8), np.ones((3, 3), np.uint8)) == 0] = 0; return b
def strip(v, box, s, step=20, gain=3.0):
    x0, y0, x1, y1 = box; r = ridge(v)[y0:y1, x0:x1]; a = pic(v)[y0:y1, x0:x1].astype(np.float32); m = np.clip(a * 1.2 + r[..., None] * gain, 0, 255).astype(np.uint8); m = cv2.resize(m, None, fx=s, fy=s, interpolation=cv2.INTER_CUBIC); h, w = m.shape[:2]
    for g in range(x0 - x0 % step + step, x1, step): cv2.line(m, (int((g - x0) * s), 0), (int((g - x0) * s), h), (120, 90, 0), 1); cv2.putText(m, str(g), (int((g - x0) * s) + 1, 10), 0, .34, (0, 200, 255), 1)
    for g in range(y0 - y0 % step + step, y1, step): cv2.line(m, (0, int((g - y0) * s)), (w, int((g - y0) * s)), (120, 90, 0), 1); cv2.putText(m, str(g), (1, int((g - y0) * s) - 1), 0, .34, (0, 200, 255), 1)
    return m
if __name__ == '__main__':
    A = [strip('g', (745, 500, 935, 1000), 2.), strip('a', (740, 500, 930, 1000), 2.), strip('f', (640, 500, 860, 1000), 2.), strip('h', (560, 600, 760, 1100), 2.)]; cv2.imwrite(O + 'seam_top.jpg', np.hstack(A), [1, 90])
    A = [strip('g', (820, 960, 940, 1760), 1.25), strip('a', (740, 960, 930, 1760), 1.25), strip('f', (660, 960, 860, 1770), 1.25)[:1000], strip('h', (560, 960, 760, 1760), 1.25)]; cv2.imwrite(O + 'seam_leg.jpg', np.hstack(A), [1, 90])
