"""옷과 장비를 다 걸친 병사를 블렌더로 찍어 봅니다: python dressview.py 나올곳.jpg <사람> <차림: helmet,mags ...|-> [보는 곳 ...]"""
import os
import sys
import look
import cv2
import suit
import views

views.COL.update(camo=(.105, .115, .08), webcamo=(.09, .10, .07), web=(.13, .12, .08), strap=(.05, .055, .04), mesh=(.10, .10, .08), shirt=(.05, .055, .05), lining=(.03, .03, .03), zip=(.05, .05, .045), red=(.38, .02, .02), leather=(.016, .015, .014), sole=(.012, .012, .012),
                 lace=(.012, .012, .012), rubber=(.014, .014, .014), glove=(.03, .03, .032), plastic=(.03, .034, .026), black=(.012, .012, .013), brass=(.42, .30, .12), snap=(.03, .03, .03), lcd=(.10, .12, .10), lens=(.02, .015, .012), lash=(.01, .01, .01), skin=(.44, .27, .19), eye=(.6, .6, .58),
                 rig=(.115, .088, .052), scarf=(.085, .080, .055), cap=(.075, .080, .048), gold=(.55, .38, .12), veil=(.12, .11, .06))
for m in ('camo', 'webcamo', 'web', 'strap', 'mesh', 'shirt', 'rig', 'scarf', 'cap', 'veil', 'glove'):
    views.ROUGH[m] = .95
views.EYES.update({'f': ((0.7, 1.35, 3.1), (0, .93, .08), 50), 's': ((3.1, 1.25, .5), (0, .93, .08), 50), 'b': ((-1.2, 1.4, -2.8), (0, .93, .08), 50), 'r': ((-3.0, 1.2, .9), (0, .93, .08), 50),
                   'head': ((0.28, 1.72, .95), (-0.03, 1.66, .10), 60), 'heads': ((0.95, 1.72, .25), (-0.03, 1.66, .08), 60), 'headb': ((-0.55, 1.80, -.80), (-0.03, 1.64, .05), 60), 'chest': ((0.45, 1.30, 1.55), (0.0, 1.16, .10), 55), 'back': ((-0.5, 1.45, -1.60), (0.0, 1.18, -.05), 55), 'side': ((-1.6, 1.25, .35), (0, 1.12, .05), 55),
                   'boots': ((0.75, .55, 1.15), (0.02, .16, .08), 55)})

if __name__ == '__main__':
    out, who, parts = sys.argv[1:4]
    on = [suit.PART.index(p) for p in parts.split(',') if p != '-'] + [0]
    D = suit.dressed(who + '_ready')
    it = [dict(p=i['p'], mat=i['mat'], bone='base') for i in D.items if i['part'] in on]
    views.shoot(it, out + '.png', sys.argv[4:] or ['f', 's', 'b', 'r'], None, 620, 760, 14)
    cv2.imwrite(out, cv2.imread(out + '.png'), [1, 88])
    os.remove(out + '.png')
