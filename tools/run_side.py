#!/usr/bin/env python3
"""평소 시험(run.tscn) 전체를 나누어 나란히 돌립니다 (1.110.0): 하나로 돌리면 15분쯤, 넷이면 7분쯤.

  python3 tools/run_side.py [--jobs 4] [--godot godot] [--logs DIR] [--only 이름,이름…] [--list]

검사는 하나로 돌릴 때와 똑같습니다: 앞의 몸통("-- --body")과, 그 뒤에 이어지는 묶음들("-- --only=…")을 run.gd의 _ready에서 읽어
나누어 줍니다. 묶음을 새로 만들면 저절로 들어오고, _ready에는 있는데 --only의 이름이 없으면 돌리지 않고 알립니다.
저마다 저장 폴더가 따로라 서로 건드리지 않습니다. 장부(ledger.json)에는 함께 적습니다(자물쇠가 있음).
끝나면 실패한 줄을 모두 보여 주고, 하나라도 실패하면 1로 끝납니다. 걸린 시간은 다음에 나눌 때 씁니다(DIR/seconds.json).
"""
import argparse, json, os, re, subprocess, sys, tempfile, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'godot', 'tests', 'run.gd')
# 묶음이 걸리는 시간(초; 이 컨테이너에서 넷을 함께 돌렸을 때). 여기 없는 것은 15로 봅니다
GUESS = {'body': 200, 'law': 120, 'colossus': 90, 'duel': 75, 'pc': 60, 'endless': 50, 'airbase': 60, 'battery': 60, 'ground': 60, 'goals': 40, 'ascreens': 40, 'gscreens': 40, 'elder': 40,
         'rampart': 30, 'ship': 30, 'finest': 30, 'singung': 30, 'grades': 30, 'living': 40, 'closing': 60, 'rhino': 30,
         'kwar': 160, 'ksea': 47, 'kdesk': 27, 'ksky': 22, 'kroster': 20, 'palace': 20, 'kend': 9, 'barracks': 8, 'kruin': 8, 'bossfacts': 165, 'kbook': 6, 'kmusic': 5, 'kmap': 3, 'kmen': 3}


def blocks():
    """[(이름, [부르는 함수들])]: _ready의 끝에서 이어지는 묶음들을 그 차례대로"""
    text = open(SRC, encoding='utf-8').read()
    ready = re.split(r'\n(?=\S)', text.split('\nfunc _ready() -> void:\n', 1)[1], maxsplit=1)[0]   # (_ready의 몸만: 들여 쓰지 않은 줄까지)
    tail = ready.split('\tif body_only: _finish(); return\n', 1)[1]
    calls = [c for line in tail.split('\n') if not line.startswith('\tif final_mode:') for c in re.findall(r'\b(_[a-z0-9_]+)\(', line.split('#')[0]) if c != '_finish']
    match = text.split('\nfunc _only(names: String) -> void:\n', 1)[1].split('\nfunc ', 1)[0]
    own, name = {}, None
    for line in match.split('\n'):
        m = re.match(r'\t\t\t"([a-z0-9]+)":(.*)', line)
        if m: name, line = m.group(1), m.group(2)
        elif not line.startswith('\t\t\t\t'): name = None
        if name: own.setdefault(name, []).extend(re.findall(r'\b(_[a-z0-9_]+)\(', line.split('#')[0]))
    out, left = [], list(calls)
    # 여러 함수를 부르는 이름이 먼저(living, sky, duel…): 그 조각의 이름(lscreens…)은 그것이 다 부르므로 쓰지 않음
    for n in sorted(own, key=lambda n: -len(own[n])):
        if own[n] and all(c in left for c in own[n]):
            out.append((n, own[n])); [left.remove(c) for c in own[n]]
    if left: sys.exit('run.gd의 _ready에는 있는데 --only의 이름이 없는 묶음: ' + ', '.join(left))
    return sorted(out, key=lambda q: calls.index(q[1][0]))


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--jobs', type=int, default=4); ap.add_argument('--godot', default=os.environ.get('GODOT', 'godot'))
    ap.add_argument('--logs', default=os.path.join(tempfile.gettempdir(), 'yarr07-run-side')); ap.add_argument('--only', default=''); ap.add_argument('--list', action='store_true'); a = ap.parse_args()
    names = [n for n, _ in blocks()]
    if a.list: print(' '.join(names)); return
    if a.only: names = [n for n in a.only.split(',') if n]
    os.makedirs(a.logs, exist_ok=True); told = os.path.join(a.logs, 'seconds.json'); secs = dict(GUESS)
    if os.path.exists(told): secs.update(json.load(open(told)))
    todo = ([] if a.only else ['body']) + names; parts = [[0.0, []] for _ in range(max(1, min(a.jobs, len(todo))))]
    for n in sorted(todo, key=lambda n: -secs.get(n, 15)):      # 긴 것부터, 가장 덜 찬 곳에. 몸통은 혼자
        q = min((p for p in parts if 'body' not in p[1]), key=lambda p: p[0], default=parts[0]); q[0] += secs.get(n, 15); q[1].append(n)
    runs, t0 = [], time.time()
    for i, (_, mine) in enumerate(p for p in parts if p[1]):
        args = ['--body'] if mine == ['body'] else ['--only=' + ','.join(sorted(mine, key=names.index))]
        log = os.path.join(a.logs, 'part%d.txt' % (i + 1)); env = dict(os.environ, XDG_DATA_HOME=os.path.join(a.logs, 'data%d' % (i + 1)))
        runs.append((args, log, subprocess.Popen([a.godot, '--headless', '--path', os.path.join(ROOT, 'godot'), 'res://tests/run.tscn', '--'] + args, stdout=open(log, 'w'), stderr=subprocess.STDOUT, env=env)))
    bad, count = 0, 0
    for args, log, p in runs:
        code = p.wait(); text = open(log, encoding='utf-8', errors='replace').read(); ok = len(re.findall(r'^ok   ', text, re.M)); fail = re.findall(r'^FAIL .*', text, re.M); count += ok + len(fail); bad += len(fail) or int(code != 0)
        print('== %s: %s, %d ok, %d FAIL%s  (%s)' % (args[0][:150], 'exit %d' % code, ok, len(fail), '' if re.search(r'^(ALL OK|\d+ FAILED)$', text, re.M) else ', it did not get to its end', log))
        for f in fail: print('   ' + f[:900])
        for m in re.finditer(r'^block ([a-z0-9]+): (\d+) s$', text, re.M): secs[m.group(1)] = max(1, int(m.group(2)))
        for m in re.finditer(r'^\d+ checks have run .*', text, re.M): print('   ' + m.group(0))
    json.dump(secs, open(told, 'w'), sort_keys=True)
    print('%d checks and harness lines told in %d s; %s' % (count, time.time() - t0, 'ALL OK' if bad == 0 else '%d FAILED' % bad)); sys.exit(1 if bad else 0)


if __name__ == '__main__': main()
