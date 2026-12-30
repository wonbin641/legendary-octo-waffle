"""How her head is turned in those frames of a film that show no face: from the side and from behind the finder finds none, and what was guessed there came up to thirty degrees late.
   Her head as the game has it (skin, and every lock of her hair) is laid on the film's own skin, hair and wall and turned till the two agree best; then once more, each frame held a little to its neighbours.
   headturn.py v1 v3 (after takes.py, with her takes in the game: it asks the game how she stands) -> w/headturn_<film>.npz: i, R (as hp_<film>.npz has them), on (how much each counts), mid (where the middle of her face stands, dots of the film), off (what still disagrees, before and after); takes.py turns her head so and leans her neck to it"""
import sys, os, json, struct, time, numpy as np, cv2, posed as PD, ras, skinny
from multiprocessing import Pool
from scipy.ndimage import median_filter, gaussian_filter1d
from scipy.optimize import minimize
from scipy.spatial.transform import Rotation as Ro
from place import *
cv2.setNumThreads(1); K = 25.5; PIV = np.array([0, 1.1, .3]); BIG = 1.05; MID = np.array([0, -.482, 2.192]); S = {}   # (the middle of her head, from its joint; her head is a little smaller than the films'; halfway from between her eyes to the point of her chin)
def ready(v):
    """what does not change from frame to frame: the film's lens, her head, her hair (every lock two bands: its breadth and its depth), what else of her stands before the wall"""
    c = json.load(open(W + 'cams.json'))[v]; p = c['pitch']; M = PD.Model(1, (0, 1, 4)); own = (np.where(M.b == 5, M.w, 0).sum(1)[M.F] > .5).all(1); b = open(W + 'wife_locks.bin', 'rb').read(); n, w = struct.unpack('<2I', b[4:12]); A = np.frombuffer(b[20:20 + n * w * 16], np.float32).reshape(n, w, 4); A = A[np.round(A[:, 32, 1]) != 4]; q, N, wd = A[:, :16, :3].astype(float), A[:, 16:32, :3].astype(float), A[:, 16:32, 3:].astype(float); dp = np.clip(A[:, 32, 0], .1, 1)[:, None, None] * wd
    a = np.cross(np.gradient(q, axis=1), N); a /= np.maximum(np.linalg.norm(a, axis=2, keepdims=True), 1e-9); V = np.stack([q - a * wd, q + a * wd, q - N * dp, q + N * dp], 2); e = np.arange(len(q))[:, None] * 64 + np.arange(15)[None] * 4; F = np.stack([np.stack([e + s, e + s + 1, e + s + 5, e + s + 4], -1) for s in (0, 2)], 2); tail = np.round(A[:, 32, 1]) == 3; tri = lambda f: (lambda g: np.r_[g[:, :3], g[:, [0, 2, 3]]])(f.reshape(-1, 4))
    S.update(v=v, f=c['f'], C=np.array([[1, 0, 0], [0, np.cos(p), -np.sin(p)], [0, np.sin(p), np.cos(p)]]), at=np.array(c['at']), M=M, head=M.V - np.array(skinny.REST[5]), Fh=M.F[own], Fb=M.F[~own], hair=V.reshape(-1, 3), Fl=tri(F[~tail]), Ft=tri(F[tail]))
def view(X): q = X @ S['C']; z = -q[:, 2]; return np.c_[360 + S['f'] * q[:, 0] / z, 640 - S['f'] * q[:, 1] / z, z]
def film(i, b):
    """the film's own map of what is about her head: 0 the wall, 1 skin, 2 hair, 3 who knows"""
    c = cv2.VideoCapture(Y + 'vid/%s.mp4' % S['v']); c.set(cv2.CAP_PROP_POS_FRAMES, i); a = cv2.resize(c.read()[1], (720, 1280), interpolation=cv2.INTER_AREA)[b[1]:b[3], b[0]:b[2]].astype(int); mx, mn = a.max(2), a.min(2); o = np.full(mx.shape, 3, np.uint8); o[(mx < 86) & (mx - mn < 34)] = 2; o[(a[..., 2] - a[..., 0] > 16) & (mx > 84)] = 1; o[(mx - mn < 22) & (mx > 140) & (o == 3)] = 0; return o
def frame(i, pose):
    H, O, at = pose['G'][5], pose['P'][5], S['at'][i]; c = view((O + H @ PIV)[None] - at)[0]; b = [int(c[0] - 150), int(c[1] - 150), int(c[0] + 150), int(c[1] + 170)]; return dict(i=i, H=H, O=O, at=at, box=b, map=film(i, b), body=S['M'].at(pose)[0])
def drawn(s, x):
    """the game's: her head turned by x[:3] (degrees, as the lens sees it) and moved by x[3:] dots; 3 where it is not asked: her neck, her body, about her tail"""
    C = S['C']; H = C @ Ro.from_euler('YXZ', x[:3], degrees=True).as_matrix() @ C.T @ s['H']; c = s['O'] + s['H'] @ PIV; c = c + C @ np.array([x[3], -x[4], 0.]) * -((c - s['at']) @ C)[2] / S['f']; b = s['box']; h, w = b[3] - b[1], b[2] - b[0]; o = lambda X: view(X - s['at']) - [b[0], b[1], 0]; put = lambda X: o((X - PIV) @ H.T * BIG + c)
    hv = put(S['hair']); z = [ras.raster(P, F, w, h)[1] for P, F in ((put(S['head']), S['Fh']), (hv, S['Fl']), (hv, S['Ft']), (o(s['body']), S['Fb']))]; m = np.stack([np.full((h, w), 1e8), z[0], z[1] - .05, z[3]]).argmin(0).astype(np.uint8); own = np.isin(m, (1, 2)); m[(cv2.dilate((z[2] < 1e8).astype(np.uint8), np.ones((13, 13), np.uint8)) > 0) & (m == 0)] = 3; return m, own
def off(x, s):
    """how much of it disagrees"""
    m, own = drawn(s, x); g = s['map']; r = (cv2.dilate(own.astype(np.uint8), np.ones((17, 17), np.uint8)) > 0) & (m != 3) & (g != 3) & ~((m == 0) & (g == 1)); return ((m != g) & r).sum() / max(own.sum(), 1) + 1e-5 * (x[3] ** 2 + x[4] ** 2) + 4e-6 * (x[1] ** 2 + x[2] ** 2) + 3e-6 * x[0] ** 2
def fall(f, x, step, n): return minimize(f, x, method='Nelder-Mead', options=dict(initial_simplex=np.array([x] + [np.array(x) + np.eye(5)[k] * step[k] for k in range(5)]), maxfev=n, xatol=.2, fatol=1e-4))
def first(a):
    s = frame(*a); g = sorted((off([y, 0, 0, dx, dy], s), y, dx, dy) for y in range(-42, 43, 7) for dx in (-6, 0, 6) for dy in (-6, 0, 6)); r = min((fall(lambda x: off(x, s), [y, 0, 0, dx, dy], (5, 6, 6, 3, 3), 150) for _, y, dx, dy in g[:3]), key=lambda r: r.fun); return np.r_[r.x, off([0] * 5, s), r.fun]
def again(a):
    s = frame(*a[:2]); w = np.array([4e-5, 8e-5, 8e-5, 4e-5, 4e-5]); r = fall(lambda x: off(x, s) + (w * (x - a[2]) ** 2).sum(), a[2], (4, 4, 4, 3, 3), 90); return np.r_[r.x, off(r.x, s)]
def find(v):
    t = time.time(); ready(v); h = np.load(W + 'hp_%s.npz' % v); ok = h['ok'] & (np.nan_to_num(h['err'], nan=99.) < 4.); no = np.flatnonzero(~ok); EDGE = 5; runs = [np.arange(max(r[0] - EDGE, 0), min(r[-1] + EDGE + 1, len(ok))) for r in np.split(no, np.flatnonzero(np.diff(no) > 3) + 1)]; I = np.concatenate(runs); D = PD.dump(','.join('%s:%d' % (v, i) for i in I), out=W + 'headturn_dump_%s.json' % v); D = [D['%s:%d' % (v, i)] for i in I]
    with Pool(int(os.environ.get('HANDS', 3))) as p:
        o = np.array(p.map(first, list(zip(I, D)), 1)); X = o[:, :5].copy()
        for k in range(2):
            Q = X.copy(); n = 0
            for r in runs: e = slice(n, n + len(r)); n += len(r); Q[e] = gaussian_filter1d(median_filter(X[e], (5, 1), mode='nearest'), 1.2, axis=0, mode='nearest')
            q = np.array(p.map(again, [(i, d, x) for i, d, x in zip(I, D, Q)], 1)); X = q[:, :5]
    n = 0
    for r in runs: e = slice(n, n + len(r)); n += len(r); X[e] = gaussian_filter1d(X[e], .8, axis=0, mode='nearest')
    C = S['C']; R = np.stack([Ro.from_euler('YXZ', x[:3], degrees=True).as_matrix() @ C.T @ d['G'][5] for x, d in zip(X, D)]); on = np.array([min(1., (min(abs(i - j) for j in np.flatnonzero(ok) if ok[j]) if not ok[i] else 0) / 1. + max(0., 1 - min(abs(i - j) for j in no) / 3.) * (1 if ok[i] else 0)) for i in I]); mid = np.array([view((d['P'][5] + d['G'][5] @ PIV + (C @ r) @ (MID - PIV) * BIG)[None] - S['at'][i])[0, :2] + x[3:] for i, d, r, x in zip(I, D, R, X)]); np.savez(W + 'headturn_%s.npz' % v, i=I, R=R, on=on, mid=mid, off=np.c_[o[:, 5], q[:, 5]], x=X)
    print(v, 'without a face', ' '.join('%d-%d' % (r[0] + EDGE, r[-1] - EDGE) for r in runs), '; turned by up to %.0f, nodded %.0f, tilted %.0f degrees; what disagrees %.2f before, %.2f after; %.0f s' % (*np.abs(X[:, :3]).max(0), o[:, 5].mean(), q[:, 5].mean(), time.time() - t))
    for i, x, a in zip(I, X, np.c_[o[:, 5], q[:, 5], on]): print('  %d: %+.0f %+.0f %+.0f, dots %+.0f %+.0f; %.3f to %.3f; counts %.2f' % (i, *x, *a))
if __name__ == '__main__':
    for v in sys.argv[1:] or ('v1', 'v3'): find(v)
