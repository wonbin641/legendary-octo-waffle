"""걸어 다니는 기지를 지은 연장(tools/field)을 이 맵의 재질과 밤의 빛으로 쓰게 합니다: 다른 것보다 먼저 `import night`.

구운 빛 셋(점마다): 빨강 = 하늘이 얼마나 트였는지(되비친 빛까지), 초록 = 작은 붉은 등의 빛, 파랑 = 바다 쪽 조명탄의 빛이 한 번 되비친 것.
따로 하나: 바다 쪽 하늘(조명탄이 뜨는 데)이 얼마나 보이는지. 얼마나 밝은지는 게임이 그때그때 곱합니다(조명탄이 뜨고 질 때마다 달라짐).
"""
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
FIELD = os.path.join(HERE, '..', 'field')
sys.path[:0] = [HERE, FIELD]                     # (이름이 같은 것은 이 폴더의 것: surfaces)
import surfaces                                  # noqa: E402
import stuff                                     # noqa: E402
import bake                                      # noqa: E402
from bake import _shoot                          # noqa: E402

assert os.path.dirname(os.path.abspath(surfaces.__file__)) == HERE
stuff.MEAN.update(plaster='aaa29f', sand='a08e70', concrete='8c856f', slab='76766f', asphalt='605e5c', wet='6b6250', grass='4d3c17', dry='a38c74', dirt='60503d', gravel='73684e',
                  stony='857b68', rock='77706a', corrugated='55554e', metal='3d4a32', wood='765c46', burlap='8c7759', old='aaa29f', tiles='76766f', rubble='857b68', burnt='4a4540')
for k, v in (('old', 0), ('tiles', 3), ('rubble', 10), ('burnt', 11)):       # (이 맵에 없는 재질은 가장 닮은 것으로)
    stuff.LAYER[k] = v

UP, SUN = np.array([1.0, 0, 0]), np.array([0, 0, 1.0])
TO_SUN = np.array([.10, .42, -1.0])
TO_SUN = TO_SUN / np.linalg.norm(TO_SUN)
_dirs = bake.sphere_dirs(4000)
_dirs = _dirs[_dirs[:, 1] > 0]


def _sky(d):
    y = np.clip(d[..., 1], 0, 1)
    return (.80 + .42 * (1 - y) ** 2)[..., None] * UP


_K = (_sky(_dirs)[:, :1] * _dirs[:, 1:2]).sum() / _dirs[:, 1].sum()


def sky(d):
    """어디나 고른 밤하늘(지평선 쪽이 조금 밝음): 위를 보는 면이 받는 빛이 1."""
    return _sky(d) / _K


def soft(a):
    """바다 쪽 하늘이 보이는 몫: 조명탄이 뜰 만한 넓은 데(좌우 45도, 높이 8~38도)로 고르게."""
    p, n, k = a
    k = max(k, 12)
    o, w = np.zeros(len(p)), np.zeros(len(p))
    for i in range(k):
        az = -.80 + 1.60 * ((i + .5) / k)
        el = .14 + .52 * ((i * .618034) % 1)
        d = np.array([np.sin(az) * np.cos(el), np.sin(el), -np.cos(az) * np.cos(el)])
        f = n @ d > .01
        if f.any():
            h, _ = _shoot(p[f], np.broadcast_to(d, (f.sum(), 3)))
            o[f] += h < 0
            w[f] += 1
    return o / np.maximum(w, 1)


bake.UP, bake.SUN, bake.TO_SUN, bake.NORM, bake.sky, bake._sun = UP, SUN, TO_SUN, 1.0, sky, soft
bake.EDGE.update({0: 1.6, 1: 1.7, 2: 9.0, 3: 1.7, 4: 9.0})
LAMP_TINT = '00ff00'
