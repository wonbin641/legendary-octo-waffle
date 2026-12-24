#!/usr/bin/env python3
"""4-2 여왕벌드론이 스킬을 쓸 때 나오는 BGM 두 곡을 만듭니다 (1.102.0, 이 판의 주인의 말 "스킬쓸때 bgm도 동영상처럼 나오게해").
주인이 준 영상 둘의 음악을 음표까지 받아 적어(반의반음 간격의 스펙트럼으로 잼) 같은 가락과 화음, 같은 악기로 새로 연주합니다. 영상의
소리를 잘라 넣지 않습니다(주인의 영상은 이 공개 저장소에 두지 않음).
- godot/music/q_charge.ogg  창으로 돌진하는 스킬. 영상: 올림다단조의 낮은 지속음(C#2, G#2) 위로 현과 관이 옥타브로 C# - E - F# - G를 천천히
    오르고(0.55~7.5초), 날아가는 순간 라장조로 열리며(베이스 A) A - D - F#. 게임의 돌진은 기 모으기 1.7초와 떨기 1.3초 뒤에 날아가므로
    오르는 부분을 3.0초로 줄이고, 여는 화음을 3.0초(날아가는 순간)에 맞췄습니다. 오르는 끝에 큰북의 떨림과 심벌이 차오릅니다.
- godot/music/q_honey.ogg   꿀을 먹는 스킬. 영상: 하프가 화음을 하나씩 뜯고(F, A, A, A7, D) 플루트가 A5 - G5 - F5 - E5 - C#5 - B4 - A4 - E5 - G5 -
    F#5 - D5 - F#5 - A5를 노래합니다. 게임에서는 라장조로 풀리는 자리가 여왕벌이 "음~" 하고 초록 기운이 도는 4.5초에 오도록 줄였습니다.
두 곡 모두 한 번만 나오고 끝까지 가면 스스로 여리게 끝납니다. 44.1 kHz 스테레오, 악기 소리는 모두 numpy로 만듭니다(난수는 정해진 시드라 늘 같음).
  python3 tools/make_queen_music.py                    # 두 곡 (godot/music/)
  python3 tools/make_queen_music.py --out 폴더         # 다른 곳에 (먼저 들어 보기; .wav도 남김)
필요한 것: numpy, scipy, ffmpeg(libvorbis)."""
import os, subprocess, sys, wave
sys.dont_write_bytecode = True
import numpy as np
from scipy import signal

SR = 44100; TAU = 2 * np.pi
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'music')

def midi(s):
    n = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}[s[0]]; i = 1
    while s[i] in '#b': n += 1 if s[i] == '#' else -1; i += 1
    return n + 12 * (int(s[i:]) + 1)
def hz(s): return 440.0 * 2.0 ** (((midi(s) if isinstance(s, str) else s) - 69) / 12.0)
def T(n): return np.arange(n) / SR
def rms(x): return float(np.sqrt(np.mean(np.square(x))) + 1e-12)
def line(n, pts, ease=0.0):
    y = np.interp(T(n), [p[0] for p in pts], [p[1] for p in pts])
    if ease > 0: k = int(ease * SR) | 1; w = np.hanning(k + 2)[1:-1]; y = np.convolve(np.pad(y, k // 2, 'edge'), w / w.sum(), 'valid')
    return y
def wander(rng, n, rate):
    k = max(8, int(n * rate * 2.2 / SR) + 8); y = np.interp(np.linspace(0, k - 5, n), np.arange(k), np.convolve(rng.standard_normal(k + 2), [0.25, 0.5, 0.25], 'valid')); return y / rms(y)
def band(x, lo, hi, order=2):
    if lo <= 0: sos = signal.butter(order, hi, 'lowpass', fs=SR, output='sos')
    elif hi >= SR / 2: sos = signal.butter(order, lo, 'highpass', fs=SR, output='sos')
    else: sos = signal.butter(order, [lo, hi], 'bandpass', fs=SR, output='sos')
    return signal.sosfilt(sos, x)
def noise(rng, n, lo, hi): b = band(rng.standard_normal(n + 512), lo, hi)[512:]; return b / rms(b)
def shape(x, curve):
    """x through an instrument's body: curve [(Hz, dB)]"""
    m = signal.fftconvolve; n = len(x); f = np.fft.rfftfreq(2 * n, 1 / SR); g = np.interp(np.log2(np.maximum(f, 10.0)), np.log2([c[0] for c in curve]), [c[1] for c in curve]); return np.fft.irfft(np.fft.rfft(x, 2 * n) * 10 ** (g / 20), 2 * n)[:n]

class Desk:
    """two ears, and how much of each player the hall hears"""
    def __init__(d, seconds, width=0.75): d.width = width; d.n = int(seconds * SR); d.dry = np.zeros((d.n, 2)); d.hall = np.zeros((d.n, 2))
    def put(d, x, at, pan=0.0, gain=1.0, wet=0.35):
        i = int(round(at * SR)); m = min(len(x), d.n - i)
        if m <= 0: return
        pan = pan * d.width; a = (pan + 1) * np.pi / 4; late = int(abs(pan) * 0.00045 * SR)   # (nearer one ear: louder there, and there first)
        for c, g in ((0, np.cos(a)), (1, np.sin(a))):
            w = late if (c == 0) == (pan > 0) else 0; k = min(m, d.n - i - w); d.dry[i + w:i + w + k, c] += x[:k] * g * gain; d.hall[i + w:i + w + k, c] += x[:k] * g * gain * wet
    def out(d, rng, low, high, dark): return d.dry + conv(d.hall, hall_ir(rng, low, high, dark))

def hall_ir(rng, low, high, dark):
    """a concert hall: a few early walls, then a tail that rings low s at the bottom and high s at the top"""
    n = int(low * 1.25 * SR); t = T(n); y = np.zeros((n, 2))
    for c in range(2):
        for lo, hi, rt in [(60, 300, low), (300, 1200, 0.5 * (low + high) + 0.15), (1200, 4000, high), (4000, dark, high * 0.55)]: y[:, c] += noise(rng, n, lo, hi) * np.sqrt((min(hi, 9000) - lo) / 4000.0) * np.exp(-6.9 * t / rt) * np.clip((t - 0.022) / 0.05, 0, 1)
        for at, g in [(0.013, 0.55), (0.021, 0.45), (0.029, 0.42), (0.037, 0.33), (0.048, 0.30), (0.061, 0.22)]: y[int((at + rng.uniform(-0.002, 0.002)) * SR), c] += g * 9.0 * rng.choice([-1, 1])
    return y / np.sqrt((y ** 2).sum(0).mean())
def conv(x, ir): return np.stack([signal.fftconvolve(x[:, c], ir[:, c])[:len(x)] for c in range(2)], 1)

# ---------------------------------------------------------------------------------------------------- the instruments
def harp(rng, f, vel, ring=1.0, stop=99.0):
    """a concert harp's string, plucked near its middle with the flesh of the finger (the film's: the even overtones all but missing,
    the third and the fifth far under): each overtone two swings of the string a hair apart, the high ones gone first. stop: when the
    hand is laid on it (a string that does not belong to the next chord)"""
    tau = float(np.clip(1.05 * (262.0 / f) ** 0.45, 0.42, 1.9)) * ring; n = int(min(4.5, 5.5 * tau) * SR); t = T(n); y = np.zeros(n); at = 0.455 + rng.uniform(-0.012, 0.012)
    for h in range(1, min(18, int(15000 / f)) + 1):
        fh = f * h * np.sqrt(1 + 0.00009 * h * h); a = abs(np.sin(np.pi * h * at)) / h ** (2.05 - 0.35 * vel) * (1.0 if h != 2 else 1.5); d = tau / (1 + 0.32 * (h - 1) ** 1.15)
        y += a * (np.sin(TAU * fh * t + rng.uniform(0, 0.5)) * np.exp(-t / d) * 0.72 + np.sin(TAU * (fh + rng.uniform(0.15, 0.5)) * t + rng.uniform(0, 0.5)) * np.exp(-t / (d * 1.9)) * 0.28)
    y *= np.clip(t / 0.0035, 0, 1) ** 0.7
    k = int(0.05 * SR); u = T(k); y[:k] += (noise(rng, k, 180, 900) * np.exp(-u / 0.010) * 0.10 + noise(rng, k, 900, 5200) * np.exp(-u / 0.0035) * 0.045) * (0.5 + vel)   # (the finger off the string, the soundboard's knock)
    return y * vel * np.where(t < stop, 1.0, np.exp(-np.clip(t - stop, 0, None) / 0.085))

def flute(rng, notes, seconds, breath=0.060):
    """one flute, one line: notes [(from, to, name, how loud)], slurred. The film's: overtones 9, 14, 25 and 31 dB under, a vibrato of
    4.7 a second, a few cents deep but plain in the tone's brightness"""
    n = int(seconds * SR); t = T(n); f = np.zeros(n); a = np.zeros(n); last = hz(notes[0][2])
    pts = [(0.0, np.log2(last))]; lev = [(0.0, 0.0)]
    for i, (s, e, m, g) in enumerate(notes):
        lf = np.log2(hz(m)); pts += [(s + 0.001, pts[-1][1]), (s + 0.016, lf), (e, lf)]
        joined = i > 0 and s - notes[i - 1][1] < 0.02; lev += [(s, lev[-1][1] * 0.72 if joined else 0.0), (s + (0.045 if joined else 0.075), g * 0.92), (s + 0.4 * (e - s), g), (e - 0.03 if i + 1 < len(notes) else e, g * 0.86)]
    lev += [(notes[-1][1] + 0.55, 0.0)]; f = 2.0 ** line(n, pts, 0.011); a = line(n, lev, 0.026)
    deep = np.zeros(n)   # (the vibrato comes in once a note has settled)
    for s, e, m, g in notes: k = (t >= s) & (t < e + (0.5 if (s, e, m, g) == notes[-1] else 0.0)); deep[k] = np.clip((t[k] - s - 0.16) / 0.35, 0, 1)
    deep = np.convolve(deep, np.hanning(4001) / np.hanning(4001).sum(), 'same'); rate = 4.75 + 0.25 * wander(rng, n, 1.5); vib = np.sin(TAU * np.cumsum(rate) / SR) * deep
    ph = TAU * np.cumsum(f * 2.0 ** ((8.0 * vib + 2.0 * wander(rng, n, 5)) / 1200)) / SR; blow = np.clip(a, 0, None); y = np.zeros(n)
    for h, d in enumerate([0, -9, -14, -24.5, -31, -38, -43, -50], 1): y += 10 ** (d / 20) * (0.55 + 0.45 * blow) ** (h - 1) * (1 + (0.10 + 0.13 * min(h - 1, 3)) * vib) * np.sin(h * ph + 0.7 * h * h) * np.clip((15000 - h * f) / 2000, 0, 1)
    x = y * blow
    air = noise(rng, n, 1500, 9000) * 0.55 + noise(rng, n, 500, 2200) * 0.5; x += breath * air * blow * (1 + 0.35 * vib)
    for i, (s, e, m, g) in enumerate(notes):   # the tongue, or the fingers coming down
        k = int(0.06 * SR); i0 = int(s * SR); u = T(k); c = noise(rng, k, hz(m) * 1.6, min(12000, hz(m) * 6)) * np.exp(-u / 0.014) * (0.10 if i == 0 or s - notes[i - 1][1] >= 0.02 else 0.03) * g; x[i0:i0 + k] += c[:max(0, n - i0)]
    return x

def bowed(rng, n, f, amp, seats, tilt, top, vib=(5.6, 13.0), rosin=0.03, spread=6.0, tremble=0.0):
    """a section of bowed strings on one line: f the pitch and amp the loudness along it. seats [(pan)], one player each: a tuning, a
    vibrato and a bow of their own. Every overtone up to top, falling as 1/h^tilt. Gives [(pan, sound)]"""
    out = []; still = f.max() / f.min() < 1.6   # (a line that hardly moves: one swing of the string read from a table; a tune: overtone by overtone, each let in as far as the note's height leaves room)
    if still: N = 4096; h = np.arange(1, max(1, int(top / (f.max() * 1.02))) + 1.0); spec = np.zeros(N // 2 + 1, complex); spec[1:len(h) + 1] = h ** -tilt * np.clip((top - h * f.max()) / (0.35 * top), 0, 1) ** 0.7 * (N / 2) * -1j; tab = np.fft.irfft(spec, N); tab /= rms(tab); tab = np.append(tab, tab[0])
    else: room = [h ** -tilt * np.clip((top - h * f) / (0.35 * top), 0, 1) ** 0.7 for h in range(1, int(top / f.min()) + 1)]
    for pan in seats:
        cents = rng.normal(0, spread) + 3.0 * wander(rng, n, 0.8); r = vib[0] * rng.uniform(0.9, 1.1); depth = vib[1] * rng.uniform(0.7, 1.25); v = np.sin(TAU * np.cumsum(r * (1 + 0.06 * wander(rng, n, 1.2))) / SR + rng.uniform(0, 6.28)) * np.clip((T(n) - rng.uniform(0.05, 0.2)) / 0.35, 0, 1)
        lag = int(rng.uniform(0, 0.022) * SR); fp = np.concatenate([np.full(lag, f[0]), f[:n - lag]]); ap = np.concatenate([np.zeros(lag), amp[:n - lag]])
        ph = np.cumsum(fp * 2.0 ** ((cents + depth * v) / 1200)) / SR + rng.uniform()
        if still: x = (ph % 1.0) * N; i = np.minimum(x.astype(np.int64), N - 1); w = x - i; y = tab[i] * (1 - w) + tab[i + 1] * w
        else: y = sum(g * np.sin(TAU * ((h * ph) % 1.0)) for h, g in enumerate(room, 1)); y /= rms(y)
        bow = 1 + 0.10 * wander(rng, n, 9) + 0.10 * v
        if tremble > 0: bow *= 1 - tremble * (0.5 + 0.5 * np.sin(TAU * np.cumsum(11.5 + 0.9 * wander(rng, n, 2)) / SR + rng.uniform(0, 6.28))) ** 1.5
        y = y * bow + 1.7 * rosin * noise(rng, n, 2200, 12000) * (0.6 + 0.4 * np.abs(y)); out.append((pan, y * ap))
    return out
VIOLIN = [(60, -30), (180, -8), (280, 1), (400, -1), (500, 3), (700, 0), (1100, -2), (1700, -3), (2400, 1.5), (3300, 0), (4500, -3), (7000, -8), (12000, -15), (20000, -34)]
CELLO = [(30, -8), (60, 0), (105, 3), (180, 2), (250, 0), (500, -2), (900, -4), (1600, -5), (2400, -7), (4000, -14), (8000, -26), (20000, -44)]

def brass(rng, n, f, amp, seats, bright=1.0, edge=1300.0):
    """horns and trombones on one line: soft they are round, loud they blaze: every overtone comes in later than the one below it"""
    out = []
    for pan in seats:
        cents = rng.normal(0, 4.5) + 2.5 * wander(rng, n, 0.9); lag = int(rng.uniform(0, 0.02) * SR); fp = np.concatenate([np.full(lag, f[0]), f[:n - lag]]); ap = np.concatenate([np.zeros(lag), amp[:n - lag]]); v = np.sin(TAU * 5.0 * rng.uniform(0.9, 1.1) * T(n) + rng.uniform(0, 6)) * np.clip((T(n) - 0.5) / 0.6, 0, 1)
        ph = TAU * np.cumsum(fp * 2.0 ** ((cents + 5 * v) / 1200)) / SR; y = np.zeros(n); force = np.clip(ap, 0, 1)
        for h in range(1, int(9000 / f.min()) + 1): fh = h * fp; cut = edge * (0.35 + 1.9 * bright * force); y += np.sin(h * ph + 0.35 * h) / h ** 0.55 / (1 + (fh / cut) ** 2.6) * np.clip((10000 - fh) / 2500, 0, 1)
        y /= max(1e-6, rms(y[ap > 0.3]) if (ap > 0.3).any() else rms(y)); y += 0.012 * noise(rng, n, 300, 2500); out.append((pan, y * ap))
    return out

def skin(rng, f, sec, tau, hard=0.5):
    """a kettledrum or a great drum struck"""
    n = int(sec * SR); t = T(n); y = np.zeros(n); tt = t + 0.10 * 0.03 * (1 - np.exp(-t / 0.03))
    for r, a, d in [(1.0, 1.0, 1.0), (1.5, 0.62, 0.8), (1.99, 0.42, 0.62), (2.44, 0.24, 0.45), (2.89, 0.15, 0.35), (0.62, 0.20, 0.25)]: y += a * np.sin(TAU * f * r * tt + rng.uniform(0, 6.28)) * np.exp(-t / (tau * d))
    k = int(0.05 * SR); y[:k] += noise(rng, k, 90, 1400) * np.exp(-T(k) / 0.011) * 1.1 * hard; y[:k] += noise(rng, k, 1400, 6000) * np.exp(-T(k) / 0.004) * 0.35 * hard; return y * np.clip(t / 0.0015, 0, 1)
def cymbal(rng, sec, tau, attack=0.0008, dark=1.0):
    n = int(sec * SR); t = T(n); y = np.zeros(n); f = np.exp(rng.uniform(np.log(320), np.log(13500), 190))
    for fi in f: y += rng.uniform(0.3, 1.0) * (fi / 3000.0) ** 0.15 * np.sin(TAU * fi * t + rng.uniform(0, 6.28)) * np.exp(-t / (tau * rng.uniform(0.5, 1.2) * (2500.0 / max(fi, 900)) ** (0.45 * dark)))
    return (y / rms(y[:int(0.2 * SR)]) + 0.8 * noise(rng, n, 3500, 14000) * np.exp(-t / (tau * 0.35))) * np.clip(t / attack, 0, 1)

# ------------------------------------------------------------------------------------------------------ the charge, 7.4 s
GO = 3.0      # she goes (Bees.QUEEN: gather 1.7 + wind 1.3)
def charge():
    rng = np.random.default_rng(6101); D = 7.6; n = int(D * SR); t = T(n); d = Desk(D)
    # the tune, as the film has it: C# E F# G as she gathers, then A D F# in the open as she flies
    up = [(0.0, 'C#'), (0.60, 'E'), (1.02, 'F#'), (1.92, 'G'), (GO - 0.03, 'A'), (GO + 0.62, 'D+'), (GO + 0.98, 'F#+')]; end = GO + 2.45
    def tune(octave, slide=0.026):
        pts = []
        for i, (s, m) in enumerate(up):
            v = np.log2(hz(m.rstrip('+') + str(octave + (1 if m.endswith('+') else 0))))
            if i > 0: pts += [(s - slide * 0.5, pts[-1][1])]
            pts += [(s + slide * 0.5, v)]
        return 2.0 ** line(n, pts, 0.014)
    # how it swells: soft from the first, up all the way, a breath before she goes, wide open, and away
    swell = line(n, [(0, 0), (0.09, 0.52), (0.55, 0.62), (0.62, 0.57), (1.0, 0.68), (1.08, 0.63), (1.44, 0.73), (1.90, 0.77), (2.0, 0.72), (2.45, 0.87), (2.86, 1.0), (2.95, 0.82), (GO, 0.90), (GO + 0.07, 1.0), (GO + 0.58, 0.95), (GO + 0.66, 0.90), (GO + 1.0, 1.0), (GO + 1.55, 0.98), (end - 0.35, 0.58), (end + 0.35, 0.16), (end + 0.9, 0.0)], 0.03)
    for octave, seats, g, tilt in [(5, np.linspace(-0.75, -0.15, 8), 0.115, 0.92), (4, np.r_[np.linspace(-0.45, 0.25, 6), np.linspace(0.2, 0.6, 3)], 0.135, 0.98)]:
        for pan, y in bowed(rng, n, tune(octave), swell, seats, tilt, 9500, rosin=0.022): d.put(shape(y, VIOLIN), 0.0, pan, g, 0.42)
    hi = swell * np.clip((t - GO + 0.05) / 0.12, 0, 1)   # the violins an octave higher still, once she flies
    for pan, y in bowed(rng, n, tune(5) * np.where(t < GO + 0.3, 2.0, 1.0), hi, np.linspace(-0.6, 0.1, 5), 0.9, 10500, rosin=0.03): d.put(shape(y, VIOLIN), 0.0, pan, 0.075, 0.5)
    # horns with it, an octave under the violins, more and more of them
    for pan, y in brass(rng, n, tune(4), swell * line(n, [(0, 0.40), (1.0, 0.55), (2.9, 0.95), (GO, 1.0), (D, 1.0)]), [0.15, 0.32, 0.45, 0.28], 0.9): d.put(y, 0.0, pan, 0.062, 0.55)
    # what it stands on: C# and G# from the lowest strings, then A
    low = line(n, [(0, 0), (0.12, 0.70), (0.9, 0.80), (1.9, 0.86), (2.86, 1.0), (2.96, 0.35), (GO, 0.8), (GO + 0.05, 1.0), (GO + 1.5, 0.92), (end - 0.3, 0.5), (end + 0.5, 0.0)], 0.03); jump = lambda a, b: np.where(t < GO - 0.01, hz(a), hz(b)).astype(float)
    for a, b, g, seats in [('C#2', 'A1', 0.21, [0.35, 0.5, 0.62]), ('G#2', 'A2', 0.20, [0.15, 0.3, 0.42]), ('C#3', 'D3', 0.10, [0.05, 0.25, 0.4]), ('G#3', 'F#3', 0.062, [-0.1, 0.1, 0.3])]:
        for pan, y in bowed(rng, n, jump(a, b), low, seats, 1.0, 5200, (5.0, 8.0), 0.03, 5.0, 0.0): d.put(shape(y, CELLO), 0.0, pan, g, 0.35)
    for a, b, g in [('C#2', 'A1', 0.060), ('G#2', 'A2', 0.030)]: ph = TAU * np.cumsum(jump(a, b)) / SR; d.put(np.sin(ph) * low, 0.0, 0.0, g * 1.8, 0.05)   # (the bottom of it, steady)
    # inner strings trembling under the G: the chord that has to break
    shake = line(n, [(1.30, 0.0), (1.9, 0.30), (2.88, 0.95), (2.97, 0.0)], 0.02)
    for m, seats, g in [('C#4', [-0.5, -0.3, 0.4], 0.055), ('A#3', [0.1, 0.35, 0.5], 0.050), ('E4', [-0.4, -0.1, 0.2], 0.045)]:
        for pan, y in bowed(rng, n, np.full(n, hz(m)), shake, seats, 0.95, 8000, (5.5, 6.0), 0.05, 7.0, 0.75): d.put(shape(y, VIOLIN), 0.0, pan, g, 0.4)
    # D major over the A: horns and trombones, all of them
    blaze = line(n, [(GO - 0.01, 0), (GO + 0.045, 1.0), (GO + 0.30, 0.78), (GO + 0.98, 0.84), (GO + 1.06, 0.98), (GO + 1.6, 0.86), (end - 0.35, 0.46), (end + 0.3, 0.10), (end + 0.7, 0)], 0.015)
    for m, seats, g, b in [('A2', [0.45, 0.6], 0.100, 1.15), ('D3', [0.35, 0.55], 0.075, 1.1), ('A3', [0.1, 0.4], 0.075, 1.0), ('D4', [-0.1, 0.3], 0.070, 1.0), ('F#4', [0.0, 0.2], 0.066, 1.0)]:
        for pan, y in brass(rng, n, np.full(n, hz(m)), blaze, seats, b): d.put(y, 0.0, pan, g, 0.5)
    for m, g, seats in [('F#4', 0.055, [-0.6, -0.35, 0.3]), ('A4', 0.045, [-0.5, -0.2, 0.4]), ('D4', 0.05, [-0.3, 0.2, 0.5])]:
        for pan, y in bowed(rng, n, np.full(n, hz(m)), blaze, seats, 0.95, 8500, rosin=0.025): d.put(shape(y, VIOLIN), 0.0, pan, g, 0.45)
    # the drums: a roll that fills up to it, the stroke as she goes, and one for each of the tune's steps after it
    at = 1.55
    while at < GO - 0.05: u = (at - 1.55) / (GO - 1.6); d.put(skin(rng, hz('A2') * rng.uniform(0.997, 1.003), 0.9, 0.26, 0.35 + 0.3 * u), at, -0.15 + rng.uniform(-0.05, 0.05), 0.030 + 0.150 * u ** 1.7, 0.45); at += rng.uniform(0.056, 0.066)
    for at, g in [(0.0, 0.16), (1.02, 0.15), (GO, 0.62), (GO + 0.62, 0.30), (GO + 0.98, 0.50)]: d.put(skin(rng, hz('A2' if at >= GO else 'C#2') , 1.6, 0.36, 0.6), at, -0.12, g * 0.55, 0.5); d.put(skin(rng, 47.0, 1.8, 0.42, 0.8), at, 0.1, g * 0.85, 0.35)
    rise = cymbal(rng, 1.25, 1.6, 0.9); k = len(rise); rise *= line(k, [(0, 0), (0.6, 0.18), (1.0, 0.65), (1.13, 1.0), (1.2, 0.0)]); d.put(rise, GO - 1.15, 0.25, 0.050, 0.4)
    d.put(cymbal(rng, 3.6, 1.15), GO, 0.35, 0.085, 0.4); d.put(cymbal(rng, 3.0, 0.9), GO + 0.98, -0.4, 0.050, 0.4)
    y = d.out(rng, 2.5, 1.7, 9000.0); y *= line(n, [(0, 1), (6.1, 1), (D - 0.03, 0)])[:, None] ** 1.5
    return y

# ------------------------------------------------------------------------------------------------------ the honey, 8.2 s
def honey():
    rng = np.random.default_rng(6201); D = 8.4; n = int(D * SR); d = Desk(D)
    # the harp, bar by bar, as the film has it (F, A, A, A seventh, D), the last D rolled up to the top of her sigh
    bars = [(0.02, [('F3', 0.0, 0.85), ('C4', 0.215, 0.70), ('F4', 0.315, 0.72), ('A4', 0.40, 0.76), ('C5', 0.50, 0.66)]), (1.36, [('A3', 0.0, 0.95), ('C#4', 0.185, 0.66), ('E4', 0.285, 0.72), ('A4', 0.38, 0.80)]),
            (2.38, [('A3', 0.0, 0.86), ('C#4', 0.20, 0.45), ('C#4', 0.33, 0.68), ('E4', 0.49, 0.74), ('A4', 0.505, 0.62)]), (3.36, [('A3', 0.0, 0.90), ('C#4', 0.33, 0.70), ('E4', 0.485, 0.72), ('G4', 0.62, 0.45), ('A4', 0.63, 0.76)]),
            (4.50, [('D3', 0.03, 0.62), ('D4', 0.0, 0.85), ('F#4', 0.20, 0.74), ('A4', 0.38, 0.80), ('D5', 0.60, 0.50)]), (5.72, [('A3', 0.0, 0.66), ('D4', 0.15, 0.58), ('F#4', 0.29, 0.60), ('A4', 0.42, 0.62), ('D5', 0.545, 0.60), ('F#5', 0.67, 0.56), ('A5', 0.80, 0.58), ('D6', 0.94, 0.50)])]
    for i, (b, notes) in enumerate(bars):
        for m, at, v in notes:
            stop = 99.0   # (a string of the old chord is stopped as the next one begins)
            for b2, next_ in bars[i + 1:]:
                if midi(m) % 12 not in [midi(q[0]) % 12 for q in next_]: stop = b2 + 0.10 - b - at; break
            d.put(harp(rng, hz(m), v * rng.uniform(0.94, 1.04), 1.15 if b > 5.5 else 1.0, stop), b + at + rng.uniform(-0.004, 0.004), np.clip((midi(m) - 64) / 30.0, -0.45, 0.45), 0.44, 0.34)
    # the flute's tune
    tune = [(0.09, 0.90, 'A5', 0.92), (0.90, 1.12, 'G5', 0.86), (1.12, 1.27, 'F5', 0.80), (1.27, 1.40, 'E5', 0.76), (1.40, 2.42, 'C#5', 0.80), (2.42, 2.88, 'B4', 0.80), (2.88, 3.42, 'A4', 0.82), (3.42, 4.20, 'E5', 0.95), (4.20, 4.37, 'G5', 1.0), (4.37, 4.55, 'F#5', 0.98), (4.55, 5.74, 'D5', 0.92), (5.74, 6.40, 'F#5', 0.86), (6.40, 7.05, 'A5', 0.74)]
    f = flute(rng, tune, D); d.put(f, 0.0, 0.16, 0.235, 0.46)
    y = d.out(rng, 2.3, 1.5, 8000.0); y *= line(n, [(0, 1), (7.0, 1), (D - 0.03, 0)])[:, None] ** 1.5
    return y

# ---------------------------------------------------------------------------------------------------------------- out
def lufs(y):
    k = signal.lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, 0.73248077421585], y, axis=0); k = signal.lfilter([1, -2, 1], [1, -1.99004745483398, 0.99007225036621], k, axis=0)   # (the K curve at 48 kHz: near enough here)
    w = int(0.4 * SR); e = np.array([(k[i:i + w] ** 2).mean(0).sum() for i in range(0, len(k) - w, w // 4)]); e = e[e > 1e-7]; e = e[e > e.mean() * 0.1]; return -0.691 + 10 * np.log10(e.mean())
def peak(y): return max(np.abs(signal.resample_poly(y[:, c], 4, 1)).max() for c in range(2))
def master(y, want, wide=0.75, top=0.84):
    """as loud as want (LUFS), as wide as the film's, nothing over top: a slow hand on the few loudest moments"""
    mid = y.mean(1, keepdims=True); y = mid + (y - mid) * wide
    y = signal.sosfilt(signal.butter(2, 28, 'highpass', fs=SR, output='sos'), y, axis=0)
    for _ in range(5):
        y = y * 10 ** ((want - lufs(y)) / 20); a = np.abs(y).max(1); over = np.maximum(1.0, signal.sosfiltfilt(signal.butter(1, 25, 'lowpass', fs=SR, output='sos'), np.maximum(1.0, a / (top * 0.86))) * 1.02); y = y / over[:, None]; y = np.where(np.abs(y) > 0.7 * top, np.sign(y) * (0.7 * top + 0.3 * top * np.tanh((np.abs(y) - 0.7 * top) / (0.3 * top))), y)
    return y
SONGS = {'q_charge': (charge, -15.0), 'q_honey': (honey, -18.5)}
def main():
    a = sys.argv[1:]; out = os.path.abspath(a[a.index('--out') + 1]) if '--out' in a else OUT; os.makedirs(out, exist_ok=True); only = [s for s in SONGS if s in a]
    for name, (make, want) in SONGS.items():
        if only and name not in only: continue
        y = master(make(), want); y[:32] *= np.linspace(0, 1, 32)[:, None]; wav = os.path.join(out, name + '.wav')
        with wave.open(wav, 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(y + np.random.default_rng(1).uniform(-0.5, 0.5, y.shape) / 32768, -1, 1) * 32767).round().astype('<i2').tobytes())
        ogg = os.path.join(out, name + '.ogg'); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '6', '-page_duration', '100000', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', ogg], check=True)
        if '--out' not in a: os.remove(wav)
        print('%-9s %.2f s  %.1f LUFS  가장 큰 값 %.2f  %.0f KB' % (name, len(y) / SR, lufs(y), peak(y), os.path.getsize(ogg) / 1024))
if __name__ == '__main__': main()
