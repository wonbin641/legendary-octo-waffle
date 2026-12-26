"""a kit's three finenesses in one mesh file for pack.gd"""
import struct
import numpy as np
from kit import *

ERR = [0.0, 0.016, 0.05]   # how far from the finest the lighter two are (metres): Godot takes one where that is under a point of the screen
SKIP = (SPACE,)            # (drawn on their own: the windows' panes)
class joined:
    """several kits' patches as one's"""
    def __init__(self, kits): self.parts = [p for K in kits for p in K.parts]
def cells(kits, size):
    """which of a big piece's patches go together: by the cell (size x size metres of floor) their middle lies over; what reaches over
    more than two cells stays in the piece itself ('')"""
    out = {}
    for p in (p for K in kits for p in K.parts):
        a, b = p['P'].min(0), p['P'].max(0); far = max(b[0] - a[0], b[2] - a[2]) > 2 * size; c = (a + b) / 2; p['cell'] = '' if far else '%d_%d' % (math.floor(c[0] / size), math.floor(c[2] / size)); out[p['cell']] = out.get(p['cell'], 0) + len(p['I'])
    return sorted(out)
def write(path, kits, W, H, cell=None):
    """kits: the same thing at q 2, 1, 0, its patches placed on the light map (light.place); cell: only this cell's patches"""
    P, N, T, U, L, C, idx = [], [], [], [], [], [], []; n = 0
    for K in kits:
        I = []; seen = {}
        for p in K.parts:
            if not p['show'] or p['mat'] in SKIP or len(p['I']) == 0 or (cell is not None and p['cell'] != cell): continue
            q, nn, uv, t = p['P'], p['N'], p['uv'], p['I']; e1 = q[t[:, 1]] - q[t[:, 0]]; e2 = q[t[:, 2]] - q[t[:, 0]]; d1 = uv[t[:, 1]] - uv[t[:, 0]]; d2 = uv[t[:, 2]] - uv[t[:, 0]]; det = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
            ok = np.abs(det) > 1e-12; r = np.where(ok, 1.0 / np.where(ok, det, 1), 0)[:, None]; tu = (e1 * d2[:, 1:] - e2 * d1[:, 1:]) * r; tv = (e2 * d1[:, :1] - e1 * d2[:, :1]) * r; a = np.linalg.norm(np.cross(e1, e2), axis=1)[:, None]
            A = np.zeros_like(q); B = np.zeros_like(q)
            for k in range(3): np.add.at(A, t[:, k], nrm(tu) * a); np.add.at(B, t[:, k], nrm(tv) * a)
            A = A - nn * (A * nn).sum(1, keepdims=True); bad = np.linalg.norm(A, axis=1) < 1e-9; A[bad] = np.cross(nn[bad], np.where(np.abs(nn[bad][:, 1:2]) < 0.9, (0.0, 1.0, 0.0), (1.0, 0.0, 0.0))); A = nrm(A); w = np.where((np.cross(nn, A) * B).sum(1) < 0, -1.0, 1.0)
            c = np.zeros((len(q), 4), np.uint8); c[:, 0] = p['mat'] * 16 + 8; c[:, 1] = np.clip(p['tint'] * 128, 0, 255).round(); c[:, 2] = np.clip(p['wear'] * 255, 0, 255).round(); c[:, 3] = min(255, p['kind'] * 8 + 4)
            P.append(q); N.append(nn); T.append(np.concatenate([A, w[:, None]], 1)); U.append(uv); L.append(p['lm'] / (W, H)); C.append(c); I.append(t[:, ::-1] + n); n += len(q)   # (Godot's faces run clockwise)
        idx.append(np.concatenate(I).reshape(-1) if I else np.zeros(0, int))
    if not len(idx[0]): return 0, [0, 0, 0]
    P, N, T, U, L, C = [np.concatenate(x) for x in (P, N, T, U, L, C)]
    # points that are one point: once
    key = np.concatenate([np.round(P * 20000), np.round(N * 500), np.round(T * 200), np.round(U * 20000), np.round(L * 200000), C.astype(float)], 1).astype(np.int64); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1)
    order = np.argsort(first); rank = np.empty_like(order); rank[order] = np.arange(len(order)); keep = first[order]; idx = [rank[inv[i]] for i in idx]
    with open(path, 'wb') as f:
        f.write(b'SHP1' + struct.pack('<II', len(keep), len(idx)))
        for x in (P, N, T, U, L): f.write(x[keep].astype(np.float32).tobytes())
        f.write(C[keep].tobytes())
        for e, i in zip(ERR, idx): f.write(struct.pack('<fI', e, len(i)) + i.astype(np.uint32).tobytes())
    return len(keep), [len(i) // 3 for i in idx]
