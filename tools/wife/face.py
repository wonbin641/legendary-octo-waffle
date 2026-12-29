"""Her face put to the pictures that show it (from the front, from above, from below, from half her left; its outline from her left side):
   first with MakeHuman's own targets for a face, each picture's head placed anew, then with the skin itself (as skin.py, both sides alike).
   -> w/head.npz (the body's points at rest, the head done), w/head_pose.npz (each picture's head)"""
import sys, os, time, glob, pickle, numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, torch, cv2
from scipy.optimize import minimize
from scipy.spatial import cKDTree
import base as B, ras as R, fit as T
from place import *
DT = torch.float64; NV = B.NV
p = np.load(W + 'fit_p2.npy'); D0 = np.load(W + 'fit_D.npy'); x0, th0, cs0 = (a.numpy() for a in T.split(torch.tensor(p)))
BODY = T.shape_of(torch.tensor(x0), np.arange(len(T.V0))).numpy(); BODY[:NV] += D0   # (at rest, the head still MakeHuman's; its helpers go with it: eyes, teeth)
FM = np.load(W + 'facemarks.npz'); F2 = pickle.load(open(W + 'face2d.pkl', 'rb')); VF = 'gade'
PAIRS = [('incr', 'decr'), ('up', 'down'), ('in', 'out'), ('forward', 'backward'), ('concave', 'convex'), ('compress', 'uncompress')]
SKIP = ('head/head-trans', 'head/head-angle', 'head/head-age', 'nose/nose-trans-in', 'nose/nose-trans-out', 'mouth/mouth-trans-in', 'mouth/mouth-trans-out', 'head/head-square', 'head/head-rectangular', 'forehead/forehead-nubian', 'chin/chin-triangle', 'ears/ear-shape', 'ears/ear-flap', 'chin/chin-cleft', 'mouth/mouth-dimples')
def names():
    o = {}
    for d in ('head', 'forehead', 'eyebrows', 'eyes', 'nose', 'mouth', 'cheek', 'chin', 'ears'):
        for f in sorted(glob.glob(MH + 'targets/%s/*.target' % d)):
            n = d + '/' + os.path.basename(f)[:-7]
            if '/r-' in n: continue
            side = '/l-' in n; q = n.replace('/l-', '/')
            if any(q.startswith(s) for s in SKIP): continue
            for a, b in PAIRS:
                if n.endswith('-' + a) and os.path.exists(MH + 'targets/' + n[:-len(a)] + b + '.target'): o[q[:-len(a) - 1]] = (n, n[:-len(a)] + b, side); break
            else:
                if not any(n.endswith('-' + b) for _, b in PAIRS): o[q] = (n, None, side)
    return o
NM = names(); KEY = list(NM)
def mv(n, side): return B.move({n: 1.}) + (B.move({n.replace('/l-', '/r-'): 1.}) if side else 0)
FP = np.stack([mv(NM[k][0], NM[k][2]) for k in KEY]); FQ = np.stack([mv(NM[k][1], NM[k][2]) if NM[k][1] else -.4 * FP[i] for i, k in enumerate(KEY)])
EX = ['eyebrows-left-inner-up+eyebrows-right-inner-up', 'eyebrows-left-extern-up+eyebrows-right-extern-up', 'eyebrows-left-down+eyebrows-right-down', 'mouth-pursing', 'mouth-corner-puller', 'mouth-depression', 'eye-left-closure+eye-right-closure', 'eye-left-opened-up+eye-right-opened-up']   # (and how she looks in them)
EP = np.stack([B.move({'expression/units/asian/' + q: 1. for q in e.split('+')}) for e in EX])
BPx = np.concatenate([FP, EP]); BQx = np.concatenate([FQ, -.3 * EP]); NX = len(BPx); print(len(KEY), 'targets of the face')
HB = T.JI['head']
def start_pose():
    """each picture's head as the body's fit has it: x -> R x + t in the camera's own space"""
    Q = T.joints_of(torch.tensor(x0)) + torch.tensor(T.JM @ np.vstack([D0, np.zeros((len(T.V0) - NV, 3))])); G, Tr = T.chain(torch.tensor(th0), Q); o = {}
    for k, v in enumerate(T.VW): Rm = T.rods(torch.tensor(cs0[k][:3])).numpy(); o[v] = (Rm @ G[k, HB].numpy(), Rm @ (Tr[k, HB].numpy() - T.C0) + cs0[k][3:6], np.exp(cs0[k][6]))
    return o
P0 = start_pose(); from scipy.spatial.transform import Rotation as Ro
WHO = [v for v in 'gadef']; q0 = np.concatenate([np.r_[Ro.from_matrix(P0[v][0]).as_rotvec(), P0[v][1]] for v in WHO])
SEL = np.flatnonzero(FM['ok'] & (np.arange(478) < 468) & (FM['sd'] < .004)); I3, S3 = FM['I'][SEL], FM['S'][SEL]; WL = 1 / (1 + (FM['sd'][SEL] / .0012) ** 2)
OVAL = [10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288, 397, 365, 379, 378, 400, 377, 152, 148, 176, 149, 150, 136, 172, 58, 132, 93, 234, 127, 162, 21, 54, 103, 67, 109]; WL[np.isin(SEL, OVAL)] *= .15   # (the face's rim: not a place on the skin, but where it turns away)
_i, _d = B.target('ears/l-ear-trans-up')[:2]; EARS = np.asarray(_i)[np.linalg.norm(_d, axis=1) > .19]; EARS = EARS[EARS < NV]; ear = EARS[np.argsort(BODY[EARS, 1])]; EART, EARB = ear[-6:], ear[:6]
_k = lambda i: (FM['I'][i], FM['S'][i]); _e = lambda v, n=3: (v[-n:] if v is EART else v[:n], np.ones(n) / n); EARK = EARS[np.argsort(BODY[EARS, 2])][:3]
FMK = [(_k(263), (681., 284.), 1.5), (_k(291), (667., 362.), 1.5), (_k(4), (631.5, 328.), 2.), (_k(2), (646., 343.), 2.), (_k(0), (646., 353.), 2.), (_k(13), (652., 364.), 2.), (_k(17), (656., 378.), 2.), (_k(6), (648.5, 293.), 3.), (_k(358), (657.5, 333.), 2.5), (_k(300), (686., 257.), 4.), (_e(EART), (775., 264.), 2.), (_e(EARB), (763., 329.), 2.), ((EARK, np.ones(3) / 3), (792.5, 284.), 2.)]   # (in the picture from her left, read off it at eight times its size: corners of eye and mouth, nose, lips, brow, her ear's top, lobe and back)
def sides(x): r = torch.sqrt(x * x + 1e-4); return (r + x) / 2, (r - x) / 2
def at(x, ix, D=None): a, b = sides(x); X = torch.tensor(BODY[ix]) + torch.einsum('t,tvk->vk', a, torch.tensor(BPx[:, ix])) + torch.einsum('t,tvk->vk', b, torch.tensor(BQx[:, ix])); return X if D is None else X + torch.tensor(D[ix])
def cam(q, f, X): Y_ = X @ T.rods(q[:3]).T + q[3:6]; z = -Y_[:, 2]; return torch.stack([750 + f * Y_[:, 0] / z, 1000 - f * Y_[:, 1] / z], 1)
def camn(q, f, X): Y_ = X @ Ro.from_rotvec(q[:3]).as_matrix().T + q[3:6]; z = -Y_[:, 2]; return np.c_[750 + f * Y_[:, 0] / z, 1000 - f * Y_[:, 1] / z, z]
hub = T.hub; F = T.F; HEADF = F[(T.WJ[:NV][F][:, :, [T.JI['head'], T.JI['neck2'], T.JI['neck']]].sum(2) > .5).all(1)]
LAB = T.LAB['f']; _sk = LAB == 2; _e, _n = T.rim(_sk, LAB == 0); _k = (_e[:, 1] > 262) & (_e[:, 1] < 402) & (_e[:, 0] < 712); PE, PN = _e[_k], _n[_k]; PT = cKDTree(np.c_[PE, PN * 12])
def profile(X, q, f, far=14):
    """the model's own outline from her left: points of it (triangles, shares) and where the picture has it"""
    P = camn(q, f, X[:NV]); s = 4; H_ = P.copy(); H_[:, 0] = (P[:, 0] - 560) * s; H_[:, 1] = (P[:, 1] - 90) * s; tid, zb, bc = R.raster(H_, HEADF, 420 * s, 460 * s); mk = tid >= 0; e, n = T.rim(mk, ~mk); e = e.astype(int); pos = e / s + [560, 90]; k = (pos[:, 1] > 262) & (pos[:, 1] < 408) & (pos[:, 0] < 712) & ((n[:, 0] < .3) | (n[:, 1] > .6)) & (T.WJ[:NV][HEADF[tid[e[:, 1], e[:, 0]]]][:, :, T.JI['head']].min(1) > .9); e, n, pos = e[k][::3], n[k][::3], pos[k][::3]
    d, i = PT.query(np.c_[pos, n * 12]); t, tn = PE[i], PN[i]; ok = (np.linalg.norm(t - pos, axis=1) < far) & ((tn * n).sum(1) > .5); e, t, tn = e[ok], t[ok], tn[ok]; ti = tid[e[:, 1], e[:, 0]]; w = bc[e[:, 1], e[:, 0]]; return HEADF[ti], np.c_[w, 1 - w.sum(1)], t, tn, np.abs(((t - pos[ok]) * tn).sum(1)).mean()
def loss(z, con, D=None):
    x, q = z[:NX], z[NX:].reshape(len(WHO), 6); E = 1.0 * ((x / .45) ** 2).sum(); Q0 = torch.tensor(q0).reshape(-1, 6); E = E + (((q[:, 3:] - Q0[:, 3:]) / torch.tensor([.02, .02, .03])) ** 2).sum() + (((q[:, :3] - Q0[:, :3]) / .35) ** 2).sum()
    X = (at(x, I3.reshape(-1), D).reshape(-1, 3, 3) * torch.tensor(S3)[..., None]).sum(1); w = torch.tensor(WL)
    for k, v in enumerate(WHO):
        if v in F2: E = E + .5 * (w[:, None] * hub((cam(q[k], P0[v][2], X) - torch.tensor(F2[v][SEL, :2])) / 1.2, 3.)).sum()
        else:
            for (i, s), uv, sg in FMK: E = E + 2 * hub((cam(q[k], P0[v][2], (at(x, i, D) * torch.tensor(s)[:, None]).sum(0)[None])[0] - torch.tensor(uv)) / sg, 3.).sum()
            if con is not None: i, s, t, n, _ = con; Z = (at(x, i.reshape(-1), D).reshape(-1, 3, 3) * torch.tensor(s)[..., None]).sum(1); E = E + .5 * hub(((cam(q[k], P0[v][2], Z) - torch.tensor(t)) * torch.tensor(n)).sum(1) / 1.0, 3.).sum()
    return E
def solve(z, con, it, D=None):
    def f(a): a = torch.tensor(a, requires_grad=True); E = loss(a, con, D); E.backward(); return float(E.detach()), a.grad.numpy()
    t = time.time(); r = minimize(f, z, jac=True, method='L-BFGS-B', options={'maxiter': it, 'maxcor': 25}); print('loss %.0f, %.0f s' % (r.fun, time.time() - t), end=' '); return r.x
def off(z, D=None, say=True):
    x, q = torch.tensor(z[:NX]), z[NX:].reshape(-1, 6); X = (at(x, I3.reshape(-1), D).numpy().reshape(-1, 3, 3) * S3[..., None]).sum(1); o = []
    for k, v in enumerate(WHO):
        if v in F2: d = camn(q[k], P0[v][2], X)[:, :2] - F2[v][SEL, :2]; o.append((v, np.linalg.norm(d, axis=1)[WL > .2].mean()))
    if say: print('marks off by', ' '.join('%s %.2f' % a for a in o), 'px', end=' ')
    return X
def skin(z, D, con, lam, mu=.6):
    """the skin moved to the marks and to the outline, both sides alike"""
    x, q = torch.tensor(z[:NX]), z[NX:].reshape(-1, 6); rows, cols, vals, rhs = [], [], [], []; r0 = 0; MI = B.mirror()[:NV]; S_ = np.array([-1., 1, 1])
    def put(I, S, Jn, r, w):
        nonlocal r0; n = len(I)
        for j in range(I.shape[1]):
            i = I[:, j]; m = MI[i]; lead = i <= m; t = np.where(lead, i, m); sg = np.where(lead[:, None], 1., S_)
            for c in range(3): rows.append(r0 + np.arange(n)); cols.append(t * 3 + c); vals.append(Jn[:, c] * sg[:, c] * S[:, j] * w)
        rhs.append(r * w); r0 += n
    def jac(k, v, X): Rm = Ro.from_rotvec(q[k, :3]).as_matrix(); Y_ = X @ Rm.T + q[k, 3:6]; z_ = -Y_[:, 2]; f = P0[v][2]; J = np.zeros((len(X), 2, 3)); J[:, 0, 0] = f / z_; J[:, 0, 2] = f * Y_[:, 0] / z_ ** 2; J[:, 1, 1] = -f / z_; J[:, 1, 2] = -f * Y_[:, 1] / z_ ** 2; return J @ Rm
    X = off(z, D, False)
    for k, v in enumerate(WHO):
        if v in F2: J = jac(k, v, X); d = F2[v][SEL, :2] - camn(q[k], P0[v][2], X)[:, :2]; w = np.sqrt(WL) / (1 + np.linalg.norm(d, axis=1) / 4); [put(I3, S3, J[:, c], d[:, c], w) for c in range(2)]
    i, s, t, n, _ = con; Z = (at(x, i.reshape(-1), D).numpy().reshape(-1, 3, 3) * s[..., None]).sum(1); J = jac(WHO.index('f'), 'f', Z); r = ((t - camn(q[WHO.index('f')], P0['f'][2], Z)[:, :2]) * n).sum(1); put(i, s, np.einsum('na,nab->nb', n, J), r, .8 / (1 + np.abs(r) / 4))
    H = sp.csr_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), (r0, NV * 3)); b = np.concatenate(rhs); L = sp.identity(NV) - B.around(T.F4, NV); hw = T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1)
    LL = sp.kron((L @ L).T @ (L @ L) * 60 + L.T @ L * 6, sp.identity(3)); hold = sp.diags(np.repeat(mu + 300. * (hw < .6), 3)); lead = np.arange(NV) <= MI; Pm = sp.csr_matrix((np.where(lead[:, None], 1., S_).ravel(), (np.arange(NV * 3), (np.where(lead, np.arange(NV), MI)[:, None] * 3 + np.arange(3)).ravel())), (NV * 3, NV * 3)); mid = sp.diags((np.abs(B.read()[0][:NV, 0]) < 1e-4)[:, None].repeat(3, 1).ravel() * np.tile([1e6, 0, 0], NV))
    N = H.T @ H + 1e6 * lam * (Pm.T @ (LL + hold) @ Pm) + mid + sp.diags((~np.repeat(lead, 3)).astype(float) * 1e3 + 1e-9); g = H.T @ b - 1e6 * lam * (Pm.T @ ((LL + hold) @ D[:NV].ravel())); d = (Pm @ sl.spsolve(N.tocsc(), g)).reshape(-1, 3); o = D.copy(); o[:NV] += d; return o
LAMS = [float(a) for a in os.environ.get('LAMS', '.5,.3,.2,.12,.08').split(',')]
if __name__ == '__main__':
    D = np.zeros((len(BODY), 3)); again = len(sys.argv) > 1
    if again: z = np.load(W + 'head_z.npy')
    else: z = np.r_[np.zeros(NX), q0]; off(z); print(); z = solve(z, None, 120); off(z); print()
    for r in range(0 if again else 4): X = at(torch.tensor(z[:NX]), np.arange(len(BODY))).numpy(); con = profile(X, z[NX:].reshape(-1, 6)[4], P0['f'][2], (16, 12, 9, 7)[r]); z = solve(z, con, 60); off(z); print('profile %.2f' % con[4], flush=True)
    np.save(W + 'head_z.npy', z)
    for r in range(len(LAMS)):
        X = at(torch.tensor(z[:NX]), np.arange(len(BODY)), D).numpy(); con = profile(X, z[NX:].reshape(-1, 6)[4], P0['f'][2], 7); D = skin(z, D, con, LAMS[r]); off(z, D); print('skin', r, 'profile %.2f moved most %.1f mm' % (con[4], 1e3 * np.linalg.norm(D, axis=1).max()), flush=True)
    V = at(torch.tensor(z[:NX]), np.arange(len(BODY)), D).numpy(); np.savez(W + 'head.npz', V=V, z=z, D=D); np.savez(W + 'head_pose.npz', q=z[NX:].reshape(-1, 6), f=[P0[v][2] for v in WHO], who=WHO); print(' '.join('%s %.2f' % (k, a) for k, a in zip(KEY + EX, z[:NX]) if abs(a) > .2))
