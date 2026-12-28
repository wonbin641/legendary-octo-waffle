"""받아 온 바위와 소품을 가볍게 줄이고, 그림을 두 장(색, 요철과 거칠기)에 모읍니다: python props.py <받은 곳> <일하는 곳> <나올 곳>

줄이는 연장은 tools/field/props.py의 것입니다. 바위는 남아프리카의 붉은 화강암을 찍은 것이라, 동해안의 바위처럼 빛깔을 뺐습니다.
"""
import sys
from get import field

ROCKS = ('namaqualand_cliff_01', 'namaqualand_cliff_02', 'namaqualand_boulder_02', 'namaqualand_boulder_03', 'namaqualand_boulder_04', 'namaqualand_boulder_05')
# 이름: (받은 모델, 쓰는 조각의 이름에 든 말(없으면 모두), 뺄 말, 남길 삼각형, 그림 칸의 크기, 돌림(도))
LIST = {
    'cliff1': (ROCKS[0], None, None, 4200, 1024, 0), 'cliff2': (ROCKS[1], None, None, 6500, 1024, 0),
    'rock2': (ROCKS[2], None, None, 900, 512, 0), 'rock3': (ROCKS[3], None, None, 1400, 512, 0), 'rock4': (ROCKS[4], None, None, 1200, 512, 0), 'rock5': (ROCKS[5], None, None, 600, 512, 0),
    'wooden_military_crate': ('wooden_military_crate', None, None, 1500, 512, 0),
    'old_military_crate': ('old_military_crate', '_a', None, 1300, 512, 0), 'old_military_crate_open': ('old_military_crate', '_b', None, 1300, 0, 0),
    'portable_generator': ('portable_generator', None, None, 3200, 512, 0), 'ammo_box': ('ammo_box', None, None, 700, 256, 0), 'Barrel_01': ('Barrel_01', None, None, 900, 256, 0),
    'metal_jerrycan_green': ('metal_jerrycan_green', None, None, 900, 256, 0), 'vintage_radio_transceiver': ('vintage_radio_transceiver', None, None, 4500, 256, 0),
}
# 멀리서 보는 바위: 같은 그림을 쓰는 더 성긴 모양(pack.gd가 고운 것과 한 메시에 담음)
LIST.update({k + '_far': (n, a, b, max(150, t // 5), 0, r) for k, (n, a, b, t, _, r) in list(LIST.items()) if n in ROCKS})
TONE = {'wooden_military_crate': (.30, (.98, 1.42, 1.30)), **{k: (.34, (1.02, .99, .96)) for k in ROCKS}}

f = field('props')
load = f.load
if __name__ == '__main__':
    f.LIST, f.TONE = LIST, TONE
    f.main(*sys.argv[1:4])
