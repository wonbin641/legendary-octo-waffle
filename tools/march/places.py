"""일곱 구간의 땅 모양. 모두 지어낸 곳입니다(이름만 빌림). land.py가 부릅니다.

자리는 x가 동쪽, z가 남쪽이고, 길은 남쪽 끝에서 북쪽으로 갑니다. 함수마다 받는 것: X, Z(자리), U(길의 오른쪽으로 얼마),
S(길을 따라 얼마), 그리고 길의 높이 R(S). 내는 것: 땅의 높이. 가까운 땅(2.5 m)과 먼 땅(20 m)이 같은 함수를 씁니다.
"""
import math
import numpy as np
from field import beside, fbm, line, peaks, smoothstep as ss


def _hills(X, Z, U, high, wave, seed, near, far, worn=.9, octaves=8):
    """길에서 멀어질수록 솟는 산: 등성이와 골이 있는 것."""
    a = peaks(X, Z, wave, octaves, seed, worn=worn)
    k = ss(near, far, np.abs(U))
    return high * 1.5 * k * np.clip(a - .18 + .25 * k, .02, None)


class Place:
    """한 구간. 아래의 것들을 저마다 바꿔 씀."""
    key = ''
    seed = 1
    sun = (75.0, 12.0)            # 해(달)의 방위(북에서 시계 방향)와 높이
    road = []
    level = None                  # 물의 높이
    wide = 2.7                    # 길의 반 너비
    grade = .06                   # 길이 오르내리는 기울기의 한계
    leaf = (4.5, 16.0, .10)       # 잎이 있는 높이(아래, 위)와 1 m마다 가리는 정도
    bend = 1.0
    drops = (260000, 200000)      # 먼 땅과 가까운 땅에 흘리는 빗방울의 수
    hold = (9.0, 90.0)            # 길 둘레에서 빗물이 깎지 않는 너비(없음, 다 깎임)

    gap = None                    # 해가 낮게 드는 쪽의 산이 낮음: (얼마나, 벌어진 각)

    def low(self, X, Z):
        """해 쪽으로 산이 낮아지는 정도(1은 그대로)."""
        if self.gap is None:
            return 1.0
        a = math.radians(self.sun[0])
        d = np.hypot(X, Z) + 1e-6
        c = (X * math.sin(a) - Z * math.cos(a)) / d
        return 1 - self.gap[0] * ss(math.cos(math.radians(self.gap[1] * 1.7)), math.cos(math.radians(self.gap[1] * .6)), c) * ss(150, 700, d)

    def rise(self, s):            # 길이 스스로 오르내리는 높이
        return np.zeros_like(s)

    def shape(self, X, Z, U, S, R):
        raise NotImplementedError

    def trees(self, X, Z, U, S, H, slope):
        """자리마다 나무가 날 가능성(0..1)과 종류를 고르는 수(0..1), 덤불과 풀의 빽빽함(0..1)."""
        raise NotImplementedError

    def ground(self, X, Z, U, S, H, slope):
        """둘째 땅 재질이 섞이는 정도(0..1)."""
        return ss(-.1, .5, fbm(X, Z, 38.0, 4, self.seed + 90))


class Pine(Place):
    """1. 안개 낀 새벽의 소나무 숲(고성)."""
    key, seed, sun = 'pine', 11, (62.0, 13.0)
    road = [(-150, 1230), (-95, 960), (55, 720), (85, 470), (-35, 230), (-125, -20), (-40, -290), (115, -520), (95, -790), (-25, -1010), (-60, -1230)]
    leaf = (6.0, 17.0, .085)
    gap = (.55, 40)

    def rise(self, s):
        return 3.2 * np.sin(s / 131.0 + .6) + 2.0 * np.sin(s / 61.0 + 2.1)

    def shape(self, X, Z, U, S, R):
        a = np.abs(U)
        h = R + 4.5 * fbm(X, Z, 120.0, 4, 21) * ss(8, 60, a)
        h += 2.6 * np.clip(fbm(X, Z, 46.0, 3, 33) + .12, 0, 1) * ss(4.5, 11, a) * 1.7          # 길가의 둔덕
        h += .5 * fbm(X, Z, 11.0, 3, 35) * ss(4, 10, a)
        h += _hills(X, Z, U, 250.0, 1500.0, 51, 130, 1500) * self.low(X, Z)
        return h

    def trees(self, X, Z, U, S, H, slope):
        a = np.abs(U)
        gap = fbm(X, Z, 85.0, 3, 61)
        d = (.62 + .55 * gap) * ss(4.6, 9.5, a) * (1 - ss(.7, 1.1, slope))
        glade = ss(.42, .62, fbm(X, Z, 210.0, 2, 63))                     # 숲속의 빈터
        d = np.clip(d * (1 - .88 * glade), 0, .92)
        kind = np.clip(.5 + .5 * fbm(X, Z, 60.0, 2, 65), 0, 1) * .99
        low = np.clip(.35 + .5 * fbm(X, Z, 34.0, 3, 67) + .5 * glade + .25 * (1 - ss(5, 16, a)), 0, 1) * ss(3.4, 5.5, a)
        return d, kind, low


class River(Place):
    """2. 맑은 강을 건너는 여울, 아침."""
    key, seed, sun = 'river', 12, (118.0, 34.0)
    road = [(190, 1230), (150, 980), (30, 760), (-60, 560), (-35, 350), (40, 150), (52, 0), (45, -150), (-50, -340), (-140, -560), (-90, -800), (30, -1010), (60, -1230)]
    stream = [(-6500, 900), (-4200, 700), (-2400, 560), (-1500, 330), (-900, 420), (-480, 260), (-200, 75), (50, 12), (330, -40), (620, -210), (980, -150), (1500, -380), (2400, -250), (4200, -500), (6500, -300)]
    level = 0.0
    leaf = (2.2, 11.0, .12)
    hold = (9.0, 60.0)

    def _stream(self, X, Z):
        P, D = line(self.stream, 2.0, 300)
        u, s = beside(P, D, X, Z, 2.0)
        return u, s

    def rise(self, s):
        return 0 * s

    def road_level(self, P, s):
        ur, _ = self._stream(P[:, 0], P[:, 1])
        d = np.abs(ur)
        return -.62 + 9.0 * ss(30, 210, d) + 1.1 * ss(24, 44, d) + 4.0 * ss(300, 900, d) + 1.4 * np.sin(s / 90.0) * ss(120, 260, d)

    def shape(self, X, Z, U, S, R):
        a = np.abs(U)
        ur, sr = self._stream(X, Z)
        b = np.abs(ur)
        wide = 27 + 7 * np.sin(sr / 140.0) + 4 * np.sin(sr / 53.0 + 1)
        plain = 1.0 * ss(wide, wide + 16, b) + 2.3 * ss(wide + 42, wide + 54, b) + 5.5 * ss(110, 240, b) + 4.0 * ss(300, 900, b)     # 자갈밭, 둑, 들
        plain += (1.5 * fbm(X, Z, 90.0, 4, 23) + .25 * fbm(X, Z, 13.0, 3, 24)) * ss(wide + 20, wide + 90, b)
        bed = -1.9 * (1 - ss(wide * .25, wide + 1.5, b)) - .35 + .35 * ss(wide - 4, wide + 6, b)
        bed += .22 * fbm(X, Z, 17.0, 3, 25)
        ford = ss(16, 7, a)                                          # 여울: 자갈이 쌓여 얕음
        bed = bed * (1 - ford) + np.maximum(bed, -.62) * ford
        h = plain + bed * (1 - ss(wide, wide + 18, b))
        h += _hills(X, Z, np.minimum(b, 900) * .8 + 40, 330.0, 1700.0, 52, 190, 1100) * ss(150, 420, b) * (.10 + .90 * ss(40, 520, a)) * ss(16, 60, a)
        k = ss(7, 46, a)
        return R * (1 - k) + h * k

    def trees(self, X, Z, U, S, H, slope):
        a = np.abs(U)
        ur, _ = self._stream(X, Z)
        b = np.abs(ur)
        hill = ss(240, 420, b)
        wood = fbm(X, Z, 150.0, 4, 71)
        d = np.clip(hill * (.55 + .8 * wood), 0, .85) + .30 * ss(.25, .5, wood) * ss(70, 110, b) * (1 - hill)
        d += .16 * ss(.15, .4, fbm(X, Z, 60.0, 2, 73)) * ss(52, 60, b) * ss(140, 90, b)       # 강둑의 버드나무
        d *= ss(6, 13, a) * (1 - ss(.8, 1.2, slope)) * ss(.9, 1.6, H)
        kind = np.where(hill * (.5 + .5 * fbm(X, Z, 190.0, 2, 75)) > .38, .2, .8) + .12 * fbm(X, Z, 20.0, 1, 76)
        low = np.clip(.45 + .55 * fbm(X, Z, 40.0, 3, 77), 0, 1) * ss(3.6, 6, a) * ss(.9, 1.5, H)
        return np.clip(d, 0, .9), np.clip(kind, 0, .99), low

    def ground(self, X, Z, U, S, H, slope):
        return 1 - ss(.75, 1.7, H + .5 * fbm(X, Z, 14.0, 3, 78))             # 물가의 자갈


class Pass(Place):
    """3. 벼랑을 깎아 낸 자갈길, 금빛 오후. 오른쪽은 벼랑, 왼쪽은 골짜기."""
    key, seed, sun = 'pass', 13, (262.0, 23.0)
    road = [(-40, 1230), (-90, 1010), (10, 800), (95, 610), (40, 400), (-85, 240), (-110, 20), (5, -170), (120, -330), (95, -560), (-45, -720), (-120, -930), (-70, -1110), (-40, -1230)]
    grade = .065
    leaf = (4.0, 14.0, .08)
    drops = (420000, 420000)
    hold = (7.0, 26.0)

    def rise(self, s):
        return 46.0 * ss(150, 1500, s) - 22.0 * ss(1500, 2300, s) + 2.2 * np.sin(s / 77.0)

    def shape(self, X, Z, U, S, R):
        U = -U
        cut = fbm(X, Z, 130.0, 4, 26)
        left = np.clip(-U - 5.2, 0, None)
        steep = 1.15 + .75 * cut
        wall = steep * np.minimum(left, 34 + 22 * cut) + .52 * np.clip(left - 34, 0, 900) * (.8 + .5 * fbm(X, Z, 420.0, 4, 27))
        right = np.clip(U - 5.0, 0, None)
        depth = 78 + 24 * fbm(X, Z, 500.0, 3, 28)
        fall = -depth * (1 - np.exp(-right * (.62 + .3 * cut) / depth)) * ss(0, 5, right)
        over = np.clip(right - 250, 0, None)
        fall += .60 * over * ss(0, 200, over) * (.75 + .6 * fbm(X, Z, 520.0, 4, 29))
        h = R + np.where(U < 0, wall, fall)
        m = peaks(X, Z, 1700.0, 9, 53, worn=.8)
        far = ss(160, 1300, np.abs(U))
        h += 760 * far * (m - .42)
        top = R + 620 + 260 * fbm(X, Z, 1900.0, 4, 30)
        h = np.where(h > top, top + (h - top) * .25, h)
        h += (3.0 * fbm(X, Z, 42.0, 4, 31) + .7 * fbm(X, Z, 12.0, 3, 32)) * ss(5.5, 15, np.abs(U))
        h += .9 * np.clip(fbm(X, Z, 15.0, 2, 34), 0, 1) * ss(3.6, 4.6, U) * ss(8.5, 6, U)        # 벼랑 가의 흙 둔덕
        return h

    def trees(self, X, Z, U, S, H, slope):
        a = np.abs(U)
        w = fbm(X, Z, 120.0, 4, 81)
        d = np.clip(.34 + .75 * w, 0, .8) * ss(6.5, 12, a) * (1 - ss(.72, 1.05, slope))
        d = np.where(U < 0, d * .8, d)
        kind = np.clip(.5 + .5 * fbm(X, Z, 90.0, 2, 82), 0, 1) * .99
        low = np.clip(.3 + .6 * fbm(X, Z, 30.0, 3, 83), 0, 1) * ss(3.8, 5.2, a) * (1 - ss(.9, 1.3, slope))
        return d, kind, low

    def ground(self, X, Z, U, S, H, slope):
        return ss(.0, .55, fbm(X, Z, 46.0, 4, 84) + .35 * ss(14, 5, np.abs(U)))


class Sand(Place):
    """4. 모래 언덕과 벌판, 해 질 녘."""
    key, seed, sun = 'sand', 14, (290.0, 7.5)
    road = [(260, 1235), (215, 1000), (60, 800), (-110, 610), (-130, 400), (20, 210), (150, 20), (110, -190), (-60, -370), (-190, -560), (-140, -790), (30, -980), (130, -1235)]
    drops = (160000, 0)
    hold = (400.0, 900.0)
    gap = (.85, 38)

    def rise(self, s):
        return 1.6 * np.sin(s / 105.0) + 1.0 * np.sin(s / 47.0 + 1.0)

    def _dune(self, X, Z, wave, seed, turn):
        """한쪽은 완만하고 한쪽은 가파른 모래 언덕의 등성이."""
        c, s = math.cos(turn), math.sin(turn)
        x, z = X * c + Z * s, -X * s + Z * c
        q = x / wave + .9 * fbm(X, Z, wave * 2.6, 3, seed) + .22 * fbm(X, Z, wave * .7, 2, seed + 1)
        f = q - np.floor(q)
        ridge = np.where(f < .72, ss(0, .72, f) ** 1.25, 1 - ss(.72, 1.0, f) ** .9)
        return ridge * np.clip(.55 + .8 * fbm(X, Z, wave * 3.3, 3, seed + 2), 0, 1.3)

    def shape(self, X, Z, U, S, R):
        a = np.abs(U)
        plain = ss(.05, .45, fbm(X, Z, 760.0, 3, 36))                      # 언덕이 없는 너른 벌판
        d = 15.0 * self._dune(X, Z, 165.0, 37, .55) + 3.6 * self._dune(X, Z, 58.0, 38, .25)
        h = R + d * (1 - .93 * plain) * ss(9, 75, a) + .5 * fbm(X, Z, 30.0, 3, 39) * ss(4, 14, a)
        m = ss(.16, .22, fbm(X, Z, 1050.0, 5, 41, gain=.5) - .10 * ss(900, 300, a)) * ss(380, 620, a)        # 깎아지른 낮은 산(메사)
        h += m * (74 + 30 * fbm(X, Z, 800.0, 3, 42)) + 11 * m * ss(.2, .5, fbm(X, Z, 300.0, 4, 43))
        h += _hills(X, Z, U, 360.0, 1900.0, 54, 2100, 4200) * self.low(X, Z)
        return h

    def trees(self, X, Z, U, S, H, slope):
        low = ss(.05, .6, fbm(X, Z, 55.0, 3, 86)) * .8 * ss(4, 9, np.abs(U)) * (1 - ss(.35, .55, slope))
        z = np.zeros_like(X)
        return z, z, low

    def ground(self, X, Z, U, S, H, slope):
        return ss(.05, .45, fbm(X, Z, 760.0, 3, 36)) * ss(-.3, .3, fbm(X, Z, 60.0, 3, 87)) * .9


class Night(Place):
    """5. 밤의 숲, 물웅덩이가 있는 자갈길."""
    key, seed, sun = 'night', 15, (205.0, 38.0)
    road = [(-60, 1230), (40, 990), (130, 760), (60, 530), (-90, 350), (-130, 110), (-10, -90), (110, -270), (80, -510), (-70, -700), (-120, -930), (-20, -1230)]
    leaf = (3.0, 15.0, .10)

    def rise(self, s):
        return 5.5 * np.sin(s / 160.0 + 2) + 2.6 * np.sin(s / 71.0)

    def shape(self, X, Z, U, S, R):
        a = np.abs(U)
        h = R + 7.0 * fbm(X, Z, 150.0, 4, 44) * ss(8, 70, a) + .10 * np.clip(-U - 5, 0, 120) - .07 * np.clip(U - 5, 0, 120)
        h += 2.2 * np.clip(fbm(X, Z, 50.0, 3, 45) + .1, 0, 1) * ss(4.5, 11, a) * 1.7 + .5 * fbm(X, Z, 11.0, 3, 46) * ss(4, 10, a)
        h += _hills(X, Z, U, 330.0, 1400.0, 55, 110, 1200)
        return h

    def trees(self, X, Z, U, S, H, slope):
        a = np.abs(U)
        d = np.clip(.5 + .7 * fbm(X, Z, 100.0, 3, 91), 0, .88) * ss(5.2, 10, a) * (1 - ss(.75, 1.15, slope))
        open_ = ss(.35, .55, fbm(X, Z, 260.0, 2, 92))
        d *= 1 - .9 * open_
        kind = np.clip(.5 + .6 * fbm(X, Z, 110.0, 2, 93), 0, 1) * .99
        low = np.clip(.3 + .5 * fbm(X, Z, 34.0, 3, 94) + .4 * open_, 0, 1) * ss(3.4, 5.5, a)
        return d, kind, low


class Mud(Place):
    """6. 비 오는 날의 진창길, 잎 넓은 덤불."""
    key, seed, sun = 'mud', 16, (165.0, 46.0)
    road = [(120, 1000), (60, 800), (-50, 620), (-75, 430), (15, 260), (80, 90), (45, -90), (-60, -250), (-90, -430), (0, -600), (70, -790), (50, -1000)]
    leaf = (2.0, 11.0, .13)
    wide = 2.6

    def rise(self, s):
        return 2.4 * np.sin(s / 118.0) + 1.3 * np.sin(s / 53.0 + 1)

    def shape(self, X, Z, U, S, R):
        a = np.abs(U)
        h = R + 4.0 * fbm(X, Z, 105.0, 4, 47) * ss(7, 55, a)
        h += 2.4 * np.clip(fbm(X, Z, 42.0, 3, 48) + .2, 0, 1) * ss(4.2, 9, a) * 1.5 + .5 * fbm(X, Z, 10.0, 3, 49) * ss(3.8, 9, a)
        h += _hills(X, Z, U, 300.0, 1250.0, 56, 100, 1000)
        return h

    def trees(self, X, Z, U, S, H, slope):
        a = np.abs(U)
        d = np.clip(.38 + .75 * fbm(X, Z, 80.0, 3, 96), 0, .85) * ss(4.8, 10, a) * (1 - ss(.8, 1.2, slope))
        kind = np.clip(.68 + .5 * fbm(X, Z, 120.0, 2, 97), 0, 1) * .99
        low = np.clip(.62 + .5 * fbm(X, Z, 28.0, 3, 98), 0, 1) * ss(3.2, 4.8, a)
        return d, kind, low


class Snow(Place):
    """7. 눈 덮인 산길, 개마고원으로."""
    key, seed, sun = 'snow', 17, (82.0, 10.0)
    road = [(60, 1235), (110, 1000), (20, 790), (-95, 610), (-60, 400), (70, 230), (120, 20), (20, -170), (-110, -330), (-95, -550), (20, -740), (70, -950), (40, -1235)]
    grade = .07
    leaf = (1.0, 15.0, .11)
    drops = (460000, 260000)
    hold = (9.0, 50.0)
    gap = (.80, 42)

    def rise(self, s):
        return 66.0 * ss(250, 1650, s) + 2.2 * np.sin(s / 88.0) * ss(1900, 1600, s)

    def shape(self, X, Z, U, S, R):
        a = np.abs(U)
        up = ss(1550, 1950, S)                                         # 끝에서 너른 고원이 열림
        h = R + 6.0 * fbm(X, Z, 140.0, 4, 57) * ss(8, 70, a) * (1 - .6 * up) + .5 * fbm(X, Z, 14.0, 3, 58) * ss(4, 11, a)
        side = np.where(U < 0, .34, -.16) * np.clip(a - 6, 0, 260) * (1 - up)
        m = peaks(X, Z, 2100.0, 9, 59, worn=.75)
        k = ss(90 + 900 * up, 1500 + 1500 * up, a)
        return h + side + 1250 * k * np.clip(m - .22 + .25 * k, .01, None) * self.low(X, Z)

    def trees(self, X, Z, U, S, H, slope):
        a = np.abs(U)
        up = ss(1550, 1950, S)
        d = np.clip(.42 + .8 * fbm(X, Z, 110.0, 4, 99), 0, .85) * ss(6, 12, a) * (1 - ss(.75, 1.1, slope)) * (1 - ss(230, 420, H)) * (1 - .88 * up)
        kind = np.clip(.5 + .5 * fbm(X, Z, 90.0, 2, 100), 0, 1) * .99
        low = np.clip(.15 + .5 * fbm(X, Z, 30.0, 3, 101), 0, 1) * ss(4, 7, a)
        return d, kind, low


PLACES = [Pine(), River(), Pass(), Sand(), Night(), Mud(), Snow()]
