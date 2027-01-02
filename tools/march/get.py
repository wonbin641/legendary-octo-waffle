"""최종장3 「두돈반 북진」의 길과 땅에 쓰는 바탕 자료(실물을 찍은 재질, 하늘, 바위와 풀)를 Poly Haven에서 받습니다.

    python get.py <받을 곳>

모두 CC0(누구나 어디에나 써도 되는 것)입니다: https://polyhaven.com/license
이미 받은 것은 건너뜁니다. 받은 원본은 저장소에 넣지 않습니다(크기 때문). 게임에 들어가는 것은 줄이고 다듬은 것입니다."""
import concurrent.futures as cf
import json
import os
import sys
import urllib.request

API = 'https://api.polyhaven.com/files/'
SURFACES = ['forest_leaves_04', 'forest_leaves_02', 'forrest_ground_01', 'forest_ground_04', 'rocky_trail', 'ganges_river_pebbles', 'rocks_ground_01', 'brown_mud_02', 'gravelly_sand', 'rocky_trail_02', 'snow_02', 'snow_floor', 'rock_face_03', 'cliff_side', 'aerial_rocks_02', 'aerial_grass_rock', 'pine_bark', 'brown_mud_03']
SKIES = ['kloofendal_28d_misty_puresky', 'kloofendal_48d_partly_cloudy_puresky', 'table_mountain_2_puresky', 'belfast_sunset_puresky', 'qwantani_night_puresky', 'overcast_soil_puresky', 'snow_field_puresky', 'rosendal_park_sunset_puresky']
MODELS = ['rock_moss_set_01', 'rock_moss_set_02', 'boulder_01', 'stone_01', 'rock_07', 'rock_09', 'namaqualand_boulder_02', 'namaqualand_boulder_04', 'namaqualand_boulder_06', 'rock_face_01', 'rock_face_02', 'dead_tree_trunk', 'tree_stump_01', 'tree_stump_02', 'fern_02', 'shrub_02', 'shrub_04', 'wild_rooibos_bush']
PLANTS = {'pine_tree_01': None, 'fir_tree_01': None, 'fir_sapling': None, 'pine_sapling_small': None, 'grass_medium_01': None, 'grass_medium_02': None}      # (그림만: 모양은 trees.py가 지음)
MAPS = {'Diffuse': 'diff', 'nor_gl': 'nor', 'Rough': 'rough', 'AO': 'ao', 'Displacement': 'disp'}


def fetch(url, to):
    if os.path.exists(to) and os.path.getsize(to) > 0:
        return 0
    os.makedirs(os.path.dirname(to), exist_ok=True)
    q = urllib.request.Request(url, headers={'User-Agent': 'curl/8'})
    with urllib.request.urlopen(q, timeout=240) as r, open(to + '.part', 'wb') as f:
        while True:
            b = r.read(1 << 20)
            if not b:
                break
            f.write(b)
    os.replace(to + '.part', to)
    return os.path.getsize(to)


def info(name):
    q = urllib.request.Request(API + name, headers={'User-Agent': 'curl/8'})
    return json.load(urllib.request.urlopen(q, timeout=60))


def surface(root, n):
    d = info(n)
    return [(d[k]['1k']['jpg']['url'], f'{root}/surfaces/{n}/{s}.jpg') for k, s in MAPS.items() if k in d]


def sky(root, n):
    return [(info(n)['hdri']['4k']['hdr']['url'], f'{root}/skies/{n}.hdr')]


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
    out = []
    for k, v in d.items():
        if isinstance(v, dict) and '1k' in v and isinstance(v['1k'], dict) and ('png' in v['1k'] or 'jpg' in v['1k']) and k not in ('arm',):
            e = 'png' if 'lpha' in k and 'png' in v['1k'] else ('jpg' if 'jpg' in v['1k'] else 'png')
            r = '2k' if '2k' in v and e in v['2k'] else '1k'
            out.append((v[r][e]['url'], f'{root}/plants/{n}/{k}.{e}'))
    return out


def main(root):
    with cf.ThreadPoolExecutor(8) as ex:
        jobs = [j for r in ex.map(lambda n: surface(root, n), SURFACES) for j in r]
        jobs += [j for r in ex.map(lambda n: sky(root, n), SKIES) for j in r]
        jobs += [j for r in ex.map(lambda n: model(root, n), MODELS) for j in r]
        jobs += [j for r in ex.map(lambda n: plant(root, n), PLANTS) for j in r]
        got = list(ex.map(lambda j: fetch(*j), jobs))
    print(f'{len(jobs)}개, 새로 받은 것 {sum(got) / 1e6:.1f} MB')


if __name__ == '__main__':
    main(sys.argv[1])
