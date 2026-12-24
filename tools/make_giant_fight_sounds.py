#!/usr/bin/env python3
"""스테이지 5-2의 보스전 '전격의 거인'의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "몸통을 공격하면 보스가 팔을 X자로 해서 막음").
컷씬의 소리(make_giant_sounds.py)와 같은 도구로 만들고, 울림만 욕실의 것입니다: 타일이라 더 길고 밝게 되돌아옵니다.
- giant_hit: 장난감 총알이 살갗에 박힐 때     - giant_block: X자로 엇건 팔이 막아 낼 때      - giant_guard: 두 팔을 끌어올려 엇걸 때
- giant_burn: 팔꿈치나 무릎 아래가 타서 사라질 때(1.9초)   - giant_charge: 몸에 전기가 모일 때(1.3초에 가장 큼)
- giant_dash: 전격전, 욕실을 단숨에 가로지를 때   - giant_plunge: 손을 욕조 물에 담글 때
- giant_flood: 물이 욕조를 넘어 바닥을 덮을 때(5초)   - giant_shock: 물에 전기가 흐르는 동안(2.6초)
- giant_die: 쓰러질 때의 긴 외침(5초)
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 모노 16비트.
  python3 tools/make_giant_fight_sounds.py               # 모두 (10초쯤)
  python3 tools/make_giant_fight_sounds.py giant_dash    # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import sys
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
import make_giant_sounds as g
from make_giant_sounds import SR, TAU, gen, T, secs, noise, churn, sub, piece, shower, place, blow, ruin, arcs, throat, band, modes, add, level, rms, finish

def tiles(rng, x, wet): return place(rng, x, [(0.010, 0.44), (0.019, 0.40), (0.031, 0.34), (0.047, 0.28), (0.068, 0.22), (0.095, 0.16)], 1.45, 130, 7200, wet)   # a tiled room made for one of his size
def buzz(n, hz, drive=2.4):
    """the hum of a strong current: hz a sample's own, and what stands over it"""
    ph = TAU * np.cumsum(np.broadcast_to(hz, n)) / SR; x = np.sin(ph) + 0.8 * np.sin(2 * ph + 0.7) + 0.55 * np.sin(3 * ph + 1.9) + 0.5 * np.sin(4 * ph + 0.4) + 0.3 * np.sin(6 * ph + 2.2) + 0.2 * np.sin(9 * ph + 1.1); return np.tanh(drive * x / 1.4)

# ------------------------------------------------------------------------------------------------------- what is done to him
def hit():
    rng = gen(5701); x = secs(0.30); n = len(x); x += sub(n, 190, 88, 0.010, 0.030, 1.6) * 1.0 + noise(rng, n, 140, 620, 0.018) * 0.8 + noise(rng, n, 700, 2600, 0.0055) * 0.45 + noise(rng, n, 2600, 9000, 0.0016) * 0.30
    return level(finish(tiles(rng, x, 0.12), 0.06), -27.0)
def block():
    """the current that runs about his arms throws it back: a clang of nothing solid, and its sparks"""
    rng = gen(5702); x = secs(0.62); n = len(x); t = T(n); x += modes(n, [610, 1130, 1870, 2950, 4400], [0.060, 0.050, 0.034, 0.022, 0.013], [0.8, 1.0, 0.75, 0.55, 0.35], rng) * (1 + 0.5 * np.sin(TAU * 120 * t)) * 0.8
    x += noise(rng, n, 1500, 14000, 0.0030) * 1.0 + sub(n, 150, 70, 0.012, 0.045) * 0.9 + arcs(rng, n, 0.0, 0.17, 230, 0.55) * np.exp(-t / 0.10); return level(finish(tiles(rng, x, 0.22), 0.12), -24.0)
def guard():
    """two arms like tree trunks come up (0.30 s), one lies on the other, and the current closes over them"""
    rng = gen(5703); x = secs(1.30); n = len(x); t = T(n); e = np.exp(-((t - 0.24) / np.where(t < 0.24, 0.10, 0.06)) ** 2)
    for lo, hi, p, k in [(55, 160, 0.8, 0.9), (160, 420, 1.2, 0.9), (420, 1100, 1.9, 0.5), (1100, 3000, 3.0, 0.18)]: b = band(rng.standard_normal(n), lo, hi); x += 0.55 * k * b / rms(b) * e ** p
    m = int(0.7 * SR); add(x, sub(m, 118, 48, 0.022, 0.12, 2.0) * 1.5 + noise(rng, m, 90, 500, 0.060) * 0.9 + noise(rng, m, 500, 2400, 0.018) * 0.55, 0.30, 1.0); add(x, sub(m, 105, 46, 0.020, 0.09, 2.0) + noise(rng, m, 90, 600, 0.045) * 0.7, 0.35, 0.6)
    x += arcs(rng, n, 0.31, 0.36, 170, 0.45) * np.exp(-np.clip(t - 0.31, 0, None) / 0.22); h = buzz(n, 60.0); x += band(h, 90, 2600) * 0.24 * np.clip((t - 0.30) / 0.03, 0, 1) * np.exp(-np.clip(t - 0.30, 0, None) / 0.28)
    return level(finish(tiles(rng, x, 0.26), 0.3), -19.5)
def burn():
    """what is past the elbow, the knee goes up in sparks and steam"""
    rng = gen(5704); x = secs(2.9); n = len(x); t = T(n); x += noise(rng, n, 500, 15000, 0.012) * 1.1 + sub(n, 140, 42, 0.03, 0.26, 2.2) * 1.2
    x += arcs(rng, n, 0.0, 1.15, 210, 0.85) * np.interp(t, [0, 0.5, 1.2], [1.0, 0.8, 0.0])
    e = np.interp(t, [0, 0.10, 0.85, 1.35, 2.7], [0.2, 1.0, 0.85, 0.30, 0.0]); s = np.zeros(n)
    for lo, hi, k, hz in [(240, 900, 0.40, 13), (900, 2800, 0.55, 19), (2800, 9000, 0.65, 26)]: b = band(rng.standard_normal(n), lo, hi); s += k * b / rms(b) * churn(rng, n, hz, 0.5)
    x += s * e * 0.62; r = band(rng.standard_normal(n), 28, 110); x += r / rms(r) * 0.55 * np.interp(t, [0, 0.05, 0.8, 1.5], [0, 1, 0.7, 0]) * churn(rng, n, 9, 0.4)
    for _ in range(46): w = rng.gamma(2.4, 0.34); add(x, noise(rng, int(0.02 * SR), 700, 9000, rng.uniform(0.0008, 0.0035)), w, rng.uniform(0.2, 0.9) * np.exp(-w / 1.6)) if w < 2.7 else None   # (embers)
    return level(finish(tiles(rng, x, 0.26), 0.5), -17.6)

# --------------------------------------------------------------------------------------------------------- what he does with it
def charge():
    """it gathers in him: the hum climbs, the sparks come faster; at 1.3 s it is let go"""
    rng = gen(5705); x = secs(1.75); n = len(x); t = T(n); u = np.clip(t / 1.30, 0, 1); hz = 48 * 2 ** (1.75 * u ** 1.6); h = buzz(n, hz, 1.2 + 2.2 * u.max()); out = np.where(t < 1.30, 1.0, np.exp(-(t - 1.30) / 0.09)); e = (0.10 + 0.90 * u ** 2.2) * out
    x += (band(h, 60, 900) * 0.8 + band(h, 900, 6000) * 0.55 * u ** 1.5) * e * churn(rng, n, 30, 0.25); w = np.sin(TAU * np.cumsum(420 * 2 ** (2.3 * u ** 1.5)) / SR); x += w * 0.16 * e * u; at = 0.0   # (and over it what a coil sings as it fills)
    for a, b, rate in [(0.0, 0.45, 34), (0.45, 0.85, 90), (0.85, 1.32, 210)]: x += arcs(rng, n, a, b - a, rate, 0.62) * (0.25 + 0.75 * u ** 1.4) * out
    r = band(rng.standard_normal(n), 30, 95); x += r / rms(r) * 0.45 * u ** 1.5 * out; return level(finish(tiles(rng, x, 0.24), 0.25), -19.0)
def dash():
    """전격전: the crack as he goes, the air torn open the length of the room, and the blow of his coming to a stand"""
    rng = gen(5706); x = secs(2.9); n = len(x); t = T(n); x += noise(rng, n, 500, 17000, 0.007) * 2.2 + blow(rng, n, (150, 36), 0.34, crack=1.1) * 0.85; x += arcs(rng, n, 0.0, 0.62, 260, 1.0) * np.exp(-t / 0.42)
    e = np.interp(t, [0, 0.02, 0.22, 0.42, 0.75], [0.3, 1.0, 1.0, 0.45, 0.0])   # (it passes you: the high of it falls away)
    for lo, hi, k, late in [(70, 260, 0.95, 0.10), (260, 900, 0.9, 0.05), (900, 3200, 0.75, 0.0), (3200, 10000, 0.42, -0.06)]: b = band(rng.standard_normal(n), lo, hi); x += k * b / rms(b) * np.interp(t - late, [0, 0.02, 0.22, 0.42, 0.75], [0.0, 1.0, 1.0, 0.45, 0.0]) * churn(rng, n, 34, 0.35) * 0.72
    m = int(1.2 * SR); add(x, blow(rng, m, (112, 33), 0.40, crack=0.4), 0.36, 0.95); x += ruin(rng, n, 0.5, 0.45, 0.4) * 0.28
    for k in range(7): add(x, noise(rng, int(0.7 * SR), 40, 700 * 0.86 ** k, rng.uniform(0.10, 0.22), 0.02), 0.62 + 0.17 * k + rng.uniform(0, 0.08), 0.55 * 0.76 ** k)   # (the thunder of it goes round the walls)
    return level(finish(tiles(rng, x, 0.32), 0.6), -16.2)
def water(rng, n, lo, hi, hz, depth=0.55): b = band(rng.standard_normal(n), lo, hi); return b / rms(b) * churn(rng, n, hz, depth)
def drops(rng, x, count, when, k):
    """drops into water: a little bubble each, its tone climbing as it closes"""
    for _ in range(count):
        at = when(); m = int(rng.uniform(0.03, 0.09) * SR); u = T(m) / (m / SR); f = np.exp(rng.uniform(np.log(420), np.log(2300)))
        if at < len(x) / SR - 0.1: add(x, np.sin(TAU * np.cumsum(f * (1 + 0.55 * u ** 2)) / SR) * np.exp(-u * 4.2) * np.minimum(1, u * 14), at, k(at) * rng.uniform(0.3, 1.0))
def plunge():
    rng = gen(5707); x = secs(2.9); n = len(x); t = T(n); x += sub(n, 128, 38, 0.05, 0.28, 2.0, 0.004) * 1.5 + noise(rng, n, 200, 5200, 0.030, 0.002) * 1.3   # the flat of it, then the hole closing over his arm
    for lo, hi, a, d, k in [(180, 700, 0.10, 0.36, 0.95), (700, 2400, 0.07, 0.42, 0.85), (2400, 8500, 0.05, 0.50, 0.60)]: x += water(rng, n, lo, hi, 26) * k * np.minimum(1, t / a) * np.exp(-np.clip(t - a, 0, None) / d) * 0.75
    for k in range(9): w = 0.24 + rng.uniform(0, 0.5); m = int(0.3 * SR); u = T(m); f = rng.uniform(75, 170); add(x, np.sin(TAU * np.cumsum(f * (1 + 1.6 * u)) / SR) * np.exp(-u / 0.07) * np.minimum(1, u / 0.012), w, rng.uniform(0.35, 0.8))   # (big bubbles)
    drops(rng, x, 70, lambda: 0.45 + rng.gamma(2.2, 0.34), lambda at: 0.34 * np.exp(-at / 1.3)); return level(finish(tiles(rng, x, 0.30), 0.5), -18.2)
def flood():
    """over the rim it comes and over the floor: it swells for a second and a half and runs out for three"""
    rng = gen(5708); x = secs(5.2); n = len(x); t = T(n); e = np.interp(t, [0, 0.35, 1.4, 2.6, 5.1], [0.05, 0.55, 1.0, 0.55, 0.0])
    for lo, hi, k, hz in [(60, 190, 0.60, 5), (190, 620, 0.85, 8), (620, 2100, 0.80, 13), (2100, 7500, 0.48, 18)]: x += water(rng, n, lo, hi, hz) * k * e
    for k in range(5): m = int(1.1 * SR); u = T(m) / 1.1; add(x, water(rng, m, 260, 3600, 20) * np.sin(np.pi * u) ** 2, 0.25 + 0.42 * k + rng.uniform(0, 0.15), 0.62 * 0.86 ** k)   # (wave on wave, as each runs up against something)
    drops(rng, x, 130, lambda: rng.uniform(0.2, 4.6), lambda at: 0.20 * np.interp(at, [0, 1.4, 5], [0.4, 1.0, 0.25])); return level(finish(tiles(rng, x, 0.24), 1.0, 0.05), -21.5)
def shock():
    """the current in the water, for as long as it is in it"""
    rng = gen(5709); x = secs(3.2); n = len(x); t = T(n); on = np.interp(t, [0, 0.004, 2.45, 2.62, 3.2], [0, 1, 1, 0, 0]); x += noise(rng, n, 500, 16000, 0.006) * 1.8 + sub(n, 150, 44, 0.02, 0.16) * 1.2
    h = buzz(n, 60 * (1 + 0.01 * np.sin(TAU * 3.1 * t)), 3.2); am = churn(rng, n, 11, 0.5); x += (band(h, 80, 1200) * 0.62 + band(h, 1200, 7000) * 0.40) * on * am
    x += arcs(rng, n, 0.0, 2.5, 240, 0.85) * on * churn(rng, n, 6, 0.5); s = water(rng, n, 1800, 9000, 24, 0.6); x += s * 0.26 * on * np.interp(t, [0, 0.4, 3], [0.2, 1, 1])   # (where it runs the water seethes)
    r = band(rng.standard_normal(n), 30, 90); x += r / rms(r) * 0.40 * on; return level(finish(tiles(rng, x, 0.24), 0.35), -18.4)

# ----------------------------------------------------------------------------------------------------------------- his end
def die():
    """one long cry that breaks and sinks, his own lightning going out through him; what is left at the end is the sound of ashes"""
    rng = gen(5710); f0 = lambda u: np.interp(u, [0, 0.06, 0.20, 0.42, 0.55, 0.72, 1.0], [70, 118, 126, 108, 112, 78, 40]); path = [(0, 'o'), (0.06, 'a'), (0.60, 'a'), (0.82, 'o'), (1.0, 'u')]
    v = throat(5510, 3.3, f0, path, 0.63, 0.66, 25.0, 0.07, 1.1, 0.42, 0.66, lambda u: np.interp(u, [0, 0.10, 0.45, 0.70, 1.0], [0.6, 1.0, 0.95, 0.6, 0.25]), tear=0.66)
    x = secs(5.4); n = len(x); t = T(n); add(x, v, 0.0, 1.0); x += arcs(rng, n, 0.0, 2.5, 190, 0.70) * np.interp(t, [0, 0.3, 1.8, 2.6], [1.0, 0.7, 0.55, 0.0]) * churn(rng, n, 4, 0.5)
    x += 0.55 * np.tanh(2.2 * np.sin(TAU * np.cumsum(np.interp(t, [0, 0.4, 2.2, 3.6], [42, 52, 44, 28])) / SR)) * np.interp(t, [0, 0.15, 2.4, 3.6], [0, 1, 0.7, 0.0])
    a = np.interp(t, [0, 2.0, 3.0, 3.9, 5.3], [0, 0.15, 0.9, 0.6, 0.0])   # (ashes)
    for lo, hi, k, hz in [(500, 1800, 0.30, 9), (1800, 6000, 0.42, 14), (6000, 13000, 0.20, 20)]: b = band(rng.standard_normal(n), lo, hi); x += 0.8 * k * b / rms(b) * a * churn(rng, n, hz, 0.6)
    shower(rng, x, 'stone', 60, lambda: 2.3 + rng.gamma(2.2, 0.42), lambda at: 0.13, (0.3, 0.8), 0.1); return level(finish(tiles(rng, x, 0.40), 0.9), -16.8)

g.MADE.clear()
g.MADE.update({'giant_hit': (lambda: [hit()], 22050), 'giant_block': (lambda: [block()], 44100), 'giant_guard': (lambda: [guard()], 44100), 'giant_burn': (lambda: [burn()], 44100), 'giant_charge': (lambda: [charge()], 44100), 'giant_dash': (lambda: [dash()], 44100),
    'giant_plunge': (lambda: [plunge()], 44100), 'giant_flood': (lambda: [flood()], 22050), 'giant_shock': (lambda: [shock()], 44100), 'giant_die': (lambda: [die()], 22050)})
if __name__ == '__main__': g.main()
