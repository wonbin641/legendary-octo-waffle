"""The figure cut out of each of the owner's pictures (skin by its warmth or its brightness, the briefs by a hand-drawn
   outline round them) -> w/mask<i>.png"""
import cv2, numpy as np
from place import REF, W, O
# round the briefs, generously where they meet skin, close where they meet the backdrop
BRIEFS = {1: [[560,585],[660,568],[750,565],[840,568],[950,590],[985,650],[1003,712],[940,668],[860,690],[800,760],[778,860],[785,902],[750,885],[715,902],[722,860],[700,760],[650,690],[580,665],[498,714],[515,660],[545,610]],
          2: [[478,1085],[560,1180],[750,1240],[940,1180],[1022,1085],[1046,1180],[1040,1225],[940,1325],[830,1350],[805,1380],[750,1392],[695,1380],[670,1350],[560,1325],[458,1225],[455,1180]],
          3: [[566,872],[640,866],[750,868],[860,866],[932,872],[941,910],[955,985],[900,1050],[850,1078],[770,1096],[750,1090],[730,1096],[650,1078],[600,1050],[546,985],[560,910]],
          4: [[650,850],[760,870],[872,893],[873,1000],[868,1050],[840,1068],[818,1062],[815,1010],[750,985],[690,985],[640,1000],[600,1055],[580,1040],[576,985],[590,960]]}
def mask(i):
    im = cv2.imread(REF + '%d.jpg' % i); g = cv2.GaussianBlur(im, (0, 0), 1.2).astype(np.float32); lab = cv2.cvtColor((g / 255), cv2.COLOR_BGR2LAB); L, a, b = lab[..., 0], lab[..., 1], lab[..., 2]
    # the backdrop's own colour, smooth over the picture: the median of each block's darkest warmth
    m = ((a + b > 5.5) | (L > 52)).astype(np.uint8)
    br = np.zeros(m.shape, np.uint8); cv2.fillPoly(br, [np.array(BRIEFS[i], np.int32)], 1); m |= br
    m[1840:1960, 1340:1460] = 0   # (the generator's mark)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(m); m = (l == 1 + np.argmax(st[1:, 4])).astype(np.uint8)
    inv = 1 - m; n, l, st, _ = cv2.connectedComponentsWithStats(inv)
    for k in range(1, n):
        if st[k, 4] < 6000: m[l == k] = 1   # (holes)
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7))); return im, m, br
if __name__ == '__main__':
    o = []
    for i in (1, 2, 3, 4):
        im, m, br = mask(i); cv2.imwrite(W + 'mask%d.png' % i, m * 255); cv2.imwrite(W + 'briefs%d.png' % i, br * 255); v = im.copy(); c, _ = cv2.findContours(m, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE); cv2.drawContours(v, c, -1, (0, 255, 0), 2); c, _ = cv2.findContours(br, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE); cv2.drawContours(v, c, -1, (255, 80, 255), 2); o.append(cv2.resize(v, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + 'masks.jpg', np.hstack(o), [1, 88])
