"""How her face smiles, read off the films: the 478 places the finder gives in each frame, the head's turn taken out, and what of their
   ways goes with the closed smile, with the smile that shows her teeth, with the lids and brows. -> w/smiles.npz: D (names, 478, 3) in metres on her own head"""
import pickle, numpy as np
from place import *
RIG = [10, 338, 297, 332, 284, 251, 109, 67, 103, 54, 21, 151, 9, 8, 168, 6, 197, 127, 356, 234, 454, 162, 389, 33, 133, 362, 263, 195]
def sim(a, b, w=None):
    """the size, turn and place that lay a on b"""
    w = np.ones(len(a)) if w is None else w; w = w / w.sum(); ac, bc = w @ a, w @ b; A = a - ac; U, D, Vt = np.linalg.svd((A * w[:, None]).T @ (b - bc)); d = np.sign(np.linalg.det(Vt.T @ U.T)); R = Vt.T @ np.diag([1, 1, d]) @ U.T; s = (D * [1, 1, d]).sum() / (w @ (A ** 2).sum(1)); return s, R, bc - s * R @ ac
JAW = [172, 397, 136, 365, 150, 379, 58, 288, 132, 361, 176, 400, 148, 377, 152]; BACK = [132, 361, 58, 288, 93, 323]
def frames(n, most=16.):
    f = pickle.load(open(W + n + '.pkl', 'rb'))['f']; o = []
    for i, x in enumerate(f):
        if 'blend' not in x: continue
        M = x['faceM'][:3, :3]; yaw = np.degrees(np.arctan2(M[0, 2], M[2, 2])); b = x['blend']
        if abs(yaw) > most or (b['eyeBlinkLeft'] + b['eyeBlinkRight']) / 2 > .45: continue
        o.append((i, x['face'] * [1, -1, -1], b))
    return o
two = lambda b, k: (b[k + 'Left'] + b[k + 'Right']) / 2
def read():
    X = np.load(W + 'facemarks.npz')['X']; Z, Y_, who = [], [], []; fs = {n: frames(n) for n in ('v1', 'v3')}; ne = [q[1] for n in fs for q in fs[n] if two(q[2], 'mouthSmile') < .03 and q[2]['mouthPucker'] < .45]; ref = ne[0]
    for _ in range(4): al = [(lambda s, R, t: s * a @ R.T + t)(*sim(a[RIG], ref[RIG])) for a in ne]; ref = np.mean(al, 0)
    s, R, t = sim(ref, X); ref = s * ref @ R.T + t; print('calm frames', len(ne), 'her calm face in the films against her own head: off by median %.1f mm' % (np.median(np.linalg.norm(ref - X, axis=1)) * 1e3))
    for n in fs:
        for i, a, b in fs[n]: s, R, t = sim(a[RIG], ref[RIG]); Z.append(s * a @ R.T + t - ref); sm = two(b, 'mouthSmile') / .75; gr = np.clip((two(b, 'mouthUpperUp') - .02) / .6, 0, 1); Y_.append([1. if n == 'v1' else 0, 1. if n == 'v3' else 0, sm, gr, two(b, 'eyeBlink'), b['browInnerUp'] - .7, b['mouthPucker'], two(b, 'eyeSquint')]); who.append((n, i))
    return ref, np.array(Z), np.array(Y_), who, X
if __name__ == '__main__':
    ref, Z, Y_, who, X = read(); n = len(Z); w = np.ones(n)
    for _ in range(5): A = Y_ * w[:, None]; C = np.linalg.solve(A.T @ Y_ + 1e-2 * np.eye(Y_.shape[1]), np.einsum('fk,fpc->kpc', A, Z).reshape(Y_.shape[1], -1)).reshape(-1, 478, 3); E = Z - np.einsum('fk,kpc->fpc', Y_, C); r = np.sqrt((E ** 2).sum(2).mean(1)); w = 1 / (1 + (r / np.median(r)) ** 2)
    print(n, 'frames; left over: rms %.2f mm (was %.2f)' % (np.sqrt((E ** 2).sum(2).mean()) * 1e3, np.sqrt((Z ** 2).sum(2).mean()) * 1e3)); nm = ['v1', 'v3', 'smile', 'grin', 'blink', 'brow', 'pucker', 'squint']; np.set_printoptions(suppress=True, precision=1, linewidth=200); at = dict(corner_R=61, corner_L=291, up_mid=0, up_in=13, lo_in=14, lo_mid=17, chin=152, cheek_R=50, cheek_L=280, fold_R=205, fold_L=425, lidlow_R=145, lidlow_L=374, nosewing_R=98, nosewing_L=327, jaw_R=172, jaw_L=397)
    for k in ('smile', 'grin'): print(k, {a: (C[nm.index(k)][i] * 1e3).round(1).tolist() for a, i in at.items()})
    # what is only the head's own small turn in it (the finder's depth is a guess: a smile looked like a nod) is taken out: skull and jaw stay
    for k in ('smile', 'grin', 'pucker', 'squint', 'brow', 'blink'):
        j = nm.index(k); st = np.array(RIG + (JAW if k != 'grin' else BACK)); P = X[st]; w = np.ones(len(st)); D = C[j]
        for _ in range(8):   # six numbers of a turn and a step, two more: depth alone may lean
            c0 = P.mean(0); q = P - c0; o = np.zeros(len(P)); e = np.ones(len(P)); A = np.concatenate([np.stack([np.stack([o, q[:, 2], -q[:, 1], e, o, o, o, o], 1), np.stack([-q[:, 2], o, q[:, 0], o, e, o, o, o], 1), np.stack([q[:, 1], -q[:, 0], o, o, o, e, q[:, 1], q[:, 0]], 1)], 1)]); b = D[st]; ww = np.repeat(w, 3).reshape(-1, 3); ww[:, 2] *= .5; M = np.einsum('nik,ni,nil->kl', A, ww, A) + 1e-9 * np.eye(8); x = np.linalg.solve(M, np.einsum('nik,ni,ni->k', A, ww, b)); r = b - np.einsum('nik,k->ni', A, x); w = 1 / (1 + ((r[:, :2] ** 2).sum(1) + .2 * r[:, 2] ** 2) / .0010 ** 2)
        q = X - c0; o = np.zeros(478); e = np.ones(478); A = np.stack([np.stack([o, q[:, 2], -q[:, 1], e, o, o, o, o], 1), np.stack([-q[:, 2], o, q[:, 0], o, e, o, o, o], 1), np.stack([q[:, 1], -q[:, 0], o, o, o, e, q[:, 1], q[:, 0]], 1)], 1); C[j] = D - np.einsum('nik,k->ni', A, x)
    print('the head held still:')
    for k in ('smile', 'grin', 'squint', 'brow'): print(k, {a: (C[nm.index(k)][i] * 1e3).round(1).tolist() for a, i in at.items()})
    np.savez(W + 'smiles.npz', D=C, names=nm, ref=ref, X=X)
