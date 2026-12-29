"""To look at her while she is made (Blender's Cycles as a module, no part of the game): shots of named meshes with their pictures
   under a soft daylight. scene([{V, F, U, col | tex, rough, alpha, ...}], cameras, out)"""
import bpy, numpy as np, os, sys, time
def clear(): bpy.ops.wm.read_factory_settings(use_empty=True)
def mesh(name, V, F, U=None, mat=None, smooth=True):
    """y up to Blender's z up"""
    me = bpy.data.meshes.new(name); V = np.asarray(V, float); q = np.c_[V[:, 0], -V[:, 2], V[:, 1]]; F = np.asarray(F)
    deg = F[:, 3] == F[:, 2] if F.shape[1] == 4 else np.zeros(len(F), bool); fs = [tuple(f[:3]) if d else tuple(f) for f, d in zip(F.tolist(), deg)]; me.from_pydata(q.tolist(), [], fs); me.update()
    if U is not None:
        lay = me.uv_layers.new(name='uv'); U = np.asarray(U, float); o = np.concatenate([(u[:3] if d else u) for u, d in zip(U, deg)]) if deg.any() else U.reshape(-1, 2); lay.data.foreach_set('uv', o.astype(np.float32).ravel())
    if smooth: me.polygons.foreach_set('use_smooth', np.ones(len(me.polygons), bool))
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    if mat: me.materials.append(mat)
    return ob
def material(name, col=(.8, .8, .8), tex=None, rough=.5, sss=0., alpha=None, bump=None, bump_k=.3, metal=0., spec=.5, glass=False):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal; b.inputs['Specular IOR Level'].default_value = spec
    if sss: b.inputs['Subsurface Weight'].default_value = sss; b.inputs['Subsurface Radius'].default_value = (1.0, .35, .2); b.inputs['Subsurface Scale'].default_value = .006
    if glass: b.inputs['Transmission Weight'].default_value = 1.0; b.inputs['Roughness'].default_value = .02
    def img(p, nc=False):
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(p, check_existing=True); t.image.colorspace_settings.name = 'Non-Color' if nc else 'sRGB'; return t
    if tex: t = img(tex); nt.links.new(t.outputs['Color'], b.inputs['Base Color'])
    if alpha: t = img(alpha); nt.links.new(t.outputs['Alpha'], b.inputs['Alpha']); nt.links.new(t.outputs['Color'], b.inputs['Base Color'])
    if bump: t = img(bump, True); n = nt.nodes.new('ShaderNodeBump'); n.inputs['Strength'].default_value = bump_k; n.inputs['Distance'].default_value = .001; nt.links.new(t.outputs['Color'], n.inputs['Height']); nt.links.new(n.outputs['Normal'], b.inputs['Normal'])
    return m
def lights(env=.55, key=90., at=(-1.2, 1.6, 2.4), size=1.2, about=(0, 1.5, 0)):
    from mathutils import Vector
    w = bpy.data.worlds.new('w'); bpy.context.scene.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .70, .85, 1); w.node_tree.nodes['Background'].inputs[1].default_value = env
    for p, e, s, c in ((at, key, size, (1, .95, .88)), ((1.8, 1.9, -1.4), key * .6, .8, (.8, .88, 1))):
        l = bpy.data.lights.new('l', 'AREA'); l.energy = e; l.size = s; l.color = c; o = bpy.data.objects.new('l', l); o.location = (p[0], -p[2], p[1]); d = Vector((about[0], -about[2], about[1])) - o.location; o.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); bpy.context.scene.collection.objects.link(o)
def shoot(out, eye, at, fov=30., size=(900, 1100), spp=48, up=None):
    from mathutils import Vector
    sc = bpy.context.scene; c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); sc.collection.objects.link(o); o.location = (eye[0], -eye[2], eye[1]); d = Vector((at[0], -at[2], at[1])) - o.location; o.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); c.sensor_fit = 'VERTICAL'; c.angle = np.radians(fov); c.clip_start = .001; sc.camera = o
    sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = spp; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 6; sc.cycles.transparent_max_bounces = 24; sc.render.resolution_x, sc.render.resolution_y = size; sc.render.resolution_percentage = 100; sc.view_settings.view_transform = 'Standard'; sc.render.image_settings.file_format = 'JPEG' if out.endswith('.jpg') else 'PNG'; sc.render.filepath = out; t = time.time(); so = os.dup(1); nul = os.open(os.devnull, os.O_WRONLY); os.dup2(nul, 1)
    try: bpy.ops.render.render(write_still=True)
    finally: os.dup2(so, 1); os.close(so); os.close(nul)
    print(out, '%.0f s' % (time.time() - t), flush=True)
