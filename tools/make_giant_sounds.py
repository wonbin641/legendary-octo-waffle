#!/usr/bin/env python3
"""스테이지 5-2의 보스 '전격의 거인'과 그 컷씬의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "이제 보스전이다 … 일단 컷씬하고
보스 모델링부터 만들자").
주인이 준 영상 둘의 소리를 재서 결을 맞췄습니다(소리 자체는 가져오지 않았습니다): 큰 충격은 90 Hz 아래의 울림이 1.5초쯤 가고 그
위에 넓은 잡음이 얹힌 뒤 잔해가 후두둑 떨어집니다. 발걸음은 거의 낮은 소리뿐입니다. 도시 쪽에는 깔리는 화음이 있습니다.
- giant_storm: 폭풍(7초 고리)         - giant_thunder(3): 구름 속 번개의 천둥      - giant_step(3): 발이 땅에 닿을 때
- giant_breach: 주먹이 성벽을 뚫을 때  - giant_crush(2): 집이 발밑에서 부서질 때    - giant_far(2): 벽 너머의 발걸음
- giant_rattle(2): 바닥의 블록이 튀어 오르는 소리   - giant_crack(2): 방의 벽이 갈라질 때   - giant_burst: 벽을 뚫고 나올 때
- giant_roar: 포효(3.5초)  giant_roar_s(2): 짧은 포효(2초)  giant_growl: 낮게 으르렁  giant_grunt(3): 힘주는 소리  giant_hm: 흐뭇한 콧소리
- giant_swing(2): 큰 팔이 공기를 가를 때(시작하고 0.30초에 가장 빠름)
- giant_smash: 두 주먹으로 침대를 내려칠 때   - giant_bricks: 블록 다리를 걷어찰 때   - giant_lamp: 전등을 칠 때
- giant_books: 책장을 칠 때   - giant_zap(3): 전격   - giant_land(3): 큰 장난감이 바닥에 떨어질 때
- giant_steam: 몸에서 나는 김(3초 고리)   - giant_volt: 몸을 도는 전기(2.4초 고리)   - giant_train: 장난감 기차(1.6초 고리)
- giant_set: 블록을 끼울 때   - giant_box: 오르골(혼자 노는 장면)   giant_box_end: 태엽이 풀려 멎는 오르골(어질러진 방)
- giant_score1~3: 도시, 분노, 마지막 장면의 짧은 곡. 이 게임을 위해 새로 지었습니다: 큰북은 그의 발걸음과 주먹이 닿는 순간에 치고
  (분노의 곡은 분당 112박, 그가 걷는 빠르기), 낮은 금관이 거인의 네 음(레·파·미♭·라♭)을 붑니다.
목소리는 make_zombie_sounds.py의 성대와 입 모양으로, 곡의 악기는 make_realm_music.py와 make_music.py의 것으로 만듭니다.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트, render_sounds.js와 같이 절반 크기로 적습니다.
  python3 tools/make_giant_sounds.py               # 모두 (1분쯤)
  python3 tools/make_giant_sounds.py giant_roar    # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys, wave
import numpy as np
from scipy import signal
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_drone_sounds as dr
import make_zombie_sounds as zo
import make_music as mm
import make_realm_music as rm
from make_drone_sounds import SR, TAU, band, modes, add, level, loudest, rms, db, ring_noise, ring_wander, ring_turns, quiet_seam, finish

OUT = os.environ.get('GS_OUT') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')   # (GS_OUT: somewhere else, to listen first)

# ---------------------------------------------------------------------------------------------------------------- tools
def gen(seed): return np.random.default_rng(seed)
def T(n): return np.arange(n) / SR
def secs(s): return np.zeros(int(s * SR))
def noise(rng, n, lo, hi, tau, att=0.0004, order=2):
    """a band of noise dying away, its power 1 as it begins"""
    b = band(rng.standard_normal(n + 400), lo, hi, order)[400:]; t = T(n); return b / rms(b) * np.exp(-t / tau) * np.minimum(1.0, t / att)
def churn(rng, n, hz, depth):
    """a loudness never steady: about 1, going up and down hz times a second or slower"""
    w = band(rng.standard_normal(n), 0, hz, 1); return np.clip(1 + depth * w / rms(w), 0.08, None)
def sub(n, f0, f1, tf, ta, drive=1.8, att=0.002):
    """the low blow: a tone falling from f0 to f1, its overtones with it, so that a small loudspeaker has it too"""
    t = T(n); ph = TAU * np.cumsum(f1 + (f0 - f1) * np.exp(-t / tf)) / SR; return np.tanh(drive * np.sin(ph) * np.exp(-t / (ta * 1.6))) / np.tanh(drive) * np.exp(-t / ta) * np.minimum(1.0, t / att)

STUFF = {   # what a thing is made of: its lowest tone (Hz, for a piece of size 1), the others over it, how long they last (s), how bright and how loud its knock
    'stone': ((330, 900), [1, 1.58, 2.24, 2.92, 3.7], (0.008, 0.022), (700, 6000), 0.0030, 0.9),
    'block': ((95, 230), [1, 1.46, 2.13, 2.9, 4.1], (0.030, 0.075), (200, 2200), 0.0070, 0.8),
    'tile': ((1250, 2700), [1, 1.71, 2.6, 3.9], (0.010, 0.028), (2500, 12000), 0.0018, 0.6),
    'wood': ((190, 620), [1, 1.53, 2.31, 3.4, 4.6], (0.012, 0.040), (350, 3500), 0.0035, 0.7),
    'brick': ((620, 1750), [1, 1.36, 2.28, 3.17, 4.4], (0.006, 0.016), (1800, 9000), 0.0015, 0.8),
    'glass': ((2500, 5600), [1, 1.42, 1.93, 2.71], (0.020, 0.080), (5000, 16000), 0.0010, 0.5),
}
def piece(rng, stuff, size=1.0):
    """one of them struck, or striking the ground"""
    f, r, tau, nb, nt, k = STUFF[stuff]; f0 = np.exp(rng.uniform(np.log(f[0]), np.log(f[1]))) / size ** 0.8; d = rng.uniform(*tau) * size ** 0.6; n = int(min(6.0 * d + 0.015, 0.6) * SR); r = np.array(r) * np.r_[1.0, rng.uniform(0.95, 1.06, len(r) - 1)]
    ok = f0 * r < 17000; x = modes(n, (f0 * r)[ok], (d * r ** -0.7)[ok], (rng.uniform(0.5, 1.0, len(r)) * r ** -0.55)[ok], rng)
    return x + k * 0.55 * noise(rng, n, nb[0] / size ** 0.5, nb[1] / size ** 0.25, nt * size ** 0.5) * np.minimum(1, (n - np.arange(n)) / 60)
def shower(rng, x, stuff, count, when, g, size=(0.7, 1.6), bounce=0.35):
    """many of them coming down: when() draws the moment (s) of each, g(t) how loud; some bounce"""
    for _ in range(count):
        at = when(); s = rng.uniform(*size)
        if at >= len(x) / SR - 0.02: continue
        a = g(at) * rng.uniform(0.35, 1.0) * np.clip(s, 0.5, 2.0) ** 0.5; add(x, piece(rng, stuff, s), at, a)
        if rng.random() < bounce:
            at += rng.uniform(0.05, 0.16) * s ** 0.5
            if at < len(x) / SR - 0.02: add(x, piece(rng, stuff, s), at, a * rng.uniform(0.25, 0.5))
def snap(rng, x, at, g, lo=300, hi=1500, big=1.0):
    """wood giving way: a few fibres one after another, then the rest at once, its own tone in it"""
    for j in range(rng.integers(2, 6)): add(x, noise(rng, int(0.012 * SR), 900 / big, 9000, rng.uniform(0.0008, 0.0030)), at, g * rng.uniform(0.2, 0.7)); at += rng.uniform(0.002, 0.009) * big
    m = int(0.16 * big * SR); f = rng.uniform(lo, hi) / big; add(x, modes(m, [f, f * 1.62, f * 2.45, f * 3.7], np.array([0.024, 0.016, 0.011, 0.006]) * big, [0.9, 0.7, 0.5, 0.35], rng) + noise(rng, m, 500 / big, 8000, 0.0055 * big) * 0.9, at, g)

def place(rng, x, taps, rt, lo, hi, wet, pre=0.02):
    """the place about it: what comes back first off its walls (s, how loud), then its wash of rt seconds, the high going first; wet: how loud all of that is beside the sound itself"""
    n = int(rt * 1.15 * SR); t = T(n); h = np.zeros(n)
    for at, g in taps: h[int(at * rng.uniform(0.98, 1.02) * SR)] += g * rng.choice([-1.0, 1.0])
    h = band(h, 0, hi * 1.5, 1); mid = np.sqrt(lo * hi); w = np.clip((t - pre) / 0.05, 0, 1); a = band(rng.standard_normal(n), lo, mid); b = band(rng.standard_normal(n), mid, hi)
    tail = (0.6 * a / rms(a) * np.exp(-6.9 * t / rt) + b / rms(b) * np.exp(-6.9 * t / (rt * 0.6))) * w; h += tail / np.sqrt(np.sum(tail ** 2)) * 0.9
    return x + wet * signal.fftconvolve(x, h)[:len(x)]
def street(rng, x, wet): return place(rng, x, [(0.115, 0.42), (0.205, 0.32), (0.335, 0.24), (0.47, 0.16)], 2.4, 90, 2600, wet, 0.06)      # a walled city in a storm
def nursery(rng, x, wet): return place(rng, x, [(0.012, 0.42), (0.021, 0.36), (0.034, 0.30), (0.051, 0.24), (0.073, 0.20)], 0.95, 110, 5200, wet)   # a room made for one of his size

def blow(rng, n, low=(120, 34), ring=0.5, bands=((45, 150, 0.22, 0.9), (150, 480, 0.12, 0.72), (480, 1500, 0.085, 0.72), (1500, 4500, 0.055, 0.62), (4500, 13000, 0.030, 0.45)), crack=1.0):
    """something very heavy striking: the jump of the air, the low blow, and a roar that starts bright and sinks"""
    x = np.zeros(n); k = int(0.006 * SR); x[:k] += np.linspace(1, -0.8, k) * 2.2 * crack; x += noise(rng, n, 900, 15000, 0.0065) * 1.0 * crack
    x += sub(n, low[0], low[1], 0.045, ring, 2.0) * 1.7
    for lo, hi, tau, g in bands: x += noise(rng, n, lo, hi, tau, 0.002) * g * 0.62 * churn(rng, n, 24, 0.45)
    return x
def ruin(rng, n, dur, tau=1.05, low=0.8, tilt=0.0):
    """what a great blow brings down, all of it together, as in the owner's films (measured there: from 250 Hz to 8 kHz it falls by some 8 dB a
    second, all of it alike, over a rumble that holds for a second and is gone in the next half): a rush of rubble dur seconds long. tilt: brighter (dB an octave)"""
    t = T(n); e = np.minimum(1, t / 0.03) * np.exp(-t / tau) * np.where(t < dur, 1.0, np.exp(-(t - dur) / (0.30 * tau))); x = np.zeros(n)
    for lo, hi, g, hz in [(250, 800, 0.50, 15), (800, 2500, 0.45, 22), (2500, 8000, 0.33, 30), (8000, 15000, 0.10, 34)]: b = band(rng.standard_normal(n), lo, hi); x += b / rms(b) * g * db(tilt * np.log2(lo / 800)) * churn(rng, n, hz, 0.42)
    r = band(rng.standard_normal(n), 26, 84); return x * e + low * r / rms(r) * np.minimum(1, t / 0.05) * np.where(t < dur * 0.9, 1.0, np.exp(-(t - dur * 0.9) / 0.20)) * churn(rng, n, 5, 0.25)

def arcs(rng, n, at, dur, rate, g, ring=False):
    """electricity: spark after spark at about rate a second, each a hair of noise with a tone in it; strong and weak as it likes. ring: goes round without a seam"""
    x = np.zeros(n + int(0.05 * SR)); t = at; end = at + dur; w = 1.0
    while t < end:
        m = int(rng.uniform(0.0025, 0.0085) * SR); u = np.arange(m) / SR; f = rng.choice([1500, 2300, 3400, 5200]) * rng.uniform(0.85, 1.2)
        s = band(rng.standard_normal(m + 80), 1300, 16000)[80:] * np.exp(-u / rng.uniform(0.0004, 0.0017)) + 0.8 * np.sin(TAU * f * u) * np.exp(-u / 0.0011); s[:3] += rng.choice([-1, 1]) * 1.6
        if rng.random() < 0.10: w = rng.choice([0.15, 0.5, 1.0, 1.4])
        i = int(t * SR); x[i:i + m] += s[:len(x) - i] * g * w * rng.lognormal(-0.2, 0.55); t += rng.exponential(1.0) * 0.35 / rate + 0.65 / rate if rng.random() < 0.93 else rng.uniform(0.02, 0.06)
    if ring: x[:len(x) - n] += x[n:]
    return x[:n]

# -------------------------------------------------------------------------------------------------- the city and its storm
def storm():
    rng = gen(5101); n = int(7.0 * SR); x = np.zeros(n)
    gust = 1 + ring_wander(rng, n, 5, 0.55)
    x += ring_noise(rng, n, [(25, -16), (60, -6), (140, -2), (300, 0), (600, -5), (1200, -13), (2600, -20), (6000, -30), (20000, -50)]) * gust
    for f, w, g in [(215, 0.10, 0.55), (330, 0.09, 0.62), (505, 0.07, 0.42), (760, 0.06, 0.22)]:   # (it howls about the towers: narrow bands coming and going)
        c = np.log2(f); q = [(f * 2 ** (-3 * w), -40), (f * 2 ** (-w), -6), (f, 0), (f * 2 ** w, -6), (f * 2 ** (3 * w), -40), (20000, -90)]; x += ring_noise(rng, n, [(20, -90)] + q) * g * np.clip(ring_wander(rng, n, 7, 1.0) + 0.25 * (gust - 1) / 0.55, 0, None) * 1.6
    x += ring_noise(rng, n, [(18, 0), (45, 0), (75, -8), (130, -24), (20000, -90)]) * np.clip(0.55 + ring_wander(rng, n, 4, 0.7), 0, None) * 0.9   # (and far off it never stops thundering)
    return quiet_seam(x / rms(x) * db(-24.0))

def thunder(seed):
    rng = gen(seed); x = secs(4.2); n = len(x); t = T(n); at = 0.0
    for j in range(rng.integers(9, 15)):   # it tears across the sky: claps close on each other
        fc = rng.uniform(1100, 2600) * 0.93 ** j; add(x, noise(rng, int(0.35 * SR), 90, fc, rng.uniform(0.02, 0.06), 0.003), at, rng.uniform(0.35, 1.0)); at += rng.uniform(0.012, 0.075)
    for j in range(26):   # and rolls away behind the clouds
        w = 0.25 + rng.gamma(1.7, 0.62); add(x, noise(rng, int(1.0 * SR), 32, max(420 * np.exp(-w / 1.8), 95), rng.uniform(0.10, 0.28), 0.03), w, 0.62 * np.exp(-w / 1.7) * rng.uniform(0.35, 1.2))
    x += noise(rng, n, 24, 75, 1.15, 0.05) * 0.8 * churn(rng, n, 5, 0.5)
    return level(finish(street(rng, x, 0.55), 0.8), -23.0)

def step(seed):
    rng = gen(seed); x = secs(1.5); n = len(x)
    x += sub(n, rng.uniform(78, 92), rng.uniform(29, 34), 0.036, 0.19, 2.2, 0.005) * 1.9 + noise(rng, n, 30, 95, 0.20, 0.006) * 0.55
    x += noise(rng, n, 95, 260, 0.075, 0.004) * 0.46 + noise(rng, n, 260, 900, 0.050, 0.003) * 0.34 + noise(rng, n, 900, 3800, 0.026, 0.002) * 0.20
    x += ruin(rng, n, 0.22, 0.30, 0.0) * 0.17   # (the ground gives under it, and a few stones roll)
    shower(rng, x, 'stone', 40, lambda: 0.01 + rng.exponential(0.085), lambda t: 0.24 * np.exp(-t / 0.22), (0.4, 1.1), 0.1); shower(rng, x, 'stone', 12, lambda: 0.22 + rng.gamma(2.0, 0.16), lambda t: 0.12 * np.exp(-t / 0.8), (0.4, 1.3))
    return level(finish(street(rng, x, 0.26), 0.4), -21.0)

def breach():
    rng = gen(5301); x = secs(3.9); n = len(x); x += blow(rng, n, (128, 33), 0.55) + ruin(rng, n, 1.15, 1.05) * 1.05
    x += arcs(rng, n, 0.0, 0.30, 190, 0.9)
    for _ in range(26): add(x, piece(rng, 'block', rng.uniform(1.0, 2.4)), rng.uniform(0.004, 0.34) ** 1.2, rng.uniform(0.35, 0.9))   # the courses of the wall part
    shower(rng, x, 'stone', 170, lambda: 0.22 + rng.gamma(2.1, 0.40), lambda t: 0.62 * np.exp(-t / 1.3), (0.6, 2.2))
    for _ in range(12):   # whole blocks of it land
        w = 0.55 + rng.gamma(2.2, 0.38)
        if w < 3.4: add(x, sub(int(0.5 * SR), rng.uniform(80, 115), rng.uniform(36, 46), 0.02, 0.10) * 1.1 + noise(rng, int(0.5 * SR), 90, 900, 0.035) * 0.5, w, rng.uniform(0.25, 0.7) * np.exp(-w / 2.4)); add(x, piece(rng, 'block', rng.uniform(1.3, 2.6)), w, 0.4)
    return level(finish(street(rng, x, 0.30), 0.7), -16.4)

def crush(seed):
    rng = gen(seed); x = secs(2.4); n = len(x); x += blow(rng, n, (98, 34), 0.40, ((45, 150, 0.26, 0.9), (150, 480, 0.16, 0.7), (480, 1500, 0.09, 0.5), (1500, 4500, 0.05, 0.35)), 0.3) * 0.95 + ruin(rng, n, 0.62, 0.62, 0.55) * 0.85
    for _ in range(26): snap(rng, x, rng.uniform(0.0, 0.42) ** 1.1, rng.uniform(0.25, 0.75), 160, 900, rng.uniform(0.9, 1.9))   # its timbers
    shower(rng, x, 'tile', 95, lambda: 0.05 + rng.gamma(2.2, 0.17), lambda t: 0.42 * np.exp(-t / 0.9), (0.7, 1.7))              # its roof
    shower(rng, x, 'wood', 34, lambda: 0.15 + rng.gamma(2.2, 0.22), lambda t: 0.30 * np.exp(-t / 0.8), (0.8, 2.4))
    return level(finish(street(rng, x, 0.28), 0.5), -18.0)

# ------------------------------------------------------------------------------------------------ the toy room, and through its wall
def far(seed):
    rng = gen(seed); x = secs(1.4); n = len(x); x += sub(n, rng.uniform(62, 70), rng.uniform(26, 30), 0.045, 0.30, 2.6, 0.006) * 1.6 + noise(rng, n, 40, 170, 0.14, 0.008) * 0.55
    x = band(x, 0, 260, 2)
    for _ in range(16): add(x, piece(rng, rng.choice(['wood', 'glass']), rng.uniform(1.0, 2.0)), 0.03 + rng.exponential(0.12), 0.035 * rng.uniform(0.3, 1.0))   # the window and the shelves answer
    x = nursery(rng, x, 0.35); return finish(x / np.abs(x).max() * 0.62, 0.35)

def rattle(seed):
    rng = gen(seed); x = secs(1.0)
    for w, k, s in [(0.02, 14, 0.02), (0.17, 40, 0.035), (0.30, 26, 0.04), (0.42, 12, 0.05)]: shower(rng, x, 'brick', k, lambda: w + abs(rng.normal(0.0, s)), lambda t: 0.30 * (1.0 if w > 0.1 else 0.4), (0.8, 1.7), 0.25)
    return level(finish(nursery(rng, x, 0.30), 0.2), -27.0)

def crack(seed):
    rng = gen(seed); x = secs(1.25); n = len(x); x += band(sub(n, 74, 33, 0.03, 0.22, 2.2, 0.004) * 1.5 + noise(rng, n, 50, 400, 0.07, 0.003) * 0.6, 0, 600, 1); at = 0.012
    for j in range(rng.integers(26, 36)):   # the plaster parts, a hand's breadth at a time
        g = rng.uniform(0.25, 0.9) * np.exp(-at / 0.45); m = int(0.03 * SR); add(x, noise(rng, m, 700, 9000, rng.uniform(0.0009, 0.0032)), at, g); add(x, piece(rng, 'stone', rng.uniform(0.5, 1.2)), at, g * 0.55); at += rng.exponential(0.016) + 0.003 if rng.random() < 0.86 else rng.uniform(0.05, 0.14)
    shower(rng, x, 'stone', 26, lambda: 0.22 + rng.gamma(2.0, 0.16), lambda t: 0.10 * np.exp(-t / 0.6), (0.3, 0.7))
    return level(finish(nursery(rng, x, 0.38), 0.3), -20.5)

def burst():
    rng = gen(5401); x = secs(3.3); n = len(x); x += blow(rng, n, (122, 35), 0.45, crack=0.9) + ruin(rng, n, 0.95, 0.85, 0.75) * 0.95
    for _ in range(30): snap(rng, x, rng.uniform(0.0, 0.30), rng.uniform(0.25, 0.8), 180, 1100, rng.uniform(0.8, 1.7))   # laths and studs
    for _ in range(14): add(x, piece(rng, 'block', rng.uniform(0.8, 1.7)), rng.uniform(0.01, 0.26), rng.uniform(0.3, 0.7))
    shower(rng, x, 'stone', 150, lambda: 0.18 + rng.gamma(2.2, 0.30), lambda t: 0.52 * np.exp(-t / 1.1), (0.5, 1.8)); shower(rng, x, 'wood', 40, lambda: 0.2 + rng.gamma(2.2, 0.30), lambda t: 0.26 * np.exp(-t / 1.0), (0.8, 2.2))
    return level(finish(nursery(rng, x, 0.30), 0.6), -16.9)

def smash():
    rng = gen(5402); x = secs(3.7); n = len(x); x += blow(rng, n, (118, 34), 0.55) * 1.05 + ruin(rng, n, 0.95, 0.90, 0.85, 0.5) * 0.85; x += arcs(rng, n, 0.0, 0.42, 200, 0.75)
    for _ in range(38): snap(rng, x, rng.uniform(0.0, 0.34) ** 1.15, rng.uniform(0.3, 0.95), 120, 800, rng.uniform(1.0, 2.3))   # the bunk's boards
    m = int(0.62 * SR); u = T(m) / 0.62; rate = 78 - 44 * u; ph = np.cumsum(rate) / SR; stick = (np.diff(np.floor(ph), prepend=0) > 0).astype(float) * rng.uniform(0.4, 1.0, m); g = np.zeros(m)   # what is left of it bends, groaning, and gives
    for f, d in [(230, 0.012), (385, 0.010), (640, 0.007), (1080, 0.004)]: k = T(int(0.05 * SR)); g += signal.fftconvolve(stick, np.sin(TAU * f * k) * np.exp(-k / d))[:m]
    add(x, g / np.abs(g).max() * np.minimum(1, u * 6) * np.minimum(1, (1 - u) * 5), 0.10, 0.85); add(x, sub(int(0.7 * SR), 92, 40, 0.03, 0.16) + 0.6 * noise(rng, int(0.7 * SR), 90, 1200, 0.05), 0.66, 0.9)
    shower(rng, x, 'brick', 150, lambda: 0.35 + rng.gamma(2.3, 0.34), lambda t: 0.62 * np.exp(-t / 1.4), (0.8, 1.8)); shower(rng, x, 'wood', 44, lambda: 0.4 + rng.gamma(2.3, 0.32), lambda t: 0.36 * np.exp(-t / 1.3), (1.2, 3.0))
    return level(finish(nursery(rng, x, 0.30), 0.7), -16.0)

def bricks():
    rng = gen(5403); x = secs(2.2); n = len(x); x += blow(rng, n, (96, 40), 0.22, ((60, 200, 0.12, 0.8), (200, 700, 0.07, 0.6), (700, 3000, 0.03, 0.5)), 0.35) * 0.8
    x += ruin(rng, n, 0.30, 0.35, 0.3, 0.8) * 0.5
    shower(rng, x, 'brick', 130, lambda: rng.gamma(1.3, 0.055), lambda t: 0.62 * np.exp(-t / 0.3), (0.9, 2.3), 0.1); shower(rng, x, 'brick', 130, lambda: 0.42 + rng.gamma(2.2, 0.24), lambda t: 0.40 * np.exp(-t / 1.1), (0.8, 1.9), 0.6)
    shower(rng, x, 'wood', 22, lambda: 0.02 + rng.gamma(1.8, 0.25), lambda t: 0.36 * np.exp(-t / 0.9), (1.4, 2.6))
    return level(finish(nursery(rng, x, 0.28), 0.4), -18.0)

def lamp():
    rng = gen(5404); x = secs(2.0); n = len(x); f = 318.0; r = np.array([1, 1.52, 2.09, 2.74, 3.51, 4.63, 5.9, 7.7]); x += modes(n, f * r, 0.42 * r ** -0.55, 0.9 * r ** -0.45, rng) * 0.62 + noise(rng, n, 900, 11000, 0.004) * 0.9 + sub(n, 130, 60, 0.02, 0.09) * 0.7   # its iron
    m = int(0.9 * SR); k = T(m); tw = np.zeros(m)   # its springs twang: the high going ahead of the low
    for j in range(1, 26): fj = 88.0 * j ** 1.32; tw += np.sin(TAU * fj * k + rng.uniform(0, 6.28)) * np.exp(-k / (0.34 * j ** -0.45)) * np.clip((k - 0.0011 * (26 - j)) / 0.004, 0, 1) / j ** 0.55
    add(x, tw / np.abs(tw).max(), 0.015, 0.46); shower(rng, x, 'glass', 30, lambda: 0.03 + rng.gamma(1.4, 0.10), lambda t: 0.34 * np.exp(-t / 0.4), (0.7, 1.5)); x += arcs(rng, n, 0.02, 0.10, 160, 0.4)
    return level(finish(nursery(rng, x, 0.34), 0.5), -20.0)

def books():
    rng = gen(5405); x = secs(2.9); n = len(x); x += blow(rng, n, (108, 38), 0.30, ((50, 170, 0.20, 0.95), (170, 560, 0.12, 0.8), (560, 1800, 0.06, 0.6), (1800, 6000, 0.03, 0.4)), 0.6) + ruin(rng, n, 0.70, 0.70, 0.6, -0.4) * 0.75 + arcs(rng, n, 0.0, 0.24, 180, 0.55)
    for _ in range(17): snap(rng, x, rng.uniform(0.0, 0.22), rng.uniform(0.3, 0.85), 150, 850, rng.uniform(1.0, 2.0))   # the shelves
    for _ in range(62):   # the books come down: a dull slap each, cover on board
        w = 0.24 + rng.gamma(2.2, 0.26)
        if w > 2.6: continue
        m = int(0.16 * SR); s = rng.uniform(0.7, 1.5); add(x, noise(rng, m, 110 / s, 850 / s, rng.uniform(0.014, 0.032) * s, 0.001) * 0.9 + noise(rng, m, 900, 5200, 0.0035) * 0.55 + modes(m, [rng.uniform(150, 260) / s], [0.022], [0.7], rng), w, 0.52 * np.exp(-w / 1.5) * rng.uniform(0.35, 1.0))
    for _ in range(26):   # and their pages after them, turning over in the air
        w = rng.uniform(0.12, 1.9); d = rng.uniform(0.25, 0.75); m = int(d * SR); u = T(m); rate = rng.uniform(13, 25); fl = np.clip(np.sin(TAU * np.cumsum(rate * (1 - 0.35 * u / d)) / SR + rng.uniform(0, 6.28)), 0, None) ** 2.2
        add(x, band(rng.standard_normal(m), 1500, 8500) * fl * np.sin(np.pi * u / d) ** 0.8, w, rng.uniform(0.05, 0.17))
    return level(finish(nursery(rng, x, 0.28), 0.6), -17.2)

def land(seed, stuff='wood', f=150.0):
    rng = gen(seed); x = secs(1.1); at = 0.0; g = 1.0; gap = rng.uniform(0.13, 0.22); f *= rng.uniform(0.85, 1.2)
    for _ in range(rng.integers(3, 5)):   # hollow and heavy; it bounces, less each time
        m = int(0.4 * SR); add(x, modes(m, [f, f * 1.61, f * 2.42, f * 3.6, f * 5.2], [0.060, 0.042, 0.028, 0.017, 0.010], [1.0, 0.75, 0.5, 0.32, 0.2], rng) + sub(m, 96, 44, 0.02, 0.10) * 1.1 + noise(rng, m, 300, 4200, 0.006) * 0.8, at, g); add(x, piece(rng, stuff, rng.uniform(1.0, 1.9)), at, g * 0.7)
        at += gap; gap *= rng.uniform(0.5, 0.68); g *= rng.uniform(0.38, 0.55)
    return level(finish(nursery(rng, x, 0.36), 0.25), -22.0)

def set_down():
    rng = gen(5406); x = secs(0.42); n = len(x); add(x, piece(rng, 'brick', 1.5), 0.0, 0.7); m = int(0.2 * SR)   # its studs find the holes, then it goes home
    add(x, modes(m, [208, 392, 655, 1130, 1890], [0.034, 0.024, 0.016, 0.010, 0.006], [0.9, 0.8, 0.6, 0.5, 0.4], rng) + noise(rng, m, 1200, 9000, 0.0016) * 1.1, 0.052, 1.0)
    return level(finish(nursery(rng, x, 0.22), 0.08), -24.5)

def train():
    rng = gen(5407); n = int(1.6 * SR); x = np.zeros(2 * n)
    for k in range(4):   # over a joint of the wooden track, one pair of wheels and then the other
        for j, g in ((0.0, 1.0), (0.105, 0.72)): add(x, piece(rng, 'wood', 0.75), k * 0.4 + j + rng.uniform(0.0, 0.008), g * 0.55); add(x, modes(int(0.06 * SR), [410, 930, 1720], [0.010, 0.007, 0.004], [0.8, 0.6, 0.4], rng), k * 0.4 + j, g * 0.4)
    x = x[:n] + x[n:]; whirr = ring_noise(rng, n, [(60, -40), (380, -8), (620, 0), (940, -3), (1500, -14), (4000, -26), (20000, -60)]) * (1 + 0.5 * np.sin(TAU * 17.5 * T(n))) * 0.10   # (17.5 x 1.6 s: 28 turns, no seam)
    x += whirr; return quiet_seam(x / np.abs(x).max() * 0.35)

# ---------------------------------------------------------------------------------------------------------------- his voice
def shelf(x, hz, g): return x + (g - 1) * signal.sosfilt(signal.butter(1, hz, 'highpass', fs=SR, output='sos'), x)   # (all above hz g times as loud)
def throat(seed, dur, f0, path, tract, growl, hz, attack, release, breath=0.35, rasp=0.5, swell=None, low=7500, tear=0.0):
    """a voice far bigger than a man's: the folds of a giant's throat, slack and uneven, the false folds rattling over them; the same
    voice a hair late and off beside it for its size; the breath tearing through"""
    rng = gen(seed); n = int(dur * SR); t = T(n); y = np.zeros(n); u = t / dur
    beat = np.cumsum(hz * (1 + 0.12 * np.interp(t, np.linspace(0, dur, 24), rng.uniform(-1, 1, 24)))) / SR   # (the rattle, never quite even)
    am = 1.0 - growl * (0.5 + 0.5 * np.sin(TAU * beat)) ** 1.4
    for k, (det, late, g, tr) in enumerate([(1.0, 0.0, 1.0, tract), (1.009, 0.013, 0.42, tract * 0.93), (0.501, 0.004, 0.40, tract * 0.86)]):
        src = zo.glottis(rng, dur, lambda q, d=det: f0(q) * d, jitter=0.010, shimmer=0.11, double=lambda q: 0.42, breath=breath) * am
        F, B = zo.vowel_track(path, n, tr); v = zo.resonate(src, F, B * 1.25); v = shelf(shelf(v / rms(v), 520, 2.4), 1150, 4.6); i = int(late * SR); y[i:] += g * v[:n - i] / rms(v)   # (a shout, not a murmur: folds that slam shut)
    if tear > 0.0:   # (and over it, an octave up and through a smaller throat, what tears in it)
        src = zo.glottis(rng, dur, lambda q: f0(q) * 2.02, jitter=0.016, shimmer=0.22, double=lambda q: 0.55, breath=0.6) * (0.35 + 0.65 * am); F, B = zo.vowel_track(path, n, 0.88); v = band(zo.resonate(src, F, B * 1.4), 850, 6500); y += tear * v / rms(v)
    F, B = zo.vowel_track(path, n, tract); air = zo.resonate(rng.standard_normal(n) * am ** 2, F, B * 2.2); hiss = band(rng.standard_normal(n), 1300, 7000) * am ** 1.5
    air = shelf(air / rms(air), 700, 2.4); y += rasp * (0.42 * air / rms(air) + 0.30 * hiss / rms(hiss))
    y = np.tanh(1.7 * y / rms(y)); y = band(y, 38, low, 2); e = zo.envelope(n, attack, release, swell); return y / rms(y) * e

def roar():
    f0 = lambda u: np.interp(u, [0, 0.10, 0.30, 0.62, 0.85, 1.0], [58, 92, 112, 104, 84, 56]); path = [(0, 'u'), (0.07, 'o'), (0.16, 'a'), (0.72, 'a'), (0.90, 'o'), (1.0, 'u')]; rng = gen(5511)
    x = throat(5501, 2.75, f0, path, 0.63, 0.62, 27.0, 0.16, 0.75, 0.40, 0.62, lambda u: np.interp(u, [0, 0.12, 0.30, 0.65, 1.0], [0.5, 0.85, 1.0, 0.92, 0.6]), tear=0.62); y = np.concatenate([x, secs(0.75)]); t = T(len(y))
    y += 0.55 * np.tanh(2.2 * np.sin(TAU * np.cumsum(np.interp(t, [0, 0.4, 1.7, 2.7, 3.5], [36, 50, 47, 34, 30])) / SR)) * np.interp(t, [0, 0.2, 1.9, 2.7, 3.5], [0, 1, 0.9, 0.0, 0.0])   # (what is felt more than heard)
    return level(finish(nursery(rng, y, 0.50), 0.5), -16.6)

def roar_s(seed, up=1.0):
    f0 = lambda u: np.interp(u, [0, 0.14, 0.40, 0.75, 1.0], [66, 104, 118, 96, 60]) * up; path = [(0, 'o'), (0.12, 'a'), (0.70, 'a'), (1.0, 'o')]; rng = gen(seed + 10)
    x = throat(seed, 1.35, f0, path, 0.65, 0.60, 29.0, 0.08, 0.42, 0.40, 0.62, tear=0.62); y = np.concatenate([x, secs(0.6)]); return level(finish(nursery(rng, y, 0.46), 0.4), -17.6)

def hm():
    """to himself, his mouth shut: pleased with it"""
    f0 = lambda u: np.interp(u, [0, 0.12, 0.44, 0.58, 1.0], [70, 86, 83, 70, 61]); rng = gen(5515)
    x = throat(5505, 1.25, f0, [(0, 'u'), (1.0, 'u')], 0.70, 0.10, 19.0, 0.10, 0.55, 0.30, 0.10, lambda u: np.interp(u, [0, 0.2, 0.5, 0.62, 1.0], [0.7, 1.0, 0.55, 0.9, 0.5]), 620); y = np.concatenate([x, secs(0.45)]); return level(finish(nursery(rng, y, 0.34), 0.3), -26.0)

def growl():
    f0 = lambda u: np.interp(u, [0, 0.3, 0.7, 1.0], [44, 54, 50, 38]); path = [(0, 'u'), (0.4, 'o'), (0.8, 'o'), (1.0, 'u')]; rng = gen(5513)
    x = throat(5503, 1.8, f0, path, 0.60, 0.72, 21.0, 0.35, 0.6, 0.25, 0.40, None, 2600); y = np.concatenate([x, secs(0.5)]); return level(finish(nursery(rng, y, 0.40), 0.4), -25.0)

def grunt(seed):
    rng = gen(seed); top = rng.uniform(96, 122); d = rng.uniform(0.42, 0.56); f0 = lambda u: np.interp(u, [0, 0.18, 0.6, 1.0], [top * 0.8, top, top * 0.82, top * 0.55]); path = [(0, 'e'), (0.25, 'a'), (1.0, 'o')] if seed % 2 else [(0, 'u'), (0.3, 'o'), (1.0, 'e')]
    x = throat(seed + 40, d, f0, path, 0.66, 0.5, rng.uniform(26, 33), 0.025, d * 0.55, 0.45, 0.55); y = np.concatenate([x, secs(0.35)]); return level(finish(nursery(rng, y, 0.36), 0.2), -20.5)

def swing(seed):
    """a great arm through the air: 0.30 s after it begins it goes at its fastest"""
    rng = gen(seed); n = int(0.85 * SR); t = T(n); e = np.exp(-((t - 0.30) / np.where(t < 0.30, 0.115, 0.075)) ** 2); x = np.zeros(n)
    for lo, hi, p, g in [(55, 160, 0.8, 0.9), (160, 420, 1.2, 1.0), (420, 1100, 1.9, 0.62), (1100, 3400, 3.0, 0.26)]: b = band(rng.standard_normal(n), lo, hi); x += g * b / rms(b) * e ** p * churn(rng, n, 18, 0.25)
    return level(finish(nursery(rng, x, 0.24), 0.2), -23.0)

# ------------------------------------------------------------------------------------------------------- his lightning, his heat
def zap(seed):
    rng = gen(seed); x = secs(1.15); n = len(x); t = T(n); x += noise(rng, n, 700, 17000, 0.0035) * 1.9 + sub(n, 150, 46, 0.018, 0.13) * 1.0; d = rng.uniform(0.34, 0.55)
    x += arcs(rng, n, 0.0, d, rng.uniform(150, 230), 0.95) * np.exp(-t / (d * 0.9)); buzz = np.tanh(3.5 * np.sin(TAU * 60 * t + 0.6 * np.sin(TAU * 120 * t))) * band(rng.standard_normal(n), 0, 40, 1); x += band(buzz / rms(buzz), 100, 3000) * 0.30 * np.exp(-t / (d * 0.7))
    shower_at = lambda: d * 0.6 + rng.gamma(1.6, 0.10)
    for _ in range(16): add(x, noise(rng, int(0.006 * SR), 3000, 16000, 0.0006), shower_at(), rng.uniform(0.10, 0.4))   # (the last sparks)
    x += noise(rng, n, 60, 420, 0.22, 0.01) * 0.36 * churn(rng, n, 20, 0.5)
    return level(finish(nursery(rng, x, 0.42), 0.3), -18.8)

def steam():
    rng = gen(5601); n = int(3.0 * SR); x = ring_noise(rng, n, [(60, -34), (300, -20), (900, -8), (2200, 0), (4200, -1), (7000, -6), (10000, -14), (20000, -34)]) * np.clip(1 + ring_wander(rng, n, 9, 0.45), 0.15, None)
    x += ring_noise(rng, n, [(30, -6), (60, 0), (110, -6), (220, -24), (20000, -80)]) * np.clip(1 + ring_wander(rng, n, 3, 0.5), 0.1, None) * 0.55   # (his breath, low)
    return quiet_seam(x / rms(x) * db(-27.0))

def volt():
    rng = gen(5602); n = int(2.4 * SR); t = T(n); x = np.zeros(n)
    for h, g in [(1, 1.0), (2, 0.9), (3, 0.6), (4, 0.55), (5, 0.35), (6, 0.4), (8, 0.25), (10, 0.18), (14, 0.10)]: x += g * np.sin(TAU * 60 * h * t + rng.uniform(0, 6.28)) * (1 + ring_wander(rng, n, 12, 0.5))   # (60 x 2.4 s: whole turns)
    x = np.tanh(0.8 * x / rms(x)) * 0.55; k = np.clip(ring_wander(rng, n, 14, 1.0) + 0.15, 0, None); sp = arcs(rng, n, 0.0, 2.4, 130, 0.8, True) * k ** 1.3
    x = x + sp * 1.6; x = x * db(-25.0) / rms(x); return quiet_seam(0.42 * np.tanh(x / 0.42))   # (its sparks no taller than the rest can bear)

# --------------------------------------------------------------------------------------------------------------- the score
NOTE = lambda s: mm.hz(mm.midi(s))
class Sheet:
    """a piece being written: notes put down at their seconds, each in the place they are played in"""
    def __init__(self, dur, seed): self.n = int((dur + 2.0) * mm.SR); self.dry = np.zeros(self.n); self.dur = dur; mm.RNG = np.random.default_rng(seed); rm.RNG = np.random.default_rng(seed + 1); self.rng = np.random.default_rng(seed + 2)
    def put(self, at, y, g=1.0): i = max(0, int(at * mm.SR)); m = min(len(y), self.n - i); self.dry[i:i + m] += g * y[:m]
    def brass(self, at, dur, names, vel, g=1.0):
        for s in names.split(): self.put(at, rm.v_brass(NOTE(s), dur, vel, 4), g)
    def choir(self, at, dur, low, high, vel, g=1.0):
        for s in low.split(): self.put(at, rm.v_choir(NOTE(s), dur, vel, True, 5), g)
        for s in high.split(): self.put(at, rm.v_choir(NOTE(s), dur, vel, False, 5), g)
    def bass(self, at, dur, s, vel, g=1.0, att=0.09, bite=0.0): self.put(at, rm.v_bass(NOTE(s), dur, vel, att, 0.14 if dur > 0.3 else 0.05, bite, 0.8), g)
    def shiver(self, at, dur, names, v0, v1, g=1.0):
        """strings trembling under the bow, from v0 to v1"""
        for s in names.split():
            for det in (0.997, 1.004): y = rm.v_bass(NOTE(s) * det, dur, 1.0, 0.25, 0.3, 0.0, 0.62); t = np.arange(len(y)) / mm.SR; r = self.rng.uniform(11.2, 13.0); self.put(at, y * np.interp(t, [0, dur], [v0, v1]) * (0.55 + 0.45 * np.abs(np.sin(np.pi * r * t + self.rng.uniform(0, 3)))), 0.5 * g)
    def drum(self, at, vel, deep=False): self.put(at, rm.v_bigdrum(vel, 46.0 if deep else 58.0, tau=0.5 if deep else 0.34), 1.0)
    def tom(self, at, vel): self.put(at, rm.v_tom(vel), 1.0)
    def done(self, want, rt=2.0, wet=0.34, fade=0.6, sr=22050):
        """as it goes into the file: its room round it, its loudest at want, its end faded"""
        ir = mm.room_ir(rt, 2400.0); y = self.dry + wet * signal.fftconvolve(self.dry, ir)[:self.n]; y = y[:int(self.dur * mm.SR)]; y = signal.resample_poly(y, SR, mm.SR) if sr == SR else signal.resample_poly(y, 441, 640)
        k = int(fade * sr); y[-k:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, k)); return y / np.abs(y).max() * want

def score1():
    """the city: 9.7 s. He stands there; the wall goes at 2.90; he comes on, a step at 4.97, 6.02, 7.02 and 7.82"""
    s = Sheet(9.7, 6101); s.bass(0.0, 2.9, 'D2', 0.7, 0.9, 0.9); s.bass(0.0, 2.9, 'A2', 0.5, 0.6, 1.2); s.shiver(0.2, 2.7, 'D3 Eb3', 0.10, 0.75, 0.9); s.choir(0.8, 2.0, 'D3 A3', '', 0.40, 0.8)
    s.brass(1.55, 1.30, 'D2 A2 Eb3', 0.75, 0.55)
    for k in range(9): s.tom(2.90 - 0.085 * (9 - k), 0.10 + 0.05 * k)
    s.drum(2.90, 1.0, True); s.brass(2.90, 1.5, 'D2 A2 D3 F3 A3', 1.0, 0.85); s.choir(2.90, 1.9, 'D3 A3', 'F4 A4', 0.95, 0.75); s.bass(2.9, 2.0, 'D2', 1.0, 0.9, 0.03)
    s.shiver(3.6, 4.4, 'D3 A3', 0.25, 0.60, 0.7)
    for at, n, d in [(4.97, 'D2 D3', 0.95), (6.02, 'F2 F3', 0.92), (7.02, 'Eb2 Eb3', 0.74), (7.82, 'Ab2 Ab3', 1.5)]: s.drum(at, 0.9, True); s.brass(at, d, n, 0.92, 0.95); s.bass(at, d, n.split()[0], 0.9, 0.8, 0.03)   # his four notes
    s.choir(7.82, 1.5, 'D3 Ab3', 'D4 F4', 0.85, 0.7); s.brass(7.82, 1.4, 'D3 B3', 0.7, 0.5); return s.done(0.62, 2.4, 0.42, 1.0)

BEAT = 0.535   # (how he walks: a step every 0.535 s, his feet, his kick and his fists on the beats)
def score2():
    """his rage: 14.64 s from the wall's bursting (the clip's 0.36). His feet at 0.63, 1.23, 1.83 and 2.32, both fists at 3.98; he walks from 6.87 on the beat; the kick 9.03, the lamp 10.98, the books 12.28"""
    s = Sheet(14.64, 6201); c = lambda clip: clip - 0.36; s.drum(0.0, 1.0, True); s.brass(0.0, 0.7, 'D2 Eb3 A3', 0.9, 0.7); s.bass(0.0, 2.0, 'D2', 0.8, 0.8, 0.02); s.shiver(0.2, 3.3, 'D3 Eb3', 0.22, 0.95, 0.9)
    for at, v in [(0.63, 0.6), (1.23, 0.75), (1.83, 0.8), (2.32, 0.7)]: s.drum(c(at), v, True)
    s.brass(c(2.32), 1.5, 'D2 A2', 0.7, 0.7); s.brass(c(3.05), 0.8, 'Eb3 A3', 0.85, 0.6)
    for k in range(8): s.tom(c(3.98) - 0.0669 * (8 - k), 0.15 + 0.06 * k)
    s.drum(c(3.98), 1.0, True); s.drum(c(3.98) + 0.01, 0.8); s.brass(c(3.98), 1.35, 'D2 A2 D3 F3 Ab3', 1.0, 0.9); s.choir(c(3.98), 1.6, 'D3 A3', 'D4 F4', 0.95, 0.6)
    grid = lambda k: c(6.87 + k * BEAT); sixteenth = BEAT / 4
    pat = ['D2', 'D2', 'D3', 'D2', 'D2', 'Eb3', 'D2', 'D2', 'F3', 'D2', 'D2', 'Eb3', 'D2', 'D2', 'Ab2', 'A2']   # (the low strings run under him, the accents three and three and two)
    for i in range(-14, 21):   # from two beats after the blow until his fist is in the books
        at = grid(i / 4.0); v = np.interp(i, [-14, -2, 0], [0.25, 0.6, 0.8])
        if at < c(12.2): s.bass(at, sixteenth * 0.62, pat[(i + 16) % 16], v * (1.0 if i % 8 in (0, 3, 6) else 0.68), 1.15, 0.008, 0.45)
    for i in range(17, 41):
        at = grid(i / 4.0)
        if c(9.45) < at < c(12.2) and i > 20: s.bass(at, sixteenth * 0.62, pat[i % 16], 0.85 * (1.0 if i % 8 in (0, 3, 6) else 0.68), 1.15, 0.008, 0.45)
    for k in range(10):   # the drums: on his feet, and an answer between
        at = grid(k)
        if at < c(12.0) and k not in (4, 8): s.drum(at, 0.85, True); s.tom(at + BEAT * 0.75, 0.5); s.tom(at + BEAT * 0.375, 0.34)
    for i, (n, d) in enumerate([('D2 D3', 1.0), ('F2 F3', 1.0), ('Eb2 Eb3', 1.0), ('D2 D3', 1.0)]): s.brass(grid(i), BEAT * d * 0.92, n, 0.88, 0.85)
    s.drum(c(9.03), 1.0, True); s.brass(c(9.03), 0.75, 'Ab2 D3 Ab3', 1.0, 0.95); s.choir(c(9.03), 1.3, 'D3 Ab3', 'D4 F4', 0.8, 0.5)
    s.brass(grid(6), BEAT * 0.9, 'F2 F3', 0.85, 0.8); s.drum(c(10.98), 0.95, True); s.brass(c(10.98), 0.36, 'G2 Bb2 Eb3', 0.95, 0.88); s.brass(grid(8.5), BEAT * 0.42, 'A2 A3', 0.88, 0.8); s.brass(grid(9), BEAT * 0.9, 'Bb2 Bb3', 0.92, 0.82)
    for k in range(6): s.tom(c(12.28) - 0.0669 * (6 - k), 0.2 + 0.08 * k)
    s.drum(c(12.28), 1.0, True); s.drum(c(12.28) + 0.012, 0.8); s.brass(c(12.28), 1.5, 'D2 A2 D3 F3 A3', 1.0, 0.9); s.choir(c(12.28), 2.0, 'D3 A3', 'F4 A4', 0.9, 0.6)
    s.bass(c(12.28), 2.7, 'D2', 0.8, 0.8, 0.02); s.shiver(c(12.9), 2.0, 'D3 A3', 0.45, 0.22, 0.7); s.drum(c(13.80), 0.55, True); s.drum(c(14.40), 0.6, True); return s.done(0.66, 1.7, 0.30, 0.45)

def score3():
    """he stands over you: 4.8 s. His feet at 0.85 and 1.52; his name at 2.30"""
    s = Sheet(4.8, 6301); s.bass(0.0, 2.3, 'D2', 0.6, 0.8, 0.3); s.shiver(0.0, 2.3, 'D3 Eb3 A3', 0.20, 1.0, 0.8); s.drum(0.85, 0.7, True); s.drum(1.52, 0.75, True); s.brass(1.35, 0.92, 'D2 Ab2 Eb3', 0.8, 0.6)
    for k in range(10): s.tom(2.30 - 0.0669 * (10 - k), 0.12 + 0.06 * k)
    s.drum(2.30, 1.0, True); s.drum(2.312, 0.9); s.brass(2.30, 1.9, 'D2 A2 D3 F3 A3 D4', 1.0, 0.85); s.choir(2.30, 1.9, 'D3 A3', 'D4 F4 A4', 1.0, 0.7); s.bass(2.30, 2.2, 'D2', 1.0, 1.0, 0.02)
    s.put(2.30, mm.sines(293.66, 2.4, [(1, 0.5, 1.4), (2.76, 0.35, 0.9), (5.4, 0.22, 0.5), (8.93, 0.12, 0.25)], att=0.0008), 0.5); return s.done(0.70, 2.3, 0.40, 0.7)

BOX = 0.40   # (a waltz's beat)
def box():
    """he plays alone: four bars of a music box, F major; my own"""
    s = Sheet(4.9, 6401); tune = [(0, 'A5', 1), (1, 'C6', .5), (1.5, 'A5', .5), (2, 'F5', 1), (3, 'G5', 1), (4, 'Bb5', .5), (4.5, 'G5', .5), (5, 'E5', 1), (6, 'F5', .5), (6.5, 'G5', .5), (7, 'A5', 1), (8, 'D5', 1), (9, 'C5', 1), (10, 'E5', .5), (10.5, 'G5', .5), (11, 'F5', 1)]
    under = [(0, 'F4'), (1, 'C5'), (2, 'A4'), (3, 'E4'), (4, 'C5'), (5, 'Bb4'), (6, 'D4'), (7, 'F4'), (8, 'Bb4'), (9, 'G4'), (10, 'Bb4'), (11, 'A4')]
    for b, n, d in tune: s.put(0.03 + b * BOX * (1 + 0.004 * b) + s.rng.uniform(-0.006, 0.006), mm.v_box(NOTE(n), d * BOX, 0.8 if b % 3 == 0 else 0.62))
    for b, n in under: s.put(0.03 + b * BOX * (1 + 0.004 * b) + s.rng.uniform(-0.006, 0.006), mm.v_box(NOTE(n), BOX, 0.30))
    return s.done(0.50, 1.1, 0.30, 0.5, SR)
def box_end():
    """...and nobody winds it: three notes more, slower and flatter, and it stops"""
    s = Sheet(2.6, 6402)
    for at, n, c, v in [(0.10, 'A5', -8, 0.62), (0.72, 'F5', -34, 0.52), (1.62, 'D5', -88, 0.42)]: s.put(at, mm.v_box(NOTE(n) * 2 ** (c / 1200), 0.5, v)); s.put(at + 0.02, mm.v_box(NOTE(n) / 2 * 2 ** (c / 1200), 0.5, v * 0.35))
    for k, at in enumerate([0.34, 0.50, 0.98, 1.24, 1.96, 2.3]): s.put(at, mm.v_click(1900, 0.05 * 0.86 ** k))   # (its last teeth)
    return s.done(0.36, 1.1, 0.30, 0.4, SR)

# --------------------------------------------------------------------------------------------------------------------- all of it
MADE = {   # name: (its takes, kept at which rate)
    'giant_storm': (lambda: [storm()], 22050), 'giant_thunder': (lambda: [thunder(5201), thunder(5202), thunder(5203)], 22050), 'giant_step': (lambda: [step(5211), step(5212), step(5213)], 22050),
    'giant_breach': (lambda: [breach()], 44100), 'giant_crush': (lambda: [crush(5311), crush(5312)], 44100), 'giant_far': (lambda: [far(5321), far(5322)], 22050), 'giant_rattle': (lambda: [rattle(5331), rattle(5332)], 44100),
    'giant_crack': (lambda: [crack(5341), crack(5342)], 44100), 'giant_burst': (lambda: [burst()], 44100), 'giant_roar': (lambda: [roar()], 22050), 'giant_roar_s': (lambda: [roar_s(5502), roar_s(5504, 1.07)], 22050), 'giant_growl': (lambda: [growl()], 22050), 'giant_hm': (lambda: [hm()], 22050), 'giant_swing': (lambda: [swing(5531), swing(5532)], 22050),
    'giant_grunt': (lambda: [grunt(5521), grunt(5522), grunt(5523)], 22050), 'giant_smash': (lambda: [smash()], 44100), 'giant_bricks': (lambda: [bricks()], 44100), 'giant_lamp': (lambda: [lamp()], 44100), 'giant_books': (lambda: [books()], 44100),
    'giant_zap': (lambda: [zap(5611), zap(5612), zap(5613)], 44100), 'giant_land': (lambda: [land(5411), land(5412, 'brick', 190.0), land(5413)], 22050), 'giant_steam': (lambda: [steam()], 44100), 'giant_volt': (lambda: [volt()], 44100),
    'giant_train': (lambda: [train()], 22050), 'giant_set': (lambda: [set_down()], 44100), 'giant_box': (lambda: [box()], 44100), 'giant_box_end': (lambda: [box_end()], 44100),
    'giant_score1': (lambda: [score1()], 22050), 'giant_score2': (lambda: [score2()], 22050), 'giant_score3': (lambda: [score3()], 22050),
}
LOOPS = ('giant_storm', 'giant_steam', 'giant_volt', 'giant_train')

def write(name, x, sr, made):
    if made != sr:
        if any(name.startswith(k) for k in LOOPS): x = np.fft.irfft(np.fft.rfft(x)[:len(x) // 4 + 1], len(x) // 2) / 2.0   # (round and round: through the whole turn's spectrum, so that the seam stays shut)
        else: x = signal.resample_poly(x, 1, 2)
    if not any(name.startswith(k) for k in LOOPS): x = x.copy(); k = 20 * sr // 44100; x[:k] *= np.sin(np.linspace(0, np.pi / 2, k)) ** 2   # (from nothing, not from a step)
    if np.abs(x).max() > 0.98: raise SystemExit('%s: too loud (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())
    return x

def main():
    want = sys.argv[1:]
    for name, (f, sr) in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        for i, x in enumerate(f()):
            nm = name if i == 0 else '%s__%d' % (name, i); y = write(nm, x, sr, 22050 if name.startswith('giant_score') else SR)
            print('%-16s %5.2f s  %5d Hz  가장 큰 값 %.2f  평균 %6.1f dB%s' % (nm, len(y) / sr, sr, np.abs(y).max(), 20 * np.log10(rms(y)), '' if name.startswith('giant_score') else '  귀에 가장 크게 들리는 0.05초 %.1f dB' % loudest(x)), flush=True)

if __name__ == '__main__': main()
