"""지은 여왕벌을 거리마다의 메시로: python pack.py <폴더> -> queen.bin (pack.gd가 고도의 메시로 바꿔요). 점마다 제자리의 그늘을 구워 적어요."""
import sys, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import embreex.rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
from kit import nz, sm
import model as M, wing as WG
LEVELS = (1.0, 0.56, 0.30); WINGS = (1.0, 0.5)
def dirs(n): i = np.arange(n) + 0.5; g = np.pi * (1 + 5 ** 0.5); z = np.sqrt(1 - i / n); r = np.sqrt(i / n); return np.stack([r * np.cos(g * i), r * np.sin(g * i), z], 1)
def shade(P, N, tri, rays=96, reach=0.42):
    """자리마다 하늘이 얼마나 보이는지: 먼 것은 덜 가리는 것으로"""
    sc = rtcs.EmbreeScene(); TriangleMesh(sc, tri.astype(np.float32)); D = dirs(rays); a = np.where(np.abs(N[:, :1]) < 0.9, [[1.0, 0, 0]], [[0, 1.0, 0]]); x = nz(np.cross(a, N)); y = np.cross(N, x); out = []
    for k in np.array_split(np.arange(len(P)), max(1, len(P) // 8000)):
        d = (x[k, None] * D[None, :, :1] + y[k, None] * D[None, :, 1:2] + N[k, None] * D[None, :, 2:]).reshape(-1, 3); h = sc.run(np.repeat(P[k] + N[k] * 0.0022, rays, 0).astype(np.float32), d.astype(np.float32), np.full(len(d), reach, np.float32), query='DISTANCE').reshape(-1, rays); h = np.clip(h / reach, 0, 1); out.append((h ** 0.5).mean(1))
    return np.concatenate(out)
def write(f, a, extra):
    I = a['I'][:, ::-1]; n = len(a['P']); f.write(struct.pack('<II', n, I.size)); f.write(a['P'].astype('<f4').tobytes()); f.write(a['N'].astype('<f4').tobytes()); f.write(a['U'].astype('<f4').tobytes()); c = a['C']
    f.write((np.clip(np.c_[c[:, 0] * 10 / 255, c[:, 1:]], 0, 1) * 255 + 0.5).astype(np.uint8).tobytes())   # (재질 번호의 열 배, 그늘, 남는 둘)
    f.write(a['B'].astype('<f4').tobytes()); f.write(a['W'].astype('<f4').tobytes()); f.write(a['X'].astype('<f4').tobytes() if extra else b''); f.write(I.astype('<u4').tobytes())
def main(out):
    f = open(os.path.join(out, 'queen.bin'), 'wb'); f.write(b'QUN1' + struct.pack('<III', len(LEVELS), len(WINGS), len(M.NAMES)))
    f.write(M.REST.astype('<f4').tobytes()); f.write(np.array(M.PARENT, '<i4').tobytes()); ax = np.array([M.EYES[s][i] for s in (1, -1) for i in (1, 2, 3)]); f.write(ax.astype('<f4').tobytes()); s = '\n'.join(M.NAMES).encode(); f.write(struct.pack('<I', len(s)) + s)
    for q in LEVELS:
        a, b = M.build(q); T = np.concatenate([a['P'][a['I']][~np.isin(a['C'][a['I'][:, 0], 0], (M.LIP, M.MOUTH, M.TEETH, M.TONGUE))], b['P'][b['I']]])
        for m in (a, b): m['C'][:, 1] = shade(m['P'], m['N'], T)
        a['C'][np.isin(a['C'][:, 0], (M.EYE, M.LIDS, M.LINER, M.LIP, M.MOUTH, M.TEETH, M.TONGUE)), 1] = 1.0   # (눈과 눈꺼풀, 입과 입안의 그늘은 지금 어떻게 떴는지에 따라 셰이더가 그려요)
        for m in (a, b): print(q, len(m['P']), 'points', len(m['I']), 'triangles, shade', m['C'][:, 1].min().round(2), m['C'][:, 1].mean().round(2))
        write(f, a, False); write(f, b, True)
    for q in WINGS:
        for D in (WG.UPPER, WG.LOWER):
            for s in (1, -1): a, L = WG.wing(D, s, q); f.write(struct.pack('<f', L)); write(f, a, False)
        print('wings', q, len(a['P']), len(a['I']))
    f.close(); print(os.path.getsize(os.path.join(out, 'queen.bin')) // 1024, 'KB')
if __name__ == '__main__': main(sys.argv[1])
