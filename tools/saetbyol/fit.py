"""주인의 그림에 모델의 윤곽을 겹쳐 보는 도구: SAETBYOL=s4 python fit.py 그림폴더 나올곳.jpg 부분들 그림들(side,top,...)

그림마다 잰 배율과 기준점은 아래 VIEW에 있습니다(그림끼리 조금씩 달라서 옆모습을 기준으로 삼았고, 앞뒤 그림은 원근이 있어 모양만 봄).
"""
import importlib
import json
import sys
import cv2
import numpy as np
import form
import rig
import hold

VIEW = dict(
    s4=dict(side=lambda p: (88 + (6.6 - p[:, 2]) * 134.6, 690 - p[:, 1] * 134.6), top=lambda p: (1000 - p[:, 0] * 68.0, 113 + (6.6 - p[:, 2]) * 68.0), bottom=lambda p: (1000 + p[:, 0] * 68.3, 80 + (6.6 - p[:, 2]) * 68.3),
            front=lambda p: (1000 + p[:, 0] * 68.0, 645 - p[:, 1] * 68.0), rear=lambda p: (1000 - p[:, 0] * 68.0, 645 - p[:, 1] * 68.0)),
    s9=dict(side=lambda p: (1925 - (5.1 - p[:, 2]) * 171.9, 604.5 - p[:, 1] * 171.9), top=lambda p: (1000 - p[:, 0] * 92.3, 95 + (5.1 - p[:, 2]) * 92.3), bottom=lambda p: (1000 + p[:, 0] * 94.6, 80 + (5.1 - p[:, 2]) * 94.6),
            front=lambda p: (1000 + p[:, 0] * 92.0, 600 - p[:, 1] * 92.0), rear=lambda p: (1000 - p[:, 0] * 92.0, 600 - p[:, 1] * 92.0)))
COL = [(40, 40, 255), (0, 200, 0), (255, 200, 0), (255, 0, 255), (0, 200, 255)]


def main():
    ref, out, parts, views = sys.argv[1], sys.argv[2], sys.argv[3].split(','), sys.argv[4].split(',')
    pose = json.loads(sys.argv[5]) if len(sys.argv) > 5 else {}
    o = rig.pose(**pose)
    bags = []
    for n in parts:
        b = hold.Hold()
        importlib.import_module('%s_%s' % (form.KIND, n)).build(b)
        bags.append(b)
    ims = []
    for v in views:
        f = VIEW[form.KIND][v]
        im = cv2.imread('%s/%s_%s.png' % (ref, form.KIND, v))
        for n, b in enumerate(bags):
            groups = {}
            for it in b.items:
                if it['mat'] in ('gap', 'skin_rivet', 'wing_rivet', 'steel_dark'):
                    continue
                groups.setdefault((it['skin'] or it['mat'], it['bone'][:5]), []).append(it)
            for k, its in groups.items():
                m = np.zeros(im.shape[:2], np.uint8)
                for it in its:
                    co = rig.world(it['p'].co, it['bone'], o)
                    q = np.round(np.stack(f(co), 1) * 16).astype(np.int32)
                    for fc in it['p'].faces:
                        cv2.fillConvexPoly(m, q[list(fc)], 255, cv2.LINE_8, 4)
                cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
                cv2.drawContours(im, cs, -1, COL[n % len(COL)], 1)
        ims.append(im)
    for v, im in zip(views, ims):
        cv2.imwrite(out[:-4] + '_%s.png' % v, im)


if __name__ == '__main__':
    main()
