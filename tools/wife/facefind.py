"""(run by the finder's own Python) each picture's 478 points of a face: in.npy (n, h, w, 3; blue first) -> out.npy (n, 478, 3), nan where none was seen"""
import sys, os, numpy as np
os.environ['GLOG_minloglevel'] = '2'
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
f = V.FaceLandmarker.create_from_options(V.FaceLandmarkerOptions(base_options=P.BaseOptions(model_asset_path=sys.argv[3]), output_face_blendshapes=True, min_face_detection_confidence=.1, min_face_presence_confidence=.1)); A = np.load(sys.argv[1]); o = np.full((len(A), 478, 3), np.nan)
for i, a in enumerate(A):
    r = f.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(a[..., ::-1])))
    if r.face_landmarks: o[i] = [[p.x * a.shape[1], p.y * a.shape[0], p.z * a.shape[1]] for p in r.face_landmarks[0]]
np.save(sys.argv[2], o); print('seen', np.isfinite(o[:, 0, 0]).astype(int))
