"""최종장1의 바다 물결: 바람이 일으키는 물결의 크기 분포(필립스 분포)를 거꾸로 푼 것을, 이어 붙는 기울기 그림 한 장으로 만듭니다.

  python3 tools/airbase/sea.py godot/art/airbase/sea.webp

한 변이 48 m인 물결 조각(512x512). R, G = 가로와 세로의 기울기(0.5가 평평함, +-SLOPE), B = 물마루의 뾰족함(흰 물거품이 이는 자리), A는 없음.
게임(airbaseart.gd의 SEA)은 이 그림을 크기와 방향을 달리해 겹쳐 흘립니다.
"""
import sys, os
import numpy as np
from PIL import Image

L, N, SLOPE = 48.0, 512, 0.45


def main():
    dst = sys.argv[1]
    r = np.random.default_rng(3)
    k = 2 * np.pi * np.fft.fftfreq(N, L / N)
    kx, ky = np.meshgrid(k, k)
    kk = np.hypot(kx, ky); kk[0, 0] = 1
    g, U, w = 9.81, 6.2, np.radians(-62)
    big = U * U / g
    c = (kx * np.cos(w) + ky * np.sin(w)) / kk
    P = np.exp(-1 / (kk * big) ** 2) / kk ** 4 * (0.25 + 0.75 * c * c) * np.exp(-(kk * 0.10) ** 2)
    P[0, 0] = 0
    h = np.fft.ifft2(np.sqrt(P) * (r.normal(size=(N, N)) + 1j * r.normal(size=(N, N)))).real
    F = np.fft.fft2(h)
    sx = np.fft.ifft2(1j * kx * F).real; sy = np.fft.ifft2(1j * ky * F).real
    s = np.sqrt((sx ** 2 + sy ** 2).mean())
    m = 0.150 / s                                    # 고른 기울기: 바람이 조금 부는 바다
    sx *= m; sy *= m
    lap = -np.fft.ifft2(-(kk ** 2) * np.exp(-(kk * 0.35) ** 2) * F).real * m
    lap = np.clip((lap - np.percentile(lap, 50)) / (np.percentile(lap, 99.6) - np.percentile(lap, 50)), 0, 1)
    im = np.stack([0.5 + 0.5 * np.clip(sx / SLOPE, -1, 1), 0.5 + 0.5 * np.clip(sy / SLOPE, -1, 1), lap], -1)
    Image.fromarray((im * 255 + 0.5).astype(np.uint8)).save(dst, lossless=False, quality=92, method=6)
    print(dst, '%.0f KB' % (os.path.getsize(dst) / 1000), '기울기', sx.std().round(3), sy.std().round(3), '넘침', ((np.abs(sx) > SLOPE).mean() * 100).round(2), '%')


if __name__ == '__main__':
    main()
