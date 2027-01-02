"""걸어 다니는 강릉 공군 기지(보관한 맵)에서 몸을 숨길 자리를 미리 찾아 둡니다.

    python cover.py <상자가 든 json> <covers.bin>       (build.py는 save()를 부름)

기지의 상자(걸음과 총알을 막는 것)를 12.5 cm 그물에 높이로 펴고, 설 수 있는 자리 가운데 무언가의 곁을 골라 열여섯 쪽마다
셋을 적습니다: 앉으면 숨고 일어서면 너머로 쏠 수 있는지(over), 벽 뒤에 숨었다가 왼쪽·오른쪽으로 한 걸음 나가면 쏠 수
있는지(left, right). 쪽 k는 x로 sin(k*22.5도), z로 cos(k*22.5도)를 향합니다(적이 있는 쪽).
"""
import json
import struct
import sys
import numpy as np
from scipy import ndimage

C = .125                 # 그물 한 칸
B = 176.0
DUCK, STAND = .78, 1.5   # 앉은(웅크린) 몸을 가리는 높이, 선 몸을 가리는 높이
STEP = .85               # 옆으로 나가는 한 걸음


def raster(boxes):
    """땅에서 본 막이의 높이 두 장: 총알을 막는 것, 걸음을 막는 것."""
    n = int(2 * B / C)
    shot, walk = np.zeros((n, n), np.float32), np.zeros((n, n), bool)
    for x0, y0, z0, x1, y1, z1, k in boxes:
        if y0 > .55 or k == 'floor' or y1 < .2:
            continue
        i0, i1, j0, j1 = (int(np.clip(round((v + B) / C), 0, n)) for v in (x0, x1, z0, z1))
        i1, j1 = max(i1, i0 + 1), max(j1, j0 + 1)
        if y1 > .46:
            walk[j0:j1, i0:i1] = True
        if k not in ('grate', 'bush'):
            shot[j0:j1, i0:i1] = np.maximum(shot[j0:j1, i0:i1], y1)
    return shot, walk


def covers(boxes, bad=()):
    shot, walk = raster(boxes)
    n = len(shot)
    room = ndimage.distance_transform_edt(~walk) * C            # 가장 가까운 막이까지
    near = ndimage.distance_transform_edt(shot < DUCK) * C      # 숨을 만한 것까지
    g = np.arange(-B + 4, B - 4, .25)
    X, Z = np.meshgrid(g, g)
    X, Z = X.ravel(), Z.ravel()
    at = lambda a, x, z, d=0: a[np.clip(((z + B) / C).astype(int), 0, n - 1), np.clip(((x + B) / C).astype(int), 0, n - 1)]
    w = (at(room, X, Z) > .40) & (at(near, X, Z) < .95) & (Z > -138) & (Z < 166)
    for x, z, r in bad:
        w &= np.hypot(X - x, Z - z) > r
    X, Z = X[w], Z[w]
    # 촘촘한 데서는 막이에 가까운 것부터 하나씩만(1.1 m에 하나)
    o = np.argsort(np.abs(at(near, X, Z) - .52) + .001 * ((X * 7.1 + Z * 3.3) % 1))
    X, Z = X[o], Z[o]
    keep, grid = [], {}
    for i, (x, z) in enumerate(zip(X, Z)):
        c = (int(x // 1.1), int(z // 1.1))
        if any((x - X[j]) ** 2 + (z - Z[j]) ** 2 < 1.21 for a in (-1, 0, 1) for b in (-1, 0, 1) for j in grid.get((c[0] + a, c[1] + b), ())):
            continue
        keep.append(i)
        grid.setdefault(c, []).append(i)
    X, Z = X[keep], Z[keep]
    out = np.zeros((len(X), 3), np.uint16)
    s = np.arange(.30, 1.30, C)
    f = np.arange(.30, 6.0, C)
    for k in range(16):
        dx, dz = np.sin(k * np.pi / 8), np.cos(k * np.pi / 8)
        near_ = at(shot, X[:, None] + dx * s, Z[:, None] + dz * s).max(1)
        far = at(shot, X[:, None] + dx * f, Z[:, None] + dz * f).max(1)
        # 몸의 너비만큼 옆도 가려져야 함
        side = np.minimum(*(at(shot, X[:, None] + dx * s + sg * .2 * dz, Z[:, None] + dz * s - sg * .2 * dx).max(1) for sg in (-1, 1)))
        out[:, 0] |= ((np.minimum(near_, side) >= DUCK) & (far < STAND)).astype(np.uint16) << k
        for q, sg in ((1, 1.0), (2, -1.0)):                    # (보는 쪽에서 왼쪽은 (dz, -dx))
            ox, oz = X + sg * dz * STEP, Z - sg * dx * STEP
            free = (at(room, ox, oz) > .36) & (at(room, (X + ox) / 2, (Z + oz) / 2) > .36)
            see = at(shot, ox[:, None] + dx * f, oz[:, None] + dz * f).max(1) < 1.25
            out[:, q] |= ((np.minimum(near_, side) >= STAND) & free & see).astype(np.uint16) << k
    w = out.any(1)
    return X[w], Z[w], out[w]


def save(path, boxes, bad=()):
    x, z, m = covers(boxes, bad)
    with open(path, 'wb') as f:
        f.write(struct.pack('<I', len(x)) + np.stack([x, z], 1).astype('<f4').tobytes() + m.astype('<u2').tobytes())
    print('숨을 자리', len(x), '너머로', int((m[:, 0] > 0).sum()), '옆으로', int((m[:, 1:] > 0).any(1).sum()))
    return x, z, m


if __name__ == '__main__':
    p = json.load(open(sys.argv[1]))
    save(sys.argv[2], p['boxes'], [(x, z, r * 1.0) for x, z, r in p['craters']])
