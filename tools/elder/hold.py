"""How his left hand closes over the right one and the pistol's grip: where it lies, how far the fingers and the thumb are
   bent, found so that the palm and the finger tips touch and nothing goes in. Prints the HOLD_ constants of elderart.gd.
   (After build.py and lods.py, if the hands or the pistol have changed)"""
import re, pickle, sys, numpy as np
from scipy.spatial import cKDTree
from scipy.optimize import minimize
import rast_e as R, bones as K
from place import W as WD
gd = open('../../godot/scripts/elderbones.gd').read(); num = lambda s: np.array([float(x) for x in re.findall(r'-?\d+\.?\d*(?:e-?\d+)?', s)])
v3 = lambda n: num(re.search(r'const %s :?= ?Vector3\((.*?)\)' % n, gd).group(1)); GRIP, BORE, UP = v3('GRIP'), v3('BORE'), v3('GUN_UP'); HL = [num(q) for q in re.findall(r'Vector3\((.*?)\)', re.search(r'const HAND_L .*', gd).group(0))]; r = K.rest(); ID = K.ID
def axes(d, u): z = d / np.linalg.norm(d); y = u - z * (u @ z); y /= np.linalg.norm(y); return np.stack([np.cross(y, z), y, z], 1)
def axes2(f, p): x = f / np.linalg.norm(f); y = p - x * (p @ x); y /= np.linalg.norm(y); return np.stack([x, y, np.cross(x, y)], 1)
o = {p['name']: p for p in pickle.load(open(WD + 'dense.pkl', 'rb'))}; gx = axes(BORE, UP); PALM, PALM_IN = .078, .026
# what it closes over: the pistol and the right hand, thick with points
q = [o['gun'], o['armR']]; P0, N0 = [], []
for p in q:
    a, b, c = (p['B'][p['F'][:, i]] for i in range(3)); n = np.cross(b - a, c - a); ar = np.linalg.norm(n, axis=1); n = n / np.maximum(ar, 1e-12)[:, None]; g = np.random.default_rng(1); near = np.linalg.norm((a + b + c) / 3 - GRIP, axis=1) < .16; t = g.choice(len(a), 60000 if p is q[0] else 60000, p=ar * near / (ar * near).sum()); u = g.random((len(t), 2)); s = np.sqrt(u[:, 0]); w = np.stack([1 - s, s * (1 - u[:, 1]), s * u[:, 1]], 1); P0.append(a[t] * w[:, :1] + b[t] * w[:, 1:2] + c[t] * w[:, 2:]); N0.append(n[t])
P0, N0 = np.concatenate(P0), np.concatenate(N0); tree = cKDTree(P0)
h = o['armL']; w = h['W']; hb_ = [ID[n] for n in ('handL', 'f1L', 'f2L', 'thumb')]; m = w[:, hb_].sum(1) > .8; X = h['B'][m]; Wt = w[m][:, hb_]; Wt /= Wt.sum(1, keepdims=True); Nx = R.normals(h['B'], h['F'])[m]; L0 = axes2(HL[0], HL[1]).T; ax = np.cross(HL[0], HL[1]); ax /= np.linalg.norm(ax)
pad = (Nx @ HL[1] > .35); s = (X - r['handL']) @ HL[0]; tip = pad & (Wt[:, 2] > .9); mid = pad & (Wt[:, 1] > .5); palm = pad & (Wt[:, 0] > .8) & (s > .045) & (s < .10); th = Wt[:, 3] > .9
def rv(v): a = np.linalg.norm(v); return np.eye(3) if a < 1e-9 else K.rot(v, a)
def place(x):
    at, tw, a1, a2, tv = x[:3], x[3:6], x[6], x[7], x[8:11]; hb = rv(tw) @ axes2(gx @ F0, gx @ Q0) @ L0; hw = GRIP + gx @ at - hb @ (HL[0] * PALM + HL[1] * PALM_IN); G1 = hb @ K.rot(ax, a1); p1 = hw + hb @ (r['f1L'] - r['handL']); G2 = G1 @ K.rot(ax, a2); p2 = p1 + G1 @ (r['f2L'] - r['f1L']); G3 = hb @ rv(tv); p3 = hw + hb @ (r['thumb'] - r['handL'])
    Y = sum(Wt[:, i:i + 1] * ((X - r[n]) @ g.T + p) for i, (n, g, p) in enumerate((('handL', hb, hw), ('f1L', G1, p1), ('f2L', G2, p2), ('thumb', G3, p3)))); return Y, hb, hw
def dist(Y): d, i = tree.query(Y, workers=4); s = np.einsum('ij,ij->i', Y - P0[i], N0[i]); return np.where(s < 0, -d, d)
def cost(x):
    Y, hb, hw = place(x); d = dist(Y); c = lambda k: np.clip(d[k], 0, .03).mean() * 1000; inn = np.clip(-d - .0015, 0, .02) * 1000
    return c(tip) * 1.2 + c(mid) * .6 + c(palm) * 1.0 + c(th) * .5 + (inn ** 2).mean() * 9 + (x[3:6] ** 2).sum() * 6 + (x[8:11] ** 2).sum() * 2 + 3 * max(0, x[7] - 1.5) ** 2 + 8 * max(0, x[6] - 1.35) ** 2
F0, Q0 = np.array([-.015, .265, .964]), np.array([-.911, .394, -.123]); x = np.array([.022, .004, -.009, 0, 0, 0, .99, .95, .36, .11, -.016])   # (where he had it last)
def tell(x): d = dist(place(x)[0]); return 'tips %.1f, middle %.1f, palm %.1f, thumb %.1f mm off; deepest in %.1f mm, %.1f%% of it deeper than 2' % (*(np.clip(d[k], 0, 1).mean() * 1000 for k in (tip, mid, palm, th)), -d.min() * 1000, (d < -.002).mean() * 100)
print('before: ', tell(x)); best = None; sc = np.array([.01, .01, .01, .15, .15, .15, .2, .2, .2, .2, .2])
for k in range(3):
    y = x if k == 0 else x + np.random.default_rng(k).normal(0, 1, 11) * sc * .8; q = minimize(cost, y, method='Nelder-Mead', options=dict(initial_simplex=np.vstack([y, y + np.diag(sc)]), maxfev=1500, xatol=1e-4, fatol=1e-3))
    if best is None or q.fun < best.fun: best = q
    print(k, round(q.fun, 2), tell(q.x))
x = best.x; Y, hb, hw = place(x); A = gx.T @ hb @ L0.T; f3 = lambda v: 'Vector3(%.3f, %.3f, %.3f)' % tuple(v); print('HOLD_AT := %s; HOLD_F := %s; HOLD_P := %s; HOLD_1 := %.2f; HOLD_2 := %.2f; HOLD_T := %s' % (f3(x[:3]), f3(A[:, 0]), f3(A[:, 1]), x[6], x[7], f3(x[8:11])))
