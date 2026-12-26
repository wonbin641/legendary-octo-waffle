"""the corridor's pieces, after the owner's corridor (an octagon in amber gold, ribs of dark brown metal, leather, brass, two bright
strips along a dark ceiling, a thin line of light at the foot of each wall, windows onto the stars with a bench before them): one bay 4 m
long in its own axes (walking towards -z: the left wall at x -5, the right at x +5, the floor at 0, the ceiling at 6). The corridor's
two legs are made of these (the west one a twentieth narrower): a floor-and-ceiling piece, a left wall, a right wall."""
from kit import *

W = 5.0; H = 6.0; BAY = 4.0       # half the width, the height, a bay's length
SLOPE = 0.45; CHAM = 1.3          # the slope at the wall's foot, the cut at its top (both 45 degrees)
SKIN = 0.05                       # the gold panels lie this far behind the wall's plane (the ribs stand proud of it)
RIB = 0.17                        # half a rib's width
UNDER_F = 0.12                    # how far a rib's foot goes on under the floor
IN = BAY / 2 - 0.235              # where a bay's panels end, by the ribs' flanges
STRIP, GUIDE, SCRN, SEAM, LAMP, RED, HELP, STAR = range(8)   # the lights' kinds
OCT = [(W - SLOPE, 0.0), (W, SLOPE), (W, H - CHAM), (W - CHAM, H), (-W + CHAM, H), (-W, H - CHAM), (-W, SLOPE), (-W + SLOPE, 0.0)]
R2 = math.sqrt(2.0)

def wall_f(side):   # the wall's plane (side -1 left, 1 right): u to the right as you face it, v up, its zero on the floor at the bay's middle
    return wall((side * W, 0, 0), (0, 0, side))
def slope_f(side): return F((side * (W - SLOPE), 0, 0), (0, 0, side), (side, 1, 0))
def cham_f(side): return F((side * W, H - CHAM, 0), (0, 0, side), (-side, 1, 0))

RIB_SECTION = [(-0.09, -0.235), (0.012, -0.235), (0.022, -0.225), (0.022, -RIB), (0.128, -RIB), (0.146, -0.152), (0.146, -0.05), (0.132, -0.04), (0.132, 0.04), (0.146, 0.05),
    (0.146, 0.152), (0.128, RIB), (0.022, RIB), (0.022, 0.225), (0.012, 0.235), (-0.09, 0.235)]
def rib(K, z, w=W, h=H, slope=SLOPE, cham=CHAM, bolts=True, floor=True, k=0.75, feet=None):
    """a dark rib round the octagon at z, a line of brass let into its face, bolts along its flanges, its sill across the floor"""
    f = F((0, 0, z), (1, 0, 0), (0, 1, 0)); pts = [(w - slope - UNDER_F, -UNDER_F), (w, slope), (w, h - cham), (w - cham, h), (-w + cham, h), (-w, h - cham), (-w, slope), (-w + slope + UNDER_F, -UNDER_F)]   # (its feet go on into the floor)
    sec = RIB_SECTION if K.q == 2 else ([(-0.09, -0.235), (0.02, -0.235), (0.02, -RIB), (0.128, -RIB), (0.146, -0.152), (0.146, 0.152), (0.128, RIB), (0.02, RIB), (0.02, 0.235), (-0.09, 0.235)] if K.q == 1 else [(-0.09, -RIB), (0.146, -RIB), (0.146, RIB), (-0.09, RIB)])
    cs = K.hoop(f, pts, sec, FRAME, k=k)
    K.hoop(f, pts, [(0.130, -0.017), (0.139, -0.011), (0.139, 0.011), (0.130, 0.017)], BRASS, k=0.3, low=1)
    if bolts and K.q == 2:
        for g in range(7):
            a = np.array(pts[g]); b = np.array(pts[g + 1]); e = nrm(b - a); L = np.linalg.norm(b - a); nin = np.array([-e[1], e[0]]); n = max(1, int(round((L - 0.24) / 0.62)))
            q = F(f.at(a[0], a[1]), f.dirs(e[0], e[1]), -f.n)   # (along the side, across the rib; its n points in)
            if q.n @ f.dirs(nin[0], nin[1]) < 0: q = F(q.o, -q.u, q.v); sgn = -1.0
            else: sgn = 1.0
            t0 = UNDER_F * R2 if g == 0 else 0.0; L_ = L - (UNDER_F * R2 if g in (0, 6) else 0.0)   # (above the floor)
            for i in range(n + 1):
                t = t0 + 0.12 + (L_ - 0.24) * i / n
                for zz in (-0.198, 0.198): bolt_at(K, q, sgn * t, zz, 0.022, cs[g], (t, 0.12 if zz > 0 else 0.86), 0.013, 0.008)
    if floor: sill(K, z, w - slope)
def bolt_at(K, f, u, v, d, host, cs, r=0.014, h=0.008, mat=BRASS, n=6):
    """a bolt lit as the spot cs of a chart that is not this frame's own"""
    if K.q < 2: return
    a = np.arange(n) / n * TAU + K.brng.uniform(0, 1); cu, su = np.cos(a), np.sin(a); rr = r * 0.8
    P = np.concatenate([f.at(u + cu * r, v + su * r, np.full(n, d)), f.at(u + cu * rr, v + su * rr, np.full(n, d + h)), f.at(np.array([u]), np.array([v]), np.array([d + h * 1.12]))])
    N = np.concatenate([nrm(f.dirs(cu, su, np.full(n, 0.35))), nrm(f.dirs(cu * 0.4, su * 0.4, np.full(n, 1.0))), f.n[None]]); tr = []
    for i in range(n): j = (i + 1) % n; tr += [(i, j, n + j), (i, n + j, n + i), (n + i, n + j, 2 * n)]
    K.add(P, N, tr, mat, np.zeros((2 * n + 1, 2)), np.broadcast_to(np.asarray(cs, float), (2 * n + 1, 2)), host, 1.0, 0.5, lay=False)
def sill(K, z, w, host=None):
    """a rib's band across the floor: a dark plate hardly proud of it, two grooves and a line of brass along it"""
    f = flat((0, 0, z)); c = K.field(f, -w, -0.235, w, 0.235) if host is None else host
    K.plate(f, rect(-w, -0.235, w, 0.235), 0.006, FRAME, 0.0, 0.004, host=c, tint=0.9)
    for v in (-0.11, 0.11): K.plate(f, rect(-w, v - 0.006, w, v + 0.006), 0.0066, DARK, 0.0066, 0.0, host=c, side=False, low=1)
    K.plate(f, rect(-w, -0.012, w, 0.012), 0.0085, BRASS, 0.006, 0.002, host=c, low=1); return c

def strip(K, f, u0, v0, u1, v1, shed=1.0):
    """a ceiling light: a dark housing with round ends and the bright bar in it, standing a little proud"""
    m = 0.085; K.rim(f, rrect(u0 - m, v0 - m, u1 + m, v1 + m, 0.12, 6), rrect(u0 - 0.012, v0 - 0.012, u1 + 0.012, v1 + 0.012, 0.055, 6), 0.05, FRAME, 0.0, 0.0, 0.012, k=1.0)
    K.bar(f, u0, v0, u1, v1, 0.072, STRIP, 0.0, 0.02, 0.05, shed=shed, sides=True)
def pipe(K, x, y, z0, z1, r, mat, k=0.35): return K.rod((x, y, z0), (x, y, z1), r, mat, 20 if r > 0.05 else 12, k=k, caps=False)
def clamp(K, x, y, z, r, top, mat=FRAME):
    """a collar round a pipe and the rod that hangs it from the ceiling"""
    K.lathe((x, y, z - 0.045), (0, 0, 1), [(r + 0.002, 0.0), (r + 0.016, 0.004), (r + 0.02, 0.012), (r + 0.02, 0.078), (r + 0.016, 0.086), (r + 0.002, 0.09)], mat, 20, low=1, wear=0.6)
    K.rod((x, y + r, z), (x, top, z), 0.014, FRAME, 8, caps=False, low=1); K.lathe((x, top, z), (0, -1, 0), [(0.0, 0.012), (0.03, 0.012), (0.036, 0.0)], FRAME, 10, low=2)

def shell(K, sills=True):
    """a bay's floor and ceiling, and the rib at its far end"""
    f = flat(); e = W - SLOPE; c = K.field(f, -e, -BAY / 2, e, BAY / 2); g = e - 0.153; r = 1.62
    K.quad(f, -e, -BAY / 2, e, BAY / 2, DARK, -0.012, host=c)
    # the floor: brown plates either side of a long runner, a hair of brass along its edges
    for a, b in [(-g, -r - 0.02), (r + 0.02, g)]:
        for v0, v1 in [(-IN, -0.004), (0.004, IN)]: K.plate(f, rect(a, v0, b, v1), 0.0, FLOOR, -0.012, 0.004, host=c)
    K.plate(f, rect(-r + 0.008, -IN, r - 0.008, IN), 0.0, RUNNER, -0.012, 0.004, host=c)
    for u in (-r - 0.006, r + 0.006): K.plate(f, rect(u - 0.009, -IN, u + 0.009, IN), 0.001, BRASS, -0.012, 0.002, host=c, low=1)
    # the ceiling: dark panels, the two strips, three pipes along its middle
    f = under((0, H, 0)); e = W - CHAM; c = K.field(f, -e, -BAY / 2, e, BAY / 2)
    K.quad(f, -e, -BAY / 2, e, BAY / 2, DARK, -0.03, host=c)
    for a, b in [(-e + 0.01, -2.46), (-1.74, -0.98), (-0.96, 0.96), (0.98, 1.74), (2.46, e - 0.01)]:
        for v0, v1 in ([(-IN, -0.006), (0.006, IN)] if abs(a + b) > 0.1 else [(-IN, IN)]): K.plate(f, rect(a, v0, b, v1), 0.0, CEIL, -0.03, 0.006, host=c)
    for x in (-2.1, 2.1):
        K.plate(f, rect(x - 0.35, -IN, x + 0.35, IN), -0.012, CEIL, -0.03, 0.0, host=c, side=False, tint=0.7); strip(K, f, x - 0.125, -1.6, x + 0.125, 1.6)
    y = H - 0.27
    for x, rr, m in [(-0.62, 0.075, COPPER), (0.0, 0.1, BRASS), (0.62, 0.075, COPPER)]:
        pipe(K, x, y, -BAY / 2, BAY / 2, rr, m)
        for z in (-1.0, 1.0): clamp(K, x, y, z, rr, H, FRAME if m == COPPER else BRASS)
    rib(K, -BAY / 2)

def lining(K, w, a, b, host, h=H, sl=SLOPE, ch=CHAM, hole=False, gap=None, more=0.0):
    """dark sheets a little way behind a stretch of wall (w: its frame, its zero on the floor; from a to b along it), its slope and its cut, so that nothing shows where its
    panels meet. hole: of the wall itself only its edges (a window or a door is let into it); gap: from where to where along it none behind its foot; more: this much further back"""
    q = [((0, -0.02), (0, 1), 0.0), ((sl, 0), (1, 1), 0.045), ((0, 0), (1, 0), 0.085), ((0, h - ch), (1, -1), 0.075), ((0, h), (0, -1), 0.045)]; n = [nrm(np.array(k, float)) for _, k, _ in q]; e = [n[i] @ np.array(q[i][0], float) - q[i][2] - more for i in range(5)]
    c = [np.linalg.solve(np.array([n[i], n[i + 1]]), np.array([e[i], e[i + 1]])) for i in range(4)]; P = [np.array([sl + 0.16, c[0][1]])] + c + [np.array([ch + 0.16, c[3][1]])]
    a -= 0.1 + more; b += 0.1 + more; all_ = [(a, b)]; low = all_ if gap is None else [(a, gap[0]), (gap[1], b)]   # (on behind the ribs, and into the corners)
    def sheet(i, p0, p1, u0, u1): K.add(w.at(np.array([u0, u1, u1, u0]), np.array([p0[1], p0[1], p1[1], p1[1]]), np.array([p0[0], p0[0], p1[0], p1[0]])), w.dirs(0, n[i][1], n[i][0]), [(0, 1, 2), (0, 2, 3)], DARK, np.zeros((4, 2)), np.full((4, 2), 0.06), host, lay=False)
    for i, (p0, p1) in enumerate(zip(P[:-1], P[1:])):
        if i == 2 and hole: sheet(i, p1 - (0, 0.14), p1, a, b); sheet(i, p0, p1, a, a + 0.22 + more); sheet(i, p0, p1, b - 0.22 - more, b); continue
        for u0, u1 in (low if i < 2 else all_): sheet(i, p0, p1, u0, u1)
def slope(K, side, gap=None):
    """the foot of a wall: the line of light along the floor and the gold slope above it; gap: open here for a door (half its width)"""
    f = slope_f(side); L = SLOPE * R2; ff = flat(); e = W - SLOPE
    for a, b in ([(-IN, IN)] if gap is None else [(-IN, -gap), (gap, IN)]):
        c = K.field(f, a, 0.0, b, L); K.plate(f, rect(a, 0.012, b, L - 0.008), 0.0, GOLD, -0.03, 0.01, host=c)
        x0, x1 = sorted([side * (e - 0.15), side * e]); v0, v1 = (-b, -a) if side > 0 else (a, b)   # (the floor's v runs to -z)
        cf = K.field(ff, x0, v0, x1, v1); K.quad(ff, x0, v0, x1, v1, DARK, -0.006, host=cf); m = side * (e - 0.075)
        K.rim(ff, rect(x0 + 0.003, v0, x1 - 0.003, v1), rect(m - 0.050, v0 + 0.03, m + 0.050, v1 - 0.03), 0.004, FRAME, -0.006, -0.004, 0.003, host=cf, low=1)
        K.bar(ff, m - 0.045, v0 + 0.034, m + 0.045, v1 - 0.034, 0.008, GUIDE, -0.004, 0.006, 0.02)
def top(K, side):
    """the gold cut between wall and ceiling"""
    f = cham_f(side); L = CHAM * R2; c = K.field(f, -IN, 0.0, IN, L); K.quad(f, -IN, 0.0, IN, L, DARK, -SKIN - 0.012, host=c)
    K.plate(f, rect(-IN + 0.004, 0.012, IN - 0.004, L * 0.5 - 0.006), -SKIN + 0.02, GOLD, -SKIN - 0.012, 0.01, host=c); K.plate(f, rect(-IN + 0.004, L * 0.5 + 0.006, IN - 0.004, L - 0.012), -SKIN + 0.02, GOLD, -SKIN - 0.012, 0.01, host=c)
def rail(K, f, c, v=1.1, a=-IN - 0.03, b=IN + 0.03, posts=(-1.2, 0.0, 1.2), d=0.052, r=0.026):
    """the brass handrail along a wall, on short arms"""
    P = lambda u, dd: f.at(u, v, dd); K.rod(P(a, d), P(b, d), r, BRASS, 14, host=c, spot=[_cs(K, c, a, v), _cs(K, c, b, v)], caps=False)
    for u in posts:
        K.lathe(f.at(u, v, -SKIN), f.n, [(0.046, 0.0), (0.046, 0.006), (0.04, 0.011), (0.016, 0.014)], BRASS, 16, host=c, spot=(u, v - 0.09), low=1)
        K.rod(P(u, -SKIN + 0.01), P(u, d - r * 0.6), 0.013, BRASS, 8, host=c, spot=(u, v - 0.09), caps=False, low=1)
        K.lathe(f.at(u - 0.03, v, d), f.u, [(r + 0.001, 0.0), (r + 0.007, 0.004), (r + 0.007, 0.056), (r + 0.001, 0.06)], BRASS, 14, host=c, spot=(u, v + 0.05), low=2)
def _cs(K, c, u, v): return (u, v)
def louvre(K, f, c, u, v, w, h, d=-SKIN, n=6):
    """a vent: slats in a dark frame (from far off a dark plate: its shade is in the light map whatever is drawn)"""
    if K.q == 0: K.plate(f, rect(u - w / 2, v - h / 2, u + w / 2, v + h / 2), d + 0.016, FRAME, d, 0.0, host=c, side=False); return
    K.rim(f, rrect(u - w / 2, v - h / 2, u + w / 2, v + h / 2, 0.03, 3), rrect(u - w / 2 + 0.03, v - h / 2 + 0.03, u + w / 2 - 0.03, v + h / 2 - 0.03, 0.012, 3), d + 0.016, FRAME, d, d - 0.03, 0.006, host=c, low=1)
    K.plate(f, rect(u - w / 2 + 0.028, v - h / 2 + 0.028, u + w / 2 - 0.028, v + h / 2 - 0.028), d + 0.001, DARK, d + 0.001, 0.0, host=c, side=False, low=1)
    hh = (h - 0.07) / n
    for i in range(n):
        y0 = v - h / 2 + 0.035 + i * hh; g = F(f.at(u, y0 + hh * 0.5, d + 0.006), f.u, nrm(f.v + f.n * 0.55)); K.add(g.at([-w / 2 + 0.03, w / 2 - 0.03, w / 2 - 0.03, -w / 2 + 0.03], [-hh * 0.42, -hh * 0.42, hh * 0.42, hh * 0.42]), g.n, [(0, 1, 2), (0, 2, 3)], GOLD, [(0, 0), (w, 0), (w, hh), (0, hh)], [(q - K.charts[c].u0, y0 + hh * 0.5 - K.charts[c].v0) for q in (u - w / 2, u + w / 2, u + w / 2, u - w / 2)], c, 0.8, 0.3, lay=False) if K.q >= 1 else None

def field(K, f, c, rows, seam=None, d=-SKIN, mat=GOLD, tint=1.0, a=-IN + 0.004, b=IN - 0.004):
    """gold panels one above the other, dark gaps between"""
    for v0, v1 in rows: K.plate(f, rrect(a, v0, b, v1, 0.02, 3), d, mat, d - 0.02, 0.009, host=c, tint=tint)
def handle(K, f, c, u, v, w=0.40, d=0.0):
    """a drawer pull: a bar on two posts, on a long plate"""
    K.plate(f, rrect(u - w / 2 - 0.035, v - 0.03, u + w / 2 + 0.035, v + 0.03, 0.03, 4), d + 0.007, BRASS, d - 0.01, 0.004, host=c, tint=0.8, low=1)
    K.tube(_bow(f, u, v, w, d), 0.0115, BRASS, 10, host=c, spot=(u, v - 0.06))
def _bow(f, u, v, w, d, h=0.05, r=0.028, n=5):
    P = [(u - w / 2, d)]; a = np.linspace(0, math.pi / 2, n)
    P += [(u - w / 2 + r - r * math.cos(t), d + h - r + r * math.sin(t)) for t in a]; P += [(u + w / 2 - r + r * math.sin(t), d + h - r + r * math.cos(t)) for t in a]; P += [(u + w / 2, d)]
    return [f.at(p[0], v, p[1]) for p in P]

def left_panels(K):
    """a left wall: two padded leather doors of a store over a brass rail, a vent above them"""
    f = wall_f(-1); c = K.field(f, -IN, SLOPE, IN, H - CHAM); slope(K, -1); top(K, -1); lining(K, f, -IN, IN, c)
    K.quad(f, -IN, SLOPE, IN, H - CHAM, DARK, -SKIN - 0.02, host=c)
    field(K, f, c, [(SLOPE + 0.016, 1.262), (1.276, 3.516), (3.53, H - CHAM - 0.012)])
    for s in (-1, 1):
        u0, u1 = (0.055, 1.665) if s > 0 else (-1.665, -0.055); v0, v1 = 1.40, 3.40
        K.rim(f, rrect(u0, v0, u1, v1, 0.075, 5), rrect(u0 + 0.034, v0 + 0.034, u1 - 0.034, v1 - 0.034, 0.05, 5), -SKIN + 0.026, FRAME, -SKIN, -SKIN - 0.01, 0.008, host=c)
        K.pad(f, u0 + 0.036, v0 + 0.036, u1 - 0.036, v1 - 0.036, -SKIN - 0.004, -SKIN + 0.024, LEATHER, 0.02, 0.05, 12, host=c, uv='unit', kind=1)
        handle(K, f, c, (u0 + u1) / 2, 1.70, 0.42, -SKIN + 0.043)
        K.plate(f, rrect((u0 + u1) / 2 - 0.11, 3.205, (u0 + u1) / 2 + 0.11, 3.265, 0.008, 2), -SKIN + 0.049, BRASS, -SKIN + 0.03, 0.003, host=c, low=1)   # (a name plate)
        for q in (-0.09, 0.09): K.bolt(f, (u0 + u1) / 2 + q, 3.235, -SKIN + 0.049, c, 0.005, 0.002, FRAME)
    rail(K, f, c); louvre(K, f, c, 0.0, 4.1, 1.1, 0.42)
    for u in (-1.62, 1.62):
        for v in (0.56, 1.16, 3.64, 4.58): K.bolt(f, u, v, -SKIN, c, 0.016, 0.007)

def hole(K, f, c, m0, a0, a1, b, t, w):
    """a window let into a wall at m0 along it: the gold sheet round it (from a0 to a1 along the wall, b to t up it), its dark frame, the bay's sides, the frame round the glass"""
    u, v0, v1, k, m = w['u'], w['v0'], w['v1'], w['c'], 0.15
    # the gold round it (in convex pieces, one sheet), and the dark frame with its line of brass
    d = -SKIN; o = K.rng.bit_generator.state
    for p in [[(a0, b), (m0 - u, b), (m0 - u, v1 - k), (a0, v1 - k)], [(m0 + u, b), (a1, b), (a1, v1 - k), (m0 + u, v1 - k)], [(a0, v1 - k), (m0 - u, v1 - k), (m0 - u + k, v1), (m0 - u + k, t), (a0, t)], [(m0 + u, v1 - k), (a1, v1 - k), (a1, t), (m0 + u - k, t), (m0 + u - k, v1)], [(m0 - u + k, v1), (m0 + u - k, v1), (m0 + u - k, t), (m0 - u + k, t)]]:
        K.rng.bit_generator.state = o; K.plate(f, poly(p), d, GOLD, d - 0.01, 0.0, host=c, side=False)
    out = cham(m0 - u - m, v0 - 0.4, m0 + u + m, v1 + m, [0, 0, k + m * 0.42, k + m * 0.42]); inn = cham(m0 - u, v0 - 0.3, m0 + u, v1, [0, 0, k, k])
    K.rim(f, out, inn, 0.03, FRAME, d, -0.10, 0.014, host=c)
    K.rim(f, cham(m0 - u - m * 0.62, v0 - 0.4, m0 + u + m * 0.62, v1 + m * 0.62, [0, 0, k + m * 0.26, k + m * 0.26]), cham(m0 - u - m * 0.44, v0 - 0.3, m0 + u + m * 0.44, v1 + m * 0.44, [0, 0, k + m * 0.18, k + m * 0.18]), 0.036, BRASS, 0.03, 0.03, 0.002, host=c, low=1)
    # the bay: its sides, the inner frame about the glass, the glass's place left open (Windows are drawn on their own)
    bay = cham(m0 - u, v0, m0 + u, v1, [0, 0, k, k]); K.tunnel(f, bay, -0.10, -w['deep'] - 0.025, GOLD, 0.9)
    g = 0.09; K.rim(f, bay, cham(m0 - u + g, v0 + 0.1, m0 + u - g, v1 - g, [0, 0, k - g * 0.42, k - g * 0.42]), -w['deep'] + 0.05, FRAME, -w['deep'], -w['deep'] - 0.03, 0.012)
    K.quad(f, m0 - u, v0, m0 + u, v1, SPACE, -w['deep'] - 0.02, k=0.05, kind=STAR)

BENCH = 0.62; WIN = dict(u=1.52, v0=0.46, v1=4.32, c=0.42, deep=0.50)
def right_window(K):
    """a right wall: a tall window onto the stars, let into the wall, a leather bench along its sill, flush with the wall"""
    side = 1; f = wall_f(side); c = K.field(f, -IN, SLOPE, IN, H - CHAM); slope(K, side); top(K, side); lining(K, f, -IN, IN, c, hole=True); w = WIN; u, v0 = w['u'], w['v0']
    hole(K, f, c, 0.0, -IN + 0.004, IN - 0.004, SLOPE + 0.016, H - CHAM - 0.012, w)
    # the bench: three cushions along the sill, standing out over the slope on dark brackets
    y = BENCH - 0.15; bf = flat((side * W, y, 0)); dp = w['deep'] - 0.05; fr = -0.25; e = 1.66
    c2 = K.box(side * W + fr + 0.05, y - 0.055, -e + 0.03, side * W + dp, y - 0.006, e - 0.03, FRAME, 0.008, bottom=True)
    for z in (-1.35, 0.0, 1.35): K.box(side * W + fr + 0.10, y - 0.20, z - 0.03, side * W - 0.02, y - 0.05, z + 0.03, FRAME, 0.006, low=1)
    K.tube([(side * W + fr + 0.055, y - 0.03, -e + 0.03), (side * W + fr + 0.055, y - 0.03, e - 0.03)], 0.012, BRASS, 8, low=1)
    for i in range(3):
        z0 = -e + i * 2 * e / 3 + 0.004; z1 = z0 + 2 * e / 3 - 0.008
        K.pad(bf, fr, -z1, -0.03, -z0, -0.01, 0.115, LEATHER, 0.030, 0.045, 7)
        K.tube(_loop(bf, fr + 0.008, -z1 + 0.008, -0.038, -z0 - 0.008, 0.098, 0.045), 0.007, LEATHER, 6, tint=0.72, low=2, k=0.2, caps=False)
    K.pad(bf, -0.026, -u + 0.004, dp, u - 0.004, -0.01, 0.105, LEATHER, 0.02, 0.04, 6, tint=0.95)
    pl = wall((side * W, 0, 0), (0, 0, side)); K.plate(pl, rect(-u + 0.004, v0 - 0.02, u - 0.004, y - 0.05), -0.03, DARK, -0.06, 0.0)
    for q in (-1.63, 1.63):
        for v in (0.6, 2.2, 3.7): K.bolt(f, q, v, 0.03, c, 0.013, 0.007)
def _loop(f, u0, v0, u1, v1, d, r, n=4):
    runs = rrect(u0, v0, u1, v1, r, n); p = runs[0][0]; return [f.at(q[0], q[1], d) for q in p]

def right_screen(K):
    """a right wall: gold panels, a bright screen in a dark frame with its row of knobs, the rail, a vent"""
    side = 1; f = wall_f(side); c = K.field(f, -IN, SLOPE, IN, H - CHAM); slope(K, side); top(K, side); lining(K, f, -IN, IN, c); K.quad(f, -IN, SLOPE, IN, H - CHAM, DARK, -SKIN - 0.02, host=c)
    field(K, f, c, [(SLOPE + 0.016, 1.262), (1.276, 3.516), (3.53, H - CHAM - 0.012)])
    screen(K, f, c, 0.0, 2.28, 1.36, 0.82); rail(K, f, c); louvre(K, f, c, 0.0, 4.1, 1.1, 0.42)
    for u in (-1.62, 1.62):
        for v in (0.56, 1.16, 1.38, 3.42, 3.64, 4.58): K.bolt(f, u, v, -SKIN, c, 0.016, 0.007)
def screen(K, f, c, u, v, w, h, d=-SKIN, picture=0, desk=True, shed=1.0):
    """a wall screen: a deep dark bezel, a line of brass, the glowing glass; under it a strip of knobs"""
    m = 0.13; K.rim(f, cham(u - w / 2 - m, v - h / 2 - m, u + w / 2 + m, v + h / 2 + m, 0.12), cham(u - w / 2, v - h / 2, u + w / 2, v + h / 2, 0.035), d + 0.085, FRAME, d, d + 0.03, 0.022, host=c)
    e = 0.05; K.rim(f, cham(u - w / 2 - e, v - h / 2 - e, u + w / 2 + e, v + h / 2 + e, 0.06), cham(u - w / 2 - e + 0.012, v - h / 2 - e + 0.012, u + w / 2 + e - 0.012, v + h / 2 + e - 0.012, 0.055), d + 0.089, BRASS, d + 0.08, d + 0.08, 0.002, host=c, low=1)
    K.quad(f, u - w / 2 - 0.004, v - h / 2 - 0.004, u + w / 2 + 0.004, v + h / 2 + 0.004, SCREEN, d + 0.034, kind=SCRN + 8 * picture, uv='unit', k=0.1); K.light(f, u - w / 2, v - h / 2, u + w / 2, v + h / 2, d + 0.086, SCRN, shed)
    if desk:
        y = v - h / 2 - m - 0.13; K.plate(f, rrect(u - w * 0.36, y - 0.075, u + w * 0.36, y + 0.075, 0.03, 4), d + 0.03, FRAME, d, 0.01, host=c, low=1)
        for i in range(6): q = u - w * 0.29 + i * w * 0.58 / 5; K.lathe(f.at(q, y, d + 0.03), f.n, [(0.026, 0.0), (0.026, 0.004), (0.02, 0.008), (0.018, 0.028), (0.015, 0.032), (0.0, 0.032)], BRASS, 14, host=c, spot=(q, y - 0.1), low=2)

# the ship's doors as their owner drew them: a frame, a seam of light down the middle, a dark ring in the middle that the seam crosses in an S
RING_R, RING_W, SEAM_S, SEAM_W = 0.215, 0.055, 0.28, 0.022   # (shares of the door's height; the S's swing: a share of the ring's radius)
def seam_u(v, w, h):   # how far the seam is from the middle at height v
    y = (h * 0.5 - v) / (RING_R * h); return 0.0 if abs(y) >= 1 else -SEAM_S * RING_R * h * math.sin(math.pi * y)
def seam_line(w, h, v0, v1, off=0.0, n=20):
    """points along the seam from v0 up to v1, moved off to one side"""
    R = RING_R * h; vs = [v for v in [v0] + [h * 0.5 - R + 2 * R * i / n for i in range(n + 1)] + [v1] if v0 - 1e-9 <= v <= v1 + 1e-9]; vs = sorted(set(np.round(vs, 6))); out = []
    for v in vs: d = (seam_u(v + 1e-3, w, h) - seam_u(v - 1e-3, w, h)) / 2e-3; k = math.sqrt(1 + d * d); out.append((seam_u(v, w, h) + off / k, v))
    return out
def leaf_face(K, f, w, h, left, d=0.0, big=None, turn=1.0, edge_d=0.0):
    """one leaf's face on the plane of f (u from the door's middle, v from its foot), d out: panels in a dark frame, half the ring, half the S, half the seam of light; turn -1: the S the
    other way (the door's other side); edge_d: how deep the leaf's edge along the seam goes back"""
    seam_u = lambda v, w, h: turn * globals()['seam_u'](v, w, h)
    s = -1 if left else 1; big = h > 4 if big is None else big; hw = w / 2; fr = 0.035 * h; sw = SEAM_W * h / 2; R = RING_R * h; rw = RING_W * h; cy = h / 2; g = 0.012
    ns = 36 if K.q == 2 else 20; c = K.field(f, min(0, s * hw) - 0.3 * R, 0.0, max(0, s * hw) + 0.3 * R, h, 1.0); T = lambda p: p if s > 0 else [(-x, y) for x, y in p[::-1]]   # (drawn for the right leaf; the left one mirrored)
    seam = lambda off, a, b: [(s * u, v) if s > 0 else (-u, v) for u, v in [(seam_u(v, w, h) + s * off, v) for v in [q[1] for q in seam_line(w, h, a, b, n=ns)]]]
    def P(p, d1, mat, d0, b=0.008, **k): K.plate(f, poly(T(p)), d + d1, mat, d + d0, b, host=c, **k)
    # the ground of the leaf, up to the seam (dark), and the rim round it
    P([(hw, 0), (hw, h)] + seam(0.0, 0.0, h)[::-1], 0.0, DARK, -0.02, 0.0, side=False)
    P([(hw - fr, 0.0), (hw, 0.0), (hw, h), (hw - fr, h)], 0.045, FRAME, 0.0, 0.012); P([(sw + g, 0.0), (hw - fr, 0.0), (hw - fr, fr), (sw + g, fr)], 0.045, FRAME, 0.0, 0.012); P([(sw + g, h - fr), (hw - fr, h - fr), (hw - fr, h), (sw + g, h)], 0.045, FRAME, 0.0, 0.012)
    # the ring: half of it, and the S in it
    n = 40 if K.q == 2 else (12 if K.q == 1 else 6); arc = lambda r, a0, a1: [(r * math.cos(t), cy + r * math.sin(t)) for t in np.linspace(a0, a1, n + 1)]; ro, ri = R + rw / 2, R - rw / 2
    P(arc(ro, -math.pi / 2, math.pi / 2) + arc(ri, math.pi / 2, -math.pi / 2), 0.060, FRAME, 0.0, 0.012, wear=1.0); q = 0.012
    P(arc(ro - rw * 0.42, -math.pi / 2, math.pi / 2) + arc(ro - rw * 0.42 - q, math.pi / 2, -math.pi / 2), 0.063, BRASS, 0.058, 0.0, low=1)
    zone = seam(0.0, cy - ri, cy + ri); wide = seam(sw * 1.1, cy - ri, cy + ri); P(wide_pair(zone, wide), 0.045, FRAME, 0.0, 0.006)
    # inside the ring, and the panels round it
    inner = [(x, y) for x, y in arc(ri - 0.02, -math.pi / 2, math.pi / 2)]; edge = [(x + 0.012, y) for x, y in seam(sw * 1.1, cy - ri + 0.05, cy + ri - 0.05)]
    body = [p for p in inner if p[0] > (edge_at(edge, p[1]) + 0.02)]; P(body + [p for p in edge[::-1] if abs(p[1] - cy) < ri * 0.93 and math.hypot(p[0], p[1] - cy) < ri - 0.05], 0.022, GOLD, 0.0, 0.010)
    ra = ro + 0.02; x0 = sw + g + 0.004; x1 = hw - fr - 0.012; rows = [(fr + 0.012, cy - 0.006), (cy + 0.006, h - fr - 0.012)]
    if x1 > ra + 0.05:
        a0 = math.asin(x0 / ra)
        low = [(x0, rows[0][0]), (x1, rows[0][0]), (x1, rows[0][1])] + [(ra * math.cos(t), cy + ra * math.sin(t)) for t in np.linspace(-0.006 / ra, -(math.pi / 2 - a0), n + 1)]
        P(low, 0.018, GOLD, 0.0, 0.010); P([(x, h - y) for x, y in low[::-1]], 0.018, GOLD, 0.0, 0.010)
    else:
        for r0, r1, sg in [(rows[0][0], cy - ro - 0.02, 1), (cy + ro + 0.02, rows[1][1], -1)]: P([(x0, r0), (x1, r0), (x1, r1), (x0, r1)], 0.018, GOLD, 0.0, 0.010)
    if big and hw > 3:   # a great door: ribs across its outer half
        for v in (h * 0.25, h * 0.75): P([(ra + 0.35, v - 0.05), (x1, v - 0.05), (x1, v + 0.05), (ra + 0.35, v + 0.05)], 0.040, FRAME, 0.018, 0.010)
        P([(hw - fr - 1.15, fr + 0.012), (hw - fr - 1.05, fr + 0.012), (hw - fr - 1.05, h - fr - 0.012), (hw - fr - 1.15, h - fr - 0.012)], 0.036, FRAME, 0.018, 0.010)
    for v0, v1 in [(fr * 0.35, cy - ro), (cy + ro, h - fr * 0.35)]:
        a, b = (0.0015, sw) if s > 0 else (-sw, -0.0015); K.bar(F(f.at(0, 0, d), f.u, f.v), a, v0, b, v1, 0.030, SEAM, 0.0, 0.005, shed=1.0)
    if edge_d > 0:   # (its edge along the seam: lit as the face is there)
        q = seam_line(w, h, 0.0, h, n=ns); q = [(seam_u(v, w, h), v) for _, v in q]
        for (u0, v0), (u1, v1) in zip(q[:-1], q[1:]):
            n = f.dirs(-s * (v1 - v0), s * (u1 - u0)); P = [f.at(u0, v0, d), f.at(u1, v1, d), f.at(u1, v1, d - edge_d), f.at(u0, v0, d - edge_d)]; ch = K.charts[c]
            K.add(np.array(P), nrm(n), [(0, 1, 2), (0, 2, 3)], FRAME, [(0, v0), (0, v1), (edge_d, v1), (edge_d, v0)], [(u + s * 0.06 - ch.u0, v - ch.v0) for u, v in [(u0, v0), (u1, v1), (u1, v1), (u0, v0)]], c, 1.0, 0.2, lay=False)
    return c
def wide_pair(a, b): return a + b[::-1] if a[0][0] > b[0][0] else b + a[::-1]
def edge_at(e, y): return float(np.interp(y, [q[1] for q in e], [q[0] for q in e]))
DOOR = dict(w=2.4, h=3.2)
def door(K, side):
    """a sealed side door in a wall: the drawn door (its ring and its bent seam) in a dark frame, down to the floor"""
    f = wall_f(side); c = K.field(f, -IN, 0.0, IN, H - CHAM); hw = DOOR['w'] / 2; h = DOOR['h']; m = 0.2; e = SLOPE; slope(K, side, hw + m); top(K, side); lining(K, f, -IN, IN, c, hole=True, gap=(-hw - m, hw + m))
    a = IN - 0.004; t = H - CHAM - 0.012; o = K.rng.bit_generator.state
    for p in [[(-a, e + 0.016), (-hw - 0.05, e + 0.016), (-hw - 0.05, h + 0.05), (-a, h + 0.05)], [(hw + 0.05, e + 0.016), (a, e + 0.016), (a, h + 0.05), (hw + 0.05, h + 0.05)]]: K.rng.bit_generator.state = o; K.plate(f, poly(p), -SKIN, GOLD, -SKIN - 0.01, 0.0, host=c, side=False)
    K.plate(f, rrect(-a, h + 0.05, a, t, 0.02, 3), -SKIN, GOLD, -SKIN - 0.02, 0.009, host=c)
    K.rim(f, cham(-hw - m, -0.3, hw + m, h + m, [0, 0, 0.3, 0.3]), cham(-hw, -0.2, hw, h, [0, 0, 0.16, 0.16]), 0.05, FRAME, -SKIN, -0.14, 0.02, host=c)
    ff = flat((side * W, 0, 0)); x0, x1 = sorted([-side * e, side * 0.14]); K.quad(ff, x0, -hw - m, x1, hw + m, FRAME, 0.004, tint=0.8)
    for s in (-1, 1):   # the slope's ends beside the door
        q = K.chart(e, e); P = f.at([s * (hw + m)] * 3, [0, 0, e], [e, 0, 0]); K.add(P, -f.u * s, [(0, 1, 2)], GOLD, [(0, 0), (e, 0), (e, e)], [(0, 0), (e, 0), (e, e)], q, 0.8)
    for left in (True, False): leaf_face(K, F(f.at(0, 0, -0.13), f.u, f.v), 2 * hw, h, left)
    u = hw + m + 0.13; K.plate(f, rrect(u - 0.055, 1.52, u + 0.055, 1.90, 0.03, 4), -SKIN + 0.035, FRAME, -SKIN, 0.01, host=c)   # the lock's lamp: red, it stays shut
    K.bar(f, u - 0.022, 1.66, u + 0.022, 1.85, -SKIN + 0.045, RED, -SKIN + 0.03, 0.006, 0.02, shed=1.0)
def left_door(K): door(K, -1)
def right_door(K): door(K, 1)
