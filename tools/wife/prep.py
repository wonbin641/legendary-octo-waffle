"""Between the face's fit and its relief: her ear warped to the outline and the hollows it has in the picture from her side, the skin
   under the chin drawn up as there; which of the coarse points lie behind the lids and inside the lips. head2_b.npz -> head2_c.npz"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, base as B, fit as T, face as FC, loops as LP
from scipy.interpolate import RBFInterpolator
from scipy.spatial.transform import Rotation as Ro
from place import *
NV = B.NV; MI = B.mirror()[:NV]
EAR_ = [((761, 279), (761, 276)), ((765, 272), (764, 268.7)), ((770, 269.5), (768.5, 264.8)), ((775.5, 266.8), (773, 263)), ((781.5, 265), (778.5, 263.3)), ((787, 266.7), (784, 266.5)), ((791, 270.5), (788.5, 271.7)), ((793, 276), (791.8, 278.5)), ((794, 284), (793.4, 286)), ((792.5, 291), (793, 293.5)), ((789.5, 297), (790.7, 301.5)), ((786, 303), (787, 309)), ((780.5, 310), (781.5, 317)), ((775, 318), (775, 324)), ((770, 320.3), (768.5, 328.3)), ((765, 320), (762, 329.3)), ((760, 319.5), (756, 327.5)),   # (its outline: where the fit has it, where the picture has it)
        ((766, 279), (764, 281)), ((771, 272.5), (766.5, 271.5)), ((778, 269), (772.5, 269.5)), ((784, 268.6), (779, 271)), ((789, 272.5), (784, 276.5)), ((789.5, 280), (787.3, 285)), ((786, 291), (780, 294)), ((780, 299), (778.5, 302)), ((771, 304.5), (770, 308)), ((765, 307.5), (760.5, 310)), ((764.5, 298), (760.8, 297)), ((763.5, 303), (760, 304)), ((768, 285.5), (764.5, 284))]   # (the inner edge of its rim, the bowl, the little flap before it)
STAY = [(745, 268), (742, 285), (742, 300), (744, 318), (747, 336), (765, 345), (785, 340), (800, 325), (808, 300), (808, 280), (802, 262), (785, 250), (765, 252), (750, 257)]
def inside():
    """the coarse points behind the lids' inner edges, and those inside the mouth"""
    F4 = T.F4; e = np.concatenate([F4[:, [0, 1]], F4[:, [1, 2]], F4[:, [2, 3]], F4[:, [3, 0]]]); key = np.sort(e, 1) @ np.array([NV, 1]); fi = np.tile(np.arange(len(F4)), 4); o = {}
    for nm, rings in (('eye', [LP.both(13359, 13352)[0]] * 1), ('mouth', [LP.both(7264, 7265)[0]])):
        rings = rings + ([MI[rings[0]]] if nm == 'eye' else []); wall = np.concatenate([np.sort(np.c_[r, np.roll(r, -1)], 1) @ np.array([NV, 1]) for r in rings]); ok = ~np.isin(key, wall); s = np.argsort(key[ok], kind='stable'); k, f = key[ok][s], fi[ok][s]; j = np.flatnonzero(k[1:] == k[:-1]); import scipy.sparse as sp; from scipy.sparse.csgraph import connected_components as cc; n, l = cc(sp.coo_matrix((np.ones(len(j)), (f[j], f[j + 1])), (len(F4),) * 2), directed=False); big = np.bincount(l).argmax(); used = np.zeros(NV, bool); used[F4[l == big].ravel()] = True; m = np.zeros(NV, bool); m[F4[l != big].ravel()] = True; m &= ~used; o[nm] = m; print(nm, 'faces inside', (l != big).sum(), 'points', m.sum())
    return o
if __name__ == '__main__':
    z = dict(np.load(W + 'head2_b.npz')); V = z['V']; P = np.load(W + 'head_pose_b.npz'); k = list(P['who']).index('f'); q, f = P['q'][k], P['f'][k]; Rm = Ro.from_rotvec(q[:3]).as_matrix(); uv = FC.camn(q, f, V[:NV]); ec = (V[FC.EART].mean(0) + V[FC.EARB].mean(0)) / 2; sel = np.flatnonzero((np.linalg.norm(V[:NV] - ec, axis=1) < .055) & (V[:NV, 0] > .03))
    a = np.array([e[0] for e in EAR_] + STAY, float); b = np.array([e[1] for e in EAR_] + STAY, float); fld = RBFInterpolator(a, b - a, kernel='thin_plate_spline', smoothing=1.); d = fld(uv[sel, :2]); inbox = np.clip(1.25 - np.hypot((uv[sel, 0] - 776) / 34, (uv[sel, 1] - 298) / 46), 0, .25) * 4; d = d * inbox[:, None]; D = np.c_[d[:, 0], -d[:, 1], np.zeros(len(d))] * (uv[sel, 2] / f)[:, None] @ Rm; V[sel] += D; V[MI[sel]] = V[sel] * [-1, 1, 1]; print('ear moved up to %.1f mm' % (1e3 * np.linalg.norm(D, axis=1).max()))
    Y_, X_, Z_ = V[:NV, 1], np.abs(V[:NV, 0]), V[:NV, 2]; s = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1)); w = s((.507 - Y_) / .006) * s((Y_ - .470) / .018) * s((.127 - Z_) / .022) * s((Z_ - .058) / .022) * s((.040 - X_) / .026); V[:NV, 1] += .0046 * w
    g = inside(); z['V'] = V; z['ineye'] = g['eye']; z['inmouth'] = g['mouth']; np.savez(W + 'head2_c.npz', **z); np.savez(W + 'head_pose.npz', **P)
