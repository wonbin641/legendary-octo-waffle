#!/usr/bin/env python3
"""스테이지 2-2 '시체 거인'의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "울부짖을때 온 몸의 좀비들이 같이 울부짖어서 무리의
울부짖음이 되게해", "주변 좀비들을 잡아먹으면서 체력을 회복해. … 바로 이렇게 말이야").
- 울부짖음: cl_inhale(수백 개의 목이 숨을 들이켬) → cl_roar(거인의 목소리에 온몸의 머리들이 하나씩 이어 받아 예순이 넘게 겹침)
  + cl_pack_l·cl_pack_r(양쪽의 무리: 게임이 왼쪽과 오른쪽에서 따로 틀어 넓게 들림) + cl_scream(주위 좀비 하나하나가 제자리에서 따라 지름).
- 먹기: cl_groan(허리를 숙임), cl_grab(움켜쥔 좀비들의 비명과 젖은 살), cl_crunch(뼈), cl_chew(씹기), cl_gulp(삼킴).
- 싸움: cl_wake, cl_murmur(온몸의 머리들이 웅얼거리는 바탕, 이음매 없이 도는 8초), cl_hurt, cl_death, cl_step, cl_fall, cl_swing,
  cl_slam, cl_tear, cl_car, cl_debris.
- 폐허: cl_thunder1(멀리), cl_thunder2(가까이), cl_rain(비와 바람과 먼 불, 이음매 없이 도는 7초).
거인의 울부짖음과 먹는 소리의 음색(높이마다의 세기, 떨리는 빠르기)은 주인이 보낸 영상의 소리를 재서 맞췄습니다(측정값만 쓰고
영상의 소리는 넣지 않았습니다). 목소리는 make_zombie_sounds.py의 것(성대의 떨림을 입 모양의 공명에 통과)이고, 거인은 목이
두 배 가까이 길어 공명이 낮습니다. 난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 22.05 kHz(유리와 비만 44.1)
모노 16비트, 절반 크기로 적습니다.
  python3 tools/make_colossus_sounds.py           # 모두 (1분쯤)
  python3 tools/make_colossus_sounds.py cl_roar   # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다. (ZS_OUT: 다른 폴더에 먼저 만들어 볼 때)"""
import os, sys, wave
import numpy as np
from scipy import signal
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_zombie_sounds as Z
from make_zombie_sounds import SR, voice
from make_drone_sounds import quiet_seam
from make_rampart_sounds import lp, hp, bp, one

TAU = 2 * np.pi
def rms(x): return np.sqrt(np.mean(x ** 2)) + 1e-9
def unit(x): return x / rms(x)
def sec(d): return np.arange(int(d * SR)) / SR
def add(y, x, at, g=1.0):
    s = max(int(at * SR), 0); m = min(len(x), len(y) - s)
    if m > 0: y[s:s + m] += x[:m] * g
def shut(y, d=0.08):
    """its end brought to nothing"""
    n = min(int(d * SR), len(y)); y = y.copy(); y[-n:] *= np.linspace(1, 0, n) ** 1.5; return y

# ---------------------------------------------------------------------------------------------- the place: a street of ruins
def city(x, rng, wet=0.5, tail=1.5, slaps=4):
    """what the towers give back: a few slaps, each duller, then what is left of it going round among them"""
    n = int(tail * SR); out = np.concatenate([x, np.zeros(n)]); t = np.arange(n) / SR
    for i in range(slaps):
        d = rng.uniform(0.07, 0.42); e = lp(x, rng.uniform(1100, 2200)); s = int(d * SR); m = min(len(e), len(out) - s); out[s:s + m] += e[:m] * wet * rng.uniform(0.3, 0.6) * (1.0 - d)
    ir = lp(rng.normal(0, 1, n), 1500) * np.exp(-t / (tail * 0.27)) * np.minimum(1.0, t / 0.05); ir /= np.sqrt(np.sum(ir ** 2)); r = signal.fftconvolve(x, ir)
    out[:len(r)] += wet * r
    return shut(out, tail * 0.5)

# ---------------------------------------------------------------------------------------------- voices
def giant(rng, dur, pitch, path, heads=((46, 1.0), (54, 0.9), (69, 0.6), (92, 0.45), (108, 0.3)), rates=(10.5, 24.5, 42.0), drive=2.2, tract=0.56, attack=0.2, release=0.7, low=2300, breath=0.2, fry=None, gurgle=16):
    """his own throat: several cords at once, none in tune, through a throat nearly twice as long as a man's, torn"""
    y = np.zeros(int(dur * SR))
    for i, (f, g) in enumerate(heads):
        w = rng.uniform(0.96, 1.04); ph = rng.uniform(0, 6)
        v = voice(int(rng.integers(1 << 30)), dur, lambda u, f=f, w=w, ph=ph: f * w * pitch(u) * (1 + 0.02 * np.sin(23 * u + ph)), path, tract=tract * rng.uniform(0.92, 1.1), growl=0.62, growl_hz=rates[i % len(rates)] * rng.uniform(0.94, 1.06), fry=fry or (lambda u: max(0.0, u - 0.75) * 1.4), double=lambda u: 0.5,
                  gurgle=gurgle, attack=attack, release=release, breath=breath, low=low)
        y += unit(v) * g
    y = np.tanh(unit(y) * drive) / drive
    return unit(y)

def scream(rng, dur=(0.9, 2.0), lo=170, hi=400, low=5200, clear=0.0):
    """one of the dead on him, its jaw as wide as it goes: up at once, held, torn, breaking now and then, sinking (clear: 1 one you
    make out among the rest, its note plain in it; 0 one of the crowd, mostly throat)"""
    d = rng.uniform(*dur); f = rng.uniform(lo, hi); up = rng.uniform(0.2, 0.5); at = rng.uniform(0.1, 0.35); fall = rng.uniform(0.15, 0.5); br = rng.uniform(0.3, 0.9) if rng.random() < 0.4 else 9.0; kn = np.cumsum(rng.normal(0, 0.016, int(d * 11) + 3)); kn -= np.linspace(kn[0], kn[-1], len(kn)); ku = np.linspace(0, 1, len(kn))   # (its note never holds still, and never sings either)
    def pitch(u):
        p = 1.0 - up + up * np.sin(min(u / at, 1.0) * np.pi * 0.5) - fall * max(0.0, (u - 0.5) / 0.5) ** 1.4 + np.interp(u, ku, kn)
        return f * p * (0.6 if br < u < br + 0.06 else 1.0)
    n = int(d * SR); t = np.arange(n) / SR; k = 1.0 - clear; db = rng.uniform(0.1, 0.35) + 0.4 * k
    src = Z.glottis(rng, d, pitch, jitter=0.006 + 0.02 * k, shimmer=0.05 + 0.1 * k, fry=lambda u: 0.07 * k + max(0.0, u - 0.8) * 1.3, double=lambda u: db, breath=0.06 + 0.26 * k)
    hz = rng.uniform(34, 74); g = rng.uniform(0.2, 0.35) + 0.3 * k; src *= 1.0 - g * (0.5 + 0.5 * np.sin(TAU * hz * t + 0.8 * np.sin(TAU * 2.7 * t) + rng.uniform(0, 6)))
    F, B = Z.vowel_track([(0, 'e'), (0.12, 'a'), (0.6, rng.choice(['a', 'a', 'e'])), (1.0, rng.choice(['a', 'e', 'r']))], n, rng.uniform(0.95, 1.2))
    y = Z.resonate(src, F, B * 1.3); y = np.tanh(unit(y) * (1.5 + 0.5 * k) + 0.4); y = y + 1.6 * bp(y, 1500, 4600)   # (torn; and what carries of a scream is up there)
    y = lp(hp(y, 180), low, 3)
    return unit(y * Z.envelope(n, rng.uniform(0.03, 0.09), rng.uniform(0.2, 0.45)))

def pack(rng, dur, count, t0, t1, scr=0.6, near=(0.25, 1.0), long=(0.9, 2.1)):
    """so many of them, each in its own time between t0 and t1, screams for the most part, groans and growls the rest"""
    y = np.zeros(int(dur * SR))
    for i in range(count):
        v = scream(rng, long) if rng.random() < scr else one(rng, 88, 190, (1.0, 2.2), 3400)
        s = t0 + (t1 - t0) * rng.beta(1.15, 1.35); add(y, v, min(s, dur - len(v) / SR), rng.uniform(*near) ** 1.6)
    return y

def solo(rng, dur, count, t0, t1, loud, lo=185, hi=560):
    """those you make out over the rest: one after another, each at a height of its own, near you (the street gives little of them back)"""
    y = np.zeros(int(dur * SR)); order = rng.permutation(count)
    for i in range(count): f = lo * (hi / lo) ** ((order[i] + 0.5) / count); add(y, scream(rng, (1.1, 2.1), f * 0.97, f * 1.03, clear=1.0), t0 + (t1 - t0) * i / max(count - 1, 1) + rng.uniform(-0.07, 0.07), rng.uniform(0.45, 1.0))
    e = lp(y, 2400); s = int(0.17 * SR); y[s:] += e[:-s] * 0.22; s = int(0.29 * SR); y[s:] += e[:-s] * 0.14
    return y * loud * 0.5
def roar(seed):
    """he begins; within a breath those on him take it up, one after another, till it is a pack's; he stops, and the last of them
    have not done yet"""
    rng = np.random.default_rng(seed); D = 4.6; t = sec(D)
    def pitch(u): return 0.74 + 0.42 * np.sin(np.pi * min(u * 1.7, 1.0) * 0.5 + 0.0) - 0.34 * max(0.0, u - 0.62) / 0.38
    h = giant(rng, 4.1, pitch, [(0, 'u'), (0.07, 'o'), (0.16, 'a'), (0.72, 'a'), (0.9, 'o'), (1, 'u')], attack=0.16, release=0.75)
    y = np.zeros(len(t)); add(y, h, 0.05, 1.0)
    fl = lp(np.abs(rng.normal(0, 1, len(t))), 9); fl = fl / fl.mean()
    env = np.clip((t - 0.1) / 0.3, 0, 1) * np.clip((4.0 - t) / 0.7, 0, 1)
    y += np.sin(TAU * np.cumsum(54 + 5 * np.sin(TAU * 0.6 * t)) / SR) * env * (0.45 + 0.35 * fl) * 0.62   # (what you feel of it)
    y += unit(bp(rng.normal(0, 1, len(t)), 170, 620)) * env * (0.5 + 0.5 * np.sin(TAU * 10.8 * t + 0.8 * np.sin(TAU * 1.3 * t))) * 0.42   # (all that breath)
    y += unit(pack(rng, D, 32, 0.35, 2.35, 0.45)) * 0.36 * np.clip((t - 0.15) / 0.8, 0.12, 1)
    return hp(city(y, rng, 0.4, 1.3) + solo(rng, D + 1.3, 8, 0.32, 2.9, 1.05), 32)

def packs(seed):
    """the pack alone, as it is on one of his shoulders"""
    rng = np.random.default_rng(seed); y = unit(pack(rng, 3.9, 14, 0.0, 2.2, 0.4)) * 0.3
    return hp(city(lp(y, 4600), rng, 0.4, 0.9) + solo(rng, 4.8, 5, 0.02, 2.5, 1.1), 110)

def inhale(seed):
    """all of them drawing breath: the air going in over wet throats, higher as they fill"""
    rng = np.random.default_rng(seed); D = 1.5; t = sec(D); y = np.zeros(len(t))
    for i in range(16):
        s = rng.uniform(0, 0.35); L = int(rng.uniform(0.75, 1.1) * SR); L = min(L, len(t) - int(s * SR)); u = np.linspace(0, 1, L); n = rng.normal(0, 1, L); f0 = rng.uniform(260, 700); k = rng.uniform(1.3, 2.0)
        F = np.vstack([f0 * (1 + (k - 1) * u), f0 * 2.6 * (1 + (k - 1) * u), f0 * 4.3 * (1 + 0.4 * u)]); B = np.vstack([np.full(L, 130.0), np.full(L, 230.0), np.full(L, 420.0)])
        v = Z.resonate(n, F, B); rat = 1 - 0.55 * (0.5 + 0.5 * np.sin(TAU * rng.uniform(17, 34) * np.arange(L) / SR + rng.uniform(0, 6)))
        add(y, unit(v) * rat * np.sin(np.pi * u ** 1.5) ** 1.2, s, rng.uniform(0.4, 1.0))
    e = np.clip(t / 0.9, 0, 1) ** 1.4 * np.clip((D - t) / 0.16, 0, 1)
    y = unit(y) * e + unit(bp(rng.normal(0, 1, len(t)), 120, 420)) * e * 0.55 + unit(Z.bubbles(rng, len(t), 26, 0.1, 0.9, 1.0, 160, 520)) * 0.3
    return hp(city(y, rng, 0.25, 0.4, 2), 60)

def hurt(seed, k=1.0, D=1.05):
    """struck where it tells: his own bark of it, and those about the wound"""
    rng = np.random.default_rng(seed)
    y = giant(rng, D, lambda u: k * (1.28 - 0.5 * u), [(0, 'e'), (0.12, 'a'), (0.6, 'a'), (1, 'o')], attack=0.03, release=0.45, drive=2.6)
    y = y * np.exp(-1.1 * np.linspace(0, 1, len(y))); y = np.concatenate([y, np.zeros(int(0.25 * SR))])
    y += unit(pack(rng, len(y) / SR, 9, 0.0, 0.35, 0.8, (0.3, 1.0), (0.5, 0.9))) * 0.5
    return hp(city(y, rng, 0.4, 0.7, 3), 34)

def death(seed):
    """the last of it: he goes up to the top of his voice, breaks, sinks to a rattle; those on him fall silent one by one"""
    rng = np.random.default_rng(seed); D = 6.2; t = sec(D)
    def pitch(u): return (0.9 + 0.55 * min(u / 0.12, 1.0)) * (1 - 0.68 * max(0.0, (u - 0.14) / 0.86) ** 0.8)
    h = giant(rng, 5.4, pitch, [(0, 'o'), (0.06, 'a'), (0.45, 'a'), (0.7, 'o'), (1, 'u')], attack=0.06, release=1.8, fry=lambda u: max(0.0, u - 0.35) * 1.3, gurgle=46)
    y = np.zeros(len(t)); add(y, h, 0.0); fall = np.clip(1.12 - t / 5.6, 0, 1) ** 1.2; y *= fall
    y += np.sin(TAU * np.cumsum(58 - 4.5 * t) / SR) * np.clip(t / 0.1, 0, 1) * fall * 0.5
    p = np.zeros(len(t))
    for i in range(46):   # (thinner and thinner)
        s = 3.9 * rng.beta(0.9, 1.9); v = scream(rng, (0.8, 1.7), 150, 380) if rng.random() < 0.55 else one(rng, 70, 150, (1.0, 2.0), 3000); add(p, v, s, rng.uniform(0.25, 1.0) * (1 - 0.11 * s))
    y += unit(p) * 0.7
    return hp(city(y, rng, 0.5, 1.4), 30)

def wake(seed):
    """the heap of them stirs: a groan here and there, more, all; flesh sliding on flesh; he gathers it into one low note"""
    rng = np.random.default_rng(seed); D = 4.4; t = sec(D); y = np.zeros(len(t))
    for i in range(44): s = 3.2 * rng.beta(1.9, 1.1); add(y, one(rng, 62, 140, (0.9, 2.1), 2600), s, rng.uniform(0.2, 1.0) * (0.35 + 0.65 * s / 3.2))
    y = unit(y); h = giant(rng, 2.9, lambda u: 0.62 + 0.4 * u, [(0, 'u'), (0.5, 'o'), (1, 'a')], attack=1.6, release=0.5, low=1700); add(y, h, 1.45, 0.85)
    y += unit(slide(rng, D, 26)) * 0.35 * np.clip(t / 1.2, 0, 1)
    return hp(city(y, rng, 0.4, 0.8, 3), 34)

def groan(seed, k=1.0):
    """stooping over them: low, hungry, a rattle in it"""
    rng = np.random.default_rng(seed)
    y = giant(rng, 1.45, lambda u: k * (0.72 + 0.2 * np.sin(np.pi * u) - 0.1 * u), [(0, 'u'), (0.4, 'o'), (0.7, 'e'), (1, 'u')], attack=0.25, release=0.5, low=1500, rates=(13.0, 19.0, 27.0), gurgle=30, breath=0.3)
    y = np.concatenate([y, np.zeros(int(0.1 * SR))]); y += unit(pack(rng, len(y) / SR, 6, 0.1, 0.6, 0.0, (0.3, 0.8), (0.7, 1.0))) * 0.35
    return hp(city(y, rng, 0.3, 0.5, 2), 36)

def murmur(seed):
    """all over him, all the time: they mumble, moan, gurgle and click their teeth, going round without a seam"""
    rng = np.random.default_rng(seed); T = 8.0; n = int(T * SR); y = np.zeros(n)
    def put(x, at, g): np.add.at(y, (int(at * SR) + np.arange(len(x))) % n, x * g)
    for i in range(40): put(one(rng, 58, 128, (0.9, 2.6), 2100), rng.uniform(0, T), rng.uniform(0.2, 0.75) * (1.0 if i % 8 else 1.6))
    for i in range(9): put(giant(rng, rng.uniform(1.4, 2.6), lambda u: 0.7 + 0.12 * np.sin(np.pi * u), [(0, 'u'), (0.5, 'o'), (1, 'u')], heads=((44, 1.0), (57, 0.7)), attack=0.5, release=0.7, low=900), rng.uniform(0, T), 0.7)
    for i in range(26): L = int(0.4 * SR); put(Z.bubbles(rng, L, 8, 0.0, 0.9, 1.0, 170, 620), rng.uniform(0, T), rng.uniform(1.2, 3.6))
    for i in range(34): L = int(0.02 * SR); u = np.arange(L) / SR; put(np.sin(TAU * rng.uniform(1500, 2900) * u) * np.exp(-u / 0.0022), rng.uniform(0, T), rng.uniform(0.5, 1.6))   # (teeth)
    q = hp(lp(np.tile(y, 3), 2600), 45)
    return quiet_seam(q[n:2 * n])

# ---------------------------------------------------------------------------------------------- flesh
def slide(rng, D, count):
    y = np.zeros(int(D * SR))
    for i in range(count):
        L = int(rng.uniform(0.12, 0.5) * SR); u = np.linspace(0, 1, L); add(y, bp(rng.normal(0, 1, L), 160, rng.uniform(700, 1900)) * np.sin(np.pi * u) ** 2, rng.uniform(0, D - L / SR), rng.uniform(0.3, 1.0))
    return y
def wet(rng, D, f0, f1, tau, bw, g=1.0, jit=70):
    """a band of noise sweeping down, its loudness uneven: something wet giving way"""
    n = int(D * SR); t = np.arange(n) / SR; x = rng.normal(0, 1, n); out = np.zeros(n); zi = np.zeros(2); blk = 64
    for s in range(0, n, blk):
        fc = f1 + (f0 - f1) * np.exp(-t[s] / tau); r = np.exp(-np.pi * bw / SR); b1 = 2 * r * np.cos(TAU * fc / SR); b2 = -r * r; seg, zi = signal.lfilter([1 - b1 - b2], [1.0, -b1, -b2], x[s:s + blk], zi=zi); out[s:s + blk] = seg
    j = lp(np.abs(rng.normal(0, 1, n)), jit, 1); j /= j.mean()
    return unit(out) * np.minimum(1, t / 0.006) * np.clip((D - t) / (D * 0.5), 0, 1) ** 1.2 * (0.15 + 0.85 * j ** 1.6) * g
def spit(rng, D, count):
    """strings of it parting: small, bright, wet ticks"""
    y = np.zeros(int(D * SR))
    for i in range(count):
        L = int(0.014 * SR); u = np.arange(L) / SR; f = rng.uniform(1700, 5200); add(y, np.sin(TAU * f * (1 + 0.7 * u / 0.014) * u) * np.exp(-u / rng.uniform(0.0012, 0.0035)), rng.uniform(0, D - 0.02), rng.uniform(0.2, 1.0))
    return y
def bone(rng, k=1.0):
    """a bone going: a dry crack, short knocks of its own in it"""
    L = int(0.05 * SR); u = np.arange(L) / SR; y = hp(rng.normal(0, 1, L), 1500) * np.exp(-u / 0.0014) * 0.9
    for f, tau in ((760, 0.008), (1330, 0.006), (2140, 0.004), (3300, 0.0025)): y += np.sin(TAU * f * k * rng.uniform(0.9, 1.1) * u + rng.uniform(0, 6)) * np.exp(-u / tau) * rng.uniform(0.25, 0.6)
    return y

def grab(seed):
    """his fist shuts on them: the slap and squeeze of it, their yells, cut short as it tightens"""
    rng = np.random.default_rng(seed); D = 1.5; y = np.zeros(int(D * SR))
    add(y, thud(rng, 0.3, 96, 40, 0.05), 0.0, 0.8); add(y, wet(rng, 0.5, 1300, 380, 0.1, 340), 0.01, 0.9); add(y, wet(rng, 0.7, 620, 240, 0.2, 200), 0.18, 0.7)
    for i in range(5): add(y, scream(rng, (0.45, 1.0), 230, 460), 0.05 + 0.09 * i + rng.uniform(0, 0.08), rng.uniform(0.45, 0.8))
    for i in range(4): add(y, bone(rng), rng.uniform(0.12, 0.6), rng.uniform(0.5, 1.1))
    return hp(city(y, rng, 0.25, 0.5, 2), 40)

def crunch(seed, k=1.0):
    """his teeth through them: bones, one after another and several at once, then what is wet"""
    rng = np.random.default_rng(seed); D = 0.95; y = np.zeros(int(D * SR))
    for i in range(int(rng.integers(9, 14))): add(y, bone(rng, k), 0.26 * rng.beta(1.0, 2.0), rng.uniform(0.35, 1.2))
    add(y, thud(rng, 0.25, 120 * k, 52 * k, 0.04), 0.0, 0.7); add(y, wet(rng, 0.6, 2600 * k, 700 * k, 0.12, 620), 0.02, 0.62); add(y, wet(rng, 0.75, 1150 * k, 420 * k, 0.15, 280), 0.05, 1.0); add(y, wet(rng, 0.6, 5200, 2300, 0.16, 1700, jit=90), 0.01, 0.5); add(y, spit(rng, 0.7, 26), 0.03, 0.8)
    for i in range(3): add(y, bone(rng, k * 0.8), rng.uniform(0.3, 0.6), rng.uniform(0.2, 0.5))
    return hp(city(y, rng, 0.2, 0.35, 2), 45)

def chew(seed, k=1.0):
    """chewing: jaw shut on it, dragged, a gristly click, his breath through it"""
    rng = np.random.default_rng(seed); D = 0.8; y = np.zeros(int(D * SR))
    add(y, wet(rng, 0.42, 900 * k, 480 * k, 0.08, 240, jit=48), 0.0, 1.0); add(y, wet(rng, 0.36, 520 * k, 760 * k, 0.14, 260, jit=36), 0.3, 0.7); add(y, wet(rng, 0.4, 2900, 1500, 0.1, 900, jit=60), 0.02, 0.3)
    add(y, wet(rng, 0.55, 4300, 2100, 0.16, 1500, jit=80), 0.03, 0.42); add(y, spit(rng, 0.65, 22), 0.02, 0.7)
    for i in range(3): add(y, bone(rng, 0.75 * k), rng.uniform(0.02, 0.45), rng.uniform(0.25, 0.7))
    add(y, unit(Z.bubbles(rng, int(0.7 * SR), 16, 0.0, 0.9, 1.0, 230, 900)), 0.03, 0.42); add(y, thud(rng, 0.2, 90, 48, 0.03), 0.0, 0.4)
    return hp(city(y, rng, 0.15, 0.3, 2), 50)

def gulp(seed):
    """down it goes: a great swallow, the throat closing over it, and a low sound of content"""
    rng = np.random.default_rng(seed); D = 2.0; y = np.zeros(int(D * SR)); L = int(0.34 * SR); u = np.arange(L) / SR
    f = 88 + 150 * np.exp(-((u - 0.13) / 0.07) ** 2); g = np.sin(TAU * np.cumsum(f) / SR) * np.sin(np.pi * np.clip(u / 0.34, 0, 1)) ** 1.2; add(y, np.tanh(g * 2.2), 0.0, 1.3)
    add(y, wet(rng, 0.4, 480, 210, 0.12, 170, jit=40), 0.04, 0.9); add(y, unit(Z.bubbles(rng, int(0.5 * SR), 14, 0.0, 0.9, 1.0, 140, 480)), 0.16, 0.5)
    h = giant(rng, 1.3, lambda u: 0.66 - 0.12 * u, [(0, 'o'), (0.4, 'e'), (1, 'u')], attack=0.2, release=0.7, low=1100, rates=(14.0, 21.0, 30.0), gurgle=22); add(y, h, 0.5, 0.75)
    return hp(city(y, rng, 0.25, 0.5, 2), 36)

# ---------------------------------------------------------------------------------------------- weight
def thud(rng, D, hi, lo, tau, drive=2.4):
    t = sec(D); f = hi * np.exp(-t / (tau * 0.6)) + lo; y = np.tanh(drive * np.sin(TAU * np.cumsum(f) / SR)) * np.exp(-t / tau) * np.minimum(1, t / 0.002)
    return y + lp(rng.normal(0, 1, len(t)), 340) * np.exp(-t / (tau * 0.7)) * 1.6
def grit(rng, D, count, spread, lo=500, hi=5200, big=0.0):
    """what is broken small, coming down again: each a tick or a knock of its own"""
    y = np.zeros(int(D * SR))
    for i in range(count):
        s = D * 0.92 * rng.beta(1.0, spread); L = int(rng.uniform(0.008, 0.035) * SR); u = np.arange(L) / SR; f = np.exp(rng.uniform(np.log(lo), np.log(hi)))
        x = (np.sin(TAU * f * u + rng.uniform(0, 6)) * 0.7 + bp(rng.normal(0, 1, L), f * 0.6, min(f * 1.7, 9500)) * 0.9) * np.exp(-u / rng.uniform(0.002, 0.009)); g = rng.uniform(0.1, 1.0) ** 2 * (1 - 0.7 * s / D)
        add(y, x, s, g)
        if rng.random() < big: add(y, thud(rng, 0.12, rng.uniform(120, 260), rng.uniform(60, 120), 0.018), s, g * 0.9)
    return y
def step(seed, k=1.0):
    """his foot: the road gives under it, the grit jumps, what is loose on the cars rattles; flesh spreads on the asphalt"""
    rng = np.random.default_rng(seed); D = 0.95; y = np.zeros(int(D * SR))
    add(y, thud(rng, 0.8, 74 * k, 33 * k, 0.13, 3.0), 0.0, 1.5); add(y, wet(rng, 0.3, 520, 210, 0.06, 240), 0.0, 0.5); add(y, thud(rng, 0.4, 150, 58, 0.03), 0.0, 0.45); add(y, grit(rng, 0.8, 60, 3.0), 0.02, 0.55)
    return hp(city(y, rng, 0.35, 0.6, 3), 26)
def slam(seed, k=1.0):
    """his fist into the road: the blow, the slab breaking, its pieces up and down again"""
    rng = np.random.default_rng(seed); D = 1.7; t = sec(D); y = np.zeros(int(D * SR))
    add(y, thud(rng, 1.2, 105 * k, 31 * k, 0.2, 3.4), 0.0, 1.7); y += lp(rng.normal(0, 1, len(t)), 2400) * np.exp(-t / 0.045) * np.minimum(1, t / 0.001) * 2.1 + bp(rng.normal(0, 1, len(t)), 160, 900) * np.exp(-t / 0.16) * 1.2
    for i in range(9): add(y, crack(rng), 0.012 + 0.2 * rng.beta(1, 2), rng.uniform(0.4, 1.1))
    add(y, grit(rng, 1.55, 120, 2.2, big=0.25), 0.05, 1.0)
    return hp(city(y, rng, 0.5, 1.1), 24)
def crack(rng):
    """stone parting"""
    L = int(0.07 * SR); u = np.arange(L) / SR; y = bp(rng.normal(0, 1, L), 500, 5200) * np.exp(-u / rng.uniform(0.003, 0.011))
    for _ in range(3): y += np.sin(TAU * rng.uniform(320, 1500) * u + rng.uniform(0, 6)) * np.exp(-u / rng.uniform(0.004, 0.013)) * 0.4
    return y
def swing(seed, k=1.0):
    """an arm as long as a bus going by: the air it shoves, and the voices along it going by with it"""
    rng = np.random.default_rng(seed); D = 0.85; t = sec(D); n = len(t); u = t / D; e = np.exp(-((u - 0.45) / 0.17) ** 2)
    f = k * (150 + 420 * np.exp(-((u - 0.42) / 0.14) ** 2)); x = rng.normal(0, 1, n); F = np.vstack([f, f * 2.3]); B = np.vstack([f * 0.7, f * 1.2])
    y = unit(Z.resonate(x, F, B)) * e + unit(lp(x, 130)) * e * 0.6
    v = np.zeros(n)
    for i in range(6): add(v, scream(rng, (0.5, 0.75), 190, 380), rng.uniform(0.0, 0.15), rng.uniform(0.4, 1.0))
    return shut(hp(y + unit(v) * e ** 1.3 * 0.33, 40), 0.1)
def tear(seed, k=1.0):
    """a piece of the city coming away: it groans, cracks run through it, its iron gives"""
    rng = np.random.default_rng(seed); D = 1.6; t = sec(D); y = np.zeros(len(t)); e = np.clip(t / 0.25, 0, 1) * np.clip((D - t) / 0.7, 0, 1)
    y += np.tanh(3 * lp(rng.normal(0, 1, len(t)), 95)) * (0.4 + 0.6 * np.abs(np.sin(TAU * 13 * t + 2 * np.sin(TAU * 1.7 * t)))) * e * 1.0
    for i in range(34): add(y, crack(rng), 0.05 + 1.05 * rng.beta(1.6, 1.8), rng.uniform(0.25, 1.1))
    f = k * (310 + 120 * np.sin(TAU * 1.1 * t) + 60 * t); sq = np.sin(TAU * np.cumsum(f) / SR + 2.2 * np.sin(TAU * np.cumsum(f * 1.41) / SR)); y += sq * np.exp(-((t - 0.6) / 0.28) ** 2) * 0.32   # (the bars in it)
    add(y, thud(rng, 0.8, 80, 34, 0.12), 0.62, 1.3); add(y, grit(rng, 1.0, 90, 1.7, big=0.3), 0.55, 0.95)
    return hp(city(y, rng, 0.45, 0.8, 3), 30)
def debris(seed, k=1.0):
    """part of a wall coming down: a rush of it, lumps in it, then the last few"""
    rng = np.random.default_rng(seed); D = 2.3; t = sec(D); y = np.zeros(len(t)); e = np.clip(t / 0.12, 0, 1) * np.exp(-np.maximum(t - 0.35, 0) / 0.42)
    y += unit(bp(rng.normal(0, 1, len(t)), 90, 1500 * k)) * e * (0.55 + 0.45 * lp(np.abs(rng.normal(0, 1, len(t))), 18) * 3) * 0.8
    for i in range(12): add(y, thud(rng, 0.4, rng.uniform(100, 220), rng.uniform(38, 80), rng.uniform(0.03, 0.08)), 0.05 + 1.3 * rng.beta(1.2, 2.2), rng.uniform(0.4, 1.3))
    for i in range(14): add(y, crack(rng), 0.02 + 1.1 * rng.beta(1, 2.2), rng.uniform(0.3, 0.9))
    add(y, grit(rng, 2.2, 190, 1.7, big=0.2), 0.05, 1.1)
    return hp(city(y, rng, 0.45, 0.9, 3), 34)
def car(seed, k=1.0):
    """a car crushed: the blow, its sheets folding, every loose part ringing, the glass"""
    rng = np.random.default_rng(seed); D = 1.8; t = sec(D); y = np.zeros(len(t))
    add(y, thud(rng, 0.7, 130 * k, 44 * k, 0.09, 3.0), 0.0, 1.3); modes = [(k * np.exp(rng.uniform(np.log(140), np.log(4600))), rng.uniform(0.02, 0.2), rng.uniform(0.2, 1.0)) for _ in range(46)]
    for h in range(7):   # (it folds more than once)
        s = 0.0 if h == 0 else 0.02 + 0.5 * rng.beta(1, 2.2); g = 1.0 if h == 0 else rng.uniform(0.25, 0.7); L = int(0.8 * SR); u = np.arange(L) / SR; x = np.zeros(L)
        for f, tau, a in modes:
            if rng.random() < 0.6: x += np.sin(TAU * f * (1 + 0.03 * np.exp(-u / 0.03)) * u + rng.uniform(0, 6)) * np.exp(-u / tau) * a * (300 / (300 + f)) ** 0.35
        x += bp(rng.normal(0, 1, L), 600, 5200) * np.exp(-u / 0.03) * 3.2; add(y, x, s, g * 0.24)
    for i in range(44): L = int(0.05 * SR); u = np.arange(L) / SR; f = rng.uniform(3200, 9200); add(y, np.sin(TAU * f * u) * np.exp(-u / rng.uniform(0.003, 0.014)), 0.02 + 1.2 * rng.beta(1, 2.6), rng.uniform(0.05, 0.3))   # (the glass)
    f = k * (430 - 150 * t); y += np.sin(TAU * np.cumsum(f) / SR + 3 * np.sin(TAU * np.cumsum(f * 0.51) / SR)) * np.exp(-((t - 0.33) / 0.15) ** 2) * 0.3
    return hp(city(y, rng, 0.35, 0.7, 3), 34)
def fall(seed):
    """all of him down at once: the ground takes it, a long roll of it, then bodies slapping down one after another"""
    rng = np.random.default_rng(seed); D = 2.9; t = sec(D); y = np.zeros(len(t))
    add(y, thud(rng, 1.8, 92, 26, 0.34, 3.6), 0.0, 2.0); y += lp(rng.normal(0, 1, len(t)), 700) * np.exp(-t / 0.13) * np.minimum(1, t / 0.002) * 2.4; add(y, thud(rng, 1.2, 70, 30, 0.2, 3.0), 0.42, 1.0)
    for i in range(20): add(y, thud(rng, 0.25, rng.uniform(90, 150), rng.uniform(45, 70), 0.035), 0.1 + 1.5 * rng.beta(1, 2), rng.uniform(0.2, 0.7)); add(y, wet(rng, 0.3, rng.uniform(500, 1200), 260, 0.06, 260), 0.05 + 1.5 * rng.beta(1, 2), rng.uniform(0.1, 0.4))
    add(y, grit(rng, 2.7, 170, 1.8, big=0.2), 0.05, 1.0); y += unit(pack(rng, D, 9, 0.0, 0.6, 0.4, (0.3, 0.8), (0.6, 1.2))) * 0.22 * np.exp(-t / 1.2)
    return hp(city(y, rng, 0.55, 1.4), 22)

# ---------------------------------------------------------------------------------------------- the weather
def thunder(seed, near):
    rng = np.random.default_rng(seed); D = 4.6 if near else 5.0; t = sec(D); y = np.zeros(len(t))
    if near:   # (the bolt itself: torn cloth, then the blow)
        for i in range(26): L = int(0.06 * SR); u = np.arange(L) / SR; add(y, hp(rng.normal(0, 1, L), 700) * np.exp(-u / rng.uniform(0.003, 0.016)), 0.22 * rng.beta(1.2, 1.4), rng.uniform(0.6, 1.8))
        add(y, thud(rng, 1.4, 120, 30, 0.22, 3.2), 0.16, 2.2)
    for i in range(24 if near else 20):   # (it rolls: clap on clap, farther and duller each)
        s = (0.15 if near else 0.0) + 3.1 * rng.beta(1.1, 2.0 if near else 1.5); L = int(rng.uniform(0.35, 1.0) * SR); u = np.linspace(0, 1, L); c = (900 if near else 260) * np.exp(-s / 1.1) + rng.uniform(70, 130)
        add(y, unit(lp(rng.normal(0, 1, L), c)) * np.minimum(1, u / 0.12) * (1 - u) ** 1.6, s, rng.uniform(0.35, 1.2) * np.exp(-s / 2.6))
    return hp(city(y, rng, 0.4, 1.0, 3), 24)
def rain(seed):
    """rain on asphalt and on tin, the wind through empty windows, a fire somewhere: going round without a seam"""
    rng = np.random.default_rng(seed); T = 7.0; n = int(T * SR); t = np.arange(n) / SR; y = np.zeros(n)
    def put(x, at, g): np.add.at(y, (int(at * SR) + np.arange(len(x))) % n, x * g)
    h = rng.normal(0, 1, n); H = np.tile(h, 3)
    y += unit(bp(H, 1300, 8200)[n:2 * n]) * (0.8 + 0.12 * np.sin(TAU * 2 * t / T) + 0.08 * np.sin(TAU * 5 * t / T + 1)) * 0.6
    w = unit(bp(np.tile(rng.normal(0, 1, n), 3), 190, 520)[n:2 * n]); y += w * (0.35 + 0.3 * np.sin(TAU * t / T - 1) ** 2 + 0.2 * np.sin(TAU * 3 * t / T) ** 2) * 0.65
    for i in range(900): L = int(0.012 * SR); u = np.arange(L) / SR; f = rng.uniform(1400, 6800); put(np.sin(TAU * f * (1 + 0.5 * u / 0.012) * u) * np.exp(-u / rng.uniform(0.0012, 0.004)), rng.uniform(0, T), rng.uniform(0.1, 1.0) ** 2 * 2.0)
    for i in range(60): L = int(0.06 * SR); u = np.arange(L) / SR; put(sum(np.sin(TAU * f * u) * np.exp(-u / 0.012) for f in rng.uniform(500, 2600, 3)), rng.uniform(0, T), rng.uniform(0.1, 0.5))   # (tin)
    for i in range(46): L = int(0.015 * SR); u = np.arange(L) / SR; put(bp(rng.normal(0, 1, L), 700, 5000) * np.exp(-u / 0.002), rng.uniform(0, T), rng.uniform(0.6, 2.2))   # (the fire)
    q = hp(lp(np.tile(y, 3), 9500), 90)
    return quiet_seam(q[n:2 * n])

SOUNDS = {
    'cl_roar': lambda: [roar(2201), roar(2202)], 'cl_pack_l': lambda: [packs(2211), packs(2212)], 'cl_pack_r': lambda: [packs(2213), packs(2214)], 'cl_scream': lambda: [np.concatenate([scream(np.random.default_rng(2221 + i), (1.2, 1.9), lo, lo + 40, clear=0.8), np.zeros(200)]) for i, lo in enumerate((205, 290, 430, 245))],
    'cl_inhale': lambda: [inhale(2231)], 'cl_hurt': lambda: [hurt(2241, 1.0), hurt(2242, 0.86, 1.2), hurt(2243, 1.14, 0.95)], 'cl_death': lambda: [death(2251)], 'cl_wake': lambda: [wake(2261)], 'cl_groan': lambda: [groan(2271), groan(2272, 0.88)],
    'cl_murmur': lambda: [murmur(2281)], 'cl_grab': lambda: [grab(2291), grab(2292)], 'cl_crunch': lambda: [crunch(2301), crunch(2302, 0.88), crunch(2303, 1.1)], 'cl_chew': lambda: [chew(2311), chew(2312, 0.86), chew(2313, 1.12)], 'cl_gulp': lambda: [gulp(2321)],
    'cl_step': lambda: [step(2331), step(2332, 0.9), step(2333, 1.08), step(2334, 0.96)], 'cl_fall': lambda: [fall(2341)], 'cl_swing': lambda: [swing(2351), swing(2352, 0.86), swing(2353, 1.15)], 'cl_slam': lambda: [slam(2361), slam(2362, 0.9), slam(2363, 1.1)],
    'cl_tear': lambda: [tear(2371), tear(2372, 0.86)], 'cl_car': lambda: [car(2381), car(2382, 0.86), car(2383, 1.12)], 'cl_debris': lambda: [debris(2391), debris(2392, 0.8), debris(2393, 1.2)], 'cl_thunder1': lambda: [thunder(2401, False)], 'cl_thunder2': lambda: [thunder(2402, True)], 'cl_rain': lambda: [rain(2411)]}
# loudness as stored (half level) and the peak it is held under; the film's roar is -12.5 dB whole, 0.118 at half
TARGET = {'cl_roar': (0.112, 0.47), 'cl_pack_l': (0.062, 0.40), 'cl_pack_r': (0.062, 0.40), 'cl_scream': (0.045, 0.36), 'cl_inhale': (0.05, 0.34), 'cl_hurt': (0.075, 0.45), 'cl_death': (0.09, 0.46), 'cl_wake': (0.06, 0.42), 'cl_groan': (0.06, 0.40), 'cl_murmur': (0.034, 0.30), 'cl_grab': (0.055, 0.44),
          'cl_crunch': (0.052, 0.45), 'cl_chew': (0.045, 0.40), 'cl_gulp': (0.055, 0.42), 'cl_step': (0.062, 0.45), 'cl_fall': (0.085, 0.47), 'cl_swing': (0.05, 0.36), 'cl_slam': (0.085, 0.47), 'cl_tear': (0.06, 0.44), 'cl_car': (0.062, 0.46), 'cl_debris': (0.06, 0.45),
          'cl_thunder1': (0.05, 0.40), 'cl_thunder2': (0.07, 0.46), 'cl_rain': (0.018, 0.2)}
LOOPS = ('cl_murmur', 'cl_rain'); FULL = ('cl_car', 'cl_rain')   # (those with something to hear over 10 kHz)

def trim(y, sr):
    """without the nothing before it and after it: a voice of the game's twelve is not held for what nobody hears"""
    w = int(0.02 * sr); e = np.sqrt(np.convolve(y ** 2, np.ones(w) / w, 'same')); on = np.where(e > e.max() * 0.006)[0]; a = max(on[0] - w // 2, 0); y = y[a:min(on[-1] + w, len(y))]
    return shut(y, 0.06) if len(y) > SR // 8 else y

def store(name, base, y):
    want, top = TARGET[base]; loop = base in LOOPS; sr = SR
    if base not in FULL:   # (22.05 kHz: a loop filtered round its seam)
        sr = SR // 2; y = signal.resample_poly(np.tile(y[:len(y) // 2 * 2], 3), 1, 2)[len(y) // 2:2 * (len(y) // 2)] if loop else signal.resample_poly(y, 1, 2)
    y = y - np.mean(y); y = y if loop else trim(y, sr); y = unit(y) * want
    for _ in range(3):   # (its peaks rounded off, as loud after it as asked)
        if np.max(np.abs(y)) > top: y = np.tanh(y / top) * top; y *= min(want / rms(y), 1.25)
    y = np.clip(y, -0.98, 0.98)
    if loop: y = quiet_seam(y)
    else: f = int(0.003 * sr); y[:f] *= np.linspace(0, 1, f); y[-f:] *= np.linspace(1, 0, f)
    data = (y * 32767).round().astype('<i2').tobytes()
    with wave.open(os.path.join(Z.OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes(data)
    return len(y) / sr, rms(y), np.max(np.abs(y)), len(data)

if __name__ == '__main__':
    only = sys.argv[1:]; total = 0
    for base, make in SOUNDS.items():
        if only and not any(base.startswith(o) for o in only): continue
        for k, y in enumerate(make()):
            name = base if k == 0 else '%s__%d' % (base, k); d, r, p, b = store(name, base, y); total += b
            print('%-14s %.2f s  rms %.3f  peak %.3f' % (name, d, r, p), flush=True)
    print('%.1f MB' % (total / 1e6))
