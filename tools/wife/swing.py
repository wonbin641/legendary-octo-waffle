"""How her tail of hair swings in the owner's films, for the takes (swing.py v1 v3; takes.py pack puts it in their last two columns).
   The game works the swing out as a hanging rope's (WifeArt.Rig.sway; _run here is the same, number for number: what is changed in one is changed in the other). A film's tail is flung wider than any rope: so where the
   tail is seen in a frame is read (dark, and off her head and her suit), and a push is sought, frame by frame, small and smooth, sideways and back as her head faces,
   with which the rope comes to lie there. Where the film shows no tail the rope is left to itself."""
import os, sys, re, json, struct, numpy as np, cv2
from numba import njit, prange, set_num_threads
from scipy.spatial.transform import Rotation
from scipy.ndimage import gaussian_filter1d
from place import *
cv2.setNumThreads(0); K = 25.5; HEAD = 5
REST = np.array([[float(x) for x in v.split(',')] for v in re.findall(r'Vector3\(([^)]*)\)', re.search(r'const REST[^\n]*', open(W + 'wifebones.gd').read()).group(0))])   # (WifeBones.REST)
SHUT = [(3, (0, .471, 0), (0, .560, .030), .052), (2, (-.137, .393, .022), (.137, .393, .022), .062), (2, (-.055, .40, .020), (-.055, .22, .040), .070), (2, (.055, .40, .020), (.055, .22, .040), .070), (7, (.137, .393, .022), (.270, .248, .025), .044), (31, (-.137, .393, .022), (-.270, .248, .025), .044), (5, (0, .612, .022), (0, .618, .030), .088)]   # (as in the game)
DRAG, RUB, HEAVE, STIFF = 2., 14., .5, 6.   # (as in the game: how soon it comes to rest, how much a joint takes the next along, how much more its own weight throws it than it would, how far down it the head is felt)
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1)); place = lambda m: (np.array(m, float) + [0, .8712, 0]) * K
class Tail:
    """her tail's joints as pack.py's locks() wrote them"""
    def __init__(s):
        f = open(W + 'wife_locks.bin', 'rb'); assert f.read(4) == b'LOCK'; n, w, nn, nc = struct.unpack('<4I', f.read(16)); f.seek(n * w * 16, 1); nd = np.frombuffer(f.read(nn * 12), np.float32).reshape(-1, 3).astype(float); b, m = np.frombuffer(f.read(nc * 8), np.uint32).reshape(-1, 2)[0]; s.band = np.frombuffer(f.read(12), np.float32).astype(float); s.m = int(m); s.n = nd[b:b + m]; s.seg = np.r_[[[0, 0, 0.]], np.diff(s.n, axis=0)]; s.long = np.linalg.norm(s.seg, axis=1); s.fix = 1 - sm(.5, STIFF, np.arange(m)) * .97; s.off = np.zeros((m, len(SHUT)))
        for q, (k, a, e, r) in enumerate(SHUT): a, e = place(a), place(e); at = s.n + REST[5]; t = np.clip(((at - a) @ (e - a)) / max(((e - a) ** 2).sum(), 1e-6), 0, 1); s.off[:, q] = np.minimum(r * K + .75, np.linalg.norm(at - (a + (e - a) * t[:, None]), axis=1) - .02)
        s.half = np.interp(np.arange(m), np.arange(14), [9, 12, 16, 21, 24, 26, 28, 29, 27, 23, 21, 16, 13, 10.])   # (half its breadth, dots of the film: nine tenths of what its own hairs take up)
@njit(cache=True)
def _rm(q): x, y, z, w = q; return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
@njit(cache=True)
def _yaw(M):
    fx, fz = M[0, 2], M[2, 2]
    if fx * fx + fz * fz <= .01: return M
    a = np.arctan2(fx, fz); c, s = np.cos(a), np.sin(a); return np.array([[c, 0., s], [0., 1., 0.], [-s, 0., c]])
@njit(cache=True)
def _way(j, M, Y, seg, fix, long): d = M @ seg[j] * fix[j] + Y @ seg[j] * (1 - fix[j]); return d * (long[j] / max(np.sqrt((d * d).sum()), 1e-5))
@njit(cache=True)
def _out(p, A, E, off):
    for z in range(len(A)):
        ea = E[z] - A[z]; w = p - (A[z] + ea * min(max(((p - A[z]) * ea).sum() / max((ea * ea).sum(), 1e-6), 0.), 1.)); r = off[z]; wl = np.sqrt((w * w).sum())
        if wl < r and wl > 1e-4: p = p + w * ((r - wl) / wl)
    return p
@njit(cache=True)
def _run(Q, O, A, E, nodes, seg, long, fix, off, push, dt, drag_, rub, heave, i0, i1, HP, HV, VR):
    """frames i0 to i1 of the swing, going on from what HP, HV, VR hold of the frame before; push: sideways and back, shares of what pulls it down"""
    m = len(nodes); eq = np.zeros((m, 3))
    for i in range(i0, i1):
        if i == 0:
            M = _rm(Q[0]); Y = _yaw(M); hp = np.zeros((m, 3)); hv = np.zeros((m, 3)); hp[0] = O[0] + M @ nodes[0]; vr = np.zeros(3)
            for j in range(1, m): hp[j] = _out(hp[j - 1] + _way(j, M, Y, seg, fix, long), A[0], E[0], off[j])
        else: hp = HP[i - 1].copy(); hv = HV[i - 1].copy(); vr = VR[i - 1].copy()
        k0 = max(i - 1, 0); o0 = O[k0]; go = np.zeros(3)
        if i == 1: go = (O[1] - O[0]) / dt; hp = hp + (O[1] - O[0]); hv[:] = go; o0 = O[1]   # (just hung, and she is on her way: it goes with her)
        steps = 90 if i == 0 else int(np.ceil(dt * 120 - .01)); dh = 1. / 120 if i == 0 else dt / steps; drag = np.exp(-drag_ * dh) * (.93 if i == 0 else 1.); q0 = Q[k0]; q1 = Q[i] if (Q[i] * q0).sum() >= 0 else -Q[i]
        for s in range(steps):
            k = (s + 1) / steps; qq = q0 * (1 - k) + q1 * k; qq = qq / np.sqrt((qq * qq).sum()); M = _rm(qq); Y = _yaw(M); e0 = o0 * (1 - k) + O[i] * k + M @ nodes[0]; v0 = (e0 - hp[0]) / dh; dv = (v0 - vr) * heave if i > 1 else np.zeros(3); dv = dv * min(1., 250. * .25 * dt / max(np.sqrt((dv * dv).sum()), 1e-9)); vr = v0; eq[0] = e0; hp[0] = e0; p2 = push[k0] * (1 - k) + push[i] * k; by = Y @ np.array([p2[0], 0., p2[1]]) * 250.
            for j in range(1, m): eq[j] = eq[j - 1] + _way(j, M, Y, seg, fix, long)
            u0 = np.zeros(3)
            for j in range(1, m):
                u = hp[j] - eq[j]; g = 250. / long[j]; a = (u0 - u) * (g * (m - j))
                if j < m - 1: a = a - (u - (hp[j + 1] - eq[j + 1])) * (g * (m - j - 1))
                a = a + ((hv[j - 1] if j > 1 else np.zeros(3)) + (hv[j + 1] if j < m - 1 else hv[j]) - hv[j] * 2.) * rub; f = min(j / 4., 1.); hv[j] = (hv[j] + (a + by * f) * dh - dv * f) * drag; u0 = u
            for j in range(1, m):
                was = hp[j].copy(); p = was + hv[j] * dh; d = p - hp[j - 1]; d = d / max(np.sqrt((d * d).sum()), 1e-5)
                if j > 1:   # (no joint bends by more than some fifty degrees)
                    b = (hp[j - 1] - hp[j - 2]) / long[j - 1]; co = (d * b).sum()
                    if co < .64: d = d + b * ((.64 - co) * 1.5); d = d / max(np.sqrt((d * d).sum()), 1e-5)
                free = hp[j - 1] + d * long[j]; p = _out(free, A[i], E[i], off[j])
                v = (free - was) / dh; ot = p - free; ol = np.sqrt((ot * ot).sum())
                if ol > 1e-5: ot = ot / ol; v = v - ot * min((v * ot).sum(), 0.); v = v * .96
                sp = np.sqrt((v * v).sum()); hv[j] = v * min(1., (220. if i > 0 else 40.) / max(sp, 1e-9)); hp[j] = p
        HP[i] = hp; HV[i] = hv; VR[i] = go if i == 1 else vr
@njit(cache=True)
def _cost(HP, half, R, at, f, S, nS, share, D, know, zb, hd, i0, i1, out):
    """frame by frame, in the film's dots: how far what is seen of the tail lies off the rope's, and how much of the rope is seen where the film has none"""
    m = HP.shape[1]; n = 40; X = np.zeros((n, 4))
    for i in range(i0, i1):
        for k in range(n):
            t = k * (m - 1) / (n - 1); j = min(int(t), m - 2); u = t - j; p = HP[i, j] * (1 - u) + HP[i, j + 1] * u - at[i]; q0 = p[0] * R[0, 0] + p[1] * R[1, 0] + p[2] * R[2, 0]; q1 = p[0] * R[0, 1] + p[1] * R[1, 1] + p[2] * R[2, 1]; q2 = p[0] * R[0, 2] + p[1] * R[1, 2] + p[2] * R[2, 2]; X[k, 0] = 360 + f * q0 / -q2; X[k, 1] = 640 - f * q1 / -q2; X[k, 2] = half[j] * (1 - u) + half[j + 1] * u; X[k, 3] = -q2
        e1 = 0.
        for a in range(nS[i]):
            b = 1e9
            for k in range(n): d = np.sqrt((S[i, a, 0] - X[k, 0]) ** 2 + (S[i, a, 1] - X[k, 1]) ** 2) - X[k, 2]; b = min(b, d)
            e1 += min(max(b, 0.), 60.)
        e1 = e1 / max(nS[i], 1) * share[i]; e2 = 0.
        for k in range(6, n):
            dx, dy = X[min(k + 1, n - 1), 0] - X[k - 1, 0], X[min(k + 1, n - 1), 1] - X[k - 1, 1]; dl = max(np.sqrt(dx * dx + dy * dy), 1e-6)
            for a in (-1., 0., 1.):   # (its middle, and its two edges)
                x, y = int(round(X[k, 0] - dy / dl * X[k, 2] * .9 * a)), int(round(X[k, 1] + dx / dl * X[k, 2] * .9 * a))
                if 0 <= x < 720 and 0 <= y < 640 and know[i, y, x] and X[k, 3] < zb[i, y, x] + 1.: e2 += min(D[i, y, x], 60.) * (1. if a == 0. else .7)
        out[i] = e1 + e2 / (n - 6)
@njit(cache=True, parallel=True)
def _all(Q, O, A, E, nodes, seg, long, fix, off, push, shake, dt, drag_, rub, heave, i0, i1, HP, HV, VR, half, R, at, f, S, nS, share, D, know, zb, hd, out):
    """the same, and again with it shaken a little: a swing that only just misses her shoulder would in the game, whose steps are not these to the last digit, be caught on it"""
    for k in prange(len(shake)): _run(Q, O, A, E, nodes, seg, long, fix, off, push + shake[k], dt, drag_, rub, heave, i0, i1, HP[k], HV[k], VR[k]); _cost(HP[k], half, R, at, f, S, nS, share, D, know, zb, hd, i0, i1, out[k])
class Film:
    def __init__(s, film):
        import posed as PD, ras
        s.film = film; s.t = Tail(); q = json.load(open(W + 'cams.json'))[film]; s.f = float(q['f']); a = float(q['pitch']); s.R = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]]); s.at = np.array(q['at'], float); F = s.F = len(s.at); D = {}
        for i in range(0, F, 80): D.update(PD.dump(','.join('%s:%d' % (film, k) for k in range(i, min(i + 80, F))), W + 'swing_%s.json' % film))
        D = [D['%s:%d' % (film, i)] for i in range(F)]; s.P = np.stack([d['P'] for d in D]); s.G = np.stack([d['G'] for d in D]); s.Q = Rotation.from_matrix(s.G[:, HEAD]).as_quat(); s.O = s.P[:, HEAD].copy(); on = lambda b, p: s.P[:, b] + np.einsum('nij,j->ni', s.G[:, b], place(p) - np.array(REST[b])); s.A = np.stack([on(k, a) for k, a, e, r in SHUT], 1); s.E = np.stack([on(k, e) for k, a, e, r in SHUT], 1)
        M = PD.Model(2, (0, 1, 2, 4)); cap = cv2.VideoCapture(W + '../vid/%s.mp4' % film); s.hd = s.lens(on(HEAD, (0, .612, .022)), np.arange(F)); bd = s.lens(s.P[:, HEAD] + np.einsum('nij,j->ni', s.G[:, HEAD], s.t.band), np.arange(F)); yy, xx = np.mgrid[:640, :720]; el = lambda r: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1,) * 2)
        s.S = np.zeros((F, 300, 2)); s.nS = np.zeros(F, int); s.share = np.zeros(F); s.D = np.full((F, 640, 720), 60., np.float32); s.know = np.zeros((F, 640, 720), bool); s.zb = np.zeros((F, 640, 720), np.float32); s.T = np.zeros((F, 640, 720), bool)
        for i in range(F):
            ok, a = cap.read(); X = M.at(D[i])[0]; tid, zb, _ = ras.raster(np.c_[s.lens(X[None], [i])[0], -((X - s.at[i]) @ s.R)[:, 2]], M.F, 720, 640); sf = np.where(tid >= 0, M.surf[M.F[np.maximum(tid, 0), 0]], -1); suit = np.isin(sf, (2, 4)).astype(np.uint8); body = (sf >= 0).astype(np.uint8); g = a[:640].astype(int); mx, mn = g.max(2), g.min(2); dk = (mx < 105) & (mx - mn < 40); d = np.stack([xx - s.hd[i, 0], yy - s.hd[i, 1]], -1); r = np.linalg.norm(d, axis=-1); fw = s.G[i, HEAD] @ [0, 0, 1.]; back = fw[2] < -.15
            no = cv2.dilate(suit, el(8)) > 0; edge = (cv2.dilate(body, el(6)) > 0) & ~(cv2.erode(body, el(5)) > 0); no |= edge | (r < 88)
            if not back: no |= body > 0   # (from the front what hangs behind her is not seen before her)
            b = bd[i] - s.hd[i]; lb = np.linalg.norm(b); near = (r < 128) & (d[..., 1] < 60)
            if lb > 30: near &= (d @ (b / lb)) < .5 * r
            no |= near | ((r < 190) & (d[..., 0] * np.sign(fw[0]) > 10) & (abs(fw[0]) > .5)); k = cv2.morphologyEx((dk & ~no).astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); sh = s.lens(s.P[i, [7, 31]][:, None], [i, i])[:, 0, 1].min(); n, l, st, c = cv2.connectedComponentsWithStats(k); T = np.isin(l, [q for q in range(1, n) if st[q, 4] > 45 and st[q, 1] < sh - 4 and not (st[q, 4] < 500 and st[q, 1] > sh - 26 and abs(c[q, 0] - s.hd[i, 0]) > 46) and not (st[q, 4] < 260 and np.linalg.norm(c[q] - s.hd[i]) < 160 and not back and c[q, 0] < s.hd[i, 0]) and c[q, 1] > s.hd[i, 1] - 50]); y, x = np.nonzero(T); w = np.linspace(0, len(x) - 1, min(len(x), 300)).astype(int); s.S[i, :len(w)] = np.c_[x, y][w]; s.nS[i] = len(w); s.share[i] = min(1., len(x) / 1500); s.T[i] = T; s.know[i] = ~no; s.zb[i] = zb
            if len(x): s.D[i] = np.minimum(cv2.distanceTransform((~T).astype(np.uint8), cv2.DIST_L2, 5), 60.)
        a = gaussian_filter1d(np.random.default_rng(7).normal(size=(F, 2)), 3., axis=0); a *= .05 / a.std(); s.shake = np.stack([a * 0, a, -a]); n = len(s.shake); s.HP = np.zeros((n, F, s.t.m, 3)); s.HV = np.zeros_like(s.HP); s.VR = np.zeros((n, F, 3)); s.c = np.zeros((n, F))
    def lens(s, X, i): q = (X - (s.at[i][:, None] if X.ndim == 3 else s.at[i])) @ s.R; return np.stack([360 + s.f * q[..., 0] / -q[..., 2], 640 - s.f * q[..., 1] / -q[..., 2]], -1)
    def run(s, push, i0=0, i1=None, par=None): t = s.t; p = par or (DRAG, RUB, HEAVE); i1 = i1 or s.F; _all(s.Q, s.O, s.A, s.E, t.n, t.seg, t.long, t.fix, t.off, push, s.shake, 1 / 24., *p, i0, i1, s.HP, s.HV, s.VR, t.half, s.R, s.at, s.f, s.S, s.nS, s.share, s.D, s.know, s.zb, s.hd, s.c); return s.c.mean(0)
    def solve(s, small=1.2, smooth=9., most=1.6, sweeps=5, log=print):
        """bumps of a push, broad ones first, each kept only if the whole comes nearer for it"""
        F = s.F; p = np.zeros((F, 2)); c = s.run(p).copy(); log(s.film, 'left to itself: %.2f dots off, worst frames %.0f' % (c.mean(), np.percentile(c, 97))); price = lambda q, a, b: small * (q[a:b] ** 2).sum() + smooth * (np.diff(q[max(a - 1, 0):b + 1], axis=0) ** 2).sum(); t = np.arange(F)
        for sweep in range(sweeps):
            for sg in (7., 4., 2.2, 1.3):
                for at in np.arange(0, F, sg):
                    b = np.exp(-((t - at) / sg) ** 2 / 2); b[b < .02] = 0; a0 = int(np.flatnonzero(b)[0]); a1 = min(int(at + 3 * sg) + 26, F); 
                    for ax in (0, 1):
                        for h in (.5, -.5, .2, -.2, .07, -.07):
                            q = p.copy(); q[:, ax] += b * h
                            if np.abs(q).max() > most: continue
                            old = c[a0:a1].sum() + price(p, a0, a1); keep = s.HP[:, a0:a1].copy(), s.HV[:, a0:a1].copy(), s.VR[:, a0:a1].copy(), s.c.copy(); n = s.run(q, a0, a1)
                            if n[a0:a1].sum() + price(q, a0, a1) < old - .05: p = q; c = s.run(p, a0, F).copy()   # (what comes after goes on from there)
                            else: s.HP[:, a0:a1], s.HV[:, a0:a1], s.VR[:, a0:a1], s.c[:] = keep
            log(s.film, 'sweep %d: %.2f dots off, worst frames %.0f (shaken a little %.2f); push most %.2f, half of the time under %.2f' % (sweep, s.c[0].mean(), np.percentile(s.c[0], 97), s.c[1:].mean(), np.abs(p).max(), np.median(np.abs(p).max(1))), flush=True)
        return p
if __name__ == '__main__':
    set_num_threads(int(os.environ.get('NUMBA_NUM_THREADS', 2)))
    for n in sys.argv[1:] or ('v1', 'v3'): s = Film(n); np.savez(W + 'swing_%s.npz' % n, push=s.solve())
