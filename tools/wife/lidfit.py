"""The edges of her lids as the eye's shader needs them (it shades the ball where the lids are): fourth powers of the way across, millimetres up
   from the eye's centre, written into wife_art.gd with where the eye is and how big. python lidfit.py <wife_art.gd>"""
import sys, re, numpy as np, lash as LA, looks as LO, whole as WH
from place import *
def fit():
    S, PL, F, U = WH.matrix(2); X = np.load(W + 'whole2.npz')['X'].astype(float); z = np.load(W + 'head4.npz'); c = z['eye'].astype(float); o = {}
    for up in (True, False): _, E_ = LA.edge(X, PL.tocsr(), LO.MF, 1, c, up); a, y = (E_[:, 0] - c[0]) * 100, (E_[:, 1] - c[1]) * 1000; q = np.polyfit(a, y, 4); o['ul'[not up]] = q; print('upper' if up else 'lower', 'from %.2f to %.2f cm, most %.1f least %.1f mm, off by at most %.2f mm' % (a.min(), a.max(), y.max(), y.min(), np.abs(np.polyval(q, a) - y).max()))
    return c, float(z['rb']), o
if __name__ == '__main__':
    c, rb, o = fit(); p = sys.argv[1]; s = open(p).read(); K = 25.5; n = lambda v: ('%.3f' % abs(v)); pol = lambda q: '(((%s%s * a %s %s) * a %s %s) * a %s %s) * a %s %s' % ('-' if q[0] < 0 else '', n(q[0]), '-+'[q[1] >= 0], n(q[1]), '-+'[q[2] >= 0], n(q[2]), '-+'[q[3] >= 0], n(q[3]), '-+'[q[4] >= 0], n(q[4]))
    s, k1 = re.subn(r'const vec3 EYE = vec3\([^)]*\); const float RB = [\d.]+;', 'const vec3 EYE = vec3(%.5f, %.5f, %.5f); const float RB = %.6f;' % (c[0] * K, (c[1] + .8712) * K, c[2] * K, rb * K), s); s, k2 = re.subn(r'float up = \(\(\(.*?; float lo = \(\(\(.*?; up \+=', lambda _: 'float up = %s; float lo = %s; up +=' % (pol(o['u']), pol(o['l'])), s); assert (k1, k2) == (1, 1), (k1, k2); open(p, 'w').write(s); print(re.search(r'const vec3 EYE.*?;.*?;', s).group(0)); print(re.search(r'float up = \(\(\(.*?; float lo.*?;', s).group(0))
