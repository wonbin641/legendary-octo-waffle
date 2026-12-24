"""두 드론이 함께 쓰는 작은 것들: 바퀴, 안테나, 방전침, 등, 렌즈."""
import math
import numpy as np
from hold import *

REST = np.eye(3)


def tyre(r, w, hub, n=72, grooves=4):
    """바퀴 고무: x축으로 도는 통. 옆은 둥글고 바닥에는 둘레 홈."""
    k = 26
    sec = [(math.copysign(abs(math.cos(math.pi * i / k)) ** 0.72, -math.cos(math.pi * i / k)) * w / 2, hub + (r - hub) * math.sin(math.pi * i / k) ** 0.58) for i in range(k + 1)]
    out = [(-w * 0.32, hub - r * 0.03), (-w * 0.42, hub - r * 0.01)] + sec[1:-1] + [(w * 0.42, hub - r * 0.01), (w * 0.32, hub - r * 0.03)]
    x, y = np.array(out).T
    top = [i for i in range(len(out)) if abs(x[i]) < w * 0.40 and y[i] > hub + (r - hub) * 0.7]
    f = lambda q: float(np.interp(q, x[top], y[top]))
    gs = [w * 0.60 * (i / (grooves - 1) - 0.5) for i in range(grooves)]
    g, d = w * 0.017, r * 0.013
    pts = [(q + a, b) for q in gs for a, b in ((-g, 0.0), (-g * 0.62, -d), (g * 0.62, -d), (g, 0.0))] + [(x[i], 0.0) for i in top if all(abs(x[i] - q) > g * 1.6 for q in gs)]
    fin = out[:top[0]] + [(q, f(q) + e) for q, e in sorted(pts)] + out[top[-1] + 1:]
    return lathe([(q, a) for a, q in fin], n, 'x', smooth=34)


def ring_holes(b, c, r, n, size, x, mat, bone, both=True, turn=0.0):
    """축(x) 둘레에 고르게 놓인 어두운 긴 구멍: 자리 r, 크기 size(지름 방향, 둘레 방향)."""
    p = prism(slot2(*size), 0.004, b=0.0008)
    p.co = np.column_stack([p.co[:, 2], p.co[:, 0], p.co[:, 1]])         # (x로 얇고, y가 지름 방향)
    for i in range(n):
        q = p.copy()
        q.co = (q.co + [x, r, 0]) @ rot('x', turn + 360.0 * i / n).T + c
        (b.both if both else b.add)(q, mat, bone, 'hole%d%s' % (round(r * 1e4), mat))


def blade(root, up, back, chord, tip, h, sweep, t=0.10, n=22, k=5, tipr=0.25):
    """뒤로 누운 칼날 안테나나 작은 지느러미: 뿌리 앞점 root에서 up 쪽으로 높이 h, 코드 chord -> tip, 앞전이 sweep만큼 물러남."""
    up, back = unit(up), unit(back)
    side = np.cross(back, up)
    a = np.linspace(0, 2 * math.pi, n + 1)[:-1]
    c = (1 - np.cos(a)) / 2
    y = np.sign(np.sin(a)) * form.naca(c)
    R = []
    for s in np.concatenate([np.linspace(0, 1, k), [1.0]])[: k + 1]:
        e = min(1.0, (1 - s) / 0.12) if s > 0.88 else 1.0
        q = chord + (tip - chord) * s
        cut = tipr * q * (1 - math.sqrt(max(0.0, 1 - (1 - e) ** 2)))
        R.append(np.array(root) + up * h * s + np.outer(sweep * s + cut + c * (q - cut * 1.3), back) + np.outer(y * t * q * max(0.12, e ** 0.5), side))
    return loft(R[:-1], smooth=45)


def tee(b, c, up, back, h, chord, plate, mat='white', bone='body', base=True, lean=0.10, both=False):
    """T자 안테나: 뒤로 누운 기둥 위의 넓적한 판. plate: (길이, 너비, 두께)."""
    up, back = unit(up), unit(back)
    side = np.cross(back, up)
    c = np.array(c, float)
    F = np.stack([side, up, back], 1)
    put = b.both if both else b.add
    put(blade(c - up * 0.01, up, back, chord, chord * 0.86, h + 0.012, -lean, 0.12, tipr=0.02), mat, bone)
    l, w, t = plate
    p = prism(rrect(w, l, min(w, l) * 0.24, 6), t, b=t * 0.38, seg=1)
    p.co = np.stack([p.co[:, 0], p.co[:, 2], p.co[:, 1]], 1)
    p.faces = [f[::-1] for f in p.faces]
    put(p.mat3(F).at(*(c + up * h + back * (chord * 0.43 - lean))), mat, bone)
    if base:
        q = prism(rrect(chord * 0.42, chord * 1.25, chord * 0.14, 5), 0.010, b=0.003)
        q.co = np.stack([q.co[:, 0], q.co[:, 2], q.co[:, 1]], 1)
        q.faces = [f[::-1] for f in q.faces]
        put(q.mat3(F).at(*(c + up * 0.003 + back * chord * 0.5)), mat, bone)


def dome(b, f, u, v, r, h, mat='white', bone='body', both=False, flange=True, n=28):
    """겉면 f의 자리에 얹은 둥근 안테나."""
    p, q = f(np.array([u]), np.array([v]), 0.0)[0], normal(f, np.array([u]), np.array([v]))[0]
    pr = [(r * math.cos(a), h * math.sin(a)) for a in np.linspace(0, math.pi / 2, 9)]
    if flange:
        pr = [(r * 1.22, -0.004), (r * 1.22, 0.003), (r * 1.16, 0.005), (r * 1.02, 0.005)] + pr
    (b.both if both else b.add)(lathe([(max(a, 0.0) if a > 1e-6 else 0.0, z) for a, z in pr], n, smooth=48).mat3(look(q)).at(*p), mat, bone)


def wick(b, p, d, l=0.17, bone='wing_l', mat='black', both=True):
    """뒷전의 방전침: 짧은 받침과 가는 침."""
    d = unit(d)
    p = np.array(p, float)
    (b.both if both else b.add)(lathe([(0.0, -0.030), (0.0075, -0.028), (0.0075, 0.012), (0.0045, 0.030), (0.0042, 0.034), (0.0030, 0.036), (0.0024, l), (0.0, l + 0.002)], 10, smooth=40).mat3(look(d)).at(*p), mat, bone, 'wick%d' % round(l * 1e3))


def lens(b, c, n, r, bone='body', rings=((1.0, 0.0), (0.86, 0.010), (0.62, 0.018)), mat='paint', glass='lens'):
    """둥근 창이 달린 단: 바깥 테에서 안으로 계단을 이루고 가운데가 유리."""
    F = look(unit(n))
    pr = [(r, -0.02)]
    for k, h in rings:
        pr += [(r * k, h + 0.006), (r * k - 0.004, h + 0.010)]
    k, h = rings[-1]
    q = r * k - 0.004
    pr += [(q * 0.80, h + 0.011), (q * 0.77, h + 0.006), (q * 0.75, h - 0.010)]
    b.add(lathe(pr, 56, smooth=30).mat3(F).at(*c), mat, bone)
    b.add(lathe([(q * 0.76, h - 0.006), (q * 0.60, h + 0.001), (q * 0.32, h + 0.006), (0.0, h + 0.0075)], 44, smooth=70).mat3(F).at(*c), glass, bone)
    b.add(lathe([(q * 0.34, h + 0.0062), (q * 0.30, h + 0.0086), (0.0, h + 0.0092)], 32, smooth=40).mat3(F).at(*c), 'black', bone)


def lamp(b, p, size, mat, bone):
    """날개 끝의 등 같은 둥근 유리."""
    q = ball(1.0, 20, 12)
    q.co = q.co * np.array(size)
    b.add(q.at(*p), mat, bone, 'lamp%s' % mat)


def hinge_row(b, f, xs, c0, c1, w, bone, mat, h=0.006):
    """조종면의 경첩 자리를 덮는 작은 판(코드 비율 c0..c1)."""
    for x in xs:
        patch(b, f, oval(x, (c0 + c1) / 2, w / 2, (c1 - c0) / 2, 5.0, 24), h=h, mat=mat, bone=bone, gap=0.0)


def along(a, b, prof, n=24, sm=35, up=(0, 0, 1)):
    """a에서 b 쪽으로 놓은 돌림 모양: prof는 (반지름, a에서의 거리)."""
    return lathe(prof, n, smooth=sm).aim(a, b, up)


def wheel(b, c, r, w, hub, bone, both, holes=12):
    """바퀴: 고무, 밝은 바큇살 원판(긴 구멍 여럿), 가운데 뚜껑."""
    put = b.both if both else b.add
    put(tyre(r, w, hub, 80, 4 if both else 3).at(*c), 'tyre', bone)
    for x, q in ((w / 2 - 0.004, hub + (r - hub) * 0.34), (w / 2 - 0.010, hub + (r - hub) * 0.62)):
        for s in (1, -1):
            put(torus(q, r * 0.008, 'x', 72, 6).at(*(np.array(c) + [x * s, 0, 0])), 'tyre', bone, 'tl%d_%d' % (round(q * 1e4), round(r * 1e3)))
    k = w / 0.200
    pr = [(hub - 0.012, -0.090 * k), (hub + 0.004, -0.088 * k), (hub + 0.010, -0.080 * k), (hub + 0.004, -0.070 * k), (hub - 0.006, -0.060 * k), (hub - 0.010, 0.0), (hub - 0.006, 0.060 * k), (hub + 0.004, 0.071 * k), (hub + 0.010, 0.081 * k), (hub + 0.004, 0.090 * k),
          (hub - 0.010, 0.091 * k), (hub - 0.020, 0.084 * k), (hub - 0.028, 0.064 * k), (hub * 0.76, 0.056 * k), (hub * 0.50, 0.062 * k), (hub * 0.43, 0.066 * k), (hub * 0.40, 0.074 * k), (hub * 0.36, 0.078 * k), (hub * 0.18, 0.080 * k), (0.0, 0.080 * k)]
    put(lathe(pr, 72, 'x', smooth=34).at(*c), 'gear', bone)
    ring_holes(b, c, hub * 0.655, holes, (hub * 0.27, hub * 0.135), 0.0596 * k, 'dark', bone, both)
    for i in range(8 if both else 6):
        a = 2 * math.pi * (i + 0.5) / (8 if both else 6)
        p = hexbolt(hub * 0.035, hub * 0.030, False)
        for s in ((1, -1) if not both else (1,)):
            (b.both if both else b.add)(p.copy().mat3(look((s, 0, 0))).at(*(np.array(c) + [0.078 * k * s, hub * 0.28 * math.sin(a), hub * 0.28 * math.cos(a)])), 'steel', bone, 'hb%d%d' % (round(hub * 1e3), s))
    return pr


def scissor(b, a, q, w0, w1, t, mat, bone, both, up=(1, 0, 0), eye=0.020):
    """가위 모양 고리의 한쪽: a에서 q로 좁아지는 판과 양 끝의 귀."""
    put = b.both if both else b.add
    a, q = np.array(a, float), np.array(q, float)
    z = unit(q - a)
    L = np.linalg.norm(q - a)
    poly = round2([(-w0 / 2, 0), (w0 / 2, 0), (w1 / 2, L), (-w1 / 2, L)], 0.008, 3)
    p = prism(poly, t, b=0.003)
    x = unit(np.array(up, float) - z * (np.array(up, float) @ z))
    y = np.cross(z, x)
    p.co = p.co @ np.stack([x, z, -y], 1).T + a
    put(p, mat, bone)
    for c, w in ((a, w0), (q, w1)):
        put(cyl(eye * 0.62, w + 0.012, 'z', 0.002, 16).mat3(look(x)).at(*c), 'steel', bone)
