"""짓는 중에 모양을 찍어 보는 도구(Cycles): SAETBYOL=s4 python prev.py 나올곳.png 부분들 카메라들 [크기] [자세]. 카메라: 이름이나 눈x:눈y:눈z:곳x:곳y:곳z:mm"""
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
    'side': ((70, 0.4, 0), (0, 0.4, 0), 168), 'sideR': ((-70, 0.4, 0), (0, 0.4, 0), 168), 'top': ((0, 70, -0.01), (0, 0, 0), 84), 'bottom': ((0, -70, 0.01), (0, 0, 0), 84), 'front': ((0, 0.6, 60), (0, 0.6, 0), 72), 'rear': ((0, 0.8, -60), (0, 0.6, 0), 72),
    'q1': ((13, 4.0, 15), (0.8, 0.2, 0.4), 44), 'q2': ((-13, 1.0, 15), (0, 0.4, 0.4), 44), 'q3': ((12, 5, -15), (0, 0.6, -1.5), 44), 'low': ((9, -4.5, 12), (0, 0.2, 0.2), 40), 'lowr': ((9, -4.5, -12), (0, 0.2, -1), 40),
    'nose': ((4.2, 0.6, 9.6), (0, 0.4, 5.0), 48), 'mouth': ((1.2, 2.9, 4.4), (0, 1.5, -0.4), 55), 'tail': ((4.0, 2.6, -11.0), (0, 0.9, -5.8), 50), 'tailb': ((0.6, 1.9, -10.6), (0, 1.0, -5.6), 58), 'gear': ((5.2, -0.9, 4.0), (1.6, -0.6, -0.8), 48),
    'ngear': ((2.6, -0.7, 6.2), (0, -0.6, 4.0), 50), 'belly': ((3.0, -5.0, 0.5), (0.6, 0, -0.6), 42), 'root': ((4.6, 2.4, 2.2), (1.0, 0.3, -0.3), 45)})
views.COL.update({
    'skin': ((0.125, 0.150, 0.180), 0.45, 0.0), 'lip': ((0.125, 0.150, 0.180), 0.45, 0.0), 'wing': ((0.50, 0.52, 0.54), 0.45, 0.0), 'gap': ((0.02, 0.022, 0.025), 0.7, 0.0), 'white': ((0.62, 0.63, 0.63), 0.45, 0.0), 'well': ((0.30, 0.31, 0.26), 0.6, 0.0),
    'duct': ((0.42, 0.45, 0.12), 0.5, 0.0), 'fan': ((0.10, 0.10, 0.10), 0.35, 0.8), 'fanblade': ((0.12, 0.12, 0.12), 0.35, 0.8), 'steel_dark': ((0.05, 0.052, 0.055), 0.45, 0.6), 'hot': ((0.19, 0.145, 0.105), 0.42, 0.8), 'titan': ((0.40, 0.36, 0.31), 0.32, 0.9),
    'soot': ((0.008, 0.007, 0.006), 0.95, 0.0), 'dark': ((0.006, 0.006, 0.006), 0.8, 0.0), 'grey': ((0.20, 0.21, 0.21), 0.5, 0.0), 'gear': ((0.52, 0.53, 0.53), 0.4, 0.0), 'panel': ((0.055, 0.062, 0.070), 0.5, 0.0), 'red': ((0.35, 0.02, 0.015), 0.4, 0.0),
    'navred': ((0.5, 0.01, 0.01), 0.2, 0.0), 'navgreen': ((0.01, 0.35, 0.08), 0.2, 0.0), 'lampwhite': ((0.7, 0.72, 0.74), 0.15, 0.0), 'tan': ((0.24, 0.17, 0.12), 0.6, 0.0), 'propeller': ((0.018, 0.018, 0.018), 0.35, 0.0), 'yellow': ((0.62, 0.45, 0.03), 0.5, 0.0),
    'spinner': ((0.42, 0.43, 0.44), 0.28, 1.0), 'missile': ((0.045, 0.050, 0.048), 0.45, 0.0), 'band': ((0.45, 0.45, 0.40), 0.5, 0.0), 'seeker': ((0.02, 0.03, 0.05), 0.05, 0.0), 'radome': ((0.125, 0.150, 0.180), 0.45, 0.0)})
views.COL['lensgrey'] = ((0.06, 0.07, 0.06), 0.08, 0.0)
views.COL['rack'] = ((0.030, 0.031, 0.031), 0.42, 0.0)
views.COL['hub'] = ((0.50, 0.50, 0.47), 0.4, 0.0)
views.COL['bronze'] = ((0.16, 0.125, 0.06), 0.42, 0.5)
if form.KIND == 's9':
    for a in ('skin', 'lip', 'wing', 'radome'):
        views.COL[a] = ((0.33, 0.365, 0.40), 0.42, 0.0)
for a, c in (('skin_edge', 'skin'), ('skin_rivet', 'skin'), ('wing_edge', 'wing'), ('wing_rivet', 'wing')):
    views.COL[a] = views.COL[c]


def main():
    out, parts, cams = sys.argv[1], sys.argv[2].split(','), sys.argv[3].split(',')
    size = tuple(int(v) for v in sys.argv[4].split('x')) if len(sys.argv) > 4 else (1000, 620)
    pose = json.loads(sys.argv[5]) if len(sys.argv) > 5 else {}
    views.clear()
    t = time.time()
    b = hold.Hold()
    for p in parts:
        importlib.import_module('%s_%s' % (form.KIND, p)).build(b)
        print(p, '조각', len(b.items), '삼각형', b.tris(), '%.1f초' % (time.time() - t), flush=True)
    o = rig.pose(**pose)
    seen = set()
    for it in b.items:
        p = it['p']
        if id(p) in seen:
            p = it['p'] = p.copy()
        seen.add(id(p))
        p.co = rig.world(p.co, it['bone'], o)
    views.to_object(b.items)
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
