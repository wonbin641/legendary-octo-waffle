"""Her hands anew: the outline's fit had pulled their thin fingers about; they get MakeHuman's own clean hand, in the size and slimness that
   was found, joined on at the wrist by the smoothest passage. Also the feet (they are in shoes). head4.npz -> w/clean_D.npy: what is added to V"""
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
if __name__ == '__main__':
    p = np.load(W + 'fit_p2.npy'); D = np.load(W + 'fit_D.npy')[:NV]; x = T.split(torch.tensor(p))[0]; names = [t[0] for t in T.TG]
    print('hand:', {n: round(float(v), 2) for n, v in zip(names, x) if 'hand' in n or 'arm' in n}); hw = SK.HANDW; fw = SK.FOOTW
    x2 = x.clone(); 
    for n, v in (('hand-fingers-diameter', -.25), ('hand-fingers-length', .3), ('hand-scale', None)):
        i = names.index(n); x2[i] = float(np.clip(float(x[i]), -.5, .5)) if v is None else v
    free = hw > .35; D2 = spread(D, free); base1, base2 = rest(p, x), rest(p, x2); t = np.clip((hw - .1) / .5, 0, 1)[:, None]; t = t * t * (3 - 2 * t); new = base1 * (1 - t) + base2 * t; wr = np.flatnonzero((hw > .3) & (hw < .6)); NEWV = new + D2; dV = NEWV - (base1 + D); dV[hw < .02] = 0; print('hand points moved: most %.1f mm, mean %.1f' % (1e3 * np.linalg.norm(dV, axis=1).max(), 1e3 * np.linalg.norm(dV[hw > .5], axis=1).mean()), 'D at wrist', np.round(D2[(hw > .9) & (base1[:, 0] > 0)].mean(0) * 1e3, 1)); np.save(W + 'clean_D.npy', dV)
    import handlook as HL, pose as PO, cv2; z = np.load(W + 'head4.npz'); X = z['V'][:NV] + dV; Vf = z['V'].copy(); Vf[:NV] = X; J = PO.joints(Vf); S, PL, Fq, _ = B.fine(T.F4, np.zeros((len(T.F4), 4, 2)), NV, 2); a = HL.draw(S @ X, Fq, J, 'h1', wire=False); c = HL.draw(S @ X, Fq, J, 'h2', back=-1, wire=False); cv2.imwrite(O + 'handwire.jpg', np.hstack([a, c]), [1, 90])
