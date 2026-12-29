"""Her fingers read off the films: bent and spread so that their joints lie where the film has them, as a hand moves (neighbours alike, the last
   joint with the one before, no leaps), and laid on her body where the hand rests on it."""
import numpy as np, torch, mocap as M, skinny as S, time
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter1d as gf
from place import *
K = 25.5; D = torch.float32; T_ = M.T_; RR = M.REST; HA = M.HA; LO = np.array([[-.45, -.30, -.30], [-.40, -.15, -.10], [-.35, -.20, -.10], [-.35, -.20, -.10], [-.40, -.20, -.10]]); HI = np.array([[.70, .75, .80], [1.25, 1.55, .85], [1.25, 1.60, .9], [1.25, 1.60, .9], [1.25, 1.60, .9]])
def tips():
    """from each finger's last joint to where the finder marks its end, on the nail: a little short of the end itself"""
    V, _, b, w = S.read(0)[:4]; V = V / K; o = np.zeros((2, 5, 3))
    for s in (0, 1):
        for k in range(5): h = HA[s] + 3 + 3 * k; q = V[(w * (b == h)).sum(1) > .5] - RR[h]; e = q[np.argsort(-np.linalg.norm(q, axis=1))[:16]].mean(0); L = np.linalg.norm(e); o[s, k] = e * (L - .0045) / L
    return o
def normal(s): r = RR[HA[s]:HA[s] + 16]; n = np.cross(r[4] - r[0], r[13] - r[0]) * (1 if s == 0 else -1); n = n / np.linalg.norm(n); return n
def fan(s):
    """how each finger lies in the palm's plane at rest, against the middle one (turn about the palm's normal, radians)"""
    r = RR[HA[s]:HA[s] + 16]; n = normal(s); d = [r[2 + 3 * k] - r[1 + 3 * k] + .7 * (r[3 + 3 * k] - r[2 + 3 * k]) for k in range(5)]; d = [x - n * (x @ n) for x in d]; m = d[2]; return np.array([np.arctan2(np.cross(m, x) @ n, m @ x) for x in d])
def rot(ax, a):
    """turns by the angles a (...) about a fixed axis -> (..., 3, 3)"""
    ax = np.asarray(ax, float); ax = ax / np.linalg.norm(ax); Kx = T_(np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])); return torch.eye(3) + torch.sin(a)[..., None, None] * Kx + (1 - torch.cos(a))[..., None, None] * (Kx @ Kx)
def places(ang, spr, s):
    """(F, 5, 3) bends and (F, 5) spreads -> (F, 5, 4, 3): each finger's three joints and its tip from the wrist, in the hand's own space"""
    r = RR[HA[s]:HA[s] + 16]; n = normal(s); o = []
    for k in range(5):
        ax = M.CURL[s][k]; p = T_(np.tile(r[1 + 3 * k] - r[0], (len(ang), 1))); b = [r[2 + 3 * k] - r[1 + 3 * k], r[3 + 3 * k] - r[2 + 3 * k], TIP[s, k]]; R_ = rot(n, spr[:, k]); q = [p]
        for j in range(3): R_ = R_ @ rot(ax, ang[:, k, j]); p = p + R_ @ T_(b[j]); q.append(p)
        o.append(torch.stack(q, 1))
    return torch.stack(o, 1)
TIP = tips()
def fit(m, film, n=500, say=True):
    """m: what mocap.py found (its hands' turns and places, its lens). -> bends (F, 2, 5, 3), spreads (F, 2, 5), a small turn of each hand (F, 2, 3)"""
    import pickle; d = pickle.load(open(W + film + '.pkl', 'rb')); f = d['f']; F = len(f); w_, h_ = d['size']; cam = np.array(m['cam'], float).ravel(); xy = np.zeros((F, 2, 21, 2)); wd = np.zeros((F, 2, 5, 4, 3)); w = np.zeros((F, 2))
    for s in (0, 1):
        for i, x in enumerate(f):
            q = (x.get('hands') or {}).get(15 + s)
            if q is None or q[0] != ('Left', 'Right')[s]: continue
            a, b = np.array(q[2], float)[:, :2], np.array(q[3], float) * [1, -1, -1]; xy[i, s] = a; w[i, s] = min(q[1], 1.) ** 2
            for k in range(5):
                c = [1, 2, 3, 4] if k == 0 else [1 + 4 * k + j for j in range(4)]
                for j in range(4): wd[i, s, k, j] = b[c[j]]
        # a leap of the whole hand from one frame to the next is a mistake of the finder's
        v = np.linalg.norm(np.diff(xy[:, s].mean(1), axis=0), axis=1); v = np.r_[0, v]; bad = (v > 60) & (w[:, s] > 0) & (np.r_[0, w[:-1, s]] > 0); w[bad, s] *= .2
    size = np.linalg.norm(xy[:, :, 9] - xy[:, :, 0], axis=2); w *= np.clip((size - 10) / 25, .1, 1)
    G = {s: T_(m['G'][HA[s]]) for s in (0, 1)}; P = {s: T_(m['P'][HA[s]]) for s in (0, 1)}; fo, pi_, y_, zc = np.exp(cam[0]), cam[1], cam[2], cam[3]
    def lens(P_):
        q = P_ - T_([0., y_, zc]); c, s_ = np.cos(pi_), np.sin(pi_); y, z = c * q[..., 1] - s_ * q[..., 2], s_ * q[..., 1] + c * q[..., 2]; z = -z; return torch.stack([w_ / 2 + fo * q[..., 0] / z, h_ / 2 - fo * y / z], -1), fo / z
    ang = torch.zeros(F, 2, 5, 3); ang[:, :, 1:, 0] = .18; ang[:, :, 1:, 1] = .25; ang[:, :, 1:, 2] = .14; FAN = np.stack([fan(0), fan(1)]); calm = T_(np.stack([-FAN[s] * [.10, .62, 0, .62, .62] for s in (0, 1)])); spr = calm[None].repeat(F, 1, 1).clone(); hr = torch.zeros(F, 2, 3); ang.requires_grad_(); spr.requires_grad_(); hr.requires_grad_()
    X2, W2, WD = T_(xy), T_(w), T_(wd); CH = [[1, 2, 3, 4]] + [[1 + 4 * k + j for j in range(4)] for k in range(1, 5)]; idx = torch.tensor(CH); hub = lambda e, d_: torch.where(e < d_, e * e / (2 * d_), e - d_ / 2) * 2; lo, hi = T_(LO), T_(HI); opt = torch.optim.Adam([{'params': [ang, spr], 'lr': .03}, {'params': [hr], 'lr': .01}]); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .002); t0 = time.time(); relax = T_([[.05, .05, .05], [.16, .24, .13], [.24, .32, .17], [.30, .36, .19], [.32, .36, .19]])
    dd = lambda a, k_: (((a[2:] - 2 * a[1:-1] + a[:-2]) / k_) ** 2).flatten(1).sum(1).mean(); d1 = lambda a, k_: (((a[1:] - a[:-1]) / k_) ** 2).flatten(1).sum(1).mean()
    for i in range(n):
        l2 = 0.; l3 = 0.; er = []
        for s in (0, 1):
            q = places(ang[:, s], spr[:, s], s); H = G[s] @ torch.matrix_exp(torch.stack([torch.stack([torch.zeros(F), -hr[:, s, 2], hr[:, s, 1]], 1), torch.stack([hr[:, s, 2], torch.zeros(F), -hr[:, s, 0]], 1), torch.stack([-hr[:, s, 1], hr[:, s, 0], torch.zeros(F)], 1)], 1)); X = P[s][:, None, None] + torch.einsum('fab,fkjb->fkja', H, q); u, k_ = lens(X); t = X2[:, s][:, idx]
            of = ((u - t)[:, 1:, 0]).mean(1); e = torch.linalg.norm(u - t - of[:, None, None] + 1e-6, dim=-1) / k_.detach(); ww = T_([.6, 1, 1, 1.2]); l2 = l2 + (hub(e / .006, 2.) * ww * W2[:, s, None, None]).sum((1, 2)).mean(); er.append((torch.linalg.norm(u - t - of[:, None, None], dim=-1)[:, :, 3], W2[:, s]))
            v = X[:, :, 1:] - X[:, :, :-1]; v = v / torch.linalg.norm(v, dim=-1, keepdim=True); r = WD[:, s, :, 1:] - WD[:, s, :, :-1]; r = r / (torch.linalg.norm(r, dim=-1, keepdim=True) + 1e-9); l3 = l3 + (hub(torch.linalg.norm(v - r + 1e-6, dim=-1) / .45, 1.) * W2[:, s, None, None]).sum((1, 2)).mean()
        near = ((ang[:, :, 1:-1] - ang[:, :, 2:]) / T_([.30, .38, .22])) ** 2; last = ((ang[:, :, 1:, 2] - .55 * ang[:, :, 1:, 1]) / .12) ** 2; pr = ((ang - relax) / T_([[.35, .35, .35], [.5, .6, .4], [.5, .6, .4], [.5, .6, .4], [.5, .6, .4]])) ** 2; ps = ((spr - calm) / T_([.20, .13, .06, .09, .13])) ** 2; lim = ((torch.clamp(lo - ang, min=0) + torch.clamp(ang - hi, min=0)) ** 2).sum((1, 2, 3)).mean() * 300
        l = l2 + l3 * .35 + near.sum((1, 2, 3)).mean() * .5 + last.sum((1, 2)).mean() * .5 + pr.sum((1, 2, 3)).mean() * .5 + ps.sum((1, 2)).mean() * .7 + lim + (hr / .14).pow(2).sum((1, 2)).mean() + dd(ang, .10) + d1(ang, .22) * .3 + dd(spr, .05) + d1(spr, .10) * .3 + dd(hr, .05) + d1(hr, .08) * .3; opt.zero_grad(); l.backward(); opt.step(); sch.step()
        if say and i in (0, n - 1): e_ = torch.cat([a[b > .3].flatten() for a, b in er]).detach().numpy(); print(film, 'fingers', i, 'loss %.1f' % float(l), 'finger ends off by px (median, 90 %%) %.1f %.1f' % tuple(np.percentile(e_, [50, 90])), 'hands turned most %.0f deg' % np.degrees(np.linalg.norm(hr.detach().numpy(), axis=2).max()), '%.0f s' % (time.time() - t0), flush=True)
    return ang.detach().numpy(), spr.detach().numpy(), hr.detach().numpy(), w
def turned(R_, hr): from scipy.spatial.transform import Rotation as Ro; return R_ @ Ro.from_rotvec(hr).as_matrix()
if __name__ == '__main__':
    import sys, pickle, cv2, os
    for film in sys.argv[1:] or ('v1', 'v3'):
        m = pickle.load(open(W + 'mo_%s.pkl' % film, 'rb'))
        if not isinstance(m.get('G'), dict): 
            with torch.no_grad(): G, P, _ = M.chain({k: T_(v) for k, v in m['p'].items()}); m['G'] = {b: v.numpy() for b, v in G.items()}; m['P'] = {b: v.numpy() for b, v in P.items()}
        ang, spr, hr, w = fit(m, film); np.savez(W + 'fing_%s.npz' % film, ang=ang, spr=spr, hr=hr, w=w)
        # drawn over the film, enlarged
        cam = np.array(m['cam'], float).ravel(); fo, pi_, y_, zc = np.exp(cam[0]), cam[1], cam[2], cam[3]; c = cv2.VideoCapture(Y + 'vid/%s.mp4' % film); fr = []
        while True:
            ok, a = c.read()
            if not ok: break
            fr.append(a)
        sh = {'v1': (0, 20, 40, 55, 70, 100, 170, 200, 215, 235), 'v3': (0, 30, 60, 100, 110, 150, 170, 190, 215, 236)}[film]; rows = []
        for s in (0, 1):
            with torch.no_grad(): q = places(T_(ang[:, s]), T_(spr[:, s]), s).numpy()
            H = turned(m['G'][HA[s]], hr[:, s]); X = m['P'][HA[s]][:, None, None] + np.einsum('fab,fkjb->fkja', H, q); row = []
            for i in sh:
                pts = X[i] - [0, y_, zc]; c_, s_ = np.cos(pi_), np.sin(pi_); y, z = c_ * pts[..., 1] - s_ * pts[..., 2], -(s_ * pts[..., 1] + c_ * pts[..., 2]); u = np.stack([360 + fo * pts[..., 0] / z, 640 - fo * y / z], -1); wr = m['P'][HA[s]][i] - [0, y_, zc]; y, z = c_ * wr[1] - s_ * wr[2], -(s_ * wr[1] + c_ * wr[2]); wu = np.array([360 + fo * wr[0] / z, 640 - fo * y / z]); mid = u.reshape(-1, 2).mean(0) * .6 + wu * .4; M_ = np.float32([[3.4, 0, 170 - 3.4 * mid[0]], [0, 3.4, 170 - 3.4 * mid[1]]]); a = cv2.warpAffine(fr[i], M_, (340, 340), flags=cv2.INTER_CUBIC, borderValue=(60, 60, 60)); b = a.copy(); T = lambda v: tuple(np.round((v * 3.4 + M_[:, 2]) * 8).astype(int).tolist())
                for k in range(5):
                    pl = [wu, *u[k]]
                    for j in range(4): cv2.line(b, T(pl[j]), T(pl[j + 1]), [(60, 60, 255), (60, 220, 60), (255, 160, 60), (60, 220, 255), (255, 80, 255)][k], 2, cv2.LINE_AA, 3)
                cv2.putText(b, '%d %.1f' % (i, w[i, s]), (6, 20), 0, .55, (255, 255, 255), 1, cv2.LINE_AA); row.append(np.vstack([a, b]))
            rows.append(np.hstack(row))
        cv2.imwrite(O + 'fing_%s.jpg' % film, np.vstack(rows), [1, 90])
