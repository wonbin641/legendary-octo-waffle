"""Four of him for the game, from close by to far off: the fine model with fewer triangles, each piece as many as it is worth;
   and the hilts. -> w/saber.bin (pack.gd turns it into Godot's meshes) and w/saberbones.gd (his bones, as GDScript reads them)"""
import place, numpy as np, pickle, struct, time
import bones as K, fit, gear, hilt, rast_e as R
from place import W as WD
from build import SW, SH
_s = open(place.ELDER + 'lods.py', encoding='utf8').read(); exec(compile(_s[:_s.index('LOOKS = {')] + _s[_s.index('def tangents(p):'):_s.index('def main():')], place.ELDER + 'lods.py', 'exec'))      # (tangents, simp: the old man's)
LOOKS = {'cloth': .0, 'boot': .2, 'skin': .4, 'hair': .6, 'lock': .6, 'eye': 1.0}
def group(p):
    n = p['name']
    for k in ('head', 'eye', 'hair', 'locks0', 'locks1', 'armL', 'armR', 'band', 'belt', 'shorts', 'leg', 'boot', 'sole'):
        if n.startswith(k): return 'lining' if n == 'band in' or n.startswith('shorts in') else k
    return 'lining' if p['look'] == 'lining' and not n.startswith('lip') and 'edge' not in n else 'coat'
WANT = {'head': (8200, 2600, 760, 230), 'eye': (900, 180, 60, 0), 'hair': (2600, 800, 420, 170), 'locks0': (99999, 0, 0, 0), 'locks1': (0, 99999, 0, 0), 'armL': (4200, 1150, 300, 90), 'armR': (4200, 1150, 300, 90), 'coat': (13500, 4400, 1500, 560), 'lining': (2600, 800, 260, 80), 'band': (1900, 640, 240, 100), 'belt': (3200, 900, 240, 80), 'shorts': (1700, 520, 210, 90), 'leg': (2000, 560, 220, 90), 'boot': (5200, 1400, 440, 170), 'sole': (900, 320, 140, 60)}
OUTW = {'band': (0, .0008, .0022, .005), 'belt': (0, .0006, .0018, .004), 'hair': (0, .0006, .0045, .006)}      # (what lies over something else a little farther out when both are coarser; far off the cap alone is all his hair)
SOFT = ('coat', 'head', 'armL', 'armR', 'leg')
def main():
    t = time.time(); o = pickle.load(open(WD + 'dense.pkl', 'rb')); G = {}
    for p in o:
        if p['look'] in ('swatch', 'linen'): continue
        T, w = tangents(p); W = p['W'].copy(); top = np.argsort(-W, axis=1)[:, :4]; q = np.take_along_axis(W, top, 1); q /= q.sum(1, keepdims=True); by = np.floor(q * 255 + .5).astype(int); by[:, 0] += 255 - by.sum(1); ao = np.clip(p['ao'], 0, 1) * (.50 if p.get('dark') == 2 else .62 if p.get('dark') else 1); c = np.zeros((len(W), 4)); c[:, 0] = ao; c[:, 1] = LOOKS[p['kind']]; c[:, 3] = 1; G.setdefault(group(p), []).append(dict(V=p['B'], N=p['N'], T=T, w=w, U=p['tex'] / [SW, SH], C=c, b=top, q=by, W=W, F=p['F']))
    out = []
    for lv in range(4):
        A = {k: [] for k in 'VNTwUCbq'}; Fs = []; n = 0; rep = []
        for g, ps in G.items():
            want = WANT[g][lv]
            if want == 0: continue
            M = {k: np.concatenate([p[k] for p in ps]) for k in ('V', 'N', 'T', 'w', 'U', 'C', 'b', 'q', 'W')}; k = np.cumsum([0] + [len(p['V']) for p in ps]); F = np.concatenate([p['F'] + k[i] for i, p in enumerate(ps)]); use = np.flatnonzero(M['W'].max(0) > .05)
            # (points that lie together must be the same to the simplifier to be taken for a seam)
            V = np.round(M['V'] / 1e-5) * 1e-5; at = np.c_[M['N'], M['W'][:, use], M['U'] * [2, 1]]; aw = np.r_[np.full(3, .030 if g in SOFT else .016), np.full(len(use), .02), np.full(2, .35)]; f, e = simp(V, F, at, aw, want, opt=(1 << 3) if lv and g in ('hair', 'boot', 'sole') else 0) if len(F) > want else (F, 0)
            a = np.linalg.norm(np.cross(V[f[:, 1]] - V[f[:, 0]], V[f[:, 2]] - V[f[:, 0]]), axis=1); f = f[a > 1e-10]; u, inv = np.unique(f, return_inverse=True); rep.append('%s %d%s' % (g, len(f), '' if e < .004 else ' (%.1f mm)' % (e * 1e3))); M['V'] = M['V'] + M['N'] * OUTW.get(g, (0, 0, 0, 0))[lv]
            for q in A: A[q].append(M[q][u])
            Fs.append(inv.reshape(-1, 3) + n); n += len(u)
        A = {k: np.concatenate(v) for k, v in A.items()}; F = np.concatenate(Fs); d = np.zeros(F.size, np.uint32); mo.optimize_vertex_cache(d, F.astype(np.uint32).ravel(), F.size, n); F = d.reshape(-1, 3).astype(int); print('level', lv, 'triangles', len(F), 'points', n, '|', ', '.join(rep), flush=True); out.append((A, F))
    with open(WD + 'saber.bin', 'wb') as f:
        f.write(b'SAB1' + struct.pack('<I', len(out)))
        for A, F in out:
            f.write(struct.pack('<II', len(A['V']), F.size)); f.write(A['V'].astype('<f4').tobytes()); f.write(A['N'].astype('<f4').tobytes()); f.write(np.c_[A['T'], A['w']].astype('<f4').tobytes()); f.write(A['U'].astype('<f4').tobytes()); f.write((np.clip(A['C'], 0, 1) * 255 + .5).astype(np.uint8).tobytes()); f.write(A['b'].astype(np.uint8).tobytes()); f.write(A['q'].astype(np.uint8).tobytes()); f.write(F[:, [0, 2, 1]].astype('<i4').tobytes())   # (Godot's fronts go round the other way)
        f.write(struct.pack('<I', len(hilt.ALL)))
        for k, g in hilt.ALL.items(): V, N, C, F = g(); f.write(k.encode().ljust(8)); f.write(struct.pack('<II', len(V), F.size)); f.write(V.astype('<f4').tobytes()); f.write(N.astype('<f4').tobytes()); f.write((C * 255 + .5).astype(np.uint8).tobytes()); f.write(F[:, [0, 2, 1]].astype('<i4').tobytes())
    r = K.rest(); v3 = lambda v: 'Vector3(%.5f, %.5f, %.5f)' % tuple(np.asarray(v, float)); V, jo, *_ = K.body(); hand = {}
    for s in 'LR':   # (each hand's own axes: the way its knuckles lie from the wrist, and the way its palm faces)
        w = jo['wrist.' + s][0]; k2, k5, k3 = (jo['finger%d-1.%s' % (n, s)][0] for n in (2, 5, 3)); f = fit.unit(*(k3 - w)); u = k2 - k5; u = fit.unit(*(u - f * (u @ f))); p = np.cross(u, f); c, d = K.hold(s); p = p * np.sign(p @ (c - (k2 + k5) / 2)); hand[s] = (f, p, c, d)
    s = ['class_name SaberBones', 'extends RefCounted', '## The bones of stage 1-2\'s light-saber men (SaberArt), made by tools/saber/lods.py: not to be changed by hand. Each is where REST', '## has it in the pose the model is made in (metres, +z his front, +x his left), its own axes the world\'s there, each after its parent.']
    s += ['const B_%s := %d' % (n.upper(), i) for i, n in enumerate(K.NAMES)] + ['const NB := %d' % K.NB, 'const PARENT := [' + ', '.join(str(K.ID[K.PARENT[n]]) if n in K.PARENT else '-1' for n in K.NAMES) + ']', 'const REST := [' + ', '.join(v3(r[n]) for n in K.NAMES) + ']']
    s += ['## each hand there: the way its knuckles lie from the wrist, the way its palm faces, the middle of the hilt in it, the way of the blade'] + ['const HAND_%s := [%s]' % (a, ', '.join(v3(q) for q in hand[a])) for a in 'LR']
    s += ['## his sleeves hang from here in that pose: the way the upper arm and the forearm go, and what is then their front', 'const ARM_L := [%s, %s, %s, %s]' % tuple(v3(q) for q in (fit.UA_D, fit.FA_D, fit.UP_U, fit.UP_F)), '## a foot: from its ankle to the ball it rolls over (forward), how high the ankle stands, and the way it points (out from straight ahead, radians)', 'const BALL := %.4f' % (np.hypot(*(r['toeL'] - r['ftL'])[[0, 2]])), 'const ANKLE := %.4f' % r['ftL'][1], 'const TOE_OUT := %.4f' % np.arctan2(gear.TOE_OUT[0], gear.TOE_OUT[2])]
    open(WD + 'saberbones.gd', 'w').write('\n'.join(s) + '\n'); print('written %.0f s' % (time.time() - t))
if __name__ == '__main__': main()
