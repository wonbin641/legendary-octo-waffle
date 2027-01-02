"""이어 붙는 칠의 잔 흠집 그림 한 장(한 변이 form.WEAR m): python wear.py 나올곳.png

주인의 그림에서 칠이 보이는 대로 눈으로 맞춤: 빨강 밝게 긁힌 가는 줄과 모래가 튄 점, 초록 어두운 얼룩점과 때, 파랑 위에서 아래로 흐른 빗물 자국(0.5가 없음).
발칸의 결 그림(vulcan_grain)이 두드러진 요철과 벗겨진 자리를 맡고, 이것은 그 위에 얹는 옅은 색의 차이만 맡습니다."""
import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from form import WEAR                                                  # noqa: E402

N = 1024
F = np.fft.fftfreq(N) * N


def noise(rng, lo, hi, tilt, stretch=1.0):
    """물결 수 lo..hi의 이어 붙는 잡음. stretch가 크면 세로로 길쭉함."""
    x, y = np.meshgrid(F, F * stretch)
    r = np.hypot(x, y)
    amp = np.where((r >= lo) & (r <= hi), np.maximum(r, 1e-9) ** -tilt, 0) * np.exp(-(r / hi) ** 4)
    a = np.fft.ifft2(np.fft.fft2(rng.normal(size=(N, N))) * amp).real
    return a / a.std()


def blur(a, s):
    r2 = (F[:, None] / N) ** 2 + (F[None] / N) ** 2
    return np.fft.ifft2(np.fft.fft2(a) * np.exp(-2 * np.pi ** 2 * s * s * r2)).real


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def lay(im, x, y, v):
    """점들을 네 칸에 나눠 놓음(이어 붙게). 겹치면 진한 것."""
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    f, g = x - i, y - j
    for a in (0, 1):
        for b in (0, 1):
            w = np.abs(1 - a - f) * np.abs(1 - b - g)
            np.maximum.at(im, ((j + b) % N, (i + a) % N), v * w)


def scratches(rng, n):
    """가는 줄: 거의 누운 것이 많고, 서거나 비스듬한 것이 조금. 끝으로 갈수록 옅어짐."""
    im = np.zeros((N, N))
    px = N / WEAR
    for _ in range(n):
        q = rng.random()
        a = rng.normal(0, 0.16) if q < 0.45 else (np.pi / 2 + rng.normal(0, 0.18) if q < 0.65 else rng.uniform(0, np.pi))
        l = np.clip(rng.gamma(1.5, 0.050), 0.014, 0.30) * px
        t = np.linspace(-1, 1, int(l * 2) + 2)
        bend = rng.normal(0, 0.016) * l
        u, v = t * l / 2, bend * t * t + rng.normal(0, 0.003) * l * np.sin(t * 5)
        x, y = rng.uniform(0, N, 2)
        k = rng.uniform(0.22, 1.0) ** 1.6 * (1 - t * t) ** 0.6 * (0.62 + 0.38 * np.sin(t * rng.uniform(4, 18) + rng.uniform(0, 6)))
        c = rng.random()
        for w, g in ((0.0, 1.0),) + (((1.0, 0.8),) if c < 0.40 else ()) + (((5.0, 0.6),) if c > 0.90 else ()):      # (굵은 줄, 나란한 두 줄)
            lay(im, x + u * np.cos(a) - (v + w) * np.sin(a), y + u * np.sin(a) + (v + w) * np.cos(a), k * g)
    return np.clip(im * 1.9, 0, 1)


def specks(rng, n, r0, r1, where):
    """점: 반지름 r0..r1 mm, where가 큰 데에 몰림."""
    im = np.zeros((N, N))
    p = where.ravel() / where.sum()
    at = rng.choice(N * N, n, p=p)
    px = N / WEAR / 1000
    for q in at:
        r = r0 * (r1 / r0) ** (rng.random() ** 2.2) * px
        m = int(r + 2)
        y, x = np.mgrid[-m:m + 1, -m:m + 1]
        e, a = rng.uniform(0.55, 1.0), rng.uniform(0, np.pi)
        d = np.hypot(x * np.cos(a) + y * np.sin(a), (y * np.cos(a) - x * np.sin(a)) / e)
        v = np.clip(r + 0.6 - d, 0, 1) * rng.uniform(0.30, 1.0)
        i, j = (np.arange(-m, m + 1) + q // N) % N, (np.arange(-m, m + 1) + q % N) % N
        k = np.ix_(i, j)
        im[k] = np.maximum(im[k], v)
    return im


def main(out):
    rng = np.random.default_rng(27)
    much = step(-0.6, 1.8, noise(rng, 2, 9, 1.0)) + 0.10                # (흠집이 모이는 데)
    lite = np.maximum(scratches(rng, 190) * (0.45 + 0.55 * step(0.1, 0.8, much)), 0.85 * specks(rng, 2300, 0.7, 3.4, much))
    dark = np.maximum(0.80 * specks(rng, 1500, 0.8, 4.2, much[::-1, ::-1]), 0.30 * step(0.6, 2.8, noise(rng, 10, 300, 1.0)))
    run = noise(rng, 5, 220, 0.75, 14.0) + 0.7 * noise(rng, 3, 40, 0.9, 9.0)      # (세로로 길쭉한 무늬: 빗물이 흐른 자국)
    im = np.stack([blur(lite, 0.45), blur(dark, 0.60), np.clip(0.5 + blur(run, 0.7) * 0.16, 0, 1)], -1)
    Image.fromarray(np.round(np.clip(im, 0, 1) * 255).astype(np.uint8)).save(out)
    print(out, im.mean((0, 1)).round(3), im.std((0, 1)).round(3))


if __name__ == '__main__':
    main(sys.argv[1])
