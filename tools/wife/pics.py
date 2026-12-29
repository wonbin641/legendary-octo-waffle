"""Her pictures as the game reads them, out of w/: art/wife/wife_face.webp (4096 x 2048), wife_body.webp (4096 x 3328), what lies beside the colours
   (wife_face_aux: r how wet, g dark of the lids, b the eyes' inner corners; wife_body_aux: r gleam, g blood, b nails), how the skin leans
   (wife_body_bump), her eye (wife_eye), the panels and stitches of her shoes (wife_shoe). python pics.py <folder>"""
import sys, numpy as np, cv2, base as B, colour as C, bodypic as BP
from place import *
OUT = sys.argv[1].rstrip('/') + '/'
def put(name, bgr, q=95): cv2.imwrite(OUT + name + '.webp', bgr, [cv2.IMWRITE_WEBP_QUALITY, q]); print(name, bgr.shape, os.path.getsize(OUT + name + '.webp') // 1024, 'KiB')
import os
def lean(h, su, sv, k=1.):
    """a picture of how a surface leans (r, g: 128 = not at all) out of heights and how far one texel goes on it, the same unit"""
    gx = np.gradient(h, axis=1) / su; gy = np.gradient(h, axis=0) / sv; o = np.full(h.shape + (3,), 128, np.uint8); o[..., 2] = (np.clip(-gx * k, -1, 1) * 127 + 128).round(); o[..., 1] = (np.clip(-gy * k, -1, 1) * 127 + 128).round(); return o
if __name__ == '__main__':
    put('wife_face', cv2.imread(W + 'head_col.png'), 96); put('wife_face_aux', cv2.resize(cv2.imread(W + 'head_aux.png'), (2048, 1024), interpolation=cv2.INTER_AREA), 95)
    put('wife_body', cv2.imread(W + 'body_col.png'), 95); put('wife_body_aux', cv2.resize(cv2.imread(W + 'body_aux.png'), (2048, 1664), interpolation=cv2.INTER_AREA), 95); put('wife_eye', cv2.resize(cv2.imread(W + 'eye_col.png'), (1024, 1024), interpolation=cv2.INTER_AREA), 96)
    # how far a texel of the arms' picture goes on her skin: by its islands
    X, P, F, U, Q, _ = C.load(2); il = BP.islands()[Q]; hem = np.load(W + 'hem3.npy'); v = BP.visible(X, F, Q, hem) & (il != BP.HEAD) & (il != BP.MOUTH); uv, low = BP.places(U[v], il[v]); q = uv * [BP.BW, BP.BH]; f = F[v]; e3 = np.linalg.norm(X[f[:, 1]] - X[f[:, 0]], axis=1); e2 = np.linalg.norm(q[:, 1] - q[:, 0], axis=1); i2 = il[v]; mm = {}
    for i in (BP.TRUNK, BP.HANDR, BP.HANDL): m = (i2 == i) & ~low & (e2 > .5); mm[i] = np.median(e3[m] / e2[m]) * 1e3
    print('mm a texel', mm); y0 = int((1363.5 - 1008.) * (BP.BW - 28) / 1040. + 28); s = np.full((BP.BH, 1), mm[BP.TRUNK]); s[y0:] = (mm[BP.HANDR] + mm[BP.HANDL]) / 2; h = np.load(W + 'body_h.npy').astype(np.float32) / 100.; put('wife_body_bump', lean(cv2.GaussianBlur(h, (0, 0), .7), s, s, 2.), 92)
    # the shoes' panels: their relief beyond what the mesh has
    import shoe as SH; from scipy.ndimage import gaussian_filter as GF; Pn = SH.upper(2047, 1099)[0]; h = np.load(W + 'shoe_h.npz')['h'].astype(np.float32); su = np.maximum(np.linalg.norm(np.gradient(Pn, axis=1), axis=2), .02); sv = np.maximum(np.linalg.norm(np.gradient(Pn, axis=0), axis=2), .02); put('wife_shoe', cv2.resize(lean(h - GF(h, (14, 7), mode=('nearest', 'wrap')), su, sv, 1.), (2048, 1100), interpolation=cv2.INTER_LINEAR), 92)   # (an even number of rows: it is halved for the light form)
