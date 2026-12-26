"""the control room, in the corridor's manner at five times its size: arches of dark metal across it, gold walls between them, a window
onto space across its far end, the gallery with its brass rails, the two stairs, the consoles. Its axes: x from the door's wall (0) to the
windows' (31), z from the north wall (-20.5) to the south (20.5), its floor at 0, its ceiling at 16 (the ship's 58, 0, -65). What you walk
on and into is Ship's: BRIDGE, UNDER and the boxes its build makes."""
from rooms import *

BX, BZ, BH, BC, GY = 31.0, 20.5, 16.0, 2.6, 7.0
S0, S1, SN = 6.0, 15.6, 16           # the stairs: from, to, steps
RUN, RISE = (S1 - S0) / SN, GY / SN
UX, UY, UK = 11.4, 3.8, 10           # the way under the north stair: from there on, its roof, its first step
GX = 26.0                            # the gallery's edge before the windows
ARCH = [0.32, 5.5, 10.7, 15.9, 21.1, 26.3, 30.66]
N_, S_, W_, E_ = ((0, 0, -BZ), (1, 0, 0)), ((0, 0, BZ), (-1, 0, 0)), ((0, 0, 0), (0, 0, -1)), ((BX, 0, 0), (0, 0, 1))

def arch(K, f, pts, sc=1.7, k=1.0, closed=False):
    """a rib round any outline in the plane of f, sc times the corridor's"""
    sec = RIB_SECTION if K.q == 2 else ([(-0.09, -0.235), (0.02, -0.235), (0.02, -RIB), (0.128, -RIB), (0.146, -0.152), (0.146, 0.152), (0.128, RIB), (0.02, RIB), (0.02, 0.235), (-0.09, 0.235)] if K.q == 1 else [(-0.09, -RIB), (0.146, -RIB), (0.146, RIB), (-0.09, RIB)])
    K.hoop(f, pts, [(a * sc, b * sc) for a, b in sec], FRAME, k=k, closed=closed); K.hoop(f, pts, [(a * sc, b * sc) for a, b in [(0.130, -0.017), (0.139, -0.011), (0.139, 0.011), (0.130, 0.017)]], BRASS, k=0.3, low=1, closed=closed)
def panels(K, f, c, u0, u1, rows, cols, d=-SKIN, mat=GOLD, g=0.012, b=0.012, gaps=()):
    """rows of panels, each cut into cols; gaps: (u0, v0, u1, v1) left bare"""
    for i, (v0, v1) in enumerate(rows):
        n = cols[i] if np.ndim(cols) else cols; w = (u1 - u0) / n
        for j in range(n):
            a, e = u0 + j * w, u0 + (j + 1) * w
            if any(a < q[2] - 0.01 and e > q[0] + 0.01 and v0 < q[3] - 0.01 and v1 > q[1] + 0.01 for q in gaps): continue
            K.plate(f, rrect(a + g, v0 + g, e - g, v1 - g, 0.03, 3), d, mat, d - 0.03, b, host=c)
def leathers(K, f, c, u0, u1, v0, v1, n, d=-SKIN):
    w = (u1 - u0) / n
    for i in range(n):
        a, e = u0 + i * w + 0.05, u0 + (i + 1) * w - 0.05
        K.rim(f, rrect(a, v0, e, v1, 0.09, 5), rrect(a + 0.045, v0 + 0.045, e - 0.045, v1 - 0.045, 0.06, 5), d + 0.035, FRAME, d, d - 0.01, 0.010, host=c); K.pad(f, a + 0.047, v0 + 0.047, e - 0.047, v1 - 0.047, d - 0.004, d + 0.03, LEATHER, 0.025, 0.06, 10, host=c, uv='unit', kind=1); handle(K, f, c, (a + e) / 2, v0 + 0.36, 0.5, d + 0.05)
def upright(K, f, c, u, v0, v1, w=0.09, d=0.02): K.bar(f, u - w / 2, v0, u + w / 2, v1, d + 0.02, SEAM, d, 0.008, 0.03, shed=0.8)
def skirt(K, f, c, u0, u1, light=True):   # the foot of a wall with no slope: a dark board and a line of light over it
    K.plate(f, rect(u0, 0.0, u1, 0.26), 0.02, FRAME, -0.06, 0.012, host=c)
    if light: K.bar(f, u0 + 0.1, 0.30, u1 - 0.1, 0.36, -0.005, GUIDE, -0.04, 0.006, 0.02, shed=1.4)

def b_shell(K):
    """the floor and the ceiling, the arches across"""
    f = flat(); c = K.field(f, 0.0, -BZ, BX, BZ); K.quad(f, 0.0, -BZ, BX, BZ, DARK, -0.014, host=c); r = 1.62
    xs = np.linspace(0.62, BX - 0.1, 11); zs = [-BZ + 0.1, -15.5, -12.3, -9.1, -5.9, -r - 0.03]; zs = zs + [r + 0.03] + [-z for z in zs[:-1][::-1]]
    for i in range(10):
        for j in range(len(zs) - 1):
            x0, x1, z0, z1 = xs[i], xs[i + 1], zs[j], zs[j + 1]
            if S0 < x1 and x0 < S1 - 0.2 and abs((z0 + z1) / 2) > 15.5:   # (under the stairs none, but for the way under the north one)
                if x0 < S0: x1 = S0
                elif z0 > 0 or x1 < UX: continue
                else: x0 = max(x0, UX)
            run = abs(z0 + z1) < 0.1; K.plate(f, rect(x0 + 0.006, -z1 + 0.006, x1 - 0.006, -z0 - 0.006), 0.0, RUNNER if run else FLOOR, -0.014, 0.005, host=c)
    for z in (-r - 0.015, r + 0.015, -12.3, 12.3): K.plate(f, rect(0.6, z - 0.012, BX - 0.1, z + 0.012), 0.0012, BRASS, -0.014, 0.002, host=c, low=1)
    n = 72 if K.q == 2 else 30
    for ro, wd, m in [(2.6, 0.05, BRASS), (2.35, 0.30, FRAME), (0.8, 0.04, BRASS)]: K.rim(f, disc(21.5, 0, ro, n), disc(21.5, 0, ro - wd, n), 0.003, m, 0.0, 0.0, 0.001, host=c, low=1)
    K.plate(f, rect(0.0, -5.6, 0.6, 5.6), 0.006, FRAME, -0.014, 0.004, host=c)
    # the ceiling: dark panels between the arches, four rows of long lights, pipes
    f = under((0, BH, 0)); e = BZ - BC; c = K.field(f, 0.0, -e, BX, e, 0.6); K.quad(f, 0.0, -e, BX, e, DARK, -0.06, host=c); rows = [-13.2, -4.6, 4.6, 13.2]
    for a, b in zip(ARCH[:-1], ARCH[1:]):
        a, b = a + 0.4, b - 0.4; zz = [-e + 0.05, -14.2, -12.2, -9.0, -5.6, -3.6, 0.0]; zz = zz + [-z for z in zz[:-1][::-1]]
        for j in range(len(zz) - 1): lit = any(zz[j] < r_ < zz[j + 1] for r_ in rows); K.plate(f, rect(a, zz[j] + 0.012, b, zz[j + 1] - 0.012), -0.03 if lit else 0.0, CEIL, -0.06, 0.012, host=c, tint=0.75 if lit else 1.0)
        for z in rows:
            K.rim(f, rrect(a + 0.15, z - 0.52, b - 0.15, z + 0.52, 0.2, 5), rrect(a + 0.36, z - 0.31, b - 0.36, z + 0.31, 0.10, 5), 0.10, FRAME, -0.03, -0.03, 0.02, host=c); K.bar(f, a + 0.38, z - 0.29, b - 0.38, z + 0.29, 0.13, STRIP, -0.03, 0.03, 0.09, sides=True)
    for z, r_, m in [(-7.6, 0.14, COPPER), (-7.15, 0.09, BRASS), (7.6, 0.14, COPPER), (7.15, 0.09, BRASS), (-0.5, 0.11, COPPER), (0.0, 0.17, BRASS), (0.5, 0.11, COPPER)]:
        K.rod((0.0, BH - 0.52, z), (BX, BH - 0.52, z), r_, m, 18, k=0.5, caps=False)
        for x in ARCH[1:-1]: K.lathe((x - 0.07, BH - 0.52, z), (1, 0, 0), [(r_ + 0.002, 0.0), (r_ + 0.03, 0.01), (r_ + 0.03, 0.13), (r_ + 0.002, 0.14)], FRAME, 18, low=1)
    for i, x in enumerate(ARCH):
        g = F((x, 0, 0), (0, 0, 1), (0, 1, 0)); g = F(g.o, -g.u, g.v) if g.n[0] < 0 else g; q = [(BZ, 0.0), (BZ, BH - BC), (BZ - BC, BH), (-BZ + BC, BH), (-BZ, BH - BC), (-BZ, 0.0)]; arch(K, F((x, 0, 0), (0, 0, -1), (0, 1, 0)), q, 1.7 if 0 < i < 6 else 1.5, 0.8)
def b_side(K, south):
    """the north or the south wall: before the stair, over it, under and over the gallery; its cut under the ceiling"""
    s = 1 if south else -1; o, al = S_ if south else N_; f = wall(o, al); U = lambda x: -x if south else x; t = BH - BC
    c = K.field(f, min(U(0), U(BX)), 0.0, max(U(0), U(BX)), t)
    for a, v, b, w in [(-BX, 0, 0, t)] if south else [(0, 0, 11.6, t), (15.4, 0, BX, t), (11.6, 3.4, 15.4, t)]: K.quad(f, a, v, b, w, DARK, -SKIN - 0.05, host=c)   # (the left door's opening left out)
    lining(K, f, min(U(0), U(BX)), max(U(0), U(BX)), c, BH, 0.02, BC, hole=True, gap=None if south else (11.3, 15.8), more=0.04)
    for i, (a, b) in enumerate(zip(ARCH[:-1], ARCH[1:])):
        a, b = a + 0.41, b - 0.41; u0, u1 = sorted([U(a), U(b)]); low = [(0.45, 1.262), (1.276, 3.5), (3.52, 6.5)] if i in (0, 3, 4, 5) else []; hi = [(6.52, 9.4), (9.42, t - 0.02)]; m = (u0 + u1) / 2
        gaps = []
        if i == 0: foot2(K, o, al, u0, u1); low[0] = (0.47, 1.262)
        elif i >= 3: skirt(K, f, c, u0, u1)
        if i in (1, 2): low = [(0.0, 6.5)] if south or i == 1 else [(3.9, 6.5)]
        panels(K, f, c, u0, u1, low + hi, 2, gaps=[(11.3, 0, 15.8, 3.85)] if not south and i == 2 else [])
        if i in (0, 3, 4, 5): rail(K, f, c, a=u0 - 0.05, b=u1 + 0.05, posts=np.linspace(u0 + 0.5, u1 - 0.5, 4))
        if i == 0: leathers(K, f, c, u0 + 0.2, u1 - 0.2, 1.46, 3.36, 2); louvre(K, f, c, m, 4.6, 1.9, 0.6, n=8)
        if i in (3, 4, 5): louvre(K, f, c, m, 5.2, 1.6, 0.5, n=7)
        if i in (1, 2): leathers(K, f, c, u0 + 0.2, u1 - 0.2, 9.75, 12.6, 2)
        if i in (0, 3): screen(K, f, c, m, 10.6, 2.5, 1.5, picture=2)
        if i in (4, 5): leathers(K, f, c, u0 + 0.2, u1 - 0.2, 10.0, 12.6, 2)
        if i in (1, 2) and (south or i == 1): louvre(K, f, c, m, 8.0, 1.6, 0.5, n=7)
        head2(K, o, al, u0, u1, 0, 0, BH, BC, 2)
    for x in ARCH[1:-1]:
        for v0, v1 in ([(8.0, 12.9)] if x < S1 - 0.1 else [(1.4, 5.9), (8.4, 12.9)]): upright(K, F(f.at(U(x), 0, 0.235), f.u, f.v), c, 0.0, v0, v1, 0.10, 0.0)

def b_west(K):
    """the door's wall: the door's great frame, the board high over it"""
    f = wall(*W_); c = K.field(f, -BZ, 0.0, BZ, BH)
    for a, v, b, w in [(-BZ, 0, -5, BH), (5, 0, BZ, BH), (-5, 6, 5, BH)]: K.quad(f, a, v, b, w, DARK, -SKIN - 0.05, host=c)
    lining(K, f, -BZ, BZ, c, BH, 0.02, 0.02, hole=True, gap=(-5.0, 5.0), more=0.04)
    r = [(0.47, 1.262), (1.276, 3.5), (3.52, 6.5), (6.52, 9.4), (9.42, 12.3), (12.32, BH - 0.3)]
    for s in (-1, 1):
        u0, u1 = sorted([s * 5.75, s * (BZ - 0.45)]); panels(K, f, c, u0, u1, r, 5); foot2(K, *W_, u0, u1); rail(K, f, c, a=u0, b=u1, posts=np.linspace(u0 + 0.6, u1 - 0.6, 10)); w = u1 - u0
        leathers(K, f, c, u0 + 0.1, u0 + w * 0.6 - 0.1, 1.46, 3.36, 4) if s < 0 else leathers(K, f, c, u1 - w * 0.6 + 0.1, u1 - 0.1, 1.46, 3.36, 4); q = u0 + w * 0.8 if s < 0 else u1 - w * 0.8; screen(K, f, c, q, 2.36, 2.2, 1.0, picture=1); leathers(K, f, c, u0 + 0.1, u1 - 0.1, 6.75, 9.15, 6)
        louvre(K, f, c, s * 9.0, 5.0, 2.2, 0.7, n=9); louvre(K, f, c, s * 15.0, 5.0, 2.2, 0.7, n=9)
    panels(K, f, c, -5.70, 5.70, [(6.75, 9.4), (9.42, BH - 0.3)], 3, gaps=[(-5.7, 9.42, 5.7, BH)]); panels(K, f, c, -5.70, 5.70, [(9.42, 10.2), (13.8, BH - 0.3)], 3)
    screen(K, f, c, 0.0, 12.0, 9.0, 2.6, picture=3, desk=False)   # the board
    o = [(-5.62, 0.0), (5.62, 0.0), (5.62, 5.72), (4.72, 6.62), (-4.72, 6.62), (-5.62, 5.72)]; n = [(-4.72, 0.0), (4.72, 0.0), (4.72, 4.56), (3.56, 5.72), (-3.56, 5.72), (-4.72, 4.56)]; mid = [((a[0] * 0.45 + b[0] * 0.55), (a[1] * 0.45 + b[1] * 0.55)) for a, b in zip(o, n)]; m2 = [((a[0] * 0.42 + b[0] * 0.58), (a[1] * 0.42 + b[1] * 0.58)) for a, b in zip(o, n)]
    c2 = K.rim(f, poly(o), poly(n), 0.12, FRAME, -0.05, -0.14, 0.035, k=1.3); K.rim(f, poly(mid), poly(m2), 0.126, BRASS, 0.12, 0.12, 0.002, host=c2, low=1)
    for s in (-1, 1): upright(K, F(f.at(s * 5.32, 0, 0.12), f.u, f.v), c, 0.0, 0.8, 5.2, 0.12, 0.0)
    K.bar(f, -3.2, 6.12, 3.2, 6.24, 0.15, SEAM, 0.12, 0.01, 0.04, shed=1.0)

WINV = dict(u0=-13.5, u1=13.5, v0=2.5, v1=13.5)
def b_east(K):
    """the windows' wall: 27 x 11 m of space in a deep dark frame, four posts and a beam before the gallery's floor"""
    f = wall(*E_); c = K.field(f, -BZ, 0.0, BZ, BH); u, v0, v1, k = 13.5, 2.5, 13.5, 2.2; m = 0.42; out = cham(-u - m, v0 - m, u + m, v1 + m, k + m * 0.42)
    inn = cham(-u, v0, u, v1, k); P = lambda q, mat=GOLD: K.plate(f, poly(q), -SKIN, mat, -SKIN - 0.03, 0.0, host=c, side=False)
    b = BZ - 0.45; e = BH - BC - 0.3
    for q in [(-BZ, 0, -u - 0.05, BH), (u + 0.05, 0, BZ, BH), (-u - 0.05, 0, u + 0.05, v0 - 0.1), (-u - 0.05, v1 + 0.1, u + 0.05, BH)]: K.quad(f, *q, DARK, -SKIN - 0.05, host=c)
    lining(K, f, -BZ, BZ, c, BH, 0.02, 0.02, hole=True, more=0.04)
    for s in (-1, 1):
        T = lambda q: [(s * x, y) for x, y in (q if s > 0 else q[::-1])]
        for q in [[(u + 0.1, 0.0), (b, 0.0), (b, 3.5), (u + 0.1, 3.5)], [(u + 0.1, 3.52), (b, 3.52), (b, 6.5), (u + 0.1, 6.5)], [(u + 0.1, 6.52), (b, 6.52), (b, 9.98), (u + 0.1, 9.98)], [(u + 0.1, 10.0), (b, 10.0), (b, e), (u + 0.1, e)], [(u + 0.1, e + 0.02), (b, e + 0.02), (b - e - 0.02 + BH - 2 * 1.45 - 0.1, BH - 0.3), (u + 0.1, BH - 0.3)],
                [(u - k, v1 + 0.1), (u + 0.08, v1 - k + 0.08), (u + 0.08, BH - 0.3), (u - k, BH - 0.3)], [(u + 0.08, 0.0), (u + 0.08, v0 + k), (u - k, v0 - 0.1), (u - k, 0.0)]]: P(T(q))
        skirt(K, f, c, *sorted([s * (u + 0.5), s * b]))
        for v in (1.6, 5.0, 8.4): louvre(K, f, c, s * 16.9, v, 2.4, 0.6, n=8)
    w = 2 * (u - k) / 6
    for i in range(6):
        for a, e in [(0.0, v0 - m - 0.02), (v1 + m + 0.02, BH - 0.3)]: K.plate(f, rrect(-u + k + i * w + 0.012, a, -u + k + (i + 1) * w - 0.012, e, 0.03, 3), -SKIN, GOLD, -SKIN - 0.03, 0.012, host=c)
    skirt(K, f, c, -u + k, u - k); c2 = K.rim(f, out, inn, 0.10, FRAME, -SKIN, -0.12, 0.04, k=1.2); K.rim(f, cham(-u - m * 0.55, v0 - m * 0.55, u + m * 0.55, v1 + m * 0.55, k + m * 0.23), cham(-u - m * 0.48, v0 - m * 0.48, u + m * 0.48, v1 + m * 0.48, k + m * 0.20), 0.106, BRASS, 0.1, 0.1, 0.002, k=0.3, low=1)
    K.tunnel(f, inn, -0.12, -0.55, GOLD, 0.9, k=0.8); K.rim(f, inn, cham(-u + 0.16, v0 + 0.16, u - 0.16, v1 - 0.16, k - 0.07), -0.44, FRAME, -0.5, -0.56, 0.02, k=0.8)
    for z in (-8.1, -2.7, 2.7, 8.1):   # the posts
        g = F(f.at(z, 0, 0), f.u, f.v); K.plate(g, rect(-0.17, v0 - 0.02, 0.17, v1 + 0.02), 0.02, FRAME, -0.56, 0.03, k=0.8); K.plate(g, rect(-0.025, v0, 0.025, v1), 0.026, BRASS, 0.02, 0.002, k=0.3, low=1)
    K.plate(f, rect(-u, 6.45, u, 7.1), 0.0, FRAME, -0.56, 0.03, k=0.8); K.quad(f, -u, v0, u, v1, SPACE, -0.57, k=0.05, kind=STAR)

def b_gallery(K):
    """the gallery: its floor, its edge with a line of light, its underside, its brass rails"""
    f = flat((0, GY, 0)); runs = [(S1, -BZ, BX, -15.5), (S1, 15.5, BX, BZ), (GX, -15.5, BX, 15.5)]
    c = K.field(f, S1, -BZ, BX, BZ); g = 0.0
    for x0, z0, x1, z1 in runs:
        K.quad(f, x0, -z1, x1, -z0, DARK, -0.014, host=c); nx = max(1, round((x1 - x0) / 2.57)); nz = max(1, round((z1 - z0) / 2.5))
        for i in range(nx):
            for j in range(nz):
                a, b = x0 + (x1 - x0) * i / nx, x0 + (x1 - x0) * (i + 1) / nx; d, e = z0 + (z1 - z0) * j / nz, z0 + (z1 - z0) * (j + 1) / nz; K.plate(f, rect(a + 0.006, -e + 0.006, b - 0.006, -d - 0.006), 0.0, FLOOR, -0.014, 0.005, host=c)
    u = under((0, GY - 0.4, 0)); c = K.field(u, S1, -BZ, BX, BZ, 0.7)
    for x0, z0, x1, z1 in runs:
        K.quad(u, x0, z0, x1, z1, DARK, -0.02, host=c); long_x = x1 - x0 > z1 - z0; L = (x1 - x0) if long_x else (z1 - z0); n = max(1, round(L / 5.15))
        for i in range(n):
            a, b = L * i / n + 0.3, L * (i + 1) / n - 0.3; R = (lambda p, q, r_, s_: rect(x0 + p, z0 + r_, x0 + q, z0 + s_)) if long_x else (lambda p, q, r_, s_: rect(x0 + r_, z0 + p, x0 + s_, z0 + q))
            for p, q in [(0.15, 1.7), (1.72, 3.28), (3.3, 4.85)]: K.plate(u, R(a, b, p, q), -0.012 if p == 1.72 else 0.0, CEIL, -0.02, 0.01, host=c, tint=0.75 if p == 1.72 else 1.0)
            v = bounds(R(a + 0.5, b - 0.5, 2.36, 2.64)); strip(K, u, *v)
    # its edges
    for o, al, a, b in [((0, 0, -15.5), (1, 0, 0), S1, GX), ((0, 0, 15.5), (-1, 0, 0), -GX, -S1), ((GX, 0, 0), (0, 0, -1), -15.5, 15.5)]:
        w = wall(o, al); w = w if (w.n @ np.array([13 - w.o[0] if abs(w.n[0]) > 0.5 else 0, 0, -w.o[2]])) > 0 else F((0, 0, 0) + w.o, -w.u, w.v)
        if abs(w.u @ np.asarray(al, float) - 1) > 0.1: a, b = -b, -a
        ce = K.field(w, a - 0.1, GY - 0.55, b + 0.1, GY + 0.1); K.plate(w, rect(a - 0.05, GY - 0.52, b + 0.05, GY + 0.05), 0.05, FRAME, -0.12, 0.02, host=ce); K.bar(w, a + 0.05, GY - 0.27, b - 0.05, GY - 0.19, 0.065, GUIDE, 0.05, 0.006, 0.02, shed=1.2); K.plate(w, rect(a, GY - 0.02, b, GY + 0.0), 0.056, BRASS, 0.05, 0.002, host=ce, low=1)
        L = b - a; n = int(L / 2.5) + 1; P = lambda t, y, d=0.0: w.at(a + t, GY + y, d)
        K.rod(P(0, 1.05), P(L, 1.05), 0.035, BRASS, 14, k=0.5); K.rod(P(0, 0.72), P(L, 0.72), 0.016, BRASS, 10, k=0.4, low=1); K.rod(P(0, 0.40), P(L, 0.40), 0.016, BRASS, 10, k=0.4)
        for i in range(n): t = min(i * 2.5, L); K.lathe(P(t, 0.0), (0, 1, 0), [(0.075, 0.0), (0.075, 0.015), (0.03, 0.04), (0.026, 0.10), (0.026, 0.98), (0.04, 1.0), (0.04, 1.03), (0.0, 1.06)], FRAME, 12, k=0.7)
        for i in range(n): t = min(i * 2.5, L); K.lathe(P(t, 0.5), (0, 1, 0), [(0.028, 0.0), (0.034, 0.005), (0.034, 0.055), (0.028, 0.06)], BRASS, 12, low=2, host=ce, spot=(a + min(t, L), GY + 0.03))
    # brackets under it, on the arches
    for x in ARCH[3:6]:
        for s in (-1, 1):
            g = F((x, 0, s * BZ), (0, 0, -s), (0, 1, 0)); K.plate(g, poly([(0.2, 4.7), (0.55, 4.7), (4.6, 6.40), (4.6, 6.62), (0.2, 6.62)]), 0.09, FRAME, -0.09, 0.012, k=0.6); g2 = F(g.o, -g.u, g.v); K.plate(g2, poly([(-0.2, 6.62), (-4.6, 6.62), (-4.6, 6.40), (-0.55, 4.7), (-0.2, 4.7)]), 0.09, FRAME, 0.0, 0.012, k=0.6)
def b_stairs(K):
    """the two stairs: brown treads with a brass nose and a line of light under it, a dark string along the open side, gold below"""
    for s in (-1, 1):
        z0, z1 = sorted([s * 15.5, s * BZ]); f = flat(); r = wall((0, 0, 0), (0, 0, 1))
        for k in range(1, SN + 1):
            x = S0 + (k - 1) * RUN; h = k * RISE; ft = flat((0, h, 0)); K.plate(ft, rect(x - 0.03, -z1, x + RUN, -z0), 0.0, FLOOR, -0.045, 0.006, k=(0.25, 1.4)); rf = wall((x, 0, 0), (0, 0, 1)); c = K.field(rf, z0, h - RISE, z1, h, (0.25, 1.4)); K.quad(rf, z0, h - RISE, z1, h - 0.045, FRAME, 0.0, host=c)
            K.plate(rf, rect(z0 + 0.02, h - 0.04, z1 - 0.02, h - 0.006), 0.036, BRASS, 0.03, 0.004, host=c, low=1); K.bar(rf, z0 + 0.15, h - 0.075, z1 - 0.15, h - 0.05, 0.02, GUIDE, 0.0, 0.004, 0.0, shed=0.9)
        w = F((0, 0, s * 15.5), (-s, 0, 0), (0, 1, 0)); U = lambda x: -s * x; L = lambda x, d: (x - S0) / RUN * RISE + RISE + d
        def P(q, *a, **k): q = [(U(x), y) for x, y in q]; q = q if s < 0 else q[::-1]; K.plate(w, poly(q), *a, **k)
        P([(S0 - 0.12, 0.0), (S0 + 0.30, 0.0), (S1, L(S1, -0.95)), (S1, L(S1, 0.10) - RISE + 0.02), (S1 - RUN, L(S1 - RUN, 0.12)), (S0 - 0.12, L(S0 - 0.12, 0.12))], 0.07, FRAME, -0.05, 0.02, k=1.0)
        K.rod((S0 - 0.12, L(S0 - 0.12, 0.13), s * 15.5 - s * 0.03), (S1 - RUN, L(S1 - RUN, 0.13), s * 15.5 - s * 0.03), 0.03, BRASS, 12, k=0.5)
        e = S1 if s > 0 else UX; y = lambda x: L(x, -0.95) - 0.02
        cuts = [S0 + 0.95, 9.0, 11.4] + ([13.6, S1] if s > 0 else [])
        for a, b in zip(cuts[:-1], cuts[1:]): P([(a + 0.012, 0.28), (b - 0.012, 0.28), (b - 0.012, max(0.3, y(b))), (a + 0.012, max(0.29, y(a)))], 0.0, GOLD, -0.04, 0.012, k=1.0)
        P([(S0 + 0.3, 0.0), (e, 0.0), (e, 0.27), (S0 + 0.65, 0.27)], 0.03, FRAME, -0.05, 0.012, k=1.0); P([(S0 + 0.3, 0.0), (e, 0.0), (e, y(e)), (S0 + 0.32, 0.05)], -0.045, DARK, -0.045, 0.0, side=False)
        if s > 0:   # the south stair's end, under the gallery
            g = wall((S1, 0, 0), (0, 0, -1)); c = K.field(g, -BZ, 0.0, -15.5, GY); K.quad(g, -BZ, 0, -15.5, GY - 0.4, DARK, -0.05, host=c); panels(K, g, c, -BZ + 0.1, -15.6, [(0.45, 1.262), (1.276, 3.5), (3.52, 6.5)], 2, d=0.0); leathers(K, g, c, -BZ + 0.3, -15.8, 1.46, 3.36, 2, d=0.0); skirt(K, F(g.at(0, 0, 0.04), g.u, g.v), c, -BZ + 0.1, -15.6)
        else:   # the way under the north one, to the left door
            u = under((0, UY, 0)); c = K.field(u, UX, -BZ, S1, -15.5); K.quad(u, UX, -BZ, S1, -15.5, DARK, 0.0, host=c)
            for a, b in [(-BZ + 0.05, -19.0), (-18.98, -17.0), (-16.98, -15.55)]: K.plate(u, rect(UX + 0.02, a, S1 - 0.02, b), 0.02, CEIL, 0.0, 0.008, host=c)
            strip(K, u, 12.3, -18.1, 14.7, -17.85)
            g = wall((UX, 0, 0), (0, 0, -1)); c = K.field(g, 15.5, 0.0, BZ, UY); K.quad(g, 15.5, 0.0, BZ, UY, DARK, -0.03, host=c); panels(K, g, c, 15.6, BZ - 0.1, [(0.40, 1.262), (1.276, UY - 0.05)], 2, d=0.0); skirt(K, F(g.at(0, 0, 0.03), g.u, g.v), c, 15.6, BZ - 0.1); rail(K, F(g.at(0, 0, SKIN), g.u, g.v), c, a=15.7, b=BZ - 0.2, posts=(16.2, 18.0, 19.8))
            g = wall((S1, 0, 0), (0, 0, -1)); g = F(g.o, g.u, g.v); c = K.plate(g, rect(15.5, UY, BZ, GY - 0.4), 0.0, FRAME, -0.05, 0.02); K.plate(g, rrect(15.7, UY + 0.25, BZ - 0.2, GY - 0.6, 0.05, 3), 0.02, GOLD, 0.0, 0.012)
            K.bar(w, UX + 0.25, UY + 0.10, S1 - 0.25, UY + 0.17, 0.085, GUIDE, 0.06, 0.006, 0.02, shed=1.0)
            q = wall((13.5, 0, -BZ), (1, 0, 0)); K.rim(q, cham(-2.1, 0.0, 2.1, UY, [0, 0, 0.02, 0.02]), cham(-1.80, 0.0, 1.80, 3.38, [0, 0, 0.32, 0.32]), 0.09, FRAME, -0.02, -0.14, 0.025, k=1.3)
            for sd in (-1, 1): upright(K, F(q.at(sd * 1.95, 0, 0.09), q.u, q.v), None, 0.0, 0.5, 2.9, 0.07, 0.0)
def b_deck(K):
    """the commander's platform, his console"""
    x0, x1, z, h = 10.0, 16.0, 3.5, 0.45; f = flat((0, h, 0)); c = K.field(f, x0, -z, x1, z); K.plate(f, rrect(x0 + 0.03, -z + 0.03, x1 - 0.03, z - 0.03, 0.05, 3), -0.004, FRAME, -h, 0.02, k=1.6)
    for i in range(3):
        for j in range(2): K.plate(f, rect(x0 + 0.22 + i * 1.86 + 0.006, -z + 0.22 + j * 3.28 + 0.006, x0 + 0.22 + (i + 1) * 1.86 - 0.006, -z + 0.22 + (j + 1) * 3.28 - 0.006), 0.0, RUNNER, -0.01, 0.005, host=c)
    K.rim(f, rect(x0 + 0.13, -z + 0.13, x1 - 0.13, z - 0.13), rect(x0 + 0.17, -z + 0.17, x1 - 0.17, z - 0.17), 0.002, BRASS, -0.004, -0.004, 0.001, host=c, low=1)
    for o, al, a in [((x0, 0, 0), (0, 0, 1), z), ((x1, 0, 0), (0, 0, -1), z), ((13, 0, -z), (-1, 0, 0), 3.0), ((13, 0, z), (1, 0, 0), 3.0)]: w = wall(o, al); K.bar(w, -a + 0.15, 0.30, a - 0.15, 0.36, 0.0, GUIDE, -0.03, 0.006, 0.02, shed=1.2)
    # the console: a pedestal of dark metal, gold sides, a sloping desk
    x, w, d = 13.0, 0.5, 0.6; K.box(x - w + 0.03, h, -d + 0.03, x + w - 0.03, h + 0.10, d - 0.03, DARK, 0.0, k=2); K.box(x - w + 0.05, h + 0.08, -d + 0.05, x + w - 0.05, 1.46, d - 0.05, FRAME, 0.02, k=2)
    for o, al, a in [((x - w + 0.05, 0, 0), (0, 0, 1), d), ((x + w - 0.05, 0, 0), (0, 0, -1), d), ((x, 0, -d + 0.05), (-1, 0, 0), w), ((x, 0, d - 0.05), (1, 0, 0), w)]: g = wall(o, al); K.plate(g, rrect(-a + 0.13, 0.66, a - 0.13, 1.34, 0.03, 3), 0.025, GOLD, 0.0, 0.010, k=2); K.plate(g, rect(-a + 0.05, 0.585, a - 0.05, 0.605), 0.03, BRASS, 0.0, 0.003, k=1, low=1)
    K.box(x - w, 1.44, -d, x + w, 1.6, d, FRAME, 0.03, k=2); t = flat((x, 1.6, 0)); c = K.field(t, -w, -d, w, d, 2.0); K.rim(t, rrect(-0.40, -0.50, 0.40, 0.50, 0.05, 4), rrect(-0.37, -0.47, 0.37, 0.47, 0.03, 4), 0.012, BRASS, 0.0, 0.0, 0.004, host=c, low=1); K.plate(t, rrect(-0.37, -0.47, 0.37, 0.47, 0.03, 4), 0.004, LEATHER, 0.0, 0.0, host=c, side=False)
    K.rim(t, disc(0, 0, 0.17, 28), disc(0, 0, 0.11, 28), 0.02, BRASS, 0.0, 0.0, 0.006, host=c); K.plate(t, disc(0, 0, 0.11, 28), 0.006, DARK, 0.0, 0.0, host=c, side=False)   # (the key's lock)
    for u in (-0.27, 0.27):
        for v in (-0.36, -0.24, 0.24, 0.36): K.lathe(t.at(u, v, 0.004), t.n, [(0.03, 0.0), (0.03, 0.006), (0.022, 0.01), (0.02, 0.03), (0.0, 0.032)], BRASS, 14, host=c, spot=(u, v), low=2)

def keys(K, f, c, u0, v0, u1, v1, nu, nv, lit=0.12, d=0.0):
    """a field of small keys, some of them lit"""
    if K.q < 1: return
    w, h = (u1 - u0) / nu, (v1 - v0) / nv
    for i in range(nu):
        for j in range(nv):
            a, b = u0 + i * w + w * 0.14, v0 + j * h + h * 0.14; r = K.brng.uniform(); m = (LEATHER if r < 0.3 else CREAM if r < 0.5 else FRAME if r < 0.75 else BRASS) if r > lit else GLOW; K.plate(f, rect(a, b, a + w * 0.72, b + h * 0.72), d + 0.012, m, d, 0.003, host=c, kind=(LAMP if r < lit * 0.6 else RED) if m == GLOW else 0, low=1 if K.q == 1 else 2)
def console(K):
    """a desk before the windows, 1 x 2.6 m and 1.05 high, whoever sits at it on its -x side: its feet, a sloping board of keys, a long screen at its back"""
    hx, hz = 0.5, 1.3; K.box(-hx + 0.12, 0.0, -hz + 0.05, hx - 0.05, 0.10, hz - 0.05, DARK, 0.0); K.box(-hx + 0.08, 0.08, -hz + 0.03, hx - 0.03, 0.74, hz - 0.03, FRAME, 0.015)
    f = wall((-hx + 0.08, 0, 0), (0, 0, 1)); c = K.field(f, -hz, 0.0, hz, 0.8)
    for i in range(3): u = -hz + 0.10 + i * 0.80; K.pad(f, u + 0.01, 0.16, u + 0.79, 0.66, 0.0, 0.022, LEATHER, 0.015, 0.04, 6, host=c)
    b = wall((hx - 0.03, 0, 0), (0, 0, -1)); c = K.field(b, -hz, 0.0, hz, 1.05); K.plate(b, rect(-hz + 0.02, 0.72, hz - 0.02, 1.02), 0.01, FRAME, -0.05, 0.012, host=c)
    for i in range(3): u = -hz + 0.08 + i * 0.815; K.plate(b, rrect(u + 0.008, 0.15, u + 0.807, 0.95, 0.03, 3), 0.028, GOLD, 0.0, 0.009, host=c); louvre(K, b, c, u + 0.4, 0.55, 0.5, 0.26, d=0.028, n=5)
    K.box(-hx, 0.72, -hz, hx, 0.86, hz, FRAME, 0.02); d = F((-hx + 0.02, 0.855, 0), (0, 0, 1), nrm((0.75, 0.17, 0))); c = K.field(d, -hz, 0.0, hz, 0.77); L = 0.66
    K.plate(d, rect(-hz + 0.02, 0.0, hz - 0.02, L), 0.02, FRAME, -0.10, 0.01, host=c); K.plate(d, rrect(-hz + 0.06, 0.03, hz - 0.06, L - 0.03, 0.03, 3), 0.03, GOLD, 0.0, 0.006, host=c, tint=0.8)
    for i in range(3): u = -hz + 0.12 + i * 0.80; keys(K, d, c, u, 0.07, u + 0.5, 0.33, 9, 4, d=0.03); K.rim(d, rrect(u, 0.38, u + 0.74, 0.60, 0.02, 3), rrect(u + 0.02, 0.40, u + 0.72, 0.58, 0.01, 3), 0.045, FRAME, 0.0, 0.03, 0.005, host=c, low=1); K.quad(d, u + 0.02, 0.40, u + 0.72, 0.58, SCREEN, 0.035, kind=SCRN + 8 * 2, uv='unit', k=0.2); K.light(d, u + 0.02, 0.40, u + 0.72, 0.58, 0.046, SCRN, 0.8)
    for i in range(3):
        u = -hz + 0.70 + i * 0.80
        for v in (0.12, 0.22, 0.31): K.lathe(d.at(u, v, 0.03), d.n, [(0.024, 0.0), (0.024, 0.006), (0.018, 0.01), (0.016, 0.028), (0.0, 0.03)], BRASS, 12, host=c, spot=(u, v), low=2)
    s = F((hx - 0.22, 1.16, 0), (0, 0, 1), nrm((0.36, 1.0, 0))); c = K.field(s, -1.2, -0.05, 1.2, 0.65)   # the screen, leaning back
    K.rim(s, cham(-1.18, 0.0, 1.18, 0.62, 0.05), cham(-1.11, 0.06, 1.11, 0.56, 0.02), 0.035, FRAME, -0.05, 0.0, 0.012, host=c); K.quad(s, -1.112, 0.058, 1.112, 0.562, SCREEN, 0.002, kind=SCRN + 8 * 1, uv='unit', k=0.2); K.light(s, -1.1, 0.06, 1.1, 0.56, 0.036, SCRN, 1.0)
    bk = F(s.at(0, 0, -0.05), -s.u, s.v); K.plate(bk, cham(-1.18, 0.0, 1.18, 0.62, 0.05), 0.02, FRAME, 0.0, 0.01)
    for z in (-0.8, 0.8): K.rod((hx - 0.20, 1.0, z), (hx - 0.17, 1.24, z), 0.03, BRASS, 10)
    for z in (-1, 1): g = wall((0, 0, z * (hz - 0.03)), (z, 0, 0)); c = K.plate(g, rrect(-hx + 0.13, 0.14, hx - 0.09, 0.68, 0.03, 3), 0.02, GOLD, 0.0, 0.009)
def wallcon(K, tall=False):
    """a desk against a wall (its back at z -0.4, whoever stands at it on its +z side), 2.8 x 0.6 m and 1.1 high, a wide screen over it"""
    hx, z0, z1 = 1.4, -0.3, 0.3; K.box(-hx + 0.05, 0.0, z0, hx - 0.05, 0.10, z1 - 0.08, DARK, 0.0); K.box(-hx + 0.03, 0.08, z0, hx - 0.03, 0.80, z1 - 0.05, FRAME, 0.015); f = wall((0, 0, z1 - 0.05), (1, 0, 0)); c = K.field(f, -hx, 0.0, hx, 1.0)
    for i in range(4): u = -hx + 0.07 + i * 0.665; K.pad(f, u + 0.01, 0.16, u + 0.655, 0.72, 0.0, 0.022, LEATHER, 0.015, 0.04, 6, host=c); handle(K, f, c, u + 0.33, 0.60, 0.24, 0.032)
    K.box(-hx, 0.78, z0, hx, 0.90, z1, FRAME, 0.02); d = F((0, 0.90, z1 - 0.02), (1, 0, 0), nrm((0, 0.20, -0.50))); c = K.field(d, -hx, 0.0, hx, 0.6); K.plate(d, rect(-hx + 0.02, 0.0, hx - 0.02, 0.53), 0.01, FRAME, -0.1, 0.01, host=c); K.plate(d, rrect(-hx + 0.06, 0.03, hx - 0.06, 0.50, 0.03, 3), 0.02, GOLD, 0.0, 0.006, host=c, tint=0.8)
    for i in range(3): u = -hx + 0.14 + i * 0.90; keys(K, d, c, u, 0.08, u + 0.52, 0.42, 9, 5, d=0.02); [K.lathe(d.at(u + 0.62, v, 0.02), d.n, [(0.026, 0.0), (0.026, 0.006), (0.02, 0.01), (0.018, 0.03), (0.0, 0.032)], BRASS, 12, host=c, spot=(u + 0.62, v), low=2) for v in (0.12, 0.25, 0.38)]
    s = wall((0, 0, z0 + 0.12), (1, 0, 0)); c = K.field(s, -hx, 1.5, hx, 2.7); K.box(-0.9, 0.95, z0 - 0.02, 0.9, 1.62, z0 + 0.08, FRAME, 0.01)
    K.rim(s, cham(-1.34, 1.52, 1.34, 2.68, 0.13), cham(-1.2, 1.65, 1.2, 2.55, 0.04), 0.05, FRAME, -0.14, 0.0, 0.02, host=c); K.rim(s, cham(-1.25, 1.60, 1.25, 2.60, 0.07), cham(-1.235, 1.615, 1.235, 2.585, 0.06), 0.054, BRASS, 0.05, 0.05, 0.002, host=c, low=1); K.quad(s, -1.202, 1.648, 1.202, 2.552, SCREEN, 0.004, kind=SCRN + 8 * 2, uv='unit', k=0.2); K.light(s, -1.2, 1.65, 1.2, 2.55, 0.051, SCRN, 1.0)
    if tall: b = F(s.at(0, 0, -0.14), -s.u, s.v); K.plate(b, cham(-1.34, 1.52, 1.34, 2.68, 0.13), 0.01, FRAME, 0.0, 0.01); [K.rod((x, 0.9, z0 + 0.05), (x, 1.6, z0 + 0.05), 0.035, BRASS, 10) for x in (-0.7, 0.7)]
    for x in (-1, 1): g = wall((x * (hx - 0.03), 0, 0), (0, 0, -x)); K.plate(g, rrect(-0.24, 0.14, 0.26, 0.74, 0.03, 3), 0.02, GOLD, 0.0, 0.009)
def wincon(K): wallcon(K, True)
def stairblock(K):   # (4-2: under a crate on the stairs, the lower of its two steps built up level with the upper): one step's box, 1.2 m wide
    K.box(0.0, 0.0, -0.6, RUN, RISE, 0.6, FRAME, 0.02); f = flat((0, RISE, 0)); K.plate(f, rect(0.05, -0.55, RUN - 0.03, 0.55), 0.004, FLOOR, 0.0, 0.004)
