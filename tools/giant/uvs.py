"""Where each part of him lies in his two pictures: MakeHuman's own cuts, each made as large as it is worth (the feet stand
   before you, so they get more), packed afresh: the body in one square, the head with the bags of his mouth and eyes in another."""
import numpy as np, xatlas, cv2, sys, pickle
import human as H, align as AL
from place import W, O
def islands(): return AL.ISL
WORTH = {2: 1.0, 4: 1.35, 7: 1.35, 5: 1.5, 8: 1.5}   # the body: trunk and limbs, hands, feet
HEAD = {0: 1.0, 1: .45, 3: .4, 6: .4}                # the head: the skin, the bag of the mouth, the eyes' two
def dens():
    V, TX, F, FT, G = H.read(); g = H.group('body'); f, t = F[g], FT[g]; q = V[f]; a3 = .5 * np.linalg.norm(np.cross(q[:, 2] - q[:, 0], q[:, 3] - q[:, 1]), axis=1); u = TX[t]; d1 = u[:, 2] - u[:, 0]; d2 = u[:, 3] - u[:, 1]; a2 = .5 * np.abs(d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]); return {c: np.sqrt(a2[AL.ISL == c].sum() / a3[AL.ISL == c].sum()) for c in np.unique(AL.ISL)}
def pack(which, S, pad):
    V, TX, F, FT, G = H.read(); g = H.group('body'); t = FT[g]; dn = dens(); atlas = xatlas.Atlas(); parts = []
    for c, w in which.items():
        m = np.flatnonzero(AL.ISL == c); u, inv = np.unique(t[m].ravel(), return_inverse=True); q = inv.reshape(-1, 4); uv = (TX[u] * [1, 1] * w / dn[c]).astype(np.float32); tri = np.r_[q[:, :3], q[:, [0, 2, 3]]].astype(np.uint32); atlas.add_uv_mesh(uv, tri); parts.append((m, u, q, uv))
    lo, hi = 1.0, 4000.0; best = None; po = xatlas.PackOptions(); po.padding = pad; po.bruteForce = True; po.rotate_charts = True; po.resolution = S; po.create_image = False
    area = sum(.5 * np.abs(np.cross((p[3][p[2][:, 2]] - p[3][p[2][:, 0]]), (p[3][p[2][:, 3]] - p[3][p[2][:, 1]]))).sum() for p in parts); k = np.sqrt(S * S * .72 / area)
    for _ in range(9):   # (as large as goes into one square)
        at = xatlas.Atlas()
        for m, u, q, uv in parts: at.add_uv_mesh((uv * k).astype(np.float32), np.r_[q[:, :3], q[:, [0, 2, 3]]].astype(np.uint32))
        po.texels_per_unit = 1.0; at.generate(pack_options=po, verbose=False)
        if at.atlas_count == 1 and at.width <= S and at.height <= S: best = (k, at, at.width, at.height); lo = k; k = k * 1.03 if hi > 3999 else (k + hi) / 2
        else: hi = k; k = k * .96 if best is None else (lo + k) / 2
    k, at, w, h = best; out = {}
    for i, (m, u, q, uv) in enumerate(parts):
        vm, idx, nu = at[i]; a = (uv * k)[vm].astype(float); b = np.asarray(nu, float) * [w, h]; wt = np.ones(len(a))   # (where it was put, as one turn, size and shift of the whole part)
        for _ in range(40):
            ma, mb = (a * wt[:, None]).sum(0) / wt.sum(), (b * wt[:, None]).sum(0) / wt.sum(); C = ((b - mb) * wt[:, None]).T @ (a - ma); U, D, Vt = np.linalg.svd(C); Rm = U @ Vt; sc = D.sum() / (wt * ((a - ma) ** 2).sum(1)).sum(); r = np.linalg.norm(b - mb - (a - ma) @ Rm.T * sc, axis=1); wt = 1 / (1 + (r / .3) ** 2) ** 2
        pos = ((uv * k - ma) @ Rm.T * sc + mb) / S; out[list(which)[i]] = (m, pos[q]); area2 = .5 * np.abs(np.cross((pos[q][:, 2] - pos[q][:, 0]), (pos[q][:, 3] - pos[q][:, 1]))).sum(); print('  part', list(which)[i], 'texels a decimetre at 4096: %.0f' % (sc * k * list(which.values())[i] * 4096 / S), 'covers %.3f' % area2, 'fits', np.round(np.percentile(r, [50, 90]), 2), 'turned over' if np.linalg.det(Rm) < 0 else '')
    return out, k, area * k * k / S / S
if __name__ == '__main__':
    o = {}; res = {}
    for name, which, S, pad in (('body', WORTH, 512, 2), ('head', HEAD, 512, 3)):
        r, k, use = pack(which, S, pad); print(name, 'texels a decimetre %.0f of a side of %d, used %.2f' % (k, S, use), flush=True); res[name] = r; im = np.zeros((1024, 1024, 3), np.uint8)
        for i, (c, (m, uv)) in enumerate(r.items()):
            for p in uv: cv2.polylines(im, [(p * 1024).astype(np.int32)], True, [(90, 220, 160), (90, 160, 250), (250, 170, 90), (200, 120, 230), (120, 220, 240)][i % 5], 1)
        o[name] = im
    pickle.dump(res, open(W + 'uvs.pkl', 'wb')); cv2.imwrite(O + 'uvs.jpg', np.hstack([o['body'], o['head']]), [1, 85])
