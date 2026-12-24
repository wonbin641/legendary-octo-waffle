"""그림 세 장(색, 결, 재질)을 게임이 읽는 webp로: pictures.py <만든 폴더> <게임의 art/drone 폴더>

색은 손실 webp(품질 96)로 둡니다. 결(기울기 r·g, 그늘 b)과 재질(거칠기 r, 금속 g, 빛나는 곳 b)은 칸마다 다른 값이라
손실 webp로는 색차를 반으로 줄이면서 칸끼리 번집니다(렌즈만 빛나야 하는데 모터까지 붉게 번졌음). 그래서 값의 눈금만
조금 굵게(기울기 2/255, 그늘 4/255, 재질 3/255) 하고 무손실로 둡니다. 들여오는 설정(.import)도 같은 까닭으로 무손실입니다."""
import os, re, sys
import numpy as np
from PIL import Image

SRC, OUT = sys.argv[1], sys.argv[2]
IMPORT = '''[remap]

importer="texture"
type="CompressedTexture2D"
metadata={
"vram_texture": false
}

[deps]

source_file="res://art/drone/%s.webp"

[params]

compress/mode=%d
compress/high_quality=false
compress/lossy_quality=%s
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
'''

def steps(a, s, c): return np.clip(np.round((a - c) / s) * s + c, 0, 255)

for name in ('drone_col', 'drone_nrm', 'drone_mat'):
    a = np.asarray(Image.open(os.path.join(SRC, name + '.png')).convert('RGB')).astype(np.int32); to = os.path.join(OUT, name + '.webp')
    if name == 'drone_nrm': a = np.dstack([steps(a[..., 0], 2, 128), steps(a[..., 1], 2, 128), steps(a[..., 2], 4, 255)])
    if name == 'drone_mat': a = np.dstack([steps(a[..., 0], 3, 0), steps(a[..., 1], 3, 255), a[..., 2]])
    im = Image.fromarray(a.astype(np.uint8)); lossy = name == 'drone_col'
    if lossy: im.save(to, quality=96, method=6)
    else: im.save(to, lossless=True, quality=100, method=6)
    b = np.asarray(Image.open(to).convert('RGB')).astype(np.int32)
    imp = to + '.import'; uid = re.search(r'uid="uid://\w+"\n', open(imp).read()) if os.path.exists(imp) else None   # (한 번 받은 번호는 그대로)
    t = IMPORT % (name, 1 if lossy else 0, '0.9' if lossy else '0.94')   # (색의 그림은 1.103.0부터 0.9: 묶음의 크기)
    if uid: t = t.replace('type="CompressedTexture2D"\n', 'type="CompressedTexture2D"\n' + uid.group(0))
    open(imp, 'w').write(t); print(name, im.size, os.path.getsize(to), 'bytes, off by', np.sqrt(((b - a) ** 2).mean((0, 1))).round(2))
