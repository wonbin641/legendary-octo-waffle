"""Her own skeleton laid on a film of her: the turns of its joints, where she stands and the lens, so that every joint falls where the finders saw
   it in each frame (mediapipe: 33 of the body, 21 of a hand, the head's turn), with a foot that stands standing still, and no jump faster than a
   body moves. -> w/take_<film>.npz (per frame: her hips' place, each bone's turn from its parent, the feet, the face)"""
import warnings; warnings.filterwarnings('ignore')
import sys, re, os, pickle, time, numpy as np, torch
from scipy.ndimage import gaussian_filter1d, median_filter
from place import *
K = 25.5; DOWN = .12; torch.set_num_threads(2); D = torch.float32; T_ = lambda a: torch.as_tensor(np.asarray(a), dtype=D)
PAR = [-1, 0, 1, 2, 3, 4, 2, 6, 7, 8, 8, 10, 11, 12, 10, 14, 15, 10, 17, 18, 10, 20, 21, 10, 23, 24, 0, 26, 27, 28, 2, 30, 31, 32, 32, 34, 35, 36, 34, 38, 39, 34, 41, 42, 34, 44, 45, 34, 47, 48, 0, 50, 51, 52, 5, 5, 5]
_s = open(W + 'wifebones.gd').read(); vec = lambda s: np.array([[float(x) for x in a.split(',')] for a in re.findall(r'Vector3\(([^)]*)\)', s)]); REST = vec(re.search(r'const REST := \[(.*?)\]\n', _s, re.S).group(1))[:57] / K; CURL = [vec(re.search(r'const CURL_%s := \[(.*?)\]\n' % c, _s, re.S).group(1)) for c in 'LR']; OFF = np.array([REST[i] - (REST[p] if p >= 0 else 0) for i, p in enumerate(PAR)])
UA, FA, HA, TH, SH, FT, TOE, CL, FATW = (7, 31), (8, 32), (10, 34), (26, 50), (27, 51), (28, 52), (29, 53), (6, 30), (9, 33); u_ = lambda v: v / np.linalg.norm(v)
HE = [u_(np.cross(REST[FA[s]] - REST[UA[s]], REST[HA[s]] - REST[FA[s]])) for s in (0, 1)]; HK = [np.array([1., 0, 0])] * 2; BENT = [np.arccos(u_(REST[FA[s]] - REST[UA[s]]) @ u_(REST[HA[s]] - REST[FA[s]])) for s in (0, 1)]
HEEL, BALL, TIP = np.array([.1710, .0, -.0050]), np.array([.1585, .0, .1380]), np.array([.1415, .022, .188])   # (the left shoe's sole, down its own middle; its tip as the finder sees it)
HEM = np.array([.1654, .1367, .0260])   # (the middle of the left trouser leg's end)
PAD = HEEL * .54 + BALL * .46   # (where her weight comes down on the left foot as she stands)
SOLE = [HEEL, BALL + [.034, 0, 0], BALL - [.034, 0, 0]]   # (what lies flat on the ground)
mir = lambda v, s: v * [1 if s == 0 else -1, 1, 1]
# which place of which bone each of the 33 is (bone, place at rest)
HD = lambda x, y, z: (5, np.array([x, y + .8712, z])); LM = {0: HD(0, .5735, .1475), 2: HD(.0315, .598, .128), 5: HD(-.0315, .598, .128), 7: HD(.072, .593, .040), 8: HD(-.072, .593, .040), 9: HD(.022, .5355, .131), 10: HD(-.022, .5355, .131)}
for s in (0, 1):
    q = 4 if s == 0 else 28; LM[11 + s] = (CL[s], REST[UA[s]]); LM[13 + s] = (UA[s], REST[FA[s]]); LM[15 + s] = (FA[s], REST[HA[s]]); LM[17 + s] = (HA[s], REST[HA[s] + 13]); LM[19 + s] = (HA[s], REST[HA[s] + 4]); LM[21 + s] = (HA[s], REST[HA[s] + 2]); LM[23 + s] = (0, REST[TH[s]]); LM[25 + s] = (TH[s], REST[SH[s]]); LM[27 + s] = (SH[s], REST[FT[s]]); LM[29 + s] = (FT[s], mir(HEEL + [0, .030, .004], s)); LM[31 + s] = (FT[s], mir(TIP, s))
IDS = sorted(LM); LB = [LM[i][0] for i in IDS]
def told():
    """where the finders' places lie from each joint: as the eight pictures tell it (calib.py), else the guess"""
    if not os.path.exists(W + 'calib.npz'): return np.array([LM[i][1] - REST[LM[i][0]] for i in IDS])
    z = np.load(W + 'calib.npz'); return np.array([z['rel'][i] if i not in (29, 30, 31, 32) and 'rel' in z.files else LM[i][1] - REST[LM[i][0]] for i in IDS])
LP = T_(told()); SOFT = T_([.008 if i in (29, 30, 31, 32) else .010 if i in (11, 12) else .014 if i in (23, 24) else .006 for i in IDS])
def rot(v):
    """turn vectors (..., 3) -> matrices"""
    a = torch.sqrt((v * v).sum(-1) + 1e-12); k = v / a[..., None]; c, s = torch.cos(a), torch.sin(a); x, y, z = k.unbind(-1); o = 1 - c
    return torch.stack([c + x * x * o, x * y * o - z * s, x * z * o + y * s, y * x * o + z * s, c + y * y * o, y * z * o - x * s, z * x * o - y * s, z * y * o + x * s, c + z * z * o], -1).reshape(v.shape[:-1] + (3, 3))
OFFT = T_(OFF); UP0 = [T_(u_(REST[FA[s]] - REST[UA[s]])) for s in (0, 1)]
def rhythm(d, s):
    """the shoulder goes up and forward with the arm, as GiantPose has it (and as her flesh was solved with): d = where the upper arm points in the chest's space"""
    k = 1. if s == 0 else -1.; t = torch.clamp((d[:, 1] + .35) / 1.35, 0, 1); up = t * t * (3 - 2 * t) * .70; fw = torch.clamp(d[:, 2], -.6, 1) * .30 * (1 - torch.clamp(d[:, 1], min=0) * .6); z = 0 * up; return rot(torch.stack([z, z, up * k], 1)) @ rot(torch.stack([z, -fw * k, z], 1))
def poise(G, P, k):
    """how far her middle lies from over the feet that stand (k: F, 2: how surely each does), and how much it says (balance.py)"""
    z = np.load(W + 'mass.npz'); flat = lambda b, o: (P[b] + torch.einsum('fab,b->fa', G[b], T_(o)))[:, [0, 2]]; mid = sum(float(w) * flat(int(b), c - REST[int(b)]) for b, w, c in zip(z['bone'], z['share'], z['at'])); A, B = (flat(FT[s], mir(PAD, s) - REST[FT[s]]) for s in (0, 1)); a = A * k[:, :1] + B * (1 - k[:, :1]); d = B * k[:, 1:] + A * (1 - k[:, 1:]) - a; t = torch.clamp(((mid - a) * d).sum(1) / ((d * d).sum(1) + 1e-6), 0, 1); return torch.linalg.norm(mid - a - t[:, None] * d + 1e-6, dim=1), k.max(1).values
def chain(p):
    """each bone's turn from rest and place"""
    F = len(p['yaw']); L = {}; z = torch.zeros(F); L[0] = rot(torch.stack([z, p['yaw'], z], 1)) @ rot(p['hip']); L[1] = rot(p['back'] * .42); L[2] = rot(p['back'] * .58 + p['rib'] if 'rib' in p else p['back'] * .58); L[3] = L[4] = rot(p['head'] * .26); L[5] = rot(p['head'] * .48)
    if 'neck' in p: n_ = torch.stack([p['neck'][:, 0], z, p['neck'][:, 1]], 1); lo_ = rot(n_ * .8) @ L[3]; up_ = rot(n_) @ rot(p['head'] * .52); L[3] = lo_; L[4] = lo_.transpose(1, 2) @ up_; L[5] = up_.transpose(1, 2) @ rot(p['head'])   # (her neck leans on its own, her head's turn from the chest stays: as she steps her head sways against her shoulders)
    for s in (0, 1):
        c = p['clav'][:, s]; A_ = rot(p['ua'][:, s]); L[CL[s]] = rhythm(A_ @ UP0[s], s) @ rot(torch.stack([z, c[:, 0], c[:, 1]], 1)); L[UA[s]] = L[CL[s]].transpose(1, 2) @ A_; L[FA[s]] = rot(p['el'][:, s, None] * T_(HE[s])); L[HA[s]] = rot(p['hand'][:, s]); L[TH[s]] = rot(p['th'][:, s]); L[SH[s]] = rot(p['kn'][:, s, None] * T_(HK[s])); L[FT[s]] = rot(p['ft'][:, s])
    G, P = {0: L[0]}, {0: p['pos']}
    for b in range(1, 54):
        if b in L: G[b] = G[PAR[b]] @ L[b]; P[b] = P[PAR[b]] + (G[PAR[b]] @ OFFT[b])
    return G, P, L
START = {'v3': 'g'}   # (a film that begins with one of the pictures: she stands there as that picture was solved, with its own outlines and four times as many dots)
def stance(k):
    """a picture's pose (w/poses.json) in these words"""
    import json; from scipy.spatial.transform import Rotation as Ro; L = [Ro.from_quat(a).as_matrix() for a in json.load(open(W + 'poses.json'))[k]['L']]; v = lambda R: Ro.from_matrix(R).as_rotvec(); A = [L[CL[s]] @ L[UA[s]] for s in (0, 1)]; r = [rhythm(T_(A[s][None]) @ UP0[s], s)[0].numpy() for s in (0, 1)]
    return dict(back=v(L[1] @ L[2]), ua=np.stack([v(a) for a in A]), clav=np.stack([v(r[s].T @ L[CL[s]])[1:] for s in (0, 1)]), el=np.array([v(L[FA[s]]) @ HE[s] for s in (0, 1)]))
def fit(film, its=(500, 900), seed=0, say=True, lay=12):
    d = pickle.load(open(W + film + '.pkl', 'rb')); f = d['f']; F = len(f); w_, h_ = d['size']; X2 = np.array([x['pose'] for x in f], float); Wd = np.array([x['world'] for x in f], float)[..., :3] * [1, -1, -1]; vis = np.clip((X2[..., 3] - .3) / .5, .05, 1)
    for j in range(33): X2[:, j, :2] = median_filter(X2[:, j, :2], (3, 1)); Wd[:, j] = gaussian_filter1d(median_filter(Wd[:, j], (3, 1)), 1.0, axis=0)
    ids = np.array(IDS); x2, vz = T_(X2[:, ids, :2]), T_(vis[:, ids]); wd = T_(Wd)
    # hands: the palm's own turn and its joints on the picture
    PALM = [0, 5, 9, 13, 17]; hx, hw, hR = np.zeros((F, 2, 5, 2)), np.zeros((F, 2)), np.tile(np.eye(3), (F, 2, 1, 1)); fing = np.full((F, 2, 5, 3), np.nan)
    for s in (0, 1):
        rp = np.array([REST[HA[s]], *[REST[HA[s] + k] for k in (4, 7, 10, 13)]]); rp = rp - rp[0]
        for i, x in enumerate(f):
            q = (x.get('hands') or {}).get(15 + s)
            if q is None: continue
            nm, sc, a, b = q; b = b * [1, -1, -1]; ok = nm == ('Left', 'Right')[s]; hx[i, s] = a[PALM, :2]; hw[i, s] = sc if ok else (.12 if sc < .7 else 0.); pp = b[PALM] - b[0]; U, S_, Vt = np.linalg.svd((pp / np.linalg.norm(pp, axis=1).mean()).T @ (rp / np.linalg.norm(rp, axis=1).mean())); R_ = U @ np.diag([1, 1, np.linalg.det(U @ Vt)]) @ Vt; hR[i, s] = R_
            if ok: fing[i, s] = fingers(b, R_, s)
    hx, hwt, hR = T_(hx), T_(hw), T_(hR); hp = np.load(W + 'hp_%s.npz' % film); fh, hr, ht = steady(hp['R'], hp['t'], hp['ok'], hp['err']); FR = T_(hr); fw = T_(gaussian_filter1d(fh.astype(float), 1.) * fh); hj = T_(np.where(fh[:, None], ht[:, :2] / -np.minimum(ht[:, 2:], -.5), 0.))
    # which way she faces: the line of the hips and of the shoulders, unwrapped
    ln = (Wd[:, 11] - Wd[:, 12]) + (Wd[:, 23] - Wd[:, 24]) * .8; yaw0 = np.unwrap(-np.arctan2(ln[:, 2], ln[:, 0])); yaw0 = gaussian_filter1d(yaw0, 1.5); yaw0 -= 2 * np.pi * np.round(yaw0[0] / 2 / np.pi)
    f0 = 2100.; mid = X2[:, [23, 24], :2].mean(1); H = np.percentile(X2[:, [29, 30], 1].max(1) - X2[:, [7, 8], 1].mean(1), 50); z0 = f0 * 1.46 / H; g = torch.Generator().manual_seed(seed)
    p = dict(yaw=T_(yaw0), pos=T_(np.c_[(mid[:, 0] - w_ / 2) / f0 * z0, np.full(F, REST[0, 1]), np.zeros(F)]), hip=torch.zeros(F, 3), back=torch.zeros(F, 3), head=torch.zeros(F, 3), neck=torch.zeros(F, 2), rib=torch.zeros(F, 3), clav=torch.zeros(F, 2, 2), ua=torch.zeros(F, 2, 3), el=torch.full((F, 2), .2), hand=torch.zeros(F, 2, 3), th=torch.zeros(F, 2, 3), kn=torch.full((F, 2), .1), ft=torch.zeros(F, 2, 3)); p = {k: v.clone().requires_grad_() for k, v in p.items()}
    cam = torch.tensor([np.log(f0), DOWN, 1.0 + DOWN * z0, z0], dtype=D).requires_grad_(); own = np.load(W + 'mass.npz'); BACK, COLL = T_([float(own['back']), 0, 0]), T_(np.stack([own['collar'], -own['collar']])); off = torch.zeros(len(IDS), 3).requires_grad_(); ho = torch.zeros(3)   # (lens, how far it looks down, how high it stands, how far off; how the finders' places lie off the joints; how the finder's face lies to her head)
    # a foot that stands: told by how little its places move on the picture
    st = np.zeros((F, 2, 2))
    for s in (0, 1):
        for k, j in enumerate((29 + s, 31 + s)): v = np.linalg.norm(np.gradient(gaussian_filter1d(X2[:, j, :2], 1.2, axis=0), axis=0), axis=1); st[:, s, k] = np.exp(-(v / 1.5) ** 2)
    st = T_(st[:, :, [0, 1, 1]]); sole = [[T_(mir(q, s) - REST[FT[s]]) for q in SOLE] for s in (0, 1)]; hz = np.load(W + 'hems_%s.npz' % film); _hd = np.nan_to_num(np.abs(hz['c'][:, 0, 0] - hz['c'][:, 1, 0]), nan=0.); hok = T_(hz['ok'].astype(float) * np.clip((_hd - 49) / 8, 0, 1)[:, None]);   # (where the trouser ends touch, what was read there is neither's middle)
    hx_ = T_(np.nan_to_num(gaussian_filter1d(np.where(hz['ok'], hz['c'][:, :, 0], np.nan_to_num(np.nanmedian(hz['c'][:, :, 0], axis=0))), .6, axis=0))); hem = [T_(mir(HEM, s) - REST[SH[s]]) for s in (0, 1)]
    dirs = [(11, 13), (13, 15), (12, 14), (14, 16), (23, 25), (25, 27), (24, 26), (26, 28), (24, 23), (12, 11)]; at = {j: i for i, j in enumerate(IDS)}; hub = lambda e, d_: torch.where(e < d_, e * e / (2 * d_), e - d_ / 2) * 2
    def lens(P):
        fo, pi_, y_, zc = torch.exp(cam[0]), cam[1], cam[2], cam[3]; q = P - torch.stack([torch.zeros(()), y_, zc]); c, s = torch.cos(pi_), torch.sin(pi_); y, z = c * q[..., 1] - s * q[..., 2], s * q[..., 1] + c * q[..., 2]; z = -z; return torch.stack([w_ / 2 + fo * q[..., 0] / z, h_ / 2 - fo * y / z], -1), fo / z
    WIDE_ = T_([6. if i in (25, 26, 27, 28) else 2. for i in IDS])   # (a knee or an ankle far from where it is seen is no slip of the finder's)
    LEG2 = T_([.2 if i in (23, 24) else .12 if i in (25, 26, 27, 28) else .5 if i > 28 else .15 if i in (11, 12) else .3 if i in (13, 14) else 1. for i in IDS])   # (what the outlines tell better)
    firm = torch.minimum(st[:, :, 0], st[:, :, 1]); first = {k: T_(v) for k, v in stance(START[film]).items()} if film in START else {}; w0 = T_(np.clip((16 - np.arange(F)) / 6, 0, 1))
    def loss(st_, laid=False):
        G, P, L = chain(p); PL = torch.stack([P[b] + torch.einsum('fab,b->fa', G[b], LP[i] + off[i]) for i, b in enumerate(LB)], 1); xy, k = lens(PL); e = torch.linalg.norm(xy - x2 + 1e-6, dim=-1) / k.detach(); o = {}
        # (a raised arm takes the finder's shoulder with it: then it says little)
        up = torch.ones_like(e)
        for s in (0, 1): el_ = ((P[FA[s]] - P[UA[s]])[:, 1] / .217).detach(); q_ = torch.clamp((el_ + .1) / .7, 0, 1); up[:, at[11 + s]] = 1 - .85 * q_ * q_ * (3 - 2 * q_)
        o['2d'] = (hub(e / .015, WIDE_) * vz * up * T_([.5 if i in (17, 18, 19, 20, 21, 22) else .7 if i < 11 else .12 if i in (29, 30) else 5. if i in (25, 26) else 3. if i in (27, 28) else 1. for i in IDS]) * (LEG2 if laid else 1.)).sum(1).mean() * (1. if st_ else .25); hl_ = 0.
        for s in (0, 1): xy_, k_ = lens(P[SH[s]] + torch.einsum('fab,b->fa', G[SH[s]], hem[s])); hl_ = hl_ + (hub((xy_[:, 0] - hx_[:, s]).abs() / k_.detach() / .006, 2.0) * hok[:, s]).mean()
        o['hem'] = hl_ * (0. if laid else 1.5 if st_ else .3)
        c, s_ = torch.cos(cam[1]), torch.sin(cam[1]); Rc = torch.stack([torch.stack([torch.ones(()), 0 * c, 0 * c]), torch.stack([0 * c, c, s_]), torch.stack([0 * c, -s_, c])])   # (from the lens' axes to the room's)
        e3 = 0.
        for a, b in dirs: v = PL[:, at[b]] - PL[:, at[a]]; v = v / torch.linalg.norm(v, dim=-1, keepdim=True); q = wd[:, b] - wd[:, a]; q = q / torch.linalg.norm(q, dim=-1, keepdim=True); q = q @ Rc.T; e3 = e3 + (hub(torch.linalg.norm(v - q + 1e-6, dim=-1) / .25, 1.5) * torch.minimum(T_(vis[:, a]), T_(vis[:, b]))).mean() * ((.15 if laid else .5) if a in (23, 24, 25, 26) and b in (25, 26, 27, 28) else .3 if laid and a == 24 else 1.)
        o['3d'] = e3 * (.5 if st_ else 4.)
        c_h, k_h = lens(P[5]); fo_ = torch.exp(cam[0]).detach(); lens0 = {'v1': 2076., 'v3': 2044.}[film]; aim = torch.stack([w_ / 2 + lens0 * hj[:, 0], h_ / 2 - lens0 * hj[:, 1]], 1); o['head'] = (((G[5] - Rc @ FR) ** 2).sum((1, 2)) * fw).mean() / .05 ** 2 * .5 + (hub(torch.linalg.norm(c_h - aim + 1e-6, dim=-1) / k_h.detach() / .010, 2.) * fw).mean() * 8.
        hl = 0.
        for s in (0, 1):
            m5 = [T_(REST[HA[s]] * 0)] + [T_(REST[HA[s] + k_] - REST[HA[s]]) for k_ in (4, 7, 10, 13)]; q = torch.stack([P[HA[s]] + torch.einsum('fab,b->fa', G[HA[s]], m) for m in m5], 1); xy, k = lens(q); rel = (xy - xy[:, :1]) - (hx[:, s] - hx[:, s, :1]); e = torch.linalg.norm(rel[:, 1:] + 1e-6, dim=-1) / k[:, 1:].detach(); e0 = torch.linalg.norm(xy[:, 0] - hx[:, s, 0] + 1e-6, dim=-1) / k[:, 0].detach(); hl = hl + (hub(e / .010, 2.).sum(1) * torch.clamp(hwt[:, s] * 3, 0, 1) * .5 + hub(e0 / .014, 2.) * (hwt[:, s] > 0) * .5 + ((G[HA[s]] - Rc @ hR[:, s]) ** 2).sum((1, 2)) / .35 ** 2 * hwt[:, s] ** 2 * .6).mean()
        o['hand'] = hl * (1. if st_ else .4)
        # her feet: on the ground where they stand, never under it, still while they stand
        fl = 0.
        for s in (0, 1):
            q = torch.stack([P[FT[s]] + torch.einsum('fab,b->fa', G[FT[s]], m) for m in sole[s]], 1); c_ = st[:, s]; fl = fl + (hub(q[..., 1].abs() / .006, 1.) * 2 * c_ * T_([.10, .6, .6]) + (torch.clamp(-q[..., 1], min=0) / .004) ** 2).sum(1).mean() + (((q[1:] - q[:-1]) / .004) ** 2).sum(-1).mul(torch.minimum(c_[1:], c_[:-1])).sum(1).mean() * .5
        o['feet'] = fl * (1. if st_ else .1); off_, k_ = poise(G, P, firm); o['poise'] = (hub(torch.clamp(off_ - .015, min=0) / .025, 2.) * k_).mean() * 3.   # (upright: her weight over the feet that stand)
        # no jump faster than a body moves
        dd = lambda a, k_: (((a[2:] - 2 * a[1:-1] + a[:-2]) / k_) ** 2).sum(tuple(range(1, a.ndim))).mean(); o['smooth'] = dd(p['yaw'], .030) + dd(p['pos'], .0120) + dd(p['hip'], .026) + dd(p['back'], .026) + dd(p['neck'], .036) + dd(p['rib'], .045) + dd(p['head'], .035) + dd(p['clav'], .034) + dd(p['ua'], .055) + dd(p['el'], .055) + dd(p['hand'], .10) + dd(p['th'], .060) + dd(p['kn'], .080) + dd(p['ft'], .070)
        pr = lambda a, k_: ((a / k_) ** 2).sum(tuple(range(1, a.ndim))).mean(); lim = lambda a, lo, hi: ((torch.clamp(lo - a, min=0) + torch.clamp(a - hi, min=0)) ** 2).sum(tuple(range(1, a.ndim))).mean() * 400
        o['near'] = pr(p['hip'] * T_([2., 1, 1]), .22) + pr((p['back'] - BACK) * T_([2.4, .8, 1]), .28) + pr(p['head'], .55) + pr(p['neck'] * T_([1.4, 1.]), .22) + pr(p['rib'] * T_([1.6, 1.3, 1.]), .24) + pr(p['clav'] - COLL, .17) + pr(p['ua'], 1.6) + pr(p['hand'], .75) + pr(p['th'], 1.0) + pr(p['ft'] * T_([1., .55, 1.]), .45) + pr(p['th'][..., 1:2] - 0., 1.0)
        o['joint'] = lim(p['el'], -BENT[0] + .06, 2.05) + lim(p['kn'], -.03, 2.3) + lim(p['hand'], -1.25, 1.25) + ((off / SOFT[:, None]) ** 2).sum() * .15 + ((cam[0] - np.log(f0)) / .25) ** 2 + ((cam[1] - DOWN) / .15) ** 2
        if first: o['first'] = sum(((((p[k] - v) / .05) ** 2).reshape(F, -1).mean(1) * w0).sum() for k, v in first.items()) / F * 4.
        return o, (G, P, L, PL)
    t0 = time.time()
    for st_, n in enumerate(its):
        opt = torch.optim.Adam([{'params': [v for k, v in p.items() if k != 'pos'], 'lr': .03}, {'params': [p['pos'], cam], 'lr': .006}, {'params': [off], 'lr': .0015 if st_ else 0.}]); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .002)
        for i in range(n):
            opt.zero_grad(); o, _ = loss(st_); l = sum(o.values()); l.backward(); opt.step(); sch.step()
            if say and (i == 0 or i == n - 1): print(film, st_, i, '%.1f' % float(l), {k: round(float(v), 2) for k, v in o.items()}, '%.0f s' % (time.time() - t0), flush=True)
    if lay:   # the last: hips and legs laid on the suit's own outline, the ends of its legs and its pale seams, shoulders and arms on her bare skin's, her ribs on the suit's edges and tapes (outline.py), the lens as it is
        import outline as OU; ou = OU.Outline(film); fm = ou.film_mask(); cam.requires_grad_(False); ar, ch = OU.Upper(ou), OU.Chest(ou)
        def line(C, x_, G, P): fi, vs, ws, de, to, nn, wt = C; q = vs[:, None] - T_(x_.rest)[None]; Gs = torch.stack([G[b] for b in x_.bones], 1)[fi]; Ps = torch.stack([P[b] for b in x_.bones], 1)[fi]; xy, k = lens((ws[..., None] * (torch.einsum('nbij,nbj->nbi', Gs, q) + Ps)).sum(1) + de); return (hub(((xy - to) * nn).sum(1).abs() / k.detach() / .005, 3.) * wt).sum() / F * 20.
        for r_ in range(lay + 1):
            with torch.no_grad(): G, P, _ = chain(p)
            now = ({b: v.detach().numpy().astype(float) for b, v in G.items()}, {b: v.detach().numpy().astype(float) for b, v in P.items()}, cam.detach().numpy().astype(float), 34. - 18. * min(r_ / 6., 1.)); C, mk = ou.meet(*now); C2 = ar.meet(*now)[0]; C3 = ch.meet(*now)[0]; sh = OU.shared(mk, fm, [q[5] for q in ou.see]); print(film, 'round', r_, 'the suit below the ribs shared with the film %.1f %%, least %.1f %% (frame %d)' % (sh.mean() * 100, sh.min() * 100, sh.argmin()), 'places', len(C[0]), '%.0f s' % (time.time() - t0), flush=True)
            if r_ == lay: break
            C, C2, C3 = ([torch.as_tensor(c[0].astype(np.int64))] + [T_(a) for a in c[1:]] for c in (C, C2, C3)); opt = torch.optim.Adam([{'params': [v for k, v in p.items() if k != 'pos'], 'lr': .008}, {'params': [p['pos']], 'lr': .0015}]); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, 45, .001)
            for i in range(45):
                opt.zero_grad(); o, (G, P, L, PL) = loss(1, True); o['line'] = line(C, ou, G, P); o['arms'] = line(C2, ar, G, P); o['ribs'] = line(C3, ch, G, P); l = sum(o.values()); l.backward(); opt.step(); sch.step()
            print('    ', {k: round(float(v), 2) for k, v in o.items()}, flush=True)
    with torch.no_grad(): o, (G, P, L, PL) = loss(1, bool(lay)); xy, k = lens(PL); e = (torch.linalg.norm(xy - x2, dim=-1)).numpy()
    print(film, 'off by (picture dots, median)', {i: round(float(np.median(e[:, j])), 1) for j, i in enumerate(IDS)}, 'lens %.0f, down %.1f deg, high %.2f, off %.2f' % (float(torch.exp(cam[0])), np.degrees(float(cam[1])), float(cam[2]), float(cam[3])))
    return dict(p={k: v.detach().numpy() for k, v in p.items()}, cam=cam.detach().numpy(), G={b: v.detach().numpy() for b, v in G.items()}, P={b: v.detach().numpy() for b, v in P.items()}, xy=xy.detach().numpy(), stand=st.numpy(), off=off.detach().numpy(), fing=fing, size=(w_, h_), f=f)
def steady(R_, t, ok, er):
    """the head's turns with the finder's leaps taken out"""
    from scipy.spatial.transform import Rotation as Ro; F = len(ok); ok = ok & (np.nan_to_num(er, nan=99.) < 4.); R_, t = R_.copy(), t.copy(); q = R_.copy(); keep = ok.copy()
    for i in range(F):
        if not ok[i]: continue
        k = [j for j in range(max(i - 3, 0), min(i + 4, F)) if ok[j]]
        if len(k) < 3: keep[i] = False; continue
        m = Ro.from_matrix(R_[k]).mean(); d = [(m.inv() * Ro.from_matrix(R_[j])).magnitude() for j in k]; w = np.exp(-(np.array(d) / (np.median(d) + .02)) ** 2) * np.exp(-((np.array(k) - i) / 1.2) ** 2); m = Ro.from_matrix(R_[k]).mean(w); keep[i] = (m.inv() * Ro.from_matrix(R_[i])).magnitude() < .12; q[i] = m.as_matrix()
    return keep, q, t
def fingers(b, R_, s):
    """how far each finger's three joints are bent, from where they lie at rest (radians): the hand's own 21 places in the palm's axes"""
    q = (b - b[0]) @ R_; o = np.zeros((5, 3)); r = REST[HA[s]:HA[s] + 16]
    for k in range(5):
        ax = CURL[s][k]; ch = [0, 1, 2, 3, 4] if k == 0 else [0] + [1 + 4 * k + j for j in range(4)]; rs = [r[0], *r[1 + 3 * k:4 + 3 * k]]; sg = [q[ch[j + 1]] - q[ch[j]] for j in range(4)]; rg = [rs[j + 1] - rs[j] for j in range(3)]; rg.append(rg[-1])
        ang = lambda a, c: np.arctan2(np.cross(a, c) @ ax, a @ c - (a @ ax) * (c @ ax))
        o[k, 0] = ang(rg[1], sg[1]); o[k, 1] = ang(sg[1], sg[2]) - ang(rg[1], rg[2]); o[k, 2] = ang(sg[2], sg[3]) - ang(rg[2], rg[3])
    return o
if __name__ == '__main__':
    for n in sys.argv[1:] or ('v1', 'v3'): pickle.dump(fit(n), open(W + 'mo_%s.pkl' % n, 'wb'))
