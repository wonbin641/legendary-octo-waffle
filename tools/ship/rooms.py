"""the ship's smaller places, in the corridor's manner (corridor.py): the corner where the corridor turns, its end about the control
room's door, the airlock, the passage to the main hall; and the leaves of the ship's doors. Each in its own axes (see each)."""
from corridor import *

# ---- a wall of any length: its slope and line of light at the foot, its cut at the top, what is on it ----
def foot2(K, o, along, a, b, m0=0.0, m1=0.0, sl=SLOPE, light=True):
    """m0, m1: how each end is cut: 1 where another wall's slope comes in from that side (an inner corner), -1 round an outer corner"""
    w = wall(o, along); f = F(w.at(0, 0, sl), along, nrm(-w.n + np.array([0, 1.0, 0]))); L = sl * R2; c = K.field(f, a - (sl if m0 < 0 else 0), 0.0, b + (sl if m1 < 0 else 0), L)
    K.plate(f, poly([(a + m0 * sl * 0.985, 0.012), (b - m1 * sl * 0.985, 0.012), (b - m1 * 0.006, L - 0.008), (a + m0 * 0.006, L - 0.008)]), 0.0, GOLD, -0.03, 0.01, host=c)
    if not light: return
    e = sl + 0.075; ff = F(w.at(0, 0, 0), -w.u, w.n); u0, u1 = -(b - m1 * (e + 0.06)), -(a + m0 * (e + 0.06))   # (a floor frame: its u back along the wall, its v out into the room)
    c = K.field(ff, u0, sl, u1, sl + 0.15); K.quad(ff, u0, sl, u1, sl + 0.15, DARK, -0.006, host=c)
    K.rim(ff, rect(u0, sl + 0.003, u1, sl + 0.147), rect(u0 + 0.03, e - 0.050, u1 - 0.03, e + 0.050), 0.004, FRAME, -0.006, -0.004, 0.003, host=c, low=1); K.bar(ff, u0 + 0.034, e - 0.045, u1 - 0.034, e + 0.045, 0.008, GUIDE, -0.004, 0.006, 0.02)
def head2(K, o, along, a, b, m0=0.0, m1=0.0, h=H, ch=CHAM, rows=2):
    w = wall(o, along); f = F(w.at(0, h - ch, 0), along, nrm(w.n + np.array([0, 1.0, 0]))); L = ch * R2; q = lambda v: v / R2; c = K.field(f, a - (ch if m0 < 0 else 0), 0.0, b + (ch if m1 < 0 else 0), L)
    P = lambda v0, v1, g=0.0: poly([(a + m0 * q(v0) + g, v0), (b - m1 * q(v0) - g, v0), (b - m1 * q(v1) - g, v1), (a + m0 * q(v1) + g, v1)]); K.plate(f, P(0.0, L), -SKIN - 0.012, DARK, -SKIN - 0.012, 0.0, host=c, side=False)
    for i in range(rows): K.plate(f, P(L * i / rows + (0.012 if i == 0 else 0.006), L * (i + 1) / rows - 0.009, 0.004), -SKIN + 0.02, GOLD, -SKIN - 0.012, 0.01, host=c)
def side(K, o, along, a, b, what='plain', m0=0.0, m1=0.0, h=H, sl=SLOPE, ch=CHAM, rows=None, light=True, rl=True, k=1.0):
    """a stretch of wall from a to b along it: slope, panels, cut. what: plain, store (leather), screen, vent, window, sign"""
    f = wall(o, along); t = h - ch; c = K.field(f, a, sl, b, t, k); foot2(K, o, along, a, b, m0, m1, sl, light); head2(K, o, along, a, b, m0, m1, h, ch); m = (a + b) / 2; w = b - a
    lining(K, f, a, b, c, h, sl, ch, hole='win' in what)
    if 'win' not in what: K.quad(f, a, sl, b, t, DARK, -SKIN - 0.02, host=c)
    a1, b1 = a + 0.004, b - 0.004
    if what == 'window': hole(K, f, c, m, a1, b1, sl + 0.016, t - 0.012, dict(WIN, u=min(WIN['u'], w / 2 - 0.25))); return f, c
    if what == 'bigwin': u = w / 2 - 0.33; hole(K, f, c, m, a1, b1, sl + 0.016, t - 0.012, dict(u=u, v0=0.62, v1=t - 0.30, c=0.55, deep=0.50)); K.plate(f, rect(m - u - 0.01, sl - 0.02, m + u + 0.01, 0.625), 0.012, FRAME, -0.12, 0.012, host=c); return f, c
    field(K, f, c, rows or [(sl + 0.016, 1.262), (1.276, 3.516), (3.53, t - 0.012)], a=a1, b=b1)
    if rl: rail(K, f, c, a=a - (0.0 if m0 else 0.03), b=b + (0.0 if m1 else 0.03), posts=np.linspace(a + 0.35, b - 0.35, max(2, int(round(w / 1.3)))))
    if what == 'store':
        n = max(1, int(round(w / 1.75))); g = (w - 0.10) / n
        for i in range(n):
            u0 = a + 0.05 + i * g + 0.055; u1 = u0 + g - 0.11; v0, v1 = 1.40, min(3.40, t - 0.35)
            K.rim(f, rrect(u0, v0, u1, v1, 0.075, 5), rrect(u0 + 0.034, v0 + 0.034, u1 - 0.034, v1 - 0.034, 0.05, 5), -SKIN + 0.026, FRAME, -SKIN, -SKIN - 0.01, 0.008, host=c)
            K.pad(f, u0 + 0.036, v0 + 0.036, u1 - 0.036, v1 - 0.036, -SKIN - 0.004, -SKIN + 0.024, LEATHER, 0.02, 0.05, 12, host=c, uv='unit', kind=1); handle(K, f, c, (u0 + u1) / 2, 1.70, 0.42, -SKIN + 0.043)
            K.plate(f, rrect((u0 + u1) / 2 - 0.11, v1 - 0.195, (u0 + u1) / 2 + 0.11, v1 - 0.135, 0.008, 2), -SKIN + 0.049, BRASS, -SKIN + 0.03, 0.003, host=c, low=1)
    if what == 'screen': screen(K, f, c, m, 2.28, min(1.36, w - 0.7), 0.82)
    if what == 'sign':   # a dark board framed in brass for the sign hung before it
        u, v0, v1 = 2.24, 2.54, 4.06; K.rim(f, cham(m - u - 0.09, v0 - 0.09, m + u + 0.09, v1 + 0.09, 0.14), cham(m - u, v0, m + u, v1, 0.10), 0.035, FRAME, -SKIN, -0.02, 0.014, host=c); K.plate(f, cham(m - u, v0, m + u, v1, 0.10), -0.02, DARK, -0.03, 0.0, host=c, side=False)
        K.rim(f, cham(m - u - 0.03, v0 - 0.03, m + u + 0.03, v1 + 0.03, 0.115), cham(m - u - 0.015, v0 - 0.015, m + u + 0.015, v1 + 0.015, 0.11), 0.039, BRASS, 0.03, 0.03, 0.002, host=c, low=1)
    if what in ('screen', 'vent', 'store') and t > 4.3: louvre(K, f, c, m, 4.1, min(1.1, w - 0.5), 0.42)
    for u in (a + 0.14, b - 0.14):
        for v in (sl + 0.11, 1.16, 1.38, 3.42, 3.64, t - 0.12):
            if v < t: K.bolt(f, u, v, -SKIN, c, 0.016, 0.007)
    return f, c
def halfrib(K, o, along, u, h=H, sl=SLOPE, ch=CHAM, over=0.55, k=0.75):
    """a rib up one wall only: from the floor over the slope, up the wall and the cut, a little way along the ceiling"""
    w = wall(o, along); f = F(w.at(u, 0, 0), w.n, (0, 1, 0)); pts = [(ch + over, h), (ch, h), (0.0, h - ch), (0.0, sl), (sl + UNDER_F, -UNDER_F)]   # (across: into the room; its foot goes on into the floor)
    sec = RIB_SECTION if K.q == 2 else ([(-0.09, -0.235), (0.02, -0.235), (0.02, -RIB), (0.128, -RIB), (0.146, -0.152), (0.146, 0.152), (0.128, RIB), (0.02, RIB), (0.02, 0.235), (-0.09, 0.235)] if K.q == 1 else [(-0.09, -RIB), (0.146, -RIB), (0.146, RIB), (-0.09, RIB)])
    K.hoop(f, pts, sec, FRAME, k=k); K.hoop(f, pts, [(0.130, -0.017), (0.139, -0.011), (0.139, 0.011), (0.130, 0.017)], BRASS, k=0.3, low=1)
    g = F(f.at(ch + over, h - 0.07, 0), f.n, (0, 1, 0)); g = g if g.n @ w.n > 0 else F(g.o, -g.u, g.v); K.quad(g, -RIB, -0.076, RIB, 0.07, FRAME)   # (its end, on the ceiling)
def bend(a, m, b, r, n=9):
    """a path from a over the corner m to b, round there"""
    a, m, b = [np.asarray(p, float) for p in (a, m, b)]; d0 = nrm(a - m); d1 = nrm(b - m); c = m + (d0 + d1) * r; t = np.linspace(0, math.pi / 2, n); return [a] + [c - d1 * r * math.cos(q) - d0 * r * math.sin(q) for q in t] + [b]

# ---- the corner: its middle at the origin (the ship's -41.75, -65), the west leg to its south (z 5), the east leg to its right
# (from x 4.75, its first 3 m with it: to x 7.75), 9.5 x 10 m
TX, TZ, TE = 4.75, 5.0, 7.75
def turn(K):
    f = flat(); c = K.field(f, -TX + 0.3, -TZ, TE, TZ - 0.3); r = 1.62; K.quad(f, -TX + 0.3, -TZ, TE, TZ, DARK, -0.012, host=c)
    e = SLOPE + 0.153; g = 0.004; P = lambda x0, z0, x1, z1, m=FLOOR, d=0.0: K.plate(f, rect(x0 + g, -z1 + g, x1 - g, -z0 - g), d, m, -0.012, 0.004, host=c)
    # the floor: the runner comes up from the south and turns off to the east, round a square with a brass ring in it
    for z0, z1 in [(r, TZ - 0.235)]: P(-r, z0, r, z1, RUNNER); P(-TX + e, z0, -r - 0.02, z1); P(r + 0.02, z0, TX - 0.02, z1)
    for x0, x1 in [(r, TX - 0.235), (TX + 0.235, TE - 0.235)]: P(x0, -r, x1, r, RUNNER); P(x0, -TZ + e, x1, -r - 0.02)
    P(TX + 0.235, r + 0.02, TE - 0.235, TZ - e); P(-TX + e, -TZ + e, -r - 0.02, r - 0.02); P(-r, -TZ + e, r, -r - 0.02)
    P(-r, -r, r, r, RUNNER)
    for x0, z0, x1, z1 in [(-r - 0.015, r, -r + 0.003, TZ - 0.24), (r - 0.003, r, r + 0.015, TZ - 0.24), (r, -r - 0.015, TX - 0.24, -r + 0.003), (r, r - 0.003, TX - 0.24, r + 0.015), (TX + 0.24, -r - 0.015, TE - 0.24, -r + 0.003), (TX + 0.24, r - 0.003, TE - 0.24, r + 0.015), (-r - 0.015, -r - 0.015, -r + 0.003, r), (-r, -r - 0.015, r, -r + 0.003)]: K.plate(f, rect(x0, -z1, x1, -z0), 0.001, BRASS, -0.012, 0.002, host=c, low=1)
    for ro, wd, m in [(1.22, 0.035, BRASS), (1.02, 0.16, FRAME), (0.30, 0.03, BRASS)]:
        n = 48 if K.q == 2 else 24; K.rim(f, disc(0, 0, ro, n), disc(0, 0, ro - wd, n), 0.0025, m, 0.0, 0.0, 0.001, host=c, low=1)
    with K.at(TX, 0, 0, 90): sill(K, 0, TZ - SLOPE)
    with K.at(TE, 0, 0, 90): rib(K, 0, TZ)
    with K.at(TX, 0, 0, 90): rib(K, 0, TZ, floor=False)
    # the walls: a great window to the west, at the end of the east leg's long view; the sign to the north, at the end of the west leg's
    W_ = (-TX, 0, 0), (0, 0, -1); N_ = (0, 0, -TZ), (1, 0, 0); S_ = (0, 0, TZ), (-1, 0, 0)
    side(K, *W_, -TZ + 0.235, -2.6 - 0.235, 'store'); side(K, *W_, -2.6 + 0.235, 2.6 - 0.235, 'bigwin'); side(K, *W_, 2.6 + 0.235, TZ, 'vent', m1=1.0)
    side(K, *N_, -TX, -2.6 - 0.235, 'vent', m0=1.0); side(K, *N_, -2.6 + 0.235, 2.6 - 0.235, 'sign'); side(K, *N_, 2.6 + 0.235, TX - 0.235, 'plain'); side(K, *N_, TX + 0.235, TE - 0.235, 'store')
    side(K, *S_, -TE + 0.235, -TX - 0.235, 'screen')
    for u in (-2.6, 2.6): halfrib(K, *W_, u); halfrib(K, *N_, u)
    # the ceiling: its strips and pipes turn with the corridor
    f = under((0, H, 0)); a = CHAM; c = K.field(f, -TX + a, -TZ + a, TE, TZ); K.quad(f, -TX + a, -TZ + a, TE, TZ, DARK, -0.03, host=c); Q = lambda x0, z0, x1, z1, d=0.0, t=1.0: K.plate(f, rect(x0 + 0.006, z0 + 0.006, x1 - 0.006, z1 - 0.006), d, CEIL, -0.03, 0.006, host=c, tint=t)
    xs = [-TX + a, -2.46, -1.74, 1.74, 2.46, TX - 0.235]; zs = [-TZ + a, -2.46, -1.74, 1.74, 2.46, TZ - 0.235]
    for i in range(5):
        for j in range(5): lit = (i in (1, 3)) or (j in (1, 3)); Q(xs[i], zs[j], xs[i + 1], zs[j + 1], -0.012 if lit else 0.0, 0.7 if lit else 1.0)
    for j in range(5): z0, z1 = max(zs[j], -TZ + a), min(zs[j + 1], TZ - a); Q(TX + 0.235, z0, TE - 0.235, z1, -0.012 if j in (1, 3) else 0.0, 0.7 if j in (1, 3) else 1.0)
    for x0, z0, x1, z1 in [(-2.225, -1.85, -1.975, TZ - 0.55), (1.975, 2.35, 2.225, TZ - 0.55), (-1.85, -2.225, TX - 0.5, -1.975), (2.35, 1.975, TX - 0.5, 2.225), (TX + 0.5, -2.225, TE - 0.5, -1.975), (TX + 0.5, 1.975, TE - 0.5, 2.225)]: strip(K, f, x0, z0, x1, z1)
    y = H - 0.27
    for q, rr, m in [(-0.62, 0.075, COPPER), (0.0, 0.1, BRASS), (0.62, 0.075, COPPER)]:
        K.tube(bend((q * 0.95, y, TZ), (q * 0.95, y, q), (TE, y, q), 0.55 + (0.62 - q) * 0.9, 9 if K.q == 2 else 5), rr, m, 18, k=0.35, caps=False)
        for x in (3.4, 6.2): 
            K.lathe((x - 0.045, y, q), (1, 0, 0), [(rr + 0.002, 0.0), (rr + 0.016, 0.004), (rr + 0.02, 0.012), (rr + 0.02, 0.078), (rr + 0.016, 0.086), (rr + 0.002, 0.09)], FRAME if m == COPPER else BRASS, 18, low=1); K.rod((x, y + rr, q), (x, H, q), 0.014, FRAME, 8, caps=False, low=1)
    # over the two ribs at the inner corner: what shows above their cuts
    t = H - a; g = F((0, 0, TZ - 0.14), (-1, 0, 0), (0, 1, 0)); K.plate(g, poly([(-TX, t), (-TX + a, H), (-TX, H)]), 0.0, DARK, 0.0, 0.0, side=False); g = F((TX - 0.14, 0, 0), (0, 0, 1), (0, 1, 0)); K.plate(g, poly([(TZ - a, H), (TZ, t), (TZ, H)]), 0.0, DARK, 0.0, 0.0, side=False)
    # the post at the inner corner
    K.box(TX - 0.16, 0.0, TZ - 0.16, TX + 0.20, H - a + 0.2, TZ + 0.20, FRAME, 0.02, k=0.7)

# ---- the leaves of a door, one face each, as ShipArt.leaf hangs them: across along z, x its thickness; out: the side you come from (-x)
TH = 0.15
def leaf(w, h, left, out):
    def make(K):
        f = wall((-TH + 0.06, 0, 0), (0, 0, 1)) if out else wall((TH - 0.06, 0, 0), (0, 0, -1)); leaf_face(K, f, w, h, left if out else not left, turn=1.0 if out else -1.0, edge_d=TH - 0.06)
    return make
def frame_plate(K, f, w, h, o, dp, k=0.6):
    """a bulkhead about a door: what lies between its opening's outline o and the plate's own w x h, standing dp proud"""
    K.rim(f, o[0], o[1], dp, FRAME, 0.0, 0.0, 0.02, k=k)

# ---- the corridor's end, its last bay (as corridor.py's: its far end at -z): the bay itself from x 54 to 58 of the ship's, the frame of
# the control room's door across it (the leaves stand between -1.55 and -1.85)
def end(K):
    f = flat(); e = W - SLOPE; c = K.field(f, -e, -1.35, e, BAY / 2); g = e - 0.153; r = 1.62; K.quad(f, -e, -2.0, e, BAY / 2, DARK, -0.012, host=c); a, b = -1.24, IN   # (v runs to -z)
    for u0, u1 in [(-g, -r - 0.02), (r + 0.02, g)]: K.plate(f, rect(u0, -b, u1, -a - 0.004 - 0.02), 0.0, FLOOR, -0.012, 0.004, host=c)
    K.plate(f, rect(-r + 0.008, -b, r - 0.008, 1.0), 0.0, RUNNER, -0.012, 0.004, host=c)
    for u in (-r - 0.006, r + 0.006): K.plate(f, rect(u - 0.009, -b, u + 0.009, 1.0), 0.001, BRASS, -0.012, 0.002, host=c, low=1)
    for i in range(16): u = -4.0 + i * 0.5; K.plate(f, poly([(u, 0.28), (u + 0.3, 0.28), (u + 0.45, 0.62), (u + 0.15, 0.62)]), 0.0016, CREAM, 0.0, 0.0, host=c, tint=0.8, side=False)   # (a band of slanting marks before the door)
    fu = under((0, H, 0)); ee = W - CHAM; cc = K.field(fu, -ee, -1.35, ee, BAY / 2); K.quad(fu, -ee, -2.0, ee, BAY / 2, DARK, -0.03, host=cc)
    for u0, u1 in [(-ee + 0.01, -2.46), (-1.74, -0.98), (-0.96, 0.96), (0.98, 1.74), (2.46, ee - 0.01), (-2.45, -1.75), (1.75, 2.45)]: lit = abs(abs(u0 + u1) - 4.2) < 0.1; K.plate(fu, rect(u0, a, u1, b), -0.012 if lit else 0.0, CEIL, -0.03, 0.006, host=cc, tint=0.7 if lit else 1.0)
    for x in (-2.1, 2.1): strip(K, fu, x - 0.125, -0.75, x + 0.125, 1.6)
    y = H - 0.27
    for x, rr, m in [(-0.62, 0.075, COPPER), (0.0, 0.1, BRASS), (0.62, 0.075, COPPER)]: pipe(K, x, y, -1.2, BAY / 2, rr, m); clamp(K, x, y, 0.6, rr, H, FRAME if m == COPPER else BRASS)
    side(K, (-W, 0, 0), (0, 0, -1), -IN, 1.24, 'store'); side(K, (W, 0, 0), (0, 0, 1), -1.24, IN, 'screen')
    doorway(K, W, H, SLOPE, CHAM, -1.22, -1.53); slot(K, W, H, 4.80, 5.80, 1.18, -1.52, -1.872)
def doorway(K, w, h, sl, ch, z0, z1, lamp=True, k=0.7, face=1.0):
    """the great frame about a door that fills the way: from the way's own octagon to its walls, z0 (near you) to z1 (the leaves); lamps up its sides"""
    f = F((0, 0, z0), (1, 0, 0), (0, 1, 0)) if face > 0 else F((0, 0, z0), (-1, 0, 0), (0, 1, 0)); t = 0.34; q = t * 0.42
    out = poly([(-w - 0.02, 0.0), (-w + sl, -0.02), (w - sl, -0.02), (w + 0.02, 0.0), (w + 0.02, h - ch), (w - ch, h + 0.02), (-w + ch, h + 0.02), (-w - 0.02, h - ch)]); inn = poly([(-w + t, 0.0), (-w + sl + q, -0.01), (w - sl - q, -0.01), (w - t, 0.0), (w - t, h - ch - q), (w - ch - q, h - t), (-w + ch + q, h - t), (-w + t, h - ch - q)])
    c = K.rim(f, out, inn, 0.0, FRAME, -0.12, -abs(z1 - z0), 0.03, k=k)
    m = lambda d: poly([(-w + d, 0.02), (-w + sl + d * 0.42, 0.01), (w - sl - d * 0.42, 0.01), (w - d, 0.02), (w - d, h - ch - d * 0.42), (w - ch - d * 0.42, h - d), (-w + ch + d * 0.42, h - d), (-w + d, h - ch - d * 0.42)]); K.rim(f, m(t * 0.60), m(t * 0.60 + 0.02), 0.006, BRASS, 0.0, 0.0, 0.002, k=0.3, low=1)
    if lamp:
        for s in (-1, 1): u = s * (w - t * 0.33); K.bar(f, u - 0.035, sl + 0.55, u + 0.035, h - ch - 0.35, 0.02, SEAM, 0.0, 0.008, 0.02, shed=0.8)
    for s in (-1, 1):
        for v in np.linspace(sl + 0.3, h - ch - 0.1, 6): K.bolt(f, s * (w - t * 0.80), v, 0.0, c, 0.02, 0.01)

def slot(K, w, h, a, b, c, z0, z1):
    """what a door's leaves go into, dark all round, behind the frames before and after it (z0 > z1): past the edge of an open leaf you
    look into this, not out of the ship. Its mouth: a to either side, b high, its upper corners cut by c, a little more than the frames'"""
    x = w + 0.5; t = h + 0.25; y = -0.1; m = (z0 + z1) / 2; d = (z0 - z1) / 2; k = 0.08
    for f in (F((0, 0, z0), (-1, 0, 0), (0, 1, 0)), F((0, 0, z1), (1, 0, 0), (0, 1, 0))):
        for q in [(-x, y, -a, t), (a, y, x, t), (-a, b, a, t)]: K.quad(f, *q, DARK, k=k)
        for s in (-1, 1): K.plate(f, poly([(s * a, b - c), (s * a, b), (s * (a - c), b)][::s]), 0.0, DARK, 0.0, 0.0, k=k, side=False)
    for s in (-1, 1): K.quad(wall((s * x, 0, m), (0, 0, s)), -d, y, d, t, DARK, k=k)
    K.quad(under((0, t, m)), -x, -d, x, d, DARK, k=k); K.quad(flat((0, -0.05, m)), -x, -d - 0.5, x, d + 0.5, DARK, k=k)   # (its floor: under the joints of the threshold too)

# ---- the airlock: its middle at the origin (the ship's -41.75, 27.25), 4.5 x 4.5 x 4.5 m, its inner door to the north (z -2.25); and the
# corridor's south end: 1 m of it (z -3.25 to -2.25) and the wall about that door
def lock(K):
    w = 2.25; h = 4.5; sl = 0.3; ch = 0.75; f = flat(); c = K.field(f, -w, -w, w, w); K.quad(f, -w, -w - 0.2, w, w, DARK, -0.012, host=c)
    for u0, u1 in [(-w + 0.46, -0.72), (0.72, w - 0.46)]:
        for v0, v1 in [(-w + 0.02, -0.004), (0.004, w - 0.2)]: K.plate(f, rect(u0, v0, u1, v1), 0.0, FLOOR, -0.012, 0.004, host=c)
    K.plate(f, rect(-0.70, -w + 0.02, 0.70, w - 0.2), 0.0, RUNNER, -0.012, 0.004, host=c)
    fu = under((0, h, 0)); c = K.field(fu, -w + ch, -w, w - ch, w); K.quad(fu, -w + ch, -w - 0.2, w - ch, w, DARK, -0.03, host=c)
    for v0, v1 in [(-w + 0.2, -0.006), (0.006, w - 0.02)]:
        for u0, u1 in [(-w + ch + 0.01, -0.30), (-0.29, 0.29), (0.30, w - ch - 0.01)]: K.plate(fu, rect(u0, v0, u1, v1), 0.0, CEIL, -0.03, 0.006, host=c)
    for x in (-0.78, 0.78): strip(K, fu, x - 0.125, -1.5, x + 0.125, 1.5)
    rows = [(sl + 0.016, 1.262), (1.276, h - ch - 0.012)]
    for o, al in [((-w, 0, 0), (0, 0, -1)), ((w, 0, 0), (0, 0, 1))]: side(K, o, al, -w, w, 'store', h=h, sl=sl, ch=ch, rows=rows)
    # the outer hatch: a round door with a window full of stars
    g = wall((0, 0, w), (-1, 0, 0)); cb = K.field(g, -w, 0.0, w, h); n = 72 if K.q == 2 else 24; K.plate(g, rect(-w - 0.1, -0.1, w + 0.1, h + 0.1), -0.02, DARK, -0.03, 0.0, host=cb, side=False)   # (upright to its top: no lining as behind a wall's slope and its cut, which hid its edges)
    K.rim(g, cham(-w, 0.0, w, h, [sl, sl, ch, ch]), cham(-1.86, 0.30, 1.86, 4.02, 0.55), 0.03, GOLD, -0.02, -0.02, 0.012, host=cb)
    K.rim(g, disc(0, 2.2, 1.72, n), disc(0, 2.2, 1.30, n), 0.10, FRAME, -0.02, -0.02, 0.03, host=cb); K.rim(g, disc(0, 2.2, 1.56, n), disc(0, 2.2, 1.53, n), 0.105, BRASS, 0.10, 0.10, 0.002, host=cb, low=1); K.quad(g, -1.3, 0.9, 1.3, 3.5, SPACE, 0.0, k=0.05, kind=STAR)
    for i in range(12): a = i * TAU / 12; K.bolt(g, 1.43 * math.cos(a), 2.2 + 1.43 * math.sin(a), 0.10, cb, 0.045, 0.02)
    # the corridor's end about the inner door (as wide as the west leg is: 9.5 m), and the last metre of the leg
    W5 = 4.75; z = -w; g = wall((0, 0, z - 0.25), (-1, 0, 0)); cb = K.field(g, -W5, 0.0, W5, H); m = 0.32
    for q in [(-W5, 0.0, -w - 0.1, H), (w + 0.1, 0.0, W5, H), (-w - 0.1, h + 0.1, w + 0.1, H)]: K.quad(g, *q, DARK, -0.03, host=cb)   # (not over the doorway: the door is behind it)
    for s in (-1, 1):
        q = sorted([s * (w + m), s * W5]); st = K.rng.bit_generator.state
        for v0, v1 in [(0.02, 1.262), (1.276, 3.516), (3.53, H - 0.01)]: K.plate(g, rect(q[0] + 0.006, v0, q[1] - 0.006, v1), 0.0, GOLD, -0.03, 0.009, host=cb)
        for v in (1.45, 2.9): K.plate(g, rrect(s * 3.7 - 0.55, v, s * 3.7 + 0.55, v + 0.9, 0.05, 4), 0.02, LEATHER, 0.0, 0.015, host=cb)
        u = s * (w + 0.16); K.bar(g, u - 0.045, 0.7, u + 0.045, 3.9, 0.105, SEAM, 0.08, 0.01, 0.03, shed=0.8)
    K.plate(g, rect(-w - m + 0.006, h + m, w + m - 0.006, H - 0.01), 0.0, GOLD, -0.03, 0.009, host=cb)
    K.rim(g, cham(-w - m, -0.02, w + m, h + m, [0, 0, 0.3, 0.3]), cham(-w, -0.01, w, h, [0, 0, 0.02, 0.02]), 0.08, FRAME, 0.0, -0.45, 0.02, host=cb)
    ff = flat((0, 0, z - 0.6)); c = K.field(ff, -W5, -0.4, W5, 0.4); K.quad(ff, -W5, -0.62, W5, 0.42, DARK, -0.012, host=c)
    for u0, u1, mt in [(-W5 + 0.61, -1.56, FLOOR), (-1.53, 1.53, RUNNER), (1.56, W5 - 0.61, FLOOR)]: K.plate(ff, rect(u0, -0.33, u1, 0.16), 0.0, mt, -0.012, 0.004, host=c)
    for u in (-1.545, 1.545): K.plate(ff, rect(u - 0.009, -0.33, u + 0.009, 0.16), 0.001, BRASS, -0.012, 0.002, host=c, low=1)
    ch_ = CHAM; fc = under((0, H, z - 0.6)); c = K.field(fc, -W5 + ch_, -0.4, W5 - ch_, 0.4); K.quad(fc, -W5 + ch_, -0.4, W5 - ch_, 0.4, CEIL, 0.0, host=c)
    a, b = -(z - 1.0) - 0.0 + 0.235, 0.0
    for sd in (-1, 1): o, al = ((sd * W5, 0, 0), (0, 0, sd)); lo, hi = sorted([sd * (z - 1.0 + 0.235), sd * (z - 0.24)]); side(K, o, al, lo, hi, 'plain', rl=False)
    with K.at(0, 0, z - 1.0, 0, 0.95): rib(K, 0.0)
    for x, rr, mm in [(-0.59, 0.075, COPPER), (0.0, 0.1, BRASS), (0.59, 0.075, COPPER)]: pipe(K, x, H - 0.27, z - 1.0, z - 0.25, rr, mm); K.lathe((x, H - 0.27, z - 0.25), (0, 0, -1), [(rr + 0.05, 0.0), (rr + 0.05, 0.02), (rr + 0.01, 0.04)], FRAME, 16, low=1)

# ---- the passage from the control room's left door (z +6.4: the ship's -86.1) to the main hall's (z -6.5): 4 m wide, its middle at the ship's 71.5, -92.5
PW, PS, PC = 2.0, 0.30, 0.72
def passage(K):
    z0, z1 = 6.40, -6.40; n = 4; by = (z0 - z1) / n; f = flat(); e = PW - PS; c = K.field(f, -e, -7.0, e, 7.0); K.quad(f, -PW, -7.0, PW, 7.0, DARK, -0.012, host=c); g = 0.004; r = 0.78
    fu = under((0, H, 0)); ee = PW - PC; cc = K.field(fu, -ee, -7.0, ee, 7.0); K.quad(fu, -ee, -7.0, ee, 7.0, DARK, -0.03, host=cc)
    for i in range(n):
        a = z1 + i * by + (0.235 if i else -0.02); b = z1 + (i + 1) * by - (0.235 if i < n - 1 else 0.0); m = (a + b) / 2   # (up to the doors' frames)
        for u0, u1, mt in [(-e + 0.155, -r - 0.02, FLOOR), (-r + 0.004, r - 0.004, RUNNER), (r + 0.02, e - 0.155, FLOOR)]: K.plate(f, rect(u0, -b, u1, -a), 0.0, mt, -0.012, 0.004, host=c)
        for u in (-r - 0.008, r + 0.008): K.plate(f, rect(u - 0.007, -b, u + 0.007, -a), 0.001, BRASS, -0.012, 0.002, host=c, low=1)
        for u0, u1 in [(-ee + 0.01, -0.40), (-0.39, 0.39), (0.40, ee - 0.01)]: K.plate(fu, rect(u0, a, u1, b), -0.012 if u0 == -0.39 else 0.0, CEIL, -0.03, 0.006, host=cc)
        strip(K, fu, -0.125, a + 0.25, 0.125, b - 0.25)
        for x in (-0.86, 0.86): clamp(K, x, H - 0.24, m, 0.075, H, FRAME)
        side(K, (-PW, 0, 0), (0, 0, -1), -b, -a, ['store', 'screen'][i % 2], sl=PS, ch=PC); side(K, (PW, 0, 0), (0, 0, 1), a, b, ['screen', 'store'][i % 2], sl=PS, ch=PC)
        if i: rib(K, z1 + i * by, PW, H, PS, PC)
    for x, mm in [(-0.86, COPPER), (0.86, BRASS)]: pipe(K, x, H - 0.24, z1, z0, 0.075, mm)
    for i in range(6): u = -1.35 + i * 0.5; K.plate(f, poly([(u, 5.35), (u + 0.22, 5.35), (u + 0.34, 5.65), (u + 0.12, 5.65)]), 0.0016, CREAM, 0.0, 0.0, host=c, tint=0.8, side=False)
    doorway(K, PW, H, PS, PC, z1 - 0.0, z1 - 0.13)   # the hall's door
    slot(K, PW, H, 1.78, 5.80, 0.72, z1 - 0.12, z1 - 0.452); slot(K, PW, 3.5, 1.88, 3.46, 0.30, z0 + 0.46, z0 + 0.12)   # (its own, and the control room's)
    # the control room's left door, lower: the wall over it, its frame
    q = F((0, 0, z0), (-1, 0, 0), (0, 1, 0)); cb = K.field(q, -PW, 0.0, PW, H); h = 3.5; m = 0.26; K.quad(q, -PW, 3.4, PW, H, DARK, -0.03, host=cb)
    K.plate(q, rect(-PW + 0.006, h + 0.12, PW - 0.006, H - 0.01), 0.02, GOLD, -0.03, 0.009, host=cb); K.rim(q, cham(-PW, -0.02, PW, h + m, [0, 0, 0.02, 0.02]), cham(-PW + 0.2, -0.01, PW - 0.2, h - 0.1, [0, 0, 0.3, 0.3]), 0.08, FRAME, 0.0, -0.13, 0.02, host=cb); K.bar(q, -1.2, h + m + 0.08, 1.2, h + m + 0.15, 0.05, SEAM, 0.02, 0.01, 0.03, shed=1.0)

# ---- a barricade of the corridor's: 3 m long (along x), 0.7 m thick, 1.15 m high (what you hide behind is just that box): a dark frame,
# padded leather on its faces, a brass rail along its top
def barricade(K):
    hx, hz, h = 1.5, 0.35, 1.15; K.box(-hx + 0.02, 0.0, -hz + 0.02, hx - 0.02, 0.09, hz - 0.02, DARK, 0.0); K.box(-hx + 0.05, 0.07, -hz + 0.055, hx - 0.05, 1.05, hz - 0.055, FRAME, 0.01)
    for s in (-1, 1):
        f = wall((0, 0, s * (hz - 0.055)), (s, 0, 0)); c = K.field(f, -hx, 0.0, hx, h); K.rim(f, rect(-hx, 0.05, hx, h - 0.06), rect(-hx + 0.10, 0.17, hx - 0.10, h - 0.17), 0.055, FRAME, -0.01, 0.0, 0.012, host=c)
        for i in range(3): u0 = -hx + 0.11 + i * (2 * hx - 0.22) / 3; K.pad(f, u0 + 0.006, 0.18, u0 + (2 * hx - 0.22) / 3 - 0.006, h - 0.18, 0.0, 0.03, LEATHER, 0.018, 0.045, 8, host=c)
        K.plate(f, rect(-hx + 0.03, 0.105, hx - 0.03, 0.118), 0.058, BRASS, 0.05, 0.002, host=c, low=1)
        for u in (-hx + 0.05, hx - 0.05):
            for v in (0.11, 0.42, 0.74, h - 0.11): K.bolt(f, u, v, 0.055, c, 0.014, 0.007)
        g = wall((s * (hx - 0.05), 0, 0), (0, 0, -s)); c = K.field(g, -hz, 0.0, hz, h); K.rim(g, rect(-hz + 0.001, 0.05, hz - 0.001, h - 0.06), rect(-hz + 0.10, 0.17, hz - 0.10, h - 0.17), 0.05, FRAME, -0.01, 0.0, 0.012, host=c); K.plate(g, rect(-hz + 0.11, 0.18, hz - 0.11, h - 0.18), 0.012, GOLD, 0.0, 0.008, host=c)
    K.box(-hx, h - 0.075, -hz, hx, h - 0.012, hz, FRAME, 0.018); K.box(-hx + 0.10, h - 0.02, -hz + 0.09, hx - 0.10, h, hz - 0.09, LEATHER, 0.012)
    for s in (-1, 1): K.rod((-hx + 0.02, h - 0.018, s * (hz - 0.035)), (hx - 0.02, h - 0.018, s * (hz - 0.035)), 0.018, BRASS, 12)

# ---- the board of a sign hung before a door (4.4 x 1.375 m, drawn by the game on its +z side, 6 cm out from its middle): a dark plate in a
# brass edge, gold on its back, on two rods from the ceiling (hung), or flat on a wall
def board(hung=True):
    def go(K):
        f = wall((0, 0, 0.045), (1, 0, 0)); u, v = 2.31, 0.80; c = K.field(f, -u, -v, u, v); K.rim(f, rrect(-u, -v, u, v, 0.09, 6), rrect(-u + 0.085, -v + 0.085, u - 0.085, v - 0.085, 0.03, 6), 0.035, FRAME, -0.045, -0.02, 0.014, host=c)
        K.rim(f, rrect(-u + 0.075, -v + 0.075, u - 0.075, v - 0.075, 0.04, 6), rrect(-u + 0.093, -v + 0.093, u - 0.093, v - 0.093, 0.025, 6), 0.039, BRASS, 0.03, 0.0, 0.003, host=c, low=1); K.quad(f, -u + 0.08, -v + 0.08, u - 0.08, v - 0.08, DARK, 0.004, host=c)
        for s in (-1, 1):
            for w in (-0.62, 0.0, 0.62): K.bolt(f, s * (u - 0.04), w, 0.035, c, 0.013, 0.007)
        if not hung: return
        g = wall((0, 0, -0.0), (-1, 0, 0)); c = K.field(g, -u, -v, u, v); K.plate(g, rrect(-u, -v, u, v, 0.09, 6), 0.03, FRAME, 0.0, 0.012, host=c)
        for i in range(3): a = -u + 0.09 + i * (2 * u - 0.18) / 3; K.plate(g, rrect(a + 0.006, -v + 0.09, a + (2 * u - 0.18) / 3 - 0.006, v - 0.09, 0.03, 4), 0.045, GOLD, 0.03, 0.008, host=c)
        for s in (-1, 1): K.rod((s * 0.95, v - 0.03, 0.02), (s * 0.95, 1.52, 0.02), 0.022, BRASS, 12); [K.lathe((s * 0.95, y, 0.02), (0, d, 0), [(0.06, 0.0), (0.06, 0.02), (0.034, 0.045), (0.022, 0.06)], FRAME, 16, k=0.5) for y, d in ((v - 0.01, 1), (1.50, -1))]
    return go

# ---- the airlock's inner door, 4.5 x 4.5 x 0.3 m, its middle at the origin: it rises in one piece. Both its faces: a dark frame, gold
# plates, a dark one for its name and one along its foot for the stripes (the game lays both on: Ship.airlock_tex)
def hatch(K):
    a = 2.25; K.box(-a + 0.01, -a + 0.01, -0.09, a - 0.01, a - 0.01, 0.09, DARK, 0.0, k=0.3, bottom=True)
    for s in (1, -1):
        f = wall((0, 0, s * 0.10), (s, 0, 0)); c = K.field(f, -a, -a, a, a); K.rim(f, cham(-a, -a, a, a, 0.02), cham(-a + 0.17, -a + 0.17, a - 0.17, a - 0.17, 0.10), 0.05, FRAME, -0.05, -0.01, 0.016, host=c)
        K.rim(f, cham(-a + 0.158, -a + 0.158, a - 0.158, a - 0.158, 0.105), cham(-a + 0.176, -a + 0.176, a - 0.176, a - 0.176, 0.098), 0.054, BRASS, 0.045, 0.0, 0.003, host=c, low=1)
        K.plate(f, rrect(-a + 0.19, -a + 0.19, a - 0.19, -a + 0.80, 0.03, 3), 0.012, DARK, -0.01, 0.008, host=c, tint=2.2)   # (the stripes')
        for y0, y1, n in [(-1.42, -0.52, 2), (0.92, 2.04, 2)]:
            for i in range(n): u0 = -2.05 + i * 4.1 / n; K.plate(f, rrect(u0 + 0.008, y0, u0 + 4.1 / n - 0.008, y1, 0.03, 4), 0.02, GOLD, -0.01, 0.010, host=c)
        for u0, u1 in [(-2.05, -1.62), (1.62, 2.05)]: K.plate(f, rrect(u0 + 0.008, -0.50, u1 - 0.008, 0.90, 0.03, 4), 0.02, GOLD, -0.01, 0.010, host=c)
        K.plate(f, rrect(-1.60, -0.50, 1.60, 0.90, 0.05, 5), 0.024, FRAME, -0.01, 0.012, host=c)   # (its name's)
        for u in (-1.03, 1.03): louvre(K, f, c, u, 1.48, 1.1, 0.30, d=0.02, n=5)
        for u in (-1.84, 1.84):   # its locks: a brass knob on a dark plate
            K.lathe(f.at(u, 0.20, 0.02), f.n, [(0.13, 0.0), (0.13, 0.012), (0.115, 0.02), (0.05, 0.022), (0.05, 0.05), (0.075, 0.055), (0.075, 0.085), (0.06, 0.095), (0.0, 0.098)], BRASS, 24, host=c, spot=(u, 0.02))
        rail(K, F(f.at(0, 0, 0.05 + SKIN), f.u, f.v), c, v=-0.96, a=-1.5, b=1.5, posts=(-1.3, 0.0, 1.3), d=0.05)
        for u in (-a + 0.085, a - 0.085):
            for v in np.linspace(-a + 0.12, a - 0.12, 9): K.bolt(f, u, v, 0.05, c, 0.016, 0.009)
        for u in np.linspace(-a + 0.6, a - 0.6, 7): K.bolt(f, u, a - 0.085, 0.05, c, 0.016, 0.009)

# ---- a supply crate, 1.2 m each way about its middle: planks in a frame of boards, a brace across each side, brass on its corners
def crate(K):
    h = 0.6; b = 0.13
    def grain(p0, along, k=9.0):   # the wood's picture drawn out along the board
        for p in K.parts[p0:]:
            if p['mat'] == WOOD: p['uv'] = p['uv'] * ((0.16, 1.9) if along == 0 else (1.9, 0.16))
    faces = [wall((0, 0, h), (1, 0, 0)), wall((h, 0, 0), (0, 0, -1)), wall((0, 0, -h), (-1, 0, 0)), wall((-h, 0, 0), (0, 0, 1)), flat((0, h, 0))]
    for i, f in enumerate(faces):
        c = K.field(f, -h, -h, h, h); top = i == 4; n = 5
        for j in range(n):
            a = -h + 0.03 + j * (2 * h - 0.06) / n; q = len(K.parts); K.plate(f, rect(-h + 0.03, a + 0.004, h - 0.03, a + (2 * h - 0.06) / n - 0.004), -0.024, WOOD, -0.05, 0.006, host=c, tint=0.80 + 0.22 * K.brng.uniform()); grain(q, 0)
        K.quad(f, -h + 0.02, -h + 0.02, h - 0.02, h - 0.02, DARK, -0.05, host=c)
        for v0 in (-h, h - b): q = len(K.parts); K.plate(f, rect(-h + b + 0.002, v0, h - b - 0.002, v0 + b), 0.0, WOOD, -0.05, 0.010, host=c, tint=1.12); grain(q, 0)
        for u0 in (-h, h - b): q = len(K.parts); K.plate(f, rect(u0, -h, u0 + b, h), 0.0, WOOD, -0.05, 0.010, host=c, tint=1.12); grain(q, 1)
        if not top:   # the brace from corner to corner
            e = h - b; w = b * 0.68; s = 1 if i % 2 == 0 else -1; q = len(K.parts); z = [(-e, -e), (-e + w, -e), (e, e - w), (e, e), (e - w, e), (-e, -e + w)]; z = z if s > 0 else [(-x, y) for x, y in z][::-1]; K.plate(f, poly(z), -0.004, WOOD, -0.03, 0.008, host=c, tint=1.05); grain(q, 0)
        for su in (-1, 1):
            for sv in (-1, 1):   # the corners' brass: an L on each face, its bolts
                z = [(h - 0.19, h), (h - 0.19, h - 0.055), (h - 0.055, h - 0.055), (h - 0.055, h - 0.19), (h, h - 0.19), (h, h)][::-1]; z = [(su * x, sv * y) for x, y in z]; z = z if su * sv > 0 else z[::-1]; K.plate(f, poly(z)[::1], 0.004, BRASS, -0.004, 0.003, host=c)
                for x, y in ((h - 0.16, h - 0.028), (h - 0.028, h - 0.028), (h - 0.028, h - 0.16)): K.bolt(f, su * x, sv * y, 0.004, c, 0.012, 0.006, FRAME)
        if i in (1, 3): K.tube([f.at(-0.17, 0.06, 0.0), f.at(-0.16, 0.035, 0.035), f.at(-0.10, 0.0, 0.05), f.at(0.10, 0.0, 0.05), f.at(0.16, 0.035, 0.035), f.at(0.17, 0.06, 0.0)], 0.017, LEATHER, 10, host=c, spot=(0, -0.05), low=1); [K.lathe(f.at(x, 0.065, -0.004), f.n, [(0.04, 0.0), (0.04, 0.006), (0.03, 0.012), (0.0, 0.016)], BRASS, 12, host=c, spot=(x, 0.0), low=1) for x in (-0.17, 0.17)]
