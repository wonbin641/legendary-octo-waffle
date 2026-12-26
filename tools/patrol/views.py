"""모델을 Cycles로 그려 사진과 견줘요: views.py <작업 폴더> <그림.png> <front|side|back|x,y,z 방향> X0 Y0 X1 Y1 <배율> [only=부품,부품] [no=...] [n=표본 수] [painted=1: 가볍게 줄여 그림을 입힌 것]"""
import sys, os, math, numpy as np, bpy
import parts
from parts import *
work, out, view = sys.argv[1:4]; X0, Y0, X1, Y1, K = [float(v) for v in sys.argv[4:9]]; opt = dict(a.split('=', 1) for a in sys.argv[9:])
import model
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; cy = sc.cycles; cy.device = 'CPU'; cy.samples = int(opt.get('n', 40)); cy.use_adaptive_sampling = True; cy.use_denoising = True; cy.max_bounces = 6; cy.caustics_reflective = False; cy.caustics_refractive = False; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4
sc.view_settings.view_transform = 'AgX' if 'agx' in opt else 'Standard'; sc.render.resolution_x = int((X1 - X0) * K); sc.render.resolution_y = int((Y1 - Y0) * K); sc.render.resolution_percentage = 100
LOOK = {WHITE: ((0.70, 0.725, 0.74), 0.0, 0.24, 0.25), METAL: ((0.155, 0.142, 0.13), 1.0, 0.30, 0), DARK: ((0.03, 0.03, 0.032), 0.4, 0.5, 0), STEEL: ((0.50, 0.485, 0.46), 1.0, 0.24, 0), RUBBER: ((0.022, 0.022, 0.024), 0.0, 0.55, 0), GLOW: ((0.5, 0.75, 0.9), 0.0, 0.2, 0), BRIGHT: ((0.7, 0.7, 0.7), 1.0, 0.15, 0)}
def material(m):
    M = bpy.data.materials.new(str(m)); M.use_nodes = True; b = M.node_tree.nodes['Principled BSDF']; c, me, ro, coat = LOOK[m]; b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Metallic'].default_value = me; b.inputs['Roughness'].default_value = ro
    if coat: b.inputs['Coat Weight'].default_value = coat; b.inputs['Coat Roughness'].default_value = 0.12
    if m == GLOW: b.inputs['Emission Color'].default_value = (0.35, 0.72, 1.0, 1); b.inputs['Emission Strength'].default_value = 1.1
    return M
mats = {m: material(m) for m in LOOK}
def add(name, V, T, N, m, U=None):
    me = bpy.data.meshes.new(name); me.vertices.add(len(V)); me.vertices.foreach_set('co', V.astype(np.float32).ravel()); me.loops.add(len(T) * 3); me.loops.foreach_set('vertex_index', T.astype(np.int32).ravel()); me.polygons.add(len(T)); me.polygons.foreach_set('loop_start', np.arange(0, len(T) * 3, 3, dtype=np.int32)); me.update(calc_edges=True); me.polygons.foreach_set('use_smooth', np.ones(len(T), bool)); me.normals_split_custom_set_from_vertices(N.astype(np.float32)); me.materials.append(mats[m] if U is None else M)
    if U is not None: l = me.uv_layers.new(name='uv'); l.data.foreach_set('uv', np.stack([U[:, 0], 1 - U[:, 1]], 1)[T.ravel()].astype(np.float32).ravel())
    o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
if 'painted' in opt:   # the light model in its paint
    import cv2
    a = cv2.imread(os.path.join(work, 'patrol_nrm.png'))[..., ::-1].astype(np.float32); t = (a[..., :2] - 128) / 127; sl = np.sign(t) * t * t * 1.5; n = np.dstack([sl[..., 0], -sl[..., 1], np.ones(sl.shape[:2])]); n /= np.linalg.norm(n, axis=2)[..., None]; cv2.imwrite(os.path.join(work, '_n.png'), np.clip(n * 127.5 + 127.5 + 0.5, 0, 255).astype(np.uint8)[..., ::-1]); cv2.imwrite(os.path.join(work, '_ao.png'), a[..., 2].astype(np.uint8))
    M = bpy.data.materials.new('paint'); M.use_nodes = True; nt = M.node_tree; b = nt.nodes['Principled BSDF']
    def pic(f, data):
        k = nt.nodes.new('ShaderNodeTexImage'); k.image = bpy.data.images.load(os.path.join(work, f)); k.image.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return k
    c, nn, mm, ao = pic('patrol_col.png', 0), pic('_n.png', 1), pic('patrol_mat.png', 1), pic('_ao.png', 1); mu = nt.nodes.new('ShaderNodeMix'); mu.data_type = 'RGBA'; mu.blend_type = 'MULTIPLY'; mu.inputs[0].default_value = float(opt.get('ao', 0.55)); nt.links.new(c.outputs[0], mu.inputs[6]); nt.links.new(ao.outputs[0], mu.inputs[7]); nt.links.new(mu.outputs[2], b.inputs['Base Color'])
    sp = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(mm.outputs[0], sp.inputs[0]); nt.links.new(sp.outputs[0], b.inputs['Roughness']); nt.links.new(sp.outputs[1], b.inputs['Metallic']); g = nt.nodes.new('ShaderNodeMath'); g.operation = 'MULTIPLY'; g.inputs[1].default_value = 0.9; nt.links.new(sp.outputs[2], g.inputs[0]); nt.links.new(g.outputs[0], b.inputs['Emission Strength']); b.inputs['Emission Color'].default_value = (0.35, 0.72, 1.0, 1); nm = nt.nodes.new('ShaderNodeNormalMap'); nm.uv_map = 'uv'; nt.links.new(nn.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], b.inputs['Normal'])
only = opt.get('only', '').split(',') if opt.get('only') else None; no = opt.get('no', '').split(',') if opt.get('no') else []
flip = lambda A: np.stack([A[:, 0], -A[:, 2], A[:, 1]], 1)   # y up → z up
if 'painted' in opt: z = np.load(os.path.join(work, opt.get('from', 'atlas.npz')))
for q in (model.load() if 'painted' not in opt else [dict(name=str(n), mat=0, i=i) for i, n in enumerate(z['names'])]):
    n = q['name'] if isinstance(q, dict) else q.name
    if only and not any(n.startswith(o) for o in only) or any(n.startswith(o) for o in no): continue
    if 'painted' in opt:
        for s in (1, -1): V, N, T, U = (z[k + str(q['i'])] for k in 'VNTU'); add(n + ('' if s > 0 else ' r'), flip(V * [s, 1, 1]) * 0.001, T if s > 0 else T[:, ::-1], flip(N * [s, 1, 1]), 0, U)
        continue
    f = os.path.join(work, 'raw', n.replace(' ', '_') + '.npz')
    if not os.path.exists(f): continue
    d = np.load(f); V, N, T = d['V'], d['N'], d['T']; m = q['mat'] if isinstance(q, dict) else q.mat
    for s in (1, -1): add(n + ('' if s > 0 else ' r'), flip(V * [s, 1, 1]) * 0.001, T if s > 0 else T[:, ::-1], flip(N * [s, 1, 1]), m)
cx, cy_ = (X0 + X1) / 2, (Y0 + Y1) / 2
D = {'front': (0, 0, 1), 'side': (-1, 0, 0), 'back': (0, 0, -1), 'left': (1, 0, 0)}.get(view) or tuple(float(v) for v in view.split(',')); d = np.array(D, float); d /= np.linalg.norm(d); up = np.array((0, 1.0, 0)); r = np.cross(up, d); r /= np.linalg.norm(r); u = np.cross(d, r)
if view == 'side': r = np.array((0, 0, 1.0))
c = r * cx + u * cy_ if view != 'side' else np.array((0, cy_, cx)); cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = max(X1 - X0, Y1 - Y0) * 0.001; o = bpy.data.objects.new('c', cam); sc.collection.objects.link(o); sc.camera = o; p = c + d * 3000
from mathutils import Matrix, Vector
R = np.stack([np.cross(u, d), u, d], 1); R = np.stack([R[0], -R[2], R[1]]); P = np.array([p[0], -p[2], p[1]]) * 0.001; M = np.eye(4); M[:3, :3] = R; M[:3, 3] = P; o.matrix_world = Matrix(M.tolist()); cam.clip_end = 20
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes['Background']; bg.inputs[0].default_value = (0.045, 0.055, 0.065, 1); bg.inputs[1].default_value = 0.8
def lamp(at, size, power, col=(1, 1, 1)):   # a soft box, placed as seen from the camera: right, up, toward it
    L = bpy.data.lights.new('l', 'AREA'); L.shape = 'RECTANGLE'; L.size, L.size_y = size; L.energy = power; L.color = col; b = bpy.data.objects.new('l', L); sc.collection.objects.link(b); q = c + (R0[0] * at[0] + R0[1] * at[1] + R0[2] * at[2]) * 1000; a = c - q; a /= np.linalg.norm(a); b.location = (q[0] * 0.001, -q[2] * 0.001, q[1] * 0.001); b.rotation_mode = 'QUATERNION'; b.rotation_quaternion = Vector((a[0], -a[2], a[1])).to_track_quat('-Z', 'Y')
R0 = (np.cross(u, d), u, d); soft = 'soft' in opt
if soft: [lamp(*q) for q in (((1.05, 0.95, 2.4), (0.75, 1.0), 26), ((-0.95, 0.95, 2.4), (0.6, 0.9), 11), ((-2.0, 0.5, -0.1), (0.7, 2.2), 26, (0.88, 0.95, 1.0)), ((2.0, 0.5, -0.1), (0.7, 2.2), 22, (0.90, 0.96, 1.0)), ((0, 2.4, 0.6), (1.8, 1.0), 12), ((0, 0.2, 3.4), (3.0, 2.4), 26))]   # (as the pictures were lit)
else: lamp((0.9, 1.3, 1.9), (0.7, 1.5), 20); lamp((-1.9, 0.7, 1.1), (0.5, 2.2), 15, (0.86, 0.93, 1.0)); lamp((1.9, 0.3, 0.2), (0.4, 2.2), 13, (0.92, 0.96, 1.0)); lamp((0, 2.2, 0.3), (1.6, 0.8), 9); lamp((-0.3, -0.6, 2.4), (1.6, 0.6), 4)
sc.render.filepath = out; sc.render.image_settings.file_format = 'PNG'; bpy.ops.render.render(write_still=True)
