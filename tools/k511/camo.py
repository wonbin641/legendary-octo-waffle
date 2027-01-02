"""위장 무늬 지도: python camo.py 나올곳.png

camo.png는 면마다(form.AREA) 10 mm 칸에 네 가지 색(초록 0, 갈색 1, 검정 2, 흰모래색 3)의 번호를 적은 그림입니다. 주인의 그림(오른옆, 앞, 뒤, 위)에서 칠의 자리를 읽어 다듬은 것이고, 덮개나 부속에 가린 곳은 둘레와 어울리게 지어냈습니다.
왼옆은 그림이 없어 오른옆의 무늬를 앞뒤로 뒤집고 조금 휘게 해서 씁니다(진짜도 두 옆이 다릅니다). 지도에는 색의 자리만 부드러운 값으로 들어 있고(R 갈색, G 검정, B 흰모래색, 나머지 초록) 뿌린 듯한 경계는 게임의 셰이더가 그립니다."""
import os
import sys
import cv2
import numpy as np
from PIL import Image
from form import *

SOFT = 2.3                                                              # 뿌린 경계가 번지는 폭(칸)


def index():
    """-> 지도 전체의 색 번호."""
    a = np.array(Image.open(os.path.join(HERE, 'camo.png')))
    (x, y), w, h = AREA['car_r'][:3]
    r = a[y:y + h, x:x + w]
    v, u = np.mgrid[0:h, 0:w].astype(float)
    uu = (w - 1 - u) + 26 * np.sin(v / 31.0 + 0.6) + 14 * np.sin(u / 47.0)
    vv = v + 9 * np.sin(u / 38.0 + 1.0)
    (x, y), *_ = AREA['car_l']
    a[y:y + h, x:x + w] = r[np.clip(np.round(vv).astype(int), 0, h - 1), np.clip(np.round(uu).astype(int), 0, w - 1)]
    (x, y), w, h = AREA['car_b'][:3]                                    # 밑: 위의 것을 반으로 줄여(칸이 20 mm)
    (tx, ty), tw, th = AREA['car_t'][:3]
    a[y:y + h, x:x + w] = a[ty:ty + th, tx:tx + tw][::2, ::2][:h, :w]
    return a


def chart():
    """지도 한 장(0..1, 세 칸)."""
    a = index()
    out = np.zeros((MAP[1], MAP[0], 4), np.float32)
    out[..., 0] = 1
    eye = np.eye(4, dtype=np.float32)
    for (x, y), w, h, *_, c in AREA.values():
        P = eye[a[y:y + h, x:x + w]]
        s = SOFT * CELL / c
        e = P
        for i in range(4):                                              # (뾰족한 끝과 좁은 띠가 뭉툭해지지 않게 되돌려 놓고 다시 흐림)
            q = cv2.GaussianBlur(e, (0, 0), s, borderType=cv2.BORDER_REPLICATE)
            if i < 3:
                e = np.clip(e + 0.8 * (P - eye[q.argmax(-1)]), -0.6, 1.6)
        q = np.clip(q, 0, 1)
        out[y:y + h, x:x + w] = q / q.sum(-1, keepdims=True)
        # 면과 면 사이의 빈 줄까지 번지게
        out[y + h:y + h + 2, x:x + w] = out[y + h - 1, x:x + w]
        out[y:y + h, x + w:x + w + 2] = out[y:y + h, x + w - 1:x + w]
    return out[..., 1:]


if __name__ == '__main__':
    Image.fromarray(np.round(chart() * 255).astype(np.uint8)).save(sys.argv[1])
