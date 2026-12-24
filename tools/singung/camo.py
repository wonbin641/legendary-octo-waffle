"""두 군인이 함께 쓰는 이어 붙는 그림 두 장: python camo.py <나올 폴더>

  camo.png   화강암 빛깔의 네모 무늬(디지털). 네모 하나가 2.4 mm, 그림 한 장이 61 cm(256칸)
  cloth.png  천의 결: 빨강·초록 잔주름의 기울기, 파랑 올의 밝기. 그림 한 장이 30.7 cm
무늬는 사진 속 군복의 빛깔과 얼룩의 크기만 보고 새로 만든 것이지 옮겨 그린 것이 아닙니다."""
import sys
import cv2
import numpy as np

TILE, CELLS = 0.6144, 256


def band(n, lo, hi, rng, ax=1.0):
    """이어 붙는 잡음: 물결 길이가 lo~hi칸. 평균 0, 표준편차 1."""
    f = np.fft.fft2(rng.normal(size=(n, n)))
    y, x = np.meshgrid(np.fft.fftfreq(n), np.fft.fftfreq(n), indexing='ij')
    k = np.hypot(x * ax, y / ax)
    w = np.exp(-(np.log(np.maximum(k, 1e-9) * (lo * hi) ** 0.5) / np.log((hi / lo) ** 0.5 + 0.35)) ** 2)
    w[0, 0] = 0
    o = np.fft.ifft2(f * w).real
    return o / o.std()


def camo(seed=5):
    rng = np.random.default_rng(seed)
    n = CELLS
    A = lambda *a, **k: band(n, *a, rng, **k)
    step = lambda f, s: np.repeat(np.repeat(f[::s, ::s], s, 0), s, 1)[:n, :n]      # s칸짜리 덩이로
    dot = lambda k: rng.normal(size=(n, n)) * k
    top = lambda f, share: f > np.quantile(f, 1 - share)
    C = dict(mid=(74, 70, 57), base=(97, 92, 77), dark=(47, 46, 39), light=(125, 119, 102), pale=(166, 156, 128), rose=(186, 158, 131), rust=(92, 70, 55), olive=(80, 83, 57))
    o = np.zeros((n, n, 3))
    o[:] = C['base']
    big, mid, sml = A(34, 60, ax=1.18), A(13, 24, ax=1.12), A(5, 9, ax=1.1)
    o[top(step(0.45 * big + 0.8 * mid, 2) + 0.42 * sml + dot(0.30), 0.40)] = C['mid']
    b2, m2, s2 = A(30, 52, ax=1.25), A(9, 17, ax=1.15), A(4, 7)
    o[top(0.55 * A(28, 44) + 0.75 * step(A(8, 15), 2) + 0.4 * A(4, 7) + dot(0.30), 0.075)] = C['olive']
    dark = top(0.95 * b2 + 0.72 * step(m2, 2) + 0.34 * s2 + dot(0.26), 0.235)
    o[dark] = C['dark']
    b3, m3, s3 = A(26, 46), A(8, 14, ax=1.15), A(3.2, 6)
    lite = top(-0.55 * b2 + 0.35 * b3 + 0.85 * step(m3, 2) + 0.42 * s3 + dot(0.22), 0.180) & ~dark
    o[lite] = C['light']
    f = 0.75 * m3 - 0.35 * b2 + 0.85 * A(5, 9, ax=1.25) + dot(0.22)
    o[top(f, 0.058) & ~dark] = C['pale']
    o[top(0.55 * A(24, 40) + 0.55 * m3 + 0.7 * A(4, 8) + dot(0.34), 0.022) & ~dark] = C['rose']
    o[top(0.6 * A(26, 42) + 0.8 * A(6, 11) + dot(0.34), 0.040)] = C['rust']
    # 흩어진 낱칸: 큰 얼룩 속에 튀는 네모
    r = rng.random((n, n))
    for nm, s in (('dark', 0.010), ('light', 0.008), ('mid', 0.012), ('pale', 0.002)):
        k = r < s
        o[k] = C[nm]
        r = np.where(k, 2, r - s)
    im = np.repeat(np.repeat(o, 4, 0), 4, 1).astype(np.uint8)
    # 천에 찍힌 물감처럼 가장자리만 아주 조금 번지게(이어 붙는 채로)
    p = np.pad(im, ((8, 8), (8, 8), (0, 0)), mode='wrap').astype(np.float32)
    p = cv2.GaussianBlur(p, (0, 0), 0.55)[8:-8, 8:-8]
    return (p + 0.5).astype(np.uint8)


def cloth(seed=8, n=512):
    rng = np.random.default_rng(seed)
    A = lambda *a, **k: band(n, *a, rng, **k)
    px = TILE / 2 / n
    # 잔주름: 날이 선 등성이 여러 겹
    ridge = lambda f, w: np.exp(-(f / w) ** 2)
    here = lambda: 1 / (1 + np.exp(-3.2 * (A(60, 130) - 0.35)))           # 주름은 군데군데
    h = 0.00095 * ridge(A(70, 120, ax=2.1), 0.30) * here() + 0.00085 * ridge(A(60, 110, ax=0.48), 0.30) * here() + 0.00060 * ridge(A(34, 60, ax=1.35), 0.32) * here() + 0.00026 * A(24, 46) + 0.00004 * A(7, 12)
    pad = 16
    H = np.pad(h, pad, mode='wrap').astype(np.float32)
    H = cv2.GaussianBlur(H, (0, 0), 1.1)
    gx = (cv2.Sobel(H, cv2.CV_32F, 1, 0, ksize=3) / 8 / px)[pad:-pad, pad:-pad]
    gy = (cv2.Sobel(H, cv2.CV_32F, 0, 1, ksize=3) / 8 / px)[pad:-pad, pad:-pad]
    # 올: 가늘고 고르지 않은 실, 5 mm마다 굵은 올(찢어짐을 막는 격자)
    t = 0.5 + 0.055 * A(2.0, 3.2, ax=6) + 0.055 * A(2.0, 3.2, ax=1 / 6) + 0.03 * A(20, 40)
    y, x = np.mgrid[0:n, 0:n]
    g = (x % 8 == 0) | (y % 8 == 0)
    t = t + 0.055 * g
    o = np.stack([0.5 + gx * 1.6, 0.5 + gy * 1.6, t], -1)
    return (np.clip(o, 0, 1) * 255 + 0.5).astype(np.uint8), np.abs(gx).mean()


if __name__ == '__main__':
    from PIL import Image
    c = camo()
    Image.fromarray(c).save(sys.argv[1] + '/camo.png', optimize=True)
    f, s = cloth()
    Image.fromarray(f).save(sys.argv[1] + '/cloth.png', optimize=True)
    import os
    print('무늬', os.path.getsize(sys.argv[1] + '/camo.png') // 1000, 'KB 평균', c.reshape(-1, 3).mean(0).round(0), ' 결', os.path.getsize(sys.argv[1] + '/cloth.png') // 1000, 'KB 기울기 %.3f' % s)
