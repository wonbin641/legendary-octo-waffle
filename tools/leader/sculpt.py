"""The leader of stage 8's palace, sculpted from the owner's ten pictures ((다음 버전)): how wide he is at every height is read off
the picture from the front, how deep off the one from his right side, and what he looks like is laid on from the front, the
side and the back. Two statues come of it as well: his own, and his grandfather's (a long coat, glasses, an arm held out).

  python -I sculpt.py <pictures> <out>

<pictures>: back.png front.png side.png (the whole man), hback.png hside.png hfront.png (his bust). <out>: leader_N.bin
statue_N.bin (Godot makes the meshes: pack.gd), leader_skin.png, leader_bump.png. Needs numpy, pillow, scipy (README.md).
Pixels below are of the pictures shrunk to a long side of 1000; metres are the game's: he faces -z, his right hand is at +x."""
import sys, struct, numpy as np
from PIL import Image
from scipy import ndimage as nd

S = 1.72 / 877.0            # metres a pixel, the whole man from the front
SZ = 1.72 / 884.0           # ... and from the side
HS = 0.000488; HZ = 0.000495   # ... his bust, from the front and from the side
A = 2048                    # the atlas
Y = lambda py: (955.0 - np.asarray(py, float)) * S
HY = lambda py: 1.719 - (np.asarray(py, float) - 103.0) * HS
Z = lambda px: (325.0 - np.asarray(px, float)) * SZ
HZZ = lambda px: -0.14 + (747.0 - np.asarray(px, float)) * HZ
smooth = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))

HIPS, SPINE, CHEST, NECK, HEAD, T1, T2, CLL, UAL, FAL, HAL, CLR, UAR, FAR, HAR, THL, SHL, FTL, TOL, THR, SHR, FTR, TOR = range(23)
def rest():
    r = [(0, .90, 0), (0, 1.02, 0), (0, 1.20, .02), (0, 1.43, .03), (0, 1.505, .02), (0, 1.6, .06), (0, 1.5, .08)]
    for s in (-1, 1): r += [(.03 * s, 1.40, .03), (.19 * s, 1.385, .062), (.272 * s, 1.088, .045), (.298 * s, .84, -.016)]
    for s in (-1, 1): r += [(.11 * s, .87, 0), (.118 * s, .47, .02), (.143 * s, .085, .048), (.147 * s, .034, -.09)]
    return np.array(r)
R = rest()

# ---- the pictures ----
class Pic:
    def __init__(s, path):
        im = Image.open(path).convert("RGB"); s.k = max(im.size) / 1000.0
        s.a = np.asarray(im, float) / 255.0
    def at(s, x, y):   # (colours at places given in the shrunk picture's pixels)
        c = [np.clip(np.asarray(y) * s.k, 0, s.a.shape[0] - 1), np.clip(np.asarray(x) * s.k, 0, s.a.shape[1] - 1)]
        return np.stack([nd.map_coordinates(s.a[..., i], c, order=1) for i in range(3)], -1)

# ---- the shapes: each a grid of points (rows down, columns round), with weights, a kind and a place in the atlas ----
class Part:
    def __init__(s, name, P, rect, kind, W, closed=True, paint=None): s.name, s.P, s.rect, s.kind, s.W, s.closed, s.paint = name, P, rect, kind, W, closed, paint

def ring(hw, zf, zb, n, C, cx=0.0, e2=None):
    """a slice through him: half as wide as hw, from zf (his front) to zb, as square as n; C + 1 points from his back, by his left, round"""
    a = np.linspace(-np.pi, np.pi, C + 1); s, c = np.sin(a), np.cos(a); m = (zf + zb) / 2; d = (zb - zf) / 2
    e = np.where(c > 0, 2 / n, 2 / (e2 or n))
    return np.stack([cx + hw * np.sign(s) * np.abs(s) ** e, np.zeros_like(a), m - d * np.sign(c) * np.abs(c) ** e], -1)   # (a = 0 his front)

def tab(rows, py): rows = np.array(rows, float); return [np.interp(py, rows[:, 0], rows[:, i]) for i in range(1, rows.shape[1])]
def soft(v, k): return nd.gaussian_filter1d(v, k, mode="nearest") if k > 0 else v

def blend(a, b, t): t = np.clip(t, 0, 1); return [(a, 1 - t), (b, t)]
def mixw(shape, *items):
    w = np.zeros(shape + (23,))
    for b, x in items: w[..., b] += x
    return w

# his head: [picture's row, half its width (without the ears), its front, its back (r8's pixels, the row of the side picture)]
HEAD_W = [[101, 30], [104, 78], [110, 108], [118, 128], [130, 146], [146, 162], [166, 176], [186, 186], [206, 190], [246, 190], [286, 187], [320, 180], [350, 178], [390, 177], [430, 177],
          [470, 176], [500, 175], [530, 172], [560, 166], [585, 159], [610, 149], [630, 138], [650, 128], [680, 122], [720, 124], [780, 128]]
SIDE_Y = [[101, 69], [200, 178], [376, 345], [449, 430], [480, 452], [543, 500], [590, 540], [650, 606], [700, 650], [780, 720]]
FRONT = [[69, 545], [73, 580], [80, 608], [91, 628], [111, 646], [131, 658], [151, 667], [172, 672], [183, 667], [200, 674], [220, 686], [250, 699], [280, 709], [300, 712], [325, 711], [345, 709], [362, 712], [380, 720], [391, 727], [411, 740],
         [428, 746], [438, 745], [448, 734], [456, 721], [466, 720], [478, 724], [488, 727], [496, 722], [500, 719], [506, 721], [514, 721], [524, 713], [536, 704], [551, 701], [571, 697], [585, 688], [600, 670], [615, 640], [628, 610], [645, 590], [680, 572], [720, 566]]
BASE = [[325, 709], [345, 704], [391, 706], [428, 707], [456, 708], [478, 709], [500, 709], [524, 707], [545, 702]]   # (...as if he had no nose and no lips)
BACK = [[69, 470], [73, 440], [80, 412], [91, 388], [111, 350], [131, 327], [151, 311], [171, 302], [200, 299], [251, 298], [298, 299], [340, 303], [371, 309], [391, 306], [404, 314], [414, 317], [428, 314], [460, 314], [520, 318], [720, 322]]

def head(nv, nu, il=False):
    t = np.linspace(0, 1, nv); py = 101 + 679 * (0.55 * t + 0.45 * t ** 2 * (3 - 2 * t)); py[:max(3, nv // 12)] = np.linspace(101, 118, max(3, nv // 12)); py = np.sort(py)
    hw, = tab(HEAD_W, py); sy, = tab(SIDE_Y, py); f, = tab(FRONT, sy); b0, = tab(BACK, sy); inb = (sy > 325) & (sy < 545); base = np.where(inb, tab(BASE, sy)[0], f)
    hw = hw * HS; zf = HZZ(f); zs = HZZ(base); zb = HZZ(b0); y = HY(py); rows = []
    # columns: closer together over the face
    a = np.linspace(-1, 1, nu + 1); a = np.pi * a * (0.5 + 0.5 * a * a)
    for i in range(nv):
        s, c = np.sin(a), np.cos(a); zf_, zb_ = zs[i], zb[i]; m = zb_ - 0.5 * (zb_ - zf_); top = smooth(200, 110, py[i])
        ef = 2 / (2.35 + 0.5 * top); eb = 2 / (2.5 + 0.6 * top)
        x = hw[i] * np.sign(s) * np.abs(s) ** np.where(c > 0, ef, eb); z = m - (zb_ - zf_) / 2 * np.sign(c) * np.abs(c) ** np.where(c > 0, ef, eb)
        P = np.stack([x, np.full_like(x, y[i]), z], -1); fr = c > 0
        nose = zf[i] - zs[i]; w = np.interp(py[i], [350, 380, 430, 455, 478, 492, 510, 545, 575], [.0075, .0085, .012, .0165, .017, .008, .021, .024, .024])
        g = np.exp(-(np.abs(x) / w) ** (2.6 if 440 < py[i] < 486 else 2.0)); P[:, 2] += np.where(fr, nose * g, 0)
        for sx in (-1, 1):   # the eyes' hollows and the balls in them, the brows, the cheeks, the corners by the nose and the mouth
            def bump(cx, cy, rx, ry, h): P[:, 2] += np.where(fr, -h * np.exp(-((x - sx * cx) / rx) ** 2 - ((py[i] - cy) * HS / ry) ** 2), 0)
            bump(.030, 378, .016, .0105, -.0062); bump(.0365, 377, .0115, .0058, .0036); bump(.034, 340, .020, .007, .0022); bump(.040, 450, .022, .020, .0045); bump(.024, 505, .007, .016, -.0022); bump(.052, 540, .018, .022, .003)
        if il:   # (the grandfather: a longer face, the hair combed back and lower)
            P[:, 0] *= 0.93 + 0.05 * smooth(300, 160, py[i]); P[:, 0] *= 1 - 0.05 * smooth(470, 600, py[i]) * smooth(700, 640, py[i])
            P[:, 1] -= 0.012 * smooth(200, 101, py[i]); P[:, 2] += 0.010 * smooth(230, 130, py[i]) * (c > 0)
        rows.append(P)
    P = np.array(rows)
    y = P[..., 1]; nk = smooth(1.475, 1.43, y); hd = smooth(1.40, 1.50, y + np.clip(P[..., 2], -.05, .05) * -0.4)
    W = np.zeros(P.shape[:2] + (23,)); W[..., HEAD] = hd; W[..., NECK] = 1 - hd
    return Part("head", P, (0, 0, 1024, 1024), .4, W), py

EAR = (455, 391, 41, 72)   # (its middle and half its size in the side picture)
def ears(nv, nu):
    out = []
    for sx in (1, -1):
        rows = []; r = np.linspace(0, 1, nv)
        for ri in np.concatenate([r, r[::-1] * 0.98]):
            a = np.linspace(0, 2 * np.pi, nu + 1); front = len(rows) < nv
            ex = np.cos(a) * ri * (1 - 0.16 * np.sin(a) * -1 * 0); ey = np.sin(a) * ri; ex = ex * (1.0 - 0.22 * np.clip(-ey, 0, 1))   # (ex back +, ey up +; narrower at the lobe)
            h = (0.0035 * np.exp(-((ri - .86) / .12) ** 2) - 0.006 * np.exp(-((ex + .15) ** 2 + (ey + .1) ** 2) / .12)) if front else np.full_like(a, -0.0075) * (1 - ri ** 4)
            u = ex * EAR[2] * HZ; v = ey * EAR[3] * HZ
            back = np.clip(ex + 1, 0, 2) / 2   # (stands off his head toward its back edge)
            P = np.stack([sx * (0.0835 + 0.021 * back ** 1.2 + h), 1.719 - (tab(np.array(SIDE_Y)[:, ::-1], EAR[1])[0] - 103) * HS + v, HZZ(EAR[0]) + u], -1); rows.append(P)
        P = np.array(rows); W = mixw(P.shape[:2], (HEAD, 1.0)); out.append(Part("ear", P, (1792, 1024, 256, 384), .4, W))
    return out

JACKET = [[211, 293, 373, 270, 360], [215, 276, 391, 266, 363], [219, 258, 408, 262, 366], [224, 242, 425, 257, 369], [231, 227, 440, 249, 373], [242, 218, 449, 240, 378], [258, 216, 451, 234, 388], [280, 219, 448, 230, 401], [300, 222, 445, 228, 411],
          [350, 224, 444, 230, 428], [400, 221, 447, 232, 440], [450, 219, 448, 231, 448], [500, 218, 449, 227, 452], [545, 217, 450, 224, 454], [580, 217, 450, 224, 454], [590, 218, 449, 226, 453]]
def trunk_w(P):
    y = P[..., 1]; ax = np.abs(P[..., 0]); lo = np.clip((y - .97) / .12, 0, 1); hi = np.clip((y - 1.1) / .16, 0, 1); W = np.zeros(P.shape[:2] + (23,))
    W[..., CHEST] = hi; W[..., SPINE] = lo * (1 - hi); W[..., HIPS] = (1 - lo) * (1 - hi)
    sh = smooth(.10, .20, ax) * smooth(1.24, 1.36, y) * .85; W *= (1 - sh)[..., None]
    for sx, cl in ((-1, CLL), (1, CLR)): on = np.where(P[..., 0] * sx > 0, sh, 0); W[..., cl] += .7 * on; W[..., cl + 1] += .3 * on
    nk = smooth(1.41, 1.45, y) * smooth(.13, .09, ax) * .4; W *= (1 - nk)[..., None]; W[..., NECK] += nk
    leg = smooth(.90, .70, y) * smooth(.01, .12, ax) * .55; W *= (1 - leg)[..., None]
    for sx, th in ((-1, THL), (1, THR)): W[..., th] += np.where(P[..., 0] * sx > 0, leg, 0)
    return W
def jacket(nv, nu, il=False):
    rows = [list(r) for r in JACKET]
    if il: rows[-3:] = [[545, 215, 452, 222, 456], [640, 207, 460, 214, 458], [760, 196, 471, 206, 460], [772, 197, 470, 208, 459]]   # (the long coat)
    end = rows[-1][0]; t = np.linspace(0, 1, nv - 2); py = np.concatenate([211 + (end - 211) * (t ** 1.35), [end + 1, end - 14]])
    xl, xr, zb, zf = tab(rows, py); hw = (xr - xl) / 2 * S; hw[-2] -= .008; hw[-1] -= .016; zb, zf = Z(zb), Z(zf); zb[-2:] -= [.008, .016]; zf[-2:] += [.008, .016]
    P = np.array([ring(hw[i], zf[i], zb[i], 2.35, nu, e2=2.6) for i in range(nv)]); P[..., 1] = Y(py)[:, None]
    # the shoulders fall away to the sides: a slice there is not level
    d = np.abs(P[..., 0]); P[..., 1] += np.where(np.arange(nv) < 1, 0, 0)[:, None]
    a = np.linspace(-np.pi, np.pi, nu + 1); fold = .0022 * np.sin(a * 9 + py[:, None] * .05) * smooth(300, 420, py)[:, None]; P[..., 0] += np.sin(a) * fold; P[..., 2] -= np.cos(a) * fold
    P[..., 2] -= .004 * np.exp(-(P[..., 0] / .012) ** 2) * (np.cos(a) > 0) * smooth(230, 260, py)[:, None]   # (the placket)
    return Part("jacket", P, (1024, 0, 1024, 1024), .05, trunk_w(P)), py

def collar(nv, nu):
    # [round from his front (degrees), the top edge (x, y, z), the bottom edge]
    K = [[4, (.004, 1.408, -.072), (.014, 1.392, -.100)], [16, (.016, 1.420, -.070), (.046, 1.357, -.108)], [30, (.030, 1.434, -.066), (.064, 1.366, -.104)], [55, (.052, 1.458, -.050), (.088, 1.402, -.076)], [80, (.070, 1.480, -.018), (.099, 1.436, -.028)],
         [105, (.076, 1.492, .018), (.100, 1.452, .022)], [135, (.062, 1.503, .058), (.084, 1.462, .072)], [180, (0, 1.508, .082), (0, 1.464, .108)]]
    ang = np.array([k[0] for k in K], float); t = np.linspace(-180 + 0, 180, nu + 1); rows = []
    prof = [(0.35, -.010), (.08, -.007), (0, 0.0), (.06, .005), (.3, .007), (.65, .007), (.96, .006), (1.0, .002), (.97, -.004)]
    q = np.abs(t); q = 4 + (q / 180) ** 1.15 * 176
    T = np.stack([np.interp(q, ang, [k[1][i] for k in K]) for i in range(3)], -1); B = np.stack([np.interp(q, ang, [k[2][i] for k in K]) for i in range(3)], -1)
    for i in range(3): T[:, i] = soft(T[:, i], nu / 90); B[:, i] = soft(B[:, i], nu / 160)
    sg = np.sign(t); sg[sg == 0] = 1; T[:, 0] *= sg; B[:, 0] *= sg
    out = np.stack([T[:, 0], np.full(nu + 1, .03), T[:, 2] - .012], -1); out /= np.linalg.norm(out, axis=1)[:, None]
    for v, h in prof: rows.append(T + (B - T) * v + out * h)
    P = np.array(rows); W = mixw(P.shape[:2], (CHEST, .6), (NECK, .4)); return Part("collar", P, (0, 1664, 1536, 192), .05, W)

LEG = [[520, 226, 331, 242, 408], [590, 224, 332, 241, 406], [640, 224, 330, 243, 398], [700, 225, 324, 246, 384], [750, 225, 317, 248, 372], [800, 223, 311, 249, 360], [850, 222, 306, 250, 354], [890, 221, 302, 251, 352], [914, 221, 299, 252, 353], [921, 223, 297, 254, 351]]
def leg(sx, nv, nu):
    t = np.linspace(0, 1, nv - 1); py = np.concatenate([520 + 401 * t, [905]]); xo, xi, zb, zf = tab(LEG, py); hw = (xi - xo) / 2 * S; c = (333 - (xo + xi) / 2) * S; hw[-1] -= .012; zb, zf = Z(zb), Z(zf); zb[-1] -= .012; zf[-1] += .012
    P = np.array([ring(hw[i], zf[i], zb[i], 2.15, nu, cx=c[i] * sx) for i in range(nv)]); P[..., 1] = Y(py)[:, None]; a = np.linspace(-np.pi, np.pi, nu + 1)
    fold = .0045 * np.sin(py[:, None] * .22 + a * 1.5) * smooth(840, 915, py)[:, None] + .003 * np.sin(py[:, None] * .11 + a * 2) * np.exp(-((py - 715) / 50) ** 2)[:, None]; P[..., 0] += np.sin(a) * fold; P[..., 2] -= np.cos(a) * fold
    P[..., 2] -= .004 * np.exp(-(a / .16) ** 2) * smooth(900, 700, py)[:, None]   # (the crease)
    th = THL if sx < 0 else THR; y = P[..., 1]; W = np.zeros(P.shape[:2] + (23,)); up = np.clip((y - .85) / .1, 0, 1); kn = np.clip((y - .41) / .12, 0, 1); an = np.clip((y - .07) / .06, 0, 1)
    W[..., HIPS] = up; W[..., th] = (1 - up) * kn; W[..., th + 1] = (1 - up) * (1 - kn) * an; W[..., th + 2] = (1 - up) * (1 - kn) * (1 - an)
    return Part("leg", P, (0 if sx > 0 else 512, 1024, 512, 640), .05, W)

ARM = [[238, 238, 14, 291, 26], [243, 234, 20, 291, 33], [252, 229, 24, 290, 39], [268, 222, 26, 288, 43], [300, 212, 25, 285, 45], [350, 200, 26, 285, 45], [400, 194, 28, 303, 38], [450, 188, 28, 317, 34], [500, 182, 27, 329, 31], [524, 180, 27, 333, 29], [528, 180, 26, 334, 28]]
def arm(sx, nv, nu):
    t = np.linspace(0, 1, nv - 2); py = np.concatenate([[238], 238 + 290 * t ** 1.2, [515]]); cx, hw, cz, hd = tab(ARM, py); hw *= S; hd *= SZ; hw[0] *= .2; hd[0] *= .2; hw[-1] -= .010; hd[-1] -= .010
    P = np.array([ring(hw[i], Z(cz[i]) - hd[i], Z(cz[i]) + hd[i], 2.1, nu, cx=(333 - cx[i]) * S * sx) for i in range(nv)]); P[..., 1] = Y(py)[:, None]; a = np.linspace(-np.pi, np.pi, nu + 1)
    fold = .004 * np.sin(py[:, None] * .16 + a * 1.3) * np.exp(-((py - 405) / 45) ** 2)[:, None] + .002 * np.sin(a * 3 + py[:, None] * .05); P[..., 0] += np.sin(a) * fold; P[..., 2] -= np.cos(a) * fold
    ua = UAL if sx < 0 else UAR; y = P[..., 1]; W = np.zeros(P.shape[:2] + (23,)); el = np.clip((y - 1.045) / .09, 0, 1); inn = smooth(.20, .13, np.abs(P[..., 0])) * smooth(1.30, 1.38, y)
    W[..., ua] = el * (1 - inn); W[..., ua - 1] = el * inn; W[..., ua + 1] = 1 - el
    return Part("arm", P, (1024 if sx > 0 else 1408, 1024, 384, 640), .05, W)

def tube(path, r, C, front):
    path = np.array(path, float); r = np.asarray(r, float); d = np.gradient(path, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; f = np.array(front, float); rows = []
    for p, rr, dd in zip(path, r, d):
        u = f - dd * f.dot(dd); u /= np.linalg.norm(u); v = np.cross(dd, u); a = np.linspace(-np.pi, np.pi, C + 1); rr = np.broadcast_to(rr, 2); rows.append(p + np.outer(np.cos(a), u) * rr[0] + np.outer(np.sin(a), v) * rr[1])
    return np.array(rows)
def hand(sx, q):
    ha = HAL if sx < 0 else HAR; W0 = R[ha]; D = W0 - R[ha - 1]; D /= np.linalg.norm(D); Pn = np.array([-sx, 0, 0.]); Pn -= D * Pn.dot(D); Pn /= np.linalg.norm(Pn); Tf = np.cross(D, Pn); Tf *= -1 if Tf[2] > 0 else 1
    k = 1.06; parts = []; C = max(6, int(14 * q)); rect = (1792, 1408, 256, 128)
    def add(P):
        s = (P - W0) @ D; t = np.clip((s + .02) / .035, 0, 1); parts.append(Part("hand", P, rect, .4, mixw(P.shape[:2], (ha - 1, 1 - t), (ha, t))))
    add(tube([W0 + D * z * k for z in (-.05, -.02, .0, .02, .045, .07, .088, .096)], [(.029, .023), (.0285, .022), (.031, .021), (.037, .021), (.0425, .0195), (.0435, .0175), (.039, .013), (.02, .005)], C, Tf))
    for i in range(4):
        ln = [.96, 1.03, .97, .8][i] * k; fw = [1.1, 1.12, 1.06, .95][i] * k; p = W0 + D * .088 * k + Tf * (.0305 - i * .0202) * k; d = D.copy(); pts = [p - D * .012]; rs = [.0106 * fw]
        for j in range(3):
            pn = Pn - d * Pn.dot(d); pn /= np.linalg.norm(pn); a = [.5, .8, .5][j]; d = d * np.cos(a) + pn * np.sin(a); L = [.042, .027, .021][j] * ln
            pts += [p + d * L * .5, p + d * L * (.86 if j == 2 else 1)]; rs += [[.0103, .0097, .0094][j] * fw, [.0104, .0097, .0072][j] * fw]; p = p + d * L
        pts.append(p); rs.append(.002); add(tube(pts, rs, max(5, int(9 * q)), Pn))
    p = W0 + D * .03 * k + Tf * .034 * k + Pn * .008; d = D * .72 + Tf * .5 + Pn * .42; d /= np.linalg.norm(d); add(tube([p - d * .012, p + d * .018, p + d * .04, p + d * .058 + Pn * .004, p + d * .068 + Pn * .007, p + d * .073 + Pn * .009], [.0135, .0135, .0122, .0115, .009, .002], max(5, int(9 * q)), Pn))
    return parts

def shoe(sx, nv, nu):
    # [along (from the heel to the toe), half its width, how high]
    K = np.array([[250, 6, .02], [253, 20, .062], [262, 27, .098], [285, 29, .108], [305, 30, .098], [325, 32, .078], [345, 35, .062], [365, 36, .052], [382, 32, .044], [393, 20, .032], [397, 5, .016]]); t = np.linspace(0, 1, nv); q = np.interp(t, np.linspace(0, 1, len(K)), np.arange(len(K)))
    z, hw, h = [np.interp(q, np.arange(len(K)), K[:, i]) for i in range(3)]; a = np.linspace(-np.pi, np.pi, nu + 1); rows = []; cz = .043
    for i in range(nv):
        x = hw[i] * S * .92 * np.sign(np.sin(a)) * np.abs(np.sin(a)) ** .8; y = np.where(np.cos(a) > 0, h[i] * .25 + h[i] * .75 * np.abs(np.cos(a)) ** .9, h[i] * .25 * (1 - np.abs(np.cos(a)) ** .35)); zz = np.full_like(x, Z(z[i])); y = np.maximum(y, .002)
        yaw = -.2 * sx; dz = zz - cz; rows.append(np.stack([.143 * sx + x * np.cos(yaw) + dz * np.sin(yaw), y, cz - x * np.sin(yaw) + dz * np.cos(yaw)], -1))
    P = np.array(rows); ft = FTL if sx < 0 else FTR; toe = smooth(-.06, -.12, P[..., 2]); return Part("shoe", P, (1792, 1536, 256, 128), .2, mixw(P.shape[:2], (ft, 1 - toe), (ft + 1, toe)))

def specs(q):
    out = []; W = lambda P: mixw(P.shape[:2], (HEAD, 1.0)); a = np.linspace(0, 2 * np.pi, 25)
    for sx in (-1, 1):
        path = np.stack([sx * .035 + .0245 * np.cos(a), HY(379) + .019 * np.sin(a), np.full(25, -.128) + .012 * np.abs(np.cos(a) * .5 + .5 * sx * 0 + .0) + .3 * np.clip(np.abs(sx * .035 + .0245 * np.cos(a)) - .045, 0, 1)], -1); out.append(tube(path, np.full(25, .0026), 6, (0, 0, 1)))
        out.append(tube([(sx * .060, HY(374), -.118), (sx * .078, HY(374), -.09), (sx * .086, HY(376), .0)], [.0024] * 3, 6, (0, 1, 0)))
    out.append(tube([(-.011, HY(374), -.133), (0, HY(371), -.137), (.011, HY(374), -.133)], [.0024] * 3, 6, (0, 1, 0))); return [Part("specs", P, (1792, 1536, 256, 128), .9, W(P)) for P in out]

def body(q, il=False):
    n = lambda k, lo=6: max(lo, int(round(k * q))); parts = []
    h, _ = head(n(110, 16), n(96, 14), il); parts.append(h); parts += ears(n(7, 3), n(20, 8)); j, _ = jacket(n(44, 12), n(56, 14), il); parts.append(j); parts.append(collar(9, n(72, 16)))
    for sx in (-1, 1): parts += [leg(sx, n(30, 9), n(26, 8)), arm(sx, n(30, 9), n(24, 8)), shoe(sx, n(16, 7), n(18, 8))] + hand(sx, q)
    if il: parts += specs(q)
    return parts

def normals(P, closed=True):
    du = np.gradient(P, axis=1); dv = np.gradient(P, axis=0) if len(P) > 2 else P[1:] - P[:-1]
    if closed: du[:, 0] = du[:, -1] = (P[:, 1] - P[:, -2]) / 2
    n = np.cross(dv, du); mid = P.mean(1, keepdims=True); l = np.linalg.norm(n, axis=2, keepdims=True); n = np.where(l > 1e-12, n / np.maximum(l, 1e-12), 0)
    s = np.sign((n * (P - mid)).sum()); n *= s if s else 1; return n, du / np.maximum(np.linalg.norm(du, axis=2, keepdims=True), 1e-12), s

# ---- what he looks like: every part's patch of the atlas, laid on from the pictures ----
def grow(P, h, w): """a grid of points, as fine as its patch""" ; v = np.linspace(0, P.shape[0] - 1, h); u = np.linspace(0, P.shape[1] - 1, w); g = np.meshgrid(v, u, indexing="ij"); return np.stack([nd.map_coordinates(P[..., i], g, order=1) for i in range(3)], -1)
def paint(parts, pics):
    im = np.zeros((A, A, 3)); done = set()
    for p in parts:
        if p.rect in done: continue
        done.add(p.rect); x0, y0, w, h = p.rect; P = grow(p.P, h, w); N, _, _ = normals(p.P); N = grow(N, h, w); N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9); x, y, z = P[..., 0], P[..., 1], P[..., 2]
        if p.name in ("head",):
            py = 103 + (1.719 - y) / HS; sy = np.interp(py, *np.array(SIDE_Y, float).T); px = 500 - x / HS; sx = 747 - (z + .14) / HZ
            f = pics["hfront"].at(np.clip(px, 500 - 176, 500 + 176), py); s = pics["hside"].at(np.clip(sx, 304, 700), sy); s = np.where((np.abs(sx - 455) < 52)[..., None] & (np.abs(sy - 391) < 82)[..., None], pics["hside"].at(np.where(sx < 455, 398, 512), sy), s)
            b = pics["hback"].at(500 + x / (HS * 1.157), np.clip(87 + (py - 103) / 1.157, 100, 452))
            wf = np.clip(-N[..., 2] - .12, 0, 1) ** 1.6 * smooth(-.02, -.045, z); ws = np.clip(np.abs(N[..., 0]), 0, 1) ** 2.2 * .55 + .02; wb = np.clip(N[..., 2] - .05, 0, 1) ** 1.6 * smooth(.0, .03, z)
            wf = np.where(py > 690, wf + ws, wf)
            for w_, c in ((wf, 1.0), (ws, 1.0), (wb, 1.0)): pass
            s = s * np.array([1.06, 1.05, 1.03]); b = b * np.array([1.12, 1.06, 1.0]); T = (wf + ws + wb)[..., None]; c = (f * wf[..., None] + s * ws[..., None] + b * wb[..., None]) / T
            lum = c.mean(-1); low = smooth(652, 700, py)[..., None]; c = c * (1 - low) + np.array([.55, .37, .29]) * low   # (down inside his collar: skin, not the shirt)
        elif p.name == "ear":
            u = np.linspace(0, 2 * np.pi, w); r = np.linspace(0, 2, h); r = np.where(r > 1, 2 - r, r)[:, None]; c = pics["hside"].at(EAR[0] - np.cos(u) * r * EAR[2] * (1.0 - .22 * np.clip(-np.sin(u) * r, 0, 1)) * .96, EAR[1] - np.sin(u) * r * EAR[3] * .96); c = c * np.where(np.linspace(0, 2, h) > 1, .8, 1.06)[:, None, None]
        elif p.name == "hand": rng = np.random.default_rng(3); c = np.array([.72, .505, .405]) * (1 + .05 * nd.gaussian_filter(rng.normal(size=(h, w)), 6)[..., None] * 6)
        elif p.name == "shoe": c = np.zeros((h, w, 3)) + np.array([.055, .055, .06]); a = np.linspace(-np.pi, np.pi, w); c[:, np.abs(a) > 1.75] = .028
        elif p.name == "specs": continue
        else:
            py = 955 - y / S; fx = 333 - x / S; fy = py; bx = 333 + x / S; by = 66 + (py - 78) * (962 - 66) / 885.
            if p.name == "jacket": fy = np.maximum(py, 268); by = np.maximum(by, 250); e = np.interp(py, [r[0] for r in JACKET], [r[1] for r in JACKET]) + 9; fx = np.clip(fx, e, 666 - e); bx = np.clip(bx, e, 666 - e)
            if p.name == "arm": fy = np.minimum(py, 518); by = np.minimum(by, 519); o = np.interp(py, [r[0] for r in ARM], [r[1] - r[2] for r in ARM]); i = np.interp(py, [r[0] for r in ARM], [r[1] + r[2] for r in ARM]); g = 333 - np.abs(x) / S; g = np.clip(g, o + 7, i - 6); fx = np.where(x > 0, g, 666 - g); bx = 666 - fx + np.where(x > 0, 3, -3)
            if p.name == "leg": o = np.interp(py, [r[0] for r in LEG], [r[1] for r in LEG]) + 6; i = np.interp(py, [r[0] for r in LEG], [r[2] for r in LEG]) - 6; g = np.clip(333 - np.abs(x) / S, o, i); fx = np.where(x > 0, g, 666 - g); bx = 666 - fx; fy = np.maximum(py, 596); by = np.maximum(by, 596)
            f = pics["front"].at(fx, fy); b = pics["back"].at(bx, by); wf = np.clip(.5 - N[..., 2] * 1.6, 0, 1)
            c = f * wf[..., None] + b * (1 - wf)[..., None]
            if p.name == "collar":   # (from his bust: sharper, and the side of it seen from the side)
                hy = 103 + (1.719 - y) / HS; sy = np.interp(hy, *np.array(SIDE_Y, float).T); v = np.linspace(0, 8, h)[:, None]; hy = hy + 10 * smooth(4, 1, v); sy = sy + 14 * smooth(4, 1, v)
                f = pics["hfront"].at(500 - x / HS, hy); s = pics["hside"].at(747 - (z + .14) / HZ, sy); b = pics["hback"].at(500 + x / (HS * 1.157), 87 + (hy - 103) / 1.157)
                wf = smooth(-.035, -.062, z); wb = smooth(.045, .075, z); c = f * wf[..., None] + b * wb[..., None] + s * (1 - wf - wb)[..., None]
                red = (c[..., 0] - c[..., 2] > .09)[..., None]; plain = np.array([.155, .15, .165]); c = np.where(red | (c.mean(-1) > .42)[..., None], plain, c)
            if p.name == "arm":   # (its outer side from the side's picture)
                sz = 325 - z / SZ; s = pics["side"].at(sz, py * 1.0); ws = np.clip(N[..., 0] * np.sign(x.mean()) - .45, 0, 1)[..., None] * 1.7; ws = np.clip(ws, 0, 1) * (py > 262)[..., None]; c = c * (1 - ws) + s * ws
            if p.name == "collar": v = np.linspace(0, 8, h); c[v < 1.7] = np.array([.80, .79, .76]) if False else c[v < 1.7] * .7
        im[y0:y0 + h, x0:x0 + w] = c
    return np.clip(im, 0, 1)

def bumps(im, parts):
    g = im.mean(-1); e = nd.gaussian_filter(g, 1.2) - nd.gaussian_filter(g, 9); k = np.zeros((A, A)); seen = set()
    for p in parts: x0, y0, w, h = p.rect; k[y0:y0 + h, x0:x0 + w] = {"head": 5.0, "ear": 5.0, "hand": 1.0}.get(p.name, 7.0)
    e *= k; sx = -nd.sobel(e, 1); sy = -nd.sobel(e, 0); o = np.stack([.5 + np.clip(sx, -.45, .45), .5 + np.clip(sy, -.45, .45), np.clip(.8 + 1.5 * (nd.gaussian_filter(g, 2) - nd.gaussian_filter(g, 22)), 0, 1)], -1); return o

def pose(V, N, W, turns):
    """points moved with their bones: turns = {bone: a 3x3 turn about its joint, its children along}"""
    par = [-1, 0, 1, 2, 3, 4, 5, 2, 7, 8, 9, 2, 11, 12, 13, 0, 15, 16, 17, 0, 19, 20, 21]; G = []; O = []
    for b in range(23):
        t = turns.get(b, np.eye(3)); g = t if par[b] < 0 else G[par[b]] @ t; o = R[b] if par[b] < 0 else O[par[b]] + G[par[b]] @ (R[b] - R[par[b]]); G.append(g); O.append(o)
    out = np.zeros_like(V); no = np.zeros_like(N)
    for b in range(23): out += W[:, b:b + 1] * ((V - R[b]) @ G[b].T + O[b]); no += W[:, b:b + 1] * (N @ G[b].T)
    return out, no / np.maximum(np.linalg.norm(no, axis=1)[:, None], 1e-9)
def rot(axis, deg): a = np.radians(deg); c, s = np.cos(a), np.sin(a); return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[axis])

def write(path, parts, turns=None):
    V, N, T, UV, K, W, I = [], [], [], [], [], [], []; o = 0
    for p in parts:
        nv, nu = p.P.shape[:2]; n, t, s = normals(p.P); x0, y0, w, h = p.rect; u, v = np.meshgrid(np.linspace(1.5, w - 1.5, nu), np.linspace(1.5, h - 1.5, nv)); V.append(p.P.reshape(-1, 3)); N.append(n.reshape(-1, 3)); T.append(t.reshape(-1, 3)); UV.append(np.stack([(x0 + u) / A, (y0 + v) / A], -1).reshape(-1, 2)); K.append(np.full(nv * nu, p.kind)); W.append(p.W.reshape(-1, 23))
        i, j = np.meshgrid(np.arange(nv - 1), np.arange(nu - 1), indexing="ij"); a = o + i * nu + j; q = [a, a + nu, a + nu + 1, a, a + nu + 1, a + 1]; f = np.stack(q, -1).reshape(-1, 3); vv = np.concatenate(V); g = np.cross(vv[f[:, 2]] - vv[f[:, 0]], vv[f[:, 1]] - vv[f[:, 0]]); nn = np.concatenate(N)[f].sum(1); d = (g * nn).sum(1); f = np.where((d < 0)[:, None], f[:, ::-1], f); f = f[np.linalg.norm(g, axis=1) > 1e-11]; I.append(f); o += nv * nu
    V, N, T, UV, K, W, I = map(np.concatenate, (V, N, T, UV, K, W, I))
    if turns is not None: V, N = pose(V, N, W, turns)
    ix = np.argsort(-W, 1)[:, :4]; ww = np.take_along_axis(W, ix, 1); ww /= ww.sum(1, keepdims=True)
    # how open to the sky each point is: near the parts that stand over it, darker
    ao = np.ones(len(V)); y = V[:, 1]
    with open(path, "wb") as f:
        f.write(struct.pack("<II", len(V), len(I)))
        for a in (V, N, T, UV): f.write(a.astype("<f4").tobytes())
        f.write(K.astype("<f4").tobytes()); f.write(ix.astype("<f4").tobytes()); f.write(ww.astype("<f4").tobytes()); f.write(I.astype("<i4").tobytes())
    print(path, len(V), "corners", len(I), "faces")

if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]; pics = {k: Pic(f"{src}/{k}.png") for k in ("back", "front", "side", "hback", "hside", "hfront")}
    full = body(1.0); im = paint(full, pics); Image.fromarray((im * 255 + .5).astype("uint8")).save(out + "/leader_skin.png"); Image.fromarray((bumps(im, full) * 255 + .5).astype("uint8")).resize((1024, 1024), Image.LANCZOS).save(out + "/leader_bump.png")
    write(out + "/leader_0.bin", full); write(out + "/leader_1.bin", body(.55)); write(out + "/leader_2.bin", body(.28))
    il = body(1.0, True); write(out + "/statue_il.bin", il, {UAR: rot("x", 62) @ rot("z", 20), FAR: rot("x", 14), HEAD: rot("x", 3)})   # (his right arm held out over the people)
    write(out + "/statue_un.bin", full, {UAR: rot("x", 8) @ rot("z", 6), UAL: rot("x", 38), FAL: rot("x", 62) @ rot("y", -30), HEAD: rot("x", 3)})
