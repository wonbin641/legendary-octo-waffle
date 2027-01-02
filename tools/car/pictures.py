"""차의 구운 그림을 게임의 그림 파일로(차마다의 pictures.py가 부름). 들여오는 설정은 AN-2의 것과 같습니다."""
import os
import re
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
IMPORT = re.search(r"IMPORT = '''(.*?)'''", open(os.path.join(HERE, '..', 'an2', 'pictures.py'), encoding='utf-8').read(), re.S).group(1)


def put(im, path, q=None, mips=True, fix=False):
    """q: 손실 품질(없으면 그대로). mips: 멀리서 쓸 작은 그림도."""
    n = os.path.basename(path)
    if q is None:
        im.save(path, lossless=True, quality=100, method=6, exact=True)
    else:
        im.save(path, quality=int(q * 100), method=6)
    if not os.path.exists(path + '.import'):
        t = IMPORT.replace('res://art/an2/', 'res://art/%s/' % os.path.basename(os.path.dirname(os.path.abspath(path))))
        open(path + '.import', 'w').write(t % (n, 0 if q is None else 1, q or 0.9, 'true' if mips else 'false', 'true' if fix else 'false'))
    print(n, im.size, im.mode, os.path.getsize(path) // 1000, 'kB', flush=True)


def run(name, D, out, which=()):
    import camo
    import marks
    os.makedirs(out, exist_ok=True)
    for k in which or ['mask', 'camo', 'mark', 'ground']:
        p = '%s/%s_%s.webp' % (out, name, k)
        if k == 'mask':
            put(Image.fromarray(np.load(D + '/paint.npy')), p, 0.88)
        elif k == 'camo':
            put(Image.fromarray(np.round(camo.chart() * 255).astype(np.uint8)), p)
        elif k == 'mark':
            put(marks.draw(), p, fix=True)
        elif k == 'ground':                                            # (밝을수록 그늘짙음: 발칸의 것과 같음)
            put(Image.fromarray(np.round((1 - np.load(D + '/ground.npy')) * 255).astype(np.uint8)).convert('RGB'), p, 0.92)
