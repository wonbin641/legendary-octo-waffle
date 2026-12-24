"""옷을 입은 몸을 찍어 봅니다: python dressview.py 나올곳.jpg cut gunner | wear aim [보는 곳 ...]"""
import os
import sys
import numpy as np
import cv2
import cloth
import crewview
import form
import hands
import man
import poses
import rig
import uniform
import views
from kit import Bag, Piece

views.ROUGH = {'jacket': .95, 'pants': .95}
views.COL['jacket'] = (.105, .115, .075)
views.ROUGH['vest'] = .95
views.COL['vest'] = (.16, .13, .085)
views.COL['pants'] = (.095, .100, .070)
views.EYES.update({'rf': ((0.6, 1.25, 3.0), (0, .95, 0), 45), 'rs': ((3.0, 1.2, .3), (0, .95, 0), 45), 'rb': ((-.8, 1.3, -2.9), (0, .95, 0), 45),
                   'a1': ((1.75, 1.35, 1.35), (.16, .82, -.12), 45), 'a2': ((1.9, 1.3, -.9), (.16, .85, -.15), 45), 'a3': ((-1.5, 1.4, -1.5), (.16, .85, -.15), 45), 'a4': ((-1.2, 1.25, 1.6), (.12, .8, -.1), 45),
                   'h1': ((1.55, 1.35, 1.15), (.45, 1.02, -.80), 45), 'h2': ((2.7, 1.3, -1.2), (.45, 1.02, -.85), 45), 'h3': ((-.9, 1.5, -2.4), (.45, 1.02, -.85), 45), 'h4': ((-.6, 1.4, 1.1), (.42, 1.0, -.8), 45)})


def dressed(name):
    who = 'gunner' if name == 'aim' else 'helper'
    o = []
    for w, c in (('trousers', 'pants'), ('jacket', 'jacket'), ('vest', 'vest')):
        if os.path.exists(uniform.file(name, w)):
            F = np.load(uniform.file(who, w + '_cut'))['F']
            o.append(dict(p=Piece(np.load(uniform.file(name, w))['x'], F.tolist(), 180), mat=c, bone='base'))
    ps, G = hands.load(name)
    F = man.read()[2][man.read()[4]['body']]
    o.append(dict(p=Piece(ps.m.skin(G), [tuple(dict.fromkeys(f)) for f in F.tolist()], 80), mat='skin', bone='base'))
    return o


if __name__ == '__main__':
    out, what, name = sys.argv[1:4]
    it = []
    if what == 'cut':
        for w, c in (('trousers', 'pants'), ('jacket', 'jacket'), ('vest', 'vest')):
            d = np.load(uniform.file(name, w + '_cut'))
            it.append(dict(p=Piece(d['V'], d['F'].tolist(), 180), mat=c, bone='base'))
        m = man.Man(name)
        F = man.read()[2][man.read()[4]['body']]
        it.append(dict(p=Piece(m.V, [tuple(dict.fromkeys(f)) for f in F.tolist()], 80), mat='skin', bone='base'))
    else:
        for n in name.split(','):
            it += dressed(n)
        if 'gun' in sys.argv:
            b = Bag()
            import launcher
            launcher.build(b)
            it += b.items
    v = [a for a in sys.argv[4:] if a != 'gun']
    views.shoot(it, out + '.png', v or ['rf', 'rs', 'rb'], rig.pose(0, poses.E0), 620, 760, 14)
    cv2.imwrite(out, cv2.imread(out + '.png'), [1, 88])
    os.remove(out + '.png')
