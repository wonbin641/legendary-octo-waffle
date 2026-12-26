"""부품 목록과 뼈: 저마다의 파일(trunk, legs, arms, head)이 @part로 부품을 더해요."""
from kit import *
# what it is made of
WHITE, METAL, DARK, STEEL, RUBBER, GLOW, BRIGHT = range(7)
# the bones: the middle's five, then the left's nine (the right's are 9 on)
PELVIS, CHEST, NECK, HEAD, _FREE = range(5)
PAD, UARM, FARM, HAND, THIGH, KNEE, SHIN, FOOT, TOE = range(5, 14); NB = 23
PARTS = []
def part(name, mat, bone, lo, hi, h=1.0, centre=False, dens=1.0, lod=9, tag=None):
    """a piece: what it is made of, the bone it goes with (or two: (a, b, how much b's), or (a, b, 'y', where all a's, where all b's)), the box it lies in,
    or ('piston', a's place, a, b's place, b, how far along it parts): a tube that stays with a and a rod that stays with b, always in line),
    how fine to look (px); centre: it stands across the middle (built for x over 0, cut there); dens: how fine its picture; lod: the coarsest level it is still drawn in"""
    def put(f): PARTS.append(dict(name=name, mat=mat, bone=bone, lo=np.array(lo, float), hi=np.array(hi, float), h=h, centre=centre, dens=dens, lod=lod, f=f, tag=tag)); return f
    return put
def slope_at(f, c, e=0.5):
    p = np.array([c], F); g = np.zeros(3)
    for i in range(3): d = np.zeros(3, F); d[i] = e; g[i] = float(f(p + d)[0] - f(p - d)[0]) / (2 * e)
    return unit(g)
def tube(p, path, r, rib=0.0, every=5.0):
    """a hose along a path of points, ribbed"""
    P = np.asarray(path, F); best = np.full(len(p), 1e9, F); at = np.zeros(len(p), F); s = 0.0
    for a, b in zip(P, P[1:]):
        d = b - a; l = float(np.linalg.norm(d)); t = np.clip(((p - a) @ d) / (l * l), 0, 1); q = ((p - a - t[:, None] * d) ** 2).sum(1); w = q < best; best = np.where(w, q, best); at = np.where(w, s + t * l, at); s += l
    return np.sqrt(best) - r + (rib * np.cos(at * 2 * math.pi / every) if rib else 0.0)
