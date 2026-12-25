"""공수부대원의 옷감: 이어 붙는 얼룩무늬 한 장. python camo.py <나올 폴더>  ->  para_camo.png

둥글게 번진 갈색과 풀빛, 짙은 얼룩, 군데군데 마른 흙빛. 우리 군의 네모 무늬와 멀리서도 갈리도록 누런 갈색 쪽으로 잡았습니다.
빛깔과 얼룩의 크기만 정해 새로 만든 무늬입니다. 그림 한 장이 61 cm(신궁 군인의 camo.png와 같은 자)."""
import sys
import os
import cv2
import numpy as np
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'singung'))
import importlib.util
_f = importlib.util.spec_from_file_location('crewcamo', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'singung', 'camo.py'))
band_ = importlib.util.module_from_spec(_f)
_f.loader.exec_module(band_)
band = band_.band


def camo(seed=23, n=1024):
    rng = np.random.default_rng(seed)
    A = lambda lo, hi, ax=1.0: band(n, lo * n / 1024, hi * n / 1024, rng, ax)
    C = dict(base=(104, 92, 60), leaf=(66, 74, 43), brown=(86, 64, 41), dark=(38, 34, 25), sand=(150, 128, 86))
    o = np.zeros((n, n, 3), np.float32)
    o[:] = C['base']
    def lay(f, share, c, edge=0.085):
        q = np.quantile(f, 1 - share)
        k = np.clip((f - q) / (edge * f.std()) + 0.5, 0, 1)[..., None]
        o[:] = o * (1 - k) + np.array(C[c], np.float32) * k
    warp = 0.30 * A(16, 34)
    b = A(150, 250, 1.35)
    lay(b + 0.42 * A(62, 110) + warp, 0.40, 'leaf')
    g = A(140, 230, 1.5)
    lay(g - 0.25 * b + 0.40 * A(56, 100) + 0.24 * A(16, 32), 0.30, 'brown')
    d = A(110, 190, 1.6)
    lay(d + 0.55 * A(46, 84, 1.3) + 0.26 * A(14, 28), 0.135, 'dark', 0.06)
    s = A(90, 150, 1.7)
    lay(s - 0.55 * d + 0.55 * A(36, 64) + 0.30 * A(12, 24), 0.075, 'sand', 0.07)
    lay(A(26, 44, 1.2), 0.030, 'dark', 0.10)
    o *= (1 + 0.035 * A(3, 6) + 0.03 * A(60, 120))[..., None]
    return np.clip(o, 0, 255).astype(np.uint8)


if __name__ == '__main__':
    from PIL import Image
    c = camo()
    Image.fromarray(c).save(sys.argv[1] + '/para_camo.png', optimize=True)
    print('공수부대의 무늬 평균', c.reshape(-1, 3).mean(0).round(0))
