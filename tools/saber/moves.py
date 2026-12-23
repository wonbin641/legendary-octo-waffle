"""How he moves, taken from recordings of people (mocap.py) and laid on his own bones: five cuts of a two-handed sword, the
   guard, a run; and a few stances set by hand after the owner's two films. -> w/moves.bin (pack.gd makes art/saber/moves.res)
   A frame is 43 numbers (his own space: +z ahead, +x his left; metres, quaternions x y z w): where his hips are, how they are
   turned, the spine on them, the chest on that, the two collar bones on the chest; then for each arm, right first, as the chest
   sees it: the wrist, how the hand is turned, which way the elbow points."""
import place, numpy as np, json, struct, sys
import bones as K, fit, gear
from mocap import take, rot
from place import W as WD
from scipy.spatial.transform import Rotation as Q, Slerp
from scipy.interpolate import PchipInterpolator as Pch
from scipy.ndimage import gaussian_filter1d as gf
FPS = 60; r = K.rest(); u = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12); T_ = lambda A: np.swapaxes(A, -1, -2); mv = lambda A, v: np.einsum('...ij,...j->...i', A, v)
def axes(f, p):   # (x along f, y toward p, z beside them)
    x = u(np.asarray(f, float)); p = np.asarray(p, float); y = u(p - x * (x * p).sum(-1, keepdims=True)); return np.stack([x, y, np.cross(x, y)], -1)
def hands():
    """each hand in the pose he is made in: (the way of its knuckles, of its palm, the middle of the hilt in it, the way of the blade)"""
    V, jo, *_ = K.body(); o = {}
    for s in 'LR': w = jo['wrist.' + s][0]; k2, k5, k3 = (jo['finger%d-1.%s' % (n, s)][0] for n in (2, 5, 3)); f = u(k3 - w); q = k2 - k5; q = u(q - f * (q @ f)); p = np.cross(q, f); c, d = K.hold(s); p = p * np.sign(p @ (c - (k2 + k5) / 2)); o[s] = (f, p, c, d)
    return o
HAND = hands(); SG = {'L': 1., 'R': -1.}; SIDE = {'L': 'Left', 'R': 'Right'}; ARM = np.linalg.norm(r['faL'] - r['uaL']) + np.linalg.norm(r['handL'] - r['faL'])
def hold(s, d, f):
    """that hand's turn with the blade along d and its knuckles as near the way f as goes with it"""
    b0, f0 = HAND[s][3], HAND[s][0]; return axes(d, f) @ T_(axes(b0, f0))
def roll(d, f, lam=60.0):
    """how a hand lies round the blade d (rows): its knuckles the way the forearm f goes, evenly where the two are in one line"""
    n = len(d); e = np.zeros((n, 3)); e[0] = u(np.cross(d[0], [.3, .2, .9]) if abs(d[0] @ u(np.array([.3, .2, .9]))) < .95 else np.cross(d[0], [1., 0, 0]))
    for i in range(1, n): e[i] = u(e[i - 1] - d[i] * (e[i - 1] @ d[i]))      # (a frame carried along the blade without turning about it)
    g = np.cross(d, e); q = f - d * (f * d).sum(1, keepdims=True); a = np.unwrap(np.arctan2((q * g).sum(1), (q * e).sum(1))); w = (q ** 2).sum(1); w = w ** 1.5 + 1e-4; from scipy.linalg import solveh_banded; D = np.zeros((2, n)); D[1] = w + lam * np.r_[1, np.full(n - 2, 2.), 1]; D[0, 1:] = -lam; a = solveh_banded(D, w * a); return e * np.cos(a)[:, None] + g * np.sin(a)[:, None]
def body(q, y0, root):
    """a recording's frames as his: a dict of arrays; y0: the way that is straight ahead (radians), root: the place on the ground he stands at"""
    ix, R0, P0 = q['ix'], q['R0'], q['P0']; Y = rot('Y', np.array(-y0)); D = lambda j: Y @ q['R'][:, ix[j]] @ R0[ix[j]].T; X = lambda j: mv(Y, q['P'][:, ix[j]] - root); Gh, Gs, Gc = D('Hips'), D('Spine'), D('Spine1'); H = (X('LeftUpLeg') + X('RightUpLeg')) / 2; o = {'hip': H + mv(Gh, r['hips'] - (r['thL'] + r['thR']) / 2), 'Gh': Gh, 'Gs': Gs, 'Gc': Gc}
    for s in 'LR':
        n = SIDE[s]; C = T_(Gc) @ D(n + 'Shoulder'); sh = (r['clav' + s] - r['chest']) + mv(C, r['ua' + s] - r['clav' + s]); a, e, w = X(n + 'Arm'), X(n + 'ForeArm'), X(n + 'Hand'); k = ARM / (np.linalg.norm(P0[ix[n + 'ForeArm']] - P0[ix[n + 'Arm']]) + np.linalg.norm(P0[ix[n + 'Hand']] - P0[ix[n + 'ForeArm']])); v = mv(T_(Gc), w - a) * k; el = mv(T_(Gc), e - a) * k; ax = u(v); po = gf(el - ax * (el * ax).sum(-1, keepdims=True), 5, axis=0)
        f0 = u(P0[ix[n + 'Hand']] - P0[ix[n + 'ForeArm']]); A = axes(f0, [0, -1., 0]) @ T_(axes(HAND[s][0], HAND[s][1])); Gn = T_(Gc) @ D(n + 'Hand') @ A; o.update({'C' + s: C, 'w' + s: sh + v, 'h' + s: Gn, 'p' + s: u(po), 'far' + s: np.linalg.norm(v, axis=-1) / ARM, 'f' + s: u(gf(v - el, 2, axis=0))}); o['ank' + s] = X(n + 'Foot'); sg = SG[s]; o['ft' + s] = D(n + 'Foot') @ rot('Y', np.array(-sg * np.arctan2(gear.TOE_OUT[0], gear.TOE_OUT[2]))); o['toe' + s] = D(n + 'ToeBase'); o['knee' + s] = X(n + 'Leg')
    return o
def blade(o, q, y0):
    """a two-handed sword's blade from the lower hand's palm to the upper one's: the hands laid round it as their forearms come (the recordings have no wrists of their own); -> how far each wrist is bent"""
    ix, P = q['ix'], q['P']; pl = {s: P[:, ix[SIDE[s] + 'Hand']] + u(P[:, ix[SIDE[s] + 'HandIndex1_end']] - P[:, ix[SIDE[s] + 'Hand']]) * .085 for s in 'LR'}; d = u(gf(u(pl['R'] - pl['L']), 3.0, axis=0)); d = mv(T_(o['Gc']) @ rot('Y', np.array(-y0)), d); off = {}
    for s in 'RL': o['h' + s] = hold(s, d, roll(d, o['f' + s])); off[s] = np.degrees(np.arccos(np.clip((mv(o['h' + s], HAND[s][0]) * o['f' + s]).sum(-1), -1, 1)))
    o['d'] = d; return off
LOW = -.098      # (the left hand's middle under the right one's, along the red hilt)
def two(o):
    """the left hand on the hilt under the right one"""
    c = o['wR'] + mv(o['hR'], HAND['R'][2] - r['handR']); o['wL'] = c + o['d'] * LOW - mv(o['hL'], HAND['L'][2] - r['handL'])
def pack(o, t=None, src=None):
    """frames in a row; t: at these times (s) of the recording's own"""
    qs = lambda A: Q.from_matrix(A); L = {'Sq': T_(o['Gh']) @ o['Gs'], 'Cq': T_(o['Gs']) @ o['Gc']}; col = [o['hip'], qs(o['Gh']), qs(L['Sq']), qs(L['Cq']), qs(o['CL']), qs(o['CR'])]
    for s in 'RL': col += [o['w' + s], qs(o['h' + s]), o['p' + s]]
    n = len(o['hip']); out = []
    for c in col:
        if isinstance(c, Q): c = Slerp(src, c)(np.clip(t, src[0], src[-1])).as_quat() if t is not None else c.as_quat()
        elif t is not None: c = np.stack([np.interp(t, src, c[:, i]) for i in range(3)], 1)
        out.append(c)
    out[11] = u(out[11]) if len(out) > 11 else out[-1]; A = np.concatenate(out, 1)
    for k in (3, 7, 11, 15, 19, 26, 36):   # (each turn the short way from the last)
        for i in range(1, len(A)):
            if (A[i, k:k + 4] * A[i - 1, k:k + 4]).sum() < 0: A[i, k:k + 4] *= -1
    for k in (30, 40): A[:, k:k + 3] = u(A[:, k:k + 3])
    return A
def cut(q, y0, knots):
    """a stretch of the recording in the fight's own time: knots (seconds from the blow, seconds of the recording)"""
    a = int(max(0, knots[0][1] - .1) * q['fps']); b = int((knots[-1][1] + .1) * q['fps']); ix = q['ix']; feet = (q['P'][a:b, ix['LeftFoot']] + q['P'][a:b, ix['RightFoot']]) / 2; root = np.r_[feet.mean(0)[0], np.percentile(q['P'][:, [ix['LeftFoot'], ix['RightFoot']], 1], 10) - K.rest()['ftL'][1], feet.mean(0)[2]]; p = {**q, 'R': q['R'][a:b], 'P': gf(q['P'][a:b], 1.2, axis=0)}; o = body(p, y0, root); off = blade(o, p, y0); two(o); src = np.arange(a, b) / q['fps']; x = [k[0] for k in knots]; n0, n1 = int(np.floor(x[0] * FPS)), int(np.ceil(x[-1] * FPS)); tau = np.arange(n0, n1 + 1) / FPS; t = Pch(x, [k[1] for k in knots])(np.clip(tau, x[0], x[-1])); A = pack(o, t, src); feet = [np.round(np.degrees(np.arctan2(*(o['ft' + s].mean(0)[[0, 2], 2]))) + SG[s] * 15.6) for s in 'LR']; return tau[0], A, o, off, feet
def feet_(o):
    """his feet: for each, left first, where the ankle is, how the foot is turned, how far its toes are bent back"""
    c = []
    for s in 'LR': c += [o['ank' + s], Q.from_matrix(o['ft' + s]).as_quat(), np.arcsin(np.clip((T_(o['ft' + s]) @ o['toe' + s])[:, 1, 2], -1, 1))[:, None]]
    return np.concatenate(c, 1)
def swap(A, B):
    """the same moment, his left and right changed over"""
    m = lambda v: v * [-1., 1, 1]; q = lambda v: v * [1., -1, -1, 1]; return np.concatenate([m(A[:, :3]), q(A[:, 3:7]), q(A[:, 7:11]), q(A[:, 11:15]), q(A[:, 19:23]), q(A[:, 15:19]), m(A[:, 33:36]), q(A[:, 36:40]), m(A[:, 40:43]), m(A[:, 23:26]), q(A[:, 26:30]), m(A[:, 30:33])], 1), np.concatenate([m(B[:, 8:11]), q(B[:, 11:15]), B[:, 15:16], m(B[:, :3]), q(B[:, 3:7]), B[:, 7:8]], 1)
QS, QF = (3, 7, 11, 15, 19, 26, 36), (3, 11)
def run(name='78_06', t0=.27, step=.31, a=.20, b=.86, n=32, har=6):
    """one round of a run (two steps), as he goes on the spot: made even by taking each step also as the other leg's; phase 0: his left foot comes down"""
    q = take(name); ix, P, fps = q['ix'], q['P'], q['fps']; i0, i1 = int(a * fps), int(b * fps); t = np.arange(i0, i1) / fps; hip = P[i0:i1, 0]; m = (t > t0) & (t < t0 + 2 * step - .1); k = np.polyfit(t[m], hip[m], 1); y0 = np.arctan2(k[0][0], k[0][2]); sp = np.hypot(k[0][0], k[0][2]); root = t[:, None] * k[0] + k[1]; root[:, 1] = min(np.percentile(P[:, ix[j], 1], 4) for j in ('LeftToeBase', 'RightToeBase')) - .012; p = {**q, 'R': q['R'][i0:i1], 'P': P[i0:i1]}; o = body(p, y0, root); A, B = pack(o), feet_(o); A2, B2 = swap(A, B); ph = (t - t0) / (2 * step); X = np.concatenate([np.c_[A, B], np.c_[A2, B2]]); ph = np.r_[ph, ph + .5]
    for c in list(QS) + [43 + c for c in QF]: ref = X[len(X) // 4, c:c + 4]; X[:, c:c + 4] *= np.sign((X[:, c:c + 4] * ref).sum(1, keepdims=True))
    w = np.exp(-(((ph % 1 if False else ph) - np.r_[np.full(len(t), .5), np.full(len(t), 1.0)]) / .42) ** 4); F = lambda x: np.concatenate([[np.ones_like(x)]] + [[np.cos(2 * np.pi * h * x), np.sin(2 * np.pi * h * x)] for h in range(1, har + 1)]).T; reg = np.diag(np.r_[0, np.repeat(np.arange(1, har + 1) ** 4 * 2e-4, 2)]); C = np.linalg.solve(F(ph).T @ (F(ph) * w[:, None]) + reg * len(ph) / 100, F(ph).T @ (X * w[:, None])); err = np.sqrt(((F(ph) @ C - X) ** 2 * w[:, None]).sum(0) / w.sum())
    fine = np.linspace(0, 1, 400, endpoint=False); Y = F(fine) @ C; land = fine[np.argmax((Y[:, 43 + 1] < .115) & (np.roll(Y[:, 43 + 1], 1) >= .115) & (Y[:, 45] > 0))]; x = (np.arange(n) / n + land) % 1; D = F(x) @ C
    for c in list(QS) + [43 + c for c in QF]: D[:, c:c + 4] = u(D[:, c:c + 4])
    for c in (30, 40): D[:, c:c + 3] = u(D[:, c:c + 3])
    print('run %s: %.2f m/s, a round of %.2f s and %.2f m; left foot down at %.3f; misses %.1f mm (hips) %.1f mm (ankles) %.1f mm (wrists)' % (name, sp, 2 * step, sp * 2 * step, land, err[:3].max() * 1e3, err[43:46].max() * 1e3, err[23:26].max() * 1e3)); return D, sp * 2 * step
CUTS = {   # (mirrored: the man recorded holds his sword left hand first)
    'chop': (-24, ((-.62, 2.25), (-.27, 2.96), (0, 3.34), (.34, 3.78))), 'kesa': (-26, ((-.62, 8.28), (-.27, 8.92), (0, 9.23), (.34, 9.60))), 'gyaku': (-9, ((-.60, 6.25), (-.27, 6.92), (0, 7.30), (.34, 7.72))),
    'flatR': (-15, ((-.60, 12.30), (-.27, 12.97), (0, 13.36), (.30, 13.62))), 'flatL': (6, ((-.56, 13.56), (-.27, 14.08), (0, 14.47), (.32, 14.78)))}
def main():
    q = take('02_07', True); T, D = {}, []; n = 0
    for k, (y, kn) in CUTS.items():
        t0, A, o, off, feet = cut(q, np.radians(y), kn); T[k] = [n, len(A), round(float(t0), 4)]; D.append(A); n += len(A); i = int(round(-t0 * FPS)); d = o['d']; print('%-6s %d frames from %.2f s; the wrists bent %s and %s deg; hips %.3f high at the blow; reach %.2f' % (k, len(A), t0, *(np.round(np.percentile(off[s], [50, 95])) for s in 'RL'), A[i, 1], o['farR'].max()), 'feet', feet)
    t0, A, o, off, feet = cut(q, np.radians(-4), ((0, 18.0), (.5, 18.5))); A = A.mean(0, keepdims=True)
    for k in (3, 7, 11, 15, 19, 26, 36): A[:, k:k + 4] = u(A[:, k:k + 4])
    T['guard'] = [n, 1, 0]; D.append(A); n += 1; print('guard', np.round(A[0, :3], 3), 'chest turned', np.round(np.degrees(np.arctan2(*o['Gc'].mean(0)[[0, 2], 2]))), 'hips', np.round(np.degrees(np.arctan2(*o['Gh'].mean(0)[[0, 2], 2]))), 'blade', np.round(mv(o['Gc'], o['d']).mean(0), 2))
    A, st = run(); T['run'] = [n * 43, len(A), round(float(st), 4)]; D = np.r_[np.concatenate(D).ravel(), A.ravel()].astype('<f4'); T = {k: ([v[0] * 43] + v[1:] if k != 'run' else v) for k, v in T.items()}; np.savetxt(WD + 'run.txt', A, '%.3f'); L = A[:, 43:51]
    print('left ankle z', np.round(L[:, 2], 2), '\n  height', np.round(L[:, 1], 3), '\n  heel up', np.round(np.degrees(Q.from_quat(L[:, 3:7]).as_euler('yxz')[:, 1])), '\n  toes', np.round(np.degrees(L[:, 7])), '\nhips y', np.round(A[:, 1], 3), 'x', np.round(A[:, 0], 3))
    j = json.dumps(T).encode(); j += b' ' * (-len(j) % 4); open(WD + 'moves.bin', 'wb').write(struct.pack('<I', len(j)) + j + D.tobytes()); print(T, D.shape)
if __name__ == '__main__': main()
