"""Her body put to the owner's eight pictures at once: MakeHuman's woman (CC0) with how much of each of its own targets she has,
   each joint turned (once a picture) and each picture's camera, so that what the finders saw (joints, face, hands) and her outline
   fall where they are there. What is still off is taken up by the skin itself, smoothly (skin.py). -> w/fit.npz"""
import sys, time, pickle, numpy as np, torch, cv2
from scipy.optimize import minimize
from scipy.spatial import cKDTree
import base as B, ras as R
from place import *
torch.set_num_threads(4); DT = torch.float64; JI, JN, PAR, NJ, NV = B.JI, B.JN, B.PAR, B.NJ, B.NV; m = B.m
VW = 'abcdefgh'; NW = len(VW)
LOOK = {m + 'asian-female-young': .75, m + 'caucasian-female-young': .25, m + 'universal-female-young-averagemuscle-averageweight': 1.}
AV = m + 'universal-female-young-averagemuscle-averageweight'
S2 = lambda n: ({'%s/l-%s' % tuple(n.split('/')): 1., '%s/r-%s' % tuple(n.split('/')): 1.})
def P2(n, a='incr', b='decr', side=False): f = S2 if side else (lambda q: {q: 1.}); return f(n + '-' + a), f(n + '-' + b)
br = 'breast/female-young-averagemuscle-averageweight-'
TG = [  # (name, more of it, less of it, how far it is likely to go)
    ('muscle', {m + 'universal-female-young-maxmuscle-averageweight': 1., AV: -1.}, {m + 'universal-female-young-minmuscle-averageweight': 1., AV: -1.}, .5), ('weight', {m + 'universal-female-young-averagemuscle-maxweight': 1., AV: -1.}, {m + 'universal-female-young-averagemuscle-minweight': 1., AV: -1.}, .5),
    ('cup', {br + 'maxcup-averagefirmness': 1.}, {br + 'mincup-averagefirmness': 1.}, .6), ('firm', {br + 'averagecup-maxfirmness': 1.}, {br + 'averagecup-minfirmness': 1.}, .6), *[(n.split('/')[1], *P2(n, a, b, sd), k) for n, a, b, sd, k in [
        ('breast/breast-dist', 'incr', 'decr', 0, .5), ('breast/breast-trans', 'up', 'down', 0, .5), ('breast/breast-point', 'incr', 'decr', 0, .4), ('breast/breast-volume-vert', 'up', 'down', 0, .4), ('buttocks/buttocks-volume', 'incr', 'decr', 0, .8),
        ('hip/hip-scale-horiz', 'incr', 'decr', 0, .7), ('hip/hip-scale-depth', 'incr', 'decr', 0, .6), ('hip/hip-scale-vert', 'incr', 'decr', 0, .5), ('hip/hip-trans', 'forward', 'backward', 0, .4), ('hip/hip-trans', 'up', 'down', 0, .4), ('hip/hip-waist', 'up', 'down', 0, .6),
        ('stomach/stomach-tone', 'incr', 'decr', 0, .5), ('stomach/stomach-pregnant', 'incr', 'decr', 0, .25), ('pelvis/pelvis-tone', 'incr', 'decr', 0, .5), ('torso/torso-scale-depth', 'incr', 'decr', 0, .6), ('torso/torso-scale-horiz', 'incr', 'decr', 0, .6), ('torso/torso-scale-vert', 'incr', 'decr', 0, .6), ('torso/torso-vshape', 'incr', 'decr', 0, .6),
        ('torso/torso-muscle-dorsi', 'incr', 'decr', 0, .5), ('torso/torso-trans', 'forward', 'backward', 0, .4), ('neck/neck-scale-depth', 'incr', 'decr', 0, .5), ('neck/neck-scale-horiz', 'incr', 'decr', 0, .5), ('neck/neck-scale-vert', 'incr', 'decr', 0, .6), ('neck/neck-trans', 'forward', 'backward', 0, .4), ('neck/neck-back-scale-depth', 'incr', 'decr', 0, .4),
        ('head/head-scale-depth', 'incr', 'decr', 0, .5), ('head/head-scale-horiz', 'incr', 'decr', 0, .5), ('head/head-scale-vert', 'incr', 'decr', 0, .5), ('head/head-fat', 'incr', 'decr', 0, .4), ('chin/chin-height', 'incr', 'decr', 0, .4), ('chin/chin-width', 'incr', 'decr', 0, .4), ('head/head-oval', None, None, 0, .5), ('head/head-round', None, None, 0, .5), ('head/head-triangular', None, None, 0, .4), ('head/head-invertedtriangular', None, None, 0, .4),
        *[('armslegs/' + q, 'incr', 'decr', 1, k) for q, k in (('upperarm-fat', .5), ('upperarm-muscle', .5), ('upperarm-shoulder-muscle', .5), ('upperarm-scale-depth', .5), ('upperarm-scale-horiz', .5), ('upperarm-scale-vert', .7), ('lowerarm-fat', .5), ('lowerarm-muscle', .5), ('lowerarm-scale-depth', .5), ('lowerarm-scale-horiz', .5), ('lowerarm-scale-vert', .7), ('hand-scale', .6), ('hand-fingers-length', .5), ('hand-fingers-diameter', .5),
            ('upperleg-fat', .6), ('upperleg-muscle', .5), ('upperleg-scale-depth', .5), ('upperleg-scale-horiz', .6), ('upperleg-scale-vert', .5), ('lowerleg-fat', .5), ('lowerleg-muscle', .5), ('lowerleg-scale-depth', .5), ('lowerleg-scale-horiz', .5), ('lowerleg-scale-vert', .5), ('leg-valgus', .5), ('foot-scale', .4))],
        ('armslegs/upperlegs-height', 'incr', 'decr', 0, .8), ('armslegs/lowerlegs-height', 'incr', 'decr', 0, .8)] if a]]
for n in ('oval', 'round', 'triangular', 'invertedtriangular'): TG.append(('head-' + n, {'head/head-' + n: 1.}, {'head/head-' + n: -.5}, .5))
NT = len(TG); V0 = B.raw(LOOK); BP = np.stack([B.move(t[1]) for t in TG]); BM = np.stack([B.move(t[2]) for t in TG]); JM = B.jrows(); WJ = B.weights(8)
J0 = torch.tensor(JM @ V0); JP = torch.tensor(np.stack([JM @ b for b in BP])); JQ = torch.tensor(np.stack([JM @ b for b in BM])); SG = torch.tensor([t[3] for t in TG], dtype=DT)
F4 = B.read()[2][B.read()[4]['body']]; F = B.tri(F4); C0 = np.array([0, -.05, .02])   # (what the cameras turn about)
def rods(v):
    """(…, 3) -> (…, 3, 3)"""
    t2 = (v * v).sum(-1) + 1e-16; t = t2.sqrt(); z = torch.zeros_like(t); K = torch.stack([z, -v[..., 2], v[..., 1], v[..., 2], z, -v[..., 0], -v[..., 1], v[..., 0], z], -1).reshape(v.shape[:-1] + (3, 3)); a = (torch.sin(t) / t)[..., None, None]; b = ((1 - torch.cos(t)) / t2)[..., None, None]; return torch.eye(3, dtype=DT) + a * K + b * (K @ K)
def split(p): i = NT; j = i + NW * NJ * 3; return p[:i], p[i:j].reshape(NW, NJ, 3), p[j:j + NW * 7].reshape(NW, 7)   # (shape; turns; each picture's: turn 3, place 3, log lens)
def sides(x): r = torch.sqrt(x * x + 1e-4); return (r + x) / 2, (r - x) / 2   # (more of it, less of it: smooth at nought, so that it can leave it)
def shape_of(x, ix): a, b = sides(x); return torch.tensor(V0[ix]) + torch.einsum('t,tvk->vk', a, torch.tensor(BP[:, ix])) + torch.einsum('t,tvk->vk', b, torch.tensor(BM[:, ix]))
def joints_of(x): a, b = sides(x); return J0 + torch.einsum('t,tjk->jk', a, JP) + torch.einsum('t,tjk->jk', b, JQ)
def chain(th, Q):
    """th (views, joints, 3) -> each joint's turn and shift: x -> G x + T"""
    r = rods(th); G, P = [None] * NJ, [None] * NJ; G[0] = r[:, 0]; P[0] = Q[0][None].expand(len(th), 3)
    for i in range(1, NJ): p = PAR[i]; G[i] = G[p] @ r[:, i]; P[i] = P[p] + torch.einsum('vab,b->va', G[p], Q[i] - Q[p])
    G, P = torch.stack(G, 1), torch.stack(P, 1); return G, P - torch.einsum('vjab,jb->vja', G, Q)
def see(c, X):
    """a picture's camera on points (n,3) -> pixels"""
    q = (X - torch.tensor(C0)) @ rods(c[:3]).T + c[3:6]; f = torch.exp(c[6]); z = -q[:, 2]; return torch.stack([750. + f * q[:, 0] / z, 1000. - f * q[:, 1] / z], 1)
def see_np(c, X): q = (X - C0) @ rods(torch.tensor(c[:3])).numpy().T + c[3:6]; f = np.exp(c[6]); z = -q[:, 2]; return np.c_[750. + f * q[:, 0] / z, 1000. - f * q[:, 1] / z, z]
# ---- what the finders saw
MP = pickle.load(open(W + 'mp.pkl', 'rb')); FM = np.load(W + 'facemarks.npz'); FI, FS, FOK, FSD = FM['I'], FM['S'], FM['ok'], FM['sd']
PJ = [(11, 'ua.L', 12), (12, 'ua.R', 12), (13, 'fa.L', 12), (14, 'fa.R', 12), (23, 'th.L', 22), (24, 'th.R', 22), (25, 'sh.L', 14), (26, 'sh.R', 14), (27, 'ft.L', 12), (28, 'ft.R', 12)]
HJ = [(0, 'hand'), (1, 'f11'), (2, 'f12'), (3, 'f13'), (5, 'f21'), (6, 'f22'), (7, 'f23'), (9, 'f31'), (10, 'f32'), (11, 'f33'), (13, 'f41'), (14, 'f42'), (15, 'f43'), (17, 'f51'), (18, 'f52'), (19, 'f53')]
MJ, MQ, MSG = [], [], []; HF = {}
for k in VW:
    d = MP[k]; a, q, s = [], [], []
    for i, n, sg in PJ:
        if k == 'f' and n.endswith('.R') and n[:2] in ('ua', 'fa'): sg *= 3
        a.append(JI[n]); q.append(d['pose'][i, :2]); s.append(sg / max(d['pose'][i, 3], .3))
    seen = {}
    for wi, side, sc, L, Wd in d['hands']:
        S_ = '.L' if wi == 15 else '.R'
        if k == 'f' and wi == 16: continue
        seen[S_] = 1
        for i, n in HJ: a.append(JI[n + S_]); q.append(L[i, :2]); s.append(9. if i == 0 else 11.)
    for wi, S_ in ((15, '.L'), (16, '.R')):
        if S_ not in seen: a.append(JI['hand' + S_]); q.append(d['pose'][wi, :2]); s.append(18.)
    MJ.append(torch.tensor(a)); MQ.append(torch.tensor(np.array(q))); MSG.append(torch.tensor(np.array(s, float)))
    if 'face' in d:
        sel = np.flatnonzero(FOK & (np.arange(478) < 468) & (FSD < .003))[::3]; HF[k] = (FI[sel], torch.tensor(FS[sel]), torch.tensor(d['face'][sel, :2]))
EYE = [np.unique(B.read()[2][B.read()[4]['helper-%s-eye' % q]]) for q in 'lr']; EARV = [B.target('ears/%s-ear-scale-incr' % q)[0] for q in 'lr']
def hub(r, k): a = r.abs(); return torch.where(a < k, .5 * r * r, k * (a - .5 * k))
PW = np.full(NJ, 6.0)
for n in ('ua', 'fa', 'hand', 'th', 'sh', 'ft'):
    for s in ('.L', '.R'): PW[JI[n + s]] = .6
for n in ('fat.L', 'fat.R'): PW[JI[n]] = 3.
for i, n in enumerate(JN):
    if n[0] == 'f' and n[1] in '12345': PW[i] = 1.5
PW[JI['head']] = 2.; PW[JI['hips']] = 1e3; PW[JI['toe.L']] = PW[JI['toe.R']] = 20; PW = torch.tensor(PW)[None, :, None]
WJT = torch.tensor(WJ)
def put(k, ix, x, G, T, D):
    Y = shape_of(x, ix)
    if D is not None: Y = Y + D[ix]
    w = WJT[ix]; return torch.einsum('vj,vja->va', w, torch.einsum('jab,vb->vja', G[k], Y) + T[k][None])
C_REF = None
def loss(p, con, D=None, wm=1.0):
    x, th, cs = split(p); Q = joints_of(x)
    if D is not None: D = torch.tensor(np.vstack([D, np.zeros((len(V0) - len(D), 3))])); Q = Q + torch.tensor(JM) @ D if False else Q + torch.tensor(JM @ D.numpy())
    G, T = chain(th, Q); E = .8 * (PW * th ** 2).sum() + 1.0 * ((x / SG) ** 2).sum() + 4 * ((cs[:, 6] - LF) ** 2 / .12 ** 2).sum()
    for k, v in enumerate(VW):
        P = torch.einsum('nab,nb->na', G[k][MJ[k]], Q[MJ[k]]) + T[k][MJ[k]]; r = (see(cs[k], P) - MQ[k]) / MSG[k][:, None]; E = E + wm * hub(r, 2.).sum()
        if v in HF:
            i, s, q = HF[v]; X = (put(k, i.reshape(-1), x, G, T, D).reshape(-1, 3, 3) * s[..., None]).sum(1); E = E + .06 * hub((see(cs[k], X) - q) / 4., 3.).sum()
        else:   # (from behind and from her side: her eyes' and ears' places, roughly)
            for i, ix, sg in ((2, EYE[0], 26.), (5, EYE[1], 26.), (7, EARV[0], 24.), (8, EARV[1], 24.)): E = E + hub((see(cs[k], put(k, ix[::6], x, G, T, D).mean(0)[None])[0] - torch.tensor(MP[v]['pose'][i, :2])) / sg, 1.5).sum()
        if con is not None:
            ci, cb, ct, cn, cw = con[k]
            if len(ci): X = (put(k, ci.reshape(-1), x, G, T, D).reshape(-1, 3, 3) * cb[..., None]).sum(1); E = E + .05 * (cw * hub(((see(cs[k], X) - ct) * cn).sum(1) / 2.5, 6.)).sum()
    return E
def full(p, k, D=None):
    x, th, cs = split(torch.tensor(p)); Q = joints_of(x) + (torch.tensor(JM @ np.vstack([D, np.zeros((len(V0) - len(D), 3))])) if D is not None else 0); G, T = chain(th[k:k + 1], Q); return put(0, np.arange(len(V0)), x, G, T, None if D is None else torch.tensor(np.vstack([D, np.zeros((len(V0) - len(D), 3))]))).numpy()
def solve(p, con, it, say='', wm=1.0, D=None):
    t = time.time(); con = None if con is None else [tuple(torch.tensor(np.asarray(a)) if i else a for i, a in enumerate(c)) for c in con]
    def f(q): q = torch.tensor(q, requires_grad=True); E = loss(q, con, D, wm); E.backward(); return float(E.detach()), q.grad.numpy()
    r = minimize(f, p, jac=True, method='L-BFGS-B', options={'maxiter': it, 'maxcor': 25, 'maxls': 30}); print(say, 'loss %.1f after %d, %.0f s' % (r.fun, r.nit, time.time() - t), flush=True); return r.x
# ---- the outlines
LAB = {v: cv2.copyMakeBorder(q, 0, 2000 - q.shape[0], 0, 1500 - q.shape[1], cv2.BORDER_REPLICATE) for v in VW for q in [cv2.imread(W + 'lab_%s.png' % v, 0)]}
def norm_of(mask, P):
    g = cv2.GaussianBlur(mask.astype(np.float32), (0, 0), 3); gx = cv2.Sobel(g, cv2.CV_32F, 1, 0); gy = cv2.Sobel(g, cv2.CV_32F, 0, 1); n = -np.c_[gx[P[:, 1], P[:, 0]], gy[P[:, 1], P[:, 0]]]; return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
def rim(mask, against):
    """the points of a mask's edge that border on `against`, and the way out at each"""
    e = (mask > 0) & (cv2.dilate(against.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0); y, x = np.nonzero(e); P = np.c_[x, y]; return P.astype(float), norm_of(mask, P)
PIC_E = {}
for v in VW:
    L = LAB[v]; body = (L == 1) | (L == 2); hair = cv2.dilate(((L == 3) | (L == 4)).astype(np.uint8), np.ones((13, 13), np.uint8)) > 0; out_ = [rim(body, L == 0), rim(L == 2, L == 1)]; q = []
    for P, n in out_: ok = ~hair[P[:, 1].astype(int), P[:, 0].astype(int)] & (P[:, 0] > 4) & (P[:, 0] < 1495) & (P[:, 1] > 4) & (P[:, 1] < 1995); q.append((P[ok], n[ok]))
    PIC_E[v] = q
OWN = WJ[:NV].argmax(1); ARM = np.array([JN[i][:2] in ('ua', 'fa') or JN[i][:4] == 'hand' or (JN[i][0] == 'f' and JN[i][1] in '12345') for i in OWN]); FOOT = np.array([JN[i][:2] in ('ft', 'to') for i in OWN])
def contour(p, far, D=None, n=900, seed=0, only=None):
    o, bad = [], []
    for k, v in enumerate(VW):
        X = full(p, k, D); P = see_np(split(p)[2][k], X[:NV]); H = P.copy(); H[:, :2] *= .5; tid, zb, bc = R.raster(H, F, 750, 1000); mk = tid >= 0; fa = F[np.where(mk, tid, 0)]; arm = mk & (ARM[fa].mean(2) > .5); rg = np.random.default_rng(seed + k); I, S_, T_, N_, W_ = [], [], [], [], []
        zfar = cv2.dilate(np.where(mk, zb, 9.), np.ones((3, 3))) - zb
        for j, (a, b) in enumerate(((mk, ~mk), (arm, mk & ~arm))):
            q, nn = rim(a, b); q = q.astype(int); ok = a[q[:, 1], q[:, 0]]
            if j == 1: ok &= zfar[q[:, 1], q[:, 0]] > .012
            q, nn = q[ok], nn[ok]; E, En = PIC_E[v][j]
            if len(q) < 5 or len(E) < 5: continue
            sel = rg.permutation(len(q))[:n if j == 0 else n // 3]; q, nn = q[sel], nn[sel]; ti = tid[q[:, 1], q[:, 0]]; w = bc[q[:, 1], q[:, 0]]; w = np.c_[w, 1 - w.sum(1)]; ft = FOOT[F[ti]].mean(1) < .3; d, i = cKDTree(np.c_[E, En * 45]).query(np.c_[q * 2., nn * 45]); t, tn = E[i], En[i]; ok = ft & (np.linalg.norm(t - q * 2, axis=1) < far) & ((tn * nn).sum(1) > .6)
            bad.append(np.abs(((t - q * 2) * tn).sum(1))[ok].mean() if ok.any() else np.nan); I.append(F[ti[ok]]); S_.append(w[ok]); T_.append(t[ok]); N_.append(tn[ok]); W_.append(np.full(ok.sum(), 1. if j == 0 else 1.))
        o.append((np.concatenate(I), np.concatenate(S_), np.concatenate(T_), np.concatenate(N_), np.concatenate(W_)))
    print('outline off by', np.round(bad, 1), 'px', flush=True); return o
AZ = {'a': (-32, 0, 0), 'b': (160, -22, 0), 'c': (0, 48, 0), 'd': (0, 22, 0), 'e': (0, -20, 0), 'f': (-90, 0, 0), 'g': (0, 2, 0), 'h': (180, 0, 0)}; LF = torch.tensor(np.log([3200, 1900, 1900, 2400, 1900, 3600, 3400, 3400]))
def start():
    """each camera put roughly by hand and by what the finder saw"""
    p = np.zeros(NT + NW * NJ * 3 + NW * 7); cs = split(p)[2]; Q = JM @ V0
    for k, v in enumerate(VW):
        a, e, r = np.radians(AZ[v]); Ry = B.about([0, 1, 0], a); Rx = B.about([1, 0, 0], e); M_ = Rx @ Ry; import scipy.spatial.transform as st; cs[k, :3] = st.Rotation.from_matrix(M_).as_rotvec(); i = MJ[k].numpy(); q = MQ[k].numpy(); keep = [j for j in range(len(i)) if JN[i[j]][:2] in ('ua', 'th', 'sh', 'ft') and not JN[i[j]].startswith('fa')]
        best = None; f = float(torch.exp(LF[k])); X = (Q[i[keep]] - C0) @ M_.T; span = np.linalg.norm(q[keep].max(0) - q[keep].min(0)); d = f * np.linalg.norm((X.max(0) - X.min(0))[:2]) / span
        def res(t): z = -(X[:, 2] + t[2]); return np.r_[750 + f * (X[:, 0] + t[0]) / z - q[keep][:, 0], 1000 - f * (X[:, 1] + t[1]) / z - q[keep][:, 1]]
        from scipy.optimize import least_squares; s = least_squares(res, [0, 0, -d]); cs[k, 3:6] = s.x; cs[k, 6] = float(LF[k]); print(v, 'camera off by %.0f px' % np.sqrt((s.fun ** 2).mean()), np.round(s.x, 2))
    return p
SKINV = np.array([JN[i][:2] in ('ua', 'fa', 'ne', 'he') or JN[i][:4] == 'hand' or (JN[i][0] == 'f' and JN[i][1] in '12345') for i in OWN]).astype(float)   # (drawn as skin; the rest as her suit)
def overlay(p, name, D=None, s=.5):
    o = []
    for k, v in enumerate(VW):
        X = full(p, k, D); P = see_np(split(p)[2][k], X[:NV]); tid, zb, bc = R.raster(P, F, 1500, 2000); mk = tid >= 0; N = B.normals(X[:NV], F); f = F[tid[mk]]; b = np.c_[bc[mk], 1 - bc[mk].sum(1)]; n = (N[f] * b[..., None]).sum(1); Rm = rods(torch.tensor(split(p)[2][k][:3])).numpy(); n = n @ Rm.T; l = np.clip(n @ B.unit(np.array([-.4, .6, .7])), 0, 1) * .8 + .2; a = pic(v); g = a.copy(); sk = SKINV[f].mean(1)[:, None]; g[mk] = (a[mk] * .45 + ((np.array([150, 185, 215.]) * sk + np.array([70, 62, 58.]) * (1 - sk)) * l[:, None]) * .55).astype(np.uint8); e = cv2.morphologyEx(mk.astype(np.uint8), cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)) > 0; g[e] = (0, 255, 0)
        x0 = 400 if v != 'x' else 0; o.append(cv2.resize(g[60:1980, 380:1120], None, fx=s, fy=s, interpolation=cv2.INTER_AREA))
    cv2.imwrite(O + name + '.jpg', np.vstack([np.hstack(o[:4]), np.hstack(o[4:])]), [1, 86])
if __name__ == '__main__':
    r0 = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    if r0 == 0: p = start(); p = solve(p, None, 160, "marks"); np.save(W + "fit_p.npy", p)
    else: p = np.load(W + 'fit_p.npy')
    for r in range(r0, r0 + int(sys.argv[2]) if len(sys.argv) > 2 else 0): p = solve(p, contour(p, (90, 70, 55, 45, 35, 30, 25, 22)[min(r, 7)], seed=r * 11), 50, 'round %d' % r, wm=1. if r < 3 else .5); np.save(W + 'fit_p.npy', p)
    contour(p, 30); overlay(p, 'fit1', s=.4); x, th, cs = split(p); print(' '.join('%s %.2f' % (t[0], q) for t, q in zip(TG, x) if abs(q) > .12)); print(np.round(np.exp(cs[:, 6])), np.round(cs[:, 5], 2))
