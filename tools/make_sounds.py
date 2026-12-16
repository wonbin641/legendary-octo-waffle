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
