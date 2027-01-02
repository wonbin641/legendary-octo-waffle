"""글씨 판과 벽의 얼룩을 한 장에 그립니다(signs.webp, 1024 x 1024). 부대 이름이나 표어는 지어내지 않고, 자리의 번호와 흔한 경고만 있습니다."""
import os
import sys
import numpy as np
from PIL import Image, ImageDraw
from get import field

f = field('signs')
N = 1024
# 칸: 이름 -> (왼쪽, 위, 너비, 높이)
CELLS = {'n1': (0, 0, 160, 160), 'n2': (160, 0, 160, 160), 'n3': (320, 0, 160, 160), 'n4': (480, 0, 160, 160), 'post': (640, 0, 384, 104), 'keep': (0, 160, 384, 240), 'wire': (384, 160, 256, 160),
         'light': (640, 104, 384, 116), 'ammo': (640, 220, 240, 160), 'stain1': (0, 400, 340, 268), 'stain2': (340, 400, 340, 268), 'oil': (680, 400, 268, 268), 'tread': (0, 668, 1024, 155), 'head': (384, 320, 256, 80),
         'foot': (0, 823, 1024, 160)}
DECAL = ('stain', 'oil', 'tread', 'foot')


def draw():
    rng = np.random.default_rng(3)
    A = Image.new('RGBA', (N, N), (0, 0, 0, 0))

    def put(k, im):
        x, y, w, h = CELLS[k]
        A.paste(im.resize((w, h)) if im.size != (w, h) else im, (x, y))
    ol, wh, red, ink = (70, 80, 56, 255), (226, 224, 212, 255), (176, 36, 32, 255), (28, 27, 26, 255)
    for i in range(1, 5):                                    # 발칸 자리의 번호
        w, h = CELLS[f'n{i}'][2:]
        im, d = f.plate(w, h, ol, None, 8)
        d.ellipse((14, 14, w - 15, h - 15), outline=wh, width=7)
        f.fit(d, (38, 26, w - 38, h - 26), str(i), f.BLACK, wh)
        put(f'n{i}', f.worn(im, rng, 1.1))
    w, h = CELLS['post'][2:]
    im, d = f.plate(w, h, ol, wh)
    f.fit(d, (26, 18, w - 26, h - 18), '신궁포대', f.BLACK, wh, .22)
    put('post', f.worn(im, rng, .8))
    w, h = CELLS['keep'][2:]
    im, d = f.plate(w, h, wh, red, 6)
    d.rectangle((10, 10, w - 11, 96), fill=red)
    f.fit(d, (30, 20, w - 30, 86), '통 제 구 역', f.BLACK, wh, .1)
    f.fit(d, (26, 116, w - 26, 164), '관계자 외 출입 금지', f.BOLD, ink)
    f.fit(d, (60, 178, w - 60, 216), '밤에는 불빛을 가릴 것', f.BOLD, red)
    put('keep', f.worn(im, rng, 1.0))
    w, h = CELLS['wire'][2:]
    im, d = f.plate(w, h, (214, 178, 44, 255), ink, 6)
    f.fit(d, (22, 20, w - 22, 78), '접근 금지', f.BLACK, ink)
    f.fit(d, (26, 92, w - 26, 138), '해안 경계 철책', f.BOLD, ink)
    put('wire', f.worn(im, rng, 1.2))
    w, h = CELLS['light'][2:]
    im, d = f.plate(w, h, red, wh, 6)
    f.fit(d, (24, 18, w - 24, h - 18), '등화관제 중! 불 켜지 말 것', f.BLACK, wh)
    put('light', f.worn(im, rng, .8))
    w, h = CELLS['ammo'][2:]
    im, d = f.plate(w, h, wh, red, 6)
    f.fit(d, (28, 16, w - 28, 82), '화기 엄금', f.BLACK, red)
    f.fit(d, (28, 96, w - 28, 140), '탄약 · 불조심', f.BOLD, ink)
    put('ammo', f.worn(im, rng, 1.2))
    w, h = CELLS['head'][2:]
    im, d = f.plate(w, h, (38, 74, 112, 255), wh, 6)
    f.fit(d, (18, 14, w - 18, h - 14), '머리 조심', f.BOLD, wh)
    put('head', f.worn(im, rng, 1.0))
    B = f.draw()                                             # (얼룩은 걸어 다니는 기지의 것)

    def cut(k):
        x, y, w, h = f.CELLS[k]
        return B.crop((x, y, x + w, y + h))
    put('stain1', cut('stain'))
    put('stain2', cut('stain').transpose(Image.FLIP_LEFT_RIGHT))
    put('oil', cut('oil'))
    put('tread', cut('tread'))
    w, h = CELLS['foot'][2:]                                 # 군화 자국의 길
    im = Image.new('RGBA', (w, h), (46, 38, 28, 0))
    a = np.zeros((h, w), np.float32)
    Y, X = np.mgrid[0:h, 0:w].astype(np.float32)
    for i in range(46):
        x, y, s, t = rng.uniform(20, w - 20), rng.uniform(22, h - 22), rng.uniform(.85, 1.1), rng.normal(0, .18) + (np.pi if rng.random() < .35 else 0)
        u, v = ((X - x) * np.cos(t) + (Y - y) * np.sin(t)) / s, (-(X - x) * np.sin(t) + (Y - y) * np.cos(t)) / s
        m = np.maximum(1 - ((u - 8) / 15) ** 2 - (v / 8.2) ** 2, 1 - ((u + 17) / 8) ** 2 - (v / 7) ** 2)
        a = np.maximum(a, np.clip(m * 4, 0, 1) * (.62 + .38 * (np.sin(u * 1.5) > -.2)) * rng.uniform(.4, .85))
    q = np.asarray(im).copy()
    q[..., 3] = (a * 200).astype(np.uint8)
    put('foot', Image.fromarray(q, 'RGBA'))
    return A


def rect(k):
    x, y, w, h = CELLS[k]
    e = .75
    return ((x + e) / N, (y + e) / N, (x + w - e) / N, (y + h - e) / N)


if __name__ == '__main__':
    im = draw()
    im.save(f'{sys.argv[1]}/signs.webp', quality=88, alpha_quality=90, method=6)
    print('signs', os.path.getsize(f'{sys.argv[1]}/signs.webp') // 1024, 'KB')
    if len(sys.argv) > 2:
        b = Image.new('RGBA', im.size, (120, 128, 118, 255))
        b.alpha_composite(im)
        b.convert('RGB').save(sys.argv[2], quality=88)
