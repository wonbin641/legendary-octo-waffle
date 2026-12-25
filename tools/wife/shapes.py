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
    if name == 'arms': return {'ua.L': M.about([0, 0, 1], R(7) * k) @ x(-50), 'fa.L': M.about([0, 1, 0], R(-20) * k) @ x(-50), 'ua.R': M.about([0, 0, 1], R(-7) * k) @ x(-50), 'fa.R': M.about([0, 1, 0], R(20) * k) @ x(-50)}
    return {}
def posed(name, k=1.0, V=None, W=None):
    G, T, P = M.bend(turns(name, k)); V = M.stand()[0] if V is None else V; W = M.weights() if W is None else W; return M.lbs(V, W, G, T), G, T, P
def chair(y, z):
    """a seat, its top at the height y and its rounded front edge at z: a block, its outside out"""
    r = .035; a = np.linspace(0, np.pi / 2, 7)[1:]; q = np.r_[np.c_[np.full(16, 0.), np.linspace(-.62, -r, 16)], np.c_[-r + r * np.cos(a), -r + r * np.sin(a)], np.c_[np.linspace(-r, -.30, 9)[1:], np.zeros(8)], np.c_[np.full(3, -.30), [-.2, -.4, -.62]]]; x = np.linspace(-.46, .46, 30); n, m = len(q), len(x); V = np.stack([np.tile(x, n), np.repeat(q[:, 0], m) + y, np.repeat(q[:, 1], m) + z], 1); i = np.arange(n * m).reshape(n, m); j = np.roll(i, -1, 0); return V, np.stack([i[:, :-1], j[:, :-1], j[:, 1:], i[:, 1:]], -1).reshape(-1, 4)
NF = 64; AT = [1, 9, 17, 25, 33]
SIT = [1, 12, 20] + list(range(26, 75, 6)); SITK = [0., 0., 0.] + list(np.linspace(0, 1, 10)[1:])   # (she sits down as one does: the edge of the seat comes to the back of her knees, the skirt between, and stays there while she lets herself down)
def sits():
    """her body on the way down and the seat as seen from her hips"""
    b, c = [], []; W = M.weights(); up = W[:, [i for i, n in enumerate(M.JN) if n[:2] in ('sh', 'ft') or n[:3] == 'toe']].sum(1) < .3; body = np.zeros(len(W), bool); body[np.unique(M.read()[2][M.read()[4]['body']])] = True; up &= body & (D.arm() < .3)   # (thighs and bottom)
    for f, k in zip(SIT, SITK): V, G, T, P = posed('sit', k); kn = (P[M.JI['sh.L']] + P[M.JI['sh.R']]) / 2; B = D.form(V)[0]; z = kn[2] - .075; on = B[(B[:, 2] < z - .02) & up][:, 1]; b.append(B); c.append(chair(min(kn[1] - .058, on.min() - .014) if k > .3 else kn[1] - .058, z - (.345 if f == 1 else 0))[0])   # (a little room is left for the cloth she sits on)
    return b, c, chair(0, 0)[1]
def skirt(name):
    q = np.load(M.W + 'skirt.npz'); V, F = q['V'], q['F']; nc = 208; pin = np.zeros(len(V)); pin[:nc] = 1; pin[nc:2 * nc] = .4; bf = D.trunk(M.read()[2][M.read()[4]['body']]); under = []; wind = None; frames = NF
    if name == 'sit':
        b, c, cf = sits(); keep = [1, 12, 20, 26, 32, 38, 44, 50, 56, 62, 68, 74, 82, 92, 104]; v, o = sim.drape([V] * len(SIT), F, pin, [(b, bf, .004), (c, cf, .004)], frames=104, at=SIT, mass=.12, stiff=30, bend=1.0, shear=6, quality=12, keep=keep, fric=2.); np.savez(M.W + 'shape_sit_skirt.npz', V=v, F=F, keys=np.stack([o[f] for f in keep]).astype(np.float32), at=keep); return
    if name == 'wind': under = [(D.form()[0], bf, .004)]; wind = ((.28, .0, -1.), .52, 1.2); frames = 60
    else: ks = [0, .25, .5, .75, 1.]; under = [([D.form(posed(name, k)[0])[0] for k in ks], bf, .004)]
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
