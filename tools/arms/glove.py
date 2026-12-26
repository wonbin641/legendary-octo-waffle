"""장갑의 모양: 손의 틀(MakeHuman의 네모 그물)을 매끄럽게 나누고(Catmull-Clark) 장갑의 두께만큼 부풀린다"""
import numpy as np, scipy.sparse as sp, pickle
from pose import *
import ray
X0, q0, W0 = D['X'].astype(float), D['q'].astype(int), D['w']
def crop(z=-.058):
    """손과 손목까지만(아래팔은 소매 속): 틀의 점 번호와 네모"""
    k = (X0[q0][:, :, 2].mean(1) > z); q = q0[k]; u, inv = np.unique(q, return_inverse=True); return u, inv.reshape(-1, 4)
def cc(q, n):
    """한 번 나누기: 새 점 = S @ 옛 점, 새 네모"""
    m = len(q); a, b = q, np.roll(q, -1, 1); lo, hi = np.minimum(a, b), np.maximum(a, b); key = (lo * n + hi).ravel(); u, inv = np.unique(key, return_inverse=True); E = np.stack([u // n, u % n], 1); ne = len(u); ei = inv.reshape(m, 4)
    Fm = sp.coo_matrix((np.full(4 * m, .25), (np.repeat(np.arange(m), 4), q.ravel())), (m, n)).tocsr(); cnt = np.bincount(inv, minlength=ne); inn = cnt == 2
    EF = sp.coo_matrix((np.ones(4 * m), (inv, np.repeat(np.arange(m), 4))), (ne, m)).tocsr(); Ev = sp.coo_matrix((np.ones(2 * ne), (np.r_[np.arange(ne), np.arange(ne)], np.r_[E[:, 0], E[:, 1]])), (ne, n)).tocsr()
    Em = sp.diags(np.where(inn, .25, .5)) @ Ev + sp.diags(np.where(inn, .25, 0.)) @ EF @ Fm
    val = np.asarray(Ev.sum(0)).ravel(); bd = np.zeros(n, bool); bd[E[~inn].ravel()] = True; VF = sp.coo_matrix((np.ones(4 * m), (q.ravel(), np.repeat(np.arange(m), 4))), (n, m)).tocsr(); fv = np.asarray(VF.sum(1)).ravel()
    A = Ev.T.tocsr() @ Ev; A.setdiag(0); A.eliminate_zeros(); v = np.maximum(val, 1)           # 이웃 점
    R = .5 * (sp.diags(1 / v) @ A) + .5 * sp.identity(n); Vin = sp.diags(1 / v) @ (sp.diags(1 / np.maximum(fv, 1)) @ VF @ Fm + 2 * R + sp.diags(v - 3.))
    Eb = sp.diags((~inn).astype(float)) @ Ev; Ab = (Eb.T @ Eb).tocsr(); Ab.setdiag(0); Ab.eliminate_zeros(); Vbd = .75 * sp.identity(n) + .125 * Ab
    V = sp.diags((~bd).astype(float)) @ Vin + sp.diags(bd.astype(float)) @ Vbd; S = sp.vstack([V, Em, Fm]).tocsr()
    i = np.arange(4); Q = np.stack([q, n + ei, np.repeat((n + ne + np.arange(m))[:, None], 4, 1), n + np.roll(ei, 1, 1)], 2).reshape(-1, 4); return S, Q
def tri(q): return np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
def vn(P, q):
    d = np.cross(P[q[:, 2]] - P[q[:, 0]], P[q[:, 3]] - P[q[:, 1]]); n = np.zeros_like(P)
    for k in range(4): np.add.at(n, q[:, k], d)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
def qlap(q, n):
    a, b = q.ravel(), np.roll(q, -1, 1).ravel(); A = sp.coo_matrix((np.ones(2 * len(a)), (np.r_[a, b], np.r_[b, a])), (n, n)).tocsr(); A.data[:] = 1; return sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A

ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
U, Q0 = crop(); CX, CW = X0[U], W0[U]; S1, Q1 = cc(Q0, len(U)); S2, Q2 = cc(Q1, S1.shape[0]); W1 = S1 @ CW; W2 = S2 @ W1; L1 = qlap(Q1, len(W1)); L2 = qlap(Q2, len(W2))
LEN = {f: [np.linalg.norm(J[S('finger%d-%d' % (f, k))][1] - J[S('finger%d-%d' % (f, k))][0]) for k in (1, 2, 3)] for f in range(1, 6)}
def along(P, f):
    """손가락 f의 길이 방향 자리(m, 첫 마디의 시작이 0)와 등 쪽(-1 손바닥 .. 1 손등), 옆(-1..1), 축에서의 거리"""
    best = np.full(len(P), 1e9); s = np.zeros(len(P)); up = np.zeros(len(P)); sd = np.zeros(len(P)); o = 0.
    for k in (1, 2, 3):
        b = S('finger%d-%d' % (f, k)); h, t = J[b]; a, dn, d = AX[b]; l = LEN[f][k - 1]; v = P - h; x = v @ d; lo = -9 if k == 1 else 0; hi = 9 if k == 3 else l; e = v - np.clip(x, lo, hi)[:, None] * d; r = np.linalg.norm(e, axis=1); m = r < best
        best[m] = r[m]; s[m] = o + np.clip(x, lo, hi)[m]; up[m] = (e @ dn)[m] / np.maximum(r[m], 1e-6); sd[m] = (e @ a)[m] / np.maximum(r[m], 1e-6); o += l
    return s, up, sd, best
def thick(P1, W):
    """장갑의 두께(m): 손가락 1.2, 손바닥 1.5, 손목 2 mm, 소매 쪽 끝은 조금 벌어짐"""
    f = W[:, :15].sum(1); return .0015 - .0003 * f + .0010 * ss(.02, -.03, P1[:, 2]) + .0022 * ss(-.030, -.058, P1[:, 2])
def tips():
    """손톱과 마디 끝의 주름을 펴는 곳(1이면 다 폄)"""
    P = S1 @ CX; m = np.zeros(len(P))
    for f in range(1, 6): s, up, sd, r = along(P, f); a = sum(LEN[f][:2]); w = W1[:, [IX[S('finger%d-%d' % (f, k))] for k in (2, 3)]].sum(1); m = np.maximum(m, ss(a - .012, a + .004, s) * np.clip(w * 1.3, 0, 1) * ss(-.7, -.1, up))
    return m
TIP = tips()
def skin(C, lv=2):
    """틀 C(자세를 잡은 1689점 가운데 손)에서 장갑의 겉면: 나누고, 손톱을 펴고, 부풀리고, 다시 나눔"""
    P = S1 @ C
    for _ in range(26): P = P + (TIP * .55)[:, None] * (L1 @ P - P)
    for _ in range(3): P = P + .35 * (L1 @ P - P) * (1 - ss(-.04, -.058, S1 @ CX[:, 2]))[:, None]
    P = P + vn(P, Q1) * (thick(S1 @ CX, W1) + TIP * .0011)[:, None]; return P if lv == 1 else S2 @ P
def bend(ang, el=None):
    """쉬는 손의 관절을 돌림(도): 틀의 점"""
    return MUSH(lbs(X0, W0, chain(ang)))[U]
MUSH = Mush(X0, D['T'])
MILD = fingers((16, 18, 20, 22), (24, 26, 26, 24), (10, 12, 12, 12), ab=(-2, 0, 2, 4), th=(6, 0, 0), t2=8, t3=10)
def look(parts, fn, W=520, H=620, views=None, at=(0, .012, .065), **kw):
    import cv2; ims = []
    for e, up in views or (((0, -.36, .0), (0, 0, 1)), ((0, .36, .0), (0, 0, 1)), ((-.36, .0, .02), (0, 0, 1)), ((-.22, -.26, -.12), (0, 0, 1))): ims.append(ray.shot(parts, ray.cam(np.array(e) + at, at, up, 40), W, H, key=kw.get('key', (-.5, -.6, .35)), ao=kw.get('ao', 10)))
    cv2.imwrite(fn, np.hstack(ims))
if __name__ == '__main__':
    P = skin(bend(MILD)); print(len(P), len(Q2)); look([(P, tri(Q2), (.34, .35, .38))], 'w/gl1.png')
