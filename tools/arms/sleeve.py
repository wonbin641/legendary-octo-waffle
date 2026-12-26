"""소매: 아래팔에 천을 씌우고 길이를 조금 눌러 주름을 만든다(블렌더의 천 시뮬레이션). 아래팔의 축이 +z(손 쪽), 원점은 손목"""
import numpy as np, sys, pickle, time
W = 'w/'
def limb():
    """아래팔의 굵기: 축을 따라 (자리, 방향마다의 반지름). 틀의 몸에서 재고, 팔꿈치 너머는 그대로 이어 감"""
    from pose import D, J, S; from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    X, T = D['X'], D['T']; o = J[S('wrist')][0]; e = J[S('lowerarm01')][0]; ax = (o - e) / np.linalg.norm(o - e); x = np.array([1., 0, 0]); x -= ax * (x @ ax); x /= np.linalg.norm(x); y = np.cross(ax, x); R = np.stack([x, y, ax], 1)
    Y = (X - o) @ R; sc = rs.EmbreeScene(); TriangleMesh(sc, Y[T].astype(np.float32)); zz = np.linspace(-.262, .012, 60); ph = np.linspace(0, 2 * np.pi, 72, endpoint=False); O = np.stack(np.meshgrid(zz, ph, indexing='ij'), -1).reshape(-1, 2); P = np.c_[np.zeros(len(O)), np.zeros(len(O)), O[:, 0]].astype(np.float32); d = np.c_[np.cos(O[:, 1]), np.sin(O[:, 1]), np.zeros(len(O))].astype(np.float32); far = sc.run(P, d, output=1); r = np.where(far['primID'] >= 0, far['tfar'], np.nan).reshape(60, 72)
    for i in range(59, -1, -1):
        if np.isnan(r[i]).any(): r[i] = r[i + 1] if i < 59 and not np.isnan(r[i + 1]).any() else np.nanmean(r[i])
    return R, zz, ph, r
import os
NU, NV, Z0, Z1 = int(os.environ.get('NU', 64)), int(os.environ.get('NV', 88)), -.024, -.335
BEND, TENS, TWIST, TAG = float(os.environ.get('BEND', 12)), float(os.environ.get('TENS', 15)), float(os.environ.get('TWIST', 14)), os.environ.get('TAG', '')
def run(short=.09, frames=70, seed=3):
    import bpy
    R, zz, ph, r = limb(); print('반지름 mm 손목 %.0f 가운데 %.0f 팔꿈치 %.0f' % tuple(r[[54, 28, 4]].mean(1) * 1000)); K = 10.
    rad = lambda z, p: np.array([np.interp(z, zz, np.array([np.interp(q % (2 * np.pi), np.r_[ph, 2 * np.pi], np.r_[row, row[0]]) for row in r])) for q in p]).T
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.gravity = (0, 0, 0)
    def ob(n, V, F): me = bpy.data.meshes.new(n); me.from_pydata(V.tolist(), [], F.tolist()); me.update(); o = bpy.data.objects.new(n, me); bpy.context.collection.objects.link(o); return o
    g = lambda a, b: np.stack([(np.arange(a)[None] + np.arange(b - 1)[:, None] * a).ravel(), ((np.arange(a) + 1) % a + np.arange(b - 1)[:, None] * a).ravel(), ((np.arange(a) + 1) % a + (np.arange(b - 1)[:, None] + 1) * a).ravel(), (np.arange(a)[None] + (np.arange(b - 1)[:, None] + 1) * a).ravel()], 1)
    pc = np.linspace(0, 2 * np.pi, 48, endpoint=False); zc = np.linspace(-.40, .0, 60); rc = rad(np.maximum(zc, -.255), pc) + .0015; Vc = np.stack([rc * np.cos(pc), rc * np.sin(pc), np.repeat(zc[:, None], 48, 1)], -1).reshape(-1, 3) * K; arm = ob('arm', Vc, g(48, 60)); arm.modifiers.new('c', 'COLLISION'); arm.collision.thickness_outer = .02; arm.collision.cloth_friction = 12.
    p = np.linspace(0, 2 * np.pi, NU, endpoint=False); t = np.linspace(0, 1, NV); L = (Z0 - Z1) / (1 - short); z = Z0 - t * L; rr = rad(np.clip(Z0 - t * (Z0 - Z1), -.255, .01), p); e = np.clip((t * L - .028) / .035, 0, 1); e = e * e * (3 - 2 * e); rr = rr + .0055 + .0075 * e[:, None]; rng = np.random.default_rng(seed)
    from scipy.ndimage import gaussian_filter; nz = gaussian_filter(rng.normal(size=(NV, NU)), (NV / 26, NU / 13), mode=('nearest', 'wrap')); rr = rr + nz / nz.std() * .0011 * e[:, None]
    V = np.stack([rr * np.cos(p), rr * np.sin(p), np.repeat(z[:, None], NU, 1)], -1).reshape(-1, 3) * K; o = ob('sleeve', V, g(NU, NV)); vg = o.vertex_groups.new(name='pin'); top = np.arange(NV * NU).reshape(NV, NU); vg.add(top[:max(3, int(NV * .075))].ravel().tolist(), 1., 'REPLACE'); vg.add(top[-3:].ravel().tolist(), 1., 'REPLACE')
    o.shape_key_add(name='B'); k = o.shape_key_add(name='push'); move = (Z1 - z[-1]) * K; w = np.zeros(NV); w[-3:] = 1
    co = V.copy().reshape(NV, NU, 3); co[-3:, :, 2] += move; a_ = np.radians(TWIST); xx, yy = co[-3:, :, 0].copy(), co[-3:, :, 1].copy(); co[-3:, :, 0] = xx * np.cos(a_) - yy * np.sin(a_); co[-3:, :, 1] = xx * np.sin(a_) + yy * np.cos(a_); k.data.foreach_set('co', co.ravel()); k.value = 0; k.keyframe_insert('value', frame=1); k.value = 1; k.keyframe_insert('value', frame=int(frames * .7))
    m = o.modifiers.new('cloth', 'CLOTH'); s = m.settings; s.vertex_group_mass = 'pin'; s.quality = 5; s.mass = .25; s.tension_stiffness = TENS; s.compression_stiffness = TENS; s.shear_stiffness = TENS * .35; s.bending_stiffness = BEND; s.tension_damping = 12; s.compression_damping = 12; s.shear_damping = 8; s.bending_damping = 1.; s.air_damping = 2.; c = m.collision_settings; c.distance_min = .02; c.collision_quality = 2; c.use_self_collision = False; c.self_distance_min = .012
    sc.frame_start = 1; sc.frame_end = frames; m.point_cache.frame_start = 1; m.point_cache.frame_end = frames; dg = bpy.context.evaluated_depsgraph_get(); t0 = time.time()
    for f in range(1, frames + 1): sc.frame_set(f)
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); q = np.zeros(NV * NU * 3); ev.data.vertices.foreach_get('co', q); q = q.reshape(-1, 3) / K; print(TAG, '천 %.0fs' % (time.time() - t0), q.min(0), q.max(0)); np.savez(W + 'sleeve%s.npz' % TAG, P=q, NU=NU, NV=NV, R=R, zz=zz, ph=ph, r=r); return q
def quads(a=NU, b=NV):
    i = np.arange(a * b).reshape(b, a); j = np.roll(i, -1, 1); return np.stack([i[:-1].ravel(), i[1:].ravel(), j[1:].ravel(), j[:-1].ravel()], 1)
if __name__ == '__main__':
    import cv2; a = dict(x.split('=') for x in sys.argv[1:]); q = run(float(a.get('short', .09)), int(a.get('frames', 60)))
    import ray; from glove import look, tri; F = tri(quads()); n = ray.normals(q, F); s = np.sign((n * np.c_[q[:, :2], 0 * q[:, 2]]).sum(1).mean()); print('바깥', s); look([(q, F if s > 0 else F[:, ::-1], (.17, .20, .26))], W + 'sl%s.png' % TAG, views=[((-.42, -.10, .10), (0, 0, 1)), ((-.10, -.42, .10), (0, 0, 1)), ((.42, .0, .10), (0, 0, 1)), ((-.2, -.22, .34), (0, 0, 1))], at=(0, 0, -.17))
