"""나무와 바위의 모양(trees.npz, rocks.npz)을 pack.gd가 읽을 한 파일로: python pack.py <trees.npz> <rocks.npz> <march.bin>"""
import json
import sys
import numpy as np


def main(trees, rocks, out):
    T, R = np.load(trees), np.load(rocks)
    head, body = [], []
    for k in sorted({k.rsplit('_', 1)[0] for k in T.files}):
        v, n, t, c, i = (T[f'{k}_{q}'] for q in 'vntci')
        head.append(dict(name=k, set='trees', n=len(v), ni=int(i.size)))
        body += [v.astype('<f4'), n.astype('<f4'), t.astype('<f4'), np.round(np.clip(c, 0, 1) * 255).astype('u1'), i[:, ::-1].astype('<u4')]
    for k in sorted({k.rsplit('_', 1)[0] for k in R.files}):
        v, n, t = (R[f'{k}_{q}'] for q in 'vnt')
        q = np.round(np.hstack([v, n, t]), 4)                     # 같은 점은 하나로
        u, inv = np.unique(q, axis=0, return_inverse=True)
        i = inv.reshape(-1, 3)
        head.append(dict(name=k, set='rocks', n=len(u), ni=int(i.size)))
        body += [u[:, :3].astype('<f4'), u[:, 3:6].astype('<f4'), u[:, 6:].astype('<f4'), i[:, ::-1].astype('<u4')]
    j = json.dumps(head).encode()
    with open(out, 'wb') as f:
        f.write(b'MRC1' + len(j).to_bytes(4, 'little') + j)
        for b in body:
            f.write(np.ascontiguousarray(b).tobytes())
    print(out, sum(b.nbytes for b in body) // 1000, 'kB', len(head), '가지')


if __name__ == '__main__':
    main(*sys.argv[1:4])
