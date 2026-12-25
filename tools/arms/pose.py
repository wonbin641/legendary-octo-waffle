"""손의 뼈를 돌려 자세를 만든다: 뼈마다 굽힘·벌림·비틂, 점은 뼈의 몫대로 따라가고(LBS) 주름진 곳은 매끄럽게(delta mush)"""
import numpy as np, pickle, scipy.sparse as sp
D = pickle.load(open('w/base.pkl', 'rb')); B, J = D['B'], D['J']; IX = {b: i for i, b in enumerate(B)}
S = lambda n: n + '.R'
PAR = {}
for f in range(1, 6):
    for k in (2, 3): PAR[S('finger%d-%d' % (f, k))] = S('finger%d-%d' % (f, k - 1))
for f in range(2, 6): PAR[S('finger%d-1' % f)] = S('metacarpal%d' % (f - 1)); PAR[S('metacarpal%d' % (f - 1))] = S('wrist')
PAR[S('finger1-1')] = S('wrist'); PAR[S('wrist')] = S('lowerarm02'); PAR[S('lowerarm02')] = S('lowerarm01'); PAR[S('lowerarm01')] = None
ORDER = [S('lowerarm01'), S('lowerarm02'), S('wrist')] + [S('metacarpal%d' % k) for k in range(1, 5)] + [S('finger%d-%d' % (f, k)) for f in range(1, 6) for k in (1, 2, 3)]
nz = lambda v: v / max(np.linalg.norm(v), 1e-12)
AX = {}                         # 뼈마다 (굽히는 축, 벌리는 축, 길이 방향)
for f in range(1, 6):
    p = [J[S('finger%d-%d' % (f, k))][0] for k in (1, 2, 3)] + [J[S('finger%d-3' % f)][1]]; d = [nz(p[i + 1] - p[i]) for i in range(3)]
    n = nz(np.cross(d[0], d[1]) + np.cross(d[1], d[2])) if f > 1 else nz(np.cross(d[1], d[2]) * .5 + np.cross(d[0], d[1]))
    if f > 1 and n[0] > 0: n = -n
    for k in range(3): a = nz(n - d[k] * (n @ d[k])); AX[S('finger%d-%d' % (f, k + 1))] = (a, np.cross(d[k], a), d[k])
for b in ORDER:
    if b not in AX: z = nz(J[b][1] - J[b][0]); a = nz(np.array([-1., 0, 0]) - z * -z[0]); AX[b] = (a, np.cross(z, a), z)
def rot(a, t):
    c, s = np.cos(t), np.sin(t); x, y, z = a; C = 1 - c; return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])
def chain(ang):
    """ang: {뼈: (굽힘, 벌림, 비틂) 도} -> 뼈마다 (R, t): 쉬는 자세의 점을 옮기는 것"""
    G = {}
    for b in ORDER:
        a = ang.get(b, (0, 0, 0)); h = J[b][0]; A = AX[b]; r = rot(A[1], np.radians(a[1])) @ rot(A[0], np.radians(a[0])) @ rot(A[2], np.radians(a[2])); t = h - r @ h
        p = PAR[b]
        if p is not None and p in G: R0, t0 = G[p]; r, t = R0 @ r, R0 @ t + t0
        G[b] = (r, t)
    return G
def lbs(X, W, G):
    Y = np.zeros_like(X)
    for b, (r, t) in G.items(): w = W[:, IX[b]:IX[b] + 1]; m = w[:, 0] > 0; Y[m] += w[m] * (X[m] @ r.T + t)
    return Y
def lap(n, F, rounds=1):
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); A = sp.coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (n, n)).tocsr(); A.data[:] = 1; d = np.asarray(A.sum(1)).ravel(); return sp.diags(1 / np.maximum(d, 1)) @ A
def frames(X, F):
    a, b, c = X[F[:, 0]], X[F[:, 1]], X[F[:, 2]]; m = np.cross(b - a, c - a); n = np.zeros_like(X); t = np.zeros_like(X)
    for k in range(3): np.add.at(n, F[:, k], m)
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); first = np.full(len(X), -1); e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); first[e[::-1, 0]] = e[::-1, 1]; ok = first >= 0
    t[ok] = X[first[ok]] - X[ok]; t -= n * (t * n).sum(1, keepdims=True); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-12); return np.stack([t, np.cross(n, t), n], 2)
class Mush:
    """delta mush: 매끄럽게 한 몸 위에 쉬는 자세의 잔 모양을 되돌려 얹는다"""
    def __init__(s, X, F, it=12, k=.6): s.F = F; s.L = lap(len(X), F); s.it = it; s.k = k; m = s.sm(X); s.d = np.einsum('nji,nj->ni', frames(m, F), X - m)
    def sm(s, X):
        for _ in range(s.it): X = X + s.k * (s.L @ X - X)
        return X
    def __call__(s, Y, amt=1.): m = s.sm(Y); Z = m + np.einsum('nij,nj->ni', frames(m, s.F), s.d); return Y + (Z - Y) * (amt if np.isscalar(amt) else amt[:, None])
def fingers(mcp, pip, dip, ab=(0, 0, 0, 0), th=(0, 0, 0), t2=0, t3=0):
    """네 손가락의 굽힘(검지부터), 벌림, 엄지"""
    a = {}
    for i in range(4): a[S('finger%d-1' % (i + 2))] = (mcp[i], ab[i], 0); a[S('finger%d-2' % (i + 2))] = (pip[i], 0, 0); a[S('finger%d-3' % (i + 2))] = (dip[i], 0, 0)
    a[S('finger1-1')] = th; a[S('finger1-2')] = (t2, 0, 0); a[S('finger1-3')] = (t3, 0, 0); return a
