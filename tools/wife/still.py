"""The body's finder (mediapipe, Apache-2.0; run here by the finders' own Python) on every picture of a film by itself, nothing smoothed from one to the next: a foot that comes down is down at once (mpvid.py's are up to a frame late).
Each picture twice, the second time as in a mirror: where the two agree the finder is sure (steps.py).   still.py v3 v1 : the owner's films -> w/still_<film>.npz;   still.py game v3 v1 : the game's own pictures of her takes
(out/f_B<film>_0000.jpg on, drawn by wife_show.tscn: build.sh steps) -> w/stillg_<film>.npz, what the finder makes of shoes whose places are known."""
import sys, os, numpy as np, cv2, time
os.environ['GLOG_minloglevel'] = '2'
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
Y = os.environ['WIFE_WORK'] + '/'; SWAP = [0, 4, 5, 6, 1, 2, 3, 8, 7, 10, 9] + [k + 1 if k % 2 else k - 1 for k in range(11, 33)]; GAME = os.environ.get('BODIES', Y + 'out/f_B%s_%04d.jpg')
def film(v):
    c = cv2.VideoCapture(Y + 'vid/%s.mp4' % v)
    while True:
        ok, q = c.read()
        if not ok: return
        yield q
def game(v):
    i = 0
    while os.path.exists(GAME % (v, i)): yield cv2.resize(cv2.imread(GAME % (v, i)), (720, 1280), interpolation=cv2.INTER_AREA); i += 1
def finder(): return V.PoseLandmarker.create_from_options(V.PoseLandmarkerOptions(base_options=P.BaseOptions(model_asset_path=Y + 'models/pose_landmarker_heavy.task'), running_mode=V.RunningMode.IMAGE, min_pose_detection_confidence=.2, min_pose_presence_confidence=.2))
if __name__ == '__main__':
    a = sys.argv[1:]; g = 'game' in a
    for v in [x for x in a if x != 'game']:
        one, two = finder(), finder(); W, L, t = [], [], time.time()
        for q in (game if g else film)(v):
            q = q[..., ::-1]; h, w = q.shape[:2]; big = cv2.resize(q, None, fx=1.5, fy=1.5, interpolation=cv2.INTER_CUBIC); see = lambda f, im: (lambda r: np.array([[p.x * w, p.y * h, p.z * w, p.visibility] for p in r.pose_landmarks[0]]) if r.pose_landmarks else np.full((33, 4), np.nan))(f.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(im))))
            W.append(see(one, big)); m = see(two, cv2.flip(big, 1)); m[:, 0] = w - m[:, 0]; L.append(m[SWAP])
        np.savez(Y + 'w/still%s_%s.npz' % ('g' if g else '', v), whole=np.array(W), flip=np.array(L)); print(v, len(W), 'pictures, found in', int(np.isfinite(np.array(W)[:, 0, 0]).sum()), int(np.isfinite(np.array(L)[:, 0, 0]).sum()), '%.0f s' % (time.time() - t))
