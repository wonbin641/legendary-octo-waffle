"""The man cut out of each of the owner's pictures, and where his joints are in it (Google's MediaPipe, Apache 2.0, in an
   environment of its own: MPY masks.py <pose_landmarker_heavy.task>). -> w/mask_<view>.png, w/pose.npz"""
import numpy as np, cv2, sys, os
from place import PH, W, O
def main(model):
    import mediapipe as mp; from mediapipe.tasks import python as tp; from mediapipe.tasks.python import vision as tv
    d = tv.PoseLandmarker.create_from_options(tv.PoseLandmarkerOptions(base_options=tp.BaseOptions(model_asset_path=model), output_segmentation_masks=True)); J = {}; o = []
    for v in ('front', 'back', 'side'):
        im = cv2.imread(PH + v + '.png'); r = d.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=cv2.cvtColor(im, cv2.COLOR_BGR2RGB))); H, W_ = im.shape[:2]; m = cv2.resize(np.squeeze(r.segmentation_masks[0].numpy_view()).astype(np.float32), (W_, H)); J[v] = np.array([[q.x * W_, q.y * H, q.z * W_, q.visibility] for q in r.pose_landmarks[0]])
        # the soft outline made sharp against the picture itself
        k = 2; s = cv2.resize(im, (W_ // k, H // k), interpolation=cv2.INTER_AREA); a = cv2.resize(m, (W_ // k, H // k)); g = np.where(a > .85, cv2.GC_PR_FGD, cv2.GC_PR_BGD).astype(np.uint8); g[cv2.erode((a > .9).astype(np.uint8), np.ones((15, 15))) > 0] = cv2.GC_FGD; g[cv2.dilate((a > .15).astype(np.uint8), np.ones((25, 25))) == 0] = cv2.GC_BGD
        cv2.grabCut(s, g, None, np.zeros((1, 65)), np.zeros((1, 65)), 6, cv2.GC_INIT_WITH_MASK); c = ((g == 1) | (g == 3)).astype(np.uint8); n, l, st, _ = cv2.connectedComponentsWithStats(c); c = (l == 1 + np.argmax(st[1:, 4])).astype(np.uint8) * 255; c = cv2.GaussianBlur(cv2.resize(c, (W_, H), interpolation=cv2.INTER_CUBIC), (0, 0), 1.2); c = (c > 127).astype(np.uint8) * 255; cv2.imwrite(W + 'mask_%s.png' % v, c)
        q = im.copy(); q[c == 0] = (q[c == 0] * .3 + np.array([150, 50, 190]) * .7).astype(np.uint8)
        for i, p in enumerate(J[v]):
            if i in (0, 2, 5, 7, 8) or i >= 11: cv2.circle(q, (int(p[0]), int(p[1])), 7, (0, 255, 255), -1); cv2.putText(q, str(i), (int(p[0]) + 9, int(p[1])), 0, .9, (0, 0, 255), 2)
        o.append(cv2.resize(q[100:2000, 300:1200], None, fx=.55, fy=.55, interpolation=cv2.INTER_AREA))
    np.savez(W + 'pose.npz', **J); cv2.imwrite(O + 'masks.jpg', np.hstack(o), [1, 88]); d.close()
if __name__ == '__main__': main(sys.argv[1])
