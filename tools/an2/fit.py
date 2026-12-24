"""주인의 그림에 모델의 윤곽을 겹쳐 보는 도구: python fit.py 그림폴더 나올곳.jpg [부분들]

그림마다 잰 배율과 기준점은 아래 VIEW에 있습니다(그림끼리 조금씩 달라서 옆모습을 기준으로 삼았음).
"""
import importlib
import math
import sys
import cv2
import numpy as np
import form
import rig
import hold

T = math.radians(9.0)


def side(p):
    u, v = (form.PROP - p[:, 2]) * 182.7, p[:, 1] * 182.7
    return np.stack([185 + u * math.cos(T) + v * math.sin(T), 695 + u * math.sin(T) - v * math.cos(T)], 1)


VIEW = dict(
    side=(side, lambda n: n[0]),
    top=(lambda p: np.stack([1288 - p[:, 0] * 106.6, 87 + (form.PROP - p[:, 2]) * 107.6], 1), lambda n: n[1]),
    bottom=(lambda p: np.stack([1288 + p[:, 0] * 116.7, 60 + (form.PROP - p[:, 2]) * 116.7], 1), lambda n: -n[1]),
    front=(lambda p: np.stack([1288 + p[:, 0] * 137.6, 560 - p[:, 1] * 137.6 - p[:, 2] * 0], 1), lambda n: n[2]))
COL = dict(body=(40, 40, 255), nose=(0, 160, 255), wings=(0, 255, 0), tail=(255, 0, 255), gear=(255, 200, 0), crew=(255, 255, 255))


def main():
    ref, out = sys.argv[1], sys.argv[2]
    parts = (sys.argv[3] if len(sys.argv) > 3 else 'body,nose,wings,tail,gear').split(',')
    views = (sys.argv[4] if len(sys.argv) > 4 else 'side,top').split(',')
    bags = {}
    for n in parts:
        b = hold.Hold()
        importlib.import_module(n).build(b)
        bags[n] = b
    ims = []
    for v in views:
        f = VIEW[v][0]
        im = cv2.imread('%s/%s.jpg' % (ref, v))
        for n, b in bags.items():
            groups = {}
            for it in b.items:
                k = 'big' if it['skin'] or it['mat'] in ('blue', 'tyre', 'olive_green', 'tstrut', 'mast', 'olive', 'pod') else None
                if k:
                    groups.setdefault((it['skin'] or it['mat'], it['bone'][:4]), []).append(it['p'])
            for k, ps in groups.items():
                m = np.zeros(im.shape[:2], np.uint8)
                for p in ps:
                    q = np.round(f(p.co) * 16).astype(np.int32)
                    for fc in p.faces:
                        cv2.fillConvexPoly(m, q[list(fc)], 255, cv2.LINE_8, 4)
                cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
                cv2.drawContours(im, cs, -1, COL[n], 2)
        ims.append(im)
    w = min(i.shape[1] for i in ims)
    cv2.imwrite(out, np.vstack([i[:, :w] for i in ims]), [1, 90])


if __name__ == '__main__':
    main()
