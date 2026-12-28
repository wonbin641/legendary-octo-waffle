"""브리핑 지도(godot/scripts/final/coastmap.gd)의 선들: 땅(land.py)의 높이에서 물가, 모래사장의 끝, 언덕의 두 등고선을 떠서 상수로 찍습니다.

    $VENV/bin/python tools/coast/map.py

땅을 바꾸면 다시 돌려 나온 네 줄을 그 스크립트에 붙입니다(run.tscn -- --only=coastal 이 지도의 물가를 게임의 땅과 견줌).
"""
import numpy as np
import cv2
from scipy.ndimage import gaussian_filter
import land

X0, X1, Z0, Z1 = -128, 136, -174, 90      # 지도가 보여 주는 곳(coastmap.gd의 MID, HALF)보다 조금 넓게
STEP = .5

G = land.Coast()
x, z = np.meshgrid(np.arange(X0, X1, STEP), np.arange(Z0, Z1, STEP))
h = np.asarray(G.height(x, z)).reshape(x.shape)
h = gaussian_filter(h, 1.6 / STEP)


def lines(level, eps, least):
    m = (h > level).astype(np.uint8)
    m = np.pad(m, 1)
    out = []
    for c in cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0]:
        if cv2.contourArea(c) * STEP * STEP < least:
            continue
        p = cv2.approxPolyDP(c, eps / STEP, True)[:, 0, :] - 1
        out.append(np.stack([X0 + p[:, 0] * STEP, Z0 + p[:, 1] * STEP], 1))
    return out


for name, level, eps, least in (('LAND', 0.0, .9, 900), ('DUNE', 2.6, 1.2, 900), ('SLOPE', 8.0, .9, 200), ('TOP', 13.4, .8, 200)):
    L = lines(level, eps, least)
    print('const %s := [' % name + ', '.join('[' + ', '.join('%g, %g' % (a, b) for a, b in np.round(p)) + ']' for p in L) + ']')
r = G.road
r = r[(r[:, 0] > X0 - 8) & (r[:, 0] < X1 + 8)][::4]
print('const ROAD := [' + ', '.join('%g, %g' % (round(a), round(b)) for a, b, _ in r) + ']')
