"""드론 A를 이루는 도형들. 좌표는 게임과 같아요: +z 앞, +x 드론의 왼쪽, +y 위, 미터.
도형은 모두 bmesh로 짓고, 돌림·튜브는 펼친 그림 좌표(UV)를 미터로 함께 적어요(나머지는 unwrap.py가 펼침)."""
import bpy, bmesh, math
import numpy as np
from mathutils import Matrix, Vector, geometry

TAU = math.pi * 2

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def V(*a): return Vector(a)
def T(x, y, z): return Matrix.Translation((x, y, z))
def RX(d): return Matrix.Rotation(math.radians(d), 4, 'X')
def RY(d): return Matrix.Rotation(math.radians(d), 4, 'Y')
def RZ(d): return Matrix.Rotation(math.radians(d), 4, 'Z')
def S(x, y, z): return Matrix.Diagonal((x, y, z, 1.0))
def frame(o, x, y, z):   # the matrix whose columns are x, y, z, at o
    m = Matrix.Identity(4)
    for i, c in enumerate((x, y, z)):
        for j in range(3): m[j][i] = c[j]
    for j in range(3): m[j][3] = o[j]
    return m
def aim(o, d, up=(0, 1, 0)):
    """a frame at o whose y runs along d (a lathe's axis, a screw's way out)"""
    y = Vector(d).normalized(); u = Vector(up)
    if abs(y.dot(u)) > 0.95: u = Vector((0, 0, 1)) if abs(y.z) < 0.9 else Vector((1, 0, 0))
    x = u.cross(y).normalized() if abs(y.dot(u)) < 0.999 else Vector((1, 0, 0)); z = x.cross(y).normalized()
    return frame(o, x, y, z)

def obj(bm, name, sharp=38.0, weighted=True):
    """a bmesh made an object: smooth but for the edges sharper than `sharp` degrees, its flat faces kept flat (weighted normals)"""
    bm.normal_update(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(sharp))
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o['weighted'] = 1 if weighted else 0
    return o

# ---------------------------------------------------------------- flat outlines ----------------------------------------------------------------
def fillet(pts, r, n=4):
    """a closed outline with its corners rounded: r one radius for all, or one for each corner"""
    out = []; k = len(pts); rs = [r] * k if not hasattr(r, '__len__') else list(r)
    for i in range(k):
        a = Vector(pts[i - 1]); b = Vector(pts[i]); c = Vector(pts[(i + 1) % k]); u = (a - b); v = (c - b)
        lu, lv = u.length, v.length; u /= lu; v /= lv; ang = math.acos(max(-1.0, min(1.0, u.dot(v))))
        if rs[i] <= 0 or ang > math.pi - 0.02: out.append(tuple(b)); continue
        t = min(rs[i] / math.tan(ang / 2), lu * 0.49, lv * 0.49); rr = t * math.tan(ang / 2)
        p0 = b + u * t; p1 = b + v * t; m = (u + v).normalized(); o = b + m * (rr / math.sin(ang / 2))
        a0 = math.atan2(p0.y - o.y, p0.x - o.x); a1 = math.atan2(p1.y - o.y, p1.x - o.x); d = (a1 - a0 + math.pi) % TAU - math.pi
        for j in range(n + 1): q = a0 + d * j / n; out.append((o.x + rr * math.cos(q), o.y + rr * math.sin(q)))
    return out
def rrect(w, h, r, n=4, cx=0.0, cy=0.0):
    x, y = w / 2, h / 2; return [(p[0] + cx, p[1] + cy) for p in fillet([(-x, -y), (x, -y), (x, y), (-x, y)], r, n)]
def circle(r, n, cx=0.0, cy=0.0): return [(cx + r * math.cos(TAU * i / n), cy + r * math.sin(TAU * i / n)) for i in range(n)]
def area2(p): return sum(p[i - 1][0] * p[i][1] - p[i][0] * p[i - 1][1] for i in range(len(p))) / 2
def ccw(p): return list(p) if area2(p) > 0 else list(reversed(p))
def inset(p, d):
    """an outline drawn in by d (a counter-clockwise one; a hole's drawn out)"""
    out = []; k = len(p)
    for i in range(k):
        a = Vector(p[i - 1]); b = Vector(p[i]); c = Vector(p[(i + 1) % k]); u = (b - a); v = (c - b)
        if u.length < 1e-9: u = v
        if v.length < 1e-9: v = u
        n0 = Vector((-u.y, u.x)).normalized(); n1 = Vector((-v.y, v.x)).normalized(); m = n0 + n1
        if m.length < 1e-6: m = n0
        m.normalize(); out.append(tuple(b + m * (d / max(0.35, m.dot(n0)))))
    return out

def slab(outline, depth, bevel=0.0, holes=(), seg=2, xf=None, name='slab', both=True, hole_bevel=None):
    """an outline (x, y) stood out along z from -depth/2 to depth/2, its rims rounded over by bevel; holes go right through"""
    loops = [ccw(outline)] + [list(reversed(ccw(h))) for h in holes]; bm = bmesh.new(); h = depth / 2
    uv = None; steps = []
    if bevel > 0:
        for j in range(seg + 1): a = math.pi / 2 * j / seg; steps.append((bevel * (1 - math.sin(a)), h - bevel * (1 - math.cos(a))))   # (inset, z): from the flat to the side
    else: steps = [(0.0, h)]
    rings = []   # for each loop: from the front's flat rim over the side to the back's
    for li, lp in enumerate(loops):
        b_k = 1.0 if (li == 0 or hole_bevel is None or bevel <= 0) else hole_bevel / bevel
        rows = []
        for ins, z in steps: rows.append((inset(lp, ins * b_k) if ins > 0 else lp, h - (h - z) * b_k))
        back = [(q, -z) for q, z in reversed(rows)] if both else [(lp, -h)]
        rows += back if bevel > 0 or both else [(lp, -h)]
        if bevel <= 0: rows = [(lp, h), (lp, -h)]
        rings.append([[bm.verts.new((x, y, z)) for x, y in q] for q, z in rows])
    for r in rings:
        for a, b in zip(r, r[1:]):
            k = len(a)
            for i in range(k):
                j = (i + 1) % k; bm.faces.new((a[i], b[i], b[j], a[j]))
    for idx, sgn in ((0, 1), (-1, -1)):   # the two flat faces, cut into triangles round the holes
        vs = [v for r in rings for v in r[idx]]
        tris = geometry.tessellate_polygon([[v.co.copy() for v in r[idx]] for r in rings])
        for t in tris:
            f = [vs[i] for i in t]
            try: bm.faces.new(f)
            except ValueError: pass
    bmesh.ops.dissolve_limit(bm, angle_limit=0.001, verts=bm.verts, edges=[e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(1.0) < 0.001], delimit=set())
    if xf is not None: bm.transform(xf)
    return obj(bm, name)

# ---------------------------------------------------------------- boxes ----------------------------------------------------------------
def box(sx, sy, sz, bevel=0.0, seg=2, xf=None, name='box', taper=None):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    if taper:   # (tx, tz): the top's size to the foot's
        for v in bm.verts:
            if v.co.y > 0: v.co.x *= taper[0]; v.co.z *= taper[1]
    if bevel > 0: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=seg, profile=0.5, affect='EDGES', clamp_overlap=True)
    if xf is not None: bm.transform(xf)
    return obj(bm, name)

def loft(sections, name='loft', caps=True, xf=None, sharp=38.0):
    """rings of the same number of points (3D), joined one to the next"""
    bm = bmesh.new(); rows = [[bm.verts.new(p) for p in s] for s in sections]
    for a, b in zip(rows, rows[1:]):
        k = len(a)
        for i in range(k): j = (i + 1) % k; bm.faces.new((a[i], a[j], b[j], b[i]))
    if caps: bm.faces.new(list(reversed(rows[0]))); bm.faces.new(rows[-1])
    if xf is not None: bm.transform(xf)
    return obj(bm, name, sharp)

# ---------------------------------------------------------------- turned pieces ----------------------------------------------------------------
def lathe(profile, n=32, name='lathe', sharp=38.0, xf=None, arc=(0.0, TAU), uv_r=None):
    """a profile of (radius, height) turned about y; a radius of 0 closes it. Its sides are unrolled, its flat ends laid out round"""
    bm = bmesh.new(); uv = bm.loops.layers.uv.new('uv'); full = abs(arc[1] - arc[0] - TAU) < 1e-6; m = n if full else n + 1
    rows = []
    for r, h in profile:
        if r <= 1e-7: v = bm.verts.new((0, h, 0)); rows.append([v] * m)
        else: rows.append([bm.verts.new((r * math.sin(arc[0] + (arc[1] - arc[0]) * i / n), h, r * math.cos(arc[0] + (arc[1] - arc[0]) * i / n))) for i in range(m)])
    # the runs of side and of end
    kinds = []
    for (r0, h0), (r1, h1) in zip(profile, profile[1:]): kinds.append('side' if abs(h1 - h0) >= abs(r1 - r0) * 0.75 else 'end')
    i = 0; at = 0.0; run_id = 0
    while i < len(kinds):
        j = i
        while j < len(kinds) and kinds[j] == kinds[i]: j += 1
        rs = [profile[q][0] for q in range(i, j + 1)]; R = uv_r or max(rs); s = 0.0; at += 0.05
        for q in range(i, j):
            r0, h0 = profile[q]; r1, h1 = profile[q + 1]; ln = math.hypot(r1 - r0, h1 - h0)
            for c in range(n):
                d = (c + 1) % n if full else c + 1; vs = [rows[q][c], rows[q][d], rows[q + 1][d], rows[q + 1][c]]; an = [c, c + 1, c + 1, c]; rr = [r0, r0, r1, r1]; ss = [s, s, s + ln, s + ln]
                keep = []; [keep.append(k) for k in range(4) if vs[k] not in [vs[w] for w in keep]]
                if len(keep) < 3: continue
                f = bm.faces.new([vs[k] for k in keep])
                for lp, k in zip(f.loops, keep):
                    th = arc[0] + (arc[1] - arc[0]) * an[k] / n
                    if kinds[i] == 'side': lp[uv].uv = (th * R + 10.0 * run_id, ss[k])
                    else: lp[uv].uv = (rr[k] * math.sin(th) + 10.0 * run_id, rr[k] * math.cos(th))
            s += ln
        i = j; run_id += 1
    if xf is not None: bm.transform(xf)
    o = obj(bm, name, sharp); o['uv'] = 1
    return o

def smooth_path(pts, step=0.006, closed=False):
    """a curve through the points (Catmull-Rom), its points `step` apart or so"""
    P = [Vector(p) for p in pts]; out = []; k = len(P)
    rng = range(k if closed else k - 1)
    for i in rng:
        p1 = P[i]; p2 = P[(i + 1) % k]; p0 = P[i - 1] if (i > 0 or closed) else p1 * 2 - p2; p3 = P[(i + 2) % k] if (i + 2 < k or closed) else p2 * 2 - p1
        n = max(2, int(math.ceil((p2 - p1).length / step)))
        for j in range(n):
            t = j / n; t2 = t * t; t3 = t2 * t
            out.append(0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3))
    if not closed: out.append(P[-1])
    return out

def sweep(path, section, name='sweep', closed=False, caps=True, up=None, sharp=38.0, radii=None, xf=None):
    """a section (x across, y up) carried along a path, never twisting; radii: how big it is at each point"""
    P = [Vector(p) for p in path]; k = len(P); bm = bmesh.new(); uv = bm.loops.layers.uv.new('uv'); rows = []
    t0 = (P[1] - P[0]).normalized(); u = Vector(up) if up is not None else (Vector((0, 1, 0)) if abs(t0.y) < 0.9 else Vector((1, 0, 0)))
    s = 0.0; ss = []
    per = [0.0]; sec = section
    for i in range(len(sec)): a = sec[i]; b = sec[(i + 1) % len(sec)]; per.append(per[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    for i in range(k):
        if closed: t = (P[(i + 1) % k] - P[i - 1]).normalized()
        else: t = ((P[min(i + 1, k - 1)] - P[max(i - 1, 0)])).normalized()
        side = t.cross(u)
        if side.length < 1e-6: side = t.orthogonal()
        side.normalize(); u = side.cross(t).normalized(); q = 1.0 if radii is None else radii[i]
        if i: s += (P[i] - P[i - 1]).length
        ss.append(s); rows.append([bm.verts.new(P[i] + side * (a * q) + u * (b * q)) for a, b in sec])
    n = len(sec); pairs = list(zip(range(k - 1), range(1, k))) + ([(k - 1, 0)] if closed else [])
    for a, b in pairs:
        sa = ss[a]; sb = ss[b] if b else s + (P[0] - P[-1]).length
        for i in range(n):
            j = (i + 1) % n; f = bm.faces.new((rows[a][i], rows[a][j], rows[b][j], rows[b][i]))
            for lp, c in zip(f.loops, ((per[i], sa), (per[i + 1], sa), (per[i + 1], sb), (per[i], sb))): lp[uv].uv = c
    if caps and not closed:
        for r, off, rev in ((rows[0], 10.0, True), (rows[-1], 20.0, False)):
            f = bm.faces.new(list(reversed(r)) if rev else r)
            for lp in f.loops:
                i = r.index(lp.vert); lp[uv].uv = (off + sec[i][0], sec[i][1])
    if xf is not None: bm.transform(xf)
    o = obj(bm, name, sharp, weighted=False); o['uv'] = 1
    return o
def wire(pts, r, n=7, step=0.007, name='wire', closed=False, caps=False):
    return sweep(smooth_path(pts, step, closed), circle(r, n), name, closed, caps, sharp=80)

# ---------------------------------------------------------------- cutting ----------------------------------------------------------------
def cut(a, b, op='DIFFERENCE', keep=False):
    """a cut by b (or by several), a's faces redrawn; b goes"""
    for t in (b if isinstance(b, (list, tuple)) else [b]):
        m = a.modifiers.new('cut', 'BOOLEAN'); m.operation = op; m.object = t; m.solver = 'EXACT'
        dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(a.evaluated_get(dg)); a.modifiers.clear(); a.data = me
        if not keep: bpy.data.objects.remove(t)
    return a
def rim(o, w, seg=2, angle=35.0, sharp=38.0):
    """the sharp edges of a cut piece rounded over"""
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6); bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(1.0), verts=bm.verts, edges=bm.edges, delimit=set())
    es = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0.0) > math.radians(angle)]
    bmesh.ops.bevel(bm, geom=es, offset=w, segments=seg, profile=0.5, affect='EDGES', clamp_overlap=True)
    name = o.name; bpy.data.objects.remove(o); return obj(bm, name, sharp)
def finish(o, sharp=38.0):
    """a cut piece's edges looked over again: smooth but for the sharp ones"""
    me = o.data
    for p in me.polygons: p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(sharp)); return o
def move(o, xf):
    o.data.transform(xf)
    if xf.determinant() < 0: o.data.flip_normals()   # (a mirrored piece: its faces out again)
    return o
def join(objs, name):
    bm = bmesh.new()
    for o in objs: bm.from_mesh(o.data); bpy.data.objects.remove(o)
    return obj(bm, name)

def screw(r=0.0026, h=0.0016, n=8, name='screw'):
    """a button head: its socket is in the picture (paint.py), a hundred and more of them go on the drone"""
    return lathe([(r, 0.0), (r * 0.78, h), (0, h)], n, name, sharp=70)
