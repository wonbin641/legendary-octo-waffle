#!/usr/bin/env python3
"""스테이지 2-N 무한 웨이브의 소리를 만듭니다 (1.107.0, 이 판의 주인의 말 "2-N좀비 무한웨이브 만들어. … 영내에 기관총 진지같은 것도
만들어서 엎드려서 쏠수있게해. 고정형 기관총 포대같은거 여러개 설치해놔.").
- shot_hmg(.wav, __1~3): 고정 기관총(12.7 mm)의 한 발. 가슴을 치는 낮은 울림, 짧게 찢는 파열음, 무거운 노리쇠의 철컥, 벌판에서
  돌아오는 꼬리.
- shot_hmg2(.wav, __1~3): 쌍열 기관총의 한 발. 같은 총을 조금 높고 짧게(1초에 15발이 겹치므로).
- shot_gpmg(.wav, __1~3): 엎드려 쏘는 기관총(7.62 mm)의 한 발. 더 가볍고 마르고 빠르며, 탄띠가 찰랑거립니다.
- mg_take / mg_lie / mg_off: 손잡이를 잡는 소리 / 판자 위에 엎드리는 소리 / 놓고 일어나는 소리.
- mg_cover, mg_can_off, mg_can_on, mg_belt, mg_shut, mg_rack_back, mg_rack: 탄띠를 가는 순서대로(덮개를 열고, 빈 통을 떼고, 새 통을
  걸고, 탄띠를 얹고, 덮개를 닫고, 장전 손잡이를 당기고, 놓음). 때는 godot/scripts/mgart.gd의 CHANGE_SND.
- gate_bang(.wav, __1~3): 좀비가 쇠 관문을 두드리는 소리. gate_bell: 두들겨 맞는 관문 옆의 쇠 종. gate_burst: 빗장이 부러지며 관문이
  열어젖혀지는 소리. gate_shut: 고친 관문이 닫히고 빗장이 걸리는 소리.
- wave_tick: 다음 웨이브 3, 2, 1초 전. wave_horn: 웨이브의 시작을 알리는 나팔. wave_clear: 웨이브를 막아 냈을 때의 짧은 신호나팔.
높이가 있는 소리(wave_*, gate_bell)는 스테이지 2 음악의 뿌리음 레에 맞췄습니다. 난수는 소리마다 정해진 시드라 돌릴 때마다 같은
소리가 나옵니다. 44.1 kHz 모노 16비트, 절반 크기로 적습니다.
  python3 tools/make_post_sounds.py           # 모두
  python3 tools/make_post_sounds.py gate      # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_zombie_sounds as Z
from make_zombie_sounds import SR
from make_rampart_sounds import lp, hp, bp, field

TAU = 2 * np.pi
def T(dur): return np.arange(int(dur * SR)) / SR
def put(y, x, at=0.0, g=1.0):
    i = int(at * SR); m = min(len(x), len(y) - i)
    if m > 0: y[i:i + m] += x[:m] * g
def sweep(f): return np.sin(TAU * np.cumsum(f) / SR)

def struck(rng, modes, dur, bright=1.0, soft=0.0008):
    """a piece of metal struck: its modes [(Hz, level, seconds to die to a third)], each a hair out, the higher ones gone first"""
    t = T(dur); y = np.zeros(len(t))
    for f, g, d in modes: y += np.sin(TAU * f * rng.uniform(0.994, 1.006) * t + rng.uniform(0, TAU)) * np.exp(-t / d) * g * rng.uniform(0.75, 1.25) * (1.0 if f < 900 else bright)
    return y * np.minimum(1.0, t / soft)
def tick(rng, a, b, d, dur=0.05):
    """a hard contact: noise between a and b Hz, dead in d seconds"""
    t = T(dur); return bp(rng.normal(0, 1, len(t)), a, b) * np.exp(-t / d) * np.minimum(1.0, t / 0.0004)
def scrape(rng, dur, a, b, rough=60.0, d=0.5):
    """steel along steel: noise that catches and lets go, rough times a second"""
    t = T(dur); n = lp(rng.normal(0, 1, len(t)), rough * 1.6); n = n / (np.std(n) + 1e-9)
    return bp(rng.normal(0, 1, len(t)), a, b) * np.clip(0.55 + 0.6 * n, 0.0, 2.0) * np.sin(np.pi * np.clip(t / dur, 0, 1)) ** d
def cloth(rng, dur): t = T(dur); return bp(rng.normal(0, 1, len(t)), 350, 3400) * np.sin(np.pi * t / dur) ** 2 * (0.6 + 0.4 * np.sin(TAU * rng.uniform(9, 15) * t))
def knock(rng, f, d, dur=0.2, wood=1.0):
    """something heavy put down on boards: a dull note that sags, and the wood's own knock"""
    t = T(dur); y = sweep(f * (1.0 + 0.8 * np.exp(-t / 0.012))) * np.exp(-t / d) * np.minimum(1.0, t / 0.0015)
    return y + wood * 0.5 * struck(rng, [(f * 3.1, 0.6, 0.03), (f * 5.3, 0.4, 0.018)], dur) + lp(rng.normal(0, 1, len(t)), 700) * np.exp(-t / 0.014) * 0.7

# ---------------------------------------------------------------------------------------------------------------- the guns
def hmg(seed, k=1.0, dur=0.46):
    """a heavy round: the blow in the chest, the crack, the throat of a wide barrel, the bolt home again, and the field's answer"""
    rng = np.random.default_rng(seed); t = T(dur); n = len(t); y = np.zeros(n)
    f = (52 + 150 * np.exp(-t / 0.011)) * k
    y += np.tanh(2.6 * sweep(f)) * np.exp(-t / 0.070) * np.minimum(1.0, t / 0.0012) * 1.25
    y += lp(rng.normal(0, 1, n), 520) * np.exp(-t / 0.045) * 2.4   # (the breath of it)
    y += bp(rng.normal(0, 1, n), 420, 2100) * np.exp(-t / 0.030) * 1.45
    y += hp(rng.normal(0, 1, n), 2400) * np.exp(-t / 0.0065) * 1.5   # (the crack)
    put(y, tick(rng, 1500, 9000, 0.0016, 0.02), 0.0, 2.2)
    put(y, struck(rng, [(640 * k, 0.30, 0.030), (1410 * k, 0.22, 0.022), (2660 * k, 0.16, 0.012), (4100 * k, 0.10, 0.008)], 0.12), 0.044, 0.9); put(y, tick(rng, 900, 5200, 0.004), 0.044, 0.55)   # (the bolt)
    put(y, struck(rng, [(3300, 0.12, 0.02), (5200, 0.08, 0.014)], 0.08), 0.082, 0.7)   # (a link and a case gone)
    tail = lp(rng.normal(0, 1, n), 900) * np.where(t > 0.05, np.exp(-(t - 0.05) / 0.12), 0.0) * np.minimum(1.0, np.maximum(t - 0.05, 0.0) / 0.03); y += tail * 0.42
    y = np.tanh(y * 0.75)
    return hp(y, 34) * np.minimum(1.0, (dur - t) / 0.09)   # (dur: the twin guns' are cut shorter, or fifteen a second would hold seven of the game's twelve voices)
def gpmg(seed, k=1.0):
    """a rifle round out of a light barrel close to your ear: dry and quick, and the belt's rattle"""
    rng = np.random.default_rng(seed); dur = 0.30; t = T(dur); n = len(t); y = np.zeros(n)
    f = (92 + 210 * np.exp(-t / 0.007)) * k
    y += np.tanh(2.2 * sweep(f)) * np.exp(-t / 0.036) * np.minimum(1.0, t / 0.0008) * 1.0
    y += bp(rng.normal(0, 1, n), 560, 2900) * np.exp(-t / 0.020) * 1.75
    y += lp(rng.normal(0, 1, n), 480) * np.exp(-t / 0.026) * 1.3
    y += hp(rng.normal(0, 1, n), 3200) * np.exp(-t / 0.0045) * 1.7
    put(y, tick(rng, 2000, 11000, 0.0012, 0.02), 0.0, 1.8)
    put(y, struck(rng, [(980 * k, 0.24, 0.020), (2140 * k, 0.20, 0.013), (3900 * k, 0.12, 0.008)], 0.09), 0.030, 0.9); put(y, tick(rng, 1200, 6500, 0.003), 0.030, 0.45)
    for i in range(3): put(y, struck(rng, [(rng.uniform(3600, 7600), 0.10, 0.010)], 0.05), rng.uniform(0.02, 0.07), 0.9)   # (the belt)
    y += lp(rng.normal(0, 1, n), 1200) * np.where(t > 0.04, np.exp(-(t - 0.04) / 0.075), 0.0) * 0.26
    y = np.tanh(y * 0.75)
    return hp(y, 55) * np.minimum(1.0, (dur - t) / 0.06)

STEEL = [(410, 0.7, 0.045), (930, 0.6, 0.035), (1720, 0.5, 0.026), (2890, 0.4, 0.018), (4600, 0.25, 0.010)]   # (a receiver's plate)
CAN = [(230, 0.8, 0.060), (515, 0.7, 0.050), (980, 0.5, 0.034), (1630, 0.35, 0.022), (2700, 0.2, 0.013)]       # (an ammunition box)
def scaled(m, k, d=1.0): return [(f * k, g, s * d) for f, g, s in m]

def take(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.36 * SR)); put(y, cloth(rng, 0.20), 0.0, 0.30)
    for at in (0.09, 0.15): put(y, tick(rng, 500, 3000, 0.006), at, 0.6); put(y, lp(cloth(rng, 0.06), 900), at, 1.0)   # (gloves on the grips)
    put(y, struck(rng, scaled(STEEL, 0.9, 0.7), 0.18), 0.17, 0.42); put(y, scrape(rng, 0.13, 700, 2400, 40), 0.18, 0.22); return y
def lie(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.80 * SR)); put(y, cloth(rng, 0.36), 0.0, 0.5); put(y, cloth(rng, 0.26), 0.30, 0.42)
    put(y, knock(rng, 82, 0.05), 0.11, 1.0); put(y, knock(rng, 96, 0.045), 0.19, 0.75); put(y, knock(rng, 66, 0.07, 0.26), 0.31, 1.2)   # (two knees, and the rest of you)
    for at in (0.44, 0.50): put(y, knock(rng, 128, 0.03, 0.12), at, 0.6)   # (your elbows)
    put(y, struck(rng, scaled(STEEL, 1.15, 0.8), 0.2), 0.60, 0.5); put(y, tick(rng, 900, 5200, 0.005), 0.60, 0.5); return y   # (the butt into your shoulder)
def off(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.34 * SR)); put(y, tick(rng, 500, 2600, 0.006), 0.01, 0.6); put(y, struck(rng, scaled(STEEL, 0.85, 0.8), 0.2), 0.02, 0.35); put(y, cloth(rng, 0.26), 0.05, 0.45); return y
def cover(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.30 * SR)); put(y, tick(rng, 1500, 7500, 0.003), 0.0, 1.0); put(y, struck(rng, scaled(STEEL, 1.5, 0.5), 0.1), 0.0, 0.5)   # (the latch)
    t = T(0.12); put(y, np.sin(TAU * np.cumsum(1450 + 500 * t / 0.12 + 60 * np.sin(TAU * 31 * t)) / SR) * np.sin(np.pi * t / 0.12) ** 2, 0.03, 0.13); put(y, scrape(rng, 0.12, 1200, 5200, 70), 0.03, 0.22)   # (its hinge)
    put(y, struck(rng, STEEL, 0.17), 0.135, 0.75); put(y, tick(rng, 800, 4800, 0.005), 0.135, 0.6); return y
def can_off(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.34 * SR)); put(y, tick(rng, 900, 4200, 0.004), 0.0, 0.7); put(y, scrape(rng, 0.15, 500, 2600, 45), 0.01, 0.45)
    put(y, struck(rng, scaled(CAN, 1.12, 1.3), 0.26), 0.12, 0.8); put(y, struck(rng, scaled(CAN, 1.4, 0.8), 0.14), 0.19, 0.3); return y   # (empty: it rings)
def can_on(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.36 * SR)); put(y, scrape(rng, 0.08, 500, 2200, 50), 0.0, 0.4); put(y, knock(rng, 105, 0.045, 0.2, 0.3), 0.075, 1.2); put(y, struck(rng, scaled(CAN, 0.82, 0.5), 0.2), 0.075, 0.8); put(y, tick(rng, 700, 4000, 0.006), 0.075, 0.8)   # (full: it does not)
    for i in range(9): put(y, struck(rng, [(rng.uniform(2300, 5200), 0.16, 0.012), (rng.uniform(5200, 8200), 0.09, 0.006)], 0.05), 0.08 + rng.beta(1.2, 2.6) * 0.18, 0.7)
    return y
def belt(seed):
    """brass and links drawn up out of the box and laid in"""
    rng = np.random.default_rng(seed); y = np.zeros(int(0.40 * SR)); put(y, scrape(rng, 0.24, 1800, 6400, 85), 0.0, 0.12)
    for i in range(17): put(y, struck(rng, [(rng.uniform(1900, 4300), 0.20, 0.013), (rng.uniform(4300, 7900), 0.12, 0.007)], 0.05), 0.012 + i * 0.0165 + rng.uniform(-0.004, 0.004), rng.uniform(0.5, 1.0))
    put(y, tick(rng, 900, 4600, 0.005), 0.30, 0.7); put(y, struck(rng, scaled(STEEL, 1.25, 0.6), 0.09), 0.30, 0.45); return y
def shut(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.32 * SR)); put(y, knock(rng, 138, 0.035, 0.16, 0.0), 0.0, 1.0); put(y, struck(rng, scaled(STEEL, 0.86, 1.2), 0.3), 0.0, 1.0); put(y, tick(rng, 700, 6000, 0.007), 0.0, 1.3)
    put(y, tick(rng, 1800, 8000, 0.003), 0.045, 0.5); return y
def rack_back(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.22 * SR)); put(y, scrape(rng, 0.10, 900, 5200, 110, 0.35), 0.0, 0.7)
    for i in range(6): put(y, tick(rng, 1500, 6500, 0.0025, 0.02), 0.008 + i * 0.013, 0.35)
    put(y, struck(rng, scaled(STEEL, 1.05, 0.9), 0.11), 0.095, 0.7); put(y, tick(rng, 900, 5600, 0.005), 0.095, 0.9); return y
def rack(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.30 * SR)); put(y, scrape(rng, 0.035, 1200, 6000, 120, 0.3), 0.0, 0.6); put(y, knock(rng, 122, 0.04, 0.18, 0.0), 0.030, 1.1); put(y, struck(rng, scaled(STEEL, 0.78, 1.3), 0.26), 0.030, 1.1); put(y, tick(rng, 800, 6400, 0.006), 0.030, 1.3); return y

# ---------------------------------------------------------------------------------------------------------------- the gates
DOOR = [(58, 1.0, 0.24), (91, 0.9, 0.20), (137, 0.8, 0.17), (196, 0.7, 0.14), (283, 0.55, 0.11), (402, 0.4, 0.085), (577, 0.3, 0.060), (842, 0.2, 0.040), (1260, 0.13, 0.026)]   # (two leaves of plate, three metres high)
def rattle(rng, dur, many, lo=1100, hi=5200):
    y = np.zeros(int(dur * SR))
    for _ in range(many): put(y, struck(rng, [(rng.uniform(lo, hi), 0.5, rng.uniform(0.006, 0.02)), (rng.uniform(lo, hi) * 1.6, 0.25, 0.006)], 0.07), dur * 0.8 * rng.beta(1.1, 2.6), rng.uniform(0.3, 1.0))
    return y
def bang(seed, k=1.0):
    """fists, shoulders and heads against it: the plate booms, the beam jumps in its hooks"""
    rng = np.random.default_rng(seed); y = np.zeros(int(0.78 * SR))
    for at, g in ((0.0, 1.0), (rng.uniform(0.09, 0.15), rng.uniform(0.35, 0.65))):
        put(y, struck(rng, scaled(DOOR, k), 0.6, soft=0.002), at, g); put(y, lp(tick(rng, 60, 900, 0.018, 0.12), 900), at, 1.8 * g); put(y, tick(rng, 700, 3400, 0.004), at, 0.35 * g)
    put(y, rattle(rng, 0.42, 16), 0.012, 0.42); return np.tanh(y * 0.8)
def burst(seed):
    """the beam gives, both leaves fly in and fetch up against what is behind them"""
    rng = np.random.default_rng(seed); y = np.zeros(int(1.7 * SR))
    t = T(0.10); put(y, np.sin(TAU * np.cumsum(620 + 900 * (t / 0.1) ** 2) / SR) * np.minimum(1, t / 0.02) * 0.5 + scrape(rng, 0.10, 600, 3600, 90), 0.0, 0.5)   # (steel bending)
    put(y, tick(rng, 300, 9000, 0.010, 0.09), 0.10, 2.6); put(y, struck(rng, scaled(DOOR, 0.86, 1.5), 1.2, soft=0.002), 0.10, 1.7); put(y, knock(rng, 44, 0.13, 0.5, 0.0), 0.10, 2.2)
    for at, g, k in ((0.40, 1.0, 1.0), (0.47, 0.8, 1.13)): put(y, struck(rng, scaled(DOOR, k, 1.2), 0.9, soft=0.002), at, g); put(y, tick(rng, 500, 5600, 0.010, 0.08), at, 1.1 * g)
    put(y, rattle(rng, 0.9, 46, 900, 5600), 0.12, 0.6)
    for at, g in ((0.62, 0.9), (0.86, 0.6), (1.00, 0.35)): put(y, struck(rng, [(312, 0.7, 0.10), (741, 0.6, 0.08), (1395, 0.4, 0.05), (2380, 0.25, 0.03)], 0.4), at, g); put(y, tick(rng, 600, 4200, 0.006), at, 0.5 * g)   # (the beam on the ground, over and over)
    return field(np.tanh(y * 0.7), rng, 0.30, 0.6)
def close(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.95 * SR)); put(y, struck(rng, scaled(DOOR, 1.05, 0.9), 0.6, soft=0.002), 0.0, 1.0); put(y, tick(rng, 400, 3600, 0.009), 0.0, 0.9); put(y, rattle(rng, 0.3, 10), 0.01, 0.3)
    put(y, scrape(rng, 0.14, 500, 2600, 50), 0.24, 0.5); put(y, struck(rng, [(268, 0.8, 0.09), (633, 0.7, 0.07), (1210, 0.45, 0.045), (2050, 0.3, 0.028)], 0.45), 0.39, 1.2); put(y, tick(rng, 500, 4200, 0.007), 0.39, 1.0); return y   # (the beam in its hooks)
def bell(seed):
    """a length of rail hung by the gate, beaten by somebody in a hurry: a D, and what a rail has over it"""
    rng = np.random.default_rng(seed); y = np.zeros(int(1.9 * SR)); f = 587.33
    for i in range(7):
        at = 0.02 + i * 0.155 + rng.uniform(-0.008, 0.008); g = (1.0 if i % 2 == 0 else 0.8) * rng.uniform(0.85, 1.0)
        put(y, struck(rng, [(f, 1.0, 0.24), (f * 1.506, 0.45, 0.17), (f * 2.756, 0.6, 0.12), (f * 4.07, 0.3, 0.06), (f * 5.40, 0.25, 0.04)], 0.75, soft=0.0005), at, g); put(y, tick(rng, 2200, 8000, 0.0025), at, 0.55 * g)
    return field(y, rng, 0.28, 0.6)

# ---------------------------------------------------------------------------------------------------------------- the waves
def tock(seed):
    rng = np.random.default_rng(seed); y = np.zeros(int(0.20 * SR)); put(y, struck(rng, [(587.33, 1.0, 0.030), (587.33 * 2.71, 0.4, 0.013), (587.33 * 4.9, 0.18, 0.006)], 0.19, soft=0.0006)); put(y, tick(rng, 1200, 5000, 0.002), 0.0, 0.4); return y
def brass(rng, f, dur, bite=0.045, dark=1.0, players=3):
    """a horn's note: lips that open as it speaks (the high partials late and first to go), the players a few cents apart"""
    t = T(dur); y = np.zeros(len(t)); a = np.minimum(1.0, t / bite) * np.minimum(1.0, (dur - t) / min(0.12, dur * 0.4)); a *= 0.86 + 0.14 * np.exp(-t / 0.10)
    for p in range(players):
        fp = f * 2 ** (rng.uniform(-7, 7) / 1200) * (1.0 - 0.018 * np.exp(-t / 0.022)) * (1.0 + 0.0022 * np.sin(TAU * rng.uniform(4.6, 5.6) * t + rng.uniform(0, 6)) * np.minimum(1.0, t / 0.4)); ph = np.cumsum(fp) / SR + rng.uniform(0, 1)
        for h in range(1, 19):
            if f * h > 9000: break
            y += np.sin(TAU * h * ph) * a ** (1.0 + 0.16 * h) * (1.0 / h ** (0.55 * dark)) * np.exp(-((h * f - 900.0) / 2600.0) ** 2 * 0.6)
    y += bp(rng.normal(0, 1, len(t)), f * 1.2, min(f * 9, 9000)) * a * 0.05 * players
    return y / players
def horn(seed):
    """the wave's horn: a low D and the A over it, blown together over the field, and off its far side again"""
    rng = np.random.default_rng(seed); y = np.zeros(int(1.75 * SR))
    for f, g in ((73.42, 0.8), (146.83, 1.0), (220.0, 0.75), (293.66, 0.30)): put(y, brass(rng, f, 1.55 + rng.uniform(-0.03, 0.03), 0.085, 0.9), rng.uniform(0.0, 0.015), g)
    return field(np.tanh(y * 0.55), rng, 0.55, 1.2)
def call(seed):
    """held: three notes on a bugle, D, A and the D over them"""
    rng = np.random.default_rng(seed); y = np.zeros(int(1.35 * SR))
    for f, at, d, g in ((293.66, 0.0, 0.15, 0.8), (440.0, 0.15, 0.15, 0.9), (587.33, 0.30, 0.95, 1.0)): put(y, brass(rng, f, d, 0.020, 0.85, 2), at, g); put(y, brass(rng, f / 2, d, 0.03, 1.1, 1), at, g * 0.35)
    return field(np.tanh(y * 0.6), rng, 0.35, 0.8)

SOUNDS = {
    'shot_hmg': lambda: [hmg(2301, 1.0), hmg(2302, 0.965), hmg(2303, 1.03), hmg(2304, 0.985)], 'shot_hmg2': lambda: [hmg(2305, 1.12, 0.30), hmg(2306, 1.07, 0.30), hmg(2307, 1.17, 0.30), hmg(2308, 1.10, 0.30)],
    'shot_gpmg': lambda: [gpmg(2311, 1.0), gpmg(2312, 0.96), gpmg(2313, 1.04), gpmg(2314, 0.98)],
    'mg_take': lambda: [take(2321)], 'mg_lie': lambda: [lie(2322)], 'mg_off': lambda: [off(2323)], 'mg_cover': lambda: [cover(2324)], 'mg_can_off': lambda: [can_off(2325)], 'mg_can_on': lambda: [can_on(2326)],
    'mg_belt': lambda: [belt(2327)], 'mg_shut': lambda: [shut(2328)], 'mg_rack_back': lambda: [rack_back(2329)], 'mg_rack': lambda: [rack(2330)],
    'gate_bang': lambda: [bang(2331, 1.0), bang(2332, 0.93), bang(2333, 1.08), bang(2334, 0.97)], 'gate_burst': lambda: [burst(2335)], 'gate_shut': lambda: [close(2336)], 'gate_bell': lambda: [bell(2337)],
    'wave_tick': lambda: [tock(2341)], 'wave_horn': lambda: [horn(2342)], 'wave_clear': lambda: [call(2343)]}
# loudness as stored (half level) and the peak it is held under
Z.TARGET.update({'shot_hmg': (0.085, 0.47), 'shot_hmg2': (0.082, 0.45), 'shot_gpmg': (0.056, 0.44), 'mg_take': (0.022, 0.22), 'mg_lie': (0.036, 0.30), 'mg_off': (0.020, 0.20), 'mg_cover': (0.030, 0.28), 'mg_can_off': (0.030, 0.28), 'mg_can_on': (0.034, 0.30), 'mg_belt': (0.024, 0.24),
    'mg_shut': (0.036, 0.36), 'mg_rack_back': (0.034, 0.32), 'mg_rack': (0.036, 0.36), 'gate_bang': (0.055, 0.44), 'gate_burst': (0.075, 0.47), 'gate_shut': (0.045, 0.40), 'gate_bell': (0.028, 0.26), 'wave_tick': (0.020, 0.16), 'wave_horn': (0.058, 0.36), 'wave_clear': (0.046, 0.32)})

if __name__ == '__main__':
    only = sys.argv[1:]
    for base, make in SOUNDS.items():
        if only and not any(base.startswith(o) for o in only): continue
        for k, y in enumerate(make()):
            name = base if k == 0 else '%s__%d' % (base, k); rms, pk, d = Z.write(name, y); print('%-14s %.2f s  rms %.3f  peak %.3f (as stored, half level)' % (name, d, rms, pk))
