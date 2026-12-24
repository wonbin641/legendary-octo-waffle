"""다 걸친 군인을 찍어 봅니다: python soldierview.py 나올곳.jpg aim,radio [gun] [보는 곳 ...]"""
import os
import sys
import numpy as np
import cv2
import dressview
import gear
import poses
import rig
import views
from kit import Bag, Piece

views.COL.update({'camo': (.085, .088, .062), 'web': (.070, .085, .035), 'webcamo': (.060, .066, .044), 'zip': (.02, .02, .02), 'snap': (.05, .055, .04), 'plastic': (.018, .018, .019), 'mesh': (.05, .055, .04), 'strap': (.080, .090, .040),
                  'shirt': (.030, .032, .028), 'lining': (.02, .022, .018), 'blue': (.02, .09, .42), 'brass': (.45, .30, .10), 'frame': (.03, .02, .035), 'glass': (.5, .5, .6), 'glove': (.018, .018, .02), 'glove2': (.36, .37, .38), 'leather': (.016, .015, .015),
                  'sole': (.014, .014, .014), 'lace': (.012, .012, .012), 'lcd': (.16, .19, .15), 'olive': (.110, .125, .060), 'skin': (.46, .30, .21), 'eye': (.6, .6, .6)})
views.ROUGH.update({'camo': .95, 'web': .85, 'webcamo': .95, 'mesh': .95, 'strap': .85, 'shirt': .95, 'glove': .8, 'glove2': .85, 'leather': .38, 'sole': .8, 'skin': .5, 'lining': .95, 'olive': .6, 'rubber': .7})
views.EYES.update({'f1': ((1.02, 1.42, .55), (.16, 1.12, -.10), 50), 'f2': ((.20, 1.72, .85), (.50, 1.38, -.70), 50), 'f3': ((1.35, 1.65, .10), (.52, 1.42, -.72), 50), 'bt': ((1.25, .55, .95), (.42, .14, .16), 50), 'bk': ((1.3, 1.5, -2.1), (.35, 1.05, -.55), 50),
                   'v1': ((.65, 1.35, .75), (.55, 1.15, -.70), 45), 'v2': ((1.55, 1.05, .15), (.30, .90, -.18), 45), 'full': ((2.35, 1.45, 1.95), (.22, .88, -.30), 40), 'all4': ((-1.9, 1.5, 2.0), (.22, .88, -.30), 40)})


def items(name):
    D = gear.build(name)
    o = [i for i in D.items if i['mat'] != 'glass']
    V, F = D.V, D.bodyF
    y = V[F][:, :, 1].mean(1)
    top = (y > D.L.neck[1] - 0.07) & (np.abs(V[F][:, :, 0]).max(1) < 0.16)
    keep = [F[top]]
    if D.who == 'helper':
        keep += [gear.hand_faces(D, e, 0.075) for e in ('.L', '.R')]
    x, f, w = gear.compact(V, np.vstack(keep).tolist(), D.X)
    x, f, w = gear.subdivide(x, f, w, 1)
    D.skin(Piece(x, f, 80), 'skin', w, 'skin')
    return D.items[:0] + o + D.items[-1:]


if __name__ == '__main__':
    it = []
    for n in sys.argv[2].split(','):
        it += items(n)
    v = sys.argv[3:]
    if 'gun' in v:
        import launcher
        b = Bag()
        launcher.build(b)
        it += b.items
        v.remove('gun')
    views.shoot(it, sys.argv[1] + '.png', v, rig.pose(0, poses.E0), 760, 760, 16)
    cv2.imwrite(sys.argv[1], cv2.imread(sys.argv[1] + '.png'), [1, 88])
    os.remove(sys.argv[1] + '.png')
