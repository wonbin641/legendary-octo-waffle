"""All of him in one lump the game unpacks (scripts/colossusart.gd): his skin in three finenesses, the heads and the arms in
   three, who is where, his bones.  -> w/colossus.bin (zstd) and w/colossus.json (what lies where in it), w/colossusbones.gd"""
import numpy as np, json, pickle, time, zstandard, clay, form, grow, sinew, low, look as L, bake, threads
from place import WK
WANT = (0, 44000, 20000); THREADS = (300, 130, 0)
def q(a, k): return np.round(np.asarray(a, float) * k) / k                       # (rounded: what cannot be seen need not be kept)
def four(W):
    """the four bones each point goes with most, each as one number: which + how much"""
    top = np.argsort(-W, axis=1)[:, :4]; w = np.take_along_axis(W, top, 1); w = np.where(w < .02, 0, w); w /= w.sum(1, keepdims=True); k = np.round(w * 60).astype(int); k[:, 0] += 60 - k.sum(1); return top + k / 64.
def sores():
    """where the red shines out of him, and he can be hurt most: [(name, place on his skin, the way out, how wide, bone)]"""
    sk = grow.Skin(form.load()); o = []
    for n, part, u, a, r in (('arm', 'armL', .52, 24, .46), ('belly', 'trunk', 6.62, 6, .44), ('breast', 'trunk', 8.86, 50, .42), ('shoulder', 'trunk', 9.0, -50, .30), ('elbow', 'armR', 1.12, 10, .30), ('knee', 'legR', .60, -28, .28), ('hip', 'legL', .22, -24, .26), ('nape', 'trunk', 9.62, 74, .34), ('back', 'trunk', 7.9, 174, .40), ('flank', 'trunk', 7.2, -70, .30)): p, d, up = grow.spot(sk, part, u, a); o.append((n, p, d, r))
    return o
def order(F, n):
    import meshoptimizer as mo
    d = np.zeros(F.size, np.uint32); mo.optimize_vertex_cache(d, np.ascontiguousarray(F, np.uint32).ravel(), F.size, n); f = d.reshape(-1, 3); new = np.full(n, -1); u, first = np.unique(f.ravel(), return_index=True); new[u[np.argsort(first)]] = np.arange(len(u)); return new[f], u[np.argsort(first)]
def main():
    t = time.time(); A = {}; z = np.load(WK + 'uv.npz'); V, N, W, F, uv, tooth = (z[k] for k in ('V', 'N', 'W', 'F', 'uv', 'tooth')); g0 = form.load(); S_ = sores(); glow = np.zeros(len(V))
    for n, p, d, r in S_: glow = np.maximum(glow, sinew.smooth(1.25, .35, np.linalg.norm(V - p, axis=1) / r))
    glow = np.maximum(glow, .30 * sinew.smooth(.62, .20, np.linalg.norm((V - form.HC - [0, -1.02, .15]) / [.8, 1, 1.3], axis=1))); glow[tooth] = 0
    off = clay.sample(g0.a, g0.o, g0.h, V.astype(float), .45); sway = np.clip((off - .07) / .33, 0, 1); sway[tooth] = 0; ph = .5 + .5 * clay.cloud(V.astype(float), .8, 2, 91); C = np.stack([q(np.clip(glow, 0, 1), 32), q(sway, 32), q(np.clip(ph, 0, 1), 16), np.where(tooth, 1., 0.)], 1); X = low.swell(V)
    for lv, n in enumerate(WANT):
        f = F.astype(int); e = 0
        if n: use = [form.ID[k] for k in ('jaw', 'head', 'neck', 'uarmL', 'uarmR', 'farmL', 'farmR', 'thighL', 'thighR', 'shinL', 'shinR')]; at = np.c_[N, uv, W[:, use]]; f, e = low.simp(np.round(X / 1e-4) * 1e-4, F, at, np.r_[np.full(3, .02), np.full(2, .30), np.full(len(use), .015)], n, opt=(1 << 3), err=.03 if lv > 1 else 1.)      # (it minds 32 numbers a point at most)
        a = np.linalg.norm(np.cross(V[f[:, 1]] - V[f[:, 0]], V[f[:, 2]] - V[f[:, 0]]), axis=1); f = f[a > 1e-9]; f, u = order(f, len(V)); v, nn = V[u].astype(float), N[u].astype(float); T, w = bake.frame(v, f, nn, uv[u].astype(float)); T = np.nan_to_num(T); print('skin', lv, 'triangles', len(f), 'points', len(u), 'off %.1f cm' % (e * 100))
        o = dict(V=q(v, 1024), N=q(nn, 100), T=np.c_[q(T, 100), w], U=q(uv[u], 16384), C=C[u], B=four(W[u])); f = f[:, [0, 2, 1]]
        if THREADS[lv]: h, i = threads.threads(z, THREADS[lv]); f = np.concatenate([f, i[:, [0, 2, 1]] + len(u)]); o = {k: np.concatenate([a, h[k]]) for k, a in o.items()}; print('threads', len(i))
        for k, a in o.items(): A['f%d%s' % (lv, k)] = a.astype('<f4')
        A['f%dI' % lv] = f.astype('<i4')
    # the heads and arms, each where it grows: its points stay in its own space, the table says where that is
    pl = pickle.load(open(WK + 'plan.pkl', 'rb')); P = pickle.load(open(WK + 'pieces.pkl', 'rb')); from scipy.spatial import cKDTree; ok = ~tooth; tr = cKDTree(V[ok])
    sc = np.load(WK + 'skin_12.npz'); pv, pf = grow.pieces(dict(pl, arms=[a for a in pl['arms'] if a[5] != 'c'])); s = L.Scene(np.concatenate([sc['V'], pv]), np.concatenate([sc['F'], pf + len(sc['V'])]), N=np.zeros((1, 3))); print('scene %.0f s' % (time.time() - t)); rng = np.random.default_rng(4)
    for kind, items in (('head', pl['heads']), ('arm', [a for a in pl['arms'] if a[5] != 'c'])):
        tab = []; what = []
        for i, it in enumerate(items):
            k, R, at, sz, part = it[:5]; lib = P[kind][k]; root = at if kind == 'arm' else at + R @ (np.array([0, -.10, -.03]) * sz); w = W[ok][tr.query(root, 5)[1]].mean(0); w = np.eye(form.NB)[form.ID['head']] if part == 'skull' else w; tab.append(np.r_[(R[0] * sz), at[0], (R[1] * sz), at[1], (R[2] * sz), at[2], four(w[None])[0], k, sz, rng.random(), {'r': 0, 'd': 1}.get(it[5], 0) if kind == 'arm' else float(part == 'skull')]); what.append(part)
        A[kind[0] + 'T'] = np.array(tab).astype('<f4'); print(kind, len(items), {p: what.count(p) for p in sorted(set(what))})
        for lv in range(3):
            o = {c: [] for c in 'VNTUPC'}; I = []; n = 0
            for i, it in enumerate(items):
                k, R, at, sz = it[:4]; m = P[kind][k]['lod'][lv]; nv = len(m['V']); wv, wn = m['V'] * sz @ R.T + at, m['N'] @ R.T; ao = np.zeros(nv); e = wv + wn * .012; flip = np.linalg.det(R) < 0
                for _ in range(20): d = rng.normal(size=(nv, 3)); d /= np.linalg.norm(d, axis=1, keepdims=True); d = wn + d * .97; d /= np.linalg.norm(d, axis=1, keepdims=True); hit, _, _, _, tf = s.hit(e, d, .7); ao += np.where(hit, np.clip(tf / .7, 0, 1), 1)
                o['V'].append(q(m['V'], 4096)); o['N'].append(q(m['N'], 100)); o['T'].append(np.c_[q(m['T'], 100), m['w'] * (-1 if flip else 1)]); o['U'].append(q(m['U'], 16384)); o['P'].append(np.tile((i + .5, 0.), (nv, 1))); o['C'].append(np.c_[q(ao / 20, 24), q(m['per'][:, 2], 16), q(m['per'][:, 1], 16), np.ones(nv)]); f = m['F'] + n; I.append(f if flip else f[:, [0, 2, 1]]); n += nv
            for c, a in o.items(): A['%s%d%s' % (kind[0], lv, c)] = np.concatenate(a).astype('<f4')
            A['%s%dI' % (kind[0], lv)] = np.concatenate(I).astype('<i4'); print(kind, lv, 'triangles', len(A['%s%dI' % (kind[0], lv)]), 'points', n)
    A['hL'] = np.array([np.r_[h['hinge'], h['gape'], h['eyes'].mean(0), h['top'], h['mouth'], h['wide']] for h in P['head']]).astype('<f4'); A['aL'] = np.array([np.r_[a['elbow'], 0, a['wrist'], 0, a['palm'], 0] for a in P['arm']]).astype('<f4'); print('%.0f s' % (time.time() - t))
    raw = b''; idx = {}
    for k, a in A.items(): b = np.ascontiguousarray(a).tobytes(); idx[k] = [len(raw), len(b)]; raw += b
    z = zstandard.ZstdCompressor(level=19).compress(raw); open(WK + 'colossus.bin', 'wb').write(z); json.dump(dict(size=len(raw), idx=idx), open(WK + 'colossus.json', 'w')); print('raw %.1f MB, packed %.2f MB' % (len(raw) / 1e6, len(z) / 1e6), '%.0f s' % (time.time() - t))
    J = form.joints(); v3 = lambda v: 'Vector3(%.4f, %.4f, %.4f)' % tuple(np.asarray(v, float)); s = ['class_name ColossusBones', 'extends RefCounted', '## The bones of stage 2-2\'s giant (ColossusArt), made by tools/colossus/pack.py: not to be changed by hand. Each is where REST has', '## it in the pose he is made in (metres, +z his front, +x his left), its own axes the world\'s there, each after its parent.']
    s += ['const B_%s := %d' % (n.upper(), i) for i, n in enumerate(form.NAMES)] + ['const NB := %d' % form.NB, 'const PARENT := [' + ', '.join(str(form.ID[form.PARENT[n]]) if n in form.PARENT else '-1' for n in form.NAMES) + ']', 'const REST := [' + ', '.join(v3(J[n]) for n in form.NAMES) + ']', '## his head: the middle of its dome, the hinge of its jaw, how far the mouth hangs open as he is made (degrees)', 'const HEAD_AT := ' + v3(form.HC), 'const GAPE := %.1f' % form.GAPE]
    s += ['## where the red shines out of him: its name, its middle on his skin, the way out, how wide', 'const SORES := [' + ', '.join('["%s", %s, %s, %.2f]' % (n, v3(p), v3(d), r) for n, p, d, r in S_) + ']']; open(WK + 'colossusbones.gd', 'w').write('\n'.join(s) + '\n')
if __name__ == '__main__': main()
