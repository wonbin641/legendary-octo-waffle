"""The giant as he was before he drank himself into one (GiantMan, in the film GiantSecret): a man at his wife's bench in a linen shirt
   with its sleeves rolled up, wool trousers, braces, short brown hair. Sewn on his own body (tools/giant/manbase.py), which is made
   slimmer first (SLIM: the game makes what shows of his skin slimmer by the same measure); each cloth let fall over him (sim.py).
       python man.py shirt|trousers      w/man_<piece>.npz
       python man.py write               w/man.bin (pack.gd makes Godot's own files of it)"""
import numpy as np, os, sys, struct
import woman as M, sim, bits as B, dress as D
from scipy.ndimage import gaussian_filter1d, maximum_filter1d
GW = os.environ.get('GIANT_WORK', 'build/giant') + '/w/'; K = 23.8; JI, JN = M.JI, M.JN; unit = M.unit
SHIRT, WOOLS, BRACE, HORN = 12, 13, 14, 15   # (the kinds of cloth after her twelve: WifeArt.CLOTH)
_b = np.load(GW + 'man_base.npz'); W0, Q, GR = _b['W'], _b['Q'], _b['G']
# how much slimmer across each bone (its length stays): a strong man, no more
SLIM = {'hips': (.94, 1, .90), 'spine': (.85, 1, .86), 'chest': (.88, 1, .84), 'neck': (.84, 1, .86), 'neck2': (.86, 1, .88)}
for s_ in ('.L', '.R'): SLIM.update({'clav' + s_: .92, 'ua' + s_: .77, 'fa' + s_: .80, 'fat' + s_: .84, 'hand' + s_: .95, 'th' + s_: .86, 'sh' + s_: .86})
NEXT = {'ua': 'fa', 'fa': 'hand', 'fat': 'hand', 'th': 'sh', 'sh': 'ft'}
def slims():
    o = np.tile(np.eye(3), (len(JN), 1, 1))
    for n, k in SLIM.items():
        if isinstance(k, tuple): o[JI[n]] = np.diag(k); continue
        a = NEXT.get(n[:-2]); d = unit(Q[JI[a + n[-2:]]] - Q[JI[n]]) if a else np.zeros(3); o[JI[n]] = k * np.eye(3) + (1 - k) * np.outer(d, d)
    return o
def slim(V, W): S = slims(); return np.einsum('vj,vjk->vk', W, np.einsum('jkl,vjl->vjk', S, V[:, None] - Q[None]) + Q[None])
V = slim(_b['V'], W0); F0, GRP = M.read()[2], M.read()[4]
IS = lambda *b: W0[:, [i for i, n in enumerate(JN) if n[:2] in b or n[:3] in b or (n[0] == 'f' and n[1] in '12345' and 'ha' in b)]].sum(1)
ARM = IS('ua', 'fa', 'ha'); LEG = IS('th', 'sh', 'ft', 'toe')
def form():
    """his body as a tailor's form: the shapes of the muscles taken away"""
    F = F0[GRP['body']]; y = V[:, 1]; who = np.clip((y - .20) / .10, 0, 1) * np.clip((1.52 - y) / .06, 0, 1) * np.clip(1 - IS('ha') * 3, 0, 1); return D.smooth(V, F, who * np.where(ARM > .5, .35, 1), 160), F
def limb(p, a, b, c): d1, d2 = unit(b - a), unit(c - b); l1, l2 = np.linalg.norm(b - a), np.linalg.norm(c - b); t2 = (p - b) @ d2; lo = t2 > 0; t = np.where(lo, l1 + t2, np.minimum((p - a) @ d1, l1)); o = np.where(lo[:, None], b, a); d = np.where(lo[:, None], d2, d1); r = p - o - ((p - o) * d).sum(1)[:, None] * d; return t, r, l1, l2   # (how far down a limb, how far out of its middle line)
def edge(F, n): e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]), 1); u, c = np.unique(e[:, 0].astype(np.int64) * n + e[:, 1], return_counts=True); u = u[c == 1]; return np.stack([u // n, u % n], 1)
def cycles(F, n): import networkx as nx; g = nx.Graph([tuple(e) for e in edge(F, n).tolist()]); return [np.array([q[0] for q in nx.find_cycle(g.subgraph(s))]) for s in nx.connected_components(g)]
def net(keep, lv=2):
    f = F0[GRP['helper-tights']]; q, u = D.part(f, keep(f)); S, PL, F2, _ = M.fine(q, np.zeros((len(q), 4, 2)), len(u), lv); return q, u, S, PL, F2
def ends(F, X): e = np.zeros(len(X), bool); e[np.unique(edge(F, len(X)))] = True; return e
ROLL = .045   # (how far over the elbow the sleeves are rolled up)
SLEEVE = .625; TUCK = .975; WAIST = 1.135; BELT = 1.050   # (where the sleeves end as they are sewn, how far the shirt is tucked in, how high the trousers' net goes; the belt)
def neck_at(X):
    """how high the collar's line lies over the way a point lies from the middle of his neck: low in front, high at the sides"""
    t = np.abs(np.degrees(np.arctan2(X[:, 0], X[:, 2] - .045))); return np.interp(t, [0, 25, 50, 75, 100, 130, 155, 180], [1.508, 1.520, 1.551, 1.581, 1.592, 1.580, 1.565, 1.560])
def only(F, keep, *per):
    u, inv = np.unique(F[keep].ravel(), return_inverse=True); return (np.asarray(inv).reshape(-1, 4),) + tuple(a[u] for a in per)
def shirt():
    ok = np.ones(len(V), bool); tt = np.zeros(len(V))
    for s, g in (('.L', 1), ('.R', -1)): on = (ARM > .3) & (V[:, 0] * g > 0); t, _, l1, l2 = limb(V[on], *(Q[JI[b + s]] for b in ('ua', 'fa', 'hand'))); tt[on] = t / (l1 + l2)
    q, u, S, PL, F = net(lambda f: np.where(ARM[f].min(1) > .3, tt[f].max(1) < SLEEVE, V[f][:, :, 1].min(1) > TUCK)); a = ARM[u]; x = D.smooth(V[u], q, np.clip(np.where(a > .5, .30, 1) * np.clip((1.57 - V[u][:, 1]) / .05, 0, 1), 0, 1), 240); X = S @ x; F, X, W, a = only(F, (X[:, 1] - neck_at(X))[F].max(1) < .004, X, PL @ W0[u], PL @ a); e = np.flatnonzero(ends(F, X) & (X[:, 1] > 1.48)); X[e, 1] = neck_at(X[e]); N = M.normals(X, F); y = X[:, 1]
    o = .010 + .013 * np.exp(-((y - 1.115) / .045) ** 2) * np.clip(1 - a * 2, 0, 1); o = np.where(y < 1.085, .003 + (o - .003) * np.clip((y - 1.052) / .033, 0, 1), o); o = np.where((a < .4) & (y > 1.50), np.interp(y, [1.50, 1.55], [.010, .004]), o); k = np.zeros(len(X))
    for s, g in (('.L', 1), ('.R', -1)): on = (a > .05) & (X[:, 0] * g > 0); t, _, l1, l2 = limb(X[on], *(Q[JI[b + s]] for b in ('ua', 'fa', 'hand'))); k[on] = t / (l1 + l2); e = np.interp(k[on], [-.1, .05, .25, .45, .60, SLEEVE], [.010, .015, .020, .022, .019, .012]); m = np.clip(a[on] * 1.4, 0, 1); o[on] = o[on] * (1 - m) + e * m
    X = X + N * o[:, None]; pin = np.where(ends(F, X), 1., 0.); pin = np.maximum(pin, np.where((a < .4) & (y < 1.056), 1., 0)); return X, F, pin, W, a, k
def trousers():
    q, u, S, PL, F = net(lambda f: (V[f][:, :, 1].max(1) < WAIST) & (V[f][:, :, 1].min(1) > .055) & (ARM[f].max(1) < .3)); y0 = V[u][:, 1]; x = D.smooth(V[u], q, np.clip((y0 - .1) / .05, .3, 1), 90); X = S @ x; W = PL @ W0[u]; N = M.normals(X, F); y = X[:, 1]; X = X + N * np.interp(y, [.08, .5, .80, .95, 1.03, 1.06], [.012, .012, .012, .010, .010, .0085])[:, None]; an = np.zeros(len(X))
    for s, g in (('.L', 1), ('.R', -1)):   # (a leg hangs straight from the thigh: it does not follow the calf)
        on = (X[:, 0] * g > 0) & (y < .84); t, r, l1, l2 = limb(X[on], *(Q[JI[b + s]] for b in ('th', 'sh', 'ft'))); l = np.linalg.norm(r, axis=1); want = np.interp(t / (l1 + l2), [.15, .35, .55, .75, 1.0], [.090, .092, .086, .084, .083]); up = np.maximum(l, want); kk = np.clip((.84 - y[on]) / .10, 0, 1); X[on] += r / l[:, None] * ((up - l) * kk)[:, None]; X[on, 0] = g * np.maximum(X[on, 0] * g, .004)
    pin = np.where(ends(F, X) & (y > .3), 1., 0.); pin = np.maximum(pin, np.where(y > 1.046, 1., 0)); return X, F, pin, W
def around(parts, y, n=256, reach=.008, smooth=2.5):
    """how far out the clothes reach round him at a height: angle from the front to his left -> how far from the middle"""
    Vf, Ff = form(); t, r, zc = D.ring(Vf, Ff[ARM[Ff].max(1) < .45], y, n); out = r.copy()
    for P in parts:
        q = P[np.abs(P[:, 1] - y) < reach]; d = q[:, [0, 2]] - [0, zc]; a = np.arctan2(d[:, 0], d[:, 1]); h = np.hypot(d[:, 0], d[:, 1]); k = np.round((a + np.pi) / (2 * np.pi) * n).astype(int) % n; np.maximum.at(out, k, h)
    return t, gaussian_filter1d(maximum_filter1d(out, 5, mode='wrap'), smooth, mode='wrap'), zc
ONE = lambda b: np.eye(len(JN))[JI[b]]
ramp = lambda x: (lambda k: k * k * (3 - 2 * k))(np.clip(x, 0, 1))
def upper(X, s):
    """points by his upper arm: how far under the elbow (less than nothing: over it), which way about the arm, how far out of its middle; and the arm's own ways"""
    a, b = Q[JI['ua' + s]], Q[JI['fa' + s]]; ax = unit(b - a); d = X - b; t = d @ ax; r = d - t[:, None] * ax; e1 = unit(np.cross(ax, [0, 0, 1.])); e2 = np.cross(ax, e1); return t, np.arctan2(r @ e2, r @ e1), np.linalg.norm(r, axis=1), ax, e1, e2
def over(s, g):
    """his skin where the rolled sleeve lies about it: how far out each way (from -pi on), and what it goes by"""
    sx, sw, _ = skin(); t, h, r, *_ = upper(sx, s); m = (np.abs(t + ROLL + .022) < .030) & (r < .085) & (sx[:, 0] * g > .15); b = np.linspace(-np.pi, np.pi, 37); far = np.array([r[m][np.abs((h[m] - x + np.pi) % (2 * np.pi) - np.pi) < .25].max() for x in b[:-1]]); far = gaussian_filter1d(maximum_filter1d(far, 3, mode='wrap'), 1.5, mode='wrap'); return b, np.r_[far, far[0]], sw[m].mean(0)
def rolled(z):
    """the sleeves, sewn to under the elbow, rolled up to over it (there a cloth would fold into the arm at every bend): cut straight across, and drawn in to lie about the arm"""
    for s, g in (('.L', 1), ('.R', -1)):
        on = lambda: (z['arm'] > .4) & (z['V'][:, 0] * g > 0)
        t = upper(z['V'], s)[0]; z['F'], z['V'], z['W'], z['arm'], z['along'] = only(z['F'], ~(on()[z['F']].all(1) & (t[z['F']].max(1) > -ROLL)), z['V'], z['W'], z['arm'], z['along']); t, h, r, ax, e1, e2 = upper(z['V'], s); b, far, _ = over(s, g); want = np.interp(h, b, far) + .010; k = ramp((t + ROLL + .12) / .085) * on(); k = k[:, None]; z['V'] = z['V'] + (np.cos(h)[:, None] * e1 + np.sin(h)[:, None] * e2) * ((want + .22 * np.maximum(r - want, 0) - r)[:, None] * k)
        for c in cycles(z['F'], len(z['V'])):
            if z['V'][c][:, 0].mean() * g > .2 and z['V'][c][:, 1].mean() > 1.1: z['V'][c] += ax * (-ROLL - t[c])[:, None]
def sewn():
    """the shirt and the trousers, each cut off where the belt hides its end; the shirt's sleeves rolled up"""
    o = []
    for n in ('shirt', 'trousers'): z = {k: v for k, v in np.load(GW + 'man_%s.npz' % n).items()}; y = z['V'][:, 1][z['F']]; k = (y.max(1) > BELT - .008) if n == 'shirt' else (y.min(1) < BELT + .006); k |= z['arm'][z['F']].min(1) > .4; z['F'], z['V'], z['W'], z['arm'], z['along'] = only(z['F'], k, z['V'], z['W'], z['arm'], z['along']); o.append(z)
    rolled(o[0])
    for c in cycles(o[0]['F'], len(o[0]['V'])):   # (the shirt's edge about his neck runs from one square of its net to the next: evened out, under the collar's band)
        if o[0]['V'][c][:, 1].mean() > 1.45: o[0]['V'][c] = np.stack([gaussian_filter1d(o[0]['V'][c][:, k], 2.5, mode='wrap') for k in range(3)], 1)
    return o
def bits():
    """the belt with its buckle, the braces with their clasps, the collar's band, the rolled cuffs, the buttons -> [(name, V, F, kind, shares, one a point)]"""
    import trimesh; from scipy.spatial import cKDTree; sh, tr = sewn(); out = []; tw = cKDTree(sh['V'][sh['arm'] < .4]); SW = sh['W'][sh['arm'] < .4]; near = lambda p, n=24: SW[tw.query(p, n)[1]].mean(1); wt = cKDTree(tr['V']); TW = tr['W']; ww = TW[wt.query([[0, 1.05, .1], [.12, 1.05, 0], [-.12, 1.05, 0], [0, 1.05, -.12]], 40)[1]].mean((0, 1)); up = np.array([0, 1., 0])
    add = lambda n, vf, kind, W: out.append((n, vf[0], vf[1], kind, np.tile(W, (len(vf[0]), 1)) if np.ndim(W) == 1 else W)); yc = BELT; t, r, zc = around([sh['V'][sh['arm'] < .4], tr['V']], yc, reach=.022, smooth=4); r = r + .0025; h = .0165
    add('belt', B.band([(yc - h, r - .001, zc, t), (yc - h, r + .0024, zc, t), (yc - h + .002, r + .0036, zc, t), (yc + h - .002, r + .0036, zc, t), (yc + h, r + .0024, zc, t), (yc + h, r - .001, zc, t)]), B.LEATHER, ww); on = lambda a, dr=0., dy=0.: (np.array([np.sin(a) * (np.interp(a, t, r, period=2 * np.pi) + dr), yc + dy, zc + np.cos(a) * (np.interp(a, t, r, period=2 * np.pi) + dr)]), np.array([np.sin(a), 0, np.cos(a)]), np.array([np.cos(a), 0, -np.sin(a)]))
    p, n, x = on(0, .0060); sq = np.array([(-1, -1), (-1, 0), (-1, 1), (0, 1), (1, 1), (1, 0), (1, -1), (0, -1)]) * [.0225, .0215]; add('buckle', B.merge([B.pipe(np.array([p + x * a + up * b for a, b in sq]), .0027, 8, up=n, closed=True), B.pipe(np.array([p + x * -.0225 + n * .001, p + n * .003, p + x * .0235 + n * .001]), .0018, 8, up=n)]), B.BRASS, ww)
    # the braces: up the front, over the shoulders, together behind and down in one
    me = trimesh.Trimesh(sh['V'], M.tri(sh['F']), process=False)
    def ray(o, d): loc, ri, _ = me.ray.intersects_location(np.atleast_2d(o), np.atleast_2d(d)); q = np.atleast_2d(o) + np.nan; l = np.full(len(q), 9.); [(l.__setitem__(i, e), q.__setitem__(i, c)) for i, c in zip(ri, loc) if (e := np.linalg.norm(c - np.atleast_2d(o)[i])) < l[i]]; return q
    for g in (1, -1):
        L = []; mid = lambda y, z0=.0: np.array([0, y, z0]); fy = np.linspace(1.066, 1.47, 40); xs = np.interp(fy, [1.06, 1.30, 1.47], [.078, .098, .120]); L.append(ray(np.stack([g * xs, fy, np.full(40, .6)], 1), np.tile([0, 0, -1.], (40, 1)))); c = np.array([g * .127, 1.40, .01]); an = np.radians(np.linspace(28, 152, 44)); dr = np.stack([np.interp(an, [0.5, 2.65], [0, -.06]) * g, np.sin(an), np.cos(an)], 1); dr = unit(dr); L.append(ray(c + dr * .5, -dr)); by = np.linspace(1.44, 1.066, 40); bx = np.interp(by, [1.068, 1.20, 1.44], [.012, .018, .108]); L.append(ray(np.stack([g * bx, by, np.full(40, -.6)], 1), np.tile([0, 0, 1.], (40, 1))))
        C = np.concatenate(L); C = C[~np.isnan(C[:, 0])]; keep = [0]
        for i in range(1, len(C)):
            if np.linalg.norm(C[i] - C[keep[-1]]) > .006: keep.append(i)
        C = C[keep]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; m = int(d[-1] / .008); C = np.stack([np.interp(np.linspace(0, d[-1], m), d, C[:, k]) for k in range(3)], 1); C = np.stack([gaussian_filter1d(C[:, k], 2.2, mode='nearest') for k in range(3)], 1); d_, i_ = cKDTree(sh['V']).query(C, 8); Nn = unit(M.normals(sh['V'], sh['F'])[i_].mean(1)); T = unit(np.gradient(C, axis=0)); side = unit(np.cross(Nn, T)); wd = .030; q = []
        for a in (-.5, -.25, 0, .25, .5): p = C + side * wd * a; e, j = cKDTree(sh['V']).query(p, 6); nn = M.normals(sh['V'], sh['F'])[j]; lift = np.einsum('kij,kij->ki', sh['V'][j] - p[:, None], nn).max(1); q.append(p + Nn * (gaussian_filter1d(maximum_filter1d(np.maximum(lift, 0), 5), 1.5) + .0018)[:, None])
        top = np.stack(q, 1); low = top - Nn[:, None] * .0022; R_ = np.concatenate([top, low[:, ::-1]], 1); f = B.grid(len(C), R_.shape[1], True); vv = R_.reshape(-1, 3); f = f if (M.normals(vv, f)[2::R_.shape[1]] * Nn).sum() > 0 else f[:, ::-1]; add('brace%d' % g, (vv, f), BRACE, near(vv)); p = top[7, 2] + Nn[7] * .0026; add('clasp%d' % g, B.merge([B.pipe(np.array([p + side[7] * a * .0185 + T[7] * b * .012 for a, b in [(-1, -1), (-1, 1), (1, 1), (1, -1)]]), .0020, 8, up=Nn[7], closed=True), B.ribbon(np.array([p - T[7] * .010 + Nn[7] * .0004, p + Nn[7] * .0010, p + T[7] * .010 + Nn[7] * .0004]), side[7], .030, .002)]), B.BRASS, near(p[None])[0])
    # the collar's band, the rolled cuffs
    for c in cycles(sh['F'], len(sh['V'])):
        L = sh['V'][c]; m = L.mean(0); L = np.stack([gaussian_filter1d(L[:, k], 1.5, mode='wrap') for k in range(3)], 1); w = sh['W'][c].mean(0)
        if m[1] > 1.45:
            L = np.stack([gaussian_filter1d(L[:, k], 3, mode='wrap') for k in range(3)], 1); u = unit((L - m) * [1, 0, 1]); lean_ = .22; rows = [(-.0065, .0010), (-.0050, .0032), (.004, .0034), (.012, .0026), (.022, .0010), (.0245, -.0004), (.0240, -.0022), (.012, -.0010), (-.004, -.0010)]; v = np.stack([L + up * a + u * (b - a * lean_) for a, b in rows]); sx, _, sn = skin(); st = cKDTree(sx); ease = np.interp(np.abs(np.degrees(np.arctan2(L[:, 0], L[:, 2] - .045))), [24, 62], [.005, 0])   # (his throat comes forward as he lifts his head)
            need = np.stack([(.0042 if b > .0008 else .0018) + ease - np.einsum('vkj,vkj->vk', q[:, None] - sx[(i := st.query(q, 5)[1])], sn[i]).min(1) for q, (a, b) in zip(v, rows)]); hi = np.array([max(a, 0) / .0245 for a, _ in rows]); foot = np.maximum(need[hi == 0].max(0), 0); tilt = np.maximum(((need - foot)[hi > .3] / hi[hi > .3][:, None]).max(0), 0)   # (it stands clear of his throat, leaning out where that is in its way)
            foot, tilt = (gaussian_filter1d(maximum_filter1d(q, 5, mode='wrap'), 3, mode='wrap') for q in (foot, tilt)); print('collar out by', foot.max() * 1e3, 'leaning', tilt.max() * 1e3); v = np.concatenate([q + u * (foot + tilt * h)[:, None] for q, h in zip(v, hi)]); f = B.grid(len(rows), len(L)); f = f if (M.normals(v, f)[len(L):2 * len(L)] * u).sum() > 0 else f[:, ::-1]; add('collar', (v, f), SHIRT, np.tile(sh['W'][c], (len(rows), 1)))
        elif abs(m[0]) > .2 and m[1] > 1.0:
            s = '.L' if m[0] > 0 else '.R'; ax = unit(Q[JI['fa' + s]] - Q[JI['ua' + s]]); d = L - m; al = d @ ax; d = d - al[:, None] * ax; rad = np.linalg.norm(d, axis=1); d = d / rad[:, None]; rad = gaussian_filter1d(rad * .5 + rad.mean() * .5, 3, mode='wrap'); th = np.linspace(0, 2 * np.pi, len(L), endpoint=False); wob = lambda i: .0016 * np.sin(th * 5 + i * 1.7) + .0011 * np.sin(th * 9 + i * 2.9); sk = .005 * np.sin(th + 1.0)
            rows = [(.002, -.0010), (.0050, .0020), (.0050, .0062), (.0020, .0092), (-.010, .0102), (-.022, .0098), (-.0245, .0082), (-.0235, .0076), (-.026, .0086), (-.036, .0084), (-.044, .0070), (-.0465, .0042), (-.0450, -.0010)]; v = np.concatenate([m + ax * (a + sk)[:, None] + d * (rad + b + wob(i) * (b > .004))[:, None] for i, (a, b) in enumerate(rows)]); f = B.grid(len(rows), len(L)); f = f if (M.normals(v, f)[4 * len(L):5 * len(L)] * d).sum() > 0 else f[:, ::-1]; add('cuff' + s, (v, f), SHIRT, w)
    fy = np.linspace(1.4985, 1.262, 44); C = ray(np.stack([np.zeros(44), fy, np.full(44, .6)], 1), np.tile([0, 0, -1.], (44, 1))); T = unit(np.gradient(C, axis=0)); q = []
    for a in np.linspace(-.5, .5, 7): x_ = ray(np.stack([np.full(44, a * .031), fy, np.full(44, .6)], 1), np.tile([0, 0, -1.], (44, 1))); x_[:, 2] = gaussian_filter1d(x_[:, 2], 1.2, mode='nearest') + (.0022 if abs(a) < .45 else .0004); q.append(x_)
    f = B.grid(44, 7, False); v = np.stack(q, 1).reshape(-1, 3); f = f if M.normals(v, f)[:, 2].mean() > 0 else f[:, ::-1]; add('placket', (v, f), SHIRT, near(v))
    for y in (1.489, 1.431, 1.373, 1.315): p = ray([[0, y, .6]], [[0, 0, -1.]])[0]; j = cKDTree(sh['V']).query(p, 12)[1]; n = unit(M.normals(sh['V'], sh['F'])[j].mean(0)); add('button', B.turnd([(0, .0016), (.0026, .0014), (.0034, .0022), (.0050, .0022), (.0058, .0012), (.0058, -.001)], 16, p + n * .0030, n), HORN, near(p[None])[0])
    return out
def hair(name='short02'):
    """MakeHuman's short hair (CC0) laid on his head, clear of the skin -> points, faces, their places"""
    from scipy.spatial import cKDTree; p = M.Proxy('hair', name); j = JI['head']; Gh = GR[j]; X = (_b['V'] - Q[j]) @ Gh; k = np.array([abs(X[a, i] - X[b, i]) / q for i, (a, b, q) in enumerate(p.scale)]); v = p.P @ X + p.D * k; v = v @ Gh.T + Q[j]; hx, hn = _b['HX'], _b['HN']; t = cKDTree(hx)
    for _ in range(3): d, i = t.query(v, 8); up = np.einsum('kij,kij->ki', v[:, None] - hx[i], hn[i]).mean(1); n = unit(hn[i].mean(1)); v = v + n * np.clip(.0035 - up, 0, .02)[:, None]
    return v, p.F, p.uv(), p
# ---- as the game reads him
PAR = [-1, 0, 1, 2, 3, 4, 2, 6, 7, 8, 8, 10, 11, 12, 10, 14, 15, 10, 17, 18, 10, 20, 21, 10, 23, 24, 0, 26, 27, 28, 2, 30, 31, 32, 32, 34, 35, 36, 34, 38, 39, 34, 41, 42, 34, 44, 45, 34, 47, 48, 0, 50, 51, 52]   # (GiantBones.PARENT)
BETW = {(6, 7): (57, 58, 59), (7, 8): (60, 61), (0, 26): (62, 63, 64), (26, 27): (65, 66), (30, 31): (67, 68, 69), (31, 32): (70, 71), (0, 50): (72, 73, 74), (50, 51): (75, 76)}   # (GiantBones.BETWEEN)
def spread(W):
    """the shares of his 54 bones spread over the twenty between two of them, so that a sleeve bends round as his arm does (tools/giant/flex.py: prior)"""
    w = np.zeros((len(W), 77)); w[:, :54] = W; anc = lambda k: [] if k < 0 else [k] + anc(PAR[k])
    for (p, c), hs in BETW.items():
        D_ = np.array([b < 54 and c in anc(b) for b in range(77)]); own = np.isin(np.arange(77), hs); d = w[:, D_].sum(1); u = w[:, ~D_].sum(1); m = (d > 1e-4) & (u > 1e-4); k = len(hs) + 1; x = k * np.clip(d[m] / (d[m] + u[m]), 0, 1); a = w[m]; a[:, ~D_] *= (np.clip(1 - x, 0, 1) / u[m])[:, None]; a[:, D_] *= (np.clip(x - k + 1, 0, 1) / d[m])[:, None]
        for i, h in enumerate(hs): a[:, h] = np.clip(1 - np.abs(x - 1 - i), 0, 1)
        w[m] = a
    return w / w.sum(1, keepdims=True)
def even(W, F, n=10):
    """shares evened out along a cloth"""
    E = M.edges(F); a, b = np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]]; dg = np.maximum(np.bincount(a, minlength=len(W)), 1)[:, None]
    for _ in range(n): W = .5 * W + .5 * np.stack([np.bincount(a, W[b, j], len(W)) for j in range(W.shape[1])], 1) / dg
    return W
def skin():
    """his skin as the game moves it (giant.bin, the finest of its meshes): where its points lie once he is slim, their shares of the 77 bones, and the way they face"""
    b = open(GW + 'giant.bin', 'rb').read(); o = 12; n = struct.unpack_from('<I', b, o)[0]; o += 8; v = np.frombuffer(b, '<f4', n * 3, o).reshape(-1, 3) / K; o += n * (12 + 12 + 16 + 8 + 4 + 8); i4 = np.frombuffer(b, np.uint8, n * 4, o).reshape(-1, 4).astype(int); w4 = np.frombuffer(b, np.uint8, n * 4, o + n * 4).reshape(-1, 4) / 255.
    S = slims(); T = np.tile(np.eye(3), (77, 1, 1)); T[:54] = S[:54]; at = np.zeros((77, 3)); at[:54] = Q[:54]
    for (p, c), hs in BETW.items(): T[list(hs)] = S[c]; at[list(hs)] = Q[c]   # (GiantBones.BETWEEN: each about the joint it bends)
    x = np.einsum('vk,vkj->vj', w4, np.einsum('vkjl,vkl->vkj', T[i4], v[:, None] - at[i4]) + at[i4]); W = np.zeros((n, 77)); np.put_along_axis(W, i4, 0, 1); np.add.at(W, (np.repeat(np.arange(n), 4), i4.ravel()), w4.ravel()); return x, W, np.frombuffer(b, '<f4', n * 3, 20 + n * 12).reshape(-1, 3)
def collared(X, W, F):
    """what a shirt goes by about his neck: his skin's own shares (it shows there, and rises with his arm: a cloth that went by others lay under it)"""
    from scipy.spatial import cKDTree; sx, sw, _ = skin(); d, i = cKDTree(sx).query(X, 12); g = np.exp(-(d / .012) ** 2 / 2) + 1e-9; N_ = np.einsum('vk,vkj->vj', g, sw[i]) / g.sum(1, keepdims=True); r = np.hypot(X[:, 0], X[:, 2] - .045)
    k = np.clip((X[:, 1] - 1.32) / .10, 0, 1) * np.clip((.27 - r) / .10, 0, 1); k = (k * k * (3 - 2 * k))[:, None]; w = W * (1 - k) + N_ * k; return w * (1 - k) + even(w, F, 6) * k
def hairpic():
    """the picture of MakeHuman's short hair (CC0) as the game wants a head of hair: how bright, how deep, a number, where there is any; only what is used of it"""
    from PIL import Image; from scipy.ndimage import gaussian_filter; a = np.asarray(Image.open(M.CC0 + 'hair/short02/short02_diffuse.png').convert('RGBA'), float) / 255; al = a[..., 3].copy(); al[1930:, 1660:] = 0; l = (a[..., :3] * [.45, .35, .20]).sum(-1); w = al + 1e-3; mean = gaussian_filter(l * w, 60) / gaussian_filter(w, 60); wide = gaussian_filter(l * w, 9) / gaussian_filter(w, 9); hi = l / np.maximum(mean, .02); o = np.zeros(a.shape); o[..., 0] = np.clip((hi - .45) / 1.35, 0, 1); o[..., 1] = np.clip((wide / np.maximum(mean, .02) - .55) / .55, 0, 1); o[..., 2] = np.clip(.5 + (hi - wide / np.maximum(mean, .02)) * .9, 0, 1); o[..., 3] = al
    im = Image.fromarray((o * 255).round().astype(np.uint8)); im.resize((1024, 1024), Image.LANCZOS).save(GW + 'man_hair.webp', quality=88, method=6, exact=True)
def strap(a, by=3):
    """a brace for the far form: every third of its rows, without the side that lies on the shirt (thinned out like the rest, that side would come through it)"""
    r = np.unique(np.r_[np.arange(0, len(a['x']) // 10, by), len(a['x']) // 10 - 1]) * 10; f = np.concatenate([np.concatenate([np.stack([r[:-1] + i, r[:-1] + j, r[1:] + j], 1), np.stack([r[:-1] + i, r[1:] + j, r[1:] + i], 1)]) for i, j in ((9, 0), (0, 1), (1, 2), (2, 3), (3, 4), (4, 5))])
    return f if np.einsum('ij,ij->i', np.cross(a['x'][f[:, 1]] - a['x'][f[:, 0]], a['x'][f[:, 2]] - a['x'][f[:, 0]]), a['n'][f].mean(1)).sum() > 0 else f[:, ::-1]
def write():
    import game as G; import pickle; sh, tr = sewn(); L = [('shirt', sh['V'], sh['F'], SHIRT, sh['W']), ('trousers', tr['V'], tr['F'], WOOLS, tr['W'])] + bits(); hv, hf, hu, _ = hair(); BV, BF = V, F0[GRP['body']]; occ = [(v, M.tri(f)) for _, v, f, _, _ in L] + [(BV, M.tri(BF[(BV[BF][:, :, 1].min(1) > 1.5) | (ARM[BF].min(1) > .9) & (IS('ha', 'fa')[BF].min(1) > .8)])), (hv, M.tri(hf))]; ov, of = B.merge(occ); shade = G.Shade(ov, of); surf = []; from scipy.spatial import cKDTree; w0 = collared(sh['V'], even(spread(sh['W']), sh['F'], 14), sh['F']); cuff = {s: over(s, g)[2] for s, g in (('.L', 1), ('.R', -1))}
    for s, g in (('.L', 1), ('.R', -1)): k = (ramp((upper(sh['V'], s)[0] + ROLL + .080) / .035) * ((sh['arm'] > .4) & (sh['V'][:, 0] * g > 0)))[:, None]; w0 = w0 * (1 - k) + cuff[s] * k   # (what is in the rolled cuff goes as the cuff does, and that as his arm there)
    girt = spread(next(w for n, _, _, _, w in L if n == 'belt')[:1])[0]; held = lambda p: ramp((BELT + .080 - p[:, 1]) / .060) * ramp((p[:, 1] - BELT + .080) / .060); k = (held(sh['V']) * (sh['arm'] < .4))[:, None]; w0 = w0 * (1 - k) + girt * k   # (and what the belt holds goes as the belt: the shirt above it, the trousers under it)
    tw = cKDTree(sh['V']); hung = lambda p: (lambda d, i: np.einsum('vk,vkj->vj', (g := 1 / (d + .002) ** 2), w0[i]) / g.sum(1, keepdims=True))(*tw.query(p, 6))
    for name, v, f, kind, w in L:
        f = G.outward(v, np.asarray(f)) if name not in ('shirt', 'trousers', 'placket', 'collar') else np.asarray(f); n = M.normals(v, f); ao = shade(v, n, far=.20); w = spread(w) if name[:4] != 'cuff' else np.tile(cuff[name[4:]], (len(v), 1))
        if name != 'shirt' and v[:, 1].min() > BELT + .1 and np.abs(v[:, 0]).max() < .24 or name[:5] == 'brace': k = np.clip((v[:, 1:2] - 1.20) / .10, 0, 1); w = w * (1 - k) + hung(v) * k   # (what is sewn on the shirt goes where the shirt goes)
        if name in ('shirt', 'trousers'):
            E = M.edges(f); a, b = np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]]; dg = np.maximum(np.bincount(a, minlength=len(ao)), 1); w = w0 if name == 'shirt' else (lambda k, w: w * (1 - k) + girt * k)(held(v)[:, None], even(w, f, 14))
            for _ in range(2): ao = .4 * ao + .6 * np.bincount(a, ao[b], len(ao)) / dg
        t = M.tri(f); t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]; i4, w4 = G.best4(w); c = np.zeros((len(v), 4)); c[:, 0] = ao; c[:, 1] = kind / 32.; c[:, 2] = 1; T = unit(np.cross(n, [.31, .2, .93])); surf.append(dict(x=v, n=n, t=T, uv=np.zeros((len(v), 2)), c=c, i=i4, w=w4, f=t, name=name))
    q = {k: np.concatenate([a[k] for a in surf]) for k in ('x', 'n', 't', 'uv', 'c', 'i', 'w')}; off = np.cumsum([0] + [len(a['x']) for a in surf]); fs = [a['f'] + o for a, o in zip(surf, off)]; tot = sum(len(f) for f in fs); print('cloth points', len(q['x']), 'triangles', tot); f_ = open(GW + 'man.bin', 'wb'); u32 = lambda *a: f_.write(struct.pack('<%dI' % len(a), *a)); fl = lambda a: f_.write(np.asarray(a, np.float32).tobytes()); f_.write(b'MAN1'); u32(2)
    for want in (tot, 17000):
        lod = []
        for a, f in zip(surf, fs):
            share = min(max(want * len(f) // tot, 60), len(f)); to = f.min() - a['f'].min()
            if share < len(f) and a['name'][:5] == 'brace': lod.append(strap(a) + to); continue
            lod.append((G.simp(a['x'] * K, a['f'], np.c_[a['n'], a['c'][:, 0]], [.35, .35, .35, .15], share) + to) if share < len(f) else f)
        F = np.concatenate(lod); u, inv = np.unique(F.ravel(), return_inverse=True); idx = np.asarray(inv).reshape(-1, 3)[:, ::-1].astype(np.uint32).ravel(); u32(len(u), len(idx)); fl(q['x'][u] * K); fl(q['n'][u]); fl(np.c_[q['t'][u], np.ones(len(u))]); fl(q['uv'][u]); f_.write((np.clip(q['c'][u], 0, 1) * 255).round().astype(np.uint8).tobytes()); f_.write(q['i'][u].astype(np.uint8).tobytes()); f_.write(q['w'][u].astype(np.uint8).tobytes()); f_.write(idx.tobytes()); print('  ', len(u), len(idx) // 3)
    # the hair, from the head's joint as he stands
    t = M.tri(hf); uv = np.concatenate([hu[:, :3], hu[:, [0, 2, 3]]]) if hu.shape[1] == 4 else hu; bad = (t[:, 0] == t[:, 1]) | (t[:, 1] == t[:, 2]) | (t[:, 0] == t[:, 2]); n = M.normals(hv, hf); vi, U, F = G.corners(t[~bad], uv[~bad]); x, n = hv[vi], n[vi]; j = Q[JI['head']]; top = np.array([0, x[:, 1].max() + .02, j[2] + .000]); d = x - top; T = unit(d - (d * n).sum(1, keepdims=True) * n); ao = np.clip(shade(x, n, rays=40, far=.05, lift=.002), 0, 1); c = np.c_[ao, np.zeros(len(x)), np.full(len(x), .45), np.ones(len(x))]; idx = F[:, ::-1].astype(np.uint32).ravel(); u32(len(x), len(idx)); fl((x - j) * K); fl(n); fl(np.c_[T, np.ones(len(x))]); fl(np.stack([U[:, 0], 1 - U[:, 1]], 1)); f_.write((np.clip(c, 0, 1) * 255).round().astype(np.uint8).tobytes()); f_.write(idx.tobytes()); f_.close(); print('   hair', len(x), len(idx) // 3); hairpic()
    S = slims(); v3 = lambda a: 'Vector3(%.4f, %.4f, %.4f)' % tuple(a); o = ['class_name ManBones', 'extends RefCounted', '## The giant as the man he was (GiantMan), made by tools/wife/man.py: not to be changed by hand. How much slimmer each bone of his is', "## than the giant's, about its joint and across itself (a matrix's three columns; the bones not named: as they were)", 'const THIN := {%s}' % ', '.join('%d: [%s]' % (i, ', '.join(v3(S[i][:, k]) for k in range(3))) for i in range(len(JN)) if np.abs(S[i] - np.eye(3)).max() > 1e-6 and JN[i][:4] != 'hand')]
    open(GW + 'manbones.gd', 'w').write('\n'.join(o) + '\n')
if __name__ == '__main__':
    what = sys.argv[1]
    if what in ('shirt', 'trousers'):
        P = shirt() if what == 'shirt' else trousers(); BV, BF = form(); keep = (ARM[BF].max(1) < 2)
        v = sim.drape(P[0], P[1], P[2], [(BV, BF[keep], .002)], frames=34, mass=.13 if what == 'shirt' else .20, stiff=22, bend=.30 if what == 'shirt' else .9, shear=5, quality=8, gap=.002, self_gap=.002, shrink=-.055 if what == 'shirt' else -.035); np.savez(GW + 'man_%s.npz' % what, V=v, F=P[1], V0=P[0], W=P[3], arm=P[4] if len(P) > 4 else np.zeros(len(v)), along=P[5] if len(P) > 5 else np.zeros(len(v)))
    if what == 'write': write()
    if what == 'look':
        import view as VW; sh, tr = sewn(); VW.clear(); BV, BF = V, F0[GRP['body']]; VW.mesh('body', BV, BF, None, VW.material('s', (.55, .36, .27), rough=.5)); c = VW.material('c', (.62, .58, .48), rough=.9); VW.mesh('shirt', sh['V'], sh['F'], None, c); w = VW.material('w', (.07, .05, .04), rough=.9); VW.mesh('trousers', tr['V'], tr['F'], None, w); mt = {B.LEATHER: VW.material('l', (.08, .035, .015)), B.BRASS: VW.material('b', (.6, .4, .15), metal=1., rough=.3), BRACE: VW.material('r', (.16, .06, .03), rough=.6), SHIRT: c, HORN: VW.material('h', (.12, .07, .04), rough=.3)}
        for n, v, f, k, _ in bits(): VW.mesh(n, v, f, None, mt[k])
        hv, hf, hu, _ = hair(); VW.mesh('hair', hv, hf, hu, VW.material('hair', alpha=M.CC0 + 'hair/short02/short02_diffuse.png', rough=.6)); VW.lights(.7, 60., (-1.6, 2.4, 2.8), 1.6, (0, 1.2, 0)); o = sys.argv[2]
        for i, (e, a, fv) in enumerate((((0, 1.15, 4.2), (0, .93, 0), 27), ((-1.0, 1.55, 1.9), (0, 1.36, 0), 26), ((1.3, 1.5, -2.0), (0, 1.30, 0), 30), ((-.5, 1.72, 1.1), (0, 1.66, .08), 20))): VW.shoot('%s_%d.jpg' % (o, i), e, a, fv, (560, 700), 24)
