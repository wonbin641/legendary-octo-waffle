"""발칸포 모델의 도구: 상자, 원통, 판, 관, 볼트 같은 조각을 만들어 모으는 함수들.

좌표는 게임과 같습니다. 단위는 미터, y가 위, +z가 포구 쪽, +x가 포의 왼쪽(탄약통 쪽)입니다.
조각(Piece)마다 재질(mat)과 뼈(bone)를 적어 Bag에 모으고, 마지막에 build.py가 하나로 합칩니다.
share가 같은 조각은 모양이 같은 것으로 보고 그림 자리(UV)를 함께 씁니다.
"""
import math
import numpy as np
import bpy
import bmesh
from mathutils import Matrix, Vector

RAD = math.pi / 180.0
AX = {'x': 0, 'y': 1, 'z': 2}


def _frame(axis):
    """모양은 z축을 따라 만들고, 여기서 정한 돌림으로 원하는 축에 맞춥니다."""
    if axis == 'z':
        return np.eye(3)
    if axis == 'x':      # z -> x, x -> y, y -> z
        return np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0]], float)
    return np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], float)      # z -> y, x -> z, y -> x


def rot(axis, deg):
    a = deg * RAD
    c, s = math.cos(a), math.sin(a)
    if axis == 'x':
        return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    if axis == 'y':
        return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def look(d, up=(0, 1, 0)):
    """z축을 d로 보내는 돌림(열이 x, y, z)."""
    z = np.array(d, float)
    z /= np.linalg.norm(z)
    u = np.array(up, float)
    if abs(z @ u) > 0.98:
        u = np.array([0, 0, 1.0]) if abs(z[2]) < 0.9 else np.array([1.0, 0, 0])
    x = np.cross(u, z)
    x /= np.linalg.norm(x)
    return np.stack([x, np.cross(z, x), z], 1)


class Piece:
    """꼭짓점과 면. 옮기고 돌리는 함수는 자기 자신을 돌려줘 이어 쓸 수 있습니다."""

    def __init__(self, co, faces, smooth=40.0):
        self.co = np.array(co, float).reshape(-1, 3)
        self.faces = [tuple(int(i) for i in f) for f in faces]
        self.smooth = smooth          # 이 각보다 크게 꺾인 모서리는 각지게 보임
        self.R = np.eye(3)
        self.T = np.zeros(3)
        self.flip = False
        self.base = None

    def copy(self):
        p = Piece(self.co.copy(), self.faces, self.smooth)
        return p

    def rot(self, axis, deg, about=(0, 0, 0)):
        R = rot(axis, deg)
        a = np.array(about, float)
        self.co = (self.co - a) @ R.T + a
        return self

    def mat3(self, R):
        self.co = self.co @ np.asarray(R).T
        return self

    def at(self, x=0.0, y=0.0, z=0.0):
        self.co = self.co + np.array([x, y, z], float)
        return self

    def scale(self, x=1.0, y=1.0, z=1.0):
        self.co = self.co * np.array([x, y, z], float)
        if x * y * z < 0:
            self.faces = [f[::-1] for f in self.faces]
        return self

    def mirror(self):
        """왼쪽 것을 오른쪽 것으로(x를 뒤집음)."""
        return self.scale(x=-1.0)

    def aim(self, a, b, up=(0, 1, 0)):
        """z축을 따라 만든 조각의 z=0을 a에 놓고 +z가 b를 보게 합니다."""
        a, b = np.array(a, float), np.array(b, float)
        self.co = self.co @ look(b - a, up).T + a
        return self

    def __add__(self, o):
        n = len(self.co)
        return Piece(np.vstack([self.co, o.co]), self.faces + [tuple(i + n for i in f) for f in o.faces], min(self.smooth, o.smooth))


def join(ps):
    ps = list(ps)
    out = ps[0].copy()
    for p in ps[1:]:
        out = out + p
    return out


# ---------------------------------------------------------------- bmesh로 다듬기

def _bm(p):
    bm = bmesh.new()
    vs = [bm.verts.new(c) for c in p.co]
    bm.verts.ensure_lookup_table()
    for f in p.faces:
        try:
            bm.faces.new([vs[i] for i in f])
        except ValueError:
            pass
    bm.normal_update()
    return bm


def _un(bm, smooth=40.0):
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    co = [v.co[:] for v in bm.verts]
    fs = [[v.index for v in f.verts] for f in bm.faces]
    bm.free()
    return Piece(co, fs, smooth)


def bevel(p, w, seg=1, angle=30.0, pick=None):
    """angle보다 크게 꺾인 모서리를 폭 w로 깎습니다. pick(가운데점, 방향)이 참인 모서리만 고를 수도 있습니다."""
    if w <= 0:
        return p
    bm = _bm(p)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    es = []
    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        if e.calc_face_angle(0.0) < angle * RAD:
            continue
        if pick is not None:
            a, b = np.array(e.verts[0].co), np.array(e.verts[1].co)
            if not pick((a + b) / 2, b - a):
                continue
        es.append(e)
    if es:
        bmesh.ops.bevel(bm, geom=es, offset=w, offset_type='OFFSET', segments=seg, profile=0.5, affect='EDGES', clamp_overlap=True)
    return _un(bm, p.smooth)


def boolean(a, b, op='DIFFERENCE'):
    """a에서 b를 뺍니다(구멍, 홈)."""
    obs = []
    for p in (a, b):
        me = bpy.data.meshes.new('t')
        me.from_pydata([tuple(c) for c in p.co], [], p.faces)
        me.update()
        ob = bpy.data.objects.new('t', me)
        bpy.context.scene.collection.objects.link(ob)
        obs.append(ob)
    m = obs[0].modifiers.new('b', 'BOOLEAN')
    m.operation = op
    m.solver = 'EXACT'
    m.object = obs[1]
    dg = bpy.context.evaluated_depsgraph_get()
    e = obs[0].evaluated_get(dg)
    me = e.to_mesh()
    out = Piece([v.co[:] for v in me.vertices], [tuple(f.vertices) for f in me.polygons], a.smooth)
    e.to_mesh_clear()
    for ob in obs:
        d = ob.data
        bpy.data.objects.remove(ob)
        bpy.data.meshes.remove(d)
    return out


# ---------------------------------------------------------------- 기본 모양

def box(sx, sy, sz, b=0.004, seg=1):
    x, y, z = sx / 2, sy / 2, sz / 2
    co = [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)]
    fs = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    return bevel(Piece(co, fs), min(b, 0.45 * min(sx, sy, sz)), seg)


def lathe(prof, n=48, axis='z', close=False, a0=0.0, a1=360.0, smooth=35.0):
    """(반지름, 높이) 목록을 축을 따라 돌립니다. 반지름이 0이면 한 점으로 모읍니다."""
    full = abs(a1 - a0) >= 359.9
    m = n if full else n + 1
    A = [(a0 + (a1 - a0) * i / n) * RAD for i in range(m)]
    co, ring = [], []
    for r, h in prof:
        if r <= 1e-7:
            ring.append([len(co)] * m)
            co.append((0, 0, h))
        else:
            ring.append(list(range(len(co), len(co) + m)))
            co += [(r * math.cos(a), r * math.sin(a), h) for a in A]
    fs = []
    pairs = list(range(len(prof) - 1)) + ([len(prof) - 1] if close else [])
    for k in pairs:
        r0, r1 = ring[k], ring[(k + 1) % len(prof)]
        for i in range(n):
            j = (i + 1) % m
            f = []
            for v in (r0[i], r0[j], r1[j], r1[i]):
                if v not in f:
                    f.append(v)
            if len(f) > 2:
                fs.append(tuple(f))
    p = Piece(co, fs, smooth)
    p.mat3(_frame(axis))
    return p


def cyl(r, h, axis='z', b=0.003, n=32, r2=None):
    """가운데가 원점인 원통(r2를 주면 뿔대)."""
    r2 = r if r2 is None else r2
    b = min(b, 0.45 * h, 0.45 * max(min(r, r2), 1e-4)) if b else 0
    if b:
        pr = [(0, -h / 2), (r - b, -h / 2), (r, -h / 2 + b), (r2, h / 2 - b), (r2 - b, h / 2), (0, h / 2)]
    else:
        pr = [(0, -h / 2), (r, -h / 2), (r2, h / 2), (0, h / 2)]
    return lathe(pr, n, axis)


def ring(ro, ri, h, axis='z', b=0.002, n=48):
    """가운데가 뚫린 고리."""
    b = min(b, 0.45 * h, 0.45 * (ro - ri))
    pr = [(ri, -h / 2 + b), (ri + b, -h / 2), (ro - b, -h / 2), (ro, -h / 2 + b), (ro, h / 2 - b), (ro - b, h / 2), (ri + b, h / 2), (ri, h / 2 - b)]
    return lathe(pr, n, axis, close=True)


def torus(R, r, axis='z', n=40, k=12, sq=1.0):
    pr = [(R + r * math.cos(a), sq * r * math.sin(a)) for a in [2 * math.pi * i / k for i in range(k)]]
    return lathe(pr, n, axis, close=True, smooth=80)


def ball(r, n=20, k=10, axis='z', a=-90.0, b=90.0):
    pr = []
    for i in range(k + 1):
        t = (a + (b - a) * i / k) * RAD
        pr.append((0.0 if abs(abs(t) - math.pi / 2) < 1e-6 else r * math.cos(t), r * math.sin(t)))
    return lathe(pr, n, axis, smooth=80)


def spline(pts, step=0.02, closed=False):
    """점들을 지나는 부드러운 길(Catmull-Rom)을 고른 간격으로 나눕니다."""
    P = np.array(pts, float)
    n = len(P)
    if n == 2:
        k = max(1, int(np.linalg.norm(P[1] - P[0]) / step))
        return np.array([P[0] + (P[1] - P[0]) * i / k for i in range(k + 1)])
    out = []
    segs = n if closed else n - 1
    for i in range(segs):
        p1, p2 = P[i], P[(i + 1) % n]
        p0 = P[i - 1] if (i > 0 or closed) else 2 * p1 - p2
        p3 = P[(i + 2) % n] if (i + 2 < n or closed) else 2 * p2 - p1
        d = [max(np.linalg.norm(b - a) ** 0.5, 1e-6) for a, b in ((p0, p1), (p1, p2), (p2, p3))]
        t0, t1 = 0.0, d[0]
        t2 = t1 + d[1]
        t3 = t2 + d[2]
        k = max(2, int(np.linalg.norm(p2 - p1) / step))
        for j in range(k):
            t = t1 + (t2 - t1) * j / k
            a1 = (t1 - t) / (t1 - t0) * p0 + (t - t0) / (t1 - t0) * p1
            a2 = (t2 - t) / (t2 - t1) * p1 + (t - t1) / (t2 - t1) * p2
            a3 = (t3 - t) / (t3 - t2) * p2 + (t - t2) / (t3 - t2) * p3
            b1 = (t2 - t) / (t2 - t0) * a1 + (t - t0) / (t2 - t0) * a2
            b2 = (t3 - t) / (t3 - t1) * a2 + (t - t1) / (t3 - t1) * a3
            out.append((t2 - t) / (t2 - t1) * b1 + (t - t1) / (t2 - t1) * b2)
    if not closed:
        out.append(P[-1])
    return np.array(out)


def corner(pts, r, step=0.012):
    """꺾인 길의 모퉁이를 반지름 r로 둥글립니다(굽힌 쇠파이프)."""
    P = [np.array(p, float) for p in pts]
    out = [P[0]]
    for i in range(1, len(P) - 1):
        a, b, c = P[i - 1], P[i], P[i + 1]
        u, w = a - b, c - b
        lu, lw = np.linalg.norm(u), np.linalg.norm(w)
        u, w = u / lu, w / lw
        ang = math.acos(max(-1, min(1, u @ w)))
        if ang > math.pi - 1e-3:
            out.append(b)
            continue
        t = min(r / math.tan(ang / 2), 0.49 * lu, 0.49 * lw)
        rr = t * math.tan(ang / 2)
        bis = (u + w) / np.linalg.norm(u + w)
        cen = b + bis * (rr / math.sin(ang / 2))
        v0, v1 = b + u * t - cen, b + w * t - cen
        th = math.pi - ang
        k = max(3, int(rr * th / step) + 1)
        for j in range(k + 1):
            s = j / k
            v = (math.sin((1 - s) * th) * v0 + math.sin(s * th) * v1) / math.sin(th)
            out.append(cen + v)
    out.append(P[-1])
    return np.array(out)


def sweep(path, sect, closed=False, caps=True, up=(0, 1, 0), smooth=50.0, scale=None, twist=None):
    """길을 따라 단면(2차원 점들, 반시계)을 밉니다. scale은 길의 자리마다 곱할 크기."""
    P = np.array(path, float)
    n = len(P)
    S = np.array(sect, float)
    m = len(S)
    T = np.zeros_like(P)
    for i in range(n):
        a = P[i - 1] if (i > 0 or closed) else P[i]
        b = P[(i + 1) % n] if (i < n - 1 or closed) else P[i]
        T[i] = b - a
    T /= np.linalg.norm(T, axis=1)[:, None]
    N = np.zeros_like(P)
    u = np.array(up, float)
    if abs(T[0] @ u) > 0.95:
        u = np.array([1.0, 0, 0]) if abs(T[0][0]) < 0.9 else np.array([0, 0, 1.0])
    x = np.cross(u, T[0])
    N[0] = x / np.linalg.norm(x)
    for i in range(1, n):
        v = np.cross(T[i - 1], T[i])
        l = np.linalg.norm(v)
        N[i] = N[i - 1]
        if l > 1e-9:
            v /= l
            a = math.atan2(l, T[i - 1] @ T[i])
            c, s = math.cos(a), math.sin(a)
            N[i] = N[i - 1] * c + np.cross(v, N[i - 1]) * s + v * (v @ N[i - 1]) * (1 - c)
        N[i] -= T[i] * (T[i] @ N[i])
        N[i] /= np.linalg.norm(N[i])
    if closed:         # 한 바퀴 돌아온 어긋남을 고루 나눔
        B = np.cross(T, N)
        v = np.cross(T[-1], T[0])
        e = N[-1]
        a = math.atan2(np.cross(e, N[0]) @ T[0], e @ N[0])
        for i in range(n):
            t = a * i / n
            N[i] = N[i] * math.cos(t) + B[i] * math.sin(t)
    if twist is not None:
        B = np.cross(T, N)
        for i in range(n):
            t = twist[i]
            N[i] = N[i] * math.cos(t) + B[i] * math.sin(t)
    B = np.cross(T, N)
    co = []
    for i in range(n):
        k = 1.0 if scale is None else scale[i]
        for (a, b) in S:
            co.append(P[i] + (N[i] * a + B[i] * b) * k)
    fs = []
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        for a in range(m):
            b = (a + 1) % m
            fs.append((i * m + a, i * m + b, j * m + b, j * m + a))
    if caps and not closed:
        fs.append(tuple(range(m - 1, -1, -1)))
        fs.append(tuple((n - 1) * m + a for a in range(m)))
    return Piece(co, fs, smooth)


def circle(r, n=12):
    return [(r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def tube(pts, r, n=12, step=0.02, bend=None, closed=False, caps=True, rib=None):
    """관이나 전선. bend를 주면 곧은 관을 그 반지름으로 굽힌 모양, 없으면 부드러운 곡선입니다.
    rib=(간격, 깊이)를 주면 주름 호스가 됩니다."""
    path = corner(pts, bend) if bend is not None else spline(pts, step, closed)
    sc = None
    if rib:
        gap, dep = rib
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
        k = max(2, int(L[-1] / (gap / 4)))
        s = np.linspace(0, L[-1], k + 1)
        path = np.stack([np.interp(s, L, path[:, i]) for i in range(3)], 1)
        sc = [1.0 - dep * (0.5 - 0.5 * math.cos(2 * math.pi * x / gap)) for x in s]
    return sweep(path, circle(r, n), closed, caps, scale=sc, smooth=70)


def prism(poly, h, holes=(), b=0.003, seg=0, axis='z', smooth=35.0):
    """2차원 다각형(구멍 포함)을 두께 h의 판으로. 가장자리는 b만큼 깎습니다."""
    cu = bpy.data.curves.new('t', 'CURVE')
    cu.dimensions = '2D'
    cu.fill_mode = 'BOTH'
    b = min(b, 0.45 * h)
    cu.extrude = max(h / 2 - b, 0.0)
    cu.bevel_depth = b
    cu.bevel_resolution = seg
    cu.offset = -b
    for lp in [poly] + list(holes):
        s = cu.splines.new('POLY')
        s.points.add(len(lp) - 1)
        for q, (x, y) in zip(s.points, lp):
            q.co = (x, y, 0, 1)
        s.use_cyclic_u = True
    ob = bpy.data.objects.new('t', cu)
    bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get()
    me = ob.evaluated_get(dg).to_mesh()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p = _un(bm, smooth)
    ob.evaluated_get(dg).to_mesh_clear()
    bpy.data.objects.remove(ob)
    bpy.data.curves.remove(cu)
    p.mat3(_frame(axis))
    return p


def rrect(w, h, r, k=4, cx=0.0, cy=0.0):
    """모서리가 둥근 네모(2차원)."""
    r = min(r, w / 2 - 1e-5, h / 2 - 1e-5)
    out = []
    for sx, sy, a0 in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)):
        for i in range(k + 1):
            a = (a0 + 90.0 * i / k) * RAD
            out.append((cx + sx * (w / 2 - r) + r * math.cos(a), cy + sy * (h / 2 - r) + r * math.sin(a)))
    return out


def disc2(r, n=24, cx=0.0, cy=0.0):
    return [(cx + r * math.cos(2 * math.pi * i / n), cy + r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def slot2(w, h, cx=0.0, cy=0.0, k=6):
    """양 끝이 둥근 긴 구멍(2차원)."""
    return rrect(w, h, min(w, h) / 2 - 1e-5, k, cx, cy)


def round2(poly, r, k=4):
    """다각형의 모퉁이를 둥글립니다(2차원). r은 수나 모퉁이마다의 목록."""
    P = [np.array(p, float) for p in poly]
    n = len(P)
    out = []
    for i in range(n):
        a, b, c = P[i - 1], P[i], P[(i + 1) % n]
        rr = r[i] if hasattr(r, '__len__') else r
        u, w = a - b, c - b
        lu, lw = np.linalg.norm(u), np.linalg.norm(w)
        u, w = u / lu, w / lw
        ang = math.acos(max(-1, min(1, u @ w)))
        if rr <= 1e-6 or ang > math.pi - 0.02:
            out.append(tuple(b))
            continue
        t = min(rr / math.tan(ang / 2), 0.48 * lu, 0.48 * lw)
        q = t * math.tan(ang / 2)
        cen = b + (u + w) / np.linalg.norm(u + w) * (q / math.sin(ang / 2))
        v0, v1 = b + u * t - cen, b + w * t - cen
        th = math.pi - ang
        for j in range(k + 1):
            s = j / k
            v = (math.sin((1 - s) * th) * v0 + math.sin(s * th) * v1) / math.sin(th)
            out.append(tuple(cen + v))
    return out


def loft(rings, caps=True, smooth=35.0, closed=True, loop=False):
    """점의 수가 같은 고리들을 이어 붙입니다. loop: 끝 고리를 첫 고리에 이어(고리가 열린 줄이면 두 끝의 테두리도 막아) 벽 속이 보이지 않게 닫음."""
    m, n = len(rings[0]), len(rings)
    co = [c for r in rings for c in r]
    fs = []
    for i in range(n if loop else n - 1):
        j = (i + 1) % n
        for a in range(m if closed else m - 1):
            b = (a + 1) % m
            fs.append((i * m + a, i * m + b, j * m + b, j * m + a))
    if caps:
        fs.append(tuple(range(m - 1, -1, -1)))
        fs.append(tuple((n - 1) * m + a for a in range(m)))
    if loop and not closed:
        fs.append(tuple(i * m for i in range(n)))
        fs.append(tuple(i * m + m - 1 for i in range(n - 1, -1, -1)))
    p = Piece(co, fs, smooth)
    bm = _bm(p)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _un(bm, smooth)


def hexbolt(r=0.009, h=0.007, washer=True, n=6):
    """육각 볼트 머리(와셔 포함). z=0이 닿는 면, +z가 머리."""
    b = 0.18 * r
    a = [2 * math.pi * i / 6 for i in range(6)]
    rings = [[(q * math.cos(t), q * math.sin(t), z) for t in a] for q, z in ((r, 0.0), (r, h - b * 0.6), (r - b, h))]
    p = loft(rings)
    if washer:
        p = p + lathe([(0, 0.0), (r * 1.45, 0.0), (r * 1.45, 0.0016), (r * 1.0, 0.0018), (0, 0.0018)], 14)
    return p


def rivet(r=0.006, h=0.003, n=10):
    return lathe([(r, 0.0), (r * 0.93, h * 0.55), (r * 0.6, h * 0.93), (0, h)], n, smooth=80)


def link(l=0.052, w=0.034, r=0.0052, k=6, n=12):
    """쇠사슬 한 고리(z를 따라 길쭉함)."""
    s = l / 2 - w / 2
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        y = (w / 2 - r) * math.cos(a)
        z = (w / 2 - r) * math.sin(a) + (s if math.sin(a) >= 0 else -s)
        pts.append((0, y, z))
    return sweep(pts, circle(r, k), closed=True, smooth=80)


def chain(pts, l=0.052, w=0.034, r=0.0052):
    """길을 따라 고리를 번갈아 돌려 놓은 쇠사슬: (모양, [(돌림, 자리)...])"""
    path = spline(pts, 0.004)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
    pitch = l - 2.35 * r
    n = int(L[-1] / pitch)
    out = []
    for i in range(n):
        s = (i + 0.5) * pitch
        c = np.array([np.interp(s, L, path[:, k]) for k in range(3)])
        d = np.array([np.interp(min(s + 0.01, L[-1]), L, path[:, k]) - np.interp(max(s - 0.01, 0), L, path[:, k]) for k in range(3)])
        R = look(d) @ rot('z', 45 if i % 2 else -45)
        out.append((R, c))
    return out


# ---------------------------------------------------------------- 모으기

class Bag:
    def __init__(self):
        self.items = []

    def add(self, p, mat='paint', bone='base', share=None, tag='', uv=None):
        """share: 모양이 같은 조각끼리 그림 자리를 나눠 쓰게 하는 이름. uv: 점마다의 그림 자리(글씨 조각만)."""
        self.items.append(dict(p=p, mat=mat, bone=bone, share=share, tag=tag, uv=uv))
        return p

    def many(self, p, places, mat='paint', bone='base', share=None, tag=''):
        """같은 조각을 여러 자리에. places는 (돌림 3x3, 자리) 목록."""
        for R, t in places:
            q = p.copy()
            q.co = q.co @ np.asarray(R).T + np.asarray(t)
            self.items.append(dict(p=q, mat=mat, bone=bone, share=share, tag=tag, uv=None))

    def bolts(self, pts, d, r=0.009, h=0.007, mat='paint', bone='base', washer=True, spin=None):
        """점마다 d 쪽을 보는 볼트. spin은 돌린 각(없으면 자리마다 다르게)."""
        p = hexbolt(r, h, washer)
        pl = []
        for i, c in enumerate(pts):
            dd = d[i] if hasattr(d[0], '__len__') else d
            a = spin if spin is not None else (i * 37.0 + 11.0 * len(self.items)) % 60.0
            pl.append((look(dd) @ rot('z', a), c))
        self.many(p, pl, mat, bone, 'bolt%d_%d_%d' % (round(r * 1e4), round(h * 1e4), washer))

    def rivets(self, pts, d, r=0.006, h=0.003, mat='paint', bone='base'):
        p = rivet(r, h)
        self.many(p, [(look(d), c) for c in pts], mat, bone, 'rivet%d' % round(r * 1e4))

    def tris(self):
        return sum(sum(len(f) - 2 for f in i['p'].faces) for i in self.items)


def around(n, r, axis='z', a0=0.0, center=(0, 0, 0), h=0.0, span=360.0):
    """원둘레의 점 n개."""
    F = _frame(axis)
    c = np.array(center, float)
    return [c + F @ np.array([r * math.cos((a0 + span * i / n) * RAD), r * math.sin((a0 + span * i / n) * RAD), h]) for i in range(n)]
