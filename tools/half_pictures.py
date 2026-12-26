#!/usr/bin/env python3
"""모델의 그림을 절반 크기로 한 벌 더 만듭니다 (1.107.0): half_pictures.py <그림.webp>...  ->  그 옆의 <그림>_s.webp 와 그 .import

웹판(GitHub는 파일 하나에 100 MB까지)과 안드로이드 앱(휴대폰)에는 큰 그림 대신 이것만 담고(godot/export_presets.cfg의 exclude_filter),
설치 파일로 하는 게임도 그래픽이 낮음이면 이것을 씁니다(그래픽 메모리가 4분의 1). 고르는 것은 Gfx.pic. 큰 그림을 새로 만들면 이것도 다시 만듭니다:
  python3 tools/half_pictures.py godot/art/patrol/patrol_{col,nrm,mat}.webp godot/art/drone/drone_{col,nrm,mat}.webp godot/art/{saber/saber,rhino/rhino}_bump.webp
색과 동물·사람의 주름(bump: 큰 그림도 손실)은 손실 webp로, 결(기울기 r·g, 그늘 b)과 재질(거칠기 r, 금속 g, 빛나는 곳 b)은 눈금만 조금 굵게 하고 무손실로 둡니다(까닭은 tools/drone/pictures.py).
들여오는 설정은 큰 그림의 것 그대로이고, 번호(uid)만 새로 받습니다(한 번 받은 번호는 그대로). 만든 뒤 godot --import 를 한 번 돌립니다."""
import os, re, sys
import numpy as np
from PIL import Image

def steps(a, s, c): return np.clip(np.round((a - c) / s) * s + c, 0, 255)

for path in sys.argv[1:]:
    a = np.asarray(Image.open(path).convert('RGB')).astype(np.float64); h = (a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4
    stem = path[:-len('.webp')]; to = stem + '_s.webp'; kind = stem.rsplit('_', 1)[1]
    if kind == 'nrm': h = np.dstack([steps(h[..., 0], 3, 128), steps(h[..., 1], 3, 128), steps(h[..., 2], 8, 255)])
    if kind == 'mat': h = np.dstack([steps(h[..., 0], 6, 0), steps(h[..., 1], 8, 255), h[..., 2]])
    im = Image.fromarray(np.clip(np.round(h), 0, 255).astype(np.uint8))
    if kind in ('col', 'bump'): im.save(to, quality=93, method=6)
    else: im.save(to, lossless=True, quality=100, method=6)
    t = open(path + '.import', encoding='utf-8').read(); name = os.path.basename(stem); own = to + '.import'
    uid = re.search(r'uid="uid://\w+"\n', open(own, encoding='utf-8').read()) if os.path.exists(own) else None
    t = re.sub(r'uid="uid://\w+"\n', uid.group(0) if uid else '', t); t = re.sub(r'path="[^"]*"\n', '', t); t = re.sub(r'dest_files=.*\n', '', t); t = t.replace(name + '.webp', name + '_s.webp')
    open(own, 'w', encoding='utf-8').write(t); print(to, im.size, os.path.getsize(path), '->', os.path.getsize(to), 'bytes')
