"""His skin's two pictures (the body's and the head's) read point by point out of the owner's four: how it leans (the network's
   normals), what colour it has (the light taken out), what is cloth and what is skin. -> w/bake_body.npz, w/bake_head.npz"""
import numpy as np, cv2, pickle, sys, time, concurrent.futures as cf, numba as nb, scipy.sparse as sp, scipy.sparse.linalg as sl
import align as AL, fit as T, ras as R, dense as DN, comp as CP, cloth as CL
from place import W, O, REF
sys.modules['__main__'].Cut = CL.Cut
lin = lambda c: np.where(c <= .04045, c / 12.92, ((np.maximum(c, 0) + .055) / 1.055) ** 2.4); srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 1e-9, None) ** (1 / 2.4) - .055)
LUM = np.array([.2126, .7152, .0722], np.float32); unit = DN.unit
def sh_(n): x, y, z = n.T; return np.stack([np.ones_like(x), x, y, z, x * y, y * z, x * z, x * x - y * y, 3 * z * z - 1], 1)
@nb.njit(cache=True, fastmath=True, nogil=True)
def bil(im, x, y, out):
    h, w, c = im.shape
    for i in range(len(x)):
        u = min(max(x[i], 0.0), w - 1.001); v = min(max(y[i], 0.0), h - 1.001); a = int(u); b = int(v); fx = u - a; fy = v - b
        for k in range(c): out[i, k] = (im[b, a, k] * (1 - fx) + im[b, a + 1, k] * fx) * (1 - fy) + (im[b + 1, a, k] * (1 - fx) + im[b + 1, a + 1, k] * fx) * fy
def rd(im, x, y): o = np.empty((len(x), im.shape[2]), np.float32); bil(im, x.astype(np.float32), y.astype(np.float32), o); return o
def layout(lv):
    """the corners' places in the two pictures for the mesh cut lv times: (which picture, corners uv)"""
    U = pickle.load(open(W + 'uvs.pkl', 'rb')); keep = ~AL.BAG; n = len(keep); uv = np.zeros((n, 4, 2)); wh = np.zeros(n, int)
    for i, name in enumerate(('body', 'head')):
        for c, (m, q) in U[name].items(): uv[m] = q; wh[m] = i
    uv, wh = uv[keep], wh[keep]
    for _ in range(lv): uv = DN.cutuv(uv); wh = np.tile(wh, 4)
    return wh, uv
def lights(L, st, V, im):
    """each picture's light by its luminance, and how it tints the skin by where it leans; the broad tone of the skin as each has it"""
    P = L['P0']; n = len(P); A, d = DN.graph(L['E'], n); hl = L['hl']; t = lambda cm: np.clip((cm / 100 / hl) ** 2 / 2, .5, 9000); C = pickle.load(open(W + 'cloth.pkl', 'rb')); skin = C['ins'] < -.004; o = []
    for k in range(4):
        w, q = L['views'][k]; Y, M, cam = V[k]; B = np.einsum('vab,vbc->vac', M, L['Mi']); BT = np.linalg.inv(B).transpose(0, 2, 1).astype(np.float32); nv = unit(np.einsum('vab,vb->va', BT, L['N2'])); c = rd(im[k], q[:, 0], q[:, 1]); y = c @ LUM; g = (w > .06) & skin & (y > .004) & (rd(L['BM'][k], q[:, 0], q[:, 1])[:, 0] < .02); b = sh_(nv[g]); ww = w[g].copy(); x = None
        for it in range(14): Bw = b * ww[:, None]; x = np.linalg.solve(b.T @ Bw + .01 * ww.sum() * np.diag([0, .2, .2, .2, 1, 1, 1, 1, 1]), Bw.T @ y[g]); f = np.maximum(b @ x, .1 * np.median(y[g])); e = np.log(np.maximum(y[g], 1e-4) / f); ww = w[g] / (1 + (np.where(e > 0, e / .22, e / .45)) ** 2)
        m0 = np.median(b @ x); s = np.maximum(sh_(nv) @ x, .22 * m0); s = np.maximum(s, 1e-4); ch = c / np.maximum(y, 1e-3)[:, None]; lc = np.log(np.maximum(ch, .02)); b1 = np.c_[np.ones(g.sum()), nv[g], sh_(nv[g])[:, 4:]]; tn = []
        for a in range(3):   # (the tint: only its turning with the lean, its mean is the skin's own)
            wt = w[g].copy()
            for it in range(6): Bw = b1 * wt[:, None]; z = np.linalg.solve(b1.T @ Bw + .05 * wt.sum() * np.diag([0] + [1.] * 8), Bw.T @ lc[g, a]); e = lc[g, a] - b1 @ z; wt = w[g] / (1 + (e / .12) ** 2)
            tn.append(z)
        tn = np.array(tn).T; r = np.log(np.maximum(y, 1e-4) / s); gw = w * skin * np.exp(-np.clip(np.abs(r) - .5, 0, 9) * 3); lo = DN.heat(np.c_[r * gw, gw + 1e-7], A, d, t(5.)); lo = lo[:, 0] / lo[:, 1]; o.append(dict(x=x, m0=m0, tn=tn, lo=lo.astype(np.float32), BT=BT, b=(b1 @ tn).mean(0))); print('picture', T.VW[k], 'light', np.round(x / m0, 2), flush=True)
    return o, skin
def masked(L, k):
    """how well each point is seen in picture k: cloth only where he wears it, skin only where he does not (his back's picture has no cloth to go by)"""
    w, q = L['views'][k]; bm = rd(L['BM'][k], q[:, 0], q[:, 1])[:, 0]; return w.astype(float) * np.where(L['inc'] > 0, np.clip(bm * 1.6 - .3, 0, 1) * (T.VW[k] != 2), np.clip(1 - bm * 3, 0, 1))
def shares(L, A, d, t):
    """how much each picture has to say at each point (n, 8): the four of his own side, the four of his other side mirrored. The best seen has the
    word, the mirrored ones only where none shows his own side; they flow into each other over 6 mm and die away towards the edge of what each
    shows, for two that met there met as if cut with a knife. What is missing to 1 is filled from the skin about it"""
    mi = L['mir']; w = np.stack([masked(L, k) for k in range(4)], 1); a = w ** 3; g = .012 + .988 * np.clip(1 - a.sum(1) / .03, 0, 1); p = np.c_[a, a[mi] * g[:, None]]; p = p / np.maximum(p.sum(1), 1e-12)[:, None]; p = np.maximum(DN.heat(p, A, d, t(.6)), 0); v = np.clip(np.c_[w, w[mi]] / .35, 0, 1); return (p / np.maximum(p.sum(1), 1e-6)[:, None] * v * v * (3 - 2 * v)).astype(np.float32)
def fill(D, conf, A, d, hl, reach=.02):
    """D where conf (0..1) says it is known; elsewhere it goes on evenly from there and dies away over `reach` metres"""
    k = 3 * conf ** 2; M = sp.diags(d + k + (hl / reach) ** 2) - A; lu = sl.splu(M.tocsc(), permc_spec='MMD_AT_PLUS_A', diag_pivot_thresh=0., options=dict(SymmetricMode=True)); return lu.solve(k[:, None] * np.where(conf[:, None] > 0, D, 0))
def noise(shape, cell, seed): h, w = shape; r = np.random.default_rng(seed).random((h // cell + 3, w // cell + 3)).astype(np.float32); return cv2.resize(r, (w + cell, h + cell), interpolation=cv2.INTER_CUBIC)[:h, :w] - .5
def run(name, S, L, st, V, im, C, LI, skin):
    t0 = time.time(); wh, uv = layout(2); i = ('body', 'head').index(name); m = np.flatnonzero(wh == i); F = L['F'][m]; q = uv[m] * S; nq = len(F); P = np.c_[q.reshape(-1, 2) - .5, np.ones(nq * 4)]; id4 = np.arange(nq * 4).reshape(-1, 4); tid, _, bc = R.raster(P, R.tri(id4), S, S); g = tid >= 0; yy, xx = np.nonzero(g); tv = R.tri(F)[tid[g]]; b = np.c_[bc[g], 1 - bc[g].sum(1)].astype(np.float32); n = len(tv); print(name, S, n, 'texels', '%.0f s' % (time.time() - t0), flush=True)
    mi = L['mir']; bl = L['blend']; X = L['X'].astype(np.float32); P0 = L['P0'].astype(np.float32); N2 = L['N2'].astype(np.float32); NX = R.normals(L['X'], R.tri(L['F'])).astype(np.float32); out = dict(nrm=np.zeros((S, S, 3), np.float16), alb=np.zeros((S, S, 3), np.float16), det=np.zeros((S, S), np.float16), sk=np.zeros((S, S, 3), np.float16)); mean = np.array([np.log(np.maximum(np.median(l['m0']), 1e-4)) for l in LI])
    def part(a):
        z = slice(a, min(a + 400000, n)); f, u = tv[z], b[z]; ip = lambda q: np.einsum('mk,mk...->m...', u, q[f]); sn = np.zeros((len(f), 3), np.float32); sw = np.zeros(len(f), np.float32); sl = np.zeros(len(f), np.float32); sc = np.zeros((len(f), 3), np.float32); cw = np.zeros(len(f), np.float32)
        nb_ = unit(ip(bl['nb']))
        for side in (0, 1):
            fm = f if side == 0 else mi[f]; ipm = lambda q: np.einsum('mk,mk...->m...', u, q[fm]); fl = np.array([1, 1, 1], np.float32) if side == 0 else np.array([-1, 1, 1], np.float32); adn = []
            for k in range(4):
                w = ip(L['sh'][:, 4 * side + k]); on = w > .003
                if on.sum() < 10: continue
                w = w[on]; q2 = ipm(L['views'][k][1])[on]; bm = rd(L['BM'][k], q2[:, 0], q2[:, 1])[:, 0]; ic = ipm(L['inc'])[on]; w = w * np.where(ic > 0, np.clip(bm * 1.6 - .3, 0, 1) * (T.VW[k] != 2), np.clip(1 - bm * 3, 0, 1)); cn = rd(L['C'][k], q2[:, 0] * CP.S, q2[:, 1] * CP.S); ln = np.linalg.norm(cn, axis=1); w = w * (ln > .4); cn = unit(cn); cam = V[k][2]; nw = cn[:, :1] * cam.R[0] - cn[:, 1:2] * cam.R[1] - cn[:, 2:] * cam.R[2]; BTm = ipm(LI[k]['BT'])[on]; nm = unit(np.einsum('vba,vb->va', np.linalg.inv(BTm).transpose(0, 2, 1) * 0 + ipm(L['B'][k])[on], nw)); wa = w; adn.append((on, nm * fl * wa[:, None], wa))
                c = rd(im[k], q2[:, 0], q2[:, 1]); y = np.maximum(c @ LUM, 2e-4); s = np.maximum(sh_(unit(nw)) @ LI[k]['x'], .22 * LI[k]['m0']); r = np.log(y / s) - ipm(LI[k]['lo'])[on]; nv = unit(nw); t1 = np.c_[np.ones(len(nv)), nv, sh_(nv)[:, 4:]] @ LI[k]['tn'] - LI[k]['b']; lc = np.log(np.maximum(c / y[:, None], .03)) - t1 * .8; gl = np.clip(r / .5, 0, 1); wb = wa * (1 - .8 * gl); adn.append((on, None, (r * wa, lc * wb[:, None], wa, wb)))
            for on, nm, wa in adn:
                if nm is not None: sn[on] += nm; sw[on] += wa
                else: sl[on] += wa[0]; sc[on] += wa[1]; cw[on] += wa[3]
        nn = unit(sn + 1e-9); kr = np.clip(sw, 0, 1); seen = kr * ip(bl['fr']); a, bb = unit(ip(bl['a'])), unit(ip(bl['b'])); c = np.cross(a, bb); kk = (a * bb).sum(1)[:, None]; nn = unit(nn + np.cross(c, nn) + np.cross(c, np.cross(c, nn)) / np.maximum(1 + kk, .15)); nn = unit(nn * seen[:, None] + nb_ * (1 - seen)[:, None]); r = np.where(sw > 1e-7, sl / np.maximum(sw, 1e-9), 0) * kr + ip(bl['det']) * (1 - kr); hv = (kr * np.clip(cw / np.maximum(sw, 1e-9) * 5, 0, 1))[:, None]; lc = np.where(cw[:, None] > 1e-6, sc / np.maximum(cw, 1e-9)[:, None], 0) * hv + ip(bl['chroma']) * (1 - hv)
        return z, nn, r, lc, seen
    with cf.ThreadPoolExecutor(4) as ex:
        for z, nn, r, lc, seen in ex.map(part, range(0, n, 400000)): a, c = yy[z], xx[z]; out['nrm'][a, c] = nn; out['det'][a, c] = r; out['alb'][a, c] = lc; out['sk'][a, c, 0] = seen
    print(name, 'read %.0f s' % (time.time() - t0), flush=True); np.savez(W + 'bake_%s.npz' % name, tid=tid, bc=bc.astype(np.float16), faces=m, **out); return out
def ready():
    st = pickle.load(open(W + 'align3.pkl', 'rb')); L = pickle.load(open(W + 'carve2.pkl', 'rb')); V = [CP.posed(k, L, st) for k in range(4)]; L['B'] = [np.einsum('vab,vbc->vac', V[k][1], L['Mi']).astype(np.float32) for k in range(4)]; im = [lin(cv2.imread(REF + '%d.jpg' % v)[:, :, ::-1].astype(np.float32) / 255).astype(np.float32) for v in T.VW]; L['C'] = [np.load(W + 'comp%d.npy' % v).astype(np.float32) for v in T.VW]; L['BM'] = [cv2.GaussianBlur(cv2.dilate(cv2.imread(W + 'briefs%d.png' % v, 0), np.ones((5, 5), np.uint8)).astype(np.float32) / 255, (0, 0), 1.5)[:, :, None] for v in T.VW]; L['inc'] = pickle.load(open(W + 'cloth.pkl', 'rb'))['ins'].astype(np.float32); return st, L, V, im
if __name__ == '__main__':
    t0 = time.time(); st, L, V, im = ready(); LI, skin = lights(L, st, V, im); n = len(L['P0']); A, d = DN.graph(L['E'], n); hl = L['hl']; t = lambda cm: np.clip((cm / 100 / hl) ** 2 / 2, .5, 9000); mi = L['mir']; print('lights %.0f s' % (time.time() - t0), flush=True)
    # broad fields at the points: how the fused normals are to be turned, the skin's tone and hue
    sh = L['sh'] = shares(L, A, d, t); F = np.minimum(sh.sum(1), 1); s = np.zeros((n, 3)); G = np.zeros(n); H = np.zeros((n, 3)); DT = np.zeros(n); wg = np.zeros(n); wc = np.zeros(n); sr = np.zeros(n); sc = np.zeros((n, 3))
    for k in range(4):
        q = L['views'][k][1]; a = masked(L, k) ** 3; cam = V[k][2]; c = unit(rd(L['C'][k], q[:, 0] * CP.S, q[:, 1] * CP.S)); nw = c[:, :1] * cam.R[0] - c[:, 1:2] * cam.R[1] - c[:, 2:] * cam.R[2]; nm = unit(np.einsum('vba,vb->va', L['B'][k], nw)); col = rd(im[k], q[:, 0], q[:, 1]); y = np.maximum(col @ LUM, 2e-4); nv = unit(nw); r = np.log(y / np.maximum(sh_(nv) @ LI[k]['x'], .22 * LI[k]['m0'])); dt = np.clip(r - LI[k]['lo'], -1.2, .4); G += LI[k]['lo'] * a * skin; DT += dt * a * skin; wg += a * skin; ch = np.log(np.maximum(col / y[:, None], .03)) - (np.c_[np.ones(n), nv, sh_(nv)[:, 4:]] @ LI[k]['tn'] - LI[k]['b']) * .8; ac = a * skin * (1 - .8 * np.clip((r - LI[k]['lo']) / .5, 0, 1)); H += ch * ac[:, None]; wc += ac
        p, o = sh[:, k], sh[:, 4 + k]; s += nm * p[:, None] + (nm * [-1, 1, 1])[mi] * o[:, None]; sr += dt * p + dt[mi] * o; sc += ch * p[:, None] + ch[mi] * o[:, None]
    N = unit(s + 1e-12); fr = 1 - L['pt']; seen = F * fr; sc_ = DN.body_scale(L); NX = R.normals(L['X'], R.tri(L['F'])); hs = DN.heat(np.c_[N * seen[:, None], NX * seen[:, None], seen], A, d, np.clip((sc_ * .16 / hl) ** 2, 1, 4000)); a, b = unit(hs[:, :3]), unit(hs[:, 3:6])
    DT = DT + DT[mi]; G = G + G[mi]; wg = wg + wg[mi]; dl = DN.heat(np.c_[DT, wg + 1e-7], A, d, t(1.2)); det = dl[:, 0] / dl[:, 1]; H = H + H[mi]; wc = wc + wc[mi]; lo = DN.heat(np.c_[G, wg + 1e-7], A, d, t(3.)); tone = lo[:, 0] / lo[:, 1]; hc = DN.heat(np.c_[H, wc + 1e-7], A, d, t(2.5)); hue = hc[:, :3] / hc[:, 3:]; print('tone', np.round(np.percentile(tone[skin], [2, 25, 50, 75, 98]), 2), 'hue', np.round(np.exp(np.median(hue[skin], 0)), 2), '%.0f s' % (time.time() - t0), flush=True)
    # where no picture reaches, the lean, the shade and the hue go on from the skin about it and settle to the shape's own over 2 cm
    c = np.cross(a, b); kk = (a * b).sum(1)[:, None]; Nt = unit(N + np.cross(c, N) + np.cross(c, np.cross(c, N)) / np.maximum(1 + kk, .15)); nb_ = unit(NX + fill(Nt - NX, seen, A, d, hl)); fs = F * skin; iF = 1 / np.maximum(F, 1e-9); det = det + fill((sr * iF - det)[:, None], fs, A, d, hl)[:, 0]; hue = hue + fill(sc * iF[:, None] - hue, fs, A, d, hl)
    L['blend'] = dict(nb=nb_.astype(np.float32), fr=fr.astype(np.float32), a=a.astype(np.float32), b=b.astype(np.float32), chroma=hue.astype(np.float32), det=det.astype(np.float32)); pickle.dump(dict(tone=tone, hue=hue, skin=skin), open(W + 'tone.pkl', 'wb'))
    C = None
    for name, S in ((sys.argv[1], int(sys.argv[2])),) if len(sys.argv) > 2 else (('body', 2048), ('head', 2048)): run(name, S, L, st, V, im, C, LI, skin)
