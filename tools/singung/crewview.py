"""자세를 잡은 두 몸과 신궁을 함께 찍어 봅니다: python crewview.py 나올곳.jpg radio|look [보는 곳 ...]"""
import sys
import numpy as np
import cv2
import form
import hands
import launcher
import man
import poses
import rig
import views
from kit import Bag, Piece

views.COL['skin'] = (.30, .32, .34)               # (옷 입히기 전의 마네킹)
views.COL['cloth'] = (.16, .17, .13)
views.EYES.update({'crew': ((2.3, 1.45, 1.75), (.12, .85, -.15), 40), 'crew2': ((2.6, 1.5, -1.5), (.12, .85, -.2), 40), 'side': ((3.4, 1.1, -.25), (0, .85, -.25), 45), 'gun': ((1.35, 1.35, .55), (.12, 1.0, -.10), 45), 'top': ((.6, 3.2, -.2), (.1, .8, -.2), 40), 'face': ((-.75, 1.42, .95), (.10, 1.02, .0), 50), 'hl': ((.75, 1.20, .85), (.20, 1.04, .30), 60), 'hr': ((-.65, 1.25, .75), (.05, 1.04, .30), 60), 'hs': ((1.0, 1.45, .25), (.30, 1.12, -.25), 60), 'hm': ((1.0, 1.60, .10), (.48, 1.55, -.72), 60), 'back': ((-1.7, 1.6, -1.7), (.1, .9, -.2), 45)})


def bodies(which):
    F = man.read()[2][man.read()[4]['body']]
    out = []
    for who, name in (('gunner', 'aim'), ('helper', which)):
        ps, G = hands.load(name)
        V = ps.m.skin(G)
        out.append(dict(p=Piece(V, [tuple(dict.fromkeys(f)) for f in F.tolist()], 80), mat='skin', bone='base'))
    return out


if __name__ == '__main__':
    b = Bag()
    launcher.build(b)
    views.shoot(b.items + bodies(sys.argv[2]), sys.argv[1] + '.png', sys.argv[3:] or ['crew', 'side', 'gun', 'top'], rig.pose(0, poses.E0), 640, 520, 12)
    a = cv2.imread(sys.argv[1] + '.png')
    cv2.imwrite(sys.argv[1], a, [1, 88])
    import os
    os.remove(sys.argv[1] + '.png')
