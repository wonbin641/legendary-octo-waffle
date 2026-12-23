"""지도와 구운 그림을 게임의 그림 파일로: python pictures.py <일터> <godot/art/an2> [mask camo lines index mark]"""
import os
import sys
import numpy as np
from PIL import Image
import form
import marks
import skin

HERE = form.HERE
IMPORT = '''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://art/an2/%s"

[params]

compress/mode=%d
compress/high_quality=false
compress/lossy_quality=%.2f
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=%s
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=%s
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
'''


def put(im, path, q=None, mips=True, fix=False):
    """q: 손실 품질(없으면 그대로). mips: 멀리서 쓸 작은 그림도(자리만 적힌 지도는 섞이면 안 되므로 없음)."""
    n = os.path.basename(path)
    if q is None:
        im.save(path, lossless=True, quality=100, method=6, exact=True)
    else:
        im.save(path, quality=int(q * 100), method=6)
    if not os.path.exists(path + '.import'):
        open(path + '.import', 'w').write(IMPORT % (n, 0 if q is None else 1, q or 0.9, 'true' if mips else 'false', 'true' if fix else 'false'))
    print(n, im.size, im.mode, os.path.getsize(path) // 1000, 'kB', flush=True)


if __name__ == '__main__':
    D, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    for k in sys.argv[3:] or ['mask', 'camo', 'lines', 'index', 'mark']:
        p = '%s/an2_%s.webp' % (out, k)
        if k == 'mask':
            put(Image.fromarray(np.load(D + '/paint.npy')), p, 0.90)
        elif k == 'camo':
            put(Image.open(os.path.join(HERE, 'camo.png')), p, fix=False)
        elif k == 'lines':
            put(Image.fromarray(skin.run(), 'RGBA'), p, mips=False)
        elif k == 'index':
            put(Image.fromarray(skin.index()).convert('RGB'), p, mips=False)
        elif k == 'mark':
            put(marks.draw(), p, fix=True)
