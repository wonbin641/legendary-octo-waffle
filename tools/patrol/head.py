"""머리: 두개골과 얼굴(사진에서 읽은 옆선과 얼굴의 점 229개로 빚은 한 겉면), 눈, 귀의 원판, 옆 판, 턱판, 뒤통수 아래 판."""
from parts import *
from legs import wheel
import os
C = vec(0, 1316, 26)   # the skull's middle: everything is so far from here in its direction
_Y = [1210, 1212, 1214, 1216, 1218, 1220, 1224, 1228, 1230, 1232, 1234, 1236, 1238, 1240, 1242, 1244, 1246, 1248, 1250, 1252, 1254, 1256, 1258, 1260, 1262, 1264, 1266, 1268, 1270, 1272, 1274, 1276, 1278, 1280, 1284, 1288, 1292, 1296, 1300, 1304, 1308, 1312, 1316, 1320, 1324, 1328, 1332, 1336, 1340, 1344, 1348, 1352]
_Z = [97.9, 100.4, 101.9, 103.1, 103.7, 104.0, 103.7, 103.4, 103.5, 104.3, 106.7, 108.7, 109.2, 108.9, 108.4, 109.5, 111.4, 112.5, 112.4, 111.7, 111.4, 111.3, 111.2, 112.0, 116.8, 121.7, 124.1, 125.0, 125.3, 125.0, 124.5, 123.4, 122.2, 121.0, 118.7, 116.5, 114.5, 112.7, 111.5, 110.9, 111.4, 112.1, 112.6, 112.8, 112.7, 112.3, 111.7, 111.0, 110.2, 109.3, 108.1, 106.7]   # the face's own line, from the side
_FRONT = [(35, 1234.5), (46, 1227.5), (58, 1220.5), (68, 1215), (77, 1210), (89, 1207.6), (97.5, 1210), (101.5, 1216), (102.5, 1226), (104, 1240), (106.5, 1256), (108.5, 1272), (110, 1290), (111, 1304), (112.3, 1320), (111.6, 1332), (109.7, 1342), (106, 1354), (102.2, 1362), (96.8, 1370), (89.1, 1378), (84.1, 1382), (78.2, 1386), (70.9, 1390), (61.6, 1394), (47.8, 1398), (36, 1399.8), (26, 1400.4)]
_BACK = [(26, 1400.4), (12, 1400), (-1.4, 1398), (-13.8, 1394), (-21.7, 1390), (-27.6, 1386), (-36.5, 1378), (-43.3, 1370), (-50.3, 1358), (-54.4, 1346), (-56.5, 1334), (-57.1, 1324), (-56.5, 1314), (-54.4, 1303), (-50, 1294), (-44, 1285), (-36.5, 1275.5), (-28, 1267), (-17, 1257), (-4, 1247), (10, 1240.5), (26, 1236.5), (35, 1234.5)]
_SIDE = [(0, 1400.4), (10.5, 1399.9), (20.1, 1398), (30.4, 1394), (37.4, 1390), (42.6, 1386), (50.5, 1378), (55.9, 1370), (59.4, 1360), (61.4, 1350), (62.6, 1340), (63.0, 1330), (62.6, 1318), (61.9, 1304), (60.7, 1290), (58.4, 1278), (55.4, 1264), (52.2, 1252), (47, 1243), (38, 1238), (24, 1236.6), (0, 1236.5)]
SEEN = [(57, 1283.6, 56.5), (54, 1277.8, 63), (48.7, 1268.6, 68.6), (43.4, 1258.6, 72.8), (38.6, 1247.5, 75.8), (32.6, 1237, 80.6), (28.5, 1228.5, 84), (54.5, 1274, 53), (50.2, 1266, 56.3), (45.6, 1257, 62.3), (39.8, 1248.2, 70.2), (54.8, 1361, 52.5), (54.2, 1354, 60), (53.5, 1344, 66.8), (54.2, 1336, 69.3), (56.5, 1327.5, 66.5), (59, 1319.5, 59.5), (60.5, 1313.5, 52), (57.6, 1290, 45)]   # places on the head that the front and the side picture both show: the seam of the jaw plate, the notch, the edge of the temple plate
def _polar(pts, col, wrap=False):   # points in one plane through the middle, as how far they stand at each angle
    P = np.array(pts, float); a = np.degrees(np.arctan2(P[:, 1] - C[1], P[:, 0] - (C[2] if col else 0))); r = np.hypot(P[:, 1] - C[1], P[:, 0] - (C[2] if col else 0)); return a, r
_fa, _fr = _polar(_FRONT, 1); _ba, _br = _polar(_BACK, 1); _ba = np.where(_ba < 0, _ba + 360, _ba); _sa, _sr = _polar(_SIDE, 0)
_o = np.argsort(_fa); _FC = Curve(np.stack([_fa, _fr], 1)[_o], 2.0, 0.25); _BC = Curve(np.stack([180 - _ba, _br], 1), 2.0, 0.25); _SC = Curve(np.stack([_sa, _sr], 1), 2.0, 0.25)
def _base(e, az):   # e: up, az: round from ahead (degrees)
    a = np.radians(az); f = np.where(np.cos(a) >= 0, _FC(e), _BC(e)); s = _SC(e); n = 2.0 + 0.06 * np.clip(np.cos(np.radians(e)), 0, 1) ** 1.5; k = np.clip(np.cos(np.radians(e)), 0, 1); g = ((np.abs(np.cos(a)) / f) ** n + (np.abs(np.sin(a)) / s) ** n) ** (-1 / n); return g
def _dir(q): r = np.linalg.norm(q, axis=1); return q / r[:, None], r
def _ea(d): return np.degrees(np.arcsin(np.clip(d[:, 1], -1, 1))), np.degrees(np.arctan2(d[:, 0], d[:, 2]))
EYE = flowing([(16.2, 1301.2), (17.6, 1302.8), (20.6, 1306.0), (25.0, 1308.7), (30.0, 1309.4), (34.8, 1308.4), (38.0, 1306.4), (40.0, 1304.6), (41.0, 1303.6), (39.0, 1301.9), (36.4, 1300.5), (33.0, 1299.4), (28.5, 1298.9), (24.0, 1299.2), (19.6, 1300.1)], 0.8, closed=True)
def _face():
    """how far the skin stands from the skull's middle, for each direction: up 0.5 degrees a row, round 0.5 a column (one half)"""
    from scipy.interpolate import RBFInterpolator
    from scipy.ndimage import gaussian_filter
    H = np.loadtxt(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'face.csv'), delimiter=',', comments='#'); x, y, z = H.T; nose = (x < 17) & (y > 1258) & (y < 1303); lips = (x < 22) & (y > 1234) & (y < 1253); eyes = poly(x.astype(F), y.astype(F), EYE) < 1.2; brow = (y > 1327) & (x < 50)
    H = H[~(nose | lips | eyes | brow | (x < 0.6))]; mid = np.array([(0, a, b) for a, b in zip(_Y, _Z) if a <= 1232 or 1254 <= a <= 1259 or a >= 1306] + [(0, 1234, 103.6), (0, 1238, 103.9), (0, 1242, 105.4), (0, 1246, 107.6), (0, 1250, 109.6), (0, 1264, 109.8), (0, 1270, 107.4), (0, 1277, 105.8), (0, 1284, 105.2), (0, 1291, 105.6), (0, 1298, 107.2)]); seen = np.array(SEEN); H = H[(np.linalg.norm(H[:, None] - seen[None], axis=2).min(1) > 9)]; H = np.concatenate([H, seen]); pts = np.concatenate([H, H * [-1, 1, 1], mid]) - C   # (nose, lips and lids are shapes of their own, below)
    d, r = _dir(pts); e, a = _ea(d); res = r - _base(e, a); sm = np.concatenate([np.tile(np.where(np.arange(len(H)) >= len(H) - len(seen), 2e-3, 1.2e-2), 2), np.full(len(mid), 6e-4)])
    A = []   # beyond the face: the skull as it is
    for e0 in range(-85, 90, 9):
        for a0 in np.arange(0, 360, 9 / max(0.12, math.cos(math.radians(e0)))):
            q = (a0 + 180) % 360 - 180
            if abs(q) > 80 or e0 > 44 or (abs(q) > 60 and e0 > 30): A.append((math.cos(math.radians(e0)) * math.sin(math.radians(q)), math.sin(math.radians(e0)), math.cos(math.radians(e0)) * math.cos(math.radians(q))))
    A = np.array(A); f = RBFInterpolator(np.concatenate([d, A]), np.concatenate([res, np.zeros(len(A))]), smoothing=np.concatenate([sm, np.full(len(A), 3e-3)]) * 0.02, kernel='thin_plate_spline')
    E, Z = np.meshgrid(np.arange(-90, 90.1, 0.5), np.arange(-4, 184.1, 0.5), indexing='ij'); e, a = E.ravel(), Z.ravel(); q = np.stack([np.cos(np.radians(e)) * np.sin(np.radians(a)), np.sin(np.radians(e)), np.cos(np.radians(e)) * np.cos(np.radians(a))], 1)
    near = (np.abs(a) < 100) & (e < 56); v = np.zeros(len(e)); v[near] = f(q[near]); v *= ss(100, 88, np.abs(a)) * ss(56, 40, e); R = (_base(e, a) + v).reshape(E.shape); R[:6] = R[6].mean(); R[-10:] = R[-10].mean(); R = gaussian_filter(R, 1.6, mode='nearest')
    ge = np.gradient(R, np.radians(0.5), axis=0); ga = np.gradient(R, np.radians(0.5), axis=1) / np.maximum(np.cos(np.radians(E)), 0.05); return R.astype(F), np.sqrt(1 + gaussian_filter((ge ** 2 + ga ** 2 * (np.abs(E) < 84)) / R ** 2, 1.5)).astype(F)
def _kept():   # (worked out once, then read from beside the parts' own files)
    import hashlib, tempfile
    src = open(__file__).read(); src = src[:src.index('def _kept')] + open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'face.csv')).read(); f = os.path.join(tempfile.gettempdir(), 'patrol_face_%s.npz' % hashlib.md5(src.encode()).hexdigest()[:12])
    if not os.path.exists(f): R, G = _face(); np.savez(f + '.%d.npz' % os.getpid(), R=R, G=G); os.replace(f + '.%d.npz' % os.getpid(), f)
    d = np.load(f); return d['R'], d['G']
_R, _G = _kept()
def head(p):
    """how far outside the head's skin (before any opening is cut)"""
    from scipy.ndimage import map_coordinates
    q = p - np.asarray(C, F); r = np.sqrt((q * q).sum(1)) + 1e-6; e = np.degrees(np.arcsin(np.clip(q[:, 1] / r, -1, 1))); a = np.abs(np.degrees(np.arctan2(q[:, 0], q[:, 2]))); c = np.stack([(e + 90) * 2, (a + 4) * 2]); return ((r - map_coordinates(_R, c, order=3, mode='nearest')) / map_coordinates(_G, c, order=1, mode='nearest')).astype(F)

# ---------------------------------------------------------------- what is cut and drawn on it ----------------------------------------------------------------
EC, ER = vec(28.2, 1303.6, 84.0), 14.2   # the eyeball
EAR = (1300.7, 16.6)
SPL = np.concatenate([flowing([(-20, 1321.5), (-26.5, 1330.5), (-29.6, 1337.5), (-28.2, 1345), (-22.5, 1356), (-12.5, 1365), (0, 1370.6), (12, 1372.8), (25, 1372.8), (38, 1369.4), (50, 1363), (60, 1353.8), (66.8, 1344), (69.3, 1336), (66.5, 1327.5), (59.5, 1319.5), (52, 1313.5), (44, 1310.5)], 1.5), [(16, 1300), (-13, 1315)]])
NOTCH = soft([(52.2, 1279.2), (55.5, 1281.6), (63.5, 1279.4), (70, 1269.5), (74.3, 1259), (76.6, 1246.6), (70.2, 1248.2), (62.3, 1257), (56.3, 1266), (53, 1274)], [2, 2, 6, 8, 8, 1.5, 3, 8, 8, 4])
JAW = np.concatenate([flowing([(44, 1288.6), (50, 1286.6), (56.5, 1283.6), (63, 1277.8), (68.6, 1268.6), (72.8, 1258.6), (75.8, 1247.5), (80.6, 1237), (84, 1228.5), (83, 1221.5), (77, 1216.6), (70, 1213)], 1.5), [(66, 1190), (20, 1190), (20, 1292)]])
LOW = np.concatenate([[(170, 1430), (170, 1185), (74, 1185)], flowing([(66, 1210), (60, 1219.5), (54, 1222.3), (46, 1227.4), (38.5, 1233.6), (33.6, 1243), (30, 1256), (27, 1271)], 2), [(16.6, 1291), (-10, 1289)], soft([(-13, 1284), (-17, 1281.6), (-30, 1283.6), (-40, 1288), (-46.5, 1295), (-54, 1301)], 2), [(-100, 1303), (-100, 1430)]])   # the white's lower edge, from the side
LOWB = np.concatenate([[(-90, 1304.2), (0, 1304.2)], soft([(20, 1304.2), (25, 1300.5), (28, 1291), (32, 1287.4), (42, 1283.4), (50.5, 1279.8), (54.5, 1282), (62, 1292)], [6, 5, 5, 4, 4, 4, 3, 0]), [(90, 1292), (90, 1430), (-90, 1430)]])   # and from behind
def _depth():   # the face as the pictures show it: how far ahead it is, 4 dots a px, from the middle outward and from Y 1352 down; and how deep inside the face's edge each dot lies
    import cv2; from scipy.ndimage import gaussian_filter; here = os.path.dirname(os.path.abspath(__file__)); D = cv2.imread(os.path.join(here, 'face.png'), cv2.IMREAD_UNCHANGED).astype(F) / 65535 * 100 + 30; I = cv2.imread(os.path.join(here, 'face_in.png'), cv2.IMREAD_UNCHANGED).astype(F) / 255 * 20
    M = np.concatenate([D[:, 12:0:-1], D], 1); gy, gx = np.gradient(M, 0.25); g = np.sqrt(1 + gaussian_filter(gx * gx + gy * gy, 2.0))[:, 12:]; return D, g.astype(F), I
_DEPTH, _STEEP, _INSIDE = _depth()
def skinof(p):
    """the face with its nose, lips and lids"""
    from scipy.ndimage import map_coordinates
    x, y, z = xyz(p); u = np.abs(x); d = head(p); near = (z > 48) & (u < 60) & (y > 1206) & (y < 1345) & (np.abs(d) < 30)
    if not near.any(): return d
    x, y, z = u[near], y[near], z[near]; c = np.stack([(1352 - y) * 4, x * 4]); f = (z - map_coordinates(_DEPTH, c, order=3, mode='nearest')) / map_coordinates(_STEEP, c, order=1, mode='nearest'); w = ss(2.5, 13.0, map_coordinates(_INSIDE, c, order=1, mode='nearest')) * ss(1340, 1322, y) * ss(48, 58, z) * ss(50, 38, x); e = (d[near] * (1 - w) + f * w).astype(F); q = np.stack([x, y, z], 1)
    o = poly(x, y, EYE); m = melt(e, ball(q, EC, ER) - 0.9, 3.0); e = e + (m - e) * ss(8.0, 1.0, o) * ss(66, 78, z)   # the lids lie close round the ball of the eye
    c = np.interp(x, [0, 3, 8, 14, 22], [1245.7, 1245.5, 1245.1, 1244.9, 1244.7]).astype(F); l = np.abs(y - c); k = ss(80, 88, z); t = np.interp(x, [0, 2.5, 5.5, 11, 16, 21], [1250.8, 1251.3, 1251.8, 1249.8, 1247.2, 1244.8]).astype(F)
    up = np.exp(-((y - (t + c) / 2 - 0.6) / np.maximum((t - c) * 0.42, 0.6)) ** 2) * ss(20, 13, x); lo = np.exp(-((y - c + 3.4) / 2.6) ** 2) * ss(18, 8, x); e = e - (0.6 * up + 0.8 * lo) * k   # the lips' own fullness
    e = e + (1.3 * np.exp(-(l / 0.7) ** 2) + 0.6 * np.exp(-(l / 1.6) ** 2)) * ss(22, 19, x) * k; e = cut(e, egg(into(q, frame((7.2, 1266.6, 116.0), y=(0.06, 1, 0.25), z=(-0.22, -0.30, 1))), (0, 0, 0), (2.2, 1.5, 3.4)), 1.2); d[near] = e; return d   # the line between them; the nostrils
def eyehole(p): x, y, z = xyz(p); return both(poly(np.abs(x), y, EYE), 60 - z)
def earhole(p, r=32.0): x, y, z = xyz(p); return both(np.hypot(y - EAR[0], z - EAR[1]) - r, 34 - np.abs(x))
def lowedge(p): x, y, z = xyz(p); return side_by_side(z, poly(z, y, LOW), poly(np.abs(x), y, LOWB), -14.0, 6.0)
def side_by_side(z, a, b, c, w): t = ss(c - w, c + w, z); return a * t + b * (1 - t)

# ---------------------------------------------------------------- the pieces ----------------------------------------------------------------
@part('face', WHITE, HEAD, (0, 1202, -62), (66, 1404, 130), h=0.62, centre=True, dens=1.25)
def face(p):   # skull and mask in one, the ear's wheel, the side plate and the jaw plates left out
    x, y, z = xyz(p); d = skinof(p); e = both(d, lowedge(p), 2.0); e = cut(e, both(poly(z, y, SPL), 30 - np.abs(x)), 1.1); e = cut(e, earhole(p), 1.2); e = cut(e, both(poly(z, y, JAW), 14 - np.abs(x)), 0.9); e = cut(e, eyehole(p), 0.55); return both(e, -(d + 5.5), 1.0)
@part('jaw plate', WHITE, HEAD, (16, 1206, 18), (66, 1296, 92), h=0.7)
def jaw_plate(p):
    x, y, z = xyz(p); d = head(p) - 0.7; e = both(both(d, poly(z, y, JAW) + 0.9, 1.1), lowedge(p), 1.8); e = cut(e, earhole(p), 1.2); e = both(e, 16.5 - np.abs(x), 1.0); e = cut(e, both(poly(z, y, NOTCH), -(d + 9)), 1.0); return both(e, -(d + 5.5), 1.0)
@part('jaw notch', METAL, HEAD, (22, 1240, 44), (62, 1286, 80), h=0.7)
def jaw_notch(p): x, y, z = xyz(p); d = head(p) + 2.4; e = both(both(d, poly(z, y, NOTCH) - 1.4, 0.6), 20 - np.abs(x)); e = join(e, both(np.hypot(z - 65, y - 1265) - 4.0, d - 0.8, 0.7), 1.0); return both(e, -(d + 4))
@part('temple plate', METAL, HEAD, (30, 1304, -34), (68, 1378, 74), h=0.7)
def temple_plate(p):   # the dark plate over the ear, with a fine line of its own running through it
    x, y, z = xyz(p); d = head(p) + 0.3; e = both(d, poly(z, y, SPL) + 0.8, 1.1); e = cut(e, earhole(p, 31.8), 1.0); s = line(z, y, np.array([(0, 1371), (1.5, 1362.5), (3.4, 1357), (5.2, 1348.2), (13, 1346.8), (20.5, 1344.5), (23.5, 1339), (23.5, 1331)])); e = cut(e, both(s - 0.55, -(d + 0.9)), 0.25)
    for a, b in ((-23, 1336.7), (61.2, 1337.2)): r = np.hypot(z - a, y - b); e = cut(e, both(r - 2.6, -(d + 1.6)), 0.5)
    return both(e, -(d + 5))
@part('ear wheel', METAL, HEAD, (40, 1266, -18), (74, 1336, 52), h=0.55)
def ear_wheel(p): return turned(p, (46, EAR[0], EAR[1]), (72, EAR[0], EAR[1]), [(0, 30.4), (14.2, 31.0), (16.6, 30.6), (18.0, 29.2), (18.2, 27.6), (17.7, 27.2), (18.0, 26.7), (20.0, 24.8), (19.6, 24.3), (20.0, 23.8), (21.6, 21.6), (21.4, 20.6), (17.8, 20.0), (17.6, 17.8), (21.6, 17.3), (22.9, 16.2), (23.1, 14.8), (22.3, 14.2), (20.2, 13.8), (20.2, 12.5), (22.7, 12.1), (23.4, 11.3), (23.2, 10.6), (22.0, 10.2), (21.9, 0)], 0.3)
@part('ear collar', METAL, HEAD, (30, 1254, -24), (60, 1300, 56), h=0.8, lod=1)
def ear_collar(p):   # a second rim below it, inside the jaw
    d = turned(p, (34, 1296, 17), (58, 1296, 17), [(0, 34), (13, 35.6), (15, 35.2), (15.6, 33.4), (17.4, 32.6), (18, 30), (22, 28)], 0.4); x, y, z = xyz(p); return both(d, y - 1290, 1.0)
@part('nape plate', METAL, HEAD, (0, 1256, -58), (62, 1308, 6), h=0.8, centre=True)
def nape_plate(p):   # the dark plate under the back of the skull
    x, y, z = xyz(p); u = np.abs(x); d = head(p) + 1.6; o = np.concatenate([[(-90, 1310), (-90, 1275.5), (0, 1275.5)], soft([(19.5, 1275), (24.5, 1267), (30.5, 1264.6), (37.5, 1266.8), (45, 1272.5), (50, 1282)], [4, 4, 5, 5, 4, 0]), [(64, 1290), (64, 1310)]]); e = both(both(d, poly(u, y, o), 1.6), z - 2, 1.0)
    e = cut(e, both(both(np.abs(y - 1297.5) - 0.7, u - 20), -(d + 1.2)), 0.4); return both(e, -(d + 6), 1.2)
@part('head core', DARK, HEAD, (0, 1212, -52), (58, 1392, 104), h=1.8, centre=True, dens=0.35)
def head_core(p): x, y, z = xyz(p); d = head(p) + 7.5; e = both(d, np.maximum(1262 - y - 40 * ss(20, 60, z), -1e3), 5); return cut(e, ball(np.stack([np.abs(x), y, z], 1), EC, ER + 1.0), 0.5)
@part('jaw under', METAL, HEAD, (0, 1204, 20), (50, 1246, 92), h=1.0, centre=True, dens=0.6)
def jaw_under(p):   # between the jaws, below
    x, y, z = xyz(p); d = head(p) + 3.0; e = both(both(d, np.abs(x) - 44, 2), both(z - 76, 24 - z, 2), 3); return both(e, -(d + 5), 1.5)
@part('eye', GLOW, HEAD, EC - ER - 1, EC + ER + 1, h=0.5, dens=1.6)
def eye(p): return both(ball(p, EC, ER), EC[2] + 2 - p[:, 2], 1.0)
