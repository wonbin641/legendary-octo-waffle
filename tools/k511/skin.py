"""겉면의 삼각형마다 위장 무늬 지도(form.AREA)의 자리. 셈은 비호의 것(../biho/skin.py)이고, 여기서는 두돈반의 덩어리와 재질만 정합니다."""
import importlib.util
import os
import numpy as np
import form

_s = importlib.util.spec_from_file_location('biho_skin', os.path.join(form.HERE, '..', 'biho', 'skin.py'))
_k = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_k)
CAMO = _k.CAMO = ('skin', 'fit', 'low', 'under', 'weld', 'wheel')
PLATE = _k.PLATE = ('skin', 'low')
NAMES, ID, GREEN = _k.NAMES, _k.ID, _k.GREEN
place, lay, beneath = _k.place, _k.lay, _k.beneath


def body(bone, c):
    """바퀴와 축은 온통 초록, 나머지는 차체의 무늬."""
    return 'green' if bone.startswith(('wheel', 'axle', 'hub', 'helm')) else 'car'


def pick(bd, n, x):
    """덩어리와 법선(t, 3), 가운데의 x -> 면 번호."""
    if bd == 'green':
        return np.full(len(n), ID['green'])
    lr = np.where(np.abs(n[:, 0]) > 0.3, np.sign(n[:, 0]), np.where(x >= 0, 1, -1))
    out = np.where(lr > 0, ID['car_l'], ID['car_r'])
    z = np.abs(n[:, 2]) > np.abs(n[:, 0])
    out[z & (n[:, 2] > 0)], out[z & (n[:, 2] < 0)] = ID['car_f'], ID['car_k']
    out[n[:, 1] > 0.55], out[n[:, 1] < -0.70] = ID['car_t'], ID['car_b']
    return out


_k.body, _k.pick = body, pick
