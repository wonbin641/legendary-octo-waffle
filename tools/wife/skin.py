"""What the targets leave: the skin itself moved, smoothly and the same on both her sides, until her outline is the pictures' (D, in the
   place MakeHuman's own body has it). In rounds with fit.py's joints and cameras. -> w/fit_D.npy"""
import sys, time, numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, torch
import base as B, ras as R, fit as T
from place import *
NV = B.NV; MI = B.mirror()[:NV]; used = np.unique(T.F4); A = B.around(T.F4, NV); L = sp.identity(NV) - A
S_ = np.array([-1., 1, 1])
def jac(p, k, I, S, D):
    """how far a point of the skin moves on picture k for a step of it at rest: (n, 2, 3), and where it is"""
    x, th, cs = T.split(torch.tensor(p)); Dd = np.vstack([D, np.zeros((len(T.V0) - NV, 3))]); Q = T.joints_of(x) + torch.tensor(T.JM @ Dd); G, Tr = T.chain(th[k:k + 1], Q); G = G[0].numpy(); Tr = Tr[0].numpy()
    Y = T.shape_of(x, I.reshape(-1)).numpy() + Dd[I.reshape(-1)]; w = T.WJ[I.reshape(-1)]; M = np.einsum('vj,jab->vab', w, G); X = np.einsum('vab,vb->va', M, Y) + w @ Tr; X = (X.reshape(-1, 3, 3) * S[..., None]).sum(1); M = (M.reshape(-1, 3, 3, 3) * S[..., None, None]).sum(1)
    c = cs[k].numpy(); Rm = T.rods(torch.tensor(c[:3])).numpy(); q = (X - T.C0) @ Rm.T + c[3:6]; f = np.exp(c[6]); z = -q[:, 2]; J = np.zeros((len(X), 2, 3)); J[:, 0, 0] = f / z; J[:, 0, 2] = f * q[:, 0] / z ** 2; J[:, 1, 1] = -f / z; J[:, 1, 2] = -f * q[:, 1] / z ** 2
    return np.einsum('nab,bc,ncd->nad', J, Rm, M), np.c_[750 + f * q[:, 0] / z, 1000 - f * q[:, 1] / z]
HEADW = T.WJ[:NV][:, [T.JI['head'], T.JI['neck2']]].sum(1); FOOTW = T.WJ[:NV][:, [i for i, n in enumerate(T.JN) if n[:2] in ('ft', 'to')]].sum(1); HANDW = T.WJ[:NV][:, [i for i, n in enumerate(T.JN) if n[:4] == 'hand' or (n[0] == 'f' and n[1] in '12345')]].sum(1)
VWT = dict(a=1., b=.7, c=.5, d=.8, e=.7, f=1.3, g=1.3, h=1.2)   # (how much each picture is trusted)
def step(p, D, con, lam=1.0, mu=1.2):
    rows, cols, vals, rhs = [], [], [], []; r0 = 0
    for k, v in enumerate(T.VW):
        ci, cb, ct, cn, cw = con[k]; J, uv = jac(p, k, ci, cb, D); a = np.einsum('na,nab->nb', cn, J); r = ((ct - uv) * cn).sum(1); w = np.sqrt(VWT[v] * cw) / (1 + np.abs(r) / 14); n = len(ci)
        # (each of its three points, or its opposite: only one side is solved for)
        for j in range(3):
            i = ci[:, j]; m = MI[i]; lead = i <= m; t = np.where(lead, i, m); sg = np.where(lead[:, None], 1., S_)
            for c in range(3): rows.append(r0 + np.arange(n)); cols.append(t * 3 + c); vals.append(a[:, c] * sg[:, c] * cb[:, j] * w)
        rhs.append(r * w); r0 += n
    H = sp.csr_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), (r0, NV * 3)); b = np.concatenate(rhs)
    # smooth: the change and what there is by now
    LL = sp.kron(L.T @ L.T @ L @ L, sp.identity(3)) if False else sp.kron((L @ L).T @ (L @ L) * 60 + L.T @ L * 20, sp.identity(3)); tie = 1e-9 * sp.identity(NV * 3); hold = sp.diags(np.repeat(mu + 40. * (HEADW > .5) + 40. * (FOOTW > .4) + .02 * (HANDW > .5), 3)); sc = (1000. / 1100.) ** 0
    # one side stands for both: P spreads the leaders
    lead = np.arange(NV) <= MI; P = sp.csr_matrix((np.where(lead[:, None], 1., S_).ravel(), (np.arange(NV * 3), (np.where(lead, np.arange(NV), MI)[:, None] * 3 + np.arange(3)).ravel())), (NV * 3, NV * 3)); mid = sp.diags((np.abs(B.read()[0][:NV, 0]) < 1e-4)[:, None].repeat(3, 1).ravel() * np.tile([1e4, 0, 0], NV))
    N = H.T @ H + 1e6 * lam * (P.T @ (LL + hold) @ P) * 1e-0 + mid * 1e2 + sp.diags((~np.repeat(lead, 3)).astype(float) * 1e3) + tie; g = H.T @ b - 1e6 * lam * (P.T @ ((LL + hold) @ D.ravel()))
    d = sl.spsolve(N.tocsc(), g); return D + (P @ d).reshape(-1, 3)
if __name__ == '__main__':
    p = np.load(W + 'fit_p.npy'); D = np.zeros((NV, 3)); lam = [.05, .03, .02, .012, .008, .006]
    for r in range(int(sys.argv[1]) if len(sys.argv) > 1 else 3):
        t = time.time(); D = step(p, D, T.contour(p, (26, 24, 20, 18, 16, 14)[min(r, 5)], D, n=2000, seed=r), lam[min(r, 5)]); i = np.linalg.norm(D, axis=1); print('round', r, 'moved most (mm) %.1f at %s mean %.2f, %.0f s' % (i.max() * 1e3, T.JN[T.OWN[i.argmax()]], i[used].mean() * 1e3, time.time() - t), flush=True)
        p = T.solve(p, T.contour(p, 20, D, n=900, seed=50 + r), 25, 'joints', .3, D); np.save(W + 'fit_D.npy', D); np.save(W + 'fit_p2.npy', p)
    T.contour(p, 14, D, n=2200, seed=99); T.overlay(p, 'fit2', D, s=.4)
