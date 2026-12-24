"""이어 붙는 결 그림 한 장: 빨강·초록 주물과 페인트의 잔 요철(기울기), 파랑 벗겨짐의 무늬, 알파 먼지와 얼룩.

python grain.py 나올곳.png
"""
import sys
import numpy as np
from PIL import Image

N = 1024


def noise(rng, lo, hi, tilt):
    """주파수 lo..hi(그림 한 변의 물결 수)의 이어 붙는 잡음."""
    f = np.fft.fftfreq(N) * N
    r = np.hypot(*np.meshgrid(f, f))
    amp = np.where((r >= lo) & (r <= hi), np.maximum(r, 1e-9) ** -tilt, 0) * np.exp(-(r / hi) ** 4)
    a = np.fft.ifft2(np.fft.fft2(rng.normal(size=(N, N))) * amp).real
    return a / a.std()


def even(a):
    """값을 0..1에 고르게 퍼뜨림: 문턱값이 곧 넓이가 됨."""
    o = np.empty(a.size)
    o[np.argsort(a.ravel(), kind='stable')] = np.linspace(0, 1, a.size)
    return o.reshape(a.shape)


def blur(a, s):
    f = np.fft.fftfreq(N)
    r2 = f[:, None] ** 2 + f[None] ** 2
    return np.fft.ifft2(np.fft.fft2(a) * np.exp(-2 * np.pi ** 2 * s * s * r2)).real


def main(out):
    rng = np.random.default_rng(20)
    # 주물의 오돌토돌함: 둥근 알갱이와 더 큰 물결
    h = noise(rng, 20, 220, 0.9) + 0.55 * noise(rng, 6, 30, 0.8)
    pits = np.minimum(noise(rng, 40, 260, 0.4) + 1.6, 0) * 0.9
    h = blur(h + pits, 0.8)
    gy, gx = np.gradient(np.pad(h, 1, mode='wrap'))
    gx, gy = gx[1:-1, 1:-1], gy[1:-1, 1:-1]
    k = 0.22 / np.hypot(gx, gy).std()
    # 벗겨짐: 굵은 무늬에 잔 톱니, 긁힌 줄
    c = noise(rng, 5, 60, 1.1) + 0.55 * noise(rng, 60, 400, 0.6)
    s = np.zeros((N, N))
    for _ in range(170):
        x, y, a, l = rng.uniform(0, N), rng.uniform(0, N), rng.normal(0.4, 0.9), rng.uniform(30, 260)
        n = int(l * 2)
        t = np.linspace(0, 1, n)
        px = x + np.cos(a) * l * t + np.sin(t * 3) * rng.normal(0, 6)
        py = y + np.sin(a) * l * t
        s[py.astype(int) % N, px.astype(int) % N] = np.maximum(s[py.astype(int) % N, px.astype(int) % N], np.sin(t * np.pi) ** 0.5 * rng.uniform(0.5, 1))
    c = even(c + blur(s, 0.7) * 5.0)
    # 먼지와 얼룩: 구름 같은 큰 무늬에 세로로 흐른 자국
    d = noise(rng, 2, 40, 1.5) + 0.35 * noise(rng, 40, 300, 0.7)
    d = even(d)
    im = np.stack([np.clip(0.5 + gx * k, 0, 1), np.clip(0.5 + gy * k, 0, 1), c, d], -1)
    Image.fromarray((im * 255 + 0.5).astype(np.uint8), 'RGBA').save(out)
    print(out, im.mean((0, 1)).round(3), im.std((0, 1)).round(3))


if __name__ == '__main__':
    main(sys.argv[1])
