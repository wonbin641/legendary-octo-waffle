#!/usr/bin/env python3
# 설치 파일로 하는 게임을 켜면 맨 처음 보이는 그림(godot/boot.png)을 만듭니다 (1.106.0).
# 엔진은 창을 띄우고 첫 화면을 그릴 때까지 이 그림을 보여 줍니다(project.godot의 boot_splash). 그 전에는 빈 남색 창이었고,
# 설치하고 처음 켤 때는 셰이더를 만드느라 몇 초 걸려서 멈춘 것처럼 보였습니다. 글꼴은 게임의 것, 색은 ui.gd의 것입니다.
#   python3 tools/make_boot.py        (Pillow가 있어야 함)
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'godot')
TITLE = os.path.join(ROOT, 'fonts', 'blackhansans_BlackHanSans-Regular.ttf')
BODY = os.path.join(ROOT, 'fonts', 'ibmplexsanskr_IBMPlexSansKR-Regular.ttf')
INK, STEEL, SODIUM = (236, 230, 216), (143, 155, 176), (242, 163, 58)
W, H = 1920, 1080

im = Image.new('RGBA', (W, H), (13, 18, 32, 0))   # (비치는 곳은 boot_splash/bg_color)
d = ImageDraw.Draw(im)
# 두 줄의 표(메인메뉴의 것과 같음, ui.gd의 _draw_mark): "국방온라인" 아래에 "야르07", 두 줄의 폭이 같게 (1.108.0, 이 판의 주인이 정한 제목)
f1, f2 = ImageFont.truetype(TITLE, 140), ImageFont.truetype(TITLE, 203)
w = d.textlength('국방온라인', f1); x = (W - w) / 2; y = 582
d.text((x, y - 192), '국방온라인', INK + (255,), f1, anchor='ls')
d.text((x, y), '야르', INK + (255,), f2, anchor='ls')
d.text((x + d.textlength('야르', f2), y), '07', SODIUM + (255,), f2, anchor='ls')
d.rectangle((x + 8, y + 44, x + w - 8, y + 48), fill=SODIUM + (150,))
d.text((W / 2, y + 112), '불러오는 중', STEEL + (255,), ImageFont.truetype(BODY, 34), anchor='ms')
out = os.path.normpath(os.path.join(ROOT, 'boot.png'))
im.save(out, optimize=True)
print(out, os.path.getsize(out), 'bytes')
