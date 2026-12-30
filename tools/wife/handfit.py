"""Her hands as the owner's pictures have them: one easy hand for all eight (the right one is its mirror) and what each picture does a little
   differently, so that the joints lie where the finder saw them (mphands.py): the forearm's twist, the wrist's bend, the fingers. Put into
   w/poses.json (posejson.py first); the easy hand itself -> w/easyhand.json. Run again with the game's pictures of these poses read beside the
   owner's (mphands.py game), it takes out what the finder always sees a little wrong."""
import json, pickle, sys, os, numpy as np, torch, mocap as M, fingfit as FF, base as B
from scipy.spatial.transform import Rotation as Ro
from place import *
T_ = M.T_; RR = M.REST; HA = M.HA; MIR = np.array([1., -1, -1]); CH = [[1 + 4 * k + j for j in range(4)] for k in range(5)]
def arms(d):
    """each bone's turn and place in a picture's own camera, metres"""
    G, P = {}, {}
    for b in range(54): a = B.PAR[b]; R_ = Ro.from_quat(d['L'][b]).as_matrix(); G[b] = R_ if a < 0 else G[a] @ R_; P[b] = np.array(d['root']) / M.K if a < 0 else P[a] + G[a] @ (RR[b] - RR[a])
    return G, P
def ex(w): return torch.matrix_exp(torch.stack([torch.stack([torch.zeros(len(w)), -w[:, 2], w[:, 1]], 1), torch.stack([w[:, 2], torch.zeros(len(w)), -w[:, 0]], 1), torch.stack([-w[:, 1], w[:, 0], torch.zeros(len(w))], 1)], 1))
FA = M.FA; AX = [(lambda v: v / np.linalg.norm(v))(RR[HA[s]] - RR[FA[s]]) for s in (0, 1)]
if __name__ == '__main__':
    D = json.load(open(W + ('poses0.json' if os.path.exists(W + 'poses0.json') and '--again' in sys.argv else 'poses.json'))); json.dump(D, open(W + 'poses0.json', 'w')); mk = pickle.load(open(W + 'handmarks.pkl', 'rb')); assert [B.JN[HA[s]] for s in (0, 1)] == ['hand.L', 'hand.R'] and [B.JN[HA[s] - 1] for s in (0, 1)] == ['fat.L', 'fat.R']
    old = pickle.load(open(W + 'stillhands.pkl', 'rb')) if '--again' in sys.argv else {}; ob = []
    ab = 0
    for v in D:
        G, P = arms(D[v])
        for s in (0, 1):
            q = mk.get((v, s)); q0 = q[0] if q else None; t = None if q0 is None else q0[0].copy()
            if t is not None and (v, s) in old and q[1] is not None: b = q[1][0] - old[v, s]['px']; t -= b * .85; ab += 1; print(v, 'LR'[s], 'the finder is off by px %.1f' % np.linalg.norm(b, axis=1).mean(), 'game against the owner %.1f' % np.linalg.norm((q[1][0] - q[1][0].mean(0)) - (q0[0] - q0[0].mean(0)), axis=1).mean())
            ob.append(dict(v=v, s=s, G=G[FA[s]], P=P[HA[s]], f=D[v]['f'], t=t, w=None if q0 is None else q0[1]))
    N = len(ob); seen = T_([o['t'] is not None for o in ob]) * 1.; sg = T_([1. if o['s'] == 0 else -1. for o in ob]); GF = T_(np.stack([o['G'] for o in ob])); PW = T_(np.stack([o['P'] for o in ob])); fo = T_([o['f'] for o in ob]); X2 = T_(np.stack([np.zeros((5, 4, 2)) if o['t'] is None else o['t'][np.array(CH)] for o in ob])); WD = T_(np.stack([np.zeros((5, 4, 3)) if o['w'] is None else o['w'][np.array(CH)] for o in ob])); WD = WD[:, :, 1:] - WD[:, :, :-1]; WD = WD / (torch.linalg.norm(WD, dim=-1, keepdim=True) + 1e-9); XW = T_(np.stack([np.zeros(2) if o['t'] is None else o['t'][0] for o in ob])); of = torch.zeros(N, 2, requires_grad=True)   # (of: how far the picture's hand as a whole lies from where the arm puts it: free at first, held small once the finder's own error is known)
    ix = [torch.tensor([i for i, o in enumerate(ob) if o['s'] == s]) for s in (0, 1)]; calm = T_(-FF.fan(0) * [.10, .62, 0, .62, .62]); e_ = lambda *z: torch.zeros(*z).requires_grad_(); w0, t0, b0, s0 = e_(3), e_(1), torch.tensor(np.array([[0., .16, .20], [.35, .42, .22], [.42, .50, .26], [.46, .54, .28], [.46, .54, .28]], np.float32)).requires_grad_(), calm.clone().requires_grad_(); dw, dt, db, ds = e_(N, 3), e_(N, 1), e_(N, 5, 3), e_(N, 5); hub = lambda e, k: torch.where(e < k, e * e / (2 * k), e - k / 2) * 2; axm = T_(RR[HA[0] + 7] - RR[HA[0]]); axm = axm / torch.linalg.norm(axm); lo, hi = T_(FF.LO), T_(FF.HI)
    def pose(): w = (w0 + dw) * torch.stack([torch.ones(N), sg, sg], 1); return w, (t0 + dt)[:, 0] * sg, b0 + db, (s0 + ds) * sg[:, None]
    def where(w, t, b, sp):
        q = torch.zeros(N, 5, 4, 3)
        for s in (0, 1): q = q.index_put((ix[s],), FF.places(b[ix[s]], sp[ix[s]], s))
        TW = ex(T_(np.stack([AX[o['s']] for o in ob])) * t[:, None]); H = GF @ TW @ ex(w); X = PW[:, None, None] + torch.einsum('fab,fkjb->fkja', H, q); z = -X[..., 2]; return X, torch.stack([750 + fo[:, None, None] * X[..., 0] / z, 1000 - fo[:, None, None] * X[..., 1] / z], -1), z
    opt = torch.optim.Adam([{'params': [w0, t0, b0, s0, dw, dt, db, ds], 'lr': .02}, {'params': [of], 'lr': .3}]); n = 900; sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .001); PWp = torch.stack([750 - fo * PW[:, 0] / PW[:, 2], 1000 + fo * PW[:, 1] / PW[:, 2]], 1); ww = T_([.7, 1, 1, 1.2]); sm = lambda a, k: ((a / k) ** 2).sum()
    for i in range(n):
        w, t, b, sp = pose(); X, u, z = where(w, t, b, sp); d = u - X2; e = torch.linalg.norm(d - of[:, None, None] + 1e-6, dim=-1) * (z / fo[:, None, None]).detach(); l2 = (hub(e / .0028, 2.) * ww * seen[:, None, None]).sum(); v_ = X[:, :, 1:] - X[:, :, :-1]; v_ = v_ / torch.linalg.norm(v_, dim=-1, keepdim=True); l3 = (hub(torch.linalg.norm(v_ - WD + 1e-6, dim=-1) / .4, 1.) * seen[:, None, None]).sum(); own = seen * 0 + 1
        l = l2 + (.3 if not ab else .1) * l3 + (hub(torch.linalg.norm(PWp - of - XW, dim=1) * (PW[:, 2].abs() / fo) / .004, 2.) * seen).sum() * (ab > 0) + sm(of * (PW[:, 2:].abs() / fo[:, None]), .005 if ab else .05) + sm(dw, .10) + sm(dt, .12) + sm(db, .08) + sm(ds, .04) + sm(w0, .45) + sm(t0, .4) + sm((s0 - calm)[1:], .05) + sm((s0 - calm)[:1], .3) + sm((w0 + dw) @ axm, .05) + sm(b0[1:, 2] - .55 * b0[1:, 1], .06) + sm(b0[1:-1] - b0[2:], .10) + sm(b0[0] - T_([0., .16, .2]), .12) + sm(s0[1] - s0[2] - (calm[1] - calm[2]) * 1.25, .05) + 3e3 * ((torch.clamp(lo - b, min=0) + torch.clamp(b - hi, min=0)) ** 2).sum(); opt.zero_grad(); l.backward(); opt.step(); sch.step()
    with torch.no_grad(): w, t, b, sp = pose(); X, u, z = where(w, t, b, sp); e = torch.linalg.norm(u - X2 - of[:, None, None], dim=-1)
    dg = lambda a: np.degrees(np.asarray(a.detach())).round(0).astype(int).tolist(); print('the easy hand (left): wrist', dg(w0), 'forearm twisted', dg(t0), 'fingers', dg(b0), 'spread', dg(s0)); out = {}
    for i, o in enumerate(ob):
        v, s = o['v'], o['s']; L = D[v]['L']; h = HA[s]; q = lambda R_: [round(float(x), 6) for x in R_.as_quat()]; L[h - 1] = q(Ro.from_rotvec(AX[s] * float(t[i]) * .55)); L[h] = q(Ro.from_rotvec(AX[s] * float(t[i])) * Ro.from_rotvec(w[i].numpy())); nn = FF.normal(s)
        for k in range(5):
            for j in range(3): c = M.CURL[s][k]; r = Ro.from_rotvec(c / np.linalg.norm(c) * float(b[i, k, j])); L[h + 1 + 3 * k + j] = q(Ro.from_rotvec(nn * float(sp[i, k])) * r if j == 0 else r)
        out[v, s] = dict(px=np.vstack([PWp[i].numpy()[None], u[i].numpy().reshape(-1, 2)])); print(v, 'LR'[s], '' if o['t'] is None else 'joints off by px %.1f, ends %.1f; the whole hand by %s' % (float(e[i].mean()), float(e[i, :, 3].mean()), of[i].detach().numpy().round(1).tolist()), 'wrist', dg(w[i]), 'twist', dg(t[i:i + 1]))
    json.dump(D, open(W + 'poses.json', 'w')); json.dump({v: {b: D[v]['L'][b] for b in (*range(9, 26), *range(33, 50))} for v in D}, open(W + 'poses_hands.json', 'w')); pickle.dump(out, open(W + 'stillhands.pkl', 'wb')); json.dump(dict(wrist=w0.tolist(), twist=t0.tolist(), bend=b0.tolist(), spread=s0.tolist()), open(W + 'easyhand.json', 'w'))
