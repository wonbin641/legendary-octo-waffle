#!/usr/bin/env python3
"""스테이지 4 드론 A의 소리를 만듭니다 (1.100.0, 이 판의 주인의 말 "윙윙거리는 소리와 폭파되는 모션과 사운드, 이펙트도 만들어").
- drone_hum(.wav, __1): 떠 있는 드론의 윙윙거리는 소리. 끊기지 않고 도는 4초짜리 고리입니다. 주인이 준 영상의 소리를 재서
  맞췄습니다: 프로펠러 여덟 개의 날개 소리가 185~230 Hz에 조금씩 다르게 모여 서로 맥놀이를 하고(윙윙), 그 배음과 바람 소리,
  모터의 가는 소리(2.8~3.2 kHz)가 얹힙니다. 작은 스피커에서도 들리게 0.6~3 kHz만 영상보다 3 dB쯤 키웠습니다.
- drone_wail(.wav): 팔 하나를 잃고 돌며 떨어지는 드론. 남은 모터가 헛돌고 부러진 팔이 덜그럭거립니다(2초 고리, 높이는 게임이 바꿈).
- drone_hit(.wav, __1~2): 총알에 탄소 섬유와 모터가 깨지는 소리, 떨어져 나간 날개가 돌며 나는 소리.
- drone_zap(.wav, __1): 터지기 직전 배터리의 방전과 김 새는 소리.
- drone_boom(.wav, __1~3): 폭발. 첫 파열음, 낮은 울림, 구르는 불, 뒤따라 터지는 배터리 칸, 흩어지는 조각, 복도의 울림.
  크기는 예전에 쓰던 boom_small과 같게 맞췄습니다(가장 큰 0.05초, 귀에 들리는 크기로).
- drone_bits(.wav, __1~3): 조각이 쇠바닥에 떨어져 튀는 소리.
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 44.1 kHz 모노 16비트, render_sounds.js와 같이 절반
크기(SCALE)로 적습니다. 고리는 모든 소리의 높이와 흔들림을 고리 길이의 정수배로 맞추고 바람 소리도 한 바퀴로 이어지게
만들어 이음매가 없습니다. 게임에 들어갈 때의 압축(QOA)은 고리를 되감는 자리의 표본 한둘을 틀리게 이으므로, 고리마다 가장
조용한 자리에서 시작하도록 돌려 놓습니다(quiet_seam). 큰 값에서 시작하면 한 바퀴마다 작게 틱 하고 튑니다.
  python3 tools/make_drone_sounds.py              # 모두
  python3 tools/make_drone_sounds.py drone_boom   # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys, wave
import numpy as np
from scipy import signal

SR = 44100
SCALE = 0.5   # stored at half level, as tools/render_sounds.js stores the rest; the game turns it back up (godot/scripts/snd.gd)
OUT = os.environ.get('DS_OUT') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')   # (DS_OUT: somewhere else, to listen first)
TAU = 2 * np.pi

# ---------------------------------------------------------------------------------------------------------------- tools
def db(x): return 10 ** (x / 20)
def rms(x): return float(np.sqrt(np.mean(x * x)) + 1e-12)

def aweight(x):
    """as loud as an ear takes each pitch to be (the A curve)"""
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); f2 = f * f
    A = (12194 ** 2 * f2 * f2) / ((f2 + 20.6 ** 2) * np.sqrt((f2 + 107.7 ** 2) * (f2 + 737.9 ** 2)) * (f2 + 12194 ** 2) + 1e-9) * 1.2589
    return np.fft.irfft(X * A, len(x))

def loudest(x, w=0.05):
    """the loudest w seconds of it, as an ear takes it (dB)"""
    a = aweight(x); k = int(w * SR)
    return 20 * np.log10(np.sqrt(np.convolve(a * a, np.ones(k) / k, 'same').max()) + 1e-12)

def band(x, lo, hi, order=2):
    if lo <= 0: sos = signal.butter(order, hi, 'lowpass', fs=SR, output='sos')
    elif hi >= SR / 2: sos = signal.butter(order, lo, 'highpass', fs=SR, output='sos')
    else: sos = signal.butter(order, [lo, hi], 'bandpass', fs=SR, output='sos')
    return signal.sosfilt(sos, x)

def ring_noise(rng, n, curve):
    """noise that goes round without a seam (n samples), as strong at each pitch as curve [(Hz, dB)] says"""
    f = np.fft.rfftfreq(n, 1 / SR); hz = np.log2([c[0] for c in curve]); g = [c[1] for c in curve]
    a = db(np.interp(np.log2(np.maximum(f, 1.0)), hz, g)); X = a * np.exp(1j * rng.uniform(0, TAU, len(f))); X[0] = 0
    x = np.fft.irfft(X, n); return x / rms(x)

def ring_wander(rng, n, top, depth=1.0):
    """a slow wander that goes round without a seam: sines of 1..top turns a loop, about 1 at its widest"""
    t = np.arange(n) / n; w = np.zeros(n)
    for k in range(1, top + 1): w += np.sin(TAU * k * t + rng.uniform(0, TAU)) / np.sqrt(k) * rng.uniform(0.5, 1.0)
    return depth * w / np.abs(w).max()

def ring_turns(hz, n):
    """the phase of something at hz(t) (an array about its mean), its mean moved to the nearest whole number of turns a loop"""
    T = n / SR; mean = hz.mean(); whole = round(mean * T) / T
    return TAU * np.cumsum(hz - mean + whole) / SR

def modes(n, fs, taus, amps, rng=None):
    """a thing struck: its own tones, each dying at its own rate"""
    t = np.arange(n) / SR; x = np.zeros(n)
    for f, d, a in zip(fs, taus, amps): x += a * np.exp(-t / d) * np.sin(TAU * f * t + (rng.uniform(0, 0.6) if rng is not None else 0.0))
    return x

def add(x, y, at, g=1.0):
    i = int(at * SR); m = min(len(y), len(x) - i)
    if m > 0: x[i:i + m] += y[:m] * g

def hall(rng, x, wet, rt=0.75, low=3200.0):
    """the ship's corridor about it: the first bounces off its walls, floor and ceiling, then its wash"""
    n = int(rt * 1.15 * SR); t = np.arange(n) / SR; h = np.zeros(n)
    for at, g in [(0.0086, 0.50), (0.0149, 0.40), (0.0212, 0.30), (0.0275, 0.34), (0.0352, 0.24), (0.0441, 0.22), (0.0560, 0.17)]: h[int((at + rng.uniform(-0.0006, 0.0006)) * SR)] += g * rng.choice([-1.0, 1.0])
    w = rng.standard_normal(n) * np.exp(-6.9 * t / rt) * np.clip((t - 0.012) / 0.04, 0, 1)
    bright = band(w, 900, low); dull = band(w, 120, 900); h += 0.045 * (bright * np.exp(-t / (rt * 0.22)) * 1.6 + dull * 1.5)
    return x + wet * signal.fftconvolve(x, h)[:len(x)]

def finish(x, fade=0.02, fade_in=0.0):
    k = int(fade * SR); x = x.copy(); x[-k:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, k))
    if fade_in > 0: j = int(fade_in * SR); x[:j] *= np.linspace(0, 1, j)
    return x

def quiet_seam(x):
    """the same loop begun where it is quietest: the engine gets a sample or two wrong as it goes round (its packing starts afresh
    there), and what is all but nothing cannot be heard wrong"""
    p = np.abs(x); near = np.max([np.roll(p, k) for k in range(-6, 7)], axis=0); after = np.sqrt(np.mean([np.roll(x, -k) ** 2 for k in range(20)], axis=0))   # (six samples either side, and the first twenty: the packing's first step)
    return np.roll(x, -int(np.argmin(near + 0.5 * after)))

def level(x, want, top=0.80):
    """as loud at its loudest as want (dB, stored), its peaks rounded off under top"""
    for _ in range(6):
        x = x * db(want - loudest(x)); p = np.abs(x); over = p > top * 0.6
        if p.max() > top: x[over] = np.sign(x[over]) * (top * 0.6 + top * 0.4 * np.tanh((p[over] - top * 0.6) / (top * 0.4)))
    return x

# -------------------------------------------------------------------------------------------------------------- the hum
BLADES = [185.75, 192.5, 200.5, 205.75, 212.25, 218.0, 224.25, 230.0]   # (Hz: the eight propellers' blades, as the film's: its peaks)
HARM = [1.0, 0.48, 0.43, 0.36, 0.27, 0.205, 0.16, 0.125, 0.097, 0.075, 0.058, 0.045]

def hum(seed):
    rng = np.random.default_rng(seed); T = 4.0; n = int(T * SR); t = np.arange(n) / SR; x = np.zeros(n); beat = np.zeros(n)
    for i, f in enumerate(BLADES):
        f = f + rng.uniform(-1.6, 1.6); hz = f + ring_wander(rng, n, 9, 1.5); ph = ring_turns(hz, n); a = rng.uniform(0.75, 1.15) * (1 + ring_wander(rng, n, 14, 0.16))
        for k, g in enumerate(HARM, 1): x += a * g * rng.uniform(0.75, 1.25) * np.sin(k * ph + rng.uniform(0, TAU))
        # its shaft turns at half that: a propeller is never quite true
        sh = ring_turns(hz / 2, n)
        for k, g in [(1, 0.10), (3, 0.085), (5, 0.05), (7, 0.045), (9, 0.03)]: x += a * g * rng.uniform(0.5, 1.3) * np.sin(k * sh + rng.uniform(0, TAU))
        for k, g in [(7, 0.030), (12, 0.026), (14, 0.024), (28, 0.040), (42, 0.012)]: x += g * rng.uniform(0.5, 1.4) * (1 + ring_wander(rng, n, 20, 0.5)) * np.sin(k * sh + rng.uniform(0, TAU))   # the motor's own
        beat += a * np.sin(ph + rng.uniform(0, TAU))
    x /= rms(x)
    air = ring_noise(rng, n, [(40, -30), (120, -14), (300, -7), (700, -1), (1500, 1.5), (3000, 0.5), (5000, -5), (8000, -7), (12000, -11), (20000, -23)])
    chop = np.clip(1.0 + 0.55 * beat / np.abs(beat).max() * 2.0, 0.15, None); chop /= rms(chop)   # (the air comes in gusts, a blade at a time)
    x = x + 0.36 * air * chop
    return quiet_seam(x * db(-26.0) / rms(x))

def wail():
    rng = np.random.default_rng(4107); T = 2.0; n = int(T * SR); x = np.zeros(n); t = np.arange(n) / SR
    round_ = 4   # (it goes round so many times a loop: nearer and further, its pitch and its loudness with it)
    for i, f in enumerate([262.0, 271.5, 287.0, 296.0, 318.0, 335.5]):
        sway = np.sin(TAU * round_ * t / T + i * 1.05); hz = f * (1 + 0.030 * sway + ring_wander(rng, n, 11, 0.012)); ph = ring_turns(hz, n); a = rng.uniform(0.7, 1.1) * (1 + 0.38 * np.sin(TAU * round_ * t / T + i * 1.05 + 1.2))
        for k in range(1, 13): x += a * k ** -0.72 * rng.uniform(0.7, 1.2) * np.sin(k * ph + rng.uniform(0, TAU))
        sh = ring_turns(hz / 2, n)
        for k, g in [(1, 0.2), (3, 0.16), (5, 0.12), (28, 0.10), (14, 0.07)]: x += a * g * np.sin(k * sh + rng.uniform(0, TAU))
    x /= rms(x)
    # the broken arm knocks as what is left on it goes round
    y = np.zeros(2 * n); per = SR / 41.0; at = 0.0; knock = modes(int(0.03 * SR), [430, 910, 1480, 2350, 3900], [0.009, 0.007, 0.005, 0.004, 0.0025], [1.0, 0.8, 0.7, 0.5, 0.35]); m = round(T * SR / per)
    for j in range(m): i = int(round(j * n / m + rng.uniform(-0.12, 0.12) * per)) % n; y[i:i + len(knock)] += knock * rng.uniform(0.35, 1.0)
    y = y[:n] + y[n:]; y /= rms(y)
    air = ring_noise(rng, n, [(60, -20), (300, -6), (1200, 0), (3500, -1), (8000, -5), (20000, -20)]) * np.clip(1 + 0.6 * np.sin(TAU * round_ * t / T), 0.2, None)
    x = np.tanh(0.8 * (x + 0.42 * y + 0.40 * air))
    return quiet_seam(x * db(-24.0) / rms(x))

# ---------------------------------------------------------------------------------------------------------- it is struck
def hit(seed):
    rng = np.random.default_rng(seed); n = int(0.42 * SR); t = np.arange(n) / SR; x = np.zeros(n)
    x += band(rng.standard_normal(n), 1200, 14000) * np.exp(-t / 0.0022) * 1.5; x += np.sin(TAU * (170 * t + 90 * 0.012 * (1 - np.exp(-t / 0.012)))) * np.exp(-t / 0.030) * 0.9   # the bullet
    for _ in range(rng.integers(9, 14)):   # the weave cracks, a strand after another
        f = rng.uniform(1300, 5200); m = int(0.012 * SR); add(x, modes(m, [f, f * 1.47, f * 2.13], [0.0022, 0.0015, 0.001], [1, 0.7, 0.5], rng), rng.exponential(0.014), rng.uniform(0.25, 0.8))
    f = rng.uniform(620, 860); x += modes(n, [f, f * 1.83, f * 2.71, f * 4.05, f * 5.6], [0.055, 0.040, 0.032, 0.020, 0.012], [0.34, 0.26, 0.22, 0.16, 0.10], rng)   # the motor's bell rings
    turn = 95 * np.exp(-t / 0.35) + 22; ph = np.cumsum(turn) / SR; gate = np.exp(-((ph % 1.0) - 0.5) ** 2 / 0.018)   # a blade that has come off goes whirring by
    x += band(rng.standard_normal(n), 500, 3800) * gate * np.clip(t / 0.03, 0, 1) * np.exp(-t / 0.13) * 0.42
    return level(finish(hall(rng, x, 0.30, 0.5), 0.06), -23.5)

def zap(seed):
    rng = np.random.default_rng(seed); T = 0.46; n = int(T * SR); t = np.arange(n) / SR; x = np.zeros(n); at = 0.0
    while at < 0.38:   # arc after arc, closer together as it goes
        m = int(rng.uniform(0.004, 0.011) * SR); u = np.arange(m) / SR; s = band(rng.standard_normal(m + 64), 1800, 15000)[64:] * np.exp(-u / rng.uniform(0.0008, 0.0022)); s[0] += 2.0
        add(x, s, at, rng.uniform(0.3, 1.0) * (1.0 if rng.random() < 0.75 else 0.2)); at += rng.uniform(0.0045, 0.0125) if rng.random() < 0.88 else rng.uniform(0.02, 0.045)
    x += np.tanh(3 * np.sin(TAU * 118 * t)) * 0.10 * np.exp(-((t - 0.12) / 0.12) ** 2)   # its buzz
    x += band(rng.standard_normal(n), 3500, 9500) * np.clip(t / 0.34, 0, 1) ** 2 * 0.30 * np.clip((T - t) / 0.08, 0, 1)   # the cells letting go
    x += np.sin(TAU * np.cumsum(900 + 2600 * (t / T) ** 1.5) / SR) * 0.07 * np.clip(t / 0.2, 0, 1)
    return level(finish(hall(rng, x, 0.22, 0.4), 0.07), -25.5)

# ---------------------------------------------------------------------------------------------------------- it goes up
def chink(rng, size=1.0):
    """a small hard piece on the steel floor (or on another): size 1 a screw, 3 a motor"""
    m = int(0.16 * SR); f = rng.uniform(2100, 4300) / size ** 0.7; r = np.cumprod(np.r_[1.0, rng.uniform(1.25, 1.62, 5)]); fs = f * r; k = fs < 15000
    return modes(m, fs[k], (0.030 * size ** 0.5 * r ** -0.8)[k], (rng.uniform(0.4, 1.0, 6) * r ** -0.6)[k], rng) + np.r_[band(rng.standard_normal(90), 2500, 16000), np.zeros(m - 90)] * 0.7

def boom(seed):
    rng = np.random.default_rng(seed); T = 2.0; n = int(T * SR); t = np.arange(n) / SR; dry = np.zeros(n)
    # the crack of it: a jump of the air, there and back in a few thousandths of a second, and all pitches at once
    k = int(0.0045 * SR); dry[:k] += np.linspace(1, -0.75, k) * 2.6; dry += band(rng.standard_normal(n), 900, 16000) * np.exp(-t / 0.0065) * 1.9
    # the low blow (its overtones with it: so that a small loudspeaker has it too)
    f0 = rng.uniform(43, 50); ph = TAU * np.cumsum(f0 + rng.uniform(95, 130) * np.exp(-t / 0.034)) / SR; dry += np.tanh(2.1 * np.sin(ph) * np.exp(-t / 0.15)) * 1.25 * np.exp(-t / 0.30)
    # the fire: a roar that starts bright and sinks, never steady
    def churn(hz, d): w = band(rng.standard_normal(n), 0, hz, 1); return np.clip(1 + d * w / rms(w), 0.1, None)
    for lo, hi, tau, g in [(55, 190, 0.21, 1.15), (190, 560, 0.165, 0.95), (560, 1700, 0.115, 0.84), (1700, 4800, 0.070, 0.70), (4800, 13000, 0.038, 0.52)]:
        b = band(rng.standard_normal(n), lo, hi); b /= rms(b); dry += b * np.exp(-t / tau) * g * 0.55 * churn(28, 0.45)
    roll = band(rng.standard_normal(n), 140, 1100); roll /= rms(roll); dry += roll * (np.clip(t / 0.09, 0, 1) ** 1.5) * np.exp(-np.clip(t - 0.09, 0, None) / 0.19) * 0.36 * churn(17, 0.55)   # it rolls over into smoke
    # the battery's other cells go after the first
    at = rng.uniform(0.05, 0.10)
    for j in range(rng.integers(2, 5)):
        m = int(0.12 * SR); u = np.arange(m) / SR; p = band(rng.standard_normal(m), 500, 12000) * np.exp(-u / 0.006) * 1.3 + np.sin(TAU * np.cumsum(90 + 160 * np.exp(-u / 0.012)) / SR) * np.exp(-u / 0.035) * 0.8
        add(dry, p, at, rng.uniform(0.30, 0.62) * 0.8 ** j); at += rng.uniform(0.045, 0.16)
    for _ in range(rng.integers(26, 40)): add(dry, band(rng.standard_normal(260), 1800, 12000) * np.exp(-np.arange(260) / 40.0), rng.uniform(0.10, 0.12) + rng.exponential(0.22), rng.uniform(0.10, 0.36))   # it crackles
    wet = hall(rng, dry, 0.42, 0.90, 3000.0)
    for _ in range(rng.integers(9, 14)):   # its pieces come down
        w = 0.22 + rng.gamma(2.0, 0.22)
        if w < T - 0.2: add(wet, chink(rng, rng.choice([1.0, 1.4, 2.2])), w, rng.uniform(0.05, 0.15) * np.exp(-(w - 0.2) * 0.5))
    return level(finish(wet, 0.35), -18.3)

def bits(seed):
    rng = np.random.default_rng(seed); n = int(0.62 * SR); t = np.arange(n) / SR; x = np.zeros(n); at = 0.0; g = 1.0; gap = rng.uniform(0.085, 0.15); size = rng.uniform(2.0, 3.4)
    for j in range(rng.integers(3, 6)):   # it lands, and bounces, each time less
        m = int(0.20 * SR); f = rng.uniform(210, 330); k = modes(m, [f, f * 1.72, f * 2.65, f * 3.9], [0.030, 0.022, 0.016, 0.010], [0.9, 0.6, 0.45, 0.3], rng) * 0.75 + modes(m, [118, 187], [0.035, 0.024], [0.8, 0.5]) * 0.8   # its own body, and the deck's plate under it
        add(x, k, at, g); add(x, chink(rng, size), at, g * 0.62)
        if rng.random() < 0.6: add(x, chink(rng, 1.2), at + rng.uniform(0.01, 0.05), g * 0.28)
        at += gap; gap *= rng.uniform(0.52, 0.72); g *= rng.uniform(0.45, 0.62)
        if at > 0.45: break
    s = band(rng.standard_normal(n), 1500, 6500) * np.clip((t - 0.05) / 0.05, 0, 1) * np.exp(-np.clip(t - 0.1, 0, None) / 0.07) * 0.10; x += s   # it slides
    return level(finish(hall(rng, x, 0.34, 0.6), 0.09), -27.0)

MADE = {
    'drone_hum': lambda: [hum(4001), hum(4002)], 'drone_wail': lambda: [wail()],
    'drone_hit': lambda: [hit(4201), hit(4202), hit(4203)], 'drone_zap': lambda: [zap(4301), zap(4302)],
    'drone_boom': lambda: [boom(4401), boom(4402), boom(4403), boom(4404)], 'drone_bits': lambda: [bits(4501), bits(4502), bits(4503), bits(4504)],
}

def write(name, x, loop=False):
    if not loop and not name.startswith(('drone_hum', 'drone_wail')): x = x.copy(); x[:20] *= np.sin(np.linspace(0, np.pi / 2, 20)) ** 2   # (0.45 ms for its first swing: from nothing, not from a step)
    if np.abs(x).max() > 0.98: raise SystemExit('%s: too loud (%.2f)' % (name, np.abs(x).max()))
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())

def main():
    want = sys.argv[1:]
    for name, f in MADE.items():
        if want and not any(name.startswith(w) for w in want): continue
        for i, x in enumerate(f()):
            nm = name if i == 0 else '%s__%d' % (name, i); write(nm, x)
            print('%-14s %.2f s  가장 큰 값 %.2f  평균 %.1f dB  귀에 가장 크게 들리는 0.05초 %.1f dB' % (nm, len(x) / SR, np.abs(x).max(), 20 * np.log10(rms(x)), loudest(x)))

if __name__ == '__main__': main()
