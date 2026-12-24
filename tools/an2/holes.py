"""틈 찾기: 게임에 들어가는 메시(an2.bin)를 게임에서 보는 자리(an2_show.gd의 VIEWS)마다 바라보며, 조각의 안쪽(뒷면)이 먼저 보이는 곳을 셉니다. 게임은 뒷면을 그리지 않아 그런 곳으로 뒤가 비칩니다.

python holes.py <작업 폴더> [자리 이름,...]   (20초쯤; pack 단계 뒤에)
뒷면이 먼저 보여도 12 mm 안에 앞면이 있으면(덧댄 안쪽 면) 비치지 않으니 세지 않습니다.
조각마다: 비친 점의 수, 재질과 꼬리표, 그 자리(쉬는 자세, m), 까닭('열림' 안쪽 면이 아예 없음 / '걷힘' 보이는데 걷어 낸 삼각형이 있음), 가장 많이 비친 방향.
"""
import multiprocessing as mp
import struct
import sys
import numpy as np
import build
import mesh
import rig

NEAR = 0.012
W, H = 800, 500                                      # (게임 화면 1600 x 1000의 반)
OPEN = dict(door=1.0, flap=40, slat=1.0, rud=20, elev=-15, ail=12, squat=(0.1, 0.1))


def packed(path):
    """an2.bin의 점, 점마다의 뼈와 재질, 가장 촘촘한 단계의 삼각형."""
    b = open(path, 'rb').read()
    at = 8 + struct.unpack_from('<I', b, 4)[0]
    p, i, _ = struct.unpack_from('<III', b, at)
    at += 12
    P = np.frombuffer(b, '<f4', p * 3, at).reshape(-1, 3).astype(float)
    at += p * (12 + 12 + 16 + 8 + 8 + 4)              # (점, 법선, 접선, 그림 자리, 지도 자리, 색)
    c = np.frombuffer(b, '<f4', p, at).astype(int)
    return P, c & 63, (c >> 6) & 63, np.frombuffer(b, '<i4', i, at + p * 4).reshape(-1, 3)[:, ::-1]


G = {}


def job(a):
    st, name, c = a
    co, cf = G[st]
    tri, full, nn, nf = G['tri'], G['full'], G['n%d' % st], G['f%d' % st]
    if 's%d' % st not in G:                          # (일꾼마다 한 번씩만)
        G['s%d' % st] = mesh.scene(co, tri), mesh.scene(cf, full)
    s, sf = G['s%d' % st]
    e, d = build.lens(c, W, H)
    h, x = mesh.shoot(s, e, d)
    k = np.nonzero(h >= 0)[0]
    b = k[np.einsum('nc,nc->n', nn[h[k]], d[k]) > 0]
    if len(b):
        h2, x2 = mesh.shoot(s, e + d[b] * (x[b] + 0.00005)[:, None], d[b])
        near = (h2 >= 0) & (x2 < NEAR) & (np.einsum('nc,nc->n', nn[h2], d[b]) < 0)
        b = b[~near]
    if not len(b):
        return name, st, len(k), b, b, b
    j, _ = mesh.shoot(sf, e, d[b])
    return name, st, len(k), j, np.where(j >= 0, np.einsum('nc,nc->n', nf[j], d[b]) < 0, False), G['mid'][h[b]]


def main():
    m = dict(np.load(sys.argv[1] + '/mesh.npz'))
    s, rest = m['start'], rig.pose()
    items, _ = build.gather()
    P, bone, mat, tri = packed(sys.argv[1] + '/an2.bin')
    G.update(tri=tri, full=m['full'], mid=P[tri].mean(1))
    vb = m['bone'][np.repeat(np.arange(len(s) - 1), np.diff(s))]
    for i, o in enumerate((rest, rig.pose(**OPEN))):
        M = np.array([np.asarray(o[n])[:3] for n in rig.NAMES])
        f = lambda p, b: np.einsum('nij,nj->ni', M[b][:, :, :3], p) + M[b][:, :, 3]
        G[i] = (f(P, bone), f(m['co'], vb))
        G['n%d' % i], G['f%d' % i] = mesh.facing(G[i][0], tri), mesh.facing(G[i][1], m['full'])
    V = build.views()
    if len(sys.argv) > 2:
        V = {k: V[k] for k in sys.argv[2].split(',')}
    with mp.get_context('fork').Pool(4) as pool:
        r = pool.map(job, [(i, k, c) for i in (0, 1) for k, c in V.items()], chunksize=1)
    n, name = len(items), list(V)
    c, cut, at, by = np.zeros(n + 9999, int), np.zeros(n + 9999, int), np.zeros((n + 9999, 3)), np.zeros((n + 9999, len(V)), int)
    for v, st, seen, j, front, mid in r:
        if len(j):
            p = np.where(j >= 0, m['fullpiece'][j], n + 9998)
            np.add.at(c, p, 1)
            np.add.at(cut, p, front)
            np.add.at(at, p, mid)
            np.add.at(by, (p, name.index(v)), 1)
    seen = sum(x[2] for x in r)
    for i in np.argsort(-c)[:40]:
        if c[i] < 4:
            break
        it = items[i] if i < n else dict(mat='(덧댄 안쪽 면)', tag=None, bone='', skin=None)
        q = np.argsort(-by[i])[:3]
        print('%5d  %-12s %-9s %-8s %-6s %s  %s %3d%%  %s' % (c[i], it['mat'], it['tag'], it['bone'], it['skin'], np.round(at[i] / c[i], 2), '걷힘' if cut[i] * 2 > c[i] else '열림', 100 * cut[i] / c[i], ', '.join('%s %d' % (name[k], by[i][k]) for k in q if by[i][k])))
    print('본 점 %d, 비친 점 %d (백만에 %.0f)' % (seen, c.sum(), 1e6 * c.sum() / max(seen, 1)))


if __name__ == '__main__':
    main()
