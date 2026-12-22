#!/usr/bin/env python3
"""스테이지 2(불타는 마을, 좀비)의 배경 음악 「문 두드리는 밤」(godot/music/z_*.ogg, zh_*.ogg)을 만듭니다. 필요한 것: python3, numpy, ffmpeg(libvorbis).

이 판의 주인이 준 설계서(C-2, "YARR07 :: STAGE 2 (ZOMBIE CABIN) — BGM PRODUCTION SPEC & CODE GUIDE")를 따릅니다:
D 프리지아(D Eb F G A Bb C)에 D와 Ab의 트라이톤, 4/4, 16마디 고리, 돌아다닐 때 88 BPM, 싸울 때 124 BPM.
  stem_01 sub_drone       서브 베이스 드론: 톱니파 → 저역 통과 110 Hz, 네 마디마다 D1 Eb1 D1 Ab0
  stem_02 cabin_ambience  오두막의 바람, 나무 바닥 삐걱임, 먼 까마귀 (좌우 폭 80 %)
  stem_03 heartbeat_pulse 뮤트 킥과 팜 뮤트 신스 베이스, x..x..x.x..x..x.
  stem_04 industrial_perc 녹슨 파이프, 일그러진 톰, 모루, x...x.x.x...x..x
  stem_05 dissonant_strings 첼로 트레몰로(D4 Eb4 A3 Ab3)와 15센트 어긋난 바이올린 덩어리
  stinger_metal_screech   쇠 긁는 비명 한 번
빠르기가 둘이라 고리도 둘입니다(88과 124는 한 박자표 위에 겹칠 수 없음). 저마다 16마디이고, 한 벌의 층은 길이가 한 샘플까지 같습니다:
  z_drone z_cabin z_pulse               88 BPM, 43.636 s   (조용한 오두막, 좀비가 다가옴)
  zh_drone zh_pulse zh_perc zh_strings  124 BPM, 30.968 s  (사냥, 오두막이 뚫림)
  z_screech                             스팅어
바람 층(z_cabin)에는 박자가 없어 한 파일이 두 벌에서 함께 쓰입니다(싸움이 시작돼도 바람이 끊기지 않게). 드론과 맥박은 가운데의
낮은 소리라 모노, 나머지는 스테레오입니다(웹판은 소리를 풀어서 들고 있어서 그만큼 메모리를 덜 씀).
드론의 네 마디마다의 뿌리(D Eb D Ab)를 베이스와 현도 따라갑니다. 베이스 리프는 설계서의 Python 프로토타입(BASS_PATTERN) 그대로이고
Eb와 Ab 위에서는 음계를 따라 옮깁니다.
마스터(설계서 6장의 ffmpeg 줄 그대로): 고역 통과 30 Hz, 2.4 kHz(Q 1.2) -3 dB. 층마다 크기를 같게 맞춘 뒤 설계서의 volume_db
(-6 -10 -4.5 -3 -5.5)를 주고, 모두 켠 합이 -16 LUFS, 트루 피크 -1.5 dBTP 아래가 되게 한 배율로 줄입니다(층마다 -16으로 맞추면
서로의 크기 차이가 사라지므로).
48 kHz 24비트로 만들고 OGG Vorbis Q7로 담습니다. 난수는 층마다 씨앗이 정해져 있어 몇 번을 돌려도 같은 소리입니다.
고리는 모두 끝이 처음으로 이어지게 만듭니다(꼬리와 울림이 처음으로 돌아옴). 만든 뒤에는 tools/check_village_music.py로 검사합니다.
  python3 tools/make_village_music.py                  (모두 만들기, 30초쯤)
  python3 tools/make_village_music.py --out DIR        (다른 곳에)
  python3 tools/make_village_music.py --preview a.mp3  (들어 보기: 네 상태를 차례로, 게임이 섞는 크기로)
"""
import multiprocessing as mp, os, subprocess, sys, wave
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)

SR = 48000
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '..', 'godot', 'music'))
TMP = os.path.normpath(os.path.join(HERE, '..', 'build', 'music'))
BARS = 16
BPM = {'z': 88.0, 'zh': 124.0}                      # exploring; the horde
N = {k: int(round(BARS * 240.0 / v * SR)) for k, v in BPM.items()}   # 2,094,545 and 1,486,452 samples
ROOTS = ['D'] * 4 + ['Eb'] * 4 + ['D'] * 4 + ['Ab'] * 4              # the drone's notes, four bars each
VOLUME_DB = {'drone': -6.0, 'cabin': -10.0, 'pulse': -4.5, 'perc': -3.0, 'strings': -5.5}   # the guide's, over stems of one loudness
PULSE = 'x..x..x.x..x..x.'                           # the guide's patterns, a bar of sixteenths
PERC = 'x...x.x.x...x..x'
LUFS = -16.0; PEAK_DB = -1.5                         # the guide's: all the stems together

# ---------------- pitch ----------------
_N = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
def midi(s):
    n = _N[s[0]]; i = 1
    while s[i] in '#b': n += 1 if s[i] == '#' else -1; i += 1
    return 12 * (int(s[i:]) + 1) + n
def hz(m): return 440.0 * 2.0 ** (((midi(m) if isinstance(m, str) else m) - 69) / 12.0)

# ---------------- little tools ----------------
def t_of(n): return np.arange(n) / SR
def unit(x): return x / (np.max(np.abs(x)) + 1e-12)
def at(k, bar, step=0.0): return int(round((bar * 16 + step) * 15.0 / BPM[k] * SR))
def pan(x, p):
    """mono x placed at p (-1 left .. 1 right), equal power"""
    a = (p + 1.0) * np.pi / 4.0
    return np.stack([x * np.cos(a), x * np.sin(a)], axis=1)

class Loop:
    """a stereo buffer the length of the loop: what runs past the end comes round to the start"""
    def __init__(self, n): self.n = n; self.y = np.zeros((n, 2))
    def put(self, z, pos, p=0.0):
        if z.ndim == 1: z = pan(z, p)
        pos %= self.n; z = z[:self.n]; k = min(len(z), self.n - pos)
        self.y[pos:pos + k] += z[:k]
        if k < len(z): self.y[:len(z) - k] += z[k:]

def add(y, z, pos=0):
    if pos + len(z) > len(y): y = np.concatenate([y, np.zeros(pos + len(z) - len(y))])
    y[pos:pos + len(z)] += z
    return y

# ---------------- filters: a loop goes through them round and round (its end's ringing over its start) ----------------
def fr(n): return np.fft.rfftfreq(n, 1.0 / SR) + 1e-3
def lp_m(f, fc, order=2): return 1.0 / np.sqrt(1.0 + (f / fc) ** (2 * order))
def hp_m(f, fc, order=2): return 1.0 / np.sqrt(1.0 + (fc / f) ** (2 * order))
def bump(f, f0, q, gain): return gain / np.sqrt(1.0 + (q * (f / f0 - f0 / f)) ** 2)     # (a resonance: 'gain' at f0)
def biquad(f, b, a):
    z = np.exp(-2j * np.pi * f / SR)
    return (b[0] + b[1] * z + b[2] * z * z) / (a[0] + a[1] * z + a[2] * z * z)
def highpass(f, f0, q=0.7071):       # ffmpeg's highpass=f=30 (two poles), causal
    w = 2 * np.pi * f0 / SR; al = np.sin(w) / (2 * q); c = np.cos(w)
    return biquad(f, [(1 + c) / 2, -(1 + c), (1 + c) / 2], [1 + al, -2 * c, 1 - al])
def peaking(f, f0, q, db):           # ffmpeg's equalizer=f=2400:t=q:w=1.2:g=-3, causal
    w = 2 * np.pi * f0 / SR; al = np.sin(w) / (2 * q); c = np.cos(w); A = 10 ** (db / 40.0)
    return biquad(f, [1 + al * A, -2 * c, 1 - al * A], [1 + al / A, -2 * c, 1 - al / A])

def nice(m):
    """the next length made of 2, 3 and 5 only (an FFT of it is many times faster than one of the loop's own length)"""
    best = 1 << int(np.ceil(np.log2(m)))
    for a in (1, 3, 5, 9, 15, 25, 27, 45, 75, 81, 125, 135, 225): best = min(best, a << max(0, int(np.ceil(np.log2(m / a)))))
    return best

def filt(y, H, circular=True):
    """each channel of y through the response H(freqs) (a magnitude, or a causal filter's complex one). A loop is laid out with
    its own end before it and its own start after it, so its ringing goes round"""
    y2 = y if y.ndim == 2 else y[:, None]; n = len(y2); e = min(n, 32768) if circular else 0; m = nice(n + 2 * e if circular else n + 16384); Hm = H(fr(m))
    out = np.empty((n, y2.shape[1]))
    for c in range(y2.shape[1]):
        x = np.concatenate([y2[n - e:, c], y2[:, c], y2[:e, c]]) if circular else y2[:, c]
        out[:, c] = np.fft.irfft(np.fft.rfft(x, m) * Hm, m)[e:e + n]
    return out if y.ndim == 2 else out[:, 0]

def conv(y, ir, circular=True):
    """stereo y through a stereo room; a loop's tail comes round to its start"""
    n = len(y); e = min(n, len(ir)); m = nice(n + e + len(ir)); L = n if circular else n + len(ir); out = np.empty((L, 2))
    for c in range(2):
        x = np.concatenate([y[n - e:, c], y[:, c]]) if circular else y[:, c]; r = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir[:, c], m), m)
        out[:, c] = r[e:e + n] if circular else r[:L]
    return out

def smooth(x, w, late=0):
    """a loop's curve smoothed by the bell w (late: that many samples later)"""
    n = len(x); e = len(w) + abs(late); m = nice(n + 3 * e); z = np.concatenate([x[-e:], x, x[:e]]); i = e + (len(w) - 1) // 2 - late
    return np.fft.irfft(np.fft.rfft(z, m) * np.fft.rfft(w / w.sum(), m), m)[i:i + n]

def tv(x, resp, block=4096, circular=True):
    """mono x through a filter that changes as it goes: resp(u, freqs), u 0..1 through x; quarter-overlapping Hann blocks"""
    n = len(x); hop = block // 4; w = np.hanning(block + 1)[:block]; k = int(np.ceil(n / hop)); f = fr(block)
    idx = np.arange(block) - block // 2; out = np.zeros(n + 2 * block); src = np.concatenate([x[-block:], x, x[:block]]) if circular else np.concatenate([np.zeros(block), x, np.zeros(block)])
    norm = np.zeros(n + 2 * block)
    for i in range(k + 1):
        c = min(n, i * hop) + block; s = c + idx[0]
        seg = np.fft.irfft(np.fft.rfft(src[s:s + block] * w) * resp((c - block) / n, f), block) * w
        out[s:s + block] += seg; norm[s:s + block] += w * w
    if circular:   # (what the first and last blocks lay over the ends goes round to the other)
        for a in (out, norm): a[n:n + block] += a[:block]; a[block:2 * block] += a[n + block:n + 2 * block]
        y = out[block:block + n] / np.maximum(norm[block:block + n], 1e-6)
        return y
    return out[block:block + n] / np.maximum(norm[block:block + n], 1e-6)

def drift(n, rng, lo, hi):
    """a slow random curve that meets itself at the loop, 0..1: a sum of the loop's own lo..hi-th harmonics"""
    m = 64 * hi; X = np.zeros(m // 2 + 1, complex); h = np.arange(lo, hi + 1)
    X[h] = rng.standard_normal(len(h)) / np.sqrt(h / lo) * np.exp(2j * np.pi * rng.random(len(h)))
    y = np.fft.irfft(X, m); y -= y.min(); y /= y.max()
    return np.interp(np.arange(n) * (m / n), np.arange(m + 1), np.append(y, y[0]))

def curve(k, pts):
    """a line through (bar, value) points, 16 bars round"""
    x = np.arange(N[k]) / N[k] * BARS; b = [p[0] for p in pts]; v = [p[1] for p in pts]
    return np.interp(x, b + [BARS + b[0]], v + [v[0]])

# ---------------- rooms ----------------
def cabin_ir(rng):
    """inside a log cabin of the village (6.2 x 4.6 x 2.6 m): the walls' echoes, by their images, each bounce duller; stereo"""
    L = np.array([6.2, 4.6, 2.6]); src = np.array([1.3, 1.5, 1.1]); n = int(0.5 * SR); out = np.zeros((n, 2))
    for c, mic in enumerate([np.array([3.55, 2.7, 1.62]), np.array([3.77, 2.62, 1.62])]):
        trains = {}
        for i in range(-9, 10):
            for j in range(-12, 13):
                for k in range(-20, 21):
                    im = np.array([2 * ((i + 1) // 2) * L[0] + (src[0] if i % 2 == 0 else -src[0]), 2 * ((j + 1) // 2) * L[1] + (src[1] if j % 2 == 0 else -src[1]),
                                   2 * ((k + 1) // 2) * L[2] + (src[2] if k % 2 == 0 else -src[2])])
                    d = np.linalg.norm(im - mic); s = d / 343.0 * SR; b = abs(i) + abs(j) + abs(k)
                    if s >= n - 2 or b == 0 or b > 22: continue
                    s *= 1.0 + rng.normal(0, 0.004); q = min(b, 12)
                    tr = trains.setdefault(q, np.zeros(n)); a = 0.8 ** b / d * (1 if rng.random() < 0.8 else -1); m = int(s)
                    if m + 1 < n: tr[m] += a * (1 - s + m); tr[m + 1] += a * (s - m)
        for q, tr in trains.items(): out[:, c] += filt(tr, lambda f: lp_m(f, 9000.0 * 0.78 ** q + 400.0, 1) * hp_m(f, 60.0, 1), False)
    out *= np.minimum(1.0, (0.5 - t_of(n)) / 0.08)[:, None]
    return out / np.sqrt(np.sum(out ** 2) / 2)

def night_ir(rng, rt=2.6, dark=2600.0):
    """the village at night: a long dark tail, the wood's edge answering late; stereo"""
    n = int(rt * 1.15 * SR); t = t_of(n); out = np.zeros((n, 2))
    for c in range(2):
        x = rng.standard_normal(n)
        for lo, hi, r in [(70, 420, 1.0), (420, 1300, 0.85), (1300, dark, 0.55), (dark, 7000, 0.25)]:
            b = filt(x, lambda f: hp_m(f, lo, 2) * lp_m(f, hi, 2), False); out[:, c] += b / np.std(b) * np.sqrt(np.log2(hi / lo)) * np.exp(-6.9 * t / (rt * r)) * (1.0 if hi <= dark else 0.35)
        out[:, c] *= np.minimum(1.0, t / 0.03)
        for d, a in [(0.061 + c * .007, .5), (0.097 - c * .006, .42), (0.152 + c * .011, .36), (0.214, .25)]:
            m = int(d * SR); w = int(0.004 * SR); out[m:m + w, c] += a * 4.0 * np.hanning(w) * rng.standard_normal(w) * np.std(out[:SR // 4, c])
    return out / np.sqrt(np.sum(out ** 2) / 2)

# ---------------- stem 01: the sub drone ----------------
def drone(k):
    """a sawtooth through a low-pass at 110 Hz, three a hair apart, gliding between the roots; its octave over it; it breathes"""
    rng = np.random.default_rng(2201); n = N[k]; f = np.zeros(n)
    for b, r in enumerate(ROOTS): f[at(k, b):at(k, b + 1)] = np.log(hz(r + ('0' if r == 'Ab' else '1')))
    f = np.exp(smooth(f, np.hanning(int(0.45 * SR))))                        # (half a second to slide from one root to the next)
    fc = 110.0 * (1.0 + 0.32 * np.sin(2 * np.pi * (4 * np.arange(n) / n - 0.25)))   # (the filter opens and shuts once in four bars, about 110)
    y = np.zeros((n, 2))
    for det, p, m, a in [(-7.0, -0.35, 1.0, 1.0), (0.0, 0.0, 1.0, 1.0), (6.0, 0.35, 1.0, 1.0), (4.0, 0.2, 2.0, 0.7), (-5.0, -0.2, 2.0, 0.7)]:
        ph = np.cumsum(f * m * 2.0 ** (det / 1200.0)) / SR; ph *= np.round(ph[-1]) / ph[-1]; v = np.zeros(n); p0 = rng.random()
        for h in range(1, 15):   # (the sawtooth's harmonics, each as much as the filter lets through)
            v += np.sin(2 * np.pi * h * (ph + p0)) / h / np.sqrt(1.0 + (h * m * f / fc) ** 4)
        y += pan(a * v, p)
    y = np.tanh(3.2 * y / np.max(np.abs(y)) + 0.35) - np.tanh(0.35)          # (an analogue filter pushed: the harmonics a small speaker can play)
    y *= (0.8 - 0.2 * np.cos(2 * np.pi * 8 * np.arange(n) / n))[:, None]     # (a breath every two bars: 0.6 to 1)
    if k == 'zh':                                                            # (the horde: it ducks under the kick, the two one machine)
        y *= pump(k, 0.42, 0.13)[:, None]
    return y

def pump(k, depth, rel):
    """a gain that dips at each kick and comes back"""
    n = N[k]; g = np.ones(n); L = int(0.4 * SR); t = t_of(L); dip = depth * np.minimum(1.0, t / 0.006) * np.exp(-t / rel)
    for b in range(BARS):
        for s, c in enumerate(PULSE):
            if c == 'x': i = (at(k, b, s) + np.arange(L)) % n; g[i] = np.minimum(g[i], 1.0 - dip)
    return g

# ---------------- stem 02: the cabin ----------------
def wind(n, rng):
    """the wind round the logs: a low roar, air, two whistles through the gaps that climb with the gusts; 80 % wide"""
    gust = drift(n, rng, 2, 9) ** 1.3; out = np.zeros((n, 2)); parts = []
    for ch in range(2):   # (the middle, and what tells the sides apart)
        x = rng.standard_normal(n); roar = filt(x, lambda f: hp_m(f, 80, 2) * lp_m(f, 330, 2) / np.sqrt(f))
        air = filt(rng.standard_normal(n), lambda f: hp_m(f, 420, 1) * lp_m(f, 1500, 2) / np.sqrt(f))
        a, b = drift(n, rng, 2, 8), drift(n, rng, 3, 11)
        def whistle(u, f):
            i = min(n - 1, int(u * n)); g = gust[i]
            return bump(f, 330.0 * 2 ** (0.9 * (0.6 * g + 0.4 * a[i])), 11.0, g * g) + bump(f, 640.0 * 2 ** (0.7 * (0.5 * g + 0.5 * b[i])), 14.0, 0.55 * g ** 3)
        w = tv(rng.standard_normal(n), whistle, 8192)
        parts.append(roar / np.std(roar) * (0.45 + 0.55 * gust) + 0.42 * air / np.std(air) * (0.25 + 0.75 * gust) + 0.62 * w / np.std(w))
    m, s = parts; out[:, 0] = m + 0.8 * s; out[:, 1] = m - 0.8 * s
    return out

def creak(dur, r0, r1, tone, rng):
    """a floorboard: wood sticking and slipping, in quickening or slowing jerks, each ringing the plank"""
    n = int((dur + 0.15) * SR); x = np.zeros(n); t = 0.0
    while t < dur:
        u = t / dur; m = int(t * SR); g = np.sin(np.pi * u) ** 0.7 * rng.uniform(0.5, 1.0)
        x[m:m + 24] += g * np.hanning(24)[:min(24, n - m)] * rng.choice([1, 1, -1]); t += 1.0 / (r0 * (r1 / r0) ** u * (1.0 + 0.16 * rng.normal()) + 4.0)
    ir = np.zeros(int(0.08 * SR)); ti = t_of(len(ir))
    for q, a, tau in [(1.0, 1.0, .02), (1.72, .8, .014), (2.61, .55, .010), (3.93, .4, .006), (5.7, .25, .004), (8.3, .12, .0025)]:
        ir += a * np.sin(2 * np.pi * tone * q * rng.uniform(.98, 1.02) * ti + rng.random() * 6.28) * np.exp(-ti / tau)
    return unit(np.convolve(x, ir)[:n])

def caw(f0, dur, rng):
    """a crow: a harsh, falling note, its throat rattling"""
    n = int(dur * SR); t = t_of(n); u = t / dur
    f = f0 * (0.9 + 0.16 * np.sin(np.pi * np.minimum(1.0, u * 1.5)) - 0.16 * u ** 2) * (1.0 + 0.012 * np.cumsum(rng.standard_normal(n)) / np.sqrt(n))
    ph = 2 * np.pi * np.cumsum(f) / SR; y = np.zeros(n)
    for h in range(1, 11): y += np.sin(h * ph + rng.random() * 6.28) * h ** -0.35
    rattle = 0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(82.0 + 14.0 * np.interp(t, np.linspace(0, dur, 12), rng.normal(size=12))) / SR)
    y = y / np.std(y) * rattle + 0.5 * rng.standard_normal(n) * rattle
    y = filt(y, lambda f: bump(f, 1150, 2.2, 1.0) + bump(f, 1750, 3.0, 0.9) + bump(f, 2900, 3.0, 0.4), False)
    return unit(y * np.minimum(1.0, t / 0.02) * np.clip((dur - t) / 0.09, 0, 1) ** 0.8)

def cabin():
    n = N['z']; rng = np.random.default_rng(2202); w = wind(n, rng); w /= np.std(w); near = Loop(n); far = Loop(n); T = n / SR
    # seven creaks, no two alike, where the wind has room; three calls from the trees
    for u, dur, r0, r1, tone, p, g in [(.045, 1.15, 24, 70, 210, -.7, .8), (.195, .55, 60, 38, 340, .55, .55), (.215, .8, 30, 95, 265, .6, .75), (.40, 1.4, 18, 52, 180, -.25, 1.0),
                                       (.565, .5, 75, 45, 390, .8, .5), (.72, 1.0, 90, 26, 240, -.8, .8), (.90, 1.25, 22, 80, 200, .3, .9)]:
        near.put(g * creak(dur, r0, r1, tone, rng), int(u * n), 0.8 * p)
    for u, f0, k, p, g in [(.125, 520, 3, -.8, 1.0), (.50, 455, 2, .75, .8), (.815, 560, 4, .35, .7)]:
        for i in range(k): far.put(g * (1.0 - 0.1 * i) * caw(f0 * rng.uniform(.97, 1.03), rng.uniform(.27, .36), rng), int((u + i * 0.47 / T) * n), 0.8 * p)
    cab = cabin_ir(rng); nig = night_ir(rng)
    c = 0.75 * near.y + 0.55 * conv(near.y, cab); crows = filt(0.3 * far.y + 0.9 * conv(far.y, nig), lambda f: lp_m(f, 2100.0, 2) * hp_m(f, 300.0, 1))
    return w + 6.0 * c + 9.0 * crows / np.max(np.abs(crows)) * 0.42

# ---------------- stem 03: the pulse ----------------
def kick(vel):
    """a muted kick: the prototype's drop, 110 Hz to 40, under a blanket"""
    n = int(0.34 * SR); t = t_of(n); f = 40.0 + 70.0 * np.exp(-35.0 * t)
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-15.0 * t) * np.minimum(1.0, t / 0.002) + 0.34 * np.sin(2 * np.pi * 290.0 * t) * np.exp(-t / 0.009)
    return vel * np.tanh(1.7 * y) * np.clip((0.34 - t) / 0.05, 0, 1)

_pm = {}
def palm(m, dur, vel):
    """a palm-muted string on a synthesiser: its high harmonics gone at once, driven hard, cut short"""
    key = (m, round(dur, 4))
    if key not in _pm:
        f = hz(m); n = int((dur + 0.03) * SR); t = t_of(n); y = np.zeros(n)
        for h in range(1, 33):
            if h * f > 4200: break
            y += np.sin(2 * np.pi * h * f * t) * np.sin(np.pi * h * 0.13) / h ** 0.75 * np.exp(-t * (5.0 + 1.5 * h))
        y = np.tanh(4.0 * unit(y) + 0.3) - np.tanh(0.3); x = np.random.default_rng(midi(m)).standard_normal(n)
        chug = filt(x, lambda fq: hp_m(fq, 380, 2) * lp_m(fq, 2000, 2), False); y = y + 0.24 * unit(chug) * np.exp(-t / 0.010)
        y = filt(y, lambda fq: (0.5 + bump(fq, 640, 1.0, 1.9)) * lp_m(fq, 2600.0, 2) * hp_m(fq, 45.0, 1), False)   # (the amplifier's box: a hump in the middle)
        _pm[key] = y * (0.22 + 0.78 * np.exp(-t / 0.065)) * np.minimum(1.0, t / 0.0015) * np.clip((dur + 0.03 - t) / 0.03, 0, 1)   # (the palm on it)
    return vel * _pm[key]

# the riff, a bar of sixteenths over each root: the prototype's BASS_PATTERN over D, the same steps of the scale over Eb and Ab
RIFF = {'D': 'D2 . D2 Eb2 . D2 . Ab1 D2 . D2 F2 Eb2 . D2 .', 'Eb': 'Eb2 . Eb2 F2 . Eb2 . A1 Eb2 . Eb2 G2 F2 . Eb2 .', 'Ab': 'Ab1 . Ab1 A1 . Ab1 . D2 Ab1 . Ab1 C2 Bb1 . Ab1 .'}
TURN = {3: 'F2 Eb2 D2 D2', 7: 'G2 F2 Eb2 Eb2', 11: 'C2 Bb1 A1 A1', 15: 'Ab1 Bb1 C2 Eb2'}   # each fourth bar's last beat walks into the next root
WALK = {'D': 'D2 D2 Eb2 D2 D2 Ab1', 'Eb': 'Eb2 Eb2 F2 Eb2 Eb2 A1', 'Ab': 'Ab1 Ab1 A1 Ab1 Ab1 D2'}   # exploring: on the kicks only
def pulse(k):
    rng = np.random.default_rng(2203); L = Loop(N[k]); K = Loop(N[k]); st = 15.0 / BPM[k]; hits = [i for i, c in enumerate(PULSE) if c == 'x']
    acc = {0: 1.0, 3: .62, 6: .78, 8: .92, 11: .62, 14: .8}
    for b in range(BARS):
        for s in hits: K.put(kick(acc[s]), at(k, b, s))
        if k == 'z':
            for s, m in zip(hits, WALK[ROOTS[b]].split()): L.put(palm(m, 0.17, 0.6 + 0.35 * acc[s]), at(k, b, s))
        else:
            r = RIFF[ROOTS[b]].split()
            if b in TURN: r = r[:12] + TURN[b].split()
            for s, m in enumerate(r):
                if m != '.': L.put(palm(m, st * (0.92 if s % 2 else 1.1), (1.0 if s % 4 == 0 else 0.82 if s % 2 == 0 else 0.7) * rng.uniform(.95, 1.0)), at(k, b, s))
    y = 0.72 * K.y + 0.62 * L.y * pump(k, 0.35, 0.05)[:, None]
    return y + 0.10 * conv(y, cabin_ir(rng))

# ---------------- stem 04: rust and iron ----------------
def modes(n, parts, rng, split=0.004):
    """a struck thing's ringing: (hz, level, seconds) each, two of each a hair apart (they beat, as real iron does)"""
    t = t_of(n); y = np.zeros(n)
    for f, a, d in parts:
        for q in (1.0 - split * rng.random(), 1.0 + split * rng.random()):
            y += 0.5 * a * np.sin(2 * np.pi * f * q * t + rng.random() * 6.28) * np.exp(-t / d)
    return y
STRIKE = 0.0004                                      # iron on iron: up in this long (no blow begins inside one sample)
def pipe(m, vel, rng, ring=1.0):
    """a rusted pipe hit: a free bar's modes, damped by its scale, flakes rattling in it"""
    n = int(0.9 * SR); t = t_of(n); f = hz(m)
    y = modes(n, [(f, 1.0, .20 * ring), (f * 2.756, .7, .12 * ring), (f * 5.404, .5, .06 * ring), (f * 8.93, .36, .035 * ring), (f * 13.34, .22, .02 * ring), (f * 0.47, .5, .06)], rng, 0.009)
    rust = filt(rng.standard_normal(n), lambda q: bump(q, f * 2.76, 3.0, 1.0) + bump(q, f * 5.4, 3.0, .7), False) * np.exp(-t / 0.045) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 61.0 * t + 1.0)))
    hit = filt(rng.standard_normal(n), lambda q: hp_m(q, 180, 1) * lp_m(q, 9000, 1), False) * np.exp(-t / 0.0035)
    return vel * unit(np.tanh(1.6 * (y * np.minimum(1.0, t / .0006) + 0.32 * unit(rust) + 0.55 * unit(hit)))) * np.minimum(1.0, t / STRIKE)
def anvil(vel, rng):
    """an anvil: a hard clank, high and long, over the hammer's thump"""
    n = int(1.3 * SR); t = t_of(n)
    y = modes(n, [(587.3, .75, .34), (932.0, .55, .28), (1397.0, .32, .22), (2093.0, .2, .16), (4310.0, .34, .15), (5230.0, .3, .12), (7120.0, .24, .08), (9340.0, .16, .05)], rng, 0.003)
    hit = filt(rng.standard_normal(n), lambda q: hp_m(q, 3800, 2) * lp_m(q, 11000, 2), False) * np.exp(-t / 0.0028)
    # the prototype's rusty hit: noise times 1340 Hz, gone at 45 a second (here lower down, out of the reloads' and the moans' way)
    rust = rng.standard_normal(n) * np.sin(2 * np.pi * 820.0 * t) * np.exp(-26.0 * t); rust = filt(rust, lambda q: hp_m(q, 240, 2) * lp_m(q, 6500, 1), False)
    thump = np.sin(2 * np.pi * np.cumsum(118.0 + 90.0 * np.exp(-t / .01)) / SR) * np.exp(-t / .06)
    return vel * unit(y + 0.8 * unit(hit) + 0.75 * unit(rust) + 0.6 * thump) * np.minimum(1.0, t / STRIKE)
def tom(f, vel, rng):
    """a tom, distorted: the skin's drop pushed into the desk"""
    n = int(0.5 * SR); t = t_of(n); fq = f * (1.0 + 0.75 * np.exp(-t / 0.022))
    skin = filt(rng.standard_normal(n), lambda q: hp_m(q, 160, 1) * lp_m(q, 1300, 2), False)
    y = np.sin(2 * np.pi * np.cumsum(fq) / SR) * np.exp(-t / 0.13) + 0.35 * np.sin(2 * np.pi * np.cumsum(fq * 1.59) / SR) * np.exp(-t / 0.06) + 0.35 * unit(skin) * np.exp(-t / 0.018)
    return vel * filt(np.tanh(3.4 * y * np.minimum(1.0, t / 0.001)), lambda q: lp_m(q, 2400, 2), False) * np.clip((0.5 - t) / 0.05, 0, 1)
def drag(dur, f0, f1, rng):
    """iron dragged over iron, climbing (into the loop's top)"""
    n = int(dur * SR); t = t_of(n); u = t / dur
    jerk = np.clip(np.sin(2 * np.pi * np.cumsum(13.0 + 40.0 * u ** 1.4) / SR), 0, None) ** 0.6
    y = tv(rng.standard_normal(n) * jerk, lambda q, f: sum(a / (1.0 + ((f - r * f0 * (f1 / f0) ** q) / (r * f0 * (f1 / f0) ** q / 10.0)) ** 2) for r, a in [(1.0, 1.0), (2.07, .5), (3.3, .25)]), 2048, False)
    return unit(y) * u ** 1.5 * np.clip((dur - t) / 0.02, 0, 1)
def perc():
    """the guide's pattern, bar after bar: a low tom and a pipe on the one, the anvil on two and four, toms between, a pipe
    pushing over the bar line. Each fourth bar turns round; the eighth and the last with a roll"""
    k = 'zh'; rng = np.random.default_rng(2204); L = Loop(N[k]); P = Loop(N[k])
    ring = {'D': ('D4', 'Ab4', 'Eb4'), 'Eb': ('Eb4', 'A4', 'D4'), 'Ab': ('Ab3', 'D4', 'Eb4')}
    for b in range(BARS):
        lo, up, side = ring[ROOTS[b]]; odd = b % 2; fill = b % 4 == 3; big = b % 8 == 7
        L.put(tom(74.0, .78, rng), at(k, b, 0)); P.put(pipe(lo, .56, rng), at(k, b, 0), -.35)
        L.put(anvil(1.35, rng), at(k, b, 4), .08)
        L.put(tom(112.0, .5, rng), at(k, b, 6), .3)
        L.put(tom(74.0, .66, rng), at(k, b, 8)); P.put(pipe(side if odd else lo, .5, rng), at(k, b, 8), .4)
        L.put(anvil(1.45, rng), at(k, b, 12), .08)
        P.put(pipe(up, .58, rng, .8), at(k, b, 15), .45 if odd else -.45)
        if b in (0, 8): P.put(0.75 * pipe('D3', 1.0, rng, 2.6), at(k, b, 0), 0.0)     # (a phrase's top: a great pipe, far down)
        if fill and not big:
            for s, v in [(13, .5), (14, .62)]: L.put(tom(150.0 if s == 13 else 112.0, v, rng), at(k, b, s), -.25 if s == 13 else .1)
        if big:
            for i, s in enumerate([9, 10, 11, 13, 14, 15]): L.put(tom([165, 140, 118, 140, 104, 84][i], .42 + .08 * i, rng), at(k, b, s), [-.5, -.2, .2, .4, .1, -.1][i])
    P.put(0.42 * drag(2 * 60.0 / BPM[k], 420.0, 1150.0, rng), at(k, 15, 8), -.2)
    y = L.y + P.y; cab = cabin_ir(rng); nig = night_ir(rng, 1.7, 2200.0)
    return y + 0.34 * conv(y, cab) + 0.13 * conv(filt(y, lambda f: hp_m(f, 180, 2)), nig)

# ---------------- stem 05: the strings ----------------
def body(kind):
    """what the instrument's box does to the string: its air and its plates"""
    if kind == 'cello': return lambda f: hp_m(f, 85, 2) * (0.35 + bump(f, 108, 5, .9) + bump(f, 190, 6, 1.0) + bump(f, 235, 7, .7) + bump(f, 420, 3, .7) + bump(f, 720, 3, .5) + bump(f, 1150, 3, .45)) * lp_m(f, 2600, 1)
    return lambda f: hp_m(f, 230, 2) * (0.3 + bump(f, 283, 6, .8) + bump(f, 465, 7, 1.0) + bump(f, 560, 8, .9) + bump(f, 1000, 2.5, .7) + bump(f, 2500, 1.6, .55)) * lp_m(f, 4800, 1)
def player(k, line, kind, cents, rng, rate, floor, vib, dark):
    """one player's part for the whole loop: line [(bar, note)] (each held to the next, sliding into it), bowing back and forth:
    rate strokes a second, their own and never quite even, or (rate 0) a stroke to every sixteenth, a few thousandths of a second
    off; floor: how much is left at the bow's turn. It meets itself at the loop"""
    n = N[k]; lf = np.zeros(n)
    for i, (b, m) in enumerate(line):
        e = line[i + 1][0] if i + 1 < len(line) else BARS
        lf[at(k, b):at(k, e)] = np.log2(hz(m))
    lf = smooth(lf, np.hanning(int(rng.uniform(0.05, 0.09) * SR)), int(rng.uniform(-.012, .012) * SR))
    T = n / SR; vr = round(rng.uniform(5.0, 6.1) * T) / T; t = t_of(n)
    lf = lf + (cents + vib * np.sin(2 * np.pi * (vr * t + rng.random())) * (0.5 + 0.5 * drift(n, rng, 8, 40)) + 7.0 * (drift(n, rng, 6, 30) - .5)) / 1200.0
    ph = np.cumsum(2.0 ** lf) / SR; ph *= np.round(ph[-1]) / ph[-1]; fmax = 2.0 ** lf.max(); y = np.zeros(n); p0 = rng.random(); beta = rng.uniform(.09, .13) if dark else rng.uniform(.04, .06)
    for h in range(1, int((5200.0 if kind == 'cello' else 9000.0) / fmax) + 1):
        y += np.sin(2 * np.pi * h * (ph + p0)) * (0.25 + abs(np.sin(np.pi * h * beta))) / h ** (1.0 if dark else 0.8)
    y /= np.std(y)
    if rate > 0: st = np.cumsum(np.full(n, rate) * (1.0 + 0.14 * (drift(n, rng, 20, 120) - .5) * 2)) / SR; st *= np.round(st[-1]) / st[-1]
    else: st = np.arange(n) / n * BARS * 16 + 0.055 * (drift(n, rng, 40, 200) - .5) * 2 + 1.0
    q = st % 1.0; stroke = floor + (1.0 - floor) * np.minimum(1.0, q / 0.16) ** 0.8 * (1.0 - 0.72 * np.clip((q - 0.16) / 0.84, 0, 1) ** 1.3)   # (it bites, then lets go)
    if rate == 0: stroke *= np.array([1.0, .72, .82, .72, .95, .72, .86, .74])[(np.floor(st).astype(int) - 1) % 8]
    turn = np.exp(-(q / 0.13) ** 2) + np.exp(-((1.0 - q) / 0.05) ** 2)
    hair = filt(rng.standard_normal(n), lambda f: hp_m(f, 900, 1) * lp_m(f, 5000, 1)); hair /= np.std(hair)
    return y * stroke + hair * (0.05 + 0.16 * turn)
def strings():
    """the cellos' motif, D4 Eb4 A3 Ab3, a note a bar (four times: over D; a step up over Eb; low and hard; stretched over Ab, where
    its D is the tritone); the violins' cluster, D and Eb rubbing, half of them 15 cents sharp, closing in"""
    k = 'zh'; rng = np.random.default_rng(2205); n = N[k]; out = np.zeros((n, 2))
    motif = [(0, 'D4'), (1, 'Eb4'), (2, 'A3'), (3, 'Ab3'), (4, 'Eb4'), (5, 'F4'), (6, 'Bb3'), (7, 'A3'), (8, 'D4'), (9, 'Eb4'), (10, 'A3'), (11, 'Ab3'), (12, 'D4'), (14, 'Eb4'), (15, 'D4')]
    under = [(b, m[:-1] + str(int(m[-1]) - 1)) for b, m in motif]                                      # the same an octave down
    swell = lambda pts: curve(k, pts)
    bow_c = swell([(0, .72), (1.8, .95), (2, .8), (3.9, 1.0), (4, .7), (5.8, .95), (6, .8), (7.9, 1.05), (8, .95), (11.9, 1.12), (12, .8), (13.9, 1.0), (14, .9), (15.7, 1.2), (15.95, .75)])
    cel = np.zeros((n, 2)); vio = np.zeros((n, 2))
    for i in range(5): cel += (1.0 if i < 4 else .55) * pan(player(k, motif, 'cello', rng.normal(0, 5), rng, 0 if i < 4 else rng.uniform(10.8, 13.2), .05 if i < 4 else .30, 13.0, True), .1 + .13 * i)
    for i in range(3): cel += .8 * pan(player(k, under, 'cello', rng.normal(0, 4), rng, 0, .06, 9.0, True), .25 + .15 * i)
    # the cluster: held and icy, then in measured sixteenths, then the motif itself up high, then sliding up into the top of the loop
    hi = [(0, 'D5'), (4, 'Eb5'), (8, 'D5'), (9, 'Eb5'), (10, 'A4'), (11, 'Ab4'), (12, 'D5'), (14, 'Eb5'), (15, 'F5')]
    lo = [(0, 'Eb5'), (4, 'D5'), (8, 'Eb5'), (9, 'D5'), (10, 'Bb4'), (11, 'A4'), (12, 'Ab4'), (14, 'A4'), (15, 'Eb5')]
    bow_v = swell([(0, .12), (1.9, .32), (3.8, .85), (4, .5), (7.8, .9), (8, .8), (11.9, 1.0), (12, .55), (14, .85), (15.75, 1.3), (15.96, .3)])
    for i in range(8):
        sharp = 15.0 if i % 2 else 0.0; line = hi if i < 4 else lo
        ice = player(k, line, 'violin', sharp + rng.normal(0, 3), rng, rng.uniform(.8, 1.3), .85, 5.0, False)     # (one long bow, near the bridge)
        trem = player(k, line, 'violin', sharp + rng.normal(0, 3), rng, rng.uniform(12.0, 14.5) if i % 4 == 3 else 0, .10, 8.0, False)
        mixv = curve(k, [(0, 0.0), (3.9, .15), (4, .85), (7.9, 1.0), (8, .6), (11.9, .8), (12, .2), (15, 1.0), (15.95, .2)])
        vio += pan(ice * (1 - mixv) + trem * mixv, -.75 + .13 * i)
    cel = filt(cel, body('cello')); vio = filt(vio, body('violin'))
    out = 1.0 * cel / np.std(cel) * bow_c[:, None] + 0.52 * vio / np.std(vio) * bow_v[:, None]
    return out + 0.27 * conv(out, night_ir(rng, 1.5, 3000.0))

# ---------------- the stinger ----------------
def screech():
    """a door's iron torn: a blow, and metal screaming up and dying away in the night (the hit is at its very start)"""
    rng = np.random.default_rng(2206); n = int(2.3 * SR); t = t_of(n); u = t / 2.3
    f = 610.0 * 2.0 ** (1.15 * np.interp(t, [0, .10, .34, .62, 1.05, 1.5, 2.3], [0, .55, 1.0, .86, .97, .62, .3]))
    f *= 1.0 + 0.018 * np.interp(t, np.linspace(0, 2.3, 160), rng.normal(size=160)) + 0.006 * np.sin(2 * np.pi * 31.0 * t)
    y = np.zeros((n, 2))
    for r, a, p in [(1.0, 1.0, -.25), (1.053, .8, .3), (1.51, .55, -.5), (2.07, .42, .5), (2.93, .22, 0.0)]:   # (several edges scream at once, not in tune)
        ph = np.cumsum(f * r) / SR; rough = 0.62 + 0.38 * np.sin(2 * np.pi * np.cumsum(47.0 + 30.0 * rng.random() + 22.0 * np.interp(t, np.linspace(0, 2.3, 40), rng.random(40))) / SR)
        y += pan(a * np.tanh(1.8 * np.sin(2 * np.pi * ph + 1.4 * np.sin(2 * np.pi * ph * 0.5))) * rough, p)
    scr = rng.standard_normal(n); scr = tv(scr, lambda q, fq: sum(bump(fq, f[min(n - 1, int(q * n))] * r, 9.0, a) for r, a in [(1.0, 1.0), (1.51, .6), (2.07, .5), (3.6, .3)]), 2048, False)
    env = np.interp(t, [0, .015, .12, .4, 1.0, 1.6, 2.3], [0, .55, .8, 1.0, .72, .3, 0.0]); y = (y / np.std(y) * .55 + pan(scr / np.std(scr) * .5, 0.0)) * env[:, None]
    y = filt(y, lambda q: hp_m(q, 380, 2) * lp_m(q, 4200, 1), False)
    boom = np.sin(2 * np.pi * np.cumsum(38.0 + 60.0 * np.exp(-t / .05)) / SR) * np.exp(-t / .38) * np.minimum(1.0, t / .002)
    clang = np.zeros(n)
    for m, g in [('D3', 1.0), ('Ab3', .8), ('Eb4', .7)]: clang[:int(.9 * SR)] += g * pipe(m, 1.0, rng, 2.2)
    y = 0.30 * y + pan(0.95 * boom + 0.42 * clang, 0.0); m = n + int(1.6 * SR); y = np.concatenate([y, np.zeros((m - n, 2))])
    w = conv(y, night_ir(rng, 2.2, 2600.0), False)[:m]; y = y + 0.42 * w
    return y * np.clip((m - np.arange(m)) / (0.5 * SR), 0, 1)[:, None]

# ---------------- loudness (ITU-R BS.1770: what LUFS means) and the true peak ----------------
def lufs(y, circular=True):
    """integrated loudness; a loop's blocks go round its end"""
    k = filt(y, lambda f: biquad(f, [1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, .73248077421585]) * biquad(f, [1, -2, 1], [1, -1.99004745483398, .99007225036621]), circular)
    p = np.sum(k ** 2, axis=1); w = int(.4 * SR); h = w // 4
    if circular: p = np.concatenate([p, p[:w]])
    c = np.concatenate([[0.0], np.cumsum(p)]); s = np.arange(0, len(p) - w + 1, h); e = (c[s + w] - c[s]) / w
    e = e[e > 10 ** ((-70 + .691) / 10)]
    if len(e) == 0: return -99.0
    e = e[e > np.mean(e) * .1]
    return -.691 + 10 * np.log10(np.mean(e))
def true_peak(y):
    """the peak between the samples too (four times as many: three more, a quarter apart, by a windowed sinc)"""
    k = np.arange(-24, 25); best = np.max(np.abs(y))
    for q in (.25, .5, .75):
        h = np.sinc(k - q) * np.cos(np.pi * (k - q) / 50.0) ** 2; h /= h.sum()
        for c in range(y.shape[1]): best = max(best, np.max(np.abs(np.convolve(y[:, c], h, 'same'))))
    return 20 * np.log10(best + 1e-12)

# ---------------- mastering ----------------
def master(y, circular=True):
    """the guide's export line: highpass=f=30, equalizer=f=2400:t=q:w=1.2:g=-3 (the guns', the reloads' and the moans' room)"""
    return filt(y, lambda f: highpass(f, 30.0) * peaking(f, 2400.0, 1.2, -3.0), circular)
def tame(y, over, circular=True):
    """a stem's few highest peaks bent over (soft, a dB or two), so that all of them together keep under the true peak asked for"""
    lim = over * np.percentile(np.max(np.abs(y), axis=1), 99.9); a = np.abs(y); k = 0.72 * lim
    return np.where(a > k, np.sign(y) * (k + (lim - k) * np.tanh((a - k) / (lim - k))), y)

JOBS = {'z_drone': (drone, 'z'), 'zh_drone': (drone, 'zh'), 'z_cabin': (cabin,), 'z_pulse': (pulse, 'z'), 'zh_pulse': (pulse, 'zh'), 'zh_perc': (perc,), 'zh_strings': (strings,), 'z_screech': (screech,)}
STEM = {'z_drone': 'drone', 'zh_drone': 'drone', 'z_cabin': 'cabin', 'z_pulse': 'pulse', 'zh_pulse': 'pulse', 'zh_perc': 'perc', 'zh_strings': 'strings'}
FULL = ['zh_drone', 'z_cabin', 'zh_pulse', 'zh_perc', 'zh_strings']   # every stem at once: BARRICADE_BREACH, which the loudness is set by
def _job(name): return name, JOBS[name][0](*JOBS[name][1:])

MONO = ('z_drone', 'zh_drone', 'z_pulse', 'zh_pulse')              # (one channel in the file, the same in both ears)
def render():
    """every stem made, mastered and at its level"""
    with mp.Pool(min(4, os.cpu_count() or 1)) as pool: return level(dict(pool.imap_unordered(_job, sorted(JOBS, key=lambda k: k != 'zh_strings'), chunksize=1)))
def level(raw):
    """the stems mastered, at the guide's levels between them; one gain for all, so that all of them together are LUFS and under PEAK_DB"""
    S = {}
    for k in JOBS:
        loop = k != 'z_screech'; y = raw[k]
        if k in MONO: y = np.repeat(y.mean(1, keepdims=True), 2, axis=1)
        y = master(y, loop); y = tame(y, {'pulse': 1.0, 'perc': 0.95, 'strings': 1.1}.get(STEM.get(k, ''), 1.3), loop)
        S[k] = y * 10 ** ((-20.0 - lufs(y, loop) + VOLUME_DB.get(STEM.get(k, ''), 0.0)) / 20.0)
    m = together(S); g = 10 ** ((LUFS - lufs(m)) / 20.0); S = {k: v * g for k, v in S.items()}
    S['z_screech'] *= 10 ** ((LUFS - 2.0 - lufs(S['z_screech'], False)) / 20.0)   # (the stinger: its scream some 3 dB over the whole band for half a second)
    return S
def together(S, names=FULL, lv=None):
    """stems of the horde's length summed (the wind, longer, from its start)"""
    n = N['zh']; return sum((1.0 if lv is None else lv[k]) * S[k][:n] for k in names)

# ---------------- out ----------------
def write(name, y, d):
    os.makedirs(TMP, exist_ok=True); os.makedirs(d, exist_ok=True); wav = os.path.join(TMP, name + '.wav'); ogg = os.path.join(d, name + '.ogg')
    write24(wav, y[:, :1] if name in MONO else y)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '7', '-page_duration', '100000', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', ogg], check=True)
    print('%-11s %7.3f s  %6.1f LUFS  peak %5.1f dBTP  %7.1f KB' % (name, len(y) / SR, lufs(y, name != 'z_screech'), true_peak(y), os.path.getsize(ogg) / 1024.0))
def write24(path, y):
    q = np.clip(np.round(y * 8388607.0), -8388608, 8388607).astype('<i4'); b = q.reshape(-1, 1).view(np.uint8).reshape(-1, 4)[:, :3]
    with wave.open(path, 'wb') as w: w.setnchannels(y.shape[1]); w.setsampwidth(3); w.setframerate(SR); w.writeframes(b.tobytes())

# the game's own mixing: each state's level for each stem, at its least threat and at its most (godot/scripts/music.gd's Z_MIX,
# number for number; the guide's C# levels are the top of each, and the breach goes over them)
Z_MIX = {
    'idle': {'drone': (.75, .75), 'cabin': (.80, .80)},
    'near': {'drone': (.75, .75), 'cabin': (.80, .50), 'pulse': (.35, .85)},
    'hunt': {'drone': (.75, .75), 'pulse': (.85, .85), 'perc': (.60, .90), 'strings': (.50, .75)},
    'breach': {'drone': (.85, .85), 'cabin': (.25, .25), 'pulse': (1.0, 1.0), 'perc': (1.0, 1.0), 'strings': (1.0, 1.0)},
}
def main():
    a = sys.argv[1:]; d = os.path.abspath(a[a.index('--out') + 1]) if '--out' in a else OUT
    S = render()
    for k, y in S.items(): write(k, y, d)
    m = together(S); print('all together: %.1f LUFS, %.1f dBTP' % (lufs(m), true_peak(m)))
    if '--preview' in a: preview(S, a[a.index('--preview') + 1])

def preview(S, path):
    """a listen, as the game goes through it: the cabin, zombies near, the hunt (from the next beat), the breach with its screech,
    the hunt again, and from a bar line the cabin, the heart calming down"""
    beat = 60.0 / BPM['z']; bar = 240.0 / BPM['zh']; T1 = 20 * beat; T2 = 40 * beat; T3 = T2 + 14 * bar; T4 = T3 + 6 * bar; T5 = T4 + 4 * bar; T6 = T5 + 14.0
    n = int(T6 * SR); t = t_of(n); y = np.zeros((n, 2)); m = Z_MIX
    def lv(*p): return np.interp(t, [q[0] for q in p], [q[1] for q in p])[:, None]
    def loop(k, off): return S[k][(np.arange(n) - int(off * SR)) % len(S[k])]
    y += loop('z_cabin', 0) * lv((0, 0), (1.5, .8), (T1, .8), (T2, .5), (T2 + .4, 0), (T3, 0), (T3 + .2, .25), (T4, .25), (T4 + .2, 0), (T5, 0), (T5 + 1.5, .8))
    y += loop('z_drone', 0) * lv((0, 0), (1.5, .75), (T2, .75), (T2 + .8, 0)) + loop('z_drone', T5) * lv((T5 - .01, 0), (T5 + .8, .75))
    y += loop('z_pulse', 0) * lv((T1, 0), (T1 + .5, .35), (T2 - .02, .85), (T2, 0)) + loop('z_pulse', T5) * lv((T5 - .01, 0), (T5, .7), (T5 + 3, 0))
    y += loop('zh_drone', T2) * lv((T2 - .02, 0), (T2 + .5, .75), (T3, .75), (T3 + .1, .85), (T4, .85), (T4 + .1, .75), (T5, .75), (T5 + .8, 0))
    y += loop('zh_pulse', T2) * lv((T2 - .03, 0), (T2 - .02, .85), (T3, .85), (T3 + .1, 1), (T4, 1), (T4 + .2, .85), (T5 - .01, .85), (T5 + .05, 0))
    y += loop('zh_perc', T2) * lv((T2 - .03, 0), (T2 - .02, .6), (T3 - 8, .9), (T3, .9), (T3 + .1, 1), (T4, 1), (T4 + .4, .6), (T5 + .25, .6), (T5 + .7, 0))
    y += loop('zh_strings', T2) * lv((T2, 0), (T2 + .8, .5), (T3 - 8, .75), (T3, .75), (T3 + .2, 1), (T4, 1), (T4 + .5, .5), (T5, .5), (T5 + 1.4, 0))
    i = int(T3 * SR); k = min(len(S['z_screech']), n - i); y[i:i + k] += S['z_screech'][:k]
    y *= np.minimum(1.0, (T6 - t) / 3.0)[:, None]; tmp = os.path.join(TMP, 'village_preview.wav'); os.makedirs(TMP, exist_ok=True); write24(tmp, y * .94 / max(1.0, np.max(np.abs(y))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-c:a', 'libmp3lame', '-q:a', '2', path], check=True); print('preview', path, '%.1f s' % T6)

if __name__ == '__main__':
    main()
