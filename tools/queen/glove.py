"""장갑: 손가락 셋과 엄지, 통통한 손등, 말아 올린 손목. 거리함수로 이어 붙여 겉면을 뽑고, 손가락뼈의 몫을 정해요.
왼손의 틀: 손목이 0, +x가 손끝 쪽, 손바닥이 -y, 엄지가 +z. (오른손은 x를 뒤집어요)"""
import numpy as np, ctypes as C
from functools import lru_cache
from kit import nz, sm, smin
R = [0.0385, 0.0385, 0.0372]; SEG = [0.082, 0.078, 0.052]; REST_CURL = np.radians([16, 24, 20]); BASE = [(0.160, 0.003, 0.078), (0.166, 0.006, 0.0), (0.158, 0.001, -0.077)]; SPREAD = np.radians([3.5, 0.0, -4.0])   # 손가락 셋: 굵기, 마디, 쉴 때 굽은 정도
T_BASE = np.array([0.062, -0.012, 0.060]); T_DIR = nz(np.array([0.58, -0.30, 0.76])); T_SEG = [0.090, 0.068]; T_R = [0.0400, 0.0375]
def _joints():
    out = []
    for f in range(3):
        p = np.array(BASE[f]); a = 0.0; q = [p]
        for j in range(3): a += REST_CURL[j]; d = np.array([np.cos(a) * np.cos(SPREAD[f]), -np.sin(a), np.cos(a) * np.sin(SPREAD[f])]); p = p + d * SEG[j]; q.append(p)
        out.append(np.array(q))
    return out
CHAIN = _joints(); JOINTS = [c[:3] for c in CHAIN]
_t2 = nz(T_DIR + np.array([0.35, -0.12, -0.25])); TH = np.array([T_BASE, T_BASE + T_DIR * T_SEG[0], T_BASE + T_DIR * T_SEG[0] + _t2 * T_SEG[1]]); THUMB = TH[:2]
def capsule(p, a, b, ra, rb):
    d = b - a; t = np.clip(((p - a) * d).sum(-1) / (d @ d), 0, 1); return np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (ra + (rb - ra) * t)
def finger(p, f):
    c = CHAIN[f]; d = capsule(p, c[0], c[1], R[0], R[1]); d = smin(d, capsule(p, c[1], c[2], R[1], R[2]), 0.006); return smin(d, capsule(p, c[2], c[3], R[2], R[2] * 0.97), 0.006)
def thumb(p): return smin(capsule(p, TH[0], TH[1], T_R[0], T_R[1]), capsule(p, TH[1], TH[2], T_R[1], T_R[1] * 0.95), 0.010)
def palm(p):
    q = np.abs(p - [0.098, -0.002, 0.0]) - np.array([0.066, 0.042, 0.100]) + 0.038; d = np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - 0.038
    e = (p - np.array([0.098, 0.010, 0.0])) / np.array([0.100, 0.056, 0.106]); d = smin(d, (np.linalg.norm(e, axis=-1) - 1) * 0.06, 0.03)   # (손등의 둥근 언덕)
    e = (p - np.array([0.070, -0.016, 0.052])) / np.array([0.058, 0.044, 0.056]); d = smin(d, (np.linalg.norm(e, axis=-1) - 1) * 0.045, 0.02)   # (엄지 밑의 두툼한 살)
    return smin(d, capsule(p, np.array([0.0, 0, 0]), np.array([0.07, 0, 0]), 0.054, 0.062), 0.035)
def cuff(p): r = np.linalg.norm(p[..., 1:], axis=-1); return (np.sqrt(((p[..., 0] - 0.006) / 0.0310) ** 2 + ((r - 0.0630) / 0.0290) ** 2) - 1) * 0.0290
def F(p):
    d = smin(palm(p), cuff(p), 0.007); fs = np.minimum(np.minimum(finger(p, 0), finger(p, 1)), finger(p, 2))
    for c in CHAIN: fs = np.minimum(fs, capsule(p, c[0] - np.array([0.055, 0.008, 0]), c[0], R[0] * 0.80, R[0]))   # (손등에 비치는 손가락 뿌리)
    return smin(smin(d, fs, 0.012), thumb(p), 0.018)
def weights(p):
    """뼈의 몫: 손, 손가락 셋의 세 마디, 엄지의 두 마디, 아래팔 (0; 1~9; 10, 11; 12: 말아 올린 손목은 아래팔을 따라가요)"""
    W = np.zeros((len(p), 13)); body = np.minimum(palm(p), cuff(p)); fd = np.stack([finger(p, 0), finger(p, 1), finger(p, 2), thumb(p)], 1); k = fd.argmin(1); d = fd.min(1); mine = sm(-0.012, 0.012, body - d)
    for f in range(4):
        c = CHAIN[f] if f < 3 else TH; on = k == f; n = len(c) - 1; l = np.zeros(on.sum()); best = np.full(on.sum(), 9.0); at = 0.0; P = p[on]
        for j in range(n): v = c[j + 1] - c[j]; L = np.linalg.norm(v); t = ((P - c[j]) @ v) / L; u = np.clip(t, 0 if j else -0.05, L if j < n - 1 else L + 0.05); dd = np.linalg.norm(P - c[j] - np.outer(u, v / L), axis=1); b = dd < best; best[b] = dd[b]; l[b] = (at + u)[b]; at += L
        w = np.zeros((on.sum(), n + 1)); e = np.r_[0, np.cumsum([np.linalg.norm(c[j + 1] - c[j]) for j in range(n)])]; s = [sm(e[j] - 0.020, e[j] + 0.020, l) for j in range(n)]   # (마디마다 앞뒤 2 cm에 걸쳐)
        s[0] = s[0] * mine[on]
        for j in range(1, n): s[j] = np.minimum(s[j], s[j - 1])
        w[:, 0] = 1 - s[0]
        for j in range(n): w[:, j + 1] = s[j] - (s[j + 1] if j + 1 < n else 0)
        g = np.zeros((on.sum(), 13)); g[:, 0] = w[:, 0]; o = 1 + f * 3; g[:, o:o + n] = w[:, 1:]; W[on] = g
    k = 1 - sm(0.040, 0.088, p[:, 0]); W = W * (1 - k)[:, None]; W[:, 12] = k; return W
@lru_cache(None)
def whole():
    from skimage.measure import marching_cubes
    h = 0.0025; lo, hi = np.array([-0.062, -0.215, -0.135]), np.array([0.415, 0.110, 0.250]); n = np.ceil((hi - lo) / h).astype(int) + 1; g = np.stack(np.meshgrid(*[lo[i] + h * np.arange(n[i]) for i in range(3)], indexing='ij'), -1); d = np.concatenate([F(q) for q in np.array_split(g, 12)]); V, I, _, _ = marching_cubes(d, 0.0); V = V * h + lo
    for _ in range(3): e = 1e-4; N = np.stack([F(V + e * np.eye(3)[k]) - F(V - e * np.eye(3)[k]) for k in range(3)], -1) / (2 * e); V = V - (F(V) / np.maximum((N ** 2).sum(-1), 0.2))[:, None] * N   # (겉면에 꼭 붙여요)
    return V, I
@lru_cache(None)
def mesh(q):
    import meshoptimizer as mo
    from meshoptimizer.simplifier import lib
    V, I = whole(); P = V.astype(np.float32).copy(order='C'); I = I.reshape(-1).astype(np.uint32).copy(); want = max(260, int(5200 * q * q)) * 3; out = np.empty(len(I), np.uint32); e = np.zeros(1, np.float32)
    nrm = lambda v: nz(np.stack([F(v + 1e-4 * np.eye(3)[k]) - F(v - 1e-4 * np.eye(3)[k]) for k in range(3)], -1)); A = nrm(V).astype(np.float32).copy(order='C'); w = np.array([0.35] * 3, np.float32); fp, up = C.POINTER(C.c_float), C.POINTER(C.c_uint)
    g = lib.meshopt_simplifyWithAttributes; g.restype = C.c_size_t; g.argtypes = [up, up, C.c_size_t, fp, C.c_size_t, C.c_size_t, fp, C.c_size_t, fp, C.c_size_t, C.c_void_p, C.c_size_t, C.c_float, C.c_uint, fp]
    n = g(out.ctypes.data_as(up), I.ctypes.data_as(up), len(I), P.ctypes.data_as(fp), len(P), 12, A.ctypes.data_as(fp), 12, w.ctypes.data_as(fp), 3, None, want, 1.0, 0, e.ctypes.data_as(fp)); T = out[:n].reshape(-1, 3).astype(int); used, T = np.unique(T, return_inverse=True); T = T.reshape(-1, 3); V = V[used]; W = weights(V); o = np.argsort(-W, 1)[:, :4]; w4 = np.take_along_axis(W, o, 1)
    return dict(P=V, N=nrm(V), U=np.c_[V[:, 0], V[:, 2]], I=T, b=o, w=w4 / w4.sum(1, keepdims=True))
if __name__ == '__main__':
    for q in (1.0, 0.55, 0.3): m = mesh(q); print(q, len(m['P']), len(m['I']))
