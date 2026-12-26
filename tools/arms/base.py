"""한 손과 아래팔을 떼어 낸다: 남자, 젊은 사람, 근육 있는 편. 미터, 손목이 원점, +z 손가락 쪽, +y 손등, +x 엄지 반대쪽(오른손)"""
import numpy as np, pickle
from hum import V, F, G, wt, rig, tgt, joint
P = V.copy()
for n, k in {'macrodetails/caucasian-male-young': .5, 'macrodetails/asian-male-young': .5, 'macrodetails/universal-male-young-averagemuscle-averageweight': .45, 'macrodetails/universal-male-young-maxmuscle-averageweight': .55}.items():
    i, x = tgt(n); P[i] += x * k
B = [b for b in rig['bones'] if b.endswith('.R') and any(s in b for s in ('wrist', 'finger', 'meta', 'lowerarm'))]
W = np.zeros((len(V), len(B)))
for j, b in enumerate(B):
    for i, w in wt[b]: W[int(i), j] = w
J = {b: (joint(P, b + '____head') if 'joint-' + b + '____head' in G else None) for b in B}
def jv(name): return P[np.array(rig['joints'][name])].mean(0)
J = {b: (jv(rig['bones'][b]['head']), jv(rig['bones'][b]['tail'])) for b in B}
body = np.array(G['body']); f = F[body]; keep = (W[f].sum(2) > .5).all(1); f = f[keep]
print(len(f), 'quads; hand', np.linalg.norm(J['wrist.R'][0] - J['finger3-3.R'][1]) * .1, 'm wrist to middle tip joint; forearm', np.linalg.norm(J['lowerarm01.R'][0] - J['wrist.R'][0]) * .1)
u, inv = np.unique(f, return_inverse=True); X = P[u] * .1; w = W[u]; w /= np.maximum(w.sum(1, keepdims=True), 1e-9); q = inv.reshape(f.shape)
J = {b: (a * .1, c * .1) for b, (a, c) in J.items()}
o = J['wrist.R'][0]; z = J['finger3-1.R'][0] - o; z /= np.linalg.norm(z); a = J['finger5-1.R'][0] - J['finger2-1.R'][0]; x = a - z * (a @ z); x /= np.linalg.norm(x); y = np.cross(z, x); R = np.stack([x, y, z], 0)
X = (X - o) @ R.T; J = {b: ((a - o) @ R.T, (c - o) @ R.T) for b, (a, c) in J.items()}
T = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]
vol = np.einsum('ij,ij->i', X[T[:, 0]], np.cross(X[T[:, 1]], X[T[:, 2]])).sum(); print('volume', vol, 'extent', X.min(0), X.max(0))
pickle.dump(dict(X=X, q=q, T=T, w=w, B=B, J=J), open('w/base.pkl', 'wb'))
for b in B: print(b, J[b][0].round(4), J[b][1].round(4))
