"""Her two smiles as the films show them (smiles.py: how the finder's 478 places go) carried onto the base head: the skin between the places bends like a thin plate,
   the lips' two halves each with their own, what lies deep in the mouth stays; the lower teeth go down with the jaw. shifts() -> {name: (all base points, 3)}"""
import os, numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, scipy.sparse.csgraph as cg, base as B, loops as LP, smiles as SM
from functools import lru_cache
from place import *
def SS(a, b, t): u = np.clip((t - a) / (b - a), 0, 1); return u * u * (3 - 2 * u)
STIFF = float(os.environ.get('STIFF', 30000))
UP_IN = [78, 80, 81, 82, 13, 312, 311, 310, 308]; LO_IN = [95, 178, 87, 14, 317, 402, 324]; BAD = [132, 234, 407, 191, 88, 415, 318]
OUT_UP = [61, 185, 40, 39, 37, 0, 267, 269, 270, 409, 291]; OUT_LO = [146, 91, 181, 84, 17, 314, 405, 321, 375]; MID_UP = [76, 184, 74, 73, 72, 11, 302, 303, 304, 408, 306]; MID_LO = [77, 90, 180, 85, 16, 315, 404, 320, 307]
@lru_cache(None)
def net():
    """the body's net about her face: points, edges, each lip's own points told by the way over the skin"""
    F = B.read()[2][B.read()[4]['body']]; E = B.edges(F); V = np.load(W + 'head4.npz')['V'].astype(float)[:B.NV]; l = np.linalg.norm(V[E[:, 0]] - V[E[:, 1]], axis=1); G = sp.coo_matrix((np.r_[l, l], (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), (B.NV, B.NV)).tocsr(); z = np.load(W + 'facemarks.npz'); near = lambda i: int(z['I'][i][np.argmax(z['S'][i])]); d = cg.dijkstra(G, indices=[near(164), near(18)]); return V, F, E, G, d[0] < d[1], z['I'], z['S']
@lru_cache(None)
def marks():
    """where each of the finder's places lies on the net (points, shares), those of the lips on their own lip; and its way in each smile, the two sides made one"""
    V, F, E, G, upper, I, S = net(); q = np.load(W + 'smiles.npz', allow_pickle=True); nm = list(q['names']); X = q['X']; P = np.einsum('mk,mkc->mc', S, V[I]); good = np.ones(478, bool); good[468:] = False; good[BAD] = False; s, R, t = SM.sim(X[good], P[good]); mi = np.linalg.norm(X[:, None] * [-1, 1, 1] - X[None], axis=2)[:, :468].argmin(1); D = {}
    more = np.load(W + 'facediff.npz') if os.path.exists(W + 'facediff.npz') else {}   # (what was still missing when a take of hers was laid beside the film: facediff.py)
    for k in ('smile', 'grin'): d = q['D'][nm.index(k)]; d = (d + d[mi] * [-1, 1, 1]) / 2; D[k] = s * d @ R.T * MORE[k] - (s * more[k] @ R.T * dict(smile=.9, grin=.7)[k] if k in more else 0); D[k][LO_IN + OUT_LO + MID_LO] += np.array([0, .0011, 0]) * (k == 'grin') * np.clip(1 - (P[LO_IN + OUT_LO + MID_LO, :1] / .024) ** 2, 0, 1)
    I, S = I.copy(), S.copy(); lipy = P[[13, 14], 1].mean(); ring = np.unique(np.concatenate(LP.both(7264, 7265)[0:1])); face_ = V[:, 2] > .115
    for st, up in ((UP_IN + OUT_UP + MID_UP, True), (LO_IN + OUT_LO + MID_LO, False)):   # (none of them on the other lip)
        c = np.flatnonzero((upper == up) & (np.abs(V[:, 1] - lipy) < .016) & (np.abs(V[:, 0]) < .034) & (V[:, 2] > .108))
        for i in st:
            if i in (61, 291, 78, 308): continue
            if (upper[I[i]] != up).any(): j = c[np.argmin(np.linalg.norm(V[c] - P[i], axis=1))]; I[i] = j; S[i] = [1, 0, 0]
    return I, S, D, np.flatnonzero(good)
TMJ = np.array([0, .583, .040])
MORE = dict(smile=1.32, grin=1.10)   # (the bending skin gives back less than it is told: by so much more)
def jaw(X, deg):
    """how far points go when the jaw opens by so many degrees"""
    a = np.radians(deg); q = X - TMJ; r = q.copy(); r[:, 1] = np.cos(a) * q[:, 1] - np.sin(a) * q[:, 2]; r[:, 2] = np.sin(a) * q[:, 1] + np.cos(a) * q[:, 2]; return (r - q) * [0, 1, 1]
JAWS = dict(open=6.2, round=2.3, ee=1.5, pout=.3, grin=1.6)   # (degrees; the lower teeth and the tongue go with it: mouth.py)
def borne(X, my):
    """how much of the jaw's way the skin outside goes with it: all of it at the chin and along the front of the jaw, less and less back under the chin, none any more where the neck begins (else the skin behind the chin stays, and the chin folds over it)"""
    return SS(.055, .095, X[:, 2]) * SS(.455, .480, X[:, 1]), SS(-.002, -.014, X[:, 1] - my + .30 * np.maximum(np.abs(X[:, 0]) - .02, 0))   # (.. and how much below the mouth it lies)
def spoken(P):
    """the looks of a speaking mouth, set by hand on the same places: {name: (places, ways)}"""
    m = P[[13, 14]].mean(0); lips_u, lips_l = UP_IN + OUT_UP + MID_UP, LO_IN + OUT_LO + MID_LO; cor = [61, 291, 78, 308, 76, 306]; allm = np.arange(468); below = [i for i in allm if i not in lips_u + lips_l + cor and P[i, 1] < m[1] - .009 - .30 * max(abs(P[i, 0]) - .02, 0) and P[i, 1] > .44]; above = [i for i in allm if P[i, 1] > m[1] + .017 and i not in lips_u]; o = {}; x_ = lambda i: P[i, 0] / .0215; mm = .001
    def make(deg, up, lo, co):
        d = {}
        for i in above: d[i] = np.zeros(3)
        j = jaw(P, deg); j_ = j * borne(P, m[1])[0][:, None]
        for i in below: d[i] = j_[i]
        for i in lips_u: d[i] = np.array(up(i), float) * mm
        for i in lips_l: d[i] = j[i] + np.array(lo(i), float) * mm
        for i in cor: d[i] = j[i] * .42 + np.array(co(np.sign(P[i, 0])), float) * mm
        i = np.array(sorted(d)); return i, np.stack([d[k] for k in i])
    mid = lambda i: max(0., 1 - x_(i) ** 2)
    o['open'] = make(JAWS['open'], lambda i: (-1.2 * x_(i), .5 * mid(i) - .9 * (1 - mid(i)), 0), lambda i: (-1.2 * x_(i), .8 * (1 - mid(i)) * 2.2, .5), lambda s: (-1.6 * s, 0, 0))
    o['round'] = make(JAWS['round'], lambda i: (-6.4 * x_(i), 1.1 * mid(i) - .6 * (1 - mid(i)), 2.6 * mid(i) + 1.6), lambda i: (-6.4 * x_(i), -.6 * mid(i) + 1.0 * (1 - mid(i)), 3.0 * mid(i) + 1.6), lambda s: (-6.6 * s, 0, 2.2))
    o['ee'] = make(JAWS['ee'], lambda i: (2.2 * x_(i), .9 * mid(i) + .3, -.6), lambda i: (2.2 * x_(i), -.8 * mid(i) + .4, -.4), lambda s: (2.8 * s, .8, -1.4))
    o['pout'] = make(JAWS['pout'], lambda i: (-2.6 * x_(i), 0, 1.6 * mid(i) + .6), lambda i: (-2.6 * x_(i), .3, 2.0 * mid(i) + .6), lambda s: (-2.8 * s, 0, .8))
    o['sad'] = make(0, lambda i: (.3 * x_(i), -1.7 * (1 - mid(i)), 0), lambda i: (.3 * x_(i), .4 * mid(i) - 1.6 * (1 - mid(i)), .3 * mid(i)), lambda s: (.6 * s, -2.8, -.4))
    o['press'] = make(0, lambda i: (.4 * x_(i), -.55, -.9), lambda i: (.4 * x_(i), .75, -.9), lambda s: (.9 * s, .2, -.8))
    return o
ALONG = np.array([0, .30, .50, .60, .72, .82, .93, 1.])   # (a half of her mouth, from its middle to its corner)
LINE = np.array([0, 0, -.30, -.80, -1.45, -1.65, -1.50, -.70]); THIN = np.array([-.70, -2.0, -2.1, -2.0, -1.7, -1.3, -.6, 0]); GAPE = np.array([0, 0, 0, 0, -.10, -.60, -1.35, 0]); SHORT = np.array([0, 0, 1.0, 1.8, 2.4, 2.1, 1.0, 0]); SAG = np.array([0, 0, 0, -.3, -1.2, -2.3, -2.9, 0]); FULL = np.array([4.7, 2.6, 1.0, .4, 0, 0, 0, 0]); OVER = np.array([-1.5, -1.5, -1.4, -1.2, -.8, -.4, 0, 0]); WIDER = 2.5; HALF = 21.3
def curled(V, upper, m):
    """what the finder's few places do not tell of her smile (seen when many like frames of the films were laid on each other, and the game's beside them): with her lips shut the line between them runs nearly level for
    two thirds of the way and only then turns up, and it ends further out; there her lips stand a hair open, the more on her right; the upper lip is drawn thin at its sides, and the lower one ends before the mouth does. As her teeth show most of that is gone again but the width, and the lower lip hangs away from the upper one right up to the corner, a dark wedge between them (SAG), and the red of her upper lip stands as high in its middle as at rest (FULL). Laughing with her mouth open her lower lip is fuller, and the upper one hangs further over her teeth (OVER).
    millimetres: LINE how far the line goes down, THIN how much of the upper lip's height goes, GAPE how far the lower lip hangs from the upper one, SHORT how far its lower border comes up -> what is added to the smile, to the grin, to the opened mouth: (points, 3) in metres"""
    q = (V - m) * 1e3; x = np.abs(q[:, 0]); sg = np.sign(q[:, 0]); s = x / HALF; c = np.minimum(s, 1); K = lambda v: np.interp(c, ALONG, v); lie = np.interp(c, [0, .26, .5, .72, .81, .89, .94, 1.], [0, .45, .80, .95, 1.2, 1.5, 1.65, 1.5]); t = q[:, 1] - lie
    hu = np.maximum(np.interp(x, [0, 6.25, 13, 17.35, 20.25, 21.85], [7.4, 8.35, 6.35, 4.35, 2.05, .7]) - lie, .8); hl = np.maximum(lie - np.interp(x, [0, 6.9, 12.6, 17.15, 19.95, 21.3], [-9.8, -8.6, -6.65, -3.75, -1.3, .6]), .8)
    gape = K(GAPE) * np.where(q[:, 0] < 0, 1.35, .75); side = 1 - SS(0, 13, x - HALF); past = np.where(upper, 1 - SS(0, 9.5, t - hu), 1 - SS(0, 10, -t - hl)); inn = np.where(upper, SS(0, 1, t / hu), SS(0, 1, -t / hl)); o = []
    for line, thin, gp, wide, sh_ in ((1., 1., 1., WIDER, 1.), (-1.15, -.85, -.80, -.8, 0.)):
        top = K(LINE) * line + K(THIN) * thin + (0 if sh_ else K(FULL)); sag = 0 if sh_ else K(SAG) * np.where(q[:, 0] < 0, 1.15, .85); low = K(SHORT) * sh_ if sh_ else (K(LINE) * line + gape * gp) * .5; e = np.where(upper, K(LINE) * line, K(LINE) * line + gape * gp + sag); dy = (e + (np.where(upper, top, low) - e) * inn) * past * side; dx = wide * np.where(s < 1, c ** 2.5, side) * (1 - SS(1, 14, np.where(upper, t - hu, -t - hl))); o.append(np.stack([sg * dx, dy, -dx * (.35 + .50 * c ** 3)], 1) * 1e-3)
    k = ~upper * (1 - SS(.50, .95, s)); o.append(np.stack([0 * k, -3.0 * inn * past * k + upper * (K(OVER) * (1 - inn) + 1.4 * (1 - SS(.3, .9, s)) * inn) * past * side, 1.6 * np.sin(np.pi * np.clip(-t / hl * .62, 0, 1)) * past * k], 1) * 1e-3); return o
@lru_cache(None)
def shifts():
    V, F, E, G, upper, _, _ = net(); I, S, D, g = marks(); n = len(V); P = np.einsum('mk,mkc->mc', S, V[I]); mouth = V[[520, 523]].mean(0)
    # what moves: the face as far as the ears and the jaw's edge; the mouth's inside dies out behind the lips
    c = P[[1, 6, 152]].mean(0); r = np.linalg.norm((V - [0, mouth[1] + .012, mouth[2] - .02]) / [.062, .072, .080], axis=1); hold = np.clip((r - .82) / .18, 0, 1); d_in = cg.dijkstra(G, indices=LP.both(7264, 7265)[0], min_only=True); import bodypic as BP; sack = np.zeros(n, bool); il = BP.islands(); sack[F[il == BP.MOUTH]] = True; sack[F[il != BP.MOUTH]] = False; shut = np.where(sack, np.clip((d_in - .024) / .022, 0, 1), 0); hold = np.maximum(hold, shut); eye = np.load(W + 'head4.npz')['eye']
    for sd in (1, -1): hold = np.maximum(hold, np.clip((.0205 - np.linalg.norm((V - eye * [sd, 1, 1]) * [.75, 1, .8], axis=1)) / .004, 0, 1))
    m = np.flatnonzero(hold < 1); ix = np.full(n, -1); ix[m] = np.arange(len(m)); e = E[(ix[E] >= 0).any(1)]; l = np.maximum(np.linalg.norm(V[e[:, 0]] - V[e[:, 1]], axis=1), 2e-4); A = sp.coo_matrix((np.r_[1 / l, 1 / l], (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (n, n)).tocsr(); dg = np.asarray(A.sum(1)).ravel(); L = (sp.diags(dg) - A)[:, m]; L = sp.diags(1 / np.maximum(dg, 1)) @ L; K = (L.T @ L) * (.0045 ** 2) * 1e0   # (thin plate: the bend over some four millimetres weighed against the places)
    lips = set(UP_IN + LO_IN + OUT_UP + OUT_LO + MID_UP + MID_LO); o = {}; good = set(g.tolist()); jobs = {k: (np.array([i for i in g]), d[g]) for k, d in D.items()}; jobs.update({k: (np.array([i for i in q[0] if i in good]), np.stack([v for i, v in zip(*q) if i in good])) for k, q in spoken(P).items()})
    for k, (kn, d) in jobs.items():
        ok = (ix[I[kn]] >= 0).any(1); kn, d = kn[ok], d[ok]; R_, C_, W_ = [], [], []; bone = np.zeros_like(V)
        if JAWS.get(k): a_, b_ = borne(V, P[[13, 14], 1].mean()); bone = jaw(V, JAWS[k]) * (a_ * b_ * (1 - shut))[:, None]; d = d - np.einsum('mk,mkc->mc', S[kn], bone[I[kn]])   # (what goes with the bone first; the skin bends only for the rest)
        for a, i in enumerate(kn):
            for j in range(3):
                if ix[I[i, j]] >= 0 and S[i, j] > 0: R_.append(a); C_.append(ix[I[i, j]]); W_.append(S[i, j])
        Cn = sp.coo_matrix((W_, (R_, C_)), (len(kn), len(m))).tocsr(); w = np.array([.6 if i in lips else .12 for i in kn]) * (1 if k in D else .5); f = sl.splu((K * STIFF + Cn.T @ sp.diags(w) @ Cn + sp.diags(hold[m] ** 2 * 5 + 1e-5)).tocsc()); q = np.zeros((len(B.read()[0]), 3)); b = Cn.T @ (d * w[:, None]); q[m] = np.stack([f.solve(b[:, j]) for j in range(3)], 1); er = np.linalg.norm(Cn @ q[m] - d, axis=1) * 1e3; q[:n] += bone; print('look:', k, 'told within median %.2f most %.1f mm; most it goes %.1f' % (np.median(er), er.max(), np.linalg.norm(q, axis=1).max() * 1e3)); o[k] = q
    for k, c in zip(('smile', 'grin', 'open'), curled(V, upper, mouth)): c = c * ((1 - shut) * (np.linalg.norm((V - mouth) / [.050, .040, .060], axis=1) < 1))[:, None]; o[k][:n] += c; print('curl:', k, 'most %.1f mm' % (np.linalg.norm(c, axis=1).max() * 1e3))
    return o
if __name__ == '__main__':
    o = shifts(); V, F, E, G, upper, _, _ = net()
    for k, d in o.items(): print(k, {n: np.round(d[i] * 1e3, 1).tolist() for n, i in dict(upper=520 if upper[520] else 523, lower=523 if upper[520] else 520).items()}, 'stretch of the net: longest %.2f shortest %.2f' % ((lambda r: (r.max(), r.min()))(np.linalg.norm((V + d[:B.NV])[E[:, 0]] - (V + d[:B.NV])[E[:, 1]], axis=1)[np.linalg.norm(V[E[:, 0]] - V[E[:, 1]], axis=1) > .0012] / np.linalg.norm(V[E[:, 0]] - V[E[:, 1]], axis=1)[np.linalg.norm(V[E[:, 0]] - V[E[:, 1]], axis=1) > .0012])))
