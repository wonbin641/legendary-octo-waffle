"""Her hips and legs laid on what the film shows plainest: the black suit's own outline against the grey, the ends of its legs, the pale seams that run down it.
   (The finder's 33 places miss half of a lifted heel and of a hip that swings out.) Outline(film) reads the film once -> w/outline_<film>.npz;
   .meet(p...) says for a pose of every frame which place of the suit belongs to which place of the picture, .loss(...) how far apart they are.
   `outline.py v1` measures how well the take as the game has it covers the film's suit."""
import warnings; warnings.filterwarnings('ignore')
import os, sys, pickle, time, numpy as np, cv2
from scipy.spatial import cKDTree
from place import *
cv2.setNumThreads(0); K, GROUND = 25.5, .8712; FILM = lambda n: W + '../vid/%s.mp4' % n
LEGS = [0, 1, 2, 26, 27, 28, 50, 51, 52]   # (hips, back; thigh, shin, foot of each side: the toes go with the foot)
ARMS = [1, 2, 3, 6, 7, 8, 30, 31, 32]   # (back, neck; collar, upper arm, forearm of each side)
RIBS = [0, 1, 2, 3, 6, 7, 30, 31]   # (hips, back, neck; collar, upper arm of each side)
def dark(a, hems=None):
    """the suit: without colour and darker than the ground behind it (the pale tapes and what is blurred too; by the shoes only what is black), in one piece with what stands on the ground"""
    g = a.astype(np.int32); mx, mn = g.max(2), g.min(2); lim = np.full(mx.shape, 168)
    if hems is None or not np.isfinite(hems).all(): y = np.flatnonzero((mx < 76).any(1)); lim[y[-1] - 150:] = 76
    else:
        for x, y in hems: lim[int(y) - 7:, max(int(x) - 46, 0):int(x) + 46] = 76
        lim[int(hems[:, 1].max()) - 4:] = 76
    m = ((mx < lim) & (mx - mn < 28)).astype(np.uint8); m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8)); n, l, s, c = cv2.connectedComponentsWithStats(m); k = [i for i in range(1, n) if s[i, 4] > 1500 and s[i, 1] + s[i, 3] > a.shape[0] * .5]; m = np.isin(l, k); return m
def rim(m):
    """the outline's places and which way is out"""
    f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 2.); gx, gy = cv2.Sobel(f, cv2.CV_32F, 1, 0, ksize=3), cv2.Sobel(f, cv2.CV_32F, 0, 1, ksize=3); e = m & ~cv2.erode(m.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool); y, x = np.nonzero(e); n = -np.c_[gx[y, x], gy[y, x]]; n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9); return np.c_[x, y].astype(float), n
def pale(a, m):
    """the seams' tapes: thin and pale on the black -> their places and which way is across"""
    g = cv2.cvtColor(a, cv2.COLOR_BGR2GRAY).astype(np.float32); h = g - cv2.morphologyEx(g, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (11, 11))); inn = cv2.erode(m.astype(np.uint8), np.ones((7, 7), np.uint8)) > 0; t = ((h > 26) & inn).astype(np.uint8); n, l, s, c = cv2.connectedComponentsWithStats(t, connectivity=8); t = np.isin(l, [i for i in range(1, n) if max(s[i, 2], s[i, 3]) > 34 and s[i, 4] > 60]); b = cv2.GaussianBlur(h, (0, 0), 1.2); gx, gy = cv2.Sobel(b, cv2.CV_32F, 1, 0), cv2.Sobel(b, cv2.CV_32F, 0, 1); A, B_, C = (cv2.GaussianBlur(q, (0, 0), 3.) for q in (gx * gx, gx * gy, gy * gy)); th = .5 * np.arctan2(2 * B_, A - C); n_ = np.stack([np.cos(th), np.sin(th)], 2)
    y, x = np.nonzero(t); k = cv2.remap(b, (x + n_[y, x, 0] * 1.5).astype(np.float32), (y + n_[y, x, 1] * 1.5).astype(np.float32), 1).ravel(); q = cv2.remap(b, (x - n_[y, x, 0] * 1.5).astype(np.float32), (y - n_[y, x, 1] * 1.5).astype(np.float32), 1).ravel(); o = (b[y, x] >= k) & (b[y, x] >= q); return np.c_[x[o], y[o]].astype(float), n_[y[o], x[o]]   # (only the middle of each)
class Outline:
    def __init__(s, film, lv=1):
        import posed as PD, skinny as S, takes as TA
        s.film, s.S, s.full = film, S, TA.full; s.d = pickle.load(open(W + film + '.pkl', 'rb'))['f']; F = s.F = len(s.d); s.read(); D = {}
        for i in range(0, F, 80): D.update(PD.dump(','.join('%s:%d' % (film, k) for k in range(i, min(i + 80, F))), W + 'outline_dump_%s.json' % film))
        s.lain = {}; s.g = [D['%s:%d' % (film, i)] for i in range(F)]; M = s.M = PD.Model(lv, (0, 1, 4)); mix = np.zeros(62); s.kind = M.kind; s.suit = M.surf == 4; low = M.V[:, 1] / K < 1.40; keep = low[M.F].all(1); s.Fa = M.F[keep][:, ::-1]; s.of = np.full(len(s.Fa), 2, np.uint8); k = s.kind[s.Fa]; cl = s.suit[s.Fa].all(1); s.of[cl & (k <= 9).all(1)] = 1; s.of[cl & (k >= 10).all(1)] = 3   # (1 the suit, 2 skin, 3 socks and shoes)
        s.tape = np.flatnonzero(s.suit & ((s.kind == 8) | (s.kind == 9)) & (M.V[:, 1] / K < 1.22)); s.shift = []
        for g in s.g: m = np.zeros(62); L = g['looks']; m[:8] = L[:8]; m[8:52] = g['f'][:44]; m[52:60] = L[8:16]; m[60:62] = M.raised(g); s.shift.append(m)
        s.share(LEGS, ((29, 28), (53, 52)))
    def share(s, bones, more=()):
        """how much of each point goes with each of these bones"""
        M, S = s.M, s.S; s.bones = bones; Bm = np.zeros((77, len(bones))); at = {b: i for i, b in enumerate(bones)}
        for b in bones: Bm[b, at[b]] = 1
        for t_, f_ in more: Bm[t_, at[f_]] = 1
        for h, a, c, sw, tw in S.BETW:
            if int(c) in at and int(a) in at: Bm[int(h), at[int(c)]] = sw; Bm[int(h), at[int(a)]] = 1 - sw
        s.Bm = Bm; W7 = np.zeros((len(M.V), 77)); np.put_along_axis(W7, M.b, M.w, 1); w = W7 @ Bm; s.w = w / np.maximum(w.sum(1, keepdims=True), 1e-9); s.mine = w.sum(1) > .9; s.rest = S.REST[bones] / K
    def read(s):
        """the film's own side"""
        p = W + 'outline_%s.pkl' % s.film
        if os.path.exists(p): s.see = pickle.load(open(p, 'rb')); return
        cap = cv2.VideoCapture(FILM(s.film)); s.see = []; hz = np.load(W + 'hems_%s.npz' % s.film)
        for i in range(s.F):
            ok, a = cap.read(); m = dark(a, hz['c'][i]); ys = np.flatnonzero(m.any(1)); top = ys[-1] - (ys[-1] - ys[0]) * .66; q, n = rim(m); o = np.clip((q + n * 5).round().astype(int), 0, [a.shape[1] - 1, a.shape[0] - 1]); c = a[o[:, 1], o[:, 0]].astype(int); bg = (c.min(1) > 112) & (np.abs(c[:, 2] - c[:, 0]) < 20); hem = np.zeros(len(q), bool)
            for k in (0, 1):
                if hz['ok'][i, k]: hem |= (np.linalg.norm(q - hz['c'][i, k], axis=1) < 30) & (n[:, 1] > .5)
            k = (q[:, 1] > top) & (bg | hem); t, tn = pale(a, m); j = t[:, 1] > top; s.see.append((q[k], n[k], hem[k], t[j], tn[j], float(top)))
        pickle.dump(s.see, open(p, 'wb'))
    def lens(s, q, cam):
        f, pi, y0, z0 = np.exp(cam[0]), cam[1], cam[2], cam[3]; q = q - np.array([0, y0, z0]); c, n = np.cos(pi), np.sin(pi); y, z = c * q[..., 1] - n * q[..., 2], n * q[..., 1] + c * q[..., 2]; z = -z; return np.stack([360 + f * q[..., 0] / z, 640 - f * y / z, z], -1)
    def body(s, G, P, i):
        """her points in frame i (metres), and where they would lie at rest with the shifts of that pose"""
        if i not in s.lain: d, e = s.M.shifts(s.shift[i]); s.lain[i] = ((s.M.V + d).astype(np.float32), (s.M.N + e).astype(np.float32))
        v, n = s.lain[i]; return s.S.skin(v, n, s.M.b, s.M.w, G[i], P[i]), v / K
    def meet(s, G57, P57, cam, reach=34.):
        """for every frame the places of her suit that make its outline and its seams in that pose, and the places of the film they belong to"""
        import multiprocessing as mp; G, P = s.full(G57, P57)
        for i in range(s.F):
            if i not in s.lain: s.body(G, P, i)
        s.job = (G, P, G57, P57, cam, reach); OF[0] = s
        with mp.get_context('fork').Pool(4) as po: r = po.map(_met, np.array_split(np.arange(s.F), 12), 1)
        o = [a for q in r for a in q[0]]; return [np.concatenate([a[c] for a in o]) for c in range(len(o[0]))], [np.unpackbits(m)[:720 * 1280].reshape(1280, 720).astype(bool) for q in r for m in q[1]]
    def _meet(s, frames):
        G, P, G57, P57, cam, reach = s.job; o = []; mask = []
        for i in frames:
            (A, N), v = s.body(G, P, i); A = A / K; q = s.lens(A, cam); tid, zb, bc = RA.raster(q, s.Fa, 720, 1280); of = np.where(tid >= 0, s.of[tid], 0); su = of == 1; mask.append(np.packbits(su)); e, en, hem, t, tn, top = s.see[i]; m, mn = rim(su); x, y = m[:, 0].astype(int), m[:, 1].astype(int); a_ = np.clip((m + mn * 4).round().astype(int), 0, [719, 1279]); out = of[a_[:, 1], a_[:, 0]]; ok = (y > top) & ((out == 0) | ((out == 3) | (out == 2)) & (mn[:, 1] > .5) & (A[s.Fa[tid[y, x], 0], 1] < .30)); m, mn, x, y = m[ok], mn[ok], x[ok], y[ok]; R = []
            f = s.Fa[tid[y, x]]; w = np.c_[bc[y, x], 1 - bc[y, x].sum(1)]
            for a, an, b, bn, turn in ((m, mn, e, en, False), (e, en, m, mn, True)):   # (each place of hers to the nearest of the film's that looks the same way, and the other way about)
                if len(b) < 5 or len(a) < 5: continue
                L_ = 26.; dd, j = cKDTree(np.c_[b, bn * L_]).query(np.c_[a, an * L_], distance_upper_bound=reach * 1.3); g = np.isfinite(dd); g[g] &= ((an[g] * bn[j[g]]).sum(1) > .7) & (np.linalg.norm(a[g] - b[j[g]], axis=1) < reach); k = np.flatnonzero(g)[::3]
                R.append((f[j[k]], w[j[k]], a[k], an[k]) if turn else (f[k], w[k], b[j[k]], bn[j[k]]))
            nout = sum(len(r[0]) for r in R); tq = q[s.tape]; ty, tx = np.clip(tq[:, 1].round().astype(int), 0, 1279), np.clip(tq[:, 0].round().astype(int), 0, 719); eye = np.array([0, cam[2], cam[3]]); see = (tq[:, 2] < zb[ty, tx] + .006) & (tq[:, 1] > top) & (((eye - A[s.tape]) * N[s.tape]).sum(1) > .35 * np.linalg.norm(eye - A[s.tape], axis=1)); k = np.flatnonzero(see)
            if len(k) and len(t) > 20: dd, j = cKDTree(t).query(tq[k, :2]); g = dd < reach * .6; k, j = k[g], j[g]; f_ = np.repeat(s.tape[k][:, None], 3, 1); R.append((f_, np.tile([1., 0, 0], (len(k), 1)), t[j], tn[j]))
            f, w, to, n = (np.concatenate([r[c] for r in R]) for c in range(4)); g = s.mine[f].all(1); kind = np.arange(len(f)) >= nout; f, w, to, n, kind = f[g], w[g], to[g], n[g], kind[g]; vs = np.einsum('nk,nkj->nj', w, v[f]); ws = np.einsum('nk,nkj->nj', w, s.w[f]); at = np.einsum('nk,nkj->nj', w, A[f]); lin = s.rigid(G57, P57, i, vs, ws); wt = np.where(kind, .6 / max(kind.sum(), 60), 1. / max((~kind).sum(), 120)); o.append((np.full(len(f), i), vs, ws, at - lin, to, n, wt))
        return o, mask
    def rigid(s, G57, P57, i, vs, ws): Lb = np.stack([G57[b][i] for b in s.bones]); Pb = np.stack([P57[b][i] for b in s.bones]); return np.einsum('nb,nbj->nj', ws, np.einsum('bij,nbj->nbi', Lb, vs[:, None] - s.rest[None]) + Pb)
    def film_mask(s):
        cap = cv2.VideoCapture(FILM(s.film)); c = np.load(W + 'hems_%s.npz' % s.film)['c']; return [dark(cap.read()[1], c[i]) for i in range(s.F)]
class Upper(Outline):
    """her shoulders and arms the same way (out of an Outline of the same film): the rim of her bare skin against the grey behind her and against the suit"""
    def __init__(s, ou):
        s.__dict__.update({k: ou.__dict__[k] for k in ('film', 'S', 'full', 'd', 'F', 'lain', 'M', 'kind', 'suit', 'Fa', 'of', 'shift')}); s.share(ARMS); s.low = s.M.V[:, 1] / K < 1.335; s.read()
    def read(s):
        p = W + 'outline_arms_%s.pkl' % s.film
        if os.path.exists(p): s.see = pickle.load(open(p, 'rb')); return
        cap = cv2.VideoCapture(FILM(s.film)); s.see = []
        for i in range(s.F):
            a = cap.read()[1].astype(np.int32); m = ((a[..., 2] - a[..., 0] > 26) & (a[..., 2] > 92)).astype(np.uint8); m = cv2.medianBlur(m, 5); n, l, c, _ = cv2.connectedComponentsWithStats(m); m = np.isin(l, [k for k in range(1, n) if c[k, 4] > 400]); q, d = rim(m); o = lambda t: a[tuple(np.clip((q + d * t).round().astype(int), 0, [719, 1279]).T[::-1])]; out, in_ = o(5), o(-4); grey = (out.min(1) > 112) & (np.abs(out[:, 2] - out[:, 0]) < 22); black = out.max(1) < 84; k = (grey | black) & (in_[:, 2] - in_[:, 0] > 26); x = s.d[i]
            if 'face' in x: f = np.array(x['face'])[:, :2]; k &= q[:, 1] > f[152, 1] + 9   # (nothing of her face: below her chin)
            s.see.append((q[k], d[k]))
        pickle.dump(s.see, open(p, 'wb'))
    def _meet(s, frames):
        G, P, G57, P57, cam, reach = s.job; o = []
        for i in frames:
            (A, N), v = s.body(G, P, i); A = A / K; q = s.lens(A, cam); tid, zb, bc = RA.raster(q, s.Fa, 720, 1280); of = np.where(tid >= 0, s.of[tid], 0); e, en = s.see[i]; m, mn = rim(of == 2); x, y = m[:, 0].astype(int), m[:, 1].astype(int); a_ = np.clip((m + mn * 4).round().astype(int), 0, [719, 1279]); to = of[a_[:, 1], a_[:, 0]]; r_ = v[s.Fa[tid[y, x], 0]]; ok = (to < 2) & ~((to == 1) & (np.abs(r_[:, 0]) < .105) & (r_[:, 1] > 1.12)); m, mn, x, y = m[ok], mn[ok], x[ok], y[ok]; f = s.Fa[tid[y, x]]; w = np.c_[bc[y, x], 1 - bc[y, x].sum(1)]; R = []; L_ = 26.   # (her neckline is Chest's)
            for a, an, b, bn, turn in ((m, mn, e, en, False), (e, en, m, mn, True)):
                if len(b) < 5 or len(a) < 5: continue
                dd, j = cKDTree(np.c_[b, bn * L_]).query(np.c_[a, an * L_], distance_upper_bound=reach * 1.3); g = np.isfinite(dd); g[g] &= ((an[g] * bn[j[g]]).sum(1) > .8) & (np.linalg.norm(a[g] - b[j[g]], axis=1) < reach); k = np.flatnonzero(g)[::2]; R.append((f[j[k]], w[j[k]], a[k], an[k]) if turn else (f[k], w[k], b[j[k]], bn[j[k]]))
            if not R: continue
            f, w, to, n = (np.concatenate([r[c] for r in R]) for c in range(4)); g = s.mine[f].all(1) & s.low[f].all(1); f, w, to, n = f[g], w[g], to[g], n[g]
            if not len(f): continue
            vs = np.einsum('nk,nkj->nj', w, v[f]); ws = np.einsum('nk,nkj->nj', w, s.w[f]); at = np.einsum('nk,nkj->nj', w, A[f]); o.append((np.full(len(f), i), vs, ws, at - s.rigid(G57, P57, i, vs, ws), to, n, np.full(len(f), 1. / max(len(f), 200))))
        return o, []
class Chest(Outline):
    """her ribs and the girdle of her shoulders, which rock against each other as she steps: the suit's edge against her skin (neckline, straps, armholes) and against the grey, and the pale tapes over her chest.
    The suit of the films is not cut quite like hers: of each place only so much counts as it lies off otherwise than on the whole (own)"""
    def __init__(s, ou):
        s.__dict__.update({k: ou.__dict__[k] for k in ('film', 'S', 'full', 'd', 'F', 'lain', 'M', 'kind', 'suit', 'Fa', 'of', 'shift')}); s.tops = [q[5] for q in ou.see]; s.share(RIBS); s.tape = np.flatnonzero(s.suit & (s.kind == 8) & (s.M.V[:, 1] / K > 1.0)); s.own = {}; s.read()
    def read(s):
        p = W + 'outline_chest_%s.pkl' % s.film
        if os.path.exists(p): s.see = pickle.load(open(p, 'rb')); return
        cap = cv2.VideoCapture(FILM(s.film)); s.see = []; hz = np.load(W + 'hems_%s.npz' % s.film)
        for i in range(s.F):
            a = cap.read()[1]; m = dark(a, hz['c'][i]); q, n = rim(m); o = lambda t: a[tuple(np.clip((q + n * t).round().astype(int), 0, [719, 1279]).T[::-1])].astype(int); out, x = o(5), s.d[i]; sh = np.asarray(x['pose'])[[11, 12], 1]; grey = (out.min(1) > 112) & (np.abs(out[:, 2] - out[:, 0]) < 22); skin = (out[:, 2] - out[:, 0] > 26) & (out[:, 2] > 92) & ('face' in x); k = (grey | skin) & (q[:, 1] < s.tops[i] + 30) & (q[:, 1] > (max(sh.min() - 45, x['face'][152][1] + 12) if 'face' in x else sh.min() - 20)); t, tn = pale(a, m); j = (t[:, 1] < s.tops[i] + 30) & (t[:, 1] > sh.min() - 20); s.see.append((q[k], n[k], np.where(skin[k], 1, 0), t[j], tn[j]))
        pickle.dump(s.see, open(p, 'wb'))
    def meet(s, G57, P57, cam, reach=34.):
        C = Outline.meet(s, G57, P57, cam, max(reach, 28.))[0]; fi, vs, ws, de, to, n, wt, px, kind = *C[:7], C[7], C[8].astype(int); r = ((to - px) * n).sum(1); key = kind * 10 ** 6 + ((vs + [1, 0, 1]) / .025).round().astype(int) @ [1, 90, 8100]; u, inv = np.unique(key, return_inverse=True); own = np.full(len(u), np.nan)
        for c in range(len(u)):
            k = inv == c
            if len(np.unique(fi[k])) >= 12: own[c] = np.median(r[k])
        d = own[inv]; g = np.isfinite(d) & (np.abs(r - np.nan_to_num(d)) < 16); s.told = (kind[g], vs[g], r[g], d[g], fi[g]); to = to - n * np.nan_to_num(d)[:, None]; num = np.stack([np.bincount(fi[g & (kind == c)], minlength=s.F) for c in range(3)]); wt = np.array([.8, 1., 1.])[kind] / np.maximum(num[kind, fi], np.array([90, 130, 50])[kind]); return [a[g] for a in (fi, vs, ws, de, to, n, wt)], []
    def _meet(s, frames):
        G, P, G57, P57, cam, reach = s.job; o = []
        for i in frames:
            (A, N), v = s.body(G, P, i); A = A / K; q = s.lens(A, cam); tid, zb, bc = RA.raster(q, s.Fa, 720, 1280); of = np.where(tid >= 0, s.of[tid], 0); e, en, ek, t, tn = s.see[i]; m, mn = rim(of == 1); x, y = m[:, 0].astype(int), m[:, 1].astype(int); a_ = np.clip((m + mn * 4).round().astype(int), 0, [719, 1279]); mk = np.array([0, 9, 1, 9])[of[a_[:, 1], a_[:, 0]]]; ok = (mk < 2) & (y < s.tops[i] + 30); m, mn, mk, x, y = m[ok], mn[ok], mk[ok], x[ok], y[ok]; f = s.Fa[tid[y, x]]; w = np.c_[bc[y, x], 1 - bc[y, x].sum(1)]; R = []; L_ = 26.
            for a, an, ak, b, bn, bk, turn in ((m, mn, mk, e, en, ek, False), (e, en, ek, m, mn, mk, True)):
                if len(b) < 5 or len(a) < 5: continue
                dd, j = cKDTree(np.c_[b, bn * L_, bk * 900.]).query(np.c_[a, an * L_, ak * 900.], distance_upper_bound=reach * 1.3); g = np.isfinite(dd); g[g] &= ((an[g] * bn[j[g]]).sum(1) > .8) & (np.linalg.norm(a[g] - b[j[g]], axis=1) < reach); k = np.flatnonzero(g)[::2]; R.append((f[j[k]], w[j[k]], a[k], an[k], ak[k]) if turn else (f[k], w[k], b[j[k]], bn[j[k]], ak[k]))
            tq = q[s.tape]; ty, tx = np.clip(tq[:, 1].round().astype(int), 0, 1279), np.clip(tq[:, 0].round().astype(int), 0, 719); eye = np.array([0, cam[2], cam[3]]); see = (tq[:, 2] < zb[ty, tx] + .006) & (((eye - A[s.tape]) * N[s.tape]).sum(1) > .35 * np.linalg.norm(eye - A[s.tape], axis=1)); k = np.flatnonzero(see)
            if len(k) and len(t) > 20: dd, j = cKDTree(t).query(tq[k, :2]); g = dd < reach * .7; k, j = k[g], j[g]; c = s.lens(np.stack([P57[2][i], P57[2][i] + G57[2][i] @ np.array([.1, .035, 0])]), cam); c = (c[1] - c[0])[:2]; n_ = tn[j] * np.where(tn[j] @ c < 0, -1., 1.)[:, None]; R.append((np.repeat(s.tape[k][:, None], 3, 1), np.tile([1., 0, 0], (len(k), 1)), t[j], n_, np.full(len(k), 2)))   # (across a tape: always to the same side of her)
            if not R: continue
            f, w, to, n, kd = (np.concatenate([r[c] for r in R]) for c in range(5)); g = s.mine[f].all(1); f, w, to, n, kd = f[g], w[g], to[g], n[g], kd[g]
            if not len(f): continue
            vs = np.einsum('nk,nkj->nj', w, v[f]); ws = np.einsum('nk,nkj->nj', w, s.w[f]); at = np.einsum('nk,nkj->nj', w, A[f]); o.append((np.full(len(f), i), vs, ws, at - s.rigid(G57, P57, i, vs, ws), to, n, np.ones(len(f)), s.lens(at, cam)[:, :2], kd))
        return o, []
import ras as RA
OF = [None]
def _met(k): return OF[0]._meet(k)
def shared(A, B, tops):
    """how much of the two masks together is in both, below the ribs"""
    o = []
    for a, b, t in zip(A, B, tops): t = int(t); o.append((a[t:] & b[t:]).sum() / max((a[t:] | b[t:]).sum(), 1))
    return np.array(o)
def game(film, show=()):
    """as the game has the take"""
    import posed as PD, json; s = Outline(film); C = json.load(open(W + 'cams.json'))[film]; fm = s.film_mask(); o = []
    for i in range(s.F): A = s.S.skin(s.M.V + s.M.shifts(s.shift[i])[0], s.M.N, s.M.b, s.M.w, s.g[i]['G'], s.g[i]['P'])[0] / K; at = np.array(C['at'][i]) / K; q = s.lens(A - [at[0], 0, 0], [np.log(C['f']), -C['pitch'], at[1], at[2]]); tid = RA.raster(q, s.Fa, 720, 1280)[0]; o.append(np.where(tid >= 0, s.of[tid], 0) == 1)
    u = shared(o, fm, [x[5] for x in s.see]); print(film, 'the suit below the ribs: shared with the film %.1f %% on the whole, least %.1f %% (frame %d)' % (u.mean() * 100, u.min() * 100, u.argmin()), 'every twelfth:', (u[::12] * 100).round().astype(int).tolist()); return s, o, fm, u
if __name__ == '__main__':
    for n in sys.argv[1:]: game(n)
