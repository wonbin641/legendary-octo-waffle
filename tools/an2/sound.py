"""AN-2가 나는 소리를 만듭니다((다음 버전), 최종장1에서 날아다니기 때문): python sound.py   (AN2_SOUNDS: 들어 볼 다른 폴더에)

별 모양으로 둘러선 실린더 아홉 개의 엔진과 큰 프로펠러라, 드론들과 달리 '투투투투' 끊기는 굵은 소리입니다. 고리 셋을 만들고
게임이 기체의 자리와 방향으로 섞습니다(godot/scripts/jetvoice.gd).
- a2_engine: 앞과 옆. 실린더가 1초에 139번 터지는 소리. 실린더마다 세기와 때가 조금씩 달라 두 바퀴마다 한 번 도는 절름거림이 남습니다.
- a2_prop: 프로펠러 날개 넷이 1초에 21번 돌아 85 Hz와 그 곱절로 바람을 치는 소리.
- a2_far: 멀리서. 둘이 서로 어긋나며 느리게 커졌다 작아지는 낮은 웅웅거림.
이음매 없이 도는 법과 적는 법은 샛별 소리 도구(tools/saetbyol/sound.py)와 같고 그 함수를 씁니다. 셈으로 만든 소리이고, 돌릴 때마다 같습니다."""
import importlib.util
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('saetbyol_sound', os.path.join(HERE, '..', 'saetbyol', 'sound.py'))
B = importlib.util.module_from_spec(_s)
_s.loader.exec_module(B)
D, SR, TAU = B.D, B.SR, B.TAU
B.OUT = os.environ.get('AN2_SOUNDS') or os.path.join(HERE, '..', '..', 'godot', 'sounds')
CRANK, PROP, VANES, CYL = 30.83, 21.2, 4, 9             # 크랭크축과 프로펠러가 1초에 도는 수, 날개, 실린더


def fires(rng, n):
    """터지는 때마다의 한 방: 실린더 아홉이 두 바퀴에 한 번씩."""
    turns = int(round(CRANK / 2 * n / SR))
    late, hard = rng.uniform(-0.055, 0.055, CYL), rng.uniform(0.62, 1.30, CYL)
    x = np.zeros((3, n))
    for c in range(turns):
        for i in range(CYL):
            t = ((c + (i + late[i]) / CYL) / turns % 1) * n + rng.normal(0, 0.00022 * SR)
            k = int(np.floor(t))
            u = t - k
            a = hard[i] * rng.uniform(0.86, 1.14)
            x[i % 3, k % n] += a * (1 - u)
            x[i % 3, (k + 1) % n] += a * u
    return x


def ringing(x, h):
    """이음매 없이 도는 x에 h를 입힘"""
    return np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(np.r_[h, np.zeros(len(x) - len(h))]), len(x))


def engine():
    rng = np.random.default_rng(2202)
    n = int(6.0 * SR)
    x = np.zeros(n)
    m = int(0.09 * SR)
    t = np.arange(m) / SR
    for j, f in enumerate(fires(rng, n)):
        w = 1 + 0.05 * (j - 1)
        h = D.modes(m, [82 * w, 141 * w, 236 * w, 372 * w, 610 * w, 940 * w, 1480 * w], [0.030, 0.022, 0.015, 0.010, 0.0065, 0.0042, 0.0028], [1.0, 0.95, 0.80, 0.62, 0.48, 0.32, 0.20], rng)
        h += 0.55 * D.band(rng.standard_normal(m), 300, 2600) * np.exp(-t / 0.0045)            # 배기관에서 터져 나오는 바람
        x += ringing(f, h)
    x /= D.rms(x)
    ph = D.ring_turns(CRANK * (1 + D.ring_wander(rng, n, 5, 0.0010)), n)
    for k, g in ((1, 0.10), (2, 0.07), (0.5, 0.09), (11, 0.030), (16, 0.022), (22, 0.018)):
        turns = round(k * CRANK * n / SR)
        x += g * np.sin(TAU * turns * np.arange(n) / n + rng.uniform(0, TAU)) if k != int(k) else g * np.sin(k * ph + rng.uniform(0, TAU))
    clack = D.ring_noise(rng, n, [(900, -30), (2000, -6), (3600, 0), (6000, -6), (9000, -16), (20000, -36)]) * np.clip(0.4 + 0.6 * np.sin(4.5 * ph * 2), 0, 1) ** 2
    x = x * B.swell(rng, n, 1, 14, 0.10) + 0.13 * clack
    x = np.tanh(0.52 * x / D.rms(x))
    return SR, D.quiet_seam(x * D.db(-21.0) / D.rms(x))


def prop():
    rng = np.random.default_rng(2203)
    n = int(7.0 * SR)
    ph = D.ring_turns(PROP * (1 + D.ring_wander(rng, n, 8, 0.0022)), n)
    x = np.zeros(n)
    for k in range(1, 81):
        m = k / VANES
        g = m ** -0.72 * np.exp(-(m / 13.0) ** 2) if k % VANES == 0 else 0.11 * m ** -0.4 * np.exp(-(k / 34.0) ** 2)
        x += g * rng.uniform(0.7, 1.3) * B.swell(rng, n, 1, 14, 0.24) * np.sin(k * ph + rng.uniform(0, TAU))
    x /= D.rms(x)
    gust = np.clip(0.5 + 0.5 * np.cos(VANES * ph + 1.2), 0, 1) ** 2.5
    air = D.ring_noise(rng, n, [(60, -22), (150, -5), (350, 0), (800, -2), (1800, -8), (4000, -18), (9000, -34), (20000, -50)])
    x += 0.62 * air * (0.35 + gust) * B.swell(rng, n, 2, 30, 0.2)
    x = B.comb(x, SR * (0.0034 + 0.0015 * np.sin(TAU * np.arange(n) / n)), 0.32)
    x = np.tanh(0.44 * x / D.rms(x))
    return SR, D.quiet_seam(x * D.db(-21.5) / D.rms(x))


def far():
    rng = np.random.default_rng(2204)
    n = int(8.5 * SR)
    ph = D.ring_turns(PROP * (1 + D.ring_wander(rng, n, 6, 0.0030)), n)
    fi = D.ring_turns(CRANK * 4.5 * (1 + D.ring_wander(rng, n, 6, 0.0030)), n)
    x = np.zeros(n)
    for w, k, g, d in ((ph, 4, 1.0, 0.45), (ph, 8, 0.55, 0.55), (ph, 12, 0.22, 0.70), (fi, 1, 0.80, 0.50), (fi, 2, 0.42, 0.65), (fi, 3, 0.14, 0.75)):
        x += g * B.swell(rng, n, 1, 9, d) * np.sin(k * w + rng.uniform(0, TAU))
    soft = D.ring_noise(rng, n, [(40, -18), (90, -3), (160, 0), (290, -3), (480, -11), (900, -26), (2200, -54), (20000, -110)])
    x = x / D.rms(x) * (1 + 0.10 * np.sin(fi)) + 0.45 * soft * B.swell(rng, n, 1, 16, 0.45)
    x = B.comb(x, SR * (0.0050 + 0.0020 * np.sin(TAU * np.arange(n) / n)), 0.32)
    x = np.fft.irfft(np.fft.rfft(x)[:n // 4 + 1], n // 2) / 2
    return SR // 2, D.quiet_seam(x * D.db(-22.0) / D.rms(x))


if __name__ == '__main__':
    os.makedirs(B.OUT, exist_ok=True)
    for name, f in dict(a2_engine=engine, a2_prop=prop, a2_far=far).items():
        sr, x = f()
        B.write(name, sr, x)
        B.told(name, sr, x)
