"""Pictures to look at while making him, by Blender's Cycles (no window, no graphics card needed).
   shots([(verts, faces, colour or a function making a material, uv)], [(eye, target, lens degrees, w, h)], file)"""
import bpy, numpy as np, math, os, cv2

def _mesh(name, V, F, uv=None, col=None, smooth=True):
    m = bpy.data.meshes.new(name); F = np.asarray(F)
    V = np.asarray(V, float); B = np.c_[V[:, 0], -V[:, 2], V[:, 1]]   # (Blender's z up: ours y)
    m.from_pydata(B.tolist(), [], [[int(a) for a in dict.fromkeys(f)] for f in F.tolist()])
    if smooth: m.polygons.foreach_set('use_smooth', np.ones(len(m.polygons), bool))
    if uv is not None:   # a corner's: (faces, corners, 2)
        l = m.uv_layers.new(name='uv'); u = np.concatenate([np.asarray(uv[i])[[list(f).index(a) for a in dict.fromkeys(f)]] for i, f in enumerate(F.tolist())]); l.data.foreach_set('uv', u.astype(np.float32).ravel())
    if col is not None:
        a = m.color_attributes.new('col', 'FLOAT_COLOR', 'POINT'); c = np.ones((len(V), 4), np.float32); c[:, :3] = col; a.data.foreach_set('color', c.ravel())
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); return o

def clay(c=(.62, .6, .57), rough=.6, vcol=False, tex=None, nrm=None, alpha=False, metal=0.0, bump=1.0):
    m = bpy.data.materials.new('clay'); m.use_nodes = True; n = m.node_tree; b = n.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    if vcol: a = n.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'col'; n.links.new(a.outputs['Color'], b.inputs['Base Color'])
    if tex is not None:
        t = n.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(tex) if isinstance(tex, str) else tex; n.links.new(t.outputs['Color'], b.inputs['Base Color'])
        if alpha: n.links.new(t.outputs['Alpha'], b.inputs['Alpha'])
    if nrm is not None:
        t = n.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(nrm); t.image.colorspace_settings.name = 'Non-Color'; q = n.nodes.new('ShaderNodeNormalMap'); q.inputs['Strength'].default_value = bump
        n.links.new(t.outputs['Color'], q.inputs['Color']); n.links.new(q.outputs['Normal'], b.inputs['Normal'])
    return m

def start(samples=24, world=.55, key=3.2, fill=.9, sun=(-.5, 1.0, .85)):
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.device = 'CPU'; s.cycles.samples = samples; s.cycles.use_denoising = True; s.cycles.denoiser = 'OPENIMAGEDENOISE'
    s.cycles.max_bounces = 4; s.render.threads_mode = 'AUTO'; s.view_settings.view_transform = 'Standard'; w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .52, .56, 1); w.node_tree.nodes['Background'].inputs[1].default_value = world
    def light(d, e, a):
        l = bpy.data.lights.new('l', 'SUN'); l.energy = e; l.angle = math.radians(a); o = bpy.data.objects.new('l', l); s.collection.objects.link(o); import mathutils
        o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = mathutils.Vector((d[0], -d[2], d[1])).to_track_quat('Z', 'Y')
    light(sun, key, 12); light((.9, .35, .5), fill, 40)

def put(V, F, mat, uv=None, col=None, smooth=True, name='o'):
    o = _mesh(name, V, F, uv, col, smooth); o.data.materials.append(mat); return o

def shot(eye, tgt, fov, w, h, file=None, ortho=None):
    s = bpy.context.scene; c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); s.collection.objects.link(o); import mathutils
    if ortho: c.type = 'ORTHO'; c.ortho_scale = ortho
    else: c.sensor_fit = 'VERTICAL'; c.angle = math.radians(fov)
    e = mathutils.Vector((eye[0], -eye[2], eye[1])); t = mathutils.Vector((tgt[0], -tgt[2], tgt[1])); o.location = e; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (e - t).to_track_quat('Z', 'Y')
    s.camera = o; s.render.resolution_x = w; s.render.resolution_y = h; s.render.resolution_percentage = 100; p = '/tmp/_v%d.png' % os.getpid(); s.render.filepath = p; s.render.image_settings.file_format = 'PNG'
    bpy.ops.render.render(write_still=True); im = cv2.imread(p); os.remove(p)
    if file: cv2.imwrite(file, im)
    return im
