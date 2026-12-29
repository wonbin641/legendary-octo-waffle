"""What her face can do: MakeHuman's units of expression carried onto her own head (its size, the way it stands), the lids closed along the
   ball of the eye to where they meet. shifts() -> {name: (all base points, 3)} in metres, for the head as the game has it (head4's V)."""
import numpy as np, base as B, loops as LP
from scipy.spatial import cKDTree
from functools import lru_cache
from place import *
NV = B.NV; both = lambda n, k: {'%s-left-%s' % tuple(n.split('/')): k, '%s-right-%s' % tuple(n.split('/')): k}
LOOKS = {   # (the order of the table: eight, then eight)
    'worry': {**both('eyebrows/inner-up', 1.25), **both('eyebrows/down', .22)},
    'open': {'mouth-open': .62, 'mouth-part-later': .05},
    'round': {'mouth-protusion': .60, 'mouth-pursing': .55, 'mouth-open': .06},
    'smile': {'mouth-corner-puller': .62, 'mouth-retraction': .14, 'mouth-elevation': .06},
    'blink': {}, 'wide': {**both('eye/opened-up', .55), **both('eyebrows/up', .45)},
    'grin': {'mouth-upward-retraction': .30, 'mouth-corner-puller': .30, 'mouth-part-later': .22, 'mouth-open': .22},
    'cheek': {},   # (her eyes smile: carried())
    'browup': {**both('eyebrows/up', .8)}, 'browdown': {**both('eyebrows/down', .8)},
    'sad': {'mouth-depression': .75, 'mouth-depression-retraction': .15}, 'press': {'mouth-compression': .55},
    'ee': {'mouth-retraction': .35, 'mouth-open': .14, 'mouth-part-later': .12}, 'pout': {'mouth-protusion': .45, 'mouth-pursing': .20},
    'lids': {}, 'blinkL': {}}
@lru_cache(None)
def pose():
    """how her head stands to MakeHuman's: size, turn (the least squares over the skull and face)"""
    b0 = B.read()[0] * .1; z = np.load(W + 'head4.npz'); V = z['V']; w = B.weights()[:NV, B.JI['head']]; i = np.flatnonzero(w > .9); a, b = b0[i], V[i]; ac, bc = a.mean(0), b.mean(0); U, D, Vt = np.linalg.svd((a - ac).T @ (b - bc)); d = np.sign(np.linalg.det(Vt.T @ U.T)); R_ = Vt.T @ np.diag([1, 1, d]) @ U.T; s = (D * [1, 1, d]).sum() / ((a - ac) ** 2).sum(); return s, R_
def mix(m):
    o = np.zeros_like(B.read()[0])
    for n, k in m.items():
        for race, w in (('asian', .55), ('caucasian', .45)):
            try: o += B.move({'expression/units/%s/%s' % (race, n): k * w})
            except FileNotFoundError: print('no', race, n)
    return o
ss_ = lambda g, a, b: np.clip((g - a) / (b - a), 0, 1)
MB, _ = LP.both(13359, 13352); MF, _ = LP.both(6838, 6785); MIR = B.mirror()
def lids(V, side, eye, rb, meet=.12, over=.018, share=False):
    """the upper lid brought down on the ball (and the lower a little up) till their front edges meet (the upper over the lower by so much, radians): the turn of each point about the eye's middle [, and how much of its lid's own turn it does]"""
    r = MB if side > 0 else MIR[MB]; c = eye * [side, 1, 1]; d = V[r] - c; x, y = d[:, 0] * side, d[:, 1]; ia, ib = int(np.argmin(x)), int(np.argmax(x)); n = len(r); k1 = np.arange(ia, ib + 1) if ia < ib else np.arange(ia, ib - 1, -1); k2 = np.r_[np.arange(ia, -1, -1), np.arange(n - 1, ib - 1, -1)] if ia < ib else np.r_[np.arange(ia, n), np.arange(0, ib + 1)]
    up, lo = (k1, k2) if y[k1].mean() > y[k2].mean() else (k2, k1); g = np.linspace(x[ia], x[ib], 60); el = lambda P_: np.arctan2(P_[:, 1], np.maximum(P_[:, 2], 1e-4)); eu = np.interp(g, x[up], el(d[up])); ew = np.interp(g, x[lo], el(d[lo])); go = ew + meet * (eu - ew)
    nm = 'left' if side > 0 else 'right'; s, R_ = pose(); u = mix({'eye-%s-closure' % nm: 1.}) @ R_.T * s; un = np.linalg.norm(u, axis=1); q = V - c; xs = q[:, 0] * side; m = (np.abs(q[:, 0]) < .045) & (np.abs(q[:, 1]) < .035) & (q[:, 2] > 0) & (un > 1e-6); X_ = np.clip(xs, g[0], g[-1])
    o_ = np.argsort(x[up]); full = np.interp(X_, x[up][o_], un[r[up]][o_]); mid_ = np.interp(X_, g, ss_(g, x[ia], x[ib])); k = np.clip(un / np.maximum(full, 1e-5), 0, 1); k = np.where(full < .0015, np.clip(un / .0015, 0, 1), k); upper = u[:, 1] < 0
    # (the edges one sees are the front ones: the upper lid's comes down on the lower's; the thickness of both lies behind)
    f_ = MF if side > 0 else MIR[MF]; D = V[f_] - c; xf, ef = D[:, 0] * side, el(D); ja, jb = int(np.argmin(xf)), int(np.argmax(xf)); nf = len(f_); w1 = np.arange(ja, ja + (jb - ja) % nf + 1) % nf; w2 = np.arange(ja, ja - (ja - jb) % nf - 1, -1) % nf; fu, fl = (w1, w2) if D[w1, 1].mean() > D[w2, 1].mean() else (w2, w1); so = lambda w_: w_[np.argsort(xf[w_])]; fu, fl = so(fu), so(fl)
    past = np.clip(np.interp(g, xf[fu], ef[fu]) - np.interp(g, xf[fl], ef[fl]) - (eu - ew), 0, None) + over * np.sin(np.pi * np.clip((g - g[0]) / (g[-1] - g[0]), 0, 1)) ** .5
    for ring, on in ((MB, 1.), (MF, 1.)):   # (the lid's own edge goes all the way; its upper half down, its lower half up)
        rr_ = ring if side > 0 else MIR[ring]; e_ = el(V[rr_] - c); lim = np.interp(np.clip((V[rr_] - c)[:, 0] * side, g[0], g[-1]), g, (eu + ew) / 2); upper[rr_] = e_ > lim; k[rr_] = on; m[rr_] = True
    a = np.where(upper, np.interp(X_, g, go - eu - past), np.interp(X_, g, go - ew)) * k * m; return (a, k * m) if share else a
def turned(X, a, side, eye, rb, w, k_=None):
    """points X with the lids' turn a (radians) done as far as w: never nearer to the eye's middle than its clear front lets them"""
    c = eye * [side, 1, 1]; q = X - c; a = a * w; ca, sa = np.cos(a), np.sin(a); y_, z_ = q[:, 1], q[:, 2]; new = np.stack([q[:, 0], ca * y_ + sa * z_, -sa * y_ + ca * z_], 1); rr = np.linalg.norm(new, axis=1); r0 = np.linalg.norm(q, axis=1); fr = np.hypot(new[:, 0], new[:, 1]) / rb; need = rb * (1.020 + .062 * np.clip(1 - (fr / .95) ** 2, 0, 1) ** .7) + np.clip(r0 - rb * 1.03, 0, .0016) * .6; need = need if k_ is None else need + np.where(a < 0, .0005 * ss_(k_, .45, .95) * w, 0); k = np.clip(np.abs(a) / .06, 0, 1); f = np.where(rr < need, need / np.maximum(rr, 1e-6), 1); return c + new * (1 + (f - 1) * k)[:, None]
@lru_cache(None)
def shifts():
    z = np.load(W + 'head4.npz'); V = z['V'].astype(float); s, R_ = pose(); o = {n: mix(m) @ R_.T * s for n, m in LOOKS.items()}; import filmed; f = filmed.shifts(); o.update({k: v.copy() for k, v in f.items()})   # (her two smiles as the films show them, and the looks of a speaking mouth: filmed.py)
    return o
def pocket():
    """which of the body's quads (in its own order) line the pocket behind her lids: never seen, not drawn"""
    f = B.read()[2][B.read()[4]['body']]; z = np.load(W + 'head4.npz'); V = z['V']; out = np.zeros(len(f), bool)
    for sd in (1, -1):
        r = MB if sd > 0 else MIR[MB]; wall = set(tuple(sorted(e)) for e in zip(r.tolist(), np.roll(r, -1).tolist())); c = z['eye'] * [sd, 1, 1]; m = np.linalg.norm(V[f].mean(1) - c, axis=1); ed = {}
        for i in np.flatnonzero(m < .035):
            for k in range(4): e = tuple(sorted((int(f[i, k]), int(f[i, k - 1])))); ed.setdefault(e, []).append(i)
        near = np.flatnonzero(m < .035); start = near[np.argmin(np.linalg.norm(V[f[near]].mean(1) - (c - [0, 0, .010]), axis=1))]; todo, got = [int(start)], {int(start)}
        while todo:
            i = todo.pop()
            for k in range(4):
                e = tuple(sorted((int(f[i, k]), int(f[i, k - 1]))))
                if e in wall: continue
                for j in ed.get(e, []):
                    if int(j) not in got: got.add(int(j)); todo.append(int(j))
        print('pocket', sd, len(got)); assert len(got) < 400; out[list(got)] = True
    return out
def carried(X, S):
    """the shifts for the finely cut points X (S: how they come from the base's); a lid's way is an arc: 'lids' is what a half-closed one lacks on the straight way (looks: 4w(1-w))"""
    z = np.load(W + 'head4.npz'); V = z['V'].astype(float); eye, rb = z['eye'], float(z['rb']); o = {n: S @ d[:S.shape[1]] for n, d in shifts().items()}; o['blink'] = np.zeros_like(X); o['lids'] = np.zeros_like(X); o['blinkL'] = np.zeros_like(X)
    for sd in (1, -1):
        a, k_ = [S @ q[:S.shape[1]] for q in lids(V, sd, eye, rb, share=True)]; m = np.abs(a) > 1e-3; one, half = turned(X[m], a[m], sd, eye, rb, 1., k_[m]), turned(X[m], a[m], sd, eye, rb, .5, k_[m]);   # (the upper lid passes before the lower one)
        o['blink'][m] += one - X[m]; o['lids'][m] += half - (one + X[m]) / 2
        if sd > 0: o['blinkL'][m] += one - X[m]
        o['cheek'] += smiling(X, a, V, sd, eye, rb)
    return o
def lidcode(X, S, PL, blink):
    """for the shader: how far each point of an upper lid lies from the lid's edge when it is shut (.5 the edge, 1 a centimetre and all the rest; under .5 the lid's thickness): there the skin is drawn out of a narrow fold, and what is painted on it would be drawn out with it"""
    import lash as LA; z = np.load(W + 'head4.npz'); V = z['V'].astype(float); eye, rb = z['eye'], float(z['rb']); o = np.ones(len(X)); X1 = X + blink
    for sd in (1, -1):
        c = eye * [sd, 1, 1]; i, P = LA.edge(X, PL, MF, sd, c, True); _, Q_ = LA.edge(X, PL, MF, sd, c, False); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(X1[i], axis=0), axis=1))]; t = np.linspace(0, s[-1], 400); L = np.stack([np.interp(t, s, X1[i][:, j]) for j in range(3)], 1)
        near = np.linalg.norm(X - c, axis=1) < .034; q = X - c; el = lambda D: np.arctan2(D[:, 1], np.maximum(D[:, 2], 1e-4)); x = q[:, 0] * sd; px, pe = (P - c)[:, 0] * sd, el(P - c); k = np.argsort(px); up = el(q) - np.interp(x, px[k], pe[k]); qx, qe = (Q_ - c)[:, 0] * sd, el(Q_ - c); j = np.argsort(qx); lo = np.interp(x, qx[j], qe[j]); mid = (np.interp(x, px[k], pe[k]) + lo) / 2
        d = cKDTree(L).query(X1)[0]; out = np.maximum(x - px.max(), 0) + np.maximum(px.min() - x, 0); v = np.where(up > -.004, .5 + d / .020, .5 - np.clip(-up / .06, 0, 1) * .5) + out / .006; m = near & (el(q) > mid) & (q[:, 2] > 0); o[m] = np.clip(v[m], 0, 1)
    return o
def smiling(X, a, V, side, eye, rb, up=.0019):
    """how the skin about an eye goes when it smiles: the lower lid up the ball, the flesh under it drawn up into a soft roll with a shallow fold below it, the upper lid a hair down"""
    c = eye * [side, 1, 1]; r = MB if side > 0 else MIR[MB]; q = X - c; x = q[:, 0] * side; lo = (V[r] - c) * [side, 1, 1]; k = np.argsort(lo[:, 0]); g = np.linspace(-.0128, .0156, 40); low = np.array([lo[np.abs(lo[:, 0] - t) < .0028, 1].min() for t in g]); below = np.interp(x, g, np.convolve(np.pad(low, 3, mode='edge'), np.ones(7) / 7, 'valid')) - q[:, 1]   # (how far under the lower lid's edge)
    on = (np.abs(q[:, 0]) < .040) & (q[:, 2] > -.002) & (np.abs(q[:, 1]) < .045); wx = np.clip(1 - ((x - .0015) / .0165) ** 2, 0, 1) ** .7; ss = lambda a_, b_, t: (lambda u: u * u * (3 - 2 * u))(np.clip((t - a_) / (b_ - a_), 0, 1)); n = q * [.72, .78, 1.]; n /= np.linalg.norm(n, axis=1, keepdims=True); o = np.zeros_like(X); lower = below > -.0028; w = np.where(lower, 1 - ss(.0010, .0125, below), 0) * wx * on * ss(-.0030, -.0012, below)
    t_ = np.array([0, 1., 0]) - n * n[:, 1:2]; t_ /= np.maximum(np.linalg.norm(t_, axis=1, keepdims=True), 1e-6); new = X + t_ * (up * w)[:, None]; d = new - c; rr = np.maximum(np.linalg.norm(d, axis=1), 1e-6); r0 = np.linalg.norm(q, axis=1); clear = lambda v: rb * .062 * np.clip(1 - (np.hypot(v[:, 0], v[:, 1]) / rb / .95) ** 2, 0, 1) ** .7
    close = np.clip(w / .15, 0, 1) * (1 - ss(1.18, 1.42, r0 / rb)); new = c + d * (1 + (r0 + clear(d) - clear(q) - rr) / rr * close)[:, None]; o = new - X   # (as far from the ball as it lay, and round its clear front)
    roll = np.exp(-((below - .0042) / .0024) ** 2) * .00055 - np.exp(-((below - .0098) / .0021) ** 2) * .00028; o += n * (roll * wx * on * lower)[:, None]; m = (a < -1e-3) & (w < .02); t = a[m] * .035; y_, z_ = q[m, 1], q[m, 2]; o[m, 1] += np.cos(t) * y_ + np.sin(t) * z_ - y_; o[m, 2] += np.cos(t) * z_ - np.sin(t) * y_ - z_; return o
if __name__ == '__main__':
    s, R_ = pose(); print('her head to MakeHuman\'s %.3f' % s, 'turned %.1f degrees' % np.degrees(np.arccos((np.trace(R_) - 1) / 2))); 
    for n, d in shifts().items(): i = np.linalg.norm(d[:NV], axis=1); print(n, 'most %.1f mm' % (i.max() * 1e3), 'points', (i > 1e-4).sum())
