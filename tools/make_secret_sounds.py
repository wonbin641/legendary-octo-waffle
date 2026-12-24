#!/usr/bin/env python3
"""스테이지 5-2를 깬 뒤의 컷씬(거대한 문과 거인의 약 보관소)의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "5-2를 클리어한후 욕실
벽면의 거대한 문이 열리면서 거인의 약 보관소가 드러나는데 …"). 컷씬은 godot/scripts/giant/giant_secret.gd이고, 시각은 그 파일의
SHOTS와 LATCH·CREAK·AJAR를 따릅니다(바꾸면 여기도 고칩니다).
- vault_latch: 거대한 문의 손잡이가 내려가고 빗장이 빠지는 소리
- vault_creak: 문이 돌아가는 소리(4.6초 동안 돌다가 멎음). 삐걱임은 돌쩌귀가 붙었다 미끄러졌다 하는 소리라, 문의 빠르기를 따라갑니다
- vault_air: 보관소의 공기(6초 고리): 수백 개의 병이 희미하게 울리고, 가끔 방울이 올라옵니다
- vault_score1: 문이 열리고 보관소가 드러나 칠판에 이를 때까지(15.2초)
- vault_score2: 회상(24초): 오르골로 천천히, 장난감 집에서는 한 마디 0.9초의 왈츠로. 돌아오는 약에서 부풀어 원래 크기에 닿음
- vault_score3: 주인공이 두 약을 얻음(10.9초)
곡은 이 게임을 위해 새로 지었습니다. 선율은 첫 컷씬에서 거인이 혼자 놀 때의 오르골(giant_box)이고, 그가 약을 마시고 그 안에서 놀았다는
이야기라 같은 선율이 이어집니다. 병을 따고 마시고 변하는 소리는 make_potion_sounds.py의 pot_*를 함께 씁니다: pot_shrink는 도의 다섯
음(바장조의 딸림화음)으로 내려와 왈츠로 이어지고, pot_grow는 0.891배로 느리게 틀어 내림나장조의 으뜸화음에 닿습니다.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트, 절반 크기로 적습니다.
  python3 tools/make_secret_sounds.py               # 모두 (1분쯤)
  python3 tools/make_secret_sounds.py vault_creak   # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다. SS_OUT에 폴더를 주면 그곳에 적습니다(먼저 들어 볼 때)."""
import os, sys, wave
import numpy as np
from scipy import signal
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_music as mm
import make_realm_music as rm
import make_giant_sounds as gs
from make_drone_sounds import SR, TAU, band, modes, add, level, loudest, rms, db, ring_noise, ring_wander, quiet_seam, finish
from make_giant_sounds import gen, T, secs, noise, sub, place, Sheet, NOTE

OUT = os.environ.get('SS_OUT') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')

# ------------------------------------------------------------------------------------------------------------ the door
def tiled(rng, x, wet): return place(rng, x, [(0.031, 0.40), (0.052, 0.34), (0.083, 0.27), (0.131, 0.20)], 1.7, 90, 4200, wet, 0.03)   # his bathroom: high, hard walls
def latch():
    """the lever pressed down (a dry little cry of its spring), then the bolt out of its keep: iron on iron, the whole door taking it up"""
    rng = gen(7201); x = secs(1.5); n = int(0.13 * SR); t = T(n); f = 330 + 260 * (t / t[-1]) ** 0.7
    add(x, np.tanh(2.2 * np.sin(TAU * np.cumsum(f) / SR + 1.8 * np.sin(TAU * 47 * t))) * np.sin(np.pi * t / t[-1]) ** 0.8 * 0.10, 0.0)
    for at, g, k in [(0.115, 1.0, 1.0), (0.172, 0.55, 1.12), (0.262, 0.20, 0.94)]:
        m = int(0.7 * SR); F = np.array([143, 236, 388, 611, 934, 1487, 2210]) * k; add(x, modes(m, F, np.array([0.105, 0.120, 0.090, 0.066, 0.048, 0.030, 0.018]), [0.85, 1.0, 0.8, 0.62, 0.45, 0.30, 0.20], rng) * 0.42, at, g)
        add(x, noise(rng, m, 700, 6500, 0.0045) * 0.55, at, g); add(x, sub(m, 96 * k, 48, 0.035, 0.13) * 0.9, at, g)
    return level(finish(tiled(rng, x, 0.38), 0.3), -17.5)

AJAR = 4.6
def creak():
    """the leaf going round on its hinges: iron that sticks and slips, faster as the door does; its weight rolling, the air it moves; and it comes to rest"""
    rng = gen(7210); x = secs(AJAR + 1.4); n = len(x); t = T(n); u = np.clip(t / AJAR, 0, 1); a = (u * u * (3 - 2 * u)) ** 1.25; v = np.gradient(a) * SR; v = np.clip(v / v.max(), 0, 1)
    # the slips: a pulse each time it lets go. How often follows the leaf, wandering as the load shifts from one hinge to the other
    w = band(rng.standard_normal(n), 0, 1.1, 1); w = w / np.abs(w).max(); w2 = band(rng.standard_normal(n), 0, 4.0, 1); w2 = w2 / np.abs(w2).max()
    f = 38 + 104 * v ** 0.75 * (1 + 0.55 * w) + 5 * w2; f = np.clip(f, 24, 230); ph = np.cumsum(f) / SR; k = np.floor(ph); hit = np.flatnonzero(np.diff(k) > 0); p = np.zeros(n)
    for i in hit: p[min(n - 1, max(0, i + int(rng.normal(0, 0.00022) * SR)))] += rng.uniform(0.72, 1.0)
    p = signal.lfilter([1.0], [1.0, -0.965], p); y = np.zeros(n)
    for hz, q, g in [(212, 3.5, 0.9), (346, 4.5, 1.0), (571, 5, 0.95), (905, 5, 0.70), (1430, 5, 0.42), (2260, 5, 0.22)]:   # (what of the door sings with it)
        y += g * signal.sosfilt(signal.butter(1, [hz * (1 - 0.5 / q), hz * (1 + 0.5 / q)], 'bandpass', fs=SR, output='sos'), p) * 7.0 * (1 + 0.5 * np.interp(t, np.linspace(0, t[-1], 14), rng.uniform(-1, 1, 14)))
    come = np.interp(t, [0, 0.10, 0.9, 1.5, 2.4, 3.1, 3.9, AJAR - 0.12, AJAR], [0.55, 1.0, 0.62, 0.95, 0.80, 0.50, 0.72, 0.42, 0.0]); y = y / rms(y) * 0.26 * come * np.clip(0.25 + v, 0, 1)
    low = band(rng.standard_normal(n), 28, 88); mid = band(rng.standard_normal(n), 120, 420); roll = band(rng.standard_normal(n), 0, 7, 1); roll = np.clip(1 + 0.4 * roll / rms(roll), 0.3, None)
    x += y + low / rms(low) * 0.22 * v ** 0.8 * roll + mid / rms(mid) * 0.050 * v
    air = band(rng.standard_normal(n), 240, 1500); x += air / rms(air) * 0.034 * np.sin(np.pi * np.clip(t / (AJAR + 0.5), 0, 1)) ** 1.5 * (1 + 0.4 * w)   # (the storage's air let out into the room)
    add(x, sub(int(0.9 * SR), 66, 38, 0.06, 0.22) * 0.55, AJAR - 0.03); add(x, noise(rng, int(0.5 * SR), 90, 900, 0.05) * 0.22, AJAR - 0.03); add(x, modes(int(0.6 * SR), [118, 191, 307], [0.12, 0.09, 0.05], [0.7, 0.5, 0.3], rng) * 0.30, AJAR - 0.03)
    return level(finish(tiled(rng, x, 0.34), 0.6), -18.5)

def air():
    """hundreds of glasses that all but hum, a bubble now and then (round and round)"""
    rng = gen(7220); n = int(6.0 * SR); t = T(n); x = np.zeros(n)
    for hz, g, k in [(174.5, 0.55, 1), (261.67, 0.50, 2), (349.17, 0.60, 1), (440.0, 0.42, 3), (523.33, 0.36, 2), (659.17, 0.20, 3), (880.0, 0.10, 4)]:   # (each a whole number of turns in the six seconds)
        for d in (0, 1): m = round(hz * 6.0) + d * k; x += g * np.sin(TAU * m * t / 6.0 + rng.uniform(0, TAU)) * (0.62 + 0.38 * np.sin(TAU * k * t / 6.0 + rng.uniform(0, TAU)))
    x = x / rms(x) * db(-34.0) + ring_noise(rng, n, [(40, -40), (120, -8), (300, 0), (700, -8), (2000, -22), (20000, -60)]) * np.clip(1 + ring_wander(rng, n, 5, 0.4), 0.2, None) * db(-41.0)
    for _ in range(9):
        m = int(0.09 * SR); u = T(m); f = rng.uniform(420, 1050); b = np.sin(TAU * np.cumsum(f * (1 + 0.55 * u / u[-1])) / SR) * np.exp(-u / 0.022) * np.minimum(1, u / 0.002) * rng.uniform(0.010, 0.026); at = rng.integers(0, n); i = (at + np.arange(m)) % n; x[i] += b
    return quiet_seam(x)

# --------------------------------------------------------------------------------------------------------------- the score
# the tune: the music box he played to alone (giant_box), four bars of three
TUNE = [(0, 'A5', 1), (1, 'C6', .5), (1.5, 'A5', .5), (2, 'F5', 1), (3, 'G5', 1), (4, 'Bb5', .5), (4.5, 'G5', .5), (5, 'E5', 1), (6, 'F5', .5), (6.5, 'G5', .5), (7, 'A5', 1), (8, 'D5', 1), (9, 'C5', 1), (10, 'E5', .5), (10.5, 'G5', .5), (11, 'F5', 1)]
UNDER = [(0, 'F4'), (1, 'C5'), (2, 'A4'), (3, 'E4'), (4, 'C5'), (5, 'Bb4'), (6, 'D4'), (7, 'F4'), (8, 'Bb4'), (9, 'G4'), (10, 'Bb4'), (11, 'A4')]
def octv(s, d): return s[:-1] + str(int(s[-1]) + d)
class Score(Sheet):
    def soft(self, y, at, g): self.put(at + self.rng.uniform(-0.004, 0.004), y, g)
    def box(self, at, s, dur, v): self.soft(mm.v_box(NOTE(s), dur, v), at, 1.0)
    def glock(self, at, s, v, dur=0.5): self.soft(mm.v_glock(NOTE(s), dur, v), at, 1.0)
    def pizz(self, at, s, v): self.soft(mm.v_pizz(NOTE(s), 0.4, v), at, 1.0)
    def harp(self, at, s, v, dur=0.9): self.soft(rm.v_harp(NOTE(s), dur, v), at, 1.0)
    def glass(self, at, s, dur, v): self.put(at, rm.v_glass(NOTE(s), dur, v), 1.0)
    def flute(self, at, s, dur, v): self.soft(rm.v_flute(NOTE(s), dur, v), at, 1.0)
    def run(self, at, names, step, v0, v1, dur=1.2):
        N = names.split()
        for i, s in enumerate(N): self.harp(at + i * step, s, v0 + (v1 - v0) * i / max(1, len(N) - 1), dur)
    def stars(self, t0, t1, names, count, v):
        """a few bright bars struck here and there"""
        for _ in range(count): self.glock(self.rng.uniform(t0, t1), self.rng.choice(names.split()), v * self.rng.uniform(0.4, 1.0), 0.6)

def score1():
    """the door goes at 1.25; the lens is through it at 7.2; the board from 12.0"""
    s = Score(15.4, 7301); s.bass(0.0, 5.6, 'D2', 0.42, 0.85, 1.6); s.glass(0.55, 'D5', 2.6, 0.13); s.glass(1.35, 'A4', 3.4, 0.17); s.glass(1.95, 'F5', 3.2, 0.17); s.glass(2.75, 'E5', 2.9, 0.18); s.glass(3.55, 'C6', 2.2, 0.17)
    s.shiver(1.3, 5.55, 'D3 A3', 0.05, 0.34, 0.50); s.choir(2.7, 2.7, 'D3 A3', '', 0.24, 0.55); s.bass(4.1, 2.75, 'Bb1', 0.36, 0.80, 0.8); s.choir(4.3, 2.45, 'F3 Bb3', 'D4 A4', 0.30, 0.50)
    for i, n in enumerate('Bb3 D4 F4 A4 C5 D5 F5 A5 C6 D6 F6 A6'.split()): s.harp(5.45 + 0.140 * i, n, 0.16 + 0.028 * i, 1.4)
    for k in range(9): s.tom(7.16 - 0.10 * (9 - k), 0.05 + 0.035 * k)
    # it is there: F, and then the two chords no one expects of it
    s.drum(7.18, 0.75, True); s.bass(7.16, 1.85, 'F1', 0.95, 0.85, 0.05); s.bass(7.16, 1.85, 'C3', 0.40, 0.7, 0.10); s.brass(7.16, 1.75, 'F2 C3 F3 A3', 0.72, 0.58); s.choir(7.16, 1.85, 'F3 C4', 'A4 C5 F5', 0.95, 0.85); s.run(7.18, 'F4 A4 C5 F5 A5 C6 F6 A6 C7', 0.055, 0.42, 0.30)
    s.bass(8.95, 1.75, 'Db2', 0.74, 0.85, 0.06); s.brass(8.95, 1.6, 'Db3 F3 Ab3', 0.52, 0.45); s.choir(8.95, 1.75, 'Db3 Ab3', 'F4 Ab4 Db5 F5', 0.86, 0.66); s.run(8.97, 'Db4 F4 Ab4 Db5 F5 Ab5 Db6 F6', 0.060, 0.36, 0.26)
    s.bass(10.65, 1.25, 'C2', 0.52, 0.85, 0.08); s.choir(10.65, 1.35, 'C3 G3', 'Bb4 C5 E5 G5', 0.62, 0.60); s.run(10.67, 'C4 E4 G4 Bb4 C5 E5 G5', 0.065, 0.30, 0.22)
    s.stars(7.3, 9.0, 'F6 A6 C7 F7', 9, 0.13); s.stars(9.0, 10.6, 'Db6 F6 Ab6 Db7', 8, 0.12); s.stars(10.7, 12.0, 'C6 E6 G6 C7', 5, 0.09)
    for b, n, d in TUNE[:8]: s.box(12.12 + b * 0.5, n, d * 0.5, 0.40 if b % 3 == 0 else 0.31)   # (his tune, slow, as if someone had only just wound it again)
    for b, n in UNDER[:6]: s.box(12.12 + b * 0.5, n, 0.5, 0.15)
    for b, n in [(0, 'F2'), (3, 'C3')]: s.pizz(12.12 + b * 0.5, n, 0.34)
    s.glass(12.1, 'C5', 2.6, 0.08); return s.done(0.60, 2.4, 0.42, 0.35)

BAR = 0.9; W = 8.85
def score2():
    """from the flask in his hand (the clip's 0.25). He drinks 1.70 to 2.75, puts it down at 4.0, shrinks 5.30 to 7.50; up the steps from 8.85, a bar to 0.9 s: sofa on the third, bath on the fifth, bricks on the seventh; then the other bottle, and he grows from 20.30 to 22.80"""
    s = Score(24.1, 7302)
    for b, n, d in TUNE[8:]: s.box(0.12 + (b - 6) * 0.5, n, d * 0.5, 0.42 if b % 3 == 0 else 0.33)
    for b, n in UNDER[6:]: s.box(0.12 + (b - 6) * 0.5, n, 0.5, 0.16)
    for at, n in [(0.12, 'Bb2'), (1.62, 'C3'), (2.62, 'F2')]: s.pizz(at, n, 0.36)
    s.flute(1.62, 'G5', 0.9, 0.10); s.flute(2.62, 'A5', 0.55, 0.10); s.bass(0.0, 3.1, 'F2', 0.16, 0.8, 0.5)
    for at, n in [(3.12, 'A3'), (3.40, 'G3'), (3.68, 'E3'), (3.96, 'C3')]: s.pizz(at, n, 0.40)   # (down with him to the floor)
    s.bass(4.15, 3.5, 'C2', 0.50, 0.85, 0.7); s.shiver(4.2, 3.0, 'G3 Bb3', 0.06, 0.42, 0.50); s.glass(4.5, 'E5', 2.6, 0.12); s.glass(4.9, 'Bb5', 2.3, 0.10); s.choir(5.2, 2.0, 'C3 G3', 'E4 Bb4', 0.50, 0.50)
    for k in range(8): s.tom(5.30 - 0.12 * (8 - k), 0.04 + 0.022 * k)
    for at, n, v in [(7.95, 'C5', 0.30), (8.25, 'D5', 0.34), (8.55, 'E5', 0.40)]: s.pizz(at, n, v); s.glock(at, octv(n, 2), 0.05)   # (one, two, three: a small man's steps)
    # the waltz
    bass = ['F2', 'F2', 'C2', 'D2', 'C2', 'F2', 'C2', 'Bb1', 'F2']; ch = ['A3 C4', 'A3 C4', 'Bb3 E4', 'A3 F4', 'Bb3 E4', 'A3 C4', 'Bb3 E4', 'Bb3 D4', 'A3 Eb4']; q = BAR / 3
    for k in range(9):
        at = W + k * BAR; s.pizz(at, octv(bass[k], 1), 0.50); s.bass(at, 0.26, bass[k], 0.42, 0.8, 0.012, 0.25)
        for b in (1, 2):
            for n in ch[k].split(): s.pizz(at + b * q, n, 0.21 if b == 1 else 0.17)
        s.put(at + q * 1, rm.v_jingle(0.10)); s.put(at + q * 2, rm.v_jingle(0.075)); s.put(at, rm.v_frame('d', 0.22))
    for b, n, d in TUNE:   # (first the flute, the music box with it)
        at = W + BAR + b * q; s.flute(at, n, d * q * 0.92, 0.30 if b % 3 == 0 else 0.25); s.box(at, n, d * q, 0.26)
    SECOND = [(0, 'A5', 1), (1, 'C6', .5), (1.5, 'D6', .5), (2, 'C6', 1), (3, 'Bb5', .5), (3.5, 'C6', .5), (4, 'Bb5', .5), (4.5, 'G5', .5), (5, 'E5', 1), (6, 'F5', .5), (6.5, 'A5', .5), (7, 'D6', 1), (8, 'Bb5', 1), (9, 'A5', .5), (9.5, 'C6', .5), (10, 'Eb6', 1.8)]
    for b, n, d in SECOND: at = W + 5 * BAR + b * q; s.flute(at, n, d * q * 0.92, 0.30 if b % 3 == 0 else 0.26); s.glock(at, octv(n, 1), 0.085, 0.3); s.box(at, n, d * q, 0.24)
    for k, n in [(5, 'F4'), (6, 'E4'), (7, 'D4'), (8, 'C4')]: s.bass(W + k * BAR, BAR * 0.92, n, 0.17, 0.62, 0.10)   # (a cello over it, the second time)
    # the other bottle: F with its seventh, held; and home to B flat as he is himself again
    G = W + 9 * BAR; s.bass(G, 3.6, 'F2', 0.34, 0.85, 0.35); s.shiver(G + 0.2, 6.0, 'C4 Eb4', 0.05, 0.50, 0.45); s.glass(G + 0.3, 'A5', 2.6, 0.10)
    for at, n, v in [(0.10, 'C6', 0.30), (0.65, 'A5', 0.26), (1.25, 'F5', 0.24), (1.85, 'Eb5', 0.22), (2.55, 'F4', 0.26)]: s.box(G + at, n, 0.6, v)
    UP = G + 3.35; END = UP + 2.5; s.bass(UP - 0.1, 2.6, 'F1', 0.75, 0.9, 1.6); s.choir(UP + 0.2, 2.35, 'F3 C4', 'Eb4 A4', 0.62, 0.55)
    y = sum(rm.v_brass(NOTE(n), 2.55, 0.85, 4) for n in 'F2 C3 Eb3 A3'.split()); t = np.arange(len(y)) / mm.SR; s.put(UP, y * np.interp(t, [0, 1.2, 2.45, 2.6], [0.05, 0.30, 1.0, 0.0]), 0.50)
    for k in range(16): s.tom(END - 2.0 * (1 - k / 16) ** 1.35, 0.05 + 0.030 * k)
    s.drum(END, 0.95, True); s.drum(END + 0.012, 0.6); s.brass(END, 1.15, 'Bb1 F2 Bb2 D3 F3 Bb3', 0.85, 0.62); s.choir(END, 1.2, 'Bb3 F3', 'D4 F4 Bb4 D5', 0.85, 0.60); s.bass(END, 1.2, 'Bb1', 0.9, 0.9, 0.02); s.run(END + 0.02, 'Bb3 D4 F4 Bb4 D5 F5 Bb5', 0.05, 0.42, 0.3); s.stars(END, END + 0.9, 'F6 Bb6 D7', 5, 0.11)
    return s.done(0.62, 2.0, 0.34, 0.5)

def score3():
    """the 주인공 along the shelf; the flask from 1.55, the little one from 2.75; both shown at 4.2, and theirs from 5.5"""
    s = Score(10.9, 7303); s.bass(0.0, 2.2, 'G2', 0.24, 0.8, 0.4); s.bass(2.2, 2.0, 'C2', 0.28, 0.8, 0.3)
    for i in range(9): s.pizz(0.08 + i * 0.45, ['G3', 'D4', 'Bb3', 'D4', 'G3', 'C4', 'E4', 'Bb3', 'E4'][i], 0.26 if i % 3 else 0.32)
    for at, n, v in [(0.08, 'D6', 0.20), (0.53, 'Bb5', 0.17), (0.98, 'G5', 0.17), (1.43, 'A5', 0.20), (1.88, 'Bb5', 0.20), (2.33, 'C6', 0.24), (3.23, 'E6', 0.24), (3.68, 'G6', 0.20)]: s.box(at, n, 0.6, v); s.glock(at, octv(n, 1), 0.035)
    s.glass(2.3, 'C5', 1.9, 0.10); s.glass(3.2, 'E5', 1.2, 0.11); s.shiver(2.6, 2.8, 'G3 Bb3', 0.04, 0.34, 0.42); s.run(4.28, 'C4 E4 G4 Bb4 C5 E5 G5 Bb5', 0.140, 0.24, 0.40)
    A = 5.5; N = 0.115
    for k in range(6): s.tom(A - 0.10 * (6 - k), 0.05 + 0.03 * k)
    for i, n in enumerate('F5 A5 C6 F6'.split()): s.glock(A - (3 - i) * N, n, 0.30 if i == 3 else 0.20, 0.8); s.box(A - (3 - i) * N, n, 0.6, 0.34); s.flute(A - (3 - i) * N, n, 1.5 if i == 3 else N, 0.26)
    s.drum(A, 0.50, True); s.bass(A, 2.4, 'F2', 0.62, 0.85, 0.05); s.bass(A, 2.4, 'C3', 0.30, 0.7, 0.08); s.brass(A, 1.9, 'F2 C3 F3 A3', 0.62, 0.42); s.choir(A, 2.4, 'F3 C4', 'A4 C5 F5', 0.72, 0.56); s.run(A + 0.02, 'F4 A4 C5 F5 A5 C6 F6 A6 C7', 0.055, 0.36, 0.24); s.stars(A + 0.2, A + 2.2, 'F6 A6 C7 F7', 8, 0.11)
    for b, n, d in [(0, 'A5', 1), (1, 'C6', .5), (1.5, 'A5', .5), (2, 'F5', 1), (3, 'G5', 1), (4, 'E5', 1), (5, 'F5', 1)]: s.box(A + 1.95 + b * 0.42, n, d * 0.42, 0.30 if b % 3 == 0 else 0.24)
    for b, n in [(0, 'F3'), (3, 'C3'), (5, 'F3')]: s.pizz(A + 1.95 + b * 0.42, n, 0.30)
    s.glass(A + 4.05, 'C6', 1.0, 0.08); s.harp(A + 4.05, 'F6', 0.22, 1.2); s.bass(A + 2.2, 3.0, 'F2', 0.20, 0.8, 0.5); return s.done(0.56, 2.0, 0.36, 0.7)

# --------------------------------------------------------------------------------------------------------------------- all of it
MADE = {'vault_latch': (latch, 44100), 'vault_creak': (creak, 22050), 'vault_air': (air, 22050), 'vault_score1': (score1, 22050), 'vault_score2': (score2, 22050), 'vault_score3': (score3, 22050)}
LOOPS = ('vault_air',)
def write(name, x, sr, made):
    if made != sr: x = np.fft.irfft(np.fft.rfft(x)[:len(x) // 4 + 1], len(x) // 2) / 2.0 if name in LOOPS else signal.resample_poly(x, 1, 2)   # (round and round: through the whole turn's spectrum, so that the seam stays shut)
    if name not in LOOPS: x = x.copy(); k = 20 * sr // 44100; x[:k] *= np.sin(np.linspace(0, np.pi / 2, k)) ** 2   # (from nothing, not from a step)
    if np.abs(x).max() > 0.98: raise SystemExit('%s: too loud (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())
    return x
def main():
    want = sys.argv[1:]
    for name, (f, sr) in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        x = write(name, f(), sr, 22050 if 'score' in name else SR); y = signal.resample_poly(x, SR // sr, 1) if sr != SR else x
        print('%-13s %5.2f s  가장 큰 값 %.2f  평균 %6.1f dB  귀에 가장 크게 들리는 0.05초 %.1f dB' % (name, len(x) / sr, np.abs(x).max(), 20 * np.log10(rms(x)), loudest(y)), flush=True)

if __name__ == '__main__': main()
