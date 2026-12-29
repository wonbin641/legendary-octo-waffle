"""From her skeleton laid on the films (mocap.py) to motion the game can play: the film's own drift taken out, feet that stand held still, arms and
   hands kept out of her body and laid on it where they rest, fingers, the face's looks, all smoothed a little.
   -> w/take_<film>.npz and, with pack(), w/wife_takes.bin (takes.gd makes Godot's file of it) and the films' own lenses, w/cams.json (for godot/tests/wife_show.gd)"""
import warnings; warnings.filterwarnings('ignore')
import sys, os, pickle, time, numpy as np, torch, mocap as M, skinny as S, fingfit as FF
from scipy.ndimage import gaussian_filter1d as gf, median_filter, binary_closing
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
from place import *
K = 25.5; D = torch.float32; T_ = M.T_; SM = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))
RR = M.REST; HA = M.HA; FA = M.FA; UA = M.UA; FT = M.FT
def fill(a, sig=1.2, med=5):
    """gaps closed from both sides, single leaps taken out, smoothed"""
    a = np.array(a, float); n = len(a); t = np.arange(n); f = a.reshape(n, -1)
    for j in range(f.shape[1]):
        ok = np.isfinite(f[:, j]); f[:, j] = np.interp(t, t[ok], f[ok, j]) if ok.any() else 0.
    return gf(median_filter(f, (med, 1), mode='nearest'), sig, axis=0, mode='nearest').reshape(a.shape)
LO = np.array([[-.45, -.35, -.35], [-.35, -.20, -.12], [-.35, -.20, -.12], [-.35, -.20, -.12], [-.35, -.20, -.12]]); HI = np.array([[.75, .85, .95], [1.25, 1.65, 1.0], [1.25, 1.65, 1.0], [1.25, 1.65, 1.0], [1.25, 1.65, 1.0]])
def rodr(ax, a):
    """turns about a fixed axis by the angles a (F)"""
    return Ro.from_rotvec(a[:, None] * ax[None]).as_matrix()
def hand_places(fing, s):
    """where her palm, finger joints and tips are from her wrist, in the hand's own space at rest -> (F, n, 3), how thick she is there"""
    ang, spr = fing[0][:, s], fing[1][:, s]; F = len(ang); r = RR[HA[s]:HA[s] + 16]; pl = r[4] * .3 + r[7] * .3 + r[10] * .2 + r[13] * .2 - r[0]; o = [np.tile(pl * .5, (F, 1)), np.tile(pl * .85, (F, 1)), np.tile((r[13] - r[0]) * .5, (F, 1))]; th = [.0145, .0125, .0125]
    with torch.no_grad(): q = FF.places(T_(ang), T_(spr), s).numpy()
    for k in range(5): o += [q[:, k, j] for j in range(4)]; th += [.0105, .0095, .0085, .0080] if k else [.0125, .0115, .0100, .0090]
    return np.stack(o, 1), np.array(th)
def full(G, P):
    """all 77, in the game's size, from the 57's turns and places in metres"""
    F = len(P[0]); g = np.zeros((F, 77, 3, 3)); p = np.zeros((F, 77, 3))
    for b in range(57):
        if b in G: g[:, b] = G[b]; p[:, b] = P[b] * K
        else: a = M.PAR[b]; g[:, b] = g[:, a]; p[:, b] = p[:, a] + np.einsum('fij,j->fi', g[:, a], M.OFF[b] * K)
    return S.between(g, p)
def sight(m, film):
    """the ways from the film's lens to her hands (F, 2, 3), and how surely the film shows each hand (F, 2)"""
    f = pickle.load(open(W + film + '.pkl', 'rb'))['f']; F = len(f); cam = np.array(m['cam'], float).ravel(); C = np.array([0., cam[2], cam[3]]); d = np.stack([m['P'][HA[s]] - C for s in (0, 1)], 1); d /= np.linalg.norm(d, axis=-1, keepdims=True); w = np.zeros((F, 2))
    for i, x in enumerate(f):
        for s in (0, 1):
            q = (x.get('hands') or {}).get(15 + s)
            if q is not None and q[0] == ('Left', 'Right')[s]: w[i, s] = min(q[1], 1.)
    return d, gf(median_filter(w, (5, 1), mode='nearest'), 1.5, axis=0, mode='nearest')
DBG = None
def clear(m, fing, n=420, say=''):
    """arms and hands out of her body, laid on it where they rest there; as near as they can be to what the film has"""
    p = {k: T_(v).clone() for k, v in m['p'].items()}; keep = {k: v.clone() for k, v in p.items()}; V, N, b, w, kind, Fc, sf = S.read(); F = len(p['yaw']); arm = np.isin(b, [*range(7, 26), *range(31, 50), 57, 58, 59, 60, 61, 67, 68, 69, 70, 71]); body = (w * arm).sum(1) < .25; low = (w * np.isin(b, [27, 28, 29, 51, 52, 53, 65, 66, 75, 76])).sum(1) > .5; body &= ~low; Vb, Nb, bb, wb = V[body], N[body], b[body], w[body]; free = ('ua', 'el', 'hand', 'clav')
    for k in free: p[k].requires_grad_()
    HP = [hand_places(fing, s) for s in (0, 1)]; loc = []; thick = []; bone = []
    for s in (0, 1):
        for t_, r in ((.0, .034), (.33, .033), (.66, .027)): loc.append(np.tile((RR[HA[s]] - RR[FA[s]]) * t_, (F, 1))); thick.append(r); bone.append(FA[s])
        loc.append(np.zeros((F, 3))); thick.append(.021); bone.append(HA[s])
        for j in range(HP[s][0].shape[1]): loc.append(HP[s][0][:, j]); thick.append(HP[s][1][j]); bone.append(HA[s])
    loc = T_(np.stack(loc, 1)); th = T_(np.array(thick)); nb = len(bone); light = np.ones(nb // 2); light[7:11] = .6, .5, .35, .25; light[[14, 18, 22, 26]] = .4; light = T_(np.r_[light, light]); sd_, sw_ = sight(m, say);   # (a thumb gives way more easily: settle)
    want = None; sd = T_(sd_); sw = T_(SM(.45, .75, sw_)); side = np.arange(nb) >= nb // 2; opt = torch.optim.Adam([p[k] for k in free], lr=.01); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .0015); t0 = time.time(); hold = None; un = lambda v: T_(v / np.linalg.norm(v)); LONG = [un(RR[(17, 41)[s]] - RR[HA[s]]) for s in (0, 1)]; ACR = [un(RR[(14, 38)[s]] - RR[(23, 47)[s]]) for s in (0, 1)]; GK = [T_(m['G'][HA[s]]) for s in (0, 1)]
    for i in range(n + 1):
        G, P, L = M.chain(p); X = torch.stack([P[bo] + torch.einsum('fab,fb->fa', G[bo], loc[:, j]) for j, bo in enumerate(bone)], 1)
        if i % 30 == 0:
            g, q = full({k: v.detach().numpy() for k, v in G.items()}, {k: v.detach().numpy() for k, v in P.items()}); x = X.detach().numpy(); cp, cn = np.zeros((F, nb, 3)), np.zeros((F, nb, 3)); far = np.zeros((F, nb))
            for f in range(F):
                if i == 0 or f % 1 == 0:
                    a, nn = S.skin(Vb, Nb, bb, wb, g[f], q[f]); a = a / K; tr = cKDTree(a); d, ix = tr.query(x[f], k=4); wt = 1 / (d + .002); wt /= wt.sum(1, keepdims=True); cp[f] = (a[ix] * wt[..., None]).sum(1); nv = (nn[ix] * wt[..., None]).sum(1); cn[f] = nv / np.linalg.norm(nv, axis=1, keepdims=True); far[f] = d[:, 0]
            gap = ((x - cp) * cn).sum(2) - np.array(thick); near = far < .075
            # what rests on her: a hand's place that stays within three centimetres of her for a third of a second, hardly moving along her
            if i == 0:
                deep0 = np.where(near, gap, 1.).min(1); touch = near & (gap < .028); rel = np.zeros((F, nb))
                loc2 = np.einsum('fba,fjb->fja', g[:, 0], x - P[0].detach().numpy()[:, None]); rel = np.linalg.norm(np.gradient(gf(loc2, 1.5, axis=0), axis=0), axis=2) * 24; hands = np.array([bo in HA for bo in bone]); rest_ = touch & (rel < .22) & hands
                rest_ = np.stack([median_filter(rest_[:, j].astype(np.uint8), 9) for j in range(nb)], 1) > 0; hold = T_(gf(rest_.astype(float), 2.5, axis=0))
                # a hand the film shows is before her, neither in her nor behind her: brought along the film's own line of sight, nearer to the lens, until most of it lies before her skin
                go = np.zeros((F, 2)); hd = np.array([bo in HA for bo in bone]); half = nb // 2; cam = np.array(m['cam'], float).ravel(); C_ = np.array([0., cam[2], cam[3]])
                for f in range(F):
                    if (sw_[f] < .5).all(): continue
                    a, nn = S.skin(Vb, Nb, bb, wb, g[f], q[f]); a = a / K; e_ = a - C_; far_ = np.linalg.norm(e_, axis=1); e_ = e_ / far_[:, None]; ok = (nn * e_).sum(1) < -.05; e_, far_ = e_[ok], far_[ok]; tr = cKDTree(e_)   # (ways from the lens, as places on a ball about it)
                    for s in (0, 1):
                        if sw_[f, s] < .5: continue
                        j = np.flatnonzero(hd[s * half:(s + 1) * half]) + s * half; h_ = x[f, j] - C_; l_ = np.linalg.norm(h_, axis=1); need_ = np.zeros(len(j))
                        for i_, nb_ in enumerate(tr.query_ball_point(h_ / l_[:, None], .0055)):
                            if len(nb_): need_[i_] = max(l_[i_] - far_[nb_].min() + thick[j[i_]], 0)
                        go[f, s] = min(np.percentile(need_, 72), .20) if (need_ > .004).mean() > .28 else 0
                from scipy.ndimage import maximum_filter1d
                go = gf(maximum_filter1d(go, 5, axis=0), 2., axis=0); want = [T_(m['P'][HA[s]] - sd_[:, s] * go[:, s:s + 1]) for s in (0, 1)]; print(say, 'hands brought before her: frames L %d R %d, most mm' % tuple((go > .003).sum(0)), np.round(go.max(0) * 1e3).tolist()); print(say, 'deepest at first %.1f mm; frames deeper than 2 mm: %d; hand places at rest on her: %.1f a frame, frames with some L %d R %d' % (deep0.min() * 1e3, (deep0 < -.002).sum(), rest_.sum(1).mean(), rest_[:, ~side].any(1).sum(), rest_[:, side].any(1).sum()))
            if DBG and i % 60 == 0: f_, s_ = DBG; j = np.arange(half) + s_ * half; e_ = (P[HA[s_]][f_].detach().numpy() - m['P'][HA[s_]][f_]); al_ = e_ @ sd_[f_, s_]; print(i, 'go %.0f' % (go[f_, s_] * 1e3), 'nearer the lens by %.0f mm, off the sight line %s' % (-al_ * 1e3, np.round((e_ - al_ * sd_[f_, s_]) * 1e3).tolist()), 'gaps', np.round(np.where(near[f_, j], gap[f_, j], np.nan) * 1e3).tolist(), 'out', cn[f_, j[6]].round(1).tolist())
            cp, cn, nr = T_(cp), T_(cn), T_(near.astype(float))
        if i == n: break
        first = i < 120
        gp = ((X - cp) * cn).sum(2) - th; l_in = ((torch.clamp(.001 - gp, min=0) / .003) ** 2 * nr * light).sum(1).mean()
        cl = torch.clamp(gp, min=0) * nr; best = torch.where(hold > .3, cl, torch.full_like(cl, 1.)); l_on = 0.
        for q_ in (torch.tensor(~side), torch.tensor(side)): mn = torch.topk(torch.where(q_[None], best, torch.full_like(best, 1.)), 4, dim=1, largest=False).values; hs = torch.where(q_[None], hold, torch.zeros_like(hold)).max(1).values; l_on = l_on + (torch.where(mn < .5, (mn / .004) ** 2, torch.zeros_like(mn)).sum(1) * hs).mean() * .5
        l_k = sum((((p[k] - keep[k]) / s_) ** 2).sum(tuple(range(1, p[k].ndim))).mean() for k, s_ in (('ua', .15), ('el', .18), ('hand', .60), ('clav', .06))); dd = lambda a, k_: (((a[2:] - 2 * a[1:-1] + a[:-2]) / k_) ** 2).sum(tuple(range(1, a.ndim))).mean(); l_s = dd(p['ua'], .04) + dd(p['el'], .04) + dd(p['hand'], .07) + dd(p['clav'], .015)
        pal = 0.
        for s in (0, 1):   # (a hand keeps the way it points; about that way it may turn: so a thumb comes to lie before her thigh and not in it)
            for e_, k0, k1 in ((LONG[s], .10, .17), (ACR[s], .42, .30)): v_ = torch.einsum('fab,b->fa', G[HA[s]], e_); u_ = GK[s] @ e_; an = torch.linalg.norm(v_ - u_, dim=1); pal = pal + (an ** 2 * (sw[:, s] / k0 ** 2 + (1 - sw[:, s]) / k1 ** 2)).mean()
        for s in (0, 1):   # (where the film shows a hand it stays on the film's line of sight, freer in depth; the elbow much the same)
            e = P[HA[s]] - want[s]; al = (e * sd[:, s]).sum(1); pe = (e ** 2).sum(1) - al ** 2; pal = pal + (sw[:, s] * (pe / .012 ** 2 + (al / (.014 if first else .05)) ** 2) + (1 - sw[:, s]) * (e ** 2).sum(1) / .03 ** 2).mean(); e = P[FA[s]] - T_(m['P'][FA[s]]); al = (e * sd[:, s]).sum(1); pe = (e ** 2).sum(1) - al ** 2; pal = pal + (pe / .03 ** 2 + (al / .09) ** 2).mean()
        l = (l_k * .4 + l_s + pal) if first else l_in + l_on + l_k + l_s + pal; opt.zero_grad();   # (first only to where the film has them, before her; pushed out from within they went off to her side)
        l.backward(); opt.step(); sch.step()
        if i in (0, n - 1): print(say, i, 'in %.2f on %.2f from the film %.2f %.2f smooth %.2f' % (float(l_in), float(l_on), float(l_k), float(pal), float(l_s)), '%.0f s' % (time.time() - t0), flush=True)
    dp = np.where(near, gap, 1.).min(1); print(say, 'deepest now %.1f mm; frames deeper than 2 mm: %d; wrists moved from the film (mm; median, 95 %%, most)' % (dp.min() * 1e3, (dp < -.002).sum()), [np.round(np.percentile(np.linalg.norm(P[HA[s]].detach().numpy() - m['P'][HA[s]], axis=1) * 1e3, [50, 95, 100]), 1).tolist() for s in (0, 1)]); return {k: v.detach().numpy() for k, v in p.items()}, hold.numpy()
def settle(p, fing, hold, say='', n=240):
    """fingers out of her body; those of a hand that rests on her laid along her"""
    with torch.no_grad(): G, P, _ = M.chain({k: T_(v) for k, v in p.items()})
    g, q = full({k: v.numpy() for k, v in G.items()}, {k: v.numpy() for k, v in P.items()}); V, N, b, w, kind, Fc, sf = S.read(); F = len(g); arm = np.isin(b, [*range(7, 26), *range(31, 50), 57, 58, 59, 60, 61, 67, 68, 69, 70, 71]); body = (w * arm).sum(1) < .25; low = (w * np.isin(b, [28, 29, 52, 53])).sum(1) > .5; body &= ~low; Vb, Nb, bb, wb = V[body], N[body], b[body], w[body]; trees = []
    for f in range(F): a, nn = S.skin(Vb, Nb, bb, wb, g[f], q[f]); a = a / K; trees.append((cKDTree(a), a, nn))
    a0, s0 = T_(fing[0]), T_(fing[1]); ang, spr = a0.clone().requires_grad_(), s0.clone().requires_grad_(); opt = torch.optim.Adam([ang, spr], lr=.02); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .002); nb = hold.shape[1] // 2; on = T_(np.stack([hold[:, i * nb + 3:(i + 1) * nb].max(1) for i in (0, 1)], 1)); th = T_(np.array([[.0125, .0115, .0100, .0090]] + [[.0105, .0095, .0085, .0080]] * 4)); lo, hi = T_(FF.LO), T_(FF.HI); dd = lambda a, k_: (((a[2:] - 2 * a[1:-1] + a[:-2]) / k_) ** 2).flatten(1).sum(1).mean()
    for i in range(n + 1):
        X = torch.stack([P[HA[s]][:, None, None] + torch.einsum('fab,fkjb->fkja', G[HA[s]], FF.places(ang[:, s], spr[:, s], s)) for s in (0, 1)], 1)
        if i % 24 == 0:
            x = X.detach().numpy().reshape(F, -1, 3); cp, cn, far = np.zeros_like(x), np.zeros_like(x), np.zeros(x.shape[:2])
            for f in range(F): tr, a, nn = trees[f]; d, ix = tr.query(x[f], k=4); wt = 1 / (d + .002); wt /= wt.sum(1, keepdims=True); cp[f] = (a[ix] * wt[..., None]).sum(1); nv = (nn[ix] * wt[..., None]).sum(1); cn[f] = nv / np.linalg.norm(nv, axis=1, keepdims=True); far[f] = d[:, 0]
            cp, cn, near = (T_(v.reshape((F, 2, 5, 4) + v.shape[2:])) for v in (cp, cn, (far < .06).astype(float)))
        gp = ((X - cp) * cn).sum(-1) - th
        if i == 0: g0 = torch.where(near > 0, gp, torch.ones_like(gp)).detach()
        if i == n: break
        l_in = ((torch.clamp(.0005 - gp, min=0) / .002) ** 2 * near).sum((1, 2, 3)).mean(); c = torch.clamp(gp - .001, min=0) * near; l_on = (torch.clamp(c / .006, max=3.) ** 2 * T_([.2, .7, 1., 1.]) * (c < .035) * on[:, :, None, None] * T_([.4, 1, 1, 1, 1])[:, None]).sum((1, 2, 3)).mean() * .55
        l = l_in + l_on + (((ang - a0) / T_([.42, .22, .22, .22, .22])[:, None]) ** 2).sum((1, 2, 3)).mean() + (((spr - s0) / T_([.38, .10, .10, .10, .10])) ** 2).sum((1, 2)).mean() + (((ang[:, :, 1:-1] - ang[:, :, 2:]) / .45) ** 2).sum((1, 2, 3)).mean() * .3 + ((torch.clamp(lo - ang, min=0) + torch.clamp(ang - hi, min=0)) ** 2).sum((1, 2, 3)).mean() * 300 + dd(ang, .08) + dd(spr, .04); opt.zero_grad(); l.backward(); opt.step(); sch.step()
    g1 = torch.where(near > 0, gp, torch.ones_like(gp)).detach(); print(say, 'fingers in her body: deepest %.1f mm, now %.1f; frames with some deeper than 1 mm %d, now %d; frames with a hand at rest on her L %d R %d' % (float(g0.min()) * 1e3, float(g1.min()) * 1e3, int((g0.amin((1, 2, 3)) < -.001).sum()), int((g1.amin((1, 2, 3)) < -.001).sum()), int((on[:, 0] > .5).sum()), int((on[:, 1] > .5).sum()))); return ang.detach().numpy(), spr.detach().numpy()
def runs(on, least=5):
    o, i = [], 0
    while i < len(on):
        if on[i]:
            j = i
            while j + 1 < len(on) and on[j + 1]: j += 1
            if j - i + 1 >= least: o.append((i, j))
            i = j + 1
        else: i += 1
    return o
def feet(G, P, say=''):
    """what the film itself drifts (its lens slowly coming nearer) out of all of her; then each foot held where it stands. Returns the ankles' places and turns, how all of her is moved, and where each foot stands"""
    F = len(P[0]); q = {}; sp = {}
    for s in (0, 1):
        for k, r in (('h', M.HEEL), ('b', M.BALL)): q[s, k] = P[FT[s]] + np.einsum('fab,b->fa', G[FT[s]], M.mir(r, s) - RR[FT[s]])
    keys = list(q); v = np.stack([np.gradient(gf(q[k], 1.2, axis=0), axis=0) for k in keys], 1) * [1, 0, 1]; h = np.stack([q[k][:, 1] for k in keys], 1); sp = np.linalg.norm(v, axis=2) * 24; w = np.exp(-(sp / .10) ** 2) * SM(.022, .008, h) + 1e-6; w = w ** 2; drift = (v * w[..., None]).sum(1) / w.sum(1, keepdims=True); sure = SM(.0002, .05, w.sum(1)); drift = gf(drift * sure[:, None], 2., axis=0); O = -np.cumsum(drift, axis=0); O -= O[0]; print(say, 'the film drifts (cm)', np.round(O[::24] * -100, 1)[:, [0, 2]].tolist())
    A = {s: P[FT[s]] + O for s in (0, 1)}; R_ = {s: G[FT[s]].copy() for s in (0, 1)}; stands = {0: [], 1: []}
    for s in (0, 1):
        pts = {k: q[s, k] + O for k in 'hb'}; spd = {k: np.linalg.norm(np.gradient(gf(pts[k], 1.2, axis=0), axis=0) * [1, 0, 1], axis=1) * 24 for k in 'hb'}; W_ = {}; Lk = {}
        for k in 'hb':
            on = (spd[k] < .13) & (pts[k][:, 1] < (.020 if k == 'h' else .016)); on = binary_closing(np.pad(on, 3, mode='edge'), np.ones(4))[3:-3]; rs = runs(on); w_ = np.zeros(F); L_ = np.zeros((F, 3)); wl = np.zeros(F) + 1e-9
            for a, b in rs:
                e = np.zeros(F); e[a:b + 1] = 1; e = np.clip(gf(e, 1.3), 0, 1); e = SM(.12, .80, e)
                if a == 0: e[:b - 2] = np.maximum(e[:b - 2], 1. * (np.arange(b - 2) < b - 4))
                if b == F - 1: e[a + 4:] = 1
                c = np.median(pts[k][a:b + 1], 0); c[1] = 0.; L_ += e[:, None] * c; wl += e; w_ = np.maximum(w_, e); stands[s].append((k, a, b, np.round(c, 3).tolist()))
            W_[k] = w_; Lk[k] = L_ / wl[:, None]
        flat = np.minimum(W_['h'], W_['b'])
        # flat on the ground: turned as the two places say; else as the film has it
        yaw = np.unwrap(np.arctan2(R_[s][:, 0, 2], R_[s][:, 2, 2])); dv = Lk['b'] - Lk['h']; r0 = M.mir(M.BALL - M.HEEL, s); y0 = np.arctan2(r0[0], r0[2]); yl = np.arctan2(dv[:, 0], dv[:, 2]) - y0; yl = yaw + (yl - yaw + np.pi) % (2 * np.pi) - np.pi; tilt = Ro.from_matrix(np.einsum('fba,fbc->fac', Ro.from_rotvec(np.c_[0 * yaw, yaw, 0 * yaw]).as_matrix(), R_[s])).as_rotvec(); yn = yaw + (yl - yaw) * flat; tilt = tilt * (1 - flat)[:, None]; tilt[:, 2] *= 1 - .7 * W_['b']; R2 = Ro.from_rotvec(np.c_[0 * yn, yn, 0 * yn]).as_matrix() @ Ro.from_rotvec(tilt).as_matrix()
        off = {k: np.einsum('fab,b->fa', R2, M.mir(r, s) - RR[FT[s]]) for k, r in (('h', M.HEEL), ('b', M.BALL))}; now = {k: A[s] + off[k] for k in 'hb'}; wb, wh = W_['b'], W_['h'] * (1 - W_['b']); tot = np.maximum(wb + wh, 1e-9); d = (wb[:, None] * (Lk['b'] - now['b']) + wh[:, None] * (Lk['h'] - now['h'])) / tot[:, None] * np.minimum(wb + wh, 1)[:, None]; A2 = A[s] + d
        lowest = np.minimum((A2 + off['h'])[:, 1], (A2 + off['b'])[:, 1]); A2[:, 1] += gf(np.maximum(-lowest, 0), .8)
        go = np.minimum(*[np.linalg.norm(np.gradient(gf(A2 + off[k], .8, axis=0), axis=0)[:, [0, 2]], axis=1) * 24 for k in 'hb']); up = .015 * SM(.10, .60, go) * (1 - np.maximum(W_['h'], W_['b'])); lowest = np.minimum((A2 + off['h'])[:, 1], (A2 + off['b'])[:, 1]); A2[:, 1] += gf(np.maximum(up - lowest, 0), .9)   # (a foot that goes from one place to another clears the ground: the finder's are a finger's breadth out, and it brushed along it)
        A[s], R_[s] = A2, R2; res = {k: A2 + off[k] for k in 'hb'}
        for k in 'hb': sp_ = np.linalg.norm(np.diff(res[k][:, [0, 2]], axis=0), axis=1) * 1e3; on = np.minimum(W_[k][1:], W_[k][:-1]) > .98; print(say, 'LR'[s], k, 'stands', [(a, b) for kk, a, b, _ in stands[s] if kk == k], 'slides mm a frame', np.round(sp_[on].max(), 2) if on.any() else '-', 'moved from the film mm (median, most)', np.round(np.percentile(np.linalg.norm(d, axis=1) * 1e3, [50, 100]), 1).tolist() if k == 'b' else '')
    return A, R_, O, stands
OPEN = .408   # (how open the same finder sees her eyes in the game when nothing in her face moves: their height by their width)
def opened(f):
    """how open her eyes are in each frame of the film, height by width"""
    d = lambda p, a, b: np.linalg.norm(p[a] - p[b]); return fill([(lambda p: (d(p, 159, 145) / d(p, 33, 133) + d(p, 386, 374) / d(p, 362, 263)) / 2)(x['face']) if 'blend' in x else np.nan for x in f], .8, 3)
def face(f):
    """the sixteen looks of her face (WifeBones.FACE) out of the 52 of the finder; where her eyes look, in her head's space"""
    names = sorted(next(x['blend'] for x in f if 'blend' in x)); B = {k: fill([x['blend'][k] if 'blend' in x else np.nan for x in f], .8, 3) for k in names}; seen = gf(np.array(['blend' in x for x in f], float), 2.); two = lambda k: (B[k + 'Left'] + B[k + 'Right']) / 2; ss = lambda a, b, t: SM(a, b, t); o = np.zeros((len(f), 16))
    sm = two('mouthSmile'); up = two('mouthUpperUp'); jaw = B['jawOpen']; o[:, 3] = np.interp(sm / .75, [0, .06, .17, .45, .60, .76, .90, 1., 1.12, 9], [0, .18, .46, .64, .73, .86, .94, 1., 1.12, 1.12]);   # (the finder calls a beginning smile less than it is)
    o[:, 6] = np.clip((up - .02) / .6, 0, 1.05); o[:, 1] = np.clip((jaw - .03) * 1.1, 0, .8); sq = two('eyeSquint'); o[:, 7] = np.clip(ss(.28, .80, sm) * .85 + np.clip(sq - np.percentile(sq, 20), 0, 1) * .5, 0, 1.05);   # (the two smiles by the same measure they were read by: smiles.py)
    bi = B['browInnerUp']; o[:, 8] = np.clip((bi - np.median(bi)) * 1.0 + .10, 0, 1); o[:, 9] = np.clip(two('browDown') * .5, 0, 1)
    op = opened(f); bl, br = B['eyeBlinkLeft'], B['eyeBlinkRight']; base = np.percentile(np.r_[bl, br], 25); k = lambda b: np.clip((b - base) / max(.80 - base, .2), 0, 1); a, c = k(bl), k(br); o[:, 4] = np.maximum(SM(.08, .95, np.minimum(a, c)), np.clip(1 - op / (OPEN * (1 - .17 * o[:, 7])), 0, .6));   # (.. and a lid that only hangs lower than ours as she looks down or smiles)
    o[:, 15] = SM(.15, .9, a - np.minimum(a, c)); o[:, 13] = np.clip(B['mouthPucker'] - .25, 0, 1) * .8; o[:, 11] = np.clip(two('mouthPress') - .15, 0, 1) * .7
    o *= (.35 + .65 * seen)[:, None]; o[:, 3] = np.maximum(o[:, 3], .35 * (1 - seen)); yaw_ = (B['eyeLookOutLeft'] - B['eyeLookInLeft'] + B['eyeLookInRight'] - B['eyeLookOutRight']) / 2; pit = (two('eyeLookUp') - two('eyeLookDown')); g = np.c_[yaw_ * .55, (pit - np.median(pit)) * .5] * seen[:, None]; return o, gf(g, .8, axis=0), seen
def make(n, least=None):
    m = pickle.load(open(W + 'mo_%s.pkl' % n, 'rb')); f = m['f']; F = len(f)
    for k, s_ in (('yaw', 1.0), ('pos', 1.2), ('hip', 1.2), ('back', 1.2), ('head', 1.0), ('clav', 1.0), ('ua', .7), ('el', .7), ('hand', 1.0), ('th', 1.0), ('kn', 1.0), ('ft', 1.0)): m['p'][k] = gf(m['p'][k], s_, axis=0, mode='nearest').astype(np.float32)
    with torch.no_grad(): G, P, _ = M.chain({k: T_(v) for k, v in m['p'].items()}); m['G'] = {b: v.numpy() for b, v in G.items()}; m['P'] = {b: v.numpy() for b, v in P.items()}
    ang, spr, hr, _ = FF.fit(m, n); calm = np.stack([-FF.fan(s) * [.10, .62, 0, .62, .62] for s in (0, 1)]); spr = (calm[None] + (spr - calm[None]) * .40).astype(np.float32);   # (the finder opens every hand wider than the film does)
    m['p']['hand'] = np.stack([Ro.from_matrix(FF.turned(Ro.from_rotvec(m['p']['hand'][:, s]).as_matrix(), hr[:, s])).as_rotvec() for s in (0, 1)], 1).astype(np.float32)
    with torch.no_grad(): G, P, _ = M.chain({k: T_(v) for k, v in m['p'].items()}); m['G'] = {b: v.numpy() for b, v in G.items()}; m['P'] = {b: v.numpy() for b, v in P.items()}
    p, hold = clear(m, (ang, spr), say=n); fing, spr = settle(p, (ang, spr), hold, n)
    with torch.no_grad(): G, P, L = M.chain({k: T_(v) for k, v in p.items()})
    G = {b: v.numpy() for b, v in G.items()}; P = {b: v.numpy() for b, v in P.items()}; L = {b: v.numpy() for b, v in L.items()}; A, R_, O, st = feet(G, P, n); looks, gaze, seen = face(f); root = P[0] + O
    # her hips no higher than her legs reach
    low = np.zeros(F)
    for s in (0, 1): j = P[M.TH[s]] + O; reach = (np.linalg.norm(RR[M.SH[s]] - RR[M.TH[s]]) + np.linalg.norm(RR[FT[s]] - RR[M.SH[s]])) * .9975; d = A[s] - j; h = np.sqrt(np.maximum(reach ** 2 - d[:, 0] ** 2 - d[:, 2] ** 2, 1e-6)); low = np.maximum(low, -(h + d[:, 1]) * -1 * 0 + np.maximum(-d[:, 1] - h, 0))
    from scipy.ndimage import maximum_filter1d; lo_ = gf(maximum_filter1d(low, 5), 1.5); root = root - np.c_[0 * lo_, lo_, 0 * lo_]; print(n, 'hips lowered for the legs mm (median, most)', np.round(np.percentile(lo_ * 1e3, [50, 100]), 1).tolist())
    knee = {}
    for s in (0, 1):   # (which way a knee points: as GiantPose.Body has it for a leg at rest, turned with her thigh)
        a_, m_, w_ = (RR[k[s]] for k in (M.TH, M.SH, FT)); u = M.u_(w_ - a_); po = M.u_(m_ - (a_ + u * ((m_ - a_) @ u))); po = M.u_(po + [0, 0, .6]); knee[s] = np.einsum('fab,b->fa', G[M.TH[s]], po)
    print(n, 'a knee at rest points', np.round(po, 2).tolist())
    np.savez(W + 'take_%s.npz' % n, root=root, L=np.stack([S.quat(L[b]) for b in (0, 1, 2, 3, 4, 5, 6, 30, 7, 31, 8, 32, 10, 34)], 1), foot=np.stack([A[0], A[1]], 1), footq=np.stack([S.quat(R_[0]), S.quat(R_[1])], 1), knee=np.stack([knee[0], knee[1]], 1), fing=fing, spr=spr, looks=looks, gaze=gaze, O=O, cam=m['cam'], seen=seen, hold=hold, size=m['size']); print(n, 'written; looks (mean)', dict(zip(['worry', 'open', 'round', 'smile', 'blink', 'wide', 'grin', 'cheek', 'browup', 'browdown', 'sad', 'press', 'ee', 'pout', 'lids', 'blinkL'], np.round(looks.mean(0), 2).tolist())))
def cams(names=('v1', 'v3')):
    """the lens each film was taken with and where it stands, frame by frame, in the game's size"""
    import json; o = {}
    for n in names: z = np.load(W + 'take_%s.npz' % n); c = z['cam']; o[n] = dict(f=float(np.exp(c[0])), pitch=float(-c[1]), at=(np.c_[z['O'][:, 0], np.full(len(z['O']), c[2]), c[3] + z['O'][:, 2]] * K).round(3).tolist())
    json.dump(o, open(W + 'cams.json', 'w'))
def pack(names=('v1', 'v3')):
    """whole numbers of 16 bits, a row a frame: her middle, fourteen bones' turns, the feet (places, turns), the knees' ways, thirty finger bends, sixteen looks, the eyes, how the fingers are spread, how her tail of hair is flung (swing.py) (139 a row)"""
    import struct; f = open(W + 'wife_takes.bin', 'wb'); f.write(b'TAKE' + struct.pack('<I', len(names)))
    for n in names:
        z = np.load(W + 'take_%s.npz' % n); F = len(z['root']); p = W + 'swing_%s.npz' % n; fl = np.load(p)['push'] if os.path.exists(p) else np.zeros((F, 2)); q = lambda a: np.where(np.r_[1., np.cumprod(np.sign((a[1:] * a[:-1]).sum(-1)))][:, None] < 0, -a, a); L = np.stack([q(z['L'][:, j]) for j in range(14)], 1); fq = np.stack([q(z['footq'][:, j]) for j in (0, 1)], 1)
        R = np.concatenate([z['root'] * K / 32, L.reshape(F, -1), z['foot'].reshape(F, -1) * K / 32, fq.reshape(F, -1), z['knee'].reshape(F, -1) / np.linalg.norm(z['knee'], axis=2, keepdims=True).repeat(3, 2).reshape(F, -1), z['fing'].reshape(F, -1) / 4, z['looks'] / 2, z['gaze'] / 4, z['spr'].reshape(F, -1) / 4, fl / 4], 1); assert R.shape[1] == 139 and np.abs(R).max() <= 1, (R.shape, np.abs(R).max()); f.write(n.encode().ljust(8, b' ') + struct.pack('<2I', F, 139)); f.write(np.round(R * 32767).astype('<i2').tobytes())
    f.close(); print('takes packed', names, os.path.getsize(W + 'wife_takes.bin') // 1024, 'KiB')
if __name__ == '__main__':
    for n in [a for a in sys.argv[1:] if a != 'pack'] or ([] if 'pack' in sys.argv else ('v1', 'v3')): make(n)
    pack(); cams()
