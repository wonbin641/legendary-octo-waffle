"""받아 온 소품들을 가볍게 줄이고, 그림을 한 장(색)과 또 한 장(요철과 거칠기)에 모읍니다.

    python props.py <받은 곳> <일하는 곳> <나올 곳>

일하는 곳에 props.npz(이름마다 삼각형, 법선, 그림 자리, 크기)를, 나올 곳에 props.webp와 props_n.webp를 씁니다.
"""
import os
import sys
import cv2
import numpy as np

# 이름: (받은 모델, 쓰는 조각의 이름에 든 말(없으면 모두), 뺄 말, 남길 삼각형, 그림 칸의 크기, 돌림(도))
LIST = {
    'concrete_road_barrier': ('concrete_road_barrier', None, None, 900, 512, 0),
    'concrete_road_barrier_02': ('concrete_road_barrier_02', None, None, 700, 512, 0),
    'wooden_military_crate': ('wooden_military_crate', None, None, 1500, 512, 0),
    'old_military_crate': ('old_military_crate', '_a', None, 1300, 512, 0),
    'old_military_crate_open': ('old_military_crate', '_b', None, 1300, 0, 0),
    'ammo_box': ('ammo_box', None, None, 700, 256, 0),
    'Barrel_01': ('Barrel_01', None, None, 900, 512, 0),
    'barrel_03': ('barrel_03', None, None, 800, 512, 0),
    'metal_jerrycan_green': ('metal_jerrycan_green', None, None, 900, 256, 0),
    'old_tyre': ('old_tyre', None, None, 700, 256, 0),
    'portable_generator': ('portable_generator', None, None, 3200, 512, 0),
    'exterior_aircon_unit': ('exterior_aircon_unit', '=exterior_aircon_unit', None, 1500, 512, 0),
    'utility_box_01': ('utility_box_01', None, None, 900, 512, 0),
    'utility_box_02': ('utility_box_02', None, None, 1000, 256, 0),
    'power_box_01': ('power_box_01', None, None, 1500, 256, 0),
    'fire_hydrant': ('fire_hydrant', '', '_aged', 2200, 256, 0),
    'korean_fire_extinguisher_01': ('korean_fire_extinguisher_01', None, None, 1500, 256, 0),
    'old_military_compressor': ('old_military_compressor', None, None, 4500, 512, 0),
    'hand_truck': ('hand_truck', None, None, 1500, 256, 0),
    'metal_tool_chest': ('metal_tool_chest', None, None, 1500, 256, 0),
    'metal_trash_can': ('metal_trash_can', '', '_rust', 1300, 256, 0),
    'cardboard_box_01': ('cardboard_box_01', None, None, 700, 256, 0),
    'metal_office_desk': ('metal_office_desk', None, None, 1500, 256, 0),
    'SchoolChair_01': ('SchoolChair_01', None, None, 1100, 256, 0),
    'vintage_radio_transceiver': ('vintage_radio_transceiver', None, None, 4500, 256, 0),
    'projector_screen': ('projector_screen', None, None, 1400, 256, 0),
    'classic_laptop': ('classic_laptop', None, None, 1500, 256, 0),
    'industrial_storage_cart': ('industrial_storage_cart', None, None, 2200, 256, 0),
    'flood_light': ('flood_lights', 'standing_double_a', 'cable', 2600, 256, 0),
    'medical_box': ('medical_box', None, None, 900, 256, 0),
    'small_lpg_tank': ('small_lpg_tank', None, None, 1200, 256, 0),
    'cement_bag': ('cement_bag', None, None, 500, 256, 0),
}
ATLAS = 2048
TONE = {'wooden_military_crate': (.30, (.98, 1.42, 1.30))}


def shelf(sizes):
    """칸 나누기: 모두 2의 거듭제곱이라, 큰 것부터 네모를 넷으로 쪼개 가며 차례로 놓으면 빈틈이 없음."""
    pos, at = {}, 0
    u = min(sizes.values())
    for k in sorted(sizes, key=lambda k: -sizes[k]):
        s = sizes[k]
        x = y = 0
        for b in range(16):
            x |= (at >> (2 * b) & 1) << b
            y |= (at >> (2 * b + 1) & 1) << b
        assert x * u + s <= ATLAS and y * u + s <= ATLAS, '그림이 넘침'
        pos[k] = (x * u, y * u, s)
        at += (s // u) ** 2
    print('그림을 채운 만큼 %.2f' % (at * u * u / ATLAS ** 2))
    return pos


def bring(path, want, no, target):
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    obs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    if want:
        obs = [o for o in obs if (o.name == want[1:] if want[0] == '=' else want in o.name)]
    if want is not None and no:
        obs = [o for o in obs if no not in o.name]
    assert obs, (path, want, [o.name for o in bpy.context.scene.objects])
    V, F, U, M = [], [], [], []
    tot = sum(len(o.data.loop_triangles) or sum(len(p.vertices) - 2 for p in o.data.polygons) for o in obs)
    for o in obs:
        me = o.data
        n0 = sum(len(p.vertices) - 2 for p in me.polygons)
        r = min(1.0, target / tot)
        if r < 1 and n0 > 24:
            import bmesh
            bm = bmesh.new()
            bm.from_mesh(me)
            bmesh.ops.triangulate(bm, faces=bm.faces)
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
            bm.to_mesh(me)
            bm.free()
            m = o.modifiers.new('d', 'DECIMATE')
            m.ratio = max(r, 12 / n0)
            m.use_collapse_triangulate = True
            m.delimit = set()
        dg = bpy.context.evaluated_depsgraph_get()
        ev = o.evaluated_get(dg).to_mesh()
        ev.calc_loop_triangles()
        co = np.empty(len(ev.vertices) * 3)
        ev.vertices.foreach_get('co', co)
        w = np.array(o.matrix_world)
        co = co.reshape(-1, 3) @ w[:3, :3].T + w[:3, 3]
        t = np.empty(len(ev.loop_triangles) * 3, int)
        ev.loop_triangles.foreach_get('vertices', t)
        l = np.empty(len(ev.loop_triangles) * 3, int)
        ev.loop_triangles.foreach_get('loops', l)
        uv = np.empty(len(ev.loops) * 2)
        ev.uv_layers.active.data.foreach_get('uv', uv)
        mi = np.empty(len(ev.loop_triangles), int)
        ev.loop_triangles.foreach_get('material_index', mi)
        names = [s.material.name if s.material else '' for s in o.material_slots]
        V.append(co[t].reshape(-1, 3, 3))
        U.append(uv.reshape(-1, 2)[l].reshape(-1, 3, 2))
        M += [names[k] if k < len(names) else '' for k in mi]
    v, u = np.concatenate(V), np.concatenate(U)
    v = np.stack([v[..., 0], v[..., 2], -v[..., 1]], -1)
    lo, hi = v.reshape(-1, 3).min(0), v.reshape(-1, 3).max(0)
    v -= [(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]
    return v, u, np.array(M), tot


def normals(v, ang=42.0):
    """이웃한 면과의 각이 작으면 매끈하게."""
    k = np.round(v.reshape(-1, 3), 4)
    _, inv = np.unique(k, axis=0, return_inverse=True)
    inv = inv.reshape(-1, 3)
    f = np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0])
    fu = f / np.maximum(np.linalg.norm(f, axis=1), 1e-12)[:, None]
    by = [[] for _ in range(inv.max() + 1)]
    for i, t in enumerate(inv):
        for q in t:
            by[q].append(i)
    c = np.cos(np.radians(ang))
    out = np.empty_like(v)
    for i, t in enumerate(inv):
        for j, q in enumerate(t):
            n = sum(f[w] for w in by[q] if fu[w] @ fu[i] > c)
            out[i, j] = n / max(1e-12, np.linalg.norm(n))
    return out


def main(src, work, out):
    A = np.full((ATLAS, ATLAS, 3), 110, np.uint8)
    B = np.full((ATLAS, ATLAS, 3), (230, 128, 128), np.uint8)
    pos = shelf({k: s[4] for k, s in LIST.items() if s[4]})
    pack = {}
    for k, (name, want, no, target, cell, spin) in LIST.items():
        d = f'{src}/models/{name}'
        v, u, m, tot = bring(f'{d}/{name}.gltf', want, no, target)
        home = k if cell else next(q for q, s in LIST.items() if s[0] == name and s[4])
        x, y, s = pos[home]
        if cell:
            fs = sorted(os.listdir(f'{d}/textures'))
            pick = [f for f in fs if f.endswith('.jpg') and 'glass' not in f and 'paper' not in f and '_02_' not in f.replace(name, '~') and 'accessor' not in f and 'emissive' not in f and (not no or no.strip('_') not in f) and 'rusted' not in f]
            if name == 'projector_screen':
                pick = [f for f in pick if 'frame' in f]

            def tex(suf):
                q = [f for f in pick if suf in f]
                return cv2.imread(f'{d}/textures/{q[0]}') if q else None
            c, n, a = tex('_diff'), tex('_nor_gl'), tex('_arm')
            assert c is not None and n is not None and a is not None, (k, fs)
            r = lambda q: cv2.resize(q, (s, s), interpolation=cv2.INTER_AREA)
            c, n, a = r(c).astype(float), r(n).astype(float), r(a).astype(float)
            c = 255 * (((c / 255) ** 2.2) * (.35 + .65 * a[:, :, 2:3] / 255)) ** (1 / 2.2)
            if name in TONE:                     # (빛깔을 우리 군의 것으로: 얼마나 짙게 남기는지, 파랑·초록·빨강에 곱하는 수)
                g = c.mean(2, keepdims=True)
                c = (g + (c - g) * TONE[name][0]) * TONE[name][1]
            A[y:y + s, x:x + s] = np.clip(c, 0, 255)
            B[y:y + s, x:x + s] = np.dstack([a[:, :, 1], n[:, :, 1], n[:, :, 2]])
        bad = ((u < -.01) | (u > 1.01)).any((1, 2))
        if bad.any():
            print('   그림 밖:', k, int(bad.sum()), u[bad].min(), u[bad].max())
            u = u - np.floor(u.mean(1, keepdims=True))
            u = np.clip(u, 0, 1)
        e = 1.5 / s
        u = np.clip(u, e, 1 - e)
        uv = np.stack([(x + u[..., 0] * s) / ATLAS, (y + (1 - u[..., 1]) * s) / ATLAS], -1)
        n = normals(v)
        lo, hi = v.reshape(-1, 3).min(0), v.reshape(-1, 3).max(0)
        pack[k + '/v'], pack[k + '/n'], pack[k + '/uv'], pack[k + '/box'] = v.astype(np.float32), n.astype(np.float32), uv.astype(np.float32), np.array([lo, hi])
        print(f'{k:28s} {tot:6d} -> {len(v):5d}  {np.round(hi - lo, 2)}  재질 {sorted(set(m))[:4]}')
    os.makedirs(work, exist_ok=True)
    np.savez(f'{work}/props.npz', **pack)
    cv2.imwrite(f'{out}/props.webp', A, [cv2.IMWRITE_WEBP_QUALITY, 84])
    cv2.imwrite(f'{out}/props_n.webp', B, [cv2.IMWRITE_WEBP_QUALITY, 88])
    for f in ('props', 'props_n'):
        print(f, os.path.getsize(f'{out}/{f}.webp') // 1024, 'KB')


def load(work):
    z = np.load(f'{work}/props.npz')
    d = {}
    for q in z.files:
        k, w = q.rsplit('/', 1)
        d.setdefault(k, {})[w] = z[q]
    return d


if __name__ == '__main__':
    main(*sys.argv[1:4])
