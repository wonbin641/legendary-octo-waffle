#!/usr/bin/env python3
"""스테이지 2 좀비의 소리를 만듭니다 (1.84.0, 이 판의 주인의 말 "좀비 신음소리, 총 맞는효과음도 만들어").
- moan(.wav, __1~3): 좀비의 신음. 브라우저판의 moan(render_sounds.js가 만들던 것)을 바꿉니다. 네 가지 모두 길이와 높이,
  입 모양이 다릅니다. 게임이 고르는 방식(게임의 난수로 넷 가운데 하나)은 그대로라 싸움의 난수가 바뀌지 않습니다.
- zombie_hit(.wav, __1~3): 총알이 좀비 몸에 박히는 소리 (탁 하는 충격, 퍽 하는 몸의 울림, 철퍽, 피 튀는 방울).
- zombie_hurt(.wav, __1~3): 맞고 내는 짧은 신음 ("으억").
- zombie_pop(.wav, __1~3): 머리를 맞고 죽을 때 머리가 터지는 소리 ((다음 버전), 이 판의 주인의 말 "좀비를 헤드샷해서 죽이면 머리가
  터지는 연출을 추가해"): 두개골이 쪼개지는 딱 소리, 속이 빈 것이 터지는 퍽, 넓게 퍼지는 젖은 소리, 뒤이어 떨어지는 조각과 방울.
목소리는 성대의 떨림(한 번 한 번 조금씩 다른 길이와 세기, 끝에는 긁는 소리)을 입 모양(모음의 공명)에 통과시켜 만들고,
그르렁거림(목소리를 1/2 높이와 30 Hz 안팎으로 흔듦)과 목에서 끓는 소리를 얹습니다. 난수는 소리마다 정해진 시드라
돌릴 때마다 같은 소리가 나옵니다. 44.1 kHz 모노 16비트, render_sounds.js와 같이 절반 크기(SCALE)로 적습니다.
  python3 tools/make_zombie_sounds.py            # 모두
  python3 tools/make_zombie_sounds.py moan       # 이름(앞부분)을 주면 그것만
numpy와 scipy가 필요합니다."""
import os, sys, wave
import numpy as np
from scipy import signal

SR = 44100
SCALE = 0.5   # stored at half level, as tools/render_sounds.js stores the rest; the game turns it back up (godot/scripts/snd.gd)
OUT = os.environ.get('ZS_OUT') or os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot', 'sounds')   # (ZS_OUT: somewhere else, to listen first)

# the vowels' resonances (Hz): a grown man's, the throat a little longer (scaled by each voice's tract)
VOWELS = {
    'u': [(300, 70), (870, 90), (2240, 140), (3200, 220)],
    'o': [(450, 80), (800, 90), (2830, 150), (3300, 220)],
    'a': [(730, 90), (1090, 110), (2440, 160), (3400, 240)],
    'e': [(520, 80), (1190, 100), (2390, 150), (3350, 230)],   # (the "uh" of a slack mouth)
    'r': [(490, 90), (1350, 120), (1690, 140), (3300, 240)],   # (a throaty r: a growl's end)
}

def vowel_track(path, n, tract):
    """formant frequencies and bandwidths for each sample: path is [(moment 0..1, vowel)], glided between"""
    t = np.linspace(0.0, 1.0, n)
    keys = [p[0] for p in path]
    F = np.zeros((4, n)); B = np.zeros((4, n))
    for k in range(4):
        F[k] = np.interp(t, keys, [VOWELS[v][k][0] * tract for _, v in path])
        B[k] = np.interp(t, keys, [VOWELS[v][k][1] for _, v in path])
    return F, B

def resonate(x, F, B, block=128):
    """a cascade of the four resonances, their frequencies following F (time-varying: worked out block by block)"""
    y = x.copy()
    for k in range(F.shape[0]):
        out = np.zeros_like(y); zi = np.zeros(2)
        for s in range(0, len(y), block):
            f = F[k, s]; bw = B[k, s]
            r = np.exp(-np.pi * bw / SR); b1 = 2 * r * np.cos(2 * np.pi * f / SR); b2 = -r * r; g = 1 - b1 - b2
            seg, zi = signal.lfilter([g], [1.0, -b1, -b2], y[s:s + block], zi=zi)
            out[s:s + block] = seg
        y = out
    return y

def glottis(rng, dur, f0, jitter=0.025, shimmer=0.12, fry=None, double=None, breath=0.12):
    """the vocal folds: one pulse a period (each a little longer or shorter, louder or softer), the flow's slope as it shuts
    the sound; f0(u) its pitch at u (0..1); fry(u) 0..1 how much it creaks (long uneven periods, every other one weak);
    double(u) 0..1 how much every other period is weaker (half the pitch under it: the growl); with the breath through it"""
    n = int(dur * SR); src = np.zeros(n + SR // 10); flow = np.zeros_like(src)
    t = 0
    k = 0
    while t < n:
        u = t / n
        f = f0(u) * (1.0 + rng.normal(0.0, jitter))
        fr = fry(u) if fry else 0.0
        if fr > 0.0 and rng.random() < fr: f *= rng.uniform(0.35, 0.6)   # (a creak: a long, slack period)
        per = max(int(SR / max(f, 25.0)), 8)
        a = max(0.05, 1.0 + rng.normal(0.0, shimmer))
        dd = double(u) if double else 0.0
        if k % 2 == 1: a *= 1.0 - 0.55 * dd
        if fr > 0.0 and k % 2 == 1: a *= 1.0 - 0.6 * fr
        # a Rosenberg pulse: opens over 60% of the period, shuts over 25%, closed the rest
        p = np.arange(per) / per; op = 0.6; cl = 0.25
        g = np.where(p < op, 0.5 * (1 - np.cos(np.pi * p / op)), np.where(p < op + cl, np.cos(0.5 * np.pi * (p - op) / cl), 0.0))
        flow[t:t + per] += a * g
        t += per; k += 1
    src = np.diff(flow[:n + 1]) * 40.0   # (the flow's slope: the buzz)
    noise = rng.normal(0.0, 1.0, n) * (0.2 + flow[:n]) * breath   # (breath, strongest as the folds open)
    return src + signal.lfilter(*signal.butter(2, [500 / (SR / 2), 6000 / (SR / 2)], 'band'), noise)

def bubbles(rng, n, count, t0, t1, gain, lo=250, hi=900):
    """the throat's gurgle: little bubbles bursting, each a short tone rising as it shrinks"""
    out = np.zeros(n)
    for _ in range(count):
        s = int(rng.uniform(t0, t1) * n); L = int(rng.uniform(0.012, 0.03) * SR)
        if s + L >= n: continue
        f = rng.uniform(lo, hi); tt = np.arange(L) / SR
        fr = f * (1.0 + 0.8 * tt / tt[-1]); ph = 2 * np.pi * np.cumsum(fr) / SR
        out[s:s + L] += np.sin(ph) * np.exp(-tt / rng.uniform(0.005, 0.012)) * rng.uniform(0.4, 1.0) * gain
    return out

def envelope(n, attack, release, shape=None):
    t = np.arange(n) / SR; d = n / SR
    e = np.minimum(1.0, t / max(attack, 1e-4)) * np.minimum(1.0, (d - t) / max(release, 1e-4))
    e = np.clip(e, 0.0, 1.0)
    return e * (shape(t / d) if shape else 1.0)

def voice(seed, dur, f0, path, tract=0.9, growl=0.4, growl_hz=30.0, fry=None, double=None, gurgle=8, attack=0.12, release=0.35,
          breath=0.14, swell=None, low=3600):
    """a zombie's voice: the folds, the mouth's shape, the growl, the gurgle"""
    rng = np.random.default_rng(seed); n = int(dur * SR)
    src = glottis(rng, dur, f0, fry=fry, double=double, breath=breath)
    t = np.arange(n) / SR
    am = 1.0 - growl * (0.5 + 0.5 * np.sin(2 * np.pi * growl_hz * t + 1.3 * np.sin(2 * np.pi * 3.1 * t) + rng.uniform(0, 6.28)))
    src *= am   # (the growl: the throat rattling at about 30 Hz)
    F, B = vowel_track(path, n, tract)
    y = resonate(src, F, B)
    y += resonate(bubbles(rng, n, gurgle, 0.35, 0.95, 0.5), F * 0.9, B * 1.6) * 0.6   # (the gurgle, through the same throat)
    y = signal.lfilter(*signal.butter(2, 70 / (SR / 2), 'high'), y)
    y = signal.lfilter(*signal.butter(3, low / (SR / 2), 'low'), y)
    return y * envelope(n, attack, release, swell)

def hit(seed, scale=1.0):
    """a bullet into a zombie: the crack where it meets it, the body's dull thump, the wet squelch, the drops flung off"""
    rng = np.random.default_rng(seed); dur = 0.34; n = int(dur * SR); t = np.arange(n) / SR
    crack = rng.normal(0, 1, n) * np.exp(-t / 0.0022) * (t < 0.012)
    crack = signal.lfilter(*signal.butter(2, 1800 / (SR / 2), 'high'), crack) * 0.9
    f = 150.0 * scale * np.exp(-t / 0.05) + 52.0 * scale   # (the thump: a low knock falling)
    thump = np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum(f) / SR)) * np.exp(-t / 0.045) * np.minimum(1.0, t / 0.0015) * 0.95
    wet = rng.normal(0, 1, n)
    sq = np.zeros(n); zi = np.zeros(2); blk = 64
    for s in range(0, n, blk):   # (the squelch: a band of noise sweeping down from 1.2 kHz)
        fc = (380 + 820 * np.exp(-t[s] / 0.05)) * scale; bw = 260.0
        r = np.exp(-np.pi * bw / SR); b1 = 2 * r * np.cos(2 * np.pi * fc / SR); b2 = -r * r
        seg, zi = signal.lfilter([1 - b1 - b2], [1.0, -b1, -b2], wet[s:s + blk], zi=zi); sq[s:s + blk] = seg
    jig = signal.lfilter(*signal.butter(1, 90 / (SR / 2), 'low'), np.abs(rng.normal(0, 1, n)))
    sq *= np.exp(-np.maximum(t - 0.004, 0.0) / 0.075) * np.minimum(1.0, t / 0.004) * (0.6 + 2.2 * jig) * 2.2
    drops = np.zeros(n)
    for _ in range(int(rng.integers(4, 8))):   # (the drops: little wet ticks after it)
        s = int(rng.uniform(0.03, 0.24) * SR); L = int(0.012 * SR)
        if s + L >= n: continue
        tt = np.arange(L) / SR; fr = rng.uniform(900, 2600) * (1 + 0.6 * tt / tt[-1])
        drops[s:s + L] += np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.exp(-tt / rng.uniform(0.002, 0.0045)) * rng.uniform(0.1, 0.28)
    y = crack + thump + sq + drops
    return signal.lfilter(*signal.butter(2, 40 / (SR / 2), 'high'), y)

def pop(seed, scale=1.0):
    """a head bursting: the skull's cracks (a few within a hundredth of a second, each a knock on a hollow bone), the burst's
    hollow thump, a wide wet splash, then the bits and the drops coming down around it"""
    rng = np.random.default_rng(seed); dur = 0.95; n = int(dur * SR); t = np.arange(n) / SR
    y = np.zeros(n)
    for at in np.concatenate([[0.0], np.sort(rng.uniform(0.002, 0.016, 3))]):   # (the cracks)
        s = int(at * SR); L = int(0.03 * SR); tt = np.arange(L) / SR
        c = signal.lfilter(*signal.butter(2, 2100 / (SR / 2), 'high'), rng.normal(0, 1, L)) * np.exp(-tt / 0.0016) * 1.1
        for f, tau, g in ((980, 0.006, 0.55), (1640, 0.0045, 0.4), (2630, 0.003, 0.25)):   # (the bone's own ring, short and dry)
            c += np.sin(2 * np.pi * f * scale * rng.uniform(0.92, 1.08) * tt + rng.uniform(0, 6.28)) * np.exp(-tt / tau) * g
        y[s:s + L] += c * rng.uniform(0.55, 1.0)
    f = 210.0 * scale * np.exp(-t / 0.028) + 58.0 * scale   # (the burst: a hollow knock dropping fast, some air in it)
    y += np.tanh(2.6 * np.sin(2 * np.pi * np.cumsum(f) / SR)) * np.exp(-t / 0.062) * np.minimum(1.0, t / 0.001) * 1.15
    air = signal.lfilter(*signal.butter(2, [240 / (SR / 2), 900 / (SR / 2)], 'band'), rng.normal(0, 1, n))
    y += air * np.exp(-t / 0.03) * np.minimum(1.0, t / 0.002) * 1.3
    def wet(at, f0, f1, tau, bw, g):   # (a band of noise sweeping down, its loudness jittering: something wet)
        x = rng.normal(0, 1, n); out = np.zeros(n); zi = np.zeros(2); blk = 64; u = np.maximum(t - at, 0.0)
        for s in range(0, n, blk):
            fc = (f1 + (f0 - f1) * np.exp(-u[s] / tau)) * scale; r = np.exp(-np.pi * bw / SR); b1 = 2 * r * np.cos(2 * np.pi * fc / SR); b2 = -r * r
            seg, zi = signal.lfilter([1 - b1 - b2], [1.0, -b1, -b2], x[s:s + blk], zi=zi); out[s:s + blk] = seg
        jig = signal.lfilter(*signal.butter(1, 70 / (SR / 2), 'low'), np.abs(rng.normal(0, 1, n)))
        return out * np.exp(-u / (tau * 1.7)) * np.minimum(1.0, u / 0.005) * (0.4 + 2.6 * jig) * g
    y += wet(0.004, 1500, 420, 0.07, 300.0, 3.4) + wet(0.012, 3200, 900, 0.085, 900.0, 0.95) + wet(0.05, 700, 260, 0.09, 220.0, 1.7)
    y += signal.lfilter(*signal.butter(2, [2600 / (SR / 2), 9000 / (SR / 2)], 'band'), rng.normal(0, 1, n)) * np.exp(-np.maximum(t - 0.006, 0) / 0.05) * np.minimum(1.0, t / 0.006) * 0.35   # (the spray)
    for _ in range(int(rng.integers(5, 8))):   # (the bits landing: soft wet slaps)
        s = int(rng.uniform(0.2, 0.72) * SR); L = int(0.075 * SR)
        if s + L >= n: continue
        tt = np.arange(L) / SR; g = rng.uniform(0.12, 0.34) * (1.0 - 0.6 * s / n)
        sl = np.sin(2 * np.pi * np.cumsum(rng.uniform(110, 190) * np.exp(-tt / 0.03) + 60) / SR) * np.exp(-tt / 0.018)
        sl += signal.lfilter(*signal.butter(2, [500 / (SR / 2), 2400 / (SR / 2)], 'band'), rng.normal(0, 1, L)) * np.exp(-tt / 0.014) * 1.1
        y[s:s + L] += sl * np.minimum(1.0, tt / 0.001) * g
    for _ in range(int(rng.integers(12, 19))):   # (the drops)
        s = int((0.06 + 0.8 * rng.random() ** 1.3) * SR); L = int(0.013 * SR)
        if s + L >= n: continue
        tt = np.arange(L) / SR; fr = rng.uniform(800, 2700) * (1 + 0.7 * tt / tt[-1])
        y[s:s + L] += np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.exp(-tt / rng.uniform(0.002, 0.0045)) * rng.uniform(0.06, 0.2)
    y = signal.lfilter(*signal.butter(2, 45 / (SR / 2), 'high'), y)
    return y * np.minimum(1.0, (dur - t) / 0.12)

# ---- the takes ----
def moans():
    out = []
    # 1: a long low "uuuaaagh", sinking, creaking at its end
    out.append(voice(8401, 1.55, lambda u: 96 + 14 * np.sin(np.pi * min(u * 1.6, 1.0)) - 26 * max(0.0, u - 0.55), [(0, 'u'), (0.3, 'o'), (0.55, 'a'), (1.0, 'e')],
                     tract=0.88, growl=0.38, fry=lambda u: max(0.0, u - 0.7) * 1.6, double=lambda u: 0.25 + 0.4 * u, gurgle=10,
                     swell=lambda x: 0.7 + 0.3 * np.sin(np.pi * np.minimum(x * 1.4, 1.0))))
    # 2: shorter, higher, a hungry "aaaahrr" rising then falling
    out.append(voice(8402, 1.2, lambda u: 104 + 22 * np.sin(np.pi * u) - 10 * u, [(0, 'o'), (0.25, 'a'), (0.8, 'a'), (1.0, 'r')],
                     tract=0.92, growl=0.45, growl_hz=34.0, fry=lambda u: max(0.0, u - 0.8) * 2.0, double=lambda u: 0.45, gurgle=7, attack=0.08))
    # 3: two breaths of it: "uh... uuuuhh" (a swell, a dip, a longer swell)
    out.append(voice(8403, 1.75, lambda u: 88 + 10 * np.sin(2 * np.pi * u) - 14 * u, [(0, 'e'), (0.3, 'u'), (0.45, 'o'), (0.7, 'u'), (1.0, 'e')],
                     tract=0.85, growl=0.32, growl_hz=26.0, fry=lambda u: 0.15 + max(0.0, u - 0.75), double=lambda u: 0.3, gurgle=12,
                     swell=lambda x: 1.0 - 0.75 * np.exp(-((x - 0.34) / 0.05) ** 2)))
    # 4: a wet, rattling growl, mostly creak
    out.append(voice(8404, 1.3, lambda u: 78 + 12 * np.sin(np.pi * u), [(0, 'u'), (0.4, 'a'), (1.0, 'o')],
                     tract=0.84, growl=0.55, growl_hz=22.0, fry=lambda u: 0.35 + 0.3 * u, double=lambda u: 0.5, gurgle=16, breath=0.2))
    return out

def hurts():
    out = []
    for i, (f, path, dur, tr) in enumerate([(132, [(0, 'a'), (1, 'e')], 0.42, 0.9), (118, [(0, 'u'), (0.3, 'a'), (1, 'r')], 0.5, 0.87),
                                             (145, [(0, 'e'), (0.4, 'a'), (1, 'e')], 0.38, 0.92), (108, [(0, 'o'), (0.5, 'a'), (1, 'u')], 0.55, 0.85)]):
        out.append(voice(8411 + i, dur, lambda u, f=f: f * (1.12 - 0.3 * u), path, tract=tr, growl=0.42, growl_hz=31.0 + 4 * i,
                         fry=lambda u: max(0.0, u - 0.6) * 1.8, double=lambda u: 0.35, gurgle=3, attack=0.018, release=0.2, breath=0.18,
                         swell=lambda x: np.exp(-2.2 * x)))
    return out

def hits():
    return [hit(8421, 1.0), hit(8422, 0.88), hit(8423, 1.12), hit(8424, 0.95)]

def pops():
    return [pop(8431, 1.0), pop(8432, 0.88), pop(8433, 1.13), pop(8434, 0.95)]

# loudness (RMS as stored, half level): the old moan's 0.022; a bullet's smack a little over the old hit's 0.017
TARGET = {'moan': (0.024, 0.32), 'zombie_hurt': (0.022, 0.3), 'zombie_hit': (0.04, 0.42), 'zombie_pop': (0.05, 0.46)}

def write(name, y):
    rms_t, peak_t = TARGET[name.split('__')[0]]
    y = y / np.sqrt(np.mean(y ** 2)) * rms_t
    pk = np.max(np.abs(y))
    if pk > peak_t: y = np.tanh(y / peak_t) * peak_t   # (a soft limit on the loudest moments)
    fade = int(0.004 * SR); y[:fade] *= np.linspace(0, 1, fade); y[-fade:] *= np.linspace(1, 0, fade)
    data = (np.clip(y, -1, 1) * 32767).round().astype('<i2').tobytes()
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data)
    return float(np.sqrt(np.mean((np.frombuffer(data, '<i2') / 32767.0) ** 2))), float(np.max(np.abs(np.frombuffer(data, '<i2'))) / 32767.0), len(y) / SR

if __name__ == '__main__':
    only = sys.argv[1:]
    for base, takes in (('moan', moans), ('zombie_hit', hits), ('zombie_hurt', hurts), ('zombie_pop', pops)):
        if only and not any(base.startswith(o) for o in only): continue
        for k, y in enumerate(takes()):
            name = base if k == 0 else '%s__%d' % (base, k)
            rms, pk, d = write(name, y)
            print('%-15s %.2f s  rms %.3f  peak %.3f (as stored, half level)' % (name, d, rms, pk))
