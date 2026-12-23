"""펼친 부품을 제자리에 놓아 게임의 메시 네 벌로: python pack.py <폴더> → drone.bin (pack.gd가 고도의 메시로 바꿔요)
0은 있는 그대로, 1·2·3은 멀리서 볼 것(허용하는 어긋남 1.6 · 5 · 15 mm). 점마다 어느 뼈의 것인지와 제자리의 그늘을 적어요."""
import sys, os, struct, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ctypes as C
import numpy as np, meshoptimizer as mo
from meshoptimizer.simplifier import lib
from unwrap import SIZE, scene_of, dirs, basis
from model import PROP
LEVELS = [(0, 0.0, 0.0, 0.0), (1, 0.0016, 0.10, 0.012), (1, 0.0050, 0.0, 0.045), (2, 0.0150, 0.0, 0.085)]   # (pieces kept from this `lod` on; how far off (m); how much the normals weigh; the least size of a piece (m))
INNER = ('motor coils', 'motor ribs', 'pipe bands', 'ring low', 'pan', 'hub', 'terminals left', 'terminals right', 'sockets left', 'sockets right', 'board left', 'board right', 'knob box', 'pivots')   # (what cannot be made out from 14 m)
BENT = math.cos(math.radians(42))

def weld(P, N, U):
    v = np.concatenate([P.reshape(-1, 3), N.reshape(-1, 3), U.reshape(-1, 2)], 1); k = np.round(v * np.array([2e6] * 3 + [400] * 3 + [64] * 2)).astype(np.int64)
    _, first, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); return v[first], inv.reshape(-1, 3).astype(np.uint32)
def creased(P, U, idx):
    """a far piece's normals from its few faces: shared where they bend less than 42 degrees"""
    q = P[idx]; fn = np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]); l = np.linalg.norm(fn, axis=1); ok = l > 1e-12; idx, fn, l = idx[ok], fn[ok], l[ok]; un = fn / l[:, None]
    _, pid = np.unique(np.round(P * 1e6).astype(np.int64), axis=0, return_inverse=True); pid = pid.reshape(-1); at = {}
    for t in range(len(idx)):
        for j in range(3): at.setdefault(pid[idx[t, j]], []).append(t)
    N = np.zeros((len(idx), 3, 3))
    for t in range(len(idx)):
        for j in range(3): near = [k for k in at[pid[idx[t, j]]] if un[k] @ un[t] > BENT]; n = fn[near].sum(0); N[t, j] = n / (np.linalg.norm(n) + 1e-20)
    return weld(P[idx], N, U[idx]) if len(idx) else (np.zeros((0, 8)), idx)
def lighter(v, idx, err, wn):
    """the same piece with fewer triangles, nowhere further than `err` from where it was"""
    P = v[:, :3].astype(np.float32).copy(order='C'); A = np.concatenate([v[:, 3:6], v[:, 6:8] / SIZE], 1).astype(np.float32).copy(order='C'); I = idx.reshape(-1).astype(np.uint32); out = np.empty(len(I), np.uint32); e = np.zeros(1, np.float32)
    ext = float(np.ptp(P, axis=0).max()); w = np.array([wn * ext * 0.02] * 3 + [0.0] * 2, np.float32)   # (weights are in the piece's own size)
    fp, up = C.POINTER(C.c_float), C.POINTER(C.c_uint); g = lib.meshopt_simplifyWithAttributes; g.restype = C.c_size_t; g.argtypes = [up, up, C.c_size_t, fp, C.c_size_t, C.c_size_t, fp, C.c_size_t, fp, C.c_size_t, C.c_void_p, C.c_size_t, C.c_float, C.c_uint, fp]
    n = g(out.ctypes.data_as(up), I.ctypes.data_as(up), len(I), P.ctypes.data_as(fp), len(P), 12, A.ctypes.data_as(fp), 20, w.ctypes.data_as(fp), 5, None, 3, err, int(mo.SIMPLIFY_ERROR_ABSOLUTE) | int(mo.SIMPLIFY_PRUNE), e.ctypes.data_as(fp)); return out[:n].reshape(-1, 3)

def main(out):
    z = np.load(os.path.join(out, 'atlas.npz')); names = [str(n) for n in z['names']]; lod = z['lod']; n = len(names); own = {}
    # what stands round each screw: the shade it sits in (they share one painted head)
    allT = []
    for i in range(n):
        for m, b in zip(z['M%d' % i], z['B%d' % i]):
            if b not in [q for a in PROP for q in a]: allT.append(z['P%d' % i] @ m[:3, :3].T + m[:3, 3])
    whole = scene_of(np.concatenate(allT)); D = dirs(96)
    def shade(p, d):
        x, y = basis(d[None]); r = (x * D[:, :1] + y * D[:, 1:2] + d[None] * D[:, 2:]).astype(np.float32); h = whole.run(np.repeat((p + d * 0.0016)[None], len(D), 0).astype(np.float32), r, np.full(len(D), 0.30, np.float32), query='DISTANCE'); t = np.clip(h / 0.30, 0, 1); return float(np.where(h > 0.299, 1.0, t ** 0.8 * 0.75).mean() ** 0.85)
    f = open(os.path.join(out, 'drone.bin'), 'wb'); f.write(b'DRN1' + struct.pack('<I', len(LEVELS))); rng = np.random.default_rng(7)
    seed = {(i, k): rng.random() for i in range(n) for k in range(len(z['B%d' % i]))}; dark = {}
    for lv, (least, err, wn, small) in enumerate(LEVELS):
        V, NN, T, UV, CU, I = [], [], [], [], [], []; base = 0; tris = {}
        for i in range(n):
            P, N, U = z['P%d' % i], z['N%d' % i], z['U%d' % i]
            if not len(P): continue   # (nothing of it can be seen)
            if names[i] == 'screw' and lv > 0 or lv > 1 and names[i] in INNER or lod[i] < least or np.ptp(P.reshape(-1, 3), axis=0).max() < small: continue
            v, idx = weld(P, N if lv < 2 else N * 0 + [0, 1, 0], U)
            if err > 0: idx = lighter(v, idx, err, wn)
            if not len(idx): continue
            if lv > 1:
                v, idx = creased(v[:, :3], v[:, 6:8], idx)
                if not len(idx): continue
            used, idx = np.unique(idx, return_inverse=True); idx = idx.reshape(-1, 3); v = v[used]
            for k, (m, b) in enumerate(zip(z['M%d' % i], z['B%d' % i])):
                R = m[:3, :3]; p = v[:, :3] @ R.T + m[:3, 3]; nr = v[:, 3:6] @ np.linalg.inv(R); nr /= np.linalg.norm(nr, axis=1)[:, None] + 1e-20; uv = v[:, 6:8] / SIZE; j = idx if np.linalg.det(R) < 0 else idx[:, ::-1]   # (Godot's front is clockwise)
                a, bb, c = p[idx[:, 0]], p[idx[:, 1]], p[idx[:, 2]]; ua, ub, uc = uv[idx[:, 0]], uv[idx[:, 1]], uv[idx[:, 2]]; e1, e2 = bb - a, c - a; u1, u2 = ub - ua, uc - ua; det = u1[:, 0] * u2[:, 1] - u2[:, 0] * u1[:, 1]; det = np.where(np.abs(det) < 1e-14, 1e-14, det)[:, None]
                w = np.linalg.norm(np.cross(e1, e2), axis=1)[:, None]; tu = (e1 * u2[:, 1:2] - e2 * u1[:, 1:2]) / det; tv = (e2 * u1[:, 0:1] - e1 * u2[:, 0:1]) / det; tu /= np.linalg.norm(tu, axis=1)[:, None] + 1e-20; tv /= np.linalg.norm(tv, axis=1)[:, None] + 1e-20
                tt = np.zeros_like(p); bt = np.zeros_like(p)
                for q in range(3): np.add.at(tt, idx[:, q], tu * w); np.add.at(bt, idx[:, q], tv * w)
                tt -= nr * (tt * nr).sum(1)[:, None]; l = np.linalg.norm(tt, axis=1)[:, None]; bad = l[:, 0] < 1e-12
                if bad.any(): tt[bad] = basis(nr[bad])[0]; l = np.linalg.norm(tt, axis=1)[:, None]
                tt /= l; sg = np.where((np.cross(nr, tt) * bt).sum(1) < 0, -1.0, 1.0)
                if names[i] == 'screw':
                    if (i, k) not in dark: ax = R @ np.array([0, 1.0, 0]); dark[(i, k)] = shade(m[:3, 3], ax / np.linalg.norm(ax))
                    ao = dark[(i, k)]
                else: ao = 1.0
                V.append(p); NN.append(nr); T.append(np.concatenate([tt, sg[:, None]], 1)); UV.append(uv); CU.append(np.tile([float(b), ao, seed[(i, k)], 1.0 if names[i] == 'prop blades' else 0.0], (len(p), 1))); I.append(j + base); base += len(p); tris[names[i]] = tris.get(names[i], 0) + len(j)
        V, NN, T, UV, CU = (np.concatenate(q).astype('<f4') for q in (V, NN, T, UV, CU)); I = np.concatenate(I).astype(np.uint32)
        # in the order that the graphics chip draws fastest
        I2 = np.empty(I.size, np.uint32); mo.optimize_vertex_cache(I2, I.reshape(-1).copy(), I.size, len(V)); seen_, first = np.unique(I2, return_index=True); order = seen_[np.argsort(first)]; new = np.empty(len(V), np.int64); new[order] = np.arange(len(order)); I2 = new[I2]; V, NN, T, UV, CU = (q[order] for q in (V, NN, T, UV, CU))
        f.write(struct.pack('<II', len(V), I2.size)); [f.write(np.ascontiguousarray(q, '<f4').tobytes()) for q in (V, NN, T, UV, CU)]; f.write(I2.astype('<i4').tobytes())
        print('level %d: %d points, %d triangles; most: %s' % (lv, len(V), I2.size // 3, ', '.join('%s %d' % (k, v) for k, v in sorted(tris.items(), key=lambda q: -q[1])[:9])), flush=True)
if __name__ == '__main__': main(sys.argv[1])
