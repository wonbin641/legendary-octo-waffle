"""his face drawn with its looks, eyes and teeth: facelook.py name=k,... view ..."""
import numpy as np, cv2, pickle, sys
import tex as TX, bake as BK, head as HD, ras as R, dense as DN, look as LK, cloth as CL
from place import W, O
sys.modules['__main__'].Cut = CL.Cut
class Face:
    def __init__(s):
        s.L = pickle.load(open(W + 'carve2.pkl', 'rb')); s.h = pickle.load(open(W + 'head.pkl', 'rb')); s.Z = [dict(np.load(W + 'tex_%s.npz' % n)) for n in ('body', 'head')]; L2 = dict(s.L); n = len(s.L['F']); s.p = TX.Painted(L2, s.Z); s.n = s.h['n_skin']
    def parts(s, mix):
        h = s.h; X = h['X'].copy(); jaw = 0
        for k, a in mix.items(): X = X + h['looks'][k] * a; jaw += a if k == 'open' else 0
        o = []; f = h['F'][h['bk'] == 1]; o.append((X, f, np.tile([.20, .045, .04], (len(X), 1)), .15)); f = h['F'][h['bk'] == 2]; o.append((X, f, np.tile([.34, .13, .11], (len(X), 1)), .1)); a = h['jaw']['ang'] * jaw; c, si = np.cos(a), np.sin(a); ax = h['jaw']['ax']; K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); Rj = np.eye(3) + si * K + (1 - c) * K @ K
        for name, v, F, col in h['parts']: v = v if name == 'teeth_up' else (v - h['jaw']['piv']) @ Rj.T + h['jaw']['piv']; o.append((v, F, col[:, :3], .5))
        for ce, r, gz in h['eyes']:
            v, F, uv = HD.eyeball(r); t = uv[:, 0] * np.pi; col = np.where(t[:, None] < .19, [.004, .004, .004], np.where(t[:, None] < .45, [.055, .030, .016], [.60, .54, .48])); gx = np.cross([0, 1, 0], gz); gx /= np.linalg.norm(gx); Q = np.stack([gx, np.cross(gz, gx), gz], 1); o.append((v @ Q.T + ce, F, col, .8))
        return X, o
    def pic(s, view, mix={}): e, at, f, w, h = LK.VIEWS[view]; X, o = s.parts(mix); return s.p.draw(R.Cam(e, at, f, w / 2, h / 2), w, h, X=X[:s.n], parts=o)
if __name__ == '__main__':
    F = Face(); cv2.imwrite(O + 'h2.jpg', np.vstack([LK.row([F.pic(v, m) for v, m in r]) for r in ((('fc', {}), ('fc', {'rage': 1}), ('fc', {'roar': 1, 'open': 1}), ('fc', {'smile': 1, 'open': .15})), (('fq', {}), ('fq', {'rage': 1}), ('fq', {'roar': 1, 'open': 1}), ('fu', {'rage': 1})))]), [1, 88])
