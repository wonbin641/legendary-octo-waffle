"""What is what in the owner's pictures: 0 behind her, 1 cloth, 2 skin, 3 hair, 4 shoes and socks, 5 bangles; from the cut-outs (matte_?.png) and the colours. -> w/lab_?.png"""
import sys, numpy as np, cv2
from place import *
# where the hair is (polygons: her hair is as dark as her suit) and where what is white begins
HAIR = {'a': [(600, 90), (950, 90), (960, 560), (855, 560), (820, 440), (790, 390), (740, 420), (600, 420)], 'b': [(600, 80), (920, 80), (920, 415), (770, 430), (740, 320), (600, 330)], 'c': [(560, 150), (930, 150), (930, 690), (850, 690), (840, 600), (660, 600), (650, 690), (560, 690)],
        'd': [(560, 90), (920, 90), (920, 545), (850, 545), (845, 440), (650, 430), (620, 480), (560, 480)], 'e': [(610, 90), (880, 90), (880, 400), (820, 400), (800, 350), (650, 340), (610, 340)], 'f': [(560, 80), (1010, 80), (1010, 700), (905, 700), (850, 420), (640, 450), (560, 420)],
        'g': [(560, 80), (890, 80), (890, 640), (825, 640), (815, 440), (690, 420), (560, 500)], 'h': [(600, 80), (900, 80), (900, 420), (830, 480), (830, 640), (670, 640), (660, 480), (600, 420)]}
FEET = {'a': 1690, 'b': 1640, 'c': 1640, 'd': 1660, 'e': 1590, 'f': 1690, 'g': 1740, 'h': 1740}
def label(k):
    a = cv2.imread(REF + PIC[k]).astype(np.float32); m = cv2.imread(W + 'matte_%s.png' % k, 0) > 127; b = cv2.GaussianBlur(a, (0, 0), 1.2); B_, G_, R_ = b[..., 0], b[..., 1], b[..., 2]; v = b.max(2); L = np.zeros(m.shape, np.uint8); yy = np.arange(m.shape[0])[:, None]
    dark = v < 92; warm = (R_ - B_ > 22) & (R_ > G_ - 2) & (v > 80); L[m] = 1; L[m & warm & ~dark] = 2; poly = np.zeros(m.shape, np.uint8); cv2.fillPoly(poly, [np.array(HAIR[k], np.int32)], 1); L[m & (poly > 0) & ~(warm & (v > 120))] = 3; L[m & (yy > FEET[k]) & (v > 120) & (R_ - B_ < 40)] = 4
    foot = m & (yy > FEET[k]); n, c, st, _ = cv2.connectedComponentsWithStats((foot & (L != 1)).astype(np.uint8)); L[foot & (yy > FEET[k] + 60)] = 4
    # specks: each to what is round it
    for q in (2, 1):
        n, c, st, _ = cv2.connectedComponentsWithStats((L == q).astype(np.uint8), connectivity=4)
        for i in range(1, n):
            if st[i, 4] < 260:
                x, y, w, h = st[i, :4]; s = (slice(max(y - 3, 0), y + h + 3), slice(max(x - 3, 0), x + w + 3)); me = c[s] == i; ring = (cv2.dilate(me.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0) & ~me & (L[s] > 0); r = L[s][ring]
                if len(r): L[s][me] = np.bincount(r).argmax()
    return L
if __name__ == '__main__':
    col = np.array([[60, 60, 60], [200, 120, 40], [150, 180, 240], [60, 60, 200], [240, 240, 240], [0, 255, 255]], np.uint8); o = []
    for k in (sys.argv[1] if len(sys.argv) > 1 else 'abcdefgh'): L = label(k); cv2.imwrite(W + 'lab_%s.png' % k, L); o.append(cv2.resize(col[L], (375, 500), interpolation=cv2.INTER_AREA))
    while len(o) % 4: o.append(o[-1] * 0)
    cv2.imwrite(O + 'lab.jpg', np.vstack([np.hstack(o[i:i + 4]) for i in range(0, len(o), 4)]), [1, 90])
