"""겉면 지도: 판의 이음매와 리벳, 표식의 자리. python skin.py <나올 폴더>  (SAETBYOL=s4 또는 s9)

지도(form.AREA)의 한 칸(15 mm)마다 가장 가까운 세로 줄과 가로 줄까지의 거리와 그 종류, 그 칸에 놓인 표식을 적습니다(AN-2의 것(../an2/skin.py)을 고친 것).
  R, G  칸 가운데에서 세로 줄(u가 같은 줄), 가로 줄까지의 거리: (값 - 128) * 0.5 mm. 0이면 가까이에 줄이 없음
  B     줄의 종류: 아래 네 비트 세로 줄, 위 네 비트 가로 줄
  A     위 세 비트 판마다의 작은 차이, 아래 다섯 비트 표식의 번호(없으면 0)
줄과 표식의 자리는 s4_skin.py와 s9_skin.py에 있습니다.
"""
import importlib
import importlib.util
import os
import sys
import numpy as np
from scipy.ndimage import distance_transform_edt, label
import form

_s = importlib.util.spec_from_file_location('an2_skin', os.path.join(form.HERE, '..', 'an2', 'skin.py'))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
UNIT = _m.UNIT
PITCH, OFF, SCREWS = 0.036, 0.014, 0.075                        # 리벳 사이, 이음에서 리벳까지, 나사 사이(m)
SEAM, RIVET, FINE, GAP, SCREW, LAP = range(1, 7)                # 맞댄 이음(양쪽에 리벳), 리벳 한 줄, 가는 이음 줄, 넓은 틈, 나사로 박은 판의 가장자리, 겹친 이음(한쪽에 리벳)


class Sheet(_m.Sheet):
    """지도의 한 구역에 줄을 긋는 종이. up: u가 같은 줄, on: v가 같은 줄."""

    def up(s, at, kind, lo=-99.0, hi=99.0, taper=0.0, panel=None):
        for a in np.atleast_1d(at):
            s._line(0, float(a), kind, lo, hi, 0.0, kind != RIVET if panel is None else panel)

    def on(s, at, kind, lo=-99.0, hi=99.0, taper=0.0, panel=None):
        for a in np.atleast_1d(at):
            s._line(1, float(a), kind, lo, hi, 0.0, kind != RIVET if panel is None else panel)

    def box(s, u0, u1, v0, v1, kind):
        """네모난 판의 둘레."""
        s.up([u0, u1], kind, v0, v1, panel=False)
        s.on([v0, v1], kind, u0, u1, panel=False)

    def clear(s, u0, u1, v0, v1):
        """그 네모 안의 줄을 지움."""
        m = (s.u > u0) & (s.u < u1) & (s.v > v0) & (s.v < v1)
        for a in (0, 1):
            s.t[a][m], s.d[a][m] = 0, 9.0

    def rgba(s, seed):
        out = np.zeros((s.ny, s.nx, 4), np.uint8)
        for a in (0, 1):
            m = s.t[a] > 0
            out[..., a][m] = np.clip(np.round(s.d[a][m] / UNIT) + 128, 1, 255).astype(np.uint8)
        out[..., 2] = s.t[0] | s.t[1] << 4
        # 판마다 번호 0..7: 그어진 줄로 둘러싸인 곳이 판 하나(줄이 끊긴 곳은 이어진 같은 판이라 밝기가 달라지지 않음)
        wall = ((s.t[0] > 0) & (s.t[0] != RIVET) & (np.abs(s.d[0]) <= form.CELL / 2)) | ((s.t[1] > 0) & (s.t[1] != RIVET) & (np.abs(s.d[1]) <= form.CELL / 2))
        lab, n = label(~wall)
        ix = distance_transform_edt(wall, return_distances=False, return_indices=True)
        out[..., 3] = np.random.default_rng(seed).integers(0, 8, n + 1)[lab[ix[0], ix[1]]].astype(np.uint8) << 5
        return out


def soft(L, m, px=0.004):
    """멀리서도 보이는 이음매와 리벳: (이음의 어두움, 리벳의 어두움). px만큼 번진 것."""
    d, tu, tv, _, _, _ = _m.read(L, m)
    seam, riv = np.zeros(m.shape[:-1]), np.zeros(m.shape[:-1])
    for i, t in enumerate((tu, tv)):
        x, along = d[..., i], m[..., 1 - i]
        w = lambda h: np.clip((h + px / 2 - np.abs(x)) / px, 0, 1)
        seam = np.maximum(seam, np.where(np.isin(t, (SEAM, FINE, SCREW, LAP)), w(0.0012), 0))
        seam = np.maximum(seam, np.where(t == GAP, w(0.003) * 1.4, 0))
        r = np.where((t == SEAM) | (t == LAP), np.abs(np.abs(x) - OFF), np.where(t == SCREW, np.abs(np.abs(x) - 0.018), np.where(t == RIVET, np.abs(x), 9.0)))
        p = np.where(t == SCREW, SCREWS, PITCH)
        a = (np.mod(along / p, 1.0) - 0.5) * p
        riv = np.maximum(riv, np.clip((0.0034 + px / 2 - np.hypot(r, a)) / px, 0, 1))
    return seam, riv


def side(hull, z, y):
    """옆에서 본 자리 (z, 높이)를 지도의 세로 자리(허리에서 아래로 m)로."""
    z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float))
    return np.array([float(hull.v(a, hull.side_t(a, b))) for a, b in zip(z.ravel(), y.ravel())]).reshape(z.shape)[()]


def under(hull, z, x):
    """배 가운데에서 옆으로 x만큼 간 자리의 지도 세로 자리."""
    L, b = hull.girth(z)
    return float((1 - b) * L - x)


def over(hull, z, x):
    """등 가운데에서 옆으로 x만큼 간 자리의 지도 세로 자리."""
    L, b = hull.girth(z)
    return float(-b * L + x)


def run():
    """(지도, 표식의 표)."""
    import marks
    W, H = form.MAP
    out = np.zeros((H, W, 4), np.uint8)
    k = importlib.import_module(form.KIND + '_skin')
    for n, (area, (org, w, h, u0, v0)) in enumerate(form.AREA.items()):
        s = Sheet(area)
        k.lines(area, s)
        q = s.rgba(31 + n * 7)
        out[s.org[1]:s.org[1] + s.ny, s.org[0]:s.org[0] + s.nx] = q[:H - s.org[1], :W - s.org[0]]
    # 표식: 칸마다 번호 + 1
    C = form.CELL
    x, y = np.meshgrid((np.arange(W) + 0.5) * C, (np.arange(H) + 0.5) * C)
    best = np.full((H, W), 9.0)
    T = marks.table()
    assert len(T) < 32, '표식이 너무 많음'
    for i, t in enumerate(T):
        a, b = np.abs(x - t['c'][0]) / (t['box'][0] + C / 2), np.abs(y - t['c'][1]) / (t['box'][1] + C / 2)
        q = np.maximum(a, b)
        m = (q < 1) & (q < best)
        assert not (m & (best < 0.80)).any() and not ((q < 0.80) & (best < q)).any(), '표식이 겹침: %d번 %s' % (i, t['name'])
        out[..., 3][m] = out[..., 3][m] & 0xE0 | (i + 1)
        best[m] = q[m]
    return out, T


if __name__ == '__main__':
    from PIL import Image
    L, T = run()
    Image.fromarray(L, 'RGBA').save(os.path.join(sys.argv[1], form.KIND + '_lines.png'))
    print('줄이 있는 칸 %.3f' % (L[..., 2] > 0).mean(), '표식', len(T), '칸 %.3f' % ((L[..., 3] & 31) > 0).mean())
