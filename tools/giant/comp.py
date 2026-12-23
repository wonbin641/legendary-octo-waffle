"""The network's pieces of each picture put together into one large picture of how he leans there (twice the picture's size), each
   piece turned to agree in the broad with the fitted man; then the four pictures brought to agree with each other: what the
   other three say of him is drawn as the fourth sees it, how far its muscles lie from theirs is measured (optical flow), and
   that picture's own small shift of the skin (DV) takes it up. -> w/comp<1..4>.npy, w/align2.pkl"""
import numpy as np, cv2, pickle, sys, time, os, concurrent.futures as cf
import align as AL, fit as T, skin as K, ras as R, dense as DN
from place import W, O, REF
S = 2; FULLW, FULLH = 1500, 2000
def mblur(a, m, s): return cv2.GaussianBlur(a * m[:, :, None], (0, 0), s) / np.maximum(cv2.GaussianBlur(m, (0, 0), s), 1e-4)[:, :, None]
unit3 = lambda n: n / np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
def turn(a, b, n):
    """n turned as a must be to become b, at each point"""
    c = np.cross(a, b); k = (a * b).sum(2, keepdims=True); cn = np.cross(c, n); return n + cn + np.cross(c, cn) / np.maximum(1 + k, .15)
def meshn(Y, Ft, cam, s=1.0, N=None):
    """the model's normals as this camera has them (right, up, towards it), and where he is"""
    N = R.normals(Y, Ft) if N is None else N; q = cam(Y); tid, zb, bc = R.raster(np.c_[q[:, :2] * s, q[:, 2]], Ft, int(FULLW * s), int(FULLH * s)); m = tid >= 0; f = Ft[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; n = np.einsum('mk,mkc->mc', b, N[f]); o = np.zeros(m.shape + (3,), np.float32); o[m] = DN.unit(np.c_[n @ cam.R[0], -(n @ cam.R[1]), -(n @ cam.R[2])]); return o, m, zb
def compose(k, v, L, st, PCS):
    Y, cam = posed(k, L, st)[::2]; Nm, m, _ = meshn(Y, R.tri(L['F']), cam); m = m.astype(np.float32); acc = np.zeros((FULLH * S, FULLW * S, 3), np.float32); wa = np.zeros((FULLH * S, FULLW * S), np.float32)
    for n, (x0, y0, x1, y1), im in PCS[v]:
        if n.endswith('all'): continue
        w, h = x1 - x0, y1 - y0; a = unit3(cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)); b = Nm[y0:y1, x0:x1]; mm = m[y0:y1, x0:x1]; g = mm > 0; U, _, Vt = np.linalg.svd(a[g].T @ b[g]); D = np.diag([1, 1, np.sign(np.linalg.det(U @ Vt))]); Rt = (U @ D @ Vt).astype(np.float32); a = a @ Rt; sg = {'head': 34, 'face': 30, 'foot': 40, 'feet': 26, 'hand': 22}.get(n[1:5], 62); la, lb = unit3(mblur(a, mm, sg)), unit3(mblur(b, mm, sg)); big = unit3(cv2.resize(im, (w * S, h * S), interpolation=cv2.INTER_CUBIC if im.shape[1] < w * S else cv2.INTER_AREA)) @ Rt; up = lambda q: cv2.resize(q, (w * S, h * S), interpolation=cv2.INTER_LINEAR); big = unit3(turn(unit3(up(la)), unit3(up(lb)), big))
        yy, xx = np.mgrid[0:h * S, 0:w * S].astype(np.float32); e = np.minimum(np.minimum(xx, w * S - 1 - xx), np.minimum(yy, h * S - 1 - yy)); e = np.where((x0 < 5) | (x1 > 1495), e, e); f = np.clip(e / (.14 * S * min(w, h)), 0, 1) ** 2 * (im.shape[1] / w) ** 3; acc[y0 * S:y1 * S, x0 * S:x1 * S] += big * f[:, :, None]; wa[y0 * S:y1 * S, x0 * S:x1 * S] += f
    acc = unit3(acc) * (wa > 0)[:, :, None]; np.save(W + 'comp%d.npy' % v, acc.astype(np.float16)); return acc, wa > 0
def posed(k, L, st, own=True):
    G, P = AL.fk(st['th'][k], st['Q']); Y, M, _ = AL.lbs(L['S'] @ (st['X'][:T.NV] + (st['DV'][k] if own else st['D'])), L['W'], G, P, st['Q']); return Y, M, T.cam(st['cs'][k])
def sees(k, v, L, st, C):
    """picture v at each fine point: its normal in his own pose, how well it is seen, where it is there"""
    Y, M, cam = posed(k, L, st); Ft = R.tri(L['F']); N = R.normals(Y, Ft); q = cam(Y); tid, zb, _ = R.raster(np.c_[q[:, :2] * S, q[:, 2]], Ft, FULLW * S, FULLH * S); x, y = (q[:, 0] * S).round().astype(int), (q[:, 1] * S).round().astype(int); inn = (x > 2) & (x < FULLW * S - 3) & (y > 2) & (y < FULLH * S - 3); xi, yi = np.clip(x, 2, FULLW * S - 3), np.clip(y, 2, FULLH * S - 3); z = np.max([np.where(zb[yi + a, xi + b] < 1e8, zb[yi + a, xi + b], 0) for a in (-1, 0, 1) for b in (-1, 0, 1)], 0); see = inn & (q[:, 2] < z + .006); cosv = (N * DN.unit(cam.eye - Y)).sum(1)
    zz = np.where(zb > 1e8, 9., zb).astype(np.float32); step = (cv2.dilate(zz, np.ones((3, 3))) - zz) > .014; far = cv2.distanceTransform((~step).astype(np.uint8), cv2.DIST_L2, 5) / S; near = np.where(inn, far[yi, xi], 0); fn = L.get('fine'); fn = small(L) if fn is None else fn; L['fine'] = fn; w = see * np.clip((cosv - .1) / .5, 0, 1) ** 1.5 * np.clip((near - (.6 + 1.8 * (1 - fn))) / (3.0 + 4.0 * (1 - fn)), 0, 1)
    n = R.samp(C, q[:, :2] * S); ln = np.linalg.norm(n, axis=1); w = w * (ln > .5); n = DN.unit(n); nw = n[:, :1] * cam.R[0] - n[:, 1:2] * cam.R[1] - n[:, 2:] * cam.R[2]; A = np.einsum('vab,vbc->vac', M, L['Mi']); nm = DN.unit(np.einsum('vba,vb->va', A, nw)); w = w * np.clip(((nm * R.normals(L['P0'], Ft)).sum(1) - (.12 + .33 * (1 - fn))) / .3, 0, 1); return nm, w * np.clip(cam.f / np.maximum(q[:, 2], .1) / 1000, .3, 3), q, cosv
def small(L):
    """1 where he is made of small things (head, hands, feet), 0 on the trunk and the limbs"""
    g = lambda *n: sum(L['W'][:, T.JI[j]] for j in n); return np.clip(g('head', 'neck2', 'hand.L', 'hand.R', 'ft.L', 'ft.R', 'toe.L', 'toe.R') + sum(L['W'][:, j] for j, n in enumerate(T.JN) if n[0] == 'f' and n[1] in '12345'), 0, 1)
def soft(L, w, A, d, hl, cm=1.5):
    """the trust in a picture brought down to nothing before the border of what it sees"""
    c = cm * (1 - .62 * small(L)); s = DN.heat((w > .004)[:, None] * 1., A, d, np.clip((c / 100 / hl) ** 2 / 2, .3, 300))[:, 0]; m = DN.heat(w[:, None], A, d, np.clip((c * .6 / 100 / hl) ** 2 / 2, .3, 300))[:, 0]; return np.minimum(m, w) * np.clip((s - .5) / .42, 0, 1)
OWN = (1.0, 1.15, 1.1, 1.0)
def flow(a, b, m):
    """how far each place of picture a lies from its like in b (pixels), measured on the two as lit from three sides"""
    f = 0; ws = 0
    for l in ((.75, .1, .65), (-.1, .8, .6), (-.6, -.55, .6)):
        l = np.array(l, np.float32); ga, gb = [np.clip((q @ l) * 105 + 118, 0, 255) for q in (a, b)]; ga, gb = [np.where(m, q, 118).astype(np.uint8) for q in (ga, gb)]; d = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); d.setFinestScale(1); d.setPatchSize(12); d.setPatchStride(5); d.setVariationalRefinementAlpha(40.); f = f + d.calc(ga, gb, None); ws += 1
    return f / ws
def main(rounds=3):
    t0 = time.time(); st = pickle.load(open(W + 'align.pkl', 'rb')); L = DN.level(st, 1); PCS = DN.pieces(); n = len(L['P0']); A, d = DN.graph(L['E'], n); el = np.linalg.norm(L['P0'][L['E'][:, 0]] - L['P0'][L['E'][:, 1]], axis=1); hl = np.bincount(L['E'].ravel(), np.repeat(el, 2), n) / d; Ft = R.tri(L['F']); NV = T.NV
    # which plain points show in the cut mesh, and as which of its points (the first NV of it, less those unused)
    used = np.zeros(NV, bool); used[AL.F4S.ravel()] = True; plain = np.flatnonzero(used)
    with cf.ThreadPoolExecutor(4) as ex:
        for r in range(rounds + 1):
            C = list(ex.map(lambda k: compose(k, T.VW[k], L, st, PCS)[0], range(4))); V = list(ex.map(lambda k: sees(k, T.VW[k], L, st, C[k]), range(4))); wt = [soft(L, V[k][1] * OWN[k], A, d, hl) for k in range(4)]; print('put together %.0f s' % (time.time() - t0), flush=True)
            if r == rounds: break
            def one(k):
                v = T.VW[k]; s = sum(V[j][0] * (wt[j] ** 3)[:, None] for j in range(4) if j != k); w = sum(wt[j] ** 3 for j in range(4) if j != k); Y, M, cam = posed(k, L, st); Nf = DN.unit(s + 1e-9); B = np.einsum('vab,vbc->vac', M, L['Mi']); Nv = DN.unit(np.einsum('vab,vb->va', np.linalg.inv(B).transpose(0, 2, 1), Nf)); im, m, zb = meshn(Y, Ft, cam, 1.0, Nv); q = V[k][2]; ok = np.clip(w / .02, 0, 1) * np.clip(V[k][1] / .1, 0, 1); tid, _, bc = R.raster(cam(Y), Ft, FULLW, FULLH); mm = np.zeros((FULLH, FULLW), np.float32); g = tid >= 0; mm[g] = (ok[Ft[tid[g]]] * np.c_[bc[g], 1 - bc[g].sum(1)]).sum(1)
                b = cv2.resize(C[k], (FULLW, FULLH), interpolation=cv2.INTER_AREA); f = flow(im, b, mm > .3); mag = np.linalg.norm(f, axis=2); cc = (im * b).sum(2); gd = (mm > .5) * (mag < (30, 22, 15)[r]) * np.clip((cc - .6) / .3, 0, 1); gd = gd.astype(np.float32); sg = (16, 11, 8)[r]; fs = mblur(f.astype(np.float32), gd, sg); cs = cv2.GaussianBlur(gd, (0, 0), sg); return fs, cs, float((mag * gd).sum() / max(gd.sum(), 1)), float((cc * (mm > .5)).sum() / (mm > .5).sum())
            Fl = list(ex.map(one, range(4))); print('round', r, 'muscles lie apart by', np.round([f[2] for f in Fl], 1), 'px; alike', np.round([f[3] for f in Fl], 3), '%.0f s' % (time.time() - t0), flush=True)
            def upd(k):
                v = T.VW[k]; G, P = AL.fk(st['th'][k], st['Q']); D0 = st['DV'][k]; Aq, bq, _ = AL.rowsof(k, v, st, D0, 5000, 12, 300 + r); Y, M, t = AL.lbs(st['X'][:NV] + D0, T.WJ[:NV], G, P, st['Q']); cam = T.cam(st['cs'][k]); JJ, q = K.jac(cam, Y[plain]); fs, cs = Fl[k][:2]; u = R.samp(np.dstack([fs, cs]), q); w = np.clip(u[:, 2] * 1.5, 0, 1) * np.clip(V[k][1][:len(plain)] / .1, 0, 1) * .55; g = w > .02; pi = plain[g]; J2 = np.einsum('mak,mkl->mal', JJ[g], M[pi]) * w[g][:, None, None]; import scipy.sparse as sp
                m = len(pi); ii = np.repeat(np.arange(m * 2), 3); jj = np.repeat(pi[:, None] * 3 + np.arange(3), 2, axis=0).reshape(m, 2, 3).ravel(); Af = sp.csr_matrix((J2.reshape(-1), (ii, jj)), (m * 2, NV * 3)); bf = (u[g, :2] * w[g][:, None]).ravel() * .8 + Af @ D0.ravel(); return st['D'] + K.step([Aq, Af], [bq - Aq @ st['D'].ravel(), bf - Af @ st['D'].ravel()], None, (6e4, 3e4, 1.5e4)[r], 60., 0, D0 - st['D'])
            st['DV'] = list(ex.map(upd, range(4)))
    print('outlines', AL.score(st, 1)); pickle.dump(st, open(W + 'align2.pkl', 'wb')); L.update(V=[(a[0].astype(np.float32), w.astype(np.float32), a[2].astype(np.float32)) for a, w in zip(V, wt)]); pickle.dump(L, open(W + 'lev1.pkl', 'wb'))
if __name__ == '__main__': main()
