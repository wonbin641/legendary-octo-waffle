"""How heavy each piece of her is and where its middle lies, out of her own mesh as she stands at rest: slices along each bone, the hull of each slice.
   -> w/mass.npz (bone; share of the whole; the middle's place at rest, metres; and how she bears herself in the pictures: how far her back is bent, how her
   collars lie). mocap.py holds her upright with it: a film from the front hardly tells how far a body leans to the lens, but nobody stands with her weight
   before her toes; and it takes her shoulders as low as the pictures have them where the film leaves it open."""
import os, sys, numpy as np, skinny as S
from scipy.spatial import ConvexHull
from place import *
K = 25.5; HEAVY = {5: 1.04, 3: 1.06, 4: 1.06, 2: .92}   # (how dense beside the rest: a head and a neck are, a chest is full of air)
PIECES = [(0, (0, 1, 0)), (1, (0, 1, 0)), (2, (0, 1, 0)), (3, (0, 1, 0)), (5, (0, 1, 0)), (7, 8), (8, 10), (10, 17), (26, 27), (27, 28), (28, (0, 0, 1)), (31, 32), (32, 34), (34, 41), (50, 51), (51, 52), (52, (0, 0, 1))]
def home():
    """to which of these pieces each of the 77 bones belongs"""
    o = np.zeros(77, int); me = {b for b, _ in PIECES}
    for b in range(77):
        a = b
        if b >= 57:
            q = [int(c) for h, _, c, _, _ in S.BETW if int(h) == b]; a = q[0] if q else S.PAR[b]
        while a not in me: a = {4: 5, 6: 2, 30: 2}.get(a, S.PAR[a])
        o[b] = a
    return o
def weigh(step=.010):
    V, N, b, w, kind, F, sf = S.read(1, (0, 1, 4)); V = V / K; W7 = np.zeros((len(V), 77)); np.put_along_axis(W7, b, w, 1); at = home(); B = np.stack([W7[:, at == p].sum(1) for p, _ in PIECES], 1); mine = B.argmax(1); R = S.REST[:77] / K; bone, m, c = [], [], []
    for i, (p, to) in enumerate(PIECES):
        ax = np.array(to, float) if isinstance(to, tuple) else R[to] - R[p]; ax /= np.linalg.norm(ax); u = np.linalg.svd(np.eye(3) - np.outer(ax, ax))[0][:, :2]; q = V[mine == i]; t = q @ ax; vol = 0.; mid = np.zeros(3)
        for a in np.arange(t.min(), t.max(), step):
            k = (t >= a - step * .5) & (t < a + step * 1.5)
            if k.sum() < 4: continue
            x = q[k] @ u
            try: h = ConvexHull(x)
            except Exception: continue
            P = x[h.vertices]; Q = np.roll(P, -1, 0); cr = P[:, 0] * Q[:, 1] - Q[:, 0] * P[:, 1]; A = cr.sum() / 2; g = ((P + Q) * cr[:, None]).sum(0) / (6 * A); vol += abs(A) * step; mid += abs(A) * step * (u @ g + ax * (a + step / 2))
        bone.append(p); m.append(vol * HEAVY.get(p, 1.)); c.append(mid / vol)
    m, c = np.array(m), np.array(c); return np.array(bone), m, c
def bearing(of='gahfdc'):
    """out of the pictures' own poses (w/poses.json): her back's bend forward (radians), her left collar's turns about y and z beside what goes with the arm (the right one's mirrored into it)"""
    import json, torch, mocap as M; from scipy.spatial.transform import Rotation as Ro; q = json.load(open(W + 'poses.json')); T_ = M.T_; back, col = [], []
    for k in of:
        L = [Ro.from_quat(a).as_matrix() for a in q[k]['L']]; back.append(Ro.from_matrix(L[1] @ L[2]).as_rotvec()[0])
        for s, u in ((0, 1), (1, -1)): cl, ua = L[M.CL[s]], L[M.CL[s]] @ L[M.UA[s]]; r = M.rhythm(T_(ua[None]) @ M.UP0[s], s)[0].numpy(); col.append(Ro.from_matrix(r.T @ cl).as_rotvec()[1:] * u)
    return float(np.mean(back)), np.mean(col, 0)
if __name__ == '__main__':
    b, m, c = weigh(); R = S.REST[:77] / K; np.savez(W + 'mass.npz', bone=b, share=m / m.sum(), at=c); bb, cc = bearing(); np.savez(W + 'mass.npz', bone=b, share=m / m.sum(), at=c, back=bb, collar=cc); print('in the pictures: back bent %.3f, collar %s' % (bb, np.round(cc, 3).tolist())); ank = (R[28] + R[52]) / 2; g = (c * m[:, None]).sum(0) / m.sum(); print('all of her %.1f l (kg)' % (m.sum() * 1e3), {int(p): round(float(q / m.sum()), 3) for p, q in zip(b, m)}); print('her middle at rest', np.round(g, 3).tolist(), 'before her ankles by %.3f m, %.2f of her height' % (g[2] - ank[2], (g[1]) / 1.55))
