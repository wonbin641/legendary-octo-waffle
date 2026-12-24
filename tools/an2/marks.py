"""표식과 글씨: 동그란 휘장, 번호 621, 작은 붉은 표지, 작은 안내 글씨. 그림 한 장(an2_mark.webp)과, 겉면 지도에서의 자리(PLACES)."""
import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
import form

W, H = 2048, 1024
K = 3                                                          # 크게 그려서 줄임
RED, WHITE, BLUE, INK = (182, 28, 36), (242, 242, 237), (24, 76, 142), (24, 26, 26)
FONT = os.path.join(form.HERE, '..', '..', 'godot', 'fonts', 'blackhansans_BlackHanSans-Regular.ttf')
#            그림에서의 자리(왼쪽 위, 너비, 높이; 픽셀)   크기(m)
CELLS = dict(round=((8, 8, 784, 784), (1.045, 1.045)), n621=((800, 8, 1000, 640), (0.900, 0.576)), red=((1808, 8, 120, 200), (0.111, 0.185)),
             nostep=((800, 664, 600, 96), (0.60, 0.096)), danger=((1408, 664, 392, 128), (0.392, 0.128)), rescue=((800, 776, 392, 128), (0.392, 0.128)), fuel=((1208, 808, 392, 96), (0.392, 0.096)), tow=((1616, 808, 300, 96), (0.30, 0.096)))


def _round(d, x, y, s):
    c, R = (x + s / 2, y + s / 2), s / 2 / 1.045
    disc = lambda r, col: d.ellipse([c[0] - r * R, c[1] - r * R, c[0] + r * R, c[1] + r * R], fill=col)
    disc(1.0, BLUE + (255,))
    disc(0.865, WHITE + (255,))
    disc(0.750, RED + (255,))
    disc(0.660, WHITE + (255,))
    pt = lambda r, a: (c[0] + r * R * math.sin(a), c[1] - r * R * math.cos(a))
    for i in range(5):
        a = 2 * math.pi * i / 5
        u, v = (math.sin(a), -math.cos(a)), (math.cos(a), math.sin(a))
        q = [(c[0] + (u[0] * r + v[0] * w) * R, c[1] + (u[1] * r + v[1] * w) * R) for r, w in ((0.60, -0.036), (1.035, -0.036), (1.035, 0.036), (0.60, 0.036))]
        d.polygon(q, fill=WHITE + (255,))
    d.polygon([pt(0.575 if i % 2 == 0 else 0.575 * 0.382, math.pi * i / 5) for i in range(10)], fill=RED + (255,))


def _digits(size):
    """621의 붉은 부분(흰 테두리는 넓혀서 만듦). 단위 m, 왼쪽 아래가 원점."""
    w, h = size
    s = w / 0.900
    m = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(m)
    ox, oy = 0.022, 0.013
    X = lambda x: (x + ox) * s
    Y = lambda y: h - (y + oy) * s

    def stad(dr, x, y, a, b, f):
        dr.rounded_rectangle([X(x), Y(y + b), X(x + a), Y(y)], radius=min(a, b) / 2 * s, fill=f)
    # 6
    six = Image.new('L', (w, h), 0)
    a = ImageDraw.Draw(six)
    stad(a, 0, 0, 0.29, 0.55, 255)
    stad(a, 0.095, 0.095, 0.10, 0.36, 0)
    a.rectangle([X(0.145), Y(0.335), X(0.30), Y(0.24)], fill=0)
    low = Image.new('L', (w, h), 0)
    b = ImageDraw.Draw(low)
    stad(b, 0, 0, 0.29, 0.305, 255)
    stad(b, 0.095, 0.095, 0.10, 0.115, 0)
    six = ImageChops.lighter(six, low)
    # 2
    two = Image.new('L', (w, h), 0)
    b = ImageDraw.Draw(two)
    q = 0.360
    stad(b, q, 0.20, 0.29, 0.35, 255)
    stad(b, q + 0.095, 0.10, 0.10, 0.355, 0)
    b.rectangle([X(q - 0.01), Y(0.365), X(q + 0.145), Y(0.0)], fill=0)
    b.rectangle([X(q + 0.140), Y(0.385), X(q + 0.30), Y(0.0)], fill=0)
    b.polygon([(X(q + x), Y(y)) for x, y in ((0.29, 0.392), (0.29, 0.350), (0.278, 0.318), (0.125, 0.095), (0.29, 0.095), (0.29, 0.0), (0.0, 0.0), (0.0, 0.078), (0.185, 0.345), (0.195, 0.372), (0.195, 0.392))], fill=255)
    m = ImageChops.lighter(six, two)
    d = ImageDraw.Draw(m)
    d.rectangle([X(0.752), Y(0.55), X(0.850), Y(0.0)], fill=255)
    g = 0.0165                                                  # 틀에 대고 뿌린 글씨의 끊긴 자리
    for x, y0, y1 in ((0.150, 0.44, 0.57), (0.147, 0.20, 0.325), (0.145, -0.01, 0.105), (q + 0.150, 0.44, 0.57)):
        d.rectangle([X(x - g), Y(y1), X(x + g), Y(y0)], fill=0)
    return m


def draw():
    im = Image.new('RGBA', (W * K, H * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cell = lambda n: tuple(v * K for v in CELLS[n][0])
    x, y, w, h = cell('round')
    _round(d, x, y, w)
    x, y, w, h = cell('n621')
    m = _digits((w, h))
    r = int(round(0.0125 * w / 0.900))
    fat = m.filter(ImageFilter.MaxFilter(2 * (r // 2) + 1)).filter(ImageFilter.MaxFilter(2 * (r - r // 2) + 1))
    # 기울여 씀(그림처럼 조금 오른쪽으로 누운 글씨)
    im.paste(Image.new('RGBA', (w, h), WHITE + (255,)), (x, y), fat)
    im.paste(Image.new('RGBA', (w, h), RED + (255,)), (x, y), m)
    x, y, w, h = cell('red')
    e = 5 * K
    d.rounded_rectangle([x + e, y + e, x + w - e, y + h - e], radius=(w - 2 * e) * 0.42, fill=WHITE + (255,))
    e += int(w * 0.125)
    d.rounded_rectangle([x + e, y + e, x + w - e, y + h - e], radius=(w - 2 * e) * 0.36, fill=RED + (255,))
    for n, t, col in (('nostep', '밟지 마시오', RED), ('danger', '위험', RED), ('rescue', '구조', WHITE), ('fuel', '연료', WHITE), ('tow', '끄는 곳', INK)):
        x, y, w, h = cell(n)
        f = ImageFont.truetype(FONT, int(h * 0.80))
        b = d.textbbox((0, 0), t, font=f)
        d.text((x + (w - b[2] - b[0]) / 2, y + (h - b[3] - b[1]) / 2), t, font=f, fill=col + (235,))
    im = im.resize((W, H), Image.LANCZOS)
    # 투명한 곳의 색은 둘레의 색으로(가장자리에 검은 테가 생기지 않게)
    a = np.array(im).astype(np.float32)
    al = a[..., 3:] / 255
    import cv2
    c, wt = a[..., :3] * al, al
    out = np.where(al > 0.02, c / np.maximum(al, 0.02), 0)
    for s in (2, 6, 20):
        cc, ww = cv2.GaussianBlur(c, (0, 0), s), cv2.GaussianBlur(wt, (0, 0), s)[..., None]
        out = np.where((al <= 0.02) & (out.sum(-1, keepdims=True) == 0) & (ww > 1e-3), cc / np.maximum(ww, 1e-3), out)
    a[..., :3] = np.clip(out, 0, 255)
    return Image.fromarray((a + 0.5).astype(np.uint8), 'RGBA')


def places():
    """[(이름, 구역, 가운데(m), 오른쪽 벡터, 아래쪽 벡터)]: 그림의 오른쪽과 아래가 지도의 어느 쪽인지.

    동체 옆의 것(구역이 left, right)은 지도가 아니라 옆에서 본 자리 (z, y)에 그대로 놓음: 꼬리로 가며 가늘어지는 곳에서도 주인의 옆 그림처럼 동그람."""
    P = []

    def put(cell, area, u, v, right, down, size=None):
        """right, down: 그림의 오른쪽/아래가 가리키는 지도의 방향(+1u, -1u ...). size: (너비, 높이) m."""
        w, h = size or CELLS[cell][1]
        c = form.spot(area, u, v)
        P.append((cell, area, c, np.array(right, float) * w / 2, np.array(down, float) * h / 2))
    # 동체 옆: 왼쪽은 기수가 왼쪽(오른쪽 = -Z), 오른쪽은 기수가 오른쪽(오른쪽 = +Z)
    for sd in (1, -1):
        def on(cell, Z, y, size=None):
            w, h = size or CELLS[cell][1]
            P.append((cell, 'left' if sd > 0 else 'right', np.array([Z, y]), np.array([-sd, 0.0]) * w / 2, np.array([0.0, -1.0]) * h / 2))
        k = 0.755
        on('round', -5.584, 0.354, (1.045 * k, 1.045 * k))
        on('n621', -4.03, 0.272)
        for z, y, h in ((-4.890, 1.014, 0.150), (-4.894, 0.863, 0.150), (-4.656, 0.347, 0.170), (-5.062, 0.353, 0.166), (-4.906, -0.230, 0.162)):
            on('red', z, y, (0.095, h))
        on('rescue', -1.545, 0.74, (0.24, 0.080))
        on('tow', -6.86, 0.06, (0.17, 0.055))
    for sd in (1, -1):
        # 날개: 위에서 보면 앞이 위쪽(아래 = 뒤 = +zeta). 윗면에서 앞을 위로 두면 오른쪽은 -x, 밑면에서는 +x
        put('round', 'up_t', sd * 7.19, 1.02, (-1, 0), (0, 1))
        k = 0.77
        put('round', 'lo_b', sd * 5.26, 0.86, (1, 0), (0, 1), (1.045 * k, 1.045 * k))
        put('nostep', 'up_t', sd * 2.60, 1.72, (-1, 0), (0, 1), (0.52, 0.083))
        put('nostep', 'lo_t', sd * 2.20, 1.42, (-1, 0), (0, 1), (0.46, 0.074))
        put('fuel', 'up_t', sd * 1.74, 0.955, (-1, 0), (0, 1), (0.20, 0.049))
        a = 78 if sd > 0 else -78
        put('danger', 'cowl', math.radians(a) * 0.768, 3.435, (0, -1) if sd > 0 else (0, 1), (1, 0) if sd > 0 else (-1, 0), (0.17, 0.055))
    return P


def table():
    """셰이더의 표: 표식마다 가운데, 자리(m)를 그림의 0..1로 바꾸는 2x2, 그림에서의 자리, 무엇의 자리인지(0 지도, 1 왼쪽 옆, -1 오른쪽 옆)."""
    T = []
    for cell, area, c, r, d in places():
        M = np.linalg.inv(np.stack([r, d], 1)) / 2                       # 지도의 차이 -> (-0.5..0.5)
        (x, y, w, h), _ = CELLS[cell]
        T.append(dict(c=c, M=M, side=dict(left=1, right=-1).get(area, 0), box=(np.abs(r) + np.abs(d)), uv=((x + w / 2) / W, (y + h / 2) / H, w / W, h / H)))
    return T


if __name__ == '__main__':
    import sys
    draw().save(sys.argv[1])
    print(len(places()), '자리')
