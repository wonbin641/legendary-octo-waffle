"""신궁의 글씨 조각: 겉면에서 1 mm쯤 띄운 얇은 판에 글씨 그림(label.png) 한 장을 나눠 붙입니다. 글은 모두 게임 소품으로 새로 지은 것입니다.

python labels.py 나올곳.png  -> RGBA 한 장"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from form import *
from kit import *

FONTS = os.path.join(ROOT, 'godot', 'fonts')
FACE = dict(bold='ibmplexsanskr_IBMPlexSansKR-Bold.ttf', reg='ibmplexsanskr_IBMPlexSansKR-Regular.ttf', semi='ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf', black='blackhansans_BlackHanSans-Regular.ttf')
W, H, PAD, SS = 1024, 1024, 8, 3
OFF = 0.0009
# 이름: (가로 m, 세로 m, mm마다 픽셀)
SIZE = dict(red=(0.066, 0.046, 6.0), arrow=(0.150, 0.026, 3.4), slot=(0.026, 0.040, 5.4), data=(0.050, 0.030, 7.6), care=(0.044, 0.016, 7.6), tube=(0.215, 0.017, 4.4), heavy=(0.052, 0.034, 5.8),
            crate=(0.250, 0.105, 2.0), upright=(0.075, 0.075, 2.4), lot=(0.110, 0.012, 4.4), rear=(0.120, 0.020, 4.0), arrowL=(0.150, 0.026, 3.4), rearL=(0.120, 0.020, 4.0))
WHITE, YELLOW, INK, RED = (222, 222, 210, 255), (214, 178, 62, 255), (22, 23, 22, 255), (138, 28, 22, 255)


def layout():
    out, sky = {}, np.full(W, PAD)
    for n in sorted(SIZE, key=lambda n: -SIZE[n][1] * SIZE[n][2]):
        w, h = (int(round(SIZE[n][k] * SIZE[n][2] * 1000)) for k in (0, 1))
        y, x = min((int(sky[x:x + w + PAD].max()), x) for x in range(PAD, W - w - PAD, 4))
        out[n] = (x, y, w, h)
        sky[x - PAD // 2:x + w + PAD] = y + h + PAD
    assert max(y + h for x, y, w, h in out.values()) + PAD <= H
    return out


LAYOUT = layout()


def uv(name):
    x, y, w, h = LAYOUT[name]
    return (x + 0.5) / W, (y + 0.5) / H, (x + w - 0.5) / W, (y + h - 0.5) / H


class Pen:
    """이름표 하나 안에서 mm로 그림(왼쪽 위가 0, 0)."""

    def __init__(s, im, name):
        x, y, w, h = LAYOUT[name]
        s.d, s.o, s.k, s.w, s.h = ImageDraw.Draw(im), (x * SS, y * SS), SIZE[name][2] * SS, SIZE[name][0] * 1000, SIZE[name][1] * 1000

    def at(s, x, y):
        return s.o[0] + x * s.k, s.o[1] + y * s.k

    def box(s, x0, y0, x1, y1, fill=None, line=None, wd=0.4, r=0.0):
        s.d.rounded_rectangle([*s.at(x0, y0), *s.at(x1, y1)], r * s.k, fill, line, max(1, int(wd * s.k)))

    def poly(s, P, fill):
        s.d.polygon([s.at(*p) for p in P], fill)

    def text(s, x, y, t, mm, fill, face='bold', a='mm', gap=0.0):
        f = ImageFont.truetype(os.path.join(FONTS, FACE[face]), int(mm * s.k * 1.38))
        s.d.text(s.at(x, y), t, fill, f, a)


def draw(path):
    im = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0))
    p = Pen(im, 'red')
    p.box(0.3, 0.3, 65.7, 45.7, RED, None, r=2.5)
    p.box(2.0, 2.0, 64.0, 44.0, None, WHITE, 0.5, 1.6)
    p.text(33, 9.6, '위 험  DANGER', 5.4, WHITE)
    p.box(5, 15.0, 61, 15.5, WHITE)
    for i, t in enumerate(('발사관 뒤에 서지 마시오', '돌릴 때 손이 끼지 않게', 'KEEP CLEAR OF THE REAR')):
        p.text(33, 21.0 + 8.0 * i, t, 4.0 if i < 2 else 3.4, WHITE, 'semi')
    for n, f in (('arrow', lambda x: x), ('arrowL', lambda x: 150 - x)):       # (왼쪽 옆에 붙는 것은 앞이 글의 왼쪽)
        Pen(im, n).poly([(f(x), y) for x, y in ((148, 13), (128, 4.5), (128, 10.6), (34, 10.6), (22, 3.0), (15, 3.0), (21, 13), (15, 23.0), (22, 23.0), (34, 15.4), (128, 15.4), (128, 21.5))], WHITE)
    p = Pen(im, 'slot')
    p.box(0.4, 0.4, 25.6, 39.6, (16, 17, 16, 255), WHITE, 0.7, 2.0)
    p.box(6.0, 5.0, 20.0, 25.0, (54, 60, 50, 255), WHITE, 0.5, 6.5)
    p.text(13, 32.5, '점검창', 4.4, WHITE)
    p = Pen(im, 'data')
    p.box(0.2, 0.2, 49.8, 29.8, (206, 206, 194, 255), None, r=1.2)
    p.box(1.2, 1.2, 48.8, 28.8, None, INK, 0.3, 0.8)
    p.text(3, 5.2, '조준장치 (모형)', 3.6, INK, a='lm')
    p.box(2.4, 8.6, 47.6, 8.9, INK)
    for i, (a, b_) in enumerate((('품명', 'YARR-07 소품'), ('번호', '07-1101'), ('제작', '야르 공작반'), ('무게', '보기보다 가벼움'))):
        p.text(3, 12.2 + 4.6 * i, a, 2.5, INK, 'semi', 'lm')
        p.text(13, 12.2 + 4.6 * i, b_, 2.5, INK, 'reg', 'lm')
    for i, wd in enumerate((.5, .3, .8, .3, .5, .9, .3, .4, .7, .3, .5, .3, .8, .4)):
        p.box(37.0 + i * 0.76, 20.6, 37.0 + i * 0.76 + wd * 0.62, 27.0, INK)
    p = Pen(im, 'care')
    p.box(0.2, 0.2, 43.8, 15.8, YELLOW, None, r=1.0)
    p.box(1.0, 1.0, 43.0, 15.0, None, INK, 0.3, 0.6)
    p.text(22, 5.6, '렌즈에 손대지 마시오', 3.1, INK)
    p.text(22, 11.0, 'DO NOT TOUCH LENS', 2.6, INK, 'semi')
    p = Pen(im, 'tube')
    p.text(2, 8.6, '신궁', 9.0, YELLOW, 'black', 'lm')
    p.text(34, 5.0, 'YARR-07  SINGUNG', 4.6, YELLOW, a='lm')
    p.text(34, 12.6, '게임용 모형  INERT PROP', 3.6, YELLOW, 'semi', 'lm')
    p.text(101, 8.6, '07-0312', 6.2, WHITE, a='lm')
    p.box(146, 4.0, 212, 4.6, YELLOW)
    p.text(146, 10.2, '2인 운반 · 던지지 말 것', 4.0, YELLOW, 'semi', 'lm')
    p = Pen(im, 'heavy')
    p.box(0.2, 0.2, 51.8, 33.8, (196, 196, 184, 255), None, r=1.4)
    p.box(1.2, 1.2, 50.8, 32.8, None, INK, 0.3, 1.0)
    p.text(26, 6.6, '받침대', 5.0, INK)
    p.text(26, 15.0, '다리를 모두 편 뒤', 3.4, INK, 'semi')
    p.text(26, 20.4, '핀을 꽂으시오', 3.4, INK, 'semi')
    p.text(26, 27.6, 'LOCK ALL 3 LEGS', 3.2, INK, 'semi')
    p = Pen(im, 'crate')
    p.text(125, 22, '신궁  부속 상자', 23, WHITE, 'black')
    p.text(125, 53, 'YARR-07   1 / 2', 15, WHITE)
    p.text(125, 78, '취급주의  FRAGILE', 13, WHITE, 'semi')
    p.box(6, 93, 244, 95, WHITE)
    p = Pen(im, 'upright')
    for x in (22, 53):
        p.poly([(x, 8), (x + 12, 26), (x + 5, 26), (x + 5, 54), (x - 5, 54), (x - 5, 26), (x - 12, 26)], WHITE)
    p.box(6, 60, 69, 65, WHITE)
    p = Pen(im, 'lot')
    p.text(2, 6.2, 'LOT 07-11  ·  검사 필  ·  2인 1조', 5.4, WHITE, 'semi', 'lm')
    Pen(im, 'rear').text(60, 10.2, '◀ 뒤쪽 위험 REAR', 9.6, WHITE)
    Pen(im, 'rearL').text(60, 10.2, 'REAR 뒤쪽 위험 ▶', 9.6, WHITE)
    im = im.resize((W, H), Image.LANCZOS)
    a = np.asarray(im).astype(np.float32) / 255
    # 빈 곳의 색은 가장 가까운 글씨의 색으로(멀리서 볼 때 가장자리가 검게 번지지 않게), 글씨는 군데군데 옅게 벗겨짐
    from scipy.ndimage import distance_transform_edt, gaussian_filter
    k = a[..., 3] > 0.5
    ix = distance_transform_edt(~k, return_distances=False, return_indices=True)
    rgb = np.where(k[..., None], a[..., :3], a[ix[0], ix[1], :3])
    r = np.random.default_rng(4)
    n = gaussian_filter(r.random((H, W)), 1.1) * 3 + gaussian_filter(r.random((H, W)), 5) * 9
    n = (n - n.mean()) / n.std()
    al = a[..., 3] * (1 - 0.75 * np.clip((n - 1.95) / 0.5, 0, 1))
    o = np.concatenate([rgb * (1 - 0.05 * np.clip(n, -1, 2))[..., None], al[..., None]], 2)
    Image.fromarray((np.clip(o, 0, 1) * 255 + 0.5).astype(np.uint8)).save(path)


# ================================================================ 붙이기
def patch(b, name, f, bone, nu=1, nv=1):
    """f(u, v): u 왼쪽 0..1, v 위 0..1 -> 점. 보는 사람 쪽으로 겉이 나옴."""
    u0, v0, u1, v1 = uv(name)
    co = [f(i / nu, j / nv) for j in range(nv + 1) for i in range(nu + 1)]
    q = [(u0 + (u1 - u0) * i / nu, v0 + (v1 - v0) * j / nv) for j in range(nv + 1) for i in range(nu + 1)]
    w = nu + 1
    b.add(Piece(np.array(co, float), [(j * w + i, (j + 1) * w + i, (j + 1) * w + i + 1, j * w + i + 1) for j in range(nv) for i in range(nu)], 60), 'label', bone, None, 'label', np.array(q, float))


def flat(b, name, c, n, bone, up=(0, 1, 0), k=1.0):
    w, h, _ = SIZE[name]
    n = np.asarray(n, float) / np.linalg.norm(n)
    r = np.cross(up, n)
    r /= np.linalg.norm(r)
    up = np.cross(n, r)
    c = np.asarray(c, float) + n * OFF
    patch(b, name, lambda u, v: c + r * (u - 0.5) * w * k + up * (0.5 - v) * h * k, bone)


def along(b, name, c, az, z, r, bone, ahead=1, k=1.0, M=None):
    """발사관(축 c, 반지름 r)에 감아 붙임. az: 옆(왼쪽 +x가 0)에서 위로 잰 각, ahead: 글의 오른쪽이 앞(+z)이면 1."""
    w, h, _ = SIZE[name]
    def f(u, v):
        a = math.radians(az) + (0.5 - v) * h * k / r
        side = -1 if ahead > 0 else 1            # (왼쪽 옆에서 보면 앞이 왼쪽, 오른쪽 옆에서 보면 앞이 오른쪽)
        p = np.array([-side * 0 + (r + OFF) * math.cos(a) * (1 if ahead < 0 else -1), (r + OFF) * math.sin(a), z + (u - 0.5) * w * k * (1 if ahead > 0 else -1)])
        return np.asarray(c) + p if M is None else M(p)
    patch(b, name, f, bone, 1, 8)


def build(b):
    import launcher as L
    ax = np.array([TX, TY, 0.0])
    # 발사관: 오른쪽 옆(글의 오른쪽이 앞)과 왼쪽 옆(글의 오른쪽이 뒤)
    for s in (1, -1):
        along(b, 'arrow' if s > 0 else 'arrowL', ax, 6, -0.655, R, 'tube', s)
        along(b, 'tube', ax, -16, 0.345 if s > 0 else 0.350, R, 'tube', s, 0.86)
        along(b, 'rear' if s > 0 else 'rearL', ax, -10, -0.445, R, 'tube', s, 0.9)
    for i in range(3):                       # 관 가운데의 네모난 점검창 셋
        along(b, 'slot', ax, 30, -0.195 - 0.034 * i, R, 'tube', -1)
    # 조준기 왼쪽 옆면
    xl = 0.047 + DX + 0.146 / 2
    flat(b, 'data', (xl + 0.0027, 1.118 + UP, 0.056), (1, 0, 0), 'tilt', k=0.92)
    flat(b, 'care', (0.074 + DX + 0.054, 1.186 + UP, 0.045), (1, 0, 0), 'tilt', k=0.9)
    flat(b, 'care', (0.047 + DX, 1.105 + UP, -0.0120), (0, 0, -1), 'tilt', k=0.8)
    # 기둥: 붉은 판(왼쪽 앞), 받침대 이름판(뒤)
    def post(name, az, y, r, k=1.0, bone='turn'):
        w, h, _ = SIZE[name]
        patch(b, name, lambda u, v: L.polar(r + OFF, az + math.degrees((u - 0.5) * w * k / r), y + (0.5 - v) * h * k), bone, 10, 1)
    post('red', 62, 0.640, 0.0405, 0.92)
    post('heavy', -118, 0.560, 0.0405, 0.80)
    # 예비 발사관과 상자
    for x, y, z, a in L.SPARES:
        q = Bag()
        for s in (1, -1):
            along(q, 'tube', (0, 0, 0), 12, -0.060, R, 'spare', s)
            along(q, 'lot', (0, 0, 0), -14, 0.170, R, 'spare', s)
        L.turned(q, b, a, (x, y, z))
    x, y, z, a = L.CRATE
    q = Bag()
    flat(q, 'crate', (0, 0.098, 0.1508), (0, 0, 1), 'spare', k=0.92)
    flat(q, 'crate', (0, 0.2392, 0.0), (0, 1, 0), 'spare', up=(0, 0, -1), k=1.0)
    for s in (1, -1):
        flat(q, 'upright', (s * 0.2305, 0.0560, 0.045), (s, 0, 0), 'spare', k=0.9)
    L.turned(q, b, a, (x, 0, z))


if __name__ == '__main__':
    draw(sys.argv[1])
    print(LAYOUT)
