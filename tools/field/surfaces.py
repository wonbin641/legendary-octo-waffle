"""실물을 찍은 재질 열여섯을 두 장으로 묶습니다(게임은 4 x 4칸의 텍스처 배열로 읽음).

    python surfaces.py <받은 곳> <나올 곳>

- surfaces.webp: 칸마다 1024. 색은 그 재질의 평균 색으로 나눈 것입니다(0.5가 평균). 그래서 같은 재질을 어떤 색으로도 칠할 수
  있습니다. 되돌리는 셈은 게임의 셰이더에 있습니다: 곱할 값 = 4 x 값 x 값.
- surfaces_n.webp: 칸마다 512. 빨강과 초록은 요철의 기울기, 파랑은 거칠기.

큰 얼룩은 덜어 냅니다: 이어 붙인 자리가 바둑판처럼 보이지 않게(얼룩은 셰이더의 잡음이 따로 더함).
"""
import os
import sys
import cv2
import numpy as np

# 이름, 재질, 한 장이 덮는 길이(m), 큰 얼룩을 더는 정도, 요철의 세기, 틈의 어둠
LIST = [('plaster', 'painted_plaster_wall', 2.0, .9, 1.0, .6), ('old', 'white_plaster_02', 2.0, .55, 1.0, .8),
        ('concrete', 'concrete_wall_008', 2.4, .8, 1.0, .8), ('slab', 'concrete_floor_worn_001', 2.0, .8, 1.0, .8),
        ('asphalt', 'asphalt_04', 2.0, .9, 1.2, 1.0), ('tiles', 'grey_tiles', 1.2, .5, 1.0, 1.0),
        ('grass', 'sparse_grass', 2.0, .85, 1.0, 1.0), ('dry', 'withered_grass', 2.0, .85, 1.0, 1.0),
        ('dirt', 'dirt', 2.0, .8, 1.0, 1.0), ('gravel', 'grass_path_3', 2.0, .7, 1.0, 1.0),
        ('rubble', 'rubble', 2.0, .5, 1.0, 1.0), ('burnt', 'burned_ground_01', 2.0, .5, 1.0, 1.0),
        ('corrugated', 'corrugated_iron_02', 2.0, .8, 1.0, .9), ('metal', 'green_metal_rust', 1.6, .35, 1.0, .8),
        ('wood', 'wood_planks_dirt', 2.0, .3, 1.0, 1.0), ('burlap', 'hessian_230', .5, .8, 1.0, 1.0)]


def load(p, n, grey=False):
    a = cv2.imread(p, cv2.IMREAD_GRAYSCALE if grey else cv2.IMREAD_COLOR)
    if a is None:
        return None
    return cv2.resize(a, (n, n), interpolation=cv2.INTER_AREA).astype(np.float32) / 255.0


def wide(a, s):
    """이어 붙는 그림을 크게 흐린 것."""
    n = a.shape[0]
    k = int(s * 3)
    b = cv2.copyMakeBorder(a, k, k, k, k, cv2.BORDER_WRAP)
    return cv2.GaussianBlur(b, (0, 0), s)[k:k + n, k:k + n]


def main(src, out):
    N, M = 1024, 512
    A, B = np.zeros((4 * N, 4 * N, 3), np.uint8), np.zeros((4 * M, 4 * M, 3), np.uint8)
    for i, (key, name, _, flat, bump, dark) in enumerate(LIST):
        d = f'{src}/surfaces/{name}'
        c = load(f'{d}/diff.jpg', N) ** 2.2
        ao = load(f'{d}/ao.jpg', N, True)
        if ao is not None:
            c *= (1.0 - dark * 0.7 * (1.0 - ao))[:, :, None]
        mean = c.reshape(-1, 3).mean(0)
        big = wide(c, N / 9)
        c = c / (mean * (1 - flat) + big * flat)
        c /= c.reshape(-1, 3).mean(0)
        y, x = i // 4, i % 4
        s = 0.5 * np.sqrt(np.clip(c, 0, 4))
        A[y * N:(y + 1) * N, x * N:(x + 1) * N] = np.clip(s * 255 + .5, 0, 255)
        n = load(f'{d}/nor.jpg', M) * 2 - 1                 # (cv2: 파랑, 초록, 빨강)
        r = load(f'{d}/rough.jpg', M, True)
        nx, ny = n[:, :, 2] * bump, n[:, :, 1] * bump
        nx -= nx.mean()
        ny -= ny.mean()
        B[y * M:(y + 1) * M, x * M:(x + 1) * M] = np.clip(np.dstack([r, ny * .5 + .5, nx * .5 + .5]) * 255 + .5, 0, 255)
        print(f'{i:2d} {key:10s} 평균 색 #' + ''.join('%02x' % int(round(255 * v ** (1 / 2.2))) for v in mean[::-1]),
              '퍼짐 %.2f' % s.std(), '거칠기 %.2f' % r.mean())
    os.makedirs(out, exist_ok=True)
    cv2.imwrite(f'{out}/surfaces.webp', A, [cv2.IMWRITE_WEBP_QUALITY, 84])
    cv2.imwrite(f'{out}/surfaces_n.webp', B, [cv2.IMWRITE_WEBP_QUALITY, 90])
    for f in ('surfaces', 'surfaces_n'):
        print(f, os.path.getsize(f'{out}/{f}.webp') // 1024, 'KB')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
