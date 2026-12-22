#!/usr/bin/env python3
"""스테이지 2(불타는 마을, 좀비)의 음악을 소리 파일 그대로 검사합니다(make_village_music.py가 만든 godot/music/의 z_*, zh_*). 필요한 것: numpy, ffmpeg.
  python3 tools/check_village_music.py            # godot/music/
  python3 tools/check_village_music.py DIR        # 다른 곳 (make_village_music.py --out DIR로 만든 것)
주인이 준 설계서(C-2)의 7장 점검표를 숫자로 봅니다:
  - 1 소리: 한 벌의 층은 길이가 한 샘플까지 같은지(88 BPM과 124 BPM의 16마디), 48 kHz인지
  - 2 섞기: 총소리·장전·신음의 자리(1.2~3.8 kHz)가 둘레(0.6~1.2, 3.8~7.6 kHz)를 잇는 선보다 3 dB 넘게 낮은지, 좀비 신음(moan.wav)이
    15 m 떨어져서도 싸움 음악 위로 들리는지(신음의 옥타브 대역에서 게임이 섞는 크기로), 감염·중독 때의 심장 소리(heart.wav; 주인의 말
    "그대로 놓아", 1.79.0)가 음악이 가장 클 때도 제 대역에서 음악 위에 있는지
  - 3 크기: 모두 켠 합이 -16 LUFS(±0.5), 트루 피크 -1.5 dBTP 아래, 층끼리의 크기 차이가 설계서의 volume_db 그대로인지(±0.5 dB)
  - 4 고리: 끝이 처음으로 이어지는지(이음매의 한 걸음이 파일의 큰 걸음 0.1%보다 작음, 마지막 마디가 다른 마디들처럼 끝남)
  - 5 박자: 맥박과 쇳소리가 16분음표 박자표 위에서(±6 ms) 설계서의 패턴 자리에서 치는지
  - 여덟 파일의 합이 3.6 MB 아래인지
하나라도 어긋나면 1로 끝납니다."""
import os, sys, subprocess
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_village_music as V
SR = V.SR
d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'godot', 'music')
GAIN = 0.5                        # music.gd's Z_GAIN
bad = []; count = 0
def ok(what, good, got):
    global count
    count += 1; print(('ok    ' if good else 'FAIL  ') + what + '  ' + str(got))
    if not good: bad.append(what)
def dec(path):
    """a file as both ears get it (a mono one the same in both), at its own rate; and that rate"""
    q = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'stream=channels,sample_rate', '-of', 'csv=p=0', path], capture_output=True, text=True).stdout.strip().split(',')
    rate, ch = int(q[0]), int(q[1])
    y = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-f', 'f32le', '-'], capture_output=True).stdout, dtype=np.float32).astype(np.float64).reshape(-1, ch)
    return (y if ch == 2 else np.repeat(y, 2, axis=1)), rate, ch
def db(v): return 10 * np.log10(np.mean(v ** 2) + 1e-12)
def bands(y, edges):
    """the level (dB, a mean over the file) of what lies between each pair of edges, in either ear"""
    m = V.nice(len(y)); f = np.fft.rfftfreq(m, 1.0 / SR); P = sum(np.abs(np.fft.rfft(y[:, c], m)) ** 2 for c in range(2)) / 2
    return [10 * np.log10(2 * P[(f >= a) & (f < b)].sum() / m / len(y) + 1e-14) for a, b in edges]

NAMES = ['z_drone', 'z_cabin', 'z_pulse', 'zh_drone', 'zh_pulse', 'zh_perc', 'zh_strings', 'z_screech']
S = {}
for k in NAMES:
    S[k], rate, ch = dec(os.path.join(d, k + '.ogg'))
    n = V.N[k.split('_')[0]]
    if k == 'z_screech': ok('the screech is 48 kHz, under 4 s, its blow at the very start', rate == SR and len(S[k]) < 4 * SR and np.argmax(np.max(np.abs(S[k]), axis=1)) < 0.25 * SR, '%.2f s' % (len(S[k]) / SR)); continue
    ok('%s: 48 kHz, 16 bars to the sample, %s' % (k, 'one channel' if k in V.MONO else 'two'), rate == SR and len(S[k]) == n and ch == (1 if k in V.MONO else 2), '%d samples, %.3f s' % (len(S[k]), len(S[k]) / SR))
    # the wrap is one bar line more: its step no bigger than the file's big steps, and the last bar ends as the others end
    y = S[k]; step = np.max(np.abs(y[0] - y[-1])); big = np.percentile(np.max(np.abs(np.diff(y, axis=0)), axis=1), 99.9); b = n / 16.0
    ends = [db(y[int((i + 1) * b) - int(.11 * SR):int((i + 1) * b) - int(.01 * SR)]) for i in range(16)]
    ok('%s loops without a seam' % k, step <= big and min(ends[:15]) - 3.0 <= ends[15] <= max(ends[:15]) + 3.0,
       'step %.4f (0.1%% of steps > %.4f); bar 16 ends at %.1f dB, the others %.1f..%.1f dB' % (step, big, ends[15], min(ends[:15]), max(ends[:15])))

# the levels: the whole band -16 LUFS under -1.5 dBTP; the stems the guide's dB apart
full = V.together(S); L = V.lufs(full); P = V.true_peak(full)
ok('all the stems together: -16 LUFS', abs(L + 16.0) < 0.5, '%.1f LUFS' % L)
ok('all the stems together: under -1.5 dBTP', P <= -1.5, '%.1f dBTP' % P)
lv = {k: V.lufs(S[k]) - V.VOLUME_DB[V.STEM[k]] for k in V.STEM}; mid = float(np.median(list(lv.values())))
ok('the stems stand the guide\'s volume_db apart', all(abs(v - mid) < 0.5 for v in lv.values()), ' '.join('%s %+.2f' % (k, v - mid) for k, v in lv.items()))
def mix(state, x, sets='zh'):
    m = V.Z_MIX[state]; n = V.N[sets]
    return sum((lo + (hi - lo) * x) * S['z_cabin' if k == 'cabin' else sets + '_' + k][:n] for k, (lo, hi) in m.items())
quiet = [V.lufs(mix('idle', 0, 'z')), V.lufs(mix('near', .5, 'z')), V.lufs(mix('hunt', 0)), V.lufs(mix('hunt', 1)), V.lufs(mix('breach', 1))]
ok('each state is louder than the one before (idle, near, the hunt at its least and at its most, the breach)', all(b > a + 0.8 for a, b in zip(quiet, quiet[1:])), ' '.join('%.1f' % q for q in quiet))

# the room for the guns, the reloads and the moans
a, m, c = bands(full, [(600, 1200), (1200, 3800), (3800, 7600)]); per = [a - 10 * np.log10(600), m - 10 * np.log10(2600), c - 10 * np.log10(3800)]
u = (np.log(np.sqrt(1200 * 3800)) - np.log(np.sqrt(600 * 1200))) / (np.log(np.sqrt(3800 * 7600)) - np.log(np.sqrt(600 * 1200))); line = per[0] + (per[2] - per[0]) * u
ok('1.2-3.8 kHz lies 3 dB or more under the line between its neighbours', per[1] <= line - 3.0, '%.1f dB under it' % (line - per[1]))
def sound(name):
    y, rate, _ = dec(os.path.join(HERE, '..', 'godot', 'sounds', name + '.wav'))
    return np.stack([np.interp(np.arange(int(len(y) * SR / rate)) * rate / SR, np.arange(len(y)), y[:, i]) for i in range(2)], axis=1)
moan = sound('moan')
E = [(88, 177), (177, 354), (354, 707), (707, 1414)]
k15 = 1.6 / (1 + 15 * .09)                                                       # (snd.gd: a sound's level with its distance, its files at half level)
mo = [x + 20 * np.log10(k15 / .5) for x in bands(moan, E)]; hu = [x + 20 * np.log10(GAIN * .7) for x in bands(mix('hunt', .5), E)]   # (음악 at its 70)
ok('a zombie\'s moan 15 m away is over the hunt\'s music where the moan is', max(p - q for p, q in zip(mo, hu)) >= 5.0, ' '.join('%d-%d Hz %+.1f dB' % (e[0], e[1], p - q) for e, p, q in zip(E, mo, hu)))
def tenths(y, lo, hi, k):
    """the level (dB) of each tenth of a second of y times k between lo and hi Hz, in either ear"""
    m = V.nice(len(y)); f = np.fft.rfftfreq(m, 1.0 / SR); X = np.fft.rfft(y * k, m, axis=0); X[(f < lo) | (f >= hi)] = 0
    w = SR // 10; z = np.fft.irfft(X, m, axis=0)[:len(y) // w * w].reshape(-1, w, 2)
    return (10 * np.log10(np.mean(z ** 2, axis=1) + 1e-14)).ravel()
he = tenths(np.pad(sound('heart'), ((SR // 10, SR // 10), (0, 0))), 44, 88, 1 / .5).max(); br = tenths(mix('breach', 1), 44, 88, GAIN * .7)
ok('the heartbeat of an infection is over the breach\'s music where the heartbeat is, its loudest tenth of a second too', he >= np.median(br) + 10.0 and he >= br.max() + 3.0, '44-88 Hz %+.1f dB, %+.1f dB' % (he - np.median(br), he - br.max()))

# the beat: each stem folded over a bar of sixteenths; where it strikes, and how near the grid
for k, pat, lo, hi in [('z_pulse', V.PULSE, 40, 400), ('zh_pulse', V.PULSE, 40, 130), ('zh_perc', V.PERC, 60, 9000)]:
    y = V.filt(S[k], lambda f: V.hp_m(f, lo, 2) * V.lp_m(f, hi, 2)); e = np.sum(y ** 2, axis=1); w = int(.004 * SR); n = len(e); st = n / 256.0
    c = np.concatenate([[0.0], np.cumsum(np.concatenate([e, e[:4 * w]]))]); lvl = 10 * np.log10((c[w:n + w] - c[:n]) / w + 1e-9)                  # (the 4 ms after each moment)
    rise = np.empty((16, 16)); off = []
    for b in range(16):
        for q in range(16):
            i = int((b * 16 + q) * st); before = lvl[(i - 3 * w) % n]; near = lvl[(i + np.arange(-2 * w, 4 * w)) % n]
            rise[b, q] = near.max() - before
            if pat[q] == 'x' and rise[b, q] > 6.0:                                 # (when it is half way up, in dB)
                off.append(1000.0 * (-2 * w + int(np.argmax(near >= before + .5 * (near.max() - before))) + w) / SR)
    r = np.median(rise, axis=0); hit = [r[q] for q in range(16) if pat[q] == 'x']; rest = [r[q] for q in range(16) if pat[q] != 'x']
    if k == 'zh_pulse': rest = [0.0]                                                # (the bass runs through its rests)
    ok('%s strikes on %s' % (k, pat), min(hit) > 3.0 and min(hit) > max(rest) + 1.0, 'rises %s dB; elsewhere under %.1f' % (' '.join('%.0f' % h for h in hit), max(rest)))
    ok('%s keeps to the grid' % k, len(off) > 40 and abs(np.median(off)) <= 6.0 and np.percentile(np.abs(np.array(off) - np.median(off)), 90) <= 6.0, 'median %+.1f ms, nine in ten within %.1f ms of it' % (np.median(off), np.percentile(np.abs(np.array(off) - np.median(off)), 90)))
tot = sum(os.path.getsize(os.path.join(d, x + '.ogg')) for x in NAMES)
ok('8 files under 3.6 MB', tot < 3.6e6, '%d B' % tot)
print('%d of %d checks failed' % (len(bad), count) if bad else 'all %d passed' % count)
sys.exit(1 if bad else 0)
