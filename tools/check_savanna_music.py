#!/usr/bin/env python3
"""스테이지 3의 배경 음악(godot/music/s_*.ogg)을 소리 파일 그대로 풀어서 잽니다. 필요한 것: python3, numpy, ffmpeg.
길이(한 샘플까지 같음)와 이음새, 크기와 꼭대기, 층의 비율, 설계서의 화음(마디마다 가장 센 음)과 선율(음마다 높이와 시작), 젬베의 자리,
구간의 크기, 상태의 크기 차례, 선율이 다른 악기보다 또렷한지, 총과 동물 소리에 비워 둔 자리, 파일 크기를 봅니다. 하나라도 어긋나면 끝 값이 1입니다.
  python3 tools/check_savanna_music.py [폴더]     (30초쯤)
"""
import multiprocessing as mp, os, subprocess, sys, wave
import numpy as np
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_savanna_music as M
from make_savanna_music import SR, N, SPB, hz, midi, lufs, true_peak
D = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else M.OUT
SND = os.path.join(os.path.dirname(M.OUT), 'sounds')
bad = []
def ok(what, good, say): print(('  ok  ' if good else '  NO  ') + what + ' : ' + say); bad.append(what) if not good else None
def load(k):
    q = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'stream=channels,sample_rate', '-of', 'csv=p=0', os.path.join(D, k + '.ogg')], capture_output=True, text=True, check=True).stdout.strip().split(',')
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(D, k + '.ogg'), '-f', 'f32le', '-'], capture_output=True, check=True).stdout
    return k, np.frombuffer(r, np.float32).reshape(-1, int(q[1])).astype(float), int(q[0]), int(q[1])
def bar(b): return int(round(b * 4 * SPB))
def band(y, a, b): P = np.sum(np.abs(np.fft.rfft(y, axis=0)) ** 2, axis=1); f = np.fft.rfftfreq(len(y), 1.0 / SR); return 10 * np.log10(np.sum(P[(f >= a) & (f < b)]) / len(y) ** 2 * 2 + 1e-14)
def pitch(y, lo, hi):
    """the strongest line between lo and hi (hz), to a cent or two"""
    m = 1 << 17; w = np.hanning(len(y)); X = np.abs(np.fft.rfft(y * w, m)); f = np.fft.rfftfreq(m, 1.0 / SR); s = np.where((f > lo) & (f < hi))[0]; i = s[np.argmax(X[s])]; a, b, c = np.log(X[i - 1] + 1e-12), np.log(X[i] + 1e-12), np.log(X[i + 1] + 1e-12); return (i + .5 * (a - c) / (a - 2 * b + c)) * SR / m
def onset(y, i):
    """where the stroke near sample i begins (s from i): its size past what still rang before it, a third of the way to what it comes to"""
    k = int(.03 * SR); a = int(.008 * SR); z = np.abs(y[np.arange(i - k, i + k) % len(y)]); was = z[:k - a].max(); top = z[k - a:].max(); return (np.argmax(z[k - a:] > was + .33 * (top - was)) - a) / SR
def main():
    with mp.Pool(4) as pool: L = {k: (y, r, c) for k, y, r, c in pool.map(load, M.FILES)}
    S = {k: v[0] for k, v in L.items()}
    print('files'); size = sum(os.path.getsize(os.path.join(D, k + '.ogg')) for k in M.FILES)
    ok('48 kHz, stereo', all(r == SR and c == 2 for _, r, c in L.values()), ' '.join('%s %d/%d' % (k, L[k][1], L[k][2]) for k in M.FILES))
    ok('the four loops of one length, to the sample', all(len(S['s_' + k]) == N for k in M.STEMS), '%d samples, %.3f s, %d bars at %.2f BPM' % (N, N / SR, M.BARS, 60.0 * SR * M.BEATS / N))
    ok('under 4 MB together', size < 4.0e6, '%d bytes' % size)
    ok('decoded in a browser', sum(len(S[k]) for k in M.FILES) * 8 < 75e6, '%.1f MB' % (sum(len(S[k]) for k in M.FILES) * 8 / 1e6))
    print('the seam')
    for k in M.STEMS:
        y = S['s_' + k]; d = np.abs(np.diff(np.concatenate([y[-2400:], y[:2400]]), axis=0)).max(axis=1); step = d[2399]; near = np.concatenate([d[:2390], d[2410:]]).max(); ok(k + ' runs into its start', step <= 1.1 * near, 'step %.5f, the steps about it up to %.5f' % (step, near))
    A = M.together(S); a, p = lufs(A), true_peak(A)
    print('loudness'); ok('all together', abs(a - M.LUFS) < .3 and p <= M.PEAK_DB, '%.1f LUFS, %.1f dBTP' % (a, p))
    lv = {k: lufs(S['s_' + k]) for k in M.STEMS}; dif = {k: lv[k] - lv['band'] - (M.LEVEL[k] - M.LEVEL['band']) for k in M.STEMS}
    ok('the files among each other as the table has them', all(abs(v) < .3 for v in dif.values()), ' '.join('%s %.1f' % (k, lv[k]) for k in M.STEMS))
    mix = {(st, x): M.together(S, {q: lo + (hi - lo) * x for q, (lo, hi) in M.S_MIX[st].items()}) for st in M.S_MIX for x in (0, 1)}
    part = {n: (bar(x), bar(y)) for n, (x, y) in M.PARTS.items()}; cut = lambda y, n: y[part[n][0]:part[n][1]]
    calm = {n: lufs(cut(mix['calm', 1], n), False) for n in part}; ok('the dawn quiet, the song grand, the whistle between', calm['dawn'] + 3 < calm['song'] and calm['dawn'] + 1 < calm['whistle'] < calm['song'] - 1, ' '.join('%s %.1f' % (n, v) for n, v in calm.items()))
    st = [('calm, far', lufs(cut(mix['calm', 0], 'song'), False)), ('calm, near', lufs(cut(mix['calm', 1], 'song'), False)), ('fight, one', lufs(cut(mix['fight', 0], 'fight'), False)), ('fight, many', lufs(cut(mix['fight', 1], 'fight'), False))]
    ok('each state louder than the one before', all(b[1] - a[1] > .9 for a, b in zip(st, st[1:])), ' '.join('%s %.1f' % q for q in st))
    print("the guide's notes")
    wrong = []; pc = lambda m: midi(m) % 12
    for b, (root, pad) in enumerate(M.CHORDS):
        y = S['s_choir'][bar(b) + 3000:bar(b + 1) - 1500].mean(1); X = np.abs(np.fft.rfft(y * np.hanning(len(y)))) ** 2; f = np.fft.rfftfreq(len(y), 1.0 / SR); s = (f > 85) & (f < 560); q = 12 * np.log2(f[s] / 440.0) + 69; c = np.bincount(np.round(q).astype(int) % 12, X[s] * (np.abs(q - np.round(q)) < .35), 12)
        want = {pc(root)} | {pc(m) for m in pad}; top = set(np.argsort(c)[::-1][:2])
        if not top <= want or c[[i for i in range(12) if i not in want]].sum() > .20 * c.sum(): wrong.append(b + 1)
    ok('the chord of every bar', not wrong, '24 bars, the strongest notes of each its own' if not wrong else 'bars %s' % wrong)
    F = S['s_flute'].mean(1); cents = []; late = []
    for i, (b, d, m, _) in enumerate(M.MELODY):
        i0 = M.at(b); L_ = int(d * SPB); y = F[i0 + int(min(.45 * L_, .07 * SR)):i0 + int(.94 * L_)]; cents.append(1200 * np.log2(pitch(y, hz(m) / 1.06, hz(m) * 1.06) / hz(m)))
    ok('the tune, note by note', max(abs(c) for c in cents) < 35 and np.median(np.abs(cents)) < 8, '%d notes, median %.1f cents off, %.1f at the most' % (len(cents), np.median(np.abs(cents)), max(abs(c) for c in cents)))
    W = M.filt(S['s_band'].mean(1), lambda f: M.hp_m(f, 180, 2) * M.lp_m(f, 3000, 2)); hits = [(b, onset(W, M.at(4.0 * b + q))) for b in range(M.BARS) for q in ((0, 2) if b not in M.BRIDGE else (0,))]
    ok('the band on one and three', max(abs(h) for _, h in hits) < .012, '%d strokes, %.1f ms off at the most' % (len(hits), 1000 * max(abs(h) for _, h in hits)))
    top_ = M.filt(S['s_band'].mean(1), lambda f: M.hp_m(f, 1200, 2) * M.lp_m(f, 4000, 2)); rise = lambda b, q: 10 * np.log10(np.mean(top_[M.at(4.0 * b + q) - 200:M.at(4.0 * b + q) + 1400] ** 2) / np.mean(top_[M.at(4.0 * b + q) - 2200:M.at(4.0 * b + q) - 600] ** 2))
    sl = {n: [rise(b, q) for b in r for q in (.75, 2.75)] for n, r in (('song', M.LOVE), ('fight', M.FIGHT), ('bridge', M.BRIDGE))}; ok("the djembe's slaps between the beats only in the fight", min(sl['fight'][:14]) > 6 and np.median(sl['song']) < 6 and max(sl['bridge']) < 6, ' '.join('%s %.1f dB' % (n, np.median(v)) for n, v in sl.items()))
    w = S['s_war']; ok("the fight's band only a heart in the dawn and the bridge", lufs(w[:bar(4)], False) < lufs(w[bar(4):bar(20)], False) - 8 and lufs(w[bar(20):], False) < lufs(w[bar(4):bar(20)], False) - 8, 'dawn %.1f, song %.1f, fight %.1f, bridge %.1f LUFS' % tuple(lufs(w[bar(p):bar(q)], False) for p, q in ((0, 4), (4, 12), (12, 20), (20, 24))))
    print('heard'); stand = {}
    for s_ in mix:
        lv_ = {q: lo + (hi - lo) * s_[1] for q, (lo, hi) in M.S_MIX[s_[0]].items()}; rest = mix[s_] - lv_['flute'] * S['s_flute']; r = []
        for (b, d, m, _) in M.MELODY:
            i0 = M.at(b) + 1200; i1 = M.at(b) + int(d * SPB); r.append(band(lv_['flute'] * S['s_flute'][i0:i1] * np.hanning(i1 - i0)[:, None], hz(m) * .89, hz(m) * 1.12) - band(rest[i0:i1] * np.hanning(i1 - i0)[:, None], hz(m) * .89, hz(m) * 1.12))
        stand[s_] = (np.median(r), np.percentile(r, 10))
    ok('the tune over the rest, a third of an octave about it', all(q[0] > 5 and q[1] > 0 for q in stand.values()), ' '.join('%s %d: %.1f (lowest tenth %.1f)' % (k[0], k[1], v[0], v[1]) for k, v in stand.items()) + ' dB')
    f1 = cut(mix['fight', 1], 'fight'); lo_, mid, hi_ = band(f1, 600, 1200), band(f1, 1900, 3800) - 0.0, band(f1, 6000, 12000); ok('room for the guns (1.9-3.8 kHz under the octaves below)', mid < lo_ - 5, '600-1200 %.1f, 1.9-3.8 k %.1f, 6-12 k %.1f dB' % (lo_, mid, hi_))
    # an animal 12 m away over the music as the game plays it (music 0.7, S_GAIN), in the band it is strongest in
    gain = M.S_GAIN * .7; c1 = cut(mix['calm', 1], 'song')
    for n in ('roar_cat', 'roar_trumpet', 'roar_beat', 'roar_grunt', 'roar_bray'):   # (a zebra's bray is no threat: over the calm)
        fs = sorted(q for q in os.listdir(SND) if q.startswith(n) and q.endswith('.wav'))
        if not fs: ok(n, False, 'no such sound'); continue
        h = wave.open(os.path.join(SND, fs[0])); r = h.getframerate(); z = np.frombuffer(h.readframes(h.getnframes()), np.int16).astype(float) / 32768 * 2.0 * 1.6 / (1 + 12 * .09); z = z[:int(min(len(z), 1.0 * r))]
        P = np.abs(np.fft.rfft(z)) ** 2; f = np.fft.rfftfreq(len(z), 1.0 / r); best = None
        m = c1 if n == 'roar_bray' else f1
        for c in (62, 125, 250, 500, 1000, 2000):
            e = 10 * np.log10(np.sum(P[(f >= c / 1.414) & (f < c * 1.414)]) / len(z) ** 2 * 2 + 1e-14); g = 10 * np.log10(10 ** (band(gain * m, c / 1.414, c * 1.414) / 10) / 2); best = max(best, (e - g, c)) if best else (e - g, c)
        ok(n + (' over the calm' if m is c1 else ' over a fight') + ', 12 m away', best[0] > 0, '%.1f dB in the octave about %d hz (%s)' % (best[0], best[1], fs[0]))
    print('\n%s' % ('all good' if not bad else 'WRONG: ' + ', '.join(bad))); sys.exit(1 if bad else 0)
if __name__ == '__main__': main()
