"""다리: 엉덩이 관절, 허벅지, 무릎, 정강이, 발목, 발, 발바닥, 발가락. 왼쪽 다리만 짓고 오른쪽은 뒤집어 붙여요."""
from parts import *
HIP, KNE, ANK = vec(95, 721, 14), vec(100, 408, 3), vec(117, 74, -25)

# ---------------------------------------------------------------- the thigh ----------------------------------------------------------------
_TH = curves([   # y, its middle, how far in ahead and behind, how far out, behind, ahead, the middle of its depth, how square
    (780, 120, 104, 104, 128, -8, 40, 14, 2.7), (770, 119, 98, 100, 130.5, -16, 50, 14, 2.7), (755, 117, 92, 96, 133, -28, 62, 14, 2.65), (740, 115, 84, 92, 135, -38, 70, 14, 2.6), (720, 113, 74, 88, 138.5, -45, 76.5, 14, 2.55), (700, 111, 66, 82, 142, -50, 81, 15, 2.5), (680, 110, 61, 74, 146, -53.5, 87, 17, 2.45), (672, 109.5, 60, 70, 147, -54, 89, 18, 2.4), (660, 109, 59, 62, 148, -51, 92, 20, 2.4), (640, 108, 58, 48, 149, -47, 95, 23, 2.35), (620, 107, 57, 46, 150, -46, 97, 25, 2.35),
    (600, 106, 56, 46.5, 150.5, -46, 97, 25, 2.35), (580, 104, 54.5, 48, 150, -44, 95.5, 25, 2.35), (560, 102, 52, 50, 148.5, -42, 93, 25, 2.35), (540, 99, 48, 50, 146, -40, 90, 25, 2.35), (520, 95, 44, 47, 143.5, -37, 85.5, 24, 2.35), (505, 92, 41, 41.5, 142, -34.5, 82, 24, 2.4), (480, 93, 45.5, 45.5, 140.5, -31.5, 77.5, 23, 2.5), (460, 94, 49.5, 49.5, 139, -28, 74, 23, 2.5), (440, 95, 53, 53, 138.5, -26, 72, 23, 2.5), (420, 96, 57, 57, 137, -24, 69, 23, 2.5)], 7.0)
def thigh(p):
    x, y, z = xyz(p); c, lf, lb, r, b, f, zc, n = [q(y) for q in _TH]; t = ss(-22, 34, z); return loft(x - c, z - zc, c - (lb + (lf - lb) * t), r - c, zc - b, f - zc, n)
TIF = np.concatenate([flowing([(121, 778), (117, 764), (113.5, 749), (108, 738), (100, 729), (91, 718.5), (84, 706), (80, 692), (76.5, 675), (71, 640), (65.5, 600), (58.5, 560), (52, 536), (45.5, 516), (38, 500), (30, 490)], 3), [(30, 400), (170, 400), (170, 790), (124, 790)]])
TIB = np.concatenate([flowing([(121, 778), (117, 764), (113, 750), (109, 727), (104.5, 706), (98, 689), (86, 670.5), (69, 660), (55, 653.5), (42, 644), (28, 634)], 3), [(28, 400), (170, 400), (170, 790), (124, 790)]])
TSI = np.concatenate([[(-80, 475), (-80, 698)], flowing([(-49, 699), (-43, 727), (-28, 753), (-8, 769), (14, 774.5), (34, 771), (52, 760), (66, 744), (77, 722), (84, 700)], 3), [(118, 696), (118, 441)], soft([(90, 441), (60, 441), (47, 431), (35, 425), (25, 427.5), (14, 436.5), (4, 441.5), (-7, 444.5), (-13, 452), (-20, 465), (-27, 473), (-36, 474.5)], [3, 4, 6, 7, 5, 6, 6, 5, 4, 4, 4, 2])])
ARCH = soft([(69, 380), (69.5, 424), (75.5, 434), (83.5, 447.5), (92, 452), (110, 453), (117.5, 449.5), (125.5, 436.5), (131.5, 431), (132, 380)], [0, 4, 5, 6, 5, 5, 6, 5, 4, 0])
def thigh_edge(p, grow=0.0):
    x, y, z = xyz(p); return both(side_by_side(z, poly(x, y, TIF), poly(x, y, TIB), 24.0) - grow, poly(z, y, TSI) - grow, 3.0)
def side_by_side(z, a, b, w=16.0): t = ss(-w, w, z); return a * t + b * (1 - t)
BARCH = soft([(64, 380), (65.5, 438), (67.5, 465), (74, 475.5), (90, 479), (106, 478.5), (115.5, 473.5), (121.5, 461), (126, 449), (131, 442), (132, 380)], [0, 10, 10, 10, 14, 14, 10, 12, 8, 4, 0])   # the arch behind, over the knee; and the inner edge of the dark cuff that lines it
BARIN = soft([(70, 380), (72, 440), (75, 458), (80, 465.5), (90, 467.5), (102, 467.5), (111, 464), (117, 456), (123, 445), (126, 438), (127, 380)], [0, 10, 9, 7, 10, 10, 8, 10, 8, 4, 0])
def back_arch(p, o=None, grow=0.0): x, y, z = xyz(p); return both(poly(x, y, BARCH if o is None else o) + grow, z + 10 + 0.10 * np.maximum(y - 440, 0))
def arch(p, grow=0.0): x, y, z = xyz(p); return both(poly(x, y, ARCH) + grow, 38 - z)
TPAN = soft([(100, 830), (128, 830), (131, 700), (134.5, 640), (133, 572), (127, 532), (119, 506), (110, 501.5), (92, 501.5), (84, 505), (76, 527), (67, 556), (66, 602), (72, 660), (82, 706)], [8, 10, 20, 30, 30, 20, 10, 6, 6, 8, 16, 20, 30, 30, 20])
TSLOT = np.array([tuple(q) for q in soft([(13, 648.5), (24, 634), (31, 612), (31, 520), (27.5, 503), (10, 488), (-1, 498), (-12, 515), (-16, 540), (-17, 600), (-13.5, 620), (-3, 636)], [2, 14, 14, 20, 5, 2, 6, 14, 24, 24, 14, 12])])
TREC = soft([(91, 487), (108.5, 488.5), (112, 465), (110, 461.5), (91, 461.5), (89.5, 465)], [3, 3, 2, 2, 2, 2])
@part('thigh shell', WHITE, THIGH, (36, 418, -60), (156, 782, 104), h=1.0)
def thigh_shell(p):
    x, y, z = xyz(p); d = thigh(p); fr = ss(20, 45, z); d = d - 2.6 * ss(-1.0, 8.0, -poly(x, y, TPAN)) * fr * ss(745, 640, y) - 1.6 * ss(-0.8, 3.0, -poly(z, y, soft([(-58, 700), (-40, 700), (-26, 640), (-27, 520), (-22, 470), (-58, 470)], 14))) * ss(6, -12, z) * 0
    rec = poly(x, y, TREC); d = d + 3.0 * ss(0.4, 2.6, -rec) * fr * (1 - 0.75 * ss(465.4, 463.6, y))   # (a small sunk plate above the knee, with a lip at its foot)
    e = both(d, thigh_edge(p), 2.6); e = cut(e, arch(p), 2.6); e = cut(e, back_arch(p), 2.2); e = cut(e, both(poly(z, y, TSLOT), 100 - x), 2.4); e = cut(e, both(np.hypot(z - 14.5, y - 720) - 32.8, 100 - x), 1.6); bz = poly(x, y, soft([(80.5, 500.5), (101, 500.5), (103.5, 485.5), (79, 485.5)], 2)); e = cut(e, both(both(bz, z + 14), -(d + 3.0)), 0.8); return both(e, -(d + 6.5), 1.4)
@part('thigh core', METAL, THIGH, (40, 416, -54), (142, 772, 98), h=1.5, dens=0.55)
def thigh_core(p):
    x, y, z = xyz(p); d = thigh(p) + 8.5; e = both(d, thigh_edge(p, 1.0) - 9.0 * ss(500, 560, y) * ss(720, 690, y), 4.0); e = cut(e, arch(p, 4.6), 2.0); e = cut(e, back_arch(p, None, -3.0), 2.0); e = cut(e, both(rod(p, (40, 408, 3), (160, 408, 3), 34), z + 60 * 0 - 60), 2.0); e = cut(e, drum(p, (60, 721, 14), (170, 721, 14), 53), 3.0)
    e = cut(e, both(rod(p, (40, 700, 22), (64, 560, 20), 13), x - 90), 3.0); e = cut(e, both(rod(p, (30, 660, -4), (52, 520, 2), 11), x - 90), 3.0)   # (hollows for the pistons at its inner side)
    e = cut(e, both(both(poly(z, y, TSLOT) - 3, z - 13), 119 - x), 1.5); return both(e, 419.0 - y, 1.5)
@part('thigh cuff', METAL, THIGH, (60, 424, -62), (136, 484, -6), h=0.8)
def thigh_cuff(p):   # the dark lining of the arch behind the knee
    x, y, z = xyz(p); d = thigh(p) + 2.6; e = both(both(d, back_arch(p, None, 0.6), 1.2), -poly(x, y, BARIN), 1.6); e = both(e, -(d + 13), 1.2); return cut(e, both(np.abs(poly(x, y, BARIN) - 4.2) - 0.8, -(d + 1.0)), 0.5)
@part('thigh works', METAL, THIGH, (112, 482, -22), (150, 656, 36), h=0.7, dens=0.9)
def thigh_works(p):   # what is seen through the slot in the thigh's outer side: a bent plate, a cylinder beside it
    x, y, z = xyz(p); sk = thigh(p) + 5.2; o = np.concatenate([flowing([(9, 650), (4, 634), (4, 616), (9, 596), (10.5, 560), (8, 530), (8, 510), (10, 486)], 3), [(36, 486), (36, 650)]]); e = both(both(poly(z, y, o), sk, 1.8), -(sk + 6), 1.0)
    for a in ([(5, 640), (13, 618), (33, 606)], [(8, 521), (13, 527), (33, 537)]): e = cut(e, both(line(z, y, np.array(a)) - 0.8, -(sk + 1.3)), 0.4)
    e = join(e, both(np.hypot(z - 21, y - 627) - 4.2, sk - 1.0, 0.6), 0.6); e = cut(e, both(np.hypot(z - 21, y - 627) - 2.0, -(sk + 0.6)), 0.4); X = 128.0
    c = turned(p, (X, 614, -6), (X, 500, -5), [(0, 3.4), (3, 5.4), (8, 5.4), (8.5, 4.6), (52, 4.6), (52.5, 6.4), (55, 6.4), (55.5, 3.8), (86, 3.8), (86.5, 2.4), (97, 2.4), (97.5, 4.6), (103, 4.6), (104, 2), (114, 2)], 0.4); return np.minimum(both(e, thigh(p) + 5.0), c)
@part('hip disc', METAL, THIGH, (124, 684, -22), (148, 758, 50), h=0.6)
def hip_disc(p):
    n = unit((1, 0.05, 0.02)); c = vec(139.6, 720, 14.5); return turned(p, c - n * 14, c + n * 6, [(0, 31), (12.2, 31.6), (14.0, 30.6), (15.6, 24.6), (15.2, 23.6), (13.4, 23.4), (13.4, 22.0), (15.8, 21.6), (16.6, 20.6), (16.6, 17.2), (15.8, 16.4), (13.8, 16.2), (13.8, 14.0), (15.4, 13.6), (16.0, 12.6), (15.8, 11.6), (14.8, 11.2), (14.6, 0)], 0.35)
@part('hip drum', METAL, THIGH, (74, 660, -48), (124, 782, 76), h=0.9)
def hip_drum(p):   # between the hip and the thigh: a stepped wheel
    d = turned(p, (76, 721, 14), (122, 721, 14), [(0, 40), (2, 44), (8, 45), (9.5, 54.5), (12.5, 56), (22.5, 56), (24, 54.5), (24.6, 51.5), (29.5, 51.5), (30.6, 47.5), (38, 46.5), (44, 40), (46, 38)], 0.6); h, s, l = along(p, vec(76, 721, 14), vec(122, 721, 14))
    for a in (11.6, 18.0): d = cut(d, np.hypot(h - a, s - 56) - 0.9, 0.4)
    return d
@part('hip joint', METAL, PELVIS, (44, 676, -36), (84, 766, 62), h=0.9)
def hip_joint(p):   # the hip's own half of it, and the plate it is bolted to
    d = turned(p, (52, 721, 14), (80, 721, 14), [(0, 30), (12, 30), (14, 37), (22, 39.5), (26, 39.5), (28, 36)], 0.8); x, y, z = xyz(p)
    for i in range(6): a = math.pi * (i + 0.5) / 3; q = vec(66, 721 + 32 * math.sin(a), 14 + 32 * math.cos(a)); d = join(d, drum(p, q, q + (5.5, 0, 0), 3.6, 0.8), 0.6)
    return d

# ---------------------------------------------------------------- the pistons between hip and thigh ----------------------------------------------------------------
def ends(p, a, b, ra, rb): return np.minimum(ball(p, a, ra), ball(p, b, rb))
def ram(name, a, b, prof, bones, parts_at, mat=METAL, r=16, h=0.6, eye=None):
    """a piston from a to b: its outline all along it; what is below parts_at stays with a's bone"""
    a, b = vec(*a), vec(*b); lo = np.minimum(a, b) - r; hi = np.maximum(a, b) + r; l = float(np.linalg.norm(b - a))
    def f(p):
        d = turned(p, a, b, prof, 0.35)
        for at, ax, rr, w, hole in (eye or []):
            c = a if at == 0 else b; q = into(p, frame(c, z=ax, y=b - a)); s = np.hypot(q[:, 0], q[:, 1]); e = both(s - rr, np.abs(q[:, 2]) - w, 1.0); d = join(d, e, 1.0); d = cut(d, both(s - hole, w - 1.6 - np.abs(q[:, 2])), 0.5)
        return d
    part(name, mat, ('piston', a, bones[0], b, bones[1], parts_at), lo, hi, h=h)(f)
ram('hip ram 1', (58, 752, 30), (86, 697, 36), [(-4, 5), (-3, 7.2), (40, 7.2), (40.6, 8.4), (45, 8.4), (45.6, 4.6), (62, 4.6), (64, 4)], (PELVIS, THIGH), 45.3, eye=[(1, (0, 0.2, 1), 6.5, 4, 2.6)])
ram('hip ram 2', (44, 726, 24), (74, 672, 30), [(-6, 5), (-5, 8.6), (6, 8.6), (6.6, 9.8), (11, 9.8), (11.6, 8.8), (22, 8.8), (23, 6.4), (57, 6.4), (59, 6.4), (62, 4)], (PELVIS, THIGH), 22.5, eye=[(1, (0, 0.2, 1), 7.5, 5, 2.8)])
ram('thigh ram 1', (31, 694, 26), (66, 566, 30), [(-3, 1.2), (4, 1.6), (22, 3.4), (37, 4.4), (37.5, 8.6), (40, 9.4), (44, 9.4), (44.6, 8.8), (98, 8.8), (98.6, 9.6), (102, 9.6), (102.6, 6), (122, 5.6), (131, 4)], (PELVIS, THIGH), 37.2)
ram('thigh ram 2', (25, 662, 0), (54, 512, 6), [(-4, 3), (-2, 5.8), (6, 6.4), (18, 6.4), (18.6, 7.6), (22, 8.8), (96, 8.8), (96.6, 9.8), (103, 9.8), (103.6, 3.6), (153, 3.6)], (PELVIS, THIGH), 103.3, r=18, eye=[(0, (0, 0, 1), 7, 5, 2.6), (1, (0, 0, 1), 6, 4, 2.4)])

# ---------------------------------------------------------------- the knee ----------------------------------------------------------------
def wheel(p, a, b, r, k=1.0):
    """a joint's wheel seen from outside: rim, groove, ring, groove, boss (a: its inner side's middle, b: its outer)"""
    l = float(np.linalg.norm(vec(*b) - vec(*a))); return turned(p, a, b, [(0, r - 1), (1, r), (l - 4.0 * k, r), (l - 2.0 * k, r - 1.6 * k), (l - 1.0 * k, r * 0.80), (l - 1.6 * k, r * 0.765), (l - 2.6 * k, r * 0.755), (l - 2.6 * k, r * 0.715), (l - 0.6 * k, r * 0.70), (l, r * 0.665), (l, r * 0.545), (l - 0.8 * k, r * 0.52), (l - 2.8 * k, r * 0.51), (l - 2.8 * k, r * 0.43), (l - 1.0 * k, r * 0.415), (l - 0.6 * k, r * 0.38), (l - 0.6 * k, r * 0.335), (l - 1.8 * k, r * 0.32), (l - 1.8 * k, 0)], 0.3 * k)
@part('knee wheels', METAL, SHIN, (54, 374, -32), (144, 442, 38), h=0.7)
def knee_wheels(p): return np.minimum(wheel(p, (73, 408, 3), (57.5, 408, 3), 29.5), wheel(p, (126, 408, 3), (141.5, 408, 3), 29.5))
@part('knee axle', METAL, KNEE, (70, 380, -26), (130, 436, 32), h=0.8)
def knee_axle(p):
    d = turned(p, (71, 408, 3), (129, 408, 3), [(0, 22), (6, 22), (7, 19), (12, 19), (13, 24), (19, 25), (21, 20), (23, 20), (24, 26), (34, 26), (35, 20), (37, 20), (39, 25), (45, 24), (46, 19), (51, 19), (52, 22), (58, 22)], 0.6); return d
@part('knee links', METAL, THIGH, (60, 380, -36), (138, 470, 66), h=0.8)
def knee_links(p):   # from the thigh down round the joint: a plate at each side, the struts that carry the cap, a bent bar behind
    x, y, z = xyz(p); o = poly(z, y, soft([(-4, 468), (28, 470), (46, 452), (61, 443), (68, 437), (52, 420), (40, 411), (33, 404), (30, 400), (24, 414), (14, 430), (-2, 436), (-14, 431), (-12, 440)], [4, 2, 4, 3, 3, 3, 5, 5, 3, 8, 8, 10, 4, 4])); d = 1e9
    for c, w in ((68.5, 3.2), (130.5, 3.2)): d = np.minimum(d, both(o, np.abs(x - c) - w, 1.4))
    for c, s in ((68.5, -1), (130.5, 1)):
        for a, b in ((36.5, 415), (54, 432)): r = np.hypot(z - a, y - b); d = join(d, both(both(r - 3.6, 1.7 - r), np.abs(x - c - s * 3.4) - 1.4, 0.5), 0.5)
    for c in (66.5, 132.5): d = np.minimum(d, tube(p, flowing([(c, 462, -16), (c, 440, -24.5), (c, 420, -28.5), (c, 402, -27.5), (c, 392, -32)], 3), 2.6))
    return join(d, both(both(np.abs(x - 99.5) - 22, np.abs(z - 40) - 11, 2), np.abs(y - 446) - 9, 2), 1.0)
@part('knee liner', METAL, THIGH, (62, 420, 30), (140, 462, 78), h=0.7)
def knee_liner(p):   # the dark band that follows the arch over the kneecap
    x, y, z = xyz(p); a = poly(x, y, ARCH); d = both(np.abs(a + 1.8) - 3.6, thigh(p) + 2.2, 1.6); d = both(d, 34 - z, 1.0); return both(both(d, 426.0 - y, 1.5), thigh_edge(p, -2.0), 1.0)
@part('knee pegs', STEEL, THIGH, (84, 428, 40), (118, 452, 62), h=0.7, lod=1)
def knee_pegs(p): return np.minimum(np.minimum(drum(p, (90.5, 452, 52), (90.5, 428, 56), 3.0, 0.8), drum(p, (112, 452, 52), (112, 428, 56), 3.0, 0.8)), box(p, (5.5, 7, 3), 1.2, (101, 441, 54)))
KCAP = soft([(88, 437), (117, 437), (123, 427), (128, 415), (130.5, 402), (130.5, 380), (124, 363), (118.5, 355), (95, 354.5), (87, 368), (77, 388), (75.5, 405), (83, 422)], [5, 5, 8, 10, 10, 10, 8, 4, 4, 8, 10, 10, 8])
def kcap(p):
    x, y, z = xyz(p); f = 71.5 - 0.0009 * np.maximum(y - 402, 0) ** 2 * 4 - 0.0016 * np.maximum(402 - y, 0) ** 2 * 4.6; u = np.abs(x - 102.5); return (z - (f - 0.0125 * u ** 2 - 0.9 * np.maximum(u - 15, 0) * 0.55)) * 0.86
@part('kneecap', WHITE, KNEE, (72, 350, 32), (134, 441, 76), h=0.8)
def kneecap(p):
    x, y, z = xyz(p); s = kcap(p); n1 = poly(x, y, soft([(94, 442), (111, 442), (108.5, 427), (106.5, 424.5), (99, 424.5), (96.5, 427)], 2)); n2 = poly(x, y, soft([(102, 350), (116, 350), (113, 365), (111, 367), (104, 367), (103, 365)], 2)); s = s + 1.2 * ss(0.2, 1.6, -n1) + 1.2 * ss(0.2, 1.6, -n2)
    e = both(poly(x, y, KCAP), s, 3.0); sd = poly(z, y, soft([(80, 460), (56, 434), (47, 414), (39.5, 403), (36, 383), (45, 356), (52, 348), (80, 340)], [0, 4, 6, 6, 8, 5, 3, 0])); e = both(e, sd, 2.0); return both(e, -(s + 7), 1.4)
@part('knee pad', DARK, KNEE, (78, 354, 24), (128, 432, 66), h=1.4, dens=0.4)
def knee_pad(p): x, y, z = xyz(p); return both(both(poly(x, y, KCAP) + 6, kcap(p) + 6, 2), 27 - z, 2)

# ---------------------------------------------------------------- the shin ----------------------------------------------------------------
_SH = curves([   # y, in, out, behind, ahead, the middle of its depth, how square ahead and behind
    (392, 65, 138, -34, 18, -6, 2.6, 2.3), (384, 64, 139.5, -37, 21, -7, 2.6, 2.3), (375, 62.5, 142, -42, 24.5, -8, 2.6, 2.3), (360, 61.2, 146, -52, 28.5, -10, 2.6, 2.3), (350, 60.8, 148.2, -57, 31, -12, 2.6, 2.3), (330, 60, 152.4, -65, 35, -14, 2.6, 2.25), (305, 59, 155.4, -71, 36.8, -16, 2.6, 2.2), (280, 60, 155.2, -73, 34.5, -17, 2.6, 2.2), (255, 66.5, 151.5, -67, 30.5, -16, 2.6, 2.2), (230, 77, 146.8, -54, 26, -13, 2.6, 2.25), (205, 84, 143.6, -41, 22, -9, 2.6, 2.4),
    (180, 87, 142.6, -35.5, 19, -8, 2.6, 2.6), (160, 88, 142.6, -34.5, 17.6, -8, 2.6, 2.7), (145, 88.4, 143, -34.5, 17.8, -8, 2.6, 2.7), (132, 88, 145, -35, 19.5, -8, 2.6, 2.7), (118, 86.5, 147.4, -35.5, 21, -8, 2.6, 2.7), (106, 87, 146.4, -35, 21.5, -8, 2.6, 2.7), (92, 90, 143, -33, 20, -8, 2.6, 2.7), (80, 92, 141, -32, 18, -8, 2.6, 2.7)], 6.0)
def shin(p): x, y, z = xyz(p); a, b, bk, f, zc, n, m = [q(y) for q in _SH]; c = (a + b) / 2; return loft(x - c, z - zc, c - a, b - c, zc - bk, f - zc, n, m)
CALF = np.concatenate([flowing([(-8, 392), (-9, 372), (-13.5, 350), (-17.5, 338), (-10, 325), (-4.5, 311), (-3, 297), (-4, 280), (-8, 262), (-14, 246), (-25, 229), (-41, 217)], 3), [(-60, 211), (-110, 211), (-110, 400), (-8, 400)]])
SVF = soft([(75, 402), (75, 376), (84, 353), (91, 338), (95, 324), (98.5, 309.5), (121.5, 310.5), (124.5, 326), (127.5, 350), (132, 384), (132, 402)], [0, 4, 6, 6, 5, 3, 3, 5, 6, 4, 0])
SVB = soft([(72, 402), (73, 376), (76, 363), (84, 353.5), (95, 350), (110, 350), (121, 354.5), (128, 364.5), (133, 383), (133, 402)], [0, 4, 8, 8, 8, 8, 8, 8, 4, 0])
STOP = soft([(-120, 330), (-66, 347), (-50, 354), (-31, 374), (-21, 378.5), (-8, 377), (8, 371), (17, 369.5), (24.5, 365), (38, 336), (46, 300), (80, 300), (80, 60), (-120, 60)], [0, 4, 6, 6, 5, 6, 5, 4, 5, 8, 0, 0, 0, 0])
SBAK = soft([(97, 60), (96.5, 100), (96, 150), (93.5, 190), (90, 215), (86.5, 236), (87.5, 250), (94, 261.5), (104, 265.5), (114, 265), (126, 259), (133, 247), (137, 230), (136.5, 200), (134.5, 150), (134.5, 100), (136, 60)], [0, 8, 20, 20, 16, 12, 10, 10, 10, 10, 10, 12, 16, 20, 20, 8, 0])
SBOT = soft([(-120, 108), (-33, 104), (-29, 100.5), (-21, 99), (-10, 93), (-3, 90.3), (4, 92), (17, 103), (24, 112), (60, 124), (60, 420), (-120, 420)], [0, 2, 3, 5, 5, 5, 6, 6, 4, 0, 0, 0])
SARF = soft([(100, 60), (100.5, 101), (108.5, 113.5), (116, 116), (132, 115.8), (136, 113), (142, 104), (142, 60)], [0, 4, 5, 4, 4, 5, 4, 0])
def shin_edge(p, g=0.0):
    x, y, z = xyz(p); e = both(both(-poly(x, y, SVF), 6 - z) * 0 + poly(z, y, STOP) - g, poly(z, y, SBOT) - g, 2.0); e = cut(e, both(poly(x, y, SVF) + g, 4 - z), 2.0); e = cut(e, both(poly(x, y, SVB) + g, z + 14), 2.0); e = cut(e, both(poly(x, y, SBAK) + g, z + 18), 2.0); return cut(e, both(poly(x, y, SARF) + g, -4 - z), 2.0)
@part('shin shell', WHITE, SHIN, (56, 86, -78), (160, 390, 42), h=1.0)
def shin_shell(p):
    x, y, z = xyz(p); d = shin(p); d = d - 1.5 * ss(-0.6, 1.2, -poly(z, y, CALF)) - 1.8 * ss(-0.5, 1.8, -poly(x, y, soft([(111.5, 119), (112.5, 136), (114.5, 138), (125, 138), (126.5, 136), (129.5, 119)], [1, 2, 2, 2, 2, 1]))) * ss(0, 10, z)
    e = both(d, shin_edge(p), 2.4); s = poly(z, y, soft([(-11, 296.5), (-3, 300.5), (-7.5, 259), (-15.5, 264)], 1.5)); e = cut(e, both(both(s, 110 - x), -(d + 4.0)), 0.9)
    r = poly(x, y, soft([(100, 287.5), (112, 287.5), (113.5, 275), (99.5, 275)], 1.5)); e = join(e, both(both(np.abs(r) - 0.7, d - 0.6), z + 20), 0.4) if False else e; return both(e, -(d + 6.5), 1.3)
@part('shin core', METAL, SHIN, (62, 96, -68), (150, 384, 34), h=1.5, dens=0.5)
def shin_core(p):
    x, y, z = xyz(p); d = shin(p) + 8.0; e = both(d, y - 366, 3); e = cut(e, both(poly(x, y, SVB) - 2, z + 22), 2) ; e = cut(e, drum(p, (50, 408, 3), (150, 408, 3), 33), 2); e = cut(e, both(both(np.abs(x - 111) - 19, z + 12), y - 262), 3); e = cut(e, both(poly(x, y, SARF) + 4, -40 - z), 2); return both(e, 100 - y, 2)
@part('shin frame', METAL, SHIN, (78, 98, -64), (144, 272, -14), h=0.8)
def shin_frame(p):   # behind, the dark frame round the opening the calf's cylinder stands in
    x, y, z = xyz(p); d = shin(p); s = -34.5 - 0.16 * np.maximum(y - 175, 0) - 6.5 * ss(215, 120, y) * ss(100, 130, y) ; o = poly(x, y, SBAK); i = poly(x, y, soft([(99, 130), (97.5, 150), (95, 190), (93, 222), (93.5, 238), (97, 247), (104, 250.5), (115, 250.5), (122, 247), (126, 236), (127, 215), (129, 180), (131.5, 150), (131, 130), (126, 125), (104, 125)], [4, 12, 12, 10, 8, 6, 6, 6, 6, 8, 10, 12, 12, 4, 5, 5]))
    b = z - np.minimum(s, -30); e = both(both(o - 4, -(z - s)), z + 18, 1.6); e = cut(e, i, 1.8); e = both(e, both(d + 3.0, 1e-3 * d) * 0 + (-(z - (s - 2.5 * ss(3, 0, np.abs(i))))), 1.0); return both(e, 104 + 6 * ss(114, 104, np.abs(x - 115) + 92) * 0 - y, 2)
SBIN = soft([(97, 196), (95.5, 215), (94.5, 236), (97.5, 249), (105, 255.5), (114, 255), (122.5, 249), (127, 238), (128, 215), (128, 196)], [0, 10, 10, 8, 8, 8, 8, 10, 10, 0])
@part('calf cuff', METAL, SHIN, (82, 200, -78), (140, 270, -30), h=0.8)
def calf_cuff(p):   # the arch over the calf's cylinder
    x, y, z = xyz(p); d = shin(p) + 2.4; e = both(both(d, poly(x, y, SBAK) + 0.7, 1.2), -poly(x, y, SBIN), 1.8); e = both(both(e, -(d + 15), 1.2), 208 - y + 0.5 * (z + 60), 1.2); return cut(e, both(np.abs(poly(x, y, SBIN) - 3.6) - 0.8, -(d + 1.0)), 0.5)
@part('shin back', DARK, SHIN, (90, 118, -40), (136, 256, -8), h=1.4, dens=0.4)
def shin_back(p): x, y, z = xyz(p); return both(both(np.abs(x - 112) - 21, np.abs(y - 187) - 66, 3), np.abs(z + 21) - 5 - 0.6 * np.cos(x * 2 * math.pi / 7), 2)
@part('knee cup', METAL, SHIN, (70, 300, -12), (138, 388, 52), h=0.7)
def knee_cup(p):   # the bracket under the kneecap
    x, y, z = xyz(p); f = 34.5 + 0.27 * (y - 306) - 0.0052 * np.maximum(np.abs(x - 108) - 12, 0) ** 2 * 4 - 0.004 * np.maximum(y - 345, 0) ** 2 * 6; s = (z - f) * 0.93; u = soft([(76, 402), (77.5, 377), (81.5, 371), (93, 352.5), (117.5, 353.5), (126.5, 372), (129.5, 385), (130, 402)], [0, 4, 6, 6, 6, 6, 4, 0]); t = poly(x, y, u)
    e = both(s - 1.4 * (1 - ss(2.0, 3.2, t)), poly(x, y, SVF) + 1.0, 1.4); e = cut(e, t, 1.6); e = both(e, -(s + 9 + 12 * ss(12, 18, np.abs(x - 108))), 1.0); r = poly(x, y, soft([(102, 316), (118.5, 316), (117.5, 312.5), (102.5, 312.5)], 1)); return cut(e, both(r, -(s + 3)), 0.5)
@part('knee cup behind', METAL, SHIN, (68, 344, -64), (138, 388, -14), h=0.8)
def knee_cup_behind(p):
    x, y, z = xyz(p); d = shin(p) + 1.8; e = both(d, poly(x, y, SVB) + 0.8, 1.2); u = soft([(80, 404), (83, 378), (88, 367), (97, 362), (109, 362), (119, 367), (125, 379), (128, 404)], [0, 6, 6, 6, 6, 6, 6, 0]); e = cut(e, poly(x, y, u), 1.6); e = both(e, z + 16, 1.0); e = both(e, -(d + 8), 1.0); return e
@part('knee tendons', STEEL, ('piston', vec(95, 440, -30), THIGH, vec(102, 352, -36), SHIN, 34.0), (70, 344, -56), (124, 470, -2), h=0.7)
def knee_tendons(p):   # behind the knee: flat bars above, two bright rods below, the block between them
    a = np.minimum(drum(p, (84, 398, -31), (86.5, 350, -40), 2.9, 0.6), drum(p, (117, 400, -31), (118, 352, -40), 2.9, 0.6))
    for c in (77.6, 112.2): q = into(p, frame((c + 1.0, 445, -33), y=(-0.05, 1, -0.22), z=(0, 0.22, 1))); a = np.minimum(a, both(both(np.abs(q[:, 0]) - 2.8, np.abs(q[:, 1]) - 19, 1.0), np.abs(q[:, 2]) - 2.4, 1.0))
    q = into(p, frame((95.5, 447, -33), y=(0, 1, -0.22), z=(0, 0.22, 1))); a = np.minimum(a, both(both(np.abs(q[:, 0]) - 7.8, np.abs(q[:, 1] - 10.5) - 6.0, 1.2), np.abs(q[:, 2]) - 3.4, 1.2)); w = 5.4 + 0.10 * q[:, 1]
    return np.minimum(a, both(both(np.abs(q[:, 0]) - w, np.abs(q[:, 1] + 6) - 11, 1.0), np.abs(q[:, 2] - 0.4) - 2.2 - 0.7 * np.cos(q[:, 1] * 2 * math.pi / 4.2), 0.8))
@part('knee block', METAL, SHIN, (86, 346, -54), (120, 394, -18), h=0.7)
def knee_block(p): x, y, z = xyz(p); d = both(both(np.abs(x - 101.5) - (6.0 + 5.0 * ss(386, 376, y)), np.abs(y - 368) - 21, 1.5), np.abs(z + 34) - 9 - 1.0 * ss(380, 376, y), 1.5); return cut(d, both(np.abs(y - 386) - 0.8, -40 - z), 0.4)
ram('calf ram', (109, 256, -55), (113.5, 87, -62), [(0, 8), (1, 12.4), (11, 12.8), (12, 12.2), (12.6, 10.6), (62, 10.6), (62.6, 12), (70, 12), (74, 9), (78, 8.6), (78.6, 5.0), (150, 5.0), (150.6, 6.2), (156, 6.2), (158, 7), (169, 7)], (SHIN, FOOT), 78.3, r=18, eye=[(1, (1, 0, 0), 9.2, 9, 0.1)])

# ---------------------------------------------------------------- the ankle and the foot ----------------------------------------------------------------
@part('ankle wheels', METAL, SHIN, (82, 48, -52), (154, 100, 2), h=0.6)
def ankle_wheels(p): return np.minimum(wheel(p, (97, 74, -25), (84.5, 74, -25), 21.5, 0.85), wheel(p, (138, 74, -25), (150.5, 74, -25), 21.5, 0.85))
@part('ankle axle', METAL, SHIN, (94, 48, -50), (142, 118, 6), h=0.7)
def ankle_axle(p):
    d = turned(p, (96, 74, -25), (140, 74, -25), [(0, 17), (6, 17), (6.6, 19.5), (11, 19.5), (11.6, 16), (14, 16), (14.6, 21), (20, 21.5), (21, 17), (23, 17), (24, 21.5), (29.4, 21), (30, 16), (32.4, 16), (33, 19.5), (37.4, 19.5), (38, 17), (44, 17)], 0.5); x, y, z = xyz(p)
    for c, w in ((113.5, 2.6), (122.5, 3.6), (131, 2.6)): d = join(d, both(both(np.abs(x - c) - w, np.abs(y - 96) - 20, 0.8), np.abs(z + 12) - 9, 1.5), 1.0)
    return d
@part('ankle rings', METAL, FOOT, (92, 66, -10), (146, 120, 24), h=0.6)
def ankle_rings(p):   # ahead of the ankle: rims of the wheels it turns on, side by side
    x, y, z = xyz(p); r = np.hypot(y - 74, z + 25); a = np.degrees(np.arctan2(y - 74, z + 25)); u = np.abs(x - 119); e = np.stack([np.maximum(np.abs(u - c) - w, r - q) for c, w, q in ((4.6, 3.6, 43.5), (11.2, 1.8, 39.5), (16.2, 2.4, 42.0), (21.0, 1.6, 37.0))]).min(0)
    e = join(e, both(u - 22, r - 33.5), 0.8); return both(both(e, 28 - r, 0.6), (np.abs(a - 36) - 42) * r * math.pi / 180, 1.0)
FSIDE = soft([(-66, 93), (-47, 93), (-41, 99), (-25, 100), (0, 93), (8, 72), (5, 52), (28, 31), (30, 20), (21, 9.5), (2, 17), (-14, 12), (-26, 15), (-31, 30), (-44, 37), (-51, 60), (-57, 72), (-66, 75.5)], [8.5, 4, 4, 12, 12, 8, 5, 4, 5, 4, 8, 6, 5, 5, 6, 6, 5, 8.5])
@part('foot plates', METAL, FOOT, (88, 4, -76), (152, 104, 34), h=0.8)
def foot_plates(p):   # the frame at each side, from the heel's link to the ball
    x, y, z = xyz(p); o = poly(z, y, FSIDE); a = 2.6 * ss(-10, 30, z); d = both(o, np.abs(np.abs(x - 119) - 19.5 - a) - 3.0, 1.2); d = cut(d, both(np.abs(o + 4.5) - 0.6, -(np.abs(np.abs(x - 119) - 19.5 - a) - 1.9)), 0.3)
    for s in (-1, 1): d = join(d, wheel(p, (119 + s * 16, 34.5, -12.5), (119 + s * 26.8, 34.5, -12.5), 16.2, 0.7), 0.6); d = join(d, turned(p, (119 + s * 16, 84, -63), (119 + s * 25, 84, -63), [(0, 8), (6.6, 8.2), (7.8, 7), (7.8, 4.6), (6.6, 4.2), (6.6, 2.8), (8.4, 2.4), (8.8, 0)], 0.3), 0.5)
    return d
@part('foot core', DARK, FOOT, (92, 5, -66), (148, 60, 78), h=1.4, dens=0.5)
def foot_core(p):
    x, y, z = xyz(p); w = 17 + 3 * ss(0, 60, z); t = 46 - 22 * ss(10, 70, z) - 6 * ss(-30, -60, z); d = both(both(np.abs(x - 119 - 5 * ss(10, 70, z)) - w, np.abs(z - 6) - 70, 4), both(y - t, 8 - y, 2), 3); return d
def bow(p, zz, xc, half, base, top, n):   # an arched body along z, its middle, half its width, its foot and its ridge all following z
    x, y, z = xyz(p); c, w, b, t = xc(z), half(z), base(z), top(z); return loft(x - c, y - b, w, w, 40 * np.ones_like(z), np.maximum(t - b, 2), n)
_IN = [Curve(q, 5) for q in ([(8, 122), (25, 122.5), (50, 125), (75, 128.5), (90, 130)], [(0, 24), (12, 26), (26, 27), (50, 30), (72, 34.5), (90, 36)], [(0, 22), (30, 21), (60, 16), (90, 12)], [(0, 88), (18, 88), (28, 85.5), (40, 77.5), (56, 66), (72, 54), (90, 41)])]
ISIDE = soft([(-2, 50), (0.5, 58), (6, 67), (17, 76), (22, 96), (36, 90), (74, 54), (73.5, 48), (66, 43), (57, 34), (48, 32), (30, 33), (15, 40), (3, 46.5)], [3, 4, 6, 4, 5, 6, 4, 3, 5, 5, 6, 8, 8, 4])
def instep(p): return bow(p, None, *_IN, 2.5)
@part('instep', WHITE, FOOT, (88, 26, -4), (168, 96, 78), h=0.8)
def instep_(p):
    x, y, z = xyz(p); d = instep(p); n = both(np.abs(x - 124.5) - 9, np.abs((z - 31) * 0.55 - (y - 84.5) * 0.83) - 1.6, 1); d = d + 0.0; e = both(d, poly(z, y, ISIDE), 2.4); e = cut(e, both(both(np.abs(x - 124.5) - 9.5, np.abs(z - 31.5) - 1.8, 1.0), -(d + 1.3)), 0.5); return both(e, -(d + 6), 1.3)
_FF = [Curve(q, 4) for q in ([(14, 124), (40, 127), (60, 130), (75, 132.5)], [(10, 26), (28, 33), (45, 36.5), (62, 39.5), (78, 41)], [(10, 14), (80, 12)], [(10, 46), (30, 46), (50, 42), (66, 33.5), (76, 28), (84, 25)])]
def fore(p): return bow(p, None, *_FF, 2.7)
FSI = soft([(20, 16), (28, 30), (34, 60), (74, 40), (79, 28), (76, 21), (63, 9.5), (57, 1.5), (40, 0.8), (25, 5)], [3, 4, 0, 0, 3, 4, 3, 3, 3, 4])
@part('forefoot', WHITE, FOOT, (84, 0, 16), (178, 50, 82), h=0.8)
def forefoot(p):   # the ball of the foot, with the two gaps along its back that steel strips show in
    x, y, z = xyz(p); d = fore(p); e = both(d, poly(z, y, FSI), 2.4)
    for a, w in ((116.8, 6.4), (142.6, 6.2)): e = cut(e, both(np.abs(x - a - (z - 60) * 0.10) - w, 24 - y), 1.6)
    return both(both(e, -(d + 7), 1.2), 2.2 - y, 1.0)
@part('foot strips', STEEL, FOOT, (104, 22, 26), (156, 50, 88), h=0.6)
def foot_strips(p):
    x, y, z = xyz(p); d = fore(p) + 3.4; e = 1e9
    for a, w in ((116.8, 5.2), (142.6, 5.0)): u = x - a - (z - 60) * 0.10; e = np.minimum(e, both(both(both(np.abs(u) - w, d + 0.5 * np.cos(u * 2 * math.pi / 3.4), 0.8), -(d + 5)), np.abs(z - 56) - 28, 0.8))
    return e
_HL = curves([(0, 26, -66, 6), (8, 31.0, -73, 0), (20, 32.5, -75, 0), (30, 32, -75, 0), (42, 28.5, -72.5, 0), (52, 25, -69, 0), (62, 22, -64, 0), (72, 20, -58, 0)], 4.0)
HSI = soft([(-90, 70), (-62, 62), (-58, 59.5), (-52, 53), (-46, 38.5), (-39, 33.5), (-30, 30.5), (-25, 23), (-21.5, 14), (-25.5, 4.5), (-34, 2.4), (-60, 2.4), (-90, 2.4)], [0, 3, 3, 5, 5, 5, 4, 4, 3, 3, 3, 0, 0])
@part('heel', WHITE, FOOT, (82, 3, -80), (154, 66, -18), h=0.8)
def heel(p):
    x, y, z = xyz(p); w, bk, _ = [q(y) for q in _HL]; c = 118.0; d = loft(x - c, z + 30, w, w, -30 - bk, 60 * np.ones_like(y), 2.9, 2.9); e = both(both(d, poly(z, y, HSI), 3.0), 2.4 - y, 3.6); e = cut(e, both(both(np.abs(x - 114.5) - (8.5 + 0.35 * np.maximum(y - 51, 0)), 51.5 - y), z + 50), 1.8)
    e = cut(e, both(poly(x, y, soft([(101, 0), (102, 14), (105, 16.5), (120, 16.5), (123, 14), (126, 0)], [0, 2, 2, 2, 2, 0])), z + 50), 1.4); return both(e, -(d + 7), 1.3)
@part('heel core', METAL, FOOT, (90, 4, -72), (146, 72, -24), h=1.1, dens=0.6)
def heel_core(p):
    x, y, z = xyz(p); w, bk, _ = [q(y) for q in _HL]; d = loft(x - 118, z + 30, w, w, -30 - bk, 60 * np.ones_like(y), 2.9, 2.9) + 5.5; e = both(both(d, y - 56 - 0.35 * (z + 60) * 0, 3), 6 - y, 2); return both(both(e, z + 28, 2), poly(z, y, HSI) - 7, 2)

# ---------------------------------------------------------------- the toes ----------------------------------------------------------------
TOES = [(112.0, 15.2, 28.0, 80, 141.5), (138.0, 11.0, 27.0, 82, 137), (154.0, 8.0, 25.5, 81, 130), (164.6, 6.6, 23.0, 79, 121.5), (171.6, 5.4, 20.5, 76, 111)]   # each: its middle, half its width, how high at its root, where it starts, its tip
def toe(p, c, w, hi, z0, z1):
    x, y, z = xyz(p); t = np.clip((z - z0) / (z1 - z0), -0.4, 1.2); k = 1 - 0.30 * np.maximum(t, 0) ** 1.4; q = np.stack([(x - c - 1.2 * t) / (1 - 0.07 * t), (y - 1.0) / k - (hi - 1.0) / 2, z - (z1 + z0 - 22) / 2], 1); r = min(w * 0.86, hi * 0.40); l = (z1 - z0 + 22) / 2
    d = box(q, (w, (hi - 1.0) / 2 + 2, l), r, (0, -2, 0)); return melt(d, q[:, 1] * 0.96 + np.maximum(q[:, 2] - l + 26, 0) ** 2 * 0.006 - (hi - 1.0) / 2 + 0.6, -3.0) if False else d
for _i, (_c, _w, _h, _a, _b) in enumerate(TOES):
    def _toe(p, q=(_c, _w, _h, _a, _b)):
        x, y, z = xyz(p); d = toe(p, *q); e = both(d, q[3] - z + 0.10 * (y - 10), 2.0); return both(e, 1.8 - y + 0.0016 * np.maximum(z - q[4] + 22, 0) ** 2 * -4, 3.5)
    part('toe %d' % (_i + 1), WHITE, TOE, (_c - _w - 3, 0, _a - 6), (_c + _w + 4, _h + 4, _b + 2), h=0.7)(_toe)
    def _knu(p, q=(_c, _w, _h, _a, _b)):   # the joint behind it: a small axle between two cheeks, and the strip over it
        c, w, hh, z0, z1 = q; d = turned(p, (c - w + 0.5, 11.5, z0 - 7), (c + w - 0.5, 11.5, z0 - 7), [(0, 7.5), (1.6, 7.5), (2.2, 5.6), (w - 2.2, 5.6), (w - 1.8, 7.0), (w + 0.8, 7.0), (w + 1.2, 5.6), (2 * w - 3.2, 5.6), (2 * w - 2.6, 7.5), (2 * w - 1, 7.5)], 0.3); x, y, z = xyz(p)
        return join(d, both(both(np.abs(x - c) - w * 0.45, np.abs(y - (hh - 5.5 - 0.10 * (z - z0))) - 2.0, 0.8), np.abs(z - z0 + 2) - 11, 0.8), 0.8)
    part('toe joint %d' % (_i + 1), METAL, (FOOT, TOE, 0.5), (_c - _w - 2, 2, _a - 18), (_c + _w + 2, _h + 2, _a + 12), h=0.6, lod=1)(_knu)
for _n, _m, _k in (('toe wheels', METAL, 0), ('toe wheel rims', WHITE, 1)):
    def _tw(p, k=_k):   # the white-rimmed wheels at the ball's two sides
        d = 1e9
        for a, b in ((99, 90.0), (168, 178.0)):
            l = abs(b - a); d = np.minimum(d, turned(p, (a, 11.5, 70), (b, 11.5, 70), [(l - 4, 10.4), (l - 1.0, 10.4), (l, 9.4), (l, 7.4), (l - 0.8, 6.8), (l - 4, 6.8)], 0.25) if k else turned(p, (a, 11.5, 70), (b, 11.5, 70), [(0, 9.2), (l - 4.6, 9.2), (l - 4.6, 6.2), (l - 1.8, 5.8), (l - 1.4, 5.2), (l - 1.4, 3.4), (l - 2.4, 3.0), (l - 2.4, 0)], 0.25))
        return d if not k else both(d, 7.0 - np.hypot(p[:, 1] - 11.5, p[:, 2] - 70), 0.3)
    part(_n, _m, FOOT, (84, 0, 56), (182, 24, 84), h=0.5)(_tw)

# ---------------------------------------------------------------- the soles ----------------------------------------------------------------
SOLES = [soft([(97, -29), (96, -48), (100.5, -60.5), (108, -65.5), (128, -65.5), (135.5, -60.5), (140, -48), (139, -29), (129, -29), (127, -42), (109, -42), (107, -29)], [3, 14, 12, 10, 10, 12, 14, 3, 3, 6, 6, 3])] + [soft(q, 5) for q in ([(102, 33), (100.5, 60), (102, 67), (106, 68), (110, 60), (110, 33)], [(114, 31), (113.5, 60), (116, 69), (142, 69), (145, 61), (142, 34)], [(146.5, 40), (149, 60), (151, 67), (156.5, 66), (159, 57), (152.5, 42)])]   # the heel's horseshoe, and three pads under the ball (their ridges are the paint's)
def pad(p, o, y0, y1): x, y, z = xyz(p); return both(o, np.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2, 1.0)
@part('sole', RUBBER, FOOT, (84, -1.5, -76), (178, 9, 80), h=0.6, dens=1.1)
def sole(p):
    x, y, z = xyz(p); d = None
    for k, q in enumerate(SOLES): e = pad(p, poly(x, z, q), 0.2 if k == 0 else 0.0, 7.5); d = e if d is None else np.minimum(d, e)
    return d
@part('sole bed', DARK, FOOT, (84, 2, -74), (180, 14, 80), h=1.2, dens=0.5)
def sole_bed(p):
    x, y, z = xyz(p); a = poly(x, z, soft([(103, 32), (100, 64), (107, 71), (152, 70), (160, 62), (153, 39), (144, 31)], [6, 8, 8, 8, 8, 10, 10])); b = poly(x, z, soft([(97, -28), (96, -49), (101, -61), (108, -65), (128, -65), (135, -61), (140, -49), (139, -28)], [4, 12, 12, 10, 10, 12, 12, 4])); return both(np.minimum(a, b), np.abs(y - 8.0) - 4.0, 1.0)
@part('sole arch', METAL, FOOT, (98, 6, -30), (144, 26, 34), h=0.8)
def sole_arch(p):   # between heel and ball, off the ground: a box with two bars across it
    x, y, z = xyz(p); q = np.stack([x, y - 3.0 * np.exp(-((z - 2) / 16.0) ** 2), z], 1); d = box(q, (15.5, 4.0, 30), 2.0, (120, 14, 1)); d = cut(d, box(q, (11, 3, 7.5), 1.5, (120, 10.2, -9)), 0.6); d = cut(d, box(q, (11, 3, 7.5), 1.5, (120, 10.2, 9)), 0.6)
    for c in (-9, 9): d = join(d, rod(q, (107, 11.5, c), (133, 11.5, c), 2.2), 0.4)
    return d
def toe_pad(q): c, w, hh, z0, z1 = q; return soft([(c - w * 0.78, z0 + 2), (c - w * 0.74, z1 - 7), (c - w * 0.35, z1 - 2.5), (c + w * 0.45, z1 - 2.5), (c + w * 0.82, z1 - 7), (c + w * 0.78, z0 + 2)], [2, w * 0.5, w * 0.4, w * 0.4, w * 0.5, 2])
for _i, (_c, _w, _h, _a, _b) in enumerate(TOES):
    def _tp(p, q=toe_pad((_c, _w, _h, _a, _b))): x, y, z = xyz(p); return pad(p, poly(x, z, q), 0.2, 5.0)
    part('toe pad %d' % (_i + 1), RUBBER, TOE, (_c - _w - 2, -1.5, _a - 2), (_c + _w + 3, 7, _b + 1), h=0.5, lod=1, dens=1.1)(_tp)
