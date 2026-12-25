#!/usr/bin/env python3
"""악마의 속삭임의 한자 여덟 글자(關係逆轉과 시간정지의 時間停止)를 그릴 작은 글꼴 둘을 만듭니다 ((다음 버전), C-ㄷ-8, C-ㄷ-10). 게임의 다른 글꼴에는 한자가 없습니다.

    python3 tools/make_hanja_font.py <plex.woff> <yuji.woff>        (fonttools가 필요합니다: pip install fonttools)

- 원본(둘 다 SIL OFL 1.1, npm에서 받음):
  - 본문 크기로 쓰는 글자: IBM Plex Sans JP SemiBold. 패키지 @fontsource/ibm-plex-sans-jp@5.3.2 의
    files/ibm-plex-sans-jp-japanese-600-normal.woff
  - 크게 쓰는 붓글씨: Yuji Boku. 패키지 @fontsource/yuji-boku@5.3.2 의 files/yuji-boku-japanese-400-normal.woff
  - 다른 파일이면 아래 SHA로 알아보고 멈춥니다.
- 결과: godot/fonts/yarrhanja_text.ttf 와 yarrhanja_brush.ttf (여덟 글자씩, 4 KB와 10 KB쯤). 고친 글꼴이라 이름을 바꿉니다
  (Plex는 OFL의 예약된 이름). 저작권과 라이선스 글은 godot/fonts/yarrhanja_OFL.txt에 있습니다.
- 스크립트의 글에 다른 한자를 쓰면 WANT에 더해 다시 만듭니다. 빠진 한자는 tests/run.gd(-- --only=font)가 알려 줍니다.
"""
import hashlib, os, sys
from fontTools import subset

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WANT = '關係逆轉時間停止'
OFL = ('This Font Software is licensed under the SIL Open Font License, Version 1.1.', 'https://openfontlicense.org')
FONTS = [
    ('yarrhanja_text.ttf', 'Yarr Hanja', 'Copyright 2018 IBM Corp. All rights reserved.', '245f5d3c89c93b529cd3728210b1077ccc4caab68608c5e92b86080eaef2f776'),
    ('yarrhanja_brush.ttf', 'Yarr Hanja Brush', 'Copyright 2021 The Yuji Project Authors (https://github.com/Kinutafontfactory/Yuji)', '77ba69e3c1c35cb81e8db42f8f8da904035534c015f48dd620101d45f2f3dcb7'),
]

def cut(src, out, name, copyright):
    o = subset.Options(); o.layout_features = []; o.name_IDs = ['*']; o.notdef_outline = True; o.hinting = False; o.flavor = None; o.recalc_bounds = True
    font = subset.load_font(src, o); have = font.getBestCmap(); missing = [c for c in WANT if ord(c) not in have]
    if missing: sys.exit('%s: 없는 글자 %s' % (src, ''.join(missing)))
    s = subset.Subsetter(o); s.populate(unicodes=[ord(c) for c in WANT]); s.subset(font)
    n = font['name']; n.names = []
    for i, t in ((0, copyright), (1, name), (2, 'Regular'), (3, name + ' 1.0'), (4, name), (5, 'Version 1.000'), (6, name.replace(' ', '')), (13, OFL[0]), (14, OFL[1])): n.setName(t, i, 3, 1, 0x409)
    path = os.path.join(ROOT, 'godot', 'fonts', out); subset.save_font(font, path, o)
    print('%s: %d bytes, %s' % (os.path.relpath(path, ROOT), os.path.getsize(path), WANT))

def main():
    if len(sys.argv) != 1 + len(FONTS): sys.exit(__doc__)
    for src, (out, name, copyright, sha) in zip(sys.argv[1:], FONTS):
        got = hashlib.sha256(open(src, 'rb').read()).hexdigest()
        if got != sha: sys.exit('%s: 적어 둔 원본과 다릅니다 (sha256 %s)' % (src, got))
        cut(src, out, name, copyright)

if __name__ == '__main__':
    main()
