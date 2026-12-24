"""From what bake.py read to the two finished pictures: the skin's colour (its broad tone calmed, the fine kept, gleams left out),
   the cloth of his briefs with its band, hems, seams and stitches. -> w/tex_<name>.npz (alb linear, nrm in his own pose)"""
import numpy as np, cv2, pickle, sys, time
import bake as BK, ras as R, dense as DN, fit as T, cloth as CL
from place import W, O
sys.modules['__main__'].Cut = CL.Cut
YS = .335
def interp(L, Z, X): f = R.tri(L['F'][Z['faces']]); g = Z['tid'] >= 0; b = Z['bc'][g].astype(np.float32); b = np.c_[b, 1 - b.sum(1)]; return g, np.einsum('mk,mk...->m...', b, np.asarray(X, np.float32)[f[Z['tid'][g]]])
def grow(a, g, n=12):
    """the islands' colours carried out over their borders"""
    a = a.astype(np.float32).copy(); m = g.astype(np.float32)
    for _ in range(n):
        s = cv2.blur(a * m[:, :, None], (3, 3)); w = cv2.blur(m, (3, 3)); new = (m == 0) & (w > 1e-4); a[new] = s[new] / w[new][:, None]; m = np.maximum(m, new.astype(np.float32))
    return a
def fbm(P, f, seed, o=3):
    """soft noise in space (so that it goes on over the cuts)"""
    rg = np.random.default_rng(seed); r = np.zeros(len(P), np.float32); a = 1.0
    for i in range(o):
        for _ in range(3): k = rg.normal(size=3); k *= f * 6.283 * rg.uniform(.7, 1.3) / np.linalg.norm(k); r += a * np.sin(P @ k + rg.uniform(0, 6.28) + 1.7 * np.sin(P @ np.roll(k, 1) * .53 + rg.uniform(0, 6.28))).astype(np.float32)
        f *= 2.0; a *= .55
    return r / 4.0
def cloth(P, N, C):
    """the briefs at these points: how much cloth (0..1), its colour, its own small lean (added to N), all by the cut"""
    c = C['cut']; dw, dh = c.waist(P), c.hem(P); ins = np.minimum(dw, dh); a = np.clip(ins / .0016 + .5, 0, 1); ph = np.arctan2(P[:, 0], P[:, 2] - c.zc); up = np.array([0, 1., 0]); tu = DN.unit(up - N * (N @ up)[:, None]); ts = np.cross(tu, N); h = np.zeros(len(P)); base = np.array([.0640, .0690, .0700]); col = np.tile(base, (len(P), 1)).astype(np.float32); sm = lambda e0, e1, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - e0) / (e1 - e0), 0, 1))
    seam = lambda d, w: np.exp(-(d / w) ** 2)
    band = sm(-.001, .001, .040 - dw) * (dw > 0); r = np.hypot(P[:, 0], P[:, 2] - c.zc); arc = ph * .155   # (metres round him, about)
    # the band: ribbed down, a stitched groove under it; the hems: folded over, two rows of stitches
    hi = .0016 * band * (1 - .35 * np.clip(np.abs(dw - .020) / .020, 0, 1) ** 4); hh = sm(.0205, .0185, dh) * (1 - band); hi = hi + .0012 * hh; g1 = seam(dw - .0415, .0011) + seam(dh - .0200, .0010) * (1 - band); hi = hi - .0011 * g1; dash = lambda s, l: sm(.18, .3, np.abs((s / l) % 1 - .5) * -1 + .5)
    psi, _ = c.leg(np.c_[np.abs(P[:, 0]), P[:, 1:]]); al = psi * .095; st = seam(dw - .0365, .0007) * dash(arc, .0056) + seam(dw - .0385, .0007) * dash(arc + .0028, .0056) + (seam(dh - .0170, .0007) * dash(al, .0056) + seam(dh - .0145, .0007) * dash(al + .0028, .0056)) * (1 - band); hi = hi + .0005 * st
    # the seams: down the middle in front, two aslant beside it, one down each side, a short one in the band behind
    front = P[:, 2] > c.zc; x = np.abs(P[:, 0]); low = np.clip((dw - .04) / .10, 0, 1.3); sx = .072 - .030 * low ** 1.3; body = (1 - band) * np.clip(ins / .002, 0, 1); s0 = seam(P[:, 0], .0012) * front * body; s1 = (seam(x - sx, .0010) + seam(x - sx - .0085, .0010)) * front * body * (dh > .019); s2 = seam((np.abs(ph) - 1.62) * .165, .0011) * body; s3 = seam(P[:, 0], .0011) * (~front) * band; hi = hi - .0012 * (s0 + s1 + s2 + s3) + .0008 * (seam(x - sx - .0042, .0032) * front * body * (dh > .019) + seam(P[:, 0], .004) * front * body)
    st2 = ((seam(x - sx + .0022, .0007) + seam(x - sx - .0107, .0007)) * dash(P[:, 1], .0056) * front * body * (dh > .02)); hi = hi + .0004 * st2; st = st + st2; gr = s0 + s1 + s2 + s3 + g1
    wv = .5 + .5 * np.sin(arc / .0019 * 6.283) * np.sin(P[:, 1] / .0019 * 6.283); rib = np.sin(arc / .0030 * 6.283) * band; wear = fbm(P, 9., 5); col = col * (1 + .16 * band + .10 * hh + .10 * wear + .16 * (wv - .5) * (1 - band) + .14 * rib + .55 * st - .45 * np.clip(gr, 0, 1))[:, None]; edge = sm(.0022, 0, ins); col = col * (1 + .35 * edge)[:, None]
    return a.astype(np.float32), col.astype(np.float32), hi.astype(np.float32), ins
def hollows(L):
    """how sunk (-) or raised (+) each point lies among those about it, over 7 mm, 16 mm and 34 mm: the furrows between his muscles"""
    X, F = L['X'], L['F']; n = len(X); A, d = DN.graph(L['E'], n); N = R.normals(X, R.tri(F)); el = np.linalg.norm(X[L['E'][:, 0]] - X[L['E'][:, 1]], axis=1); hl = np.bincount(L['E'].ravel(), np.repeat(el, 2), n) / d; o = np.zeros(n)
    for cm, k, w in ((.7, 9., .30), (1.6, 9., .40), (3.4, 9., .45)): t = np.clip((cm / 100 / hl) ** 2 / 2, .3, 9000); h = ((X - DN.heat(X, A, d, t)) * N).sum(1) / (cm / 100); o += w * np.tanh(h * k)
    t = np.clip((.25 / 100 / hl) ** 2 / 2, .3, 9000); return DN.heat(o[:, None], A, d, t)[:, 0]
def finish(name, L, C, tone):
    Z = dict(np.load(W + 'bake_%s.npz' % name)); g, P = interp(L, Z, L['P0']); S = g.shape[0]; X = interp(L, Z, L['X'])[1]; n = DN.unit(Z['nrm'][g].astype(np.float32)); r = Z['det'][g].astype(np.float32); lc = Z['alb'][g].astype(np.float32); tn = interp(L, Z, tone['tone'])[1]; hue0 = interp(L, Z, tone['hue'])[1]; med = np.median(tone['hue'][tone['skin']], 0); med_t = np.median(tone['tone'][tone['skin']])
    pit = np.clip(interp(L, Z, L['pt'])[1] * 1.6, 0, 1); pit = pit * (P[:, 1] > 1.15); r = r * (1 - .92 * pit); tn = tn * (1 - .85 * pit) + med_t * .85 * pit; hue0 = hue0 * (1 - .7 * pit)[:, None] + med * (.7 * pit)[:, None]; lc = lc * (1 - .8 * pit)[:, None] + hue0 * (.8 * pit)[:, None]   # (under the arms the pictures hold only shade)
    hd = name == 'head'; d = np.where(r > 0, .16 * np.tanh(r / .16) * .75, -.62 * np.tanh(-r / .62) * .80); br = .40 * np.tanh((tn - med_t) / .45) * (.46 if hd else .55); cool = lambda q: q - np.array([-.45, .1, .9]) * (.92 * np.clip(q @ np.array([-.45, .1, .9]), 0, 9))[:, None]; soft = lambda q, k: k * np.tanh(q / k); lc = med + soft(cool(hue0 - med) * (.40 if hd else .62), .16) + soft(cool(lc - hue0) * .5, .14); ch = np.exp(lc); ch = ch / (ch @ BK.LUM)[:, None]; alb = ch * (YS * np.exp(br + d))[:, None]
    ho = interp(L, Z, L['hollow'])[1]; sk = np.clip((P[:, 1] - .10) / .12, .35, 1); alb = alb * np.exp(np.where(ho < 0, (.95 if not hd else .60) * ho, .22 * ho) * sk)[:, None]
    if name == 'body':
        near = (P[:, 1] > .70) & (P[:, 1] < 1.10) & (np.abs(P[:, 0]) < .30); W1 = interp(L, Z, L['W'][:, [i for i, q in enumerate(T.JN) if q[:2] in ('ha', 'fa', 'ua') or (q[0] == 'f' and q[1] in '12345')]].sum(1)[:, None])[1][:, 0]; near &= W1 < .3; ii = np.flatnonzero(near); a, col, hi, ins = cloth(P[ii], n[ii], C); H = np.zeros((S, S), np.float32); G = np.zeros((S, S), np.float32); yy, xx = np.nonzero(g); H[yy[ii], xx[ii]] = hi * a + .0022 * np.clip(ins / .003 + .5, 0, 1); A = np.zeros(len(P), np.float32); A[ii] = a; Hf = np.zeros(len(P), np.float32); Hf[ii] = H[yy[ii], xx[ii]]
        # the small heights' lean: by their change over the picture, laid on the surface there
        im = grow(np.dstack([H, *[np.zeros((S, S), np.float32)] * 2]), g)[:, :, 0]; XM = np.zeros((S, S, 3), np.float32); XM[g] = X; XM = grow(XM, g, 3); dx = lambda q: (np.roll(q, -1, 1) - np.roll(q, 1, 1)) / 2; dy = lambda q: (np.roll(q, -1, 0) - np.roll(q, 1, 0)) / 2; tu, tv = dx(XM)[g], dy(XM)[g]; hu, hv = dx(im)[g], dy(im)[g]; E, F_, G_ = (tu * tu).sum(1), (tu * tv).sum(1), (tv * tv).sum(1); D = np.maximum(E * G_ - F_ * F_, 1e-14); gu, gv = (G_ * hu - F_ * hv) / D, (E * hv - F_ * hu) / D; gr = tu * gu[:, None] + tv * gv[:, None]; ln = np.linalg.norm(gr, axis=1); gr = gr * np.minimum(1, 1.6 / np.maximum(ln, 1e-6))[:, None]; big = np.linalg.norm(tu, axis=1) + np.linalg.norm(tv, axis=1) < .02
        # under the cloth no skin shows: its folds keep half of what the pictures say, the muscles' lines go
        n = np.where((A > .01)[:, None] & big[:, None], DN.unit(n - gr), n); alb = alb * (1 - A[:, None]) + A[:, None] * 0; k = np.zeros((len(P), 3), np.float32); k[ii] = col; fold = np.exp(np.clip(r, -.5, .3) * .35); alb = alb + k * (A * fold)[:, None]; under = np.zeros(len(P), np.float32); under[ii] = np.exp(-np.clip(-ins, 0, 1) / .004) * (ins < 0); alb = alb * (1 - .45 * under)[:, None]; Z['cl'] = np.zeros((S, S), np.float16); Z['cl'][g] = A
    if hd: k = np.clip(interp(L, Z, L['lid'])[1], 0, 1); alb = alb * np.exp(-(k ** .8)[:, None] * np.array([.62, .86, .84]))   # (the sockets dark, as in the pictures and the films)
    out = np.zeros((S, S, 3), np.float32); out[g] = alb; nn = np.zeros((S, S, 3), np.float32); nn[g] = n; Z.update(alb=out, nrm=nn); np.savez(W + 'tex_%s.npz' % name, tid=Z['tid'], bc=Z['bc'], faces=Z['faces'], alb=out.astype(np.float16), nrm=nn.astype(np.float16), cl=Z.get('cl', np.zeros((1, 1))), seen=Z['sk'][:, :, 0]); print(name, 'albedo', np.round(BK.srgb(np.median(alb, 0)) * 255), np.round(BK.srgb(np.percentile(alb, [5, 95], axis=0)) * 255).tolist()); return Z
class Painted:
    """him drawn with his two pictures under a few lamps, as the game will about do it"""
    def __init__(s, L, Z): s.L = L; s.Z = Z; s.wh, s.uv = BK.layout(2); s.F3 = R.tri(L['F']); s.UV = R.tri(np.arange(len(s.uv) * 4).reshape(-1, 4)); s.im = [(grow(z['alb'], z['tid'] >= 0, 6).astype(np.float32), grow(z['nrm'], z['tid'] >= 0, 6).astype(np.float32)) for z in Z]
    def draw(s, cam, w, h, mode='lit', keyd=(-.45, .75, .6), X=None, parts=()):
        X = s.L['X'] if X is None else X; q = cam(X); tid, zb, bc = R.raster(q, s.F3, w, h); g = tid >= 0; b = np.c_[bc[g], 1 - bc[g].sum(1)].astype(np.float32); t = tid[g]; wh = np.tile(s.wh, 2)[t]; uv = np.einsum('mk,mkc->mc', b, s.uv.reshape(-1, 2)[s.UV[t]]); al = np.zeros((len(t), 3), np.float32); n = al.copy()
        for i in (0, 1):
            m = wh == i; S = s.im[i][0].shape[0]; al[m] = BK.rd(s.im[i][0], uv[m, 0] * S - .5, uv[m, 1] * S - .5); n[m] = BK.rd(s.im[i][1], uv[m, 0] * S - .5, uv[m, 1] * S - .5)
        n = DN.unit(n); P = np.einsum('mk,mkc->mc', b, X[s.F3[t]]); v = DN.unit(cam.eye - P); o = np.zeros((h, w, 3), np.float32)
        if mode == 'alb': c = al
        else:
            up = n[:, 1] * .5 + .5; c = al * (np.array([.16, .17, .19]) + up[:, None] * np.array([.26, .25, .25])); R3 = cam.R
            for d, k, sp in ((keyd, np.array([1.9, 1.82, 1.7]), .5), ((.9, .35, -.55), np.array([.55, .7, .95]), .5), ((-.95, .3, -.6), np.array([.45, .55, .75]), .5)):
                l = np.array(d, float); l = l[0] * R3[0] + l[1] * np.array([0, 1., 0]) - l[2] * R3[2] * [1, 0, 1]; l /= np.linalg.norm(l); nl = np.clip(n @ l, 0, 1); hf = DN.unit(v + l); nh = np.clip((n * hf).sum(1), 0, 1); vh = np.clip((v * hf).sum(1), 0, 1); a2 = .36 ** 4; dd = a2 / (3.1416 * (nh ** 2 * (a2 - 1) + 1) ** 2); fr = .035 + .965 * (1 - vh) ** 5; c = c + al * (k * nl[:, None]) * .8 + (k * (dd * fr * nl / np.maximum(4 * np.clip((n * v).sum(1), .15, 1) * np.maximum(nl, .15), .1))[:, None]) * sp
        o[g] = c; o[~g] = .02
        for V, F, col, gl in parts:
            F3 = R.tri(F); P2 = cam(V); t2, z2, b2 = R.raster(P2, F3, w, h); m = (t2 >= 0) & (z2 < zb); f = F3[t2[m]]; b_ = np.c_[b2[m], 1 - b2[m].sum(1)]; n = DN.unit(np.einsum('mk,mkc->mc', b_, R.normals(V, F3)[f])); al = np.einsum('mk,mkc->mc', b_, col[f]); P = np.einsum('mk,mkc->mc', b_, V[f]); v = DN.unit(cam.eye - P); l = keyd[0] * cam.R[0] + keyd[1] * np.array([0, 1., 0]) - keyd[2] * cam.R[2] * [1, 0, 1]; l /= np.linalg.norm(l); nl = np.clip(n @ l, 0, 1); hf = DN.unit(v + l); c = al * (.35 + 1.5 * nl)[:, None] + (gl * np.clip((n * hf).sum(1), 0, 1) ** 90)[:, None]; o[m] = c; zb[m] = z2[m]
        o[~(zb < 1e8)] = .02; return (np.clip(BK.srgb(o / (1 + .25 * o) * 1.15), 0, 1) * 255).astype(np.uint8)[:, :, ::-1]
def views(p, names, mode='lit'):
    import look as LK; a = []
    for n in names: e, at, f, w, h = LK.VIEWS[n]; a.append(p.draw(R.Cam(e, at, f, w / 2, h / 2), w, h, mode))
    return LK.row(a)
if __name__ == '__main__':
    t0 = time.time(); L = pickle.load(open(W + 'carve2.pkl', 'rb')); C = pickle.load(open(W + 'cloth.pkl', 'rb')); tone = pickle.load(open(W + 'tone.pkl', 'rb')); L['hollow'] = hollows(L); print('hollows', np.round(np.percentile(L['hollow'], [1, 10, 50, 90, 99]), 2), '%.0f s' % (time.time() - t0)); Z = [finish(n, L, C, tone) for n in ('body', 'head')]; print('%.0f s' % (time.time() - t0)); p = Painted(L, Z); cv2.imwrite(O + 't1.jpg', views(p, ('front', 'back', 'side', 'q')), [1, 88]); cv2.imwrite(O + 't2.jpg', views(p, ('front', 'back', 'side', 'q'), 'alb'), [1, 88]); cv2.imwrite(O + 't3.jpg', views(p, ('fc', 'fq', 'fs', 'fu')), [1, 90]); print('%.0f s' % (time.time() - t0))
