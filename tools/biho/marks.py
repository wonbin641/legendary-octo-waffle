"""칠로 쓴 글씨와 붙인 표지: 앞 흙받이의 부대 이름과 차 번호, 레이더 기둥의 노란 주의 표지, 포탑 뒤의 이름판. 글은 모두 게임 소품으로 새로 지은 것입니다(실제 부대가 아님).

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
# 이름: 그림에서의 자리 (x, y, w, h). num은 네 줄: 차마다 한 줄씩 아래 것을 씀(게임의 셰이더가 NUM만큼 내림)
SPOT = dict(unit=(8, 6, 488, 116), num=(528, 6, 488, 116), care=(8, 136, 320, 144), plate=(8, 294, 280, 207))
NUM = 126 / H
WHITE, INK, YELLOW = (226, 226, 214, 255), (20, 21, 20, 255), (216, 176, 44, 255)


def uv(name):
    x, y, w, h = SPOT[name]
    return (x + 0.5) / W, (y + 0.5) / H, (x + w - 0.5) / W, (y + h - 0.5) / H


def draw():
    im = Image.new('RGBA', (W * SS, H * SS), (226, 226, 214, 0))       # (비치는 곳도 흰색: 작은 그림에서 가장자리가 검어지지 않게)
    d = ImageDraw.Draw(im)
    font = lambda k, px: ImageFont.truetype(os.path.join(FONTS, FACE_[k]), int(px * SS))
    def text(name, t, px, dy=0, k='bold', fill=WHITE, at=None, a='mm'):
        x, y, w, h = SPOT[name]
        p = at or (x + w / 2, y + h / 2)
        d.text((p[0] * SS, (p[1] + dy) * SS), t, fill, font(k, px), a)
    text('unit', '야르 방공', 92)
    for i in range(4):
        text('num', '비호 %d' % (i + 1), 92, 126 * i)
    # 노란 주의 표지
    x, y, w, h = SPOT['care']
    d.rectangle([x * SS, y * SS, (x + w) * SS, (y + h) * SS], YELLOW)
    d.rectangle([(x + 6) * SS, (y + 6) * SS, (x + w - 6) * SS, (y + h - 6) * SS], None, INK, 4 * SS)
    q = [(x + 58, y + 26), (x + 96, y + 96), (x + 20, y + 96)]
    d.polygon([(a * SS, b * SS) for a, b in q], INK)
    q = [(x + 58, y + 42), (x + 84, y + 89), (x + 32, y + 89)]
    d.polygon([(a * SS, b * SS) for a, b in q], YELLOW)
    d.rectangle([(x + 55) * SS, (y + 56) * SS, (x + 61) * SS, (y + 74) * SS], INK)
    d.ellipse([(x + 55) * SS, (y + 78) * SS, (x + 61) * SS, (y + 84) * SS], INK)
    text('care', '회전 주의', 46, at=(x + 208, y + 52), fill=INK)
    text('care', '돌 때 다가가지 말 것', 20, at=(x + 208, y + 92), fill=INK, k='semi')
    text('care', '손대기 전 전원 끄기', 17, at=(x + w / 2, y + 119), fill=INK, k='semi')
    # 이름판: 바랜 상아색 바탕에 검은 글(그림의 것도 이런 색)
    x, y, w, h = SPOT['plate']
    d.rectangle([x * SS, y * SS, (x + w) * SS, (y + h) * SS], (203, 190, 146, 255))
    d.rounded_rectangle([(x + 7) * SS, (y + 7) * SS, (x + w - 7) * SS, (y + h - 7) * SS], 8 * SS, None, (70, 66, 52, 255), 2 * SS)
    P = (52, 50, 42, 255)
    text('plate', '비호 복합', 34, at=(x + w / 2, y + 38), fill=P)
    for i, t in enumerate(('자주 대공포', '제원판  야르 제07호', '무게와 크기는 정비표를 볼 것', '점검  2029. 2.')):
        text('plate', t, 19 if i else 22, at=(x + w / 2, y + 76 + i * 29), fill=P, k='semi')
    for a, b in ((16, 16), (w - 16, 16), (16, h - 16), (w - 16, h - 16)):
        d.ellipse([(x + a - 4) * SS, (y + b - 4) * SS, (x + a + 4) * SS, (y + b + 4) * SS], (112, 106, 86, 255))
    return im.resize((W, H), Image.LANCZOS)


def quad(P, name, flip=False):
    """네 점(왼쪽 위, 오른쪽 위, 오른쪽 아래, 왼쪽 아래; 보는 사람에게)과 그림 자리 -> (조각, 점마다의 uv)."""
    from kit import Piece
    a, b, c, d = uv(name)
    return Piece(np.array(P, float), [(3, 2, 1, 0)], 0), np.array([(a, b), (c, b), (c, d), (a, d)])


def build(b):
    """글씨 조각들. 재질: letters(칠한 글씨, 비치는 곳은 밑의 무늬), number(차마다 다른 번호), label(통째로 붙인 표지)."""
    import radar
    import turret
    from hold import Face
    from kit import Piece
    # 앞 흙받이(hull.py의 것과 같은 판): 차의 왼쪽에 부대, 오른쪽에 번호. 그림처럼 판의 아래쪽(위쪽에는 모래색 얼룩이 있어 흰 글씨가 묻힘)
    A, B_ = np.array([1.245, 3.318]), np.array([1.015, 3.110])
    L_ = np.linalg.norm(B_ - A)
    d = (B_ - A) / L_
    for name, s, w in (('unit', 1, 0.430), ('number', -1, 0.430)):
        F = Face((s * (0.985 + 1.630) / 2, *A), (1, 0, 0), (0, *(-d)))
        h = w * 116 / 488
        q = [F.pt(u * w / 2, -L_ * 0.66 + v * h / 2, 0.0148) for u, v in ((-1, 1), (1, 1), (1, -1), (-1, -1))]
        p, t = quad(q, 'num' if name == 'number' else name)
        b.add(p, 'number' if name == 'number' else 'letters', 'hull', uv=t, tag='flat')
    # 기둥의 노란 표지(뒤에서 봄)
    a, e, c, g = uv('care')
    n = 13
    an = np.linspace(0.45, -0.45, n)                                  # (뒤에서 보면 +x가 왼쪽)
    co = [((radar.cup(3.206 + k) + 0.0014) * math.sin(t), 3.206 + k, RADAR - (radar.cup(3.206 + k) + 0.0014) * math.cos(t)) for k in (0.038, -0.038) for t in an]
    t = [(a + (c - a) * i / (n - 1), v) for v in (e, g) for i in range(n)]
    p = Piece(np.array(co), [(i, n + i, n + i + 1, i + 1) for i in range(n - 1)], 60)
    b.add(p, 'label', 'tur', uv=np.array(t), tag='flat')
    # 포탑 뒷면의 이름판
    F = turret.BACK
    q = [F.pt(u * 0.086, 2.176 + v * 0.0575, 0.0042) for u, v in ((-1, 1), (1, 1), (1, -1), (-1, -1))]
    p, t = quad(q, 'plate')
    b.add(p, 'label', 'tur', uv=t, tag='flat')


if __name__ == '__main__':
    draw().save(sys.argv[1])
