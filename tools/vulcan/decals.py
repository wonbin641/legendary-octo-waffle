"""글씨 그림(경고문, 이름표, 조종판, 눈금판)을 한 장에 그립니다. 글은 게임 소품으로 새로 지은 것입니다.

python decals.py 나올곳.png  -> RGBA 한 장. LAYOUT(이름 -> 픽셀 자리)은 labels.py가 함께 씁니다.
"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = os.path.join(HERE, '..', '..', 'godot', 'fonts')
W, H, PAD = 2048, 1024, 8
SS = 2                             # 두 배로 그려 줄임
# 이름: (가로 m, 세로 m, mm마다 픽셀)
SIZE = {
    'panel': (0.470, 0.215, 2.2), 'diagram': (0.125, 0.360, 1.9), 'paper1': (0.118, 0.300, 1.85), 'paper2': (0.118, 0.300, 1.85), 'dial': (0.175, 0.175, 2.2),
    'beam_red': (0.105, 0.155, 2.0), 'warn': (0.110, 0.150, 2.0), 'beam_plate': (0.090, 0.110, 2.4), 'num': (0.130, 0.170, 1.5), 'balance': (0.060, 0.080, 2.4), 'drum': (0.135, 0.080, 2.0),
    'maker': (0.080, 0.050, 3.0), 'dish': (0.150, 0.060, 2.0), 'tx_plate': (0.075, 0.040, 3.0), 'door': (0.080, 0.048, 2.4), 'sight_plate': (0.045, 0.022, 4.4), 'comp_strip': (0.050, 0.026, 3.5), 'oil': (0.055, 0.030, 3.0),
    'arm': (0.120, 0.034, 2.4), 'lift': (0.090, 0.030, 2.4), 'scope': (0.036, 0.014, 5.0), 'comp_name': (0.150, 0.022, 3.0), 'tx_name': (0.105, 0.022, 3.0), 'plug1': (0.060, 0.013, 4.0), 'plug2': (0.060, 0.013, 4.0), 'plug3': (0.060, 0.013, 4.0), 'tyre': (0.300, 0.030, 1.6),
}


def layout():
    """높은 것부터, 놓을 수 있는 가장 위 자리에(지금까지 쌓인 윤곽을 따라)."""
    out = {}
    sky = np.full(W, PAD)
    for n in sorted(SIZE, key=lambda n: -SIZE[n][1] * SIZE[n][2]):
        w, h = int(round(SIZE[n][0] * SIZE[n][2] * 1000)), int(round(SIZE[n][1] * SIZE[n][2] * 1000))
        best = min(((int(sky[x:x + w + PAD].max()), x) for x in range(PAD, W - w - PAD, 4)))
        y, x = best
        out[n] = (x, y, w, h)
        sky[x - PAD // 2:x + w + PAD] = y + h + PAD
    top = max(y + h for x, y, w, h in out.values()) + PAD
    assert top <= H, '그림이 모자람 %d' % top
    return out


LAYOUT = layout()


def uv(name):
    """왼쪽 위와 오른쪽 아래의 그림 자리."""
    x, y, w, h = LAYOUT[name]
    return (x + 0.5) / W, (y + 0.5) / H, (x + w - 0.5) / W, (y + h - 0.5) / H


_fonts = {}


def font(px, kind='bold'):
    f = {'bold': 'ibmplexsanskr_IBMPlexSansKR-Bold.ttf', 'reg': 'ibmplexsanskr_IBMPlexSansKR-Regular.ttf', 'semi': 'ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf', 'black': 'blackhansans_BlackHanSans-Regular.ttf'}[kind]
    k = (f, int(px))
    if k not in _fonts:
        _fonts[k] = ImageFont.truetype(os.path.join(FONTS, f), int(px))
    return _fonts[k]


class Pen:
    """한 그림 안에서 m 단위로 그림(왼쪽 위가 0, 0)."""
    def __init__(self, name, bg=(0, 0, 0, 0)):
        self.w, self.h, k = SIZE[name]
        x, y, pw, ph = LAYOUT[name]
        self.k = pw * SS / self.w
        self.im = Image.new('RGBA', (pw * SS, ph * SS), bg)
        self.d = ImageDraw.Draw(self.im)

    def text(self, x, y, s, size, fill=(235, 235, 228, 255), kind='bold', anchor='mm', rot=0):
        k = self.k
        if rot:
            f = font(size * k, kind)
            b = f.getbbox(s)
            t = Image.new('RGBA', (b[2] + 8, b[3] + 8), (0, 0, 0, 0))
            ImageDraw.Draw(t).text((4, 4), s, font=f, fill=fill)
            t = t.rotate(rot, expand=True, resample=Image.BICUBIC)
            self.im.alpha_composite(t, (max(0, int(x * k - t.width / 2)), max(0, int(y * k - t.height / 2))))
        else:
            self.d.text((x * k, y * k), s, font=font(size * k, kind), fill=fill, anchor=anchor)

    def line(self, pts, w=0.0006, fill=(235, 235, 228, 255)):
        self.d.line([(x * self.k, y * self.k) for x, y in pts], fill=fill, width=max(1, int(round(w * self.k))), joint='curve')

    def rect(self, x0, y0, x1, y1, fill=None, outline=None, w=0.0006, r=0.0):
        self.d.rounded_rectangle([x0 * self.k, y0 * self.k, x1 * self.k, y1 * self.k], r * self.k, fill=fill, outline=outline, width=max(1, int(round(w * self.k))))

    def arc(self, cx, cy, r, a0, a1, w=0.0006, fill=(235, 235, 228, 255)):
        self.d.arc([(cx - r) * self.k, (cy - r) * self.k, (cx + r) * self.k, (cy + r) * self.k], a0, a1, fill=fill, width=max(1, int(round(w * self.k))))

    def poly(self, pts, fill):
        self.d.polygon([(x * self.k, y * self.k) for x, y in pts], fill=fill)

    def lines(self, x0, y0, x1, n, dy, h, fill, rng, last=0.6):
        """읽히지 않는 작은 글줄."""
        for i in range(n):
            x, e = x0, x1 if i < n - 1 else x0 + (x1 - x0) * last
            while x < e:
                w = rng.uniform(0.0025, 0.0085)
                self.rect(x, y0 + i * dy, min(x + w, e), y0 + i * dy + h, fill=fill)
                x += w + 0.0014


INK = (232, 232, 224, 255)
DARK = (24, 24, 22, 255)


def draw():
    A = {}
    rng = np.random.default_rng(11)

    p = A['panel'] = Pen('panel')
    X = lambda x: x + 0.235
    Y = lambda y: 0.1075 - y
    p.rect(0.004, 0.004, 0.466, 0.211, outline=INK, w=0.0006, r=0.004)
    for x, y, s in ((-0.192, 0.062, '계산기 준비'), (-0.192, 0.012, '레이더 추적'), (-0.122, 0.066, '사격 가능'), (-0.040, 0.062, '안전')):
        p.text(X(x), Y(y + 0.0195), s, 0.0068)
    for x, y, s in ((0.187, 0.072, '전원'), (0.216, 0.072, '고장'), (0.214, -0.024, '과열')):
        p.text(X(x), Y(y + 0.018), s, 0.0066)
    def scale(x, y, r, marks, title, a0=-140, a1=140, at=None):
        n = len(marks)
        for i, m in enumerate(marks):
            a = math.radians(a0 + (a1 - a0) * i / (n - 1))
            c, s = math.sin(a), math.cos(a)
            p.line([(X(x + c * r), Y(y + s * r)), (X(x + c * (r + 0.0035)), Y(y + s * (r + 0.0035)))], 0.0007)
            if m:
                p.text(X(x + c * (r + 0.0085)), Y(y + s * (r + 0.0080)), m, 0.0052, kind='semi')
        p.text(X(at[0] if at else x), Y(at[1] if at else y - r - 0.0105), title, 0.0066)
    scale(-0.154, 0.036, 0.0155, ('끔', '대기', '작동'), '계산기', -70, 70, (-0.112, 0.032))
    scale(-0.152, -0.016, 0.0235, ('외부', '수동', '자동', '시험'), '작동 방식', -100, 100)
    scale(0.012, 0.046, 0.0155, ('', '', '', '', '', '', ''), '조명')
    scale(0.128, 0.050, 0.0155, ('0', '', '2', '', '4', '', '6'), '표적 속도')
    scale(0.162, -0.048, 0.0155, ('10', '30', '60', '100'), '점사', -90, 90)
    p.text(X(-0.076), Y(0.079), '표적', 0.0066)
    p.text(X(0.066), Y(0.066), '등화', 0.0066)
    p.text(X(0.066), Y(0.024), '끔', 0.0055, kind='semi')
    for x, y, s in ((0.190, 0.0035, '주전원'), (0.217, 0.0035, '레이더'), (0.215, -0.0945, '무장')):
        p.text(X(x), Y(y), s, 0.0058)
    p.rect(X(-0.105), Y(-0.040), X(0.030), Y(-0.088), outline=INK, w=0.0005, r=0.002)
    p.text(X(-0.0375), Y(-0.053), '사 격 통 제 반', 0.0100)
    p.text(X(-0.0375), Y(-0.074), '사격 전 안전 핀을 확인할 것', 0.0062, kind='semi')
    p.line([(X(-0.225), Y(-0.064)), (X(-0.112), Y(-0.064))], 0.0005)
    p.rect(X(0.045), Y(-0.015), X(0.105), Y(-0.045), fill=(214, 206, 180, 255))
    p.text(X(0.075), Y(-0.0225), '경고', 0.0080, (150, 24, 16, 255))
    p.text(X(0.075), Y(-0.0345), '총구 앞을 비울 것', 0.0052, DARK)

    p = A['dial'] = Pen('dial', (30, 31, 32, 255))
    c = 0.0875
    for i in range(128):
        a = 2 * math.pi * i / 128
        r0 = 0.0715 if i % 8 == 0 else (0.0745 if i % 4 == 0 else 0.0770)
        p.line([(c + math.sin(a) * r0, c - math.cos(a) * r0), (c + math.sin(a) * 0.0835, c - math.cos(a) * 0.0835)], 0.0010 if i % 8 == 0 else 0.0006)
    for i in range(16):
        a = 2 * math.pi * i / 16
        p.text(c + math.sin(a) * 0.0625, c - math.cos(a) * 0.0625, '%d' % (i * 4), 0.0110 if i % 4 == 0 else 0.0090, rot=-math.degrees(a) if i else 0.01)
    p.arc(c, c, 0.0850, 0, 360, 0.0008)
    p.arc(c, c, 0.0480, 0, 360, 0.0007)
    p.text(c, c - 0.0415, '방위', 0.0085)

    p = A['diagram'] = Pen('diagram')
    p.text(0.0625, 0.012, '탄약 장전 요령', 0.0125)
    p.line([(0.010, 0.0215), (0.115, 0.0215)], 0.0007)
    p.poly([(0.012, 0.034), (0.026, 0.0265), (0.026, 0.0315), (0.052, 0.0315), (0.052, 0.0365), (0.026, 0.0365), (0.026, 0.0415)], INK)
    p.text(0.0855, 0.034, '송탄 방향', 0.0105)
    x0, y0, x1, y1 = 0.014, 0.052, 0.111, 0.182
    p.rect(x0, y0, x1, y1, outline=INK, w=0.0009)
    n = 7
    pit = (x1 - x0 - 0.008) / n
    pts = []
    for i in range(n):
        x = x0 + 0.004 + pit * (i + 0.5)
        top, bot = y0 + 0.012, y1 - 0.010
        pts += [(x - pit * 0.25, top if i % 2 == 0 else bot), (x - pit * 0.25, bot if i % 2 == 0 else top), (x + pit * 0.25, bot if i % 2 == 0 else top), (x + pit * 0.25, top if i % 2 == 0 else bot)]
        p.line([(x0 + 0.004 + pit * i, y0 + 0.003), (x0 + 0.004 + pit * i, y1 - 0.003)], 0.0003, (232, 232, 224, 120))
    pts = [(x0 - 0.006, y0 + 0.012)] + pts
    p.line(pts, 0.0011)
    for a, b_ in zip(pts, pts[1:]):                         # 탄 모양의 짧은 줄
        L = math.hypot(b_[0] - a[0], b_[1] - a[1])
        for k in range(1, int(L / 0.0062)):
            q = (a[0] + (b_[0] - a[0]) * k * 0.0062 / L, a[1] + (b_[1] - a[1]) * k * 0.0062 / L)
            u = ((b_[1] - a[1]) / L, -(b_[0] - a[0]) / L)
            p.line([(q[0] - u[0] * 0.0020, q[1] - u[1] * 0.0020), (q[0] + u[0] * 0.0020, q[1] + u[1] * 0.0020)], 0.0007)
    for i, s in enumerate(('뚜껑 셋을 모두 연다', '탄띠를 칸마다 접어 넣는다', '첫 탄을 급탄구에 건다', '뚜껑을 닫고 걸쇠를 잠근다', '안전을 확인하고 보고한다')):
        yy = 0.200 + i * 0.0205
        p.text(0.012, yy, '%d.' % (i + 1), 0.0078, anchor='lm')
        p.text(0.021, yy, s, 0.0078, kind='semi', anchor='lm')
        p.lines(0.021, yy + 0.0062, 0.112, 1, 0.004, 0.0016, (232, 232, 224, 170), rng, 0.9)
    p.rect(0.012, 0.309, 0.113, 0.350, outline=INK, w=0.0008)
    p.text(0.0625, 0.3205, '탄약 500발', 0.0118)
    p.text(0.0625, 0.3385, '20밀리 연결탄', 0.0088, kind='semi')

    for name, title in (('paper1', '일일 점검표'), ('paper2', '안전 수칙')):
        p = A[name] = Pen(name, (226, 224, 212, 255))
        p.text(0.059, 0.015, title, 0.0128, DARK)
        p.line([(0.008, 0.025), (0.110, 0.025)], 0.0008, DARK)
        ink = (70, 70, 68, 255)
        if name == 'paper1':
            for i in range(15):
                y = 0.034 + i * 0.0165
                p.line([(0.008, y), (0.110, y)], 0.0004, ink)
                if i < 14:
                    p.lines(0.0215, y + 0.0045, 0.078, 2, 0.0050, 0.0021, ink, rng, 0.7)
                    p.text(0.0145, y + 0.0082, str(i + 1), 0.0075, ink, 'semi')
                    p.text(0.102, y + 0.0080, '○' if rng.random() < 0.85 else '×', 0.0080, (40, 60, 120, 255))
            for x in (0.008, 0.020, 0.080, 0.094, 0.110):
                p.line([(x, 0.034), (x, 0.265)], 0.0004, ink)
            p.text(0.030, 0.281, '사수', 0.0085, DARK)
            p.text(0.074, 0.281, '반장', 0.0085, DARK)
            p.rect(0.040, 0.271, 0.060, 0.291, outline=ink, w=0.0004)
            p.rect(0.085, 0.271, 0.105, 0.291, outline=ink, w=0.0004)
            p.arc(0.050, 0.281, 0.0068, 0, 360, 0.0008, (176, 40, 34, 255))
            p.arc(0.095, 0.281, 0.0068, 0, 360, 0.0008, (176, 40, 34, 255))
        else:
            rows = ('총구 앞을 늘 비운다', '사격 명령 뒤에만 쏜다', '도는 부위에 손을 대지 않는다', '귀마개를 꼭 낀다', '불발탄은 반장에게 알린다', '사격이 끝나면 안전으로', '포신이 식을 때까지 기다린다', '이동 전에 고정쇠를 잠근다')
            for i, s in enumerate(rows):
                y = 0.040 + i * 0.0315
                p.text(0.0135, y, str(i + 1), 0.0090, (160, 30, 24, 255))
                p.text(0.0205, y, s, 0.0072, DARK, 'semi', 'lm')
                p.lines(0.0205, y + 0.0070, 0.108, 3, 0.0052, 0.0021, ink, rng, rng.uniform(0.35, 0.9))

    p = A['warn'] = Pen('warn', (222, 92, 28, 255))
    p.rect(0.004, 0.004, 0.106, 0.146, outline=(150, 18, 12, 255), w=0.0016)
    p.text(0.055, 0.030, '경고', 0.034, (150, 14, 10, 255), 'black')
    for i, s in enumerate(('모의탄을', '분리했는지', '확인할 것')):
        p.text(0.055, 0.068 + i * 0.0245, s, 0.0190, (138, 14, 10, 255))

    p = A['drum'] = Pen('drum', (226, 158, 24, 255))
    p.rect(0.003, 0.003, 0.132, 0.077, outline=DARK, w=0.0014)
    p.poly([(0.026, 0.014), (0.045, 0.048), (0.007, 0.048)], DARK)
    p.poly([(0.026, 0.0195), (0.0405, 0.0452), (0.0115, 0.0452)], (226, 158, 24, 255))
    p.text(0.026, 0.0365, '!', 0.0190, DARK, 'black')
    p.text(0.088, 0.022, '주의', 0.0250, DARK, 'black')
    p.text(0.088, 0.043, '회전부에 손을', 0.0110, DARK)
    p.text(0.0675, 0.063, '넣지 마시오 · 전원 차단 후 정비', 0.0077, DARK, 'semi')

    p = A['dish'] = Pen('dish', (228, 164, 26, 255))
    p.rect(0.002, 0.002, 0.148, 0.058, outline=DARK, w=0.0011)
    p.text(0.034, 0.030, '경고', 0.0270, DARK, 'black')
    p.text(0.102, 0.018, '전파 발사 중', 0.0130, DARK)
    p.text(0.102, 0.041, '안테나 앞 접근 금지', 0.0088, DARK)

    p = A['arm'] = Pen('arm', (228, 164, 26, 255))
    p.text(0.024, 0.017, '주의', 0.0175, DARK, 'black')
    p.text(0.076, 0.0105, '밟거나 매달리지', 0.0088, DARK)
    p.text(0.076, 0.0235, '마시오', 0.0088, DARK)

    p = A['door'] = Pen('door', (228, 226, 214, 255))
    p.text(0.040, 0.013, '탄약 공급통', 0.0112, DARK)
    p.lines(0.008, 0.024, 0.072, 3, 0.0068, 0.0028, (60, 60, 58, 255), rng)

    p = A['comp_name'] = Pen('comp_name')
    p.text(0.075, 0.011, '사격통제계산기', 0.0165)
    p = A['tx_name'] = Pen('tx_name')
    p.text(0.0525, 0.011, '송 수 신 기', 0.0165)
    for n_, s in (('plug1', '입력전원'), ('plug2', '방위각서보'), ('plug3', '고각서보')):
        p = A[n_] = Pen(n_)
        p.text(0.030, 0.0063, s, 0.0096)

    p = A['comp_strip'] = Pen('comp_strip', (228, 164, 26, 255))
    p.text(0.025, 0.008, '정전기 주의', 0.0080, DARK)
    p.lines(0.005, 0.0150, 0.045, 2, 0.0050, 0.0020, DARK, rng)

    p = A['tx_plate'] = Pen('tx_plate', (150, 150, 144, 255))
    p.rect(0.0015, 0.0015, 0.0735, 0.0385, outline=DARK, w=0.0006)
    p.text(0.0375, 0.0085, '거리 측정 레이더', 0.0074, DARK)
    p.lines(0.006, 0.0150, 0.069, 4, 0.0056, 0.0022, DARK, rng)

    p = A['maker'] = Pen('maker', (152, 152, 146, 255))
    p.rect(0.0015, 0.0015, 0.0785, 0.0485, outline=DARK, w=0.0007)
    p.text(0.040, 0.0095, '견인 발칸 KM167A3', 0.0078, DARK)
    p.line([(0.005, 0.0155), (0.075, 0.0155)], 0.0005, DARK)
    p.text(0.006, 0.0215, '구경 20밀리', 0.0058, DARK, 'semi', 'lm')
    p.text(0.043, 0.0215, '포신 6', 0.0058, DARK, 'semi', 'lm')
    p.text(0.006, 0.0300, '제조번호', 0.0058, DARK, 'semi', 'lm')
    p.text(0.030, 0.0300, '07-0004', 0.0064, DARK, 'bold', 'lm')
    p.lines(0.006, 0.0375, 0.074, 2, 0.0050, 0.0020, DARK, rng)

    p = A['beam_plate'] = Pen('beam_plate', (158, 158, 150, 255))
    p.rect(0.002, 0.002, 0.088, 0.108, outline=DARK, w=0.0009)
    p.text(0.045, 0.012, '견인 제원', 0.0105, DARK)
    p.line([(0.006, 0.0205), (0.084, 0.0205)], 0.0006, DARK)
    for i, (a, c_) in enumerate((('길이', '4.9 m'), ('너비', '2.4 m'), ('높이', '2.0 m'), ('공기압', '50 psi'), ('포장도로', '70 km/h'), ('비포장', '30 km/h'))):
        y = 0.0285 + i * 0.0130
        p.text(0.008, y, a, 0.0080, DARK, 'semi', 'lm')
        p.text(0.082, y, c_, 0.0080, DARK, 'bold', 'rm')
        p.line([(0.006, y + 0.0064), (0.084, y + 0.0064)], 0.0003, DARK)

    p = A['beam_red'] = Pen('beam_red', (146, 26, 20, 255))
    p.rect(0.003, 0.003, 0.102, 0.152, outline=INK, w=0.0010)
    p.text(0.0525, 0.018, '견인 전 확인', 0.0128, INK)
    p.line([(0.008, 0.0290), (0.097, 0.0290)], 0.0007)
    for i, s in enumerate(('받침 다리 접음', '포신 고정', '안전 사슬 걸기', '제동등 연결', '바퀴 고정쇠 풀기')):
        p.text(0.0095, 0.0410 + i * 0.0168, '□', 0.0090, INK, 'bold', 'lm')
        p.text(0.0215, 0.0410 + i * 0.0168, s, 0.0090, INK, 'semi', 'lm')
    p.lines(0.010, 0.1280, 0.095, 3, 0.0068, 0.0026, INK, rng)

    p = A['num'] = Pen('num')
    p.text(0.065, 0.085, '4', 0.185, INK, 'black')

    p = A['balance'] = Pen('balance', (18, 18, 17, 255))
    p.rect(0.002, 0.002, 0.058, 0.078, outline=INK, w=0.0009)
    p.text(0.030, 0.0165, '무게', 0.0155)
    p.text(0.030, 0.0350, '중심', 0.0155)
    p.poly([(0.030, 0.072), (0.018, 0.055), (0.026, 0.055), (0.026, 0.0475), (0.034, 0.0475), (0.034, 0.055), (0.042, 0.055)], INK)

    p = A['lift'] = Pen('lift')
    p.text(0.045, 0.015, '인양 고리', 0.0190)

    p = A['oil'] = Pen('oil', (226, 224, 212, 255))
    p.text(0.0275, 0.0095, '유압유', 0.0108, DARK)
    p.lines(0.006, 0.0185, 0.049, 2, 0.0052, 0.0020, DARK, rng)

    p = A['scope'] = Pen('scope', (224, 222, 210, 255))
    p.text(0.018, 0.0068, '망원조준기', 0.0064, DARK)

    p = A['sight_plate'] = Pen('sight_plate', (22, 22, 22, 255))
    p.rect(0.001, 0.001, 0.044, 0.021, outline=INK, w=0.0004)
    p.text(0.0225, 0.0060, '렌즈를 닦을 때', 0.0050)
    p.text(0.0225, 0.0140, '부드러운 천만 쓸 것', 0.0044, kind='semi')

    p = A['tyre'] = Pen('tyre')
    p.text(0.150, 0.0148, '7.50-16   군용   8PR', 0.0270, (92, 92, 90, 255), 'bold')

    out = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    for n, p in A.items():
        x, y, w, h = LAYOUT[n]
        out.paste(p.im.resize((w, h), Image.LANCZOS), (x, y))
    assert set(A) == set(SIZE), set(SIZE) ^ set(A)
    a = np.asarray(out).copy()
    # 비치는 자리의 색도 글씨색으로: 줄어든 그림에서 가장자리가 검게 물들지 않음
    for n in ('panel', 'diagram', 'comp_name', 'tx_name', 'plug1', 'plug2', 'plug3', 'num', 'lift'):
        x, y, w, h = LAYOUT[n]
        q = a[y - PAD // 2:y + h + PAD // 2, x - PAD // 2:x + w + PAD // 2]
        q[q[..., 3] < 8] = (INK[0], INK[1], INK[2], 0)
    x, y, w, h = LAYOUT['tyre']
    q = a[y - PAD // 2:y + h + PAD // 2, x - PAD // 2:x + w + PAD // 2]
    q[q[..., 3] < 8] = (92, 92, 90, 0)
    # 꽉 찬 이름표는 둘레를 넓혀 줄어든 그림에서 새지 않게 함
    for n in A:
        x, y, w, h = LAYOUT[n]
        if a[y + 1, x + 1, 3] == 255:
            for k in range(1, PAD // 2 + 1):
                a[y - k, x - k + 1:x + w + k - 1] = a[y, np.clip(np.arange(x - k + 1, x + w + k - 1), x, x + w - 1)]
                a[y + h - 1 + k, x - k + 1:x + w + k - 1] = a[y + h - 1, np.clip(np.arange(x - k + 1, x + w + k - 1), x, x + w - 1)]
                a[y - k + 1:y + h + k - 1, x - k] = a[np.clip(np.arange(y - k + 1, y + h + k - 1), y, y + h - 1), x]
                a[y - k + 1:y + h + k - 1, x + w - 1 + k] = a[np.clip(np.arange(y - k + 1, y + h + k - 1), y, y + h - 1), x + w - 1]
    return Image.fromarray(a, 'RGBA')


if __name__ == '__main__':
    im = draw()
    im.save(sys.argv[1])
    print(im.size, len(LAYOUT), max(v[1] + v[3] for v in LAYOUT.values()))
