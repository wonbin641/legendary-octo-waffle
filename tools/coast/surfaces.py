"""실물을 찍은 재질 열여섯을 두 장으로 묶습니다(짓는 연장 tools/field/stuff.py가 이 표를 읽음).

    python surfaces.py <받은 곳> <나올 곳>

그림의 모양과 되돌리는 셈은 tools/field/surfaces.py의 첫머리에 있습니다. 걸어 다니는 기지의 것 가운데 이 맵이 쓰는 여덟에 모래와 바위를 더한 것입니다.
"""
import sys

# 이름, 재질, 한 장이 덮는 길이(m), 큰 얼룩을 더는 정도, 요철의 세기, 틈의 어둠
LIST = [('plaster', 'painted_plaster_wall', 2.0, .9, 1.0, .6), ('sand', 'sand_03', 2.4, .85, 1.3, 1.0),
        ('concrete', 'concrete_wall_008', 2.4, .8, 1.0, .8), ('slab', 'concrete_floor_worn_001', 2.0, .8, 1.0, .8),
        ('asphalt', 'asphalt_04', 2.0, .9, 1.2, 1.0), ('wet', 'damp_beach_sand_02', 2.0, .85, 1.0, 1.0),
        ('grass', 'sparse_grass', 2.0, .85, 1.0, 1.0), ('dry', 'withered_grass', 2.0, .85, 1.0, 1.0),
        ('dirt', 'dirt', 2.0, .8, 1.0, 1.0), ('gravel', 'grass_path_3', 2.0, .7, 1.0, 1.0),
        ('stony', 'coast_sand_03', 2.0, .7, 1.0, 1.0), ('rock', 'rock_face_03', 3.0, .6, 1.2, 1.0),
        ('corrugated', 'corrugated_iron_02', 2.0, .8, 1.0, .9), ('metal', 'green_metal_rust', 1.6, .35, 1.0, .8),
        ('wood', 'wood_planks_dirt', 2.0, .3, 1.0, 1.0), ('burlap', 'hessian_230', .5, .8, 1.0, 1.0)]

if __name__ == '__main__':
    from get import field
    f = field('surfaces')
    f.LIST = LIST
    f.main(sys.argv[1], sys.argv[2])
