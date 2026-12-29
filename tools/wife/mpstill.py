"""What the finders (mediapipe, Apache-2.0; run here) see in each of the owner's pictures: joints, hands, face. Run by the finders' own Python. -> w/mp.pkl"""
import sys, os, numpy as np, cv2, pickle
os.environ['GLOG_minloglevel'] = '2'
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
Y = os.environ['WIFE_WORK'] + '/'
N = ['a_34l.jpg', 'b_backlow.jpg', 'c_top.jpg', 'd_high.png', 'e_low.png', 'f_side.png', 'g_front.png', 'h_back.png']
base = lambda f: P.BaseOptions(model_asset_path=Y + 'models/' + f)
pose = V.PoseLandmarker.create_from_options(V.PoseLandmarkerOptions(base_options=base('pose_landmarker_heavy.task'), output_segmentation_masks=True, min_pose_detection_confidence=.2, min_pose_presence_confidence=.2))
face = V.FaceLandmarker.create_from_options(V.FaceLandmarkerOptions(base_options=base('face_landmarker.task'), output_face_blendshapes=True, output_facial_transformation_matrixes=True, min_face_detection_confidence=.15, min_face_presence_confidence=.15))
hand = V.HandLandmarker.create_from_options(V.HandLandmarkerOptions(base_options=base('hand_landmarker.task'), num_hands=2, min_hand_detection_confidence=.2, min_hand_presence_confidence=.2))
im = lambda a: mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(a))
out = {}
for n in N:
    a = cv2.imread(Y + 'ref/' + n)[..., ::-1]; h, w = a.shape[:2]; o = {'size': (w, h)}
    r = pose.detect(im(a))
    if r.pose_landmarks:
        o['pose'] = np.array([[p.x * w, p.y * h, p.z * w, p.visibility] for p in r.pose_landmarks[0]]); o['world'] = np.array([[p.x, p.y, p.z, p.visibility] for p in r.pose_world_landmarks[0]])
        nose = o['pose'][0, :2]; sh = o['pose'][[11, 12], :2].mean(0); R = max(np.linalg.norm(nose - sh) * 1.5, 170)
        best = None
        for k in (1.0, .8, 1.3, 1.7):
            q = R * k; x0, y0, x1, y1 = [int(round(t)) for t in (nose[0] - q, nose[1] - q, nose[0] + q, nose[1] + q)]; x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, w), min(y1, h)
            c = a[y0:y1, x0:x1]; f = 1024 / max(c.shape[:2]); c = cv2.resize(c, None, fx=f, fy=f, interpolation=cv2.INTER_CUBIC); z = face.detect(im(c))
            if z.face_landmarks: best = (np.array([[p.x * c.shape[1] / f + x0, p.y * c.shape[0] / f + y0, p.z * c.shape[1] / f] for p in z.face_landmarks[0]]), np.array(z.facial_transformation_matrixes[0]), {b.category_name: b.score for b in z.face_blendshapes[0]}); break
        if best: o['face'], o['faceM'], o['blend'] = best
        o['hands'] = []
        for wi in (15, 16):
            c0 = o['pose'][wi, :2]; q = R * .9; x0, y0, x1, y1 = [int(round(t)) for t in (c0[0] - q, c0[1] - q * .6, c0[0] + q, c0[1] + q * 1.4)]; x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, w), min(y1, h); c = a[y0:y1, x0:x1]
            if min(c.shape[:2]) < 40: continue
            f = 768 / max(c.shape[:2]); c = cv2.resize(c, None, fx=f, fy=f, interpolation=cv2.INTER_CUBIC); z = hand.detect(im(c))
            for L, Wd, H in zip(z.hand_landmarks, z.hand_world_landmarks, z.handedness): o['hands'].append((wi, H[0].category_name, H[0].score, np.array([[p.x * c.shape[1] / f + x0, p.y * c.shape[0] / f + y0, p.z * c.shape[1] / f] for p in L]), np.array([[p.x, p.y, p.z] for p in Wd])))
    out[n[0]] = o
    print(n, 'pose' in o, 'face' in o, len(o.get('hands', [])), [(q[0], q[1], round(q[2], 2)) for q in o.get('hands', [])], {k: round(v, 2) for k, v in o.get('blend', {}).items() if v > .25})
pickle.dump(out, open(Y + 'w/mp.pkl', 'wb'))
