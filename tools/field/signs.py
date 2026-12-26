"""글씨 판과 자국의 그림 한 장(signs.webp, 2048 x 2048, 투명한 데가 있음)과 칸의 자리.

    python signs.py <나올 곳>

모두 지어낸 판입니다: 실제 부대의 이름과 표지가 아닙니다. 글꼴은 게임에 든 것(OFL)입니다.
"""
import math
import os
import sys
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

F = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'fonts')
BOLD, BLACK, MONO = 'ibmplexsanskr_IBMPlexSansKR-Bold.ttf', 'blackhansans_BlackHanSans-Regular.ttf', 'ibmplexmono_IBMPlexMono-SemiBold.ttf'
N = 2048
# 칸: 이름 -> (왼쪽, 위, 너비, 높이)
CELLS = {
    'office': (0, 0, 640, 80), 'wing': (0, 80, 256, 256), 'board': (256, 80, 384, 268), 'map': (640, 0, 880, 380), 'screen': (1520, 0, 340, 210),
    'ammo': (0, 348, 360, 240), 'noentry': (360, 380, 300, 200), 'uxo': (660, 380, 300, 220), 'fire': (960, 380, 160, 160), 'smoke': (1120, 380, 160, 160),
    'limit': (1280, 380, 180, 180), 'way': (1460, 380, 400, 260), 'radar': (0, 588, 360, 140), 'tower': (360, 600, 400, 130), 'shelter1': (760, 600, 200, 120),
    'shelter2': (960, 560, 200, 120), 'shelter3': (1160, 560, 200, 120), 'fuel': (0, 730, 360, 160), 'banner': (0, 890, 1000, 110), 'flag': (1000, 690, 540, 360),
    'stop': (1540, 640, 320, 320), 'slow': (1540, 960, 320, 320), 'plate1': (0, 1000, 240, 60), 'plate2': (240, 1000, 240, 60), 'star': (480, 1000, 128, 128),
    'tape': (608, 1000, 392, 48), 'store1': (0, 1060, 160, 160), 'store2': (160, 1060, 160, 160), 'store3': (320, 1060, 160, 160), 'gate': (608, 1050, 640, 150),
    'motor': (1248, 1050, 292, 120), 'barrack': (608, 1200, 400, 90), 'arrow': (1010, 1200, 200, 90), 'number': (1210, 1200, 330, 90),
    'scorch1': (0, 1290, 640, 380), 'scorch2': (640, 1290, 480, 380), 'pock1': (1120, 1290, 220, 220), 'pock2': (1340, 1290, 220, 220), 'pock3': (1120, 1510, 220, 160),
    'crack': (1560, 1290, 300, 300), 'stain': (0, 1670, 480, 378), 'oil': (480, 1670, 378, 378), 'tread': (858, 1670, 1190, 180), 'blast': (858, 1850, 0, 0),
    'crater': (1340, 1510, 160, 160),
}
DECAL = ('scorch', 'pock', 'crack', 'stain', 'oil', 'tread')


def font(f, s):
    return ImageFont.truetype(os.path.join(F, f), s)


def text(d, xy, s, f, fill, anchor='mm', **k):
    d.text(xy, s, font=f, fill=fill, anchor=anchor, **k)


def fit(d, box, s, name, fill, gap=0, most=400):
    """칸에 꽉 차는 크기로."""
    x0, y0, x1, y1 = box
    z = most
    while z > 8:
        f = font(name, z)
        w = sum(d.textlength(c, font=f) for c in s) + gap * z * (len(s) - 1)
        a, b = f.getbbox(s)[1], f.getbbox(s)[3]
        if w <= x1 - x0 and b - a <= y1 - y0:
            break
        z -= 1
    x = (x0 + x1 - w) / 2
    y = (y0 + y1) / 2 - (a + b) / 2
    for c in s:
        d.text((x, y), c, font=f, fill=fill)
        x += d.textlength(c, font=f) + gap * z


def noise(h, w, s, rng):
    a = rng.random((max(2, h // s + 2), max(2, w // s + 2))).astype(np.float32)
    return np.asarray(Image.fromarray((a * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC), np.float32) / 255


def worn(im, rng, k=1.0):
    """칠이 바래고 녹물이 흐른 판."""
    a = np.asarray(im, np.float32).copy()
    h, w = a.shape[:2]
    n = noise(h, w, 24, rng) * .6 + noise(h, w, 6, rng) * .4
    a[:, :, :3] *= (1 - .16 * k * n)[:, :, None]
    s = noise(1, w, 5, rng).repeat(h, 0) * noise(h, w, 60, rng)
    r = np.clip((s - .42) * 3, 0, 1) * .5 * k
    a[:, :, :3] = a[:, :, :3] * (1 - r[:, :, None]) + np.array([92, 58, 38]) * r[:, :, None]
    c = (noise(h, w, 3, rng) > .93) & (n > .55)
    a[c, :3] = a[c, :3] * .45 + np.array([96, 70, 52]) * .55
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')


def plate(w, h, bg, edge=None, r=8):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 1, w - 2, h - 2), r, fill=bg)
    if edge:
        d.rounded_rectangle((7, 7, w - 8, h - 8), max(2, r - 4), outline=edge, width=5)
    return im, d


def flag(w, h):
    """태극기: 가로 3, 세로 2."""
    im = Image.new('RGBA', (w, h), (244, 244, 240, 255))
    k = 4
    big = Image.new('RGBA', (w * k, h * k), (244, 244, 240, 255))
    d = ImageDraw.Draw(big)
    W, H = w * k, h * k
    cx, cy, R = W / 2, H / 2, H / 4
    a = math.degrees(math.atan2(2, 3))
    red, blue = (205, 46, 58, 255), (0, 71, 160, 255)
    d.pieslice((cx - R, cy - R, cx + R, cy + R), 180 + a, 360 + a, fill=red)
    d.pieslice((cx - R, cy - R, cx + R, cy + R), a, 180 + a, fill=blue)
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    for sg, col in ((-1, red), (1, blue)):
        x, y = cx + sg * R / 2 * c, cy + sg * R / 2 * s
        d.ellipse((x - R / 2, y - R / 2, x + R / 2, y + R / 2), fill=col)
    bars = {(-1, -1): (1, 1, 1), (1, 1): (0, 0, 0), (1, -1): (0, 1, 0), (-1, 1): (1, 0, 1)}
    L, t, g = R, R / 6, R / 12
    for (sx, sy), b in bars.items():
        ax, ay = sx * 3 / math.sqrt(13), sy * 2 / math.sqrt(13)
        tx, ty = -ay, ax
        for i, full in enumerate(b):
            q = R * 1.5 + (i if True else 0) * (t + g) + t / 2
            for p0, p1 in (((-L / 2, L / 2),) if full else ((-L / 2, -g / 2), (g / 2, L / 2))):
                o = [(cx + ax * (q + e) + tx * p, cy + ay * (q + e) + ty * p) for e, p in ((-t / 2, p0), (t / 2, p0), (t / 2, p1), (-t / 2, p1))]
                d.polygon(o, fill=(18, 18, 18, 255))
    return big.resize((w, h), Image.LANCZOS)


def draw():
    rng = np.random.default_rng(7)
    A = Image.new('RGBA', (N, N), (0, 0, 0, 0))

    def put(k, im):
        x, y, w, h = CELLS[k]
        A.paste(im.resize((w, h)) if im.size != (w, h) else im, (x, y))

    def sz(k):
        return CELLS[k][2:]
    # 건물의 이름
    w, h = sz('office')
    im = Image.new('RGBA', (w, h), (222, 222, 214, 0))
    fit(ImageDraw.Draw(im), (20, 6, w - 20, h - 6), '작전본부', BLACK, (232, 232, 224, 255), .55)
    put('office', im)
    for k, s, bg in (('radar', '레이더 시설', (38, 74, 112)), ('tower', '관제탑', (38, 74, 112)), ('motor', '수송대', (70, 84, 62)), ('barrack', '생활관', (38, 74, 112))):
        w, h = sz(k)
        im, d = plate(w, h, bg + (255,), (232, 232, 226, 255))
        fit(d, (30, 22, w - 30, h - 22), s, BOLD, (238, 238, 232, 255), .12)
        put(k, worn(im, rng, .7))
    for i in (1, 2, 3):
        w, h = sz(f'shelter{i}')
        im, d = plate(w, h, (214, 196, 60, 255), (24, 24, 22, 255))
        fit(d, (18, 14, w - 18, h - 14), f'E-{i + 1}', MONO, (24, 24, 22, 255))
        put(f'shelter{i}', worn(im, rng))
        w, h = sz(f'store{i}')
        im, d = plate(w, h, (232, 230, 220, 255), None, 80)
        fit(d, (40, 30, w - 40, h - 30), str(i + 6), BLACK, (26, 26, 24, 255))
        put(f'store{i}', worn(im, rng))
    # 조심하라는 판
    red, ink = (188, 38, 34, 255), (28, 27, 26, 255)
    w, h = sz('ammo')
    im, d = plate(w, h, (234, 232, 222, 255), red, 6)
    d.rectangle((12, 12, w - 13, 84), fill=red)
    fit(d, (30, 20, w - 30, 76), '위 험', BLACK, (244, 242, 234, 255), .3)
    fit(d, (30, 98, w - 30, 160), '탄약고', BLACK, ink, .2)
    fit(d, (30, 172, w - 30, h - 24), '화기엄금', BLACK, red, .2)
    put('ammo', worn(im, rng))
    w, h = sz('noentry')
    im, d = plate(w, h, (234, 232, 222, 255), red, 6)
    fit(d, (24, 26, w - 24, 104), '출입통제', BLACK, red, .08)
    fit(d, (24, 122, w - 24, 158), '관계자 외 들어가지 마시오', BOLD, ink)
    put('noentry', worn(im, rng))
    w, h = sz('uxo')
    im, d = plate(w, h, (222, 178, 30, 255), ink, 6)
    d.polygon([(w / 2, 22), (w / 2 - 46, 100), (w / 2 + 46, 100)], outline=ink, width=8)
    fit(d, (w / 2 - 10, 44, w / 2 + 10, 92), '!', BLACK, ink)
    fit(d, (24, 112, w - 24, 160), '불발탄 위험', BLACK, ink, .04)
    fit(d, (24, 170, w - 24, h - 20), '활주로 접근 금지', BOLD, ink)
    put('uxo', worn(im, rng))
    w, h = sz('fuel')
    im, d = plate(w, h, red, (240, 238, 230, 255), 6)
    fit(d, (30, 24, w - 30, 90), '유류고', BLACK, (244, 242, 234, 255), .2)
    fit(d, (30, 100, w - 30, h - 22), '화기엄금', BOLD, (244, 242, 234, 255), .2)
    put('fuel', worn(im, rng))
    for k, s in (('fire', '소화전'), ('smoke', '금연')):
        w, h = sz(k)
        im, d = plate(w, h, red if k == 'fire' else (234, 232, 222, 255), None, 10)
        fit(d, (18, 50, w - 18, h - 50) if k == 'fire' else (24, 84, w - 24, h - 20), s, BOLD, (244, 242, 234, 255) if k == 'fire' else ink)
        if k == 'smoke':
            d.ellipse((w / 2 - 32, 12, w / 2 + 32, 76), outline=red, width=8)
            d.rectangle((w / 2 - 18, 40, w / 2 + 14, 48), fill=ink)
            d.line((w / 2 - 22, 22, w / 2 + 22, 66), fill=red, width=8)
        put(k, worn(im, rng, .6))
    w, h = sz('limit')
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((2, 2, w - 3, h - 3), fill=red)
    d.ellipse((22, 22, w - 23, h - 23), fill=(238, 236, 228, 255))
    fit(d, (40, 48, w - 40, h - 48), '30', BLACK, ink)
    put('limit', worn(im, rng, .6))
    w, h = sz('way')
    im, d = plate(w, h, (28, 92, 60, 255), (236, 236, 228, 255))
    for i, (s, a) in enumerate((('작전본부', -1), ('탄약고', 1), ('레이더', 1), ('엄체호', 1))):
        y = 44 + i * 58
        x = 46 if a < 0 else w - 46
        d.line((x + 22 * (1 if a < 0 else -1), y, x - 6 * a * -1, y), fill=(240, 240, 232, 255), width=9)
        d.polygon([(x + a * 16, y), (x - a * 6, y - 16), (x - a * 6, y + 16)], fill=(240, 240, 232, 255))
        fit(d, (88, y - 20, w - 88, y + 20), s, BOLD, (240, 240, 232, 255), .1)
    put('way', worn(im, rng, .8))
    w, h = sz('gate')
    im, d = plate(w, h, (38, 74, 112, 255), (232, 232, 226, 255))
    fit(d, (40, 28, w - 40, h - 28), '강릉 공군 기지', BLACK, (240, 240, 234, 255), .08)
    put('gate', worn(im, rng, .7))
    w, h = sz('banner')
    im = Image.new('RGBA', (w, h), (236, 235, 226, 255))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, w, 10), fill=(38, 74, 142, 255))
    d.rectangle((0, h - 11, w, h), fill=(38, 74, 142, 255))
    fit(d, (40, 24, w - 40, h - 24), '우리 하늘은 우리가 지킨다', BLACK, (30, 58, 120, 255), .06)
    put('banner', worn(im, rng, .5))
    put('flag', flag(*sz('flag')))
    # 길 위의 글씨(세로로 긴 글씨: 운전석에서 보라고 늘임)
    for k, s in (('stop', '정지'), ('slow', '서행')):
        w, h = sz(k)
        t = Image.new('L', (w, h // 2), 0)
        fit(ImageDraw.Draw(t), (10, 6, w - 10, h // 2 - 6), s, BLACK, 255, .1)
        t = np.asarray(t.resize((w, h), Image.BICUBIC), np.float32)
        t = np.clip(t * (.55 + .8 * noise(h, w, 5, rng)) - 40 * (noise(h, w, 3, rng) > .8), 0, 255)
        q = np.zeros((h, w, 4), np.uint8)
        q[:, :, :3] = (214, 211, 198)
        q[:, :, 3] = t
        put(k, Image.fromarray(q, 'RGBA'))
    for k, s in (('plate1', '공 2471'), ('plate2', '공 3086')):
        w, h = sz(k)
        im, d = plate(w, h, (232, 231, 222, 255), None, 6)
        fit(d, (14, 8, w - 14, h - 8), s, BOLD, (24, 30, 52, 255), .05)
        put(k, worn(im, rng, .5))
    w, h = sz('number')
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    fit(ImageDraw.Draw(im), (6, 6, w - 6, h - 6), '01 02 03', MONO, (214, 211, 198, 220))
    put('number', im)
    w, h = sz('star')
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(w / 2 + (60 if i % 2 == 0 else 24) * math.sin(i * math.pi / 5), h / 2 - (60 if i % 2 == 0 else 24) * math.cos(i * math.pi / 5)) for i in range(10)], fill=(224, 223, 214, 255))
    put('star', im)
    w, h = sz('arrow')
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(im).polygon([(10, h / 2 - 12), (120, h / 2 - 12), (120, 12), (w - 10, h / 2), (120, h - 12), (120, h / 2 + 12), (10, h / 2 + 12)], fill=(214, 211, 198, 235))
    put('arrow', im)
    w, h = sz('tape')
    im = Image.new('RGBA', (w, h), (236, 234, 226, 255))
    d = ImageDraw.Draw(im)
    for i in range(-2, 12):
        d.polygon([(i * 56, h), (i * 56 + 28, h), (i * 56 + 28 + 40, 0), (i * 56 + 40, 0)], fill=(200, 40, 36, 255))
    put('tape', im)
    # 지어낸 부대의 표지
    w, h = sz('wing')
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((4, 4, w - 5, h - 5), fill=(208, 178, 84, 255))
    d.ellipse((14, 14, w - 15, h - 15), fill=(30, 58, 112, 255))
    for s in (-1, 1):
        for i in range(5):
            a = w / 2 + s * 14
            d.polygon([(a, 118 + i * 9), (w / 2 + s * (104 - i * 12), 84 + i * 16), (w / 2 + s * (96 - i * 12), 98 + i * 16), (a, 128 + i * 9)], fill=(236, 234, 224, 255))
    d.polygon([(w / 2 + (34 if i % 2 == 0 else 14) * math.sin(i * math.pi / 5), 92 - (34 if i % 2 == 0 else 14) * math.cos(i * math.pi / 5)) for i in range(10)], fill=(208, 178, 84, 255))
    d.arc((40, 40, w - 41, h - 41), 30, 150, fill=(208, 178, 84, 255), width=10)
    put('wing', worn(im, rng, .4))
    # 게시판, 상황판, 화면
    w, h = sz('board')
    im = Image.new('RGBA', (w, h), (150, 154, 152, 255))
    d = ImageDraw.Draw(im)
    d.rectangle((10, 10, w - 11, h - 11), fill=(60, 92, 74, 255))
    fit(d, (40, 16, w - 40, 46), '게 시 판', BOLD, (232, 232, 224, 255), .2)
    for i in range(7):
        x, y = 24 + (i % 4) * 88 + rng.integers(0, 10), 58 + (i // 4) * 98 + rng.integers(0, 8)
        a, b = rng.integers(58, 76), rng.integers(74, 90)
        d.rectangle((x, y, x + a, y + b), fill=(236, 234, 224, 255) if i % 3 else (226, 214, 160, 255))
        for q in range(int(b // 9) - 2):
            d.line((x + 7, y + 14 + q * 9, x + a - 8 - rng.integers(0, 22), y + 14 + q * 9), fill=(96, 96, 96, 255), width=2)
        d.ellipse((x + a // 2 - 3, y + 2, x + a // 2 + 3, y + 8), fill=(190, 40, 36, 255))
    put('board', im)
    w, h = sz('map')
    im = Image.new('RGBA', (w, h), (18, 34, 38, 255))
    d = ImageDraw.Draw(im)
    for i in range(0, w, 40):
        d.line((i, 0, i, h), fill=(32, 62, 64, 255))
    for i in range(0, h, 40):
        d.line((0, i, w, i), fill=(32, 62, 64, 255))
    pts = [(0, 70 + 14 * math.sin(i / 3) + i * 1.0) for i in range(1)]
    sh = [(x, 66 + 18 * math.sin(x / 90) + 8 * math.sin(x / 31)) for x in range(0, w + 1, 10)]
    d.polygon([(0, 0)] + sh + [(w, 0)], fill=(20, 52, 78, 255))
    d.line(sh, fill=(120, 190, 200, 255), width=3)
    d.rectangle((60, 132, w - 60, 148), outline=(190, 214, 190, 255), width=2)
    d.line((90, 190, w - 90, 190), fill=(120, 150, 130, 255), width=2)
    f = font(BOLD, 20)
    for x, y, s in ((150, 220, '관제탑'), (290, 330, '작전본부'), (560, 330, '탄약고'), (720, 262, '레이더'), (640, 206, '엄체호')):
        d.rectangle((x - 8, y - 8, x + 8, y + 8), outline=(230, 220, 130, 255), width=3)
        d.text((x + 14, y - 12), s, font=f, fill=(226, 226, 206, 255))
    for x, y in ((250, 296), (330, 300), (600, 296), (690, 230), (200, 200), (430, 250), (520, 190)):
        d.polygon([(x, y - 11), (x - 10, y + 8), (x + 10, y + 8)], outline=(236, 72, 58, 255), width=3)
    fit(d, (24, 10, 260, 44), '기지 상황도', BOLD, (214, 232, 232, 255))
    put('map', im)
    w, h = sz('screen')
    im = Image.new('RGBA', (w, h), (10, 14, 18, 255))
    d = ImageDraw.Draw(im)
    fit(d, (90, 84, w - 90, 126), '신호 없음', BOLD, (196, 210, 216, 255))
    put('screen', im)
    # ---- 자국: 그을음, 총알 자국, 금, 얼룩, 기름, 바퀴 자국
    for k in ('scorch1', 'scorch2', 'stain', 'oil'):
        w, h = sz(k)
        y, x = np.mgrid[0:h, 0:w]
        u, v = (x / w - .5) * 2, (y / h - .5) * 2
        n = noise(h, w, 60, rng) * .5 + noise(h, w, 22, rng) * .3 + noise(h, w, 7, rng) * .2
        r = np.sqrt(u * u + v * v) + (n - .5) * .75
        a = np.clip(1.15 - r * 1.25, 0, 1) ** 1.2
        a *= np.clip((1 - np.maximum(abs(u), abs(v))) * 6, 0, 1)
        q = np.zeros((h, w, 4), np.float32)
        q[:, :, :3] = {'scorch1': (16, 14, 13), 'scorch2': (18, 15, 13), 'stain': (70, 58, 44), 'oil': (14, 13, 13)}[k]
        q[:, :, 3] = 255 * a * {'scorch1': .94, 'scorch2': .92, 'stain': .55, 'oil': .82}[k]
        put(k, Image.fromarray(q.astype(np.uint8), 'RGBA'))
    for k, cnt in (('pock1', 7), ('pock2', 12), ('pock3', 5), ('crater', 1)):
        w, h = sz(k)
        im = Image.new('RGBA', (w * 2, h * 2), (150, 143, 128, 0))
        d = ImageDraw.Draw(im)
        for i in range(cnt):
            x, y = (rng.uniform(.14, .86) * w * 2, rng.uniform(.14, .86) * h * 2) if cnt > 1 else (w, h)
            r = rng.uniform(9, 24) if cnt > 1 else 60
            p = [(x + r * rng.uniform(.6, 1.35) * math.cos(t), y + r * rng.uniform(.6, 1.35) * math.sin(t)) for t in np.linspace(0, 6.28, 12)[:-1]]
            d.polygon(p, fill=(166, 158, 142, 255))
            d.polygon([(x + (a - x) * .66 + r * .06, y + (b - y) * .66 + r * .1) for a, b in p], fill=(120, 112, 98, 255))
            d.ellipse((x - r * .30, y - r * .30, x + r * .30, y + r * .30), fill=(48, 43, 38, 255))
        put(k, im.resize((w, h), Image.LANCZOS))
    w, h = sz('crack')
    im = Image.new('RGBA', (w * 2, h * 2), (40, 37, 33, 0))
    d = ImageDraw.Draw(im)
    for t in rng.uniform(0, 6.28, 7):
        x, y, a = w, h, t
        for i in range(16):
            nx, ny = x + 20 * math.cos(a), y + 20 * math.sin(a)
            d.line((x, y, nx, ny), fill=(40, 37, 33, 235), width=max(1, 6 - i // 3))
            x, y, a = nx, ny, a + rng.normal(0, .5)
    put('crack', im.resize((w, h), Image.LANCZOS))
    w, h = sz('tread')
    y, x = np.mgrid[0:h, 0:w]
    v = y / h
    band = np.exp(-((v - .2) / .075) ** 4) + np.exp(-((v - .8) / .075) ** 4)
    lug = .55 + .45 * (np.sin(x * .42 + np.where(v < .5, 1, -1) * y * .5) > -.1)
    q = np.zeros((h, w, 4), np.float32)
    q[:, :, :3] = (44, 38, 32)
    q[:, :, 3] = 255 * band * lug * (.25 + .6 * noise(h, w, 40, rng)) * np.clip(np.minimum(x, w - x) / 160, 0, 1)
    put('tread', Image.fromarray(np.clip(q, 0, 255).astype(np.uint8), 'RGBA'))
    # 투명한 데의 색을 둘레의 색으로(축소할 때 검은 테가 생기지 않게)
    a = np.asarray(A, np.float32).copy()
    m = a[:, :, 3:] / 255
    c, s = a[:, :, :3] * m, m
    for r in (4, 12, 40):
        g = lambda q: cv2.blur(q, (2 * r + 1, 2 * r + 1)).reshape(q.shape)
        cc, ss = g(c), g(s)
        hole = m[:, :, 0] < .02
        ok = ss[:, :, 0] > 1e-3
        z = hole & ok
        a[z, :3] = (cc[z] / ss[z])
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')


def rect(k):
    x, y, w, h = CELLS[k]
    e = .75
    return ((x + e) / N, (y + e) / N, (x + w - e) / N, (y + h - e) / N)


if __name__ == '__main__':
    out = sys.argv[1]
    im = draw()
    im.save(f'{out}/signs.webp', quality=88, alpha_quality=90, method=6)
    print('signs', os.path.getsize(f'{out}/signs.webp') // 1024, 'KB')
    if len(sys.argv) > 2:
        b = Image.new('RGBA', im.size, (120, 128, 118, 255))
        b.alpha_composite(im)
        b.convert('RGB').resize((1000, 1000), Image.LANCZOS).save(sys.argv[2], quality=88)
