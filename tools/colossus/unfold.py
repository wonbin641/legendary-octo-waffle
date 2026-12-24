"""The game skin cut open and laid flat, his face larger than the rest (xatlas) -> w/uv.npz: points (split at the cuts), triangles"""
import numpy as np, xatlas, time, sys, low, form, look
from place import WK
def main(size=4096, pad=5):
    t = time.time(); z = np.load(WK + 'low.npz'); V, F, N, W = (z[k] for k in 'VFNW'); T, TF, TJ, _ = form.teeth(7, 5); TW = np.zeros((len(T), W.shape[1]), W.dtype); TW[:, form.ID['jaw']] = TJ; TW[:, form.ID['head']] = 1 - TJ; tooth = np.r_[np.zeros(len(V), bool), np.ones(len(T), bool)]; F = np.concatenate([F, TF + len(V)]); V = np.concatenate([V, T]); N = np.concatenate([N, look.normals(T, TF)]); W = np.concatenate([W, TW])
    X = low.swell(V).astype(np.float32); a = xatlas.Atlas(); a.add_mesh(X, F.astype(np.uint32), N.astype(np.float32)); c = xatlas.ChartOptions(); c.max_iterations = 2; c.max_cost = 4.; c.normal_deviation_weight = 1.2; c.normal_seam_weight = 0; c.roundness_weight = .02; c.straightness_weight = 5.; p = xatlas.PackOptions(); p.resolution = size; p.padding = pad; p.bilinear = True; p.create_image = False; p.bruteForce = False
    a.generate(c, p); m, f, uv = a[0]; print('charts', a.chart_count, 'utilised %.3f' % a.utilization, a.width, a.height, 'pages', a.atlas_count, 'points', len(m), 'from', len(V), '%.0f s' % (time.time() - t)); np.savez(WK + 'uv.npz', V=V[m], N=N[m], W=W[m], F=f.astype(np.int32), uv=uv.astype(np.float32), src=m, tooth=tooth[m])
if __name__ == '__main__': main()
