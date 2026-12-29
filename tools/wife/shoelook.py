"""The sneaker laid over the enlarged pictures: her near foot flat on the floor, its turn and place found by the outline; how well it agrees"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, cv2, base as B, pose as PO, ras as R, sys
from scipy.optimize import minimize
from scipy.spatial.transform import Rotation as Ro
from place import *
BX = {'g': ('g', (615, 1750, 895, 1960)), 'f': ('f', (585, 1740, 885, 1955)), 'h': ('h', (620, 1740, 900, 1955)), 'a': ('a', (585, 1740, 905, 1960))}
CUTX = {'g': (752, 895), 'f': (585, 885), 'h': (620, 752), 'a': (690, 905)}   # (her left foot's own columns)
TOPY = {'g': 1812, 'f': 1822, 'h': 1812, 'a': 1822}   # (below the opening: only the shoe)
def one(v, z, HP, J, k=3.2, fit=True):
    n, b = BX[v]; im = cv2.imread(W + 'big_%s_shoes.png' % v); s0 = im.shape[1] / (b[2] - b[0]); im = cv2.resize(im, None, fx=k / s0, fy=k / s0, interpolation=cv2.INTER_AREA); H, Wd = im.shape[:2]; Gm, Sh, f = PO.bones(v, J, HP); i = B.JI['ft.L']; lab = cv2.imread(W + 'lab_%s.png' % v, 0); lb = (lab == 4).astype(np.float32); m0 = cv2.resize(lb[b[1]:b[3], b[0]:b[2]], (Wd, H), interpolation=cv2.INTER_LINEAR) > .5; use = np.zeros((H, Wd), bool); use[int((TOPY[v] - b[1]) * k):, int((CUTX[v][0] - b[0]) * k):int((CUTX[v][1] - b[0]) * k)] = True
    if v == 'f': use[:, :int((598 - b[0]) * k)] = False; use[:int((1880 - b[1]) * k), :int((640 - b[0]) * k)] = False
    if v == 'a': c = np.arange(Wd); r = np.arange(H)[:, None]; use &= ~((c[None] / k + b[0] < 700 + (1905 - (r / k + b[1])) * .55) & (r / k + b[1] < 1925))
    body = z['kind'] != 4; T = z['T'][body[z['T'][:, 0]]]; V = z['V'].astype(float); ank = np.array([.1618, -.7777, .0297]); c0 = Gm[i] @ ank + Sh[i]; hy = {'g': 4., 'f': -80., 'h': 184., 'a': -28.}[v]; ks = .5
    Ts = T[::2]
    def place_(q): Rm = (Ro.from_euler('yxz', [hy + q[0], q[1], q[2]], degrees=True)).as_matrix(); return (V - ank) @ Rm.T + c0 + np.array([q[3], q[4], q[5]]) / 1e3
    def px(q): p = PO.pix(place_(q), f); p[:, 0] = (p[:, 0] - b[0]) * k; p[:, 1] = (p[:, 1] - b[1]) * k; return p
    mS = cv2.resize(m0.astype(np.uint8), None, fx=ks, fy=ks, interpolation=cv2.INTER_NEAREST) > 0; uS = cv2.resize(use.astype(np.uint8), (mS.shape[1], mS.shape[0]), interpolation=cv2.INTER_NEAREST) > 0
    def cost(q): p = px(q); p[:, :2] *= ks; tid, zb, bc = R.raster(p, T, mS.shape[1], mS.shape[0]); m = tid >= 0; return ((m != mS) & uS).sum() / (mS & uS).sum() + 2e-4 * (q[1] ** 2 + q[2] ** 2) * .3 + 2e-5 * q[5] ** 2 * .1
    q = np.array([0, 8. if v != 'h' else -6., 0, 0, 0, 0.])
    if fit:
        best = None
        for y0 in (-14, 0, 14):
            r = minimize(cost, q + [y0, 0, 0, 0, 0, 0], method='Nelder-Mead', options=dict(initial_simplex=np.vstack([q + [y0, 0, 0, 0, 0, 0]] + [q + [y0, 0, 0, 0, 0, 0] + np.eye(6)[j] * [10, 8, 5, 12, 12, 20][j] for j in range(6)]), maxiter=260, xatol=.05, fatol=1e-5)); best = r if best is None or r.fun < best.fun else best
        q = best.x
    p = px(q); tid, zb, bc = R.raster(p, z['T'], Wd, H); kd = np.where(tid >= 0, z['kind'][z['T'][np.maximum(tid, 0), 0]] + 1, 0).astype(np.uint8); e = np.zeros((H, Wd), bool); e[:, 1:] |= kd[:, 1:] != kd[:, :-1]; e[1:] |= kd[1:] != kd[:-1]; o = im.copy(); o[e] = (40, 40, 235); print(v, 'off %.3f' % cost(q), np.round(q, 1).tolist()); return o, q
if __name__ == '__main__':
    HP = np.load(W + 'head_pose.npz'); Vc = np.load(W + 'head2_c.npz')['V']; J = PO.joints(Vc); z = np.load(W + 'shoe.npz'); a = [one(v, z, HP, J) for v in 'gfha']; np.savez(W + 'shoe_pose.npz', **{v: q[1] for v, q in zip('gfha', a)}); a = [q[0] for q in a]; h = max(x.shape[0] for x in a); w = max(x.shape[1] for x in a); a = [cv2.copyMakeBorder(x, 0, h - x.shape[0], 0, w - x.shape[1], cv2.BORDER_CONSTANT) for x in a]; cv2.imwrite(O + 'shoe_over.jpg', np.vstack([np.hstack(a[:2]), np.hstack(a[2:])]), [1, 90])
