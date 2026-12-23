"""The two kinds of hilt from the owner's films, turned on a lathe: the red saber's (long enough for both hands, a flared steel
   mouth cut on the slant, a steel foot) and the blue ones' (black, a knurled steel collar). y runs up the blade; 0 is the
   middle of the hand that holds it. Colours at the points; alpha: 1 steel, 0 black grip."""
import numpy as np
STEEL, DARK, BLACK, HOLE = (.70, .72, .76, 1), (.30, .31, .34, 1), (.040, .040, .045, 0), (.02, .02, .022, 0)
def ribs(y0, y1, r, n, d, c):   # (a stretch with n grooves round it)
    o = []; p = (y1 - y0) / n
    for i in range(n): a = y0 + i * p; o += [(a, r, c), (a + p * .62, r, c), (a + p * .70, r - d, c), (a + p * .92, r - d, c)]
    return o + [(y1, r, c)]
def lathe(P, n, slant=None, flutes=None):
    """P: (height, radius, colour) from its foot up and back down into its mouth"""
    # every ring twice where it turns sharply or changes colour, so that its edges stay edges
    R = []
    for i, (y, r, c) in enumerate(P):
        R.append((y, r, c))
        if 0 < i < len(P) - 1:
            a, b = np.array([P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]]), np.array([P[i + 1][0] - P[i][0], P[i + 1][1] - P[i][1]]); k = (a @ b) / max(np.linalg.norm(a) * np.linalg.norm(b), 1e-12)
            if k < .80 or P[i + 1][2] != c: R.append((y, r, P[i + 1][2] if P[i + 1][2] != c else c))
    t = np.linspace(0, 2 * np.pi, n + 1); V, N, C, F = [], [], [], []; m = n + 1; y = np.array([q[0] for q in R]); r = np.array([q[1] for q in R])
    for i in range(len(R)):
        a, b = (i - 1 if i and not (y[i - 1] == y[i] and r[i - 1] == r[i]) else i), (i + 1 if i + 1 < len(R) and not (y[i + 1] == y[i] and r[i + 1] == r[i]) else i); dy, dr = y[b] - y[a], r[b] - r[a]; l = max(np.hypot(dy, dr), 1e-9); rr = np.full(m, r[i])
        if flutes and flutes[0] < y[i] < flutes[1]: rr = rr - .0011 * (np.cos(t * flutes[2]) > .45)
        yy = np.full(m, y[i]) + (slant(y[i], t) if slant else 0); V.append(np.stack([rr * np.cos(t), yy, rr * np.sin(t)], 1)); N.append(np.stack([np.cos(t) * dy / l, np.full(m, -dr / l), np.sin(t) * dy / l], 1)); C.append(np.tile(R[i][2], (m, 1)))
    for i in range(len(R) - 1):
        if y[i] == y[i + 1] and r[i] == r[i + 1]: continue
        for j in range(n): a, b, c, d = i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j; F += [[a, d, c], [a, c, b]]
    V, N, C, F = np.concatenate(V), np.concatenate(N), np.concatenate(C), np.array(F); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); F = F[np.linalg.norm(fn, axis=1) > 1e-13]; fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    if (fn * N[F].mean(1)).sum(1).mean() < 0: F = F[:, ::-1]
    return V, N, C, F
def box(c, h, col, turn=0.0, n=0):
    """a little raised plate on its side"""
    x, y, z = h; v = np.array([[-x, -y, -z], [x, -y, -z], [x, y, -z], [-x, y, -z], [-x * .8, -y * .92, z], [x * .8, -y * .92, z], [x * .8, y * .92, z], [-x * .8, y * .92, z]]); f = [[4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]; V, N, C, F = [], [], [], []; ct, st = np.cos(turn), np.sin(turn); M = np.array([[ct, 0, st], [0, 1, 0], [-st, 0, ct]])
    for q in f: p = v[q]; nn = np.cross(p[1] - p[0], p[2] - p[0]); nn /= np.linalg.norm(nn); k = len(V) * 4; V.append((p + c) @ M.T); N.append(np.tile(nn @ M.T, (4, 1))); C.append(np.tile(col, (4, 1))); F += [[k, k + 1, k + 2], [k, k + 2, k + 3]]
    return np.concatenate(V), np.concatenate(N), np.concatenate(C), np.array(F)
def join(*q):
    V, N, C, F, k = [], [], [], [], 0
    for v, n, c, f in q: V.append(v); N.append(n); C.append(c); F.append(f + k); k += len(v)
    return np.concatenate(V), np.concatenate(N), np.concatenate(C), np.concatenate(F)
def red(n=40, fine=True):
    foot = [(-.1650, .0002, DARK), (-.1650, .0105, DARK), (-.1650, .0145, STEEL), (-.1615, .0172, STEEL), (-.1500, .0178, STEEL)] + (ribs(-.1500, -.1290, .0178, 3, .0016, STEEL) if fine else []) + [(-.1260, .0186, STEEL), (-.1190, .0186, STEEL), (-.1175, .0160, STEEL)]
    grip = ribs(-.1170, .0480, .0162, 22, .0008, BLACK) if fine else [(-.1170, .0162, BLACK), (.0480, .0162, BLACK)]; neck = [(.0490, .0180, STEEL), (.0540, .0184, STEEL), (.0550, .0168, DARK), (.0580, .0168, DARK), (.0590, .0182, STEEL), (.0660, .0184, STEEL), (.0760, .0196, STEEL), (.0900, .0222, STEEL), (.1000, .0236, STEEL), (.1010, .0230, STEEL), (.0980, .0208, DARK), (.0800, .0172, HOLE), (.0700, .0002, HOLE)]
    sl = lambda y, t: np.maximum(0, (y - .072) / .029) ** 1.5 * .0125 * np.cos(t - .6); o = [lathe(foot + grip + neck, n, sl)]
    if fine: o += [box([0, .0420, .0172], (.0052, .0150, .0022), STEEL, .6), box([0, .0480, .0196], (.0024, .0028, .0010), (.55, .04, .03, 0), .6), box([0, .0370, .0196], (.0024, .0028, .0010), DARK, .6)]
    return join(*o)
def blue(n=36, fine=True):
    foot = [(-.1220, .0002, DARK), (-.1220, .0120, STEEL), (-.1200, .0150, STEEL), (-.1150, .0158, STEEL), (-.1140, .0150, BLACK), (-.0880, .0150, BLACK), (-.0870, .0164, STEEL), (-.0820, .0164, STEEL), (-.0810, .0154, BLACK)]; grip = ribs(-.0810, .0400, .0156, 14, .0007, BLACK) if fine else [(-.0810, .0156, BLACK), (.0400, .0156, BLACK)]
    neck = [(.0410, .0170, STEEL), (.0450, .0174, STEEL)] + (ribs(.0450, .0720, .0174, 6, .0013, STEEL) if fine else []) + [(.0730, .0162, BLACK), (.0790, .0162, BLACK), (.0800, .0176, STEEL), (.0880, .0172, STEEL), (.0885, .0160, DARK), (.0800, .0140, HOLE), (.0760, .0002, HOLE)]; o = [lathe(foot + grip + neck, n, None, (.0452, .0718, 12) if fine else None)]
    if fine: o += [box([0, .0330, .0160], (.0042, .0105, .0019), STEEL, -.5), box([0, .0350, .0181], (.0020, .0024, .0009), (.05, .25, .60, 0), -.5)]
    return join(*o)
ALL = {'red_0': lambda: red(), 'red_1': lambda: red(12, False), 'blue_0': lambda: blue(), 'blue_1': lambda: blue(12, False)}
if __name__ == '__main__':
    import place, view as VW, cv2; from place import O; VW.start(16, world=.8)
    for x, k in ((-.05, 'red_0'), (.05, 'blue_0')): v, n, c, f = ALL[k](); print(k, len(f)); VW.put(v + [x, 0, 0], f, VW.clay(vcol=True, rough=.32, metal=.6), col=c[:, :3])
    cv2.imwrite(O + 'hilt.jpg', np.hstack([VW.shot((.25, .25, .75), (0, -.03, 0), 24, 460, 560), VW.shot((.1, .45, .2), (0, .05, 0), 24, 460, 560)]), [1, 90])
