"""Lines of the body's net that follow her lids and lips (MakeHuman's own net: the same numbers in every shape), found by going straight on"""
import numpy as np, base as B
F = B.read()[2][B.read()[4]['body']]; NV = B.NV
_nb = {}; _fc = {}
for i, f in enumerate(F):
    for a in range(4): _nb.setdefault(int(f[a]), set()).update((int(f[(a + 1) % 4]), int(f[a - 1]))); _fc.setdefault(int(f[a]), set()).add(i)
def on(a, b):
    """from a over b straight on (where four lines meet), else None"""
    if len(_nb[b]) != 4: return None
    s = [c for c in _nb[b] if c != a and not (_fc[c] & _fc[a] & _fc[b])]; return s[0] if len(s) == 1 else None
def trace(a, b, most=400):
    o = [a, b]
    while len(o) < most:
        c = on(o[-2], o[-1])
        if c is None or c == o[0]: return np.array(o), c == o[0]
        o.append(c)
    return np.array(o), False
def both(a, b):
    r, closed = trace(a, b)
    if closed: return r, True
    l, _ = trace(b, a); return np.concatenate([l[::-1][:-2], r]), False
if __name__ == '__main__':
    from place import *; V = np.load(W + 'head2_a.npz')['V']
    for n, (a, b) in dict(margin_back=(13359, 13352), margin_front=(6838, 6785), lid1=(11483, 11465), lid2=(6839, 6787), up_in=(7228, 7227), up_in2=(7221, 7218), low_in=(7242, 7236), low_edge=(7264, 7265), up_edge=(7268, 7261)).items(): r, c = both(a, b); print(n, len(r), 'closed' if c else 'open', r.tolist()); print('   ', np.round(V[r[::4]] * 1e3, 1).tolist())
