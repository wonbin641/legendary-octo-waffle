"""걸어 다니는 강릉 공군 기지(보관한 맵)에 쓰는 바탕 자료(실물을 찍은 재질과 소품)를 Poly Haven에서 받습니다.

    python get.py <받을 곳>

모두 CC0(누구나 어디에나 써도 되는 것)입니다: https://polyhaven.com/license
이미 받은 것은 건너뜁니다. 받은 원본은 저장소에 넣지 않습니다(크기 때문). 게임에 들어가는 것은 줄이고 다듬은 것입니다.
"""
import concurrent.futures as cf
import json
import os
import sys
import urllib.request

API = 'https://api.polyhaven.com/files/'
# 재질: 이름 -> 한 장이 덮는 넓이(m, 눈으로 맞춘 값)는 surfaces.py에 있음
SURFACES = ['painted_plaster_wall', 'white_plaster_02', 'concrete_wall_008', 'concrete_floor_worn_001', 'asphalt_04', 'sparse_grass',
            'withered_grass', 'dirt', 'grass_path_3', 'rubble', 'burned_ground_01', 'corrugated_iron_02', 'green_metal_rust', 'wood_planks_dirt',
            'hessian_230', 'grey_tiles']
MODELS = ['concrete_road_barrier', 'concrete_road_barrier_02', 'wooden_military_crate', 'old_military_crate', 'ammo_box', 'Barrel_01',
          'barrel_03', 'metal_jerrycan_green', 'old_tyre', 'portable_generator', 'exterior_aircon_unit', 'utility_box_01', 'utility_box_02',
          'power_box_01', 'fire_hydrant', 'korean_fire_extinguisher_01', 'old_military_compressor', 'hand_truck', 'metal_tool_chest',
          'metal_trash_can', 'cardboard_box_01', 'metal_office_desk', 'SchoolChair_01', 'vintage_radio_transceiver', 'projector_screen',
          'classic_laptop', 'industrial_storage_cart', 'flood_lights', 'medical_box', 'small_lpg_tank', 'cement_bag',
          'weed_plant_02', 'grass_medium_01', 'grass_medium_02', 'dandelion_01']
# 나무와 풀은 그림만(모양은 plants.py가 지음): 자료 이름 -> 그 그림들(파일 이름도 같음)
PLANTS = {'pine_tree_01': ['twig_diff', 'twig_alpha', 'bark_diff'],
          'tree_small_02': ['leaves_diff', 'leaves_alpha'], 'searsia_burchellii': ['Diffuse'],
          'grass_medium_01': ['Alpha', 'dry_diff'], 'grass_medium_02': ['Alpha', 'dry_diff'], 'dandelion_01': ['Alpha'], 'weed_plant_02': ['Alpha']}
MAPS = {'Diffuse': 'diff', 'nor_gl': 'nor', 'Rough': 'rough', 'AO': 'ao', 'Displacement': 'disp'}


def fetch(url, to):
    if os.path.exists(to) and os.path.getsize(to) > 0:
        return 0
    os.makedirs(os.path.dirname(to), exist_ok=True)
    q = urllib.request.Request(url, headers={'User-Agent': 'curl/8'})
    with urllib.request.urlopen(q, timeout=120) as r, open(to + '.part', 'wb') as f:
        f.write(r.read())
    os.replace(to + '.part', to)
    return os.path.getsize(to)


def info(name):
    q = urllib.request.Request(API + name, headers={'User-Agent': 'curl/8'})
    return json.load(urllib.request.urlopen(q, timeout=60))


def surface(root, n):
    d = info(n)
    jobs = []
    for k, s in MAPS.items():
        if k in d:
            jobs.append((d[k]['1k']['jpg']['url'], f'{root}/surfaces/{n}/{s}.jpg'))
    return jobs


def model(root, n):
    d = info(n)['gltf']['1k']['gltf']
    jobs = [(d['url'], f'{root}/models/{n}/{n}.gltf')]
    for p, f in d['include'].items():
        if '..' in p or p.startswith('/'):
            raise ValueError(p)
        jobs.append((f['url'], f'{root}/models/{n}/{p}'))
    return jobs


def plant(root, n):
    d = info(n)
    return [(d[k]['1k'][e]['url'], f'{root}/plants/{n}/{k}.{e}') for k in PLANTS[n] for e in ['png' if 'lpha' in k else 'jpg']]


def main(root):
    with cf.ThreadPoolExecutor(8) as ex:
        jobs = [j for r in ex.map(lambda n: surface(root, n), SURFACES) for j in r]
        jobs += [j for r in ex.map(lambda n: model(root, n), MODELS) for j in r]
        jobs += [j for r in ex.map(lambda n: plant(root, n), PLANTS) for j in r]
        got = list(ex.map(lambda j: fetch(*j), jobs))
    print(f'{len(jobs)}개, 새로 받은 것 {sum(got) / 1e6:.1f} MB')


if __name__ == '__main__':
    main(sys.argv[1])
