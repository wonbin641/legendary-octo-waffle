"""여왕벌의 몸을 사진에서 잰 치수로 지어요: 머리와 얼굴, 왕관, 더듬이, 몸통, 허리띠, 배, 침, 팔, 장갑, 창, 벌집 단지.
두 벌로 나와요: 매끈한 것(skin)과 털이 나는 것(fur). 자리마다 뼈와 재질을 적고, 색과 결은 게임의 셰이더가 식으로 그려요(가까이서도 흐려지지 않게)."""
import numpy as np
from scipy.interpolate import PchipInterpolator
from kit import *
import glove as GL

# 재질 번호 (queenart.gd의 셰이더와 같아야 해요)
BODICE, BELT, STING, GLOVE, GOLD, GEM, WOOD, RED, HIVE, HANDLE, EYE, LIDS, LINER, BROW, LIP, MOUTH, TEETH, TONGUE, WAX = range(19)
YELLOW, BLACK, BANDS = range(3)                       # 털의 색: 노랑, 검정, 배의 띠
TILE = 0.2                                            # 털 그림 한 칸의 크기 (queenart.gd와 같아야 해요)
# ---------------- 뼈 ----------------
H = np.array([0, 0.62, 0.02])                         # 머리의 가운데 (싸움이 맞히는 공의 자리 그대로)
HA, HB, HC = 0.345, 0.310, 0.335                      # 머리의 반지름: 옆, 위, 앞
def hk(y): return 1 - 0.055 * np.clip(y / HB, -1, 1)  # (아래가 조금 더 넓어요)
def head_z(x, y): return HC * hk(y) * np.sqrt(np.maximum(1 - (y / HB) ** 2 - (x / (HA * hk(y))) ** 2, 0.02))
def head_n(x, y, z): return nz(np.stack(np.broadcast_arrays(x / (HA * hk(y)) ** 2, y / HB ** 2, z / (HC * hk(y)) ** 2), -1))

# 눈: 납작하게 묻힌 공. 앞 축이 얼굴 겉면을 보고, 바깥 꼬리가 조금 올라가요
EYE_R = 0.132; LID_R = 0.1392; SKIN_R = 0.1368
def eye_frame(s):
    x, y = s * 0.146, 0.056; q = np.array([x, y, head_z(x, y)]); f = nz(head_n(*q) * 0.86 + np.array([0, 0, 0.14])); c = q - f * 0.088
    a = nz(np.cross([0, 1, 0], f)); u = np.cross(f, a); t = s * np.radians(12.0); ax = np.cos(t) * a + np.sin(t) * u; return c, ax, np.cross(f, ax), f
EYES = {1: eye_frame(1), -1: eye_frame(-1)}

FEELER = np.array([(0, 0), (0.020, 0.09), (0.066, 0.200), (0.132, 0.287), (0.208, 0.327), (0.276, 0.318), (0.312, 0.272), (0.314, 0.216), (0.289, 0.174), (0.251, 0.160), (0.217, 0.178), (0.205, 0.214), (0.219, 0.243), (0.243, 0.247)])
def feeler_path(s, n):
    q = np.stack([FEELER[:, 0] * s, FEELER[:, 1], 0.05 * np.sin(np.linspace(0, 1, len(FEELER)) * np.pi) + 0.10 * FEELER[:, 1]], 1); p, l = spline(q, n); return H + np.array([s * 0.182, 0.205, 0.125]) + p, l
BROWS = {s: [(s * x, y) for x, y in ((0.034, 0.158), (0.086, 0.194), (0.152, 0.210), (0.212, 0.199), (0.258, 0.170))] for s in (1, -1)}
def on_head(x, y, off):
    z = head_z(x, y); return np.stack(np.broadcast_arrays(x, y, z), -1) + head_n(x, y, z) * np.asarray(off)[..., None]

SH = {1: np.array([0.2, 0.16, 0.0]), -1: np.array([-0.2, 0.16, 0.0])}; ARM = (0.30, 0.30)
SPEAR_AT = np.array([-1.3, 0.0, 0.0]); HIVE_AT = np.array([1.5, -0.2, 0.0]); GRIP = np.array([0, 0.385, 0.0])   # (창과 벌집은 따로 선 자리에서 지어요. GRIP: 벌집의 손잡이를 쥐는 곳)
def bones():
    L = [('torso', -1, (0, 0, 0)), ('belt', 'torso', (0, -0.26, 0)), ('abd1', 'belt', (0, -0.36, 0)), ('abd2', 'abd1', (0, -0.74, 0)), ('neck', 'torso', (0, 0.27, 0)), ('head', 'neck', (0, 0.35, 0)), ('crown', 'head', H + [0, 0.262, 0.04])]
    for s, t in ((1, 'l'), (-1, 'r')):
        p, _ = feeler_path(s, 101)
        for i, k in enumerate((0, 26, 52)): L.append(('feel%s%d' % (t, i + 1), 'head' if i == 0 else 'feel%s%d' % (t, i), p[k]))
    for s, t in ((1, 'l'), (-1, 'r')): L += [('lidu' + t, 'head', H + EYES[s][0]), ('lidl' + t, 'head', H + EYES[s][0])]
    for s, t in ((1, 'l'), (-1, 'r')):
        b = np.array(BROWS[s])
        for i, k in enumerate((0, 2, 4)): L.append(('brow%s%d' % (t, i + 1), 'head', H + on_head(b[k][0], b[k][1], 0.0)))
    L.append(('tongue', 'head', H + [0.01, -0.19, 0.20]))
    for s, t in ((1, 'l'), (-1, 'r')):
        e, w = SH[s] + [s * ARM[0], 0, 0], SH[s] + [s * (ARM[0] + ARM[1]), 0, 0]; L += [('arm' + t, 'torso', SH[s]), ('elb' + t, 'arm' + t, e), ('fore' + t, 'arm' + t, e), ('hand' + t, 'fore' + t, w)]
        for f in range(3):
            for j in range(3): L.append(('f%s%d%d' % (t, f, j), 'hand' + t if j == 0 else 'f%s%d%d' % (t, f, j - 1), w + GL.JOINTS[f][j] * [s, 1, 1]))
        for j in range(2): L.append(('t%s%d' % (t, j), 'hand' + t if j == 0 else 't%s%d' % (t, j - 1), w + GL.THUMB[j] * [s, 1, 1]))
    L += [('spear', -1, SPEAR_AT), ('hive', -1, HIVE_AT), ('hlid', 'hive', HIVE_AT + [0, 0.176, -0.150]), ('handle', 'hlid', HIVE_AT + [0, 0.262, 0])]
    names = [q[0] for q in L]; return names, [-1 if q[1] == -1 else names.index(q[1]) for q in L], np.array([np.asarray(q[2], float) for q in L])
NAMES, PARENT, REST = bones(); B = {n: i for i, n in enumerate(NAMES)}

# ---------------- 머리 ----------------
def head_F(p):
    """머리의 겉면 (안쪽이 음수): 달걀꼴에 볼과 눈썹 언덕과 코를 얹고, 눈구멍 둘레는 눈알을 감싸게"""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; k = hk(y); d = (np.sqrt((x / (HA * k)) ** 2 + (y / HB) ** 2 + (z / (HC * k)) ** 2) - 1) * 0.32
    def bump(c, s, a): c = np.array(c); q = (p - c) / np.asarray(s); return a * np.exp(-(q ** 2).sum(-1))
    for s in (1, -1): d = d - bump((s * 0.185, -0.115, 0.25), 0.10, 0.012) - bump((s * 0.155, 0.185, 0.24), (0.11, 0.05, 0.12), 0.013)
    d = d - bump((0, -0.088, 0.325), (0.031, 0.027, 0.05), 0.034) - bump((0.012, -0.165, 0.29), (0.12, 0.07, 0.09), 0.010)
    for s in (1, -1): d = smin(d, np.linalg.norm(p - EYES[s][0], axis=-1) - SKIN_R, 0.030)
    return d
def head_fur(p):
    """털의 길이와 눕는 쪽: 얼굴 앞은 벨벳처럼 짧고, 눈꺼풀 위에서 시작해 옆과 뒤로 갈수록 길어요"""
    d = nz(p); face = (d * nz(np.array([0, -0.02, 1.0]))).sum(-1); L = 0.0042 + 0.0215 * sm(0.80, 0.25, face) + 0.0065 * sm(-0.10, -0.26, p[..., 1]) * sm(0.97, 0.80, face)
    for s in (1, -1):
        c, ax, u, f = EYES[s]; q = nz(p - c); el = np.degrees(np.arctan2((q * u).sum(-1), (q * f).sum(-1))); x = (q * ax).sum(-1); near = np.linalg.norm(p - c, axis=-1) < 0.21
        grow = np.maximum(np.maximum(sm(44, 60, el), sm(-37, -46, el)), sm(0.93, 0.985, np.abs(x))); grow = np.where((q * f).sum(-1) < -0.2, 1.0, grow); L = np.where(near, L * grow, L)
    L = L * (0.72 + 0.28 * sm(0.24, 0.16, p[..., 1])); out = p * [1, 1, 0]; c = nz(out) * 0.45 + np.array([0, -0.75, -0.45]); return L, c   # (왕관 밑은 조금 짧게)

def spread(P, N, c):
    """c를 겉면에 눕힌 것"""
    c = c - N * (c * N).sum(-1, keepdims=True); return c / np.maximum(np.linalg.norm(c, axis=-1, keepdims=True), 0.25)

def head(fur, q):
    for P, N, U, I, f in cubed(head_F, np.zeros(3), max(8, int(30 * q)), 0.33):
        L, c = head_fur(P); fur.add(P + H, N, U, I, YELLOW, B['head'], a=1 / 3, x=np.concatenate([spread(P, N, c), L[..., None]], -1).reshape(-1, 4), group=0)
    n = max(8, int(22 * q)); P, N, U, I = surface(lambda u, v: np.stack([0.112 * np.sin(u), v, 0.105 * np.cos(u)], -1), np.linspace(0, 2 * np.pi, n + 1), np.linspace(0.20, 0.42, 5)); N = facing(P, N, np.array([0, 0.3, 0])); U = np.stack([U[..., 0] / (2 * np.pi) * TILE * 4, U[..., 1]], -1)
    fur.add(P, N, U, I, YELLOW, B['neck'], x=np.concatenate([np.broadcast_to([0, -0.8, 0], P.shape), np.full(P.shape[:2] + (1,), 0.018)], -1), group=0)

def eyes(m, q):
    for s, t in ((1, 'l'), (-1, 'r')):
        c, ax, u, f = EYES[s]; c = c + H
        def on(r, ps, el): return c + np.asarray(r, float)[..., None] * (np.cos(ps)[..., None] * ax + np.sin(ps)[..., None] * (np.cos(el)[..., None] * f + np.sin(el)[..., None] * u))
        n = max(8, int(26 * q))   # 눈알: 앞쪽 뚜껑만
        P, N, U, I = surface(lambda a, r: c + EYE_R * (np.sin(r)[..., None] * (np.cos(a)[..., None] * ax + np.sin(a)[..., None] * u) + np.cos(r)[..., None] * f), np.linspace(0, 2 * np.pi, n + 1), np.linspace(0, 1.52, max(6, int(13 * q)) + 1)); m.add(P, nz(P - c), U, I, EYE, B['head'], a=(s + 1) / 2, group=0)
        r1 = np.array([[EYE_R * np.sin(1.50), EYE_R * np.cos(1.50) - 0.001], [0.150, 0.009], [0.190, 0.001]]); k = np.linspace(0, 2 * np.pi, n + 1); P = c + r1[:, None, :1] * (np.cos(k)[:, None] * ax + np.sin(k)[:, None] * u) + r1[:, None, 1:] * f; N = np.broadcast_to(f, P.shape); I = quads(3, n + 1); g = np.cross(P.reshape(-1, 3)[I[:, 1]] - P.reshape(-1, 3)[I[:, 0]], P.reshape(-1, 3)[I[:, 2]] - P.reshape(-1, 3)[I[:, 0]]) @ f; I = np.where((g < 0)[:, None], I[:, [0, 2, 1]], I); m.add(P, N, np.zeros(P.shape[:2] + (2,)), I, LINER, B['head'], a=0.0, group=0)   # 눈구멍의 안쪽 (눈꼬리에서 눈알 옆으로 뒤가 비치지 않게: 아이라인처럼 검게)
        # 눈꺼풀: 공을 덮는 껍질. 가장자리는 0도에 두고 뼈가 돌려요 (위 +, 아래 -)
        for up, bone in ((1, 'lidu' + t), (-1, 'lidl' + t)):
            P, N, U, I = surface(lambda p, e: on(LID_R + 0.0015 * np.sin(np.clip(e / 0.5, 0, 1) * np.pi / 2), p, up * e), np.linspace(0.02, np.pi - 0.02, max(8, int(22 * q)) + 1), np.r_[0, 0.05, np.linspace(0.14, 1.75, max(4, int(9 * q)))])
            m.add(P, nz(P - c), U * [LID_R, LID_R], I, LIDS, B[bone], a=(up + 1) / 2, b=(s + 1) / 2, group=0)
            p = np.linspace(0.03, np.pi - 0.03, max(9, int(26 * q))); P = on(LID_R + (0.002 if up > 0 else -0.001), p, p * 0)
            if up > 0:   # 아이라인: 바깥 꼬리로 갈수록 굵고, 꼬리 끝이 위로 빠져요
                o = (p if s < 0 else np.pi - p); w = 0.0016 + 0.0070 * sm(0.25, 2.1, o); w = w * sm(np.pi, np.pi - 0.16, o) + 0.0012; P, N, U, I, _ = tube(P, np.stack([w * 0.9, w], 1), max(5, int(9 * q))); m.add(P, N, U, I, LINER, B[bone], group=0)
                out = s * ax
                for o1, le, wd, d1, d2, z1 in ((2.14, 0.056, 0.0085, (0.84, 0.46), (0.52, 0.98), 0.34), (2.38, 0.070, 0.0095, (0.94, 0.28), (0.70, 0.88), 0.28), (2.60, 0.078, 0.0095, (1.00, 0.08), (0.84, 0.70), 0.20), (2.79, 0.070, 0.0085, (1.00, -0.10), (0.95, 0.46), 0.16)):   # 속눈썹 넷: 눈가에서 바깥으로 나와 위로 휘는 불꽃 모양
                    a = o1 if s < 0 else np.pi - o1; r0 = on(LID_R + 0.001, np.array(a), np.array(0.0)); d1 = nz(out * d1[0] + u * d1[1] + f * z1); d2 = nz(out * d2[0] + u * d2[1] + f * 0.1); t1 = np.linspace(0, 1, max(5, int(10 * q))); pa = r0 + le * (d1 * (t1 * (1 - 0.62 * t1))[:, None] + d2 * (t1 ** 2 * 0.62)[:, None])
                    w = wd * (1 - t1) ** 0.62 * (1 - 0.18 * (1 - t1) ** 6) + 0.0006; P, N, U, I, _ = tube(pa, np.stack([w * 0.40, w], 1), max(5, int(8 * q)), up=np.cross(d1, u)); m.add(P, N, U, I, LINER, B[bone], group=0)
        # 눈썹: 뼈 셋이 끄는 굵은 붓자국
        b = np.array(BROWS[s]); n = max(8, int(22 * q)); g, _ = spline(np.c_[b, np.zeros(5)], n); t1 = np.linspace(0, 1, n); w = np.interp(t1, [0, 0.08, 0.3, 0.6, 0.85, 1], [0.0110, 0.0142, 0.0150, 0.0120, 0.0078, 0.0026]); P = H + on_head(g[:, 0], g[:, 1], 0.0165 + 0 * t1)
        P, N, U, I, _ = tube(P, np.stack([w, w * 0.82], 1), max(6, int(12 * q)), up=(0, 0, 1)); o = np.interp(U[:, 0], [U[:, 0].min(), U[:, 0].max()], [0, 1]); W = np.stack([np.clip(1 - 2 * o, 0, 1), 1 - np.abs(2 * o - 1), np.clip(2 * o - 1, 0, 1)], 1); m.add(P, N, U, I, BROW, [B['brow%s%d' % (t, i + 1)] for i in range(3)], W, group=0)

# ---------------- 입: 셰이더의 식과 같은 식 (queenart.gd의 MOUTH_GLSL) ----------------
SMILE = dict(cx=0.012, cy=-0.170, wl=0.128, wr=0.120, ll=0.056, lr=0.016, up=0.0, dn=0.0, tu=0.027, tl=0.033, out=0.0)
def lips_at(t, w, side, M):
    s = np.sin(t * np.pi / 2); x = M['cx'] + s * np.where(s > 0, M['wl'], M['wr']); o = np.sqrt(np.maximum(1 - s * s, 0)); yb = M['cy'] + np.where(s > 0, M['ll'], M['lr']) * s * s; e = yb + np.where(side > 0, M['up'], -M['dn']) * o
    T = np.where(side > 0, M['tu'] * o ** 1.15 * (1 - 0.30 * np.exp(-(s / 0.13) ** 2) + 0.07 * np.exp(-((np.abs(s) - 0.28) / 0.16) ** 2)), M['tl'] * o ** 1.2) + 0.0018
    a = -0.95 + 3.95 * w; y = e + side * T * (1 - np.cos(a)) / 2; z = head_z(x, y); n = head_n(x, y, z); return np.stack(np.broadcast_arrays(x, y, z), -1) + n * ((0.60 * T + 0.0025) * np.sin(a) + 0.004 + M['out'] * o)[..., None]
def mouth(m, q):
    n = max(10, int(40 * q))
    for side in (1, -1):
        P, N, U, I = surface(lambda t, w: lips_at(t, w, side, SMILE), np.linspace(-1, 1, n + 1), np.linspace(0, 1, max(5, int(10 * q)) + 1)); N = N * np.sign((N * [0, 0, 1]).sum(-1).mean()); m.add(P + H, N, U, I, LIP, B['head'], a=(side + 1) / 2, group=0)
        # (입안과 이는 셰이더가 다시 놓아요. 여기 자리는 다문 입에서도 넓이가 있게 벌려 둔 것: 넓이가 없으면 빈 삼각형으로 버려져요)
        t, r = np.meshgrid(np.linspace(-1, 1, n + 1), np.linspace(0, 1, 8), indexing='ij'); o = np.cos(t * np.pi / 2); P = lips_at(t, t * 0 + 0.24, side, SMILE) - np.stack([t * 0, side * 0.03 * r * o, 0.01 + 0.05 * r * o], -1); m.add(P + H, np.broadcast_to([0, 0, 1.0], P.shape), np.stack([t, r], -1), quads(n + 1, 8), MOUTH, B['head'], a=(side + 1) / 2, group=0)   # 입안
        t, r = np.meshgrid(np.linspace(-0.9, 0.9, n + 1), np.linspace(0, 1, 5), indexing='ij'); P = lips_at(t, t * 0 + 0.24, side, SMILE) - np.stack([t * 0, side * 0.02 * r, 0.012 + 0.004 * r], -1); m.add(P + H, np.broadcast_to([0, 0, 1.0], P.shape), np.stack([t, r], -1), quads(n + 1, 5), TEETH, B['head'], a=(side + 1) / 2, group=0)   # 이
    P, N, U, I = ball(H + [0.01, -0.19, 0.245], (0.040, 0.0135, 0.070), max(8, int(18 * q)), max(5, int(10 * q))); m.add(P, N, U, I, TONGUE, B['tongue'], group=0)

# ---------------- 왕관과 더듬이 ----------------
CROWN_R = (0.160, 0.208); PEAK, VALE = 0.272, 0.142
def crown(m, q):
    C = REST[B['crown']]; T = rot((1, 0, 0), np.radians(5.0))
    def height(th): f = np.abs(((th * 5 / (2 * np.pi) + 0.5) % 1.0) - 0.5) * 2; return VALE + (PEAK - VALE) * (1 - f) ** 2.05
    def r_at(y): return CROWN_R[0] + (CROWN_R[1] - CROWN_R[0]) * np.clip(y / PEAK, 0, 1.2) ** 1.15
    th = np.linspace(0, 2 * np.pi, 5 * max(8, int(30 * q)) + 1); h = height(th); w = 0.0075; nr = max(4, int(9 * q)); pr = []
    for y in np.linspace(0, 1, max(4, int(10 * q))): pr.append((y, 1.0, 0))                    # 바깥 벽
    for a in np.linspace(0, np.pi, nr + 2)[1:-1]: pr.append((1.0, np.cos(a), np.sin(a)))      # 둥근 윗면
    for y in np.linspace(1, 0, 5): pr.append((y, -1.0, 0))                                      # 안쪽 벽
    dh = np.gradient(h, th); P = []
    for y, sd, lift in pr:
        yy = -0.02 + (h + 0.02) * y; r = r_at(yy); sl = dh / r; c = 1 / np.sqrt(1 + sl * sl)   # (비탈진 윗면은 비탈에 직각으로 둥글게)
        yy = yy + lift * w * c; a = th - lift * w * sl * c / r; r = r_at(yy) + sd * w; P.append(np.stack([r * np.sin(a), yy, r * np.cos(a)], -1))
    P = np.array(P); du = np.gradient(P, axis=0); dv = np.empty_like(P); dv[:, 1:-1] = P[:, 2:] - P[:, :-2]; dv[:, 0] = dv[:, -1] = P[:, 1] - P[:, -2]; N = nz(np.cross(du, dv)); N *= np.sign((N[2] * P[2] * [1, 0, 1]).sum(-1).mean()); U = np.stack([np.broadcast_to(th * 0.18, P.shape[:2]), P[..., 1]], -1)
    m.add(P @ T.T + C, N @ T.T, U, quads(len(pr), len(th)), GOLD, B['crown'], group=0)
    for k in range(5):
        a = k * 2 * np.pi / 5; o = np.array([np.sin(a), 0, np.cos(a)]); x = np.array([np.cos(a), 0, -np.sin(a)]); r = r_at(PEAK)
        P, N, U, I = ball(o * (r + 0.001) + [0, PEAK + 0.030, 0], 0.0345, max(8, int(22 * q)), max(6, int(14 * q))); m.add(P @ T.T + C, N @ T.T, U, I, GOLD, B['crown'], group=0)
        sl = (CROWN_R[1] - CROWN_R[0]) / PEAK; up = nz(o * sl + np.array([0, 1, 0])); out = np.cross(x, up); out *= np.sign(out @ o); c0 = o * (r_at(0.098) + w) + [0, 0.098, 0]
        # 보석: 마름모 테 안에 깎은 유리. 벽이 둥글어서 테의 옆 꼭짓점이 벽에 묻히지 않게 조금 띄워요
        cor = np.array([[1, 0], [0, 1], [-1, 0], [0, -1]]) * [0.047, 0.072]; G = lambda q2, d: c0 + q2[..., :1] * x + q2[..., 1:2] * up + np.asarray(d)[..., None] * out
        def faces(A, da, Bq, db, kind):
            for i in range(4):
                j = (i + 1) % 4; Q = np.array([G(A[i], da), G(A[j], da), G(Bq[j], db), G(Bq[i], db)]); n = nz(np.cross(Q[1] - Q[0], Q[3] - Q[0])); n *= np.sign(n @ out + 1e-9 + 0.3 * n @ (Q.mean(0) - c0)); m.add(Q @ T.T + C, np.tile(n, (4, 1)) @ T.T, [[0, 0], [1, 0], [1, 1], [0, 1]], [[0, 1, 2], [0, 2, 3]], kind, B['crown'], a=i / 4, group=0)
        faces(cor * 1.0, -0.012, cor * 0.965, 0.0095, GOLD); faces(cor * 0.965, 0.0095, cor * 0.86, 0.0095, GOLD); faces(cor * 0.86, 0.0095, cor * 0.80, 0.004, GOLD); faces(cor * 0.80, 0.004, cor * 0.46, 0.0145, GEM)
        t4 = G(cor * 0.46, 0.0145 * np.ones(4)); m.add(t4 @ T.T + C, np.tile(out, (4, 1)) @ T.T, [[0, 0], [1, 0], [1, 1], [0, 1]], [[0, 1, 2], [0, 2, 3]], GEM, B['crown'], a=1.0, group=0)
def feelers(fur, q):
    for s, t in ((1, 'l'), (-1, 'r')):
        n = max(14, int(44 * q)); p, l = feeler_path(s, n); t1 = np.linspace(0, 1, n); P, N, U, I, _ = tube(p, np.interp(t1, [0, 0.5, 1], [0.0165, 0.0155, 0.0135]), max(6, int(12 * q))); o = np.clip((U[:, 0] - 0.0) / U[:, 0].max(), 0, 1)
        k = o * 100 / 26; W = np.stack([np.clip(1.5 - k, 0, 1), np.clip(1 - np.abs(k - 1.5) , 0, 1) * 1.0, np.clip(k - 1.5, 0, 1)], 1); T = nz(np.gradient(p, axis=0)); d = np.repeat(np.r_[T[:1].repeat(4, 0), T, T[-1:].repeat(4, 0)], max(6, int(12 * q)) + 1, 0) * 0.7
        U[:, 1] *= 2 * TILE / U[:, 1].max(); fur.add(P, N, U, I, BLACK, [B['feel%s%d' % (t, i + 1)] for i in range(3)], W, x=np.c_[d, np.full(len(P), 0.0062)], group=0)

# ---------------- 몸 ----------------
BODY = PchipInterpolator([-0.262, -0.250, -0.225, -0.17, -0.08, 0.02, 0.11, 0.18, 0.235, 0.275, 0.300], [0.205, 0.236, 0.247, 0.257, 0.268, 0.273, 0.263, 0.236, 0.194, 0.152, 0.124])
ABD = PchipInterpolator([-1.115, -1.108, -1.085, -1.04, -0.97, -0.88, -0.78, -0.68, -0.58, -0.49, -0.42, -0.37, -0.33], [0.0, 0.052, 0.118, 0.198, 0.280, 0.346, 0.382, 0.390, 0.376, 0.346, 0.306, 0.266, 0.225])
def torso(m, q):
    y = np.r_[np.linspace(-0.262, -0.225, 5), np.linspace(-0.20, 0.300, max(8, int(26 * q)))]; pr = np.c_[BODY(y), y]; pr = np.r_[pr, [[0.114, 0.303], [0.105, 0.300], [0.100, 0.285], [0.100, 0.22]]]
    P, N, U, I = lathe(pr, max(12, int(44 * q)), 0.87); w = sm(-0.10, -0.27, P[..., 1]) * 0.75; m.add(P, N, U, I, BODICE, [B['torso'], B['belt']], np.stack([1 - w, w], -1), group=0)
    pr = [(0.18, -0.236)]   # 허리띠: 둥근 고리 둘
    for yc, h, r in ((-0.273, 0.0305, 0.2640), (-0.331, 0.0315, 0.2700)): pr += [(r - 0.036 + 0.036 * np.cos(a), yc - h * np.sin(a)) for a in np.linspace(-1.35, 1.35, max(5, int(13 * q)))]
    pr = np.array(pr + [(0.18, -0.366)])[::-1]; P, N, U, I = lathe(pr, max(12, int(44 * q)), 0.90); w = sm(-0.29, -0.33, P[..., 1]) * 0.5 + 0.5; m.add(P, N, U, I, BELT, [B['torso'], B['belt']], np.stack([1 - w, w], -1), group=0)
def abdomen(m, fur, q):
    c = np.array([0, -0.70, 0]); r2 = lambda p: np.sqrt(p[..., 0] ** 2 + (p[..., 2] / 0.97) ** 2)
    def F(p): y = p[..., 1]; return np.where((y > -0.33) | (y < -1.115), 1.0, r2(p) - ABD(np.clip(y, -1.115, -0.33)))
    def G(p): e = 0.0; y = np.clip(p[..., 1], -1.113, -0.332); return r2(p) - ABD(y) + 3.0 * np.maximum(-1.113 - p[..., 1], 0) + 3.0 * np.maximum(p[..., 1] + 0.332, 0) + e
    for P, N, U, I, f in cubed(G, c, max(7, int(26 * q)), 0.38):
        y = P[..., 1]; a, b = sm(-0.40, -0.30, y) * 0.6, sm(-0.52, -0.98, y); W = np.stack([a, (1 - a) * (1 - b), b * (1 - a)], -1); L = 0.040 * sm(-0.325, -0.40, y) * (1 - 0.45 * sm(-1.02, -1.11, y)) + 0.002
        fur.add(P, N, U, I, BANDS, [B['belt'], B['abd1'], B['abd2']], W, a=2 / 3, x=np.concatenate([spread(P, N, np.broadcast_to([0, -1.0, 0], P.shape)), L[..., None]], -1), group=0)
    pr = np.array([(0.0, -1.405), (0.004, -1.398), (0.0095, -1.375), (0.024, -1.310), (0.040, -1.235), (0.0545, -1.165), (0.065, -1.11), (0.070, -1.065), (0.070, -1.03)]); y = np.r_[-1.405, -1.4035, -1.400, np.linspace(-1.39, -1.03, max(5, int(12 * q)))]; r = PchipInterpolator(pr[:, 1], pr[:, 0])(y); P, N, U, I = lathe(np.c_[r, y], max(8, int(26 * q))); m.add(P, N, U, I, STING, B['abd2'], group=0)
def arms(m, fur, q):
    for s, t in ((1, 'l'), (-1, 'r')):
        k = max(7, int(22 * q)); th = np.linspace(0, 2 * np.pi, k + 1); w = np.linspace(-np.pi / 2, 0, max(4, int(8 * q)))[:-1]; l = np.r_[0.080 * np.sin(w), np.linspace(0, ARM[0] + ARM[1] + 0.012, max(12, int(32 * q)))]; n = len(l)   # (어깨는 둥근 공이라 어디로 돌려도 틈이 없어요)
        r = np.interp(l, [0.0, 0.10, 0.28, 0.45, 0.62], [0.0800, 0.0765, 0.0675, 0.0605, 0.0570]); r[:len(w)] = 0.080 * np.cos(w)
        P = np.stack([np.repeat((SH[s][0] + s * l)[:, None], k + 1, 1), SH[s][1] + r[:, None] * np.cos(th), r[:, None] * np.sin(th)], -1); N = np.stack(np.broadcast_arrays(np.where(l < 0, s * l / 0.080, 0.0)[:, None], (np.where(l < 0, r / 0.080, 1.0))[:, None] * np.cos(th), (np.where(l < 0, r / 0.080, 1.0))[:, None] * np.sin(th)), -1); U = np.stack(np.meshgrid(l, th / (2 * np.pi) * TILE * 2, indexing='ij'), -1)
        d = np.repeat((l - ARM[0])[:, None], k + 1, 1); e = np.clip(1 - np.abs(d) / 0.125, 0, 1); e = e * e * (3 - 2 * e) * 0.96; W = np.stack([(1 - e) * (d < 0), e, (1 - e) * (d >= 0)], -1); L = (0.0185 * (0.55 + 0.45 * sm(-0.06, 0.02, l)) * (0.55 + 0.45 * sm(ARM[0] + ARM[1], ARM[0] + ARM[1] - 0.05, l)))[:, None] * np.ones(k + 1)
        fur.add(P, N, U, quads(n, k + 1), YELLOW, [B['arm' + t], B['elb' + t], B['fore' + t]], W, x=np.concatenate([np.broadcast_to([s * 0.75, 0, 0], P.shape), L[..., None]], -1), group=0)
        g = GL.mesh(q); h = [B['hand' + t]] + [B['f%s%d%d' % (t, f, j)] for f in range(3) for j in range(3)] + [B['t%s%d' % (t, j)] for j in range(2)] + [B['fore' + t]]; w4, b4 = g['w'], np.array(h)[g['b']]
        P = g['P'] * [s, 1, 1] + REST[h[0]]; i0 = m.n; m.add(P, g['N'] * [s, 1, 1], g['U'], g['I'], GLOVE, h[0], group=1 if s > 0 else 2); m.B[-1][:] = b4; m.W[-1][:] = w4

# ---------------- 창 ----------------
def ring(w, t, r, m=3):
    """둥글린 마름모의 테: 반너비 w, 반두께 t(모서리의 가운데까지), 모서리의 둥근 정도 r"""
    w, t = max(w, 1e-5), max(t, 1e-5); a = np.arctan2(w, t); P, N = [], []
    for k, (c, mid, half) in enumerate([((w, 0), 0, np.pi / 2 - (np.pi / 2 - a)), ((0, t), np.pi / 2, np.pi / 2 - a), ((-w, 0), np.pi, a), ((0, -t), 1.5 * np.pi, np.pi / 2 - a)]):
        for e in np.linspace(-half, half, m + 1): d = np.array([np.cos(mid + e), np.sin(mid + e)]); P.append(np.array(c) + r * d); N.append(d)
    P.append(P[0]); N.append(N[0]); return np.array(P), np.array(N)
def spear(m, q):
    n = max(8, int(26 * q)); y = np.r_[-0.93, -0.93, -0.926, -0.918, np.linspace(-0.90, 0.62, max(4, int(14 * q)))]; r = np.r_[0.0, 0.0215, 0.0275, 0.0308, np.interp(y[4:], [-0.9, 0.62], [0.0322, 0.0305])]; P, N, U, I = lathe(np.c_[r, y], n); N[0:2] = [0, -1, 0]; U = np.stack([np.broadcast_to(np.linspace(0, 2 * np.pi, n + 1), P.shape[:2]), P[..., 1]], -1); m.add(P + SPEAR_AT, N, U, I, WOOD, B['spear'], group=3)
    R = [(0.602, 0, 0, 0.0325), (0.600, 0, 0, 0.0390), (0.603, 0, 0, 0.0425), (0.611, 0, 0, 0.0445), (0.622, 0, 0, 0.0445), (0.640, 0, 0, 0.0425), (0.690, 0.001, 0.0, 0.0400), (0.706, 0.006, 0.002, 0.0365), (0.722, 0.021, 0.008, 0.0290), (0.740, 0.044, 0.018, 0.0205), (0.758, 0.068, 0.029, 0.0125), (0.770, 0.0815, 0.0350, 0.0080), (0.779, 0.0865, 0.0375, 0.0060), (0.790, 0.0855, 0.0375, 0.0050)]
    R += [(0.790 + (1.188 - 0.790) * k, 0.0855 * (1 - k), 0.0375 * (1 - k), 0.0050 * (1 - k) + 0.0012) for k in np.linspace(0, 1, max(3, int(8 * q)) + 1)[1:]] + [(1.1905, 0, 0, 0.0)]
    P, N = [], []
    for i, (y, w, t, r) in enumerate(R): p, nn = ring(w, t, r, 3 if q > 0.5 else 2); a, b = R[max(i - 1, 0)], R[min(i + 1, len(R) - 1)]; dy = b[0] - a[0]; sl = (b[1] + b[3] - a[1] - a[3]) / (dy if abs(dy) > 1e-6 else 1e-6); st = (b[2] + b[3] - a[2] - a[3]) / (dy if abs(dy) > 1e-6 else 1e-6); P.append(np.c_[p[:, 0], np.full(len(p), y), p[:, 1]]); N.append(nz(np.c_[nn[:, 0], -(np.abs(nn[:, 0]) * np.clip(sl, -3, 3) + np.abs(nn[:, 1]) * np.clip(st, -3, 3)), nn[:, 1]]))
    P, N = np.array(P), np.array(N); m.add(P + SPEAR_AT, N, np.stack([np.broadcast_to(np.linspace(0, 1, P.shape[1]), P.shape[:2]), P[..., 1]], -1), quads(*P.shape[:2]), RED, B['spear'], group=3)

# ---------------- 벌집 단지: 뚜껑(맨 위 고리와 손잡이)이 뒤로 젖혀져요 ----------------
COILS = [(0.2095, 0.0335, 0.166), (0.146, 0.0355, 0.203), (0.076, 0.0375, 0.229), (0.002, 0.0385, 0.2405), (-0.073, 0.0375, 0.2375), (-0.143, 0.0350, 0.2155), (-0.206, 0.0310, 0.1830), (-0.255, 0.0245, 0.1440)]
def hive(m, q):
    n = max(14, int(48 * q)); k = max(5, int(12 * q)); c = HIVE_AT
    def coil(y, h, r, a0=-1.32, a1=1.32, d=0.040): return [(r - d + d * np.cos(a), y + h * np.sin(a)) for a in np.linspace(a0, a1, k)]
    pr = [(0.0, -0.262), (0.085, -0.262), (0.094, -0.266), (0.103, -0.276)]
    for y, h, r in COILS[:0:-1]: pr += coil(y, h, r, a0=-1.32 if y > -0.25 else -1.55)
    y, h, r = COILS[1]; pr = pr[:-2] + [(r - 0.040 + 0.040 * np.cos(a), y + h * np.sin(a)) for a in np.linspace(1.0, 1.57, 4)] + [(0.158, 0.1800), (0.149, 0.1770), (0.1445, 0.170), (0.143, 0.155), (0.146, 0.08), (0.150, 0.0), (0.12, -0.12), (0.0, -0.14)]
    P, N, U, I = lathe(np.array(pr), n); inner = len(pr) - 5; i = np.arange(len(P)); row = np.repeat(i[:, None], n + 1, 1)
    m.add(P + c, N, U, I[(I // (n + 1)).min(1) < inner], HIVE, B['hive'], group=4); m.add(P + c, N, U, I[(I // (n + 1)).min(1) >= inner], WAX, B['hive'], group=4)
    y, h, r = COILS[0]; pr = [(0.0, 0.186), (0.110, 0.184), (0.126, 0.180)] + coil(y, h, r, -1.45, 1.05) + [(0.118, 0.2480), (0.094, 0.2585), (0.062, 0.2670), (0.030, 0.2715), (0.0, 0.2725)]; P, N, U, I = lathe(np.array(pr), n); m.add(P + c, N, U, I, HIVE, B['hlid'], group=5)
    a = np.linspace(-0.62, np.pi + 0.62, max(12, int(34 * q))); p = np.stack([0.098 * np.cos(a), 0.305 + 0.092 * np.sin(a), 0 * a], 1); P, N, U, I, _ = tube(p, 0.0175, max(6, int(14 * q))); m.add(P + c, N, U, I, HANDLE, B['handle'], group=6)

def build(q):
    """q: 얼마나 촘촘한지 (1이 가까이서 볼 것)"""
    m, fur = Mesh(), Mesh(); head(fur, q); eyes(m, q); mouth(m, q); crown(m, q); feelers(fur, q); torso(m, q); abdomen(m, fur, q); arms(m, fur, q); spear(m, q); hive(m, q); return m.done(), fur.done()
if __name__ == '__main__':
    a, b = build(1.0); print('skin', len(a['P']), 'points', len(a['I']), 'triangles; fur', len(b['P']), len(b['I'])); print(len(NAMES), 'bones'); print(a['P'].min(0), a['P'].max(0), np.isnan(a['P']).any(), np.isnan(a['N']).any(), np.isnan(b['P']).any(), np.isnan(b['N']).any())
