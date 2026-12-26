"""입힌 모델을 게임의 메시 다섯 벌로: python pack.py <작업 폴더> → patrol.bin (pack.gd가 고도의 메시로 바꿔요)
0은 가까이서, 1·2는 조금 떨어져서 볼 것(허용하는 어긋남 3 · 10 mm 안팎), 3·4는 멀리서 볼 것(6 · 14 mm 안팎, 부품마다 한 가지 색; 4는 그림자도 만들어요). 왼쪽 반을 뒤집어 오른쪽을 만들고, 점마다 어느 뼈의 것인지 적어요."""
import sys, os, struct, math, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np, meshoptimizer as mo
from PIL import Image
import model
from unwrap import SIZE, fewer
from parts import *
Q = {q['name']: q for q in model.load()}
import arms, legs
PX = 0.001392857142857143   # a dot of the pictures in metres (1.95 m tall)
# (how far off a point may come to lie (px), how much its facing weighs, the least size of a piece (px), the coarsest pieces kept: parts' lod)
LEVELS = [(0.0, 0.0, 0.0, 0), (2.3, 0.02, 7.0, 1), (7.0, 0.01, 16.0, 2)]
FAR = [(4.0, 26.0, 1.2), (10.0, 45.0, 10.0)]   # (the two after them: how far off a point may lie, the least size of a piece, how far off a point of its face)
FACE = [1.0, 0.13, 0.22]   # (its face, a share of that: what one looks at first)
INNER = ('chest core', 'thigh core', 'shin core', 'arm core', 'forearm core', 'head core', 'hand core', 'heel core', 'foot core', 'knee pad', 'pad lining', 'sole bed', 'shin back', 'neck base', 'waist core', 'jaw under', 'knee cup behind', 'elbow forks', 'neck core')   # (dark insides that only show up close)
SIDED = lambda b: b + 9 if b >= PAD else b
PISTONS = [q for q in Q.values() if isinstance(q['bone'], tuple) and q['bone'][0] == 'piston']
def bones(q, V):
    """for each point: its bone, the other it is shared with, how much is the other's, and what is done with it (0: moved by the two; 1 on: a piston's end, aimed at its other; 32 on: a finger's bone, curled)"""
    b = q['bone']; o = np.zeros((len(V), 4), np.float32)
    if isinstance(b, int): o[:, 0] = o[:, 1] = b
    elif b[0] == 'piston': _, A, a, B, c, s = b; t = (B - A) / np.linalg.norm(B - A); o[:, 0], o[:, 1] = a, c; o[:, 2] = ((V - A) @ t > s); o[:, 3] = 1 + PISTONS.index(q)
    elif b[0] == 'finger': o[:, 0] = o[:, 1] = HAND; o[:, 3] = 32 + b[1] * 3 + b[2]
    elif len(b) == 3: o[:, 0], o[:, 1], o[:, 2] = b
    else: _, _, _, ya, yb = b; o[:, 0], o[:, 1] = b[:2]; t = np.clip((ya - V[:, 1]) / (ya - yb), 0, 1); o[:, 2] = t * t * (3 - 2 * t)
    return o
def level(z, names, lv):
    err, wn, small, least = LEVELS[lv]; VV, NN, GG, UV, CU, II = [], [], [], [], [], []; base = 0; tris = {}
    for i, n in enumerate(names):
        q = Q[n]; V, N, G, U, T = (z['%s%d' % (k, i)] for k in 'VNGUT')
        if lv and (q['lod'] < lv or np.ptp(V, axis=0).max() < small or lv > 1 and n in INNER): continue
        if err: V, N, T, X = fewer(V, N, T, err * (FACE[lv] if n in ('face', 'jaw plate', 'eye') else 1.0), wn * (6.0 if n == 'face' else 1.0), np.concatenate([U, G], 1), [0.0] * 6); U, G = X[:, :2], X[:, 2:]
        if not len(T): continue
        C = bones(q, V)
        for s in (1, -1):
            f = np.array([s, 1, 1], np.float32); c = C.copy()
            if s < 0: c[:, 0], c[:, 1] = [np.array([SIDED(int(x)) for x in range(NB)] + [0], np.float32)[c[:, k].astype(int)] for k in (0, 1)]; c[:, 3] = np.where(c[:, 3] > 0, -c[:, 3], 0)
            g = G.copy(); g[:, :3] *= f; g[:, 3] *= s; VV.append(V * f * PX); NN.append(N * f); GG.append(g); UV.append(U); CU.append(c); II.append((T[:, ::-1] if s > 0 else T).astype(np.int64) + base); base += len(V)   # (Godot's front is clockwise)
        tris[n] = 2 * len(T)
    V, N, G, U, C = (np.concatenate(k).astype('<f4') for k in (VV, NN, GG, UV, CU)); I = np.concatenate(II).astype(np.uint32)
    a = V[I.astype(np.int64)]; ok = np.linalg.norm(np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0]), axis=1) > 1e-10; I = I[ok]; I2 = np.empty(I.size, np.uint32); mo.optimize_vertex_cache(I2, I.reshape(-1).copy(), I.size, len(V)); seen_, first = np.unique(I2, return_index=True); order = seen_[np.argsort(first)]; new = np.empty(len(V), np.int64); new[order] = np.arange(len(order)); I2 = new[I2]
    print('level %d: %d points, %d triangles; most: %s' % (lv, len(order), I2.size // 3, ', '.join('%s %d' % k for k in sorted(tris.items(), key=lambda k: -k[1])[:9])), flush=True); return [k[order] for k in (V, N, G, U, C)] + [I2]
def far(z, names, work, err, small, face):
    """what is seen far down a corridor, and what casts its shadow: the seams of its paint closed, so that far fewer points do, and each piece in one colour: its UV one dot of the pictures, the likest to all of the piece"""
    VV, NN, UV, CU, II = [], [], [], [], []; base = 0; pics = [np.asarray(Image.open(os.path.join(work, 'patrol_%s.png' % k)).convert('RGB'), np.float32) / 255 for k in ('col', 'mat', 'nrm')]
    for i, n in enumerate(names):
        q = Q[n]; V, U, T = z['V%d' % i], z['U%d' % i], z['T%d' % i].astype(np.int64)
        if (np.ptp(V, axis=0).max() < small and n != 'eye') or n in INNER: continue
        s = np.concatenate([p[np.clip((U[:, 1] * len(p)).astype(int), 0, len(p) - 1), np.clip((U[:, 0] * len(p)).astype(int), 0, len(p) - 1)] for p in pics], 1); s[:, 6:8] = (s[:, 6:8] - 0.502) * 3; m = s.mean(0); m[6:8] = 0; u1 = U[np.argmin(((s - m) ** 2).sum(1))]
        w, j = np.unique(np.round(V * 8), axis=0, return_inverse=True); T = j.reshape(-1)[T]; T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]; V = (w / 8).astype(np.float32); V, _, T, _ = fewer(V, np.zeros_like(V), T.astype(np.uint32), 1.0 if n == 'eye' else (face if n == 'face' else err))
        if not len(T): continue
        T = T.astype(np.int64); a = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); N = np.zeros_like(V); [np.add.at(N, T[:, k], a) for k in range(3)]; N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); C = bones(q, V)
        for s in (1, -1):
            f = np.array([s, 1, 1], np.float32); c = C.copy()
            if s < 0: c[:, 0], c[:, 1] = [np.array([SIDED(int(x)) for x in range(NB)] + [0], np.float32)[c[:, k].astype(int)] for k in (0, 1)]; c[:, 3] = np.where(c[:, 3] > 0, -c[:, 3], 0)
            VV.append(V * f * PX); NN.append(N * f); UV.append(np.tile(u1, (len(V), 1))); CU.append(c); II.append((T[:, ::-1] if s > 0 else T) + base); base += len(V)
    V, N, U, C = (np.concatenate(k).astype('<f4') for k in (VV, NN, UV, CU)); t = np.cross(N, [0.0, 1.0, 0.0]); t = np.where(np.linalg.norm(t, axis=1, keepdims=True) < 0.1, [1.0, 0.0, 0.0], t); t /= np.linalg.norm(t, axis=1, keepdims=True); G = np.concatenate([t, np.ones((len(t), 1))], 1).astype('<f4')
    I = np.concatenate(II).astype(np.uint32); I2 = np.empty(I.size, np.uint32); mo.optimize_vertex_cache(I2, I.reshape(-1).copy(), I.size, len(V)); print('from far off: %d points, %d triangles' % (len(V), I2.size // 3), flush=True); return V, N, G, U, C, I2
def main(work):
    z = np.load(os.path.join(work, 'atlas.npz')); names = [str(n) for n in z['names']]; f = open(os.path.join(work, 'patrol.bin'), 'wb'); f.write(b'PTL1' + struct.pack('<I', len(LEVELS) + len(FAR)))
    for lv in range(len(LEVELS) + len(FAR)):
        V, N, G, U, C, I = level(z, names, lv) if lv < len(LEVELS) else far(z, names, work, *FAR[lv - len(LEVELS)]); r = lambda A, b: np.round(A * 2.0 ** b) / 2.0 ** b; V, N, G, U = r(V, 14), r(N, 9), r(G, 8), r(U, 15)   # (no finer than can be seen, so that the files stay small)
        f.write(struct.pack('<II', len(V), I.size)); [f.write(np.ascontiguousarray(k, '<f4').tobytes()) for k in (V, N, G, U, C)]; f.write(I.astype('<i4').tobytes())
    v = lambda p: [round(float(c), 6) for c in np.asarray(p, float)]; m = lambda p: v(np.asarray(p, float) * PX)
    J = {'hip': (95, 721, 14), 'knee': (100, 408, 3), 'ankle': (117, 74, -25), 'toe': (117, 11.5, 70), 'foot': (117, 0, -12), 'shoulder': (140, 1105, -14), 'elbow': arms.EL, 'wrist': arms.WR, 'pelvis': (0, 800, 5), 'waist': (0, 905, 0), 'neck': (0, 1175, -25), 'head': (0, 1262, -2)}   # the left side's joints (px)
    rig = {'joints': {k: m(p) for k, p in J.items()}, 'elbow_axis': v(arms._EA), 'pistons': [[m(q['bone'][1]), m(q['bone'][3])] for q in PISTONS], 'hand': [v(k) for k in arms.HF[1]], 'fingers': []}
    for a, r, lean, ln, w, w1 in arms.FING: d = np.array([math.sin(math.radians(lean)), 0, math.cos(math.radians(lean))]); o = np.array([a, 7.4, r]); rig['fingers'].append([m(arms.HA(*(o + d * s))) for s in (0, ln[0], ln[0] + ln[1])])
    rig['fingers'].append([m(arms.HA(*t)) for t in arms.THUMB[:3]]); t = np.array(arms.THUMB, float); rig['thumb'] = [m(arms.HA(*arms.THUMB[3]))]; b = json.dumps(rig).encode(); f.write(struct.pack('<I', len(b)) + b); f.close(); print(rig['joints'], [q['name'] for q in PISTONS])
if __name__ == '__main__': main(sys.argv[1])
