"""How her hands hold things: the wrist's place, the hand's turn and the fingers' twenty numbers (fifteen bends, five leans), so that her own skin
   lies on the thing and nowhere in it: the ruby bottle (her left hand under it, her right behind it), the flask, a bar, and herself (a hand upon her
   breast, one on her thigh as she sits). The things as the game makes them (PotionArt, GiantCage), the arms as the clips have them: w/grips.json, from
     godot --headless --path godot res://tests/wife_show.tscn -- --held=couple:0.4,sip:1.2,locked:3.6,ear:3.6 --out=<WIFE_WORK>/w/grips.json
   grips.py [under behind flask bar heart lap] -> w/held.json, and the lines for giant_tale.gd (UNDER BEHIND FLASK BAR HEART LAP)"""
import json, sys, os, numpy as np, torch, mocap as M, fingfit as FF, posed
from scipy.spatial import cKDTree
from place import *
T_ = M.T_; RR = M.REST; HA = M.HA; FA = M.FA; UA = (7, 31); K = 25.5; HG = {0: ([.43075, -.57982, .69156], [-.76642, -.63964, -.05891]), 1: ([-.43075, -.57982, .69156], [.76642, -.63964, -.05891])}
RUBY = np.array([[-.001, .0010], [0., .0182], [.004, .0216], [.009, .0226], [.095, .0340], [.0998, .0354], [.1030, .0352], [.1090, .0310], [.1192, .0180], [.1236, .0134], [.1290, .0122], [.1392, .0119], [.1500, .0150], [.151, .001]])
def ruby(p):
    """how far outside the ruby bottle (its foot at 0, eight-sided, wider the higher)"""
    a = torch.arange(8) * np.pi / 4; w = T_(RUBY); y = p[..., 1].clamp(0., .15); i = torch.searchsorted(w[:, 0].contiguous(), y.detach().contiguous()).clamp(1, len(w) - 1); t = (y - w[i - 1, 0]) / (w[i, 0] - w[i - 1, 0]); hw = w[i - 1, 1] + (w[i, 1] - w[i - 1, 1]) * t; side = (p[..., 0:1] * torch.cos(a) + p[..., 2:3] * torch.sin(a)).amax(-1) - hw; cap = torch.maximum(-p[..., 1], p[..., 1] - .15); o = torch.stack([side.clamp(min=0), cap.clamp(min=0)], -1); return torch.where((side > 0) | (cap > 0), torch.linalg.norm(o + 1e-9, dim=-1), torch.maximum(side, cap))
def flask(p, k=.72):
    """the round flask, its ball's middle at 0 (k: how big it is for her)"""
    r = torch.linalg.norm(p[..., [0, 2]] + 1e-9, dim=-1); y = p[..., 1]; ball = torch.linalg.norm(p + 1e-9, dim=-1) - .042 * k; q = torch.stack([(r - .0130 * k).clamp(min=0), torch.maximum(.036 * k - y, y - .0905 * k).clamp(min=0)], -1); neck = torch.linalg.norm(q + 1e-9, dim=-1); return torch.minimum(ball, torch.where((r < .0130 * k) & (y > .036 * k) & (y < .0905 * k), r - .0130 * k, neck))
def bar(p, r=.036): return torch.linalg.norm(p[..., [0, 2]] + 1e-9, dim=-1) - r
def herself(d, off):
    """how far outside her own body (suit and skin, but for the arm off), as she stands in a clip; her size, metres"""
    m = posed.Model(1, (0, 1, 4)); a, nn = posed.S.skin(m.V, m.N, m.b, m.w, np.array(d['G']).transpose(0, 2, 1), np.array(d['P'])); own = [*range(UA[off], HA[off] + 16), *((57, 58, 59, 60, 61) if off == 0 else (67, 68, 69, 70, 71))]; ok = (m.w * np.isin(m.b, own)).sum(1) < .10; tr = cKDTree(a[ok] / K); nb = nn[ok]
    def sd(q): e, i = tr.query(q.detach().numpy(), k=4); w = 1 / (e + .003); w /= w.sum(1, keepdims=True); c = (tr.data[i] * w[..., None]).sum(1); n = (nb[i] * w[..., None]).sum(1); n /= np.linalg.norm(n, axis=1, keepdims=True); return ((q - T_(c)) * T_(n)).sum(1)
    return sd
def hand(s):
    """her hand's skin (the fine mesh's), how it hangs on its sixteen bones, and which of it is the inside of each part"""
    m = posed.Model(0, (1,)); V = m.V / K; h = HA[s]; own = np.isin(m.b, range(h, h + 16)); ok = (m.w * own).sum(1) > .92; _, one = np.unique(np.round(V[ok], 5), axis=0, return_index=True); V, N, b, w = V[ok][one], m.N[ok][one], m.b[ok][one], (m.w * own)[ok][one]; w = w / w.sum(1, keepdims=True); W_ = np.zeros((len(V), 16)); np.add.at(W_, (np.arange(len(V))[:, None].repeat(4, 1), np.where(own[ok][one], b - h, 0)), w); n = FF.normal(s); r = RR[h:h + 16]
    pads = []   # (the inside of each finger's three parts, of the palm at the knuckles' roots and at the ball of the thumb)
    pn = np.array(HG[s][1]); pn = pn / np.linalg.norm(pn)
    for k in range(5):
        c = M.CURL[s][k]; c = c / np.linalg.norm(c)
        for j in range(3): d = (r[2 + 3 * k + j] - r[1 + 3 * k + j]) if j < 2 else FF.TIP[s, k]; d = d / np.linalg.norm(d); inn = np.cross(c, d); g = np.argmax(W_, 1) == 1 + 3 * k + j; t = (V - r[1 + 3 * k + j]) @ d; L = t[g].max(); pads.append(np.flatnonzero(g & (N @ inn > .80) & (t > L * (.25 if j < 2 else .30)) & (t < L * .85)))
    g = np.argmax(W_, 1) == 0; q = V - r[0]; f = np.array(HG[s][0]); f = f / np.linalg.norm(f); pads.append(np.flatnonzero(g & (N @ pn > .80) & (q @ f > .055))); pads.append(np.flatnonzero(g & (N @ pn > .75) & (q @ f > .015) & (q @ f < .05)))
    keep = np.zeros(len(V), bool); keep[::7] = True   # (every seventh dot tells where the skin is; of the inside every second)
    for p in pads: keep[p[::2]] = True
    new = np.cumsum(keep) - 1; return V[keep], W_[keep], [new[p[::2]] for p in pads]
def bones(H, X, ang, spr, s):
    """the sixteen bones' turns and places"""
    r = RR[HA[s]:HA[s] + 16]; n = FF.normal(s); G, P = [H], [X]
    for k in range(5):
        R_ = H @ FF.rot(n, spr[k]); p = X + H @ T_(r[1 + 3 * k] - r[0])
        for j in range(3): R_ = R_ @ FF.rot(M.CURL[s][k], ang[k, j]); G.append(R_); P.append(p); p = p + (R_ @ T_(r[2 + 3 * k + j] - r[1 + 3 * k + j]) if j < 2 else 0)
    return torch.stack(G), torch.stack(P)
def ex(w): return torch.matrix_exp(torch.stack([torch.stack([w[0] * 0, -w[2], w[1]]), torch.stack([w[2], w[0] * 0, -w[0]]), torch.stack([-w[1], w[0], w[0] * 0])]))
def close(s, sd, H0, X0, el, start, keep=(.020, .35), want=None, free=None, others=None, n=900, tight=1., say='', back=.045, arch=None):
    """the hand s on a thing (sd: how far outside it), from the turn H0 and the wrist's place X0 (in the thing's own space, metres), its elbow at el; keep: how far it may leave that (metres, radians); want: how much each part should lie on it.
       It comes as a hand does: open, from the palm's side (back: from how far), the palm first, then the fingers from their roots to their ends; arch: the least each joint is bent (a hand laid down lightly)"""
    V, W_, pads = hand(s); r = RR[HA[s]:HA[s] + 16]; Vt, Wt, R0 = T_(V), T_(W_), T_(r); pw = H0 @ np.array(HG[s][1]); dr, dx = torch.zeros(3, requires_grad=True), T_(-pw / np.linalg.norm(pw) * back).requires_grad_(); open_ = T_(np.array([[0., .05, .05]] + [[.05, .10, .06]] * 4)); ang = (open_ if back else T_(start[0])).clone().requires_grad_(); spr = T_(start[1]).clone().requires_grad_(); a0, s0 = T_(start[0]), T_(start[1]); lo, hi = T_(FF.LO if arch is None else np.maximum(FF.LO, arch)), T_(FF.HI); H0, X0, el = T_(H0), T_(X0), T_(el); calm = T_(-FF.fan(s) * [.10, .62, 0, .62, .62]); want = T_(np.array(want if want is not None else [.6, .8, 1.] + [.8, .9, 1.] * 4 + [.8, .5]))
    f0, p0 = [T_(np.array(v) / np.linalg.norm(v)) for v in HG[s]]; p0 = p0 - f0 * (p0 @ f0); p0 = p0 / torch.linalg.norm(p0); l0 = torch.linalg.cross(f0, p0); ix = [T_(p).long() for p in pads]; has = [len(p) > 3 for p in pads]; obs = cKDTree(others) if others is not None else None; opt = torch.optim.Adam([{'params': [ang, spr, dr], 'lr': .02}, {'params': [dx], 'lr': .0012}]); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .0001)
    stage = T_(np.array([.45, .60, .70] + [.25, .42, .58] * 4 + [0., 0.])); by = (lambda u: torch.clamp((u - stage) / .10, 0, 1)) if back else (lambda u: 1.)   # (what is drawn to it when)
    for i in range(n + 1):
        H = ex(dr) @ H0; X = X0 + dx; G, P = bones(H, X, ang, spr, s); q = torch.einsum('vb,vbc->vc', Wt, torch.einsum('bcd,vbd->vbc', G, Vt[:, None] - R0[None]) + P[None]); d = sd(q)
        if i == n: break
        soft = [-torch.logsumexp(-d[p] / .0012, 0) * .0012 + .0012 * np.log(len(p)) if h_ else T_(0.) for p, h_ in zip(ix, has)]; gap = torch.stack(soft); inn = (torch.clamp(.0002 - d, min=0) / .0011) ** 2; u = i / n; c = torch.clamp(gap - .0004, min=0) / .006; on = (want * by(u) * torch.where(c < 1, c * c, 2 * c - 1)).sum() * tight
        fa = (X - el) / torch.linalg.norm(X - el); v = H.T @ fa; flex, dev = torch.atan2(v @ p0, v @ f0), torch.atan2(v @ l0, v @ f0); jn = P.reshape(16, 3); C = [torch.stack([P[1 + 3 * k + j] for j in range(3)] + [P[3 + 3 * k] + G[3 + 3 * k] @ T_(FF.TIP[s, k])]) for k in range(5)]; cr = 0.
        for a, b in ((1, 2), (2, 3), (3, 4), (0, 1), (0, 2)):
            A_, B_ = [torch.cat([C[k][:-1] + (C[k][1:] - C[k][:-1]) * t for t in (0., .33, .67)] + [C[k][-1:]]) for k in (a, b)]; cr = cr + (torch.clamp((.0142 if a else .0165) - torch.cdist(A_, B_), min=0) / .002).pow(2).sum()
        l = inn.sum() * .25 + on + cr + ((ang[1:-1] - ang[2:]) / .22).pow(2).sum() * .5 + ((ang[1:, 2] - .55 * ang[1:, 1]) / .25).pow(2).sum() * .5 + ((spr - calm) / T_([.22, .10, .06, .08, .10])).pow(2).sum() * .5 + ((torch.clamp(lo - ang, min=0) + torch.clamp(ang - hi, min=0)) ** 2).sum() * 400 + (dx / keep[0]).pow(2).sum() * .5 + (dr / keep[1]).pow(2).sum() * .5 + (flex / .75) ** 2 * .6 + (dev / .30) ** 2 * .6 + ((ang[0] - T_([.10, .25, .30])) / .45).pow(2).sum() * .3 + (((ang - open_) / .3).pow(2) * (1 - by(u)[:15].reshape(5, 3) if back else torch.zeros(5, 3))).sum()
        if obs is not None: D_, J = obs.query(q.detach().numpy(), k=1); o_ = T_(obs.data[J]); e = torch.linalg.norm(q - o_ + 1e-9, dim=1); l = l + (torch.clamp(.0035 - e, min=0) / .0015).pow(2).sum() * .1
        if free is not None: l = l + free(q)
        opt.zero_grad(); l.backward(); opt.step(); sch.step()
    d = d.detach().numpy(); g = [round(float(d[p].min()) * 1e3, 1) if len(p) else None for p in pads]; print(say, 'deepest in it %.1f mm (%d of %d dots deeper than .5 mm); the inside of thumb, fingers 1-4 (three parts each), palm, its heel are off by mm' % (d.min() * 1e3, (d < -.0005).sum(), len(d)), [g[3 * k:3 * k + 3] for k in range(5)], g[15:], 'wrist bent %.0f, aside %.0f deg' % (np.degrees(float(flex)), np.degrees(float(dev))), 'moved %s mm, turned %.0f deg' % ((dx.detach().numpy() * 1e3).round(0).tolist(), np.degrees(float(torch.linalg.norm(dr)))), 'bends', np.degrees(ang.detach().numpy()).round(0).astype(int).tolist(), 'lean', np.degrees(spr.detach().numpy()).round(0).astype(int).tolist(), flush=True)
    return dict(H=H.detach().numpy(), X=X.detach().numpy(), f=(H.detach().numpy() @ np.array(HG[s][0])), p=(H.detach().numpy() @ np.array(HG[s][1])), ang=ang.detach().numpy(), spr=spr.detach().numpy(), q=q.detach().numpy())
def frame_(d, k):
    """the ruby bottle's or the flask's own frame (turn, middle), her units"""
    b = np.array(d[k]['b']).T; return b / np.linalg.norm(b, axis=0), np.array(d[k]['o'])
def arm(d, s): P, G = np.array(d['P']), np.array(d['G']).transpose(0, 2, 1); return P[UA[s]], P[FA[s]], P[HA[s]], G[HA[s]], G, P
def twenty(o, s): return [round(float(x), 4) for x in o['ang'].reshape(-1)] + [round(float(x) * (1 if s == 0 else -1), 4) for x in o['spr']]
if __name__ == '__main__':
    D = json.load(open(W + 'grips.json')); which = sys.argv[1:] or ['under', 'behind', 'flask', 'bar', 'heart', 'lap']; out = json.load(open(W + 'held.json')) if os.path.exists(W + 'held.json') else {}; E0 = json.load(open(W + 'easyhand.json')); easy = (np.array(E0['bend']), np.array(E0['spread'])); v3 = lambda v: 'Vector3(%.3f, %.3f, %.3f)' % tuple(v)
    for c in which:
        if c in ('under', 'behind'):
            s = 0 if c == 'under' else 1; d = D['couple:0.4']; R_, o = frame_(d, 'ruby'); S_, E_, X_, H_, G, P = arm(d, s); to = lambda x: R_.T @ (np.asarray(x) - o) / K; sg = 1 if s == 0 else -1; st = (easy[0] * (.8 if s == 0 else 1.), easy[1] * sg)
            kw = dict(want=[0, 0, 0] + [.5, 1., .3] * 4 + [1., .3], keep=(.012, .30)) if s == 0 else dict(want=[.3, .8, 1.] + [.7, .9, 1.] * 4 + [.9, .4], keep=(.035, .60), others=np.array(out['under']['q']) if 'under' in out else None)
            r = close(s, ruby, R_.T @ H_, to(X_), to(E_), st, say=c, **kw); Gc = G[2]; mid = P[2] + Gc @ [0, 7., 0]; at = Gc.T @ (R_ @ r['X'] * K + o - mid); f, p = Gc.T @ R_ @ r['f'], Gc.T @ R_ @ r['p']; m = np.array([sg, 1, 1]); print('  "at": %s, "f": %s, "p": %s, "as": %s' % (v3(at * m), v3(f * m), v3(p * m), twenty(r, s)))
        elif c in ('heart', 'lap'):   # (upon herself: from where the clip has it)
            s = 1 if c == 'heart' else 0; d = D['sip:1.2' if s else 'ear:3.6']; S_, E_, X_, H_, G, P = arm(d, s); Gc = G[2]; mid = P[2] + Gc @ [0, 7., 0]; X0 = X_
            if c == 'lap':   # (along her thigh, its fingers toward the knee and a little in)
                t = P[27] - P[26]; t /= np.linalg.norm(t); n = Gc @ [0, 1., 0]; n -= t * (n @ t); n /= np.linalg.norm(n); q = np.cross(n, t); f = t - q * .50; f /= np.linalg.norm(f); at_ = np.stack([f, -n, np.cross(f, -n)], 1); f0, p0 = [np.array(v) / np.linalg.norm(v) for v in HG[s]]; p0 = p0 - f0 * (p0 @ f0); p0 /= np.linalg.norm(p0); H_ = at_ @ np.stack([f0, p0, np.cross(f0, p0)], 1).T; X0 = P[26] + (P[27] - P[26]) * .52 + n * 3.0 + q * 1.1
            r = close(s, herself(d, s), H_, X0 / K, E_ / K, easy, say=c, keep=(.030, .45) if c == 'heart' else (.010, .22), back=.03, want=[.1, .2, 1.] + [.15, .3, 1.] * 4 + [.5, 1.], n=600, arch=np.array([[-.15, .05, .08]] + [[-.10, .16, .08]] * 4)); Gc, mid = (Gc, mid) if c == 'heart' else (G[26], P[26]); at = Gc.T @ (r['X'] * K - mid); m = np.array([1 if s == 0 else -1, 1, 1]); print('  "at": %s, "f": %s, "p": %s, "as": %s' % (v3(at * m), v3(Gc.T @ r['f'] * m), v3(Gc.T @ r['p'] * m), twenty(r, s)) + (', "leg": true' if c == 'lap' else ''))
        else:   # (told from the way from the thing's axis to her palm, up its axis, and along her fingers: GiantTale.held)
            s = 1 if c == 'bar_r' else 0; d = D['sip:1.2' if c == 'flask' else 'locked:3.6']; S_, E_, X_, H_, G, P = arm(d, s)
            if c == 'flask': R_, o = frame_(d, 'flask'); kw = dict(keep=(.030, .5), want=[.6, .8, 1.] + [.7, .9, 1.] * 4 + [1., .4]); sd = flask
            else: b = np.array(d['bars']); o = b[np.argmin(np.linalg.norm((b - X_)[:, [0, 2]], axis=1))]; R_, o = np.eye(3), np.array([o[0], X_[1], o[2]]); kw = dict(keep=(.040, .7), want=[.6, .8, 1.] + [.9, .9, 1.] * 4 + [1., .5]); sd = bar
            to = lambda x: R_.T @ (np.asarray(x) - o) / K; H0 = R_.T @ H_; a = -(H0 @ np.array(HG[s][1])); a[1] = 0; a /= np.linalg.norm(a); u = np.array([0., 1., 0.]); B = np.stack([a, u, np.cross(a, u) * (1 if s == 0 else -1)], 1); r = close(s, sd, H0, to(X_), to(E_), easy, say=c, **kw)
            print('  held: [%s, %s, %s, %s]' % (v3(B.T @ r['X'] * K), v3(B.T @ r['f']), v3(B.T @ r['p']), twenty(r, s)))
        out[c] = {k: np.asarray(v).tolist() for k, v in r.items()} | dict(s=s)
    json.dump(out, open(W + 'held.json', 'w'))
