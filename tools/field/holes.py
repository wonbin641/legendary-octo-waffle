"""뒤가 비쳐 보이는 면을 찾습니다: 게임은 면의 앞만 그리므로, 뒤집혀 있거나 뒤를 막지 않은 면은 뚫린 것처럼 보입니다.

    python holes.py <일하는 곳> [이것만,...] [몇 줄]

기지를 (빛은 굽지 않고) 지으면서 면마다 어느 줄이 만들었는지 적어 두고, 걸어서 닿는 자리 6,000곳의 눈높이에서 사방으로 광선을
쏩니다. 처음 닿은 면이 뒤를 보이고 있으면 그 면을 만든 줄에 하나를 더해, 많은 줄부터 보여 줍니다(1분쯤).
"""
import collections
import os
import sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'vulcan')]
import numpy as np
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
from scipy import ndimage
import props
import stuff

EYE, BODY, B, C = 1.62, .35, 176.0, .25


def main(work, only=None, lines=25):
    P = props.load(work)
    for k, q in P.items():
        stuff.SIZES[k] = q['box']
    old, who = stuff.Site.tris, []

    def tris(self, v, n, uv, m, soot=None):
        k = len(self.soup)
        old(self, v, n, uv, m, soot)
        if len(self.soup) > k:
            f, L = sys._getframe(1), []
            while f is not None and len(L) < 4:
                nm = os.path.basename(f.f_code.co_filename)
                if nm not in ('stuff.py', 'holes.py', 'contextlib.py'):
                    L.append(f'{nm}:{f.f_lineno}({f.f_code.co_name})')
                f = f.f_back
            who.append(' < '.join(L))
    stuff.Site.tris = tris
    import places
    S, G = places.build(only)
    V, W = [], []
    for i, (v, n, t, m, l, z, s) in enumerate(S.soup):
        if l != 4:                                  # (멀리서 대신 그리는 것은 빼고)
            V.append(v)
            W += [i] * len(v)
    for name, R, o, l, z in S.props:
        q = P[name]['v']
        V.append(q @ R.T + o)
        W += [-1] * len(q)
    g = np.linspace(-B, B, 353)
    X, Z = np.meshgrid(g, g)
    H = np.stack([X, G.height(X, Z), Z], -1)
    a, b, c, d = H[:-1, :-1], H[1:, :-1], H[1:, 1:], H[:-1, 1:]
    land = np.concatenate([np.stack([a, b, c], 2).reshape(-1, 3, 3), np.stack([a, c, d], 2).reshape(-1, 3, 3)])
    T = np.concatenate(V + [land]).astype(np.float32)
    W = np.array(W + [-2] * len(land))
    N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    # 앞뒤로 두 장을 겹친 면은 어디서나 보이므로 뺌
    q = np.round(T * 200).astype(np.int64)
    q = np.sort(q[..., 0] * 73856093 ^ q[..., 1] * 19349663 ^ q[..., 2] * 83492791, 1)
    _, first, inv = np.unique(q, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    same = (N * N[first][inv]).sum(1) > 0
    two = ((np.bincount(inv, same) > 0) & (np.bincount(inv, ~same) > 0))[inv]
    # 걸어서 닿는 자리
    n = int(2 * B / C)
    full, near = np.zeros((n, n), bool), np.zeros((n, n), bool)
    for x0, y0, z0, x1, y1, z1, k in S.boxes:
        if y0 > 1.5 or y1 < .5 or k == 'floor':
            continue
        for m, w in ((full, BODY), (near, 7)):
            i0, i1, j0, j1 = (int(np.clip(v, 0, n)) for v in ((x0 + B - w) / C, (x1 + B + w) / C + 1, (z0 + B - w) / C, (z1 + B + w) / C + 1))
            m[j0:j1, i0:i1] = True
    lab, _ = ndimage.label(~full)
    j, i = np.nonzero(near & (lab == lab[int((70 + B) / C), int(B / C)]))
    rng = np.random.default_rng(7)
    k = rng.choice(len(i), min(6000, len(i)), replace=False)
    x, z = (i[k] + .5) * C - B, (j[k] + .5) * C - B
    y = np.asarray(G.height(x, z), float)
    for b in S.boxes:                               # 바닥이 높은 방과 계단
        if b[4] <= .95:
            w = (x > b[0] - .1) & (x < b[3] + .1) & (z > b[2] - .1) & (z < b[5] + .1)
            y[w] = np.maximum(y[w], b[4])
    eye = np.stack([x, y + EYE, z], 1)
    eye = eye[(np.abs(x) < 172) & (z < 168) & (z > -140) & (np.hypot(np.maximum(0, np.abs(x) - 21), z) > 60)]
    n = 700
    O = np.repeat(eye, n, 0)
    D = rng.normal(size=(len(O), 3)) * [1, .55, 1]
    D /= np.linalg.norm(D, axis=1)[:, None]
    sc = rtcs.EmbreeScene()
    TriangleMesh(sc, T)
    r = sc.run(O.astype(np.float32), D.astype(np.float32), query='INTERSECT', output=1)
    h, far = r['primID'], r['tfar']
    w = (h >= 0) & (far < 25)
    back = np.zeros(len(h), bool)
    back[w] = ((N[h[w]] * D[w]).sum(1) > 0) & ~two[h[w]]
    print(f'광선 {len(h):,} 닿음 {w.sum():,} 뒷면 {back.sum():,} = {100 * back.sum() / w.sum():.3f} %')
    hit = collections.defaultdict(lambda: [0, 99.0, None, None])
    for t in np.nonzero(back)[0]:
        q = W[h[t]]
        a = hit[who[q] if q >= 0 else '받아 온 소품' if q == -1 else '땅']
        a[0] += 1
        if far[t] < a[1]:
            a[1:] = float(far[t]), eye[t // n].round(1).tolist(), T[h[t]].mean(0).round(2).tolist()
    for key, a in sorted(hit.items(), key=lambda q: -q[1][0])[:lines]:
        print(f'{a[0]:6d}  {key}  눈 {a[2]} 면 {a[3]} {a[1]:.1f} m')


if __name__ == '__main__':
    a = sys.argv[1:]
    main(a[0], a[1].split(',') if len(a) > 1 and a[1] != '-' else None, int(a[2]) if len(a) > 2 else 25)
