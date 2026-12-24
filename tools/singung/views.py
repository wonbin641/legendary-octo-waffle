"""짓는 중의 모양을 블렌더로 찍어 봅니다: python views.py 나올곳.png [보는 곳 ...]"""
import sys
import numpy as np
import form
import rig
import bpy
from kit import Bag
import launcher

COL = {'paint': (.030, .046, .032), 'cast': (.034, .050, .036), 'weld': (.03, .046, .032), 'black': (.012, .012, .013), 'rubber': (.014, .014, .014), 'steel': (.32, .31, .29), 'steel_dark': (.08, .08, .078), 'vinyl': (.012, .012, .012), 'strap': (.14, .13, .075),
       'window': (.10, .045, .015), 'lens': (.02, .01, .05), 'red': (.35, .02, .015), 'green': (.2, .5, .1), 'crate': (.045, .062, .036), 'white': (.6, .6, .55), 'yellow': (.55, .4, .05), 'round': (.03, .032, .034), 'flame': (.9, .4, .1)}
EYES = {'front': ((1.5, 1.35, 2.1), (-.05, .72, .05), 40), 'rear': ((1.35, 1.7, -1.9), (0, .75, 0), 40), 'left': ((3.4, 1.0, .0), (0, .70, -.02), 60), 'right': ((-2.6, 1.3, 1.1), (-.1, .75, 0), 50), 'photo': ((1.45, 1.05, .75), (-.06, 1.0, .0), 40), 'low': ((.95, .35, 1.0), (0, .2, 0), 35), 'seat': ((-.8, .75, -1.0), (.05, .5, -.12), 40), 'all': ((2.6, 1.8, 2.6), (-.45, .5, -.1), 40)}

ROUGH = {}


def shoot(items, path, eyes, pose=None, W=900, H=700, samples=24):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    mats = {}
    for it in items:
        p, m = it['p'], it['mat']
        if m not in mats:
            a = bpy.data.materials.new(m)
            a.use_nodes = True
            q = a.node_tree.nodes['Principled BSDF']
            q.inputs['Base Color'].default_value = (*COL.get(m, (.5, .1, .5)), 1)
            q.inputs['Metallic'].default_value = 1.0 if m == 'steel' else 0.6 if m == 'steel_dark' else 0.0
            q.inputs['Roughness'].default_value = .05 if m in ('lens', 'window') else ROUGH.get(m, .45)
            mats[m] = a
        X = pose[it['bone']] if pose is not None else np.eye(4)
        co = p.co @ X[:3, :3].T + X[:3, 3]
        me = bpy.data.meshes.new('m')
        me.from_pydata(np.c_[co[:, 0], -co[:, 2], co[:, 1]].tolist(), [], p.faces)
        me.materials.append(mats[m])
        me.shade_smooth()
        me.set_sharp_from_angle(angle=np.radians(p.smooth))
        o = bpy.data.objects.new('o', me)
        s.collection.objects.link(o)
    g = bpy.data.meshes.new('g')
    g.from_pydata([(-9, -9, 0), (9, -9, 0), (9, 9, 0), (-9, 9, 0)], [], [(0, 1, 2, 3)])
    gm = bpy.data.materials.new('g')
    gm.use_nodes = True
    gm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.30, .29, .27, 1)
    g.materials.append(gm)
    s.collection.objects.link(bpy.data.objects.new('g', g))
    w = bpy.data.worlds.new('w')
    w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .72, .85, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = .9
    s.world = w
    l = bpy.data.lights.new('s', 'SUN')
    l.energy, l.angle = 3.2, .02
    lo = bpy.data.objects.new('s', l)
    lo.rotation_euler = (.75, .25, .7)
    s.collection.objects.link(lo)
    c = bpy.data.cameras.new('c')
    co = bpy.data.objects.new('c', c)
    s.collection.objects.link(co)
    s.camera = co
    s.render.engine = 'CYCLES'
    s.cycles.samples, s.cycles.use_denoising, s.cycles.device = samples, True, 'CPU'
    s.view_settings.view_transform = 'Standard'
    s.render.resolution_x, s.render.resolution_y = W, H
    import mathutils
    out = []
    for k in eyes:
        e, t, f = EYES[k] if isinstance(k, str) else k
        e, t = mathutils.Vector((e[0], -e[2], e[1])), mathutils.Vector((t[0], -t[2], t[1]))
        co.location = e
        co.rotation_euler = (t - e).to_track_quat('-Z', 'Y').to_euler()
        c.lens = f
        s.render.filepath = path + '.tmp.png'
        bpy.ops.render.render(write_still=True)
        import cv2
        out.append(cv2.imread(s.render.filepath))
    import cv2, os
    os.remove(path + '.tmp.png')
    n = 2 if len(out) in (2, 4) else min(3, len(out))
    rows = [np.hstack(out[i:i + n] + [np.zeros_like(out[0])] * (n - len(out[i:i + n]))) for i in range(0, len(out), n)]
    cv2.imwrite(path, np.vstack(rows))


if __name__ == '__main__':
    b = Bag()
    launcher.build(b)
    print('조각', len(b.items), '삼각형', b.tris())
    shoot(b.items, sys.argv[1], sys.argv[2:] or ['front', 'rear', 'left', 'photo'], rig.pose(0, 0))
