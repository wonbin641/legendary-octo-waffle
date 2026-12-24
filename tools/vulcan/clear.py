"""포가 오르내리고 포탑이 도는 동안 새로 부딪히는 조각을 찾습니다(모양을 고친 뒤 돌려 보는 검사).

쉬는 자세에서 이미 맞닿은 짝(축, 받침)은 빼고, 움직이면서 새로 닿는 짝만 알립니다.
"""
import collections
import multiprocessing as mp
import sys
import numpy as np
import mesh
import rig


def hits(co, tri, piece, A, B):
    """A 조각들의 모서리가 B 조각들의 면을 뚫는 짝."""
    ta, tb = np.nonzero(A[piece])[0], np.nonzero(B[piece])[0]
    if not len(ta) or not len(tb):
        return set()
    s = mesh.scene(co, tri[tb])
    e = np.vstack([tri[ta][:, [0, 1]], tri[ta][:, [1, 2]], tri[ta][:, [2, 0]]])
    pe = np.tile(piece[ta], 3)
    o, d = co[e[:, 0]], co[e[:, 1]] - co[e[:, 0]]
    L = np.linalg.norm(d, axis=1)
    ok = L > 1e-5
    o, d, L, pe = o[ok], d[ok], L[ok], pe[ok]
    r = s.run(o.astype(np.float32), (d / L[:, None]).astype(np.float32), output=True)
    h = (r['primID'] >= 0) & (r['tfar'] < L)
    return set(zip(pe[h].tolist(), piece[tb][r['primID'][h]].tolist()))


def job(a):
    g, bones, q, A, B = a
    rest = rig.pose()
    items = [dict(p=type('P', (), dict(co=c))(), bone=b) for c, b in bones]
    co = mesh.posed(g, items, rig.pose(**q), rest)
    return hits(co, g['tri'], g['piece'], A, B) | {(b, a) for a, b in hits(co, g['tri'], g['piece'], B, A)}


def main():
    items = mesh.gather(('carriage', 'turret', 'gun', 'sight', 'radar'))
    g = mesh.triangulate(items)
    bone = np.array([it['bone'] for it in items])
    up = np.isin(bone, ['cradle', 'rotor', 'eqin_l', 'eqin_r', 'eqout_l', 'eqout_r', 'sight', 'link_l', 'link_r', 'radar'])
    low = np.array([b.split('_')[0] in ('base', 'leg', 'foot', 'axle', 'wheel') for b in bone])
    tur = ~low & ~up & ~np.array([b.startswith('belt') for b in bone])
    bb = [(it['p'].co, it['bone']) for it in items]
    jobs = [('들기 %d' % e, dict(elev=e), up, ~up & ~np.array([b.startswith('belt') for b in bone])) for e in (0, -5, 15, 30, 45, 60, 70, 80)]
    jobs += [('돌기 %d' % t, dict(turn=t), tur, low) for t in range(0, 360, 20)]
    with mp.get_context('fork').Pool(4) as pool:
        r = pool.map(job, [(g, bb, q, A, B) for _, q, A, B in jobs], chunksize=1)
    base = r[0]
    b0 = r[8]
    news = collections.defaultdict(list)
    for (n, q, A, B), h in zip(jobs, r):
        for k in h - (base if 'elev' in q else b0):
            news[k].append(n)
    def nm(i):
        c = items[i]['p'].co
        m = (c.min(0) + c.max(0)) / 2
        return '#%d %s/%s %s (%.2f %.2f %.2f)' % (i, items[i]['bone'], items[i]['mat'], items[i].get('share') or '', *m)
    for k, v in sorted(news.items(), key=lambda q: -len(q[1])):
        print(nm(k[0]), ' x ', nm(k[1]), ':', ', '.join(v))
    print('새로 부딪히는 짝', len(news))
    return len(news)


if __name__ == '__main__':
    sys.exit(1 if main() else 0)
