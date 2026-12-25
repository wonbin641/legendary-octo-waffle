#!/usr/bin/env python3
"""스테이지 4 격투 순찰 로봇의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "동영상처럼 이펙트가 나게 해").
주인이 준 영상의 소리를 재서 같은 성격의 소리를 코드로 새로 만듭니다. 영상의 소리를 잘라 넣지 않습니다(주인의 영상은 이 공개
저장소에 두지 않음). 괄호 안은 영상에서 잰 자리(초)와 값입니다. 영상의 타격음은 모두 같은 뼈대입니다: 0.01초짜리 갈라지는 소리
(200 Hz~20 kHz가 고르게), 500~700 Hz에서 60 Hz로 0.04초 만에 떨어지는 쿵, 그 아래 130 Hz 밑의 울림, 높은 바람의 꼬리.
- patrol_ready  알아보고 자세를 잡는 소리 (1.0~1.5초: 1~20 kHz의 공기, 관절 모터)
- patrol_jab    주먹 (1.54초, 1.82초: 갈라지는 소리 하나, 500 → 60 Hz, 뒤에 9 → 6.5 kHz로 내려오는 쇳바람 0.16초)
- patrol_wind   발차기의 시작: 관절이 걸리는 소리 서넛(2.47~2.57초)과 점점 커지는 바람(2.60~2.80초: 80~600 Hz가 올라감)
- patrol_kick   앞차기 (2.82초: 갈라지는 소리, 130 Hz 밑의 울림 0.35초)
- patrol_stomp  찬 발을 내려 딛는 소리 (3.68~3.82초: 딱딱한 소리 넷과 울림)
- patrol_turn   옆차기로 돌아 들어가는 낮은 바람 (4.7~5.4초: 80~300 Hz)
- patrol_side   옆차기 (5.46초: 앞차기보다 낮고 길게, 울림 0.7초)
- patrol_leap   날아오르는 소리 (7.78~8.3초: 발 구름, 80~600 Hz의 바람이 올라감)
- patrol_fly    날아차기 (8.33초: 영상에서 가장 큰 소리, 울림 0.6초, 높은 꼬리 0.4초)
- patrol_land   세 점 착지 (8.89, 8.97, 9.01, 9.11초의 소리 넷과 울림, 목에서 김이 새는 소리)
영상에 없는 것(같은 재료로)
- patrol_step   달리는 발소리, patrol_die 부서지며 방전하고 모터가 꺼지는 소리, patrol_fall 몸이 바닥에 무너지는 소리
적는 법(44.1 kHz 모노 16비트, 절반 크기)과 도구는 make_drone_sounds.py의 것을 그대로 씁니다. 난수는 소리마다 정해진 시드입니다.
  python3 tools/make_patrol_sounds.py               # 모두
  python3 tools/make_patrol_sounds.py patrol_kick   # 이름(앞부분)을 주면 그것만 (DS_OUT=폴더 를 앞에 붙이면 그곳에 적음: 먼저 들어 보기)
numpy와 scipy가 필요합니다."""
import sys
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
import numpy as np
from make_drone_sounds import SR, TAU, db, rms, band, modes, add, hall, finish, level, loudest, write, chink

TOP = 0.36   # (the greatest swing stored: they strike a step and a half from you, where the game turns them up half as much again)
def T(n): return np.arange(n) / SR
def noise(rng, n, lo, hi, order=2): b = band(rng.standard_normal(n + 512), lo, hi, order)[512:]; return b / rms(b)
def line(n, pts): return np.interp(T(n), [p[0] for p in pts], [p[1] for p in pts])
def swell(n, a, top, b):
    """0 at a, 1 at top, 0 at b (s), round at its top"""
    t = T(n); return np.where(t < top, np.clip((t - a) / (top - a), 0, 1) ** 2, np.clip((b - t) / (b - top), 0, 1) ** 1.6)

def wind(rng, n, hz, width, amp, order=2):
    """air pushed aside: noise about a pitch that moves as the line hz says, width of it to either side, as loud as amp"""
    lo = np.log2(hz.min()) - 0.5; hi = np.log2(hz.max()) + 0.5; k = max(3, int((hi - lo) / 0.4) + 1); at = np.linspace(lo, hi, k); y = np.zeros(n); p = np.log2(hz)
    for c in at:   # (a row of bands, each as open as the pitch is near it)
        g = np.exp(-((p - c) / width) ** 2)
        if g.max() > 0.01: y += noise(rng, n, 2 ** (c - 0.35), min(2 ** (c + 0.35), SR * 0.49), order) * g
    return y * amp / (rms(y) + 1e-9) * 1.0

def gust(rng, n, hz, amp, a, top, b, deep=0.55, high=0.10):
    """a leg going through the air, as the film has it: a wind whose pitch goes as hz, deep air under it (below 130 Hz), all the high air faint over it"""
    e = swell(n, a, top, b); return (wind(rng, n, hz, 0.85, amp) * 1.35 + wind(rng, n, hz * 4.4, 0.8, amp * 0.42) * 1.2 + noise(rng, n, 32, 135) * amp * deep + noise(rng, n, 3000, 17000, 1) * amp * high) * e

def crack(rng, n, at, g=1.0, long=0.0050, low=700.0, thump=1.0):
    """what every blow of the film has: all pitches at once for a hundredth of a second, and a thump that falls from low to 60 Hz within 0.04 s"""
    x = np.zeros(n); m = n - int(at * SR)
    if m < 64: return x
    t = T(m); c = noise(rng, m, 260, 19000, 1) * np.exp(-t / long) * 0.50 + noise(rng, m, 1300, 5600) * np.exp(-t / (long * 1.9)) * 0.42 + noise(rng, m, 2500, 16000, 1) * np.exp(-t / (long * 0.35)) * 0.5
    ph = TAU * np.cumsum(58 + (low - 58) * np.exp(-t / 0.0105)) / SR; c += np.tanh(1.7 * np.sin(ph) * np.exp(-t / 0.030)) * 0.95 * thump
    x[int(at * SR):] = c * g; return x

def rumble(rng, n, at, g, tau, top=125.0):
    """the room's low answer: under 130 Hz, never steady; its overtones faint with it, so that a small loudspeaker has something of it"""
    m = n - int(at * SR); t = T(m); f0 = rng.uniform(41, 48); ph = TAU * np.cumsum(f0 + 46 * np.exp(-t / 0.05)) / SR
    b = np.sin(ph) * 0.95 + noise(rng, m, 34, top) * 0.55; b *= np.clip(t / 0.006, 0, 1) * np.exp(-t / tau) * (1 + 0.25 * np.sin(TAU * rng.uniform(5, 8) * t + rng.uniform(0, TAU))); b = b * 0.7 + np.tanh(2.6 * b) * 0.42
    x = np.zeros(n); x[int(at * SR):] = b * g; return x

def servo(rng, n, at, long, f0, f1, g):
    """a joint's motor and its gears: a whine from f0 to f1 Hz and back a little, the teeth over it"""
    m = min(int(long * SR), n - int(at * SR)); t = T(m); u = t / long; f = f0 + (f1 - f0) * np.sin(np.pi * np.clip(u, 0, 1) ** 0.8) ; ph = TAU * np.cumsum(f) / SR; e = np.clip(u / 0.12, 0, 1) * np.clip((1 - u) / 0.25, 0, 1)
    y = np.sin(ph) * 0.40 + np.sin(2.0 * ph + 0.6) * 0.30 + np.sin(5.02 * ph) * 0.17 + np.sin(8.0 * ph + 1.1) * 0.10 + noise(rng, m, 2200, 9000) * (0.10 + 0.10 * np.sin(ph * 0.5) ** 2)
    x = np.zeros(n); x[int(at * SR):int(at * SR) + m] = y * e * g; return x

def tick(rng, n, at, g):
    """a joint coming up against its stop"""
    m = int(0.05 * SR); f = rng.uniform(1500, 2500); y = modes(m, [f, f * 1.71, f * 2.64, f * 4.1, 420], [0.006, 0.0045, 0.003, 0.002, 0.012], [0.8, 0.6, 0.5, 0.3, 0.6], rng) + np.r_[band(rng.standard_normal(160), 1500, 17000) * np.exp(-np.arange(160) / 45.0), np.zeros(m - 160)] * 0.8
    x = np.zeros(n); add(x, y, at, g); return x

def shell(rng, m, size=1.0):
    """a piece of its white shell struck: hard, hollow, soon over"""
    f = rng.uniform(270, 380) / size; return modes(m, [f, f * 1.58, f * 2.41, f * 3.3, f * 5.2, f * 7.9], [0.030, 0.022, 0.016, 0.010, 0.006, 0.004], [0.9, 0.8, 0.6, 0.45, 0.35, 0.2], rng) + np.r_[band(rng.standard_normal(200), 900, 15000) * np.exp(-np.arange(200) / 60.0), np.zeros(m - 200)] * 0.6

# ---------------------------------------------------------------------------------------------------------- its blows
JAB = 0.060   # (s: when in each the blow itself is: the game starts them that much sooner, Robots.LEAD)
def jab(seed):
    rng = np.random.default_rng(seed); n = int(0.42 * SR); t = T(n); x = np.zeros(n)
    x += wind(rng, n, line(n, [(0, 240), (JAB, 900), (0.12, 500), (0.42, 300)]), 0.8, 0.20) * swell(n, 0.0, JAB, 0.15) * 1.6; x += servo(rng, n, 0.0, 0.10, 210, 520, 0.06)
    x += crack(rng, n, JAB, 0.80, 0.0042, 520.0, 0.85)
    x += wind(rng, n, line(n, [(0, 9500), (JAB, 9300), (0.24, 6600), (0.42, 6000)]), 0.28, 0.30, 3) * swell(n, 0.04, 0.105, 0.30) * 0.85   # the steely air behind it
    x += rumble(rng, n, JAB + 0.055, 0.40, 0.055) + servo(rng, n, 0.13, 0.15, 430, 250, 0.035)   # the arm comes back
    return level(finish(hall(rng, x, 0.26, 0.5), 0.10), -28.5, TOP)

def wind_up(seed):
    rng = np.random.default_rng(seed); T_ = 0.52; n = int(T_ * SR); x = np.zeros(n); at = 0.012
    for i in range(4): x += tick(rng, n, at, [0.55, 0.42, 0.50, 0.30][i]); at += rng.uniform(0.024, 0.040)
    x += crack(rng, n, 0.014, 0.16, 0.003, 420.0, 1.6) + servo(rng, n, 0.0, 0.30, 170, 420, 0.055)
    hz = line(n, [(0, 120), (0.12, 150), (0.33, 620), (0.40, 480), (T_, 260)]); x += gust(rng, n, hz, 0.80, 0.03, 0.345, T_)
    return level(finish(hall(rng, x, 0.24, 0.5), 0.10), -30.0, TOP)

def kick(seed, big=0.0):
    """big: 0 the front kick, 1 the side kick"""
    rng = np.random.default_rng(seed); T_ = 0.95 + 0.45 * big; n = int(T_ * SR); t = T(n); x = crack(rng, n, 0.0, 1.35, 0.0062 + 0.0015 * big, 560.0 + 160 * big, 1.0 + 0.25 * big)
    x += crack(rng, n, rng.uniform(0.040, 0.050), 0.34 + 0.12 * big, 0.0045, 380.0, 0.6)   # (it gives, and gives again)
    x += rumble(rng, n, 0.012, 0.85 + 0.30 * big, 0.17 + 0.13 * big)
    x += noise(rng, n, 1500, 17000, 1) * np.exp(-t / (0.075 + 0.03 * big)) * 0.23 + noise(rng, n, 180, 1500, 1) * np.exp(-t / (0.055 + 0.03 * big)) * 0.32   # the shaken air going out
    m = int(0.2 * SR); add(x, shell(rng, m, 1.0 + 0.5 * big), 0.001, 0.42)   # its shin
    for _ in range(int(16 + 12 * big)): add(x, band(rng.standard_normal(200), 2500, 15000) * np.exp(-np.arange(200) / 28.0), 0.02 + rng.exponential(0.11), rng.uniform(0.04, 0.16))   # its sparks
    return level(finish(hall(rng, x, 0.36, 0.8), 0.30), -27.0 + 1.0 * big, TOP)

def turn_in(seed):
    rng = np.random.default_rng(seed); T_ = 0.66; n = int(T_ * SR); x = np.zeros(n)
    x += tick(rng, n, 0.01, 0.35) + tick(rng, n, 0.05, 0.28) + servo(rng, n, 0.0, 0.42, 150, 360, 0.05) + crack(rng, n, 0.09, 0.20, 0.004, 330.0, 1.8) + rumble(rng, n, 0.09, 0.42, 0.14)   # (its foot sweeps the floor)
    hz = line(n, [(0, 95), (0.2, 130), (0.42, 420), (0.50, 330), (T_, 200)]); x += gust(rng, n, hz, 0.80, 0.0, 0.43, T_, 0.95, 0.08)
    return level(finish(hall(rng, x, 0.26, 0.6), 0.12), -29.0, TOP)

def stomp(seed):
    rng = np.random.default_rng(seed); n = int(0.72 * SR); x = np.zeros(n); at = 0.0; g = 0.95
    for i in range(4): x += crack(rng, n, at, g, 0.0040, 430.0, 1.0 if i == 0 else 0.45); add(x, shell(rng, int(0.12 * SR), 1.5), at, g * 0.30); at += [0.036, 0.040, 0.060, 0.0][i] * rng.uniform(0.9, 1.1); g *= [0.62, 1.10, 0.55, 1.0][i]
    x += rumble(rng, n, 0.006, 0.80, 0.15); x += servo(rng, n, 0.02, 0.24, 330, 180, 0.07)
    return level(finish(hall(rng, x, 0.32, 0.6), 0.16), -30.5, TOP)

# ------------------------------------------------------------------------------------------------------- the flying kick
def leap(seed):
    rng = np.random.default_rng(seed); T_ = 0.62; n = int(T_ * SR); x = np.zeros(n)
    x += crack(rng, n, 0.0, 0.62, 0.0045, 430.0, 1.3) + rumble(rng, n, 0.004, 0.55, 0.10) + servo(rng, n, 0.0, 0.26, 190, 620, 0.07); add(x, shell(rng, int(0.12 * SR), 1.3), 0.0, 0.30)
    hz = line(n, [(0, 130), (0.10, 190), (0.32, 700), (0.40, 520), (T_, 260)]); x += gust(rng, n, hz, 0.85, -0.03, 0.33, T_, 0.75, 0.13)
    return level(finish(hall(rng, x, 0.28, 0.6), 0.14), -27.5, TOP)

def fly(seed):
    rng = np.random.default_rng(seed); T_ = 1.7; n = int(T_ * SR); t = T(n); x = crack(rng, n, 0.0, 1.6, 0.0085, 760.0, 1.35)
    x += crack(rng, n, 0.034, 0.55, 0.0050, 420.0, 0.7) + rumble(rng, n, 0.010, 1.30, 0.36) + rumble(rng, n, 0.14, 0.40, 0.30, 90.0)
    x += noise(rng, n, 1300, 18000, 1) * np.exp(-t / 0.125) * 0.32 + noise(rng, n, 170, 1500, 1) * np.exp(-t / 0.085) * 0.46 + noise(rng, n, 400, 3500, 1) * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.18) * 0.10
    add(x, shell(rng, int(0.2 * SR), 1.7), 0.001, 0.5)
    for _ in range(38): add(x, band(rng.standard_normal(220), 2500, 15000) * np.exp(-np.arange(220) / 30.0), 0.02 + rng.exponential(0.16), rng.uniform(0.05, 0.20))
    return level(finish(hall(rng, x, 0.42, 1.0), 0.45), -24.6, TOP)

def land(seed):
    rng = np.random.default_rng(seed); T_ = 1.9; n = int(T_ * SR); t = T(n); x = np.zeros(n)
    for at, g, low, th in [(0.0, 0.80, 520.0, 0.8), (0.078, 0.55, 380.0, 0.6), (0.112, 0.75, 640.0, 1.0), (0.205, 1.20, 700.0, 1.3)]: x += crack(rng, n, at * rng.uniform(0.96, 1.04), g, 0.0058, low, th); add(x, shell(rng, int(0.15 * SR), rng.uniform(1.2, 1.8)), at, g * 0.34)   # its foot, the other, its fist, all its weight
    x += rumble(rng, n, 0.004, 0.55, 0.12) + rumble(rng, n, 0.21, 1.15, 0.30)
    x += noise(rng, n, 900, 11000, 1) * np.clip((t - 0.19) / 0.03, 0, 1) * np.exp(-np.clip(t - 0.22, 0, None) / 0.18) * 0.22   # the dust going out over the floor
    x += noise(rng, n, 3800, 14000, 2) * np.clip((t - 0.42) / 0.12, 0, 1) * np.exp(-np.clip(t - 0.54, 0, None) / 0.42) * 0.050 * (1 + 0.3 * np.sin(TAU * 11 * t)) + servo(rng, n, 0.30, 0.45, 260, 140, 0.05)   # the steam off its neck; it settles
    return level(finish(hall(rng, x, 0.36, 0.9), 0.45), -27.5, TOP)

# --------------------------------------------------------------------------------------------------------------- the rest
def ready(seed):
    rng = np.random.default_rng(seed); T_ = 0.62; n = int(T_ * SR); t = T(n); x = servo(rng, n, 0.0, 0.26, 260, 700, 0.40) + servo(rng, n, 0.17, 0.30, 420, 240, 0.34)
    x += noise(rng, n, 1500, 17000, 1) * swell(n, 0.02, 0.22, 0.60) * 0.10; x += tick(rng, n, 0.24, 0.55) + tick(rng, n, 0.45, 0.65)
    e = np.exp(-((t - 0.09) / 0.055) ** 2) + 0.8 * np.exp(-((t - 0.30) / 0.10) ** 2); x += (np.sin(TAU * 1180 * t) * 0.12 + np.sin(TAU * 1770 * t) * 0.07) * e   # its eyes come on: two short notes, a fifth apart
    return level(finish(hall(rng, x, 0.26, 0.6), 0.10), -28.5, TOP)

def step(seed):
    rng = np.random.default_rng(seed); n = int(0.26 * SR); x = crack(rng, n, 0.0, 0.5, 0.0030, 300.0, 1.1); add(x, shell(rng, int(0.10 * SR), rng.uniform(1.3, 1.7)), 0.0, 0.42); x += tick(rng, n, rng.uniform(0.028, 0.045), 0.20); x += rumble(rng, n, 0.002, 0.34, 0.035) + servo(rng, n, 0.02, 0.13, 300, 210, 0.05)
    return level(finish(hall(rng, x, 0.24, 0.4), 0.08), -34.0, TOP)

def die(seed):
    rng = np.random.default_rng(seed); T_ = 1.35; n = int(T_ * SR); t = T(n); x = crack(rng, n, 0.0, 1.15, 0.0070, 640.0, 1.0) + rumble(rng, n, 0.006, 0.6, 0.11); at = 0.0
    while at < 0.62:   # the current goes where it should not
        m = int(rng.uniform(0.003, 0.010) * SR); s = band(rng.standard_normal(m + 64), 1700, 15000)[64:] * np.exp(-T(m) / rng.uniform(0.0008, 0.0024)); s[0] += 1.6; add(x, s, at, rng.uniform(0.15, 0.60) * np.exp(-at / 0.45)); at += rng.uniform(0.006, 0.016) if rng.random() < 0.84 else rng.uniform(0.03, 0.09)
    x += np.tanh(3 * np.sin(TAU * 118 * t)) * 0.10 * np.exp(-((t - 0.10) / 0.12) ** 2)
    f = 620 * np.exp(-t / 0.42) + 55; ph = TAU * np.cumsum(f) / SR; e = np.clip(t / 0.03, 0, 1) * np.exp(-t / 0.48) * np.clip((T_ - t) / 0.2, 0, 1)   # its motors run down
    x += (np.sin(ph) * 0.24 + np.sin(2 * ph + 0.4) * 0.17 + np.sin(5.02 * ph) * 0.10 + np.sin(8 * ph) * 0.05) * e * 0.9
    x += noise(rng, n, 2500, 11000) * np.clip((t - 0.08) / 0.1, 0, 1) * np.exp(-np.clip(t - 0.18, 0, None) / 0.22) * 0.06
    for _ in range(7): add(x, chink(rng, rng.choice([1.0, 1.5, 2.2])), 0.10 + rng.gamma(2.0, 0.12), rng.uniform(0.05, 0.14))
    return level(finish(hall(rng, x, 0.32, 0.8), 0.25), -25.5, TOP)

def fall(seed):
    rng = np.random.default_rng(seed); n = int(0.95 * SR); x = np.zeros(n)
    x += crack(rng, n, 0.0, 0.85, 0.0060, 300.0, 1.2) + rumble(rng, n, 0.004, 0.75, 0.11); at = 0.0; g = 0.9
    for i in range(rng.integers(6, 9)):   # its trunk, a shoulder, its head, an arm, a hand
        add(x, shell(rng, int(0.16 * SR), rng.uniform(0.8, 2.0)), at, g * 0.55); add(x, chink(rng, rng.uniform(2.0, 3.4)), at, g * 0.26); x += tick(rng, n, at, g * 0.30)
        at += rng.uniform(0.035, 0.115); g *= rng.uniform(0.62, 0.88)
        if at > 0.55: break
    return level(finish(hall(rng, x, 0.34, 0.7), 0.20), -29.0, TOP)

MADE = {
    'patrol_ready': lambda: [ready(7101), ready(7102)], 'patrol_jab': lambda: [jab(7201 + i) for i in range(4)], 'patrol_wind': lambda: [wind_up(7301), wind_up(7302)], 'patrol_kick': lambda: [kick(7401), kick(7402), kick(7403)],
    'patrol_stomp': lambda: [stomp(7501), stomp(7502)], 'patrol_turn': lambda: [turn_in(7601), turn_in(7602)], 'patrol_side': lambda: [kick(7701, 1.0), kick(7702, 1.0)], 'patrol_leap': lambda: [leap(7801), leap(7802)],
    'patrol_fly': lambda: [fly(7901), fly(7902)], 'patrol_land': lambda: [land(8001), land(8002)], 'patrol_step': lambda: [step(8101 + i) for i in range(4)], 'patrol_die': lambda: [die(8201), die(8202)], 'patrol_fall': lambda: [fall(8301), fall(8302), fall(8303)],
}

def main():
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        for i, x in enumerate(f()):
            nm = name if i == 0 else '%s__%d' % (name, i); write(nm, x)
            print('%-16s %.2f s  가장 큰 값 %.2f  귀에 가장 크게 들리는 0.05초 %.1f dB' % (nm, len(x) / SR, np.abs(x).max(), loudest(x)))

if __name__ == '__main__': main()
