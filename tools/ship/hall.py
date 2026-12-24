"""the main hall, in the corridor's manner at ten times its size: walls of gold between dark pilasters that run on up the glass roof as
its ribs, windows with their corners cut, a brown walkway round the pit, steps with a line of light on each, four and four pillars, the
gravity device at the bottom with its rings of light, cargo, floor hatches. Its axes: x and z from its middle (the ship's 66.5, -146.5), the
walkway at 0, the pit's floor at -12, its door in the south wall (z +47) at x +5. What you walk on and into is Ship's: _hall."""
from bridge import *

HX, HZ, HW, HA = 46.5, 47.0, 20.0, 46.0        # half its width, half its depth, its walls' height, its roof's point
RX, RZ, PB = 38.0, 38.5, -12.0                 # the pit's rim (half), its floor
FOOT = 0.60                                    # what the walls' foot (its slope, its line of light) takes of the floor
SIDES = dict(n=((1, 0, 0), (0, 0, 1)), s=((-1, 0, 0), (0, 0, -1)), w=((0, 0, -1), (1, 0, 0)), e=((0, 0, 1), (-1, 0, 0)))   # each side: to the right as you face it, and towards the middle
CROWN = 0.84                                   # where the ribs end: this far up the roof
def pit():   # Ship.pyr_steps: (half its width, half its depth, its height, how deep, which landing)
    out = []; ax, az, y = RX, RZ, 0.0
    for k in range(1, 32): l = k // 8 if k % 8 == 0 else 0; y -= 0.375; w = 0.55 + (4.0, 3.0, 3.5)[l - 1] * (l > 0); out.append((ax, az, y, w, l)); ax -= w; az -= w
    return out, ax, az
STEPS, BX0, BZ0 = pit()
def up(sd, D, y=0.0): al, n = SIDES[sd]; return F(np.array((0, y, 0), float) - np.array(n, float) * D, al, (0, 1, 0))   # that side's upright face D from the middle
def lie(sd, y=0.0): al, n = SIDES[sd]; return F((0, y, 0), al, -np.array(n, float))                                      # a floor: u along that side, v out from the middle
def half(sd, ax, az): return (ax, az) if sd in 'ns' else (az, ax)      # (half its length, how far out it lies)
def cuts(a, b, w): n = max(1, int(round((b - a) / w))); return [(a + (b - a) * i / n, a + (b - a) * (i + 1) / n) for i in range(n)]
def line(K, f, u0, v0, u1, v1, d, kind=GUIDE, shed=1.0, top=True, tint=1.0):
    """a line of light on a face: its front, and its upper side"""
    K.quad(f, u0, v0, u1, v1, GLOW, d, tint, 0.02, kind, 'unit')
    if top: K.quad(F(f.at(0, v1, 0), f.u, -f.n), u0, -d, u1, 0.0, GLOW, 0.0, tint, 0.02, kind, 'unit')
    if shed > 0: K.light(f, u0, v0, u1, v1, d, kind, shed)
def seal(K, f, runs, d, c, mat=FRAME, b=0.01, d0=-0.01, **k): return K.plate(f, runs, d, mat, d0, b, host=c, **k)

# ---- the floors ----
def h_floor(sd):   # (one side: the other across is the same turned about)
    """the walkway: brown plates and a runner between the dark bands that carry the ribs on to the rim, an amber line along the rim"""
    def go(K):
        a, D = half(sd, RX, RZ); A, E = half(sd, HX, HZ); f = lie(sd); c = K.field(f, -a, D, a + (A - a), E); W0 = E - D; K.quad(f, -a, D, a, E, DARK, -0.014, host=c)
        ribs = [A * (i / 4 - 1) for i in range(1, 8)]; edge = [-a] + ribs + [a]
        for u0, u1 in cuts(-a, a, 9.5):   # the rim: a dark kerb, the amber line let into it
            seal(K, f, rect(u0, D, u1, D + 0.40), 0.004, c); line(K, f, u0, D + 0.15, u1, D + 0.25, 0.007, shed=0.0, top=False)
        K.reach = 5.0; [K.light(F(f.at((q0 + q1) / 2, D + 0.2, 0.05), f.u, f.v), -(q1 - q0) / 2, -0.05, (q1 - q0) / 2, 0.05, 0.0, GUIDE, 0.8) for q0, q1 in cuts(-a, a, 9.5)]; K.reach = 0.0
        for u in ribs:
            seal(K, f, rect(u - 0.55, D + 0.42, u + 0.55, E - FOOT), 0.005, c, b=0.004); seal(K, f, rect(u - 0.02, D + 0.42, u + 0.02, E - FOOT), 0.0075, c, BRASS, 0.002, 0.005, low=1)
            for s in (-0.3, 0.3): K.quad(f, u + s - 0.012, D + 0.42, u + s + 0.012, E - FOOT, DARK, 0.0056, host=c, low=2)
        for i, (p, q) in enumerate(zip(edge[:-1], edge[1:])):
            p += 0.57 if i else 0.02; q -= 0.57 if i < 7 else 0.02
            for u0, u1 in cuts(p, q, 3.5):
                for v0, v1, m in [(0.42, 2.62, FLOOR), (2.65, 5.85, RUNNER), (5.88, W0 - FOOT, FLOOR)]: seal(K, f, rect(u0 + 0.008, D + v0, u1 - 0.008, D + v1), 0.0, c, m, 0.005, -0.014)
            for v in (2.635, 5.865): seal(K, f, rect(p, D + v - 0.013, q, D + v + 0.013), 0.0012, c, BRASS, 0.0, low=1)
        # the corner to its right: four plates about a brass ring
        m = (a + A) / 2; v = (D + E) / 2; K.quad(f, a, D, A, E, DARK, -0.014, host=c); r = W0 / 2 - 0.35
        for su in (-1, 1):
            for sv in (-1, 1): u0, u1 = sorted([m + su * 0.012, m + su * r]); v0, v1 = sorted([v + sv * 0.012, v + sv * r]); seal(K, f, rect(u0, v0, u1, v1), 0.0, c, FLOOR, 0.005, -0.014)
        K.rim(f, rect(m - W0 / 2 + 0.02, v - W0 / 2 + 0.02, m + W0 / 2 - 0.02, v + W0 / 2 - 0.02), rect(m - r - 0.012, v - r - 0.012, m + r + 0.012, v + r + 0.012), 0.004, FRAME, -0.014, -0.014, 0.004, host=c); n = 48 if K.q == 2 else 24
        for ro, wd, mt in [(2.7, 0.06, BRASS), (2.45, 0.42, FRAME), (1.0, 0.05, BRASS)]: K.rim(f, disc(m, v, ro, n), disc(m, v, ro - wd, n), 0.003, mt, 0.0, 0.0, 0.001, host=c, low=1)
    return go
def seat(K, f, u, v, c):
    """a hatch's seat in the floor: a dark frame, amber lines round it (the two leaves lie on it: lid)"""
    K.rim(f, rect(u - 1.50, v - 1.50, u + 1.50, v + 1.50), rect(u - 1.18, v - 1.18, u + 1.18, v + 1.18), 0.009, FRAME, 0.0, 0.0, 0.006, host=c); K.quad(f, u - 1.18, v - 1.18, u + 1.18, v + 1.18, DARK, 0.007, host=c)
    for p, q, r, s in [(-1.38, -1.38, 1.38, -1.28), (-1.38, 1.28, 1.38, 1.38), (-1.38, -1.28, -1.28, 1.28), (1.28, -1.28, 1.38, 1.28)]: line(K, f, u + p, v + q, u + r, v + s, 0.012, shed=0.0, top=False)
HATCH = [(-42.25, 0.0, 0.0), (42.25, 0.0, 0.0), (0.0, 0.0, -42.75), (24.0, 0.0, 42.75), (-6.5, PB, 6.5), (-6.5, PB, -6.5), (6.5, PB, 6.5), (6.5, PB, -6.5)]
def h_seats(K):
    for x, y, z in HATCH: f = flat((x, y, z)); c = K.field(f, -1.5, -1.5, 1.5, 1.5, 1.6); seat(K, f, 0.0, 0.0, c)
def h_bottom(K):
    """the pit's floor: brown plates, rings of brass and dark metal about the device's dais"""
    f = flat((0, PB, 0)); c = K.field(f, -BX0, -BZ0, BX0, BZ0); K.quad(f, -BX0, -BZ0, BX0, BZ0, DARK, -0.014, host=c); n = 72 if K.q == 2 else 36
    for u0, u1 in cuts(-BX0 + 0.3, BX0 - 0.3, 2.84):
        for v0, v1 in cuts(-BZ0 + 0.3, BZ0 - 0.3, 3.05):
            if max(abs(u0), abs(u1), abs(v0), abs(v1)) < 3.4: continue
            seal(K, f, rect(u0 + 0.008, v0 + 0.008, u1 - 0.008, v1 - 0.008), 0.0, c, FLOOR, 0.005, -0.014)
    K.rim(f, rect(-BX0, -BZ0, BX0, BZ0), rect(-BX0 + 0.29, -BZ0 + 0.29, BX0 - 0.29, BZ0 - 0.29), 0.004, FRAME, -0.014, -0.014, 0.004, host=c)
    for ro, wd, m in [(9.6, 0.07, BRASS), (9.3, 0.5, FRAME), (5.75, 0.06, BRASS), (5.6, 0.28, FRAME)]: K.rim(f, disc(0, 0, ro, n), disc(0, 0, ro - wd, n), 0.003, m, 0.0, 0.0, 0.001, host=c, low=1)
def h_steps(sd):
    """one side of the pit's steps: brown treads with a brass nose, dark risers, a line of warm light under every nose, a broader one at each landing's edge"""
    def go(K):
        h0, wide = 0.0, True
        for ax, az, y, w, land in STEPS + [(BX0, BZ0, PB, 0.0, 9)]:
            a, D = half(sd, ax, az); r = up(sd, D); c = K.field(r, -a, y, a, h0, (0.3, 1.1)); n = max(1, int(math.ceil(2 * a / 12.0))); e = 0.085 if wide else 0.05; d = 0.06 if wide else 0.045
            for j in range(n):
                u0, u1 = -a + 2 * a * j / n, -a + 2 * a * (j + 1) / n; K.quad(r, u0, y - 0.01, u1, h0 + 0.0015, FRAME, 0.0, host=c); K.reach = 4.0; line(K, r, u0 + (d if j == 0 else 0), h0 - e - 0.008, u1 - (d if j == n - 1 else 0), h0 - 0.008, d, shed=1.25 if wide else 0.8, tint=1.0 if wide else 0.32); K.reach = 0.0
            if w <= 0: break
            f = lie(sd, y); a2, D2 = a - w, D - w; T = lambda t0, t1, v0, v1: poly([(t0 * (a2 + v0 - D2), v0), (t1 * (a2 + v0 - D2), v0), (t1 * (a2 + v1 - D2), v1), (t0 * (a2 + v1 - D2), v1)])
            if not land:
                c = K.field(f, -a, D2, a, D, (0.3, 0.8))
                for j in range(n): t = (-1 + 2 * j / n, -1 + 2 * (j + 1) / n); seal(K, f, T(*t, D2, D), 0.0, c, FLOOR, 0.0, 0.0, side=False); seal(K, f, T(*t, D2, D2 + 0.055), 0.002, c, BRASS, 0.0, 0.002, side=False, low=1)
            else:   # a landing: its nose, plates, a runner, a dark gutter at its back; the corner to its right (a pillar's, or bare)
                c = K.field(f, -a, D2, a, D, 0.85); K.quad(f, -a2, D2, a, D, DARK, -0.014, host=c); g = w - 0.55 - 0.45; q0 = D2 + 0.45; rows = [(q0, q0 + g * 0.27, FLOOR), (q0 + g * 0.27 + 0.03, q0 + g * 0.73 - 0.03, RUNNER), (q0 + g * 0.73, q0 + g + 0.10, FLOOR)]
                for u0, u1 in cuts(-a2, a2, 3.4):
                    seal(K, f, rect(u0, D2, u1, D2 + 0.43), 0.003, c, b=0.003, d0=-0.014); seal(K, f, rect(u0, D2 + 0.10, u1, D2 + 0.16), 0.0045, c, BRASS, 0.0, 0.003, low=1); seal(K, f, rect(u0, D - 0.43, u1, D), 0.003, c, b=0.003, d0=-0.014)
                    for v0, v1, m in rows: seal(K, f, rect(u0 + 0.008, v0, u1 - 0.008, v1), 0.0, c, m, 0.005, -0.014)
                K.rim(f, rect(a2 + 0.01, D2 + 0.01, a - 0.01, D - 0.01), rect(a2 + 0.42, D2 + 0.42, a - 0.42, D - 0.42), 0.003, FRAME, -0.014, -0.014, 0.003, host=c); seal(K, f, rect(a2 + 0.44, D2 + 0.44, a - 0.44, D - 0.44), 0.0, c, FLOOR, 0.005, -0.014)
            h0, wide = y, land > 0 or ax < 11.6
    return go

# ---- the walls ----
BELT = 6.70                                     # the dark belt round the hall: its foot
def skin(K, f, c, u0, u1, rows, n, gaps=(), d=-0.01): 
    for v0, v1 in rows:
        for a, b in cuts(u0, u1, (u1 - u0) / n):
            if any(a < q[2] - 0.01 and b > q[0] + 0.01 and v0 < q[3] - 0.01 and v1 > q[1] + 0.01 for q in gaps): continue
            K.plate(f, cham(a + 0.012, v0 + 0.012, b - 0.012, v1 - 0.012, 0.05), d, GOLD, d - 0.03, 0.012, host=c)
def port(K, f, c, u, v0, v1, w, cut, star=True):
    """a window with its corners cut: deep dark frame, brass line, gold sides, space at its end (the pane is the game's)"""
    m = 0.34; k = m * 0.42; out = cham(u - w - m, v0 - m, u + w + m, v1 + m, cut + k); inn = cham(u - w, v0, u + w, v1, cut); K.rim(f, out, inn, 0.11, FRAME, -0.02, -0.10, 0.03, k=1.1)
    K.rim(f, cham(u - w - m * 0.58, v0 - m * 0.58, u + w + m * 0.58, v1 + m * 0.58, cut + k * 0.58), cham(u - w - m * 0.48, v0 - m * 0.48, u + w + m * 0.48, v1 + m * 0.48, cut + k * 0.48), 0.117, BRASS, 0.11, 0.11, 0.002, k=0.3, low=1)
    K.tunnel(f, inn, -0.10, -0.60, GOLD, 0.9, k=0.8); K.rim(f, inn, cham(u - w + 0.14, v0 + 0.14, u + w - 0.14, v1 - 0.14, cut - 0.06), -0.50, FRAME, -0.56, -0.62, 0.02, k=0.7); K.quad(f, u - w, v0, u + w, v1, SPACE, -0.63, k=0.05, kind=STAR)
    g = F(f.at(u, 0, 0), f.u, f.v); K.plate(g, rect(-0.09, v0 + 0.02, 0.09, v1 - 0.02), -0.40, FRAME, -0.62, 0.02, k=0.7)
    for a, b in [((u - w - m, v0 - m), (u - w - m + cut + k, v0 - m)), ((u + w + m, v0 - m), (u + w + m - cut - k, v0 - m)), ((u - w - m, v1 + m), (u - w - m + cut + k, v1 + m)), ((u + w + m, v1 + m), (u + w + m - cut - k, v1 + m))]:   # the gold in the corners it leaves
        s = 1 if b[0] > a[0] else -1; t = 1 if a[1] < (v0 + v1) / 2 else -1; q = [a, b, (a[0], a[1] + t * (cut + k))]; q = [(x + s * 0.012, y + t * 0.012) for x, y in q]; q = q if s * t > 0 else q[::-1]; K.plate(f, poly(q), -0.01, GOLD, -0.04, 0.0, host=c, side=False)
PLAN = dict(n='abnnnnba', w='bawwwwab', e='bawwwwab', s='abadbaba')   # each side's eight bays: a leather, b a screen, n and w a window (the north wall's higher), d the door
BW = HX / 4                                     # a bay's width (the west and the east walls' are 1% wider: scaled)
TOP = 18.25                                     # where the cut under the roof begins
def pull(K, f, c, u, v, w, d):
    K.plate(f, cham(u - w / 2 - 0.05, v - 0.04, u + w / 2 + 0.05, v + 0.04, 0.03), d + 0.008, BRASS, d - 0.01, 0.0, host=c, tint=0.8, low=1); K.tube([f.at(a, v, d + e) for a, e in ((u - w / 2, 0.0), (u - w / 2 + 0.01, 0.05), (u - w / 2 + 0.05, 0.075), (u + w / 2 - 0.05, 0.075), (u + w / 2 - 0.01, 0.05), (u + w / 2, 0.0))], 0.016, BRASS, 8, host=c, spot=(u, v - 0.1), caps=False)
def stores(K, f, c, u0, u1, v0, v1, n, d=-0.01, hold=True):
    """padded leather between dark rims, a pull on each"""
    for a, b in cuts(u0, u1, (u1 - u0) / n):
        a += 0.06; b -= 0.06; K.rim(f, cham(a, v0, b, v1, 0.12), cham(a + 0.05, v0 + 0.05, b - 0.05, v1 - 0.05, 0.10), d + 0.045, FRAME, d, d - 0.01, 0.012, host=c); K.pad(f, a + 0.052, v0 + 0.052, b - 0.052, v1 - 0.052, d - 0.004, d + 0.04, LEATHER, 0.035, 0.08, 4, host=c, uv='unit', kind=1)
        if hold: pull(K, f, c, (a + b) / 2, v0 + 0.36, 0.6, d + 0.075)
def hand(K, f, c, a, b, n):
    """the brass handrail"""
    d = 0.09; K.rod(f.at(a, 1.1, d), f.at(b, 1.1, d), 0.032, BRASS, 12, host=c, spot=[(a, 1.1), (b, 1.1)], caps=False)
    for u in np.linspace(a + 0.4, b - 0.4, n): K.lathe(f.at(u, 1.1, -0.01), f.n, [(0.06, 0.0), (0.06, 0.012), (0.018, 0.02), (0.018, d - 0.01)], BRASS, 10, host=c, spot=(u, 0.98), low=1); K.lathe(f.at(u - 0.035, 1.1, d), f.u, [(0.032, 0.0), (0.04, 0.004), (0.04, 0.066), (0.032, 0.07)], BRASS, 12, host=c, spot=(u, 1.14), low=2)
def h_bay(what):
    """one bay of a wall, its middle at the origin, the wall behind it (-z), what is in front of it at +z"""
    def go(K):
        o, al = (0, 0, 0), (1, 0, 0); f = wall(o, al); h = BW / 2; a, b = -h + 0.57, h - 0.57; m = 0.0; run = [(a, b)]; door = 0.8125; c = K.field(f, -h, 0.0, h, BELT, 1.25); hc = K.field(f, -h, BELT, h, HW, 0.8)
        if what == 'd':
            run = [(a, door - 2.66), (door + 2.66, b)]; [K.quad(f, *q, DARK, -0.05, host=c) for q in [(-h, 0.0, door - 2.4, BELT), (door + 2.4, 0.0, h, BELT), (door - 2.4, 6.0, door + 2.4, BELT)]]
            O = [(-2.62, 0.0), (2.62, 0.0), (2.62, 5.72), (1.72, 6.62), (-1.72, 6.62), (-2.62, 5.72)]; N = [(-1.72, 0.0), (1.72, 0.0), (1.72, 4.86), (0.86, 5.72), (-0.86, 5.72), (-1.72, 4.86)]; g = F(f.at(door, 0, 0), f.u, f.v); mix = lambda t: poly([(p[0] * (1 - t) + q[0] * t, p[1] * (1 - t) + q[1] * t) for p, q in zip(O, N)])
            c2 = K.rim(g, poly(O), poly(N), 0.14, FRAME, -0.05, -0.16, 0.035, k=1.6); K.rim(g, mix(0.55), mix(0.58), 0.146, BRASS, 0.14, 0.14, 0.002, host=c2, low=1); [upright(K, F(g.at(s * 2.32, 0, 0.14), g.u, g.v), c, 0.0, 0.8, 5.0, 0.12, 0.0) for s in (-1, 1)]; K.bar(g, -0.8, 6.05, 0.8, 6.17, 0.17, SEAM, 0.14, 0.01, 0.04, shed=1.0)
        else: K.quad(f, -h, 0.0, h, BELT, DARK, -0.05, host=c)
        for p, q in run:   # up to the belt: the slope with its light, plates, a rail, leather, plates
            w = q - p; foot2(K, o, al, p, q); n = max(1, round(w / 2.6)); skin(K, f, c, p, q, [(0.47, 1.262)], n); hand(K, f, c, p, q, n + 1); stores(K, f, c, p, q, 1.40, 3.70, n); n = max(1, round(w / 3.5)); skin(K, f, c, p, q, [(1.276, 1.39), (3.71, 3.84)], 1); skin(K, f, c, p, q, [(3.86, BELT - 0.02)], n)
            for r in range(n): louvre(K, f, c, p + w * (r + 0.5) / n, 5.9, 1.9, 0.66, d=-0.01, n=6)
        c3 = K.plate(f, rect(a - 0.02, BELT, b + 0.02, BELT + 0.48), 0.10, FRAME, -0.03, 0.02, k=0.9)
        for v in (0.09, 0.39): K.plate(f, rect(a, BELT + v - 0.014, b, BELT + v + 0.014), 0.105, BRASS, 0.10, 0.0, host=c3, low=1)
        v0 = BELT + 0.50; c = hc
        if what in 'nw':
            w0, w1 = (7.62, 17.52) if what == 'n' else (7.92, 15.0); W1 = 4.72; M = 0.34; port(K, f, c, m, w0, w1, W1, 2.3 if what == 'n' else 1.8)
            for y0, y1 in [(v0, w0 - M - 0.01), (w1 + M + 0.01, TOP)] if what == 'n' else [(v0, w0 - M - 0.01), (w1 + M + 0.01, 16.8), (16.82, TOP)]: K.quad(f, -h, y0 - (0.55 if y0 == v0 else 0.2), h, y1 + 0.2, DARK, -0.05, host=c); skin(K, f, c, a, b, [(y0, y1)], 3)
            for p, q in [(-h, m - W1 - M - 0.01), (m + W1 + M + 0.01, h)]: K.quad(f, p - (0.04 if p > 0 else 0.0), v0, q + (0.04 if p < 0 else 0.0), TOP, DARK, -0.055, host=c); skin(K, f, c, max(p, a), min(q, b), [(w0 - M, (w0 + w1) / 2 - 0.01), ((w0 + w1) / 2 + 0.01, w1 + M)], 1)
        else:
            K.quad(f, -h, BELT, h, HW, DARK, -0.05, host=c)
            if what == 'd': skin(K, f, c, a, b, [(v0, 8.55), (13.35, 15.8), (15.82, TOP)], 4); skin(K, f, c, a, b, [(8.57, 8.75), (13.1, 13.33)], 1); screen(K, f, c, m, 10.92, 9.9, 3.9, d=-0.01, picture=3, desk=False)   # (the ship's plan, over the door)
            else:
                r = [(v0, 9.6), (9.62, 12.55), (12.57, 15.4), (15.42, TOP)]; skin(K, f, c, a, b, [r[0], r[2], r[3]], 3)
                if what == 'a': K.quad(f, a, 9.63, b, 12.54, FRAME, -0.012, host=c); stores(K, f, c, a, b, 9.75, 12.42, 4, hold=False); [louvre(K, f, c, a + (b - a) * (i + 0.5) / 3, 16.9, 1.9, 0.8, d=-0.01, n=6) for i in range(3)]
                else: skin(K, f, c, a, b, [r[1]], 3); screen(K, f, c, m, 11.05, 6.0, 2.25, d=-0.01, picture=2, desk=False); [louvre(K, f, c, m + s * 3.5, 14.0, 2.0, 0.8, d=-0.01, n=6) for s in (-1, 1)]
        # the cut at the top, a long light in it washing the wall
        g = F(f.at(0, TOP, 0), f.u, nrm(f.n + f.v)); L = 0.5 * R2; c4 = K.field(g, a, 0.0, b, L, 0.9); K.quad(g, a - 0.02, 0.0, b + 0.02, L, FRAME, 0.0, host=c4)
        K.rim(g, cham(a + 0.35, 0.10, b - 0.35, L - 0.10, 0.10), cham(a + 0.47, 0.20, b - 0.47, L - 0.20, 0.05), 0.05, FRAME, 0.0, 0.0, 0.015, host=c4, low=1); K.bar(g, a + 0.48, 0.21, b - 0.48, L - 0.21, 0.045, STRIP, 0.0, 0.015, 0.06, shed=1.0)
        K.quad(F(f.at(0, 0, 0.5), f.u, f.v), a - 0.02, TOP + 0.5, b + 0.02, HW + 0.25, FRAME, 0.0, k=0.9)
    return go
def h_pilaster(K):
    """a pilaster: a line of light up it, brass either side, a foot and a head"""
    g = wall((0, 0, 0), (1, 0, 0)); c = K.plate(g, rect(-0.55, 0.0, 0.55, HW + 0.3), 0.55, FRAME, 0.0, 0.04, k=(0.8, 0.6)); K.plate(g, rect(-0.70, 0.0, 0.70, 0.95), 0.68, FRAME, 0.5, 0.04, k=0.9); K.plate(g, rect(-0.70, TOP - 0.25, 0.70, HW + 0.1), 0.68, FRAME, 0.5, 0.04, k=0.9)
    for p, q in cuts(1.4, TOP - 0.7, 5.4): K.bar(g, -0.075, p + 0.01, 0.075, q - 0.01, 0.58, SEAM, 0.55, 0.01, 0.0, shed=1.0)
    for s in (-1, 1): K.plate(g, rect(s * 0.20 - 0.016, 1.0, s * 0.20 + 0.016, TOP - 0.3), 0.556, BRASS, 0.55, 0.0, host=c, low=1)
    for v in (0.80, TOP - 0.10): K.plate(g, rect(-0.70, v - 0.02, 0.70, v + 0.02), 0.687, BRASS, 0.68, 0.0, k=0.4, low=1)
    for v in np.arange(1.6, TOP - 0.6, 2.4): [K.bolt(g, s * 0.40, v, 0.55, c, 0.03, 0.014) for s in (-1, 1)]
def h_posts(K):   # the four corners' posts
    for sx in (-1, 1):
        for sz in (-1, 1): K.box(*sorted_([sx * (HX - 0.62), sx * (HX + 0.05)], [0.0, HW + 0.3], [sz * (HZ - 0.62), sz * (HZ + 0.05)]), FRAME, 0.04, k=0.7)
def sorted_(x, y, z): return min(x), min(y), min(z), max(x), max(y), max(z)

# ---- the roof ----
def slant(sd): A, D = half(sd, HX, HZ); al, n = SIDES[sd]; n = np.array(n, float); return F(-n * D + (0, HW, 0), al, nrm(n * D + (0, HA - HW, 0))), A, math.hypot(D, HA - HW)   # one of its faces: u along the wall, v up the slope, out of it into the hall
def beam(K, f, L, w0, w1, d, light=True, k=(0.35, 0.7), x0=0.0, lw=0.22):
    """a rib of the roof along f's u, narrower towards its end: dark, brass along its edges, a long light under it"""
    W = lambda x, s, m=0.0: s * ((w0 + (w1 - w0) * x / L) / 2 - m); c = K.plate(f, poly([(x0, W(x0, -1)), (L, W(L, -1)), (L, W(L, 1)), (x0, W(x0, 1))]), d, FRAME, 0.0, 0.03, k=k)
    for s in (-1, 1): q = [(x0, W(x0, s, 0.09) - 0.013), (L, W(L, s, 0.05) - 0.013), (L, W(L, s, 0.05) + 0.013), (x0, W(x0, s, 0.09) + 0.013)]; K.plate(f, poly(q), d + 0.004, BRASS, d, 0.0, host=c, low=2, side=False)
    if light: n = max(1, int(L / 14)); [K.bar(f, a + 0.02, -lw / 2, b - 0.02, lw / 2, d + 0.025, STRIP, d, 0.008, 0.0, shed=1.0) for a, b in cuts(x0 + 0.9, L - 0.4, (L - x0 - 1.3) / n)]
def h_roof(sd):
    """what carries the glass, one face of it: a rib from every pilaster and one up the corner to its right, a light along each; its share of four rings of beams and of the dark crown"""
    def go(K):
        f, A, L = slant(sd)
        for i in range(1, 8):
            u = A * (i / 4 - 1); e = nrm((-u, L)); w = f.dirs(e[0], e[1]); g = F(f.at(u, 0.0), w, np.cross(f.n, w)); beam(K, g, math.hypot(u, L) * CROWN, 0.95, 0.34, 0.60)
        for t in (0.2, 0.4, 0.6, CROWN):
            cr = t == CROWN; h = (0.70 if cr else 0.50); d = 0.66 if cr else 0.44; e = A * (1 - t)
            for u0, u1 in cuts(-e, e, e / 4): c = K.plate(f, rect(u0, t * L - h / 2, u1, t * L + h / 2), d, FRAME, 0.0, 0.025, k=(0.5, 0.7)); K.plate(f, rect(u0, t * L - 0.02, u1, t * L + 0.02), d + 0.004, BRASS, d, 0.0, host=c, low=2, side=False)
        # the crown's face
        c = K.field(f, -A * (1 - CROWN), CROWN * L, A * (1 - CROWN), L); e = A * (1 - CROWN); P = lambda a0, a1, v0, v1: poly([(a0 * e * (1 - (v0 - CROWN * L) / (L * (1 - CROWN))), v0), (a1 * e * (1 - (v0 - CROWN * L) / (L * (1 - CROWN))), v0), (a1 * e * (1 - (v1 - CROWN * L) / (L * (1 - CROWN))), v1), (a0 * e * (1 - (v1 - CROWN * L) / (L * (1 - CROWN))), v1)])
        H_ = L * (1 - CROWN); vs = [CROWN * L + 0.25, CROWN * L + H_ * 0.36, CROWN * L + H_ * 0.68, L - 0.05]; K.plate(f, P(-1, 1, CROWN * L, L - 0.02), 0.20, DARK, 0.20, 0.0, host=c, side=False)
        for j in range(3):
            n = (8, 6, 2)[j]
            for i in range(n): K.plate(f, P(-1 + 2 * i / n + 0.004, -1 + 2 * (i + 1) / n - 0.004, vs[j] + 0.01, vs[j + 1] - 0.01), 0.26, (CEIL, GOLD, CEIL)[j], 0.20, 0.012, host=c, side=False)
        for x in (-0.5, 0.0, 0.5): u = x * e; K.rim(f, cham(u - 0.95, vs[0] + 0.55, u + 0.95, vs[0] + 1.55, 0.3), cham(u - 0.75, vs[0] + 0.75, u + 0.75, vs[0] + 1.35, 0.2), 0.40, FRAME, 0.26, 0.26, 0.03, k=0.8); K.bar(f, u - 0.76, vs[0] + 0.74, u + 0.76, vs[0] + 1.36, 0.36, STRIP, 0.26, 0.02, 0.18, shed=1.0)
        sx, sz = (1, -1) if sd == 'n' else (-1, -1); o = np.array([sx * HX, HW, sz * HZ]); v = np.array([0, HA, 0]) - o; n = nrm(slant('e' if sx > 0 else 'w')[0].n + slant('n')[0].n); w = nrm(v); beam(K, F(o, w, np.cross(n, w)), np.linalg.norm(v) * CROWN, 1.30, 0.50, 0.80, lw=0.28)
    return go

# ---- the pillars: h half their width, y high; the outer four carry the roof, the inner end in a lamp
def pillar(h, y, holds):
    def go(K):
        cut = 0.30; e = h - cut; hi = y - (3.0 if holds else 0.9); bands = [v for v in np.arange(6.0, hi - 1.0, 6.0)]
        for t in range(4):
            with K.at(0, 0, 0, 90 * t):
                f = wall((0, 0, h), (1, 0, 0)); c = K.field(f, -e, 0.0, e, y, (0.8, 0.6)); vs = [0.9] + bands + [hi]
                for a, b in zip([0.0] + bands, bands + [y]): K.quad(f, -e, a, e, b, FRAME, 0.0, host=c)
                for a, b in zip(vs[:-1], vs[1:]): K.plate(f, cham(-e + 0.20, a + 0.42, e - 0.20, b - 0.42, 0.22), 0.05, GOLD, 0.0, 0.02, host=c); K.plate(f, rect(-0.02, a + 0.44, 0.02, b - 0.44), 0.054, DARK, 0.05, 0.0, host=c, low=1, side=False)
                g = F(f.at(e, 0, 0), nrm((1, 0, -1)), (0, 1, 0)); cw = cut * R2; c2 = K.field(g, 0.0, 0.0, cw, y, (0.8, 0.6)); [K.quad(g, 0.0, a, cw, b, FRAME, 0.0, host=c2) for a, b in zip([0.0] + bands, bands + [y])]
                for a, b in zip([1.25] + [q + 0.35 for q in bands], [q - 0.35 for q in bands] + [hi - 0.5]): K.bar(g, cw / 2 - 0.06, a, cw / 2 + 0.06, b, 0.02, SEAM, 0.0, 0.008, 0.0, shed=0.8)
                for v in bands:   # a collar with two lines of brass
                    K.plate(f, rect(-e, v - 0.26, e, v + 0.26), 0.08, FRAME, 0.0, 0.02, host=c); K.plate(g, rect(0.0, v - 0.26, cw, v + 0.26), 0.08, FRAME, 0.0, 0.02, host=c2)
                    for s in (-0.17, 0.17): K.plate(f, rect(-e, v + s - 0.025, e, v + s + 0.025), 0.09, BRASS, 0.08, 0.004, host=c, low=1); K.plate(g, rect(0.0, v + s - 0.025, cw, v + s + 0.025), 0.09, BRASS, 0.08, 0.004, host=c2, low=1)
        m = h + 0.35; q = h + 0.30; f = flat(); K.plate(f, cham(-m, -m, m, m, 0.34), 0.72, FRAME, 0.0, 0.05, k=0.9); K.plate(f, cham(-h - 0.16, -h - 0.16, h + 0.16, h + 0.16, 0.32), 0.90, FRAME, 0.7, 0.05, k=0.7)   # its foot
        for t in range(4):
            with K.at(0, 0, 0, 90 * t): w = wall((0, 0, m), (1, 0, 0)); K.bar(w, -m + 0.5, 0.52, m - 0.5, 0.58, 0.01, GUIDE, -0.02, 0.004, 0.0, shed=0.8)
        g = flat((0, hi, 0)); K.plate(g, cham(-q, -q, q, q, 0.32), 0.8, FRAME, 0.0, 0.05, k=0.8); u = under((0, hi, 0)); K.quad(u, -q + 0.1, -q + 0.1, q - 0.1, q - 0.1, FRAME, 0.0, k=0.6)
        if not holds:
            for t in range(4):
                with K.at(0, 0, 0, 90 * t): w = wall((0, 0, h - 0.12), (1, 0, 0)); K.bar(w, -h + 0.3, y + 0.02, h - 0.3, y + 0.58, 0.02, LAMP, -0.05, 0.02, 0.0, shed=1.0)
            K.plate(flat((0, y - 0.12, 0)), cham(-h - 0.05, -h - 0.05, h + 0.05, h + 0.05, 0.3), 0.14, FRAME, 0.0, 0.03, k=0.6); K.plate(flat((0, y + 0.58, 0)), cham(-h - 0.1, -h - 0.1, h + 0.1, h + 0.1, 0.3), 0.16, FRAME, 0.0, 0.03, k=0.6); K.quad(under((0, y + 0.58, 0)), -h, -h, h, h, FRAME, 0.0, k=0.6)
            for sx in (-1, 1):
                for sz in (-1, 1): K.rod((sx * (h - 0.2), y, sz * (h - 0.2)), (sx * (h - 0.2), y + 0.6, sz * (h - 0.2)), 0.05, BRASS, 10)
    return go

# ---- the gravity device: its dais at the bottom of the pit, the housing at its foot, eight copper rods and brass rings up its column of light, its head
CORE_R, CORE_0, CORE_1 = 1.2, -11.65, 44.4
def loop(K, y, r0, r1, h, mat, n=40, x=0.0, z=0.0, **k):
    """a ring lying flat, r0 to r1, its section with its corners taken off"""
    b = min(0.03, h * 0.3); K.lathe((x, y, z), (0, 1, 0), [(r0, b), (r0 + b, 0.0), (r1 - b, 0.0), (r1, b), (r1, h - b), (r1 - b, h), (r0 + b, h), (r0, h - b), (r0, b)], mat, n, smooth=False, **k)
def h_dais(K):
    R = 3.5; f = flat((0, PB, 0)); c = K.plate(f, cham(-R, -R, R, R, 0.02), 0.35, FRAME, 0.0, 0.04, k=2.2); t = flat((0, CORE_0, 0))
    for i in range(4):
        with K.at(0, 0, 0, 90 * i):
            for a, b in [(-3.2, -1.07), (-1.05, 1.05), (1.07, 3.2)]: K.plate(t, poly([(a, -3.2), (b, -3.2), (max(-2.25, min(2.25, b)), -2.25), (max(-2.25, min(2.25, a)), -2.25)]), 0.008, GOLD, 0.0, 0.006, host=c, side=False)
            w = wall((0, 0, R), (1, 0, 0)); K.bar(w, -R + 0.25, PB + 0.14, R - 0.25, PB + 0.21, 0.012, GUIDE, -0.02, 0.005, 0.0, shed=1.6); line(K, t, -R + 0.06, -R + 0.05, R - 0.12, -R + 0.11, 0.004, shed=0.0, top=False)
    C, H0 = 2.1, 0.9; g = flat((0, CORE_0, 0)); K.plate(g, cham(-C, -C, C, C, 0.5), H0 - 0.12, FRAME, 0.0, 0.04, k=2.2); c = K.plate(g, cham(-C + 0.12, -C + 0.12, C - 0.12, C - 0.12, 0.48), H0, FRAME, H0 - 0.14, 0.04, k=2.2)
    for i in range(8):   # its eight sides: gold, a grille; the light round its top
        s = 1.55 if i % 2 == 0 else 0.33
        with K.at(0, 0, 0, 45 * i): d = C if i % 2 == 0 else (C - 0.25) * R2; w = wall((0, CORE_0, d), (1, 0, 0)); cw = K.field(w, -s, 0.0, s, H0, 2.2); K.plate(w, cham(-s + 0.10, 0.12, s - 0.10, H0 - 0.22, 0.06), 0.02, GOLD, -0.01, 0.010, host=cw); (louvre(K, w, cw, 0.0, 0.40, 1.5, 0.30, d=0.02, n=5) if i % 2 == 0 else None); K.bar(w, -s + 0.04, H0 - 0.115, s - 0.04, H0 - 0.055, -0.09, SEAM, -0.13, 0.006, 0.0, shed=1.6)
    y = CORE_0 + H0; loop(K, y, 1.34, 1.92, 0.16, FRAME, 48, k=1.0); loop(K, y + 0.16, 1.40, 1.80, 0.10, BRASS, 48, k=0.8)
    for i in range(8): a = i / 8 * TAU; p = (1.55 * math.cos(a), 1.55 * math.sin(a)); K.rod((p[0], y, p[1]), (p[0], CORE_1, p[1]), 0.10, COPPER, 14, k=(0.12, 0.6), caps=False); K.lathe((p[0], y + 0.24, p[1]), (0, 1, 0), [(0.10, 0.0), (0.17, 0.0), (0.17, 0.22), (0.10, 0.30)], FRAME, 14, k=0.6, low=1)
    q = CORE_0 + 2.5
    while q < CORE_1 - 1.0: loop(K, q - 0.13, 1.38, 1.76, 0.26, BRASS, 40, k=(0.7, 1.0)); loop(K, q - 0.045, 1.755, 1.80, 0.09, FRAME, 40, k=0.4, low=1); q += 4.5
    for i in range(4):   # its head, up in the crown
        with K.at(0, 0, 0, 90 * i): w = wall((0, CORE_1, 1.8), (1, 0, 0)); cw = K.field(w, -1.8, -0.1, 1.8, 1.6, 0.9); K.quad(w, -1.8, 0.0, 1.8, 1.6, FRAME, 0.0, host=cw); K.plate(w, cham(-1.55, 0.2, 1.55, 1.4, 0.15), 0.03, GOLD, 0.0, 0.015, host=cw)
    K.quad(under((0, CORE_1, 0)), -1.8, -1.8, 1.8, 1.8, FRAME, 0.0, k=0.9); loop(K, CORE_1 - 0.35, 1.30, 2.10, 0.36, BRASS, 48, k=0.8)
def ring(R, n):
    """a ring of light: dark, a line of light along its two edges, n lanterns on it (turning, so its light is the same all round)"""
    def go(K):
        m = 72 if R > 5 else 48; s = 0.20 if R > 5 else 0.15; loop(K, -s, R - s, R + s, 2 * s, FRAME, m, k=0.8)
        for r0, r1, y in [(R - s - 0.03, R - s + 0.02, 0.0), (R + s - 0.02, R + s + 0.03, 0.0)]: K.lathe((0, y - 0.05, 0), (0, 1, 0), [(r0, 0.0), (r1, 0.0), (r1, 0.10), (r0, 0.10), (r0, 0.0)], GLOW, m, smooth=False, k=0.02, kind=STRIP)
        K.lathe((0, -s - 0.006, 0), (0, 1, 0), [(R - 0.03, 0.02), (R - 0.03, 0.0), (R + 0.03, 0.0), (R + 0.03, 0.02)], BRASS, m, smooth=False, k=0.3, low=1)
        for i in range(24):
            a = (i + 0.5) / 24 * TAU; L = R * math.tan(TAU / 48); u = np.array([-math.sin(a), 0, math.cos(a)]); o = np.array([math.cos(a), 0, math.sin(a)])
            for q, sg in ((R + s + 0.04, 1), (R - s - 0.04, -1)): g = F(o * q, u * -sg, (0, 1, 0)); K.light(g, -L, -0.05, L, 0.05, 0.0, STRIP, 0.8)
        for i in range(n):
            with K.at(0, 0, 0, 360 / n * i):
                h = 0.46 if R > 5 else 0.36; w = h * 0.74
                for y0, y1, e in [(-h, -h + 0.10, w), (h - 0.10, h, w), (-h - 0.05, -h, w * 0.6), (h, h + 0.05, w * 0.6)]: K.box(R - e, y0, -e, R + e, y1, e, FRAME, 0.02, bottom=True)
                for t in range(4):
                    b = [(R + w - 0.10, 0, 0), (R, 0, -w + 0.10), (R - w + 0.10, 0, 0), (R, 0, w - 0.10)][t]; al = [(0, 0, -1), (-1, 0, 0), (0, 0, 1), (1, 0, 0)][t]; g = wall(b, al); K.bar(g, -w + 0.14, -h + 0.10, w - 0.14, h - 0.10, 0.02, LAMP, -0.06, 0.02, 0.0, shed=1.0)
                for sx in (-1, 1):
                    for sz in (-1, 1): K.rod((R + sx * (w - 0.08), -h + 0.08, sz * (w - 0.08)), (R + sx * (w - 0.08), h - 0.08, sz * (w - 0.08)), 0.035, BRASS, 8, caps=False)
    return go

# ---- loose things ----
def cargo(kind):
    """a stack 2.6 m (x) by 5.2 m (z), 5.4 m high, two of them one on the other: 0 gold plates in dark frames, 1 great leather trunks with brass corners"""
    def go(K):
        X, Z, Y = 1.3, 2.6, 2.7
        for j in range(2):
            y0 = j * Y + (0.03 if j else 0.0); y1 = (j + 1) * Y - (0.03 if j == 0 else 0.0); K.box(-X + 0.08, y0, -Z + 0.08, X - 0.08, y1 - 0.02, Z - 0.08, DARK, 0.0, k=0.5)
            for t in range(4):
                with K.at(0, 0, 0, 90 * t):
                    a, b = (X, Z) if t % 2 == 0 else (Z, X); f = wall((0, 0, b), (1, 0, 0)); c = K.field(f, -a, y0, a, y1, 1.0); long = t % 2 == 1; e = 0.15
                    K.rim(f, rect(-a, y0, a, y1), rect(-a + e, y0 + e, a - e, y1 - e), 0.0, FRAME, -0.08, -0.08, 0.02, host=c); us = cuts(-a + e + 0.01, a - e - 0.01, 1.2)
                    if kind == 0:
                        for p, q in us: K.plate(f, cham(p + 0.012, y0 + e + 0.012, q - 0.012, y1 - e - 0.012, 0.05), -0.03, GOLD, -0.08, 0.014, host=c); [K.plate(f, cham(p + 0.16, v - 0.05, q - 0.16, v + 0.05, 0.03), -0.012, GOLD, -0.03, 0.012, host=c, low=1) for v in np.linspace(y0 + 0.55, y1 - 0.55, 5)]
                        if not long:   # its doors: two bars with their handles, a plate with its number
                            for s in (-0.42, 0.42): K.rod(f.at(s, y0 + 0.18, 0.0), f.at(s, y1 - 0.18, 0.0), 0.022, BRASS, 10, host=c, spot=(s, (y0 + y1) / 2)); [K.lathe(f.at(s, v - 0.05, 0.0), (0, 1, 0), [(0.022, 0.0), (0.045, 0.01), (0.045, 0.09), (0.022, 0.10)], FRAME, 10, host=c, spot=(s, v), low=1) for v in (y0 + 0.4, y1 - 0.4)]; K.box_(f, s - 0.02, (y0 + y1) / 2 - 0.05, s + 0.26, (y0 + y1) / 2 + 0.02, 0.03, BRASS, c)
                            K.plate(f, cham(-0.26, y1 - 0.72, 0.26, y1 - 0.44, 0.04), -0.004, CREAM, -0.03, 0.006, host=c, tint=0.8)
                    else:
                        for p, q in us: K.pad(f, p + 0.01, y0 + e + 0.01, q - 0.01, y1 - e - 0.01, -0.08, -0.02, LEATHER, 0.035, 0.07, 6, host=c)
                        for v in (y0 + 0.78, y1 - 0.78): K.plate(f, rect(-a, v - 0.055, a, v + 0.055), 0.022, LEATHER, -0.03, 0.012, host=c, tint=0.55); K.rim(f, rrect(-0.11, v - 0.085, 0.11, v + 0.085, 0.03, 3), rrect(-0.075, v - 0.045, 0.075, v + 0.045, 0.02, 3), 0.034, BRASS, 0.02, 0.02, 0.006, host=c, low=1)
                    for su in (-1, 1):   # brass on its corners
                        for y, s in ((y0, 1), (y1, -1)): z = [(a - 0.42, 0.0), (a, 0.0), (a, 0.42), (a - 0.16, 0.42), (a - 0.16, 0.16), (a - 0.42, 0.16)]; z = [(su * p, y + s * q) for p, q in z]; z = z if su * s > 0 else z[::-1]; K.plate(f, poly(z), 0.012, BRASS, -0.02, 0.010, host=c); [K.bolt(f, su * p, y + s * q, 0.012, c, 0.02, 0.01, FRAME) for p, q in ((a - 0.34, 0.08), (a - 0.08, 0.08), (a - 0.08, 0.34))]
            t = flat((0, y1, 0)); c = K.field(t, -X, -Z, X, Z, 0.6); K.rim(t, rect(-X, -Z, X, Z), rect(-X + 0.15, -Z + 0.15, X - 0.15, Z - 0.15), 0.0, FRAME, -0.05, -0.05, 0.02, host=c)
            for p, q in cuts(-Z + 0.17, Z - 0.17, 1.2): K.plate(t, cham(-X + 0.17, p + 0.01, X - 0.17, q - 0.01, 0.04), -0.02, GOLD if kind == 0 else LEATHER, -0.05, 0.012, host=c, tint=0.9)
    return go
def lid(K):
    """one leaf of a floor hatch, 1.2 (x) by 2.4 m, its middle at the origin: the other is the same turned about (their seam at x +0.6)"""
    f = flat(); c = K.field(f, -0.6, -1.2, 0.6, 1.2, 2.2); K.plate(f, rect(-0.597, -1.197, 0.597, 1.197), 0.050, FRAME, 0.012, 0.010, host=c)
    for a, b in [(-1.08, -0.38), (-0.35, 0.35), (0.38, 1.08)]: K.plate(f, cham(-0.48, a, 0.44, b, 0.06), 0.058, GOLD, 0.050, 0.006, host=c, tint=0.85); [K.plate(f, rect(u - 0.02, a + 0.12, u + 0.02, b - 0.12), 0.064, FRAME, 0.058, 0.003, host=c, low=1) for u in (-0.3, -0.12, 0.06, 0.24)]
    K.plate(f, rect(0.555, -1.19, 0.592, 1.19), 0.054, BRASS, 0.05, 0.002, host=c, low=1); [K.bolt(f, u, v, 0.050, c, 0.02, 0.008) for u in (-0.54, 0.50) for v in (-1.1, -0.36, 0.36, 1.1)]
def beacon(K):
    """what a red warning light sits in, high on a wall, its middle 0.35 m off the wall behind it (-z): a dark plate, a brass cage (the light is the game's: 0.7 x 0.44 x 0.5 m)"""
    f = wall((0, 0, -0.35), (1, 0, 0)); K.plate(f, cham(-0.62, -0.46, 0.62, 0.46, 0.14), 0.07, FRAME, 0.0, 0.02, k=2.0); [K.bolt(f, s * 0.52, t * 0.24, 0.07, 0, 0.03, 0.014) for s in (-1, 1) for t in (-1, 1)]
    for y in (-0.25, 0.25): K.box(-0.42, y - 0.03, -0.29, 0.42, y + 0.03, 0.29, FRAME, 0.015, bottom=True, k=1.5)
    for x in (-0.38, -0.13, 0.13, 0.38): K.rod((x, -0.24, 0.265), (x, 0.24, 0.265), 0.018, BRASS, 8, caps=False)
    for s in (-1, 1): K.rod((s * 0.38, -0.24, 0.0), (s * 0.38, 0.24, 0.0), 0.018, BRASS, 8, caps=False)
