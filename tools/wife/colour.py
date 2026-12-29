"""Her skin's own colour, read off the pictures: every point of the head's picture (its UV) is looked up in each of the five that show the
   face, the light taken out (what a soft sky and a lamp would give, fitted on her own form), highlights cut, the five blended (sharp things
   from the best one, broad tone from all), both sides joined where one is hidden, hair's places filled. -> w/face_raw.npz (linear, W x H)"""
import warnings; warnings.filterwarnings('ignore')
import sys, time, numpy as np, cv2, scipy.sparse as sp, base as B, ras as R, fit as T, pose as PO, bigger as G
from place import *
NV = B.NV; TW, TH = 4096, 2048
lin = lambda a: np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4); srgb = lambda a: np.where(a <= .0031308, a * 12.92, 1.055 * np.maximum(a, 1e-9) ** (1 / 2.4) - .055)
HU = (896 / 1400, 253 / 1400, 497 / 1400, 942 / 1400)   # (where the head lies in MakeHuman's picture: left, top, width, height; here turned a quarter)
def headuv(U):
    """MakeHuman's place of a corner -> the head's own picture (0..1, y down), her face upright"""
    x, y = U[..., 0], 1 - U[..., 1]; return np.stack([(y - HU[1]) / HU[3], (x - HU[0]) / HU[2]], -1)
def load(lv=3):
    z = np.load(W + 'whole%d.npz' % lv); w = sp.load_npz(W + 'whole%d_w.npz' % lv); return z['X'].astype(float), z['P'].astype(float), z['F'], z['U'].astype(float), z['Q'], w
def isle(U, Q):
    """which of the quads are the head's skin (not the mouth's inside, which has its own place in the picture)"""
    f = B.read()[4]['body']; hu = B.read()[1][B.read()[3][f]].mean(1); m = (hu[:, 0] > .635) & (hu[:, 1] > 1 - 1195 / 1400) & (hu[:, 1] < 1 - 250 / 1400); return m[Q]
def atlas(uv, F, w, h):
    """the picture's texels: which quad's which corner shares: (h, w) triangle id, shares; triangles as rows of points"""
    c = uv.reshape(-1, 2) * [w, h] - .5; n = len(F); i = np.arange(4 * n).reshape(n, 4); t = np.r_[i[:, :3], i[:, [0, 2, 3]]]; tid, _, bc = R.raster(np.c_[c, np.ones(len(c))], t, w, h); return tid, bc, F.reshape(-1)[t]
def lay(A, tid, bc, Tp):
    m = tid >= 0; f = Tp[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; o = np.zeros(tid.shape + A.shape[1:], np.float32); o[m] = (A[f] * b[..., None]).sum(1); return o
def views(P, Wm, F3, names, head):
    """for each picture: the points in its camera, their normals, the picture's pixels, whether they are seen"""
    Vc = np.load(W + 'head2_c.npz')['V']; Q = PO.joints(Vc); o = {}
    for v in names:
        Gm, S, f = PO.bones(v, Q, head); Y_ = np.zeros_like(P); M = Wm @ Gm.reshape(len(Gm), 9); Y_ = np.einsum('nab,nb->na', M.reshape(-1, 3, 3), P) + Wm @ S; p = PO.pix(Y_, f); N = B.normals(Y_, F3); s = 2.; H = np.c_[p[:, :2] * s, p[:, 2]]; tid, zb, _ = R.raster(H, F3, 3000, 4000); z = R.samp(cv2.dilate(np.where(zb < 1e8, zb, 0).astype(np.float32), np.ones((3, 3), np.uint8)), np.c_[np.clip(H[:, 0], 0, 2998), np.clip(H[:, 1], 0, 3998)])[:, 0]; c = -(N * B.unit(Y_)).sum(1); o[v] = dict(Y=Y_, N=N, p=p, c=c, vis=(p[:, 2] < z + .0015).astype(np.float32), f=f)
    return o
def look(v, uv, boxes=None):
    """the picture's colour (linear, rgb) there, from its fourfold piece where there is one"""
    a = pic(v)[..., ::-1].astype(np.float32) / 255; o = R.samp(a, uv - .0)
    for (n, b) in (boxes or [('big_%s.png' % v, G.BOX.get(v))]):
        if b is None: continue
        g = cv2.imread(W + n)[..., ::-1].astype(np.float32) / 255; i = (uv[:, 0] > b[0] + 1) & (uv[:, 0] < b[2] - 2) & (uv[:, 1] > b[1] + 1) & (uv[:, 1] < b[3] - 2); o[i] = R.samp(g, (uv[i] - [b[0], b[1]] + .5) * 4 - .5)
    return lin(o)
def sh(n): x, y, z = n.T; return np.stack([np.ones_like(x), x, y, z, x * y, y * z, 3 * z * z - 1, x * z, x * x - y * y], 1)
def unlight(I, N, w, it=6):
    """a light (nine soft terms, each colour) that explains I on skin of one colour: -> how bright it makes each point (mean 1)"""
    H = sh(N); r = w.copy(); lg = I.mean(1)
    for _ in range(it):
        A = (H * r[:, None]).T @ H + np.eye(9) * r.sum() * np.array([0, .002, .002, .002, .01, .01, .01, .01, .01]); C = np.linalg.solve(A, (H * r[:, None]).T @ I); e = (I - H @ C).mean(1) / np.maximum(lg, .05); r = w / (1 + (e / .12) ** 2)
    return C
if __name__ == '__main__':
    t0 = time.time(); X, P, F, U, Q, Wm = load(3); hd = isle(U, Q); F3 = B.tri(F); HP = np.load(W + 'head_pose.npz'); uv = headuv(U[hd]); tid, bc, Tp = atlas(uv, F[hd], TW, TH); print('head quads', hd.sum(), 'texels', (tid >= 0).sum(), '%.0f s' % (time.time() - t0), flush=True)
    VS = views(P, Wm, F3, 'gadef', HP); print('views %.0f s' % (time.time() - t0), flush=True); m = tid >= 0; import relief as RL; acc = {}; NM = B.normals(P, F3); BX = P * [-1, 1, 1]
    for v in 'gadef':
        d = VS[v]; pk = lay(np.c_[d['p'][:, :2], d['c'], d['vis']], tid, bc, Tp)[m]; Nv = B.unit(lay(NM, tid, bc, Tp)[m]); lab = T.LAB[v].copy(); hh = RL.hidden(v); import face as FC
        for r in (RL.EYES + RL.BROW if v in FC.F2 else ()): pass
        hair = (lab == 3).astype(np.uint8); n_, c_, st, _ = cv2.connectedComponentsWithStats(hair); hair[(hair > 0) & (st[c_, cv2.CC_STAT_AREA] < 700)] = 0; far = cv2.distanceTransform(((hair == 0) & (lab == 2) | (lab == 3) & (hair == 0)).astype(np.uint8), cv2.DIST_L2, 5); tr = R.samp(np.clip((far - 1.5) / 4, 0, 1).astype(np.float32), pk[:, :2])[:, 0]; w = pk[:, 3] * tr * np.clip((pk[:, 2] - .15) / .6, 0, 1) ** 2; I = look(v, pk[:, :2]); sk = tr * pk[:, 3] * np.clip((pk[:, 2] - .15) / .3, 0, 1); lum = I @ [.3, .6, .1]; sk = sk * (lum > .12) * (I[:, 0] > I[:, 1] * 1.12); s_ = np.flatnonzero(sk > .3); s_ = s_[:: max(1, len(s_) // 200000)]; C = unlight(I[s_], Nv[s_], sk[s_].astype(float)); L = sh(Nv) @ C; L0 = (L[s_] * sk[s_, None]).sum(0) / sk[s_].sum(); g = np.maximum(L, L0 * .35); A = I / g * L0; acc[v] = (A.astype(np.float32), w.astype(np.float32), I.astype(np.float32)); print(v, 'light', np.round(C[:4] / C[0], 2).tolist()[1:], 'mean', np.round(srgb(L0) * 255), '%.0f s' % (time.time() - t0), flush=True)
    np.savez(W + 'face_views.npz', m=np.packbits(m), **{v + k: a.astype(np.float16) for v in acc for k, a in zip('awi', acc[v])}); o = []
    for v in 'gadef':
        q = np.zeros((TH, TW, 3), np.float32); q[m] = srgb(np.clip(acc[v][0], 0, 1)) * (.15 + .85 * np.clip(acc[v][1], 0, 1))[:, None]; o.append(cv2.resize(q[:, 700:3400], None, fx=.33, fy=.33, interpolation=cv2.INTER_AREA))
    o.append(np.zeros_like(o[0])); cv2.imwrite(O + 'colour.jpg', (np.vstack([np.hstack(o[:3]), np.hstack(o[3:])])[..., ::-1] * 255).clip(0, 255).astype(np.uint8), [1, 88])
