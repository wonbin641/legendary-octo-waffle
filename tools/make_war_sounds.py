#!/usr/bin/env python3
"""스테이지 8 전쟁의 소리를 만듭니다 (1.117.0, 이 판의 주인의 말 "전쟁 시뮬레이션을 돌려서 시네마틱을 찍는 용도").
- w_gun(.wav, __1~3): 멀리서 쏘는 전차포와 자주포. 짧은 충격, 낮은 울림, 산에 되돌아온 메아리.
- w_rocket(.wav, __1, __2): 방사포와 미사일이 날아오르는 소리.
- w_boom(.wav, __1~3): 포탄과 폭탄이 떨어져 터지는 소리와 흩어지는 흙.
- w_fall(.wav, __1, __2): 건물이 무너지는 소리(깨지는 콘크리트, 쏟아지는 잔해, 가라앉는 먼지).
- w_jet(.wav, __1): 제트기가 머리 위로 지나가는 소리(다가올 때 높고 멀어질 때 낮음).
- w_nuke(.wav): 핵폭발. 첫 충격, 겹쳐 오는 두 번째 충격, 열 초쯤 이어지는 우르릉거림.
- w_splash(.wav, __1, __2): 바다에 떨어진 포탄. 둔한 충격, 솟는 물기둥, 쏟아지는 물.
- w_siren(.wav): 공습 경보 사이렌 한 번(올라가고, 버티고, 내려감).
난수는 소리마다 정해진 시드라 돌릴 때마다 같은 소리가 나옵니다. 44.1 kHz 모노 16비트, 절반 크기로 적습니다.
  python3 tools/make_war_sounds.py            # 모두
  python3 tools/make_war_sounds.py w_nuke     # 이름을 주면 그것만
파이썬만 있으면 됩니다(다른 라이브러리는 쓰지 않음)."""
import array, math, os, random, sys, wave
SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')

def noise(R, n): return [R.uniform(-1, 1) for _ in range(n)]
def lp(x, hz):
    """a low-pass of two poles; hz: a number, or a function of the seconds gone"""
    a = b = 0.0; out = []; k = 0.0; move = callable(hz)
    if not move: k = 1 - math.exp(-math.tau * hz / SR)
    for i, v in enumerate(x):
        if move and i % 32 == 0: k = 1 - math.exp(-math.tau * hz(i / SR) / SR)
        a += k * (v - a); b += k * (a - b); out.append(b)
    return out
def hp(x, hz): return [v - w for v, w in zip(x, lp(x, hz))]
def env(x, f): return [v * f(i / SR) for i, v in enumerate(x)]
def level(x, to=1.0):
    p = max(1e-9, max(abs(v) for v in x)); return [v / p * to for v in x]
def mix(n, *parts):
    out = [0.0] * n
    for x, at, g in parts:
        o = int(at * SR)
        for i in range(min(len(x), n - o)): out[o + i] += x[i] * g
    return out
def thump(f0, f1, fall, dur):
    """a blow that sinks from f0 to f1"""
    ph = 0.0; out = []
    for i in range(int(dur * SR)):
        t = i / SR; ph += math.tau * (f1 + (f0 - f1) * math.exp(-t * 14)) / SR
        out.append(math.sin(ph) * math.exp(-t / fall) * min(1, t * 700))
    return out
def drive(x, k): return [math.tanh(v * k) for v in x]
def ends(x, a=0.002, b=0.05):
    n = len(x); p, q = int(a * SR), int(b * SR)
    for i in range(p): x[i] *= i / p
    for i in range(q): x[n - 1 - i] *= i / q
    return x

def gun(R):
    n = int(1.9 * SR); lo = R.uniform(46, 58)
    crack = env(lp(noise(R, n), R.uniform(1500, 2100)), lambda t: math.exp(-t / 0.035))
    body = env(lp(noise(R, n), 260), lambda t: math.exp(-t / 0.22))
    x = mix(n, (level(thump(150, lo, 0.20, 1.2)), 0, 0.9), (level(crack), 0, 0.55), (level(body), 0.004, 0.8))
    far = lp(x, 420); return mix(n, (drive(x, 1.4), 0, 1), (far, R.uniform(0.27, 0.36), 0.32), (far, R.uniform(0.6, 0.75), 0.17))
def rocket(R):
    n = int(2.3 * SR); top = R.uniform(2300, 3000)
    x = lp(noise(R, n), lambda t: 350 + top * math.exp(-((t - 0.16) / 0.30) ** 2) + 500 * math.exp(-t / 0.9))
    x = env(x, lambda t: min(1, t / 0.05) * (math.exp(-t / 0.55) + 0.15 * math.exp(-t / 1.4)))
    flutter = lp(noise(R, n), 38); m = max(abs(v) for v in flutter)
    x = [v * (1 + 0.7 * f / m) for v, f in zip(x, flutter)]
    return mix(n, (level(hp(x, 70)), 0, 0.9), (level(thump(110, 50, 0.12, 0.7)), 0, 0.5))
def boom(R):
    n = int(2.6 * SR); lo = R.uniform(34, 44)
    crack = env(lp(noise(R, n), 3200), lambda t: math.exp(-t / 0.05))
    body = env(lp(noise(R, n), lambda t: 130 + 900 * math.exp(-t / 0.13)), lambda t: math.exp(-t / 0.42))
    dirt = [0.0] * n
    for _ in range(90):   # (what it threw up, coming down)
        o = int(R.uniform(0.25, 1.7) ** 1.0 * SR); g = R.uniform(0.1, 1) * math.exp(-o / SR / 0.8); d = R.uniform(0.002, 0.009)
        for i in range(int(d * 6 * SR)):
            if o + i < n: dirt[o + i] += R.uniform(-1, 1) * g * math.exp(-i / SR / d)
    dirt = lp(dirt, 2600)
    return drive(mix(n, (level(thump(120, lo, 0.32, 1.8)), 0, 1), (level(crack), 0, 0.5), (level(body), 0, 1), (level(dirt), 0, 0.16)), 1.5)
def fall(R):
    n = int(4.2 * SR); x = [0.0] * n
    for _ in range(170):   # (slabs and bricks, thickest in the first second and a half)
        t = abs(R.gauss(0.75, 0.75)); o = int(min(t, 3.7) * SR); d = R.uniform(0.008, 0.06); g = R.uniform(0.15, 1) ** 2; tone = R.uniform(90, 420); ph = R.uniform(0, 6)
        for i in range(int(d * 5 * SR)):
            if o + i >= n: break
            x[o + i] += g * math.exp(-i / SR / d) * (0.65 * R.uniform(-1, 1) + 0.6 * math.sin(ph + math.tau * tone * i / SR))
    x = lp(x, 2400); shape = lambda t: min(1, t / 0.35) * math.exp(-max(0, t - 0.8) / 0.75)
    rumble = env(lp(noise(R, n), 95), shape); dust = env(hp(lp(noise(R, n), 1500), 500), lambda t: min(1, t / 0.9) * math.exp(-max(0, t - 1.2) / 0.9))
    return drive(mix(n, (level(x), 0, 0.75), (level(rumble), 0, 0.95), (level(dust), 0, 0.14)), 1.4)
def jet(R):
    n = int(4.4 * SR); at = 1.75; w = R.uniform(0.42, 0.52)
    near = lambda t: 1 / (1 + ((t - at) / (w if t < at else w * 1.7)) ** 2)
    roar = env(lp(noise(R, n), lambda t: 220 + 2600 * near(t) * (1.0 if t < at else 0.6)), near)
    low = env(lp(noise(R, n), 150), lambda t: near(t - 0.18))
    ph = 0.0; whine = []
    for i in range(n):
        t = i / SR; f = 1500 - 520 / (1 + math.exp(-(t - at) * 9)); ph += math.tau * f / SR; whine.append((math.sin(ph) + 0.5 * math.sin(ph * 1.5)) * near(t) ** 1.6)
    return ends(mix(n, (level(roar), 0, 0.9), (level(low), 0, 0.6), (level(whine), 0, 0.05)), 0.3, 0.5)
def nuke(R):
    n = int(13 * SR)
    crack = env(lp(noise(R, n), 2400), lambda t: math.exp(-t / 0.11))
    first = env(lp(noise(R, n), lambda t: 70 + 700 * math.exp(-t / 0.35)), lambda t: math.exp(-t / 1.1))
    swell = lp(noise(R, n), 1.6); m = max(abs(v) for v in swell)
    roll = env(lp(noise(R, n), lambda t: 60 + 150 * math.exp(-t / 3.5)), lambda t: min(1, t / 0.7) * math.exp(-t / 4.2))
    roll = [v * (1 + 0.8 * s / m) for v, s in zip(roll, swell)]
    wind = env(hp(lp(noise(R, n), 620), 160), lambda t: min(1, t / 1.8) * math.exp(-max(0, t - 1.8) / 2.0))
    return ends(drive(mix(n, (level(thump(95, 24, 1.0, 5)), 0, 1), (level(crack), 0, 0.6), (level(first), 0, 1), (level(thump(70, 22, 0.9, 5)), 0.62, 0.7), (level(first), 0.62, 0.45), (level(roll), 0, 0.95), (level(wind), 0, 0.22)), 1.5), 0.002, 1.5)
def splash(R):
    n = int(2.2 * SR)
    up = env(lp(noise(R, n), lambda t: 700 + 2600 * math.exp(-t / 0.25)), lambda t: min(1, t / 0.03) * math.exp(-t / 0.28))
    rain = [0.0] * n
    for _ in range(260):   # (the water coming down again)
        o = int(min(1.9, abs(R.gauss(0.75, 0.35))) * SR); g = R.uniform(0.1, 1) ** 2; d = R.uniform(0.002, 0.012)
        for i in range(int(d * 5 * SR)):
            if o + i < n: rain[o + i] += R.uniform(-1, 1) * g * math.exp(-i / SR / d)
    rain = hp(lp(rain, 3600), 350)
    return ends(drive(mix(n, (level(thump(85, 38, 0.16, 1.0)), 0, 0.9), (level(up), 0.01, 0.8), (level(rain), 0, 0.4)), 1.3), 0.002, 0.3)
def siren(R):
    dur = 6.4; n = int(dur * SR); ph = 0.0; x = []
    for i in range(n):
        t = i / SR; up = 1 - math.exp(-t / 0.75); down = math.exp(-max(0, t - 4.1) / 1.0); f = 130 + 330 * up * down; ph += math.tau * f / SR
        v = sum(math.sin(ph * k) / k ** 1.15 for k in (1, 2, 3, 4, 5, 7)) + 0.35 * math.sin(ph * 1.2)
        x.append(v * min(1, t / 0.5) * (0.25 + 0.75 * up * down) * (1 if t < 5 else max(0, (dur - t) / 1.4)))
    x = level(lp(x, 1300)); far = lp(x, 700)
    return ends(mix(n, (x, 0, 0.8), (far, 0.31, 0.3), (far, 0.72, 0.18)), 0.01, 0.4)

SET = {'w_gun': (gun, 4), 'w_rocket': (rocket, 3), 'w_boom': (boom, 4), 'w_fall': (fall, 3), 'w_jet': (jet, 2), 'w_nuke': (nuke, 1), 'w_siren': (siren, 1), 'w_splash': (splash, 3)}
def main():
    for name, (make, takes) in SET.items():
        if sys.argv[1:] and name not in sys.argv[1:]: continue
        for k in range(takes):
            f = name + (f'__{k}' if k else ''); x = ends(level(make(random.Random(f)), 0.48))
            with wave.open(os.path.join(OUT, f + '.wav'), 'wb') as w:
                w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(array.array('h', [round(v * 32767) for v in x]).tobytes())
            rms = math.sqrt(sum(v * v for v in x) / len(x)); print(f, f'{len(x)/SR:.1f} s, rms {rms:.3f}')
main()
