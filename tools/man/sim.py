"""Cloth let fall over her (Blender's own solver, as a module): drape() takes a cloth, what holds it and what it lies on, each as it
   moves from one shape to the next, and gives the cloth's points at the end."""
import bpy, numpy as np, os, time, tempfile
Z = lambda V: np.c_[V[:, 0], -V[:, 2], V[:, 1]]      # (y up to Blender's z up, and back)
Y = lambda V: np.c_[V[:, 0], V[:, 2], -V[:, 1]]
def _quiet():
    so = os.dup(1); nul = os.open(os.devnull, os.O_WRONLY); os.dup2(nul, 1); os.close(nul); return so
def _back(so): os.dup2(so, 1); os.close(so)
def _obj(name, keys, F, frames):
    """a mesh that goes through its shapes `keys` at `frames`"""
    F = np.asarray(F); me = bpy.data.meshes.new(name); deg = F[:, 3] == F[:, 2] if F.shape[1] == 4 else np.zeros(len(F), bool); me.from_pydata(Z(keys[0]).tolist(), [], [tuple(f[:3]) if d else tuple(f) for f, d in zip(F.tolist(), deg)]); me.update(); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    if len(keys) > 1:
        for i, k in enumerate(keys): s = ob.shape_key_add(name='k%d' % i, from_mix=False); s.data.foreach_set('co', Z(k).astype(np.float32).ravel())
        sk = me.shape_keys; sk.use_relative = False
        for b in sk.key_blocks: b.interpolation = 'KEY_LINEAR'
        for b, f in zip(sk.key_blocks, frames): sk.eval_time = b.frame; sk.keyframe_insert('eval_time', frame=f)
        for fc in sk.animation_data.action.layers[0].strips[0].channelbag(sk.animation_data.action.slots[0]).fcurves if hasattr(sk.animation_data.action, 'layers') else sk.animation_data.action.fcurves:
            for p in fc.keyframe_points: p.interpolation = 'LINEAR'
    return ob
def drape(V, F, pin, under, frames=80, at=None, mass=.15, stiff=40., bend=.8, shear=8., damp=5., air=1., quality=10, gap=.003, self_gap=.0025, own=True, wind=None, shrink=0., rest=None, sew=None, keep=None, settle=0., fric=8., grav=1.):
    """V: the cloth's points, or its shapes one after another (the held points follow them); pin: how much each is held (0..1);
       under: [(shapes, faces, thickness)]; at: the frames of the shapes; wind: (way, how strong, how ragged): so many times
       their own weight, the whole of it swelling and slackening, a third of it torn up in gusts; keep: frames to give back as well"""
    t0 = time.time(); keys = [V] if isinstance(V, np.ndarray) else V; at = at or [1 + round(i * frames * .5 / max(len(keys) - 1, 1)) for i in range(len(keys))]; bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.frame_start = 1; sc.frame_end = frames; sc.render.fps = 24; sc.gravity = (0, 0, -9.81 * grav)
    for i, (k, f, th) in enumerate(under):
        k = [k] if isinstance(k, np.ndarray) else k; o = _obj('u%d' % i, k, f, at); o.modifiers.new('c', 'COLLISION'); o.collision.thickness_outer = th; o.collision.thickness_inner = .02; o.collision.cloth_friction = fric; o.collision.damping = .2
    ob = _obj('cloth', keys, F, at); g = ob.vertex_groups.new(name='pin')
    for w in np.unique(np.round(pin, 2)):
        if w > 0: g.add(np.flatnonzero(np.round(pin, 2) == w).tolist(), float(w), 'REPLACE')
    if rest is not None: ob.shape_key_add(name='rest', from_mix=False) if not ob.data.shape_keys else None
    m = ob.modifiers.new('cloth', 'CLOTH'); s = m.settings; s.quality = quality; s.mass = mass; s.air_damping = air; s.tension_stiffness = stiff; s.compression_stiffness = stiff; s.shear_stiffness = shear; s.bending_model = 'ANGULAR'; s.bending_stiffness = bend; s.tension_damping = damp; s.compression_damping = damp; s.shear_damping = damp; s.bending_damping = .5; s.vertex_group_mass = 'pin'; s.shrink_min = shrink; s.shrink_max = shrink; s.pin_stiffness = 1.
    c = m.collision_settings; c.use_collision = True; c.collision_quality = 3; c.distance_min = gap; c.use_self_collision = own; c.self_distance_min = self_gap; c.self_friction = 5.; m.point_cache.frame_start = 1; m.point_cache.frame_end = frames
    if wind:
        bpy.ops.object.effector_add(type='WIND', location=(0, 0, 1)); w = bpy.context.object; d = np.asarray(wind[0], float); from mathutils import Vector; w.rotation_euler = Vector((d[0], -d[2], d[1])).to_track_quat('Z', 'Y').to_euler(); w.field.noise = wind[2]; w.field.seed = 3; T = V if isinstance(V, np.ndarray) else V[0]; f_ = np.asarray(F); area = .5 * np.linalg.norm(np.cross(T[f_[:, 2]] - T[f_[:, 0]], T[f_[:, -1]] - T[f_[:, 1]]), axis=1).sum(); w.field.strength = .33 * wind[1] * 9.81 * mass * len(T) / (.02 * area); d = d / np.linalg.norm(d)   # (the solver counts a fiftieth of the field's strength for each square metre)
    out = {}; dg = bpy.context.evaluated_depsgraph_get()
    for f in range(1, frames + 1):
        if wind: k = .67 * wind[1] * min(f / 14., 1) * (1 + .22 * np.sin(f * .55) + .13 * np.sin(f * 1.3 + 1)); sc.gravity = (9.81 * k * d[0], -9.81 * k * d[2], 9.81 * (k * d[1] - grav))
        sc.frame_set(f)
        if f == frames or (keep and f in keep):
            e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = e.to_mesh(); q = np.zeros(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', q); out[f] = Y(q.reshape(-1, 3).astype(float)); e.to_mesh_clear()
    v = out[frames]; print('   draped %d points, %d frames, %.0f s; moved at most %.3f m, reaches %s .. %s' % (len(v), frames, time.time() - t0, np.linalg.norm(v - keys[-1], axis=1).max(), v.min(0).round(3), v.max(0).round(3)), flush=True); return (v, out) if keep else v
