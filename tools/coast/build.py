"""해안 진지를 짓고, 빛을 굽고, 게임이 읽을 묶음(coast.bin)과 그림을 씁니다: python build.py <일하는 곳> <나올 곳> [이것만,...] [--rough]

일하는 곳에는 props.py가 쓴 props.npz와, 소나무의 모양인 plants.npz(tools/field/plants.py가 씀)가 있어야 합니다.
구운 빛이 무엇인지는 night.py의 첫머리에. --rough: 빛살을 적게(모양만 볼 때).
"""
import json
import os
import struct
import sys
import time
import cv2
import numpy as np
import night
import props
import signs
import stuff
from bake import EDGE, bake, lin, split
from land import BLOCK, GUNS, PAD, TOP, along, fbm, ramp
from stuff import GLASS

LUM = np.array([.30, .59, .11])
NEAR = (-48.0, -46.0, 48.0, 50.0)                # 가까운 땅의 그림이 덮는 네모(m)
SHORE = (-1024.0, -640.0, 1024.0, 384.0)         # 물가까지의 거리 지도
ROOT = dict(ring=(GUNS[1][0], TOP, GUNS[1][1]))


def main(work, out, only=None, rough=False):
    t0 = time.time()

    def log(*a):
        print(f'[{time.time() - t0:5.0f}]', *a, flush=True)
    P = props.load(work)
    for k, q in P.items():
        stuff.SIZES[k] = q['box']
    import places
    S, G = places.build(only)
    log('지음: 면', sum(len(q[0]) for q in S.soup), '소품', len(S.props), '글씨', len(S.signs), '상자', len(S.boxes), '나무', len(S.trees), len(S.far))
    zones = sorted({q[5] for q in S.soup})
    T = {k: [] for k in ('v', 'n', 't', 's', 'm', 'l', 'z', 'lim')}
    for v, n, t, m, l, z, s in S.soup:
        T['v'].append(v), T['n'].append(n), T['t'].append(t), T['s'].append(s)
        T['m'].append(np.full(len(v), m)), T['l'].append(np.full(len(v), l)), T['z'].append(np.full(len(v), zones.index(z)))
        T['lim'].append(np.full(len(v), EDGE[l] * (6.0 if z in ('harbour', 'road', 'shorefence', 'tetra') else .3 if z == 'block' and l == 0 else 1.0)))      # (신궁포대의 벽은 촘촘히: 넓게 두면 벽에 붙은 것의 그늘이 1.6 m까지 번짐)
    T = {k: np.concatenate(a) for k, a in T.items()}
    T['v'] = T['v'].astype(float)
    T['in'] = np.zeros(len(T['v']), bool)
    T = split(T, None)
    kind, tint = np.array([m['kind'] for m in S.mats]), np.array([lin(m['tint']) for m in S.mats])
    T['kind'] = kind[T['m']]
    T['alb'] = np.repeat(np.clip((tint[T['m']] @ LUM) * (1 - .85 * T['s'].mean(1)), 0, .8)[:, None], 3, 1)
    T['alb'][T['kind'] == GLASS] = .04
    log('나눔: 삼각형', len(T['v']))
    # ---- 그늘을 드리우는 것: 소품, 나무, 옆 자리의 모래주머니
    ev, ec = [np.zeros((0, 3, 3))], [np.zeros((0, 3))]
    for name, R, o, l, z in S.props:
        w = P[name]['v']
        ev.append(w @ R.T + o)
        ec.append(np.full((len(w), 3), .13 if name[:4] in ('clif', 'rock') else .10))
    LF = np.load(work + '/plants.npz')
    for x, z, h, k in S.trees:
        v = LF[f'tree{k}_v'].astype(float)
        a = LF[f'tree{k}_c'][:, :, 3].max(1) > .79
        w = np.where(a[:, None, None], v.mean(1, keepdims=True) + (v - v.mean(1, keepdims=True)) * .72, v)
        ev.append(w @ stuff.yaw(x * 1.7 + z).T * h + [x, float(G.height(x, z)), z])
        ec.append(np.full((len(w), 3), .05))
    if 'ring' in zones:
        w = T['v'][(T['z'] == zones.index('ring')) & (T['l'] != 3)] - ROOT['ring']
        for i in (0, 2, 3):
            x, z, a = GUNS[i]
            ev.append(w @ stuff.yaw(a).T + [x, TOP, z])
            ec.append(np.full((len(w), 3), .22))
    ev, ec = np.concatenate(ev), np.concatenate(ec)
    # ---- 땅
    gv, gt, gn = G.mesh()
    gtri = gv[gt]
    c = gtri.mean(1)
    s, r, o = G.masks(c[:, 0], c[:, 2])
    alb = .10 + .16 * s + .06 * r + .03 * o
    use = np.hypot(c[:, 0], c[:, 2]) < 700
    log('땅: 점', len(gv), '삼각형', len(gt))
    e, z, at = bake(T, (ev, ec), (gtri[use], np.repeat(alb[use][:, None], 3, 1)), S.lamps, 110 if rough else 300, log)
    # ---- 가까운 땅의 그림: 하늘이 트인 몫, 바다 쪽이 트인 몫, 붉은 등, 밟아 다진 흙
    N = 512 if rough else 1024
    x0, z0, x1, z1 = NEAR
    q = (np.arange(N) + .5) / N
    X, Z = np.meshgrid(x0 + q * (x1 - x0), z0 + q * (z1 - z0))
    M = N // 4
    q = (np.arange(M) + .5) / M
    Xm, Zm = np.meshgrid(x0 + q * (x1 - x0), z0 + q * (z1 - z0))
    p = np.stack([Xm.ravel(), G.height(Xm.ravel(), Zm.ravel()) + .05, Zm.ravel()], 1)
    nn = G.normal(Xm.ravel(), Zm.ravel(), .3)
    E, _, bad = at(p, nn, 60 if rough else 140, 1)
    near = np.zeros((N, N, 4), np.float32)
    w = (bad > .4).reshape(M, M).astype(np.uint8)
    for i in range(2):
        g = np.clip(E[:, i], 0, 1.25).reshape(M, M) / 1.25
        g = cv2.inpaint((g * 255).astype(np.uint8), w, 3, cv2.INPAINT_TELEA) if w.any() else (g * 255).astype(np.uint8)
        near[..., (0, 2)[i]] = cv2.resize(g, (N, N), interpolation=cv2.INTER_CUBIC) / 255
    H = G.height(X, Z)
    p = np.stack([X.ravel(), H.ravel() + .06, Z.ravel()], 1)
    from bake import _sun, chunks, pmap
    near[..., 1] = np.concatenate(pmap(_sun, [(p[c], np.tile([0, 1.0, 0], (c.stop - c.start, 1)), 12) for c in chunks(len(p), 48)])).reshape(N, N)
    # 다져진 흙: 발칸 둘레, 다니는 길, 문 앞
    d = np.full((N, N), 1e9)
    for gx, gz, a in GUNS:
        d = np.minimum(d, np.hypot(X - gx, Z - gz) - 6.1)
        d = np.minimum(d, seg(X, Z, gx, gz + 4, gx * .72, 11.5) - 1.25)
    for a in ((-13, 11.5, 13, 11.5, 1.5), (0, 11.5, 0, 16.5, 1.7), (-3.4, 24.5, 0, 24.6, 1.9), (0, 24, 0, 31, 2.6), (-13, 11.5, -16.5, 13, 1.6), (12, 11.5, 14, 12, 1.4), (-4.4, 14.5, -4.4, 24, 1.5), (13, 12, 18, 20, 1.2)):
        d = np.minimum(d, seg(X, Z, *a[:4]) - a[4])
    d = np.minimum(d, np.maximum(np.abs(X - BLOCK[0]) - 4.4, np.abs(Z - BLOCK[1]) - 4.4))
    r = along(G.drive, X.ravel(), Z.ravel())[0].reshape(N, N)
    d = np.minimum(d, np.where(Z > 27.6, r - 2.0, 1e9))                                 # (길에서 문 앞으로 오르는 흙길)
    near[..., 3] = ramp(1.5, -1.0, d + 1.9 * (fbm(X, Z, 3.2, 3, 21) - .5) + 1.2 * (fbm(X, Z, .7, 2, 22) - .5))
    save(f'{out}/near.webp', np.clip(near * 255 + .5, 0, 255).astype(np.uint8))
    log('가까운 땅의 그림', N)
    # ---- 물가까지의 거리(4 m마다, 물이 -)
    k = 2
    x0, z0, x1, z1 = SHORE
    w, h = int((x1 - x0) / k), int((z1 - z0) / k)
    X, Z = np.meshgrid(x0 + (np.arange(w) + .5) * k, z0 + (np.arange(h) + .5) * k)
    H = G.height(X, Z)
    a = (H > 0).astype(np.uint8)
    dist = (cv2.distanceTransform(a, cv2.DIST_L2, 5) - cv2.distanceTransform(1 - a, cv2.DIST_L2, 5)) * k
    f = np.where(np.abs(H) < .5, H / .085 * .6 + dist * .4, dist)                       # (물가에서는 기울기로 더 곱게)
    f, H = (cv2.resize(q.astype(np.float32), (w // 2, h // 2), interpolation=cv2.INTER_AREA) for q in (f, H))
    np.stack([f, H], -1).astype(np.float16).tofile(f'{out}/shore.f16')                  # (물가까지의 거리, 땅의 높이)
    # ---- 가까운 땅의 높이(4 cm까지 맞게, 25 cm마다): 발이 딛고 총알이 닿는 땅
    K = 384
    q = (np.arange(K) + .5) / K
    X, Z = np.meshgrid(NEAR[0] + q * (NEAR[2] - NEAR[0]), NEAR[1] + q * (NEAR[3] - NEAR[1]))
    G.height(X, Z).astype(np.float16).tofile(f'{out}/hill.f16')
    log('물가의 거리', f.shape, float(f.min()), float(f.max()))
    # ---- 점으로
    blob, meshes = [], []
    lay, rg, mt, tn = (np.array([m[k] for m in S.mats]) for k in ('layer', 'rough', 'metal', 'tint'))

    def put(name, v, n, uv, col, cus, lit, **more):
        """점을 하나로 묶어 씀. cus: 표면과 종류(7비트), 거칠기, 쇠; lit: 하늘, 등, 되비친 조명탄, 바다 쪽이 트인 몫(0..255).

        둘 다 수 하나씩에 담습니다(24비트까지는 32비트 실수가 정확히 담음): 바이트 넷짜리 칸은 가벼운 렌더러(OpenGL)가 첫 바이트만 읽습니다."""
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
        log(f'  {name:22s} 점 {len(first):7d}  삼각형 {len(idx):7d}')

    def pack(e, z):
        """구운 빛 셋과 바다 쪽 몫 -> 0..255 넷. 하늘은 1.25까지, 등은 1.5까지, 되비친 것은 .5까지."""
        return np.clip(np.concatenate([np.sqrt(np.clip(e / [1.25, 1.5, .5], 0, 1)), z[..., None]], -1) * 255 + .5, 0, 255).astype(np.uint8)
    L = pack(e, z)
    for zi, zn in enumerate(zones):
        o = np.array(ROOT.get(zn, (0, 0, 0)))
        for l in (0, 1, 2, 3, 4):
            w = (T['z'] == zi) & (T['l'] == l)
            if not w.any():
                continue
            m = np.repeat(T['m'][w], 3)
            col = np.concatenate([np.round(tn[m] * 255), np.round(np.clip(T['s'][w].reshape(-1, 1), 0, 1) * 255)], 1)
            cus = np.stack([lay[m] * 8 + kind[m], np.round(np.clip(rg[m] / 1.5, 0, 1) * 255), np.round(mt[m] * 255)], 1)
            put(f'{zn}_{l}', (T['v'][w] - o).reshape(-1, 3), T['n'][w].reshape(-1, 3), T['t'][w].reshape(-1, 2), col, cus, L[w].reshape(-1, 4), zone=zn, lod=l)
    # 땅: 점마다 모래, 바위, 드러난 흙, 하늘이 트인 몫; 바다 쪽이 트인 몫은 그림 자리에
    sd, rk, dt = G.masks(gv[:, 0], gv[:, 2])
    far = np.hypot(gv[:, 0], gv[:, 2])
    E, Zs = np.ones((len(gv), 3)), np.ones(len(gv))
    w = far < 520
    E[w], Zs[w], _ = at(gv[w] + gn[w] * .12, gn[w], 48 if rough else 110, 12)
    col = np.clip(np.stack([sd, rk, dt, E[:, 0] / 1.25], 1) * 255 + .5, 0, 255).astype(np.uint8)
    u = gt.ravel()
    c = gv[gt].mean(1)
    fr = np.hypot(c[:, 0], c[:, 2])
    zz = np.zeros((len(gv), 4))
    uv = np.stack([Zs, np.zeros(len(gv))], 1)
    for nm, a, b in (('land_near', 0, 78), ('land_mid', 78, 330), ('land_far', 330, 1e9)):
        q = gt[(fr >= a) & (fr < b)].ravel()
        put(nm, gv[q], gn[q], uv[q], col[q], zz[q], zz[q], zone='land', lod=0)
    # 글씨와 자국
    if S.signs:
        q = np.array([s[0] for s in S.signs])
        nq = np.cross(q[:, 1] - q[:, 0], q[:, 3] - q[:, 0])
        nq /= np.linalg.norm(nq, axis=1)[:, None]
        E, Zs, _ = at(q.reshape(-1, 3) + np.repeat(nq, 4, 0) * .03, np.repeat(nq, 4, 0), 140, 12)
        r = np.array([signs.rect(s[1]) for s in S.signs])
        uv = np.stack([r[:, [0, 3]], r[:, [2, 3]], r[:, [2, 1]], r[:, [0, 1]]], 1)
        ix = np.array([0, 1, 2, 0, 2, 3])
        soft = np.array([s[1].startswith(signs.DECAL) for s in S.signs])
        n4, lit = np.repeat(nq[:, None], 4, 1), pack(E, Zs).reshape(-1, 4, 4).astype(float)
        for nm, w in (('signs', ~soft), ('marks', soft)):
            if w.any():
                g = lambda a: a[w][:, ix].reshape(-1, a.shape[-1])
                put(nm, g(q), g(n4), g(uv), np.full((w.sum() * 6, 4), 255.0), np.zeros((w.sum() * 6, 3)), g(lit), zone=nm, lod=0)
    if S.wires:
        q, uv = np.array([w[0] for w in S.wires]), np.array([w[1] for w in S.wires])
        nq = np.cross(q[:, 1] - q[:, 0], q[:, 3] - q[:, 0])
        nq /= np.linalg.norm(nq, axis=1)[:, None]
        n4 = np.repeat(nq[:, None], 4, 1)
        E, Zs, _ = at(q.reshape(-1, 3) + [0, .25, 0], np.tile([0, 1.0, 0], (len(q) * 4, 1)), 60, 12)
        lit = pack(E * .75, Zs).reshape(-1, 4, 4).astype(float)
        nr = np.hypot(q[:, 0, 0], q[:, 0, 2]) < 60
        for nm, w in (('wire', nr), ('wire_far', ~nr)):
            if w.any():
                g = lambda a: a[w][:, np.array([0, 1, 2, 0, 2, 3])].reshape(-1, a.shape[-1])
                put(nm, g(q), g(n4), g(uv), np.full((w.sum() * 6, 4), 255.0), np.zeros((w.sum() * 6, 3)), g(lit), zone=nm, lod=0)
    for n in ('tree0', 'tree1', 'tree2'):
        v, nn, uv, c = (LF[f'{n}_{q}'] for q in 'vntc')
        c = np.clip(c, 0, 1).reshape(-1, 4) * 255
        put(f'plant_{n}', v.reshape(-1, 3), nn.reshape(-1, 3), uv.reshape(-1, 2), c.round(), np.zeros((len(c), 3)), np.zeros((len(c), 4)), zone='plant', lod=0)
    # ---- 소품과 바위: 모양은 한 번씩, 놓인 자리마다 그 자리의 빛
    kinds = {}
    if S.props:
        c = np.array([o + R @ np.array([0, P[n]['box'][1][1] * .55, 0]) for n, R, o, _, _ in S.props])
        got = []
        w = np.array([np.abs(R @ np.diag((P[n]['box'][1] - P[n]['box'][0]) / 2)).sum(1) for n, R, o, _, _ in S.props])
        for v in ((0, 1.0, 0), (0, 0, 1.0), (0, 0, -1.0), (1.0, 0, 0), (-1.0, 0, 0)):         # 제 몸에 가리지 않게 몸 밖에서 잼
            q = c + np.array(v) * (w * np.abs(v)).sum(1)[:, None] * 1.12 + np.array(v) * .03
            q[:, 1] = np.maximum(q[:, 1], G.height(q[:, 0], q[:, 2]) + .1)
            got.append(at(q, np.tile(v, (len(c), 1)), 120, 12))
        for i, (n, R, o, l, z) in enumerate(S.props):
            up, side = got[0][0][i], np.mean([g[0][i] for g in got[1:]], 0)
            op = max(got[0][1][i], got[2][1][i])
            kinds.setdefault(n, []).append(dict(m=[round(float(x), 4) for x in np.concatenate([R.T.ravel(), o])], up=[round(float(x), 3) for x in up], side=[round(float(x), 3) for x in side], sea=round(float(op), 3), zone=z))
        from get import field
        shade_self = field('build').shade_self
        for n in [m for k in kinds for m in (k, k + '_far') if m in P]:                       # (바위는 멀리서 볼 성긴 것도, 제 바로 뒤에)
            q = P[n]
            a = shade_self(q['v'], q['n'])
            k = np.zeros((len(a), 4))
            put(f'prop_{n}', q['v'].reshape(-1, 3), q['n'].reshape(-1, 3), q['uv'].reshape(-1, 2), np.stack([np.full(len(a), 255)] * 3 + [a * 255], 1).round(), k[:, :3], k, zone='prop', lod=0, box=q['box'].tolist())
    # ---- 풀: 마른 풀 포기(자리, 돌림, 크기, 하늘이 트인 몫)
    rng = np.random.default_rng(4)
    n = 60000
    x, zz = rng.uniform(-60, 62, n), rng.uniform(-34, 52, n)
    s, r, o = G.masks(x, zz)
    i, j = np.clip(((x - NEAR[0]) / (NEAR[2] - NEAR[0]) * near.shape[1]).astype(int), 0, near.shape[1] - 1), np.clip(((zz - NEAR[1]) / (NEAR[3] - NEAR[1]) * near.shape[0]).astype(int), 0, near.shape[0] - 1)
    inn = (x > NEAR[0]) & (x < NEAR[2]) & (zz < NEAR[3])
    o = np.where(inn, np.maximum(o * .3, near[j, i, 3]), o * .3)
    d = (1 - s) * (1 - r) * (1 - np.clip(o * 1.3, 0, 1)) * ramp(.32, .62, fbm(x, zz, 7, 3, 31))
    edge = G.flat(x, zz)[0]
    d = d * np.where(edge < -1.2, .42, 1.0) * np.where(np.hypot(x, zz) > 46, .35, 1)       # (진지 안은 밟혀서 성김)
    ok = rng.random(n) < d
    bx = np.array([b[:6] for b in S.boxes]) if S.boxes else np.zeros((0, 6))
    for b in bx[(bx[:, 1] < TOP + .5) & (bx[:, 4] > TOP - .5)]:
        ok &= ~((x > b[0] - .1) & (x < b[3] + .1) & (zz > b[2] - .1) & (zz < b[5] + .1))
    x, zz = x[ok], zz[ok]
    y = G.height(x, zz)
    up = np.where(inn[ok], near[j[ok], i[ok], 0] * 1.25, 1.0)
    grass = np.stack([x, y - .02, zz, rng.uniform(0, 6.283, len(x)), rng.uniform(.55, 1.25, len(x)) * np.where(edge[ok] < -1.2, .72, 1.1), up], 1).astype(np.float32)
    log('풀 포기', len(grass))
    far = np.array(S.far, np.float32).reshape(-1, 5)
    tr = np.array([(x, float(G.height(x, z)) - .06, z, h, k) for x, z, h, k in S.trees], np.float32).reshape(-1, 5)
    info = dict(meshes=meshes, props=kinds, boxes=[[round(float(x), 3) for x in b[:6]] + [b[6]] for b in S.boxes], guns=GUNS, pad=PAD, top=TOP, block=BLOCK, near=NEAR, shore=SHORE, shore_px=list(f.shape[::-1]), hill_px=K,
                pods=S.pods, grass=len(grass), far=len(far), trees=len(tr))
    json.dump(dict(boxes=info['boxes']), open(f'{work}/boxes.json', 'w'))
    js = json.dumps(info, ensure_ascii=False).encode()
    with open(f'{out}/coast.bin', 'wb') as g:
        g.write(b'CST1' + struct.pack('<I', len(js)) + js)
        for b in blob + [grass.tobytes(), far.tobytes(), tr.tobytes()]:
            g.write(b)
    log('coast.bin', os.path.getsize(f'{out}/coast.bin') // 1024, 'KB')


def seg(X, Z, ax, az, bx, bz):
    d = np.array([bx - ax, bz - az], float)
    t = np.clip(((X - ax) * d[0] + (Z - az) * d[1]) / max(d @ d, 1e-9), 0, 1)
    return np.hypot(X - ax - d[0] * t, Z - az - d[1] * t)


def save(path, a):
    """손실 없이. exact: 넷째 칸이 0인 데의 앞 세 칸도 그대로."""
    from PIL import Image
    Image.fromarray(a, 'RGBA').save(path, lossless=True, exact=True, quality=100, method=5)


if __name__ == '__main__':
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    main(a[0], a[1], a[2].split(',') if len(a) > 2 else None, '--rough' in sys.argv)
