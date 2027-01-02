"""해안 맵의 바탕 자료(실물을 찍은 재질과 바위, 소품)를 Poly Haven에서 받습니다.

    python get.py <받을 곳>

모두 CC0(누구나 어디에나 써도 되는 것)입니다: https://polyhaven.com/license
받는 연장은 걸어 다니는 기지의 것(tools/field/get.py)을 그대로 씁니다. 받은 원본은 저장소에 넣지 않습니다.
"""
import importlib.util
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SURFACES = ['sand_03', 'damp_beach_sand_02', 'rock_face_03', 'withered_grass', 'sparse_grass', 'dirt', 'grass_path_3', 'coast_sand_03',
            'concrete_wall_008', 'concrete_floor_worn_001', 'painted_plaster_wall', 'asphalt_04', 'corrugated_iron_02', 'green_metal_rust', 'wood_planks_dirt', 'hessian_230']
MODELS = ['namaqualand_cliff_01', 'namaqualand_cliff_02', 'namaqualand_boulder_02', 'namaqualand_boulder_03', 'namaqualand_boulder_04', 'namaqualand_boulder_05',
          'wooden_military_crate', 'old_military_crate', 'ammo_box', 'Barrel_01', 'metal_jerrycan_green', 'portable_generator', 'concrete_road_barrier_02', 'vintage_radio_transceiver', 'old_tyre']


def field(name):
    """tools/field의 연장 하나(이름이 이 폴더의 것과 같아도 됨)."""
    s = importlib.util.spec_from_file_location('field_' + name, os.path.join(HERE, '..', 'field', name + '.py'))
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    return m


if __name__ == '__main__':
    g = field('get')
    g.SURFACES, g.MODELS, g.PLANTS = SURFACES, MODELS, {}
    g.main(sys.argv[1])
