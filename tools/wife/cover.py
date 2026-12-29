"""Which ways her arms and legs go in the takes, and how far each is from the nearest pose her flesh was solved in: cover.py [step] -> w/cover.npz
   (direction of the limb in the space of chest or hips, its turn about itself, the bend of elbow or knee more than at rest; the right ones mirrored)"""
import sys, pickle, numpy as np, posed, skinny as S
from place import *
from scipy.spatial.transform import Rotation as Ro
def way(R, al):
    d = R @ al; ax = np.cross(al, d); s = np.linalg.norm(ax); q = Ro.from_rotvec(ax / max(s, 1e-9) * np.arctan2(s, al @ d)); return np.r_[d, np.degrees((q.inv() * Ro.from_matrix(R)).as_rotvec() @ al)]
def limbs(G):
    """arms: [L, R] of (d, twist, bend); legs alike; mirrored to the left"""
    o = {'arm': [], 'leg': []}
    for nm, par, a, b in (('arm', 2, 7, 8), ('leg', 0, 26, 27)):
        for sd in (0, 1):
            i, j = a + 24 * sd, b + 24 * sd; w = way(G[S.PAR[i]].T @ G[i], S.ALONG[i]); w[:3] = G[par].T @ G[i] @ S.ALONG[i]; u, v = G[i] @ S.ALONG[i], G[j] @ S.ALONG.get(j, S.ALONG[i]); r0 = np.arccos(np.clip(S.ALONG[i] @ S.ALONG.get(j, S.ALONG[i]), -1, 1)); be = np.degrees(np.arccos(np.clip(u @ v, -1, 1)) - r0)
            if sd: w = w * [-1, 1, 1, -1]
            o[nm].append(np.r_[w, be])
    return o
if __name__ == '__main__':
    st = int(sys.argv[1]) if len(sys.argv) > 1 else 4; at = ['%s:%d' % (t, k) for t in ('v1', 'v3') for k in range(0, 240, st)]; D = posed.dump(','.join(at)); R = {k: np.array([limbs(D[a]['G'])[k] for a in at]) for k in ('arm', 'leg')}; np.savez(W + 'cover.npz', at=at, **R)
    p_ = pickle.load(open(W + 'flexed.pkl', 'rb'))['out']; f = lambda z: np.c_[z[:, :3], z[:, 3:4] * .5]
    for nm, g in (('arm', 'ua.L'), ('leg', 'th.L')):
        q = np.r_[np.c_[p_[g]['at'][:, :3], p_[g]['at'][:, 3:4]], [[*S.ALONG[7 if nm == 'arm' else 26], 0]]]; X = R[nm].reshape(-1, 5); x = f(np.c_[X[:, :3], np.radians(X[:, 3])]); d = np.linalg.norm(x[:, None] - f(q)[None], axis=2); m = d.min(1); print(nm, 'nearest solved pose: median %.2f 90%% %.2f most %.2f' % (np.median(m), np.percentile(m, 90), m.max())); i = np.argsort(-m)[:14]
        for k in i: print('   ', at[k // 2], 'LR'[k % 2], np.round(X[k], 2).tolist(), 'off %.2f' % m[k], 'nearest', d[k].argmin())
