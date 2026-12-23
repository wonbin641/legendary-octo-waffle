"""How his coat goes with his arms, learnt from the cloth itself: it is draped (drape.py) with his arms as they are in his
   stances and cuts (w/pose_*.json, from the game: poses.gd). From that, for both arms alike (the right one's seen in a mirror):
   how five helper bones to an arm (HELP: the shoulder's cap, the armpit, what of the sleeve hangs from the upper arm, the elbow
   and the forearm) move and stretch with the way the arm goes, as numbers times FEATURES, and how much of which bone each
   point of the cloth takes, so that both together come nearest to where the cloth lies.
   python learn.py rest | list | fall <name> ...  -> w/fall_<name>.npz    python learn.py solve -> w/coat_weights.npy, w/hang.bin"""
import place, numpy as np, sys, json, time
import fit, garment as G, bones as K, rast_e as R
from place import W as WD
from scipy.spatial import cKDTree
ID, PARENT = K.ID, K.PARENT; KG = 2; FRAMES = 34   # (as fine a cloth as the learning needs)
def what(): return [m + ':' + r['name'] for m in ('saber', 'saber2') for r in json.load(open(WD + 'pose_%s.json' % m))]
def pose(name):
    """-> (each bone's 3 x 4 from the pose he is made in, seen from his chest; how the chest is turned; his arms as drape.py takes them)"""
    m, n = name.split(':'); q = next(r for r in json.load(open(WD + 'pose_%s.json' % m)) if r['name'] == n); P, A = np.array(q['P']), np.array(q['G']).reshape(-1, 3, 3); r = K.rest(); rest = np.array([r[b] for b in K.NAMES]); c = ID['chest']; C = A[c]
    M = np.zeros((K.NB, 3, 4)); M[:, :, :3] = np.einsum('ij,bjk->bik', C.T, A); at = rest[c] + (P - P[c]) @ C; M[:, :, 3] = at - np.einsum('bij,bj->bi', M[:, :, :3], rest); arms = []
    for s, f in (('L', np.array([1., 1, 1])), ('R', np.array([-1., 1, 1]))):
        S, E, Q = (at[ID[b + s]] * f for b in ('ua', 'fa', 'hand')); u1 = M[ID['uat' + s], :, :3] @ (fit.UP_U * f) * f; u2 = M[ID['fat' + s], :, :3] @ (fit.UP_F * f) * f; arms.append((S, E, Q, u1, u2))
    return M, C, arms
ARMS = [ID[w + s] for w in ('clav', 'sho', 'pit', 'ua', 'uah', 'fa', 'slv', 'cuf') for s in 'LR']; REST_ = [b for b in range(K.NB) if b not in ARMS]
def still(M): M = M.copy(); M[REST_] = np.c_[np.eye(3), np.zeros(3)]; return M      # (seen from the chest: what is not of the arms stays)
def game(X, M, B): return np.einsum('vb,bij,vj->vi', X, M, np.c_[B, np.ones(len(B))])
def hand():
    """the coat's weights as cloth.py makes them"""
    import cloth; return cloth.sheet(False)[3]
def start():
    import drape as D, os
    f = WD + 'fall_rest.npy'
    if not os.path.exists(f): np.save(f, D.run(KG, frames=40)[1])
    return np.load(f)
def fall(names):
    """put on him there as the weights made by hand would bring it, and let go"""
    import drape as D, cloth
    P0 = start(); g = G.grid(KG); I, U = finer(cloth.sheet()[0], g); X = (hand()[I] * U[..., None]).sum(1); X /= X.sum(1, keepdims=True)
    for n in names: t = time.time(); M, C, arms = pose(n); S0 = game(X, still(M), P0); _, P, B = D.run(KG, arms=arms, start=S0, frames=FRAMES, free=True, down=C.T @ np.array([0, -1., 0])); np.savez(WD + 'fall_%s.npz' % n.replace(':', '_'), P=P, S=S0, him=B, himF=D._B['F']); print(n, 'draped %.0f s' % (time.time() - t), 'moved %.3f' % np.linalg.norm(P - S0, axis=1).max(), flush=True)
def finer(g, h):
    """what each point of the fine cloth h is of the coarse one g: (its points, how much of each)"""
    r = g['k'] / h['k']; I = np.zeros((len(h['V']), 4), int); W = np.zeros((len(h['V']), 4)); done = np.zeros(len(h['V']), bool); n = {'t': g['na'], 's': g['ring']}
    for key, v in h['idx'].items():
        if done[v]: continue
        i, j = key[-2] * r, key[-1] * r; i0, j0 = int(np.floor(i + 1e-6)), int(np.floor(j + 1e-6)); a, b = i - i0, j - j0; o = []
        for di, dj, w in ((0, 0, (1 - a) * (1 - b)), (1, 0, a * (1 - b)), (0, 1, (1 - a) * b), (1, 1, a * b)):
            q = i0 + di
            if key[0] in n: q %= n[key[0]]
            if w > 1e-4: o.append((g['idx'][key[:-2] + (q, j0 + dj)], w))
        for m, (q, w) in enumerate(o): I[v, m], W[v, m] = q, w
        done[v] = True
    assert done.all(); return I, W / W.sum(1, keepdims=True)
WHO = ['', 'clav', 'ua', 'fa', 'sho', 'pit', 'uah', 'slv', 'cuf']; HELP = WHO[4:]; NF_ = 32      # ('': whatever else, still as the chest is)
unit = lambda v: v / np.linalg.norm(v)
def hang(d): z = np.array([.40 * -d[1], 1, .48 * -d[1]]); z = unit(z - d * (z @ d)); return np.stack([d, np.cross(z, d), z], 1)      # (SaberArt.hang)
def features(u, f, g):
    """what the helpers go by: the way the upper arm goes, the forearm, and down (all as the chest sees them, a left arm's)"""
    n = np.cross(u, f); return np.r_[1, u, f, g, np.outer(u, f).ravel(), u[0] * u[0], u[1] * u[1], u[0] * u[1], u[0] * u[2], u[1] * u[2], f[0] * f[0], f[1] * f[1], f[0] * f[1], f[0] * f[2], f[1] * f[2], u @ g, f @ g, n @ g]
def arm_of(name, s):
    """that arm there as if it were his left one -> (its features; the bones that are as they are, WHO[:4]; for each helper: turned so, about here, from there at rest)"""
    M, C, arms = pose(name); F = np.diag([1. if s == 'L' else -1, 1, 1]); F4 = np.diag([F[0, 0], 1, 1, 1]); C = F @ C @ F; r = K.rest(); S, E, Q = arms[0 if s == 'L' else 1][:3]; u, f = unit(E - S), unit(Q - E); up = [C.T @ hang(C @ d) @ hang(unit(d0)).T for d, d0 in ((u, fit.UA_D), (f, fit.FA_D))]
    B = np.stack([np.c_[np.eye(3), np.zeros(3)]] + [F @ M[ID[b + s]] @ F4 for b in WHO[1:4]]); cl = B[1][:, :3]; h = [(cl, S, r['shoL']), (np.eye(3), r['pitL'], r['pitL']), (up[0], S, r['uaL']), (up[1], E, r['faL']), (up[1], E, r['faL'])]; return features(u, f, C.T @ np.array([0, -1., 0])), B, h
def simplex(X, on):
    """each row brought to the nearest one that is nowhere below nought, comes to one, and has nothing where it may not"""
    Y = np.where(on, X, -1e9); u = -np.sort(-Y, 1); c = np.cumsum(u, 1) - 1; k = np.arange(1, X.shape[1] + 1); r = (u - c / k > 0).sum(1); return np.maximum(Y - (c[np.arange(len(X)), r - 1] / r)[:, None], 0)
def weigh(H, q, w0, w, L, on, keep, even, rounds):
    """each point's weights, nowhere below nought and one in all: least of w'Hw + 2q'w, near w0 and like its neighbours'"""
    dg = np.maximum(np.asarray(L.sum(1)).ravel(), 1)[:, None]; z, y, t = w, w, 1.0; st = 1 / (np.trace(H, axis1=1, axis2=2) + keep + 2 * even)[:, None]
    for _ in range(rounds): x = simplex(y - st * (np.einsum('vbc,vc->vb', H, y) + q + keep * (y - w0) + even * (y - (L @ y) / dg)), on); t1 = (1 + np.sqrt(1 + 4 * t * t)) / 2; y = x + (t - 1) / t1 * (x - z); z, t = x, t1
    return z
def solve(keep=1.0e-5, even=3.0e-4, stiff=(.5, .02), turns=5, save=True, table=True):
    """keep: how dearly a point leaves the weights made by hand; even: how dearly neighbours differ (square metres); stiff: how
    dearly the helpers leave their rest, and how dearly they change with the arm"""
    import cloth, scipy.sparse as sp, os
    X0 = hand(); g, B, P, _, S, psi, arm = cloth.sheet(False); h = G.grid(KG); I, U = finer(h, g); R0 = start(); T = R.tri(g['F']); e = np.r_[T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]; e = np.unique(np.sort(e, 1), axis=0); A = sp.coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (len(B),) * 2).tocsr(); nf, na = G.NF * g['k'], g['na']; ot = np.zeros(len(B), int)
    for q, v in g['idx'].items(): ot[v] = g['idx'][(q[0], -q[1]) + q[2:] if q[0] == 's' else (q[0], (nf - q[1]) % na if q[0] == 't' else nf - q[1], q[2])]      # (its fellow on the other side)
    m = np.flatnonzero((B[:, 1] > 1.09) & (((B[:, 0] > .02) & (arm == 0)) | (arm == 1))); b1 = np.c_[B[m], np.ones(len(m))]; L = A[m][:, m]; ids = [ID[b + 'L'] for b in WHO[1:]]; w0 = np.c_[np.zeros(len(m)), X0[m][:, ids]]; w0[:, 0] = 1 - w0.sum(1); sl = arm[m] == 1; x, y = B[m][:, 0], B[m][:, 1]
    on = np.ones(w0.shape, bool); on[:, 6:] = (sl | (x > .14))[:, None]; on[:, [2, 3]] &= (sl | (x > .12))[:, None]; on[:, 3] &= sl; on[:, 7:] &= sl[:, None]; ar = np.where(sl, 1, cloth.ss(.02, .10, x) * cloth.ss(1.09, 1.17, y))      # (in the middle and down by the sash as the chest is)
    ps = []
    for n in what():
        f = WD + 'fall_%s.npz' % n.replace(':', '_')
        if not os.path.exists(f): continue
        d = ((np.load(f)['P'] - R0)[I] * U[..., None]).sum(1)
        for s in 'LR': a = arm_of(n, s); ps.append((n + ' ' + s, 3.0 if n.split(':')[1][:3] in ('idl', 'gua', 'run') else 1.0) + a + (B[m] + (d[m] if s == 'L' else d[ot[m]] * [-1, 1, 1]),))
    print(len(ps), 'arms,', len(m), 'points'); I4 = np.eye(3, 4).ravel(); K0 = np.zeros((60, NF_)); K0[:, 0] = np.tile(I4, 5)
    y_ = lambda h: np.stack([np.c_[B[m] - a0, np.ones(len(m))] for _, _, a0 in h], 1)      # (each point from the joint each helper turns about, at rest)
    def helpers(K_, ph, h): Z = (K_ @ ph).reshape(5, 3, 4); return np.stack([(lambda r: np.c_[r[:, :3], a + r[:, 3] - r[:, :3] @ a0])(H @ Z[i]) for i, (H, a, a0) in enumerate(h)])
    def shift(M, w): return np.einsum('vb,bij,vj->vi', w, M, b1)
    def carry(w, ps):
        """how the helpers best go with the arm, the weights given"""
        Q = np.zeros((NF_, 60, NF_, 60)); l = np.zeros((NF_, 60)); W5 = w[:, 4:]
        for _, k, ph, Bn, h, Tg in ps:
            Yh = W5[:, :, None] * y_(h); r = Tg - shift(Bn, w[:, :4]) - np.einsum('vb,bi->vi', W5, np.stack([a for _, a, _ in h])); N = np.einsum('vbi,vcj->bicj', Yh, Yh) * k; Hs = np.stack([H for H, _, _ in h]); HH = np.einsum('bij,cik->bjck', Hs, Hs); q = np.einsum('bjck,bicl->bjickl', HH, N).reshape(60, 60); l += np.outer(ph, np.einsum('vi,bij,vbk->bjk', r, Hs, Yh).ravel() * k); Q += np.einsum('a,b,ij->aibj', ph, ph, q)
        n = len(m) / 5000 * len(ps); rd = np.zeros((NF_, 60)) + stiff[1] * n * 5; rd[0] = stiff[0] * n * .02; Q = Q.reshape(NF_ * 60, -1); Q[np.diag_indices(NF_ * 60)] += rd.ravel(); return np.linalg.solve(Q, (l + rd * K0.T).ravel()).reshape(NF_, 60).T
    def off(w, K_, ps): return [np.linalg.norm(shift(np.concatenate([Bn, helpers(K_, ph, h)]), w) - Tg, axis=1) * 1e3 for _, _, ph, Bn, h, Tg in ps]
    def fit_w(w, K_, ps, on, rounds):
        H = np.zeros((len(m), 9, 9))
        for _, k, ph, Bn, h, Tg in ps: Y = np.einsum('bij,vj->vbi', np.concatenate([Bn, helpers(K_, ph, h)]), b1) - Tg[:, None]; H += np.einsum('vbi,vci->vbc', Y, Y) * k / len(ps)
        return weigh(H, 0.0, w0, w, L, on, keep, even, rounds)
    w = w0.copy(); first = None
    for t in range(turns):
        K_ = carry(w, ps); first = off(w, K_, ps) if first is None else first
        if t == turns - 2: k = np.argsort(-w, 1)[:, :4]; on4 = np.zeros_like(on); np.put_along_axis(on4, k, True, 1); on = on & on4      # (no more than four bones a point, as the game has it)
        w = fit_w(w, K_, ps, on, 500); print('turn', t, 'off by %.1f mm' % np.sqrt(np.mean([np.mean(q ** 2) for q in off(w, K_, ps)])), flush=True)
    w = np.c_[1 - w[:, 1:].sum(1) * ar, w[:, 1:] * ar[:, None]]; K_ = carry(w, ps); last = off(w, K_, ps); left = []      # (and what it makes of arms it has not seen: each stance or cut left out in turn)
    for q in sorted({p[0].split(':')[1][:4] for p in ps}): a = [p for p in ps if p[0].split(':')[1][:4] != q]; b = [p for p in ps if p[0].split(':')[1][:4] == q]; left += list(zip([p[0] for p in b], off(w, carry(w, a), b)))
    left = dict(left); sm = lambda qs: 'half %.1f, nineteen in twenty %.1f' % tuple(np.mean([np.percentile(q[sl], c) for q in qs]) for c in (50, 95)); print('the sleeves off by (mm): by hand', sm(first), '| learnt', sm(last), '| never seen', sm([left[p[0]] for p in ps]), flush=True)
    if not save: return
    for p, a, b in zip(ps, first, last): print('%-16s half / nineteen in twenty of the sleeve off by (mm): by hand %3.0f %3.0f, learnt %3.0f %3.0f, unseen %3.0f %3.0f | the coat %3.0f %3.0f' % ((p[0],) + tuple(np.percentile(q[k], c) for q, k in ((a, sl), (b, sl), (left[p[0]], sl), (b, ~sl)) for c in (50, 95))))
    OUT = X0.copy(); C = REST_
    for s, v in (('L', m), ('R', ot[m])):
        r = X0[v][:, C]; c = np.zeros((len(v), K.NB)); t = r.sum(1, keepdims=True); c[:, C] = np.where(t > 1e-6, r / np.maximum(t, 1e-9), 0) * w[:, :1]; c[(t < 1e-6).ravel(), ID['chest']] = w[(t < 1e-6).ravel(), 0]; c[:, [ID[b + s] for b in WHO[1:]]] = w[:, 1:]; OUT[v] = c
    np.save(WD + 'coat_weights.npy', OUT); K_.astype('<f4').tofile(WD + 'hang.bin'); np.save(WD + 'hang.npy', K_); print('saved', K_.shape, 'largest', np.abs(K_[:, 1:]).max())
if __name__ == '__main__':
    if sys.argv[1] == 'fall': fall(sys.argv[2:])
    elif sys.argv[1] == 'rest': start()
    elif sys.argv[1] == 'list': print(*what())
    else: solve()
