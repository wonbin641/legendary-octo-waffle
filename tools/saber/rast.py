"""The model drawn where the owner's three pictures have it: to lay over them, and to know what each of them sees of it.
   (They are taken from about five metres, a little above his belt: what is nearer to the camera is a little larger.)"""
import numpy as np
from place import W, O
from rast_e import raster, normals, tri, samp   # (tools/elder's)
S = 1.83 / 1750; Y0 = 1892.0; WW, HH = 1500, 2000; D, HC = 5.0, 1.10     # a pixel in metres at his middle, the floor's row there, how far off the camera is and how high
X0 = {'front': 750.0, 'back': 751.0, 'side': 731.0}; YAW = np.radians(13.0); CY, SY = np.cos(YAW), np.sin(YAW)      # (from the side he stands turned a little to the camera)
def turn(V, view):
    """-> across the picture, up, towards the camera"""
    x, y, z = V[..., 0], V[..., 1], V[..., 2]
    if view == 'front': return np.stack([x, y, z], -1)
    if view == 'back': return np.stack([-x, y, -z], -1)
    return np.stack([z * CY + x * SY, y, -x * CY + z * SY], -1)          # (his right side; his front to the picture's right)
def project(V, view):
    """-> (the picture's x, y, how far from the camera)"""
    q = turn(V, view); k = D / (D - q[..., 2]); return np.stack([X0[view] + q[..., 0] / S * k, Y0 - HC / S - (q[..., 1] - HC) / S * k, -q[..., 2]], -1)
AX = {'front': (0, 0, 1), 'back': (0, 0, -1), 'side': (-CY, 0, SY)}
def shade(V, F, view, col=(190, 205, 215), N=None):
    P = project(V, view); tid, zb, bc = raster(P, F, WW, HH); N = normals(V, F) if N is None else N; m = tid >= 0; f = F[tid[m]]; b = np.c_[bc[m], 1 - bc[m].sum(1)]; n = (N[f] * b[..., None]).sum(1); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    l = np.array(AX[view], float) * .7 + np.array([-.35, .6, .1]); l /= np.linalg.norm(l); k = np.clip(n @ l, 0, 1) * .8 + .22; im = np.zeros((HH, WW, 3), np.uint8); im[m] = np.clip(np.array(col)[None] * k[:, None], 0, 255); return im, m
