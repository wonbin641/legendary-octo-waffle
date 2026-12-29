"""meshoptimizer's simplifier: fewer triangles, the points among those there were."""
import ctypes as C, numpy as np
from meshoptimizer._loader import lib as LIB
FP, UP = C.POINTER(C.c_float), C.POINTER(C.c_uint); LIB.meshopt_simplifyWithAttributes.restype = C.c_size_t; LIB.meshopt_simplifyWithAttributes.argtypes = [UP, UP, C.c_size_t, FP, C.c_size_t, C.c_size_t, FP, C.c_size_t, FP, C.c_size_t, C.POINTER(C.c_ubyte), C.c_size_t, C.c_float, C.c_uint, FP]
def simp(V, F, at, aw, n, opt=0, lock=None, err=.3):
    """V points, F triangles, at what else is to be kept (each with its weight aw), n triangles wanted -> triangles of the same points, how far off (in V's measure)"""
    fp = lambda a: a.ctypes.data_as(FP); up = lambda a: a.ctypes.data_as(UP); I = np.ascontiguousarray(F, np.uint32).ravel().copy(); d = np.zeros(len(I), np.uint32); V = np.ascontiguousarray(V, np.float32).copy(); at = np.ascontiguousarray(at, np.float32).copy(); aw = np.ascontiguousarray(aw, np.float32).copy(); e = C.c_float(0)
    lk = None if lock is None else np.ascontiguousarray(lock, np.uint8).copy().ctypes.data_as(C.POINTER(C.c_ubyte))
    k = LIB.meshopt_simplifyWithAttributes(up(d), up(I), len(I), fp(V), len(V), 12, fp(at), 4 * at.shape[1], fp(aw), at.shape[1], lk, int(n) * 3, err, int(opt), C.byref(e)); return d[:k].reshape(-1, 3).astype(int), float(e.value) * float(np.ptp(V, axis=0).max())
