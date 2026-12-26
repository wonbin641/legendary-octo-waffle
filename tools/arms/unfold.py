"""펼치기: 장갑을 손등 쪽과 손바닥 쪽 두 장으로 가르고(솔기는 손가락 옆), 얹은 것과 소매와 함께 그림 한 장에 담는다"""
from extra import *
import scipy.sparse as sp
from scipy.sparse.csgraph import connected_components as cc_
def labels():
    P = S1[:len(U)] @ CX; n = vn(CX, Q0); c = CX[Q0].mean(1); w = CW[Q0].mean(1); fn = n[Q0].mean(1); fn /= np.linalg.norm(fn, axis=1, keepdims=True); g = -fn[:, 1] + .12
    for f in range(1, 6):
        wf = w[:, [IX[S('finger%d-%d' % (f, k))] for k in (1, 2, 3)]].sum(1); s, up, sd, r = along(c, f); b = [S('finger%d-%d' % (f, k)) for k in (1, 2, 3)]; o = [0, LEN[f][0], sum(LEN[f][:2])]; k = (s > o[1]).astype(int) + (s > o[2]); dn = np.stack([AX[x][1] for x in b])[k]; h = (fn * dn).sum(1) + (.10 if f > 1 else .05); t = ss(.35, .8, wf); g = g * (1 - t) + h * t
    L = (g < 0).astype(int); m = len(Q0); a = np.sort(np.stack([Q0, np.roll(Q0, -1, 1)], 2).reshape(-1, 2), 1); key = a[:, 0] * len(U) + a[:, 1]; o = np.argsort(key, kind='stable'); k = np.where(key[o][1:] == key[o][:-1])[0]; fa, fb = o[k] // 4, o[k + 1] // 4; A = sp.coo_matrix((np.ones(2 * len(fa)), (np.r_[fa, fb], np.r_[fb, fa])), (m, m)).tocsr()
    for _ in range(6): h = (A @ np.where(L > 0, -1., 1.)) + np.where(L > 0, -1.1, 1.1) + np.clip(g, -.3, .3) * 3; L = (h < 0).astype(int)
    for _ in range(8):
        same = L[fa] == L[fb]; q = sp.coo_matrix((np.ones(same.sum()), (fa[same], fb[same])), (m, m)); cn, l = cc_(q, directed=False); z = np.bincount(l); big = [max((z[i], i) for i in np.unique(l[L == v]))[1] for v in (0, 1)]; bad = ~np.isin(l, big)
        if not bad.any(): break
        L[bad] = 1 - L[bad]
    return L
def unwrap(parts, margin=.006):
    """parts: [(이름, 점, 네모, 이름표 또는 None, 격자의 (폭, 높이, 길이m, 길이m) 또는 None, 촘촘함)] -> 네모마다 네 모서리의 uv"""
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); V = []; Q = []; o = 0; sp_ = []
    for nm, P, q, L, g, d in parts: V.append(P); Q.append(q + o); sp_.append((sum(len(x) for x in Q[:-1]), sum(len(x) for x in Q))); o += len(P)
    V, Q = np.concatenate(V), np.concatenate(Q); me = bpy.data.meshes.new('a'); me.from_pydata((V * 10).tolist(), [], Q.tolist()); me.update(); assert len(me.polygons) == len(Q); ob = bpy.data.objects.new('a', me); bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    E = np.zeros(len(me.edges) * 2, int); me.edges.foreach_get('vertices', E); E = np.sort(E.reshape(-1, 2), 1); k_ = E[:, 0] * len(V) + E[:, 1]; srt = np.argsort(k_); lo = np.full(len(E), 9); hi = np.full(len(E), -1); sel = np.zeros(len(Q), bool); LL = np.zeros(len(Q), int)
    for (a, b), (nm, P, q, L, g, d) in zip(sp_, parts):
        if L is not None: LL[a:b] = L; sel[a:b] = True
    for i in range(4): e = np.sort(Q[:, [i, (i + 1) % 4]], 1); j = srt[np.searchsorted(k_[srt], e[:, 0] * len(V) + e[:, 1])]; np.minimum.at(lo, j, LL); np.maximum.at(hi, j, LL)
    me.edges.foreach_set('use_seam', lo != hi); me.uv_layers.new(name='uv'); me.polygons.foreach_set('select', sel); me.update(); bpy.context.tool_settings.mesh_select_mode = (False, False, True); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.unwrap(method='ANGLE_BASED', fill_holes=True, margin=.001); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH', fill_holes=True, iterations=60, margin=.001, no_flip=True); bpy.ops.object.mode_set(mode='OBJECT'); uv = np.zeros(len(Q) * 8); me.uv_layers[0].data.foreach_get('uv', uv); uv = uv.reshape(-1, 4, 2)
    ar = lambda p: .5 * np.linalg.norm(np.cross(p[:, 2] - p[:, 0], p[:, 3] - p[:, 1]), axis=1); a2 = lambda t: .5 * np.abs((t[:, 2, 0] - t[:, 0, 0]) * (t[:, 3, 1] - t[:, 1, 1]) - (t[:, 2, 1] - t[:, 0, 1]) * (t[:, 3, 0] - t[:, 1, 0]))
    for (a, b), (nm, P, q, L, g, d) in zip(sp_, parts):
        if g is not None: nu, nv, lu, lv, uu, vv = g; uv[a:b] = np.stack([uu[q] * lu, vv[q] * lv], 2); uv[a:b] *= d; continue
        for l in np.unique(L): m = np.where(L == l)[0] + a; k = np.sqrt(ar(P[q[m - a]]).sum() / a2(uv[m]).sum()) * d[l]; uv[m] *= k
    x = 0                                                                       # 서로 겹치지 않게 벌려 놓고 담기
    for (a, b), (nm, P, q, L, g, d) in zip(sp_, parts):
        for l in (np.unique(L) if L is not None else (0,)): m = np.arange(a, b) if L is None else np.where(L == l)[0] + a; uv[m] -= uv[m].reshape(-1, 2).min(0); uv[m] += [x, 0]; x += np.ptp(uv[m][..., 0]) + .01
    me.uv_layers[0].data.foreach_set('uv', uv.ravel()); me.polygons.foreach_set('select', np.ones(len(Q), bool)); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True, rotate_method='ANY', scale=True, margin_method='FRACTION', margin=margin, shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT'); me.uv_layers[0].data.foreach_get('uv', uv.ravel()); out = np.zeros(len(Q) * 8); me.uv_layers[0].data.foreach_get('uv', out); out = out.reshape(-1, 4, 2)
    return {nm: out[a:b] for (a, b), (nm, *_) in zip(sp_, parts)}
if __name__ == '__main__':
    import cv2; L = labels(); print('손등', (L == 0).sum(), '손바닥', (L == 1).sum()); col = np.array([(.35, .55, .8), (.85, .55, .35)])[L]; P = CX; V = P[Q0].reshape(-1, 3); F = np.arange(len(V)).reshape(-1, 4); look([(V, tri(F), np.repeat(col, 4, 0))], 'w/lab.png')
