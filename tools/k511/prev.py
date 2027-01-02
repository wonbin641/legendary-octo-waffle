"""짓는 중에 모양을 찍어 보는 도구(Cycles): python prev.py 나올곳.png 부분들 카메라들 [크기] [자세]. 카메라: 이름이나 눈x:눈y:눈z:곳x:곳y:곳z:mm"""
import importlib
import json
import os
import sys
import time
import numpy as np
import form
import rig                 # (발칸의 rig보다 먼저: 뒤에 부르는 mesh와 views가 이것을 씀)
import hold
import views

sys.path.insert(0, form.HERE)          # (views가 발칸 폴더를 맨 앞에 넣으므로 다시 이 폴더를 앞으로)

views.CAMS.clear()
views.CAMS.update({
    'side': ((60, 1.4, 0), (0, 1.4, 0), 290), 'sideR': ((-60, 1.4, 0), (0, 1.4, 0), 290), 'top': ((0, 60, -0.01), (0, 0, 0), 290), 'bottom': ((0, -60, 0.01), (0, 0, 0), 290),
    'front': ((0, 1.5, 14.5), (0, 1.42, 0), 130), 'rear': ((0, 1.6, -14.5), (0, 1.42, 0), 130), 'q1': ((6.2, 2.6, 8.0), (0, 1.3, 0.0), 48), 'q2': ((-6.2, 2.4, 8.0), (0, 1.3, 0.0), 48), 'q3': ((-5.8, 2.8, -8.2), (0, 1.3, 0.0), 48), 'q4': ((5.8, 2.8, -8.2), (0, 1.3, 0.0), 48),
    'high': ((6.0, 6.0, 7.0), (0.0, 1.2, 0.0), 48), 'nose': ((2.9, 2.2, 6.2), (0.2, 1.3, 2.5), 45), 'noseR': ((-2.9, 2.1, 6.2), (-0.2, 1.3, 2.5), 45), 'cab': ((4.2, 2.4, 1.6), (0.4, 1.7, 1.2), 45), 'bedin': ((1.8, 3.9, -6.2), (0.0, 1.5, -1.4), 45),
    'tail': ((-1.4, 1.6, -6.6), (0, 1.1, -3.2), 45), 'tailL': ((2.6, 1.9, -6.2), (0.3, 1.2, -3.0), 45), 'run': ((4.6, 0.9, 4.0), (0.9, 0.7, 2.1), 45), 'runr': ((4.8, 0.9, -3.8), (0.9, 0.7, -1.5), 45), 'under': ((2.2, -3.2, 2.6), (0, 0.6, 0.3), 40), 'underr': ((-2.0, -3.0, -3.6), (0, 0.6, -1.2), 40),
    'seat': ((0.42, 2.10, 0.95), (0.42, 1.95, 3.2), 22), 'back': ((0.0, 3.30, -1.9), (0.0, 2.3, 1.4), 24)})
G, D_ = (0.085, 0.105, 0.055), (0.070, 0.088, 0.046)
views.COL.update({
    'skin': (G, 0.55, 0.0), 'fit': ((0.092, 0.113, 0.060), 0.5, 0.0), 'low': (D_, 0.6, 0.0), 'under': ((0.035, 0.040, 0.028), 0.7, 0.0), 'weld': ((0.10, 0.12, 0.07), 0.5, 0.0), 'gap': ((0.004, 0.004, 0.004), 0.9, 0.0), 'dark': ((0.006, 0.006, 0.006), 0.8, 0.0),
    'wheel': ((0.088, 0.108, 0.058), 0.5, 0.0), 'nut': ((0.15, 0.14, 0.10), 0.45, 0.5), 'tyre': ((0.022, 0.022, 0.022), 0.85, 0.0), 'canvas': ((0.030, 0.031, 0.033), 0.75, 0.0), 'strap': ((0.05, 0.055, 0.035), 0.8, 0.0), 'plank': ((0.16, 0.11, 0.06), 0.75, 0.0), 'slat': ((0.085, 0.100, 0.052), 0.65, 0.0),
    'steel': ((0.33, 0.32, 0.30), 0.38, 1.0), 'steel_dark': ((0.055, 0.057, 0.06), 0.42, 0.7), 'exhaust': ((0.10, 0.075, 0.06), 0.6, 0.6), 'engine': ((0.05, 0.055, 0.05), 0.5, 0.3), 'glass': ((0.25, 0.30, 0.30), 0.04, 0.0), 'rubber': ((0.018, 0.018, 0.019), 0.6, 0.0), 'black': ((0.014, 0.014, 0.015), 0.45, 0.0),
    'headlamp': ((0.7, 0.72, 0.72), 0.12, 0.6), 'amber': ((0.85, 0.30, 0.02), 0.2, 0.0), 'lampred': ((0.45, 0.03, 0.02), 0.25, 0.0), 'taillamp': ((0.45, 0.012, 0.012), 0.15, 0.0), 'lampwhite': ((0.7, 0.7, 0.68), 0.15, 0.3), 'mirror': ((0.7, 0.72, 0.74), 0.05, 1.0), 'pane': ((0.20, 0.21, 0.20), 0.15, 0.0), 'mesh': ((0.045, 0.050, 0.030), 0.6, 0.2), 'seat': ((0.055, 0.060, 0.035), 0.75, 0.0),
    'gauge': ((0.03, 0.03, 0.03), 0.3, 0.0), 'letters': ((0.75, 0.75, 0.70), 0.6, 0.0), 'number': ((0.75, 0.75, 0.70), 0.6, 0.0), 'label': ((0.6, 0.58, 0.45), 0.5, 0.0), 'chain': ((0.12, 0.11, 0.09), 0.5, 0.7), 'box': ((0.10, 0.12, 0.06), 0.6, 0.0)})


def main():
    out, parts, cams = sys.argv[1], sys.argv[2].split(','), sys.argv[3].split(',')
    size = tuple(int(v) for v in sys.argv[4].split('x')) if len(sys.argv) > 4 else (1000, 620)
    pose = json.loads(sys.argv[5]) if len(sys.argv) > 5 else {}
    hide = pose.pop('hide', [])
    views.clear()
    t = time.time()
    b = hold.Hold()
    for p in parts:
        importlib.import_module(p).build(b)
        print(p, '조각', len(b.items), '삼각형', b.tris(), '%.1f초' % (time.time() - t), flush=True)
    b.items = [it for it in b.items if it['bone'] not in hide]
    o = rig.pose(**pose)
    seen = set()
    for it in b.items:
        p = it['p']
        if id(p) in seen:
            p = it['p'] = p.copy()
        seen.add(id(p))
        m = o[it['bone']]
        p.co = p.co @ m[:3, :3].T + m[:3, 3]
    views.to_object(b.items)
    views.stage(ground=not any(c.startswith('bottom') or c.startswith('under') for c in cams))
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
