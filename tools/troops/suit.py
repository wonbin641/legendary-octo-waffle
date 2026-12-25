"""두 병사가 걸친 것. 옷과 조끼, 방탄모, 군화는 신궁 군인의 것(tools/singung/gear.py)을 그대로 짓고, 여기서는 다른 것만 더합니다.

  airman  공군 병사: 조끼와 주머니, 검은 장갑, (끄고 켜는 것) 방탄모
          손에는 소총이나 탄 상자
  para    북한 공수부대원: 갈색 장비 조끼와 긴 탄창 주머니, 허리띠, 목도리, 무릎 덧댐, 얼굴에 바른 검댕,
          (끄고 켜는 것) 방탄모와 붉은 별, 고글, 코와 입을 가린 천, 지휘관의 큰 챙모자와 견장과 가죽끈, 탄통 주머니, 작은 배낭, 공병의 큰 배낭, 저격수의 위장 그물 올
끄고 켜는 것은 조각마다 part에 적어 두고, 게임의 셰이더가 그 사람이 걸치지 않은 것을 그리지 않습니다. 그래서 메시 하나로 병과가 다른 여럿이 됩니다.
별과 견장은 지어낸 모양이고, 이름표에는 이름이 없습니다."""
import math
import look
import cv2
import numpy as np
from scipy.ndimage import gaussian_filter1d
from scipy.spatial import cKDTree
import cloth
import flat
import form
import gear
import mask
import poses
import props
import skin
import uniform
from gear import Cover, compact, finer, flapped, grided, hand_faces, mapped, pillow, ribbon, softly, wob
from kit import *
from poses import unit
from uniform import ramp
import look                                   # (kit에도 look이라는 함수가 있어서 다시)

PART = ['', 'helmet', 'goggles', 'cap', 'mask', 'mags', 'boxes', 'pack', 'satchel', 'veil', 'rank', 'carbine', 'rifle', 'machine', 'sniper', 'can']
MATS = ['camo', 'webcamo', 'web', 'strap', 'mesh', 'shirt', 'lining', 'zip', 'red', 'leather', 'sole', 'lace', 'rubber', 'glove', 'plastic', 'black', 'steel_dark', 'steel', 'brass', 'snap', 'lcd', 'lens', 'lash', 'skin', 'eye',
        'rig', 'scarf', 'cap', 'gold', 'veil', 'wood', 'boxgreen']


class Put:
    """with Put(D, 'helmet'): 그 안에서 지은 조각에 이름을 붙임."""

    def __init__(s, D, part):
        s.D, s.part = D, part

    def __enter__(s):
        s.n = len(s.D.items)

    def __exit__(s, *_):
        for i in s.D.items[s.n:]:
            i['part'] = PART.index(s.part)


class Hard:
    """with Hard(D, y): 그 안에서 조끼에 얹는 것(D.lay)을 휘지 않고 등에 단단히 붙임(배낭처럼 제 모양이 있는 것)."""

    def __init__(s, D, y, bone='spine02', sink=0.012):
        b = D.wrap.half(y) * 0.999
        c, hi, lo = (D.wrap.at(b, y + d)[0] for d in (0.0, 0.07, -0.07))
        up = unit((hi - lo) * [0, 1, 1] * [1, 1, 0.6])
        out = unit(np.cross(up, [-1.0, 0, 0]))
        out = out if out[2] < 0 else -out
        s.D, s.bone, s.u0, s.y0 = D, bone, b, y
        s.R = np.stack([np.cross(up, out), up, out], 1)
        s.c = np.array([0.0, y, c[2]]) - out * sink

    def __enter__(s):
        def lay(p, u, y, mat, lift=0.0, tag='', cov='', tilt=0.0):
            q = Piece(np.asarray(p.co) + [u - s.u0, y - s.y0, lift], p.faces, p.smooth)
            uv = getattr(p, 'uvc', None)
            q = Piece(q.co @ s.R.T + s.c, q.faces, q.smooth)
            q.uvc = uv
            s.D.rigid(q, s.bone, mat, tag)
        s.D.lay = lay
        return s

    def __exit__(s, *_):
        del s.D.lay


def swap(D, n, **to):
    """n번째 조각부터 재질의 이름을 바꿈."""
    for i in D.items[n:]:
        i['mat'] = to.get(i['mat'], i['mat'])


# ================================================================ 머리에 쓴 것
class Dome:
    """방탄모의 겉: 가운데에서 본 쪽 -> 겉까지의 거리(쉬는 자세의 머리에서)."""

    def __init__(s, D):
        h = next(i for i in D.items if i['tag'] == 'helmet')
        M = D.G[D.m.i['head']]
        V = (h['p'].co - M[:3, 3]) @ M[:3, :3]
        s.c = np.array([0.0, D.eye[1] + 0.040, 0.043 * D.k])
        q = V - s.c
        q = q[(q[:, 1] > -0.075)]
        s.r = np.linalg.norm(q, axis=1)
        s.t = cKDTree(q / s.r[:, None])

    def at(s, a, e, h=0.0):
        """a: 옆으로 돈 각(0 앞, + 왼쪽), e: 위로 든 각(rad), h: 겉에서 뜬 높이. -> 쉬는 자세의 자리와 바깥쪽."""
        a, e = np.broadcast_arrays(np.asarray(a, float), np.asarray(e, float))
        d = np.stack([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)], -1)
        D_, i = s.t.query(d.reshape(-1, 3), k=12)
        r = s.r[i]
        r = np.where(r < r.max(1, keepdims=True) - 0.006, 0, r)      # (안쪽 겹은 빼고 겉만)
        w = (r > 0) / np.maximum(D_, 0.01) ** 2
        r = ((r * w).sum(1) / w.sum(1)).reshape(a.shape)
        return s.c + d * (r + h)[..., None], d


def star(r, h, dome=0.35):
    """가운데가 솟은 별."""
    p = []
    for i in range(10):
        a, q = math.pi / 2 + i * math.pi / 5, r if i % 2 == 0 else r * 0.40
        p.append((math.cos(a) * q, math.sin(a) * q))
    co = [(x, y, 0.0) for x, y in p] + [(x, y, h * (1 - dome)) for x, y in p] + [(0, 0, h)]
    F = [(i, (i + 1) % 10, 10 + (i + 1) % 10, 10 + i) for i in range(10)] + [(10 + i, 10 + (i + 1) % 10, 20) for i in range(10)]
    return Piece(co, F, 20)


def badge(D, dome, p, a, e, h, mat, tag, turn=0.0):
    """방탄모의 (a, e)에 붙인 납작한 조각(p: x 가로, y 세로, z 밖)."""
    q, d = dome.at(np.array([a]), np.array([e]), h)
    n = d[0]
    x = unit(np.cross([0, 1.0, 0], n))
    R = np.stack([x, np.cross(n, x), n], 1) @ rot('z', turn)
    D.rigid(p.mat3(R).at(*q[0]), 'head', mat, tag)


def goggles(D, dome):
    """방탄모 앞에 올려 쓴 고글: 두꺼운 고무 테, 어두운 알, 두른 끈."""
    n = 56
    t = np.linspace(0, 2 * np.pi, n + 1)[:-1]
    c, s = np.cos(t), np.sin(t)
    k = (np.abs(c) ** 3.6 + np.abs(s) ** 3.6) ** (-1 / 3.6)
    A, E = c * k * 0.66, s * k * 0.215
    E = E - 0.055 * np.exp(-(A / 0.13) ** 2) * (s < 0) * -1.0         # (콧등 자리는 위로 팬)
    e0 = 0.42
    def ringat(f, h):
        return dome.at(A * f, e0 + E * f, h)[0]
    rows = [ringat(1.05, 0.0025), ringat(1.06, 0.0130), ringat(1.02, 0.0225), ringat(0.94, 0.0250), ringat(0.885, 0.0225), ringat(0.875, 0.0170)]
    for r in rows:
        for j in range(3):
            r[:, j] = gaussian_filter1d(r[:, j], 1.0, mode='wrap')
    D.rigid(grided(loft(rows, caps=False, smooth=50), n), 'head', 'rubber', 'goggle')
    co = [ringat(f, h) for f, h in ((0.885, 0.0185), (0.66, 0.0225), (0.36, 0.0245))]
    m = dome.at(np.array([0.0]), np.array([e0]), 0.0250)[0]
    F = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(2) for j in range(n)] + [(2 * n + j, 2 * n + (j + 1) % n, 3 * n) for j in range(n)]
    p = Piece(np.vstack(co + [m]), F, 80)
    if gear.signed(p) < 0:
        p.faces = [f[::-1] for f in p.faces]
    D.rigid(p, 'head', 'lens', 'goggle_lens')
    a = np.linspace(0.62, 2 * np.pi - 0.62, 60)
    e = 0.40 - 0.10 * np.sin((a - 0.62) / (2 * np.pi - 1.24) * np.pi)
    q, d = dome.at(a, e, 0.0030)
    for j in range(3):
        q[:, j] = gaussian_filter1d(q[:, j], 1.2, mode='nearest')
    D.rigid(ribbon(q, d, 0.030, 0.0024), 'head', 'strap', 'goggle_band')


def cap(D):
    """지휘관의 챙모자: 머리를 두른 붉은 띠, 넓게 벌어지고 앞이 솟은 정수리, 검은 챙, 금빛 표와 턱끈."""
    e, V, k = D.eye, D.V, D.k
    zc = 0.040 * k
    n = 72
    t = np.linspace(-np.pi, np.pi, n + 1)[:-1]
    def head(y):                               # 그 높이의 머리 둘레
        h = V[np.abs(V[:, 1] - e[1] - y) < 0.010]
        an, r = np.arctan2(h[:, 0], h[:, 2] - zc), np.hypot(h[:, 0], h[:, 2] - zc)
        o = np.argsort(an)
        return gaussian_filter1d(np.interp(t, np.r_[an[o] - 2 * np.pi, an[o], an[o] + 2 * np.pi], r[o].tolist() * 3), 3, mode='wrap')
    base = np.maximum(head(0.050), head(0.062))
    c, s = np.cos(t), np.sin(t)
    slope = lambda y: y - 0.010 * (1 - c) * 0.5 - 0.006 * np.abs(s)      # 뒤가 조금 낮게 눌러 씀
    P = lambda r, y: np.stack([s * r, e[1] + slope(y), zc + c * r], 1)
    band = [P(base + g, np.full(n, y)) for g, y in ((0.0030, 0.046), (0.0065, 0.045), (0.0070, 0.050), (0.0072, 0.082), (0.0060, 0.086))]
    D.rigid(grided(loft(band, caps=False, smooth=45), n), 'head', 'red', 'capband')
    wide = 0.036 + 0.016 * np.clip(c, 0, 1) + 0.010 * np.abs(s)
    rise = 0.022 * np.clip(c, 0, 1) ** 1.5
    seat = [P(base + 0.0060, np.full(n, 0.085)), P(base + 0.012, 0.088 + rise * 0.1), P(base + wide * 0.72, 0.104 + rise * 0.55), P(base + wide, 0.116 + rise * 0.95), P(base + wide * 1.02, 0.121 + rise), P(base + wide * 0.96, 0.1255 + rise),
            P((base + wide) * 0.80, 0.1300 + rise * 0.80), P((base + wide) * 0.50, 0.1335 + rise * 0.42), P((base + wide) * 0.20, 0.1350 + rise * 0.15)]
    co = np.vstack(seat)
    co += np.stack([wob(co, 0.09, 3), wob(co, 0.08, 4), wob(co, 0.09, 5)], 1) * 0.0010
    p = loft([co[i * n:(i + 1) * n] for i in range(len(seat))], caps=False, smooth=60)
    p.faces.append(tuple(range((len(seat) - 1) * n, len(seat) * n)))
    p.uvc = flat.soft(Piece(np.c_[p.co[:, 0], p.co[:, 2], p.co[:, 1]], p.faces, 60))
    D.rigid(p, 'head', 'cap', 'cap')
    rim = P(base + wide * 1.02 + 0.0012, 0.1205 + rise)
    D.rigid(sweep(rim, circle(0.0022, 6), closed=True, smooth=60), 'head', 'red', 'cappipe')
    # 챙
    a = np.linspace(-1.02, 1.02, 33)
    r0 = np.interp(a, t, base) + 0.0050
    out = 0.056 * np.clip(1 - (np.abs(a) / 1.06) ** 3.2, 0, 1)
    y0 = np.interp(a, t, slope(np.full(n, 0.049)))
    rows = []
    for f, dy in ((0.0, 0.0), (0.35, -0.008), (0.70, -0.019), (1.0, -0.031)):
        r = r0 + out * f
        rows.append(np.stack([np.sin(a) * r, e[1] + y0 + dy * (out / 0.056), zc + np.cos(a) * r], 1))
    m = len(rows)
    co = np.stack(rows, 1).reshape(-1, 3)
    co = np.vstack([co, co - [0, 0.0020, 0]])
    N = len(co) // 2
    F = [(i * m + j, (i + 1) * m + j, (i + 1) * m + j + 1, i * m + j + 1) for i in range(len(a) - 1) for j in range(m - 1)]
    F = F + [tuple(N + v for v in f[::-1]) for f in F] + [(i * m + m - 1, (i + 1) * m + m - 1, N + (i + 1) * m + m - 1, N + i * m + m - 1) for i in range(len(a) - 1)]
    p = Piece(co, F, 50)
    if np.cross(co[F[0][1]] - co[F[0][0]], co[F[0][2]] - co[F[0][0]])[1] < 0:
        p.faces = [f[::-1] for f in F]
    D.rigid(p, 'head', 'black', 'visor')
    q = np.stack([np.sin(a) * (r0 + 0.0045), e[1] + y0 + 0.0060, zc + np.cos(a) * (r0 + 0.0045)], 1)
    D.rigid(sweep(q, circle(0.0021, 7), smooth=60), 'head', 'gold', 'capcord')
    f = float(np.interp(0, t, base)) + zc
    y = e[1] + float(np.interp(0, t, slope(np.full(n, 0.069))))
    D.rigid(lathe([(0, 0.0030), (0.0120, 0.0026), (0.0165, 0.0008), (0.0165, 0.0)], 24, 'z').at(0, y + 0.004, f + 0.0070), 'head', 'gold', 'capbadge')
    D.rigid(star(0.0105, 0.0032).at(0, y + 0.004, f + 0.0096), 'head', 'red', 'capstar')


def scarf(D):
    """목에 두른 거친 천: 턱 밑에서 깃 속까지, 겹겹이 처짐."""
    L, V = D.L, D.V
    n = 80
    t = np.linspace(-np.pi, np.pi, n + 1)[:-1]
    Q = V[(np.abs(V[:, 1] - L.neck[1]) < 0.12) & (np.abs(V[:, 0]) < 0.13)]
    rows = []
    for dy, g in ((-0.050, 0.010), (-0.040, 0.021), (-0.024, 0.026), (-0.010, 0.022), (0.002, 0.024), (0.018, 0.0255), (0.034, 0.021), (0.046, 0.0155), (0.050, 0.0085), (0.044, 0.0040)):
        c = L.neck + np.array([0, dy, 0.012 + dy * 0.1])
        nn = unit([0, 1, 0.36])
        d = (Q - c) @ nn
        q = Q[np.abs(d) < 0.012] - c
        an, ra = np.arctan2(q[:, 0], q[:, 2]), np.linalg.norm(q, axis=1)
        o = np.argsort(an)
        r = gaussian_filter1d(np.interp(t, np.r_[an[o] - 2 * np.pi, an[o], an[o] + 2 * np.pi], ra[o].tolist() * 3), 3, mode='wrap')
        w = np.stack([np.sin(t), np.zeros(n), np.cos(t)], 1)
        w -= nn * (w @ nn)[:, None]
        w /= np.linalg.norm(w, axis=1, keepdims=True)
        p = c + w * (r + g)[:, None]
        f = 0.5 + 0.5 * np.cos(t)
        p += w * (0.0032 * np.sin(t * 5 + dy * 140) + 0.0026 * np.sin(t * 9 - dy * 210 + 1.0) + 0.0040 * f * np.sin(dy * 150 + 0.6))[:, None] * (0.004 < g)
        p[:, 1] += -0.013 * f ** 2 * (dy > -0.03) + 0.0030 * np.sin(t * 3 + 0.4)
        rows.append(p)
    p = grided(loft(rows, caps=False, smooth=70), n, ccut=0.7)
    if gear.signed(p) < 0:
        p.faces = [f[::-1] for f in p.faces]
        grided(p, n)
    _, i = cKDTree(V).query(p.co, k=4)
    D.skin(p, 'scarf', D.X[i].mean(1), 'scarf')


# ================================================================ 몸에 멘 것
def rigvest(D):
    """공수부대원의 장비 조끼: 바탕(조끼의 재단), 테두리, 앞의 끈과 죔쇠, 허리띠, 주머니들."""
    k = D.k
    f = uniform.file(D.who, 'torso')
    import os
    if not os.path.exists(f):
        s = uniform.torso(D.m, cloth.Skin(D.m), D.L)
        np.savez(f, V=s[0], F=s[1])
    t = np.load(f)
    D.wrap = gear.Wrap(t['V'], t['F'], 0.90 * k, 1.36 * k)
    half = lambda y: D.wrap.half(y * k)
    n = len(D.items)
    D.cloth('vest')
    D.hem('vest', 0.0145, 'web')
    # 앞섶: 두 자락을 잇는 끈 셋과 죔쇠
    for sx in (1, -1):
        D.strip([(sx * 0.0110, 0.990 * k), (sx * 0.0110, 1.15 * k), (sx * 0.0110, 1.292 * k)], 0.0160, 'web', 0.0010, 0.0022, 'vest')
    for y in (1.205, 1.262):
        D.strip([(-0.060, y * k), (0.0, y * k), (0.060, y * k)], 0.0240, 'web', 0.0026, 0.0020, 'vest')
        D.lay(gear.buckle().mat3(rot('z', 90)).at(0, 0, 0.0055), 0, y * k, 'plastic', 0.0010, 'buckle')
    # 탄창 주머니 셋(소총수), 또는 큰 탄통 주머니 둘(기관총 사수)
    with Put(D, 'mags'):
        for j, u in enumerate((-0.103, 0.0, 0.103)):
            flapped(D, u, 1.082 * k, 0.092, 0.196, 0.050, 0.34, 0.22, seed=3 + j, strap=False)
            D.strip([(u - 0.044, 1.030 * k), (u, 1.030 * k), (u + 0.044, 1.030 * k)], 0.0190, 'web', 0.0500, 0.0018, 'soft', 'magband')
    with Put(D, 'boxes'):
        for j, u in enumerate((-0.088, 0.088)):
            flapped(D, u, 1.075 * k, 0.158, 0.176, 0.086, 0.42, 0.12, seed=13 + j, strap=True)
    for sx in (1, -1):
        flapped(D, sx * 0.2150, 1.085 * k, 0.086, 0.104, 0.054, 0.52, 0.65, seed=21 + sx)
        flapped(D, sx * 0.2080, 0.985 * k, 0.108, 0.120, 0.048, 0.42, 0.30, seed=25 + sx, strap=sx > 0)
    flapped(D, 0.092, 1.236 * k, 0.090, 0.074, 0.026, 0.50, 0.35, seed=31)
    # 물통(왼쪽 뒤)과 접는 삽(오른쪽 뒤)의 집
    h = half(1.00)
    flapped(D, h * 0.74, 0.995 * k, 0.128, 0.170, 0.074, 0.36, 0.55, seed=33, strap=True)
    flapped(D, -h * 0.76, 0.990 * k, 0.150, 0.190, 0.034, 0.40, 0.85, seed=35, strap=True)
    # 허리띠와 쇠 죔쇠
    D.strip([(u * h, 0.972 * k) for u in np.linspace(-0.985, 0.985, 41)], 0.0460, 'leather', 0.0030, 0.0034, 'vest', 'belt')
    D.lay(prism(rrect(0.062, 0.050, 0.005, 3), 0.0042, b=0.0012, axis='z'), 0, 0.972 * k, 'brass', 0.0085, 'buckle')
    D.lay(star(0.0150, 0.0026), 0, 0.972 * k, 'red', 0.0128, 'beltstar')
    # 어깨끈의 덧댄 판
    for sx in (1, -1):
        c = [(sx * x * k, y * k, z) for y, x, z in ((1.375, 0.093, 0.10), (1.415, 0.098, 0.075), (1.448, 0.103, 0.035), (1.462, 0.106, -0.005), (1.452, 0.105, -0.045), (1.420, 0.100, -0.075), (1.375, 0.095, -0.095))]
        x, nn, W = D.cov['vest'].to(spline(np.array(c), 0.009), 0.0034)
        for j in range(3):
            x[:, j] = gaussian_filter1d(x[:, j], 1.5, mode='nearest')
        r = ribbon(x, nn, 0.0480, 0.0060)
        D.put(r.co, r.faces, 'rig', np.repeat(W, 6, 0), 40, 'shoulder', uvc=r.uvc)
    def plate(w, h, y, u=0.0):                 # 배낭의 등판(열린 밑을 막음)
        D.lay(prism(rrect(w * 0.97, h * 0.97, 0.03, 4), 0.010, b=0.002, axis='z'), at.u0 + u, y, 'rig', 0.002, 'packback')
    with Put(D, 'pack'), Hard(D, 1.215 * k) as at:             # 작은 배낭: 몸통과 낮은 앞주머니, 위의 손잡이
        flapped(D, at.u0, 1.215 * k, 0.280, 0.330, 0.125, 0.34, 0.22, seed=41, strap=True)
        plate(0.280, 0.330, 1.215 * k)
        D.lay(pillow(0.200, 0.125, 0.052, seed=43), at.u0, 1.120 * k, 'camo', 0.105, 'pouch')
        q = np.stack([np.linspace(-0.045, 0.045, 13), 0.026 * np.sin(np.linspace(0, np.pi, 13)) + 0.163, np.full(13, 0.040)], 1)
        D.lay(sweep(q, rrect(0.0060, 0.0180, 0.002, 2), up=(0, 0, 1), smooth=50), at.u0, 1.215 * k, 'web', 0.0, 'handle')
    with Put(D, 'satchel'), Hard(D, 1.195 * k) as at:          # 공병의 큰 배낭: 위에 만 천, 양옆의 주머니, 붉은 표식
        flapped(D, at.u0, 1.195 * k, 0.330, 0.420, 0.180, 0.32, 0.16, seed=45, strap=True)
        plate(0.330, 0.420, 1.195 * k)
        for sx in (1, -1):
            p = pillow(0.190, 0.120, 0.075, seed=47 + sx)      # (옆에서 붙는 주머니: 세워서 돌려 붙임)
            uv = getattr(p, 'uvc', None)
            q = Piece(p.co @ np.array([[0, 0, 1.0], [1.0, 0, 0], [0, 1.0, 0]]).T * [sx, 1, 1] + [sx * 0.150, -0.075, 0.085], p.faces if sx > 0 else [f[::-1] for f in p.faces], p.smooth)
            q.uvc = uv if sx > 0 or uv is None else [u if u is None else u[::-1] for u in uv]
            D.lay(q, at.u0, 1.195 * k, 'camo', 0.0, 'pouch')
        roll = [[(x, 1.0 * math.cos(a) * 0.052 * q, math.sin(a) * 0.052 * q) for a in np.linspace(0, 2 * np.pi, 25)[:-1]] for x, q in ((-0.200, 0.30), (-0.199, 0.86), (-0.192, 0.98), (-0.10, 1.02), (0.0, 0.99), (0.10, 1.02), (0.192, 0.98), (0.199, 0.86), (0.200, 0.30))]
        p = loft(roll, caps=True, smooth=50)
        if gear.signed(p) < 0:
            p.faces = [f[::-1] for f in p.faces]
        p.co += np.stack([wob(p.co, 0.07, 3), wob(p.co, 0.06, 4), wob(p.co, 0.07, 5)], 1) * 0.0016
        softly(p)
        D.lay(p, at.u0, 1.195 * k + 0.252, 'scarf', 0.092, 'roll')
        for sx in (1, -1):
            D.lay(sweep(np.array([[sx * 0.105, math.cos(a) * 0.0545, math.sin(a) * 0.0545] for a in np.linspace(0, 2 * np.pi, 25)[:-1]]), rrect(0.0022, 0.0200, 0.0007, 2), closed=True, up=(1, 0, 0), smooth=45), at.u0, 1.195 * k + 0.252, 'web', 0.092, 'rollband')
        D.lay(prism(rrect(0.110, 0.030, 0.002, 2), 0.0020, b=0.0004, axis='z'), at.u0, 1.150 * k, 'red', 0.1830, 'flag')
    swap(D, n, camo='rig')


def kneepads(D):
    """무릎의 덧댐: 도톰한 천 위의 단단한 껍데기와 두 줄의 끈."""
    for e, sx in (('.L', 1), ('.R', -1)):
        kn = D.L.knee[e]
        p = pillow(0.150, 0.190, 0.022, 18, 20, 4.0, 0.15, 51, 0.0006)
        co = p.co
        a = co[:, 0] / 0.070
        rest = np.stack([kn[0] + np.sin(a) * 0.075, kn[1] + 0.006 + co[:, 1], kn[2] + 0.018 + np.cos(a) * 0.062], 1)
        D.on('trousers', p, rest, co[:, 2] + 0.002, 'rig', 'kneepad')
        q = pillow(0.112, 0.135, 0.016, 16, 18, 3.2, 0.30, 53, 0.0)
        co = q.co
        a = co[:, 0] / 0.070
        rest = np.stack([kn[0] + np.sin(a) * 0.075, kn[1] + 0.012 + co[:, 1], kn[2] + 0.018 + np.cos(a) * 0.062], 1)
        D.on('trousers', q, rest, co[:, 2] + 0.0190, 'plastic', 'kneecap')
        for dy in (0.062, -0.060):
            t = np.linspace(-np.pi, np.pi, 49)[:-1]
            rest = np.stack([kn[0] + np.sin(t) * 0.080, np.full(48, kn[1] + 0.006 + dy), kn[2] + 0.004 + np.cos(t) * 0.080], 1)
            x, nn, W = D.cov['trousers'].to(rest, 0.0070)
            for j in range(3):
                x[:, j] = gaussian_filter1d(x[:, j], 1.2, mode='wrap')
            D.put(*(lambda r: (r.co, r.faces))(sweep(x, rrect(0.0024, 0.0220, 0.0007, 2), closed=True, up=(0, 1, 0), smooth=50)), 'strap', np.repeat(W, len(rrect(0.0024, 0.0220, 0.0007, 2)), 0), 45, 'kneeband')


def boards(D):
    """지휘관의 견장(붉은 바탕, 금줄, 별 하나)과 가슴을 가로지른 가죽끈, 권총집."""
    k = D.k
    for sx in (1, -1):
        c = [(sx * x * k, y * k, z) for x, y, z in ((0.118, 1.470, 0.004), (0.136, 1.462, 0.004), (0.156, 1.450, 0.004), (0.176, 1.434, 0.004), (0.190, 1.418, 0.004))]
        x, nn, W = D.cov['jacket'].to(spline(np.array(c), 0.008), 0.0070)
        for j in range(3):
            x[:, j] = gaussian_filter1d(x[:, j], 1.5, mode='nearest')
        nn = np.tile(unit(nn.mean(0)), (len(nn), 1))
        for w, h, m in ((0.052, 0.0040, 'red'), (0.030, 0.0056, 'gold'), (0.024, 0.0062, 'red')):
            r = ribbon(x, nn, w, h)
            D.put(r.co, r.faces, m, np.repeat(W, 6, 0), 40, 'board')
        i = len(x) // 2
        n_, d = nn[i], unit(x[-1] - x[0])
        d = unit(d - n_ * (d @ n_))
        s = star(0.0095, 0.0030).mat3(np.stack([np.cross(d, n_), d, n_], 1)).at(*(x[i] + n_ * 0.0036))
        D.put(s.co, s.faces, 'gold', np.repeat(W[i:i + 1], len(s.co), 0), 20, 'boardstar')
    h = D.wrap.half(1.15 * k)
    D.strip([(0.108, 1.352 * k), (0.066, 1.305 * k), (0.012, 1.242 * k), (-0.045, 1.176 * k)], 0.0260, 'leather', 0.0052, 0.0030, 'soft', 'cross')
    D.strip([(h - 0.115, 1.350 * k), (h - 0.040, 1.250 * k), (h + 0.080, 1.110 * k), (h + 0.185, 0.985 * k)], 0.0260, 'leather', 0.0060, 0.0030, 'soft', 'cross')
    p = pillow(0.088, 0.170, 0.044, 16, 22, 3.0, 0.25, 61, 0.0004)
    D.lay(p, -0.245, 0.925 * k, 'leather', 0.012, 'holster', tilt=6)
    q = pillow(0.094, 0.078, 0.050, 16, 12, 3.4, 0.25, 63, 0.0004)
    D.lay(q, -0.249, 0.978 * k, 'leather', 0.013, 'holster', tilt=6)
    D.lay(lathe([(0, 0.0030), (0.0045, 0.0028), (0.0070, 0.0010), (0.0070, 0.0)], 18, 'z'), -0.244, 0.950 * k, 'brass', 0.0640, 'stud')


def veil(D, dome):
    """저격수의 위장: 방탄모와 어깨, 등에 묶은 삼베 올(짧은 띠 여러 가닥)."""
    rng = np.random.default_rng(77)
    def strips(P, N, down, L, w, W=None):
        co, F, Ws = [], [], []
        for i in range(len(P)):
            n, d = N[i], down[i] - N[i] * (down[i] @ N[i]) * 0.8
            d = unit(d + rng.normal(0, 0.28, 3))
            s = unit(np.cross(d, n) + rng.normal(0, 0.25, 3))
            l, b = L * rng.uniform(0.6, 1.4), w * rng.uniform(0.6, 1.3)
            q = P[i]
            v = len(co)
            for t, h, g in ((0.0, 0.004, 0.75), (0.35, 0.016, 1.0), (0.72, 0.013, 0.8), (1.0, 0.004, 0.30)):
                o = q + d * l * t + n * h
                co += [o - s * b * g / 2, o + s * b * g / 2]
                if W is not None:
                    Ws += [W[i], W[i]]
            F += [(v + 2 * j, v + 2 * j + 1, v + 2 * j + 3, v + 2 * j + 2) for j in range(3)]
        return Piece(np.array(co), F, 60), Ws
    a, e = rng.uniform(-np.pi, np.pi, 190), rng.uniform(0.02, 1.45, 190)
    p, d = dome.at(a, e, 0.002)
    q, _ = strips(p, d, np.stack([np.sin(a) * 0.6, np.full(len(a), -1.0), np.cos(a) * 0.6], 1), 0.062, 0.013)
    D.rigid(q, 'head', 'veil', 'veil')
    c = D.cov['jacket']
    k = D.k
    y, x, z = c.V[:, 1] / k, np.abs(c.V[:, 0]) / k, c.V[:, 2]
    ta, _ = D.L.arm(c.V)
    ok = ((y > 1.36) & (x > 0.07) & (ta < 0.42)) | ((z < -0.03) & (y > 1.16) & (y < 1.47) & (ta < 0.3))
    i = rng.choice(np.nonzero(ok)[0], 300, replace=False)
    x_, n, W = c.to(c.V[i], np.where((z[i] < -0.02) & (np.abs(c.V[i, 0]) < 0.17 * k), 0.036, 0.018))
    dn = np.stack([np.sign(x_[:, 0]) * 0.35, np.full(len(i), -1.0), np.where(z[i] < 0, -0.25, 0.25)], 1)
    q, Ws = strips(x_, n, dn, 0.080, 0.016, W)
    D.put(q.co, q.faces, 'veil', np.array(Ws), 60, 'veil')


# ================================================================ 한 사람씩
def build(name):
    D = gear.Dress(name)
    for n in ('trousers', 'jacket'):
        D.cloth(n)
    para = D.who == 'para'
    rigvest(D) if para else gear.vest(D)
    gear.collar(D)
    gear.patches(D)
    n = len(D.items)
    if para:                                  # 코와 입을 가린 천(턱끈이 그 위로 지나감)
        with Put(D, 'mask'):
            mask.wear(D)
        swap(D, n, mask='scarf')
    n = len(D.items)
    with Put(D, 'helmet'):
        gear.helmet(D)
        dome = Dome(D)
        if para:                              # (파란 표 대신 붉은 별)
            D.items[n:] = [i for i in D.items[n:] if i['tag'] != 'mark']
            badge(D, dome, star(0.0205, 0.0042), 0.0, 0.52, 0.0020, 'red', 'star')
        else:
            D.items[n:] = [i for i in D.items[n:] if i['tag'] != 'mark']
    if para:
        with Put(D, 'goggles'):
            goggles(D, dome)
        with Put(D, 'cap'):
            cap(D)
        with Put(D, 'rank'):
            boards(D)
        with Put(D, 'veil'):
            veil(D, dome)
        scarf(D)
        kneepads(D)
    n = len(D.items)
    gear.boots(D)
    gear.watch(D)
    gear.gloves(D)
    swap(D, n, glove2='glove')
    return D


def arms(D):
    """손에 든 것. 지금 자세의 총 자리에 바로 놓고, 게임에서는 GUN 뼈 하나에 붙음."""
    g, R = look.rifle(D.m)
    for n in props.OWN[D.who]:
        with Put(D, n):
            for p, mat, tag in props.ALL[n]():
                D.put(p.co @ R.T + g, p.faces, mat, D.one('wrist.R', len(p.co)), p.smooth, 'gun_' + tag)
                D.items[-1]['gun'] = True


def dressed(name):
    D = build(name)
    skin.items(D)
    arms(D)
    for i in D.items:
        i.setdefault('part', 0)
        assert i['mat'] in MATS, i['mat']
    return D


# 차림마다 걸치는 것(늘 걸치는 것은 빼고)
SETS = {'airman': [('helmet',)],
        'para': [('helmet', 'goggles', 'mags', 'pack'), ('helmet', 'mask', 'boxes', 'satchel'), ('cap', 'rank', 'mags'), ('helmet', 'veil', 'mags')]}


if __name__ == '__main__':
    import sys
    import time
    for w in sys.argv[1:] or look.WHO:
        t = time.time()
        D = dressed(w + '_ready')
        n = lambda q: sum(sum(len(f) - 2 for f in i['p'].faces) for i in D.items if q(i))
        print(w, '조각', len(D.items), '세모', n(lambda i: True), '%.1f초' % (time.time() - t), {PART[p] or '늘': n(lambda i: i['part'] == p) for p in sorted({i['part'] for i in D.items})})
