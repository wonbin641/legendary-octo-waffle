#!/usr/bin/env python3
"""The final test's tools: the ledger of test runs, and the checks that have earned the final test.

The owner's rule (after 1.74.0, and from then on): a check that has run 50 times or more and never failed goes to the
final test, which runs only when the owner says "최종 테스트 돌려" or with the full tests of a version whose middle
number is a multiple of 30 (godot/tests/final/README.md). Every test writes the
checks it told into the ledger (godot/tests/final/ledger.json) as it ends, a FAIL at once: tests/ledger.gd for the Godot
tests, tests/ledger.js for the web and server ones, Ledger here for server/test/live.py. A key is the suite and the
check's name with every number in it written # (a name that carries a count or a version is still the same check); its
value is [the runs that told it, the runs that told it FAIL, the game's version when it was last told].

  python3 tools/final_tests.py              what the ledger says: the everyday checks that have earned the final test,
                                            the final checks that have failed, and the counts (-v: every check)
  python3 tools/final_tests.py move         move the checks that have earned it, in the suites with a final test (FINAL_MODE):
                                            check(...) -> final_check(...)
  python3 tools/final_tests.py back         the final checks that have failed back to the everyday tests (final_check -> check)
  python3 tools/final_tests.py scan [PATH...] [--out FILE] [--skip TEXT]... [--brief]
                                            count the check lines in saved test output and in Claude's session transcripts
                                            (by default this machine's ~/.claude/projects and scratchpads), per check
  python3 tools/final_tests.py seed FILE... [--transcript-runs]
                                            add scan's counts to the ledger (once per scan: it adds)
"""
import collections, glob, hashlib, json, os, re, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEDGER = os.path.join(ROOT, 'godot', 'tests', 'final', 'ledger.json')
BAR = 50
SUITES = {   # a suite and its sources (a suite's final test in final/ as well: final.gd for run, final_aim.gd for aim, final_touch.gd for touch, final_fight.gd for fight)
    'run': ['godot/tests/run.gd', 'godot/tests/final/final.gd'],
    'fight': ['godot/tests/fight.gd', 'godot/tests/final/final_fight.gd'], 'touch': ['godot/tests/touch.gd', 'godot/tests/final/final_touch.gd'], 'aim': ['godot/tests/aim.gd', 'godot/tests/final/final_aim.gd'],
    'cloud': ['godot/tests/cloud.gd'], 'web_sound': ['godot/tests/web_sound.js'],
    'web_touch': ['godot/tests/web_touch.js'], 'server': ['server/test/server.test.mjs', 'server/test/shop.test.mjs', 'server/test/give.test.mjs'],
    'server_web': ['server/test/web.test.mjs'], 'live': ['server/test/live.py'],
}
FINAL_MODE = {'run', 'aim', 'touch', 'fight', 'web_sound', 'server'}   # the suites that have a final test of their own (final_check and a final run; touch since 1.90.0, fight since 1.101.0, web_sound since 1.108.0 and server since 1.120.0: --final)
NUM = re.compile(r'[0-9]+(?:\.[0-9]+)*')


def norm(name):
    return NUM.sub('#', name)


# ---- the ledger (the same file the Godot and node tests write: keep the format in step with tests/ledger.gd and .js)

def _enc(s):
    return '"' + ''.join('\\\\' if c == '\\' else '\\"' if c == '"' else '\\u%04x' % ord(c) if ord(c) < 0x20 else c for c in s) + '"'


def dump(data):
    return '{\n' + ',\n'.join('%s: [%d, %d, %s]' % (_enc(k), data[k][0], data[k][1], _enc(data[k][2])) for k in sorted(data)) + '\n}\n'


def version():
    try:
        return re.search(r'config/version="([^"]*)"', open(os.path.join(ROOT, 'godot', 'project.godot'), encoding='utf-8').read()).group(1)
    except (OSError, AttributeError):
        return ''


class _Lock:   # a directory: made by one at a time (the tests of a fight run at once, each in a game of its own)
    path = os.path.join(os.path.dirname(LEDGER), '.ledger.lock')

    def __enter__(self):
        for _ in range(500):
            try:
                os.mkdir(self.path); return self
            except FileExistsError:
                try:
                    if time.time() - os.stat(self.path).st_mtime > 30: os.rmdir(self.path); continue   # left by a run that died
                except OSError:
                    pass
                time.sleep(0.02)
        os.makedirs(self.path, exist_ok=True); return self

    def __exit__(self, *a):
        try: os.rmdir(self.path)
        except OSError: pass


def load(strict=False):
    """The ledger ({} when there is none yet). One that does not read as JSON: None when strict (so nothing overwrites it)."""
    try:
        text = open(LEDGER, encoding='utf-8').read()
    except OSError:
        return {}
    try:
        d = json.loads(text)
        if not isinstance(d, dict): raise ValueError
    except ValueError:
        if strict: return None
        print('the ledger %s does not read as JSON (mend it, or take it back from git)' % LEDGER)
        return {}
    return {k: [int(v[0]), int(v[1]), str(v[2]) if len(v) > 2 else ''] for k, v in d.items() if isinstance(v, list) and len(v) >= 2}


def store(data):
    tmp = LEDGER + '.%d.tmp' % os.getpid()
    with open(tmp, 'w', encoding='utf-8') as f: f.write(dump(data))
    os.replace(tmp, LEDGER)


def add(entries, runs=None):
    """One more run for each key (key -> whether it failed in it); the keys that have earned the final test now."""
    v = version()
    if not entries: return []
    with _Lock():
        data = load(strict=True)
        if data is None:
            print('the ledger %s does not read as JSON: nothing written to it (mend it, or take it back from git)' % LEDGER)
            return []
        for k, failed in entries.items():
            e = data.get(k, [0, 0, v])
            data[k] = [e[0] + (1 if runs is None else runs[k][0]), e[1] + (int(failed) if runs is None else runs[k][1]), v if runs is None else e[2] or v]
        store(data)
    return [k for k in entries if data[k][0] >= BAR and data[k][1] == 0]


class Ledger:
    """For a test written in Python (server/test/live.py), as tests/ledger.gd is for the Godot tests."""

    def __init__(self, suite):
        self.suite, self.told = suite, {}

    def note(self, name, ok):
        k = self.suite + '|' + norm(name)
        if not ok and self.told.get(k) is not True:
            self.told[k] = True; add({k: True})   # a failure goes in at once (a run that breaks off still leaves it)
        elif k not in self.told:
            self.told[k] = False

    def save(self):
        earned = add({k: False for k, v in self.told.items() if v is False})
        if earned: print('%d checks have run %d times or more and never failed: they go to the final test (python3 tools/final_tests.py)' % (len(earned), BAR))
        return earned


# ---- the checks in the sources: where each check(...) or final_check(...) is, and what its name looks like

def _skip_string(src, i, lang):
    q = src[i]
    if lang == 'py' and src.startswith(q * 3, i):
        return src.find(q * 3, i + 3) + 3
    j = i + 1
    while j < len(src):
        c = src[j]
        if c == '\\': j += 2; continue
        if c == q: return j + 1
        if q == '`' and src.startswith('${', j):
            d, j = 1, j + 2
            while j < len(src) and d:
                if src[j] == '{': d += 1
                elif src[j] == '}': d -= 1
                elif src[j] in '"\'`': j = _skip_string(src, j, lang) - 1
                j += 1
            continue
        if c == '\n' and q != '`': return j
        j += 1
    return j


def _calls(src, lang):
    """(offset of the name, offset after its "(", line, final?) of each check call outside strings and comments."""
    i, n, line, out = 0, len(src), 1, []
    while i < n:
        c = src[i]
        if c == '\n': line += 1; i += 1; continue
        if (lang in ('gd', 'py') and c == '#') or (lang == 'js' and src.startswith('//', i)):
            j = src.find('\n', i); i = n if j < 0 else j; continue
        if lang == 'js' and src.startswith('/*', i):
            j = src.find('*/', i + 2); line += src.count('\n', i, j); i = j + 2; continue
        if c in '"\'' or (lang == 'js' and c == '`'):
            j = _skip_string(src, i, lang); line += src.count('\n', i, j); i = j; continue
        if i == 0 or not (src[i - 1].isalnum() or src[i - 1] in '_.'):
            for word, final in (('final_check(', True), ('check(', False)):
                if src.startswith(word, i):
                    if not re.search(r'(func |function |def )$', src[max(0, i - 12):i]): out.append((i, i + len(word), line, final))
                    i += len(word); break
            else:
                i += 1
            continue
        i += 1
    return out


def _first_arg(src, i, lang):
    d, j = 0, i
    while j < len(src):
        c = src[j]
        if c in '"\'' or (lang == 'js' and c == '`'): j = _skip_string(src, j, lang); continue
        if lang == 'gd' and c == '#': j = src.find('\n', j); continue
        if c in '([{': d += 1
        elif c in ')]}':
            if d == 0: return src[i:j]
            d -= 1
        elif c == ',' and d == 0: return src[i:j]
        j += 1
    return src[i:j]


_ESC = {'n': '\n', 't': '\t', '"': '"', "'": "'", '\\': '\\', '`': '`', '$': '$', '0': '\0', 'r': '\r'}


def _unescape(s):
    out, k = [], 0
    while k < len(s):
        if s[k] == '\\' and k + 1 < len(s):
            e = s[k + 1]
            if e == 'u' and re.match(r'[0-9a-fA-F]{4}', s[k + 2:k + 6]): out.append(chr(int(s[k + 2:k + 6], 16))); k += 6; continue
            out.append(_ESC.get(e, e)); k += 2; continue
        out.append(s[k]); k += 1
    return ''.join(out)


def _merge(parts):
    out = []
    for p in parts:
        if out and p[0] == 'lit' and out[-1][0] == 'lit': out[-1] = ('lit', out[-1][1] + p[1])
        elif out and p[0] == 'dyn' and out[-1][0] == 'dyn': continue
        else: out.append(p)
    return out


def _template(body):
    parts, k, buf = [], 0, ''
    while k < len(body):
        if body.startswith('${', k):
            if buf: parts.append(('lit', _unescape(buf))); buf = ''
            d, k = 1, k + 2
            while k < len(body) and d:
                if body[k] == '{': d += 1
                elif body[k] == '}': d -= 1
                k += 1
            parts.append(('dyn', 'any')); continue
        if body[k] == '\\' and k + 1 < len(body): buf += body[k:k + 2]; k += 2; continue
        buf += body[k]; k += 1
    if buf: parts.append(('lit', _unescape(buf)))
    return parts


def _parts(expr, lang):
    """A name expression as ('lit', text) and ('dyn', 'int'|'any') parts; None when it is not built from literals."""
    e, toks, j = expr.strip(), [], 0
    while j < len(e):
        c = e[j]
        if c.isspace(): j += 1; continue
        if c in '"\'' or (lang == 'js' and c == '`'):
            k = _skip_string(e, j, lang); toks.append(('str', e[j:k])); j = k; continue
        if c in '+%': toks.append(('op', c)); j += 1; continue
        d, k = 0, j
        while k < len(e):
            ch = e[k]
            if ch in '"\'' or (lang == 'js' and ch == '`'): k = _skip_string(e, k, lang); continue
            if ch in '([{': d += 1
            elif ch in ')]}': d -= 1
            elif d == 0 and ch in '+%': break
            k += 1
        toks.append(('code', e[j:k].strip())); j = k
    if not toks or (toks[0][0] != 'str' and not (len(toks) >= 3 and toks[0][0] == 'code' and toks[1] == ('op', '+'))): return None
    terms = [[]]
    for t in toks:   # (% binds more tightly than +: X + "a %s b" % x is X and then the words, since 1.106.0)
        if t == ('op', '+'): terms.append([])
        else: terms[-1].append(t)
    parts = []
    for t in terms:
        if len(t) >= 3 and t[0][0] == 'str' and t[1] == ('op', '%'):   # "a %s b" % x
            if t[0][1].startswith('`') or ('op', '%') in t[2:]: return None
            body, pos = _unescape(t[0][1][1:-1]), 0
            for m in re.finditer(r'%(%|[-+ 0#]*\d*(?:\.\d+)?[sdifxXeEgGc])', body):
                if body[pos:m.start()]: parts.append(('lit', body[pos:m.start()]))
                parts.append(('lit', '%') if m.group(1) == '%' else ('dyn', 'int' if m.group(1)[-1] in 'di' else 'any'))
                pos = m.end()
            if body[pos:]: parts.append(('lit', body[pos:]))
            continue
        for u in t:
            if u[0] == 'op': return None
            if u[0] == 'str': parts += _template(u[1][1:-1]) if u[1].startswith('`') else [('lit', _unescape(u[1][1:-1]))]
            else: parts.append(('dyn', 'any'))
    return _merge(parts)


class Site:
    def __init__(self, suite, rel, src, off, start, line, final, lang):
        self.suite, self.file, self.off, self.line, self.final = suite, rel, off, line, final
        expr = _first_arg(src, start, lang)
        self.expr = ' '.join(expr.split())
        self.id = suite + '|' + self.expr
        self.parts = _parts(expr, lang)
        p = self.parts or []
        self.lit = sum(len(x[1]) for x in p if x[0] == 'lit')
        self.prefix = p[0][1] if p and p[0][0] == 'lit' else ''
        # the printed line (the name, then a space and its info, or nothing)
        self.rx = re.compile('^' + ''.join(re.escape(x[1]) if x[0] == 'lit' else (r'-?\d+' if x[1] == 'int' else r'.*?') for x in p) + r'(?: |$)', re.S) if p else None
        # a ledger key's name (its numbers written #)
        self.krx = re.compile('^' + ''.join(re.escape(norm(x[1])) if x[0] == 'lit' else (r'-?#' if x[1] == 'int' else r'.*?') for x in p) + '$', re.S) if p else None
        self.literal = norm(p[0][1]) if len(p) == 1 and p[0][0] == 'lit' else None   # its key, when the name is all words
        # a key for counts from before the ledger, when the name changes from run to run (… for what changes)
        self.synthetic = ''.join(norm(x[1]) if x[0] == 'lit' else ('#' if x[1] == 'int' else '…') for x in p) if p and self.literal is None else None


def sites(root=ROOT):
    out = []
    for suite, files in SUITES.items():
        for rel in files:
            path = os.path.join(root, rel)
            if not os.path.exists(path): continue
            lang = 'gd' if rel.endswith('.gd') else 'py' if rel.endswith('.py') else 'js'
            src = open(path, encoding='utf-8').read()
            out += [Site(suite, rel, src, off, start, line, final, lang) for off, start, line, final in _calls(src, lang)]
    return out


class Index:
    """Finds the check a printed line or a ledger key is (the most of its words matching, when several do)."""

    def __init__(self, ss):
        self.ss, self.by, self.loose, self.kby, self.kloose = ss, collections.defaultdict(list), [], collections.defaultdict(list), []
        for s in ss:
            if s.rx is None: continue
            (self.by[s.prefix[:8]] if len(s.prefix) >= 8 else self.loose).append(s)
            (self.kby[norm(s.prefix)[:8]] if len(norm(s.prefix)) >= 8 else self.kloose).append(s)

    def line(self, text, suite=None):
        best = None
        for s in self.by.get(text[:8], []) + self.loose:
            if suite and s.suite != suite: continue
            if s.rx.match(text) and (best is None or s.lit > best.lit): best = s
        return best

    def key(self, key):
        suite, name = key.split('|', 1)
        best = None
        for s in self.kby.get(name[:8], []) + self.kloose:
            if s.suite == suite and s.krx.match(name) and (best is None or s.lit > best.lit): best = s
        return best


# ---- what the ledger says, and moving the checks that have earned it

def report(verbose=False):
    data, ss = load(), sites()
    ix = Index(ss)
    keys_of, unmapped = collections.defaultdict(list), []
    for k in data:   # (checks with the same name, written the same way, cannot be told apart: a key counts for each)
        s = ix.key(k)
        (keys_of[s.id].append(k) if s else unmapped.append(k))
    earned, failed, rows = [], [], []
    for s in ss:
        ks = keys_of.get(s.id)
        if not ks: continue
        runs, fails = min(data[k][0] for k in ks), max(data[k][1] for k in ks)   # (counts from before the ledger went to each of its keys)
        rows.append((s, runs, fails))
        if not s.final and runs >= BAR and fails == 0: earned.append((s, runs))
        if s.final and fails: failed.append((s, runs, fails))
    per = collections.Counter((s.suite, s.final) for s in ss)
    seen = collections.Counter((s.suite, s.final) for s, _, _ in rows)
    print('ledger: %d checks (%d not found in the sources: renamed or gone)' % (len(data), len(unmapped)))
    for suite in SUITES:
        e, f = per[(suite, False)], per[(suite, True)]
        if e or f: print('  %-10s everyday %4d (in the ledger %4d)   final %4d (in the ledger %4d)' % (suite, e, seen[(suite, False)], f, seen[(suite, True)]))
    print('everyday checks that have earned the final test (run %d times or more, never failed): %d' % (BAR, len(earned)))
    for s, runs in earned:
        print('  %s %s:%d  %d runs  %s' % ('move' if s.suite in FINAL_MODE else 'no final test in this suite yet:', s.file, s.line, runs, s.expr[:100]))
    print('final checks that have failed (back to the everyday tests: python3 tools/final_tests.py back): %d' % len(failed))
    for s, runs, fails in failed: print('  %s:%d  %d runs, %d failed  %s' % (s.file, s.line, runs, fails, s.expr[:100]))
    if verbose:
        for s, runs, fails in sorted(rows, key=lambda r: (r[0].suite, r[0].final, -r[1])):
            print('  %-10s %-8s %3d runs %2d failed  %s:%d  %s' % (s.suite, 'final' if s.final else 'everyday', runs, fails, s.file, s.line, s.expr[:80]))
        for k in unmapped: print('  not in the sources:', k[:120])
    return earned, failed


def _gated(src, off):
    """Whether the call at off is under `if final_mode:` (the work an everyday run leaves out), on its line or above it."""
    head = src[:off].split('\n')
    if re.match(r'\s*if final_mode\s*:', head[-1]): return True
    ind = len(head[-1]) - len(head[-1].lstrip('\t '))
    for l in reversed(head[:-1]):
        if not l.strip() or l.lstrip().startswith('#'): continue
        i = len(l) - len(l.lstrip('\t '))
        if i < ind:
            if re.match(r'\s*if final_mode\s*:', l): return True
            ind = i
            if i == 0: break
    return False


def back():
    """The final checks that have failed go back to the everyday tests: final_check(...) -> check(...) where an everyday
    run does the work they need; the others are listed, to be taken out by hand."""
    _, failed = report()
    by_file, hand = collections.defaultdict(list), []
    for s, _, _ in failed:
        if s.suite not in FINAL_MODE: continue
        src = open(os.path.join(ROOT, s.file), encoding='utf-8').read()
        if '/tests/final/' in s.file or _gated(src, s.off): hand.append(s)   # (final/ holds the work an everyday run leaves out; a suite may have more files than one)
        else: by_file[s.file].append(s)
    for rel, ss in by_file.items():
        path = os.path.join(ROOT, rel)
        src = open(path, encoding='utf-8').read()
        for s in sorted(ss, key=lambda s: -s.off):
            assert src.startswith('final_check(', s.off), (rel, s.line)
            src = src[:s.off] + src[s.off + len('final_'):]
        open(path, 'w', encoding='utf-8').write(src)
        print('moved %d checks of %s back to the everyday tests' % (len(ss), rel))
    for s in hand:
        print('by hand (its work is under `if final_mode:` or in final/final.gd: take that out for everyday runs too, then write check): %s:%d  %s' % (s.file, s.line, s.expr[:100]))
    if by_file or hand: print('now run the everyday tests: they must pass')


def move():
    earned = [s for s, _ in report()[0] if s.suite in FINAL_MODE]
    by_file = collections.defaultdict(list)
    for s in earned: by_file[s.file].append(s)
    for rel, ss in by_file.items():
        path = os.path.join(ROOT, rel)
        src = open(path, encoding='utf-8').read()
        for s in sorted(ss, key=lambda s: -s.off):
            assert src.startswith('check(', s.off), (rel, s.line)
            src = src[:s.off] + 'final_' + src[s.off:]
        open(path, 'w', encoding='utf-8').write(src)
        print('moved %d checks of %s into the final test' % (len(ss), rel))
        if rel.endswith('/fight.gd'): print('  the auto-play plays its pieces each in a game of its own: name the pieces these checks are in in FINAL_PIECES (fight.gd), or the final test never plays them')
    if earned: print('now run the everyday tests (not the final test): they must pass, with the values they told before')
    return earned


# ---- counting the check lines in saved output and in Claude's session transcripts

CHECK = re.compile(r'^(?:\s*[0-9]+\.[0-9]+ )?(?:[\w./-]+:(?:[0-9]+:)?)?(ok   |FAIL )(.*)$')


def _texts(obj):
    if isinstance(obj, str): yield obj
    elif isinstance(obj, list):
        for x in obj:
            if isinstance(x, dict) and x.get('type') == 'text' and isinstance(x.get('text'), str): yield x['text']
            elif isinstance(x, str): yield x


def _docs(paths, skip, leave):
    """(where, kind, when, text) of each saved output: a file, or one tool result in a transcript (.jsonl)."""
    for top in paths:
        files = [top] if os.path.isfile(top) else [p for p in glob.glob(os.path.join(top, '**', '*'), recursive=True) if os.path.isfile(p)]
        for p in sorted(files):
            if os.path.abspath(p) in skip or any(x in p for x in leave): continue
            try:
                if p.endswith('.jsonl'):  # read a line at a time, however big the transcript
                    with open(p, encoding='utf-8', errors='replace') as f:
                        for n, row in enumerate(f):
                            if 'ok   ' not in row and 'FAIL ' not in row: continue
                            try: e = json.loads(row)
                            except ValueError: continue
                            if not isinstance(e, dict) or e.get('type') != 'user': continue
                            cands = []
                            msg = e.get('message') or {}
                            for it in (msg.get('content') if isinstance(msg.get('content'), list) else []):
                                if isinstance(it, dict) and it.get('type') == 'tool_result': cands += list(_texts(it.get('content')))
                            tur = e.get('toolUseResult', e.get('tool_use_result'))
                            if isinstance(tur, dict):
                                for f2 in ('stdout', 'content', 'output'):
                                    if isinstance(tur.get(f2), str): cands.append(tur[f2])
                            elif isinstance(tur, str): cands.append(tur)
                            if cands: yield '%s:%d' % (p, n + 1), 'transcript', e.get('timestamp', ''), max(cands, key=len)
                else:
                    if os.path.getsize(p) > 400 * 1024 * 1024: continue
                    with open(p, 'rb') as f: head = f.read(4096)
                    if b'\0' in head: continue
                    yield p, 'file', time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime(os.path.getmtime(p))), open(p, encoding='utf-8', errors='replace').read()
            except OSError:
                continue


def scan(paths, out, leave=(), brief=False):
    ss = sites(); ix = Index(ss)
    runs_file, runs_tr, fails = collections.Counter(), collections.Counter(), collections.Counter()
    first, last, example = {}, {}, {}
    unmatched = collections.Counter(); unmatched_at = {}
    seen, stats = set(), collections.Counter()
    for where, kind, when, text in _docs(paths, {os.path.abspath(out), LEDGER}, leave):
        lines = [m for m in (CHECK.match(l) for l in text.split('\n')) if m]
        if not lines: continue
        h = hashlib.md5(text.encode('utf-8', 'replace')).hexdigest()
        if h in seen: continue
        seen.add(h); stats[kind] += 1
        votes = collections.Counter(s.suite for s in (ix.line(m.group(2)) for m in lines[:400]) if s)
        suite = votes.most_common(1)[0][0] if votes else None
        told, failed = set(), set()
        for m in lines:
            s = ix.line(m.group(2), suite) or ix.line(m.group(2))
            if s is None:
                if m.group(1) == 'FAIL ':
                    t = m.group(2)[:160]; unmatched[t] += 1; unmatched_at.setdefault(t, when)
                continue
            told.add(s.id)
            if m.group(1) == 'FAIL ':
                failed.add(s.id); example.setdefault(s.id, m.group(2)[:200])
        for i in told: (runs_file if kind == 'file' else runs_tr)[i] += 1
        for i in failed:
            fails[i] += 1
            if when and (i not in first or when < first[i]): first[i] = when
            if when and (i not in last or when > last[i]): last[i] = when
    ids = set(runs_file) | set(runs_tr) | set(fails)
    try: commit = subprocess.run(['git', '-C', ROOT, 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip()
    except OSError: commit = ''
    res = {'tool': 'final_tests.py scan', 'commit': commit, 'paths': paths, 'docs': dict(stats),
           'sites': {i: [runs_file[i], runs_tr[i], fails[i], first.get(i, ''), last.get(i, ''), example.get(i, '')] for i in sorted(ids)},
           'unmatched_fail': [[t, c, unmatched_at[t]] for t, c in unmatched.most_common(300)]}
    with open(out, 'w', encoding='utf-8') as f: json.dump(res, f, ensure_ascii=False, indent=0)
    print('%d outputs with checks (%s); %d checks seen, %d of them failed somewhere; %d FAIL lines of checks not in the sources now -> %s' % (
        sum(stats.values()), ', '.join('%s %d' % kv for kv in stats.items()), len(ids), len(fails), sum(unmatched.values()), out))
    if brief:   # (short enough to paste into a message: the failures, and how often each suite was seen)
        per = collections.defaultdict(list)
        for i in ids: per[i.split('|', 1)[0]].append(runs_file[i] + runs_tr[i])
        for suite, rs in sorted(per.items()): print('seen %-10s %4d checks, the most runs %d' % (suite, len(rs), max(rs)))
        for i in sorted(fails, key=lambda i: (first.get(i, ''), i)):
            print('failed %dx %s..%s %s' % (fails[i], first.get(i, '')[:10], last.get(i, '')[:10], i[:160]))
        for t, c in unmatched.most_common(40): print('failed %dx (not in the sources now) %s' % (c, t[:160]))


def seed(files, transcript_runs=False):
    ss = sites(); ix = Index(ss)
    by_id = collections.defaultdict(list)
    for s in ss: by_id[s.id].append(s)
    data = load()
    keys_of = collections.defaultdict(list)
    for k in data:
        s = ix.key(k)
        if s: keys_of[s.id].append(k)
    plus, missing = {}, 0
    for fn in files:
        for i, row in json.load(open(fn, encoding='utf-8'))['sites'].items():
            runs, fails = row[0] + (row[1] if transcript_runs else 0), row[2]
            if not runs and not fails: continue
            ks = keys_of.get(i) or sorted({s.suite + '|' + (s.literal if s.literal is not None else s.synthetic) for s in by_id.get(i, [])
                                           if s.literal is not None or s.synthetic is not None})
            if not ks: missing += 1; continue
            for k in ks:
                r, f = plus.get(k, (0, 0)); plus[k] = (r + max(runs, fails), f + fails)
    add({k: f > 0 for k, (r, f) in plus.items()}, runs=plus)
    print('added the counts of %d checks to the ledger (%d checks not found now: renamed, gone, or a name that is all code)' % (len(plus), missing))


if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['move']: move()
    elif a[:1] == ['back']: back()
    elif a[:1] == ['scan']:   # (--skip TEXT, as often as needed: leave out the files whose path has TEXT in)
        rest, out, leave, j = [], 'final_tests_scan.json', [], 1
        while j < len(a):
            if a[j] == '--brief': j += 1; continue
            if a[j] in ('--out', '--skip') and j + 1 < len(a):
                if a[j] == '--out': out = a[j + 1]
                else: leave.append(a[j + 1])
                j += 2
            else:
                rest.append(a[j]); j += 1
        home = os.path.expanduser('~')
        scan(rest or [os.path.join(home, '.claude', 'projects')] + sorted(glob.glob('/tmp/claude-*/**/scratchpad', recursive=True)), out, leave, '--brief' in a)
    elif a[:1] == ['seed']: seed([x for x in a[1:] if not x.startswith('--')], '--transcript-runs' in a)
    else: report('-v' in a)
