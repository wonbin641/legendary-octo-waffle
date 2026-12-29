"""Her figure dressed: skin only where her suit leaves it free, the sewn suit: points, triangles, colours, normals for clay.draw"""
import numpy as np, base as B
from place import *
SKIN = np.array([150, 172, 214.]); PAL = np.array([[62, 58, 58.], [84, 80, 80.], [190, 186, 184.], [26, 24, 24.]])
def figure(low=-.80):
    z = np.load(W + 'whole2.npz'); X = z['X'].astype(float); F = z['F']; s = np.load(W + 'hem2.npy').astype(float); free = F[(s[F].min(1) < 5) & (X[F][..., 1].min(1) > low)]; N = B.normals(X, B.tri(F)); X = X - N * (.0014 * np.clip((s + 1.5) / 3, 0, 1))[:, None]; q = np.load(W + 'sewn.npz'); P = np.vstack([X, q['V']]); T_ = np.vstack([B.tri(free), q['T'] + len(X)]); c = np.vstack([np.tile(SKIN, (len(X), 1)), PAL[q['kind']]]); return P.astype(float), T_, c, np.vstack([N, q['N']]).astype(float)
if __name__ == '__main__':
    import clay as CL, cv2
    P, T_, c, N = figure(); a = [CL.draw(P, None, y, (0, -.13, 1.30), 1000, .5, 0, col=c, tri=T_, N=N, lamp=(.5, .5, .75)) for y in (0, 45, 90, 180)]; cv2.imwrite(O + 'dressed.jpg', np.hstack(a), [1, 90])
