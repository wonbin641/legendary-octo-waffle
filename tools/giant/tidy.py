"""What the fitting creased, put right before the carving: the ears set on whole (MakeHuman's own ear, moved, turned and sized to
   where the pictures have it), the offsets of the nose and the lids drawn smooth. align2.pkl -> align3.pkl"""
import numpy as np, pickle, scipy.sparse as sp, scipy.sparse.linalg as sl
import align as AL, fit as T, ras as R, skin as K, dense as DN
from place import W, O
def simil(A, B, w):
    for _ in range(15):
        ma, mb = (A * w[:, None]).sum(0) / w.sum(), (B * w[:, None]).sum(0) / w.sum(); U, D, Vt = np.linalg.svd(((B - mb) * w[:, None]).T @ (A - ma)); S = np.diag([1, 1, np.sign(np.linalg.det(U @ Vt))]); Q = U @ S @ Vt; s = (D * np.diag(S)).sum() / (w * ((A - ma) ** 2).sum(1)).sum(); r = np.linalg.norm(B - mb - (A - ma) @ Q.T * s, axis=1); w = 1 / (1 + (r / .003) ** 2)
    return lambda P: (P - ma) @ Q.T * s + mb, r, s
def plate(P, free, A, d):
    """the free points laid as a bent plate between those that stay"""
    n = len(P); Lp = (sp.diags(np.where(d > 0, 1.0, 0)) - sp.diags(1 / np.maximum(d, 1)) @ A).tocsr(); K = (Lp.T @ Lp).tocsr(); f = np.flatnonzero(free); g = np.flatnonzero(~free); X = P.copy(); X[f] = sl.spsolve(K[f][:, f].tocsc(), -(K[f][:, g] @ P[g])); return X
def run():
    st = pickle.load(open(W + 'align2.pkl', 'rb')); NV = T.NV; X = st['X'][:NV]; D0 = st['D'].copy(); F = AL.F4S; E = DN.edges(F); A, d = DN.graph(E, NV); used = np.zeros(NV, bool); used[F.ravel()] = True; el = np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1); hl = np.bincount(E.ravel(), np.repeat(el, 2), NV) / d; hl[~used] = 1; hd = T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1); Y = X + D0; N = R.normals(Y, R.tri(F)); mm = lambda r: np.clip((r / 1000 / hl) ** 2 / 2, .001, 900)
    # the offsets drawn smooth: most on the nose's ridge and by the eyes, a little over all the head
    nose = np.exp(-((np.abs(Y[:, 0]) / .024) ** 4)) * np.clip((Y[:, 2] - .150) / .012, 0, 1) * np.clip(1.3 - np.abs(Y[:, 1] - 1.648) / .040, 0, 1) * hd; rad = 1.5 * hd + 9.0 * np.clip(nose, 0, 1); D1 = D0.copy(); ck = np.clip((np.abs(Y[:, 0]) - .030) / .012, 0, 1) * np.clip((1.675 - Y[:, 1]) / .025, 0, 1) * np.clip((Y[:, 1] - 1.50) / .03, 0, 1) * np.clip((Y[:, 2] - .035) / .02, 0, 1) * np.clip(T.WJ[:NV][:, [T.JI['head'], T.JI['neck2'], T.JI['neck']]].sum(1) * 1.5, 0, 1); rad = np.maximum(rad, 11.0 * ck); t = mm(rad); D1[used] = DN.heat(D0, A, d, np.where(used, t, .001))[used]
    Z = X + D1; Zs = Z.copy(); Zs[used] = DN.heat(Z, A, d, np.where(used, mm(np.maximum(5.5 * ck, .01)), .001))[used]; D1 = D1 + (Zs - Z) * ck[:, None]
    ear = K.EAR.copy(); print('ear', (ear > .5).sum(), 'points; nose', (nose > .5).sum())
    for s in (-1, 1):
        m = (ear > .35) & (np.sign(X[:, 0]) == s); f, r, k = simil(X[m], Y[m], np.ones(m.sum())); z = f(X) - X; w = np.clip((ear - .12) / .45, 0, 1) * (np.sign(X[:, 0]) == s); w = np.where(used, w, 0); w = DN.heat(w[:, None], A, d, np.where(used, mm(4), .001))[:, 0].clip(0, 1) * (np.sign(X[:, 0]) == s); D1 = D1 * (1 - w[:, None]) + z * w[:, None]; print('ear', s, 'sized %.2f, off by %s mm' % (k, np.round(np.percentile(r, [50, 90]) * 1e3, 1)))
    # the lids set on whole in the same way, so that they lie about the ball as MakeHuman made them; the ball goes with them
    eyes = []; lid = np.zeros(NV)
    for i0, i1 in ((14598, 14670), (14670, 14742)):
        B = st['X'][i0:i1]; c = (B.max(0) + B.min(0)) / 2; rb = np.linalg.norm(B - c, axis=1); r0 = np.median(rb); sd = np.sign(c[0]); Y = X + D1; q = np.linalg.norm((X - c - [sd * .001, 0, r0 * .6]) / [.0185, .0115, .016], axis=1); w = np.clip(1.75 - q, 0, 1) * used; w = w * w * (3 - 2 * w); m = (q < 1.15) & used; f, r, k = simil(X[m], Y[m], np.ones(m.sum())); z = f(X) - X; D1 = D1 * (1 - w[:, None]) + z * w[:, None]; qd = np.linalg.norm((X - c - [sd * .002, -.004, r0 * .6]) / np.stack([np.full(NV, .026), np.where(X[:, 1] < c[1], .026, .017), np.full(NV, .030)], 1), axis=1); free = used & (qd < 1.35) & (w < .90) & (X[:, 1] < c[1] + .006); PF = X + D1; PF = plate(PF, free, A, d); rw = np.clip((c[1] + .005 - X[:, 1]) / .007, 0, 1); rw = rw * rw * (3 - 2 * rw) * free; D1 = D1 * (1 - rw[:, None]) + (PF - X) * rw[:, None]; lid = np.maximum(lid, w); eyes.append((f(c[None])[0], r0 * k)); d_ = np.linalg.norm(f(X[m]) - eyes[-1][0], axis=1); print('lids', int(sd), m.sum(), 'points, sized %.2f, off by %s mm; ball' % (k, np.round(np.percentile(r, [50, 90]) * 1e3, 1)), eyes[-1][0].round(4), 'r %.4f' % eyes[-1][1], 'nearest %.4f' % d_.min())
    st['lid'] = lid; st['eyes'] = eyes
    st['D'] = D1; st['DV'] = [q + (D1 - D0) for q in st['DV']]; pickle.dump(st, open(W + 'align3.pkl', 'wb')); print('moved most %.1f mm' % (np.linalg.norm(D1 - D0, axis=1)[used].max() * 1e3)); return st, F
if __name__ == '__main__':
    import look as LK, cv2; st, F = run(); LK.VIEWS.update(ear=((-1.0, 1.70, .16), (-.08, 1.65, .10), 7000, 700, 800), ear2=((-.5, 1.62, .9), (-.06, 1.65, .10), 7000, 700, 800), nose=((-.15, 1.45, .9), (0, 1.63, .2), 7000, 800, 800), nos2=((-.5, 1.66, .8), (0, 1.64, .14), 6000, 800, 800)); Y = st['X'][:T.NV] + st['D']; cv2.imwrite(O + 'f2.jpg', LK.row([LK.pic(Y, F, n) for n in ('ear', 'ear2', 'nose', 'nos2')]), [1, 88])
