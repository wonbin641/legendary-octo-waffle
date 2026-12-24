"""지도와 구운 그림을 게임의 그림 파일로: SAETBYOL=s4 python pictures.py <일터> <godot/art/saetbyol> [mask lines mark]   (mark는 두 드론이 함께 쓰는 한 장)"""
import importlib.util
import os
import sys
import numpy as np
from PIL import Image
import form
import marks
import skin

_s = importlib.util.spec_from_file_location('an2_pictures', os.path.join(form.HERE, '..', 'an2', 'pictures.py'))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
_m.IMPORT = _m.IMPORT.replace('res://art/an2/', 'res://art/saetbyol/')

if __name__ == '__main__':
    D, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    for k in sys.argv[3:] or ['mask', 'lines', 'mark']:
        if k == 'mask':
            # 손실 압축은 색을 두 픽셀에 하나만 담아, 펼친 조각의 가장자리마다 옆 조각의 값이 번져 금이 간 것처럼 보였음. 셋마다 하나의
            # 값만 남기고(눈에 띄지 않음) 손실 없이 담으면 크기는 절반쯤 늘 뿐
            _m.put(Image.fromarray((np.round(np.load(D + '/paint.npy') / 3.0) * 3).clip(0, 255).astype(np.uint8)), '%s/%s_mask.webp' % (out, form.KIND))
        elif k == 'lines':
            _m.put(Image.fromarray(skin.run()[0], 'RGBA'), '%s/%s_lines.webp' % (out, form.KIND), mips=False)
        else:
            _m.put(marks.draw(), '%s/mark.webp' % out, fix=True)
