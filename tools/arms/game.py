"""게임에 넣을 파일로: w/out/<총>_<r|l>[_low].bin, sleeve_<r|l>[_low].bin, 소매의 자리 rest.json, 그림 arm_col.png·arm_nrm.png"""
from arms import *
import os, sys
os.makedirs('w/out', exist_ok=True)
def join(parts):
    V, N, T, U_, A, F = [], [], [], [], [], []; k = 0
    for p in parts: V.append(p[0]); N.append(p[1]); T.append(p[2]); U_.append(p[3]); A.append(p[5] if len(p) > 5 else np.ones(len(p[0]))); F.append(p[4] + k); k += len(p[0])
    return [np.concatenate(x) for x in (V, N, T, U_, A, F)]
def write(fn, parts, w, fore=None):
    """fore: 자리마다 아래팔을 따라가는 만큼(손목이 꺾일 때 장갑의 끝이 소매 속에 남음). w: 접선의 손 방향(왼팔 -1; 조각마다 다르면 목록). 세모는 고도의 앞면(시계 방향)으로"""
    w = np.concatenate([np.full(len(p[0]), q, float) for p, q in zip(parts, w)]) if isinstance(w, (list, tuple)) else w
    V, N, T, U_, A, F = join(parts); a = ((V[F[:, 1]] - V[F[:, 0]])[:, None] * 0).sum(); n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); out = (n * N[F].mean(1)).sum(1); F = np.where((out > 0)[:, None], F[:, ::-1], F); ok = np.linalg.norm(n, axis=1) > 1e-12; F = F[ok]
    F = cache(F, len(V)); c = np.zeros((len(V), 4), np.uint8); c[:, 0] = np.clip(A * 255, 0, 255); c[:, 1] = 0 if fore is None else np.clip(fore(V) * 255 + .5, 0, 255); c[:, 3] = 255; uv = np.c_[U_[:, 0], 1 - U_[:, 1]]
    with open(fn, 'wb') as f: f.write(b'ARM1' + struct.pack('<ii', len(V), F.size)); f.write(V.astype('<f4').tobytes()); f.write(N.astype('<f4').tobytes()); f.write(np.c_[T, np.full(len(T), w) if np.isscalar(w) else w].astype('<f4').tobytes()); f.write(uv.astype('<f4').tobytes()); f.write(c.tobytes()); f.write(F.astype('<i4').tobytes())
    return len(V), len(F)
def cache(F, n):
    import meshoptimizer as mo; i = F.astype(np.uint32).ravel(); o = np.zeros_like(i); mo.optimize_vertex_cache(o, i, vertex_count=n); return o.reshape(-1, 3).astype(np.int64)
def with_arm(A, b, s):
    """손목 관절의 앞 1.8 cm부터 뒤 2.2 cm 사이에서 손을 따르다가 아래팔을 따름"""
    def f(V): z = ((V * (MX if s == 'L' else 1) - b) @ A)[:, 2]; k = np.clip((.018 - z) / .040, 0, 1); return k * k * (3 - 2 * k)
    return f
def one(g):
    V, F = ray.gun(g); gg = [(V, None, None, None, F)]; rest = {}; msg = [g]; full = {}
    for lo in (False, True):
        a, b = arm(g, 'R', lo), arm(g, 'L', lo)
        if not lo: full = {'R': a, 'L': b}
        for s, x, y in (('R', a, b), ('L', b, a)): P = shade_(x[0], gg + full['L' if s == 'R' else 'R'][0] + full[s][1], own=False if False else True); msg.append('%d점 %d면' % write('w/out/%s_%s%s.bin' % (g, s.lower(), '_low' if lo else ''), P, 1. if s == 'R' else -1., with_arm(x[2], x[3], s))); M_ = np.diag(MX) if s == 'L' else np.eye(3); rest[s] = ((M_ @ x[2] @ M_).tolist(), (M_ @ x[3]).tolist())
    print(*msg, flush=True); return g, rest
def longer(p, more=.21):
    """소매의 팔꿈치 끝에 거울에 비친 소매를 more m 이음(위팔: 재장전하며 팔을 뻗을 때 잘린 끝이 보이지 않게)"""
    v, n, t, u, f = p; z = v[:, 2].min(); e = v[:, 2] < z + .0022; v = v.copy(); v[e, 2] = z; F = f[(v[f][:, :, 2] < z + more).all(1)]; use = np.unique(F); at = np.full(len(v), -1); at[use] = np.arange(len(use)); m = np.array([1., 1, -1])
    V = v[use] * m + [0, 0, 2 * z]; return (v, n, t, u, f), (V, n[use] * m, t[use] * m, u[use], at[F][:, ::-1])
def sleeves():
    for lo in (False, True):
        x = arm('rifle', 'R', lo); A, b = x[2], x[3]; p = [((v - b) @ A, n @ A, t @ A, u, f) for v, n, t, u, f in x[1]]
        p = list(longer(p[0])); print('소매', write('w/out/sleeve_r%s.bin' % ('_low' if lo else ''), p, [1., -1.]), [np.round(x[0][:, 2].min(), 3) for x in p]); q = [(v * MX, n * MX, t * MX, u, f[:, ::-1]) for v, n, t, u, f in p]; write('w/out/sleeve_l%s.bin' % ('_low' if lo else ''), q, [-1., 1.])
def pictures():
    X = tex(); C, G, NX, A = X['C'], X['G'], X['NX'], X['A']; im = np.dstack([np.clip(C, 0, 1)[..., ::-1], np.clip(G, 0, 1)]); cv2.imwrite('w/out/arm_col.png', (im * 255 + .5).astype(np.uint8)); n = np.dstack([np.clip(A, 0, 1), np.clip(NX[..., 1] * .5 + .5, 0, 1), np.clip(NX[..., 0] * .5 + .5, 0, 1)]); N8 = (n * 255 + .5).astype(np.uint8); C8 = (im * 255 + .5).astype(np.uint8)
    cv2.imwrite('w/out/arm_nrm.png', N8); half = lambda a: cv2.resize(a, (1024, 1024), interpolation=cv2.INTER_AREA); cv2.imwrite('w/out/arm_col_s.png', half(C8)); cv2.imwrite('w/out/arm_nrm_s.png', half(N8))
    from PIL import Image
    for n_, q in (('arm_col', 93), ('arm_col_s', 90), ('arm_nrm_s', 92)): i = Image.open('w/out/%s.png' % n_); i.save('w/out/%s.webp' % n_, quality=q, method=6, exact=True)
    Image.open('w/out/arm_nrm.png').save('w/out/arm_nrm.webp', lossless=True, quality=100, method=6)
if __name__ == '__main__':
    from multiprocessing import Pool; sleeves()
    if '--sleeve' in sys.argv: sys.exit()
    pictures()
    if '--pics' in sys.argv: sys.exit()
    with Pool(2) as p: r = dict(p.map(one, ALL, chunksize=1))
    json.dump(r, open('w/out/rest.json', 'w'))
