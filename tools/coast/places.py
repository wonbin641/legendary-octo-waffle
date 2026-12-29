"""해안 진지를 짓습니다: 발칸 자리 넷(모래주머니), 신궁포대와 둘레를 도는 계단, 철조망, 길, 바닷가 철책, 방파제와 꺼진 등대, 작은 항구.

어디에 무엇이 서는지는 주인의 말(발칸끼리 12 m, 20 m 뒤에 5 x 5 x 6 m 신궁포대, 옥상에 은색 쇠파이프 울타리, 외벽을 돌아 오르는 계단,
1 m쯤 쌓은 모래주머니)을 따랐고, 나머지는 지어낸 것입니다: 실제 부대나 해안의 배치가 아닙니다.
"""
import math
import numpy as np
import night  # noqa: F401
import signs
import sys
from land import BLOCK, GUNS, PAD, ROAD, SHORE, SPUR, TOP, Coast, along, curve, fbm, ramp
from office import bag, bags
from stuff import CLOTH, LAMP, SIZES, Site, turn, yaw
from house import steel_door
from works import fence, gate_leaf, rail

sys.modules['signs'] = signs
PI = math.pi
SILVER, OLIVE = 'd6dadd', '4c5338'
RING, ROWS = 4.5, 6                          # 모래주머니: 둘레의 반지름, 단(0.158 m씩, 여섯 단이 1 m쯤)
DOOR = .62                                   # 뒤로 트인 데의 반각
STEPS, TREAD, WIDE = 12, .333, 1.15          # 계단: 한 벽에 열두 단, 디딤판, 너비


# ---------------------------------------------------------------- 발칸 자리
def ring(S, rng):
    """모래주머니 벽(앞이 -z, 뒤가 트임)과 발밑의 나무판. 네 자리가 같은 것을 돌려 씀."""
    A = np.linspace(PI / 2 + DOOR, PI / 2 + 2 * PI - DOOR, 38)
    bags(S, rng, [(RING * math.cos(a), RING * math.sin(a)) for a in A], ROWS, solid=False)
    A = np.linspace(PI / 2 + DOOR + .10, PI / 2 + 2 * PI - DOOR - .10, 38)
    bags(S, rng, [((RING + .36) * math.cos(a), (RING + .36) * math.sin(a)) for a in A], ROWS - 3, solid=False, tint='988660')
    for s in (-1, 1):                         # 드나드는 데의 짧은 날개
        a = PI / 2 + s * DOOR
        p = np.array([RING * math.cos(a), RING * math.sin(a)])
        d = np.array([math.cos(a), math.sin(a)])
        bags(S, rng, [tuple(p + d * .30), tuple(p + d * 1.35)], ROWS - 2, solid=False, tint='94835f')
    w, w2 = S.mat('wood', '7a6650'), S.mat('wood', '6a5a48', scale=1.3)
    for i in range(17):                       # 깔린 널
        x = -2.36 + i * .295
        L = 2.36 + (.16 if i % 3 == 0 else -.05 if i % 3 == 1 else .04)
        S.box(x - .135, PAD - .02, -L, x + .135, PAD + .032 + .006 * (i % 2), L, w if i % 4 else w2, b=.008, skip='y')
    for z in (-1.7, 0, 1.7):
        S.box(-2.6, PAD - .06, z - .06, 2.6, PAD - .005, z + .06, w2, skip='yY')
    with S.of(lod=1):
        n = S.mat('metal', '6b6660', rough=.7, metal=.5)
        for i in range(17):
            for z in (-1.7, 0, 1.7):
                for s in (-.06, .06):
                    S.cyl(-2.36 + i * .295 + s, PAD + .034 + .006 * (i % 2), z, .009, PAD + .038 + .006 * (i % 2), n, n=5, caps='t')
    for i in range(6):                        # 드나드는 데의 발판
        with S.at(rng.normal(0, .03), 0, 3.55 + i * .30, rng.normal(0, .04)):
            S.box(-.62, .02, -.125, .62, .055, .125, w, b=.006, skip='y')


def gun_things(S, rng, k, x, z, a):
    """자리마다 다른 것: 탄약 상자, 번호판, 무전기."""
    with S.at(x, TOP, z, a):
        side = -1 if k % 2 else 1
        q = [('wooden_military_crate', 3.35, .75, 1.45, 0), ('wooden_military_crate', 3.30, .05, 1.62, 0), ('wooden_military_crate', 3.34, .38, 1.52, .46)]
        if k == 1:
            q = [('wooden_military_crate', 3.38, .1, 1.5, 0), ('old_military_crate', 3.25, 1.2, .9, 0), ('ammo_box', 3.0, 1.75, .4, 0), ('ammo_box', 3.12, 1.86, .9, 0)]
        if k == 2:
            q = [('old_military_crate', 3.4, .1, 1.45, 0), ('old_military_crate', 3.42, .12, 1.70, .30), ('old_military_crate_open', 3.2, 1.15, 1.1, 0), ('ammo_box', 2.95, 1.9, .1, 0)]
        for n, px, pz, r, y in q:
            S.prop(n, side * px, y, pz, side * r, solid='wood' if y == 0 else None)
        S.prop('ammo_box', -side * 3.2, 0, .9, .5)
        S.prop('ammo_box', -side * 3.05, 0, 1.1, 1.0)
        if k in (0, 3):
            S.prop('metal_jerrycan_green', -side * 3.45, 0, -.2, 1.2)
            S.prop('metal_jerrycan_green', -side * 3.42, 0, .12, 1.4)
        # 번호: 드나드는 데의 말뚝에
        with S.at(1 * (RING * math.sin(DOOR) + .62), 0, RING * math.cos(DOOR) + 1.05, 0):
            w = S.mat('wood', '6d5c49')
            S.box(-.045, 0, -.03, .045, 1.30, .03, w, b=.006, skip='y')
            S.box(-.23, .84, .03, .23, 1.30, .05, w, b=.004)
            S.sign(f'n{k + 1}', 0, 1.07, .054, .42, .42)
        # 모래주머니의 몸통: 둥근 벽을 짧은 상자로
        n = 22
        for i in range(n):
            t = PI / 2 + DOOR + (2 * PI - 2 * DOOR) * (i + .5) / n
            with S.at(RING * math.cos(t), 0, RING * math.sin(t), -t):
                S.solid(-.20, 0, -.62, .52, ROWS * .158 + .02, .62, 'sandbag')


# ---------------------------------------------------------------- 신궁포대
def pipe(S, p, m, r=.030, n=10, bend=0.0, caps=True):
    S.tube(p, r, m, n=n, bend=bend, caps=caps)


def railing(S, pts, m, h=1.08, foot=True, closed=False, ends=True):
    """은색 쇠파이프 울타리: 기둥, 굵은 손잡이, 가로대 둘, 발치의 판. pts: 기둥이 서는 점(발)."""
    p = [np.array(q, float) for q in pts]
    up = np.array([0, h, 0])
    k = S.mat('metal', 'b9bec2', rough=.5, metal=.7)
    for q in p:
        S.tube([q, q + up * .985], .026, m, n=10, caps=False)
        if foot:
            with S.of(lod=1):
                S.cyl(q[0], q[1], q[2], .062, q[1] + .010, k, n=12, caps='t')
                for i in range(4):
                    t = PI / 4 + i * PI / 2
                    S.cyl(q[0] + .044 * math.cos(t), q[1] + .010, q[2] + .044 * math.sin(t), .008, q[1] + .020, k, n=6, caps='t')
    L = [q + up for q in p] + ([p[0] + up] if closed else [])
    S.tube(L, .030, m, n=12, caps=ends and not closed)
    for t in (.36, .68):
        S.tube([q + up * t for q in p] + ([p[0] + up * t] if closed else []), .017, m, n=8, caps=False)
    with S.of(lod=1):                          # 이음새의 고리
        for q in p:
            for t in (.36, .68):
                c = q + up * t
                S.cyl(c[0], c[1] - .022, c[2], .032, c[1] + .022, k, n=10, caps='tb')


def block(S, rng):
    """5 x 5 x 6 m의 상자 건물. 앞(-z)이 바다. 계단은 왼쪽 벽에서 올라 앞벽을 지나 오른쪽 벽에서 옥상에 닿음."""
    cx, cz, X, Z, H = BLOCK
    wall, base, edge = S.mat('plaster', '6f745f', rough=1.0), S.mat('plaster', '4d5344', rough=1.0), S.mat('concrete', '9a968a')
    slab, step = S.mat('slab', '7d7d77'), S.mat('concrete', 'a19c8f')
    sil = S.mat('metal', SILVER, rough=.42, metal=.85, scale=.6)
    with S.at(cx, TOP, cz):
        # 벽 넷: 아래는 짙은 띠, 층 사이에 콘크리트 띠
        S.box(-X, -.3, -Z, X, .62, Z, base, skip='yY')
        S.box(-X, .62, -Z, X, 2.92, Z, wall, skip='yY')
        S.box(-X - .025, 2.92, -Z - .025, X + .025, 3.10, Z + .025, edge, b=.012)
        S.box(-X, 3.10, -Z, X, H - .22, Z, wall, skip='yY')
        S.box(-X - .05, H - .22, -Z - .05, X + .05, H - .02, Z + .05, edge, b=.02, skip='Y')
        S.box(-X - .05, H - .02, -Z - .05, X + .05, H, Z + .05, slab, skip='y')
        S.solid(-X, 0, -Z, X, H, Z, 'concrete')
        # 뒷벽: 철문, 이름, 바람 구멍, 등
        with S.at(0, 0, Z):
            steel_door(S, -.95, 0, 1.0, 2.1, .03, '5c6852')
            S.box(-1.15, 2.22, 0, .25, 2.30, .34, edge, b=.01, skip='z')
            S.sign('post', 1.28, 2.30, .012, 1.72, .47)
            S.sign('keep', 1.35, 1.28, .012, 1.02, .64)
            with S.of(lod=1):
                g = S.mat('metal', '596052', rough=.8, metal=.3)
                for y in (4.5,):
                    S.box(-1.7, y - .30, .0, -.9, y + .30, .035, g, b=.006, skip='z')
                    for i in range(7):
                        with S.at(-1.3, y - .23 + i * .077, .045, R=turn('x', .6)):
                            S.box(-.36, -.006, -.03, .36, .006, .03, g)
                S.box(-.33, 2.44, 0, -.17, 2.56, .13, S.mat('metal', '4c5047', rough=.8), b=.01, skip='z')
                S.box(-.31, 2.425, .02, -.19, 2.442, .11, S.mat('metal', 'ff3b22', rough=.6, kind=LAMP))
            S.lamp(-.25, 2.36, .16, .55, night.LAMP_TINT)
        # 벽의 얼룩과 물길
        for a, w in ((0, Z), (PI / 2, X), (PI, Z), (-PI / 2, X)):
            with S.at(0, 0, 0, a), S.at(0, 0, w):
                for i in range(3):
                    x = rng.uniform(-1.7, 1.7)
                    S.sign(('stain1', 'stain2')[i % 2], x, H - .95 - rng.uniform(0, .5), .004, 1.4, rng.uniform(1.2, 1.9))
                S.sign('stain1', rng.uniform(-1.2, 1.2), .55, .004, 2.2, 1.0)
        for s in (-1, 1):                      # 옥상의 물이 내려오는 관(뒷벽 모서리)
            pipe(S, [(s * (X - .16), H - .3, Z + .09), (s * (X - .16), .25, Z + .09), (s * (X - .16), .10, Z + .30)], S.mat('metal', '8f948c', rough=.7, metal=.3), .042, 10, .08)
            with S.of(lod=1):
                for y in (1.2, 3.0, 4.8):
                    S.box(s * (X - .16) - .06, y, Z, s * (X - .16) + .06, y + .035, Z + .14, S.mat('metal', '6f746c', rough=.8, metal=.3))
        # 계단: 벽마다 열두 단(2 m씩). 벽을 볼 때 오른쪽에서 왼쪽으로 오름: u가 오르는 쪽
        up = H / 3 / STEPS
        br, nose = S.mat('metal', '5e6664', rough=.7, metal=.5), S.mat('metal', '8d928f', rough=.6, metal=.6)
        for k in range(3):
            y0 = H / 3 * k
            with S.at(0, 0, 0, (-PI / 2, PI, PI / 2)[k]):                # 왼쪽 벽, 앞벽, 오른쪽 벽
                w = X if k != 1 else Z
                us = -w + (1.0 if k == 0 else 0.0)
                ue = us + STEPS * TREAD
                for i in range(STEPS):
                    u, y = us + i * TREAD, y0 + up * (i + 1)
                    S.box(-u, y - .055, w, -u - TREAD - .03, y, w + WIDE, step, b=.006, skip='z')
                    S.box(-u - .012, y - up, w, -u - .05, y - .05, w + WIDE - .01, step, skip='zyY')
                    S.solid(-u - TREAD, max(y0 - .1, y - .34), w, -u, y, w + WIDE, 'step')
                    S.solid(-u - TREAD, y - .1, w + WIDE - .07, -u, y + 1.1, w + WIDE + .02, 'grate')
                    with S.of(lod=1):                                    # 앞코의 쇠
                        S.box(-u + .004, y - .02, w + .02, -u - .035, y + .003, w + WIDE - .02, nose, skip='z')
                for zz in (w + .03, w + WIDE - .07):                     # 옆판(비스듬한 보)
                    S.prism([(-us + .02, y0 - .10), (-us - .30, y0 - .10), (-ue, y0 + H / 3 - .20), (-ue, y0 + H / 3), (-ue + TREAD, y0 + H / 3 - .055), (-us + .02, y0 + up - .055)], zz, zz + .05, br, ax='z')
                # 모퉁이의 넓은 판(마지막 것은 옥상 문 앞)
                u1, y = (w + WIDE if k < 2 else w), H / 3 * (k + 1)
                S.box(-ue, y - .14, w, -u1, y, w + WIDE, step, b=.01)
                S.solid(-u1, y - .3, w, -ue, y, w + WIDE, 'step')
                S.solid(-u1, y - .1, w + WIDE - .07, -ue, y + 1.1, w + WIDE + .02, 'grate')
                if k < 2:
                    S.solid(-u1 - .02, y - .1, w, -u1 + .07, y + 1.1, w + WIDE, 'grate')
                else:
                    S.solid(-u1 - .02, y - .1, w - .1, -u1 + .07, y + 1.1, w + WIDE, 'grate')
                for q in (ue + .12, u1 - .12):                           # 벽에서 나온 받침
                    S.box(-q - .035, y - .26, w, -q + .035, y - .14, w + WIDE - .08, br, skip='z')
                    S.tube([(-q, y - .95, w + .02), (-q, y - .24, w + WIDE - .20)], .028, br, n=8)
                for i in (3, 8):
                    q, yy = us + (i + .5) * TREAD, y0 + up * (i + .4) - .1
                    if yy < .8:
                        continue
                    S.box(-q - .03, yy - .1, w, -q + .03, yy, w + WIDE - .1, br, skip='z')
                    S.tube([(-q, yy - .75, w + .02), (-q, yy - .08, w + WIDE - .22)], .024, br, n=8)
                # 은색 난간: 바깥쪽을 따라 오르고 모퉁이에서 꺾임
                e = w + WIDE - .05
                railing(S, [(-us - .05, y0 + up, e)] + [(-us - (i + .5) * TREAD, y0 + up * (i + 1), e) for i in (3, 6, 9)] + [(-ue - .06, y, e)], sil, 1.02, foot=False)
                railing(S, [(-ue - .06, y, e), (-u1 + .05, y, e), (-u1 + .05, y, w + (.10 if k < 2 else .02))], sil, 1.02)
                with S.of(lod=1):                                        # 벽 쪽의 손잡이
                    pipe(S, [(-us, y0 + up + .92, w + .07), (-ue, y + .92, w + .07)], sil, .020, 8)
        # 옥상의 은색 울타리: 계단이 닿는 오른쪽 뒤만 비움
        g0, g1 = Z - 1.02, Z - .10             # 비울 데(오른쪽 벽의 z)
        e = X - .07
        y = H
        def side(a, b, n):
            return [tuple(np.array(a, float) + (np.array(b, float) - np.array(a, float)) * i / n) for i in range(n + 1)]
        P = side((e, y, g0), (e, y, -Z + .07), 3) + side((e, y, -Z + .07), (-e, y, -Z + .07), 4)[1:] + side((-e, y, -Z + .07), (-e, y, Z - .07), 4)[1:] + side((-e, y, Z - .07), (e, y, Z - .07), 4)[1:]
        railing(S, P, sil, 1.10)
        k = S.mat('metal', 'b9bec2', rough=.5, metal=.7)
        S.box(-X, H, -Z, X, H + .10, -Z + .035, k, skip='y')
        S.box(-X, H, Z - .035, X, H + .10, Z, k, skip='y')
        S.box(-X, H, -Z, -X + .035, H + .10, Z, k, skip='y')
        S.box(X - .035, H, -Z, X, H + .10, g0, k, skip='y')
        for a in ((-X, -Z, X, -Z + .14), (-X, Z - .14, X, Z), (-X, -Z, -X + .14, Z), (X - .14, -Z, X, g0)):
            S.solid(a[0], H, a[1], a[2], H + 1.12, a[3], 'grate')
        # 옥상에 놓인 것
        S.prop('old_military_crate', -1.75, H, 1.55, .15, solid='wood')
        S.prop('old_military_crate', -1.72, H + .30, 1.58, .05)
        S.prop('wooden_military_crate', -1.55, H, -1.72, 0.04, solid='wood')
        S.prop('vintage_radio_transceiver', -1.55, H + .46, -1.72, PI + .3)
        S.prop('ammo_box', .3, H, 2.02, 1.2)
        with S.at(1.9, H, -2.05):
            S.box(-.02, 0, -.02, .02, 1.7, .02, S.mat('metal', '6d726c', rough=.7, metal=.4))
            S.box(-.20, 1.45, -.012, .20, 1.70, .012, S.mat('metal', '59604f', rough=.8), b=.004)
        # 아래의 것: 벽에 기댄 상자, 물통, 머리 조심
        with S.at(0, 0, -Z - .02, PI):
            S.sign('head', -1.55, 1.62, .004, .9, .28)
        S.prop('Barrel_01', 2.05, 0, Z + .85, .4, solid='metal')
        S.prop('Barrel_01', 1.45, 0, Z + 1.05, 1.9, solid='metal')
        S.prop('metal_jerrycan_green', 1.0, 0, Z + .62, .2)


# ---------------------------------------------------------------- 지휘 천막, 확성기, 탄약 더미
def dugout(S, rng, x, z, a):
    """모래주머니로 두른 낮은 통신 진지: 물결 지붕 위에 흙과 위장망. 안에 상자 위의 무전기."""
    with S.at(x, TOP, z, a):
        w, d = 1.9, 1.5
        for q in ([(-w, d), (-w, -d), (w, -d), (w, d)],):
            bags(S, rng, q, 9, solid=False)
        bags(S, rng, [(-w - .36, d - .1), (-w - .36, -d - .36), (w + .36, -d - .36), (w + .36, d - .1)], 5, solid=False, tint='94835f')
        S.solid(-w - .5, 0, -d - .5, -w + .2, 1.5, d + .1, 'sandbag')
        S.solid(w - .2, 0, -d - .5, w + .5, 1.5, d + .1, 'sandbag')
        S.solid(-w, 0, -d - .5, w, 1.5, -d + .2, 'sandbag')
        wd = S.mat('wood', '6b5a48')
        for sx in (-1, 1):
            for sz in (-1, 1):
                S.box(sx * (w - .32) - .06, 0, sz * (d - .32) - .06, sx * (w - .32) + .06, 1.78 + (.12 if sz > 0 else 0), sz * (d - .32) + .06, wd, b=.008, skip='y')
        for sx in (-1, 1):
            with S.at(sx * (w - .32), 1.80, 0, R=turn('x', -.04)):
                S.box(-.05, 0, -d - .25, .05, .12, d + .25, wd, b=.008)
        c = S.mat('corrugated', '6b6f66', rough=.9, metal=.3)
        with S.at(0, 1.96, 0, R=turn('x', -.04)):
            n = 44
            R = []
            for zz in (-d - .45, d + .45):
                R.append([(-w - .35 + (2 * w + .7) * i / n, .022 * math.cos(i * PI / 2), zz) for i in range(n + 1)])
            S.skin(R, c, close=False, two=True)
            S.solid(-w - .35, -.06, -d - .4, w + .35, .28, d + .4, 'sandbag')
            for i in range(26):               # 지붕을 누른 주머니
                with S.at(rng.uniform(-w, w), .03, rng.uniform(-d, d * .7), rng.uniform(0, 3.1)):
                    bag(S, S.mat('burlap', ('a08d68', '94835f', '8a7a5a')[i % 3], rough=1.1), rng)
        S.prop('wooden_military_crate', 0, 0, -.75, 0, solid='wood')
        S.prop('wooden_military_crate', 0, .46, -.75, 0.02)
        S.prop('vintage_radio_transceiver', -.2, .92, -.78, PI + PI + .1)
        S.prop('old_military_crate', -1.05, 0, .1, 1.5, solid='wood')
        with S.of(lod=1):
            S.box(.30, 1.52, -1.02, .42, 1.60, -.90, S.mat('metal', '4c5047', rough=.8), b=.01)
            S.box(.32, 1.505, -1.0, .40, 1.522, -.92, S.mat('metal', 'ff3b22', rough=.6, kind=LAMP))
        S.lamp(.36, 1.42, -.95, .55, night.LAMP_TINT)


def horns(S, x, z, a):
    """확성기 둘을 단 기둥."""
    m, g = S.mat('metal', '7f857f', rough=.7, metal=.4), S.mat('plaster', '7b8068', rough=.8)
    with S.at(x, TOP, z, a):
        S.cyl(0, 0, 0, .15, .32, S.mat('concrete', '9b978b'), n=12)
        S.tube([(0, .2, 0), (0, 5.6, 0)], .055, m, n=10)
        S.solid(-.14, 0, -.14, .14, 5.6, .14, 'steel')
        for i, q in enumerate((-.55, .75)):
            with S.at(0, 5.05 + .42 * i, 0, q):
                S.box(-.03, -.03, 0, .03, .03, .22, m)
                S.lathe([(.05, .02), (.085, .03), (.095, .16), (.05, .20), (.07, .28), (.13, .42), (.21, .54), (.285, .62), (.292, .635), (.28, .632), (.20, .545), (.12, .43), (.06, .30), (.001, .28)], g, n=22, ax='z', c=(0, 0, .12))
        with S.of(lod=1):
            S.box(-.14, 1.25, .05, .14, 1.72, .20, S.mat('metal', '6d7568', rough=.8, metal=.2), b=.012)
            S.tube([(0, 1.7, .10), (.05, 3.2, .07), (.04, 5.1, .06)], .010, S.mat('burlap', '1c1c1b', rough=1.0), n=6, caps=False)


def stack(S, rng, x, z, a, n=2):
    """방수포를 덮은 탄약 상자 더미."""
    with S.at(x, TOP, z, a):
        w, h, d = .72 * n, 1.02, .95
        t = S.mat('burlap', '4f5540', rough=1.0, kind=CLOTH, scale=2.2)
        K, M = 26, 18
        hz = []
        for j in range(M + 1):
            row = []
            for i in range(K + 1):
                u, v = -1 + 2 * i / K, -1 + 2 * j / M
                X, Z = u * (w + .34), v * (d + .30)
                e = max(0.0, max(abs(X) - w + .04, abs(Z) - d + .04))
                y = h if e <= 0 else max(.02, h - (e / .30) ** .8 * h * 1.05)
                y += .035 * math.sin(X * 6.1 + 1.3 * math.sin(Z * 4)) * (1 if e <= 0 else .4) + (.02 * math.sin(7 * X + 9 * Z) if e > 0 else 0)
                row.append((X * (1 - .06 * (h - y) / h), y, Z * (1 - .06 * (h - y) / h)))
            hz.append(row)
        S.skin(hz, t, close=False, flip=True, two=False)
        S.solid(-w, 0, -d, w, h, d, 'wood')
        r = S.mat('burlap', '8d8264', rough=1.0)
        for s in (-.45, .45):
            S.tube([(s * w, .05, d + .22), (s * w, h * .55, d + .10), (s * w, h + .05, d * .9), (s * w, h + .05, -d * .9), (s * w, h * .55, -d - .10), (s * w, .05, -d - .22)], .013, r, n=6, bend=.1)


# ---------------------------------------------------------------- 둘레의 철조망
def coil(S, rng, pts, r=.46, G=None, pitch=.34, stakes=True):
    """윤형 철조망: 말린 가시철사와 말뚝. pts: (x, z)."""
    p = curve(pts, 10) if len(pts) > 2 else np.array(pts, float)
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    L = d[-1]
    m, st = S.mat('metal', '9ba09c', rough=.5, metal=.7), S.mat('metal', '5a4a3c', rough=1.0, metal=.3)

    def at(s):
        x, z = np.interp(s, d, p[:, 0]), np.interp(s, d, p[:, 1])
        x2, z2 = np.interp(s + .2, d, p[:, 0]), np.interp(s + .2, d, p[:, 1])
        t = np.array([x2 - x, z2 - z]) if s + .2 < L else np.array([x - np.interp(s - .2, d, p[:, 0]), z - np.interp(s - .2, d, p[:, 1])])
        t = t / max(1e-9, np.linalg.norm(t))
        y = TOP if G is None else float(G.height(x, z))
        return np.array([x, y, z]), np.array([-t[1], 0, t[0]]), np.array([t[0], 0, t[1]])
    for lod, k in ((3, 15), (4, 7)):
        with S.of(lod=lod):
            n = int(L / pitch * k)
            path = []
            for i in range(n + 1):
                s = L * i / n
                o, u, f = at(s)
                a = 2 * PI * i / k
                q = r * (1 + .07 * math.sin(s * 2.3) + .05 * math.sin(s * 5.1 + 1))
                path.append(o + [0, r * .93, 0] + u * q * math.cos(a) + np.array([0, 1.0, 0]) * q * math.sin(a) + f * .10 * math.sin(a * .5 + s))
            for i in range(0, n, 60):
                S.tube(path[i:i + 61], .0048 if lod == 3 else .009, m, n=3, caps=False)
            if lod == 3:                       # 가시
                for i in range(0, n, 2):
                    c, e = path[i], rng.normal(0, 1, 3)
                    e /= np.linalg.norm(e)
                    w = np.cross(e, path[min(i + 1, n)] - path[max(i - 1, 0)])
                    w /= max(1e-9, np.linalg.norm(w))
                    S.poly([c - e * .026, c + w * .006, c + e * .026, c - w * .006], m, two=True)
    if stakes:
        for s in np.arange(.3, L, 2.4):
            o, u, _ = at(min(s, L - .05))
            S.box(o[0] - .022, o[1] - .2, o[2] - .022, o[0] + .022, o[1] + r * 2 + .12, o[2] + .022, st, b=.004)
        for h in (r * .93, r * 1.9):
            S.tube([at(min(L, s))[0] + [0, h, 0] for s in np.append(np.arange(0, L, 2.4), L)], .004, m, n=3, caps=False)


FENCE = [(-27.0, -6.4), (-27.0, 27.0), (-3.6, 27.0)], [(3.6, 27.0), (31.0, 27.0), (31.0, -6.4)]      # 뒤는 닫힌 문
FRONT = [(-27.0, -6.6), (-22, -7.7), (-12, -7.5), (0, -8.0), (12, -7.6), (23, -7.6), (31.0, -6.6)]


def bounds(S, rng, G):
    with S.at(0, TOP, 0):
        for i, q in enumerate(FENCE):
            fence(S, q, 2.35, arms=(-1, -1)[i], step=2.6)
        gate_leaf(S, -3.55, 27.0, 0, 3.5, 2.15)
        gate_leaf(S, 3.55, 27.0, PI, 3.5, 2.15)
        for s in (-1, 1):
            S.box(s * 3.58 - .10, 0, 26.90, s * 3.58 + .10, 2.6, 27.10, S.mat('concrete', '9a968a'), b=.015, skip='y')
        S.sign('keep', -1.75, 1.25, 27.045, 1.0, .62)
        S.sign('keep', -1.75, 1.25, 26.955, 1.0, .62, PI)
    coil(S, rng, FRONT, .47)
    coil(S, rng, [(x, z - .62) for x, z in FRONT], .42)
    for a, b in zip(FRONT, FRONT[1:]):         # 앞의 막이(넘어갈 수 없는 철조망)
        d = np.array(b) - np.array(a)
        l = float(np.linalg.norm(d))
        with S.at((a[0] + b[0]) / 2, TOP, (a[1] + b[1]) / 2, math.atan2(-d[1], d[0])):
            S.solid(-l / 2, 0, -.3, l / 2, 1.0, .3, 'grate')
    with S.at(0, TOP, 0):
        for x, z, a in ((-20.5, -7.15, PI), (12.3, -7.1, PI)):
            with S.at(x, 0, z + .75, 0):
                S.tube([(0, 0, 0), (0, .95, 0)], .02, S.mat('metal', '8c9292', rough=.7, metal=.4), n=8)
                S.box(-.26, .56, -.012, .26, .90, .0, S.mat('metal', '8f9490', rough=.8), b=.003)
                S.sign('wire', 0, .73, .003, .50, .32)
                with S.at(0, 0, -.013, PI):
                    S.sign('wire', 0, .73, .003, .50, .32)


# ---------------------------------------------------------------- 뒤의 길
def road(S, G):
    p = curve(ROAD, 10)
    p = p[(p[:, 0] > -330) & (p[:, 0] < 420)]
    a = S.mat('asphalt', '4b4a49')
    d = np.gradient(p, axis=0)
    n = np.stack([-d[:, 1], d[:, 0]], 1) / np.linalg.norm(d, axis=1)[:, None]
    k = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    R, U = [], []
    y = along(G.road, p[:, 0], p[:, 1])[1][:, 0]
    for w in (3.3, 1.1, -1.1, -3.3):
        q = p + n * w
        R.append(np.stack([q[:, 0], y + .05 - .012 * abs(w), q[:, 1]], 1))
        U.append(np.stack([np.full(len(k), w), k], 1))
    S.skin(np.array(R), a, close=False, uv=U, flip=False)
    m = S.mat('plaster', 'c9c4b2', rough=.9)
    s = 4.0
    while s < k[-1] - 4:                       # 가운데의 끊긴 줄
        L = [np.array([np.interp(t, k, p[:, 0]), np.interp(t, k, y) + .062, np.interp(t, k, p[:, 1])]) for t in (s, s + 1.5, s + 3.0)]
        w = np.array([np.interp(s, k, n[:, 0]), 0, np.interp(s, k, n[:, 1])]) * .06
        S.skin(np.array([[q + w for q in L], [q - w for q in L]]), m, close=False)
        s += 8.0


# ---------------------------------------------------------------- 먼 데: 바닷가 철책과 초소, 방파제, 등대, 항구
def beach_fence(S, rng, G):
    """모래사장 위쪽을 따라가는 해안 철책: 콘크리트 기둥, 철망, 위의 말린 철조망(멀리서 보는 것이라 거침)."""
    c, w = S.mat('concrete', 'a29d90'), S.mat('metal', '868d8a', rough=.7, metal=.4)
    X = np.arange(-470, -31, 3.0)
    sh = curve(SHORE)
    P = []
    for x in X:
        z = float(np.interp(x, sh[:, 0], sh[:, 1])) + 27.0 + 1.6 * math.sin(x * .031) + 1.2 * math.sin(x * .11)
        P.append((x, float(G.height(x, z)), z))
    P = np.array(P)
    for i, (x, y, z) in enumerate(P):
        S.box(x - .07, y - .3, z - .07, x + .07, y + 2.7, z + .07, c, skip='y')
        S.tube([(x, y + 2.65, z), (x, y + 3.05, z - .35)], .03, c, n=4, caps=False)
    for a, b in zip(P, P[1:]):
        l = float(np.linalg.norm(b - a))
        q = np.array([a + [0, .1, 0], b + [0, .1, 0], b + [0, 2.6, 0], a + [0, 2.6, 0]])
        S.wires.append((q, np.array([[0, 0], [l, 0], [l, -2.5], [0, -2.5]])))
        for h, o in ((2.62, 0), (2.85, -.18), (3.04, -.35)):
            S.tube([a + [0, h, o], b + [0, h, o]], .014, w, n=3, caps=False)
    # 초소 둘
    for x in (-88.0, -262.0):
        z = float(np.interp(x, sh[:, 0], sh[:, 1])) + 31.5
        post(S, rng, x, float(G.height(x, z)), z, PI)


def post(S, rng, x, y, z, a):
    """경계 초소: 콘크리트 상자, 바다 쪽의 긴 틈, 모래주머니를 얹은 지붕."""
    m, k = S.mat('concrete', '7f7d70'), S.mat('burlap', '15171a', rough=1.0)
    with S.at(x, y, z, a):
        S.box(-1.5, -.8, -1.4, 1.5, 1.05, 1.4, m, b=.02, skip='y')
        S.box(-1.5, 1.05, -1.4, 1.5, 1.50, 1.2, k, skip='yY')
        for sx in (-1.38, 1.38):
            for sz in (-1.28, 1.28):
                S.box(sx - .12, 1.05, sz - .12, sx + .12, 1.52, sz + .12, m)
        S.box(-1.8, 1.50, -1.65, 1.8, 1.74, 1.75, m, b=.02)
        for i in range(7):
            S.box(-1.65 + i * .48, 1.74, 1.18, -1.65 + i * .48 + .44, 1.90, 1.52, S.mat('burlap', '94835f', rough=1.1), b=.03, skip='y')


def tetrapod(S, m, r=1.0):
    """네 발 콘크리트 덩이(옆에서 볼 때 물결을 깨는 것)."""
    D = [np.array(d, float) / math.sqrt(3) for d in ((1, 1, 1), (-1, -1, 1), (-1, 1, -1), (1, -1, -1))]
    for d in D:
        u = np.cross(d, [0, 1.0, 0])
        u /= np.linalg.norm(u)
        w = np.cross(d, u)
        a = np.arange(9) * 2 * PI / 9
        R = [d * h * r + r * q * (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w) for h, q in ((.0, .50), (.45, .44), (1.02, .33), (1.10, .26))]
        S.skin(np.array(R), m)
        S.poly(R[-1], m)


MOLE = [(292, -26), (300, -70), (312, -120), (334, -168), (372, -208), (420, -232)]      # 방파제


def harbour(S, rng, G):
    """오른쪽의 방파제와 꺼진 등대, 부두, 어선, 불 꺼진 집들."""
    c, d = S.mat('concrete', '8b877b'), S.mat('concrete', '6f6c62')
    p = curve(MOLE, 6)
    n = np.gradient(p, axis=0)
    n = np.stack([-n[:, 1], n[:, 0]], 1) / np.linalg.norm(n, axis=1)[:, None]
    R = [np.stack([(p + n * w)[:, 0], np.full(len(p), h), (p + n * w)[:, 1]], 1) for w, h in ((5.2, -3.0), (3.4, 2.4), (3.0, 2.5), (3.0, 4.4), (2.2, 4.4), (2.2, 2.5), (-3.4, 2.5), (-5.0, -3.0))]
    R = np.array(R)
    S.skin(R, c, close=False, smooth=False)
    S.poly(R[:, -1], c, two=True)
    # 끝의 등대: 흰 몸, 붉은 띠, 꺼진 등
    e = p[-1]
    w, r = S.mat('plaster', 'c9c7bd'), S.mat('plaster', '9a2f26')
    with S.at(e[0], 0, e[1]):
        S.cyl(0, -3, 0, 6.2, 2.9, c, n=20, r1=5.6)
        S.lathe([(1.9, 2.9), (1.75, 4.2), (1.62, 5.4)], w, n=20)
        S.lathe([(1.62, 5.4), (1.48, 7.0)], r, n=20)
        S.lathe([(1.48, 7.0), (1.30, 9.4)], w, n=20)
        S.lathe([(1.30, 9.4), (1.75, 9.7), (1.75, 9.95), (.001, 9.95)], c, n=20, smooth=False)
        S.lathe([(.95, 9.95), (.95, 11.5)], S.mat('burlap', '20262b', rough=.3), n=12)
        S.lathe([(1.15, 11.5), (.6, 12.1), (.1, 12.5), (.02, 13.2)], r, n=16)
        rail(S, [(1.6 * math.cos(t), 9.95, 1.6 * math.sin(t)) for t in np.arange(12) * PI / 6], .95, True, S.mat('metal', '8c9292', rough=.7, metal=.4), r=.03)
    # 부두
    for x0, z0, x1, z1 in ((318, -34, 420, -20), (420, -44, 432, 10)):
        S.box(x0, -4, z0, x1, 1.7, z1, d, skip='y')
    for x in np.arange(322, 418, 8.0):
        S.cyl(x, 1.7, -33, .22, 2.1, S.mat('metal', '3a3d3e', rough=.8), n=8)
    # 어선 여섯
    for i, (x, z, a) in enumerate(((338, -39.5, .02), (356, -39.8, -.03), (377, -39.4, .05), (396, -40, 0), (437, -26, PI / 2), (437, -6, PI / 2 + .04))):
        boat(S, rng, x, z, a, i)
    # 집
    for i in range(17):
        x, z = 306 + (i % 9) * 15.5 + rng.uniform(-3, 3), 2 + 22 * (i // 9) + rng.uniform(-3, 3)
        y = float(G.height(x, z)) - .4
        house(S, rng, x, y, z, rng.uniform(-.2, .2) + (PI if i // 9 else 0), i)


def boat(S, rng, x, z, a, i):
    hull, up, dk = S.mat('plaster', ('c3c6c4', '4d6f8a', 'b9bdb8')[i % 3]), S.mat('plaster', 'cfd1cb'), S.mat('wood', '6d6458')
    with S.at(x, -.12 + .06 * math.sin(i), z, a, R=None):
        L, B = 6.2 + (i % 3), 1.75
        sec = []
        for t in np.linspace(-1, 1, 11):       # 선체: 앞(+x)이 뾰족하고 들림
            b = B * (1 - max(0, t - .15) ** 2 * 1.32) * (.88 + .12 * min(1, (t + 1) * 3))
            h = 1.15 + .85 * max(0, t) ** 2
            sec.append([(t * L, h, -b), (t * L, .15, -b * .86), (t * L, -.8, -b * .3), (t * L, -.8, b * .3), (t * L, .15, b * .86), (t * L, h, b)])
        S.skin(np.array(sec), hull, close=False, flip=True)
        q = np.array(sec)
        S.skin(np.stack([q[:, 0] - [0, .18, 0], q[:, 5] - [0, .18, 0]]), dk, close=False)
        S.poly(q[0], hull, two=True)
        S.box(-L * .55, 1.0, -1.05, -L * .05, 3.0, 1.05, up, b=.05, skip='y')
        S.box(-L * .53, 2.05, -1.07, -L * .07, 2.65, 1.07, S.mat('burlap', '1b2024', rough=.3))
        S.box(-L * .60, 3.0, -1.25, L * .02, 3.12, 1.25, up, b=.02)
        m = S.mat('metal', '8c9292', rough=.7, metal=.4)
        S.tube([(-L * .3, 3.1, 0), (-L * .3, 6.2, 0)], .05, m, n=6)
        S.tube([(L * .45, 1.1, 0), (L * .45, 4.4, 0)], .045, m, n=6)
        S.tube([(-L * .3, 5.6, 0), (L * .45, 4.3, 0), (L * .97, 2.0, 0)], .012, m, n=3)


def house(S, rng, x, y, z, a, i):
    w, d, h = rng.uniform(3.6, 5.2), rng.uniform(3.0, 4.0), rng.choice([2.9, 2.9, 5.6])
    m, rf = S.mat('plaster', ('b9b3a2', 'a8a79f', 'b3a68f')[i % 3]), S.mat('corrugated', ('6d3f34', '3f5568', '4d5a50', '5d5f60')[i % 4])
    dk = S.mat('burlap', '14181b', rough=.4)
    with S.at(x, y, z, a):
        S.box(-w, 0, -d, w, h, d, m, skip='yY')
        if i % 3:
            t = 1.25
            S.prism([(-d - .5, h - .1), (d + .5, h - .1), (0, h + t)], -w - .35, w + .35, rf, ax='x')
        else:
            S.box(-w - .2, h, -d - .2, w + .2, h + .5, d + .2, m, skip='y')
        for fl in range(int(h // 2.7)):
            for k in (-.55, .05, .55):
                S.box(k * w - .6, fl * 2.8 + 1.0, -d - .02, k * w + .6, fl * 2.8 + 2.1, -d, dk, skip='Z')


# ---------------------------------------------------------------- 바위와 나무
def rocks(S, rng, G):
    """갯바위: 언덕 발치, 곶의 둘레, 물속에서 솟은 것."""
    def put(n, x, z, s, sink=.25, a=None, tilt=.12, zone=None):
        y = float(G.height(x, z))
        h = SIZES[n][1][1] * s
        R = yaw(rng.uniform(0, 2 * PI) if a is None else a) @ turn('x', rng.normal(0, tilt)) @ turn('z', rng.normal(0, tilt))
        z_ = zone or ('rock_l' if x < -34 else 'rock_m' if x < 40 else 'rock_r')
        with S.of(zone=z_):
            S.prop(n, x, max(y, -2.2) - h * sink, z, 0, s, R=R)
    small, big = ('rock2', 'rock3', 'rock4', 'rock5'), ('cliff1', 'cliff2')
    # 곶의 줄기: 큰 바위벽을 등마루를 따라 겹쳐 세움
    sp = curve([(q[0], q[1]) for q in SPUR], 8)
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(sp, axis=0), axis=1))])
    for s in np.arange(6, d[-1], 6.5):
        x, z = np.interp(s, d, sp[:, 0]), np.interp(s, d, sp[:, 1])
        t = np.array([np.interp(s + 1, d, sp[:, 0]) - x, np.interp(s + 1, d, sp[:, 1]) - z])
        t /= max(1e-9, np.linalg.norm(t))
        o = np.array([-t[1], t[0]])
        a = math.atan2(-t[1], t[0])
        for sd in (-1, 1):                     # -1: 바다(왼쪽 위), 1: 뭍
            if sd > 0 and rng.random() < .45:
                continue
            w = rng.uniform(7.0, 12.5)
            q = np.array([x, z]) - o * sd * w
            if 30 < q[0] < 39.4 and q[1] > -6:
                q[0] = 39.4 + .4 * (q[0] - 30) / 9.4                           # (울타리 동쪽의 평평한 데는 비호가 서는 자리라 비워 둠)
            put(big[rng.integers(2)], q[0], q[1], rng.uniform(.55, 1.05), .42, a + (0 if sd > 0 else PI) + rng.normal(0, .35), .10)
    for i in range(150):                       # 둘레에 흩어진 것
        s = rng.uniform(0, d[-1] + 10)
        x, z = np.interp(s, d, sp[:, 0]) + rng.normal(0, 11), np.interp(s, d, sp[:, 1]) + rng.normal(0, 9)
        if s > d[-1]:
            x, z = 158 + rng.normal(0, 12), -114 + rng.normal(0, 10)
        h = float(G.height(x, z))
        if h > 9 or abs(x) < 30 and z > -9:
            continue
        put(small[rng.integers(4)], x, z, rng.uniform(.6, 2.1) * (1.3 if h < 1 else 1), .30)
    for i in range(64):                        # 언덕 발치와 비탈
        x, z = rng.uniform(-60, 36), rng.uniform(-36, -13)
        h = float(G.height(x, z))
        if not .8 < h < 11 or rng.random() > ramp(-70, -10, x) + .25:
            continue
        put(small[rng.integers(4)], x, z, rng.uniform(.45, 1.5) * (1.25 if h < 4 else .8), .34)
    for x, z, s in ((-22, -24, .62), (14, -24.5, .75), (30, -27, .85), (-3, -23.5, .5), (43, -34, .8)):
        put(big[rng.integers(2)], x, z, s, .40, rng.uniform(-.4, .4) + PI, .08)
    for x, z in ((62, -66), (80, -78), (98, -92), (176, -126), (146, -136), (120, -118), (50, -58)):      # 물에서 솟은 것
        for i in range(3):
            put(small[rng.integers(4)], x + rng.normal(0, 5), z + rng.normal(0, 4), rng.uniform(1.4, 3.0), .30)


def trees(S, rng, G):
    """소나무: 가까운 것은 모양이 있는 것으로, 먼 것은 판으로. (x, z, 키, 무엇)"""
    near, far = [], []

    def free(x, z, r):
        if -33 < x < 37 and -12 < z < 32:
            return False
        rd = np.hypot(p[:, 0] - x, p[:, 1] - z).min()
        return rd > r
    p = curve(ROAD, 10)
    tries = 0
    while len(near) < 74 and tries < 6000:
        tries += 1
        x, z = rng.uniform(-105, 110), rng.uniform(12, 92)
        if not free(x, z, 5.2) or any((x - q[0]) ** 2 + (z - q[1]) ** 2 < 13 for q in near):
            continue
        h, q = G.parts(np.array([x]), np.array([z]))
        if h[0] < 4.5 or q['rock'][0] > .3 or q['D'][0] < 30:
            continue
        if fbm(x, z, 26, 2, 12) < .40:
            continue
        near.append((round(x, 2), round(z, 2), round(rng.uniform(6.5, 11.5), 2), int(rng.integers(3))))
    N = 5200
    r = 95 + 1500 * rng.random(N * 5) ** 1.7
    a = rng.uniform(-PI, PI, N * 5)
    x, z = r * np.sin(a), 20 + r * np.cos(a)
    h, q = G.parts(x, z)
    ok = (h > 3.4) & (q['D'] > 34) & (q['rock'] < .3) & (fbm(x, z, 90, 3, 14) > .44)
    ok &= ~((x > 290) & (x < 450) & (z < 40)) & (np.min(np.hypot(p[:, 0][None] - x[:, None], p[:, 1][None] - z[:, None]), 1) > 6)
    x, z, h = x[ok][:N], z[ok][:N], h[ok][:N]
    for i in range(len(x)):
        far.append((round(float(x[i]), 1), round(float(h[i]) - .3, 1), round(float(z[i]), 1), round(float(rng.uniform(6.5, 12.5)), 1), int(rng.integers(3))))
    # 산등성이: 발칸에서 볼 때 하늘과 맞닿는 선과 그 바로 앞에 빽빽하게(드문드문 서면 핀을 꽂은 것처럼 보임). 난수는 따로(뒤에 오는 것들의 차례가 그대로이게)
    g = np.random.default_rng(88)
    b = np.arange(-PI, PI, .0040)
    b += g.uniform(-.0017, .0017, len(b))
    rr = np.arange(185, 1500, 6.)
    x, z = rr[None] * np.sin(b)[:, None], rr[None] * np.cos(b)[:, None]
    h, q = G.parts(x.ravel(), z.ravel())
    h = h.reshape(x.shape)
    j = np.argmax((h - 17) / rr[None], 1)
    for back in (0., 9., 20.):                                                                   # (맨 위, 그 앞 두 줄)
        r = rr[j] - back + g.uniform(-5, 5, len(b))
        a = b + g.uniform(-.0015, .0015, len(b))
        x, z = r * np.sin(a), r * np.cos(a)
        h, q = G.parts(x, z)
        ok = (h > 9) & (q['rock'] < .3) & (q['D'] > 20) & (fbm(x, z, 70, 3, 15) > .36)
        for i in np.nonzero(ok)[0]:
            far.append((round(float(x[i]), 1), round(float(h[i]) - .3, 1), round(float(z[i]), 1), round(float(g.uniform(6., 11.)), 1), int(g.integers(3))))
    S.trees, S.far = near, far


def build(only=None):
    rng = np.random.default_rng(12)
    S, G = Site(), Coast()
    want = lambda k: only is None or k in only
    if want('ring'):
        x, z, a = GUNS[1]
        with S.at(x, TOP, z), S.of(zone='ring'):
            ring(S, rng)
    with S.of(zone='top'):
        if want('guns'):
            for k, (x, z, a) in enumerate(GUNS):
                gun_things(S, rng, k, x, z, a)
        if want('things'):
            dugout(S, rng, -16.5, 15.5, PI + .25)
            horns(S, 9.6, 15.8, PI - .2)
            stack(S, rng, 14.6, 13.6, .12)
            stack(S, rng, -9.4, 23.6, -.2, 1)
            with S.at(18.5, TOP, 20.5, -.4):
                S.prop('portable_generator', 0, 0, 0, 0, solid='metal')
                S.prop('metal_jerrycan_green', .8, 0, .2, .4)
                S.prop('metal_jerrycan_green', .85, 0, -.1, 1.0)
            with S.at(14.6, TOP, 11.9, 0):
                S.tube([(0, 0, 0), (0, 1.25, 0)], .025, S.mat('metal', '8c9292', rough=.7, metal=.4), n=8)
                S.box(-.36, .80, -.012, .36, 1.28, 0, S.mat('metal', '8f9490', rough=.8), b=.003)
                with S.at(0, 0, -.013, PI):
                    S.sign('ammo', 0, 1.04, .003, .70, .46)
                S.sign('light', 0, 1.04, .003, .70, .22)
            for x, z, a, k, w, h in ((-6, 6.4, 1.5, 'foot', 5.2, 1.5), (6, 6.8, 1.62, 'foot', 5.2, 1.5), (-2.6, 10.5, .5, 'foot', 6.0, 1.7), (12.5, 8.6, -.4, 'foot', 6.0, 1.6), (-12.2, 9.4, .5, 'foot', 6.0, 1.6), (0, 25.0, .02, 'tread', 7.0, 1.3), (17.9, 21.2, .3, 'oil', 1.3, 1.3)):
                S.sign(k, x, TOP + .035, z, w, h, R=yaw(a) @ turn('x', -PI / 2))
        if want('fence'):
            bounds(S, rng, G)
    if want('block'):
        with S.of(zone='block'):
            block(S, rng)
    if want('road'):
        with S.of(zone='road'):
            road(S, G)
    if want('far'):
        with S.of(zone='shorefence'):
            beach_fence(S, rng, G)
        with S.of(zone='harbour'):
            harbour(S, rng, G)
        with S.of(zone='tetra'):
            tetrapod(S, S.mat('concrete', '86837a'))
    if want('rocks'):
        rocks(S, rng, G)
    S.trees, S.far = [], []
    if want('trees'):
        trees(S, rng, G)
    # 방파제에 쌓인 네 발 덩이의 자리: (x, y, z, 돌림 넷, 크기)
    p = curve(MOLE, 6)
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    S.pods = []
    for i in range(300):
        s = rng.uniform(16, d[-1] + 6)
        sd = -1 if rng.random() < .30 else 1
        x, z = np.interp(s, d, p[:, 0]), np.interp(s, d, p[:, 1])
        t = np.array([np.interp(s + 1, d, p[:, 0]) - np.interp(s - 1, d, p[:, 0]), np.interp(s + 1, d, p[:, 1]) - np.interp(s - 1, d, p[:, 1])])
        t /= max(1e-9, np.linalg.norm(t))
        if s > d[-1] - 2:
            u = rng.uniform(0, 2 * PI)
            q, w = np.array([math.cos(u), math.sin(u)]), rng.uniform(6, 10)
        else:
            q, w = np.array([-t[1], t[0]]) * sd, rng.uniform(4.2, 9.5)
        c = rng.normal(0, 1, 4)
        c /= np.linalg.norm(c)
        S.pods.append([round(float(v), 3) for v in (x + q[0] * w, 2.2 - (w - 4) * .52 + rng.uniform(-.4, .4), z + q[1] * w, *c, rng.uniform(1.25, 1.6))])
    return S, G
