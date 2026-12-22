#!/usr/bin/env python3
"""스테이지 5-3 거실(1.92.0까지 5-4)의 음악을 소리 파일 그대로 검사합니다(make_living_music.py가 만든 godot/music/의 l_*, lb_*). 필요한 것: numpy, ffmpeg.
  python3 tools/check_living_music.py            # godot/music/
  python3 tools/check_living_music.py DIR        # 다른 곳 (make_living_music.py --out DIR로 만든 것)
보는 것(54가지):
  - 층 열두 개가 꼭 32초(±1 ms)인지
  - 끝이 처음으로 이어지는지: 이음매의 한 걸음이 파일 안에서 큰 걸음 0.1%보다 작고, 32마디가 끝나는 세기가 다른 31마디가
    끝나는 세기의 3 dB 안(꼬리가 잘리거나 남는 것이 없음)
  - 박에 맞는지: 층의 세기를 한 박(1/3초)과 한 마디(1초)로 접어 평균 낸 곡선이 가장 가파르게 오르는 자리가 박과 첫 박의
    -3~+6 ms(활로 켜는 strings는 천천히 일어나서 빼요)
  - 섞은 소리의 꼭대기가 0.95 아래인지: 왈츠는 상태마다 box를 가득 더해서, 보스 세트는 껍데기마다
  - 열일곱 파일의 합이 3.6 MB 아래인지
하나라도 어긋나면 1로 끝납니다."""
import os, sys, subprocess
import numpy as np
sys.dont_write_bytecode = True    # (no __pycache__ left beside the tools)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_living_music as L
SR = 32000
d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'godot', 'music')
bad = []
def ok(what, good, got):
    print(('ok    ' if good else 'FAIL  ') + what + '  ' + str(got))
    if not good: bad.append(what)
def dec(name):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(d, name + '.ogg'), '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)
S = {}
for pre in ('l_', 'lb_'):
    for k in L.LAYERS:
        y = S[pre + k] = dec(pre + k)
        ok('%s%s is 32 s' % (pre, k), abs(len(y) / SR - 32.0) < 0.001, '%.4f s' % (len(y) / SR))
        # the wrap (bar 32 into bar 1) is one bar line more: its step no bigger than the file's big steps, and bar 32 ends as
        # the other 31 bars end (100 ms up to 10 ms before the bar line: the encoder's pre-echo of the next downbeat stays out),
        # within 3 dB of their quietest and loudest: no tail cut off, nothing left over
        step = abs(y[0] - y[-1]); big = np.percentile(np.abs(np.diff(y)), 99.9)
        def db(v): return 10 * np.log10(np.mean(v ** 2) + 1e-12)
        ends = [db(y[b * SR - 3520:b * SR - 320]) for b in range(1, 33)]
        ok('%s%s loops without a seam' % (pre, k), step <= big and min(ends[:31]) - 3.0 <= ends[31] <= max(ends[:31]) + 3.0,
           'step %.4f (0.1%% of steps > %.4f); bar 32 ends at %.1f dB, the others %.1f..%.1f dB' % (step, big, ends[31], min(ends[:31]), max(ends[:31])))
        if k == 'strings': continue
        for unit, name in ((1.0 / 3.0, 'beat'), (1.0, 'downbeat')):
            n = int(round(unit * SR)); c = len(y) // n
            fold = np.mean((y[:c * n] ** 2).reshape(c, n), axis=0)
            w = int(0.005 * SR); sm = np.convolve(np.concatenate([fold[-w:], fold]), np.ones(w) / w, mode='valid')[:n]
            db = 10 * np.log10(sm + 1e-12); st = int(0.002 * SR); rise = db[st:] - db[:-st]
            at = 1000.0 * int(np.argmax(rise)) / SR
            if at > 500.0 * unit: at -= 1000.0 * unit
            ok('%s%s rises on the %s' % (pre, k, name), -3.0 <= at <= 6.0, '%+.1f ms' % at)
n = min(len(v) for v in S.values())
for st, m in L.L_MIX.items():
    p = np.max(np.abs(sum(lv * S['l_' + k][:n] for k, lv in m.items()) + S['l_box'][:n]))
    ok('the waltz, %s with the box at full, peaks under 0.95' % st, p < 0.95, '%.3f' % p)
for i, m in enumerate(L.LB_MIX):
    p = np.max(np.abs(sum(lv * S['lb_' + k][:n] for k, lv in m.items())))
    ok('the boss set, shell %d, peaks under 0.95' % (i + 1), p < 0.95, '%.3f' % p)
names = ['l_' + k for k in L.LAYERS] + ['lb_' + k for k in L.LAYERS] + ['l_lobby', 'l_leadin', 'l_chime', 'l_strike', 'l_end']
tot = sum(os.path.getsize(os.path.join(d, x + '.ogg')) for x in names)
ok('17 files under 3.6 MB', tot < 3.6e6, '%d B' % tot)
print('%d checks failed' % len(bad) if bad else 'all passed')
sys.exit(1 if bad else 0)
