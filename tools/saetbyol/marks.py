"""표식과 글씨: 소용돌이 휘장, 단색 기, 둥근 별, 날개 달린 별, 번호, 글씨, 노란 세모, 바둑판 무늬. 두 드론이 그림 한 장(mark.webp)을 함께 씁니다.

모양은 주인의 그림을 보고 그렸고, 그림에서 뭉개진 작은 글씨는 뜻이 통하는 말로 바꿨습니다. 어디에 놓는지는 s4_skin.py와 s9_skin.py의 places().
python marks.py <나올 그림>
"""
import importlib
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import form

W, H = 2048, 1024
K = 3                                                          # 크게 그려서 줄임
INK, NAVY, RED, BLUE, WHITE, YELLOW, PALE = (30, 33, 38), (38, 48, 78), (205, 32, 36), (38, 58, 142), (240, 241, 240), (222, 176, 40), (205, 210, 214)
F = os.path.join(form.HERE, '..', '..', 'godot', 'fonts')
BOLD, SEMI = (os.path.join(F, 'ibmplexsanskr_IBMPlexSansKR-%s.ttf' % w) for w in ('Bold', 'SemiBold'))
#            그림에서의 자리(왼쪽 위, 너비, 높이; 픽셀)
CELLS = dict(swirl=(8, 8, 384, 384), swirl4=(400, 8, 384, 384), swirl2=(792, 8, 384, 384), round=(1184, 8, 320, 320), wings=(1512, 8, 528, 172), check=(1512, 188, 528, 92), tri=(1512, 288, 104, 104), stripe=(1624, 288, 104, 104),
             flag=(8, 464, 480, 240), air=(496, 464, 1000, 148), n4=(496, 620, 700, 136), n9=(1204, 620, 640, 136), band=(1504, 464, 440, 148),
             n33=(8, 768, 520, 112), n03=(536, 764, 480, 112), msl=(1024, 764, 560, 84), nostep=(8, 888, 420, 64), danger=(436, 888, 420, 64), fuel=(864, 888, 240, 64), earth=(1112, 888, 240, 64), hot=(1360, 888, 420, 64))


def _star(c, r, up=0.0):
    return [(c[0] + (r if i % 2 == 0 else r * 0.382) * math.sin(math.pi * i / 5 + up), c[1] - (r if i % 2 == 0 else r * 0.382) * math.cos(math.pi * i / 5 + up)) for i in range(10)]


# 날개 갈래의 줄: 끝에서의 (안쪽, 바깥쪽) 반지름(원판이 1)과 끝이 물러난 각. 줄은 모두 원판 곁의 한 점에서 갈라져 나옴(그림의 휘장을 둥글게 펴서 잰 것)
ROWS3 = ((1.97, 2.36, 0.0, 4.4), (1.50, 1.81, 6.7, 8.4), (1.18, 1.395, 8.9, 3.4))
ROWS4 = ((2.16, 2.50, 0.0, 3.5), (1.75, 2.02, 4.5, 6.5), (1.42, 1.63, 7.0, 8.0), (1.16, 1.32, 8.0, 4.5))


def _swirl(d, x, y, s, ink, rows, star=None):
    """가운데 원판과 별, 그 둘레를 도는 세 갈래의 날개. star: 별의 색(없으면 별 자리를 비워 바탕이 비침)."""
    c, r0 = (x + s / 2 - s * 0.010, y + s / 2 + s * 0.018), s / 2 / (rows[0][1] * 1.035)
    P = lambda r, a: (c[0] + r * r0 * math.cos(math.radians(a)), c[1] - r * r0 * math.sin(math.radians(a)))
    disc = lambda r, f: d.ellipse([c[0] - r0 * r, c[1] - r0 * r, c[0] + r0 * r, c[1] + r0 * r], fill=f)
    disc(1.0 if star is None else 1.04, ink + (255,))
    if star is not None:
        disc(1.0, WHITE + (255,))
    d.polygon(_star((c[0], c[1] + r0 * 0.04), r0 * (0.86 if star is None else 0.92)), fill=(0, 0, 0, 0) if star is None else star + (255,))
    for tip in (77.0, -43.0, -163.0):
        for a, b, eb, ea in rows:                                    # (100도를 돌며 1.11에서 끝의 반지름까지 고르게 멀어짐)
            t = np.linspace(0, 1, 61)
            o = [P(1.11 + (b - 1.11) * (1 - k), tip + 100.0 * k) for k in np.linspace(eb / 100.0, 1, 61)]
            i = [P(1.11 + (a - 1.11) * (1 - k), tip + 100.0 * k) for k in np.linspace(ea / 100.0, 1, 61)]
            d.polygon(o + i[::-1], fill=ink + (255,))


def _round(d, x, y, s):
    """파란 테, 흰 테, 붉은 테 속의 붉은 별: 별의 꼭짓점 사이에 테를 끊는 흰 줄 다섯."""
    c, R = (x + s / 2, y + s / 2), s / 2 * 0.985
    disc = lambda r, col: d.ellipse([c[0] - r * R, c[1] - r * R, c[0] + r * R, c[1] + r * R], fill=col + (255,))
    for r, col in ((1.0, BLUE), (0.895, WHITE), (0.815, RED), (0.720, WHITE)):
        disc(r, col)
    for i in range(5):
        a = 2 * math.pi * i / 5
        u, v = (math.sin(a), -math.cos(a)), (math.cos(a), math.sin(a))
        d.polygon([(c[0] + (u[0] * r + v[0] * w) * R, c[1] + (u[1] * r + v[1] * w) * R) for r, w in ((0.66, -0.022), (1.03, -0.022), (1.03, 0.022), (0.66, 0.022))], fill=WHITE + (255,))
    d.polygon(_star(c, 0.66 * R), fill=RED + (255,))


def _wings(d, x, y, w, h):
    """둥근 테 속의 별과 양옆으로 뻗은 세 줄의 날개."""
    c, r = (x + w / 2, y + h * 0.515), h * 0.47
    col = (78, 84, 92)
    for s in (1, -1):
        for i, (l, t0) in enumerate(((0.485, 0.040), (0.405, 0.265), (0.300, 0.490))):
            y0, y1 = y + h * (t0 + 0.055), y + h * (t0 + 0.055 + 0.165)
            k = 0.62 * (y1 - y0)
            a = lambda q: math.sqrt(max((1.10 * r) ** 2 - (q - c[1]) ** 2, 0))
            d.polygon([(c[0] + s * a(y0), y0), (c[0] + s * w * l, y0), (c[0] + s * (w * l - k), y1), (c[0] + s * a(y1), y1)], fill=col + (255,))
    ring = lambda q, f: d.ellipse([c[0] - q * r, c[1] - q * r, c[0] + q * r, c[1] + q * r], fill=f)
    ring(1.06, (0, 0, 0, 0))
    ring(1.0, col + (255,))
    ring(0.90, (0, 0, 0, 0))
    ring(0.80, col + (255,))
    ring(0.69, (0, 0, 0, 0))
    d.polygon(_star((c[0], c[1] + r * 0.02), 0.66 * r), fill=col + (255,))


def _text(im, cell, t, col, font, fill=0.965, high=0.94, spread=0.0, thick=0.20):
    """칸에 꽉 차게 쓴 글씨. spread: 글자 사이를 벌리는 정도(글자 높이에 대한 비율)."""
    x, y, w, h = cell
    f = ImageFont.truetype(font, 400)
    m = Image.new('L', (int(400 * (len(t) + 2) * 1.4), 700), 0)
    a, px = ImageDraw.Draw(m), 60
    for c in t:
        if c == '1':                                                  # (이 글꼴의 1은 밑에 받침이 있어 그림과 다름: 받침 없는 1로)
            b = f.getbbox('0')
            y0, h_ = 60 + b[1], b[3] - b[1]
            a.polygon([(px + h_ * q, y0 + h_ * v) for q, v in ((0.03, 0.17), (0.17, 0.115), (0.245, 0.0), (0.245 + thick * 0.86, 0.0), (0.245 + thick * 0.86, 1.0), (0.245 - thick * 0.14, 1.0), (0.245 - thick * 0.14, 0.165 + thick * 0.75), (0.03, 0.165 + thick * 0.75))], fill=255)
            px += h_ * (0.245 + thick * 0.86 + 0.13) + 400 * spread
            continue
        a.text((px, 60), c, font=f, fill=255)
        px += a.textlength(c, font=f) + 400 * spread
    m = m.crop(m.getbbox())
    k = min(w * fill / m.width, h * high / m.height)
    m = m.resize((max(1, int(m.width * k)), max(1, int(m.height * k))), Image.LANCZOS)
    im.paste(Image.new('RGBA', m.size, col + (255,)), (int(x + (w - m.width) / 2), int(y + (h - m.height) / 2)), m)


def draw():
    im = Image.new('RGBA', (W * K, H * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cell = {n: tuple(v * K for v in q) for n, q in CELLS.items()}
    for n, col, rows, star in (('swirl', INK, ROWS3, None), ('swirl4', INK, ROWS4, None), ('swirl2', NAVY, ROWS4, RED)):
        x, y, s, _ = cell[n]
        _swirl(d, x, y, s, col, rows, star)
    x, y, s, _ = cell['round']
    _round(d, x, y, s)
    _wings(d, *cell['wings'])
    # 노란 세모: 테만 노랗고 속은 어두운 느낌표
    x, y, w, h = cell['tri']
    q = lambda k: [(x + w * (0.5 + (a - 0.5) * k), y + h * (0.62 + (b - 0.62) * k)) for a, b in ((0.5, 0.06), (0.97, 0.90), (0.03, 0.90))]
    d.polygon(q(1.0), fill=YELLOW + (255,))
    d.polygon(q(0.60), fill=(64, 60, 44, 255))
    d.rectangle([x + w * 0.475, y + h * 0.46, x + w * 0.525, y + h * 0.65], fill=YELLOW + (255,))
    d.rectangle([x + w * 0.475, y + h * 0.69, x + w * 0.525, y + h * 0.735], fill=YELLOW + (255,))
    # 바둑판 무늬 두 줄
    x, y, w, h = cell['check']
    n = 14
    for i in range(n):
        for j in range(2):
            d.rectangle([x + w * i / n, y + h * j / 2, x + w * (i + 1) / n - 1, y + h * (j + 1) / 2 - 1], fill=(INK if (i + j) % 2 == 0 else PALE) + (255,))
    # 옅은 줄 둘
    x, y, w, h = cell['stripe']
    for a, b in ((0.06, 0.36), (0.64, 0.94)):
        d.rectangle([x, y + h * a, x + w, y + h * b], fill=PALE + (255,))
    # 단색 기: 위와 아래의 띠, 흰 줄 둘, 넓은 가운데, 앞쪽의 흰 원과 별(별 쪽이 그림의 왼쪽 = 기수 쪽)
    x, y, w, h = cell['flag']
    d.rectangle([x, y, x + w, y + h], fill=INK + (255,))
    for a in (0.165, 0.810):
        d.rectangle([x, y + h * a, x + w, y + h * (a + 0.026)], fill=PALE + (255,))
    c, r = (x + w * 0.335, y + h * 0.5), h * 0.215
    d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=PALE + (255,))
    d.polygon(_star((c[0], c[1] + r * 0.03), r * 0.90), fill=INK + (255,))
    # 꼬리의 띠: 비스듬한 어두운 쐐기와 그 속의 별, 아래로 이어진 줄
    x, y, w, h = cell['band']
    d.polygon([(x + w * a, y + h * b) for a, b in ((0.0, 0.08), (0.56, 0.08), (0.86, 0.80), (1.0, 0.86), (1.0, 0.96), (0.62, 0.96), (0.30, 0.62), (0.10, 0.20), (0.0, 0.18))], fill=INK + (255,))
    d.polygon(_star((x + w * 0.52, y + h * 0.42), h * 0.20), fill=PALE + (255,))
    for n, t, col, k, f, th in (('air', '조선인민군공군', INK, 0.02, BOLD, 0.2), ('n4', '21070601', INK, 0.05, SEMI, 0.165), ('n9', '2101007', INK, 0.05, BOLD, 0.21), ('n33', '21033무인', INK, 0.0, BOLD, 0.21), ('n03', '2103무인', INK, 0.0, BOLD, 0.21), ('msl', '113030517', (150, 156, 158), 0.04, SEMI, 0.165),
                                ('nostep', '밟지 마시오', INK, 0.0, BOLD, 0.2), ('danger', '위험 · 물러서시오', RED, 0.0, BOLD, 0.2), ('fuel', '연료', INK, 0.0, BOLD, 0.2), ('earth', '접지', INK, 0.0, BOLD, 0.2), ('hot', '위험 · 뜨거운 바람', RED, 0.0, BOLD, 0.2)):
        _text(im, cell[n], t, col, f, spread=k, thick=th)
    im = im.resize((W, H), Image.LANCZOS)
    # 투명한 곳의 색은 둘레의 색으로(가장자리에 검은 테가 생기지 않게)
    import cv2
    a = np.array(im).astype(np.float32)
    al = a[..., 3:] / 255
    c, wt = a[..., :3] * al, al
    out = np.where(al > 0.02, c / np.maximum(al, 0.02), 0)
    for s in (2, 6, 20):
        cc, ww = cv2.GaussianBlur(c, (0, 0), s), cv2.GaussianBlur(wt, (0, 0), s)[..., None]
        out = np.where((al <= 0.02) & (out.sum(-1, keepdims=True) == 0) & (ww > 1e-3), cc / np.maximum(ww, 1e-3), out)
    a[..., :3] = np.clip(out, 0, 255)
    return Image.fromarray((a + 0.5).astype(np.uint8), 'RGBA')


# ================================================================ 자리
class Put:
    """표식을 놓는 상자. 오른쪽과 아래는 모두 겉면 위의 실제 방향이고, 지도의 방향으로 바꾸는 일은 여기서 합니다(끝으로 좁아지는 날개에서도 찌그러지지 않게)."""

    def __init__(s):
        s.P = []

    def _add(s, name, cell, area, u, v, J, right, down, size):
        c = form.CHART.spot(area, u, v)
        s.P.append((name, cell, c, J @ (np.array(right, float) * size[0] / 2), J @ (np.array(down, float) * size[1] / 2)))

    def side(s, cell, hull, z, y, size, sides=(1, -1), flip=False, turn=0.0):
        """동체 옆(z, 높이 y). 왼쪽 면에서 보면 기수가 왼쪽이라 그림의 오른쪽은 -z, 오른쪽 면에서는 +z. flip: 그림의 왼쪽이 늘 기수 쪽이 되게(기). turn: 기울임(도, 뒤가 올라가면 양수)."""
        import skin
        v = float(skin.side(form.HULLS[hull], z, y))
        for sd in sides:
            r = np.array([-sd, 0.0])
            d = np.array([0.0, 1.0])
            if turn:
                a = math.radians(turn)
                r = np.array([-sd * math.cos(a), -sd * math.sin(a)])
                d = np.array([-math.sin(a), math.cos(a)])
            s._add('%s %s%s' % (cell, hull, '_l' if sd > 0 else '_r'), cell, hull + ('_l' if sd > 0 else '_r'), z, v, np.eye(2), r * (sd if flip else 1), d, size)

    def wing(s, cell, wing, x, c, size, face, sides=(1, -1), right=None, down=None, area=None):
        """날개 위: 날개를 따라 x, 코드 비율 c. face: 't' 윗면, 'b' 아랫면. right, down: (날개 끝 쪽, 뒤쪽)으로 적은 그림의 오른쪽과 아래(안 적으면 앞이 위)."""
        w = form.WINGS[wing]
        k, R = float(w.c(x)), max(float(w.c(0)), float(w.c(w.L)))
        dc = (w.chord[1] - w.chord[0]) / w.L
        J = np.array([[1.0, 0.0], [-(w.sweep + c * dc) * R / k, R / k]])
        for sd in sides:
            up = (sd > 0) == (face == 't')                      # 앞을 위로 두고 볼 때 날개 끝이 왼쪽인지
            r = np.array(right if right is not None else (-1.0 if up else 1.0, 0.0), float)
            d = np.array(down if down is not None else (0.0, 1.0), float)
            s._add('%s %s %s%d' % (cell, wing, face, sd), cell, (area or wing) + '_' + face + ('l' if sd > 0 else 'r'), x, c * R, J, r, d, size)

    def at(s, cell, area, u, v, right, down, size):
        s._add('%s %s' % (cell, area), cell, area, u, v, np.eye(2), right, down, size)


def table():
    """셰이더의 표: 표식마다 가운데, 지도의 자리(m)를 그림의 0..1로 바꾸는 2x2, 그림에서의 자리."""
    T = []
    for name, cell, c, r, d in importlib.import_module(form.KIND + '_skin').places():
        M = np.linalg.inv(np.stack([r, d], 1)) / 2                       # 지도의 차이 -> (-0.5..0.5)
        x, y, w, h = CELLS[cell]
        T.append(dict(name=name, c=c, M=M, box=np.abs(r) + np.abs(d), uv=((x + w / 2) / W, (y + h / 2) / H, w / W, h / H)))
    return T


if __name__ == '__main__':
    draw().save(sys.argv[1])
