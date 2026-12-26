"""여덟 총을 쥐는 손의 자세를 찾는다: 손바닥과 손가락 끝마디가 총에 닿고, 파고들지 않고, 사람 손이 되는 각도 안에서"""
import numpy as np, json, pickle, sys, time, trimesh
from scipy.optimize import least_squares
from scipy.spatial import cKDTree
import ray, clay
from pose import *
GL = .0016                      # 장갑의 두께
X0, T0, w0 = D['X'], D['T'], D['w']
_k = cKDTree(X0); V1, F1 = trimesh.remesh.subdivide_loop(X0, T0, 1); d_, i_ = _k.query(V1, k=4); q_ = 1 / (d_ ** 2 + 1e-8); q_ /= q_.sum(1, keepdims=True); W1 = (w0[i_] * q_[..., None]).sum(1); N1 = ray.normals(V1, F1)
use = np.where(V1[:, 2] > -.05)[0]; use = use[::2]; XU, WU, NU = V1[use], W1[use], N1[use]
def own(b): return WU[:, [IX[S(q)] for q in ([b] if isinstance(b, str) else b)]].sum(1)
PAD = {}
for f in range(2, 6):
    for k in (1, 2, 3):
        a = AX[S('finger%d-%d' % (f, k))]; pal = np.cross(a[2], a[0]) * -1.; pal = pal if pal[1] > 0 else -pal; PAD[(f, k)] = np.where((own('finger%d-%d' % (f, k)) > .7) & (NU @ pal > .55))[0]
a = AX[S('finger1-3')]; tp = nz(np.cross(a[0], a[2])); m_ = own('finger1-3') > .7; tp = tp if (J[S('finger3-1')][0] - J[S('finger1-3')][0]) @ tp > 0 else -tp; PAD['t3'] = np.where(m_ & (NU @ tp > .5))[0]; PAD['t2'] = np.where((own('finger1-2') > .7) & (NU @ tp > .5))[0]
hb = ['wrist'] + ['metacarpal%d' % k for k in range(1, 5)]; pm = (own(hb) > .55) & (NU[:, 1] > .6)
PAD['palm'] = np.where(pm & (XU[:, 2] > .075) & (XU[:, 2] < .108))[0]; PAD['heel'] = np.where(pm & (XU[:, 2] > .025) & (XU[:, 2] < .07))[0]
web = J[S('finger2-1')][0] * .45 + J[S('finger1-2')][0] * .55; PAD['web'] = np.argsort(np.linalg.norm(XU - web, axis=1))[:14]
def rv(v): a = np.linalg.norm(v); return np.eye(3) if a < 1e-9 else rot(v / a, a)
class Solid:
    def __init__(s, V, F, c, r=.13, h=.0016, band=.03):
        k = (np.abs(V[F] - c).min(1) < r + .02).all(1); f = F[k]; g = clay.mesh_grid(V, f, h, .02); s.g = g; s.c = c
        from scipy import ndimage as ndi
        ins = g.a < 0; s.a = (ndi.distance_transform_edt(~ins) - ndi.distance_transform_edt(ins)).astype(np.float32) * h; nr = np.abs(g.a) < .018; s.a[nr] = g.a[nr]
    def __call__(s, P): return clay.sample(s.a, s.g.o, s.g.h, P, .05)
# 자세의 수: [자리 3, 돌림 3] + 손가락마다 [mcp, 벌림, pip, dip] x4 + 엄지 [굽힘, 벌림, 비틂, 2마디, 3마디]
def unpack(p):
    a = {}
    for i in range(4): m, b, q, e = p[6 + i * 4:10 + i * 4]; a[S('finger%d-1' % (i + 2))] = (m, b, 0); a[S('finger%d-2' % (i + 2))] = (q, 0, 0); a[S('finger%d-3' % (i + 2))] = (e, 0, 0)
    t = p[22:27]; a[S('finger1-1')] = (t[0], t[1], t[2]); a[S('finger1-2')] = (t[3], 0, 0); a[S('finger1-3')] = (t[4], 0, 0); return a
LO = np.array([-5, -14, -8, -4] * 4 + [-25, -30, -40, -20, -25.]); HI = np.array([80, 14, 90, 62] * 4 + [45, 45, 40, 45, 60.])
def fit(sol, R0, at, tmpl, want, n=60, seed=None, trig=None, soft=(.02, .35), keep=1.0, log=''):
    """want: {pad: 무게}; tmpl: 손가락 21개 값의 바탕; R0: 손 -> 총의 방향, at: 손바닥 한가운데가 놓일 자리"""
    pc = XU[PAD['palm']].mean(0); x0 = np.r_[0, 0, 0, 0, 0, 0, tmpl].astype(float); sc = np.r_[np.full(3, .01), np.full(3, .1), np.full(21, 10.)]
    idx = np.concatenate([PAD[k] for k in want]); ww = np.concatenate([np.full(len(PAD[k]), np.sqrt(w / len(PAD[k]))) for k, w in want.items()])
    def place(x): R = rv(x[3:6]) @ R0; Y = lbs(XU, WU, chain(unpack(x))); return (Y - pc) @ R.T + at + x[:3], R
    def res(u):
        x = u * sc; Y, R = place(x); d = sol(Y); c = np.clip(d[idx] - GL * .8, -.004, .03) * 1000 * ww; pen = np.minimum(d - GL * .55, 0) * 1000 * .42; a = x[6:]
        out = [c, pen, x[:3] / soft[0] * .5 * keep, x[3:6] / soft[1] * keep, (a - tmpl) / 28 * keep, np.minimum(a - LO, 0) / 3, np.maximum(a - HI, 0) / 3]
        for i in range(3): out.append(np.array([(a[i * 4] - a[i * 4 + 4]) / 30, (a[i * 4 + 2] - a[i * 4 + 6]) / 34]))
        for i in range(4): out.append(np.array([(a[i * 4 + 3] - a[i * 4 + 2] * .55) / 14]))
        if trig is not None:
            tip = Y[PAD[(2, 3)]].mean(0); out.append((tip - trig) * 1000 * .5)
        return np.concatenate(out)
    t = time.time(); s = least_squares(res, x0 / sc, method='trf', max_nfev=n, diff_step=2e-3, x_scale=1.); x = s.x * sc; Y, R = place(x); d = sol(Y)
    print(log, '%.1fs' % (time.time() - t), 'cost %.1f' % s.cost, {str(k): '%.1f' % (np.clip(d[PAD[k]], -.01, .05).mean() * 1000) for k in want}, '깊이 %.1f mm, 2 mm 넘게 든 점 %.1f%%' % (-d.min() * 1000, (d < -.002).mean() * 100)); return dict(x=x, R=R, t=at + x[:3] - R @ pc, ang=unpack(x))
M1 = Mush(V1, F1, 14)
def full(p, el=None):
    """온 손의 점을 총의 좌표로; el: 팔꿈치가 있을 자리(총의 좌표)면 아래팔을 그쪽으로"""
    a = dict(p['ang']); G = chain(a); Gi = None
    if el is not None:
        # 손을 그대로 두고 아래팔만: 손목 뼈의 돌림을 거꾸로
        e = (np.asarray(el) - p['t']) @ p['R']; v = nz(-e) ; z = np.array([0, 0, 1.]); ax = np.cross(z, v); s = np.linalg.norm(ax); an = np.arctan2(s, z @ v); Rf = rot(ax / max(s, 1e-9), an)
        G[S('lowerarm02')] = (Rf, np.zeros(3)); G[S('lowerarm01')] = (Rf, np.zeros(3)); p['bend'] = np.degrees(an)
    Y = M1(lbs(V1, W1, G)); return Y @ p['R'].T + p['t']
