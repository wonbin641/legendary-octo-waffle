"""팔: 어깨 덮개와 관절, 위팔, 팔꿈치, 아래팔, 손목, 손과 손가락. 왼팔만 짓고 오른팔은 뒤집어 붙여요. 손가락은 곧게 펴서 짓고, 게임의 셰이더가 쥐어요."""
from parts import *
from legs import wheel, ram
SH, EL, WR = vec(140, 1105, -14), vec(234, 935, -22), vec(326, 762, 72)

# ---------------------------------------------------------------- the shoulder's pad ----------------------------------------------------------------
_N0 = unit((0.85, 0.53, 0)); _PF = frame((187, 1122, -14), z=_N0, x=(-0.53, 0.85, 0))   # its own axes: x up and inward, y backward, z out
PADO = flowing([(57.5, -4), (56.5, 14), (50, 30), (40, 41), (25, 48.5), (6, 52), (-15, 51), (-33, 42.5), (-52, 31), (-66, 23), (-72.5, 15), (-74, 0), (-73, -14), (-66, -24), (-50, -34.5), (-34, -44.5), (-17, -51.5), (2, -54.5), (22, -52), (39, -44.5), (51, -32), (56.5, -18)], 3, closed=True)   # (its outline seen from outside: up, forward)
_PH = Curve([(-80, -18), (-73, -13.4), (-62, -8.6), (-50, -4.6), (-37, -1.6), (-20, 0.2), (0, 0.6), (18, 0.6), (30, 0.4), (44, -5.0), (56, -14.5), (66, -25)], 5.0); _PL = Curve([(-80, -21), (-71, -23), (-58, -27), (-46.5, -31.4), (-25, -41.5), (-10, -48.4), (0, -48.8), (16, -44.4), (37.5, -35.8), (51, -29.4), (62, -24)], 4.0)
def rounded(a, b, k):   # what is in both, its edge rounded by as much as k says at each place
    return np.minimum(-k, np.maximum(a, b)) + np.sqrt(np.maximum(a + k, 0) ** 2 + np.maximum(b + k, 0) ** 2)
def padtop(p):
    q = into(p, _PF); u, v, h = q[:, 0], -q[:, 1], q[:, 2]; o = poly(u, v, PADO); return rounded(o, (h - _PH(u)) * 0.95 + 0.0016 * v * v, 8.0 + 15.0 * ss(12, 40, np.abs(v + 2))), o, u, v, h   # (at the front and the back it rolls over widely, above and below sharply)

@part('pad shell', WHITE, PAD, (130, 1040, -78), (222, 1170, 48), h=0.9)
def pad_shell(p):
    d, o, u, v, h = padtop(p); d = d + 0.9 * np.exp(-((np.abs(v + 4) - 19 - 0.10 * (-u - 30)) / 2.6) ** 2) * ss(-28, -44, u) * ss(-74, -60, u); r = np.hypot(u, v); e = both(d, _PL(u) - h, 2.6); e = cut(e, both(r - 27.6, -3.4 - h), 1.2); return both(e, -(d + 7.0), 1.4)
@part('pad disc', METAL, PAD, (156, 1090, -46), (214, 1154, 18), h=0.6)
def pad_disc(p):
    n = _N0; c = vec(187, 1122, -14); return turned(p, c - n * 8, c + n * 8, [(0, 24), (4.0, 27), (6.2, 27.0), (9.4, 21.4), (9.4, 20.4), (7.6, 20.2), (7.6, 18.8), (10.2, 18.4), (10.8, 17.4), (10.8, 16.2), (9.8, 15.6), (9.6, 0)], 0.3)
@part('pad lining', DARK, PAD, (132, 1046, -72), (206, 1160, 42), h=1.6, dens=0.4)
def pad_lining(p): d, o, u, v, h = padtop(p); e = both(d + 7.2, _PL(u) + 5 - h, 2.0); return both(e, -(d + 11.0), 1.4)
@part('shoulder drum', METAL, PAD, (104, 1064, -54), (176, 1136, 28), h=0.8)
def shoulder_drum(p):
    a = np.minimum(wheel(p, (139, 1100, -14), (139, 1100, 21.5), 30.0, 1.0), wheel(p, (139, 1100, -14), (139, 1100, -47.5), 30.0, 1.0)); x, y, z = xyz(p); r = np.hypot(x - 139, y - 1100); a = cut(a, both(np.abs(np.abs(z + 13) - 20) - 1.0, 28.6 - r), 0.4); return a
@part('shoulder axle', METAL, (CHEST, PAD, 0.5), (92, 1070, -44), (142, 1126, 16), h=1.0, dens=0.7)
def shoulder_axle(p): return turned(p, (94, 1096, -14), (140, 1100, -14), [(0, 25), (6, 25), (7, 20), (12, 20), (13, 23), (19, 23), (20, 18), (46, 18)], 0.8)
@part('pad stay', METAL, (CHEST, PAD, 0.5), (98, 1138, -24), (146, 1164, -4), h=0.7, lod=1)
def pad_stay(p): return join(rod(p, (106, 1154.5, -14), (138, 1145, -14), 4.3), drum(p, (120, 1150.6, -14), (125, 1149.1, -14), 5.6, 0.8), 0.8)

# ---------------------------------------------------------------- the upper arm ----------------------------------------------------------------
_UD = unit(EL - SH); _UF = frame(SH, y=_UD, x=(0.8744, 0.4835, 0))
def ua(p): q = into(p, _UF); return q[:, 0], q[:, 1], -q[:, 2]   # out, along, forward
def UA(u, t, g): return out_of((u, t, -g), _UF)
_UA = curves([(38, 16, 22, 38, 30, 2.4), (45, 20, 26, 42, 34, 2.4), (60, 27, 30, 48.5, 42.5, 2.45), (80, 33, 33, 50, 45, 2.5), (100, 35.5, 33.5, 48.5, 45, 2.5), (120, 36, 31, 44, 44, 2.5), (140, 35.2, 27.8, 37.5, 41.5, 2.5), (160, 34.6, 25.4, 31, 38.5, 2.5), (180, 33, 25.4, 26, 35.5, 2.5), (195, 31, 25, 24, 33, 2.5)], 6.0)
def uarm(p): u, t, g = ua(p); a, b, bk, f, n = [q(t) for q in _UA]; return loft(u, g, a, b, bk, f, n), u, t, g
UTOP = np.concatenate([flowing([(-44, 92), (-34, 77), (-25, 64), (-16, 54.5), (-5, 50.5), (6, 51), (14, 55), (22, 65), (31, 79), (44, 92)], 3), [(60, 92), (60, 176), (44, 176)], soft([(28, 176.5), (15, 180), (-26, 179), (-33.5, 176), (-60, 172), (-60, 92)], [3, 3, 3, 4, 0, 0])])
UFR = soft([(-27, 230), (-24, 178), (-20, 158), (-16, 151), (-7, 148.5), (2, 149), (9, 154.5), (12, 166), (16, 180), (22, 230)], [0, 6, 8, 6, 6, 6, 6, 8, 5, 0])
UBK = soft([(-25, 230), (-23, 176), (-18.5, 127), (-13, 113), (-3, 107.5), (8, 108.5), (16, 118), (18.5, 136), (18.5, 180), (22, 230)], [0, 10, 14, 10, 10, 10, 10, 12, 8, 0])
UOS = soft([(-60, 20), (-36, 50), (-14, 76), (-9, 129), (-6.5, 136), (8, 140.5), (12, 118), (13, 78), (15, 52), (15, 20)], [0, 4, 8, 6, 4, 3, 8, 12, 4, 0])
@part('arm shell', WHITE, UARM, (138, 926, -76), (256, 1074, 40), h=0.9)
def arm_shell(p):
    d, u, t, g = uarm(p); e = both(d, poly(u, t, UTOP), 2.4); e = cut(e, both(poly(u, t, UFR), -3 - g), 2.2); e = cut(e, both(poly(u, t, UBK), g + 3), 2.2); e = cut(e, both(poly(g, t, UOS), 5 - u), 2.0)
    e = cut(e, both(poly(g, t, soft([(-14, 20), (-13, 84), (-6, 96), (4, 96), (8, 84), (9, 20)], [0, 6, 6, 6, 6, 0])), u + 12), 2.0); r = poly(u, t, soft([(-9, 70), (-1, 73), (-4.5, 88), (-12.5, 85)], 2)); e = cut(e, both(both(r, g + 10), -(d + 2.2)), 0.8); return both(e, -(d + 6.0), 1.2)
@part('arm core', METAL, UARM, (140, 938, -66), (248, 1080, 32), h=1.3, dens=0.5)
def arm_core(p):
    d, u, t, g = uarm(p); e = both(d + 8.0, np.abs(t - 100) - 58, 3); e = cut(e, both(poly(u, t, UFR) - 2, 4 - g), 2); e = cut(e, both(poly(u, t, UBK) - 1, g + 12), 2); e = cut(e, both(both(np.abs(g + 0.5) - 11, 12 - u), t - 144), 2); return e
@part('arm struts', METAL, UARM, (134, 1040, -40), (190, 1100, 12), h=0.8)
def arm_struts(p):   # from the shoulder's drum down into the sleeve
    d = 1e9
    for a in (-9, 10):
        for g in (-15, 14): d = np.minimum(d, turned(p, UA(a, 14, g), UA(a, 72, g), [(0, 6.4), (30, 6.4), (30.6, 7.6), (34, 7.6), (34.6, 6.0), (58, 6.0)], 0.4))
    return np.minimum(d, turned(p, UA(0.5, 8, 0), UA(0.5, 70, 0), [(0, 15), (18, 15), (22, 11), (62, 11)], 0.8))
@part('arm slot works', STEEL, UARM, (168, 966, -36), (236, 1058, 8), h=0.6)
def arm_slot_works(p):   # in the slot of the sleeve's outer side: a block with a boss, a cylinder below it
    u, t, g = ua(p); d = turned(p, UA(19.5, 84, 0.5), UA(17.5, 146, 0.5), [(0, 8.6), (6, 8.6), (6.6, 9.4), (10.4, 9.4), (11, 8.2), (62, 8.2)], 0.4); b = both(both(np.abs(g - 0.5) - 9.2, np.abs(t - 72) - 13, 1.5), np.abs(u - 20) - 7, 1.2); d = np.minimum(d, b); r = np.hypot(t - 73, g - 0.5)
    d = join(d, both(both(r - 5.4, 3.4 - r), np.abs(u - 26.6) - 1.6, 0.5), 0.5); return join(d, both(r - 1.8, np.abs(u - 26.8) - 1.4, 0.4), 0.3)
ram('triceps ram', UA(-1.5, 104, -33.5), UA(2.5, 172, -32), [(-3, 8), (-1, 11.4), (3, 11.8), (30, 11.8), (30.6, 13), (37, 13), (38, 10), (41, 10), (41.6, 5.2), (59, 5.2), (59.6, 6.4), (66, 6.4), (68, 5)], (UARM, FARM), 41.3, r=16, eye=[(1, tuple(_UF[1][0]), 7.4, 7.5, 0.1)])
@part('elbow bracket', METAL, UARM, (186, 920, -44), (246, 984, 22), h=0.7)
def elbow_bracket(p):   # in the opening over the elbow's crook
    u, t, g = ua(p); d = both(both(np.abs(u + 3) - 8.5, np.abs(t - 168) - 20, 1.6), np.abs(g - 12) - 9, 1.6); r = np.hypot(u + 5, t - 158); d = join(d, both(both(r - 4.2, 2.0 - r), np.abs(g - 21.4) - 1.2, 0.5), 0.5); d = cut(d, both(both(np.abs(u + 3) - 6, np.abs(t - 172) - 6, 1), 19 - g), 0.6)
    for a in (-17.5, 11.5): d = np.minimum(d, both(both(np.abs(u - a) - 2.6, np.abs(t - 172) - 24, 1.0), np.abs(g - 4) - 12, 2.0))
    return d

# ---------------------------------------------------------------- the elbow ----------------------------------------------------------------
_EA = unit((0.917, 0.40, 0.0))
@part('elbow wheels', METAL, UARM, (194, 896, -52), (274, 972, 8), h=0.6)
def elbow_wheels(p): return np.minimum(wheel(p, EL + _EA * 15.5, EL + _EA * 28.5, 25.6, 0.95), wheel(p, EL - _EA * 15.5, EL - _EA * 28.5, 25.6, 0.95))
@part('elbow axle', METAL, FARM, (208, 908, -46), (260, 962, 2), h=0.7)
def elbow_axle(p): return turned(p, EL - _EA * 16, EL + _EA * 16, [(0, 21), (3, 21), (3.6, 17), (6, 17), (6.6, 19.6), (12, 20.2), (12.6, 17.4), (19.4, 17.4), (20, 20.2), (25.4, 19.6), (26, 17), (28.4, 17), (29, 21), (32, 21)], 0.5)

# ---------------------------------------------------------------- the forearm ----------------------------------------------------------------
_FD = unit(WR - EL); _FF = frame(EL, y=_FD, x=(1, 0.41, -0.20))
def fa(p): q = into(p, _FF); return q[:, 0], q[:, 1], -q[:, 2]   # out, along, forward
def FA(u, t, g): return out_of((u, t, -g), _FF)
_FA = curves([(18, 37, 30, 40, 26, 2.5), (30, 39.5, 31, 44, 25, 2.5), (45, 41.5, 30.5, 46, 24, 2.5), (62, 41.5, 30, 46.5, 23.5, 2.5), (85, 39.5, 29, 45.5, 25, 2.45), (111, 36, 28, 42.5, 26, 2.45), (140, 30, 26.2, 38.5, 23.5, 2.5), (166, 26, 24.6, 35, 21.5, 2.6), (185, 25, 23.6, 33, 22, 2.65), (200, 26, 23.4, 32, 23, 2.7), (214, 26.5, 23.6, 31.5, 23.6, 2.7), (230, 27, 24, 31, 24, 2.7)], 7.0)
def farm(p): u, t, g = fa(p); a, b, bk, f, n = [q(t) for q in _FA]; return loft(u, g, a, b, bk, f, n), u, t, g
FFN = soft([(-60, -40), (-34, 26), (-29.5, 31), (-23, 42), (-14, 45), (0, 42), (10, 38.5), (17, 31), (21, 24), (24, -40)], [0, 0, 4, 7, 8, 8, 7, 5, 4, 0])
FBN = soft([(-60, -40), (-33, 26), (-28, 36), (-20, 52), (-12, 65), (0, 64), (9, 60), (15, 47), (17, 36), (22, 26), (26, -40)], [0, 0, 5, 6, 6, 8, 7, 7, 5, 4, 0])
FSL = soft([(-24, 111), (-17, 106.5), (-10, 107.5), (-1.5, 128), (2, 142), (0.5, 170), (-4, 175.5), (-15, 179.5), (-20, 176), (-23.5, 140)], [5, 7, 8, 10, 8, 6, 4, 3, 5, 12])
@part('forearm shell', WHITE, FARM, (200, 738, -76), (358, 936, 104), h=0.9)
def forearm_shell(p):
    d, u, t, g = farm(p); e = both(d, both(24.5 - t + 0.0016 * g * g, t - 212.5 - 0.02 * g, 0), 3.4); e = cut(e, both(poly(u, t, FFN), -2 - g), 2.2); e = cut(e, both(poly(u, t, FBN), g + 2), 2.2); e = cut(e, both(poly(u, t, FSL), 1 - g), 2.0); return both(e, -(d + 6.0), 1.3)
@part('forearm core', METAL, FARM, (208, 742, -64), (350, 922, 94), h=1.3, dens=0.5)
def forearm_core(p):
    d, u, t, g = farm(p); e = both(d + 8.0, np.abs(t - 124) - 80, 3); e = cut(e, both(poly(u, t, FFN) - 3, -4 - g), 2); e = cut(e, both(poly(u, t, FBN) - 3, g + 4), 2); return cut(e, both(poly(u, t, FSL) - 3, -4 - g), 2)
@part('forearm ram', METAL, FARM, (252, 772, 10), (314, 856, 70), h=0.6)
def forearm_ram(p):   # the cylinder in the forearm's slot
    d = turned(p, FA(-13.5, 103, 6.5), FA(-9.5, 184, 6.5), [(0, 6), (10, 7), (15, 9.6), (22, 9.6), (22.6, 8.2), (24, 8.2), (24.6, 9.0), (66, 9.0), (66.6, 7.8), (68.4, 7.8), (69, 8.8), (73, 8.8), (73.6, 6), (81, 6)], 0.35); return np.minimum(d, turned(p, FA(-22, 112, 0), FA(-21, 180, 0), [(0, 3.4), (30, 3.4), (30.6, 4.4), (36, 4.4), (36.6, 3), (68, 3)], 0.3))
@part('elbow spur', METAL, FARM, (208, 868, -78), (282, 950, -22), h=0.8)
def elbow_spur(p):   # behind: the plate the arm's piston pulls at
    a = UA(2.5, 172, -32); b = FA(-3, 60, -31); q = into(p, frame((a + b) / 2, y=b - a, x=(0.92, 0.38, 0.0))); l = float(np.linalg.norm(b - a)) / 2; w = 13.5 - 0.06 * q[:, 1] - 3.0 * ss(l * 0.35, l, q[:, 1]); d = both(both(np.abs(q[:, 0]) - w, np.abs(q[:, 1] - 3) - l - 1, 2.0), np.abs(q[:, 2]) - 5.5, 1.4)
    i = both(np.abs(q[:, 0]) - w + 3.0, np.abs(q[:, 1] - 5) - l + 4, 1.5); d = cut(d, both(i, np.minimum(3.6 - q[:, 2], 3.6 + q[:, 2]) if False else 3.8 - np.abs(q[:, 2])), 0.6); d = cut(d, rod(p, a - _EA * 30, a + _EA * 30, 9.2), 0.8); c = np.minimum(rod(p, a - _EA * 9.6, a - _EA * 12.6, 7.0), rod(p, a + _EA * 9.6, a + _EA * 12.6, 7.0)); return join(d, c, 1.5)
@part('elbow forks', STEEL, FARM, (208, 884, -26), (256, 930, 8), h=0.6, lod=1)
def elbow_forks(p):   # ahead, in the crook: two rods and a ribbed sleeve between them
    d = np.minimum(rod(p, FA(-19, 10, 11), FA(-19, 52, 9), 2.8), rod(p, FA(6, 8, 11), FA(6, 50, 9), 2.8)); u, t, g = fa(p); s = turned(p, FA(-6.5, 26, 7), FA(-6.5, 54, 6), [(0, 6.4), (28, 6.4)], 0.4) - 0.5 * np.cos(t * 2 * math.pi / 3.4); return np.minimum(d, s)

# ---------------------------------------------------------------- the wrist and the hand ----------------------------------------------------------------
_HD = unit((0.235, -0.917, 0.321)); _HL = unit(vec(0, 0.224, 0.975) - _HD * float(vec(0, 0.224, 0.975) @ _HD)); _HN = np.cross(_HL, _HD); HF = (np.asarray(WR, F), np.stack([_HL, _HN, _HD]).astype(F))   # the hand's axes: toward the forefinger, out of its back, along the fingers
def ha(p): q = into(p, HF); return q[:, 0], q[:, 1], q[:, 2]
def HA(l, n, d): return out_of((l, n, d), HF)
_WG = unit(vec(0, 0.4775, 0.8786))
@part('wrist', METAL, HAND, (300, 728, 40), (352, 792, 104), h=0.6)
def wrist(p):   # a roller across the end of the forearm
    d = turned(p, WR - _WG * 22, WR + _WG * 22, [(0, 6), (0, 9), (1.0, 9.6), (1.0, 11), (0.2, 11.6), (0.2, 13), (1.4, 14.4), (6, 14.6), (6.6, 13.2), (8, 13.2), (8.6, 14.8), (12, 14.8), (12.6, 13.2), (13.8, 13.2), (14.4, 14.6), (30, 14.6), (30.6, 13.2), (31.8, 13.2), (32.4, 14.8), (35, 14.8), (35.6, 13.2), (36.8, 13.2), (37.4, 14.6), (42.6, 14.4), (43.8, 13), (43.8, 11.6), (43, 11), (43, 9.6), (44, 9), (44, 6)], 0.3); q = into(p, _FF); return np.minimum(d, turned(p, FA(-1, 196, -4), FA(0, 218, -1), [(0, 17), (22, 17)], 0.8) - 0.6 * np.cos(q[:, 1] * 2 * math.pi / 4))
_PM = curves([   # along the hand: to the little finger, to the forefinger, below its middle, above it, where that middle stands
    (6, 20, 21, 13, 13.5, 3.0), (16, 22, 23.5, 14, 15, 4.0), (28, 30, 25, 14.5, 15.5, 5.5), (40, 33.5, 27, 14.5, 15.2, 6.5), (55, 34.5, 29, 14, 14.6, 7.0), (70, 35.2, 31.5, 13, 13.8, 7.5), (82, 35.6, 34, 12, 12.8, 7.8), (92, 35.6, 35, 11.5, 12, 8.0), (104, 35, 35, 11, 11.6, 8.0)], 5.0)
FING = [(28.5, 92.0, 0.5, (28, 24, 19), 8.4, 6.9), (9.3, 93.0, -2.5, (31, 24, 20), 8.6, 7.0), (-10.3, 91.0, -5.0, (28, 21, 18), 8.0, 6.4), (-28.0, 86.0, -8.0, (23, 17, 14), 7.2, 5.7)]   # the four fingers from the forefinger on: where each starts, which way it leans (degrees), its three bones' lengths, how thick at its root and its tip
def palm(p): l, n, d = ha(p); a, b, bl, ab, c = [q(d) for q in _PM]; return loft(l, n - c, a, b, bl, ab, 2.9), l, n, d, c
def knuckle_line(l): return np.interp(l, [-40, -28, -10.3, 9.3, 28.5, 40], [79.5, 80.5, 86.5, 88.5, 87.5, 86.5]).astype(F)
CUFF = soft([(-26, 0), (-22, 18), (-16, 35.5), (-11, 40), (13, 41.5), (19.5, 37.5), (22, 0)], [0, 4, 6, 5, 5, 6, 0])
@part('hand back', WHITE, HAND, (312, 662, 34), (384, 772, 146), h=0.7)
def hand_back(p):
    s, l, n, d, c = palm(p); s = s - 1.1 * ss(-0.4, 1.0, -poly(l, d, CUFF)) * ss(4, 9, n - c)
    for a, r0, lean, ln, r, r1 in FING: x = l - a - np.tan(np.radians(-lean)) * (r0 - d) * 0.55; s = s - 0.9 * np.exp(-(x / 3.8) ** 2) * ss(42, 60, d) * ss(4, 9, n - c)
    e = both(s, both(14.5 + 0.004 * l * l - d, d - knuckle_line(l), 0), 2.0); e = both(e, c - 5.0 - n, 1.6)
    for a, r0, lean, ln, r, r1 in FING: e = cut(e, both(np.hypot(l - a, np.maximum(knuckle_line(np.full_like(l, a)) - 10.5 - d, 0)) - 6.0, c + 2 - n), 1.2)
    return both(e, -(s + 5.0), 1.0)
@part('hand palm', METAL, HAND, (308, 662, 32), (380, 768, 144), h=0.8)
def hand_palm(p):   # the dark inner side, with a sunk plate
    s, l, n, d, c = palm(p); e = both(both(s + 2.0, np.abs(d - 50) - 35, 2.0), np.abs(n - c + 5) - 11, 1.5); i = poly(l, d, soft([(-22, 24), (16, 24), (21, 48), (24, 74), (-25, 70), (-27, 45)], 5)); e = cut(e, both(np.abs(i) - 0.8, n - c + 8), 0.5)
    for k in range(4): x = [22.5, 7.5, -7.5, -21.5][k]; e = join(e, both(both(np.abs(l - x) - 5.6, np.abs(d - 74) - 7, 2.4), np.abs(n - c + 11) - 3.2, 1.6), 1.0)
    return join(e, both(egg(p, HA(17, -4, 38), (15, 15, 15)) + 0.0, -1e3 - s) if False else rod(p, HA(16, 0, 26), HA(20, -2, 46), 9.5), 4.0)
@part('hand core', DARK, HAND, (314, 660, 36), (380, 766, 142), h=1.2, dens=0.4)
def hand_core(p): s, l, n, d, c = palm(p); return both(s + 5.5, np.abs(d - 50) - 36, 2)
for _i, (_a, _r, _lean, _ln, _w, _w1) in enumerate(FING):
    _d = vec(math.sin(math.radians(_lean)), 0, math.cos(math.radians(_lean))); _q = vec(_a, 7.4, _r); _J = [_q, _q + _d * _ln[0], _q + _d * (_ln[0] + _ln[1]), _q + _d * sum(_ln)]   # its joints in the hand's axes, held straight
    _J = [HA(*j) for j in _J]; _R = [_w, _w + (_w1 - _w) * 0.42, _w + (_w1 - _w) * 0.78, _w1]; _side = np.cross(unit(_J[1] - _J[0]), _HN)
    @part('knuckle %d' % (_i + 1), STEEL, HAND, HA(_a, 10, _r - 9) - 22, HA(_a, 10, _r - 9) + 22, h=0.5, lod=1)
    def _kn(p, a=_a, c=_r, w=_w): return egg(p, HA(a, 13.2, knuckle_line(np.array([a], F))[0] - 5.0), (5.2, 5.2, 5.2)) if False else rod(p, HA(a, 14.6, float(knuckle_line(np.array([a], F))[0]) - 9.5), HA(a, 13.2, c - 1.5), 5.0)
    for _k in range(3):
        _A, _B, _ra, _rb = _J[_k], _J[_k + 1], _R[_k], _R[_k + 1]; _lo = np.minimum(_A, _B) - 12; _hi = np.maximum(_A, _B) + 12
        def _ph(p, A=_A, B=_B, ra=_ra, rb=_rb, last=_k == 2):   # one bone of a finger: a soft tube, a little flat
            q = into(p, frame(A, y=B - A, z=_HN)); l = float(np.linalg.norm(B - A)); h = q[:, 1]; t = np.clip(h / l, 0, 1); r = ra + (rb - ra) * t; s = loft(q[:, 0], q[:, 2], r, r, r * 0.94, r * 0.90, 2.3)
            if last: k = np.maximum(h - (l - r * 1.05), 0); s = np.sqrt((s + r) ** 2 + k * k) - r; return both(s, 3.2 - h, 1.6)
            return both(both(s, 3.2 - h, 1.6), h - l + 3.4, 1.6)
        part('finger %d %d' % (_i + 1, _k + 1), WHITE, ('finger', _i, _k), _lo, _hi, h=0.5)(_ph)
        def _jo(p, A=_A, r=_R[_k], sd=_side): h, s, l = along(p, A - sd * r * 0.96, A + sd * r * 0.96); return join(ball(p, A, r * 0.86), both(both(s - r * 0.62, 0 * s - 1), np.abs(h - l / 2) - l / 2, 0.8), 0.6)
        part('finger joint %d %d' % (_i + 1, _k + 1), STEEL, ('finger', _i, _k), _A - 11, _A + 11, h=0.5, lod=1)(_jo)
THUMB = [vec(33.0, -20.5, 36.0), vec(38.5, -29.6, 49.8), vec(43.5, -39.5, 74.0), vec(48.7, -49.0, 97.5)]   # its joints in the hand's axes
_T = [HA(*q) for q in THUMB]
@part('thumb base', WHITE, ('finger', 4, 0), np.min(_T[:2], 0) - 24, np.max(_T[:2], 0) + 24, h=0.6)
def thumb_base(p):   # the ball of the thumb: a white cap over a dark ring
    q = into(p, frame(_T[0], z=unit(HA(40, -20, 20) - HA(14, -6, 42)), y=_T[1] - _T[0])); s = loft(q[:, 0], q[:, 1] - 1, 12.5, 12.5, 15.5, 14.0, 2.3); d = both(s, np.abs(q[:, 2] - 1.5 + 0.022 * (q[:, 0] ** 2 + q[:, 1] ** 2)) - 5.5, 4.0); return cut(d, ball(p, _T[1], 6.6), 1.0)
@part('thumb ring', METAL, HAND, np.min(_T[:2], 0) - 34, np.max(_T[:2], 0) + 30, h=0.7)
def thumb_ring(p):
    q = into(p, frame(_T[0], z=unit(HA(40, -20, 20) - HA(14, -6, 42)), y=_T[1] - _T[0])); s = loft(q[:, 0], q[:, 1] + 1, 14.5, 14.5, 17.5, 15.0, 2.3); d = both(both(s, -(s + 7)), np.abs(q[:, 2] + 6) - 6, 2.0); return join(d, rod(p, HA(18, -4, 40), _T[0] - q[0] * 0 - 0.0, 10.0) if False else rod(p, HA(18, -3, 40), HA(29, -16, 38), 10.5), 3.0)
_TR = [6.6, 6.5, 6.3, 5.8]
for _k in (1, 2):
    def _tph(p, A=_T[_k], B=_T[_k + 1], ra=_TR[_k], rb=_TR[_k + 1], last=_k == 2):
        q = into(p, frame(A, y=B - A, z=_HL)); l = float(np.linalg.norm(B - A)); h = q[:, 1]; t = np.clip(h / l, 0, 1); r = ra + (rb - ra) * t; s = loft(q[:, 0], q[:, 2], r, r, r * 0.94, r * 0.92, 2.3)
        if last: k = np.maximum(h - (l - r * 1.05), 0); s = np.sqrt((s + r) ** 2 + k * k) - r; return both(s, 3.4 - h, 1.6)
        return both(both(s, 3.4 - h, 1.6), h - l + 3.6, 1.6)
    part('thumb %d' % (_k + 1), WHITE, ('finger', 4, _k), np.minimum(_T[_k], _T[_k + 1]) - 11, np.maximum(_T[_k], _T[_k + 1]) + 11, h=0.5)(_tph)
    def _tjo(p, A=_T[_k], r=_TR[_k], sd=np.cross(unit(_T[_k + 1] - _T[_k]), _HL)): h, s, l = along(p, A - sd * r * 0.96, A + sd * r * 0.96); return join(ball(p, A, r * 0.88), both(s - r * 0.62, np.abs(h - l / 2) - l / 2, 0.8), 0.6)
    part('thumb joint %d' % (_k + 1), STEEL, ('finger', 4, _k), _T[_k] - 11, _T[_k] + 11, h=0.5, lod=1)(_tjo)
