#!/usr/bin/env python3
"""4-2 여왕벌드론의 소리를 만듭니다 ((다음 버전), 이 판의 주인의 말 "소리도 반영해").
주인이 준 영상 둘(창으로 돌진하는 스킬, 꿀을 먹는 스킬)의 소리를 재서 같은 성격의 소리를 코드로 새로 만듭니다. 영상의 소리를
잘라 넣지 않습니다(주인의 영상은 이 공개 저장소에 두지 않음). 괄호 안은 영상에서 잰 자리(초)와 값입니다.
돌진
- queen_shimmer  기가 허리를 감고 오르는 반짝임 (2.7~4.0초: 6.2~7.4 kHz와 10.3~12.7 kHz에 모인 유리 같은 소리, 끝에 8.9 → 10.5 kHz로 오름)
- queen_roar     번개와 함께 기가 끓는 소리 (3.7~4.9초: 60~250 Hz가 가장 크고 위로 갈수록 여림)
- queen_star     창끝에 별이 번쩍
- queen_swing    창을 크게 휘두르는 바람 (5.35~5.8초, 가운데에서 130 → 260 Hz로 치솟는 울림)
- queen_ha       "하!" (6.38~6.55초: 262 → 460 Hz, 첫 배음이 가장 크고 1.75 kHz와 4 kHz가 울림)
- queen_yell     "챠아!" (6.62~7.10초: 0.03초짜리 ㅊ 소리(6.5~13 kHz), 510 Hz의 짧은 소리, 560~605 Hz로 외치다 430 Hz로 떨어짐, 둘째 배음이 가장 큼)
- queen_burst    기가 터지는 소리 (6.63초의 갈라지는 소리와 7.2초까지의 불)
- queen_dash     날아가기 시작하는 불길, queen_jet 날아가는 동안의 불길 (7.6~10초; 1초짜리 고리)
꿀
- queen_twirl    한 바퀴 돌 때의 가벼운 반짝임, queen_pop 뚜껑이 열리는 소리, queen_ooze 꿀이 차오르는 소리
- queen_gasp     놀라 숨을 들이쉼 (5.0~5.45초: 1.0, 1.75, 2.45, 4.0~4.9, 8~9 kHz의 숨과 630 → 540 Hz의 목소리)
- queen_sip      꿀을 들이켜는 소리 (6.1~7.4초: 0.17초마다 6.9 → 3.4 kHz로 떨어지는 소리) + 넘어가는 소리
- queen_drip     꿀방울, queen_hum "음~" (8.57~9.7초: 252 → 539 → 209 Hz, 거의 배음이 없음), queen_heal 초록 기운, queen_lid 뚜껑이 닫힘
그 밖에
- queen_wings    날갯짓 (영상에서 1초에 14~20번 나는 부드러운 소리; 게임의 날개는 1초에 13번), 끊기지 않는 4초짜리 고리
- queen_fall     쓰러질 때의 목소리와 꺼지는 날개, queen_down 몸이 바닥에, queen_spear 창이, queen_pot 벌집이, queen_crown 왕관이
음높이가 있는 것은 스킬 BGM(tools/make_queen_music.py)과 같은 조에 맞췄습니다(돌진은 올림다단조, 꿀은 라장조).
적는 법(44.1 kHz 모노 16비트, 절반 크기, 고리의 이음매)과 도구는 make_drone_sounds.py의 것을 그대로 씁니다.
  python3 tools/make_queen_sounds.py              # 모두
  python3 tools/make_queen_sounds.py queen_yell   # 이름(앞부분)을 주면 그것만 (DS_OUT=폴더 를 앞에 붙이면 그곳에 적음: 먼저 들어 보기)
numpy와 scipy가 필요합니다."""
import sys
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
import numpy as np
from make_drone_sounds import SR, TAU, db, rms, band, ring_noise, ring_wander, ring_turns, modes, add, hall, finish, quiet_seam, level, loudest, write

# ---------------------------------------------------------------------------------------------------------------- tools
def T(n): return np.arange(n) / SR
def note(m): return 440.0 * 2.0 ** ((m - 69) / 12.0)
def line(n, pts, ease=0.0):
    """a line through (second, value) points, its corners rounded over ease seconds"""
    y = np.interp(T(n), [p[0] for p in pts], [p[1] for p in pts])
    if ease > 0: k = int(ease * SR) | 1; w = np.hanning(k + 2)[1:-1]; y = np.convolve(np.pad(y, k // 2, 'edge'), w / w.sum(), 'valid')
    return y

def wander(rng, n, hz):
    """noise that wanders no faster than hz, 1 at its usual"""
    k = max(8, int(n * hz * 2.2 / SR) + 8); y = np.interp(np.linspace(0, k - 5, n), np.arange(k), np.convolve(rng.standard_normal(k + 2), [0.25, 0.5, 0.25], 'valid')); return y / rms(y)

def noise(rng, n, lo, hi, order=2): b = band(rng.standard_normal(n + 512), lo, hi, order)[512:]; return b / rms(b)

def throat(f, F, B, A, deep=2.0):
    """how loud a pitch comes out of a mouth: its hollows ring at F, B wide, A strong; deep: how far it falls between them"""
    return sum(a / (1.0 + ((f * f - r * r) / (f * b + 1e-9)) ** 2) ** (deep * 0.5) for r, b, a in zip(F, B, A))

def forms(n, table):
    """a mouth's hollows as it moves: table [(second, [(Hz, width, strength)...])] -> F, B, A, each a list of lines"""
    k = len(table[0][1]); return [[line(n, [(t, q[i][j]) for t, q in table], 0.02) for i in range(k)] for j in range(3)]

def breath(rng, n, amp, mouth, deep=2.0, block=1024):
    """breath through the same mouth: noise, a block at a time"""
    F, B, A = mouth; hop = block // 4; w = np.hanning(block); fr = np.fft.rfftfreq(block, 1 / SR) + 1.0; x = rng.standard_normal(n + 2 * block); y = np.zeros(n + 2 * block)
    for i in range(0, n + block, hop):
        j = min(n - 1, max(0, i - block // 2)); g = throat(fr, [q[j] for q in F], [q[j] for q in B], [q[j] for q in A], deep); y[i:i + block] += np.fft.irfft(np.fft.rfft(x[i:i + block] * w) * g) * w
    y = y[block // 2:block // 2 + n] / 1.5; return y * amp

def voice(rng, dur, f0, amp, table, tilt=1.0, air=0.06, rough=0.0, shake=0.004, top=11500.0, puff=None, ease=0.014):
    """a voice: the pitch (second, Hz) and the loudness (second, 0..1) as lines, the mouth as forms() takes it; tilt how fast its
    overtones fall away, air how much breath is in it, rough a shout's rattle, puff the breath's own loudness line (else amp's)"""
    n = int(dur * SR); f = line(n, f0, ease) * (1.0 + shake * (wander(rng, n, 26) * 0.6 + wander(rng, n, 90) * 0.4)); ph = TAU * np.cumsum(f) / SR; a = line(n, amp, 0.006); m = forms(n, table); x = np.zeros(n)
    lag = 0.0
    for k in range(1, int(top / f.min()) + 1):
        fk = k * f; g = throat(fk, *m) * k ** -tilt * np.clip((top - fk) / 1500.0, 0.0, 1.0); lag += rng.uniform(-0.25, 0.25); x += g * np.sin(k * ph + lag)
    if rough > 0.0: x *= 1.0 + rough * (0.6 * np.sin(ph * 0.5 + wander(rng, n, 12)) + 0.5 * wander(rng, n, 70))   # (the folds catching: every other beat of them weaker, unevenly)
    x *= a / (rms(x[a > 0.5]) if (a > 0.5).any() else 1.0)
    if air > 0.0: b = breath(rng, n, 1.0, m); x += b / rms(b) * air * (a if puff is None else line(n, puff, 0.006))
    return x

def bell(n, f, tau, bright=1.0, rng=None):
    """a small glass bell"""
    return modes(n, [f, f * 2.0, f * 2.756, f * 5.404], [tau, tau * 0.6, tau * 0.42, tau * 0.18], [1.0, 0.16 * bright, 0.30 * bright, 0.12 * bright], rng)

def swell(t, up, hold, down): return np.clip(t / up, 0, 1) ** 1.5 * np.where(t < hold, 1.0, np.exp(-(t - hold) / down))

def arcs(rng, n, t0, t1, near, amp):
    """lightning crackling: snaps from t0 to t1, `near` s apart or so, some alone, some in bursts"""
    x = np.zeros(n); at = t0
    while at < t1:
        m = int(rng.uniform(0.003, 0.012) * SR); u = np.arange(m) / SR; s = band(rng.standard_normal(m + 64), 1500, 15000)[64:] * np.exp(-u / rng.uniform(0.0007, 0.0026)); s[0] += 1.6; add(x, s, at, rng.uniform(0.25, 1.0) ** 1.5 * amp(at)); at += rng.uniform(0.3, 1.0) * near if rng.random() < 0.82 else rng.uniform(2.5, 5.0) * near
    return x

# ------------------------------------------------------------------------------------------------------------ her wings
def wings(seed):
    rng = np.random.default_rng(seed); D = 4.0; n = int(D * SR); beats = 52   # (13 a second: QueenArt._beats)
    flap = TAU * beats * np.arange(n) / n + ring_wander(rng, n, 6, 0.5); u = (flap / TAU) % 1.0; x = np.zeros(n)
    air = [(90, -9), (180, -2), (420, 0), (900, -3), (2000, -8), (4500, -15), (9000, -25), (18000, -40)]
    down = np.exp(-((u - 0.27) / 0.115) ** 2) + 0.07; up = np.exp(-((u - 0.76) / 0.100) ** 2) + 0.05   # (the stroke down, and the lighter one up; the air never quite still)
    how = np.interp(flap / TAU, np.arange(beats + 1), np.r_[(q := rng.uniform(0.72, 1.12, beats)), q[0]])   # (no two strokes alike)
    x += ring_noise(rng, n, air) * down * how; x += 0.62 * ring_noise(rng, n, [(h * 1.35, g) for h, g in air]) * up * how
    x += 0.24 * ring_noise(rng, n, [(300, -40), (1800, -8), (3600, 0), (7000, -4), (14000, -18)]) * (np.exp(-((u - 0.40) / 0.022) ** 2) + 0.6 * np.exp(-((u - 0.88) / 0.02) ** 2)) * how   # (the tips snapping round at the end of each)
    # the hum of a big bee under it: her two pairs, a hair apart, louder as a stroke goes through the air
    for f, g in [(116.5, 1.0), (117.75, 0.8)]:
        ph = ring_turns(f + ring_wander(rng, n, 8, 1.4), n)
        for k, h in enumerate([0.55, 1.0, 0.72, 0.46, 0.34, 0.22, 0.15, 0.10, 0.07, 0.05], 1): x += 0.15 * g * h * (0.55 + 0.45 * down + 0.3 * up) * np.sin(k * ph + rng.uniform(0, TAU))
    return quiet_seam(level(x, -29.5))

# ----------------------------------------------------------------------------------------------------------- the charge
CIS = [73, 76, 78, 80, 83]   # (the music's: C# minor's five, from C#5)
def shimmer(seed):
    rng = np.random.default_rng(seed); D = 2.1; n = int(D * SR); t = T(n); x = np.zeros(n)
    # glass after glass, each climb a turn of the light about her: two together and then a last one, higher
    high = [q + 12 * o for o in (2, 3, 4) for q in CIS]   # (C#7 to B9)
    for start, long, lo, hi, g in [(0.02, 0.62, 0, 8, 0.9), (0.34, 0.66, 2, 11, 1.0), (0.72, 0.74, 4, 14, 1.0)]:
        many = 26
        for i in range(many):
            u = i / many; f = note(high[min(len(high) - 1, int(lo + (hi - lo) * u + rng.integers(0, 3)))]) * 2 ** (rng.uniform(-9, 9) / 1200)
            if f > 15000: continue
            m = int(0.55 * SR); add(x, bell(m, f, rng.uniform(0.05, 0.17), 0.8, rng), start + long * u + rng.uniform(-0.012, 0.012), g * rng.uniform(0.35, 1.0) * (0.35 + 0.65 * np.sin(np.pi * min(1.0, u + 0.12))) * (3000.0 / f) ** 0.35)
    # the film's own: close high notes sounding on, swelling together, the last of them rising
    for f, a, b, g in [(6300, 0.20, 1.05, 0.8), (6510, 0.26, 1.10, 0.6), (6690, 0.30, 1.12, 0.9), (7040, 0.38, 1.10, 0.6), (7420, 0.55, 1.18, 0.6), (10350, 0.05, 0.55, 0.4), (11050, 0.12, 0.75, 0.35), (12620, 0.18, 0.98, 0.5)]:
        x += 0.10 * g * np.sin(TAU * np.cumsum(f * (1 + 0.0012 * wander(rng, n, 9))) / SR) * np.clip((t - a) / 0.14, 0, 1) ** 1.5 * np.clip((b - t) / 0.25, 0, 1) ** 1.5 * (1 + 0.35 * np.sin(TAU * rng.uniform(7, 12) * t + rng.uniform(0, 6)))
    for f in (8850, 9120, 9600): x += 0.06 * np.sin(TAU * np.cumsum(f * (1 + 0.17 * np.clip((t - 0.95) / 0.45, 0, 1))) / SR) * np.clip((t - 0.90) / 0.12, 0, 1) * np.clip((1.52 - t) / 0.18, 0, 1)
    # the light itself going round her: soft air, a turn a third of a second, rising
    turn = 0.55 + 0.45 * np.sin(TAU * np.cumsum(2.4 + 1.6 * t / D) / SR - 1.2)
    for lo, hi, a, b in [(500, 1300, 0.0, 1.0), (1300, 3200, 0.25, 1.35), (3200, 7600, 0.6, 1.62)]: x += 0.10 * noise(rng, n, lo, hi) * turn * np.clip((t - a) / 0.4, 0, 1) ** 1.5 * np.clip((b + 0.25 - t) / 0.35, 0, 1)
    return level(finish(hall(rng, x, 0.35, 1.1, 6500.0), 0.25), -31.0)

def roar(seed):
    rng = np.random.default_rng(seed); D = 1.75; n = int(D * SR); t = T(n); e = np.clip(t / 0.34, 0, 1) ** 1.8 * np.where(t < 0.86, 1.0, np.exp(-(t - 0.86) / 0.20)); x = np.zeros(n)
    boil = np.clip(1 + 0.55 * wander(rng, n, 17), 0.12, None)
    for lo, hi, g in [(45, 110, 1.0), (110, 260, 1.15), (260, 620, 0.62), (620, 1500, 0.36), (1500, 3600, 0.20), (3600, 9500, 0.12)]: x += g * noise(rng, n, lo, hi) * np.clip(1 + 0.5 * wander(rng, n, 24), 0.1, None)
    x *= 0.5 * boil * e
    # what it stands on: C# and G#, driven hard, climbing a little as it fills
    ph = TAU * np.cumsum(69.3 * (1 + 0.06 * np.clip(t / 0.9, 0, 1) ** 2) * (1 + 0.004 * wander(rng, n, 11))) / SR; x += 0.42 * np.tanh(2.6 * (np.sin(ph) + 0.7 * np.sin(1.4983 * ph) + 0.35 * np.sin(3 * ph))) * e * boil ** 0.5
    x += 0.95 * arcs(rng, n, 0.02, 1.0, 0.016, lambda s: 0.35 + 0.65 * min(1.0, s / 0.35))
    b = noise(rng, n, 1600, 8500) * np.tanh(4 * np.sin(TAU * np.cumsum(119 + 40 * t) / SR)).clip(0, 1) * np.clip((t - 0.05) / 0.2, 0, 1) * np.clip((0.98 - t) / 0.12, 0, 1); x += 0.20 * b   # (its buzz)
    return level(finish(hall(rng, x, 0.30, 0.8), 0.22), -25.5)

def star(seed):
    rng = np.random.default_rng(seed); D = 1.5; n = int(D * SR); t = T(n); x = np.zeros(n); at = 0.09   # (its rush in first, backwards)
    k = int(at * SR); x[:k] += 0.8 * noise(rng, k, 2500, 12000) * (np.arange(k) / k) ** 3
    for m, g, tau in [(85, 0.6, 0.30), (92, 1.0, 0.42), (97, 0.75, 0.36), (104, 0.5, 0.26), (109, 0.35, 0.2), (116, 0.2, 0.13)]:   # (C#6 G#6 C#7 G#7 C#8 G#8)
        for c in (-3.0, 4.0): f = note(m) * 2 ** (c / 1200); add(x, bell(n, f, tau, 0.7, rng), at + rng.uniform(0, 0.006), 0.5 * g)
    add(x, noise(rng, 900, 3000, 16000) * np.exp(-np.arange(900) / 130.0), at, 1.3)
    for i in range(16): f = note(97 + 12 * rng.integers(0, 2) + [0, 3, 7, 10][rng.integers(0, 4)]); add(x, bell(int(0.3 * SR), f, 0.05, 0.6, rng), at + 0.05 + rng.exponential(0.22), 0.16 * rng.uniform(0.4, 1.0))
    return level(finish(hall(rng, x, 0.42, 1.2, 7000.0), 0.3), -28.5)

def swing(seed):
    rng = np.random.default_rng(seed); D = 1.05; n = int(D * SR); t = T(n); x = np.zeros(n); mid = 0.40
    e = np.where(t < mid, np.exp(-((t - mid) / 0.155) ** 2), np.exp(-((t - mid) / 0.125) ** 2))
    for lo, hi, g, d in [(180, 520, 0.9, 0.03), (520, 1200, 1.0, 0.0), (1200, 2900, 0.75, -0.02), (2900, 7000, 0.42, -0.03), (7000, 13000, 0.20, -0.03)]: x += g * noise(rng, n, lo, hi) * np.interp(t - d, t, e) * np.clip(1 + 0.25 * wander(rng, n, 30), 0.2, None)
    f = 132 * 2 ** np.clip((t - mid + 0.10) / 0.20, 0, 1) * (1 - 0.3 * np.clip((t - mid - 0.10) / 0.3, 0, 1)); ph = TAU * np.cumsum(f) / SR; x += 1.5 * (np.sin(ph) + 0.45 * np.sin(2 * ph + 0.4) + 0.2 * np.sin(3 * ph)) * np.exp(-((t - mid - 0.02) / 0.105) ** 2)   # (the shaft's own thrum)
    for i in range(14): add(x, bell(int(0.35 * SR), note(97 + [0, 3, 5, 7, 10, 12][rng.integers(0, 6)]), rng.uniform(0.05, 0.12), 0.8, rng), mid - 0.08 + abs(rng.normal(0, 0.16)), 0.20 * rng.uniform(0.3, 1.0))   # (gold dust off its head)
    return level(finish(hall(rng, x, 0.30, 0.8), 0.2), -26.5)

def ha(seed):
    rng = np.random.default_rng(seed); s = rng.uniform(0.985, 1.02)
    eh = [(455, 170, 1.0), (1790, 230, 0.44), (2680, 280, 0.24), (3960, 300, 0.30), (5400, 500, 0.02)]; hh = [(620, 320, 0.7), (1620, 340, 0.6), (2650, 360, 0.4), (3900, 420, 0.4), (5400, 600, 0.05)]
    x = voice(rng, 0.30, [(0.0, 262 * s), (0.045, 285 * s), (0.10, 385 * s), (0.135, 448 * s), (0.17, 458 * s), (0.20, 400 * s)], [(0, 0), (0.030, 0.0), (0.050, 0.75), (0.085, 1.0), (0.165, 0.95), (0.19, 0.12), (0.205, 0)], [(0.0, hh), (0.06, eh), (0.3, eh)], 0.25, 0.17, 0.14, 0.006, 6000.0,
              puff=[(0, 0), (0.012, 1.3), (0.045, 1.0), (0.09, 0.45), (0.17, 0.4), (0.21, 0.5), (0.25, 0)])
    t = T(len(x)); x += 0.13 * noise(rng, len(x), 7400, 9900) * np.clip(t / 0.03, 0, 1) * np.clip((0.19 - t) / 0.05, 0, 1)
    return level(finish(hall(rng, np.r_[x, np.zeros(int(0.35 * SR))], 0.24, 0.9), 0.15), -24.0)

def yell(seed):
    rng = np.random.default_rng(seed); s = rng.uniform(0.985, 1.02); n = int(1.05 * SR); t = T(n); x = np.zeros(n)
    k = int(0.045 * SR); c = noise(rng, k, 6300, 14500, 3) * np.sin(np.pi * np.clip(np.arange(k) / k, 0, 1) ** 0.7) ** 0.8; add(x, c, 0.0, 0.85); add(x, noise(rng, k, 2600, 5200) * np.exp(-np.arange(k) / 500.0), 0.018, 0.20)   # ㅊ
    ee = [(510, 150, 1.0), (2570, 230, 0.80), (3600, 280, 0.52), (5050, 340, 0.40), (6800, 600, 0.05)]; aa = [(1155, 250, 1.0), (1780, 300, 0.27), (2330, 300, 0.29), (3900, 460, 0.24), (4700, 600, 0.10)]; ae = [(980, 280, 1.0), (2050, 300, 0.45), (2800, 320, 0.32), (3900, 460, 0.28), (4900, 600, 0.12)]
    v = voice(rng, 0.62, [(0.0, 505 * s), (0.045, 515 * s), (0.075, 545 * s), (0.11, 588 * s), (0.155, 556 * s), (0.20, 604 * s), (0.27, 592 * s), (0.33, 556 * s), (0.38, 500 * s), (0.44, 415 * s), (0.6, 340 * s)],
              [(0, 0), (0.006, 0.62), (0.036, 0.62), (0.060, 0.40), (0.085, 0.85), (0.115, 1.0), (0.17, 0.80), (0.22, 1.0), (0.31, 0.95), (0.37, 0.72), (0.42, 0.34), (0.47, 0.08), (0.52, 0)], [(0.0, ee), (0.040, ee), (0.075, ae), (0.115, aa), (0.62, aa)], 0.0, 0.17, 0.24, 0.007, 9000.0,
              puff=[(0, 0.6), (0.05, 0.5), (0.1, 0.55), (0.3, 0.8), (0.42, 1.0), (0.50, 0.45), (0.6, 0)])
    add(x, v, 0.042); return level(finish(hall(rng, x, 0.30, 1.1), 0.25), -19.8)

def burst(seed):
    rng = np.random.default_rng(seed); D = 1.7; n = int(D * SR); t = T(n); x = np.zeros(n)
    k = int(0.005 * SR); x[:k] += np.linspace(1, -0.7, k) * 2.0; x += noise(rng, n, 1500, 16000) * np.exp(-t / 0.009) * 1.2   # it splits
    ph = TAU * np.cumsum(52 + 120 * np.exp(-t / 0.045)) / SR; x += np.tanh(2.0 * np.sin(ph) * np.exp(-t / 0.20)) * 1.35 * np.exp(-t / 0.36)
    for lo, hi, tau, g in [(60, 200, 0.24, 0.80), (200, 600, 0.20, 0.72), (600, 1800, 0.17, 0.62), (1800, 5200, 0.13, 0.50), (5200, 14000, 0.10, 0.36)]: x += g * noise(rng, n, lo, hi) * swell(t, 0.012, 0.05, tau) * np.clip(1 + 0.4 * wander(rng, n, 26), 0.1, None)
    # the light flung out of her: a rush of air going up, hot glass, sparks
    x += 0.55 * noise(rng, n, 900, 3800) * np.exp(-((t - 0.16) / 0.11) ** 2) + 0.40 * noise(rng, n, 3800, 12000) * np.exp(-((t - 0.24) / 0.15) ** 2)
    for m, g in [(73, 0.5), (80, 0.6), (85, 0.55), (92, 0.4), (97, 0.3)]: add(x, bell(n, note(m) * 2 ** (rng.uniform(-6, 6) / 1200), 0.34, 0.5, rng), 0.012, 0.24 * g)
    for _ in range(46): add(x, bell(int(0.2 * SR), rng.uniform(2600, 9000), rng.uniform(0.010, 0.032), 0.8, rng), 0.05 + rng.exponential(0.26), 0.16 * rng.uniform(0.2, 1.0))
    x += 0.75 * arcs(rng, n, 0.06, 0.75, 0.020, lambda s: np.exp(-s / 0.3))
    return level(finish(hall(rng, x, 0.40, 1.1, 4200.0), 0.35), -21.0)

def flames(rng, n, ring):
    """a jet of fire, evenly: the low of it, its body, its hiss, each fluttering at its own pace (ring: it goes round without a seam)"""
    x = np.zeros(n)
    for lo, hi, g, hz, d in [(42, 95, 1.05, 9, 0.35), (95, 230, 1.0, 14, 0.40), (230, 560, 0.70, 19, 0.42), (560, 1400, 0.50, 24, 0.40), (1400, 3600, 0.34, 31, 0.36), (3600, 10000, 0.22, 38, 0.34)]:
        if ring: b = ring_noise(rng, n, [(lo * 0.45, -40), (lo * 0.9, -4), (lo * 1.1, 0), (hi * 0.9, 0), (hi * 1.15, -5), (hi * 2.4, -40)]); w = ring_wander(rng, n, int(hz * n / SR), 1.0); w /= rms(w)
        else: b = noise(rng, n, lo, hi); w = wander(rng, n, hz)
        x += g * b * np.clip(1 + d * w, 0.12, None)
    return x

def dash(seed):
    rng = np.random.default_rng(seed); D = 1.55; n = int(D * SR); t = T(n); e = np.clip(t / 0.035, 0, 1) ** 1.2 * (0.35 + 0.65 * np.exp(-np.clip(t - 0.08, 0, None) / 0.24)) * np.where(t < 0.5, 1.0, np.exp(-(t - 0.5) / 0.24)); x = flames(rng, n, False) * e * 0.6
    ph = TAU * np.cumsum(48 + 150 * np.exp(-t / 0.06)) / SR; x += np.tanh(1.8 * np.sin(ph)) * np.exp(-t / 0.22) * 1.2   # it lights with a thump
    x += 0.85 * noise(rng, n, 700, 5200) * np.exp(-((t - 0.10) / 0.085) ** 2)   # and she is gone: the air torn after her
    return level(finish(hall(rng, x, 0.32, 0.9), 0.3), -21.0)

def jet(seed):
    rng = np.random.default_rng(seed); n = int(2.0 * SR); x = flames(rng, n, True); t = np.arange(n) / n
    for m, g in [(37, 0.55), (44, 0.40), (49, 0.25)]: f = round(note(m) * 2.0) / 2.0; x += g * np.sin(TAU * f * 2.0 * t + rng.uniform(0, 6)) * (1 + ring_wander(rng, n, 20, 0.3))   # (C#2 G#2 C#3, whole turns a loop)
    return quiet_seam(level(np.tanh(0.65 * x / rms(x)), -24.0))

# ------------------------------------------------------------------------------------------------------------ the honey
def twirl(seed):
    rng = np.random.default_rng(seed); D = 1.3; n = int(D * SR); t = T(n); x = np.zeros(n)
    for i, m in enumerate([93, 98, 97, 100, 105, 102, 105, 110, 109, 112]): add(x, bell(int(0.5 * SR), note(m), 0.11, 0.6, rng), 0.05 + 0.056 * i + rng.uniform(-0.006, 0.006), (0.45 + 0.05 * i) * rng.uniform(0.7, 1.0) * (0.55 if i > 6 else 1.0))   # (A6 D7 C#7 E7 A7 …)
    x += 0.42 * noise(rng, n, 500, 1900) * np.exp(-((t - 0.30) / 0.15) ** 2) + 0.20 * noise(rng, n, 1900, 6500) * np.exp(-((t - 0.34) / 0.16) ** 2)   # (the air as she goes round)
    for _ in range(9): f = rng.uniform(3900, 6400); m = int(0.05 * SR); u = np.arange(m) / m; add(x, np.sin(TAU * np.cumsum(f * (1 + 0.16 * np.sin(np.pi * u))) / SR) * np.sin(np.pi * u) ** 2, rng.uniform(0.1, 0.8), 0.10 * rng.uniform(0.3, 1.0))   # (the film's little birds)
    return level(finish(hall(rng, x, 0.40, 1.1, 6500.0), 0.3), -32.0)

def pop(seed):
    rng = np.random.default_rng(seed); n = int(0.42 * SR); t = T(n); f = rng.uniform(0.96, 1.05); ph = TAU * np.cumsum(f * (300 + 620 * np.clip(t / 0.028, 0, 1) ** 1.6)) / SR; x = np.sin(ph) * np.exp(-t / 0.020) * np.clip(t / 0.002, 0, 1) * 1.2   # the air let in under the lid
    x += modes(n, [f * v for v in (410, 760, 1290, 2140)], [0.040, 0.026, 0.016, 0.009], [0.55, 0.40, 0.26, 0.16], rng) + 0.35 * noise(rng, n, 900, 5000) * np.exp(-t / 0.006)
    add(x, bell(int(0.3 * SR), note(98), 0.07, 0.5, rng), 0.05, 0.12); add(x, bell(int(0.3 * SR), note(105), 0.06, 0.5, rng), 0.09, 0.09)
    return level(finish(hall(rng, x, 0.28, 0.7), 0.1), -30.0)

def blub(rng, f0, f1, d):
    """thick honey letting a bubble go: a round low note rising as it closes"""
    n = int(d * SR); u = np.arange(n) / n; return np.sin(TAU * np.cumsum(f0 * (f1 / f0) ** (u ** 1.4)) / SR) * np.sin(np.pi * u ** 0.6) ** 1.5

def ooze(seed):
    rng = np.random.default_rng(seed); n = int(1.05 * SR); t = T(n); x = np.zeros(n); at = 0.02
    while at < 0.68: d = rng.uniform(0.05, 0.12); f = rng.uniform(170, 330) * (1 + 0.45 * at); add(x, blub(rng, f, f * rng.uniform(1.5, 2.3), d), at, rng.uniform(0.45, 1.0) * (0.5 + 0.7 * at)); at += rng.uniform(0.05, 0.125)
    x += 0.30 * noise(rng, n, 260, 900) * np.exp(-((t - 0.42) / 0.24) ** 2) * np.clip(1 + 0.8 * wander(rng, n, 22), 0, None)   # (it comes up the wall)
    f = 1500 + 2100 * np.clip(t / 0.7, 0, 1) ** 1.3; x += 0.08 * np.sin(TAU * np.cumsum(f) / SR) * np.exp(-((t - 0.45) / 0.22) ** 2) * (0.6 + 0.4 * np.sin(TAU * 17 * t))
    return level(finish(hall(rng, x, 0.24, 0.7), 0.15), -35.0)

def gasp(seed):
    rng = np.random.default_rng(seed); n = int(0.75 * SR); m = [(1050, 230, 0.42), (1750, 230, 1.0), (2450, 250, 0.60), (4350, 1050, 0.66), (6100, 420, 0.10), (8500, 1300, 0.26)]
    b = breath(rng, n, line(n, [(0, 0), (0.05, 0.6), (0.14, 1.0), (0.26, 0.85), (0.40, 0.42), (0.52, 0.0)], 0.03), forms(n, [(0.0, m), (0.5, [(f * 1.03, w, a) for f, w, a in m])]), 2.6); b /= rms(b[int(0.05 * SR):int(0.4 * SR)])
    v = voice(rng, 0.40, [(0.0, 600), (0.05, 632), (0.10, 620), (0.18, 545), (0.3, 520)], [(0, 0), (0.05, 0.5), (0.09, 1.0), (0.15, 0.6), (0.22, 0.0)], [(0.0, [(640, 160, 1.0), (1750, 240, 0.45), (2450, 260, 0.25), (4200, 500, 0.1)])] * 2, 1.0, 0.0, 0.0, 0.004)
    x = b * 0.75; add(x, v, 0.035, 0.48); return level(finish(hall(rng, x, 0.24, 0.8), 0.15), -30.0)

def sip(seed):
    rng = np.random.default_rng(seed); n = int(0.50 * SR); x = np.zeros(n)
    # drawn in over the rim: the film's falling notes, one 0.17 s after another, a haze of breath after each
    for at, g in [(0.0, 1.0), (rng.uniform(0.155, 0.178), 0.8)]:
        d = rng.uniform(0.095, 0.115); m = int(d * SR); u = np.arange(m) / m; f0 = rng.uniform(6500, 7100); f1 = rng.uniform(3000, 3700); f = f0 * (f1 / f0) ** (u ** 0.92); add(x, np.sin(TAU * np.cumsum(f) / SR) * np.clip(u / 0.12, 0, 1) * np.clip((1 - u) / 0.25, 0, 1) ** 0.7, at, 0.30 * g)
        k = int(0.17 * SR); w = np.arange(k) / k; add(x, noise(rng, k, 3300, 6300) * np.sin(np.pi * w ** 0.7) ** 2, at + 0.02, 0.085 * g); add(x, noise(rng, k, 700, 2300) * np.sin(np.pi * w ** 0.8) ** 2 * np.clip(1 + 0.8 * wander(rng, k, 55), 0, None), at, 0.12 * g)
    # and swallowed, softly: the throat closing (a low knock) and opening behind it (up, wet)
    at = rng.uniform(0.17, 0.19); f = rng.uniform(205, 240); add(x, blub(rng, f * 1.5, f * 0.82, 0.055), at, 0.26); add(x, blub(rng, f * 0.9, f * 2.5, 0.075), at + 0.060, 0.30); add(x, noise(rng, 900, 900, 3200) * np.exp(-np.arange(900) / 160.0), at + 0.058, 0.11)
    return level(finish(hall(rng, x, 0.18, 0.6), 0.1), -31.0)

def drip(seed):
    rng = np.random.default_rng(seed); n = int(0.45 * SR); x = np.zeros(n); f = rng.uniform(560, 760); add(x, blub(rng, f, f * 1.75, 0.050), 0.0, 1.0); add(x, blub(rng, f * 1.6, f * 2.5, 0.032), 0.052, 0.38); add(x, bell(int(0.35 * SR), note(rng.choice([93, 98, 102])), 0.10, 0.5, rng), 0.004, 0.22)
    return level(finish(hall(rng, x, 0.34, 0.8), 0.12), -33.0)

def hum(seed):
    rng = np.random.default_rng(seed); k = {0: 1.0, 1: 1.04, 2: 0.97}[seed % 3]
    f0 = [(0.0, 250), (0.04, 271), (0.08, 308), (0.12, 375), (0.16, 453), (0.20, 519), (0.24, 539), (0.28, 520), (0.32, 486), (0.36, 447), (0.40, 409), (0.44, 379), (0.48, 353), (0.52, 330), (0.56, 310), (0.60, 298), (0.68, 279), (0.76, 262), (0.84, 246), (0.92, 231), (1.00, 219), (1.08, 212), (1.2, 207)]
    m = [(300, 170, 1.0), (1120, 300, 0.055), (2560, 380, 0.030), (3500, 400, 0.006)]   # (her lips shut: all of it through the nose)
    x = voice(rng, 1.25, [(t, f * k) for t, f in f0], [(0, 0), (0.035, 0.9), (0.08, 0.95), (0.16, 0.66), (0.24, 0.58), (0.34, 0.72), (0.46, 1.0), (0.66, 1.0), (0.82, 0.78), (0.94, 0.46), (1.05, 0.2), (1.15, 0)], [(0.0, m), (1.3, m)], 0.35, 0.006, 0.0, 0.003, 5000.0)
    return level(finish(hall(rng, np.r_[x, np.zeros(int(0.3 * SR))], 0.12, 0.8), 0.2), -25.5)

def heal(seed):
    rng = np.random.default_rng(seed); D = 2.2; n = int(D * SR); t = T(n); x = np.zeros(n)
    for i, m in enumerate([74, 78, 81, 86, 90, 93, 98, 102, 105]): add(x, bell(n, note(m) * 2 ** (rng.uniform(-3, 3) / 1200), 0.55 * (440.0 / note(m)) ** 0.35, 0.5, rng), 0.03 + 0.034 * i, 0.55 * 0.93 ** i)   # (D major, spread upward)
    for m, g in [(62, 0.5), (69, 0.45), (74, 0.4), (78, 0.3)]:   # a warm breath of the same chord under it
        for c in (-5, 5): x += 0.16 * g * np.sin(TAU * note(m) * 2 ** (c / 1200) * t + rng.uniform(0, 6)) * np.clip(t / 0.3, 0, 1) ** 2 * np.exp(-np.clip(t - 0.4, 0, None) / 0.5)
    x += 0.10 * noise(rng, n, 2500, 9000) * np.exp(-((t - 0.30) / 0.22) ** 2)
    return level(finish(hall(rng, x, 0.45, 1.6, 6000.0), 0.5), -29.5)

def lid(seed):
    rng = np.random.default_rng(seed); n = int(0.34 * SR); t = T(n); f = rng.uniform(0.95, 1.05); x = modes(n, [f * v for v in (330, 612, 1010, 1730, 2650)], [0.034, 0.022, 0.014, 0.008, 0.005], [0.9, 0.6, 0.4, 0.25, 0.15], rng) + 0.5 * noise(rng, n, 1200, 7000) * np.exp(-t / 0.003); y = x * 0.35; x = x.copy(); add(x, y, 0.046)
    return level(finish(hall(rng, x, 0.26, 0.6), 0.1), -32.0)

# ------------------------------------------------------------------------------------------------------------ her fall
def fall(seed):
    rng = np.random.default_rng(seed); s = rng.uniform(0.98, 1.03); n = int(1.7 * SR); t = T(n); aa = [(980, 220, 1.0), (1640, 240, 0.66), (2750, 280, 0.40), (3900, 420, 0.36), (5000, 600, 0.10)]; oo = [(620, 200, 1.0), (1250, 240, 0.45), (2700, 300, 0.20), (3800, 420, 0.16), (5000, 600, 0.04)]
    x = np.zeros(n); v = voice(rng, 1.15, [(0.0, 610 * s), (0.05, 760 * s), (0.11, 742 * s), (0.25, 655 * s), (0.45, 540 * s), (0.70, 430 * s), (0.95, 345 * s), (1.15, 310 * s)], [(0, 0), (0.015, 0.7), (0.05, 1.0), (0.22, 0.88), (0.42, 0.62), (0.64, 0.36), (0.86, 0.14), (1.0, 0)], [(0.0, aa), (0.30, aa), (0.75, oo), (1.2, oo)], 0.42, 0.14, 0.10, 0.006,
              puff=[(0, 0.5), (0.1, 0.7), (0.4, 1.0), (0.7, 0.9), (0.95, 0.4), (1.1, 0)])
    add(x, v, 0.0)
    # her wings give out: beat after beat, slower and weaker
    at = 0.10; gap = 0.055; g = 0.5
    while at < 1.35: m = int(0.05 * SR); u = np.arange(m) / m; add(x, noise(rng, m, 160, 2600) * np.sin(np.pi * u) ** 2, at, g * rng.uniform(0.6, 1.0)); at += gap * rng.uniform(0.85, 1.2); gap *= 1.10; g *= 0.90
    f = 230 * 2 ** (-2.0 * np.clip(t / 1.1, 0, 1)); ph = TAU * np.cumsum(f) / SR; x += 0.10 * np.tanh(2.0 * np.sin(ph)) * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.5)   # (and what is a machine in her, running down)
    return level(finish(hall(rng, x, 0.34, 1.2), 0.3), -23.5)

def down(seed):
    rng = np.random.default_rng(seed); n = int(0.8 * SR); t = T(n); x = np.zeros(n)
    def thump(at, g, f): m = int(0.4 * SR); u = np.arange(m) / SR; add(x, np.sin(TAU * np.cumsum(f + 60 * np.exp(-u / 0.018)) / SR) * np.exp(-u / 0.075) * 1.2 + noise(rng, m, 90, 520) * np.exp(-u / 0.042) * 0.8 + noise(rng, m, 520, 2200) * np.exp(-u / 0.014) * 0.35, at, g)   # soft, and heavy
    thump(0.0, 1.0, 58); thump(rng.uniform(0.085, 0.12), 0.55, 74); thump(rng.uniform(0.22, 0.28), 0.26, 88)
    x += modes(n, [131, 212, 338, 497], [0.16, 0.12, 0.08, 0.05], [0.26, 0.20, 0.14, 0.09], rng)   # (the steel deck under her)
    m = int(0.3 * SR); add(x, noise(rng, m, 1500, 6000) * np.sin(np.pi * np.linspace(0, 1, m) ** 0.6) ** 2 * np.clip(1 + 0.7 * wander(rng, m, 30), 0, None), 0.05, 0.10)   # (her wings and ruffles settling)
    return level(finish(hall(rng, x, 0.34, 0.8), 0.15), -24.5)

def spear(seed):
    rng = np.random.default_rng(seed); n = int(1.35 * SR); x = np.zeros(n); at = 0.0; g = 1.0; gap = rng.uniform(0.15, 0.20); k = rng.uniform(0.97, 1.03)
    for j in range(9):   # an ash shaft with an iron head: end after end on the deck, faster and faster
        m = int(0.5 * SR); add(x, modes(m, [k * v for v in (212, 585, 1130, 1840, 2750)], [0.045, 0.034, 0.024, 0.015, 0.010], [0.9, 0.7, 0.45, 0.3, 0.18], rng) + 0.45 * noise(rng, m, 700, 5500) * np.exp(-np.arange(m) / SR / 0.004), at, g)
        if j % 2 == 0: add(x, modes(m, [k * v for v in (1480, 2390, 3920, 5650, 7900)], [0.20, 0.16, 0.11, 0.07, 0.04], [0.40, 0.34, 0.28, 0.18, 0.10], rng), at + 0.002, g * 0.8)
        at += gap; gap *= rng.uniform(0.62, 0.80); g *= rng.uniform(0.62, 0.80)
        if at > 0.85: break
    return level(finish(hall(rng, x, 0.36, 0.9), 0.25), -26.0)

def pot(seed):
    rng = np.random.default_rng(seed); n = int(0.95 * SR); x = np.zeros(n); at = 0.0; g = 1.0; gap = rng.uniform(0.16, 0.22); k = rng.uniform(0.95, 1.06)
    for j in range(5):   # hollow, thick-walled, something heavy moving about in it
        m = int(0.4 * SR); add(x, modes(m, [k * v for v in (186, 402, 655, 1040, 1620)], [0.075, 0.050, 0.034, 0.020, 0.012], [1.0, 0.62, 0.40, 0.24, 0.14], rng) + 0.35 * noise(rng, m, 400, 3200) * np.exp(-np.arange(m) / SR / 0.006), at, g); add(x, blub(rng, 150, 260, 0.09), at + 0.05, g * 0.30)
        at += gap; gap *= rng.uniform(0.6, 0.75); g *= rng.uniform(0.45, 0.62)
    return level(finish(hall(rng, x, 0.32, 0.8), 0.2), -27.0)

def crown(seed):
    rng = np.random.default_rng(seed); n = int(1.6 * SR); x = np.zeros(n); at = 0.0; g = 1.0; gap = rng.uniform(0.12, 0.16); k = rng.uniform(0.97, 1.03)
    for j in range(16):   # a thin gold ring: it rings, tips from point to point and spins down
        m = int(0.7 * SR); add(x, modes(m, [k * v * rng.uniform(0.996, 1.004) for v in (1870, 2940, 4310, 5980, 8240, 10900)], np.array([0.26, 0.21, 0.15, 0.10, 0.06, 0.04]) * (1.0 if j < 2 else 0.45), [0.75, 1.0, 0.72, 0.5, 0.32, 0.18], rng), at, g)
        at += gap; gap = max(0.022, gap * 0.80); g *= 0.80
        if at > 1.05: break
    return level(finish(hall(rng, x, 0.36, 1.0, 6500.0), 0.35), -28.5)

MADE = {
    'queen_wings': lambda: [wings(5001)],
    'queen_shimmer': lambda: [shimmer(5101)], 'queen_roar': lambda: [roar(5111), roar(5112)], 'queen_star': lambda: [star(5121)], 'queen_swing': lambda: [swing(5131), swing(5132)],
    'queen_ha': lambda: [ha(5141), ha(5142)], 'queen_yell': lambda: [yell(5151), yell(5152)], 'queen_burst': lambda: [burst(5161), burst(5162)], 'queen_dash': lambda: [dash(5171)], 'queen_jet': lambda: [jet(5181)],
    'queen_twirl': lambda: [twirl(5201)], 'queen_pop': lambda: [pop(5211), pop(5212)], 'queen_ooze': lambda: [ooze(5221)], 'queen_gasp': lambda: [gasp(5231)], 'queen_sip': lambda: [sip(5241), sip(5242), sip(5243), sip(5244)],
    'queen_drip': lambda: [drip(5251), drip(5252)], 'queen_hum': lambda: [hum(5262)], 'queen_heal': lambda: [heal(5271)], 'queen_lid': lambda: [lid(5281), lid(5282)],
    'queen_fall': lambda: [fall(5301)], 'queen_down': lambda: [down(5311), down(5312)], 'queen_spear': lambda: [spear(5321), spear(5322)], 'queen_pot': lambda: [pot(5331), pot(5332)], 'queen_crown': lambda: [crown(5341)],
}
LOOPS = ('queen_wings', 'queen_jet')   # (left as they are: they go round)

def main():
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        for i, x in enumerate(f()):
            nm = name if i == 0 else '%s__%d' % (name, i)
            if name not in LOOPS: x = x.copy(); x[:20] *= np.sin(np.linspace(0, np.pi / 2, 20)) ** 2   # (0.45 ms for its first swing)
            write(nm, x, name in LOOPS); print('%-16s %.2f s  가장 큰 값 %.2f  평균 %.1f dB  귀에 가장 크게 들리는 0.05초 %.1f dB' % (nm, len(x) / SR, np.abs(x).max(), 20 * np.log10(rms(x)), loudest(x)))

if __name__ == '__main__': main()
