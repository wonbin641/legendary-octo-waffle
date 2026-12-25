"""신궁과 두 군인이 함께 쓰는 자리: 폴더, 그리고 손과 눈과 엉덩이가 닿는 곳.

좌표는 게임과 같습니다. 단위는 미터, y가 위, +z가 발사관이 보는 쪽, +x가 왼쪽, 땅이 0, 기둥이 원점입니다.
크기는 주인의 사진을 보고 눈으로 정한 것입니다(알려진 것은 전체 길이 1.6 m쯤뿐). 겉모습만 있고 속은 없습니다.
"""
import math
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(HERE, '..', 'vulcan'))         # kit, mesh, bake, noise: 발칸 때 만든 도구를 함께 씀
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
WORK = os.environ.get('SINGUNG_WORK', os.path.join(ROOT, 'build', 'singung'))

UP = 0.070                                   # 앉은 사람의 눈높이에 맞춰 기둥을 늘인 만큼(launcher.build에서 올림)
TX, TY = -0.120, 1.055 + UP                       # 발사관의 축
PV = np.array([TX, 0.985 + UP, 0.040])            # 위아래로 기우는 축(가로로 누움)
Z0, Z1 = -0.860, 0.760                       # 발사관의 뒤끝과 앞끝
R = 0.0475                                   # 발사관의 반지름
DX = 0.040                                   # 조준기와 손잡이가 발사관에서 더 떨어진 만큼(사수의 오른어깨가 들어갈 자리)
EYE = np.array([0.085 + DX, 1.200 + UP, -0.078])       # 접안 고무의 끝: 사수의 오른눈이 이 바로 뒤에 옴
GRIPS = np.array([[0.185 + DX, 0.962 + UP, 0.306], [-0.015 + DX, 0.962 + UP, 0.306]])     # 손잡이의 가운데: 왼손, 오른손
LEAN = 13.0                                  # 손잡이가 앞으로 누운 각(위쪽이 앞)
GAXIS = np.array([0.0, math.cos(math.radians(LEAN)), math.sin(math.radians(LEAN))])
SEAT = np.array([0.165, 0.432, -0.262])      # 안장 가운데의 윗면
ELEV = (-10.0, 65.0)                         # 오르내리는 범위(도)
OF = {'aim': 'gunner', 'radio': 'helper', 'look': 'helper'}   # 자세의 이름 -> 누구(tools/troops가 자기 사람들을 더함)
LEGS = (0.0, 120.0, -120.0)                  # 다리가 뻗은 방향(+z에서 +x로 잰 각)
REACH = 0.600                                # 다리 끝까지
