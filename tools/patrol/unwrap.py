"""지은 부품을 가볍게 줄이고 한 장의 그림(2048 × 2048)에 펼쳐 앉혀요: python unwrap.py <작업 폴더> → atlas.npz
같은 뼈에 붙은 것끼리 서로 가려 어디서도 안 보이는 면은 버려요. 왼쪽 반만 있어요(오른쪽은 게임이 뒤집어 그려요)."""
import sys, os, time, math, hashlib, heapq, numpy as np, numba as nb
from multiprocessing import get_context
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from parts import *
import model
from kit import fewer
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
SIZE = 2048
def scene_of(tri): sc = rtcs.EmbreeScene(); TriangleMesh(sc, tri.astype(np.float32)); return sc
def dirs(n):
    i = np.arange(n) + 0.5; g = np.pi * (1 + 5 ** 0.5); z = np.sqrt(1 - i / n); r = np.sqrt(i / n); return np.stack([r * np.cos(g * i), r * np.sin(g * i), z], 1).astype(np.float32)   # (more of them straight out: the light's own share)
def basis(n): a = np.where(np.abs(n[:, :1]) < 0.9, np.array([[1.0, 0, 0]]), np.array([[0, 1.0, 0]])); x = np.cross(a, n); x /= np.linalg.norm(x, axis=1)[:, None] + 1e-12; return x, np.cross(n, x)
def seen(tri, sc, rays=40, reach=400.0):
    """the share of its sky each triangle can see, from its middle and near its corners, and the most any of those places sees"""
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; c = tri.mean(1, keepdims=True); pts = np.concatenate([c, tri * 0.8 + c * 0.2], 1); D = dirs(rays); x, y = basis(n); k = np.zeros(len(tri)); best = np.zeros(len(tri))
    for j in range(4):
        o = pts[:, j] + n * 0.05; d = (x[:, None] * D[None, :, :1] + y[:, None] * D[None, :, 1:2] + n[:, None] * D[None, :, 2:]).reshape(-1, 3).astype(np.float32); h = sc.run(np.repeat(o, rays, 0).astype(np.float32), d, np.full(len(d), reach, np.float32), query='OCCLUDED').reshape(-1, rays); q = (h < 0).mean(1); best = np.maximum(best, q); k += q
    return k / 4, best
def group(q):   # which bone it hangs on (a part that lies between two is on its own)
    b = q['bone']; return str(b) if isinstance(b, int) else q['name']
def trim(V, N, T, s, b, lim=0.085, most=4.0):
    """what is seen so little that nobody misses it goes, along a calm line"""
    n = len(V); A = V[T]; ar = np.linalg.norm(np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]), axis=1) + 1e-6; q = (0.5 * s + 0.5 * b).astype(np.float64)
    for _ in range(6):   # (what each triangle sees, evened out with its neighbours')
        w = np.zeros(n); v = np.zeros(n)
        for j in range(3): np.add.at(w, T[:, j], ar); np.add.at(v, T[:, j], ar * q)
        v /= w + 1e-12; q = 0.5 * q + 0.5 * v[T].mean(1)
    k = q > lim; T, s = T[k], s[k]
    if not len(T): return V[:0], N[:0], T, s
    u, i = np.unique(T, return_inverse=True); V, N, T = V[u].astype(np.float64), N[u], i.reshape(-1, 3).astype(np.uint32); E = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]).astype(np.int64); a = np.sort(E, 1); h = a[:, 0] * len(V) + a[:, 1]; _, at, c = np.unique(h, return_index=True, return_counts=True); B = a[at[c == 1]]
    if len(B):   # the rims of what was taken away are evened: they lie where nobody looks, unless they lie on the middle plane
        d = np.zeros(len(V)); np.add.at(d, B.ravel(), 1); mv = (d == 2) & (np.abs(V[:, 0]) > 0.02); V0 = V.copy()
        for _ in range(24):
            t = np.zeros_like(V); np.add.at(t, B[:, 0], V[B[:, 1]]); np.add.at(t, B[:, 1], V[B[:, 0]]); V[mv] = 0.4 * V[mv] + 0.3 * t[mv]; o = V - V0; l = np.linalg.norm(o, axis=1); f = l > most; V[f] = V0[f] + o[f] / l[f, None] * most
    return V.astype(np.float32), N, T, s
def weld(V, N, T, eps=2e-3):
    """points that lie on one another made one, and the triangles that were nothing (where a flat side ran just through the grid's knots) taken out"""
    k = np.round(V / eps).astype(np.int64); _, first, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); T = inv.reshape(-1)[T].astype(np.int64); T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 2] != T[:, 0])]; s = np.sort(T, 1); _, one, c = np.unique(s, axis=0, return_index=True, return_counts=True); T = T[one[c == 1]]; u, i = np.unique(T, return_inverse=True); return V[first][u], N[first][u], i.reshape(-1, 3).astype(np.uint32)
def light(job):
    f, err, wn = job; d = np.load(f); return (f,) + tuple(fewer(*weld(d['V'], d['N'], d['T']), err, wn)[:3])
def _seen(job): tri, all_ = job; return seen(tri, scene_of(all_))
def visible(work):
    """each part without what its own bone's parts hide from every side: V, N, T and how much of the sky each triangle sees (kept in <work>/seen until a part of that bone changes)"""
    Q = model.load(); os.makedirs(os.path.join(work, 'seen'), exist_ok=True); fn = [q['name'].replace(' ', '_') + '.npz' for q in Q]; G = {}
    for i, q in enumerate(Q): G.setdefault(group(q), []).append(i)
    key = {g: hashlib.md5('v5 '.join([''] + sorted(str(np.load(os.path.join(work, 'raw', fn[i]))['key']) for i in m)).encode()).hexdigest() for g, m in G.items()}; out = {}; todo = []
    for g, m in G.items():
        for i in m:
            f = os.path.join(work, 'seen', fn[i])
            if os.path.exists(f):
                d = np.load(f)
                if str(d['key']) == key[g]: out[i] = (d['V'], d['N'], d['T'], d['s']); continue
            todo.append(i)
    if todo:
        need = sorted({i for t in todo for i in G[group(Q[t])]}); L = {}
        with get_context('fork').Pool(4) as pool:
            for f, V, N, T in pool.imap_unordered(light, [(os.path.join(work, 'raw', fn[i]), 0.10, 0.03) for i in need], chunksize=1): L[fn.index(os.path.basename(f))] = (V, N, T)
            full = {}   # (a middle piece hides itself from both sides)
            for g in {group(Q[t]) for t in todo}: full[g] = np.concatenate([L[i][0][L[i][2]] for i in G[g]] + [(L[i][0][L[i][2]] * np.array([-1, 1, 1], np.float32))[:, ::-1] for i in G[g] if Q[i]['centre']])
            for i, (s, b) in zip(todo, pool.map(_seen, [(L[i][0][L[i][2]], full[group(Q[i])]) for i in todo], chunksize=1)):
                out[i] = trim(*L[i], s.astype(np.float32), b, 0.012 if Q[i]['name'] == 'eye' else 0.085); np.savez(os.path.join(work, 'seen', fn[i]), V=out[i][0], N=out[i][1], T=out[i][2], s=out[i][3], key=key[group(Q[i])])
    return Q, out
def _few(job): i, V, N, T, err = job; return (i,) + tuple(fewer(V, N, T, err, WN)[:3]) if len(T) else (i, V, N, T)
WN = 0.02
ROUGH = {'sole': 1.5, 'toe pad': 1.5, 'loin plates': 2.4, 'toe joint': 2.4, 'throat': 2.4, 'neck braid': 1.8, 'waist hose': 2.2, 'neck hose': 2.4, 'spine cord': 2.4, 'face': 0.62, 'jaw plate': 0.7, 'finger': 0.8, 'thumb': 0.8, 'hand back': 0.8, 'eye': 1.0, 'knuckle': 0.9, 'belly core': 3.0, 'neck core': 3.0, 'chest core': 3.0}
def fine(q): return next((v for k, v in ROUGH.items() if q['name'].startswith(k)), 1.0 if q['mat'] in (WHITE, STEEL) else 1.5 if q['mat'] in (METAL, GLOW, BRIGHT) else 2.8)   # how much coarser than the shells each may be
@nb.njit(cache=True)
def _grow(n, ar, adj, lim):
    """triangles gathered into pieces that face one way: each piece takes the neighbour nearest to its own facing first"""
    m = len(ar); ch = np.full(m, -1, np.int64); k = 0
    for s in np.argsort(-ar):
        if ch[s] >= 0: continue
        c = n[s] * ar[s]; heap = [(0.0, int(s))]
        while len(heap):
            _, t = heapq.heappop(heap)
            if ch[t] >= 0: continue
            l = math.sqrt(c[0] ** 2 + c[1] ** 2 + c[2] ** 2) + 1e-12
            if (n[t, 0] * c[0] + n[t, 1] * c[1] + n[t, 2] * c[2]) / l < lim: continue
            ch[t] = k; c = c + n[t] * ar[t] if t != s else c; l = math.sqrt(c[0] ** 2 + c[1] ** 2 + c[2] ** 2) + 1e-12
            for e in range(3):
                g = adj[t, e]
                if g >= 0 and ch[g] < 0:
                    d = (n[g, 0] * c[0] + n[g, 1] * c[1] + n[g, 2] * c[2]) / l
                    if d >= lim: heapq.heappush(heap, (1.0 - d, int(g)))
        k += 1
    return ch, k
def gather(V, N, T, wide=52.0, most=60.0):
    """which piece each triangle lies in"""
    w, inv = np.unique(np.round(V, 3), axis=0, return_inverse=True); I = inv.ravel()[T].astype(np.int64); m = len(T); E = np.concatenate([I[:, [0, 1]], I[:, [1, 2]], I[:, [2, 0]]]); a = np.sort(E, 1); h = a[:, 0] * len(w) + a[:, 1]; o = np.argsort(h, kind='stable'); hs = h[o]; adj = np.full((m, 3), -1, np.int64); same = np.nonzero(hs[1:] == hs[:-1])[0]
    for x, y in ((o[same], o[same + 1]), (o[same + 1], o[same])): adj[x % m, x // m] = y % m
    A = V[T].astype(np.float64); fn = np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]); ar = np.linalg.norm(fn, axis=1) / 2 + 1e-9; n = N[T].sum(1).astype(np.float64) + fn / (2 * ar[:, None]) * 0.75; n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; ch, k = _grow(n, ar, adj, math.cos(math.radians(wide)))
    lens = np.linalg.norm(A - A[:, [1, 2, 0]], axis=2)
    for it in range(60):   # neighbours that still face one way together become one; crumbs join whom they touch most
        c = np.zeros((k, 3)); np.add.at(c, ch, n * ar[:, None]); area = np.bincount(ch, ar, k); t, e = np.nonzero((adj >= 0) & (ch[np.maximum(adj, 0)] != ch[:, None])); P = {}
        for a_, b_, l in zip(ch[t], ch[adj[t, e]], lens[t, e]):
            if a_ < b_: P[(a_, b_)] = P.get((a_, b_), 0) + l
        done = np.zeros(k, bool); to = np.arange(k); did = 0; mem = np.argsort(ch, kind='stable'); st = np.searchsorted(ch[mem], np.arange(k + 1))
        for (a_, b_), l in sorted(P.items(), key=lambda q: -q[1]):
            if done[a_] or done[b_]: continue
            q = np.concatenate([mem[st[a_]:st[a_ + 1]], mem[st[b_]:st[b_ + 1]]]); f = c[a_] + c[b_]; f /= np.linalg.norm(f) + 1e-12; d = n[q] @ f; small = min(area[a_], area[b_]); crumb = small < 14 or small < 0.02 * max(area[a_], area[b_])
            if ar[q][d < math.cos(math.radians(most))].sum() < (0.004 * ar[q].sum() if not crumb else 0.5 * small) and (not crumb or d.min() > -0.2): done[a_] = done[b_] = True; to[b_] = a_; did += 1
        if not did: break
        u, ch = np.unique(to[ch], return_inverse=True); k = len(u)
    return ch, k, n, ar
def flat(V, N, T):
    """the pieces laid flat, each as it is seen along its own facing: corners (which vertex each is) and their places in px"""
    ch, k, n, ar = gather(V, N, T); key = T.astype(np.int64) * k + ch[:, None]; u, inv = np.unique(key, return_inverse=True); vm = u // k; cc = u % k; T2 = inv.reshape(-1, 3); c = np.zeros((k, 3)); np.add.at(c, ch, n * ar[:, None]); c /= np.linalg.norm(c, axis=1)[:, None] + 1e-12; x, y = basis(c); P = V[vm].astype(np.float64); uv = np.stack([(P * x[cc]).sum(1), (P * y[cc]).sum(1)], 1); lo = np.full((k, 2), 1e9); hi = np.full((k, 2), -1e9); np.minimum.at(lo, cc, uv); np.maximum.at(hi, cc, uv); e = hi - lo + 2.0; at = np.zeros((k, 2)); X = Y = H = 0.0
    for c_ in range(k):   # (set apart from each other, so that the packer tells them apart)
        if X > 1500: X = 0.0; Y += H; H = 0.0
        at[c_] = (X, Y); X += e[c_, 0]; H = max(H, e[c_, 1])
    uv = uv - lo[cc] + at[cc]
    return vm, T2.astype(np.uint32), uv, k, cc
def raw(work, name): d = np.load(os.path.join(work, 'raw', name.replace(' ', '_') + '.npz')); return d['V'], d['N'], d['T']
def bend(V, N, T):
    """how sharply the skin turns at each of its points (1 / px; an edge over 0, a crease under)"""
    n = len(V); a = np.concatenate([T[:, 0], T[:, 1], T[:, 2]]); b = np.concatenate([T[:, 1], T[:, 2], T[:, 0]]); d = V[b] - V[a]; l = (d * d).sum(1) + 1e-6; k = ((N[b] - N[a]) * d).sum(1) / l; w = np.bincount(a, minlength=n) + np.bincount(b, minlength=n) + 1e-9; v = (np.bincount(a, k, n) + np.bincount(b, k, n)) / w * 2
    for _ in range(2): v = 0.5 * v + 0.5 * (np.bincount(a, v[b], n) + np.bincount(b, v[a], n)) / w
    return v.astype(np.float32)
def truth(sc, RN, RT, P, N, reach, more=None):
    """the finely built skin's own facing at places on the light one: the nearest skin, looking out and in along the light one's facing"""
    best = np.full(len(P), 1e9, np.float32); out = N.astype(np.float32).copy(); ex = np.zeros((len(P), 2), np.float32)   # (ex: `more` there, and how far out of the light skin it lies)
    for s in (-1.0, 1.0):
        h = sc.run((P + N * 0.03 * s).astype(np.float32), (-N * s).astype(np.float32), np.full(len(P), reach, np.float32), query='INTERSECT', output=1); t = h['primID']; ok = (t >= 0) & (h['tfar'] < best); i = np.nonzero(ok)[0]
        if not len(i): continue
        c = RT[t[i]]; u, v = h['u'][i, None], h['v'][i, None]; n = RN[c[:, 0]] * (1 - u - v) + RN[c[:, 1]] * u + RN[c[:, 2]] * v; n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9; g = (n * N[i]).sum(1) > 0.15; i = i[g]; out[i] = n[g]; best[i] = h['tfar'][i]; ex[i, 1] = s * (0.03 - h['tfar'][i])
        if more is not None: ex[i, 0] = (more[c[:, 0]] * (1 - u[:, 0] - v[:, 0]) + more[c[:, 1]] * u[:, 0] + more[c[:, 2]] * v[:, 0])[g]
    return out, best < 1e8, ex
def _finish(job):
    """each corner's facing (the true skin's round it, the wide faces counting most) and where the picture's right points there"""
    work, name, V, N, T, U, err = job; RV, RN, RT = raw(work, name); sc = scene_of(RV[RT]); A = V[T].astype(np.float64); fn = np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]); ar = np.linalg.norm(fn, axis=1); fn = fn / (ar[:, None] + 1e-12); acc = np.zeros((len(V), 3))
    for j in range(3):
        a, b, c = A[:, j], A[:, (j + 1) % 3], A[:, (j + 2) % 3]; e1 = b - a; e2 = c - a; ang = np.arccos(np.clip((e1 * e2).sum(1) / (np.linalg.norm(e1, axis=1) * np.linalg.norm(e2, axis=1) + 1e-12), -1, 1)); n, ok, _ = truth(sc, RN, RT, (a * 0.70 + b * 0.15 + c * 0.15).astype(np.float32), fn.astype(np.float32), 2.0 * err + 1.5); np.add.at(acc, T[:, j], n * (ar * ang)[:, None])
    l = np.linalg.norm(acc, axis=1); N2 = np.where(l[:, None] > 1e-9, acc / (l[:, None] + 1e-12), N); u = U[T].astype(np.float64); e1, e2 = A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]; u1, u2 = u[:, 1] - u[:, 0], u[:, 2] - u[:, 0]; det = u1[:, 0] * u2[:, 1] - u2[:, 0] * u1[:, 1]; det = np.where(np.abs(det) < 1e-14, 1e-14, det)[:, None]; tu = (e1 * u2[:, 1:2] - e2 * u1[:, 1:2]) / det; tv = (e2 * u1[:, 0:1] - e1 * u2[:, 0:1]) / det; tu /= np.linalg.norm(tu, axis=1)[:, None] + 1e-20; tv /= np.linalg.norm(tv, axis=1)[:, None] + 1e-20; tt = np.zeros((len(V), 3)); bt = np.zeros((len(V), 3))
    for q in range(3): np.add.at(tt, T[:, q], tu * ar[:, None]); np.add.at(bt, T[:, q], tv * ar[:, None])
    tt -= N2 * (tt * N2).sum(1)[:, None]; l = np.linalg.norm(tt, axis=1)[:, None]; bad = l[:, 0] < 1e-9
    if bad.any(): tt[bad] = basis(N2[bad])[0]; l = np.linalg.norm(tt, axis=1)[:, None]
    tt /= l; sg = np.where((np.cross(N2, tt) * bt).sum(1) < 0, -1.0, 1.0); return N2.astype(np.float32), np.concatenate([tt, sg[:, None]], 1).astype(np.float32)
def _flat(job): i, V, N, T = job; return (i,) + flat(V, N, T)
@nb.njit(cache=True)
def place(occ, m, y0):
    """the first free place for a mask, row by row from y0"""
    H, W = occ.shape; hh, ww = m.shape; ys, xs = np.nonzero(m); n = len(ys); mid = n // 2; last = 0
    for y in range(y0, H - hh + 1):
        for x in range(W - ww + 1):
            if occ[y + ys[last], x + xs[last]] or occ[y + ys[mid], x + xs[mid]]: continue
            ok = True
            for i in range(n):
                if occ[y + ys[i], x + xs[i]]: ok = False; last = i; break   # (what was in the way here is asked first next time)
            if ok: return y, x
    return -1, -1
@nb.njit(cache=True)
def cover(tri, m, cell, pad):
    """the cells a piece's triangles touch, with room round them"""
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
def snug(q):   # turned to lie in the smallest box, its longer side along the picture
    from scipy.spatial import ConvexHull
    p = q.reshape(-1, 2); p = p - p.mean(0)
    try: h = p[ConvexHull(p).vertices]
    except Exception: h = p
    best = None
    for d in range(0, 90, 3):
        r = math.radians(d); R = np.array([[math.cos(r), -math.sin(r)], [math.sin(r), math.cos(r)]]); e = np.ptp(h @ R.T, axis=0); a = e[0] * e[1]
        if best is None or a < best[0] * 0.999: best = (a, R if e[0] >= e[1] else np.array([[0, -1.0], [1, 0]]) @ R)
    z = p @ best[1].T; return (z - z.min(0)).reshape(q.shape)
def pack(tris, size, cell=2, pad=0.55):
    """each piece's triangles (in dots) laid on the picture: their places, or None if they do not fit"""
    G = size // cell; occ = np.zeros((G, G), np.bool_); out = [None] * len(tris); it = sorted(((-float(t.reshape(-1, 2).max(0)[1]), -float(t.reshape(-1, 2).max(0)[0]), i) for i, t in enumerate(tris))); at = {}; off = (1.0 + pad) * cell
    for _, _, i in it:
        best = None; q = tris[i]; e = q.reshape(-1, 2).max(0)
        for rot in ((0, 1) if e[0] < G * cell * 0.5 else (0,)):
            z = q if rot == 0 else np.stack([q[..., 1], e[0] - q[..., 0]], -1); f = e if rot == 0 else e[::-1]; w = int(math.ceil((f[0] + 2 * off) / cell)); h = int(math.ceil((f[1] + 2 * off) / cell))
            if w > G or h > G: continue
            m = np.zeros((h, w), np.bool_); cover((z + off).astype(np.float64), m, float(cell), pad); key = (h // 2, w // 2); y, x = place(occ, m, at.get(key, 0))
            if y >= 0 and (best is None or y + h < best[0]): best = (y + h, y, x, m, z + off, key)
        if best is None: return None, occ.mean()
        _, y, x, m, z, key = best; occ[y:y + m.shape[0], x:x + m.shape[1]] |= m; out[i] = z + np.array([x, y]) * cell; at[key] = max(at.get(key, 0), y - 1)
    return out, occ.mean()
def main(work, err=0.60):
    t0 = time.time(); Q, S = visible(work); print('what can be seen: %d triangles, %.0f s' % (sum(len(S[i][2]) for i in S), time.time() - t0)); out = []; tot = 0
    with get_context('fork').Pool(4) as pool:
        L = {r[0]: r[1:] for r in pool.imap_unordered(_few, [(i, *S[i][:3], err * fine(q)) for i, q in enumerate(Q)], chunksize=1)}; print('lighter: %d triangles, %.0f s' % (sum(len(L[i][2]) for i in L), time.time() - t0)); C = {r[0]: r[1:] for r in pool.imap_unordered(_flat, [(i, *L[i]) for i in L if len(L[i][2])], chunksize=1)}
    for i, q in enumerate(Q):
        if i not in C: print('nothing of', q['name'], 'can be seen'); continue
        A = S[i][0][S[i][2]]; ar = np.linalg.norm(np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]), axis=1) / 2; s = float((S[i][3] * ar).sum() / ar.sum()); vm, T, uv, k, cc = C[i]; d = q['dens'] * (0.5 + 0.5 * min(1, s * 1.35)) * (1.0 if q['mat'] in (WHITE, GLOW) else 0.86); out.append((q, L[i][0][vm], L[i][1][vm], T, uv, d, float(ar.sum()), k, cc)); tot += len(T)
    n = len(out); print('%d triangles in %d parts, %d pieces, %.0f s' % (tot, n, sum(o[7] for o in out), time.time() - t0)); R = []; at = []
    for i, o in enumerate(out):   # every piece on its own, turned to lie snugly
        c = o[8][o[3][:, 0]]; m = np.argsort(c, kind='stable'); b = np.searchsorted(c[m], np.arange(o[7] + 1))
        for j in range(o[7]): t = m[b[j]:b[j + 1]]; R.append(snug((o[4][o[3][t]] * o[5]).astype(np.float64))); at.append((i, t))
    area = sum(o[5] ** 2 * o[6] for o in out); tpu = math.sqrt(SIZE * SIZE * float(os.environ.get('FILL', 0.76)) / area); print('  laid out, %.0f s' % (time.time() - t0), flush=True)
    while True:
        U, used = pack([r * tpu for r in R], SIZE); print('  %.3f dots a px: %s, used %.2f, %.0f s' % (tpu, 'fits' if U else 'too big', used, time.time() - t0), flush=True)
        if U: break
        tpu *= 0.98
    W = {}; uv = [np.zeros((len(o[1]), 2), np.float32) for o in out]
    for (i, t), z in zip(at, U): uv[i][out[i][3][t]] = z / SIZE
    for i, o in enumerate(out): W['V%d' % i] = o[1].astype(np.float32); W['T%d' % i] = o[3].astype(np.int32); W['U%d' % i] = uv[i]
    with get_context('fork').Pool(4) as pool:
        for i, (n2, g) in enumerate(pool.imap(_finish, [(work, o[0]['name'], W['V%d' % i], o[2], W['T%d' % i], uv[i], err * fine(o[0])) for i, o in enumerate(out)], chunksize=2)): W['N%d' % i] = n2; W['G%d' % i] = g
    np.savez(os.path.join(work, 'atlas.npz'), off=np.array([err * fine(o[0]) for o in out]), names=np.array([o[0]['name'] for o in out]), dens=np.array([o[5] for o in out]), tpu=tpu, **W); print('done in %.0f s: %d triangles, %d corners' % (time.time() - t0, tot, sum(len(W['V%d' % i]) for i in range(n))))
if __name__ == '__main__': main(sys.argv[1])
