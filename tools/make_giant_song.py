#!/usr/bin/env python3
"""스테이지 5-2의 보스전 곡 "전격"(godot/music/g_song.ogg)을 만듭니다 ((다음 버전)). 필요한 것: python3, numpy, scipy, ffmpeg(libvorbis).
이 게임을 위해 새로 지은 곡입니다. 컷씬의 짧은 곡 셋(make_giant_sounds.py)과 같은 악기, 같은 네 음(레·파·미♭·라♭)으로 씁니다.
  126 BPM 4/4, 라 단조에 가까운 어두운 화음(Dm - Fm - E♭ - A♭: 단3도씩 건너뛰어 끝내 편안해지지 않습니다), 40마디(76.2초)가 끊김 없이 돕니다
   1~4   낮은 현이 16분음표로 달리고(셋·셋·둘의 셈여림), 큰북이 걸음처럼 옵니다
   5~12  낮은 금관이 거인의 네 음을 한 마디에 하나씩 붑니다
  13~20  합창이 화음을 깔고, 위에서 호른이 셋·셋·둘로 답합니다
  21~24  숨 고르기: 북이 반으로 느려지고 합창은 낮은 소리만, 떨리는 현이 부풀어 오릅니다
  25~32  가장 큰 곳: 네 음이 두 배로 빨라지고 큰북이 네 박을 다 칩니다
  33~40  금관이 짧게 끊어 치며 물러나고, 마지막 마디의 북이 다시 1마디로 밀어 넣습니다
2~6 kHz는 3 dB쯤 비워 둡니다(총소리와 예고 소리의 자리). 스테레오. 난수는 이 스크립트 자신의 것(씨앗 고정)이라 몇 번을 돌려도 같습니다.
  python3 tools/make_giant_song.py                 (godot/music/g_song.ogg, 1분쯤)
  python3 tools/make_giant_song.py --wav a.wav     (들어 보기: 곡 전체와, 되돌아가는 곳을 들으라고 앞 8마디를 한 번 더)"""
import os, subprocess, sys, wave
import numpy as np
from scipy import signal
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_music as mm
import make_realm_music as rm
from make_realm_music import v_bass, v_brass, v_choir, v_bigdrum, v_tom, v_clank, v_shaker

SR = mm.SR; BPM = 126.0; BEAT = 60.0 / BPM; BAR = 4 * BEAT; BARS = 40; N = int(round(BARS * BAR * SR)); TAIL = 3 * SR
mm.RNG = np.random.default_rng(6601); rm.RNG = np.random.default_rng(6602); R = np.random.default_rng(6603)
hz = lambda m: mm.hz(m); M = mm.midi
TR = {k: np.zeros(N + TAIL) for k in ('bass', 'brass', 'horn', 'choir', 'shiver', 'drum', 'tom', 'iron')}   # (each on a line of its own: its own place, its own loudness)
def put(k, at, y, g=1.0):
    """from `at` seconds on; what would begin before the first bar comes round at the end"""
    i = int(round(at * SR)); i = i + N if i < 0 else i; m = min(len(y), N + TAIL - i); TR[k][i:i + m] += g * y[:m]
_kept = {}
def one_of(key, make, kinds=3):
    """the same note played again: one of a few takes of it, never the same twice running"""
    L = _kept.setdefault(key, [[], -1])
    if len(L[0]) < kinds: L[0].append(make()); L[1] = len(L[0]) - 1
    else: L[1] = (L[1] + int(R.integers(1, kinds))) % kinds
    return L[0][L[1]]
def b(bar, beat=0.0): return (bar - 1) * BAR + beat * BEAT + R.uniform(-0.004, 0.004)   # (hands, not a machine)

# the chords, a bar each, as steps over D: root, and its three notes
CH = {'Dm': (0, (0, 3, 7)), 'Fm': (3, (3, 6, 10)), 'Eb': (1, (1, 5, 8)), 'Ab': (-6, (-6, -2, 1)), 'Bb': (-4, (-4, 0, 3)), 'Gm': (-7, (-7, -4, 0)), 'A': (-5, (-5, -1, 2))}
PLAN = ['Dm'] * 4 + ['Dm', 'Fm', 'Eb', 'Ab', 'Dm', 'Fm', 'Eb', 'Dm'] + ['Dm', 'Fm', 'Eb', 'Ab', 'Dm', 'Bb', 'Gm', 'A'] + ['Dm', 'Dm', 'Bb', 'A'] + ['Dm Fm', 'Eb Ab', 'Dm Fm', 'Gm A'] * 2 + ['Dm', 'Dm', 'Eb', 'Eb', 'Dm', 'Dm', 'Gm', 'A']
def chord(bar, half): c = PLAN[bar - 1].split(); return CH[c[half] if len(c) > 1 else c[0]]

def strings():
    """the low strings, sixteenths, three and three and two"""
    pat = [0, 0, 12, 0, 0, 13, 0, 0, 15, 0, 0, 13, 0, 0, 6, 7]
    for bar in range(1, 41):
        quiet = 21 <= bar <= 24; g = {1: 0.62, 2: 0.70, 3: 0.78, 4: 0.86}.get(bar, 1.0 if bar < 21 or bar > 24 else 0.0); g = 1.08 if 25 <= bar <= 32 else g
        for i in range(16):
            root = chord(bar, i // 8)[0]; root = root + 12 if root < -4 else root
            if quiet:
                if i % 8 == 0: put('bass', b(bar, i / 4), one_of(('long', root), lambda: v_bass(hz(M('D2') + root), 2 * BEAT * 0.94, 0.8, 0.10, 0.14, 0.2, 0.8)), 0.85)
                continue
            m = M('D2') + root + pat[i]; acc = i % 8 in (0, 3, 6); put('bass', b(bar, i / 4), one_of((m, acc), lambda: v_bass(hz(m), BEAT / 4 * (0.70 if acc else 0.55), 1.0 if acc else 0.62, 0.008, 0.05, 0.45, 0.8)), g)
def brass():
    low = M('D2')
    for i, (bar, st) in enumerate([(5, 0), (6, 3), (7, 1), (8, -6), (9, 0), (10, 3), (11, 1), (12, 0)]):   # his four notes, a bar to each
        for o, g in ((0, 0.9), (12, 1.0)): put('brass', b(bar), v_brass(hz(low + st + (12 if st < -4 else 0) + o), BAR * 0.90, 0.86, 4), g)
    for bar in range(13, 21):   # and under the choir, chords
        rt, tr = chord(bar, 0)
        for s in (rt + (12 if rt < -4 else 0), tr[2] + 12): put('brass', b(bar), v_brass(hz(low + s), BAR * 0.86, 0.72, 4), 0.72)
    line = [('D4', 'D4', 'Eb4'), ('F4', 'F4', 'Ab4'), ('G4', 'G4', 'F4'), ('Eb4', 'Eb4', 'C4'), ('D4', 'F4', 'A4'), ('Bb4', 'Bb4', 'A4'), ('G4', 'A4', 'Bb4'), ('A4', 'A4', 'C#5')]   # the horns answer: three, three, two
    for i, w in enumerate(line):
        for (beat, d), n in zip(((0, 1.5), (1.5, 1.5), (3, 1.0)), w): put('horn', b(13 + i, beat), v_brass(hz(M(n)), d * BEAT * 0.86, 0.80, 3), 0.95)
    for k in range(2):   # the height of it: twice as fast, in chords
        for i, (c, n) in enumerate([('Dm', 'D3'), ('Fm', 'F3'), ('Eb', 'Eb3'), ('Ab', 'Ab3'), ('Dm', 'A3'), ('Fm', 'Ab3'), ('Gm', 'G3'), ('A', 'E3')]):
            at = (25 + 4 * k + i // 2, 2 * (i % 2)); rt, tr = CH[c]
            for m, g in [(M('D2') + rt + (12 if rt < -4 else 0), 0.95), (M(n), 1.0), (M('D3') + tr[1] + (12 if tr[1] < 0 else 0), 0.6), (M('D3') + tr[2] + (12 if tr[2] < 0 else 0), 0.6)]: put('brass', b(*at), v_brass(hz(m), 2 * BEAT * 0.86, 0.96, 4), 0.72 * g)
    high = [('D5', 1.5), ('C5', 0.5), ('Ab4', 1.5), ('F4', 0.5), ('G4', 1.5), ('Bb4', 0.5), ('Ab4', 1.5), ('C5', 0.5), ('D5', 1.0), ('F5', 1.0), ('Eb5', 1.0), ('C5', 1.0), ('Bb4', 1.0), ('A4', 1.0), ('C#5', 2.0)]
    for k in range(2):
        at = 0.0
        for n, d in high: put('horn', b(25 + 4 * k, at), v_brass(hz(M(n) - (12 if k == 0 else 0)), d * BEAT * 0.88, 0.92, 4), 0.85); at += d
    for bar in range(33, 41):   # and drawing off: short, three and three and two
        rt, tr = chord(bar, 0); hits = (0, 1.5, 3) if bar % 2 else (0, 0.75, 1.5, 3, 3.5)
        for h in hits:
            for s in (rt + (12 if rt < -4 else 0), tr[2] + (12 if tr[2] < 0 else 0)): put('brass', b(bar, h), one_of(('stab', s), lambda: v_brass(hz(low + s), BEAT * 0.36, 0.95, 4)), 0.80)
def voices():
    for bar in range(13, 33):
        if bar in (21, 22, 23, 24):   # the men alone, low
            for s in chord(bar, 0)[1][::2]: put('choir', b(bar), v_choir(hz(M('D3') + s + (12 if s < -4 else 0)), BAR * 0.97, 0.75, True, 5), 0.95)
            continue
        two = len(PLAN[bar - 1].split()) > 1
        for h in range(2 if two else 1):
            rt, tr = chord(bar, h); d = (2 if two else 4) * BEAT * 0.96; g = 1.0 if bar >= 25 else 0.80
            for s in (tr[0], tr[2]): put('choir', b(bar, 2 * h), v_choir(hz(M('D3') + s + (12 if s < -4 else 0)), d, 0.9, True, 5), 0.80 * g)
            for s in (tr[1], tr[0] + 12) + ((tr[2] + 12,) if bar >= 25 else ()): put('choir', b(bar, 2 * h), v_choir(hz(M('D4') + s + (12 if s < -4 else 0)), d, 0.9, False, 5), 0.62 * g)
def shiver(at, dur, names, v0, v1, g=1.0):
    """strings trembling under the bow, from v0 to v1"""
    for s in names.split():
        for det in (0.997, 1.004): y = v_bass(hz(M(s)) * det, dur, 1.0, 0.25, 0.3, 0.0, 0.62); t = np.arange(len(y)) / SR; r = R.uniform(11.2, 13.0); put('shiver', at, y * np.interp(t, [0, dur], [v0, v1]) * (0.55 + 0.45 * np.abs(np.sin(np.pi * r * t + R.uniform(0, 3)))), g)
def drums():
    deep = lambda v: one_of(('deep', v), lambda: v_bigdrum(v, 46.0, tau=0.46)); high = lambda v: one_of(('high', v), lambda: v_bigdrum(v, 60.0, tau=0.30)); tom = lambda v: one_of(('tom', v), lambda: v_tom(v)); iron = lambda v: one_of(('iron', v), lambda: v_clank(v, 540.0)); shake = lambda v: one_of(('sh', v), lambda: v_shaker(v), 5)
    for bar in range(1, 41):
        loud = 25 <= bar <= 32
        if 21 <= bar <= 24:
            put('drum', b(bar), deep(1.0), 0.95); put('drum', b(bar, 2.5), deep(0.6), 0.75)
            for k in range(3): put('tom', b(bar, 3 + k / 3), tom(0.35), 0.5 + 0.12 * (bar - 21))
            continue
        for h, v in ([(0, 1.0), (1, 0.7), (2, 0.95), (3, 0.7)] if loud else [(0, 1.0), (1.5, 0.7), (3, 0.8)]): put('drum', b(bar, h), deep(v), 1.0 if bar > 2 else 0.8)
        if bar > 4:
            for h in (1, 3): put('drum', b(bar, h), high(0.6), 0.65); put('iron', b(bar, h), iron(0.6), 0.55 if not loud else 0.75)
        for i in range(16):
            if i % 8 in (0, 3, 6): put('tom', b(bar, i / 4), tom(0.6), 0.62 if bar > 4 else 0.34)
            elif loud or i % 2: put('tom', b(bar, i / 4), tom(0.28), 0.50 if bar > 4 else 0.25)
            if bar > 4 and (loud or i % 2 == 0): put('iron', b(bar, i / 4) - 0.018, shake(0.5 if i % 4 == 2 else 0.3), 0.42)
    for bar in (12, 20, 24, 28, 32, 40):   # into the next part
        n = 16 if bar in (24, 40) else 8
        for k in range(n): put('tom', b(bar + 1) - (n - k) * BEAT / 4, tom(0.6), 0.25 + 0.75 * (k + 1) / n)
    for bar in (1, 5, 13, 25, 33): put('drum', b(bar), v_bigdrum(1.0, 42.0, tau=0.75), 1.05)

def room(seed, rt, dark):
    mm.RNG = np.random.default_rng(seed); return mm.room_ir(rt, dark)
def mix():
    strings(); brass(); voices(); drums(); shiver(b(1), 2 * BAR, 'D3 Eb3', 0.10, 0.50, 0.55); shiver(b(3), 2 * BAR, 'D3 A3', 0.45, 0.80, 0.5); shiver(b(21), 4 * BAR, 'D3 A3 Eb4', 0.08, 1.0, 0.62); shiver(b(37), 4 * BAR, 'D3 G3', 0.15, 0.75, 0.5)
    #          loud   left..right  the room's share
    how = {'bass': (0.66, -0.10, 0.18), 'brass': (0.62, 0.22, 0.42), 'horn': (0.46, -0.34, 0.50), 'choir': (0.52, 0.0, 0.62), 'shiver': (0.55, 0.30, 0.45), 'drum': (0.95, 0.0, 0.26), 'tom': (0.52, 0.16, 0.30), 'iron': (0.34, -0.22, 0.34)}
    irs = [room(6701, 2.3, 2600.0), room(6702, 2.3, 2600.0)]; out = np.zeros((2, N + TAIL))
    for k, (g, pan, wet) in how.items():
        y = TR[k] / max(np.sqrt(np.mean(TR[k][TR[k] != 0] ** 2)), 1e-9) * 0.10 * g if k not in ('drum', 'tom', 'iron') else TR[k] * 0.30 * g
        for c in range(2): p = np.cos((pan * (1 if c == 0 else -1) + 1) * np.pi / 4) * 2 ** 0.5; out[c] += p * y + wet * signal.fftconvolve(y, irs[c])[:N + TAIL]
    for c in range(2):   # what rings on past the last bar rings into the first
        out[c][:TAIL] += out[c][N:]; out[c][N:] = 0.0
    out = out[:, :N]; f = np.fft.rfftfreq(N, 1 / SR); dip = 10 ** (-(3.0 * np.exp(-(np.log2(np.maximum(f, 1) / 3400.0) / 0.85) ** 2)) / 20) * np.clip(f / 28.0, 0, 1) ** 2   # (room for the shots, and nothing under what can be heard)
    out = np.fft.irfft(np.fft.rfft(out, axis=1) * dip, N, axis=1)
    g = 0.115 / np.sqrt(np.mean(out ** 2)); return np.tanh(out * g / 0.92) * 0.92   # (as loud on the whole as stage 1's song; its highest peaks rounded off)

def main():
    y = mix(); print('%.2f초, 평균 %.1f dB, 가장 큰 값 %.2f' % (N / SR, 20 * np.log10(np.sqrt(np.mean(y ** 2))), np.abs(y).max()))
    def wav(path, z):
        with wave.open(path, 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(z, -1, 1).T * 32767).round().astype('<i2').tobytes())
    if '--wav' in sys.argv: wav(sys.argv[sys.argv.index('--wav') + 1], np.concatenate([y, y[:, :int(8 * BAR * SR)]], axis=1)); return
    os.makedirs(mm.TMP, exist_ok=True); tmp = os.path.join(mm.TMP, 'g_song.wav'); wav(tmp, y); out = os.path.join(os.environ.get('GS_OUT') or mm.OUT, 'g_song.ogg')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-c:a', 'libvorbis', '-q:a', '4', '-page_duration', '100000', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-map_metadata', '-1', out], check=True); os.remove(tmp); print(out, os.path.getsize(out))
if __name__ == '__main__': main()
