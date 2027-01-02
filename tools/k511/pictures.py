"""구운 그림을 게임의 그림 파일로: python pictures.py <일터> <godot/art/k511> [mask camo mark ground]"""
import importlib.util
import os
import sys
import form

_s = importlib.util.spec_from_file_location('car_pictures', os.path.join(form.HERE, '..', 'car', 'pictures.py'))
p = importlib.util.module_from_spec(_s)
_s.loader.exec_module(p)
if __name__ == '__main__':
    p.run('k511', sys.argv[1], sys.argv[2], sys.argv[3:])
