#!/usr/bin/env python3
"""Godot판에만 있는 스테이지의 효과음을 만듭니다: 스테이지 5 장난감 방(godot/sounds/toy_*.wav)과 스테이지 6-1 엘프의 숲(elf_*.wav), 종족 전투의 소리(rm_*.wav), 4-3 보스 응애와 무중력(mite_*.wav, zg_*.wav). 파이썬 표준 라이브러리만 씁니다.
브라우저판에 있는 소리는 브라우저판 자신의 코드로 tools/render_sounds.js가 만듭니다(예전에 손으로 옮겨 두었던 브라우저판 소리의 조합은 지웠습니다).
- 잡음은 처음 만들 때와 같은 난수를 씁니다(시드 7, 예전에 앞에서 만들던 브라우저판 소리들이 쓰던 만큼 건너뛰고): 소리가 바뀌지 않습니다.
- render_sounds.js와 같이 SCALE배(절반)로 줄여 적고, 게임이 그만큼 되돌립니다(godot/scripts/snd.gd의 SCALE).
  python3 tools/make_sounds.py            # 장난감 소리 모두
  python3 tools/make_sounds.py toy_boom   # 이름을 주면 그것만"""
import math, os, random, struct, sys, wave
SR = 22050
SCALE = 0.5   # as tools/render_sounds.js stores the browser game's: half level, the game turns it back up
SEED = 7
SKIP = 475057   # the draws the browser game's hand-copied sounds took before these, when they were still made here (and dropped)

def noise(dur, kind, f0, f1, q, gain, delay=0.0, rng=None):
    """white noise through a filter whose frequency slides from f0 to f1, fading out (its noise from rng if given: the
    shared draws untouched, so the sounds after it keep theirs)"""
    draw = (rng or random).uniform
    n = int(dur * SR); out = [0.0] * n; f1 = max(30.0, f1)
    x1 = x2 = y1 = y2 = 0.0; b0 = b1 = b2 = a1 = a2 = 0.0
    for i in range(n):
        u = i / n
        if i % 32 == 0:
            f = min(f0 * (f1 / f0) ** u, SR * 0.45); w = 2 * math.pi * f / SR; al = math.sin(w) / (2 * max(q, 0.05)); c = math.cos(w); a0 = 1 + al
            if kind == 'lowpass': b0, b1, b2 = (1 - c) / 2, 1 - c, (1 - c) / 2
            elif kind == 'highpass': b0, b1, b2 = (1 + c) / 2, -(1 + c), (1 + c) / 2
            else: b0, b1, b2 = al, 0.0, -al
            b0, b1, b2, a1, a2 = b0 / a0, b1 / a0, b2 / a0, -2 * c / a0, (1 - al) / a0
        x = draw(-1, 1); y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x, y1, y
        out[i] = y * gain * (0.0008 / gain) ** u
    return delay, out

def tone(kind, f0, f1, dur, gain, delay=0.0):
    """an oscillator sliding from f0 to f1, a 6 ms attack, fading out"""
    n = int(dur * SR); out = [0.0] * n; ph = 0.0; f1 = max(20.0, f1)
    for i in range(n):
        u = i / n; t = i / SR; ph += (f0 * (f1 / f0) ** u) / SR; p = ph % 1.0
        if kind == 'sine': v = math.sin(2 * math.pi * p)
        elif kind == 'square': v = 1.0 if p < 0.5 else -1.0
        elif kind == 'sawtooth': v = 2 * p - 1
        else: v = 4 * abs(p - 0.5) - 1
        env = gain * min(1.0, t / 0.006) * (0.0008 / gain) ** u
        out[i] = v * env * (0.5 if kind in ('square', 'sawtooth') else 1.0)
    return delay, out

N, T = noise, tone
NO = lambda seed, *a: noise(*a, rng=random.Random(seed))   # noise of its own (a layer added to a sound made before: the others keep their noise)
BELL = (2090.0, 2480.0)                                  # the alarm clock's two bells
RING = lambda i: 1.0 if i < 24 else (32 - i) / 8.0       # ...its last strokes fading
# a brick figure falling apart: each brick's pitch, loudness and moment (thick at first, the last few rolling on)
CRUMBLE = [(2300, 0.8, 0.0), (1700, 0.7, 0.018), (2700, 0.6, 0.04), (1500, 0.75, 0.062), (2100, 0.65, 0.09), (3000, 0.5, 0.11), (1800, 0.7, 0.14), (2400, 0.55, 0.17),
           (1600, 0.6, 0.21), (2600, 0.45, 0.25), (1900, 0.5, 0.3), (2200, 0.4, 0.37), (1650, 0.4, 0.45), (2500, 0.3, 0.55)]
# an action figure's pieces coming down after it bursts (1.62.0): each one's pitch, loudness and moment (plates and limbs
# first, the bits after)
FIG_FALL = [(1900, 0.55, 0.42), (1400, 0.6, 0.5), (2500, 0.4, 0.55), (1200, 0.65, 0.62), (2100, 0.45, 0.68), (1700, 0.5, 0.75), (2800, 0.3, 0.8),
            (1500, 0.45, 0.88), (2300, 0.3, 0.95), (3100, 0.22, 1.02), (1800, 0.25, 1.1), (2600, 0.18, 1.2)]
# a brick figure's body shattering (1.64.0): each shard's tick (pitch, loudness, moment: the small ones first and highest),
# and its pieces coming down after (the head last, rolling)
BRICK_SHATTER = [(4200, 0.75, 0.004), (3500, 0.7, 0.012), (4800, 0.55, 0.02), (3000, 0.65, 0.03), (3900, 0.5, 0.041), (2600, 0.6, 0.055), (3300, 0.45, 0.07),
                 (2300, 0.5, 0.088), (2900, 0.38, 0.11), (2000, 0.42, 0.135), (2500, 0.3, 0.165), (1800, 0.3, 0.2)]
BRICK_LAND = [(2200, 0.5, 0.3), (1700, 0.55, 0.38), (2600, 0.4, 0.45), (1500, 0.6, 0.52), (2000, 0.45, 0.6), (2900, 0.3, 0.68), (1800, 0.42, 0.77),
              (2400, 0.3, 0.86), (1600, 0.35, 0.97), (2100, 0.25, 1.1), (1400, 0.3, 1.27), (1900, 0.18, 1.45)]
# ---- the race battle's tools (rm_*) ----
def held(kind, f0, f1, dur, gain, delay=0.0, rise=0.05, fall=0.05):
    """tone() without its fading: it swells in over rise, holds, and is let go over fall"""
    d, s = tone(kind, f0, f1, dur, gain, delay); n = len(s)
    return d, [v * (gain / 0.0008) ** (i / n) * min(1.0, i / (rise * SR), (n - i) / (fall * SR)) for i, v in enumerate(s)]
H = held
BACK = lambda layer: (layer[0], layer[1][::-1])          # a layer played backwards: it swells, and stops short
NOTE = lambda m: 440.0 * 2.0 ** ((m - 69) / 12.0)        # a note's pitch (69 is the A above middle C)
GLISS = (74, 76, 79, 81, 84, 86, 88, 91, 93, 96, 98)     # a harp's run up, from D5 to D7
PORTAL = [(1.0, 0.36, 1.2), (2.0, 0.14, 0.9), (2.76, 0.11, 0.6), (5.4, 0.05, 0.3), (0.5, 0.09, 1.2)]   # the portal bell's partials: ratio, loudness, length
PLATES = [(520, 0.8, 0.0), (810, 0.6, 0.05), (430, 0.7, 0.11), (960, 0.5, 0.17), (640, 0.55, 0.25), (380, 0.5, 0.35), (720, 0.35, 0.47)]   # armour falling: each plate's pitch, loudness and moment
# crystal breaking: each piece's pitch, loudness and moment
SHARDS = [(5200, 0.8, 0.0), (3900, 0.7, 0.02), (6100, 0.6, 0.05), (4500, 0.65, 0.085), (3400, 0.55, 0.13), (5600, 0.5, 0.18), (4100, 0.45, 0.24), (6400, 0.35, 0.31), (3700, 0.35, 0.4), (5000, 0.25, 0.5)]
def ping(f, gain, d=0.0, ring=1.0):
    """a glassy ping at f: a glass's overtones over it, the tick of the strike"""
    return [T('sine', f, f * 0.997, 0.3 * ring, gain, d), T('sine', f * 2.76, f * 2.75, 0.16 * ring, gain * 0.4, d), T('sine', f * 5.4, f * 5.38, 0.07 * ring, gain * 0.18, d), N(0.012, 'highpass', 6000, 4000, 1, gain * 0.7, d)]
def pluck(f, gain, d=0.0, dur=0.5):
    """a harp's string plucked"""
    return [T('triangle', f, f * 0.998, dur, gain, d), T('sine', f * 2, f * 1.996, dur * 0.6, gain * 0.3, d), T('sine', f * 3, f * 2.99, dur * 0.3, gain * 0.12, d)]
def clank(f, gain, d=0.0):
    """iron on iron: the knock and a short ring"""
    return [N(0.04, 'bandpass', f * 2.6, f * 1.5, 2, gain, d), T('square', f, f * 0.97, 0.06, gain * 0.25, d), T('sine', f * 1.47, f * 1.46, 0.22, gain * 0.35, d), T('sine', f * 2.09, f * 2.08, 0.15, gain * 0.22, d)]
def horn(f, gain, d, dur):
    """a war horn's note: its overtones, the high ones the last to come"""
    return [H('sine', f * h, f * h, dur, gain / h ** 1.2, d, 0.03 + 0.012 * h, 0.12) for h in range(1, 8)] + [H('sawtooth', f * 1.004, f * 1.004, dur, gain * 0.25, d, 0.1, 0.12)]
def shatter(k, gain, d=0.0):
    """crystal breaking, its pieces k times as far apart"""
    return [N(0.02, 'highpass', f * 1.3, f * 0.8, 1, g * gain, d + t * k) for f, g, t in SHARDS] + [T('sine', f, f * 0.985, 0.09, g * gain * 0.25, d + t * k) for f, g, t in SHARDS]
def brass(f, gain, d, dur):
    """a trumpet's note: bright from the start (its buzz on top), a little swell, let go quickly"""
    return [H('sawtooth', f, f, dur, gain * 0.55, d, 0.015, 0.06), H('square', f * 2.0, f * 2.0, dur, gain * 0.12, d, 0.02, 0.06), H('sine', f, f * 1.002, dur, gain * 0.6, d, 0.01, 0.06),
            H('sine', f * 3.0, f * 3.0, dur, gain * 0.1, d, 0.03, 0.05)]
def ember():
    """the hellfire staff's ember: a dry spit, a crackle"""
    return [N(0.07, 'bandpass', 1500, 650, 1.2, 0.7), T('sine', 340, 170, 0.045, 0.3), N(0.012, 'highpass', 4600, 3000, 1, 0.3, 0.008)]
def SPENT(dur):
    """what a layer of noise this long used to draw from the random numbers, drawn and dropped: a sound remade without that
    noise leaves every later sound's noise as it was"""
    for _ in range(int(dur * SR)): random.random()
    return 0.0, []
def struck(f, parts, dur, gain, d=0.0, attack=0.004):
    """something struck (a bell, a gong, a glass): each partial (ratio to f, loudness, how long it rings: the time it takes to
    fall to a third) a pure sine dying away on its own; a few milliseconds' swell so it does not click, no noise"""
    n = int(dur * SR); out = [0.0] * n; w = [(2 * math.pi * f * r / SR, g, 1.0 / (tau * SR)) for r, g, tau in parts]
    for i in range(n):
        a = min(1.0, i / (attack * SR)) * min(1.0, (n - i) / (0.03 * SR))
        out[i] = gain * a * sum(g * math.exp(-i * k) * math.sin(wv * i) for wv, g, k in w)
    return d, out
# a great bell's partials (ratio, loudness, ring time): its hum an octave down, the prime, the fifth, the octave, its dark
# minor tenth, the twelfth and two above, each dying at its own pace. No two of them close in the low notes, where close
# notes would beat and grate
GREAT_BELL = [(0.5, 0.3, 1.8), (1.0, 0.5, 1.2), (1.5, 0.2, 0.8), (2.0, 0.42, 0.9), (2.378, 0.1, 0.5), (3.0, 0.14, 0.4), (4.0, 0.08, 0.25), (5.04, 0.04, 0.15)]
# a small bell's (a hand bell's) partials: one clear note with a faint octave and the glassy overtones of the strike
SMALL_BELL = [(1.0, 1.0, 0.13), (0.5, 0.08, 0.16), (2.0, 0.12, 0.07), (2.76, 0.07, 0.035), (5.4, 0.03, 0.014)]
# ---- the 30 cm plastic ruler (1.59.0, RulerArt: clear polystyrene, 314 by 38 by 3 mm, held in your fist by its 30 end) ----
# held so it rings as a beam held at one end, 24 cm of it free beyond the fist (polystyrene: 3 GPa, 1050 kg/m3): bent
# through its thickness (its first mode, 14 Hz, is the wobble you see and do not hear; then 88, 245, 481, 795, 1188 Hz),
# bent across its width (177, 1110, 3109 Hz) and twisted (168, 503, 839 Hz). Each dies away as plastic does (a loss of
# 2.5 %: the low ones in about 70 ms, the high ones in a few); two that are close beat (168 and 177, 481 and 503, 795 and
# 839), so it buzzes as a plastic ruler does. It strikes with its foot's edge, so the modes across its width ring the
# loudest, and the high ones carry further than the low (a thing this small moves little air low down). (frequency in Hz,
# loudness, how long it rings)
RULER_MODES = [(88, 0.03, 0.145), (168, 0.08, 0.076), (177, 0.2, 0.072), (245, 0.12, 0.052), (481, 0.3, 0.0265), (503, 0.3, 0.0253),
               (795, 0.35, 0.016), (839, 0.35, 0.0152), (1110, 0.6, 0.0115), (1188, 0.3, 0.0107), (3109, 0.25, 0.0041)]
RULER_FLAP = 14.0   # its first mode: the blade's wobble, which its swing flutters at (twice a wobble: the air it stirs is
                    # loudest each time the blade is bent most, either way)
def swept(seed, dur, kind, q, fc, amp, delay=0.0):
    """noise of its own (seed) through a filter whose frequency fc(t) and loudness amp(t) follow the time (seconds): a sound
    that comes and goes with what makes it (a thing swung through the air)"""
    rng = random.Random(seed); n = int(dur * SR); out = [0.0] * n
    x1 = x2 = y1 = y2 = 0.0; b0 = b1 = b2 = a1 = a2 = 0.0
    for i in range(n):
        t = i / SR
        if i % 32 == 0:
            f = min(max(fc(t), 30.0), SR * 0.45); w = 2 * math.pi * f / SR; al = math.sin(w) / (2 * max(q, 0.05)); c = math.cos(w); a0 = 1 + al
            if kind == 'lowpass': b0, b1, b2 = (1 - c) / 2, 1 - c, (1 - c) / 2
            elif kind == 'highpass': b0, b1, b2 = (1 + c) / 2, -(1 + c), (1 + c) / 2
            else: b0, b1, b2 = al, 0.0, -al
            b0, b1, b2, a1, a2 = b0 / a0, b1 / a0, b2 / a0, -2 * c / a0, (1 - al) / a0
        x = rng.uniform(-1, 1); y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x, y1, y
        out[i] = y * amp(t)
    return delay, out
def ruler_swing(seed, peak=0.118, hz=1.0, flap=RULER_FLAP, ph=0.0, gain=0.34, depth=1.0):
    """the ruler swung (RulerArt.KEYS over Weapons.MELEE_T, 0.42 s): as fast as it goes, its 0 end (measured in the swing:
    about 6 m/s as it comes across, 8.7 just after the blow lands at 0.11 s, then 3 to 4 as it goes down out of sight). What it
    stirs is louder and higher the faster it goes (its foot's edge cutting the air, a thin rush; its face pushing it, a low
    one; a hiss at its fastest), and flutters as the blade wobbles (flap; depth 0: no flutter). A take: its own noise (seed),
    its fastest a little sooner or later (peak), a little higher or lower (hz), its own wobble"""
    dur = 0.36
    def v(t):   # (its speed, its most 1)
        if t < peak: s = 0.3 + 0.7 * (0.5 - 0.5 * math.cos(math.pi * t / peak)) ** 1.3
        else: s = 0.36 + 0.64 * math.exp(-((t - peak) / 0.055) ** 1.6)
        return s * min(1.0, (dur - t) / 0.06, t / 0.012 + 0.2)
    def fl(t, d): return 1.0 - d + d * abs(math.sin(2 * math.pi * flap * t + ph)) ** 1.5
    return [swept(seed, dur, 'bandpass', 1.2, lambda t: (520 + 1500 * v(t)) * hz, lambda t: gain * 0.9 * v(t) ** 2.6 * fl(t, 0.3 * depth)),
            swept(seed + 1, dur, 'bandpass', 1.6, lambda t: (240 + 520 * v(t)) * hz, lambda t: gain * 1.1 * v(t) ** 2.2 * fl(t, 0.55 * depth)),
            swept(seed + 2, dur, 'highpass', 0.7, lambda t: (4500 + 1500 * v(t)) * hz, lambda t: gain * 0.08 * v(t) ** 6)]
def ruler_strike(seed, gain=1.0, ring=1.0, d=0.0):
    """the ruler landing: its edge's sharp click on what it strikes, the smack of the air between them, and the ruler ringing
    in its modes (RULER_MODES), buzzing"""
    return [NO(seed, 0.005, 'highpass', 5200, 2600, 0.7, 0.9 * gain, d), NO(seed + 1, 0.035, 'bandpass', 2400, 1200, 0.9, 0.7 * gain, d),
            struck(1.0, RULER_MODES, 0.22, 0.6 * gain * ring, d, 0.0008)]
# ---- stage 5's things to throw (1.61.0, ThrowArt, Throws: the snap, the soda can bomb, the chalk eraser) ----
def crackle(seed, dur, rate, gain, d=0.0, f=4200.0, fade=True):
    """sparks, or a wick burning: little clicks at random (rate a second), each a few milliseconds of bright noise, dying
    away over dur (fade)"""
    rng = random.Random(seed); out = []; t = 0.0; k = 0
    while True:
        t += rng.expovariate(rate)
        if t >= dur: return out
        g = gain * rng.uniform(0.35, 1.0) * ((1.0 - t / dur) if fade else 1.0)
        out.append(NO(seed * 100 + k, rng.uniform(0.002, 0.006), 'highpass', f * rng.uniform(0.8, 1.3), f * 0.7, 0.8, g, d + t)); k += 1
def fizz(seed, dur, gain, d=0.0, fall=0.9, rise=0.03):
    """soda spraying out of a hole under pressure: its hiss (3-9 kHz) sputtering, its wet middle under it; quieter as the
    pressure goes (fall: the time it takes to come down most of the way)"""
    rng = random.Random(seed); sp = [rng.uniform(0.45, 1.0) for _ in range(int(dur * 40) + 3)]
    def sputter(t):
        x = t * 40; i = int(x); u = x - i
        return sp[i] * (1 - u) + sp[i + 1] * u
    amp = lambda t: gain * sputter(t) * min(1.0, t / rise, (dur - t) / 0.08) * (0.35 + 0.65 * math.exp(-t / fall))
    return [swept(seed, dur, 'highpass', 0.7, lambda t: 3800 + 700 * math.sin(t * 7.0), amp, d),
            swept(seed + 1, dur, 'bandpass', 1.1, lambda t: 1300 + 500 * sputter(t), lambda t: amp(t) * 0.4, d)]
def slosh(seed, g, d, hi=1.0):
    """the soda slapping an end of its can as it is shaken: a wet 'chk' (1-2 kHz, its spray over it), the thin can's ring,
    a little fizz"""
    return [NO(seed, 0.035, 'bandpass', 1700 * hi, 900 * hi, 1.1, 1.3 * g, d), NO(seed + 1, 0.025, 'highpass', 4200 * hi, 3000, 0.8, 0.6 * g, d + 0.003),
            struck(1.0, [(1650 * hi, 1.0, 0.012), (2900 * hi, 0.5, 0.008)], 0.05, 0.2 * g, d, 0.001), NO(seed + 2, 0.05, 'highpass', 5500, 4500, 0.8, 0.15 * g, d + 0.012)]
def tonk(seed, g, hi=1.0):
    """the can (soda still in it) knocking on the floor: a hollow tonk, its thin wall's ring short (the soda in it damps it),
    a slosh inside"""
    return [NO(seed, 0.006, 'bandpass', 3400 * hi, 2400 * hi, 1.2, 0.45 * g), struck(1.0, [(420 * hi, 1.0, 0.035), (1130 * hi, 0.6, 0.02), (2270 * hi, 0.35, 0.012), (3480 * hi, 0.2, 0.008)], 0.12, 0.4 * g, 0.0, 0.001),
            NO(seed + 1, 0.05, 'bandpass', 1300 * hi, 700, 1.0, 0.25 * g, 0.012)]
def thock(seed, g, hi=1.0):
    """the eraser striking, its wooden back or its felt: a dull knock (the felt takes its edge off), chalk dust knocked out
    of it"""
    return [NO(seed, 0.012, 'bandpass', 1500 * hi, 900 * hi, 1.0, 0.5 * g), struck(1.0, [(330 * hi, 1.0, 0.025), (860 * hi, 0.55, 0.014), (1750 * hi, 0.25, 0.007)], 0.09, 0.5 * g, 0.0, 0.0015),
            T('sine', 150 * hi, 90, 0.05, 0.25 * g), NO(seed + 1, 0.14, 'highpass', 2400, 1600, 0.7, 0.12 * g, 0.006)]
def whoosh(seed, peak=0.06, hz=1.0, gain=0.42):
    """an arm thrown forward past your ear (Throws: as the swing comes forward): the air torn, louder and higher as fast as
    the hand goes, gone as it lets go (peak: its fastest)"""
    def v(t): return math.exp(-((t - peak) / (0.035 if t < peak else 0.07)) ** 2)
    return [swept(seed, 0.24, 'bandpass', 0.9, lambda t: (380 + 1300 * v(t)) * hz, lambda t: gain * v(t) ** 1.5),
            swept(seed + 1, 0.24, 'highpass', 0.7, lambda t: (2600 + 1800 * v(t)) * hz, lambda t: gain * 0.25 * v(t) ** 3)]
def cat_knock(seed, g, hi=1.0):
    """the catapult's arm striking its crossbar's leather pad (1.72.0, CatArt): a dull knock (the pad takes its edge off) and
    the whole wooden frame booming under it, the arm knocking twice more, smaller, as it bounces (CatArt.BOUNCE: back on the
    pad an eighth and a quarter of a second after), the steel springs down its sides twanging"""
    out = [NO(seed, 0.012, 'bandpass', 1500 * hi, 900 * hi, 1.0, 0.55 * g), NO(seed + 1, 0.07, 'lowpass', 700, 160, 0.8, 0.7 * g),
           struck(1.0, [(240 * hi, 1.0, 0.05), (655 * hi, 0.55, 0.025), (1290 * hi, 0.3, 0.012), (2110 * hi, 0.15, 0.006)], 0.18, 0.55 * g, 0.0, 0.0015),
           T('sine', 120 * hi, 62, 0.14, 0.5 * g), T('sine', 310 * hi, 255 * hi, 0.42, 0.09 * g, 0.01), T('sine', 905 * hi, 860 * hi, 0.24, 0.04 * g, 0.01)]
    for k, (d, b) in enumerate([(0.125, 0.42), (0.25, 0.17)]):
        out += [NO(seed + 2 + k, 0.01, 'bandpass', 1700 * hi, 1100 * hi, 1.2, 0.45 * g * b, d),
                struck(1.0, [(250 * hi, 1.0, 0.03), (690 * hi, 0.5, 0.015)], 0.08, 0.5 * g * b, d, 0.001)]
    return out
def pillow_flump(seed, g, hi=1.0):
    """a big soft pillow giving under you (1.73.1, ToyRoom: stood on, it sinks): a deep muffled whump with no click at its
    start (cloth on stuffing, nothing hard), the air breathing out through the cloth (a soft hiss swelling a moment after
    and fading), and its creases rustling as they fold round your feet (small dry brushes, high to low)"""
    out = [swept(seed, 0.36, 'lowpass', 0.7, lambda t: 90 + 650 * hi * math.exp(-t / 0.05), lambda t: 0.95 * g * min(1.0, t / 0.014) * math.exp(-t / 0.09)),
           T('sine', 92 * hi, 46, 0.24, 0.5 * g), T('sine', 150 * hi, 80, 0.12, 0.18 * g),
           swept(seed + 1, 0.6, 'bandpass', 0.6, lambda t: (800 + 1700 * min(1.0, t / 0.2)) * hi, lambda t: 0.24 * g * min(1.0, t / 0.07) * math.exp(-max(0.0, t - 0.09) / 0.16), 0.02),
           swept(seed + 2, 0.55, 'highpass', 0.7, lambda t: 3600, lambda t: 0.05 * g * min(1.0, t / 0.09) * math.exp(-t / 0.22), 0.03)]
    for i, (f, a, d) in enumerate([(2100, 0.1, 0.05), (2700, 0.07, 0.1), (1600, 0.08, 0.16), (2300, 0.05, 0.23), (1400, 0.04, 0.3)]):
        out.append(NO(seed + 3 + i, 0.035, 'bandpass', f * hi, f * 0.7 * hi, 1.6, a * g, d))
    return out
# ---- the screens' own sounds (1.74.0, the skill game-detail-bar's 3: "UI and HUD count too"): small, soft and short, each its
# own noise (NO, swept): a hover's breath of a tick, a press's soft click, a window's rise and fall, a slider's detent, the
# result's count-up tick, a new record's run up, a notice's two notes, the error card's low two tones (a star's chime, ui_star,
# went with the result sheet's stars in 1.78.1, the owner's word) ----
def ui_record(seed, g):
    """a new best time: a quick run up C6 E6 G6 C7, each a little bell, the last held, a shimmer over it"""
    out = []
    for i, m in enumerate((84, 88, 91, 96)):
        out.append(struck(NOTE(m), [(1.0, 1.0, 0.22 if i == 3 else 0.09), (2.0, 0.3, 0.06), (3.0, 0.12, 0.03)], 0.9 if i == 3 else 0.3, (0.3 if i < 3 else 0.38) * g, 0.075 * i))
    return out + crackle(seed, 0.6, 40.0, 0.04 * g, 0.24, 8000.0)
UI = {
    'ui_hover': lambda: [T('sine', 2400, 2300, 0.03, 0.07), NO(7400, 0.012, 'bandpass', 5200, 4800, 2.0, 0.06)],
    'ui_press': lambda: [NO(7401, 0.016, 'bandpass', 3200, 2000, 1.6, 0.38), T('sine', 820, 610, 0.045, 0.2), T('sine', 1650, 1500, 0.02, 0.06)],
    'ui_open': lambda: [swept(7402, 0.14, 'bandpass', 1.1, lambda t: 600 + 2600 * (t / 0.14), lambda t: 0.22 * min(1.0, t / 0.03) * min(1.0, (0.14 - t) / 0.05)),
                        T('sine', 520, 790, 0.11, 0.12), T('sine', 1560, 1580, 0.06, 0.04, 0.07)],
    'ui_close': lambda: [swept(7403, 0.1, 'bandpass', 1.1, lambda t: 2600 - 1900 * (t / 0.1), lambda t: 0.18 * min(1.0, t / 0.02) * min(1.0, (0.1 - t) / 0.04)),
                         T('sine', 700, 470, 0.08, 0.1)],
    'ui_slide': lambda: [NO(7404, 0.01, 'bandpass', 4400, 4000, 2.2, 0.22), T('sine', 1900, 1850, 0.018, 0.06)],
    'ui_tick': lambda: [T('sine', 1560, 1540, 0.035, 0.14), NO(7405, 0.008, 'bandpass', 6000, 5000, 2.0, 0.12)],
    'ui_record': lambda: ui_record(7407, 1.0),
    'ui_toast': lambda: [struck(NOTE(81), [(1.0, 1.0, 0.07), (2.0, 0.25, 0.03)], 0.2, 0.22), struck(NOTE(86), [(1.0, 1.0, 0.1), (2.0, 0.25, 0.04)], 0.3, 0.2, 0.09)],
    'ui_error': lambda: [T('square', 330, 320, 0.11, 0.42), T('square', 247, 240, 0.2, 0.42, 0.12), NO(7408, 0.02, 'lowpass', 900, 500, 0.8, 0.3)],
    # ---- the coin (1.80.0, the owner's): the continue screen's count, a coin dropped in, up again, the fall standing ----
    # each second of the count: a counter's dry tock (its knock, a hollow square and its octave under it)
    'coin_tick': lambda: [NO(7410, 0.012, 'bandpass', 2600, 1800, 1.6, 0.42), T('square', 880, 860, 0.05, 0.1), T('sine', 440, 430, 0.08, 0.2)],
    # ...its last three: higher and doubled, hurrying
    'coin_tick_hi': lambda: [NO(7411, 0.012, 'bandpass', 3400, 2400, 1.6, 0.45), T('square', 1320, 1300, 0.05, 0.12), T('sine', 660, 650, 0.08, 0.22),
                             T('square', 1320, 1300, 0.04, 0.07, 0.085), T('sine', 660, 650, 0.06, 0.12, 0.085)],
    # a coin dropped in: its clink (a small disc's partials, not a bell's: they stand apart), the slot's tick, its second clink
    # as it falls on, and the box's thunk under it
    'coin_in': lambda: [struck(2350, [(1.0, 1.0, 0.07), (1.93, 0.55, 0.05), (2.71, 0.35, 0.03), (3.9, 0.2, 0.02)], 0.25, 0.32), NO(7412, 0.006, 'highpass', 6000, 4500, 0.8, 0.5),
                        struck(2620, [(1.0, 1.0, 0.05), (2.3, 0.4, 0.03)], 0.15, 0.18, 0.055), NO(7413, 0.05, 'lowpass', 600, 220, 0.8, 0.45, 0.11), T('sine', 140, 90, 0.06, 0.3, 0.11)],
    # up again: the light gathering (a rush swept up from low to high), then at its top a bright chord struck (C5 E5 G5 C6, each
    # a moment after the last), a low boom as the burst throws the enemies back, and sparks falling glittering over it
    'coin_revive': lambda: [swept(7414, 0.4, 'bandpass', 1.2, lambda t: 500 + 4500 * (t / 0.4) ** 1.5, lambda t: 0.32 * min(1.0, t / 0.05) * min(1.0, (0.4 - t) / 0.08))]
                           + [struck(NOTE(m), [(1.0, 1.0, 0.35), (2.0, 0.3, 0.15), (3.0, 0.12, 0.06)], 1.0, 0.2, 0.28 + 0.025 * i) for i, m in enumerate((72, 76, 79, 84))]
                           + [T('sine', 95, 42, 0.5, 0.55, 0.3), NO(7415, 0.25, 'lowpass', 500, 120, 0.8, 0.5, 0.3)] + crackle(7416, 0.7, 30.0, 0.06, 0.32, 7500.0),
    # the count run out or given up: the light going out (a falling note and its octave under it), a soft low breath
    'coin_out': lambda: [T('triangle', 520, 130, 0.55, 0.3), T('sine', 260, 70, 0.6, 0.25, 0.05), NO(7417, 0.3, 'lowpass', 800, 200, 0.7, 0.2)],
}
SODA_SHAKE = (0.13, 0.32, 9.0)   # ThrowArt.SHAKE: the can shaken from 0.13 s into the throw for 0.32 s, up and down 9 times a second
SOUNDS = {
    # ---- stage 5, the toy room: plastic, springs, rubber bands, water. no real gunfire ----
    # the foam-dart blaster (1.52.0, NerfArt), as the owner's film sounds: each shot a short 'puk' of air, broad (each octave
    # from 300 Hz to 10 kHz about as loud as the next, gone in 30-40 ms) over a low thump about 90 Hz, and the shell's hollow
    # ring at 430 and 750 Hz. (Its first two noise layers as long as they were, so the sounds after it keep their noise)
    'toy_shot_rifle': lambda: [N(0.09, 'bandpass', 450, 400, 1.4, 0.48), N(0.05, 'bandpass', 7200, 6000, 1.4, 0.3), NO(4840, 0.1, 'bandpass', 900, 800, 1.4, 0.46, 0.004),
                               NO(4857, 0.1, 'bandpass', 1800, 1500, 1.4, 0.18, 0.006), NO(4858, 0.09, 'bandpass', 3600, 3000, 1.4, 0.14, 0.008), NO(4859, 0.05, 'highpass', 9000, 8000, 0.7, 0.12, 0.008),
                               NO(4860, 0.06, 'bandpass', 230, 200, 1.4, 0.4, 0.004), T('sine', 95, 70, 0.08, 0.14, 0.004), T('sine', 430, 410, 0.06, 0.15, 0.004), T('sine', 760, 730, 0.04, 0.08, 0.004)],
    # ...the dart striking: a short dull 'tup', its rubber tip on plastic (the film's, on the target: 10 ms, 300 to 900 Hz)
    'toy_hit_rifle': lambda: [T('sine', 520, 400, 0.03, 0.5), T('sine', 880, 820, 0.02, 0.22), N(0.03, 'bandpass', 900, 600, 1.2, 0.4)],
    'toy_mag_out': lambda: [N(0.03, 'bandpass', 1900, 1200, 2, 0.5), T('square', 720, 480, 0.025, 0.12), T('sine', 300, 180, 0.05, 0.25, 0.16), N(0.03, 'lowpass', 900, 300, 1, 0.3, 0.16)],
    'toy_mag_in': lambda: [N(0.025, 'bandpass', 1500, 900, 2, 0.5), T('square', 520, 380, 0.03, 0.14), N(0.03, 'bandpass', 2400, 1500, 2, 0.55, 0.07), T('square', 900, 600, 0.025, 0.14, 0.07)],
    'toy_slide': lambda: [N(0.07, 'highpass', 1800, 3200, 1, 0.4), T('square', 600, 420, 0.03, 0.1), N(0.05, 'highpass', 3200, 1700, 1, 0.5, 0.13), T('square', 820, 520, 0.03, 0.14, 0.13)],
    # pump water gun: a jet of water, a splash; the stopper pops, the tank gurgles full, three squeaky pumps
    # the pump water gun (1.56.0, WaterArt, Squirts): the trigger's valve clicks open and the jet goes, a hard hiss of water
    # under pressure over its wet middle (1-2 kHz) and its low rush, sputtering out as the pressure goes. (The noise its
    # first sound drew is drawn and dropped: the sounds after it keep theirs)
    'toy_shot_shotgun': lambda: [SPENT(0.84), NO(4980, 0.012, 'bandpass', 2400, 1800, 2.0, 0.45), T('square', 900, 700, 0.012, 0.08), NO(4981, 0.30, 'highpass', 3800, 2400, 0.7, 0.55, 0.008),
                                 NO(4982, 0.26, 'bandpass', 1700, 1100, 0.9, 0.62, 0.006), NO(4983, 0.18, 'lowpass', 600, 250, 0.7, 0.35, 0.01)]
                                + [NO(4984 + i, 0.03, 'bandpass', 1300 - 150 * i, 900 - 100 * i, 1.5, 0.22 - 0.05 * i, 0.2 + 0.04 * i) for i in range(3)],
    # ...where it lands: a splash (its wet middle, the spray's hiss), a dull plop, a drip or two after
    'toy_hit_shotgun': lambda: [SPENT(0.32), NO(4990, 0.22, 'bandpass', 1300, 500, 0.8, 0.6), NO(4991, 0.16, 'highpass', 4200, 2500, 0.8, 0.35, 0.01), T('sine', 380, 160, 0.06, 0.2),
                                T('sine', 1800, 2600, 0.025, 0.08, 0.07), T('sine', 1500, 2200, 0.02, 0.06, 0.12)],
    'toy_cork': lambda: [T('sine', 280, 980, 0.05, 0.6), N(0.03, 'bandpass', 1400, 800, 2, 0.35)],
    'toy_glug': lambda: [T('sine', 170, 250, 0.09, 0.55), T('sine', 190, 280, 0.09, 0.55, 0.16), T('sine', 210, 310, 0.09, 0.55, 0.32), T('sine', 235, 340, 0.09, 0.5, 0.48), T('sine', 260, 380, 0.09, 0.45, 0.64),
                 N(0.8, 'lowpass', 500, 900, 0.8, 0.22)],
    'toy_pump': lambda: [N(0.09, 'highpass', 2200, 4200, 0.8, 0.45), T('sine', 900, 1500, 0.07, 0.16, 0.03)],
    # the tack crossbow (1.54.0, XbowArt), as the owner's film sounds as it is let go: a short bright snap (the film's, about
    # 20 ms: loudest from 5 kHz up, with a low knock about 70 Hz under it), the steel bow's short thrum and the tack's whoosh
    # off. (The noise it drew when it was the laser pointer rifle's, and before, drawn and dropped: the sounds after it keep theirs)
    'toy_shot_sniper': lambda: [SPENT(0.03), NO(4903, 0.012, 'highpass', 6500, 4500, 0.7, 0.75), NO(4904, 0.018, 'bandpass', 2600, 1700, 1.0, 0.45), T('sine', 85, 52, 0.07, 0.7),
                                T('triangle', 196, 188, 0.16, 0.14, 0.004), T('sine', 392, 380, 0.1, 0.06, 0.004), NO(4905, 0.09, 'bandpass', 2400, 900, 1.4, 0.12, 0.01),
                                T('sine', 300, 210, 0.03, 0.25, 0.012), NO(4906, 0.02, 'bandpass', 700, 500, 1.2, 0.3, 0.012)],
    # ...its tack striking a toy soldier: a plastic 'tok' and the needle's prick
    'toy_hit_sniper': lambda: [SPENT(0.03), T('sine', 240, 150, 0.05, 0.5), NO(4907, 0.012, 'bandpass', 2200, 1500, 1.4, 0.45), T('sine', 1650, 1500, 0.025, 0.1),
                              NO(4908, 0.006, 'highpass', 6000, 4500, 0.8, 0.3)],
    'toy_stretch': lambda: [T('sawtooth', 210, 540, 0.62, 0.2), T('sine', 420, 1080, 0.62, 0.1), N(0.6, 'bandpass', 700, 1700, 4, 0.2), N(0.03, 'bandpass', 2200, 1400, 2, 0.5, 0.64)],
    'toy_tack': lambda: [T('square', 2600, 1900, 0.02, 0.1), N(0.02, 'highpass', 4000, 3000, 1, 0.3)],
    # the cap gun (1.48.0, CapArt): '딱!' every shot, the cap's sharp crack (the paper and the powder bursting: a bright snap and
    # its body), the hammer's knock in the plastic and a small low pop, a crackle of the burning powder after it and the gun's
    # faint ring. (Its first three layers' noise as it was: the sounds after it keep theirs; the rest have noise of their own)
    'toy_shot_smg': lambda: [N(0.03, 'highpass', 4200, 2200, 0.7, 1.35), N(0.05, 'bandpass', 1900, 900, 0.9, 0.9), T('square', 1500, 520, 0.018, 0.22),
                             T('sine', 240, 95, 0.05, 0.5), T('sine', 3300, 3240, 0.07, 0.07, 0.004), NO(4801, 0.09, 'bandpass', 3600, 1500, 0.8, 0.22, 0.012)]
                            + [NO(4810 + i, 0.004, 'highpass', 5200, 4200, 1, 0.35 - 0.08 * i, 0.02 + 0.017 * i) for i in range(4)],
    'toy_hit_smg': lambda: [N(0.02, 'bandpass', 2000, 1200, 2, 0.4), T('sine', 600, 300, 0.03, 0.2)],
    # the latch pushed and the cylinder swung out on its crane: the latch's click, the crane's short slide, its stop
    'toy_cyl_open': lambda: [N(0.03, 'bandpass', 2600, 1700, 2, 0.8), T('square', 1250, 1000, 0.015, 0.2), NO(4820, 0.09, 'bandpass', 1800, 2600, 1.4, 0.24, 0.02),
                             NO(4821, 0.018, 'bandpass', 2200, 1500, 2, 0.8, 0.11), T('square', 900, 760, 0.02, 0.22, 0.11), T('sine', 2650, 2630, 0.12, 0.1, 0.11)],
    # the burnt ring flicked off with a finger: the nail's 'tok' on the plastic, and the ring landing far off, bouncing
    'toy_ring_off': lambda: [T('square', 1700, 1150, 0.016, 0.16), N(0.02, 'highpass', 3800, 2600, 1, 0.35), T('sine', 900, 700, 0.04, 0.22)]
                            + [x for i, (d, g) in enumerate([(0.5, 0.2), (0.57, 0.13), (0.61, 0.08), (0.635, 0.05)])
                               for x in (NO(4830 + i, 0.008, 'bandpass', 3000, 2400, 2, g, d), T('square', 2100 - 150 * i, 1900 - 150 * i, 0.008, g * 0.4, d))],
    # the next ring pressed onto the cylinder's star: two quick plastic clicks as it seats, and the body's knock
    'toy_ring_on': lambda: [N(0.025, 'bandpass', 2000, 1400, 2, 0.8), T('square', 1350, 1100, 0.014, 0.22), T('sine', 640, 460, 0.04, 0.3),
                            N(0.02, 'bandpass', 2800, 2000, 2, 0.7, 0.035), T('square', 1550, 1300, 0.012, 0.2, 0.035)],
    # the wrist's snap that shuts the cylinder: its clack home, the latch catching, a short ring of the steel
    'toy_cyl_shut': lambda: [N(0.035, 'bandpass', 1700, 850, 1.5, 0.8), T('square', 560, 320, 0.03, 0.22), T('sine', 190, 110, 0.06, 0.35),
                             NO(4840, 0.012, 'highpass', 4200, 3000, 1, 0.45, 0.022), T('square', 1500, 1400, 0.012, 0.12, 0.022),
                             T('sine', 1950, 1940, 0.16, 0.08, 0.004), T('sine', 2870, 2860, 0.1, 0.05, 0.004)],
    # bottle rocket: the fuse fizzes, then a long whistle away, and a pop with crackles
    'toy_shot_rocket': lambda: [N(0.22, 'highpass', 6500, 4200, 0.6, 0.5), N(0.9, 'bandpass', 1100, 3800, 1.2, 0.7, 0.2), T('sine', 1500, 2700, 0.85, 0.2, 0.22), N(0.5, 'lowpass', 900, 250, 0.6, 0.3, 0.2)],
    'toy_boom': lambda: [N(0.22, 'lowpass', 3200, 200, 0.7, 1.5), T('sine', 210, 70, 0.22, 0.8), N(0.03, 'highpass', 6000, 3500, 0.8, 0.5, 0.18), N(0.03, 'highpass', 5500, 3200, 0.8, 0.45, 0.27),
                 N(0.03, 'highpass', 6500, 3800, 0.8, 0.4, 0.35), N(0.03, 'highpass', 5800, 3400, 0.8, 0.35, 0.46), N(0.03, 'highpass', 6200, 3600, 0.8, 0.28, 0.58), N(0.5, 'bandpass', 2400, 900, 0.8, 0.25, 0.1)],
    'toy_fuse': lambda: [N(0.55, 'highpass', 6800, 4600, 0.6, 0.45), N(0.06, 'bandpass', 2600, 1800, 2, 0.5), T('square', 1800, 1200, 0.02, 0.1)],
    'toy_tube': lambda: [N(0.2, 'lowpass', 800, 300, 0.8, 0.5), T('sine', 240, 150, 0.12, 0.3, 0.14)],
    # the rest of the toy box
    # the dart pistol (1.63.0, DartGunArt), as the owner's film has it go off: the sear's click, the spring's thwack and its
    # coil ringing a moment (a short 'boing'), the puff of air out of the muzzle and the dart's whoosh away. (The noise it
    # drew when it was the suction-dart pistol's, drawn and dropped: the sounds after it keep theirs)
    'toy_shot_pistol': lambda: [SPENT(0.04), NO(5500, 0.006, 'highpass', 5500, 3500, 0.7, 0.7), NO(5501, 0.025, 'bandpass', 1800, 900, 1.0, 0.6), T('triangle', 260, 140, 0.05, 0.45),
                                T('sine', 820, 760, 0.18, 0.16, 0.005), T('sine', 1640, 1520, 0.09, 0.06, 0.005), NO(5502, 0.08, 'lowpass', 2200, 500, 0.8, 0.35, 0.004),
                                NO(5503, 0.12, 'bandpass', 2600, 1200, 1.5, 0.12, 0.01)],
    # ...its dart's soft point striking a toy soldier: a plastic 'tok', the flight's flutter
    'toy_hit_pistol': lambda: [SPENT(0.03), T('sine', 300, 180, 0.05, 0.45), NO(5504, 0.012, 'bandpass', 2000, 1300, 1.4, 0.4), T('sine', 1200, 1050, 0.02, 0.08),
                               T('sawtooth', 190, 175, 0.06, 0.04, 0.01)],
    'toy_shot_gl': lambda: [T('triangle', 260, 110, 0.16, 0.8), T('sine', 520, 260, 0.1, 0.3), N(0.04, 'bandpass', 1500, 600, 1.5, 0.4)],
    # the rubber-band gatling (1.55.0, GatlingArt): each shot a band let go off its barrel's tip: the snap as it leaves the
    # peg, the rubber's short slap and its low twang dying at once, the wooden tick of the finger that let it go (the noise
    # these two drew before is drawn and dropped: every later sound keeps its own)
    'toy_shot_lmg': lambda: [SPENT(0.025), NO(4930, 0.009, 'highpass', 5600, 3400, 0.8, 0.55), NO(4931, 0.028, 'bandpass', 1700, 800, 1.1, 0.4), T('triangle', 340, 150, 0.055, 0.5),
                             T('sine', 680, 320, 0.03, 0.12), T('sine', 1250, 980, 0.012, 0.1, 0.006), NO(4932, 0.006, 'bandpass', 2500, 1800, 2, 0.18, 0.006)],
    # ...where it strikes: the band's flat slap
    'toy_hit_lmg': lambda: [SPENT(0.025), NO(4933, 0.016, 'bandpass', 2300, 1200, 1.4, 0.45), T('sine', 430, 230, 0.03, 0.2), NO(4934, 0.006, 'highpass', 5200, 3600, 0.8, 0.2)],
    # the toy flamethrower's gas going through its burner (1.47.0: a deep roar and its rush, twenty a second; as much noise
    # as the spray can's hiss took before it, so that the sounds after keep theirs)
    'toy_shot_flame': lambda: [N(0.2, 'lowpass', 650, 320, 0.7, 0.6), N(0.12, 'bandpass', 1400, 800, 0.7, 0.32)],
    # the 30 cm ruler landing on a wooden toy box (1.59.0, ruler_strike): its click and its ring over the box's hollow knock
    # (the wood's two notes and the box's air under them). (The noise its first sound drew is drawn and dropped: the sounds
    # after it keep theirs)
    'toy_ruler': lambda: [SPENT(0.03)] + ruler_strike(5128) + [struck(1.0, [(560, 1.0, 0.03), (1230, 0.55, 0.016), (2050, 0.3, 0.009)], 0.12, 0.28), T('sine', 240, 200, 0.07, 0.12),
                          NO(5130, 0.012, 'bandpass', 1900, 1300, 2.0, 0.35)],
    'toy_click': lambda: [N(0.03, 'bandpass', 1900, 1200, 2, 0.5), T('square', 720, 480, 0.025, 0.12)],
    # ---- the toy room's screens (new sounds go here, at the end: the ones above keep their noise) ----
    # the twin-bell alarm clock of the last 30 seconds: its hammer between two bells, 23 strokes a second, dying away
    'toy_alarm': lambda: [T('sine', BELL[i % 2], BELL[i % 2] * 0.996, 0.07, 0.85 * RING(i), i * 0.043) for i in range(32)]
        + [T('sine', BELL[i % 2] * 2.76, BELL[i % 2] * 2.74, 0.04, 0.3 * RING(i), i * 0.043) for i in range(32)]
        + [N(0.012, 'highpass', 5200, 3600, 1, 0.4 * RING(i), i * 0.043) for i in range(32)],
    # a package torn open at the toy shop's shelf: the card ripping in a stutter that rises, then the bubble's pop
    'toy_rip': lambda: [N(0.022, 'bandpass', 2200 + i * 90, 3000 + i * 90, 1.2, 0.85, i * 0.0125) for i in range(22)]
        + [N(0.3, 'highpass', 3000, 5200, 0.7, 0.45), T('sine', 720, 300, 0.06, 0.7, 0.3), N(0.04, 'lowpass', 1500, 400, 0.8, 0.4, 0.3)],
    # ---- toys break (scripts/toybreak.gd) ----
    # a plastic soldier toppling on its base: two hollow knocks and a duller one as it lies
    'toy_clatter': lambda: [N(0.03, 'bandpass', 1300, 800, 3, 0.95), T('sine', 520, 300, 0.05, 0.45), N(0.025, 'bandpass', 1500, 1000, 3, 0.6, 0.09), T('sine', 610, 380, 0.035, 0.28, 0.09),
                    N(0.05, 'lowpass', 700, 220, 0.8, 0.7, 0.19), T('sine', 210, 120, 0.07, 0.45, 0.19)],
    # an action figure's ball joints coming out: three quick pops
    'toy_pop': lambda: [T('sine', 420, 1500, 0.04, 0.8), N(0.02, 'bandpass', 2000, 1200, 2, 0.4), T('sine', 520, 1700, 0.03, 0.5, 0.055), T('sine', 380, 1300, 0.035, 0.45, 0.1), N(0.015, 'bandpass', 2400, 1500, 2, 0.3, 0.1)],
    # a wind-up key running wild: a ratchet rattling down as the spring lets go
    'toy_unwind': lambda: [N(0.012, 'bandpass', 2700 - i * 34, 1900 - i * 26, 2.5, 0.75 - i * 0.008, 0.016 * i + 0.00042 * i * i) for i in range(38)]
        + [T('square', 950 - i * 12, 640 - i * 8, 0.011, 0.11, 0.016 * i + 0.00042 * i * i) for i in range(38)] + [T('sawtooth', 230, 90, 1.1, 0.12)],
    # ...and the puff as it gives out
    'toy_puff': lambda: [N(0.3, 'lowpass', 1900, 280, 0.7, 0.85), N(0.2, 'highpass', 3600, 1800, 0.7, 0.25), T('sine', 170, 70, 0.13, 0.45)],
    # a brick figure coming apart: its bricks scattering over the floor
    'toy_crumble': lambda: [N(0.02, 'bandpass', f, f * 0.7, 2.5, g, d) for f, g, d in CRUMBLE] + [T('square', f * 0.4, f * 0.3, 0.014, g * 0.16, d) for f, g, d in CRUMBLE],
    # a brick underfoot
    'toy_rattle': lambda: [N(0.018, 'bandpass', 2200, 1500, 2.5, 0.65), T('square', 820, 560, 0.02, 0.11), N(0.016, 'bandpass', 1700, 1150, 2.5, 0.45, 0.062), T('square', 640, 450, 0.018, 0.08, 0.062)],
    # a wet shoe on the floor
    'toy_squeak': lambda: [T('sine', 1500, 2500, 0.05, 0.36), T('sine', 2500, 1850, 0.045, 0.3, 0.045), N(0.06, 'bandpass', 3000, 2200, 3, 0.12)],
    # soda: the hiss of it, and bubbles coming up through the syrup
    'toy_fizz': lambda: [N(0.9, 'highpass', 5200, 7000, 0.6, 0.34)] + [T('sine', 480 + i * 70, 900 + i * 90, 0.03, 0.2, 0.05 + i * 0.1) for i in range(8)],
    # a spark across the works of a wind-up car
    'toy_zap': lambda: [N(0.03, 'highpass', 6000, 3000, 0.8, 0.6), T('sawtooth', 112, 92, 0.05, 0.25), N(0.02, 'highpass', 7000, 4000, 0.8, 0.4, 0.04)],
    # a stud popping off a brick
    'toy_stud': lambda: [T('square', 1900, 1400, 0.012, 0.13), N(0.012, 'bandpass', 3000, 2200, 3, 0.38)],
    # the claw's motor running it down its cable, and the clack as it stops
    'toy_crane': lambda: [T('sawtooth', 140, 196, 0.5, 0.2), N(0.5, 'bandpass', 900, 1300, 3, 0.16), N(0.03, 'bandpass', 1500, 900, 2, 0.6, 0.5), T('square', 430, 300, 0.03, 0.14, 0.5)],
    # a broom across the floor: two strokes
    'toy_sweep': lambda: [N(0.5, 'bandpass', 1200, 2800, 0.8, 0.55), N(0.6, 'bandpass', 1000, 2400, 0.8, 0.5, 0.62), N(0.4, 'highpass', 4200, 5600, 0.7, 0.16, 0.1)],
    # ---- stage 6-1, the elves' Silverwood (scripts/folk.gd, scripts/elfwood.gd): glass, wind and bells. no gunfire either ----
    # a repeating crossbow's bolt of light: a short bright note falling, glass over it
    'elf_bolt': lambda: [T('triangle', 1700, 720, 0.08, 0.5), T('sine', 2700, 1350, 0.05, 0.2), N(0.03, 'highpass', 5000, 3000, 0.8, 0.3)],
    # a longbow let go: the string's thrum and the arrow's rush
    'elf_arrow': lambda: [T('sine', 190, 92, 0.17, 0.65), N(0.16, 'bandpass', 1900, 600, 1.0, 0.5), T('triangle', 950, 420, 0.05, 0.2)],
    # a mage's ball of light sent on its way: a hum rising; and its burst
    'elf_orb': lambda: [T('sine', 220, 520, 0.4, 0.34), T('sine', 330, 780, 0.4, 0.2), N(0.3, 'bandpass', 900, 2200, 2, 0.14)],
    'elf_pop': lambda: [T('sine', 300, 80, 0.2, 0.8), N(0.18, 'lowpass', 2600, 300, 0.7, 0.85), T('sine', 1400, 500, 0.1, 0.25)],
    # a blade dancer: the swing through the air, the cut landing, the wind under a leap
    'elf_swish': lambda: [N(0.12, 'bandpass', 1400, 3600, 1.2, 0.6)],
    'elf_cut': lambda: [N(0.05, 'bandpass', 2600, 1200, 1.5, 0.9), T('square', 700, 250, 0.05, 0.22), T('sine', 2400, 1700, 0.08, 0.14, 0.01)],
    'elf_wind': lambda: [N(0.25, 'bandpass', 700, 2400, 0.9, 0.5), N(0.2, 'highpass', 3000, 5000, 0.7, 0.16)],
    # a step through the air: gone with a rising note, there with a falling one
    'elf_blink': lambda: [T('sine', 900, 2400, 0.09, 0.4), T('sine', 2400, 700, 0.14, 0.3, 0.07), N(0.1, 'highpass', 4000, 6000, 0.8, 0.18)],
    # a rune drawn on the floor: three notes stacked, held
    'elf_rune': lambda: [T('sine', 660, 658, 0.3, 0.3), T('sine', 990, 988, 0.3, 0.2, 0.05), T('sine', 1320, 1316, 0.35, 0.16, 0.1)],
    # the great sphere's beam waking
    'elf_beam': lambda: [T('sawtooth', 110, 220, 0.9, 0.28), T('sine', 440, 880, 0.9, 0.24), N(0.8, 'bandpass', 1200, 2600, 2, 0.18)],
    # a wind chime: an obelisk's warning, a bolt off mirror bark, the amplifying circle
    'elf_chime': lambda: [T('sine', 2093, 2089, 0.5, 0.34), T('sine', 2637, 2632, 0.45, 0.24, 0.06), T('sine', 3136, 3130, 0.4, 0.18, 0.13)],
    # a gravity-spore puffball bursting: a soft thump and the spores hissing up
    'elf_puff': lambda: [N(0.3, 'lowpass', 1700, 250, 0.7, 0.9), T('sine', 150, 60, 0.15, 0.5), N(0.5, 'highpass', 3000, 5200, 0.7, 0.2, 0.05)],
    # a portal taking you: a sweep up and a bell where you arrive
    'elf_portal': lambda: [T('sine', 300, 1200, 0.3, 0.4), T('sine', 450, 1800, 0.3, 0.24), N(0.35, 'bandpass', 800, 3000, 1.5, 0.24), T('sine', 1568, 1560, 0.4, 0.2, 0.25)],
    # the moonwell's water as it mends you: three drops, each a little higher
    'elf_well': lambda: [T('sine', 880, 1500, 0.06, 0.3), T('sine', 1040, 1750, 0.06, 0.26, 0.11), T('sine', 1240, 2100, 0.06, 0.22, 0.2), N(0.3, 'lowpass', 900, 500, 0.8, 0.1)],
    # the alchemist's bomb (stage 6's shared throwable): the flask breaking, what was in it going up with a whoosh
    'elf_flask': lambda: [N(0.05, 'highpass', 5200, 2600, 0.8, 1.0), T('square', 2400, 1500, 0.02, 0.14), N(0.3, 'lowpass', 2600, 260, 0.7, 1.1, 0.02), T('sine', 240, 62, 0.28, 0.85, 0.02),
                  N(0.02, 'highpass', 6000, 4000, 0.8, 0.4, 0.12), N(0.02, 'highpass', 6500, 4200, 0.8, 0.3, 0.2), N(0.35, 'bandpass', 900, 2600, 1.2, 0.2, 0.05)],
    # ---- the race battle (five a side, four races): each race's arms in a register of its own, so the ear can tell them apart ----
    # ---- the elves' arcane repeating crossbow: a taut string, glass over it ----
    # its quick shot: the string's snap and a glassy shimmer
    'rm_xbow': lambda: [N(0.02, 'bandpass', 2600, 1500, 2, 0.6), T('triangle', 1150, 520, 0.06, 0.45), T('sine', 3136, 3120, 0.12, 0.14, 0.005), T('sine', 4186, 4160, 0.1, 0.08, 0.012)],
    # the heavy shot charging: a hum climbing for 0.9 s, trembling faster as it goes
    'rm_xbow_charge': lambda: [H('triangle', 220, 587, 0.9, 0.16, 0.0, 0.6, 0.03), H('triangle', 223, 595, 0.9, 0.12, 0.0, 0.6, 0.03), H('sine', 440, 1175, 0.9, 0.07, 0.0, 0.85, 0.03), BACK(N(0.9, 'bandpass', 3600, 1200, 3, 0.25))],
    # ...charged: three strings of a harp, one after another
    'rm_xbow_full': lambda: pluck(NOTE(76), 0.36) + pluck(NOTE(79), 0.32, 0.035) + pluck(NOTE(84), 0.3, 0.07) + [N(0.012, 'highpass', 5000, 3500, 1, 0.2)],
    # ...let go: a deeper thump of the string, the glass ringing longer
    'rm_xbow_big': lambda: [T('sine', 200, 80, 0.2, 0.85), T('triangle', 760, 250, 0.12, 0.5), N(0.05, 'bandpass', 2000, 800, 1.5, 0.7), T('sine', 2637, 2610, 0.4, 0.2, 0.01), T('sine', 3951, 3915, 0.36, 0.13, 0.02), T('sine', 5274, 5220, 0.3, 0.08, 0.03),
                           N(0.3, 'highpass', 6000, 3500, 0.8, 0.14, 0.01)],
    # an arrow glancing off stone: a glassy ping at C5; its second glance, at G5
    'rm_rico1': lambda: ping(NOTE(72), 0.42),
    'rm_rico2': lambda: ping(NOTE(79), 0.42),
    # its core spun round, drawing mana in: a whirr quickening and rising, a click as it locks
    'rm_xbow_reload': lambda: [T('sine', 520 + 34 * i, 640 + 40 * i, 0.035, 0.16 + 0.005 * i, 0.085 * i - 0.00135 * i * i) for i in range(25)]
        + [N(0.02, 'bandpass', 2400 + 70 * i, 1700 + 50 * i, 3, 0.2 + 0.008 * i, 0.085 * i - 0.00135 * i * i) for i in range(25)]
        + [H('triangle', 165, 494, 1.28, 0.14, 0.0, 1.0, 0.03), H('triangle', 168, 503, 1.28, 0.1, 0.0, 1.0, 0.03), BACK(N(1.28, 'bandpass', 4200, 1000, 2, 0.3)), N(0.03, 'bandpass', 2400, 1500, 2, 0.7, 1.3), T('square', 1100, 700, 0.025, 0.16, 1.3),
           T('sine', 1568, 1560, 0.1, 0.14, 1.3)],
    # ---- the dwarves' rune steam scatter-cannon: brass, a boiler, steam ----
    # its blast: the boiler's boom and the bolt's knock, steam bursting out after
    'rm_cannon': lambda: [T('sine', 230, 52, 0.4, 0.8), T('triangle', 115, 46, 0.3, 0.4), N(0.25, 'lowpass', 2600, 180, 0.7, 1.2), N(0.05, 'bandpass', 1400, 650, 1.5, 0.9), T('square', 330, 120, 0.04, 0.25), N(0.5, 'highpass', 3200, 5600, 0.7, 0.4, 0.03)],
    # steam let out at the valve
    'rm_vent': lambda: [N(0.06, 'bandpass', 1500, 700, 1.5, 0.45), T('square', 480, 300, 0.03, 0.1), N(1.0, 'bandpass', 3000, 5200, 0.8, 0.42, 0.02), N(1.0, 'highpass', 5000, 7000, 0.7, 0.2, 0.02), N(0.7, 'bandpass', 3400, 5400, 0.8, 0.16, 0.3)],
    # its breech thrown open, and shut on the new charge: two clanks of brass
    'rm_cannon_reload': lambda: clank(640, 0.8) + [T('sine', 190, 110, 0.07, 0.4)] + clank(500, 0.9, 1.35) + [T('sine', 170, 80, 0.1, 0.6, 1.35), N(0.05, 'lowpass', 800, 250, 0.8, 0.6, 1.35)],
    # an alchemical grenade sent off: a hollow thunk from the tube
    'rm_gren': lambda: [T('sine', 220, 82, 0.16, 0.8), N(0.07, 'bandpass', 620, 380, 4, 0.9), N(0.06, 'lowpass', 1400, 300, 0.8, 0.6), T('triangle', 440, 170, 0.07, 0.25)],
    # ...bursting: its glass, a small sharp bang, what was in it fizzing
    'rm_gren_boom': lambda: [N(0.04, 'highpass', 5600, 2800, 0.8, 0.9), T('square', 2600, 1500, 0.02, 0.12), N(0.2, 'lowpass', 2800, 300, 0.7, 1.1, 0.015), T('sine', 230, 70, 0.2, 0.8, 0.015), N(0.02, 'highpass', 6200, 4200, 0.8, 0.35, 0.1),
                            N(0.3, 'bandpass', 1600, 4200, 2, 0.22, 0.04)],
    # ---- the orcs' great sword and chain axe: low wind, iron, a growl ----
    # the great sword swung: a slab of iron through the air
    'rm_swing': lambda: [BACK(N(0.1, 'bandpass', 760, 300, 1.0, 1.1)), N(0.16, 'bandpass', 760, 230, 1.0, 1.1, 0.1), H('sine', 190, 115, 0.26, 0.22, 0.0, 0.1, 0.15)],
    # the third, heavier swing: a growl as the red wave tears off the blade
    'rm_swing_big': lambda: [BACK(N(0.13, 'bandpass', 700, 240, 1.0, 1.2)), N(0.24, 'bandpass', 700, 180, 1.0, 1.2, 0.13), T('sawtooth', 110, 68, 0.3, 0.45, 0.1), T('sawtooth', 141, 87, 0.3, 0.4, 0.1), N(0.22, 'bandpass', 2200, 600, 1.5, 0.5, 0.13),
                            T('sine', 170, 62, 0.2, 0.5, 0.13)],
    # the sword biting: a meaty thud, an edge of metal
    'rm_blade_hit': lambda: [N(0.09, 'lowpass', 1100, 180, 0.8, 1.1), T('sine', 200, 68, 0.12, 0.7), N(0.035, 'bandpass', 3000, 1600, 2, 0.8), T('square', 1250, 900, 0.04, 0.16), T('sine', 2350, 2310, 0.1, 0.14, 0.004), T('sine', 3540, 3480, 0.06, 0.07, 0.004)],
    # the chain axe thrown: turning over and over, its chain paying out
    'rm_axe': lambda: [N(0.08, 'bandpass', 420 + 60 * i, 1100, 0.8, 1.5 - 0.18 * i, 0.085 * i) for i in range(5)] + [N(0.012, 'bandpass', 3000 + 400 * (i % 3), 2200, 3, 0.7, 0.02 + 0.033 * i) for i in range(11)]
        + [T('square', 1500 + 230 * (i % 3), 1200, 0.01, 0.12, 0.02 + 0.033 * i) for i in range(11)],
    # ...lodging: a thunk, the chain clanking taut
    'rm_axe_hit': lambda: [T('sine', 200, 68, 0.12, 0.9), N(0.07, 'lowpass', 1200, 200, 0.8, 1.0), N(0.03, 'bandpass', 2400, 1300, 2, 0.6)] + clank(900, 0.45, 0.06) + clank(1150, 0.3, 0.13),
    # ...reeling its owner in: the chain's rattle, faster and higher
    'rm_chain': lambda: [N(0.014, 'bandpass', 2000 + 90 * i, 1500 + 70 * i, 3, 0.8 + 0.02 * i, 0.036 * i - 0.0006 * i * i) for i in range(22)]
        + [T('square', 800 + 46 * i, 640 + 36 * i, 0.012, 0.14, 0.036 * i - 0.0006 * i * i) for i in range(22)] + [BACK(N(0.5, 'bandpass', 1800, 600, 1.5, 0.45))],
    # ---- the demons' hellfire staff: dry wood burning, a dark low ----
    # one ember spat out (the game raises its pitch with the heat)
    'rm_ember': lambda: ember(),
    # ...at critical heat: the same, lava boiling low under it
    'rm_ember_hot': lambda: ember() + [T('sine', 180, 88, 0.07, 0.4), N(0.07, 'lowpass', 520, 200, 0.8, 0.7)],
    # the staff sealed, overheated: a chain lock's clang, then two seconds of it cooling
    'rm_seal': lambda: clank(330, 1.0) + clank(495, 0.5, 0.012) + [T('sine', 170, 70, 0.15, 0.6), N(2.0, 'highpass', 6800, 3600, 0.7, 0.4, 0.1), N(1.5, 'bandpass', 3600, 1600, 1, 0.2, 0.1), N(1.2, 'highpass', 5200, 3400, 0.7, 0.1, 0.8)],
    # the soul-draining beam: a dark drone and the pull of it (one after another while the beam is held)
    'rm_drain': lambda: [H('triangle', 146.8, 138.6, 0.5, 0.2, 0.0, 0.04, 0.04), H('sawtooth', 73.4, 69.3, 0.5, 0.2, 0.0, 0.04, 0.04), H('sawtooth', 77.8, 73.4, 0.5, 0.14, 0.0, 0.04, 0.04), BACK(T('sine', 330, 124, 0.5, 0.2)),
                        BACK(N(0.5, 'bandpass', 1500, 320, 2.5, 0.5))],
    # ---- everyone's rune dagger and alchemical flasks ----
    # the dagger: a quick thin slash, a sparkle off the rune
    'rm_dagger': lambda: [N(0.07, 'bandpass', 3000, 5400, 1.5, 0.7), N(0.04, 'highpass', 6000, 4500, 0.8, 0.2, 0.015), T('sine', 4186, 3900, 0.07, 0.1, 0.025), T('sine', 5588, 5300, 0.05, 0.06, 0.04)],
    # ...its finishing blow: a short suck inward, a sharp crack
    'rm_execute': lambda: [BACK(N(0.14, 'bandpass', 2600, 500, 2, 0.8)), BACK(T('sine', 640, 170, 0.14, 0.3)), N(0.035, 'highpass', 4500, 2200, 0.7, 1.1, 0.15), N(0.07, 'bandpass', 1900, 700, 1.2, 0.9, 0.15), T('square', 1500, 480, 0.03, 0.2, 0.15),
                          T('sine', 230, 70, 0.12, 0.8, 0.15)],
    # a missile parried: rune steel ringing clear, then the air drawn back in
    'rm_parry': lambda: [N(0.015, 'highpass', 5000, 3000, 1, 0.7), T('sine', 1760, 1752, 0.45, 0.4), T('sine', 2637, 2628, 0.35, 0.2), T('sine', 4858, 4840, 0.18, 0.1), T('square', 880, 870, 0.04, 0.12), BACK(N(0.38, 'bandpass', 2600, 500, 1.2, 0.6, 0.22)),
                        BACK(N(0.38, 'highpass', 5000, 3000, 0.7, 0.15, 0.22))],
    # the parry stance taken: a small rising 'shing'
    'rm_parry_up': lambda: [T('sine', 2200, 4300, 0.13, 0.2), T('triangle', 1100, 2150, 0.09, 0.14), N(0.11, 'highpass', 5000, 7500, 1, 0.25)],
    # a flask thrown
    'rm_throw': lambda: [BACK(N(0.06, 'bandpass', 1400, 700, 1.2, 0.55)), N(0.14, 'bandpass', 1400, 520, 1.2, 0.55, 0.06)],
    # an oil flask landing: the glass, then the oil spreading
    'rm_oil': lambda: [N(0.05, 'highpass', 5500, 3000, 0.8, 0.9), T('sine', 3300, 3180, 0.06, 0.14), T('sine', 4500, 4350, 0.05, 0.1, 0.02), N(0.02, 'highpass', 6500, 4500, 0.8, 0.35, 0.07), N(0.3, 'lowpass', 1400, 260, 0.8, 0.9, 0.08),
                      N(0.2, 'bandpass', 900, 420, 1.5, 0.5, 0.1), T('sine', 260, 150, 0.07, 0.35, 0.13), T('sine', 205, 120, 0.08, 0.3, 0.21)],
    # the oil catching: the air snatched in, a roar of flame going up
    'rm_ignite': lambda: [BACK(N(0.12, 'bandpass', 520, 200, 1, 1.0)), T('sine', 200, 66, 0.3, 0.6, 0.12), N(0.48, 'lowpass', 1100, 240, 0.7, 1.0, 0.12), N(0.48, 'bandpass', 520, 1700, 0.8, 0.8, 0.12), N(0.02, 'highpass', 5000, 3400, 1, 0.3, 0.3),
                         N(0.02, 'highpass', 4600, 3000, 1, 0.25, 0.43)],
    # a burning patch: its flutter and a few crackles (now and then)
    'rm_fire': lambda: [N(0.3, 'lowpass', 720, 300, 0.7, 0.55), N(0.25, 'bandpass', 1500, 900, 1, 0.2), N(0.012, 'highpass', 4200, 2600, 1, 0.5, 0.02), N(0.01, 'highpass', 5000, 3200, 1, 0.35, 0.09), N(0.012, 'highpass', 3800, 2400, 1, 0.45, 0.16),
                       N(0.01, 'highpass', 4600, 3000, 1, 0.3, 0.24)],
    # a gravity-collapse sphere: a drone pulling inward for 1.5 s, falling and trembling, a soft thump as it shuts
    'rm_gravity': lambda: [H('triangle', 330, 110, 1.5, 0.22, 0.0, 0.3, 0.05), H('triangle', 343, 114.5, 1.5, 0.22, 0.0, 0.3, 0.05), H('sawtooth', 165, 55, 1.5, 0.1, 0.0, 0.3, 0.05), BACK(N(1.5, 'bandpass', 400, 2400, 1.5, 0.5)),
                          T('sine', 150, 50, 0.2, 0.7, 1.5), N(0.1, 'lowpass', 700, 150, 0.7, 0.8, 1.5)],
    # a smoke bomb: a pop, the smoke hissing out
    'rm_smoke': lambda: [T('sine', 380, 110, 0.07, 0.7), N(0.05, 'lowpass', 2200, 500, 0.8, 0.8), N(1.0, 'bandpass', 2600, 1300, 0.7, 0.35, 0.03), N(0.8, 'highpass', 4500, 3000, 0.7, 0.12, 0.05)],
    # frost fog forming: ice crackling, a cold breath
    'rm_frost': lambda: [N(0.008, 'highpass', 7200 - 300 * (i % 4), 5000, 1.5, 0.55 - 0.04 * i, 0.012 + 0.047 * i + 0.011 * (i * 5 % 3)) for i in range(9)]
        + [T('sine', 5200 - 420 * (i * 2 % 5), 5000 - 420 * (i * 2 % 5), 0.03, 0.07, 0.012 + 0.047 * i + 0.011 * (i * 5 % 3)) for i in range(9)] + [N(0.6, 'highpass', 6000, 8200, 0.7, 0.28), N(0.5, 'bandpass', 3200, 5000, 2, 0.14)],
    # ---- the four races' moves ----
    # an elf's wind step: air rushing up, a tiny chime
    'rm_windstep': lambda: [BACK(N(0.07, 'bandpass', 2000, 900, 1, 0.5)), N(0.26, 'bandpass', 2000, 4600, 1.0, 0.5, 0.07), N(0.2, 'highpass', 4200, 6500, 0.7, 0.14, 0.05), T('sine', 2637, 2630, 0.2, 0.12, 0.1), T('sine', 3520, 3510, 0.15, 0.08, 0.14)],
    # a dwarf's steam dash: a sharp jet, a kick low down
    'rm_steamdash': lambda: [N(0.3, 'highpass', 3600, 6200, 0.8, 0.6), N(0.2, 'bandpass', 2200, 3800, 1, 0.45), T('sine', 200, 66, 0.14, 0.7), N(0.06, 'lowpass', 750, 220, 0.8, 0.7)],
    # an orc's bound: a low growl, the air going by
    'rm_leap': lambda: [T('sawtooth', 110, 72, 0.26, 0.55), T('sawtooth', 141, 92, 0.26, 0.45), N(0.2, 'bandpass', 620, 320, 2, 0.7), BACK(N(0.09, 'bandpass', 900, 420, 1, 0.8)), N(0.24, 'bandpass', 900, 1500, 1, 0.7, 0.09)],
    # a heavy landing: the ground's thud, grit falling
    'rm_land': lambda: [T('sine', 180, 52, 0.2, 0.75), N(0.14, 'lowpass', 900, 150, 0.7, 1.0), N(0.05, 'bandpass', 600, 300, 1.2, 0.6), N(0.2, 'bandpass', 900, 480, 0.8, 0.3, 0.04), N(0.02, 'bandpass', 1800, 1100, 2, 0.4, 0.1),
                       N(0.018, 'bandpass', 2400, 1500, 2, 0.3, 0.17), N(0.015, 'bandpass', 1500, 900, 2, 0.25, 0.25)],
    # a demon's shadow step: a dark blip down and up again, the air sucked in after it
    'rm_rift': lambda: [T('sine', 520, 105, 0.1, 0.5), T('sawtooth', 260, 54, 0.1, 0.25), H('sine', 105, 470, 0.12, 0.25, 0.1, 0.04, 0.02), BACK(N(0.22, 'bandpass', 3000, 600, 1.5, 0.5)), N(0.05, 'lowpass', 800, 220, 0.8, 0.5, 0.22)],
    # ---- the secret arts ----
    # an art is ready: three bright notes going up
    'rm_ult_ready': lambda: ping(NOTE(79), 0.3) + ping(NOTE(86), 0.3, 0.1) + ping(NOTE(91), 0.34, 0.2, 2.0),
    # the elf's: a warning chime for 0.8 s, then a harp run up into the stars
    'rm_ult_elf': lambda: ping(NOTE(88), 0.3, 0.0, 2.0) + ping(NOTE(93), 0.26, 0.02, 2.0) + ping(NOTE(88), 0.22, 0.4, 1.4) + ping(NOTE(93), 0.19, 0.42, 1.4)
        + [l for i, m in enumerate(GLISS) for l in pluck(NOTE(m), 0.2 + 0.01 * i, 0.8 + 0.042 * i, 0.3)] + [T('sine', NOTE(98), NOTE(98) * 0.997, 0.5, 0.14, 1.26), T('sine', NOTE(105), NOTE(105) * 0.997, 0.45, 0.09, 1.28)],
    # one star arrow striking: a small glassy knock
    'rm_meteor': lambda: [N(0.025, 'highpass', 5000, 3000, 1, 0.45), T('sine', 2093, 1900, 0.09, 0.24), T('sine', 3136, 2900, 0.06, 0.1), T('sine', 250, 110, 0.05, 0.3), N(0.03, 'lowpass', 900, 300, 0.8, 0.3)],
    # the dwarf's: the anvil struck twice, steam, the engine's hum coming up
    'rm_ult_dwarf': lambda: [l for g, d in ((0.9, 0.0), (0.7, 0.3)) for l in (N(0.03, 'bandpass', 3200, 1600, 1.5, g, d), T('sine', 1180, 1174, 0.5, g * 0.5, d), T('sine', 2930, 2915, 0.35, g * 0.25, d), T('sine', 4120, 4100, 0.2, g * 0.12, d), T('sine', 190, 90, 0.07, g * 0.7, d))]
        + [N(0.7, 'highpass', 3600, 6000, 0.7, 0.4, 0.33), H('sawtooth', 55, 196, 0.95, 0.3, 0.33, 0.6, 0.25), H('sawtooth', 56, 199, 0.95, 0.2, 0.33, 0.6, 0.25), H('sine', 110, 392, 0.95, 0.3, 0.33, 0.6, 0.25)],
    # a rune turret's bolt: a tight zap and a thud
    'rm_turret': lambda: [T('sawtooth', 900, 170, 0.07, 0.5), T('square', 1800, 420, 0.045, 0.18), N(0.035, 'bandpass', 2600, 1200, 1.5, 0.6), T('sine', 200, 66, 0.1, 0.6), N(0.05, 'lowpass', 800, 220, 0.8, 0.6)],
    # the orc's: a war roar, 0.6 s of it
    'rm_ult_orc': lambda: [H('sawtooth', 105, 165, 0.16, 0.6, 0.0, 0.05, 0.05), H('sawtooth', 165, 88, 0.5, 0.6, 0.11, 0.05, 0.3), H('sawtooth', 125, 196, 0.16, 0.5, 0.0, 0.05, 0.05), H('sawtooth', 196, 105, 0.5, 0.5, 0.11, 0.05, 0.3),
                          H('square', 52.5, 82.5, 0.16, 0.3, 0.0, 0.05, 0.05), H('square', 82.5, 44, 0.5, 0.3, 0.11, 0.05, 0.3), BACK(N(0.14, 'bandpass', 950, 700, 2, 1.2)), N(0.47, 'bandpass', 950, 520, 2, 1.2, 0.14), N(0.5, 'bandpass', 2500, 1300, 2, 0.5, 0.05),
                          N(0.6, 'lowpass', 500, 180, 0.7, 0.7)],
    # the demon's: a furnace lit, fire roaring up over a low rumble and an organ's discord
    'rm_ult_demon': lambda: [BACK(N(0.25, 'bandpass', 900, 260, 1, 1.0)), N(0.95, 'bandpass', 900, 420, 0.7, 1.0, 0.25), N(0.95, 'lowpass', 700, 180, 0.7, 1.1, 0.25), T('sawtooth', 82, 55, 1.2, 0.5), T('sawtooth', 87, 58, 1.2, 0.4), T('sine', 110, 62, 1.2, 0.5),
                            H('square', 146.8, 146.8, 0.95, 0.1, 0.25, 0.08, 0.6), H('square', 155.6, 155.6, 0.95, 0.09, 0.25, 0.08, 0.6), H('square', 207.7, 207.7, 0.95, 0.07, 0.25, 0.08, 0.6), N(0.02, 'highpass', 5000, 3200, 1, 0.3, 0.45),
                            N(0.02, 'highpass', 4400, 2800, 1, 0.25, 0.62), N(0.015, 'highpass', 5200, 3400, 1, 0.2, 0.85)],
    # ---- the circles on the ground, the objectives ----
    # a portal's clear bell, struck once
    'rm_bell': lambda: [T('sine', NOTE(84) * r, NOTE(84) * r * 0.998, d, g) for r, g, d in PORTAL] + [N(0.012, 'highpass', 6000, 4000, 1, 0.3)],
    # ...heard at its far end before anyone comes through: the same bell, swelling in over 0.4 s
    'rm_bell_pre': lambda: [BACK(T('sine', NOTE(84) * r * 0.998, NOTE(84) * r, 0.4, g * 0.5)) for r, g, d in PORTAL],
    # a shot through an amplifier circle: static crackling, the shot's note thrown an octave up
    'rm_amp': lambda: [N(0.01, 'highpass', 6500 - 500 * (i % 3), 3500, 1, 0.8 - 0.1 * i, 0.011 * i + 0.003 * (i % 2)) for i in range(6)] + [T('sine', 1250, 2500, 0.09, 0.32, 0.015), T('triangle', 2500, 5000, 0.07, 0.1, 0.03)],
    # a summoning trap closing on someone: a low hum swelling for a second, and the snap
    'rm_trap': lambda: [H('sawtooth', 98, 110, 1.0, 0.17, 0.0, 0.95, 0.03), H('sine', 196, 220, 1.0, 0.24, 0.0, 0.95, 0.03), H('sine', 202, 227, 1.0, 0.18, 0.0, 0.95, 0.03), BACK(N(1.0, 'bandpass', 1800, 500, 2, 0.3)), N(0.03, 'highpass', 4200, 2000, 0.8, 1.0, 1.0),
                       N(0.06, 'bandpass', 1500, 800, 1.5, 0.7, 1.0), T('square', 900, 250, 0.04, 0.25, 1.0), T('sine', 230, 72, 0.1, 0.7, 1.0)],
    # a shockwave of mana from the sanctum: a deep boom, a shimmer climbing out of it
    'rm_resonance': lambda: [T('sine', 230, 40, 0.9, 0.7), T('triangle', 115, 40, 0.7, 0.35), N(0.5, 'lowpass', 1800, 120, 0.7, 1.0), T('sine', 1046.5, 2093, 0.9, 0.2, 0.05), T('sine', 1568, 3136, 0.9, 0.14, 0.25), T('sine', 2093, 4186, 0.8, 0.12, 0.5),
                            T('sine', 3136, 6272, 0.6, 0.08, 0.8), N(1.3, 'bandpass', 2400, 6000, 3, 0.2, 0.1)],
    # overtime: a war horn's two notes, the second higher and longer
    'rm_overtime': lambda: horn(NOTE(50), 0.3, 0.0, 0.4) + horn(NOTE(53), 0.33, 0.36, 0.9),
    # a round won: a harp running up, a bell on top
    'rm_round_win': lambda: pluck(NOTE(74), 0.34, 0.0, 0.4) + pluck(NOTE(79), 0.34, 0.11, 0.4) + pluck(NOTE(83), 0.34, 0.22, 0.4) + pluck(NOTE(86), 0.38, 0.33, 0.8) + ping(NOTE(91), 0.3, 0.44, 2.5) + ping(NOTE(86), 0.16, 0.44, 2.5),
    # a round lost: four notes falling, the last one low
    'rm_round_lose': lambda: pluck(NOTE(81), 0.34, 0.0, 0.5) + pluck(NOTE(77), 0.32, 0.2, 0.5) + pluck(NOTE(74), 0.32, 0.4, 0.5) + pluck(NOTE(62), 0.4, 0.6, 0.7) + [T('sine', NOTE(50), NOTE(50) * 0.99, 0.7, 0.25, 0.6)],
    # the bell before a round: a soft gong
    'rm_prep': lambda: [T('sine', 196 * r, 195.4 * r, d, g) for r, g, d in ((1.0, 0.26, 1.6), (1.48, 0.16, 1.3), (2.1, 0.11, 1.0), (2.63, 0.07, 0.8), (3.42, 0.04, 0.5))] + [N(0.1, 'lowpass', 500, 180, 0.8, 0.3)],
    # a bomb being set: one click of it
    'rm_plant': lambda: [N(0.02, 'bandpass', 2200, 1400, 2.5, 0.8), T('square', 880, 660, 0.02, 0.18), T('sine', 1320, 1300, 0.05, 0.16, 0.004)],
    # ...its fuse: one tick
    'rm_fuse': lambda: [T('sine', 740, 732, 0.07, 0.34), T('sine', 1480, 1470, 0.05, 0.16), T('sine', 185, 120, 0.05, 0.3), N(0.01, 'highpass', 5000, 3500, 1, 0.3)],
    # ...defused: its works running down, a click
    'rm_defuse': lambda: [T('sawtooth', 700, 120, 0.35, 0.36), T('sine', 1400, 240, 0.35, 0.3), N(0.3, 'bandpass', 2400, 500, 3, 0.36), N(0.03, 'bandpass', 2000, 1200, 2, 0.7, 0.36), T('square', 620, 420, 0.025, 0.16, 0.36)],
    # a ward altar blown apart: a big low boom, its crystal flying
    'rm_ward': lambda: [T('sine', 240, 42, 0.8, 0.75), T('triangle', 120, 40, 0.6, 0.4), N(0.5, 'lowpass', 2200, 130, 0.7, 1.1), N(0.1, 'bandpass', 1300, 450, 1, 0.8)] + shatter(1.0, 0.8, 0.02),
    # a magic shield struck: a bright 'tink' and a short ring
    'rm_shield_hit': lambda: [N(0.008, 'highpass', 6500, 4500, 1, 0.5), T('sine', 2794, 2780, 0.16, 0.35), T('sine', 4186, 4170, 0.1, 0.14), T('sine', 7400, 7350, 0.04, 0.06)],
    # the arcane nucleus destroyed: its crystal bursting, falling in on itself, and the last of it breaking: two seconds
    'rm_nucleus': lambda: [T('sine', 250, 40, 1.0, 0.75), T('triangle', 125, 40, 0.8, 0.4), N(0.7, 'lowpass', 2600, 120, 0.7, 1.1), N(0.12, 'bandpass', 1500, 550, 1, 0.9)] + shatter(1.0, 0.9)
        + [T('sine', 1900, 110, 1.5, 0.3, 0.1), T('sawtooth', 640, 55, 1.5, 0.25, 0.1), N(1.2, 'lowpass', 600, 110, 0.7, 0.9, 0.4)] + shatter(2.2, 0.4, 0.5)
        + [BACK(N(0.55, 'bandpass', 500, 2600, 1.5, 0.7, 1.0)), H('sine', 400, 90, 0.55, 0.3, 1.0, 0.5, 0.03), T('sine', 200, 45, 0.35, 0.8, 1.55), N(0.3, 'lowpass', 1500, 140, 0.7, 0.9, 1.55)] + shatter(0.7, 0.5, 1.56),
    # a rune cut at the altar: the chisel's tap, a warm chime
    'rm_shard': lambda: [N(0.02, 'bandpass', 2600, 1600, 2.5, 0.7), T('square', 1500, 1100, 0.015, 0.12), T('sine', NOTE(74), NOTE(74) * 0.998, 0.5, 0.32, 0.05), T('sine', NOTE(81), NOTE(81) * 0.998, 0.45, 0.18, 0.05),
                        T('sine', NOTE(86), NOTE(86) * 0.998, 0.35, 0.1, 0.07)],
    # someone back at a base circle: a soft shimmer rising
    'rm_spawn': lambda: [T('sine', 440, 880, 0.5, 0.2), T('sine', 660, 1320, 0.5, 0.14, 0.05), T('sine', 880, 1760, 0.45, 0.09, 0.1), N(0.5, 'bandpass', 1500, 4500, 2, 0.14), T('sine', 1760, 1752, 0.3, 0.12, 0.3)],
    # ---- hits and falls ----
    # a hit told: a dry tick
    'rm_hit': lambda: [N(0.014, 'bandpass', 2400, 1600, 2, 1.0), T('square', 1050, 800, 0.014, 0.2), T('sine', 1900, 1500, 0.02, 0.18)],
    # a head shot: a gold diamond shattering
    'rm_head': lambda: [T('sine', 2093, 2080, 0.25, 0.25), T('sine', 3136, 3110, 0.2, 0.2, 0.005)] + shatter(0.35, 0.7),
    # burning: one sizzle
    'rm_burn': lambda: [N(0.09, 'highpass', 5000, 7000, 1, 0.4), N(0.05, 'bandpass', 2600, 3600, 2, 0.25), N(0.008, 'highpass', 6000, 4000, 1, 0.3, 0.03)],
    # an elf fading: silver chimes drifting up
    'rm_die_elf': lambda: [T('sine', NOTE(m), NOTE(m) * 1.012, 0.45, 0.28 - 0.03 * i, 0.09 * i) for i, m in enumerate((88, 91, 95, 98, 100, 103))]
        + [T('sine', NOTE(m) * 2.76, NOTE(m) * 2.78, 0.2, 0.07, 0.09 * i) for i, m in enumerate((88, 91, 95, 98, 100, 103))] + [N(0.8, 'highpass', 4200, 7000, 0.7, 0.12)],
    # a dwarf's armour coming apart: plates clattering down, the last of the steam let go
    'rm_die_dwarf': lambda: [l for f, g, d in PLATES for l in clank(f, g, d)] + [N(0.7, 'highpass', 3800, 6500, 0.7, 0.4, 0.18)],
    # an orc falling: a growl dying away, a heavy thud
    'rm_die_orc': lambda: [T('sawtooth', 132, 62, 0.5, 0.5), T('sawtooth', 160, 76, 0.5, 0.4), N(0.4, 'bandpass', 820, 360, 2, 0.6), T('sine', 170, 50, 0.22, 0.9, 0.45), N(0.15, 'lowpass', 800, 150, 0.7, 1.1, 0.45)],
    # a demon turning to ash: a dry hiss, the ash sucked down
    'rm_die_demon': lambda: [N(0.5, 'highpass', 5200, 3000, 0.8, 0.4), N(0.4, 'bandpass', 3000, 1200, 1.5, 0.3), H('sine', 700, 140, 0.45, 0.35, 0.15, 0.4, 0.03), BACK(N(0.45, 'bandpass', 300, 2400, 2, 0.6, 0.15)), T('sine', 130, 52, 0.1, 0.5, 0.6)],
    # ---- 6-2, the plain of the four banners (added last: the sounds before keep their noise) ----
    # the moon spire summons: a harp's run up and a chime from its crystal
    'rm_summon_elf': lambda: [l for i, m in enumerate(GLISS[:8]) for l in pluck(NOTE(m), 0.22, 0.045 * i, 0.4)] + ping(NOTE(98), 0.3, 0.4, 1.6) + [N(0.6, 'highpass', 4800, 8000, 0.7, 0.1, 0.1)],
    # the rune forge summons: three blows on the anvil, a low horn, the steam let out
    'rm_summon_dwarf': lambda: clank(330, 0.8) + clank(330, 0.7, 0.28) + clank(392, 0.9, 0.56) + horn(98, 0.35, 0.62, 0.7) + [N(0.6, 'highpass', 3200, 5600, 0.7, 0.35, 0.7)],
    # the war totem summons: the war horn and two drum beats
    'rm_summon_orc': lambda: horn(87, 0.55, 0.0, 1.0) + [T('sine', 120, 48, 0.25, 0.9, 1.0), N(0.18, 'lowpass', 900, 120, 0.7, 0.8, 1.0), T('sine', 120, 48, 0.25, 0.9, 1.3), N(0.18, 'lowpass', 900, 120, 0.7, 0.8, 1.3)],
    # the rift gate summons: a roar drawn in, a low growl, the crackle of fire
    'rm_summon_demon': lambda: [BACK(N(0.7, 'bandpass', 220, 1800, 1.4, 0.8)), T('sawtooth', 70, 52, 0.9, 0.4, 0.55), T('sawtooth', 104, 78, 0.9, 0.28, 0.55), N(0.5, 'bandpass', 1500, 600, 1.2, 0.4, 0.7)] + [l for k in range(4) for l in [N(0.03, 'highpass', 4000, 2500, 1, 0.3, 0.75 + k * 0.09)]],
    # a landmark struck: a heavy knock on stone or timber, grit falling
    'rm_hall_hit': lambda: [N(0.12, 'lowpass', 1400, 200, 0.8, 0.9), T('sine', 140, 60, 0.12, 0.7), N(0.25, 'highpass', 2600, 4200, 0.7, 0.12, 0.05)],
    # a landmark falling: a long rumble, its walls coming down blow after blow, the last of it settling
    'rm_hall_fall': lambda: [N(2.6, 'lowpass', 500, 60, 0.7, 1.0), T('sine', 62, 36, 2.4, 0.8)] + [l for i, (f, g, d) in enumerate(PLATES) for l in [N(0.2, 'lowpass', f * 1.6, 180, 0.8, g * 0.9, 0.15 + d * 3.0), T('sine', f * 0.25, f * 0.12, 0.2, g * 0.6, 0.15 + d * 3.0)]]
        + shatter(1.8, 0.25, 0.4) + [N(1.4, 'highpass', 2400, 5000, 0.7, 0.14, 1.4)],
    # your landmark under attack: a warning horn, twice
    'rm_hall_alarm': lambda: horn(196, 0.32, 0.0, 0.32) + horn(196, 0.32, 0.42, 0.32) + horn(147, 0.38, 0.84, 0.55),
    # ---- a boss's chest giving you a new gun (added last: the sounds before keep their noise) ----
    # a fanfare: three quick brass notes up to a held major chord, a run of bells over it, a cymbal swelling and let ring
    'reward_fanfare': lambda: [l for d in (0.0, 0.14, 0.28) for l in brass(NOTE(67), 0.3, d, 0.11)] + brass(NOTE(72), 0.34, 0.42, 0.2) + brass(NOTE(76), 0.34, 0.64, 0.2)
        + [l for m in (72, 76, 79, 84) for l in brass(NOTE(m), 0.22 if m != 84 else 0.16, 0.86, 1.1)]
        + [l for i, m in enumerate((84, 88, 91, 96, 100, 103)) for l in ping(NOTE(m), 0.13, 0.9 + 0.07 * i, 1.4)]
        + [BACK(N(0.5, 'highpass', 5200, 8000, 0.7, 0.16, 0.4)), N(1.6, 'highpass', 6000, 9000, 0.7, 0.2, 0.86), T('sine', 98, 60, 0.5, 0.5, 0.86)],
    # ---- 6-A, the road to the fallen tower (added last: the sounds before keep their noise) ----
    # the party: into another's shoes (a quick whoosh, two notes up); a checkpoint reached; the camp's blessing, its crates
    'rd_switch': lambda: [BACK(N(0.12, 'bandpass', 2400, 900, 1.2, 0.5)), N(0.12, 'bandpass', 1200, 3600, 1.2, 0.4, 0.1)] + ping(NOTE(81), 0.22, 0.12) + ping(NOTE(88), 0.24, 0.2),
    'rd_checkpoint': lambda: [T('sine', NOTE(76) * r, NOTE(76) * r * 0.998, d, g) for r, g, d in PORTAL] + ping(NOTE(83), 0.14, 0.1, 1.5),
    'rd_bless': lambda: [T('sine', NOTE(m), NOTE(m) * 1.004, 0.7, 0.16, 0.06 * i) for i, m in enumerate((72, 76, 79, 84, 88))] + [N(0.8, 'highpass', 3600, 7200, 0.7, 0.12, 0.05), BACK(N(0.3, 'bandpass', 800, 3000, 1.5, 0.3))],
    'rd_supply': lambda: [N(0.06, 'lowpass', 1400, 400, 0.8, 0.8), T('sine', 180, 90, 0.08, 0.5)] + clank(880, 0.35, 0.12) + clank(1170, 0.3, 0.2) + [N(0.04, 'bandpass', 2200, 1500, 2, 0.4, 0.3)],
    # the lava taking someone: a heavy plunge, the hiss of it
    'rd_lava': lambda: [T('sine', 140, 40, 0.5, 0.8), N(0.5, 'lowpass', 900, 90, 0.7, 1.0), N(1.0, 'highpass', 3000, 6500, 0.7, 0.5, 0.05), N(0.6, 'bandpass', 1500, 600, 1, 0.4, 0.1)],
    # a gravity circle throwing you up: a violet whoosh rising
    'rd_lift': lambda: [H('sine', 90, 460, 0.5, 0.4, 0.0, 0.05, 0.2), H('sawtooth', 45, 230, 0.5, 0.15, 0.0, 0.05, 0.2), N(0.6, 'bandpass', 500, 3600, 1.2, 0.5), T('sine', NOTE(84), NOTE(91), 0.4, 0.12, 0.1)],
    # the corrupted core taken: a crystal swelling, a dark chord, bells
    'rd_core': lambda: [BACK(N(0.5, 'bandpass', 600, 3000, 1.5, 0.5)), H('sine', NOTE(50), NOTE(50), 1.2, 0.3, 0.45, 0.05, 0.6), H('sine', NOTE(57), NOTE(57), 1.2, 0.22, 0.45, 0.05, 0.6), H('sine', NOTE(61), NOTE(61), 1.2, 0.18, 0.45, 0.05, 0.6)]
        + [l for i, m in enumerate((86, 89, 93, 98)) for l in ping(NOTE(m), 0.16, 0.5 + 0.08 * i, 1.6)],
    # a seal lifting: its red glass breaking, a low boom under it
    'rd_seal': lambda: [T('sine', 200, 50, 0.6, 0.6), N(0.4, 'lowpass', 1800, 140, 0.7, 0.8)] + shatter(1.4, 0.7, 0.02) + [N(0.8, 'highpass', 3000, 6000, 0.7, 0.14, 0.2)],
    # a lord appears, as his name card's cutscene starts (6-A: Karnok, then Baal; 1.26.5: the owner found the old one, a
    # buzzing horn over a roar of noise, too unpleasant): a great bell tolls once, deep and round, a soft dark chord swells
    # under it and a drum's muffled beat, nothing harsh and no noise
    'rd_boss': lambda: [struck(NOTE(50), GREAT_BELL, 2.4, 0.6), T('sine', 92, 52, 0.35, 0.5)] + [H('sine', NOTE(m), NOTE(m), 2.2 - 0.1 * k, g, 0.05 + 0.08 * k, 0.6, 1.1)
                        for k, (m, g) in enumerate(((38, 0.12), (50, 0.1), (57, 0.06), (65, 0.035)))] + [SPENT(0.3), SPENT(1.2)],   # (the chord: the bell's own notes)
    # a lord down: a great boom, a long rumble, what he was made of breaking
    'rd_boss_down': lambda: [T('sine', 220, 30, 1.4, 0.9), T('triangle', 110, 30, 1.2, 0.5), N(1.8, 'lowpass', 1600, 60, 0.7, 1.2)] + shatter(1.6, 0.6, 0.2) + [N(1.6, 'highpass', 2600, 5200, 0.7, 0.2, 0.4)],
    # a missile turned back into the one who threw it: iron on iron, a bright ring
    'rd_parry_hit': lambda: clank(660, 0.9) + [T('sine', 2637, 2630, 0.6, 0.3), T('sine', 3951, 3940, 0.4, 0.15)] + [N(0.15, 'lowpass', 900, 160, 0.7, 0.8, 0.02)],
    # ---- the demons ----
    'rd_fall': lambda: [N(0.45, 'highpass', 4800, 2600, 0.8, 0.35), H('sine', 520, 110, 0.4, 0.3, 0.1, 0.3, 0.03), T('sine', 150, 55, 0.15, 0.6, 0.35), N(0.15, 'lowpass', 700, 140, 0.7, 0.6, 0.35)],
    'rd_fall_big': lambda: [T('sine', 120, 32, 0.9, 0.9), N(1.0, 'lowpass', 900, 70, 0.7, 1.1), N(1.0, 'highpass', 4200, 2400, 0.8, 0.35, 0.1), T('sawtooth', 70, 40, 0.8, 0.3, 0.05)],
    'rd_wake': lambda: [T('sawtooth', 96, 128, 0.3, 0.4), T('sawtooth', 120, 150, 0.3, 0.3), N(0.3, 'bandpass', 700, 420, 2, 0.5)],
    'rd_swing': lambda: [N(0.22, 'bandpass', 700, 2400, 1.4, 0.7), T('sine', 160, 90, 0.12, 0.25)],
    'rd_swing_big': lambda: [N(0.4, 'bandpass', 400, 1800, 1.2, 0.9), T('sine', 110, 50, 0.25, 0.4), T('sawtooth', 70, 50, 0.3, 0.15)],
    'rd_throw': lambda: [N(0.2, 'bandpass', 1200, 3400, 1.5, 0.6), T('sine', 700, 380, 0.15, 0.12)],
    'rd_aim': lambda: [H('sine', 420, 880, 1.3, 0.12, 0.0, 0.6, 0.05), H('sawtooth', 210, 440, 1.3, 0.05, 0.0, 0.6, 0.05)],
    'rd_lance': lambda: [T('sawtooth', 1800, 300, 0.14, 0.5), N(0.05, 'highpass', 5200, 3000, 0.8, 0.8), N(0.3, 'bandpass', 3000, 900, 1.2, 0.5, 0.02), T('sine', 200, 70, 0.1, 0.5)],
    'rd_lob': lambda: [N(0.2, 'lowpass', 1200, 400, 0.8, 0.6), T('sine', 160, 110, 0.12, 0.4), N(0.4, 'bandpass', 900, 500, 1, 0.3, 0.05)],
    'rd_pot': lambda: [T('sine', 160, 45, 0.35, 0.8), N(0.4, 'lowpass', 2200, 140, 0.7, 1.0)] + [N(0.02, 'highpass', 4500 - 300 * k, 2600, 1, 0.35, 0.08 + 0.07 * k) for k in range(5)],
    'rd_bolt': lambda: [T('sawtooth', 1400, 500, 0.09, 0.35), T('sine', 2800, 1000, 0.06, 0.15), N(0.04, 'bandpass', 3000, 1500, 1.5, 0.4)],
    # the beast: its roar, its charge, its blow, its slam
    'rd_roar': lambda: [H('sawtooth', 80, 120, 0.2, 0.6, 0.0, 0.05, 0.05), H('sawtooth', 120, 64, 0.7, 0.6, 0.15, 0.05, 0.4), H('square', 40, 32, 0.8, 0.3, 0.05, 0.1, 0.4), N(0.8, 'bandpass', 700, 380, 1.5, 1.0, 0.1)],
    'rd_charge': lambda: [N(0.4, 'bandpass', 500, 900, 1, 0.6)] + [l for k in range(4) for l in [T('sine', 120, 45, 0.12, 0.7, 0.2 + 0.22 * k), N(0.1, 'lowpass', 700, 130, 0.7, 0.7, 0.2 + 0.22 * k)]],
    'rd_thud': lambda: [T('sine', 170, 50, 0.16, 0.9), N(0.12, 'lowpass', 1200, 150, 0.7, 1.0), N(0.03, 'bandpass', 2200, 1300, 2, 0.4)],
    'rd_slam': lambda: [T('sine', 150, 35, 0.5, 0.9), N(0.5, 'lowpass', 1500, 80, 0.7, 1.2), N(0.25, 'bandpass', 900, 400, 1, 0.5, 0.02)],
    'rd_slam_big': lambda: [T('sine', 120, 28, 0.8, 1.0), N(0.8, 'lowpass', 1300, 60, 0.7, 1.3), T('sawtooth', 60, 30, 0.6, 0.3), N(0.6, 'bandpass', 700, 300, 1, 0.5, 0.05)],
    'rd_land_big': lambda: [T('sine', 140, 30, 0.7, 1.0), N(0.6, 'lowpass', 1100, 70, 0.7, 1.2), N(0.4, 'bandpass', 1500, 600, 1, 0.4, 0.05)] + [N(0.02, 'bandpass', 2400 - 200 * k, 1300, 2, 0.3, 0.12 + 0.08 * k) for k in range(5)],
    'rd_roar_big': lambda: [H('sawtooth', 62, 98, 0.3, 0.7, 0.0, 0.08, 0.05), H('sawtooth', 98, 48, 1.3, 0.7, 0.25, 0.05, 0.7), H('sawtooth', 74, 58, 1.4, 0.4, 0.1, 0.1, 0.7), H('square', 31, 24, 1.5, 0.35, 0.05, 0.2, 0.7), N(1.4, 'bandpass', 600, 300, 1.4, 1.1, 0.15)],
    # Karnok: the chain javelin, the chains, the whirlwind, the hook, the axe, his stagger
    'rd_jav': lambda: [N(0.3, 'bandpass', 900, 2800, 1.5, 0.7)] + clank(520, 0.35, 0.02) + clank(690, 0.3, 0.09) + clank(610, 0.25, 0.16),
    'rd_chain': lambda: [l for k in range(7) for l in clank(500 + 90 * (k % 3), 0.42 - 0.04 * k, 0.05 * k)],
    'rd_chain_spin': lambda: [N(0.5, 'bandpass', 600, 1600, 1.2, 0.7), N(0.5, 'bandpass', 1600, 600, 1.2, 0.5, 0.25)] + [l for k in range(5) for l in clank(560 + 70 * (k % 2), 0.25, 0.1 * k)],
    'rd_hook': lambda: clank(420, 0.9) + [T('sine', 160, 60, 0.2, 0.8), N(0.15, 'lowpass', 900, 150, 0.7, 0.8)] + [l for k in range(4) for l in clank(480 + 60 * k, 0.25, 0.15 + 0.07 * k)],
    'rd_axe': lambda: [BACK(N(0.35, 'bandpass', 500, 2200, 1.2, 0.9)), T('sine', 140, 35, 0.4, 1.0, 0.35), N(0.35, 'lowpass', 1600, 100, 0.7, 1.2, 0.35)] + clank(380, 0.7, 0.35),
    'rd_stagger': lambda: [T('sawtooth', 150, 70, 0.6, 0.5), T('sawtooth', 112, 52, 0.6, 0.35), N(0.5, 'bandpass', 800, 350, 1.5, 0.6)] + shatter(0.6, 0.4, 0.05),
    # what breaks and what puts the fire out
    'rd_shatter': lambda: shatter(1.0, 0.9) + [T('sine', 300, 80, 0.3, 0.4), N(0.3, 'lowpass', 1500, 200, 0.7, 0.5)],
    'rd_cool': lambda: [N(0.7, 'highpass', 3000, 7000, 0.8, 0.5), N(0.5, 'bandpass', 2000, 900, 1, 0.25), T('sine', NOTE(88), NOTE(86), 0.4, 0.08, 0.05)],
    'rd_immune': lambda: [T('sine', 300, 260, 0.08, 0.5), N(0.03, 'bandpass', 800, 500, 2, 0.4), T('square', 150, 140, 0.04, 0.08)],
    'rd_break': lambda: [N(0.03, 'highpass', 5000, 3000, 1, 0.6), T('sine', 1200, 300, 0.12, 0.3)] + shatter(0.4, 0.3, 0.02),
    # the fire on the stair and the altar
    'rd_wave': lambda: [BACK(N(0.4, 'bandpass', 400, 1200, 1, 0.8)), N(1.8, 'bandpass', 900, 300, 0.8, 0.9, 0.35), N(1.8, 'lowpass', 600, 120, 0.7, 0.9, 0.35), T('sawtooth', 60, 44, 1.8, 0.2, 0.35)],
    'rd_wave_big': lambda: [BACK(N(0.5, 'bandpass', 300, 1500, 1, 1.0)), N(2.2, 'bandpass', 800, 250, 0.8, 1.1, 0.45), N(2.2, 'lowpass', 500, 90, 0.7, 1.1, 0.45), T('sawtooth', 52, 36, 2.0, 0.25, 0.45)],
    'rd_charge_fire': lambda: [H('sawtooth', 70, 160, 0.7, 0.3, 0.0, 0.5, 0.05), BACK(N(0.7, 'bandpass', 1500, 400, 1, 0.8)), T('sine', 140, 320, 0.6, 0.2)],
    'rd_fan': lambda: [N(0.5, 'bandpass', 600, 2200, 0.8, 0.9), T('sine', 180, 70, 0.3, 0.5)] + [N(0.02, 'highpass', 5000 - 400 * k, 3000, 1, 0.3, 0.05 + 0.05 * k) for k in range(6)],
    'rd_crack': lambda: [N(0.04, 'bandpass', 1800 - 120 * k, 900, 2, 0.6 - 0.04 * k, 0.09 * k) for k in range(9)] + [T('sine', 90, 50, 1.2, 0.35), N(1.2, 'lowpass', 500, 100, 0.7, 0.5)],
    'rd_rift': lambda: [T('sine', 180, 40, 0.45, 0.8), N(0.45, 'lowpass', 2000, 100, 0.7, 1.0), N(0.8, 'highpass', 3500, 6500, 0.7, 0.3, 0.05)],
    'rd_meteor': lambda: [BACK(N(0.35, 'highpass', 1500, 5000, 0.7, 0.5)), T('sine', 160, 32, 0.6, 1.0, 0.35), N(0.6, 'lowpass', 2200, 80, 0.7, 1.2, 0.35)] + [N(0.02, 'highpass', 4800 - 300 * k, 2800, 1, 0.3, 0.42 + 0.06 * k) for k in range(5)],
    'rd_collapse': lambda: [N(3.0, 'lowpass', 600, 50, 0.7, 1.1), T('sine', 70, 30, 2.8, 0.9)] + [l for f, g, d in PLATES for l in [N(0.25, 'lowpass', f * 1.4, 150, 0.8, g, 0.2 + d * 3.5), T('sine', f * 0.2, f * 0.1, 0.25, g * 0.6, 0.2 + d * 3.5)]] + shatter(2.0, 0.3, 0.5),
    # Baal in the air: his drain, his sun charging and falling, his crash; the eclipse of doom
    'rd_drain': lambda: [H('sine', 220, 230, 1.6, 0.25, 0.0, 0.3, 0.4), H('sine', 233, 221, 1.6, 0.2, 0.0, 0.3, 0.4), H('sawtooth', 110, 116, 1.6, 0.08, 0.0, 0.3, 0.4), N(1.6, 'bandpass', 900, 1400, 4, 0.2)],
    'rd_sun': lambda: [H('sawtooth', 55, 110, 3.0, 0.3, 0.0, 2.6, 0.3), H('sine', 110, 220, 3.0, 0.3, 0.0, 2.6, 0.3), H('sine', 165, 330, 3.0, 0.2, 0.0, 2.6, 0.3), N(3.0, 'bandpass', 400, 2400, 1, 0.4)],
    'rd_sun_fall': lambda: [T('sine', 200, 25, 1.8, 1.0), N(2.2, 'lowpass', 3000, 50, 0.7, 1.4), T('sawtooth', 80, 25, 1.6, 0.4), N(1.8, 'highpass', 3000, 6000, 0.7, 0.3, 0.1)],
    'rd_crash': lambda: [T('sine', 150, 28, 1.0, 1.0), N(1.0, 'lowpass', 1400, 60, 0.7, 1.3), T('sawtooth', 120, 40, 0.8, 0.4)] + shatter(0.8, 0.4, 0.05),
    'rd_eclipse': lambda: [H('sawtooth', 41, 41, 4.0, 0.35, 0.0, 1.5, 0.8), H('sawtooth', 43.6, 43.6, 4.0, 0.3, 0.0, 1.5, 0.8), H('sine', 82, 77, 4.0, 0.35, 0.0, 1.5, 0.8), H('square', 116.5, 110, 4.0, 0.08, 0.5, 2.0, 0.8),
                           BACK(N(1.5, 'bandpass', 200, 1200, 1, 0.6)), N(3.0, 'lowpass', 400, 60, 0.7, 0.6, 1.0)],
    # ---- 6-A's spoils: the relics at work, the looks, the workshop (1.13.0; after the rest, so theirs keep their noise) ----
    # a legendary relic won or cut into the altar: a violet chord of glass, rising
    'rd_relic': lambda: [l for k, m in enumerate((62, 69, 74, 78, 81, 86)) for l in ping(NOTE(m), 0.32 - 0.03 * k, 0.07 * k, 1.6)] + [H('sine', NOTE(50), NOTE(50), 1.4, 0.18, 0.0, 0.3, 0.6)],
    # the eclipse core's overload: a dark rush in, and a low burning drone under it
    'rd_relic_eclipse': lambda: [BACK(N(0.45, 'bandpass', 300, 1400, 1, 0.9)), H('sawtooth', 49, 55, 1.2, 0.28, 0.4, 0.1, 0.5), H('sine', 98, 110, 1.2, 0.3, 0.4, 0.1, 0.5), N(1.0, 'lowpass', 700, 150, 0.7, 0.5, 0.4)],
    # Karnok's axe free again: its chain reeled in, and a bright ring
    'rd_relic_chain': lambda: [l for k in range(4) for l in clank(600 + 80 * k, 0.32, 0.04 * k)] + ping(NOTE(88), 0.35, 0.18, 1.2),
    # the obsidian ward: a shield of black glass over the party, shimmering
    'rd_relic_ward': lambda: [N(0.6, 'highpass', 4000, 8000, 0.8, 0.35), H('sine', NOTE(76), NOTE(76), 0.7, 0.2, 0.0, 0.05, 0.5), H('sine', NOTE(83), NOTE(83), 0.7, 0.16, 0.05, 0.05, 0.5)] + ping(NOTE(91), 0.3, 0.02, 1.4),
    # where a turned missile lands with the ward on it: a burst of lava
    'rd_relic_boom': lambda: [T('sine', 170, 36, 0.6, 1.0), N(0.6, 'lowpass', 2400, 90, 0.7, 1.2), N(0.9, 'bandpass', 700, 300, 1, 0.5, 0.05), N(0.6, 'highpass', 3000, 5500, 0.7, 0.25, 0.1)],
    # the magma greatsword's blow: a heavy chain dragged across it
    'rd_skin_chain': lambda: [N(0.25, 'bandpass', 1800, 700, 2, 0.5)] + [l for k in range(5) for l in clank(330 + 40 * (k % 2), 0.3 - 0.03 * k, 0.03 * k)],
    # the eclipse elimination: a small black sun, a breath in, and it bursts
    'rd_eclipse_pop': lambda: [BACK(N(0.4, 'bandpass', 500, 2200, 1, 0.5)), T('sine', 260, 60, 0.3, 0.6, 0.4), N(0.5, 'lowpass', 1600, 120, 0.7, 0.6, 0.4), N(0.7, 'highpass', 2500, 6000, 0.7, 0.2, 0.45)],
    # the workshop: a relic or a skin made: the anvil twice, the rune chord
    'rd_craft': lambda: clank(880, 0.6) + clank(880, 0.5, 0.32) + [T('sine', 120, 60, 0.3, 0.5), N(0.3, 'lowpass', 1200, 200, 0.7, 0.4)] + [l for k, m in enumerate((67, 71, 74, 79)) for l in ping(NOTE(m), 0.28, 0.55 + 0.08 * k, 1.4)],
    # a mythic skin's choice box opened: paper torn, a sparkle
    'rd_box': lambda: [N(0.35, 'highpass', 1500, 4000, 1, 0.5)] + [N(0.02, 'highpass', 7000 - 400 * k, 5000, 1, 0.25, 0.3 + 0.05 * k) for k in range(8)] + ping(NOTE(84), 0.3, 0.3, 1.5),
    # ---- stage 6's briefing: a pick (your people, your bomb, the battle, the difficulty) is one clear, bright note, a little
    # like a small bell (1.26.5: no more the oriole's call): G6 struck, ringing out in a third of a second, the same every time ----
    'rm_pick': lambda: [struck(NOTE(91), SMALL_BELL, 0.42, 0.6)],
    # ---- 4-3's boss 응애 (1.39.0; after the rest, so theirs keep their noise) ----
    # its giant robot: a roar of two rough saws gliding down over a grinding screech
    'mite_roar': lambda: [H('sawtooth', 112, 70, 1.3, 0.34, 0.0, 0.08, 0.4), H('sawtooth', 106, 67, 1.3, 0.3, 0.02, 0.08, 0.4), H('square', 56, 40, 1.2, 0.22, 0.0, 0.1, 0.4),
                          N(1.1, 'bandpass', 1900, 700, 3, 0.45), N(0.5, 'bandpass', 3200, 1500, 4, 0.25, 0.15)],
    # a foot coming down: a deep thud, a clank of iron
    'mite_step': lambda: [T('sine', 72, 34, 0.35, 0.9), N(0.25, 'lowpass', 900, 120, 0.8, 0.6)] + clank(150, 0.3, 0.02),
    # the spikes charging (and its saucer's stars): a rising whine
    'mite_charge': lambda: [H('sawtooth', 200, 900, 0.9, 0.22, 0.0, 0.1, 0.05), H('sine', 400, 1800, 0.9, 0.2, 0.0, 0.1, 0.05), N(0.9, 'bandpass', 800, 3000, 4, 0.2)],
    # a spike leaving its back: a whoosh off a clank
    'mite_spike': lambda: [N(0.5, 'bandpass', 600, 2400, 1.5, 0.7), T('sine', 300, 900, 0.25, 0.25)] + clank(430, 0.4),
    # its young out of its belly: quick squeaks and clicks
    'mite_chitter': lambda: [T('square', 1400 + 180 * (k % 4), 1900 + 140 * (k % 3), 0.04, 0.22, 0.055 * k) for k in range(9)] + [N(0.015, 'highpass', 5000, 3500, 1, 0.3, 0.06 * k + 0.02) for k in range(8)],
    # one of them biting: two sharp iron clacks
    'mite_bite': lambda: clank(900, 0.4) + [N(0.06, 'highpass', 3000, 2000, 1, 0.45)] + clank(700, 0.3, 0.07),
    # rearing up to stomp (1.42.0, where its curling up was: the same noise): clanks stepping up, a groan rising, its servos whining
    'mite_rear': lambda: [l for k in range(6) for l in clank(190 + 34 * k, 0.38, 0.09 * k)] + [H('sawtooth', 56, 94, 0.75, 0.22, 0.0, 0.05, 0.3), H('sine', 240, 520, 0.6, 0.08, 0.05, 0.1, 0.2)],
    # a stomp coming: three warning beeps, high and low
    'mite_warn': lambda: [H('square', 880, 880, 0.11, 0.3, 0.22 * k, 0.005, 0.02) for k in range(3)] + [H('square', 660, 660, 0.1, 0.25, 0.22 * k + 0.11, 0.005, 0.02) for k in range(3)],
    # a stomp's shock running past you along the floor (1.42.0, where its roll was: the same noise): a deep rumble swelling and dying
    'mite_quake': lambda: [BACK(N(0.5, 'lowpass', 380, 90, 0.7, 0.8)), N(1.4, 'lowpass', 240, 70, 0.7, 1.0, 0.45), T('sine', 48, 30, 1.4, 0.7, 0.45), T('sine', 36, 29, 1.0, 0.35, 0.3)] + clank(120, 0.3, 0.45),
    # its front feet coming down on the gravity device: a huge crash of iron
    'mite_crash': lambda: [T('sine', 92, 28, 1.1, 1.0), N(1.3, 'lowpass', 4200, 180, 0.7, 1.1), N(1.0, 'bandpass', 2500, 800, 1, 0.5, 0.05)] + [l for k in range(5) for l in clank(260 + 110 * k, 0.32, 0.03 * k)],
    # faltering at 30% (1.42.0, where its daze was: the same noise): its buzz sinking, sparks crackling, a groan running down
    'mite_falter': lambda: [H('square', 72, 44, 0.9, 0.2, 0.0, 0.02, 0.3), N(0.9, 'bandpass', 2600, 900, 4, 0.25)] + [N(0.02, 'highpass', 5200, 4000, 1, 0.4, 0.07 * k) for k in range(10)]
                            + [H('sawtooth', 140, 52, 1.0, 0.26, 0.05, 0.05, 0.4), H('sine', 280, 96, 1.0, 0.12, 0.05, 0.05, 0.4)],
    # the gravity device smashed: a whine climbing to breaking point
    'mite_overload': lambda: [H('sawtooth', 150, 1600, 1.3, 0.32, 0.0, 0.1, 0.02), H('sine', 300, 3200, 1.3, 0.24, 0.0, 0.1, 0.02), N(1.3, 'bandpass', 500, 4000, 2, 0.3)],
    # the gravity device wrecked: a power-down falling away
    'mite_gravity': lambda: [H('sawtooth', 620, 55, 2.2, 0.36, 0.0, 0.02, 0.6), H('sine', 1240, 110, 2.2, 0.24, 0.0, 0.02, 0.6), N(1.6, 'lowpass', 2000, 150, 0.7, 0.4)],
    # the emergency gravity coming on: a power-up and a bright note
    'mite_gravity_on': lambda: [H('sine', 120, 620, 1.6, 0.28, 0.0, 0.3, 0.3), H('sawtooth', 60, 310, 1.6, 0.18, 0.0, 0.3, 0.3)] + ping(NOTE(84), 0.3, 1.4, 1.2),
    # its saucer rising out of the wreck: a whoosh and a little twinkling run
    'mite_saucer': lambda: [N(1.0, 'bandpass', 300, 2500, 1, 0.55), H('sine', 220, 440, 1.2, 0.2, 0.0, 0.2, 0.4)] + [l for k, m in enumerate((72, 76, 79, 84)) for l in ping(NOTE(m), 0.22, 0.4 + 0.08 * k, 1.0)],
    # a burst of its jets
    'mite_jet': lambda: [N(0.55, 'bandpass', 1300, 500, 0.8, 0.55), N(0.55, 'lowpass', 650, 280, 0.7, 0.4)],
    # a star of stars: a chord of bright pews
    'mite_stars': lambda: [T('square', NOTE(m) * 2.0, NOTE(m), 0.18, 0.17, 0.012 * k) for k, m in enumerate((79, 83, 86, 91))] + ping(NOTE(96), 0.2, 0.02),
    # the spiral's stars, a few at a time
    'mite_star': lambda: [T('square', 1600, 700, 0.1, 0.24), T('sine', 2400, 1200, 0.08, 0.15)],
    # a star hitting you
    'mite_star_hit': lambda: ping(NOTE(98), 0.34) + [N(0.05, 'highpass', 6000, 4000, 1, 0.3)],
    # the saucer dashing: a rush in, and a whoosh past
    'mite_dash': lambda: [BACK(N(0.6, 'bandpass', 400, 2000, 1, 0.6)), H('sawtooth', 120, 420, 0.6, 0.28, 0.0, 0.3, 0.05), N(0.45, 'bandpass', 2000, 600, 1, 0.5, 0.6)],
    # the saucer bumping into you
    'mite_bump': lambda: [T('sine', 300, 115, 0.38, 0.8), T('triangle', 500, 720, 0.2, 0.2, 0.05)] + clank(250, 0.45),
    # the saucer sputtering, its health gone
    'mite_sputter': lambda: [N(0.05, 'bandpass', 1500 + 300 * (k % 3), 800, 2, 0.5, 0.08 * k) for k in range(12)] + [T('sine', 125, 78, 0.08, 0.4, 0.17 * k) for k in range(5)],
    # its glass dome flying off in pieces
    'mite_glass': lambda: shatter(1.0, 0.8) + ping(NOTE(100), 0.3, 0.0),
    # the mite begging: three little falling whimpers
    'mite_beg': lambda: [H('triangle', 1000 - 70 * k, 690 - 50 * k, 0.32, 0.28, 0.42 * k, 0.02, 0.12) for k in range(3)] + [H('sine', 2000 - 140 * k, 1380 - 100 * k, 0.3, 0.06, 0.42 * k + 0.01, 0.02, 0.12) for k in range(3)],
    # let go: happy chirps climbing
    'mite_thanks': lambda: [H('triangle', 800 + 150 * k, 1300 + 150 * k, 0.12, 0.3, 0.14 * k, 0.01, 0.04) for k in range(4)],
    # off to its hatch: a squeal of joy
    'mite_yay': lambda: [H('triangle', 900, 1800, 0.36, 0.34, 0.0, 0.02, 0.1), H('sine', 1800, 2600, 0.26, 0.14, 0.05, 0.02, 0.1)],
    # finished: it sobs
    'mite_cry': lambda: [H('triangle', 700 - 40 * k, 440 - 30 * k, 0.28, 0.3, 0.35 * k, 0.02, 0.1) for k in range(3)] + [N(0.9, 'bandpass', 1500, 1000, 3, 0.1)],
    # and is gone in a puff of sparkles
    'mite_poof': lambda: [N(0.4, 'lowpass', 2500, 300, 0.7, 0.6)] + [l for k, m in enumerate((88, 91, 95, 100)) for l in ping(NOTE(m), 0.18, 0.05 + 0.05 * k, 0.8)],
    # kicking off a wall without gravity
    'zg_kick': lambda: [T('sine', 112, 58, 0.18, 0.6), N(0.1, 'lowpass', 800, 200, 0.7, 0.4)],
    # 응애's robot bringing a front foot down on the floor (1.42.0, after the rest): a deep boom, iron on steel, bits rattling down
    'mite_stomp': lambda: [T('sine', 66, 24, 1.0, 1.0), T('sine', 120, 50, 0.4, 0.5), N(0.8, 'lowpass', 3000, 110, 0.7, 1.05), N(0.25, 'bandpass', 1700, 500, 1.2, 0.5, 0.01)]
                           + clank(160, 0.5) + clank(230, 0.32, 0.015) + [N(0.03, 'highpass', 2800 + 300 * (k % 3), 1800, 1, 0.22 - 0.03 * k, 0.14 + 0.08 * k) for k in range(5)],
    # stage 5's bouncy-ball slingshot (1.42.0): the next ball popping up out of its frame into the pouch, a rubbery bwip
    'toy_ball_pop': lambda: [T('sine', 300, 820, 0.05, 0.6), N(0.02, 'bandpass', 1800, 1100, 2, 0.35), T('sine', 640, 420, 0.04, 0.2, 0.03)],
    # ...its yellow rubber tubes drawn back, a short creak
    'toy_draw': lambda: [T('sawtooth', 150, 330, 0.3, 0.14), T('sine', 300, 660, 0.3, 0.08), N(0.28, 'bandpass', 600, 1400, 4, 0.16)],
    # ...and its ball bouncing off what it meets before it is armed
    'toy_boing': lambda: [T('sine', 620, 240, 0.16, 0.7), T('triangle', 1240, 480, 0.08, 0.2), N(0.03, 'lowpass', 900, 300, 0.7, 0.4)],
    # stage 5's wind-up robot (1.44.0, the owner's film): its toy blaster, a bright falling pew
    'toy_blaster': lambda: [T('square', 1900, 380, 0.13, 0.4), T('sine', 2600, 700, 0.1, 0.3), N(0.02, 'highpass', 5000, 3000, 0.8, 0.25)],
    # ...and a missile out of the pod on its back: the hatch's clack, then the rising whoosh of it going up
    'toy_pods': lambda: [N(0.03, 'bandpass', 1600, 900, 2, 0.6), T('square', 600, 380, 0.03, 0.15), N(0.55, 'bandpass', 700, 3400, 1.0, 0.55, 0.04), T('sine', 600, 1600, 0.5, 0.15, 0.06)],
    # ---- stage 5's bottle-rocket launcher (1.45.0, BottleArt) ----
    # the hammer falling on the striker and the flint wheel turned under it: the knock, the rasp of the flint, its sparks
    # spitting (the fuse's fizz and the motor's rush are toy_shot_rocket's, played with it)
    'toy_flint': lambda: [N(0.03, 'bandpass', 2600, 1500, 1.6, 0.9), T('sine', 320, 150, 0.05, 0.45), T('square', 1250, 1150, 0.02, 0.12, 0.002),
                          N(0.13, 'bandpass', 2900, 1700, 1.1, 0.55, 0.012), N(0.09, 'bandpass', 4200, 2600, 0.9, 0.3, 0.03)]
                         + [N(0.008 + 0.006 * (i % 3), 'highpass', 5200 + 700 * (i % 4), 3600, 1, 0.5 - 0.035 * i, 0.03 + 0.021 * i + 0.006 * (i % 2)) for i in range(11)],
    # the next rocket pushed into the bottle: its paper sliding up the glass, its tail knocking home in the neck
    'toy_rocket_in': lambda: [N(0.24, 'bandpass', 1300, 2600, 1.4, 0.35), N(0.2, 'highpass', 3800, 5200, 0.8, 0.12, 0.03)] + ping(2350, 0.22, 0.23, 0.6)
                             + [N(0.02, 'bandpass', 900, 600, 1.5, 0.5, 0.23), T('sine', 260, 190, 0.05, 0.25, 0.23)],
    # the hammer drawn back until it catches: a spring's short whine and two clicks, the sear's and the hammer's
    'toy_hammer': lambda: [T('sine', 700, 1050, 0.07, 0.08), N(0.05, 'bandpass', 2200, 3000, 1.2, 0.2)] + clank(1700, 0.45, 0.06)
                          + [N(0.012, 'highpass', 5600, 3800, 1, 0.45, 0.075), N(0.015, 'bandpass', 3100, 2400, 2, 0.35, 0.11)],
    # the rocket bursting into a peony of stars: a deep thump and the crack of the burst, the stars hissing as they burn, and
    # their crackle spreading and thinning out
    'toy_peony': lambda: [N(0.05, 'highpass', 3000, 1800, 0.7, 1.1), N(0.4, 'lowpass', 2600, 110, 0.7, 1.7), T('sine', 115, 42, 0.55, 1.1), T('sine', 62, 38, 0.7, 0.5),
                          N(0.8, 'lowpass', 900, 160, 0.6, 0.4, 0.09), N(1.7, 'highpass', 7200, 4200, 0.5, 0.22, 0.12), N(1.2, 'bandpass', 3400, 2100, 0.6, 0.16, 0.2)]
                         + [N(0.006 + 0.007 * random.random(), 'highpass', 3600 + 3800 * random.random(), 2600, 1, (0.55 + 0.4 * random.random()) * (1.0 - i / 80.0) ** 1.6,
                              0.22 + 1.75 * (i / 80.0) ** 1.4 + 0.02 * random.random()) for i in range(80)],
    # ---- stage 5's toy flamethrower (1.47.0, TorchArt): its lighter, its straps and its can ----
    # the lighter's lid flicked open: the hinge's click and the case's bright ring
    'toy_zippo_open': lambda: [N(0.012, 'highpass', 5200, 3800, 1, 0.5), T('square', 1700, 1600, 0.012, 0.1)] + ping(2950, 0.32, 0.008, 0.7) + ping(4100, 0.12, 0.008, 0.5),
    # ...pushed shut: a duller clack, its ring stopped short
    'toy_zippo_close': lambda: [N(0.03, 'bandpass', 2400, 1500, 1.8, 0.6), T('square', 980, 900, 0.025, 0.14), T('sine', 2200, 2190, 0.06, 0.12, 0.004)],
    # ...its wheel struck on the flint: the rasp, and the sparks spitting
    'toy_zippo_strike': lambda: [N(0.07, 'bandpass', 3000, 1900, 1.2, 0.6), N(0.05, 'highpass', 5000, 3500, 1, 0.3, 0.01)]
                                + [N(0.006 + 0.004 * (i % 3), 'highpass', 5400 + 600 * (i % 4), 3800, 1, 0.42 - 0.04 * i, 0.03 + 0.017 * i) for i in range(8)],
    # ...and its wick taking the flame: a soft whump, a breath of fire
    'toy_torch_light': lambda: [N(0.3, 'lowpass', 900, 200, 0.7, 0.55), T('sine', 140, 80, 0.16, 0.3), N(0.25, 'bandpass', 1200, 600, 0.8, 0.2, 0.03)],
    # a strap's latch flipped open, or a strap pressed shut on it: a small iron click
    'toy_latch': lambda: [N(0.015, 'bandpass', 3200, 2200, 2, 0.6), T('square', 1350, 1200, 0.015, 0.12)] + clank(1900, 0.18, 0.012),
    # the can pushed back off the valve and lifted out: the gas's short hiss, the tin scraping the cradle, a hollow knock
    'toy_can_out': lambda: [N(0.22, 'highpass', 4800, 6200, 0.7, 0.35), N(0.16, 'bandpass', 1500, 900, 1.2, 0.3, 0.12), T('sine', 520, 430, 0.12, 0.3, 0.24), T('sine', 1180, 1100, 0.08, 0.12, 0.24)],
    # the next can set in: the tin's hollow knock in the cup, the spring, the valve's click as it goes home and its breath of gas
    'toy_can_in': lambda: [T('sine', 480, 400, 0.14, 0.38), T('sine', 1100, 1050, 0.09, 0.14), N(0.04, 'bandpass', 1200, 700, 1.5, 0.35), T('sine', 900, 1500, 0.06, 0.06, 0.05)]
                          + [N(0.012, 'bandpass', 3400, 2500, 2, 0.5, 0.14), T('square', 1500, 1350, 0.014, 0.1, 0.14), N(0.08, 'highpass', 5000, 6000, 0.7, 0.18, 0.15)],
    # ---- stage 5's foam-dart blaster (1.52.0, NerfArt): its magazine, its charging handle, its darts falling. Every noise its own ----
    # the release pressed and the magazine dropped out: the lever's click, the box sliding out of the well, its hollow clack
    # (the film's: 130 ms, ringing at 420 Hz and its overtones), and far below a moment after, the box landing and bouncing once
    'toy_dmag_out': lambda: [NO(4843, 0.012, 'bandpass', 2800, 1900, 2, 0.55), T('square', 1250, 1050, 0.012, 0.1), NO(4844, 0.07, 'bandpass', 1300, 800, 1.0, 0.22, 0.01),
                             struck(420, [(1.0, 0.6, 0.06), (2.02, 1.0, 0.05), (2.92, 0.6, 0.04), (3.92, 0.45, 0.03)], 0.18, 0.32, 0.03),
                             struck(520, [(1.0, 1.0, 0.03), (2.1, 0.6, 0.02), (3.1, 0.3, 0.015)], 0.08, 0.12, 0.42), NO(4845, 0.015, 'bandpass', 1500, 1000, 1.5, 0.12, 0.42),
                             struck(560, [(1.0, 1.0, 0.02), (2.1, 0.5, 0.015)], 0.05, 0.05, 0.53), NO(4846, 0.01, 'bandpass', 1600, 1100, 1.5, 0.05, 0.53)],
    # the next magazine pushed up into the well: its top's knock at the mouth, the box sliding up, and 0.18 s on (as it goes
    # home) the catch's click (the film's: a low knock, and a fifth of a second later the click)
    'toy_dmag_in': lambda: [T('sine', 330, 280, 0.015, 0.35), NO(4847, 0.008, 'lowpass', 900, 500, 0.8, 0.4), NO(4848, 0.15, 'bandpass', 1100, 1500, 1.0, 0.1, 0.02),
                            NO(4849, 0.012, 'bandpass', 2400, 1600, 2, 0.6, 0.18), T('square', 880, 760, 0.014, 0.14, 0.18), struck(640, [(1.0, 1.0, 0.012), (2.3, 0.5, 0.008)], 0.035, 0.18, 0.18)],
    # the charging handle drawn back: it starts with a catch, the spring creaks tighter, and at its stop (0.2 s on) a 'chk'
    'toy_prime_back': lambda: [NO(4850, 0.01, 'bandpass', 2200, 1600, 2, 0.35), T('square', 760, 700, 0.01, 0.08), NO(4851, 0.18, 'bandpass', 900, 2200, 1.4, 0.08, 0.01),
                               T('triangle', 150, 230, 0.18, 0.05, 0.01), NO(4852, 0.02, 'bandpass', 2600, 1500, 1.0, 0.6, 0.2), T('square', 620, 520, 0.018, 0.16, 0.2),
                               struck(1250, [(1.0, 1.0, 0.012), (2.4, 0.5, 0.008)], 0.04, 0.12, 0.2)],
    # ...let go: it snaps home on its spring, a bright 'clack' (the film's: 30 ms, loudest about 4.5 kHz) and the spring's ring
    'toy_prime_home': lambda: [NO(4853, 0.03, 'highpass', 3600, 2400, 0.8, 0.55), NO(4854, 0.03, 'bandpass', 1500, 900, 1.2, 0.4), T('square', 1450, 1150, 0.02, 0.15),
                               T('sine', 520, 430, 0.04, 0.3), struck(4500, [(1.0, 1.0, 0.03), (1.52, 0.4, 0.02)], 0.06, 0.09), T('triangle', 2350, 2300, 0.09, 0.05, 0.005)],
    # a dart coming down on the floor: a light foam 'tk', and a smaller one as it bounces
    'toy_dart_drop': lambda: [T('sine', 900, 700, 0.02, 0.18), NO(4855, 0.012, 'bandpass', 1600, 1100, 1.5, 0.25), T('sine', 950, 760, 0.015, 0.08, 0.09),
                              NO(4856, 0.008, 'bandpass', 1700, 1200, 1.5, 0.1, 0.09)],
    # the laser pointer rifle's reload (1.53.0, LaserArt; 응애's gun since 1.54.0, its sounds named for it), as the owner's
    # film sounds: the release pressed (a click about 2.9 kHz) and the empty magazine sliding out, its far fall
    'laser_mag_out': lambda: [NO(4873, 0.012, 'bandpass', 2900, 2200, 2, 0.55), T('square', 1500, 1200, 0.012, 0.1), NO(4874, 0.08, 'bandpass', 1200, 700, 1.0, 0.2, 0.01),
                             struck(380, [(1.0, 0.6, 0.05), (2.1, 0.8, 0.04), (3.2, 0.4, 0.03)], 0.14, 0.14, 0.04),
                             struck(470, [(1.0, 1.0, 0.03), (2.2, 0.5, 0.02)], 0.07, 0.08, 0.62), NO(4875, 0.015, 'bandpass', 1400, 900, 1.5, 0.1, 0.62)],
    # ...the next one pushed up into the well and home: its slide, its knock and the catch's click (the film's, about 1.6 kHz)
    'laser_mag_in': lambda: [NO(4876, 0.03, 'bandpass', 900, 1300, 1.0, 0.1), T('sine', 300, 250, 0.016, 0.35, 0.02), NO(4877, 0.01, 'lowpass', 900, 500, 0.8, 0.4, 0.02),
                            NO(4878, 0.012, 'bandpass', 2400, 1600, 2, 0.6, 0.03), T('square', 1600, 1300, 0.014, 0.14, 0.03), struck(900, [(1.0, 1.0, 0.015), (2.3, 0.5, 0.01)], 0.05, 0.2, 0.03)],
    # ...the bolt catch snapping home (the film's brightest click, about 5.5 kHz, and the bolt's knock), and the lights
    # filling again: a whine rising
    'laser_bolt': lambda: [NO(4879, 0.02, 'highpass', 4500, 3000, 0.8, 0.55), NO(4880, 0.025, 'bandpass', 1400, 900, 1.2, 0.35), T('square', 1800, 1400, 0.02, 0.14),
                          struck(5500, [(1.0, 1.0, 0.02), (1.5, 0.4, 0.015)], 0.05, 0.1), T('sine', 420, 380, 0.04, 0.28),
                          H('sine', 600, 2400, 0.55, 0.06, 0.06, 0.1, 0.06), H('sine', 1200, 4800, 0.55, 0.018, 0.06, 0.15, 0.06)],
    # its lights filling again once a burst is over: a soft whine rising, and a small note as they are full
    'laser_charge': lambda: [H('sine', 600, 2400, 0.6, 0.07, 0.0, 0.1, 0.06), H('sine', 1200, 4800, 0.6, 0.02, 0.0, 0.15, 0.06), NO(4881, 0.6, 'bandpass', 3000, 6000, 2, 0.02),
                            T('sine', 2600, 2600, 0.06, 0.06, 0.6), T('sine', 3900, 3900, 0.045, 0.02, 0.6)],
    # 응애's laser pointer rifle firing its bursts (1.54.0: eleven a second, as the owner's film): each shot the film's as
    # 1.53.0 had it (the deep thump about 75 Hz, the zap sliding down through 1.2 kHz, the broad crack from 800 Hz to 6 kHz,
    # the sizzle after it) made short, so one does not drown the next; four takes, each a little higher or lower
    **{'shot_laser' + ('' if i == 0 else '__%d' % i): (lambda k=k, i=i: [
        T('sine', 80 * k, 40 * k, 0.16, 0.75), T('sine', 160 * k, 80 * k, 0.06, 0.2), T('sawtooth', 2400 * k, 320 * k, 0.07, 0.15), T('square', 1290 * k, 760 * k, 0.05, 0.09),
        NO(4882 + 4 * i, 0.03, 'bandpass', 3000 * k, 1700 * k, 0.9, 0.6), NO(4883 + 4 * i, 0.02, 'highpass', 6200 * k, 4200 * k, 0.7, 0.3),
        NO(4884 + 4 * i, 0.16, 'bandpass', 5200 * k, 3600 * k, 1.4, 0.12, 0.02), NO(4885 + 4 * i, 0.18, 'highpass', 7000, 9000, 0.8, 0.06, 0.03), T('square', 120 * k, 96 * k, 0.1, 0.04, 0.01)])
       for i, k in enumerate([1.0, 0.97, 1.03, 1.015])},
    # ...where its bolt strikes: the dull thud, the burn's sizzle and its crackle as 1.53.0's, short (a burst's every shot)
    'laser_hit': lambda: [T('sine', 150, 60, 0.07, 0.35), NO(4898, 0.2, 'bandpass', 4200, 2400, 1.0, 0.22, 0.01), NO(4899, 0.03, 'bandpass', 1800, 900, 1.0, 0.35)]
                         + [NO(4900 + i, 0.006, 'bandpass', f, f * 0.8, 1.5, g, d) for i, (f, g, d) in enumerate([(3800, 0.3, 0.04), (2900, 0.25, 0.09), (4600, 0.2, 0.15)])],
    # the tack crossbow's tack going into a wall, the floor or the furniture: the needle's sharp 'tk' and the pin's small ring
    'toy_xtick': lambda: [NO(4909, 0.007, 'highpass', 5200, 3800, 0.8, 0.55), NO(4910, 0.014, 'bandpass', 1900, 1300, 1.4, 0.4), T('sine', 520, 380, 0.03, 0.25),
                          struck(3100, [(1.0, 1.0, 0.035), (2.27, 0.45, 0.02)], 0.1, 0.05, 0.003)],
    # ...one fallen off coming down on the floor: a light plastic 'tk', a smaller one as it bounces
    'toy_xdrop': lambda: [T('sine', 1350, 1150, 0.014, 0.2), NO(4911, 0.008, 'bandpass', 3000, 2200, 1.5, 0.25), T('sine', 1450, 1250, 0.011, 0.08, 0.07),
                          NO(4912, 0.006, 'bandpass', 3200, 2400, 1.5, 0.1, 0.07)],
    # ...its string drawn back by your hand (the steel bow bending, a creak rising, the cord's rub) and caught by the latch (a
    # crisp click, the fin's small ring)
    'toy_xdraw': lambda: [NO(4913, 0.24, 'bandpass', 700, 1500, 3, 0.16), T('sawtooth', 150, 230, 0.24, 0.05), T('sine', 300, 460, 0.24, 0.05), NO(4914, 0.2, 'highpass', 3000, 4200, 0.8, 0.05, 0.02)],
    'toy_xlatch': lambda: [NO(4915, 0.01, 'highpass', 4200, 3200, 0.8, 0.5), T('square', 1500, 1250, 0.012, 0.12), T('sine', 520, 430, 0.02, 0.22),
                           struck(4100, [(1.0, 1.0, 0.02), (1.6, 0.4, 0.012)], 0.05, 0.08)],
    # ...the next tack plucked out of the cork (a soft squeaky 'puk') and laid on the top (plastic knocking on the wood)
    'toy_xpluck': lambda: [NO(4916, 0.03, 'bandpass', 1300, 2300, 2.5, 0.3), T('sine', 650, 1050, 0.03, 0.22), T('sine', 1300, 1900, 0.02, 0.05, 0.005)],
    'toy_xtack': lambda: [T('sine', 900, 760, 0.018, 0.25), NO(4917, 0.01, 'bandpass', 1800, 1300, 1.5, 0.3), T('sine', 1300, 1150, 0.012, 0.06, 0.004)],
    # ...its reload: the empty cork strip unclipped off its rail (the clip's snap, the cork's scrape, its fall far off) and
    # the next one pushed on (its scrape, the clips' snap)
    'toy_xclip_out': lambda: [NO(4918, 0.012, 'bandpass', 3200, 2400, 2, 0.5), T('square', 1150, 950, 0.014, 0.12), NO(4919, 0.07, 'bandpass', 1100, 700, 1.0, 0.16, 0.014),
                              T('sine', 380, 300, 0.04, 0.12, 0.45), NO(4920, 0.03, 'bandpass', 900, 600, 1.2, 0.1, 0.45)],
    'toy_xclip_in': lambda: [NO(4921, 0.04, 'bandpass', 900, 1500, 1.2, 0.14), NO(4922, 0.012, 'bandpass', 3000, 2200, 2, 0.55, 0.04), T('square', 1500, 1250, 0.014, 0.14, 0.04),
                             struck(2600, [(1.0, 1.0, 0.02), (2.1, 0.4, 0.012)], 0.05, 0.06, 0.04)],
    # the rubber-band gatling's reload (1.55.0, GatlingArt's moments): swung up before you (a soft rush, the spare bands on
    # their hook), its barrels running on round to the first (the pawl's wooden clicks, slowing); for each barrel a band's end
    # hooked on the brass peg (a tick, the peg's faint ring), drawn out along the dowel (the rubber's creak, rising), let snap
    # into the groove at its tip (the slap, a short twang), the barrels knocked on a place (the pawl's click, the dowels'
    # hollow knock); your hand on the knob again (wood), the crank wound back (the ratchet's quick clicks over the gears' whirr)
    'toy_gswing': lambda: [NO(4940, 0.22, 'bandpass', 500, 1100, 0.8, 0.14), NO(4941, 0.1, 'bandpass', 1900, 1300, 1.5, 0.05, 0.1)],
    'toy_gspin': lambda: [l for i in range(7) for l in (NO(4942 + i, 0.008, 'bandpass', 2100 - i * 40, 1500 - i * 30, 2.5, 0.5 - i * 0.035, 0.012 + 0.03 * i + 0.0045 * i * i),
                                                          T('sine', 900 - i * 20, 720 - i * 16, 0.012, 0.09, 0.012 + 0.03 * i + 0.0045 * i * i))],
    'toy_ghook': lambda: [T('sine', 1900, 1500, 0.01, 0.1), NO(4950, 0.008, 'bandpass', 3200, 2400, 2, 0.25), struck(3600, [(1.0, 1.0, 0.02), (2.3, 0.35, 0.012)], 0.05, 0.035, 0.002)],
    'toy_gdraw': lambda: [NO(4952, 0.19, 'bandpass', 800, 1900, 3, 0.15), T('sawtooth', 190, 390, 0.19, 0.05), T('sine', 380, 780, 0.19, 0.045)],
    'toy_gsnap': lambda: [NO(4954, 0.011, 'highpass', 4800, 3200, 0.8, 0.5), NO(4955, 0.026, 'bandpass', 1700, 900, 1.2, 0.42), T('triangle', 300, 170, 0.07, 0.32), T('sine', 600, 340, 0.035, 0.08)],
    'toy_gknock': lambda: [NO(4957, 0.01, 'bandpass', 1900, 1300, 2.5, 0.5), T('sine', 760, 600, 0.02, 0.18), T('sine', 240, 190, 0.045, 0.16), NO(4958, 0.006, 'bandpass', 2600, 1900, 2, 0.2, 0.035)],
    'toy_gtake': lambda: [T('sine', 520, 420, 0.022, 0.2), NO(4959, 0.01, 'lowpass', 1200, 600, 0.8, 0.3)],
    'toy_gwind': lambda: [l for i in range(6) for l in (NO(4960 + i, 0.006, 'bandpass', 2700, 2000, 3, 0.4, 0.004 + 0.036 * i), T('square', 1500, 1300, 0.008, 0.06, 0.004 + 0.036 * i))]
                         + [NO(4970, 0.22, 'bandpass', 2400, 3300, 4, 0.05)],
    # the pump water gun's pump worked (1.56.0, WaterArt.S_BACK, S_HOME): drawn back, its plastic sliding on the tube, the
    # seal's squeak, air drawn in, a tick at the end of its way; pushed home, the air pushed through with the water's slosh,
    # a clack as it stops
    'toy_wpump_back': lambda: [NO(5000, 0.12, 'bandpass', 1800, 3200, 1.0, 0.35), T('sine', 700, 1300, 0.10, 0.10), NO(5001, 0.10, 'highpass', 2500, 4500, 0.8, 0.2, 0.02),
                               NO(5002, 0.008, 'bandpass', 2200, 1800, 2.0, 0.35, 0.11), T('square', 1100, 900, 0.008, 0.05, 0.11)],
    'toy_wpump_home': lambda: [NO(5003, 0.10, 'bandpass', 2600, 1400, 1.0, 0.35), T('sine', 1100, 650, 0.08, 0.08), NO(5004, 0.09, 'lowpass', 1400, 500, 0.9, 0.3, 0.01),
                               NO(5005, 0.01, 'bandpass', 1900, 1300, 2.5, 0.5, 0.09), T('square', 700, 500, 0.012, 0.1, 0.09)],
    # ...its tank's cap unscrewed (WaterArt.R_UNSCREW): the thread's ticks, then the cap lifting off with a little pop of air
    'toy_wcap_off': lambda: [l for i in range(7) for l in (NO(5010 + i, 0.006, 'bandpass', 3000 - 60 * i, 2400, 3, 0.26, 0.02 + 0.043 * i), T('square', 2200 - 40 * i, 2000, 0.005, 0.04, 0.02 + 0.043 * i))]
                            + [T('sine', 300, 900, 0.04, 0.3, 0.32), NO(5017, 0.04, 'bandpass', 1500, 900, 2.0, 0.3, 0.32)],
    # ...the bottle poured into it (WaterArt.R_POUR): the stream into the water, rising in pitch as the tank fills, the bottle's
    # glugs as air goes up into it, a faint hiss
    'toy_wpour': lambda: [NO(5020 + i, 0.14, 'bandpass', 700 + 80 * i, 560 + 64 * i, 1.0, 0.3, 0.06 * i) for i in range(8)]
                         + [T('sine', 180 + 20 * i, 260 + 25 * i, 0.07, 0.3, 0.06 * i + 0.03) for i in range(0, 8, 2)] + [NO(5030, 0.45, 'highpass', 3000, 4500, 0.7, 0.1)],
    # ...the cap screwed on again (WaterArt.R_SCREW): the thread's ticks, quicker, and a firm click as it is tight
    'toy_wcap_on': lambda: [l for i in range(6) for l in (NO(5040 + i, 0.006, 'bandpass', 2600 + 80 * i, 2200, 3, 0.24, 0.015 + 0.04 * i), T('square', 1900 + 50 * i, 1800, 0.005, 0.04, 0.015 + 0.04 * i))]
                           + [NO(5048, 0.012, 'bandpass', 1600, 1100, 2.2, 0.5, 0.26), T('square', 600, 420, 0.015, 0.12, 0.26)],
    # the 30 cm plastic ruler (1.59.0, RulerArt; the jab in the toy room): swung (ruler_swing), four takes, each with its own
    # noise, its fastest a little sooner or later, a little higher or lower, its own wobble
    'toy_rswing': lambda: ruler_swing(5100),
    'toy_rswing__1': lambda: ruler_swing(5103, 0.112, 1.04, 13.2, 0.7),
    'toy_rswing__2': lambda: ruler_swing(5106, 0.124, 0.96, 14.8, 1.9),
    'toy_rswing__3': lambda: ruler_swing(5109, 0.116, 1.02, 14.0, 2.6),
    # ...landing on a toy of plastic (a soldier, an action figure, a brick figure, the battery battle's fortresses of blocks):
    # its click and ring over the toy's short dull knock
    'toy_rslap': lambda: ruler_strike(5120) + [struck(1.0, [(620, 1.0, 0.012), (1340, 0.5, 0.007), (2600, 0.25, 0.004)], 0.08, 0.35), T('sine', 180, 120, 0.05, 0.08)],
    # ...on a wind-up robot's tin (the small ones' copper, the battery battle's giant ones): the thin shell's bright ring (its
    # close, uneven partials) and its knock, the ruler's own ring under them
    'toy_rslap_tin': lambda: ruler_strike(5124, 0.8, 0.7) + [struck(1.0, [(1180, 1.0, 0.07), (1665, 0.75, 0.055), (2330, 0.6, 0.045), (3105, 0.45, 0.035), (3980, 0.3, 0.025), (5200, 0.2, 0.016)], 0.3, 0.15),
                                                        T('sine', 420, 380, 0.04, 0.2)],
    # stage 5's things to throw (1.61.0, the owner's: ThrowArt, Throws), as the owner's films sound. Thrown, each: the arm
    # past your ear (two takes)
    'toy_throw': lambda: whoosh(5340),
    'toy_throw__1': lambda: whoosh(5342, 0.055, 1.06),
    # the snap (콩알탄) going off as it meets anything: a crack broad from 120 Hz to 12 kHz, loudest at 2-5 kHz, down 7 dB in
    # 40 ms and 20 in 120 (as the film's), its pop of air under it, its sparks crackling, its paper's hiss, the room after it
    'toy_snap': lambda: [NO(5200, 0.008, 'highpass', 6000, 3000, 0.7, 1.4), NO(5201, 0.11, 'bandpass', 3200, 1800, 0.7, 1.5), NO(5208, 0.09, 'highpass', 5500, 4200, 0.7, 0.9),
                         NO(5202, 0.06, 'bandpass', 1100, 600, 0.8, 0.7), NO(5203, 0.09, 'lowpass', 900, 200, 0.7, 0.3), T('sine', 160, 60, 0.08, 0.22), NO(5204, 0.3, 'highpass', 3500, 2500, 0.8, 0.16, 0.01),
                         NO(5205, 0.05, 'bandpass', 2200, 1000, 1.0, 0.22, 0.045), NO(5206, 0.08, 'bandpass', 1800, 900, 1.0, 0.1, 0.1)] + crackle(5207, 0.22, 45.0, 0.3, 0.012),
    # the can bomb: shaken (its six slaps as ThrowArt shakes it, SODA_SHAKE, louder as the shaking swells and goes; the
    # pressure's fizz after)
    'toy_can_shake': lambda: [l for k in range(6) for l in slosh(5220 + 3 * k, min(1.0, 2.5 * math.sin(math.pi * (0.25 + 0.5 * k) / SODA_SHAKE[2] / SODA_SHAKE[1])),
                                                                 SODA_SHAKE[0] + (0.25 + 0.5 * k) / SODA_SHAKE[2], 1.0 if k % 2 == 0 else 0.86)] + fizz(5240, 0.3, 0.06, 0.45),
    # ...let go: its plastic clip snapping off, its key ring jingling, the wick catching (fsst)
    'toy_can_lever': lambda: [NO(5250, 0.004, 'highpass', 5000, 3000, 0.8, 0.6), NO(5251, 0.02, 'bandpass', 1900, 1200, 1.6, 0.45), T('triangle', 820, 520, 0.03, 0.2),
                              struck(1.0, [(3150, 1.0, 0.06), (4720, 0.7, 0.045), (6130, 0.5, 0.03), (2380, 0.3, 0.05)], 0.2, 0.12, 0.012),
                              struck(1.0, [(3410, 1.0, 0.05), (5020, 0.6, 0.035)], 0.15, 0.07, 0.07),
                              swept(5252, 0.22, 'highpass', 0.7, lambda t: 2500 + 6000 * t, lambda t: 0.3 * min(1.0, t / 0.05) * math.exp(-t / 0.12), 0.03)],
    # ...its fuse (Throws.FUSE, 2.5 s): the soda spraying out as it flies and lies, the wick sizzling; quieter as it goes
    'toy_can_hiss': lambda: fizz(5260, 2.45, 0.3) + crackle(5262, 2.45, 22.0, 0.2, 0.05),
    # ...knocking on the floor (two takes)
    'toy_can_bounce': lambda: tonk(5270, 1.0),
    'toy_can_bounce__1': lambda: tonk(5273, 0.9, 1.08),
    # ...going off (as the film's: a deep boom, 20-120 Hz the loudest at first, and its 300-800 Hz, gone in 0.2 s; then the
    # soda's great fizz, 2-12 kHz, coming up half a second after and hissing on): the lid's pop, the boom, the soda bursting
    # out, its drops coming down, the lid ringing as it flies, sparks
    'toy_can_pop': lambda: [NO(5280, 0.006, 'highpass', 7000, 4000, 0.7, 1.0), NO(5281, 0.04, 'bandpass', 2000, 900, 0.8, 0.9), T('sine', 340, 900, 0.035, 0.4),
                            T('sine', 95, 38, 0.32, 0.85), T('sine', 60, 30, 0.4, 0.5), NO(5282, 0.3, 'lowpass', 500, 90, 0.7, 0.9), NO(5283, 0.22, 'bandpass', 520, 300, 0.9, 0.7),
                            swept(5284, 0.5, 'highpass', 0.7, lambda t: 5200 - 2400 * t, lambda t: 0.45 * min(1.0, t / 0.01) * math.exp(-t / 0.12)),
                            swept(5285, 0.6, 'bandpass', 0.9, lambda t: 1300 - 600 * t, lambda t: 0.55 * min(1.0, t / 0.008) * math.exp(-t / 0.15))]
                           + fizz(5286, 1.9, 0.32, 0.35, 1.2, 0.35)
                           + [NO(5290 + i, 0.03, 'bandpass', 900 + 260 * (i % 4), 500, 1.4, 0.28 * (1 - i / 14), 0.15 + 0.06 * i) for i in range(12)]
                           + [struck(1.0, [(1830, 1.0, 0.09), (3120, 0.6, 0.06), (4870, 0.35, 0.04)], 0.35, 0.1, 0.012)] + crackle(5310, 0.4, 40.0, 0.22),
    # the chalk eraser striking (two takes)
    'toy_eraser_hit': lambda: thock(5320, 1.0),
    'toy_eraser_hit__1': lambda: thock(5323, 0.95, 1.07),
    # ...its cloud blooming (as the film's: a deep, long whoomph, 20-120 Hz the loudest, rumbling on for two seconds and more;
    # the dust's rush at first, a breath of a hiss as it hangs)
    'toy_chalk_puff': lambda: [swept(5330, 2.6, 'lowpass', 0.7, lambda t: 140 + 900 * math.exp(-t / 0.2), lambda t: 0.9 * min(1.0, t / 0.04) * (0.25 + 0.75 * math.exp(-t / 0.35)) * min(1.0, (2.6 - t) / 0.8)),
                               swept(5331, 1.4, 'bandpass', 0.8, lambda t: 700 + 1400 * math.exp(-t / 0.25), lambda t: 0.4 * min(1.0, t / 0.05) * math.exp(-t / 0.4)),
                               swept(5332, 2.2, 'highpass', 0.7, lambda t: 3200, lambda t: 0.1 * min(1.0, t / 0.15) * math.exp(-t / 0.8)),
                               T('sine', 70, 38, 0.6, 0.5), T('sine', 110, 60, 0.3, 0.3)],
    # stage 5's action figure (1.62.0, FigureArt): its parachute out of its pack (ToyFoes.CHUTE_OPEN, 0.45 s): the pack's flap
    # torn open, the nylon rushing out and up, rising, and the canopy filling with a whump as it opens, fluttering after
    'toy_chute': lambda: [NO(5400, 0.006, 'highpass', 4800, 3000, 0.8, 0.45), NO(5401, 0.05, 'bandpass', 2400, 1500, 1.2, 0.4),
                          swept(5402, 0.42, 'bandpass', 0.8, lambda t: 420 + 2600 * t, lambda t: 0.36 * min(1.0, t / 0.2) * min(1.0, (0.42 - t) / 0.06), 0.03),
                          swept(5403, 0.42, 'highpass', 0.7, lambda t: 2600 + 3000 * t, lambda t: 0.1 * min(1.0, t / 0.25) * min(1.0, (0.42 - t) / 0.05), 0.03),
                          NO(5404, 0.16, 'lowpass', 900, 140, 0.7, 0.75, 0.42), T('sine', 120, 52, 0.2, 0.55, 0.42), NO(5405, 0.05, 'bandpass', 1100, 700, 1.0, 0.3, 0.43)]
                         + [NO(5410 + i, 0.022, 'bandpass', 900 + 140 * (i % 3), 650, 1.4, 0.16 * (1 - i / 7), 0.6 + 0.075 * i) for i in range(7)],
    # ...bursting apart as it falls (the owner's film): its joints cracking all at once, the thump of it coming apart, its
    # black bits crackling out, its pieces clattering down a moment after, and a breath of smoke
    'toy_burst': lambda: [NO(5420, 0.008, 'highpass', 6500, 3800, 0.7, 1.2), NO(5421, 0.03, 'bandpass', 2600, 1400, 1.0, 0.9), NO(5422, 0.14, 'lowpass', 1500, 180, 0.7, 0.85),
                          T('sine', 190, 70, 0.14, 0.55), T('square', 900, 520, 0.02, 0.12, 0.004)]
                         + crackle(5423, 0.5, 70.0, 0.38, 0.006, 3600.0)
                         + [NO(5430 + i, 0.02, 'bandpass', f, f * 0.7, 2.4, g, dl) for i, (f, g, dl) in enumerate(FIG_FALL)]
                         + [swept(5440, 1.4, 'highpass', 0.7, lambda t: 2400 + 600 * math.exp(-t / 0.3), lambda t: 0.09 * min(1.0, t / 0.05) * math.exp(-t / 0.5), 0.02)],
    # stage 5's dart pistol (1.63.0, DartGunArt; its shot and its strike on a soldier are toy_shot_pistol, toy_hit_pistol):
    # its dart going into a wall, the floor or the furniture as the film's go into the dartboard: the point's crack, a deep
    # 'thock', the flight buzzing a moment after
    'toy_dstick': lambda: [NO(5506, 0.006, 'highpass', 4800, 3200, 0.8, 0.45), T('sine', 160, 95, 0.07, 0.6), NO(5507, 0.04, 'lowpass', 900, 250, 0.8, 0.5),
                           T('sawtooth', 210, 190, 0.12, 0.06, 0.008), T('sine', 420, 380, 0.05, 0.08, 0.004)],
    # ...one falling off what it struck, onto the floor: its steel barrel's clink, a little bounce
    'toy_ddrop': lambda: [T('sine', 2400, 2300, 0.05, 0.12), T('sine', 3700, 3600, 0.03, 0.06), NO(5508, 0.006, 'highpass', 5000, 3500, 0.8, 0.3),
                          T('sine', 2350, 2250, 0.035, 0.06, 0.07), NO(5509, 0.005, 'highpass', 5000, 3500, 0.8, 0.15, 0.07)],
    # ...a reload: the next dart's point set in the hole at the slide's back (a small plastic tick) and slid in along it
    'toy_din': lambda: [NO(5510, 0.008, 'bandpass', 3200, 2400, 2, 0.7), T('square', 1400, 1200, 0.008, 0.12), NO(5511, 0.26, 'bandpass', 1200, 2200, 1.8, 0.2, 0.03)],
    # ...home: its catch and the spring taking it (a short ring)
    'toy_dhome': lambda: [NO(5512, 0.006, 'highpass', 4500, 3000, 0.8, 0.5), T('square', 1100, 900, 0.012, 0.12), NO(5513, 0.02, 'bandpass', 1600, 900, 1.2, 0.35),
                          T('sine', 700, 650, 0.14, 0.12, 0.004), T('sine', 1400, 1300, 0.07, 0.04, 0.004)],
    # stage 5's brick figure (1.64.0, BrickArt; the owner's film): its body cracking as it is worn down, a sharp snap of hard
    # plastic and a little creak after it
    'toy_bcrack': lambda: [NO(5520, 0.006, 'highpass', 5600, 3200, 0.8, 0.9), NO(5521, 0.03, 'bandpass', 2300, 1500, 1.5, 0.6), T('square', 1350, 950, 0.016, 0.12),
                           swept(5522, 0.09, 'bandpass', 3.0, lambda t: 1100 + 500 * t / 0.09, lambda t: 0.22 * math.sin(math.pi * t / 0.09) ** 2, 0.02)],
    # ...shot through its chest and bursting (the film's, as its sound goes): a sharp crack and a hard pop with a thump under
    # it, its body's plastic shattering (brittle ticks, high first, lower as the bigger pieces part), the pieces clattering
    # down a moment after, and the burnt plastic crackling and hissing a while as it smokes
    'toy_shatter': lambda: [NO(5530, 0.008, 'highpass', 6500, 3600, 0.7, 1.25), NO(5531, 0.06, 'bandpass', 2800, 1500, 0.9, 1.0), NO(5532, 0.42, 'lowpass', 2200, 260, 0.7, 1.0),
                            T('sine', 175, 55, 0.3, 0.75), T('square', 820, 430, 0.025, 0.14, 0.003), NO(5533, 0.3, 'bandpass', 2700, 1500, 1.0, 0.45, 0.02)]
                           + [NO(5540 + i, 0.028, 'bandpass', f, f * 0.75, 2.0, g * 1.9, dl) for i, (f, g, dl) in enumerate(BRICK_SHATTER)]
                           + [T('square', f * 0.45, f * 0.36, 0.014, g * 0.2, dl) for f, g, dl in BRICK_SHATTER[:8]]
                           + [NO(5560 + i, 0.03, 'bandpass', f, f * 0.7, 1.8, g * 2.2, dl) for i, (f, g, dl) in enumerate(BRICK_LAND)]
                           + [T('square', f * 0.42, f * 0.33, 0.016, g * 0.22, dl) for f, g, dl in BRICK_LAND]
                           + crackle(5570, 1.9, 34.0, 0.22, 0.5, 3000.0)
                           + [swept(5571, 2.0, 'highpass', 0.7, lambda t: 3000 + 400 * math.sin(t * 5.0), lambda t: 0.04 * min(1.0, t / 0.4) * min(1.0, (2.0 - t) / 0.8), 0.5),
                              swept(5572, 2.0, 'bandpass', 1.0, lambda t: 2400 + 300 * math.sin(t * 3.0), lambda t: 0.05 * min(1.0, t / 0.4) * min(1.0, (2.0 - t) / 0.8), 0.5)],
    # the wooden catapult (1.72.0, CatArt) throwing you: its arm striking the crossbar's pad and bouncing, its springs twanging
    # (its winch winding it back clicks a tooth at a time: the tack's 'toy_xtick'; the throw's whoosh: 'swing')
    'toy_cat_knock': lambda: cat_knock(5600, 1.0),
    # a pillow on the bunk bed stood on (1.73.1): two takes, the second a little smaller and lower
    'toy_pillow': lambda: pillow_flump(5620, 1.0),
    'toy_pillow__1': lambda: pillow_flump(5630, 0.9, 0.9),
}
SOUNDS.update(UI)   # (after all the rest: their noise their own, the others' as it was)
# ---- stage 5-3, the living room (5-4 till 1.92.0; seeds 8200-8399: each sound's noise its own, the others' untouched) ----
# a clamped-free steel tine (a music box's comb): its bending modes at 1, 6.27, 17.55 and 34.39 times the first
TINE = [(1.0, 1.0, 0.55), (6.267, 0.22, 0.09), (17.547, 0.06, 0.025), (34.39, 0.02, 0.01)]
def tine(seed, m, g, d=0.0):
    """a music box's tine plucked by a pin of the drum: the pin's tick, the steel ringing (the box's wood under it)"""
    f = NOTE(m)
    return [NO(seed, 0.003, 'highpass', 6500, 5000, 0.8, 0.35 * g, d), struck(f, TINE, 0.9, 0.5 * g, d, 0.0006),
            struck(1.0, [(f * 0.5, 0.25, 0.06), (380.0, 0.2, 0.03)], 0.12, 0.25 * g, d, 0.002)]
def euler(seed, dur=1.6, f0=18.0, f1=90.0, g=1.0):
    """a top settling (Euler's disk): its rim rolling round faster and faster as it lies down (f0 -> f1 a second), each turn a
    tick of the rim on the floor and the steel ringing, louder then gone at once as it comes to rest"""
    out = []; t = 0.0; ph = 0.0; k = 0
    while t < dur:
        f = f0 * (f1 / f0) ** (t / dur); ph += f / 1000.0; t += 0.001
        if ph >= 1.0:
            ph -= 1.0; a = g * (0.25 + 0.75 * t / dur)
            out.append(NO(seed + k % 6, 0.003, 'bandpass', 3200, 2600, 1.5, 0.4 * a, t)); k += 1
    out.append(struck(1240.0, [(1.0, 1.0, 0.5), (2.32, 0.4, 0.25), (4.25, 0.15, 0.1)], dur + 0.4, 0.06 * g, 0.0, 0.3))
    out.append(NO(seed + 6, 0.02, 'lowpass', 900, 200, 0.8, 0.5 * g, dur))   # (the last slap as it lies flat)
    return out
def rundown(seed, g=1.0):
    """a music box running down (the ballerina felled, 6.9): the drum turning slower and slower, so the notes come further
    apart; the tines are steel, so each keeps its pitch; at the end a pin stops against a tine and only half plucks it"""
    out = []; d = 0.0
    for k, (m, gap) in enumerate([(86, 0.36), (95, 0.42), (93, 0.5), (91, 0.62), (86, 0.8), (88, 1.05)]):
        out += tine(seed + k, m, g * (1.0 - 0.07 * k), d); d += gap
    f = NOTE(96)   # (the last: C7, half plucked, the pin resting on the tine buzzes a moment and stops it)
    out += [NO(seed + 7, 0.003, 'highpass', 6000, 4500, 0.8, 0.2 * g, d), struck(f, [(1.0, 1.0, 0.09), (6.267, 0.2, 0.02)], 0.25, 0.2 * g, d, 0.0006),
            T('square', f * 0.5, f * 0.5, 0.05, 0.03 * g, d + 0.01)]
    return out
# ...the rest of 8.2's table, made the same way (each its own noise; the steady loops go round without a seam)
def drone(parts, seconds, am=None):
    """a steady sound for a loop (Snd.loop plays the whole file round and round): each partial (Hz, loudness) moved to a whole
    number of turns in `seconds`, so the file meets itself without a seam; am(t): its loudness over the loop (whole turns too)"""
    n = int(round(seconds * SR)); w = [(2 * math.pi * max(1, round(f * seconds)) / n, a) for f, a in parts]
    return 0.0, [(am(i / SR) if am else 1.0) * sum(a * math.sin(k * i) for k, a in w) for i in range(n)]
def seamless(seconds, layer, xf=0.06):
    """a steady noise for a loop, made xf longer than the loop (it starts xf early): that first xf laid under the loop's last xf,
    the one fading in as the other fades out (at equal power: two noises), so the loop meets itself without a seam. What its
    loudness and filter do (swept's amp and fc) must go round in whole turns of the loop too"""
    d, s = layer; n = int(round(seconds * SR)); m = int(round(xf * SR)); out = s[m:m + n]
    assert len(out) == n, (len(s), n, m)
    for i in range(m):
        a = 0.5 * math.pi * (i + 0.5) / m
        out[n - m + i] = out[n - m + i] * math.cos(a) + s[i] * math.sin(a)
    return 0.0, out
def creak(f0, f1, dur, gain, d=0.0, body=((900.0, 1.0, 0.0016), (2300.0, 0.45, 0.0009))):
    """wood or leather rubbing under load (stick-slip): it catches and slips f0 -> f1 times a second, each slip a tick of the
    thing's own ring (body: Hz, loudness, how long it rings), the catches a little uneven (a fixed wobble: no random numbers)"""
    out = []; t = 0.0; k = 0
    while t < dur:
        u = t / dur; a = gain * math.sin(math.pi * u) ** 0.5 * (0.8 + 0.2 * math.sin(k * 2.3))
        out.append(struck(1.0, body, 0.04, a, d + t, 0.0002)); k += 1
        t += (1.0 + 0.15 * math.sin(k * 1.7) * math.sin(k * 0.61)) / (f0 * (f1 / f0) ** u)
    return out
def wobble(f0, f1, dur, gain, rate, depth, d=0.0, fm=0.0, rise=0.05, fall=0.1):
    """a soft tone that trembles (a soap film stretching, a big bubble's skin): a sine sliding f0 -> f1, its loudness shaken
    `depth` deep `rate` times a second and its pitch by `fm` (a fraction) with it, swelling in over rise, let go over fall"""
    n = int(dur * SR); out = [0.0] * n; ph = 0.0
    for i in range(n):
        t = i / SR; s = math.sin(2 * math.pi * rate * t)
        ph += f0 * (f1 / f0) ** (i / n) * (1.0 + fm * s) / SR
        out[i] = gain * (1.0 - depth * (0.5 - 0.5 * s)) * min(1.0, t / rise, (dur - t) / fall) * math.sin(2 * math.pi * ph)
    return d, out
def log_crack(seed, g, hi=1.0, at=(0.0, 0.021, 0.047)):
    """a dry log splitting in the fire (4.5: on a downbeat, eight sparks thrown): the crack runs through it in three jumps, each
    a dry click of the wood's own ring (1.5 to 4 kHz, gone in a few milliseconds), the log's body knocked under the first, and
    the sparks crackling after it (their noise the take's one noise: the clicks are the wood ringing)"""
    out = [T('sine', 190 * hi, 120 * hi, 0.05, 0.22 * g)]
    for k, d in enumerate(at):
        f = (3600.0, 2400.0, 1550.0)[k] * hi; a = (1.0, 0.75, 0.55)[k] * g
        out.append(struck(1.0, [(f, 1.0, 0.0022), (f * 1.47, 0.6, 0.0015), (f * 0.58, 0.45, 0.004), (f * 2.21, 0.3, 0.001)], 0.04, 0.5 * a, d, 0.00015))
    return out + crackle(seed, 0.3, 30.0, 0.2 * g, 0.04, 3600.0)
def piano_key(seed, m, g=1.0):
    """a key of the toy piano stepped on (3.5; LivingFx.sfx pitches it from G4 to each note of PIANO.scale, so it is never
    jittered): the felt hammer's dull tap, the short stiff string's partials stretched sharp as a piano's are (the n-th at
    n x 1.0007^(n*n - 1) of the first, which stays on the note), and the soundboard's wooden body under them"""
    f = NOTE(m)
    parts = [(n * 1.0007 ** (n * n - 1), a, tau) for n, a, tau in [(1, 1.0, 0.42), (2, 0.5, 0.26), (3, 0.28, 0.16), (4, 0.15, 0.1)]]
    return [NO(seed, 0.02, 'lowpass', 1500, 400, 0.8, 0.4 * g), struck(f, parts, 0.9, 0.42 * g, 0.0, 0.0015),
            struck(1.0, [(170.0, 1.0, 0.05), (305.0, 0.6, 0.035), (540.0, 0.3, 0.02)], 0.25, 0.28 * g, 0.0, 0.002)]
def turntable(seed, rev=1.8):
    """the gramophone's turntable going round (Snd.loop): one turn at 33 1/3 rpm is the file (1.8 s: it goes round with the
    record), its bearing's rumble swelling once a turn (an old warped record), the motor's hum at 120 Hz (the mains, twice)
    and its overtones, and a scratch on the record ticking under the needle once a turn"""
    am = lambda t: 0.75 + 0.25 * math.cos(2 * math.pi * t / rev)
    return [seamless(rev, swept(seed, rev + 0.061, 'lowpass', 0.9, lambda t: 150.0, lambda t: 1.6 * am(t))),
            drone([(120.0, 0.11), (240.0, 0.05), (360.0, 0.025), (480.0, 0.01)], rev),
            struck(1.0, [(2600.0, 1.0, 0.0018), (4100.0, 0.5, 0.0012), (1500.0, 0.4, 0.003)], 0.03, 0.2, rev * 0.5, 0.0002)]
def airship(seed):
    """the airship's paper propeller and its little motor (Snd.loop, louder as it comes near): three paper blades at 14 turns a
    second, so 42 soft whups of air a second (the blades not quite alike: the pattern goes round 14 times a second) and their
    buzz, the motor's whine (504 Hz: its commutator) and its brushes' hiss. 1 s: whole turns of all of it"""
    def blade(t):   # each pass of a blade, a smooth pulse; the three blades a little different
        x = t * 42.0; u = x - math.floor(x)
        return (1.0, 0.8, 0.9)[int(x) % 3] * (0.5 - 0.5 * math.cos(2 * math.pi * u)) ** 2
    return [seamless(1.0, swept(seed, 1.061, 'bandpass', 0.9, lambda t: 480 + 260 * blade(t), lambda t: 0.6 * (0.25 + 0.75 * blade(t)))),
            drone([(42.0, 0.05), (84.0, 0.06), (126.0, 0.04), (168.0, 0.025)], 1.0),
            drone([(504.0, 0.035), (1008.0, 0.015), (1512.0, 0.008)], 1.0, lambda t: 0.85 + 0.15 * math.sin(2 * math.pi * 14.0 * t)),
            seamless(1.0, swept(seed + 1, 1.061, 'highpass', 0.7, lambda t: 5200.0, lambda t: 0.05 * (0.7 + 0.3 * math.sin(2 * math.pi * 504.0 * t) ** 2)))]
def hollow_wood(seed, g, hi=1.0):
    """a shot on a hollow wooden foe (the tumbler, the nutcrackers, the marionettes, the matryoshka): the board's partials
    (300, 820 and 1,650 Hz: a hollow wooden shell's) and the click of the strike"""
    return [NO(seed, 0.006, 'bandpass', 3000 * hi, 2000 * hi, 1.2, 0.38 * g),
            struck(1.0, [(300 * hi, 1.0, 0.035), (820 * hi, 0.6, 0.02), (1650 * hi, 0.35, 0.01)], 0.18, 0.38 * g, 0.0, 0.001)]
def paper_hit(seed, g, ticks):
    """a shot through a paper crane: the sheet tearing, a band of noise (2 to 6 kHz) that comes in short crackles as the fibres
    part one after another (ticks: when, how loud), and the sheet's flap"""
    def amp(t): return g * (0.2 * math.exp(-t / 0.04) + sum(a * math.exp(-((t - d) / 0.002) ** 2) for d, a in ticks)) * min(1.0, (0.15 - t) / 0.03)
    return [swept(seed, 0.15, 'bandpass', 0.7, lambda t: 4200 - 1200 * t / 0.15, amp), T('sine', 900, 520, 0.03, 0.12 * g)]
def tin_hit(seed, g, f):
    """a shot on thin tinplate (the jack-in-the-box, the spinning tops): its four modes, out of tune with each other as a
    plate's are, and the high click of the strike"""
    return [NO(seed, 0.005, 'highpass', 6000, 4200, 0.8, 0.44 * g),
            struck(1.0, [(f, 1.0, 0.07), (f * 1.62, 0.7, 0.05), (f * 2.37, 0.5, 0.032), (f * 3.31, 0.35, 0.02)], 0.25, 0.26 * g, 0.0, 0.0006)]
def lacquer_hit(seed, g, hi=1.0):
    """a shot on lacquered wood (the matryoshka's shells, a nutcracker's shako): the hard glossy skin's bright tock, the wood's
    low body under it"""
    return [NO(seed, 0.005, 'bandpass', 4200 * hi, 3200 * hi, 1.5, 0.38 * g),
            struck(1.0, [(2100 * hi, 1.0, 0.008), (3400 * hi, 0.5, 0.005)], 0.05, 0.22 * g, 0.0, 0.0004),
            struck(1.0, [(240 * hi, 1.0, 0.04), (610 * hi, 0.55, 0.022), (1180 * hi, 0.25, 0.012)], 0.2, 0.34 * g, 0.001, 0.0012)]
def tumb_knock(seed, g, m):
    """a shot on the roly-poly's body (the wrong place, x0.35: 6.3): a hollow egg of thick painted wood, the air in it booming
    low under its wall's two partials, and the bell inside answering a little (m: G5 or B5, as its rocking rings)"""
    return [NO(seed, 0.008, 'bandpass', 1500, 900, 1.0, 0.4 * g),
            struck(1.0, [(165.0, 1.0, 0.05), (430.0, 0.6, 0.03), (980.0, 0.3, 0.014)], 0.2, 0.4 * g, 0.0, 0.0015),
            struck(NOTE(m), SMALL_BELL, 0.2, 0.09 * g, 0.004, 0.002)]
def bell_roll(s0, s1, s2):
    """the roly-poly's brass bell rolling out of its broken shell (6.3): it drops and bounces, each bounce a short ring of the
    bell (G5) and a tap of the floor, closer and closer together and smaller (as a dropped ball's), then it rolls away over
    the boards (a low rumble, its pellet rattling inside) and stops"""
    out = [NO(s1, 0.02, 'bandpass', 2200, 1300, 1.2, 0.45)]; d = 0.0; gap = 0.2; a = 1.0
    while gap > 0.012:
        out += [struck(NOTE(79), [(1.0, 1.0, 0.09), (2.0, 0.12, 0.05), (2.76, 0.07, 0.03), (5.4, 0.03, 0.012)], 0.3, 0.3 * a, d, 0.0015),
                struck(1.0, [(820.0, 1.0, 0.008), (1900.0, 0.4, 0.004)], 0.03, 0.2 * a, d, 0.0004)]
        d += gap; gap *= 0.72; a *= 0.78
    return out + [swept(s0, 0.6, 'lowpass', 0.8, lambda t: 380.0, lambda t: 0.55 * math.sin(math.pi * t / 0.6) ** 0.7 * math.exp(-t / 0.5), d - 0.1)] + crackle(s2, 0.55, 22.0, 0.08, d - 0.05, 3000.0)
def glove(seed, g, hi=1.0):
    """the jester's boxing glove (6.4: 7 m out in 0.12 s on its scissor arm): the arm's joints clicking as it shoots out, the
    air the glove pushes ahead of it (a short rush rising as it comes), then the stuffed glove's dull thump (cloth and leather:
    no click, a low knock and its body)"""
    out = [swept(seed, 0.14, 'bandpass', 0.8, lambda t: (700 + 1900 * min(1.0, t / 0.1)) * hi, lambda t: 0.5 * g * min(1.0, t / 0.1) ** 2 * math.exp(-max(0.0, t - 0.1) / 0.008))]
    out += [struck(1.0, [(3100 * hi, 1.0, 0.004), (4700 * hi, 0.5, 0.003)], 0.03, 0.1 * g, d, 0.0003) for d in (0.012, 0.035, 0.058, 0.08)]
    return out + [T('sine', 170 * hi, 72, 0.12, 0.6 * g, 0.1), struck(1.0, [(240 * hi, 1.0, 0.025), (560 * hi, 0.45, 0.012)], 0.1, 0.4 * g, 0.1, 0.002)]
def top_whine(seed, rps=60.0):
    """a battle top spinning (Snd.loop, as loud as its spin): its steel tip hissing on the floor (a high band of noise, the
    tip's contact rising and falling once a turn) over the body's low hum at its turns a second (60: 3,600 rpm) and overtones"""
    return [seamless(1.0, swept(seed, 1.061, 'bandpass', 0.9, lambda t: 5200.0, lambda t: 0.25 * (0.8 + 0.2 * math.sin(2 * math.pi * rps * t)))),
            drone([(rps, 0.16), (2 * rps, 0.12), (3 * rps, 0.07), (4 * rps, 0.04), (5 * rps, 0.02)], 1.0)]
RING_MODES = [(1.0, 1.0, 0.09), (2.828, 0.5, 0.05), (5.423, 0.25, 0.025), (8.771, 0.12, 0.012)]   # a free ring's bending modes
def ting(seed, f, g=1.0):
    """a shot glancing off a top's steel ring (6.5: the ricochet, a sign not a trap): the ring's high ping in its bending modes
    (n(n*n - 1)/sqrt(n*n + 1) for n = 2..5, over the first's), and the bullet's grazing swish going off"""
    return [struck(f, [p for p in RING_MODES if f * p[0] < SR * 0.45], 0.25, 0.24 * g, 0.0, 0.0003),
            swept(seed, 0.12, 'highpass', 0.8, lambda t: 6500 - 20000 * t, lambda t: 0.28 * g * math.exp(-t / 0.03) * min(1.0, (0.12 - t) / 0.02), 0.002)]
DISC_MODES = [(1.0, 1.0, 0.12), (1.73, 0.55, 0.08), (2.33, 0.45, 0.06), (3.91, 0.25, 0.035), (4.11, 0.2, 0.03)]   # a free disc's: (2,0) (0,1) (3,0) (1,1) (4,0)
def clash(seed, f1, f2, g=1.0):
    """two tops meeting (6.5: both lose spin and bounce apart): both steel discs ringing at once in a free disc's modes, a
    smaller knock as they touch again, and the swish of them flying apart (one noise: the knocks' crack, then the rush)"""
    def amp(t): return g * (0.9 * math.exp(-t / 0.003) + (0.5 * math.exp(-(t - 0.055) / 0.003) if t >= 0.055 else 0.0) + 0.12 * math.sin(math.pi * t / 0.4) ** 2)
    return [struck(f1, [p for p in DISC_MODES if f1 * p[0] < SR * 0.45], 0.4, 0.25 * g, 0.0, 0.0003),
            struck(f2, [p for p in DISC_MODES if f2 * p[0] < SR * 0.45], 0.4, 0.22 * g, 0.0, 0.0003),
            struck(f1 * 1.04, DISC_MODES[:3], 0.3, 0.1 * g, 0.055, 0.0003), swept(seed, 0.4, 'highpass', 0.7, lambda t: 5000 - 6000 * t, amp)]
def stamp(seed, g, offs):
    """the nutcrackers stamping in step (6.7: one stamp a bar, on the downbeat): each wooden boot's clack on the boards, the
    squad's feet a few milliseconds apart (offs: 2 to 6 ms between them), the floor's thud and ring under them all"""
    out = [NO(seed, 0.06, 'lowpass', 600, 140, 0.8, 0.55 * g), T('sine', 95, 58, 0.15, 0.4 * g),
           struck(1.0, [(118.0, 1.0, 0.06), (262.0, 0.5, 0.04)], 0.25, 0.25 * g, 0.0, 0.002)]
    for k, d in enumerate(offs):
        h = 1.0 + 0.06 * math.sin(k * 2.1)
        out.append(struck(1.0, [(720 * h, 1.0, 0.012), (1650 * h, 0.5, 0.006), (330 * h, 0.6, 0.02)], 0.1, 0.2 * g * (1.0 - 0.08 * k), d, 0.0004))
    return out
def drum_roll(seed):
    """the drummer's roll (6.7: the whole bar before the volley): a toy snare's strokes coming faster and louder over the first
    two beats, then one hard stroke on the third (the muskets fire on the next downbeat). One noise, the snares, shaped stroke
    by stroke; under each stroke the tin shell's partials (830, 1,420, 2,210 Hz) and the head's thump"""
    hits = []; t = 0.0
    while t < 0.6:
        hits.append((t, 0.28 + 0.42 * (t / 0.6) ** 1.4)); t += 1.0 / (14.0 + 10.0 * t / 0.6)
    hits.append((2.0 / 3.0, 1.0))
    def amp(t): return 0.9 * sum(a * math.exp(-(t - d) / 0.03) for d, a in hits if d <= t) * min(1.0, (1.0 - t) / 0.05)
    out = [swept(seed, 1.0, 'bandpass', 0.6, lambda t: 4200.0, amp)]
    for d, a in hits:
        out += [struck(1.0, [(830.0, 1.0, 0.05), (1420.0, 0.6, 0.04), (2210.0, 0.4, 0.03)], 0.2, 0.18 * a, d, 0.0004), T('sine', 205, 150, 0.06, 0.25 * a, d)]
    return out
BAR_MODES = [(1.0, 1.0, 0.12), (2.756, 0.6, 0.07), (5.404, 0.35, 0.04), (8.933, 0.2, 0.025)]   # a free bar's bending modes (v_chime's rods)
def clang(seed, f, g=1.0):
    """thin steel struck (6.7: a guard's sabre turning a bullet on beats 1 and 2, a shot on the tin trimmings): the blade's
    partials ringing as a free bar's, and the strike's click"""
    return [NO(seed, 0.006, 'highpass', 5500, 3800, 0.8, 0.47 * g), struck(f, [p for p in BAR_MODES if f * p[0] < SR * 0.45], 0.3, 0.25 * g, 0.0, 0.0004)]
def string_snap(seed, f, g=1.0):
    """a marionette's string cut by a shot (6.8): the taut string's sharp crack and its 'ting', falling as the tension goes
    (f: each string its own pitch)"""
    return [NO(seed, 0.004, 'highpass', 6000, 4000, 0.8, 0.75 * g), T('triangle', f, f * 0.55, 0.12, 0.42 * g), T('sine', f * 2.01, f * 1.1, 0.08, 0.16 * g),
            T('sine', f * 3.02, f * 1.65, 0.05, 0.05 * g)]
def clack(seed, g, hits):
    """a marionette's wooden limbs knocking together (6.8): two or three small blocks' dry clacks (hits: when, pitch, how
    loud), the first one's strike in the noise"""
    return [NO(seed, 0.006, 'bandpass', 3000, 2200, 1.3, 0.45 * g)] + [struck(1.0, [(f, 1.0, 0.01), (f * 2.41, 0.45, 0.005), (f * 0.55, 0.35, 0.014)], 0.06, 0.4 * a * g, d, 0.0003) for d, f, a in hits]
def juggle(seed, g, f):
    """a marionette's wooden ball thrown up or caught (6.8): a small solid ball's high tock on the wooden hand"""
    return [NO(seed, 0.004, 'bandpass', 3800, 2800, 1.5, 0.35 * g), struck(1.0, [(f, 1.0, 0.012), (f * 2.7, 0.35, 0.005), (f * 0.62, 0.3, 0.02)], 0.15, 0.4 * g, 0.0, 0.0004)]
def hop(seed, g, hi=1.0):
    """the bubble frog hopping (6.10: one hop a bar, on the downbeat): its springy rubber body's 'pong' as it leaves the floor
    (rising), and its tin feet landing"""
    return [T('sine', 300 * hi, 620 * hi, 0.07, 0.4 * g), T('sine', 600 * hi, 1240 * hi, 0.04, 0.08 * g), NO(seed, 0.02, 'bandpass', 1900 * hi, 1100 * hi, 1.0, 0.45 * g, 0.11),
            struck(1.0, [(1050 * hi, 1.0, 0.025), (1700 * hi, 0.6, 0.018), (2480 * hi, 0.35, 0.012)], 0.09, 0.3 * g, 0.11, 0.0006)]
def bub_pop(seed, f, g=1.0):
    """a bubble bursting (6.10): the film's tiny snap, a short 'pop' (f: three sizes, three pitches), a droplet's plip rising"""
    return [NO(seed, 0.004, 'highpass', 5000, 3500, 0.8, 0.5 * g), T('sine', f, f * 0.6, 0.03, 0.35 * g), T('sine', f * 1.6, f * 2.4, 0.03, 0.1 * g, 0.035)]
def flower(seed, g, rps):
    """a painted wooden flower thrown like a boomerang (6.11, shell 2: on beats 1-2-3): its three petals beating the air (rps
    turns a second: 3 x rps whirrs a second), coming in and going past (louder and a little higher, then lower)"""
    def amp(t): return g * math.sin(math.pi * t / 0.3) ** 1.5 * (0.35 + 0.65 * (0.5 + 0.5 * math.cos(2 * math.pi * 3 * rps * t)) ** 2)
    return [swept(seed, 0.3, 'bandpass', 1.2, lambda t: 760 + 320 * math.sin(math.pi * t / 0.3) - 160 * t / 0.3, amp)]
def mat_spin(seed):
    """the matryoshka's third shell spinning like a top (6.11, Snd.loop): the big wooden body's hum swelling 4 times a second as
    her painted bulk turns, and the floor's friction under her rim"""
    am = lambda t: 0.8 + 0.2 * math.sin(2 * math.pi * 4.0 * t)
    return [drone([(58.0, 0.22), (116.0, 0.14), (174.0, 0.07), (232.0, 0.03)], 1.0, am),
            seamless(1.0, swept(seed, 1.061, 'bandpass', 0.8, lambda t: 900 + 200 * math.sin(2 * math.pi * 4.0 * t), lambda t: 0.5 * am(t)))]
LIVING = {
    # the beat a warning counts down (LivingFx.telegraph): the clock's escapement and a small bell at D6, in the waltz's key
    'toy_lv_warn_tick': lambda: [NO(8200, 0.004, 'highpass', 5200, 3800, 0.8, 0.5), struck(NOTE(86), [(1.0, 1.0, 0.05), (2.76, 0.25, 0.02)], 0.12, 0.18, 0.0, 0.0008),
                                 NO(8201, 0.012, 'bandpass', 2400, 1600, 2.0, 0.25, 0.002)],
    # the record skipping (the matryoshka's shell broken: the boss set jumps a bar, 7.6): the stylus kicked across the groove,
    # the tone arm's thump, the groove's dust
    'toy_lv_skip': lambda: [swept(8202, 0.09, 'bandpass', 1.2, lambda t: 5200 - 40000 * t, lambda t: 0.5 * math.exp(-t / 0.03)),
                            NO(8203, 0.05, 'lowpass', 400, 90, 0.8, 0.6, 0.015)] + crackle(8204, 0.4, 40, 0.18, 0.02, 3800),
    # the roly-poly's chime ball (it rings each time it rocks), two takes a third apart (G5, B5)
    'toy_tumb_bell': lambda: [struck(NOTE(79), SMALL_BELL, 1.1, 0.45, 0.0, 0.002), NO(8210, 0.008, 'bandpass', 3000, 2200, 1.5, 0.2),
                              struck(1.0, [(290.0, 1.0, 0.04), (760.0, 0.4, 0.02)], 0.1, 0.25, 0.004, 0.002)],
    'toy_tumb_bell__1': lambda: [struck(NOTE(83), SMALL_BELL, 1.1, 0.42, 0.0, 0.002), NO(8211, 0.008, 'bandpass', 3200, 2300, 1.5, 0.2),
                                 struck(1.0, [(300.0, 1.0, 0.04), (790.0, 0.4, 0.02)], 0.1, 0.25, 0.004, 0.002)],
    # the jack-in-the-box's tune, a tine at D5 (LivingFx.sfx pitches it to each note of the motif: 7.3 / 6.4)
    'toy_jack_tine': lambda: tine(8220, 74, 1.0),
    # the lid flying open: the latch's snap and the lid's knock on its hinge (the spring is toy_jack_boing, at the same moment)
    'toy_jack_pop': lambda: [NO(8221, 0.005, 'highpass', 5000, 3500, 0.8, 0.7), struck(1.0, [(520.0, 1.0, 0.03), (1340.0, 0.5, 0.015)], 0.08, 0.5, 0.002, 0.001),
                             NO(8222, 0.03, 'lowpass', 900, 250, 0.8, 0.35, 0.004)],
    # the jack on his spring: a coil spring's boing, its pitch sliding down as it settles, a buzz of the coils touching
    'toy_jack_boing': lambda: [T('sine', 420, 150, 0.45, 0.35), T('sine', 840, 310, 0.3, 0.08), T('triangle', 210, 95, 0.5, 0.18, 0.005),
                               swept(8223, 0.3, 'bandpass', 3.0, lambda t: 2300 - 2500 * t, lambda t: 0.06 * math.exp(-t / 0.08) * (1.0 + math.sin(t * 2 * math.pi * 38.0)))],
    # the spinning top lying down at last (it falls on its side: then it can be shot apart, 6.5)
    'toy_top_euler': lambda: euler(8232, 1.6, 18.0, 90.0, 2.5),
    # paper wings: a flock of folded cranes taking off (a dry rustle, crinkles)
    'toy_crane_rustle': lambda: [swept(8240, 0.5, 'bandpass', 0.8, lambda t: 2600 + 900 * math.sin(t * 31.0), lambda t: 0.22 * min(1.0, t / 0.05) * math.exp(-t / 0.22))]
                                + crackle(8241, 0.45, 70, 0.3, 0.0, 3000),
    # the nutcracker's cork gun: the cork's pop (a low thup falling), the air after it, the string snapping it back
    'toy_nut_cork_pop': lambda: [T('sine', 380, 120, 0.06, 0.7), NO(8250, 0.01, 'bandpass', 1400, 700, 1.2, 0.8), NO(8251, 0.12, 'highpass', 3500, 2500, 0.7, 0.15, 0.008),
                                 struck(1.0, [(1900.0, 1.0, 0.01)], 0.03, 0.15, 0.09, 0.001)],
    # the ballerina's box running down (6.9)
    'toy_bal_rundown': lambda: rundown(8282, 1.0),
    # the matryoshka's halves meeting (her entrance, 6.11): two big lacquered wooden shells, hollow, the air in them thumping
    'toy_mat_clunk': lambda: [NO(8310, 0.01, 'bandpass', 1800, 1100, 1.0, 0.6), struck(1.0, [(180.0, 1.0, 0.09), (410.0, 0.6, 0.05), (770.0, 0.35, 0.025), (1250.0, 0.2, 0.012)], 0.3, 0.6, 0.0, 0.0015),
                              T('sine', 110, 72, 0.22, 0.45), NO(8311, 0.08, 'lowpass', 600, 150, 0.8, 0.35, 0.006)],
    # a porcelain figure struck (the ballerina, the shells' painted faces): a bright clink, its high partials far apart
    'toy_lv_hit_porcelain': lambda: [NO(8334, 0.004, 'highpass', 7000, 5000, 0.8, 0.5), struck(1.0, [(2900.0, 1.0, 0.06), (5230.0, 0.5, 0.035), (7650.0, 0.25, 0.02)], 0.2, 0.35, 0.0, 0.0005)],
    # ---- the rest of 8.2's table, made the same way ----
    # the takes the recipes above leave to make: two more porcelain clinks (struck elsewhere: other modes), a second flock
    # taking off, two more corks (each musket's bore a little different). (8352-8357: seeds of the spare 8352-8379)
    'toy_lv_hit_porcelain__1': lambda: [NO(8333, 0.004, 'highpass', 6500, 4700, 0.8, 0.5), struck(1.0, [(2650.0, 1.0, 0.065), (4980.0, 0.55, 0.04), (7300.0, 0.2, 0.022)], 0.2, 0.35, 0.0, 0.0005)],
    'toy_lv_hit_porcelain__2': lambda: [NO(8335, 0.004, 'highpass', 7400, 5300, 0.8, 0.5), struck(1.0, [(3200.0, 1.0, 0.05), (5450.0, 0.45, 0.03), (8400.0, 0.3, 0.017)], 0.2, 0.35, 0.0, 0.0005)],
    'toy_crane_rustle__1': lambda: [swept(8352, 0.5, 'bandpass', 0.8, lambda t: 2900 + 1100 * math.sin(t * 27.0 + 1.0), lambda t: 0.2 * min(1.0, t / 0.04) * math.exp(-t / 0.24))]
                                   + crackle(8353, 0.45, 80, 0.28, 0.0, 3400),
    'toy_nut_cork_pop__1': lambda: [T('sine', 350, 112, 0.06, 0.7), NO(8354, 0.01, 'bandpass', 1300, 650, 1.2, 0.8), NO(8355, 0.12, 'highpass', 3300, 2400, 0.7, 0.15, 0.008),
                                    struck(1.0, [(1750.0, 1.0, 0.01)], 0.03, 0.15, 0.1, 0.001)],
    'toy_nut_cork_pop__2': lambda: [T('sine', 410, 128, 0.055, 0.7), NO(8356, 0.01, 'bandpass', 1500, 760, 1.2, 0.8), NO(8357, 0.12, 'highpass', 3700, 2600, 0.7, 0.15, 0.008),
                                    struck(1.0, [(2050.0, 1.0, 0.01)], 0.03, 0.15, 0.085, 0.001)],
    # the room: the fireplace's log cracking on a downbeat (two takes), the bellows' puff, a piano key, the gramophone, the airship
    'toy_lv_crack': lambda: log_crack(8205, 1.0),
    'toy_lv_crack__1': lambda: log_crack(8206, 0.9, 0.88, (0.0, 0.016, 0.052)),
    # the bellows puffing you onto the mantel (3.5): its leather folds creaking as it squeezes, the air rushing out of its nozzle
    # (rising 400 -> 1,500 Hz as it squeezes, falling as it empties), its boards knocking together at the end
    'toy_lv_bellows': lambda: [swept(8207, 1.2, 'bandpass', 1.1, lambda t: 400 + 1100 * min(1.0, t / 0.3) ** 0.8 - 400 * max(0.0, t - 0.3) / 0.9,
                                     lambda t: 0.7 * min(1.0, t / 0.05) * math.exp(-max(0.0, t - 0.3) / 0.22) * min(1.0, (1.2 - t) / 0.1))]
                              + creak(70.0, 140.0, 0.3, 0.12, 0.0, ((620.0, 1.0, 0.003), (1450.0, 0.5, 0.0018), (2600.0, 0.2, 0.001)))
                              + [struck(1.0, [(260.0, 1.0, 0.03), (690.0, 0.5, 0.015), (1340.0, 0.25, 0.008)], 0.15, 0.35, 0.31, 0.001), T('sine', 120, 70, 0.1, 0.3, 0.31)],
    'toy_lv_key': lambda: piano_key(8208, 67, 0.8),
    'toy_lv_turntable': lambda: turntable(8209),
    'toy_lv_airship_prop': lambda: airship(8350),
    # shots on the foes' stuff (LivingFx.sfx at 0.6, three takes each): hollow wood, paper, tin, lacquer
    'toy_lv_hit_wood': lambda: hollow_wood(8330, 1.0),
    'toy_lv_hit_wood__1': lambda: hollow_wood(8331, 0.95, 0.93),
    'toy_lv_hit_wood__2': lambda: hollow_wood(8332, 0.95, 1.08),
    'toy_lv_hit_paper': lambda: paper_hit(8336, 0.5, [(0.002, 1.0), (0.011, 0.7), (0.019, 0.85), (0.031, 0.5), (0.043, 0.6), (0.06, 0.35), (0.082, 0.25)]),
    'toy_lv_hit_paper__1': lambda: paper_hit(8337, 0.5, [(0.002, 1.0), (0.008, 0.6), (0.022, 0.8), (0.027, 0.45), (0.05, 0.55), (0.071, 0.3)]),
    'toy_lv_hit_paper__2': lambda: paper_hit(8338, 0.55, [(0.002, 0.9), (0.014, 0.9), (0.025, 0.5), (0.037, 0.7), (0.049, 0.4), (0.066, 0.45), (0.09, 0.2)]),
    'toy_lv_hit_tin': lambda: tin_hit(8339, 1.0, 1180.0),
    'toy_lv_hit_tin__1': lambda: tin_hit(8340, 0.95, 1090.0),
    'toy_lv_hit_tin__2': lambda: tin_hit(8341, 0.95, 1290.0),
    'toy_lv_hit_lacquer': lambda: lacquer_hit(8342, 1.0),
    'toy_lv_hit_lacquer__1': lambda: lacquer_hit(8343, 0.95, 0.92),
    'toy_lv_hit_lacquer__2': lambda: lacquer_hit(8344, 0.95, 1.09),
    # the roly-poly (6.3): a shot on its body, its slam, its shell cracking open, its bell rolling out
    'toy_tumb_knock': lambda: tumb_knock(8212, 1.0, 79),
    'toy_tumb_knock__1': lambda: tumb_knock(8213, 0.95, 83),
    # ...its slam on the fourth downbeat: the heavy egg's thump on the floor (about 60 Hz), the boards ringing, its bell
    'toy_tumb_slam': lambda: [T('sine', 75, 52, 0.4, 0.65), NO(8214, 0.12, 'lowpass', 700, 120, 0.7, 0.6),
                              struck(1.0, [(118.0, 1.0, 0.12), (262.0, 0.5, 0.07), (470.0, 0.3, 0.04), (890.0, 0.15, 0.02)], 0.5, 0.45, 0.004, 0.002),
                              struck(NOTE(79), SMALL_BELL, 0.6, 0.26, 0.01, 0.002), struck(NOTE(83), SMALL_BELL, 0.6, 0.14, 0.03, 0.002)],
    # ...felled: the thick paint and wood splitting at the seam (a sharp crack, the shell's knock), flakes and splinters after
    'toy_tumb_crack': lambda: [NO(8215, 0.012, 'highpass', 5200, 2500, 0.7, 0.9), struck(1.0, [(1900.0, 1.0, 0.004), (2900.0, 0.6, 0.003), (1150.0, 0.5, 0.006)], 0.04, 0.45, 0.0, 0.0002),
                               struck(1.0, [(210.0, 1.0, 0.06), (540.0, 0.55, 0.035), (1120.0, 0.25, 0.015)], 0.3, 0.45, 0.002, 0.0015)]
                              + [struck(1.0, [(f, 1.0, 0.012), (f * 2.3, 0.4, 0.006)], 0.06, a, d, 0.0005) for f, a, d in ((1700.0, 0.3, 0.16), (1250.0, 0.25, 0.23), (2100.0, 0.18, 0.31), (1500.0, 0.12, 0.4))]
                              + crackle(8216, 0.35, 28.0, 0.25, 0.05, 2600.0),
    'toy_tumb_roll': lambda: bell_roll(8217, 8218, 8219),
    # the jack-in-the-box (6.4): the glove, the lid shut, the crank jammed
    'toy_jack_punch': lambda: glove(8224, 1.0),
    'toy_jack_punch__1': lambda: glove(8225, 0.95, 0.9),
    # ...the jester pushed down and shut in: his spring squeezed (its coils' boing rising as it shortens), the tin lid's clack, the latch
    'toy_jack_shut': lambda: [T('sine', 160, 330, 0.16, 0.2), T('triangle', 320, 660, 0.12, 0.05), NO(8226, 0.03, 'bandpass', 1500, 800, 1.0, 0.42, 0.15),
                              struck(1.0, [(430.0, 1.0, 0.03), (1120.0, 0.6, 0.015), (2300.0, 0.3, 0.008)], 0.12, 0.34, 0.15, 0.001),
                              struck(1.0, [(3300.0, 1.0, 0.004), (5100.0, 0.5, 0.003)], 0.03, 0.19, 0.21, 0.0002)],
    # ...its crank hit twice: the brass gear's teeth catching (a clunk), skidding, and catching again
    'toy_jack_jam': lambda: [NO(8227, 0.025, 'bandpass', 1800, 900, 1.2, 0.6), struck(1.0, [(620.0, 1.0, 0.03), (1490.0, 0.6, 0.018), (2650.0, 0.35, 0.01)], 0.15, 0.4, 0.0, 0.0008),
                             swept(8228, 0.14, 'bandpass', 2.5, lambda t: 2400 - 900 * t / 0.14, lambda t: 0.25 * abs(math.sin(t * 2 * math.pi * 55.0)) * math.exp(-t / 0.06) * min(1.0, (0.14 - t) / 0.02), 0.04),
                             NO(8229, 0.03, 'bandpass', 1500, 700, 1.2, 0.64, 0.3), struck(1.0, [(560.0, 1.0, 0.035), (1350.0, 0.6, 0.02), (2400.0, 0.35, 0.012)], 0.18, 0.38, 0.3, 0.0008)],
    # the battle tops (6.5): spinning, a bullet glancing off the ring, two tops meeting
    'toy_top_whine': lambda: top_whine(8230),
    'toy_top_ting': lambda: ting(8231, 1650.0),
    'toy_top_ting__1': lambda: ting(8380, 1520.0, 0.95),
    'toy_top_ting__2': lambda: ting(8381, 1790.0, 0.95),
    'toy_top_clash': lambda: clash(8239, 880.0, 1010.0),
    'toy_top_clash__1': lambda: clash(8382, 940.0, 1090.0, 0.95),
    # the paper cranes (6.6): the dive's whistle (rising, the paper's edge fluttering), unfolding, burning, soaked
    'toy_crane_dive': lambda: [swept(8242, 0.5, 'bandpass', 4.0, lambda t: 900 + 1900 * (t / 0.5) ** 1.5,
                                     lambda t: 1.2 * (t / 0.5) ** 1.2 * min(1.0, (0.5 - t) / 0.04) * (0.8 + 0.2 * math.sin(t * 2 * math.pi * 34.0)))],
    'toy_crane_unfold': lambda: [swept(8243, 0.4, 'bandpass', 0.8, lambda t: 2400 + 1400 * math.sin(t * 23.0) ** 2,
                                       lambda t: sum(a * math.exp(-((t - d) / 0.022) ** 2) for d, a in ((0.03, 0.5), (0.14, 0.38), (0.27, 0.3)))
                                       * (0.45 + 0.55 * (math.sin(t * 2 * math.pi * 137.0) * math.sin(t * 2 * math.pi * 61.0)) ** 2) * min(1.0, (0.4 - t) / 0.04))],
    'toy_crane_burn': lambda: [swept(8244, 0.9, 'bandpass', 0.7, lambda t: 300 + 1400 * min(1.0, t / 0.06) * math.exp(-t / 0.35),
                                     lambda t: 0.9 * min(1.0, t / 0.03) * math.exp(-t / 0.25) * min(1.0, (0.9 - t) / 0.1)), T('sine', 105, 52, 0.3, 0.5)]
                              + crackle(8245, 0.9, 26.0, 0.3, 0.05, 2800.0),
    'toy_crane_soak': lambda: [NO(8246, 0.07, 'bandpass', 1100, 480, 0.9, 0.9), T('sine', 260, 120, 0.08, 0.35),
                               T('sine', 1500, 2300, 0.025, 0.08, 0.1), T('sine', 1900, 2800, 0.02, 0.05, 0.19), T('sine', 1300, 2000, 0.03, 0.06, 0.3)],
    # the nutcrackers (6.7): stamping in step, the drum roll, the cork's string, the sabre's clang, the jaw, splitting
    'toy_nut_stamp': lambda: stamp(8252, 1.0, (0.0, 0.003, 0.007, 0.01, 0.016, 0.02)),
    'toy_nut_stamp__1': lambda: stamp(8253, 0.95, (0.0, 0.004, 0.006, 0.011, 0.014, 0.019)),
    'toy_nut_drum_roll': lambda: drum_roll(8254),
    # ...the cork's string snapping taut and pulling it home: the string's twang, slackening; the cork knocking into the muzzle
    'toy_nut_string_yank': lambda: [T('triangle', 260, 235, 0.14, 0.3), T('sine', 520, 470, 0.1, 0.12), T('sine', 780, 705, 0.06, 0.06),
                                    NO(8255, 0.006, 'bandpass', 2600, 1900, 1.5, 0.45, 0.12), struck(1.0, [(1350.0, 1.0, 0.008), (2900.0, 0.4, 0.004)], 0.05, 0.3, 0.12, 0.0005)],
    'toy_nut_clang': lambda: clang(8256, 1420.0),
    'toy_nut_clang__1': lambda: clang(8257, 1610.0, 0.95),
    # ...its jaw snapping shut: the wooden jaws' hard clack and the head's knock, the hinge pin rattling after
    'toy_nut_chomp': lambda: [NO(8258, 0.008, 'bandpass', 2600, 1700, 1.2, 0.8), struck(1.0, [(880.0, 1.0, 0.018), (1960.0, 0.6, 0.01), (3300.0, 0.3, 0.005), (410.0, 0.5, 0.03)], 0.25, 0.5, 0.0, 0.0003),
                              T('sine', 150, 90, 0.08, 0.35), struck(1.0, [(3900.0, 1.0, 0.006), (5600.0, 0.5, 0.004)], 0.04, 0.15, 0.012, 0.0003), struck(1.0, [(3700.0, 1.0, 0.005)], 0.03, 0.08, 0.03, 0.0003)],
    # ...felled: the first crack and the body's knock, the grain tearing fibre by fibre down its length, three pieces down
    # (the jaw, the shako, a half) and the splinters
    'toy_nut_split': lambda: [NO(8260, 0.01, 'highpass', 4800, 2500, 0.7, 0.8), struck(1.0, [(240.0, 1.0, 0.05), (610.0, 0.55, 0.03), (1300.0, 0.3, 0.015)], 0.3, 0.45, 0.0, 0.001),
                              swept(8259, 0.2, 'bandpass', 1.0, lambda t: 1800 - 3000 * t,
                                    lambda t: 0.5 * (0.45 + 0.55 * (math.sin(t * 2 * math.pi * 83.0) * math.sin(t * 2 * math.pi * 31.0)) ** 2) * min(1.0, t / 0.005, (0.2 - t) / 0.03) * math.exp(-t / 0.07), 0.006)]
                             + [struck(1.0, [(f, 1.0, 0.02), (f * 2.3, 0.4, 0.01), (f * 0.52, 0.5, 0.03)], 0.12, a, d, 0.0006) for f, a, d in ((900.0, 0.3, 0.2), (1250.0, 0.25, 0.28), (700.0, 0.3, 0.37))]
                             + crackle(8261, 0.3, 22.0, 0.18, 0.12, 2400.0),
    # the marionettes (6.8): a string cut (each string its own pitch), wooden limbs, the whirl, the juggling balls
    'toy_mar_snap': lambda: string_snap(8270, 980.0),
    'toy_mar_snap__1': lambda: string_snap(8271, 1240.0),
    'toy_mar_snap__2': lambda: string_snap(8272, 1530.0),
    'toy_mar_clack': lambda: clack(8273, 1.0, [(0.0, 1450.0, 1.0), (0.055, 1700.0, 0.7), (0.12, 1300.0, 0.45)]),
    'toy_mar_clack__1': lambda: clack(8274, 1.0, [(0.0, 1600.0, 1.0), (0.07, 1350.0, 0.6)]),
    'toy_mar_clack__2': lambda: clack(8275, 1.0, [(0.0, 1300.0, 1.0), (0.04, 1550.0, 0.8), (0.1, 1800.0, 0.4)]),
    # ...arms out, spinning (one turn a beat, two arms: six rushes of air a second, rising and falling with them)
    'toy_mar_whirl': lambda: [swept(8276, 0.8, 'bandpass', 1.0, lambda t: 500 + 1300 * abs(math.sin(t * math.pi * 6.0)),
                                    lambda t: 0.6 * abs(math.sin(t * math.pi * 6.0)) ** 2 * min(1.0, t / 0.1, (0.8 - t) / 0.1))],
    'toy_mar_juggle': lambda: juggle(8277, 1.0, 1250.0),
    'toy_mar_juggle__1': lambda: juggle(8278, 0.9, 1420.0),
    # the music-box ballerina (6.9): the mirror finding you (five glassy notes coming in one after another over 0.75 s, up the
    # G major chord, a hiss rising with them), its flash, the lid shut
    'toy_bal_shimmer': lambda: [struck(NOTE(m), [(1.0, 1.0, 0.6), (2.0, 0.12, 0.25)], 0.75 - d, 0.06 + 0.03 * k, d, 0.08) for k, (m, d) in enumerate(((86, 0.0), (91, 0.13), (95, 0.26), (98, 0.39), (103, 0.52)))]
                               + [swept(8280, 0.75, 'highpass', 0.7, lambda t: 5000 + 3500 * t / 0.75, lambda t: 0.12 * (t / 0.75) ** 2 * min(1.0, (0.75 - t) / 0.03))],
    'toy_bal_glint': lambda: [struck(NOTE(98), [(1.0, 1.0, 0.08), (2.76, 0.4, 0.04)], 0.3, 0.3, 0.0, 0.0004), struck(NOTE(103), [(1.0, 1.0, 0.06), (2.0, 0.3, 0.03)], 0.25, 0.18, 0.004, 0.0004),
                              swept(8281, 0.3, 'highpass', 0.7, lambda t: 7500 - 3000 * t / 0.3, lambda t: 0.4 * math.exp(-t / 0.07) * min(1.0, t / 0.004, (0.3 - t) / 0.04))],
    # ...its lid shut (60 damage in a second): the little brass hinge, the lid down on the velvet (a soft tap)
    'toy_bal_lid': lambda: [T('sawtooth', 2100, 1700, 0.07, 0.035), T('sine', 4200, 3500, 0.05, 0.025),
                            NO(8288, 0.05, 'lowpass', 900, 250, 0.8, 0.55, 0.08), T('sine', 210, 120, 0.12, 0.35, 0.08), struck(1.0, [(520.0, 1.0, 0.02), (1250.0, 0.4, 0.01)], 0.2, 0.18, 0.08, 0.002)],
    # the bubble frog (6.10): the hop, the tongue's slap (a rubber band out and back, wet), blowing, a bubble's pop, the giant
    # bubble's wobbling skin, caught in one (the room's sound closing to a murmur)
    'toy_frog_hop': lambda: hop(8290, 1.0),
    'toy_frog_hop__1': lambda: hop(8291, 0.95, 0.9),
    'toy_frog_tongue': lambda: [T('triangle', 520, 190, 0.22, 0.28), T('sine', 1040, 380, 0.1, 0.08), NO(8292, 0.05, 'bandpass', 1400, 600, 1.1, 0.8, 0.06), T('sine', 320, 160, 0.05, 0.3, 0.06)],
    'toy_bub_blow': lambda: [swept(8293, 0.8, 'bandpass', 5.0, lambda t: (900 + 500 * t / 0.8) * (1.0 + 0.03 * math.sin(t * 2 * math.pi * 7.0)), lambda t: 1.4 * min(1.0, t / 0.12) * min(1.0, (0.8 - t) / 0.15)),
                             wobble(150, 230, 0.8, 0.15, 11.0, 0.6, 0.0, 0.02, 0.2, 0.15)],
    'toy_bub_pop': lambda: bub_pop(8294, 900.0),
    'toy_bub_pop__1': lambda: bub_pop(8295, 1250.0),
    'toy_bub_pop__2': lambda: bub_pop(8296, 1650.0),
    'toy_bub_giant': lambda: [wobble(85, 70, 1.2, 0.4, 3.0, 0.5, 0.0, 0.04, 0.25, 0.25), wobble(170, 140, 1.2, 0.12, 2.3, 0.6, 0.0, 0.03, 0.25, 0.25),
                              swept(8297, 1.2, 'lowpass', 0.8, lambda t: 350 + 120 * math.sin(t * 2 * math.pi * 3.2),
                                    lambda t: 0.6 * min(1.0, t / 0.2) * min(1.0, (1.2 - t) / 0.2) * (0.7 + 0.3 * math.sin(t * 2 * math.pi * 2.6)))],
    'toy_bub_trap': lambda: [swept(8298, 0.6, 'lowpass', 0.7, lambda t: 7000 * (400 / 7000) ** min(1.0, t / 0.35), lambda t: 0.7 * min(1.0, t / 0.03) * math.exp(-t / 0.3) * min(1.0, (0.6 - t) / 0.1)),
                             T('sine', 120, 70, 0.4, 0.35, 0.05), wobble(240, 200, 0.5, 0.06, 4.0, 0.5, 0.05)],
    # the matryoshka (6.11): a shell opening at the waist (the two halves' wooden lips dragging as they twist, then the hollow
    # doll's 'pop' as the top lifts off), rolling at you, her painted flowers, her spinning shell
    'toy_mat_split': lambda: creak(45.0, 95.0, 0.32, 0.12, 0.0, ((420.0, 1.0, 0.004), (980.0, 0.5, 0.0022), (2100.0, 0.25, 0.0012)))
                             + [swept(8312, 0.32, 'bandpass', 1.2, lambda t: 2600.0, lambda t: 0.06 * math.sin(math.pi * t / 0.32)),
                                T('sine', 180, 92, 0.16, 0.6, 0.36), NO(8313, 0.03, 'bandpass', 1200, 500, 1.0, 0.5, 0.36),
                                struck(1.0, [(150.0, 1.0, 0.07), (390.0, 0.5, 0.04), (760.0, 0.25, 0.02)], 0.22, 0.4, 0.36, 0.002)],
    # ...rolling at you: the great shell rumbling over the boards, her rim knocking once a turn, the boards' grit under her
    'toy_mat_roll': lambda: [swept(8314, 2.0, 'lowpass', 0.8, lambda t: 260 + 80 * math.sin(t * 2 * math.pi * 2.0),
                                   lambda t: 1.5 * min(1.0, t / 0.25) * min(1.0, (2.0 - t) / 0.3) * (0.75 + 0.25 * math.sin(t * 2 * math.pi * 2.0 - 1.0)))]
                            + [x for d in (0.05, 0.55, 1.05, 1.55) for x in (T('sine', 80, 52, 0.25, 0.7, d), struck(1.0, [(150.0, 1.0, 0.08), (380.0, 0.5, 0.045), (760.0, 0.25, 0.022)], 0.3, 0.5, d, 0.002))]
                            + crackle(8315, 1.9, 18.0, 0.09, 0.05, 1800.0, False),
    'toy_mat_flower': lambda: flower(8316, 1.2, 13.0),
    'toy_mat_flower__1': lambda: flower(8317, 1.15, 15.0),
    'toy_mat_spin': lambda: mat_spin(8318),
}
SOUNDS.update(LIVING)

# ---- the dish water in 5-1's sink and the cereal on its table (1.97.0). Water is heard as bubbles ringing: each a sine that
# dies away and climbs a little as it does, its pitch by its size (3 m/s over its radius), thousands of them making the wash
def bubbles(seed, n, when, small, big, g, d=0.0, climb=0.1):
    """n bubbles between 'small' and 'big' mm, at when(rng) seconds; the big ones louder and lower"""
    rng = random.Random(seed); parts = []; end = 0
    for _ in range(n):
        r = 0.001 * small * (big / small) ** rng.random(); f = 3.0 / r; dm = 0.13 / r + 0.0072 * r ** -1.5
        parts.append((max(0.0, when(rng)), f, dm, g * (0.25 + 0.75 * rng.random() ** 2) * (r / 0.004) ** 0.55, rng.random() * 0.3)); end = max(end, parts[-1][0] + 6.0 / dm)
    out = [0.0] * (int(end * SR) + 2)
    for t0, f, dm, a, p0 in parts:
        o = int(t0 * SR); ph = p0
        for i in range(int(6.0 / dm * SR)):
            t = i / SR; ph += min(f * (1.0 + climb * dm * t), SR * 0.42) / SR
            out[o + i] += a * math.sin(2 * math.pi * ph) * math.exp(-dm * t) * min(1.0, t / 0.0008)
    return d, out
def bloop(f0, f1, dur, g, d=0.0):
    """one big bubble let go under water: its pitch climbing as it comes up"""
    n = int(dur * SR); out = [0.0] * n; ph = 0.0
    for i in range(n):
        u = i / n; ph += (f0 + (f1 - f0) * u ** 1.6) / SR; out[i] = g * math.sin(2 * math.pi * ph) * min(1.0, u / 0.08) * (1.0 - u) ** 1.4
    return d, out
def plunge(seed, g, hi=1.0):
    """you fall into the sink, "철썩!": first the slap of you on the water and the thump of it under you ("철"), then the sheet
    thrown up tearing and coming down on the water round you ("썩"), the hole closing over you with a gulp in it, its hiss
    dying away, the last drops falling one by one"""
    torn = random.Random(seed + 50); rag = [torn.uniform(0.5, 1.0) for _ in range(90)]
    def ragged(t): u = t * 70.0; k = min(int(u), 88); return rag[k] + (rag[k + 1] - rag[k]) * (u - k)
    return [NO(seed, 0.03, 'highpass', 1500 * hi, 2200 * hi, 0.7, 2.6 * g), NO(seed + 1, 0.12, 'bandpass', 2600 * hi, 1300 * hi, 0.7, 3.8 * g), NO(seed + 2, 0.17, 'bandpass', 1050 * hi, 560 * hi, 0.9, 2.3 * g),
            T('sine', 190 * hi, 58, 0.18, 0.95 * g, 0.003), NO(seed + 7, 0.12, 'lowpass', 560, 170, 0.8, 1.0 * g, 0.004),
            swept(seed + 3, 0.5, 'bandpass', 0.6, lambda t: 3300 * hi * math.exp(-t / 0.3) + 900, lambda t: 2.3 * g * min(1.0, t / 0.02) * math.exp(-max(0.0, t - 0.02) / 0.075) * ragged(t) * min(1.0, (0.5 - t) / 0.1), 0.078),
            swept(seed + 4, 0.85, 'highpass', 0.7, lambda t: 3900 * hi, lambda t: 0.5 * g * min(1.0, t / 0.03) * math.exp(-t / 0.2) * ragged(t + 0.4) * min(1.0, (0.85 - t) / 0.4), 0.02),
            bubbles(seed + 5, 240, lambda r: 0.03 + r.expovariate(1 / 0.12), 0.8, 8.0, 0.3 * g, 0.01),
            bloop(170, 360 * hi, 0.12, 0.62 * g, 0.15), bloop(230, 560 * hi, 0.1, 0.5 * g, 0.235), bloop(330, 720 * hi, 0.07, 0.34 * g, 0.31),
            bubbles(seed + 6, 40, lambda r: 0.36 + 0.75 * r.random() ** 1.7, 0.7, 2.4, 0.42 * g, 0.0, 0.16)]
def wade(seed, g, hi=1.0):
    """a leg through the water: a swish either side of it, a soft gulp behind"""
    return [swept(seed, 0.27, 'bandpass', 0.9, lambda t: (620 + 1500 * math.sin(math.pi * min(1.0, t / 0.27))) * hi, lambda t: 0.62 * g * math.sin(math.pi * min(1.0, t / 0.27)) ** 1.5),
            NO(seed + 1, 0.06, 'lowpass', 420, 160, 0.8, 0.8 * g), bubbles(seed + 2, 60, lambda r: 0.02 + 0.2 * r.random(), 1.0, 7.0, 0.3 * g), bloop(260 * hi, 520 * hi, 0.075, 0.42 * g, 0.12)]
def plop(seed, g, f):
    """something small goes in: a tick, the note of the hole it left closing, a few drops after"""
    return [NO(seed, 0.012, 'bandpass', 3200, 1800, 0.8, 0.8 * g), NO(seed + 1, 0.07, 'bandpass', 1500, 700, 0.9, 0.6 * g), bloop(f, f * 2.1, 0.085, 1.1 * g, 0.012),
            bubbles(seed + 2, 16, lambda r: 0.05 + 0.3 * r.random() ** 1.5, 0.8, 3.0, 0.35 * g)]
def crunch(seed, g, n):
    """rings of cereal giving way under a shoe: brittle cracks close together, their halves settling"""
    rng = random.Random(seed); out = [NO(seed + 1, 0.05, 'lowpass', 380, 140, 0.8, 0.7 * g)]
    for k in range(n):
        d = 0.085 * (k / n) ** 1.2 + rng.uniform(0.0, 0.012); a = g * rng.uniform(0.6, 1.0) * (1.0 - 0.45 * k / n); f = rng.uniform(1100, 2300)
        out += [NO(seed + 10 + k, rng.uniform(0.007, 0.016), 'bandpass', f * 1.9, f * 1.3, 1.1, 1.7 * a, d), struck(f, [(1.0, 1.0, 0.004), (1.83, 0.6, 0.0025)], 0.02, 0.5 * a, d, 0.0004)]
    return out + [NO(seed + 60, 0.09, 'highpass', 3600, 3000, 0.7, 0.16 * g, 0.05)]
KITCHEN = {
    'toy_plunge': lambda: plunge(8400, 0.46), 'toy_plunge__1': lambda: plunge(8410, 0.46, 0.92), 'toy_plunge__2': lambda: plunge(8420, 0.44, 1.08),
    'toy_wade': lambda: wade(8480, 0.34), 'toy_wade__1': lambda: wade(8484, 0.32, 1.12), 'toy_wade__2': lambda: wade(8488, 0.35, 0.9),
    'toy_plop': lambda: plop(8500, 0.5, 430), 'toy_plop__1': lambda: plop(8504, 0.46, 520), 'toy_plop__2': lambda: plop(8508, 0.52, 365),
    'toy_crunch': lambda: crunch(8520, 0.5, 7), 'toy_crunch__1': lambda: crunch(8600, 0.48, 6), 'toy_crunch__2': lambda: crunch(8680, 0.5, 8),
}
SOUNDS.update(KITCHEN)
# ---- stage 3's rhino (1.98.0, RhinoArt): two tons on soft pads. No hoof's clack: the ground takes the blow (a deep thump
# and the dull thud over it), the wide foot spreads (a slap with no edge), dry earth grinds under it a moment after ----
def tread(seed, g, hi=1.0):
    """a rhino's foot coming down at a run"""
    return [T('sine', 92 * hi, 46 * hi, 0.19, 0.75 * g), NO(seed, 0.17, 'lowpass', 900 * hi, 130, 0.8, 2.6 * g), NO(seed + 1, 0.075, 'bandpass', 620 * hi, 300, 0.9, 2.3 * g),
            swept(seed + 2, 0.17, 'bandpass', 0.8, lambda t: (1900 - 4600 * t) * hi, lambda t: 0.5 * g * min(1.0, t / 0.03) * math.exp(-t / 0.05), 0.012), T('sine', 64 * hi, 44, 0.12, 0.2 * g, 0.075)]
def snort(seed, g, hi=1.0, n=1):
    """breath driven out through wide nostrils that flap as it goes: a soft burst, its hiss at the start, the nose's hollow
    under it; n of them, each a little weaker"""
    out = []
    for k in range(n):
        a = g * 0.72 ** k; d = 0.34 * k; fl = 27.0 * hi * (1.0 + 0.12 * k)
        env = lambda t, a=a: a * min(1.0, t / 0.022) * math.exp(-t / 0.13) * min(1.0, (0.5 - t) / 0.06)
        fr = lambda t, fl=fl: 1.0 - 0.6 * (0.5 - 0.5 * math.cos(2 * math.pi * fl * t)) * min(1.0, t / 0.05)
        out += [swept(seed + 10 * k, 0.5, 'bandpass', 1.1, lambda t: (430 + 800 * math.exp(-t / 0.06)) * hi, lambda t, e=env, f=fr: 2.3 * e(t) * f(t), d),
                swept(seed + 10 * k + 1, 0.5, 'lowpass', 0.9, lambda t: 330 * hi, lambda t, e=env, f=fr: 3.0 * e(t) * f(t), d),
                swept(seed + 10 * k + 2, 0.3, 'highpass', 0.7, lambda t: 3000, lambda t, a=a: 0.13 * a * min(1.0, t / 0.01) * math.exp(-t / 0.05) * min(1.0, (0.3 - t) / 0.05), d)]
    return out
def topple(seed, g):
    """a rhino going down on its side: the shoulder, then the hips and the head, the breath knocked out of it, earth and small
    stones settling"""
    out = [T('sine', 78, 33, 0.55, 0.85 * g), NO(seed, 0.5, 'lowpass', 700, 80, 0.8, 3.2 * g), NO(seed + 1, 0.17, 'bandpass', 560, 220, 0.8, 2.6 * g),
           T('sine', 68, 36, 0.35, 0.5 * g, 0.17), NO(seed + 2, 0.3, 'lowpass', 620, 100, 0.8, 2.2 * g, 0.17), NO(seed + 3, 0.12, 'bandpass', 520, 240, 0.9, 1.5 * g, 0.31), T('sine', 80, 46, 0.18, 0.3 * g, 0.31),
           swept(seed + 4, 0.8, 'bandpass', 0.8, lambda t: 560 - 260 * t, lambda t: 1.0 * g * min(1.0, t / 0.1) * math.exp(-t / 0.24) * min(1.0, (0.8 - t) / 0.1), 0.1),
           swept(seed + 5, 0.9, 'bandpass', 0.6, lambda t: 2600 - 900 * t, lambda t: 0.28 * g * min(1.0, t / 0.12) * math.exp(-t / 0.3) * min(1.0, (0.9 - t) / 0.1), 0.05)]
    return out + crackle(seed + 6, 0.75, 34.0, 0.22 * g, 0.22, 2300.0)
RHINO = {
    'rhino_step': lambda: tread(8800, 0.3), 'rhino_step__1': lambda: tread(8810, 0.29, 1.09), 'rhino_step__2': lambda: tread(8820, 0.31, 0.93), 'rhino_step__3': lambda: tread(8830, 0.3, 1.03),
    'rhino_snort': lambda: snort(8840, 0.5), 'rhino_snort__1': lambda: snort(8870, 0.46, 1.1, 2), 'rhino_snort__2': lambda: snort(8900, 0.52, 0.92),
    'rhino_fall': lambda: topple(8940, 0.55),
}
SOUNDS.update(RHINO)
# ---- stage 3's zebra (1.99.0, ZebraArt), after the owner's two films (C-9): on the savanna its hoof is a dull thump more
# than a clack (measured in the film of it ridden at a walk: 35 % of each beat between 100 and 200 Hz, 14 % under that, the
# dry grit under the hoof 17 % above 2.2 kHz, little between); in the film of it grazing the grass tears at 3.5 to 6 kHz.
# Only on the laboratory's hard floor does the hoof ring. And a shot going into an animal, any of them (Blood, 1.99.0) ----
def hoof(seed, g, hi=1.0):
    """a zebra's hoof coming down on dry ground: the thump, the hollow of the hoof under it, grit ground against the earth"""
    return [T('sine', 178 * hi, 98 * hi, 0.085, 1.0 * g), T('sine', 112 * hi, 66 * hi, 0.11, 0.5 * g), NO(seed, 0.05, 'lowpass', 620 * hi, 180, 0.8, 1.9 * g),
            struck(1.0, [(270 * hi, 1.0, 0.018), (560 * hi, 0.4, 0.009), (1190 * hi, 0.16, 0.004)], 0.07, 0.4 * g, 0.0, 0.001),
            swept(seed + 1, 0.13, 'bandpass', 0.7, lambda t: (4600 - 9000 * t) * hi, lambda t: 0.62 * g * min(1.0, t / 0.008) * math.exp(-t / 0.028) * min(1.0, (0.13 - t) / 0.03), 0.006)] + crackle(seed + 2, 0.1, 95.0, 0.34 * g, 0.012, 3400.0)
def clop(seed, g, hi=1.0):
    """a hoof on a hard floor: the click, the horn's hollow ring, the floor under it"""
    return [NO(seed, 0.004, 'highpass', 3300, 2200, 0.7, 1.2 * g), struck(1.0, [(640 * hi, 1.0, 0.017), (1180 * hi, 0.8, 0.011), (1990 * hi, 0.42, 0.006), (3300 * hi, 0.2, 0.003)], 0.11, 0.85 * g, 0.0, 0.0006),
            T('sine', 215 * hi, 140 * hi, 0.055, 0.55 * g), NO(seed + 1, 0.03, 'bandpass', 1450 * hi, 850, 1.0, 0.7 * g)]
def crumple(seed, g):
    """a zebra going down on its side: shoulder and ribs, then the hips and the head, the legs knocking the ground, dry grass"""
    out = [T('sine', 98, 44, 0.42, 0.8 * g), NO(seed, 0.38, 'lowpass', 820, 100, 0.8, 2.9 * g), NO(seed + 1, 0.13, 'bandpass', 640, 260, 0.8, 2.2 * g),
           T('sine', 86, 46, 0.28, 0.45 * g, 0.13), NO(seed + 2, 0.24, 'lowpass', 700, 120, 0.8, 1.9 * g, 0.13), NO(seed + 3, 0.1, 'bandpass', 600, 270, 0.9, 1.3 * g, 0.25), T('sine', 104, 60, 0.14, 0.3 * g, 0.25),
           swept(seed + 4, 0.6, 'bandpass', 0.7, lambda t: 3600 - 1500 * t, lambda t: 0.4 * g * min(1.0, t / 0.07) * math.exp(-t / 0.2) * min(1.0, (0.6 - t) / 0.1), 0.04)]
    return out + hoof(seed + 10, 0.34 * g, 1.1)[:4] + [(d + w, l) for w, h in ((0.2, 1.05), (0.33, 0.9)) for d, l in hoof(seed + 20 + int(w * 100), 0.36 * g, h)[:4]] + crackle(seed + 6, 0.5, 46.0, 0.2 * g, 0.12, 3000.0)
def blow(seed, g, hi=1.0, n=1):
    """a zebra blowing through its lips and nostrils: softer and higher than a rhino's, the lips slapping at 23 Hz"""
    out = []
    for k in range(n):
        a = g * 0.66 ** k; d = 0.3 * k; fl = 23.0 * hi
        env = lambda t, a=a: a * min(1.0, t / 0.03) * math.exp(-max(0.0, t - 0.09) / 0.11) * min(1.0, (0.46 - t) / 0.08)
        lips = lambda t: 1.0 - 0.75 * (0.5 - 0.5 * math.cos(2 * math.pi * fl * t)) ** 0.7 * min(1.0, t / 0.05)
        out += [swept(seed + 10 * k, 0.46, 'bandpass', 0.9, lambda t: (900 + 900 * math.exp(-t / 0.07)) * hi, lambda t, e=env: 1.5 * e(t) * lips(t), d),
                swept(seed + 10 * k + 1, 0.46, 'bandpass', 1.2, lambda t: 460 * hi, lambda t, e=env: 1.9 * e(t) * lips(t), d),
                swept(seed + 10 * k + 2, 0.4, 'highpass', 0.7, lambda t: 3600, lambda t, a=a: 0.16 * a * min(1.0, t / 0.02) * math.exp(-t / 0.09) * min(1.0, (0.4 - t) / 0.06), d)]
    return out
def browse(seed, g, hi=1.0):
    """grass torn off: the lips gathering it, the tear (two pulls), stalks snapping, then a grinding of teeth"""
    rng = random.Random(seed); rag = [rng.uniform(0.25, 1.0) for _ in range(64)]
    def rough(t): u = t * 85.0; k = min(int(u), 62); return rag[k] + (rag[k + 1] - rag[k]) * (u - k)
    pull = lambda t: math.exp(-((t - 0.09) / 0.04) ** 2) + 0.8 * math.exp(-((t - 0.21) / 0.035) ** 2)
    return [swept(seed + 1, 0.34, 'bandpass', 0.8, lambda t: (3300 + 5200 * t) * hi, lambda t: 1.0 * g * pull(t) * rough(t)), swept(seed + 2, 0.34, 'bandpass', 1.0, lambda t: 1250 * hi, lambda t: 0.4 * g * pull(t) * rough(t + 0.2)),
            NO(seed + 3, 0.09, 'bandpass', 420 * hi, 260, 1.0, 0.7 * g, 0.42), swept(seed + 4, 0.12, 'bandpass', 0.9, lambda t: 2100 * hi, lambda t: 0.3 * g * math.sin(math.pi * min(1.0, t / 0.12)) * rough(t), 0.41)] + crackle(seed + 5, 0.22, 60.0, 0.5 * g, 0.05, 3800.0)
def flesh(seed, g, hi=1.0, n=22):
    """a shot into an animal: the slap on its hide, the dull thump of the big body behind it, the wet of it, drops flung off"""
    rng = random.Random(seed); rag = [rng.uniform(0.2, 1.0) for _ in range(40)]
    def rough(t): u = t * 110.0; k = min(int(u), 38); return rag[k] + (rag[k + 1] - rag[k]) * (u - k)
    return [NO(seed + 1, 0.008, 'highpass', 2500 * hi, 1500, 0.7, 1.0 * g), NO(seed + 2, 0.055, 'bandpass', 1200 * hi, 480, 0.9, 3.4 * g), T('sine', 182 * hi, 56 * hi, 0.11, 0.85 * g), NO(seed + 3, 0.075, 'lowpass', 430 * hi, 120, 0.8, 1.7 * g),
            swept(seed + 4, 0.22, 'bandpass', 2.4, lambda t: (400 + 950 * math.exp(-t / 0.045)) * hi, lambda t: 4.6 * g * min(1.0, t / 0.006) * math.exp(-t / 0.055) * rough(t) * min(1.0, (0.22 - t) / 0.04), 0.006),
            bubbles(seed + 5, n, lambda r: 0.02 + 0.2 * r.random() ** 1.5, 0.9, 3.4, 0.55 * g)]
ZEBRA = {
    'zebra_step': lambda: hoof(9000, 0.3), 'zebra_step__1': lambda: hoof(9010, 0.29, 1.08), 'zebra_step__2': lambda: hoof(9020, 0.31, 0.93), 'zebra_step__3': lambda: hoof(9030, 0.29, 1.14),
    'zebra_clop': lambda: clop(9040, 0.3), 'zebra_clop__1': lambda: clop(9044, 0.28, 1.07), 'zebra_clop__2': lambda: clop(9048, 0.31, 0.94), 'zebra_clop__3': lambda: clop(9052, 0.29, 1.13),
    'zebra_fall': lambda: crumple(9060, 0.5),
    'zebra_blow': lambda: blow(9120, 0.34), 'zebra_blow__1': lambda: blow(9150, 0.31, 1.1, 2), 'zebra_blow__2': lambda: blow(9180, 0.35, 0.92),
    'zebra_browse': lambda: browse(9200, 0.3), 'zebra_browse__1': lambda: browse(9210, 0.28, 1.08), 'zebra_browse__2': lambda: browse(9220, 0.31, 0.93),
    'beast_hit': lambda: flesh(9240, 0.56), 'beast_hit__1': lambda: flesh(9250, 0.54, 1.1), 'beast_hit__2': lambda: flesh(9260, 0.58, 0.9, 28), 'beast_hit__3': lambda: flesh(9270, 0.55, 1.03, 16),
}
SOUNDS.update(ZEBRA)
# ---- stage 5-1's ten kinds (1.101.0, KitchenFoes: from the Velcro fruit to the pressure cooker king; seeds 9300-9999 and 10000-10399, each sound's noise
# its own). The kitchen's things, each by what it is made of: hard plastic, sugar, crockery, pressed steel, eggshell, jelly, ice, thin glass
def sung(dur, f, a, parts=((1.0, 1.0),), d=0.0):
    """a tone whose pitch f(t) and loudness a(t) follow the time, with overtones (ratio, loudness)"""
    n = int(dur * SR); out = [0.0] * n; ph = 0.0
    for i in range(n):
        t = i / SR; ph += f(t) / SR; x = 2 * math.pi * ph
        out[i] = a(t) * sum(g * math.sin(r * x) for r, g in parts)
    return d, out
def fade(dur, a, d, hold=0.0, end=0.03):
    """a loudness: up in a s, held, dying away (to a third in d s), let go at the end without a click"""
    return lambda t: min(1.0, t / a) * math.exp(-max(0.0, t - a - hold) / d) * min(1.0, max(0.0, dur - t) / end)
def voice(dur, f, a, vowel, d=0.0, roll=0.8, top=5200.0):
    """a toy's voice: a buzz at f(t) (its overtones falling off by roll) shaped by the mouth: vowel(t) gives the resonances (Hz, width, loudness)"""
    n = int(dur * SR); out = [0.0] * n; ph = 0.0; w = []
    for i in range(n):
        t = i / SR
        if i % 64 == 0:
            f0 = f(t); V = vowel(t); w = []
            for h in range(1, min(40, int(top / f0)) + 1): w.append((h, sum(g / (1.0 + ((h * f0 - F) / B) ** 2) for F, B, g in V) / h ** roll))
        ph += f0 / SR; x = 2 * math.pi * ph; out[i] = a(t) * sum(g * math.sin(h * x) for h, g in w)
    return d, out
def knock(seed, g, modes, click=(0.005, 4500.0, 3000.0, 0.4), d=0.0, dur=0.0):
    """something struck: its click (how long, from and to Hz, how loud) and its modes (Hz, loudness, ring time)"""
    return [NO(seed, click[0], 'highpass', click[1], click[2], 0.8, click[3] * g, d), struck(1.0, [m for m in modes if m[0] < SR * 0.45], dur or min(1.6, 0.03 + 6.0 * max(m[2] for m in modes)), 0.4 * g, d, 0.0005)]
STUFFS = {   # what each stuff rings at when it is struck (Hz, loudness, ring time)
    'plastic': [(640.0, 1.0, 0.02), (1380.0, 0.7, 0.013), (2450.0, 0.45, 0.008), (3700.0, 0.25, 0.005)],
    'wood': [(390.0, 1.0, 0.028), (980.0, 0.6, 0.016), (1870.0, 0.35, 0.009), (2900.0, 0.18, 0.005)],
    'sugar': [(3300.0, 1.0, 0.009), (5100.0, 0.6, 0.006), (7400.0, 0.35, 0.004), (1150.0, 0.5, 0.01)],
    'china': [(1750.0, 1.0, 0.05), (2900.0, 0.7, 0.034), (4650.0, 0.45, 0.02), (6300.0, 0.3, 0.012), (620.0, 0.35, 0.018)],
    'metal': [(430.0, 0.8, 0.13), (690.0, 0.75, 0.1), (1120.0, 0.7, 0.075), (1810.0, 0.5, 0.05), (2740.0, 0.35, 0.03), (3900.0, 0.22, 0.02)],
    'shell': [(1050.0, 1.0, 0.009), (2350.0, 0.7, 0.006), (3900.0, 0.45, 0.004), (480.0, 0.4, 0.014)],
    'ice': [(2900.0, 1.0, 0.012), (4700.0, 0.7, 0.008), (7100.0, 0.4, 0.005), (760.0, 0.6, 0.014)],
    'glass': [(2150.0, 1.0, 0.1), (3620.0, 0.6, 0.065), (5900.0, 0.4, 0.035), (8200.0, 0.2, 0.018)],
    'magnet': [(760.0, 1.0, 0.018), (1690.0, 0.65, 0.011), (2980.0, 0.4, 0.007), (3600.0, 0.35, 0.02)],
}
def of(stuff, hi=1.0, g=1.0, ring=1.0): return [(f * hi, a * g, tau * ring) for f, a, tau in STUFFS[stuff]]
def jolt(seed, g, stuff, hi=1.0):
    """a shot on one of them (toy_k_hit_*): heard at every hit, so short and not loud; three takes, struck elsewhere (hi)"""
    if stuff == 'jelly':   # (no click: it gives, and quivers)
        return [sung(0.2, lambda t: (105 + 120 * math.exp(-t / 0.02)) * hi * (1.0 + 0.09 * math.sin(2 * math.pi * 34 * t)), fade(0.2, 0.003, 0.05), ((1.0, 0.7 * g), (2.0, 0.18 * g))),
                NO(seed, 0.05, 'bandpass', 760 * hi, 330, 1.0, 1.0 * g), NO(seed + 1, 0.018, 'bandpass', 1900 * hi, 1200, 1.0, 0.35 * g)]
    if stuff == 'cloth':   # (a muffled pat, the hooks and loops brushing)
        return [NO(seed, 0.06, 'lowpass', 900 * hi, 200, 0.8, 1.3 * g), T('sine', 170 * hi, 95, 0.05, 0.4 * g), NO(seed + 1, 0.05, 'bandpass', 2600 * hi, 2000, 0.8, 0.3 * g, 0.006)] + crackle(seed + 2, 0.06, 160.0, 0.3 * g, 0.004, 3000.0)
    out = knock(seed, g, of(stuff, hi), {'glass': (0.003, 7000.0, 5200.0, 0.3), 'metal': (0.006, 5200.0, 3600.0, 0.4), 'wood': (0.006, 2600.0, 1800.0, 0.5), 'sugar': (0.004, 6000.0, 4500.0, 0.6),
                                           'ice': (0.007, 5600.0, 4200.0, 0.7)}.get(stuff, (0.005, 4200.0, 2900.0, 0.42)), 0.0, {'metal': 0.5, 'glass': 0.45}.get(stuff, 0.0))
    if stuff == 'plastic': out.append(T('sine', 300 * hi, 180 * hi, 0.03, 0.2 * g))
    elif stuff == 'sugar': out += crackle(seed + 1, 0.07, 90.0, 0.35 * g, 0.006, 5200.0)
    elif stuff == 'shell': out += crackle(seed + 1, 0.06, 110.0, 0.4 * g, 0.003, 3300.0)
    elif stuff == 'ice': out += crackle(seed + 1, 0.09, 90.0, 0.45 * g, 0.004, 5600.0)
    elif stuff == 'glass': out.append(bloop(330 * hi, 560 * hi, 0.07, 0.16 * g, 0.012))   # (what is in it stirs)
    elif stuff == 'magnet': out.append(knock(seed + 1, 0.35 * g, [(3600.0 * hi, 1.0, 0.03), (5400.0 * hi, 0.5, 0.016)], (0.003, 6000.0, 5000.0, 0.3), 0.011)[1])
    elif stuff == 'metal': out.append(T('sine', 120 * hi, 80, 0.05, 0.25 * g))
    return out
def pieces(seed, stuff, n, first, last, g, lo=0.8, hi=1.5, ring=1.0, bounce=True):
    """n bits of it coming down between first and last s, fewer and quieter as it goes, each hitting twice as it bounces"""
    rng = random.Random(seed); out = []
    for k in range(n):
        d = first + (last - first) * rng.random() ** 1.5; a = g * rng.uniform(0.35, 1.0) * (1.0 - 0.65 * (d - first) / max(last - first, 0.01)); h = lo * (hi / lo) ** rng.random()
        out.append(knock(0, a, of(stuff, h, 1.0, ring))[1]); out[-1] = (d, out[-1][1])
        if bounce: gap = rng.uniform(0.05, 0.11); out.append((d + gap, [v * 0.42 for v in out[-1][1]]))
    return out
def rush(seed, dur, f0, f1, g, peak=0.45, q=0.9, d=0.0, hiss=0.25):
    """a big thing swung or thrown: the air torn, loudest at peak (a share of dur), a hiss over it"""
    v = lambda t: math.sin(math.pi * min(1.0, (t / dur) ** (math.log(0.5) / math.log(peak)))) ** 1.6
    return [swept(seed, dur, 'bandpass', q, lambda t: f0 + (f1 - f0) * v(t), lambda t: g * v(t), d), swept(seed + 1, dur, 'highpass', 0.7, lambda t: 2.6 * (f0 + (f1 - f0) * v(t)), lambda t: hiss * g * v(t) ** 2, d)]
def steam(seed, dur, g, rise=0.02, fall=0.5, f=2300.0, d=0.0, flut=0.0):
    """steam let out: a wide hiss, its body lower, dying away (fall) and fluttering (flut a second)"""
    e = fade(dur, rise, fall, 0.0, min(0.12, dur * 0.3)); w = (lambda t: 1.0 - 0.35 * (0.5 - 0.5 * math.cos(2 * math.pi * flut * t))) if flut else (lambda t: 1.0)
    return [swept(seed, dur, 'bandpass', 0.55, lambda t: f * (0.75 + 0.45 * e(t)), lambda t: 1.5 * g * e(t) * w(t), d), swept(seed + 1, dur, 'highpass', 0.7, lambda t: 5200.0, lambda t: 0.55 * g * e(t) * w(t), d),
            swept(seed + 2, dur, 'lowpass', 0.8, lambda t: 620.0, lambda t: 0.9 * g * e(t) * w(t), d)]
def sizzle(seed, g, dur=0.45, wet=1.0):
    """water, or an egg, on hot iron: it spits (bubbles bursting by the hundred), the hiss under them dying away"""
    return [swept(seed, dur, 'highpass', 0.7, lambda t: 3600 + 900 * math.exp(-t / 0.1), lambda t: 0.5 * g * min(1.0, t / 0.012) * math.exp(-t / (0.35 * dur)) * min(1.0, (dur - t) / 0.06)),
            swept(seed + 1, dur, 'bandpass', 0.9, lambda t: 1700.0, lambda t: 0.32 * g * wet * min(1.0, t / 0.01) * math.exp(-t / (0.25 * dur)) * min(1.0, (dur - t) / 0.06))] + crackle(seed + 2, dur * 0.95, 120.0, 0.42 * g, 0.0, 3000.0)
def splat(seed, g, hi=1.0, n=26):
    """something wet and soft thrown flat: the slap, the squelch under it, bits of it falling back"""
    return [NO(seed, 0.028, 'bandpass', 2100 * hi, 1100 * hi, 0.8, 1.7 * g), NO(seed + 1, 0.11, 'lowpass', 900 * hi, 180, 0.8, 1.9 * g), T('sine', 210 * hi, 72, 0.09, 0.5 * g),
            swept(seed + 2, 0.2, 'bandpass', 1.3, lambda t: (900 - 2200 * t) * hi, lambda t: 0.7 * g * math.exp(-t / 0.05) * (0.6 + 0.4 * math.sin(2 * math.pi * 46 * t)) * min(1.0, (0.2 - t) / 0.04), 0.02),
            bubbles(seed + 3, n, lambda r: 0.03 + r.expovariate(1 / 0.05), 1.0, 4.5, 0.24 * g)]
def drops(seed, g, at, hi=1.0):
    """drops falling on something wet: each a tick and the bubble it lets go ringing up"""
    out = []
    for k, (d, a, f) in enumerate(at): out += [NO(seed + k, 0.006, 'highpass', 3800, 3000, 0.8, 0.5 * g * a, d), bloop(f * hi, f * 1.9 * hi, 0.05, 0.75 * g * a, d + 0.004)]
    return out
def bonk(seed, g, hi=1.0):
    """a toy's head or belly run into you: hollow, round, no edge to it"""
    return [T('sine', 330 * hi, 175 * hi, 0.11, 0.75 * g), struck(1.0, [(410 * hi, 1.0, 0.03), (905 * hi, 0.5, 0.016), (1650 * hi, 0.22, 0.008)], 0.16, 0.45 * g, 0.0, 0.001), NO(seed, 0.02, 'bandpass', 1500 * hi, 800, 0.9, 0.8 * g),
            NO(seed + 1, 0.07, 'lowpass', 520, 140, 0.8, 0.8 * g)]
def boing(seed, g, f0, f1, dur, rate=26.0):
    """rubber let go: its note jumping up and sinking back, trembling as it settles"""
    return [sung(dur, lambda t: (f1 + (f0 - f1) * math.exp(-t / (0.22 * dur))) * (1.0 + 0.07 * math.exp(-t / (0.5 * dur)) * math.sin(2 * math.pi * rate * t)), fade(dur, 0.004, 0.35 * dur), ((1.0, 0.55 * g), (2.0, 0.16 * g), (3.0, 0.07 * g))),
            NO(seed, 0.015, 'bandpass', 1400, 800, 1.0, 0.5 * g)]
def velcro(seed, dur, g, f0, f1, rate, rise=True):
    """hooks and loops let go of each other: a tear made of hundreds of little snaps (rate a second), faster and higher as it goes"""
    rng = random.Random(seed + 1); s = [rng.random() ** 2 for _ in range(int(dur * rate) + 3)]
    def amp(t): x = t * rate; i = int(x); return g * (0.15 + 0.85 * s[i] * (1.0 - (x - i)) ** 1.5) * ((0.45 + 0.55 * t / dur) if rise else math.exp(-t / (0.4 * dur))) * min(1.0, t / 0.004, (dur - t) / 0.012)
    return [swept(seed, dur, 'bandpass', 0.55, lambda t: f0 + (f1 - f0) * t / dur, lambda t: 1.6 * amp(t)), swept(seed + 2, dur, 'highpass', 0.7, lambda t: 5000.0, lambda t: 0.45 * amp(t))]
def squawk(seed, g, f, dur, bend=0.8):
    """a toy penguin's squeaker: a reed in a rubber beak"""
    return [voice(dur, lambda t: f * (1.0 + 0.16 * math.exp(-t / 0.02) - (1.0 - bend) * (t / dur) ** 2) * (1.0 + 0.02 * math.sin(2 * math.pi * 38 * t)), fade(dur, 0.006, 0.6 * dur, 0.3 * dur), lambda t: [(980.0, 240.0, 1.0), (2300.0, 300.0, 0.7), (3700.0, 500.0, 0.35)], 0.0, 0.35, 7000.0),
            NO(seed, dur * 0.7, 'bandpass', 2600, 2000, 1.2, 0.18 * g)] if g == 1.0 else [(d, [v * g for v in s]) for d, s in squawk(seed, 1.0, f, dur, bend)]
def sneeze(seed, g):
    """"에… 취!": the breath drawn in, up and up, and the whole of it let go"""
    e = lambda t: [(560.0, 130.0, 1.0), (1900.0, 220.0, 0.55), (2700.0, 300.0, 0.3)]; u = lambda t: [(340.0 + 160.0 * t / 0.24, 110.0, 1.0), (2100.0 - 1000.0 * t / 0.24, 260.0, 0.45), (2900.0, 400.0, 0.2)]
    return [voice(0.24, lambda t: 300.0 + 230.0 * (t / 0.24) ** 1.5, lambda t: 0.3 * g * min(1.0, t / 0.05) * min(1.0, (0.24 - t) / 0.03), e), swept(seed, 0.26, 'bandpass', 1.2, lambda t: 1300 + 3800 * t, lambda t: 0.3 * g * min(1.0, t / 0.12) * min(1.0, (0.26 - t) / 0.02)),
            NO(seed + 1, 0.05, 'highpass', 3200, 2400, 0.7, 2.3 * g, 0.29), swept(seed + 2, 0.34, 'bandpass', 0.6, lambda t: 3600 * math.exp(-t / 0.12) + 700, lambda t: 1.9 * g * min(1.0, t / 0.006) * math.exp(-t / 0.075) * min(1.0, (0.34 - t) / 0.05), 0.3),
            voice(0.26, lambda t: 500.0 * math.exp(-t / 0.2) + 90.0, lambda t: 0.5 * g * min(1.0, t / 0.01) * math.exp(-t / 0.09) * min(1.0, (0.26 - t) / 0.05), u, 0.31), T('sine', 170, 70, 0.1, 0.5 * g, 0.295)]
def sniff(seed, g, d=0.0, dur=0.17):
    """a nose taking it in"""
    return [swept(seed, dur, 'bandpass', 1.6, lambda t: 1300 + 1900 * t / dur, lambda t: 1.2 * g * math.sin(math.pi * min(1.0, t / dur)) ** 0.8 * (0.8 + 0.2 * math.sin(2 * math.pi * 55 * t)), d), swept(seed + 1, dur, 'highpass', 0.8, lambda t: 4200.0, lambda t: 0.3 * g * (t / dur) * min(1.0, (dur - t) / 0.02), d)]
def huh(seed, g, f, d, dur=0.17):
    """one 'huh' of a big laugh out of a steel pot: the breath, the voice, the pot ringing with it"""
    return [NO(seed, 0.05, 'bandpass', 1100, 700, 0.8, 0.9 * g, d), voice(dur, lambda t: f * (1.12 - 0.3 * t / dur), lambda t: 1.15 * g * min(1.0, t / 0.02) * math.exp(-t / 0.09) * min(1.0, (dur - t) / 0.04), lambda t: [(620.0, 130.0, 1.0), (1060.0, 170.0, 0.6), (2450.0, 300.0, 0.2)], d + 0.022, 0.7),
            struck(1.0, [(212.0, 1.0, 0.09), (345.0, 0.6, 0.07), (690.0, 0.3, 0.05)], 0.3, 0.2 * g, d + 0.02, 0.006)]
POT = [(168.0, 0.9, 0.34), (271.0, 0.8, 0.28), (433.0, 0.7, 0.22), (702.0, 0.55, 0.15), (1140.0, 0.4, 0.1), (1835.0, 0.3, 0.06), (2900.0, 0.2, 0.035)]   # the king: a big steel pot
LID = [(395.0, 0.9, 0.5), (613.0, 0.7, 0.42), (988.0, 0.6, 0.32), (1494.0, 0.45, 0.22), (2230.0, 0.35, 0.14), (3310.0, 0.25, 0.08), (4700.0, 0.15, 0.05)]   # his lid: it rings longer
PAN = [(296.0, 0.9, 0.42), (508.0, 0.75, 0.34), (871.0, 0.65, 0.25), (1333.0, 0.45, 0.17), (1985.0, 0.3, 0.1), (2890.0, 0.2, 0.06), (4100.0, 0.12, 0.035)]   # an iron frying pan
def thud(seed, g, f0, f1, dur, low=700.0):
    """the weight of it on the counter: felt more than heard"""
    return [T('sine', f0, f1, dur, 0.95 * g), NO(seed, dur * 0.7, 'lowpass', low, 90, 0.8, 1.7 * g)]
def creep(seed, g, dur, r0, r1, f0, f1):
    """ice growing: its crackle quicker and quicker (r0 -> r1 a second), higher as it goes"""
    rng = random.Random(seed); out = []; t = 0.0; k = 0
    while True:
        t += rng.expovariate(r0 * (r1 / r0) ** min(1.0, t / dur))
        if t >= dur: return out
        f = f0 * (f1 / f0) ** (t / dur) * rng.uniform(0.8, 1.25); a = g * rng.uniform(0.3, 1.0) * (0.4 + 0.6 * t / dur)
        out.append(struck(f, [(1.0, 1.0, 0.006), (1.63, 0.5, 0.004)], 0.03, 0.4 * a, t, 0.0004)); k += 1
        if k % 3 == 0: out.append(NO(seed + k // 3, 0.004, 'highpass', 6000, 5000, 0.8, 0.5 * a, t))
def warble(dur, f0, f1, rate, depth, g, d=0.0, rise=0.05, parts=((1.0, 1.0), (2.0, 0.3), (3.0, 0.1))):
    """a flying saucer's hum: a tone sliding f0 -> f1 that wavers"""
    return sung(dur, lambda t: f0 * (f1 / f0) ** (t / dur) * (1.0 + depth * math.sin(2 * math.pi * rate * t)), lambda t: g * min(1.0, t / rise, (dur - t) / 0.12), parts, d)
def marimba(m, g, d=0.0, ring=1.0):
    """a wooden bar with a tube under it: its note and the fourth and tenth over it"""
    return struck(NOTE(m), [(1.0, 1.0, 0.16 * ring), (3.93, 0.3, 0.04 * ring), (9.6, 0.1, 0.012)], 0.7 * ring, 0.5 * g, d, 0.001)
def takes(name, make, *hows):
    """a sound in several takes: name, name__1, name__2..."""
    return {name if k == 0 else '%s__%d' % (name, k): (lambda h=h: make(*h)) for k, h in enumerate(hows)}
KITCHEN_FOES = {}
for _k, _s in enumerate(['plastic', 'wood', 'sugar', 'china', 'metal', 'shell', 'jelly', 'ice', 'glass', 'magnet', 'cloth']):   # every hit: a knock of what it is made of
    KITCHEN_FOES.update(takes('toy_k_hit_' + _s, jolt, *[(10000 + 10 * _k + 3 * _j, {'metal': 0.62, 'china': 0.8, 'glass': 0.7, 'jelly': 0.56, 'cloth': 0.62, 'sugar': 0.85, 'ice': 0.8, 'shell': 1.0}.get(_s, 0.95), _s, _h) for _j, _h in enumerate((1.0, 0.92, 1.09))]))
KITCHEN_FOES.update({**takes('toy_k_whoosh', rush, (10120, 0.34, 260, 1250, 1.2), (10122, 0.31, 300, 1400, 1.15), (10124, 0.37, 240, 1120, 1.25)),
    **takes('toy_k_bonk', bonk, (10130, 0.75), (10132, 0.75, 0.9), (10134, 0.72, 1.12)), **takes('toy_k_boing', boing, (10140, 0.7, 520, 190, 0.34), (10142, 0.7, 470, 175, 0.38, 22.0)),
    **takes('toy_k_sizzle', sizzle, (10150, 0.62), (10160, 0.6, 0.5), (10170, 0.62, 0.4)), **takes('toy_k_splat', splat, (10180, 0.8), (10186, 0.78, 1.12), (10192, 0.82, 0.9)),
    **takes('toy_k_drip', drops, (10200, 0.5, ((0.0, 1.0, 720), (0.09, 0.6, 930))), (10204, 0.5, ((0.0, 0.9, 850), (0.07, 0.7, 640), (0.16, 0.4, 1050))), (10208, 0.5, ((0.0, 1.0, 610), (0.12, 0.5, 880)))),
    # a toy blown up from inside, or an arm drawn back: rubber stretching, air going in; tight at the end
    'toy_k_swell': lambda: [sung(0.95, lambda t: 170 * 3.1 ** (t / 0.95) * (1.0 + 0.03 * math.sin(2 * math.pi * (9 + 14 * t) * t)), lambda t: 0.34 * (0.25 + 0.75 * t / 0.95) * min(1.0, t / 0.05, (0.95 - t) / 0.03), ((1.0, 1.0), (2.0, 0.35), (3.0, 0.15))),
                            swept(10210, 0.95, 'bandpass', 1.0, lambda t: 700 + 1500 * t, lambda t: 0.5 * (0.2 + 0.8 * t / 0.95) * min(1.0, t / 0.06, (0.95 - t) / 0.03))] + creak(26, 95, 0.9, 0.2, 0.03, ((720.0, 1.0, 0.004), (1650.0, 0.5, 0.002))),
    # let go of from above: its weight, and what it is made of rattling in it
    'toy_k_drop': lambda: thud(10220, 0.6, 120, 58, 0.16) + knock(10222, 0.7, of('plastic', 0.7)) + knock(10223, 0.35, of('plastic', 0.9), d=0.1) + knock(10224, 0.2, of('plastic', 1.0), d=0.17),
    'toy_k_achoo': lambda: sneeze(10230, 0.62), 'toy_k_sniff': lambda: sniff(10236, 0.5) + sniff(10238, 0.62, 0.22, 0.2),
    # ---- 1 the Velcro fruit ----
    **takes('toy_k_hop', lambda s, h: [T('sine', 250 * h, 470 * h, 0.05, 0.3), NO(s, 0.03, 'lowpass', 900, 260, 0.8, 0.8), NO(s + 1, 0.02, 'bandpass', 2300, 1700, 0.9, 0.16)], (10390, 1.0), (10302, 1.13), (10340, 0.89)),
    # wound up to ram: a rubber toy squeezed
    'toy_k_squeak': lambda: [voice(0.24, lambda t: 720 + 760 * math.sin(math.pi * min(1.0, t / 0.26)) ** 1.4, fade(0.24, 0.01, 0.2, 0.1, 0.05), lambda t: [(1500.0, 420.0, 0.34), (3100.0, 500.0, 0.17)], 0.0, 0.5, 8000.0), NO(10246, 0.2, 'highpass', 4200, 3600, 0.8, 0.09)],
    'toy_k_rip': lambda: velcro(10250, 0.36, 1.0, 1700, 3900, 420.0) + [T('sine', 260, 130, 0.05, 0.4, 0.345), NO(10253, 0.02, 'bandpass', 1500, 900, 0.9, 0.9, 0.345)],
    # its halves pressed together again: the clap of them, the hooks taking hold
    'toy_k_stick': lambda: bonk(10256, 0.6, 1.15) + velcro(10260, 0.13, 0.75, 3600, 2200, 520.0, False),
    **takes('toy_k_slice', lambda s, h: [swept(s, 0.1, 'highpass', 0.8, lambda t: 2200 + 42000 * t, lambda t: 1.1 * min(1.0, t / 0.02) * math.exp(-max(0.0, t - 0.05) / 0.015) * min(1.0, (0.1 - t) / 0.01)), NO(s + 1, 0.05, 'bandpass', 1700 * h, 900, 0.9, 1.4, 0.075),
        bubbles(s + 2, 40, lambda r: 0.08 + r.expovariate(1 / 0.05), 0.8, 3.5, 0.2)] + knock(s + 3, 0.6, of('wood', 0.75 * h), d=0.2) + knock(s + 4, 0.42, of('wood', 0.86 * h), d=0.27) + [NO(s + 5, 0.05, 'lowpass', 600, 180, 0.8, 0.8, 0.2)], (10264, 1.0), (10272, 1.1)),
    # ---- 2 the candy dispenser ----
    **takes('toy_k_candy_load', lambda s, h: knock(s, 0.75, of('sugar', 0.8 * h)) + knock(s + 1, 0.55, of('plastic', 1.2 * h), d=0.018) + knock(s + 2, 0.25, of('sugar', 0.9 * h), d=0.06), (10280, 1.0), (10284, 1.12), (10288, 0.93)),
    # its head tips back on its spring to fire: a ratchet of four teeth, the catch
    'toy_k_candy_cock': lambda: [x for k in range(4) for x in knock(10292 + k, 0.45 + 0.1 * k, of('plastic', 1.25 + 0.08 * k), d=0.055 * k)] + knock(10297, 0.95, of('plastic', 0.85), d=0.25) + [T('sine', 640, 820, 0.2, 0.14, 0.26)],
    **takes('toy_k_candy', lambda s, h: [T('sine', 720 * h, 260 * h, 0.055, 0.85), NO(s, 0.012, 'bandpass', 2600 * h, 1500, 1.0, 1.1), NO(s + 1, 0.07, 'highpass', 3600, 2600, 0.7, 0.18, 0.006), struck(1.0, [(1450.0 * h, 1.0, 0.012), (2900.0 * h, 0.4, 0.006)], 0.06, 0.22, 0.004, 0.0006)],
        (9300, 1.0), (9302, 1.08), (9304, 0.93)),
    # its tube splits and what was in it goes all over
    **takes('toy_k_candy_break', lambda s, h: knock(s, 1.6, of('plastic', 0.8 * h), (0.02, 3000.0, 2000.0, 1.4)) + knock(s + 1, 1.0, of('plastic', 1.3 * h), (0.012, 4200.0, 3000.0, 0.9), 0.03) + thud(s + 2, 0.5, 150, 80, 0.12) + pieces(s + 3, 'sugar', 26, 0.08, 0.95, 0.5, 0.7, 1.15)
        + pieces(s + 4, 'plastic', 5, 0.15, 0.6, 0.5, 0.8, 1.4), (9310, 1.0), (9316, 1.1)),
    # ---- 3 the letters ----
    # a magnet pulled off a steel door, and one snapping on
    **takes('toy_k_magnet_off', lambda s, h: [NO(s, 0.006, 'highpass', 4600, 3600, 0.8, 0.6), T('sine', 300 * h, 760 * h, 0.05, 0.4, 0.004), struck(1.0, [(188.0, 0.8, 0.12), (347.0, 0.5, 0.08), (820.0, 0.3, 0.03)], 0.4, 0.3, 0.0, 0.002)], (9322, 1.0), (9324, 1.12)),
    'toy_k_magnet_on': lambda: knock(9326, 1.15, of('magnet'), (0.006, 5000.0, 3600.0, 0.9)) + [struck(1.0, [(NOTE(67), 1.0, 0.11), (NOTE(67) * 2.76, 0.35, 0.05), (NOTE(67) * 5.4, 0.15, 0.02)], 0.5, 0.42, 0.002, 0.001), T('sine', 140, 88, 0.07, 0.35)],
    # three of them called to make a word: three notes climbing over a hum; and what they do together, a chord (its pitch the word's: LivingFx.sfx)
    'toy_k_word_call': lambda: [marimba(m, 0.7, d) for m, d in ((67, 0.0), (72, 0.13), (76, 0.26))] + [sung(0.75, lambda t: 98.0 * (1.0 + 0.004 * math.sin(2 * math.pi * 6 * t)), lambda t: 0.16 * min(1.0, t / 0.3) * min(1.0, (0.75 - t) / 0.25), ((1.0, 1.0), (2.0, 0.6), (3.0, 0.35), (4.0, 0.2)))],
    'toy_k_word': lambda: [marimba(m, 0.62, 0.012 * i, 1.6) for i, m in enumerate((60, 67, 72, 76))] + [H('sawtooth', NOTE(m), NOTE(m), 0.75, 0.085, 0.0, 0.05, 0.4) for m in (48, 60, 67)] + [H('sine', NOTE(m), NOTE(m), 0.8, 0.1, 0.0, 0.04, 0.45) for m in (72, 76, 79)] + [NO(9330, 0.3, 'highpass', 5200, 4000, 0.7, 0.16)],
    'toy_k_fireball': lambda: [swept(9332, 0.55, 'lowpass', 0.8, lambda t: 380 + 1900 * math.sin(math.pi * min(1.0, t / 0.5)) ** 0.7, lambda t: 1.5 * min(1.0, t / 0.03) * math.exp(-t / 0.17) * (0.85 + 0.15 * math.sin(2 * math.pi * 27 * t)) * min(1.0, (0.55 - t) / 0.08)), T('sine', 125, 52, 0.3, 0.75)]
        + rush(9334, 0.45, 500, 1700, 0.5, 0.35) + crackle(9336, 0.45, 50.0, 0.25, 0.05, 2600.0),
    # a fire hose of a word: the valve, the water under pressure for as long as it plays on you (1.35 s)
    'toy_k_jet': lambda: [NO(9340, 0.06, 'bandpass', 1500, 2600, 0.8, 1.6), swept(9341, 1.5, 'bandpass', 0.55, lambda t: 1900 + 260 * math.sin(t * 41.0), lambda t: 1.0 * min(1.0, t / 0.05, (1.5 - t) / 0.2) * (0.85 + 0.15 * math.sin(2 * math.pi * 31 * t))),
        swept(9342, 1.5, 'highpass', 0.7, lambda t: 4600.0, lambda t: 0.4 * min(1.0, t / 0.05, (1.5 - t) / 0.2)), swept(9343, 1.5, 'lowpass', 0.9, lambda t: 330.0, lambda t: 1.0 * min(1.0, t / 0.05, (1.5 - t) / 0.2)), bubbles(9344, 190, lambda r: 0.05 + 1.3 * r.random(), 1.2, 6.0, 0.13)],
    # three letters as tall as you, down on the floor together
    'toy_k_slam': lambda: thud(9350, 1.25, 84, 32, 0.55, 900.0) + knock(9352, 1.7, [(210.0, 1.0, 0.07), (486.0, 0.7, 0.045), (960.0, 0.45, 0.025), (1900.0, 0.25, 0.012)], (0.012, 2600.0, 1500.0, 1.2)) + knock(9353, 0.8, of('plastic', 0.55), d=0.045) + knock(9354, 0.55, of('plastic', 0.7), d=0.12)
        + knock(9355, 0.35, of('plastic', 0.8), d=0.21) + pieces(9356, 'metal', 7, 0.1, 0.6, 0.13, 1.4, 2.8, 0.5),
    'toy_k_pop': lambda: [NO(9360, 0.012, 'highpass', 1500, 900, 0.6, 3.0), NO(9361, 0.09, 'bandpass', 1700, 500, 0.7, 2.3), T('sine', 210, 58, 0.16, 1.1), swept(9362, 0.4, 'bandpass', 0.7, lambda t: 1500 - 1800 * t, lambda t: 0.6 * math.exp(-t / 0.09) * min(1.0, (0.4 - t) / 0.06), 0.02)] + crackle(9363, 0.5, 60.0, 0.3, 0.05, 4200.0),
    # a word shot apart: the hum lets go and the letters clatter off
    'toy_k_word_break': lambda: [sung(0.4, lambda t: 260 * math.exp(-t / 0.16) + 60, fade(0.4, 0.004, 0.14), ((1.0, 0.5), (2.0, 0.25), (3.0, 0.12)))] + knock(9366, 1.1, of('magnet', 0.8), (0.01, 3600.0, 2600.0, 0.9)) + knock(9367, 0.85, of('magnet', 1.0), d=0.06) + knock(9368, 0.8, of('magnet', 0.9), d=0.13)
        + [marimba(m, 0.4, d, 0.6) for m, d in ((75, 0.0), (71, 0.07), (66, 0.14))],
    # a letter snapped: thick plastic, then its round magnet dropping out, rolling round on its rim and lying down
    **takes('toy_k_magnet_break', lambda s, h: knock(s, 1.7, of('plastic', 0.85 * h), (0.014, 3400.0, 2200.0, 1.3)) + knock(s + 1, 0.9, of('plastic', 1.25 * h), d=0.035) + [(d + 0.2, [v * 0.55 for v in w]) for d, w in euler(s + 2, 0.5, 14.0, 70.0, 1.6 * h)] + pieces(s + 9, 'plastic', 4, 0.1, 0.5, 0.45, 0.9, 1.6), (9370, 1.0), (9381, 0.92)),
    # ---- 4 the washing-up saucers ----
    'toy_k_ufo_up': lambda: [warble(0.7, 290, 660, 11.0, 0.05, 0.36, 0.0, 0.08), warble(0.6, 880, 1500, 13.0, 0.06, 0.07, 0.05)] + knock(9392, 0.4, of('china', 1.05, 1.0, 1.4)),
    **takes('toy_k_pea', lambda s, h: [T('sine', 900 * h, 420 * h, 0.03, 0.6), NO(s, 0.008, 'bandpass', 2900 * h, 1900, 1.0, 0.7), NO(s + 1, 0.04, 'highpass', 4200, 3300, 0.7, 0.14, 0.004)], (9394, 1.0), (9396, 1.1), (9398, 0.92)),
    **takes('toy_k_pea_hit', lambda s, h: [NO(s, 0.012, 'bandpass', 1900 * h, 1100, 1.0, 0.8), T('sine', 520 * h, 240, 0.03, 0.5)], (9400, 1.0), (9402, 1.15)),
    # the light it lifts a toy with, and that light over you with the toy in it
    'toy_k_beam': lambda: [warble(1.25, 150, 235, 8.0, 0.05, 0.3, 0.0, 0.25, ((1.0, 1.0), (2.0, 0.55), (3.0, 0.3), (4.0, 0.18))), warble(1.25, 1180, 1580, 7.0, 0.035, 0.08, 0.0, 0.3, ((1.0, 1.0), (1.5, 0.5)))],
    'toy_k_beam_over': lambda: [warble(1.05, 940, 500, 6.0, 0.07, 0.24, 0.0, 0.06), warble(1.05, 470, 250, 6.0, 0.07, 0.16, 0.0, 0.06)],
    # wet: it slips on the air (a wet finger round a plate, up and down), round and round faster as it comes down
    'toy_k_slip': lambda: [voice(0.42, lambda t: 760 + 620 * math.sin(math.pi * t / 0.42), lambda t: 0.34 * min(1.0, t / 0.02, (0.42 - t) / 0.08) * (0.75 + 0.25 * math.sin(2 * math.pi * 44 * t)), lambda t: [(1700.0, 500.0, 1.0), (3300.0, 600.0, 0.5)], 0.0, 0.5, 8000.0), NO(9410, 0.16, 'bandpass', 1900, 800, 0.7, 1.4),
        swept(9411, 1.45, 'bandpass', 1.1, lambda t: 620 + 420 * math.sin(2 * math.pi * (2.6 + 1.9 * t) * t), lambda t: 0.75 * (0.35 + 0.65 * (0.5 + 0.5 * math.sin(2 * math.pi * (2.6 + 1.9 * t) * t)) ** 2) * min(1.0, t / 0.2, (1.45 - t) / 0.15), 0.1),
        sung(1.45, lambda t: 540 * math.exp(-t / 1.3) * (1.0 + 0.13 * math.sin(2 * math.pi * (2.6 + 1.9 * t) * t)), lambda t: 0.13 * min(1.0, t / 0.2, (1.45 - t) / 0.12), ((1.0, 1.0), (2.0, 0.3)), 0.1)],
    # a plate and a cup, dropped
    **takes('toy_k_crash', lambda s, h: knock(s, 1.8, of('china', 0.72 * h, 1.0, 1.2), (0.02, 4200.0, 2800.0, 1.9)) + knock(s + 1, 1.3, of('china', 1.1 * h), (0.014, 5200.0, 3800.0, 1.2), 0.028) + thud(s + 2, 0.5, 170, 90, 0.1) + pieces(s + 3, 'china', 17, 0.05, 0.8, 0.75, 0.8, 1.9)
        + [NO(s + 4, 0.16, 'highpass', 3800, 3000, 0.7, 0.7, 0.01)], (9416, 1.0), (9422, 1.08)),
    # ---- 5 the egg knights ----
    **takes('toy_k_pan', lambda s, h: knock(s, 1.35, [(f * h, a, r) for f, a, r in PAN], (0.008, 3600.0, 2400.0, 0.8), 0.0, 1.5) + [T('sine', 150 * h, 95, 0.08, 0.5)], (9430, 1.0), (9432, 0.93)),
    # a shot off the iron: it rings, and what it was goes off whining
    **takes('toy_k_ricochet', lambda s, h: knock(s, 0.58, [(f * 1.25 * h, a, r * 0.5) for f, a, r in PAN], (0.005, 5600.0, 4000.0, 0.7), 0.0, 0.6) + [sung(0.3, lambda t: 3100 * h * math.exp(-t / 0.33), lambda t: 0.12 * math.sin(math.pi * min(1.0, t / 0.3)) ** 0.6 * math.exp(-t / 0.12), ((1.0, 1.0), (2.0, 0.25)), 0.015)], (9434, 1.0), (9436, 1.1), (9438, 0.91)),
    **takes('toy_k_egg_crack', lambda s, h: [x for k, d in enumerate((0.0, 0.017, 0.041, 0.07)) for x in knock(s + k, (1.4, 1.0, 1.15, 0.7)[k], of('shell', (1.0, 1.2, 0.85, 1.35)[k] * h), (0.012, 3300.0, 2300.0, 1.1), d)] + crackle(s + 5, 0.2, 140.0, 0.6, 0.02, 3000.0)
        + [(d + 0.1, w) for d, w in splat(s + 6, 0.42, 0.85, 20)], (9440, 1.0), (9450, 1.09)),
    'toy_k_fire_hit': lambda: [swept(9460, 0.42, 'lowpass', 0.8, lambda t: 1900 * math.exp(-t / 0.13) + 260, lambda t: 1.6 * min(1.0, t / 0.008) * math.exp(-t / 0.1) * min(1.0, (0.42 - t) / 0.06)), T('sine', 150, 60, 0.16, 0.7)] + crackle(9461, 0.4, 70.0, 0.35, 0.02, 2600.0),
    # ---- 6 the jelly bears ----
    'toy_k_flop': lambda: thud(9470, 0.9, 118, 46, 0.3, 620.0) + [sung(0.55, lambda t: (92 + 70 * math.exp(-t / 0.05)) * (1.0 + 0.16 * math.exp(-t / 0.2) * math.sin(2 * math.pi * 13 * t)), fade(0.55, 0.004, 0.17), ((1.0, 0.6), (2.0, 0.22), (3.0, 0.1))), NO(9472, 0.05, 'bandpass', 1300, 600, 0.8, 1.8)] + [bubbles(9473, 26, lambda r: 0.05 + 0.3 * r.random(), 2.0, 7.0, 0.16)],
    # all it had stuck in it, back out at once
    'toy_k_spit': lambda: [T('sine', 170, 420, 0.07, 0.6), NO(9476, 0.09, 'bandpass', 1100, 2600, 0.8, 1.7)] + [x for k in range(7) for x in (T('sine', 620 + 60 * (k % 3), 240, 0.035, 0.5, 0.03 + 0.021 * k), NO(9477 + k, 0.012, 'bandpass', 2300, 1300, 1.0, 0.8, 0.03 + 0.021 * k))] + boing(9486, 0.4, 330, 150, 0.3),
    **takes('toy_k_burst', lambda s, h: [T('sine', 330 * h, 68, 0.16, 1.0), NO(s, 0.02, 'bandpass', 1700, 1000, 0.8, 1.8)] + [(d + 0.03, w) for d, w in splat(s + 1, 0.6, 0.72 * h, 60)] + [(d + 0.16, w) for d, w in splat(s + 6, 0.28, 1.0 * h, 12)] + [(d + 0.29, w) for d, w in splat(s + 11, 0.17, 1.2 * h, 8)], (9490, 1.0), (9510, 1.1)),
    # ---- 7 the pepper pots ----
    'toy_k_uncap': lambda: [T('sine', 460, 930, 0.05, 0.55), NO(9530, 0.01, 'bandpass', 2300, 1500, 1.0, 0.9)] + knock(9531, 0.5, of('metal', 2.2, 1.0, 0.5), d=0.05),
    # shaken upside down over you: the corns thrown to one end and the other, four times
    'toy_k_shake': lambda: [x for k, (d, a) in enumerate(((0.0, 0.8), (0.135, 1.0), (0.275, 1.0), (0.41, 0.85))) for x in (NO(9534 + 2 * k, 0.07, 'bandpass', 5200, 3600, 0.8, 1.5 * a, d), knock(9535 + 2 * k, 0.5 * a, of('wood', 1.1 + 0.06 * (k % 2)), d=d + 0.012)[1])] + crackle(9544, 0.52, 260.0, 0.4, 0.0, 3800.0, False),
    **takes('toy_k_pot_break', lambda s, h: knock(s, 1.5, of('wood', 0.8 * h), (0.02, 2600.0, 1600.0, 1.5)) + knock(s + 1, 1.0, of('china', 0.8 * h), (0.012, 3900.0, 2600.0, 0.8), 0.03) + thud(s + 2, 0.55, 150, 70, 0.13) + pieces(s + 3, 'wood', 6, 0.1, 0.6, 0.6, 0.8, 1.5) + pieces(s + 4, 'metal', 2, 0.14, 0.4, 0.5, 1.5, 2.2, 0.6)
        + [x for k in range(3) for x in crackle(s + 5 + k, 0.7, 60.0, 0.4, 0.05 + 0.08 * k, 3000.0)], (9550, 1.0), (9560, 1.08)),
    # pepper in the air catching fire: not a crack but a push, wide and soft, the dust burning after it
    'toy_k_dustboom': lambda: [T('sine', 88, 27, 0.8, 1.7), NO(9570, 0.95, 'lowpass', 2300, 110, 0.8, 3.4), NO(9571, 0.35, 'bandpass', 900, 300, 0.7, 2.0, 0.01), swept(9572, 1.1, 'bandpass', 0.6, lambda t: 1500 * math.exp(-t / 0.3) + 350, lambda t: 1.1 * min(1.0, t / 0.05) * math.exp(-t / 0.27) * min(1.0, (1.1 - t) / 0.15))]
        + crackle(9573, 0.95, 85.0, 0.42, 0.06, 2900.0),
    # ---- 8 the ice penguins ----
    **takes('toy_k_squawk', squawk, (9580, 0.44, 610, 0.2), (9581, 0.44, 700, 0.15, 0.7), (9582, 0.4, 560, 0.24, 0.9)),
    **takes('toy_k_slide', lambda s, h: [swept(s, 1.15, 'bandpass', 0.8, lambda t: (1500 - 700 * t) * h, lambda t: 0.75 * min(1.0, t / 0.05) * math.exp(-t / 0.55) * (0.85 + 0.15 * math.sin(2 * math.pi * 17 * t)) * min(1.0, (1.15 - t) / 0.2)),
        swept(s + 1, 1.15, 'highpass', 0.7, lambda t: 5600.0, lambda t: 0.2 * min(1.0, t / 0.05) * math.exp(-t / 0.4) * min(1.0, (1.15 - t) / 0.2)), sung(1.0, lambda t: 330 * h * math.exp(-t / 1.6), lambda t: 0.09 * min(1.0, t / 0.06) * math.exp(-t / 0.4) * min(1.0, (1.0 - t) / 0.2), ((1.0, 1.0), (2.1, 0.4)))], (9584, 1.0), (9586, 1.12)),
    **takes('toy_k_iceland', lambda s, h: knock(s, 0.8, of('ice', 0.62 * h)) + knock(s + 1, 0.6, of('ice', 0.72 * h), d=0.035) + [NO(s + 2, 0.12, 'highpass', 4600, 3600, 0.7, 0.35, 0.03), T('sine', 180, 100, 0.05, 0.4)], (9588, 1.0), (9592, 1.12)),
    # water on ice: it grows, creaking
    'toy_k_freeze': lambda: creep(9600, 1.1, 0.75, 45.0, 190.0, 1900.0, 5200.0) + [struck(NOTE(m), [(1.0, 1.0, 0.14), (2.76, 0.4, 0.06), (5.4, 0.15, 0.02)], 0.5, 0.17, d, 0.004) for m, d in ((88, 0.12), (91, 0.3), (95, 0.47), (100, 0.62))] + creak(30, 60, 0.35, 0.3, 0.4, ((520.0, 1.0, 0.006), (1250.0, 0.5, 0.003))),
    'toy_k_melt': lambda: steam(9640, 0.6, 0.32, 0.01, 0.16) + drops(9644, 0.5, ((0.12, 0.9, 700), (0.22, 0.7, 880), (0.31, 0.8, 620), (0.43, 0.5, 990), (0.55, 0.4, 760))) + [sung(0.45, lambda t: 2100 * math.exp(-t / 0.5), fade(0.45, 0.01, 0.15), ((1.0, 0.1), (1.5, 0.05)))],
    **takes('toy_k_icebreak', lambda s, h: knock(s, 1.7, of('ice', 0.7 * h), (0.025, 4200.0, 2600.0, 2.0)) + knock(s + 1, 1.2, of('ice', 1.05 * h), (0.014, 5600.0, 4200.0, 1.2), 0.02) + thud(s + 2, 0.45, 190, 100, 0.08) + pieces(s + 3, 'ice', 24, 0.04, 0.75, 0.85, 0.45, 1.3) + crackle(s + 4, 0.5, 90.0, 0.5, 0.0, 5200.0), (9650, 1.0), (9655, 1.1)),
    # ---- 9 the dipping birds ----
    # its beak in the glass: four swallows
    'toy_k_drink': lambda: [x for k, d in enumerate((0.0, 0.21, 0.4, 0.57)) for x in (bloop(165 + 14 * k, 340 + 34 * k, 0.12, 0.85 - 0.08 * k, d), NO(9660 + k, 0.03, 'bandpass', 900, 600, 0.9, 0.5, d), struck(1.0, [(1480.0 + 60 * k, 1.0, 0.03)], 0.15, 0.05, d + 0.02, 0.004))] + [bubbles(9665, 34, lambda r: 0.03 + 0.7 * r.random(), 1.0, 4.0, 0.16)],
    # the red water going up its neck: the pipe's own note climbing as it fills
    'toy_k_gurgle': lambda: [bubbles(9668, 60, lambda r: 0.02 + 0.93 * r.random() ** 0.8, 2.0, 8.0, 0.3, 0.0, 0.2), sung(1.0, lambda t: 210 + 520 * (t / 1.0) ** 2, lambda t: 0.26 * min(1.0, t / 0.1, (1.0 - t) / 0.05) * (0.55 + 0.45 * math.sin(2 * math.pi * (12 + 8 * t) * t)), ((1.0, 1.0), (3.0, 0.2)))]
        + [bloop(190 + 45 * k, 330 + 80 * k, 0.09, 0.42, 0.1 + 0.15 * k) for k in range(6)],
    'toy_k_peck': lambda: thud(9674, 0.85, 140, 62, 0.2, 900.0) + knock(9676, 1.7, [(310.0, 1.0, 0.04), (760.0, 0.7, 0.022), (1700.0, 0.45, 0.01), (3100.0, 0.25, 0.005)], (0.008, 3000.0, 2000.0, 1.3)) + [x for k, d in enumerate((0.05, 0.095, 0.135, 0.17, 0.2)) for x in [struck(1.0, of('glass', 1.05 + 0.02 * (k % 2), 1.0, 0.8), 0.4, 0.13 * 0.8 ** k, d, 0.001)]],
    'toy_k_flick': lambda: rush(9680, 0.2, 700, 3000, 0.95, 0.5, 1.0) + drops(9683, 0.42, ((0.1, 0.9, 900), (0.135, 0.8, 1150), (0.17, 0.7, 780), (0.21, 0.6, 1300), (0.26, 0.5, 980))),
    **takes('toy_k_glassbreak', lambda s, h: knock(s, 1.4, of('glass', 0.9 * h, 1.0, 0.5), (0.022, 5200.0, 3600.0, 2.0)) + pieces(s + 1, 'glass', 22, 0.01, 0.75, 0.6, 0.85, 1.8, 0.4) + [NO(s + 2, 0.22, 'highpass', 4600, 3600, 0.7, 0.8, 0.005)] + [(d + 0.05, w) for d, w in splat(s + 3, 0.34, 1.1, 40)], (9690, 1.0), (9698, 1.07)),
    # ---- 10 the pressure cooker king ----
    # asleep: a rattle drawn in, a whistle let out
    'toy_k_snore': lambda: [swept(9710, 0.8, 'bandpass', 1.4, lambda t: 420 + 380 * t, lambda t: 1.0 * math.sin(math.pi * min(1.0, t / 0.8)) ** 0.8 * (0.25 + 0.75 * max(0.0, math.sin(2 * math.pi * (21 + 6 * t) * t)) ** 2)), sung(0.8, lambda t: 58 + 16 * t, lambda t: 0.2 * math.sin(math.pi * min(1.0, t / 0.8)), ((1.0, 1.0), (2.0, 0.7), (3.0, 0.5), (5.0, 0.3))),
        swept(9711, 0.8, 'bandpass', 1.0, lambda t: 1500 - 500 * t, lambda t: 0.35 * math.sin(math.pi * min(1.0, t / 0.8)) ** 1.2, 0.95), sung(0.75, lambda t: 1180 - 260 * t + 14 * math.sin(2 * math.pi * 5.5 * t), lambda t: 0.11 * math.sin(math.pi * min(1.0, t / 0.75)) ** 1.3, ((1.0, 1.0), (2.0, 0.15)), 0.97)] + knock(9712, 0.3, [(f, a, r * 0.4) for f, a, r in LID], d=0.4),
    # woken: the lid jumps and rattles down, he growls up out of the pot, steam out of the vent
    'toy_k_kingup': lambda: knock(9714, 1.1, LID, (0.008, 3800.0, 2600.0, 0.7), 0.0, 1.2) + [x for k, d in enumerate((0.2, 0.33, 0.43, 0.5, 0.555)) for x in knock(9715 + k, 0.6 * 0.82 ** k, [(f * (1.0 + 0.02 * (k % 2)), a, r * 0.35) for f, a, r in LID], (0.005, 4200.0, 3000.0, 0.4), d)]
        + [voice(0.85, lambda t: 62 + 62 * math.sin(math.pi * min(1.0, t / 0.85)) ** 1.2, lambda t: 1.0 * min(1.0, t / 0.12, (0.85 - t) / 0.2) * (0.72 + 0.28 * math.sin(2 * math.pi * 29 * t)), lambda t: [(330.0 + 380.0 * math.sin(math.pi * t / 0.85), 120.0, 1.0), (980.0, 200.0, 0.6), (2300.0, 350.0, 0.2)], 0.55, 0.6)]
        + [(d + 0.95, w) for d, w in steam(9722, 0.6, 0.4, 0.02, 0.2)],
    # the weight hopping on its vent: a tick of the steel and a spit of steam (faster and faster: KkCooker._rattle)
    **takes('toy_k_rattle', lambda s, h: knock(s, 0.5, [(2150.0 * h, 1.0, 0.03), (3480.0 * h, 0.6, 0.02), (5200.0 * h, 0.35, 0.012), (960.0 * h, 0.4, 0.02)], (0.004, 5600.0, 4400.0, 0.4)) + [swept(s + 1, 0.11, 'highpass', 0.7, lambda t: 4300.0, lambda t: 0.6 * min(1.0, t / 0.006) * math.exp(-t / 0.028) * min(1.0, (0.11 - t) / 0.02), 0.006)], (9726, 1.0), (9728, 1.07), (9730, 0.94)),
    # full: the whistle, up and up for as long as he takes to go off (1.6 s)
    'toy_k_whistle': lambda: [sung(1.62, lambda t: 1250 + 1050 * (1.0 - math.exp(-t / 0.35)) + 170 * t + 16 * math.sin(2 * math.pi * 23 * t), lambda t: 0.33 * min(1.0, t / 0.12) * (0.45 + 0.55 * t / 1.6) * min(1.0, (1.62 - t) / 0.03), ((1.0, 1.0), (1.5, 0.34), (2.0, 0.22), (3.0, 0.08))),
        swept(9734, 1.62, 'bandpass', 1.6, lambda t: 2400 + 900 * t, lambda t: 0.4 * min(1.0, t / 0.15) * (0.3 + 0.7 * t / 1.6) * min(1.0, (1.62 - t) / 0.03)), swept(9735, 1.62, 'lowpass', 0.9, lambda t: 260.0, lambda t: 0.9 * (t / 1.62) ** 2 * (0.6 + 0.4 * math.sin(2 * math.pi * 15 * t)) * min(1.0, (1.62 - t) / 0.03))],
    'toy_k_blow': lambda: [T('sine', 96, 30, 0.6, 1.6), NO(9740, 0.08, 'highpass', 900, 700, 0.6, 2.4), NO(9741, 0.6, 'lowpass', 1500, 110, 0.8, 2.6)] + steam(9742, 1.75, 1.15, 0.012, 0.5, 2100.0) + [struck(1.0, POT, 1.4, 0.35, 0.0, 0.002)],
    # his mouth: the air drawn in, then steam for as long as it lasts (1.3 s)
    'toy_k_suck': lambda: [swept(9748, 0.95, 'bandpass', 1.3, lambda t: 380 + 1500 * (t / 0.95) ** 1.6, lambda t: 1.35 * (t / 0.95) ** 1.3 * min(1.0, (0.95 - t) / 0.03)), swept(9749, 0.95, 'highpass', 0.8, lambda t: 3600.0, lambda t: 0.25 * (t / 0.95) ** 2 * min(1.0, (0.95 - t) / 0.03)), sung(0.95, lambda t: 105 + 65 * t, lambda t: 0.22 * (t / 0.95) * min(1.0, (0.95 - t) / 0.04), ((1.0, 1.0), (2.0, 0.5), (3.0, 0.3)))],
    'toy_k_steam': lambda: steam(9752, 1.5, 0.95, 0.03, 0.75, 1900.0, 0.0, 13.0) + [sung(1.4, lambda t: 88.0, lambda t: 0.25 * min(1.0, t / 0.05) * math.exp(-t / 0.6) * min(1.0, (1.4 - t) / 0.2), ((1.0, 1.0), (2.0, 0.6), (3.0, 0.4)))],
    # an oven mitt as big as you, flat on the counter
    'toy_k_smack': lambda: thud(9758, 1.15, 104, 44, 0.32, 820.0) + [NO(9760, 0.045, 'bandpass', 1050, 480, 0.8, 2.6), NO(9761, 0.14, 'bandpass', 2300, 1500, 0.7, 0.5, 0.01)] + pieces(9762, 'metal', 6, 0.08, 0.45, 0.16, 1.3, 2.6, 0.5),
    'toy_k_stomp': lambda: thud(9766, 1.5, 76, 28, 0.6, 760.0) + [struck(1.0, POT, 1.3, 0.75, 0.0, 0.0015), NO(9768, 0.02, 'bandpass', 1700, 900, 0.8, 1.6)] + knock(9769, 0.55, [(f, a, r * 0.4) for f, a, r in LID], d=0.09) + knock(9770, 0.35, [(f * 1.02, a, r * 0.35) for f, a, r in LID], d=0.19) + pieces(9771, 'china', 6, 0.1, 0.6, 0.14, 0.8, 1.6),
    # the paddle into the rice, and a ball of it thrown
    'toy_k_scoop': lambda: [swept(9776, 0.4, 'bandpass', 1.4, lambda t: 700 + 900 * math.sin(math.pi * t / 0.4), lambda t: 1.1 * math.sin(math.pi * t / 0.4) ** 0.8 * (0.65 + 0.35 * math.sin(2 * math.pi * 33 * t))), bubbles(9777, 40, lambda r: 0.05 + 0.3 * r.random(), 1.5, 5.0, 0.2)] + knock(9778, 0.75, of('wood', 0.85), d=0.02) + knock(9779, 0.9, of('wood', 1.0), d=0.42),
    **takes('toy_k_ricethrow', lambda s, h: rush(s, 0.2, 420 * h, 1500 * h, 1.1, 0.35) + [T('sine', 190 * h, 330 * h, 0.05, 0.4), NO(s + 2, 0.025, 'bandpass', 1300, 800, 0.9, 0.9)], (9784, 1.0), (9788, 1.12)),
    # cooled: the catch goes and the lid is thrown up, ringing, on a cloud of steam; it rocks there. And down again, shut
    'toy_k_lidopen': lambda: knock(9792, 1.4, [(520.0, 1.0, 0.03), (1340.0, 0.7, 0.018), (2700.0, 0.4, 0.01)], (0.008, 4000.0, 2600.0, 1.0)) + [struck(1.0, LID, 1.7, 0.62, 0.03, 0.002), T('sine', 180, 430, 0.18, 0.5, 0.03)] + [(d + 0.03, w) for d, w in steam(9794, 1.1, 0.8, 0.02, 0.3)]
        + [x for k, d in enumerate((0.34, 0.52, 0.66, 0.76)) for x in knock(9797 + k, 0.4 * 0.8 ** k, [(f * 1.01, a, r * 0.3) for f, a, r in LID], (0.004, 4200.0, 3000.0, 0.3), d)],
    'toy_k_lidshut': lambda: thud(9804, 0.8, 130, 60, 0.22, 800.0) + knock(9806, 1.5, [(f * 0.97, a, r * 0.45) for f, a, r in LID], (0.01, 3200.0, 2000.0, 1.2)) + [struck(1.0, POT, 0.8, 0.4, 0.0, 0.002)] + knock(9807, 0.9, [(610.0, 1.0, 0.025), (1500.0, 0.6, 0.014), (3000.0, 0.35, 0.008)], (0.006, 4200.0, 3000.0, 0.8), 0.13),
    # pleased with himself (he has hit you): five of them, lower as he runs out of breath, the lid jigging
    'toy_k_kinglaugh': lambda: [x for k in range(5) for x in huh(9812 + 2 * k, 0.75 - 0.06 * k, 118 - 6 * k, 0.185 * k)] + [x for k in range(4) for x in knock(9824 + k, 0.2, [(f * 1.6, a, r * 0.15) for f, a, r in LID], (0.003, 5000.0, 4000.0, 0.15), 0.1 + 0.185 * k)],
    # and gone: the pot bursts, steam and rice to the ceiling; the crown and the weight come down last of all
    'toy_k_kingboom': lambda: [T('sine', 74, 22, 1.3, 2.1), T('sine', 150, 40, 0.35, 1.2), NO(9830, 0.03, 'highpass', 900, 600, 0.6, 3.2), NO(9831, 1.3, 'lowpass', 3800, 90, 0.8, 4.4), NO(9832, 0.4, 'bandpass', 1100, 350, 0.7, 2.6, 0.01), struck(1.0, POT, 2.0, 0.9, 0.0, 0.001), struck(1.0, [(f * 0.9, a, r) for f, a, r in LID], 2.0, 0.55, 0.04, 0.001)]
        + steam(9833, 2.0, 0.85, 0.05, 0.6) + crackle(9836, 1.7, 70.0, 0.4, 0.25, 2400.0) + pieces(9837, 'metal', 5, 0.9, 1.9, 0.75, 0.9, 1.9, 0.9) + [(d + 1.55, w) for d, w in euler(9838, 0.7, 12.0, 60.0, 1.3)],
})
SOUNDS.update(KITCHEN_FOES)
# the elf's scope (FarScope, stage 6's reward): its silver ring turned a notch, a click with a crystal's ring in it (the game
# plays it higher the nearer it brings things), the ring come to its end, and the scope fixed on a gun for good (the clamp's two
# screws, then the emerald lighting: a chord of glass)
LENS = {
    'lens_tick': lambda: [NO(9300, 0.007, 'highpass', 5200, 3800, 1.0, 0.34), NO(9301, 0.02, 'bandpass', 2900, 2300, 3.0, 0.26), struck(2350, [(1.0, 1.0, 0.03), (2.76, 0.5, 0.016), (5.4, 0.2, 0.008)], 0.12, 0.13)],
    'lens_end': lambda: [NO(9310, 0.014, 'bandpass', 1500, 900, 1.6, 0.7), T('sine', 210, 120, 0.06, 0.34), struck(1174, [(1.0, 1.0, 0.09), (2.76, 0.45, 0.05), (5.4, 0.16, 0.02)], 0.32, 0.17, 0.004)],
    'lens_mount': lambda: [NO(9320, 0.016, 'bandpass', 2300, 1500, 1.8, 0.8), T('sine', 240, 130, 0.07, 0.4), NO(9321, 0.02, 'bandpass', 2800, 1700, 1.8, 0.9, 0.2), T('sine', 260, 110, 0.09, 0.5, 0.2),
        struck(NOTE(76), [(1.0, 1.0, 0.5), (2.76, 0.3, 0.2), (5.4, 0.1, 0.06)], 1.5, 0.2, 0.38), struck(NOTE(83), [(1.0, 1.0, 0.5), (2.76, 0.28, 0.18)], 1.5, 0.17, 0.46), struck(NOTE(88), [(1.0, 1.0, 0.6), (2.76, 0.22, 0.15)], 1.6, 0.15, 0.55),
        struck(NOTE(95), [(1.0, 1.0, 0.5)], 1.3, 0.09, 0.66), swept(9322, 0.7, 'bandpass', 1.6, lambda t: 3000 + 3600 * (t / 0.7), lambda t: 0.1 * math.sin(math.pi * min(1.0, t / 0.7)), 0.36)],
}
SOUNDS.update(LENS)
# the dwarves' giant rune turret and the rune hammer that mends it (TurretArt, RealmKit, HeroTower; 1.102.0). The turret
# building itself up out of the ground (its ratchets, each part going home with a clank, steam), a missile leaving a mouth (a
# cough of gas, the motor's hiss going away), folded away again (the ratchets back down, a hatch shut), and broken (a burst,
# its plates coming down round it); the hammer swung (it lands 0.09 s after the key, as it is seen to), and landing on the turret
# (iron on iron, ringing as an anvil does, and the runes running up it). And 룬 갑주's shield, what the dwarf leaves the 주인공: there
# again (a low bronze bowl swelling, two of the runes' notes over it) and broken by a blow (its plates cracking, the light
# gone out of it)
ANVIL = [(1.0, 1.0, 0.34), (2.48, 0.5, 0.22), (3.51, 0.24, 0.13), (5.43, 0.12, 0.07)]
def iron(seed, f, g, d=0.0, ring=1.0):
    """a heavy iron part struck or gone home: the knock, the weight behind it, a short ring"""
    return [NO(seed, 0.03, 'bandpass', f * 3.1, f * 1.6, 1.4, 1.5 * g, d), NO(seed + 1, 0.06, 'lowpass', f * 1.3, f * 0.5, 0.8, 1.2 * g, d), T('sine', f * 0.42, f * 0.17, 0.11, 0.8 * g, d),
            struck(f, [(r, a, t * 0.45 * ring) for r, a, t in ANVIL], 0.3 * ring, 0.34 * g, d)]
def ratchet(seed, n, f0, f1, g, d, step):
    """a ratchet's pawl over n teeth, from f0 to f1"""
    return [l for i in range(n) for l in (NO(seed + i, 0.009, 'bandpass', 2.4 * (f0 + (f1 - f0) * i / max(1, n - 1)), f0 + (f1 - f0) * i / max(1, n - 1), 2.0, g, d + i * step), T('square', f0 + (f1 - f0) * i / max(1, n - 1), f0 * 0.8, 0.012, 0.2 * g, d + i * step))]
TOWER = {
    'rm_hammer': lambda: [swept(9400, 0.19, 'bandpass', 1.1, lambda t: 380 + 1500 * math.exp(-((t - 0.085) / 0.045) ** 2), lambda t: 1.5 * math.exp(-((t - 0.08) / 0.036) ** 2)), swept(9401, 0.16, 'lowpass', 0.8, lambda t: 420, lambda t: 0.8 * math.exp(-((t - 0.085) / 0.04) ** 2)),
        T('sine', 150, 62, 0.09, 0.34, 0.088), NO(9402, 0.03, 'bandpass', 900, 420, 1.3, 0.5, 0.088)],
    'tw_mend': lambda: iron(9410, 610, 0.8, 0.085, 1.2) + [struck(1180, ANVIL, 0.9, 0.34, 0.085, 0.002), struck(NOTE(76), [(1.0, 1.0, 0.16), (2.0, 0.2, 0.08)], 0.5, 0.15, 0.13), struck(NOTE(83), [(1.0, 1.0, 0.18), (2.0, 0.2, 0.08)], 0.5, 0.14, 0.18),
        struck(NOTE(88), [(1.0, 1.0, 0.22), (2.0, 0.16, 0.1)], 0.6, 0.13, 0.23)] + [NO(9414 + i, 0.008, 'highpass', 6200 - 350 * i, 4200, 1.0, 0.3 - 0.03 * i, 0.1 + 0.021 * i + 0.006 * (i * 5 % 3)) for i in range(7)],
    'tw_shot': lambda: [NO(9430, 0.05, 'bandpass', 760, 240, 0.9, 1.6), T('sine', 170, 52, 0.12, 0.8), NO(9431, 0.012, 'highpass', 3000, 2000, 0.8, 0.5), swept(9432, 0.42, 'bandpass', 0.8, lambda t: 2900 - 3600 * min(t, 0.5), lambda t: 0.85 * min(1.0, t / 0.02) * math.exp(-t / 0.12) * min(1.0, (0.42 - t) / 0.08), 0.015),
        swept(9433, 0.36, 'lowpass', 0.8, lambda t: 620 - 900 * min(t, 0.4), lambda t: 0.9 * min(1.0, t / 0.02) * math.exp(-t / 0.1) * min(1.0, (0.36 - t) / 0.08), 0.01)] + iron(9434, 540, 0.22, 0.0, 0.5),
    'tw_build': lambda: [NO(9440, 0.3, 'lowpass', 320, 90, 0.8, 1.5), T('sine', 74, 38, 0.32, 0.8)] + ratchet(9442, 13, 420, 980, 0.42, 0.04, 0.036) + iron(9460, 300, 0.85, 0.2) + iron(9464, 390, 0.75, 0.36) + iron(9468, 520, 0.7, 0.5) + iron(9472, 250, 0.9, 0.6)
        + [swept(9476, 0.8, 'highpass', 0.7, lambda t: 4200 + 1500 * t, lambda t: 0.42 * min(1.0, t / 0.05) * math.exp(-t / 0.22) * min(1.0, (0.8 - t) / 0.15), 0.3)],
    'tw_fold': lambda: ratchet(9480, 11, 940, 380, 0.4, 0.0, 0.034) + iron(9494, 420, 0.6, 0.3) + iron(9498, 230, 0.85, 0.46) + [swept(9502, 0.6, 'highpass', 0.7, lambda t: 5200 - 2400 * t, lambda t: 0.4 * min(1.0, t / 0.04) * math.exp(-t / 0.18) * min(1.0, (0.6 - t) / 0.12), 0.1)],
    'tw_fall': lambda: [NO(9510, 0.5, 'lowpass', 1500, 110, 0.7, 2.2), NO(9511, 0.16, 'bandpass', 900, 320, 0.7, 1.5), T('sine', 104, 27, 0.7, 1.2), NO(9512, 0.02, 'highpass', 3000, 1800, 0.7, 0.9), swept(9513, 1.4, 'lowpass', 0.7, lambda t: 420 - 200 * t, lambda t: 0.6 * min(1.0, t / 0.1) * math.exp(-t / 0.45) * min(1.0, (1.4 - t) / 0.3), 0.1)]
        + [l for i, (f, g, d) in enumerate(PLATES) for l in iron(9520 + 4 * i, f * 0.8, g * 0.75, 0.26 + d * 1.5, 1.3)] + [swept(9560, 1.1, 'highpass', 0.7, lambda t: 5200 - 1600 * t, lambda t: 0.3 * min(1.0, t / 0.1) * math.exp(-t / 0.4) * min(1.0, (1.1 - t) / 0.25), 0.35)],
    'wd_up': lambda: [sung(0.75, lambda t: 147.0, lambda t: 0.42 * min(1.0, t / 0.16) * math.exp(-max(0.0, t - 0.2) / 0.2) * min(1.0, (0.75 - t) / 0.12), ((1.0, 1.0), (2.02, 0.45), (3.05, 0.2))),
        swept(9570, 0.42, 'bandpass', 1.2, lambda t: 900 + 3400 * t, lambda t: 0.26 * math.sin(math.pi * min(1.0, t / 0.42)) ** 1.5), struck(NOTE(71), [(1.0, 1.0, 0.26), (2.0, 0.2, 0.12)], 0.8, 0.16, 0.2), struck(NOTE(78), [(1.0, 1.0, 0.32), (2.0, 0.16, 0.12)], 0.9, 0.14, 0.29)],
    'wd_gone': lambda: [NO(9580, 0.03, 'bandpass', 2600, 1300, 1.0, 1.3), T('sine', 330, 92, 0.16, 0.7), NO(9581, 0.09, 'lowpass', 900, 300, 0.8, 0.9), struck(NOTE(78), [(1.0, 1.0, 0.09), (2.76, 0.5, 0.05)], 0.3, 0.2, 0.004), struck(NOTE(71) * 0.97, [(1.0, 1.0, 0.14), (2.76, 0.4, 0.06)], 0.4, 0.16, 0.05)]
        + [NO(9584 + i, 0.012, 'highpass', 5200 - 420 * i, 3300 - 260 * i, 1.0, 0.42 - 0.05 * i, 0.02 + 0.031 * i + 0.009 * (i * 3 % 4)) for i in range(7)],
}
SOUNDS.update(TOWER)
# 응애's saucer (4-3, 1.102.0): its laser rifle aimed at you before it fires (its whine climbing, a beep that hurries as the
# shots come: the first bolt at 1.0 s, Mite.LASER), and one of its stars bursting on a wall: a small glassy pop, three takes
MITE_GUN = {
    'mite_laser': lambda: [H('sine', 440, 2300, 1.0, 0.24, 0.0, 0.3, 0.02), H('sawtooth', 220, 1150, 1.0, 0.075, 0.0, 0.3, 0.02), H('sine', 880, 4600, 1.0, 0.05, 0.0, 0.5, 0.02), NO(9340, 1.0, 'bandpass', 1500, 6000, 3.0, 0.07)]
        + [T('square', 1975, 1975, 0.034, 0.17 + 0.02 * k, d) for k, d in enumerate((0.0, 0.26, 0.47, 0.63, 0.75, 0.84, 0.91, 0.965))] + [T('sine', 3950, 3950, 0.03, 0.08, d) for d in (0.0, 0.26, 0.47, 0.63, 0.75, 0.84, 0.91, 0.965)],
    **{'mite_star_wall' + ('' if i == 0 else '__%d' % i): (lambda k=k, i=i: [
        T('sine', 1750 * k, 620 * k, 0.07, 0.34), NO(9350 + 3 * i, 0.055, 'bandpass', 3400 * k, 1500 * k, 1.1, 0.5), NO(9351 + 3 * i, 0.012, 'highpass', 6000, 4200, 0.8, 0.3),
        struck(NOTE(93) * k, [(1.0, 1.0, 0.07), (2.76, 0.4, 0.03)], 0.24, 0.14, 0.004)]) for i, k in enumerate((1.0, 0.89, 1.12))},
}
SOUNDS.update(MITE_GUN)


# what the elf and the orc leave the 주인공 (WindWalk, WarCry, Enemies.drain; 1.107.0, C-ㄷ-6). 바람걸음: a gust that climbs and
# closes over you, three glassy notes going up in it; the same let go (the gust running off, the notes coming down); and ready
# again, two soft notes of a leaf flute. 전쟁의 포효: one great throat with two more behind it, its mouth opening from "o" to "a", growling
# 27 times a second, the breath tearing in it, a war drum under its start; what stands about throws it back a quarter of a
# second later. Its end: the breath let out over one more stroke of the drum. 피의 갈증: a short low draw, soft: it comes up to five
# times a second
def roar_f(base, t):
    """the roar's pitch: up by a half in a third of a second, held, sinking away as the breath goes"""
    u = min(1.0, t / 0.34); w = min(1.0, max(0.0, (t - 1.05) / 0.85))
    return base * (1.0 + 0.6 * u * u * (3 - 2 * u) - 0.74 * w ** 1.3) * (1.0 + 0.012 * math.sin(2 * math.pi * 6.1 * t) + 0.02 * math.sin(2 * math.pi * 23.0 * t))
def roar_a(t, g):
    """...its loudness, with the growl in it"""
    return g * min(1.0, t / 0.07) * (1.0 if t < 1.15 else math.exp(-(t - 1.15) / 0.3)) * min(1.0, max(0.0, 1.95 - t) / 0.2) * (1.0 - 0.4 * (0.5 - 0.5 * math.cos(2 * math.pi * 27.0 * t)))
def roar_v(t):
    """...and its mouth"""
    o = min(1.0, t / 0.4) * (1.0 - 0.7 * min(1.0, max(0.0, (t - 1.2) / 0.6))); m = lambda x, y: x + (y - x) * o
    return [(m(420, 760), 130.0, 1.0), (m(800, 1210), 170.0, m(0.5, 0.8)), (m(2350, 2650), 320.0, m(0.08, 0.22))]
def roar(base, g, d, top=5200.0): return voice(1.95, lambda t: roar_f(base, t), lambda t: roar_a(t, g), roar_v, d, 0.55, top)
def flute(seed, m, dur, g, d):
    """a leaf flute's note: nearly a pure tone, breath round it"""
    a = fade(dur, 0.045, dur * 0.4, 0.02, 0.08)
    return [sung(dur, lambda t: NOTE(m) * (1.0 + 0.004 * math.sin(2 * math.pi * 5.2 * t) * min(1.0, t / 0.2)), lambda t: g * a(t), ((1.0, 1.0), (2.0, 0.16), (3.0, 0.05)), d),
            swept(seed, dur, 'bandpass', 5.0, lambda t: NOTE(m) * 2.0, lambda t: 0.5 * g * a(t), d)]
GLASS = [(1.0, 1.0, 0.2), (2.0, 0.1, 0.12), (2.76, 0.12, 0.05)]
BOONS = {
    'ww_on': lambda: [swept(11000, 1.0, 'bandpass', 0.9, lambda t: 420 + 2300 * min(1.0, t / 0.42) ** 1.6 - 1500 * max(0.0, t - 0.42), lambda t: 1.15 * min(1.0, t / 0.3) ** 1.5 * math.exp(-max(0.0, t - 0.38) / 0.17) * min(1.0, (1.0 - t) / 0.2)),
        swept(11001, 0.9, 'highpass', 0.7, lambda t: 3800 + 2400 * t, lambda t: 0.16 * math.sin(math.pi * min(1.0, t / 0.9)) ** 2), T('sine', 96, 62, 0.4, 0.4, 0.3)]
        + [struck(NOTE(m), GLASS, 0.75, g, d) for m, g, d in ((79, 0.13, 0.16), (83, 0.13, 0.26), (90, 0.12, 0.36))],
    'ww_off': lambda: [swept(11010, 0.7, 'bandpass', 0.9, lambda t: 2400 * math.exp(-t / 0.26) + 360, lambda t: 0.95 * min(1.0, t / 0.05) * math.exp(-t / 0.19) * min(1.0, (0.7 - t) / 0.15)),
        swept(11011, 0.4, 'highpass', 0.7, lambda t: 5200 - 3000 * t, lambda t: 0.12 * math.sin(math.pi * min(1.0, t / 0.4)))] + [struck(NOTE(m), GLASS, 0.6, g, d) for m, g, d in ((90, 0.11, 0.0), (83, 0.11, 0.09), (78, 0.12, 0.18))],
    'ww_ready': lambda: flute(11020, 76, 0.3, 0.3, 0.0) + flute(11022, 83, 0.55, 0.3, 0.17),
    'wc_roar': lambda: [roar(92.0, 0.95, 0.0), roar(68.5, 0.5, 0.03, 3600.0), roar(124.0, 0.32, 0.055), roar(92.0, 0.2, 0.25, 1500.0), roar(68.5, 0.1, 0.49, 900.0),
        swept(11030, 1.95, 'bandpass', 1.3, lambda t: roar_v(t)[1][0], lambda t: 0.62 * roar_a(t, 1.0)), swept(11031, 1.95, 'highpass', 0.7, lambda t: 2900.0, lambda t: 0.1 * roar_a(t, 1.0)),
        T('sine', 96, 37, 0.62, 1.5), NO(11032, 0.08, 'lowpass', 620, 150, 0.8, 1.6), T('sine', 84, 35, 0.6, 0.8, 0.31), NO(11033, 0.07, 'lowpass', 520, 140, 0.8, 0.9, 0.31)],
    'wc_end': lambda: [swept(11040, 0.7, 'bandpass', 0.9, lambda t: 1050 - 800 * t, lambda t: 0.6 * min(1.0, t / 0.09) * math.exp(-t / 0.22) * min(1.0, (0.7 - t) / 0.2)), T('sine', 80, 38, 0.5, 0.8, 0.02), NO(11041, 0.06, 'lowpass', 460, 130, 0.8, 0.7, 0.02)],
    'dr_sip': lambda: [sung(0.24, lambda t: 150 + 1000 * t, lambda t: 0.4 * min(1.0, t / 0.05) * min(1.0, max(0.0, 0.24 - t) / 0.12), ((1.0, 1.0), (2.0, 0.3), (3.0, 0.1))),
        swept(11050, 0.24, 'bandpass', 1.6, lambda t: 480 + 4300 * t, lambda t: 0.5 * math.sin(math.pi * min(1.0, t / 0.24)) ** 1.5)],
}
SOUNDS.update(BOONS)
# what the demon leaves the 주인공 (Wings, Whisper; 1.107.0, C-ㄷ-8). 악마의 날개: one beat of great leather wings (three takes; low
# and soft, it is heard all the time you fly), the two of them spread (the skin filling with a clap) and folded (it creases and
# shuts). 악마의 속삭임: 關係逆轉: the four characters' own sounds (관계역전) said by a mouth with no voice in it, twice, the second throat
# larger and a moment late. The sphere closing round you: that, over a low hum that swells with it; a soft pulse for each second it
# has left; what comes to it turned back (a glass note run backwards: it swells and is cut off where a bell would begin; three
# takes); and gone (the breath let out, its notes coming down). Everything on the map at once: a great reversed swell, the moment
# it all stops, and all of it going off away from you. Ready again: two breathy notes
def wingbeat(seed, hi, g):
    """a beat of great leather wings: the air they push (low, swelling, gone), the skin filling with a soft clap"""
    return [swept(seed, 0.52, 'lowpass', 0.9, lambda t: (170 + 520 * math.exp(-((t - 0.14) / 0.07) ** 2)) * hi, lambda t: 1.9 * g * math.sin(math.pi * min(1.0, t / 0.52)) ** 2 * math.exp(-max(0.0, t - 0.2) / 0.14)),
            swept(seed + 1, 0.3, 'bandpass', 1.2, lambda t: (820 + 900 * t) * hi, lambda t: 0.42 * g * math.exp(-((t - 0.12) / 0.045) ** 2)),
            NO(seed + 2, 0.03, 'bandpass', 620 * hi, 260 * hi, 1.1, 0.8 * g, 0.15), T('sine', 104 * hi, 52, 0.16, 0.36 * g, 0.12)]
SAID = [   # 관, 계, 역, 전 as a mouth shapes them: when, how long, where its three resonances go (Hz), and what each begins with
    (0.0, 0.25, (430, 770), (860, 1260), (2350, 2500), ('k', 1500.0)), (0.27, 0.2, (350, 480), (2080, 1900), (2800, 2650), ('k', 2300.0)),
    (0.49, 0.19, (310, 560), (2050, 1000), (2700, 2500), None), (0.72, 0.36, (380, 600), (1500, 1060), (2500, 2450), ('ch', 3600.0))]
def whispered(seed, g, d, deep=1.0, said=SAID):
    """the four said with breath alone"""
    out = []
    for i, (t0, dur, f1, f2, f3, c) in enumerate(said):
        for j, (F, q, k) in enumerate(((f1, 5.0, 1.0), (f2, 8.0, 1.0), (f3, 9.0, 0.6))):
            out.append(swept(seed + 10 * i + j, dur, 'bandpass', q, lambda t, F=F, dur=dur: (F[0] + (F[1] - F[0]) * min(1.0, t / (dur * 0.6))) * deep, lambda t, k=k, dur=dur: g * k * math.sin(math.pi * min(1.0, t / dur)) ** 0.7, d + t0))
        if c: out.append(NO(seed + 10 * i + 5, 0.018 if c[0] == 'k' else 0.07, 'bandpass', c[1] * deep, c[1] * deep * 0.9, 1.6, g * (0.9 if c[0] == 'k' else 0.7), max(0.0, d + t0 - (0.01 if c[0] == 'k' else 0.05))))
    return out
def backwards(m, dur, g, d=0.0, parts=((1.0, 1.0), (2.0, 0.25), (2.76, 0.3), (5.4, 0.08))):
    """a glass note the wrong way round: it swells out of nothing and stops where it would have been struck"""
    return sung(dur, lambda t: NOTE(m), lambda t: g * math.exp((t - dur) / (dur * 0.3)) * min(1.0, max(0.0, dur - t) / 0.006), parts, d)
DEVIL = {
    **{'dw_flap' + ('' if i == 0 else '__%d' % i): (lambda i=i, hi=hi: wingbeat(11100 + 3 * i, hi, 0.8)) for i, hi in enumerate((1.0, 0.9, 1.1))},
    'dw_open': lambda: [swept(11110, 0.55, 'bandpass', 0.9, lambda t: 300 + 1900 * min(1.0, t / 0.2), lambda t: 1.1 * min(1.0, t / 0.16) ** 1.6 * math.exp(-max(0.0, t - 0.2) / 0.1) * min(1.0, (0.55 - t) / 0.1)),
        NO(11111, 0.035, 'bandpass', 1500, 420, 0.9, 1.4, 0.2), NO(11112, 0.09, 'lowpass', 520, 140, 0.8, 1.5, 0.2), T('sine', 120, 46, 0.28, 0.7, 0.2), NO(11113, 0.012, 'highpass', 3800, 2400, 0.8, 0.35, 0.2)],
    'dw_fold': lambda: [swept(11120, 0.42, 'bandpass', 0.9, lambda t: 1700 - 3000 * t, lambda t: 0.8 * min(1.0, t / 0.04) * math.exp(-t / 0.14) * min(1.0, (0.42 - t) / 0.1))]
        + [NO(11121 + i, 0.022, 'bandpass', 1500 - 190 * i, 700 - 70 * i, 1.0, 0.6 - 0.06 * i, 0.04 + 0.045 * i) for i in range(5)] + [NO(11127, 0.05, 'lowpass', 420, 130, 0.8, 1.2, 0.27), T('sine', 96, 48, 0.14, 0.5, 0.27)],
    'wh_ball': lambda: whispered(11130, 1.5, 0.06) + whispered(11170, 1.1, 0.11, 0.8) + [backwards(74, 0.3, 0.26), backwards(81, 0.3, 0.14),
        sung(1.35, lambda t: 58 + 26 * min(1.0, t / 0.35), lambda t: 0.5 * min(1.0, t / 0.3) * math.exp(-max(0.0, t - 0.5) / 0.4) * min(1.0, (1.35 - t) / 0.2), ((1.0, 1.0), (2.01, 0.5), (3.02, 0.22), (4.5, 0.08))),
        swept(11210, 0.42, 'bandpass', 1.1, lambda t: 260 + 2400 * (t / 0.42) ** 2, lambda t: 0.7 * math.sin(math.pi * min(1.0, t / 0.42)) ** 2)],
    'wh_beat': lambda: [T('sine', 118, 66, 0.2, 0.55), sung(0.42, lambda t: 147.0, lambda t: 0.24 * min(1.0, t / 0.05) * math.exp(-t / 0.13) * min(1.0, (0.42 - t) / 0.08), ((1.0, 1.0), (2.02, 0.4), (3.05, 0.16))), swept(11212, 0.3, 'bandpass', 2.0, lambda t: 1300 - 1400 * t, lambda t: 0.1 * math.sin(math.pi * min(1.0, t / 0.3)))],
    **{'wh_turn' + ('' if i == 0 else '__%d' % i): (lambda i=i, m=m: [backwards(m, 0.16, 0.42), backwards(m + 7, 0.16, 0.2), swept(11214 + i, 0.2, 'bandpass', 2.2, lambda t: 900 + 5200 * (t / 0.2) ** 2, lambda t: 0.55 * (min(1.0, t / 0.15)) ** 2 * min(1.0, (0.2 - t) / 0.03)),
        struck(NOTE(m + 12), GLASS, 0.3, 0.09, 0.155)]) for i, m in enumerate((86, 83, 89))},
    'wh_all': lambda: [backwards(m, 0.46, g) for m, g in ((62, 0.4), (69, 0.3), (74, 0.24), (81, 0.16))] + [swept(11220, 0.46, 'highpass', 0.7, lambda t: 2400 + 3800 * (t / 0.46), lambda t: 0.62 * (t / 0.46) ** 3 * min(1.0, (0.46 - t) / 0.008)),
        T('sine', 104, 30, 0.7, 1.2, 0.46), NO(11221, 0.12, 'lowpass', 700, 120, 0.8, 1.8, 0.46),
        swept(11222, 1.15, 'bandpass', 0.9, lambda t: 2700 * math.exp(-t / 0.4) + 240, lambda t: 1.2 * min(1.0, t / 0.05) * math.exp(-t / 0.32) * min(1.0, (1.15 - t) / 0.25), 0.47)] + whispered(11230, 1.35, 0.5) + whispered(11270, 1.0, 0.56, 0.8),
    'wh_end': lambda: [swept(11310, 0.75, 'bandpass', 0.9, lambda t: 1900 * math.exp(-t / 0.3) + 280, lambda t: 0.8 * min(1.0, t / 0.06) * math.exp(-t / 0.2) * min(1.0, (0.75 - t) / 0.18)), T('sine', 84, 52, 0.4, 0.4)] + [struck(NOTE(m), GLASS, 0.6, g, d) for m, g, d in ((81, 0.12, 0.0), (74, 0.12, 0.1), (69, 0.13, 0.21))],
    'wh_ready': lambda: [l for k, (m, dur, d) in enumerate(((62, 0.34, 0.0), (65, 0.62, 0.2))) for l in (
        sung(dur, lambda t, m=m: NOTE(m) * (1.0 + 0.006 * math.sin(2 * math.pi * 6.0 * t)), lambda t, dur=dur: 0.34 * math.sin(math.pi * min(1.0, t / dur)) ** 1.4, ((1.0, 1.0), (2.01, 0.4), (3.0, 0.2), (4.02, 0.08)), d),
        swept(11320 + k, dur, 'bandpass', 4.0, lambda t, m=m: NOTE(m) * 4.0, lambda t, dur=dur: 0.4 * math.sin(math.pi * min(1.0, t / dur)) ** 1.4, d))],
}
SOUNDS.update(DEVIL)
# ...and its third way and the new way of its wings (1.107.0, C-ㄷ-10). 時間停止: everything winds down in a moment into one hard tock and a
# stroke deep under it, and what is left is a thin high ringing that wavers and does not go anywhere, 시간정지 said into it by the same two
# throats; a clock's tick for each second of it; and time going on: the tock, and the air of it all running up again. The leap: one great
# beat straight down, the air going up past you
STAY = [   # 시, 간, 정, 지
    (0.0, 0.2, (300, 330), (2250, 2300), (3000, 3000), ('ch', 5200.0)), (0.22, 0.24, (620, 780), (1500, 1250), (2500, 2500), ('k', 1700.0)),
    (0.49, 0.24, (420, 620), (1500, 1020), (2500, 2450), ('ch', 3400.0)), (0.75, 0.3, (330, 300), (2100, 2300), (2900, 3000), ('ch', 3700.0))]
def tock(seed, g, d, f=1.0):
    """one stroke of a great clock's escapement: the pallet on the tooth, the case it stands in"""
    return [NO(seed, 0.007, 'bandpass', 3900 * f, 2900 * f, 1.4, 1.1 * g, d), T('triangle', 1480 * f, 1180 * f, 0.03, 0.32 * g, d), NO(seed + 1, 0.03, 'bandpass', 760 * f, 480 * f, 2.2, 0.9 * g, d + 0.002), T('sine', 236 * f, 150 * f, 0.07, 0.42 * g, d + 0.002)]
def hangs(m, dur, g, d, slow):
    """a note that goes nowhere: it only wavers"""
    return sung(dur, lambda t: NOTE(m) * (1.0 + 0.0016 * math.sin(2 * math.pi * slow * t)), lambda t: g * min(1.0, t / 0.03) * (0.7 + 0.3 * math.cos(2 * math.pi * slow * t)) * math.exp(-t / (dur * 0.5)) * min(1.0, max(0.0, dur - t) / 0.3), ((1.0, 1.0), (2.76, 0.16), (5.4, 0.05)), d)
DEVIL2 = {
    'wh_stop': lambda: [backwards(m, 0.34, g) for m, g in ((50, 0.42), (57, 0.32), (74, 0.2), (81, 0.12))] + [swept(11400, 0.34, 'bandpass', 0.9, lambda t: 3600 - 9200 * t, lambda t: 1.0 * (t / 0.34) ** 1.5 * min(1.0, (0.34 - t) / 0.008)),
        T('sine', 98, 29, 0.85, 1.25, 0.34), NO(11401, 0.1, 'lowpass', 620, 110, 0.8, 1.5, 0.34), hangs(98, 1.35, 0.14, 0.36, 3.1), hangs(103, 1.35, 0.1, 0.36, 2.3), hangs(91, 1.35, 0.09, 0.36, 1.7)] + tock(11402, 1.25, 0.34)
        + whispered(11410, 1.35, 0.44, 1.0, STAY) + whispered(11450, 1.0, 0.5, 0.8, STAY),
    'wh_tick': lambda: tock(11490, 1.9, 0.0) + tock(11492, 0.6, 0.15, 0.8),
    'wh_go': lambda: tock(11494, 1.15, 0.0, 0.92) + [sung(0.75, lambda t: 46 + 230 * min(1.0, t / 0.5) ** 2, lambda t: 0.5 * min(1.0, t / 0.3) ** 1.5 * min(1.0, max(0.0, 0.75 - t) / 0.25), ((1.0, 1.0), (2.01, 0.4), (3.02, 0.16)), 0.03),
        swept(11496, 0.8, 'bandpass', 1.0, lambda t: 240 + 3900 * min(1.0, t / 0.5) ** 2.2, lambda t: 1.05 * min(1.0, t / 0.42) ** 1.6 * math.exp(-max(0.0, t - 0.44) / 0.1) * min(1.0, max(0.0, 0.8 - t) / 0.12), 0.03)] + [struck(NOTE(m), GLASS, 0.5, g, d) for m, g, d in ((79, 0.1, 0.36), (86, 0.1, 0.45))],
    'dw_leap': lambda: wingbeat(11500, 1.12, 1.5) + [swept(11503, 0.6, 'bandpass', 0.9, lambda t: 420 + 2600 * min(1.0, t / 0.3), lambda t: 0.75 * math.exp(-((t - 0.2) / 0.075) ** 2) + 0.24 * math.exp(-((t - 0.34) / 0.1) ** 2)), T('sine', 132, 46, 0.26, 0.6, 0.12)],
}
SOUNDS.update(DEVIL2)


# stage 1-3's duel (1.107.0, Duel): two men and three light-sabers. Yours and his alike are a hum with a buzz in it, its pitch
# going up as the blade comes past and down as it leaves. What he is about to do is told to the ear as well: "duel_tell" (his
# hum rising, one clear note over it: hold it off) and "duel_tell_red" (a growl swelling, two notes falling: out of the way)
BUZZ = ((1.0, 1.0), (2.0, 0.62), (3.0, 0.46), (4.0, 0.2), (5.0, 0.28), (7.0, 0.17), (9.0, 0.1), (11.0, 0.06))
BUMP = lambda t, at, w: math.exp(-((t - at) / w) ** 2)
def beam(dur, f, a, d=0.0): return sung(dur, lambda t: f(t) * (1.0 + 0.012 * math.sin(2 * math.pi * 31 * t)), lambda t: 0.42 * a(t) * (0.86 + 0.14 * math.sin(2 * math.pi * 57 * t)) * min(1.0, max(0.0, dur - t) / 0.03), BUZZ, d)
def saber_cut(s, h, dur=0.36, at=0.15, g=1.0): return [beam(dur, lambda t: h * (92 + 84 * BUMP(t, at, 0.06) - 26 * smooth((t - at) / 0.14)), lambda t: g * (0.22 * min(1.0, t / 0.03) + 0.95 * BUMP(t, at, 0.055)) * math.exp(-max(0.0, t - at) / 0.09)),
    swept(s, dur, 'bandpass', 0.9, lambda t: h * (420 + 1500 * BUMP(t, at, 0.055)), lambda t: 1.15 * g * BUMP(t, at, 0.05)), swept(s + 1, dur, 'highpass', 0.7, lambda t: 3800, lambda t: 0.16 * g * BUMP(t, at + 0.01, 0.04))]
def smooth(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def blades(s, h, g=1.0, d=0.0): return [NO(s, 0.026, 'highpass', 2600 * h, 1500, 0.7, 2.3 * g, d), NO(s + 1, 0.17, 'bandpass', 3300 * h, 1000, 0.8, 1.7 * g, d), T('sine', 210 * h, 74, 0.11, 0.8 * g, d),
    sung(0.3, lambda t: h * (1180 - 420 * t), lambda t: 0.5 * g * math.exp(-t / 0.055) * (0.5 + 0.5 * math.sin(2 * math.pi * 143 * t)) * min(1.0, (0.3 - t) / 0.03), ((1.0, 1.0), (1.51, 0.6), (2.27, 0.4)), d)] + crackle(s + 2, 0.36, 95.0, 0.62 * g, d + 0.012, 3600.0)
DUEL = {
    'duel_on': lambda: [NO(9900, 0.012, 'highpass', 4600, 2800, 0.8, 1.5), swept(9901, 0.5, 'bandpass', 0.8, lambda t: 480 + 2500 * smooth(t / 0.17) - 1100 * smooth((t - 0.17) / 0.3), lambda t: 1.7 * min(1.0, t / 0.02) * math.exp(-max(0.0, t - 0.13) / 0.09)),
        beam(1.0, lambda t: 44 + 74 * smooth(t / 0.2) - 22 * smooth((t - 0.2) / 0.25), lambda t: 0.85 * min(1.0, t / 0.05) * (0.45 + 0.55 * BUMP(t, 0.2, 0.12)) * min(1.0, (1.0 - t) / 0.45))] + crackle(9902, 0.45, 60.0, 0.35, 0.05, 3400.0),
    'duel_up': lambda: [beam(0.3, lambda t: 92 + 44 * BUMP(t, 0.09, 0.05), lambda t: 0.62 * BUMP(t, 0.1, 0.075)), swept(9910, 0.24, 'bandpass', 0.9, lambda t: 700 + 900 * BUMP(t, 0.08, 0.05), lambda t: 0.5 * BUMP(t, 0.08, 0.045))],
    **takes('duel_swing', lambda s, h: saber_cut(s, h), (9914, 1.0), (9917, 1.09), (9920, 0.92)),
    **takes('duel_clash', lambda s, h: blades(s, h), (9924, 1.0), (9928, 1.13), (9932, 0.89)),
    # thrown back: the clash, and out of it a note going up like a wire let go, two clear ones over it
    'duel_parry': lambda: blades(9936, 1.08, 1.15) + [sung(0.34, lambda t: 520 + 2300 * smooth(t / 0.2), lambda t: 0.34 * min(1.0, t / 0.02) * math.exp(-t / 0.1) * min(1.0, (0.34 - t) / 0.04), ((1.0, 1.0), (2.0, 0.35)), 0.015),
        struck(NOTE(88), [(1.0, 1.0, 0.3), (2.0, 0.25, 0.14), (3.01, 0.12, 0.07)], 0.9, 0.34, 0.03, 0.002), struck(NOTE(95), [(1.0, 1.0, 0.26), (2.0, 0.2, 0.1)], 0.8, 0.22, 0.085, 0.002), T('sine', 128, 44, 0.26, 1.1)],
    # your guard gone: the hum sags and stutters out, sparks
    'duel_break': lambda: blades(9942, 0.8, 0.95) + [beam(0.75, lambda t: 172 - 118 * smooth(t / 0.55), lambda t: 0.95 * math.exp(-t / 0.3) * (0.55 + 0.45 * (1.0 if math.sin(2 * math.pi * (17 - 9 * t) * t) > -0.2 else 0.0)), 0.02), NO(9946, 0.3, 'lowpass', 900, 160, 0.7, 1.2, 0.01)] + crackle(9947, 0.7, 70.0, 0.5, 0.05, 3000.0),
    'duel_tell': lambda: [beam(0.42, lambda t: 96 + 118 * smooth(t / 0.36), lambda t: 0.75 * smooth(t / 0.2) * min(1.0, (0.42 - t) / 0.07)), struck(NOTE(91), [(1.0, 1.0, 0.09), (2.0, 0.3, 0.05)], 0.4, 0.26, 0.02, 0.003)],
    'duel_tell_red': lambda: [beam(0.72, lambda t: 62 + 92 * smooth(t / 0.66), lambda t: 1.0 * smooth(t / 0.4) * (0.62 + 0.38 * math.sin(2 * math.pi * 23 * t)) * min(1.0, (0.72 - t) / 0.08))]
        + [l for f, d in ((NOTE(79), 0.0), (NOTE(75), 0.13)) for l in (struck(f, [(1.0, 1.0, 0.1), (2.0, 0.45, 0.06), (3.0, 0.3, 0.04)], 0.34, 0.36, d, 0.003), T('square', f * 0.5, f * 0.5, 0.09, 0.13, d))],
    'duel_dash': lambda: [beam(0.62, lambda t: 88 + 150 * BUMP(t, 0.17, 0.08) - 30 * smooth((t - 0.2) / 0.3), lambda t: 1.15 * (0.2 * min(1.0, t / 0.03) + BUMP(t, 0.17, 0.09)) * math.exp(-max(0.0, t - 0.2) / 0.14))] + rush(9952, 0.5, 420, 2300, 1.6, 0.36) + [NO(9956, 0.05, 'lowpass', 700, 200, 0.8, 1.4)],
    'duel_whirl': lambda: [beam(1.15, lambda t: 90 + 78 * max(0.0, math.sin(2 * math.pi * 2.15 * t - 0.6)) ** 1.5, lambda t: 0.95 * (0.25 + 0.75 * max(0.0, math.sin(2 * math.pi * 2.15 * t - 0.6)) ** 1.5) * min(1.0, t / 0.05) * min(1.0, (1.15 - t) / 0.2))]
        + [swept(9960 + k, 1.15, 'bandpass', 0.9, lambda t, a=a: 420 + 1500 * BUMP(t, a, 0.08), lambda t, a=a: 1.2 * BUMP(t, a, 0.075)) for k, a in enumerate((0.16, 0.625, 1.0))],
    'duel_slam': lambda: thud(9966, 1.15, 96, 34, 0.36, 700.0) + [NO(9968, 0.03, 'bandpass', 2400, 1100, 0.8, 1.6), NO(9969, 0.26, 'lowpass', 1500, 200, 0.7, 1.2)] + crackle(9970, 0.5, 80.0, 0.5, 0.01, 3300.0),
    # your blade caught on his crossed two and thrown back (튕김, 1.121.0): the clash with a knock under it, your own hum flung up and
    # sagging away with the shudder of the blow still in it, the air of the blade going back, and once more as it is gathered in
    **takes('duel_thrown', lambda s, h: blades(s, 0.92 * h, 1.05) + [T('sine', 128 * h, 46, 0.2, 1.15), beam(0.62, lambda t: h * (76 + 150 * math.exp(-t / 0.06) + 16 * BUMP(t, 0.42, 0.09)), lambda t: (1.05 * math.exp(-t / 0.13) + 0.3 * BUMP(t, 0.42, 0.09)) * (0.62 + 0.38 * math.cos(2 * math.pi * 26 * t)) * min(1.0, t / 0.006)),
        swept(s + 3, 0.34, 'bandpass', 0.9, lambda t: h * (620 + 1500 * BUMP(t, 0.075, 0.05)), lambda t: 1.0 * BUMP(t, 0.085, 0.045))], (9974, 1.0), (9978, 1.08), (9982, 0.93)),
}
SOUNDS.update(DUEL)
out_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds'); os.makedirs(out_dir, exist_ok=True)
only = sys.argv[1:]
for name in only:
    if name not in SOUNDS: sys.exit('no such sound: ' + name)
# every sound is worked out in this order whatever is asked for (each takes its noise after the one before), so each keeps
# the noise it has had since it was made
random.seed(SEED)
for _ in range(SKIP): random.random()
worked = [(name, recipe()) for name, recipe in SOUNDS.items()]
made = 0
for name, layers in worked:
    if only and name not in only: continue
    n = max(int(d * SR) + len(s) for d, s in layers); mix = [0.0] * n
    for d, s in layers:
        o = int(d * SR)
        for i, v in enumerate(s): mix[o + i] += v
    # the browser game runs everything through a compressor; here a soft limit keeps the loud ones from clipping
    data = b''.join(struct.pack('<h', int(round(max(-1.0, min(1.0, math.tanh(v * 0.55))) * SCALE * 32767))) for v in mix)
    with wave.open(os.path.join(out_dir, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data)
    made += 1
print(made, 'sounds, stored at', SCALE, 'of full level')
