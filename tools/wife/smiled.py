"""Her face in the takes, read a second time (smiled.py v1 v3). The finder's marks for a smile fail on a face seen from the side: she looked back over her shoulder with a shut mouth where the
   film's laughs. So the 478 places are looked for on the film's face and on the game's own picture of the same frame (mpgame.py), and what lies between the two is told by what her face can
   do: how much more of the smile, the grin, the opened mouth, the lids, the brows would bring the one onto the other, her head turned and laid on it meanwhile. That is added to what the
   picture was drawn with; pictures again, and once or twice more, till nothing is left. Where no face is found (she is seen quite from the side) it is as read by eye.
   -> w/smiled_*.npz: name -> (frames), taken in by takes.py (mouthed)"""
import sys, os, pickle, numpy as np, looks as LO, smiles as SM, scipy.sparse as sp
from place import *
from scipy.ndimage import gaussian_filter1d as gf, median_filter
from scipy.spatial.transform import Rotation as Ro
M_ = np.load(W + 'facemarks.npz'); X = M_['X']; FACE = 'worry open round smile blink wide grin cheek browup browdown sad press ee pout lids blinkL'.split()
INN = [78, 191, 80, 81, 82, 13, 312, 311, 310, 415, 308, 324, 318, 402, 317, 14, 87, 178, 88, 95]; OUT = [61, 185, 40, 39, 37, 0, 267, 269, 270, 409, 291, 375, 321, 405, 314, 17, 84, 181, 91, 146]
LID = [246, 161, 160, 159, 158, 157, 173, 155, 154, 153, 145, 144, 163, 7, 466, 388, 387, 386, 385, 384, 398, 382, 381, 380, 374, 373, 390, 249]; BROW = [70, 63, 105, 66, 107, 55, 65, 52, 53, 46, 300, 293, 334, 296, 336, 285, 295, 282, 283, 276]
OVAL = [10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288, 397, 365, 379, 378, 400, 377, 152, 148, 176, 149, 150, 136, 172, 58, 132, 93, 234, 127, 162, 21, 54, 103, 67, 109]
WT = np.full(478, .15); WT[OVAL] = .05; WT[SM.RIG] = 1.; WT[OUT] = 1.; WT[INN] = 1.6; WT[LID] = 1.; WT[BROW] = .5; WT[468:] = 0
SM_ = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
WAYS = ['smile', 'grin', 'open', 'blink', 'wide', 'cheek', 'brow']; LIKELY = np.array([.45, .45, .35, .45, .35, .15, .40]); MOST = dict(smile=1.15, grin=1.08, open=.85, blink=1., wide=.6, cheek=1.05, browup=1., browdown=1.)   # (how far off each of them may well be)
def ways():
    """how far the 478 places go with each look of the game's own face, metres"""
    V = np.load(W + 'head4.npz')['V'].astype(float); o = LO.carried(V, sp.identity(len(V), format='csr')); at = lambda n: np.einsum('kc,kcd->kd', M_['S'], o[n][M_['I']]); D = np.stack([at(n) for n in WAYS[:-1]] + [at('browup') * .5 - at('browdown') * .5]); D[:, 468:] = 0; return D
def stands(q, C):
    """how a head whose places are C stands to be seen at q (dots, y up): size, turn, step"""
    s, R, t = SM.sim(C[SM.RIG], q[SM.RIG]); r = Ro.from_matrix(R); t = t[:2]
    for _ in range(12):
        c = C @ r.as_matrix().T; e = q[:, :2] - (s * c[:, :2] + t); w = WT / np.sqrt(1 + (e ** 2).sum(1) / (s * .002) ** 2); J = ways6(c, s); d = np.linalg.solve(np.einsum('p,pci,pcj->ij', w, J, J) + 1e-9 * np.eye(6), np.einsum('p,pci,pc->i', w, J, e)); r = Ro.from_rotvec(d[:3]) * r; s += d[3]; t = t + d[4:6]
    return s, r, t
def ways6(c, s): o = np.zeros(len(c)); i = np.ones(len(c)); return np.stack([np.stack([o, s * c[:, 2], -s * c[:, 1], c[:, 0], i, o], 1), np.stack([-s * c[:, 2], o, s * c[:, 0], c[:, 1], o, i], 1)], 1)
UNDER, FROM = np.array([0, 6., 9.8, 0, 0, 0, 0]), 4.7   # (how high the dark under her teeth is, mm: so much for each way, less so much: measured on her model)
def lacks(film, game, D, was, under, say=False):
    """what the game's face lacks of the film's: so much of each way, after so small a turn, step and growth of the head as goes with it; under: the dark under her teeth, film and game, dots"""
    s, r, t = stands(game, X + np.einsum('k,kpc->pc', was, D)); R = r.as_matrix(); c = (X + np.einsum('k,kpc->pc', was, D)) @ R.T; y = film[:, :2] - game[:, :2]; J = np.concatenate([ways6(c, s), s * np.einsum('kpc,dc->pdk', D, R[:2])], 2); K = len(D); n = (s * .0012) ** 2 * 12; free = np.r_[[1 / .06 ** 2] * 3, 1 / (.05 * s) ** 2, 0, 0, 1 / LIKELY ** 2]; w = WT.copy()
    u = np.r_[np.zeros(6), UNDER] / .5; g_ = 1.; d = np.zeros(6 + K)
    for _ in range(12):
        h = np.nan_to_num(under) / s * [1 / g_, 1] * 1e3; m = UNDER @ was - FROM; m += h[1] - max(m, 0) if h[1] > 1. else 0; a = (max(h[0], .7) - m) / .5; on = h[0] > 1. or m + UNDER @ d[6:] > 1.;   # (what the picture of the game tells the measure by; where the film shows no dark there is only to be none)
        A = np.einsum('p,pci,pcj->ij', w, J, J) / n + np.outer(u, u) * on; d = np.linalg.solve(A + np.diag(free + 1e-9), np.einsum('p,pci,pc->i', w, J, y) / n + u * a * on); g_ = 1 + d[3] / s; e = y - np.einsum('pci,i->pc', J, d); w = WT / np.sqrt(1 + (e ** 2).sum(1) / (s * .0015) ** 2)
    if say: print('  the dark under her teeth %.1f, in the game %.1f mm;' % tuple(h), 'lacks', dict(zip(WAYS, d[6:].round(2).tolist()))); print('  turned %s deg, grown %.3f; left over, dots: lips %.2f (was %.2f), lids %.2f (%.2f), brows %.2f (%.2f); brows yet to go up, from the inner end out, her right %s her left %s' % (np.degrees(d[:3]).round(1).tolist(), d[3] / s, *(q for ix in (INN + OUT, LID, BROW) for q in (np.linalg.norm(e[ix], axis=1).mean(), np.linalg.norm((y - np.einsum('pci,i->pc', J[:, :, :6], d[:6]))[ix], axis=1).mean())), *(e[ix, 1].round(1).tolist() for ix in ([107, 66, 105, 63, 70], [336, 296, 334, 293, 300]))))
    return d[6:], np.linalg.norm(film[13, :2] - film[14, :2]) / s * 1e3, np.linalg.norm(game[13, :2] - game[14, :2]) / s * 1e3
EYE = {'v1': [{87: (.75, 0, 0), 90: (.72, .02, 0), 94: (.68, .08, .01), 98: (.66, .14, .02), 102: (.64, .16, .03), 107: (.64, .16, .03), 111: (.68, .20, .03), 115: (.80, .26, .04)}, {119: (.96, .42, .02), 124: (1., .46, .02), 138: (.97, .46, .03), 144: (.86, .46, .05), 146: (.78, .46, .08), 150: (.76, .50, .11), 154: (.78, .52, .12), 158: (.84, .62, .12)}],
       'v3': [{57: (.86, 0, 0), 61: (.82, .04, 0), 82: (.76, .50, .10), 90: (.76, .38, .18), 92: (.80, .30, .24), 94: (.82, .27, .30), 96: (.85, .24, .42), 98: (.86, .22, .54), 100: (.87, .20, .60), 104: (.88, .20, .64), 116: (.92, .20, .64), 120: (1., .42, .54), 122: (1.05, .52, .44), 124: (1.1, .60, .30)}]}   # (stretches where she is seen so far from the side that no face is found, or what is found of it is a guess: smile, grin, open as seen by eye. Laughing over her shoulder she was told a jaw dropped open and no teeth bared, and both rows stood in her mouth where the film has the upper one and the dark under it)
if __name__ == '__main__':
    D = ways(); loud = [int(q) for q in os.environ.get('SAY', '').split(',') if q]
    for n in sys.argv[1:] or ('v1', 'v3'):
        f = pickle.load(open(W + n + '.pkl', 'rb'))['f']; g = pickle.load(open(W + 'gface_%s.pkl' % n, 'rb')); lk = g['looks']; under = g['dark']; g = g['face']; F = len(f); t = np.arange(F); col = lambda k: lk[:, FACE.index(k)]; was = np.stack([col(k) for k in WAYS[:-1]] + [(col('browup') - col('browdown'))], 1); d = np.full((F, len(WAYS)), np.nan); gap = np.full((F, 2), np.nan)
        for i in range(F):
            if 'face' in f[i] and i in g:
                if i in loud: print(n, i)
                d[i], gap[i, 0], gap[i, 1] = lacks(f[i]['face'] * [1, -1, -1], g[i] * [1, -1, -1], D, was[i], under[i], i in loud)
        ok = np.isfinite(d[:, 0]); d = np.stack([np.interp(t, t[ok], median_filter(c[ok], 3, mode='nearest')) for c in d.T], 1); d = gf(d, 1.2, axis=0, mode='nearest'); far = gf((~ok).astype(float), 1.); d[:, 3:] *= (1 - np.clip(far * 1.5, 0, 1))[:, None]; p = was + d; shut = np.interp(t, t[ok], gap[ok, 0])
        for h in EYE.get(n, []): a, e = min(h), max(h); on = np.interp(t, [a - 4, a, e, e + 4], [0, 1, 1, 0]); p[:, :3] = p[:, :3] * (1 - on)[:, None] + np.stack([np.interp(t, sorted(h), [h[k][c] for k in sorted(h)]) for c in range(3)], 1) * on[:, None]; shut = shut * (1 - on) + 9 * on
        p[:, 1:3] *= gf(SM_(.7, 1.7, shut), .8)[:, None]; o = dict(smile=p[:, 0], grin=p[:, 1], open=p[:, 2], blink=p[:, 3], wide=p[:, 4] + np.clip(-p[:, 3], 0, .4) * .8, cheek=p[:, 5], browup=p[:, 6], browdown=-p[:, 6]); o = {k: np.clip(v, 0, MOST[k]) for k, v in o.items()}   # (lips that are shut in the film are shut)
        print(n, 'off yet (rms):', ', '.join('%s %.2f' % (k, np.sqrt((d[ok, j] ** 2).mean())) for j, k in enumerate(WAYS)), '; the lips gap, mm: film %.1f, game %.1f, off by %.1f' % (np.nanmean(gap[:, 0]), np.nanmean(gap[:, 1]), np.sqrt(np.nanmean((gap[:, 0] - gap[:, 1]) ** 2))))
        np.savez(W + 'smiled_%s.npz' % n, **o); keys = list(o); print('frame', ' '.join(k[:8].rjust(11) for k in keys)); [print('%4d ' % i, ' '.join(('%.2f (%.2f)' % (o[k][i], col(k)[i])).rjust(11) for k in keys), '' if ok[i] else 'none') for i in range(0, F, 6)]
