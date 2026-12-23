"""Four of him for the game, from close by to far off: the fine model with fewer triangles, each piece as many as it is worth;
   and the hilts. -> w/saber.bin (pack.gd turns it into Godot's meshes) and w/saberbones.gd (his bones, as GDScript reads them)"""
import place, numpy as np, pickle, struct, time
import bones as K, fit, gear, hilt, rast_e as R
from place import W as WD
from build import SW, SH
_s = open(place.ELDER + 'lods.py', encoding='utf8').read(); exec(compile(_s[:_s.index('LOOKS = {')] + _s[_s.index('def tangents(p):'):_s.index('def main():')], place.ELDER + 'lods.py', 'exec'))      # (tangents, simp: the old man's)
LOOKS = {'cloth': .0, 'boot': .2, 'skin': .4, 'hair': .6, 'lock': .6, 'wet': .9, 'eye': 1.0}
def group(p):
    n = p['name']
    for k in ('head', 'eye', 'teeth', 'tongue', 'hair', 'locks0', 'locks1', 'armL', 'armR', 'band', 'belt', 'shorts', 'leg', 'boot', 'sole'):
        if n.startswith(k): return 'lining' if n == 'band in' or n.startswith('shorts in') else k
    return 'lining' if p['look'] == 'lining' and not n.startswith('lip') and 'edge' not in n else 'coat'
WANT = {'head': (8800, 2800, 900, 420), 'eye': (900, 180, 99, 99), 'teeth': (1500, 260, 0, 0), 'tongue': (224, 80, 0, 0), 'hair': (2600, 800, 420, 170), 'locks0': (99999, 0, 0, 0), 'locks1': (0, 99999, 0, 0), 'armL': (4200, 1150, 300, 90), 'armR': (4200, 1150, 300, 90), 'coat': (13500, 4400, 1500, 560), 'lining': (3300, 1000, 330, 100), 'band': (1900, 640, 240, 100), 'belt': (3200, 900, 240, 80), 'shorts': (1700, 520, 210, 90), 'leg': (2000, 560, 220, 90), 'boot': (5200, 1400, 440, 170), 'sole': (900, 320, 140, 60)}
OUTW = {'band': (0, .0008, .0022, .005), 'belt': (0, .0006, .0018, .004), 'hair': (0, .0006, .0045, .006)}      # (what lies over something else a little farther out when both are coarser; far off the cap alone is all his hair)
SOFT = ('coat', 'head', 'armL', 'armR', 'leg')
HOLE = {}
def give(p, o):
    """how it gives way (SaberArt's shader): .6 to 1 for all that an arm in its sleeve may lie against (the coat's body and what goes with it; less and less towards the armhole's seam), .2 to .4 for the sleeve, kept out of the arm in it (.2 its lining, up to .4 its outside; from the armhole on more and more), .5 for that arm as far as the sleeve reaches"""
    from scipy.spatial import cKDTree; n = p['name']; B = p['B']; k = np.zeros(len(B))
    if not HOLE: q = [a for a in o if a['name'] in ('sleeveL', 'sleeveR')]; r = np.concatenate([a['B'][a['sp'][:, 0] < .01] for a in q]); HOLE['t'] = cKDTree(r); HOLE['low'] = cKDTree(r[r[:, 1] < 1.305])
    if n.startswith(('front', 'back', 'band', 'belt', 'shorts')): k = .6 + .4 * K.ss(.010, .085, HOLE['t'].query(B)[0]) if p['look'] == 'sheet' or p['look'] == 'lining' else np.ones(len(B))
    elif n == 'head': k[p['W'][:, [K.ID[b] for b in ('chest', 'spine', 'clavL', 'clavR', 'shoL', 'shoR', 'pitL', 'pitR')]].sum(1) > .5] = 1
    elif n.startswith(('sleeve', 'lip')): k = np.where(p.get('dark') == 2, .2, .4) * K.ss(.02, .14, HOLE['t'].query(B)[0])
    elif n[:3] == 'arm': m = [1 if n[3] == 'L' else -1, 1, 1]; e, w = fit.ELB_B * m, fit.WRI_B * m; k = .5 * (1 - K.ss(.50, .66, ((B - e) @ (w - e)) / ((w - e) @ (w - e)))); k[k < .42] = 0
    return k
def under(p):
    """how much of the cloth right under his arm a point is of (the lowest part of the armhole and 5 cm round it): drawn in between arm and side when the arm hangs down"""
    return np.clip(1 - (HOLE['low'].query(p['B'])[0] / .055) ** 2, 0, 1) ** 2 if p['name'].startswith(('front', 'back', 'sleeve')) else np.zeros(len(p['B']))
def eye_far(p):
    """an eye for far off: a few of its own points, its iris and pupil where they were -> triangles"""
    d = p['B'] - p['at'][0]; d = d / np.linalg.norm(d, axis=1, keepdims=True); t = np.linspace(0, 2 * np.pi, 7); q = lambda a, t: np.argmax(d @ [np.sin(a) * np.cos(t), np.sin(a) * np.sin(t), np.cos(a)]); r = [[q(a, x) for x in t[:-1]] for a in (.47, 1.35)]; o = q(0, 0); f = []
    for i in range(6): j = (i + 1) % 6; f += [[o, r[0][i], r[0][j]], [r[0][i], r[1][i], r[1][j]], [r[0][i], r[1][j], r[0][j]]]
    f = np.array(f); n = np.cross(p['B'][f[:, 1]] - p['B'][f[:, 0]], p['B'][f[:, 2]] - p['B'][f[:, 0]]); bad = (n * d[f[:, 0]]).sum(1) < 0; f[bad] = f[bad][:, ::-1]; return f
def main():
    t = time.time(); o = pickle.load(open(WD + 'dense.pkl', 'rb')); G = {}
    for p in o:
        if p['look'] in ('swatch', 'linen'): continue
        T, w = tangents(p); W = p['W'].copy(); top = np.argsort(-W, axis=1)[:, :4]; q = np.take_along_axis(W, top, 1); q /= q.sum(1, keepdims=True); by = np.floor(q * 255 + .5).astype(int); by[:, 0] += 255 - by.sum(1); ao = np.clip(p['ao'], 0, 1); ao = (.45 + .55 * ao if p['look'] in ('lining', 'shorts') and p.get('dark') != 2 else ao) * (.50 if p.get('dark') == 2 else .62 if p.get('dark') else 1); c = np.zeros((len(W), 4)); c[:, 0] = ao; c[:, 1] = LOOKS[p['kind']]; c[:, 2] = give(p, o); c[:, 3] = 1 - under(p); G.setdefault(group(p), []).append(dict(at=p.get('at'), V=p['B'], N=p['N'], T=T, w=w, U=p['tex'] / [SW, SH], C=c, b=top, q=by, W=W, F=p['F'], m=(p['mh'][:, 1] < gear.INSIDE) if p['name'] == 'head' else np.full(len(W), p['name'].endswith('upper in'))))
    out = []
    for lv in range(4):
        A = {k: [] for k in 'VNTwUCbq'}; Fs = []; n = 0; rep = []
        for g, ps in G.items():
            want = WANT[g][lv]
            if want == 0: continue
            M = {k: np.concatenate([p[k] for p in ps]) for k in ('V', 'N', 'T', 'w', 'U', 'C', 'b', 'q', 'W')}; k = np.cumsum([0] + [len(p['V']) for p in ps]); F = np.concatenate([(eye_far(dict(B=p['V'], at=p['at'])) if g == 'eye' and lv > 1 else p['F']) + k[i] for i, p in enumerate(ps)]); use = np.flatnonzero(M['W'].max(0) > .05); ins = np.concatenate([p['m'] for p in ps]); F = F[~ins[F].all(1)] if lv > 1 else F      # (far off his mouth stays shut, and one cannot look down his neck: nothing in them)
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
