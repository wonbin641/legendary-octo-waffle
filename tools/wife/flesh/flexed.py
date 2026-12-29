"""Her flesh's shares of the bones and its shifts, from the solved poses (flesh.py) carried to all her fine points: as tools/giant/game.py
   does it for him, by her size. In: w/flex/w/in.npz, flex.pkl. -> w/flexed.npz (four bones and shares a point; for each shoulder and
   hip eight shifts of place and lean, for each elbow and knee three), w/flexed.pkl (how much of each in which pose)"""
import os, sys, time, pickle, numpy as np, concurrent.futures as cf, scipy.sparse as sp, scipy.sparse.linalg as sl
import flesh as FL, flex as FX, dense as DN, ras as R
from flex import JI, JN, W
Y = os.environ['WIFE_WORK']; unit = DN.unit; REG = ['ua.L', 'ua.R', 'th.L', 'th.R']; NC = 8; JNT = ['fa.L', 'fa.R', 'sh.L', 'sh.R']; NJ = FX.NJ
class Heat:
    def __init__(s, A, d, t): s.k = (d / np.maximum(t, 1e-3))[:, None]; s.lu = sl.splu((sp.diags(s.k[:, 0]) @ (sp.diags(1 + t) - sp.diags(t / d) @ A)).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True))
    def __call__(s, X): return s.lu.solve(s.k * X)
class Spread:
    def __init__(s, A, d, sid, hl, tau=.25): n = len(d); m = np.zeros(n); m[sid] = 1; s.sid = sid; s.n = n; s.lu = sl.splu((sp.diags(m + 1e-9 + tau * d) - tau * A).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True)); s.h = Heat(A, d, np.clip((.0055 / hl) ** 2 / 2, .05, 200))
    def __call__(s, f): b = np.zeros((s.n, f.shape[1])); b[s.sid] = f; return s.h(s.lu.solve(b))
def best4c(W_):
    """the four strongest of a point's bones without a jump where one takes another's place: the fifth's share is taken off all four"""
    i = np.argsort(-W_, 1)[:, :5]; v = np.take_along_axis(W_, i, 1); q = np.clip(v[:, :4] - v[:, 4:5], 0, None); q = q / np.maximum(q.sum(1, keepdims=True), 1e-9); o = np.zeros_like(W_); np.put_along_axis(o, i[:, :4], q, 1); return o
t0 = time.time(); X, F, W54, Q, _ = FL.body(); F3 = R.tri(F); n = len(X); E = DN.edges(F); A, dg = DN.graph(E, n); hl = np.bincount(E.ravel(), np.repeat(np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1), 2), n) / dg; hl = np.maximum(hl, 1e-4); Ns = unit(R.normals(X, F3))
fl = pickle.load(open(W + 'flex.pkl', 'rb')); sid = fl['sid']; sp_ = Spread(A, dg, sid, hl); W0 = FX.prior(W54); ends = W54[:, [JI[j] for j in JN if j in ('head', 'neck2') or j[:4] == 'hand' or j[:2] == 'ft' or j[:3] == 'toe' or (j[0] == 'f' and j[1] in '12345')]].sum(1); k = np.clip((.95 - ends) / .25, 0, 1)[:, None]; w = np.clip(np.nan_to_num(sp_(np.nan_to_num(fl['W']))), 0, None); w = np.where(w.sum(1, keepdims=True) > .2, w, W0); W4 = FX.best4(FX.best4(w) * k + W0 * (1 - k)); near = np.zeros(n)
for r in JNT: o = np.clip(((.110 if r[:2] == 'fa' else .150) - np.linalg.norm(X - Q[JI[r]], axis=1)) / .05, 0, 1); near = np.maximum(near, o * o * (3 - 2 * o))
near = (near * k[:, 0])[:, None]; W4 = FX.chained(W4); W4 = W4 * (1 - near) + np.clip(Heat(A, dg, np.clip((.014 / hl) ** 2 / 2, .05, 400))(W4), 0, None) * near; W4 = FX.chained(W4); soft_ = Heat(A, dg, np.clip((.006 / hl) ** 2 / 2, .05, 200)); q_ = k[:, 0] > .5; W4 = np.where(q_[:, None], np.clip(soft_(W4), 0, None), W4); W4 = best4c(W4); print('shares carried over %.0f s' % (time.time() - t0), flush=True)
class Taut:
    """the skin over a shoulder drawn smooth between the neck and the arm (a thin plate over the ball of the joint, held where the mask ends): with an arm up and turned the solved
       flesh heaps into a ball there with a crease about it, and a slim woman has one line from her neck to her elbow"""
    def __init__(s, sd, long=.028):
        a_, e_ = Q[JI['ua' + sd]], Q[JI['fa' + sd]]; k = 1 if sd == '.L' else -1; u = unit((e_ - a_)[None])[0]; o = np.array([k, .55, 0.]); o = unit((o - u * (o @ u))[None])[0]; r = X - a_; t = r @ u; up = r @ o; d = np.linalg.norm(r, axis=1); f = lambda x, a, b: (lambda q: q * q * (3 - 2 * q))(np.clip((x - a) / (b - a), 0, 1)); q = f(t, .085, .020) * f(up, -.030, .006) * f(d, .112, .070) * (X[:, 0] * k > .02)
        s.go(sd, q, long)
    def go(s, sd, q, long):
        k = 1 if sd == '.L' else -1; d = np.linalg.norm(X - Q[JI['ua' + sd]], axis=1); s.i = np.flatnonzero((d < .165) & (X[:, 0] * k > .02)); g = np.full(n, -1); g[s.i] = np.arange(len(s.i)); e = E[(g[E] >= 0).all(1)]; e = g[e]; m = len(s.i); l = np.linalg.norm(X[s.i][e[:, 0]] - X[s.i][e[:, 1]], axis=1); w = 1 / np.maximum(l, 4e-4); s.q = q[s.i]
        A_ = sp.csr_matrix((np.r_[w, w], (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (m, m)); ar = np.maximum(np.bincount(e.ravel(), np.repeat(l * l, 2), m) / 3, 1e-8); L_ = sp.diags(np.asarray(A_.sum(1)).ravel()) - A_; s.k = ar / np.exp(s.q * np.log(long) + (1 - s.q) * np.log(.0006)) ** 4; s.w = np.clip(s.q * 12, 0, 1)[:, None]; s.lu = sl.splu((L_ @ sp.diags(1 / ar) @ L_ + sp.diags(s.k)).tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True))
    def __call__(s, Y): return Y[s.i] + (s.lu.solve(s.k[:, None] * Y[s.i]) - Y[s.i]) * s.w
class Hang(Taut):
    """an arm that hangs: behind the shoulder the squeezed flesh rolls into a lump over the arm with a crease under it from the armpit outward, and hers is one slow curve from the
       shoulder blade into the arm: a thin plate over the back of the shoulder, held where the mask ends (the fold between arm and side stays)"""
    def __init__(s, sd, long=.034):
        a_, e_ = Q[JI['ua' + sd]], Q[JI['fa' + sd]]; k = 1 if sd == '.L' else -1; u = unit((e_ - a_)[None])[0]; f = lambda x, a, b: (lambda q: q * q * (3 - 2 * q))(np.clip((x - a) / (b - a), 0, 1)); q = np.zeros(n)
        for c, r0, r1 in ((a_ + u * .040 + [-.004 * k, 0, -.030], .078, .046), (a_ + [-.022 * k, -.004, -.046], .066, .034)): q = np.maximum(q, f(np.linalg.norm(X - c, axis=1), r0, r1))
        q = q * f(Ns @ unit(np.array([[.15 * k, -.10, -1.]]))[0], -.05, .38) * (X[:, 0] * k > .02); s.go(sd, q, long)
FULL = []
def soft(Ms, Ys):
    """the solved flesh has every bulge and crease of a body that is squeezed: a slim young woman's arms stay smooth. What the bones alone make of her, with the fine shape of
       her rest laid back on it once it is smoothed (delta mush), is what her arms take; about the shoulders and armpits half of the solved flesh stays, on her trunk and legs all of it.
       And the point of a bent elbow stands out: the solver, with bones that share the bend, rounds it off"""
    wide = np.zeros(n)
    for s_ in ('.L', '.R'): c = Q[JI['ua' + s_]] * [.86, 1, 1] + [0, .012, 0]; q = np.clip((.125 - np.linalg.norm((X - c) * [1, 1.15, 1], axis=1)) / .075, 0, 1); ov = np.clip((X[:, 1] - Q[JI['ua' + s_]][1] + .004) / .026, 0, 1); wide = np.maximum(wide, q * q * (3 - 2 * q) * ov * ov * (3 - 2 * ov))
    S_ = Heat(A, dg, np.clip(((.017 + .0 * wide) / hl) ** 2 / 2, .05, 3000)); S2 = Heat(A, dg, np.clip((.011 / hl) ** 2 / 2, .05, 400)); Xs = S_(X); D0 = X - Xs
    arm = W4[:, [i for i, m in enumerate(FX.NAMES) if m.split('.')[0] in ('ua', 'ua1', 'ua2', 'ua3', 'fa1', 'fa2', 'fa', 'fat', 'hand') or (m[0] == 'f' and m[1] in '12345')]].sum(1); al = np.ones(n); rough = np.zeros(n); tip = np.zeros((n, 3)); bend = {}
    for s_ in ('.L', '.R'):
        a_, e_, w_ = Q[JI['ua' + s_]], Q[JI['fa' + s_]], Q[JI['hand' + s_]]; u = unit((e_ - a_)[None])[0]; v = unit((w_ - e_)[None])[0]; t = (X - a_) @ u; d = np.linalg.norm(X - a_, axis=1); side = X[:, 0] * (1 if s_ == '.L' else -1) > 0
        q = np.clip((t - .028) / .055, 0, 1); q = q * q * (3 - 2 * q); near = np.clip((.150 - d) / .06, 0, 1); near = near * near * (3 - 2 * near); ov = np.clip((X[:, 1] - a_[1] + .004) / .026, 0, 1); ov = ov * ov * (3 - 2 * ov); al = np.where(side, np.minimum(al, 1 - near * .12), al); rough = np.maximum(rough, near * side); al = np.where(side, al * (1 - q * np.clip(arm * 1.6 - .3, 0, 1)) + .06 * q * np.clip(arm * 1.6 - .3, 0, 1), al)
        o = unit((u - v)[None])[0]; ax = unit((u + v)[None])[0]; r = X - e_; al_ = r @ ax; r2 = r - al_[:, None] * ax; ang = np.arccos(np.clip(unit(r2) @ o, -1, 1)); g = np.exp(-(al_ / .0135) ** 2 / 2 - (ang / .62) ** 2 / 2) * (np.linalg.norm(r, axis=1) < .07); tip += g[:, None] * o; bend[s_] = g > .02; ci = np.arccos(np.clip(unit(r2) @ -o, -1, 1)); gi = np.exp(-((al_ - .004) / .024) ** 2 / 2 - (np.maximum(ci - .5, 0) / .5) ** 2 / 2) * (np.linalg.norm(r, axis=1) < .08); al = np.maximum(al, np.clip(gi * 1.25, 0, 1) * .97)
    f_ = lambda x, a, b: (lambda q: q * q * (3 - 2 * q))(np.clip((x - a) / (b - a), 0, 1)); yb = X[:, 1] - Q[JI['ua.L']][1]; front = f_(Ns[:, 2], -.10, .25) * f_(np.abs(X[:, 0]), .128, .098) * f_(yb, -.058, -.092) * f_(yb, -.36, -.30); chest_ = Heat(A, dg, np.clip((.030 / hl) ** 2 / 2, .05, 4000)); print('front of the chest', int((front > .5).sum()), 'points')
    out_ = []; mv = []; FULL.clear(); taut = {s_: Taut(s_) for s_ in ('.L', '.R')}; hang = {s_: Hang(s_) for s_ in ('.L', '.R')}; 
    for p in range(len(Ys)):
        B = np.einsum('nb,bij->nij', W4, Ms[p]); Yl = np.einsum('nij,nj->ni', B[:, :, :3], X) + B[:, :, 3]; Yq = S_(Yl); U, _, Vt = np.linalg.svd(S_(B[:, :, :3].reshape(n, 9)).reshape(n, 3, 3)); sg = np.linalg.det(U @ Vt); U[:, :, 2] *= sg[:, None]; Rm = U @ Vt; Ym = Yq + np.einsum('nij,nj->ni', Rm, D0)
        x = min(np.deg2rad(FX.ARM[fl['ids'][p]][2]) / 2.41, 1.) if FX.ARM[fl['ids'][p]][2] > 0 else 0.; Ym = Ym + np.einsum('nij,nj->ni', B[:, :, :3], tip) * .016 * x
        full_ = sp_(Ys[p] - Ym[sid]); full_ = np.where(np.isfinite(full_), full_, 0); sm = S2(full_); ro = np.clip(np.maximum(1.6 - 1.6 * al, rough * 1.3), 0, 1)[:, None]; mix = al[:, None] * (sm * ro + full_ * (1 - ro)); Yf_ = Ym + mix; dy_, tw_ = FX.ARM[fl['ids'][p]][0][1], FX.ARM[fl['ids'][p]][1]; up_ = max(np.clip((dy_ + .30) / .75, 0, 1), np.clip((-tw_ - 40) / 50, 0, 1) * np.clip((dy_ + .75) / .4, 0, 1)); up_ = up_ * up_ * (3 - 2 * up_)
        Yf_ = Yf_ + (chest_(Yf_ - Yl) - (Yf_ - Yl)) * front[:, None]   # (under her suit the front of her chest moves as a whole: no crease of squeezed flesh shows through taut cloth)
        if up_ > 0:
            for s_ in taut: t_ = taut[s_]; Yf_[t_.i] += (t_(Yf_) - Yf_[t_.i]) * up_
        dn_ = np.clip((-.25 - dy_) / .35, 0, 1); dn_ = dn_ * dn_ * (3 - 2 * dn_)
        if dn_ > 0:
            for s_ in hang: t_ = hang[s_]; Yf_[t_.i] += (t_(Yf_) - Yf_[t_.i]) * dn_
        FULL.append(Yf_.astype(np.float32)); Yn = Yf_[sid]; keep = al[sid] > .999; keep &= ~(np.isin(sid, np.concatenate([t_.i for t_ in taut.values()])) & ((up_ > 0) | (dn_ > 0))); Yn[keep] = Ys[p][keep]; mv.append(np.linalg.norm(Yn - Ys[p], axis=1).max()); out_.append(Yn)
    print('soft flesh: moved at most (mm, each pose)', np.round(np.array(mv) * 1e3).astype(int).tolist(), 'of', len(sid), 'points', (al[sid] < .5).sum(), 'mostly smooth'); return np.stack(out_)
Ms, Ys = fl['Ms'], np.nan_to_num(fl['Ys'])
if os.path.exists(W + 'solved.npz'):
    # (the body the poses were solved with; where her shape at rest was made finer since, by some millimetres, that goes along with her bones: nothing need be solved again)
    X_ = np.load(W + 'solved.npz')['X'].astype(float); by = X - (X_ - [0, X_[:, 1].min(), 0]); print('her shape since the poses were solved: %d points moved, most %.1f mm' % ((np.linalg.norm(by, axis=1) > 1e-6).sum(), np.linalg.norm(by, axis=1).max() * 1e3)); Ys = np.stack([y + np.einsum('nb,bij,nj->ni', W4[sid], M_[:, :, :3], by[sid]) for y, M_ in zip(Ys, Ms)])
Ys = soft(Ms, Ys); np.save(W + 'soft_full.npy', np.stack(FULL)); np.save(W + 'soft_M.npy', Ms)
if os.environ.get('ONLY') == 'soft': print('soft only %.0f s' % (time.time() - t0)); sys.exit()
P = len(Ys); C_ = np.zeros((P, n, 3), np.float32)
def back(p):
    """what each point must shift at rest for the bones to bring it where it was solved to lie (told at every fine point: the shares' own small steps are undone with it)"""
    B = np.einsum('nb,bij->nij', W4, Ms[p]); R_ = B[:, :, :3]; Rt = R_.transpose(0, 2, 1); d = FULL[p] - B[:, :, 3] - np.einsum('nij,nj->ni', R_, X); C_[p] = np.linalg.solve(Rt @ R_ + .004 * np.eye(3), (Rt @ d[:, :, None]))[:, :, 0]
with cf.ThreadPoolExecutor(4) as ex: list(ex.map(back, range(P)))
bad = np.linalg.norm(C_, axis=2).max(0) > .12; C_[:, bad] = 0; print('let go', bad.sum()); out = {}; tot = np.zeros((P, n, 3), np.float32); kk = k[:, 0]
for r in REG:
    limb, sd = r[:2], 1 if r[-1] == 'L' else -1; o = np.linalg.norm(X - Q[JI[r]], axis=1); R_ = .215 if limb == 'ua' else .26; m = np.clip((R_ - o) / .075, 0, 1); m = m * m * (3 - 2 * m) * kk
    m = m * (np.clip((X[:, 0] * sd - .012) / .035, 0, 1) if limb == 'ua' else np.clip(.5 + X[:, 0] * sd / .085, 0, 1) * np.clip((.955 - X[:, 1]) / .07, 0, 1)); g = np.flatnonzero(m > 1e-4); R1 = (C_[:, g] * m[None, g, None]).reshape(P, -1).astype(float); ev, U = np.linalg.eigh(R1 @ R1.T); od = np.argsort(-ev)[:NC]; U = U[:, od]; S = np.sqrt(np.maximum(ev[od], 1e-18)); Vt = (U / S).T @ R1; a = U * S; e = Vt.reshape(NC, -1, 3); sc = np.abs(a).max(0); a, e = a / sc, e * sc[:, None, None]; ef = np.zeros((n, NC, 3)); ef[g] = e.transpose(1, 0, 2); out[r] = dict(a=a, e=ef, m=m, at=fl['reg'][r]['at']); tot[:, g] += np.einsum('pk,nkj->pnj', a, ef[g]).astype(np.float32); print(r, 'held by', NC, 'of', P, 'shapes: %.4f' % (S @ S / np.trace(R1 @ R1.T)))
for r in JNT:
    a = np.deg2rad([(FX.ARM if r[:2] == 'fa' else FX.LEG)[i][2] for i in fl['ids']]); b = FX.bent_by(a); o = np.linalg.norm(X - Q[JI[r]], axis=1); m = np.clip(((.125 if r[:2] == 'fa' else .165) - o) / .05, 0, 1); m = m * m * (3 - 2 * m) * kk; bi = np.linalg.solve(b.T @ b + 1e-3 * np.eye(NJ), b.T); g = np.flatnonzero(m > 1e-4); ef = np.zeros((n, NJ, 3)); ef[g] = np.einsum('kp,pnj->nkj', bi, (C_[:, g] - tot[:, g]) * m[None, g, None]); tot[:, g] += np.einsum('pk,nkj->pnj', b, ef[g]).astype(np.float32); out[r] = dict(a=b, e=ef, m=m)
print('shifts %.0f s' % (time.time() - t0), flush=True); dn = np.zeros((P, n, 3), np.float32); bent = np.zeros((P, n, 3), np.float32)
def lean(p): B = np.einsum('nb,bij->nij', W4, Ms[p]); Yp = np.einsum('nij,nj->ni', B[:, :, :3], X + tot[p]) + B[:, :, 3]; q = np.linalg.solve(B[:, :, :3] + 1e-4 * np.eye(3), unit(R.normals(Yp, F3))[:, :, None])[:, :, 0]; dn[p] = unit(q) - Ns; bent[p] = Yp
with cf.ThreadPoolExecutor(4) as ex: list(ex.map(lean, range(P)))
for r in REG: q = out[r]; pi = np.linalg.pinv(q['a']); q['n'] = np.einsum('kp,pnj->nkj', pi, dn) * np.clip(np.linalg.norm(q['e'], axis=2).max(1) / .0004, 0, 1)[:, None, None]; dn -= np.einsum('pk,nkj->pnj', q['a'], q['n']).astype(np.float32)
for r in JNT: q = out[r]; b = q['a']; q['n'] = np.einsum('kp,pnj->nkj', np.linalg.solve(b.T @ b + 1e-3 * np.eye(NJ), b.T), dn) * np.clip(np.linalg.norm(q['e'], axis=2).max(1) / .0004, 0, 1)[:, None, None]
er = [np.linalg.norm(bent[p] - FULL[p], axis=1) * 1e3 * kk for p in range(P)]; er = [np.where(bad, 0, q) for q in er]; print('in the solved poses off by mean %.1f, 99%% %.1f mm; each pose %s' % (np.mean(er), np.percentile(er, 99), [round(float(np.percentile(q, 99)), 1) for q in er]))
i4 = np.argsort(-W4, 1)[:, :4]; np.savez(Y + os.environ.get('FLEXED', '/w/flexed.npz'), bone=i4.astype(np.uint8), share=np.take_along_axis(W4, i4, 1).astype(np.float32), **{('e_' + r): out[r]['e'].astype(np.float32) for r in out}, **{('n_' + r): out[r]['n'].astype(np.float32) for r in out}, bent=bent[[0, 2, 7, 12]].astype(np.float32)); pickle.dump(dict(out={r: {k_: v for k_, v in q.items() if k_ in ('a', 'at')} for r, q in out.items()}, Q=Q, ids=fl['ids'], names=FX.NAMES, parent=FX.PARENT, betw=FX.BETW), open(Y + '/w/flexed.pkl', 'wb')); print('done %.0f s' % (time.time() - t0))
