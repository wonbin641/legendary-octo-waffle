"""Her clothes, each sewn as a net of quads round her and let fall over what is under it (sim.py): the deep teal wool dress (bodice
   with its sleeves, skirt), the cream linen apron, the mustard shawl. -> w/<piece>.npz"""
import numpy as np, sys, os
import woman as M, sim
from scipy.ndimage import gaussian_filter1d
WAIST = 1.108; HEM = .085
def smooth(V, F, who, times, a=.5, back=.515):
    """small shapes taken away, the large ones kept (there and back, Taubin's way), as far as `who` says"""
    E = M.edges(F); i, j = np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]]; n = len(V); d = np.maximum(np.bincount(i, minlength=n), 1); V = V.copy()
    for _ in range(times):
        for k in (a, -back): W = np.stack([np.bincount(i, V[j, c], n) for c in range(3)], 1) / d[:, None]; V = V + (W - V) * (k * who)[:, None]
    return V
def arm(): return M.weights()[:, [i for i, n in enumerate(M.JN) if n[:2] in ('ua', 'fa', 'ha') or (n[0] == 'f' and n[1] in '12345')]].sum(1)
def trunk(F): return F[arm()[F].max(1) < .45]   # (without her arms: what a skirt falls over)
def form(V=None):
    """her body as a dressmaker's form: what a cloth lies on (the bust and all small shapes smoothed), as she stands or from the points V"""
    V = M.stand()[0] if V is None else V; F = M.read()[2][M.read()[4]['body']]; R0 = M.stand()[0]; W = M.weights(); arm = W[:, [i for i, n in enumerate(M.JN) if n[:2] in ('ua', 'fa', 'ha', 'cl') or (n[0] == 'f' and n[1] in '12345')]].sum(1); y = R0[:, 1]
    who = np.clip((y - .80) / .10, 0, 1) * np.clip((1.40 - y) / .06, 0, 1) * np.clip(1 - arm * 1.6, 0, 1); return smooth(V, F, who, 260), F
def ring(V, F, y, n=256, keep=lambda p: np.ones(len(p), bool)):
    """the outline of a body at a height, drawn tight round it: n points from her front to her left and round"""
    import trimesh; me = trimesh.Trimesh(V, M.tri(F), process=False); s = me.section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0]); p = np.concatenate([np.asarray(e) for e in s.discrete]); p = p[keep(p)]; from scipy.spatial import ConvexHull; q = p[:, [0, 2]]; h = q[ConvexHull(q).vertices]; h = np.r_[h, h[:1]]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(h, axis=0), axis=1))]; u = np.linspace(0, d[-1], 2048, endpoint=False); c = np.stack([np.interp(u, d, h[:, k]) for k in (0, 1)], 1); m = c.mean(0); a = np.arctan2(c[:, 0], c[:, 1] - m[1]); o = np.argsort(a); a, c = a[o], c[o]; t = np.linspace(-np.pi, np.pi, n, endpoint=False); r = np.interp(t, a, np.hypot(c[:, 0], c[:, 1] - m[1]), period=2 * np.pi); r = gaussian_filter1d(r, n / 90, mode='wrap'); return t, r, m[1]
def tube(nc, nr): i = np.arange(nc * nr).reshape(nr, nc); j = np.roll(i, -1, 1); return np.stack([i[:-1], i[1:], j[1:], j[:-1]], -1).reshape(-1, 4)   # (rows from the top down, columns round to her left: its outside is out)
def sheet(nc, nr, over=False): i = np.arange(nc * nr).reshape(nr, nc); f = np.stack([i[:-1, :-1], i[1:, :-1], i[1:, 1:], i[:-1, 1:]], -1).reshape(-1, 4); return f[:, ::-1] if over else f
def skirt(nc=208, nr=70):
    """gathered at the waist, full to the ankles: a cone whose rows are all as long, wavy where there is no room"""
    V, F = form(); F = trunk(F); t, r, zc = ring(V, F, WAIST, nc); r = r + .006; rng = np.random.default_rng(4); s = np.linspace(0, 1, nr) ** 1.0; y = WAIST - (WAIST - HEM) * s; pts = []; th, rh, zh = ring(V, F, .92, nc)
    n1 = 23; ph = np.cumsum(1 + .42 * np.sin(np.arange(nc) * 6.283 / nc * 5 + 1) + .34 * np.sin(np.arange(nc) * 6.283 / nc * 9 + 2) + .2 * np.sin(np.arange(nc) * 6.283 / nc * 14 + .4)); ph = ph / ph[-1] * 6.283 * n1; amp = 1 + .45 * np.sin(np.arange(nc) * 6.283 / nc * 7 + .5)
    for k in range(nr):
        q = s[k]; base = np.maximum(r * (1 - np.clip(q / .22, 0, 1)) + (rh + .012) * np.clip(q / .22, 0, 1), r) if q < .22 else rh + .012 + (q - .22) * .285; z0 = zc + (zh - zc) * min(q / .22, 1); x, z = np.sin(t) * base, np.cos(t) * base; L = np.hypot(np.diff(np.r_[x, x[0]]), np.diff(np.r_[z, z[0]])).sum(); want = np.interp(q, [0, .07, .25, 1], [1.02, 1.35, 1.85, 2.85])
        lo, hi = 0., .05   # (how deep the waves must be for the row to be as long as all others)
        for _ in range(22):
            A = (lo + hi) / 2; b = base + (A * amp * (np.sin(ph) + 1)); xx, zz = np.sin(t) * b, np.cos(t) * b; l = np.hypot(np.diff(np.r_[xx, xx[0]]), np.diff(np.r_[zz, zz[0]])).sum(); lo, hi = (A, hi) if l < want else (lo, A)
        b = base + A * amp * (np.sin(ph) + 1) + rng.normal(0, .0004, nc); pts.append(np.stack([np.sin(t) * b, np.full(nc, y[k]), z0 + np.cos(t) * b], 1))
    P = np.concatenate(pts); FF = tube(nc, nr); pin = np.zeros(len(P)); pin[:nc] = 1; pin[nc:2 * nc] = .3; return P, FF, pin, (nc, nr)
def part(F, keep):
    """the faces kept, their points numbered afresh -> faces, which points"""
    f = F[keep]; u, inv = np.unique(f.ravel(), return_inverse=True); return np.asarray(inv).reshape(f.shape), u
def bodice():
    """from the net MakeHuman has for tight clothes: down to the waist, the sleeves to the wrists, loose where a sleeve is"""
    V, P, G = M.stand(); _, T, F, FT, Gr = M.read(); f = F[Gr['helper-tights']]; A = arm(); ok = (V[f][:, :, 1].min(1) > WAIST - .055) | (A[f].min(1) > .3); q, u = part(f, ok); S, PL, F2, _ = M.fine(q, np.zeros((len(q), 4, 2)), len(u), 2); a = PL @ A[u]; W = PL @ M.weights()[u]
    x = V[u].copy(); who = np.clip(1 - A[u] * 1.6, 0, 1) * np.clip((1.42 - x[:, 1]) / .06, 0, 1); x = smooth(x, q, who, 70); X = S @ x; N = M.normals(X, F2); side = np.where(X[:, 0] > 0, 1, -1)
    o = np.full(len(X), .005); rows = np.zeros(len(X))
    for s, g in (('.L', 1), ('.R', -1)):   # (a sleeve: rounder than her arm, longer than it needs to be, narrow again at the cuff)
        ua, fa, ha = (P[M.JI[b + s]] for b in ('ua', 'fa', 'hand')); on = (side == g) & (a > .05); d1 = (fa - ua) / np.linalg.norm(fa - ua); d2 = (ha - fa) / np.linalg.norm(ha - fa); p = X[on]; l1 = np.linalg.norm(fa - ua); l2 = np.linalg.norm(ha - fa); t1 = (p - ua) @ d1; t2 = (p - fa) @ d2; t = np.where(t2 > 0, l1 + t2, np.minimum(t1, l1)); k = t / (l1 + l2)
        o[on] = np.interp(k, [-.15, .02, .25, .5, .75, .93, 1.0, 1.1], [.005, .009, .013, .013, .017, .018, .005, .004]) * np.clip(a[on] * 1.5, 0, 1) + .004 * (1 - np.clip(a[on] * 1.5, 0, 1)); rows[on] = k
    X = X + N * o[:, None]; B = np.zeros(len(X), bool); e = np.sort(np.concatenate([F2[:, [0, 1]], F2[:, [1, 2]], F2[:, [2, 3]], F2[:, [3, 0]]]), 1); uu, c = np.unique(e[:, 0].astype(np.int64) * len(X) + e[:, 1], return_counts=True); bd = uu[c == 1]; B[bd // len(X)] = True; B[bd % len(X)] = True
    pin = np.where(B, 1., 0.); pin = np.maximum(pin, np.where(a < .12, .35, 0)); return X, F2, pin, W, a, rows
def shawl(nc=168, nr=44):
    """a warm cape of a shawl round her shoulders, held together before her throat, longer behind: a ring of cloth held out, that falls on her"""
    u = np.linspace(0, 1, nc); an = np.radians(np.interp(u, [0, .5, 1], [6, 180, 354])); fr = (np.cos(an) + 1) / 2; C = np.stack([np.sin(an) * (.074 + .010 * np.sin(an) ** 2), 1.464 - .050 * fr ** 1.6 - .012 * np.sin(an) ** 2, .030 + np.cos(an) * np.where(np.cos(an) > 0, .092, .062)], 1); an2 = np.radians(np.interp(u, [0, .06, .25, .5, .75, .94, 1], [4, 24, 92, 180, 268, 336, 356]))
    L = gaussian_filter1d(np.interp(np.abs(u - .5) * 2, [0, .22, .5, .75, .92, 1], [.47, .43, .37, .32, .29, .275]), 5); dip = np.interp(np.cos(an2), [-1, -.3, .2, .8, 1], [.30, .16, .20, .62, .72]); D = np.stack([np.sin(an2) * np.sqrt(1 - dip ** 2), -dip, np.cos(an2) * np.sqrt(1 - dip ** 2)], 1); s = np.linspace(0, 1, nr); rng = np.random.default_rng(8); w = gaussian_filter1d(rng.normal(0, 1, nc), 4); w /= np.abs(w).max()
    P = C[None] + D[None] * (L[None, :, None] * s[:, None, None]) + (np.array([0, 1, 0]) * (.014 * np.sin(np.pi * np.minimum(s * 3, 1)))[:, None, None] + np.stack([np.zeros(nc), np.zeros(nc), np.maximum(np.cos(an2), 0) * .012], 1)[None] * np.minimum(s * 6, 1)[:, None, None]) + (np.array([0, 1., 0]) * w[:, None] * .010)[None] * s[:, None, None]; pin = np.zeros((nr, nc)); pin[0] = 1; pin[1] = .5; return P.reshape(-1, 3), sheet(nc, nr, True), pin.ravel()
def front(V, F, xy, far=.4):
    """how far forward a cloth reaches at (x, y)"""
    import trimesh; me = trimesh.Trimesh(V, M.tri(F), process=False); o = np.c_[xy, np.full(len(xy), far)]; loc, ri, _ = me.ray.intersects_location(o, np.repeat([[0, 0, -1.]], len(o), 0)); z = np.full(len(xy), -9.); np.maximum.at(z, ri, loc[:, 2]); return z
def apron(sk, skF, nc=72, nr=58):
    """a linen cloth before the skirt, a little gathered at the band"""
    V, F = form(); t, r, zc = ring(V, trunk(F), WAIST, 720); s = np.linspace(-1, 1, nc); a = s * 1.02; rr = np.interp(a, t, r) + .006; top = np.stack([np.sin(a) * rr, np.full(nc, WAIST - .004), zc + np.cos(a) * rr], 1); out = np.zeros(nc)
    for k in range(nc): d = sk[:, [0, 2]] - [0, zc]; on = (np.abs(sk[:, 1] - WAIST) < .03) & (np.abs(np.arctan2(d[:, 0], d[:, 1]) - a[k]) < .09); out[k] = np.hypot(d[on, 0], d[on, 1]).max()   # (outside of the skirt's gathers)
    rr = np.maximum(rr, gaussian_filter1d(out, 3) + .005); top = np.stack([np.sin(a) * rr, np.full(nc, WAIST - .004), zc + np.cos(a) * rr], 1); q = np.linspace(0, 1, nr); P = np.zeros((nr, nc, 3))
    for i in range(nr): y = WAIST - .004 - .70 * q[i]; x = s * (.155 + .115 * min(q[i] * 1.6, 1)); base = .175 + .06 * q[i] - .10 * s * s * (1 - .4 * q[i]); P[i] = np.stack([x, np.full(nc, y), base + .008 * np.sin(s * 22 + .7) * (1 - q[i] * .5)], 1)
    k = np.clip(q / .10, 0, 1)[:, None, None]; P = top[None] * (1 - k) + P * k; P = P.reshape(-1, 3); z = front(sk, skF, P[:, :2]); P[:, 2] = np.where(np.repeat(q, nc) > .03, np.maximum(P[:, 2], z + .010), P[:, 2]); pin = np.zeros((nr, nc)); pin[0] = 1; pin[1] = .6; return P, sheet(nc, nr), pin.ravel()
if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'skirt':
        P, F, pin, g = skirt(); B, BF = form(); BF = trunk(BF); v = sim.drape(P, F, pin, [(B, BF, .004)], frames=60, mass=.12, stiff=30, bend=1.2, shear=6, quality=8); np.savez(M.W + 'skirt.npz', V=v, F=F, V0=P, g=g)
    if what == 'bodice':
        P, F, pin, W, a, k = bodice(); B, BF = form(); v = sim.drape(P, F, pin, [(B, BF, .002)], frames=36, mass=.15, stiff=25, bend=.35, shear=5, quality=8, gap=.002, self_gap=.002, shrink=-.045); np.savez(M.W + 'bodice.npz', V=v, F=F, V0=P, W=W, arm=a, along=k)
    if what == 'shawl':
        b = np.load(M.W + 'bodice.npz'); P, F, pin = shawl(); v = sim.drape(P, F, pin, [(b['V'], b['F'], .004)], frames=60, mass=.22, stiff=22, bend=2.4, shear=5, quality=8, gap=.004, self_gap=.003, fric=float(os.environ.get('FRIC', '.6')), air=.4); np.savez(M.W + 'shawl.npz', V=v, F=F, V0=P)
    if what == 'apron':
        k = np.load(M.W + 'skirt.npz'); P, F, pin = apron(k['V'], k['F']); v = sim.drape(P, F, pin, [(k['V'], k['F'], .003)], frames=56, mass=.10, stiff=30, bend=.8, shear=6, quality=8, gap=.003, self_gap=.003); np.savez(M.W + 'apron.npz', V=v, F=F, V0=P)
