"""최종장3 「두돈반 북진」의 하늘 여덟: 실물을 찍은 하늘(Poly Haven, CC0)을 구간마다의 해 자리에 맞춰 돌리고, 화면에 보일 빛깔로 눌러 담습니다.

    python sky.py <받은 곳(skies)> <나올 곳> [번호...]

나오는 것: sky<n>.webp. 놓이는 모양은 최종장1의 하늘과 같습니다(godot/scripts/final/airbaseart.gd의 SKY): 가로는 방위(윗줄이 북쪽을 가운데로
한 앞쪽 반 바퀴, 아랫줄이 뒤쪽 반 바퀴), 세로는 고도 e(도)를 v = 1 - ((e + 2) / 92)^0.7. 해와 별은 게임이 그립니다(그림 속의 해는 눌러 둠).
구간의 빛(하늘이 위에서, 땅이 아래에서 비추는 빛깔)도 그림에서 재어 sky.json에 적습니다: marchart.gd의 표를 정할 때 봅니다.
"""
import json
import math
import os
import sys
import cv2
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter, map_coordinates, minimum_filter
from PIL import Image

W, H = 2048, 1024                 # 반 바퀴의 크기
LUM = np.array([.2126, .7152, .0722])
# 이름, 해의 자리(방위, 고도), 그림 속 해의 고도, 밝기, 채도, 빛깔, 해 둘레를 누르는 정도
SKIES = [
    dict(n=1, src='kloofendal_28d_misty_puresky', sun=(62, 13), el=28.5, mean=.60, sat=.9, tint=(1.06, 1.0, .93), calm=.30),
    dict(n=2, src='kloofendal_48d_partly_cloudy_puresky', sun=(118, 34), el=47.9, mean=.50, sat=1.05, tint=(1.0, 1.0, 1.0), calm=.55),
    dict(n=3, src='table_mountain_2_puresky', sun=(262, 20), el=None, mean=.52, sat=.95, tint=(1.09, .97, .98), calm=.50),
    dict(n=4, src='belfast_sunset_puresky', sun=(290, 7.5), el=2.5, mean=.48, sat=1.5, tint=(1.12, .95, .90), calm=.45),
    dict(n=5, src='qwantani_night_puresky', sun=(205, 38), el=0.0, mean=.13, sat=.5, tint=(.62, .80, 1.25), calm=0, night=True),
    dict(n=6, src='overcast_soil_puresky', sun=(165, 46), el=34.5, mean=.55, sat=.5, tint=(.97, 1.0, 1.04), calm=.9),
    dict(n=7, src='snow_field_puresky', sun=(82, 10), el=16.9, mean=.66, sat=1.0, tint=(.98, 1.0, 1.05), calm=.7),
    dict(n=8, src='rosendal_park_sunset_puresky', sun=(92, 4), el=1.8, mean=.58, sat=1.15, tint=(1.06, .98, .96), calm=.5),
]


def read(p):
    a = cv2.imread(p, cv2.IMREAD_ANYDEPTH | cv2.IMREAD_COLOR)[:, :, ::-1].astype(np.float32)
    return a


def where(a, el=None):
    """그림 속 해의 방위와 고도."""
    h, w = a.shape[:2]
    b = gaussian_filter(np.minimum(a[:h // 2] @ LUM, 1e4), 6)
    if el is not None:                             # (고도를 아는 것은 그 둘레에서만 찾음: 밝은 구름을 해로 잘못 보지 않게)
        e = 90 - (np.arange(h // 2) + .5) / h * 180
        b = b * (np.abs(e - el) < 6)[:, None]
    i = np.unravel_index(b.argmax(), b.shape)
    return (i[1] + .5) / w * 360, 90 - (i[0] + .5) / h * 180


def shown(c, mean):
    """빛의 세기를 화면의 빛깔로: 밝은 곳이 하얗게 날아가지 않게 누름."""
    y = np.maximum(c @ LUM, 1e-6)
    k = .18 * (mean / .5) ** 2.2 / math.exp(np.log(y).mean())
    c, y = c * k, y * k
    z = y * (1 + y / 9.0) / (1 + y)               # 밝기만 누르고 빛깔은 지킴
    o = c * (z / y)[..., None]
    o = o + (np.maximum(o - .9, 0)).mean(-1, keepdims=True) * .6
    o = np.clip(o, 0, 1)
    return np.where(o <= .0031308, o * 12.92, 1.055 * np.maximum(o, 1e-9) ** (1 / 2.4) - .055)


def make(src, out, k):
    a = read(f'{src}/{k["src"]}.hdr')
    h, w = a.shape[:2]
    az0, el0 = where(a, k['el'])
    if k.get('night'):
        az0, el0 = 40.0, k['sun'][1]                # (밤하늘에는 해가 없음: 은하수가 북쪽에 서게)
    v, u = (np.arange(H) + .5) / H, (np.arange(W) + .5) / W
    el = ((1 - v) ** (1 / .7)) * 92 - 2
    f = PchipInterpolator([-2, 0, k['sun'][1], 90], [-1.0, .35, max(el0, .6), 90]) if not k.get('night') else (lambda e: np.maximum(e * .88 + 10, .5))
    E = f(np.clip(el, -2, 90))
    o = []
    for half in range(2):
        az = u * 180 - 90 + 180 * half
        A = (az - k['sun'][0] + az0) % 360
        X, Y = np.meshgrid(A / 360 * w - .5, (90 - E) / 180 * h - .5)
        im = np.stack([map_coordinates(a[..., c], [Y, X], order=1, mode='grid-wrap') for c in range(3)], -1)
        o.append(im)
    c = np.concatenate(o, 0)
    EE, AA = np.meshgrid(el, np.arange(W), indexing='ij')
    EL = np.concatenate([EE, EE], 0)
    AZ = np.concatenate([np.tile(u * 180 - 90, (H, 1)), np.tile(u * 180 + 90, (H, 1))], 0)
    ra, re = np.radians(AZ - k['sun'][0]), np.radians(EL)
    s0 = math.radians(k['sun'][1])
    cosd = np.sin(re) * math.sin(s0) + np.cos(re) * math.cos(s0) * np.cos(ra)
    if k.get('night'):
        y = c @ LUM                                 # 도시의 불빛(넓게 번진 것)을 빼고 별과 은하수만 남김
        low = np.stack([gaussian_filter(np.minimum(c[..., i], np.percentile(y, 99.5)), 90, mode='nearest') for i in range(3)], -1)
        c = np.maximum(c - low * .93, 0) + .05 * np.median(y)
        wide = np.stack([gaussian_filter(minimum_filter(c[..., i], 15), 60, mode='nearest') for i in range(3)], -1)
        c = np.maximum(c - wide * np.exp(-np.maximum(EL, 0) / 9)[..., None] * 1.4, 0)
        mid = np.stack([gaussian_filter(minimum_filter(c[..., i], 9), 7) for i in range(3)], -1) * np.clip((EL - 4) / 14, 0, 1)[..., None]
        c = mid                                     # (낱별은 게임이 그림: 여기는 번진 빛만)
        base = np.array([.020, .034, .066]) * (1.0 + .9 * np.exp(-np.maximum(EL, 0) / 16)[..., None])
        band = c / max(np.percentile(c @ LUM, 97), 1e-6) * .030
        glow = np.exp(-np.degrees(np.arccos(np.clip(cosd, -1, 1))) / 26)[..., None] * np.array([.030, .042, .064])
        lin = base + band * np.array(k['tint']) + glow
        img = np.where(lin <= .0031308, lin * 12.92, 1.055 * np.maximum(lin, 1e-9) ** (1 / 2.4) - .055)
    else:
        cap = np.percentile(c @ LUM, 99.0)
        y = np.maximum(c @ LUM, 1e-6)
        c = c * (np.minimum(y, cap * 1.5) / y)[..., None]
        g = (c @ LUM)[..., None]
        c = np.maximum(g + (c - g) * k['sat'], 0) * np.array(k['tint'])
        d = np.degrees(np.arccos(np.clip(cosd, -1, 1)))
        c = c * (1 - k['calm'] * .62 * np.exp(-(d / 17) ** 2))[..., None]     # 해 둘레: 게임의 빛무리가 얹히니 눌러 둠
        img = shown(c, k['mean'])
    img = np.clip(img, 0, 1)
    q = (img * 255 + .5 + (np.random.default_rng(k['n']).random(img.shape) - .5) * (1.2 if k.get('night') else .7)).clip(0, 255).astype(np.uint8)
    os.makedirs(out, exist_ok=True)
    p = f'{out}/sky{k["n"]}.webp'
    Image.fromarray(q).save(p, quality=84 if not k.get('night') else 90, method=6)
    # 빛: 위로 향한 면과 옆으로 향한 면이 받는 하늘빛
    wgt = np.cos(re) * np.gradient(el)[None, :, None].repeat(2, 0).reshape(-1, 1) * -1
    up = (img ** 2.2 * (np.maximum(np.sin(re), 0) * wgt)[..., None]).sum((0, 1)) / (np.maximum(np.sin(re), 0) * wgt).sum()
    hor = {d: [round(float(x), 3) for x in img[(np.abs(EL - 2) < 1.2) & (np.abs((AZ - z + 180) % 360 - 180) < 15)].mean(0)] for d, z in (('to', k['sun'][0]), ('side', k['sun'][0] + 90), ('away', k['sun'][0] + 180))}
    print(k['n'], k['src'], f'해 {az0:.0f}/{el0:.1f} -> {k["sun"]}', 'up', up.round(3), hor, os.path.getsize(p) // 1024, 'KB', flush=True)
    return dict(n=k['n'], up=[round(float(x), 4) for x in up], hor=hor)


if __name__ == '__main__':
    which = [int(x) for x in sys.argv[3:]] or [k['n'] for k in SKIES]
    r = [make(sys.argv[1], sys.argv[2], k) for k in SKIES if k['n'] in which]
    json.dump(r, open(f'{sys.argv[2]}/sky.json', 'w'))
