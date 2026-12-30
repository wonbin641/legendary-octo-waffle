"""The last of the fit, by the poses of the film itself: where in one of them her skin still comes over the edge of the suit (a shoulder that swells beside
   the strap as an arm goes forward), it is drawn in under it, as a strap presses into what it lies on. How far each point has to go in is found pose by pose,
   told in the same eight weights as the flesh of that shoulder or hip and a little of it always, and tried again. (pack.py calls it)"""
import numpy as np, base as B, posed as PD
from place import *
from scipy.spatial import cKDTree
from embreex import rtcore_scene as rs
from embreex.mesh_construction import TriangleMesh
K, GROUND = 25.5, .8712; SS = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1)); unit = B.unit
CLIPS = dict(desk=4.5, bars=12.8, give=4.6, wait=3.3, storm=4.6, shut=4.2, sip=5., out=2.6, face=1.7, free=5.2, palm=3.9, ear=5.6)
SEE = None   # (set to a list, it is told every place where skin covers an edge)
def poses(step=5, dt=.4):
    """what she does: in the pictures, the takes and every clip of the film"""
    L = ['st:' + c for c in 'abcdefgh'] + ['%s:%d' % (v, i) for v in ('v1', 'v3') for i in range(0, 240, step)] + ['clip:%s:%.2f' % (c, t) for c, e in CLIPS.items() for t in np.arange(.1, e, dt)]; D = {}
    for i in range(0, len(L), 80): D.update(PD.dump(','.join(L[i:i + 80]), W + 'poses_tuck.json'))
    return D
DEEP = .0034   # (what lies deeper is no swelling but the arm itself, laid against her)
ALWAYS = .4   # (how readily something is taken off her for good)
LOOSE = .0008   # (so much more than it must a point may go in)
TRUNK = [0, 1, 2, 3, 6, 30]   # (hips, back, chest, neck, collarbones)
def between(A, lo, hi, e, turns=14, lam=.006):
    """for each point the ten numbers that keep it between lo and hi in every pose, as nearly as they can (A: poses by ten; lo, hi: poses by points): what falls short counts ten times what goes too far"""
    for _ in range(turns):
        y = A @ e.T; w = np.where(y < lo, 6., np.where(y > hi, 2., .02)); t = np.where(y < lo, lo + .0002, np.where(y > hi, hi - .0002, y)); H = np.einsum('pa,pn,pb->nab', A, w, A) + lam * len(A) * np.eye(A.shape[1]); e = np.linalg.solve(H, np.einsum('pa,pn->na', A, w * t)[:, :, None])[:, :, 0]
    return e
def scene(A, f): s = rs.EmbreeScene(robust=1); TriangleMesh(s, np.ascontiguousarray(A[f], np.float32)); return s
def tuck(X, N, F, hem, b, w, tab, cV, cN, cT, ckd, chem, cb, cw, ctab, groups, least=.0008, rounds=7, sides=(('ua.L', 1, 1), ('ua.R', -1, 2), ('th.L', 1, 3), ('th.R', -1, 4)), log=print):
    """X, N, F: her skin as it is drawn at rest (metres; F: triangles that are drawn); hem: how far under the suit each point lies (mm, less than 0 outside); b, w its bones; tab its shifts.
       c...: the suit's own. -> (how much always, {group: (n, how many)}), metres inward along N"""
    import skinny as S
    D = poses(); at = [i for i, (g, k) in enumerate(groups)]; first = np.cumsum([0] + [k for _, k in groups]); wh = {g: first[i] for i, (g, _) in enumerate(groups)}; MIX = []; H = PD.Model
    for p in D.values(): m = np.zeros(first[-1]); L = p['looks']; m[:8] = L[:8]; m[8:52] = p['f'][:44]; m[52:60] = L[8:16]; m[60:62] = H.raised(None, p); MIX.append(m)
    near = np.flatnonzero((hem > -26) & (hem < 13)); f = F[np.isin(F, near).any(1)]; use = np.unique(f); pos = np.full(len(X), -1); pos[use] = np.arange(len(use)); fs = pos[f]; cu = np.flatnonzero((ckd <= 1) & (chem < 12)); cf_ = cT[np.isin(cT, np.flatnonzero(chem < 22)).all(1)]; cn = np.unique(cf_); cp = np.full(len(cV), -1); cp[cn] = np.arange(len(cn)); cfs = cp[cf_]; cu = cu[cp[cu] >= 0]
    gs = [g for g, _ in groups if g in tab and not g.startswith('face')]; cg = [g for g, _ in groups if g in ctab and not g.startswith('face')]
    up = lambda q: (q + [0, GROUND, 0]) * K; n = len(use); half = [[] for _ in sides]; Xu, Nu, Cv, Cn = X[use], N[use], cV[cn], cN[cn]; T = {g: tab[g][0][use] for g in gs}; T1 = {g: tab[g][1][use] for g in gs}; cS = []; ys = X[use, 1]
    for p, m in zip(D.values(), MIX):   # (the suit does not change: where it lies in each pose)
        d = sum(np.einsum('k,nkj->nj', m[wh[g]:wh[g] + ctab[g][0].shape[1]], ctab[g][0][cn]) for g in cg); e = sum(np.einsum('k,nkj->nj', m[wh[g]:wh[g] + ctab[g][0].shape[1]], ctab[g][1][cn]) for g in cg); a, q = S.skin(up(Cv + d), Cn + e, cb[cn], cw[cn], p['G'], p['P']); cS.append(((a / K * 1e3).astype(np.float32), unit(q).astype(np.float32)))
    base = []
    for p, m in zip(D.values(), MIX): base.append(sum(np.einsum('k,nkj->nj', m[wh[g]:wh[g] + T[g].shape[1]], T[g]) for g in gs))
    side = np.zeros(n, int); hi = ys > .22
    for g, k, i in sides: side[(Xu[:, 0] * k > 0) & (hi == (g[:2] == 'ua'))] = i
    Q = {i: np.stack([np.r_[m[wh[g]:wh[g] + 8], m[wh['caps'] + (k < 0)] * (g[:2] == 'ua')] for m in MIX]) for g, k, i in sides}; want = np.zeros((len(D), n)); have = np.zeros((len(D), n)); tr = cKDTree(Xu); nb = tr.query_ball_point(Xu, .021); rr = np.repeat(np.arange(n), [len(a) for a in nb]); cc = np.concatenate([np.array(a, int) for a in nb]); same = (side[rr] == side[cc]) & ((Nu[rr] * Nu[cc]).sum(1) > .2); rr, cc = rr[same], cc[same]; far = np.linalg.norm(Xu[rr] - Xu[cc], axis=1); bell = np.exp(-(far / .0105) ** 2); fine = np.exp(-(far / .0050) ** 2); E = np.zeros((n, 10)); own = np.isin(b[use], TRUNK) * w[use]; pit = np.maximum(SS(.340, .368, ys), SS(.60, .78, own.sum(1))) * hi + ~hi   # (deep in the armpit the arm lies against her side, that is as it is: only her side's own skin goes in there)
    ck = cp[cu]; ry = cV[cu]
    for it in range(rounds):
        cov = np.zeros(len(D), int); deep = np.zeros(len(D)); add = np.zeros_like(want)
        for q, (p, m) in enumerate(zip(D.values(), MIX)):
            Y = S.skin(up(Xu + base[q] - Nu * have[q][:, None]), Nu, b[use], w[use], p['G'], p['P'])[0] / K * 1e3; C, Cq = cS[q]; sc = scene(Y, fs); s2 = scene(C, cfs); o, nn = C[ck], Cq[ck]; r = sc.run((o + nn * .02).astype(np.float32), nn, output=1); h = np.flatnonzero((r['primID'] >= 0) & (r['tfar'] < DEEP * 1e3)); fn = np.cross(Y[fs[:, 1]] - Y[fs[:, 0]], Y[fs[:, 2]] - Y[fs[:, 0]]); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-9); t = r['primID'][h]; ok = (fn[t] * nn[h]).sum(1) > .35; ok &= s2.run((o[h] + nn[h] * .06).astype(np.float32), nn[h], query='DISTANCE') > r['tfar'][h]; ok &= np.linalg.norm(Xu[fs[t]].mean(1) - ry[h], axis=1) < .040; h, t = h[ok], t[ok]
            if not len(h): continue
            if SEE is not None: SEE.append((it, q, ry[h], r['tfar'][h], fs[t], pit[fs[t]].mean(1)))
            u, v = r['u'][h], r['v'][h]; bc = np.stack([1 - u - v, u, v], 1); nd = (r['tfar'][h] * .001 + least) * pit[fs[t]].mean(1); a = bc * (nd / (bc ** 2).sum(1))[:, None]; g = np.zeros(n); np.maximum.at(g, fs[t].ravel(), a.ravel()); z = np.zeros(n); np.maximum.at(z, rr, g[cc] * bell); add[q] = z; k = pit[fs[t]].mean(1) > .5; cov[q] = k.sum(); deep[q] = r['tfar'][h][k].max() if k.any() else 0
        log('   her skin over the edge of the suit: %d poses of %d, %d points in all, most %d, deepest %.1f mm' % ((cov > 0).sum(), len(D), cov.sum(), cov.max(), deep.max()))
        if it == rounds - 1: break
        want = np.where(add > 0, np.minimum(np.maximum(want, have + add * 1.1), DEEP + .001), want)
        for g, k, i in sides:
            m = np.flatnonzero((side == i) & (want.max(0) > 0))
            if not len(m): continue
            A = np.c_[Q[i], np.full(len(D), ALWAYS)]; E[m] = between(A, np.where(want[:, m] > 0, want[:, m], -.0003), np.where(want[:, m] > 0, want[:, m], 0) + LOOSE, E[m]); z = np.zeros((n, 10))
            for a in range(10): z[:, a] = np.bincount(rr, fine * E[cc, a], n)
            q = np.bincount(rr, fine, n); s_ = side == i; E[s_] = (z / q[:, None])[s_]; have[:, s_] = A @ E[s_].T
    log('   drawn in always by most %.1f mm; in a pose by most %.1f mm; more than it need be: 99%% %.1f, most %.1f mm; out by most %.1f mm' % (E[:, 9].max() * ALWAYS * 1e3, have.max() * 1e3, np.percentile((have - want)[:, want.max(0) > 0], 99) * 1e3, (have - want).max() * 1e3, -have.min() * 1e3)); al = np.zeros(len(X)); al[use] = E[:, 9] * ALWAYS; o = {'caps': np.zeros((len(X), 2))}
    for g, k, i in sides: q = np.zeros((len(X), 8)); m = side == i; q[use[m]] = E[m, :8]; o[g] = q; o['caps'][use[m], int(k < 0)] += E[m, 8] * (g[:2] == 'ua')
    return al, o
