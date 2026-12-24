"""두 군인의 움직임을 미리 풀어 표로 만듭니다: python moves.py [gunner] [helper]  -> WORK/<사람>_moves.npz (people.py의 pack이 메시에 넣음)

표마다 (차례, 뼈 45, 3, 4): 메시가 쉬는 자리에서 그 자세로 옮겨 가는 행렬. 게임은 이웃한 둘 사이를 잇기만 합니다(soldierart.gd).
  사수    aim     발사관을 ELEVS만큼 든 자세마다: 두 손은 손잡이에, 오른눈은 접안부에, 발은 땅에
          breath  그 자세에서 숨을 들이쉰 것(손과 눈과 발은 그대로)
          up      눈을 떼고 조준기 너머로 하늘을 둘러보는 것
          flinch  쏘는 순간 움찔한 것(E0에서)
  관측병  radio   발사관의 각마다: 오른손은 사수의 어깨에, 왼손의 무전기는 입에
          glance  무전기를 댄 채 고개를 돌린 것(YAWS x PITCHES, E0에서)
          clip    무전기를 주머니에 꽂고 가슴의 쌍안경을 눈까지 드는 동작(STEP초마다), 끝이 look
          look    쌍안경으로 둘러보는 것(LYAWS x LPITCHES)
          breath, breath2, flinch, flinch2  숨을 들이쉰 것과 움찔한 것(무전기, 쌍안경)"""
import multiprocessing as mp
import os
import sys
import time
import numpy as np
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation as Ro
import form
import man
import poses
import hands
from man import rot
from poses import AT, E0, N, PARTS, REG, unit

ELEVS = np.arange(-10.0, 65.1, 5.0)
YAWS, PITCHES = np.array([-45.0, -22.5, 0.0, 22.5, 45.0]), np.array([-20.0, 5.0, 30.0, 55.0])
LYAWS, LPITCHES = np.array([-45.0, -22.5, 0.0, 22.5, 45.0]), np.array([-5.0, 15.0, 35.0, 55.0])
STEP, LONG = 1 / 24, 2.125                   # clip: 한 걸음과 길이(초)
import people                                # (뼈의 이름과 차례)
BONES = people.BONES
ARMS = [n for n, _ in PARTS if n.split('.')[0] in ('clav', 'arm', 'elbow', 'roll', 'wrist')]


class Quick(poses.Poser):
    """셈에 쓰는 뼈만 돌리는 자세 풀이(손가락과 얼굴의 뼈는 뺌)."""

    def __init__(s, who):
        super().__init__(who)
        need = set()
        for b in [x for x in BONES[:-2]] + ['shoulder01.L', 'shoulder01.R']:
            k = s.m.i[b]
            while k >= 0:
                need.add(k)
                k = s.m.up[k]
        s.need = sorted(need)

    def G(s, p):
        t, H, up, B = s.turns(p), s.m.H, s.m.up, s.m.B
        G = np.zeros((len(B), 4, 4))
        root = np.eye(4)
        root[:3, 3] = p[AT['move']]
        for k in s.need:
            P = G[up[k]] if up[k] >= 0 else root
            R = t.get(B[k])
            if R is None:
                G[k] = P
            else:
                G[k, :3, :3] = P[:3, :3] @ R
                G[k, :3, 3] = P[:3, 3] + P[:3, :3] @ (H[k] - R @ H[k])
                G[k, 3, 3] = 1
        return G


def kept(ps, G, extra=None):
    """남길 뼈 45개의 행렬. extra: {'radio': 4x4, 'bino': 4x4}."""
    o = np.tile(np.eye(4), (len(BONES), 1, 1))
    for i, b in enumerate(BONES[:-2]):
        o[i] = G[ps.m.i[b]]
    if extra:
        o[-2], o[-1] = extra['radio'], extra['bino']
    return o


def held(G, i, M, w=(12.0, 0.6)):
    """뼈 i가 행렬 M의 자리에 있게(그 뼈의 손마디 쪽 점과 방향)."""
    c, W = M
    return [(G[i][:3, :3] @ c + G[i][:3, 3] - W[:3, :3] @ c - W[:3, 3]) * w[0], (G[i][:3, :3] - W[:3, :3]).ravel() * w[1]]


def settle(ps, p0, res, free=None, reg=None, rest=None, it=30):
    """free에 든 이름의 값만 움직여 res를 맞춤."""
    k = np.zeros(N, bool)
    for n, _ in PARTS:
        if free is None or n in free or n.split('.')[0] in free:
            k[AT[n]] = True
    w = np.zeros(N)
    for n, _ in PARTS:
        w[AT[n]] = {**REG, **(reg or {})}[n.split('.')[0]]
    r0 = p0 if rest is None else rest
    p = p0.copy()

    def f(x):
        p[k] = x
        return np.concatenate([np.concatenate([np.atleast_1d(a) for a in res(ps.G(p))]), (x - r0[k]) * w[k] * 0.12])
    o = least_squares(f, p0[k], max_nfev=it, ftol=1e-6, xtol=1e-6)
    p[k] = o.x
    return p.copy()


def swell(ps, G, k=0.022):
    """숨을 들이쉰 가슴: 윗몸의 뼈를 앞뒤와 옆으로 조금 부풀림."""
    G = G.copy()
    for b, q in (('spine03', 0.5), ('spine02', 1.0), ('spine01', 0.8)):
        i = ps.m.i[b]
        c = ps.m.H[i] + [0, 0.03, 0.045]
        S = np.eye(4)
        S[:3, :3] = np.diag([1 + k * q * 0.6, 1.0, 1 + k * q * 1.25])
        S[:3, 3] = c - S[:3, :3] @ c
        G[i] = G[i] @ S
    return G


KNUCK = {}


def knuckles(ps, e):
    h = ps.h[e]
    return (h['finger3-1'] + h['finger4-1']) / 2


def fix(ps, G, bones, w=(12.0, 0.6)):
    """지금 자리에 붙들 것들: 손과 머리."""
    M = []
    for b in bones:
        i = ps.m.i[b]
        c = knuckles(ps, b[-2:]) if b[:5] == 'wrist' else ps.m.H[ps.m.i['eye.R']] if b == 'head' else ps.m.H[i]
        M.append((i, (c, G[i].copy())))
    return lambda G2: sum((held(G2, i, m, w) for i, m in M), [])


# ================================================================ 사수
def gunner_one(e):
    ps = Quick('gunner')
    p0 = np.load(poses.path('aim'))['p']
    G0, R0 = ps.G(p0), poses.lift(form.EYE, E0)[1]
    _, p, _ = poses.aim(e, p0, ps, {s: R0.T @ ps.hand(G0, s)[2] for s in ('.L', '.R')})
    G = ps.G(p)
    eye, R = poses.lift(form.EYE, e)
    miss = [np.linalg.norm(ps.eye(G, '.R')[0] - (eye - R @ [0, 0, 0.0165]))]
    for s, g in (('.L', 0), ('.R', 1)):
        k, a, n, f = ps.hand(G, s)
        miss.append(np.linalg.norm(k + n * poses.PALM[0] + f * poses.PALM[1] - poses.lift(form.GRIPS[g], e)[0]))
    T = lambda G2, R2, w: (np.linalg.inv(np.vstack([np.c_[R2, form.PV - R2 @ form.PV], [0, 0, 0, 1]])) @ G2[ps.m.i[w]])
    miss += [np.linalg.norm((T(G, R, 'wrist' + s) - T(G0, R0, 'wrist' + s))[:3, :3] @ ps.m.H[ps.m.i['wrist' + s]] + (T(G, R, 'wrist' + s) - T(G0, R0, 'wrist' + s))[:3, 3]) for s in ('.L', '.R')]
    miss += [np.linalg.norm(ps.at(G, 'foot' + s) - (poses.FEET[s] + [0, ps.m.H[ps.m.i['foot' + s]][1] + poses.SOLE, 0])) for s in ('.L', '.R')]
    touch = poses.clear(ps, p, e)[0]
    # 숨: 손, 눈, 발은 그대로
    q = p.copy()
    q[AT['high']] += [-0.020, 0, 0]
    q[AT['clav.L']] += [0, 0, 0.030]
    q[AT['clav.R']] += [0, 0, -0.030]
    b = settle(ps, q, fix(ps, G, ['wrist.L', 'wrist.R', 'head'], (30.0, 1.5)), ['arm', 'elbow', 'roll', 'wrist', 'neck', 'head'])
    # 눈을 떼고 너머를 봄: 머리가 왼쪽 위로, 허리가 펴짐
    look = R @ np.array([0, 0, 1.0])
    look = unit(look * [1, 0.85, 1] + [0.10, 0.10, 0])
    h = fix(ps, G, ['wrist.L', 'wrist.R'], (14.0, 0.7))
    goal = eye - R @ [0, 0, 0.0165] + np.array([0.052, 0.040, -0.035]) + R @ np.array([0, 0.045, 0])
    c0 = ps.at(G, 'root')

    def res(G2):
        q, f, u = ps.eye(G2, '.R')
        return h(G2) + [(q - goal) * 7, (f - look) * 0.6, (u @ np.array([1.0, 0, 0])) * 0.4, (ps.at(G2, 'root') - c0) * 14]
    up = settle(ps, p, res, ['low', 'high', 'neck', 'head'] + ARMS, dict(low=0.5, high=0.5))
    return e, p, b, up, np.array(miss) * 1000, touch * 1000


def gunner():
    t = time.time()
    with mp.get_context('fork').Pool(4) as pool:
        L = sorted(pool.imap_unordered(gunner_one, ELEVS), key=lambda x: x[0])
    ps = Quick('gunner')
    for e, p, b, up, miss, touch in L:
        print('%5.0f도  눈 %.1f  손 %.1f %.1f  손목 %.1f %.1f  발 %.1f %.1f mm  발사관까지 %.0f mm' % (e, *miss, touch))
    f = np.load(poses.path('aim'))
    fingers = {str(b): r for b, r in zip(f['fn'], f['fr'])}
    del fingers                              # (손가락은 메시의 쉬는 자리에 이미 들어 있음)
    A = np.array([kept(ps, ps.G(p)) for _, p, *_ in L])
    B = np.array([kept(ps, swell(ps, ps.G(b))) for _, _, b, *_ in L])
    U = np.array([kept(ps, ps.G(u)) for _, _, _, u, *_ in L])
    # 움찔: 어깨가 솟고 고개를 움츠리며 뒤로 밀림
    p = f['p'].copy()
    G = ps.G(p)
    q = p.copy()
    q[AT['clav.L']] += [0, 0, 0.16]
    q[AT['clav.R']] += [0, 0, -0.16]
    q[AT['neck']] += [0.10, 0, 0]
    q[AT['head']] += [0.10, 0.05, 0]
    q[AT['low']] += [-0.05, 0, 0]
    q = settle(ps, q, fix(ps, G, ['wrist.L', 'wrist.R'], (20.0, 1.0)), ['arm', 'elbow', 'roll', 'wrist'])
    F = np.array([kept(ps, G), kept(ps, ps.G(q))])
    save('gunner', aim=A, breath=B, up=U, flinch=F, elevs=ELEVS)
    print('사수 %.0f초' % (time.time() - t))
    return L


# ================================================================ 관측병
def rel(A, B):
    return np.linalg.inv(A) @ B


def mix(A, B, k):
    """두 자리 사이(4x4): 옮김은 곧게, 돌림은 고르게."""
    M = np.eye(4)
    M[:3, 3] = A[:3, 3] * (1 - k) + B[:3, 3] * k
    r = Ro.from_matrix(A[:3, :3].T @ B[:3, :3]).as_rotvec() * k
    M[:3, :3] = A[:3, :3] @ Ro.from_rotvec(r).as_matrix()
    return M


sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))


class Helper:
    def __init__(s):
        import gear
        s.ps = Quick('helper')
        s.pr, s.pl = np.load(poses.path('radio'))['p'], np.load(poses.path('look'))['p']
        s.Gr, s.Gl = s.ps.G(s.pr), s.ps.G(s.pl)
        i = s.ps.m.i
        s.wl, s.wr, s.hd, s.sp = i['wrist.L'], i['wrist.R'], i['head'], i['spine02']
        f = os.path.join(form.WORK, 'helper_frames.npz')
        if not os.path.exists(f):
            a, b = gear.Dress('radio'), gear.Dress('look')
            for x in (a, b):
                gear.vest(x)                 # (주머니와 쌍안경은 조끼 위에 놓임)
            a, b = gear.frames(a), gear.frames(b)
            np.savez(f, **{'r_' + k: v for k, v in a.items()}, **{'l_' + k: v for k, v in b.items()})
        z = np.load(f)
        s.radio, s.bino = z['r_radio'], z['l_bino']
        s.RL = rel(s.Gr[s.wl], z['r_radio'])          # 왼손에 든 무전기
        s.RH = rel(s.Gr[s.hd], z['r_radio'])          # 입 앞의 무전기(머리의 틀에서)
        s.BR, s.BL, s.BH = rel(s.Gl[s.wr], s.bino), rel(s.Gl[s.wl], s.bino), rel(s.Gl[s.hd], s.bino)
        s.C = [rel(s.Gr[s.sp], z['r_chest']), rel(s.Gl[s.sp], z['l_chest'])]     # 가슴에 걸린 쌍안경, 주머니의 무전기(가슴의 틀에서)
        s.S = [rel(s.Gr[s.sp], z['r_stow']), rel(s.Gl[s.sp], z['l_stow'])]
        s.cl, s.cr = knuckles(s.ps, '.L'), knuckles(s.ps, '.R')
        s.lower = [n for n, _ in PARTS if n.split('.')[0] in ('hip', 'knee', 'foot')]

    def extra(s, G, radio=None, bino=None, k=0.0):
        return dict(radio=G[s.sp] @ mix(s.S[0], s.S[1], k) if radio is None else radio, bino=G[s.sp] @ mix(s.C[0], s.C[1], k) if bino is None else bino)

    def upright(s, G, to=(-0.03, 1.0, 0.05), w=0.8):
        return [(G[s.ps.m.i['spine01']][:3, :3] @ np.array([0, 1.0, 0]) - unit(to)) * w]


H = None


def helper_job(a):
    global H
    if H is None:
        H = Helper()
    return a, globals()['h_' + a[0]](*a[1:])


def h_radio(e):
    """발사관의 각마다: 사수의 어깨가 조금씩 다른 곳에 있음."""
    g = Quick('gunner')
    z = np.load(os.path.join(form.WORK, 'gunner_p.npz'))
    p = z['p'][np.argmin(np.abs(z['e'] - e))]
    d = poses.shoulder((g, p)) - poses.shoulder((g, np.load(poses.path('aim'))['p']))
    s, ps = H, H.ps
    W = s.Gr[s.wr].copy()
    W[:3, 3] += d
    keep = fix(ps, s.Gr, ['wrist.L', 'head'], (20.0, 1.0))
    q = settle(ps, s.pr, lambda G: keep(G) + held(G, s.wr, (s.cr, W), (16.0, 0.45)), ['high'] + ARMS + ['neck', 'head'])
    G = ps.G(q)
    return kept(ps, G, s.extra(G, radio=G[s.wl] @ s.RL)), np.linalg.norm(G[s.wr][:3, :3] @ s.cr + G[s.wr][:3, 3] - W[:3, :3] @ s.cr - W[:3, 3]) * 1000


def turned(G0, hd, ps, yaw, pitch):
    """머리가 yaw(왼쪽 +), pitch(위 +)를 볼 때의 돌림(온 세상)."""
    a = np.arctan2(*(G0[hd][:3, :3] @ np.array([0, 0, 1.0]))[[0, 2]])
    return man.rot(np.array([0, 1.0, 0]) * (np.radians(yaw) + poses.YAW)) @ man.rot(np.array([-1.0, 0, 0]) * np.radians(pitch))


def h_glance(yaw, pitch):
    """무전기를 댄 채 고개를 돌림. 오른손은 사수의 어깨에 그대로."""
    s, ps = H, H.ps
    R = turned(s.Gr, s.hd, ps, yaw, pitch)
    keep = fix(ps, s.Gr, ['wrist.R'], (16.0, 0.8))
    rest = s.pr.copy()
    y, x = np.radians(yaw), -np.radians(pitch - 8.0)
    rest[AT['high']] += [x * 0.10, y * 0.24, 0]
    rest[AT['low']] += [x * 0.04, y * 0.06, 0]
    rest[AT['neck']] += [x * 0.36, y * 0.30, 0]
    rest[AT['head']] += [x * 0.50, y * 0.40, 0]

    def res(G):
        o = keep(G) + [(G[s.hd][:3, :3] - R).ravel() * 0.8]
        return o + held(G, s.wl, (s.cl, G[s.hd] @ s.RH @ np.linalg.inv(s.RL)), (14.0, 0.5))
    q = settle(ps, rest, res, ['low', 'high', 'neck', 'head'] + ARMS, rest=rest)
    G = ps.G(q)
    return kept(ps, G, s.extra(G, radio=G[s.wl] @ s.RL)), np.linalg.norm((G[s.hd] @ s.RH)[:3, 3] - (G[s.wl] @ s.RL)[:3, 3]) * 1000


def h_look(yaw, pitch):
    """쌍안경을 눈에 댄 채 둘러봄: 윗몸이 함께 돌고 젖혀짐."""
    s, ps = H, H.ps
    R = turned(s.Gl, s.hd, ps, yaw, pitch)
    rest = s.pl.copy()
    y, x = np.radians(yaw), -np.radians(pitch - 17.0)
    rest[AT['low']] += [x * 0.13, y * 0.16, 0]
    rest[AT['high']] += [x * 0.17, y * 0.34, 0]
    rest[AT['neck']] += [x * 0.32, y * 0.22, 0]
    rest[AT['head']] += [x * 0.38, y * 0.28, 0]

    def res(G):
        B = G[s.hd] @ s.BH
        return [(G[s.hd][:3, :3] - R).ravel() * 0.9] + held(G, s.wl, (s.cl, B @ np.linalg.inv(s.BL)), (14.0, 0.7)) + held(G, s.wr, (s.cr, B @ np.linalg.inv(s.BR)), (14.0, 0.7))
    q = settle(ps, rest, res, ['low', 'high', 'neck', 'head'] + ARMS, rest=rest)
    G = ps.G(q)
    B = G[s.hd] @ s.BH
    return kept(ps, G, s.extra(G, bino=B, k=1.0)), max(np.linalg.norm((G[w] @ b)[:3, 3] - B[:3, 3]) for w, b in ((s.wl, s.BL), (s.wr, s.BR))) * 1000


def h_breath(k):
    s, ps = H, H.ps
    p, G0 = (s.pr, s.Gr) if k == 0 else (s.pl, s.Gl)
    q = p.copy()
    q[AT['high']] += [-0.022, 0, 0]
    q[AT['clav.L']] += [0, 0, 0.034]
    q[AT['clav.R']] += [0, 0, -0.034]
    if k == 0:                               # (어깨에 얹은 손은 그대로, 무전기는 머리와 함께 조금 오르내림)
        keep = fix(ps, G0, ['wrist.R'], (20.0, 1.0))
        res = lambda G: keep(G) + held(G, s.wl, (s.cl, G[s.hd] @ s.RH @ np.linalg.inv(s.RL)), (20.0, 1.0)) + [(G[s.hd][:3, :3] - G0[s.hd][:3, :3]).ravel()]
    else:
        res = lambda G: held(G, s.wl, (s.cl, G[s.hd] @ s.BH @ np.linalg.inv(s.BL)), (20.0, 1.0)) + held(G, s.wr, (s.cr, G[s.hd] @ s.BH @ np.linalg.inv(s.BR)), (20.0, 1.0)) + [(G[s.hd][:3, :3] - G0[s.hd][:3, :3]).ravel()]
    q = settle(ps, q, res, ['arm', 'elbow', 'roll', 'wrist', 'neck', 'head'])
    G = ps.G(q)
    G2 = swell(ps, G)
    x = s.extra(G, radio=G[s.wl] @ s.RL) if k == 0 else s.extra(G, bino=G[s.hd] @ s.BH, k=1.0)
    x['bino' if k == 0 else 'radio'][:3, 3] += (G2[s.sp][:3, :3] @ (np.linalg.inv(G[s.sp]) @ x['bino' if k == 0 else 'radio'])[:3, 3] + G2[s.sp][:3, 3]) - x['bino' if k == 0 else 'radio'][:3, 3]
    a = s.extra(G0, radio=G0[s.wl] @ s.RL) if k == 0 else s.extra(G0, bino=G0[s.hd] @ s.BH, k=1.0)
    return np.array([kept(ps, G0, a), kept(ps, G2, x)]), 0.0


def h_flinch(k):
    """쏘는 순간: 무릎이 조금 굽고 어깨가 솟으며 고개를 숙임(무전기를 든 때와 쌍안경을 든 때)."""
    s, ps = H, H.ps
    p, G0 = (s.pr, s.Gr) if k == 0 else (s.pl, s.Gl)
    q = p.copy()
    q[AT['move']] += [0.0, -0.030, -0.012]
    q[AT['clav.L']] += [0, 0, 0.15]
    q[AT['clav.R']] += [0, 0, -0.15]
    q[AT['neck']] += [0.16, 0.05, 0]
    q[AT['head']] += [0.14, 0.12, 0.04]
    q[AT['high']] += [0.05, 0, 0]
    keep = fix(ps, G0, ['foot.L', 'foot.R'] + ([] if k else ['wrist.R']), (16.0, 0.9))
    R, B, T = (s.RH, s.RL, s.RL) if k == 0 else (s.BH, s.BL, s.BR)
    res = lambda G: keep(G) + held(G, s.wl, (s.cl, G[s.hd] @ R @ np.linalg.inv(B)), (14.0, 0.6)) + (held(G, s.wr, (s.cr, G[s.hd] @ R @ np.linalg.inv(T)), (14.0, 0.6)) if k else [])
    q = settle(ps, q, res, ARMS[1:] + s.lower)
    G = ps.G(q)
    x = lambda G: s.extra(G, radio=G[s.wl] @ s.RL) if k == 0 else s.extra(G, bino=G[s.hd] @ s.BH, k=1.0)
    return np.array([kept(ps, G0, x(G0)), kept(ps, G, x(G))]), 0.0


def path(keys, t):
    """[(시각, 4x4)] 사이를 부드럽게: 자리는 3차 곡선, 돌림은 고르게."""
    T = np.array([k for k, _ in keys])
    if t <= T[0]:
        return keys[0][1]
    if t >= T[-1]:
        return keys[-1][1]
    j = int(np.searchsorted(T, t, 'right') - 1)
    P = np.array([M[:3, 3] for _, M in keys])
    V = np.zeros_like(P)
    for i in range(1, len(T) - 1):
        V[i] = (P[i + 1] - P[i - 1]) / (T[i + 1] - T[i - 1])
    h = T[j + 1] - T[j]
    u = (t - T[j]) / h
    M = mix(keys[j][1], keys[j + 1][1], u * u * (3 - 2 * u))
    M[:3, 3] = (2 * u ** 3 - 3 * u ** 2 + 1) * P[j] + (u ** 3 - 2 * u ** 2 + u) * h * V[j] + (3 * u ** 2 - 2 * u ** 3) * P[j + 1] + (u ** 3 - u ** 2) * h * V[j + 1]
    return M


def moved(M, d):
    M = M.copy()
    M[:3, 3] += d
    return M


def h_clip():
    """무전기 -> 주머니, 가슴의 쌍안경 -> 눈."""
    s, ps = H, H.ps
    n = int(round(LONG / STEP)) + 1
    t0, t1, t2, t3, t4 = 0.50, 0.72, 0.86, 1.26, LONG            # 주머니 위, 꽂음, 쌍안경이 뜨기 시작, 왼손이 닿음, 눈
    fwd = lambda G: (G[s.ps.m.i['root']][:3, :3] @ np.array([0, 0, 1.0]))
    gaze = [(0.0, (-0.16, 0.14, 1.0)), (0.35, (0.10, -0.42, 1.0)), (0.80, (0.12, -0.55, 1.0)), (1.25, (-0.02, -0.10, 1.0)), (LONG, (-0.10, 0.30, 1.0))]
    P, err = [], []
    q = s.pr.copy()
    for i in range(n):
        t = i * STEP
        a = sm(0.0, LONG, t)
        rest = s.pr * (1 - a) + s.pl * a
        T = np.array([k for k, _ in gaze])
        j = int(np.clip(np.searchsorted(T, t, 'right') - 1, 0, len(T) - 2))
        u = sm(T[j], T[j + 1], t)
        see = unit(np.array(gaze[j][1]) * (1 - u) + np.array(gaze[j + 1][1]) * u)

        def res(G):
            sp = G[s.sp]
            chest, stow = sp @ mix(s.C[0], s.C[1], a), sp @ mix(s.S[0], s.S[1], a)
            up2, out = stow[:3, 1], stow[:3, 2]
            eyes = G[s.hd] @ s.BH
            mid = mix(chest, eyes, 0.5)
            B = path([(t2, chest), ((t2 + t4) / 2, moved(mid, fwd(G) * 0.085)), (t4 - 0.08, eyes)], t)
            iR, iL, iB = np.linalg.inv(s.RL), np.linalg.inv(s.BL), np.linalg.inv(s.BR)
            L = path([(0.0, G[s.hd] @ s.RH @ iR), (0.26, moved(mix(G[s.hd] @ s.RH, stow, 0.42), fwd(G) * 0.07) @ iR), (t0, moved(stow, up2 * 0.105 + out * 0.020) @ iR), (t1, stow @ iR), (t1 + 0.06, stow @ iR),
                      ((t1 + t3) / 2 + 0.03, moved(mix(stow @ iR, B @ iL, 0.5), fwd(G) * 0.06)), (t3, B @ iL)], t) if t < t3 else B @ iL
            Rr = path([(0.0, s.Gr[s.wr]), (0.14, moved(s.Gr[s.wr], [0.01, 0.035, -0.02])), (0.42, moved(mix(s.Gr[s.wr], chest @ iB, 0.6), [-0.03, 0.02, 0.06])), (t2 - 0.12, chest @ iB)], t) if t < t2 - 0.12 else B @ iB
            soft = 0.16 + 0.34 * sm(1.0, 1.6, t)       # (가슴 앞에서 쥘 때는 손목이 편한 쪽으로)
            wl = 0.55 - 0.27 * sm(0.15, 0.45, t) if t < t1 + 0.06 else soft
            put = sm(0.15, 0.45, t) * (1 - sm(0.90, 1.20, t))          # (꽂는 동안 왼팔꿈치는 옆으로, 어깨는 내린 채)
            o = poses.stand(ps, G) + s.upright(G, w=2.2) + held(G, s.wl, (s.cl, L), (11.0, wl)) + held(G, s.wr, (s.cr, Rr), (11.0, 0.45 if t < 0.2 else soft))
            e, f, u_ = ps.eye(G, '.L')
            o += [(f - see) * 0.55, (u_ @ np.array([1.0, 0, 0]) - 0.02) * 0.3]
            for e, sx in (('.L', 1), ('.R', -1)):
                el, sh = ps.at(G, 'lowerarm01' + e), ps.at(G, 'upperarm01' + e)
                k = put if e == '.L' else 0.0
                o.append((el - (sh + [(0.105 - 0.020 * sm(1.2, 1.6, t) + 0.085 * k) * sx, -0.230 + 0.010 * k, 0.110 - 0.055 * k])) * (0.5 + 0.6 * k if e == '.L' else 0.12 + 0.38 * sm(0.2, 0.5, t)))
            s.now = (L, Rr, B, stow, chest)
            return o
        q = settle(ps, q, res, reg=dict(low=1.6, high=1.6, clav=2.0), rest=rest, it=14)
        P.append(q)
        G = ps.G(q)
        res(G)
        L, Rr, *_ = s.now
        err.append([np.linalg.norm(G[w][:3, :3] @ c + G[w][:3, 3] - M[:3, :3] @ c - M[:3, 3]) * 1000 for w, c, M in ((s.wl, s.cl, L), (s.wr, s.cr, Rr))])
    P = np.array(P)
    k = sm(0, 1, np.linspace(0, 1, n))[:, None]
    P += (s.pr - P[0]) * (1 - sm(0, 0.35, np.arange(n) * STEP))[:, None] + (s.pl - P[-1]) * sm(LONG - 0.5, LONG, np.arange(n) * STEP)[:, None]
    from scipy.ndimage import gaussian_filter1d
    P = gaussian_filter1d(P, 0.8, axis=0, mode='nearest')
    P[0], P[-1] = s.pr, s.pl
    out = []
    for i, p in enumerate(P):
        t, G = i * STEP, ps.G(p)
        a = sm(0.0, LONG, t)
        x = s.extra(G, k=a)
        x['radio'] = mix(G[s.wl] @ s.RL, x['radio'], sm(t1 - 0.10, t1 + 0.02, t))
        # 쌍안경: 가슴 -> 오른손 -> 두 손의 가운데 -> 눈
        hand = G[s.wr] @ s.BR
        hand = mix(hand, mix(hand, G[s.wl] @ s.BL, 0.5), sm(t3, t3 + 0.3, t))
        x['bino'] = mix(mix(x['bino'], hand, sm(t2 - 0.06, t2 + 0.34, t)), G[s.hd] @ s.BH, sm(LONG - 0.42, LONG - 0.10, t))
        out.append(kept(ps, G, x))
    return np.array(out), np.array(err)


def helper():
    global H
    t = time.time()
    H = Helper()                             # (나눈 일들이 물려받음)
    jobs = [('clip',)] + [('radio', e) for e in ELEVS] + [('glance', y, p) for p in PITCHES for y in YAWS] + [('look', y, p) for p in LPITCHES for y in LYAWS] + [('breath', 0), ('breath', 1), ('flinch', 0), ('flinch', 1)]
    with mp.get_context('fork').Pool(4) as pool:
        got = dict(pool.imap_unordered(helper_job, jobs, chunksize=1))
    o = lambda k: np.array([got[j][0] for j in jobs if j[0] == k])
    for k in ('radio', 'glance', 'look'):
        print(k, '어긋남 mm', np.round([got[j][1] for j in jobs if j[0] == k], 1))
    c, e = got[('clip',)]
    print('clip', c.shape, '손 어긋남 mm (왼, 오)', np.round(e[::4], 0).tolist())
    save('helper', radio=o('radio'), glance=o('glance'), look=o('look'), clip=c, breath=got[('breath', 0)][0], breath2=got[('breath', 1)][0], flinch=got[('flinch', 0)][0], flinch2=got[('flinch', 1)][0],
         elevs=ELEVS, yaws=YAWS, pitches=PITCHES, lyaws=LYAWS, lpitches=LPITCHES, step=np.array([STEP]))
    print('관측병 %.0f초' % (time.time() - t))


def save(who, **a):
    np.savez(os.path.join(form.WORK, who + '_moves.npz'), **{k: (v[..., :3, :] if v.ndim >= 4 else v).astype(np.float32) for k, v in a.items()})


if __name__ == '__main__':
    for w in sys.argv[1:] or ('gunner', 'helper'):
        if w == 'gunner':
            L = gunner()
            np.savez(os.path.join(form.WORK, 'gunner_p.npz'), e=np.array([x[0] for x in L]), p=np.array([x[1] for x in L]))
        else:
            helper()
