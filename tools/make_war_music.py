#!/usr/bin/env python3
"""스테이지 8 전쟁의 음악 세 곡을 만듭니다 ((다음 버전), 이 판의 주인이 고름: "전쟁 음악 … 개전, 총반격, 점령에 맞춰 곡이 바뀌면").
세 곡은 한 가락(주제)을 나눠 씁니다. 처음에는 라단조로 낮게, 총반격에서는 넓은 화음 위로, 점령에서는 라장조로 나옵니다. 모두 새로 지은
가락이고, 있는 노래나 군가를 옮기지 않았습니다. 120박, 32마디(64초)씩이고 끝에서 처음으로 이어집니다.
- godot/music/w_open.ogg, w_open2.ogg  개전. 낮은 현의 반복과 북, 9마디부터 호른의 주제. 2는 싸움이 커질 때 얹는 층(금관의 타격, 작은북, 떠는 현)
- godot/music/w_turn.ogg, w_turn2.ogg  국군 총반격. 달리는 현, 호른과 트럼펫의 주제. 2는 평양을 점령한 뒤에 얹는 층(합창, 높은 현, 큰북)
- godot/music/w_win.ogg                점령. 금관과 현과 합창의 라장조 주제, 9마디부터 작은북의 행진(한 박에 한 걸음: 평양의 행진과 같은 빠르기)
악기 소리는 numpy로 만들고(make_queen_music.py의 북·심벌·울림을 함께 씀) 난수는 정해진 시드라 늘 같습니다. 44.1 kHz 스테레오.
  python3 tools/make_war_music.py                 # 모두 (godot/music/)
  python3 tools/make_war_music.py w_win --out 폴더 # 하나만, 다른 곳에 (.wav도 남김)
필요한 것: numpy, scipy, ffmpeg(libvorbis; 다른 곳에 있으면 환경 변수 FFMPEG)."""
import os, subprocess, sys, wave
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from scipy import signal
import make_queen_music as Q

SR = Q.SR; BEAT = 0.5; BAR = 4 * BEAT; BARS = 32; LEN = int(BARS * BAR * SR); TAIL = 7 * SR
OUT = Q.OUT; TAU = 2 * np.pi

# ------------------------------------------------------------------------------------------------- the tune: [(beat, beats, note)]
A = [(0, 1.5, 62), (1.5, .5, 64), (2, 2, 65), (4, 1, 64), (5, 1, 62), (6, 2, 69), (8, 1.5, 70), (9.5, .5, 69), (10, 2, 67), (12, 4, 69),
     (16, 1.5, 74), (17.5, .5, 72), (18, 2, 70), (20, 1, 69), (21, 1, 67), (22, 2, 65), (24, 1.5, 67), (25.5, .5, 65), (26, 2, 64), (28, 4, 62)]
B = [(0, 3, 77), (3, 1, 76), (4, 2, 76), (6, 2, 72), (8, 3, 74), (11, 1, 69), (12, 2, 69), (14, 2, 72), (16, 2, 74), (18, 2, 77), (20, 2, 76), (22, 2, 79), (24, 4, 81), (28, 4, 76)]
def major(l): return [(b, d, m + (1 if m % 12 in (0, 5, 10) else 0)) for b, d, m in l]
def move(l, by): return [(b, d, m + by) for b, d, m in l]
# a chord: its bass (octave 2) and its three notes
C = {'Dm': (38, (62, 65, 69)), 'Am': (45, (60, 64, 69)), 'Gm': (43, (62, 67, 70)), 'Bb': (46, (62, 65, 70)), 'F': (41, (60, 65, 69)), 'C': (36, (60, 64, 67)), 'A': (45, (61, 64, 69)), 'Eb': (39, (63, 67, 70)),
     'D': (38, (62, 66, 69)), 'G': (43, (62, 67, 71)), 'Bm': (47, (62, 66, 71)), 'D/F#': (42, (62, 66, 69)), 'Em': (40, (64, 67, 71)), 'F#m': (42, (61, 66, 69)), 'D/A': (45, (62, 66, 69))}

class Bus:
    """one kind of player: what is put on it goes through one body and one share of the hall"""
    def __init__(b, wet=0.4, curve=None): b.x = np.zeros((LEN + TAIL, 2)); b.wet = wet; b.curve = curve
    def put(b, y, at, pan=0.0, g=1.0):
        i = int(at * SR); m = min(len(y), len(b.x) - i)
        if m <= 0: return
        a = (pan * 0.75 + 1) * np.pi / 4; b.x[i:i + m, 0] += y[:m] * np.cos(a) * g; b.x[i:i + m, 1] += y[:m] * np.sin(a) * g
def blend(buses, seed):
    """the buses in one hall, and the last notes' ringing laid over the beginning, so that it goes round"""
    dry = np.zeros((LEN + TAIL, 2)); hall = np.zeros_like(dry)
    for b in buses:
        x = b.x if b.curve is None else np.stack([Q.shape(b.x[:, c], b.curve) for c in range(2)], 1); dry += x; hall += x * b.wet
    y = dry + Q.conv(hall, Q.hall_ir(np.random.default_rng(seed), 2.6, 1.7, 9000.0)); o = y[:LEN].copy(); o[:TAIL] += y[LEN:]; return o

_tab = {}
def table(m, tilt, top, soft=0.35):
    k = (m, tilt, top)
    if k not in _tab:
        f = Q.hz(m); N = 2048; h = np.arange(1, min(N // 2, max(2, int(top / f))) + 0.0); s = np.zeros(N // 2 + 1, complex); s[1:len(h) + 1] = h ** -tilt * np.clip((top - h * f) / (soft * top), 0, 1) ** 0.7 * np.exp(-1j * (np.pi / 2 + 0.6 * np.sqrt(h)))
        t = np.fft.irfft(s * N / 2, N); t /= Q.rms(t); _tab[k] = np.append(t, t[0])
    return _tab[k]
def section(rng, bus, m, at, dur, g, pans, tilt=0.95, top=9000, att=0.06, rel=0.18, vib=(5.4, 10.0), swell=0.0, tremble=0.0, spread=6.0, fall=0.0):
    """players of one kind on one note. swell: how much louder at its end; fall: how quickly it dies away (a short bow, a stab)"""
    n = int((dur + rel) * SR); t = np.arange(n) / SR; e = np.clip(t / att, 0, 1) ** 0.8 * np.clip((dur + rel - t) / rel, 0, 1) ** 1.3 * (1 + swell * np.clip(t / dur, 0, 1) - swell * 0.5)
    if fall > 0: e *= np.exp(-t / fall)
    tab = table(m, tilt, top); f = Q.hz(m); N = len(tab) - 1; xs = np.arange(N + 1)
    for p in pans:
        v = np.sin(TAU * vib[0] * rng.uniform(0.92, 1.08) * t + rng.uniform(0, 6.28)) * np.clip((t - 0.15) / 0.35, 0, 1); ph = np.cumsum(f * 2.0 ** ((rng.normal(0, spread) + vib[1] * v) / 1200)) / SR + rng.uniform()
        y = np.interp((ph % 1.0) * N, xs, tab) * e
        if tremble > 0: y *= 1 - tremble * (0.5 + 0.5 * np.sin(TAU * rng.uniform(11, 13) * t + rng.uniform(0, 6.28)))
        bus.put(y, at + rng.uniform(0, 0.012), p, g / np.sqrt(len(pans)))
def line(rng, bus, notes, bar, g, pans, **k):
    """a tune from a bar on; long notes swell, and each is held into the next"""
    for b, d, m in notes: section(rng, bus, m, bar * BAR + b * BEAT, d * BEAT * 0.97, g, pans, swell=0.35 if d >= 2 else 0.0, **k)

VOICE = [(60, -12), (200, -3), (450, 0), (700, 6), (900, 1), (1150, 4), (1600, -8), (2300, -10), (2850, -2), (3400, -8), (5000, -20), (9000, -36), (20000, -60)]
HORN = [(40, -8), (110, 0), (300, 2), (600, 1), (1100, -3), (2000, -9), (4000, -18), (9000, -34), (20000, -60)]
TRUMPET = [(60, -20), (250, -4), (600, 0), (1200, 3), (2400, 2), (4000, -3), (7000, -12), (12000, -24), (20000, -50)]
WIDE = [-0.8, -0.6, -0.4, -0.2, 0.0, 0.2]; LOW = [0.25, 0.4, 0.55, 0.7]; MID = [-0.15, 0.05, 0.25]

class Band:
    def __init__(b, seed):
        b.r = np.random.default_rng(seed); b.hi = Bus(0.42, Q.VIOLIN); b.lo = Bus(0.30, Q.CELLO); b.horn = Bus(0.55, HORN); b.tpt = Bus(0.45, TRUMPET); b.voice = Bus(0.7, VOICE); b.drum = Bus(0.35); b.all = [b.hi, b.lo, b.horn, b.tpt, b.voice, b.drum]
        r = b.r; b.big = [Q.skin(r, f, 2.2, 0.5, 0.75) for f in (43.0, 46.0, 52.0)]; b.tom = [Q.skin(r, f, 1.1, 0.24, 0.8) for f in (78.0, 88.0, 99.0)]; b.crash_ = Q.cymbal(r, 4.5, 1.3); b.snares = [b._snare() for _ in range(6)]
    def _snare(b):
        n = int(0.26 * SR); t = np.arange(n) / SR; r = b.r; return (Q.noise(r, n, 1400, 9000) * np.exp(-t / 0.055) * 0.8 + Q.noise(r, n, 300, 1500) * np.exp(-t / 0.03) * 0.5 + np.sin(TAU * r.uniform(185, 196) * t) * np.exp(-t / 0.045) * 1.1) * np.clip(t / 0.001, 0, 1)
    def boom(b, at, g, i=None): b.drum.put(b.big[b.r.integers(3) if i is None else i], at, b.r.uniform(-0.1, 0.1), g * 0.42)
    def tok(b, at, g): b.drum.put(b.tom[b.r.integers(3)], at, b.r.uniform(-0.5, 0.5), g * 0.30)
    def snare(b, at, g): b.drum.put(b.snares[b.r.integers(6)], max(0.0, at + b.r.uniform(-0.003, 0.003)), -0.12, g * 0.16)
    def crash(b, at, g): b.drum.put(b.crash_, at, 0.35, g * 0.085)
    def roll(b, end, secs, g):
        """a cymbal and the drums that fill up to a bar line"""
        n = int(secs * SR); u = np.linspace(0, 1, n); c = Q.cymbal(b.r, secs, 4.0, 0.5); b.drum.put(c * u ** 2.2, end - secs, -0.3, g * 0.075); at = end - secs
        while at < end - 0.04: u = 1 - (end - at) / secs; b.snare(at, g * (0.12 + 0.9 * u ** 2)); at += BEAT / 4
        for q in range(8): b.tok(end - (8 - q) * BEAT / 4, g * (0.35 + q * 0.08))
    def kettle(b, m, at, g): b.drum.put(Q.skin(b.r, Q.hz(m), 1.6, 0.4, 0.5), at, -0.2, g * 0.30)
    def march(b, bar, g, last=False):
        """the parade's side drums: a bar of the step's beat, the fourth with a roll"""
        for q, v in [(0, 1.0), (1.5, .45), (1.75, .5), (2, .9), (3, .8), (3.25, .35), (3.5, .6), (3.75, .4)] if not last else [(0, 1.0), (1, .8)] + [(2 + i / 6, .35 + i * .05) for i in range(12)]: b.snare(bar * BAR + q * BEAT, g * v)
        for q in (0, 2): b.boom(bar * BAR + q * BEAT, g * (0.75 if q == 0 else 0.5), 1)
    def pad(b, bus, chord, bar, bars, g, pans, up=0, **k):
        for m in C[chord][1]: section(b.r, bus, m + up, bar * BAR, bars * BAR * 0.98, g, pans, att=0.25, rel=0.5, **k)
    def bass(b, chord, bar, bars, g, **k):
        m = C[chord][0]
        for q in (m, m - 12 if m > 40 else m + 12): section(b.r, b.lo, q, bar * BAR, bars * BAR * 0.98, g, LOW, tilt=1.0, top=4500, att=0.08, rel=0.3, **k)
    def run(b, chord, bar, g, sixteen=False, up=0):
        """the strings' running figure under it all: short bows"""
        ro, tr = C[chord]; ro += 12; third = ro + (min((x - ro) % 12 for x in tr if (x - ro) % 12 in (3, 4)) if any((x - ro) % 12 in (3, 4) for x in tr) else 5)
        pat = [ro, ro, ro + 7, ro, ro + 12, ro, ro + 7, third] if not sixteen else [ro, ro + 7, ro + 12, ro + 7, third + 12, ro + 7, ro + 12, ro + 7] * 2; step = BEAT / (4 if sixteen else 2)
        for i, m in enumerate(pat): v = 1.0 if i % 4 == 0 else 0.68; section(b.r, b.hi if sixteen else b.lo, m + up, bar * BAR + i * step, step * 0.7, g * v, MID if sixteen else LOW, tilt=0.9, top=7500, att=0.008, rel=0.07, vib=(5, 2.0), fall=0.13)
    def out(b, seed): return blend(b.all, seed)

def open_():
    """the war begins: 1-8 the figure alone and the heart under it; 9-16 the tune, low; 17-24 brass going down by halves; 25-32 the tune over all"""
    b = Band(8101); h = Band(8102); r = b.r
    PA = ['Dm', 'Am', 'Gm', 'Dm', 'Bb', 'F', 'Gm', 'Dm']; chords = ['Dm', 'Dm', 'Bb', 'Bb', 'Gm', 'Gm', 'Eb', 'A'] + PA + ['Dm', 'Dm', 'Bb', 'Bb', 'Gm', 'Eb', 'A', 'A'] + PA
    for i, c in enumerate(chords):
        b.run(c, i, 0.15 if i < 8 else 0.17); b.bass(c, i, 1, 0.05 if i < 4 else 0.085)
        if i >= 4: b.pad(b.hi, c, i, 1, 0.040 if i < 8 else 0.055, [-0.6, -0.3, 0.3], tremble=0.6)
        for q, v in ((0, 1.0), (0.75, 0.5), (2.5, 0.45)): b.boom(i * BAR + q * BEAT, v * (0.55 if i < 8 else 0.8))
        if i % 8 == 0 and i > 0: b.crash(i * BAR, 0.6)
        if i in (7, 23): b.roll((i + 1) * BAR, BAR * 1.5, 0.6)
        # over it when the fight is on: blows of the brass, the side drums, the high strings shaking
        ro, tr = C[c]
        for q in ((0, 2.5) if i % 2 == 0 else (0, 1.5, 3)):
            for m in (ro, ro + 12) + tr[:2]: section(h.r, h.horn, m, i * BAR + q * BEAT, 0.24, 0.13, [0.1, 0.35, 0.55], tilt=0.55, top=6000, att=0.015, rel=0.12, fall=0.28)
        for q in range(16): h.snare(i * BAR + q * BEAT / 4, 0.75 if q in (0, 6, 12) else 0.22)
        for q in (0, 1, 1.5, 2.5, 3, 3.5): h.tok(i * BAR + q * BEAT, 0.8)
        h.pad(h.hi, c, i, 1, 0.055, WIDE, up=12, tremble=0.85); section(h.r, h.hi, tr[2] + 12, i * BAR, BAR * 0.98, 0.06, WIDE, tremble=0.85, swell=0.5)
    line(r, b.horn, A, 8, 0.17, [0.0, 0.2, 0.4], tilt=0.8, top=4500, vib=(5, 4)); line(r, b.lo, move(A, -12), 8, 0.12, LOW, tilt=0.95, top=6000)
    for i, m in enumerate((50, 49, 48, 47, 46, 45, 45, 45)):   # down by halves
        for q in (0, 7, 12): section(r, b.horn, m + q - (12 if q == 0 else 0), (16 + i) * BAR, BAR * 0.95, 0.10, [0.15, 0.4, 0.6], tilt=0.7, top=5000, att=0.05, swell=0.6)
    line(r, b.horn, A, 24, 0.20, [-0.1, 0.1, 0.3, 0.5], tilt=0.65, top=5500, vib=(5, 4)); line(r, b.hi, move(A, 12), 24, 0.12, WIDE, tilt=0.95, top=9000); line(r, b.lo, move(A, -12), 24, 0.13, LOW, tilt=0.9, top=6000)
    return b.out(1), h.out(2)

def turn():
    """the counter-attack: 1-8 the tune in the horns over the running strings; 9-16 trumpets and violins; 17-24 it opens; 25-32 all"""
    b = Band(8201); h = Band(8202); r = b.r; PA = ['Bb', 'F', 'Gm', 'Dm', 'Bb', 'F', 'C', 'Dm']; chords = PA + PA + ['Bb', 'C', 'Dm', 'F', 'Bb', 'C', 'A', 'A'] + PA[:-1] + ['D']
    for i, c in enumerate(chords):
        full = i >= 8; b.run(c, i, 0.15); b.run(c, i, 0.095, True); b.bass(c, i, 1, 0.11); b.pad(b.horn, c, i, 1, 0.075 if full else 0.05, [0.1, 0.3, 0.5], up=-12, tilt=0.8, top=3500); b.pad(b.hi, c, i, 1, 0.06, [-0.5, -0.2, 0.2])
        for q, v in ((0, 1.0), (1.5, .55), (2, .7), (3, .5), (3.5, .6)): b.boom(i * BAR + q * BEAT, v * 0.8)
        for q in range(16): b.snare(i * BAR + q * BEAT / 4, 0.62 if q in (4, 12) else (0.32 if q % 2 == 0 else 0.16))
        if i % 8 == 0: b.crash(i * BAR, 1.0); b.kettle(C[c][0], i * BAR, 1.0)
        if i % 8 == 7: b.roll((i + 1) * BAR, BAR, 0.8)
        # once Pyongyang is taken: the choir, the drums doubled
        h.pad(h.voice, c, i, 1, 0.12, WIDE + [0.4, 0.6], tilt=0.7, top=6000, vib=(5.2, 22), spread=11); section(h.r, h.voice, C[c][0] + 12, i * BAR, BAR * .98, 0.14, [0.0, 0.3, 0.5, 0.7], tilt=0.7, top=4000, att=0.12, spread=11, vib=(5, 18))
        for q in (0, .5, 1, 1.75, 2, 2.5, 3, 3.25, 3.75): h.tok(i * BAR + q * BEAT, 0.8)
        if i % 4 == 0: h.crash(i * BAR, 0.6)
    T = dict(tilt=0.55, top=8000, att=0.03, vib=(5.2, 6)); H = dict(tilt=0.7, top=5000, att=0.04, vib=(5, 4)); S = dict(tilt=0.92, top=9500)
    for bar, l in ((0, A), (8, A), (16, move(B, -12)), (24, A)): line(r, b.horn, l, bar, 0.24, [0.0, 0.2, 0.4, 0.55], **H)
    for bar, l in ((8, A), (16, B), (24, move(A, 12))): line(r, b.hi, move(l, 12) if l is A else l, bar, 0.17, WIDE, **S)
    for bar, l in ((8, A), (16, move(B, -12)), (24, A)): line(r, b.tpt, l, bar, 0.12, [-0.1, 0.1, 0.3], **T)
    for bar, l in ((0, move(A, 12)), (8, move(A, 12)), (16, B), (24, move(A, 12))): line(h.r, h.voice, l, bar, 0.15, WIDE, tilt=0.65, top=6500, vib=(5.4, 24), spread=11, att=0.09)
    return b.out(3), h.out(4)

def win():
    """all of it is taken: 1-8 the tune in the major, broad; 9-16 the march begins under the strings; 17-24 the parade; 25-32 it opens, and round"""
    b = Band(8301); r = b.r; PA = ['D', 'A', 'G', 'D', 'Bm', 'D/F#', 'A', 'D']; PB = ['D', 'A', 'Bm', 'F#m', 'G', 'A', 'D/A', 'A']; chords = PA + PB + PA + PB; a = major(A); o = major(B)
    for i, c in enumerate(chords):
        s = i // 8; broad = s in (0, 3); b.bass(c, i, 1, 0.11); b.pad(b.horn, c, i, 1, 0.11 if broad else 0.06, [0.1, 0.3, 0.5], up=-12, tilt=0.75, top=4000); b.pad(b.hi, c, i, 1, 0.075, [-0.6, -0.3, 0.0, 0.3])
        if broad: b.pad(b.voice, c, i, 1, 0.12, WIDE + [0.4, 0.6], tilt=0.7, top=6000, vib=(5.2, 22), spread=11)
        if s >= 1: b.march(i, 0.9 if s < 3 else 1.0, i % 4 == 3)
        else: b.kettle(C[c][0], i * BAR, 0.9); b.boom(i * BAR, 0.7); b.kettle(C[c][0], i * BAR + 3 * BEAT, 0.5)
        if s == 2:   # off the beat, as a march has it
            for q in (0.5, 1.5, 2.5, 3.5):
                for m in C[c][1]: section(r, b.horn, m, i * BAR + q * BEAT, 0.13, 0.055, [0.2, 0.45], tilt=0.6, top=4500, att=0.012, rel=0.08)
        if i % 8 == 0: b.crash(i * BAR, 1.1)
        if i % 8 == 4: b.crash(i * BAR, 0.5)
        if i in (7, 31): b.roll((i + 1) * BAR, BAR, 0.7)
    T = dict(tilt=0.55, top=8500, att=0.03, vib=(5.2, 6)); H = dict(tilt=0.72, top=4800, att=0.05, vib=(5, 4)); S = dict(tilt=0.92, top=9500)
    line(r, b.horn, a, 0, 0.23, [0.0, 0.2, 0.4, 0.55], **H); line(r, b.tpt, a, 0, 0.11, [-0.1, 0.1, 0.3], **T); line(r, b.hi, move(a, 12), 0, 0.17, WIDE, **S); line(r, b.voice, move(a, 12), 0, 0.12, WIDE, tilt=0.65, top=6500, vib=(5.4, 24), spread=11, att=0.09)
    line(r, b.hi, o, 8, 0.18, WIDE, **S); line(r, b.lo, move(o, -24), 8, 0.12, LOW, tilt=0.95, top=6000); line(r, b.horn, move(o, -12), 8, 0.10, [0.2, 0.4], **H)
    line(r, b.tpt, a, 16, 0.19, [-0.2, 0.0, 0.2, 0.35], **T); line(r, b.horn, move(a, -12), 16, 0.18, [0.3, 0.5, 0.65], tilt=0.6, top=4800, att=0.03, vib=(5, 3)); line(r, b.hi, move(a, 24), 16, 0.055, [-0.7, -0.5], tilt=1.5, top=11000, vib=(5.6, 8))   # (the fifes, high over it)
    line(r, b.hi, o, 24, 0.18, WIDE, **S); line(r, b.tpt, move(o, -12), 24, 0.15, [-0.1, 0.1, 0.3], **T); line(r, b.horn, move(o, -12), 24, 0.19, [0.0, 0.2, 0.4, 0.55], **H); line(r, b.voice, o, 24, 0.13, WIDE, tilt=0.65, top=6500, vib=(5.4, 24), spread=11, att=0.09)
    return (b.out(5),)

SONGS = {'w_open': (open_, (-17.5, -19.0)), 'w_turn': (turn, (-15.5, -18.5)), 'w_win': (win, (-15.0,))}
def write(y, name, out, keep):
    wav = os.path.join(out, name + '.wav')
    with wave.open(wav, 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(y + np.random.default_rng(1).uniform(-0.5, 0.5, y.shape) / 32768, -1, 1) * 32767).round().astype('<i2').tobytes())
    ogg = os.path.join(out, name + '.ogg'); subprocess.run([os.environ.get('FFMPEG', 'ffmpeg'), '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '4', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', ogg], check=True)
    if not keep: os.remove(wav)
    seam = np.abs(y[0] - y[-1]).max(); print('%-8s %.3f s  %.1f LUFS  가장 큰 값 %.2f  이음매 %.3f  %.0f KB' % (name, len(y) / SR, Q.lufs(y), Q.peak(y), seam, os.path.getsize(ogg) / 1024), flush=True)
def main():
    a = sys.argv[1:]; keep = '--out' in a; out = os.path.abspath(a[a.index('--out') + 1]) if keep else OUT; os.makedirs(out, exist_ok=True); only = [s for s in SONGS if s in a]
    for name, (make, want) in SONGS.items():
        if only and name not in only: continue
        for i, y in enumerate(make()):
            y = Q.master(np.concatenate([y[-4 * SR:], y, y[:2 * SR]]), want[i], 0.85)[4 * SR:4 * SR + LEN]   # (mastered with what comes before and after it as it goes round)
            write(y, name + ('2' if i else ''), out, keep)
if __name__ == '__main__': main()
