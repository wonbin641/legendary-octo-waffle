#!/usr/bin/env python3
"""게임 묶음(index.pck, 또는 묶음을 품은 실행 파일)을 다룹니다 (1.102.0).

  python3 -I tools/release/pack.py sort <묶음>...            묶음 안의 파일과 고유 번호 목록(.godot/uid_cache.bin)을 이름 순으로 다시 놓음
  python3 -I tools/release/pack.py diff <시험한 묶음> <다른 묶음>   서로 다른 파일을 알려 줌
  python3 -I tools/release/pack.py list <묶음>                 묶음 안의 파일마다 해시·크기·이름을 한 줄씩 적음(1.105.0)

sort: Godot는 내보내기에서 뺀 파일(export_presets.cfg의 exclude_filter)을 두 목록(묶음에 넣을 파일, 파일의 번호)에서 하나씩 지우고 빈자리를 맨
끝의 것으로 채웁니다. 지우는 차례는 디스크가 폴더 안의 파일을 늘어놓는 차례라 컴퓨터마다 다르고, 그래서 같은 코드에서도 파일이 놓인 자리와
번호 목록의 차례가 다른 묶음이 나왔습니다(1.102.0의 첫 릴리스가 이것 때문에 멈춤). 게임은 차례를 보지 않으니, 내보낸 뒤 이름 순으로 놓으면
어디서 만들어도 바이트까지 같은 묶음이 됩니다. 크기는 그대로입니다.
diff, list: GitHub의 컴퓨터가 시험한 것과 다른 파일을 만들었을 때 무엇이 달라졌는지 찾는 데 씁니다. release.sh의 check가 GitHub의 기록에 list를
남기니, 이 컴퓨터의 묶음도 list로 적어 둘을 견줍니다(1.104.1까지는 저장소의 웹판과 diff로 견주었음)."""
import hashlib, struct, sys

UIDS = '.godot/uid_cache.bin'

def load(path):
    """the whole file, where its files' bytes begin, and for each file in its pack: where it is, how long, where its entry in the list stands, its bytes"""
    d = open(path, 'rb').read(); at = 0 if d[:4] == b'GDPC' else len(d) - 12 - struct.unpack_from('<Q', d, len(d) - 12)[0]
    assert d[at:at + 4] == b'GDPC', path + ' has no Godot pack'
    ver, = struct.unpack_from('<I', d, at + 4); flags, = struct.unpack_from('<I', d, at + 20); base, = struct.unpack_from('<Q', d, at + 24)
    o = at + struct.unpack_from('<Q', d, at + 32)[0] if ver >= 3 else at + 96   # (since pack 3 the list of files stands at the end)
    if flags & 2: base += at
    n, = struct.unpack_from('<I', d, o); o += 4; r = {}
    for _ in range(n):
        l, = struct.unpack_from('<I', d, o); o += 4; name = d[o:o + l].rstrip(b'\0').decode(); o += l
        off, size = struct.unpack_from('<2Q', d, o); r[name] = (base + off, size, o, d[base + off:base + off + size]); o += 36
    return d, base, r

def numbers(d):
    """the list of the files' numbers, in the order of the names (each: the number, how long its path is, the path)"""
    n, = struct.unpack_from('<I', d); o = 4; q = []
    for _ in range(n):
        l, = struct.unpack_from('<i', d, o + 8); q.append((d[o + 12:o + 12 + l], d[o:o + 12 + l])); o += 12 + l
    assert o == len(d) and len({k for k, _ in q}) == n, 'not the list of numbers this knows'
    return d[:4] + b''.join(e for _, e in sorted(q))

def sort(path):
    d, base, r = load(path); new = bytearray(d); q = sorted(r.items(), key=lambda e: e[1][0]); step = 16
    ends = [e[1][0] for e in q[1:]] + [None]; first = q[0][1][0]; last = q[-1][1][0] + q[-1][1][1]
    for (k, (at, size, _, _)), end in zip(q, ends): assert end is None or end == first + -(-(at + size - first) // step) * step, k + ' is not laid as this knows'
    at = first; full = first + sum(-(-e[1][1] // step) * step for e in q); keep = d[last:full]; assert not any(keep), 'something lies behind the last file'
    for k in sorted(r):
        size, entry, b = r[k][1:]; long = -(-size // step) * step
        if k == UIDS: b = numbers(b); new[entry + 16:entry + 32] = hashlib.md5(b).digest()
        new[at:at + long] = b + bytes(long - size); struct.pack_into('<Q', new, entry, at - base); at += long
    assert at == full and len(new) == len(d) and new[full:full + 4] == d[full:full + 4]
    open(path, 'wb').write(new)

def diff(one, two):
    (_, _, a), (_, _, b) = load(one), load(two); print('files: %d and %d' % (len(a), len(b)))
    for t, x, y in (('only in the first', a, b), ('only in the second', b, a)):
        q = [k for k in x if k not in y]
        if q: print('%s (%d): %s' % (t, len(q), ', '.join(q[:20])))
    df = [k for k in a if k in b and a[k][3] != b[k][3]]; print('%d differ' % len(df))
    for k in df[:40]:
        x, y = a[k][3], b[k][3]; m = min(len(x), len(y)); first = next((i for i in range(m) if x[i] != y[i]), m)
        print('  %s: %d and %d bytes, the same up to byte %d; %s / %s' % (k, len(x), len(y), first, x[first:first + 12].hex(), y[first:first + 12].hex()))
    if set(a) == set(b):
        if list(a) != list(b): print('the list of files is in another order')
        if sorted(a, key=lambda k: a[k][0]) != sorted(b, key=lambda k: b[k][0]): print('the files lie in another order in the pack')

if __name__ != '__main__': pass   # (apk.py takes numbers() from here)
elif sys.argv[1:2] == ['sort']: [sort(p) for p in sys.argv[2:]]
elif sys.argv[1:2] == ['diff']: diff(sys.argv[2], sys.argv[3])
elif sys.argv[1:2] == ['list']: [print(hashlib.md5(e[3]).hexdigest()[:10], e[1], k) for k, e in sorted(load(sys.argv[2])[2].items())]
else: sys.exit(__doc__)
