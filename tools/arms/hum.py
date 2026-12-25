import numpy as np, json, os
D = os.environ.get('ARMS_MH', 'mh') + '/makehuman/data/'
V = []; F = []; G = {}; g = ''; T = []; FT = []
for l in open(D + '3dobjs/base.obj', encoding='utf8'):
    k = l.split()
    if not k: continue
    if k[0] == 'v': V.append([float(a) for a in k[1:4]])
    elif k[0] == 'vt': T.append([float(a) for a in k[1:3]])
    elif k[0] == 'g': g = k[1]
    elif k[0] == 'f':
        q = [a.split('/') for a in k[1:]]; G.setdefault(g, []).append(len(F)); i = [int(a[0]) - 1 for a in q]
        if len(i) == 3: i.append(i[2])
        F.append(i)
V = np.array(V); F = np.array(F)
rig = json.load(open(D + 'rigs/default.mhskel')); wt = json.load(open(D + 'rigs/default_weights.mhw'))['weights']
def tgt(n):
    I = []; X = []
    for l in open(D + 'targets/' + n + '.target', encoding='utf8'):
        if l[0] == '#' or not l.strip(): continue
        a = l.split(); I.append(int(a[0])); X.append([float(b) for b in a[1:4]])
    return np.array(I, int), np.array(X, float).reshape(-1, 3)
def joint(P, n): return P[np.unique(F[G['joint-' + n]])].mean(0)
if __name__ == '__main__':
    print(V.shape, F.shape, len(G)); print([b for b in rig['bones'] if '.R' in b and any(s in b for s in ('hand', 'wrist', 'finger', 'meta', 'lowerarm'))]); print(rig['bones']['finger2-1.R'], rig['joints'].keys().__len__())
    import os; print(os.listdir(D + 'targets/macrodetails')[:10], len(os.listdir(D + 'targets/macrodetails'))); print(sum(1 for b in wt if 'finger' in b))
