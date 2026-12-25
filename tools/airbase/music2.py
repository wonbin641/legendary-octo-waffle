#!/usr/bin/env python3
"""최종장2(강릉 공군 기지 탈환)의 음악 "내려가는 길"을 만듭니다 ((다음 버전)). 라단조, 1분에 108박, 직접 지은 가락입니다.
최종장1의 음악(music.py)이 자리에 앉아 하늘을 지키는 달리는 음악이라면, 이것은 땅에 내려가 한 걸음씩 되찾는 행진입니다. 두 음악은 첫 네 음(레-라-솔-파와
레-파-라)이 같은 화음에서 나오고, 이겼을 때는 최종장1의 가락이 라장조가 아닌 레장조로 돌아옵니다.
- godot/music/f2_low.ogg, f2_mid.ogg, f2_high.ogg: 싸움의 음악. 24마디(53.3초)짜리 고리 하나를 세 층으로 나눈 것이라 함께 돌리고 게임이 층의 크기만
  바꿉니다(scripts/final/finalmusic.gd). low 들키기 전의 숨죽인 발걸음(심장처럼 두 번씩 치는 낮은 북, 손으로 뜯는 낮은 현, 높이 떠는 현), mid 들킨 뒤의
  행진(말 달리듯 치는 작은북, 땅을 구르는 큰북, 잘게 끊는 현), high 대대장과 마지막 고비의 가락(호른·트롬본·트럼펫·심벌).
- godot/music/f2_film.ogg: 여는 영상 21초. 영상의 장면이 바뀌는 때(CUTS의 open, fieldfilm.gd와 같은 숫자)에 맞췄습니다: 멀리서 부는 호른과 낙하산이 뜨는
  떨리는 현, 땅에 내리는 순간의 북, 본부 안에서는 벽 너머로 들리는 북과 좁혀 오는 현, 자리에 앉아 있을 때의 빈 순간, 내려가기 시작하면 발걸음이
  붙어 싸움의 첫 박으로 이어집니다.
- godot/music/f2_won.ogg: 끝 영상 13초(CUTS의 close)와 그 뒤의 결과 화면까지. 태극기의 독주, 경례의 현, 바다로 나가는 금관.
쓰러졌을 때의 것은 최종장1의 f1_lost를 함께 씁니다.
악기와 내기는 music.py의 것을 그대로 씁니다. 난수는 정해져 있어 돌릴 때마다 같은 소리가 나옵니다.
  python3 tools/airbase/music2.py [low mid high | film | won]     (AIRBASE_MUSIC: 들어 볼 다른 폴더에, .wav도 남김)
필요한 것: numpy, scipy, ffmpeg(libvorbis)."""
import importlib.util
import os
import sys
from multiprocessing import Pool
import numpy as np

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('airbase_music', os.path.join(HERE, 'music.py'))
M = importlib.util.module_from_spec(_s)
_s.loader.exec_module(M)
Q, SR, TAU = M.Q, M.SR, M.TAU
M.BPM, M.BARS = 108.0, 24
M.BEAT = 60.0 / M.BPM
M.BAR = 4 * M.BEAT
M.LOOP = M.BARS * M.BAR                              # 53.333 s
M._short.clear()
_named = M.midi
M.midi = lambda s: _named(s) if isinstance(s, str) else int(s)                     # 음 이름 대신 번호도 받음
BPM, BARS, BEAT, BAR, LOOP, TAIL = M.BPM, M.BARS, M.BEAT, M.BAR, M.LOOP, M.TAIL
midi, hz, short, held, sung, drum, snare, tick, sway = M.midi, M.hz, M.short, M.held, M.sung, M.drum, M.snare, M.tick, M.sway
CHORDS = M.CHORDS

SONG = 'Dm Dm Bb C Dm F Gm A  Bb C Dm Dm/C Bb F/A Gm A  F C Gm Dm Bb C A4 A'.split()
M.TUNE = """D4 1 A4 1.5 G4 .5 F4 1 | E4 .5 F4 .5 D4 3 | D4 1 Bb4 1.5 A4 .5 G4 1 | A4 .5 G4 .5 E4 3 | F4 1 A4 1 D5 1.5 C5 .5 | A4 1 C5 1 F4 2 | G4 1 Bb4 1 D5 1 Bb4 1 | A4 3 C#5 1
| D5 1.5 C5 .5 Bb4 1 F4 1 | E5 1.5 D5 .5 C5 1 G4 1 | F5 1.5 E5 .5 D5 2 | A4 1 D5 1 F5 1 E5 1 | D5 1 Bb4 1 F5 2 | C5 1 A4 1 F5 1 A5 1 | Bb5 1.5 A5 .5 G5 1 D5 1 | E5 2 C#5 1 A4 1
| A4 1 C5 1 F5 2 | E5 1 C5 1 G5 2 | D5 1 G5 1 Bb5 1.5 A5 .5 | A5 1 F5 1 D5 2 | Bb4 1 D5 1 F5 1.5 G5 .5 | E5 1 G5 1 C5 2 | D5 1 E5 1 A4 2 | A4 1 C#5 1 E5 1 C#5 1"""
CUTS = {'open': (0.0, 4.6, 8.6, 13.2, 21.0), 'close': (0.0, 5.6, 9.0, 13.0)}      # fieldfilm.gd의 CUTS와 같음(시험이 견줌)
OFF = 16.5                                                                        # 자리에서 내려서는 때(fieldfilm.gd의 OFF)
LOWS, BASS, VIOLAS, VIOLINS = [0.22, 0.34, 0.46, 0.58], [0.5, 0.66], [0.02, 0.14, 0.26, 0.36], [-0.70, -0.58, -0.46, -0.34, -0.22]
HORNS, BONES, TRUMPETS = [0.10, 0.22, 0.34, 0.46], [0.42, 0.58], [-0.10, 0.02]


def deep(c):
    """화음의 맨 아래 음(너무 낮으면 한 옥타브 위)"""
    r = midi(CHORDS[c][0])
    return r + (12 if r < 34 else 0)


def third(c):
    return 4 if c in ('Bb', 'A', 'F', 'C') else (5 if c == 'A4' else 3)


def heart(rng, d, at, g):
    """심장처럼 둘씩 치는 낮은 북"""
    drum(rng, d, max(0, at + sway(rng)), 52, g, 0.34, 0.40, 0.05, 0.6)
    drum(rng, d, max(0, at + 0.55 * BEAT + sway(rng)), 48, 0.62 * g, 0.40, 0.32, 0.05, 0.6)


def step(rng, d, at, g):
    """땅을 구르는 발: 큰북과 그 밑의 흙"""
    drum(rng, d, max(0, at + sway(rng)), 61, g, 0.26, 0.85, -0.04, 0.45, 1.2)
    n = int(0.16 * SR)
    t = np.arange(n) / SR
    d.put(Q.noise(rng, n, 180, 1500) * np.exp(-t / 0.028) * np.clip(t / 0.002, 0, 1), max(0, at + sway(rng)), 0.06, 0.30 * g, 0.4)


# ------------------------------------------------------------------------------------------------ 싸움의 세 층
def low():
    rng = np.random.default_rng(8201)
    d = Q.Desk(LOOP + TAIL)
    for i, c in enumerate(SONG):
        at, r = i * BAR, deep(c)
        heart(rng, d, at, 0.30 if i % 2 == 0 else 0.25)
        heart(rng, d, at + 2 * BEAT, 0.17)
        walk = [(0, 0, 1.0), (3, 0, 0.6), (6, 7, 0.8), (10, third(c), 0.7), (12, 0, 0.9), (14, -2 if i % 4 == 1 else 7, 0.55)]      # 손으로 뜯는 낮은 현: 조심스러운 걸음
        if i % 4 == 3:
            walk = [(0, 0, 1.0), (4, 7, 0.7), (6, 0, 0.6), (8, third(c), 0.8), (11, 0, 0.6), (13, 7, 0.75), (14, third(c), 0.6), (15, 0, 0.55)]
        for s, m, v in walk:
            w = max(0, at + s * BEAT / 4 + sway(rng))
            for pan, y in short(rng, r + m, 0.75 * v, Q.CELLO, LOWS, 0.075, 1.05, 3600):
                d.put(y, w, pan, 0.190, 0.42)
            if s in (0, 12):
                for pan, y in short(rng, r + m - 12 if r + m - 12 > 26 else r + m, 0.7 * v, Q.CELLO, BASS, 0.10, 1.1, 2600):
                    d.put(y, w, pan, 0.130, 0.35)
        held(rng, d, r, at, at + BAR, 0.040, [0.4, 0.55, 0.65], 'string', 0.25, 0.3, 0.45)
        n = int((BAR + 0.1) * SR)                                                 # 맨 밑을 받치는 낮은 소리
        t = np.arange(n) / SR
        d.put(np.sin(TAU * hz(r) * t) * np.clip(t / 0.05, 0, 1) * np.clip((BAR + 0.09 - t) / 0.08, 0, 1), at, 0.0, 0.034, 0.0)
        up = CHORDS[c][1].split()
        if i % 4 in (2, 3):                                                       # 높이 떠는 현이 두 마디마다 들어왔다 나감
            for m, g, p in ((midi(up[1]) + 12, 0.016, [-0.7, -0.5]), (midi(up[2]) + 12, 0.014, [-0.6, -0.35])):
                held(rng, d, m, at, at + BAR, [(at, (0.3 if i % 4 == 2 else 1.0) * g), (at + BAR * 0.95, (1.0 if i % 4 == 2 else 0.25) * g)], p, 'string', 0.2, 0.15, 0.6, 0.8)
        for k in range(8):                                                        # 손목시계
            d.put(tick(rng, 0.8 if k % 2 == 0 else 0.35), max(0, at + k * BEAT / 2 + sway(rng)), -0.35, 0.034, 0.4)
        if i % 8 == 0:                                                            # 멀리서 부는 호른 두 음
            held(rng, d, 'A3', at + BEAT, at + 3 * BEAT, [(at + BEAT, 0.010), (at + 2 * BEAT, 0.034), (at + 3 * BEAT, 0.012)], [0.2], 'brass', 0.25, 0.3, 1.0, bright=0.4)
            held(rng, d, 'D4', at + 3 * BEAT, at + 5.6 * BEAT, [(at + 3 * BEAT, 0.012), (at + 4 * BEAT, 0.036), (at + 5.6 * BEAT, 0.004)], [0.2], 'brass', 0.2, 0.4, 1.0, bright=0.4)
    return d.out(rng, 2.4, 1.3, 7000.0)


def mid():
    rng = np.random.default_rng(8202)
    d = Q.Desk(LOOP + TAIL)
    for i, c in enumerate(SONG):
        at, r = i * BAR, deep(c)
        up = [midi(m) for m in CHORDS[c][1].split()]
        gallop = [(0, 1.0), (2, 0.55), (3, 0.62), (4, 0.9), (6, 0.55), (7, 0.62), (8, 0.95), (10, 0.55), (11, 0.62), (12, 0.9), (14, 0.6), (15, 0.7)]      # 말 달리듯: 긴 것 하나에 짧은 것 둘
        for k, (s, v) in enumerate(gallop):
            w = max(0, at + s * BEAT / 4 + sway(rng))
            m = r + (0, 0, 0, 7, 0, 0, 12 if i % 2 else 7, 7, 7, third(c), 7, third(c))[k]
            for pan, y in short(rng, m, 0.95 * v, Q.CELLO, LOWS, 0.13 if s % 4 == 0 else 0.075, 0.92, 5600):
                d.put(y, w, pan, 0.165, 0.30)
            if i >= 4:
                q = up[(0, 1, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2)[k]] + (12 if i >= 8 and s >= 8 else 0)
                for pan, y in short(rng, q, 0.85 * v, Q.VIOLIN, VIOLAS, 0.080, 0.94, 8200):
                    d.put(y, w, pan, 0.120, 0.32)
            if i >= 12 and s % 4 in (0, 3):
                for pan, y in short(rng, up[(k // 2) % 3] + 12, 0.8 * v, Q.VIOLIN, VIOLINS, 0.075, 0.92, 9500):
                    d.put(y, w, pan, 0.085, 0.36)
        beat = [(0, 0.95), (2, 0.34), (3, 0.42), (4, 0.72), (6, 0.34), (7, 0.42), (8, 0.90), (10, 0.36), (11, 0.44), (12, 0.78), (13, 0.30), (14, 0.42), (15, 0.52)]      # 행진 작은북
        if i % 8 == 7:
            beat = [(0, 0.95), (2, 0.34), (3, 0.42), (4, 0.72)] + [(6 + 0.5 * k, 0.20 + 0.70 * (k / 19.0) ** 1.5) for k in range(20)]
        for s, v in beat:
            d.put(snare(rng, v * rng.uniform(0.92, 1.05)), max(0, at + s * BEAT / 4 + sway(rng)), -0.12, 0.100, 0.42)
        for s, g in ((0, 0.46), (4, 0.24), (8, 0.38), (12, 0.26)) if i % 2 == 0 else ((0, 0.46), (4, 0.24), (8, 0.38), (11, 0.24), (12, 0.30), (14, 0.30)):      # 구르는 발
            step(rng, d, at + s * BEAT / 4, 0.34 * g / 0.46)
        for s, f, g in ((3, 88, 0.16), (6, 78, 0.22), (14, 88, 0.20)) if i % 4 != 3 else ((3, 88, 0.16), (6, 78, 0.24), (10, 88, 0.22), (13, 78, 0.28), (15, 70, 0.34)):
            drum(rng, d, max(0, at + s * BEAT / 4 + sway(rng)), f, 0.60 * g, 0.22, 0.95, 0.3 if f > 80 else -0.25, 0.5, 1.1)
    return d.out(rng, 1.8, 1.2, 9000.0)


def high():
    rng = np.random.default_rng(8203)
    d = Q.Desk(LOOP + TAIL)
    notes = M.tune()
    one, two, three = [[(a - k * 32, b, m) for a, b, m in notes if k * 32 <= a < k * 32 + 32] for k in range(3)]
    sung(rng, d, one, 0.125, HORNS, 'brass', 0, 0.85, 0.55)                                                   # 호른
    sung(rng, d, two, 0.115, HORNS, 'brass', 0, 1.0, 0.55, t0=8 * BAR)
    sung(rng, d, three, 0.110, HORNS, 'brass', 0, 1.05, 0.55, t0=16 * BAR)
    sung(rng, d, two, 0.050, TRUMPETS, 'brass', 0, 1.30, 0.45, t0=8 * BAR)                                     # 트럼펫: 둘째 악절부터
    sung(rng, d, three, 0.066, TRUMPETS, 'brass', 0, 1.40, 0.45, t0=16 * BAR)
    sung(rng, d, one, 0.026, [-0.62, -0.5, -0.4, -0.3], 'string', 1, 1.0, 0.5)                                 # 바이올린
    sung(rng, d, two, 0.040, [-0.70, -0.60, -0.50, -0.40, -0.30], 'string', 0, 1.0, 0.5, t0=8 * BAR)
    sung(rng, d, three, 0.050, [-0.70, -0.60, -0.50, -0.40, -0.30, -0.2], 'string', 0, 1.0, 0.55, t0=16 * BAR)
    for i, c in enumerate(SONG):
        at, r, up = i * BAR, deep(c), CHORDS[c][1].split()
        for a, b, g in ((0.0, 0.85, 1.0), (1.0, 1.42, 0.7), (1.5, 1.92, 0.72), (2.0, 2.85, 0.92), (3.0, 3.9, 0.85)):                 # 트롬본: 행진의 걸음
            held(rng, d, r, at + a * BEAT, at + b * BEAT, 0.066 * g, BONES, 'brass', 0.018, 0.07, 0.45, bright=1.05)
            held(rng, d, r + (8 if c == 'F/A' else 7), at + a * BEAT, at + b * BEAT, 0.036 * g, [0.5], 'brass', 0.018, 0.07, 0.45, bright=1.0)
        for m, s in zip(up, ([-0.2, 0.3], [0.05, 0.4], [-0.35, 0.2])):
            held(rng, d, m, at, at + BAR - 0.03, 0.020 if i < 16 else 0.028, s, 'string', 0.05, 0.12, 0.5, 0.55)
        drum(rng, d, max(0, at + sway(rng)), hz(r) if hz(r) > 60 else hz(r + 12), 0.30, 0.42, 0.7, -0.15, 0.55)                  # 팀파니
        drum(rng, d, at + 2 * BEAT + sway(rng), hz(r + 7) if hz(r + 7) < 150 else hz(r - 5), 0.17, 0.36, 0.6, -0.15, 0.55)
        if i % 4 == 3:
            for k in range(6):
                drum(rng, d, at + (2.5 + 0.25 * k) * BEAT + sway(rng), hz(r) if hz(r) > 60 else hz(r + 12), 0.08 + 0.035 * k, 0.3, 0.6, -0.15, 0.55)
        if i % 8 == 0:
            d.put(Q.cymbal(rng, 3.4, 1.0), at, 0.34, 0.070, 0.4)
        elif i % 4 == 0:
            d.put(Q.cymbal(rng, 2.6, 0.7), at, -0.4, 0.040, 0.4)
        if i % 8 == 7:
            k = Q.cymbal(rng, BAR, 1.6, 0.9)
            n = len(k)
            d.put(k * (np.arange(n) / n) ** 2.2, at, 0.25, 0.060, 0.4)
    return d.out(rng, 2.3, 1.5, 9000.0)


# ------------------------------------------------------------------------------------------------ 영상
def film():
    rng = np.random.default_rng(8204)
    air, land, house, seat, end = CUTS['open']
    D = end + 2.0
    d = Q.Desk(D)
    # 하늘: 낮은 레 위의 호른, 낙하산이 뜨는 만큼 늘어나는 떨리는 현
    for m, g, s in (('D2', 0.100, [0.35, 0.5, 0.62]), ('A2', 0.066, [0.2, 0.35, 0.5]), ('D3', 0.036, [0.0, 0.2])):
        held(rng, d, m, 0.0, land + 0.2, [(0, 0.25 * g), (0.9, g), (land, 1.1 * g)], s, 'string', 0.4, 0.25, 0.55)
    sung(rng, d, [(0, 1, 'D4'), (1, 1.5, 'A4'), (2.5, .5, 'G4'), (3, 1, 'F4'), (4, .5, 'E4'), (4.5, .5, 'F4'), (5, 1.8, 'D4')], 0.120, [0.12, 0.28], 'brass', 0, 0.55, 0.95, 0.04, 4.8, None, 0.35, 1.05)
    for m, g, s, a in (('D5', 0.026, [-0.7, -0.5], 1.2), ('F5', 0.024, [-0.6, -0.3], 2.0), ('A5', 0.022, [-0.65, -0.4], 2.8), ('Bb5', 0.022, [-0.5, -0.2], 3.6)):
        held(rng, d, m, a, land - 0.05, [(a, 0.3 * g), (land - 0.2, 1.7 * g)], s, 'string', 0.3, 0.08, 0.55, 0.8)
    c = Q.cymbal(rng, 2.2, 1.8, 0.9)
    d.put(c * (np.arange(len(c)) / len(c)) ** 2.4, land - 2.2, 0.25, 0.075, 0.4)
    k = 0
    while air + 0.9 + k * BEAT / 2 < land - 0.05:                                 # 비행기의 고른 박
        at = air + 0.9 + k * BEAT / 2
        for pan, y in short(rng, midi('D2') + (0, 0, 0, 1, 0, 0, 3, 1)[k % 8], 0.7, Q.CELLO, LOWS, 0.13, 0.98, 4200):
            d.put(y, at, pan, 0.10 + 0.05 * at / land, 0.35)
        k += 1
    # 땅: 내려설 때마다 북, 금관의 짧은 외침 셋
    bar = (house - land) / 2.0
    for i, (root, mids) in enumerate((('D2', 'D3 A3 F4'), ('Bb1', 'Bb2 F3 D4'))):
        at = land + i * bar
        for a, g in ((0.0, 1.0), (0.375, 0.7), (0.5, 0.75), (0.75, 0.9)):
            w = at + a * bar
            step(rng, d, w, 0.62 * g)
            r = midi(root) + (12 if midi(root) < 34 else 0)
            held(rng, d, r, w, w + 0.20 * bar, 0.100 * g, [0.42, 0.55, 0.66], 'brass', 0.015, 0.09, 0.5, bright=1.2)
            for m in mids.split():
                held(rng, d, m, w, w + 0.17 * bar, 0.036 * g, [0.0, 0.3], 'brass', 0.015, 0.09, 0.5, bright=1.1)
        for s in range(16):
            v = 1.0 if s % 4 == 0 else (0.6 if s % 4 == 3 else 0.42)
            d.put(snare(rng, v * 0.85), at + s * bar / 16, -0.1, 0.080, 0.4)
            for pan, y in short(rng, midi(mids.split()[1]) + 12 + (0, 0, 0, 1, 0, 0, 3, 1)[s % 8], 0.85 * v, Q.VIOLIN, [-0.6, -0.4, -0.2, 0.1], 0.080, 0.92, 9000):
                d.put(y, at + s * bar / 16 + sway(rng), pan, 0.070, 0.35)
        d.put(Q.cymbal(rng, 2.0, 0.7), at, 0.35 if i == 0 else -0.35, 0.060, 0.4)
    whole = d.out(rng, 2.3, 1.5, 9000.0)
    t = np.arange(len(whole)) / SR
    whole *= np.where(t < house, 1.0, np.exp(-(t - house) / 0.16))[:, None]
    # 본부 안: 벽 너머의 낮은 북, 반음으로 좁혀 오는 현, 시계
    e = Q.Desk(D)
    k = 0
    while house + k * BEAT < seat - 0.1:
        at = house + k * BEAT
        drum(rng, e, at, 50, 0.30 + 0.10 * (at - house) / (seat - house), 0.30, 0.22, 0.1, 0.7)
        for j in (0, 1):
            e.put(tick(rng, 0.9 if j == 0 else 0.45), at + j * BEAT / 2, -0.3, 0.060, 0.45)
        k += 1
    for m, g, s, a in (('A4', 0.034, [-0.5, -0.2], house), ('Bb4', 0.034, [-0.3, 0.1], house + 1.1), ('B4', 0.032, [-0.6, -0.1], house + 2.3), ('D3', 0.060, [0.3, 0.5], house)):
        held(rng, e, m, a, seat - 0.05, [(a, 0.35 * g), (seat - 0.3, 1.35 * g)], s, 'string', 0.3, 0.10, 0.5, 0.7 if m != 'D3' else 0.0)
    # 자리: 총열이 헛돌다 멎는 동안 낮은 레 하나. 내려서면 발걸음이 붙어 싸움의 첫 박까지
    held(rng, e, 'D2', seat + 0.5, end, [(seat + 0.5, 0.0), (seat + 1.6, 0.060), (OFF, 0.075), (end, 0.115)], [0.35, 0.5, 0.62], 'string', 0.4, 0.05, 0.5)
    held(rng, e, 'A2', OFF, end, [(OFF, 0.0), (OFF + 1.4, 0.045), (end, 0.085)], [0.2, 0.4], 'string', 0.4, 0.05, 0.5)
    n = round((end - OFF) / (BEAT / 2))
    for j in range(n):
        at, u = end - (n - j) * BEAT / 2, j / n
        q = (j - n) % 8
        for pan, y in short(rng, midi('D2') + (0, 0, 7, 0, 0, 3, 7, 5)[q], (1.0 if q in (0, 3, 6) else 0.62) * 0.8, Q.CELLO, LOWS, 0.12, 0.95, 4800):
            e.put(y, at, pan, 0.09 + 0.12 * u, 0.33)
        if q % 2 == 0:
            step(rng, e, at, 0.13 + 0.30 * u)
        e.put(tick(rng, 0.9 if j % 2 == 0 else 0.45), at, -0.35, 0.036, 0.35)
    sung(rng, e, [(0, 1, 'D4'), (1, 1.5, 'A4'), (2.5, .5, 'G4'), (3, 1, 'F4'), (4, 1.4, 'E4')], 0.105, [0.12, 0.28], 'brass', 0, 0.70, 0.8, t0=end - 5.6 * BEAT)
    for j in range(16):
        e.put(snare(rng, 0.15 + 0.72 * (j / 16) ** 1.6), end - (16 - j) * BEAT / 8, -0.1, 0.09, 0.4)
    c = Q.cymbal(rng, 2.2, 1.8, 0.9)
    e.put(c * (np.arange(len(c)) / len(c)) ** 2.4, end - 2.2, 0.25, 0.060, 0.4)
    y = whole + e.out(rng, 2.2, 1.4, 9000.0)
    return y * np.where(t < end, 1.0, np.exp(-(t - end) / 0.35))[:, None]


def won():
    rng = np.random.default_rng(8205)
    flag, salute, sea, over = CUTS['close']
    D = 22.0
    d = Q.Desk(D)
    # 태극기: 호른 하나가 최종장1의 첫머리를 레장조로, 낮은 현이 따라 밝아짐. 우리 전투기가 지나가면 부풀어 오름
    held(rng, d, 'D3', 0.0, salute + 0.2, [(0, 0.012), (1.0, 0.050), (salute, 0.070)], [0.3, 0.5], 'string', 0.4, 0.3, 0.6)
    held(rng, d, 'A3', 0.6, salute + 0.2, [(0.6, 0.0), (2.0, 0.034), (salute, 0.056)], [0.0, 0.25], 'string', 0.4, 0.3, 0.6)
    held(rng, d, 'F#4', 2.2, salute + 0.2, [(2.2, 0.0), (3.6, 0.028), (salute, 0.046)], [-0.5, -0.2], 'string', 0.4, 0.3, 0.6)
    k = salute / 8.3
    sung(rng, d, [(0, 1.5, 'D4'), (1.5, .5, 'F#4'), (2, 2, 'A4'), (4, 1.5, 'B4'), (5.5, .5, 'A4'), (6, 1, 'G4'), (7, 1.2, 'E4')], 0.135, [0.12], 'brass', 0, 0.62, 0.95, 0.05, None, None, 0.10, k / BEAT)
    c = Q.cymbal(rng, 2.6, 1.8, 0.9)
    d.put(c * (np.arange(len(c)) / len(c)) ** 2.4, salute - 2.6, 0.25, 0.055, 0.45)
    # 경례: 현만 남아 따뜻하게
    sung(rng, d, [(0, 1.5, 'F#4'), (1.5, .5, 'G4'), (2, 1.5, 'A4'), (3.5, .5, 'D5'), (4, 1.1, 'C#5')], 0.095, [-0.65, -0.5, -0.35, -0.2, 0.0], 'string', 0, 1.0, 0.65, t0=salute, tempo=(sea - salute) / 5.0 / BEAT)
    for m, g, p in (('D3', 0.060, [0.4, 0.55]), ('A3', 0.044, [0.15, 0.35]), ('D4', 0.034, [-0.1, 0.1])):
        held(rng, d, m, salute, sea, [(salute, 0.8 * g), (sea - 0.8, g), (sea, 1.5 * g)], p, 'string', 0.2, 0.2, 0.6)
    drum(rng, d, salute, 55, 0.40, 0.45, 0.6, 0.0, 0.7)
    for j in range(20):
        g = (j / 20) ** 1.5
        d.put(snare(rng, 0.14 + 0.72 * g), sea - (20 - j) * BEAT / 8, -0.1, 0.085, 0.45)
        drum(rng, d, sea - (20 - j) * BEAT / 8, 73, 0.04 + 0.20 * g, 0.3, 0.5, -0.15, 0.6)
    # 바다: 금관 모두가 이 음악의 가락을 레장조로, 네 마디. 결과 화면까지 남음
    b = BEAT * 1.02
    tune = [(0, 1, 'D4'), (1, 1.5, 'A4'), (2.5, .5, 'G4'), (3, 1, 'F#4'), (4, 1, 'B4'), (5, 1.5, 'D5'), (6.5, .5, 'C#5'), (7, 1, 'A4'), (8, 1, 'G4'), (9, 1, 'B4'), (10, 1, 'E5'), (11, 1, 'C#5'), (12, 5.5, 'D5')]
    sung(rng, d, tune, 0.125, HORNS, 'brass', 0, 1.05, 0.6, t0=sea, tempo=1.02)
    sung(rng, d, tune, 0.060, TRUMPETS, 'brass', 0, 1.35, 0.5, t0=sea, tempo=1.02)
    sung(rng, d, tune, 0.055, [-0.7, -0.55, -0.4, -0.25], 'string', 1, 1.0, 0.55, t0=sea, tempo=1.02)
    for a, e, ch in ((0, 4, 'D2 D3 A3 F#4'), (4, 8, 'G1 G2 D4 B3'), (8, 10, 'E2 E3 B3 G4'), (10, 12, 'A1 A2 E4 C#4'), (12, 17.5, 'D2 D3 A3 F#4 A4')):
        for i, m in enumerate(ch.split()):
            held(rng, d, m if midi(m) > 33 else midi(m) + 12, sea + a * b, sea + e * b - 0.05, 0.064 if i < 2 else 0.042, [0.5, 0.6] if i < 2 else [0.0, 0.25], 'brass' if i < 3 else 'string', 0.03, 0.4, 0.55)
        drum(rng, d, sea + a * b, 55, 0.60, 0.45, 0.8, 0.0, 0.6)
    for q in range(24):                                                           # 행진하는 작은북
        for s, v in ((0, 0.8), (0.5, 0.35), (0.75, 0.42)):
            if q + s < 12:
                d.put(snare(rng, v * 0.8), sea + (q + s) * b + sway(rng), -0.12, 0.070, 0.45)
    d.put(Q.cymbal(rng, 3.6, 1.2), sea, 0.3, 0.080, 0.45)
    d.put(Q.cymbal(rng, 3.8, 1.5), sea + 12 * b, -0.3, 0.090, 0.45)
    y = d.out(rng, 2.8, 1.8, 9000.0)
    return y * Q.line(len(y), [(0, 1), (D - 3.6, 1), (D - 0.05, 0)])[:, None] ** 1.4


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
        parts = M.level_together([M.around(got[k]) * 10 ** (w / 20) for k, w in (('low', 4.0), ('mid', 5.5), ('high', -1.5))], -15.5)      # (숨죽인 층만 들릴 때도 들리게)
        for k, y in zip(('low', 'mid', 'high'), parts):
            M.write('f2_' + k, y, '4')
        print('셋을 다 합치면 %.1f LUFS, 가장 큰 값 %.2f' % (Q.lufs(sum(parts)), Q.peak(sum(parts))))
    for k in ('film', 'won'):
        if k in got:
            y = Q.master(got[k], WANT[k], 0.85)
            y[:32] *= np.linspace(0, 1, 32)[:, None]
            M.write('f2_' + k, y)


if __name__ == '__main__':
    main()
