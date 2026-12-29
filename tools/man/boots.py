"""Her boots: her own foot and shin blown up a little and smoothed till no toe shows, cut above the ankle, on a sole with a low heel,
   laced in front. -> w/boots.pkl (as bits.pkl)"""
import bpy, numpy as np, pickle
import woman as M, bits as B, sim
TOP = .205
def one(s, x):
    V, P, G = M.stand(); F = M.read()[2][M.read()[4]['body']]; W = M.weights(); leg = W[:, [M.JI[b + s] for b in ('sh', 'ft', 'toe')]].sum(1); f = F[(leg[F].min(1) > .5) & (V[F][:, :, 1].min(1) < TOP + .05)]; u, inv = np.unique(f.ravel(), return_inverse=True); q = V[u]; f = np.asarray(inv).reshape(f.shape); so = sim._quiet()
    try:
        bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new('b'); me.from_pydata(sim.Z(q).tolist(), [], [tuple(a) for a in f.tolist()]); ob = bpy.data.objects.new('b', me); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.fill_holes(sides=0); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
        def mod(kind, **k): m = ob.modifiers.new('m', kind); [setattr(m, a, b) for a, b in k.items()]; bpy.ops.object.modifier_apply(modifier=m.name)
        mod('DISPLACE', strength=.011, mid_level=0.); mod('REMESH', mode='VOXEL', voxel_size=.0042); mod('SMOOTH', factor=.5, iterations=26); mod('DISPLACE', strength=.0036, mid_level=0.); mod('REMESH', mode='VOXEL', voxel_size=.0050); mod('SMOOTH', factor=.5, iterations=5)
        me = ob.data; v = np.zeros(len(me.vertices) * 3); me.vertices.foreach_get('co', v); v = sim.Y(v.reshape(-1, 3)); f = np.array([list(p.vertices) + [p.vertices[-1]] * (4 - len(p.vertices)) for p in me.polygons])
    finally: sim._back(so)
    keep = v[f][:, :, 1].max(1) < TOP; f = f[keep]; u, inv = np.unique(f.ravel(), return_inverse=True); v = v[u]; f = np.asarray(inv).reshape(f.shape); v[:, 1] = np.maximum(v[:, 1], M.SOLE - .004 + 0 * v[:, 1])   # (flat below)
    if (M.normals(v, f) * (v - v.mean(0))).sum() < 0: f = f[:, ::-1]
    edge = v[:, 1] > TOP - .011; v[edge, 1] = np.minimum(v[edge, 1], TOP - .004); out = [dict(name='boot' + s, V=v, F=f, kind=B.LEATHER, bone='boot' + s, W=None)]
    # the sole: the outline of what is near the ground, a welt round it; a heel under its back third
    from scipy.spatial import ConvexHull; from scipy.ndimage import gaussian_filter1d
    low = v[v[:, 1] < M.SOLE + .016]; z0, z1 = low[:, 2].min(), low[:, 2].max(); zz = np.linspace(z0, z1, 40); lo, hi = [], []
    for z in zz: k = np.abs(low[:, 2] - z) < .006; lo.append(low[k, 0].min()); hi.append(low[k, 0].max())
    lo, hi = gaussian_filter1d(lo, 1.5), gaussian_filter1d(hi, 1.5); ring = np.r_[np.c_[hi, zz], np.c_[lo, zz][::-1]]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.r_[ring, ring[:1]], axis=0), axis=1))]; a = np.linspace(0, d[-1], 72, endpoint=False); ring = np.stack([np.interp(a, d, np.r_[ring[:, c], ring[:1, c]]) for c in (0, 1)], 1); ring = np.stack([gaussian_filter1d(ring[:, c], 1.6, mode='wrap') for c in (0, 1)], 1); mid = ring.mean(0); o = ring - mid; o = o / np.linalg.norm(o, axis=1, keepdims=True)
    def slab(r, y0, y1, w): rows = [(y0, -.002), (y0 + .0008, w - .0008), (y0 + .002, w), (y1 - .002, w), (y1, w - .001), (y1, -.006)]; V = np.concatenate([np.c_[r[:, 0] + o[:, 0] * b, np.full(len(r), y), r[:, 1] + o[:, 1] * b] for y, b in rows]); n = len(r); V = np.r_[V, [[r[:, 0].mean(), y0, r[:, 1].mean()]]]; g = B.grid(len(rows), n); i = np.arange(n); c = len(V) - 1; g = np.r_[g, np.stack([np.full(n, c), (i + 1) % n, i, i], 1)]; nn = M.normals(V, g); return V, (g if nn[2 * n + 5] @ np.r_[o[5, 0], 0, o[5, 1]] > 0 else g[:, ::-1])
    hr = ring.copy(); cut = z0 + (z1 - z0) * .30; hr[:, 1] = np.minimum(hr[:, 1], cut); out.append(dict(name='sole' + s, V=(q := B.merge([slab(ring, .0085, M.SOLE + .001, .0035), slab(hr, .0, .0088, .0022)]))[0], F=q[1], kind=B.SOLE, bone='boot' + s, W=None))
    # the laces: over the instep, a small bow
    ask = v[(np.abs(v[:, 0] - P[M.JI['ft' + s]][0]) < .05)]; L = []; ys = np.linspace(.078, TOP - .018, 6); cx = P[M.JI['ft' + s]][0]
    def front(x_, y_): k = (np.abs(v[:, 0] - x_) < .006) & (np.abs(v[:, 1] - y_) < .006); return v[k][:, 2].max() if k.any() else np.nan
    pts = {(i, e): np.array([cx + e * .013, y, np.nan_to_num(front(cx + e * .013, y), nan=.08)]) for i, y in enumerate(ys) for e in (-1, 1)}
    for i in range(5):
        for e in (-1, 1): a, b = pts[(i, e)], pts[(i + 1, -e)]; m = (a + b) / 2; m[2] = max(m[2], np.nan_to_num(front(m[0], m[1]), nan=m[2])) + (.0024 if e > 0 else .0010); q = np.linspace(0, 1, 7)[:, None]; L.append(B.pipe((1 - q) ** 2 * a + 2 * q * (1 - q) * (2 * m - (a + b) / 2) + q * q * b + [0, 0, .0008], .0012, 6))
    t = np.linspace(0, 2 * np.pi, 15)[:-1]; k = (pts[(5, 1)] + pts[(5, -1)]) / 2 + [0, 0, .0045]
    for e in (-1, 1): L.append(B.pipe(k + np.stack([e * (.011 - .011 * np.cos(t)), .0045 * np.sin(t) - .004 * (1 - np.cos(t)), .0015 * np.sin(t * .5)], 1), .0010, 6, closed=True)); q = np.linspace(0, 1, 8); L.append(B.pipe(k + np.stack([e * .010 * q, -.030 * q, .002 - .004 * q], 1), .0010, 6))
    out.append(dict(name='lace' + s, V=(q := B.merge(L))[0], F=q[1], kind=B.CORK, bone='boot' + s, W=None)); return out
if __name__ == '__main__':
    o = one('.L', 1) + one('.R', -1); pickle.dump(o, open(M.W + 'boots.pkl', 'wb')); [print('  %-8s %6d' % (b['name'], len(b['V'])), b['V'].min(0).round(3), b['V'].max(0).round(3)) for b in o]
