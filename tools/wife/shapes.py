"""How her clothes lie when she does not just stand: sitting, a stride with the left and with the right leg, a storm from the front
   (two moments of it), her arms held forward. Each piece let fall again while the body under it moves there. -> w/shape_<name>_<piece>.npz
   (points; `keys`: some moments on the way, for the piece that lies on it)"""
import numpy as np, sys
import woman as M, sim, dress as D
R = lambda a: np.radians(a)
def turns(name, k=1.0):
    """bones turned from how she stands, k of the way"""
    x = lambda a: M.about([1, 0, 0], R(a) * k)
    if name == 'sit': return {'th.L': M.about([0, 1, 0], R(7) * k) @ x(-86), 'sh.L': x(84), 'th.R': M.about([0, 1, 0], R(-7) * k) @ x(-86), 'sh.R': x(84)}
    if name == 'left': return {'th.L': x(-27), 'sh.L': x(12), 'th.R': x(15), 'sh.R': x(24), 'ft.R': x(16)}
    if name == 'right': return {'th.R': x(-27), 'sh.R': x(12), 'th.L': x(15), 'sh.L': x(24), 'ft.L': x(16)}
    if name == 'arms': return {'ua.L': M.about([0, 0, 1], R(4) * k) @ x(-34), 'fa.L': M.about([0, 1, 0], R(-24) * k) @ x(-56), 'ua.R': M.about([0, 0, 1], R(-4) * k) @ x(-34), 'fa.R': M.about([0, 1, 0], R(24) * k) @ x(-56)}
    return {}
def posed(name, k=1.0, V=None, W=None):
    G, T, P = M.bend(turns(name, k)); V = M.stand()[0] if V is None else V; W = M.weights() if W is None else W; return M.lbs(V, W, G, T), G, T, P
def seat(z):
    """the board of a chair, pushed under her from behind"""
    y = M.stand()[1][M.JI['th.L']][1] - .088; n = 24; x = np.linspace(-.42, .42, n); q = np.linspace(-.62, .0, n); g = np.stack(np.meshgrid(x, q), -1).reshape(-1, 2); a = np.c_[g[:, 0], np.full(n * n, y), g[:, 1] + z]; f = np.linspace(0, .10, 6)[1:]; b = np.concatenate([np.c_[x, np.full(n, y - .5 * d - d * d * 3), np.full(n, z + .012 * np.sin(min(d / .03, 1) * 1.57))] for d in f]); return np.r_[a, b], D.sheet(n, n + 5, True)
NF = 64; AT = [1, 9, 17, 25, 33]
def skirt(name):
    q = np.load(M.W + 'skirt.npz'); V, F = q['V'], q['F']; nc = 208; pin = np.zeros(len(V)); pin[:nc] = 1; pin[nc:2 * nc] = .4; bf = D.trunk(M.read()[2][M.read()[4]['body']]); under = []; wind = None; frames = NF
    if name == 'wind': under = [(D.form()[0], bf, .004)]; wind = ((.28, .0, -1.), .52, 1.2); frames = 60
    else: ks = [0, .25, .5, .75, 1.]; under = [([D.form(posed(name, k)[0])[0] for k in ks], bf, .004)]
    if name == 'sit': zs = [-.55, -.40, -.22, -.04, .19]; s0, sf = seat(0); under.append(([s0 + [0, 0, z] for z in zs], sf, .004))
    keep = sorted(set([1, 8, 14, 20, 26, 32, 40, 48, 52, frames])); v, o = sim.drape([V] * (1 if name == 'wind' else 5), F, pin, under, frames=frames, at=None if name == 'wind' else AT, mass=.12, stiff=30, bend=1.0, shear=6, quality=8, keep=keep, wind=wind, air=1.0 if name != 'wind' else 1.6, fric=3.); np.savez(M.W + 'shape_%s_skirt.npz' % name, V=v, F=F, keys=np.stack([o[f] for f in keep]).astype(np.float32), at=keep)
def apron(name):
    q = np.load(M.W + 'apron.npz'); s = np.load(M.W + 'shape_%s_skirt.npz' % name); V, F = q['V'], q['F']; nc = 72; pin = np.zeros(len(V)); pin[:nc] = 1; pin[nc:2 * nc] = .6; at = [int(a) for a in s['at']]; ks = [k.astype(float) for k in s['keys']]; ks[0] = np.load(M.W + 'skirt.npz')['V']
    v, o = sim.drape([V] * len(ks), F, pin, [(ks, s['F'], .003)], frames=at[-1] + 4, at=at, mass=.10, stiff=30, bend=.7, shear=6, quality=8, gap=.003, self_gap=.003, keep=[52, at[-1] + 4], wind=((.28, .0, -1.), .5, 1.2) if name == 'wind' else None, fric=2.); np.savez(M.W + 'shape_%s_apron.npz' % name, V=v, F=F, keys=np.stack(list(o.values())))
def shawl(name):
    q = np.load(M.W + 'shawl.npz'); b = np.load(M.W + 'bodice.npz'); V, F = q['V'], q['F']; nc = 168; pin = np.zeros(len(V)); pin[:nc] = 1; pin[nc:2 * nc] = .5; wind = None
    if name == 'wind': under = [(b['V'], b['F'], .004)]; wind = ((.28, .0, -1.), .40, 1.0); k = [V]
    else: under = [([posed(name, k, b['V'], b['W'])[0] for k in (0, .25, .5, .75, 1.)], b['F'], .004)]; k = [V] * 5
    v, o = sim.drape(k, F, pin, under, frames=60, at=None if name == 'wind' else AT, mass=.22, stiff=22, bend=2.0, shear=5, quality=8, gap=.004, self_gap=.003, fric=.8, air=.6, keep=[50, 60], wind=wind); np.savez(M.W + 'shape_%s_shawl.npz' % name, V=v, F=F, keys=np.stack(list(o.values())))
if __name__ == '__main__':
    for a in sys.argv[1:]: n, p = a.split(':'); print(a, flush=True); globals()[p](n)
