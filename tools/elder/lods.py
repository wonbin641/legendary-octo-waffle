"""Three of him for the game, near, middle and far: the fine model with fewer triangles, each piece as many as it is worth.
   -> w/elder.bin (pack.gd turns it into Godot's meshes)"""
import numpy as np, pickle, struct, time, ctypes as C, meshoptimizer as mo
from meshoptimizer._loader import lib as LIB
import bones as K, gear, fit, rast_e as R
from place import W as WD
FP, UP = C.POINTER(C.c_float), C.POINTER(C.c_uint); LIB.meshopt_simplifyWithAttributes.restype = C.c_size_t; LIB.meshopt_simplifyWithAttributes.argtypes = [UP, UP, C.c_size_t, FP, C.c_size_t, C.c_size_t, FP, C.c_size_t, FP, C.c_size_t, C.POINTER(C.c_ubyte), C.c_size_t, C.c_float, C.c_uint, FP]
LOOKS = {'cloth': .0, 'boot': .2, 'skin': .4, 'hair': .6, 'gold': .8, 'steel': .8, 'eye': 1.0}
def group(p):
    n = p['name']
    if n in ('head',) or n.startswith('eye'): return 'head' if n == 'head' else 'eyes'
    if n.startswith('head'): return 'headband'
    for k in ('hair', 'glasses', 'gun', 'armL', 'armR', 'band', 'belt', 'shorts', 'leg', 'boot', 'sole'):
        if n.startswith(k): return k
    return 'lining' if p['look'] == 'lining' and not n.startswith(('rim', 'lip')) and 'edge' not in n else 'hanten'
WANT = {'head': (3400, 860, 250), 'eyes': (120, 24, 0), 'hair': (1700, 430, 190), 'headband': (1500, 460, 190), 'glasses': (900, 240, 0), 'armL': (1300, 330, 90), 'armR': (1200, 300, 90), 'gun': (800, 300, 90), 'hanten': (5600, 1700, 640), 'lining': (900, 260, 90), 'band': (1000, 300, 120), 'belt': (720, 230, 70), 'shorts': (900, 260, 110), 'leg': (900, 280, 120), 'boot': (1800, 520, 250), 'sole': (420, 170, 90)}
OUTW = {'band': (0, .0018, .005), 'belt': (0, .0012, .004), 'headband': (0, .0004, .0015), 'hair': (0, 0, .002), 'gun': (0, 0, 0)}     # (what lies over something else a little farther out when both are coarser)
def tangents(p):
    F, V, U, N = p['F'], p['B'], p['tex'], p['N']; e1, e2 = V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]; a, b = U[F[:, 1]] - U[F[:, 0]], U[F[:, 2]] - U[F[:, 0]]; d = a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]; s = np.where(np.abs(d) < 1e-9, 0, 1 / np.where(np.abs(d) < 1e-9, 1, d))[:, None]; tu, tv = (e1 * b[:, 1:2] - e2 * a[:, 1:2]) * s, (e2 * a[:, 0:1] - e1 * b[:, 0:1]) * s; w = np.linalg.norm(np.cross(e1, e2), axis=1, keepdims=True); T, B = np.zeros_like(V), np.zeros_like(V)
    for k in range(3): np.add.at(T, F[:, k], tu * w); np.add.at(B, F[:, k], tv * w)
    T = T - N * (T * N).sum(1, keepdims=True); l = np.linalg.norm(T, axis=1, keepdims=True); alt = np.cross(N, [.3, .2, .93]); T = np.where(l > 1e-12, T / np.maximum(l, 1e-12), alt / np.linalg.norm(alt, axis=1, keepdims=True)); w = np.sign((np.cross(N, T) * B).sum(1)); w[w == 0] = 1; return T, w
def simp(V, F, at, aw, n, lock=None, opt=0):
    """n triangles at most of the mesh, minding what each point carries (at, by the weights aw) -> (triangles, how far off, metres)"""
    fp = lambda a: a.ctypes.data_as(C.POINTER(C.c_float)); up = lambda a: a.ctypes.data_as(C.POINTER(C.c_uint)); I = np.ascontiguousarray(F, np.uint32).ravel().copy(); d = np.zeros(len(I), np.uint32); V = np.ascontiguousarray(V, np.float32).copy(); at = np.ascontiguousarray(at, np.float32).copy(); aw = np.ascontiguousarray(aw, np.float32).copy(); e = C.c_float(0); lk = None if lock is None else np.ascontiguousarray(lock, np.uint8).copy()
    k = LIB.meshopt_simplifyWithAttributes(up(d), up(I), len(I), fp(V), len(V), 12, fp(at), 4 * at.shape[1], fp(aw), at.shape[1], None if lk is None else lk.ctypes.data_as(C.POINTER(C.c_ubyte)), int(n) * 3, .2, int(opt), C.byref(e)); return d[:k].reshape(-1, 3).astype(int), float(e.value) * float(np.ptp(V, axis=0).max())
def main():
    t = time.time(); o = pickle.load(open(WD + 'dense.pkl', 'rb')); G = {}
    for p in o:
        T, w = tangents(p); W = p['W'].copy(); top = np.argsort(-W, axis=1)[:, :4]; q = np.take_along_axis(W, top, 1); q /= q.sum(1, keepdims=True); by = np.floor(q * 255 + .5).astype(int); by[:, 0] += 255 - by.sum(1); ao = np.clip(p['ao'], 0, 1) * (.50 if p.get('dark') == 2 else .62 if p.get('dark') else 1); c = np.zeros((len(W), 4)); c[:, 0] = ao; c[:, 1] = LOOKS[p['kind']]; c[:, 3] = 1; G.setdefault(group(p), []).append(dict(V=p['B'], N=p['N'], T=T, w=w, U=p['tex'] / 2048, C=c, b=top, q=by, W=W, F=p['F']))
    out = []
    for lv in range(3):
        A = {k: [] for k in 'VNTwUCbq'}; Fs = []; n = 0; rep = []
        for g, ps in G.items():
            if WANT[g][lv] == 0: continue
            M = {k: np.concatenate([p[k] for p in ps]) for k in ('V', 'N', 'T', 'w', 'U', 'C', 'b', 'q', 'W')}; k = np.cumsum([0] + [len(p['V']) for p in ps]); F = np.concatenate([p['F'] + k[i] for i, p in enumerate(ps)]); use = np.flatnonzero(M['W'].max(0) > .05)
            # (points that lie together must be the same to the simplifier to be taken for a seam)
            V = np.round(M['V'] / 1e-5) * 1e-5; at = np.c_[M['N'], M['W'][:, use], M['U']]; soft = g in ('hanten', 'head', 'armL', 'armR', 'leg'); aw = np.r_[np.full(3, .030 if soft else .016), np.full(len(use), .02), np.full(2, .35)]; f, e = simp(V, F, at, aw, WANT[g][lv], opt=(1 << 3) if lv and g in ('gun', 'hair', 'boot', 'sole', 'glasses') else 0) if len(F) > WANT[g][lv] else (F, 0)
            a = np.linalg.norm(np.cross(V[f[:, 1]] - V[f[:, 0]], V[f[:, 2]] - V[f[:, 0]]), axis=1); f = f[a > 1e-10]; u, inv = np.unique(f, return_inverse=True); rep.append('%s %d%s' % (g, len(f), '' if e < .004 else ' (%.1f mm)' % (e * 1e3))); M['V'] = M['V'] + M['N'] * OUTW.get(g, (0, 0, 0))[lv]
            for q in A: A[q].append(M[q][u])
            Fs.append(inv.reshape(-1, 3) + n); n += len(u)
        A = {k: np.concatenate(v) for k, v in A.items()}; F = np.concatenate(Fs); i = mo.optimize_vertex_cache if hasattr(mo, 'optimize_vertex_cache') else None
        if i: d = np.zeros(F.size, np.uint32); i(d, F.astype(np.uint32).ravel(), F.size, n); F = d.reshape(-1, 3).astype(int)
        print('level', lv, 'triangles', len(F), 'points', n, '|', ', '.join(rep)); out.append((A, F))
    LV, LF = gear.lenses(); LV = gear.settle(LV, (.074, .088)); LN = R.normals(LV, LF)
    with open(WD + 'elder.bin', 'wb') as f:
        f.write(b'ELD1' + struct.pack('<I', len(out)))
        for A, F in out:
            f.write(struct.pack('<II', len(A['V']), F.size)); f.write(A['V'].astype('<f4').tobytes()); f.write(A['N'].astype('<f4').tobytes()); f.write(np.c_[A['T'], A['w']].astype('<f4').tobytes()); f.write(A['U'].astype('<f4').tobytes()); f.write((np.clip(A['C'], 0, 1) * 255 + .5).astype(np.uint8).tobytes()); f.write(A['b'].astype(np.uint8).tobytes()); f.write(A['q'].astype(np.uint8).tobytes()); f.write(F[:, [0, 2, 1]].astype('<i4').tobytes())   # (Godot's fronts go round the other way)
        f.write(struct.pack('<II', len(LV), LF.size)); f.write(LV.astype('<f4').tobytes()); f.write(LN.astype('<f4').tobytes()); f.write(LF[:, [0, 2, 1]].astype('<i4').tobytes())
    # his bones, as GDScript reads them
    r = K.rest(); v3 = lambda v: 'Vector3(%.5f, %.5f, %.5f)' % tuple(np.asarray(v, float)); _, org, M = gear.gun(); V, jo, *_ = K.body(); hand = {}
    for s in 'LR':   # (each hand's own axes: the way its knuckles lie from the wrist, and the way its palm faces)
        w = jo['wrist.' + s][0]; k2, k5, k3 = (jo['finger%d-1.%s' % (n, s)][0] for n in (2, 5, 3)); f = fit.unit(*(k3 - w)); u = k2 - k5; u = fit.unit(*(u - f * (u @ f))); p = np.cross(u, f); p *= np.sign(p @ (jo['finger1-3.' + s][1] - (k2 + k5) / 2)); hand[s] = (f, p)
    s = ['class_name ElderBones', 'extends RefCounted', '## The bones of stage 1\'s old man (ElderArt), made by tools/elder/lods.py: not to be changed by hand. Each is where REST has', '## it in the pose the model is made in (metres, +z his front, +x his left), its own axes the world\'s there, each after its parent.']
    s += ['const B_%s := %d' % (n.upper(), i) for i, n in enumerate(K.NAMES)] + ['const NB := %d' % K.NB, 'const PARENT := [' + ', '.join(str(K.ID[K.PARENT[n]]) if n in K.PARENT else '-1' for n in K.NAMES) + ']', 'const REST := [' + ', '.join(v3(r[n]) for n in K.NAMES) + ']']
    s += ['## the pistol in his right hand, in that pose: the end of its barrel, the way it points, its top, where the spent shell comes out, the middle of its grip', 'const MUZZLE := ' + v3(org + M @ np.array([0, .0055, .2196])), 'const BORE := ' + v3(M[:, 2]), 'const GUN_UP := ' + v3(M[:, 1]), 'const PORT := ' + v3(org + M @ np.array([-.016, .010, .091])), 'const GRIP := ' + v3(org + M @ np.array([0, -.066, .014]))]
    s += ['## each hand there: the way its knuckles lie from the wrist, and the way its palm faces', 'const HAND_L := [%s, %s]' % (v3(hand['L'][0]), v3(hand['L'][1])), 'const HAND_R := [%s, %s]' % (v3(hand['R'][0]), v3(hand['R'][1])), '## a foot: from its ankle to the ball it rolls over (forward), how high the ankle stands, and the way it points (out from straight ahead, radians)', 'const BALL := %.4f' % (np.hypot(*(r['toeL'] - r['ftL'])[[0, 2]])), 'const ANKLE := %.4f' % r['ftL'][1], 'const TOE_OUT := %.4f' % np.arctan2(gear.TOE_OUT[0], gear.TOE_OUT[2])]
    open(WD + 'elderbones.gd', 'w').write('\n'.join(s) + '\n'); print('written %.0f s' % (time.time() - t))
if __name__ == '__main__': main()
