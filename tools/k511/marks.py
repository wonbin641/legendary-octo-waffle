"""칠로 쓴 글씨와 붙인 표지: 범퍼의 부대 이름과 차 번호, 다리 통과 등급의 노란 동그라미, 바퀴 위의 공기압, 연료통의 글, 뒷문의 적재량. 글은 모두 게임 소품으로 새로 지은 것입니다(실제 부대가 아님).

python marks.py 나올곳.png  -> RGBA 한 장"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from form import *

FONTS = os.path.join(HERE, '..', '..', 'godot', 'fonts')
FACE_ = dict(bold='ibmplexsanskr_IBMPlexSansKR-Bold.ttf', reg='ibmplexsanskr_IBMPlexSansKR-Regular.ttf', semi='ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf')
W, H, SS = 1024, 512, 3
COLS, ROWS, CW, CH = 8, 4, 128, 48                                     # 번호 서른둘: 칸마다 하나(게임의 셰이더가 칸을 고름)
SPOT = dict(num=(0, 0, CW, CH), unit=(8, 204, 300, 72), disc=(320, 200, 112, 112), air=(440, 204, 220, 44), fuel=(672, 204, 110, 56), fire=(792, 204, 224, 56), load=(8, 288, 300, 56), plate=(440, 264, 260, 170), number2=(0, 0, CW, CH))
STEP = (CW / W, CH / H, COLS)
WHITE, INK, YELLOW = (222, 222, 210, 255), (20, 21, 20, 255), (214, 172, 40, 255)


def uv(name):
    x, y, w, h = SPOT[name]
    return (x + 1.0) / W, (y + 1.0) / H, (x + w - 1.0) / W, (y + h - 1.0) / H


def draw():
    im = Image.new('RGBA', (W * SS, H * SS), (222, 222, 210, 0))
    d = ImageDraw.Draw(im)
    font = lambda k, px: ImageFont.truetype(os.path.join(FONTS, FACE_[k]), int(px * SS))
    def text(name, t, px, dy=0, k='bold', fill=WHITE, at=None):
        x, y, w, h = SPOT[name]
        p = at or (x + w / 2, y + h / 2)
        d.text((p[0] * SS, (p[1] + dy) * SS), t, fill, font(k, px), 'mm')
    for i in range(COLS * ROWS):
        text('num', '수송 %02d' % (i + 1), 31, at=(CW * (i % COLS) + CW / 2, CH * (i // COLS) + CH / 2))
    text('unit', '야르 수송', 62)
    x, y, w, h = SPOT['disc']
    d.ellipse([(x + 4) * SS, (y + 4) * SS, (x + w - 4) * SS, (y + h - 4) * SS], YELLOW)
    d.ellipse([(x + 9) * SS, (y + 9) * SS, (x + w - 9) * SS, (y + h - 9) * SS], None, INK, 3 * SS)
    text('disc', '10', 58, fill=INK)
    text('air', '공기압 50', 38)
    text('fuel', '경유', 46)
    text('fire', '화기 엄금', 44, fill=(178, 30, 24, 255))
    text('load', '적재 2.5톤', 46)
    x, y, w, h = SPOT['plate']
    d.rectangle([x * SS, y * SS, (x + w) * SS, (y + h) * SS], (196, 190, 168, 255))
    d.rounded_rectangle([(x + 7) * SS, (y + 7) * SS, (x + w - 7) * SS, (y + h - 7) * SS], 8 * SS, None, (70, 66, 52, 255), 2 * SS)
    P = (46, 44, 38, 255)
    text('plate', '두돈반 수송차', 32, at=(x + w / 2, y + 36), fill=P)
    for i, t in enumerate(('제원판  야르 제11호', '무게와 크기는 정비표를 볼 것', '점검  2029. 3.')):
        text('plate', t, 19, at=(x + w / 2, y + 74 + i * 30), fill=P, k='semi')
    return im.resize((W, H), Image.LANCZOS)


def build(b):
    """글씨 조각들. 재질: letters(칠한 글씨, 비치는 곳은 밑의 무늬), number(차마다 다른 번호), label(통째로 붙인 표지)."""
    from hold import Face
    from kit import Piece
    def stick(F, u, v, w, name, mat='letters', bone='body', h=None, up=0.0018, turn=0):
        x, y, W_, H_ = SPOT[name]
        h = h or w * H_ / W_
        q = [F.pt(u + a * w / 2, v + c * h / 2, up) for a, c in ((-1, 1), (1, 1), (1, -1), (-1, -1))]
        a, e, c, g = uv(name)
        b.add(Piece(np.array(q, float), [(3, 2, 1, 0)], 0), mat, bone, uv=np.array([(a, e), (c, e), (c, g), (a, g)]), tag='flat')
    s_ = 0.355 / math.hypot(1, 0.355)
    for s, n, m in ((1, 'unit', 'letters'), (-1, 'num', 'number')):    # 앞 범퍼의 양쪽 끝(뒤로 꺾인 면)
        x = s * 0.885
        F = Face((x, 0.915, Z_BUMP - (0.885 - 0.700) * 0.355 - 0.012), (1, 0, -s * 0.355), (0, 1, 0))
        stick(F, 0, 0, 0.330, n, m, 'bump', up=0.0025)
    stick(Face((-0.505, 1.262, ZG + 0.0112), (1, 0, 0), (0, 1, 0)), 0, 0, 0.112, 'disc', up=0.0010)
    R_ = Face((0, 0, Z0), (-1, 0, 0), (0, 1, 0))                       # 뒷문: 왼쪽 칸에 부대, 오른쪽 칸에 번호, 가운데 적재량
    stick(R_, -0.825, 1.560, 0.330, 'unit', 'letters', 'gate', up=-0.0155)
    stick(R_, 0.825, 1.560, 0.330, 'num', 'number', 'gate', up=-0.0155)
    stick(R_, -0.250, 1.560, 0.300, 'load', 'letters', 'gate', up=-0.0155)
    for s in (1, -1):
        F = Face((s * BX, 0, 0), (0, 0, -s), (0, 1, 0))
        for z in (MZ, RZ):
            stick(F, -s * z, 1.270, 0.230, 'air', up=0.0016, bone='bed')
    T_ = Face((-(RAIL + 0.110 + 0.400), 0.731, 0), (0, 0, 1), (0, 1, 0))
    stick(T_, 0.570, 0.080, 0.110, 'fuel', bone='tank')
    stick(T_, 0.220, 0.060, 0.200, 'fire', bone='tank')
    stick(Face((-0.120, 1.655, 1.5665), (-1, 0, 0), (0, 1, 0.06)), 0, 0, 0.115, 'plate', 'label')


if __name__ == '__main__':
    draw().save(sys.argv[1])
