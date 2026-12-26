"""몸통: 가슴판, 등판, 목 둘레판, 척추, 배의 판, 골반. 사진의 앞·옆·뒤에서 읽은 자리(px) 그대로예요.
모두 왼쪽 절반만 짓고(가운데 걸친 것은 x 0에서 끊음) 오른쪽은 pack.py가 뒤집어 붙여요."""
from parts import *

# ---------------------------------------------------------------- the chest: how far out it goes, height by height ----------------------------------------------------------------
_CH = curves([   # y, half its width ahead, ahead, behind, how square ahead and behind, half its width behind (the blades stand further out than the ribs: the arm's opening parts the two)
    (880, 90, 72, 50, 2.1, 2.3, 90), (905, 98, 84, 54, 2.1, 2.3, 98), (930, 107, 95, 59, 1.95, 2.3, 107), (945, 112, 105, 62, 1.9, 2.3, 112), (960, 117.5, 115, 65, 1.84, 2.35, 117.5), (975, 122.5, 122, 68, 1.78, 2.4, 122.5), (990, 127.5, 126, 71, 1.72, 2.5, 127.5), (1005, 131.5, 126.5, 75, 1.70, 2.6, 131.5),
    (1014, 130, 124.5, 78, 1.85, 2.9, 131), (1024, 125.5, 122, 81, 2.15, 3.2, 128), (1040, 122.5, 119.5, 85, 2.5, 3.8, 130), (1060, 123, 114, 86, 2.6, 4.5, 132.5), (1080, 122.5, 104.5, 86.5, 2.65, 4.6, 132.5), (1100, 120.5, 93.0, 86, 2.65, 4.5, 130.5), (1120, 117, 79.5, 83.5, 2.6, 4.2, 127), (1140, 111, 65.5, 79, 2.5, 3.6, 122), (1160, 101, 50, 71, 2.3, 2.6, 104), (1180, 86, 36, 58, 2.1, 2.1, 86), (1200, 66, 24, 42, 2.0, 2.0, 66)], 5.0)
PEC = np.concatenate([flowing([(3.5, 1185), (3.0, 1130), (3.0, 1070), (4.5, 1040), (11, 1023), (28, 1012.5), (55, 1008), (80, 1008), (98, 1013), (112, 1026), (126, 1044), (150, 1060)], 3), [(160, 1150), (60, 1190)]])
SCAP = soft([(70, 1137), (88, 1143.5), (117, 1138), (122, 1110), (126.5, 1078), (118, 1070), (105, 1056), (88, 1037), (76, 1028.5), (65, 1029), (59, 1038), (51, 1062), (46.5, 1085), (48, 1108), (52, 1124)], [2, 8, 4, 10, 4, 5, 9, 9, 8, 6, 6, 12, 12, 10, 6])
ARMPIT = (1095.0, -14.0, 73.5)   # the round opening for the arm: its middle (y, z) and its radius
def chest(p, plates=True):
    x, y, z = xyz(p); x = np.abs(x); w, f, b, nf, nb_, wb = [c(y) for c in _CH]; w = wb + (w - wb) * ss(-22, 22, z); d = loft(x, z, w, w, b, f, nf, nb_)
    if plates:
        fr = ss(8, 30, z); d = d - 7.2 * ss(-2.0, 16.0 - 8.0 * ss(26, 8, x) * ss(1022, 1052, y), -poly(x, y, PEC)) * fr   # the breast's plates, rolling out over a soft fold, a cleft between them
        d = d - 7.5 * ss(-0.5, 5.5, -poly(x, y, SCAP)) * ss(8, 26, -z)   # the shoulder blades'
    return d
def armhole(p, r=ARMPIT[2]): x, y, z = xyz(p); return both(both(np.sqrt((y - ARMPIT[0]) ** 2 + (z - ARMPIT[1]) ** 2) - r, -66.0 - z, 6.0), 70 - np.abs(x))

# where the white of it is, seen from ahead and from behind
VERT = [1182.0, 1155.0, 1124.0, 1090.0, 1053.5, 1018.0, 985.0, 953.5, 924.0, 894.0, 864.5, 836.5]   # the backbone's pieces, by their screws
WF = np.array([(-40, 1126), (12, 1126)] + [tuple(q) for q in flowing([(12, 1126), (20, 1133), (30, 1137), (61, 1142.5), (66.5, 1138.5), (74, 1129.5), (84, 1121.5), (106, 1113), (150, 1106)], 2)][1:] + [(150, 930)] + [tuple(q) for q in flowing([(106, 930), (90, 934), (75, 943), (60, 955), (45, 971), (32, 981.5), (18, 986), (0, 987), (-40, 987)], 2)])
def _teeth():
    e = [(20, 1168)]
    for a, b in zip(VERT[1:6], VERT[2:7]):
        e += [(20, a + 12.5), (24, a + 9.5), (33, a + 8.5), (33.5, a - 7), (30, a - 9), (22, a - 11.5), (20, a - 14)]
    return e
WB = np.concatenate([soft([(150, 926), (105, 929), (81, 952), (78.5, 960), (84, 980)], [0, 5, 5, 4, 3]), soft([(84, 980), (52, 1001.5), (33, 1012)] + list(reversed(_teeth()[:-7])) + [(24, 1173), (41, 1174), (52, 1166), (70, 1151), (74, 1137), (90, 1160), (150, 1160)], [3, 8, 3] + [2.2] * (len(_teeth()) - 7) + [4, 3, 4, 2, 0, 0, 0])])
def side_by_side(z, a, b, w=16.0): t = ss(-w, w, z); return a * t + b * (1 - t)
VENT = soft([(84.5, 997.5), (107.5, 1011.5), (111.5, 1009), (113.5, 1002), (104.5, 967), (99.5, 966), (84, 983), (82, 990)], [3, 3, 3, 4, 3, 3, 4, 4])

@part('chest shell', WHITE, CHEST, (0, 922, -106), (141, 1182, 140), h=1.0, centre=True)
def chest_shell(p):
    x, y, z = xyz(p); d = chest(p); k = np.abs(x)
    out = side_by_side(z, poly(k, y, WF), poly(k, y, WB)); e = both(d, out, 2.4); e = cut(e, armhole(p), 2.4); e = cut(e, both(poly(k, y, VENT), 20 - z), 2.0); return both(e, -(d + 6.0), 1.0)
@part('chest rim', METAL, CHEST, (0, 908, -84), (136, 1020, 130), h=0.9, centre=True)
def chest_rim(p):   # the dark lip under the white: ahead a round band with a lower one under it, behind the plate below the ribs
    x, y, z = xyz(p); x = np.abs(x); d = chest(p, False); q = poly(x, y, WF)
    df = d + 1.0 + 2.6 * ss(7.4, 9.0, q) + 1.6 * np.exp(-((q - 8.0) / 0.9) ** 2) + 0.05 * (q - 4.0) ** 2 * (q < 8); f = both(both(df, both(q - 12.6, -(q + 5), 0), 1.4), -(d + 8.5), 1.2)
    b = np.concatenate([[(150, 950), (150, 917.5)], flowing([(104, 917.5), (91, 920), (78, 931), (60, 946.5), (45, 957.5), (33, 965), (16, 969.5), (8, 970)], 2), soft([(8, 1016), (36, 1016), (88, 986)], [0, 0, 0])]); db = d + 2.0
    g = both(both(db, poly(x, y, b), 2.0), -(d + 8.5), 1.6); s = soft([(79, 975.5), (47, 996), (42.5, 994.5), (41, 983), (74, 964)], [3, 3, 3, 3, 3]); g = both(g, -both(poly(x, y, s), -(d + 5.4)), 1.0)   # behind, a slot sunk in it...
    g = join(g, both(poly(x, y, soft([(64, 975), (47, 986), (46, 990.5), (49, 991), (67, 980)], 1.5)), np.abs(d + 4.0) - 1.8, 0.8)); t = ss(-6, 6, z); return f * t + g * (1 - t)   # ...with a bar in the slot
@part('chest core', DARK, CHEST, (0, 925, -82), (124, 1168, 116), h=2.0, centre=True, dens=0.55)
def chest_core(p):
    x, y, z = xyz(p); x = np.abs(x); d = chest(p, False) + 9.5; d = both(d, y - 1146, 4); d = cut(d, egg(p * F([1, 1, 1]), (0, 926, 30), (78, 40, 78)), 4); d = both(d, x - 101 - 24 * ss(1034, 1018, y), 5); d = cut(d, both(poly(x, y, VENT) - 3, 40 - z) - 0.0, 3) if False else d
    d = cut(d, rod(p, (100, 1018, 40), (90, 958, 54), 13.0), 2); d = cut(d, ball(p, (86, 989, 84), 17), 2); return both(d, 936 - y, 3)
@part('vent works', METAL, CHEST, (70, 950, 34), (122, 1028, 98), h=0.7, dens=0.8)
def vent_works(p):   # what is seen through the opening in the ribs: a cylinder, and a bracket ahead of it
    a, b = vec(100, 1019, 38), vec(90.5, 962, 50); d = turned(p, a, b, [(0, 6.2), (12, 6.2), (12.6, 7.6), (16.5, 7.6), (17.2, 6.4), (46, 6.4), (46.6, 7.8), (50, 7.8), (50.6, 5.4), (65, 5.4)], 0.4)
    f = frame((87.5, 988, 77), z=(0.72, 0.1, 0.69), y=(-0.1, 1, 0.1)); q = into(p, f); g = box(q, (8.5, 11.5, 3.6), 2.6)
    for c in ((-2, 6), (2.5, -2.5), (-3, -7)): s = np.hypot(q[:, 0] - c[0], q[:, 1] - c[1]); g = join(g, both(both(s - 3.0, 1.3 - s), q[:, 2] - 5.2, 0.5), 0.4)
    return np.minimum(d, g)
@part('arm ring', METAL, CHEST, (84, 1014, -96), (136, 1176, 66), h=0.9)
def arm_ring(p):   # the frame round the arm's opening: a stepped band, inside the blade's skin and under the yoke
    c = vec(113.0, 1095, -14); n = unit((0.984, 0.179, 0)); q = p - np.asarray(c, F); h = q @ np.asarray(n, F); s = np.sqrt(np.maximum((q * q).sum(1) - h * h, 0)); d = both(np.abs(s - 68.0) - 6.0, np.abs(h + 1) - 5.0, 1.8)
    d = join(d, both(np.abs(s - 71.5) - 3.2, np.abs(h - 1) - 6.4, 1.4), 0.8); d = join(d, both(np.abs(s - 60.5) - 4.0, np.abs(h + 5) - 5.0, 1.2), 1.0); d = cut(d, np.hypot(s - 66.8, h - 4.8) - 1.3, 0.5); d = both(d, chest(p) + 2.4, 1.0); x, y, z = xyz(p); return both(d, (y - yoke_top(x, z)) * 0.8 + 6.5, 1.0)
@part('pit struts', METAL, CHEST, (96, 1020, -96), (132, 1086, -40), h=1.0, dens=0.7)
def pit_struts(p):   # behind the arm, below the blade: bars across the opening
    d = box(into(p, frame((121, 1050, -72), y=(0.10, 1, -0.05), z=(0.4, 0, -1))), (4.5, 22, 3.4), 1.4)
    for i in range(3): d = join(d, rod(p, (100, 1062 - 11 * i, -66), (119, 1053 - 11 * i, -70), 2.6), 1.0)
    return d
@part('clavicle disc', METAL, CHEST, (66, 1108, 34), (112, 1156, 78), h=0.7)
def clavicle_disc(p):
    n = unit((0.16, 0.50, 0.85)); c = vec(89.5, 1133.5, 56.5); a, b = c - n * 12, c; d = turned(p, a, b, [(0, 15.5), (8.2, 15.5), (9.6, 14.6), (9.6, 12.8), (10.6, 12.2), (12.4, 12.2), (13.0, 11.4), (13.0, 9.6), (11.6, 9.0), (11.6, 7.4), (12.6, 6.8), (12.6, 0)], 0.5)
    q = into(p, frame((88, 1132, 50), z=n, x=(1, 0, 0))); return join(d, box(q, (20, 17, 5), 4.0), 1.2)
@part('sternum', METAL, CHEST, (0, 1118, 50), (30, 1156, 90), h=0.6, centre=True)
def sternum(p):
    x, y, z = xyz(p); x = np.abs(x); d = z - (70.5 - (y - 1137) * 0.62) + 0.010 * x * x; d = d * 0.85; o = poly(x, y, soft([(-20, 1143), (10, 1143), (15.5, 1147.5), (21.5, 1138), (12.8, 1127.3), (-20, 1127.3)], [0, 2, 2.5, 2.5, 2.5, 0])); e = both(both(d - 1.2 * (1 - ss(0, 3, -o)) * 0, o, 1.6), -(d + 13), 0)
    i = poly(x, y, soft([(-20, 1137.4), (11.4, 1137.4), (11.4, 1129.6), (-20, 1129.6)], [0, 3.2, 3.2, 0])); e = cut(e, both(np.abs(i) - 0.9, -(d + 1.7)), 0.4); return e

# ---------------------------------------------------------------- the yoke round the neck ----------------------------------------------------------------
from scipy.interpolate import RBFInterpolator
_YK = np.array([   # its skin: x, z, how high (mirrored as well)
    (118, -12, 1168), (118, -40, 1161), (118, -58, 1152), (118, 14, 1163), (118, 32, 1154), (100, -14, 1176), (100, -48, 1163), (100, 26, 1160.5), (96, 44, 1149.5), (80, -18, 1186), (80, -52, 1168), (80, -68, 1152), (80, 22, 1169.5), (78, 48, 1151),
    (64, -24, 1194.5), (64, -56, 1174), (64, -72, 1154), (63, 6, 1183), (64, 32, 1167), (62, 58, 1147.5), (48, -28, 1199.5), (47, -50, 1187), (47, -66, 1168), (47, -76, 1152), (54, 14, 1184), (57, 38, 1162), (50, 46, 1158.5), (46, 65, 1144.5), (36, -34, 1200.5), (36, -56, 1182), (36, -74, 1160), (38, 53, 1157.5), (31, 69, 1141.5), (24, 58, 1157), (20, 71.5, 1140), (14, 61, 1156.5), (14, 74, 1138), (30, 20, 1178), (24, -10, 1196), (0, 64, 1155), (0, -20, 1200), (0, -70, 1168), (0, 20, 1180)], float)
_yk = RBFInterpolator(np.concatenate([_YK[:, :2], _YK[_YK[:, 0] > 0, :2] * [-1, 1]]), np.concatenate([_YK[:, 2], _YK[_YK[:, 0] > 0, 2]]), smoothing=3.0, kernel='thin_plate_spline')
_g = np.stack(np.meshgrid(np.arange(-4, 134, 2.0), np.arange(-96, 100, 2.0), indexing='ij'), -1); _hg = _yk(_g.reshape(-1, 2)).reshape(_g.shape[:2]); _hg = __import__('scipy.ndimage', fromlist=['x']).gaussian_filter(_hg, 1.6, mode='nearest')
def yoke_top(x, z):
    from scipy.ndimage import map_coordinates
    c = np.stack([np.clip((x + 4) / 2.0, 0, _hg.shape[0] - 1), np.clip((z + 96) / 2.0, 0, _hg.shape[1] - 1)]); return map_coordinates(_hg, c, order=3, mode='nearest').astype(F)
YOKE_OUT = soft([(17.5, 80), (17.5, 71), (30, 72.5), (50, 66), (66, 56), (84, 47), (109, 43), (113, 35), (118.5, 30), (119.5, -52), (112, -60), (68, -78), (40, -60), (33.5, -50), (33.5, -40), (20, -40), (12, 40)], [0, 5, 6, 10, 8, 8, 5, 4, 6, 8, 5, 8, 6, 6, 0, 0, 0])
YOKE_IN = flowing([(2, 66), (12, 62.5), (24, 58.5), (40, 53), (54, 40), (61.5, 22), (62.5, 0), (58, -20), (50, -34), (38, -44), (24, -48), (2, -50)], 2)
YOKE_IN = np.concatenate([YOKE_IN, [(-20, -50), (-20, 66)]])
@part('yoke', WHITE, CHEST, (8, 1122, -86), (126, 1210, 84), h=0.9)
def yoke(p):
    x, y, z = xyz(p); e = 1.5; t = yoke_top(x, z); gx = (yoke_top(x + e, z) - yoke_top(x - e, z)) / (2 * e); gz = (yoke_top(x, z + e) - yoke_top(x, z - e)) / (2 * e); k = 1 / np.sqrt(1 + gx * gx + gz * gz); d = (y - t) * k
    hole = poly(x, z, YOKE_IN); lip = 4.0 * np.exp(-np.maximum(-(-hole), 0) / 7.0)   # (turned up a little round the neck)
    d = d - lip * 0.35; e = both(d, poly(x, z, YOKE_OUT) * 0.9, 2.6); e = cut(e, hole * 0.9, 2.6); return both(e, -(d + 7.5), 1.4)

# ---------------------------------------------------------------- the backbone ----------------------------------------------------------------
_SP = Curve([(812, -64), (836, -55), (864, -49), (894, -48.5), (924, -53), (953, -61.5), (985, -73), (1018, -84), (1053, -92), (1090, -95), (1124, -92), (1155, -84), (1182, -71), (1204, -55), (1224, -42), (1246, -33)], 6.0)   # (y, z: the line its pieces' backs follow)
_TV = soft([(-20, 6.5), (6.4, 6.5), (7.2, 13.0), (12.5, 14.2), (17.5, 9.0), (30.5, 7.0), (33, 4.5), (33, -4.0), (31, -6.5), (20.5, -8.5), (15.8, -15.0), (9.0, -17.0), (-20, -17.0)], [0, 0.8, 1.4, 2, 2.5, 2, 2, 2, 2, 2.5, 2, 2.0, 0])
def spine_at(y): a = float(_SP(np.array([y]))[0]); s = float(_SP(np.array([y + 6.0]))[0] - _SP(np.array([y - 6.0]))[0]) / 12.0; return a, s
def vertebra(yc, k=1.0, deep=9.0, kx=1.0):
    zc, s = spine_at(yc - 2); fr = frame((0, yc, zc), y=(0, 1, s), z=(0, 0, -1))
    def f(p):
        q = into(p, fr); x = np.abs(q[:, 0]); u, v = x / (k * kx), q[:, 1] / k; w = q[:, 2]; top = 3.2 * (1 - ss(7.5, 15.5, u)) - 2.2 * (1 - ss(5.2, 6.8, u)) * ss(-14, -9, v) - 0.10 * np.maximum(u - 15, 0) - 0.045 * np.maximum(-v - 2, 0) ** 1.6 * (1 - ss(12, 18, u))
        o = poly(u, v, _TV) * k; e = both(o, w - top, 1.5); e = both(e, -(w + deep), 1.0); e = join(e, both(both(np.hypot(x - 26.0 * k * kx, q[:, 1] - 0.5) - 4.2 * k, w - 0.6), -(w + 4), 0.6), 0.8); return e
    return f
for _i, _y in enumerate(VERT):
    _z = spine_at(_y)[0]; _low = _y < 960
    part('vertebra %d' % _i, METAL, (CHEST, PELVIS, min(1.0, max(0.0, (985 - _y) / 165.0))), (0, _y - 22, _z - 14), (38, _y + 20, _z + 14), h=0.6, centre=True, lod=1 if _i % 2 else 2)(vertebra(_y))
for _i, (_y, _k) in enumerate([(1207, 0.86), (1228, 0.80), (1248, 0.76)]):
    _z = spine_at(_y)[0]; part('neck bone %d' % _i, METAL, (CHEST, HEAD, 0.25 + 0.28 * _i), (0, _y - 20, _z - 14), (34, _y + 18, _z + 14), h=0.6, centre=True, lod=1)(vertebra(_y, _k, 8.0, 0.82))
for _i, (_a, _b) in enumerate(zip(VERT, VERT[1:])):   # the links that show between them
    _y = (_a - 17 + _b + 6.5) / 2 + 1.0; _z, _s = spine_at(_y)
    def _lk(p, y0=_y, z0=_z, s0=_s): q = into(p, frame((0, y0, z0 + 4.5), y=(0, 1, s0), z=(0, 0, -1))); return both(box(q, (5.4, 8, 3.2), 1.4), -box(q, (7, 0.6, 1), 0, (0, 0, 3.4)), 0.4)
    part('spine link %d' % _i, STEEL, (CHEST, PELVIS, min(1.0, max(0.0, (985 - _y) / 165.0))), (0, _y - 10, _z - 4), (8, _y + 10, _z + 14), h=0.6, centre=True, lod=1)(_lk)
@part('spine cord', DARK, (CHEST, PELVIS, 'y', 980, 830), (0, 800, -88), (20, 1010, -24), h=1.0, centre=True, dens=0.6)
def spine_cord(p):
    x, y, z = xyz(p); c = _SP(y) + 15.5; r = 11.5 + 1.2 * np.cos(y * 2 * math.pi / 9.0); d = np.hypot(np.abs(x), z - c) - r; return both(d, np.abs(y - 905) - 100, 1)

# ---------------------------------------------------------------- the neck ----------------------------------------------------------------
@part('neck base', DARK, CHEST, (0, 1112, -72), (76, 1172, 76), h=1.6, centre=True, dens=0.4)
def neck_base(p): x, y, z = xyz(p); x = np.abs(x); return both(both(both(poly(x, z, YOKE_IN) - 5, z - 46, 4), y - (1147 + 8 * ss(10, -40, z)) - 6 * ss(35, 62, x), 4), 1118 - y)
@part('neck core', DARK, (CHEST, HEAD, 'y', 1165, 1262), (0, 1130, -52), (36, 1272, 46), h=1.0, centre=True, dens=0.6)
def neck_core(p):
    x, y, z = xyz(p); t = ss(1150, 1262, y); c = -14 + 8 * t; r = 26 - 3 * t; d = loft(np.abs(x), z - c, r * 0.90, r * 0.90, r * 0.92, r * 1.12, 2.2) - 0.8 * np.cos(y * 2 * math.pi / 7.0); return both(d, np.abs(y - 1201) - 66, 2)
for _i, (_yt, _yb, _w) in enumerate([(1209, 1199, 18.6), (1200.5, 1190.5, 17.4), (1192, 1181.5, 16.0), (1183, 1173.5, 14.6), (1175, 1165.5, 12.6), (1166.5, 1155, 11.0)]):
    _c = 45.0 + 0.75 * _i
    def _thr(p, yt=_yt, yb=_yb, w=_w, c=_c, last=_i == 5):   # the throat's bands: each hangs over the next, sagging in the middle
        x, y, z = xyz(p); x = np.abs(x); u = x / w; sag = (0 if last else 4.2) * (1 - u * u); o = np.maximum(x - w - 0.10 * (y - yb), np.maximum(y - yt, yb - sag - y + 1.5)); f = c - 8.5 * (x / 18) ** 2 + 2.2 * (1 - ss(yb - 3, yt, y)); sl = (z - f) * 0.95; d = both(both(o, sl, 1.2), -(sl + 6), 0.8)
        return d - 0.35 * np.cos(x * 2 * math.pi / 2.6) * ss(0.5, 2, -o) if last else d
    part('throat %d' % _i, METAL if _i < 5 else STEEL, (CHEST, HEAD, 0.80 - 0.15 * _i), (0, _yb - 8, 24), (24, _yt + 3, 56), h=0.6, centre=True, lod=1)(_thr)
@part('throat frame', METAL, (CHEST, HEAD, 'y', 1160, 1225), (0, 1134, 20), (30, 1222, 66), h=0.7, centre=True)
def throat_frame(p):   # the two slim bars the bands hang between, and the block they stand on
    x, y, z = xyz(p); q = np.stack([np.abs(x), y, z], 1); d = rod(q, (13.2, 1156, 49), (21.5, 1218, 40), 1.9); d = join(d, rod(q, (15.2, 1160, 44), (23.5, 1218, 34), 1.5), 0.8); x = np.abs(x)
    return join(d, both(both(x - 13.5, np.abs(y - 1147.5) - 6.5, 1.5), np.abs(z - 53.5 + (y - 1147) * 0.55) - 7, 1.5), 1.0)
@part('neck piston', METAL, (CHEST, HEAD, 'y', 1165, 1240), (6, 1136, -2), (54, 1264, 62), h=0.6)
def neck_piston(p):
    a, b = vec(42, 1253, 13), vec(12.5, 1146, 50.5); l = np.linalg.norm(b - a); d = turned(p, a, b, [(6, 3.9), (33, 3.9), (33.4, 7.0), (35.5, 7.3), (38, 7.0), (38.4, 6.0), (79, 6.0), (79.4, 6.7), (82, 6.7), (82.4, 4.7), (l - 13, 4.7), (l - 12.5, 5.5), (l - 10.5, 5.5), (l - 10, 3.9), (l, 3.9)], 0.35)
    q = into(p, frame(a, z=(1, 0, -0.1), y=b - a)); return join(d, both(both(np.hypot(q[:, 0], q[:, 1]) - 7.8, np.abs(q[:, 2]) - 4.2, 1.2), 2.6 - np.hypot(np.hypot(q[:, 0], q[:, 1]), np.maximum(5.4 - np.abs(q[:, 2]), 0)), 0.5), 1.0)
@part('neck stay', METAL, (CHEST, HEAD, 'y', 1165, 1240), (26, 1158, -24), (70, 1274, 14), h=0.6, lod=1)
def neck_stay(p):   # a slimmer one behind it, with a cap like an acorn's
    a, b = vec(36.2, 1268.5, -11), vec(39.2, 1246, -8); d = turned(p, a, b, [(0, 2.6), (1.0, 4.6), (4.0, 6.5), (9.0, 7.0), (12.6, 6.6), (13.2, 4.6), (14.6, 4.6), (15.0, 5.5), (18.6, 5.5), (19.2, 4.3), (22, 4.3)], 0.5); d = join(d, tube(p, flowing([(39.0, 1248, -8.2), (41.4, 1230, -5.8), (43.8, 1208, -3), (46.6, 1193, -0.6), (49.8, 1183, 1.2)], 3), 4.0), 0.6)
    d = join(d, rod(p, (49.5, 1184, 1), (59, 1167, 6), 3.0), 1.0); q = into(p, frame((60, 1166, 6), z=(0.3, 0.2, 1), y=(0, 1, 0))); return join(d, both(np.hypot(q[:, 0], q[:, 1]) - 5.2, np.abs(q[:, 2]) - 2.6, 0.8), 0.8)
@part('neck plates', METAL, (CHEST, HEAD, 'y', 1165, 1252), (0, 1184, -48), (30, 1258, -4), h=0.7, centre=True, lod=1)
def neck_plates(p):   # the discs between the neck's bones, lying like slates
    x, y, z = xyz(p); x = np.abs(x); d = 1e9
    for y0, zb in ((1247, -18), (1237, -20), (1227, -23), (1217, -27.5), (1207, -32.5), (1196.5, -39)): m, l = (zb - 8.5) / 2, (-8.5 - zb) / 2 + 2; d = np.minimum(d, both(both(x - 25.5, np.abs(y - y0 + 0.16 * (z + 14)) - 4.15, 1.3), np.abs(z - m) - l, 3.0))
    return d
@part('neck hose', RUBBER, (CHEST, HEAD, 'y', 1168, 1252), (8, 1156, -14), (56, 1264, 24), h=0.7, lod=1)
def neck_hose(p): return tube(p, flowing([(22, 1262, 2), (24.5, 1236, 3), (29, 1212, 4.5), (36, 1190, 6), (46, 1166, 6)], 3), 7.4, 0.5, 2.7)
@part('neck braid', STEEL, (CHEST, HEAD, 'y', 1165, 1235), (18, 1146, -4), (74, 1236, 26), h=0.6, lod=1)
def neck_braid(p): return tube(p, flowing([(27.5, 1228, 9), (31, 1212, 10.5), (36.5, 1196, 11.5), (45, 1179, 11.5), (56, 1164, 10), (66, 1154, 7)], 3), 5.6, 0.4, 2.4)

# ---------------------------------------------------------------- the belly ----------------------------------------------------------------
BELLY = [   # each plate: its outline from ahead (half), how far ahead it stands at its top and foot, where its sides fold back and how much, how much of it goes with the hips
    ([(-20, 976), (24, 976), (20, 968), (14.5, 958.5), (-20, 958.5)], [0, 2, 3, 2, 0], (976, 109, 958, 109.5), 16, 0.45, 0.06),
    ([(-20, 948), (14.5, 948), (17.5, 950), (28, 967.5), (31, 967), (47, 942.5), (45.5, 939.5), (33, 930.5), (20.5, 915.5), (17.5, 914.5), (-20, 914.5)], [0, 2, 2, 2, 2, 2, 2, 7, 2, 2, 0], (948, 111.5, 914, 107.5), 17, 0.60, 0.30),
    ([(-20, 899), (14.5, 899), (17.5, 901), (34.5, 920.5), (38.5, 920.5), (50, 912), (50, 892), (46, 890), (37.5, 888.5), (30.5, 879), (22, 863.5), (18.5, 861.5), (10.5, 861.5), (8.5, 865.5), (-20, 865.5)], [0, 2, 2, 2, 3, 2, 3, 3, 4, 7, 2, 2, 1, 1, 0], (899, 106.5, 862, 101.5), 18, 0.80, 0.62),
    ([(-20, 847), (13.5, 847), (17, 849), (31, 866.5), (34.5, 866), (41, 858), (41, 836.5), (37.5, 834.5), (31, 830.5), (25, 818), (20, 806.5), (16, 804.8), (10.5, 804.8), (8.5, 810), (-20, 810)], [0, 2, 2, 2, 3, 3, 3, 3, 4, 7, 2, 2, 1, 1, 0], (847, 101.5, 805, 98.5), 17, 0.85, 0.90)]
def fold(x, c, k, r=5.0): return k * (np.sqrt((np.abs(x) - c) ** 2 + r * r) + np.abs(x) - c) * 0.5   # (flat in the middle, folding back at c)
for _i, (_o, _r, _z, _c, _k, _t) in enumerate(BELLY):
    _P = soft(_o, _r); _ya = min(q[1] for q in _o); _yb = max(q[1] for q in _o)
    def _bp(p, P=_P, z=_z, c=_c, k=_k):
        x, y, zz = xyz(p); m = (z[1] - z[3]) / (z[0] - z[2]); s = (zz - (z[3] + (y - z[2]) * m - fold(x, c, k))) * 0.86; o = poly(np.abs(x), y, P); s = s + 0.9 * ss(-3.6, -2.4, o) * 0 + 0.9 * (1 - ss(1.6, 2.6, -o)); e = both(o, s, 1.5); return both(e, -(s + 7.0), 1.2)
    part('belly %d' % (_i + 1), METAL, (CHEST, PELVIS, _t), (0, _ya - 4, 60), (56, _yb + 4, 120), h=0.6, centre=True)(_bp)
for _i, (_y, _z, _w) in enumerate([(906.5, 102.5, 12.5), (854.0, 97.5, 11.5), (953.5, 106.0, 15.0)]):   # the ribbed hinges that show between them
    def _hg_(p, y0=_y, z0=_z, w0=_w):
        x, y, z = xyz(p); x = np.abs(x); d = both(both(np.abs(y - y0) - 7.5, z - z0 - 0.32 * np.cos(x * 2 * math.pi / 5.2) * ss(w0 - 1.5, w0 - 4, x), 1.0), both(x - w0, z0 - 9 - z), 0.8); return join(d, both(np.hypot(y - y0 - 1.5, z - z0 + 7) - 5.5, x - w0 - 3.5, 0.8), 0.6)
    part('belly hinge %d' % _i, METAL, (CHEST, PELVIS, [0.46, 0.76, 0.18][_i]), (0, _y - 10, _z - 18), (22, _y + 10, _z + 3), h=0.6, centre=True, lod=1)(_hg_)
@part('belly core', DARK, (CHEST, PELVIS, 'y', 960, 815), (0, 790, -8), (40, 985, 96), h=1.4, centre=True, dens=0.5)
def belly_core(p):
    x, y, z = xyz(p); x = np.abs(x); w = 27 + 8 * ss(860, 950, y); d = loft(x, z - 52, w, w, 32, 36, 2.4) - 1.1 * np.cos(y * 2 * math.pi / 13.0); return both(d, np.abs(y - 888) - 92, 3)
@part('waist hoses', RUBBER, (CHEST, PELVIS, 'y', 940, 830), (26, 800, -52), (74, 966, 92), h=0.9, dens=0.7)
def waist_hoses(p):
    d = tube(p, flowing([(64, 962, 74), (57, 915, 84), (49, 880, 86), (42, 848, 84), (39, 808, 74)], 3), 1.9); d = np.minimum(d, tube(p, flowing([(58, 962, 66), (56, 920, 72), (52, 885, 72), (50, 850, 64), (54, 815, 50)], 3), 2.2)); d = np.minimum(d, tube(p, flowing([(47, 962, 80), (45, 925, 84), (41, 885, 88), (34, 850, 84), (30, 806, 78)], 3), 1.6))
    d = np.minimum(d, tube(p, flowing([(33, 962, -20), (43, 915, -16), (48, 880, -18), (41, 850, -30), (37, 808, -42)], 3), 4.2, 0.4, 3.6)); return np.minimum(d, tube(p, flowing([(52, 962, -16), (58, 920, -12), (54, 885, -14), (47, 855, -24), (44, 808, -34)], 3), 3.6, 0.4, 3.6))
@part('waist core', DARK, (CHEST, PELVIS, 'y', 950, 825), (0, 796, -62), (62, 962, 34), h=1.8, centre=True, dens=0.4)
def waist_core(p): x, y, z = xyz(p); w = 37 - 6 * np.exp(-((y - 872) / 34) ** 2); return both(loft(np.abs(x), z + 14, w, w, 30, 32, 2.6) - 0.8 * np.cos(y * 2 * math.pi / 11.0), np.abs(y - 880) - 78, 3)
@part('waist piston', METAL, (CHEST, PELVIS, 'y', 900, 860), (56, 818, 44), (94, 946, 88), h=0.6)
def waist_piston(p):   # ahead: a cylinder under the ribs, its rod down to the hips
    a, b = vec(80, 940, 56), vec(70, 833, 73); l = np.linalg.norm(b - a); d = turned(p, a, b, [(0, 9.2), (52, 9.2), (52.5, 10.6), (57.5, 10.6), (58, 9.4), (59.5, 9.4), (60, 6.2), (l, 6.2)], 0.4); q = into(p, frame(b, z=(1, 0, 0.35), y=a - b)); r = np.hypot(q[:, 0], q[:, 1])
    return join(d, both(both(r - 9.6, np.abs(q[:, 2]) - 7.0, 1.6), 3.4 - np.hypot(r, np.maximum(8.6 - np.abs(q[:, 2]), 0)), 0.6), 1.2)
@part('waist piston behind', METAL, (CHEST, PELVIS, 'y', 890, 850), (28, 824, -62), (92, 930, -10), h=0.6)
def waist_piston_behind(p):
    a, b = vec(44, 916, -45), vec(79, 836, -25); l = np.linalg.norm(b - a); d = turned(p, a, b, [(-4, 6), (-3, 8.6), (3, 8.6), (3.6, 9.8), (7, 9.8), (7.6, 8.8), (52, 8.8), (52.5, 10.0), (57, 10.0), (57.5, 5.4), (l - 9, 5.4), (l - 8.5, 7.6), (l - 5, 7.6), (l - 4.5, 6), (l + 4, 6)], 0.4); return d
@part('loin plates', METAL, (CHEST, PELVIS, 0.30), (8, 866, -76), (60, 968, -26), h=0.8)
def loin_plates(p):   # a plate at each side of the backbone, which the pistons hang on
    x, y, z = xyz(p); o = poly(x, y, soft([(12, 962), (34, 956), (39, 938), (52, 922), (50, 906), (36, 896), (27, 872), (12, 872)], [1, 4, 4, 4, 4, 6, 3, 1])); c = -52 + 0.16 * (962 - y) + 0.10 * (x - 12); d = both(o, np.abs(z - c) - 3.6, 1.4); return cut(d, both(np.hypot(x - 41, y - 916) - 3.2, c - 2 - z), 0.5)

# ---------------------------------------------------------------- the pelvis ----------------------------------------------------------------
_PV = curves([   # y, half its width, ahead, behind, square ahead, behind
    (650, 14, 20, 24, 2.0, 2.0), (668, 26, 44, 47, 2.1, 2.1), (685, 44, 66, 61, 2.2, 2.2), (705, 64, 83, 73, 2.3, 2.3), (725, 82, 95, 80.5, 2.35, 2.35), (745, 95, 102.5, 84, 2.4, 2.4), (765, 105, 105.5, 83.5, 2.45, 2.4), (785, 112, 104, 79, 2.5, 2.4), (805, 116, 98.5, 71, 2.5, 2.4), (822, 114, 91, 63, 2.5, 2.35), (838, 108, 82, 54, 2.45, 2.3), (856, 98, 70, 44, 2.4, 2.2)], 8.0)
def pelvis(p):
    x, y, z = xyz(p); x = np.abs(x); w, f, b, nf, nb_ = [c(y) for c in _PV]; d = loft(x, z, w, w, b, f, nf, nb_)
    return d + 5.0 * np.exp(-(x / 11.0) ** 2) * ss(-20, -52, z) * ss(765, 715, y)   # (behind, a soft hollow down its middle)
PF = np.concatenate([flowing([(-40, 666), (0, 666), (13, 667), (20.5, 673), (27.5, 690), (33, 715), (41, 737), (56, 757.5), (75, 776.5), (94, 791.5), (111, 801), (130, 806)], 2), [(130, 842)], flowing([(103, 841.5), (94, 841.5), (87.5, 837.5), (75, 823), (56, 805.5), (41, 785.5), (32, 775.5), (18, 768.5), (0, 767), (-40, 767)], 2)])
PB = np.concatenate([flowing([(-40, 666), (0, 666), (13, 667.5), (22, 673), (36, 685), (51, 697), (57, 708), (64, 728), (71, 750), (80, 774), (93, 792), (110, 801.5), (130, 806)], 2), [(130, 840)], soft([(103, 840), (91, 839), (70, 831), (50, 818.5), (46.5, 809.5), (31, 798.5), (20.5, 790), (13.5, 773), (-40, 772)], [4, 4, 6, 3, 3, 4, 5, 4, 0])])
def legholes(p, grow=0.0):
    """outside the white: below 0 where the pelvis's own shell is"""
    x, y, z = xyz(p); return side_by_side(z, poly(np.abs(x), y, PF), poly(np.abs(x), y, PB), 26.0) - grow
@part('pelvis shell', WHITE, PELVIS, (0, 656, -92), (123, 848, 113), h=1.0, centre=True)
def pelvis_shell(p): d = pelvis(p); e = both(d, legholes(p), 2.4); return both(e, -(d + 6.0), 1.2)
@part('pelvis rim', METAL, PELVIS, (0, 660, -88), (120, 848, 110), h=1.0, centre=True)
def pelvis_rim(p):   # the dark lip inside the leg's opening, and the plates that close its top ahead and behind
    x, y, z = xyz(p); x = np.abs(x); d = pelvis(p) + 2.2
    lf = np.concatenate([flowing([(0, 690), (24, 682), (26.5, 668), (36, 690), (42, 714), (50, 731), (65, 748), (83, 766), (100, 780), (112, 790), (130, 796)], 2), [(130, 815), (90, 806), (60, 782), (40, 760), (24, 720), (12, 690)]])
    lb = np.concatenate([flowing([(20, 668), (34, 675), (56, 688), (66, 704), (74, 724), (81, 746), (90, 766), (102, 781), (114, 790), (130, 796)], 2), [(130, 815), (90, 806), (70, 775), (58, 740), (46, 706), (20, 684)]])
    e = both(both(d, side_by_side(z, poly(x, y, lf), poly(x, y, lb), 26.0), 1.8), -(d + 8.0), 1.6)
    tf = np.concatenate([[(-40, 798), (28, 798)], flowing([(28, 798), (45, 804), (62, 813), (78, 826), (92, 842)], 2)[1:], [(100, 838), (82, 815), (60, 795), (40, 772), (18, 758), (-40, 756)]]); tb = np.concatenate([soft([(-40, 806.5), (9, 806.5), (18, 818.5), (24, 822), (32, 822.5)], [0, 2, 3, 3, 0]), flowing([(32, 822.5), (50, 829), (70, 838), (92, 844)], 2)[1:], [(100, 832), (75, 822), (52, 805), (30, 785), (18, 760), (-40, 758)]])
    o = side_by_side(z, poly(x, y, tf), poly(x, y, tb), 20.0); g = both(both(d - 0.9 + 1.2 * ss(20, -20, z) + 0.8 * (1 - ss(1.6, 2.6, -o)), o, 1.4), -(d + 7.0), 1.2); return np.minimum(e, g)
@part('pelvis plate', METAL, PELVIS, (0, 764, -96), (46, 828, -52), h=0.7, centre=True)
def pelvis_plate(p):   # behind, the three-cornered plate the backbone stands on
    x, y, z = xyz(p); x = np.abs(x); d = pelvis(p) - 1.6; o = soft([(-20, 806.5), (9.5, 806.5), (18, 818.5), (24.5, 822), (32, 821), (38.5, 814), (38, 805), (29, 798), (19.5, 789), (12.5, 772.5), (-20, 771.5)], [0, 2, 3, 3, 4, 4, 4, 4, 5, 3, 0]); e = both(both(d, poly(x, y, o), 1.8), -(d + 9), 1.0)
    n = np.asarray(slope_at(pelvis, (25, 810, -66)), F); return join(e, both(both(np.hypot(x - 25.5, y - 810) - 6.4, d - 1.4), -(d + 4), 0.7), 0.8)
@part('pelvis core', DARK, PELVIS, (0, 664, -72), (70, 838, 92), h=1.6, centre=True, dens=0.5)
def pelvis_core(p): x, y, z = xyz(p); d = pelvis(p) + 11.0; d = both(d, np.abs(x) - 58, 6); d = both(d, y - 800, 6); return d
