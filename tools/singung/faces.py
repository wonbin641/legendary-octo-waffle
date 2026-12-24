"""두 얼굴을 여러 쪽에서 찍어 봅니다(값을 고를 때): python faces.py 나올곳.jpg [gunner|helper ...]"""
import sys
import numpy as np
import bpy
import cv2
import mathutils
import man

BROW = {'gunner': 'eyebrow005', 'helper': 'eyebrow009'}


def tex(n, path, alpha=False, rough=.5, spec=.5, sss=0.0):
    m = bpy.data.materials.new(n)
    m.use_nodes = True
    t = m.node_tree
    q = t.nodes['Principled BSDF']
    i = t.nodes.new('ShaderNodeTexImage')
    i.image = bpy.data.images.load(path)
    t.links.new(i.outputs['Color'], q.inputs['Base Color'])
    if alpha:
        t.links.new(i.outputs['Alpha'], q.inputs['Alpha'])
    q.inputs['Roughness'].default_value = rough
    q.inputs['Specular IOR Level'].default_value = spec
    if sss:
        q.inputs['Subsurface Weight'].default_value = sss
        q.inputs['Subsurface Radius'].default_value = (.010, .0035, .0018)
        q.inputs['Subsurface Scale'].default_value = 1.0
    return m


def put(name, P, F, T, FT, mat, sub=0):
    me = bpy.data.meshes.new(name)
    me.from_pydata(np.c_[P[:, 0], -P[:, 2], P[:, 1]].tolist(), [], [[int(a) for a in dict.fromkeys(f)] for f in F])
    uv = me.uv_layers.new()
    k = 0
    for f, t in zip(F, FT):
        g = list(dict.fromkeys(f))
        for a in g:
            uv.data[k].uv = T[t[list(f).index(a)]]
            k += 1
    me.materials.append(mat)
    me.shade_smooth()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    if sub:
        d = o.modifiers.new('s', 'SUBSURF')
        d.levels = d.render_levels = sub
    return o


def shoot(whos, path, views=((0, 0), (38, 4), (90, 0)), W=520, H=640, samples=40):
    rows = []
    for w in whos:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        s = bpy.context.scene
        m = man.Man(w)
        V, T, F, FT, G = man.read()
        f = np.array(G['body'])
        y0 = m.H[m.i['neck01']][1] - .06
        f = f[m.V[F[f]][:, :, 1].min(1) > y0]
        put('head', m.V, F[f], T, FT[f], tex('skin', man.CC0 + 'skins/young_asian_male/young_lightskinned_male_diffuse3.png', rough=.48, spec=.35, sss=.25), 2)
        P, t, a, b = man.proxy(man.CC0 + 'eyes/high-poly/high-poly.mhclo', m.V)
        put('eye', P, a, t, b, tex('eye', man.CC0 + 'eyes/materials/brown_eye.png', rough=.08), 1)
        P, t, a, b = man.proxy(man.CC0 + 'eyebrows/%s/%s.mhclo' % (BROW[w],) * 1 if False else man.CC0 + 'eyebrows/%s/%s.mhclo' % (BROW[w], BROW[w]), m.V)
        put('brow', P, a, t, b, tex('brow', man.CC0 + 'eyebrows/%s/%s.png' % (BROW[w], BROW[w]), True, .8, .1))
        P, t, a, b = man.proxy(man.CC0 + 'eyelashes/eyelashes01/eyelashes01.mhclo', m.V)
        put('lash', P, a, t, b, tex('lash', man.CC0 + 'eyelashes/eyelashes01/eyelashes01.png', True, .8, .1))
        wd = bpy.data.worlds.new('w')
        wd.use_nodes = True
        wd.node_tree.nodes['Background'].inputs[0].default_value = (.62, .70, .80, 1)
        wd.node_tree.nodes['Background'].inputs[1].default_value = .75
        s.world = wd
        l = bpy.data.lights.new('s', 'SUN')
        l.energy, l.angle = 2.6, .05
        lo = bpy.data.objects.new('s', l)
        lo.rotation_euler = (.85, .15, .75)
        s.collection.objects.link(lo)
        c = bpy.data.cameras.new('c')
        co = bpy.data.objects.new('c', c)
        s.collection.objects.link(co)
        s.camera = co
        c.lens = 85
        s.render.engine = 'CYCLES'
        s.cycles.samples, s.cycles.use_denoising, s.cycles.device = samples, True, 'CPU'
        s.view_settings.view_transform = 'Standard'
        s.render.resolution_x, s.render.resolution_y = W, H
        e = (m.H[m.i['eye.L']] + m.H[m.i['eye.R']]) / 2
        t = mathutils.Vector((0, -e[2] + .07, e[1] - .035))
        r = []
        for az, el in views:
            d = np.array([np.sin(np.radians(az)) * np.cos(np.radians(el)), np.sin(np.radians(el)), np.cos(np.radians(az)) * np.cos(np.radians(el))]) * .92
            co.location = t + mathutils.Vector((d[0], -d[2], d[1]))
            co.rotation_euler = (t - co.location).to_track_quat('-Z', 'Y').to_euler()
            s.render.filepath = path + '.%s.png' % w
            bpy.ops.render.render(write_still=True)
            r.append(cv2.imread(s.render.filepath))
        import os
        os.remove(s.render.filepath)
        rows.append(np.hstack(r))
    cv2.imwrite(path, np.vstack(rows), [1, 92])


if __name__ == '__main__':
    shoot(sys.argv[2:] or list(man.LOOK), sys.argv[1])
