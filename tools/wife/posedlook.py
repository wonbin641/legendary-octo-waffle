"""A quick look at her in poses of the game, dressed (skin where the suit leaves it free, the suit dark): posedlook.py OUT at:yaw:pitch:cx,cy,h ..."""
import os, sys, numpy as np, cv2, posed, clay as CL
from place import *
C = {**{k: (150, 172, 214.) for k in range(6)}, 6: (62, 58, 58.), 7: (92, 88, 88.), 8: (190, 186, 184.), 9: (26, 24, 24.), 10: (214, 214, 214.), 11: (205, 205, 205.), 12: (190, 190, 190.), 13: (225, 225, 225.), 14: (228, 228, 228.), 15: (205, 205, 205.), 16: (170, 170, 170.), 17: (30, 30, 30.), 18: (120, 140, 200.)}
def look(M, p, yaw=0, pitch=0, box=(0, 1.2, .8), H=700, asp=1., own=True, **k):
    """own: seen from her chest's own front (its place and turn taken out)"""
    p = dict(p, looks=p['looks'] * 0) if own else p; X, N = M.at(p, **k)
    if own: R = p['G'][2]; X = (X - p['P'][2]) @ R + posed.S.REST[2]; N = N @ R
    X = X / 25.5; col = np.array([C.get(int(q), (150, 172, 214.)) for q in M.kind]); return CL.draw(X, None, yaw, box, H, asp, pitch, col=col, tri=M.F, N=N, lamp=(.45, .55, .7))
if __name__ == '__main__':
    A = [a.split('@') for a in sys.argv[2:]]; D = posed.dump(','.join(dict.fromkeys(a[0] for a in A))); M = posed.Model(int(os.environ.get('LV', 1)), (0, 1, 4)); o = []
    for a in A: v = [float(x) for x in a[1].split(',')]; o.append(look(M, D[a[0]], v[0], v[1], (v[2], v[3], v[4])))
    im = np.hstack(o); cv2.imwrite(O + sys.argv[1] + '.jpg', im, [1, 90]); print(im.shape)
