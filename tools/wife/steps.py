"""Her steps. As she turns, one leg hides the other, and mocap.py lays the left leg on the outline of the right one; and a foot that is in the air is told from one that slides along the ground only by its shadow.
   So when each heel and each ball stands on the ground, how high a foot is lifted and where a hidden shoe is seen was read off the films by eye, frame by frame (STANDS, UP, SEEN; where it stands and how it swings behind the other leg, soles.py has read off its outline), and hips and all above them left as
   they are, both legs are laid anew: on the finder's ankles, heels and tips of every frame taken by itself (mpvid.py's smooth ones come late), on the ends of the trouser legs and on the suit's outline.
   -> w/mo_<film>.pkl, its legs changed (the fit as it was: mo_<film>_fit.pkl; when mocap.py was run anew, move that one away first).
   steps.py drawn v3 v1 : the takes as the game poses them now, to be drawn next;   steps.py habit v3 v1 : what the finder makes of those pictures, then the fit (build.sh steps);   steps.py v3 v1 : the fit alone"""
import warnings; warnings.filterwarnings('ignore')
import sys, os, pickle, time, numpy as np, torch
from place import *
import mocap as M
L, R = 0, 1
STANDS = {   # (film -> (foot, 'h' heel or 'b' ball) -> first and last frame it stands on the ground without going on; where, soles.py has read)
    'v3': {(L, 'h'): [(0, 36), (49, 60), (65, 76), (81, 86), (117, 130), (137, 154), (161, 174), (181, 188), (201, 216), (220, 239)], (L, 'b'): [(0, 38), (48, 61), (66, 76), (81, 111), (117, 129), (137, 156), (159, 176), (179, 190), (198, 216), (220, 239)],
           (R, 'h'): [(0, 20), (34, 51), (58, 65), (75, 117), (130, 136), (140, 143), (151, 164), (171, 202), (214, 223)], (R, 'b'): [(0, 22), (33, 52), (58, 67), (74, 118), (130, 136), (140, 143), (149, 166), (170, 204), (212, 239)]},
    'v1': {(L, 'h'): [(0, 83), (88, 95), (98, 102), (114, 136), (143, 168), (179, 200), (210, 239)], (L, 'b'): [(0, 84), (87, 95), (98, 102), (114, 137), (142, 170), (177, 202), (207, 239)],
           (R, 'h'): [(0, 40), (49, 69), (80, 91), (99, 118), (132, 146), (168, 176), (180, 182), (196, 214)], (R, 'b'): [(0, 73), (78, 94), (99, 121), (132, 146), (158, 176), (180, 184), (194, 239)]}}
TURNS = {'v3': [(L, 'h', 76, 81), (R, 'b', 136, 140)], 'v1': [(L, 'b', 102, 114)]}   # (.. where a foot turns on its heel or ball: on the ground, but it may slip)
UP = {   # (.. how high over the ground the lowest place of a shoe is in between, mm: its shadow lies so far under it)
    'v3': [(R, 23, 12), (R, 24, 38), (R, 26, 55), (R, 28, 45), (R, 30, 20), (R, 32, 3), (L, 39, 12), (L, 40, 32), (L, 42, 46), (L, 44, 40), (L, 46, 14), (L, 47, 5), (R, 53, 2), (R, 55, 4), (R, 57, 3), (L, 62, 6), (L, 63, 10), (L, 64, 6), (R, 68, 8), (R, 69, 24), (R, 70, 27), (R, 71, 18), (R, 72, 10), (R, 73, 4), (L, 113, 6), (L, 115, 6), (R, 119, 1), (R, 120, 2), (R, 121, 4), (R, 122, 8), (R, 124, 10), (R, 126, 10), (R, 127, 6), (R, 128, 3), (R, 129, 1), (L, 131, 2), (L, 132, 3), (L, 134, 5), (L, 135, 4), (L, 136, 2), (R, 144, 6), (R, 146, 10), (R, 148, 3), (L, 157, 3), (R, 167, 8), (R, 168, 9), (R, 169, 3), (L, 177, 6), (L, 178, 6), (L, 191, 8), (L, 192, 20), (L, 194, 36), (L, 196, 28), (L, 197, 12), (R, 205, 5), (R, 206, 14), (R, 208, 24), (R, 210, 16), (R, 211, 6), (L, 218, 2), (R, 225, 2)],
    'v1': [(R, 74, 5), (R, 76, 8), (R, 77, 4), (L, 85, 2), (R, 95, 6), (R, 97, 5), (L, 96, 8), (L, 97, 4), (R, 122, 8), (R, 124, 18), (R, 126, 24), (R, 128, 20), (R, 130, 8), (L, 138, 8), (L, 139, 20), (L, 140, 24), (L, 141, 12), (R, 148, 4), (R, 150, 14), (R, 152, 22), (R, 154, 12), (R, 156, 5), (R, 157, 2), (L, 171, 12), (L, 172, 26), (L, 173, 32), (L, 174, 30), (L, 175, 18), (L, 176, 6), (R, 178, 2), (R, 185, 6), (R, 186, 26), (R, 187, 46), (R, 189, 60), (R, 191, 44), (R, 192, 22), (R, 193, 7), (L, 203, 8), (L, 205, 18), (L, 206, 12)]}
SINK = {'v3': [(L, 86, 0), (L, 89, 6), (L, 92, 10), (L, 96, 8), (L, 100, 4), (L, 111, 4), (R, 223, 0), (R, 225, 12), (R, 227, 16), (R, 239, 16)], 'v1': [(R, 158, 36), (R, 159, 30), (R, 160, 22), (R, 162, 15), (R, 164, 10), (R, 166, 4), (R, 168, 0)]}   # (.. how high a heel is that comes down slowly behind a ball that stands already, mm)
SEEN = {   # (.. where a shoe or the end of a trouser leg is seen that the finder does not find behind the other: 'h' the heel's end on the sole, 't' the tip's, 'e' the middle of the trouser leg's end; dots)
    'v3': [(L, 'h', 65, 284, 1214), (L, 'h', 66, 284, 1216), (L, 'h', 68, 283, 1216), (L, 'h', 70, 284, 1217), (L, 't', 60, 441, 1196), (L, 't', 61, 454, 1191), (L, 't', 62, 439, 1185), (L, 'e', 64, 308, 1106), (L, 'e', 65, 307, 1111),
           (R, 'e', 118, 425, 1112), (R, 'e', 119, 420, 1103), (R, 'e', 120, 415, 1088), (R, 'e', 121, 409, 1072), (R, 'e', 122, 402, 1064), (R, 'e', 123, 394, 1059), (R, 'e', 124, 383, 1064), (R, 'e', 126, 348, 1088), (R, 'e', 127, 346, 1092), (R, 'e', 128, 350, 1095), (R, 'e', 130, 353, 1096), (R, 'e', 132, 350, 1097)],
    'v1': [(L, 't', 86, 454, 1228), (L, 't', 90, 463, 1217), (L, 't', 94, 460, 1220), (L, 'e', 86, 377, 1125), (L, 'e', 90, 364, 1127), (L, 'e', 98, 344, 1135), (L, 'e', 101, 340, 1130), (L, 'e', 104, 341, 1127), (L, 'e', 107, 340, 1115), (L, 'e', 110, 339, 1121), (L, 'e', 113, 328, 1135), (L, 'e', 120, 319, 1142), (L, 'h', 98, 303, 1218), (L, 'h', 101, 300, 1219), (L, 'h', 104, 299, 1212), (L, 'h', 107, 296, 1191), (L, 'h', 110, 297, 1194), (L, 'h', 113, 290, 1221), (L, 'h', 120, 287, 1229)]}
D = torch.float32; T_ = M.T_; RR = M.REST; FT, TOE, SH, TH = M.FT, M.TOE, M.SH, M.TH
JOINT = RR[TOE[0]]; FRONT = np.array([.1480, .0083, .2085]); BACK = np.array([.1710, .0010, -.0255]); EDGE = JOINT[1] - .0040; R_ = float(np.hypot(FRONT[2] - JOINT[2], EDGE)); DEL = float(np.arctan2(EDGE, FRONT[2] - JOINT[2]))   # (where her toes bend; the front end of the sole and its back end; how far the front end lies from the bend, and how much lower, the sole's roundness reckoned in: WifeMoves.bent)
def toes(Rf, A, s):
    """the toes' turn and the place they bend at, as WifeMoves has them: straight in the air, bent as much as the ground asks for (Rf, A: the foot's turn, the ankle)"""
    J = A + torch.einsum('fab,b->fa', Rf, T_(M.mir(JOINT, s) - RR[FT[s]])); pitch = torch.asin(torch.clamp(-Rf[:, 1, 2], -.999, .999)); top = torch.asin(torch.clamp(J[:, 1] / R_, .01, .999)) - DEL; b = torch.clamp(pitch - torch.clamp(top, min=0), min=0); z = 0 * b; return Rf @ M.rot(torch.stack([-b, z, z], 1)), J
def places(G, P, s):
    """places of one shoe: the ankle, the finder's heel and tip, the sole's back and front end, the heel's round and the bend's own place, both sides of the ball"""
    Rf, A = G[FT[s]], P[FT[s]]; Rt, J = toes(Rf, A, s); f = lambda v: A + torch.einsum('fab,b->fa', Rf, T_(M.mir(np.asarray(v), s) - RR[FT[s]])); t = lambda v: J + torch.einsum('fab,b->fa', Rt, T_(M.mir(np.asarray(v) - JOINT, s))); return dict(ankle=A, heel=f(M.HEEL + [0, .030, .004]), tip=t(M.TIP), back=f(BACK), front=t(FRONT), round=f(M.HEEL + [0, .010, 0]), bend=J, one=t(JOINT + [.034, -JOINT[1], 0]), two=t(JOINT - [.034, JOINT[1], 0]))
BY = ('ankle', 'heel', 'tip')
def basis(psi, pit): c, s = np.cos(psi), np.sin(psi); return np.stack([np.ones_like(psi), c, s, np.cos(2 * psi), np.sin(2 * psi), pit, pit * c, pit * s], -1)
def turned(R, s):
    """how a shoe is turned to the lens and how far its tip is up (the right one as in a mirror)"""
    d = np.einsum('fab,b->fa', R, M.mir(M.TIP - M.HEEL, s) * [0, 1, 1]); d = d / np.linalg.norm(d, axis=1, keepdims=True); return np.arctan2((1 if s == 0 else -1) * d[:, 0], d[:, 2]), np.arcsin(np.clip(d[:, 1], -1, 1)) - np.arcsin(.022 / .194)
def lens(P, cam, w_=720, h_=1280): fo, pi_, y_, zc = (float(a) for a in cam); c, s = np.cos(pi_), np.sin(pi_); q = P - T_([0, y_, zc]); y, z = c * q[..., 1] - s * q[..., 2], -(s * q[..., 1] + c * q[..., 2]); fo = np.exp(fo); return torch.stack([w_ / 2 + fo * q[..., 0] / z, h_ / 2 - fo * y / z], -1), fo / z
def robust(B, E, w, k=5., ridge=2.):
    x = np.zeros((B.shape[1], E.shape[1]))
    for _ in range(15): u = w / (1 + (np.linalg.norm(E - B @ x, axis=1) / k) ** 2); x = np.linalg.solve(B.T @ (B * u[:, None]) + np.eye(B.shape[1]) * ridge, B.T @ (E * u[:, None]))
    return x
def drawn(v):
    """every frame of a take as the game poses her now, whose pictures are drawn next (still.py game) -> w/drawn_<film>.npz: bones' turns and places (metres), how all of her was moved, the lens"""
    import posed as PD; D = {}; z = np.load(W + 'take_%s.npz' % v); F = len(z['root'])
    for i in range(0, F, 80): D.update(PD.dump(','.join('%s:%d' % (v, k) for k in range(i, min(i + 80, F))), W + 'drawn_%s.json' % v))
    np.savez(W + 'drawn_%s.npz' % v, G=np.stack([D['%s:%d' % (v, i)]['G'] for i in range(F)]), P=np.stack([D['%s:%d' % (v, i)]['P'] for i in range(F)]) / 25.5, O=z['O'], cam=z['cam']); print(v, F, 'frames posed by the game')
def habit(films=('v3', 'v1')):
    """where the finder puts ankle, heel and tip of her own shoes, in pictures of the game, against where they are (dots), by how the shoe is turned: the same is taken off what it says in the films. Needs w/stillg_<film>.npz (still.py on the game's pictures) and w/drawn_<film>.npz (the takes those were drawn with)"""
    B, E, W_ = [], {k: [] for k in BY}, {k: [] for k in BY}
    for v in films:
        g, q = np.load(W + 'drawn_%s.npz' % v), np.load(W + 'stillg_%s.npz' % v); O_ = g['O'] * [1, 0, 1]; cam = g['cam']
        for s in (0, 1):
            m = 1 if s == 0 else -1; G, P = g['G'], g['P'] - O_[:, None]; at = lambda b, v_: P[:, b] + np.einsum('fab,b->fa', G[:, b], M.mir(np.asarray(v_), s) - RR[b]); X = dict(ankle=P[:, FT[s]], heel=at(FT[s], M.HEEL + [0, .030, .004]), tip=at(TOE[s], M.TIP)); B.append(basis(*turned(G[:, FT[s]], s)))
            for j, k in zip((27, 29, 31), BY): a, b = q['whole'][:, j + s], q['flip'][:, j + s]; e = (a[:, :2] + b[:, :2]) / 2 - lens(T_(X[k]), cam)[0].numpy(); E[k].append(e * [m, 1]); W_[k].append((np.linalg.norm(a[:, :2] - b[:, :2], axis=1) < 16) & (np.linalg.norm(e, axis=1) < 45))
    B = np.concatenate(B); o = {}
    for k in BY: e, w = np.concatenate(E[k]), np.concatenate(W_[k]).astype(float); o[k] = robust(B, e, w); r = np.abs((e - B @ o[k])[w > 0]); print('the finder on our own', k, 'used %d of %d' % (w.sum(), len(w)), 'off by dots, middle', np.median(e[w > 0], 0).round(1).tolist(), 'and after: half, nine tenths', np.percentile(r, [50, 90], axis=0).round(1).tolist())
    np.savez(W + 'habit.npz', **o)
def told(v, psi, pit):
    """ankle, heel and tip of both shoes in the film (F, 2, 3, 2), and how sure (F, 2, 3), for shoes turned so (F, 2)"""
    q = np.load(W + 'still_%s.npz' % v); S = np.load(W + 'habit.npz'); F = len(psi); o, w = np.zeros((F, 2, 3, 2)), np.zeros((F, 2, 3))
    for s in (0, 1):
        for n, (j, k) in enumerate(zip((27, 29, 31), BY)): a, b = q['whole'][:, j + s], q['flip'][:, j + s]; d = np.linalg.norm(a[:, :2] - b[:, :2], axis=1); o[:, s, n] = (a[:, :2] + b[:, :2]) / 2 - basis(psi[:, s], np.clip(pit[:, s], -.6, .4)) @ S[k] * [1 if s == 0 else -1, 1]; w[:, s, n] = 1 / (1 + (d / 9) ** 2) * np.clip((np.minimum(a[:, 3], b[:, 3]) - .25) / .4, .1, 1) * (d < 40)
    return o, w
def spans(rs, F): o = np.zeros(F); [o.__setitem__(slice(a, b + 1), 1.) for a, b in rs]; return o
def heights(v, F):
    """how high the lowest place of each foot is while neither its heel nor its ball stands (metres; F, 2), and which frames those are"""
    from scipy.interpolate import PchipInterpolator; h, on = np.zeros((F, 2)), np.zeros((F, 2))
    for s in (0, 1):
        st = np.max([spans(STANDS[v][s, k], F) for k in 'hb'] + [spans([q[2:]], F) for q in TURNS[v] if q[0] == s], 0); on[:, s] = 1 - st; k = {i: 0. for i in np.flatnonzero(st)}; k.update({i: mm * 1e-3 for s_, i, mm in UP[v] if s_ == s and st[i] == 0}); x = sorted(k); h[:, s] = PchipInterpolator(x, [k[i] for i in x])(np.arange(F))
    return h, on
def flat(yaw, p, s):
    """a shoe that lies flat on the ground: its turn and its ankle's place, for its heel standing at p (x, z)"""
    c, n = np.cos(yaw), np.sin(yaw); Rf = np.array([[c, 0, n], [0, 1, 0], [-n, 0, c]]); a = Rf @ (M.mir(M.HEEL, s) - RR[FT[s]]); return Rf, np.array([p[0] - a[0], RR[FT[s]][1], p[1] - a[2]])
def stood(v):
    """where the shoes stand by their outlines (soles.py): (foot, 'h' or 'b') -> the runs of STANDS with each one's place on the ground in the world (x, z; None where no outline was read); foot -> its yaw where it is known (F, nan elsewhere)"""
    q = np.load(W + 'soles_%s.npz' % v); F = len(q['O']); o, yaw = {}, {s: np.full(F, np.nan) for s in (0, 1)}; r0 = M.HEEL - JOINT
    for s in (0, 1):
        for k, p in (('h', M.HEEL + [0, .010, 0]), ('b', JOINT)):
            rows = o[s, k] = []
            for a, b in STANDS[v][s, k]:
                at = []
                for s_, f, y, x, z, pit, f0, f1 in q['stand']:
                    if s_ != s or not a <= f <= b or (k == 'h' and pit > 0): continue
                    if pit > 0: yaw[s][int(f0):int(f1) + 1] = y
                    c, n, cp, sp = np.cos(y), np.sin(y), np.cos(pit), np.sin(pit); at.append((np.array([[c, 0, n], [0, 1, 0], [-n, 0, c]]) @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]) @ (M.mir(p, s) - RR[FT[s]]))[[0, 2]] + [x, z])
                rows.append((a, b, np.mean(at, 0) if at else None))
        for a, b, p in o[s, 'h']:
            for c, d, p2 in o[s, 'b']:
                i, j = max(a, c), min(b, d)
                if p is not None and p2 is not None and j >= i: u, r = p2 - p, -M.mir(r0, s); yaw[s][i:j + 1] = np.arctan2(u[0], u[1]) - np.arctan2(r[0], r[2])
        up = [q_[1] for q_ in SINK[v] if q_[0] == s]
        for c, d in STANDS[v][s, 'b']:   # (a heel that comes down or goes up behind a ball that stays: the shoe points where it points when all of it stands)
            r = [q_[2] for q_ in q['stand'] if q_[0] == s and c <= q_[1] <= d]; i = [f for f in range(c, d + 1) if up and min(up) <= f <= max(up) and yaw[s][f] != yaw[s][f]]
            if len(r) == 1: yaw[s][i] = r[0]
    return o, yaw
def swung(v):
    """the shoes in the air whose outline was read (soles.py's SWUNG): (foot, frame) -> turn, and the ankle's place in the world"""
    o = {}
    for s, f, y, *a, pit in np.load(W + 'soles_%s.npz' % v)['swung']: c, n, cp, sp = np.cos(y), np.sin(y), np.cos(pit), np.sin(pit); o[int(s), int(f)] = np.array([[c, 0, n], [0, 1, 0], [-n, 0, c]]) @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]), np.array(a)
    return o
HEMS = np.array([-2.2, 8.3])   # (where hems.py finds the end of our own trouser legs in the game against the middle of it: dots; the left one's)
def fit(v, rounds=8, say=True):
    p_ = W + 'mo_%s_fit.pkl' % v
    if not os.path.exists(p_): import shutil; shutil.copy(W + 'mo_%s.pkl' % v, p_)
    m = pickle.load(open(p_, 'rb')); F = len(m['p']['yaw']); cam = m['cam'].astype(float); p = {k: T_(a).clone() for k, a in m['p'].items()}; O_ = np.load(W + 'soles_%s.npz' % v)['O']; hz = np.load(W + 'hems_%s.npz' % v); t0 = time.time(); fr = np.arange(F)
    on = {(s, k): spans(STANDS[v][s, k], F) for s in (0, 1) for k in 'hb'}; both = {s: on[s, 'h'] * on[s, 'b'] for s in (0, 1)}; hi, air = heights(v, F); mean = {}
    for q in on: A_ = np.zeros((F, F)); [A_.__setitem__((slice(a, b + 1), slice(a, b + 1)), 1 / (b - a + 1)) for a, b in STANDS[v][q]]; mean[q] = T_(A_)
    with torch.no_grad(): G, P, _ = M.chain(p)
    # what the film says, less where the shoes that stand flat are by their outlines: the part of it that goes with how a shoe is turned is no motion but the film's own lens and longer legs
    from scipy.spatial.transform import Rotation as Ro; mi = np.array([[1, 1], [-1, 1]])[None, :, None]; at, yaws = stood(v); swing = swung(v); good = np.zeros((F, 2)); Gs, Ps = dict(G), dict(P)
    for s in (0, 1):
        g_, a_ = G[FT[s]].numpy().astype(float), P[FT[s]].numpy().astype(float)
        for a, b, p_ in at[s, 'h']:
            for i in range(a, b + 1):
                if p_ is not None and both[s][i] and yaws[s][i] == yaws[s][i]: g_[i], a_[i] = flat(yaws[s][i], p_, s); a_[i] -= O_[i]; good[i, s] = 1
        Gs[FT[s]], Ps[FT[s]] = T_(g_), T_(a_)
    def heard(psi, pit): x, w_ = told(v, psi, pit); [w_.__setitem__((f, s), w_[f, s] * .1) for s, f in swing]; return x, w_   # (where a shoe's outline was read in the air the finder hardly counts)
    turn = lambda G: tuple(np.stack(a, 1) for a in zip(*[turned(G[FT[s]].detach().numpy().astype(float), s) for s in (0, 1)])); psi, pit = turn(Gs); X, w = heard(psi, pit); B = lambda a: np.stack([np.ones_like(a), np.cos(a), np.sin(a)], -1); off = np.zeros((3, 3, 2)); pl = [places(Gs, Ps, s) for s in (0, 1)]; R0 = np.stack([np.stack([lens(pl[s][k], cam)[0].numpy() for k in BY], 1) for s in (0, 1)], 1)
    for n in range(3): E = ((X - R0) * mi)[:, :, n].reshape(-1, 2); off[n] = robust(B(psi).reshape(-1, 3), E, (w[:, :, n] * good).reshape(-1)); r = np.abs((E - B(psi).reshape(-1, 3) @ off[n]))[(w[:, :, n] * good).reshape(-1) > .4]; print(v, BY[n], 'the film less the shoes by their outlines: front %s, side %s, back %s; left over: half, nine tenths' % tuple(np.round(b @ off[n], 1).tolist() for b in ([1, 1, 0], [1, 0, 1], [1, -1, 0])), np.percentile(r, [50, 90], axis=0).round(1).tolist())
    ends = lambda G, P: torch.stack([P[FT[s]] + torch.einsum('fab,b->fa', G[SH[s]], T_(M.mir(M.HEM, s) - RR[FT[s]])) for s in (0, 1)], 1); c = hz['c'] - HEMS * mi[:, :, 0]; gap = np.nan_to_num(np.abs(hz['c'][:, 0, 0] - hz['c'][:, 1, 0]), nan=0.); hw = hz['ok'] * np.clip((gap - 34) / 16, 0, 1)[:, None]; e = c - lens(ends(G, Ps), cam)[0].numpy(); up = float(np.nanmedian(e[..., 1][(hw > .5) & (good > 0)])); print(v, 'the ends of her trouser legs lie lower in the film by dots', round(up, 1), 'and to the outside', round(float(np.nanmedian((e * mi[:, :, 0])[..., 0][(hw > .5) & (good > 0)])), 1)); c[..., 1] -= up; seen = [q for q in SEEN[v]]
    for s, k, i, x, y in seen:
        if k == 'e': c[i, s] = np.array([x, y - up]) - HEMS * [1 if s == 0 else -1, 1]; hw[i, s] = 1.
        else: hw[i, s] *= .3
    c, hw = T_(np.nan_to_num(c)), T_(hw); seen = [q for q in seen if q[1] != 'e']; own = {k: p[k].numpy().copy() for k in ('th', 'kn', 'ft')}
    a, b = 56, 78; t_ = np.clip((fr - a) / (b - a), 0, 1)
    if v == 'v3':   # (there the first fit has one leg for the other: begun anew, straight from before to after)
        for k in ('th', 'kn', 'ft'): x = own[k]; sh = (F,) + (1,) * (x.ndim - 1); tt = t_.reshape(sh); inside = ((fr > a) & (fr < b)).reshape(sh); p[k] = T_(np.where(inside, x[a] * (1 - tt) + x[b] * tt, x))
    q = {k: p[k].clone().requires_grad_() for k in ('th', 'kn', 'ft')}; knots = np.arange(-4, F + 5, 4); bell = np.exp(-((fr[:, None] - knots[None]) / 3.6) ** 2); bell = T_(bell / bell.sum(1, keepdims=True)); q['low'] = torch.full((len(knots),), -.6).requires_grad_(); hub = lambda e, d_: torch.where(e < d_, e * e / (2 * d_), e - d_ / 2) * 2; O3 = T_(O_); hiT, airT = T_(hi), T_(air); lie = {(s, k): np.maximum(on[s, k], spans([q_[2:] for q_ in TURNS[v] if q_[:2] == (s, k)], F)) for s, k in on}; know = {}
    for u in on: a = np.zeros((F, 3)); [a.__setitem__(slice(i, j + 1), [*p_, 1.]) for i, j, p_ in at[u] if p_ is not None]; know[u] = T_(a)   # (place on the ground in the world, and whether it is known)
    yw = {s: (T_(np.nan_to_num(yaws[s])), T_(yaws[s] == yaws[s])) for s in (0, 1)}
    # the round places of both legs that must not go into one another
    BALLS = [(0, RR[FT[0]] * 0 + a, r) for a, r in (((.1710, .040, .002), .036), ((.1660, .045, .050), .040), ((.1590, .042, .110), .045), ((.1480, .036, .170), .036))] + [(1, RR[FT[0]] + (RR[SH[0]] - RR[FT[0]]) * u_, r) for u_, r in ((.10, .036), (.30, .040), (.52, .052), (.76, .058), (1., .058))] + [(2, RR[SH[0]] + (RR[TH[0]] - RR[SH[0]]) * u_, r) for u_, r in ((.25, .066), (.5, .074))]; rad = T_([b_[2] for b_ in BALLS])
    def round_(G, P, s): return torch.stack([P[(FT, SH, TH)[k][s]] + torch.einsum('fab,b->fa', G[(FT, SH, TH)[k][s]], T_(M.mir(np.asarray(a_), s) - RR[(FT, SH, TH)[k][s]])) for k, a_, _ in BALLS], 1)
    sink = {s: (lambda x: {i: float(np.interp(i, x[:, 0], x[:, 1])) * 1e-3 for i in range(int(x[0, 0]), int(x[-1, 0]) + 1)})(np.array([q_[1:] for q_ in SINK[v] if q_[0] == s], float)) for s in {q_[0] for q_ in SINK[v]}}
    ft_ = lambda n: T_(B(psi) @ off[n]) * T_(mi[:, :, 0])
    def loss(C=None, hard=1.):
        lo_ = torch.nn.functional.softplus(bell @ q['low'] * 3) / 300; zz = 0 * lo_; G, P, L = M.chain({**p, **q, 'pos': p['pos'] - torch.stack([zz, lo_, zz], 1)}); o = {}; o['low'] = ((lo_ / .010) ** 2).mean() + (torch.clamp(-1. - q['low'], min=0) ** 2).mean(); pl = [places(G, P, s) for s in (0, 1)]; e2 = 0.
        for n, (k, sg, wt) in enumerate((('ankle', .009, 1.), ('heel', .014, .6), ('tip', .012, .8))):
            xy, k_ = lens(torch.stack([pl[s][k] for s in (0, 1)], 1), cam); e = torch.linalg.norm(xy + ft_(n) - T_(X[:, :, n]) + 1e-6, dim=-1) / k_; e2 = e2 + (hub(e / sg, 2.5) * T_(w[:, :, n])).sum(1).mean() * wt
        o['2d'] = e2; xy, k_ = lens(ends(G, P), cam); o['hem'] = ((hub(((xy - c)[..., 0]).abs() / k_ / .005, 2.) + hub(((xy - c)[..., 1]).abs() / k_ / .006, 2.)) * hw).sum(1).mean()
        if seen:
            s_e = 0.
            for s, k, i, x, y in seen: xy, k_ = lens(pl[s]['back' if k == 'h' else 'front'][i], cam); s_e = s_e + hub(torch.linalg.norm(xy - T_([x, y]) + 1e-6) / k_ / .008, 2.5)
            o['seen'] = s_e / F * 3
        if swing: o['swung'] = sum(hub(torch.linalg.norm(P[FT[s]][f] + O3[f] - T_(a) + 1e-6) / .006, 2.5) + hub(torch.linalg.norm(G[FT[s]][f] - T_(r) + 1e-6) / .07, 2.5) for (s, f), (r, a) in swing.items()) / F * 3
        g = 0.; st = 0.; fly = 0.
        for s in (0, 1):
            h = pl[s]['round'][:, 1] - .010; b_ = pl[s]['bend'][:, 1] - JOINT[1]; low = torch.stack([h, b_, pl[s]['front'][:, 1], pl[s]['one'][:, 1], pl[s]['two'][:, 1]], 1); wh, wb = T_(lie[s, 'h']), T_(lie[s, 'b']); g = g + (hub(h.abs() / .003, 2.) * wh + hub(b_.abs() / .003, 2.) * wb + (hub(pl[s]['one'][:, 1].abs() / .004, 2.) + hub(pl[s]['two'][:, 1].abs() / .004, 2.)) * wh * wb * .7 + (torch.clamp(-low, min=0) / .003).pow(2).sum(1)).mean()
            for i, x in sink.get(s, {}).items(): g = g + hub((h[i] - x).abs() / .004, 2.) / F
            for k, y in (('h', 'round'), ('b', 'bend')): a_ = (pl[s][y] + O3)[:, [0, 2]]; t_ = know[s, k]; st = st + ((((a_ - torch.where(t_[:, 2:] > 0, t_[:, :2], mean[s, k] @ a_)) / .0035) ** 2).sum(1) * T_(on[s, k])).mean()
            f_ = G[FT[s]][..., 2]; st = st + (((torch.cos(yw[s][0]) * f_[:, 0] - torch.sin(yw[s][0]) * f_[:, 2]) / .03) ** 2 * yw[s][1]).mean()
            lo = -torch.logsumexp(-low / .0015, 1) * .0015; fly = fly + (hub((lo - hiT[:, s]).abs() / .004, 2.) * airT[:, s]).mean()
        o['ground'] = g; o['still'] = st; o['fly'] = fly * 2.
        dd = lambda a, k_: (((a[2:] - 2 * a[1:-1] + a[:-2]) / k_) ** 2).sum(tuple(range(1, a.ndim))).mean(); pr = lambda a, k_: ((a / k_) ** 2).sum(tuple(range(1, a.ndim))).mean(); o['smooth'] = dd(q['th'], .075) + dd(q['kn'], .11) + dd(q['ft'], .10) + sum(dd(P[FT[s]], .016) for s in (0, 1)); o['near'] = pr(q['th'], 1.0) + pr(q['ft'] * T_([.8, .8, 1.3]), .45) + pr(q['th'][..., 1], .7)
        lim = lambda a, lo, hi_: ((torch.clamp(lo - a, min=0) + torch.clamp(a - hi_, min=0)) ** 2).sum(tuple(range(1, a.ndim))).mean() * 400; o['joint'] = lim(q['kn'], -.03, 2.3) + lim(q['ft'][..., 0], -.55, 1.0)
        a_, b2 = round_(G, P, 0), round_(G, P, 1); d = torch.linalg.norm(a_[:, :, None] - b2[:, None] + 1e-6, dim=-1); o['apart'] = ((torch.clamp(rad[None, :, None] + rad[None, None] - d, min=0) / .006) ** 2).sum((1, 2)).mean() * hard
        if C is not None:
            fi, vs, ws, de, to, nn, wt = C; q_ = vs[:, None] - T_(ou.rest)[None]; Gs = torch.stack([G[b_] for b_ in ou.bones], 1)[fi]; Ps = torch.stack([P[b_] for b_ in ou.bones], 1)[fi]; xy, k_ = lens((ws[..., None] * (torch.einsum('nbij,nbj->nbi', Gs, q_) + Ps)).sum(1) + de, cam); o['line'] = (hub(((xy - to) * nn).sum(1).abs() / k_ / .005, 3.) * wt).sum() / F * 20.
        return o, G, P, pl
    def go(n, lr, C=None, hard=1.):
        opt = torch.optim.Adam(list(q.values()), lr=lr); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, lr * .1)
        for i in range(n): opt.zero_grad(); o, G, P, pl = loss(C, hard); sum(o.values()).backward(); opt.step(); sch.step()
        with torch.no_grad(): return loss(C, hard)
    for r_ in range(3): o, G, P, pl = go(260, .02, hard=(.05, .5, 1.)[r_]); psi, pit = turn(G); X, w = heard(psi, pit); say and print(v, 'laid on the finder', r_, {k: round(float(a), 2) for k, a in o.items()}, '%.0f s' % (time.time() - t0), flush=True)
    import outline as OU; ou = OU.Outline(v); fm = ou.film_mask(); num = lambda D_: {k: a.detach().numpy().astype(float) for k, a in D_.items()}
    for r_ in range(rounds + 1):
        C, mk = ou.meet(num(G), num(P), cam, 24. - 8. * min(r_ / 5., 1.)); sh = OU.shared(mk, fm, [q_[5] for q_ in ou.see]) * 100; print(v, 'round', r_, 'the suit below the ribs shared with the film %.1f %%, least %.1f (frame %d)' % (sh.mean(), sh.min(), sh.argmin()), '%.0f s' % (time.time() - t0), flush=True)
        if r_ == rounds: break
        C = [torch.as_tensor(C[0].astype(np.int64))] + [T_(a) for a in C[1:]]; o, G, P, pl = go(60, .006, C); psi, pit = turn(G); X, w = heard(psi, pit)
    print(v, {k: round(float(a), 2) for k, a in o.items()}); lo_ = np.logaddexp(0, bell.numpy() @ q.pop('low').detach().numpy() * 3) / 300; print(v, 'her hips lower for it by mm (median, nine tenths, most)', np.percentile(lo_ * 1e3, [50, 90, 100]).round(1).tolist(), 'at', int(lo_.argmax())); m['p']['pos'] = (m['p']['pos'] - np.c_[0 * lo_, lo_, 0 * lo_]).astype(np.float32); m['O'] = O_; m['p'].update({k: a.detach().numpy().astype(np.float32) for k, a in q.items()}); m['G'] = {b: a.detach().numpy() for b, a in G.items()}; m['P'] = {b: a.detach().numpy() for b, a in P.items()}; m['shared'] = sh; return m
ROUND = {'h': (M.HEEL, .010), 'b': (JOINT * [1, 0, 1], float(JOINT[1]))}   # (what stays as a foot goes over: the middle of her heel's round; and where her toes bend, over the ball that lies on the ground)
def sole(k, s, R):
    """from her ankle to the ground under her heel or the ball of her foot, her foot turned so"""
    r, up = ROUND[k]; return np.einsum('fab,b->fa', R, M.mir(r + np.array([0, up, 0]), s) - RR[FT[s]]) - np.array([0, up, 0])
def faded(x, on, n=4):
    """what is known where `on`: elsewhere as at the nearest such frame, gone after n frames"""
    x = np.where(on.reshape((-1,) + (1,) * (x.ndim - 1)), x, 0.); k = np.flatnonzero(on); F = len(on); o = x.copy()
    for i in np.flatnonzero(~on):
        a = k[k < i]; b = k[k > i]; w = [(k_, 1 - abs(i - k_) / (n + 1)) for k_ in ([a[-1]] if len(a) else []) + ([b[0]] if len(b) else []) if abs(i - k_) <= n]; t = max(sum(w_ for _, w_ in w), 1.); o[i] = sum(x[k_] * (w_ * w_ * (3 - 2 * w_)) for k_, w_ in w) / t if w else 0.
    return o
def lowest(A, Rf, s):
    """how high the lowest place of a shoe is, its toes bent as in the game"""
    G, P = {FT[s]: T_(Rf)}, {FT[s]: T_(A)}; q = places(G, P, s); return torch.stack([q['round'][:, 1] - .010] + [q[k][:, 1] for k in ('front', 'one', 'two')], 1).min(1).values.numpy().astype(float)
def stand(G, P, v, O_):
    """each foot exactly where it stands by the table and its outline, and in between as it was laid on the film. Returns the ankles' places and turns, and where each foot stands"""
    from scipy.spatial.transform import Rotation as Ro; from scipy.ndimage import gaussian_filter1d as gf; F = len(O_); A, R_, st = {}, {}, {0: [], 1: []}; by = stood(v)[0]; Y_ = lambda y: Ro.from_rotvec(np.c_[0 * y, y, 0 * y]).as_matrix()
    for s in (0, 1):
        a = P[FT[s]].astype(float) + O_; R = Ro.from_matrix(G[FT[s]]).as_matrix(); c = {}; on = {}
        for k in 'hb':
            at = a + sole(k, s, R); c[k] = np.zeros((F, 3)); on[k] = spans(STANDS[v][s, k], F) > 0
            for i, j, p in by[s, k]: m = np.median(at[i:j + 1], 0) * [1, 0, 1] if p is None else np.array([p[0], 0, p[1]]); c[k][i:j + 1] = m; st[s].append((k, i, j, np.round(m, 3).tolist()))
        both = on['h'] & on['b']; d = c['b'] - c['h']; r0 = M.mir(ROUND['b'][0] - ROUND['h'][0], s); yaw = np.unwrap(np.arctan2(R[:, 0, 2], R[:, 2, 2])); dy = (np.arctan2(d[:, 0], d[:, 2]) - np.arctan2(r0[0], r0[2]) - yaw + np.pi) % (2 * np.pi) - np.pi; tilt = Ro.from_matrix(np.einsum('fba,fbc->fac', Y_(yaw), R)).as_rotvec(); R2 = Y_(yaw + faded(dy, both)) @ Ro.from_rotvec(tilt + faded(-tilt, both)).as_matrix()
        any_ = on['h'] | on['b']; wb = np.where(both, .5, np.where(on['b'], 1., 0.)); wb = np.where(both, gf(np.interp(np.arange(F), np.flatnonzero(any_), wb[any_]), 1.2), wb)[:, None]; A2 = (c['b'] - sole('b', s, R2)) * wb + (c['h'] - sole('h', s, R2)) * (1 - wb); d_ = faded(A2 - a, any_); A2 = a + d_; low = lowest(A2, R2, s)
        for _ in range(4): A2[:, 1] += gf(np.maximum(-lowest(A2, R2, s), 0), .8)
        A[s], R_[s] = A2, R2; print(v, 'LR'[s], 'moved to stand, mm (half, nine tenths, most)', np.percentile(np.linalg.norm(d_, axis=1)[any_] * 1e3, [50, 90, 100]).round(1).tolist(), 'turned, degrees', np.degrees(np.percentile(np.abs(dy[both]), [50, 90, 100])).round(1).tolist(), 'heel to ball longer than it is by mm (most)', round(float(np.abs(np.linalg.norm(d[both], axis=1) - np.linalg.norm(r0)).max() * 1e3), 1), 'lowest before', round(float(low.min() * 1e3), 1), 'mm, highest in the air', round(float(low.max() * 1e3), 1), 'at', int(low.argmax()))
    return A, R_, st
if __name__ == '__main__':
    a = sys.argv[1:]; N = [x for x in a if x in STANDS]
    if 'drawn' in a: [drawn(n) for n in N]; sys.exit()
    if 'habit' in a: habit()
    for n in N: m = fit(n); pickle.dump(m, open(W + 'mo_%s.pkl' % n, 'wb'))
