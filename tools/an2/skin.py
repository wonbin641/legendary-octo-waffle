"""판의 이음매, 리벳, 천의 갈비뼈 띠, 골이 진 판의 지도: python skin.py <나올 폴더>

겉면 지도(form.AREA)의 한 칸(15 mm)마다, 가장 가까운 세로 줄과 가로 줄까지의 거리와 그 줄의 종류를 적습니다. 줄은 모두 지도의 축과 나란하고
0.5 mm 눈금에 놓여 있어서, 칸마다 적힌 거리를 이으면 셰이더가 아무리 가까이서도 또렷한 줄을 그립니다(그림이 아니라 자리만 있으므로 작음).
  R, G  칸 가운데에서 세로 줄(u가 같은 줄), 가로 줄까지의 거리: (값 - 128) * 0.5 mm. 0이면 가까이에 줄이 없음
  B     줄의 종류: 아래 네 비트 세로 줄, 위 네 비트 가로 줄
  A     맨 위 비트 천인지, 다음 세 비트 판마다의 작은 차이, 아래 네 비트 골의 세기(끝에서 사라짐)
"""
import math
import os
import sys
import numpy as np
import form

SEAM, RIVET, TAPE, BEAD, LAP, GAP, SCREW, FINE = range(1, 9)    # 맞댄 이음(양쪽에 리벳), 리벳 한 줄, 천 띠, 굵은 골, 겹친 이음, 넓은 틈, 나사 줄, 가는 골
PITCH, OFF = 0.034, 0.014                                       # 리벳 사이, 이음에서 리벳까지
UNIT = 0.0005
REACH = 0.045                                                   # 이보다 먼 줄은 적지 않음


class Sheet:
    """지도의 한 구역에 줄을 긋는 종이."""

    def __init__(s, area):
        (x, y), w, h, u0, v0 = form.AREA[area]
        C = form.CELL
        s.nx, s.ny = int(round(w / C)), int(round(h / C))
        s.org = (int(round(x / C)), int(round(y / C)))
        s.u, s.v = np.meshgrid(u0 + (np.arange(s.nx) + 0.5) * C, v0 + (np.arange(s.ny) + 0.5) * C)
        s.x0, s.y0 = u0 - x, v0 - y                               # (지도 자리 = u - x0)
        s.d = np.full((2, s.ny, s.nx), 9.0)
        s.t = np.zeros((2, s.ny, s.nx), np.uint8)
        s.k = np.ones((2, s.ny, s.nx), np.float32)
        s.fab = np.zeros((s.ny, s.nx), bool)
        s.cut = ([], [])

    def _line(s, ax, at, kind, lo, hi, taper, panel):
        o = s.x0 if ax == 0 else s.y0
        at = round((at - o) / UNIT) * UNIT + o                    # 0.5 mm 눈금으로
        p, q = (s.u, s.v) if ax == 0 else (s.v, s.u)
        d = at - p
        m = (np.abs(d) < REACH) & (np.abs(d) < np.abs(s.d[ax]) - 1e-9) & (q > lo - 0.0075) & (q < hi + 0.0075)
        s.d[ax][m], s.t[ax][m] = d[m], kind
        s.k[ax][m] = np.clip((np.minimum(q - lo, hi - q)[m] + 0.004) / taper, 0, 1) if taper else 1.0
        if panel:
            s.cut[ax].append(at)

    def up(s, at, kind, lo=-99.0, hi=99.0, taper=0.0, panel=None):
        """u가 같은 줄들."""
        for a in np.atleast_1d(at):
            s._line(0, float(a), kind, lo, hi, taper, kind in (SEAM, LAP, GAP) if panel is None else panel)

    def on(s, at, kind, lo=-99.0, hi=99.0, taper=0.0, panel=None):
        """v가 같은 줄들."""
        for a in np.atleast_1d(at):
            s._line(1, float(a), kind, lo, hi, taper, kind in (SEAM, LAP, GAP) if panel is None else panel)

    def wide(s, at, kind, lo=-99.0, hi=99.0, taper=0.0, panel=None):
        """좌우 모두에 u가 같은 줄."""
        for a in np.atleast_1d(at):
            s.up(a, kind, lo, hi, taper, panel)
            s.up(-a, kind, lo, hi, taper, panel)

    def span(s, at, kind, lo, hi, taper=0.0, panel=None):
        """좌우 모두에 v가 같은 줄(|u|가 lo와 hi 사이)."""
        for a in np.atleast_1d(at):
            s.on(a, kind, lo, hi, taper, panel)
            s.on(a, kind, -hi, -lo, taper, panel)

    def cloth(s, m):
        s.fab |= m

    def rgba(s, seed):
        out = np.zeros((s.ny, s.nx, 4), np.uint8)
        for a in (0, 1):
            m = s.t[a] > 0
            out[..., a][m] = np.clip(np.round(s.d[a][m] / UNIT) + 128, 1, 255).astype(np.uint8)
        out[..., 2] = s.t[0] | s.t[1] << 4
        i = np.searchsorted(np.sort(np.unique(s.cut[0])), s.u) if s.cut[0] else np.zeros_like(s.u, int)
        j = np.searchsorted(np.sort(np.unique(s.cut[1])), s.v) if s.cut[1] else np.zeros_like(s.v, int)
        r = np.random.default_rng(seed).integers(0, 8, (i.max() + 1, j.max() + 1))[i, j]
        k = np.where(s.t[0] > 0, s.k[0], 1) * np.where(s.t[1] > 0, s.k[1], 1)
        out[..., 3] = s.fab.astype(np.uint8) << 7 | r.astype(np.uint8) << 4 | np.round(k * 15).astype(np.uint8)
        return out


def _wing(s, w, top):
    W = form.WINGS[w]
    rib, hin, spar = form.RIB[w], form.HINGE[w], form.SPAR[w]
    x0, xs, x1 = form.FLAP[w]
    au = np.abs(s.u)
    X = np.arange(x0, x1 - 0.05, rib)
    if w == 'UP':
        tip, rear = 8.60, 1.862
    elif w == 'LO':
        tip, rear = 6.62, 1.520
    else:
        tip, rear = 3.36, 0.962
    s.cloth((s.v > spar) & (au > x0) & (au < tip))
    # 앞전의 쇠판
    s.span(spar, LAP, x0 if w != 'TP' else 0.0, tip)
    s.wide(X[1:], RIVET, 0.0 if not (w == 'UP' and top) else 0.30, spar)
    s.span(spar - 0.075, RIVET, x0, tip)
    # 천: 갈비뼈마다 띠, 뒷 날개보 위에도
    s.wide(X[1:], TAPE, spar + 0.02, hin - 0.01)
    s.span(rear, TAPE, x0, tip)
    # 조종면: 갈비뼈가 도드라지고, 뒷전을 따라 띠
    b0, b1 = hin + 0.085, W.chord - 0.10
    s.wide(X[1:], BEAD, b0, b1, 0.12)
    s.span(W.chord - 0.045, TAPE, x0, x1)
    s.wide(tip, SEAM, 0.0, hin if w != 'TP' else W.chord)
    s.wide(x0, SEAM, 0.0, hin)
    if w == 'UP':
        s.on([0.45, 0.90, 1.35, 1.80], RIVET, -x0, x0)
        s.up([-0.62, 0.0, 0.62], RIVET)
        # 슬랫의 가는 골(앞전을 돌아 아랫입술까지)
        s.wide(np.arange(1.215 + 0.0415, 8.48, 0.083), FINE, *((-0.06, 0.268, 0.035) if top else (-0.02, 0.054, 0.010)))
        # 연료통 뚜껑: 나사로 둘러 박은 쇠판 넷, 골이 진 것
        a, c = 0.425, 1.325
        s.fab &= ~((au > 1.40) & (au < 4.52) & (s.v > a) & (s.v < c))
        m = (au > 1.42) & (au < 4.50) & (s.v > a + 0.02) & (s.v < c - 0.02)
        s.t[0][m], s.d[0][m] = 0, 9.0                               # (천의 띠는 지움)
        P = [1.40, 2.18, 2.96, 3.74, 4.52]
        s.wide(P, SCREW, a, c, panel=True)
        s.span([a, c], SCREW, 1.40, 4.52, panel=True)
        for p, q in zip(P[:-1], P[1:]):
            n = np.linspace(p, q, 6)[1:-1]
            s.wide(n, BEAD, a + 0.085, c - 0.085, 0.10)
    elif w == 'LO':
        s.on([0.42, 0.84, 1.26], RIVET, -x0, x0)
        s.wide([0.80, 1.00], RIVET, 0.0, hin)
        s.wide(x0 - 0.02, LAP, 0.0, W.chord)
        if top:                                                     # 밟고 오르는 뿌리 쪽은 쇠판
            s.fab &= ~(au < 1.50)
            s.wide(1.50, LAP, spar, hin)


def _body(s):
    G = form.GIRTH
    Z = [2.30, 1.18, 0.515, -1.365, -1.70, -3.25, -4.10, -5.45, -6.80, -7.70]
    s.up(Z, SEAM)
    s.up([1.93, 1.56, 0.80, 0.045, -0.425, -0.895, -3.66, -4.55, -5.00, -5.90, -6.35, -7.25], RIVET)
    for z in (-2.10, -2.51, -2.92):
        for a, b in ((0.0, 0.27), (0.80, 1.0)):
            s.up(z, RIVET, a * G, b * G)
            s.up(z, RIVET, -b * G, -a * G)
    for z in (-2.10, -2.51, -2.92):                                 # (오른쪽은 화물문이 없는 쪽: 그대로 이어짐)
        s.up(z, RIVET, -0.80 * G, -0.27 * G)
    for k in range(12):
        v = 0.09 * k * G
        kind = LAP if k in (3, 7) else RIVET
        for sg in ((1, -1) if k else (1,)):
            s.on(sg * v, kind, -7.75, 2.30)
    s.on([-G + 0.0, G - 0.0], RIVET)


def _fin(s):
    F0 = form.FIN0
    s.fab |= s.u < F0
    s.on(1.66, SEAM, F0, 9)
    s.on([1.95, 2.24, 2.53, 2.82, 3.10, 3.34], RIVET, F0, 9)
    s.up([-6.30, -6.75], RIVET, 1.66, 9)
    s.up(-7.20, SEAM, 0.0, 9)
    s.up(F0 + 0.045, RIVET)
    s.on(np.arange(0.405, 3.4, 0.285), TAPE, -9, F0 - 0.03)
    s.up(F0 - 0.105, TAPE)


def _cowl(s):
    for a in (45, 70, 110, 135):
        s.on([], RIVET)
        s.up([math.radians(a) * 0.768, -math.radians(a) * 0.768], RIVET, 2.93, 3.53)
    s.on(3.53, SEAM)
    s.on(3.005, RIVET)
    s.on(3.40, RIVET)
    s.up([0.0, math.radians(100) * 0.768, -math.radians(100) * 0.768], LAP, 2.95, 3.53)


def run():
    W, H = form.MAP
    out = np.zeros((H, W, 4), np.uint8)
    for n, (area, (org, w, h, u0, v0)) in enumerate(form.AREA.items()):
        s = Sheet(area)
        if area[:2] in ('up', 'lo', 'tp'):
            _wing(s, area[:2].upper(), area.endswith('_t'))
        elif area == 'body':
            _body(s)
        elif area == 'cowl':
            _cowl(s)
        else:
            _fin(s)
        out[s.org[1]:s.org[1] + s.ny, s.org[0]:s.org[0] + s.nx] = s.rgba(11 if area.startswith('fin') else 20 + n)
    return out


def index():
    """표식이 놓인 자리: 칸마다 표식의 번호 + 1 (없으면 0)."""
    import marks
    W, H = form.MAP
    C = form.CELL
    out = np.zeros((H, W), np.uint8)
    x, y = np.meshgrid((np.arange(W) + 0.5) * C, (np.arange(H) + 0.5) * C)
    best = np.full((H, W), 9.0)
    # 동체의 칸은 옆에서 본 자리 (z, y)도
    (bx, by), w, h, u0, v0 = form.AREA['body']
    k = (x > bx) & (x < bx + w) & (y > by) & (y < by + h)
    sz, sy, sd = np.zeros((H, W)), np.full((H, W), 99.0), np.zeros((H, W))
    v = y[k] - by + v0
    sz[k], sd[k] = x[k] - bx + u0, np.sign(v)
    sy[k] = form.body(sz[k], np.abs(v) / form.GIRTH)[..., 1]
    for i, t in enumerate(marks.table()):
        if t['side']:
            a, b = np.abs(sz - t['c'][0]) / (t['box'][0] + C / 2), np.where(sd == t['side'], np.abs(sy - t['c'][1]), 99.0) / (t['box'][1] + C / 2)
        else:
            a, b = np.abs(x - t['c'][0]) / (t['box'][0] + C / 2), np.abs(y - t['c'][1]) / (t['box'][1] + C / 2)
        q = np.maximum(a, b)
        m = (q < 1) & (q < best)                                    # (맞닿은 둘은 칸마다 가까운 쪽)
        assert not (m & (best < 0.85)).any() and not ((q < 0.85) & (best < q)).any(), '표식이 겹침: %d번' % i
        out[m], best[m] = i + 1, q[m]
    return out


# ================================================================ 굽는 쪽에서 쓰는 값(셰이더와 같은 식)
def read(L, m):
    """지도의 자리 m(..., 2; m 단위)에서: (세로 줄까지, 가로 줄까지의 거리 m, 종류 둘, 천인지, 판의 값, 골의 세기)."""
    C = form.CELL
    c = np.floor(m / C).astype(int)
    q = L[np.clip(c[..., 1], 0, L.shape[0] - 1), np.clip(c[..., 0], 0, L.shape[1] - 1)]
    d = (q[..., :2].astype(float) - 128) * UNIT - (m - (c + 0.5) * C)
    d = np.where(q[..., :2] == 0, 9.0, d)
    b, a = q[..., 2], q[..., 3]
    return d, b & 15, b >> 4, a >> 7, (a >> 4 & 7) / 7.0, (a & 15) / 15.0


def soft(L, m, px=0.004):
    """멀리서도 보이는 이음매와 리벳: (이음의 어두움, 리벳의 어두움). px만큼 번진 것."""
    d, tu, tv, fab, _, k = read(L, m)
    seam, riv = np.zeros(m.shape[:-1]), np.zeros(m.shape[:-1])
    for i, t in enumerate((tu, tv)):
        x, along = d[..., i], m[..., 1 - i]
        w = lambda h: np.clip((h + px / 2 - np.abs(x)) / px, 0, 1)
        seam = np.maximum(seam, np.where((t == SEAM) | (t == LAP), w(0.0012) * 1.0, 0))
        seam = np.maximum(seam, np.where(t == GAP, w(0.003), 0))
        e = np.abs(np.abs(x) - 0.018)
        seam = np.maximum(seam, np.where(t == TAPE, np.clip(1 - e / px, 0, 1) * 0.35, 0))
        r = np.where((t == SEAM) | (t == LAP), np.abs(np.abs(x) - OFF), np.where((t == RIVET) | (t == SCREW), np.abs(x), 9.0))
        p = np.where(t == SCREW, 0.090, PITCH)
        a = (np.mod(along / p, 1.0) - 0.5) * p
        g = np.hypot(r, a)
        riv = np.maximum(riv, np.clip((0.0034 + px / 2 - g) / px, 0, 1))
    return seam, riv


if __name__ == '__main__':
    from PIL import Image
    D = sys.argv[1]
    L = run()
    Image.fromarray(L, 'RGBA').save(os.path.join(D, 'lines.png'))
    I = index()
    Image.fromarray(I).save(os.path.join(D, 'index.png'))
    print('줄이 있는 칸 %.2f' % (L[..., 2] > 0).mean(), '표식 칸 %.3f' % (I > 0).mean(), '표식', I.max())
