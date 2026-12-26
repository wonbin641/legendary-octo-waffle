"""부품을 바로 그려 보는 창(빠른 그림): 사진과 같은 쪽에서 본 모습을 사진 옆에 나란히.
쓰는 법: python look.py <작업 폴더> <나올 그림> <front|side|back|x,y,z> X0 Y0 X1 Y1 배율 [only=이름,이름] [no=이름] [ref=사진] [net=간격]"""
import sys, os, glob, math
import numpy as np, numba as nb
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
@nb.njit(cache=True, fastmath=True)
def raster(P, T, W, H, zb, ib, bu, bv):
    for k in range(len(T)):
        a, b, c = P[T[k, 0]], P[T[k, 1]], P[T[k, 2]]; area = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if area >= 0: continue
        x0 = max(0, int(math.floor(min(a[0], b[0], c[0])))); x1 = min(W - 1, int(math.ceil(max(a[0], b[0], c[0])))); y0 = max(0, int(math.floor(min(a[1], b[1], c[1])))); y1 = min(H - 1, int(math.ceil(max(a[1], b[1], c[1]))))
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px = x + 0.5; py = y + 0.5; u = ((c[0] - b[0]) * (py - b[1]) - (c[1] - b[1]) * (px - b[0])) / area; v = ((a[0] - c[0]) * (py - c[1]) - (a[1] - c[1]) * (px - c[0])) / area; w = 1 - u - v
                if u < -1e-4 or v < -1e-4 or w < -1e-4: continue
                z = u * a[2] + v * b[2] + w * c[2]
                if z > zb[y, x]: zb[y, x] = z; ib[y, x] = k; bu[y, x] = u; bv[y, x] = v
def env(d):   # a studio: a wide soft light overhead and ahead, a strip at each side, a grey floor
    x, y, z = d[..., 0], d[..., 1], d[..., 2]; s = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))
    return 0.20 + 0.16 * y + 0.95 * s(0.55, 0.85, y) * s(-0.7, 0.1, z) + 0.75 * s(0.80, 0.93, np.abs(x)) * s(-0.5, 0.0, y) + 0.30 * s(0.2, 0.8, z) * s(-0.2, 0.4, y)
LOOK = {0: ((0.62, 0.64, 0.66), 0.03, 0.42), 1: ((0.17, 0.155, 0.145), 0.45, 0.8), 2: ((0.055, 0.055, 0.06), 0.10, 0.3), 3: ((0.36, 0.345, 0.33), 0.65, 0.9), 4: ((0.05, 0.05, 0.055), 0.04, 0.2), 5: ((0.55, 0.85, 1.0), 0.0, 0.0), 6: ((0.6, 0.6, 0.6), 0.7, 1.0)}
def scene(work, only=None, no=None, side=0):
    from model import load, path
    Vs, Ns, Ts, Ms, n = [], [], [], [], 0
    for p in load():
        if only and not any(o in p['name'] for o in only): continue
        if no and any(o in p['name'] for o in no): continue
        f = path(work, p)
        if not os.path.exists(f): continue
        d = np.load(f); V, N, T = d['V'], d['N'], d['T'].astype(np.int64)
        for m in ((0, 1) if side == 0 else (0,)):
            s = np.array([-1.0 if m else 1.0, 1, 1], np.float32); Vs.append(V * s); Ns.append(N * s); Ts.append((T[:, ::-1] if m else T) + n); Ms.append(np.full(len(T), p['mat'])); n += len(V)
    return np.concatenate(Vs), np.concatenate(Ns), np.concatenate(Ts), np.concatenate(Ms)
def axes(view):
    if view == 'front': f = np.array([0, 0, -1.0])
    elif view == 'back': f = np.array([0, 0, 1.0])
    elif view == 'side': f = np.array([1.0, 0, 0])
    elif view == 'left': f = np.array([-1.0, 0, 0])
    else: f = -np.array([float(q) for q in view.split(',')]); f /= np.linalg.norm(f)
    r = np.cross(f, (0, 1, 0)); r = r / np.linalg.norm(r) if np.linalg.norm(r) > 1e-3 else np.array([1.0, 0, 0]); return r, np.cross(r, f), f
def picture(S, view, X0, Y0, X1, Y1, k, ss=2):
    V, N, T, M = S; r, u, f = axes(view); k2 = k * ss; W, H = int((X1 - X0) * k2), int((Y1 - Y0) * k2); P = np.stack([(V @ r - X0) * k2, (Y1 - V @ u) * k2, -(V @ f) * k2], 1).astype(np.float32)
    zb = np.full((H, W), -1e9, np.float32); ib = np.full((H, W), -1, np.int32); bu = np.zeros((H, W), np.float32); bv = np.zeros((H, W), np.float32); T = T if True else T; raster(P, T, W, H, zb, ib, bu, bv)
    on = ib >= 0; t = T[np.maximum(ib, 0)]; n = N[t[..., 0]] * bu[..., None] + N[t[..., 1]] * bv[..., None] + N[t[..., 2]] * (1 - bu - bv)[..., None]; n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
    nv = np.stack([n @ r, n @ u, -(n @ f)], -1); m = M[np.maximum(ib, 0)]; cos = np.clip(nv[..., 2], 0, 1); rf = 2 * cos[..., None] * nv - np.array([0, 0, 1.0]); fre = 0.04 + 0.96 * (1 - cos) ** 5
    import cv2
    z = np.where(on, zb, zb[on].min() - 200 if on.any() else 0).astype(np.float32); occ = np.zeros_like(z)   # (creases darker: how much lies in front, near by, at three sizes)
    for s, w in ((2.5, 0.5), (7, 0.5), (18, 0.45)): b = cv2.GaussianBlur(z, (0, 0), s * k2); occ += w * np.clip((b - z) / (s * k2 * 0.75), 0, 1)
    occ = np.clip(1 - occ, 0.12, 1); key = np.clip(nv @ (np.array([-0.45, 0.70, 0.60]) / 1.027), 0, 1); amb = 0.42 + 0.30 * nv[..., 1]; out = np.zeros((H, W, 3))
    for i, (c, met, spec) in LOOK.items():
        q = m == i; d = np.array(c)[None] * (0.62 * key + amb)[q][:, None] * occ[q][:, None]; e = env(rf[q])[:, None] * occ[q][:, None]; out[q] = d * (1 - met * 0.6) + e * (fre[q][:, None] * spec + met * np.array(c)[None] * 1.7) if i != 5 else np.array(c) * 1.1
    bg = np.array([0.93, 0.93, 0.93]); out[~on] = bg; out = np.clip(out, 0, 1) ** (1 / 1.35); return cv2.resize((out * 255).astype(np.uint8), (W // ss, H // ss), interpolation=cv2.INTER_AREA)
REF = {'front': lambda: (467.9, 1478.0, 1), 'side': lambda: (1334.0, 1478.0, 1), 'back': lambda: (2250.5, 1478.0, 1)}
def ref(file, view, X0, Y0, X1, Y1, k):
    import cv2
    im = cv2.imread(file)[:, :, ::-1]; cx, cy, _ = REF[view](); W, H = int((X1 - X0) * k), int((Y1 - Y0) * k); A = np.array([[1.0 / k, 0, cx + X0], [0, 1.0 / k, cy - Y1]]); return cv2.warpAffine(im, A, (W, H), flags=cv2.INTER_LANCZOS4 | cv2.WARP_INVERSE_MAP, borderValue=(230, 230, 230))
if __name__ == '__main__':
    import cv2
    work, out, view = sys.argv[1:4]; X0, Y0, X1, Y1, k = [float(q) for q in sys.argv[4:9]]; o = dict(q.split('=', 1) for q in sys.argv[9:]); S = scene(work, o['only'].split(',') if 'only' in o else None, o['no'].split(',') if 'no' in o else None)
    im = picture(S, view, X0, Y0, X1, Y1, k); pics = [im]
    if 'ref' in o and view in REF: pics = [ref(o['ref'], view, X0, Y0, X1, Y1, k), im]
    if 'net' in o:
        g = float(o['net'])
        for q in pics:
            for v in np.arange(math.ceil(X0 / g) * g, X1, g): x = int((v - X0) * k); q[:, x] = q[:, x] // 2 + np.array([110, 30, 30], np.uint8)
            for v in np.arange(math.ceil(Y0 / g) * g, Y1, g): y = int((Y1 - v) * k); q[y] = q[y] // 2 + np.array([110, 30, 30], np.uint8)
    cv2.imwrite(out, np.concatenate(pics, 1)[:, :, ::-1])
