"""The sky over the city he broke: a storm at dusk, heaped with clouds (puff.py's billows, a thousand of them, the farthest
   first), the sun behind it breaking through in one place, its light coming down in shafts. A strip of sky, 220 degrees
   round (its middle to the north, where he stands) and from 8 degrees under the horizon up to the zenith.
   -> w/giant_sky.webp"""
import numpy as np, cv2, concurrent.futures as cf
from place import W, O
import puff as PF
H, L = 1152, 2560; AZ = 220.0; LO = -8.0; PX = L / AZ
SUN = (-27.0, 46.0)                      # where it breaks through: degrees to the right of north, and up
def big(i): PF.S = 300; PF.N = 600; return PF.billow(i).astype(np.float32)
def run():
    rng = np.random.default_rng(12)
    with cf.ProcessPoolExecutor(4) as ex: B = list(ex.map(big, range(20, 34)))
    yy, xx = np.mgrid[0:H, 0:L].astype(np.float32); az = (xx + .5) / PX - AZ / 2; el = 90 - (yy + .5) / PX; el = el * (90 - LO) / (H / PX) + (90 - 90 * (90 - LO) / (H / PX)); ky = H / (90 - LO)
    ang = np.hypot((az - SUN[0]) * np.cos(np.radians(SUN[1])), el - SUN[1]); low = np.exp(-(np.maximum(el, 0) / 15) ** 1.2)[:, :, None]; op = np.exp(-(ang / 9.0) ** 2)[:, :, None]; wd = np.exp(-(ang / 30.0) ** 1.3)[:, :, None]
    C = np.array([.115, .080, .085]) + low * np.array([.95, .42, .12]) + wd * np.array([.42, .22, .08]) + op * np.array([1.5, 1.15, .62]); C = C.astype(np.float32); K = np.zeros((H, L), np.float32)
    n = 1000
    for j in range(n):
        t = j / n; e = 4 + 88 * t ** 1.35 + rng.normal() * 3; a = rng.uniform(-AZ / 2 - 8, AZ / 2 + 8); size = (12.5 + 30 * (max(e, 0) / 90) ** .8) * rng.uniform(.65, 1.35)
        ds = np.hypot((a - SUN[0]) * np.cos(np.radians(SUN[1])), e - SUN[1])
        if ds < 7 + size * .33 and rng.random() < .97: continue
        if e < 14 and rng.random() < .30: continue
        b = B[rng.integers(len(B))]; fl = rng.random() < .5; th = rng.uniform(-25, 25) + (0 if rng.random() < .5 else 180); w = int(size * PX * 1.25); h = int(size * ky * (.62 + .25 * e / 90)); im = b[:, ::-1] if fl else b
        M = cv2.getRotationMatrix2D((150, 150), th, 1.0); im = cv2.warpAffine(im, M, (300, 300)); im = cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA if w < 300 else cv2.INTER_CUBIC)
        nx = im[:, :, 2] * 2 - 1; ny = im[:, :, 1] * 2 - 1; nx = -nx if fl else nx; c, s = np.cos(np.radians(th)), np.sin(np.radians(th)); nx, ny = c * nx - s * ny, s * nx + c * ny; al = np.clip(im[:, :, 3], 0, 1); fold = im[:, :, 0]
        x0 = int((a + AZ / 2) * PX - w / 2); y0 = int((90 - e) * ky - h / 2); u0, v0 = max(-x0, 0), max(-y0, 0); u1, v1 = min(w, L - x0), min(h, H - y0)
        if u1 <= u0 or v1 <= v0: continue
        S = (slice(v0, v1), slice(u0, u1)); D = (slice(y0 + v0, y0 + v1), slice(x0 + u0, x0 + u1)); nx, ny, al, fold = nx[S], ny[S], al[S], fold[S]
        lx, ly = (SUN[0] - a), (SUN[1] - e); q = np.hypot(lx, ly) + 1e-3; lx, ly = lx / q, ly / q; near = np.exp(-ds / 33.0); lz = -.10 + .30 * near
        d = np.clip((nx * lx + ny * ly) * .80 + lz * np.sqrt(np.clip(1 - nx * nx - ny * ny, 0, 1)) + .16, 0, 1); d = d ** 1.5 * np.clip(.25 + 1.1 * fold, 0, 1.25); lo_ = np.exp(-max(e, 0) / 15)
        dark = np.array([.030, .024, .036]) * rng.uniform(.8, 1.3) + lo_ * np.array([.125, .048, .034]) + near * np.array([.085, .036, .016]); light = np.array([.140, .100, .108]) + near * np.array([1.40, .70, .23]) + lo_ * np.array([.75, .285, .085])
        c_ = dark + (light - dark) * d[:, :, None]; am = (al * .96)[:, :, None]; C[D] = C[D] * (1 - am) + c_ * am; K[D] = K[D] * (1 - am[:, :, 0]) + am[:, :, 0]
    # the shafts: what comes through the break, drawn out away from it, down
    s = 4; sxp, syp = (SUN[0] + AZ / 2) * PX / s, (90 - SUN[1]) * ky / s; src = np.clip(C.max(2) - .55, 0, 1.6) * np.exp(-(ang / 17) ** 2) * (1 - K * .75); sm = cv2.resize(src.astype(np.float32), (L // s, H // s), interpolation=cv2.INTER_AREA); y2, x2 = np.mgrid[0:H // s, 0:L // s].astype(np.float32); acc = np.zeros_like(sm)
    for i in range(110): k = 1 - i / 110 * .985; acc += cv2.remap(sm, sxp + (x2 - sxp) * k, syp + (y2 - syp) * k, cv2.INTER_LINEAR) * .99 ** i
    an = np.arctan2(y2 - syp, x2 - sxp); g = np.convolve(np.random.default_rng(3).normal(size=364), np.ones(5) / 5, 'valid') * 1.9 + .5; st = np.interp(an.ravel(), np.linspace(-np.pi, np.pi, 360), g.clip(0, 1.5)).reshape(an.shape); dd = np.hypot(y2 - syp, x2 - sxp) / PX * s
    ray = acc / 20 * st * np.clip((y2 - syp) / (ky / s * 10) + .25, 0, 1) * np.exp(-dd / 34); ray = cv2.resize(cv2.GaussianBlur(ray, (0, 0), 1.4), (L, H), interpolation=cv2.INTER_CUBIC); C = C + ray[:, :, None] * np.array([1.0, .64, .28]) * .85
    hz = np.clip((5.0 - el) / 8, 0, 1)[:, :, None]; C = np.maximum(C * (1 - hz) + np.array([.42, .205, .095]) * hz, 1e-5); C = C / (1 + C * .22); out = np.where(C < .0031308, C * 12.92, 1.055 * C ** (1 / 2.4) - .055).clip(0, 1)
    im = (out[:, :, ::-1] * 255 + .5).astype(np.uint8); cv2.imwrite(W + 'giant_sky.webp', im, [cv2.IMWRITE_WEBP_QUALITY, 90]); cv2.imwrite(O + 'sky.jpg', cv2.resize(im, (1280, 576), interpolation=cv2.INTER_AREA), [1, 88])
if __name__ == '__main__': run()
