#!/usr/bin/env python3
"""스테이지 1(컨테이너 부두)의 테마곡 "강철 미로"(godot/music/y_song.ogg)를 만듭니다. 필요한 것: python3, numpy, ffmpeg(libvorbis).

이 판의 주인이 준 기획서(컨테이너 아케이드 FPS BGM 사운드 디자인)를 따릅니다: 사방이 막힌 컨테이너 야적장 미로에서 100명에게
포위당해 뚫고 나가는 판. 차갑고 쇠붙이 같은 공간감 위에, 몰려오는 물량을 뚫는 속도감과 타격감.
  160 BPM 4/4, E 단조(프리지아의 ♭2인 F를 섞어 어둡게), 다크 일렉트로와 브레이크비트
  북        묵직한 정박 킥(네 박 모두), 잘게 썬 아멘 브레이크식 스네어와 하이햇, 쇠파이프 두드림, 철문 닫히는 굉음, 쇠 긁는 소리
            (모두 컨테이너 안 같은 짧은 쇳소리 울림: 2.4 x 2.6 x 12 m 상자의 벽에서 되돌아오는 소리와 쇠의 고유 울림)
  베이스    FM 디스토션 베이스: 어택이 빠르고 튕기는 16분음표 리프(2마디), 금속성 배음(3.5배 변조)은 어택에만
  신스      16분음표 오스티나토(차가운 아날로그 신스와 스타카토 첼로의 중간), 높은 톱니파 16분음표 아르페지오(짧은 감쇠, 좌우로
            오가며, 반음 부딪힘(단2도)을 섞음), 9마디부터 사이렌처럼 천천히 올라가는 리드
  공기      바닥에 깔리는 서브 베이스 드론(화음의 뿌리를 따라감), 야적장의 바람, 멀리서 울리는 쇳소리
  틱        브레이크다운의 다급한 초침 소리
  사이드체인: 킥마다 베이스와 신스가 깊게 눌렸다 올라옴(음악이 숨 쉬듯). 2~6 kHz는 모든 층에서 약 5 dB 비워 둠(총소리 자리).
  4마디 끝(4, 12마디)마다 글리치(32분음표로 더듬고 비트를 깎음), 8마디 끝(8, 16마디)마다 테이프 스톱. 공기와 틱 층은 그대로 흐름.
화음: 1~8마디 Em, 9~10 C, 11~12 D, 13~14 B♭(트라이톤의 어두움), 15~16 B(이끔음 D#, 아르페지오의 C와 부딪힘).
악기 소리는 make_music.py의 도구(음높이, band, add 따위)를 빌려 numpy로 만듭니다. 스테레오입니다(다른 음악 파일은 모노).
난수는 이 스크립트 자신의 것(씨앗 고정)이라 몇 번을 돌려도 같은 소리가 나옵니다. 다른 음악 파일은 건드리지 않습니다.

1.51.0부터(이 판의 주인이 정함) 게임 상황을 따라 바뀌지 않는 보통 노래 한 곡입니다. 예전에는 층(스템) 다섯과 앞부분을 따로
두고 게임이 내 사격·피격·체력·남은 적 수에 맞춰 섞었지만(브레이크다운, 필터, 덕킹), 이제는 같은 재료를 정해진 순서로 이어
붙인 한 파일입니다:
  앞부분 30초(20마디) 한 번: 도입 10마디(드론, 먼 쇳소리, 심장 박동) + 빌드업 10마디(필터가 열리며 아르페지오가 또렷해지고
    스네어 롤이 빨라짐, 사이렌이 감아 오름, 마지막 한 박은 숨을 멈춤). 끝나는 순간이 고리의 1마디(철문 굉음)
  몸통 48마디(72초): 16마디 고리를 두 번(북, 베이스, 신스, 공기) → 브레이크다운 4마디(공기와 초침, 고리의 1~4마디 위)
    → 고리의 남은 12마디. 바뀌는 곳은 예전 게임처럼 마디 경계 0.05초 앞에서 0.03초에 걸쳐 바꿔 다운비트가 온전합니다
  게임은 끝까지 가면 앞부분의 끝(30초)으로 돌아가 몸통만 되풀이합니다. 몸통은 고리 세 바퀴 길이라 끝이 처음과 이어집니다.
층은 같은 배율로 줄입니다: 넷(북, 베이스, 신스, 공기)을 다 합친 가장 큰 순간이 0.89에 닿게. 앞부분도 같은 배율.
  python3 tools/make_yard_music.py                 (godot/music/y_song.ogg)
  python3 tools/make_yard_music.py --preview a.mp3 (들어 보기: 곡 전체와, 되풀이되는 곳을 들으라고 몸통을 한 번 더)
"""
import os, subprocess, sys, wave
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
import make_music as mm

SR = mm.SR                        # 32000
BPM = 160.0; SPB = 60.0 / BPM
NSTEP = int(round(SPB / 4.0 * SR))   # a sixteenth: 3000 samples, to the sample
NBAR = 16 * NSTEP                    # a bar: 48000 (1.5 s)
MAIN_BARS = 16; OPEN_BARS = 20; INTRO_BARS = 10
MAIN_N = MAIN_BARS * NBAR            # 24 s
OPEN_N = OPEN_BARS * NBAR            # 30 s
# the song (1.51.0, the owner's: an ordinary song, not one that follows the fight): the opening once, then the body round and round
BODY = [('full', 32), ('break', 4), ('full', 12)]   # the loop twice; four bars of its breakdown (the air and the ticks); its last twelve
BODY_BARS = sum(b for _, b in BODY); BODY_N = BODY_BARS * NBAR   # 48 bars, 72 s: the loop's 16 three times over, so it meets itself
SONG_N = OPEN_N + BODY_N                                          # 102 s; the game goes round from OPEN_N (the opening's end)
PART_MIX = {'full': ('beat', 'bass', 'synth', 'air'), 'break': ('air', 'tick')}
EDGE = int(round(0.05 * SR)); RAMP = int(round(0.03 * SR))       # a change at a bar line: from 50 ms before it, over 30 ms (its downbeat whole)
RNG = np.random.default_rng(1601)
mm.RNG = RNG                         # (the borrowed tools draw from this generator: the toy room's music, made in its own run, keeps its own)
midi, hz, band = mm.midi, mm.hz, mm.band

def t_of(n): return np.arange(n) / SR
def at(bar, step=0.0): return int(round(bar * NBAR + step * NSTEP))
def unit(x): return x / (np.max(np.abs(x)) + 1e-12)

# ---------------- stereo buffers ----------------
def pan(x, p):
    """mono x placed at p (-1 left .. 1 right), equal power"""
    a = (p + 1.0) * np.pi / 4.0
    return np.stack([x * np.cos(a), x * np.sin(a)], axis=1)

class Track:
    """a stereo buffer: circular (a loop: what runs past the end comes round to the start) or plain (cut at the end)"""
    def __init__(self, n, circular): self.n = n; self.circ = circular; self.y = np.zeros((n, 2))
    def put(self, z, pos, p=0.0):
        if z.ndim == 1: z = pan(z, p)
        if self.circ:
            pos %= self.n; z = z[:self.n]; k = min(len(z), self.n - pos)
            self.y[pos:pos + k] += z[:k]
            if k < len(z): self.y[:len(z) - k] += z[k:]
        else:
            if pos >= self.n: return
            k = min(len(z), self.n - pos); self.y[pos:pos + k] += z[:k]

# ---------------- filters (whole buffers: by the spectrum) ----------------
def fr(n): return np.fft.rfftfreq(n, 1.0 / SR) + 1e-3
def lp_r(f, fc, order=2): return 1.0 / np.sqrt(1.0 + (f / fc) ** (2 * order))
def hp_r(f, fc, order=2): return 1.0 / np.sqrt(1.0 + (fc / f) ** (2 * order))
def peak_r(f, f0, gain_db, q):
    """a peaking EQ's magnitude (RBJ's), gain_db at f0, q its width"""
    w = 2 * np.pi * f / SR; w0 = 2 * np.pi * f0 / SR; A = 10 ** (gain_db / 40.0); alpha = np.sin(w0) / (2 * q)
    b = np.array([1 + alpha * A, -2 * np.cos(w0), 1 - alpha * A]); a = np.array([1 + alpha / A, -2 * np.cos(w0), 1 - alpha / A])
    z = np.exp(-1j * w)
    return np.abs((b[0] + b[1] * z + b[2] * z * z) / (a[0] + a[1] * z + a[2] * z * z))
def shelf_hi_r(f, f0, gain_db): return 1.0 + (10 ** (gain_db / 20.0) - 1.0) / (1.0 + (f0 / f) ** 2)

def filt(y, H, circular):
    """each channel of y through the magnitude response H(freqs) (zero phase); a loop circularly, else padded"""
    y2 = y if y.ndim == 2 else y[:, None]
    n = len(y2); m = n if circular else n + 8192
    Hm = H(fr(m)); out = np.zeros_like(y2)
    for c in range(y2.shape[1]):
        X = np.fft.rfft(y2[:, c], m); out[:, c] = np.fft.irfft(X * Hm, m)[:n]
    return out if y.ndim == 2 else out[:, 0]

def conv(y, ir, circular):
    """y (stereo) convolved with ir (stereo: one for each side); a loop circularly (the tail comes round), else cut at y's end"""
    n = len(y); m = n if circular else n + len(ir)
    out = np.zeros_like(y)
    for c in range(2):
        r = np.fft.irfft(np.fft.rfft(y[:, c], m) * np.fft.rfft(ir[:, c], m), m)
        out[:, c] = r[:n]
    return out

def tv(x, resp_at, block=2048):
    """mono x through a filter that changes as it goes: resp_at(u, freqs) the response at u (0..1 through x); overlap-add of
    half-overlapping Hann blocks (they add up to one)"""
    n = len(x); hop = block // 2; win = 0.5 - 0.5 * np.cos(2 * np.pi * np.arange(block) / block)
    pad = np.concatenate([np.zeros(hop), x, np.zeros(block + hop)]); out = np.zeros(len(pad)); f = fr(block)
    for i in range(0, len(pad) - block, hop):
        u = min(1.0, max(0.0, i / max(1, n)))   # (the block's middle, in x)
        out[i:i + block] += np.fft.irfft(np.fft.rfft(pad[i:i + block] * win) * resp_at(u, f), block)
    return out[hop:hop + n]

# ---------------- rooms ----------------
def metal_ir(rt=0.75):
    """inside a steel box: the walls' first echoes (2.4 m across, 2.6 high, 12 long), the steel's own ringing, a hard tail; stereo"""
    n = int(rt * SR); t = t_of(n); out = np.zeros((n, 2))
    for c in range(2):
        tail = band(RNG.standard_normal(n), 250, 6500); tail = tail / (np.std(tail) + 1e-9) * np.exp(-6.9 * t / rt)
        modes = np.zeros(n)
        for f, a, d in [(220, .5, .5), (347, .45, .42), (512, .4, .36), (733, .35, .3), (1022, .3, .24), (1490, .25, .18), (2270, .2, .12)]:
            modes += a * np.sin(2 * np.pi * f * (1 + 0.01 * c) * t + RNG.uniform(0, 6.28)) * np.exp(-t / d)
        h = 0.6 * tail + 0.4 * modes / (np.std(modes) + 1e-9) * np.exp(-t / 0.4)
        h *= np.minimum(1.0, t / 0.003)
        for d_ms, a in [(7.0, .8), (7.6 + c * 0.6, .7), (14.6, .5), (35.0 - c * 1.5, .45), (42.0, .35), (70.0 + c * 2, .25)]:
            h[int(d_ms * SR / 1000)] += a * 25 * np.std(h)
        out[:, c] = h / np.sqrt(np.sum(h ** 2))
    return out

def hall_ir(rt=2.4, dark=1800.0):
    """the yard at large: a long dark tail, for what is far off"""
    return np.stack([mm.room_ir(rt, dark), mm.room_ir(rt, dark)], axis=1)

# ---------------- drums and steel ----------------
def kick(vel=1.0):
    n = int(0.42 * SR); t = t_of(n)
    f = 44.0 + 118.0 * np.exp(-t / 0.032) + 40.0 * np.exp(-t / 0.005)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.28) * np.minimum(1.0, t / 0.0012)
    click = unit(band(RNG.standard_normal(n), 900, 2400)) * np.exp(-t / 0.004)
    return vel * unit(np.tanh(2.0 * (body + 0.22 * click)))

def snare(vel=1.0, length=0.14):
    """chopped like a slice of a break: cut short"""
    n = int(0.26 * SR); t = t_of(n)
    f1 = 188.0 * (1 + 0.3 * np.exp(-t / 0.008)); f2 = 335.0 * (1 + 0.2 * np.exp(-t / 0.008))
    tone = 0.6 * np.sin(2 * np.pi * np.cumsum(f1) / SR) * np.exp(-t / 0.05) + 0.3 * np.sin(2 * np.pi * np.cumsum(f2) / SR) * np.exp(-t / 0.03)
    nz = unit(band(RNG.standard_normal(n), 1300, 9500)) * np.exp(-t / 0.07)
    y = (tone + 0.95 * nz) * np.minimum(1.0, t / 0.0008) * np.clip((length - t) / 0.01, 0.0, 1.0)
    return vel * unit(np.tanh(1.5 * y))

HAT_F = [205.3, 304.4, 369.6, 522.7, 540.0, 800.0]
def hat(vel=1.0, open_=False):
    dur = 0.34 if open_ else 0.07; n = int(dur * SR); t = t_of(n)
    x = np.zeros(n)
    for f in HAT_F: x += np.sign(np.sin(2 * np.pi * f * 1.7 * t + RNG.uniform(0, 6.28)))
    x = band(x, 7200, 14500)
    return vel * unit(x * np.exp(-t / (0.1 if open_ else 0.016)) * np.minimum(1.0, t / 0.0006))

def pipe(f0, vel=1.0, ring=1.0):
    """a steel pipe struck: a bar's modes (1, 2.76, 5.40, 8.93, 13.3), a click"""
    n = int(1.4 * SR * ring); t = t_of(n); y = np.zeros(n)
    for r, a, tau in [(1.0, 1.0, 0.8), (2.756, 0.55, 0.42), (5.404, 0.33, 0.24), (8.933, 0.2, 0.13), (13.34, 0.1, 0.07)]:
        if f0 * r > SR * 0.45: continue
        y += a * np.sin(2 * np.pi * f0 * r * t + RNG.uniform(0, 6.28)) * np.exp(-t / (tau * ring))
    click = unit(band(RNG.standard_normal(n), 2500, 9000)) * np.exp(-t / 0.0018)
    return vel * unit(y * np.minimum(1.0, t / 0.0004) + 0.3 * click)

def slam(vel=1.0):
    """a container's steel door slammed: the boom, the box's low ringing, the bolts' rattle, a clang"""
    n = int(2.4 * SR); t = t_of(n)
    boom = np.sin(2 * np.pi * np.cumsum(36.0 + 64.0 * np.exp(-t / 0.05)) / SR) * np.exp(-t / 0.55)
    body = unit(band(RNG.standard_normal(n), 30, 320)) * np.exp(-t / 0.16)
    modes = np.zeros(n)
    for f, a, d in [(63, .6, 1.2), (97, .5, .95), (141, .4, .8), (188, .3, .6), (263, .25, .5), (377, .15, .35)]:
        modes += a * np.sin(2 * np.pi * f * t + RNG.uniform(0, 6.28)) * np.exp(-t / d)
    rattle = np.zeros(n); k = 0.004
    while k < 0.55:
        g = int(0.011 * SR); gr = band(RNG.standard_normal(g), 700, 4200) * np.hanning(g) * np.exp(-k / 0.16) * RNG.uniform(0.4, 1.0)
        rattle = mm.add(rattle, gr, int(k * SR))[:n]; k += RNG.uniform(0.016, 0.04)
    clang = pipe(1170.0, 1.0, 0.7)[:n]
    y = boom + 0.55 * body + 0.45 * modes / (np.max(np.abs(modes)) + 1e-9) + 0.4 * unit(rattle) + 0.22 * np.pad(clang, (0, n - len(clang)))
    y *= np.minimum(1.0, t / 0.0008)
    return vel * unit(np.tanh(1.4 * y))

def scrape(dur, f0=650.0, f1=2100.0, vel=1.0):
    """steel dragged over steel: noise in jerks (stick and slip, quickening), through resonances that climb, swelling"""
    n = int(dur * SR); t = t_of(n); u = t / dur
    ph = np.cumsum(14.0 + 46.0 * u ** 1.5) / SR
    jerk = np.clip(np.sin(2 * np.pi * ph), 0, None) ** 0.6 * (0.55 + 0.45 * mm.slow_noise(n, 40.0) ** 2)
    x = RNG.standard_normal(n) * jerk
    def resp(uu, f):
        fc = f0 * (f1 / f0) ** uu; h = 0.06
        for r, a in [(1.0, 1.0), (1.93, 0.6), (3.1, 0.35)]: h = h + a / (1.0 + ((f - fc * r) / (fc * r / 9.0)) ** 2)
        return h
    y = tv(x, resp) * (u ** 1.6) * np.clip((dur - t) / 0.03, 0.0, 1.0)
    return vel * unit(y)

def glitch_noise(dur):
    """a digital fault: bit-crushed noise in little bursts"""
    n = int(dur * SR); x = RNG.standard_normal(n); x = np.round(x * 3) / 3
    x = np.repeat(x[::7], 7)[:n]; gate = (np.floor(t_of(n) * 64) % 3 != 1).astype(float)
    return unit(band(x * gate, 900, 12000)) * np.exp(-t_of(n) / (dur * 0.7))

def heart(vel=1.0):
    """a heartbeat, close: lub and, 0.19 s on, dub"""
    n = int(0.6 * SR); t = t_of(n); y = np.zeros(n)
    for d, f0, a in [(0.0, 58.0, 1.0), (0.19, 70.0, 0.7)]:
        tt = np.clip(t - d, 0, None); on = (t >= d).astype(float)
        y += a * on * np.sin(2 * np.pi * np.cumsum((f0 + 30.0 * np.exp(-tt / 0.02)) * on) / SR) * np.exp(-tt / 0.09) * np.minimum(1.0, tt / 0.004)
    return vel * unit(y)

def tick(hi=True, vel=1.0):
    """a stopwatch's tick (above the guns' band) with a little body under it"""
    n = int(0.05 * SR); t = t_of(n)
    y = np.sin(2 * np.pi * (8200.0 if hi else 6900.0) * t) * np.exp(-t / 0.004) + 0.35 * np.sin(2 * np.pi * (1650.0 if hi else 1250.0) * t) * np.exp(-t / 0.007)
    return vel * unit(y * np.minimum(1.0, t / 0.0003))

# ---------------- pitched voices ----------------
def saw_bank(f, n, fc, detune=(0.0,), res=0.0, order=2, ph=None):
    """a band-limited sawtooth by its harmonics, each through a low-pass at fc (a number or an array over the note); res: a bump
    at fc (an analogue filter's resonance, linear amount)"""
    t = t_of(n); y = np.zeros(n); fc = np.broadcast_to(np.asarray(fc, dtype=float), (n,))
    for c in detune:
        fd = f * 2.0 ** (c / 1200.0); K = max(1, min(48, int(SR * 0.45 / fd))); p0 = RNG.uniform(0, 6.28) if ph is None else ph
        for k in range(1, K + 1):
            g = 1.0 / np.sqrt(1.0 + (k * fd / fc) ** (2 * order))
            if res > 0: g = g * (1.0 + res * np.exp(-(np.log(k * fd / fc) / 0.18) ** 2))
            y += g * np.sin(2 * np.pi * k * fd * t + k * p0) / k
    return y / len(detune)

def ost_note(f, vel=1.0):
    """the ostinato: a cold analogue pluck with a bowed edge (a staccato cello in a synthesiser)"""
    n = int(0.17 * SR); t = t_of(n)
    fc = 600.0 + 2300.0 * np.exp(-t / 0.045)
    y = saw_bank(f, n, fc, (-6.0, 6.0), res=0.8)
    bow = unit(band(RNG.standard_normal(n), 900, 3200)) * np.exp(-t / 0.006)
    amp = np.minimum(1.0, t / 0.003) * np.exp(-t / 0.065) * np.clip((0.12 - t) / 0.02, 0.0, 1.0)
    return vel * unit(y + 0.12 * bow) * amp

def arp_note(f, vel=1.0):
    """the arpeggio: a sharp sawtooth, high, a short decay"""
    n = int(0.13 * SR); t = t_of(n)
    y = saw_bank(f, n, 3200.0 + 6500.0 * np.exp(-t / 0.035), (-9.0, 9.0))
    return vel * unit(y) * np.minimum(1.0, t / 0.0015) * np.exp(-t / 0.042) * np.clip((0.12 - t) / 0.01, 0.0, 1.0)

def fm_bass(f, dur, vel=1.0):
    """FM, distorted: a bright snap that settles, the metal (a 3.5 ratio) only in the attack, a clean sine under it"""
    n = int((dur + 0.03) * SR); t = t_of(n)
    mod = np.sin(2 * np.pi * f * t) * (3.0 * np.exp(-t / 0.045) + 0.85) + np.sin(2 * np.pi * 3.5 * f * t) * 0.7 * np.exp(-t / 0.018)
    car = np.sin(2 * np.pi * f * t + mod)
    amp = np.minimum(1.0, t / 0.0015) * (0.6 + 0.4 * np.exp(-t / 0.07)) * np.clip((dur - t) / 0.015 + 1.0, 0.0, 1.0)
    return vel * (0.55 * np.tanh(2.6 * car) + 0.8 * np.sin(2 * np.pi * f * t)) * amp

def siren(f0, f1, dur, vel=1.0, hold=0.3, rise=0.6):
    """a siren winding up: holds, then climbs slowly from f0 to f1 (a smooth curve), a vibrato that grows; a square-ish saw"""
    n = int(dur * SR); t = t_of(n); u = t / dur
    s = np.clip((u - hold) / rise, 0.0, 1.0); s = s * s * (3 - 2 * s)
    vib = 1.0 + 0.009 * np.sin(2 * np.pi * 5.6 * t) * np.clip((t - 0.25) / 0.6, 0.0, 1.0)
    out = np.zeros((n, 2))
    for c, (det, p) in enumerate([(-7.0, -0.45), (7.0, 0.45)]):
        f = f0 * (f1 / f0) ** s * vib * 2.0 ** (det / 1200.0)
        phase = 2 * np.pi * np.cumsum(f) / SR; y = np.zeros(n)
        for k in range(1, 14):
            if f1 * k > SR * 0.42: break
            y += (1.0 if k % 2 else 0.45) * np.sin(k * phase) / k * (1.0 / np.sqrt(1.0 + (k * f0 / 3400.0) ** 4))
        out += pan(y, p)
    amp = np.minimum(1.0, t / 0.22) * np.clip((dur - t) / 0.12, 0.0, 1.0)
    return vel * out / (np.max(np.abs(out)) + 1e-12) * amp[:, None]

# ---------------- the music ----------------
ROOTS = ['E'] * 8 + ['C', 'C', 'D', 'D', 'Bb', 'Bb', 'B', 'B']           # a chord a bar
BASS_ROOT = {'E': 'E1', 'C': 'C2', 'D': 'D2', 'Bb': 'Bb1', 'B': 'B1'}
OST_ROOT = {'E': 'E3', 'C': 'C3', 'D': 'D3', 'Bb': 'Bb2', 'B': 'B2'}
CHORD = {'E': ('E5', 3, 13), 'C': ('C5', 4, 11), 'D': ('D5', 4, 13), 'Bb': ('Bb4', 4, 11), 'B': ('B4', 4, 13)}   # root, third, the clash (a minor 2nd against a chord note)
# the bass's riff, two bars of sixteenths: semitones over the chord's root (None: a rest; the kicks' sixteenths left to the kick)
RIFF = [[None, 0, 12, 0, None, 0, 3, 0, None, 0, 12, 0, None, 10, 7, 5],
        [None, 0, 12, 0, None, 0, 3, 5, None, 7, 0, 12, None, 1, 0, None]]
OST = [0, 0, 7, 0, 1, 0, 7, 0, 3, 0, 7, 0, 1, 0, 10, 7]                  # the ostinato's bar: a pedal with its neighbours (the ♭2 too)
def third(r, x): return x + (1 if (x == 3 and r != 'E') else 0)            # (the minor third, a major one over the major chords)

# the mix: each part's level as it goes into its stem
MIX = {'kick': 1.0, 'snare': 0.65, 'hat': 0.39, 'steel': 0.45,         # the beat (set by their A-weighted loudness: the snare a little over
       'bass': 0.7,                                                    # the kick, the hats 7 dB under, the steel's blows between them)
       'ost': 0.35, 'arp': 0.21, 'lead': 0.06,                         # the synths (the lead, a held square-saw, 2 dB under the kick)
       'drone': 0.30, 'wind': 0.045, 'far': 0.22,                      # the air
       'tick': 1.0}                                                    # the breakdown's ticks (a little over the air)                                                    # the breakdown's ticks

def kicks_main():
    ks = [(b, s) for b in range(MAIN_BARS) for s in (0, 4, 8, 12)]
    ks += [(3, 14), (11, 14), (15, 10), (15, 14)]
    return ks

def beat_parts():
    K = Track(MAIN_N, True); S = Track(MAIN_N, True); H = Track(MAIN_N, True); M = Track(MAIN_N, True); G = Track(MAIN_N, True)   # M: what goes through the steel box
    for b, s in kicks_main(): K.put(kick(1.0 if s % 4 == 0 else 0.75), at(b, s))
    for b in range(MAIN_BARS):
        A = b % 2 == 0
        sn = [(4, 1.0), (7, .3), (10, .42), (12, 1.0), (15, .35)] if A else [(4, 1.0), (6, .3), (9, .5), (12, 1.0), (13, .3), (14, .45)]
        if b in (3, 11): sn = [(4, 1.0), (7, .3), (10, .42), (12, .8)] + [(12 + i * 0.5, .3 + .07 * i) for i in range(1, 4)]   # a roll into the glitch
        if b in (7, 15): sn = [(4, 1.0), (6, .3), (8, .6), (9, .5), (10, .65), (11, .75), (12, 1.0)]
        for s, v in sn: S.put(snare(v, 0.14 if v > 0.6 else 0.07), at(b, s), 0.05)
        for s in range(16):
            v = 0.9 if s % 4 == 2 else (0.45 if s % 2 else 0.62)
            if s == 14 and not A: H.put(hat(0.9, True), at(b, s), 0.25); continue
            H.put(hat(v), at(b, s), 0.25 if s % 2 else 0.15)
        if b % 4 == 0:   # the hats stutter in thirty-seconds
            for s in (7, 15): H.put(hat(0.55), at(b, s + 0.5), 0.3)
        M.put(pipe(523.0, 0.3), at(b, 6), -0.35)
        M.put(pipe(694.0, 0.22), at(b, 14 if A else 11), 0.4)
    for b, v in [(0, 1.0), (8, 0.9)]: M.put(slam(0.85 * v), at(b, 0))
    for b in (4, 12): M.put(0.55 * pipe(176.0, 1.0, 1.4), at(b, 0), -0.1)   # (a lighter blow at the other phrases' starts)
    for b in (3, 11, 15): M.put(scrape(SPB * 2, vel=0.22), at(b, 8), 0.2)
    for b in (3, 11): G.put(glitch_noise(SPB / 2) * 0.12, at(b, 14), -0.2)
    return {'kick': K.y, 'snare': S.y, 'hat': H.y, 'steel': conv(M.y, metal_ir(), True) * 0.55 + M.y + G.y}

def beat_main():
    P = beat_parts(); return sum(MIX[k] * P[k] for k in P)

def bass_main():
    T = Track(MAIN_N, True)
    for b in range(MAIN_BARS):
        r = ROOTS[b]; base = midi(BASS_ROOT[r]); riff = RIFF[b % 2]
        for s, x in enumerate(riff):
            if x is None: continue
            nxt = riff[s + 1] if s + 1 < 16 else None
            dur = SPB / 4 * (0.95 if nxt is not None else 0.7)
            T.put(fm_bass(hz(base + third(r, x)), dur, 0.95 if s % 2 else 0.8), at(b, s))
    return T.y

def synth_parts():
    O = Track(MAIN_N, True); A = Track(MAIN_N, True); L = Track(MAIN_N, True)
    for b in range(MAIN_BARS):
        r = ROOTS[b]; ob = midi(OST_ROOT[r]); root, th, clash = CHORD[r]; ar = midi(root)
        for s, x in enumerate(OST):
            v = 0.95 if s % 4 == 2 else (0.75 if s == 0 else 0.62)
            O.put(ost_note(hz(ob + third(r, x)), v), at(b, s), -0.3)
        cyc = [0, th, 7, 12, clash, 12, 7, th]
        for s in range(16):
            A.put(arp_note(hz(ar + cyc[s % 8]), 0.9 if s % 4 == 0 else 0.7), at(b, s), -0.55 if s % 2 == 0 else 0.55)
    for b, (a, z) in zip(range(8, 16, 2), [('G5', 'A5'), ('A5', 'B5'), ('Bb5', 'C6'), ('B5', 'D#6')]):
        L.put(siren(hz(midi(a)), hz(midi(z)), 2 * NBAR / SR - 0.03, 1.0, hold=0.22, rise=0.66), at(b, 0))
    # the arpeggio's echo: dotted eighths, side to side, darker each time
    ech = np.zeros_like(A.y); y = A.y.copy()
    for i in range(1, 4):
        y = filt(np.roll(y[:, ::-1], 3 * NSTEP, axis=0), lambda f: lp_r(f, 5200.0, 1), True); ech += (0.38 ** i) * y
    return {'ost': O.y, 'arp': A.y + 0.6 * ech, 'lead': L.y}

def synth_main():
    P = synth_parts(); return sum(MIX[k] * P[k] for k in P)

def drone(roots, n_bars, n, circular, lvl=1.0, swell=None):
    """the sub under it all: a sine on each bar's root (the bass's octave), gliding between them; a breath of its octave"""
    f = np.zeros(n)
    for b in range(n_bars): f[at(b):at(b + 1)] = hz(midi(BASS_ROOT[roots[b]]))
    k = int(0.06 * SR); f = np.convolve(np.concatenate([f[-k:] if circular else np.full(k, f[0]), f]), np.ones(k) / k, 'valid')[:n]
    ph = 2 * np.pi * np.cumsum(f) / SR
    if circular: ph = ph * (np.round(ph[-1] / (2 * np.pi)) * 2 * np.pi / ph[-1])   # (a whole number of turns: it meets itself at the loop)
    y = np.sin(ph) + 0.18 * np.sin(2 * ph) + 0.05 * np.sin(3 * ph)
    lfo = 0.85 + 0.15 * np.sin(2 * np.pi * np.arange(n) / n * (n / NBAR / 4))
    return lvl * y * lfo * (swell if swell is not None else 1.0)

def wind(n, circular):
    """the yard's wind: dark noise, rising and falling; a loop's runs on past its end and that is laid over its start (seamless)"""
    k = int(0.5 * SR) if circular else 0
    out = np.zeros((n, 2))
    for c in range(2):
        x = band(RNG.standard_normal(n + k + 4096), 60, 520)[:n + k]
        g = 0.6 + 0.4 * mm.slow_noise(n + k, 0.25)
        x = x / (np.std(x) + 1e-9) * g
        if circular:
            w = np.linspace(0.0, 1.0, k); x[:k] = x[:k] * w + x[n:n + k] * (1.0 - w)
        out[:, c] = x[:n]
    return out

def air_parts():
    far = Track(MAIN_N, True)
    for b, s, f0, p in [(2, 6, 610.0, -0.7), (6, 11, 455.0, 0.6), (10, 3, 720.0, -0.4), (13, 9, 520.0, 0.75)]:
        far.put(pipe(f0, 1.0, 0.9), at(b, s), p)
    return {'drone': pan(drone(ROOTS, MAIN_BARS, MAIN_N, True), 0.0), 'wind': wind(MAIN_N, True), 'far': filt(conv(far.y, hall_ir(), True), lambda f: lp_r(f, 1600.0, 2), True)}

def air_main():
    P = air_parts(); return sum(MIX[k] * P[k] for k in P)

def tick_main():
    T = Track(MAIN_N, True)
    for b in range(MAIN_BARS):
        for s in range(16): T.put(tick(s % 2 == 0, 0.5 if s % 4 == 0 else (0.32 if s % 2 == 0 else 0.22)), at(b, s), 0.2 if s % 2 else -0.2)
        T.put(heart(0.5), at(b, 0))
    return T.y * MIX['tick']

def sidechain(n, kicks, circular, depth=0.62, rel=0.11):
    """a gain that dips at each kick and comes back (the music breathing with it)"""
    g = np.ones(n); L = int(0.45 * SR); t = t_of(L); dip = depth * np.minimum(1.0, t / 0.004) * np.exp(-t / rel)
    for p in kicks:
        if circular:
            idx = (p + np.arange(L)) % n; g[idx] = np.minimum(g[idx], 1.0 - dip)
        else:
            k = min(L, n - p)
            if k > 0: g[p:p + k] = np.minimum(g[p:p + k], 1.0 - dip[:k])
    return g

# ---------------- the edits: glitches and tape stops ----------------
def tape_stop(y, s, L):
    """the tape slows to a stop over L samples from s (the pitch falls with it)"""
    src = y.copy(); u = np.arange(L) / L; pos = s + np.cumsum((1.0 - u) ** 1.7)
    for c in range(2): y[s:s + L, c] = np.interp(pos, np.arange(len(src)), src[:, c])
    y[s:s + L] *= np.clip((L - np.arange(L)) / (0.02 * SR), 0.0, 1.0)[:, None]

def glitch(y, s, L):
    """the last L samples from s: its first quarter said again four times, the last two bit-crushed"""
    q = L // 4; piece = y[s:s + q].copy(); fade = np.minimum(1.0, np.minimum(np.arange(q), q - 1 - np.arange(q)) / (0.0015 * SR))[:, None]
    for i in range(4):
        z = piece * fade
        if i >= 2: z = np.repeat(np.round(z[::6] * 12) / 12, 6, axis=0)[:q]
        y[s + i * q:s + (i + 1) * q] = z * (1.0 - 0.12 * i)

EDITS = [('glitch', 3), ('tape', 7), ('glitch', 11), ('tape', 15)]
def edit(y):
    for k, b in EDITS:
        if k == 'glitch': glitch(y, at(b, 14), 2 * NSTEP)
        else: tape_stop(y, at(b, 12), 4 * NSTEP)
    return y

# ---------------- the opening: the calm before them, then the ring closing ----------------
def opening():
    n = OPEN_N; I = INTRO_BARS
    beat = Track(n, False); M = Track(n, False); far = Track(n, False); bass = Track(n, False); air = Track(n, False)
    o_in = np.zeros(n); a_in = np.zeros((n, 2)); siren_t = Track(n, False)
    # the air: the yard's wind and the sub coming up, a heart beating closer and closer
    sw = np.clip(t_of(n) / 4.0, 0.0, 1.0) * (1.0 + 0.6 * np.clip((t_of(n) - 24.0) / 6.0, 0.0, 1.0))
    air.y += pan(drone(['E'] * OPEN_BARS, OPEN_BARS, n, False, 1.0, sw), 0.0) * MIX['drone']
    air.y += wind(n, False) * MIX['wind'] * 1.4 * np.clip(t_of(n) / 3.0, 0.0, 1.0)[:, None]
    for b in range(1, 14):
        for s in (0, 8):
            v = 0.35 + 0.45 * min(1.0, b / 9.0) - (0.25 * (b - 11) if b > 11 else 0.0)
            air.put(heart(0.55 * v), at(b, s))
    # far off: doors slamming, pipes ringing, somewhere in the maze
    for b, s, v, p in [(0, 0, 1.0, 0.0), (3, 8, 0.7, -0.6), (5, 4, 0.6, 0.55), (7, 10, 0.75, -0.3), (9, 0, 0.9, 0.4)]: far.put(slam(v), at(b, s), p)
    for i, nt in enumerate(['E5', 'B4', 'G4', 'F5', 'E4', 'D5', 'B4', 'F5', 'E5']):   # (pipes that ring in the key, the ♭2 among them)
        b = 1 + i * 0.95 + RNG.uniform(0, 0.35); far.put(pipe(hz(midi(nt)), RNG.uniform(0.45, 0.9), 0.9), at(b), RNG.uniform(-0.8, 0.8))
    far_y = filt(conv(far.y, hall_ir(), False), lambda f: lp_r(f, 1400.0, 2), False) * 0.5 + filt(far.y, lambda f: lp_r(f, 900.0, 2), False) * 0.25
    M.put(scrape(2 * NBAR / SR, 500.0, 2400.0, 0.3), at(I - 2), 0.0)
    # the ostinato, footsteps coming nearer: from bar 6 behind a closed filter, which opens through the build
    for b in range(6, OPEN_BARS):
        for s, x in enumerate(OST):
            v = 0.95 if s % 4 == 2 else (0.75 if s == 0 else 0.62)
            o_in = mm.add(o_in, ost_note(hz(midi('E3') + x), v), at(b, s))[:n]
    def o_resp(u, f):
        tt = u * n / SR; ub = np.clip((tt - I * 1.5) / (OPEN_BARS * 1.5 - I * 1.5), 0.0, 1.0)
        return lp_r(f, 330.0 * (7000.0 / 330.0) ** (ub ** 1.3), 2)
    o_y = tv(o_in, o_resp) * np.clip((t_of(n) - 9.0) / 4.0, 0.0, 1.0) * (0.55 + 0.45 * np.clip((t_of(n) - 15.0) / 15.0, 0.0, 1.0))
    # the arpeggio from bar 12, through a high-pass that opens (thin and far, then whole)
    ar = Track(n, False)
    for b in range(I + 2, OPEN_BARS):
        cyc = [0, 3, 7, 12, 13, 12, 7, 3]
        for s in range(16):
            if b == OPEN_BARS - 1 and s >= 12: break
            ar.put(arp_note(hz(midi('E5') + cyc[s % 8]), 0.9 if s % 4 == 0 else 0.7), at(b, s), -0.55 if s % 2 == 0 else 0.55)
    def a_resp(u, f):
        tt = u * n / SR; ub = np.clip((tt - (I + 2) * 1.5) / ((OPEN_BARS - I - 2) * 1.5), 0.0, 1.0)
        return hp_r(f, 3600.0 * (130.0 / 3600.0) ** ub, 2)
    a_y = np.stack([tv(ar.y[:, c], a_resp) for c in range(2)], axis=1) * (0.35 + 0.65 * np.clip((t_of(n) - 18.0) / 12.0, 0.0, 1.0))[:, None]
    # the drum roll quickening: backbeats, eighths, sixteenths, thirty-seconds; the kick from bar 14; a breath held on the last beat
    roll = []
    for b in range(I, OPEN_BARS):
        k = b - I
        if k < 2: steps = [4, 12]
        elif k < 4: steps = list(range(0, 16, 2))
        elif k < 8: steps = list(range(16))
        else: steps = [i * 0.5 for i in range(32)]
        for s in steps:
            if b == OPEN_BARS - 1 and s >= 12: continue
            roll.append((b + s / 16.0, 0.3 + 0.7 * ((b - I) * 16 + s) / ((OPEN_BARS - I) * 16)))
    for pos, v in roll: beat.put(snare(MIX['snare'] * 0.8 * v, 0.06 + 0.05 * v), at(pos), 0.05)
    kk = []
    for b in range(I + 4, OPEN_BARS):
        for s in ((0, 8) if b < I + 8 else (0, 4, 8, 12)):
            if b == OPEN_BARS - 1 and s >= 12: continue
            beat.put(kick(0.9 * MIX['kick']), at(b, s)); kk.append(at(b, s))
    for b in range(I + 4, OPEN_BARS):
        for s in range(16):
            if b == OPEN_BARS - 1 and s >= 12: continue
            beat.put(hat(MIX['hat'] * (0.4 + 0.6 * (b - I - 4) / 6.0) * (0.9 if s % 4 == 2 else 0.55)), at(b, s), 0.2)
    for b in range(I + 6, OPEN_BARS):   # the bass: eighths on E, pumping, getting there
        for s in range(0, 16, 2):
            if b == OPEN_BARS - 1 and s >= 12: continue
            bass.put(fm_bass(hz(midi('E1') + (12 if s % 4 == 2 else 0)), SPB / 2 * 0.8, 0.5 + 0.4 * (b - I - 6) / 4.0), at(b, s))
    siren_t.put(siren(hz(midi('E5')), hz(midi('B5')), 3.5 * NBAR / SR, 1.0, hold=0.1, rise=0.85), at(I + 6))
    # the rush of air up to the last beat, and a slammed door played backwards into the downbeat
    rn = at(2); ri = RNG.standard_normal(rn)
    ris = tv(ri, lambda u, f: hp_r(f, 400.0 * 20.0 ** u, 2) * lp_r(f, 1500.0 + 9000.0 * u, 1)) * np.linspace(0, 1, rn) ** 2
    M.put(unit(ris) * 0.18 * np.clip((rn - np.arange(rn)) / (NSTEP * 4), 0.0, 1.0), at(OPEN_BARS - 2), 0.0)
    rev = slam(1.0)[::-1]; rev = rev[-NSTEP * 4:] * np.linspace(0, 1, NSTEP * 4) ** 2
    M.put(rev * 0.5, at(OPEN_BARS - 1, 12), 0.0)
    sc = sidechain(n, kk, False)
    y = beat.y + conv(M.y, metal_ir(), False) * 0.5 + M.y + far_y
    y += (MIX['bass'] * bass.y + pan(o_y * MIX['ost'], -0.3) + MIX['arp'] * a_y + MIX['lead'] * siren_t.y) * sc[:, None]
    return y + air.y

# ---------------- mixing ----------------
def finish(y, circular):
    """the guns' room left: 2-6 kHz about 5 dB down; a touch of air above 9 kHz"""
    return filt(y, lambda f: peak_r(f, 3500.0, -5.0, 0.8) * shelf_hi_r(f, 9500.0, 2.0) * hp_r(f, 22.0, 2), circular)

def stems():
    kicks = [at(b, s) for b, s in kicks_main()]
    sc = sidechain(MAIN_N, kicks, True)[:, None]
    S = {}
    S['beat'] = edit(finish(beat_main(), True))
    S['beat'][:int(0.003 * SR)] *= np.linspace(0.0, 1.0, int(0.003 * SR))[:, None]   # (the tails come round to the start, but the tape stopped: no click)
    S['bass'] = edit(finish(filt(bass_main(), lambda f: lp_r(f, 2600.0, 2), True) * sc, True))
    S['synth'] = edit(finish(filt(synth_main(), lambda f: hp_r(f, 140.0, 2), True) * sc, True))
    S['air'] = finish(air_main(), True)
    S['tick'] = finish(tick_main(), True)
    return S

def write2(name, y, loop_len=None, out=None):
    out = out or mm.OUT; os.makedirs(mm.TMP, exist_ok=True); os.makedirs(out, exist_ok=True)
    if loop_len is not None: assert len(y) == loop_len, (name, len(y), loop_len)
    pcm = np.clip(np.round(y * 32767.0), -32768, 32767).astype('<i2')
    wav = os.path.join(mm.TMP, name + '.wav')
    with wave.open(wav, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    ogg = os.path.join(out, name + '.ogg')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '3', '-page_duration', '100000', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', ogg], check=True)
    print('%-8s %6.2f s  peak %.2f  rms %6.1f dBFS  %6.1f KB' % (name, len(y) / SR, np.max(np.abs(y)), 20 * np.log10(np.sqrt(np.mean(y ** 2)) + 1e-12), os.path.getsize(ogg) / 1024.0))

def build():
    S = stems(); op = finish(opening(), False)
    full = S['beat'] + S['bass'] + S['synth'] + S['air']
    g = 0.89 / max(np.max(np.abs(full)), np.max(np.abs(S['air'] + S['tick'])))
    if np.max(np.abs(op)) * g > 0.95: print('(the opening, %.2f at that level, is brought to 0.95)' % (np.max(np.abs(op)) * g))
    go = min(g, 0.95 / np.max(np.abs(op)))
    S = {k: v * g for k, v in S.items()}
    return S, op * go

def levels(k):
    """a stem's level along the song: none in the opening, then by the body's parts (PART_MIX), each change made from EDGE before
    its bar line over RAMP, as the game made them"""
    lv = np.zeros(SONG_N); last = 0.0; held = 0; pos = OPEN_N
    for kind, bars in BODY:
        v = 1.0 if k in PART_MIX[kind] else 0.0; a = pos - EDGE; b = a + RAMP
        lv[held:a] = last; lv[a:b] = last + (v - last) * (np.arange(1, b - a + 1) / (b - a)); last = v; held = b; pos += bars * NBAR
    lv[held:] = last
    return lv

def song(S, op):
    """the theme as one song: the opening, then the body (BODY), the loop's stems where they are in their 24 s (round and round)
    at each part's levels. Where the game goes round (from the end back to OPEN_N) the stems meet themselves: seamless"""
    y = np.zeros((SONG_N, 2)); y[:OPEN_N] += op
    i0 = OPEN_N - EDGE; j = (np.arange(i0, SONG_N) - OPEN_N) % MAIN_N   # (the stems from 50 ms before the body: the first change)
    for k in S: y[i0:] += S[k][j] * levels(k)[i0:, None]
    return y

def main():
    S, op = build()
    y = song(S, op)
    write2('y_song', y, SONG_N)
    seam = np.max(np.abs(y[OPEN_N] - y[-1])); step = np.percentile(np.max(np.abs(np.diff(y[OPEN_N:], axis=0)), axis=1), 99.9)
    print('the song: %.0f s (the opening %.0f s once, then %d bars round and round), peak %.2f; where it goes round the step is %.4f (99.9%% of its steps are under %.4f)'
          % (SONG_N / SR, OPEN_N / SR, BODY_BARS, np.max(np.abs(y)), seam, step))
    return y

# ---------------- a listen: the song, and its body once more (to hear where it goes round) ----------------
def preview(path):
    y = main(); y = np.concatenate([y, y[OPEN_N:]])
    k = int(4.0 * SR); y[-k:] *= np.linspace(1, 0, k)[:, None]
    tmp = os.path.join(mm.TMP, 'yard_preview.wav'); os.makedirs(mm.TMP, exist_ok=True)
    pcm = np.clip(np.round(y * 32767.0), -32768, 32767).astype('<i2')
    with wave.open(tmp, 'wb') as wv: wv.setnchannels(2); wv.setsampwidth(2); wv.setframerate(SR); wv.writeframes(pcm.tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-ar', '44100', '-c:a', 'libmp3lame', '-q:a', '2', path], check=True)
    print('preview', path, '%.1f s' % (len(y) / SR))

if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == '--preview': preview(sys.argv[2])
    else: main()
