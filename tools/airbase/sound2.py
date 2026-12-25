#!/usr/bin/env python3
"""최종장2(강릉 공군 기지 탈환)에서만 나는 소리를 만듭니다 ((다음 버전)):
python sound2.py [이름 앞부분 ...]   (AIRBASE_SOUNDS: 들어 볼 다른 폴더에)
총소리·폭발·낙하산·무전기 들은 최종장1의 것(sound.py)과 게임에 있던 것을 함께 씁니다. 모두 녹음이 아니라 셈으로 만든 소리입니다.
- f2_jet: 우리 전투기 두 대가 머리 위 80 m를 시속 750 km로 지나갑니다. 멀리서 가는 소리가 다가와(다가오는 동안 높고 지나가면 낮음) 머리
  위에서 찢어지고, 우르릉거리며 바다 쪽으로 멀어집니다. 가장 큰 때가 처음에서 2.4초(OVER, assault.gd의 JET_LEAD와 같음).
- f2_radar: 레이더가 도는 고리(모터와 톱니, 돔 안에서 안테나가 도는 바람). 게임이 켜진 만큼 높이와 크기를 올립니다.   f2_on: 다 켜졌을 때.
- f2_beep: 탄약고의 폭약에서 나는 신호음(등불과 함께).
- f2_smoke: 연막탄이 터져 김이 새는 소리.   f2_land(2): 낙하산으로 내려선 사람이 풀밭을 딛는 소리.   f2_boot(4): 달리는 군홧발.
- f2_rope(3): 국기 줄을 당기는 소리(줄, 도르래, 깃대에 부딪는 쇠고리).   f2_flap: 다 오른 국기가 바람을 받아 펄럭이는 소리.
적는 방법과 크기 맞추기, 난수는 sound.py와 같습니다. numpy와 scipy가 필요합니다."""
import importlib.util
import os
import sys
import numpy as np
from scipy import signal

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('airbase_sound', os.path.join(HERE, 'sound.py'))
A = importlib.util.module_from_spec(_s)
_s.loader.exec_module(A)
D, SR, TAU = A.D, A.SR, A.TAU
noise, sweep, knock, blast, with_air = A.noise, A.sweep, A.knock, A.blast, A.with_air
C = 340.0
OVER = 2.4


# ------------------------------------------------------------------------------------------------ 하늘
def shaped(rng, n, gain, hop=512, win=2048):
    """소리결이 때마다 바뀌는 잡음: gain(때마다, 높이마다)"""
    f, t, X = signal.stft(rng.standard_normal(n + win), SR, nperseg=win, noverlap=win - hop)
    X *= gain(np.minimum(t, n / SR)[None, :], f[:, None])
    return signal.istft(X, SR, nperseg=win, noverlap=win - hop)[1][:n]


def jet():
    rng = np.random.default_rng(8301)
    n = int(9.6 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for high, side, behind, g in ((84.0, 18.0, 0.0, 1.0), (97.0, 20.0, 46.0, 0.86)):
        V, near = 210.0, np.hypot(high, side)
        te = np.linspace(-9, 14, 60000)                                             # 소리가 떠난 때(머리 위가 0)와 그것이 들리는 때
        x = V * te - behind
        d = np.sqrt(near * near + x * x)
        at = te + d / C - near / C
        when = t - OVER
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
            loud = (0.30 + 0.70 * np.exp(-((k - 2.35) / 0.75) ** 2)) * (near / r) ** 1.05
            return hay * loud * np.exp(-r * 0.00052 * (np.maximum(f, 20) / 1000) ** 1.35)
        y = shaped(rng, n, roar) * 26

        def hiss(q, f):
            r, k, dp = Dm(q, dist), Dm(q, a), Dm(q, dop)
            u = np.log2(np.maximum(f, 20) / (2300 * dp ** 0.6))
            return np.exp(-(u / 0.85) ** 2) * np.exp(-((k - 1.1) / 0.75) ** 2) * (near / r) ** 1.0 * np.exp(-r * 0.0011 * (np.maximum(f, 20) / 1000) ** 1.3)
        y += shaped(rng, n, hiss) * 13
        # 엔진의 날개 소리: 다가올 때 높고 지나가면 뚝 낮아짐
        for f0, gg in ((1880.0, 0.62), (2430.0, 0.46), (3760.0, 0.20)):
            wob = 1 + 0.004 * np.interp(t, np.linspace(0, n / SR, 60), rng.standard_normal(60))
            y += gg * np.sin(sweep(f0 * dop * wob)) * np.clip((c + 0.35) / 1.0, 0, 1) ** 1.2 * (near / dist) ** 0.9 * np.exp(-dist / 700) * (1 + 0.5 * noise(rng, n, 0, 40) * 18)
        # 뒤에서 나는 찢어지는 소리: 끝이 뾰족한 파도들
        crack = np.zeros(n)
        q = OVER - 0.2 + behind / V
        while q < OVER + 4.6:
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
    out = D.level(D.finish(out, 2.2, 0.5), -13.5, 0.62)
    return SR // 2, A.half_rate(out)


# ------------------------------------------------------------------------------------------------ 기지
def radar():
    rng = np.random.default_rng(8310)
    n = int(4.0 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for k, g in ((1, 0.55), (2, 0.80), (3, 0.34), (4, 0.30), (6, 0.16), (8, 0.10)):      # 전기가 우는 소리
        x += g * np.sin(TAU * 60 * k * t + rng.uniform(0, TAU))
    ph = D.ring_turns(286 * (1 + D.ring_wander(rng, n, 7, 0.006)), n)                    # 톱니
    x += 0.42 * np.sin(ph + 0.8 * np.sin(ph / 13 * 1.0)) * (1 + 0.35 * np.sin(TAU * 0.5 * t)) + 0.20 * np.sin(2 * ph + 1) + 0.10 * np.sin(5 * ph)
    air = D.ring_noise(rng, n, [(40, -30), (120, -10), (260, -2), (520, 0), (1100, -7), (2600, -20), (6000, -44), (20000, -90)])
    x = 0.75 * x / D.rms(x) + 0.95 * air * (0.30 + 0.70 * np.clip(np.sin(TAU * 0.5 * t), 0, 1) ** 2.2)      # 안테나가 도는 바람: 2초에 한 바퀴
    return SR // 2, D.quiet_seam(A.half_ring(x * D.db(-24.0) / D.rms(x)))


def on():
    rng = np.random.default_rng(8311)
    n = int(1.7 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for at, f, g in ((0.0, 420, 1.0), (0.055, 760, 0.6), (0.30, 520, 0.75)):            # 차단기를 올림
        D.add(x, knock(rng, f, 0.035, 0.16, 0.9), at, g)
    rise = np.clip((t - 0.30) / 0.9, 0, 1)
    ph = sweep(70 + 50 * rise)
    x += 0.30 * (np.sin(ph) + 0.6 * np.sin(2 * ph + 1) + 0.3 * np.sin(4 * ph)) * rise * np.exp(-np.clip(t - 1.1, 0, 9) / 0.22)
    for at, f in ((0.86, 880.0), (1.04, 1318.5)):                                      # 켜졌다는 신호 둘
        m = int(0.34 * SR)
        s = np.arange(m) / SR
        D.add(x, (np.sin(TAU * f * s) + 0.25 * np.sin(TAU * 2 * f * s)) * np.exp(-s / 0.085) * np.clip(s / 0.004, 0, 1), at, 0.42)
    return SR, D.level(D.finish(x, 0.15), -21.0)


def beep():
    rng = np.random.default_rng(8312)
    n = int(0.16 * SR)
    t = np.arange(n) / SR
    env = np.clip(t / 0.003, 0, 1) * np.clip((0.085 - t) / 0.006, 0, 1)
    x = np.tanh(1.8 * np.sin(TAU * 2093 * t)) * env + 0.25 * np.sin(TAU * 4186 * t) * env
    x = D.band(x, 900, 7000, 1) + 0.02 * noise(rng, n, 400, 4000) * env
    return SR, D.level(D.finish(x, 0.03), -27.0)


def smoke():
    rng = np.random.default_rng(8320)
    n = int(3.6 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    D.add(x, blast(int(0.03 * SR), 0.0024, 1.4), 0.0, 0.8)
    D.add(x, knock(rng, 1250, 0.022, 0.09, 0.5), 0.004, 0.6)
    raw = rng.standard_normal(n)
    spit = np.clip(np.interp(t, np.linspace(0, n / SR, 150), 0.75 + 0.42 * rng.standard_normal(150)), 0.15, 2)
    env = np.clip((t - 0.05) / 0.10, 0, 1) * (0.35 * np.exp(-t / 0.5) + 0.65 * np.exp(-np.clip(t - 0.8, 0, 9) / 0.95))
    x += (0.95 * D.band(raw, 1500, 9500, 1) + 0.9 * D.band(raw, 260, 1100)) * spit * env * 0.55
    x = with_air(rng, x, 0.18, 1.2, 1500)
    return SR, D.level(D.finish(x, 0.6), -22.0)


def land(seed):
    rng = np.random.default_rng(8330 + seed)
    n = int(0.75 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for at, g in ((0.0, 1.0), (0.055 + 0.02 * seed, 0.7), (0.24 + 0.05 * seed, 0.42)):   # 두 발, 그리고 무릎
        m = int(0.30 * SR)
        s = np.arange(m) / SR
        D.add(x, np.sin(sweep(52 + 58 * np.exp(-s / 0.022))) * np.exp(-s / 0.055) * np.clip(s / 0.002, 0, 1), at, 1.0 * g)
        D.add(x, noise(rng, m, 220, 2600, 1) * np.exp(-s / 0.045) * np.clip(s / 0.004, 0, 1), at, 0.85 * g)
    A.rattle(rng, x, 0.01, 0.42, 22, 0.16)                                             # 멜빵의 쇠고리와 짐
    x += 0.16 * noise(rng, n, 500, 4200, 1) * np.exp(-((t - 0.20) / 0.14) ** 2)
    return SR, D.level(D.finish(x, 0.12), -22.5)


def boot(seed):
    rng = np.random.default_rng(8340 + seed)
    n = int(0.24 * SR)
    t = np.arange(n) / SR
    x = 0.9 * np.sin(sweep(66 + 60 * np.exp(-t / 0.010))) * np.exp(-t / 0.028) * np.clip(t / 0.001, 0, 1)
    x += 0.9 * noise(rng, n, 160, 1300, 1) * np.exp(-t / 0.016)
    toe = 0.050 + 0.008 * seed                                                         # 뒤꿈치 다음에 앞창
    s = np.clip(t - toe, 0, 9)
    x += 0.55 * noise(rng, n, 500, 5200, 1) * np.exp(-s / 0.026) * (t > toe) * np.clip(s / 0.006, 0, 1)
    x += 0.10 * noise(rng, n, 900, 4800, 1) * np.exp(-((t - 0.13) / 0.05) ** 2)            # 옷과 멜빵이 스침
    return SR, D.level(D.finish(x, 0.05), -26.0)


def rope(seed):
    rng = np.random.default_rng(8350 + seed)
    n = int(0.86 * SR)
    t = np.arange(n) / SR
    pull = np.clip(np.sin(np.pi * np.clip((t - 0.02) / 0.52, 0, 1)), 0, 1) ** 0.7
    weave = 1 + 0.55 * np.sin(sweep(95 + 55 * pull)) * pull                             # 줄의 꼬임이 손과 도르래를 지나감
    x = 0.40 * noise(rng, n, 600, 5200, 1) * pull * weave
    f = 1180 + 160 * seed + 330 * pull + 26 * np.sin(TAU * 31 * t)
    x += 0.055 * (np.sin(sweep(f)) + 0.5 * np.sin(2 * sweep(f) + 0.4)) * np.clip((pull - 0.55) / 0.45, 0, 1) ** 1.5      # 도르래가 삐걱
    D.add(x, D.modes(int(0.45 * SR), np.array([1.0, 2.71, 5.18]) * (1410 + 90 * seed), [0.16, 0.09, 0.05], [0.5, 0.34, 0.2], rng), 0.56 + 0.03 * seed, 0.11)   # 쇠고리가 깃대를 침
    D.add(x, knock(rng, 1900, 0.014, 0.06, 0.2), 0.56 + 0.03 * seed, 0.10)
    return SR, D.level(D.finish(x, 0.10), -27.0)


def flap():
    rng = np.random.default_rng(8360)
    n = int(2.6 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    at = 0.04
    while at < 2.2:                                                                  # 천이 바람을 받아 채는 소리
        m = int(0.20 * SR)
        s = np.arange(m) / SR
        g = (0.55 + 0.45 * np.exp(-at / 0.5)) * rng.uniform(0.6, 1.0) * np.clip((2.5 - at) / 1.2, 0, 1)
        D.add(x, noise(rng, m, 130, 1500, 1) * np.exp(-s / 0.030) * np.clip(s / 0.006, 0, 1) + 0.8 * np.sin(sweep(80 + 50 * np.exp(-s / 0.02))) * np.exp(-s / 0.03) * np.clip(s / 0.004, 0, 1), at, g)
        D.add(x, noise(rng, m, 1200, 6000, 1) * np.exp(-s / 0.012), at + 0.004, 0.35 * g)
        at += rng.uniform(0.09, 0.19)
    x += 0.10 * noise(rng, n, 200, 900, 1) * np.sin(np.pi * t / 2.6)
    return SR, D.level(D.finish(x, 0.4), -24.0)


MADE = {'f2_jet': jet, 'f2_radar': radar, 'f2_on': on, 'f2_beep': beep, 'f2_smoke': smoke, 'f2_flap': flap}
for _name, _f, _n in (('land', land, 2), ('boot', boot, 4), ('rope', rope, 3)):
    for _k in range(_n):
        MADE['f2_%s%s' % (_name, '__%d' % _k if _k else '')] = (lambda f, k: lambda: f(k))(_f, _k)


if __name__ == '__main__':
    os.makedirs(A.OUT, exist_ok=True)
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want):
            continue
        sr, x = f()
        A.write(name, sr, x)
        A.told(name, sr, x)
