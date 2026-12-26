"""손에 든 것: 공군 병사의 소총, 공수부대원의 소총·기관총·저격총. 겉모습만 눈대중으로 지은 소품입니다(속은 비었고 치수를 잰 것도 아님).

틀: 오른손이 쥔 손잡이의 가운데가 원점, x 왼쪽, y 위, z 총구 쪽. 왼손이 받치는 자리(look.HOLD)는 넷이 모두 같습니다.
지은 것은 (조각, 재질, 이름)의 목록이고, suit.py가 병사의 GUN 뼈에 답니다."""
import math
import look as pose
import numpy as np
from kit import *


def side(pts, w, r=0.004, holes=(), b=0.002):
    """옆모습(z, y)의 점들을 폭 w로."""
    p = prism(round2([(z, y) for z, y in pts], r, 2), w, [round2(h, min(r, 0.004), 2) for h in holes], b=b, axis='z')
    return p.mat3(np.array([[0, 0, 1.0], [0, 1.0, 0], [1.0, 0, 0]]))      # (판의 가로가 z, 세로가 y, 두께가 x로)


def rod(a, b, r, n=14, bev=0.0006):
    a, b = np.array(a, float), np.array(b, float)
    return cyl(r, float(np.linalg.norm(b - a)), 'z', bev, n).mat3(look_at(b - a)).at(*((a + b) / 2))


def look_at(d):
    d = np.asarray(d, float) / np.linalg.norm(d)
    x = np.cross([0, 1.0, 0], d)
    x = x / np.linalg.norm(x) if np.linalg.norm(x) > 1e-6 else np.array([1.0, 0, 0])
    return np.stack([x, np.cross(d, x), d], 1)


def grip(o, mat, w=0.030):
    h = pose.haft()                                          # 손잡이가 기운 쪽(위)
    s = [(z * 1.0, y) for z, y in ((-0.020, -0.062), (0.017, -0.064), (0.019, 0.046), (-0.023, 0.046))]
    p = side(s, w, 0.009, b=0.004)
    a = math.degrees(math.atan2(h[2], h[1]))
    o.append((p.rot('x', a), mat, 'grip'))


def guard(o, mat, z0=0.022, z1=0.090, y=0.040, d=0.046):
    q = [(0, y, z0 - 0.004), (0, y - d * 0.55, z0 + 0.004), (0, y - d, z0 + 0.018), (0, y - d, z1 - 0.018), (0, y - d * 0.6, z1 - 0.003), (0, y, z1)]
    o.append((sweep(spline(q, 0.006), rrect(0.0032, 0.0110, 0.001, 2), up=(1, 0, 0), smooth=50), mat, 'guard'))
    o.append((sweep(spline([(0, y, 0.040), (0, y - 0.018, 0.043), (0, y - 0.034, 0.037)], 0.006), rrect(0.0040, 0.0070, 0.001, 2), up=(1, 0, 0), smooth=50), mat, 'guard'))


def curved(o, mat, z, y, n, w, d, lean, bend, ribs=True):
    """굽은 탄창: (z, y)에서 아래로 n m, 폭 w, 앞뒤 d. lean: 처음의 기울기, bend: 끝까지 더 굽는 각(도)."""
    P_, a, q = [], math.radians(lean), np.array([0.0, y, z])
    k = 9
    for i in range(k):
        P_.append(q.copy())
        q = q + np.array([0, -math.cos(a), math.sin(a)]) * n / (k - 1)
        a += math.radians(bend) / (k - 1)
    o.append((sweep(np.array(P_), rrect(w, d, 0.004, 3), up=(1, 0, 0), smooth=35), mat, 'mag'))
    if ribs:
        for i in range(2, k - 1, 2):
            t = unit_(P_[i + 1] - P_[i - 1])
            o.append((box(w + 0.0026, 0.0040, d * 0.92, 0.001).mat3(np.stack([[1.0, 0, 0], -t, np.cross([1.0, 0, 0], -t)], 1)).at(*P_[i]), mat, 'magrib'))


def unit_(v):
    v = np.asarray(v, float)
    return v / np.linalg.norm(v)


def sling(o, a, b, drop, mat='strap', x=0.024):
    t = np.linspace(0, 1, 15)
    a, b = np.array(a, float), np.array(b, float)
    q = a + (b - a) * t[:, None] + np.stack([x * np.sin(np.pi * t), -drop * np.sin(np.pi * t), 0 * t], 1)
    o.append((sweep(q, rrect(0.0022, 0.0250, 0.0008, 2), up=(0, 1, 0), smooth=50), mat, 'sling'))


def sight(o, z, y0, y1, w=0.010):
    o.append((side([(z - 0.010, y0), (z + 0.008, y0), (z + 0.004, y1), (z - 0.004, y1)], w, 0.002), 'steel_dark', 'sight'))


def carbine():
    """공군 병사의 소총: 검은 플라스틱 총열 덮개와 개머리판, 곧은 탄창."""
    o = []
    o.append((side([(-0.060, 0.050), (0.200, 0.040), (0.200, 0.098), (0.150, 0.112), (-0.030, 0.112), (-0.060, 0.100)], 0.036, 0.006), 'black', 'body'))
    o.append((side([(0.080, 0.030), (0.158, 0.026), (0.162, 0.052), (0.078, 0.056)], 0.033, 0.004), 'black', 'body'))
    o.append((side([(0.020, 0.080), (0.110, 0.080), (0.110, 0.098), (0.020, 0.098)], 0.0385, 0.003), 'steel_dark', 'port'))
    n = 26
    t = np.linspace(0, 2 * np.pi, n + 1)[:-1]
    rows = [np.stack([np.cos(t) * a, 0.0795 + np.sin(t) * b * np.where(np.sin(t) < 0, 1.12, 1), np.full(n, z)], 1) for z, a, b in ((0.198, 0.018, 0.022), (0.200, 0.0245, 0.0300), (0.212, 0.0255, 0.0310), (0.300, 0.0245, 0.0290), (0.392, 0.0230, 0.0265), (0.402, 0.0210, 0.0240), (0.403, 0.010, 0.012))]
    o.append((loft(rows, caps=True, smooth=40), 'plastic', 'hand'))
    for i in range(9):
        o.append((torus(0.0268 - 0.0002 * i, 0.0016, 'z', 26, 6).scale(1.0, 1.16, 1.0).at(0, 0.0785, 0.226 + i * 0.0195), 'plastic', 'rib'))
    o.append((rod((0, 0.080, 0.395), (0, 0.080, 0.560), 0.0088), 'steel_dark', 'barrel'))
    o.append((rod((0, 0.080, 0.545), (0, 0.080, 0.598), 0.0118), 'black', 'brake'))
    o.append((rod((0, 0.105, 0.390), (0, 0.105, 0.462), 0.0070), 'steel_dark', 'gas'))
    o.append((side([(0.446, 0.068), (0.480, 0.068), (0.476, 0.112), (0.468, 0.142), (0.458, 0.142), (0.450, 0.114)], 0.013, 0.003), 'steel_dark', 'sight'))
    o.append((side([(-0.036, 0.108), (0.006, 0.108), (0.000, 0.134), (-0.030, 0.134)], 0.024, 0.004, [[(-0.024, 0.116), (-0.006, 0.116), (-0.006, 0.127), (-0.024, 0.127)]]), 'steel_dark', 'sight'))
    curved(o, 'black', 0.118, 0.040, 0.165, 0.0235, 0.060, 4, 13)
    o.append((side([(-0.062, 0.058), (-0.062, 0.098), (-0.110, 0.094), (-0.262, 0.090), (-0.296, 0.090), (-0.300, -0.022), (-0.284, -0.026), (-0.118, 0.046)], 0.034, 0.010, [[(-0.130, 0.070), (-0.252, 0.066), (-0.252, 0.012), (-0.150, 0.052)]], b=0.004), 'plastic', 'stock'))
    o.append((side([(-0.296, 0.094), (-0.309, 0.092), (-0.312, -0.028), (-0.298, -0.028)], 0.036, 0.004), 'rubber', 'butt'))
    o.append((rod((-0.018, 0.092, 0.048), (-0.044, 0.094, 0.050), 0.0042), 'steel_dark', 'handle'))
    grip(o, 'plastic')
    guard(o, 'black', y=0.044)
    sling(o, (0.016, 0.030, -0.255), (0.014, 0.062, 0.420), 0.165)
    return o


def rifle():
    """공수부대원의 소총: 나무 총열 덮개, 크게 굽은 탄창, 접는 쇠 개머리판."""
    o = []
    o.append((side([(-0.046, 0.046), (0.206, 0.040), (0.214, 0.060), (0.214, 0.094), (-0.046, 0.094)], 0.034, 0.005), 'steel_dark', 'body'))
    n = 15
    t = np.linspace(0, np.pi, n)
    rows = [np.stack([np.cos(t) * a, 0.093 + np.sin(t) * b, np.full(n, z)], 1) for z, a, b in ((-0.042, 0.0160, 0.0150), (-0.036, 0.0168, 0.0215), (0.060, 0.0168, 0.0225), (0.168, 0.0168, 0.0225), (0.174, 0.0158, 0.0190))]
    o.append((loft(rows, caps=True, smooth=40), 'steel_dark', 'cover'))
    for z in (0.006, 0.050, 0.094, 0.138):
        q = np.stack([np.cos(t) * 0.0172, 0.0930 + np.sin(t) * 0.0229, np.full(n, z)], 1)
        o.append((sweep(q, circle(0.0016, 6), smooth=60), 'steel_dark', 'rib'))
    o.append((side([(0.174, 0.090), (0.216, 0.090), (0.216, 0.112), (0.206, 0.121), (0.180, 0.119)], 0.026, 0.003), 'steel_dark', 'sight'))
    o.append((side([(0.182, 0.118), (0.232, 0.121), (0.232, 0.125), (0.182, 0.130)], 0.013, 0.001), 'black', 'sight'))
    def shell(z0, z1, cy, a, b, bulge, m):
        n = 24
        t = np.linspace(0, 2 * np.pi, n + 1)[:-1]
        sq = lambda v: np.sign(v) * np.abs(v) ** 0.72
        R_ = []
        for f, g in ((0, 0.72), (0.015, 0.95), (0.05, 1.0), (0.45, bulge), (0.94, 1.0), (0.985, 0.95), (1.0, 0.70)):
            R_.append(np.stack([sq(np.cos(t)) * a * g, cy + sq(np.sin(t)) * b * g, np.full(n, z0 + (z1 - z0) * f)], 1))
        o.append((loft(R_, caps=True, smooth=45), m, 'hand'))
    shell(0.216, 0.398, 0.0690, 0.0235, 0.0215, 1.13, 'wood')
    shell(0.218, 0.366, 0.1070, 0.0165, 0.0125, 1.04, 'wood')
    o.append((rod((0, 0.076, 0.395), (0, 0.076, 0.560), 0.0080), 'steel_dark', 'barrel'))
    o.append((rod((0, 0.104, 0.360), (0, 0.104, 0.446), 0.0078), 'steel_dark', 'gas'))
    o.append((side([(0.426, 0.066), (0.452, 0.066), (0.450, 0.112), (0.432, 0.114)], 0.019, 0.003), 'steel_dark', 'block'))
    o.append((side([(0.516, 0.066), (0.548, 0.066), (0.544, 0.096), (0.536, 0.132), (0.524, 0.132), (0.518, 0.098)], 0.0130, 0.003), 'steel_dark', 'sight'))
    o.append((side([(0.556, 0.063), (0.600, 0.063), (0.590, 0.089), (0.556, 0.089)], 0.024, 0.006, b=0.006), 'steel_dark', 'brake'))
    curved(o, 'steel_dark', 0.108, 0.042, 0.205, 0.0245, 0.062, 7, 34)
    for sx in (1, -1):                          # 쇠 개머리판: 두 가닥의 납작한 대와 받침
        o.append((sweep(spline([(sx * 0.015, 0.078, -0.040), (sx * 0.017, 0.074, -0.110), (sx * 0.017, 0.056, -0.200), (sx * 0.016, 0.040, -0.280)], 0.02), rrect(0.0060, 0.0170, 0.0015, 2), up=(1, 0, 0), smooth=45), 'steel_dark', 'stock'))
    o.append((side([(-0.276, 0.092), (-0.290, 0.096), (-0.298, 0.036), (-0.286, -0.020), (-0.272, -0.018), (-0.280, 0.036)], 0.040, 0.005), 'steel_dark', 'butt'))
    o.append((rod((-0.016, 0.086, 0.072), (-0.046, 0.088, 0.075), 0.0048), 'steel_dark', 'handle'))
    grip(o, 'wood')
    guard(o, 'steel_dark')
    sling(o, (0.018, 0.050, -0.225), (0.014, 0.060, 0.436), 0.155)
    return o


def machine():
    """기관총 사수와 지휘관의 기관총: 긴 총열, 밑에 단 둥근 탄통, 접어 붙인 두 다리, 나무 개머리판."""
    o = []
    o.append((side([(-0.060, 0.042), (0.232, 0.036), (0.244, 0.056), (0.244, 0.098), (-0.060, 0.098)], 0.046, 0.005), 'steel_dark', 'body'))
    o.append((side([(-0.052, 0.096), (0.220, 0.096), (0.214, 0.122), (0.060, 0.126), (-0.040, 0.120)], 0.044, 0.008, b=0.004), 'steel_dark', 'cover'))
    o.append((side([(0.050, 0.120), (0.140, 0.120), (0.132, 0.131), (0.058, 0.131)], 0.026, 0.003), 'black', 'cover'))
    o.append((box(0.074, 0.018, 0.074, 0.004).at(0.012, 0.074, 0.120), 'steel_dark', 'feed'))
    # 둥근 탄통
    o.append((lathe([(0.0, -0.036), (0.052, -0.036), (0.060, -0.031), (0.060, 0.031), (0.052, 0.036), (0.0, 0.036)], 32, 'x').at(0.004, -0.030, 0.142), 'boxgreen', 'drum'))
    o.append((torus(0.0606, 0.0024, 'x', 32, 6).at(0.004, -0.030, 0.142), 'boxgreen', 'drum'))
    o.append((box(0.046, 0.030, 0.052, 0.004).at(0.002, 0.032, 0.136), 'boxgreen', 'drum'))
    n = 22
    t = np.linspace(0, 2 * np.pi, n + 1)[:-1]
    sq = lambda v: np.sign(v) * np.abs(v) ** 0.75
    rows = [np.stack([sq(np.cos(t)) * 0.0265 * g, 0.0690 + sq(np.sin(t)) * 0.0235 * g, np.full(n, z)], 1) for z, g in ((0.246, 0.72), (0.249, 0.96), (0.262, 1.0), (0.330, 1.08), (0.402, 1.0), (0.412, 0.94), (0.414, 0.7))]
    o.append((loft(rows, caps=True, smooth=45), 'wood', 'hand'))
    o.append((rod((0, 0.082, 0.240), (0, 0.082, 0.700), 0.0118), 'steel_dark', 'barrel'))
    for i in range(6):
        o.append((torus(0.0125, 0.0017, 'z', 18, 6).at(0, 0.082, 0.440 + i * 0.022), 'steel_dark', 'rib'))
    o.append((lathe([(0.0, -0.045), (0.0120, -0.045), (0.0135, -0.030), (0.0190, 0.040), (0.0190, 0.045), (0.0, 0.045)], 20, 'z').at(0, 0.082, 0.735), 'black', 'brake'))
    o.append((rod((0, 0.054, 0.400), (0, 0.054, 0.610), 0.0090), 'steel_dark', 'gas'))
    o.append((side([(0.594, 0.046), (0.622, 0.046), (0.618, 0.098), (0.610, 0.140), (0.600, 0.140), (0.596, 0.100)], 0.014, 0.003), 'steel_dark', 'sight'))
    for sx in (1, -1):                          # 접어 붙인 다리
        o.append((rod((sx * 0.013, 0.050, 0.600), (sx * 0.0225, 0.036, 0.352), 0.0050, 10), 'steel_dark', 'leg'))
        o.append((side([(0.330, 0.024), (0.360, 0.026), (0.360, 0.044), (0.330, 0.044)], 0.006, 0.003).at(sx * 0.0235, 0, 0), 'steel_dark', 'leg'))
    o.append((sweep(spline([(0.0, 0.092, 0.290), (0.016, 0.150, 0.300), (0.018, 0.160, 0.345), (0.012, 0.155, 0.395)], 0.012), circle(0.0070, 10), smooth=50), 'wood', 'carry'))
    o.append((side([(-0.058, 0.050), (-0.058, 0.096), (-0.120, 0.092), (-0.292, 0.092), (-0.306, 0.040), (-0.292, -0.034), (-0.262, -0.030), (-0.120, 0.040)], 0.036, 0.010, [[(-0.150, 0.062), (-0.262, 0.056), (-0.258, 0.010), (-0.166, 0.044)]], b=0.006), 'wood', 'stock'))
    o.append((side([(-0.290, 0.094), (-0.304, 0.092), (-0.318, 0.040), (-0.304, -0.036), (-0.290, -0.036), (-0.304, 0.040)], 0.040, 0.003), 'steel_dark', 'butt'))
    o.append((rod((-0.022, 0.066, 0.040), (-0.054, 0.066, 0.040), 0.0055), 'steel_dark', 'handle'))
    grip(o, 'wood')
    guard(o, 'steel_dark')
    sling(o, (0.020, 0.020, -0.250), (0.016, 0.060, 0.560), 0.190)
    return o


def sniper():
    """저격총: 긴 총열과 나무 덮개, 뚫린 나무 개머리판, 위의 조준경, 감아 둔 삼베 올."""
    o = []
    o.append((side([(-0.050, 0.046), (0.222, 0.042), (0.230, 0.062), (0.230, 0.098), (-0.030, 0.104), (-0.050, 0.092)], 0.033, 0.005), 'steel_dark', 'body'))
    n = 22
    t = np.linspace(0, 2 * np.pi, n + 1)[:-1]
    rows = [np.stack([np.cos(t) * a, 0.078 + np.sin(t) * b, np.full(n, z)], 1) for z, a, b in ((0.230, 0.016, 0.020), (0.233, 0.0225, 0.0280), (0.250, 0.0235, 0.0290), (0.360, 0.0225, 0.0265), (0.500, 0.0195, 0.0225), (0.512, 0.0170, 0.0190), (0.514, 0.010, 0.012))]
    o.append((loft(rows, caps=True, smooth=45), 'wood', 'hand'))
    for z in (0.280, 0.320, 0.360, 0.400, 0.440):
        for sx in (1, -1):
            o.append((box(0.004, 0.0090, 0.0260, 0.0015).at(sx * 0.0225, 0.090, z), 'black', 'vent'))
    o.append((rod((0, 0.080, 0.505), (0, 0.080, 0.800), 0.0082), 'steel_dark', 'barrel'))
    o.append((rod((0, 0.080, 0.780), (0, 0.080, 0.850), 0.0115), 'black', 'brake'))
    o.append((side([(0.700, 0.070), (0.724, 0.070), (0.720, 0.100), (0.714, 0.128), (0.706, 0.128), (0.702, 0.100)], 0.012, 0.003), 'steel_dark', 'sight'))
    curved(o, 'steel_dark', 0.118, 0.042, 0.095, 0.0240, 0.066, 5, 10)
    # 조준경
    o.append((lathe([(0.0, -0.170), (0.0190, -0.170), (0.0205, -0.165), (0.0205, -0.115), (0.0150, -0.095), (0.0150, 0.060), (0.0215, 0.095), (0.0215, 0.150), (0.0200, 0.155), (0.0, 0.155)], 28, 'z').at(0, 0.156, 0.085), 'black', 'scope'))
    o.append((lathe([(0.0, 0.0), (0.0186, 0.0), (0.0186, 0.0012), (0.0, 0.0012)], 24, 'z').at(0, 0.156, 0.2398), 'lens', 'scopeglass'))
    o.append((cyl(0.0110, 0.030, 'y', 0.002, 16).at(0, 0.178, 0.070), 'black', 'knob'))
    for z in (0.030, 0.130):
        o.append((side([(z - 0.012, 0.098), (z + 0.012, 0.098), (z + 0.010, 0.146), (z - 0.010, 0.146)], 0.022, 0.003), 'steel_dark', 'mount'))
    o.append((side([(-0.048, 0.044), (-0.048, 0.094), (-0.150, 0.104), (-0.300, 0.100), (-0.308, 0.030), (-0.302, -0.040), (-0.270, -0.042), (-0.120, -0.002), (-0.070, 0.030)], 0.036, 0.012, [[(-0.120, 0.074), (-0.262, 0.070), (-0.262, -0.004), (-0.140, 0.032)]], b=0.006), 'wood', 'stock'))
    o.append((side([(-0.130, 0.104), (-0.240, 0.104), (-0.232, 0.124), (-0.142, 0.124)], 0.034, 0.008, b=0.006), 'leather', 'cheek'))
    o.append((side([(-0.298, 0.102), (-0.311, 0.100), (-0.320, 0.030), (-0.313, -0.042), (-0.299, -0.042), (-0.306, 0.030)], 0.040, 0.003), 'rubber', 'butt'))
    o.append((rod((-0.016, 0.088, 0.090), (-0.044, 0.090, 0.092), 0.0048), 'steel_dark', 'handle'))
    grip(o, 'wood')
    guard(o, 'steel_dark')
    sling(o, (0.020, 0.010, -0.255), (0.014, 0.058, 0.500), 0.180)
    # 감아 둔 올
    rng = np.random.default_rng(5)
    co, F = [], []
    for i in range(46):
        z, a = rng.uniform(0.25, 0.74), rng.uniform(0, 6.283)
        r = 0.026 if z < 0.51 else 0.012
        q = np.array([math.cos(a) * r, 0.079 + math.sin(a) * r * 1.1, z])
        d = np.array([math.cos(a) * 0.35 + rng.normal(0, .2), -1.0 + rng.normal(0, .25), rng.normal(0, .5)])
        d, l = d / np.linalg.norm(d), rng.uniform(0.025, 0.060)
        s = np.cross(d, [math.cos(a), math.sin(a), 0.1])
        s = s / np.linalg.norm(s) * rng.uniform(0.004, 0.008)
        v = len(co)
        for f, g in ((0, 0.8), (0.5, 1.0), (1.0, 0.3)):
            co += [q + d * l * f - s * g, q + d * l * f + s * g]
        F += [(v, v + 1, v + 3, v + 2), (v + 2, v + 3, v + 5, v + 4)]
    o.append((Piece(np.array(co), F, 60), 'veil', 'veil'))
    return o


def can():
    """탄 상자: 양 끝의 막대 손잡이를 두 손으로 듦. 가운데가 원점, 손잡이는 x = ±CAN."""
    o = []
    o.append((box(0.400, 0.180, 0.200, 0.006).at(0, -0.030, 0), 'boxgreen', 'box'))
    o.append((box(0.410, 0.026, 0.210, 0.006).at(0, 0.062, 0), 'boxgreen', 'box'))
    for x in (-0.120, 0.120):
        o.append((box(0.026, 0.188, 0.2060, 0.002).at(x, -0.030, 0), 'boxgreen', 'rib'))
    for sx in (1, -1):
        q = [(sx * 0.202, 0.010, -0.066), (sx * 0.236, 0.012, -0.062), (sx * CAN, 0.012, -0.040), (sx * CAN, 0.012, 0.040), (sx * 0.236, 0.012, 0.062), (sx * 0.202, 0.010, 0.066)]
        o.append((sweep(spline(q, 0.010), circle(0.0085, 8), up=(0, 1, 0), smooth=60), 'steel_dark', 'handle'))
        for z in (-0.066, 0.066):
            o.append((box(0.012, 0.040, 0.026, 0.002).at(sx * 0.203, 0.010, z), 'steel_dark', 'handle'))
        o.append((box(0.044, 0.050, 0.008, 0.002).at(sx * 0.120, 0.046, 0.107), 'steel_dark', 'latch'))
    o.append((box(0.150, 0.050, 0.0012, 0.0005).at(0, -0.030, 0.1006), 'gold', 'label'))
    return o


CAN = 0.248

# 총마다: 총구, 화약 연기와 빈 탄피가 나오는 자리(보이기만 하는 것), 눈높이의 선
POINTS = {'carbine': ((0, 0.080, 0.600), (-0.020, 0.088, 0.065)), 'rifle': ((0, 0.076, 0.602), (-0.020, 0.086, 0.100)), 'machine': ((0, 0.082, 0.782), (-0.030, 0.062, 0.120)), 'sniper': ((0, 0.080, 0.852), (-0.020, 0.086, 0.110))}
ALL = dict(carbine=carbine, rifle=rifle, machine=machine, sniper=sniper, can=can)
OWN = dict(airman=['carbine', 'can'], para=['rifle', 'machine', 'sniper'])

if __name__ == '__main__':
    for k, f in ALL.items():
        o = f()
        print(k, '조각', len(o), '세모', sum(sum(len(q) - 2 for q in p.faces) for p, _, _ in o), '길이', [round(float(x), 3) for x in (min(p.co[:, 2].min() for p, _, _ in o), max(p.co[:, 2].max() for p, _, _ in o))])
