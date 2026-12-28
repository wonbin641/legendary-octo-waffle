#!/usr/bin/env python3
"""저장소의 지난 기록에서 옛 웹판, 마이작 ZIP, 옛 안드로이드 앱, 옛 Windows 설치 파일을 뺍니다 (이 판의 주인이 정함, C-31과 C-39).

    주인의 말: "깃허브 용량이 부족하다는데 웹버전,마이작,안드로이드 옛버전 다 삭제해."
    주인의 답: 지난 기록에서는 "말씀하신 셋만", 웹판은 "옛 버전만 삭제".
    그 뒤(C-39)의 말: "과거 윈도우 설치파일 다 삭제하고 stage8 합쳐 줘." 그래서 설치 파일도 뺍니다.

파일을 지우고 커밋하는 것만으로는 GitHub의 용량이 줄지 않습니다: 지난 커밋이 그 파일을 그대로 갖고 있습니다. 그래서 커밋을 처음부터
차례로 다시 써서 그 파일만 뺍니다. 다른 파일, 커밋의 글, 만든 사람과 날짜, 갈라지고 합쳐진 모양은 그대로이고, 커밋의 번호만 바뀝니다
(처음으로 뺄 것이 나오는 커밋보다 앞의 것은 번호도 그대로). 서명이 있던 커밋은 다시 서명합니다.

    git clone --mirror <저장소의 주소> slim.git
    python3 tools/slim_history.py slim.git             무엇이 빠지고 얼마가 되는지만 봄 (아무것도 바꾸지 않음)
    python3 tools/slim_history.py slim.git --write     slim.git 안에서 새 기록을 만들고, 하나하나 견주고, 브랜치와 태그를 모두 옮김
                                                       (옛 번호와 새 번호의 짝은 slim.git/slim-map.txt, 올리는 명령은 slim.git/slim-push.sh)

GitHub에 올리는 것(slim-push.sh)은 이 도구가 하지 않습니다. 메인 세션이 주인의 허락을 받아서 합니다: 순서와 주의할 것은 godot/README.md의
"GitHub 용량과 지난 기록".
"""
import argparse, os, re, subprocess, sys

# what goes, by folder: (file name, today's copy of main stays?). A folder of the same name (the page that stood at the ZIP's old address, the one at the installer's) is not a file and stays
GOES = {b'download': {b'Yarr07-myzak.zip': False, b'Yarr07.apk': False, b'Yarr07-Setup.exe': False}, b'godot-web': {None: True}}   # (None: every file of the folder)
KINDS = {'godot-web/': '옛 웹판', 'download/Yarr07-myzak.zip': '마이작 ZIP', 'download/Yarr07.apk': '옛 안드로이드 앱',
         'download/Yarr07-Setup.exe': '옛 Windows 설치 파일'}


class Repo:
    def __init__(self, path):
        self.git = ['git', '-C', path]
        self.cat = subprocess.Popen(self.git + ['cat-file', '--batch'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)

    def run(self, *a, data=None, env=None):
        return subprocess.run(self.git + list(a), input=data, stdout=subprocess.PIPE, check=True, env=env and {**os.environ, **env}).stdout

    def read(self, oid):
        self.cat.stdin.write(oid.encode() + b'\n'); self.cat.stdin.flush()
        kind, size = self.cat.stdout.readline().split()[1:]
        body = self.cat.stdout.read(int(size)); self.cat.stdout.read(1)
        return kind, body

    def tree(self, oid):   # [(mode, name, id)]
        body = self.read(oid)[1]; out = []; i = 0
        while i < len(body):
            j = body.index(b'\0', i); mode, name = body[i:j].split(b' ', 1)
            out.append((mode, name, body[j + 1:j + 21].hex())); i = j + 21
        return out

    def write_tree(self, entries):
        return self.run('hash-object', '-t', 'tree', '-w', '--stdin', data=b''.join(m + b' ' + n + b'\0' + bytes.fromhex(o) for m, n, o in entries)).decode().strip()


def bare(commit):   # a commit's bytes without its signature
    head, body = commit.split(b'\n\n', 1)
    return re.sub(rb'\ngpgsig(-sha256)? [^\n]*(\n [^\n]*)*', b'', head) + b'\n\n' + body


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('clone'); ap.add_argument('--write', action='store_true'); ap.add_argument('--main', default='refs/heads/main')
    a = ap.parse_args(); r = Repo(a.clone)
    if r.run('rev-parse', '--is-bare-repository').strip() != b'true': sys.exit('a bare copy, please (git clone --mirror): never a folder somebody works in')
    now = {n: o for _, n, o in r.tree(r.run('rev-parse', a.main + '^{tree}').decode().strip())}
    today = {f: {o for _, _, o in r.tree(now[f])} if f in now else set() for f in GOES}
    gone = {}   # blob -> path

    def folder(f, oid, seen={}):   # the folder's entries that stay
        if (f, oid) not in seen:
            stay = []
            for m, n, o in r.tree(oid):
                rule = GOES[f].get(n, GOES[f].get(None))
                if rule is None or m == b'40000' or (rule and o in today[f]): stay.append((m, n, o))
                else: gone[o] = (f + b'/' + n).decode()
            seen[f, oid] = stay
        return seen[f, oid]

    def root(oid, seen={}):
        if oid not in seen:
            old = r.tree(oid); new = []
            for m, n, o in old:
                if n in GOES and m == b'40000':
                    stay = folder(n, o)
                    if not stay: continue
                    if stay != r.tree(o): o = r.write_tree(stay) if a.write else 'x'
                new.append((m, n, o))
            seen[oid] = oid if new == old else (r.write_tree(new) if a.write else 'x')
        return seen[oid]

    refs = [l.split() for l in r.run('for-each-ref', '--format=%(refname) %(objecttype) %(objectname)', 'refs/heads', 'refs/tags').decode().splitlines()]
    if any(t != 'commit' for _, t, _ in refs): sys.exit('a tag with words of its own: this does not know how to carry it over')
    commits = r.run('rev-list', '--branches', '--tags', '--topo-order', '--reverse').decode().split()
    new = {}; signed = 0
    for i, c in enumerate(commits):
        body = r.read(c)[1]; tree = body[5:45].decode(); parents = re.findall(rb'^parent ([0-9a-f]{40})$', body.split(b'\n\n', 1)[0], re.M)
        t = root(tree); ps = [new[p.decode()] for p in parents]
        if t == tree and ps == [p.decode() for p in parents]: new[c] = c; continue
        if not a.write: new[c] = 'x'; continue
        want = bare(body).replace(b'tree ' + tree.encode(), b'tree ' + t.encode(), 1)
        for p, q in zip(parents, ps): want = want.replace(b'parent ' + p, b'parent ' + q.encode(), 1)
        if b'\ngpgsig' in body.split(b'\n\n', 1)[0] and b'\ncommitter GitHub <' not in body:   # (signed again with this machine's key; GitHub's own two cannot be)
            who = {k: re.search(rb'^' + k.lower().encode() + rb' (.*) <(.*)> (\d+ [+-]\d{4})$', want, re.M).groups() for k in ('AUTHOR', 'COMMITTER')}
            env = {'GIT_%s_%s' % (k, f): v.decode() for k, g in who.items() for f, v in zip(('NAME', 'EMAIL', 'DATE'), g)}
            new[c] = r.run('commit-tree', t, *[x for q in ps for x in ('-p', q)], '-S', '-F', '-', data=want.split(b'\n\n', 1)[1], env=env).decode().strip(); signed += 1
        else: new[c] = r.run('hash-object', '-t', 'commit', '-w', '--stdin', data=want).decode().strip()
        if bare(r.read(new[c])[1]) != want: sys.exit('%s came out different from what it was: nothing moved' % c)
        if i % 100 == 0: print('  %d of %d' % (i, len(commits)), flush=True)

    size = {}   # what each takes on the disk
    for l in r.run('cat-file', '--batch-check=%(objectname) %(objectsize:disk)', data='\n'.join(gone).encode() + b'\n').decode().splitlines(): size[l.split()[0]] = int(l.split()[1])
    print('commits: %d, of them %d get a new number (%d signed again)' % (len(commits), sum(k != v for k, v in new.items()), signed))
    for p, k in KINDS.items():
        ours = [o for o, f in gone.items() if f.startswith(p)]
        print('  %-28s %4d files  %7.1f MB   %s' % (p, len(ours), sum(size[o] for o in ours) / 1e6, k))
    print('  %-28s %4d files  %7.1f MB' % ('together', len(gone), sum(size.values()) / 1e6))
    if not a.write: return

    # every commit's files against what they were: nothing but those are gone
    pairs = sorted({(r.read(o)[1][5:45], r.read(n)[1][5:45]) for o, n in new.items() if o != n}); odd = []; seen = 0
    for l in r.run('diff-tree', '-r', '--no-renames', '--name-status', '--stdin', data=b''.join(x + b' ' + y + b'\n' for x, y in pairs if x != y)).decode().splitlines():
        if '\t' not in l: continue
        s, p = l.split('\t', 1); seen += 1
        if s != 'D' or not any(p.startswith(k) for k in KINDS): odd.append(l)
    if odd: sys.exit('something else changed, nothing moved: %s' % odd[:5])
    print('compared: %d pairs of trees, %d files gone from them, nothing else touched' % (len(pairs), seen))
    r.run('update-ref', '--stdin', data=''.join('update %s %s %s\n' % (n, new[o], o) for n, _, o in refs).encode())
    with open(os.path.join(a.clone, 'slim-map.txt'), 'w') as f: f.writelines('%s %s\n' % (o, n) for o, n in new.items() if o != n)
    moved = [(n, o, new[o]) for n, _, o in refs if new[o] != o]
    print('moved: %d branches and tags (in this copy only)' % len(moved))

    # GitHub takes 2 GB in one push, and git by itself would send every file of the old commits again (4.8 GB when this was tried):
    # with a bitmap over this copy it knows that the old branches hold them already, and sends the new commits and folders alone
    r.run('repack', '-d', '-q'); r.run('multi-pack-index', 'write', '--bitmap')
    p = subprocess.Popen(r.git + ['pack-objects', '--revs', '--stdout', '--thin', '--delta-base-offset', '-q'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    p.stdin.write(''.join('%s\n^%s\n' % (q, o) for _, o, q in moved).encode()); p.stdin.close(); sent = 0
    while (got := p.stdout.read(1 << 20)):
        sent += len(got)
        if sent > 1 << 30: p.kill(); sys.exit('the push would send more than 1 GB: git does not see what GitHub has already; slim-push.sh is not written')
    # one push for all, or none: refused whole when a branch has moved since this copy was made, or when main is still guarded
    with open(os.path.join(a.clone, 'slim-push.sh'), 'w') as f:
        f.write('#!/bin/bash\n# slim-push.sh [address]: the new history to where this copy came from (the address in words: a mirror takes no list of branches by its name)\n')
        f.write('cd "$(dirname "$0")" && git push --atomic "${1:-$(git config remote.origin.url)}"' + ''.join(' \\\n  --force-with-lease=%s:%s' % (n, o) for n, o, _ in moved) + ''.join(' \\\n  %s:%s' % (q, n) for n, _, q in moved) + '\n')
    os.chmod(os.path.join(a.clone, 'slim-push.sh'), 0o755)
    print('the push would send %.1f MB: slim-push.sh' % (sent / 1e6))


if __name__ == '__main__': main()
