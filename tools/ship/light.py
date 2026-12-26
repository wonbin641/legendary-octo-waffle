"""the ship's light maps: the pieces' charts packed onto pictures, every texel's place in the ship found, the light traced (bake.cpp), its
noise taken out (Open Image Denoise, which comes with bpy), the edges filled."""
import ctypes, os, struct, subprocess, sys, tempfile, time
import numpy as np
import numba as nb
from kit import *

def lin(h):
    c = np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0; return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def srgb(y): y = np.clip(y, 0, 1); return np.where(y <= .0031308, y * 12.92, 1.055 * y ** (1 / 2.4) - .055)
# the materials' colours (sRGB), the owner's corridor's: wall c8922e, frame 3b2516, floor 5a3a22, leather 8a4b20, brass d9a441
COLOR = dict(gold='c8922e', frame='3b2516', floor='6f5038', leather='8a4b20', brass='d9a441', ceil='2c1b10', copper='a0622f', dark='0a0604', glow='ffffff', screen='1a120a', runner='5e4430', cream='e8d8b0', face='c08c30', space='05070c', wood='8f5c30')
SOFT = 0.30   # (how far the walls' colour is let go on what they send on: the light of a gold room, not of a red one)
def albedo():
    out = []
    for m in MATS:
        c = lin(COLOR[m]); g = float(c @ (.3, .59, .11)); out.append(c * (1 - SOFT) + g * SOFT if m not in ('glow', 'space') else c * 0)
    a = np.array(out); a[BRASS] *= 0.7; a[COPPER] *= 0.7; return a
def aces(c, e=1.12):
    A = np.array([[.59719, .35458, .04823], [.076, .90834, .01566], [.0284, .13383, .83777]]); B = np.array([[1.60475, -.53108, -.07367], [-.10208, 1.10813, -.00605], [-.00327, -.07276, 1.07602]])
    x = np.maximum(np.asarray(c), 0) * (e / .6) @ A.T; return srgb(np.clip((x * (x + .0245786) - .000090537) / (x * (.983729 * x + .432951) + .238081) @ B.T, 0, 1))

class Slot: __slots__ = ('x', 'y', 'w', 'h', 'turn')
def _pack(items, width):
    """items: (height, width, what it is); a skyline: each goes where its top comes lowest. {what: (x, y)}, the height"""
    from numpy.lib.stride_tricks import sliding_window_view
    sky = np.zeros(width, int); out = {}
    for h, w, k in sorted(items, key=lambda t: (-t[0], -t[1])):
        if w > width: raise ValueError('wider than the picture: %s %d' % (k, w))
        top = sliding_window_view(sky, w).max(1); x = int(top.argmin()); y = int(top[x]); sky[x:x + w] = y + h; out[k] = (x, y)
    return out, int(sky.max())
def layout(kits, width, gap=2, many={}):
    """kits: {name: Kit}; many: {name: how many places it stands in}: each has a patch of its own, all laid out alike. Returns {name: [Slot]}
    (a slot's x, y: its first texel inside the gap; w, h: its texels), the height, and {name: [how far each copy's patch is from the first's]}"""
    items = []; inner = {}; size = {}
    for name, K in kits.items():
        q = [(max(2, int(math.ceil(c.h / c.dens[1])) + 1) + 2 * gap, max(2, int(math.ceil(c.w / c.dens[0])) + 1) + 2 * gap, (name, i)) for i, c in enumerate(K.charts)]; size.update({k: (w, h) for h, w, k in q})
        if many.get(name, 1) < 2: items += q; continue
        area = sum(h * w for h, w, _ in q); least = max(w for _, w, _ in q); best = None
        for f in np.linspace(0.6, 2.4, 25):
            wb = min(width, max(least, int(math.sqrt(area) * f))); pos, hb = _pack(q, wb)
            if best is None or wb * hb < best[1] * best[2]: best = (pos, wb, hb)
        inner[name] = best[0]; items += [(best[2], best[1], (name, 'copy', j)) for j in range(many[name])]
    pos, H = _pack(items, width); out = {}; spots = {}
    for name, K in kits.items():
        o = pos[(name, 'copy', 0)] if name in inner else (0, 0); spots[name] = [(pos[(name, 'copy', j)][0] - o[0], pos[(name, 'copy', j)][1] - o[1]) for j in range(many[name])] if name in inner else [(0, 0)]; out[name] = []
        for i in range(len(K.charts)): x, y = (inner[name] if name in inner else pos)[(name, i)]; w, h = size[(name, i)]; s = Slot(); s.x, s.y, s.w, s.h, s.turn = o[0] + x + gap, o[1] + y + gap, w - 2 * gap, h - 2 * gap, False; out[name].append(s)
    return out, H, spots

def place(K, slots):
    """each patch's points on the picture, in texels (a texel's middle at .5)"""
    for p in K.parts:
        c = K.charts[p['chart']]; s = slots[p['chart']]; q = p['cs'] * ((s.w - 1) / c.w, (s.h - 1) / c.h)
        p['lm'] = np.stack([s.x + 0.5 + np.clip(q[:, 0], 0, s.w - 1), s.y + 0.5 + np.clip(q[:, 1], 0, s.h - 1)], -1)

@nb.njit(cache=True)
def _raster(L, P, N, T, tn, W, H, idx, hgt, oP, oN, oU, oV, face):
    """the points of the picture each triangle covers: the uppermost along its chart's own normal wins"""
    for t in range(len(T)):
        a, b, c = T[t]; x0, y0 = L[a]; x1, y1 = L[b]; x2, y2 = L[c]; d = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if abs(d) < 1e-9: continue
        i0 = max(0, int(np.floor(min(x0, x1, x2) - 0.5))); i1 = min(W - 1, int(np.ceil(max(x0, x1, x2)))); j0 = max(0, int(np.floor(min(y0, y1, y2) - 0.5))); j1 = min(H - 1, int(np.ceil(max(y0, y1, y2))))
        e1 = P[b] - P[a]; e2 = P[c] - P[a]
        dux = (y2 - y0) / d; duy = -(x2 - x0) / d; dvx = -(y1 - y0) / d; dvy = (x1 - x0) / d
        for j in range(j0, j1 + 1):
            for i in range(i0, i1 + 1):
                px = i + 0.5 - x0; py = j + 0.5 - y0; u = (px * (y2 - y0) - (x2 - x0) * py) / d; v = ((x1 - x0) * py - px * (y1 - y0)) / d; e = 1e-3
                if u < -e or v < -e or u + v > 1 + e: continue
                q = P[a] + e1 * u + e2 * v; h = 0.0
                if tn[t, 0] != 0 or tn[t, 1] != 0 or tn[t, 2] != 0: h = q[0] * tn[t, 0] + q[1] * tn[t, 1] + q[2] * tn[t, 2]
                k = j * W + i
                if idx[k] and h <= hgt[k]: continue
                n = N[a] * (1 - u - v) + N[b] * u + N[c] * v; l = np.sqrt((n * n).sum())
                if l < 1e-6: continue
                idx[k] = 1; hgt[k] = h; oP[k] = q; oN[k] = n / l; oU[k] = e1 * dux + e2 * dvx; oV[k] = e1 * duy + e2 * dvy; face[k] = t

def texels(K, W, H, xf=None, spot=(0, 0)):
    """the texels a kit's patches cover on a W x H picture: numbers, places, normals, what a texel spans; xf: where the kit stands (3 x 4); spot: how far its patch is from the first copy's"""
    idx = np.zeros(W * H, np.uint8); hgt = np.full(W * H, -1e9); oP = np.zeros((W * H, 3)); oN = np.zeros((W * H, 3)); oU = np.zeros((W * H, 3)); oV = np.zeros((W * H, 3)); face = np.zeros(W * H, np.int64)
    face_of = {}   # how high each chart's own panels lie
    for p in K.parts:
        n = K.charts[p['chart']].n
        if p['lay'] and n is not None and p['mat'] in (GOLD, FLOOR, RUNNER, CEIL): face_of.setdefault(p['chart'], []).append(float(np.median(p['P'] @ np.asarray(n, float))))
    face_of = {c: float(np.median(v)) for c, v in face_of.items()}
    for p in K.parts:
        if not p['lay'] or p['mat'] in (GLOW,): continue
        n = K.charts[p['chart']].n; T = p['I']
        if p['mat'] == DARK and n is not None and p['chart'] in face_of and float((p['P'] @ np.asarray(n, float)).max()) < face_of[p['chart']] - 0.003: continue   # (the ground between panels: black, and narrower than a texel: its shade would spot the panels' edges)
        if n is not None:   # (on a surface's own chart: only what faces as it does, not the panels' rounded edges)
            g = np.cross(p['P'][T[:, 1]] - p['P'][T[:, 0]], p['P'][T[:, 2]] - p['P'][T[:, 0]]); T = T[g @ n > (0.35 if p['mat'] == LEATHER else 0.8) * np.linalg.norm(g, axis=1)]
        if len(T) == 0: continue
        tn = np.broadcast_to(np.zeros(3) if n is None else np.asarray(n, float), (len(T), 3)).copy(); _raster(p['lm'], p['P'], p['N'], T, tn, W, H, idx, hgt, oP, oN, oU, oV, face)
    k = np.nonzero(idx)[0]; P, N, U, V = oP[k], oN[k], oU[k], oV[k]
    if xf is not None: P = P @ xf[:, :3].T + xf[:, 3]; N = nrm(N @ np.linalg.inv(xf[:, :3])); U = U @ xf[:, :3].T; V = V @ xf[:, :3].T
    return k + spot[1] * W + spot[0], P, N, U, V

class Scene:
    """what stands where while the light is traced"""
    def __init__(s, kinds): s.kinds = kinds; s.V = []; s.L = []; s.T = []; s.A = []; s.al = []; s.em = []; s.se = []; s.hi = []; s.th = []; s.n = 0; s.lights = []; s.at = []; s.X = []; s.al0 = albedo(); s.split = 1.3
    def atlas(s, W, H, E=None, ok=None): s.at.append((W, H, np.zeros((H, W, 3), np.float32) if E is None else E.astype(np.float32), np.zeros((H, W), np.uint8) if ok is None else ok.astype(np.uint8))); return len(s.at) - 1
    def put(s, K, atlas, xf=None, lights=True, spot=(0, 0)):
        for p in K.parts:
            if not p['solid']: continue
            P = p['P'] if xf is None else p['P'] @ xf[:, :3].T + xf[:, 3]; m = p['mat']; I = p['I']
            if xf is not None and np.linalg.det(xf[:, :3]) < 0: I = I[:, ::-1]
            s.V.append(P); s.L.append(p['lm'] + spot); s.T.append(I + s.n); s.n += len(P); k = len(I); s.A.append(np.full(k, atlas if m not in (GLOW, SPACE) else -1)); t = p['tint'][I].mean(1)
            s.al.append(s.al0[m] * t[:, None]); s.em.append(np.broadcast_to(np.array([.010, .014, .024]) if m == SPACE else np.zeros(3), (k, 3)))
            s.se.append(np.broadcast_to(s.kinds[p['kind'] % 8][1] if m in (GLOW, SCREEN) else np.zeros(3), (k, 3))); s.hi.append(np.broadcast_to(np.maximum(*s.kinds[p['kind'] % 8]) if m in (GLOW, SCREEN) else np.zeros(3), (k, 3))); s.th.append(np.full(k, 1 if m in (GLOW, SPACE) else 0))
        if lights:
            for l in K.lights: s.light(l, xf)
    def light(s, l, xf=None):
        L = s.kinds[l['kind']][0] * l['k']
        if L.max() <= 0: return
        f = (lambda v: v) if xf is None else (lambda v: v @ xf[:, :3].T); c = f(l['c']) + (0 if xf is None else xf[:, 3]); a = f(l['a']); b = f(l['b']); n = nrm(np.cross(a, b)); n = n if n @ (f(l['n'])) > 0 else -n
        m = max(1, int(math.ceil(2 * np.linalg.norm(a) / s.split))); q = max(1, int(math.ceil(2 * np.linalg.norm(b) / s.split)))   # (long ones in pieces)
        for i in range(m):
            for j in range(q): s.lights.append(np.concatenate([c + a * ((2 * i + 1) / m - 1) + b * ((2 * j + 1) / q - 1), a / m, b / q, n, L, [l.get('reach', 0.0)]]))
    def want(s, atlas, k, P, N, U, V): s.X.append((atlas, k, P, N, U, V))
    def run(s, shadow=64, gather=160, first=48, bounces=3, rays=None, exe='bake', quiet=False):
        V = np.concatenate(s.V).astype(np.float32); L = np.concatenate(s.L).astype(np.float32); T = np.concatenate(s.T).astype(np.uint32); X = []
        for atlas, k, P, N, U, W_ in s.X:
            w = s.at[atlas][0]; r = np.zeros(len(k), np.dtype([('i', '<i4', 3), ('f', '<f4', 12)])); r['i'] = np.stack([np.full(len(k), atlas), k % w, k // w], -1); r['f'] = np.concatenate([P, N, U, W_], 1); X.append(r)
        X = np.concatenate(X) if X else np.zeros(0, np.dtype([('i', '<i4', 3), ('f', '<f4', 12)])); G = np.array(s.lights, np.float32).reshape(-1, 16); R = np.zeros((0, 6), np.float32) if rays is None else rays.astype(np.float32)
        d = tempfile.mkdtemp(prefix='bake'); a, b = os.path.join(d, 'in'), os.path.join(d, 'out')
        with open(a, 'wb') as f:
            f.write(np.array([len(V), len(T), len(s.at), len(X), len(G), shadow, gather, bounces, len(R), 0, first, 0, 0, 0, 0, 0], np.int32).tobytes()); f.write(V.tobytes()); f.write(L.tobytes()); f.write(T.tobytes()); f.write(np.concatenate(s.A).astype(np.int32).tobytes())
            for q in (s.al, s.em, s.se): f.write(np.concatenate(q).astype(np.float32).tobytes())
            f.write(np.concatenate(s.th).astype(np.uint8).tobytes()); f.write(np.array([[w, h] for w, h, _, _ in s.at], np.int32).tobytes())
            for w, h, E, ok in s.at: f.write(E.tobytes()); f.write(ok.tobytes())
            f.write(X.tobytes()); f.write(G.tobytes()); f.write(R.tobytes())
        subprocess.run([exe, a, b], check=True, stderr=subprocess.DEVNULL if quiet else None); o = open(b, 'rb'); n = len(X); D = np.frombuffer(o.read(12 * n), np.float32).reshape(-1, 3); E = np.frombuffer(o.read(12 * n), np.float32).reshape(-1, 3); bad = np.frombuffer(o.read(4 * n), np.float32); C = np.frombuffer(o.read(12 * len(R)), np.float32).reshape(-1, 3)
        os.remove(a); os.remove(b); os.rmdir(d); out = []; i = 0
        for q in s.X: m = len(q[1]); out.append((D[i:i + m], E[i:i + m], bad[i:i + m])); i += m
        return out, C

_oidn = None
def denoise(img, nrmimg=None):
    """Open Image Denoise's filter for traced pictures (its library comes with bpy; OIDN_DIR: where it lies, on LD_LIBRARY_PATH too)"""
    global _oidn
    if _oidn is None:
        l = ctypes.CDLL(os.path.join(os.environ['OIDN_DIR'], 'libOpenImageDenoise.so.2')); l.oidnNewDevice.restype = ctypes.c_void_p; l.oidnNewDevice.argtypes = [ctypes.c_int]; l.oidnCommitDevice.argtypes = [ctypes.c_void_p]; l.oidnNewFilter.restype = ctypes.c_void_p; l.oidnNewFilter.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
        l.oidnSetSharedFilterImage.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_void_p, ctypes.c_int] + [ctypes.c_size_t] * 5; l.oidnSetFilterBool.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_bool]
        for n in ('oidnCommitFilter', 'oidnExecuteFilter', 'oidnReleaseFilter'): getattr(l, n).argtypes = [ctypes.c_void_p]
        d = l.oidnNewDevice(1); l.oidnCommitDevice(d); _oidn = (l, d)
    l, d = _oidn; h, w = img.shape[:2]; a = np.ascontiguousarray(img, np.float32).copy(); o = np.zeros_like(a); f = l.oidnNewFilter(d, b'RT'); keep = [a, o]; l.oidnSetSharedFilterImage(f, b'color', a.ctypes.data, 3, w, h, 0, 0, 0)
    if nrmimg is not None: n = np.ascontiguousarray(nrmimg, np.float32).copy(); al = np.ones_like(n); keep += [n, al]; l.oidnSetSharedFilterImage(f, b'albedo', al.ctypes.data, 3, w, h, 0, 0, 0); l.oidnSetSharedFilterImage(f, b'normal', n.ctypes.data, 3, w, h, 0, 0, 0)
    l.oidnSetSharedFilterImage(f, b'output', o.ctypes.data, 3, w, h, 0, 0, 0); l.oidnSetFilterBool(f, b'hdr', True); l.oidnCommitFilter(f); l.oidnExecuteFilter(f); l.oidnReleaseFilter(f); return o

@nb.njit(cache=True)
def grow(E, ok, n):
    """what no surface covers takes its neighbours' light, n texels out"""
    H, W = ok.shape
    for it in range(n):
        o2 = ok.copy(); any_ = False
        for y in range(H):
            for x in range(W):
                if ok[y, x]: continue
                s0 = 0.0; s1 = 0.0; s2 = 0.0; w = 0.0
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        Y = y + dy; X = x + dx
                        if 0 <= Y < H and 0 <= X < W and ok[Y, X]: k = 1.0 if dx == 0 or dy == 0 else 0.7; s0 += E[Y, X, 0] * k; s1 += E[Y, X, 1] * k; s2 += E[Y, X, 2] * k; w += k
                if w > 0: E[y, x, 0] = s0 / w; E[y, x, 1] = s1 / w; E[y, x, 2] = s2 / w; o2[y, x] = 1; any_ = True
        ok[:] = o2
        if not any_: break
    return E

def camera(at, to, fov=74, w=960, h=540, up=(0, 1, 0)):
    d = nrm(np.asarray(to, float) - at); r = nrm(np.cross(d, up)); u = np.cross(r, d); t = math.tan(math.radians(fov / 2)); y, x = np.mgrid[0:h, 0:w]; x = ((x + .5) / w * 2 - 1) * t * w / h; y = (1 - (y + .5) / h * 2) * t
    D = nrm(d + r * x[..., None] + u * y[..., None]).reshape(-1, 3); return np.concatenate([np.broadcast_to(np.asarray(at, float), D.shape), D], 1)
