"""Her face as the game shows it against the film's, both told by the same finder: a take recorded with wife_show (--take=v1, a picture a frame) is read the way the film was, the two
   heads are laid on each other by what does not move, and what of the difference comes with her smile and with the smile that shows her teeth is written down for filmed.py.
   facediff.py read <folder with f_v1_0000.jpg ...> v1   (the finders' python) -> w/our_v1.npz; facediff.py [v1] -> w/facediff.npz"""
import sys, os, pickle, numpy as np
from place import *
def read(folder, n):
    import cv2; os.environ['GLOG_minloglevel'] = '2'; import mediapipe as mp; from mediapipe.tasks import python as P; from mediapipe.tasks.python import vision as V
    face = V.FaceLandmarker.create_from_options(V.FaceLandmarkerOptions(base_options=P.BaseOptions(model_asset_path=W + '../models/face_landmarker.task'), min_face_detection_confidence=.15, min_face_presence_confidence=.15)); d = pickle.load(open(W + n + '.pkl', 'rb'))['f']; o = np.full((len(d), 478, 3), np.nan)
    for i, x in enumerate(d):
        g = cv2.imread(folder % i if '%' in folder else os.path.join(folder, 'f_%s_%04d.jpg' % (n, i))); r = g.shape[0] / 1280; c = np.array(x['pose'])[0, :2] * r; h = 95 * r; x0, y0 = [int(max(v - h, 0)) for v in c]; q = g[y0:int(c[1] + h), x0:int(c[0] + h)]; k = 1000 / max(q.shape[:2]); q = cv2.resize(q, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC if k > 1 else cv2.INTER_AREA)[..., ::-1]; z = face.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(q)))
        if z.face_landmarks: o[i] = [[p.x * q.shape[1], -p.y * q.shape[0], -p.z * q.shape[1]] for p in z.face_landmarks[0]]
    np.savez(W + 'our_%s.npz' % n, p=o); print(n, 'her face found in', np.isfinite(o[:, 0, 0]).sum(), 'of', len(d))
def lay(p, X):
    import smiles as SM; s, R, t = SM.sim(p[SM.RIG], X[SM.RIG]); return s * p @ R.T + t
def diff(n):
    X = np.load(W + 'facemarks.npz')['X']; f = pickle.load(open(W + n + '.pkl', 'rb'))['f']; o = np.load(W + 'our_%s.npz' % n)['p']; T = np.load(W + 'take_%s_shown.npz' % n if os.path.exists(W + 'take_%s_shown.npz' % n) else W + 'take_%s.npz' % n)['looks']; A, B, I = [], [], []
    for i, x in enumerate(f):
        if 'blend' not in x or not np.isfinite(o[i, 0, 0]): continue
        m = x['faceM'][:3, :3]
        if abs(np.degrees(np.arctan2(m[0, 2], m[2, 2]))) > 22 or T[i, 4] > .4: continue
        A.append(lay(x['face'] * [1, -1, -1], X)); B.append(lay(o[i], X)); I.append(i)
    r = np.array(B) - np.array(A); Q = np.c_[np.ones(len(I)), T[I, 3], T[I, 6]]; w = np.ones(len(I))
    for _ in range(6): q = Q * w[:, None]; C = np.linalg.solve(q.T @ Q + 1e-3 * np.eye(3), np.einsum('fk,fpc->kpc', q, r).reshape(3, -1)).reshape(3, 478, 3); e = r - np.einsum('fk,kpc->fpc', Q, C); s = np.sqrt((e ** 2).sum(2).mean(1)); w = 1 / (1 + (s / np.median(s)) ** 2)
    mi = np.linalg.norm(X[:, None] * [-1, 1, 1] - X[None], axis=2).argmin(1); C = (C + C[:, mi] * [-1, 1, 1]) / 2; print(n, len(I), 'frames; ours less the film (mm): always, with the smile, with the teeth')
    for k, j in dict(brow=105, lid=159, nose=2, wing=98, lip_top=0, lip_low=17, corner=61, cheek=50, chin=152).items(): print('  ', k.ljust(8), (C[:, j] * 1e3).round(1).tolist())
    d = np.linalg.norm(X[:, None] - X[None], axis=2); g = np.exp(-.5 * (d / .010) ** 2); C = np.einsum('ij,kjc->kic', g / g.sum(1, keepdims=True), C)   # (what is said of one place alone is the finder's own unrest: it made a lump under her nose)
    np.savez(W + 'facediff.npz', smile=C[1], grin=C[2])
if __name__ == '__main__': read(*sys.argv[2:4]) if sys.argv[1:2] == ['read'] else diff((sys.argv[1:] or ['v1'])[0])
