"""지은 모양을 사진과 같은 네 방향에서 찍어요: python views.py <나갈 폴더> [front,side,top,back,low,three] [샘플 수]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from model import *

COL = {OLIVE: ('525248', .55, 0), DARK: ('3a3a35', .5, .3), ANOD: ('2b2c2e', .42, .7), CARBON: ('2a2b2c', .38, 0), BLUE: ('474b55', .5, .1), LIGHT: ('a9aaab', .5, 0), RUBBER: ('17181a', .6, 0), BRONZE: ('6b6455', .42, .7),
    STEEL: ('8c8c8c', .35, 1), GLASS: ('0b0a10', .05, 0), COPPER: ('8a4a2a', .45, .8), BLADE: ('35373a', .5, 0), WEB: ('1b1c1d', .85, 0), RED: ('8c1414', .4, 0), BOARD: ('5a3a22', .6, 0), CASE: ('26272a', .55, 0), BRASS: ('a98a4e', .35, 1)}
def lin(c): return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def stage(samples=32, w=1360, h=765):
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.device = 'CPU'; sc.render.resolution_x = w; sc.render.resolution_y = h; sc.render.threads_mode = 'AUTO'
    sc.view_settings.view_transform = 'Standard'; wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (0.016, 0.022, 0.028, 1)
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam; return cam
def lamp(at, to, size, power, up=(0, 1, 0)):
    l = bpy.data.lights.new('l', 'AREA'); l.energy = power; l.size = size; o = bpy.data.objects.new('l', l); bpy.context.scene.collection.objects.link(o); look(o, at, to, up)
def look(o, at, to, up=(0, 1, 0)):
    z = (Vector(at) - Vector(to)).normalized(); x = Vector(up).cross(z).normalized(); y = z.cross(x); o.matrix_world = frame(at, x, y, z)
def place_all(ps):
    mats = {}
    for k, (hx, r, m) in COL.items():
        q = bpy.data.materials.new('m%d' % k); q.use_nodes = True; b = q.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = tuple(lin(int(hx[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1,); b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = m; mats[k] = q
    for p in ps:
        o = p['obj']; o.data.materials.clear(); o.data.materials.append(mats[p['mat']])
        if o.get('weighted'): m = o.modifiers.new('wn', 'WEIGHTED_NORMAL'); m.keep_sharp = True; m.weight = 60
        for i, (mx, b) in enumerate(p['places']):
            q = o if i == 0 else o.copy()
            if i: bpy.context.scene.collection.objects.link(q)
            q.matrix_world = mx
VIEW = dict(front=((0, 0.002, 1.786), (0, 0.002, 0), (0, 1, 0), 52.1), back=((0, 0.002, -1.786), (0, 0.002, 0), (0, 1, 0), 52.1), side=((3.465, 0.0, 0.007), (0, 0.0, 0.007), (0, 1, 0), 128.3), top=((0, 3.0, 0), (0, 0, 0), (0, 0, 1), 68.0),
    low=((0.75, -0.62, 1.25), (0, -0.02, 0.02), (0, 1, 0), 60), three=((0.95, 0.42, 1.25), (0, 0.0, 0.02), (0, 1, 0), 62), ball=((0.10, -0.24, 0.74), (0, -0.128, 0.17), (0, 1, 0), 105), under=((0.45, -0.95, -0.25), (0, -0.03, -0.02), (0, 1, 0), 58), arm=((0.75, 0.22, 0.75), (0.31, 0.0, 0.24), (0, 1, 0), 110), nose=((0.32, 0.20, 0.72), (0, 0.08, 0.17), (0, 1, 0), 100), legs=((0.55, -0.02, 0.65), (0.12, -0.11, 0.04), (0, 1, 0), 80))
if __name__ == '__main__':
    out = sys.argv[1]; which = (sys.argv[2] if len(sys.argv) > 2 else 'front,side,top,back').split(','); n = int(sys.argv[3]) if len(sys.argv) > 3 else 24
    ps = build(); cam = stage(n); place_all(ps)
    lamp((0.6, 2.4, 1.0), (0, 0, 0), 2.2, 60); lamp((-2.6, 0.9, 0.6), (0, 0, 0), 1.6, 34); lamp((2.6, 0.7, -0.8), (0, 0, 0), 1.6, 34); lamp((0, 0.5, 3.4), (0, 0, 0), 1.8, 26); lamp((0, 0.7, -3.4), (0, 0, 0), 1.8, 26); lamp((0, -2.4, 0.5), (0, 0, 0), 2.4, 16, (0, 0, 1))
    for v in which:
        at, to, up, f = VIEW[v]; look(cam, at, to, up); cam.data.lens = f; bpy.context.scene.render.filepath = os.path.join(out, 'm_' + v + '.png'); bpy.ops.render.render(write_still=True); print(v)
