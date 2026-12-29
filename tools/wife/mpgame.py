"""What the finder (mediapipe, as in mpvid.py) sees in the GAME's own faces: the pictures of a take seen through the film's camera (wife_show.tscn --take=v3 --cams=...), cut out just as the
   film's were, so that both are read with the same eyes (smiled.py): whole pictures, or (much sooner drawn) only her head: --box=face, square. Run by the finders' own Python:
   mpgame.py v3 'out/film/f_Wv3_%04d.jpg' -> w/gface_v3.pkl. With it goes how high the dark under her teeth is as she laughs, in the film's
   picture and in the game's (the places say how far her lips are apart, not how far her jaw is)"""
import sys, os, json, numpy as np, cv2, pickle
os.environ['GLOG_minloglevel'] = '2'
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
Y = os.environ['WIFE_WORK'] + '/'; n, of = sys.argv[1:3]; f = pickle.load(open(Y + 'w/%s.pkl' % n, 'rb'))['f']; out = {}; box = json.load(open(Y + 'w/cams.json'))[n]['face']
face = V.FaceLandmarker.create_from_options(V.FaceLandmarkerOptions(base_options=P.BaseOptions(model_asset_path=Y + 'models/face_landmarker.task'), min_face_detection_confidence=.2, min_face_presence_confidence=.2))
def crop(a, cx, cy, r, S):
    x0, y0, x1, y1 = int(cx - r), int(cy - r), int(cx + r), int(cy + r); p = max(0, -x0, -y0, x1 - a.shape[1], y1 - a.shape[0]); b = cv2.copyMakeBorder(a, p, p, p, p, cv2.BORDER_REPLICATE)[y0 + p:y1 + p, x0 + p:x1 + p]; return cv2.resize(b, (S, S), interpolation=cv2.INTER_CUBIC), x0, y0, (x1 - x0) / S
INN = [78, 191, 80, 81, 82, 13, 312, 311, 310, 415, 308, 324, 318, 402, 317, 14, 87, 178, 88, 95]; OUT = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 0, 37, 39, 267, 269]
def dark(a, q, k=6):
    """a: a picture, q: the places in its dots -> how high the dark between her lips is, dots (its area over the mouth's width)"""
    z = q[INN, :2]; c = z.mean(0); r = max(np.ptp(z[:, 0]), np.ptp(z[:, 1])) * .75 + 3; x0, y0 = np.maximum((c - r).astype(int), 0); n = int(2 * r) + 1; p = a[y0:y0 + n, x0:x0 + n]
    if min(p.shape[:2]) < 5: return np.nan
    L = cv2.resize(p, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC).astype(float) @ [.3, .59, .11]; m = np.zeros(L.shape, np.uint8); w = (z - [x0, y0] + .5) * k - .5; w = w.mean(0) + (w - w.mean(0)) * [1.02, 1.12]; cv2.fillPoly(m, [np.round(w).astype(np.int32)], 1); o = np.clip(((q[OUT, :2] - [x0, y0]) * k).astype(int), 0, np.array(L.shape)[::-1] - 1); return ((m > 0) & (L < L[o[:, 1], o[:, 0]].mean() * .62)).sum() / np.linalg.norm(z[0] - z[10]) / k ** 2
cap = cv2.VideoCapture(Y + 'vid/%s.mp4' % n); under = np.full((len(f), 2), np.nan)
for i in range(len(f)):
    ok, film = cap.read()
    if ok and 'face' in f[i]: under[i, 0] = dark(film[..., ::-1], f[i]['face'])
    a = cv2.imread(Y + of % i) if os.path.exists(Y + of % i) else None
    if a is None or 'pose' not in f[i]: continue
    if a.shape[0] == a.shape[1]: x0, y0, x1, y1 = box[i]; m = x1 - x0; b = cv2.resize(cv2.resize(a[..., ::-1], (m, m), interpolation=cv2.INTER_AREA), (640, 640), interpolation=cv2.INTER_CUBIC); s = m / 640; a = cv2.copyMakeBorder(cv2.resize(a, (m, m), interpolation=cv2.INTER_AREA)[..., ::-1], max(y0, 0), 0, max(x0, 0), 0, cv2.BORDER_CONSTANT)
    else: a = cv2.resize(a, (720, 1280), interpolation=cv2.INTER_AREA)[..., ::-1]; q = f[i]['pose']; sh = q[[11, 12], :2].mean(0); hp = q[[23, 24], :2].mean(0); R = max(np.linalg.norm(sh - hp), 60) * .52; b, x0, y0, s = crop(a, q[0, 0], q[0, 1] - R * .1, R, 640)
    z = face.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(b)))
    if z.face_landmarks: out[i] = np.array([[p.x * 640 * s + x0, p.y * 640 * s + y0, p.z * 640 * s] for p in z.face_landmarks[0]]); under[i, 1] = dark(a, out[i])
pickle.dump({'face': out, 'dark': under, 'looks': np.load(Y + 'w/looks_%s.npy' % n)}, open(Y + 'w/gface_%s.pkl' % n, 'wb'))   # (with what the takes put into her face when the pictures were taken)
print(n, 'faces found in', len(out), 'of', len(f))
