"""모델을 여러 방향에서 찍어 보는 도구(Cycles). 만드는 중에 모양을 사진과 견줄 때 씁니다.

쓰는 법: python views.py 나올곳.png 부분들(carriage,turret,gun,sight,radar) 카메라들(이름,이름) [크기]
"""
import math
import os
import sys
import time
import numpy as np
import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

# 이름: (눈, 보는 곳, 초점 거리 mm(가로 36mm 기준))
CAMS = {
    'p1': ((2.7, 3.0, 3.0), (0.25, 0.62, 0.05), 40),          # 주인의 첫 사진처럼 왼쪽 앞 위
    'left': ((5.6, 1.5, 0.6), (0.1, 0.60, 0.5), 40),
    'right': ((-5.6, 1.5, 0.6), (-0.1, 0.60, 0.5), 40),
    'front': ((0.7, 1.55, 6.0), (0.0, 0.62, 0.0), 42),
    'rear': ((0.3, 1.55, -5.0), (0.0, 0.62, 0.0), 40),
    'rearleft': ((3.6, 1.9, -3.4), (0.1, 0.62, -0.1), 38),
    'rearright': ((-3.4, 1.8, -3.6), (-0.1, 0.62, -0.1), 38),
    'top': ((0.02, 6.6, 0.6), (0.0, 0.3, 0.6), 38),
    'nose': ((1.3, 1.3, 4.1), (0.05, 0.25, 2.5), 40),
    'pump': ((0.9, 1.4, 2.9), (0.15, 0.32, 1.7), 40),
    'wheel': ((2.9, 0.9, 0.9), (0.9, 0.32, 0.1), 42),
    'legs': ((2.6, 1.3, -2.2), (1.0, 0.25, -0.75), 38),
    'back': ((0.35, 0.75, -2.1), (0.0, 0.32, -0.5), 34),
    'ammo': ((2.0, 1.5, -1.2), (0.55, 1.0, -0.4), 38),
    'ammof': ((1.5, 1.55, 1.5), (0.45, 1.05, 0.0), 36),
    'pit': ((0.25, 2.2, -1.45), (0.0, 0.85, 0.0), 36),
    'gunf': ((0.9, 1.45, 2.6), (0.0, 1.05, 0.7), 38),
    'gunr': ((-1.6, 1.5, 1.5), (-0.1, 1.05, 0.5), 38),
    'sight': ((0.45, 1.75, -1.0), (0.0, 1.42, 0.0), 44),
    'sightf': ((0.75, 1.75, 1.1), (0.0, 1.35, 0.1), 42),
    'radar': ((-1.9, 1.5, -1.0), (-0.5, 1.25, 0.05), 40),
    'radarf': ((-1.6, 1.6, 1.6), (-0.5, 1.25, 0.15), 40),
    'elec': ((-1.7, 1.45, -1.7), (-0.45, 0.95, -0.5), 40),
}
COL = {
    'paint': ((0.030, 0.032, 0.026), 0.42, 0.0), 'cast': ((0.032, 0.034, 0.028), 0.55, 0.0), 'weld': ((0.030, 0.032, 0.026), 0.5, 0.0), 'wheel': ((0.030, 0.031, 0.028), 0.5, 0.0),
    'tyre': ((0.022, 0.022, 0.022), 0.85, 0.0), 'rubber': ((0.014, 0.014, 0.014), 0.6, 0.0), 'steel': ((0.33, 0.32, 0.30), 0.38, 1.0), 'gun': ((0.055, 0.056, 0.060), 0.36, 0.7),
    'chrome': ((0.62, 0.62, 0.62), 0.16, 1.0), 'glass': ((0.02, 0.03, 0.04), 0.05, 0.0), 'lens_red': ((0.35, 0.02, 0.015), 0.15, 0.0), 'lens': ((0.05, 0.07, 0.12), 0.04, 0.0), 'black': ((0.012, 0.012, 0.013), 0.4, 0.0),
    'brass': ((0.42, 0.30, 0.12), 0.32, 1.0), 'tip': ((0.42, 0.33, 0.20), 0.4, 0.3), 'tipband': ((0.50, 0.12, 0.04), 0.5, 0.0), 'link': ((0.06, 0.06, 0.06), 0.45, 0.8), 'plank': ((0.30, 0.24, 0.16), 0.7, 0.0),
    'rust': ((0.16, 0.09, 0.055), 0.75, 0.3), 'red': ((0.40, 0.03, 0.02), 0.4, 0.0), 'orange': ((0.55, 0.13, 0.03), 0.6, 0.0), 'white': ((0.62, 0.62, 0.58), 0.6, 0.0), 'canvas': ((0.055, 0.060, 0.038), 0.9, 0.0),
    'plate_red': ((0.16, 0.035, 0.03), 0.4, 0.0), 'plate_light': ((0.42, 0.42, 0.38), 0.45, 0.3), 'screen': ((0.02, 0.05, 0.03), 0.1, 0.0), 'strap': ((0.045, 0.045, 0.035), 0.9, 0.0), 'yellow': ((0.62, 0.40, 0.02), 0.5, 0.0), 'panel': ((0.012, 0.012, 0.014), 0.45, 0.0), 'amber': ((0.42, 0.26, 0.10), 0.3, 0.0), 'green': ((0.10, 0.17, 0.08), 0.45, 0.0), 'dial': ((0.03, 0.03, 0.035), 0.35, 0.0), 'tan': ((0.40, 0.33, 0.21), 0.6, 0.0), 'radome': ((0.034, 0.034, 0.030), 0.48, 0.0), 'label': ((0.60, 0.40, 0.05), 0.6, 0.0), 'label_panel': ((0.02, 0.02, 0.02), 0.5, 0.0), 'label_tyre': ((0.05, 0.05, 0.05), 0.8, 0.0),
}


def material(name):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n = m.node_tree.nodes['Principled BSDF']
    c, r, me = COL.get(name, ((0.5, 0.0, 0.5), 0.5, 0.0))
    n.inputs['Base Color'].default_value = (*c, 1)
    n.inputs['Roughness'].default_value = r
    n.inputs['Metallic'].default_value = me
    return m


def to_object(items, name='gun'):
    """조각들을 재질마다 나눈 물체 하나로."""
    co, fs, mi, sm = [], [], [], []
    mats = []
    n = 0
    for it in items:
        p = it['p']
        co.append(p.co)
        if it['mat'] not in mats:
            mats.append(it['mat'])
        k = mats.index(it['mat'])
        for f in p.faces:
            fs.append(tuple(i + n for i in f))
            mi.append(k)
        n += len(p.co)
    me = bpy.data.meshes.new(name)
    me.from_pydata(np.vstack(co).tolist(), [], fs)
    for m in mats:
        me.materials.append(material(m))
    me.polygons.foreach_set('material_index', mi)
    me.update()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    me.shade_smooth()
    me.set_sharp_from_angle(angle=38 * math.pi / 180)
    w = ob.modifiers.new('w', 'WEIGHTED_NORMAL')
    w.keep_sharp = True
    return ob


def stage(ground=True):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.render.threads_mode = 'FIXED'
    sc.render.threads = int(os.environ.get('THREADS', 4))
    w = bpy.data.worlds.new('w')
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    # 위는 밝은 하늘, 지평선 아래는 흙빛
    g = w.node_tree.nodes.new('ShaderNodeTexGradient')
    t = w.node_tree.nodes.new('ShaderNodeTexCoord')
    sp = w.node_tree.nodes.new('ShaderNodeSeparateXYZ')
    cr = w.node_tree.nodes.new('ShaderNodeValToRGB')
    ma = w.node_tree.nodes.new('ShaderNodeMath')
    ma.operation = 'MULTIPLY_ADD'
    ma.inputs[1].default_value = 0.5
    ma.inputs[2].default_value = 0.5
    w.node_tree.links.new(t.outputs['Generated'], sp.inputs[0])
    w.node_tree.links.new(sp.outputs['Y'], ma.inputs[0])
    w.node_tree.links.new(ma.outputs[0], cr.inputs[0])
    w.node_tree.links.new(cr.outputs[0], bg.inputs[0])
    e = cr.color_ramp.elements
    e[0].position = 0.46
    e[0].color = (0.20, 0.17, 0.13, 1)
    e[1].position = 1.0
    e[1].color = (0.42, 0.56, 0.85, 1)
    m = cr.color_ramp.elements.new(0.52)
    m.color = (0.85, 0.88, 0.92, 1)
    bg.inputs[1].default_value = 1.0
    s = bpy.data.lights.new('sun', 'SUN')
    s.energy = 3.4
    s.angle = 0.02
    so = bpy.data.objects.new('sun', s)
    so.matrix_world = kit.Matrix(np.vstack([np.hstack([kit.look((0.55, 0.95, 0.60)), np.zeros((3, 1))]), [0, 0, 0, 1]]).tolist())
    sc.collection.objects.link(so)
    if ground:
        me = bpy.data.meshes.new('g')
        me.from_pydata([(-30, 0, -30), (-30, 0, 30), (30, 0, 30), (30, 0, -30)], [], [(0, 1, 2, 3)])
        o = bpy.data.objects.new('g', me)
        mt = bpy.data.materials.new('g')
        mt.use_nodes = True
        mt.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.36, 0.29, 0.21, 1)
        mt.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.95
        me.materials.append(mt)
        sc.collection.objects.link(o)
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.exposure = 0.55


def shoot(name, out, size=(1200, 800), spp=24, cam=None):
    sc = bpy.context.scene
    eye, at, mm = cam or CAMS[name]
    c = bpy.data.cameras.new('c')
    c.lens = mm
    c.sensor_width = 36
    c.clip_start = 0.01
    o = bpy.data.objects.new('c', c)
    d = np.array(eye, float) - np.array(at, float)
    R = kit.look(d)
    o.matrix_world = kit.Matrix(np.vstack([np.hstack([R, np.array(eye, float)[:, None]]), [0, 0, 0, 1]]).tolist())
    sc.collection.objects.link(o)
    sc.camera = o
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.cycles.samples = int(os.environ.get('SPP', spp))
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.render.filepath = out
    sc.render.image_settings.file_format = 'PNG'
    bpy.ops.render.render(write_still=True)


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def main():
    out, parts, cams = sys.argv[1], sys.argv[2].split(','), sys.argv[3].split(',')
    size = tuple(int(v) for v in sys.argv[4].split('x')) if len(sys.argv) > 4 else (1000, 680)
    clear()
    t = time.time()
    b = kit.Bag()
    for p in parts:
        __import__(p).build(b)
    print('조각', len(b.items), '삼각형', b.tris(), '%.1f초' % (time.time() - t), flush=True)
    to_object(b.items)
    stage()
    fs = []
    for i, c in enumerate(cams):
        f = out[:-4] + ('' if len(cams) == 1 else '_%s' % c) + '.png'
        shoot(c, f, size)
        fs.append(f)
    print('찍음 %.1f초' % (time.time() - t))
    if len(fs) > 1:
        import cv2
        im = [cv2.imread(f) for f in fs]
        while len(im) % 2:
            im.append(np.zeros_like(im[0]))
        cv2.imwrite(out, np.vstack([np.hstack(im[i:i + 2]) for i in range(0, len(im), 2)]))
        for f in fs:
            os.remove(f)


if __name__ == '__main__':
    main()
