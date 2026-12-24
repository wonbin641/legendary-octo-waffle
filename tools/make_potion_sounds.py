#!/usr/bin/env python3
"""작아지는 약과 돌아오는 약의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "주인공은 이제 아이템을 사용하면 키가 10분의1로 작아지고
돌아오는 약을 사용하면 다시 돌아온다").
- pot_pop: 코르크가 뽑힐 때        - pot_gulp: 꿀꺽 삼킬 때        - pot_set: 빈 유리병을 바닥에 내려놓을 때
- pot_shrink: 작아지는 2.2초(높은 데서 낮은 데로 흘러내리는 하프와 유리 소리, 피어오르는 연기, 끝에 조그만 종 둘)
- pot_grow: 커지는 2.2초(낮은 데서 높은 데로 차오르는 하프와 관악기, 몸이 불어나는 울림, 끝에 밝은 화음)
작아지는 소리와 커지는 소리는 몸의 크기가 바뀌기 시작하는 순간(약을 마시고 2.4초 뒤, Potion.GROW)에 틀고, 다 바뀌는 순간(2.2초 뒤)에
맺습니다. 악기는 make_music.py와 make_realm_music.py의 것, 유리와 잡음은 make_drone_sounds.py의 것입니다.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트 44.1 kHz, render_sounds.js와 같이 절반 크기로 적습니다.
  python3 tools/make_potion_sounds.py              # 모두 (몇 초)
  python3 tools/make_potion_sounds.py pot_grow     # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys, wave
import numpy as np
from scipy import signal
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_music as mm
import make_realm_music as rm
from make_drone_sounds import SR, TAU, band, modes, add, level, loudest, rms, db, finish

OUT = os.environ.get('PS_OUT') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')   # (PS_OUT: somewhere else, to listen first)
SPAN = 2.2                        # how long the change takes (s): Potion.GROW

def gen(seed): return np.random.default_rng(seed)
def T(n): return np.arange(n) / SR
def secs(s): return np.zeros(int(s * SR))
def note(s): return mm.hz(mm.midi(s))
def tuned(y): return signal.resample_poly(y, SR, mm.SR) if mm.SR != SR else y
def noise(rng, n, lo, hi, tau, att=0.0004, order=2):
    """a band of noise dying away, its power 1 as it begins"""
    b = band(rng.standard_normal(n + 400), lo, hi, order)[400:]; t = T(n); return b / rms(b) * np.exp(-t / tau) * np.minimum(1.0, t / att)
def slide(n, f, a): return np.sin(TAU * np.cumsum(f) / SR) * a
def room(rng, x, wet, rt=0.9):
    """a small bright place about it"""
    n = int(rt * 1.1 * SR); t = T(n); h = band(rng.standard_normal(n), 300, 7000) * np.exp(-6.9 * t / rt) * np.clip((t - 0.012) / 0.03, 0, 1); h /= np.sqrt(np.sum(h * h))
    for at, g in [(0.011, 0.30), (0.019, 0.24), (0.031, 0.19), (0.047, 0.14)]: h[int(at * SR)] += g * rng.choice([-1.0, 1.0])
    return x + wet * signal.fftconvolve(x, h)[:len(x)]

def pop():
    """the cork twisted (a squeak), then out: the air in the neck rings as it opens; a little fizz comes up after it"""
    rng = gen(7101); x = secs(0.62); n = len(x); t = T(n); at = 0.055
    for k in range(9): add(x, noise(rng, 300, 1500 + 160 * k, 5200, 0.0012) * 0.10 * (0.5 + 0.08 * k), 0.004 + 0.0052 * k)
    m = int(0.16 * SR); u = T(m); f = 640 + 760 * (1 - np.exp(-u / 0.011)); add(x, slide(m, f, np.exp(-u / 0.020) * np.minimum(1, u / 0.0008)) * 1.25, at)
    add(x, slide(m, 210 - 90 * np.minimum(1, u / 0.03), np.exp(-u / 0.024)) * 0.9, at); add(x, noise(rng, m, 700, 9000, 0.0050) * 0.42, at); add(x, noise(rng, m, 2500, 14000, 0.0016) * 0.35, at)
    for _ in range(70):   # (the fizz)
        s = at + 0.03 + rng.exponential(0.13)
        if s < 0.58: m = int(0.010 * SR); u = T(m); f0 = rng.uniform(2600, 7800); add(x, slide(m, f0 * (1 + 6 * u), np.exp(-u / rng.uniform(0.0008, 0.0024))) * rng.uniform(0.02, 0.09), s)
    return level(finish(room(rng, x, 0.22, 0.45), 0.08), -19.0)

def gulp():
    """a mouthful going down: the throat shuts, opens, and what is in it goes on"""
    rng = gen(7102); x = secs(0.30); at = 0.012
    for f0, f1, d, g, s in [(210, 455, 0.075, 1.0, 0.0), (165, 300, 0.095, 0.75, 0.094)]:
        m = int(d * SR); u = T(m) / d; add(x, slide(m, f0 + (f1 - f0) * u ** 1.6, np.sin(np.pi * u ** 0.6) ** 1.4) * g, at + s); add(x, slide(m, 2.02 * (f0 + (f1 - f0) * u ** 1.6), np.sin(np.pi * u ** 0.6) ** 2) * g * 0.28, at + s)
        b = band(rng.standard_normal(m), 350, 1500); add(x, b / rms(b) * np.sin(np.pi * u) ** 2 * 0.13 * g, at + s)
    add(x, noise(rng, 900, 500, 2600, 0.0022) * 0.30, at + 0.002); add(x, noise(rng, 900, 400, 1900, 0.0030) * 0.22, at + 0.098)
    return level(finish(band(x, 90, 5200), 0.05), -22.5)

def set_down():
    """an empty flask put down: its foot on the ground, once and a touch more, its glass ringing"""
    rng = gen(7103); x = secs(0.75)
    for at, g in [(0.004, 1.0), (0.062, 0.34), (0.098, 0.12)]:
        n = int(0.6 * SR); f = np.array([1890, 2960, 4480, 6350, 8700]) * (1 + rng.uniform(-0.004, 0.004)); add(x, modes(n, f, [0.115, 0.080, 0.050, 0.028, 0.014], [0.55, 1.0, 0.6, 0.35, 0.22], rng) * 0.45, at, g)
        add(x, noise(rng, 2000, 1800, 13000, 0.0011) * 0.5, at, g); add(x, modes(3000, [260, 420], [0.012, 0.008], [0.9, 0.6], rng), at, g)
    return level(finish(room(rng, x, 0.20, 0.5), 0.2), -21.0)

LADDER = 'C D E G A'.split()
def ladder(lo, hi):
    out = [n + str(o) for o in range(lo, hi + 1) for n in LADDER]; return out + ['C' + str(hi + 1)]
def sparkle(rng, x, at, g, octs=(6, 7)): add(x, tuned(mm.v_glock(note(rng.choice(LADDER) + str(rng.integers(octs[0], octs[1] + 1))), 0.3, 1.0))[:int(0.9 * SR)], at, g)

def shrink():
    rng = gen(7110); mm.RNG = gen(7111); rm.RNG = gen(7112); x = secs(SPAN + 1.0); n = len(x); t = T(n); k = np.clip(t / SPAN, 0, 1)
    run = ladder(4, 6)[::-1]; N = len(run)
    for i, s in enumerate(run):   # (down it goes, faster in the middle where the body does)
        u = i / (N - 1); at = 0.06 + (SPAN - 0.30) * (u + 0.10 * np.sin(TAU * u)); v = 0.55 + 0.45 * np.sin(np.pi * u)
        add(x, tuned(rm.v_harp(note(s), 0.4, 0.5)), at, 0.42 * v); add(x, tuned(mm.v_glock(note(s) * 2, 0.2, 0.5)), at + 0.012, 0.10 * v)
    for s, d in [('C6', 0.0), ('G5', 0.35), ('E5', 0.75), ('C5', 1.15)]: add(x, tuned(rm.v_glass(note(s), 0.75, 0.6)), d, 0.20)
    w = band(rng.standard_normal(n), 260, 900); hi = band(rng.standard_normal(n), 900, 3800); e = np.sin(np.pi * np.clip(t / (SPAN + 0.35), 0, 1)) ** 1.3
    x += (w / rms(w) * 0.085 + hi / rms(hi) * 0.045) * e * (1 + 0.45 * np.sin(TAU * np.cumsum(2.2 + 3.4 * k) / SR))   # (the smoke going round)
    x += slide(n, 150 * 0.36 ** k, 0.26 * np.sin(np.pi * np.clip(t / SPAN, 0, 1)) ** 1.2)
    for _ in range(26): at = SPAN * rng.beta(1.3, 1.6); sparkle(rng, x, at, rng.uniform(0.02, 0.07))
    add(x, tuned(mm.v_glock(note('G6'), 0.4, 1.0)), SPAN, 0.24); add(x, tuned(mm.v_glock(note('C7'), 0.5, 1.0)), SPAN + 0.115, 0.28)   # (so small)
    return level(finish(room(rng, x, 0.34, 1.0), 0.45), -20.5)

def grow():
    rng = gen(7120); mm.RNG = gen(7121); rm.RNG = gen(7122); x = secs(SPAN + 1.3); n = len(x); t = T(n); k = np.clip(t / SPAN, 0, 1)
    run = ladder(3, 6); N = len(run)
    for i, s in enumerate(run):
        u = i / (N - 1); at = 0.04 + (SPAN - 0.16) * u ** 0.86; add(x, tuned(rm.v_harp(note(s), 0.4, 0.7)), at, 0.20 + 0.26 * u)
    m = int((SPAN + 0.5) * SR); u = T(m); swell = np.interp(u, [0, 0.5, SPAN - 0.12, SPAN + 0.08, SPAN + 0.5], [0.0, 0.10, 0.95, 0.80, 0.0]) ** 1.25
    for s, g in [('C3', 0.55), ('G3', 0.50), ('E4', 0.34), ('C4', 0.45)]: y = tuned(rm.v_brass(note(s), SPAN + 0.4, 0.75, 3)); y = y[:m]; add(x, y * swell[:len(y)], 0.0, g * 0.55)
    w = band(rng.standard_normal(n), 180, 700); hi = band(rng.standard_normal(n), 900, 5200); e = np.where(t < SPAN, k ** 1.7, np.exp(-(t - SPAN) / 0.10))
    x += (w / rms(w) * 0.10 + hi / rms(hi) * 0.055 * k) * e * (1 + 0.35 * np.sin(TAU * np.cumsum(5.0 - 2.4 * k) / SR))
    x += slide(n, 42 * 2.3 ** k, 0.40 * np.where(t < SPAN, k ** 0.8, np.exp(-(t - SPAN) / 0.12)))
    for _ in range(30): at = SPAN * rng.beta(2.4, 1.2); sparkle(rng, x, at, rng.uniform(0.02, 0.07), (5, 7))
    for s, g in [('C4', 0.34), ('G4', 0.30), ('C5', 0.30), ('E5', 0.26), ('G5', 0.20)]: add(x, tuned(rm.v_harp(note(s), 1.0, 0.8)), SPAN, g)
    add(x, tuned(mm.v_glock(note('C6'), 0.6, 1.0)), SPAN, 0.24); add(x, tuned(mm.v_glock(note('E6'), 0.6, 1.0)), SPAN + 0.03, 0.14); add(x, noise(rng, int(0.2 * SR), 60, 240, 0.045) * 0.5, SPAN)   # (his feet, as heavy as they were)
    return level(finish(room(rng, x, 0.30, 1.1), 0.5), -18.5)

MADE = {'pot_pop': pop, 'pot_gulp': gulp, 'pot_set': set_down, 'pot_shrink': shrink, 'pot_grow': grow}

def write(name, x):
    k = 20; x = x.copy(); x[:k] *= np.sin(np.linspace(0, np.pi / 2, k)) ** 2   # (from nothing, not from a step)
    if np.abs(x).max() > 0.98: raise SystemExit('%s: too loud (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())
    return x

def main():
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        x = write(name, f()); print('%-12s %5.2f s  가장 큰 값 %.2f  평균 %6.1f dB  귀에 가장 크게 들리는 0.05초 %.1f dB' % (name, len(x) / SR, np.abs(x).max(), 20 * np.log10(rms(x)), loudest(x)), flush=True)

if __name__ == '__main__': main()
