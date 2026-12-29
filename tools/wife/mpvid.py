"""what the finders see in each frame of a film: joints (pictures' and in space), hands, face with its expression"""
import sys, os, numpy as np, cv2, pickle, time
os.environ['GLOG_minloglevel'] = '2'
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
Y = os.environ['WIFE_WORK'] + '/'; n = sys.argv[1]
base = lambda f: P.BaseOptions(model_asset_path=Y + 'models/' + f); VID = V.RunningMode.VIDEO; IMG = V.RunningMode.IMAGE
pose = V.PoseLandmarker.create_from_options(V.PoseLandmarkerOptions(base_options=base('pose_landmarker_heavy.task'), running_mode=VID, min_pose_detection_confidence=.3, min_pose_presence_confidence=.3, min_tracking_confidence=.3))
face = V.FaceLandmarker.create_from_options(V.FaceLandmarkerOptions(base_options=base('face_landmarker.task'), output_face_blendshapes=True, output_facial_transformation_matrixes=True, min_face_detection_confidence=.2, min_face_presence_confidence=.2))
hand = V.HandLandmarker.create_from_options(V.HandLandmarkerOptions(base_options=base('hand_landmarker.task'), num_hands=1, min_hand_detection_confidence=.25, min_hand_presence_confidence=.25))
im = lambda a: mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(a)); c = cv2.VideoCapture(Y + 'vid/%s.mp4' % n); out = []; i = 0; t = time.time()
def crop(a, cx, cy, r, S):
    x0, y0, x1, y1 = int(cx - r), int(cy - r), int(cx + r), int(cy + r); p = max(0, -x0, -y0, x1 - a.shape[1], y1 - a.shape[0]); b = cv2.copyMakeBorder(a, p, p, p, p, cv2.BORDER_REPLICATE)[y0 + p:y1 + p, x0 + p:x1 + p]; return cv2.resize(b, (S, S), interpolation=cv2.INTER_CUBIC), x0, y0, (x1 - x0) / S
while True:
    ok, a = c.read()
    if not ok: break
    a = a[..., ::-1]; h, w = a.shape[:2]; o = {}; r = pose.detect_for_video(im(cv2.resize(np.ascontiguousarray(a), None, fx=1.5, fy=1.5, interpolation=cv2.INTER_CUBIC)), int(i * 1000 / 24))
    if r.pose_landmarks:
        q = np.array([[p.x * w, p.y * h, p.z * w, p.visibility] for p in r.pose_landmarks[0]]); o['pose'] = q; o['world'] = np.array([[p.x, p.y, p.z, p.visibility] for p in r.pose_world_landmarks[0]]); sh = q[[11, 12], :2].mean(0); hp = q[[23, 24], :2].mean(0); R = max(np.linalg.norm(sh - hp), 60) * .52; nose = q[0, :2]
        b, x0, y0, s = crop(a, nose[0], nose[1] - R * .1, R, 640); z = face.detect(im(b))
        if z.face_landmarks: o['face'] = np.array([[p.x * 640 * s + x0, p.y * 640 * s + y0, p.z * 640 * s] for p in z.face_landmarks[0]]); o['faceM'] = np.array(z.facial_transformation_matrixes[0]); o['blend'] = {k.category_name: k.score for k in z.face_blendshapes[0]}
        o['hands'] = {}
        for wi, ix, el in ((15, 19, 13), (16, 20, 14)):
            m = q[wi, :2] + (q[wi, :2] - q[el, :2]) * .25; b, x0, y0, s = crop(a, *m, R * .8, 512); z = hand.detect(im(b))
            if z.hand_landmarks: o['hands'][wi] = (z.handedness[0][0].category_name, z.handedness[0][0].score, np.array([[p.x * 512 * s + x0, p.y * 512 * s + y0, p.z * 512 * s] for p in z.hand_landmarks[0]]), np.array([[p.x, p.y, p.z] for p in z.hand_world_landmarks[0]]))
    out.append(o); i += 1
pickle.dump({'size': (w, h), 'fps': 24, 'f': out}, open(Y + 'w/%s.pkl' % n, 'wb')); print(n, len(out), 'frames; joints', sum('pose' in o for o in out), 'face', sum('face' in o for o in out), 'hands L/R', sum(15 in o.get('hands', {}) for o in out), sum(16 in o.get('hands', {}) for o in out), '%.0f s' % (time.time() - t))
