"""샛별-9의 이음매와 리벳, 표식의 자리. 주인의 옆, 위, 아래 그림에서 가는 줄을 도드라지게 해 잰 것입니다(줄의 종류는 skin.py). 둥글게 휘는 줄은 s9_bits.py가 틈으로 놓습니다."""
import numpy as np
import form
import s9_form as F
from s9_form import NOSE, CUT, END, SPAR, AIL
from skin import SEAM, RIVET, FINE, GAP, SCREW, side

H, W = form.HULLS, form.WINGS
Z = lambda d: NOSE - d
D = lambda px: (1925 - px) / 171.9                               # 옆 그림의 px를 기수 끝에서의 거리로
Y = lambda py: (604.5 - py) / 171.9
X = lambda x: x - 0.55
ROOT, TAIL, FIN = 1.745, 1.30, 1.205


def _front(s):
    # 등 덮개(옆에서 보면 높이 .381에서 시작함)
    s.on(-0.433, SCREW, Z(7.47), Z(3.02))
    s.up([Z(3.02), Z(4.14), Z(5.92), Z(7.47)], SCREW, -9, -0.433)
    s.up(Z(4.94), FINE, -0.60, -0.10)
    s.up(Z(2.92), RIVET, 0.12, 9)
    s.up(Z(5.26), FINE, 0.10, 9)
    s.up(Z(5.66), FINE, 0.05, 9)
    s.up(Z(6.06), FINE, 0.45, 9)
    s.on(0.530, RIVET, Z(7.55), Z(6.10))
    s.up(Z(CUT) + 0.016, RIVET, -0.10, 0.62)


def _rear(s):
    s.up(Z(CUT) - 0.004, FINE, -0.62, 0.62)
    s.up(Z(8.36), SEAM, -9, 9)
    s.up(Z(9.22), SEAM, 0.02, 9)
    s.up(Z(9.62), RIVET, -9, 0.02)
    s.on(0.02, FINE, Z(END), Z(8.36))
    s.up(Z(END) + 0.030, SCREW)


def _cowl(s):
    s.up(Z(7.74), RIVET)
    s.up(Z(CUT) + 0.010, RIVET)


def _wing(s, top):
    f, r, h = SPAR[0] * ROOT, SPAR[1] * ROOT, 0.80 * ROOT
    tip = X(10.10)
    s.up(tip, SEAM, 0.0, ROOT)
    s.on(f, SEAM, 0.0, tip)
    s.on(r, SEAM, 0.0, tip)
    if top:
        s.up(X(5.70), FINE, 0.0, f)
        s.up([X(9.29), X(3.78)], SEAM, f, r)
        s.up([X(v) for v in (2.35, 5.05, 6.02, 7.60, 8.45)], RIVET, f, r)
        s.up([X(v) for v in (1.95, 4.40, 6.03, 8.05)], RIVET, r, h)
    else:
        s.up([X(3.55), X(7.10)], FINE, 0.0, f)
        s.up([X(7.20), X(3.55)], SEAM, f, r)
        s.up([X(v) for v in (0.95, 2.12, 4.55, 5.60, 8.30, 9.30)], RIVET, f, r)
        s.up([X(3.16), X(6.03), X(4.60), X(5.70)], FINE, r, h)
    s.on(ROOT * 0.965, RIVET, 0.20, AIL[1])
    s.up(AIL[0] - 0.012, FINE, r, h)


def _vee(s, top):
    f, h = 0.16 * TAIL, 0.69 * TAIL
    s.on(f, SEAM, 0.10, 3.28)
    s.on(0.58 * TAIL, RIVET, 0.10, 3.20)
    s.up([1.22, 2.30], SEAM, f, h)
    s.up([0.62, 1.76, 2.80], RIVET, f, h)
    s.up(3.27, SEAM, 0.0, TAIL)


def _fin(s, top):
    f, h = 0.17 * FIN, 0.675 * FIN
    s.on(f, SEAM, 0.06, 0.90)
    s.up(0.44, RIVET, f, h)
    s.up(0.06, SCREW, 0.0, FIN)
    s.up(0.80, FINE, 0.0, FIN)


def lines(area, s):
    if area == 'ms':
        return
    n, e = area.rsplit('_', 1)
    if n == 'wing':
        _wing(s, e[0] == 't')
    elif n == 'tailw':
        _vee(s, e[0] == 't')
    elif n == 'fin':
        _fin(s, e[0] == 't')
    else:
        dict(front=_front, rear=_rear, cowl=_cowl)[n](s)


def places():
    import marks
    p = marks.Put()
    S = lambda px, py: (Z(D(px)), Y(py))
    k = 171.9
    # 옆구리(주인의 옆 그림의 px)
    p.side('air', 'front', *S(1266.5, 574.5), (175 / k, 26 / k))
    p.side('swirl4', 'front', *S(1441, 569.5), (74 / k, 74 / k))
    p.side('n9', 'front', *S(1630.5, 585.5), (114 / k, 24 / k))
    p.side('tri', 'front', *S(1849, 630), (0.115, 0.115))
    p.side('flag', 'front', *S(604.5, 574.5), (76 / k, 38 / k), flip=True)
    p.side('n33', 'rear', *S(240, 579), (52 / k, 13.5 / k))
    p.side('hot', 'rear', *S(330, 520), (0.30, 0.046))
    p.side('earth', 'front', *S(700, 592), (0.13, 0.034))
    # 왼쪽 날개 위: 붉은 별이 든 휘장 하나만
    p.wing('swirl2', 'wing', X(6.55), 0.36, (0.76, 0.76), 't', (1,))
    p.wing('nostep', 'wing', X(1.62), 0.70, (0.32, 0.049), 't')
    # V자 꼬리의 바깥(아래) 면: 끝의 옅은 줄 둘, 작은 휘장, 띠와 번호. 옆에서 보면 날개 끝이 위
    # (그림의 위 = 날개 끝 쪽. 왼쪽 것을 왼쪽에서 보면 기수가 왼쪽이라 그림의 오른쪽 = 뒤)
    for sd, a in ((1, 1.0), (-1, -1.0)):
        q = dict(sides=(sd,), right=(0.0, a), down=(-1.0, 0.0), area='tailw')
        p.wing('stripe', 'tail', 3.10, 0.50, (0.70, 0.070), 'b', **q)
        p.wing('swirl4', 'tail', 2.28, 0.33, (0.30, 0.30), 'b', **q)
        p.wing('n9', 'tail', 1.02, 0.35, (0.60, 0.132), 'b', **q)
    # 배 밑 지느러미의 두 면: 2103무인과 끝의 바둑판 무늬. 날개 끝이 아래
    for face, a in (('t', 1.0), ('b', -1.0)):
        J = lambda cell, x, c, size: _fin_mark(p, cell, face, x, c, a, size)
        J('n03', 0.325, 0.36, (0.50, 0.117))
        J('check', 0.845, 0.50, (0.74, 0.085))
    # 미사일의 번호(여덟 발이 같은 자리를 나눠 씀): 옆에서 보면 코가 앞
    p.at('msl', 'ms', 0.870, 0.0, (1.0, 0.0), (0.0, 1.0), (0.44, 0.066))
    return p.P


def _fin_mark(p, cell, face, x, c, a, size):
    """지느러미: 왼쪽 면(t)을 왼쪽에서 보면 기수가 왼쪽이라 그림의 오른쪽 = 뒤, 오른쪽 면(b)은 반대. 아래 = 끝 쪽."""
    w = form.WINGS['fin']
    k, R = float(w.c(x)), max(float(w.c(0)), float(w.c(w.L)))
    dc = (w.chord[1] - w.chord[0]) / w.L
    J = np.array([[1.0, 0.0], [-(w.sweep + c * dc) * R / k, R / k]])
    p._add('%s fin %s' % (cell, face), cell, 'fin_' + face + 'l', x, c * R, J, (0.0, a), (1.0, 0.0), size)
