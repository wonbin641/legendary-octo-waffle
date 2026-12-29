"""The finder's 21 places of each hand in the owner's eight pictures, looked at nine times (three sizes, three turns; the middle of what agrees),
   and in the game's own pictures of the same poses beside them, if they are there (OUT/s_hp_00.png ..; build.sh hands). Run by the finders' own
   Python. -> w/handmarks.pkl"""
import sys, os, pickle, glob, numpy as np, cv2
os.environ['GLOG_minloglevel'] = '2'
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
Y = os.environ['WIFE_WORK'] + '/'; REF = os.environ.get('WIFE_REF', Y + 'ref') + '/'; ORDER = 'gahfdebc'
L = V.HandLandmarker.create_from_options(V.HandLandmarkerOptions(base_options=P.BaseOptions(model_asset_path=Y + 'models/hand_landmarker.task'), num_hands=1, min_hand_detection_confidence=.3, min_hand_presence_confidence=.3))
def look(a, c, r):
    """a picture, the middle of a hand in it and half the square about it -> its 21 places, and as the finder has them in space (metres, x right, y up, z to the viewer)"""
    o, w = [], []
    for k in (.86, 1., 1.2):
        for dg in (-14, 0, 14):
            q = np.radians(dg); s = 320 / (r * k); M = np.array([[np.cos(q) * s, -np.sin(q) * s, 0], [np.sin(q) * s, np.cos(q) * s, 0]]); M[:, 2] = 320 - M[:, :2] @ c; b = cv2.warpAffine(a, M, (640, 640), flags=cv2.INTER_CUBIC if s > 1 else cv2.INTER_AREA, borderMode=cv2.BORDER_REPLICATE)[..., ::-1]; z = L.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(b)))
            if not z.hand_landmarks: continue
            p = np.array([[t.x * 640, t.y * 640] for t in z.hand_landmarks[0]]); o.append((p - M[:, 2]) @ np.linalg.inv(M[:, :2]).T); t = np.array([[t.x, t.y, t.z] for t in z.hand_world_landmarks[0]]); R = np.array([[np.cos(q), np.sin(q), 0], [-np.sin(q), np.cos(q), 0], [0, 0, 1]]); w.append(t @ R.T * [1, -1, -1])
    if len(o) < 3: return None
    o, w = np.array(o), np.array(w); m = np.median(o, 0); e = np.linalg.norm(o - m, axis=2).mean(1); k = e <= max(np.median(e) * 1.6, 1.); return o[k].mean(0), w[k].mean(0), np.linalg.norm(o[k] - o[k].mean(0), axis=2).mean(), int(k.sum())
if __name__ == '__main__':
    m = pickle.load(open(Y + 'w/mp.pkl', 'rb')); out = {}
    for i, v in enumerate(ORDER):
        A = cv2.imread(glob.glob(REF + v + '_*')[0]); n = Y + 'out/s_hp_%02d.png' % i; G = cv2.imread(n) if os.path.exists(n) and 'game' in sys.argv else None
        for s in (0, 1):
            h = [x for x in m[v].get('hands', []) if x[1] == ('Left', 'Right')[s]]
            if not h: print(v, s, 'not seen', [(x[0], x[1]) for x in m[v].get('hands', [])]); continue
            p = max(h, key=lambda x: x[2])[3][:, :2] / A.shape[1] * 1500; c = p.mean(0); r = max(np.ptp(p[:, 0]), np.ptp(p[:, 1])) * 1.05 + 14; o = []
            for a in (A, G): k = 0 if a is None else a.shape[1] / 1500; q = look(a, c * k, r * k) if a is not None else None; o.append(None if q is None else (q[0] / k, q[1], q[2] / k, q[3]))
            out[v, s] = o; print(v, 'LR'[s], ['-' if q is None else 'looks %d, apart %.1f px' % (q[3], q[2]) for q in o])
    pickle.dump(out, open(Y + 'w/handmarks.pkl', 'wb'))
