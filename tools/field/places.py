"""어디에 무엇이 있는지: 기지의 건물과 길, 숨을 것, 폭탄 구덩이. (만든이가 지어낸 배치: 실제 기지의 도면이 아님)

가운데의 언덕(발칸 다섯 자리)에서 내려와 남서쪽의 작전본부, 남동쪽의 탄약고, 동쪽의 레이더, 북동쪽의 엄체호, 주기장을 건너
서쪽의 관제탑으로 한 바퀴 돕니다. 북쪽(-z)이 활주로와 바다입니다.
"""
import math
import numpy as np
import cars
import office
import works
from ground import Ground
from house import line
from office import bags
from ruin import heap
from stuff import CLOTH, Site

PI = math.pi
EDGE = 173.4                 # 기지의 울타리


def build(only=None):
    S, G = Site(), Ground()
    S.trees, S.flags, S.hedges, S.bare = [], [], [], []
    S.ground = G.height

    def want(k):
        return only is None or k in only

    def rng(k):
        return np.random.default_rng(k)

    def bar(x, z, a=0.0, kind=0):
        S.prop('concrete_road_barrier' if kind == 0 else 'concrete_road_barrier_02', x, float(G.height(x, z)), z, a, solid='concrete')

    def lying(cell, x, z, w, h, a=0.0):
        from stuff import turn, yaw
        S.sign(cell, x, float(G.height(x, z)) + .012, z, w, h, R=yaw(a) @ turn('x', -PI / 2))

    def crates(x, z, a, n, r):
        """쌓아 둔 탄약 상자."""
        with S.at(x, 0, z, a):
            for i in range(n):
                S.prop('wooden_military_crate', (i % 2) * 1.32 - .66 + r.normal(0, .02), (i // 2) * .46, r.normal(0, .03), r.normal(0, .05))
            S.solid(-1.3, 0, -.28, 1.3 if n > 1 else .0, .46 * ((n + 1) // 2), .28, 'wood')

    def tree(x, z, h, kind):
        S.trees.append([round(float(x), 2), round(float(z), 2), round(float(h), 2), int(kind)])
        with S.at(x, 0, z):
            S.solid(-.19, 0, -.19, .19, h * .6, .19, 'wood')

    def hedge(x0, z0, x1, z1, r):
        """울타리 나무 한 줄: 1.15 m마다 한 토막. 몸만 막고 총알은 지나감."""
        L = math.hypot(x1 - x0, z1 - z0)
        n = max(1, int(round(L / 1.12)))
        a = math.atan2(-(z1 - z0), x1 - x0)
        for i in range(n):
            t = (i + .5) / n
            x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
            if any(math.hypot(x - c[0], z - c[1]) < c[2] * 1.2 for c in G.craters):
                continue
            S.hedges.append([round(x, 2), round(z, 2), round(a + PI * int(r.integers(2)), 3), int(r.integers(2)), round(float(r.uniform(.92, 1.10)), 2)])
            with S.at(x, 0, z, a):
                S.solid(-.58, 0, -.34, .58, .84, .34, 'bush')

    # ================================================================ 길과 바닥
    G.line('R', [(-8, 40), (-8, 66)], 5.0)                                  # 언덕에서 내려오는 길
    G.line('B', [(-3, 9), (-7, 24), (-8, 41)], 2.6)
    G.line('R', [(-66, 69), (-66, 90)], 7.0)
    G.rect('R', -108, 86, -44, 101, 1.0)                                    # 작전본부의 주차장과 앞길
    G.rect('A', -70.6, 101, -61.4, 113.0)                                   # 정문까지의 보도블록
    G.rect('A', -92, 110.4, -40, 113.2)
    G.rect('G', -89.5, 132, -42.5, 137, .5)
    G.rect('A', 7.6, 68, 12.4, 113.2)                                       # 생활관 앞
    G.rect('A', -10, 109.6, 30, 112.2)
    G.rect('R', 25, 71, 63, 92, .8)                                         # 수송대 마당
    G.line('R', [(80, 66), (80, 98)], 6.4)                                  # 탄약고 길
    G.rect('G', 47, 99.5, 113, 119, 1.0)
    for x in (58, 80, 102):
        G.rect('G', x - 4, 118, x + 4, 122.3)
    G.line('R', [(112, 66), (112, -14)], 6.0)                               # 레이더와 엄체호로 가는 길
    G.rect('R', 113, 22.4, 126, 29.6)
    G.rect('G', 125, 1, 165.5, 49.5, 1.0)
    G.rect('G', 50, -28.5, 160, -20, 1.0)                                   # 엄체호 뒷길
    for x in (66, 104, 142):
        G.rect('G', x - 8, -31.2, x - 4, -28)
        G.rect('G', x - 14, -64, x + 14, -30.4)
        G.rect('G', x - 9.6, -70, x + 9.6, -60)
    G.line('R', [(-112, 66), (-112, -30)], 5.0)                             # 관제탑과 유류고
    G.line('R', [(-112, 34), (-128, 34)], 5.0)
    G.rect('G', -171.6, 13.4, -130.4, 54.6)
    G.rect('A', -127, -58, -97, -49.4, .5)
    G.rect('R', -128, -72, -96, -58, 1.0)

    # ---- 폭탄 구덩이
    for x, z, r in ((-39, 116, 5.2), (-52, 78.5, 3.6), (-86, 106.5, 2.6), (-30, 58, 3.1), (17, 80, 4.2), (64, 84.5, 2.7), (92, 88, 3.3), (128, 78, 4.4), (103, 40, 2.8), (140, -11, 3.4), (86, -66, 3.0),
                    (14, -66, 6.4), (-34, -92, 5.4), (24, -108, 5.4), (-100, -118, 4.8), (98, -116, 4.8), (152, -112, 4.6), (-152, -112, 4.6), (62, -101, 3.4), (-66, -76, 4.2), (-92, 4, 3.8), (-140, -8, 3.2), (-131, 92, 3.6), (30, 130.5, 2.6)):
        G.crater(x, z, r)

    # ================================================================ 언덕 아래와 큰길
    if want('road'):
        r = rng(3)
        with S.of(zone='road'):
            for x in np.arange(-156, 168, 26):
                if min(abs(x + 8), abs(x + 66), abs(x - 80), abs(x - 112), abs(x + 112)) > 5:
                    works.lamp_post(S, x, 62.0, 0)
            for x0 in np.arange(-168, 168, 6.0):
                if min(abs(x0 + 1.5 + 8), abs(x0 + 1.5 + 66), abs(x0 + 1.5 - 80), abs(x0 + 1.5 - 112), abs(x0 + 1.5 + 112)) > 5:
                    line(S, x0, 66, x0 + 3, 66, .13, 'd0b44a')
            lying('stop', -9.7, 60.4, 1.7, 3.4, PI)
            lying('slow', -6.3, 48.0, 1.7, 3.4, 0)
            works.board(S, 'way', -12.4, 60.6, 0, 2.4, 1.56, 1.2)
            works.board(S, 'limit', 4.0, 62.2, PI / 2, .75, .75, 1.9, posts=1)
            for x, z, a, k in ((-13.6, 57.0, .1, 1), (-3.4, 53.0, -.1, 1), (-15.2, 57.2, -.06, 1), (-2.0, 52.8, .08, 1), (-24.0, 67.4, 1.5, 0), (-24.2, 65.6, 1.62, 0), (3.6, 64.5, 1.6, 0), (3.5, 66.4, 1.5, 0), (3.8, 69.6, 1.9, 0)):
                bar(x, z, a, k)
            for x, z, a, k in ((38, 67.6, 1.5, 0), (38.2, 65.9, 1.6, 0), (52, 64.4, 1.7, 1), (52.2, 66.1, 1.57, 1), (96, 67.8, 1.5, 0), (96, 66.0, 1.6, 0), (110.5, 57, .1, 1), (112.2, 56.8, -.05, 1), (113.2, 30, 0.0, 0), (111.4, 30.2, .1, 0), (109, 6, .04, 1), (110.7, 5.8, .1, 1)):
                bar(x, z, a, k)
            bags(S, r, [(-18.4, 62.8), (-16.0, 63.4), (-14.8, 65.2)], 7)
            bags(S, r, [(23.0, 63.6), (23.4, 65.6), (22.8, 67.4)], 7)
            for x, z in ((-20.0, 71.0), (46.5, 70.6), (108.2, 71.0)):
                S.prop('fire_hydrant', x, 0, z, 0, solid='metal')
        with S.of(zone='road_w'):
            with S.at(-34.5, float(G.height(-34.5, 66.6)), 66.6, 1.25):
                cars.truck(S, rng(31), burnt=True, body='open')
            for i in range(5):
                S.prop('Barrel_01', -40.5 + r.uniform(-1, 1), 0, 63.6 + r.uniform(-1, 1), r.uniform(0, 6), solid='metal')
            with S.at(-86, 0, 63.7, -PI / 2 + .1):
                cars.jeep(S, rng(32), burnt=True)
            for x, z, a in ((-100, 67.6, 1.5), (-100.2, 65.8, 1.6), (-56, 70.4, .9), (-74.6, 70.6, -.8)):
                bar(x, z, a, 0)
            with S.at(-EDGE, 0, 66, 0):
                works.main_gate(S, rng(33))
        with S.of(zone='road_e'):
            with S.at(96.5, 0, 63.4, -PI / 2 - .22):
                cars.jeep(S, rng(34), top=False)
            with S.at(140, 0, 67.5, PI / 2 + .3):
                cars.truck(S, rng(35), burnt=True, body='canvas')
            with S.at(114.6, 0, 46, .16):
                cars.jeep(S, rng(36), burnt=True)
            crates(105.6, 63.0, .2, 3, r)

    # ================================================================ 작전본부와 그 앞마당
    if want('office'):
        with S.of(zone='office'), S.at(-66, 0, 124.5, PI):              # (문마다 그 가운데가 길 찾기 그물의 칸 가운데(….5)에 오도록)
            office.build(S, rng(24))
    if want('yard'):
        r = rng(5)
        with S.of(zone='yard'):
            for i, x in enumerate((-56.5, -54.0, -51.5)):
                works.flagpole(S, x, 104.5, (10, 11.5, 10)[i])
            S.box(-58, 0, 103.6, -50, .32, 105.4, S.mat('concrete', 'b0ab9d'), b=.03, skip='y')
            S.solid(-58, 0, 103.6, -50, .32, 105.4, 'concrete')
            S.flags.append([-54.0, 11.5, 104.5, 2.7])
            for i in range(9):                                              # 주차선
                line(S, -107 + i * 3.1, 95.6, -107 + i * 3.1, 100.6, .11)
            with S.at(-103.9, 0, 97.6, .03):
                cars.jeep(S, rng(51))
            with S.at(-97.7, 0, 97.2, -.02):
                cars.jeep(S, rng(52), burnt=True)
            with S.at(-86.2, 0, 96.6, .05):
                cars.truck(S, rng(53))
            with S.at(-79.4, 0, 88.6, 1.9):
                cars.jeep(S, rng(54), top=False)
            bags(S, r, [(-73.8, 84.6), (-71.6, 86.2), (-69.2, 86.4)], 7)
            bags(S, r, [(-61.4, 91.8), (-58.8, 91.6), (-57.2, 90.0)], 7)
            bags(S, r, [(-47.6, 98.0), (-46.6, 100.4), (-47.8, 102.6)], 7)
            for x, z, a, k in ((-62.8, 75.4, .1, 0), (-61.2, 75.6, -.1, 0), (-70.8, 79.4, .05, 0), (-69.2, 79.2, -.05, 0), (-50.0, 88.4, 1.2, 1), (-49.2, 86.9, 1.05, 1), (-91.0, 91.4, .3, 1), (-92.6, 91.9, .3, 1), (-76.0, 103.6, 0, 0), (-74.3, 103.7, .06, 0)):
                bar(x, z, a, k)
            crates(-64.6, 97.0, .4, 4, r)
            S.prop('old_military_crate_open', -62.4, 0, 97.8, 1.1)
            for x, z in ((-44.6, 92.0), (-44.0, 93.0), (-45.2, 93.2)):
                S.prop('Barrel_01', x, 0, z, r.uniform(0, 6), solid='metal')
            S.prop('flood_light', -72.6, 0, 100.4, 2.6)
            S.prop('portable_generator', -73.6, 0, 101.0, .4, solid='metal')
            S.prop('metal_trash_can', -60.0, 0, 109.0, 0, solid='metal')
            cars.chute(S, r, -80.0, 77.0, 2.3, G=G)
            cars.chute(S, r, -33.5, 100.0, .7, G=G)
            works.lamp_post(S, -78, 103.2, 0)
            works.lamp_post(S, -46.5, 106.5, 0)
            works.board(S, 'noentry', -72.2, 72.4, PI, 1.5, 1.0, 1.0)
            S.sign('banner', -66, 6.72, 116.0 - .13, 8.6, .95, PI)
            line(S, -66, 71, -66, 84.5, .12, 'd0b44a')
            for x, z, a in ((-59.5, 81.0, .3), (-88.5, 102.6, 1.2), (-52.5, 95.4, 2.2)):
                lying('oil', x, z, 1.8, 1.8, a)
            lying('tread', -67, 77, 9, 1.4, PI / 2)
            lying('tread', -80, 90.6, 14, 1.4, .06)
        with S.of(zone='back'):
            for x, z, a in ((-60, 141, .3), (-74, 140.4, -.2), (-85.6, 139, 1.4)):
                bar(x, z, a, 1)
            crates(-66.4, 134.2, .1, 4, r)
            crates(-81.0, 135.4, 1.5, 2, r)
            S.prop('metal_trash_can', -52, 0, 133.2, PI, solid='metal')
            S.prop('metal_trash_can', -53.2, 0, 133.3, PI, solid='metal')
            S.prop('portable_generator', -57.4, 0, 134.0, 1.7, solid='metal')
            cars.chute(S, r, -98.5, 121.0, 1.4, G=G)
            with S.at(-99.6, 0, 131.6, .4):
                cars.jeep(S, rng(55), burnt=True)
            bags(S, r, [(-92.4, 128.4), (-93.6, 126.2), (-93.4, 123.6)], 7)
            bags(S, r, [(-92.0, 119.4), (-94.4, 117.6)], 7)

    # ================================================================ 생활관, 급수탑, 수송대
    if want('camp'):
        r = rng(6)
        with S.of(zone='barrack'), S.at(10, 0, 118, PI):
            works.barracks(S, rng(61))
        with S.of(zone='water'), S.at(44, 0, 146.5):
            works.water_tower(S, rng(62))
        with S.of(zone='garage'), S.at(33.5, 0, 97.4, PI):
            works.garage(S, rng(63))
        with S.of(zone='camp'):
            with S.at(29.6, 0, 79.4, PI + .05):
                cars.truck(S, rng(64), plate='plate2')
            with S.at(35.4, 0, 79.0, PI - .03):
                cars.truck(S, rng(65), burnt=True)
            with S.at(41.6, 0, 79.6, PI + .02):
                cars.truck(S, rng(66), body='tank')
            with S.at(50.6, 0, 82.2, PI + .5):
                cars.jeep(S, rng(67))
            with S.at(57.4, 0, 76.0, -1.2):
                cars.jeep(S, rng(68), burnt=True)
            for i in range(9):
                line(S, 26.6 + i * 3.0, 74.5, 26.6 + i * 3.0, 83.0, .11)
            bags(S, r, [(4.0, 99.4), (5.8, 98.2), (7.8, 98.6)], 7)
            bags(S, r, [(13.4, 96.0), (15.2, 96.8), (15.8, 98.8)], 7)
            bags(S, r, [(47.4, 73.0), (49.4, 72.4), (51.2, 73.2)], 7)
            for x, z, a, k in ((-3.6, 90.6, .5, 0), (-2.2, 89.8, .5, 0), (20.6, 104.8, -.3, 1), (22.2, 105.3, -.3, 1), (56.2, 88.8, 1.5, 0), (56.4, 90.6, 1.6, 0), (45.8, 87.6, .1, 1), (47.5, 87.5, 0, 1)):
                bar(x, z, a, k)
            crates(-6.6, 107.2, .2, 4, r)
            crates(27.0, 108.0, 1.4, 3, r)
            S.prop('metal_trash_can', 16.2, 0, 109.4, PI, solid='metal')
            S.prop('metal_trash_can', 17.5, 0, 109.5, PI, solid='metal')
            S.prop('hand_truck', 41.4, 0, 92.6, .4)
            for x, z in ((40.8, 95.4), (41.5, 95.9), (41.0, 96.6)):
                S.prop('barrel_03', x, 0, z, r.uniform(0, 6), solid='metal')
            for i in range(5):
                S.prop('old_tyre', 25.7, .09 + .165 * i, 91.4, i * .9, R=__import__('stuff').turn('y', i * .9) @ __import__('stuff').turn('x', PI / 2))
            S.solid(25.4, 0, 91.1, 26.0, .85, 91.7, 'rubber')
            wood, st = S.mat('wood', '8a7050'), S.mat('metal', '7f8784', rough=.8, metal=.3)
            for x in (-3.0, 23.6):                                          # 긴 의자
                with S.at(x, 0, 105.6, .1):
                    for z in (-.14, .02, .18):
                        S.box(-.9, .42, z - .06, .9, .46, z + .06, wood, b=.006)
                    for q in (-.7, .7):
                        S.box(q - .03, 0, -.2, q + .03, .42, .24, st, skip='y')
                    S.solid(-.9, 0, -.2, .9, .46, .24, 'wood')
            for x in (-8.4, -5.4):                                          # 철봉
                S.tube([(x, 0, 94), (x, 2.3, 94)], .045, st, n=8)
                S.solid(x - .06, 0, 93.94, x + .06, 2.3, 94.06, 'steel')
            S.tube([(-8.4, 2.26, 94), (-5.4, 2.26, 94)], .018, st, n=8)
            for z in (127.4, 129.6):                                        # 빨랫줄
                for x in (-2, 6):
                    S.tube([(x, 0, z), (x, 1.9, z)], .03, st, n=6)
                S.tube([(-2, 1.84, z), (2, 1.74, z), (6, 1.84, z)], .004, S.mat('burlap', 'd0ccbc'), n=3, caps=False)
                for i in range(6):
                    x = -1.2 + i * 1.2 + r.uniform(-.2, .2)
                    c = S.mat('burlap', ('565b3c', '8a8c80', 'b8b6a6')[r.integers(3)], kind=CLOTH, scale=1.5)
                    S.skin([[(x + q, 1.80 - .02 * math.sin(q * 5), z), ] * 1 + [(x + q, 1.2, z + .05 * math.sin(q * 9 + i)), (x + q, .95, z + .08 * math.sin(q * 9 + i))] for q in np.linspace(-.32, .32, 6)], c, close=False, two=True)
            cars.chute(S, r, 20.0, 88.4, 3.9, G=G)
            cars.chute(S, r, -14.6, 84.0, 5.2, tint='8f9276', G=G)
            lying('oil', 36.6, 87.0, 2.4, 2.2, .3)
            lying('oil', 42.6, 74.2, 1.6, 1.6, 1.3)
            lying('tread', 47, 85.0, 13, 1.4, .1)
            lying('number', 33.5, 91.6, 2.4, .7, PI)

    # ================================================================ 탄약고
    if want('store'):
        r = rng(7)
        for i, x in enumerate((58, 80, 102)):
            with S.of(zone=f'store{i + 1}'), S.at(x, 0, 122.2, PI):
                works.magazine(S, rng(71 + i), i + 1)
        with S.of(zone='storeyard'):
            for x in (58, 80, 102):
                with S.at(x, 0, 110.6):
                    with S.at(0, 0, 0, PI):
                        works.blast_wall(S, rng(74 + x))
            P = [(76.4, 96), (42, 96), (42, 152), (118, 152), (118, 96), (83.6, 96)]
            works.fence(S, P, arms=-1, gap=((34.4 + 15.0, 34.4 + 17.4),))
            works.gate_leaf(S, 76.4, 96, -PI / 2 - .35)
            works.gate_leaf(S, 83.6, 96, -PI / 2 + .25)
            works.guard_box(S, rng(77), 73.0, 93.6, PI)
            works.barrier_arm(S, 75.8, 92.6, 0, 6.6, .62)
            works.board(S, 'ammo', 86.4, 95.2, PI, 1.8, 1.2, 1.1)
            for x, z in ((45.5, 148), (114.5, 148), (45.5, 99.6), (114.5, 99.6)):
                works.lamp_post(S, x, z, PI / 4 if x < 80 else -PI / 4, 8.0)
            for x, z, a, n in ((70.6, 116.4, .1, 4), (90.4, 117.0, -.1, 3), (66.5, 103.4, 1.5, 4), (93.6, 103.0, 1.6, 4), (110.4, 113.4, .3, 2)):
                crates(x, z, a, n, r)
            for x, z, a in ((68.6, 116.2, .4), (89.0, 114.6, 1.0), (64.8, 104.6, 2.0), (95.4, 104.4, .2)):
                S.prop('old_military_crate_open', x, 0, z, a)
            for i in range(14):
                S.prop('ammo_box', r.uniform(64, 96), 0, r.uniform(101, 118), r.uniform(0, 6))
            S.prop('hand_truck', 72.8, 0, 113.6, 1.9)
            S.prop('industrial_storage_cart', 87.0, 0, 102.0, .3, solid='metal')
            with S.at(76.2, 0, 104.0, PI / 2 + .12):
                cars.truck(S, rng(78), body='open')
            for x, z, a, k in ((49.2, 107.4, .2, 0), (50.8, 107.6, .1, 0), (112.0, 106.8, 1.4, 0), (107.6, 101.6, .3, 1), (86.6, 99.6, .1, 1), (52.0, 101.0, 1.1, 1)):
                bar(x, z, a, k)
            bags(S, r, [(82.6, 105.4), (84.8, 104.8), (86.2, 106.2)], 7)
            bags(S, r, [(60.4, 104.6), (62.0, 105.8), (61.6, 107.8)], 7)
            lying('oil', 74.8, 107.4, 1.6, 1.6, .4)
            cars.chute(S, r, 36.4, 113.4, 1.2, G=G)

    # ================================================================ 레이더
    if want('radar'):
        r = rng(8)
        with S.of(zone='radar'), S.at(146, 0, 26, 0.0):
            works.radar(S, rng(81))
        with S.of(zone='radaryard'):
            with S.at(134, 0, 12, PI / 2):
                works.cabin(S, rng(82))
            with S.at(134, 0, 40, PI / 2):
                works.cabin(S, rng(83), '7a8076')
            with S.at(158.6, 0, 11.4, -PI / 2):
                works.cabin(S, rng(84), '5f6a5a')
            P = [(122, 29.4), (122, 52), (168, 52), (168, -2), (122, -2), (122, 22.6)]
            works.fence(S, P, arms=-1, gap=((22.6 + 46 + 54 + 30, 22.6 + 46 + 54 + 33.4),))
            works.gate_leaf(S, 122, 22.6, -PI / 2 + PI - .3)
            works.gate_leaf(S, 122, 29.4, .35)
            works.guard_box(S, rng(85), 125.4, 32.2, -PI / 2)
            S.prop('portable_generator', 152.4, 0, 45.0, .2, solid='metal')
            S.prop('old_military_compressor', 158.6, 0, 20.0, .05, solid='metal')
            for x, z in ((156.0, 23.6), (156.7, 24.1), (156.2, 24.9), (160.4, 40.4), (161.1, 40.6)):
                S.prop('Barrel_01', x, 0, z, r.uniform(0, 6), solid='metal')
            m = S.mat('metal', '3a3c3a', rough=1.0)
            for p in ([(137, .1, 12), (139, .03, 14), (140, .03, 21), (140, .6, 23)], [(137, .1, 40), (139, .03, 38), (141, .03, 31), (141, .6, 29.4)], [(155.6, .1, 11.4), (153, .03, 13), (150, .03, 18), (149, .6, 19.8)], [(157, .2, 20.2), (154, .03, 21), (152, .03, 24), (152, .6, 25)]):
                for o in (0, .07, .14):
                    with S.of(lod=1):
                        S.tube([(a + o, b, c + o) for a, b, c in p], .028, m, n=6, bend=1.0)
            bags(S, r, [(128.6, 21.0), (128.2, 18.6), (129.4, 16.8)], 7)
            bags(S, r, [(139.4, 46.6), (141.6, 47.2), (143.8, 46.4)], 7)
            bags(S, r, [(151.8, 5.6), (150.0, 4.2), (147.6, 4.0)], 7)
            bags(S, r, [(160.8, 29.6), (161.6, 31.8), (160.6, 33.8)], 7)
            for x, z, a, k in ((130.4, 27.8, 1.5, 0), (130.2, 29.6, 1.6, 0), (139.6, 4.8, .2, 1), (141.2, 5.1, .1, 1), (148.4, 39.6, .1, 1), (150.0, 39.8, 0, 1), (155.4, 33.6, 1.2, 0)):
                bar(x, z, a, k)
            crates(144.4, 14.6, .1, 4, r)
            crates(127.4, 44.6, 1.5, 3, r)
            for x, z in ((126.0, 48.6), (164.4, 2.2)):
                S.prop('flood_light', x, 0, z, .8 if x < 140 else -2.4)
            with S.at(130.6, 0, 6.6, .4):
                cars.jeep(S, rng(86), burnt=True)
            works.board(S, 'radar', 120.0, 32.4, -PI / 2, 2.0, .78, 1.2)
            works.lamp_post(S, 120.2, 18.0, -PI / 2)

    # ================================================================ 엄체호
    if want('shelters'):
        r = rng(9)
        for i, x in enumerate((66, 104, 142)):
            with S.of(zone=f'shelter{i + 1}'), S.at(x, 0, -46, PI):
                works.shelter(S, rng(91 + i), i + 1)
        with S.of(zone='lane'):
            for x, z, a, k in ((73.6, -24.2, 1.5, 0), (73.8, -25.9, 1.62, 0), (92.0, -23.2, 1.5, 1), (118.0, -25.0, 1.55, 0), (118.1, -23.2, 1.6, 0), (131.0, -26.0, .2, 1), (55.0, -22.6, 1.2, 0)):
                bar(x, z, a, k)
            crates(84.8, -29.6, .1, 4, r)
            crates(123.4, -29.0, 1.4, 3, r)
            S.prop('barrel_03', 86.4, 0, -36.0, .3, solid='metal')
            S.prop('barrel_03', 87.1, 0, -36.4, 1.3, solid='metal')
            S.prop('barrel_03', 86.6, 0, -37.1, 2.3, solid='metal')
            with S.at(81.6, 0, -46.0, .06):
                cars.tug(S, rng(94))
            with S.at(123.2, 0, -47.0, PI - .12):
                cars.truck(S, rng(95), body='tank', burnt=True)
            bags(S, r, [(83.0, -58.8), (85.0, -58.0), (87.0, -58.4)], 7)
            bags(S, r, [(122.0, -59.6), (124.0, -58.6), (126.0, -59.2)], 7)
            bags(S, r, [(103.0, -68.4), (105.2, -67.8), (107.0, -68.6)], 7)
            for x, z, a, k in ((95.6, -63.8, .1, 0), (97.2, -63.7, 0, 0), (111.0, -64.2, -.1, 0), (72.0, -71.0, .3, 0), (73.6, -71.4, .2, 0), (135.4, -66.8, -.2, 1), (137.0, -67.1, -.1, 1), (60.6, -78.0, .9, 0)):
                bar(x, z, a, k)
            S.prop('old_military_compressor', 79.4, 0, -63.0, 1.1, solid='metal')
            S.prop('industrial_storage_cart', 118.6, 0, -61.6, .5, solid='metal')
        with S.of(zone='nest'), S.at(120, 0, -88, 0.0):
            works.nest(S, rng(96))
        with S.of(zone='nest'):
            bags(S, r, [(111.8, -92.0), (113.4, -93.0), (115.2, -92.8)], 7)
            bags(S, r, [(126.0, -94.4), (128.0, -93.8), (129.6, -92.4)], 7)
            cars.chute(S, r, 135.0, -97.0, 4.0, G=G)

    # ================================================================ 주기장(비행기는 게임이 세움)
    if want('apron'):
        r = rng(10)
        with S.of(zone='apron_e'):
            works.mast(S, 66, -86, a=.2)
            with S.at(48.0, 0, -96.0, 2.0):
                cars.truck(S, rng(101), body='tank', burnt=True)
            with S.at(36.0, 0, -83.0, -.6):
                cars.tug(S, rng(102))
            for x, z, a, k in ((88, -97, .2, 0), (89.6, -96.8, .1, 0), (56.4, -88, 1.4, 0), (40.6, -112, .5, 1), (42.0, -111.4, .4, 1), (20.0, -92.6, .1, 0), (21.7, -92.5, .05, 0), (27.0, -76, 1.2, 1)):
                bar(x, z, a, k)
            bags(S, r, [(70.4, -92.4), (72.4, -91.6), (74.2, -92.4)], 7)
            S.prop('old_military_compressor', 83.0, 0, -118.6, .7, solid='metal')
            S.prop('flood_light', 58.0, 0, -116.0, 2.2)
            crates(31.4, -100.8, .7, 4, r)
        with S.of(zone='apron_m'):
            with S.at(-3.0, 0, -88.0, 1.1):
                cars.truck(S, rng(103), burnt=True)
            with S.at(-20.0, 0, -112.4, -1.9):
                cars.jeep(S, rng(104), burnt=True)
            for x, z, a, k in ((3.0, -104.0, .3, 0), (4.6, -103.5, .3, 0), (-13.0, -78.0, -.2, 0), (-11.3, -78.3, -.2, 0), (-22.5, -98.5, 1.3, 1), (-44.0, -106.0, .1, 0), (-45.7, -105.8, .1, 0), (-28.0, -72.0, .6, 1), (-26.6, -71.1, .6, 1)):
                bar(x, z, a, k)
            bags(S, r, [(-46.0, -86.0), (-44.0, -85.2), (-42.2, -86.2)], 7)
            crates(-6.0, -119.0, .1, 4, r)
            cars.chute(S, r, -52.0, -117.0, .4, G=G)
            cars.chute(S, r, 6.0, -126.0, 2.4, tint='8f9276', G=G)
        with S.of(zone='apron_w'):
            works.mast(S, -66, -90, a=.1)
            for x, z, a, k in ((-60.0, -102.0, 1.4, 0), (-60.2, -100.2, 1.5, 0), (-78.0, -92.0, .1, 0), (-79.7, -92.1, 0, 0), (-90.0, -97.0, -.2, 1), (-58.0, -84.0, .8, 1)):
                bar(x, z, a, k)
            with S.at(-88.6, 0, -86.6, 1.75):
                cars.truck(S, rng(105), body='tank')
            crates(-71.6, -84.0, .3, 4, r)
        with S.of(zone='north'):
            tp = S.mat('metal', '9aa19d', rough=.8, metal=.3)
            for i, x in enumerate(np.arange(-172, 173, 4.0)):
                S.tube([(x, 0, -137.2), (x, 1.05, -137.2)], .018, tp, n=5)
                if x < 170:
                    for k in range(2):
                        S.sign('tape', x + 2, .98 - k * .42 - (.05 if (i + k) % 3 else .12), -137.2, 4.0, .19)
                        S.sign('tape', x + 2, .98 - k * .42 - (.05 if (i + k) % 3 else .12), -137.2, 4.0, .19, PI)
            for x in np.arange(-150, 160, 42.0):
                works.board(S, 'uxo', x, -136.4, 0, 1.7, 1.25, .9)

    # ================================================================ 관제탑
    if want('tower'):
        r = rng(11)
        with S.of(zone='tower'), S.at(-112, 0, -44, PI):
            works.tower(S, rng(111))
        with S.of(zone='plaza'):
            works.flagpole(S, -112, -64, 12.0)
            S.box(-114, 0, -65.4, -110, .35, -62.6, S.mat('concrete', 'b0ab9d'), b=.03, skip='y')
            S.solid(-114, 0, -65.4, -110, .35, -62.6, 'concrete')
            for x, z, a, k in ((-124.6, -66.0, .5, 0), (-123.0, -66.8, .4, 0), (-100.8, -66.6, -.4, 0), (-99.3, -65.9, -.5, 0), (-119.0, -76.0, .1, 1), (-117.3, -76.1, 0, 1), (-105.0, -78.0, -.1, 1), (-103.4, -77.9, .1, 1), (-133.0, -60.0, 1.4, 0),
                               (-92.0, -72.0, 1.2, 0), (-91.2, -70.4, 1.05, 0), (-90.0, -56.0, 1.6, 1), (-90.0, -54.2, 1.55, 1)):
                bar(x, z, a, k)
            bags(S, r, [(-106.6, -57.4), (-104.6, -58.4), (-102.6, -57.8)], 7)
            bags(S, r, [(-121.6, -57.6), (-119.4, -58.4), (-117.4, -57.4)], 7)
            bags(S, r, [(-96.6, -46.0), (-95.8, -48.0), (-96.6, -50.0)], 7)
            bags(S, r, [(-128.6, -70.8), (-126.8, -72.0), (-124.8, -71.6)], 7)
            with S.at(-131.0, 0, -51.4, .3):
                cars.jeep(S, rng(112))
            with S.at(-95.6, 0, -60.6, 2.5):
                cars.truck(S, rng(113), plate='plate2')
            crates(-108.6, -70.8, .2, 4, r)
            crates(-116.8, -69.6, -.4, 3, r)
            S.prop('flood_light', -121.6, 0, -61.4, 2.6)
            S.prop('flood_light', -102.6, 0, -61.8, -2.6)
            for x, z in ((-99.6, -40.6), (-99.0, -41.4), (-100.0, -41.8)):
                S.prop('Barrel_01', x, 0, z, r.uniform(0, 6), solid='metal')
            cars.chute(S, r, -141.0, -74.0, 1.0, G=G)
            cars.chute(S, r, -80.0, -64.0, 2.9, G=G)
            works.lamp_post(S, -127.8, -57.0, PI)
            works.lamp_post(S, -96.2, -57.2, PI)

    # ================================================================ 유류고, 불탄 격납고
    if want('fuel'):
        r = rng(12)
        with S.of(zone='fuel'), S.at(-150, 0, 34, 0.0):
            works.fuel(S, rng(121))
        with S.of(zone='fuel'):
            works.board(S, 'fuel', -126.4, 38.4, -PI / 2 + PI, 1.7, .76, 1.2)
            with S.at(-123.0, 0, 30.6, .3):
                cars.truck(S, rng(122), body='tank', burnt=True)
            for x, z, a, k in ((-114.4, 14.0, .1, 1), (-112.7, 14.1, 0, 1), (-110.0, -12.0, .1, 0), (-111.7, -12.1, .05, 0)):
                bar(x, z, a, k)
    if want('hangar'):
        for i, x in enumerate((-186, 206)):
            with S.of(zone=f'hangar{i + 1}'), S.at(x, 0, -36, PI):
                works.hangar_ruin(S, rng(131 + i))

    # ================================================================ 기지의 울타리
    if want('fence'):
        E = EDGE
        L = [((-E, -8), (-E, 59.4), 1), ((-E, 72.6), (-E, 168.6), 1), ((-E, 168.6), (-70, 168.6), 1), ((-70, 168.6), (30, 168.6), 1), ((30, 168.6), (E, 168.6), 1), ((E, 168.6), (E, 60), 1), ((E, 60), (E, -62), 1)]
        for i, (a, b, s) in enumerate(L):
            with S.of(zone=f'fence{i}'):
                works.fence(S, [a, b], 2.5, arms=-s, step=3.0)
        with S.of(zone='fence1'):
            for z in (100, 136):
                works.board(S, 'noentry', -E + .3, z, PI / 2, 1.2, .8, 1.2)

    # ================================================================ 나무(생김새는 plants.py, 세우기는 게임이)
    r = rng(14)
    for q in ((-92, 109.0, -73, 109.0), (-59, 109.0, -44, 109.0), (-109.4, 86, -109.4, 101), (-42.6, 87, -42.6, 100.5), (-6, 108.2, 6, 108.2), (14, 108.2, 26, 108.2), (6.4, 70.6, 6.4, 92), (13.6, 70.6, 13.6, 92),
              (-128.8, -58, -128.8, -44), (-95.4, -44, -95.4, -32), (-107, -48.8, -98.4, -48.8), (118.6, 34, 118.6, 50), (118.6, -2, 118.6, 14)):
        hedge(*q, r)
    for x in np.arange(-100, -30, 8.4):                                     # 큰길의 가로수
        if min(abs(x + 66), abs(x + 74)) > 6:
            tree(x + r.normal(0, .3), 72.6, r.uniform(6.0, 7.6), 4 + r.integers(2))
    for x in np.arange(-24, 74, 9.0):
        if abs(x - 10) > 5 and not 24 < x < 64:
            tree(x + r.normal(0, .3), 72.8, r.uniform(6.0, 7.6), 4 + r.integers(2))
    for x, z, k in ((-37, 92, 0), (-31, 107, 1), (-29.5, 118, 2), (-33, 128, 0), (-41, 141, 1), (-49, 146, 2), (-58, 149, 0), (-70, 148, 1), (-80, 150, 2), (-91, 146, 0), (-101, 140, 1), (-108, 128, 2), (-112, 114, 0), (-114, 103, 1), (-118, 90, 4),
                    (-20, 98, 0), (-21, 110, 1), (-17, 124, 2), (-12, 133, 0), (0, 137, 1), (12, 136, 2), (24, 134, 0), (34, 122, 1), (35.5, 134, 2), (124, 96, 0), (126, 108, 1), (124, 122, 2), (127, 136, 0), (133, 90, 1), (142, 98, 2), (150, 88, 0),
                    (156, 104, 1), (148, 116, 2), (138, 122, 0), (160, 124, 1), (153, 138, 2), (140, 146, 0), (96, 58, 4), (88, 56, 5), (118, 57, 4), (124, 58, 5), (72, 56, 4), (-60, 56, 4), (-74, 55, 5), (-88, 54, 4), (-100, 56, 5),
                    (-122, 74, 0), (-134, 80, 1), (-146, 76, 2), (-154, 88, 0), (-140, 104, 1), (-152, 112, 2), (-126, 118, 0), (-136, 130, 1), (-150, 134, 2), (-122, 144, 0), (-140, 150, 1), (-158, 152, 2),
                    (-88, 26, 4), (-96, 16, 5), (-84, 10, 4), (-126, -2, 0), (-120, 6, 1), (-128, -14, 2), (-88, -26, 4), (-82, -36, 5), (92, 26, 4), (98, 14, 5), (88, 8, 4), (94, -8, 5), (170, 60, 0), (160, 62, 1)):
        tree(x + r.normal(0, .5), z + r.normal(0, .5), r.uniform(8.5, 13) if k < 4 else r.uniform(6, 8.5), k)
    for i in range(46):                                                     # 울타리 밖의 솔숲
        x = -172 + i * 7.6 + r.uniform(-2, 2)
        S.trees.append([round(float(x), 2), round(float(173.5 + r.uniform(0, 4.5)), 2), round(float(r.uniform(9, 14)), 2), int(r.integers(3))])
    return S, G
