"""두 군인의 군복 웃옷과 바지: 재단(tailor)하고 자세에 맞춰 주름을 잡아(wear) build/singung/에 둡니다.

  python uniform.py cut gunner|helper          재단(20초쯤)
  python uniform.py wear gunner|helper          주름(한 사람에 1분쯤)
높이는 키 1.73 m인 사수의 것이고, 관측병은 키만큼 늘립니다."""
import os
import sys
import time
import numpy as np
from scipy.spatial import cKDTree
import cloth
import form
import hands
import man
import poses
from cloth import Cloth, Skin
from poses import unit

BEND = float(os.environ.get('BEND', 0.035))
H = 0.0088                                   # 옷감의 세모 한 변(m)


def ramp(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Land:
    """몸의 자리들(쉬는 자세)."""

    def __init__(s, m):
        s.m = m
        s.k = m.height / 1.727
        g = lambda b: m.H[m.i[b]]
        s.sho = {e: g('upperarm01' + e) for e in ('.L', '.R')}
        s.elb = {e: g('lowerarm01' + e) for e in ('.L', '.R')}
        s.wri = {e: g('wrist' + e) for e in ('.L', '.R')}
        s.neck = g('neck01')
        s.head = g('head')
        s.hip = {e: g('upperleg02' + e) for e in ('.L', '.R')}
        s.knee = {e: g('lowerleg01' + e) for e in ('.L', '.R')}
        s.ank = {e: g('foot' + e) for e in ('.L', '.R')}

    def arm(s, p):
        """팔을 따라 잰 자리: 0 어깨, 1 팔꿈치, 2 손목. 그리고 팔인 정도."""
        out, on = np.full(len(p), -1.0), np.zeros(len(p))
        for e, sx in (('.L', 1), ('.R', -1)):
            a, b, c = s.sho[e], s.elb[e], s.wri[e]
            t0 = (p - a) @ (b - a) / ((b - a) @ (b - a))
            t1 = (p - b) @ (c - b) / ((c - b) @ (c - b))
            t = np.where(t1 > 0, 1 + t1, np.minimum(t0, 1.0))
            k = (p[:, 0] * sx > 0) & (p[:, 1] > a[1] - 0.42 * s.k) & ((p - (a + b) / 2) @ unit(b - a) > -0.75 * np.linalg.norm(b - a))
            d = np.linalg.norm(np.cross(p - a, unit(b - a)), axis=1)
            near = np.where(t < 1, d, np.linalg.norm(np.cross(p - b, unit(c - b)), axis=1)) < 0.11
            q = ramp(t, 0.02, 0.30) * near * k
            out = np.where(q > on, t, out)
            on = np.maximum(on, q)
        return out, on


def jacket(m, sk, L):
    P, N = sk.at(m.pose({}))
    k = L.k
    y = P[:, 1] / k
    ta, on = L.arm(P)
    torso = np.interp(y, [0.70, 0.86, 0.96, 1.06, 1.18, 1.30, 1.40, 1.46, 1.52], [0.038, 0.030, 0.024, 0.024, 0.020, 0.018, 0.0095, 0.0075, 0.012])
    arm = np.interp(ta, [0, 0.4, 0.95, 1.1, 1.6, 1.88, 2.0], [0.016, 0.028, 0.033, 0.033, 0.031, 0.022, 0.017])
    ease = torso * (1 - on) + arm * on
    D, ax = cloth.field(P, N, ease, (-0.62 * k, 0.72 * k, -0.24), (0.62 * k, 1.56 * k, 0.26), 0.0052, 0.013)
    V, F = cloth.surface(D, ax, H)
    # 자르기: 목, 두 소매 끝, 아랫단, 앞섶의 위(V자)와 아래(벌어진 자락)
    c = L.neck + np.array([0, 0.018, 0.012])
    n = unit([0, 1.0, 0.42])
    neck = lambda p: np.where((np.abs(p[:, 0]) < 0.13) & (p[:, 1] > 1.36 * k), (p - c) @ n, -1.0)
    V, F = cloth.clip(V, F, neck, H)
    for e in ('.L', '.R'):
        w, d = L.wri[e], unit(L.wri[e] - L.elb[e])
        V, F = cloth.clip(V, F, lambda p: np.where(np.linalg.norm(p - w, axis=1) < 0.26, (p - w) @ d - 0.004, -1.0), H)
        V, F = cloth.big(V, F)
    hem = lambda p: 0.823 * k + 0.010 * np.cos(np.clip(p[:, 0] / 0.17, -1, 1) * np.pi) - p[:, 1]
    V, F = cloth.clip(V, F, hem, H)
    V, F = cloth.big(V, F)
    front = lambda p: np.where((p[:, 2] > 0.03) & (p[:, 1] > 1.30 * k), 0.30 * (p[:, 1] - 1.375 * k) - np.abs(p[:, 0]), -1.0)
    V, F = cloth.clip(V, F, front, H)
    low = lambda p: np.where((p[:, 2] > 0.0) & (p[:, 1] < 0.97 * k), 0.24 * (0.952 * k - p[:, 1]) - np.abs(p[:, 0] - 0.004), -1.0)
    V, F = cloth.clip(V, F, low, H)
    return cloth.big(V, F)


def trousers(m, sk, L):
    P, N = sk.at(m.pose({}))
    k = L.k
    y = P[:, 1] / k
    ease = np.interp(y, [0.05, 0.12, 0.25, 0.42, 0.50, 0.70, 0.82, 0.95, 1.06], [0.030, 0.034, 0.034, 0.032, 0.032, 0.029, 0.020, 0.013, 0.007])
    arm = L.arm(P)[1] > 0.5
    ok = ~arm | (P[:, 1] > 1.1)
    ok &= np.abs(P[:, 0]) < 0.36
    D, ax = cloth.field(P[ok], N[ok], ease[ok], (-0.36 * k, 0.04 * k, -0.24), (0.36 * k, 1.12 * k, 0.24), 0.0052, 0.013)
    V, F = cloth.surface(D, ax, H)
    V, F = cloth.clip(V, F, lambda p: p[:, 1] - 1.035 * k, H)
    V, F = cloth.clip(V, F, lambda p: 0.118 * k - p[:, 1], H)
    return cloth.big(V, F)


def torso(m, sk, L, ease=0.031, h=0.0105):
    """조끼의 바탕: 팔과 머리를 뗀 몸통을 두른 겉(자르기 전). 조끼 위에 붙는 것의 자리도 이 겉에서 잼."""
    P, N = sk.at(m.pose({}))
    k = L.k
    ta, on = L.arm(P)
    head = P[:, 1] > L.neck[1] + 0.07
    ok = (on < 0.5) & ~head & (P[:, 1] > 0.55 * k) & ~((P[:, 1] < 1.3 * k) & (np.abs(P[:, 0]) > 0.21 * k))
    y = P[:, 1] / k
    e = np.interp(y, [0.80, 0.95, 1.05, 1.15, 1.30, 1.40, 1.46], [0.040, 0.036, ease + 0.006, ease, ease - 0.002, 0.021, 0.018])
    D, ax = cloth.field(P[ok], N[ok], e[ok], (-0.34 * k, 0.74 * k, -0.24), (0.34 * k, 1.58 * k, 0.26), 0.0062, 0.021)
    return cloth.surface(D, ax, h)


def vest(m, sk, L):
    k = L.k
    V, F = torso(m, sk, L)
    V, F = cloth.clip(V, F, lambda p: 0.980 * k + 0.006 * np.cos(p[:, 0] / 0.09) - p[:, 1], 0.0105)
    def neck(p):
        y = p[:, 1] / k
        f = np.interp(y, [1.30, 1.345, 1.40, 1.45, 1.52], [-0.02, 0.030, 0.058, 0.074, 0.090])
        r = np.interp(y, [1.395, 1.418, 1.445, 1.52], [-0.03, 0.030, 0.068, 0.090])
        t = ramp(p[:, 2], -0.045, 0.045)
        return (f * t + r * (1 - t)) * k - np.abs(p[:, 0])
    V, F = cloth.clip(V, F, neck, 0.0105)
    V, F = cloth.big(V, F)
    def hole(p):                              # 진동: 어깨끈의 바깥쪽부터 겨드랑이 밑까지
        y = p[:, 1] / k
        a = np.interp(y, [1.150, 1.170, 1.205, 1.26, 1.33, 1.40, 1.47, 1.53], [0.30, 0.200, 0.160, 0.138, 0.128, 0.132, 0.142, 0.150])
        return np.abs(p[:, 0]) - a * k
    V, F = cloth.clip(V, F, hole, 0.0105)
    return cloth.big(V, F)


def boot(who, m, sk, L):
    """군화의 겉(쉬는 자세의 두 발)."""
    P, N = sk.at(m.pose({}))
    X = np.asarray(sk.M @ m.X[:man.NB])
    k = L.k
    for e, sx in (('.L', 1), ('.R', -1)):
        j = (P[:, 0] * sx > 0.05) & (P[:, 1] < 0.33 * k)
        p, n = P[j], N[j]
        es = np.interp(p[:, 1] / k, [0.0, 0.03, 0.08, 0.14, 0.22], [0.0070, 0.0085, 0.0100, 0.0095, 0.0070])
        D, ax = cloth.field(p, n, es, (min(0.10 * sx, 0.30 * sx), -0.03, -0.11), (max(0.10 * sx, 0.30 * sx), 0.30 * k, 0.26), 0.0036, 0.0095)
        V, F = cloth.surface(D, ax, 0.0066)
        V, F = cloth.clip(V, F, lambda q: q[:, 1] - 0.215 * k, 0.0066)
        V, F = cloth.big(V, F)
        V[:, 1] = np.maximum(V[:, 1], -0.001)
        W = Cloth(V, F).smooth(cloth.carry(p, n, X[j], V), 10)
        np.savez(file(who, 'boot' + e), V=V, F=F, W=W.astype(np.float32))


def file(who, what):
    return os.path.join(form.WORK, '%s_%s.npz' % (who, what))


def cut(who):
    t = time.time()
    ps = poses.Poser(who)
    m, sk, L = ps.m, Skin(ps.m), Land(ps.m)
    P, N = sk.at(m.pose({}))
    X = np.asarray(sk.M @ m.X[:man.NB])
    for n, f in (('trousers', trousers), ('jacket', jacket), ('vest', vest)):
        if os.environ.get('ONLY', n) != n:
            continue
        V, F = f(m, sk, L)
        c = Cloth(V, F)
        W = cloth.carry(P, N, X, V)
        for e in ('.L', '.R'):                # 소매는 손을, 바짓단은 발을 따라 꺾이지 않음
            for bones, to in ((('wrist', 'metacarpal', 'finger'), 'lowerarm02'), (('foot', 'toe'), 'lowerleg02')):
                j = [i for i, b in enumerate(m.B) if b.endswith(e) and b.startswith(bones)]
                W[:, m.i[to + e]] += W[:, j].sum(1)
                W[:, j] = 0
        W = c.smooth(W, 14)
        W /= W.sum(1, keepdims=True)
        A = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1).sum() / 2
        np.savez(file(who, n + '_cut'), V=V, F=F, W=W.astype(np.float32))
        if n == 'trousers':
            boot(who, m, sk, L)
        print(who, n, '점 %d 세모 %d 넓이 %.2f m2 가장자리 %d  %.1f초' % (len(V), len(F), A, len(c.edge), time.time() - t), flush=True)


def wear(who, name, quick=False):
    ps, _ = hands.load(name)
    m, sk, L = ps.m, Skin(ps.m), Land(ps.m)
    d = np.load(poses.path(name))
    fr = {str(b): r for b, r in zip(d['fn'], d['fr'])}
    p = d['p']
    from scipy.spatial.transform import Rotation as Ro
    fv = {b: Ro.from_matrix(r).as_rotvec() for b, r in fr.items()}
    def turns(t):
        o = ps.turns(p * t)
        o.update({b: man.rot(v * t) for b, v in fv.items()})
        return o
    move = lambda t: p[poses.AT['move']] * t
    k = L.k
    out = {}
    # ---------------------------------------- 바지
    c = np.load(file(who, 'trousers_cut'))
    C = Cloth(c['V'], c['F'], bend=BEND)
    V, W = c['V'], c['W']
    e = np.zeros(len(V), bool)
    e[C.edge] = True
    y = V[:, 1] / k
    pin = np.zeros(len(V))
    pin[e] = 1.0
    pin = np.maximum(pin, 0.35 * ramp(y, 0.965, 1.02))
    up = ramp(-y, -0.34, -0.13) * 0.052       # 바짓단을 군화 위로 끌어올림: 남는 길이가 부풀어 주름짐
    def final(t):
        G = m.pose(turns(t), move(t))
        o = np.zeros_like(V)
        for s, sx in (('.L', 1), ('.R', -1)):
            a = unit(ps.at(G, 'lowerleg01' + s) - ps.at(G, 'foot' + s))
            j = V[:, 0] * sx > 0
            o[j] = a * up[j, None] * ramp(np.array([t]), 0, 1)
            # (단은 군화 목에 조여짐)
            q = ps.at(G, 'foot' + s) + a * ((m.skin(G, V[j], W[j]) + o[j] - ps.at(G, 'foot' + s)) @ a)[:, None]
            r = q - (m.skin(G, V[j], W[j]) + o[j])
            o[j] += r * (0.13 * ramp(-y[j], -0.20, -0.125) * t)[:, None]
        return o
    print(who, name, '바지', flush=True)
    bt = [np.load(file(who, 'boot' + e)) for e in ('.L', '.R')]
    def shod(t, G):                            # 군화 목(끈의 두께까지)의 바깥으로 부풀게
        a, b = [], []
        for z in bt:
            q = m.skin(G, z['V'], z['W'])
            n = cloth.vnormals(q, z['F'])
            j = z['V'][:, 1] > 0.10
            a.append((q + n * 0.0048)[j])
            b.append(n[j])
        return np.vstack(a), np.vstack(b)
    x = cloth.drape(C, W, sk, ps, turns, move, pin, inner=(shod,), frames=20 if quick else 40, settle=10 if quick else 34, log=20, final=final)
    out['trousers'] = x
    tn = cloth.vnormals(x, C.T)
    Tc = (V, W, C.T)
    np.savez(file(name, 'trousers'), x=x)
    # ---------------------------------------- 웃옷(바지 위에 떨어짐)
    c = np.load(file(who, 'jacket_cut'))
    C = Cloth(c['V'], c['F'], bend=BEND)
    V, W = c['V'], c['W']
    e = np.zeros(len(V), bool)
    e[C.edge] = True
    y = V[:, 1] / k
    ta, on = L.arm(V)
    pin = np.zeros(len(V))
    pin[e & (y > 1.40) & (np.abs(V[:, 0]) < 0.12)] = 1.0
    pin[e & (ta > 1.6)] = 1.0
    x0 = np.abs(V[:, 0])
    held = ramp(y, 1.00, 1.06) * (1 - ramp(y, 1.37, 1.43)) * (1 - ramp(x0, 0.105, 0.145)) * (1 - on)
    pin = np.maximum(pin, 0.30 * held)
    sl = ramp(ta, 1.05, 1.97) * on * 0.046     # 소매 끝을 손목에서 조금 걷어 올림: 남는 길이가 팔뚝에서 주름짐
    def final2(t):
        G = m.pose(turns(t), move(t))
        o = np.zeros_like(V)
        for s, sx in (('.L', 1), ('.R', -1)):
            a = unit(ps.at(G, 'lowerarm01' + s) - ps.at(G, 'wrist' + s))
            j = V[:, 0] * sx > 0
            o[j] = a * (sl[j] * t)[:, None]
        return o
    q0 = np.load(file(who, 'trousers_cut'))
    top = q0['V'][:, 1] / k > 0.55
    def under(t, G):                           # 먼저 입은 바지: 처음에는 재단 그대로, 끝에는 주름 잡힌 자리
        s = m.skin(G, q0['V'], q0['W'])
        z = s * (1 - t) + x_tr * t if t > 0.55 else s
        z = z if t > 0.55 else s
        n = cloth.vnormals(z, q0['F'])
        return z[top], n[top]
    x_tr = x
    print(who, name, '웃옷', flush=True)
    x = cloth.drape(C, W, sk, ps, turns, move, pin, inner=(under,), frames=24 if quick else 46, settle=10 if quick else 40, log=20, final=final2)
    np.savez(file(name, 'jacket'), x=x)
    vesting(who, name, ps, m, sk, L, turns, move, x)


def vesting(who, name, ps, m, sk, L, turns, move, xj):
    """조끼: 웃옷 위에 걸침. 두껍고 뻣뻣해서 크게만 접힘."""
    c = np.load(file(who, 'vest_cut'))
    V, W = c['V'], c['W']
    C = Cloth(V, c['F'], bend=0.55, comp=0.6)
    y = V[:, 1] / L.k
    pin = 0.10 * ramp(y, 1.02, 1.10) + 0.25 * ramp(y, 1.36, 1.44)
    q = np.load(file(who, 'jacket_cut'))
    top = (q['V'][:, 1] / L.k > 0.93) & (L.arm(q['V'])[1] < 0.5)
    def under(t, G):
        s = m.skin(G, q['V'], q['W'])
        z = s if t < 0.6 else s * (1 - ramp(t, 0.6, 1.0)) + xj * ramp(t, 0.6, 1.0)
        n = cloth.vnormals(z, q['F'])
        return z[top], n[top]
    print(who, name, '조끼', flush=True)
    x = cloth.drape(C, W, sk, ps, turns, move, pin, inner=(under,), frames=30, settle=16, log=20, thick=0.0045, hs=0.004, mu=0.3)
    np.savez(file(name, 'vest'), x=x)


if __name__ == '__main__':
    {'cut': lambda: [cut(w) for w in sys.argv[2:]], 'wear': lambda: [wear('gunner' if n == 'aim' else 'helper', n, 'quick' in sys.argv) for n in sys.argv[2:] if n != 'quick']}[sys.argv[1]]()
