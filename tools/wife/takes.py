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
HID = {'v1': ((0, 125, 135),)}   # (her left hand while she shows her back: from .. to .. the film does not show it, so there she hides it; how it goes there is otherwise only guessed, and so it may give way)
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
            cp, cn, nr = T_(cp), T_(cn), T_(near.astype(float)); to, un_ = np.zeros((F, nb, 3)), np.zeros((F, nb))
            for s, f0, f1 in HID.get(say, ()):   # (.. for each place of such a hand the nearest line of sight that ends on her)
                j = np.flatnonzero(hd[s * half:(s + 1) * half]) + s * half; un_[f0:f1 + 1, j] = 1.
                for f in range(f0, f1 + 1): a = S.skin(Vb, Nb, bb, wb, g[f], q[f])[0] / K - C_; a /= np.linalg.norm(a, axis=1, keepdims=True); h_ = x[f, j] - C_; l_ = np.linalg.norm(h_, axis=1, keepdims=True); to[f, j] = C_ + a[cKDTree(a).query(h_ / l_)[1]] * l_
            to, un_ = T_(to), T_(un_); eas = 1 - .8 * T_(gf(np.stack([un_[:, :half].max(1).values.numpy(), un_[:, half:].max(1).values.numpy()], 1), 1., axis=0))
        if i == n: break
        first = i < 120
        gp = ((X - cp) * cn).sum(2) - th; l_in = ((torch.clamp(.001 - gp, min=0) / .003) ** 2 * nr * light).sum(1).mean()
        cl = torch.clamp(gp, min=0) * nr; best = torch.where(hold > .3, cl, torch.full_like(cl, 1.)); l_on = 0.
        for q_ in (torch.tensor(~side), torch.tensor(side)): mn = torch.topk(torch.where(q_[None], best, torch.full_like(best, 1.)), 4, dim=1, largest=False).values; hs = torch.where(q_[None], hold, torch.zeros_like(hold)).max(1).values; l_on = l_on + (torch.where(mn < .5, (mn / .004) ** 2, torch.zeros_like(mn)).sum(1) * hs).mean() * .5
        l_k = sum((((p[k] - keep[k]) / s_) ** 2).sum(tuple(range(1, p[k].ndim))).mean() for k, s_ in (('ua', .15), ('el', .18), ('hand', .60), ('clav', .06))); dd = lambda a, k_: (((a[2:] - 2 * a[1:-1] + a[:-2]) / k_) ** 2).sum(tuple(range(1, a.ndim))).mean(); l_s = dd(p['ua'], .04) + dd(p['el'], .04) + dd(p['hand'], .07) + dd(p['clav'], .015)
        pal = 0.
        for s in (0, 1):   # (a hand keeps the way it points; about that way it may turn: so a thumb comes to lie before her thigh and not in it)
            for e_, k0, k1 in ((LONG[s], .10, .17), (ACR[s], .42, .30)): v_ = torch.einsum('fab,b->fa', G[HA[s]], e_); u_ = GK[s] @ e_; an = torch.linalg.norm(v_ - u_, dim=1); pal = pal + (an ** 2 * (sw[:, s] / k0 ** 2 + (1 - sw[:, s]) * eas[:, s] / k1 ** 2)).mean()
        for s in (0, 1):   # (where the film shows a hand it stays on the film's line of sight, freer in depth; the elbow much the same)
            e = P[HA[s]] - want[s]; al = (e * sd[:, s]).sum(1); pe = (e ** 2).sum(1) - al ** 2; pal = pal + (sw[:, s] * (pe / .012 ** 2 + (al / (.014 if first else .05)) ** 2) + (1 - sw[:, s]) * eas[:, s] * (e ** 2).sum(1) / .03 ** 2).mean(); e = P[FA[s]] - T_(m['P'][FA[s]]); al = (e * sd[:, s]).sum(1); pe = (e ** 2).sum(1) - al ** 2; pal = pal + (pe / .03 ** 2 + (al / .09) ** 2).mean()
        pal = pal + ((torch.clamp((X - to).norm(dim=2) - .010, min=0) / .02) ** 2 * un_).sum(1).mean()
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
    g1 = torch.where(near > 0, gp, torch.ones_like(gp)).detach(); print(say, 'fingers in her body: deepest %.1f mm, now %.1f; frames with some deeper than 1 mm %d, now %d; frames with a hand at rest on her L %d R %d' % (float(g0.min()) * 1e3, float(g1.min()) * 1e3, int((g0.amin((1, 2, 3)) < -.001).sum()), int((g1.amin((1, 2, 3)) < -.001).sum()), int((on[:, 0] > .5).sum()), int((on[:, 1] > .5).sum())), 'deeper at (frame, left 0 right 1, finger): %s' % [(int(i_), *[int(t_) for t_ in divmod(int(g1[i_].amin(2).argmin()), 5)], round(float(g1[i_].min()) * 1e3, 1)) for i_ in torch.nonzero(g1.amin((1, 2, 3)) < -.001)[:, 0]]); return ang.detach().numpy(), spr.detach().numpy()
LAID = {'v3': (0, 1, 91, (92, 101, 119, 128))}   # (her left forefinger at her lips as she looks back: hand, finger, which of the finder's 478 places it touches; from when it comes, lies there till, and is away. On a face turned aside the finder sets its places up to a centimetre beside their own: so how far her mouth stands from the film's is told by the finder too, from the game's pictures, as smiled.py has them)
def lay(m, p, fing, first, film, high, n=500):
    """a fingertip laid where the film has it: as far from that place of her face as there, seen through the lens frame by frame, and touching it while it does; the arm goes along (first: the fingers as the film has them; high: how much higher all of her will stand, metres a frame: so much lower stands the lens to her here. Left out, hand and finger were told a place a centimetre off her lips' own, and the finger came up at them aslant)"""
    import smiled as SD, looks as LK; s, k, mark, (a, b, c, d) = LAID[film]; f = m['f']; ix = np.arange(max(a - 6, 0), min(d + 7, len(f))); n_ = len(ix); cam = np.array(m['cam'], float).ravel(); C = np.stack([0 * high[ix], cam[2] - high[ix], 0 * high[ix] + cam[3]], 1); co, si = np.cos(cam[1]), np.sin(cam[1]); w_, h_ = m['size']
    def lens(X): q = X - T_(C); y, z = co * q[..., 1] - si * q[..., 2], -(si * q[..., 1] + co * q[..., 2]); return torch.stack([w_ / 2 + float(np.exp(cam[0])) * q[..., 0] / z, h_ / 2 - float(np.exp(cam[0])) * y / z], -1)
    def way(u): v = np.stack([(u[:, 0] - w_ / 2) / np.exp(cam[0]), -(u[:, 1] - h_ / 2) / np.exp(cam[0]), -np.ones(len(u))], 1); v = np.stack([v[:, 0], co * v[:, 1] + si * v[:, 2], -si * v[:, 1] + co * v[:, 2]], 1); return v / np.linalg.norm(v, axis=1, keepdims=True)
    hand = lambda j: fill([f[i]['hands'][15 + s][2][j, :2] if 15 + s in (f[i].get('hands') or {}) else [np.nan] * 2 for i in ix], .7, 3); face_ = fill([f[i]['face'][mark, :2] if 'face' in f[i] else [np.nan] * 2 for i in ix], .7, 3); rel = hand(8) - face_; q = {k_: T_(v[ix]).clone() for k_, v in p.items()}; keep = {k_: v.clone() for k_, v in q.items()}
    with torch.no_grad(): G, P, _ = M.chain(q)
    H, O = G[5].numpy(), P[5].numpy(); X = np.load(W + 'facemarks.npz')['X'][mark]; path = W + 'smiled_%s.npz' % film; lk = np.stack([np.load(path)[k_][ix] for k_ in ('smile', 'grin', 'open')], 1) if os.path.exists(path) else np.zeros((n_, 3)); sh = LK.shifts(); V = np.load(W + 'head4.npz')['V'].astype(float); near = np.linalg.norm(V - X, axis=1) < .075; D3 = np.stack([sh[k_][near] for k_ in ('smile', 'grin', 'open')]); V = V[near]
    go = SD.ways()[:3, mark]; place_ = lambda i, x: O[i] + (x + [0, .8712, 0] - RR[5]) @ H[i].T; spot = np.stack([place_(i, X + lk[i] @ go) for i in range(n_)]); u = lens(T_(spot)).numpy() + rel; seen_ = W + 'gface_%s.pkl' % film
    if os.path.exists(seen_): g_ = pickle.load(open(seen_, 'rb'))['face']; u = hand(8) + fill([np.asarray(g_[i], float)[mark, :2] - f[i]['face'][mark, :2] if i in g_ and 'face' in f[i] else [np.nan] * 2 for i in ix], 2., 3)
    e = way(u); on = SM(a, b, ix) * (1 - SM(c, d, ix)); ang, spr = T_(fing[0][ix]), T_(fing[1][ix]); tip = lambda A_, S_: P_[HA[s]] + torch.einsum('fab,fb->fa', G_[HA[s]], FF.places(A_[:, s], S_[:, s], s)[:, k, 3]); G_, P_ = G, P; now = tip(ang, spr).detach().numpy(); far = ((now - C) * e).sum(1)
    for i in range(n_):   # (from the lens on along the way: where a fingertip first touches her)
        tr = cKDTree(place_(i, V + np.einsum('k,kvc->vc', lk[i], D3))); t = np.linalg.norm(spot[i] - C[i]) + np.arange(-.060, .020, .0005); hit = np.flatnonzero(tr.query(C[i] + e[i] * t[:, None])[0] < .0082); far[i] = far[i] * (1 - on[i]) + (t[hit[0]] if len(hit) else np.linalg.norm(spot[i] - C[i])) * on[i]
    aim = T_(C + e * far[:, None]); see = SM(a - 4, a + 2, ix) * (1 - SM(d - 2, d + 4, ix)); see = T_(see); wr, kn = T_(hand(0)), T_(hand(5)); el = T_(fill([f[i]['pose'][13 + s, :2] for i in ix], .7, 3)); bend = ang[:, s, k].clone().requires_grad_(); b0 = T_(first[0][ix][:, s, k]); free = ('ua', 'el', 'hand', 'clav'); thumb, wide_ = ang[:, s, 0].clone().requires_grad_(), spr[:, s, 0].clone().requires_grad_(); a0, w0 = T_(first[0][ix][:, s, 0]), T_(first[1][ix][:, s, 0]); ahead_ = lambda g_: g_ / g_.norm(dim=1, keepdim=True); last = ahead_(T_(hand(8) - hand(7))); film_ = {j: T_(hand(j)) for j in (2, 3, 4, 4 * k + 2, 4 * k + 3)}; lo_, hi_ = T_(LO[0]), T_(HI[0])
    GK = T_(m['G'][HA[s]][ix])
    for k_ in free: q[k_].requires_grad_()
    Vb, Nb, bb, wb = (lambda V_, N_, b_, wt_, *r: (lambda ok: (V_[ok], N_[ok], b_[ok], wt_[ok]))((wt_ * np.isin(b_, [*range(7, 26), *range(31, 50), 57, 58, 59, 60, 61, 67, 68, 69, 70, 71])).sum(1) < .25))(*S.read()); gb, pb = full({k_: v.numpy() for k_, v in G.items()}, {k_: v.numpy() for k_, v in P.items()}); Fa, Fn, Fi = (lambda M_: (M_.V / K - [0, .8712, 0], M_.N, M_.C[:, 1] > .0156))(__import__('posed').Model(2, (0,))); ok_ = (np.linalg.norm(Fa - X, axis=1) < .11) & ~Fi & ((Fn * (Fa - [0, X[1] + .02, .03])).sum(1) > 0); Fa, Fn = Fa[ok_], Fn[ok_]; fd, fi = cKDTree(V).query(Fa); D4 = D3[:, fi] * np.clip(1 - (fd - .004) / .006, 0, 1)[None, :, None]   # (her face with what her mouth does, not the inside of her mouth; the rest of her)
    trees = [(lambda a_: (cKDTree(np.r_[a_[0] / K, place_(i, Fa + np.einsum('k,kvc->vc', lk[i], D4))]), np.r_[a_[1], Fn @ H[i].T]))(S.skin(Vb, Nb, bb, wb, gb[i], pb[i])) for i in range(n_)]
    opt = torch.optim.Adam([q[k_] for k_ in free] + [bend, thumb, wide_], lr=.012); sch = torch.optim.lr_scheduler.CosineAnnealingLR(opt, n, .001); dd = lambda a_, k_: (((a_[2:] - 2 * a_[1:-1] + a_[:-2]) / k_) ** 2).flatten(1).sum(1).mean(); R3 = T_([.0145, .0125, .0125] + [.0125, .0115, .0100, .0090] + [.0105, .0095, .0085, .0080] * 4)
    r_ = RR[HA[s]:HA[s] + 16]; pl = r_[4] * .3 + r_[7] * .3 + r_[10] * .2 + r_[13] * .2 - r_[0]; palm = T_(np.stack([pl * .5, pl * .85, (r_[13] - r_[0]) * .5]))
    for i in range(n + 1):
        G_, P_, _ = M.chain(q); A_ = ang.clone(); A_[:, s, k] = bend; A_[:, s, 0] = thumb; S_ = spr.clone(); S_[:, s, 0] = wide_; fp = FF.places(A_[:, s], S_[:, s], s).reshape(n_, 20, 3); x = P_[HA[s]][:, None] + torch.einsum('fab,fjb->fja', G_[HA[s]], torch.cat([palm.expand(n_, 3, 3), fp], 1)); t_ = x[:, 3 + 4 * k + 3]
        if i % 25 == 0:
            y = x.detach().numpy(); cp, cn = np.zeros_like(y), np.zeros_like(y)
            for j in range(n_): d_, i_ = trees[j][0].query(y[j], k=4); wt = 1 / (d_ + .002); wt /= wt.sum(1, keepdims=True); cp[j] = (trees[j][0].data[i_] * wt[..., None]).sum(1); v = (trees[j][1][i_] * wt[..., None]).sum(1); cn[j] = v / np.linalg.norm(v, axis=1, keepdims=True)
            cp, cn = T_(cp), T_(cn)
        if i == n: break
        gp = ((x - cp) * cn).sum(2) - R3; free_ = torch.ones(23); free_[3 + 4 * k + 2:3 + 4 * k + 4] = 0; l_in = ((torch.clamp(.001 - gp, min=0) / .003) ** 2 * free_).sum(1).mean(); pull = (((t_ - aim) / .0015) ** 2).sum(1); dots = lambda z, to, k_: (((lens(z) - to) / k_) ** 2).sum(1); m_ = lambda i_, j_: (x[:, i_] + x[:, j_]) / 2; p1, p2 = torch.stack([x[:, 5], m_(5, 6), x[:, 6]], 1), torch.stack([x[:, 3 + 4 * k], m_(3 + 4 * k, 4 + 4 * k), x[:, 4 + 4 * k], m_(4 + 4 * k, 5 + 4 * k), x[:, 5 + 4 * k], t_], 1); l_t = (sum(dots(x[:, 2 + j], film_[j], k_) for j, k_ in ((2, 8.), (3, 6.), (4, 4.5))) * .7 + dots(x[:, 3 + 4 * k + 1], film_[4 * k + 2], 3.) + dots(x[:, 3 + 4 * k + 2], film_[4 * k + 3], 2.5) + ((ahead_(lens(t_) - lens(x[:, 3 + 4 * k + 2])) - last) ** 2).sum(1) / .12 ** 2 + ((thumb - a0) ** 2).sum(1) / .45 ** 2 + (wide_ - w0) ** 2 / .35 ** 2) * see; l_t = l_t.mean() + ((torch.clamp(.017 - torch.cdist(p1, p2), min=0) / .003) ** 2).sum((1, 2)).mean() + ((torch.clamp(lo_ - thumb, min=0) + torch.clamp(thumb - hi_, min=0)) ** 2).sum(1).mean() * 300 + dd(thumb, .06) + dd(wide_[:, None], .05) + ((((thumb - ang[:, s, 0]) / .03) ** 2).sum(1) + ((wide_ - spr[:, s, 0]) / .03) ** 2) @ (1 - see) / n_   # (her thumb and the finger's own joints where the film has them, thumb and finger not in each other)
        l = l_t + ((pull * .3 + dots(x[:, 3 + 4 * k], kn, 6.) + dots(P_[HA[s]], wr, 8.) + dots(P_[FA[s]], el, 9.) * .6 + ((G_[HA[s]] - GK) ** 2).sum((1, 2)) / .45 ** 2 + ((bend - b0) ** 2).sum(1) / .45 ** 2) * see).mean() + l_in + sum((((q[k_] - keep[k_]) / s_) ** 2).flatten(1).sum(1).mean() for k_, s_ in (('ua', .40), ('el', .40), ('hand', .60), ('clav', .08))) + (((bend - ang[:, s, k]) / .3) ** 2).sum(1).mean() * .2 + sum((((q[k_] - keep[k_]) / .01) ** 2).flatten(1).sum(1) @ (1 - see) / n_ for k_ in free) + dd(q['ua'] - keep['ua'], .03) + dd(q['el'] - keep['el'], .03) + dd(q['hand'] - keep['hand'], .05) + dd(q['clav'] - keep['clav'], .012) + dd(bend, .05)
        opt.zero_grad(); l.backward(); opt.step(); sch.step()
    off = (t_ - aim).detach().norm(dim=1).numpy() * 1e3; lie = (ix >= b) & (ix <= c); print(film, 'fingertip at her lips: off by mm (median, most) %.1f %.1f while it lies there (it was %.1f %.1f off); wrist, knuckle, elbow off the film, dots:' % (np.median(off[lie]), off[lie].max(), *(lambda z: (np.median(z), z.max()))(np.linalg.norm(now - aim.numpy(), axis=1)[lie] * 1e3)), [round(float(np.median((lens(z) - to).detach().norm(dim=1).numpy()[lie])), 1) for z, to in ((P_[HA[s]], wr), (x[:, 3 + 4 * k], kn), (P_[FA[s]], el))], 'the rest of the hand is nowhere nearer to her than %.1f mm' % (float((gp + (1 - free_)).min()) * 1e3))
    p = {k_: v.copy() for k_, v in p.items()}; an = fing[0].copy()
    for k_ in free: p[k_][ix, s] = q[k_].detach().numpy()[:, s]
    sp = fing[1].copy(); an[ix, s, k] = bend.detach().numpy(); an[ix, s, 0] = thumb.detach().numpy(); sp[ix, s, 0] = wide_.detach().numpy(); print(film, 'the finger\'s joints off the film, dots: middle %.1f, end %.1f; its last bone slopes %s degrees, in the film %s' % (*(float(np.median((lens(x[:, 3 + 4 * k + j]) - film_[4 * k + 1 + j]).detach().norm(dim=1).numpy()[lie])) for j in (1, 2)), *((lambda g_: np.degrees(np.arctan2(-g_[lie][::5, 1], g_[lie][::5, 0])).round().astype(int).tolist())(g_) for g_ in (ahead_(lens(t_) - lens(x[:, 3 + 4 * k + 2])).detach().numpy(), last.numpy())))); print(film, 'thumb: tip off the film, dots, %.1f, joint %.1f' % tuple(float(np.median((lens(x[:, 2 + j]) - film_[j]).detach().norm(dim=1).numpy()[lie])) for j in (4, 3))); return p, (an, sp)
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
SOLE = {'h': (M.HEEL, .010), 'b': (RR[M.TOE[0]] * [1, 0, 1], float(RR[M.TOE[0]][1]))}   # (her heel is round and rolls on the ground about a place so far above it; her heel up, her toes lie on the ground and she bends over where they begin (WifeBones.HEEL, BALL))
def sole(k, s, R):
    """from her ankle to the lowest place of her heel or the ball of her foot, her foot turned so"""
    r, up = SOLE[k]; return np.einsum('fab,b->fa', R, M.mir(r + np.array([0, up, 0]), s) - RR[FT[s]]) - np.array([0, up, 0])
def bridged(on, at, F, say=''):
    """somebody who does not leap has always a foot on the ground. Where for a moment neither is told to stand (the finder's feet wander as she turns on one of them): the place that hardly moves meanwhile is stood on; and where both feet do move, the one that stood
    stays until the middle of it, and the other has taken its next place just before. on: (foot, heel or ball) -> runs of frames; at: where those places are"""
    up = np.ones(F, bool); join = lambda k, a, b: on.__setitem__(k, sorted([r for r in on[k] if r[1] < a - 1 or r[0] > b + 1] + [(min([a] + [r[0] for r in on[k] if a - 1 <= r[1] <= b + 1]), max([b] + [r[1] for r in on[k] if a - 1 <= r[0] <= b + 1]))]))
    for rs in on.values():
        for a, b in rs: up[a:b + 1] = False
    for a, b in runs(up, 1):
        if a == 0 or b == F - 1: continue
        h_ = {k: at[k][a:b + 1, 1].mean() for k in at}; go = {k: np.linalg.norm((at[k][b + 1] - at[k][a - 1])[[0, 2]]) for k in at if h_[k] < max(min(h_.values()), 0) + .012}; k = min(go, key=go.get, default=None); was = max((r[1], k_) for k_, rs in on.items() for r in rs if r[1] < a)[1]; nxt = min(((r[0], k_) for k_, rs in on.items() for r in rs if b < r[0] < b + 5 and k_[0] != was[0]), default=None)
        if k is not None and go[k] < (.050 if nxt else .100): join(k, a, b); print(say, 'neither foot told to stand', (a, b), 'on', k, 'which moves %.0f mm' % (go[k] * 1e3)); continue
        if nxt is None: print(say, 'nothing to stand on', (a, b)); continue
        nxt = nxt[1]; h = (a + b + 1) // 2; print(say, 'neither foot told to stand', (a, b), 'from', was, 'to', nxt, 'at', h)
        i = next(i for i, r in enumerate(on[was]) if r[1] == max(q[1] for q in on[was] if q[1] < a)); on[was][i] = (on[was][i][0], h + 1); i = next(i for i, r in enumerate(on[nxt]) if r[0] > b); on[nxt][i] = (h, on[nxt][i][1])
    return on
TOES = 5.   # (the finder sees the tip of a shoe at her big toe, not in its middle: laid over the films, at twenty places where a foot stands, her shoes point so many degrees more outward than it says)
def feet(G, P, say=''):
    """what the film itself drifts (its lens slowly coming nearer) out of all of her; then each foot held where it stands. Returns the ankles' places and turns, how all of her is moved, and where each foot stands"""
    G = {FT[s]: G[FT[s]] @ Ro.from_euler('y', [TOES, -TOES][s], degrees=True).as_matrix() for s in (0, 1)}; F = len(P[0]); q = {}; sp = {}
    for s in (0, 1):
        for k in 'hb': q[s, k] = P[FT[s]] + sole(k, s, G[FT[s]])
    keys = list(q); v = np.stack([np.gradient(gf(q[k], 1.2, axis=0), axis=0) for k in keys], 1) * [1, 0, 1]; h = np.stack([q[k][:, 1] for k in keys], 1); sp = np.linalg.norm(v, axis=2) * 24; w = np.exp(-(sp / .10) ** 2) * SM(.022, .008, h) + 1e-6; w = w ** 2; drift = (v * w[..., None]).sum(1) / w.sum(1, keepdims=True); sure = SM(.0002, .05, w.sum(1)); drift = gf(drift * sure[:, None], 2., axis=0); O = -np.cumsum(drift, axis=0); O -= O[0]; print(say, 'the film drifts (cm)', np.round(O[::24] * -100, 1)[:, [0, 2]].tolist())
    A = {s: P[FT[s]] + O for s in (0, 1)}; R_ = {s: G[FT[s]].copy() for s in (0, 1)}; stands = {0: [], 1: []}; at = {k: q[k] + O for k in keys}; down = {}
    for k in keys: spd = np.linalg.norm(np.gradient(gf(at[k], 1.2, axis=0), axis=0) * [1, 0, 1], axis=1) * 24; down[k] = runs(binary_closing(np.pad((spd < .13) & (at[k][:, 1] < (.020 if k[1] == 'h' else .016)), 3, mode='edge'), np.ones(4))[3:-3])
    down = bridged(down, at, F, say)
    for s in (0, 1):
        pts = {k: at[s, k] for k in 'hb'}; W_ = {}; Lk = {}
        for k in 'hb':
            rs = down[s, k]; w_ = np.zeros(F); L_ = np.zeros((F, 3)); wl = np.zeros(F) + 1e-9
            for a, b in rs:
                e = np.zeros(F); e[max(a - 1, 0):b + 2] = 1; e = np.clip(gf(e, 1.3), 0, 1); e = SM(.12, .80, e)   # (it is where it will stand as it comes down, and still there as it leaves)
                if a == 0: e[:b - 2] = np.maximum(e[:b - 2], 1. * (np.arange(b - 2) < b - 4))
                if b == F - 1: e[a + 4:] = 1
                c = np.median(pts[k][a:b + 1], 0); c[1] = 0.; L_ += e[:, None] * c; wl += e; w_ = np.maximum(w_, e); stands[s].append((k, a, b, np.round(c, 3).tolist()))
            W_[k] = w_; Lk[k] = L_ / wl[:, None]
        flat = np.minimum(W_['h'], W_['b'])
        # flat on the ground: turned as the two places say; else as the film has it
        yaw = np.unwrap(np.arctan2(R_[s][:, 0, 2], R_[s][:, 2, 2])); dv = Lk['b'] - Lk['h']; r0 = M.mir(SOLE['b'][0] - SOLE['h'][0], s); y0 = np.arctan2(r0[0], r0[2]); yl = np.arctan2(dv[:, 0], dv[:, 2]) - y0; yl = yaw + (yl - yaw + np.pi) % (2 * np.pi) - np.pi; tilt = Ro.from_matrix(np.einsum('fba,fbc->fac', Ro.from_rotvec(np.c_[0 * yaw, yaw, 0 * yaw]).as_matrix(), R_[s])).as_rotvec(); yn = yaw + (yl - yaw) * flat; tilt = tilt * (1 - flat)[:, None]; tilt[:, 2] *= 1 - .7 * W_['b']; R2 = Ro.from_rotvec(np.c_[0 * yn, yn, 0 * yn]).as_matrix() @ Ro.from_rotvec(tilt).as_matrix()
        off = {k: sole(k, s, R2) for k in 'hb'}; now = {k: A[s] + off[k] for k in 'hb'}; wb, wh = W_['b'], W_['h'] * (1 - W_['b']); tot = np.maximum(wb + wh, 1e-9); d = (wb[:, None] * (Lk['b'] - now['b']) + wh[:, None] * (Lk['h'] - now['h'])) / tot[:, None] * np.minimum(wb + wh, 1)[:, None]; A2 = A[s] + d
        go = np.minimum(*[np.linalg.norm(np.gradient(gf(A2 + off[k], .8, axis=0), axis=0)[:, [0, 2]], axis=1) * 24 for k in 'hb']); up = .011 * SM(.06, .50, go)
        for _ in range(4): lowest = np.minimum((A2 + off['h'])[:, 1], (A2 + off['b'])[:, 1]); A2[:, 1] += gf(np.maximum(up - lowest, 0), .8)   # (a foot that goes from one place to another clears the ground: the finder's are a finger's breadth out, and it brushed along it)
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
def headed(m, n):
    """her head turned as the film shows it where no face was found (headturn.py), all of the turn from her chest up shared by her neck as ever"""
    p = W + 'headturn_%s.npz' % n
    if not os.path.exists(p): return
    z = np.load(p); H = m['G'][5]; F = len(H); c = -float(m['cam'][1]); C = np.array([[1, 0, 0], [0, np.cos(c), -np.sin(c)], [0, np.sin(c), np.cos(c)]]); d = np.zeros((F, 3)); on = np.zeros(F); d[z['i']] = Ro.from_matrix(np.einsum('ab,fbc,fdc->fad', C, z['R'], H[z['i']])).as_rotvec(); on[z['i']] = z['on']; d = gf(d * on[:, None], .8, axis=0); was = m['p']['head'].copy(); m['p']['head'] = Ro.from_matrix(np.einsum('fba,fbc->fac', m['G'][2], Ro.from_rotvec(d).as_matrix() @ H)).as_rotvec().astype(np.float32); m['p']['head'] = np.where((on > 0)[:, None], m['p']['head'], was)
    print(n, 'her head turned where the film shows no face: by up to %.0f degrees (frame %d); from her chest it is then turned most %.0f (before %.0f)' % (np.degrees(np.linalg.norm(d, axis=1)).max(), np.linalg.norm(d, axis=1).argmax(), np.degrees(np.linalg.norm(m['p']['head'], axis=1)).max(), np.degrees(np.linalg.norm(was, axis=1)).max()))
EYES = [33, 133, 263, 362, 159, 145, 386, 374]   # (the finder's own marks about her eyes; 152 is the point of her chin)
def swayed(m, n):
    """her neck leant until her head stands where the film has it: as she steps, it sways against her shoulders. Told by the middle of her eyes and the point of her chin; seen from the side or from behind by her whole head laid on the film (headturn.py). Gives back how much higher all of her has to stand for it, metres a frame"""
    from headturn import MID; from scipy.signal import savgol_filter; mid = MID / K; w_, h_ = m['size']; f = m['f']; F = len(f); lg, pi_, y_, zc = (float(a) for a in m['cam']); fo, c, s = np.exp(lg), np.cos(pi_), np.sin(pi_)
    def see(P): q = P - [0, y_, zc]; z = -(s * q[:, 1] + c * q[:, 2]); return np.stack([w_ / 2 + fo * q[:, 0] / z, h_ / 2 - fo * (c * q[:, 1] - s * q[:, 2]) / z], 1), z
    def at(neck):
        with torch.no_grad(): G, P, _ = M.chain({k: T_(neck if k == 'neck' else v) for k, v in m['p'].items()})
        G5 = G[5].numpy().astype(float); return P[5].numpy().astype(float) + G5 @ mid, G5
    q = np.array([(lambda a: (a[EYES].mean(0) + a[152]) / 2)(np.asarray(x['face'], float)[:, :2]) if 'face' in x else [np.nan] * 2 for x in f]); p = W + 'headturn_%s.npz' % n; neck = m['p']['neck'].astype(float); first = neck.copy(); a, H = at(neck); a, z = see(a); ahead = H[:, :, 2] @ [0, s, c]; say = []
    if os.path.exists(p):
        h = np.load(p); t = np.full((F, 2), np.nan); t[h['i']] = h['mid'] if 'mid' in h.files else np.nan; k = np.isfinite(t[:, 0]); by = np.where(k, 1 - SM(.45, .70, ahead) * np.isfinite(q[:, 0]), 0.)   # (the finder's marks are less exact the more her face is turned away)
        d = (q - t)[k & (by < .9)]; say = 'where both tell it they differ by dots (middle, spread) %s %s' % (np.nanmedian(d, 0).round(1).tolist(), np.nanstd(d, 0).round(1).tolist()); q = np.where(by[:, None] > 0, np.nan_to_num(q) * (1 - by)[:, None] + np.nan_to_num(t) * by[:, None], q)
    q = a - savgol_filter(fill(a - q, .01, 3), 7, 3, axis=0, mode='nearest'); was = a - q   # (where nothing tells it, as much off as before and after)
    for _ in range(5):
        J = np.stack([(see(at(neck + np.eye(2)[j] * .02)[0])[0][:, 0] - a[:, 0]) / .02 for j in (0, 1)], 1); neck = np.clip(neck - J * ((a - q)[:, 0] / ((J ** 2).sum(1) + 100.))[:, None], -.42, .42); a, z = see(at(neck)[0])
    m['p']['neck'] = neck.astype(np.float32); up = np.clip((a - q)[:, 1] * z / fo / c, -.030, .030); print(n, 'her head off the film, dots (half, nine tenths, most) %s, by leaning her neck %s; leant most %.0f degrees forward or back, %.0f to a side (before %.0f, %.0f); all of her higher by mm (least, middle, most) %s' % (np.percentile(np.hypot(*was.T), [50, 90, 100]).round(1).tolist(), np.percentile(np.abs((a - q)[:, 0]), [50, 90, 100]).round(1).tolist(), *np.degrees(np.abs(neck).max(0)), *np.degrees(np.abs(first).max(0)), np.round(np.percentile(up, [0, 50, 100]) * 1e3).tolist()), *([say] if say else [])); return up
def standing(G, P, n, m):
    """where her feet stand: by the table read off the film (steps.py), if her legs were laid by it"""
    if 'O' not in m: return feet(G, P, n)
    import steps; A, R_, st = steps.stand(G, P, n, m['O']); return A, R_, m['O'], st
LIFT = .012, .003   # (so far a heel comes up where a leg does not reach the ground, before her hips go lower; the second where it was read off the film that it stands)
def heeled(A, R_, st, hip, lift=LIFT[0]):
    """where a leg is too short for how high her hips stand, she comes up on the ball of her foot a little, as anybody does (A, R_: the ankles' places and turns, changed here); returns how much too short the legs still are"""
    from scipy.ndimage import maximum_filter1d; F = len(hip[0]); low = np.zeros(F); o = []
    for s in (0, 1):
        L = (np.linalg.norm(RR[M.SH[s]] - RR[M.TH[s]]) + np.linalg.norm(RR[FT[s]] - RR[M.SH[s]])) * .9975; short = lambda a: (lambda d: np.maximum(-d[:, 1] - np.sqrt(np.maximum(L ** 2 - d[:, 0] ** 2 - d[:, 2] ** 2, 1e-6)), 0))(a - hip[s]); on = np.zeros(F)
        for k, a, b, _ in st[s]: on[a:b + 1] = np.maximum(on[a:b + 1], k == 'b')
        u = gf(maximum_filter1d(np.minimum(short(A[s]) * 1.1, lift), 5), 1.5) * gf(on, 1.3); r = np.einsum('fab,b->fa', R_[s], RR[FT[s]] - M.mir(SOLE['b'][0] + [0, SOLE['b'][1], 0], s)); ax = R_[s][:, :, 0]; t = np.zeros(F); turn = lambda t: Ro.from_rotvec(ax * t[:, None]).as_matrix()
        for _ in range(4): e = u - (np.einsum('fab,fb->fa', turn(t), r) - r)[:, 1]; g = ((np.einsum('fab,fb->fa', turn(t + .01), r) - np.einsum('fab,fb->fa', turn(t), r))[:, 1]) / .01; t = np.clip(t + e / np.where(np.abs(g) < .02, .02 * np.sign(g + 1e-9), g), -.3, .3)
        A[s] = A[s] + np.einsum('fab,fb->fa', turn(t), r) - r; R_[s] = turn(t) @ R_[s]; low = np.maximum(low, short(A[s])); o.append('%.1f mm (%.1f degrees) in %d frames' % (u.max() * 1e3, np.degrees(np.abs(t)).max(), (u > .001).sum()))
    return low, o
def make(n, least=None):
    m = pickle.load(open(W + 'mo_%s.pkl' % n, 'rb')); f = m['f']; F = len(f)
    for k, s_ in (('yaw', 1.0), ('pos', .7), ('hip', .9), ('back', .9), ('rib', .9), ('neck', .9), ('head', 1.0), ('clav', 1.0), ('ua', .7), ('el', .7), ('hand', 1.0), ('th', .7), ('kn', .7), ('ft', .8)):
        if k in m['p'] and not ('O' in m and k in ('th', 'kn', 'ft')): m['p'][k] = gf(m['p'][k], s_, axis=0, mode='nearest').astype(np.float32)
    with torch.no_grad(): G, P, _ = M.chain({k: T_(v) for k, v in m['p'].items()}); m['G'] = {b: v.numpy() for b, v in G.items()}; m['P'] = {b: v.numpy() for b, v in P.items()}; headed(m, n); up = swayed(m, n)
    ang, spr, hr, _ = FF.fit(m, n); calm = np.stack([-FF.fan(s) * [.10, .62, 0, .62, .62] for s in (0, 1)]); spr = (calm[None] + (spr - calm[None]) * .40).astype(np.float32);   # (the finder opens every hand wider than the film does)
    m['p']['hand'] = np.stack([Ro.from_matrix(FF.turned(Ro.from_rotvec(m['p']['hand'][:, s]).as_matrix(), hr[:, s])).as_rotvec() for s in (0, 1)], 1).astype(np.float32)
    with torch.no_grad(): G, P, _ = M.chain({k: T_(v) for k, v in m['p'].items()}); m['G'] = {b: v.numpy() for b, v in G.items()}; m['P'] = {b: v.numpy() for b, v in P.items()}
    p, hold = clear(m, (ang, spr), say=n); first = (ang, spr); fing, spr = settle(p, first, hold, n)
    with torch.no_grad(): G, P, L = M.chain({k: T_(v) for k, v in p.items()})
    G = {b: v.numpy() for b, v in G.items()}; P = {b: v.numpy() for b, v in P.items()}; A, R_, O, st = standing(G, P, n, m); looks, gaze, seen = face(f); O_ = O + np.c_[0 * up, up, 0 * up]; root = P[0] + O_
    # her hips no higher than her legs reach
    low, hl = heeled(A, R_, st, {s: P[M.TH[s]] + O_ for s in (0, 1)}, LIFT['O' in m]); from scipy.ndimage import maximum_filter1d; lo_ = gf(maximum_filter1d(low, 5), 1.5); root = root - np.c_[0 * lo_, lo_, 0 * lo_]; print(n, 'heels lifted for the legs, left', hl[0], 'right', hl[1]); print(n, 'hips lowered for the legs mm (median, most)', np.round(np.percentile(lo_ * 1e3, [50, 100]), 1).tolist()); lo = np.min([(A[s] + sole(k, s, R_[s]))[:, 1] for s in (0, 1) for k in 'hb'], 0) * 1e3; print(n, 'the lower of her soles over the ground: mm (least, most)', np.round([lo.min(), lo.max()], 1).tolist(), 'at', int(lo.argmax()))
    if n in LAID: pickle.dump((m, p, (fing, spr), first, up - lo_), open(W + 'lay_%s.pkl' % n, 'wb')); p, (fing, spr) = lay(m, p, (fing, spr), first, n, up - lo_)
    with torch.no_grad(): L = {b: v.numpy() for b, v in M.chain({k: T_(v) for k, v in p.items()})[2].items()}
    knee = {}
    for s in (0, 1):   # (which way a knee points: as GiantPose.Body has it for a leg at rest, turned with her thigh)
        a_, m_, w_ = (RR[k[s]] for k in (M.TH, M.SH, FT)); u = M.u_(w_ - a_); po = M.u_(m_ - (a_ + u * ((m_ - a_) @ u))); po = M.u_(po + [0, 0, .6]); knee[s] = np.einsum('fab,b->fa', G[M.TH[s]], po)
    print(n, 'a knee at rest points', np.round(po, 2).tolist())
    np.savez(W + 'take_%s.npz' % n, root=root, L=np.stack([S.quat(L[b]) for b in (0, 1, 2, 3, 4, 5, 6, 30, 7, 31, 8, 32, 10, 34)], 1), foot=np.stack([A[0], A[1]], 1), footq=np.stack([S.quat(R_[0]), S.quat(R_[1])], 1), knee=np.stack([knee[0], knee[1]], 1), fing=fing, spr=spr, looks=looks, gaze=gaze, O=O, cam=m['cam'], seen=seen, hold=hold, size=m['size']); print(n, 'written; looks (mean)', dict(zip(['worry', 'open', 'round', 'smile', 'blink', 'wide', 'grin', 'cheek', 'browup', 'browdown', 'sad', 'press', 'ee', 'pout', 'lids', 'blinkL'], np.round(looks.mean(0), 2).tolist())))
def heads(n):
    f = pickle.load(open(W + n + '.pkl', 'rb'))['f']; q = fill([np.r_[x['pose'][0, :2], np.linalg.norm(x['pose'][[11, 12], :2].mean(0) - x['pose'][[23, 24], :2].mean(0))] if 'pose' in x else [np.nan] * 3 for x in f], .4, 3); r = np.maximum(q[:, 2], 60) * .52; return np.stack([q[:, 0] - r, q[:, 1] - 1.1 * r, q[:, 0] + r, q[:, 1] + .9 * r], 1).astype(int).tolist()
def cams(names=('v1', 'v3')):
    """the lens each film was taken with and where it stands, frame by frame, in the game's size; and the square of the film her head is in (as the finder looks at it: mpvid.py)"""
    import json; o = {}
    for n in names: z = np.load(W + 'take_%s.npz' % n); c = z['cam']; o[n] = dict(f=float(np.exp(c[0])), pitch=float(-c[1]), at=(np.c_[z['O'][:, 0], np.full(len(z['O']), c[2]), c[3] + z['O'][:, 2]] * K).round(3).tolist(), face=heads(n))
    json.dump(o, open(W + 'cams.json', 'w'))
LID = {'v1': [{84: (.95, -17), 88: (.90, -17), 90: (.84, -16), 92: (.71, -15), 94: (.62, -14), 96: (.55, -14), 99: (.51, -14), 102: (.55, -14), 105: (.57, -15), 108: (.68, -16), 110: (.80, -17), 112: (.92, -17), 114: (.92, -12), 115: (.66, -8), 116: (.38, -3), 117: (.27, 0), 118: (.20, 2)}, {141: (.62, -6), 142: (.92, -12), 145: (.95, -15), 148: (.86, -15), 152: (.80, -15), 156: (.84, -15), 160: (.93, -14), 161: (.85, -10), 162: (.58, -6)}],
       'v3': [{56: (1., -17), 60: (.94, -16), 64: (.85, -14), 78: (.55, -10), 81: (.55, -10), 83: (.75, -12), 85: (.92, -14), 88: (.96, -14), 89: (.90, -12), 90: (.75, -9), 91: (.50, -5), 92: (.28, -2)}]}   # (her lids and how far down she looks, degrees, as seen by eye frame by frame in the films, where she is seen from the side: the finder finds no eyes there)
def lidded(n, lk, gaze):
    for h in LID.get(n, []): k = sorted(h); t = np.arange(len(lk)); on = np.interp(t, [k[0] - 1, k[0], k[-1], k[-1] + 1], [0, 1, 1, 0]); v = np.stack([np.interp(t, k, [h[j][c] for j in k]) for c in (0, 1)], 1); lk[:, 4] = lk[:, 4] * (1 - on) + v[:, 0] * on; lk[:, 5] *= 1 - on; lk[:, 15] *= 1 - on; gaze[:, 1] = gaze[:, 1] * (1 - on) + np.radians(v[:, 1]) * on
    return lk, gaze
def mouthed(n, lk):
    """the looks as they were read the second time (smiled.py), if they were; kept for whoever draws her with them and reads her again"""
    lk = lk.copy(); p = W + 'smiled_%s.npz' % n
    if os.path.exists(p):
        import smiled as SD; q = np.load(p)
        for k in q.files: lk[:, SD.FACE.index(k)] = q[k]
        lk[:, [11, 13]] *= 1 - np.clip((lk[:, 6:7] + lk[:, 1:2]) * 2, 0, 1)   # (lips drawn back over her teeth are neither pressed nor pursed)
    return lk
def pack(names=('v1', 'v3')):
    """whole numbers of 16 bits, a row a frame: her middle, fourteen bones' turns, the feet (places, turns), the knees' ways, thirty finger bends, sixteen looks, the eyes, how the fingers are spread, how her tail of hair is flung (swing.py) (139 a row)"""
    import struct; f = open(W + 'wife_takes.bin', 'wb'); f.write(b'TAKE' + struct.pack('<I', len(names)))
    for n in names:
        z = np.load(W + 'take_%s.npz' % n); F = len(z['root']); p = W + 'swing_%s.npz' % n; fl = np.load(p)['push'] if os.path.exists(p) else np.zeros((F, 2)); q = lambda a: np.where(np.r_[1., np.cumprod(np.sign((a[1:] * a[:-1]).sum(-1)))][:, None] < 0, -a, a); L = np.stack([q(z['L'][:, j]) for j in range(14)], 1); fq = np.stack([q(z['footq'][:, j]) for j in (0, 1)], 1)
        lk, gaze = lidded(n, mouthed(n, z['looks']), z['gaze'].copy()); np.save(W + 'looks_%s.npy' % n, lk)
        R = np.concatenate([z['root'] * K / 32, L.reshape(F, -1), z['foot'].reshape(F, -1) * K / 32, fq.reshape(F, -1), z['knee'].reshape(F, -1) / np.linalg.norm(z['knee'], axis=2, keepdims=True).repeat(3, 2).reshape(F, -1), z['fing'].reshape(F, -1) / 4, lk / 2, gaze / 4, z['spr'].reshape(F, -1) / 4, fl / 4], 1); assert R.shape[1] == 139 and np.abs(R).max() <= 1, (R.shape, np.abs(R).max()); f.write(n.encode().ljust(8, b' ') + struct.pack('<2I', F, 139)); f.write(np.round(R * 32767).astype('<i2').tobytes())
    f.close(); print('takes packed', names, os.path.getsize(W + 'wife_takes.bin') // 1024, 'KiB')
if __name__ == '__main__':
    for n in [a for a in sys.argv[1:] if a != 'pack'] or ([] if 'pack' in sys.argv else ('v1', 'v3')): make(n)
    pack(); cams()
