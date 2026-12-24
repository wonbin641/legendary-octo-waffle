"""짓는 중에 모양을 찍어 보는 도구(Cycles): python prev.py 나올곳.png 부분들 카메라들 [크기] [자세]. 카메라: 이름이나 눈x:눈y:눈z:곳x:곳y:곳z:mm"""
import importlib
import json
import os
import sys
import time
import numpy as np
import form
import rig                 # (발칸의 rig보다 먼저: 뒤에 부르는 mesh와 views가 이것을 씀)
import kit
import hold
import views

views.CAMS.clear()
views.CAMS.update({
    'side': ((60, 0.6, -2.2), (0, 0.6, -2.2), 160), 'sideR': ((-60, 0.6, -2.2), (0, 0.6, -2.2), 160), 'top': ((0, 60, -2.21), (0, 0, -2.2), 112), 'bottom': ((0, -60, -2.19), (0, 0, -2.2), 112),
    'front': ((0, 0.4, 45), (0, 0.6, 0), 80), 'rear': ((0, 1.6, -45), (0, 0.8, 0), 80), 'q1': ((11.5, 2.2, 13.5), (0.3, 0.2, 0.2), 44), 'q2': ((-12, 1.0, 14), (0, 0.2, 0.2), 44), 'q3': ((13, 5, -15), (0, 0.4, -1.5), 44), 'low': ((8, -9, 10), (0, 0, -1), 40),
    'nose': ((3.4, 1.1, 6.8), (0, 0.0, 2.9), 45), 'noseR': ((-3.4, 0.9, 6.6), (0, 0.0, 2.8), 45), 'can': ((3.4, 1.7, 3.6), (0.2, 0.85, 1.4), 48), 'canf': ((0.6, 1.8, 5.2), (0, 0.9, 1.6), 50), 'door': ((5.2, 0.7, -2.6), (0.6, 0.1, -2.5), 50),
    'gear': ((4.4, -0.6, 4.6), (0.6, -1.0, 1.0), 45), 'tail': ((6.5, 1.8, -10.5), (0, 1.3, -6.9), 42), 'tailw': ((2.2, -0.2, -7.8), (0, -0.4, -6.6), 45), 'root': ((4.0, 2.6, 2.0), (0.8, 1.2, -0.4), 45), 'under': ((3.0, -1.9, 1.5), (0.6, -0.6, -0.4), 40)})
views.COL.update({
    'steel_dark': ((0.055, 0.057, 0.06), 0.42, 0.7), 'gunring': ((0.09, 0.12, 0.06), 0.5, 0.0), 'helmet': ((0.075, 0.09, 0.045), 0.6, 0.0), 'fur': ((0.16, 0.10, 0.06), 0.95, 0.0), 'glove': ((0.035, 0.022, 0.014), 0.7, 0.0), 'panel': ((0.035, 0.038, 0.04), 0.6, 0.0), 'dial': ((0.01, 0.01, 0.011), 0.25, 0.0), 'tstrut': ((0.09, 0.14, 0.05), 0.5, 0.0), 'tyre': ((0.012, 0.012, 0.012), 0.85, 0.0),
    'skin_rivet': ((0.17, 0.26, 0.075), 0.5, 0.0), 'olive_green': ((0.10, 0.14, 0.05), 0.5, 0.0), 'lampback': ((0.35, 0.36, 0.37), 0.3, 0.8),
    'skin_dark': ((0.022, 0.024, 0.024), 0.5, 0.0), 'dark': ((0.006, 0.006, 0.006), 0.8, 0.0), 'soot': ((0.01, 0.009, 0.008), 0.95, 0.0), 'pipe': ((0.05, 0.05, 0.052), 0.35, 0.8),
    'skin': ((0.17, 0.26, 0.075), 0.5, 0.0), 'skin_green': ((0.17, 0.26, 0.075), 0.5, 0.0), 'frame': ((0.15, 0.23, 0.065), 0.45, 0.0), 'blue': ((0.09, 0.30, 0.42), 0.45, 0.0), 'olive': ((0.05, 0.065, 0.035), 0.5, 0.0), 'mast': ((0.02, 0.024, 0.022), 0.45, 0.0),
    'pod': ((0.03, 0.10, 0.15), 0.4, 0.0), 'grey': ((0.20, 0.21, 0.21), 0.5, 0.0), 'ochre': ((0.42, 0.20, 0.05), 0.5, 0.0), 'lining': ((0.22, 0.25, 0.21), 0.7, 0.0), 'floor': ((0.10, 0.10, 0.09), 0.7, 0.0), 'lamp': ((0.8, 0.8, 0.75), 0.4, 0.0), 'gap': ((0.004, 0.004, 0.004), 0.9, 0.0),
    'wire': ((0.05, 0.05, 0.05), 0.5, 0.6), 'propeller': ((0.06, 0.075, 0.045), 0.42, 0.0), 'yellow': ((0.62, 0.45, 0.03), 0.5, 0.0), 'engine': ((0.02, 0.02, 0.021), 0.5, 0.4), 'enblue': ((0.03, 0.09, 0.14), 0.45, 0.2), 'exhaust': ((0.12, 0.06, 0.035), 0.7, 0.6), 'alu': ((0.45, 0.46, 0.47), 0.35, 1.0),
    'leather': ((0.05, 0.028, 0.016), 0.6, 0.0), 'cloth': ((0.06, 0.055, 0.035), 0.9, 0.0), 'face': ((0.42, 0.24, 0.16), 0.6, 0.0), 'lampglass': ((0.7, 0.75, 0.8), 0.05, 0.3), 'navred': ((0.5, 0.01, 0.01), 0.2, 0.0), 'navgreen': ((0.01, 0.35, 0.08), 0.2, 0.0), 'mark': ((0.6, 0.05, 0.04), 0.5, 0.0)})


def main():
    out, parts, cams = sys.argv[1], sys.argv[2].split(','), sys.argv[3].split(',')
    size = tuple(int(v) for v in sys.argv[4].split('x')) if len(sys.argv) > 4 else (1000, 620)
    pose = json.loads(sys.argv[5]) if len(sys.argv) > 5 else {}
    views.clear()
    t = time.time()
    b = hold.Hold()
    for p in parts:
        importlib.import_module(p).build(b)
        print(p, '조각', len(b.items), '삼각형', b.tris(), '%.1f초' % (time.time() - t), flush=True)
    o = rig.pose(**pose)
    seen = set()
    for it in b.items:
        p = it['p']
        if id(p) in seen:
            p = it['p'] = p.copy()
        seen.add(id(p))
        m = o[it['bone']]
        p.co = p.co @ m[:3, :3].T + m[:3, 3]
    glass = [it for it in b.items if it['mat'] == 'glass']
    views.to_object([it for it in b.items if it['mat'] != 'glass'])
    if glass:
        g = views.to_object(glass, 'glass')
        n = g.data.materials[0].node_tree.nodes['Principled BSDF']
        n.inputs['Base Color'].default_value = (0.6, 0.7, 0.75, 1)
        n.inputs['Alpha'].default_value = 0.16
    views.stage(ground=False)
    fs = []
    for c in cams:
        cam = None
        if ':' in c:
            v = [float(x) for x in c.split(':')]
            cam = (v[:3], v[3:6], v[6])
        f = out[:-4] + '_%d.png' % len(fs)
        views.shoot(c, f, size, 16, cam)
        fs.append(f)
    print('찍음 %.1f초' % (time.time() - t))
    import cv2
    im = [cv2.imread(f) for f in fs]
    if len(im) > 1 and len(im) % 2:
        im.append(np.zeros_like(im[0]))
    cv2.imwrite(out, np.vstack([np.hstack(im[i:i + 2]) for i in range(0, len(im), 2)]) if len(im) > 1 else im[0])
    for f in fs:
        os.remove(f)


if __name__ == '__main__':
    main()
