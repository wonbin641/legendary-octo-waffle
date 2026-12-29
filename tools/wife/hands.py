"""Her hands anew: the outline's fit had pulled their thin fingers about; they get MakeHuman's own clean hand, in the size and slimness that
   was found, joined on at the wrist by the smoothest passage. Also the feet (they are in shoes). head4.npz -> w/clean_D.npy: what is added to V;
   w/clean_J.npy: how far the fingers' joints go with it (they are told by points of their own, which the new hand would leave behind: pose.rests)"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, torch, base as B, fit as T, skin as SK
from place import *
NV = B.NV
def rest(p, x=None):
    """the body MakeHuman's targets give by themselves"""
    x = T.split(torch.tensor(p))[0] if x is None else x; return T.shape_of(x, np.arange(NV)).numpy()
def spread(D, free):
    """D over the free points as smooth as can be from what lies about them"""
    A = B.around(T.F4, NV); L = (sp.identity(NV) - A).tocsr(); f = np.flatnonzero(free); used = np.zeros(NV, bool); used[T.F4] = True; f = f[used[f]]; b = np.flatnonzero(~free & used); M = L[np.flatnonzero(used)]; K = M[:, f]; H = (K.T @ K + 1e-6 * sp.identity(len(f))).tocsc(); lu = sl.splu(H); o = D.copy()
    for c in range(3): o[f, c] = lu.solve(-K.T @ (M[:, b] @ D[b, c]))
    return o
LONG = {1: (1.02, .67, .80), 2: (.98, .98, .98), 3: (.98, .97, .97), 4: (1., 1., 1.), 5: (1.04, 1.04, 1.03)}; PALM, SLIM = .94, .97   # (how long each bone of a finger, thumb first, and the palm is to be against MakeHuman's; how broad the palm: read off the owner's pictures and films with the finder's own eyes, the game's hand beside theirs)
def shaped(X, J):
    """her hand's own measures: X the body's points, J the joints (both with MakeHuman's hand on) -> the same with a shorter palm and thumb; the wrist stays"""
    w = B.weights()[:NV]; X = X.copy(); J = J.copy(); ji = B.JI
    for s in ('.L', '.R'):
        o, k3 = J[ji['hand' + s]].copy(), J[ji['f31' + s]]; a = k3 - o; L = np.linalg.norm(a); a = a / L; c = J[ji['f21' + s]] - J[ji['f51' + s]]; n = np.cross(a, c); n /= np.linalg.norm(n); c = np.cross(n, a)
        def palm(p): q = p - o; t = q @ a; k = np.clip((t / L - .12) / .88, 0, None); k = np.where(k < 1, k * k * (2 - k), 1.); return p + (k * (PALM - 1) * L)[..., None] * a + (np.clip(k, 0, 1) * (SLIM - 1) * (q @ c))[..., None] * c
        q = palm(X); mv = (w[:, ji['hand' + s]])[:, None] * (q - X); mv += w[:, [i for i, m in enumerate(B.JN) if m.endswith(s) and m[:2] in ('fa',)]].sum(1)[:, None] * (q - X)
        for f in range(1, 6):
            h = [ji['f%d%d%s' % (f, i, s)] for i in (1, 2, 3)]; at = [J[i].copy() for i in h]; far = np.flatnonzero(w[:, h[2]] > .5); r = X[far] - at[2]; end = at[2] + r[np.argsort(-np.linalg.norm(r, axis=1))[:6]].mean(0); at.append(end); to = [palm(at[0][None])[0]]
            for i in range(3): to.append(to[i] + (at[i + 1] - at[i]) * LONG[f][i])
            for i in range(3): d = at[i + 1] - at[i]; d = d / np.linalg.norm(d); p = X - at[i]; mv += w[:, h[i]][:, None] * (to[i] - at[i] + (LONG[f][i] - 1) * (p @ d)[:, None] * d); J[h[i]] = to[i]
        X += mv
    return X, J
def knuckled(x2, new, old):
    """where the fingers' joints lie in the new hand: as they lie among the points about them in MakeHuman's own hand of that build; less where they were"""
    al = np.arange(len(B.read()[0])); b2 = T.shape_of(x2, al).numpy(); J2 = T.JM @ b2; o = np.zeros_like(old); hw = np.flatnonzero(SK.HANDW > .5)
    for n, k in B.JI.items():
        if n[0] == 'f' and n[1] in '12345': d = np.linalg.norm(b2[hw] - J2[k], axis=1); i = np.argsort(d)[:24]; w = 1 / (d[i] + .002); w /= w.sum(); i = hw[i]; o[k] = J2[k] + w @ (new[i] - b2[i]) - old[k]
    return o
if __name__ == '__main__':
    p = np.load(W + 'fit_p2.npy'); D = np.load(W + 'fit_D.npy')[:NV]; x = T.split(torch.tensor(p))[0]; names = [t[0] for t in T.TG]
    print('hand:', {n: round(float(v), 2) for n, v in zip(names, x) if 'hand' in n or 'arm' in n}); hw = SK.HANDW; fw = SK.FOOTW
    x2 = x.clone(); 
    for n, v in (('hand-fingers-diameter', -.25), ('hand-fingers-length', .3), ('hand-scale', None)):
        i = names.index(n); x2[i] = float(np.clip(float(x[i]), -.5, .5)) if v is None else v
    free = hw > .35; D2 = spread(D, free); base1, base2 = rest(p, x), rest(p, x2); t = np.clip((hw - .1) / .5, 0, 1)[:, None]; t = t * t * (3 - 2 * t); new = base1 * (1 - t) + base2 * t; wr = np.flatnonzero((hw > .3) & (hw < .6)); NEWV = new + D2; dV = NEWV - (base1 + D); dV[hw < .02] = 0; print('hand points moved: most %.1f mm, mean %.1f' % (1e3 * np.linalg.norm(dV, axis=1).max(), 1e3 * np.linalg.norm(dV[hw > .5], axis=1).mean()), 'D at wrist', np.round(D2[(hw > .9) & (base1[:, 0] > 0)].mean(0) * 1e3, 1)); np.save(W + 'clean_D.npy', dV)
    import handlook as HL, pose as PO, cv2; z = np.load(W + 'head4.npz'); X = z['V'][:NV] + dV; J0 = PO.joints(z['V'].astype(float)); X, J1 = shaped(X, J0 + knuckled(x2, X, J0)); dV = X - z['V'][:NV]; dV[hw < .002] = 0; np.save(W + 'clean_D.npy', dV); dJ = J1 - J0; np.save(W + 'clean_J.npy', dJ); print('finger joints moved: most %.1f mm' % (1e3 * np.linalg.norm(dJ, axis=1).max())); J = PO.rests(z['V']); S, PL, Fq, _ = B.fine(T.F4, np.zeros((len(T.F4), 4, 2)), NV, 2); a = HL.draw(S @ X, Fq, J, 'h1', wire=False); c = HL.draw(S @ X, Fq, J, 'h2', back=-1, wire=False); cv2.imwrite(O + 'handwire.jpg', np.hstack([a, c]), [1, 90])
