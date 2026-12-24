"""The giant's own body, under everything that has grown on it: a muscular man of MakeHuman's, each bone carried to where the
   owner's pictures have it (tpose: his arms straight out, to be laid over that picture; rest: arms half down, the pose the
   model is made in), long arms, short legs, huge hands and feet, a hump, the head low and forward.  12 m tall in the T-pose."""
import numpy as np, human as H
K = 12 / 1300.                                    # (metres to a pixel of the T-pose picture; its middle x 1000, its ground y 1435)
def px(x, y, z=0.): return np.array([(x - 1000) * K, (1435 - y) * K, z])
LOOK = {'macrodetails/caucasian-male-young': 1., 'macrodetails/universal-male-young-maxmuscle-averageweight': .8, 'macrodetails/universal-male-young-maxmuscle-maxweight': .2}
def unit(v): v = np.asarray(v, float); return v / np.linalg.norm(v)
def frame(d, up):
    x = unit(d); z = np.cross(x, up); z /= np.linalg.norm(z); return np.stack([x, np.cross(z, x), z], 1)
def carry(h0, t0, h1, t1, side, front, up0=(0, 0, 1), up1=(0, 0, 1), along=None):
    """what takes the bone h0-t0 to h1-t1: as long as it has to be, `front` as thick towards up, `side` as thick across it"""
    A = frame(t1 - h1, up1) @ np.diag([np.linalg.norm(t1 - h1) / np.linalg.norm(t0 - h0) if along is None else along, front, side]) @ frame(t0 - h0, up0).T
    M = np.eye(4); M[:3, :3] = A; M[:3, 3] = h1 - A @ h0; return M
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

# the spine: (MakeHuman's bone, where it starts, across, deep); it goes on to where the next one starts
SPINE = [('root', (0, 5.05, -.10), 8.7, 8.8), ('spine05', (0, 5.45, -.06), 9.0, 9.2), ('spine04', (0, 6.15, .02), 9.6, 10.6), ('spine03', (0, 6.75, .04), 10.2, 11.4), ('spine02', (0, 7.45, .02), 10.8, 11.0), ('spine01', (0, 8.20, .10), 10.4, 10.0),
         ('neck01', (0, 9.35, .62), 12.0, 10.5), ('neck02', (0, 9.58, .86), 12.0, 10.5), ('neck03', (0, 9.78, 1.10), 11.0, 10.0), ('head', (0, 9.98, 1.34), 10.4, 10.2)]
HEAD_END = (0, 11.62, 1.50)
# the limbs (its left): T-pose from the picture; rest: the same lengths, half down and a little forward
SHO, ELB, WRI = np.array([2.12, 9.02, .05]), np.array([4.45, 8.78, -.05]), np.array([6.55, 8.62, .12])
UA, FA = np.linalg.norm(ELB - SHO), np.linalg.norm(WRI - ELB)
HIP, KNE, ANK = np.array([.88, 5.1, -.02]), np.array([1.32, 3.0, .22]), np.array([1.5, .98, -.22])
DN_U, DN_F = unit((.70, -.68, .10)), unit((.62, -.70, .36))
def joints(rest):
    if not rest: return SHO, ELB, WRI, unit((1, -.10, .16))
    s = SHO + np.array([-.05, -.12, .03]); e = s + DN_U * UA; w = e + DN_F * FA; return s, e, w, unit((.52, -.76, .38))
def body(rest=True):
    """-> all of MakeHuman's points in the giant's shape, {bone: (head, tail)}, each bone's matrix, the Body"""
    B = H.Body(LOOK); M = {}; J = lambda n: B.J[B.ix[n]]; J0 = lambda n: B.J[B.ix[n], 0]; J1 = lambda n: B.J[B.ix[n], 1]
    for i, (b, at, sx, sz) in enumerate(SPINE):
        n1 = np.array(SPINE[i + 1][1], float) if i + 1 < len(SPINE) else np.array(HEAD_END); h0 = J0(b); t0 = J0(SPINE[i + 1][0]) if i + 1 < len(SPINE) else J1(b); h0 = h0 * [0, 1, 1]; t0 = t0 * [0, 1, 1]
        M[b] = carry(h0, t0, np.array(at, float), n1, sx, sz)
    for S, sx in (('.L', 1), ('.R', -1)):
        f = np.array([sx, 1, 1]); s, e, w, hd = [q * f for q in joints(rest)]; hp, kn, an = HIP * f, KNE * f, ANK * f
        up = np.array((0, .25, 1.)) if not rest else np.array((.1 * sx, .55, 1.)); th0 = J0('finger2-1' + S) - J0('finger5-1' + S)
        cl = np.array([.28 * sx, 9.05, .55]); M['clavicle' + S] = carry(J0('clavicle' + S), J1('clavicle' + S), cl, s + np.array([-.75 * sx, .32, .0]), 9.5, 9.5, (0, 0, 1), (0, 0, 1)); M['shoulder01' + S] = carry(J0('shoulder01' + S), J0('upperarm01' + S), s + np.array([-.75 * sx, .32, .0]), s, 10.5, 10.0)
        m0 = J0('upperarm02' + S); m1 = s + (e - s) * .5; M['upperarm01' + S] = carry(J0('upperarm01' + S), m0, s, m1, 10.0, 10.0, up1=up); M['upperarm02' + S] = carry(m0, J0('lowerarm01' + S), m1, e, 10.2, 10.2, up1=up)
        # the forearm turns over between elbow and wrist until the thumb leads, as the pictures have it
        tu = np.array((0, .1, 1.)) if not rest else np.array((-.35 * sx, .25, 1.)); m0 = J0('lowerarm02' + S); m1 = e + (w - e) * .5; ax = frame(J0('wrist' + S) - J0('lowerarm01' + S), (0, 0, 1))
        M['lowerarm01' + S] = carry(J0('lowerarm01' + S), m0, e, m1, 10.8, 10.8, up1=up); a0 = th0 - ax[:, 0] * (th0 @ ax[:, 0]); M['lowerarm02' + S] = carry(m0, J0('wrist' + S), m1, w, 13.2, 13.2, up0=a0, up1=tu)
        k = 12.4; M['wrist' + S] = carry(J0('wrist' + S), J0('finger3-1' + S), w, w + hd, k, k, up0=th0, up1=tu, along=k)
        up = np.array((.22 * sx, 0, 1.)); M['pelvis' + S] = M['root']; m0 = J0('upperleg02' + S); q = hp + (kn - hp) * .32
        M['upperleg01' + S] = carry(J0('upperleg01' + S), m0, hp, q, 8.8, 9.2, up1=up); M['upperleg02' + S] = carry(m0, J0('lowerleg01' + S), q, kn, 8.9, 9.4, up1=up)
        m0 = J0('lowerleg02' + S); q = kn + (an - kn) * .5; M['lowerleg01' + S] = carry(J0('lowerleg01' + S), m0, kn, q, 11.2, 10.2, up1=up); M['lowerleg02' + S] = carry(m0, J0('foot' + S), q, an, 14.0, 12.4, up1=up)
        a0 = J0('foot' + S); b0 = J0('toe2-1' + S); d = unit((.30 * sx, 0, 1.)); g0 = np.array([a0[0], -.8181, a0[2]]); g1 = np.array([an[0], 0, an[2]]); M['foot' + S] = carry(g0, np.array([b0[0], -.8181, b0[2]]), g1, g1 + d, 14.0, 13.4, up0=(0, 1, 0), up1=(0, 1, 0), along=9.8)
    out = np.zeros((len(B.B), 4, 4))
    for i, b in enumerate(B.B): out[i] = M[b] if b in M else out[B.par[i]]     # (fingers, toes, face go with what they grow from)
    # the fingers as the pictures have them: half closed, the thumb out
    for i, b in enumerate(B.B):
        if b.startswith('finger'):
            p = B.par[i]; f, j = int(b[6]), int(b[8]); S = b[-2:]; w = out[B.ix['wrist' + S]][:3, :3]; h = (out[p] @ np.r_[B.J[i, 0], 1])[:3]
            nail = unit(w @ np.cross(B.J[B.ix['finger5-1' + S], 0] - B.J[B.ix['finger2-1' + S], 0], B.J[B.ix['finger3-1' + S], 0] - B.J[B.ix['wrist' + S], 0])); d = unit(out[p][:3, :3] @ (B.J[i, 1] - B.J[i, 0])); ax = unit(np.cross(d, nail))
            a = {1: (4, 12, 14)[j - 1], 2: (14, 30, 22)[j - 1], 3: (20, 36, 26)[j - 1], 4: (24, 38, 28)[j - 1], 5: (24, 36, 28)[j - 1]}[f]; a = a if S == '.L' else -a
            R = H.rot(ax, a); T = np.eye(4); T[:3, :3] = R; T[:3, 3] = h - R @ h; out[i] = T @ out[p]
    h = np.c_[B.P, np.ones(len(B.P))]; W = B.W.copy(); W[B.bare, B.ix['head']] = 1; P = np.einsum('vb,bij,vj->vi', W, out, h, optimize=True)[:, :3]
    # the hump, and the great shoulders rising to it; the chest a barrel
    y, z, x = P[:, 1], P[:, 2], P[:, 0]; arm = W[:, [B.ix[b] for b in B.B if b.split('-')[0].split('.')[0] in ('upperarm01', 'upperarm02', 'lowerarm01', 'lowerarm02', 'wrist', 'finger1', 'finger2', 'finger3', 'finger4', 'finger5') or b.startswith('metacarpal')]].sum(1); hd = W[:, [B.ix[b] for b in B.B if b in ('head', 'jaw') or b.startswith(('neck', 'oris', 'levator', 'oculi', 'orbic', 'special', 'temporalis', 'risorius', 'tongue', 'eye'))]].sum(1)
    k = np.exp(-((y - 9.0) / 1.25) ** 2 - (x / 1.9) ** 2) * smooth(.5, -.7, z) * (1 - .8 * arm) * (1 - hd); P[:, 2] -= .85 * k; P[:, 1] += .75 * np.exp(-((y - 9.6) / .9) ** 2 - (x / 1.9) ** 2) * smooth(1.1, -.3, z) * (1 - hd) * (1 - .6 * arm)
    return P, {b: tuple((out[i] @ np.r_[q, 1])[:3] for q in B.J[i]) for i, b in enumerate(B.B)}, out, B
if __name__ == '__main__':
    import cv2, look as L, sys
    from place import O, PH
    F = H.tris(H.quads('body')); P, J, M, B = body(False); s = L.Scene(P, F); h = 1500 * K; im = L.shoot(s, 0, 0, (0, (1435 - 750) * K, 0), h, 2000, 1500, ao=6); ph = cv2.imread(PH + 'tpose.webp'); m = (np.abs(im.astype(int) - im[0, 0]).sum(2) > 6)[..., None]
    L.save(O + 'giant_t.jpg', cv2.resize(np.where(m, (ph * .45 + im * .55).astype(np.uint8), ph)[80:1470, 40:1960], None, fx=.7, fy=.7, interpolation=cv2.INTER_AREA))
    P, J, M, B = body(True); s = L.Scene(P, F); at = (0, 5.9, 0); L.save(O + 'giant_r.jpg', L.shoot(s, 0, 0, at, 13, 1000, 900, ao=6), L.shoot(s, 90, 0, at, 13, 560, 900, ao=6), L.shoot(s, 180, 0, at, 13, 1000, 900, ao=6))
