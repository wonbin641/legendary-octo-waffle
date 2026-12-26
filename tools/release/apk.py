#!/usr/bin/env python3
"""안드로이드 앱(APK)을 어디서 만들어도 바이트까지 같게 하고, 서명 키가 없는 곳에서도 이미 해 둔 서명을 붙이게 합니다 (1.107.0).

  python3 -I tools/release/apk.py sort <서명 전 APK> <YYYY-MM-DD>          안의 파일을 이름 순으로, 날짜는 모두 그 날로 다시 놓음
  python3 -I tools/release/apk.py take <서명 전 APK> <서명한 APK> <서명>     서명한 APK에서 서명만 떼어 적음(다시 붙이면 서명한 것과 같은지도 봄)
  python3 -I tools/release/apk.py put <서명 전 APK> <서명> <APK>           서명을 붙임
  python3 -I tools/release/apk.py list <APK>                            안의 파일마다 해시·크기·이름을 한 줄씩 적음(다를 때 견주어 보려고)

앱은 150 MB라 저장소에 넣을 수 없고(GitHub는 파일 하나에 100 MB까지), 클라우드 세션은 릴리스에 올릴 수 없습니다. 그래서 설치 파일처럼 GitHub의
컴퓨터가 만들어 릴리스에 올리는데, 서명 키(비공개 저장소에만 있음)는 그곳에 보내지 않습니다. 이 컴퓨터가 서명하고, 서명(APK의 'APK Signing Block':
서명 방식 v2·v3이 파일들과 목록 사이에 두는 수 KB, 누구나 받는 APK에 들어 있는 것이라 비밀이 아님)만 저장소에 넣습니다(tools/release/apk.sig).
서명은 앱의 모든 바이트에 대한 것이라, GitHub의 컴퓨터가 바이트까지 같은 앱을 만들었을 때만 맞습니다.
sort: Godot는 안의 파일마다 만든 시각을 적고, 묶음의 파일 목록과 고유 번호 목록의 차례는 디스크가 파일을 늘어놓는 차례입니다(pack.py의 첫머리).
둘을 모두 없앱니다. 번호 목록은 압축하지 않고 넣습니다(압축은 컴퓨터의 zlib마다 다를 수 있음)."""
import binascii, hashlib, runpy, os, struct, sys

UIDS, LIST = 'assets/.godot/uid_cache.bin', 'assets/assets.sparsepck'

def parts(d):
    """where the list of files (the central directory) begins, where it ends, and each file: its name, its entry in that list, its bytes as they lie there"""
    end = d.rfind(b'PK\5\6'); n, = struct.unpack_from('<H', d, end + 10); size, at = struct.unpack_from('<2I', d, end + 12); o = at; r = []
    assert end >= 0 and end + 22 == len(d) and o + size == end, 'not laid as this knows'
    for _ in range(n):
        s = struct.unpack_from('<I6H3I5H2I', d, o); name = d[o + 46:o + 46 + s[10]]; o += 46 + s[10] + s[11] + s[12]; q = struct.unpack_from('<I5H3I2H', d, s[16])
        assert s[0] == 0x02014b50 and q[0] == 0x04034b50 and s[3] in (0, 0x800) and not s[12], (name, 'is not laid as this knows'); b = s[16] + 30 + q[9] + q[10]; r.append((name, s, d[b:b + s[8]]))
    assert o == end; return at, end, r

def listed(d, uid):
    """the list of the game's files (Godot's pack without the files in it) in the order of the names, the numbers' new sum in it"""
    assert d[:4] == b'GDPC'; o, = struct.unpack_from('<Q', d, 32); n, = struct.unpack_from('<I', d, o); head = d[:o + 4]; o += 4; q = []
    for _ in range(n):
        l, = struct.unpack_from('<I', d, o); e = bytearray(d[o:o + 4 + l + 36]); o += len(e); name = bytes(e[4:4 + l]).rstrip(b'\0')
        if b'assets/' + name == UIDS.encode(): e[4 + l + 16:4 + l + 32] = hashlib.md5(uid).digest()
        q.append((name, bytes(e)))
    assert o == len(d) and len({k for k, _ in q}) == n; return head + b''.join(e for _, e in sorted(q))

def plain(s, b):
    import zlib
    return b if s[4] == 0 else zlib.decompress(b, -15)

def sort(path, day):
    d = open(path, 'rb').read(); _, _, r = parts(d); y, m, t = map(int, day.split('-')); date = (y - 1980) << 9 | m << 5 | t; numbers = runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pack.py'), run_name='pack')['numbers']
    uid = numbers(plain(*[(s, b) for k, s, b in r if k == UIDS.encode()][0])); out = bytearray(); cd = bytearray(); assert len({k for k, _, _ in r}) == len(r)
    for k, s, b in sorted(r, key=lambda e: e[0]):
        how, crc, long = s[4], s[7], s[9]
        if k == UIDS.encode(): b = uid; how = 0
        if k == LIST.encode(): assert how == 0; b = listed(b, uid)
        if k in (UIDS.encode(), LIST.encode()): crc = binascii.crc32(b); long = len(b)
        step = 16384 if k.endswith(b'.so') else 4; pad = -(len(out) + 30 + len(k)) % step if how == 0 else 0   # (what is not squeezed has to begin at a multiple of four, a library at a memory page's: Android reads them where they lie)
        at = len(out); out += struct.pack('<I5H3I2H', 0x04034b50, s[2], s[3], how, 0, date, crc, len(b), long, len(k), pad) + k + bytes(pad) + b
        cd += struct.pack('<I6H3I5H2I', 0x02014b50, s[1], s[2], s[3], how, 0, date, crc, len(b), long, len(k), 0, 0, 0, s[14], s[15], at) + k
    open(path, 'wb').write(out + cd + struct.pack('<I4H2IH', 0x06054b50, 0, 0, len(r), len(r), len(cd), len(out), 0))

def put(bare, sig):
    at, end, _ = parts(bare); return bare[:at] + sig + bare[at:end + 16] + struct.pack('<I', at + len(sig)) + bare[end + 20:]

def take(bare, done):
    at, _, _ = parts(bare); to, _, _ = parts(done); sig = done[at:to]
    assert sig.endswith(b'APK Sig Block 42') and put(bare, sig) == done, 'the signed file is not the unsigned one with a signature put in'; return sig

def main(a):
    rd = lambda p: open(p, 'rb').read()
    if a[:1] == ['sort'] and len(a) == 3: sort(a[1], a[2])
    elif a[:1] == ['take'] and len(a) == 4: q = take(rd(a[1]), rd(a[2])); open(a[3], 'wb').write(q); print('the signature: %d bytes' % len(q))
    elif a[:1] == ['put'] and len(a) == 4: q = put(rd(a[1]), rd(a[2])); open(a[3], 'wb').write(q)
    elif a[:1] == ['list'] and len(a) == 2: [print(hashlib.md5(b).hexdigest()[:10], len(b), k.decode()) for k, _, b in parts(rd(a[1]))[2]]
    else: sys.exit(__doc__)

if __name__ == '__main__': main(sys.argv[1:])
