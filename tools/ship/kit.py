"""the ship's builder: flat pieces laid on a surface (panels, frames, tubes, padded leather), each with its place in the light map.

A Kit collects patches. A patch is some points with a normal, a place in the material's picture (uv, in metres) and a place in the
light map: a chart of its own (cs, in metres on the chart) or a spot of another patch's chart (small things: bolts, handles, rails take
the light of the surface they sit on). The same calls in the same order make the finer and the lighter versions (q: 2 full, 1 less, 0
flat boxes), so all three share one light map; a call that draws nothing at a lighter q still takes its chart.
Units: metres. Faces are counter-clockwise seen from outside (pack.gd turns them for Godot)."""
import math
import numpy as np

# the materials, by number (shipart.gd's MATS holds the same order): what the light bake takes their colour to be (sRGB)
MATS = ['gold', 'frame', 'floor', 'leather', 'brass', 'ceil', 'copper', 'dark', 'glow', 'screen', 'runner', 'cream', 'face', 'space', 'wood']
GOLD, FRAME, FLOOR, LEATHER, BRASS, CEIL, COPPER, DARK, GLOW, SCREEN, RUNNER, CREAM, FACE, SPACE, WOOD = range(len(MATS))
TAU = 2 * math.pi

def nrm(v):
    v = np.asarray(v, float); return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)

class F:
    """a flat frame: its origin o, which way its u and v run, and n out of the surface (u x v)"""
    def __init__(s, o, u, v):
        s.o = np.asarray(o, float); s.u = nrm(u); s.v = nrm(v); s.n = np.cross(s.u, s.v)
    def at(s, u, v, d=0.0):
        u = np.asarray(u, float)[..., None]; v = np.asarray(v, float)[..., None]; d = np.asarray(d, float)[..., None]
        return s.o + s.u * u + s.v * v + s.n * d
    def dirs(s, u, v, d=0.0):
        u = np.asarray(u, float)[..., None]; v = np.asarray(v, float)[..., None]; d = np.asarray(d, float)[..., None]
        return s.u * u + s.v * v + s.n * d
    def sub(s, u, v, d=0.0): return F(s.at(u, v, d), s.u, s.v)
    def turn(s, u, v, deg):
        a = math.radians(deg); c, q = math.cos(a), math.sin(a); return F(s.at(u, v), s.u * c + s.v * q, s.v * c - s.u * q)

def wall(o, along):   # an upright surface: along runs to the right as you face it
    return F(o, along, (0, 1, 0))
def flat(o=(0, 0, 0)):   # a floor: u along x, v along -z, up
    return F(o, (1, 0, 0), (0, 0, -1))
def under(o=(0, 0, 0)):   # a ceiling: u along x, v along z, down
    return F(o, (1, 0, 0), (0, 0, 1))

# ---- outlines: lists of runs, each run (points m x 2, normals m x 2 in the plane, out of the outline), counter-clockwise ----
def rect(u0, v0, u1, v1):
    p = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]; n = [(0, -1), (1, 0), (0, 1), (-1, 0)]
    return [(np.array([p[i], p[(i + 1) % 4]], float), np.array([n[i], n[i]], float)) for i in range(4)]
def rrect(u0, v0, u1, v1, r, k=4):
    """a rectangle with round corners (k pieces each): one closed run"""
    if r <= 1e-4 or k < 1: return rect(u0, v0, u1, v1)
    P = []; N = []
    for cu, cv, a0 in [(u1 - r, v0 + r, -90), (u1 - r, v1 - r, 0), (u0 + r, v1 - r, 90), (u0 + r, v0 + r, 180)]:
        for i in range(k + 1):
            a = math.radians(a0 + 90.0 * i / k); N.append((math.cos(a), math.sin(a))); P.append((cu + r * N[-1][0], cv + r * N[-1][1]))
    P.append(P[0]); N.append(N[0]); return [(np.array(P), np.array(N))]
def cham(u0, v0, u1, v1, c):
    """a rectangle with its corners cut off (c: one length, or four from the lower left round counter-clockwise)"""
    c = [c] * 4 if np.isscalar(c) else list(c); p = []
    for (u, v), (a, b), k in zip([(u0, v0), (u1, v0), (u1, v1), (u0, v1)], [((0, 1), (1, 0)), ((-1, 0), (0, 1)), ((0, -1), (-1, 0)), ((1, 0), (0, -1))], c):
        if k > 1e-6: p += [(u + a[0] * k, v + a[1] * k), (u + b[0] * k, v + b[1] * k)]
        else: p.append((u, v))
    return poly(p)
def poly(p):
    p = np.asarray(p, float); out = []
    for i in range(len(p)):
        a, b = p[i], p[(i + 1) % len(p)]; e = nrm(b - a); n = np.array([e[1], -e[0]]); out.append((np.array([a, b]), np.array([n, n])))
    return out
def disc(cu, cv, r, k=24):
    a = np.linspace(0, TAU, k + 1); n = np.stack([np.cos(a), np.sin(a)], -1); return [(np.array([cu, cv]) + r * n, n)]
def shrink(runs, d):
    """the outline d further in (its runs keep their count): straight runs meet at their mitres"""
    if len(runs) == 1: P, N = runs[0]; return [(P - N * d, N)]
    k = len(runs); P2 = []
    for i in range(k):   # the corner between run i-1 and run i
        n0 = runs[i - 1][1][-1]; n1 = runs[i][1][0]; p = runs[i][0][0]; m = n0 + n1; c = 1 + float(n0 @ n1); P2.append(p - m * d / c)
    return [(np.array([P2[i], P2[(i + 1) % k]]), runs[i][1]) for i in range(k)]
def bounds(runs):
    p = np.concatenate([r[0] for r in runs]); return p[:, 0].min(), p[:, 1].min(), p[:, 0].max(), p[:, 1].max()

def ears(p):
    """a simple outline (counter-clockwise) cut into triangles"""
    p = np.asarray(p, float); idx = list(range(len(p))); out = []; cr = lambda a, b, c: (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]); guard = 0
    while len(idx) > 3 and guard < 5000:
        guard += 1; best = None
        for k in range(len(idx)):
            i, j, l = idx[k - 1], idx[k], idx[(k + 1) % len(idx)]; a, b, c = p[i], p[j], p[l]
            if cr(a, b, c) <= 1e-12: continue
            q = p[[m for m in idx if m not in (i, j, l)]]; s1 = (b[0] - a[0]) * (q[:, 1] - a[1]) - (b[1] - a[1]) * (q[:, 0] - a[0]); s2 = (c[0] - b[0]) * (q[:, 1] - b[1]) - (c[1] - b[1]) * (q[:, 0] - b[0]); s3 = (a[0] - c[0]) * (q[:, 1] - c[1]) - (a[1] - c[1]) * (q[:, 0] - c[0])
            if ((s1 > -1e-12) & (s2 > -1e-12) & (s3 > -1e-12)).any(): continue
            d = np.linalg.norm(c - a)
            if best is None or d < best[0]: best = (d, k)
        if best is None: idx.pop(0); continue
        k = best[1]; out.append((idx[k - 1], idx[k], idx[(k + 1) % len(idx)])); idx.pop(k)
    out.append(tuple(idx)); return out

class Chart:
    __slots__ = ('w', 'h', 'dens', 'x', 'y', 'u0', 'v0', 'n')
    def __init__(s, w, h, dens, u0=0.0, v0=0.0, n=None): s.w, s.h, s.u0, s.v0, s.n = w, h, u0, v0, n; s.dens = dens if np.ndim(dens) else (dens, dens); s.x = s.y = -1

class Kit:
    def __init__(s, q=2, texel=0.03):
        s.q = q; s.texel = texel; s.charts = []; s.parts = []; s.tag = ''; s.rng = np.random.default_rng(7); s.brng = np.random.default_rng(8); s.lights = []; s.solid = True; s.show = True; s.xf = None; s._xs = []; s.reach = 0.0   # (reach: how far the lights put from now on are felt; 0: everywhere)
    # -- where what follows is put: x, y, z, turned about the upright by so many degrees, sx: its width scaled (or mirrored)
    def at(s, x=0.0, y=0.0, z=0.0, turn=0.0, sx=1.0):
        a = math.radians(turn); c, q = round(math.cos(a), 12), round(math.sin(a), 12); m = np.array([[c * sx, 0, q, x], [0, 1, 0, y], [-q * sx, 0, c, z]], float); s._xs.append(s.xf)
        if s.xf is not None: m = np.concatenate([s.xf[:, :3] @ m[:, :3], (s.xf[:, :3] @ m[:, 3] + s.xf[:, 3])[:, None]], 1)
        s.xf = m; return s
    def __enter__(s): return s
    def __exit__(s, *a): s.xf = s._xs.pop()
    # -- the base: one patch
    def chart(s, w, h, k=1.0, u0=0.0, v0=0.0, n=None):
        s.charts.append(Chart(max(w, 1e-3), max(h, 1e-3), (s.texel / k[0], s.texel / k[1]) if np.ndim(k) else s.texel / k, u0, v0, n)); return len(s.charts) - 1
    def field(s, f, u0, v0, u1, v1, k=1.0):
        """a chart for a whole surface, taken by the plates laid on it (host=): each spot of it is lit as what lies uppermost there"""
        return s.chart(u1 - u0, v1 - v0, k, u0, v0, f.n if s.xf is None else nrm(f.n @ np.linalg.inv(s.xf[:, :3])))
    def add(s, P, N, tri, mat, uv, cs, chart, tint=1.0, wear=0.0, kind=0, lay=True):
        """P, N: n x 3; uv: n x 2 in metres; cs: n x 2 in metres from the chart's corner; tint: how light its colour (1 as it is); wear:
        how worn (its edges); kind: which light it is (GLOW, SCREEN) or its picture (FACE)"""
        P = np.asarray(P, float).reshape(-1, 3); n = len(P); N = np.broadcast_to(np.asarray(N, float), (n, 3)).copy(); I = np.asarray(tri, int).reshape(-1, 3)
        if s.xf is not None: P = P @ s.xf[:, :3].T + s.xf[:, 3]; N = nrm(N @ np.linalg.inv(s.xf[:, :3]))
        g = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); back = (g * N[I].sum(1)).sum(1) < 0; I = np.where(back[:, None], I[:, ::-1], I); I = I[(g * g).sum(1) > 1e-16]   # (each triangle wound to face as its points' normals do; none without area)
        s.parts.append(dict(P=P, N=N, I=I, uv=np.asarray(uv, float).reshape(-1, 2),
            cs=np.asarray(cs, float).reshape(-1, 2) if cs is not None else np.zeros((n, 2)), chart=chart, mat=mat, tint=np.broadcast_to(np.asarray(tint, float), (n,)).copy(),
            wear=np.broadcast_to(np.asarray(wear, float), (n,)).copy(), kind=kind, tag=s.tag, show=s.show, solid=s.solid, lay=lay))
    def shift(s):   # another corner of the material's picture for each piece
        return s.rng.uniform(0, 8, 2)
    # -- flat rectangle
    def quad(s, f, u0, v0, u1, v1, mat, d=0.0, tint=1.0, k=1.0, kind=0, uv=None, host=None, nu=1, nv=1, low=0):
        """low: from which q on it is drawn"""
        o = s.shift(); c = s.chart(u1 - u0, v1 - v0, k, u0, v0) if host is None else host
        if s.q < low: return c
        uu, vv = np.meshgrid(np.linspace(u0, u1, nu + 1), np.linspace(v0, v1, nv + 1)); uu = uu.ravel(); vv = vv.ravel()
        idx = []; w = nu + 1
        for j in range(nv):
            for i_ in range(nu): a = j * w + i_; idx += [(a, a + 1, a + w + 1), (a, a + w + 1, a + w)]
        st = np.stack([uu, vv], -1)
        if uv == 'unit': tx = np.stack([(uu - u0) / (u1 - u0), 1 - (vv - v0) / (v1 - v0)], -1)
        else: tx = st + o
        ch = s.charts[c]; s.add(f.at(uu, vv, d), f.n, idx, mat, tx, st - (ch.u0, ch.v0), c, tint, 0.0, kind); return c
    # -- a light: a glowing rectangle (seen), and the light it sheds (baked); kind: its number among LIGHTS
    def light(s, f, u0, v0, u1, v1, d, kind, k=1.0):
        l = dict(c=f.at((u0 + u1) / 2, (v0 + v1) / 2, d), a=f.u * (u1 - u0) / 2, b=f.v * (v1 - v0) / 2, n=f.n.copy(), kind=kind, k=k, reach=s.reach)
        if s.xf is not None: m = s.xf; l.update(c=m[:, :3] @ l['c'] + m[:, 3], a=m[:, :3] @ l['a'], b=m[:, :3] @ l['b'], n=nrm(l['n'] @ np.linalg.inv(m[:, :3])))
        s.lights.append(l)
    def bar(s, f, u0, v0, u1, v1, d1, kind, d0=0.0, b=0.01, r=0.0, tint=1.0, shed=1.0, sides=False, low=0):
        """a bar of light standing d1 proud of a surface"""
        out = rrect(u0, v0, u1, v1, r, 4 if s.q == 2 else 2) if r > 0 else rect(u0, v0, u1, v1)
        c = s.plate(f, out, d1, GLOW, d0, b, 2 if s.q == 2 else 1, tint, 0.02, 0.0, kind=kind, uv='unit', low=low)   # (it takes no light: hardly a chart)
        if shed > 0:
            s.light(f, u0, v0, u1, v1, d1, kind, shed)
            if sides and d1 - d0 > 0.01:
                m = (d0 + d1) / 2; hu, hv = (u1 - u0) / 2, (v1 - v0) / 2; cu, cv = (u0 + u1) / 2, (v0 + v1) / 2
                for uu, vv, along, half in [(u1, cv, f.v, hv), (u0, cv, -f.v, hv), (cu, v1, -f.u, hu), (cu, v0, f.u, hu)]: g = F(f.at(uu, vv, m), along, f.n); s.light(g, -half, -(d1 - d0) / 2, half, (d1 - d0) / 2, 0.0, kind, shed)
        return c
    # -- a raised plate of any outline: its front, a rounded edge b wide, its sides from d0 up
    def plate(s, f, runs, d1, mat, d0=0.0, b=0.006, seg=None, tint=1.0, k=1.0, wear=1.0, holes=None, host=None, kind=0, uv=None, low=0, back=False, side=True, face=True, hollow=None):
        o = s.shift(); u0, v0, u1, v1 = bounds(runs); dep = abs(d1 - d0); pad = dep if (dep > 0.04 and side) else 0.0
        c = s.chart(u1 - u0 + 2 * pad, v1 - v0 + 2 * pad, k, u0 - pad, v0 - pad) if host is None else host
        if s.q < low: return c
        ch = s.charts[c]; b = min(b, dep) if dep > 0 else 0.0
        if seg is None: seg = 1 if (b < 0.02 or s.q < 2) else 3
        if (s.q == 0 and b < 0.03) or (s.q == 1 and b < 0.0125): b = 0.0
        if (s.q == 0 and dep < 0.05) or (s.q == 1 and dep < 0.036): side = False   # (seen from 11 m on, from 36 m on)
        sg = 1.0 if d1 >= d0 else -1.0
        front = shrink(runs, b) if b > 0 else runs
        rings = []   # (runs, depth, how far the normal leans to the front, how far out on the chart, wear)
        if side and dep - b > 1e-5: rings.append((runs, d0, 0.0, dep, 0.0)); rings.append((runs, d1 - sg * b, 0.0, b, 1.0))
        elif side and b > 0: rings.append((runs, d1 - sg * b, 0.0, b, 1.0))
        if b > 0:
            for j in range(1, seg + 1):
                a = j / seg * math.pi / 2; rings.append((shrink(runs, b * (1 - math.cos(a))) if j < seg else front, d1 - sg * b * (1 - math.sin(a)), math.sin(a), b * (1 - j / seg), 1.0 if j < seg else 0.6))
        elif side and dep > 0: rings.append((runs, d1, 0.0, 0.0, 0.0))
        for a, bb in zip(rings[:-1], rings[1:]):
            for (pa, na), (pb, nb) in zip(a[0], bb[0]):
                m = len(pa); P = np.concatenate([f.at(pa[:, 0], pa[:, 1], a[1]), f.at(pb[:, 0], pb[:, 1], bb[1])])
                N = np.concatenate([nrm(f.dirs(na[:, 0], na[:, 1]) * math.sqrt(max(0, 1 - a[2] ** 2)) + f.n * a[2]), nrm(f.dirs(nb[:, 0], nb[:, 1]) * math.sqrt(max(0, 1 - bb[2] ** 2)) + f.n * bb[2])])
                if sg < 0: N[:, :] = -N + 2 * np.outer(N @ f.n, f.n)   # (a sunk plate: its sides look inwards)
                pc = np.concatenate([pa + na * min(a[3], pad + b), pb + nb * min(bb[3], pad + b)]) if pad > 0 else np.concatenate([pa, pb])
                pc = np.clip(pc, (u0 - pad, v0 - pad), (u1 + pad, v1 + pad)); tr = []
                for i in range(m - 1):
                    q = (i, i + 1, m + i + 1, m + i); tr += [(q[0], q[1], q[2]), (q[0], q[2], q[3])] if sg > 0 else [(q[0], q[2], q[1]), (q[0], q[3], q[2])]
                s.add(P, N, tr, mat, pc + o, pc - (ch.u0, ch.v0), c, tint, np.repeat([a[4], bb[4]], m) * wear, kind)
        if face: s._cap(f, front, d1, mat, o, c, tint, kind, uv, (u0, v0, u1, v1), hollow)
        return c
    def _cap(s, f, runs, d, mat, o, c, tint, kind, uv, bb, hollow=None):
        ch = s.charts[c]
        if hollow is not None:   # a frame: between this outline and one inside it (as many points)
            A = np.concatenate([r[0] for r in runs]); B = np.concatenate([r[0] for r in hollow]); m = len(A); p = np.concatenate([A, B]); tr = []
            for i in range(m - 1): tr += [(i, i + 1, m + i + 1), (i, m + i + 1, m + i)]
        else:
            if len(runs) == 1: p = runs[0][0][:-1]
            else: p = np.concatenate([r[0][:-1] for r in runs])
            m = len(p)
            e = np.roll(p, -1, 0) - p; bent = (e[:, 0] * np.roll(e, -1, 0)[:, 1] - e[:, 1] * np.roll(e, -1, 0)[:, 0]).min() < -1e-9
            if bent: tr = ears(p)
            elif m == 4: tr = [(0, 1, 2), (0, 2, 3)]
            else: p = np.concatenate([p, p.mean(0)[None]]); tr = [(i, (i + 1) % m, m) for i in range(m)]
        tx = np.stack([(p[:, 0] - bb[0]) / (bb[2] - bb[0]), 1 - (p[:, 1] - bb[1]) / (bb[3] - bb[1])], -1) if uv == 'unit' else p + o
        s.add(f.at(p[:, 0], p[:, 1], d), f.n, tr, mat, tx, p - (ch.u0, ch.v0), c, tint, 0.0, kind)
    # -- a flat frame round an opening: its front between two outlines, rounded inner and outer edges, the inside down to d2
    def rim(s, f, outer, inner, d1, mat, d0=0.0, d2=None, b=0.008, tint=1.0, k=1.0, wear=1.0, host=None, low=0, seg=None):
        assert [len(p) for p, n in outer] == [len(p) for p, n in inner], 'a frame wants as many points outside as inside'
        o = s.shift(); u0, v0, u1, v1 = bounds(outer); d2 = d0 if d2 is None else d2; c = s.chart(u1 - u0, v1 - v0, k, u0, v0) if host is None else host
        if s.q < low: return c
        if s.q == 0: b = 0.0
        seg = seg or (1 if s.q < 2 or b < 0.02 else 3)
        s.plate(f, outer, d1, mat, d0, b, seg, tint, 1.0, wear, host=c, face=False)
        ch = s.charts[c]; flip = [(p, -n) for p, n in inner]
        A = shrink(outer, b) if b > 0 else outer; B = shrink(inner, -b) if b > 0 else inner
        s._cap(f, A, d1, mat, o, c, tint, 0, None, (u0, v0, u1, v1), hollow=B)
        rings = []
        if b > 0:
            for j in range(seg + 1): a = j / seg * math.pi / 2; rings.append((shrink(inner, -b * (1 - math.sin(a))) if j < seg else inner, d1 - b * (1 - math.cos(a)), math.cos(a), 1.0 if j else 0.6))
        else: rings.append((inner, d1, 0.0, 0.0))
        rings.append((inner, d2, 0.0, 0.0))
        for a, bb in zip(rings[:-1], rings[1:]):
            for (pa, na), (pb, nb) in zip(a[0], bb[0]):
                m = len(pa); P = np.concatenate([f.at(pa[:, 0], pa[:, 1], a[1]), f.at(pb[:, 0], pb[:, 1], bb[1])])
                N = np.concatenate([nrm(f.dirs(-na[:, 0], -na[:, 1]) * math.sqrt(max(0, 1 - a[2] ** 2)) + f.n * a[2]), nrm(f.dirs(-nb[:, 0], -nb[:, 1]) * math.sqrt(max(0, 1 - bb[2] ** 2)) + f.n * bb[2])])
                pc = np.concatenate([pa + na * 0.4 * s.texel, pb + nb * 0.4 * s.texel]); tr = []
                for i in range(m - 1): q = (i, i + 1, m + i + 1, m + i); tr += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]
                s.add(P, N, tr, mat, np.concatenate([pa - na * (d1 - a[1]), pb - nb * (d1 - bb[1])]) + o, pc - (ch.u0, ch.v0), c, tint, np.repeat([a[3], bb[3]], m) * wear)   # (its picture goes on from the front's round the edge, whichever way that side runs)
        return c
    # -- the walls of a hole: from an outline at d0 back to d1 (looking inwards), as one strip of the light map
    def tunnel(s, f, runs, d0, d1, mat, tint=1.0, k=1.0, low=0, kind=0):
        o = s.shift(); L = sum(np.linalg.norm(np.diff(p, axis=0), axis=1).sum() for p, n in runs); c = s.chart(L, abs(d1 - d0), k)
        if s.q < low: return c
        t = 0.0
        for p, n in runs:
            l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]) + t; t = l[-1]; m = len(p)
            P = np.concatenate([f.at(p[:, 0], p[:, 1], d0), f.at(p[:, 0], p[:, 1], d1)]); N = np.tile(-f.dirs(n[:, 0], n[:, 1]), (2, 1)); cs = np.concatenate([np.stack([l, np.zeros(m)], -1), np.stack([l, np.full(m, abs(d1 - d0))], -1)]); tr = []
            for i in range(m - 1): q = (i, i + 1, m + i + 1, m + i); tr += [(q[0], q[1], q[2]), (q[0], q[2], q[3])] if d1 < d0 else [(q[0], q[2], q[1]), (q[0], q[3], q[2])]
            s.add(P, N, tr, mat, cs + o, cs, c, tint, 0.0, kind)
        return c
    # -- a box standing on something: five faces (no bottom), or all six, rounded edges; its faces unfolded on one chart round its top
    def box(s, x0, y0, z0, x1, y1, z1, mat, b=0.01, seg=None, tint=1.0, k=1.0, wear=1.0, bottom=False, host=None, low=0, top_mat=None, r=0.0):
        f = flat(((x0 + x1) / 2, y0, (z0 + z1) / 2)); hx, hz = (x1 - x0) / 2, (z1 - z0) / 2; out = rrect(-hx, -hz, hx, hz, r, 5 if s.q == 2 else 2) if r > 0 else rect(-hx, -hz, hx, hz)
        c = s.plate(f, out, y1 - y0, mat, 0.0, b, seg, tint, k, wear, host=host, low=low)
        if bottom:
            f2 = under(((x0 + x1) / 2, y0, (z0 + z1) / 2)); s.quad(f2, -hx, -hz, hx, hz, mat, 0.0, tint, k, host=host, low=low)
        return c
    def box_(s, f, u0, v0, u1, v1, d, mat, c, low=1): return s.plate(f, rect(u0, v0, u1, v1), d, mat, 0.0, 0.006, host=c, low=low)   # (a small block on a face)
    # -- a round bar from a to b; host: whose light it takes (else its own chart, unrolled)
    def rod(s, a, b, r, mat, n=12, tint=1.0, k=0.5, host=None, caps=True, low=0, wear=0.0, r1=None, spot=None):
        a = np.asarray(a, float); b = np.asarray(b, float); L = np.linalg.norm(b - a); c = s.chart(L, TAU * max(r, r1 or 0), k) if host is None else host
        if s.q < low: return c
        n = max(4, n if s.q == 2 else (n * 2 // 3 if s.q == 1 else n // 2)); w = (b - a) / L; p = nrm(np.cross(w, (0, 1, 0) if abs(w[1]) < 0.9 else (1, 0, 0))); q = np.cross(w, p); r1 = r if r1 is None else r1
        t = np.linspace(0, TAU, n + 1); ring = np.outer(np.cos(t), p) + np.outer(np.sin(t), q); lean = (r - r1) / L; N = nrm(ring + w * lean)
        P = np.concatenate([a + ring * r, b + ring * r1]); cs = np.concatenate([np.stack([np.zeros(n + 1), t * r], -1), np.stack([np.full(n + 1, L), t * r], -1)]); tr = []
        for i in range(n): tr += [(i, i + 1, n + 2 + i), (i, n + 2 + i, n + 1 + i)]
        cc = cs if host is None else np.broadcast_to(np.asarray(spot, float) - (s.charts[c].u0, s.charts[c].v0), cs.shape) if np.ndim(spot) == 1 else None
        if cc is None: cc = np.concatenate([np.broadcast_to(np.asarray(spot[0], float), (n + 1, 2)), np.broadcast_to(np.asarray(spot[1], float), (n + 1, 2))]) - (s.charts[c].u0, s.charts[c].v0)
        s.add(P, np.concatenate([N, N]), tr, mat, np.stack([cs[:, 0], cs[:, 1]], -1), cc, c, tint, wear, lay=host is None)
        if caps:
            for e, sg, o_ in [(0, -1, 0), (1, 1, n + 1)]:
                rr = r if e == 0 else r1; ce = (a if e == 0 else b)
                if rr < 1e-4: continue
                Pc = np.concatenate([ce + ring[:-1] * rr, ce[None]]); tr = [(i, (i + 1) % n, n) if sg > 0 else ((i + 1) % n, i, n) for i in range(n)]
                s.add(Pc, w * sg, tr, mat, np.stack([ring[:-1] @ p * rr, ring[:-1] @ q * rr], -1).tolist() + [(0, 0)], np.concatenate([cc[o_:o_ + n], cc[o_:o_ + 1]]), c, tint, wear, lay=False)
        return c
    # -- a tube along a path (round corners given in the path)
    def tube(s, path, r, mat, n=10, tint=1.0, host=None, spot=None, low=0, k=0.5, caps=True):
        path = np.asarray(path, float); l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]); c = s.chart(l[-1], TAU * r, k) if host is None else host
        if s.q < low: return c
        n = max(4, n if s.q == 2 else n // 2); m = len(path); d = nrm(np.gradient(path, axis=0)); t = np.linspace(0, TAU, n + 1)
        p = nrm(np.cross(d[0], (0, 1, 0) if abs(d[0][1]) < 0.9 else (1, 0, 0))); P = []; N = []
        for i in range(m):
            p = nrm(p - d[i] * (p @ d[i])); q = np.cross(d[i], p); ring = np.outer(np.cos(t), p) + np.outer(np.sin(t), q); P.append(path[i] + ring * r); N.append(ring)
        cs = np.stack(np.broadcast_arrays(l[:, None], t[None] * r), -1).reshape(-1, 2); tr = []; w = n + 1
        for i in range(m - 1):
            for j in range(n): a = i * w + j; tr += [(a, a + 1, a + w + 1), (a, a + w + 1, a + w)]
        cc = cs if host is None else np.broadcast_to(np.asarray(spot, float) - (s.charts[c].u0, s.charts[c].v0), cs.shape)
        s.add(np.concatenate(P), np.concatenate(N), tr, mat, cs, cc, c, tint, lay=host is None)
        if caps:
            for i, sg in [(0, -1), (m - 1, 1)]:
                Pc = np.concatenate([P[i][:-1], path[i][None]]); s.add(Pc, d[i] * sg, [(j, (j + 1) % n, n) if sg > 0 else ((j + 1) % n, j, n) for j in range(n)], mat, np.zeros((n + 1, 2)), np.broadcast_to(cc[i * w], (n + 1, 2)), c, tint, lay=False)
        return c
    # -- turned on a lathe: profile (radius, height) up the axis from o along w
    def lathe(s, o, w, prof, mat, n=16, tint=1.0, host=None, spot=None, low=0, k=0.5, smooth=True, wear=0.0, kind=0):
        o = np.asarray(o, float); w = nrm(w); prof = np.asarray(prof, float); l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(prof, axis=0), axis=1))]); R = prof[:, 0].max(); c = s.chart(TAU * R, l[-1], k) if host is None else host
        if s.q < low: return c
        n = max(5, n if s.q == 2 else n // 2); p = nrm(np.cross(w, (0, 1, 0) if abs(w[1]) < 0.9 else (1, 0, 0))); q = np.cross(w, p); t = np.linspace(0, TAU, n + 1); ring = np.outer(np.cos(t), p) + np.outer(np.sin(t), q)
        for i in range(len(prof) - 1):
            (r0, h0), (r1, h1) = prof[i], prof[i + 1]; e = nrm(np.array([r1 - r0, h1 - h0])); nn = np.array([e[1], -e[0]])   # (out, along the axis)
            def lean(j):
                if not smooth or j <= 0 or j >= len(prof) - 1: return nn
                e0 = nrm(prof[j] - prof[j - 1]); e1 = nrm(prof[j + 1] - prof[j])
                return nn if e0 @ e1 < 0.6 else nrm(np.array([e0[1] + e1[1], -e0[0] - e1[0]]))
            n0 = lean(i); n1 = lean(i + 1); P = np.concatenate([o + w * h0 + ring * r0, o + w * h1 + ring * r1]); N = np.concatenate([ring * n0[0] + w * n0[1], ring * n1[0] + w * n1[1]])
            cs = np.concatenate([np.stack([t * R, np.full(n + 1, l[i])], -1), np.stack([t * R, np.full(n + 1, l[i + 1])], -1)]); tr = []
            for j in range(n):
                if r0 > 1e-6: tr.append((j, j + 1, n + 2 + j))
                if r1 > 1e-6: tr.append((j, n + 2 + j, n + 1 + j))
            cc = cs if host is None else np.broadcast_to(np.asarray(spot, float) - (s.charts[c].u0, s.charts[c].v0), cs.shape)
            s.add(P, nrm(N), tr, mat, cs, cc, c, tint, wear, kind, lay=host is None)
        return c
    # -- a bolt's head on a surface, lit as the spot it sits on
    def bolt(s, f, u, v, d, host, r=0.014, h=0.008, mat=BRASS, n=6, tint=1.0, low=2):
        if s.q < low: return
        a = np.arange(n) / n * TAU + s.brng.uniform(0, 1); cu, su = np.cos(a), np.sin(a); ch = s.charts[host]; cs = np.array([u - ch.u0, v - ch.v0]); rr = r * 0.82
        P = np.concatenate([f.at(u + cu * r, v + su * r, np.full(n, d)), f.at(u + cu * rr, v + su * rr, np.full(n, d + h)), f.at(np.array([u]), np.array([v]), np.array([d + h * 1.12]))])
        N = np.concatenate([nrm(f.dirs(cu, su, np.full(n, 0.35))), nrm(f.dirs(cu * 0.4, su * 0.4, np.full(n, 1.0))), f.n[None]]); tr = []
        for i in range(n): j = (i + 1) % n; tr += [(i, j, n + j), (i, n + j, n + i), (n + i, n + j, 2 * n)]
        s.add(P, N, tr, mat, np.zeros((2 * n + 1, 2)), np.broadcast_to(cs, (2 * n + 1, 2)), host, tint, 0.5, lay=False)
    # -- a padded piece: a grid that swells (h(a, b) in 0..1 over it), its rim down to d0
    def pad(s, f, u0, v0, u1, v1, d0, d1, mat, puff=0.02, r=0.05, n=14, h=None, tint=1.0, k=1.0, low=0, host=None, uv=None, kind=0):
        o = s.shift(); c = s.chart(u1 - u0, v1 - v0, k, u0, v0) if host is None else host; ch = s.charts[c]
        if s.q < low: return c
        if s.q == 0: return s.plate(f, rect(u0, v0, u1, v1), d1, mat, d0, 0.0, host=c, tint=tint, uv=uv, kind=kind)
        n = n if s.q == 2 else max(3, n // 3); W = u1 - u0; H = v1 - v0; nu = max(3, int(round(n * max(1.0, W / H)))); nv = max(3, int(round(n * max(1.0, H / W))))
        def line(L, m):   # closer together at the rim, where it rounds off
            e = np.array([0, 0.15, 0.45, 1.0]) * r; mid = np.linspace(r, L - r, m + 1); return np.unique(np.round(np.concatenate([e, mid, L - e]), 6))
        U = line(W, nu); V = line(H, nv); uu, vv = np.meshgrid(U, V); nu = len(U); nv = len(V)
        def D(a, b):
            x = np.minimum(np.minimum(a, W - a), r) / r; y = np.minimum(np.minimum(b, H - b), r) / r; ex = 1 - np.sqrt(np.clip(1 - (1 - np.clip(x, 0, 1)) ** 2, 0, 1)); ey = 1 - np.sqrt(np.clip(1 - (1 - np.clip(y, 0, 1)) ** 2, 0, 1))
            edge = np.clip(1 - np.sqrt(ex ** 2 + ey ** 2), 0, 1); z = d0 + (d1 - d0) * edge; sw = np.clip(np.sin(np.pi * np.clip(a / W, 0, 1)), 0, 1) ** 0.5 * np.clip(np.sin(np.pi * np.clip(b / H, 0, 1)), 0, 1) ** 0.5
            return z + puff * sw * (1.0 if h is None else h(a, b))
        z = D(uu, vv); e = 0.004; gu = (D(uu + e, vv) - D(uu - e, vv)) / (2 * e); gv = (D(uu, vv + e) - D(uu, vv - e)) / (2 * e); lim = 4.0; gu = np.clip(gu, -lim, lim); gv = np.clip(gv, -lim, lim)
        N = nrm(f.dirs(-gu.ravel(), -gv.ravel(), np.ones(uu.size))); P = f.at(uu.ravel() + u0, vv.ravel() + v0, z.ravel()); st = np.stack([uu.ravel(), vv.ravel()], -1); tr = []
        for j in range(nv - 1):
            for i in range(nu - 1): a = j * nu + i; tr += [(a, a + 1, a + nu + 1), (a, a + nu + 1, a + nu)]
        s.add(P, N, tr, mat, np.stack([st[:, 0] / W, 1 - st[:, 1] / H], -1) if uv == 'unit' else st + o, st + (u0 - ch.u0, v0 - ch.v0), c, tint, 0.0, kind); return c
    # -- a frame bent round an outline in the plane of f: section [(how far in, along f.n)], one strip of the light map a side of the outline
    def hoop(s, f, pts, section, mat, closed=False, tint=1.0, k=1.0, low=0, wear=1.0, ends=False, groove=None, hard=0.7):
        """pts: the outline's corners (counter-clockwise seen along f.n, its inside to the left); section: corner to corner, from the back of
        one side over the front to the back of the other. Each side of the outline is mitred to the next"""
        pts = np.asarray(pts, float); m = len(pts); sec = np.asarray(section, float); segs = range(m if closed else m - 1); L = [0.0]
        for a, b in zip(sec[:-1], sec[1:]): L.append(L[-1] + float(np.linalg.norm(b - a)))
        def inset(i, d):   # corner i, moved d in
            e1 = nrm(pts[(i + 1) % m] - pts[i]) if (closed or i < m - 1) else None; e0 = nrm(pts[i] - pts[i - 1]) if (closed or i > 0) else None
            n0 = np.array([-e0[1], e0[0]]) if e0 is not None else None; n1 = np.array([-e1[1], e1[0]]) if e1 is not None else None
            if n0 is None: return pts[i] + n1 * d
            if n1 is None: return pts[i] + n0 * d
            return pts[i] + (n0 + n1) * d / (1 + float(n0 @ n1))
        out = []
        for g in segs:
            i, j = g, (g + 1) % m; e = nrm(pts[j] - pts[i]); nin = np.array([-e[1], e[0]]); Ls = float(np.linalg.norm(pts[j] - pts[i])); o = s.shift(); c = s.chart(Ls, L[-1], k); out.append(c)
            if s.q < low: continue
            Ls_ = [float(np.linalg.norm(b - a)) for a, b in zip(sec[:-1], sec[1:])]; flatn = [f.dirs(nin[0] * (b - a)[1] / l, nin[1] * (b - a)[1] / l, -(b - a)[0] / l) for a, b, l in zip(sec[:-1], sec[1:], Ls_)]
            for t in range(len(sec) - 1):
                a, b = sec[t], sec[t + 1]; q = [inset(i, a[0]), inset(j, a[0]), inset(j, b[0]), inset(i, b[0])]; dd = [a[1], a[1], b[1], b[1]]
                P = np.array([f.at(p[0], p[1], z) for p, z in zip(q, dd)]); thin = Ls_[t] < 0.03
                na = flatn[t - 1] if thin and t > 0 else flatn[t]; nb = flatn[t + 1] if thin and t < len(sec) - 2 else flatn[t]; N = np.array([na, na, nb, nb])
                x = [float((p - pts[i]) @ e) for p in q]; cs = np.array([(x[0], L[t]), (x[1], L[t]), (x[2], L[t + 1]), (x[3], L[t + 1])]); w = 1.0 if thin else 0.0
                s.add(P, N, [(0, 2, 1), (0, 3, 2)], mat, cs + o, np.clip(cs, 0, (Ls, L[-1])), c, tint, w * wear)
        return out
    def done(s): return s.parts
