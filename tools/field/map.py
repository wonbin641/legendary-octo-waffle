"""걸어 다니는 강릉 공군 기지(보관한 맵)의 지도에 깔리는 항공 그림을 만듭니다: 게임 안에서 기지를 똑바로 위에서 찍은 그림(352 m를 1400픽셀에 담은 정사각형, 북쪽이 위)을
FieldMap.HALF(가운데에서 172 m)만큼 잘라, 그 위의 표시와 글씨가 읽히도록 조금 어둡고 옅게 해서 godot/art/field/map.webp로 적습니다.

    xvfb-run -a -s "-screen 0 1400x1400x24" godot --rendering-driver vulkan --resolution 1400x1400 --path godot res://tests/final_show.tscn -- \
        --stage=26 --nogun --gfx=high --map=<찍은 그림.png>
    python3 -I tools/field/map.py <찍은 그림.png>
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

SPAN, HALF, SIZE = 352.0, 172.0, 1024


def main(src: str) -> None:
    im = Image.open(src).convert("RGB")
    w, h = im.size
    assert w == h, "정사각형 그림이어야 합니다"
    e = w * (0.5 - HALF / SPAN)
    im = im.crop((round(e), round(e), round(w - e), round(h - e))).resize((SIZE, SIZE), Image.LANCZOS)
    im = im.filter(ImageFilter.UnsharpMask(radius=1.2, percent=70, threshold=2))
    a = np.asarray(im, np.float32) / 255.0
    grey = (a @ np.array([0.30, 0.59, 0.11], np.float32))[..., None]
    a = grey + (a - grey) * 0.72                       # 옅게
    a = np.clip(a, 0, 1) ** 1.12 * 0.80 + 0.015        # 어둡게: 흰 콘크리트가 표시를 삼키지 않게
    out = Path(__file__).resolve().parents[2] / "godot/art/field/map.webp"
    Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)).save(out, quality=86, method=6)
    print(out, out.stat().st_size // 1000, "kB", "가운데 밝기", round(float(a.mean()), 3))


if __name__ == "__main__":
    main(sys.argv[1])
