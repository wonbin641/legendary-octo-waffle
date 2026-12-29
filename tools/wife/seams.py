"""The seams of her suit, traced by eye in the pictures (her left side; the right is its mirror), drawn onto the middle of the light line
   there, carried onto the cloth and made one from all the pictures that show them. -> w/seams.npz: lines on the suit at rest"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, cv2, base as B, ras as R, colour as C, pose as PO, seamlook as SL
from scipy.spatial import cKDTree
from place import *
L = {   # line: picture: points
 'A': dict(g=[(826, 524), (840, 540), (857.5, 562), (872.5, 592), (877, 615), (876, 635), (867.5, 655), (855, 680), (845, 705), (840, 732), (837.5, 760), (839, 785), (847.5, 815), (861, 845), (877.5, 872), (890, 905), (901, 940), (906, 970), (910, 1008), (910, 1056), (903, 1120), (890, 1192), (874, 1264), (858, 1328), (850, 1376), (852, 1424), (858, 1472), (859, 1520), (855, 1576), (846, 1632), (834, 1688), (826, 1744)],
           a=[(786, 526), (800, 555), (815, 585), (821, 610), (820, 630), (807, 660), (797, 690), (791, 730), (786, 770), (789, 800), (800, 830), (815, 860), (830, 895), (842, 930), (849, 965), (854, 1008), (854, 1056), (848, 1120), (841, 1184), (833, 1264), (825, 1336), (822, 1384), (826, 1432), (838, 1480), (843, 1528), (842, 1576), (836, 1640), (828, 1696), (820, 1748)],
           f=[(689, 530), (683, 555), (681, 580), (685, 610), (684, 630), (678, 660), (676, 700), (676, 750), (677, 800), (679, 845), (684, 895), (689, 940), (693, 970), (695, 1020)], f2=[(701, 1184), (710, 1248), (728, 1320), (744, 1392), (756, 1456), (763, 1504), (766, 1552), (769, 1616), (773, 1680), (775, 1748)]),
 'B': dict(h=[(637.5, 641), (647, 675), (657, 710), (666, 750), (666, 775), (660, 805), (647, 832), (630, 860), (610, 895), (592, 930), (582, 970), (577, 1010), (579, 1050), (585, 1080), (594, 1136), (610, 1200), (628, 1272), (642, 1344), (647, 1392), (644, 1440), (641, 1488), (642, 1544), (650, 1608), (662, 1672), (673, 1720), (678, 1752)],
           f=[(812, 890), (809, 930), (805, 970), (802, 1010), (801, 1104), (800, 1184), (799, 1280), (802, 1344), (808, 1408), (821, 1472), (832, 1520), (836, 1576), (833, 1632), (827, 1688), (822, 1748)]),
 'C1': dict(a=[(791, 734), (810, 720), (835, 705)], f=[(679, 735), (695, 720), (720, 709)], h=[(715, 630), (705, 645), (685, 665), (660, 682), (640, 694), (630, 702)]),
 'C2': dict(a=[(802, 845), (820, 834), (840, 825), (855, 820)], f=[(679, 845), (695, 834), (720, 826), (748, 822)], h=[(626, 824.5), (636, 829), (647, 835)]),
 'W': dict(g=[(859, 850), (825, 865), (785, 879), (749, 886)]), 'V': dict(h=[(652, 837), (685, 852), (720, 870), (748, 880)]), 'K': dict(a=[(836, 915), (855, 900), (874, 885)], f=[(689, 917), (705, 907), (722, 897)])}
DARK = 'WVK'
def snap(v, p, dark):
    """a traced line laid on the middle of the seam in the picture: every 3 px, up to 5 px to the side"""
    r = SL.ridge(v); r = -r if dark else r; r = cv2.GaussianBlur(r.astype(np.float32), (0, 0), 1.); p = np.array(p, float); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; from scipy.interpolate import PchipInterpolator as PI; u = np.arange(0, t[-1], 3.); q = np.c_[PI(t, p[:, 0])(u), PI(t, p[:, 1])(u)]; d = np.gradient(q, axis=0); d /= np.linalg.norm(d, axis=1, keepdims=True); n = np.c_[-d[:, 1], d[:, 0]]; off = np.arange(-5, 5.01, .5); S = np.stack([R.samp(r, q + n * o)[:, 0] for o in off], 1) - np.abs(off) * .4; k = off[S.argmax(1)] * (S.max(1) > 4); from scipy.ndimage import median_filter, gaussian_filter1d; k = gaussian_filter1d(median_filter(k, 9), 3); return q + n * k[:, None], np.abs(k).mean()
def lift(v, q, Y_, T3, Wm, HP, Vc, buf={}):
    """points of picture v -> on the cloth at rest; how squarely each is seen"""
    if v not in buf:
        Gm, S, f = PO.bones(v, PO.joints(Vc), HP); M = Wm @ Gm.reshape(len(Gm), 9); Z = np.einsum('nab,nb->na', M.reshape(-1, 3, 3), Y_) + Wm @ S; p = PO.pix(Z, f); tid, zb, bc = R.raster(np.c_[p[:, :2] * 2, p[:, 2]], T3, 3000, 4000); N = B.normals(Z, T3); buf[v] = tid, bc, -(N * B.unit(Z)).sum(1)
    tid, bc, c = buf[v]; i = np.clip(np.round(q * 2).astype(int), 0, [2999, 3999]); t = tid[i[:, 1], i[:, 0]]; b = bc[i[:, 1], i[:, 0]]; b = np.c_[b, 1 - b.sum(1)]; f = T3[t]; X = (Y_[f] * b[..., None]).sum(1); return X, np.where(t >= 0, (c[f] * b).sum(1), 0)
if __name__ == '__main__':
    X, P, F, U, Q, Wm = C.load(2); T3 = B.tri(F); s = np.load(W + 'hem2.npy'); Y_ = np.load(W + 'taut.npz')['Y'].astype(float); HP = np.load(W + 'head_pose.npz'); Vc = np.load(W + 'head2_c.npz')['V']; out = {}
    for nm, d in L.items():
        A, Wg = [], []
        for v, p in d.items():
            q, k = snap(v[0], p, nm in DARK); a, c = lift(v[0], q, Y_, T3, Wm, HP, Vc); ok = (c > .22) & (np.abs(np.r_[0, np.linalg.norm(np.diff(a, axis=0), axis=1)]) < .03); a = a[ok]; a = a * np.where(a[:, :1] < -.004, -1, 1); a[:, 0] = np.abs(a[:, 0]); A.append(a); y_ = a[:, 1]; t_ = np.clip((y_ + .10) / .24, 0, 1); t_ = t_ * t_ * (3 - 2 * t_); k_ = {'Ag': .05 + .55 * (y_ < .04), 'Aa': 1. + 0 * y_, 'Af': .05 + 0 * y_, 'Af2': .5 + 0 * y_, 'Bh': .08 + .92 * t_, 'Bf': 1.0 - .95 * t_}.get(nm + v, 1. + 0 * y_); Wg.append(np.clip(c[ok], 0, 1) ** 2 * k_); print(nm, v, len(p), 'snapped %.1f px' % k, 'kept %d/%d' % (ok.sum(), len(ok)), 'x %.0f..%.0f y %.0f..%.0f mm' % tuple(np.r_[np.percentile(a[:, 0], [0, 100]), np.percentile(a[:, 1], [0, 100])] * 1e3))
        A = np.vstack(A); Wg = np.concatenate(Wg); up = nm in 'AB'; ax0 = np.array([.0, .0]); th = np.arctan2(A[:, 0], A[:, 2] + .01); t = -A[:, 1] if up else th; h = .014 if up else (.17 if nm == 'C1' else .05); u = np.arange(t.min(), t.max() + 1e-6, .004 if up else .02); w = np.exp(-((u[:, None] - t[None]) / h) ** 2) * Wg[None]; b0 = w.sum(1, keepdims=True); m1 = (w * t[None]).sum(1, keepdims=True) / b0; dt = t[None] - m1; vr = (w * dt ** 2).sum(1, keepdims=True) / b0 + 1e-9; mean = w @ A / b0; sl = (w * dt) @ A / b0 / vr; o = mean + sl * (u[:, None] - m1); out[nm] = o; r = np.linalg.norm(A - o[np.abs(u[None] - t[:, None]).argmin(1)], axis=1); print('   ', nm, len(o), 'points; the pictures differ by %.1f mm (mean), %.1f (95%%)' % (r.mean() * 1e3, np.percentile(r, 95) * 1e3))
    for n_ in 'AB': print(n_, [np.round(out[n_][i] * 1e3).astype(int).tolist() for i in range(0, len(out[n_]), 22)])
    np.savez(W + 'seams.npz', **out)
