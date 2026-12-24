"""샛별-4의 이음매와 리벳, 표식의 자리. 주인의 옆, 위, 아래 그림에서 가는 줄을 도드라지게 해 잰 것입니다(줄의 종류는 skin.py)."""
import numpy as np
import form
import s4_form as F
from s4_form import NOSE, CUT, RIM
from skin import SEAM, RIVET, FINE, GAP, SCREW, side

H, W = form.HULLS, form.WINGS
Z = lambda d: NOSE - d
D = lambda px: (px - 88) / 134.6                                 # 옆 그림의 px를 기수 끝에서의 거리로
Y = lambda py: (690 - py) / 134.6
X = lambda x: float(F.far((x - 0.70) / 0.99951))                 # 그림에서 잰 가운데에서의 거리를 넓힌 날개를 따라 간 길이로
ROOT = 2.175                                                     # 날개 뿌리의 코드


def _front(s):
    h = H['front']
    v = lambda px, py: float(side(h, Z(D(px)), Y(py)))
    # 기수: 허리의 가로 줄과 그 아래의 덮개
    s.on(-0.020, SEAM, Z(D(454)), Z(0.34))
    s.up(Z(D(217)), FINE, v(217, 687), 9)
    s.up(Z(D(325)), FINE, v(325, 680), 9)
    s.up(Z(D(454)), SEAM, -0.02, 9)
    s.up(Z(D(510)), FINE, 0.622, 9)
    # 온 둘레의 이음 둘(머리의 뒤, 날개 앞)
    s.up(Z(D(758)), SEAM)
    s.up(Z(1.62), RIVET, -9, -0.02)
    # 옆구리의 가로 이음과 그 위의 판 셋
    s.on(0.622, SEAM, Z(6.10), Z(D(454)))
    s.up([Z(D(687)), Z(D(860)), Z(D(912))], SCREW, 0.115, 0.622)
    s.on(0.115, SCREW, Z(D(912)), Z(D(687)))
    for px, py in ((531, 611), (609, 599.5)):
        s.up(Z(D(px)), SCREW, v(px, py) + 0.010, 0.622)
    # 날개 뒤에서 이음매까지
    s.up(Z(7.62), FINE, 0.45, 9)
    s.up(Z(CUT) + 0.020, RIVET, 0.02, 9)


def _rear(s):
    h = H['rear']
    v = lambda px, py: float(side(h, Z(D(px)), Y(py)))
    s.up(Z(CUT) - 0.006, FINE)
    s.up(Z(CUT) - 0.020, RIVET)
    a, b = Z(D(1547)), Z(CUT)
    s.up(a, SEAM)
    s.on(v(1400, 511), FINE, a, b)
    s.on(v(1400, 600), SEAM, a, b)
    s.on(v(1400, 694), FINE, Z(D(1478)), Z(D(1311)))
    s.up(Z(D(1311)), FINE, v(1311, 600), v(1311, 694))
    s.up(Z(D(1478)), FINE, v(1478, 694), v(1478, 730))
    s.up(Z(9.23), SEAM, v(1311, 694), 9)
    s.up(Z(11.80), SEAM, 0.10, 9)
    s.up([Z(9.75), Z(10.30)], RIVET, -9, v(1400, 511))
    s.on(0.95, RIVET, Z(RIM), a)


def _cowl(s):
    s.up(Z(CUT) + 0.012, RIVET)
    s.up(Z(7.72), RIVET)
    s.on(0.30, FINE, Z(CUT), Z(F.LIP + 0.5))


def _tail(s):
    s.up(Z(12.62), RIVET, 0.25, 9)
    s.on(0.45, FINE, Z(13.40), Z(RIM))


def _wing(s, top):
    f, r, h = 0.165 * ROOT, 0.600 * ROOT, 0.738 * ROOT
    tip = X(13.98)
    s.up(tip, SEAM, 0.0, ROOT)
    s.on(f, SEAM, 0.0, tip)
    if top:
        s.up([X(v) for v in (2.87, 4.42, 6.10, 7.68, 9.40, 11.29)], FINE, 0.0, f)
        s.on(r, SEAM, 0.0, tip)
        s.up([X(5.84), X(6.375)], SEAM, f, r)
        s.up(X(11.88), SEAM, f, r)
        s.up([X(2.52), X(7.54), X(11.60)], RIVET, r, h)
        # 뿌리 쪽의 큰 판: 넓은 틈으로 둘러싸이고 뒤 귀퉁이가 한 단 들어감
        a, b, n = X(0.955), X(2.60), X(2.30)
        s.clear(a - 0.05, b, f + 0.02, r - 0.02)
        s.on(f + 0.022, GAP, a, b, panel=False)
        s.up(b, GAP, f + 0.022, 0.555 * ROOT)
        s.on(0.555 * ROOT, GAP, n, b, panel=False)
        s.up(n, GAP, 0.555 * ROOT, 0.578 * ROOT, panel=False)
        s.on(0.578 * ROOT, GAP, a, n, panel=False)
        s.up(X(3.40), RIVET, f, r)
        s.up([X(v) for v in (4.62, 8.60, 12.95)], RIVET, f, r)
    else:
        s.up([X(v) for v in (2.43, 4.60, 7.19, 8.90, 12.44)], FINE, 0.0, f)
        s.on(r, SEAM, X(6.30), tip)
        s.up([X(6.55), X(11.55)], SEAM, r, h)
        s.up([X(v) for v in (3.90, 5.25, 7.90, 9.10, 12.05)], RIVET, f, r)
        s.up(X(4.60), SEAM, f, h)


def _vee(s, top):
    R = 1.47
    f, h = 0.17 * R, 0.735 * R
    s.on(f, SEAM, 0.12, 3.80)
    s.on(0.60 * R, RIVET, 0.12, 3.70)
    s.up([1.02, 2.34], SEAM, f, h)
    s.up([0.42, 1.68, 3.02], RIVET, f, h)
    s.up(3.78, SEAM, 0.0, R)
    s.up([1.35, 2.70], FINE, 0.0, f)


def lines(area, s):
    n, e = area.rsplit('_', 1)
    if n == 'wing':
        _wing(s, e[0] == 't')
    elif n == 'tailw':
        _vee(s, e[0] == 't')
    else:
        dict(front=_front, rear=_rear, cowl=_cowl, tail=_tail)[n](s)


def places():
    import marks
    p = marks.Put()
    S = lambda px, py: (Z(D(px)), Y(py))
    k = 134.6
    # 옆구리(주인의 옆 그림의 px): 번호, 휘장, 글씨, 기
    p.side('n4', 'front', *S(549.5, 652), (149 / k, 29 / k))
    p.side('swirl', 'front', *S(754, 619.5), (98 / k, 98 / k))
    p.side('air', 'front', *S(1023, 627.5), (228 / k, 34 / k))
    p.side('flag', 'rear', *S(1374.5, 553), (114 / k, 57 / k), flip=True)
    for q, h in (((412, 640), 'front'), ((778, 729), 'front'), ((1559, 694), 'rear')):
        p.side('tri', h, *S(*q), (0.105, 0.105))
    p.side('hot', 'rear', *S(1646, 668), (0.30, 0.046))
    # 날개: 위에는 둥근 별, 아래에는 날개 달린 별
    p.wing('round', 'wing', X(10.00), 0.385, (0.60, 0.60), 't')
    p.wing('wings', 'wing', X(10.40), 0.375, (1.32, 0.43), 'b')
    p.wing('nostep', 'wing', X(6.11), 0.40, (0.40, 0.061), 't')
    p.wing('nostep', 'wing', X(2.02), 0.880, (0.36, 0.055), 't')
    p.wing('danger', 'wing', X(1.38), 0.880, (0.42, 0.064), 't')
    p.wing('fuel', 'wing', X(3.02), 0.47, (0.20, 0.053), 't')
    return p.P
