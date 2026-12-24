#!/usr/bin/env python3
"""최종장1(강릉 공군 기지)의 음악 "마지막 하늘"을 만듭니다 ((다음 버전)). 라단조, 1분에 126박, 직접 지은 가락입니다.
- godot/music/f1_low.ogg, f1_mid.ogg, f1_high.ogg: 싸움의 음악. 24마디(45.7초)짜리 고리 하나를 세 층으로 나눈 것이라 함께 돌리고 게임이 층의
  크기만 바꿉니다(scripts/final/finalmusic.gd). low 낮은 현의 달리는 음형과 멀리서 치는 북(파도와 파도 사이에도 들림), mid 잘게 끊는 현과 행진
  작은북, high 호른·트롬본·트럼펫의 가락과 심벌. 드론이 몰릴수록, 기지가 위태로울수록 위의 층이 올라옵니다.
- godot/music/f1_film.ogg: 첫 영상 30초. 영상의 장면이 바뀌는 때(CUTS, finalfilm.gd와 같은 숫자)에 맞춰 지었습니다: 새벽의 호른 독주, 항적이 보이면 떨리는
  현과 시계 소리, 적기가 넘어오면 금관이 부풀고, 폭탄이 떨어지는 동안 큰북과 금관의 외침, 바로 옆에 떨어지면 뚝 그치고(귀울림은 효과음), 자리에
  앉으면 싸움의 음형이 낮게 시작해 싸움의 첫 박으로 이어집니다.
- godot/music/f1_won.ogg, f1_lost.ogg: 지켜 냈을 때와 무너졌을 때.
악기는 여왕벌의 음악 도구(tools/make_queen_music.py)의 현·금관·북·심벌·연주회장 울림을 그대로 쓰고, 작은북과 짧게 끊는 현만 여기서 만듭니다. 난수는
정해져 있어 돌릴 때마다 같은 소리가 나옵니다.
  python3 tools/airbase/music.py [low mid high | film | won | lost]     (AIRBASE_MUSIC: 들어 볼 다른 폴더에, .wav도 남김)
싸움의 세 층은 크기를 함께 맞춰야 해서 늘 함께 만듭니다(low를 적어도 셋 다). 필요한 것: numpy, scipy, ffmpeg(libvorbis)."""
import importlib.util
import os
import subprocess
import sys
import wave
from multiprocessing import Pool
import numpy as np
from scipy import signal

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('queen_music', os.path.join(HERE, '..', 'make_queen_music.py'))
Q = importlib.util.module_from_spec(_s)
_s.loader.exec_module(Q)
SR, TAU = Q.SR, Q.TAU
OUT = os.environ.get('AIRBASE_MUSIC') or os.path.join(HERE, '..', '..', 'godot', 'music')
BPM, BARS = 126.0, 24
BEAT = 60.0 / BPM
BAR = 4 * BEAT
LOOP = BARS * BAR                                   # 45.714 s
TAIL = 5.0

# 화음: 마디마다 (베이스, 가운데 성부들)
CHORDS = {'Dm': ('D2', 'A3 D4 F4'), 'Bb': ('Bb1', 'Bb3 D4 F4'), 'Gm': ('G1', 'Bb3 D4 G4'), 'A': ('A1', 'A3 C#4 E4'), 'F': ('F1', 'A3 C4 F4'), 'C': ('C2', 'G3 C4 E4'),
          'Dm/C': ('C2', 'A3 D4 F4'), 'F/A': ('A1', 'A3 C4 F4'), 'A4': ('A1', 'A3 D4 E4')}
SONG = 'Dm Dm Bb Bb Gm Gm A A  Dm F C Gm Bb F Gm A  Dm Dm/C Bb F/A Gm Bb A4 A'.split()
TUNE = """D4 1.5 F4 .5 A4 2 | G4 1 F4 1 E4 1 D4 1 | F4 1.5 D4 .5 Bb4 2 | A4 1.5 G4 .5 F4 2 | G4 1.5 Bb4 .5 D5 2 | C5 1 Bb4 1 A4 1 G4 1 | A4 1.5 G4 .5 E4 1 C#4 1 | E4 3 A4 1
| D5 2 A4 1 D5 1 | C5 1.5 Bb4 .5 A4 2 | G4 1 C5 1 E5 2 | D5 1.5 C5 .5 Bb4 2 | D5 2 F5 2 | E5 1 C5 1 A4 2 | Bb4 1 D5 1 G5 1.5 F5 .5 | E5 2 C#5 2
| F5 1.5 E5 .5 D5 2 | A4 1 D5 1 E5 1 F5 1 | G5 1.5 F5 .5 D5 2 | C5 1 F5 1 A5 2 | Bb5 1.5 A5 .5 G5 1 D5 1 | F5 1 G5 1 F5 1 D5 1 | E5 1 D5 1 E5 1 G5 1 | E5 2.5 C#5 .5 A4 1"""


def midi(s):
    """음 이름(내림표는 b)"""
    n = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}[s[0]]
    for c in s[1:]:
        n += {'#': 1, 'b': -1}.get(c, 0)
    return n + 12 * (int(s[-1]) + 1)


def hz(s):
    return 440.0 * 2.0 ** (((midi(s) if isinstance(s, str) else s) - 69) / 12.0)


def tune():
    """가락: [(박, 길이, 음)]"""
    out, at = [], 0.0
    w = TUNE.replace('|', ' ').split()
    for m, d in zip(w[::2], w[1::2]):
        out.append((at, float(d), m))
        at += float(d)
    assert at == BARS * 4, at
    return out


# ------------------------------------------------------------------------------------------------ 악기
def snare(rng, vel, length=0.17):
    """행진 작은북: 가죽의 짧은 '탁'과 밑의 쇠줄"""
    n = int(0.34 * SR)
    t = np.arange(n) / SR
    y = 0.8 * np.sin(TAU * 196 * t + 0.4) * np.exp(-t / 0.030) + 0.45 * np.sin(TAU * 331 * t) * np.exp(-t / 0.018)
    y += 0.95 * Q.noise(rng, n, 1100, 9500) * 0.45 * np.exp(-t / (length * (0.35 + 0.5 * vel))) * np.clip(t / 0.0012, 0, 1)
    y += 0.6 * Q.noise(rng, n, 400, 1800) * 0.4 * np.exp(-t / 0.012)
    return y * vel ** 1.2


def tick(rng, vel):
    """작은북 테두리를 치는 소리(시계처럼)"""
    n = int(0.07 * SR)
    t = np.arange(n) / SR
    return vel * (np.sin(TAU * 1720 * t) * np.exp(-t / 0.006) + 0.6 * np.sin(TAU * 2890 * t) * np.exp(-t / 0.004) + 0.35 * Q.noise(rng, n, 1500, 8000) * np.exp(-t / 0.0025))


_short = {}


def short(rng, m, vel, body, seats, dur=0.17, tilt=0.95, top=7500):
    """현을 짧게 끊어 켬(같은 음은 셋을 만들어 돌려 씀)"""
    key = (m, round(vel, 1), dur, len(seats))
    bank = _short.setdefault(key, [])
    if len(bank) < 3:
        n = int((dur + 0.20) * SR)
        t = np.arange(n) / SR
        a = np.clip(t / 0.010, 0, 1) * np.where(t < dur, 1 - 0.45 * t / dur, 0.55 * np.exp(-(t - dur) / 0.035))
        L = []
        for pan, y in Q.bowed(rng, n, np.full(n, hz(m)), a, seats, tilt, top * (0.55 + 0.6 * vel), (5.0, 0.0), 0.05, 6.0):
            k = int(0.03 * SR)
            y[:k] += Q.noise(rng, k, 900, 7000) * np.exp(-np.arange(k) / (0.006 * SR)) * 0.55 * vel          # 활이 줄을 무는 소리
            L.append((pan, Q.shape(y, body) * vel))
        bank.append(L)
        return L
    return bank[rng.integers(3)]


def drum(rng, d, at, f, g, tau=0.40, hard=0.7, pan=0.0, wet=0.5, sec=1.7):
    d.put(Q.skin(rng, f * rng.uniform(0.985, 1.015), sec, tau, hard), at, pan, g, wet)


def held(rng, d, m, a, b, g, seats, kind='string', rise=0.08, rel=0.25, wet=0.45, shake=0.0, bright=1.0, body=None):
    """a초에서 b초까지 한 음을 끎(크기 g: 수나 [(때, 크기)])"""
    n = int((b - a + rel * 3) * SR)
    t = np.arange(n) / SR
    env = np.clip(t / rise, 0, 1) * np.where(t < b - a, 1.0, np.exp(-(t - (b - a)) / rel))
    if not np.isscalar(g):
        env = env * np.interp(t + a, [p[0] for p in g], [p[1] for p in g])
        top = max(p[1] for p in g)
        env, g = env / max(top, 1e-6), top
    f = np.full(n, hz(m))
    if kind == 'string':
        for pan, y in Q.bowed(rng, n, f, env, seats, 0.98, 8500, (5.5, 9.0), 0.035, 6.0, shake):
            d.put(Q.shape(y, body or (Q.VIOLIN if midi(m) > 57 else Q.CELLO)), a, pan, g, wet)
    else:
        for pan, y in Q.brass(rng, n, f, env, seats, bright):
            d.put(y, a, pan, g, wet)


def sung(rng, d, notes, g, seats, kind, octave=0, bright=1.0, wet=0.5, slur=0.03, seconds=None, swell=None, t0=0.0, tempo=1.0):
    """가락 한 줄을 이어 연주함: notes [(박, 길이, 음)]"""
    end = max(a + b for a, b, _ in notes) * BEAT * tempo
    n = int((seconds or (end + 0.9)) * SR)
    pts, lev = [], [(0.0, 0.0)]
    for i, (a, b, m) in enumerate(notes):
        s, e = a * BEAT * tempo + 0.002, (a + b) * BEAT * tempo
        f = np.log2(hz(midi(m) + 12 * octave))
        if pts:
            pts.append((s - slur * 0.5, pts[-1][1]))
        pts += [(s + slur * 0.5, f), (e - slur, f)]
        lev += [(s, lev[-1][1] * 0.55 if i else 0.0), (s + 0.045, 1.0), (s + 0.6 * (e - s), 0.86), (e - 0.05, 0.72)]
    lev.append((end + 0.35, 0.0))
    f = 2.0 ** Q.line(n, pts, 0.012)
    a = Q.line(n, lev, 0.02)
    if swell is not None:
        a = a * Q.line(n, swell, 0.05)
    who = Q.brass(rng, n, f, a, seats, bright) if kind == 'brass' else Q.bowed(rng, n, f, a, seats, 0.95, 9000, (5.6, 12.0), 0.03, 6.0)
    for pan, y in who:
        d.put(y if kind == 'brass' else Q.shape(y, Q.VIOLIN), t0, pan, g, wet)


def sway(rng, k=1.0):
    return rng.normal(0, 0.0035) * k                                            # 사람이 연주한 만큼 조금씩 어긋남


# ------------------------------------------------------------------------------------------------ 싸움의 세 층
def ostinato(i, chord, dense):
    """i마디의 음형: 여덟분음표 3+3+2에 센박. [(16분음표 자리, 음(midi), 세기)]"""
    root = midi(CHORDS[chord][0]) + (12 if midi(CHORDS[chord][0]) < 34 else 0)
    third = 4 if chord in ('Bb', 'A', 'F', 'C') else (0 if chord in ('A4', 'F/A', 'Dm/C') else 3)
    p = [0, 0, 7, 0, 0, third if third else 7, 7, 5 if i % 2 else 3 if third == 3 else 7]
    out = []
    for k in range(8):
        v = 1.0 if k in (0, 3, 6) else 0.66
        out.append((2 * k, root + p[k], v))
        if dense and k in (2, 5, 7):
            out.append((2 * k + 1, root + p[k], 0.55))
    return out


def low():
    rng = np.random.default_rng(8101)
    d = Q.Desk(LOOP + TAIL)
    cello, bass = [0.22, 0.34, 0.46, 0.58], [0.5, 0.66]
    for i, c in enumerate(SONG):
        at = i * BAR
        for s, m, v in ostinato(i, c, i % 8 >= 4):
            w = at + s * BEAT / 4 + sway(rng)
            for pan, y in short(rng, m, 0.8 * v, Q.CELLO, cello, 0.15, 0.92, 5200):
                d.put(y, max(0, w), pan, 0.170, 0.30)
            if s % 4 == 0 or v == 1.0:
                for pan, y in short(rng, m - 12, 0.7 * v, Q.CELLO, bass, 0.20, 1.05, 3200):
                    d.put(y, max(0, w), pan, 0.115, 0.25)
        root = CHORDS[c][0]
        held(rng, d, root, at, at + BAR, 0.050, [0.4, 0.55, 0.65], 'string', 0.12, 0.2, 0.35)
        n = int((BAR + 0.1) * SR)                                                 # 맨 밑을 받치는 낮은 소리(1박마다 가라앉았다 오름)
        t = np.arange(n) / SR
        f = hz(midi(root) + (12 if midi(root) < 31 else 0))
        d.put(np.sin(TAU * f * t) * np.clip(t / 0.03, 0, 1) * np.clip((BAR + 0.09 - t) / 0.06, 0, 1) * (0.62 + 0.38 * np.abs(np.sin(np.pi * t / BEAT)) ** 0.6), at, 0.0, 0.040, 0.0)
        for s, g in ((0, 0.25), (6, 0.13), (12, 0.16)) if i % 2 == 0 else ((0, 0.21), (6, 0.12), (10, 0.10), (14, 0.14)):   # 멀리서 치는 큰북
            drum(rng, d, max(0, at + s * BEAT / 4 + sway(rng)), 58 if s == 0 else 71, g, 0.36, 0.5, 0.08, 0.75)
        for k in range(8):
            d.put(tick(rng, 0.9 if k % 2 == 0 else 0.45), max(0, at + k * BEAT / 2 + sway(rng)), -0.35, 0.050, 0.35)
    return d.out(rng, 2.0, 1.2, 8000.0)


def mid():
    rng = np.random.default_rng(8102)
    d = Q.Desk(LOOP + TAIL)
    violas, violins = [0.02, 0.14, 0.26, 0.36], [-0.70, -0.58, -0.46, -0.34, -0.22]
    for i, c in enumerate(SONG):
        at = i * BAR
        up = [midi(m) for m in CHORDS[c][1].split()]
        hi = up + [up[0] + 12]
        run = [0, 2, 1, 2, 0, 2, 1, 2, 3, 2, 1, 2, 3, 2, 1, 2]
        for s in range(16):                                                      # 열여섯 음으로 잘게 달림
            v = 1.0 if s in (0, 6, 12) else (0.72 if s % 2 == 0 else 0.52)
            w = max(0, at + s * BEAT / 4 + sway(rng))
            for pan, y in short(rng, hi[run[s]] if i % 8 < 4 else hi[run[(s + 2) % 16]], 0.85 * v, Q.VIOLIN, violas, 0.085, 0.95, 8000):
                d.put(y, w, pan, 0.140, 0.30)
            if i >= 8 and (s % 2 == 0 or i % 8 >= 6):
                for pan, y in short(rng, hi[run[s]] + 12, 0.8 * v, Q.VIOLIN, violins, 0.080, 0.92, 9500):
                    d.put(y, w, pan, 0.100, 0.34)
        beat = [(0, 0.95), (3, 0.35), (4, 0.62), (6, 0.80), (7, 0.32), (10, 0.45), (11, 0.35), (12, 0.98), (14, 0.42), (15, 0.40)]      # 행진 작은북
        if i % 4 == 3:
            beat = [(0, 0.95), (3, 0.35), (4, 0.62), (6, 0.80)] + [(8 + 0.5 * k, 0.22 + 0.62 * (k / 15.0) ** 1.4) for k in range(16)]
        for s, v in beat:
            d.put(snare(rng, v * rng.uniform(0.92, 1.05)), max(0, at + s * BEAT / 4 + sway(rng)), -0.12, 0.105, 0.42)
        for s, f, g in ((0, 64, 0.50), (3, 88, 0.20), (6, 74, 0.38), (12, 64, 0.44), (14, 88, 0.24)) if i % 4 != 3 else ((0, 64, 0.50), (6, 74, 0.38), (8, 88, 0.26), (10, 88, 0.30), (12, 74, 0.40), (13, 74, 0.34), (14, 64, 0.46), (15, 64, 0.42)):
            drum(rng, d, max(0, at + s * BEAT / 4 + sway(rng)), f, 0.34 * g, 0.24, 0.95, 0.3 if f > 80 else -0.05, 0.5, 1.2)
    return d.out(rng, 1.8, 1.2, 9000.0)


def high():
    rng = np.random.default_rng(8103)
    d = Q.Desk(LOOP + TAIL)
    notes = tune()
    sung(rng, d, notes, 0.120, [0.10, 0.22, 0.34, 0.46], 'brass', 0, 0.95, 0.55)                                    # 호른
    first, second = [q for q in notes if q[0] < 32], [q for q in notes if q[0] >= 32]
    sung(rng, d, [(a - 32, b, m) for a, b, m in second], 0.060, [-0.10, 0.02], 'brass', 0, 1.35, 0.45, t0=8 * BAR)       # 트럼펫: 둘째 악절부터
    sung(rng, d, first, 0.030, [-0.62, -0.5, -0.4, -0.3], 'string', 1, 1.0, 0.5)                                 # 바이올린: 한 옥타브 위
    sung(rng, d, [(a - 32, b, m) for a, b, m in second], 0.046, [-0.70, -0.60, -0.50, -0.40, -0.30], 'string', 0, 1.0, 0.5, t0=8 * BAR)
    for i, c in enumerate(SONG):
        at = i * BAR
        root = CHORDS[c][0]
        up = CHORDS[c][1].split()
        r = midi(root) + (12 if midi(root) < 34 else 0)
        for a, b, g in ((0.0, 1.35, 1.0), (1.5, 2.85, 0.86), (3.0, 3.9, 0.95)):                          # 트롬본: 3+3+2로 짧게 외침
            held(rng, d, r, at + a * BEAT, at + b * BEAT, 0.070 * g, [0.42, 0.58], 'brass', 0.018, 0.07, 0.45, bright=1.05)
            held(rng, d, r + 7 if c != 'F/A' else r + 8, at + a * BEAT, at + b * BEAT, 0.040 * g, [0.5], 'brass', 0.018, 0.07, 0.45, bright=1.0)
        for m, s in zip(up, ([-0.2, 0.3], [0.05, 0.4], [-0.35, 0.2])):
            held(rng, d, m, at, at + BAR - 0.03, 0.022, s, 'string', 0.05, 0.12, 0.5, 0.55)
        drum(rng, d, max(0, at + sway(rng)), hz(r) if hz(r) > 60 else hz(r + 12), 0.30, 0.42, 0.7, -0.15, 0.55)                  # 팀파니
        if i % 2 == 1:
            for k, g in ((12, 0.10), (13, 0.13), (14, 0.17), (15, 0.22)):
                drum(rng, d, at + k * BEAT / 4 + sway(rng), hz(r + 7) if hz(r + 7) < 150 else hz(r - 5), g, 0.3, 0.6, -0.15, 0.55)
        if i % 8 == 0:
            d.put(Q.cymbal(rng, 3.4, 1.0), at, 0.34, 0.070, 0.4)
        elif i % 8 == 4:
            d.put(Q.cymbal(rng, 2.6, 0.7), at, -0.4, 0.038, 0.4)
        if i % 8 == 7:
            k = Q.cymbal(rng, BAR, 1.6, 0.9)
            n = len(k)
            d.put(k * (np.arange(n) / n) ** 2.2, at, 0.25, 0.060, 0.4)
    return d.out(rng, 2.3, 1.5, 9000.0)


def around(y):
    """끝의 여운을 처음에 얹어 이음매 없이"""
    n = int(round(LOOP * SR))
    z = y[:n].copy()
    k = len(y) - n
    z[:k] += y[n:] * np.linspace(1, 0, k)[:, None] ** 0.5
    return z


# ------------------------------------------------------------------------------------------------ 영상
CUTS = (0.0, 4.2, 8.2, 12.0, 15.0, 18.0, 21.0, 25.2, 30.0)      # finalfilm.gd의 CUTS와 같음(시험이 견줌)


def film():
    rng = np.random.default_rng(8104)
    D = CUTS[-1] + 2.0
    d = Q.Desk(D)
    dawn, seen, come, bombs, hangars, hill, near, seat, end = CUTS
    low5 = [0.35, 0.5, 0.62]
    # 새벽: 낮은 현의 긴 라와 레, 호른 하나가 가락의 첫머리를 천천히
    for m, g, s in (('D2', 0.085, low5), ('A2', 0.060, [0.2, 0.35, 0.5]), ('D3', 0.030, [0.0, 0.2]), ('F4', 0.016, [-0.5, -0.3]), ('A4', 0.013, [-0.6, -0.4])):
        held(rng, d, m, 0.0, seen + 0.3, [(0, 0.3 * g), (1.2, g), (seen, 0.85 * g)], s, 'string', 0.5, 0.35, 0.6)
    sung(rng, d, [(0, 1.5, 'D4'), (1.5, .5, 'F4'), (2, 2, 'A4'), (4, 1, 'G4'), (5, 1.4, 'E4')], 0.105, [0.18], 'brass', 0, 0.42, 1.0, 0.05, 5.0, None, 0.45, 1.18)
    # 항적: 떨리는 현이 반음씩 좁혀 오고, 시계처럼 째깍거림, 낮은 북이 두 번씩
    for m, g, s, a in (('D5', 0.026, [-0.7, -0.5, -0.3], seen), ('Eb5', 0.026, [-0.6, -0.4], seen + 1.0), ('A4', 0.026, [-0.2, 0.1], seen), ('E5', 0.024, [-0.65, -0.35], seen + 2.4), ('Bb4', 0.024, [0.0, 0.3], seen + 2.0)):
        held(rng, d, m, a, bombs - 0.1, [(a, 0.7 * g), (come, 1.0 * g), (bombs - 0.3, 1.6 * g)], s, 'string', 0.25, 0.1, 0.5, 0.8)
    k = 0
    while seen + k * BEAT / 2 < bombs - 0.1:
        at = seen + k * BEAT / 2
        d.put(tick(rng, 0.95 if k % 2 == 0 else 0.5), at, -0.3, 0.060 + 0.030 * (at - seen) / 8, 0.4)
        if k % 8 in (0, 1):
            drum(rng, d, at, 55, 0.30 + 0.12 * (at - seen) / 8, 0.34, 0.45, 0.05, 0.7)
        if at >= come:                                                            # 적기: 싸움의 음형이 낮게 들어옴
            for pan, y in short(rng, midi('D2') + (0, 0, 7, 0, 0, 3, 7, 8)[k % 8], 0.75, Q.CELLO, low5, 0.15, 0.95, 4600):
                d.put(y, at, pan, 0.15, 0.35)
        k += 1
    for m, g, s in (('D2', 0.10, [0.45, 0.6]), ('A2', 0.075, [0.3, 0.5]), ('Eb3', 0.060, [0.2, 0.4]), ('A3', 0.045, [0.0, 0.25]), ('Bb3', 0.045, [0.1, 0.35])):   # 금관이 부풀어 오름
        held(rng, d, m, come + 0.3, bombs - 0.05, [(come + 0.3, 0.06 * g), (come + 2.0, 0.35 * g), (bombs - 0.1, 1.15 * g)], s, 'brass', 0.4, 0.05, 0.5, bright=1.2)
    c = Q.cymbal(rng, bombs - come, 1.8, 0.9)
    d.put(c * (np.arange(len(c)) / len(c)) ** 2.6, come, 0.25, 0.085, 0.4)
    # 폭격: 한 마디에 셋(3+3+2)씩 큰북과 금관의 외침, 화음은 세 장면에 하나씩 위로
    step = (near - bombs) / 5                                                     # 다섯 마디(한 마디 1.8초)
    for i, (root, mids) in enumerate((('D2', 'D3 A3 D4 F4'), ('D2', 'D3 A3 Eb4 F4'), ('Bb1', 'Bb2 F3 D4 F4'), ('G1', 'G2 D3 Bb3 G4'), ('A1', 'A2 E3 C#4 G4 Bb4'))):
        at = bombs + i * step
        for a, b, g in ((0, 0.70, 1.0), (0.375, 0.70, 0.86), (0.75, 0.98, 0.95)):
            w = at + a * step
            drum(rng, d, w, 50, 0.62 * g, 0.42, 0.9, 0.05, 0.55)
            drum(rng, d, w, 82, 0.34 * g, 0.26, 1.0, -0.3, 0.5)
            r = midi(root) + (12 if midi(root) < 34 else 0)
            held(rng, d, r, w, w + 0.30 * step, 0.115 * g, [0.42, 0.55, 0.66], 'brass', 0.015, 0.09, 0.5, bright=1.3)
            for m in mids.split():
                held(rng, d, m, w, w + 0.26 * step, 0.046 * g, [0.0, 0.3], 'brass', 0.015, 0.09, 0.5, bright=1.2)
        for s in range(16):
            v = 1.0 if s in (0, 6, 12) else 0.6
            for pan, y in short(rng, midi(mids.split()[1]) + (0, 0, 3, 0, 1, 0, 3, 0)[s % 8] + 12, 0.85 * v, Q.VIOLIN, [-0.6, -0.4, -0.2, 0.1], 0.085, 0.92, 9000):
                d.put(y, at + s * step / 16 + sway(rng), pan, 0.070, 0.35)
            d.put(snare(rng, v * (0.55 + 0.4 * s / 15 if i % 2 else 0.8)), at + s * step / 16, -0.1, 0.080, 0.4)
        d.put(Q.cymbal(rng, 2.0, 0.6), at, 0.35 if i % 2 == 0 else -0.35, 0.060, 0.4)
    # 바로 옆에 떨어짐: 모두 뚝 그침. 한참 뒤에 낮은 라 하나가 떨림
    whole = d.out(rng, 2.4, 1.6, 9000.0)
    n = len(whole)
    t = np.arange(n) / SR
    whole *= np.where(t < near, 1.0, np.exp(-(t - near) / 0.05))[:, None]
    d2 = Q.Desk(D)
    held(rng, d2, 'D2', near + 1.3, end, [(near + 1.3, 0.0), (near + 3.0, 0.050), (seat, 0.075), (end, 0.11)], low5, 'string', 0.4, 0.05, 0.5, 0.35)
    held(rng, d2, 'A2', near + 2.2, end, [(near + 2.2, 0.0), (seat, 0.040), (end, 0.085)], [0.2, 0.4], 'string', 0.4, 0.05, 0.5, 0.35)
    k = round((end - seat) / (BEAT / 2))                                          # 자리에 앉음: 음형이 싸움의 첫 박까지 달려감
    for j in range(k):
        at = end - (k - j) * BEAT / 2
        u = j / k
        for pan, y in short(rng, midi('D2') + (0, 0, 7, 0, 0, 3, 7, 5)[(j - k) % 8], (1.0 if (j - k) % 8 in (0, 3, 6) else 0.66) * 0.8, Q.CELLO, [0.22, 0.4, 0.58], 0.15, 0.92, 5200):
            d2.put(y, at, pan, 0.10 + 0.13 * u, 0.3)
        d2.put(tick(rng, 0.9 if j % 2 == 0 else 0.45), at, -0.35, 0.036, 0.35)
        if (j - k) % 4 == 0:
            drum(rng, d2, at, 58, 0.22 + 0.22 * u, 0.36, 0.6, 0.05, 0.6)
    roll = 14
    for j in range(roll):
        d2.put(snare(rng, 0.18 + 0.75 * (j / roll) ** 1.5), end - (roll - j) * BEAT / 8, -0.1, 0.10, 0.4)
    for m, g, s in (('D3', 0.055, [0.4, 0.55]), ('A3', 0.045, [0.2, 0.4]), ('D4', 0.040, [0.05, 0.25])):
        held(rng, d2, m, end - 2.6, end - 0.02, [(end - 2.6, 0.05 * g), (end, 1.3 * g)], s, 'brass', 0.5, 0.06, 0.5, bright=1.1)
    c = Q.cymbal(rng, 2.6, 1.8, 0.9)
    d2.put(c * (np.arange(len(c)) / len(c)) ** 2.4, end - 2.6, 0.25, 0.080, 0.4)
    y = whole + d2.out(rng, 2.2, 1.4, 9000.0)
    return y * np.where(t < end, 1.0, np.exp(-(t - end) / 0.35))[:, None]


def won():
    rng = np.random.default_rng(8105)
    D = 11.5
    d = Q.Desk(D)
    b = BEAT * 1.12
    sung(rng, d, [(0, 1.5, 'D4'), (1.5, .5, 'F#4'), (2, 2, 'A4'), (4, 1.5, 'B4'), (5.5, .5, 'A4'), (6, 1, 'G4'), (7, 1, 'E5'), (8, 6, 'D5')], 0.125, [0.05, 0.2, 0.35, 0.5], 'brass', 0, 1.1, 0.6, tempo=1.12)
    sung(rng, d, [(0, 4, 'F#5'), (4, 2, 'G5'), (6, 2, 'C#6'), (8, 6, 'D6')], 0.055, [-0.7, -0.55, -0.4, -0.25], 'string', 0, 1.0, 0.55, tempo=1.12)
    for a, e, c in ((0, 4, 'D2 D3 A3 F#4'), (4, 6, 'G1 G2 D4 B3'), (6, 8, 'A1 A2 E4 C#4'), (8, 14, 'D2 D3 A3 F#4 A4')):
        for i, m in enumerate(c.split()):
            kind = 'brass' if i < 3 else 'string'
            held(rng, d, m if i or midi(m) > 33 else midi(m) + 12, a * b, e * b - 0.05, 0.068 if i < 2 else 0.045, [0.5, 0.6] if i < 2 else [0.0, 0.25], kind, 0.03, 0.4, 0.55)
        drum(rng, d, a * b, 55, 0.62, 0.45, 0.8, 0.0, 0.6)
    for j in range(20):
        d.put(snare(rng, 0.16 + 0.75 * (j / 20) ** 1.4), 8 * b - (20 - j) * b / 8, -0.1, 0.085, 0.45)
        drum(rng, d, 8 * b - (20 - j) * b / 8, 73, 0.04 + 0.20 * (j / 20) ** 1.4, 0.3, 0.5, -0.15, 0.6)
    d.put(Q.cymbal(rng, 3.6, 1.2), 0, 0.3, 0.065, 0.45)
    d.put(Q.cymbal(rng, 3.8, 1.5), 8 * b, -0.3, 0.090, 0.45)
    y = d.out(rng, 2.8, 1.8, 9000.0)
    return y * Q.line(len(y), [(0, 1), (D - 3.0, 1), (D - 0.05, 0)])[:, None] ** 1.4


def lost():
    rng = np.random.default_rng(8106)
    D = 9.5
    d = Q.Desk(D)
    b = BEAT * 1.5
    drum(rng, d, 0.0, 48, 0.75, 0.6, 0.7, 0.0, 0.7, 2.6)
    drum(rng, d, 2.0 * b, 48, 0.42, 0.6, 0.6, 0.0, 0.7, 2.6)
    for a, e, c in ((0, 4, 'D2 A2 D3 F3'), (4, 7, 'Bb1 Bb2 D3 F3'), (7, 11, 'D2 A2 D3')):
        for i, m in enumerate(c.split()):
            held(rng, d, m if midi(m) > 33 else midi(m) + 12, a * b, e * b, 0.070 if i < 2 else 0.040, [0.3, 0.5, 0.6] if i < 2 else [-0.3, 0.1], 'string', 0.25, 0.4, 0.6)
    sung(rng, d, [(0.5, 1.5, 'A4'), (2, 1, 'G4'), (3, 1.5, 'F4'), (4.5, .5, 'E4'), (5, 1.5, 'F4'), (6.5, .5, 'E4'), (7, 4, 'D4')], 0.090, [0.18], 'brass', 0, 0.40, 1.0, 0.05, tempo=1.5)
    y = d.out(rng, 3.0, 1.6, 7000.0)
    return y * Q.line(len(y), [(0, 1), (D - 2.8, 1), (D - 0.05, 0)])[:, None] ** 1.4


# ------------------------------------------------------------------------------------------------ 내기
def hand(y, top=0.84):
    """가장 큰 순간 몇만 눌러 주는 느린 손(배율, 자리마다)"""
    a = np.abs(y).max(1)
    sos = signal.butter(1, 25, 'lowpass', fs=SR, output='sos')
    return np.maximum(1.0, signal.sosfiltfilt(sos, np.maximum(1.0, a / (top * 0.86))) * 1.02)


def level_together(parts, want):
    """층 셋을 같은 배율로: 다 합친 것이 want LUFS, 가장 큰 순간에도 넘치지 않게"""
    hp = signal.butter(2, 28, 'highpass', fs=SR, output='sos')
    n = len(parts[0])
    P = []
    for y in parts:                                                              # 고리라 앞에 한 바퀴를 돌린 뒤 거름
        m = y.mean(1, keepdims=True)
        y = m + (y - m) * 0.85
        P.append(signal.sosfilt(hp, np.concatenate([y[-SR:], y]), axis=0)[SR:])
    for _ in range(4):
        whole = sum(P)
        P = [p * 10 ** ((want - Q.lufs(whole)) / 20) for p in P]
        whole = sum(P)
        ext = np.concatenate([whole[-SR:], whole, whole[:SR]])
        h = hand(ext)[SR:SR + n]
        P = [p / h[:, None] for p in P]
    top = np.abs(sum(P)).max()
    if top > 0.92:
        P = [p * 0.92 / top for p in P]
    return P


def write(name, y, q='5'):
    os.makedirs(OUT, exist_ok=True)
    wav = os.path.join(OUT, name + '.wav')
    ogg = os.path.join(OUT, name + '.ogg')
    with wave.open(wav, 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(y + np.random.default_rng(1).uniform(-0.5, 0.5, y.shape) / 32768, -1, 1) * 32767).round().astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', q, '-page_duration', '100000', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', ogg], check=True)
    if 'AIRBASE_MUSIC' not in os.environ:
        os.remove(wav)
    print('%-8s %.2f초  %.1f LUFS  가장 큰 값 %.2f  %.0f KB' % (name, len(y) / SR, Q.lufs(y), Q.peak(y), os.path.getsize(ogg) / 1024), flush=True)


PIECES = {'low': low, 'mid': mid, 'high': high, 'film': film, 'won': won, 'lost': lost}
WANT = {'film': -16.0, 'won': -16.0, 'lost': -20.0}


def _make(k):
    return k, PIECES[k]()


def main():
    want = [a for a in sys.argv[1:] if a in PIECES] or list(PIECES)
    if any(k in want for k in ('low', 'mid', 'high')):
        want = ['low', 'mid', 'high'] + [k for k in want if k not in ('low', 'mid', 'high')]
    with Pool(min(3, len(want))) as pool:
        got = dict(pool.map(_make, want, 1))
    if 'low' in got:
        parts = level_together([around(got[k]) * 10 ** (w / 20) for k, w in (('low', 2.5), ('mid', 6.0), ('high', -1.5))], -15.5)      # (아래 두 층만 들릴 때도 싸움답게)
        for k, y in zip(('low', 'mid', 'high'), parts):
            write('f1_' + k, y, '4')
        print('셋을 다 합치면 %.1f LUFS, 가장 큰 값 %.2f' % (Q.lufs(sum(parts)), Q.peak(sum(parts))))
    for k in ('film', 'won', 'lost'):
        if k in got:
            y = Q.master(got[k], WANT[k], 0.85)
            y[:32] *= np.linspace(0, 1, 32)[:, None]
            write('f1_' + k, y)


if __name__ == '__main__':
    main()
