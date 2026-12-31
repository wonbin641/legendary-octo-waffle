"""Her skin and clothes in a pose of the game, worked out here as the game's own shader does it: the shifts out of the table, then the bones.
   dump('v1:0,v1:20') asks the game for the poses; Model().at(pose) gives places and leanings (game's size)"""
import os, json, struct, subprocess, numpy as np, skinny as S
from place import *
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
def dump(at, out=None, poses='poses.json'):
    out = out or W + 'poses_dump.json'; r = subprocess.run('cd %s && timeout 100 godot --headless --path . res://tests/wife_show.tscn -- --poses=%s --out=%s --at=%s < /dev/null 2>&1' % (os.environ.get('WIFE_GAME', HERE + '../../godot'), W + poses, out, at), shell=True, capture_output=True, text=True); assert 'DONE' in r.stdout, r.stdout[-1500:]
    d = json.load(open(out)); return {k: dict(P=np.array(v['P']), G=np.array(v['G']), f=np.array(v['f']), looks=np.array(v['looks'])) for k, v in d.items()}
class Model:
    def __init__(s, lv=0, surf=(1, 4)):
        f = open(os.environ.get('WIFE_BIN', W + 'wife.bin'), 'rb'); assert f.read(4) == b'WIF3'; u = lambda n=1: struct.unpack('<%dI' % n, f.read(4 * n)); fl = lambda n, k: np.frombuffer(f.read(n * k * 4), np.float32).reshape(n, k); M = []
        for l in range(u()[0]):
            o = []
            for q in range(u()[0]): n, ni = u(2); a = [fl(n, k) for k in (3, 3, 4, 2, 4, 2, 4, 4, 2)]; o.append((a, np.frombuffer(f.read(ni * 4), np.uint32).reshape(-1, 3)))
            M.append(o)
        T = []
        for i in range(u()[0]): h = u()[0]; no = u()[0]; of = u(no); T.append((np.array(of).reshape(-1, 3), np.frombuffer(f.read(1024 * h * 6), np.float16).reshape(-1, 3).astype(float)))
        s.of, s.im = T[0]; A = [M[lv][q] for q in surf]; c = lambda i: np.concatenate([a[0][i] for a in A]); s.V, s.N, s.uv, s.C, s.Gp, s.b, s.w, s.R = (c(i).astype(float) for i in (0, 1, 3, 4, 5, 6, 7, 8)); s.b = s.b.astype(int); s.kind = np.round(s.C[:, 1] * 32).astype(int); s.surf = np.concatenate([np.full(len(a[0][0]), q) for a, q in zip(A, surf)]); n = 0; F = []
        for a in A: F.append(a[1].astype(int) + n); n += len(a[0][0])
        s.F = np.concatenate(F)
    def shifts(s, mix, only=None):
        d, e = np.zeros_like(s.V), np.zeros_like(s.V)
        for j in (0, 1):
            g = s.Gp[:, j].astype(int); r = s.R[:, j]
            for gi in range(len(s.of)):
                if only is not None and gi not in only: continue
                m = (g == gi) & (r >= 0)
                if not m.any(): continue
                at, k, first = s.of[gi]; rr = r[m].astype(int)
                for q in range(k): d[m] += s.im[at + (rr * k + q) * 2] * mix[first + q]; e[m] += s.im[at + (rr * k + q) * 2 + 1] * mix[first + q]
        return d, e
    def raised(s, p):
        """how far each upper arm is up (as WifeArt.Rig.upload tells it): for the lift of the shoulder's cap, that goes; for the hollow behind the armpit, that fills sooner"""
        y = [p['G'][2][:, 1] @ d / np.linalg.norm(d) for d in (p['P'][8] - p['P'][7], p['P'][32] - p['P'][31])]; return [(lambda t: t * t * (3 - 2 * t))(np.clip((q - lo) / wide, 0, 1)) for lo, wide in ((-.80, .60), (-.92, .26)) for q in y]
    def at(s, p, shape=True, only=None):
        mix = np.zeros(64); L = p['looks']; mix[:8] = L[:8]; mix[8:52] = p['f'][:44]; mix[52:60] = L[8:16]; mix[60:64] = s.raised(p); d, e = s.shifts(mix, only) if shape else (0., 0.); return S.skin(s.V + d, s.N + e, s.b, s.w, p['G'], p['P'])
