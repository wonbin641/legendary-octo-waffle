"""How her flesh goes when she moves: the giant's own way of finding it (tools/giant/flex.py), with her measures and the poses her
   film and her dance ask for. In: w/flex/w/in.npz (flesh_in.py). -> w/flex/w/flex.pkl"""
import os, sys, shutil, numpy as np, concurrent.futures as cf, multiprocessing as mp, time
Y = os.environ['WIFE_WORK']; os.environ['GIANT_WORK'] = Y + '/w/flex'; UP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def _bare():
    """flex.py asks its neighbours for little: the names of the bones, and the simplifier (theirs want the giant's own files)"""
    import types; sys.path.insert(0, UP); import base as B
    N_ = types.SimpleNamespace(JI=B.JI, JN=B.JN, PAR=B.PAR, NV=B.NV, NJ=B.NJ); import simp as SP
    for k in ('place', 'base', 'ras'): sys.modules.pop(k, None)
    sys.path.remove(UP); sys.path.insert(1, os.path.join(UP, '../giant'))   # (his dense.py, ras.py, place.py)
    for k in ('fit', 'align', 'skin', 'human'): sys.modules[k] = N_
    sys.modules['game'] = types.SimpleNamespace(simp=SP.simp)
_bare()
import flex as FX
from flex import JI, JN, W, seg
FX.SIZE = dict(pelvis=(.905, .09), armpit=(.112, 1.146, .034), hollow=(.050, .060, .070), pressed=((.034, .85, .45), (.020, .85, .5)), upper=(1.06, .06), arm=.175, leg=.165, reach=(.215, .27), edge=.07, near=(.15, .075, .18, .10))
# where the upper arm points (her left; x out, y up, z forward) and its turn about itself, how much more the elbow bends than at rest (there 36 degrees); the thigh, its turn, the knee
FX.ARM = [((.16, -.98, .10), 0, -20), ((.16, -.98, .02), 45, 5), ((.62, -.76, -.18), -30, 70), ((.25, -.72, .66), 0, 15), ((.12, -.05, .99), 0, 45), ((.10, .68, .72), 0, -10), ((.08, .97, .22), 0, 0), ((.45, .88, .12), 35, 60),
          ((.99, .0, .10), 0, -22), ((.72, .69, .08), 0, 70), ((.22, -.80, -.56), 0, 15), ((-.42, -.35, .82), 0, 70), ((.10, -.60, .79), 20, 98), ((.15, -.85, .50), 45, 80), ((.55, .35, .75), 30, 90), ((.70, .02, .71), 0, 95),
          ((.12, -.05, .99), 60, 60), ((.99, .0, .10), 65, 45), ((.95, .10, .10), -65, 60), ((.10, .95, .25), 65, 40), ((.20, -.97, .05), -55, 95), ((.55, -.76, -.35), -50, 40), ((.80, -.05, -.60), 0, 5), ((.62, -.55, .55), -20, 60)]
FX.LEG = [((.06, -.90, .42), 0, 15), ((.06, -.72, .69), 0, 40), ((.10, -.05, .99), 0, 85), ((.12, .38, .92), 0, 115), ((.62, -.78, .05), 0, 10), ((.05, -.90, -.43), 0, 45), ((-.25, -.85, .45), 0, 30), ((.05, -1., .05), 35, 20),
          ((.05, -1., .05), -35, 30), ((.45, -.55, .70), 0, 60), ((.10, -.10, .99), 30, 60), ((.10, -.10, .99), -30, 100), ((.10, -.60, .79), 0, 130), ((.05, -.97, .20), 0, 100), ((.30, -.85, -.30), 0, 60), ((.40, .15, .90), -30, 120),
          ((.15, -.95, .28), 0, 5), ((-.15, -.98, -.10), 0, 2), ((.25, -.96, .10), 20, 30), ((.20, -.97, .10), -20, 45), ((.35, -.77, .53), 40, 60), ((.30, -.35, .89), 30, 85), ((.55, -.70, .40), -30, 80), ((.06, -.35, .93), 0, 45)]
# (what her dance asks for besides: arms up and round with the elbows out, out to the side with the palm down, akimbo; legs that stand close: tool/cover.py)
FX.ARM += [((.70, .69, .16), -105, 30), ((.62, .62, .48), -75, 35), ((.77, .28, .57), -110, 48), ((.66, -.22, .72), -95, 60), ((.74, -.67, -.09), 65, 53), ((.77, -.58, .28), 42, 55), ((.90, -.41, .15), -60, 70), ((.45, -.63, .64), -70, 60), ((.39, -.90, -.19), 20, 13), ((.86, .35, .38), -37, 60), ((.45, .72, .53), -75, 26), ((.10, -.95, .30), 12, 12)]
FX.LEG += [((-.12, -.985, .10), -6, 8), ((-.12, -.96, .24), -2, 15), ((.10, -.99, .08), 10, 5), ((-.05, -.97, .22), 0, 25), ((.0, -.93, .37), 0, 45), ((.03, -.99, -.12), 0, 15), ((.30, -.94, .15), 0, 8), ((-.10, -.985, -.14), -5, 10), ((.15, -.97, .20), -12, 20), ((.20, -.80, .57), 0, 60), ((.0, -.60, .80), 0, 90), ((-.15, -.97, .20), -12, 14)]
KS = .74   # (she beside him)
def body():
    z = np.load(W + 'in.npz'); X = z['X'].astype(float); Q = z['J'].astype(float); y0 = X[:, 1].min(); W54 = z['W'].astype(float); W54 /= W54.sum(1, keepdims=True); Q = Q.copy()
    for s, k in (('.L', 1), ('.R', -1)):
        for n, d in (('fa', (-.0030, -.0030, .0028)), ('sh', (-.0044, 0, .0011)), ('ft', (.0040, 0, .0040))): Q[JI[n + s]] += np.array(d) * [k, 1, 1]
        e, w = Q[JI['fa' + s]], Q[JI['hand' + s]]; Q[JI['fat' + s]] = e + (w - e) * .5
    return X - [0, y0, 0], z['F'], W54, Q - [0, y0, 0], None
def holds(w, Q):
    """which of the web's points a bone carries: (bone, how firmly); as his, by her size, and the ribs under her suit"""
    V, dep, W54 = w['V'], w['dep'], w['W']; n = len(V); k = np.zeros(n); b = np.zeros(n, int); q = lambda s: Q[JI[s]]
    def put(m, bone, f): m = m & (f > k); k[m] = f; b[m] = JI[bone]
    top = np.argmax(W54, 1); ends = [j for j, m in enumerate(JN) if m in ('head', 'neck2') or m[:4] == 'hand' or m[:2] == 'ft' or m[:3] == 'toe' or (m[0] == 'f' and m[1] in '12345')]
    for j in ends: put(W54[:, j] > .9, JN[j], 1.0)
    tk = W54[:, [JI[x] for x in ('hips', 'spine', 'chest', 'neck')]].sum(1); far = np.ones(n, bool)
    for s in ('.L', '.R'): far &= (np.linalg.norm(V - q('ua' + s), axis=1) > .105 * KS) & (np.linalg.norm(V - q('th' + s), axis=1) > .075 * KS)
    for j in ('hips', 'spine', 'chest', 'neck'): put((tk > .55) & (dep > .017) & far & (top == JI[j]), j, .35)
    y = V[:, 1]; put((tk > .75) & (y > q('chest')[1] + .04) & (y < q('ua.L')[1] - .06) & (np.abs(V[:, 0]) < .105) & (dep > .008), 'chest', .16)
    out = {}
    for s in ('.L', '.R'):
        sd = 1 if s == '.L' else -1
        for a, c, bone, r, t0, t1 in (('ua', 'fa', 'ua', .015, .0, .97), ('ua', 'fa', 'ua', .026, .10, .55), ('fa', 'hand', 'fa', .013, .06, .55), ('fa', 'hand', 'fat', .013, .55, 1.), ('th', 'sh', 'th', .024, .0, .97), ('sh', 'ft', 'sh', .017, .05, 1.)):
            d, t = seg(V, q(a + s), q(c + s)); put((d < r) & (t >= t0) & (t <= t1), bone + s, 1.0)
        d, t = seg(V, q('clav' + s) + np.array([0, .012, .0]) * KS, q('ua' + s) + np.array([-.034 * sd, .024, 0]) * KS); put((d < .012) & (t > .12), 'clav' + s, .8)
        o = q('ua' + s); A, B, C_ = o + np.array([-.012 * sd, .012, -.018]) * KS, np.array([o[0] * .42, o[1] + .035 * KS, o[2] - .075 * KS]), np.array([o[0] * .52, o[1] - .125 * KS, o[2] - .085 * KS]); u, v = B - A, C_ - A; nn = np.cross(u, v); nn /= np.linalg.norm(nn); d = np.abs((V - A) @ nn); M = np.linalg.pinv(np.c_[u, v]); st = (V - A) @ M.T; m = (st[:, 0] > 0) & (st[:, 1] > 0) & (st.sum(1) < 1) & (d < .011) & (dep > .006); put(m, 'clav' + s, .30); out[s] = m.sum()
    return b, k, out
FX.body = body; FX.holds = holds; FX.joints = lambda Q, X: Q
_web = FX.web
FX.web = lambda X, F3, N, W54, Q: _web(X, F3, N, W54, Q, h=.0128, want=34000)
def solve(a): return FX.solve(a)
def poses(which):
    t0 = time.time()
    with cf.ProcessPoolExecutor(4, mp_context=mp.get_context('spawn')) as ex:
        for i, Y_, s in ex.map(solve, [(i, 8, 10, 50) for i in which]): print(s, flush=True); np.save(W + 'pose_%d.npy' % i, Y_)
    print('done %.0f s' % (time.time() - t0))
if __name__ == '__main__':
    if sys.argv[1] == 'web': FX.make(); shutil.copy(W + 'in.npz', W + 'solved.npz')
    if sys.argv[1] == 'poses': poses([int(q) for q in sys.argv[2:]] or range(len(FX.ARM)))
    if sys.argv[1] == 'fit': FX.fit()
