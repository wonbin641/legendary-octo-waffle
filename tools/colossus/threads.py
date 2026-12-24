"""What hangs off him in threads: torn skin and sinew under his arms, his chin, his belly and thighs; spit from his lips, and drawn
   out between his jaws.  Those that hang are kept as their root alone, how long and how wide: the shader lets them down from it, so
   they hang straight whatever he does.  threads(z, n) -> what a skin's points carry (V N T U C B) and triangles"""
import numpy as np, form
STEPS = 7
def bones(W, n=2):
    """the two bones a thread's root goes with most, as pack.four writes them"""
    top = np.argsort(-W, axis=1)[:, :n]; w = np.take_along_axis(W, top, 1); w /= w.sum(1, keepdims=True); k = np.round(w * 60).astype(int); k[:, 0] += 60 - k.sum(1); return top + k / 64.
def tube(n):
    """triangles of a three-sided tube of n rings"""
    j, s = np.meshgrid(np.arange(n - 1), np.arange(3), indexing='ij'); a, b = j * 3 + s, j * 3 + (s + 1) % 3; return np.concatenate([np.stack([a, b, a + 3], -1), np.stack([b, b + 3, a + 3], -1)]).reshape(-1, 3)
def threads(z, count, spit=True, seed=11):
    V, N, W, F, uv, tooth = (z[k].astype(float) if z[k].dtype.kind == 'f' else z[k] for k in ('V', 'N', 'W', 'F', 'uv', 'tooth')); rng = np.random.default_rng(seed); ID = form.ID; o = {k: [] for k in 'VNTUCB'}; I = []; n = 0; T3 = tube(STEPS + 1); ring = np.stack([np.cos(np.arange(3) * 2.0944), np.zeros(3), np.sin(np.arange(3) * 2.0944)], 1)
    c = V[F].mean(1); nf = N[F].mean(1); a = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1); w = W[F[:, 0]]; g = lambda *k: sum(w[:, ID[q]] for q in k)
    # most under his arms, then his chin and breast, his belly and between his legs; none on his hands and feet
    like = 3.0 * g('uarmL', 'uarmR') + 3.4 * g('farmL', 'farmR') + 2.4 * g('head', 'jaw', 'neck') + 1.3 * g('chest', 'hump') + 1.2 * g('belly', 'hips') + 1.5 * g('thighL', 'thighR') + .7 * g('shinL', 'shinR'); like = like * a * np.clip(.45 - nf[:, 1], 0, 1.2) * ~tooth[F[:, 0]] * (c[:, 1] > 1.2)
    pick = rng.choice(len(F), count, replace=False, p=like / like.sum()); far = (g('uarmL', 'uarmR', 'farmL', 'farmR') + .5 * g('jaw', 'head'))[pick]; long = np.exp(rng.normal(np.log(.34 + .22 * far), .42, count)).clip(.14, 1.25); wide = (.010 + .014 * rng.random(count)) * (.8 + .5 * long)
    root = c[pick] - nf[pick] * .02; B = bones(w[pick]); U = uv[F[pick, 0]]
    if spit:
        # from the tips of his upper fangs and off his lower lip: long and thin, the colour of the fangs' tips
        T, TF, TJ, al = form.teeth(7, 5); at = np.flatnonzero(tooth); src = z['src'][at] - (z['src'][~tooth].max() + 1); tip = al[src] > .9; dull = uv[at][(al[src] > .15) & (al[src] < .5)]; tv = V[at][tip]; tu = uv[at][tip]; up = W[at][tip][:, ID['head']] > .5; q = np.flatnonzero(up)[rng.choice(up.sum(), 9, replace=False)]; bow = [form.BOW[i] for i in range(len(form.BOW))]; lip = np.array([form.HC + form.lower(b, -.05) for b in bow]); lp = lip[rng.integers(1, len(lip) - 1, 9)] + rng.normal(0, .03, (9, 3))
        root = np.concatenate([root, tv[q], lp]); one = lambda b: np.tile([ID[b] + 60 / 64., 0.], (9, 1)); B = np.concatenate([B, one('head'), one('jaw')]); U = np.concatenate([U, dull[rng.integers(0, len(dull), 18)]]); long = np.r_[long, rng.uniform(.20, .60, 9), rng.uniform(.35, 1.2, 9)]; wide = np.r_[wide, rng.uniform(.004, .009, 18)]
    order = np.argsort(-long); t = np.repeat(np.arange(STEPS + 1) / STEPS, 3)
    for i in order:
        k = 3 * (STEPS + 1); o['V'].append(np.tile(root[i], (k, 1))); o['N'].append(np.tile(ring, (STEPS + 1, 1))); o['T'].append(np.tile([0, -1, 0, 1.], (k, 1))); o['U'].append(np.tile(U[i], (k, 1))); o['C'].append(np.stack([t, np.ones(k), np.full(k, round(rng.random() * 16) / 16), np.full(k, .5)], 1)); o['B'].append(np.tile(np.r_[B[i], round(wide[i] * 1000), round(long[i] * 100)], (k, 1))); I.append(T3 + n); n += k
    if spit:
        # drawn out between his jaws: one end goes with his head, the other with his jaw
        for j in range(12):
            u = [.04, .09, .15, .22, .30, .43, .60, .71, .79, .86, .91, .96][j] + rng.normal(0, .02); lerp = lambda f, h, u: (lambda p: p[min(int(u * (len(p) - 1)), len(p) - 2)] * (1 - (u * (len(p) - 1)) % 1) + p[min(int(u * (len(p) - 1)), len(p) - 2) + 1] * ((u * (len(p) - 1)) % 1))(np.array([f(b, h) for b in form.BOW])); a_, b_ = form.HC + lerp(form.upper, -.02, u), form.HC + lerp(form.lower, .02, np.clip(u + rng.normal(0, .09), .03, .97)); s = np.arange(STEPS + 1) / STEPS; r = rng.uniform(.004, .009) * (1 - .62 * np.sin(np.pi * s)); m = a_ + (b_ - a_) * s[:, None]; m += np.outer(np.sin(np.pi * s), rng.normal(0, .045, 3)) + np.outer(np.sin(2 * np.pi * s), rng.normal(0, .02, 3)); k = 3 * (STEPS + 1); w_ = np.round(s * 60); f = np.stack([ID['head'] + (60 - w_) / 64, ID['jaw'] + w_ / 64, np.zeros(STEPS + 1), np.zeros(STEPS + 1)], 1)
            o['V'].append(np.repeat(m, 3, 0) + np.tile(ring, (STEPS + 1, 1)) * np.repeat(r, 3)[:, None]); o['N'].append(np.tile(ring, (STEPS + 1, 1))); o['T'].append(np.tile([0, -1, 0, 1.], (k, 1))); o['U'].append(np.tile(dull[rng.integers(0, len(dull))], (k, 1))); o['C'].append(np.tile([0, .1, .5, 1.], (k, 1))); o['B'].append(np.repeat(f, 3, 0)); I.append(T3 + n); n += k
    return {k: np.concatenate(v) for k, v in o.items()}, np.concatenate(I)
