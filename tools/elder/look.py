"""The fine model as it is, painted, from a few sides (Cycles): look.py [what: all|head|hands|boots|back] """
import sys, pickle, numpy as np, cv2, view as VW, bones as K
from place import W, O
def scene(o, samples=16, pose=None, lens=True, **kw):
    b = cv2.imread(W + 'bump.png')[..., ::-1].astype(np.float32) / 255; x, y = b[..., 0] * 2 - 1, b[..., 1] * 2 - 1; n = np.stack([x, -y, np.ones_like(x)], -1); n /= np.linalg.norm(n, axis=2, keepdims=True); cv2.imwrite(O + '_n.png', ((n * .5 + .5)[..., ::-1] * 255).astype(np.uint8)); VW.start(samples, **kw); m = {}
    for p in o:
        k = p['kind']
        if k not in m: m[k] = VW.clay(tex=W + 'col.png', nrm=O + '_n.png', rough={'steel': .32, 'gold': .25, 'skin': .5, 'eye': .15, 'hair': .5}.get(k, .85), metal={'steel': .75, 'gold': .9}.get(k, 0))
        V = p['B'] if pose is None else pose(p); uv = np.stack([p['tex'][:, 0] / 2048, 1 - p['tex'][:, 1] / 2048], 1)[p['F']]; ob = VW.put(V, p['F'], m[k], uv, smooth=True, name=p['name'])
    if lens:
        import gear, bpy; V, F = gear.lenses(); g = bpy.data.materials.new('lens'); g.use_nodes = True; q = g.node_tree.nodes['Principled BSDF']; q.inputs['Base Color'].default_value = (.35, .22, .12, 1); q.inputs['Alpha'].default_value = .30; q.inputs['Roughness'].default_value = .05; VW.put(V, F, g)
SHOTS = {'eyes': [((0, 1.72, .42), (0, 1.70, .05), 16), ((.18, 1.74, .36), (.03, 1.715, .09), 10), ((0, 1.60, .45), (0, 1.62, .08), 14)], 'all': [((0, 1.25, 3.0), (0, .95, 0), 37), ((1.9, 1.3, 2.2), (0, .95, 0), 37), ((-1.2, 1.4, -2.7), (0, .95, 0), 37)], 'head': [((.0, 1.70, .75), (0, 1.70, .02), 27), ((.45, 1.74, .58), (0, 1.70, .02), 27), ((-.72, 1.74, .1), (0, 1.70, 0), 27), ((.2, 1.82, -.72), (0, 1.70, 0), 27)],
         'hands': [((-.75, 1.25, .75), (-.38, 1.09, .42), 22), ((.05, 1.25, .75), (.38, 1.09, .42), 26), ((-.05, 1.2, .55), (-.38, 1.09, .42), 26), ((.8, 1.3, .6), (.38, 1.09, .42), 26)], 'chest': [((0, 1.35, 1.15), (0, 1.28, 0), 34), ((.1, 1.4, -1.25), (0, 1.25, 0), 36), ((-.25, 1.05, .75), (-.05, 1.0, .1), 30)]}
if __name__ == '__main__':
    o = pickle.load(open(W + 'dense.pkl', 'rb')); scene(o, lens='eyes' not in sys.argv)
    for k in (sys.argv[1:] or ['all']): cv2.imwrite(O + 'look_%s.jpg' % k, np.hstack([VW.shot(e, t, f, 560, 760 if k == 'all' else 560) for e, t, f in SHOTS[k]]), [1, 90])
