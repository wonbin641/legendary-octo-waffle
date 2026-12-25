"""짓는 중의 병사를 블렌더로 찍어 봅니다(목 위를 뺀 회색 마네킹이나, 옷을 입힌 모습): python view.py 나올곳.jpg <사람> pose|wear [보는 곳 ...]"""
import os
import sys
import look
import cv2
import numpy as np
import hands
import man
import poses
import uniform
import views
from kit import Piece

views.COL.update(skin=(.30, .32, .34), pants=(.085, .092, .066), jacket=(.105, .115, .08), vest=(.14, .125, .085), bar=(.02, .02, .022))
views.ROUGH.update(pants=.95, jacket=.95, vest=.95)
views.EYES.update({'f': ((0.7, 1.35, 3.1), (0, .93, .08), 50), 's': ((3.1, 1.25, .5), (0, .93, .08), 50), 'b': ((-1.2, 1.4, -2.8), (0, .93, .08), 50), 'r': ((-3.0, 1.2, .9), (0, .93, .08), 50),
                   'hands': ((0.35, 1.62, 1.35), (0.0, 1.20, .32), 62), 'handr': ((-1.05, 1.30, .85), (-0.02, 1.20, .30), 62), 'low': ((0.55, 0.85, 1.20), (0.0, 1.20, .32), 62)})


def rods(m):
    from kit import cyl
    g, R = look.rifle(m)
    k = m.height / 1.727
    S = R @ np.stack([np.array([1.0, 0, 0]), look.haft(), np.cross([1.0, 0, 0], look.haft())], 1)
    a = cyl(0.0170, 0.11, 'y')
    b = cyl(0.0255, 0.62, 'z')
    return [dict(p=Piece(a.co @ S.T + g, a.faces, 40), mat='bar', bone='base'), dict(p=Piece(b.co @ R.T + g + R @ (look.HOLD * [1, 1, k] - [0, 0, 0.12]), b.faces, 40), mat='bar', bone='base')]


if __name__ == '__main__':
    out, who, what = sys.argv[1:4]
    n = who + '_ready'
    ps, G = hands.load(n)
    F = man.read()[2][man.read()[4]['body']]
    V = ps.m.skin(G)
    cut = ps.m.V[:, 1] > ps.m.H[ps.m.i['neck02']][1]
    it = [dict(p=Piece(V, [tuple(dict.fromkeys(f)) for f in F.tolist() if not cut[f].any()], 80), mat='skin', bone='base')] + rods(ps.m)
    if what == 'wear':
        for w, c in (('trousers', 'pants'), ('jacket', 'jacket'), ('vest', 'vest')):
            if os.path.exists(uniform.file(n, w)):
                it.append(dict(p=Piece(np.load(uniform.file(n, w))['x'], np.load(uniform.file(who, w + '_cut'))['F'].tolist(), 180), mat=c, bone='base'))
    views.shoot(it, out + '.png', sys.argv[4:] or ['f', 's', 'b'], None, 560, 720, 12)
    cv2.imwrite(out, cv2.imread(out + '.png'), [1, 88])
    os.remove(out + '.png')
