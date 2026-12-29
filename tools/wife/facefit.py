"""Her face put to the pictures at one stroke: marks (eyes, nose, mouth, brows), outlines (her profile, the rim of cheek and chin) and
   how the skin leans in each picture (lean.py). What moves: MakeHuman's targets for a face, a smooth field over it (a Gaussian
   process: broad, middle and small waves, both sides alike), each picture's head. -> w/head2.npz"""
import warnings; warnings.filterwarnings('ignore')
import sys, os, time, pickle, numpy as np, scipy.sparse as sp, scipy.linalg as la, torch, cv2
from scipy.optimize import minimize
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
import base as B, ras as R, fit as T, face as FC
from place import *
DT = torch.float64; torch.set_num_threads(int(os.environ.get('NT', '3'))); NV = B.NV; WHO = FC.WHO; hub = T.hub; F4 = T.F4; NX = FC.NX
hw = T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1); hw1 = T.WJ[:NV][:, T.JI['head']]
P = FC.BODY[:NV]; MI = B.mirror()[:NV]; HD = np.flatnonzero(hw > .5); SX = B.read()[0][:NV, 0]; half = HD[(MI[HD] == HD) | (SX[HD] > 0)]
POS = -np.ones(NV, int); POS[half] = np.arange(len(half)); mate = np.where(POS >= 0, POS, POS[MI]); flip = np.where(POS >= 0, 1., -1.); HDK = HD[mate[HD] >= 0]; print(len(half), 'free points of', len(HD))
m52 = lambda r, l: (1 + 5 ** .5 * r / l + 5 * r * r / (3 * l * l)) * np.exp(-5 ** .5 * r / l)
def kern(A, C, w=((.0042, .045), (.0020, .016), (.0011, .0060))): d = np.sqrt(np.maximum(((A[:, None] - C[None]) ** 2).sum(2), 0)); return sum(s * s * m52(d, l) for s, l in w)
PH = P[half] * 1.; PM = PH * [-1, 1, 1]; _f = lambda i: (P[FC.FM['I'][i]] * FC.FM['S'][i][:, None]).sum(0); _d = np.min([np.linalg.norm(PH - _f(i), axis=1) for i in (61, 291, 0, 17, 13, 1, 2, 129, 358, 33, 263, 133, 362, 159, 386, 145, 374, 37, 267, 84, 314, 91, 321, 152, 175)], 0); fine_ = 1 + 1.2 * np.clip(1.6 - _d / .009, 0, 1); BIG, SML = ((.0042, .045), (.0020, .016)), ((.0011, .0060),); k1, k2 = (kern(PH, q_, BIG) + kern(PH, q_, SML) * fine_[:, None] * fine_[None] for q_ in (PH, PM)); EARX = P[FC.EART].mean(0); front = np.clip((PH[:, 2] - EARX[2] - .000) / .02, 0, 1) * np.clip((P[HD, 1].max() - .055 - PH[:, 1]) / .03, 0, 1); near_ear = np.clip(1.6 - np.linalg.norm(PH - (P[FC.EART].mean(0) + P[FC.EARB].mean(0)) / 2, axis=1) / .045, 0, 1); fade = np.clip((hw[half] - .55) / .4, 0, 1) * (.12 + .88 * np.maximum(front, near_ear * .8)); fd = fade[:, None] * fade[None]; I_ = np.eye(len(half))
LX = torch.tensor(la.cholesky((k1 - k2) * fd + 1e-10 * I_, lower=True)); LY = torch.tensor(la.cholesky((k1 + k2) * fd + 1e-10 * I_, lower=True)); print('kernel ready')
SUB = np.unique(np.r_[np.flatnonzero(hw > .3), HDK]); IN = -np.ones(NV, int); IN[SUB] = np.arange(len(SUB)); H = torch.tensor(IN[HDK]); MT = torch.tensor(mate[HDK]); FL = torch.tensor(flip[HDK]); BP, BQ, B0 = (torch.tensor(a[..., SUB, :]) for a in (FC.BPx, FC.BQx, FC.BODY)); BPQ = torch.cat([BP, BQ]).reshape(2 * NX, -1).T.contiguous()
WS = torch.tensor(np.clip(hw1[SUB] / .95, 0, 1) ** 1.)[:, None]; PIV = torch.tensor(np.array([0, *(T.JM @ np.vstack([FC.BODY]))[T.JI['head']][1:]]))
def shape(x, zx, zy, sc):
    a, b = FC.sides(x); X = B0 + (BPQ @ torch.cat([a, b])).reshape(-1, 3); d = torch.cat([(LX @ zx)[:, None], LY @ zy], 1); X = X.index_add(0, H, torch.stack([d[MT, 0] * FL, d[MT, 1], d[MT, 2]], 1)); X = X + WS * (X - PIV) * (torch.exp(sc) - 1); return X, d
# ---- the head cut finer once: its points, its normals
f4 = F4[(hw[F4] > .8).all(1)]; S1, _, F1, _ = B.fine(F4, np.zeros(F4.shape + (2,)), NV, 1); S1 = S1.tocsr(); w1 = S1 @ hw; k = (w1[F1] > .75).all(1); F1 = F1[k]; use = np.unique(F1); S1h = S1[use]; S1h.data[~np.isin(S1h.indices, SUB)] = 0; S1h.eliminate_zeros(); S1s = S1h[:, SUB].tocsr(); re = -np.ones(S1.shape[0], int); re[use] = np.arange(len(use)); F1 = re[F1]; T1 = B.tri(F1); ST = torch.sparse_csr_tensor(torch.tensor(S1s.indptr.astype(np.int64)), torch.tensor(S1s.indices.astype(np.int64)), torch.tensor(S1s.data), S1s.shape); TT = torch.tensor(T1); wh1 = (S1h @ hw1); print(len(use), 'points looked at')
def nrm(X): a, b, c = X[TT[:, 0]], X[TT[:, 1]], X[TT[:, 2]]; n = torch.linalg.cross(b - a, c - a); N = torch.zeros_like(X).index_add(0, TT[:, 0], n).index_add(0, TT[:, 1], n).index_add(0, TT[:, 2], n); return N / torch.clamp(torch.linalg.norm(N, dim=1, keepdim=True), min=1e-12)
# ---- her lids and lips: lines of the net, the lids' as read off the picture from the front at twenty-four times its size
import loops as LP
MB, MF, L1 = (LP.both(*e)[0] for e in ((13359, 13352), (6838, 6785), (11483, 11465))); MIA = B.mirror()[:NV]
_u = np.unique(np.sort(np.concatenate([F4[:, [0, 1]], F4[:, [1, 2]], F4[:, [2, 3]], F4[:, [3, 0]]]), 1) @ np.array([NV, 1]))
def ringrows(r): e = np.sort(np.c_[r, np.roll(r, -1)], 1) @ np.array([NV, 1]); return np.stack([r, NV + np.searchsorted(_u, e)], 1).ravel()   # (the ring once cut: its points and the middles between)
S1all = B.fine(F4, np.zeros(F4.shape + (2,)), NV, 1)[0].tocsr()
def rows(r): m = S1all[r].tocoo(); return m
EYE = {'L': dict(up=[(768.2, 287.6), (770.5, 284.3), (773., 281.5), (776., 278.7), (779., 276.5), (782., 275.), (785., 274.), (788., 273.4), (791., 273.3), (794., 273.9), (797., 275.3), (800., 277.), (803., 279.), (806., 281.6), (807.8, 283.6)], low=[(772., 287.5), (776., 287.7), (780., 288.2), (784., 288.5), (788., 288.6), (792., 288.6), (796., 288.2), (800., 287.4), (803., 286.2), (806., 284.6)], iris=(788., 279.1)),
       'R': dict(up=[(722.8, 290.), (720.3, 286.6), (717.6, 283.6), (715., 281.4), (712., 279.6), (709., 278.4), (706., 277.8), (703., 277.8), (700., 278.6), (697., 280.2), (694., 282.2), (691., 284.6), (688.5, 287.), (687.3, 288.6)], low=[(720., 290.1), (716., 290.5), (712., 291.1), (708., 291.8), (704., 292.4), (700., 292.6), (696., 292.3), (693., 291.6), (690., 290.6)], iris=(705., 282.9))}
for e in EYE.values():
    p = np.array(e['up'] + e['low'][::-1] if np.hypot(*np.subtract(e['up'][-1], e['low'][-1])) < np.hypot(*np.subtract(e['up'][-1], e['low'][0])) else e['up'] + e['low']); q = np.vstack([p, p[:1]]); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; a = np.stack([np.interp(np.arange(0, t[-1], .25), t, q[:, c]) for c in (0, 1)], 1); d = np.roll(a, -4, 0) - np.roll(a, 4, 0); n = B.unit(np.c_[d[:, 1], -d[:, 0]]); n *= np.sign(((a - a.mean(0)) * n).sum()); e['line'], e['n'] = a, n
RING = {'L': S1all[ringrows(MB)], 'R': S1all[ringrows(MIA[MB])]}; RING = {k: torch.sparse_csr_tensor(torch.tensor((m := v[:, SUB].tocsr()).indptr.astype(np.int64)), torch.tensor(m.indices.astype(np.int64)), torch.tensor(m.data), m.shape) for k, v in RING.items()}
CORN = {k: (int(np.argmin(np.abs((v @ B0).numpy()[:, 0]))), int(np.argmax(np.abs((v @ B0).numpy()[:, 0])))) for k, v in RING.items()}   # (inner, outer corner)
_c = LP.both(7264, 7265)[0]; _i, _j = list(_c).index(520), list(_c).index(523); up_, lo_ = _c[7:_i + 1][::-1], np.r_[523, _c[:7]]   # (the lips' inner ring from the middle to the corner: above, below)
def pairs():
    o = []
    for sd in (0, 1):
        u, l = (up_, lo_) if not sd else (MIA[up_], MIA[lo_]); xl = np.abs(P[l, 0])
        for i in u[:-1]: x = abs(P[i, 0]); k = int(np.clip(np.searchsorted(xl, x) - 1, 0, len(l) - 2)); t = float(np.clip((x - xl[k]) / max(xl[k + 1] - xl[k], 1e-6), 0, 1)); o.append((i, l[k], l[k + 1], t))
    return np.array(o)
PR = pairs(); PRi = torch.tensor(IN[PR[:, :3].astype(int)]); PRt = torch.tensor(PR[:, 3]); LIPS_ = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 409, 270, 269, 267, 0, 37, 39, 40, 185, 78, 95, 88, 178, 87, 14, 317, 402, 318, 324, 308, 415, 310, 311, 312, 13, 82, 81, 80, 191]; LIDS_ = [263, 249, 390, 373, 374, 380, 381, 382, 362, 398, 384, 385, 386, 387, 388, 466, 33, 7, 163, 144, 145, 153, 154, 155, 133, 173, 157, 158, 159, 160, 161, 246]; islip, islid = np.isin(SEL_ := FC.SEL, LIPS_), np.isin(SEL_, LIDS_); RB = .0150
def lids(X, q, FO):
    o = {}
    for k, m in RING.items(): p = FC.camn(q[0], FO[0], (m @ torch.tensor(X[SUB])).numpy())[:, :2]; c = p.mean(0); d = np.roll(p, -1, 0) - np.roll(p, 1, 0); n = B.unit(np.c_[d[:, 1], -d[:, 0]]); n *= np.sign(((p - c) * n).sum()); i = cKDTree(np.c_[EYE[k]['line'], EYE[k]['n'] * 6]).query(np.c_[p, n * 6])[1]; o[k] = (EYE[k]['line'][i], EYE[k]['n'][i], np.abs(((p - EYE[k]['line'][i]) * EYE[k]['n'][i]).sum(1)).mean())
    return o
# ---- the pictures' leans, each with its place, softened to the mesh's own grain (the network's x points to the picture's left)
def skinmap(v):
    """where a picture shows skin: the parts' map, with the dark lines in the face (lips, nostrils, brows) taken for skin and the eyes for none"""
    l = T.LAB[v].copy(); n, c, st, _ = cv2.connectedComponentsWithStats((l == 3).astype(np.uint8)); l[(l == 3) & (st[c, cv2.CC_STAT_AREA] < 700)] = 2; m = (l == 2).astype(np.uint8)
    if v in FC.F2:
        for r in (LIDS_[:16], LIDS_[16:]): cv2.fillPoly(m, [np.round(FC.F2[v][r, :2] * 16).astype(np.int32)], 0, shift=4)
    else: cv2.fillPoly(m, [np.array([(656, 278), (663, 278), (682, 283), (661, 295), (655, 290)], np.int32)], 0)
    return m
class Lean:
    def __init__(s, n, blur=1.6):
        z = np.load(W + 'nrm/%s.npz' % n); s.v = str(z['v']); s.at = z['at']; m = z['n'].astype(np.float32); s.h, s.w = m.shape[:2]; s.k = s.w / (s.at[2] - s.at[0]); m = np.dstack([-m[..., 0], m[..., 1], m[..., 2]]); sk = (cv2.resize(skinmap(s.v)[s.at[1]:s.at[3], s.at[0]:s.at[2]].astype(np.float32), (s.w, s.h), interpolation=cv2.INTER_LINEAR) > .5).astype(np.uint8); far = cv2.distanceTransform(sk, cv2.DIST_L2, 5) / s.k; g = lambda a: cv2.GaussianBlur(a, (0, 0), blur); q = sk.astype(np.float32); b = g(m * q[..., None]) / np.maximum(g(q), 1e-3)[..., None]; s.im = torch.tensor(b / np.maximum(np.linalg.norm(b, axis=2, keepdims=True), 1e-6), dtype=DT).permute(2, 0, 1)[None]; s.ok = np.clip((far - .6) / 2, 0, 1).astype(np.float32); s.raw = m
    def see(s, uv): g = torch.stack([(uv[:, 0] - s.at[0]) * s.k / (s.w - 1) * 2 - 1, (uv[:, 1] - s.at[1]) * s.k / (s.h - 1) * 2 - 1], 1)[None, None]; return torch.nn.functional.grid_sample(s.im, g, align_corners=True, padding_mode='border')[0, :, 0].T
    def trust(s, uv): x, y = ((uv[:, 0] - s.at[0]) * s.k).round().astype(int), ((uv[:, 1] - s.at[1]) * s.k).round().astype(int); i = (x > 3) & (y > 3) & (x < s.w - 4) & (y < s.h - 4); o = np.zeros(len(uv)); o[i] = s.ok[y[i], x[i]]; return o
def sights(X1, q, FO, LN):
    """which points each picture shows, and how far its lean is to be trusted there"""
    o = []; N = B.normals(X1, T1)
    for ln in LN:
        k = WHO.index(ln.v); uv = FC.camn(q[k], FO[k], X1); s = 3.; Q = np.c_[(uv[:, 0] - 560) * s, (uv[:, 1] - 60) * s, uv[:, 2]]; tid, zb, _ = R.raster(Q, T1, int(400 * s), int(520 * s)); x, y = Q[:, 0].round().astype(int), Q[:, 1].round().astype(int); i = (x > 1) & (y > 1) & (x < 400 * s - 2) & (y < 520 * s - 2); z = np.full(len(Q), 0.); z[i] = np.max([np.where(zb[y[i] + a, x[i] + b] < 1e8, zb[y[i] + a, x[i] + b], 0) for a in (-1, 0, 1) for b in (-1, 0, 1)], 0); see = i & (uv[:, 2] < z + .003); Rm = Ro.from_rotvec(q[k, :3]).as_matrix(); Y_ = X1 @ Rm.T + q[k, 3:6]; c = -((N @ Rm.T) * B.unit(Y_)).sum(1); w = see * np.clip((c - .12) / .45, 0, 1) * ln.trust(uv[:, :2]) * np.clip((wh1 - .8) / .15, 0, 1); j = np.flatnonzero(w > .02); o.append((k, ln, j, w[j]))
    return o
# ---- the rims of cheek and chin from before, above and her half left
FMi = FC.FM; OV = FC.OVAL
def rim_line(v):
    if v == 'a':
        y = np.arange(262, 372); sk = T.LAB['a'] == 2; x = np.array([580 + np.flatnonzero(sk[j, 580:700])[0] if sk[j, 580:700].any() else np.nan for j in y]); x = np.where(np.isfinite(x), x, np.nanmedian(x)); x = np.array([np.sort(x[max(i - 6, 0):i + 7])[2] for i in range(len(x))]); x = cv2.GaussianBlur(x[:, None], (0, 0), 4)[:, 0]; a = np.c_[x, y]; d = np.gradient(a, axis=0); n = B.unit(np.c_[-d[:, 1], d[:, 0]]); return a, n
    p = FC.F2[v][OV, :2]; p = np.vstack([p, p[:1]]); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; s = np.arange(0, t[-1], 1.); a = np.c_[np.interp(s, t, p[:, 0]), np.interp(s, t, p[:, 1])]; d = np.roll(a, -3, 0) - np.roll(a, 3, 0); n = B.unit(np.c_[d[:, 1], -d[:, 0]]); n *= np.sign(((a - a.mean(0)) * n).sum()); return a, n
HEAD3 = B.tri(F4[(hw1[F4] > .05).all(1)]); FACE3 = (hw1[HEAD3] > .93).all(1)
def rims(X, q, FO, far):
    o = []
    for v in 'gad':
        k = WHO.index(v); p = FC.camn(q[k], FO[k], X); s = 4; Q = p.copy(); Q[:, 0] = (p[:, 0] - 560) * s; Q[:, 1] = (p[:, 1] - 60) * s; tid, zb, bc = R.raster(Q, HEAD3, 400 * s, 500 * s); mk = tid >= 0; e, n = T.rim(mk, ~mk); e = e.astype(int); pos = e / s + [560, 60]; a, an = rim_line(v); y0 = FC.F2[v][[234, 454], 1].mean() if v != 'a' else 262; u = FACE3[tid[e[:, 1], e[:, 0]]] & (pos[:, 1] > y0 - 6) & ((n[:, 0] < .35) if v == 'a' else True); e, n, pos = e[u][::4], n[u][::4], pos[u][::4]; d, i = cKDTree(np.c_[a, an * 14]).query(np.c_[pos, n * 14]); ok = (np.linalg.norm(a[i] - pos, axis=1) < far) & ((an[i] * n).sum(1) > .6); e, i = e[ok], i[ok]; ti = tid[e[:, 1], e[:, 0]]; w = bc[e[:, 1], e[:, 0]]; o.append((k, HEAD3[ti], np.c_[w, 1 - w.sum(1)], a[i], an[i], np.abs(((a[i] - pos[ok]) * an[i]).sum(1)).mean() if ok.any() else 0))
    return o
SEL, I3, S3 = FC.SEL, FC.I3, FC.S3; SDM = FMi['sd'][SEL]; hid = {v: np.array([T.LAB[v][int(np.clip(y, 0, 1999)), int(np.clip(x, 0, 1499))] == 3 for x, y in FC.F2[v][SEL, :2]]) for v in FC.F2}; oval = np.isin(SEL, OV)
_N = B.normals(P, B.tri(F4)); _n = B.unit((_N[I3.reshape(-1)].reshape(-1, 3, 3) * S3[..., None]).sum(1)); _m = (P[I3.reshape(-1)].reshape(-1, 3, 3) * S3[..., None]).sum(1); turned = {}
for k, v in enumerate(WHO): Rm = FC.P0[v][0]; _y = _m @ Rm.T + FC.P0[v][1]; turned[v] = np.clip((-((_n @ Rm.T) * B.unit(_y)).sum(1) - .15) / .35, .02, 1)
XS = torch.tensor([.15 if k.startswith('head/head-scale') or k.startswith('head/head-fat') else .35 for k in FC.KEY + FC.EX])
EARS = {'g': ((856.3, 268.), (849.7, 326.7)), 'a': ((848.7, 265.5), (824., 331.8)), 'd': ((874., 313.), (866.8, 372.)), 'e': ((841.7, 251.7), (833.4, 297.))}   # (her left ear's top and lobe, where the marks do not go)
def loss(p, st, wn, wm):
    x, zx, zy, q, rn, sc, ec = unpack(p); FO = st['FO']; X, _ = shape(x, zx, zy, sc); Q0 = torch.tensor(FC.q0).reshape(-1, 6); E = ((x / XS) ** 2).sum() + (zx ** 2).sum() + (zy ** 2).sum() + (((q[:, 3:] - Q0[:, 3:]) / torch.tensor([.03, .03, .04])) ** 2).sum() + (((q[:, :3] - Q0[:, :3]) / torch.tensor([[.25] * 3] * 4 + [[.10, .05, .10]])) ** 2).sum() + ((rn / .45) ** 2).sum() + ((sc / .25) ** 2).sum() + ((sc - sc.mean()) / .06).pow(2).sum()
    M = (X[IN[I3].reshape(-1)].reshape(-1, 3, 3) * torch.tensor(S3)[..., None]).sum(1)
    for k, v in enumerate(WHO):
        if v in FC.F2: ppm = FO[k] / 2.5; s = np.where(islip | islid, .8, np.sqrt(1.1 ** 2 + (SDM * ppm * .8) ** 2)); w = np.where(islid & (v == 'g'), 0, 1.) * np.where(oval, .03, 1.) * np.where(hid[v], .2, 1.) * turned[v]; E = E + .5 * wm * (torch.tensor(w)[:, None] * hub((FC.cam(q[k], FO[k], M) - torch.tensor(FC.F2[v][SEL, :2])) / torch.tensor(s)[:, None], 2.5)).sum()
        if v in EARS:
            for i, uv in zip((FC.EART, FC.EARB), EARS[v]): E = E + hub((FC.cam(q[k], FO[k], X[IN[i]].mean(0)[None])[0] - torch.tensor(uv)) / 3.5, 3.).sum()
        if v == 'f':
            for (i, s), uv, sg in FC.FMK: E = E + 2 * hub((FC.cam(q[k], FO[k], (X[IN[i]] * torch.tensor(s)[:, None]).sum(0)[None])[0] - torch.tensor(uv)) / sg, 3.).sum()
    for e, m in RING.items():   # (the lids: on the line, their corners on its corners, about a ball that looks into the lens)
        Z = m @ X; uv = FC.cam(q[0], FO[0], Z); t, n, _ = st['lid'][e]; E = E + .5 * st['wl'] * (hub(((uv - torch.tensor(t)) * torch.tensor(n)).sum(1) / .5, 4.)).sum()
        for c, w_ in zip(CORN[e], (EYE[e]['up'][0], EYE[e]['up'][-1])): E = E + st['wl'] * hub((uv[c] - torch.tensor(w_)) / .7, 4.).sum()
        ce = ec * torch.tensor([1. if e == 'L' else -1., 1., 1.]) + PIV; r = torch.linalg.norm(Z - ce, dim=1); far = torch.minimum(torch.linalg.norm(Z - Z[CORN[e][0]], dim=1), torch.linalg.norm(Z - Z[CORN[e][1]], dim=1)).detach(); E = E + st['wl'] * (torch.clamp((far - .004) / .004, 0, 1) * hub((r - RB * torch.exp(sc.mean()) / 1.14 - .0002) / .0004, 3.)).sum() + hub((FC.cam(q[0], FO[0], ce[None])[0] - torch.tensor(EYE[e]['iris'])) / 2., 3.).sum()
    g = X[PRi[:, 0]] - X[PRi[:, 1]] * (1 - PRt)[:, None] - X[PRi[:, 2]] * PRt[:, None]; E = E + ((g[:, 1] + .00015) / .00025).pow(2).sum() * .5 + (g[:, 2] / .0015).pow(2).sum() * .5
    for k, i, s, t, n, _ in st['rim']: Z = (X[IN[i].reshape(-1)].reshape(-1, 3, 3) * torch.tensor(s)[..., None]).sum(1); E = E + .5 * st['wr'][k] * hub(((FC.cam(q[k], FO[k], Z) - torch.tensor(t)) * torch.tensor(n)).sum(1) / 1.2, 2.5).sum()
    if st['see'] is not None:
        X1 = ST @ X; N1 = nrm(X1)
        for a, (k, ln, j, w) in enumerate(st['see']): Rm = T.rods(q[k, :3]); m = st['m'][a] @ T.rods(rn[a]).T; n = N1[j] @ Rm.T; d = ((n - m) ** 2).sum(1); E = E + wn * dict(g=1., a=.6, f=.6, e=.4, d=.25)[ln.v] * (torch.tensor(w * st['spare'][j]) * (d / (1 + d / (st['soft'] * st['lax'][torch.tensor(j)])))).sum()
    return E
nh = len(half); NA = 8
def unpack(p): i = np.cumsum([0, NX, nh, 2 * nh, 6 * len(WHO), 3 * NA, 3]); return p[i[0]:i[1]], p[i[1]:i[2]], p[i[2]:i[3]].reshape(-1, 2), p[i[3]:i[4]].reshape(-1, 6), p[i[4]:i[5]].reshape(-1, 3), p[i[5]:i[6]], p[i[6]:i[6] + 3]
SC = np.concatenate([np.full(NX, .1), np.ones(3 * nh), np.tile([.014, .014, .014, .0014, .0014, .04], len(WHO)), np.full(3 * NA, .15), np.full(3, .01), np.full(3, .001)])
def go(p, st, wn, wm, it):
    if st['see'] is not None:
        with torch.no_grad(): u_ = unpack(torch.tensor(p)); X1_ = ST @ shape(u_[0], u_[1], u_[2], u_[5])[0]; st['m'] = [ln.see(FC.cam(u_[3][k], st['FO'][k], X1_[j])) for k, ln, j, w in st['see']]
    def f(a): a = torch.tensor(a, requires_grad=True); E = loss(a * torch.tensor(SC), st, wn, wm); E.backward(); return float(E.detach()), a.grad.numpy()
    t = time.time(); r = minimize(f, p / SC, jac=True, method='L-BFGS-B', options={'maxiter': it, 'maxcor': 30, 'maxfun': it * 2}); print('loss %.0f, %d steps, %.0f s' % (r.fun, r.nit, time.time() - t), end='; '); return r.x * SC
def report(p, st):
    x, zx, zy, q, rn, sc, ec = unpack(torch.tensor(p)); X, d = shape(x, zx, zy, sc); X_ = P.copy(); X_[SUB] = X.numpy(); X = X_; M = (X[I3.reshape(-1)].reshape(-1, 3, 3) * S3[..., None]).sum(1); q = q.numpy(); s = 'marks ' + ' '.join('%s %.2f' % (v, np.linalg.norm(FC.camn(q[k], st['FO'][k], M)[:, :2] - FC.F2[v][SEL, :2], axis=1)[~oval & ~hid[v] & (turned[v] > .5)].mean()) for k, v in enumerate(WHO) if v in FC.F2) + ' rims ' + ' '.join('%s %.2f' % (WHO[a[0]], a[5]) for a in st['rim'])
    s += ' lids ' + ' '.join('%.2f' % a[2] for a in lids(X, q, st['FO']).values()) + ' lips open %.2f mm ' % (1e3 * np.abs(X[PR[:, 0].astype(int), 1] - X[PR[:, 1].astype(int), 1] * (1 - PR[:, 3]) - X[PR[:, 2].astype(int), 1] * PR[:, 3]).mean())
    if st['see']:
        X1 = S1h @ X; N1 = B.normals(X1, T1); s += ' leans '
        for a, (k, ln, j, w) in enumerate(st['see']): Rm = Ro.from_rotvec(q[k, :3]).as_matrix(); m = ln.see(torch.tensor(FC.camn(q[k], st['FO'][k], X1[j])[:, :2])).numpy() @ Ro.from_rotvec(rn[a].numpy()).as_matrix().T; an = np.degrees(np.arccos(np.clip(((N1[j] @ Rm.T) * m).sum(1), -1, 1))); s += '%s %.1f ' % (ln.v, (an * w).sum() / w.sum())
    print(s + ' head x%.3f y%.3f z%.3f ' % tuple(np.exp(sc.numpy())) + 'field most %.1f mm' % (1e3 * np.linalg.norm(d.numpy(), axis=1).max()), flush=True); return X, q
PLAN = [(12, 0, 1, 1.), (10, 0, 1, 1.), (8, 0, 1, 1.), (6, 0, 1, 1.), (5, 0, 1, 1.), (5, 1., 1, .8), (5, 2., 1, .6), (5, 3., 1, .5), (4, 4., 1, .4), (4, 5., 1, .4), (4, 6., 1, .3), (4, 6., 1, .3), (4, 6., 1, .3)]   # (how far a rim is looked for, weight of the leans, of the marks, where a lean stops to count)
def main(names):
    LN = [Lean(n) for n in names]; FO = [FC.P0[v][2] for v in WHO]; X1 = S1h @ P; fm = lambda ix: (P[FMi['I'][ix].reshape(-1)].reshape(-1, 3, 3) * FMi['S'][ix][..., None]).sum(1)
    eyes = fm(np.array([33, 133, 159, 145, 160, 158, 153, 144, 263, 362, 386, 374, 385, 387, 373, 380])); lips = fm(np.array([61, 291, 13, 14, 78, 308, 81, 311, 178, 402])); de, dl = cKDTree(eyes).query(X1)[0], cKDTree(lips).query(X1)[0]; spare = np.clip((de - .004) / .006, 0, 1) * np.clip((dl - .004) / .006, 0, 1); ear_ = np.clip(1.35 - np.linalg.norm(X1 * [1, 1, 1] - [0, 0, 0] - (P[FC.EART].mean(0) + P[FC.EARB].mean(0)) / 2, axis=1) / .034, 0, 1) + np.clip(1.35 - np.linalg.norm(X1 * [-1, 1, 1] - (P[FC.EART].mean(0) + P[FC.EARB].mean(0)) / 2, axis=1) / .034, 0, 1); noear = np.clip(1 - 2.5 * ear_, 0, 1); a, b = (int(v) for v in os.environ.get('PART', '0,10').split(','))
    st = dict(FO=FO, lax=torch.tensor(1 + 2 * np.clip(1.5 - np.minimum(dl, de) / .008, 0, 1)), wl=0., lid={k: (EYE[k]['line'][:56] * 0, EYE[k]['n'][:56], 0) for k in RING}, rim=[], see=None, wr={0: 1., 1: 1., 2: 1., 4: 1.5}, soft=1., spare=np.ones(len(X1)))
    if a: p = np.load(W + 'head2.npz')['p']
    elif os.environ.get('FROM'): p = np.load(W + os.environ['FROM'])['p']
    else: p = np.zeros(NX + 3 * nh + 6 * len(WHO) + 3 * NA + 6); p[NX + 3 * nh:NX + 3 * nh + 6 * len(WHO)] = FC.q0; p[-6:-3] = .15; p[-3:] = np.array([.0355, .6, .118]) - PIV.numpy(); p = go(p, st, 0, 1., 50)
    if a: X = P
    X, q = report(p, st)
    for r in range(a, b):
        far, wn, wm, st['soft'] = PLAN[r]; st['spare'] = spare * noear; st['lid'] = lids(X, q, FO); st['wl'] = (0, .2, .5, 1., 1.)[min(r, 4)]; c = FC.profile(X, q[4], FO[4], far); st['rim'] = rims(X, q, FO, far) + [(4, c[0], c[1], c[2], c[3], c[4])]; st['see'] = sights(S1h @ X, q, FO, LN) if wn else None; p = go(p, st, wn, wm, int(os.environ.get('STEPS', '60'))); X, q = report(p, st)
    V = FC.BODY.copy(); x = torch.tensor(p[:NX]); u, w = (t.numpy() for t in FC.sides(x)); V = V + np.einsum('t,tvk->vk', u, FC.BPx) + np.einsum('t,tvk->vk', w, FC.BQx); V[:NV] = X; _w = np.zeros(len(V)); _w[NV:] = np.clip((V[NV:, 1] - V[:NV][hw1 > .9][:, 1].min()) / .01, 0, 1); V = V + _w[:, None] * (V - PIV.numpy()) * (np.exp(p[-6:-3]) - 1); np.savez(W + 'head2.npz', eye=unpack(p)[6] + PIV.numpy(), rb=RB * np.exp(np.mean(p[-6:-3])) / 1.14, V=V, p=p, rn=unpack(p)[4], names=names); np.savez(W + 'head_pose.npz', q=q, f=FO, who=WHO)
if __name__ == '__main__': main(sys.argv[1:])
