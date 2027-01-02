"""구운 그림을 게임의 그림 파일로: python pictures.py <일터> <godot/art/biho> [mask camo mark ground wear]"""
import os
import re
import sys
import numpy as np
from PIL import Image
import camo
import form
import marks
import wear

sys.path.insert(0, form.HERE)
_an2 = open(os.path.join(form.HERE, '..', 'an2', 'pictures.py'), encoding='utf-8').read()
IMPORT = re.search(r"IMPORT = '''(.*?)'''", _an2, re.S).group(1).replace('res://art/an2/', 'res://art/biho/')      # (들여오는 설정은 AN-2의 것과 같음)


def put(im, path, q=None, mips=True, fix=False):
    """q: 손실 품질(없으면 그대로). mips: 멀리서 쓸 작은 그림도."""
    n = os.path.basename(path)
    if q is None:
        im.save(path, lossless=True, quality=100, method=6, exact=True)
    else:
        im.save(path, quality=int(q * 100), method=6)
    if not os.path.exists(path + '.import'):
        open(path + '.import', 'w').write(IMPORT % (n, 0 if q is None else 1, q or 0.9, 'true' if mips else 'false', 'true' if fix else 'false'))
    print(n, im.size, im.mode, os.path.getsize(path) // 1000, 'kB', flush=True)


def chart(D):
    """위장 무늬 지도(빨강 갈색, 초록 검정, 파랑 모래색)와, 비치는 정도의 칸에 포탑이 갑판에 드리우는 그늘(가로가 z, 세로가 x; 포탑 축이 가운데)."""
    m = camo.chart(camo.run())
    a = np.load(D + '/roof.npy')
    a = np.asarray(Image.fromarray(np.round(np.clip(a, 0, 1) * 255).astype(np.uint8)).resize((form.MAP[0], form.MAP[1]), Image.BICUBIC), np.float32) / 255
    return Image.fromarray(np.round(np.dstack([m, a]) * 255).astype(np.uint8), 'RGBA')


if __name__ == '__main__':
    D, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    for k in sys.argv[3:] or ['mask', 'camo', 'mark', 'ground', 'wear']:
        p = '%s/biho_%s.webp' % (out, k)
        if k == 'mask':
            put(Image.fromarray(np.load(D + '/paint.npy')), p, 0.90)
        elif k == 'camo':
            put(chart(D), p, fix=False)
        elif k == 'mark':
            put(marks.draw(), p, fix=True)
        elif k == 'wear':                                              # (잔 흠집: 어디에나 이어 붙음)
            wear.main(D + '/wear.png')
            put(Image.open(D + '/wear.png'), p, 0.88)
        elif k == 'ground':                                            # (밝을수록 그늘짙음: 발칸의 것과 같음)
            put(Image.fromarray(np.round((1 - np.load(D + '/ground.npy')) * 255).astype(np.uint8)).convert('RGB'), p, 0.92)
