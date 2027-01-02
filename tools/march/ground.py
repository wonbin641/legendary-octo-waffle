"""최종장3 「두돈반 북진」의 땅 그림: 실물을 찍은 바닥 열여섯(Poly Haven, CC0)을 한 장(4 x 4)에 모읍니다. 게임은 이 한 장을 열여섯 겹으로 읽습니다.

    python ground.py <받은 곳(surfaces)> <나올 곳>

나오는 것: ground.webp(4096, 빛깔; 얼룩이 되풀이되어 보이지 않게 큰 밝기 차이를 고르게 함), ground_n.webp(4096, 빨강·초록 = 겉이 기운 쪽,
파랑 = 높이, 불투명도 = 거칠기를 255에서 뺀 것 대신 따로 담지 않고 파랑의 위 절반에), 낮음에 쓰는 절반 크기 ground_s, ground_n_s.
겹의 차례는 godot/scripts/final/marchart.gd의 LAYER와 같아야 합니다.
"""
import os
import subprocess
import sys
import cv2
import numpy as np
from PIL import Image

# 이름, 밝기(0..1, 게임이 곱하는 바탕), 채도, 빛깔, 큰 얼룩을 고르게 하는 정도
LAYERS = [
    ('forest_leaves_04', 1.00, 1.00, (1.0, 1.0, 1.0), .6),          # 0 솔잎과 잎이 깔린 숲 바닥
    ('forrest_ground_01', 1.00, 1.00, (1.0, 1.0, 1.0), .6),         # 1 이끼 낀 숲 바닥
    ('forest_ground_04', 1.00, 1.00, (1.0, 1.0, 1.0), .5),          # 2 흙길(잔돌)
    ('rocky_trail', 1.00, 1.00, (1.0, 1.0, 1.0), .5),               # 3 잿빛 자갈
    ('ganges_river_pebbles', 1.00, .9, (1.0, 1.0, 1.0), .3),        # 4 강의 조약돌
    ('rocks_ground_01', 1.00, 1.0, (1.0, 1.0, 1.0), .4),            # 5 굵은 자갈
    ('brown_mud_02', 1.00, 1.00, (1.0, 1.0, 1.0), .6),              # 6 진흙
    ('gravelly_sand', 1.00, 1.00, (1.0, 1.0, 1.0), .7),             # 7 모래
    ('rocky_trail_02', 1.00, 1.00, (1.0, 1.0, 1.0), .5),            # 8 마른 자갈길
    ('snow_02', .84, .5, (1.0, 1.0, 1.0), .6),                     # 9 눈
    ('snow_floor', .76, .5, (1.0, 1.0, 1.0), .6),                  # 10 다져진 눈
    ('rock_face_03', 1.00, 1.00, (1.0, 1.0, 1.0), .5),              # 11 벼랑
    ('cliff_side', 1.00, 1.00, (1.0, 1.0, 1.0), .5),                # 12 결이 진 벼랑
    ('aerial_grass_rock', 1.00, 1.00, (1.0, 1.0, 1.0), .6),         # 13 풀밭
    ('aerial_rocks_02', 1.00, 1.00, (1.0, 1.0, 1.0), .6),           # 14 먼 바위
    ('brown_mud_03', 1.00, 1.00, (1.0, 1.0, 1.0), .6),              # 15 젖은 진흙
]
N = 1024


def read(p, grey=False):
    a = cv2.imread(p, cv2.IMREAD_GRAYSCALE if grey else cv2.IMREAD_COLOR)
    if a.shape[0] != N:
        a = cv2.resize(a, (N, N), interpolation=cv2.INTER_AREA)
    return a.astype(np.float32) / 255 if grey else a[:, :, ::-1].astype(np.float32) / 255


def blur(a, s):
    return cv2.GaussianBlur(np.pad(a, [(N // 2, N // 2), (N // 2, N // 2)] + [(0, 0)] * (a.ndim - 2), mode='wrap'), (0, 0), s)[N // 2:-N // 2, N // 2:-N // 2]


def webp(im, path, q):
    """열여섯 장이 한 장에 나란히 있으므로, 칸과 칸 사이를 뭉개지 않게 담는다(ffmpeg의 icon 설정: 거르개 0). Pillow로 담았더니
    옆 칸(눈)의 빛깔이 한 줄 번져서, 흙길에 2.9 m마다 푸른 줄이 그어졌다."""
    t = path[:-5] + '.tmp.png'
    im.save(t, compress_level=1)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', t, '-c:v', 'libwebp', '-preset', 'icon', '-quality', str(q), '-compression_level', '4', path], check=True)
    os.remove(t)


def make(src, out):
    C, B = np.zeros((4 * N, 4 * N, 3), np.float32), np.zeros((4 * N, 4 * N, 3), np.float32)
    for i, (n, k, sat, tint, flat) in enumerate(LAYERS):
        d = f'{src}/{n}/'
        c = read(d + 'diff.jpg') ** 2.2
        ao = read(d + 'ao.jpg', True) if os.path.exists(d + 'ao.jpg') else np.ones((N, N), np.float32)
        c = c * (.45 + .55 * ao)[..., None]
        m = c.mean((0, 1))
        big = blur(c, 150)
        c = c * (m / np.maximum(big, 1e-4)) ** flat
        y = (c @ np.array([.2126, .7152, .0722], np.float32))[..., None]
        c = np.clip((y + (c - y) * sat) * np.array(tint, np.float32) * k, 0, 1)
        if n.startswith('snow'):                     # 눈은 사진이 어두워서, 눈의 밝기(k)에 맞추고 얼룩은 얕게
            c = np.clip(k * (c / np.maximum(c.mean((0, 1)), 1e-4)) ** .33, 0, 1)
        nr = read(d + 'nor.jpg')
        h = read(d + 'disp.jpg', True) if os.path.exists(d + 'disp.jpg') else 1 - ao
        lo, hi = np.percentile(h, .5), np.percentile(h, 99.5)
        h = np.clip((h - lo) / max(hi - lo, 1e-4), 0, 1)
        r = read(d + 'rough.jpg', True)
        y0, x0 = (i // 4) * N, (i % 4) * N
        C[y0:y0 + N, x0:x0 + N] = c ** (1 / 2.2)
        B[y0:y0 + N, x0:x0 + N] = np.dstack([nr[..., 0], nr[..., 1], h])
        print(i, n, 'mean', (c.mean((0, 1)) ** (1 / 2.2)).round(3), 'rough', r.mean().round(2), '+-', r.std().round(3), 'slope', np.abs(nr[..., :2] - .5).mean().round(3))
    os.makedirs(out, exist_ok=True)
    for nm, a, q, qs in (('ground', C, 74, 74), ('ground_n', B, 72, 72)):
        im = Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8))
        webp(im, f'{out}/{nm}.webp', q)
        webp(Image.fromarray(cv2.resize(np.asarray(im), (2 * N, 2 * N), interpolation=cv2.INTER_AREA)), f'{out}/{nm}_s.webp', qs)
        print(nm, os.path.getsize(f'{out}/{nm}.webp') // 1024, 'KB', os.path.getsize(f'{out}/{nm}_s.webp') // 1024, 'KB')


if __name__ == '__main__':
    make(sys.argv[1], sys.argv[2])
