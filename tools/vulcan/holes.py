"""틈 찾기: 게임에 들어가는 메시를 여러 자리에서 여러 자세로 바라보며, 조각의 안쪽(뒷면)이 보이는 곳을 셉니다. 게임은 뒷면을 그리지 않아 그런 곳으로 뒤가 비칩니다.

python holes.py <작업 폴더> [자리 수]   (20초쯤; pack 단계 뒤에)
뒷면이 먼저 보여도 12 mm 안에 앞면이 있으면(덧댄 안쪽 면) 비치지 않으니 세지 않고, 글씨 조각은 뺍니다.
재질과 뼈마다: 비친 점의 수와 그 가운데 자리(쉬는 자세, m). 끝 줄은 모두 합친 수와, 보인 점 백만에 몇인지.
"""
import json
import multiprocessing as mp
import struct
import sys
import numpy as np
import build
import mesh
import rig

NEAR = 0.012          # 이 안에 앞면이 있으면 비치지 않는 것으로 봄(비스듬히 보면 0.5 mm 뒤의 안쪽 면도 1 cm 뒤에 맞음)


def packed(path):
    """vulcan.bin의 뼈 이름, 점, 점마다의 뼈와 재질, 가장 촘촘한 단계의 삼각형."""
    b = open(path, 'rb').read()
    n = struct.unpack_from('<I', b, 4)[0]
    names = json.loads(b[8:8 + n])['names']
    p, i, _ = struct.unpack_from('<III', b, 8 + n)
    at = 20 + n
    P = np.frombuffer(b, '<f4', p * 3, at).reshape(-1, 3).astype(float)
    at += p * (12 + 12 + 16 + 8 + 4)                                  # (점, 법선, 접선, 그림 자리, 색)
    c = np.frombuffer(b, '<f4', p, at).astype(int)
    return names, P, c & 63, (c >> 6) & 63, np.frombuffer(b, '<i4', i, at + p * 4).reshape(-1, 3)[:, ::-1]


def job(a):
    co, tri, cf, full, es, n = a
    s, sf = mesh.scene(co, tri), mesh.scene(cf, full)
    nn, nf = mesh.facing(co, tri), mesh.facing(cf, full)
    c, seen = np.zeros(len(tri), np.int64), 0
    for e, t in es:
        if not mesh.outside(sf, nf, e):
            continue
        d = mesh.rays(e, t, n)
        h, x = mesh.shoot(s, e, d)
        k = np.nonzero(h >= 0)[0]
        seen += len(k)
        b = k[np.einsum('nc,nc->n', nn[h[k]], d[k]) > 0]
        if len(b):
            h2, x2 = mesh.shoot(s, e + d[b] * (x[b] + 0.00005)[:, None], d[b])
            near = (h2 >= 0) & (x2 < NEAR) & (np.einsum('nc,nc->n', nn[h2], d[b]) < 0)
            c += np.bincount(h[b[~near]], minlength=len(tri))
    return c, seen


def main():
    m = dict(np.load(sys.argv[1] + '/mesh.npz'))
    s, rest = m['start'], rig.pose()
    items = [dict(p=type('P', (), dict(co=m['co'][s[i]:s[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
    names, P, bone, mat, tri = packed(sys.argv[1] + '/vulcan.bin')
    lab = np.array([k.startswith('label') for k in build.MATS])
    tri = tri[~lab[mat[tri[:, 0]]]]
    E = [(e, t) for e, t in mesh.eyes(int(sys.argv[2]) if len(sys.argv) > 2 else 80, 0.37)]      # (만들 때와 다른 자리에서)
    jobs = []
    for o in build.poses():
        M = np.array([o[n] for n in names])[bone]
        co = np.einsum('nij,nj->ni', M[:, :3, :3], P) + M[:, :3, 3]
        jobs += [(co, tri, mesh.posed(dict(co=m['co']), items, o, rest), m['full'], E[i::2], 420) for i in range(2)]
    with mp.get_context('fork').Pool(4) as pool:
        r = pool.map(job, jobs, chunksize=1)
    c, seen = sum(x[0] for x in r), sum(x[1] for x in r)
    R = np.array([rest[n] for n in names])[bone]
    mid = (np.einsum('nij,nj->ni', R[:, :3, :3], P) + R[:, :3, 3])[tri].mean(1)
    key = mat[tri[:, 0]] * 64 + bone[tri[:, 0]]
    w, inv = np.unique(key, return_inverse=True)
    q = np.bincount(inv, c)
    for i in np.argsort(-q)[:20]:
        if q[i] < 5:
            break
        k = inv == i
        print('%-11s %-8s 비친 점 %5d  가운데 %s' % (build.MATS[w[i] >> 6], names[w[i] & 63], q[i], np.round(np.average(mid[k], axis=0, weights=c[k]), 2)))
    print('보인 점 %d, 비친 점 %d (백만에 %.0f)' % (seen, c.sum(), 1e6 * c.sum() / max(seen, 1)))


if __name__ == '__main__':
    main()
