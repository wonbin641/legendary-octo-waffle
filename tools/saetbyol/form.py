"""지금 만드는 드론의 모양을 고릅니다: 환경 변수 SAETBYOL이 s4(샛별-4) 또는 s9(샛별-9). 발칸과 AN-2의 도구는 form이라는 이름으로 이것을 부릅니다."""
import os
import importlib
from geo import *

KIND = os.environ.get('SAETBYOL', 's4')
SHAPE = importlib.import_module(KIND + '_form')
NOSE, HULLS, WINGS, HINGE, CHART = SHAPE.NOSE, SHAPE.HULLS, SHAPE.WINGS, SHAPE.HINGE, SHAPE.CHART
CELL, MAP, AREA = CHART.CELL, CHART.size, CHART.areas
