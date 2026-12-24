#!/usr/bin/env python3
"""스테이지 2-1 방벽의 소리를 만듭니다 (1.102.0, 이 판의 주인의 말 "저런 5M정도의 방벽에 좀비들이 몰려오고 점점 위로 쌓아올라가는데").
- horde_roar(.wav, __1): 새 떼가 달려오기 시작할 때 멀리서 들리는 함성. 스물이 넘는 목소리가 조금씩 어긋나 겹칩니다.
- horde_bed(.wav): 벽 앞에 모인 떼가 내는 소리(신음, 밀치는 옷자락, 발소리)가 이어지는 바탕. 이음매 없이 도는 8초이고, 게임이
  벽 앞에 모인 수와 가까운 정도로 크기를 정합니다.
- horde_slam(.wav, __1~3): 달려온 몸이 콘크리트 벽과 앞의 몸에 부딪치는 소리.
- wire(.wav, __1~3): 벽 위 철조망이 잡아채여 떨리는 소리.
- wall_siren(.wav): 벽 안에 좀비가 많이 들어왔을 때 울리는 경보(손으로 돌리는 사이렌 두 번).
목소리는 make_zombie_sounds.py의 것(성대의 떨림을 입 모양의 공명에 통과)을 그대로 씁니다. 난수는 소리마다 정해진 시드라
돌릴 때마다 같은 소리가 나옵니다. 44.1 kHz 모노 16비트, 절반 크기로 적습니다.
  python3 tools/make_rampart_sounds.py           # 모두
  python3 tools/make_rampart_sounds.py wire      # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys
import numpy as np
from scipy import signal
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_zombie_sounds as Z
from make_zombie_sounds import SR, voice
from make_drone_sounds import quiet_seam

VOW = ['u', 'o', 'a', 'e', 'r']

def lp(x, hz, n=2): return signal.lfilter(*signal.butter(n, hz / (SR / 2), 'low'), x)
def hp(x, hz, n=2): return signal.lfilter(*signal.butter(n, hz / (SR / 2), 'high'), x)
def bp(x, a, b, n=2): return signal.lfilter(*signal.butter(n, [a / (SR / 2), b / (SR / 2)], 'band'), x)

def one(rng, lo=78, hi=150, dur=(0.9, 1.9), low=3200):
    """somebody of the horde: a groan, a growl or a yell of its own"""
    f = rng.uniform(lo, hi); d = rng.uniform(*dur); up = rng.uniform(0.0, 0.35); a, b, c = rng.choice(VOW, 3)
    if rng.random() < 0.5: b = 'a'   # (mouths wide open, most of them)
    y = voice(int(rng.integers(1 << 30)), d, lambda u: f * (1.0 + up * np.sin(np.pi * min(u * 1.3, 1.0)) - 0.22 * u), [(0, a), (0.35, b), (1.0, c)],
              tract=rng.uniform(0.82, 0.96), growl=rng.uniform(0.3, 0.6), growl_hz=rng.uniform(20, 38), fry=lambda u: max(0.0, u - 0.6) * 1.4,
              double=lambda u: 0.4, gurgle=int(rng.integers(2, 8)), attack=rng.uniform(0.05, 0.2), release=rng.uniform(0.25, 0.6), breath=rng.uniform(0.12, 0.24), low=low)
    return y / (np.sqrt(np.mean(y ** 2)) + 1e-9)

def field(x, rng, wet=0.5, tail=0.9):
    """over open ground: the wall behind you gives some of it back, smeared, duller as it dies"""
    n = int(tail * SR); t = np.arange(n) / SR
    ir = lp(rng.normal(0, 1, n), 1700) * np.exp(-t / (tail * 0.28)); ir[:int(0.03 * SR)] = 0.0
    ir /= np.sqrt(np.sum(ir ** 2))
    out = np.concatenate([x, np.zeros(n)]); r = signal.fftconvolve(x, ir)
    out[:len(r)] += wet * r
    return out

def roar(seed):
    """the horde sets off: a few first, then all of them at once, dying away as they save their breath to run"""
    rng = np.random.default_rng(seed); n = int(2.7 * SR); y = np.zeros(n)
    for i in range(26):
        s = int((0.55 * rng.beta(2.0, 2.4) + (0.0 if i > 4 else -0.1)) * SR); v = one(rng, 84, 176, (1.0, 2.0)) * rng.uniform(0.35, 1.0); s = max(s, 0)
        m = min(len(v), n - s); y[s:s + m] += v[:m]
    y += bp(rng.normal(0, 1, n), 180, 900) * np.sin(np.pi * np.linspace(0, 1, n)) ** 1.5 * 1.7   # (all their breath)
    y = lp(y, 2300)   # (far off: the air takes the top)
    y = field(y, rng, 0.75, 1.1); t = np.linspace(0, 1, len(y))
    return hp(y, 90) * np.minimum(1.0, t / 0.03) * np.minimum(1.0, (1 - t) / 0.25)

def bed(seed):
    """those at the wall, going round without a seam: what starts near the end goes on over the beginning"""
    rng = np.random.default_rng(seed); n = int(8.0 * SR); y = np.zeros(n)
    def put(x, at, g):
        i = (int(at * SR) + np.arange(len(x))) % n; np.add.at(y, i, x * g)
    for i in range(46): put(one(rng, 72, 150, (0.8, 2.2), 2600), rng.uniform(0, 8), rng.uniform(0.25, 0.8) * (1.0 if i % 9 else 1.5))
    for i in range(70):   # (cloth and bodies against each other, against the wall)
        L = int(rng.uniform(0.08, 0.3) * SR); t = np.linspace(0, 1, L); put(bp(rng.normal(0, 1, L), 250, 2600) * np.sin(np.pi * t) ** 2, rng.uniform(0, 8), rng.uniform(0.3, 1.0))
    for i in range(60):   # (feet on dry ground, knees on backs)
        L = int(0.16 * SR); t = np.arange(L) / SR; f = rng.uniform(62, 105) * np.exp(-t / 0.05) + 40
        put(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.035) * np.minimum(1, t / 0.002) * 2.0 + lp(rng.normal(0, 1, L), 900) * np.exp(-t / 0.02), rng.uniform(0, 8), rng.uniform(0.4, 1.1))
    # the filters run round the seam too: over it three times, the middle kept
    q = hp(lp(np.tile(y, 3), 3000), 60)
    return quiet_seam(q[n:2 * n])   # (begun where it is quietest: what the engine or the browser gets wrong for a sample or two there is not heard)

def slam(seed, k=1.0):
    """a body at a run into the wall and those before it: the thud of it on concrete, the slap of hands, the breath knocked out"""
    rng = np.random.default_rng(seed); n = int(0.55 * SR); t = np.arange(n) / SR
    f = 120 * k * np.exp(-t / 0.03) + 47 * k
    y = np.tanh(2.4 * np.sin(2 * np.pi * np.cumsum(f) / SR)) * np.exp(-t / 0.07) * np.minimum(1, t / 0.002) * 1.2
    y += lp(rng.normal(0, 1, n), 420) * np.exp(-t / 0.05) * 2.2   # (dull: flesh)
    for _ in range(3):   # (its hands)
        s = int(rng.uniform(0.0, 0.07) * SR); L = int(0.05 * SR); u = np.arange(L) / SR
        y[s:s + L] += bp(rng.normal(0, 1, L), 700, 3600) * np.exp(-u / 0.007) * rng.uniform(0.5, 1.0)
    v = one(rng, 95, 140, (0.32, 0.42)); v = v[:n - int(0.05 * SR)] * np.exp(-np.arange(min(len(v), n - int(0.05 * SR))) / SR / 0.11); y[int(0.05 * SR):int(0.05 * SR) + len(v)] += v * 0.3
    return hp(y, 40) * np.minimum(1.0, (0.55 - t) / 0.08)

def wire(seed, k=1.0):
    """razor wire snatched at: the coil's many thin notes at once, not in tune, its blades ticking on each other, a scrape along it"""
    rng = np.random.default_rng(seed); n = int(0.75 * SR); t = np.arange(n) / SR; y = np.zeros(n)
    for _ in range(int(rng.integers(3, 6))):   # (a few pulls at it)
        s = int(rng.uniform(0.0, 0.3) ** 1.2 * SR); g = rng.uniform(0.5, 1.0); u = np.maximum(t - s / SR, 0.0); on = (t >= s / SR)
        for _ in range(9):
            f = k * rng.uniform(1300, 6800); wob = 1.0 + 0.004 * np.sin(2 * np.pi * rng.uniform(9, 23) * u + rng.uniform(0, 6))
            y += on * np.sin(2 * np.pi * np.cumsum(f * wob) / SR + rng.uniform(0, 6)) * np.exp(-u / rng.uniform(0.03, 0.17)) * g * rng.uniform(0.15, 0.5) * np.minimum(1, u / 0.0008)
        y += on * np.sin(2 * np.pi * k * rng.uniform(210, 340) * u) * np.exp(-u / 0.09) * g * 0.5   # (the wall's brackets taking it)
    for _ in range(int(rng.integers(16, 30))):   # (blade on blade)
        s = int(rng.beta(1.3, 2.6) * 0.62 * SR); L = int(0.02 * SR); u = np.arange(L) / SR
        y[s:s + L] += np.sin(2 * np.pi * k * rng.uniform(3800, 9500) * u) * np.exp(-u / rng.uniform(0.0015, 0.006)) * rng.uniform(0.2, 0.8)
    y += bp(rng.normal(0, 1, n), 2600, 7200) * np.sin(np.pi * np.clip(t / 0.4, 0, 1)) ** 2 * (0.5 + 0.5 * np.sin(2 * np.pi * 37 * t)) * 0.35
    return hp(y, 150) * np.minimum(1.0, (0.75 - t) / 0.12)

def siren(seed):
    """a siren turned by hand, twice: a chopped tone climbing as it is cranked up and sinking as it is let go, off the yard's walls"""
    rng = np.random.default_rng(seed); dur = 2.5; n = int(dur * SR); t = np.arange(n) / SR
    def sp(u): return np.where(u < 0, 0.0, np.where(u < 0.55, 1 - np.exp(-u / 0.2), (1 - np.exp(-0.55 / 0.2)) * np.exp(-(u - 0.55) / 0.75)))
    k = np.maximum(sp(t), sp(t - 1.05)); f = 210 + 400 * k + 4 * np.sin(2 * np.pi * 5.5 * t)
    ph = np.cumsum(f) / SR; y = np.zeros(n)
    for h, g in ((1, 1.0), (2, 0.62), (3, 0.5), (4, 0.22), (5, 0.2), (6, 0.1), (7, 0.08)): y += np.sin(2 * np.pi * h * ph + h) * g
    y = np.tanh(y * 0.9) * (0.15 + 0.85 * k) + bp(rng.normal(0, 1, n), 700, 2600) * k * 0.12   # (the rotor's wind)
    y = field(lp(y, 2900), rng, 0.45, 0.9); u = np.linspace(0, 1, len(y))
    return hp(y, 120) * np.minimum(1.0, u / 0.01) * np.minimum(1.0, (1 - u) / 0.2)

SOUNDS = {
    'horde_roar': lambda: [roar(2101), roar(2102)], 'horde_bed': lambda: [bed(2111)], 'horde_slam': lambda: [slam(2121, 1.0), slam(2122, 0.86), slam(2123, 1.12), slam(2124, 0.94)],
    'wire': lambda: [wire(2131, 1.0), wire(2132, 0.9), wire(2133, 1.12), wire(2134, 0.97)], 'wall_siren': lambda: [siren(2141)]}
# loudness as stored (half level) and the peak it is held under
Z.TARGET.update({'horde_roar': (0.06, 0.44), 'horde_bed': (0.035, 0.32), 'horde_slam': (0.05, 0.44), 'wire': (0.022, 0.3), 'wall_siren': (0.045, 0.34)})

if __name__ == '__main__':
    only = sys.argv[1:]
    for base, make in SOUNDS.items():
        if only and not any(base.startswith(o) for o in only): continue
        for k, y in enumerate(make()):
            name = base if k == 0 else '%s__%d' % (base, k)
            if base == 'horde_bed':   # (no fade at its ends: it goes round)
                rms_t, pk = Z.TARGET[base]; y = y / np.sqrt(np.mean(y ** 2)) * rms_t; y = np.tanh(y / pk) * pk
                import wave
                with wave.open(os.path.join(Z.OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).round().astype('<i2').tobytes())
                print('%-14s %.2f s  rms %.3f  peak %.3f  seam %.4f (as stored, half level)' % (name, len(y) / SR, np.sqrt(np.mean(y ** 2)), np.max(np.abs(y)), abs(y[0] - y[-1])))
                continue
            rms, pk, d = Z.write(name, y); print('%-14s %.2f s  rms %.3f  peak %.3f (as stored, half level)' % (name, d, rms, pk))
