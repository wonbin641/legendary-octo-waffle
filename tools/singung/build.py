"""신궁(발사대, 곁의 예비 발사관과 상자, 날아가는 탄)을 게임 메시로 만듭니다: 보이지 않는 면 걷기, 펼치기, 그늘과 닳은 모서리 굽기, 때, 멀리서 쓸 단계.

python build.py <일터> [mesh|uv|bake|paint|pack ...]   (일터에 중간 결과를 두고 단계마다 이어 감. 아무것도 안 적으면 모두)
굽는 일은 발칸의 것(../vulcan/build.py)을 그대로 쓰고, 여기서는 자세와 보는 자리, 재질의 차례, 게임으로 넘기는 표만 정합니다."""
import importlib.util
import json
import os
import struct
import sys
import numpy as np
from form import *
import rig                                   # (발칸의 것보다 먼저: 뒤에 부르는 mesh와 bake가 이것을 씀)
import dirt
import labels
import launcher
import mesh

_s = importlib.util.spec_from_file_location('vulcan_build', os.path.join(HERE, '..', 'vulcan', 'build.py'))
vb = importlib.util.module_from_spec(_s)
sys.modules['vulcan_build'] = vb
_s.loader.exec_module(vb)
say = vb.say

SIZE = 2048
MATS = ['paint', 'cast', 'weld', 'steel', 'steel_dark', 'black', 'rubber', 'lens', 'window', 'red', 'green', 'strap', 'crate', 'vinyl', 'label', 'round', 'white', 'yellow', 'flame']
FAR = (0.0012, 0.0045, 0.0150)
SHADE = 0.0028
mesh.UNDER = (-0.92, -0.92)                  # 들린 발사관과 조준기는 밑에서도 봄


def gather(parts=None):
    from kit import Bag
    b = Bag()
    launcher.build(b)
    labels.build(b)
    for it in b.items:
        assert it['mat'] in MATS, it['mat']
    return b.items


def poses():
    """면이 보일 수 있는 자세들(첫째는 쉬는 자세). 그늘은 그 면이 처음 보이는 자세에서 굽습니다."""
    return [rig.pose(), rig.pose(turn=120, elev=64), rig.pose(turn=-60, elev=-9), rig.pose(elev=30)]


def eyes(n, seed=0.0):
    """둘러보는 자리와 보는 곳: 0.7 m부터 4 m까지 여러 높이에서, 그리고 볼거리마다 가까이에서."""
    out = []
    for i in range(n):
        a, q = i * 2.399963 + seed, (i * 0.7548777 + seed) % 1
        r = 0.9 + 3.0 * ((i * 0.5698403 + seed) % 1) ** 1.5
        out.append((np.array([np.sin(a) * r, 0.15 + 2.3 * q, np.cos(a) * r]), np.array([0.0, 0.15 + 1.1 * ((i * 0.3819660) % 1), 0.45 * np.cos(a * 1.7)])))
    near = [(EYE, 0.45), (GRIPS[0], 0.45), (GRIPS[1], 0.45), (SEAT, 0.6), ((0, 0.10, 0), 0.7), ((TX, TY, 0.6), 0.6), ((TX, TY, -0.75), 0.6), (PV, 0.5), ((-1.1, 0.2, 0), 0.9), ((-1.1, 0.12, -1.24), 0.8), ((0, 0.9, 0), 0.5)]
    D = mesh.sphere_dirs(97, seed)
    for k, (c, r) in enumerate(near):
        for i in range(max(3, n // 12)):
            v = D[(i * 31 + k * 7) % 97]
            e = np.array(c, float) + v * r * (0.7 + 0.8 * ((i * 0.618) % 1))
            e[1] = max(e[1], 0.10)
            out.append((e, np.array(c, float) + D[(i * 17 + k * 5) % 97] * 0.10))
    return out


def weight(lo, hi):
    """조각마다 그림을 얼마나 촘촘히(1이 보통): 얼굴 앞의 것은 촘촘히, 곁에 놓인 것은 성기게."""
    c = (lo + hi) / 2
    if c[0] < -0.8:
        return 0.62
    d = np.linalg.norm(np.maximum(np.maximum(lo - EYE, EYE - hi), 0))
    return float(np.interp(d, [0.15, 0.5, 1.2], [1.35, 1.10, 0.85]))


mesh.gather, mesh.eyes = gather, eyes
vb.EYE, vb.MATS, vb.poses, vb.weight, vb.SIZE, vb.FAR = np.array(EYE, float), MATS, poses, weight, SIZE, FAR


# ================================================================ 5. 게임 메시
def packed(P, N, U, col, code, l0, lods):
    """점 차례를 쓰는 차례로 고쳐 바이트로."""
    n = len(P)
    l0 = vb.order(l0.astype(np.uint32), n)
    use = np.full(n, -1, np.int64)
    first = np.unique(l0, return_index=True)
    o = first[0][np.argsort(first[1])]
    use[o] = np.arange(len(o))
    lods = [vb.order(use[x].astype(np.uint32), len(o)).astype(np.int32) for x in lods]
    turned = lambda x: np.asarray(x).reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()
    out = struct.pack('<III', len(o), len(l0), len(lods)) + P[o].astype('<f4').tobytes() + N[o].astype('<f4').tobytes() + U[o].astype('<f4').tobytes()
    out += (np.clip(col[o], 0, 1) * 255 + 0.5).astype(np.uint8).tobytes() + code[o].astype('<f4').tobytes() + turned(use[l0])
    for e, x in zip(FAR, lods):
        out += struct.pack('<fI', e, len(x)) + turned(x)
    return out, len(o)


def shadow(co, tri, code, err):
    sh = vb.slim(tri.reshape(-1).astype(np.uint32), co.astype(np.float32), np.zeros((len(co), 1), np.float32), [0.0], err)
    a, i = np.unique(sh, return_inverse=True)
    i = vb.order(i.reshape(-1).astype(np.uint32), len(a)).astype(np.int32)
    say('그림자 삼각형', len(i) // 3)
    return struct.pack('<II', len(a), len(i)) + co[a].astype('<f4').tobytes() + code[a].astype('<f4').tobytes() + i.reshape(-1, 3)[:, ::-1].astype('<i4').tobytes()


def step_pack(D):
    import bake
    m, q = dict(np.load(D + '/mesh.npz')), dict(np.load(D + '/uv.npz'))
    co, tri, piece, nor, lab = m['co'], m['tri'], m['piece'], m['nor'], q['lab']
    uv = np.zeros((len(tri), 3, 2))
    c = q['px'][q['inv']] / SIZE
    f = m['flip'][piece[~lab]]
    c[f] = c[f][:, ::-1]
    uv[~lab] = c
    uv[lab] = m['uvl'][tri[lab]]
    key = np.column_stack([tri.reshape(-1), np.round(nor.reshape(-1, 3) * 500).astype(np.int64), np.round(uv.reshape(-1, 2) * SIZE * 32).astype(np.int64)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    vi, vp = tri.reshape(-1)[at], np.repeat(piece, 3)[at]
    P, N, U = co[vi].copy(), nor.reshape(-1, 3)[at].astype(float), uv.reshape(-1, 2)[at]
    N /= np.linalg.norm(N, axis=1)[:, None]
    # 여럿이 나눠 쓰는 조각과 이름표는 그늘과 때를 점마다
    col = np.tile(np.array([1.0, 0.5, 0.0, 0.5]), (len(P), 1))
    own = m['vao'][vp] | m['label'][vp]
    pose = np.full(len(P), 99)
    np.minimum.at(pose, idx, np.repeat(m['first'], 3))
    items = [dict(p=type('P', (), dict(co=co[m['start'][i]:m['start'][i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
    ps, rest = poses(), rig.pose()
    cos = [mesh.posed(dict(co=co), items, o, rest) for o in ps]
    Pp, Np = P.copy(), N.copy()
    bn = m['bone'][vp]
    for j in range(1, len(ps)):
        for b in np.unique(bn[pose == j]):
            s = (pose == j) & (bn == b)
            M = ps[j][rig.NAMES[b]]
            Pp[s], Np[s] = P[s] @ M[:3, :3].T + M[:3, 3], N[s] @ M[:3, :3].T
    rng = np.random.default_rng(2)
    a = bake.ao(cos, vb.shading(m), pose[own], Pp[own], Np[own], rng.random((int(own.sum()), 2)), 48)
    a = np.where(m['label'][vp[own], None], np.maximum(a, 0.35), a)
    d, o = dirt.dust(P[own], N[own], a[:, 1], bn[own], pose[own]), dirt.oil(P[own], N[own], a[:, 1], bn[own])
    col[own, 0] = a[:, 0] * (0.55 + 0.45 * a[:, 1])
    col[own, 1] = np.clip(0.5 + 0.5 * d * (1 - o) - 0.5 * o, 0, 1)
    col[own, 2] = dirt.hand(P[own], N[own], bn[own], m['mat'][vp[own]], MATS)
    col[:, 3] = rng.random(len(m['start']))[vp]
    code = (bn + 64 * m['mat'][vp]).astype(np.float32)
    A = np.column_stack([nor.reshape(-1, 3)[at], U, col[:, :3]]).astype(np.float32)
    wt = [0.003] * 3 + [1.2] * 2 + [0.002] * 3
    R32 = co[vi].astype(np.float32)
    l0 = vb.slim(idx, R32, A, wt, 0.00022)
    only = np.ones(len(P), bool)              # 틈으로만 보이는 면만 쓰는 점: 가장 먼 단계에서는 뺌
    only[idx.reshape(-1, 3)[~m['near']]] = False
    lods = [vb.slim(l0[np.repeat(~only[l0.reshape(-1, 3)].any(1), 3)] if e == FAR[-1] else l0, R32, A, wt, e) for e in FAR]
    say('단계', len(l0) // 3, [len(x) // 3 for x in lods])
    body, n = packed(P, N, U, col, code, l0, lods)
    vb_ = np.repeat(np.arange(len(m['start']) - 1), np.diff(m['start']))
    shade = shadow(co, tri[~lab], m['bone'][vb_].astype(np.float32), SHADE)
    # 날아가는 탄: 작은 메시 하나, 그늘은 점마다
    from kit import Bag
    b = Bag()
    launcher.missile(b, 'base')
    g = mesh.triangulate(b.items)
    if mesh.orient(b.items, g):
        g = mesh.triangulate(b.items)
    key = np.column_stack([g['tri'].reshape(-1), np.round(g['nor'].reshape(-1, 3) * 500).astype(np.int64)])
    _, at, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    idx = idx.reshape(-1).astype(np.uint32)
    P, N = g['co'][g['tri'].reshape(-1)[at]], g['nor'].reshape(-1, 3)[at].astype(float)
    N /= np.linalg.norm(N, axis=1)[:, None]
    mt = np.array([MATS.index(i['mat']) for i in b.items])[np.repeat(g['piece'], 3)[at]]
    v = bake.ao([g['co']], g['tri'], np.zeros(len(P), int), P, N, rng.random((len(P), 2)), 64)
    col = np.column_stack([v[:, 0] * (0.55 + 0.45 * v[:, 1]), np.full(len(P), 0.5), np.zeros(len(P)), np.full(len(P), 0.5)])
    A = np.column_stack([N, col[:, :3], mt * 0.1]).astype(np.float32)
    r0 = vb.slim(idx, P.astype(np.float32), A, [0.003] * 3 + [0.002] * 3 + [0.05], 0.0001)
    round_, k = packed(P, N, np.full((len(P), 2), -1.0), col, 64.0 * mt, r0, [vb.slim(r0, P.astype(np.float32), A, [0.003] * 3 + [0.002] * 3 + [0.05], e) for e in FAR])
    rs = shadow(g['co'], g['tri'], np.zeros(len(g['co'])), 0.001)
    say('게임 점', n, '탄', k)
    row = lambda M: [float(x) for x in np.asarray(M)[:3].reshape(-1)]
    ref = [dict(turn=0.0, elev=0.0, kick=0.0, out=0.0), dict(turn=37.0, elev=52.5, kick=0.02, out=0.0), dict(turn=-140.0, elev=-8.0, kick=0.0, out=0.4), dict(turn=75.0, elev=65.0, kick=0.01, out=0.0)]
    lo, hi = np.full(3, 9.0), np.full(3, -9.0)
    for t_ in range(0, 360, 30):
        for e in (-10, 30, 65):
            w = mesh.posed(dict(co=co), items, rig.pose(turn=t_, elev=e), rest)
            lo, hi = np.minimum(lo, w.min(0)), np.maximum(hi, w.max(0))
    vec = lambda x: [float(y) for y in x]
    info = dict(names=rig.NAMES, mats=MATS, pivot=vec(PV), limits=vec(ELEV), eye=vec(EYE), seat=vec(SEAT), axis=[TX, TY, Z0, Z1], ref=[dict(at=r, rows=sum((row(rig.pose(**r)[n]) for n in rig.NAMES), [])) for r in ref], box=[vec(lo), vec(hi)])
    js = json.dumps(info).encode()
    with open(D + '/singung.bin', 'wb') as fo:
        fo.write(b'SGN1' + struct.pack('<I', len(js)) + js + body + shade + round_ + rs)
    say('파일 %.1f MB' % (os.path.getsize(D + '/singung.bin') / 1e6))


if __name__ == '__main__':
    D = sys.argv[1]
    os.makedirs(D, exist_ok=True)
    for s in sys.argv[2:] or ('mesh', 'uv', 'bake', 'paint', 'pack'):
        (step_pack if s == 'pack' else getattr(vb, 'step_' + s))(D)
        say(s, '끝')
