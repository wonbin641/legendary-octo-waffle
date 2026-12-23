"""All the parts together: what can never be seen taken away, how open each point is to the sky, and a place for every
   piece on one square picture. -> w/dense.npz (the fine model) and w/texel.npz (what each texel of the picture is of)"""
import numpy as np, numba as nb, time, sys
import cloth, gear, bones as K, rast_e as R
from place import W as WD, O
SIZE = 2048
# how finely each look is painted (texels for a metre, before all is made to fit)
FINE = {'face': 2.35, 'skin': 1.15, 'hair': 1.1, 'tenugui': 1.6, 'steel': 1.5, 'gold': .3, 'eye': 3.2, 'boot': .95, 'sole': .7, 'sheet': 1.0, 'sleeve': .92, 'shorts': .8}
def parts():
    o = gear.all_() + cloth.hanten() + cloth.band() + cloth.belt() + cloth.shorts(); q = []
    for p in o:
        if p['name'] == 'head': p['look'] = 'face'
        if p['W'][:, [K.ID[n] for n in ('head', 'neck', 'knot')]].sum() > 1:   # (P0: where it was before that, for what is painted by its place)
            f = lambda v: gear.settle(v, (.074, .088) if p['name'] == 'glasses' else None); p['P0'] = p['P'].copy(); p['P'], p['B'] = f(p['P']), f(p['B'])
            if 'at' in p: p['at'] = f(p['at'])
        if p['name'].startswith('leg'): p['P'], p['B'] = gear.shin(p['P']), gear.shin(p['B'])
        q.append(p)
    return q
def cull_ao(o, n=96):
    """rays from every triangle and every point into the pose he is made in"""
    import trimesh; from trimesh.ray.ray_pyembree import RayMeshIntersector as RI
    V, F, k = [], [], 0
    for p in o: V.append(p['B']); F.append(p['F'] + k); k += len(p['B'])
    V, F = np.concatenate(V), np.concatenate(F); ri = RI(trimesh.Trimesh(V, F, process=False)); g = np.random.default_rng(5); a = g.random((n, 2)); z = 1 - a[:, 0]; r = np.sqrt(1 - z * z); D = np.stack([r * np.cos(6.2832 * a[:, 1]), r * np.sin(6.2832 * a[:, 1]), z], 1)
    def seen(P, N, far):
        t = np.where(np.abs(N[:, 1:2]) < .9, [[0, 1., 0]], [[1., 0, 0]]); X = np.cross(t, N); X /= np.linalg.norm(X, axis=1, keepdims=True); Y = np.cross(N, X); s = np.zeros((len(P), 2)); w = 0
        for d in D:
            u = X * d[0] + Y * d[1] + N * max(d[2], .02); h = np.full(len(P), 1e9); loc, ir, it = ri.intersects_location(P + N * .0012, u, multiple_hits=False)
            h[ir] = np.linalg.norm(loc - P[ir], axis=1); s[:, 0] += h > 1.2; s[:, 1] += np.clip(h / far, 0, 1) * d[2]; w += d[2]
        return s[:, 0] / n, s[:, 1] / w
    fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12); esc, _ = seen(V[F].mean(1), fn, .1); k = 0; f = 0
    keeps = {}   # (a left and a right one that share their picture lose the same triangles)
    for p in o: m = len(p['F']); keeps[p['name']] = esc[f:f + m] > (0.012 if p['kind'] in ('skin', 'hair', 'boot') else -1); f += m
    for a in list(keeps):
        b = a[:-1] + 'R'
        if a[-1] == 'L' and b in keeps and not a.startswith(('arm', 'eye')): keeps[a] = keeps[b] = keeps[a] | keeps[b]
    for p in o:   # (and what touches what is seen stays: it is by the edge)
        k = keeps[p['name']]
        if k.all(): continue
        key = np.unique(np.round(p['B'] / 2e-5).astype(np.int64), axis=0, return_inverse=True)[1].ravel()
        for _ in range(2): on = np.zeros(key.max() + 1, bool); on[key[p['F'][k]].ravel()] = True; k = k | on[key[p['F']]].any(1)
        keeps[p['name']] = k
    for p in o:
        N = R.normals(p['B'], p['F']); keep = keeps[p['name']]; keep = keep & (p['B'][p['F']][:, :, 1].min(1) < .600) if p['name'].startswith('leg') else keep; p['F'] = p['F'][keep];   # (no thigh up inside the shorts: it came through them)
        u, inv = np.unique(p['F'], return_inverse=True); p['F'] = inv.reshape(-1, 3)
        for a in ('P', 'P0', 'B', 'uv', 'W', 'src', 'mh', 'tw', 'local', 'bone', 'at'):
            if a in p: p[a] = np.asarray(p[a])[u]
        p['N'] = N[u]; p['ao'] = seen(p['B'], p['N'], .13)[1]
    return o
def weld_normals(o):
    from scipy.spatial import cKDTree
    def go(ps):
        V = np.concatenate([p['B'] for p in ps]); k = np.cumsum([0] + [len(p['B']) for p in ps]); F = np.concatenate([p['F'] + k[i] for i, p in enumerate(ps)]); key = np.unique(np.round(V / 2e-5).astype(np.int64), axis=0, return_inverse=True)[1].ravel(); n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); A = np.zeros((key.max() + 1, 3))
        for c in range(3):
            for j in range(3): A[:, c] += np.bincount(key[F[:, j]], n[:, c], len(A))
        N = A[key]; l = np.linalg.norm(N, axis=1, keepdims=True); N = np.where(l > 1e-14, N / np.maximum(l, 1e-14), [0, 1., 0])
        for i, p in enumerate(ps): p['N'] = N[k[i]:k[i + 1]]
    sheet = [p for p in o if p['name'].split(' ')[0] in ('front', 'back', 'sleeveL', 'sleeveR') and p['look'] in ('sheet', 'sleeve') and not p['name'].startswith('band')]; go(sheet)
    for p in o:
        if any(p is q for q in sheet): continue
        if p['kind'] == 'steel':   # every face by itself where it turns by more than a little
            F = p['F']; V = p['B']; fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); ar = np.linalg.norm(fn, axis=1, keepdims=True); fu = fn / np.maximum(ar, 1e-14); key = np.unique(np.round(V / 2e-5).astype(np.int64), axis=0, return_inverse=True)[1].ravel(); at = {}
            for i, f in enumerate(F):
                for v in f: at.setdefault(key[v], []).append(i)
            new = {}; src = []; NN = []; F2 = np.zeros_like(F)
            for i, f in enumerate(F):
                for j, v in enumerate(f):
                    q = [a for a in at[key[v]] if fu[a] @ fu[i] > .82]; n = fn[q].sum(0); n /= max(np.linalg.norm(n), 1e-14); k = (int(v), tuple(np.round(n, 2)))
                    if k not in new: new[k] = len(src); src.append(v); NN.append(n)
                    F2[i, j] = new[k]
            src = np.array(src); p['F'] = F2; p['N'] = np.array(NN)
            for a in ('P', 'B', 'uv', 'W', 'ao', 'local', 'bone'): p[a] = p[a][src]
        else: go([p])
    return o
def islands(F, n):
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
    e = np.r_[F[:, [0, 1]], F[:, [1, 2]]]; return cc(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), False)[1]
@nb.njit(cache=True)
def _fit(occ, m, H):
    h, w = m.shape; W = occ.shape[1]; py, px = np.nonzero(m)
    for y in range(0, H - h):
        for x in range(0, W - w):
            ok = True
            for k in range(len(py)):
                if occ[y + py[k], x + px[k]]: ok = False; break
            if ok: return y, x
    return -1, -1
def pack(ch, scale, cell=4, pad=1):
    """ch: [(uv in metres, triangles)] -> for each: (turned?, x, y) in cells, or None if they do not all go in"""
    from scipy.ndimage import binary_dilation; n = SIZE // cell; occ = np.zeros((n, n), np.bool_); ms = []
    for uv, F in ch:
        q = (uv - uv.min(0)) * scale / cell + pad; s = np.ceil(q.max(0)).astype(int) + 1 + pad; t, _, _ = R.raster(np.c_[q - .5, np.zeros(len(q))], F, int(s[0]), int(s[1])); m = binary_dilation(t >= 0, iterations=pad, structure=np.ones((3, 3))); ix = np.clip(q.astype(int), 0, s - 1); m[ix[:, 1], ix[:, 0]] = True; ms.append(m)
    out = [None] * len(ch)
    for i in sorted(range(len(ch)), key=lambda i: -max(ms[i].shape) * 4 - ms[i].sum() ** .5):
        best = None
        for turn in (0, 1):
            m = np.ascontiguousarray(ms[i].T[:, ::-1]) if turn else ms[i]
            if max(m.shape) >= n: continue
            y, x = _fit(occ, m, n)
            if y >= 0 and (best is None or y + m.shape[0] < best[0]): best = (y + m.shape[0], y, x, turn, m)
        if best is None: return None
        _, y, x, turn, m = best; occ[y:y + m.shape[0], x:x + m.shape[1]] |= m; out[i] = (turn, x, y, m.shape)
    return out, occ.mean()
def chart(o):
    """-> each part's 'uv' as places on the picture (texels), its 'mpt' metres to a texel, and whose turn it is to be painted ('own')"""
    ch = []; who = []; share = {}
    # pieces of plain cloth (the belt, the insides) take theirs from the skirt's back
    for i, p in enumerate(o):
        p['own'] = True; nm = p['name'].rstrip('LR') if p['look'] not in ('face', 'skin', 'eye') or p['name'].startswith('leg') else p['name']
        if p['look'] in ('plain', 'lining'): p['own'] = False; continue
        if nm in share: p['own'] = False; p['as'] = share[nm]; continue
        share[nm] = i
    groups = {}
    for i, p in enumerate(o):
        if not p['own']: continue
        nm = p['name'].split(' upper')[0]; nm = 'sleeve' if p['look'] == 'sleeve' else nm; groups.setdefault(nm, []).append(i)
    for nm, ids in groups.items():
        uv = np.concatenate([o[i]['uv'] for i in ids]) * FINE[o[ids[0]]['look']]; off = np.cumsum([0] + [len(o[i]['uv']) for i in ids]); F = np.concatenate([o[i]['F'] + off[k] for k, i in enumerate(ids)])
        if o[ids[0]]['look'] == 'gold': uv = uv * 0 + np.random.default_rng(1).random(uv.shape) * .006   # (one patch of gold)
        lab = islands(F, len(uv)) if nm not in ('sleeve', 'front', 'back', 'glasses') else np.zeros(len(uv), int)
        if nm in ('band', 'headband'):   # long strips cut across into shorter ones
            k = 4 if nm == 'band' else 2; v = uv[:, 1]; L = v.max() - v.min(); fv = v[F].mean(1); lf = np.minimum(((fv - v.min()) / L * k).astype(int), k - 1); p = o[ids[0]]; new = np.unique(np.c_[lf.repeat(3), F.ravel()], axis=0, return_inverse=True); q = new[0]; p['F'] = new[1].reshape(-1, 3); sel = q[:, 1]
            for a in ('P', 'P0', 'B', 'uv', 'W', 'N', 'ao', 'tw'):
                if a in p: p[a] = p[a][sel]
            uv = p['uv'] * FINE[p['look']]; F = p['F']; lab = q[:, 0]
        for l in np.unique(lab[F]): m = lab == l; f = F[m[F[:, 0]]]; idx = np.flatnonzero(m); re = np.full(len(uv), -1); re[idx] = np.arange(len(idx)); ch.append((uv[idx], re[f])); who.append((ids, off if nm not in ('band', 'headband') else np.array([0, len(uv)]), idx))
    lo, hi = 500., 1500.; best = None; t = time.time()
    while hi - lo > 12:
        s = (lo + hi) / 2; r = pack(ch, s)
        if r: lo = s; best = (s, r)
        else: hi = s
    s, (pl, fill) = best; print('texels for a metre of cloth %.0f, the picture %.0f%% full, %d pieces, %.0f s' % (s, fill * 100, len(ch), time.time() - t))
    for p in o: p['tex'] = np.full((len(p['P']), 2), -1.0); p['mpt'] = 1 / (s * FINE.get(p['look'], 1.0))
    for (uv, F), (ids, off, idx), (turn, x, y, sh) in zip(ch, who, pl):
        q = (uv - uv.min(0)) * s + 4
        if turn: q = np.stack([sh[1] * 4 - q[:, 1], q[:, 0]], 1)   # (as .T[:, ::-1] turned its cells)
        q = q + [x * 4, y * 4]
        for k, i in enumerate(ids): m = (idx >= off[k]) & (idx < off[k + 1]); o[i]['tex'][idx[m] - off[k]] = q[m]
    for p in o:
        if 'as' in p: p['tex'] = o[p['as']]['tex'].copy()
    b = next(p for p in o if p['name'] == 'back'); sk = (b['P'][:, 1] < .955) & (b['P'][:, 1] > .775) & (np.abs(b['uv'][:, 0]) < .19); A = np.c_[b['uv'][sk], np.ones(sk.sum())]; M = np.linalg.lstsq(A, b['tex'][sk], rcond=None)[0]; vlo, vhi = b['uv'][sk, 1].min() + .006, b['uv'][sk, 1].max() - .006; c = b['uv'][sk].mean(0); print('plain cloth: %.2f x %.2f m, %.2f texels off at most' % (.37, vhi - vlo, np.abs(A @ M - b['tex'][sk]).max()))
    def tri_w(t, half): return half - np.abs(((t + half) % (4 * half)) - 2 * half)   # (there and back again within +-half)
    for p in o:
        if p['look'] in ('plain', 'lining'): u = p['uv'] * [1, 1]; u = u - u.min(0); long = u[:, 1].max() > u[:, 0].max() and p['look'] == 'plain'; u = u[:, ::-1] if long else u; e = u.max(0); u = u - e / 2 + [.02 * (e[0] < .3), 0]; q = np.stack([tri_w(u[:, 0] + .17 * 0, .17) if e[0] > .33 else u[:, 0], (vlo + vhi) / 2 + (tri_w(u[:, 1], (vhi - vlo) / 2 - .004) if e[1] > vhi - vlo - .01 else u[:, 1])], 1); p['tex'] = np.c_[q, np.ones(len(q))] @ M; p['mpt'] = 1 / s
    return o
def texels(o):
    """-> for every texel: part, triangle, its place in it"""
    pid = np.full((SIZE, SIZE), -1, np.int16); tid = np.full((SIZE, SIZE), -1, np.int32); bc = np.zeros((SIZE, SIZE, 2), np.float32)
    for i, p in enumerate(o):
        if not p['own']: continue
        t, _, b = R.raster(np.c_[p['tex'] - .5, np.zeros(len(p['tex']))], p['F'], SIZE, SIZE); m = (t >= 0) & (pid < 0); pid[m] = i; tid[m] = t[m]; bc[m] = b[m]
    return pid, tid, bc
if __name__ == '__main__':
    t = time.time(); o = parts(); print(len(o), 'parts', sum(len(p['F']) for p in o), 'triangles, %.0f s' % (time.time() - t)); o = weld_normals(cull_ao(o)); print('left', sum(len(p['F']) for p in o), '%.0f s' % (time.time() - t)); o = chart(o); pid, tid, bc = texels(o); print('texels used %.0f%%, %.0f s' % ((pid >= 0).mean() * 100, time.time() - t))
    import pickle; pickle.dump(o, open(WD + 'dense.pkl', 'wb')); np.savez(WD + 'texel.npz', pid=pid, tid=tid, bc=bc); import cv2; g = np.random.default_rng(3).integers(60, 255, (len(o) + 1, 3)); g[-1] = 0; cv2.imwrite(O + 'atlas_id.png', cv2.resize(g[pid].astype(np.uint8), (900, 900), interpolation=cv2.INTER_NEAREST))
