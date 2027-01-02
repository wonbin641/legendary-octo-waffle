"""두돈반 한 대를 게임 메시로: python build.py <일터> [mesh|uv|bake|ground|paint|pack ...]   (하는 일은 ../car/car.py에. 여기서는 부분과 자세와 재질만 정함)

덮개와 난간과 발칸 받침은 뼈를 접어서 빼므로(k511art.gd) 그늘은 저마다 있는 채로, 차체는 그것들이 없는 채로 굽고, 덮개를 씌운 차의 짐칸 속 어둠은 셰이더가 깊이로 더합니다."""
import importlib.util
import os
import sys
import form
import rig                                   # (발칸과 AN-2의 것보다 먼저)
import hold
import dirt
import skin
import marks

_s = importlib.util.spec_from_file_location('car', os.path.join(form.HERE, '..', 'car', 'car.py'))
car = importlib.util.module_from_spec(_s)
_s.loader.exec_module(car)

SIZE = 4096
PARTS = ('wheels', 'chassis', 'cab', 'bed', 'marks')
MATS = ['skin', 'fit', 'low', 'under', 'weld', 'wheel', 'nut', 'tyre', 'canvas', 'strap', 'plank', 'slat', 'steel', 'steel_dark', 'exhaust', 'engine', 'rubber', 'black', 'seat', 'chain', 'mesh', 'gauge', 'pane', 'headlamp', 'amber', 'lampred', 'taillamp', 'lampwhite', 'mirror', 'dark', 'gap', 'box', 'letters', 'number', 'label']
FAR = (0.002, 0.009, 0.018, 0.040, 0.100, 0.240)
OFF = ('canvas', 'bows', 'rack_l', 'rack_r', 'rack_f')                 # 덮개를 씌운 차에만 있는 것
rolling = rig.WHEELS


def _away(o, names, by=(0, 60.0, 0)):
    return {n: rig.move(by) @ m if n in names else m for n, m in o.items()}


# 보이는 자세: 덮개를 씌운 차, 덮개 없는 발칸 차(문과 보닛이 열리고 바퀴가 꺾임), 덮개만 벗긴 차(뒷문이 열림), 온통 벗긴 차
POSES = [_away(rig.pose(), ('mount',)), _away(rig.pose(hood=52, door=(65, 65), steer=28, roll=(0.4,) * 6), OFF), _away(rig.pose(gate=178, steer=-28, roll=(0.9,) * 6), ('canvas', 'mount')), _away(rig.pose(door=(0, 70)), OFF + ('mount', 'top'))]
# 그늘만 보는 자세: 온전히 선 덮개 차(땅의 그늘, 덮개와 살), 아무것도 안 실은 차(차체), 난간만 단 차, 받침만 단 차, 바퀴를 하나씩 떼어 놓은 것
BAKES = [POSES[0], _away(rig.pose(), OFF + ('mount',)), _away(rig.pose(), ('canvas', 'bows', 'mount')), _away(rig.pose(), OFF), {n: rig.move((30.0 + 6.0 * rig.WHEELS.index(n), 40.0, 0)) @ m if n in rig.WHEELS else m for n, m in rig.pose().items()}]


def stand(n):
    return 4 if n in rig.WHEELS else (0 if n in ('canvas', 'bows') else (2 if n.startswith('rack') else (3 if n == 'mount' else 1)))


HALF, GROUND = (1.25, 1.45, 3.4), (2.4, 4.8)
NEAR = [((1.0, 1.3, 2.9), 1.3, (0.5, 0.3, 1)), ((-1.0, 1.3, 2.9), 1.3, (-0.5, 0.3, 1)), ((0, 0.9, 3.2), 1.2, (0, 0.1, 1)), ((0.0, 1.8, 2.4), 1.3, (0.4, 1, 0.5)), ((1.0, 1.6, 1.3), 1.3, (1, 0.3, 0.2)), ((-1.0, 1.6, 1.3), 1.3, (-1, 0.3, 0.2)),
        ((0.3, 1.8, 1.4), 0.7, (0.4, 0.8, -0.8)), ((-0.3, 1.8, 1.4), 0.7, (-0.4, 0.8, -0.8)), ((1.0, 0.8, 0.9), 1.2, (1, 0.2, 0)), ((-1.0, 0.8, 0.3), 1.2, (-1, 0.2, 0)), ((1.1, 0.6, 2.36), 1.1, (1, 0.1, 0.3)), ((-1.1, 0.6, 2.36), 1.1, (-1, 0.1, -0.3)),
        ((1.1, 0.6, -1.5), 1.3, (1, 0.05, 0.2)), ((-1.1, 0.6, -1.5), 1.3, (-1, 0.05, -0.2)), ((1.2, 1.5, -1.4), 1.2, (1, 0.4, 0)), ((-1.2, 1.5, -1.4), 1.2, (-1, 0.4, 0)), ((0, 1.2, -3.3), 1.3, (0, 0.3, -1)), ((0.8, 1.0, -3.2), 1.0, (0.4, 0, -1)), ((-0.8, 1.0, -3.2), 1.0, (-0.4, 0, -1)),
        ((0, 1.5, -2.4), 1.1, (0, 1, -0.9)), ((0.6, 1.9, -1.4), 1.0, (-0.6, 0.8, 0.3)), ((-0.6, 1.9, -1.4), 1.0, (0.6, 0.8, 0.3)), ((0, 1.9, -0.4), 1.0, (0, 0.8, -0.7)), ((0, 2.2, -2.0), 1.2, (0, 0.2, -1)), ((0, 2.9, -1.4), 1.3, (0.2, 1, 0.2))]


def weight(it):
    """조각마다 그림을 얼마나 촘촘히(1이 보통)."""
    w = {'under': 0.40, 'dark': 0.35, 'gap': 0.35, 'low': 0.62, 'engine': 0.45, 'exhaust': 0.5, 'tyre': 0.62, 'canvas': 0.50, 'steel_dark': 0.6, 'weld': 0.60, 'mesh': 0.50, 'plank': 0.72, 'slat': 0.55, 'seat': 0.5, 'chain': 0.5}.get(it['mat'], 1.0)
    return w * (0.7 if it['bone'].startswith('axle') else 1.0)


def info(m):
    return dict(r=form.R, kind='truck', mount=[0.0, form.DECK, form.MOUNT_Z], step=[marks.STEP[0], marks.STEP[1], marks.STEP[2]], bed=[form.BX, form.FLOOR, form.Z0, form.Z1, max(y for _, y in form.HOOP)])


REFS = [dict(), dict(roll=(1.3, 1.1, 1.2, 1.25, 1.22, 1.19), steer=21.0, lift=(0.05, -0.03, 0.02, 0.06, -0.04, 0.01), hood=30.0, door=(40.0, 12.0), gate=90.0, wipe=35.0), dict(roll=(-3.0, -2.0, -2.4, -2.5, -2.6, -2.2), steer=-17.0, lift=(-0.06, 0.04, 0.0, -0.05, 0.07, 0.02), wipe=70.0)]

if __name__ == '__main__':
    car.run(globals())
