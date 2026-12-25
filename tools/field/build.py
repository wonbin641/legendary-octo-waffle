"""기지를 짓고, 빛을 굽고, 게임이 읽을 묶음(field.bin)과 지도들을 씁니다.

    python build.py <일하는 곳> <나올 곳> [이것만,...] [--rough]

일하는 곳에는 props.py가 쓴 props.npz가 있어야 합니다. --rough: 빛살을 적게(모양만 볼 때).
"""
import json
import os
import struct
import sys
import time
import cv2
import numpy as np
import plants
import props
import signs
import stuff
from bake import EDGE, FULL, ROOM, SUN, TO_SUN, UP, bake, lin, pack_light, split
from ground import BOX, N
from stuff import CLOTH, GLASS, LAMP, PAINT, rgb


def main(work, out, only=None, rough=False):
    t0 = time.time()

    def log(*a):
        print(f'[{time.time() - t0:5.0f}]', *a, flush=True)
    P = props.load(work)
    for k, q in P.items():
        stuff.SIZES[k] = q['box']
    import places
    S, G = places.build(only)
    log('지음: 면', sum(len(q[0]) for q in S.soup), '소품', len(S.props), '글씨', len(S.signs), '상자', len(S.boxes))
    # ---- 한데 모으고 나누기
    zones = sorted({q[5] for q in S.soup})
    T = {k: [] for k in ('v', 'n', 't', 's', 'm', 'l', 'z', 'lim')}
    for v, n, t, m, l, z, s in S.soup:
        T['v'].append(v), T['n'].append(n), T['t'].append(t), T['s'].append(s)
        T['m'].append(np.full(len(v), m)), T['l'].append(np.full(len(v), l)), T['z'].append(np.full(len(v), zones.index(z)))
        T['lim'].append(np.full(len(v), EDGE[l]))
    T = {k: np.concatenate(a) for k, a in T.items()}
    T['v'] = T['v'].astype(float)
    # 방 안의 면
    c = T['v'].mean(1) + T['n'].mean(1) * .03
    ins = np.zeros(len(c), bool)
    for r in S.rooms:
        ins |= ((c > r[:3]) & (c < r[3:])).all(1)
    T['in'] = ins
    T['lim'][ins] = np.minimum(T['lim'][ins], np.where(T['l'][ins] == 0, ROOM, 1.2))
    T = split(T, None)
    kind = np.array([m['kind'] for m in S.mats])
    tint = np.array([lin(m['tint']) for m in S.mats])
    T['kind'] = kind[T['m']]
    T['alb'] = np.clip(tint[T['m']] * (1 - .85 * T['s'].mean(1))[:, None], 0, .8)
    T['alb'][T['kind'] == GLASS] = .04
    log('나눔: 삼각형', len(T['v']), '방 안', int(T['in'].sum()))
    # ---- 소품(그늘을 드리우는 것으로)
    ev, ec = [np.zeros((0, 3, 3))], [np.zeros((0, 3))]
    for name, R, o, l, z in S.props:
        w = P[name]['v']
        ev.append(w @ R.T + o)
        ec.append(np.full((len(w), 3), .10))
    # 나무(잎 카드를 조금 줄여 그늘을 드리우게)
    LF = np.load(work + '/plants.npz')
    for x, z, h, k in S.trees:
        v = LF[f'tree{k}_v'].astype(float)
        a = LF[f'tree{k}_c'][:, :, 3].max(1) > .79                 # 잎(흔들리는 것)과 줄기
        w = np.where(a[:, None, None], v.mean(1, keepdims=True) + (v - v.mean(1, keepdims=True)) * .72, v)
        yw = stuff.yaw(x * 1.7 + z)
        ev.append(w @ yw.T * h + [x, float(G.height(x, z)), z])
        ec.append(np.where(a[:, None], [[.05, .075, .025]], [[.10, .075, .055]]))
    for x, z, a, k, s in S.hedges:
        v = LF[f'hedge{k}_v'].astype(float)[:10]
        ev.append(v @ stuff.yaw(a).T * s + [x, float(G.height(x, z)), z])
        ec.append(np.tile([[.05, .075, .025]], (len(v), 1)))
    ev, ec = np.concatenate(ev), np.concatenate(ec)
    # ---- 땅
    cov = G.cover()
    gv, gt, gn = G.mesh()
    # (빛을 되비칠 땅은 고르게 나눈 것)
    k = 145
    g = np.linspace(-BOX, BOX, k)
    X, Z = np.meshgrid(g, g)
    H = G.height(X, Z)
    q = np.stack([X, H, Z], -1)
    a, b, c_, d = q[:-1, :-1], q[1:, :-1], q[1:, 1:], q[:-1, 1:]
    gtri = np.concatenate([np.stack([a, b, c_], 2).reshape(-1, 3, 3), np.stack([a, c_, d], 2).reshape(-1, 3, 3)])
    gc = gtri.mean(1)
    galb = G.albedo(gc[:, 0], gc[:, 2], cov)
    log('땅: 점', len(gv), '삼각형', len(gt))
    e, z, at = bake(T, (ev, ec), (gtri, galb), S.lamps, 140 if rough else 400, log)
    # ---- 땅의 빛
    mk = G.marks()
    light = np.zeros((N, N, 4), np.float32)
    light[..., 0], light[..., 1] = .5, 1.0
    light[..., 2:] = mk
    near = np.zeros((N, N), np.uint8)

    def px(v):
        return (v + BOX) / (2 * BOX) * N
    allv = np.concatenate([T['v'], ev])
    tall = allv[..., 1].max(1) > .15
    for lo, hi in {(int(px(a[0]) // 16), int(px(a[1]) // 16)): 1 for a in allv[tall].mean(1)[:, [0, 2]]}:
        cv2.circle(near, (lo * 16 + 8, hi * 16 + 8), 12, 1, -1)
    if G.craters or True:
        r = cv2.dilate(near, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (121, 121)))
    f = 4 if rough else 2
    M = N // f
    c = (np.arange(M) + .5) / M * 2 * BOX - BOX
    j, i = np.nonzero(cv2.resize(r, (M, M), interpolation=cv2.INTER_NEAREST))
    p = np.stack([c[i], G.height(c[i], c[j]) + .03, c[j]], 1)
    nn = G.normal(c[i], c[j])
    E, _, bad = at(p, nn, 90 if rough else 220, 1)
    lum = np.array([.30, .59, .11])
    ao = np.full((M, M), .5, np.float32)
    ao[j, i] = np.clip((E @ lum) / (UP @ lum) * .5 / 1.02, 0, 1)
    w = np.zeros((M, M), np.uint8)
    w[j[bad > .5], i[bad > .5]] = 1
    ao = cv2.inpaint((ao * 255).astype(np.uint8), w, 3, cv2.INPAINT_TELEA) if w.any() else (ao * 255).astype(np.uint8)
    light[..., 0] = cv2.resize(ao, (N, N), interpolation=cv2.INTER_CUBIC) / 255
    # 해: 그늘이 닿을 만한 데(물건에서 해의 반대쪽)만
    far = cv2.warpAffine(near, np.float32([[1, 0, 0], [0, 1, 0]]), (N, N))
    reach = near.copy()
    for s in range(1, 30):
        o = np.float32([[1, 0, -TO_SUN[0] / TO_SUN[1] * s * N / (2 * BOX)], [0, 1, -TO_SUN[2] / TO_SUN[1] * s * N / (2 * BOX)]])
        reach |= cv2.warpAffine(near, o, (N, N))
    reach = cv2.dilate(reach, np.ones((9, 9), np.uint8))
    c = (np.arange(N) + .5) / N * 2 * BOX - BOX
    X, Z = np.meshgrid(c, c)
    hill = np.hypot(np.maximum(0, np.abs(X) - 21), Z) < 80
    for cx, cz, R in G.craters:
        hill |= np.hypot(X - cx, Z - cz) < R * 1.6
    j, i = np.nonzero(reach.astype(bool) | hill)
    from bake import _sun, chunks, pmap
    # (가리는 땅은 성긴 그물이라 오목한 능선 발치와 구덩이 바닥에서는 진짜 땅보다 조금 위에 떠 있음: 둘레에 물건이 없는 데서는 그 위에서 잼)
    up = .02 + .16 * (hill & (near == 0))[j, i]
    p = np.stack([c[i], G.height(c[i], c[j]) + up, c[j]], 1)
    nn = np.tile([0, 1.0, 0], (len(p), 1))
    k = 2 if rough else 6
    light[j, i, 1] = np.concatenate(pmap(_sun, [(p[s], nn[s], k) for s in chunks(len(p), 32)]))
    log('땅의 빛: 하늘빛', M, '해', len(p))
    save(f'{out}/cover.webp', np.clip((cov * .5 + .5) * 255 + .5, 0, 255).astype(np.uint8))
    L = np.clip(light * 255 + .5, 0, 255).astype(np.uint8)
    save(f'{out}/light.webp', L)
    # ---- 점으로
    blob, meshes = [], []
    lay = np.array([m['layer'] for m in S.mats])
    rg = np.array([m['rough'] for m in S.mats])
    mt = np.array([m['metal'] for m in S.mats])
    tn = np.array([m['tint'] for m in S.mats])

    def put(name, v, n, uv, col, cus, lit, tri_n, **more):
        """점을 하나로 묶어 씀. cus: 표면과 종류(7비트), 거칠기, 쇠; lit: 빛 셋과 해.

        둘 다 수 하나씩에 담습니다(24비트까지는 32비트 실수가 정확히 담음): 바이트 넷짜리 칸은 가벼운 렌더러(OpenGL)가
        첫 바이트만 읽습니다."""
        cus, lit = np.asarray(cus).round().astype(np.int64), np.asarray(lit).round().astype(np.int64)
        cus = (cus[:, 0] + ((cus[:, 1] * 63 + 127) // 255 << 7) + ((cus[:, 2] * 7 + 127) // 255 << 13) + (lit[:, 3] << 16))[:, None]
        lit = ((lit[:, 0] << 16) + (lit[:, 1] << 8) + lit[:, 2])[:, None]
        a = np.concatenate([np.round(v / .0005), np.round(n * 100), np.round(uv * 4000), col, cus, lit], 1).astype(np.int64)
        _, first, inv = np.unique(a, axis=0, return_index=True, return_inverse=True)
        o = np.argsort(first)
        rk = np.empty(len(o), int)
        rk[o] = np.arange(len(o))
        first, inv = first[o], rk[inv.reshape(-1)]
        idx = inv.reshape(-1, 3)
        bad = (idx[:, 0] == idx[:, 1]) | (idx[:, 1] == idx[:, 2]) | (idx[:, 0] == idx[:, 2])
        idx = idx[~bad][:, ::-1]                    # (Godot는 시계 방향이 앞)
        meshes.append(dict(name=name, n=len(first), ni=idx.size, **more))
        for q, t in ((v, '<f4'), (n, '<f4'), (uv, '<f4'), (col, 'u1'), (cus, '<f4'), (lit, '<f4')):
            blob.append(q[first].astype(t).tobytes())
        blob.append(idx.astype('<i4').tobytes())
        log(f'  {name:18s} 점 {len(first):7d}  삼각형 {len(idx):7d}')
    el = pack_light(e)
    ez = np.clip(z * 255 + .5, 0, 255).astype(np.uint8)
    for zi, zn in enumerate(zones):
        for l in (0, 1, 2, 3, 4):
            for inn in (0, 1):
                w = (T['z'] == zi) & (T['l'] == l) & (T['in'] == bool(inn))
                if not w.any():
                    continue
                m = np.repeat(T['m'][w], 3)
                col = np.concatenate([np.round(tn[m] * 255), np.round(np.clip(T['s'][w].reshape(-1, 1), 0, 1) * 255)], 1)
                cus = np.stack([lay[m] * 8 + kind[m], np.round(np.clip(rg[m] / 1.5, 0, 1) * 255), np.round(mt[m] * 255), np.zeros(len(m))], 1)
                lit = np.concatenate([el[w].reshape(-1, 3), ez[w].reshape(-1, 1)], 1)
                put(f'{zn}_{l}{"_in" if inn else ""}', T['v'][w].reshape(-1, 3), T['n'][w].reshape(-1, 3), T['t'][w].reshape(-1, 2), col, cus, lit, 0, zone=zn, lod=l, inside=inn)
    # 땅
    u = gt.ravel()
    zz = np.zeros((len(u), 4))
    put('ground', gv[u], gn[u], gv[u][:, [0, 2]], zz, zz, zz, 0, zone='ground', lod=0, inside=0)
    # 글씨와 자국
    if S.signs:
        q = np.array([s[0] for s in S.signs])
        nq = np.cross(q[:, 1] - q[:, 0], q[:, 3] - q[:, 0])
        nq /= np.linalg.norm(nq, axis=1)[:, None]
        p = q.reshape(-1, 3) + np.repeat(nq, 4, 0) * .03
        E, Z_, _ = at(p, np.repeat(nq, 4, 0), 140, 4)
        r = np.array([signs.rect(s[1]) for s in S.signs])
        uv = np.stack([r[:, [0, 3]], r[:, [2, 3]], r[:, [2, 1]], r[:, [0, 1]]], 1)
        ix = np.array([0, 1, 2, 0, 2, 3])
        soft = np.array([s[1].startswith(signs.DECAL) for s in S.signs])
        n4 = np.repeat(nq[:, None], 4, 1)
        lit = np.concatenate([pack_light(E).reshape(-1, 4, 3), (Z_.reshape(-1, 4, 1) * 255).round()], 2)
        glow = np.array([s[1] in ('map', 'screen') for s in S.signs])
        cus = np.zeros((len(q), 4, 4))
        cus[..., 0] = glow[:, None]
        for nm, w in (('signs', ~soft), ('marks', soft)):
            if w.any():
                f = lambda a: a[w][:, ix].reshape(-1, a.shape[-1])
                put(nm, f(q), f(n4), f(uv), np.full((w.sum() * 6, 4), 255.0), f(cus), f(lit), 0, zone=nm, lod=0, inside=0)
    # 철망
    if S.wires:
        q = np.array([w[0] for w in S.wires])
        uv = np.array([w[1] for w in S.wires])
        nq = np.cross(q[:, 1] - q[:, 0], q[:, 3] - q[:, 0])
        nq /= np.linalg.norm(nq, axis=1)[:, None]
        n4 = np.repeat(nq[:, None], 4, 1)
        E, Z_, _ = at(q.reshape(-1, 3) + [0, .25, 0], np.tile([0, 1.0, 0], (len(q) * 4, 1)), 90, 3)
        lit = np.concatenate([pack_light(E * .75).reshape(-1, 4, 3), (Z_.reshape(-1, 4, 1) * 255).round()], 2)
        f = lambda a: a[:, np.array([0, 1, 2, 0, 2, 3])].reshape(-1, a.shape[-1])
        put('wire', f(q), f(n4), f(uv), np.full((len(q) * 6, 4), 255.0), np.zeros((len(q) * 6, 4)), f(lit), 0, zone='wire', lod=0, inside=0)
    # ---- 나무와 풀의 모양, 풀이 난 자리
    for n in sorted({q[:-2] for q in LF.files}):
        v, nn, uv, c = (LF[f'{n}_{q}'] for q in 'vntc')
        c = np.clip(c, 0, 1).reshape(-1, 4) * 255
        put(f'plant_{n}', v.reshape(-1, 3), nn.reshape(-1, 3), uv.reshape(-1, 2), c.round(), np.zeros((len(c), 4)), np.zeros((len(c), 4)), 0, zone='plant', lod=0, inside=0)
    gr, land = plants.grow(G, cov, S.boxes, S.trees, bare=S.bare)
    save(f'{out}/grow.webp', (np.clip(gr, 0, 1) * 255 + .5).astype(np.uint8))
    land.tofile(f'{out}/land.f16')
    log(f'풀밭 {(gr[..., 0] > .1).mean() * 129600:.0f} m2')
    # ---- 소품: 모양은 한 번씩, 놓인 자리마다 그 자리의 빛
    kinds = {}
    if S.props:
        c = np.array([o + R @ np.array([0, P[n]['box'][1][1] * .55, 0]) for n, R, o, _, _ in S.props])
        got = []
        for v in ((0, 1.0, 0), (0, 0, 1.0), (0, 0, -1.0), (1.0, 0, 0), (-1.0, 0, 0)):
            # 제 몸에 가리지 않게 몸 밖에서 잼
            w = np.array([np.abs(R @ np.diag((P[n]['box'][1] - P[n]['box'][0]) / 2)).sum(1) for n, R, o, _, _ in S.props])
            E, Z_, _ = at(c + np.array(v) * (w * np.abs(v)).sum(1)[:, None] * 1.12 + np.array(v) * .03, np.tile(v, (len(c), 1)), 120, 4)
            got.append((E, Z_))
        for i, (n, R, o, l, z) in enumerate(S.props):
            top, side = got[0][0][i], np.mean([g[0][i] for g in got[1:]], 0)
            su = max(got[0][1][i], max(g[1][i] for g in got[1:]))
            kinds.setdefault(n, []).append(dict(m=[round(float(x), 4) for x in np.concatenate([R.T.ravel(), o])], up=pack_light(top).tolist(), side=pack_light(side).tolist(), sun=round(float(su), 3), lod=l, zone=z))
        for n in kinds:
            q = P[n]
            cen = q['v'].reshape(-1, 3)
            # 제 그늘: 바닥에 가까울수록 어둡게, 스스로 가린 데는 어둡게
            a = shade_self(q['v'], q['n'])
            put(f'prop_{n}', cen, q['n'].reshape(-1, 3), q['uv'].reshape(-1, 2), np.stack([np.full(len(a), 255)] * 3 + [a * 255], 1).round(), np.zeros((len(cen), 4)), np.zeros((len(cen), 4)), 0, zone='prop', lod=0, inside=0, box=q['box'].tolist())
    info = dict(meshes=meshes, props=kinds, boxes=[[round(float(x), 3) for x in b[:6]] + [b[6]] for b in S.boxes], craters=G.craters, lamps=[list(map(float, l[:4])) for l in S.lamps], rooms=S.rooms, full=FULL,
                trees=S.trees, hedges=S.hedges, flags=S.flags, flag=[v / signs.N for v in signs.CELLS['flag']])
    import cover as hide
    hide.save(f'{out}/covers.bin', info['boxes'], G.craters)
    json.dump(dict(boxes=info['boxes'], craters=G.craters, rooms=S.rooms), open(f'{work}/boxes.json', 'w'))
    js = json.dumps(info, ensure_ascii=False).encode()
    with open(f'{out}/field.bin', 'wb') as f:
        f.write(b'FLD1' + struct.pack('<I', len(js)) + js)
        for b in blob:
            f.write(b)
    log('field.bin', os.path.getsize(f'{out}/field.bin') // 1024, 'KB')


def save(path, a):
    """손실 없이. exact: 넷째 칸이 0인 데의 앞 세 칸도 그대로(빼면 WebP가 버림)."""
    from PIL import Image
    Image.fromarray(a, 'RGBA').save(path, lossless=True, exact=True, quality=100, method=5)


def shade_self(v, n):
    """소품 하나의 제 그늘(평평한 땅 위에 놓였을 때)."""
    from mesh import scene, sphere_dirs
    g = np.array([[[-20, 0, -20], [-20, 0, 20], [20, 0, 20]], [[-20, 0, -20], [20, 0, 20], [20, 0, -20]]], float)
    co = np.concatenate([v, g]).reshape(-1, 3)
    s = scene(co, np.arange(len(co)).reshape(-1, 3))
    d = sphere_dirs(220)
    p, q = v.reshape(-1, 3).astype(float), n.reshape(-1, 3).astype(float)
    c = np.repeat(v.mean(1), 3, 0) - p
    p = p + c * .12 + q * .004
    w = q @ d.T
    r, k = np.nonzero(w > .02)
    o = np.zeros(len(p))
    t = np.zeros(len(p))
    np.add.at(t, r, w[r, k])
    for a in range(0, len(r), 2000000):
        R, K = r[a:a + 2000000], k[a:a + 2000000]
        h = s.run(p[R].astype(np.float32), d[K].astype(np.float32), query='INTERSECT', output=True)
        x, pr = np.asarray(h['tfar']), np.asarray(h['primID']).astype(np.int64)
        gr = pr >= len(v)
        x = np.where(pr < 0, 9.0, x)
        f = np.where(gr, np.clip(x / .5, 0, 1), np.clip(x / .35, 0, 1))
        np.add.at(o, R, w[R, K] * np.where(pr < 0, 1.0, f))
    return np.clip(.18 + .82 * o / np.maximum(t, 1e-9), 0, 1)


if __name__ == '__main__':
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    main(a[0], a[1], a[2].split(',') if len(a) > 2 else None, '--rough' in sys.argv)
