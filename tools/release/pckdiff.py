#!/usr/bin/env python3
"""두 게임 묶음(index.pck, 또는 묶음을 품은 .exe)에서 서로 다른 파일을 알려 줍니다 (1.102.0).
릴리스를 만드는 GitHub의 컴퓨터가 시험한 것과 다른 파일을 만들었을 때 release.sh의 check가 부릅니다: 무엇이 달라졌는지 알아야 고칩니다.
  python3 -I tools/release/pckdiff.py <시험한 묶음> <새로 만든 묶음>"""
import struct, sys

def load(path):
    d = open(path, 'rb').read(); at = 0 if d[:4] == b'GDPC' else len(d) - 12 - struct.unpack_from('<Q', d, len(d) - 12)[0]
    assert d[at:at + 4] == b'GDPC', path + ' has no Godot pack'
    ver, = struct.unpack_from('<I', d, at + 4); flags, = struct.unpack_from('<I', d, at + 20); base, = struct.unpack_from('<Q', d, at + 24); o = at + 32
    o = at + struct.unpack_from('<Q', d, o)[0] if ver >= 3 else o + 64   # (since pack 3 the list of files stands at the end)
    if flags & 2: base += at
    n, = struct.unpack_from('<I', d, o); o += 4; r = {}
    for _ in range(n):
        l, = struct.unpack_from('<I', d, o); o += 4; name = d[o:o + l].rstrip(b'\0').decode(); o += l
        off, size = struct.unpack_from('<2Q', d, o); md5 = d[o + 16:o + 32]; o += 36; r[name] = (size, md5, d[base + off:base + off + size])
    return r

a, b = load(sys.argv[1]), load(sys.argv[2])
print('files: %d and %d' % (len(a), len(b)))
for t, x, y in (('only in the first', a, b), ('only in the second', b, a)):
    q = [k for k in x if k not in y]
    if q: print('%s (%d): %s' % (t, len(q), ', '.join(q[:20])))
df = [k for k in a if k in b and a[k][1] != b[k][1]]; print('%d differ' % len(df))
for k in df[:40]:
    x, y = a[k][2], b[k][2]; m = min(len(x), len(y)); first = next((i for i in range(m) if x[i] != y[i]), m)
    print('  %s: %d and %d bytes, the same up to byte %d; %s / %s' % (k, len(x), len(y), first, x[first:first + 12].hex(), y[first:first + 12].hex()))
if list(a) != list(b) and set(a) == set(b): print('the same files in another order')
