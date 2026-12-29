"""조각을 모으는 상자(AN-2 때 만든 ../an2/hold.py)에, 판 위에 놓는 법(Face, On)과 장갑차에 흔히 달리는 부속을 더한 것."""
import importlib.util
import math
import os
import sys
import numpy as np
import form                                  # (AN-2의 hold가 부르는 form도 이것)

sys.path.insert(0, os.path.join(form.HERE, '..', 'vulcan'))
sys.path.insert(0, form.HERE)                  # (이름이 같은 파일(turret, rig)은 이 폴더의 것이 먼저)
import kit
_lathe, _copy = kit.lathe, kit.Piece.copy


def lathe(prof, n=48, axis='z', close=False, a0=0.0, a1=360.0, smooth=35.0):
    """돌려 깎은 조각. 고리마다 점이 어디서 시작하는지를 적어 두어, 멀리서 쓸 단계를 고르게 나눠 다시 짓게 함(build.py의 Far)."""
    p = _lathe(prof, n, axis, close, a0, a1, smooth)
    if abs(a1 - a0) >= 359.9:
        m = [1 if r <= 1e-7 else n for r, _ in prof]
        p.turned = (n, bool(close), [int(v) for v in np.concatenate([[0], np.cumsum(m)[:-1]])], [k == 1 for k in m])
    return p


def _kept(p):
    q = _copy(p)
    if hasattr(p, 'turned'):
        q.turned = p.turned
    return q


kit.lathe, kit.Piece.copy = lathe, _kept        # (kit의 cyl과 ring도 이것을 부름. 모양을 바꾸는 함수는 새 조각을 내므로 저절로 빠짐)
from kit import *                            # noqa

_s = importlib.util.spec_from_file_location('an2_hold', os.path.join(form.HERE, '..', 'an2', 'hold.py'))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
sheet, weld, shell, solid, ribbon, hermite, unit, bar, superpts = (getattr(_m, n) for n in ('sheet', 'weld', 'shell', 'solid', 'ribbon', 'hermite', 'unit', 'bar', 'superpts'))
_rng = np.random.default_rng(18)


class Hold(_m.Hold):
    def add(self, p, mat='fit', bone='hull', share=None, tag='', uv=None, skin=None, sym=None):
        return super().add(p, mat, bone, share, tag, uv, skin, sym)

    def both(self, p, mat='fit', bone='hull', share=None, tag='', skin=None):
        return super().both(p, mat, bone, share, tag, skin)

    def many(self, p, places, mat='fit', bone='hull', share=None, tag='', skin=None):
        super().many(p, places, mat, bone, share, tag, skin)

    def same(self, ps, places, bones, key):
        """똑같은 덩어리(바퀴)를 여러 자리에: 그림 자리와 구운 그늘을 함께 씀. ps: [(조각, 재질)], places: [(자리, 뒤집을지)], bones: 자리마다의 뼈."""
        for p, mat in ps:
            _m.Hold.pairs += 1
            k = _m.Hold.pairs
            for (c, turned), bone in zip(places, bones):
                q = p.copy()
                q.co = q.co + np.array(c)
                if turned:
                    q = p.copy().mirror()
                    q.co = q.co + np.array(c) * [1, 1, 1]
                super().add(q, mat, bone, None, 'wheel', None, None, k)


# ================================================================ 판 위에 놓기
class Face:
    """평평한 겉면: 원점 o, 가로 X, 세로 Y(둘을 돌려 나온 Z가 겉을 봄)."""

    def __init__(self, o, X, Y):
        self.o, self.X, self.Y = (np.array(v, float) for v in (o, X, Y))
        self.X /= np.linalg.norm(self.X)
        self.Y /= np.linalg.norm(self.Y)
        self.Z = np.cross(self.X, self.Y)
        self.R = np.stack([self.X, self.Y, self.Z], 1)

    def pt(self, x, y, h=0.0):
        return self.o + self.X * x + self.Y * y + self.Z * h

    def put(self, p, x=0.0, y=0.0, h=0.0, turn=0.0):
        q = p.copy()
        if turn:
            q.rot('z', turn)
        q.co = q.co @ self.R.T + self.pt(x, y, h)
        return q


class On:
    """한 겉면 위에 부속을 놓는 손. both면 좌우 모두, bone은 붙는 뼈."""

    def __init__(self, b, f, bone='hull', both=False, mat='fit'):
        self.b, self.f, self.bone, self.two, self.mat = b, f, bone, both, mat

    def add(self, p, x=0.0, y=0.0, h=0.0, turn=0.0, mat=None, share=None, tag='', skin=None):
        q = self.f.put(p, x, y, h, turn)
        (self.b.both if self.two else self.b.add)(q, mat or self.mat, self.bone, share, tag, skin=skin)
        return q

    def set(self, ps, x=0.0, y=0.0, h=0.0, turn=0.0, share=None, mats=None):
        """[(조각, 재질이나 None)]을 한꺼번에. share를 주면 똑같은 것끼리 그림 자리를 나눠 씀."""
        for i, (p, m) in enumerate(ps):
            m = (mats or {}).get(m, m) or self.mat
            self.add(p, x, y, h, turn, m, '%s%d' % (share, i) if share else None)

    def bolts(self, pts, r=0.0095, h=0.007, mat=None, washer=True):
        """육각 볼트. h는 겉면에서 잰 머리의 끝(판 위에 앉으면 판의 두께까지 더한 값. 그보다 작으면 판 속에 묻힘)."""
        p = hexbolt(r, h, washer)
        for i, (x, y) in enumerate(pts):
            self.add(p, x, y, 0.0, (i * 37.0 + x * 911.0 + y * 577.0) % 60.0, mat, 'bolt%d_%d_%d' % (round(r * 1e4), round(h * 1e4), washer))

    def domes(self, pts, r=0.011, h=0.0065, mat=None, up=0.0):
        """둥근 머리 볼트. up은 그것이 앉는 판의 겉까지의 높이(볼트는 키 h가 판의 두께보다 커야 밖으로 나옴)."""
        p = lathe([(r * 1.28, 0.0), (r * 1.26, 0.0016), (r * 1.02, 0.0020), (r * 0.94, h * 0.62), (r * 0.62, h * 0.94), (0, h)], 12, smooth=60)
        for x, y in pts:
            self.add(p, x, y, up, 0.0, mat, 'dome%d_%d' % (round(r * 1e4), round(h * 1e4)))

    def plate(self, w, h, x, y, t=0.006, r=0.025, bolts=None, mat=None, inset=0.022, gap=0.004, turn=0.0, br=0.0085, dome=True, tag=''):
        """모서리가 둥근 덧판. bolts=(가로 수, 세로 수)면 둘레에 볼트."""
        self.add(prism(rrect(w, h, r), t, b=min(0.002, t * 0.4)), x, y, t / 2 - 0.0005, turn, mat, tag=tag)
        if gap:
            self.line(rrect(w + gap, h + gap, r + gap / 2), x, y, gap, turn=turn)
        if bolts:
            nx, ny = bolts
            a, c = w / 2 - inset, h / 2 - inset
            pts = [(-a + 2 * a * i / max(nx - 1, 1), s * c) for i in range(nx) for s in (-1, 1)] + [(s * a, -c + 2 * c * j / (ny - 1)) for j in range(1, ny - 1) for s in (-1, 1)]
            k = math.radians(turn)
            pts = [(x + u * math.cos(k) - v * math.sin(k), y + u * math.sin(k) + v * math.cos(k)) for u, v in pts]
            q = On(self.b, Face(self.f.pt(0, 0, t - 0.0008), self.f.X, self.f.Y), self.bone, self.two, self.mat)
            (q.domes if dome else q.bolts)(pts, br, br * 0.65, mat)

    def line(self, pts, x=0.0, y=0.0, w=0.004, h=0.0012, closed=True, turn=0.0, mat='gap'):
        """겉면에 그은 가는 틈."""
        k = math.radians(turn)
        q = np.array([self.f.pt(x + u * math.cos(k) - v * math.sin(k), y + u * math.sin(k) + v * math.cos(k)) for u, v in pts])
        p = ribbon(q, np.tile(self.f.Z, (len(q), 1)), w, h, closed)
        (self.b.both if self.two else self.b.add)(p, mat, self.bone, None, 'flat')

    def bead(self, pts, r=0.006, closed=False, h=0.0, mat='weld'):
        """용접한 자국(겉면 위의 길)."""
        q = [self.f.pt(x, y, h) for x, y in pts]
        p = bead(q, r, closed, self.f.Z)
        (self.b.both if self.two else self.b.add)(p, mat, self.bone, None, 'bead')


def bead(pts, r=0.006, closed=False, up=(0, 1, 0), step=0.018):
    """울퉁불퉁한 용접 줄. pts는 차의 좌표."""
    P = [np.array(p, float) for p in pts] + ([np.array(pts[0], float)] if closed else [])
    out = []
    for a, b in zip(P, P[1:]):
        n = max(1, int(np.linalg.norm(b - a) / step))
        out += [a + (b - a) * i / n for i in range(n)]
    out = np.array(out if closed else out + [P[-1]])
    n = len(out)
    sc = 1.0 + _rng.uniform(-0.16, 0.16, n)
    return sweep(out, [(r * 1.25 * math.cos(a), r * 0.85 * math.sin(a)) for a in [2 * math.pi * i / 6 + 0.52 for i in range(6)]], closed, True, up, 70, list(sc))


# ================================================================ 부속 (z = 0이 닿는 면, +z가 겉)
def handle(l=0.13, h=0.040, r=0.006, feet=True, n=8, bend=0.018):
    """ㄷ자 손잡이."""
    ps = [(tube([(-l / 2, 0, -0.002), (-l / 2, 0, h), (l / 2, 0, h), (l / 2, 0, -0.002)], r, n, bend=bend), None)]
    if feet:
        ps += [(cyl(r * 2.0, 0.005, n=14, b=0.001).at(s * l / 2, 0, 0.0022), None) for s in (1, -1)]
    return ps


def loop(R=0.032, r=0.008, base=(0.075, 0.030)):
    """판에 세운 작은 고리."""
    a = np.linspace(-0.25, math.pi + 0.25, 13)
    pts = [(R * math.cos(t), 0, R * 0.62 + R * math.sin(t)) for t in a]
    ps = [(tube([(pts[0][0], 0, -0.002)] + pts + [(pts[-1][0], 0, -0.002)], r, 8, step=0.012), None)]
    if base:
        ps.append((box(base[0], base[1], 0.008, 0.0015).at(0, 0, 0.0035), None))
    return ps


def lifting(w=0.180, plate_h=0.165, up=0.205, t=0.034):
    """옆면의 들어 올리는 고리: 볼트 여섯으로 붙인 판과, 그 위로 솟은 두꺼운 고리. y가 위."""
    a = np.linspace(math.pi, 0, 15)
    c = up - w / 2
    poly = [(-w / 2, -0.012)] + [(w / 2 * math.cos(q), c + w / 2 * math.sin(q)) for q in a] + [(w / 2, -0.012)]
    ps = [(prism(poly, t, [disc2(0.043, 22, 0, c)], b=0.006, seg=1).at(0, 0, t / 2), None), (prism(rrect(w + 0.008, plate_h, 0.008), 0.020, b=0.003).at(0, -plate_h / 2, 0.0095), None)]
    for i in range(3):
        for s in (1, -1):
            ps.append((hexbolt(0.0135, 0.010).at(s * 0.062, -0.030 - i * 0.052, 0.0190), None))
    return ps


def latch(w=0.034, l=0.075):
    """걸쇠: 받침, 당기는 손잡이, 고리."""
    return [(box(w, l * 0.50, 0.007, 0.0012).at(0, l * 0.26, 0.003), None), (box(w * 0.72, l * 0.62, 0.006, 0.0014).rot('x', 6).at(0, l * 0.16, 0.0125), None), (cyl(0.0045, w * 0.95, 'x', 0.001, 10).at(0, l * 0.40, 0.010), None),
            (tube([(-w * 0.30, l * 0.10, 0.010), (-w * 0.30, -l * 0.34, 0.012), (w * 0.30, -l * 0.34, 0.012), (w * 0.30, l * 0.10, 0.010)], 0.0024, 6, bend=0.006), None), (box(w * 0.8, l * 0.24, 0.012, 0.002).at(0, -l * 0.36, 0.0055), None)]


def clasp(w=0.050, l=0.150):
    """두 판을 가로질러 잡는 걸쇠(y = 0이 틈): 위 판의 고리 받침, 틈을 건너는 네모 고리, 아래 판의 바탕과 젖히는 손잡이."""
    up, dn = l * 0.36, -l * 0.42
    ps = [(box(w, l * 0.24, 0.0070, 0.0015).at(0, up, 0.0030), None), (prism([(-w * 0.36, 0), (w * 0.36, 0), (w * 0.36, 0.010), (w * 0.24, 0.016), (-w * 0.24, 0.016), (-w * 0.36, 0.010)], l * 0.085, b=0.0015).rot('x', 90).at(0, up - l * 0.02, 0.0060), None)]
    ps += [(hexbolt(0.0052, 0.0040, False).at(e * w * 0.27, up + l * 0.075, 0.0062), None) for e in (1, -1)]
    ps += [(box(w * 0.92, l * 0.36, 0.0070, 0.0015).at(0, dn, 0.0030), None), (box(w * 0.52, l * 0.34, 0.0080, 0.0022).rot('x', -5).at(0, dn - l * 0.02, 0.0140), None), (box(w * 0.34, l * 0.10, 0.0060, 0.0018).at(0, dn - l * 0.20, 0.0120), None)]
    ps += [(cyl(0.0050, w * 0.98, 'x', 0.0012, 12).at(0, dn + l * 0.13, 0.0120), None)]
    r = [(-w * 0.40, dn + l * 0.13), (w * 0.40, dn + l * 0.13), (w * 0.40, up - l * 0.005), (-w * 0.40, up - l * 0.005)]
    ps.append((tube([(x, y, 0.0155) for x, y in r], 0.0032, 8, bend=0.007, closed=True), None))
    return ps


def tab(w=0.040, l=0.055, n=2, t=0.008, r=0.0052):
    """볼트로 붙인 작은 토막."""
    ps = [(box(w, l, t, 0.0018).at(0, 0, t / 2 - 0.0005), None)]
    L = max(w, l)
    for i in range(n):
        q = (i - (n - 1) / 2) * L * 0.52
        ps.append((hexbolt(r, r * 0.8, False).at(q if w >= l else 0, 0 if w >= l else q, t - 0.0006), None))
    return ps


def strap_hinge(l=0.16, w=0.050, t=0.010, barrel=0.012):
    """길쭉한 경첩: x쪽으로 뻗은 띠와 통."""
    return [(prism([(0, -w / 2), (l * 0.72, -w / 2), (l, -w * 0.26), (l, w * 0.26), (l * 0.72, w / 2), (0, w / 2)], t, b=0.002).at(0, 0, t / 2), None), (cyl(barrel, w * 1.7, 'y', 0.002, 16).at(-barrel * 0.6, 0, barrel * 0.8), None),
            (hexbolt(0.0075, 0.006).at(l * 0.42, 0, t - 0.0005), None), (hexbolt(0.0075, 0.006).at(l * 0.80, 0, t - 0.0005), None)]


def periscope(w=0.150, h=0.075, d=0.090, lean=12.0):
    """밖을 보는 유리창 상자: +y를 보는 어두운 유리."""
    x, y, z = w / 2, d / 2, h
    s = math.tan(math.radians(lean)) * h
    co = [(-x, -y, -0.004), (x, -y, -0.004), (x, y, -0.004), (-x, y, -0.004), (-x * 0.94, -y * 0.75, z), (x * 0.94, -y * 0.75, z), (x * 0.94, y - s, z), (-x * 0.94, y - s, z)]
    body = bevel(Piece(co, [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]), 0.004)
    f = Face((0, y - s * 0.5, h * 0.52), (-1, 0, 0), (0, -math.sin(math.radians(lean)), math.cos(math.radians(lean))))
    ps = [(body, None), (f.put(prism(rrect(w * 0.90, h * 0.76, 0.006), 0.010, [rrect(w * 0.76, h * 0.52, 0.004)], b=0.0015), 0, 0, 0.003), None), (f.put(box(w * 0.78, h * 0.54, 0.004, 0), 0, 0, 0.0005), 'periscope')]
    return ps


def eyebolt(R=0.020, r=0.005):
    return [(torus(R, r, 'y', 20, 8).at(0, 0, R + 0.012), None), (cyl(r * 1.5, 0.018, b=0.001, n=10).at(0, 0, 0.008), None), (hexbolt(r * 2.2, 0.006).at(0, 0, 0), None)]


def shackle(w=0.062, l=0.115, r=0.011):
    """고리쇠: 위의 핀에서 아래(-y)로 늘어진 U."""
    a = np.linspace(0, -math.pi, 11)
    c = -l + w / 2
    pts = [(w / 2, 0, 0), (w / 2, c * 0.6, 0)] + [(w / 2 * math.cos(t), c + w / 2 * math.sin(t), 0) for t in a] + [(-w / 2, c * 0.6, 0), (-w / 2, 0, 0)]
    return [(tube(pts, r, 10, step=0.012), None), (cyl(r * 0.95, w + 0.052, 'x', 0.002, 14), None)] + [(cyl(r * 1.75, 0.022, 'x', 0.003, 16).at(s * w / 2, 0, 0), None) for s in (1, -1)]


def cable(pts, r=0.006, n=8, step=0.02):
    return tube(pts, r, n, step)


def ringbolts(n, R, a0=0.0):
    return [(R * math.cos(math.radians(a0 + 360.0 * i / n)), R * math.sin(math.radians(a0 + 360.0 * i / n))) for i in range(n)]


def slab(poly, t, holes=(), b=0.003, seg=1):
    """앞면이 z = 0에 오는 판. 구멍이 제대로 뚫렸는지(메우기가 어긋나지 않았는지) 앞면의 넓이로 확인함."""
    p = prism(poly, t, holes, b, seg).at(0, 0, -t / 2)
    area = lambda q: 0.5 * abs(sum(q[i - 1][0] * q[i][1] - q[i][0] * q[i - 1][1] for i in range(len(q))))
    ring_ = lambda q: sum(math.hypot(q[i][0] - q[i - 1][0], q[i][1] - q[i - 1][1]) for i in range(len(q)))
    want = area(poly) - sum(area(h) for h in holes) - min(b, 0.45 * t) * sum(ring_(q) for q in [poly] + list(holes))      # (깎인 모서리만큼 좁음)
    got = 0.0
    for f in p.faces:
        q = p.co[list(f)]
        if abs(q[:, 2]).max() < 1e-5:
            got += area(q)
    assert abs(got - want) < 0.03 * want, '판이 잘못 메워짐: %.4f 대신 %.4f' % (want, got)
    return p


def tread(w, h, step=0.0):
    return None


def louvre(w, h, n, t=0.005, dep=0.030, lean=35.0, along='x', frame=0.016):
    """틀 안에 비스듬한 살 n개. 살은 along을 따라 길게, 겉이 z = 0."""
    ps = [(prism(rrect(w + frame * 2, h + frame * 2, 0.004), 0.018, [rrect(w, h, 0.002)], b=0.003).at(0, 0, 0.004), None)]
    if along == 'x':
        L, W = w, h
    else:
        L, W = h, w
    s = box(L + 0.004, t, dep, 0.0012).rot('x', lean)
    for i in range(n):
        q = s.copy().at(0, -W / 2 + W * (i + 0.5) / n, -0.006)
        if along != 'x':
            q.rot('z', 90)
        ps.append((q, None))
    return ps
