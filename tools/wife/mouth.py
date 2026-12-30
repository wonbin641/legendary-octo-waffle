"""Her teeth and her tongue: MakeHuman's own (teeth_base, tongue01: CC0), laid where her mouth has them, cut once finer"""
import numpy as np, scipy.sparse as sp, cv2, base as B, looks as LO, filmed as FI, colour as C, loops as LP
from place import *
class Proxy:
    def __init__(s, kind, name):
        d = CC0 + kind + '/' + name + '/'; V, T, F, FT, I, K, D = ([] for _ in range(7)); s.scale = [None] * 3; on = False
        for l in open(d + name + '.obj', encoding='utf8'):
            k = l.split()
            if not k: continue
            if k[0] == 'v': V.append([float(a) for a in k[1:4]])
            elif k[0] == 'vt': T.append([float(a) for a in k[1:3]])
            elif k[0] == 'f':
                q = [a.split('/') for a in k[1:]]; i = [int(a[0]) - 1 for a in q]; t = [int(a[1]) - 1 for a in q]
                if len(i) == 3: i.append(i[2]); t.append(t[2])
                F.append(i); FT.append(t)
        for l in open(d + name + '.mhclo', encoding='utf8'):
            k = l.split()
            if not k: continue
            if k[0] in ('x_scale', 'y_scale', 'z_scale'): s.scale['xyz'.index(k[0][0])] = (int(k[1]), int(k[2]), float(k[3]))
            elif k[0] == 'verts': on = True
            elif on:
                if not k[0].lstrip('-').isdigit(): on = False; continue
                if len(k) == 1: I.append([int(k[0])] * 3); K.append([1, 0, 0]); D.append([0, 0, 0])
                else: I.append([int(a) for a in k[:3]]); K.append([float(a) for a in k[3:6]]); D.append([float(a) for a in k[6:9]])
        s.T, s.F, s.FT, s.I, s.D = np.array(T), np.array(F), np.array(FT), np.array(I), np.array(D); s.P = sp.csr_matrix((np.array(K).ravel(), (np.repeat(np.arange(len(I)), 3), s.I.ravel())), (len(I), len(B.read()[0])))
    def on(s, V): _, R_ = LO.pose(); k = np.array([abs((V[a] - V[b])[i]) / q for i, (a, b, q) in enumerate(s.scale)]); return s.P @ V + s.D * k @ R_.T
def parts(F, n):
    p = np.arange(n)
    def root(a):
        while p[a] != a: p[a] = p[p[a]]; a = p[a]
        return a
    for f in F:
        r = root(f[0])
        for a in f[1:]: p[root(a)] = r
    return np.array([root(a) for a in range(n)])
# (as she laughs the lower row goes behind her lower lip: the films show one row of teeth and the dark under it; and of the upper row they show less the wider her mouth stands open)
LONG, CROWN = 1.55, .0062   # (the upper teeth of the net are as small as her mouth is: a grown woman's are longer, and her lip lies on them as she laughs, not above on the gum; how long they were)
def square(x, i, much=.88, high=.0065, broad=(.022, .045)):
    """a tooth drawn longer has its round corners drawn out into points: they are filled again, its lower edge nearly straight, and it is made a little broader, most at that edge, till it touches its neighbours (where only a millimetre or two of her teeth shows, as she speaks, the gaps between their tips made pegs of them)"""
    c = x[i].mean(0); n = c - [0, 0, x[:, 2].max() - .030]; n = np.array([n[0], 0, max(n[2], .002)]); n /= np.linalg.norm(n); t = (x[i] - c) @ np.array([n[2], 0, -n[0]]); t = t / np.ptp(t); y = x[i, 1]; b = np.linspace(t.min(), t.max(), 15); e = np.array([y[np.abs(t - k) < .06].min() if (np.abs(t - k) < .06).any() else np.nan for k in b]); e = np.interp(b, b[np.isfinite(e)], e[np.isfinite(e)]); e = np.convolve(np.r_[e[0], e, e[-1]], [.25, .5, .25], 'valid'); e = np.minimum(np.interp(t, b, e), y) - y.min()
    k = np.clip(1 - (y - y.min() - e) / high, 0, 1); x[i, 1] = y - much * np.minimum(e, .0045) * k * k * (3 - 2 * k); a = np.array([n[2], 0, -n[0]]); x[i] += ((x[i] - c) @ a)[:, None] * a * (broad[0] + broad[1] * k * k * (3 - 2 * k))[:, None]
BOW = [(0, 0), (7, 0), (10.6, -.8), (16, -.2), (17.5, -1.8), (18.9, -2.1), (20.5, -1.7), (22, -1.2)]   # (how much further down each upper tooth ends than the net has it, by how far from the middle it stands, mm: so their edges run in one even bow, as the films show them)
def bowed(x, i):
    c = np.abs(x[i, 0].mean()) * 1e3; d = np.interp(c, *zip(*BOW)) * 1e-3; y = x[i, 1]; k = np.clip(1 - (y - y.min()) / .0075, 0, 1); x[i, 1] = y + d * k * k * (3 - 2 * k)
def make(V=None, edge=-.0022, over=.0018, behind=.0024, back=.0030):
    """-> for teeth and tongue: name, points, quads, colour (linear), shifts {look: (n, 3)}. edge: how far below the lips' meeting the upper row ends;
    over: how much of the lower row it covers; behind: how far the lower row stands behind it; back: how far within the lips"""
    V = np.load(W + 'head4.npz')['V'].astype(float) if V is None else V; sh = LO.shifts(); out = []; ring = LP.both(7264, 7265)[0]; i, j = list(ring).index(520), list(ring).index(523); lip = (V[520] + V[523]) / 2; moved = {}
    for kind, name in (('teeth', 'teeth_base'), ('tongue', 'tongue01')):
        p = Proxy(kind, name); x = p.on(V); S, PL, F, U = B.fine(p.F, p.T[p.FT], len(x), 1); g = parts(p.F, len(x)); u_, cnt = np.unique(g, return_counts=True); big = u_[cnt.argmax()]; lowr = np.zeros(len(x), bool); ty = np.array([x[g == q, 1].mean() for q in u_ if q != big]) if len(u_) > 1 else np.zeros(1); mid = (ty.min() + ty.max()) / 2; lk = np.zeros(len(x))
        for q in u_: lowr[g == q] = x[g == q, 1].mean() < mid if q != big else x[g == q, 1] < mid
        if kind == 'teeth':
            tooth = g != big; lk = np.where(tooth, lowr, np.clip((mid + .003 - x[:, 1]) / .006, 0, 1))
            f = (np.abs(x[:, 0]) < .008) & tooth; fu, fl_ = f & ~lowr & (x[:, 2] > x[f, 2].max() - .010), f & lowr & (x[:, 2] > x[f, 2].max() - .012); dy = lip[1] + edge - x[fu, 1].min(); dz = lip[2] - back - .0055 - x[fu, 2].max(); dy2 = lip[1] + edge + over - x[fl_, 1].max(); dz2 = (x[fu, 2].max() + dz - behind) - x[fl_, 2].max(); print('teeth moved: upper %.1f %.1f, lower %.1f %.1f mm; the lips meet at' % (dy * 1e3, dz * 1e3, dy2 * 1e3, dz2 * 1e3), lip.round(4)); moved = dict(low=(dy2, dz2)); x = x + lk[:, None] * [0, dy2, dz2] + (1 - lk[:, None]) * [0, dy, dz]; y0 = lip[1] + edge; h_ = np.clip(x[:, 1] - y0, 0, CROWN); x[:, 1] += (1 - lk) * h_ * (LONG - 1); x[:, 1] += (g == big) * (1 - lk) * .0016; [square(x, np.flatnonzero(g == q)) for q in u_ if q != big and not lowr[g == q].any()]; [bowed(x, np.flatnonzero(g == q)) for q in u_ if q != big and not lowr[g == q].any()]   # (and none of the gum's points between them)
        else: c = x.mean(0); x = c + (x - c) * [.90, .80, .92] + [0, moved['low'][0] - .0035, moved['low'][1] - .002]
        im = C.lin(cv2.imread(CC0 + ('teeth/teeth_base/teeth.png' if kind == 'teeth' else 'tongue/tongue01/tongue01_diffuse.png'))[..., 2::-1].astype(np.float32) / 255); uv = np.zeros((S.shape[0], 2)); uv[F.ravel()] = U.reshape(-1, 2); c = im[np.clip(((1 - uv[:, 1]) * im.shape[0]).astype(int), 0, im.shape[0] - 1), np.clip((uv[:, 0] * im.shape[1]).astype(int), 0, im.shape[1] - 1)]
        if kind == 'teeth': gum = (PL @ (g != big).astype(float)) < .5; l = c.mean(1) / np.percentile(c[~gum].mean(1), 80); c = np.where(gum[:, None], [.40, .12, .11], (.62 + .40 * np.clip(l, .35, 1.05))[:, None] * [.75, .69, .622])
        X_ = S @ x; lw = (PL @ lk) if kind == 'teeth' else np.ones(len(X_)); out.append(dict(name=kind, X=X_, F=F, col=c, sh={n: (FI.jaw(X_, FI.JAWS[n]) if n in FI.JAWS else np.zeros_like(X_)) * np.clip(lw, 0, 1)[:, None] + (np.array([0, -.0035, -.0015]) * FI.JAWS.get(n, 0) / 6.2 if kind == 'tongue' else 0) + (n == 'grin') * (np.array([0, -.0062, -.0060]) if kind == 'tongue' else np.array([0, -.0019, -.0002]) * (1 - np.clip(lw, 0, 1))[:, None] + np.array([0, -.0052, -.0018]) * np.clip(lw, 0, 1)[:, None]) + (n == 'open') * (0 if kind == 'tongue' else np.array([0, -.0055, -.0030]) * np.clip(lw, 0, 1)[:, None] + np.array([0, .0016, 0]) * (1 - np.clip(lw, 0, 1))[:, None]) for n in sh}, low=(PL @ lowr.astype(float)) > .5, tooth=(PL @ (g != big).astype(float)) > .5))
    return out
if __name__ == '__main__': make()
