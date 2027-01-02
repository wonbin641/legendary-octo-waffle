#!/usr/bin/env python3
"""모델의 그림을 절반 크기로 한 벌 더 만듭니다 (1.107.0): half_pictures.py <그림.webp>...  ->  그 옆의 <그림>_s.webp 와 그 .import

웹판(GitHub는 파일 하나에 100 MB까지)과 안드로이드 앱(휴대폰)에는 큰 그림 대신 이것만 담고(godot/export_presets.cfg의 exclude_filter),
설치 파일로 하는 게임도 그래픽이 낮음이면 이것을 씁니다(그래픽 메모리가 4분의 1). 고르는 것은 Gfx.pic. 큰 그림을 새로 만들면 이것도 다시 만듭니다:
  python3 tools/half_pictures.py godot/art/patrol/patrol_{col,nrm,mat}.webp godot/art/drone/drone_{col,nrm,mat}.webp godot/art/{saber/saber,rhino/rhino}_bump.webp
색과 동물·사람의 주름(bump: 큰 그림도 손실)은 손실 webp로, 결(기울기 r·g, 그늘 b)과 재질(거칠기 r, 금속 g, 빛나는 곳 b)은 눈금만 조금 굵게 하고 무손실로 둡니다(까닭은 tools/drone/pictures.py).
들여오는 설정은 큰 그림의 것 그대로이고, 번호(uid)만 새로 받습니다(한 번 받은 번호는 그대로). 만든 뒤 godot --import 를 한 번 돌립니다.

최종장의 것(1.110.0): python3 tools/half_pictures.py godot/art/vulcan/vulcan_{mask,label}.webp godot/art/an2/an2_{mask,camo,mark}.webp godot/art/saetbyol/{s4_mask,s9_mask,mark}.webp \
  godot/art/singung/{singung_mask,singung_label,gunner_mask,gunner_skin,helper_mask,helper_skin}.webp godot/art/troops/{airman_mask,airman_skin,para_mask,para_skin}.webp godot/art/airbase/sky.webp godot/art/biho/biho_{mask,camo,mark}.webp
스테이지 3의 고릴라(1.121.0; 털빛 coat도 손실): python3 tools/half_pictures.py godot/art/gorilla/gorilla_{coat,bump}.webp
최종장의 그림들은 큰 그림이 손실이면 손실로, 무손실이면 무손실로 두고, 넷째 칸(alpha)도 함께 줄입니다. 글씨와 표식(label, mark)의 넷째 칸은 '얼마나 덮는지'라
색을 그만큼씩 무겁게 쳐서 섞고(빈 곳의 색이 글씨 가장자리에 번지지 않게), 나머지의 넷째 칸은 그냥 숫자라 그대로 평균을 냅니다."""
import os, re, sys
import numpy as np
from PIL import Image

def steps(a, s, c): return np.clip(np.round((a - c) / s) * s + c, 0, 255)

for path in sys.argv[1:]:
    im0 = Image.open(path); stem = path[:-len('.webp')]; to = stem + '_s.webp'; kind = re.split(r'[_/]', stem)[-1]; own = kind in ('mask', 'label', 'camo', 'mark', 'skin', 'sky', 'wear')
    a = np.asarray(im0 if own and im0.mode == 'RGBA' else im0.convert('RGB')).astype(np.float64); four = lambda q: (q[0::2, 0::2] + q[1::2, 0::2] + q[0::2, 1::2] + q[1::2, 1::2]) / 4; h = four(a)
    if kind in ('label', 'mark'): w = four(a[..., 3:]); h[..., :3] = np.where(w > 0, four(a[..., :3] * a[..., 3:]) / np.maximum(w, 1e-9), h[..., :3])
    if kind == 'nrm': h = np.dstack([steps(h[..., 0], 3, 128), steps(h[..., 1], 3, 128), steps(h[..., 2], 8, 255)])
    if kind == 'mat': h = np.dstack([steps(h[..., 0], 6, 0), steps(h[..., 1], 8, 255), h[..., 2]])
    im = Image.fromarray(np.clip(np.round(h), 0, 255).astype(np.uint8))
    if kind in ('col', 'bump', 'coat') or own and b'VP8L' not in open(path, 'rb').read(64): im.save(to, quality=93, method=6)
    elif own: im.save(to, lossless=True, quality=100, method=6, exact=True)
    else: im.save(to, lossless=True, quality=100, method=6)
    t = open(path + '.import', encoding='utf-8').read(); name = os.path.basename(stem); own = to + '.import'
    uid = re.search(r'uid="uid://\w+"\n', open(own, encoding='utf-8').read()) if os.path.exists(own) else None
    t = re.sub(r'uid="uid://\w+"\n', uid.group(0) if uid else '', t); t = re.sub(r'path="[^"]*"\n', '', t); t = re.sub(r'dest_files=.*\n', '', t); t = t.replace(name + '.webp', name + '_s.webp')
    open(own, 'w', encoding='utf-8').write(t); print(to, im.size, os.path.getsize(path), '->', os.path.getsize(to), 'bytes')
