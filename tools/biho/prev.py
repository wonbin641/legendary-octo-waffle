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
    'side': ((60, 1.95, 0), (0, 1.95, 0), 300), 'sideR': ((-60, 1.95, 0), (0, 1.95, 0), 300), 'top': ((0, 60, -0.01), (0, 0, 0), 300), 'bottom': ((0, -60, 0.01), (0, 0, 0), 300),
    'front': ((0, 1.7, 16.5), (0, 1.95, 0), 130), 'rear': ((0, 2.2, -16.5), (0, 1.95, 0), 130), 'q1': ((6.6, 3.0, 9.0), (0, 1.55, 0.0), 48), 'q2': ((-6.6, 2.6, 9.0), (0, 1.6, 0.0), 48), 'q3': ((-6.4, 3.0, -9.0), (0, 1.6, 0.0), 48),
    'high': ((7.2, 6.8, 7.6), (0.0, 1.45, 0.0), 48), 'nose': ((3.3, 2.5, 6.6), (0.3, 1.2, 2.4), 45), 'noseR': ((-3.3, 2.3, 6.6), (-0.4, 1.2, 2.4), 45), 'deckf': ((2.6, 4.6, 4.2), (0.0, 1.9, 1.5), 45), 'deckr': ((2.4, 4.8, -5.2), (0.0, 1.9, -2.4), 45),
    'tail': ((-1.6, 1.9, -7.0), (0, 1.2, -3.3), 45), 'tailL': ((2.8, 2.2, -6.6), (0.3, 1.3, -3.3), 45), 'run': ((5.2, 1.0, 3.4), (1.4, 0.7, 1.4), 45), 'runr': ((5.2, 1.0, -3.6), (1.4, 0.7, -1.6), 45), 'under': ((2.2, -3.2, 2.6), (0, 0.5, 0.3), 40)})
P, B = (0.090, 0.125, 0.070), (0.150, 0.095, 0.052)
views.COL.update({
    'skin': (P, 0.55, 0.0), 'grip': (P, 0.75, 0.0), 'grip2': ((0.080, 0.112, 0.064), 0.85, 0.0), 'fit': ((0.100, 0.138, 0.078), 0.5, 0.0), 'low': ((0.070, 0.095, 0.055), 0.6, 0.0), 'belly': ((0.070, 0.095, 0.055), 0.6, 0.0), 'under': ((0.03, 0.035, 0.028), 0.7, 0.0),
    'weld': ((0.11, 0.14, 0.09), 0.5, 0.0), 'gap': ((0.004, 0.004, 0.004), 0.9, 0.0), 'dark': ((0.006, 0.006, 0.006), 0.8, 0.0), 'skirt': ((0.020, 0.020, 0.021), 0.6, 0.0), 'lampin': ((0.012, 0.014, 0.011), 0.6, 0.0), 'headlamp': ((0.7, 0.72, 0.72), 0.12, 0.6),
    'amber': ((0.85, 0.30, 0.02), 0.2, 0.0), 'lampred': ((0.25, 0.04, 0.03), 0.3, 0.0), 'mirror': ((0.7, 0.72, 0.74), 0.05, 1.0), 'cable': ((0.02, 0.02, 0.02), 0.5, 0.0), 'periscope': ((0.01, 0.018, 0.02), 0.06, 0.0), 'exhaust': ((0.02, 0.019, 0.018), 0.7, 0.3),
    'wheel_g': ((0.095, 0.135, 0.085), 0.5, 0.0), 'wheel_b': (B, 0.5, 0.0), 'green': ((0.095, 0.130, 0.070), 0.5, 0.0), 'brown': (B, 0.5, 0.0), 'tyre': ((0.022, 0.022, 0.022), 0.85, 0.0), 'link': ((0.075, 0.058, 0.048), 0.55, 0.6), 'pad': ((0.020, 0.020, 0.021), 0.8, 0.0),
    'pin': ((0.16, 0.15, 0.135), 0.4, 0.8), 'guide': ((0.10, 0.09, 0.08), 0.45, 0.7), 'tooth': ((0.11, 0.115, 0.09), 0.45, 0.4), 'taillamp': ((0.45, 0.012, 0.012), 0.15, 0.0), 'red': ((0.55, 0.02, 0.015), 0.25, 0.0), 'can': ((0.022, 0.023, 0.025), 0.6, 0.0), 'white': ((0.7, 0.7, 0.64), 0.6, 0.0),
    'steel': ((0.33, 0.32, 0.30), 0.38, 1.0), 'steel_dark': ((0.055, 0.057, 0.06), 0.42, 0.7), 'gun': ((0.030, 0.031, 0.034), 0.40, 0.6), 'boot': ((0.018, 0.018, 0.019), 0.6, 0.0), 'collar': ((0.55, 0.55, 0.54), 0.4, 0.3), 'pane_blue': ((0.02, 0.03, 0.60), 0.08, 0.0),
    'pane_grey': ((0.16, 0.24, 0.32), 0.10, 0.0), 'lens': ((0.02, 0.03, 0.05), 0.04, 0.0), 'mesh': ((0.045, 0.050, 0.040), 0.6, 0.2), 'yellow': ((0.62, 0.45, 0.03), 0.5, 0.0), 'sign': ((0.6, 0.58, 0.45), 0.5, 0.0), 'antenna': ((0.07, 0.09, 0.055), 0.5, 0.0), 'black': ((0.014, 0.014, 0.015), 0.45, 0.0),
    'panel': ((0.10, 0.13, 0.15), 0.4, 0.0), 'tarp': ((0.10, 0.105, 0.06), 0.85, 0.0), 'strap': ((0.05, 0.055, 0.035), 0.8, 0.0), 'crate': ((0.21, 0.135, 0.07), 0.75, 0.0), 'ring': ((0.09, 0.12, 0.07), 0.45, 0.0), 'mark': ((0.75, 0.75, 0.70), 0.6, 0.0)})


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
    if 'track' in parts:
        import track
        b.items += track.laid(pose.get('roll', (0, 0)))
    seen = set()
    for it in b.items:
        p = it['p']
        if id(p) in seen:
            p = it['p'] = p.copy()
        seen.add(id(p))
        if it['bone'] != 'none':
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
