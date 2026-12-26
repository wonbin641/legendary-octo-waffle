"""the ship's meshes and light maps, from the pieces' plans to files for pack.gd:  python build.py <work folder> [kit] [look] ...
(see README.md; bake.cpp compiled first, SHIP_BAKE says where; OIDN_DIR where bpy keeps its denoiser)"""
import copy, os, sys, time
from concurrent.futures import ProcessPoolExecutor
import cv2
from light import *
import mesh
import corridor as C
import rooms as R
import bridge as B
import hall as Q

BAKE = os.environ.get('SHIP_BAKE', 'bake'); WORK = sys.argv[1] if len(sys.argv) > 1 else os.environ.get('SHIP_WORK', 'work')
WARM = lin('ffc478'); PALE = lin('ffd9a0')
# each light's kind: what it sheds (its radiance, over pi times the light on what faces it whole), what it shows itself
KINDS = [(PALE * 13.0, lin('ffd27a') * 3.2),   # the ceiling's strips
    (PALE * 3.2, lin('ffcf74') * 2.6),         # the line of light along the floor
    (lin('fff0cc') * 2.2, lin('ffe9b4') * 1.7),   # a screen
    (WARM * 3.0, lin('ffd488') * 2.4),         # a door's seam
    (PALE * 6.0, lin('ffdf9c') * 3.0),         # a lamp
    (lin('ff3018') * 2.0, lin('ff3a22') * 2.0),   # a red one
    (WARM * 1.0, lin('000000')),               # light added where none is seen
    (WARM * 0.0, lin('05070c'))]               # the stars
PIECES = dict(shell_w=C.shell, shell_s=C.shell, left_p=C.left_panels, left_d=C.left_door, right_w=C.right_window, right_s=C.right_screen, right_d=C.right_door)
BAYS = dict(bay_w=('shell_w', 'left_p', 'right_w'), bay_s=('shell_s', 'left_p', 'right_s'))   # (the bays there are most of, whole: drawn at one go)
KIT_W = 1024
def kit(q, texel=0.024):
    out = {}
    for n, f in PIECES.items(): K = Kit(q, texel); K.tag = n; f(K); out[n] = K
    return out
def at(x=0, y=0, z=0, turn=0.0, sx=1.0):
    a = math.radians(turn); c, s = math.cos(a), math.sin(a); return np.array([[c * sx, 0, s, x], [0, 1, 0, y], [-s * sx, 0, c, z]], float)
def helper(z, k=1.0):   # a soft light along the corridor's middle, as the owner's corridor has a lamp under the ceiling in every bay
    f = under((0, 5.05, z)); return [dict(c=f.at(0, 0, 0), a=np.array([0.10, 0, 0]), b=np.array([0, 0, 1.6]), n=np.array([0, 1.0, 0]), kind=C.HELP, k=k), dict(c=f.at(0, 0, 0), a=np.array([0.10, 0, 0]), b=np.array([0, 0, 1.6]), n=np.array([0, -1.0, 0]), kind=C.HELP, k=k * 0.6),
        dict(c=f.at(0, 0, 0), a=np.array([0, 0.10, 0]), b=np.array([0, 0, 1.6]), n=np.array([1.0, 0, 0]), kind=C.HELP, k=k), dict(c=f.at(0, 0, 0), a=np.array([0, 0.10, 0]), b=np.array([0, 0, 1.6]), n=np.array([-1.0, 0, 0]), kind=C.HELP, k=k)]
# how the bays stand while the pieces' light is traced: two rows, the first plain, the second with the side doors
ROW_A = {k: (('left_p',), ('right_w', 'shell_w') if k % 2 == 0 else ('right_s', 'shell_s')) for k in range(-6, 8)}
ROW_B = dict(ROW_A); ROW_B[0] = (('left_p',), ('right_d', 'shell_s')); ROW_B[3] = (('left_d',), ('right_s', 'shell_s'))
def kit_scene(kits, HELPK=22.0):
    s = Scene(KINDS); W, H = kits['_size']; a = s.atlas(W, H)
    for r, (row, x) in enumerate([(ROW_A, 0.0), (ROW_B, 200.0)]):
        for k, (l, rr) in row.items():
            for n in l + rr: s.put(kits[n], a, at(x, 0, -4.0 * k))
            for h in helper(-4.0 * k, HELPK): s.light(dict(h, c=h['c'] + (x, 0, 0)))
    where = dict(shell_w=(0, 0.0), left_p=(0, 0.0), right_w=(0, 0.0), right_s=(1, 0.0), shell_s=(1, 0.0), right_d=(0, 200.0), left_d=(3, 200.0))
    for n, (k, x) in where.items(): s.want(a, *texels(kits[n], W, H, at(x, 0, -4.0 * k)))
    return s, a
def helpers(s, xf, zs, y=5.05, k=22.0, half=1.6):
    """soft lights along a way's middle, put where xf says"""
    for z in zs:
        for h in helper(z, k): c = h['c'].copy(); c[1] = y; s.light(dict(h, c=c, a=h['a'], b=h['b'] * half / 1.6), xf)
def make(plan, texel, qs=(2, 1, 0)):
    """the pieces of a plan {name: maker} in their three finenesses: [{name: Kit}] * 3"""
    out = []
    for q in qs:
        d = {}
        for n, f in plan.items(): K = Kit(q, texel); K.tag = n; f(K); d[n] = K
        out.append(d)
    for n in plan:
        for d in out[1:]: assert len(d[n].charts) == len(out[0][n].charts), (n, len(d[n].charts), len(out[0][n].charts))
    return out
def write(ks, width, cut={}, many={}, files=True):
    """packs their charts on one picture width wide, writes the meshes; the picture's height and each copy's place on it. cut: {name:
    metres}: a big one's cells, each a mesh of its own (so what is far off is drawn with fewer triangles, and what is behind you not at all)"""
    slots, h, spots = layout(ks[0], width, many=many); H = int(math.ceil(h / 64) * 64); print('map %d x %d' % (width, H), '%.0f%% full' % (100 * sum(x.w * x.h * len(spots[n]) for n, v in slots.items() for x in v) / width / H))
    for d in ks:
        for n in d: place(d[n], slots[n])
    if files:
        with ProcessPoolExecutor(4) as ex:
            for n, r in ex.map(_write1, [(n, [d[n] for d in ks], width, H, cut.get(n)) for n in ks[0]]): print(n, len(r), sum(x[0] for x in r), np.sum([x[1] for x in r], 0))
    return H, spots
def _write1(q):
    n, k, width, H, cut = q
    for f in os.listdir(WORK):
        if f.startswith(n + '@'): os.remove(os.path.join(WORK, f))
    r = [mesh.write(os.path.join(WORK, n + ('@' + c if c else '') + '.mesh'), k, width, H, c) for c in (mesh.cells(k, cut) if cut else [None])]; return n, [x for x in r if x[0]]
# the small places (rooms.py) and the leaves of the doors as seen from them
ROOMS = dict(turn=R.turn, end=R.end, lock=R.lock, passage=R.passage, d0a_out=R.leaf(10, 6, True, True), d0b_out=R.leaf(10, 6, False, True), d1a_out=R.leaf(4, 6, True, True), d1b_out=R.leaf(4, 6, False, True), d2a_in=R.leaf(4, 3.5, True, False), d2b_in=R.leaf(4, 3.5, False, False), bar=R.barricade, board=R.board(), hatch=R.hatch)
def rooms_scene(ks, H, W, kits, kE, kok):
    s = Scene(KINDS); a = s.atlas(W, H); kw, kh = kits['_size']; ka = s.atlas(kw, kh, kE, kok); ID = at()
    def bays(xf_of, ks_):   # the corridor's bays beyond, as they were traced
        for k in ks_:
            for n in ('left_p', 'right_w', 'shell_w') if k % 2 == 0 else ('left_p', 'right_s', 'shell_s'): s.put(kits[n], ka, xf_of(k))
            for h in helper(0.0, 22.0): s.light(h, xf_of(k))
    def go(n, xf, want=True):
        s.put(ks[n], a, xf)
        if want: s.want(a, *texels(ks[n], W, H, xf))
    go('turn', at()); bays(lambda k: at(0, 0, 7.0 + 4 * k, 0, 0.95), range(5)); bays(lambda k: at(9.75 + 4 * k, 0, 0, -90), range(5)); helpers(s, at(), [3.2, -1.0]); helpers(s, at(2.6, 0, 0, -90), [0.0, -3.2])
    x = 300.0; go('end', at(x)); bays(lambda k: at(x, 0, 4.0 + 4 * k), range(5)); helpers(s, at(x), [0.2], half=1.1)
    for n in ('d0a_out', 'd0b_out'): go(n, at(x, 0, -1.7, 90))
    go('board', at(x, 4.5, 2.8))
    x = 600.0; go('lock', at(x)); go('hatch', at(x, 2.25, -2.25)); bays(lambda k: at(x, 0, -5.25 - 4 * k, 0, 0.95), range(5)); helpers(s, at(x), [0.0], 3.6, 15.0, 0.8)
    x = 900.0; go('passage', at(x)); helpers(s, at(x), [-4.6, -1.5, 1.6, 4.7], 4.9, 11.0, 1.2)
    for n in ('d1a_out', 'd1b_out'): go(n, at(x, 0, -6.7, 90))
    for n in ('d2a_in', 'd2b_in'): go(n, at(x, 0, 6.7, 90))
    x = 1200.0; bays(lambda k: at(x, 0, 8.0 - 4 * k), range(5)); go('bar', at(x - 3.25, 0, -2.0, 90))   # (a barricade by the corridor's left wall)
    # the floor's shade under it: the light on the floor there with it and without
    b = s.atlas(*BAR_SHADE); w, h = BAR_SHADE; v, u = np.mgrid[0:h, 0:w]; u = ((u + .5) / w - .5) * 4.6; v = ((v + .5) / h - .5) * 2.4
    for i, x in enumerate((1200.0, 1500.0)):
        if i: bays(lambda k: at(x, 0, 8.0 - 4 * k), range(5)); b = s.atlas(*BAR_SHADE)
        P = np.stack([x - 3.25 + v, np.full_like(u, 0.004), -2.0 - u], -1).reshape(-1, 3); n = len(P); s.want(b, np.arange(n), P, np.tile((0.0, 1.0, 0.0), (n, 1)), np.tile((0, 0, -4.6 / w), (n, 1)), np.tile((2.4 / h, 0, 0), (n, 1)))
    return s, a
HALL_EYE = (21.0, 3.0, 25.0)   # (where the picture of what shines in the hall is made from: clear of the pillars)
BAR_SHADE = (92, 48)   # (4.6 m along it, 2.4 m across)
# the control room (bridge.py)
def fine(f, k):   # a maker whose charts are k times as fine
    def g(K): K.texel /= k; f(K); K.texel *= k
    return g
# (a room so high wants stronger lamps)
def louder(tint=(1.0, 1.0, 1.0), **k): return [(a * k.get(n, 1.0) * np.array(tint), b) for n, (a, b) in zip('STRIP GUIDE SCRN SEAM LAMP RED HELP STAR'.split(), KINDS)]
BR_KINDS = louder(STRIP=2.7, GUIDE=1.7, SCRN=1.4, SEAM=1.7)
BRIDGE = dict(br_shell=B.b_shell, br_n=lambda K: B.b_side(K, False), br_s=lambda K: B.b_side(K, True), br_w=B.b_west, br_e=B.b_east, br_gal=B.b_gallery, br_stairs=B.b_stairs, br_deck=fine(B.b_deck, 1.5), br_console=fine(B.console, 2.2), br_console2=fine(B.console, 2.2), br_wallcon=fine(B.wallcon, 2.2), br_wallcon2=fine(B.wallcon, 2.2), br_wincon=fine(B.wincon, 2.2), br_block=B.stairblock, br_crate=fine(R.crate, 3.0), br_board=R.board(False),
    d0a_in=fine(R.leaf(10, 6, True, False), 1.5), d0b_in=fine(R.leaf(10, 6, False, False), 1.5), d2a_out=fine(R.leaf(4, 3.5, True, True), 1.8), d2b_out=fine(R.leaf(4, 3.5, False, True), 1.8))
CONSOLES = [(x, z) for x in (21.5, 26.5) for z in (6.0, 11.5, -6.0, -11.5)]   # (the row out in the room, the row under the gallery)
def bridge_scene(ks, W, H):
    s = Scene(BR_KINDS); a = s.atlas(W, H)
    def go(n, xf, want=True):
        s.put(ks[n], a, xf)
        if want: s.want(a, *texels(ks[n], W, H, xf))
    for n in BRIDGE:
        if n in ('br_shell', 'br_n', 'br_s', 'br_w', 'br_e', 'br_gal', 'br_stairs', 'br_deck'): go(n, at())
    for i, (x, z) in enumerate(CONSOLES): go('br_console' if x < 25 else 'br_console2', at(x, 0, z), i % 4 == 0)
    for i, (x, y, z, t) in enumerate([(19, 0, -20.1, 0), (24, 0, -20.1, 0), (19, 0, 20.1, 180), (24, 0, 20.1, 180), (19, 7, -20.1, 0), (25, 7, -20.1, 0), (19, 7, 20.1, 180), (25, 7, 20.1, 180)]): go('br_wallcon' if y == 0 else 'br_wallcon2', at(x, y, z, t), i % 4 == 0)
    for i, z in enumerate((3.5, 11.5, -3.5, -11.5)): go('br_wincon', at(30.6, 7, z, -90), i == 0)
    go('br_board', at(13.3, 8.6, -20.5)); go('d0a_in', at(-0.3)); go('d0b_in', at(-0.3)); go('d2a_out', at(13.5, 0, -20.8, 90)); go('d2b_out', at(13.5, 0, -20.8, 90)); s.want(a, *texels(ks['br_block'], W, H, at(9.0, 5 * B.RISE, 18.0)))
    return s, a, [guest(ks['br_crate'], a, W, H, at(18.6, 0.6, 8.6, 12))]
# the main hall (hall.py): its lamps' light and the gravity device's each a picture of its own (the device's goes out as it is wrecked)
HL_KINDS = louder((1.0, 0.88, 0.74), STRIP=3.4, GUIDE=1.3, SCRN=1.2, SEAM=2.6, LAMP=2.8)   # (and warmer: here less of it comes by way of the gold walls)
HALL = dict(hl_floor_n=Q.h_floor('n'), hl_floor_w=Q.h_floor('w'), hl_seats=Q.h_seats, hl_bottom=Q.h_bottom, hl_steps_n=Q.h_steps('n'), hl_steps_w=Q.h_steps('w'), hl_a=Q.h_bay('a'), hl_b=Q.h_bay('b'), hl_n=Q.h_bay('n'), hl_w=Q.h_bay('w'), hl_d=Q.h_bay('d'), hl_pilaster=Q.h_pilaster, hl_posts=Q.h_posts, hl_roof_n=Q.h_roof('n'), hl_roof_w=Q.h_roof('w'),
    hl_dais=Q.h_dais, hl_pil1=Q.pillar(1.5, 32.22, True), hl_pil2=Q.pillar(1.25, 32.0, False), hl_ring1=Q.ring(9.0, 12), hl_ring2=Q.ring(3.6, 6), hl_box1=fine(Q.cargo(0), 1.15), hl_box2=fine(Q.cargo(1), 1.15), hl_lid=Q.lid, hl_beacon=Q.beacon, hl_crate=fine(R.crate, 4.5), d1a_in=fine(R.leaf(4, 6, True, False), 2.2), d1b_in=fine(R.leaf(4, 6, False, False), 2.2))
CARGO = [(-42.6, 29.0, 0, 1, 5.378), (-43.4, 14.0, 0, 0, 5.137), (-42.6, -14.0, 0, 0, 5.396), (-43.4, -29.0, 0, 1, 5.648), (42.6, 29.0, 180, 0, 5.457), (43.4, 14.0, 180, 1, 5.688), (42.6, -14.0, 180, 1, 5.375), (43.4, -29.0, 180, 0, 5.322), (-22.0, -42.6, -90, 1, 5.446), (22.0, -42.6, -90, 0, 5.56), (-30.0, 42.6, 90, 0, 5.424), (36.0, 42.6, 90, 1, 5.396)]   # (x, z, turned, which kind, how high: Ship._hall's own numbers)
def hall_plan():
    """what stands where in the hall: (piece, x, y, z, turned, its width's scale, its height's); ShipArt puts them so, each lit from a patch of its own. After the last True: what the game places itself (it moves)"""
    P = [(n, 0, 0, 0, 0, 1, 1) for n in ('hl_seats', 'hl_bottom', 'hl_posts', 'hl_dais')]
    for n in ('floor', 'steps', 'roof'): P += [('hl_%s_n' % n, 0, 0, 0, 0, 1, 1), ('hl_%s_n' % n, 0, 0, 0, 180, 1, 1), ('hl_%s_w' % n, 0, 0, 0, 0, 1, 1), ('hl_%s_w' % n, 0, 0, 0, 180, 1, 1)]
    for sd, turn in (('n', 0), ('s', 180), ('w', 90), ('e', -90)):
        A, D = Q.half(sd, Q.HX, Q.HZ); m = at(0, 0, 0, turn); w = A / 4
        for i in range(8): p = m @ (-A + (i + 0.5) * w, 0, -D, 1); P.append(('hl_' + Q.PLAN[sd][i], p[0], 0, p[2], turn, w / Q.BW, 1))
        for i in range(1, 8): p = m @ (-A + i * w, 0, -D, 1); P.append(('hl_pilaster', p[0], 0, p[2], turn, 1, 1))
    for i, (sx, sz) in enumerate([(1, 1), (1, -1), (-1, -1), (-1, 1)]): P += [('hl_pil1', sx * 31.875, -3.0, sz * 32.375, 90 * i, 1, 1), ('hl_pil2', sx * 16.325, -9.0, sz * 16.825, 90 * i, 1, 1)]
    P += [('hl_box%d' % (k + 1), x, 0, z, t, 1, h / 5.4) for x, z, t, k, h in CARGO] + [('hl_beacon', x, 17.6, z, t, 1, 1) for x, z, t in [(-46.15, -30, 90), (-46.15, 30, 90), (46.15, -30, -90), (46.15, 30, -90), (-30, -46.65, 0), (30, -46.65, 0), (-24, 46.65, 180), (24, 46.65, 180)]]; still = len(P)
    P += [('hl_ring1', 0, 31.7, 0, 0, 1, 1), ('hl_ring2', 0, 41.0, 0, 0, 1, 1)] + [('hl_lid', x, y, z, 0, 1, 1) for x, y, z in Q.HATCH] + [('hl_crate', -33.0, 0.6, -42.0, 12, 1, 1), ('d1a_in', 5.0, 0, 47.3, 90, 1, 1), ('d1b_in', 5.0, 0, 47.3, 90, 1, 1)]; return P, still
ALONE = ('hl_beacon',)   # (these share the first one's patch)
def hall_scene(ks, W, H, spots, plan):
    s = Scene(HL_KINDS); s.split = 6.0; a = s.atlas(W, H); seen = {}; guests = []
    for n, x, y, z, turn, sx, sy in plan:
        xf = at(x, y, z, turn, sx); xf[:, 1] *= sy; j = seen.get(n, 0); seen[n] = j + 1; spot = spots[n][min(j, len(spots[n]) - 1)]; two = [xf] if n != 'hl_lid' else [at(x - 0.6, y, z), at(x + 0.6, y, z, 180)]
        if n == 'hl_crate': guests.append(guest(ks[n], a, W, H, xf, spot)); continue
        for q in two: s.put(ks[n], a, q, spot=spot)
        if n not in ALONE or j == 0: s.want(a, *texels(ks[n], W, H, two[0], spot))
    return s, a, guests
CORE_L = lin('ffd9a0') * 10.0
def core_lights():   # the column of light itself: eight upright strips round it, in lengths
    out = []; r = Q.CORE_R + 0.03; w = r * math.tan(math.pi / 8); y0 = Q.CORE_0 + 0.95; n = 10; h = (Q.CORE_1 - y0) / n
    for i in range(8):
        t = i / 8 * TAU; o = np.array([math.cos(t), 0, math.sin(t)]); u = np.array([-math.sin(t), 0, math.cos(t)])
        for j in range(n): out.append(np.concatenate([o * r + (0, y0 + (j + 0.5) * h, 0), u * w, (0, h / 2, 0), o, CORE_L, [0.0]]))
    return out
def halve(E, ok):   # a map at half its size
    h, w = E.shape[:2]; k = ok.astype(np.float32)[..., None]; box = lambda v: v.reshape(h // 2, 2, w // 2, 2, -1).sum((1, 3)); n = box(k); E2 = (box(E * k) / np.maximum(n, 1)).astype(np.float32); o2 = (n[..., 0] > 0).astype(np.uint8); return grow(E2.copy(), o2, 4)
def shine_room(s, path, eye, W=1024, H=512):
    """what a room looks like from eye, all round it (across: about the upright from x to z; down: from overhead to underfoot)"""
    a = (np.arange(W) + 0.5) / W * TAU; b = (np.arange(H) + 0.5) / H * math.pi; A, B_ = np.meshgrid(a, b); d = np.stack([np.cos(A) * np.sin(B_), np.cos(B_), np.sin(A) * np.sin(B_)], -1); n = 4; C_ = 0
    s.X = []; se = s.se; s.se = s.hi; rg = np.random.default_rng(1)
    for i in range(n): j = nrm(d + rg.normal(0, 0.0025, d.shape)); C_ = C_ + s.run(rays=np.concatenate([np.broadcast_to(np.asarray(eye, float), j.shape), j], -1).reshape(-1, 6), exe=BAKE, bounces=0, quiet=True)[1]
    s.se = se; c = (C_ / n).reshape(H, W, 3); levels(path, c, True, False); return c
def guest(K, a, W, H, xf, spot=(0, 0)): return lambda t: (t.put(K, a, xf, spot=spot), t.want(a, *texels(K, W, H, xf, spot)))
def solve(s, atlas_sizes, guests=(), **kw):
    """runs the tracer, puts each map together, takes out its noise, fills its gaps: [E, H x W x 3]. guests: what stands there only to find
    its own light (a crate: the game puts its crates elsewhere), traced after all the rest, so that none of its shade stays on the floor"""
    out, C_ = s.run(exe=BAKE, **kw); X = s.X; maps = []
    if guests:
        t = copy.copy(s); [setattr(t, k, list(v)) for k, v in vars(s).items() if isinstance(v, list)]; t.X = []; t.at = [(w, h, E.copy(), ok.copy()) for w, h, E, ok in s.at]
        for (a, k, *_), (D, e, bad) in zip(X, out): W = t.at[a][0]; g = bad < 0.35; t.at[a][2][k[g] // W, k[g] % W] = e[g]; t.at[a][3][k[g] // W, k[g] % W] = 1
        for g in guests: g(t)
        o2, _ = t.run(exe=BAKE, **kw); X = X + t.X; out = out + o2
    for a, (W, H) in atlas_sizes.items():
        E = np.zeros((H, W, 3), np.float32); ok = np.zeros((H, W), np.uint8); N = np.zeros((H, W, 3), np.float32)
        for (at_, k, P, Nn, U, V), (D, e, bad) in zip(X, out):
            if at_ != a: continue
            y, x = k // W, k % W; good = bad < 0.35; E[y[good], x[good]] = e[good]; ok[y[good], x[good]] = 1; N[y, x] = Nn
        grow(E, ok, 6); E = np.maximum(denoise(E, N), 0); maps.append((a, E, ok))
    return maps
def show(s, views, path, e=1.12, w=960, h=540):
    R = np.concatenate([camera(a, b, 74, w, h) for a, b in views]); s.X = []; _, c = s.run(rays=R, exe=BAKE, bounces=0, quiet=True); ims = []
    for i in range(len(views)): im = aces(c[i * w * h:(i + 1) * w * h].reshape(h, w, 3), e); ims.append(cv2.cvtColor((im * 255).round().astype(np.uint8), cv2.COLOR_RGB2BGR))
    rows = [np.hstack(ims[i:i + 2]) for i in range(0, len(ims) - 1, 2)] if len(ims) > 1 else ims; cv2.imwrite(path, np.vstack(rows))

ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'art', 'ship')
E_MAX = 6.0; SHINE_MAX = 16.0   # (ShipArt's): the brightest its light maps and its pictures of what shines can hold
def webp(path, rgb, q=95): cv2.imwrite(path, cv2.cvtColor((np.clip(rgb, 0, 1) * 255).round().astype(np.uint8), cv2.COLOR_RGB2BGR), [cv2.IMWRITE_WEBP_QUALITY, q])
def light_map(name, E): webp(os.path.join(ART, name + '.webp'), np.sqrt(np.clip(E / E_MAX, 0, 1)), 100)
def shine_tube(s, path, W=512, H=128, cy=3.0, L=8.0):
    """what the corridor looks like from its middle, all round it (across) and along two bays (down): for what shines in it. The lamps as bright as they are, not as they show"""
    a = (np.arange(W) + 0.5) / W * TAU; z = (np.arange(H) + 0.5) / H * L - 2.0; A, Z = np.meshgrid(a, z); d = np.stack([np.cos(A), np.sin(A), np.zeros_like(A)], -1); o = np.stack([np.zeros_like(A), np.full_like(A, cy), Z], -1)
    s.X = []; se = s.se; s.se = s.hi; _, c = s.run(rays=np.concatenate([o, d], -1).reshape(-1, 6), exe=BAKE, bounces=0, quiet=True); s.se = se; c = c.reshape(H, W, 3); levels(path, c, True, True); return c
def levels(path, c, wu, wv):
    """a picture and its softer and softer levels, blurred as light, in one strip (ShipArt.shine_tex takes it apart); wu, wv: whether it goes round"""
    H, W = c.shape[:2]; out = np.zeros((H + H // 2, W, 3)); out[:H] = c; x = 0; f = c.astype(np.float64); w, h = W, H
    while w > 1 or h > 1:
        k = 3; g = np.pad(f, ((k, k), (0, 0), (0, 0)), mode='wrap' if wv else 'edge'); g = np.pad(g, ((0, 0), (k, k), (0, 0)), mode='wrap' if wu else 'edge'); g = cv2.GaussianBlur(g, (0, 0), 0.75)[k:-k, k:-k].reshape(h, w, 3)
        nw, nh = max(1, w // 2), max(1, h // 2); f = g[:nh * (h // nh)].reshape(nh, h // nh, w, 3).mean(1)[:, :nw * (w // nw)].reshape(nh, nw, w // nw, 3).mean(2); w, h = nw, nh; out[H:H + h, x:x + w] = f; x += w
    webp(path, np.sqrt(np.clip(out / SHINE_MAX, 0, 1)), 97)

if __name__ == '__main__':
    os.makedirs(WORK, exist_ok=True); os.makedirs(ART, exist_ok=True); steps = sys.argv[2:] or ['kit']; fast = 'fast' in steps; Q_ = dict(shadow=16, gather=48, first=24) if fast else dict(shadow=64, gather=196, first=64)
    if 'kit' in steps:
        t = time.time(); kits = kit(2); slots, h, _ = layout(kits, KIT_W); H = int(math.ceil(h / 64) * 64); print('kit map %d x %d' % (KIT_W, H), '%.0f%% full' % (100 * sum(x.w * x.h for v in slots.values() for x in v) / KIT_W / H))
        for n in PIECES: place(kits[n], slots[n])
        less = [kit(1), kit(0)]
        for ks in less:
            for n in PIECES: assert len(ks[n].charts) == len(kits[n].charts), n; place(ks[n], slots[n])
        for n in PIECES: print(n, mesh.write(os.path.join(WORK, n + '.mesh'), [kits[n], less[0][n], less[1][n]], KIT_W, H))
        for n, of in BAYS.items(): print(n, mesh.write(os.path.join(WORK, n + '.mesh'), [mesh.joined([k[x] for x in of]) for k in (kits, *less)], KIT_W, H))
        if 'mesh' in steps: sys.exit()
        kits['_size'] = (KIT_W, H); s, a = kit_scene(kits); print('scene', time.time() - t)
        maps = solve(s, {a: (KIT_W, H)}, **Q_); E = maps[0][1]; ok = maps[0][2]; np.save(os.path.join(WORK, 'kit_E.npy'), E); np.save(os.path.join(WORK, 'kit_ok.npy'), ok); print('traced', time.time() - t, 'light: mean', E[ok > 0].mean(0), 'most', E.max()); light_map('kit', E)
        s.at[a] = (KIT_W, H, E, ok); c = shine_tube(s, os.path.join(ART, 'shine.webp')); print('shine', c.mean((0, 1)), c.max())
        show(s, [((0, 1.62, 6.0), (0, 2.0, -12.0)), ((2.5, 1.62, 5.0), (-4.5, 2.2, -4.0)), ((-3.0, 1.62, 4.0), (5.0, 2.0, -2.5)), ((200.0, 1.62, 5.0), (203.5, 1.9, -3.0))], os.path.join(WORK, 'kit_look.png')); print('all', time.time() - t)
    if 'rooms' in steps:
        t = time.time(); W = 1024; ks = make(ROOMS, 0.036); H, _ = write(ks, W)
        if 'mesh' in steps: sys.exit()
        kits = kit(2); slots, h, _ = layout(kits, KIT_W); [place(kits[n], slots[n]) for n in PIECES]; kits['_size'] = (KIT_W, int(math.ceil(h / 64) * 64))
        s, a = rooms_scene(ks[0], H, W, kits, np.load(os.path.join(WORK, 'kit_E.npy')), np.load(os.path.join(WORK, 'kit_ok.npy'))); print('scene', time.time() - t); maps = solve(s, {a: (W, H), a + 2: BAR_SHADE, a + 3: BAR_SHADE}, **Q_); E, ok = maps[0][1:]; np.save(os.path.join(WORK, 'rooms_E.npy'), E); k = np.where(maps[1][2][..., None] > 0, maps[1][1] / np.maximum(maps[2][1], 1e-4), 0); e = np.minimum(1, np.minimum.outer(np.minimum(np.arange(48), 47 - np.arange(48)) / 9, np.minimum(np.arange(92), 91 - np.arange(92)) / 12)); k = 1 - (1 - np.minimum(k, 1)) * (e * e * (3 - 2 * e))[..., None]; print('shade', k.min(), k.max(), k.shape); webp(os.path.join(ART, 'bar_shade.webp'), srgb(np.clip(k, 0, 1)), 98); print('traced', time.time() - t, 'light: mean', E[ok > 0].mean(0), 'most', E.max()); light_map('rooms', E); s.at[a] = (W, H, E, ok)
        show(s, [((0, 1.62, 14.0), (0, 2.4, -5.0)), ((-1.0, 1.62, 3.5), (6.0, 2.3, -4.0)), ((16.0, 1.62, 0.0), (-5.0, 2.4, 0.0)), ((300.0, 1.62, 9.0), (300.0, 2.6, -2.0)), ((600.0, 1.62, -9.0), (600.0, 2.4, 0.0)), ((900.0, 1.62, 5.6), (900.0, 2.6, -7.0)), ((900.0, 1.62, -5.6), (900.0, 2.4, 7.0)), ((3.0, 1.62, -3.0), (-5.0, 2.2, 1.0))], os.path.join(WORK, 'rooms_look.png')); print('all', time.time() - t)
    if 'bridge' in steps:
        t = time.time(); W = 1024; ks = make(BRIDGE, 0.078); H, _ = write(ks, W, dict(br_shell=10.4, br_n=10.4, br_s=10.4, br_w=10.4, br_gal=10.4))
        if 'mesh' in steps: sys.exit()
        s, a, crate = bridge_scene(ks[0], W, H); print('scene', time.time() - t)
        maps = solve(s, {a: (W, H)}, crate, **Q_); E, ok = maps[0][1:]; np.save(os.path.join(WORK, 'bridge_E.npy'), E); print('traced', time.time() - t, 'light: mean', E[ok > 0].mean(0), 'most', E.max()); light_map('bridge', E); s.at[a] = (W, H, E, ok)
        shine_room(s, os.path.join(ART, 'shine_br.webp'), (15.5, 6.0, 0.0))
        show(s, [((1.5, 1.62, 0.0), (30.0, 5.0, 0.0)), ((29.0, 8.62, -13.0), (2.0, 4.0, 8.0)), ((3.0, 1.62, 12.0), (18.0, 4.0, -20.0)), ((23.0, 1.62, 0.0), (0.0, 6.0, 0.0)), ((18.0, 1.62, 8.0), (31.0, 3.0, 20.0)), ((9.0, 4.2, 18.0), (28.0, 8.0, -12.0)), ((18.5, 1.62, 3.0), (27.0, 1.2, 9.0)), ((13.5, 1.62, -12.0), (13.5, 1.8, -21.0))], os.path.join(WORK, 'bridge_look.png')); print('all', time.time() - t)
    if 'hall' in steps:
        t = time.time(); W = 1024; look = 'look' in steps; plan, still = hall_plan(); many = {}
        for q in plan: many[q[0]] = 1 if q[0] in ALONE else many.get(q[0], 0) + 1
        ks = make(HALL, 0.15, (2,) if look else (2, 1, 0)); print('made', time.time() - t); H, spots = write(ks, W, {}, many, not look); s, a, crate = hall_scene(ks[0], W, H, spots, plan); print('scene', time.time() - t, len(s.lights), 'lights')
        with open(os.path.join(WORK, 'hall.plan'), 'w') as f:   # (for pack.gd: the piece, where it stands, how far its patch is from the first's; a line without a place: what the game puts there itself)
            seen = {}
            for i, q in enumerate(plan): j = seen.get(q[0], 0); seen[q[0]] = j + 1; e = spots[q[0]][min(j, len(spots[q[0]]) - 1)]; f.write(' '.join([q[0]] + ['%.6f' % v for v in q[1:]] + ['%.8f' % (e[0] / W), '%.8f' % (e[1] / H), '1' if i < still else '0']) + '\n')
        if 'mesh' in steps: sys.exit()
        E, ok = solve(s, {a: (W, H)}, crate, **Q_)[0][1:]; print('lamps', time.time() - t, 'light: mean', E[ok > 0].mean(0), 'most', E.max()); lamps = s.lights; s.lights = core_lights(); Ec = solve(s, {a: (W, H)}, crate, **Q_)[0][1]; print('device', time.time() - t, 'light: mean', Ec[ok > 0].mean(0), 'most', Ec.max()); s.lights = lamps
        np.save(os.path.join(WORK, 'hall_E.npy'), E); np.save(os.path.join(WORK, 'hall_Ec.npy'), Ec); light_map('hall', E); light_map('hall_core', halve(Ec, ok)); s.at[a] = (W, H, E + Ec, ok); shine_room(s, os.path.join(ART, 'shine_hl.webp'), HALL_EYE)
        show(s, [((5.0, 1.62, 44.0), (0.0, 6.0, 0.0)), ((-44.0, 1.62, -36.0), (10.0, 4.0, 20.0)), ((8.0, -10.4, 9.0), (-6.0, 14.0, -14.0)), ((-40.0, 1.62, 34.0), (-46.5, 7.0, -10.0)), ((20.0, 1.62, 40.0), (5.0, 4.5, 47.0)), ((0.0, 1.62, -40.0), (30.0, 8.0, -47.0)), ((30.0, 20.0, 30.0), (-10.0, -4.0, -10.0)), ((-38.5, 1.62, -20.0), (-20.0, -9.0, 0.0))], os.path.join(WORK, 'hall_look.png')); print('all', time.time() - t)
