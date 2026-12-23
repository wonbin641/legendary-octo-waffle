"""The hanten let fall on him (Blender's cloth): a little more cloth than the shape it is cut to, the collar and the belt
   holding it, a form inside keeping it off him as the pictures have it; what is left are its folds. -> w/hanten.npz"""
import bpy, numpy as np, sys, time
import garment as G, fit, human as H, rast_e as R
from place import W, O
def obj(name, V, F):
    m = bpy.data.meshes.new(name); m.from_pydata(np.c_[V[:, 0], -V[:, 2], V[:, 1]].tolist(), [], [[int(a) for a in dict.fromkeys(f)] for f in F.tolist()]); m.update(); o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); return o
def co(o):
    d = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(d); m = e.to_mesh(); a = np.empty(len(m.vertices) * 3, np.float32); m.vertices.foreach_get('co', a); e.to_mesh_clear(); a = a.reshape(-1, 3); return np.c_[a[:, 0], a[:, 2], -a[:, 1]]
def run(V, F, pin, inside, frames=36, slack=.03, loose=None, mass=.35, bend=2.5, quality=7, dist=.0035, selfc=False, tens=25., grav=1.0):
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.frame_start = 1; s.frame_end = frames; s.gravity = (0, 0, -9.81 * grav); o = obj('cloth', V, F)
    for i, (v, f) in enumerate(inside):
        c = obj('in%d' % i, v, f); c.modifiers.new('c', 'COLLISION'); c.collision.thickness_outer = .002; c.collision.thickness_inner = .02; c.collision.cloth_friction = 5; c.collision.damping = .3
    g = o.vertex_groups.new(name='pin')
    for w in np.unique(np.round(pin[pin > .01], 2)): g.add(np.flatnonzero(np.abs(np.round(pin, 2) - w) < 1e-3).tolist(), float(w), 'REPLACE')
    m = o.modifiers.new('k', 'CLOTH'); c = m.settings; c.quality = quality; c.mass = mass; c.air_damping = 2.0; c.tension_stiffness = tens; c.compression_stiffness = tens; c.shear_stiffness = 6; c.bending_stiffness = bend; c.tension_damping = 10; c.compression_damping = 10; c.shear_damping = 5; c.bending_damping = 2
    c.vertex_group_mass = 'pin'; c.pin_stiffness = 1.0; q = o.vertex_groups.new(name='loose'); lw = np.round(np.ones(len(V)) if loose is None else loose, 1)
    for w in np.unique(lw[lw > 0]): q.add(np.flatnonzero(lw == w).tolist(), float(w), 'REPLACE')
    c.vertex_group_shrink = 'loose'; c.shrink_min = 0.0; c.shrink_max = -slack; k = m.collision_settings; k.collision_quality = 3; k.distance_min = dist; k.use_self_collision = selfc; k.self_distance_min = .003
    m.point_cache.frame_start = 1; m.point_cache.frame_end = frames
    for f in range(1, frames + 1): s.frame_set(f)
    return co(o)
def inner(g, off):
    """the sheet itself, drawn in by off (m; one for each point): what holds the cloth out"""
    V, T = g['V'], R.tri(g['F']); n = R.normals(V, T); return V - n * np.asarray(off).reshape(-1, 1)
CUFF = .25
def build(k=4, **kw):
    g = G.grid(k, True); V, F, part = g['V'], g['F'], g['part']; ix = g['idx']; pin = np.zeros(len(V)); y = V[:, 1]
    body = np.unique(F[part < 2]); sl = np.unique(F[part >= 2]); on_ = np.zeros(len(V), bool); on_[body] = True
    yb = y + G.droop(V[:, 0], V[:, 2]); pin[on_ & (np.abs(yb - G.BELT) < .0245) & (V[:, 2] > -9)] = 1.0
    nf, nr = G.NF * k, G.NR * k
    for i in range(nf + 1):
        for s in 'fb':
            v = ix[(s, i, nr)]
            if abs(V[v, 0]) < G.VT + .004: pin[v] = 1.0
            for j in range(1, k + 1):
                v = ix[(s, i, nr - j)]
                if abs(V[v, 0]) < G.VT - .002: pin[v] = max(pin[v], 1.0 if s == 'f' else .6)
    e = G.NS * k   # (the cuffs, turned up and stiff, keep about where they are)
    for sx in (1, -1):
        for i in range(g['ring']):
            for j in range(e - 2 * k, e + 1): pin[ix[('s', sx, i, j)]] = CUFF
    # (by the armholes, where the sheet turns sharply, it is held near its cut and has no cloth to spare: it would only crumple there)
    from scipy.spatial import cKDTree
    seam = np.array([ix[('s', sx, i, 0)] for sx in (1, -1) for i in range(g['ring'])]); ds = cKDTree(V[seam]).query(V)[0]; hold = np.clip(1 - ds / .07, 0, 1); pin = np.maximum(pin, .8 * hold ** 1.5)
    # the form inside: the sheet itself 11 mm in (less at the shoulders' ridge), without what hangs free: the sleeves past
    # the shoulder and under the arm
    g1 = g; f1, pt, cu, cv = g1['F'], g1['part'], g1['cu'].mean(1), g1['cv'].mean(1); rn = g1['ring'] / 2; over = np.abs((cu / rn + .5) % 1 - .5) < .235; f1 = f1[((pt < 2) | (over & (cv < G.NS * .42))) & (ds[f1].min(1) > .03)]
    d = .011 * np.clip((1.56 - g1['V'][:, 1]) / .1, .35, 1); form = inner(g1, d); u, inv = np.unique(f1, return_inverse=True); form, f1 = form[u], inv.reshape(f1.shape)
    B, _, bn, X = fit.body(bind=True); hf = H.read()[2][H.group('body')]; hy = B[hf].mean(1); on = np.array([b.startswith(('upperarm', 'lowerarm', 'shoulder01', 'clavicle')) for b in bn]); arm = (X[:, on].sum(1)[hf].mean(1) > .45) & (np.abs(hy[:, 0]) > .07); u, inv = np.unique(hf[arm], return_inverse=True); limb = B[u].copy()
    # (the arm thinner than it is, and the shoulder a little lower: it is only there to be hung on)
    for sx in (1, -1):
        m = limb[:, 0] * sx > 0; f = np.array([sx, 1, 1]); a, b, c = fit.SHO * f, fit.ELB_B * f, fit.WRI_B * f; p = limb[m]
        def near(p, a, b): t = np.clip(((p - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)[:, None]; return a + (b - a) * t
        q1, q2 = near(p, a, b), near(p, b, c); d1, d2 = np.linalg.norm(p - q1, axis=1), np.linalg.norm(p - q2, axis=1); q = np.where((d1 < d2)[:, None], q1, q2); limb[m] = q + (p - q) * .78
    t = np.clip((limb[:, 1] - 1.3) / .12, 0, 1); limb[:, 1] -= .016 * t; limb[:, 0] -= .014 * t * np.sign(limb[:, 0])
    loose = np.clip((V[:, 1] - 1.0) / .06, 0, 1); loose[~(y > 1.0) & on_] = 0; loose *= np.clip((ds - .02) / .06, 0, 1); P = run(V, F, pin, [(form, f1), (limb, inv.reshape(-1, 4))], loose=loose, **kw); return g, P
if __name__ == '__main__':
    t = time.time(); k = int(sys.argv[1]) if len(sys.argv) > 1 else 3; g, P = build(k, frames=int(sys.argv[2]) if len(sys.argv) > 2 else 30); print('draped', time.time() - t, 'moved', np.linalg.norm(P - g['V'], axis=1).mean(), np.linalg.norm(P - g['V'], axis=1).max()); np.savez(W + 'hanten_%d.npz' % k, P=P, V0=g['V'], F=g['F'], part=g['part'], cu=g['cu'], cv=g['cv'])
