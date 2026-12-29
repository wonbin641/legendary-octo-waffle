"""The model's outline and folds laid over a picture (every point carried by the picture's own pose of the bones)"""
import sys, numpy as np, cv2, base as B, ras as R, colour as C, pose as PO, bigger as G
from place import *
def over(v, box, H, name, lv=2, folds=True):
    X, P, F, U, Q, Wm = C.load(lv); HP = np.load(W + 'head_pose.npz'); Vc = np.load(W + 'head2_c.npz')['V']; Gm, S, f = PO.bones(v, PO.joints(Vc), HP); M = Wm @ Gm.reshape(len(Gm), 9); Y_ = np.einsum('nab,nb->na', M.reshape(-1, 3, 3), P) + Wm @ S; p = PO.pix(Y_, f); x0, y0, x1, y1 = box; s = H / (y1 - y0); w = int((x1 - x0) * s); q = np.c_[(p[:, 0] - x0) * s, (p[:, 1] - y0) * s, p[:, 2]]; T3 = B.tri(F); tid, zb, bc = R.raster(q, T3, w, H); z = np.where(zb < 1e8, zb, 9.).astype(np.float32); e = np.zeros((H, w), np.uint8)
    for a in (0, 1): d = np.abs(np.diff(z, axis=a)); i = d > (.006 if folds else .5); (e[:-1] if a == 0 else e[:, :-1])[i] = 255
    a = pic(v)[y0:y1, x0:x1]; a = cv2.resize(a, (w, H), interpolation=cv2.INTER_CUBIC); b = a.copy(); b[cv2.dilate(e, np.ones((2, 2), np.uint8)) > 0] = (0, 0, 255); cv2.imwrite(O + name + '.jpg', b, [1, 90])
    return b
if __name__ == '__main__':
    o = [over('g', (640, 90, 860, 470), 1000, 'o1'), over('a', (610, 90, 850, 470), 1000, 'o2'), over('f', (600, 90, 880, 470), 1000, 'o3')]; cv2.imwrite(O + 'over.jpg', np.hstack(o), [1, 90])
