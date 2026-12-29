"""Her face with its looks, worked out here (head only, her own skin picture on it): facelook.py OUT look:k+look:k@yaw,pitch[,cx,cy,h] ..."""
import sys, numpy as np, cv2, base as B, ras as R, colour as C, bodypic as BP, looks as LO, mouth as MO, eye as E, whole as WH, pack as PK
from place import *
unit = B.unit
def parts():
    bd = PK.body(); X, N, F, U, Q, S, PL, vis = bd; il = BP.islands()[Q]; hd = vis & ((il == BP.HEAD) | (il == BP.MOUTH)); f = F[hd]; mo = il[hd] == BP.MOUTH; uv = C.headuv(U[hd]); uv[mo] = [.5, .25]; T = B.tri(f); uvT = np.concatenate([uv[:, [0, 1, 2]], uv[:, [0, 2, 3]]]); mt = np.r_[mo, mo]; d = LO.carried(X, S); X = PK.sack(X, F, Q, S, X); return dict(X=X, T=T, uv=uvT, mo=mt, d=d, F=F)
def draw(P, looks, yaw, pitch, box, H=560, asp=.86, lamp=(-.25, .45, .9)):
    d = P['d']; X = P['X'].copy()
    for n, k in looks.items(): X = X + d[n] * k
    if 'blink' in looks or 'lids' in looks: X = X + d['lids'] * 4 * looks.get('blink', 0) * (1 - looks.get('blink', 0))
    img = cv2.imread(W + 'head_col.png').astype(np.float32); ey = cv2.imread(W + 'eye_col.png').astype(np.float32); V, T3, col, uv, kind, o = [X], [P['T']], [], [P['uv']], [np.where(P['mo'], 1, 0)], len(X); z = np.load(W + 'head4.npz'); vc = [np.zeros((len(X), 3))]
    for sd in (1, -1): v, n, u, t = E.ball(z['eye'] * [sd, 1, 1], float(z['rb']), (0, 0, 1), 40); V.append(v); T3.append(t + o); uv.append(u[t]); kind.append(np.full(len(t), 2)); o += len(v); vc.append(np.zeros((len(v), 3)))
    for p in MO.make():
        x = p['X'].copy()
        for n, k in looks.items(): x = x + p['sh'].get(n, 0) * k
        t = B.tri(p['F']); V.append(x); T3.append(t + o); uv.append(np.zeros((len(t), 3, 2))); kind.append(np.full(len(t), 3)); o += len(x); vc.append(C.srgb(np.clip(p['col'], 0, 1))[:, ::-1] * 255)
    V, T3, uv, kind, vc = np.vstack(V), np.vstack(T3), np.concatenate(uv), np.concatenate(kind), np.vstack(vc); a, e = np.radians(yaw), np.radians(pitch); Ry = np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]]); Rx = np.array([[1, 0, 0], [0, np.cos(e), -np.sin(e)], [0, np.sin(e), np.cos(e)]]); M = Rx @ Ry; Y_ = V @ M.T; N = B.normals(V, T3) @ M.T; cx, cy, h = box; W_ = int(H * asp); k = H / h; zz = 3. - Y_[:, 2]; p = np.c_[W_ / 2 + (Y_[:, 0] - cx) * k * 3 / zz, H / 2 - (Y_[:, 1] - cy) * k * 3 / zz, zz]; tid, zb, bc = R.raster(p, T3, W_, H); m = tid >= 0; b = np.c_[bc[m], 1 - bc[m].sum(1)][..., None]; f = T3[tid[m]]; nn = unit((N[f] * b).sum(1)); L = unit(np.array([lamp]))[0]; q = (uv[tid[m]] * b).sum(1).astype(np.float32); kd = kind[tid[m]]
    pick = lambda im: np.concatenate([cv2.remap(im, (g[:, 0] * im.shape[1])[None], (g[:, 1] * im.shape[0])[None], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)[0] for g in np.array_split(q, len(q) // 30000 + 1)]); c = np.where((kd == 0)[:, None], pick(img), np.where((kd == 2)[:, None], pick(ey), np.where((kd == 1)[:, None], [60, 50, 110.], (vc[f] * b).sum(1)))); l = np.clip((nn @ L + .25) / 1.25, 0, 1) * .75 + .30; im = np.full((H, W_, 3), 60, np.float32); lin = (c / 255) ** 2.2 * l[:, None] * np.where(kd == 1, .35, 1)[:, None]; im[m] = np.clip(lin, 0, 1) ** (1 / 2.2) * 255; return im.astype(np.uint8)
if __name__ == '__main__':
    P = parts(); o = []; cy = .562
    for a in sys.argv[2:]:
        l, v = a.split('@'); lk = {n.split(':')[0]: float(n.split(':')[1]) for n in l.split('+') if ':' in n}; v = [float(x) for x in v.split(',')]; box = v[2:5] if len(v) > 2 else (0, cy, .20); im = draw(P, lk, v[0], v[1], box); cv2.putText(im, l, (8, 20), 0, .5, (255, 255, 255), 1, cv2.LINE_AA); o.append(im)
    k = 5; r = [np.hstack(o[j:j + k]) for j in range(0, len(o), k)]; wd = max(x.shape[1] for x in r); im = np.vstack([cv2.copyMakeBorder(x, 0, 0, 0, wd - x.shape[1], cv2.BORDER_CONSTANT) for x in r]); cv2.imwrite(O + sys.argv[1] + '.jpg', im, [1, 93]); print(im.shape)
