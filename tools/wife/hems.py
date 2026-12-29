"""Where the ends of her trouser legs are in each frame (the black ends above the socks), and the white shoes' tips under them: a surer sign of her ankles than
   the finder's. -> w/hems_<film>.npz: c (frames, 2, 2) the middle of the left and the right leg's end, ok"""
import sys, pickle, cv2, numpy as np
from place import *
def film(n, show=()):
    d = pickle.load(open(W + n + '.pkl', 'rb')); fr = d['f']; cap = cv2.VideoCapture(W + '../vid/%s.mp4' % n); F = len(fr); c = np.full((F, 2, 2), np.nan); wd = np.full((F, 2), np.nan); out = []
    for i in range(F):
        ok, a = cap.read(); g = a.max(2); dark = (g < 84).astype(np.uint8); dark = cv2.morphologyEx(dark, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)); p = fr[i]['pose']; an = p[[27, 28], :2]; kn = p[[25, 26], :2]
        x0, x1 = int(min(an[:, 0].min(), kn[:, 0].min()) - 70), int(max(an[:, 0].max(), kn[:, 0].max()) + 70); y0 = int(kn[:, 1].max() + 40); y1 = int(an[:, 1].max() + 60); x0 = max(x0, 0); sub = dark[y0:y1, x0:x1]
        # the lowest dark place of every column; the two legs' ends are the two flat pieces of that line
        low = np.where(sub.any(0), sub.shape[0] - 1 - np.argmax(sub[::-1], 0), -1).astype(float); H = []
        for s in (0, 1):
            ax, ay = an[s, 0] - x0, an[s, 1] - y0; k = np.arange(len(low)); near = (np.abs(k - ax) < 42) & (low > 0)
            if near.sum() < 12: H.append(None); continue
            # the end of this leg: walk down the leg's own middle from half way to the knee
            y = int(ay - 60); yy = []
            if y < 5: H.append(None); continue
            m = ax + (kn[s, 0] - an[s, 0]) * 60 / max(an[s, 1] - kn[s, 1], 1); r = None
            while y < sub.shape[0]:
                row = sub[y]; j = int(np.clip(round(m), 1, len(row) - 2))
                if not row[j]:
                    q = np.flatnonzero(row[max(j - 14, 0):j + 15]); 
                    if not len(q): break
                    j = max(j - 14, 0) + q[np.argmin(np.abs(q - min(j, 14)))]
                a0 = j
                while a0 > 0 and row[a0 - 1]: a0 -= 1
                b0 = j
                while b0 < len(row) - 1 and row[b0 + 1]: b0 += 1
                yy.append((y, a0, b0)); m = .6 * m + .4 * (a0 + b0) / 2; y += 1
            if len(yy) < 20: H.append(None); continue
            e = yy[-1][0]; t = np.array([q for q in yy if e - 16 <= q[0] <= e - 7]); w = (t[:, 2] - t[:, 1]).mean(); H.append((x0 + (t[:, 1] + t[:, 2]).mean() / 2, y0 + e, w))
        for s in (0, 1):
            if H[s] is not None: c[i, s] = H[s][:2]; wd[i, s] = H[s][2]
        if i in show:
            for s, col in ((0, (60, 220, 60)), (1, (60, 90, 255))):
                if H[s] is not None: cv2.circle(a, (int(c[i, s, 0]), int(c[i, s, 1])), 4, col, -1); cv2.putText(a, '%d' % wd[i, s], (int(c[i, s, 0]) - 10, int(c[i, s, 1]) - 12), 0, .5, (0, 255, 255), 1)
                cv2.drawMarker(a, tuple(int(v) for v in an[s]), col, 1, 12, 2)
            out.append(a[int(an[:, 1].mean()) - 130:int(an[:, 1].mean()) + 110, int(an[:, 0].mean()) - 120:int(an[:, 0].mean()) + 120])
    mw = np.nanmedian(wd); good = (wd < mw * 1.35) & (wd > mw * .7); print(n, 'leg ends found', np.isfinite(wd).sum(0).tolist(), 'single', good.sum(0).tolist(), 'width dots', round(float(mw), 1)); same = good.all(1) & (np.abs(c[:, 0, 0] - c[:, 1, 0]) < 12); good[same] = False; k = good.all(1); an = np.array([q['pose'][[27, 28], :2] for q in fr]); print('  finder less the leg end, dots: left', np.nanmedian((an - c)[k][:, 0], 0).round(1).tolist(), 'right', np.nanmedian((an - c)[k][:, 1], 0).round(1).tolist(), 'both seen', k.sum()); np.savez(W + 'hems_%s.npz' % n, c=c, ok=good, w=wd); return out
if __name__ == '__main__':
    A = [np.hstack(film(n, s)) for n, s in (('v1', (0, 20, 55, 73, 91, 110, 128, 150, 165, 200, 236)), ('v3', (0, 20, 36, 55, 74, 92, 110, 128, 150, 180, 236)))]; w = min(a.shape[1] for a in A); cv2.imwrite(O + 'hems.jpg', np.vstack([a[:, :w] for a in A]), [1, 90])
