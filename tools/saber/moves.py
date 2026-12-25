"""How he moves, taken from recordings of people (mocap.py) and laid on his own bones: five cuts of a two-handed sword, a run
   and a jog; a baseball swing, two thrusts of a knife and a grenade thrown (the men with other weapons, (다음 버전)); and the
   stances he holds, set by hand after the owner's two films. -> w/moves.bin, moves.json (pack.gd: art/saber/moves.res)
   A frame is 39 numbers in his own space (+z ahead, +x his left; metres, quaternions x y z w): where his hips are, how they are
   turned, how his chest is; then an arm at a time, right first, as the chest sees it: the collar bone's turn, where the wrist is
   from the chest's joint, how the hand is turned, which way the elbow points. A round of running adds 12 for the feet, left
   first: where the foot is on the ground (to his left, ahead), how high over it, how far its heel is up, which way it points,
   how far the toes are bent back."""
import place, numpy as np, json
import bones as K, fit, gear
from mocap import take, rot
from place import W as WD
from scipy.linalg import solveh_banded
from scipy.spatial.transform import Rotation as Q, Slerp
from scipy.interpolate import PchipInterpolator as Pch
from scipy.ndimage import gaussian_filter1d as gf
FPS = 60; r = K.rest(); u = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12); T_ = lambda A: np.swapaxes(A, -1, -2); mv = lambda A, v: np.einsum('...ij,...j->...i', A, v); V3 = lambda *a: np.array(a, float)
HIP, GH, GC, RA, LA = 0, 3, 7, 11, 25; CL, WR, HQ, PO = 0, 4, 7, 11; QS = (3, 7, 11, 18, 25, 32); US = (22, 36)      # (where in a frame each thing is; its turns; its directions)
def axes(f, p):
    """three axes: x along f, y toward p, z beside them"""
    x = u(np.asarray(f, float)); p = np.asarray(p, float); y = u(p - x * (x * p).sum(-1, keepdims=True)); return np.stack([x, y, np.cross(x, y)], -1)
def hands():
    """each hand in the pose he is made in: (the way of its knuckles, of its palm, the middle of the hilt in it, the way of the blade)"""
    V, jo, *_ = K.body(); o = {}
    for s in 'LR': w = jo['wrist.' + s][0]; k2, k5, k3 = (jo['finger%d-1.%s' % (n, s)][0] for n in (2, 5, 3)); f = u(k3 - w); q = k2 - k5; q = u(q - f * (q @ f)); p = np.cross(q, f); c, d = K.hold(s); p = p * np.sign(p @ (c - (k2 + k5) / 2)); o[s] = (f, p, c, d)
    return o
HAND = hands(); SG = {'L': 1., 'R': -1.}; SIDE = {'L': 'Left', 'R': 'Right'}; ARM = np.linalg.norm(r['faL'] - r['uaL']) + np.linalg.norm(r['handL'] - r['faL']); LOW = -.098   # (the left hand's middle under the right one's, along the red hilt)
def hold(s, d, f):
    """that hand's turn with the blade along d and its knuckles as near the way f as goes with it"""
    return axes(d, f) @ T_(axes(HAND[s][3], HAND[s][0]))
def roll(d, f, lam=60.0):
    """how a hand lies round the blade d (rows): its knuckles the way the forearm f goes, evenly where the two are in one line"""
    n = len(d); e = np.zeros((n, 3)); a0 = u(V3(.3, .2, .9)); e[0] = u(np.cross(d[0], a0 if abs(d[0] @ a0) < .95 else V3(1, 0, 0)))
    for i in range(1, n): e[i] = u(e[i - 1] - d[i] * (e[i - 1] @ d[i]))      # (a frame carried along the blade without turning about it)
    g = np.cross(d, e); q = f - d * (f * d).sum(1, keepdims=True); a = np.unwrap(np.arctan2((q * g).sum(1), (q * e).sum(1))); w = (q ** 2).sum(1) ** 1.5 + 1e-4; D = np.zeros((2, n)); D[1] = w + lam * np.r_[1, np.full(n - 2, 2.), 1]; D[0, 1:] = -lam; a = solveh_banded(D, w * a); return e * np.cos(a)[:, None] + g * np.sin(a)[:, None]
def turn_of(G): return np.arctan2(G[..., 0, 2], G[..., 2, 2])     # (which way it faces, round the upright)
def body(q, y0, root):
    """a recording's frames as his: a dict of arrays; y0: the way that is straight ahead (radians), root: the place on the ground he stands at"""
    ix, R0, P0 = q['ix'], q['R0'], q['P0']; Y = rot('Y', np.array(-y0)); D = lambda j: Y @ q['R'][:, ix[j]] @ R0[ix[j]].T; X = lambda j: mv(Y, q['P'][:, ix[j]] - root); Gh, Gc = D('Hips'), D('Spine1'); H = (X('LeftUpLeg') + X('RightUpLeg')) / 2; o = {'hip': H + mv(Gh, r['hips'] - (r['thL'] + r['thR']) / 2), 'Gh': Gh, 'Gc': Gc}
    for s in 'LR':
        n = SIDE[s]; C = T_(Gc) @ D(n + 'Shoulder'); sh = (r['clav' + s] - r['chest']) + mv(C, r['ua' + s] - r['clav' + s]); a, e, w = X(n + 'Arm'), X(n + 'ForeArm'), X(n + 'Hand'); L = lambda i, j: np.linalg.norm(P0[ix[n + i]] - P0[ix[n + j]]); k = ARM / (L('ForeArm', 'Arm') + L('Hand', 'ForeArm')); v = mv(T_(Gc), w - a) * k; el = mv(T_(Gc), e - a) * k; ax = u(v); po = gf(el - ax * (el * ax).sum(-1, keepdims=True), 5, axis=0)
        f0 = u(P0[ix[n + 'Hand']] - P0[ix[n + 'ForeArm']]); A = axes(f0, [0, -1., 0]) @ T_(axes(HAND[s][0], HAND[s][1])); o.update({'C' + s: C, 'w' + s: sh + v, 'h' + s: T_(Gc) @ D(n + 'Hand') @ A, 'p' + s: u(po), 'f' + s: u(gf(v - el, 2, axis=0)), 'ank' + s: X(n + 'Foot'), 'toe' + s: D(n + 'ToeBase'), 'ft' + s: D(n + 'Foot') @ rot('Y', np.array(-SG[s] * np.arctan2(gear.TOE_OUT[0], gear.TOE_OUT[2])))})
    return o
def blade(o, q, y0):
    """a two-handed sword's blade from the lower hand's palm to the upper one's (his chest's own space)"""
    ix, P = q['ix'], q['P']; pl = {s: P[:, ix[SIDE[s] + 'Hand']] + u(P[:, ix[SIDE[s] + 'HandIndex1_end']] - P[:, ix[SIDE[s] + 'Hand']]) * .085 for s in 'LR'}; o['d'] = mv(T_(o['Gc']) @ rot('Y', np.array(-y0)), u(gf(u(pl['R'] - pl['L']), 3.0, axis=0)))
def ease(o, c, h, most=24.0, share=.45):
    """his chest turned less far from straight ahead (by the share c), his arms where they were; bent over no further than about
    `most` degrees (his head stays where a bullet meets it), his arms following it up (all but the given share); his hips turned less (the share h is left)"""
    a = np.unwrap(turn_of(o['Gc'])); arms(o, rot('Y', a * c)); up = o['Gc'][:, :, 1]; ax = np.cross(up, [0, 1., 0]); ln = np.linalg.norm(ax, axis=1); th = np.arctan2(ln, up[:, 1]); m = np.radians(most); by = th - m * np.tanh(th / m); arms(o, T_(Q.from_rotvec(ax / np.maximum(ln, 1e-6)[:, None] * by[:, None]).as_matrix()), share)
    b = np.unwrap(turn_of(o['Gh'])); o['Gh'] = rot('Y', -b * (1 - h)) @ o['Gh']
def arms(o, B, share=1.0):
    """his chest turned back by B (world), his arms left (that share of it) where they were"""
    G = T_(B) @ o['Gc']; J = Q.from_rotvec(Q.from_matrix(T_(G) @ B @ G).as_rotvec() * share).as_matrix(); o['Gc'] = G
    for s in 'RL':
        o['w' + s] = mv(J, o['w' + s])
        for k in 'pf': o[k + s] = mv(J, o[k + s])
    o['d'] = mv(J, o['d'])
def grip(o):
    """both hands round the hilt as their forearms come (the recordings have no wrists of their own), the left one under the right; -> how far each wrist is bent (degrees), how far each arm is stretched"""
    d = o['d']; bent = {}
    for s in 'RL': o['h' + s] = hold(s, d, roll(d, o['f' + s])); bent[s] = np.degrees(np.arccos(np.clip((mv(o['h' + s], HAND[s][0]) * o['f' + s]).sum(-1), -1, 1)))
    off = d * LOW - mv(o['hL'], HAND['L'][2] - r['handL']) + mv(o['hR'], HAND['R'][2] - r['handR']); sh = {s: (r['clav' + s] - r['chest']) + mv(o['C' + s], r['ua' + s] - r['clav' + s]) for s in 'RL'}; w = o['wR'].copy(); m = .965 * ARM
    for _ in range(60):   # (the hilt drawn in till both arms reach it)
        for s, k in (('R', 0.), ('L', 1.)): v = w + off * k - sh[s]; n = np.linalg.norm(v, axis=1, keepdims=True); w -= v * np.maximum(1 - m / n, 0)
    w = o['wR'] + gf(w - o['wR'], 4, axis=0); o['wR'], o['wL'] = w, w + off; return bent
def reach(A):
    """how much of each arm's length the wrist is from its shoulder"""
    o = []
    for b, s in ((RA, 'R'), (LA, 'L')): sh = (r['clav' + s] - r['chest']) + mv(Q.from_quat(A[:, b + CL:b + CL + 4]).as_matrix(), r['ua' + s] - r['clav' + s]); o.append(np.linalg.norm(A[:, b + WR:b + WR + 3] - sh, axis=1) / ARM)
    return o
def pack(o, t=None, src=None):
    """frames in a row; t: at these times (s) of the recording's own"""
    qs = Q.from_matrix; col = [o['hip'], qs(o['Gh']), qs(o['Gc'])]
    for s in 'RL': col += [qs(o['C' + s]), o['w' + s], qs(o['h' + s]), o['p' + s]]
    out = []
    for c in col:
        if isinstance(c, Q): c = Slerp(src, c)(np.clip(t, src[0], src[-1])).as_quat() if t is not None else c.as_quat()
        elif t is not None: c = np.stack([np.interp(t, src, c[:, i]) for i in range(3)], 1)
        out.append(c)
    return tidy(np.concatenate(out, 1))
def tidy(A, qs=QS):
    """each turn the short way from the one before it, turns and directions of length one"""
    for k in qs:
        A[:, k:k + 4] = u(A[:, k:k + 4])
        for i in range(1, len(A)):
            if (A[i, k:k + 4] * A[i - 1, k:k + 4]).sum() < 0: A[i, k:k + 4] *= -1
    for k in US: A[:, k:k + 3] = u(A[:, k:k + 3])
    return A
# ---- the cuts: seconds from the blow, and the recording's own seconds; which way it goes at you (degrees); the man recorded
# holds his sword left hand first, so he is mirrored ----
CUTS = {
    'chop': (-24, ((-.62, 2.25), (-.27, 2.96), (0, 3.34), (.34, 3.78))), 'kesa': (-26, ((-.62, 8.28), (-.27, 8.92), (0, 9.23), (.34, 9.60))), 'gyaku': (-9, ((-.60, 6.25), (-.27, 6.92), (0, 7.30), (.34, 7.72))),
    'flatR': (-15, ((-.60, 12.30), (-.27, 12.97), (0, 13.36), (.30, 13.62))), 'flatL': (6, ((-.56, 13.56), (-.27, 14.08), (0, 14.47), (.32, 14.78)))}
def cut(q, y0, knots, c=.35, h=.45):
    a = int(max(0, knots[0][1] - .1) * q['fps']); b = int((knots[-1][1] + .1) * q['fps']); ix = q['ix']; feet = (q['P'][a:b, ix['LeftFoot']] + q['P'][a:b, ix['RightFoot']]) / 2; root = np.r_[feet.mean(0)[0], np.percentile(q['P'][:, [ix['LeftFoot'], ix['RightFoot']], 1], 10) - r['ftL'][1], feet.mean(0)[2]]; p = {**q, 'R': q['R'][a:b], 'P': gf(q['P'][a:b], 1.2, axis=0)}
    o = body(p, y0, root); blade(o, p, y0); ease(o, c, h); bent = grip(o); src = np.arange(a, b) / q['fps']; x = [k[0] for k in knots]; n0, n1 = int(np.floor(x[0] * FPS)), int(np.ceil(x[-1] * FPS)); tau = np.arange(n0, n1 + 1) / FPS; t = Pch(x, [k[1] for k in knots])(np.clip(tau, x[0], x[-1])); return tau, pack(o, t, src), bent
# ---- what the men with other weapons do ((다음 버전), WieldArt): a baseball swing, two thrusts with a knife (a boxer's straight right,
# lower), a grenade thrown overarm. Seconds from the blow (or from when it leaves the hand), and the recording's own ----
OTHERS = {'swing': ('124_07', -42, ((-.78, 2.26), (-.42, 2.50), (0, 2.90), (.40, 3.28)), .35, .45), 'stab1': ('143_23', -84, ((-.36, 5.40), (-.192, 5.56), (0, 5.79), (.10, 5.885), (.32, 6.08)), 0., 1.),
          'stab2': ('143_23', -84, ((-.36, 2.25), (-.192, 2.42), (0, 2.62), (.10, 2.72), (.32, 2.93)), 0., 1.), 'throw': ('141_11', -92, ((-.62, 3.84), (0, 4.42), (.50, 4.88)), .30, .5)}
# the bat's way through its swing (his own space: seconds, degrees to his left of straight ahead, up): it lies back over his right shoulder, comes round flat behind his hands, ends over the left one
BAT = np.array([(-.78, -160, 52), (-.42, -165, 46), (-.22, -152, 34), (-.13, -128, 14), (-.065, -78, 2), (-.03, -36, 0), (0, 2, 2), (.035, 46, 5), (.08, 92, 12), (.15, 140, 26), (.25, 166, 40), (.40, 172, 48)], float)
def other(k):
    nm, y, knots, c, h = OTHERS[k]; q = take(nm); y0 = np.radians(y); fps = q['fps']; a = int(max(0, knots[0][1] - .1) * fps); b = int((knots[-1][1] + .1) * fps); ix = q['ix']; feet = (q['P'][a:b, ix['LeftFoot']] + q['P'][a:b, ix['RightFoot']]) / 2; root = np.r_[feet.mean(0)[0], np.percentile(q['P'][:, [ix['LeftFoot'], ix['RightFoot']], 1], 10) - r['ftL'][1], feet.mean(0)[2]]
    o = body({**q, 'R': q['R'][a:b], 'P': gf(q['P'][a:b], 1.2, axis=0)}, y0, root); src = np.arange(a, b) / fps; x = [e[0] for e in knots]; on = Pch([e[1] for e in knots], x)(np.clip(src, knots[0][1], knots[-1][1])); o['d'] = np.tile(V3(0, 0, 1), (b - a, 1)); bent = {'R': [0], 'L': [0]}      # (on: each of its frames, in seconds from the blow)
    if k == 'swing':
        ya, up = (np.radians(Pch(BAT[:, 0], BAT[:, i])(on)) for i in (1, 2)); o['d'] = mv(T_(o['Gc']), np.stack([np.sin(ya) * np.cos(up), np.sin(up), np.cos(ya) * np.cos(up)], 1)); ease(o, c, h); bent = grip(o)
    else:
        ease(o, c, h, share=1.0); sh = (r['clavR'] - r['chest']) + mv(o['CR'], r['uaR'] - r['clavR']); G = o['Gc']; own = lambda v: mv(G, v); inn = lambda v: mv(T_(G), v)
        if k == 'throw':
            f = o['fR']; w = np.interp(on, (-.62, -.30, -.12, 0, .10, .5), (0, .2, .62, 1, 1, .8)); p0 = own(inn(V3(.25, .1, -1.)[None] * np.ones((b - a, 1)))); p = u(p0 * (1 - w)[:, None] + V3(.05, -.25, 1.) * w[:, None]); p = inn(p); p = u(p - f * (p * f).sum(1, keepdims=True)); cock = np.radians(np.interp(on, (-.62, -.32, -.10, 0, .10, .5), (-12, 10, 38, 6, -34, -14)))   # (his palm: to him, then the way he throws; his wrist bent back, then over)
            kn = f * np.cos(cock)[:, None] - p * np.sin(cock)[:, None]; pa = p * np.cos(cock)[:, None] + f * np.sin(cock)[:, None]; o['hR'] = axes(kn, pa) @ T_(axes(HAND['R'][0], HAND['R'][1]))
        else:      # (the fist lower, at the chest; the blade out of its thumb's side, on along the arm as far as a wrist goes)
            low = np.radians(np.interp(on, (-.36, -.192, 0, .1, .32), (4, 8, 17, 14, 4))); J = T_(G) @ rot('X', low) @ G
            o['wR'] = sh + mv(J, o['wR'] - sh); o['pR'] = u(mv(J, o['pR']) + inn(V3(-.5, -.25, 0)[None] * np.ones((b - a, 1)))); f = u(mv(J, o['fR'])); up = inn(np.tile(u(V3(.10, 1., -.15)), (b - a, 1))); t = u(up - f * (up * f).sum(1, keepdims=True)); an = np.radians(np.interp(on, (-.36, -.192, -.04, .1, .32), (58, 52, 36, 40, 58))); d = f * np.cos(an)[:, None] + t * np.sin(an)[:, None]
            o['hR'] = hold('R', d, f * np.sin(an)[:, None] - t * np.cos(an)[:, None])
        n = np.linalg.norm(o['wR'] - sh, axis=1, keepdims=True); o['wR'] = sh + (o['wR'] - sh) * np.minimum(1, .975 * ARM / n)
    n0, n1 = int(np.floor(x[0] * FPS)), int(np.ceil(x[-1] * FPS)); tau = np.arange(n0, n1 + 1) / FPS; t = Pch(x, [e[1] for e in knots])(np.clip(tau, x[0], x[-1])); return tau, pack(o, t, src), bent
# ---- running ----
def swap(A):
    """the same moments, his left and right changed over"""
    m = lambda k: A[:, k:k + 3] * [-1., 1, 1]; q = lambda k: A[:, k:k + 4] * [1., -1, -1, 1]; arm = lambda b: [q(b), m(b + WR), q(b + HQ), m(b + PO)]; foot = lambda b: [A[:, b:b + 6] * [-1., 1, 1, 1, -1, 1]]; return np.concatenate([m(0), q(GH), q(GC)] + arm(LA) + arm(RA) + (foot(45) + foot(39) if A.shape[1] > 39 else []), 1)
BALL, ANKLE, HEEL = .118, .090, .055
def feet_(o):
    """each foot as recorded, left first: the ankle's place, its heel up, which way it points, its toes bent back"""
    c = []
    for s in 'LR': f = o['ft' + s]; c += [o['ank' + s], np.stack([-np.arcsin(np.clip(f[:, 1, 2], -1, 1)), np.arctan2(-f[:, 2, 0], f[:, 0, 0]), np.arcsin(np.clip((T_(o['ft' + s]) @ o['toe' + s])[:, 1, 2], -1, 1))], 1)]
    return np.concatenate(c, 1)
def ground(D):
    """and as his own: rolled over the ball of the foot or the heel, down on the ground at its lowest"""
    for b in (39, 45): x, y, z, a, yaw, t = D[:, b:b + 6].T; y = y - np.percentile(y, 4) + ANKLE - .004; up = a > 0; high = ANKLE * np.cos(a) + np.where(up, BALL * np.sin(a), -HEEL * np.sin(a)); ah = np.where(up, BALL - BALL * np.cos(a), HEEL * np.cos(a) - HEEL) + ANKLE * np.sin(a); D[:, b:b + 6] = np.stack([x - np.sin(yaw) * ah, z - np.cos(yaw) * ah, np.maximum(y - high, 0), a, yaw, t], 1)
    return D
def run(name, t0, step, a, b, n=32, har=6):
    """one round of a run (two steps), as he goes on the spot: made even by taking each step also as the other leg's; phase 0: his left foot comes down"""
    q = take(name); ix, P, fps = q['ix'], q['P'], q['fps']; i0, i1 = int(a * fps), int(b * fps); t = np.arange(i0, i1) / fps; hip = P[i0:i1, 0]; m = (t > t0) & (t < t0 + 2 * step - .1); k = np.polyfit(t[m], hip[m], 1); y0 = np.arctan2(k[0][0], k[0][2]); sp = np.hypot(k[0][0], k[0][2]); root = t[:, None] * k[0] + k[1]; root[:, 1] = min(np.percentile(P[:, ix[j], 1], 4) for j in ('LeftToeBase', 'RightToeBase')) - .012; o = body({**q, 'R': q['R'][i0:i1], 'P': P[i0:i1]}, y0, root); A = np.c_[pack(o), feet_(o)]; ph = (t - t0) / (2 * step); X = np.concatenate([A, swap(A)]); at = ph; ph = np.r_[ph, ph + .5]; qq = QS
    for c in qq: X[:, c:c + 4] *= np.where((X[:, c:c + 4] * X[len(X) // 4, c:c + 4]).sum(1, keepdims=True) < 0, -1, 1)
    mid = at.mean(); w = np.exp(-((np.r_[at, at] - mid) / (np.ptp(at) * .46)) ** 6); F = lambda x: np.concatenate([[np.ones_like(x)]] + [[np.cos(2 * np.pi * h * x), np.sin(2 * np.pi * h * x)] for h in range(1, har + 1)]).T; reg = np.diag(np.r_[0, np.repeat(np.arange(1, har + 1) ** 4 * 2e-6, 2)]); C = np.linalg.solve(F(ph).T @ (F(ph) * w[:, None]) + reg * w.sum(), F(ph).T @ (X * w[:, None])); err = np.sqrt(((F(ph) @ C - X) ** 2 * w[:, None]).sum(0) / w.sum())
    fine = np.linspace(0, 1, 400, endpoint=False); Y = ground(F(fine) @ C); low = Y[:, 41] < .010; dn = np.flatnonzero(low & ~np.roll(low, 1) & (Y[:, 40] > 0))[0]; off = [i for i in range(1, 400) if not low[(dn + i) % 400]][0] / 400; D = ground(F((np.arange(n) / n + fine[dn]) % 1) @ C)
    for c in qq: D[:, c:c + 4] = u(D[:, c:c + 4])
    for c in US: D[:, c:c + 3] = u(D[:, c:c + 3])
    print('run %s: %.2f m/s, a round of %.2f s and %.2f m; the left foot down at %.3f for %.2f of it; misses %.1f mm (hips) %.1f (ankles) %.1f (wrists)' % (name, sp, 2 * step, sp * 2 * step, fine[dn], off, err[:3].max() * 1e3, err[39:42].max() * 1e3, err[15:18].max() * 1e3)); print('   lift', *('%d' % (v * 100) for v in D[:, 41]), '| ahead', *('%d' % (v * 100) for v in D[:, 40]), '| heel', *('%d' % np.degrees(v) for v in D[:, 42])); return np.r_[D, D[:1]], sp * 2 * step, off      # (its first moment again at its end)
# ---- the stances, by hand: where the hips are, how they and the chest are turned (degrees: forward, to his left, to his side); a hand: the hilt's middle and the blade's way (his own space, the chest as it is made), the knuckles', the elbow's ----
eu = lambda x, y, z: Q.from_euler('YXZ', [y, x, z], degrees=True)
def stance(hip, gh, gc, R, L=None):
    out = [V3(*hip), eu(*gh).as_quat(), eu(*gc).as_quat()]
    for s, a in (('R', R), ('L', L)):
        cl = Q.from_euler('YZ', a.get('cl', (0, 0)), degrees=True).as_quat() if a else V3(0, 0, 0, 1)
        if a is None: c, d = R['c'], u(V3(*R['d'])); a = dict(c=c + d * LOW, d=d, k=(-.45, .1, 1), e=(.6, -.8, -.1)); cl = Q.from_euler('YZ', (-14, 2), degrees=True).as_quat()
        if 'd' in a: h = hold(s, V3(*a['d']), V3(*a['k'])); w = V3(*a['c']) - h @ (HAND[s][2] - r['hand' + s]) - r['chest']
        else: h = axes(a['k'], a['p']) @ T_(axes(HAND[s][0], HAND[s][1])); w = V3(*a['w']) - r['chest']
        out += [cl, w, Q.from_matrix(h).as_quat(), u(V3(*a['e']))]
    return np.concatenate(out)[None]
def both(hip, gh, gc, R):
    m = lambda v: tuple(V3(*v) * [-1, 1, 1]); return stance(hip, gh, gc, R, {k: ((-v[0], -v[1]) if k == 'cl' else m(v)) for k, v in R.items()})
STANCES = {   # (idle: as film B ends, the blade upright by his right side; as film A ends, both held low. guard: as B begins, as A begins)
    'idle1': stance((0, .925, -.01), (0, 0, 0), (1, 4, 0), dict(c=(-.335, 1.0, .20), d=(-.05, .99, .10), k=(.15, -.05, 1), e=(-.45, -.2, -1)), dict(w=(.315, .925, .075), k=(-.05, -.97, .2), p=(-.96, .02, -.25), e=(.45, 0, -1))),
    'guard1': stance((0, .893, -.01), (0, 8, 0), (4, 14, 0), dict(c=(-.10, 1.085, .335), d=(-.30, .93, .20), k=(.42, .1, 1), e=(-.75, -.6, -.35), cl=(8, 0))),
    'run1': stance((0, .9, 0), (0, 0, 0), (0, 0, 0), dict(c=(-.17, 1.19, .27), d=(-.33, .88, -.34), k=(.35, .25, 1), e=(-.85, -.5, -.3), cl=(6, 0))),
    'idle2': both((0, .925, -.01), (0, 0, 0), (1, 0, 0), dict(c=(-.37, .935, .17), d=(-.26, -.62, .74), k=(-.1, -.75, .55), e=(-.55, .05, -1))),
    'guard2': both((0, .885, -.01), (0, 0, 0), (4, 0, 0), dict(c=(-.47, 1.15, .235), d=(-.06, .985, .13), k=(-.25, .1, 1), e=(-.6, -.75, -.5))),
    'run2': both((0, .9, 0), (0, 0, 0), (0, 0, 0), dict(c=(-.43, 1.09, .06), d=(-.50, .42, -.70), k=(-.35, .25, .8), e=(-.6, -.15, -1)))}
def main():
    q = take('02_07', True); T, D = {}, []; n = 0
    def add(k, A, *more): nonlocal n; T[k] = [n, len(A), *more]; D.append(A.ravel()); n += A.size
    for k in [*CUTS, *OTHERS]:
        tau, A, bent = cut(q, np.radians(CUTS[k][0]), CUTS[k][1]) if k in CUTS else other(k); add(k, A, round(float(tau[0]), 4)); G = Q.from_quat(A[:, GC:GC + 4]).as_matrix(); i = int(round(-tau[0] * FPS)); up = np.degrees(np.arccos(G[:, 1, 1])); at = lambda v: '%4.0f %4.0f %4.0f %4.0f' % tuple(v[[0, int(i - .27 * FPS), i, len(A) - 1]]); R, L = reach(A)
        print('%-6s %d frames from %.2f s | wrists bent %s %s | chest turned %s, leaning %s | hips %s | arms %.2f %.2f' % (k, len(A), tau[0], *(np.round(np.percentile(bent[s], [50, 95])) for s in 'RL'), at(np.degrees(turn_of(G))), at(up), at(np.degrees(turn_of(Q.from_quat(A[:, GH:GH + 4]).as_matrix()))), R.max(), L.max()))
    for k, A in STANCES.items(): add(k, A); print('%-6s arms %.2f %.2f' % (k, *(x[0] for x in reach(A))))
    for k, a in {'run': ('78_06', .27, .31, .20, .86), 'jog': ('35_17', .26, .38, .10, 1.32)}.items(): A, st, off = run(*a); add(k, A, round(float(st), 4), round(float(off), 3))
    np.concatenate(D).astype('<f4').tofile(WD + 'moves.bin'); json.dump(T, open(WD + 'moves.json', 'w')); print(T, n)
if __name__ == '__main__': main()
