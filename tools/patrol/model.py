"""부품마다 메시를 뽑아 작업 폴더에 둬요(바뀐 파일의 부품만 다시). 쓰는 법: python model.py <작업 폴더> [이름의 일부 …]"""
import sys, os, time, hashlib, importlib
os.environ.setdefault('NUMBA_NUM_THREADS', '1'); os.environ.setdefault('OMP_NUM_THREADS', '1'); os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from concurrent.futures import ProcessPoolExecutor
MODULES = ['trunk', 'legs', 'arms', 'head']
_all = []
def load():
    """every part, with the name of the file it comes from"""
    import parts
    if _all: return _all
    out = _all
    for m in MODULES:
        if not os.path.exists(os.path.join(HERE, m + '.py')): continue
        n = len(parts.PARTS); importlib.import_module(m); out += [dict(p, src=m) for p in parts.PARTS[n:]]
    return out
def print_of(o, seen, h):
    """what a shape is made of: its own code, and everything of ours that code reaches (so that a change builds again only what it touches)"""
    import types, numpy as np
    if id(o) in seen: return
    if isinstance(o, types.FunctionType):
        seen.add(id(o)); ours = os.path.dirname(os.path.abspath(o.__code__.co_filename)) == HERE; h.update(o.__name__.encode())
        if not ours: return
        def walk(c):
            h.update(c.co_code); [walk(k) if isinstance(k, types.CodeType) else h.update(repr(k).encode()) for k in c.co_consts]
            for n in c.co_names:
                h.update(n.encode())
                if n in o.__globals__: print_of(o.__globals__[n], seen, h)
        walk(o.__code__); [print_of(k, seen, h) for k in (o.__defaults__ or ())]; [print_of(c.cell_contents, seen, h) for c in (o.__closure__ or ())]
    elif isinstance(o, np.ndarray): h.update(o.tobytes())
    elif isinstance(o, (list, tuple)): [print_of(k, seen, h) for k in o]
    elif type(o).__name__ == 'Curve': h.update(o.v.tobytes()); h.update(o.t.tobytes())
    elif isinstance(o, (int, float, str, bool, type(None), np.generic)): h.update(repr(o).encode())
    else: h.update(getattr(o, '__name__', type(o).__name__).encode())
def key(p):
    h = hashlib.md5(); print_of(p['f'], set(), h); h.update(repr((p['name'], p['centre'], p['h'], p['lo'].tolist(), p['hi'].tolist())).encode()); return h.hexdigest()[:16]
def path(work, p): return os.path.join(work, 'raw', p['name'].replace(' ', '_') + '.npz')
def one(a):
    work, name = a; import numpy as np, kit
    p = next(q for q in load() if q['name'] == name); t = time.time(); lo, hi = p['lo'].copy(), p['hi'].copy()
    f = p['f']
    if p['centre']:   # (built a little over the middle, then cut there: its points on the middle lie exactly on it)
        lo[0] = 0.0; V, N, T = kit.skin(f, lo - [4 * p['h'], 0, 0], hi, p['h']); V, N, T = half(V, N, T)
    else: V, N, T = kit.skin(f, lo, hi, p['h'])
    edge = [(V[:, i].min() - lo[i] < p['h'] * 1.1 and not (p['centre'] and i == 0), hi[i] - V[:, i].max() < p['h'] * 1.1) for i in range(3)] if len(V) else ['EMPTY']
    np.savez(path(work, p), V=V, N=N, T=T, key=key(p)); return name, len(T), time.time() - t, [('xyz'[i] + '-+'[j]) for i in range(3) for j in range(2) if len(V) and edge[i][j]] if len(V) else ['EMPTY']
def half(V, N, T):
    """cut at x = 0: keep what lies over it"""
    import numpy as np
    x = V[:, 0]; V = V.copy(); near = np.abs(x) < 1e-4; V[near, 0] = 0; x = V[:, 0]; pos = x > 0; keep = (x[T] >= 0).all(1); drop = (x[T] <= 0).all(1); mid = ~keep & ~drop; Vs, Ns, Ts = [V], [N], [T[keep]]; n = len(V); memo = {}; new_v, new_n, new_t = [], [], []
    def on(a, b):
        nonlocal n
        k = (min(a, b), max(a, b))
        if k not in memo: a, b = k; t = x[a] / (x[a] - x[b]); q = V[a] + (V[b] - V[a]) * t; q[0] = 0; m = N[a] + (N[b] - N[a]) * t; new_v.append(q); new_n.append(m / (np.linalg.norm(m) + 1e-9)); memo[k] = n; n += 1
        return memo[k]
    for t in T[mid]:
        poly = []
        for i in range(3):
            a, b = int(t[i]), int(t[(i + 1) % 3])
            if x[a] >= 0: poly.append(a)
            if (x[a] > 0) != (x[b] > 0) and x[a] != 0 and x[b] != 0: poly.append(on(a, b))
        for i in range(1, len(poly) - 1): new_t.append((poly[0], poly[i], poly[i + 1]))
    if new_t: Vs.append(np.array(new_v, np.float32).reshape(-1, 3)); Ns.append(np.array(new_n, np.float32).reshape(-1, 3)); Ts.append(np.array(new_t, np.uint32))
    V, N, T = np.concatenate(Vs), np.concatenate(Ns), np.concatenate(Ts); u, i = np.unique(T, return_inverse=True); return V[u], N[u], i.reshape(-1, 3).astype(np.uint32)
def fresh(work, p):
    import numpy as np
    f = path(work, p)
    if not os.path.exists(f): return False
    try: return str(np.load(f)['key']) == key(p)
    except Exception: return False
if __name__ == '__main__':
    work = sys.argv[1]; only = sys.argv[2:]; os.makedirs(os.path.join(work, 'raw'), exist_ok=True); P = load(); todo = [p for p in P if (not only or any(o in p['name'] for o in only)) and (only or not fresh(work, p))]
    todo.sort(key=lambda p: -float(((p['hi'] - p['lo']) / p['h']).prod())); t = time.time(); print(len(P), 'parts,', len(todo), 'to build', flush=True)
    with ProcessPoolExecutor(4) as ex:
        for name, n, s, e in ex.map(one, [(work, p['name']) for p in todo]):
            if s > 5 or e: print('%-22s %7d tris %5.1f s %s' % (name, n, s, ('touches its box: ' + ' '.join(e)) if e else ''), flush=True)
    import numpy as np
    print('done in %.0f s, %d triangles in all' % (time.time() - t, sum(len(np.load(path(work, p))['T']) for p in P if os.path.exists(path(work, p)))))
