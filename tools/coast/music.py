#!/usr/bin/env python3
"""최종장2(발칸 야간 사격)의 음악 "버티는 밤"을 만듭니다 ((다음 버전)). 라단조, 1분에 104박, 직접 지은 가락입니다.
- godot/music/f3_low.ogg, f3_mid.ogg, f3_high.ogg: 싸움의 음악. 32마디(73.8초)짜리 고리 하나를 세 층으로 나눈 것이라 함께 돌리고 게임이 층의
  크기만 바꿉니다(scripts/final/finalmusic.gd). low 어둠: 심장처럼 둘씩 치는 북, 손목시계, 뜯는 낮은 현, 하늘에 걸린 조명탄 같은 하프 두 음.
  mid 버티는 걸음: 3+3+2로 미는 낮은 현과 큰북, 드문 작은북. high 가락: 낮은 금관이 부르고, 셋째 악절에서 바장조로 열렸다가 돌아옴.
- godot/music/f3_film.ogg: 여는 영상 27.7초. 장면이 바뀌는 때(CUTS, nightfilm.gd의 NIGHT와 같은 숫자)가 모두 박 위에 있습니다: 바람 위의 호른,
  언덕의 북, 쌍안경의 떨리는 현, 자리에서는 심장과 시계만 남고, 조명탄이 터지면(POP) 하늘이 열리듯 금관, 안둘기가 보이면 외침, 자리로 돌아오면
  싸움의 첫 박까지 달려감.
- godot/music/f3_won.ogg: 비호가 온 뒤 41초. 처음 다섯 마디는 몰아치고(비호의 사격), 11.5초에 라장조로 밝아져(동이 틈) 가락이 넓게 돌아옵니다.
진 때의 것은 최종장1의 f1_lost.ogg를 함께 씁니다. 악기와 크기 맞추기는 최종장1의 도구(tools/airbase/music.py)의 것이고, 난수는 정해져 있어 돌릴
때마다 같은 소리가 나옵니다.
  python3 tools/coast/music.py [low mid high | film | won]     (AIRBASE_MUSIC: 들어 볼 다른 폴더에, .wav도 남김)
필요한 것: numpy, scipy, ffmpeg(libvorbis)."""
import importlib.util
import os
import sys
from multiprocessing import Pool
import numpy as np

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('airbase_music', os.path.join(HERE, '..', 'airbase', 'music.py'))
M = importlib.util.module_from_spec(_s)
_s.loader.exec_module(M)
Q, SR, TAU = M.Q, M.SR, M.TAU
M.OUT = os.environ.get('AIRBASE_MUSIC') or os.path.join(HERE, '..', '..', 'godot', 'music')
M.BPM, M.BARS = 104.0, 32
M.BEAT = 60.0 / M.BPM
M.BAR = 4 * M.BEAT
M.LOOP = M.BARS * M.BAR                              # 73.846 s
M._short.clear()
_named = M.midi
M.midi = lambda s: _named(s) if isinstance(s, str) else int(s)                     # 음 이름 대신 번호도 받음
BPM, BARS, BEAT, BAR, LOOP, TAIL = M.BPM, M.BARS, M.BEAT, M.BAR, M.LOOP, M.TAIL
midi, hz, short, held, sung, drum, snare, tick, sway = M.midi, M.hz, M.short, M.held, M.sung, M.drum, M.snare, M.tick, M.sway
CHORDS = M.CHORDS

SONG = 'Dm Dm Bb Bb Gm Gm A4 A  Dm C Bb A Dm C Gm A  F C Dm Bb F C Gm A  Dm Dm/C Bb F/A Gm Bb A4 A'.split()
M.TUNE = """D4 1.5 E4 .5 F4 1 A4 1 | G4 .5 F4 .5 D4 3 | D4 1.5 F4 .5 Bb4 1 A4 1 | G4 .5 F4 .5 D4 3 | G4 1.5 A4 .5 Bb4 1 D5 1 | C5 .5 Bb4 .5 A4 1 G4 2 | A4 1.5 Bb4 .5 A4 1 G4 1 | E4 2 C#4 1 A3 1
| D4 1 A4 2 F4 1 | E4 1 G4 2 E4 1 | F4 1 Bb4 2 F4 1 | E4 1.5 F4 .5 E4 1 C#4 1 | D4 1 A4 1 D5 2 | C5 1 G4 1 E5 2 | D5 1.5 C5 .5 Bb4 1 G4 1 | A4 3 A4 1
| C5 1.5 A4 .5 F4 1 A4 1 | G4 1 C5 1 E5 2 | F5 1.5 E5 .5 D5 1 A4 1 | Bb4 1 D5 1 F5 2 | A5 1.5 G5 .5 F5 1 C5 1 | E5 1 G5 1 C5 2 | D5 1.5 C5 .5 Bb4 1 D5 1 | C#5 2 E5 2
| F5 1.5 E5 .5 D5 2 | D5 1 F5 1 A5 2 | Bb5 1.5 A5 .5 G5 1 F5 1 | A5 1 F5 1 C5 2 | D5 1 G5 1 Bb5 1.5 A5 .5 | F5 1 D5 1 Bb4 2 | A4 1 D5 1 E5 1 D5 1 | C#5 2 E5 1 A4 1"""
CUTS = (0.0, 5.19, 9.81, 13.27, 16.73, 20.77, 23.65, 27.69)                      # nightfilm.gd의 NIGHT와 같음(시험이 견줌)
POP = 17.45                                                                       # 첫 조명탄에 불이 붙는 때
DAWN = 5 * BAR                                                                     # won: 라장조로 밝아지는 때(11.5초)
WON = 41.0
LOWS, BASS, VIOLAS, VIOLINS = [0.22, 0.34, 0.46, 0.58], [0.5, 0.66], [0.02, 0.14, 0.26, 0.36], [-0.70, -0.58, -0.46, -0.34, -0.22]
HORNS, BONES, TRUMPETS = [0.10, 0.22, 0.34, 0.46], [0.42, 0.52, 0.62], [-0.10, 0.02]


def deep(c):
    """화음의 맨 아래 음(너무 낮으면 한 옥타브 위)"""
    r = midi(CHORDS[c][0])
    return r + (12 if r < 34 else 0)


def third(c):
    return 4 if c in ('Bb', 'A', 'F', 'C') else (5 if c == 'A4' else 3)


def heart(rng, d, at, g):
    """심장처럼 둘씩 치는 낮은 북"""
    drum(rng, d, max(0, at + sway(rng)), 57, g, 0.36, 0.44, 0.05, 0.6)
    drum(rng, d, max(0, at + 0.5 * BEAT + sway(rng)), 52, 0.60 * g, 0.42, 0.36, 0.05, 0.6)


def star(rng, d, at, m, g, pan):
    """하늘에 걸린 불 같은 하프 한 음: 크게 울리고 멀리서 한 번 더"""
    y = Q.harp(rng, hz(m), 0.62, 1.6)
    d.put(y, max(0, at), pan, g, 0.95)
    d.put(y, max(0, at + 0.75 * BEAT), -pan, 0.38 * g, 1.0)


def pluck(rng, d, at, m, v, g=0.19):
    for pan, y in short(rng, m, 0.75 * v, Q.CELLO, LOWS, 0.075, 1.05, 3600):
        d.put(y, at, pan, g, 0.42)


def push(rng, d, at, m, v, g=0.140):
    """미는 낮은 현: 활을 길게 눌러 켬"""
    for pan, y in short(rng, m, 0.95 * v, Q.CELLO, LOWS, 0.19 if v > 0.85 else 0.12, 0.90, 5000):
        d.put(y, at, pan, g, 0.32)
    if v > 0.85:
        for pan, y in short(rng, m - 12 if m - 12 > 26 else m, 0.8 * v, Q.CELLO, BASS, 0.20, 1.05, 3000):
            d.put(y, at, pan, 0.72 * g, 0.3)


# ------------------------------------------------------------------------------------------------ 싸움의 세 층
def low():
    rng = np.random.default_rng(8301)
    d = Q.Desk(LOOP + TAIL)
    for i, c in enumerate(SONG):
        at, r = i * BAR, deep(c)
        up = [midi(m) for m in CHORDS[c][1].split()]
        heart(rng, d, at, 0.31 if i % 2 == 0 else 0.26)
        heart(rng, d, at + 2 * BEAT, 0.18)
        for s, m, v in ((0, 0, 1.0), (6, 7, 0.75), (10, 0, 0.6), (12, third(c), 0.8)) if i % 4 != 3 else ((0, 0, 1.0), (4, 7, 0.65), (6, third(c), 0.8), (10, 0, 0.6), (12, 7, 0.8), (14, third(c), 0.6)):
            pluck(rng, d, max(0, at + s * BEAT / 4 + sway(rng)), r + m, v)
        held(rng, d, r, at, at + BAR, 0.046, [0.4, 0.55, 0.65], 'string', 0.25, 0.3, 0.45)
        n = int((BAR + 0.1) * SR)                                                 # 맨 밑을 받치는 낮은 소리
        t = np.arange(n) / SR
        d.put(np.sin(TAU * hz(r) * t) * np.clip(t / 0.05, 0, 1) * np.clip((BAR + 0.09 - t) / 0.08, 0, 1), at, 0.0, 0.036, 0.0)
        if i % 2 == 0:                                                            # 조명탄: 두 마디에 두 음
            star(rng, d, at + 1.5 * BEAT, up[2] + 12, 0.082, -0.45)
            star(rng, d, at + 4.5 * BEAT, up[1] + 12, 0.066, 0.40)
        if i % 8 in (2, 3, 6, 7):                                                  # 파도처럼 밀려왔다 나가는 높은 현
            for m, g, p in ((up[1] + 12, 0.016, [-0.7, -0.5]), (up[2] + 12, 0.014, [-0.6, -0.35])):
                first = i % 2 == 0
                held(rng, d, m, at, at + BAR, [(at, (0.25 if first else 1.0) * g), (at + BAR * 0.95, (1.0 if first else 0.2) * g)], p, 'string', 0.2, 0.15, 0.6, 0.8)
        for k in range(8):                                                        # 손목시계
            d.put(tick(rng, 0.8 if k % 2 == 0 else 0.35), max(0, at + k * BEAT / 2 + sway(rng)), -0.35, 0.032, 0.4)
        if i % 16 == 8:                                                           # 멀리서 부르는 호른 세 음
            for a, b, m in ((1.0, 2.0, 'D4'), (2.0, 2.9, 'A4'), (3.0, 5.6, 'G4')):
                held(rng, d, m, at + a * BEAT, at + b * BEAT, [(at + a * BEAT, 0.012), (at + (a + 0.4) * BEAT, 0.034), (at + b * BEAT, 0.010)], [0.2], 'brass', 0.16, 0.35, 1.0, bright=0.4)
    return d.out(rng, 2.6, 1.3, 7000.0)


def mid():
    rng = np.random.default_rng(8302)
    d = Q.Desk(LOOP + TAIL)
    for i, c in enumerate(SONG):
        at, r = i * BAR, deep(c)
        up = [midi(m) for m in CHORDS[c][1].split()]
        line = (0, 0, third(c), 0, 0, 7, third(c), 0) if i % 2 == 0 else (0, 0, third(c), 0, 7, 0, third(c), -2 if c == 'Dm' else 7)
        for k in range(8):                                                       # 버티는 걸음: 여덟분음표를 3+3+2로
            v = 1.0 if k in (0, 3, 6) else 0.62
            push(rng, d, max(0, at + k * BEAT / 2 + sway(rng)), r + line[k], v)
        for s in range(16):                                                      # 비올라가 그 위를 잘게, 여덟 마디부터 바이올린도
            if i >= 4 and (s % 2 == 0 or s in (3, 7, 11, 15)):
                v = 1.0 if s in (0, 6, 12) else (0.70 if s % 2 == 0 else 0.48)
                w = max(0, at + s * BEAT / 4 + sway(rng))
                q = up[(0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 1, 1, 2, 2, 1, 2)[s]]
                for pan, y in short(rng, q, 0.85 * v, Q.VIOLIN, VIOLAS, 0.085, 0.94, 8000):
                    d.put(y, w, pan, 0.205, 0.32)
                if i >= 16 and s % 2 == 0:
                    for pan, y in short(rng, q + 12, 0.8 * v, Q.VIOLIN, VIOLINS, 0.080, 0.92, 9500):
                        d.put(y, w, pan, 0.155, 0.36)
        for s, f, g in ((0, 61, 0.60), (6, 76, 0.44), (12, 68, 0.52), (14, 92, 0.24)) if i % 4 != 3 else ((0, 61, 0.60), (6, 76, 0.44), (8, 92, 0.30), (10, 92, 0.34), (11, 92, 0.28), (12, 76, 0.48), (13, 76, 0.38), (14, 68, 0.52), (15, 68, 0.46)):
            drum(rng, d, max(0, at + s * BEAT / 4 + sway(rng)), f, 0.23 * g / 0.6, 0.26 if f < 65 else 0.20, 0.96, 0.22 if f > 80 else -0.05, 0.5, 1.4)      # 큰북들
        beat = [(4, 0.86), (7, 0.26), (10, 0.30), (12, 0.92), (15, 0.34)]                                  # 작은북은 드물게: 둘째와 넷째 박
        if i % 8 == 7:
            beat = [(4, 0.86), (7, 0.30)] + [(8 + 0.5 * k, 0.18 + 0.72 * (k / 15.0) ** 1.5) for k in range(16)]
        for s, v in beat:
            d.put(snare(rng, v * rng.uniform(0.92, 1.05)), max(0, at + s * BEAT / 4 + sway(rng)), -0.12, 0.135, 0.45)
    return d.out(rng, 1.9, 1.2, 9000.0)


def high():
    rng = np.random.default_rng(8303)
    d = Q.Desk(LOOP + TAIL)
    notes = M.tune()
    a1, b1, c1, d1 = [[(a - k * 32, b, m) for a, b, m in notes if k * 32 <= a < k * 32 + 32] for k in range(4)]
    sung(rng, d, a1, 0.105, HORNS, 'brass', 0, 0.80, 0.6)                                                      # 첫 악절: 호른과 트롬본이 한 옥타브로 낮게
    sung(rng, d, a1, 0.085, BONES, 'brass', -1, 0.95, 0.5)
    sung(rng, d, b1, 0.112, HORNS, 'brass', 0, 0.98, 0.55, t0=8 * BAR)
    sung(rng, d, b1, 0.030, VIOLINS, 'string', 1, 1.0, 0.55, t0=8 * BAR)
    sung(rng, d, c1, 0.100, HORNS, 'brass', 0, 1.05, 0.55, t0=16 * BAR)                                        # 바장조로 열림: 트럼펫과 현 모두
    sung(rng, d, c1, 0.058, TRUMPETS, 'brass', 0, 1.30, 0.5, t0=16 * BAR)
    sung(rng, d, c1, 0.046, VIOLINS + [-0.12], 'string', 0, 1.0, 0.55, t0=16 * BAR)
    sung(rng, d, d1, 0.108, HORNS, 'brass', 0, 1.08, 0.55, t0=24 * BAR)
    sung(rng, d, d1, 0.068, TRUMPETS, 'brass', 0, 1.42, 0.48, t0=24 * BAR)
    sung(rng, d, d1, 0.050, VIOLINS + [-0.12], 'string', 0, 1.0, 0.55, t0=24 * BAR)
    for i, c in enumerate(SONG):
        at, r, up = i * BAR, deep(c), CHORDS[c][1].split()
        if i >= 8:
            for a, b, g in ((0.0, 1.3, 1.0), (1.5, 2.8, 0.84), (3.0, 3.88, 0.94)):                          # 트롬본: 3+3+2로 버팀
                held(rng, d, r, at + a * BEAT, at + b * BEAT, 0.066 * g, BONES[:2], 'brass', 0.02, 0.08, 0.45, bright=1.0)
                held(rng, d, r + (8 if c == 'F/A' else 7), at + a * BEAT, at + b * BEAT, 0.036 * g, [0.5], 'brass', 0.02, 0.08, 0.45, bright=0.95)
        for m, s in zip(up, ([-0.2, 0.3], [0.05, 0.4], [-0.35, 0.2])):
            held(rng, d, m, at, at + BAR - 0.03, 0.018 if i < 8 else (0.030 if 16 <= i < 24 else 0.024), s, 'string', 0.06, 0.14, 0.5, 0.55 if i >= 8 else 0.0)
        drum(rng, d, max(0, at + sway(rng)), hz(r) if hz(r) > 60 else hz(r + 12), 0.32, 0.46, 0.7, -0.15, 0.6)                  # 팀파니
        if i % 4 == 3:
            for k in range(6):
                drum(rng, d, at + (2.5 + 0.25 * k) * BEAT + sway(rng), hz(r) if hz(r) > 60 else hz(r + 12), 0.08 + 0.036 * k, 0.3, 0.6, -0.15, 0.55)
        if i % 8 == 0:
            d.put(Q.cymbal(rng, 3.8, 1.2), at, 0.34, 0.072, 0.45)
        elif i % 4 == 0:
            d.put(Q.cymbal(rng, 2.8, 0.8), at, -0.4, 0.038, 0.45)
        if i % 8 == 7:
            k = Q.cymbal(rng, BAR, 1.6, 0.9)
            n = len(k)
            d.put(k * (np.arange(n) / n) ** 2.2, at, 0.25, 0.062, 0.4)
    return d.out(rng, 2.4, 1.5, 9000.0)


# ------------------------------------------------------------------------------------------------ 영상
def rise(rng, d, a, b, g, pan=0.25):
    """b를 향해 부푸는 심벌"""
    c = Q.cymbal(rng, b - a, 1.8, 0.9)
    d.put(c * (np.arange(len(c)) / len(c)) ** 2.4, a, pan, g, 0.4)


def film():
    rng = np.random.default_rng(8304)
    sea, hill, glass, seat, up, fleet, back, end = CUTS
    D = 14 * BAR
    d = Q.Desk(D)
    low5 = [0.35, 0.5, 0.62]
    # 바다: 낮은 레와 바람. 조명탄이 될 하프 두 음이 멀리서, 호른 하나가 가락의 첫머리를
    for m, g, s in (('D2', 0.100, low5), ('A2', 0.060, [0.2, 0.35, 0.5]), ('D3', 0.026, [0.0, 0.2])):
        held(rng, d, m, 0.0, seat + 0.05, [(0, 0.2 * g), (1.4, g), (hill, 0.8 * g), (glass, g), (seat, 1.1 * g)], s, 'string', 0.6, 0.12, 0.6)
    for k, m in ((1, 'A5'), (4, 'F5'), (7, 'E5')):
        star(rng, d, k * BEAT, m, 0.085, -0.4 if k % 2 else 0.4)
    sung(rng, d, [(0, 1.5, 'D4'), (1.5, .5, 'E4'), (2, 1, 'F4'), (3, 1.2, 'A4'), (4.2, .4, 'G4'), (4.6, .4, 'F4'), (5, 2.4, 'D4')], 0.110, [0.18], 'brass', 0, 0.42, 1.0, 0.05, None, None, 1.5 * BEAT)
    # 언덕: 심장 같은 북, 뜯는 현이 걷기 시작함
    k = 9
    while k < 23:
        at = k * BEAT
        if (k - 9) % 2 == 0:
            heart(rng, d, at, 0.24 + 0.008 * (k - 9))
        for j, m in ((0, 0), (0.5, 0 if k % 2 else 7), (0.75, 3)):
            if j == 0 or k >= 13:
                pluck(rng, d, at + j * BEAT + sway(rng), midi('D2') + m, 0.9 if j == 0 else 0.55, 0.20)
        for j in (0, 1):
            d.put(tick(rng, 0.9 if j == 0 else 0.45), at + j * BEAT / 2, -0.3, 0.030 + 0.0030 * (k - 9), 0.4)
        k += 1
    sung(rng, d, [(0, 1.5, 'G3'), (1.5, .5, 'A3'), (2, 1, 'Bb3'), (3, 1, 'D4'), (4, 1, 'C4'), (5, 2.4, 'A3')], 0.090, BONES[:2], 'brass', 0, 0.55, 0.8, 0.05, None, None, hill + 0.2)
    # 쌍안경: 떨리는 현이 반음씩 좁혀 옴
    for m, g, s, a in (('A4', 0.030, [-0.2, 0.1], glass), ('Bb4', 0.030, [0.0, 0.3], glass + 1.0), ('D5', 0.026, [-0.7, -0.5], glass + 0.5), ('Eb5', 0.028, [-0.6, -0.3], glass + 1.9)):
        held(rng, d, m, a, seat - 0.03, [(a, 0.4 * g), (seat - 0.1, 1.7 * g)], s, 'string', 0.25, 0.04, 0.5, 0.8)
    rise(rng, d, glass + 0.9, seat, 0.050)
    whole = d.out(rng, 2.4, 1.6, 9000.0)
    t = np.arange(len(whole)) / SR
    whole *= np.where(t < seat, 1.0, np.exp(-(t - seat) / 0.10))[:, None]
    # 자리: 숨을 죽임. 심장과 시계, 낮은 라 하나. 엔진 소리는 효과음이 냄
    e = Q.Desk(D)
    for k in range(23, 29):
        if (k - 23) % 2 == 0:
            heart(rng, e, k * BEAT, 0.34)
        e.put(tick(rng, 0.9), k * BEAT, -0.3, 0.050, 0.45)
        e.put(tick(rng, 0.45), (k + 0.5) * BEAT, -0.3, 0.050, 0.45)
    held(rng, e, 'A2', seat + 0.6, POP, [(seat + 0.6, 0.0), (seat + 2.0, 0.050), (POP, 0.10)], [0.2, 0.4], 'string', 0.4, 0.05, 0.5, 0.4)
    # 조명탄: 하늘이 열림. 다섯 음이 아래에서 위로 쌓이고 하프가 높이서 반짝임
    rise(rng, e, up - 1.2, POP, 0.095)
    for j, (m, g, s, kind) in enumerate((('D2', 0.110, BONES, 'brass'), ('A2', 0.085, [0.35, 0.5], 'brass'), ('F3', 0.060, HORNS[:2], 'brass'), ('D4', 0.060, HORNS[2:], 'brass'), ('A4', 0.040, [-0.5, -0.3], 'string'), ('D5', 0.040, [-0.7, -0.5], 'string'), ('F5', 0.036, [-0.6, -0.2], 'string'))):
        held(rng, e, m, POP + 0.035 * j, fleet - 0.05, [(POP, 0.75 * g), (POP + 0.5, 1.05 * g), (POP + 1.7, 0.45 * g), (fleet - 0.1, 1.0 * g)], s, kind, 0.05, 0.10, 0.6, bright=1.05)
    drum(rng, e, POP, 46, 0.75, 0.60, 0.8, 0.0, 0.7, 2.4)
    e.put(Q.cymbal(rng, 3.8, 1.4), POP, 0.3, 0.080, 0.5)
    for k, m in enumerate(('A5', 'D6', 'F6', 'E6', 'D6', 'A5')):
        star(rng, e, POP + 0.42 + k * BEAT * 0.98, m, 0.100, (-0.5, 0.45)[k % 2])
    for k in range(30, 36):
        heart(rng, e, k * BEAT, 0.20 + 0.03 * (k - 30))
    # 안둘기: 금관의 외침 셋씩, 큰북
    for i in range(5):
        at = fleet + i * BEAT
        root, mids = (('D2', 'D3 A3 F4'), ('D2', 'D3 A3 F4'), ('Bb1', 'Bb2 F3 D4'), ('Bb1', 'Bb2 F3 D4'), ('A1', 'A2 E3 C#4 G4'))[i]
        for a, g in ((0.0, 1.0), (0.75, 0.7)) if i < 4 else ((0.0, 1.0), (0.25, 0.7), (0.5, 0.8), (0.75, 0.9)):
            w = at + a * BEAT
            r = midi(root) + (12 if midi(root) < 34 else 0)
            drum(rng, e, w, 52, 0.62 * g, 0.36, 0.9, 0.05, 0.55)
            held(rng, e, r, w, w + 0.40 * BEAT, 0.115 * g, [0.42, 0.55, 0.66], 'brass', 0.015, 0.09, 0.5, bright=1.25)
            for m in mids.split():
                held(rng, e, m, w, w + 0.34 * BEAT, 0.044 * g, [0.0, 0.3], 'brass', 0.015, 0.09, 0.5, bright=1.15)
        for s in range(4):
            for pan, y in short(rng, midi('A4') + (0, 1, 0, 3)[s], 0.8 if s else 1.0, Q.VIOLIN, [-0.6, -0.4, -0.2, 0.1], 0.085, 0.92, 9000):
                e.put(y, at + s * BEAT / 4 + sway(rng), pan, 0.075, 0.35)
            e.put(snare(rng, 0.85 if s == 0 else 0.45), at + s * BEAT / 4, -0.1, 0.080, 0.4)
    e.put(Q.cymbal(rng, 2.4, 0.9), fleet, -0.35, 0.070, 0.4)
    # 자리로: 버티는 걸음이 싸움의 첫 박까지
    n = 14
    for j in range(n):
        at, u = end - (n - j) * BEAT / 2, j / n
        q = (j - n) % 8
        push(rng, e, at, midi('D2') + (0, 0, 3, 0, 0, 7, 3, 0)[q], 1.0 if q in (0, 3, 6) else 0.66, 0.10 + 0.09 * u)
        if q in (0, 3, 6):
            drum(rng, e, at, 56, 0.24 + 0.24 * u, 0.34, 0.75, 0.05, 0.55)
        e.put(tick(rng, 0.9 if j % 2 == 0 else 0.45), at, -0.35, 0.036, 0.35)
    for j in range(16):
        e.put(snare(rng, 0.15 + 0.75 * (j / 16) ** 1.6), end - (16 - j) * BEAT / 8, -0.1, 0.10, 0.4)
    for m, g, s in (('D3', 0.055, [0.4, 0.55]), ('A3', 0.045, [0.2, 0.4]), ('E4', 0.040, [0.05, 0.25])):
        held(rng, e, m, end - 2.6, end - 0.02, [(end - 2.6, 0.05 * g), (end, 1.3 * g)], s, 'brass', 0.5, 0.06, 0.5, bright=1.1)
    rise(rng, e, end - 2.6, end, 0.075)
    y = whole + e.out(rng, 2.3, 1.5, 9000.0)
    return y * np.where(t < end, 1.0, np.exp(-(t - end) / 0.35))[:, None]


def won():
    rng = np.random.default_rng(8305)
    d = Q.Desk(WON)
    # 비호: 다섯 마디를 몰아침(내림나 - 다 - 라단조 - 내림나 - 다). 금관은 가락의 첫머리를 짧게 두 번
    for i, (root, mids) in enumerate((('Bb1', 'Bb3 D4 F4'), ('C2', 'C4 E4 G4'), ('D2', 'A3 D4 F4'), ('Bb1', 'Bb3 D4 F4'), ('C2', 'C4 E4 G4'))):
        at = i * BAR
        r = midi(root) + (12 if midi(root) < 34 else 0)
        up = [midi(m) for m in mids.split()]
        for k in range(8):
            push(rng, d, max(0, at + k * BEAT / 2 + sway(rng)), r + (0, 0, 7, 0, 0, 7, 12, 7)[k], 1.0 if k in (0, 3, 6) else 0.66, 0.15)
        for s in range(16):
            v = 1.0 if s in (0, 6, 12) else (0.7 if s % 2 == 0 else 0.5)
            for pan, y in short(rng, up[(0, 1, 2, 1)[s % 4]] + (12 if s >= 8 else 0), 0.85 * v, Q.VIOLIN, VIOLAS + [-0.4, -0.2], 0.085, 0.94, 8500):
                d.put(y, max(0, at + s * BEAT / 4 + sway(rng)), pan, 0.105, 0.33)
        for a, b, g in ((0.0, 1.3, 1.0), (1.5, 2.8, 0.85), (3.0, 3.9, 0.95)):
            held(rng, d, r, at + a * BEAT, at + b * BEAT, 0.074 * g, BONES, 'brass', 0.018, 0.08, 0.45, bright=1.1)
            for m in up:
                held(rng, d, m, at + a * BEAT, at + b * BEAT, 0.030 * g, [0.0, 0.25], 'brass', 0.018, 0.08, 0.45, bright=1.05)
        for s, f, g in ((0, 52, 0.62), (6, 62, 0.44), (12, 56, 0.52), (14, 76, 0.26)):
            drum(rng, d, max(0, at + s * BEAT / 4 + sway(rng)), f, 0.80 * g, 0.32, 0.92, 0.05, 0.5, 1.4)
        for s, v in ((0, 0.6), (3, 0.3), (4, 0.9), (6, 0.35), (7, 0.4), (8, 0.55), (10, 0.35), (12, 0.95), (14, 0.45), (15, 0.5)):
            d.put(snare(rng, v), max(0, at + s * BEAT / 4 + sway(rng)), -0.12, 0.092, 0.42)
    call = [(0, 1, 'F4'), (1, 1.5, 'Bb4'), (2.5, .5, 'A4'), (3, 1, 'F4'), (4, 1, 'G4'), (5, 2.6, 'C5'), (8, 1, 'A4'), (9, 1.5, 'D5'), (10.5, .5, 'C5'), (11, 1, 'A4'), (12, 1, 'Bb4'), (13, 1.5, 'D5'), (14.5, .5, 'E5'), (15, 1, 'F5'), (16, 1.5, 'E5'), (17.5, .5, 'F5'), (18, 1.9, 'G5')]
    sung(rng, d, call, 0.115, HORNS, 'brass', 0, 1.1, 0.55)
    sung(rng, d, call, 0.070, TRUMPETS, 'brass', 0, 1.4, 0.48)
    d.put(Q.cymbal(rng, 3.8, 1.3), 0.0, 0.3, 0.090, 0.45)
    rise(rng, d, DAWN - 2.6, DAWN, 0.090)
    for j in range(20):
        g = (j / 20) ** 1.5
        d.put(snare(rng, 0.14 + 0.72 * g), DAWN - (20 - j) * BEAT / 8, -0.1, 0.085, 0.45)
        drum(rng, d, DAWN - (20 - j) * BEAT / 8, 73, 0.04 + 0.20 * g, 0.3, 0.5, -0.15, 0.6)
    # 동이 틈: 라장조. 현이 넓게 깔리고 하프가 거슬러 오름, 호른 하나
    song = DAWN + 2 * BAR
    d.put(Q.cymbal(rng, 4.2, 1.7), DAWN, -0.3, 0.080, 0.5)
    drum(rng, d, DAWN, 48, 0.70, 0.55, 0.75, 0.0, 0.65, 2.4)
    for m, g, p, kind in (('D2', 0.090, [0.45, 0.6], 'string'), ('D3', 0.060, [0.3, 0.5], 'string'), ('A3', 0.046, [0.05, 0.3], 'string'), ('F#4', 0.040, [-0.4, -0.1], 'string'), ('A4', 0.034, [-0.6, -0.3], 'string'), ('D3', 0.050, BONES[:2], 'brass'), ('F#4', 0.034, HORNS[:2], 'brass')):
        held(rng, d, m, DAWN, song + 0.1, [(DAWN, g), (DAWN + 1.6, 0.55 * g), (song, 0.95 * g)], p, kind, 0.05, 0.25, 0.6, bright=0.85)
    for k, m in enumerate(('D4', 'F#4', 'A4', 'D5', 'F#5', 'A5', 'D6', 'A5', 'F#5', 'D5', 'A4', 'F#4', 'A4', 'D5', 'E5', 'A5')):
        star(rng, d, DAWN + k * BEAT / 2, m, 0.052 + 0.0015 * k, (-0.35, 0.35)[k % 2])
    # 가락이 라장조로 돌아옴: 여덟 마디, 뒤의 넷에서 모두
    T1 = [(0, 1.5, 'D4'), (1.5, .5, 'E4'), (2, 1, 'F#4'), (3, 1, 'A4'), (4, .5, 'G4'), (4.5, .5, 'F#4'), (5, 2.9, 'D4'), (8, 1.5, 'G4'), (9.5, .5, 'A4'), (10, 1, 'B4'), (11, 1, 'D5'), (12, .5, 'C#5'), (12.5, .5, 'B4'), (13, 2.9, 'A4')]
    T2 = [(16, 1.5, 'D5'), (17.5, .5, 'C#5'), (18, 1, 'B4'), (19, 1, 'F#5'), (20, 1.5, 'E5'), (21.5, .5, 'D5'), (22, 1.9, 'A4'), (24, 1, 'B4'), (25, 1, 'D5'), (26, 1.5, 'G5'), (27.5, .5, 'F#5'), (28, 2, 'E5'), (30, 2, 'C#5'), (32, 6.5, 'D5')]
    sung(rng, d, T1, 0.120, HORNS, 'brass', 0, 0.85, 0.65, t0=song)
    sung(rng, d, T1, 0.040, VIOLINS, 'string', 1, 1.0, 0.6, t0=song)
    second = [(a - 16, b, m) for a, b, m in T2]
    sung(rng, d, second, 0.118, HORNS, 'brass', 0, 1.05, 0.6, t0=song + 4 * BAR)
    sung(rng, d, second, 0.064, TRUMPETS, 'brass', 0, 1.35, 0.5, t0=song + 4 * BAR)
    sung(rng, d, second, 0.056, VIOLINS + [-0.12], 'string', 0, 1.0, 0.6, t0=song + 4 * BAR)
    for a, e, ch in ((0, 8, 'D2 D3 A3 F#4'), (8, 12, 'G1 G2 D4 B3'), (12, 16, 'A1 A2 E4 C#4'), (16, 20, 'B1 B2 D4 F#4'), (20, 24, 'F#2 F#3 A3 D4'), (24, 28, 'G1 G2 D4 B3'), (28, 30, 'A1 A2 E4 D4'), (30, 32, 'A1 A2 E4 C#4'), (32, 38.5, 'D2 D3 A3 F#4 A4')):
        soft = 0.8 if a < 16 else 1.0
        for i, m in enumerate(ch.split()):
            held(rng, d, m if midi(m) > 33 else midi(m) + 12, song + a * BEAT, song + e * BEAT - 0.05, soft * (0.066 if i < 2 else 0.042), [0.5, 0.6] if i < 2 else [0.0, 0.25], 'brass' if i < 3 and a >= 16 else 'string', 0.04, 0.4, 0.55)
        drum(rng, d, song + a * BEAT, 52, 0.60 * soft, 0.45, 0.8, 0.0, 0.6)
    for q in range(32):                                                           # 행진하는 작은북: 뒤로 갈수록 또렷하게
        for s, v in ((0, 0.75), (0.5, 0.32), (0.75, 0.40)):
            d.put(snare(rng, v * (0.45 + 0.4 * q / 31)), song + (q + s) * BEAT + sway(rng), -0.12, 0.070, 0.45)
    for j in range(16):
        d.put(snare(rng, 0.14 + 0.70 * (j / 16) ** 1.5), song + 32 * BEAT - (16 - j) * BEAT / 8, -0.1, 0.080, 0.45)
    d.put(Q.cymbal(rng, 3.6, 1.2), song + 16 * BEAT, 0.3, 0.080, 0.45)
    d.put(Q.cymbal(rng, 4.4, 1.8), song + 32 * BEAT, -0.3, 0.095, 0.5)
    y = d.out(rng, 2.8, 1.8, 9000.0)
    return y * Q.line(len(y), [(0, 1), (WON - 4.2, 1), (WON - 0.05, 0)])[:, None] ** 1.4


PIECES = {'low': low, 'mid': mid, 'high': high, 'film': film, 'won': won}
WANT = {'film': -16.0, 'won': -16.0}


def _make(k):
    return k, PIECES[k]()


def main():
    want = [a for a in sys.argv[1:] if a in PIECES] or list(PIECES)
    if any(k in want for k in ('low', 'mid', 'high')):
        want = ['low', 'mid', 'high'] + [k for k in want if k not in ('low', 'mid', 'high')]
    with Pool(min(3, len(want))) as pool:
        got = dict(pool.map(_make, want, 1))
    if 'low' in got:
        parts = M.level_together([M.around(got[k]) * 10 ** (w / 20) for k, w in (('low', 4.0), ('mid', 2.6), ('high', 0.6))], -15.5)
        for k, y in zip(('low', 'mid', 'high'), parts):
            M.write('f3_' + k, y, '4')
        print('셋을 다 합치면 %.1f LUFS, 가장 큰 값 %.2f' % (Q.lufs(sum(parts)), Q.peak(sum(parts))))
    for k in ('film', 'won'):
        if k in got:
            y = Q.master(got[k], WANT[k], 0.85)
            y[:32] *= np.linspace(0, 1, 32)[:, None]
            M.write('f3_' + k, y)


if __name__ == '__main__':
    main()
