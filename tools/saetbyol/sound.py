"""샛별-4가 나는 소리를 만듭니다 (1.102.0, 이 판의 주인의 말 "비행하는 소리도 만들어. 초장거리 정찰용이야."):
python sound.py [이름 앞부분 ...]   (SAETBYOL_SOUNDS: 들어 볼 다른 폴더에)
제트기 소리는 어느 쪽에서 듣느냐에 따라 다릅니다. 앞에서는 팬이 도는 가늘고 높은 소리가, 뒤에서는 배기가 찢어지는 굵은 소리가 들리고,
멀면 높은 소리는 공기에 먹혀 낮은 울림만 남습니다. 그래서 끊기지 않고 도는 고리 셋을 만들고, 게임이 기체의 자리와 방향으로 섞습니다
(godot/scripts/jetvoice.gd: 다가올 때 높고 지나가면 낮아지는 것도, 소리가 늦게 닿는 것도 거기서).
- s4_whine: 흡입구 쪽. 팬 날개 24장이 내는 소리(1초에 108바퀴라 2.6 kHz)와 그 둘레의 뿌연 소리, 바퀴마다의 으르렁거림, 압축기의 아주 가는 소리.
- s4_roar: 노즐 쪽. 130 Hz쯤이 가장 센 배기 소리가 굵은 데와 거친 데가 따로 일렁이고, 땅에 되튄 소리와 겹쳐 훑는 듯이 흐릅니다.
- s4_far: 멀리서. 낮은 울림만 바람에 실려 커졌다 작아지고, 엔진의 '우-' 하는 소리가 가끔 비칩니다.
주인이 준 영상의 소리는 거의 다 배경음악(다단조의 가락)이라 본으로 쓰지 않았습니다. 진짜 소리를 녹음한 것이 아니라 셈으로 만든 것입니다.
고리의 길이를 서로 다르게(5.0, 6.5, 8.0초) 두어 섞인 소리가 똑같이 되풀이되지 않습니다. 이음매 없이 도는 법, 가장 조용한 자리에서 시작하기,
절반 크기로 적기는 스테이지 4 드론의 소리 도구(tools/make_drone_sounds.py)와 같고, 그 도구의 함수를 그대로 씁니다. 난수는 시드가 정해져
있어 돌릴 때마다 같은 소리가 나옵니다. numpy와 scipy가 필요합니다."""
import importlib.util
import os
import sys
import wave
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('drone_sounds', os.path.join(HERE, '..', 'make_drone_sounds.py'))
D = importlib.util.module_from_spec(_s)
_s.loader.exec_module(D)
SR, TAU = D.SR, D.TAU
OUT = os.environ.get('SAETBYOL_SOUNDS') or os.path.join(HERE, '..', '..', 'godot', 'sounds')
SHAFT, BLADES = 108.0, 24                   # 팬이 1초에 도는 수, 날개 수(모형의 팬과 같음)


def swell(rng, n, slow, fast, depth):
    """일렁임: 한 고리에 slow~fast번 오르내리는 물결들을 섞은 크기(평균 1, 이음매 없음)"""
    f = np.arange(n // 2 + 1)
    a = np.where((f >= slow) & (f <= fast), 1.0 / np.sqrt(np.maximum(f, 1)), 0.0)
    w = np.fft.irfft(a * np.exp(1j * rng.uniform(0, TAU, len(f))), n)
    return np.exp(depth * w / D.rms(w))


def smear(rng, n, hz, wide):
    """hz 둘레 wide Hz에 퍼진 뿌연 소리(흐트러진 바람을 날개가 자르는 소리)"""
    f = np.fft.rfftfreq(n, 1 / SR)
    x = np.fft.irfft(np.exp(-0.5 * ((f - hz) / wide) ** 2) * np.exp(1j * rng.uniform(0, TAU, len(f))), n)
    return x / D.rms(x)


def comb(x, late, back):
    """땅에 되튄 소리가 late(표본 수, 자리마다)만큼 늦게 와서 back만큼 겹침"""
    n = len(x)
    p = np.arange(n) - late
    i = np.floor(p).astype(int)
    u = p - i
    return x + back * (x[i % n] * (1 - u) + x[(i + 1) % n] * u)


def whine():
    rng = np.random.default_rng(6401)
    n = int(5.0 * SR)
    hz = SHAFT * (1 + D.ring_wander(rng, n, 7, 0.0022))
    ph = D.ring_turns(hz, n)
    x = np.zeros(n)
    # 바퀴마다의 소리: 날개가 하나하나 조금씩 달라 한 바퀴에 k번씩 도는 소리가 모두 조금씩 남
    for k in range(3, 44):
        if k % BLADES == 0:
            continue
        g = 0.115 * np.exp(-0.5 * ((k - 9) / 5.0) ** 2) + 0.030 * np.exp(-0.5 * ((k - 27) / 8.0) ** 2)
        x += g * rng.uniform(0.35, 1.5) * swell(rng, n, 2, 24, 0.22) * np.sin(k * ph + rng.uniform(0, TAU))
    # 날개 24장이 지나는 소리와 그 곱절: 맑은 음은 조금만, 나머지는 둘레에 퍼진 소리
    for m, g, wide in ((1, 0.30, 26.0), (2, 0.075, 60.0)):
        x += g * swell(rng, n, 3, 60, 0.35) * np.sin(m * BLADES * ph + rng.uniform(0, TAU))
        x += 0.95 * g * smear(rng, n, m * BLADES * SHAFT, wide) + 0.55 * g * smear(rng, n, m * BLADES * SHAFT, wide * 5)
    # 압축기: 다른 축이라 따로 흔들림
    q = D.ring_turns(251.0 * (1 + D.ring_wander(rng, n, 5, 0.0015)), n)
    x += 0.030 * swell(rng, n, 2, 30, 0.3) * np.sin(29 * q) + 0.018 * swell(rng, n, 2, 30, 0.3) * np.sin(2 * q + 1.0)
    air = D.ring_noise(rng, n, [(60, -40), (250, -20), (600, -10), (1200, -4), (2200, 0), (3600, -1), (6000, -6), (10000, -14), (20000, -30)])
    x = x / D.rms(x) + 0.62 * air * swell(rng, n, 3, 40, 0.12)
    return SR, D.quiet_seam(x * D.db(-25.0) / D.rms(x))


def roar():
    rng = np.random.default_rng(6402)
    n = int(6.5 * SR)
    t = np.arange(n) / n
    low = D.ring_noise(rng, n, [(20, -30), (40, -14), (70, -4), (120, 0), (190, -1), (300, -7), (500, -18), (900, -34), (2000, -70), (20000, -110)])
    mid = D.ring_noise(rng, n, [(100, -24), (220, -7), (380, 0), (650, -1), (1100, -6), (2000, -13), (3500, -21), (6000, -30), (12000, -44), (20000, -60)])
    high = D.ring_noise(rng, n, [(400, -34), (1200, -10), (2600, 0), (5000, -3), (9000, -10), (20000, -28)])
    x = 1.0 * low * swell(rng, n, 2, 46, 0.26) + 0.62 * mid * swell(rng, n, 3, 90, 0.22) + 0.085 * high * swell(rng, n, 4, 160, 0.30)
    ph = D.ring_turns(SHAFT * (1 + D.ring_wander(rng, n, 7, 0.0022)), n)
    x += 0.13 * swell(rng, n, 2, 12, 0.3) * np.sin(ph) + 0.09 * swell(rng, n, 2, 12, 0.3) * np.sin(2 * ph + 0.7) + 0.05 * swell(rng, n, 2, 16, 0.3) * np.sin(3 * ph + 2.1)
    late = SR * (0.0036 + 0.0017 * np.sin(TAU * t) + 0.0006 * np.sin(TAU * 3 * t + 1.1))
    x = comb(x, late, 0.42)
    x = np.tanh(0.42 * x / D.rms(x))
    return SR, D.quiet_seam(x * D.db(-21.0) / D.rms(x))


def far():
    rng = np.random.default_rng(6403)
    n = int(8.0 * SR)
    deep = D.ring_noise(rng, n, [(20, -34), (40, -16), (75, -3), (120, 0), (190, -2), (300, -9), (500, -22), (900, -44), (2000, -80), (20000, -120)])
    soft = D.ring_noise(rng, n, [(90, -26), (200, -6), (320, 0), (520, -4), (800, -12), (1300, -25), (2200, -44), (5000, -80), (20000, -120)])
    x = deep * swell(rng, n, 1, 11, 0.42) + 0.66 * soft * swell(rng, n, 1, 18, 0.50)
    ph = D.ring_turns(SHAFT * (1 + D.ring_wander(rng, n, 6, 0.0030)), n)
    for k, g in ((2, 0.10), (4, 0.075), (6, 0.095), (7, 0.055), (9, 0.030)):
        x += g * swell(rng, n, 1, 9, 0.75) * np.sin(k * ph + rng.uniform(0, TAU))
    x = comb(x, SR * (0.0052 + 0.0022 * np.sin(TAU * np.arange(n) / n)), 0.35)
    x = np.fft.irfft(np.fft.rfft(x)[:n // 4 + 1], n // 2) / 2     # (높은 소리가 없으니 절반의 표본으로)
    return SR // 2, D.quiet_seam(x * D.db(-22.0) / D.rms(x))


MADE = dict(s4_whine=whine, s4_roar=roar, s4_far=far)


def write(name, sr, x):
    if np.abs(x).max() > 0.98:
        raise SystemExit('%s: 너무 큼 (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes((x * 32767).round().astype('<i2').tobytes())


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want):
            continue
        sr, x = f()
        write(name, sr, x)
        k = np.fft.rfftfreq(len(x), 1 / sr)
        p = np.abs(np.fft.rfft(x)) ** 2
        part = ' '.join('%d~%d %.1f' % (a, b, 10 * np.log10(p[(k >= a) & (k < b)].sum() / p.sum() + 1e-9)) for a, b in ((20, 60), (60, 125), (125, 250), (250, 500), (500, 1000), (1000, 2000), (2000, 4000), (4000, 9000)))
        print('%-9s %.2f초 %d Hz  가장 큰 값 %.2f  평균 %.1f dB  대역(dB): %s' % (name, len(x) / sr, sr, np.abs(x).max(), 20 * np.log10(D.rms(x)), part))
