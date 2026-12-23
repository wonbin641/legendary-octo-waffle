"""부품을 펼쳐 한 장의 그림(2048 × 2048)에 앉혀요: python unwrap.py <폴더> → atlas.npz
돌림·튜브는 지을 때 적은 좌표로, 나머지는 같은 쪽을 보는 면끼리 묶어 펼쳐요. 같은 조각 안에서 어디서도 안 보이는 면은 버리고, 그늘진 면은 성기게 앉혀요."""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from model import *
import numba as nb
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
SIZE = 2048

def evaluate(o):
    """an object's triangles as they are drawn: places, normals, and its own picture places where it has them"""
    if o.get('weighted'): m = o.modifiers.new('wn', 'WEIGHTED_NORMAL'); m.keep_sharp = True; m.weight = 60
    dg = bpy.context.evaluated_depsgraph_get(); me = o.evaluated_get(dg).to_mesh(); me.calc_loop_triangles()
    nl = len(me.loops); co = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
    vi = np.empty(nl, np.int32); me.loops.foreach_get('vertex_index', vi); nr = np.empty(nl * 3, np.float32); me.corner_normals.foreach_get('vector', nr); nr = nr.reshape(-1, 3)
    nt = len(me.loop_triangles); tl = np.empty(nt * 3, np.int32); me.loop_triangles.foreach_get('loops', tl); tl = tl.reshape(-1, 3); tp = np.empty(nt, np.int32); me.loop_triangles.foreach_get('polygon_index', tp)
    uv = None
    if o.get('uv'): uv = np.empty(nl * 2, np.float32); me.uv_layers['uv'].data.foreach_get('uv', uv); uv = uv.reshape(-1, 2)
    return co, vi, nr, tl, tp, uv

def charts_flat(co, vi, tl, tp, lim=math.cos(math.radians(52))):
    """the faces gathered into pieces that lie nearly flat, each laid out square on to its middle"""
    P = co[vi[tl]]; fn = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); ar = np.linalg.norm(fn, axis=1) + 1e-20; fn /= ar[:, None]
    npol = tp.max() + 1; pn = np.zeros((npol, 3)); pa = np.zeros(npol)
    np.add.at(pn, tp, fn * ar[:, None]); np.add.at(pa, tp, ar); pn /= np.linalg.norm(pn, axis=1)[:, None] + 1e-20
    ed = {}
    for t in range(len(tl)):
        v = vi[tl[t]]
        for a, b in ((v[0], v[1]), (v[1], v[2]), (v[2], v[0])): ed.setdefault((min(a, b), max(a, b)), []).append(tp[t])
    nbr = [set() for _ in range(npol)]
    for fs in ed.values():
        for a in fs:
            for b in fs:
                if a != b: nbr[a].add(b)
    ch = -np.ones(npol, np.int32); k = 0; axes = []
    for s in np.argsort(-pa):
        if ch[s] >= 0: continue
        ch[s] = k; mean = pn[s] * pa[s]; st = [s]; seed = pn[s]
        while st:
            f = st.pop(0)
            for g in nbr[f]:
                if ch[g] < 0 and pn[g].dot(seed) > lim: ch[g] = k; mean = mean + pn[g] * pa[g]; st.append(g)
        axes.append(mean / np.linalg.norm(mean)); k += 1
    uv = np.zeros((len(tl), 3, 2), np.float32); cid = ch[tp]
    for c in range(k):
        n = axes[c]; w = cid == c; Q = P[w].reshape(-1, 3)
        a = np.eye(3)[np.argmin(np.abs(n))]; x = np.cross(a, n); x /= np.linalg.norm(x); y = np.cross(n, x); q = np.stack([Q @ x, Q @ y], 1)
        # turned to lie in the smallest box
        best = None; h = q - q.mean(0)
        for d in range(0, 90, 3): r = math.radians(d); R = np.array([[math.cos(r), -math.sin(r)], [math.sin(r), math.cos(r)]]); z = h @ R.T; e = np.ptp(z, axis=0); s = e[0] * e[1]; best = (s, z) if best is None or s < best[0] - 1e-12 else best
        uv[w] = best[1].reshape(-1, 3, 2)
    return uv, cid, k
def charts_given(vi, tl, uv0):
    U = uv0[tl]; par = {}
    def find(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    keys = []
    for t in range(len(tl)):
        ks = [(int(vi[tl[t][j]]), int(round(float(U[t, j, 0]) * 2e4)), int(round(float(U[t, j, 1]) * 2e4))) for j in range(3)]; keys.append(ks)
        for q in ks: par.setdefault(q, q)
        a = find(ks[0]); [par.__setitem__(find(q), a) for q in ks[1:]]
    ids = {}; cid = np.array([ids.setdefault(find(ks[0]), len(ids)) for ks in keys], np.int32); return U.astype(np.float32).copy(), cid, len(ids)

@nb.njit(cache=True)
def place(occ, ww, hh, m, y0):
    """the first free place for a mask, row by row from y0"""
    H, W = occ.shape
    # the mask's cells, its rims first
    ys, xs = np.nonzero(m); n = len(ys)
    for y in range(y0, H - hh + 1):
        x = 0
        while x <= W - ww:
            ok = True
            for i in range(n):
                if occ[y + ys[i], x + xs[i]]: ok = False; break
            if ok: return y, x
            x += 1
    return -1, -1
@nb.njit(cache=True)
def cover(tri, m, cell, pad):
    """the cells a chart's triangles touch, with room round them"""
    H, W = m.shape
    for t in range(tri.shape[0]):
        a = tri[t] / cell; x0 = max(0, int(math.floor(a[:, 0].min() - pad))); x1 = min(W - 1, int(math.ceil(a[:, 0].max() + pad))); y0 = max(0, int(math.floor(a[:, 1].min() - pad))); y1 = min(H - 1, int(math.ceil(a[:, 1].max() + pad)))
        s = (a[1, 0] - a[0, 0]) * (a[2, 1] - a[0, 1]) - (a[2, 0] - a[0, 0]) * (a[1, 1] - a[0, 1]); s = 1.0 if s >= 0 else -1.0
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if m[y, x]: continue
                px = x + 0.5; py = y + 0.5; ok = True
                for k in range(3):
                    q = (k + 1) % 3; ex = a[q, 0] - a[k, 0]; ey = a[q, 1] - a[k, 1]; L = math.sqrt(ex * ex + ey * ey) + 1e-9
                    if s * (ex * (py - a[k, 1]) - ey * (px - a[k, 0])) / L < -(pad + 0.71): ok = False; break
                if ok: m[y, x] = True
def pack(tris, scales, size, cell=2, pad=0.55):
    """each chart's triangles (metres) laid on the picture at `scales` (pixels a metre): their places in pixels, or None if they do not fit"""
    G = size // cell; occ = np.zeros((G, G), np.bool_); out = [None] * len(tris); it = []
    for i, t in enumerate(tris): q = t * scales[i]; q = q - q.reshape(-1, 2).min(0); e = q.reshape(-1, 2).max(0); it.append((max(e) , e[0] * e[1], i, q, e))
    it.sort(key=lambda a: (-a[0], -a[1])); at = {}
    for big, _, i, q, e in it:
        best = None
        for rot in (0, 1):
            z = q if rot == 0 else np.stack([q[..., 1], e[0] - q[..., 0]], -1); f = e if rot == 0 else e[::-1]; off = (1.0 + pad) * cell
            w = int(math.ceil((f[0] + 2 * off) / cell)); h = int(math.ceil((f[1] + 2 * off) / cell))
            if w > G or h > G: continue
            m = np.zeros((h, w), np.bool_); cover((z + off).astype(np.float64), m, float(cell), pad); m = m[:, :]
            key = (h // 3, w // 3); y, x = place(occ, w, h, m, at.get(key, 0) if max(w, h) < 26 else 0)
            if y < 0: continue
            if best is None or y + h < best[0]: best = (y + h, y, x, m, z + off, key)
        if best is None: return None
        _, y, x, m, z, key = best; occ[y:y + m.shape[0], x:x + m.shape[1]] |= m; out[i] = z + np.array([x, y]) * cell; at[key] = max(at.get(key, 0), y - 2)
    return out, occ.mean()

def scene_of(tri): sc = rtcs.EmbreeScene(); TriangleMesh(sc, tri.astype(np.float32)); return sc
def dirs(n, seed=1):
    i = np.arange(n) + 0.5; g = np.pi * (1 + 5 ** 0.5); z = np.sqrt(1 - i / n); r = np.sqrt(i / n); return np.stack([r * np.cos(g * i), r * np.sin(g * i), z], 1).astype(np.float32)   # (more of them straight out: the light's own share)
def basis(n):
    a = np.where(np.abs(n[:, :1]) < 0.9, np.array([[1.0, 0, 0]]), np.array([[0, 1.0, 0]])); x = np.cross(a, n); x /= np.linalg.norm(x, axis=1)[:, None] + 1e-12; return x, np.cross(n, x)
def seen(tri, nrm, sc, rays=48, reach=3.0):
    """the share of its sky each triangle can see, from its middle and near its corners"""
    c = tri.mean(1, keepdims=True); pts = np.concatenate([c, tri * 0.86 + c * 0.14], 1); D = dirs(rays); x, y = basis(nrm); k = np.zeros(len(tri))
    best = np.zeros(len(tri))
    for j in range(4):
        o = (pts[:, j] + nrm * 0.0003); d = (x[:, None] * D[None, :, :1] + y[:, None] * D[None, :, 1:2] + nrm[:, None] * D[None, :, 2:]).reshape(-1, 3).astype(np.float32)
        h = sc.run(np.repeat(o, rays, 0).astype(np.float32), d, np.full(len(d), reach, np.float32), query='OCCLUDED').reshape(-1, rays)
        q = (h < 0).mean(1)   # (-1: nothing in its way)
        best = np.maximum(best, q); k += q
    return k / 4, best

def main(out):
    ps = build(); L = []
    for i, p in enumerate(ps):
        co, vi, nr, tl, tp, uv0 = evaluate(p['obj'])
        A = co[vi[tl]].astype(np.float64); w = np.linalg.norm(np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]), axis=1) > 1e-11; tl = tl[w]; tp = np.unique(tp[w], return_inverse=True)[1]   # (slivers of nothing go)
        if uv0 is None: uv, cid, k = charts_flat(co, vi, tl, tp)
        else: uv, cid, k = charts_given(vi, tl, uv0)
        L.append(dict(i=i, P=co[vi[tl]].astype(np.float64), N=nr[tl].astype(np.float64), uv=uv.astype(np.float64), cid=cid, k=k))
    # everything as it stands, to see what hides what
    allT = []; bone = []; own = []
    for q in L:
        for m, b in ps[q['i']]['places']:
            M = np.array(m); T = q['P'] @ M[:3, :3].T + M[:3, 3]
            if np.linalg.det(M[:3, :3]) < 0: T = T[:, ::-1]
            allT.append(T); bone.append(np.full(len(T), b)); own.append(np.full(len(T), q['i']))
    allT = np.concatenate(allT); bone = np.concatenate(bone); still = ~np.isin(bone, [b for a in PROP for b in a])
    whole = scene_of(allT[still]); parts = {b: scene_of(allT[bone == b]) for b in range(NB) if (bone == b).any()}
    test = whole.run(np.array([[0, 5, 0]], np.float32), np.array([[0, -1, 0]], np.float32), np.array([10], np.float32), query='OCCLUDED'); miss = whole.run(np.array([[9, 5, 0]], np.float32), np.array([[0, -1, 0]], np.float32), np.array([10], np.float32), query='OCCLUDED')
    assert test[0] == 0 and miss[0] == -1
    tris = []; dens = []; back = []; drop = 0; n0 = 0
    for q in L:
        p = ps[q['i']]; m, b = p['places'][0]; M = np.array(m); R = M[:3, :3]; T = q['P'] @ R.T + M[:3, 3]; fn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); fn /= np.linalg.norm(fn, axis=1)[:, None] + 1e-20
        if np.linalg.det(R) < 0: fn = -fn
        _, in_own = seen(T, fn, parts[b]); q['sky'], _ = seen(T, fn, whole)
        keep = (in_own > 0.0) | (p['name'] == 'screw'); print('   %s: %d of its %d triangles cannot be seen' % (p['name'], (~keep).sum(), len(keep))) if (~keep).mean() > 0.45 else None; drop += (~keep).sum() * len(p['places']); n0 += len(keep) * len(p['places']); q['keep'] = keep
        for c in range(q['k']):
            w = (q['cid'] == c) & keep
            if not w.any(): continue
            a = np.linalg.norm(np.cross(q['P'][w][:, 1] - q['P'][w][:, 0], q['P'][w][:, 2] - q['P'][w][:, 0]), axis=1); s = float((q['sky'][w] * a).sum() / a.sum()) if p['name'] != 'screw' else 1.0
            tris.append(q['uv'][w]); dens.append(p['dens'] * (0.3 + 0.7 * min(1.0, s / 0.30))); back.append((q['i'], c))
    print('charts', len(tris), 'hidden triangles gone', drop, 'of', n0)
    dens = np.array(dens); ar = np.array([0.5 * np.abs((t[:, 1, 0] - t[:, 0, 0]) * (t[:, 2, 1] - t[:, 0, 1]) - (t[:, 2, 0] - t[:, 0, 0]) * (t[:, 1, 1] - t[:, 0, 1])).sum() for t in tris])
    s = math.sqrt(SIZE * SIZE * 0.80 / (ar * dens ** 2).sum())
    while True:
        r = pack(tris, dens * s, SIZE)
        print('  %.0f pixels a metre: %s' % (s, 'does not fit' if r is None else 'fits, %.0f%% covered' % (r[1] * 100)), flush=True)
        if r is not None: break
        s *= 0.965
    for q in L: q['px'] = np.zeros_like(q['uv'])
    for (i, c), z in zip(back, r[0]): q = L[i]; q['px'][(q['cid'] == c) & q['keep']] = z
    d = dict(names=np.array([p['name'] for p in ps]), mat=np.array([p['mat'] for p in ps]), lod=np.array([p['lod'] for p in ps]), dens=np.array([p['dens'] for p in ps]) * s)
    for q in L:
        k = q['keep']; i = q['i']; d['P%d' % i] = q['P'][k]; d['N%d' % i] = q['N'][k]; d['U%d' % i] = q['px'][k]; d['W%d' % i] = q['uv'][k]; d['C%d' % i] = q['cid'][k]
        d['M%d' % i] = np.array([np.array(m) for m, b in ps[i]['places']]); d['B%d' % i] = np.array([b for m, b in ps[i]['places']])
    np.savez_compressed(os.path.join(out, 'atlas.npz'), **d); print('pieces', len(ps), 'triangles', sum(len(d['P%d' % q['i']]) * len(d['B%d' % q['i']]) for q in L))
if __name__ == '__main__': os.makedirs(sys.argv[1], exist_ok=True); main(sys.argv[1])
