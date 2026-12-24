"""털의 그림: 이어 붙는 한 칸(0.2 단위) 안에 털 사천여 올을 심어요. 빨강은 그 자리를 덮은 털이 어디까지 올라오는지(0~1), 초록은 올마다의 색 차이, 파랑은 뭉친 정도.
python fur.py <나갈 그림.webp>"""
import sys, numpy as np, cv2
N = 512; K = 66
def noise(r, k):
    """이어 붙는 부드러운 잡음 (0~1)"""
    g = r.random((k, k)); g = np.pad(g, ((2, 3), (2, 3)), mode='wrap'); s = N / k; c = (np.arange(N) + 0.5) / s + 1.5; v = cv2.remap(g.astype(np.float32), *np.meshgrid(c.astype(np.float32), c.astype(np.float32)), cv2.INTER_CUBIC); return (v - v.min()) / (v.max() - v.min())
def main(out):
    r = np.random.default_rng(41); clump = 0.6 * noise(r, 9) + 0.4 * noise(r, 17); gy, gx = np.gradient(cv2.GaussianBlur(np.tile(clump, (3, 3)).astype(np.float32), (0, 0), 6)[N:2 * N, N:2 * N]); L = np.hypot(gx, gy).max(); H = np.zeros((N, N), np.float32); G = np.zeros((N, N), np.float32); cell = N / K; yy, xx = np.mgrid[-14:15, -14:15].astype(np.float32); n = 0
    seeds = [((i + 0.5 + r.uniform(-0.48, 0.48)) * cell, (j + 0.5 + r.uniform(-0.48, 0.48)) * cell) for i in range(K) for j in range(K)]
    for x, y in seeds:
        i, j = int(y) % N, int(x) % N; top = float(np.clip(0.60 + 0.30 * clump[i, j] + r.normal(0, 0.09), 0.3, 1.0)); lean = np.array([gx[i, j], gy[i, j]]) / L * 8.0 + r.normal(0, 1.5, 2); r0 = r.uniform(3.2, 4.6); g = r.random(); n += 1
        for h in np.linspace(0.05, 1.0, 20) * top:   # (뿌리에서 끝까지 스무 토막: 가늘어지며 뭉친 쪽으로 기울어요)
            c = np.array([x, y]) + lean * (h / top) ** 1.6; w = r0 * (1 - (h / top) ** 1.7) ** 0.75 + 0.35; ci, cj = int(np.floor(c[1])), int(np.floor(c[0])); d = np.hypot(xx - (c[0] - cj - 0.5), yy - (c[1] - ci - 0.5)); v = h * np.clip(w - d + 0.5, 0, 1); a = np.ix_((ci + np.arange(-14, 15)) % N, (cj + np.arange(-14, 15)) % N); o = H[a]; m = v > o; H[a] = np.where(m, v, o); s = G[a]; G[a] = np.where(m, g, s)
    im = np.stack([clump, G, H], -1); cv2.imwrite(out, (im * 255 + 0.5).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 101]); print(n, 'hairs, mean height', H.mean().round(3), 'covered', (H > 0.05).mean().round(3))
if __name__ == '__main__': main(sys.argv[1])
