#!/usr/bin/env python3
"""최종장2(밤의 해안 진지)에서만 나는 소리를 만듭니다 (1.121.0):
python sound.py [이름 앞부분 ...]   (COAST_SOUNDS: 들어 볼 다른 폴더에)
총소리·폭발·탄띠·무전기 들은 최종장1의 것(tools/airbase/sound.py)을, 비행기의 소리는 tools/saetbyol·tools/an2의 것을 함께 씁니다. 목소리는
voice.py가 만듭니다. 모두 녹음이 아니라 셈으로 만든 소리입니다.
- f3_sea: 언덕 위에서 듣는 밤바다의 고리(14초). 큰 파도 셋이 차례로 일어서 부서지고 모래를 긁으며 물러나고, 북동풍이 풀과 철조망을 훑음.
- f3_tube(2): 뒤에서 조명탄을 쏘아 올리는 '퉁'.   f3_pop(3): 조명탄이 하늘에서 터져 불이 붙는 소리.
- f3_jet: 적 전투기 한 대가 머리 위로 낮게 지나감(가장 큰 때가 처음에서 1.9초: JET).   f3_ours: 끝에 우리 전투기 네 대가 바다로 나감
  (2.4초: OURS, rescue.gd와 같음).
- f3_30mm(3): 비호의 30 mm 두 문이 쏘는 짧은 한 토막(0.45초: BURST). 게임이 이어 붙임.   f3_tracks: 산길을 내려오는 비호의 엔진과 궤도(고리).
- f3_noise(3): 무전이 끊겼을 때의 잡음(누가 말하는데 알아들을 수 없음).
적는 방법과 크기 맞추기, 난수는 tools/airbase/sound.py와 같습니다. numpy와 scipy가 필요합니다."""
import importlib.util
import os
import sys
import numpy as np
from scipy import signal

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('airbase_sound', os.path.join(HERE, '..', 'airbase', 'sound.py'))
A = importlib.util.module_from_spec(_s)
_s.loader.exec_module(A)
A.OUT = os.environ.get('COAST_SOUNDS') or os.path.join(HERE, '..', '..', 'godot', 'sounds')
D, SR, TAU = A.D, A.SR, A.TAU
noise, sweep, knock, blast, with_air = A.noise, A.sweep, A.knock, A.blast, A.with_air
C = 340.0
JET, OURS, BURST = 1.9, 2.4, 0.45


# ------------------------------------------------------------------------------------------------ 바다
def sea():
    rng = np.random.default_rng(9101)
    T = 14.0
    n = int(T * SR)
    t = np.arange(n) / SR
    deep = D.ring_noise(rng, n, [(25, -20), (55, -6), (110, 0), (240, -3), (520, -11), (1200, -25), (3000, -46), (20000, -90)]) * (1 + D.ring_wander(rng, n, 6, 0.28))
    body = D.ring_noise(rng, n, [(60, -24), (160, -5), (380, 0), (900, -4), (2000, -12), (4500, -24), (9000, -38), (20000, -80)])
    foam = D.ring_noise(rng, n, [(300, -40), (900, -14), (2200, -2), (4200, 0), (7000, -5), (10500, -16), (20000, -50)])
    x = 0.62 * deep
    for at, big in ((1.1, 1.0), (5.6, 0.72), (9.7, 0.88)):                             # 파도 셋: 일어서고(1.5초) 부서지고 물러남
        s = (t - at + T / 2) % T - T / 2
        up = np.exp(np.minimum(s, 0) / 0.62)
        crash = np.where(s < 0, up, np.exp(-np.maximum(s, 0) / 0.95))
        wash = np.where(s < 0, np.exp(np.minimum(s, 0) / 0.28), 0.30 + 0.70 * np.exp(-np.maximum(s, 0) / 0.5)) * np.exp(-np.maximum(s, 0) / 1.9)
        drag = np.exp(-((s - 3.1) / 0.9) ** 2)                                         # 물러나며 모래를 긁음
        x += big * (1.55 * body * crash + 0.52 * foam * wash + 0.13 * foam * drag)
    gust = np.exp(0.62 * D.ring_wander(rng, n, 11, 1.0))
    wind = D.ring_noise(rng, n, [(25, -24), (70, -8), (150, -1), (320, 0), (700, -9), (1500, -21), (4000, -42), (20000, -90)]) * gust
    grass = D.ring_noise(rng, n, [(400, -40), (1500, -12), (3200, 0), (5200, -3), (9000, -14), (20000, -40)]) * gust ** 2.4
    wire = D.ring_noise(rng, n, [(300, -60), (560, -22), (640, 0), (700, -4), (790, -26), (1300, -60), (20000, -90)]) * gust ** 3.0      # 바람이 철조망에서 우는 소리
    x += 0.62 * wind + 0.085 * grass + 0.055 * wire
    return SR // 2, D.quiet_seam(A.half_ring(x * D.db(-28.0) / D.rms(x)))


# ------------------------------------------------------------------------------------------------ 조명탄
def tube(seed):
    rng = np.random.default_rng(9110 + seed)
    n = int(1.9 * SR)
    t = np.arange(n) / SR
    x = 0.70 * blast(n, 0.0040 + 0.0005 * seed, 1.4, 0.0005)
    x += 0.42 * np.sin(sweep(76 + 70 * np.exp(-t / 0.040))) * np.exp(-t / 0.075)
    x += 0.30 * D.modes(n, [214 - 9 * seed, 467, 903, 1370], [0.085, 0.060, 0.036, 0.022], [1.0, 0.55, 0.30, 0.16], rng)      # 관이 울림
    x += 1.05 * noise(rng, n, 220, 2400) * np.exp(-t / 0.050)
    x += 0.16 * noise(rng, n, 700, 5200, 1) * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.42)                              # 올라가는 바람 소리
    x = with_air(rng, x, 0.45, 1.5, 1300, first=((0.12, 0.42), (0.31 + 0.03 * seed, 0.30), (0.72, 0.18)))
    return SR, D.level(D.finish(x, 0.4), -18.5)


def pop(seed):
    rng = np.random.default_rng(9120 + seed)
    n = int(2.4 * SR)
    t = np.arange(n) / SR
    x = 0.75 * blast(n, 0.0026 + 0.0003 * seed, 1.5, 0.0004)
    x += 1.5 * noise(rng, n, 200, 1300) * np.exp(-t / 0.036) + 0.16 * np.sin(sweep(96 + 70 * np.exp(-t / 0.03))) * np.exp(-t / 0.07)
    burn = noise(rng, n, 900, 6200, 1) * (0.45 + 0.55 * np.clip(noise(rng, n, 0, 38) * 24, -0.6, 1.6))                    # 불이 붙어 치익거림
    x += 0.17 * burn * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.75)
    for _ in range(22):
        m = int(0.012 * SR)
        s = np.arange(m) / SR
        D.add(x, noise(rng, m, 1200, 8000, 1) * np.exp(-s / rng.uniform(0.0008, 0.003)), 0.06 + 1.5 * rng.random() ** 1.6, 0.12 * rng.uniform(0.2, 1.0))
    x = with_air(rng, x, 0.62, 2.0, 1000, first=((0.24 + 0.03 * seed, 0.5), (0.61, 0.34), (1.10, 0.2)))
    return SR, D.level(D.finish(x, 0.7), -20.0)


# ------------------------------------------------------------------------------------------------ 전투기
def shaped(rng, n, gain, hop=512, win=2048):
    """소리결이 때마다 바뀌는 잡음: gain(때마다, 높이마다)"""
    f, t, X = signal.stft(rng.standard_normal(n + win), SR, nperseg=win, noverlap=win - hop)
    X *= gain(np.minimum(t, n / SR)[None, :], f[:, None])
    return signal.istft(X, SR, nperseg=win, noverlap=win - hop)[1][:n]


def jets(seed, T, over, V, planes, loud):
    """전투기가 머리 위를 지나감: 다가오는 동안 높고 지나가면 낮음. planes: (높이, 옆으로, 뒤로, 크기)마다 한 대"""
    rng = np.random.default_rng(seed)
    n = int(T * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for high, side, behind, g in planes:
        near = np.hypot(high, side)
        te = np.linspace(-9, 14, 60000)                                             # 소리가 떠난 때(머리 위가 0)와 그것이 들리는 때
        x = V * te - behind
        d = np.sqrt(near * near + x * x)
        at = te + d / C - near / C
        when = t - over
        dist, along = np.interp(when, at, d), np.interp(when, at, x)
        c = -along / dist                                                           # 앞에서 다가오면 1, 뒤로 멀어지면 -1
        dop = 1 / np.clip(1 - V / C * c, 0.3, 3)
        a = np.arccos(np.clip(c, -1, 1))
        Dm = lambda q, v: np.interp(q, t, v)

        def roar(q, f):
            r, k, dp = Dm(q, dist), Dm(q, a), Dm(q, dop)
            peak = (620 - 400 * np.clip((k - 0.6) / 1.9, 0, 1)) * dp ** 0.8          # 앞은 쉭쉭, 뒤는 우르릉
            u = np.log2(np.maximum(f, 20) / peak)
            hay = 10 ** (-np.where(u > 0, 7.0 * u, -4.6 * u) / 20)
            loud_ = (0.30 + 0.70 * np.exp(-((k - 2.35) / 0.75) ** 2)) * (near / r) ** 1.05
            return hay * loud_ * np.exp(-r * 0.00052 * (np.maximum(f, 20) / 1000) ** 1.35)
        y = shaped(rng, n, roar) * 26

        def hiss(q, f):
            r, k, dp = Dm(q, dist), Dm(q, a), Dm(q, dop)
            u = np.log2(np.maximum(f, 20) / (2300 * dp ** 0.6))
            return np.exp(-(u / 0.85) ** 2) * np.exp(-((k - 1.1) / 0.75) ** 2) * (near / r) ** 1.0 * np.exp(-r * 0.0011 * (np.maximum(f, 20) / 1000) ** 1.3)
        y += shaped(rng, n, hiss) * 13
        for f0, gg in ((1880.0, 0.62), (2430.0, 0.46), (3760.0, 0.20)):              # 엔진의 날개 소리: 다가올 때 높고 지나가면 뚝 낮아짐
            wob = 1 + 0.004 * np.interp(t, np.linspace(0, n / SR, 60), rng.standard_normal(60))
            y += gg * np.sin(sweep(f0 * dop * wob)) * np.clip((c + 0.35) / 1.0, 0, 1) ** 1.2 * (near / dist) ** 0.9 * np.exp(-dist / 700) * (1 + 0.5 * noise(rng, n, 0, 40) * 18)
        crack = np.zeros(n)                                                          # 뒤에서 나는 찢어지는 소리: 끝이 뾰족한 파도들
        q = over - 0.2 + behind / V
        while q < min(T - 0.1, over + 4.6):
            i = int(q * SR)
            w = np.exp(-((a[min(i, n - 1)] - 2.25) / 0.55) ** 2) * (near / dist[min(i, n - 1)]) ** 0.9
            D.add(crack, blast(int(0.012 * SR), rng.uniform(0.0011, 0.0026), 1.3), q, rng.lognormal(-0.2, 0.55) * w)
            q += rng.exponential(1 / 95.0)
        y += 1.05 * D.band(crack, 60, 5200, 1)
        late = SR * (0.0009 + 0.0062 * near / dist)                                   # 땅에 되튄 소리가 조금 늦게 겹침
        i = np.arange(n) - late
        y += 0.42 * np.interp(i, np.arange(n), y, left=0.0)
        out += g * y
    out *= 1 + 0.16 * np.interp(t, np.linspace(0, n / SR, 90), rng.standard_normal(90))      # 바람에 실려 커졌다 작아짐
    out = with_air(rng, out, 0.30, 2.6, 900)
    out = D.level(D.finish(out, 2.2, 0.35), loud, 0.66)
    return SR // 2, A.half_rate(out)


def jet(): return jets(9301, 7.6, JET, 230.0, ((92.0, 24.0, 0.0, 1.0),), -14.5)
def ours(): return jets(9302, 11.5, OURS, 235.0, ((78.0, 15.0, 0.0, 0.8), (78.0, 16.0, 8.0, 0.8), (88.0, 46.0, 34.0, 0.7), (88.0, 47.0, 52.0, 0.7)), -13.0)


# ------------------------------------------------------------------------------------------------ 비호
def mm30(seed):
    rng = np.random.default_rng(9200 + seed)
    n = int(1.9 * SR)
    x = np.zeros(n)
    for k in range(9):
        at = max(0.0, k * BURST / 9 + rng.normal(0, 0.0012))
        m = int(0.13 * SR)
        t = np.arange(m) / SR
        g = np.exp(rng.normal(0, 0.07)) * (1.0 if k % 2 == 0 else 0.86)
        y = 0.80 * blast(m, 0.0030 * np.exp(rng.normal(0, 0.04)), 1.5)
        y += 0.40 * np.sin(sweep(84 + 80 * np.exp(-t / 0.014))) * np.exp(-t / 0.024)
        y += 1.75 * noise(rng, m, 210, 2600) * np.exp(-t / 0.013) + 0.55 * noise(rng, m, 1500, 8000, 1) * np.exp(-t / 0.006)
        D.add(x, y, at, g)
    x = with_air(rng, x, 0.62, 1.7, 1100, first=((0.16, 0.45), (0.41 + 0.03 * seed, 0.34), (0.88, 0.2)))
    x = np.tanh(1.2 * x / np.abs(x).max() * 1.5)
    return SR, D.level(D.finish(x, 0.5), -17.0)


def tracks():
    rng = np.random.default_rng(9210)
    n = int(4.0 * SR)
    t = np.arange(n) / SR
    ph = D.ring_turns(31.0 * (1 + D.ring_wander(rng, n, 5, 0.035)), n)                 # 엔진: 한 바퀴에 네 번 터지는 디젤
    x = np.zeros(n)
    for k, g in ((1, 0.30), (2, 0.55), (4, 1.0), (6, 0.30), (8, 0.46), (12, 0.20), (16, 0.14), (20, 0.07)):
        x += g * np.sin(k * ph + rng.uniform(0, TAU) + 0.35 * np.sin(ph + k))
    x = np.tanh(0.8 * x)
    x = 0.9 * x / D.rms(x) + 0.75 * D.ring_noise(rng, n, [(22, -8), (45, 0), (90, -3), (180, -10), (400, -20), (1000, -36), (20000, -90)])
    clack = np.zeros(n)
    count = int(round(13.0 * 4.0))
    for k in range(count):                                                          # 궤도의 마디가 바퀴를 넘는 소리
        m = int(0.07 * SR)
        s = np.arange(m) / SR
        y = D.modes(m, [f * np.exp(rng.normal(0, 0.05)) for f in (380, 760, 1240, 2130)], [0.022, 0.016, 0.011, 0.007], [1.0, 0.7, 0.5, 0.3], rng) + 0.7 * noise(rng, m, 300, 3400) * np.exp(-s / 0.006)
        A.ring_add(clack, y, (k + rng.normal(0, 0.09)) / 13.0, np.exp(rng.normal(0, 0.45)))
    x += 0.62 * clack / D.rms(clack)
    whine = np.sin(D.ring_turns(1130 * (1 + D.ring_wander(rng, n, 4, 0.02)), n))
    x += 0.05 * whine + 0.22 * D.ring_noise(rng, n, [(300, -30), (900, -4), (1900, 0), (3600, -9), (8000, -30), (20000, -70)])      # 흡기와 자갈
    return SR // 2, D.quiet_seam(A.half_ring(x * D.db(-21.0) / D.rms(x)))


# ------------------------------------------------------------------------------------------------ 끊긴 무전
def static(seed):
    rng = np.random.default_rng(9220 + seed)
    T = 1.7 + 0.35 * seed
    n = int(T * SR)
    t = np.arange(n) / SR
    hiss = noise(rng, n, 420, 3300, 2)
    hiss /= D.rms(hiss)
    # 목소리 같은 덩어리: 입 모양 둘이 바뀌는 잡음과 떨리는 목청. 말이 되지는 않음
    f0 = 118 * np.exp(0.10 * np.interp(t, np.linspace(0, T, 9), rng.standard_normal(9)))
    buzz = signal.sawtooth(sweep(f0))
    talk = np.zeros(n)
    for lo, hi in ((420, 900), (1000, 2300)):
        f = np.interp(t, np.linspace(0, T, int(T * 7)), rng.uniform(lo, hi, int(T * 7)))
        for k in range(8):                                                          # 지나가는 창마다 그때의 울림
            a, b = k * n // 8, (k + 1) * n // 8
            mid = float(f[(a + b) // 2])
            talk[a:b] += D.band(buzz, mid * 0.86, mid * 1.16, 2)[a:b]
    syll = np.clip(np.sin(TAU * (4.6 + 0.5 * seed) * t + 1.2 * np.sin(TAU * 0.7 * t)), 0, 1) ** 0.6
    k = int(T / 0.05) + 3
    gate = np.interp(t, np.arange(k) * 0.05, np.clip(rng.normal(0.62, 0.5, k), 0.05, 1.5))
    f = 1300 + 600 * np.sin(TAU * 0.6 * t + seed) + 160 * np.sin(TAU * 2.3 * t)
    x = 0.50 * hiss * gate + 0.62 * talk / D.rms(talk) * syll * np.clip(1.15 - gate, 0.0, 1) + 0.10 * np.sin(sweep(f)) * gate
    crack = (rng.random(n) < 26 / SR) * rng.uniform(-1, 1, n)
    x += 5.0 * D.band(crack, 500, 3000, 1)
    x *= np.clip(t / 0.006, 0, 1)
    x = np.tanh(1.5 * D.band(x, 340, 3300, 2)) / 1.5
    return SR // 2, A.half_rate(D.level(D.finish(x, 0.10), -23.0, 0.7))


MADE = {'f3_sea': sea, 'f3_jet': jet, 'f3_ours': ours, 'f3_tracks': tracks}
for _name, _f, _n in (('tube', tube, 2), ('pop', pop, 3), ('30mm', mm30, 3), ('noise', static, 3)):
    for _k in range(_n):
        MADE['f3_%s%s' % (_name, '__%d' % _k if _k else '')] = (lambda f, k: lambda: f(k))(_f, _k)

if __name__ == '__main__':
    os.makedirs(A.OUT, exist_ok=True)
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want):
            continue
        sr, x = f()
        A.write(name, sr, x)
        A.told(name, sr, x)
