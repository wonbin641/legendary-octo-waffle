#!/usr/bin/env python3
"""스테이지 5-2를 깬 뒤의 컷씬(거대한 문과 거인의 약 보관소)의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "5-2를 클리어한후 욕실
벽면의 거대한 문이 열리면서 거인의 약 보관소가 드러나는데 …"). 컷씬은 godot/scripts/giant/giant_secret.gd이고, 시각은 그 파일의
SHOTS와 LATCH·CREAK·AJAR를 따릅니다(바꾸면 여기도 고칩니다).
- vault_latch: 거대한 문의 손잡이가 내려가고 빗장이 빠지는 소리
- vault_creak: 문이 돌아가는 소리(4.6초 동안 돌다가 멎음). 삐걱임은 돌쩌귀가 붙었다 미끄러졌다 하는 소리라, 문의 빠르기를 따라갑니다
- vault_air: 보관소의 공기(6초 고리): 수백 개의 병이 희미하게 울리고, 가끔 방울이 올라옵니다
- vault_roll: 빈 병이 마룻바닥에 떨어져 굴러가다 멎는 소리(2초)
- vault_lock: 새장의 커다란 자물쇠. 열쇠가 돌고, 고리가 잠기고(0.47초), 열쇠가 빠짐
- vault_breath: 손바닥에 선 아주 작은 사람에게 들리는, 주인공의 숨
- vault_score1: 문이 열리고 보관소와 새장이 드러날 때까지(15.2초)
- vault_score2: 부인의 이야기(31.2초): 오르골 가락이 본래 부인의 것이었음. 함께 살던 집, 마지막 한 방울, 구르는 병, 거인, 도시, 자물쇠
- vault_score3: 장난감 집(14.5초): 한 마디 0.783초의 왈츠로, 두 마디마다 소파·욕조·블록. 돌아오는 약에서 부풀어 원래 크기에 닿음
- vault_score4: 주인공이 두 약을 얻음(7.7초)
- vault_score5: 부인이 작아져 손바닥으로, 귓속으로(24.6초). 새장에서 풀려난 부인이 기뻐하는 5.2초는 함께 살던 집의 왈츠. 풀리지 않은 화음으로 끝나 묻는 말로 이어짐
- guide_yes, guide_no: 그 물음의 답. 받으면 부인의 오르골로 풀리고, 받지 않으면 하프의 빈 5도
- guide_say, guide_now: 귓속의 부인이 말을 꺼낼 때(두 음)와 다급히 이를 때(빠르게 오르는 세 음). 오른쪽 귀에 앉아 있으므로 스테레오이고,
  왼쪽에는 머리를 돌아온 만큼 늦고 여리고 어둡게 담습니다
- guide_ask: 고르는 창이 뜰 때(그녀의 오르골 첫 두 음, 가운데에서)
곡은 이 게임을 위해 새로 지었습니다. 선율은 첫 컷씬에서 거인이 혼자 놀 때의 오르골(giant_box)이고, 그가 약을 마시고 그 안에서 놀았다는
이야기라 같은 선율이 이어집니다. 병을 따고 마시고 변하는 소리는 make_potion_sounds.py의 pot_*를 함께 씁니다: pot_shrink는 도의 다섯
음(바장조의 딸림화음)으로 내려와 왈츠로 이어지고(부인의 것은 4도 위, 1.335배), pot_grow는 0.891배로 느리게 틀어 내림나장조의 으뜸화음에 닿습니다.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트(guide_say와 guide_now만 스테레오)로 적습니다.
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

def low(names, d=-1): return ' '.join(octv(n, d) for n in names.split())
SECOND = [(0, 'A5', 1), (1, 'C6', .5), (1.5, 'D6', .5), (2, 'C6', 1), (3, 'Bb5', .5), (3.5, 'C6', .5), (4, 'Bb5', .5), (4.5, 'G5', .5), (5, 'E5', 1), (6, 'F5', .5), (6.5, 'A5', .5), (7, 'D6', 1), (8, 'Bb5', 1)]
HER = 15.30     # (where in the film her piece begins: while she gets up from her thimble)
def score2():
    """her story, the film's 15.30 to 46.4. The tune was hers all along: she speaks at 17.10, of him at 21.80; their home from 25.40; he drinks it all from 30.00
    (31.30, 31.70, 32.10); the bottle rolls from 32.60; the cottage bursts at 34.95, he has risen by 37.3; the wall goes at 39.55; the lock at 43.62"""
    s = Score(31.2, 7304); f = lambda film: film - HER
    s.bass(0.0, 1.9, 'C2', 0.20, 0.8, 0.6); s.glass(0.15, 'G5', 1.7, 0.08); s.run(0.92, 'C4 E4 G4 Bb4 C5 E5 G5', 0.12, 0.13, 0.24)
    q = 0.52; A = f(17.10)
    for b, n, d in TUNE[:12]: s.flute(A + b * q, octv(n, -1), d * q * 0.95, 0.34 if b % 3 == 0 else 0.28); s.box(A + b * q, n, d * q, 0.17)
    for b, n in UNDER[:9]: s.harp(A + b * q, octv(n, -1), 0.20, 1.1)
    for b, n in [(0, 'F2'), (3, 'C2'), (6, 'Bb1')]: s.bass(A + b * q, 3 * q * 0.97, n, 0.34, 0.85, 0.12)
    s.choir(A, 3 * q, 'F3 C4', 'A4', 0.16, 0.35); s.choir(A + 3 * q, 3 * q, 'E3 C4', 'G4', 0.16, 0.35); s.choir(A + 6 * q, 3 * q, 'D3 Bb3', 'F4', 0.18, 0.35)
    # he was a man as others are
    B = f(21.80); s.bass(B, 1.8, 'Bb1', 0.30, 0.85, 0.15); s.bass(B + 1.8, 1.8, 'C2', 0.32, 0.85, 0.15); s.choir(B, 1.85, 'Bb2 F3', 'D4 A4', 0.26, 0.42); s.choir(B + 1.8, 1.75, 'C3 G3', 'Bb3 E4', 0.28, 0.42)
    for k, n in enumerate('D6 A5 F5 G5 Bb5 C6'.split()): s.box(B + k * 0.6, n, 0.6, 0.27 if k % 3 == 0 else 0.22); s.harp(B + k * 0.6 + 0.3, octv(n, -1), 0.13, 1.2)
    s.run(B + 2.90, 'C4 E4 G4 C5 E5 G5 C6', 0.10, 0.14, 0.32)
    # their home
    D = f(25.40); q = 0.51
    for b, n, d in SECOND: s.flute(D + b * q, n, d * q * 0.93, 0.29 if b % 3 == 0 else 0.24); s.glock(D + b * q, n, 0.060, 0.4)
    for k, (r, c) in enumerate([('F2', 'A3 C4'), ('C2', 'Bb3 E4'), ('Bb1', 'Bb3 D4')]):
        at = D + 3 * k * q; s.bass(at, 2.7 * q, r, 0.34, 0.85, 0.05, 0.15); s.pizz(at, octv(r, 1), 0.42); s.harp(at, octv(r, 1), 0.24)
        for b in (1, 2):
            for n in c.split(): s.pizz(at + b * q, n, 0.19)
    s.choir(D, 6 * q, 'F3 C4', 'A4', 0.17, 0.38); s.choir(D + 6 * q, 3 * q, 'F3 Bb3', 'D4', 0.18, 0.38)
    # and he drinks all there is of it: her music box runs down
    G = f(30.00); s.bass(G, 2.55, 'Db2', 0.55, 0.88, 0.45); s.shiver(G, 2.50, 'F3 Ab3 B3', 0.05, 0.62, 0.55); s.glass(G + 0.5, 'B5', 2.0, 0.13)
    for at, n, v in [(0.03, 'A5', 0.26), (0.62, 'F5', 0.22), (1.34, 'Db5', 0.20), (2.16, 'B4', 0.18)]: s.box(G + at, n, 0.7, v)
    for film, n, v in [(31.30, 'Db3', 0.42), (31.70, 'C3', 0.46), (32.10, 'B2', 0.52)]: s.pizz(f(film), n, v); s.tom(f(film), 0.22)
    # the bottle rolls; a heart
    R = f(32.60); s.bass(R, 1.8, 'D2', 0.13, 0.8, 0.4); s.shiver(R + 0.1, 1.75, 'D3 Eb3', 0.02, 0.20, 0.5)
    for at, v in [(0.28, 0.24), (0.56, 0.15), (1.12, 0.32), (1.40, 0.20)]: s.drum(R + at, v, True)
    # he is a giant: the power of it, his four notes
    X = f(34.95)
    for k in range(9): s.tom(X - 0.062 * (9 - k), 0.12 + 0.055 * k)
    s.drum(X, 1.0, True); s.drum(X + 0.012, 0.7); s.brass(X, 1.0, 'D2 A2 D3 F3 A3', 1.0, 0.85); s.choir(X, 2.4, 'D3 A3', 'D4 F4 A4', 0.95, 0.70); s.bass(X, 2.3, 'D2', 1.0, 0.9, 0.03); s.shiver(X + 0.25, 3.7, 'D3 A3 Eb4', 0.22, 0.72, 0.6)
    for film, n, d in [(35.75, 'D2 D3', 0.60), (36.35, 'F2 F3', 0.55), (36.90, 'Eb2 Eb3', 0.38), (37.30, 'Ab2 Ab3', 1.55)]: s.drum(f(film), 0.85, True); s.brass(f(film), d, n, 0.92, 0.95); s.bass(f(film), d, n.split()[0], 0.9, 0.8, 0.03)
    s.choir(f(37.30), 1.6, 'D3 Ab3', 'D4 F4 B4', 0.92, 0.70); s.brass(f(37.30), 1.5, 'D3 B3', 0.72, 0.5)
    # the cities, half a step up
    Y = f(39.55)
    for k in range(7): s.tom(Y - 0.070 * (7 - k), 0.16 + 0.07 * k)
    s.drum(Y, 1.0, True); s.drum(Y + 0.012, 0.8); s.brass(Y, 0.62, 'Eb2 Bb2 Eb3 Gb3 Bb3', 1.0, 0.90); s.choir(Y, 2.35, 'Eb3 Bb3', 'Eb4 Gb4 Bb4', 0.95, 0.72); s.shiver(Y, 2.5, 'Eb3 Bb3', 0.45, 0.75, 0.6)
    for at, n, d in [(0.66, 'Gb2 Gb3', 0.60), (1.30, 'E2 E3', 0.42), (1.74, 'A2 A3', 0.80)]: s.drum(Y + at, 0.9, True); s.brass(Y + at, d, n, 0.95, 0.95); s.bass(Y + at, d, n.split()[0], 0.9, 0.8, 0.03)
    s.brass(Y + 1.74, 0.80, 'Eb3 C4', 0.75, 0.5)
    # and she behind her bars: what is left of the tune
    L = f(42.20); s.bass(L + 0.05, 4.0, 'D2', 0.20, 0.85, 0.2); s.shiver(L + 0.05, 1.5, 'D3 F3', 0.26, 0.05, 0.5); s.drum(f(43.62), 0.34, True); s.choir(f(43.75), 2.4, 'D3 A3', '', 0.16, 0.4)
    for at, n, v in [(1.98, 'A5', 0.36), (2.52, 'C6', 0.27), (2.79, 'A5', 0.25), (3.10, 'F5', 0.31), (3.74, 'D5', 0.26)]: s.box(L + at, n, 0.7, v)
    s.glass(L + 2.0, 'D5', 1.8, 0.07); return s.done(0.62, 2.0, 0.34, 0.45)

BAR = 0.783; W = 5.49
def score3():
    """the toy house, from the film's 46.41 (the drinking clip's 1.36). He drinks at 0.64, 1.02, 1.40, shrinks 2.44 to 4.64; up the steps; from 5.49 a waltz, two bars each: sofa, bath, bricks; then the other bottle, and he grows from 10.92 to 13.42"""
    s = Score(14.5, 7302)
    for b, n, d in TUNE[12:]: s.box(0.05 + (b - 9) * 0.5, n, d * 0.5, 0.42 if b == 9 else 0.33)
    for b, n in UNDER[9:]: s.box(0.05 + (b - 9) * 0.5, n, 0.5, 0.16)
    for at, n in [(0.05, 'C3'), (0.64, 'G3'), (1.02, 'E3'), (1.40, 'C3')]: s.pizz(at, n, 0.38)
    s.flute(0.05, 'G5', 0.9, 0.10); s.flute(1.05, 'A5', 0.6, 0.10)
    s.bass(1.75, 3.2, 'C2', 0.50, 0.85, 0.6); s.shiver(1.8, 2.9, 'G3 Bb3', 0.06, 0.42, 0.50); s.glass(1.95, 'E5', 2.6, 0.12); s.glass(2.3, 'Bb5', 2.3, 0.10); s.choir(2.40, 2.1, 'C3 G3', 'E4 Bb4', 0.50, 0.50)
    for k in range(6): s.tom(2.44 - 0.11 * (6 - k), 0.05 + 0.03 * k)
    for at, n, v in [(4.70, 'C5', 0.30), (4.96, 'D5', 0.34), (5.22, 'E5', 0.40)]: s.pizz(at, n, v); s.glock(at, octv(n, 2), 0.05)   # (one, two, three: a small man's steps)
    # the waltz
    bass = ['F2', 'C2', 'D2', 'C2', 'F2', 'C2']; ch = ['A3 C4', 'Bb3 E4', 'A3 F4', 'Bb3 E4', 'A3 C4', 'Bb3 E4']; q = BAR / 3
    for k in range(6):
        at = W + k * BAR; s.pizz(at, octv(bass[k], 1), 0.50); s.bass(at, 0.24, bass[k], 0.42, 0.8, 0.012, 0.25)
        for b in (1, 2):
            for n in ch[k].split(): s.pizz(at + b * q, n, 0.21 if b == 1 else 0.17)
        s.put(at + q * 1, rm.v_jingle(0.10)); s.put(at + q * 2, rm.v_jingle(0.075)); s.put(at, rm.v_frame('d', 0.22))
    for b, n, d in TUNE: at = W + b * q; s.flute(at, n, d * q * 0.92, 0.30 if b % 3 == 0 else 0.25); s.box(at, n, d * q, 0.26)   # (first the flute, the music box with it)
    for b, n, d in SECOND[:9]: at = W + 4 * BAR + b * q; s.flute(at, n, d * q * 0.92, 0.30 if b % 3 == 0 else 0.26); s.glock(at, octv(n, 1), 0.085, 0.3); s.box(at, n, d * q, 0.24)
    for k, n in [(4, 'F4'), (5, 'E4')]: s.bass(W + k * BAR, BAR * 0.92, n, 0.17, 0.62, 0.10)   # (a cello over it, the second time)
    # the other bottle: F with its seventh, held; and home to B flat as he is himself again
    G = W + 6 * BAR; s.bass(G, 1.0, 'F2', 0.34, 0.85, 0.25); s.shiver(G + 0.05, 3.2, 'C4 Eb4', 0.05, 0.50, 0.45); s.glass(G + 0.1, 'A5', 1.6, 0.10)
    for at, n, v in [(0.04, 'C6', 0.30), (0.40, 'A5', 0.26), (0.74, 'F4', 0.26)]: s.box(G + at, n, 0.6, v)
    UP = 10.92; END = UP + 2.5; s.bass(UP - 0.1, 2.6, 'F1', 0.75, 0.9, 1.6); s.choir(UP + 0.2, 2.35, 'F3 C4', 'Eb4 A4', 0.62, 0.55)
    y = sum(rm.v_brass(NOTE(n), 2.55, 0.85, 4) for n in 'F2 C3 Eb3 A3'.split()); t = np.arange(len(y)) / mm.SR; s.put(UP, y * np.interp(t, [0, 1.2, 2.45, 2.6], [0.05, 0.30, 1.0, 0.0]), 0.50)
    for k in range(16): s.tom(END - 2.0 * (1 - k / 16) ** 1.35, 0.05 + 0.030 * k)
    s.drum(END, 0.95, True); s.drum(END + 0.012, 0.6); s.brass(END, 0.95, 'Bb1 F2 Bb2 D3 F3 Bb3', 0.85, 0.62); s.choir(END, 1.0, 'Bb3 F3', 'D4 F4 Bb4 D5', 0.85, 0.60); s.bass(END, 1.0, 'Bb1', 0.9, 0.9, 0.02); s.run(END + 0.02, 'Bb3 D4 F4 Bb4 D5 F5 Bb5', 0.05, 0.42, 0.3); s.stars(END, END + 0.7, 'F6 Bb6 D7', 4, 0.11)
    return s.done(0.62, 2.0, 0.34, 0.45)

def score4():
    """the two bottles, from the film's 60.59 (the clip's 1.21): the flask from 1.10, the little one from 2.05, both shown at 3.0, and yours from 4.10"""
    s = Score(7.7, 7303); s.bass(0.0, 1.5, 'G2', 0.24, 0.8, 0.3); s.bass(1.5, 1.6, 'C2', 0.28, 0.8, 0.3)
    for i in range(7): s.pizz(0.05 + i * 0.43, ['G3', 'D4', 'Bb3', 'G3', 'C4', 'E4', 'Bb3'][i], 0.26 if i % 3 else 0.32)
    for at, n, v in [(0.05, 'D6', 0.20), (0.48, 'Bb5', 0.17), (0.80, 'A5', 0.18), (1.12, 'C6', 0.25), (1.62, 'Bb5', 0.18), (2.06, 'E6', 0.25), (2.52, 'G6', 0.20)]: s.box(at, n, 0.6, v); s.glock(at, octv(n, 1), 0.035)
    s.glass(1.1, 'C5', 1.6, 0.10); s.glass(2.05, 'E5', 1.2, 0.11); s.shiver(1.5, 2.5, 'G3 Bb3', 0.04, 0.34, 0.42); s.run(2.98, 'C4 E4 G4 Bb4 C5 E5 G5 Bb5', 0.130, 0.24, 0.40)
    A = 4.10; N = 0.115
    for k in range(6): s.tom(A - 0.10 * (6 - k), 0.05 + 0.03 * k)
    for i, n in enumerate('F5 A5 C6 F6'.split()): s.glock(A - (3 - i) * N, n, 0.30 if i == 3 else 0.20, 0.8); s.box(A - (3 - i) * N, n, 0.6, 0.34); s.flute(A - (3 - i) * N, n, 1.3 if i == 3 else N, 0.26)
    s.drum(A, 0.50, True); s.bass(A, 2.0, 'F2', 0.62, 0.85, 0.05); s.bass(A, 2.0, 'C3', 0.30, 0.7, 0.08); s.brass(A, 1.6, 'F2 C3 F3 A3', 0.62, 0.42); s.choir(A, 2.0, 'F3 C4', 'A4 C5 F5', 0.72, 0.56); s.run(A + 0.02, 'F4 A4 C5 F5 A5 C6 F6 A6 C7', 0.055, 0.36, 0.24); s.stars(A + 0.2, A + 1.8, 'F6 A6 C7 F7', 7, 0.11)
    for b, n, d in [(0, 'A5', 1), (1, 'C6', .5), (1.5, 'A5', .5), (2, 'F5', 1), (3, 'G5', 1), (4, 'E5', 1), (5, 'F5', 1)]: s.box(A + 1.50 + b * 0.33, n, d * 0.33, 0.30 if b % 3 == 0 else 0.24)
    for b, n in [(0, 'F3'), (3, 'C3'), (5, 'F3')]: s.pizz(A + 1.50 + b * 0.33, n, 0.30)
    s.bass(A + 1.8, 1.7, 'F2', 0.20, 0.8, 0.4); return s.done(0.56, 2.0, 0.36, 0.45)

TINY = 68.09    # (where in the film the last piece begins: you hand her the flask)
def score5():
    """no bigger than a fingernail, the film's 68.09 to its end at 92.08. She has the flask at 0.80, drinks at 1.74 and 2.02, shrinks 2.62 to 3.97 (pot_shrink a fourth
    up: from F to B flat); her steps from 5.34, one each 0.42; your face at 7.60; on your hand and free from 9.30 (her arms go up at 9.8, she turns at 12.3); she speaks from 14.50; in your ear from 18.40. It ends as a question does"""
    s = Score(24.6, 7305)
    for at, n in [(0.05, 'C3'), (0.45, 'G3'), (0.85, 'Bb3'), (1.25, 'C3'), (1.74, 'E3'), (2.02, 'F2')]: s.pizz(at, n, 0.36)
    for at, n, v in [(0.05, 'G5', 0.26), (0.45, 'A5', 0.23), (0.85, 'Bb5', 0.30), (1.74, 'C6', 0.24), (2.02, 'E6', 0.24)]: s.box(at, n, 0.6, v); s.glock(at, octv(n, 1), 0.030)
    s.bass(2.35, 2.55, 'F2', 0.44, 0.85, 0.35); s.shiver(2.4, 2.4, 'C4 Eb4', 0.05, 0.38, 0.45); s.glass(2.55, 'A5', 2.0, 0.11); s.glass(2.8, 'Eb6', 1.8, 0.08); s.choir(2.6, 2.0, 'F3 C4', 'A4 Eb5', 0.34, 0.45)
    # the steps of someone a hundredth as tall as you
    O = 5.0; s.bass(O, 2.5, 'Bb1', 0.20, 0.8, 0.2)
    for k, (n, p) in enumerate(zip('F6 D6 F6 G6 F6 D6 Eb6'.split(), 'Bb3 F4 D4 Bb3 F4 D4 A3'.split())): at = O - 0.08 + 0.42 * k; (s.glock(at, n, 0.17, 0.35), s.box(at, n, 0.3, 0.20), s.pizz(at, p, 0.24)) if k else None; s.glock(at + 0.21, octv(p, 2), 0.045, 0.25)
    # your face, as big as a house
    Q = 7.6; s.bass(Q - 0.15, 1.85, 'Eb2', 0.55, 0.9, 0.45); s.bass(Q - 0.15, 1.85, 'Bb2', 0.30, 0.8, 0.5); s.choir(Q - 0.1, 1.85, 'Eb3 Bb3', 'G4 D5 F5', 0.46, 0.60); s.run(Q + 0.02, 'Eb4 G4 Bb4 D5 F5 G5 Bb5 D6 F6', 0.075, 0.18, 0.30); s.glass(Q + 0.1, 'D6', 1.6, 0.10)
    # free, for the first time in years: the waltz of their home, a fourth up, four bars of it, and she turns in it
    F = 9.3; q = 5.2 / 12; s.run(F - 0.30, 'F4 Bb4 D5 F5 Bb5', 0.07, 0.12, 0.30)
    for b, n, d in [(0, 'D6', 1), (1, 'F6', .5), (1.5, 'G6', .5), (2, 'F6', 1), (3, 'Eb6', .5), (3.5, 'F6', .5), (4, 'Eb6', .5), (4.5, 'C6', .5), (5, 'A5', 1), (6, 'Bb5', .5), (6.5, 'D6', .5), (7, 'G6', 1), (8, 'Eb6', 1), (9, 'D6', .5), (9.5, 'C6', .5), (10, 'Bb5', .5), (10.5, 'A5', .5), (11, 'C6', 1)]:
        s.flute(F + b * q, n, d * q * 0.92, 0.27 if b % 3 == 0 else 0.22); s.glock(F + b * q, n, 0.075, 0.35); s.box(F + b * q, octv(n, -1), d * q, 0.20)
    for k, (r, c) in enumerate([('Bb1', 'D4 F4'), ('F2', 'C4 Eb4'), ('Eb2', 'Bb3 G4'), ('F2', 'C4 Eb4 A4')]):
        at = F + 3 * k * q; s.pizz(at, octv(r, 1), 0.46); s.bass(at, 2.6 * q, r, 0.36, 0.85, 0.04, 0.15); s.harp(at, octv(r, 1), 0.24); s.put(at, rm.v_frame('d', 0.17))
        for b in (1, 2):
            for n in c.split(): s.pizz(at + b * q, n, 0.19 if b == 1 else 0.16)
            s.put(at + b * q, rm.v_jingle(0.075 if b == 1 else 0.055))
    s.choir(F, 3 * q, 'Bb3 F4', 'D5', 0.22, 0.44); s.choir(F + 3 * q, 3 * q, 'A3 F4', 'C5', 0.22, 0.42); s.choir(F + 6 * q, 3 * q, 'Bb3 G4', 'Eb5', 0.28, 0.48); s.choir(F + 9 * q, 3 * q, 'A3 F4', 'Eb5', 0.20, 0.38)
    s.run(F + 2.60, 'Eb4 G4 Bb4 D5 Eb5 G5 Bb5 D6 Eb6', 0.050, 0.16, 0.32); s.stars(F + 0.45, F + 1.7, 'F6 Bb6 D7', 5, 0.10); s.stars(F + 2.9, F + 4.5, 'G6 Bb6 D7', 6, 0.10)
    # her tune, a fourth up: on your palm
    P = 14.5; q = 0.433; HERS = [(0, 'D5', 1), (1, 'F5', .5), (1.5, 'D5', .5), (2, 'Bb4', 1), (3, 'C5', 1), (4, 'Eb5', .5), (4.5, 'C5', .5), (5, 'A4', 1), (6, 'Bb4', .5), (6.5, 'C5', .5), (7, 'D5', 1), (8, 'G4', 1)]
    for b, n, d in HERS: s.flute(P + b * q, n, d * q * 0.95, 0.34 if b % 3 == 0 else 0.28); s.box(P + b * q, octv(n, 1), d * q, 0.22)
    for b, n in enumerate('Bb3 F4 D4 A3 F4 Eb4 G3 Bb3 Eb4'.split()): s.harp(P + b * q, n, 0.22, 1.1)
    for b, n in [(0, 'Bb1'), (3, 'F2'), (6, 'Eb2')]: s.bass(P + b * q, 3 * q * 0.97, n, 0.36, 0.85, 0.12)
    s.choir(P, 3 * q, 'Bb2 F3', 'D4', 0.18, 0.4); s.choir(P + 3 * q, 3 * q, 'A2 F3', 'C4', 0.18, 0.4); s.choir(P + 6 * q, 3 * q, 'G2 Eb3', 'Bb3', 0.20, 0.4)
    # in your ear: near, and quiet
    E = 18.4; s.bass(E, 1.9, 'C2', 0.32, 0.85, 0.25); s.bass(E + 1.9, 3.6, 'F2', 0.32, 0.85, 0.25); s.choir(E, 1.95, 'G3 C4', 'Eb4 Bb4', 0.22, 0.45); s.choir(E + 1.9, 2.9, 'F3 C4', 'Eb4 Bb4', 0.22, 0.45)
    for at, n, v in [(0.05, 'F5', 0.30), (0.50, 'G5', 0.24), (0.95, 'Bb5', 0.27), (1.90, 'A5', 0.26), (2.35, 'C6', 0.25), (2.80, 'Bb5', 0.25), (3.60, 'C6', 0.27), (4.15, 'F6', 0.23)]: s.box(E + at, n, 0.7, v); s.harp(E + at, octv(n, -1), 0.12, 1.3)
    s.run(E + 3.55, 'F3 C4 Eb4 G4 Bb4 C5', 0.09, 0.16, 0.24, 2.0); s.glass(E + 3.7, 'Bb5', 2.0, 0.09); s.glass(E + 4.1, 'F6', 1.7, 0.06); return s.done(0.50, 2.2, 0.36, 0.7)
def answer(yes):
    """the question answered: with her, home to B flat, her music box; alone, an open fifth, and the way is yours"""
    s = Score(2.3, 7306 + yes)
    if yes:
        for i, n in enumerate('F5 Bb5 D6 F6'.split()): s.box(0.02 + 0.13 * i, n, 0.7, 0.30 + 0.02 * i); s.glock(0.02 + 0.13 * i, octv(n, 1), 0.05, 0.5)
        s.harp(0.41, 'Bb3', 0.30, 1.6); s.harp(0.41, 'D4', 0.22, 1.6); s.harp(0.41, 'F4', 0.22, 1.6); s.bass(0.41, 1.4, 'Bb1', 0.34, 0.8, 0.08); s.choir(0.41, 1.4, 'Bb2 F3', 'D4', 0.22, 0.4); s.glass(0.45, 'D6', 1.5, 0.07)
    else:
        for i, n in enumerate('F4 Bb4 F5'.split()): s.harp(0.02 + 0.16 * i, n, 0.34, 1.6)
        s.bass(0.10, 1.7, 'Bb1', 0.36, 0.85, 0.15); s.bass(0.10, 1.7, 'F2', 0.24, 0.8, 0.2); s.drum(0.34, 0.16, True); s.glass(0.35, 'F5', 1.5, 0.06)
    return s.done(0.42, 2.0, 0.36, 0.6)

# ------------------------------------------------------------------------------------------------------------ in your ear
def beside(x, sr=22050):
    """from your right ear: whole there; in the left one what comes round your head, later, fainter and darker"""
    n = len(x) + int(0.02 * sr); r = np.zeros(n); r[:len(x)] = x; far = signal.sosfilt(signal.butter(1, 1500, 'low', fs=sr, output='sos'), r); k = int(round(0.00062 * sr)); l = np.zeros(n); l[k:] = far[:-k] * 0.42
    return np.stack([l, r], 1)
def voice(notes, step, dur, seed, peak, bright):
    """little struck glasses, one after another, each a shade louder: heard at once, and gone before she is through her first word"""
    sr = 22050; rng = gen(seed); x = np.zeros(int(dur * sr))
    for i, n in enumerate(notes.split()):
        at = int((0.003 + step * i) * sr); m = len(x) - at; t = np.arange(m) / sr; f = NOTE(n) if callable(NOTE) else NOTE[n]; y = np.zeros(m)
        for k, tau, g in [(1.0, 0.150, 1.0), (2.0, 0.080, 0.22), (2.756, 0.045, 0.34 * bright), (5.404, 0.018, 0.22 * bright)]: y += g * np.exp(-t / tau) * np.sin(TAU * f * k * t + rng.uniform(0, 0.4))
        x[at:] += y * np.minimum(1.0, t / 0.0025) * (0.78 + 0.22 * i / max(1, len(notes.split()) - 1))
    for d, g in [(0.011, 0.16), (0.019, 0.12), (0.031, 0.08)]: k = int(d * sr); x[k:] += g * x[:-k]
    k = int(0.12 * sr); x[-k:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, k)); return x / np.abs(x).max() * peak
def say_(): return beside(voice('F5 C6', 0.095, 0.50, 7311, 0.42, 0.55))
def now_(): return beside(voice('Bb5 D6 F6', 0.062, 0.46, 7312, 0.60, 1.0))
def ask_():
    s = Score(1.9, 7313); s.box(0.01, 'A5', 0.6, 0.32); s.box(0.27, 'C6', 0.9, 0.34); s.glass(0.01, 'F5', 1.0, 0.025); s.glass(0.27, 'C5', 1.0, 0.025); s.harp(0.01, 'F4', 0.20, 1.2); s.harp(0.27, 'Bb3', 0.18, 1.2)
    return s.done(0.34, 1.6, 0.30, 0.5)

# ------------------------------------------------------------------------------------------------------------ her story's things
def roll():
    """the empty bottle: out of his hand on to the boards (it hops at 0.02, comes down at 0.30), and rolls, slower and slower, till it rocks to rest at 1.5"""
    rng = gen(7230); n = int(2.0 * SR); x = np.zeros(n); t = T(n); u = np.clip((t - 0.18) / 1.35, 0, 1); v = np.where((t > 0.30) & (t < 1.53), 1.2 * (1 - u) ** 1.2, 0.0)
    def clink(at, g, k=1.0):
        m = int(0.5 * SR); add(x, modes(m, np.array([1730, 2890, 4310, 6120, 8240]) * k, np.array([0.090, 0.075, 0.050, 0.030, 0.018]), [1.0, 0.8, 0.55, 0.32, 0.2], rng) * 0.34, at, g); add(x, modes(int(0.2 * SR), [172, 301, 487, 760], [0.030, 0.026, 0.018, 0.012], [1.0, 0.8, 0.5, 0.3], rng) * 0.6, at, g); add(x, noise(rng, int(0.02 * SR), 900, 7000, 0.002) * 0.4, at, g)
    clink(0.02, 0.62); clink(0.30, 1.0, 0.985); clink(0.375, 0.30, 1.01)
    turns = np.cumsum(v) / SR * 0.36 / 0.217; hit = np.flatnonzero(np.diff(np.floor(turns * 2.0 + 0.3)) > 0)   # (its seam, twice a turn)
    for i in hit: clink(i / SR, 0.10 + 0.12 * v[i], 0.97)
    lo = band(rng.standard_normal(n), 130, 620); hi = band(rng.standard_normal(n), 1500, 3400); x += lo / rms(lo) * 0.060 * v ** 1.2 * (1 + 0.5 * np.sin(TAU * turns)) + hi / rms(hi) * 0.016 * v ** 1.2 * (1 + 0.6 * np.sin(TAU * turns + 1.0))
    for at, g in [(1.56, 0.12), (1.70, 0.08), (1.80, 0.05)]: clink(at, g, 1.02)
    return level(finish(place(rng, x, [(0.007, 0.35), (0.013, 0.28), (0.021, 0.20)], 0.5, 140, 5200, 0.22, 0.01), 0.3), -21.0)
def padlock():
    """a padlock as big as a chest: the key goes round in its wards (from the start), the bow drops home (0.47), the key is drawn out and the ring of it falls to; the lock swings against its bars"""
    rng = gen(7240); x = secs(2.4)
    def iron(at, g, k=1.0, dull=1.0):
        m = int(0.9 * SR); add(x, modes(m, np.array([204, 337, 561, 878, 1312, 2045, 3120]) * k, np.array([0.150, 0.170, 0.130, 0.100, 0.070, 0.045, 0.026]) * dull, [0.8, 1.0, 0.85, 0.6, 0.45, 0.3, 0.2], rng) * 0.40, at, g); add(x, noise(rng, int(0.05 * SR), 900, 7500, 0.0035) * 0.5, at, g)
    for at, g in [(0.02, 0.10), (0.13, 0.13), (0.23, 0.12), (0.33, 0.17), (0.40, 0.15)]: iron(at, g, 1.9, 0.25)
    iron(0.47, 1.0); add(x, sub(int(0.6 * SR), 104, 52, 0.03, 0.12) * 0.8, 0.47); iron(0.505, 0.42, 1.08, 0.7)
    s = band(rng.standard_normal(int(0.55 * SR)), 1700, 5200); e = T(len(s)); add(x, s / rms(s) * 0.030 * np.sin(np.pi * e / e[-1]) ** 1.2 * (0.5 + 0.5 * np.sign(np.sin(TAU * 31 * e))), 0.82)
    for at, g in [(1.36, 0.22), (1.44, 0.13), (1.51, 0.08)]: iron(at, g, 2.6, 0.5)
    for at, g in [(1.02, 0.16), (1.62, 0.10), (2.0, 0.05)]: iron(at, g, 0.92, 0.8)
    return level(finish(place(rng, x, [(0.043, 0.30), (0.077, 0.26), (0.118, 0.20)], 1.5, 120, 4600, 0.24, 0.03), 0.5), -18.5)
def breath():
    """someone breathing out, as it is to one who stands in the palm of their hand: a wind"""
    rng = gen(7250); n = int(2.0 * SR); t = T(n); e = np.interp(t, [0, 0.35, 0.75, 1.5, 2.0], [0.0, 0.8, 1.0, 0.25, 0.0]) ** 1.4; x = np.zeros(n)
    for lo, hi, g in [(60, 240, 0.9), (240, 700, 1.0), (700, 1900, 0.42)]: b = band(rng.standard_normal(n), lo, hi); w = band(rng.standard_normal(n), 0, 6, 1); x += b / rms(b) * g * np.clip(1 + 0.35 * w / rms(w), 0.2, None)
    return level(finish(x * e * 0.2, 0.3), -27.0)

# --------------------------------------------------------------------------------------------------------------------- all of it
MADE = {'vault_latch': (latch, 44100), 'vault_creak': (creak, 22050), 'vault_air': (air, 22050), 'vault_roll': (roll, 44100), 'vault_lock': (padlock, 44100), 'vault_breath': (breath, 22050), 'vault_score1': (score1, 22050), 'vault_score2': (score2, 22050), 'vault_score3': (score3, 22050), 'vault_score4': (score4, 22050), 'vault_score5': (score5, 22050),
    'guide_yes': (lambda: answer(1), 22050), 'guide_no': (lambda: answer(0), 22050), 'guide_say': (say_, 22050), 'guide_now': (now_, 22050), 'guide_ask': (ask_, 22050)}
LOOPS = ('vault_air',)
def write(name, x, sr, made):
    if made != sr: x = np.fft.irfft(np.fft.rfft(x)[:len(x) // 4 + 1], len(x) // 2) / 2.0 if name in LOOPS else signal.resample_poly(x, 1, 2)   # (round and round: through the whole turn's spectrum, so that the seam stays shut)
    if name not in LOOPS: x = x.copy(); k = 20 * sr // 44100; x[:k] = (x[:k].T * np.sin(np.linspace(0, np.pi / 2, k)) ** 2).T   # (from nothing, not from a step)
    if np.abs(x).max() > 0.98: raise SystemExit('%s: too loud (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w: w.setnchannels(x.ndim); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())
    return x
def main():
    want = sys.argv[1:]
    for name, (f, sr) in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        x = write(name, f(), sr, 22050 if 'score' in name or 'guide' in name else SR); x = x[:, -1] if x.ndim > 1 else x; y = signal.resample_poly(x, SR // sr, 1) if sr != SR else x   # (of the two sides: the right)
        print('%-13s %5.2f s  가장 큰 값 %.2f  평균 %6.1f dB  귀에 가장 크게 들리는 0.05초 %.1f dB' % (name, len(x) / sr, np.abs(x).max(), 20 * np.log10(rms(x)), loudest(y)), flush=True)

if __name__ == '__main__': main()
