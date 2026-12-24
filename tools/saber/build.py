"""All the parts together: what can never be seen taken away, how open each point is to the sky, and a place for every
   piece on one picture of 4096 x 2048. -> w/dense.pkl (the fine model) and w/texel.npz (what each texel of the picture is of)"""
import place, numpy as np, time, sys
import cloth, gear, bones as K, rast_e as R
from cloth import part, quads
from place import W as WD, O
SW, SH = 4096, 2048
_s = open(place.ELDER + 'build.py', encoding='utf8').read().split('def pack(ch, scale')[0]
def _r(a, b):
    global _s; assert _s.count(a) == 1, a; _s = _s.replace(a, b)
_r("[:, :, 1].min(1) < .600)", "[:, :, 1].min(1) < .668)"); _r("for a in ('P', 'P0', 'B', 'uv', 'W', 'src', 'mh', 'tw', 'local', 'bone', 'at'):", "for a in ATT:")
_r("for _ in range(2): on =", "for _ in range(11 if p['name'] == 'head' else 2): on =")      # (the neck goes on well under the collar: one looks down into it)
_r("esc[f:f + m] > (0.012 if p['kind'] in ('skin', 'hair', 'boot') else -1); f += m", "(esc[f:f + m] > (0.012 if p['kind'] in ('skin', 'hair', 'boot') else -1)) | ((p['mh'][p['F']][:, :, 1].max(1) < gear.INSIDE) if p['name'] == 'head' else False); f += m")      # (and the inside of his mouth, which opens)
exec(compile(_s, place.ELDER + 'build.py', 'exec'))      # (cull_ao, weld_normals, islands, _fit: the old man's)
ATT = ('P', 'B', 'B0', 'uv', 'W', 'N', 'mh', 'sp', 'at', 'N0', 'ao0', 'ao')
# how finely each look is painted (texels for a metre, before all is made to fit)
FINE = {'face': 2.10, 'skin': 1.10, 'hair': .95, 'swatch': 1.5, 'linen': 1.0, 'eye': 2.6, 'teeth': 1.3, 'tongue': .7, 'boot': 1.0, 'sole': .7, 'sheet': 1.0, 'sleeve': 1.0, 'band': 1.2, 'sash': 1.3, 'shorts': .75}
def parts():
    o = gear.all_() + cloth.hanten() + cloth.band() + cloth.belt() + cloth.shorts()
    x, y = np.meshgrid(np.linspace(0, .30, 9), np.linspace(0, .20, 9)); V = np.stack([x.ravel() - .15, y.ravel() + 2.6, 0 * x.ravel()], 1); o.append(part('linen', V, V, quads(9, 9), np.stack([x.ravel(), y.ravel()], 1), gear.one('hips', 81), 'cloth', look='linen'))      # (a piece of plain cloth for the insides)
    for p in o:
        if p['look'] in ('lock', 'swatch'): p['kind'] = 'lock'
        if p['name'] == 'band': p['look'] = 'band'
        if p['name'] == 'head' or p['look'] in ('eye', 'hair', 'lock', 'teeth', 'tongue'):   # (B0: where it was before that, for what is painted by its place)
            p['B0'] = p['B'].copy(); p['P'], p['B'] = K.lower(p['P']), K.lower(p['B'])
    return o
def pack(ch, scale, cell=4, pad=1):
    """ch: [(uv in metres, triangles)] -> for each: (turned?, x, y) in cells, or None if they do not all go in"""
    from scipy.ndimage import binary_dilation; nw, nh = SW // cell, SH // cell; occ = np.zeros((nh, nw), np.bool_); ms = []
    for uv, F in ch:
        q = (uv - uv.min(0)) * scale / cell + pad; s = np.ceil(q.max(0)).astype(int) + 1 + pad; t, _, _ = R.raster(np.c_[q - .5, np.zeros(len(q))], F, int(s[0]), int(s[1])); m = binary_dilation(t >= 0, iterations=pad, structure=np.ones((3, 3))); ix = np.clip(q.astype(int), 0, s - 1); m[ix[:, 1], ix[:, 0]] = True; ms.append(m)
    out = [None] * len(ch)
    for i in sorted(range(len(ch)), key=lambda i: -max(ms[i].shape) * 4 - ms[i].sum() ** .5):
        best = None
        for turn in (0, 1):
            m = np.ascontiguousarray(ms[i].T[:, ::-1]) if turn else ms[i]
            if m.shape[0] >= nh or m.shape[1] >= nw: continue
            y, x = _fit(occ, m, nh)
            if y >= 0 and (best is None or y + m.shape[0] < best[0]): best = (y + m.shape[0], y, x, turn, m)
        if best is None: return None
        _, y, x, turn, m = best; occ[y:y + m.shape[0], x:x + m.shape[1]] |= m; out[i] = (turn, x, y, m.shape)
    return out, occ.mean()
def chart(o):
    """-> each part's 'tex', its places on the picture (texels), its 'mpt' metres to a texel, and whose turn it is to be painted ('own')"""
    ch = []; who = []; share = {}; by = {p['name']: p for p in o}
    for i, p in enumerate(o):
        p['own'] = True; nm = p['name'].rstrip('LR') if p['look'] not in ('face', 'skin') or p['name'].startswith('leg') else p['name']
        if p['look'] in ('lining', 'lock'): p['own'] = False; continue
        if nm in share: p['own'] = False; p['as'] = share[nm]; continue
        share[nm] = i
    groups = {}
    for i, p in enumerate(o):
        if p['own']: nm = p['name'].split(' upper')[0]; groups.setdefault('sleeve' if p['look'] == 'sleeve' else nm, []).append(i)
    for nm, ids in groups.items():
        uv = np.concatenate([o[i]['uv'] for i in ids]) * FINE[o[ids[0]]['look']]; off = np.cumsum([0] + [len(o[i]['uv']) for i in ids]); F = np.concatenate([o[i]['F'] + off[k] for k, i in enumerate(ids)]); lab = islands(F, len(uv)) if nm not in ('sleeve', 'front', 'back') else np.zeros(len(uv), int)
        for l in np.unique(lab[F]): m = lab == l; f = F[m[F[:, 0]]]; idx = np.flatnonzero(m); re = np.full(len(uv), -1); re[idx] = np.arange(len(idx)); ch.append((uv[idx], re[f])); who.append((ids, off, idx))
    lo, hi = 700., 2200.; best = None; t = time.time()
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
    def of(b): A = np.c_[b['uv'], np.ones(len(b['uv']))]; M = np.linalg.lstsq(A, b['tex'], rcond=None)[0]; return M
    def tri_w(t, half): return half - np.abs(((t + half) % (4 * half)) - 2 * half)   # (there and back again within +-half)
    ml, mh = of(by['linen']), of(by['swatch'])
    for p in o:
        if p['look'] == 'lining': u = p['uv'] - p['uv'].min(0); q = np.stack([.15 + tri_w(u[:, 0] - .15, .146), .10 + tri_w(u[:, 1] - .10, .096)], 1); p['tex'] = np.c_[q, np.ones(len(q))] @ ml; p['mpt'] = 1 / s
        if p['look'] == 'lock': p['tex'] = np.c_[p['uv'], np.ones(len(p['uv']))] @ mh
    return o
def texels(o):
    """-> for every texel: part, triangle, its place in it"""
    pid = np.full((SH, SW), -1, np.int16); tid = np.full((SH, SW), -1, np.int32); bc = np.zeros((SH, SW, 2), np.float32)
    for i, p in enumerate(o):
        if not p['own']: continue
        t, _, b = R.raster(np.c_[p['tex'] - .5, np.zeros(len(p['tex']))], p['F'], SW, SH); m = (t >= 0) & (pid < 0); pid[m] = i; tid[m] = t[m]; bc[m] = b[m]
    return pid, tid, bc
if __name__ == '__main__':
    t = time.time(); o = parts(); print(len(o), 'parts', sum(len(p['F']) for p in o), 'triangles, %.0f s' % (time.time() - t), flush=True); o = cull_ao(o); print('left', sum(len(p['F']) for p in o), '%.0f s' % (time.time() - t), flush=True); o = weld_normals(o)
    for p in o:
        if p['look'] in ('sheet', 'sleeve') and not p.get('dark'):   # (the coat under his arms: dark only while the arm hangs down on it, which it hardly ever does)
            q = np.abs(p['B'][:, 0]) - .165, p['B'][:, 1] - 1.265; k = np.exp(-(q[0] ** 2 + q[1] ** 2) / (2 * .095 ** 2)); p['ao'] = 1 - (1 - p['ao']) * (1 - .85 * k)
    for p in o:      # (his mouth as it is when it is open: the farther in the darker)
        m = p['mh'][:, 1] < gear.INSIDE if p['name'] == 'head' else np.full(len(p['P']), p['kind'] == 'wet')
        if m.any(): p['ao'][m] = .10 + (.80 if p['kind'] == 'wet' else .62) * np.exp(-(.127 - p['B0'][m, 2]).clip(0) / .024)
    for p in o:
        if 'N0' in p: p['N'] = p['N0']; p['ao'] = np.clip(p['ao'] * .45 + .55, 0, 1) * p['ao0']
    o = chart(o); pid, tid, bc = texels(o); print('texels used %.0f%%, %.0f s' % ((pid >= 0).mean() * 100, time.time() - t))
    import pickle; pickle.dump(o, open(WD + 'dense.pkl', 'wb')); np.savez(WD + 'texel.npz', pid=pid, tid=tid, bc=bc); import cv2; g = np.random.default_rng(3).integers(60, 255, (len(o) + 1, 3)); g[-1] = 0; im = cv2.resize(g[pid].astype(np.uint8), (1400, 700), interpolation=cv2.INTER_NEAREST)
    for p in o:
        if p['own'] and len(p['tex']): c = p['tex'].mean(0) * 1400 / SW; cv2.putText(im, p['name'], (int(c[0]) - 20, int(c[1])), 0, .4, (0, 0, 0), 2); cv2.putText(im, p['name'], (int(c[0]) - 20, int(c[1])), 0, .4, (255, 255, 255), 1)
    cv2.imwrite(O + 'atlas_id.png', im)
