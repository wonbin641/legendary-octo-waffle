"""One arm alone from all round: armlook.py OUT L|R rest|v1:20 ... (eight views about the forearm's own line)"""
import os, sys, numpy as np, cv2, posed, clay as CL, skinny as S
from place import *
from posedlook import C
M = posed.Model(int(os.environ.get('LV', 0)), (1,)); sd = sys.argv[2]; at = sys.argv[3:]; D = posed.dump(','.join(a for a in at if a != 'rest')) if any(a != 'rest' for a in at) else {}; s = 0 if sd == 'L' else 24
arm = [7 + s] + list(range(8 + s, 26 + s)) + ([57, 58, 59, 60, 61] if s == 0 else [67, 68, 69, 70, 71]); W_ = (np.isin(M.b, arm) * M.w).sum(1) > .9; F = M.F[W_[M.F].all(1)]; o = []
for a in at:
    if a == 'rest': X, N, e, w = M.V, M.N, S.REST[8 + s], S.REST[10 + s]
    else: p = D[a]; X, N = M.at(p); e, w = p['P'][8 + s], p['P'][10 + s]
    u = (w - e) / np.linalg.norm(w - e); h = np.array([0, 0, 1.]); h = h - u * (h @ u); h /= np.linalg.norm(h); r = np.cross(u, h); c = e + (w - e) * .42; Q = np.stack([r, u, h]) ; X2 = (X - c) @ Q.T / 25.5; N2 = N @ Q.T; X2[:, 1] *= -1; N2[:, 1] *= -1; X2[:, 0] *= -1; N2[:, 0] *= -1; col = np.tile((150, 172, 214.), (len(X), 1))
    o.append(np.hstack([CL.draw(X2, None, y, (0, 0, .36), 460, .55, 0, col=col, tri=F, N=N2, lamp=(.65, .35, .6)) for y in range(0, 360, 45)]))
cv2.imwrite(O + sys.argv[1] + '.jpg', np.vstack(o), [1, 90]); print(np.vstack(o).shape)
