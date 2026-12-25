#!/usr/bin/env python3
"""최종장1(강릉 공군 기지)의 싸움과 영상에서 나는 소리를 만듭니다 ((다음 버전)):
python sound.py [이름 앞부분 ...]   (AIRBASE_SOUNDS: 들어 볼 다른 폴더에)
비행기가 나는 소리는 여기 없습니다(tools/saetbyol/sound.py, tools/an2/sound.py). 모두 녹음이 아니라 셈으로 만든 소리입니다.
내 자리에서
- f1_gun: 발칸이 쏘는 동안 끊기지 않고 도는 고리. 1초에 50발이 터지는 소리가 하나로 이어진 '부우욱' 하는 울림. 한 발마다 세기와
  간격이 조금씩 다르고, 땅과 언덕에 되튄 소리가 깔립니다.
- f1_gun_end(.wav, __1): 방아쇠를 놓은 뒤. 메아리가 굴러가고 총열이 헛돌다 멎습니다.
- f1_spin: 총열과 포탑을 돌리는 모터의 고리(게임이 빠르기에 맞춰 높이를 바꿈).
- f1_belt, f1_ready, f1_hot: 탄띠 갈기를 시작할 때(4.5초), 다 걸었을 때, 너무 뜨거워졌을 때.   f1_work(3): 1분 동안 갈면서 이따금 나는
  달그락거림.
- f1_gun2: 옆 자리의 발칸이 쏘는 소리(고리. 높은 소리가 깎이고 메아리가 더 큼).
- f1_sit, f1_down: 자리에 앉고 내려서는 소리.   f1_tarp: 새로 산 발칸의 방수포를 걷는 소리.
하늘에서
- f1_buzz(.wav, __1): 자폭 드론의 오토바이 같은 엔진 고리(내리꽂을 때와 지나갈 때 게임이 높이를 바꿈).
- f1_burst(4), f1_clank(4): 드론이 터지는 소리, 큰 비행기에 맞는 소리.   f1_theirs(4): AN-2 기관총.
- f1_drop(2), f1_fall(2): 드론이 떨군 작은 폭탄, 큰 폭탄이 떨어지는 휘파람 소리.   f1_chute(2): 낙하산이 펴지는 소리.
- f1_launch(2): 신궁과 공대지 미사일이 나가는 소리.
기지에서
- f1_boom(4), f1_far(3): 가까운 폭발과 먼 폭발.   f1_siren: 공습 사이렌.   f1_radio(3): 무전기가 켜지고 꺼지는 소리.
- f1_klaxon: 기지가 위태로울 때의 경보.   f1_amb: 언덕 위의 바람과 멀리서 타는 불(고리).
- f1_deaf: 영상에서 폭탄이 바로 옆에 떨어진 뒤의 귀울림과 심장 소리.
절반 크기로 적기, 이음매 없는 고리, 가장 조용한 자리에서 시작하기는 스테이지 4 드론의 소리 도구(tools/make_drone_sounds.py)와 같고
그 도구의 함수를 그대로 씁니다. 난수는 소리마다 정해져 있어 돌릴 때마다 같은 소리가 나옵니다. numpy와 scipy가 필요합니다."""
import importlib.util
import os
import sys
import wave
import numpy as np
from scipy import signal

HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('drone_sounds', os.path.join(HERE, '..', 'make_drone_sounds.py'))
D = importlib.util.module_from_spec(_s)
_s.loader.exec_module(D)
SR, TAU = D.SR, D.TAU
OUT = os.environ.get('AIRBASE_SOUNDS') or os.path.join(HERE, '..', '..', 'godot', 'sounds')
SHOTS, BARRELS = 50.0, 6                    # 1초에 쏘는 수(게임의 25발 x 2)와 총열 수


# ------------------------------------------------------------------------------------------------ 함께 쓰는 것
def blast(n, T, fall=1.6, rise=0.00025):
    """폭발의 첫 압력파: 곧장 솟아 T초에 0을 지나 그 아래로 내려갔다 돌아옴"""
    t = np.arange(n) / SR
    return (1 - t / T) * np.exp(-fall * t / T) * np.clip(t / rise, 0, 1)


def ring_add(x, y, at, g=1.0):
    """고리 x의 at초에 y를 얹음(끝을 넘으면 처음으로 이어짐)"""
    n = len(x)
    i = (int(round(at * SR)) + np.arange(len(y))) % n
    np.add.at(x, i, g * y)


def ring_through(x, h):
    """고리 x가 울림 h를 지나감(이음매 없이)"""
    n = len(x)
    k = np.zeros(n)
    ring_add(k, h, 0)
    return np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(k), n)


def open_air(rng, rt, low, first=((0.21, 0.5), (0.47, 0.34), (0.83, 0.22))):
    """들판의 울림: 언덕과 격납고에서 돌아오는 메아리 몇과 그 뒤에 길게 깔리는 낮은 소리"""
    n = int(rt * 1.2 * SR)
    t = np.arange(n) / SR
    w = D.band(rng.standard_normal(n), 60, low) * np.exp(-6.9 * t / rt) * np.clip(t / 0.05, 0, 1)
    h = 0.6 * w / np.sqrt((w * w).sum())
    for at, g in first:
        k = int(at * SR)
        m = int(0.05 * SR)
        e = D.band(rng.standard_normal(m) * np.exp(-np.arange(m) / (0.012 * SR)), 80, low * 0.8)
        if k + m < n:
            h[k:k + m] += g * e / np.sqrt((e * e).sum())
    return h


def with_air(rng, x, wet, rt=1.6, low=1200.0, **k):
    return x + wet * signal.fftconvolve(x, open_air(rng, rt, low, **k))[:len(x)]


def noise(rng, n, lo, hi, order=2):
    return D.band(rng.standard_normal(n), lo, hi, order)


def sweep(f):
    """높이가 f(t)인 소리의 위상"""
    return TAU * np.cumsum(f) / SR


def half_rate(x):
    """높은 소리가 없는 것은 절반의 표본으로"""
    return signal.resample_poly(x, 1, 2)


def half_ring(x):
    n = len(x) // 4 * 4
    return np.fft.irfft(np.fft.rfft(x)[:n // 4 + 1], n // 2) / 2


# ------------------------------------------------------------------------------------------------ 내 자리
def gun():
    rng = np.random.default_rng(7101)
    n = int(2.4 * SR)
    count = int(round(2.4 * SHOTS))
    x = np.zeros(n)
    own = 1 + 0.10 * rng.standard_normal(BARRELS)                                     # 총열마다 조금씩 다름
    for i in range(count):
        at = i / SHOTS + rng.normal(0, 0.00028)
        g = own[i % BARRELS] * np.exp(rng.normal(0, 0.09))
        ring_add(x, blast(int(0.016 * SR), 0.0023 * np.exp(rng.normal(0, 0.05))), at, 1.00 * g)
        m = int(0.030 * SR)
        t = np.arange(m) / SR
        gas = noise(rng, m, 260, 7500, 1) * np.exp(-t / 0.0052) + 0.42 * noise(rng, m, 120, 900) * np.exp(-t / 0.011)
        ring_add(x, gas, at + 0.0004, 0.50 * g)
        ring_add(x, np.sin(TAU * 72 * t + 0.3) * np.exp(-t / 0.013), at, 0.62 * g)
    x = x / D.rms(x)
    x = x + 0.42 * np.roll(x, int(0.0052 * SR)) + 0.20 * np.roll(x, int(0.0117 * SR))      # 땅에 되튄 소리
    deep = ring_through(x, open_air(rng, 1.7, 900))
    x = x / D.rms(x) + 0.34 * deep / D.rms(deep)
    ph = D.ring_turns(SHOTS / BARRELS * (1 + D.ring_wander(rng, n, 5, 0.002)), n)
    x += 0.055 * np.sin(73 * ph) + 0.030 * np.sin(146 * ph + 0.8) + 0.05 * np.sin(31 * ph + 2.0)
    x = np.tanh(0.62 * x / D.rms(x))
    return SR, D.quiet_seam(x * D.db(-16.5) / D.rms(x))


def gun_end(seed):
    rng = np.random.default_rng(7110 + seed)
    n = int(2.3 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for i in range(3):                                                               # 마지막 몇 발
        D.add(x, blast(int(0.018 * SR), 0.0024), i / SHOTS, 0.9 - 0.12 * i)
        D.add(x, noise(rng, int(0.04 * SR), 260, 7000, 1) * np.exp(-np.arange(int(0.04 * SR)) / (0.006 * SR)), i / SHOTS, 0.45)
    x = with_air(rng, x, 1.9, 2.1, 1100, first=((0.16, 0.8), (0.37 + 0.03 * seed, 0.62), (0.74, 0.36), (1.18, 0.22)))
    wind = np.exp(-t / 0.46)                                                          # 모터가 꺼지고 총열이 헛돎
    turn = sweep(SHOTS / BARRELS * wind)
    whir = 0.060 * np.sin(73 * turn) + 0.040 * np.sin(31 * turn + 1) + 0.022 * np.sin(146 * turn)
    x += whir * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.75)
    pawl = (turn * BARRELS / TAU).astype(int)
    for k in np.nonzero(np.diff(pawl))[0]:
        if t[k] > 0.12:
            D.add(x, D.modes(int(0.02 * SR), [2100 + 90 * rng.standard_normal(), 3700, 5200], [0.004, 0.003, 0.002], [0.05, 0.035, 0.02]), t[k], min(1.0, 0.5 + t[k]))
    for k in range(9):                                                               # 탄피가 땅에 떨어져 구름
        at = 0.10 + 0.9 * rng.random() ** 1.3
        f = rng.uniform(2300, 4300)
        D.add(x, D.modes(int(0.09 * SR), [f, f * 2.1, f * 3.3], [0.028, 0.016, 0.009], [0.05, 0.03, 0.018], rng), at, rng.uniform(0.3, 1.0))
    return SR, D.level(D.finish(x, 0.25), -17.5)


def spin():
    rng = np.random.default_rng(7120)
    n = int(2.0 * SR)
    ph = D.ring_turns(8.0 * (1 + D.ring_wander(rng, n, 6, 0.0025)), n)
    x = np.zeros(n)
    for k, g in ((52, 0.55), (104, 0.30), (156, 0.14), (17, 0.35), (34, 0.20), (6, 0.25), (12, 0.12)):
        x += g * (1 + D.ring_wander(rng, n, 12, 0.25)) * np.sin(k * ph + rng.uniform(0, TAU))
    x /= D.rms(x)
    grind = D.ring_noise(rng, n, [(80, -30), (300, -12), (900, -2), (1900, 0), (3600, -4), (7000, -15), (20000, -40)]) * (1 + 0.5 * np.sin(6 * ph) ** 2)
    x = x + 0.55 * grind / D.rms(grind)
    return SR, D.quiet_seam(x * D.db(-27.0) / D.rms(x))


def knock(rng, f, tau, m=0.12, thud=0.6):
    """쇠와 쇠가 부딪침: 제 소리 몇에 둔한 소리와 짧은 잡음"""
    k = int(m * SR)
    t = np.arange(k) / SR
    f = np.array([1.0, 1.52, 2.34, 3.18, 4.42]) * f * (1 + 0.02 * rng.standard_normal(5))
    x = D.modes(k, f, tau * np.array([1.0, 0.8, 0.6, 0.4, 0.3]), [0.8, 0.65, 0.5, 0.36, 0.24], rng)
    return x + thud * np.sin(TAU * 170 * t) * np.exp(-t / 0.022) + 0.55 * noise(rng, k, 900, 9000, 1) * np.exp(-t / 0.0035)


def rattle(rng, x, a, b, rate, g):
    """a초에서 b초까지 1초에 rate번 달그락"""
    at = a
    while at < b:
        u = (at - a) / (b - a)
        D.add(x, knock(rng, rng.uniform(1300, 2600), 0.018, 0.07, 0.25), at, g * rng.uniform(0.35, 1.0) * (0.55 + 0.45 * np.sin(np.pi * u)))
        at += rng.exponential(1.0 / rate) * 0.7 + 0.3 / rate


def belt():
    rng = np.random.default_rng(7130)
    n = int(4.5 * SR)
    x = np.zeros(n)
    D.add(x, knock(rng, 760, 0.050, 0.25, 1.1), 0.05, 0.9)                            # 덮개를 엶
    D.add(x, knock(rng, 1240, 0.030, 0.2, 0.5), 0.16, 0.6)
    rattle(rng, x, 0.34, 1.05, 34, 0.42)                                              # 남은 탄띠를 걷어 냄
    D.add(x, knock(rng, 420, 0.075, 0.35, 1.6), 1.22, 0.95)                           # 새 상자를 내려놓음
    D.add(x, knock(rng, 610, 0.055, 0.3, 1.0), 1.36, 0.5)
    rattle(rng, x, 1.55, 2.95, 40, 0.50)                                              # 새 탄띠를 끌어다 거는 소리
    cloth = noise(rng, int(1.5 * SR), 500, 3800, 1) * np.abs(noise(rng, int(1.5 * SR), 0, 7)) * 14
    D.add(x, cloth, 1.5, 0.05)
    D.add(x, knock(rng, 980, 0.034, 0.2, 0.7), 3.08, 0.7)
    D.add(x, knock(rng, 700, 0.060, 0.3, 1.5), 3.42, 1.15)                            # 덮개를 닫음
    m = int(0.62 * SR)                                                               # 모터가 한 번 돌며 첫 발을 물림
    t = np.arange(m) / SR
    turn = sweep(9.0 * np.sin(np.pi * np.clip(t / 0.60, 0, 1)) ** 0.7)
    w = (0.34 * np.sin(52 * turn) + 0.18 * np.sin(104 * turn) + 0.22 * np.sin(17 * turn)) * np.sin(np.pi * np.clip(t / 0.62, 0, 1)) ** 0.6
    D.add(x, w, 3.62, 0.50)
    rattle(rng, x, 3.66, 4.14, 42, 0.26)
    D.add(x, knock(rng, 1120, 0.030, 0.2, 1.0), 4.24, 0.8)
    x = with_air(rng, x, 0.10, 0.7, 2200)
    return SR, D.level(D.finish(x, 0.05), -23.0)


def work(seed):
    """탄띠를 가는 1분 동안 이따금: 상자를 밀어 놓거나, 탄띠를 조금씩 당기거나, 쇠붙이를 만지는 소리"""
    rng = np.random.default_rng(7135 + seed)
    x = np.zeros(int(1.5 * SR))
    if seed == 0:
        rattle(rng, x, 0.05, 0.62, 30, 0.42)
        D.add(x, knock(rng, 880, 0.035, 0.2, 0.6), 0.78, 0.55)
    elif seed == 1:
        drag = noise(rng, int(0.45 * SR), 300, 2600, 1) * np.sin(np.pi * np.linspace(0, 1, int(0.45 * SR))) ** 0.7
        D.add(x, drag / np.abs(drag).max(), 0.05, 0.22)
        D.add(x, knock(rng, 430, 0.070, 0.3, 1.5), 0.52, 0.85)
        D.add(x, knock(rng, 1310, 0.022, 0.12, 0.3), 0.93, 0.30)
    else:
        for k in range(4):
            D.add(x, knock(rng, rng.uniform(1000, 1700), 0.026, 0.14, 0.4), 0.06 + 0.21 * k + rng.uniform(0, 0.05), rng.uniform(0.35, 0.7))
        rattle(rng, x, 0.90, 1.18, 26, 0.26)
    return SR, D.level(D.finish(with_air(rng, x, 0.10, 0.6, 2200), 0.1), -27.0)


def gun2():
    """옆 발칸: 내 것과 같은 소리를 다른 난수로 지어, 10 m 남짓 떨어져 듣는 만큼 높은 소리를 깎고 언덕의 울림을 더함"""
    rng = np.random.default_rng(7160)
    n = int(2.4 * SR)
    count = int(round(2.4 * SHOTS))
    x = np.zeros(n)
    own = 1 + 0.12 * rng.standard_normal(BARRELS)
    for i in range(count):
        at = i / SHOTS + rng.normal(0, 0.00035)
        g = own[i % BARRELS] * np.exp(rng.normal(0, 0.10))
        ring_add(x, blast(int(0.018 * SR), 0.0029 * np.exp(rng.normal(0, 0.05))), at, g)
        m = int(0.032 * SR)
        t = np.arange(m) / SR
        ring_add(x, noise(rng, m, 200, 3600, 1) * np.exp(-t / 0.0062), at + 0.0005, 0.42 * g)
        ring_add(x, np.sin(TAU * 66 * t + 0.3) * np.exp(-t / 0.014), at, 0.60 * g)
    f = np.fft.rfftfreq(n, 1 / SR)
    x = np.fft.irfft(np.fft.rfft(x) / (1 + (f / 2600.0) ** 2) ** 0.75, n)
    x = x / D.rms(x)
    x = x + 0.5 * np.roll(x, int(0.0128 * SR))
    deep = ring_through(x, open_air(rng, 2.0, 1000))
    x = x / D.rms(x) + 0.62 * deep / D.rms(deep)
    x = np.tanh(0.55 * x / D.rms(x))
    return SR, D.quiet_seam(x * D.db(-18.5) / D.rms(x))


def sit():
    rng = np.random.default_rng(7165)
    x = np.zeros(int(0.6 * SR))
    rub = noise(rng, int(0.22 * SR), 400, 3400, 1) * np.sin(np.pi * np.linspace(0, 1, int(0.22 * SR)))
    D.add(x, rub / np.abs(rub).max(), 0.0, 0.16)
    D.add(x, knock(rng, 360, 0.050, 0.25, 1.9), 0.13, 0.9)
    D.add(x, knock(rng, 1080, 0.024, 0.14, 0.4), 0.26, 0.42)
    return SR, D.level(D.finish(with_air(rng, x, 0.10, 0.5, 2000), 0.08), -24.5)


def down():
    rng = np.random.default_rng(7168)
    x = np.zeros(int(0.8 * SR))
    D.add(x, knock(rng, 1180, 0.024, 0.14, 0.35), 0.0, 0.40)
    for at, g in ((0.17, 1.0), (0.29, 0.72)):                                        # 두 발이 나무판에
        k = int(0.16 * SR)
        t = np.arange(k) / SR
        board = D.modes(k, [118, 205, 331, 470], [0.040, 0.030, 0.020, 0.013], [0.9, 0.6, 0.35, 0.2], rng) + 0.35 * noise(rng, k, 250, 2200, 1) * np.exp(-t / 0.010)
        D.add(x, board, at, g)
    rub = noise(rng, int(0.3 * SR), 500, 3000, 1) * np.sin(np.pi * np.linspace(0, 1, int(0.3 * SR)))
    D.add(x, rub / np.abs(rub).max(), 0.02, 0.12)
    return SR, D.level(D.finish(with_air(rng, x, 0.10, 0.5, 1800), 0.12), -24.0)


def tarp():
    """끈이 풀려 툭 떨어지고, 두꺼운 천이 쇠 위를 쓸며 벗겨져 뒤에 떨어짐"""
    rng = np.random.default_rng(7170)
    n = int(1.9 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    D.add(x, knock(rng, 300, 0.030, 0.2, 1.2), 0.02, 0.30)
    slide = noise(rng, n, 260, 4200, 1) * np.clip((t - 0.10) / 0.12, 0, 1) * np.exp(-np.clip(t - 0.85, 0, None) / 0.10) * (0.7 + 0.5 * np.sin(TAU * 1.1 * t))
    x += 0.42 * slide / np.abs(slide).max()
    flap = np.clip(np.sin(TAU * (9.0 * t + 2.2 * t * t)), 0, 1) ** 4 * np.exp(-((t - 0.72) / 0.36) ** 2)
    beat = noise(rng, n, 120, 1500, 1) * flap
    x += 0.95 * beat / np.abs(beat).max()
    k = int(0.4 * SR)
    s = np.arange(k) / SR
    heap = np.sin(TAU * 74 * s) * np.exp(-s / 0.05) + 0.9 * noise(rng, k, 90, 900, 1) * np.exp(-s / 0.06) * 6
    D.add(x, heap / np.abs(heap).max(), 1.12, 0.85)
    return SR, D.level(D.finish(with_air(rng, x, 0.12, 0.7, 1800), 0.2), -21.5)


def ready_(seed):
    rng = np.random.default_rng(7140 + seed)
    x = np.zeros(int(0.45 * SR))
    D.add(x, knock(rng, 900, 0.040, 0.2, 1.0), 0.004, 0.8)
    D.add(x, knock(rng, 640, 0.060, 0.3, 1.6), 0.115 + 0.01 * seed, 1.0)
    return SR, D.level(D.finish(with_air(rng, x, 0.12, 0.5, 2400), 0.06), -22.5)


def hot():
    rng = np.random.default_rng(7150)
    n = int(1.7 * SR)
    t = np.arange(n) / SR
    steam = noise(rng, n, 2200, 11000, 1) * np.clip(t / 0.03, 0, 1) * (np.exp(-t / 0.42) + 0.10) * (1 + 0.5 * noise(rng, n, 0, 24) * 25)
    x = 0.42 * steam / np.abs(steam).max()
    for k in range(16):                                                              # 식으며 똑딱거리는 쇠
        at = 0.12 + 1.35 * rng.random() ** 0.8
        D.add(x, D.modes(int(0.05 * SR), [rng.uniform(2600, 5200), rng.uniform(5400, 8000)], [0.007, 0.004], [0.22, 0.12], rng), at, rng.uniform(0.3, 1.0))
    D.add(x, knock(rng, 520, 0.07, 0.3, 1.4), 0.0, 0.42)
    return SR, D.level(D.finish(x, 0.2), -25.0)


# ------------------------------------------------------------------------------------------------ 하늘
def buzz(seed):
    rng = np.random.default_rng(7160 + seed)
    T = 3.2 + 0.4 * seed
    n = int(T * SR)
    hz = (116.0, 128.0)[seed]
    ph = D.ring_turns(hz * (1 + D.ring_wander(rng, n, 11, 0.009)), n)                    # 한 번 터질 때마다 한 바퀴
    turn = ph / TAU
    x = np.zeros(n)
    own = 1 + 0.22 * rng.standard_normal(4)                                          # 실린더 넷이 저마다 다름
    m = int(0.020 * SR)
    t = np.arange(m) / SR
    for k in np.nonzero(np.diff(np.floor(np.r_[turn, turn[-1] + hz / SR])))[0]:
        c = int(round(turn[k])) % 4
        g = own[c] * np.exp(rng.normal(0, 0.10))
        pop = blast(m, 0.0011, 1.1) + 0.70 * np.sin(TAU * 335 * t) * np.exp(-t / 0.0034) + 0.42 * np.sin(TAU * 910 * t + 0.5) * np.exp(-t / 0.0017) + 0.26 * np.sin(TAU * 1980 * t) * np.exp(-t / 0.0010)
        pop += 0.30 * rng.standard_normal(m) * np.exp(-t / 0.0016)
        ring_add(x, pop, (k + rng.normal(0, 7)) / SR, g)
    X = np.fft.rfft(x)                                                               # 소음기를 지나며 아주 높은 소리는 줄어듦
    f = np.fft.rfftfreq(n, 1 / SR)
    x = np.fft.irfft(X / (1 + (f / 3400) ** 2) * np.clip(f / 70, 0, 1), n)
    x /= D.rms(x)
    prop = D.ring_turns(hz / 2 * (1 + D.ring_wander(rng, n, 11, 0.004)), n)              # 뒤의 프로펠러
    for j in range(1, 9):
        x += 0.26 * j ** -0.8 * np.sin(2 * j * prop + rng.uniform(0, TAU))
    air = D.ring_noise(rng, n, [(60, -30), (300, -8), (900, 0), (2400, -2), (5000, -9), (20000, -34)])
    x += 0.20 * air * (1 + D.ring_wander(rng, n, 30, 0.6))
    return SR, D.quiet_seam(x * D.db(-22.0) / D.rms(x))


def bits(rng, x, a, b, count, g, lo=1700, hi=5200):
    """a초에서 b초까지 조각이 떨어져 튐"""
    for k in range(count):
        at = a + (b - a) * rng.random() ** 1.5
        f = rng.uniform(lo, hi)
        D.add(x, D.modes(int(0.11 * SR), [f, f * 1.71, f * 2.63], [0.030, 0.018, 0.010], [0.5, 0.34, 0.22], rng), at, g * rng.uniform(0.2, 1.0) * np.exp(-(at - a) / (b - a)))


def burst(seed):
    rng = np.random.default_rng(7180 + seed)
    n = int(1.5 * SR)
    t = np.arange(n) / SR
    x = 1.0 * blast(n, 0.0034 + 0.0006 * seed, 1.5)
    x += 0.75 * np.sin(sweep(58 + 90 * np.exp(-t / 0.05))) * np.exp(-t / 0.10)
    x += 0.95 * noise(rng, n, 180, 1500) * np.exp(-t / 0.085) * np.clip(t / 0.002, 0, 1)
    x += 0.60 * noise(rng, n, 1500, 9000, 1) * np.exp(-t / 0.030)
    D.add(x, 0.50 * noise(rng, int(0.5 * SR), 110, 700) * np.exp(-np.arange(int(0.5 * SR)) / (0.11 * SR)) * np.clip(np.arange(int(0.5 * SR)) / (0.02 * SR), 0, 1), 0.055 + 0.015 * seed)   # 기름에 불이 붙음
    bits(rng, x, 0.05, 1.1, 15, 0.10)
    x = with_air(rng, x, 0.55, 1.3, 1500, first=((0.17 + 0.02 * seed, 0.5), (0.42, 0.3)))
    return SR, D.level(D.finish(x, 0.25), -17.0)


def clank(seed):
    rng = np.random.default_rng(7190 + seed)
    n = int(0.42 * SR)
    t = np.arange(n) / SR
    x = 0.8 * blast(n, 0.0011, 1.4) + 0.55 * noise(rng, n, 1200, 9500, 1) * np.exp(-t / 0.009)
    f = rng.uniform(620, 980)
    x += D.modes(n, f * np.array([1, 1.47, 2.09, 2.56, 3.39, 4.17]), np.array([0.085, 0.070, 0.055, 0.045, 0.030, 0.02]), [0.42, 0.40, 0.34, 0.26, 0.20, 0.14], rng)
    x += 0.5 * np.sin(TAU * 150 * t) * np.exp(-t / 0.03)
    return SR, D.level(D.finish(with_air(rng, x, 0.3, 0.8, 1800), 0.08), -20.0)


def theirs(seed):
    rng = np.random.default_rng(7200 + seed)
    n = int(0.6 * SR)
    x = np.zeros(n)
    snap = np.zeros(int(0.004 * SR))                                                 # 총알이 귀 옆을 지나는 짧은 채찍 소리
    m = int(0.0011 * SR)
    snap[:m] = np.linspace(1, -1, m)
    D.add(x, D.band(np.r_[snap, np.zeros(600)], 900, 12000, 1), 0.0, 0.9)
    D.add(x, noise(rng, int(0.02 * SR), 2000, 9000, 1) * np.exp(-np.arange(int(0.02 * SR)) / (0.003 * SR)), 0.0, 0.18)
    k = int(0.25 * SR)
    t = np.arange(k) / SR
    thump = D.band(0.9 * blast(k, 0.0017, 1.4) + 1.25 * noise(rng, k, 220, 2400) * np.exp(-t / 0.013) + 0.22 * np.sin(TAU * 142 * t) * np.exp(-t / 0.020), 120, 2800)
    D.add(x, thump, 0.030 + 0.006 * seed, 1.5)
    return SR, D.level(D.finish(with_air(rng, x, 0.55, 0.9, 1000), 0.12), -22.5)


def whistle(seed, T, hi, lo, seed0, grow, want):
    rng = np.random.default_rng(seed0 + seed)
    n = int(T * SR)
    t = np.arange(n) / SR
    u = t / T
    f = (hi + (lo - hi) * u ** 1.35) * (1 + 0.004 * np.sin(TAU * 7.3 * t + seed))
    ph = sweep(f)
    flut = 1 + 0.30 * np.sin(TAU * (11 + 2 * seed) * t) + 0.18 * np.sin(TAU * 23.7 * t + 1)
    x = (np.sin(ph) + 0.30 * np.sin(2 * ph + 0.6) + 0.12 * np.sin(3 * ph)) * flut
    w = rng.standard_normal(n)                                                       # 휘파람 둘레의 바람
    near = signal.lfilter([1], [1, 0], w)
    mix = D.band(near, 300, 6000, 1)
    x = x / D.rms(x) + 0.55 * (mix / D.rms(mix)) * (1 + 0.5 * np.sin(ph * 0.013))
    x *= (0.10 + 0.90 * u ** grow) * np.clip(t / 0.10, 0, 1)
    return SR, D.level(D.finish(x, 0.035), want, 0.6)


def drop(seed):
    sr, x = whistle(seed, 1.5, 2100, 1250, 7210, 0.6, -31.0)
    rng = np.random.default_rng(7214 + seed)
    D.add(x, knock(rng, 1900, 0.016, 0.06, 0.2), 0.0, 0.05)                           # 걸쇠가 풀림
    return sr, x


def fall(seed): return whistle(seed, 2.3, 2500 - 300 * seed, 820, 7220, 1.8, -22.0)


def chute(seed):
    rng = np.random.default_rng(7230 + seed)
    n = int(1.1 * SR)
    t = np.arange(n) / SR
    cloth = noise(rng, n, 160, 1600, 1)
    x = cloth * np.exp(-((t - 0.10) / 0.055) ** 2) * 1.2 + 0.9 * np.sin(sweep(60 + 60 * np.exp(-t / 0.06))) * np.exp(-((t - 0.12) / 0.06) ** 2)
    flap = np.clip(np.sin(TAU * (17 + 3 * seed) * t * (1 - 0.25 * t)), 0, 1) ** 3
    x += 0.75 * noise(rng, n, 300, 3200, 1) * flap * np.exp(-t / 0.33) * np.clip(t / 0.12, 0, 1)
    return SR, D.level(D.finish(x, 0.3), -26.0)


def launch(seed):
    rng = np.random.default_rng(7240 + seed)
    n = int(3.2 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    D.add(x, blast(int(0.05 * SR), 0.0046, 1.2), 0.0, 1.0)                             # 관에서 퉁 나감
    D.add(x, noise(rng, int(0.3 * SR), 140, 1800) * np.exp(-np.arange(int(0.3 * SR)) / (0.05 * SR)), 0.0, 0.9)
    at = 0.34                                                                        # 조금 떨어져서 불이 붙고 멀어짐
    k = n - int(at * SR)
    s = np.arange(k) / SR
    raw = rng.standard_normal(k)
    near = D.band(raw, 90, 9000, 1)
    mid = D.band(raw, 70, 2200)
    far_ = D.band(raw, 50, 600)
    go = np.clip(s / 0.02, 0, 1)
    roar = near * np.exp(-s / 0.22) * 1.25 + mid * np.exp(-s / 0.62) * 1.05 + far_ * np.exp(-s / 1.25) * 1.5
    roar *= go * (1 + 0.45 * noise(rng, k, 0, 60) * 9)                                   # 찢어지는 듯한 일렁임
    D.add(x, roar, at, 0.85)
    D.add(x, blast(int(0.05 * SR), 0.0030, 1.3), at, 0.8)
    x = with_air(rng, x, 0.40, 1.9, 1300)
    return SR, D.level(D.finish(x, 0.6), -17.0)


# ------------------------------------------------------------------------------------------------ 기지
def boom(seed):
    rng = np.random.default_rng(7250 + seed)
    n = int(3.6 * SR)
    t = np.arange(n) / SR
    x = 1.25 * blast(n, 0.0082 + 0.0012 * seed, 1.5, 0.0004)
    x += 0.72 * np.sin(sweep(36 + 3 * seed + 72 * np.exp(-t / 0.085))) * np.exp(-t / 0.33)
    x += 0.95 * noise(rng, n, 36, 210) * np.exp(-t / 0.50) * np.clip(t / 0.006, 0, 1)
    x += 1.55 * noise(rng, n, 170, 1200) * (np.exp(-t / 0.13) + 0.34 * np.exp(-t / 0.65)) * np.clip(t / 0.003, 0, 1)      # (작은 스피커로도 들리는 몸통)
    x += 1.05 * noise(rng, n, 1100, 9000, 1) * (np.exp(-t / 0.045) + 0.08 * np.exp(-t / 0.5))
    # 불덩이가 구르는 소리: 거친 파열이 잦아듦
    roll = noise(rng, n, 90, 700) * np.clip(noise(rng, n, 0, 13) * 60, 0, None)
    x += 0.55 * roll / np.abs(roll).max() * 3 * np.exp(-t / 0.75) * np.clip(t / 0.08, 0, 1)
    for k in range(40):                                                              # 흙과 조각이 쏟아짐
        at = 0.45 + 2.3 * rng.random() ** 1.4
        m = int(0.05 * SR)
        s = np.arange(m) / SR
        g = rng.uniform(0.15, 1.0) * np.exp(-(at - 0.45) / 1.3)
        D.add(x, noise(rng, m, 260, 3400, 1) * np.exp(-s / rng.uniform(0.004, 0.012)) + 0.5 * np.sin(TAU * rng.uniform(90, 190) * s) * np.exp(-s / 0.014), at, 0.13 * g)
    bits(rng, x, 0.5, 2.6, 9, 0.030, 900, 3000)
    x = with_air(rng, x, 0.85, 2.4, 700, first=((0.28 + 0.04 * seed, 0.55), (0.66, 0.42), (1.21, 0.26)))
    x = np.tanh(1.15 * x / np.abs(x).max() * 1.6)
    return SR, D.level(D.finish(x, 0.6), -14.8, 0.86)


def far(seed):
    rng = np.random.default_rng(7260 + seed)
    n = int(4.0 * SR)
    t = np.arange(n) / SR
    x = 0.9 * np.sin(sweep(30 + 34 * np.exp(-t / 0.13))) * np.exp(-t / 0.50) * np.clip(t / 0.012, 0, 1)
    x += 1.4 * noise(rng, n, 26, 150) * np.exp(-t / 0.75) * np.clip(t / 0.02, 0, 1)
    x += 1.15 * noise(rng, n, 120, 560) * np.exp(-t / 0.34) * np.clip(t / 0.012, 0, 1)
    x = with_air(rng, x, 1.0, 3.0, 480, first=((0.36, 0.5), (0.80 + 0.07 * seed, 0.45), (1.5, 0.3)))
    x = half_rate(D.level(D.finish(x, 0.9), -26.0, 0.70))
    return SR // 2, x


def siren():
    rng = np.random.default_rng(7270)
    T = 10.5
    n = int(T * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    # 스피커 셋이 저마다 조금씩 늦게, 조금씩 다른 높이로
    for late, g, tune, low in ((0.00, 1.0, 1.0, 2600), (0.31, 0.55, 0.992, 1500), (0.78, 0.34, 1.006, 900)):
        s = np.clip(t - late, 0, None)
        wave_ = 0.5 - 0.5 * np.cos(TAU * np.clip(s - 1.6, 0, None) / 3.1)                # 파상음: 3.1초마다 오르내림
        up = 1 - np.exp(-s / 0.62)
        down = np.exp(-np.clip(s - 8.7, 0, None) / 0.70)
        f = (180 + (392 - 180) * up * (1.0 - 0.27 * wave_)) * down * tune + 14
        ph = sweep(f)
        y = sum(np.sin(k * ph + 0.4 * k) * k ** -0.85 for k in range(1, 12))
        y = np.tanh(0.9 * y)
        y = D.band(y, 170, low) * (0.25 + 0.75 * up) * np.clip(s / 0.12, 0, 1) * np.clip(f / 260, 0, 1)
        y *= 1 + 0.12 * noise(rng, n, 0, 5) * 60 * 0.3
        out += g * y / 1.0
    x = with_air(rng, out, 0.75, 2.8, 1500, first=((0.24, 0.45), (0.58, 0.40), (1.02, 0.26)))
    x = half_rate(D.finish(x, 1.1))
    y = signal.resample_poly(x, 2, 1)
    return SR // 2, x * D.db(-25.0 - D.loudest(y))


def radio(seed):
    rng = np.random.default_rng(7280 + seed)
    n = int((0.95 + 0.12 * seed) * SR)
    t = np.arange(n) / SR
    T = n / SR
    hiss = noise(rng, n, 420, 3100, 2)
    hiss /= D.rms(hiss)
    x = 0.030 * hiss * np.clip(t / 0.004, 0, 1)
    tone = np.sin(TAU * (1180 if seed != 1 else 990) * t) + 0.25 * np.sin(TAU * 3 * 1180 * t)
    x += 0.115 * tone * ((t > 0.075) & (t < 0.165))
    if seed == 2:
        x += 0.115 * np.sin(TAU * 1480 * t) * ((t > 0.185) & (t < 0.275))
    x += 0.32 * hiss * np.exp(-t / 0.012)                                              # 켜지는 '칙'
    tail = np.clip(t - (T - 0.19), 0, None)
    x += 0.115 * hiss * (tail > 0) * np.exp(-((tail - 0.05) / 0.055) ** 2)                    # 꺼지는 '치직'
    crack = (rng.random(n) < 14 / SR) * rng.uniform(-1, 1, n)
    x += D.band(crack, 500, 3000, 1) * 1.6
    x = np.tanh(2.2 * D.band(x, 380, 3200, 2)) / 2.2                                     # 작은 스피커
    return SR, D.level(D.finish(x, 0.03), -25.5, 0.5)


def klaxon():
    n = int(1.25 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for a, f in ((0.0, 415.0), (0.30, 330.0), (0.60, 415.0), (0.90, 330.0)):
        on = np.clip((t - a) / 0.012, 0, 1) * np.clip((a + 0.27 - t) / 0.02, 0, 1)
        ph = TAU * f * t
        x += on * np.tanh(1.3 * sum(np.sin(k * ph) / k for k in range(1, 14)))
    x = D.band(x, 260, 2600)
    rng = np.random.default_rng(7290)
    return SR, D.level(D.finish(with_air(rng, x, 0.35, 1.0, 1500), 0.08), -26.0, 0.5)


def amb():
    rng = np.random.default_rng(7300)
    n = int(9.0 * SR)
    gust = np.exp(0.75 * D.ring_wander(rng, n, 9, 1.0))
    wind = D.ring_noise(rng, n, [(25, -26), (70, -8), (150, 0), (320, -4), (700, -13), (1500, -24), (4000, -44), (20000, -90)]) * gust
    grass = D.ring_noise(rng, n, [(400, -40), (1500, -12), (3200, 0), (5200, -3), (9000, -14), (20000, -40)]) * gust ** 2.2
    fire = D.ring_noise(rng, n, [(30, -10), (60, 0), (120, -2), (260, -8), (600, -18), (1500, -34), (20000, -90)]) * np.exp(0.5 * D.ring_wander(rng, n, 60, 1.0))
    x = wind / D.rms(wind) + 0.10 * grass / D.rms(grass) + 0.55 * fire / D.rms(fire)
    for k in range(64):                                                              # 멀리서 타는 것이 튀는 소리
        m = int(0.03 * SR)
        ring_add(x, noise(rng, m, 500, 2600, 1) * np.exp(-np.arange(m) / (0.004 * SR)), rng.uniform(0, 9.0), rng.uniform(0.3, 1.3))
    x = half_ring(x)
    return SR // 2, D.quiet_seam(x * D.db(-30.0) / D.rms(x))


def deaf():
    rng = np.random.default_rng(7310)
    n = int(6.0 * SR)
    t = np.arange(n) / SR
    fade = np.clip(t / 0.25, 0, 1) * np.exp(-np.clip(t - 1.2, 0, None) / 1.7)
    x = 0.20 * fade * (np.sin(TAU * 3270 * t) + 0.45 * np.sin(TAU * 3291 * t + 1) + 0.22 * np.sin(TAU * 5410 * t))
    at = 0.35
    while at < 5.4:                                                                  # 쿵쿵, 쿵쿵
        for d, g in ((0.0, 1.0), (0.17, 0.66)):
            m = int(0.22 * SR)
            s = np.arange(m) / SR
            D.add(x, np.sin(sweep(46 + 34 * np.exp(-s / 0.03))) * np.exp(-s / 0.055) * np.clip(s / 0.006, 0, 1), at + d, 0.85 * g * min(1.0, 0.45 + at / 3))
        at += 0.70
    breath = noise(rng, n, 260, 1100) * np.clip(np.sin(TAU * t / 1.9 - 0.9), 0, 1) ** 1.5
    x += 0.07 * breath / np.abs(breath).max() * 3 * np.clip(t / 1.0, 0, 1)
    x += 0.10 * noise(rng, n, 30, 170) / 0.06 * 0.3 * np.exp(-t / 2.2)
    x = D.finish(x, 0.9)
    return SR, D.level(x, -26.0, 0.62)


MADE = {
    'f1_gun': gun, 'f1_gun_end': lambda: gun_end(0), 'f1_gun_end__1': lambda: gun_end(1), 'f1_spin': spin, 'f1_belt': belt,
    'f1_ready': lambda: ready_(0), 'f1_ready__1': lambda: ready_(1), 'f1_hot': hot, 'f1_siren': siren, 'f1_klaxon': klaxon, 'f1_amb': amb, 'f1_deaf': deaf,
    'f1_gun2': gun2, 'f1_sit': sit, 'f1_down': down, 'f1_tarp': tarp}
for _name, _f, _n in (('buzz', buzz, 2), ('burst', burst, 4), ('clank', clank, 4), ('theirs', theirs, 4), ('drop', drop, 2), ('fall', fall, 2), ('chute', chute, 2),
                      ('launch', launch, 2), ('boom', boom, 4), ('far', far, 3), ('radio', radio, 3), ('work', work, 3)):
    for _k in range(_n):
        MADE['f1_%s%s' % (_name, '__%d' % _k if _k else '')] = (lambda f, k: lambda: f(k))(_f, _k)


def write(name, sr, x):
    if not np.isfinite(x).all() or np.abs(x).max() > 0.98:
        raise SystemExit('%s: 너무 큼 (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes((x * 32767).round().astype('<i2').tobytes())


def told(name, sr, x):
    """만든 것의 길이와 크기, 대역마다의 세기"""
    y = x if sr == SR else signal.resample_poly(x, SR // sr, 1)
    k = np.fft.rfftfreq(len(x), 1 / sr)
    p = np.abs(np.fft.rfft(x)) ** 2
    part = ' '.join('%5.1f' % (10 * np.log10(p[(k >= a) & (k < b)].sum() / p.sum() + 1e-9)) for a, b in ((20, 60), (60, 125), (125, 250), (250, 500), (500, 1000), (1000, 2000), (2000, 4000), (4000, 9000)))
    print('%-14s %5.2f초 %5d Hz  가장 큰 값 %.2f  평균 %5.1f dB  가장 크게 들리는 곳 %5.1f dB(A)  대역(20 60 125 250 500 1k 2k 4k~9k): %s' % (name, len(x) / sr, sr, np.abs(x).max(), 20 * np.log10(D.rms(x)), D.loudest(y), part))


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want):
            continue
        sr, x = f()
        write(name, sr, x)
        told(name, sr, x)
