"""His coat let fall on him (Blender's cloth). Its cloth is as large everywhere as the pictures have it, his arms hanging; it
   is put on him roughly, his arms as in the pose he is made in (or any other), and finds its own way from there: drawn up at
   the sides, sliding, hanging. The sash and the collar hold it; a form inside keeps it off him as far as the pictures have it.
   python drape.py k [frames] -> w/coat_k.npz (the pose he is made in)"""
import place, bpy, numpy as np, sys, time
import garment as G, fit, human as H, rast_e as R
from place import W, O
from scipy.spatial import cKDTree
def bl(V): return np.c_[V[:, 0], -V[:, 2], V[:, 1]].astype(np.float32)
def obj(name, V, F):
    m = bpy.data.meshes.new(name); m.from_pydata(bl(V).tolist(), [], [[int(a) for a in dict.fromkeys(f)] for f in F.tolist()]); m.update(); o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); return o
def co(o):
    d = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(d); m = e.to_mesh(); a = np.empty(len(m.vertices) * 3, np.float32); m.vertices.foreach_get('co', a); e.to_mesh_clear(); a = a.reshape(-1, 3); return np.c_[a[:, 0], a[:, 2], -a[:, 1]]
_B = {}
def him(arms):
    """what of him is under the coat, a little thinner than he is: the shoulders and arms, the neck's root"""
    P, _, bn, X = fit.body(face=fit.FACE, arms=arms)
    if not _B:
        hf = H.read()[2][H.group('body')]; on = np.array([b.startswith(('upperarm', 'lowerarm', 'wrist', 'metacarpal', 'finger', 'shoulder01', 'clavicle', 'spine01', 'spine02', 'breast', 'neck01')) for b in bn]); y0 = fit.body(face=fit.FACE)[0]; c = y0[hf].mean(1); m = (X[:, on].sum(1)[hf].mean(1) > .5) & (c[:, 1] > 1.12); u, inv = np.unique(hf[m], return_inverse=True); _B.update(u=u, F=inv.reshape(-1, 4), N=None, th=np.where(X[u][:, [i for i, b in enumerate(bn) if b.startswith(('upperarm', 'lowerarm', 'shoulder01'))]].sum(1) > .5, .009, .012), hand=X[u][:, [i for i, b in enumerate(bn) if b.startswith(('wrist', 'metacarpal', 'finger'))]].sum(1))
    V = P[_B['u']]; n = R.normals(V, R.tri(_B['F'])); return V - n * _B['th'][:, None]
def out_of(V, B, BF, by=.006, times=4, only=None):
    """what of the cloth is inside him put outside"""
    n = R.normals(B, R.tri(BF)); t = cKDTree(B); V = V.copy(); i0 = np.arange(len(V)) if only is None else np.flatnonzero(only)
    for _ in range(times): d, i = t.query(V[i0], k=4); w = 1 / (d + 1e-4); w /= w.sum(1, keepdims=True); m = (n[i] * w[..., None]).sum(1); m /= np.linalg.norm(m, axis=1, keepdims=True); h = ((V[i0] - (B[i] * w[..., None]).sum(1)) * m).sum(1); q = (h < by) & (d[:, 0] < .06); V[i0[q]] += m[q] * (by - h[q])[:, None]
    return V
def carried(g, arms):
    """the cloth put on him roughly: by the shoulders the cut carried along with his arms as they go up from hanging, beyond
    them a wide tube hanging on the arm"""
    V, ix, k = g['V'], g['idx'], g['k']; ring = g['ring']; ns = G.NS * k; o = V.copy(); U = G.grid(k, True)['V']; seam = np.array([ix[('s', sx, i, 0)] for sx in (1, -1) for i in range(ring)]); ds = cKDTree(V[seam]).query(V)[0]
    for sx, a in ((1, arms[0]), (-1, arms[1])):
        f = np.array([sx, 1, 1]); S1, E1, Q1, u1, u2 = [np.asarray(q, float) for q in a]; P = V * f; m = P[:, 0] > .04; s = np.full(len(V), -1.0); I = np.array([[ix[('s', sx, i, j)] for i in range(ring)] for j in range(ns + 1)]); s[I] = np.linspace(0, 1, ns + 1)[:, None]
        M = fit.limb(fit.SHO, fit.ELB, S1, E1, 1.0, (0, 0, 1), u1); d = np.where(s >= 0, ds, -ds); hi = K_ss(1.16, 1.40, P[:, 1]); w = K_ss(-.095 - .02 * hi, .075, d) * m; q = P * (1 - w)[:, None] + (np.c_[P, np.ones(len(P))] @ M.T)[:, :3] * w[:, None]
        b = K_ss(.10, .55, s)[:, None]; q = q * (1 - b) + U * f * b; o[m] = (q * f)[m]
    return smooth_(o, R.tri(g['F']), 9 * k * k, np.exp(-(np.maximum(ds - .02, 0) / .06) ** 2) * .9 + .1 * (ds < .3))   # (the turn under the arms rounded well off: no fold to begin from)
def K_ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def smooth_(V, F, n, w=None):
    import scipy.sparse as sp; e = np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]; e = np.r_[e, e[:, ::-1]]; a = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(V), len(V))).tocsr(); a.data[:] = 1; a = sp.diags(1 / np.maximum(np.asarray(a.sum(1)).ravel(), 1)) @ a; w = (np.abs(V[:, 0]) > .12)[:, None] * .5 * (1 if w is None else np.asarray(w)[:, None])
    for _ in range(n): V = V + (a @ V - V) * w
    return V
def yields(V, arms, r=.066, far=.13):
    """the form where an arm lies against him: pressed in as far as the arm, for the coat is wide there and gives way"""
    u = V * [-1, 0, -1] + [0, 0, -.03]; u /= np.maximum(np.linalg.norm(u, axis=1, keepdims=True), 1e-9); s = np.linspace(0, far, 45); X = V[:, None] + u[:, None] * s[None, :, None]; hit = np.zeros(X.shape[:2], bool)
    for (S, E, Q, *_), f in zip(arms, (1, -1)):
        for a, b in ((S, E), (E, Q)):
            a, b = np.asarray(a) * [f, 1, 1], np.asarray(b) * [f, 1, 1]; t = np.clip(((X - a) @ (b - a)) / ((b - a) @ (b - a)), .25 if a is S else 0, 1); hit |= np.linalg.norm(X - a - (b - a) * t[..., None], axis=2) < r
    i = np.where(hit.any(1), len(s) - 1 - hit[:, ::-1].argmax(1), 0); return V + u * s[i][:, None]
def run(k=2, arms=None, start=None, frames=36, slack=.004, mass=.2, bend=14.0, quality=6, selfc=True, tens=20., grav=1.0, damp=1.5, free=False, down=(0, -1, 0)):
    """arms: (left, right) as fit.arm gives them, or None: the pose he is made in; start: the cloth there, roughly; free: his arms may lie against him, and nothing holds the cuffs (learn.py); down: the way things fall"""
    arms = arms or (fit.arm(fit.UA_D, fit.FA_D),) * 2; G.REST = .90; g = G.grid(k, False); G.REST = 1.0; V, F, part, ix = g['V'], g['F'], g['part'], g['idx']; y = V[:, 1]; body = np.zeros(len(V), bool); body[np.unique(F[part < 2])] = True; S0 = carried(g, arms) if start is None else (G.grid(k, True)['V'] if isinstance(start, str) else start)
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.frame_start = 1; s.frame_end = frames; s.gravity = tuple(float(q) * 9.81 * grav for q in bl(np.array([down], float))[0]); T = R.tri(F)
    seam = np.array([ix[('s', sx, i, 0)] for sx in (1, -1) for i in range(g['ring'])]); ds = cKDTree(V[seam]).query(V)[0]; B = him(arms); np.savez(W + 'start_%d.npz' % k, P=S0, F=F, him=B, himF=_B['F']); S0 = out_of(S0, B, _B['F'], only=ds < .3); o = obj('coat', S0, F); o.shape_key_add(name='as put on'); q = o.shape_key_add(name='as cut'); q.data.foreach_set('co', bl(V).ravel())
    # what holds it: the sash; the collar round the neck and down the front
    pin = np.zeros(len(V)); yb = y + G.droop(V[:, 0], V[:, 2]); pin[body & (np.abs(yb - G.BELT) < .026)] = 1.0; nf, nr = G.NF * k, G.NR * k
    for i in range(nf + 1):
        for q_ in 'fb':
            for j in range(0, k + 1):
                v = ix[(q_, i, nr - j)]
                if abs(V[v, 0]) < G.VT + .004: pin[v] = max(pin[v], 1.0 if q_ == 'f' or j == 0 else .7)
    low = body & (y < .97); pin[low] = np.maximum(pin[low], .05)
    fr = np.zeros(len(V), bool); fr[np.unique(F[part == 0])] = True; c = np.abs(V[:, 0]); e = np.interp(y, [G.VB[1], G.YS(G.VT)], [0, G.VT]); near = fr & (c < .16) & (y > 1.05) & (V[:, 2] > -.02); pin[near] = np.maximum(pin[near], (.95 * K_ss(.075, .045, c - e) * K_ss(1.12, 1.24, y))[near])   # (the collar's band, sewn on it)
    for sx in (1, -1) if not free else ():   # (the cuffs, turned up and stiff, keep about open)
        for j in range((G.NS - 2) * k, G.NS * k + 1): pin[[ix[('s', sx, i, j)] for i in range(g['ring'])]] = .16
    p = o.vertex_groups.new(name='pin')
    for w in np.unique(np.round(pin[pin > .01], 2)): p.add(np.flatnonzero(np.abs(np.round(pin, 2) - w) < 1e-3).tolist(), float(w), 'REPLACE')
    # the form inside: the cut itself a centimetre in, but for what hangs free (the sleeves) and what the arms move (by the armholes)
    n = R.normals(V, T); d = .010 * np.clip((1.55 - y) / .1, .3, 1); form = V - n * d[:, None]; f1 = F[(part < 2) & (ds[F].min(1) > .055 + .035 * K_ss(1.30, 1.42, y[F].mean(1)))]; u, inv = np.unique(f1, return_inverse=True)
    hm = obj('him', B, _B['F']); fm = obj('form', yields(form[u], arms) if free else form[u], inv.reshape(f1.shape))
    for c in (fm, hm): c.modifiers.new('c', 'COLLISION'); c.collision.thickness_outer = .002; c.collision.thickness_inner = .03; c.collision.cloth_friction = 4; c.collision.damping = .2
    m_ = o.modifiers.new('k', 'CLOTH'); c = m_.settings; c.rest_shape_key = q; c.quality = quality; c.mass = mass; c.air_damping = damp; c.tension_stiffness = tens; c.compression_stiffness = tens; c.shear_stiffness = 6; c.bending_stiffness = bend; c.tension_damping = 10; c.compression_damping = 10; c.shear_damping = 5; c.bending_damping = 2; c.vertex_group_mass = 'pin'; c.pin_stiffness = 1.0
    q = o.vertex_groups.new(name='loose'); lw = np.round(np.clip((y - 1.0) / .06, 0, 1) * body + ~body, 1)
    for w in np.unique(lw[lw > 0]): q.add(np.flatnonzero(lw == w).tolist(), float(w), 'REPLACE')
    c.vertex_group_shrink = 'loose'; c.shrink_min = 0.0; c.shrink_max = -slack; e = m_.collision_settings; e.collision_quality = 3; e.distance_min = .003; e.use_self_collision = selfc; e.self_distance_min = .003; e.self_friction = 3; m_.point_cache.frame_start = 1; m_.point_cache.frame_end = frames
    for f in range(1, frames + 1): s.frame_set(f)
    return g, co(o), B
if __name__ == '__main__':
    t = time.time(); k = int(sys.argv[1]) if len(sys.argv) > 1 else 3; a = int(sys.argv[2]) if len(sys.argv) > 2 else 36; opt = dict(q.split('=') for q in sys.argv[3:]); tag = opt.pop('tag', ''); opt = {a_: (b_ if a_ == 'start' else (b_ == 'True' if b_ in ('True', 'False') else float(b_) if '.' in b_ else int(b_))) for a_, b_ in opt.items()}; g, P, B = run(k, frames=a, **opt); print('draped %.0f s' % (time.time() - t), 'moved', np.linalg.norm(P - g['V'], axis=1).mean(), np.linalg.norm(P - g['V'], axis=1).max()); np.savez(W + 'coat_%d%s.npz' % (k, tag), P=P, V0=g['V'], F=g['F'], part=g['part'], cu=g['cu'], cv=g['cv'], him=B, himF=_B['F'])
