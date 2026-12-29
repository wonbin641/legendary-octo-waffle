"""The five readings of her face's colour made one (colour.py): sharp things from the picture that sees them best, broad tone from all;
   her right side from her left where hair or the turn hides it; hair's and brows' places filled from about them. -> w/face_mix.npy"""
import warnings; warnings.filterwarnings('ignore')
import numpy as np, cv2, time
from place import *
import colour as C
TW, TH = C.TW, C.TH; MIDX = None
def blur(a, s):
    """a wide soft blur, quickly (through a small copy)"""
    k = max(1, int(s / 4)); h, w = a.shape[:2]; b = cv2.resize(a, (max(2, w // k), max(2, h // k)), interpolation=cv2.INTER_AREA); b = cv2.GaussianBlur(b, (0, 0), s / k); return cv2.resize(b, (w, h), interpolation=cv2.INTER_LINEAR) if k > 1 else b
def fill(a, w, steps=(3, 8, 20, 50, 120, 300, 700)):
    """colours spread into where w is nought"""
    o = a * w[..., None]; d = w.copy(); out = o.copy(); got = np.clip(w, 0, 1).copy()
    for s in steps:
        q, k = blur(o, s), blur(d, s); f = q / np.maximum(k, 1e-5)[..., None]; g = np.clip(k * 12, 0, 1) * (1 - got); out += f * g[..., None]; got += g
    return out / np.maximum(got, 1e-4)[..., None]
if __name__ == '__main__':
    t = time.time(); z = np.load(W + 'face_views.npz'); m = np.unpackbits(z['m'])[:TW * TH].reshape(TH, TW).astype(bool); K = dict(g=1., a=.8, d=.55, e=.5, f=.8); A, Wt = {}, {}
    for v in K:
        a = np.zeros((TH, TW, 3), np.float32); a[m] = z[v + 'a']; w = np.zeros((TH, TW), np.float32); w[m] = z[v + 'w']; l = a @ np.array([.3, .6, .1], np.float32); w *= np.clip((l - .06) / .08, 0, 1); w *= np.clip((a[..., 0] / np.maximum(a[..., 2], .01) - 1.05) / .15, 0, 1); A[v], Wt[v] = np.clip(a, 0, 1.2), w * K[v]
    # the broad tone: each reading first brought to the same one where they overlap
    base = None; big = {v: (blur(A[v] * Wt[v][..., None], 60), blur(Wt[v], 60)) for v in K}; s = sum(b[0] for b in big.values()); d = sum(b[1] for b in big.values()); tone = s / np.maximum(d, 1e-4)[..., None]; num = np.zeros((TH, TW, 3), np.float32); den = np.zeros((TH, TW), np.float32)
    for v in K: q, k = big[v]; own = q / np.maximum(k, 1e-4)[..., None]; r = np.clip(tone / np.maximum(own, .02), .6, 1.6); r = np.where((k > .01)[..., None], r, 1); w4 = Wt[v] ** 3; num += A[v] * r * w4[..., None]; den += w4
    a = num / np.maximum(den, 1e-6)[..., None]; w = np.clip(den / .02, 0, 1); print('mixed %.0f s' % (time.time() - t))
    # the other side: the picture is the same left and right about its middle
    P = np.load(W + 'atlas_mid.npy') if False else None; X = np.arange(TW); mid = 2 * 2043.6 - 1 * 0
    fl = lambda q: cv2.warpAffine(q, np.float32([[-1, 0, mid], [0, 1, 0]]), (TW, TH), flags=cv2.INTER_LINEAR); af, wf = fl(a), fl(w); left = X[None] < mid / 2; k = np.where(left, 0., .0) ; own = np.clip(w, 0, 1); wo = own * np.where(left, 1., .75); wm = np.clip(wf, 0, 1) * np.where(left, .15, .25) + (1 - own) * np.clip(wf, 0, 1); lo = lambda q, ww: blur(q * ww[..., None], 14) / np.maximum(blur(ww, 14), 1e-4)[..., None]; mix = (a * wo[..., None] + af * wm[..., None]) / np.maximum(wo + wm, 1e-5)[..., None]; w2 = np.clip(wo + wm, 0, 1); o = fill(mix, w2 * m); print('filled %.0f s' % (time.time() - t)); np.savez_compressed(W + 'face_mix.npz', a=(np.clip(o, 0, 1) * 65535).astype(np.uint16), w=(w2 * 255).astype(np.uint8), m=m); cv2.imwrite(O + 'mix.jpg', cv2.resize((C.srgb(np.clip(o, 0, 1)) * 255)[:, 900:3200, ::-1].astype(np.uint8), None, fx=.6, fy=.6, interpolation=cv2.INTER_AREA), [1, 90])
