"""드론 A의 모양: 주인이 준 네 방향 사진에서 잰 치수로 부품을 하나씩 지어요. python model.py <나갈 폴더>
부품은 한 번만 짓고(펼친 그림도 하나) 여러 자리에 놓아요: 팔 넷, 모터 여덟, 날개 여덟, 나사 백여 개."""
import sys, os, math, pickle
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from scipy.interpolate import PchipInterpolator

# the pieces that move or come apart by themselves (droneart.gd has the same numbers)
FRAME = 0; ARM = (1, 2, 3, 4)                 # (front left, front right, back left, back right)
PROP = ((5, 6), (7, 8), (9, 10), (11, 12))    # (each arm's upper and lower)
POD = 13; BATT = 14; SKID_L = 15; SKID_R = 16; YOKE = 17; BALL = 18; WHIP = 19; BOX = 20; ESC_L = 21; ESC_R = 22; NB = 23
# what they are made of (paint.py)
OLIVE, DARK, ANOD, CARBON, BLUE, LIGHT, RUBBER, BRONZE, STEEL, GLASS, COPPER, BLADE, WEB, RED, BOARD, CASE, BRASS = range(17)

MX, MZ = 0.345, 0.2576                        # a motor's place from the middle
ARM_DIR = math.radians(32.9)                  # an arm's lean from straight out to the side
POD_Y, NOSE_Z = 0.103, 0.300
BALL_AT = (0.0, -0.1390, 0.1650); BALL_R = 0.0505
PLATE = 0.0215                                # the middle of the top plate's thickness, and of the bottom one's below
PARTS = []

def put(o, name, mat, bone=FRAME, places=None, dens=1.0, lod=2, near=1.0):
    """a piece and where it stands: places a list of (matrix, bone). dens: how finely it is painted; lod: the furthest mesh it is still in"""
    o.name = name
    PARTS.append(dict(name=name, obj=o, mat=mat, places=places or [(Matrix.Identity(4), bone)], dens=dens, lod=lod, near=near))
    return o
SCREWS = []
def bolt(at, out, r=0.0026, bone=FRAME, roll=0.0, lod=0):
    SCREWS.append((aim(at, out) @ RY(roll) @ S(r / 0.0026, r / 0.0026, r / 0.0026), bone, lod))
def mir(m): return S(-1, 1, 1) @ m

# ================================================================ the arms ================================================================
def arm_frames():
    out = []
    for sx, sz in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        d = Vector((sx * math.cos(ARM_DIR), 0, sz * math.sin(ARM_DIR))); y = Vector((0, 1, 0)); out.append(frame((sx * MX, 0, sz * MZ), d, y, d.cross(y)))
    return out
AF = arm_frames()
def arms():
    ps = [(m, b) for m, b in zip(AF, ARM)]
    L0, L1 = -0.316, -0.046   # (along the arm, the motor's axis 0)
    tube = sweep([(L0, 0, 0), (L1 + 0.006, 0, 0)], rrect(0.029, 0.033, 0.0032, 3), up=(0, 1, 0), caps=False); put(tube, 'arm tube', CARBON, places=ps, dens=1.0)
    # the block the motors stand on: cut from one piece, its corners taken off, a sleeve round the arm behind it
    ol = [(0.0325, -0.0135), (0.0325, 0.0135), (0.0220, 0.0262), (-0.0205, 0.0262), (-0.0290, 0.0200), (-0.0400, 0.0200), (-0.0400, -0.0200), (-0.0290, -0.0200), (-0.0205, -0.0262), (0.0220, -0.0262)]
    b = slab(ol, 0.038, 0.0016, seg=2, xf=RX(-90)); put(b, 'arm block', ANOD, places=ps, dens=1.25)
    c = slab(rrect(0.0425, 0.0410, 0.0035, 3), 0.0095, 0.0012, xf=T(-0.0457, 0, 0) @ RY(90)); put(c, 'arm collar', ANOD, places=ps, dens=1.1)
    # the clamp at its root, between the plates
    r = slab(rrect(0.0388, 0.0386, 0.0025, 2), 0.015, 0.001, xf=T(-0.2860, 0, 0) @ RY(90)); put(r, 'arm root', DARK, places=ps, dens=0.9)
    for m, bn in ps:
        for sy in (-1, 1):
            for a, z, o in ((0.0175, 0.0262, 1), (-0.0160, 0.0262, 1), (0.0175, -0.0262, -1), (-0.0160, -0.0262, -1), (-0.0345, 0.0200, 1), (-0.0345, -0.0200, -1)):
                bolt(m @ V(a, sy * 0.0135, z), m.to_3x3() @ V(0, 0, o), 0.0024, bn)
            for z in (-0.0085, 0.0085): bolt(m @ V(0.0325, sy * 0.0135, z), m.to_3x3() @ V(1, 0, 0), 0.0024, bn)
            for z in (-0.0155, 0.0155): bolt(m @ V(-0.0352, sy * 0.019, z), m.to_3x3() @ V(0, sy, 0), 0.0021, bn)
            for a, z in ((0.0225, 0.013), (0.0225, -0.013), (-0.0245, 0.016), (-0.0245, -0.016)): bolt(m @ V(a, sy * 0.019, z), m.to_3x3() @ V(0, sy, 0), 0.0021, bn)

def motors():
    up = [(m @ T(0, 0.019, 0), b) for m, b in zip(AF, ARM)]; dn = [(m @ RX(180) @ T(0, 0.019, 0), b) for m, b in zip(AF, ARM)]; ps = up + dn
    put(lathe([(0.0225, 0.0), (0.0225, 0.0022), (0.0180, 0.0030), (0.0180, 0.0042)], 28), 'motor foot', DARK, places=ps, dens=1.0)
    bell = lathe([(0.0212, 0.0034), (0.0246, 0.0034), (0.0254, 0.0042), (0.0254, 0.0162), (0.0249, 0.0166), (0.0249, 0.0174), (0.0254, 0.0178), (0.0254, 0.0196), (0.0247, 0.0204), (0.0215, 0.0204), (0.0208, 0.0196), (0.0208, 0.0170)], 32)
    put(bell, 'motor bell', ANOD, places=ps, dens=1.2)
    # the top of the bell: eight ribs down over the windings
    rib = []
    for i in range(8):
        a = TAU * i / 8; q = loft([[(0.0068, 0.0252, -0.0022), (0.0068, 0.0252, 0.0022), (0.0068, 0.0226, 0.0022), (0.0068, 0.0226, -0.0022)],
            [(0.0175, 0.0246, -0.0017), (0.0175, 0.0246, 0.0017), (0.0175, 0.0226, 0.0017), (0.0175, 0.0226, -0.0017)],
            [(0.0238, 0.0210, -0.0024), (0.0238, 0.0210, 0.0024), (0.0232, 0.0190, 0.0024), (0.0232, 0.0190, -0.0024)]]); rib.append(move(q, RY(math.degrees(a))))
    put(join(rib, 'ribs'), 'motor ribs', ANOD, places=ps, dens=1.0, lod=1)
    put(lathe([(0.0092, 0.0180), (0.0092, 0.0250), (0.0082, 0.0258), (0.0, 0.0258)], 20), 'motor hub', ANOD, places=ps, dens=0.9)
    coil = []
    for i in range(12): coil.append(box(0.0092, 0.0062, 0.0042, 0.0, 1, RY(30 * i + 15) @ T(0.0150, 0.0176, 0)))
    put(join(coil, 'coils'), 'motor coils', COPPER, places=ps, dens=0.8, lod=1)
    put(lathe([(0.0206, 0.0140), (0.0, 0.0140)], 20), 'motor deep', RUBBER, places=ps, dens=0.3, lod=1)
    # what holds the blades: a plate under them, two posts, a plate over them (they turn with the prop)
    pu = []
    for i, m in enumerate(AF):
        for k in (0, 1): pu.append((prop_frame(i, k), PROP[i][k]))
    put(slab(fillet([(-0.017, -0.0058), (0.017, -0.0058), (0.017, 0.0058), (-0.017, 0.0058)], 0.0056, 3), 0.0026, 0.0006, seg=1, xf=T(0, -0.0046, 0) @ RX(90)), 'prop plate low', ANOD, places=pu, dens=1.0, lod=1)
    put(slab(fillet([(-0.0185, -0.0068), (0.0185, -0.0068), (0.0185, 0.0068), (-0.0185, 0.0068)], 0.0066, 4), 0.0026, 0.0008, seg=1, xf=T(0, 0.0046, 0) @ RX(90)), 'prop plate', ANOD, places=pu, dens=1.3)
    put(join([lathe([(0.0030, -0.0036), (0.0030, 0.0036)], 8, xf=T(x, 0, 0)) for x in (-0.0118, 0.0118)] + [lathe([(0.0040, -0.0085), (0.0040, 0.0036)], 12)], 'posts'), 'prop posts', ANOD, places=pu, dens=0.6, lod=0)
    for m, b in pu:
        for x in (-0.0118, 0.0118): bolt(m @ V(x, 0.0059, 0), m.to_3x3() @ V(0, 1, 0), 0.0030, b)
        bolt(m @ V(0, 0.0059, 0), m.to_3x3() @ V(0, 1, 0), 0.0022, b)

PROP_Y = 0.019 + 0.0258 + 0.0060            # the blades' plane over (and under) the arm's middle
# how each stands when it is still (the upper ones as in the picture from above)
REST = ((39.5, 43.0), (-39.5, -36.0), (-39.5, -44.0), (39.5, 37.0))
SPIN = ((1, -1), (-1, 1), (-1, 1), (1, -1))   # which way each turns (1 as seen from above against the clock)
def prop_frame(i, k):
    sx, sz = ((1, 1), (-1, 1), (1, -1), (-1, -1))[i]; o = (sx * MX, PROP_Y if k == 0 else -PROP_Y, sz * MZ)
    m = T(*o) @ RY(REST[i][k]) 
    return m @ (RX(180) if k else Matrix.Identity(4))
R_TIP = 0.2145
def blade_sections(n=17, m=13):
    r0 = 0.0125; out = []
    kt = [0.0, 0.05, 0.12, 0.2, 0.3, 0.42, 0.6, 0.8, 0.96, 1.0]; ch = [0.0100, 0.0114, 0.0192, 0.0300, 0.0362, 0.0356, 0.0306, 0.0244, 0.0193, 0.0178]
    pt = [4.0, 8.0, 19.0, 26.0, 24.5, 20.5, 15.5, 11.5, 9.0, 8.5]; th = [0.0046, 0.0044, 0.0042, 0.0040, 0.0036, 0.0030, 0.0023, 0.0017, 0.0013, 0.0010]
    lead = [0.0050, 0.0056, 0.0098, 0.0142, 0.0156, 0.0148, 0.0126, 0.0098, 0.0066, 0.0050]; lift = [0.0, 0.0, 0.0004, 0.0012, 0.0022, 0.0030, 0.0042, 0.0056, 0.0068, 0.0070]
    ts = [0.0, 0.05, 0.09, 0.13, 0.17, 0.21, 0.26, 0.31, 0.37, 0.45, 0.54, 0.63, 0.72, 0.81, 0.9, 0.96, 1.0]; cv = {}
    for t in ts:
        f = lambda a: float(cv.setdefault(id(a), PchipInterpolator(kt, a))(t)); c, p, h, le, up = f(ch), math.radians(f(pt)), f(th), f(lead), f(lift); r = r0 + t * (R_TIP - r0); ring = []
        for i in range(m - 1):   # round the section: over the top from the leading edge to the trailing, back beneath
            u = i / (m - 1) * 2.0; s = u if u <= 1.0 else 2.0 - u; s = 0.5 - 0.5 * math.cos(math.pi * s)
            y = h * 2.6 * (0.2969 * math.sqrt(s) - 0.126 * s - 0.3516 * s * s + 0.2843 * s ** 3 - 0.1015 * s ** 4); cam = 0.045 * c * 4.0 * s * (1.0 - s)
            yy = cam + (y if u <= 1.0 else -y); z = -le + s * c   # (the leading edge at -z: a blade along +x that turns against the clock)
            ring.append((r, up + yy * math.cos(p) - z * math.sin(p), z * math.cos(p) + yy * math.sin(p)))
        out.append(ring)
    e = out[-1]; mid = [sum(q[k] for q in e) / len(e) for k in range(3)]; out.append([(R_TIP + 0.0009, mid[1] + (q[1] - mid[1]) * 0.55, mid[2] + (q[2] - mid[2]) * 0.86) for q in e])   # (its cut end, the corners off)
    return out
def props():
    a = blade_sections(); one = loft(a, 'blade', sharp=70); two = loft(a, 'blade2', sharp=70); move(two, RY(180)); b = join([one, two], 'blades')
    pl = []
    for i in range(4):
        for k in (0, 1):
            s = SPIN[i][k] * (1 if k == 0 else -1); pl.append((prop_frame(i, k) @ (S(1, 1, 1) if s > 0 else S(1, 1, -1)), PROP[i][k]))
    # (below, the blades still have to push the air down: turned over with their hub, then their own way up)
    pl = [(m @ (S(1, -1, 1) if k == 1 else S(1, 1, 1)), bn) for (m, bn), k in zip(pl, (0, 1) * 4)]
    pl = [(prop_blade(i, k), PROP[i][k]) for i in range(4) for k in (0, 1)]
    put(b, 'prop blades', BLADE, places=pl, dens=1.0)
def prop_blade(i, k):
    sx, sz = ((1, 1), (-1, 1), (1, -1), (-1, -1))[i]
    return T(sx * MX, PROP_Y if k == 0 else -PROP_Y, sz * MZ) @ RY(REST[i][k]) @ (S(1, 1, 1) if SPIN[i][k] > 0 else S(1, 1, -1))

# ================================================================ the frame ================================================================
def plate_outline(front=0.220, back=-0.223):
    r = [(0.072, front), (0.072, 0.121), (0.104, 0.1205), (0.127, 0.0868), (0.0865, 0.0515), (0.0855, -0.0515), (0.127, -0.0868), (0.104, -0.1205), (0.0665, -0.128), (0.0640, -0.2065), (0.0555, back)]
    l = [(-x, z) for x, z in reversed(r)]; pts = r + l; rad = [0.008, 0.014, 0.003, 0.003, 0.022, 0.022, 0.003, 0.003, 0.014, 0.008, 0.010]
    return fillet(pts, rad + list(reversed(rad)), 4)
FLAT = frame((0, 0, 0), (1, 0, 0), (0, 0, 1), (0, -1, 0))   # an outline in (x, z) laid flat: its depth along y
def frame_parts():
    po = plate_outline(); win = fillet([(0.054, 0.092), (0.054, 0.012), (-0.054, 0.012), (-0.054, 0.092)], 0.008, 3)
    put(slab(po, 0.0042, 0.0009, seg=2, xf=T(0, PLATE, 0) @ FLAT), 'plate top', DARK, dens=1.0)
    put(slab(po, 0.0042, 0.0009, seg=2, xf=T(0, -PLATE, 0) @ FLAT), 'plate low', DARK, dens=1.0)
    # the carbon deck on the top plate, seen between the pod and the battery
    put(slab(fillet([(0.058, 0.108), (0.058, -0.012), (0.053, -0.120), (0.053, -0.216), (-0.053, -0.216), (-0.053, -0.120), (-0.058, -0.012), (-0.058, 0.108)], 0.006, 3), 0.0016, 0.0004, seg=1, xf=T(0, PLATE + 0.0029, 0) @ FLAT), 'deck', CARBON, dens=0.8)
    # what fills it between the plates
    put(box(0.118, 0.0385, 0.300, 0.003, 1, T(0, 0, -0.012)), 'core', CASE, dens=0.35)
    put(box(0.100, 0.0385, 0.052, 0.003, 1, T(0, 0, -0.184)), 'core back', CASE, dens=0.35)
    # the side panels with the electronics
    for s, b in ((1, 'left'), (-1, 'right')):
        m = T(s * 0.0825, 0, 0.014) @ RY(90 * s)
        p = slab(rrect(0.084, 0.0382, 0.002, 2), 0.0055, 0.0008, xf=m); put(p, 'panel ' + b, DARK, dens=1.35)
        if s > 0:
            k = m @ T(-0.0245, 0.004, 0.004); put(box(0.0205, 0.0205, 0.0060, 0.0016, 2, k), 'knob box', RUBBER, dens=1.2)
            put(lathe([(0.0068, 0.0), (0.0068, 0.0042), (0.0060, 0.0050), (0, 0.0050)], 22, xf=k @ T(0, 0, 0.0028) @ RX(90)), 'knob', BRASS, dens=1.8, lod=1)
            q = m @ T(0.0125, -0.0112, 0.0030); put(box(0.0265, 0.0105, 0.0024, 0.0010, 1, q), 'port rim', STEEL, dens=1.2, lod=1)
            put(join([box(0.0108, 0.0074, 0.0014, 0.0005, 1, q @ T(x, 0, 0.0010)) for x in (-0.0060, 0.0060)], 'ports'), 'ports', RUBBER, dens=1.4, lod=1)
        else:
            q = m @ T(0.010, 0.0, 0.0030); put(box(0.034, 0.022, 0.0040, 0.0014, 1, q), 'side cover', DARK, dens=1.2, lod=1)
            put(lathe([(0.0052, 0.0), (0.0052, 0.0060), (0.0044, 0.0066), (0, 0.0066)], 16, xf=m @ T(-0.0260, 0.0, 0.0022) @ RX(90)), 'side plug', BRONZE, dens=1.2, lod=1)
        for y in (-0.0125, 0.0, 0.0125): bolt(m @ V(0.0375 * s, y, 0.00275), (s, 0, 0), 0.0024)
        # between the panel and the back arm: a red and gold plug in the dark
        put(lathe([(0.0032, 0), (0.0032, 0.010), (0.0022, 0.012), (0.0022, 0.022)], 12, xf=T(s * 0.0745, 0.001, -0.036) @ RX(-90)), 'plug ' + b, BRASS, dens=0.9, lod=0)
        put(lathe([(0.0044, 0), (0.0044, 0.010), (0, 0.010)], 12, xf=T(s * 0.0745, 0.001, -0.058) @ RX(-90)), 'plug red ' + b, RED, dens=0.9, lod=0)
    # the back's cover
    put(slab(rrect(0.0900, 0.0382, 0.0025, 2), 0.0032, 0.0008, xf=T(0, 0, -0.2115)), 'back cover', DARK, dens=1.25)
    for x in (-0.0385, 0.0385):
        for y in (-0.0135, 0.0135): bolt((x, y, -0.2131), (0, 0, -1), 0.0027)
    # the front's: a wing of bare grey metal, two bolts leaning in it
    s = 0.0002324; w = [(840, 110), (877, 178), (852, 235), (785, 236), (770, 258), (660, 258), (655, 232), (560, 232), (555, 258), (450, 258), (435, 236), (373, 235), (348, 178), (385, 110)]
    wing = [((612.5 - x) * s, 0.0179 - (y - 110) * s) for x, y in w]; put(slab(fillet(wing, [0.0018] * len(wing), 2), 0.0052, 0.0009, xf=T(0, 0, 0.2215)), 'wing', BRONZE, dens=1.5)
    for x in (-0.0247, 0.0247): bolt((x, 0.0115, 0.2241), (0, 0, 1), 0.0027)
    for x in (-0.0272, 0.0272): bolt((x, -0.0068, 0.2241), (0, 0, 1), 0.0027)
    for sx in (-1, 1): bolt((sx * 0.0560, 0.0015, 0.2241), (0, 0, 1), 0.0019)
    lean = [(aim((sx * 0.0400, 0.0090, 0.2150), (sx * 0.30, -0.26, 1.0)), FRAME) for sx in (-1, 1)]
    put(lathe([(0.0070, 0.0), (0.0070, 0.0150), (0.0078, 0.0156), (0.0078, 0.0198), (0.0070, 0.0210), (0, 0.0210)], 22), 'lean bolt', STEEL, places=lean, dens=1.5)
    put(box(0.128, 0.0385, 0.006, 0.001, 1, T(0, 0, 0.2160)), 'front wall', DARK, dens=0.6)
    # under it: the steps and the two gussets down to the gimbal's neck
    put(box(0.0450, 0.0085, 0.0100, 0.0012, 2, T(0, -0.0225, 0.2170)), 'step', BRONZE, dens=1.0, lod=1)
    put(box(0.0245, 0.0062, 0.0080, 0.0012, 2, T(0, -0.0290, 0.2165)), 'step low', BRONZE, dens=1.0, lod=1)
    g = fillet([(0.0385, -0.0236), (0.0780, -0.0236), (0.0780, -0.0262), (0.0470, -0.0440), (0.0395, -0.0440)], [0.001, 0.001, 0.001, 0.003, 0.001], 2)
    gus = slab(g, 0.040, 0.0008, seg=1, xf=T(0, 0, 0.190)); put(gus, 'gusset', DARK, places=[(Matrix.Identity(4), FRAME), (S(-1, 1, 1), FRAME)], dens=0.9)
    # the arms' roots held by the corners of the plates
    for i, m in enumerate(AF):
        for sy in (-1, 1):
            for a, z in ((-0.2850, 0.0115), (-0.2850, -0.0115), (-0.3085, 0.0085), (-0.3085, -0.0085)):
                bolt(m @ V(a, sy * (PLATE + 0.0021), z), (0, sy, 0), 0.0027)
    for sx in (-1, 1):
        for z in (0.2085, 0.1290): bolt((sx * 0.0655, -PLATE - 0.0021, z), (0, -1, 0), 0.0027)
        for z in (-0.140, -0.205): bolt((sx * 0.0565, -PLATE - 0.0021, z), (0, -1, 0), 0.0027)
        for z in (0.030, -0.030): bolt((sx * 0.078, -PLATE - 0.0021, z), (0, -1, 0), 0.0023); bolt((sx * 0.078, PLATE + 0.0021, z), (0, 1, 0), 0.0023)
    # beneath: a length of old pipe, two bands round it, a black regulator behind with its big plug
    put(lathe([(0.0, 0.0), (0.0115, 0.0), (0.0130, 0.0014), (0.0130, 0.2180), (0.0, 0.2180)], 26, xf=T(0, -0.0372, 0.1010) @ RX(-90)), 'pipe', STEEL, dens=1.0)
    put(join([slab(circle(0.0148, 16), 0.0085, 0.0008, holes=[circle(0.0126, 16)], seg=1, xf=T(0, -0.0372, z)) for z in (0.078, -0.010, -0.062)], 'bands'), 'pipe bands', DARK, dens=1.0, lod=1)
    kn = [(-0.0300, -0.0236), (-0.0300, -0.0300), (-0.0200, -0.0400), (-0.0330, -0.0560), (-0.0330, -0.0700), (-0.0260, -0.0740), (0.0260, -0.0740), (0.0330, -0.0700), (0.0330, -0.0560), (0.0200, -0.0400), (0.0300, -0.0300), (0.0300, -0.0236)]
    for nm, z in (('front', 0.0312), ('back', -0.1118)):
        put(slab(fillet(kn, [0.001, 0.003, 0.004, 0.005, 0.004, 0.003, 0.003, 0.004, 0.005, 0.004, 0.003, 0.001], 3), 0.0200, 0.0012, holes=[circle(0.0132, 22, 0.0, -0.0372), circle(0.0055, 12, 0.0, -0.0610)], seg=1, xf=T(0, 0, z)), 'knee ' + nm, DARK, dens=0.95)
        for x in (-0.0225, 0.0225):
            for sz in (-1, 1): bolt((x, -0.0640, z + sz * 0.0100), (0, 0, sz), 0.0026)
    put(join([slab(fillet([(0.030, 0.0), (0.045, 0.013), (0.045, 0.047), (0.030, 0.060), (-0.030, 0.060), (-0.045, 0.047), (-0.045, 0.013), (-0.030, 0.0)], 0.003, 2), 0.0030, 0.0006, seg=1, xf=T(0, -0.0248, z) @ FLAT) for z in (-0.0850,)], 'pan'), 'pan', ANOD, dens=0.9)
    put(box(0.0420, 0.0140, 0.0300, 0.0018, 1, T(0.0440, -0.0305, -0.0420)), 'little box left', CASE, dens=1.0, lod=1)
    put(box(0.0300, 0.0110, 0.0440, 0.0018, 1, T(-0.0480, -0.0290, -0.0450)), 'little box right', CASE, dens=1.0, lod=1)
    put(join([box(0.0036, 0.0030, 0.0040, 0.0006, 1, T(0.0300 + 0.0056 * i, -0.0385, -0.0350)) for i in range(5)], 'keys'), 'keys', BOARD, dens=1.0, lod=0)
    reg = slab(fillet([(-0.0515, -0.0236), (0.0515, -0.0236), (0.0515, -0.0585), (0.0440, -0.0660), (-0.0440, -0.0660), (-0.0515, -0.0585)], [0.002, 0.002, 0.004, 0.004, 0.004, 0.004], 3), 0.0780, 0.0022, seg=2, xf=T(0, 0, -0.1620)); put(reg, 'regulator', CASE, dens=1.0)
    put(box(0.0215, 0.0220, 0.0050, 0.0022, 2, T(0.0335, -0.0430, -0.2030)), 'plug plate', LIGHT, dens=1.2, lod=1)
    put(lathe([(0.0082, 0), (0.0082, 0.0060), (0.0068, 0.0072), (0.0068, 0.0120), (0.0, 0.0120)], 18, xf=T(0.0335, -0.0430, -0.2050) @ RX(-90)), 'big plug', LIGHT, dens=1.0, lod=1)

def escs():
    """the two speed controllers on their bronze trays, behind on either side"""
    for s, b, n in ((1, ESC_L, 'left'), (-1, ESC_R, 'right')):
        o = T(s * 0.0930, -0.0540, -0.1600); pl = lambda q: [(q, b)]
        tray = slab(fillet([(-0.0300, 0.0045), (0.0300, 0.0045), (0.0300, -0.0040), (0.0230, -0.0125), (-0.0160, -0.0125), (-0.0230, -0.0060), (-0.0300, -0.0060)], 0.0012, 2), 0.0700, 0.0010, seg=1, xf=S(s, 1, 1))
        put(tray, 'tray ' + n, BRONZE, places=pl(o), dens=1.0)
        put(box(0.0540, 0.0062, 0.0640, 0.0010, 1, T(0, 0.0075, 0)), 'board ' + n, BOARD, places=pl(o), dens=1.3)
        tb = [box(0.0230, 0.0090, 0.0560, 0.0012, 1, T(-s * 0.0130, 0.0150, 0))]
        put(join(tb, 'tb'), 'terminals ' + n, CASE, places=pl(o), dens=1.2)
        put(join([box(0.0085, 0.0100, 0.0052, 0.0009, 1, T(s * 0.0145, 0.0148, -0.0240 + 0.0080 * i)) for i in range(7)], 'plugs'), 'sockets ' + n, BOARD, places=pl(o), dens=1.2, lod=0)
        put(join([box(0.0008, 0.0066, 0.0036, 0.0, 1, T(s * 0.0272, 0.0115, -0.0250 + 0.0072 * i)) for i in range(8)], 'slots'), 'slots ' + n, COPPER, places=pl(o), dens=0.8, lod=0)
        for z in (-0.029, 0.029): bolt(o @ V(s * 0.0255, 0.0045, z), (0, 1, 0), 0.0024, b)
        for z in (-0.020, 0.020): bolt(o @ V(s * 0.0265, -0.0085, z), (s, -0.8, 0), 0.0026, b)

# ================================================================ the pod ================================================================
PODF = frame((0, POD_Y, NOSE_Z), (1, 0, 0), (0, 0, -1), (0, 1, 0))   # its turned pieces: heights run back from the nose, angle 0 its top
def pod():
    P = [(POD, )]; pr = [(0.0288, 0.0006), (0.0300, -0.0008), (0.0312, -0.0002), (0.0324, 0.0014), (0.0338, 0.0044), (0.0357, 0.0095), (0.0382, 0.0170), (0.0405, 0.0245), (0.0425, 0.0325), (0.0443, 0.0410), (0.0459, 0.0500), (0.0472, 0.0590), (0.0479, 0.0700), (0.0481, 0.0930),
        (0.0478, 0.1240), (0.0470, 0.1262), (0.0467, 0.1450), (0.0463, 0.1458), (0.0450, 0.1464), (0.0446, 0.1480), (0.0440, 0.1880), (0.0436, 0.2490), (0.0430, 0.2520), (0.0416, 0.2546), (0.0396, 0.2552), (0.0388, 0.2544), (0.0384, 0.2526), (0.0, 0.2526)]
    put(lathe(pr, 64, xf=PODF, sharp=30), 'pod', OLIVE, POD, dens=1.35)
    # the camera in its nose
    put(lathe([(0.0289, 0.0002), (0.0284, 0.0000), (0.0262, 0.0010), (0.0256, 0.0024), (0.0250, 0.0024), (0.0244, 0.0034), (0.0216, 0.0072), (0.0212, 0.0086), (0.0203, 0.0086), (0.0199, 0.0110)], 48, xf=PODF), 'lens barrel', ANOD, POD, dens=1.8)
    put(lathe([(0.0201, 0.0106), (0.0186, 0.0088), (0.0162, 0.0068), (0.0128, 0.0050), (0.0086, 0.0038), (0.0044, 0.0032), (0.0, 0.0030)], 36, xf=PODF), 'lens', GLASS, POD, dens=2.2)
    # behind: its plate's boss, two plugs
    put(lathe([(0.0172, 0.2520), (0.0172, 0.2590), (0.0162, 0.2602), (0.0120, 0.2602), (0.0112, 0.2594), (0.0112, 0.2580), (0.0, 0.2580)], 30, xf=PODF), 'pod boss', RUBBER, POD, dens=1.1)
    for x in (-0.0235, 0.0235):
        put(lathe([(0.0062, 0), (0.0062, 0.0030), (0.0050, 0.0036), (0.0050, 0.0080), (0.0036, 0.0090), (0.0036, 0.0130)], 14, xf=T(x, POD_Y - 0.0165, NOSE_Z - 0.2524) @ RX(-90)), 'pod plug %+d' % (1 if x > 0 else -1), BRONZE, POD, dens=1.1, lod=1)
    for a in (28, -28, 72, -72, 150, -150): r = 0.0335; q = math.radians(a); bolt((r * math.sin(q), POD_Y + r * math.cos(q), NOSE_Z - 0.2526), (0, 0, -1), 0.0025, POD)
    # the four fins, a flange and four screws at each foot
    fin = [(0.2012, 0.0430), (0.2532, 0.0430), (0.2532, 0.0905), (0.2185, 0.0905)]
    f = slab(fillet(fin, [0.001, 0.001, 0.0016, 0.0025], 2), 0.0028, 0.0008, seg=1); fl = box(0.0530, 0.0016, 0.0100, 0.0005, 1, T(0.2275, 0.0446, 0))
    pls = []
    for a in (45, 135, 225, 315):
        q = math.radians(a); d = Vector((math.sin(q), math.cos(q), 0)); bk = Vector((0, 0, -1)); pls.append((frame((0, POD_Y, NOSE_Z), bk, d, bk.cross(d)), POD))
        for h in (0.2070, 0.2200, 0.2330, 0.2465): bolt(pls[-1][0] @ V(h, 0.0453, 0.0033), d, 0.0014, POD)
    put(f, 'fin', DARK, places=pls, dens=1.1); put(fl, 'fin foot', DARK, places=pls, dens=1.0, lod=1)
    # the collar: two rings bolted round it, spreading to a foot below, dark holes down its sides
    a0 = math.radians(-12); n = 24; R = 0.0650; right = []
    for i in range(n + 1): a = math.pi / 2 + (a0 - math.pi / 2) * i / n; right.append((R * math.cos(a), R * math.sin(a)))
    right += [(0.0660, -0.0210), (0.0660, -0.0400), (0.0470, -0.0615), (0.0470, -0.0665), (0.0610, -0.0745), (0.0610, -0.0790)]; ol = right + [(-x, y) for x, y in reversed(right[1:] if abs(right[0][0]) < 1e-6 else right)]
    def kidney(s): o = [(q * math.cos(math.radians(a)), q * math.sin(math.radians(a))) for a, q in zip(np.linspace(-12, -56, 10), (0.0565, 0.0582, 0.0600, 0.0620, 0.0636, 0.0640, 0.0632, 0.0615, 0.0592, 0.0566))] + [(0.0504 * math.cos(math.radians(a)), 0.0504 * math.sin(math.radians(a))) for a in np.linspace(-56, -12, 10)]; return [(s * x, y) for x, y in o]
    arch = fillet([(-0.0250, -0.0735), (0.0250, -0.0735), (0.0190, -0.0600), (0.0, -0.0570), (-0.0190, -0.0600)], [0.003, 0.003, 0.004, 0.02, 0.004], 3)
    for nm, z, th in (('front', 0.0995, 0.0160), ('back', 0.1180, 0.0160)):
        c = slab(ol, th, 0.0016, holes=[circle(0.0474, 48), kidney(1), kidney(-1), arch], seg=2, hole_bevel=0.0010, xf=T(0, POD_Y, NOSE_Z - z)); put(c, 'collar ' + nm, BLUE, POD, dens=1.1)
    for a in (-66, 246, 38, 142): q = math.radians(a); r = 0.0600 if a in (38, 142) else 0.0640; bolt((r * math.cos(q), POD_Y + r * math.sin(q) , NOSE_Z - 0.0915), (0, 0, 1), 0.0024, POD)
    for sx in (-1, 1):
        for z in (0.0995, 0.1180): d = Vector((sx * 0.55, 0.84, 0)); bolt(Vector((0, POD_Y, NOSE_Z - z)) + d * R, d, 0.0026, POD)
    put(box(0.1300, 0.0080, 0.0540, 0.0014, 2, T(0, 0.0284, NOSE_Z - 0.1087)), 'collar foot', BLUE, POD, dens=1.0)
    for sx in (-1, 1):
        for z in (-0.021, 0.021): bolt((sx * 0.0585, 0.0324, NOSE_Z - 0.1087 + z), (0, 1, 0), 0.0030, POD)
    lever = slab(fillet([(-0.0065, 0.0), (0.0065, 0.0), (0.0075, 0.0400), (0.0, 0.0480), (-0.0075, 0.0400)], [0.002, 0.002, 0.004, 0.004, 0.004], 3), 0.0085, 0.0012, xf=T(-0.0708, 0.0640, NOSE_Z - 0.1187) @ RY(90)); put(lever, 'lever', BLUE, POD, dens=1.0, lod=1)
    bolt((-0.0751, 0.1030, NOSE_Z - 0.1187), (-1, 0, 0), 0.0040, POD)

# ================================================================ the battery ================================================================
BZ = -0.0760; BL = 0.1780; BY = 0.0252
def battery():
    fl = lambda y: T(0, y, BZ) @ FLAT
    put(slab(rrect(0.1100, BL - 0.003, 0.0100, 4), 0.0300, 0.0024, xf=fl(BY + 0.0150)), 'battery low', CASE, BATT, dens=1.0)
    put(slab(rrect(0.1140, BL, 0.0115, 4), 0.0290, 0.0045, seg=3, xf=fl(BY + 0.0445)), 'battery lid', CASE, BATT, dens=1.1)
    put(slab(rrect(0.0800, 0.1460, 0.0030, 2), 0.0024, 0.0006, seg=1, xf=T(0, BY + 0.0600, BZ - 0.004) @ FLAT), 'battery top', CARBON, BATT, dens=1.0)
    for sx in (-1, 1):
        for z in (-0.068, 0.068): bolt((sx * 0.0360, BY + 0.0612, BZ - 0.004 + z), (0, 1, 0), 0.0021, BATT)
    put(slab(rrect(0.0760, 0.0960, 0.0060, 3), 0.0060, 0.0012, xf=T(0, BY + 0.0640, BZ + 0.006) @ FLAT), 'puck foot', RUBBER, BATT, dens=0.9)
    cap = slab(fillet([(-0.0350, 0.0), (0.0350, 0.0), (0.0350, 0.0105), (0.0275, 0.0170), (-0.0275, 0.0170), (-0.0350, 0.0105)], [0.001, 0.001, 0.004, 0.006, 0.006, 0.004], 3), 0.0880, 0.0040, seg=3, xf=T(0, BY + 0.0668, BZ + 0.006)); put(cap, 'puck', LIGHT, BATT, dens=1.2)
    # two straps right round it, a ring of wire each side to pull them through
    for i, z in enumerate((-0.0185, -0.1110)):
        x0 = 0.0572; y0 = BY - 0.0006; y1 = BY + 0.0594; inn = rrect(2 * x0, y1 - y0, 0.0060, 3, 0, (y0 + y1) / 2); outn = rrect(2 * x0 + 0.0038, y1 - y0 + 0.0030, 0.0074, 3, 0, (y0 + y1) / 2)
        put(slab(outn, 0.0225, 0.0005, holes=[inn], seg=1, xf=T(0, 0, z)), 'strap %d' % i, WEB, BATT, dens=0.9)
        for sx in (-1, 1):
            put(box(0.0014, 0.0190, 0.0215, 0.0005, 1, T(sx * 0.0598, BY + 0.0120, z)), 'strap end %d%+d' % (i, sx), WEB, BATT, dens=0.9, lod=1)
            path = [Vector((sx * 0.0606, BY + 0.0272 + p[1], z + p[0])) for p in rrect(0.0290, 0.0175, 0.0045, 4)]
            put(sweep(path, circle(0.0012, 6), closed=True, up=(1, 0, 0), sharp=80), 'ring %d%+d' % (i, sx), STEEL, BATT, dens=0.7, lod=1)
    for x, r in ((0.0270, 0.0078), (-0.0270, 0.0064)):   # the glands of the wires behind
        put(lathe([(r, 0), (r, 0.0042), (r * 0.86, 0.0052), (r * 0.72, 0.0056), (r * 0.72, 0.0100), (r * 0.52, 0.0125), (r * 0.45, 0.0125)], 6 if x > 0 else 16, xf=T(x, BY + 0.0170, BZ - BL / 2 + 0.0004) @ RX(-90)), 'gland %+d' % (1 if x > 0 else -1), RUBBER, BATT, dens=1.0, lod=1)
    put(lathe([(0.0056, 0), (0.0056, 0.0034), (0.0044, 0.0040), (0.0044, 0.0090), (0.0050, 0.0094), (0.0050, 0.0120), (0, 0.0120)], 14, xf=T(0.0400, BY + 0.0230, BZ + BL / 2 - 0.0006) @ RX(90)), 'battery plug', BRASS, BATT, dens=1.0, lod=1)

# ================================================================ the gimbal ================================================================
def gimbal():
    c = lambda y: T(0, y, BALL_AT[2])
    # the neck: a ribbed motor, two rings with four rubber dampers between them
    rib = [(0.0, -0.0236), (0.0410, -0.0236), (0.0418, -0.0245), (0.0418, -0.0285), (0.0400, -0.0292), (0.0400, -0.0322), (0.0418, -0.0329), (0.0418, -0.0369), (0.0400, -0.0376), (0.0400, -0.0406), (0.0412, -0.0412), (0.0412, -0.0480), (0.0, -0.0480)]
    put(lathe(rib, 40, xf=c(0)), 'neck', RUBBER, dens=0.9)
    def ring(R, lobes=4, rl=0.0095, at=0.0510):
        pts = []
        for i in range(96):
            a = TAU * i / 96; r = R
            for k in range(lobes): b = TAU * (k + 0.5) / lobes; d = math.cos(a - b); s = math.sin(a - b); q = at * d; e = rl * rl - (at * s) ** 2; r = max(r, q + math.sqrt(e)) if d > 0 and e > 0 else r
            pts.append((r * math.cos(a), r * math.sin(a)))
        return pts
    put(slab(ring(0.0465), 0.0032, 0.0007, seg=1, xf=c(-0.0510) @ FLAT), 'ring top', DARK, dens=1.0)
    put(lathe([(0.0440, -0.0484), (0.0446, -0.0478), (0.0446, -0.0470), (0.0412, -0.0466)], 40, xf=c(0)), 'ring line', BRONZE, dens=0.9, lod=1)
    put(lathe([(0.0405, -0.0524), (0.0405, -0.0580), (0.0392, -0.0586), (0.0392, -0.0630), (0.0405, -0.0636), (0.0405, -0.0690)], 40, xf=c(0)), 'neck low', ANOD, dens=0.9)
    put(slab(ring(0.0480), 0.0036, 0.0008, seg=1, xf=c(-0.0702) @ FLAT), 'ring low', DARK, dens=1.0)
    dmp = []
    for k in range(4):
        a = TAU * (k + 0.5) / 4; p = (0.0510 * math.cos(a), 0, BALL_AT[2] + 0.0510 * math.sin(a)); dmp.append((T(*p), FRAME))
        bolt((p[0], -0.0720, p[2]), (0, -1, 0), 0.0034); bolt((p[0], -0.0494, p[2]), (0, 1, 0), 0.0030)
    put(lathe([(0.0050, -0.0524), (0.0072, -0.0534), (0.0082, -0.0570), (0.0082, -0.0640), (0.0072, -0.0674), (0.0050, -0.0686)], 16), 'damper', RUBBER, places=dmp, dens=0.8, lod=1)
    posts = [(T(sx * 0.0360, 0, BALL_AT[2] - 0.0390), FRAME) for sx in (-1, 1)]; put(lathe([(0.0042, -0.0236), (0.0042, -0.0484)], 12), 'neck post', STEEL, places=posts, dens=0.7, lod=1)
    # the yoke: an arch over the ball, its arms rounded off below (it turns about the upright through the ball)
    by = BALL_AT[1]; hw = 0.0650; top = -0.0745; iw = 0.0521
    outer = [(-hw, by - 0.040), (-hw, top - 0.0085), (-hw + 0.0085, top), (hw - 0.0085, top), (hw, top - 0.0085), (hw, by - 0.040)]
    inner = [(-iw, by - 0.060), (-iw, by + 0.0300), (-iw + 0.0225, by + 0.0528), (iw - 0.0225, by + 0.0528), (iw, by + 0.0300), (iw, by - 0.060)]
    a = slab(outer, 0.0610, 0.0, xf=T(0, 0, BALL_AT[2]), name='yoke'); b = slab(inner, 0.10, 0.0, xf=T(0, 0, BALL_AT[2]))
    cut(a, b)
    sd = [(0.0305 * math.cos(math.radians(q)), 0.0305 * math.sin(math.radians(q))) for q in range(180, 361, 10)]; side = [(0.0305, 0.08)] + [(-0.0305, 0.08)] + sd
    s = slab([(x, y) for x, y in side], 0.20, 0.0, xf=frame((0, by - 0.008, BALL_AT[2]), (0, 0, -1), (0, 1, 0), (1, 0, 0))); cut(a, s, 'INTERSECT')
    put(rim(a, 0.0016, 2, 30), 'yoke', BLUE, YOKE, dens=1.35)
    put(lathe([(0.0300, -0.0716), (0.0300, -0.0748)], 24, xf=c(0)), 'yoke gap', RUBBER, dens=0.4, lod=1)
    for sx in (-1, 1):   # the screws sunk in its cheeks
        for y, z in ((0.0290, 0.0245), (0.0290, -0.0245), (-0.0170, 0.0245), (-0.0170, -0.0245), (-0.0310, 0.0)): bolt((sx * hw, by + y, BALL_AT[2] + z), (sx, 0, 0), 0.0023, YOKE)
        for y in (0.030, -0.010): bolt((sx * (iw + 0.0065), by + y, BALL_AT[2] + 0.0305), (0, 0, 1), 0.0018, YOKE)
    # the ball (it nods about the line between the yoke's cheeks): turned about that line
    ball = sphere_cube(BALL_R, 14, T(*BALL_AT)); C = Vector(BALL_AT)
    put(join([lathe([(0.0220, 0.0), (0.0220, 0.0030), (0.0, 0.0030)], 20, xf=T(sx * 0.0484, by, BALL_AT[2]) @ RZ(-90 * sx)) for sx in (-1, 1)], 'pivots'), 'pivots', RUBBER, BALL, dens=0.4, lod=0)
    # its windows, let into the ball: a hole, a rim round it, the dark glass further in
    holes = []
    def eye(nm, x, y, r, rh, deep, dens=2.2):
        d = Vector((x, y, math.sqrt(BALL_R ** 2 - x * x - y * y))).normalized(); m = aim(C, d); z = math.sqrt(BALL_R ** 2 - rh * rh)
        holes.append(lathe([(0.0, z - 0.0070), (rh, z - 0.0070), (rh, z + 0.0100), (0.0, z + 0.0100)], 32, xf=m))
        put(lathe([(rh + 0.0003, z - 0.0012), (rh + 0.0003, z + 0.0002), (rh - 0.0002, z + 0.0007), (rh - 0.0008, z + 0.0007), (r + 0.0003, z - 0.0006), (r, z - 0.0012), (r, z - deep)], 32, xf=m), nm + ' rim', LIGHT, BALL, dens=1.5)
        put(lathe([(r + 0.0002, z - deep + 0.0003), (r * 0.78, z - deep + 0.0009), (r * 0.42, z - deep + 0.0013), (0.0, z - deep + 0.0014)], 24, xf=m), nm + ' glass', GLASS, BALL, dens=dens)
    eye('eye left', 0.0290, -0.0245, 0.0100, 0.0124, 0.0042); eye('eye right', -0.0295, -0.0255, 0.0112, 0.0130, 0.0020); eye('eye low', 0.0, -0.0425, 0.0076, 0.0092, 0.0022)
    # and the little one with two lamps, between them
    d = Vector((0.0, -0.0262, math.sqrt(BALL_R ** 2 - 0.0262 ** 2))).normalized(); m = frame(C + d * (BALL_R - 0.0012), (1, 0, 0), d.cross(Vector((1, 0, 0))).normalized(), d); tz = lambda k: fillet([(-0.0118 - k, 0.0044 + k), (0.0118 + k, 0.0044 + k), (0.0092 + k, -0.0044 - k), (-0.0092 - k, -0.0044 - k)], 0.0016, 3)
    holes.append(slab(tz(0.0004), 0.0120, 0.0, xf=m @ T(0, 0, 0.0030)))
    put(slab(tz(0.0008), 0.0030, 0.0007, holes=[tz(-0.0010)], seg=1, xf=m), 'lamps rim', LIGHT, BALL, dens=1.4, lod=1)
    put(slab(tz(-0.0006), 0.0010, 0.0, xf=m @ T(0, 0, -0.0010)), 'lamps floor', RUBBER, BALL, dens=1.4)
    for x in (-0.0046, 0.0046): put(lathe([(0.0028, -0.0008), (0.0028, 0.0006), (0.0022, 0.0009), (0.0018, 0.0002), (0.0, 0.0005)], 14, xf=m @ T(x, 0.0, 0) @ RX(90)), 'lamp %+d' % (1 if x > 0 else -1), GLASS, BALL, dens=2.0, lod=1)
    cut(ball, holes); finish(ball, 30); ball['weighted'] = 0; put(ball, 'ball', LIGHT, BALL, dens=1.55)

def sphere_cube(r, n, xf):
    """a ball of six squares, evenly cut"""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2.0); bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=n - 1, use_grid_fill=True)
    for v in bm.verts:
        c = v.co; q = [math.tan(c[i] * math.pi / 4) for i in range(3)]; v.co = Vector(q).normalized() * r
    bm.transform(xf); return obj(bm, 'ball', sharp=80, weighted=False)

# ================================================================ the skids ================================================================
SX, SY = 0.2120, -0.2000
def skids():
    both = [(Matrix.Identity(4), SKID_L), (S(-1, 1, 1), SKID_R)]
    put(lathe([(0.0062, 0.0), (0.0076, 0.0), (0.0080, 0.0006), (0.0080, 0.4734), (0.0076, 0.4740), (0.0062, 0.4740)], 18, xf=T(SX, SY, 0.2450) @ RX(-90)), 'skid', CARBON, places=both, dens=0.95)
    put(join([lathe([(0.0, h), (0.0064, h), (0.0064, h + 0.0030), (0.0, h + 0.0030)], 14, xf=T(SX, SY, 0.2450) @ RX(-90)) for h in (0.0, 0.4710)], 'ends'), 'skid ends', RUBBER, places=both, dens=0.4, lod=0)
    for nm, zt, zb in (('front', 0.0250, 0.0760), ('back', -0.1150, -0.0880)):
        a = Vector((0.0900, -0.0340, zt)); b = Vector((SX - 0.0035, SY + 0.0060, zb)); d = (b - a).normalized(); fz = Vector((0, 0, 1)); w = (fz - d * d.z).normalized(); t = d.cross(w)
        put(sweep([a + d * 0.010, b - d * 0.004], rrect(0.0215, 0.0092, 0.0014, 2), up=t, caps=False), 'leg ' + nm, CARBON, places=both, dens=0.95)
        # its hanger under the frame, and the shoe round the skid
        h = slab(fillet([(-0.0145, 0.0), (0.0145, 0.0), (0.0145, -0.0225), (0.0085, -0.0225), (0.0085, -0.0110), (-0.0085, -0.0110), (-0.0085, -0.0225), (-0.0145, -0.0225)], 0.0010, 1), 0.0170, 0.0008, seg=1, xf=T(0.0880, -0.0236, zt) @ RY(90)); put(h, 'hanger ' + nm, DARK, places=both, dens=0.9)
        put(sweep([a + d * 0.002, a + d * 0.030], rrect(0.0245, 0.0122, 0.0016, 2), up=t, caps=True), 'hanger sleeve ' + nm, DARK, places=both, dens=0.95)
        put(sweep([b - d * 0.030, b + d * 0.000], rrect(0.0250, 0.0124, 0.0016, 2), up=t, caps=True), 'shoe ' + nm, DARK, places=both, dens=1.0)
        put(slab(rrect(0.0215, 0.0215, 0.0085, 4), 0.0250, 0.0010, holes=[circle(0.0079, 16)], seg=1, xf=T(SX, SY, zb)), 'shoe ring ' + nm, DARK, places=both, dens=0.95)
        for bn, q in ((SKID_L, Matrix.Identity(4)), (SKID_R, S(-1, 1, 1))):
            for k in (0.0085, 0.0215):
                for sd in (1, -1): bolt(q @ (b - d * k + t * (0.0062 * sd)), q.to_3x3() @ (t * sd), 0.0026, bn)
        # the brace inside it, down from by the gimbal
        c = Vector((0.0345, -0.0655, zt + (zb - zt) * 0.12)); e = a + (b - a) * 0.86; e = e + Vector((-0.005, -0.006, 0)); g = (e - c).normalized(); wz = (fz - g * g.z).normalized(); tt = g.cross(wz)
        put(sweep([c, e], rrect(0.0170, 0.0080, 0.0012, 2), up=tt, caps=True), 'brace ' + nm, CARBON, places=both, dens=0.9)
        mid = c + (e - c) * 0.40; put(sweep([mid - g * 0.0055, mid + g * 0.0055], rrect(0.0195, 0.0108, 0.0012, 1), up=tt, caps=True), 'brace band ' + nm, RUBBER, places=both, dens=0.8, lod=1)
        put(sweep([c - g * 0.006, c + g * 0.012], rrect(0.0195, 0.0105, 0.0012, 1), up=tt, caps=True), 'brace foot ' + nm, DARK, places=both, dens=0.8, lod=1)

# ================================================================ the rest: antennas, the grey sensor box, plugs, wires ================================================================
def antennas():
    # the whip on its left: a brass foot, a sleeve, a flat blade of rubber
    o = T(0.0905, PLATE + 0.0021, 0.0520); q = lambda: [(o, WHIP)]
    put(lathe([(0.0060, 0.0), (0.0060, 0.0030), (0.0046, 0.0036), (0.0046, 0.0080), (0.0054, 0.0084), (0.0054, 0.0150), (0.0048, 0.0158), (0.0048, 0.0190)], 12), 'whip foot', BRASS, places=q(), dens=1.0)
    k = [(0.0, 0.0054, 0.0054), (0.026, 0.0056, 0.0056), (0.050, 0.0056, 0.0056), (0.064, 0.0050, 0.0050), (0.080, 0.0038, 0.0062), (0.140, 0.0034, 0.0056), (0.166, 0.0032, 0.0052), (0.1722, 0.0028, 0.0044), (0.1750, 0.0016, 0.0026)]
    sec = [[(rx * math.cos(TAU * i / 14), 0.0190 + y, rz * math.sin(TAU * i / 14)) for i in range(14)] for y, rx, rz in k]; put(loft([list(reversed(s)) for s in sec], 'whip', sharp=70), 'whip', RUBBER, places=q(), dens=0.9)
    # the one hanging behind
    t = T(0.0540, -0.0560, -0.2300); put(lathe([(0.0, 0.010), (0.0060, 0.010), (0.0078, 0.0070), (0.0078, -0.0060), (0.0058, -0.0090), (0.0056, -0.0140), (0.0048, -0.0150), (0.0050, -0.0200), (0.0044, -0.0210), (0.0046, -0.0260), (0.0040, -0.0275), (0.0040, -0.0700), (0.0030, -0.1290), (0.0020, -0.1310), (0.0, -0.1315)], 14, xf=t), 'tail whip', RUBBER, dens=0.8)
    put(lathe([(0.0056, 0), (0.0056, 0.030)], 12, xf=T(0.0540, -0.0545, -0.2020) @ RX(-90)), 'tail elbow', RUBBER, dens=0.7, lod=1)
def sensor_box():
    c = (-0.1010, 0.0, 0.1870)
    put(slab(fillet([(-0.0335, -0.0165), (0.0335, -0.0165), (0.0335, 0.0125), (0.0290, 0.0165), (-0.0150, 0.0165), (-0.0190, 0.0125), (-0.0335, 0.0125)], [0.002, 0.002, 0.002, 0.002, 0.0015, 0.0015, 0.002], 2), 0.0680, 0.0016, seg=2, xf=T(*c)), 'sensor box', LIGHT, BOX, dens=1.3)
    for i, x in enumerate((-0.0215, -0.0010)):
        put(slab(rrect(0.0170, 0.0170, 0.0018, 2), 0.0030, 0.0008, seg=1, xf=T(c[0] + x, c[1] - 0.0030, c[2] + 0.0345)), 'sensor rim %d' % i, RUBBER, BOX, dens=1.3)
        put(lathe([(0.0066, 0.0), (0.0066, 0.0016), (0.0056, 0.0020), (0.0050, 0.0012)], 22, xf=T(c[0] + x, c[1] - 0.0030, c[2] + 0.0356) @ RX(90)), 'sensor ring %d' % i, ANOD, BOX, dens=1.4, lod=1)
        put(lathe([(0.0052, 0.0010), (0.0030, 0.0018), (0.0, 0.0021)], 18, xf=T(c[0] + x, c[1] - 0.0030, c[2] + 0.0356) @ RX(90)), 'sensor glass %d' % i, GLASS, BOX, dens=2.2)
    put(box(0.0100, 0.0050, 0.0140, 0.0010, 1, T(c[0] + 0.0060, c[1] + 0.0180, c[2] - 0.0050)), 'sensor plug', LIGHT, BOX, dens=0.9, lod=1)
    # and on its left the bronze plug with its black tip
    m = aim((0.0700, -0.0010, 0.1440), (0.880, -0.02, 0.475)); put(lathe([(0.0052, 0.0), (0.0052, 0.0050), (0.0066, 0.0056), (0.0082, 0.0066), (0.0082, 0.0400), (0.0072, 0.0412), (0.0062, 0.0416), (0.0062, 0.0445)], 6, xf=m, sharp=25), 'side plug big', BRONZE, dens=1.2)
    put(lathe([(0.0044, 0.0440), (0.0044, 0.0580), (0.0036, 0.0590), (0, 0.0590)], 14, xf=m), 'side plug tip', RUBBER, dens=0.9, lod=1)

def wires():
    W = []; w = lambda pts, r, mat=RUBBER, n=7, lod=1, step=0.008: W.append((pts, r, mat, n, lod, step))
    # the loop of four hanging over its left side
    for i in range(4):
        e = 0.0036 * i; w([(0.050, 0.0300 + e * 0.2, 0.070 - e), (0.080, 0.0320 + e * 0.5, 0.0700 - e * 0.6), (0.0965 + e * 0.4, 0.0215 + e * 0.3, 0.0680 - e), (0.0990 + e * 0.35, -0.010, 0.0650 - e), (0.0975 + e * 0.3, -0.0400, 0.0640 - e), (0.0900, -0.0560 - e, 0.0680 - e), (0.0800, -0.0480 - e, 0.0760 - e), (0.0600, -0.0330, 0.0780)], 0.0021)
    # from the pod's belly round to the deck, and along the front
    w([(0.012, 0.0560, 0.1440), (0.022, 0.0420, 0.1330), (0.034, 0.0285, 0.1200), (0.050, 0.0275, 0.0980), (0.054, 0.0290, 0.0740)], 0.0024); w([(-0.012, 0.0560, 0.1440), (-0.024, 0.0410, 0.1290), (-0.038, 0.0280, 0.1100), (-0.058, 0.0280, 0.0800), (-0.062, 0.0280, 0.0300)], 0.0024)
    # its two plugs' wires, down past the battery and round behind
    for s in (-1, 1): w([(s * 0.0235, POD_Y - 0.0165, 0.0355), (s * 0.0250, POD_Y - 0.0175, 0.0240), (s * 0.0450, POD_Y - 0.0240, 0.0190), (s * 0.0600, 0.0560, 0.0080), (s * 0.0645, 0.0320, -0.0080), (s * 0.0660, 0.0275, -0.0450)], 0.0022)
    w([(0.0270, BY + 0.0170, -0.1760), (0.0275, BY + 0.0160, -0.1900), (0.0320, BY - 0.0040, -0.2180), (0.0410, -0.0100, -0.2270), (0.0530, -0.0350, -0.2140), (0.0560, -0.0480, -0.1980)], 0.0032)
    w([(-0.0270, BY + 0.0170, -0.1760), (-0.0275, BY + 0.0150, -0.1920), (-0.0340, BY - 0.0060, -0.2230), (-0.0480, -0.0100, -0.2300), (-0.0620, -0.0130, -0.2200), (-0.0660, -0.0040, -0.2040), (-0.0600, 0.0000, -0.1900)], 0.0029)
    w([(0.0335, -0.0430, -0.2160), (0.0340, -0.0445, -0.2250), (0.0330, -0.0540, -0.2290), (0.0300, -0.0640, -0.2200), (0.0270, -0.0650, -0.2020)], 0.0040, LIGHT)
    # the power for the back arms: red and black, over the sides to the controllers
    for s in (-1, 1):
        w([(s * 0.0700, 0.0060, -0.1050), (s * 0.0820, 0.0080, -0.1230), (s * 0.0980, -0.0040, -0.1390), (s * 0.1060, -0.0220, -0.1440), (s * 0.1070, -0.0360, -0.1480)], 0.0027, RED, 8)
        w([(s * 0.0680, 0.0020, -0.1090), (s * 0.0770, 0.0030, -0.1290), (s * 0.0900, -0.0100, -0.1460), (s * 0.0970, -0.0260, -0.1510), (s * 0.0980, -0.0360, -0.1560)], 0.0027, RUBBER, 8)
        # down the braces
        w([(s * 0.0900, -0.0560, -0.1500), (s * 0.0880, -0.0720, -0.1380), (s * 0.0830, -0.0830, -0.1210), (s * 0.0880, -0.0920, -0.1130), (s * 0.1040, -0.1010, -0.1090)], 0.0020); w([(s * 0.0740, -0.0350, 0.0440), (s * 0.0800, -0.0620, 0.0420), (s * 0.0790, -0.0840, 0.0370), (s * 0.0850, -0.0905, 0.0360)], 0.0019)
    # by the whip's foot, the grey box's lead, the front's two
    w([(0.0905, 0.0300, 0.0480), (0.0990, 0.0340, 0.0390), (0.0970, 0.0400, 0.0280), (0.0850, 0.0360, 0.0220), (0.0700, 0.0270, 0.0200)], 0.0016); w([(-0.0950, 0.0190, 0.1800), (-0.0910, 0.0270, 0.1600), (-0.0850, 0.0280, 0.1350), (-0.0760, 0.0270, 0.1180)], 0.0017)
    w([(-0.0700, 0.0150, 0.2180), (-0.0500, 0.0190, 0.2250), (-0.0330, 0.0160, 0.2255), (-0.0280, 0.0100, 0.2230)], 0.0013); w([(0.0700, 0.0150, 0.2180), (0.0500, 0.0190, 0.2250), (0.0330, 0.0160, 0.2255), (0.0280, 0.0100, 0.2230)], 0.0013)
    # a tangle under its front left, behind the neck
    for i in range(3): e = 0.004 * i; w([(0.0520, -0.0260, 0.1180 - e), (0.0680, -0.0400 - e, 0.1240), (0.0760, -0.0560 - e * 0.5, 0.1080 - e), (0.0660, -0.0560, 0.0880), (0.0480, -0.0300, 0.0800 - e)], 0.0021)
    for i, (pts, r, mat, n, lod, step) in enumerate(W): put(wire(pts, r, n, step), 'wire %d' % i, mat, dens=0.32, lod=lod)

def screws():
    groups = {}
    for m, b, lod in SCREWS: groups.setdefault(lod, []).append((m, b))
    for lod, pl in groups.items(): put(screw(), 'screw', STEEL, places=pl, dens=5.0, lod=lod)

def build():
    reset(); PARTS.clear(); SCREWS.clear()
    arms(); motors(); props(); frame_parts(); escs(); pod(); battery(); gimbal(); skids(); antennas(); sensor_box(); wires(); screws()
    return PARTS

if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); ps = build(); n = 0; u = 0
    for p in ps:
        o = p['obj']; o.data.calc_loop_triangles(); t = len(o.data.loop_triangles); u += t; n += t * len(p['places'])
    print('pieces', len(ps), 'triangles', n, 'of its own', u, 'screws', len(SCREWS))
