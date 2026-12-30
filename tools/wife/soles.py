"""Where her shoes stand. A shoe that stands still can be read off a film far better than the finder finds it: its outline (the lower edge of the sole, both ends) was read by eye once in every stand (EDGE), and our own shoe is laid
   on the floor so that its silhouette goes through those points: how it is turned and where it stands. Then every such shoe is followed through its stand by its own picture: what all of them do together is the film's own drift
   (film 1 slowly comes nearer and goes back; film 3 does not move at all). -> w/soles_<film>.npz, for steps.py.
   A shoe that swings behind the other leg, or turns on its heel, was read the same way where the finder loses it (SWUNG): there its height, turn and depth are loosely told as well, by the stands before and after.
   soles.py v3 v1 [see] : see lays the silhouettes over the film as well -> out/soles_<film>.jpg"""
import sys, pickle, numpy as np, cv2
from place import *
import mocap as M, steps as ST, posed as PD, ras
L, R = 0, 1
EDGE = {   # (film -> foot, frame, how high its heel is up in mm, dots of the film on the outline of the shoe: a third number is what a dot counts, 1 if there is none; and if its heel is up: the first and last frame it stays like that)
    'v3': [
        (L, 10, 0, [(376.5, 1200), (384, 1213.5), (400, 1215.5), (420, 1215), (433, 1212.5), (437.5, 1205), (370, 1187), (378, 1194)]),
        (R, 10, 0, [(292, 1205), (294, 1211), (300, 1214), (320, 1215.5), (340, 1214), (352, 1210), (354, 1205), (365.5, 1178), (362, 1190), (354, 1194)]),
        (R, 42, 0, [(313, 1235), (316, 1243), (325, 1248), (340, 1249.5), (360, 1249.5), (370, 1247.5), (375, 1243.5), (376, 1236)]),
        (L, 54, 0, [(380, 1193), (390, 1198.5), (400, 1200), (410, 1200), (420, 1198.5), (430, 1196), (437, 1193.5), (440, 1187)]),
        (R, 61, 0, [(279, 1216), (287.5, 1230), (300, 1233), (320, 1234), (340, 1235), (360, 1236), (380, 1237), (400, 1237.5), (410, 1236.5), (420, 1234.5), (430, 1229.5), (436, 1224.5), (443, 1212)]),
        (L, 69, 0, [(270.5, 1212), (274, 1216), (280, 1218), (290, 1219), (300, 1219.5), (310, 1219), (318, 1216.5), (323, 1211), (325, 1205), (335, 1201), (345, 1197), (352, 1193), (273.5, 1196), (275.5, 1182, .6), (278, 1168, .6), (352, 1180, .6), (350, 1170, .6)]),
        (L, 82, 0, [(235, 1196), (240, 1199), (250, 1204), (260, 1208), (270, 1211), (280, 1215), (290, 1219), (300, 1221.5), (310, 1221.5), (320, 1220.5), (330, 1219), (338, 1216), (339, 1210), (233, 1190, .6), (236, 1178, .6), (240, 1168, .6), (247, 1162, .6), (337, 1200), (333, 1180, .6)]),
        (R, 95, 0, [(366.5, 1185, .6), (368, 1191), (375, 1197), (385, 1201), (400, 1204), (410, 1210), (420, 1217), (430, 1220), (445, 1220), (455, 1219), (463, 1216), (464.5, 1212), (366.6, 1176, .6), (369, 1166, .6), (374, 1161, .6), (380, 1159.4, .6), (462.4, 1199), (459, 1184, .6), (457, 1170, .6)]),
        (L, 124, 0, [(230, 1192), (235, 1208), (240, 1213), (250, 1217.5), (260, 1220), (270, 1221.5), (285, 1222), (300, 1221.5), (320, 1220), (340, 1219), (360, 1218.5), (380, 1217.5), (388, 1214.5), (391, 1211), (393.5, 1203)]),
        (R, 135, 0, [(276.5, 1183), (281, 1191.5), (290, 1195.5), (300, 1197), (310, 1196.5), (320, 1195), (330, 1192.5), (340, 1189), (345, 1186), (355, 1181.5), (365, 1178), (370, 1176.5)]),
        (L, 145, 0, [(377, 1179), (378, 1185), (385, 1190), (390, 1195), (389.5, 1208), (393, 1212), (400, 1214), (410, 1214.5), (420, 1214.5), (430, 1214), (440, 1212.5), (446, 1211), (447.5, 1204)]),
        (R, 141, 0, [(275, 1190), (277, 1194), (285, 1197), (295, 1198), (305, 1198.5), (315, 1198), (325, 1195.5), (333, 1192), (337, 1187), (340, 1172), (350, 1163), (358, 1155), (362, 1145)]),
        (R, 157, 0, [(297, 1203), (304, 1213), (312, 1215), (330, 1216.5), (345, 1216), (354, 1213), (359, 1209), (360, 1202), (369, 1180), (368, 1187), (365, 1191), (359, 1193)]),
        (L, 167, 0, [(377.6, 1178), (380, 1186), (388, 1192), (389, 1210), (392.4, 1213.6), (400, 1214.4), (420, 1214.4), (436, 1213), (443, 1211), (446, 1205)]),
        (R, 186, 0, [(296.4, 1204), (298, 1209), (303, 1212.4), (314, 1214.4), (330, 1215), (344, 1214), (353, 1211.6), (356.4, 1209), (357, 1193), (362, 1187), (363, 1180)]),
        (L, 184, 0, [(390, 1200), (391, 1206), (396, 1209), (410, 1210), (430, 1210), (440, 1208.6), (447, 1206), (450.6, 1198)]),
        (L, 208, 0, [(373.4, 1178), (374.4, 1187), (378, 1193), (387, 1199), (385, 1213), (390, 1218), (400, 1220), (416, 1220.4), (430, 1219.6), (439, 1218), (443.4, 1216), (444.4, 1210)]),
        (R, 218, 0, [(254, 1206), (256, 1210), (260, 1212), (270, 1212.8), (290, 1213.4), (300, 1212.4), (310, 1210.6), (315, 1208), (316.6, 1203), (316, 1188), (326, 1181), (328, 1166)]),
        (L, 230, 0, [(363, 1208), (364, 1213), (370, 1216.6), (382, 1218), (400, 1218.4), (414, 1217.4), (424, 1214.4), (428.4, 1211), (430, 1198), (436, 1195), (439.4, 1186)]),
        (R, 233, 16, [(249.6, 1198), (250.5, 1205), (254, 1211), (262, 1214.5), (274, 1216.3), (290, 1215.4), (304, 1212), (314, 1207), (322, 1200), (330, 1193), (342, 1186), (358, 1180), (370, 1173), (376, 1166)], 227, 239)],
    'v1': [
        (L, 20, 0, [(365, 1148), (364, 1165.6), (370, 1170), (370.4, 1182), (371.6, 1188), (376, 1190), (390, 1190.4), (406, 1190.4), (418, 1189.6), (424, 1187.6), (426.6, 1182.4)]),
        (R, 20, 0, [(298, 1181), (298, 1186), (302, 1189.4), (310, 1190.4), (330, 1190.8), (344, 1190.4), (351, 1189), (350.4, 1180), (354, 1170), (361, 1166), (360.6, 1152)]),
        (L, 59, 0, [(363, 1174), (364, 1186), (373, 1195), (372.4, 1210), (373, 1219), (378, 1225), (386, 1227.4), (400, 1228), (414, 1227), (424, 1225), (429, 1222), (430.6, 1214)]),
        (R, 59, 0, [(293, 1210), (295, 1218), (300, 1222), (310, 1223.6), (330, 1223.6), (344, 1223), (349.4, 1220.4), (350, 1202), (355, 1199), (359.4, 1194), (359.6, 1186)]),
        (R, 88, 0, [(270.6, 1228), (273, 1234), (286, 1239), (300, 1242.4), (320, 1247.4), (330, 1251), (340, 1254.4), (360, 1258.4), (380, 1258.6), (400, 1255.6), (411, 1251), (419.6, 1240)]),
        (L, 91, 0, [(411, 1224.4), (420, 1225.6), (430, 1225.6), (440, 1224.4), (450, 1221.6), (457, 1218), (461, 1212), (463.6, 1204)]),
        (L, 100, 0, [(293.4, 1208), (296, 1216.4), (302, 1219.4), (310, 1220.6), (320, 1221), (337, 1221)]),
        (R, 108, 0, [(329.4, 1230), (332, 1244), (338, 1248), (350, 1250), (370, 1249.4), (400, 1249), (420, 1249.6), (440, 1250), (460, 1249), (472, 1247), (484, 1243), (491, 1237), (495.4, 1224)]),
        (L, 125, 0, [(274, 1218), (277, 1225), (284, 1228.6), (296, 1230.4), (310, 1230.6), (318, 1229), (326, 1224), (334, 1218.4), (350, 1214), (364, 1211), (376, 1207.4), (384, 1203), (388, 1199)]),
        (R, 139, 0, [(340, 1218), (341, 1226), (346, 1230), (356, 1233.4), (370, 1234.4), (378, 1233.6), (390, 1230.6), (404, 1226.4), (420, 1223), (440, 1220), (454, 1216), (462, 1210), (465, 1204), (466, 1198)]),
        (L, 155, 0, [(257.4, 1190), (259, 1197), (262, 1201), (270, 1204), (280, 1205.4), (290, 1205), (364, 1200.4), (374, 1200.4), (390, 1198.4), (400, 1196), (408, 1190), (413, 1183), (415.4, 1178)]),
        (R, 172, 0, [(261.6, 1192.4), (270, 1198), (280, 1203), (289, 1207.6), (291, 1213), (300, 1218.4), (312, 1222), (326, 1223.4), (340, 1222.4), (352, 1221), (360, 1218.4), (362, 1213)]),
        (L, 189, 0, [(372, 1168), (373, 1177), (376, 1195), (379, 1206), (385, 1209), (400, 1210.6), (420, 1210), (430, 1208), (435, 1205), (436.4, 1198)]),
        (R, 181, 0, [(295, 1208), (297, 1213), (301, 1216.6), (310, 1218), (330, 1218.4), (344, 1217.4), (352, 1216), (357.4, 1213), (359, 1193.4), (369, 1180)]),
        (R, 205, 0, [(299, 1188), (300, 1192), (303, 1196), (310, 1198), (326, 1198.4), (340, 1198), (350, 1197), (354.4, 1195), (356, 1188), (359.4, 1142)]),
        (L, 212, 0, [(363, 1150), (362, 1169), (374, 1173), (373, 1178), (376, 1186), (382, 1192.4), (390, 1195), (402, 1195.4), (412, 1194.6), (422, 1193), (427.4, 1191.4), (430, 1186)]),
        (R, 212, 0, [(299.6, 1184), (300.6, 1189), (305, 1192.4), (316, 1194.4), (330, 1194.6), (344, 1194.2), (351, 1192.4), (354.4, 1190), (355, 1175)]),
        (L, 225, 0, [(357, 1161), (372, 1168), (372.4, 1178), (376, 1185), (382, 1187), (392, 1187.6), (410, 1186.4), (420, 1185), (426.6, 1183.4), (428, 1178)])]}
SWUNG = {'v3': [   # (.. foot, frame, how high its lowest place is (mm), its yaw and how far its heel is up (degrees), how far the ankle is to the front (m): each with how sure that is; dots on its outline, only where it is not behind something)
    (L, 77, (0, .7), (176, 30), (0, .8), (.128, .006), [(280, 1208.8), (282, 1216.3), (287.5, 1220.8), (297.5, 1222), (310, 1222), (322.5, 1221), (328.8, 1218.8), (331.8, 1213.8), (332.5, 1203.8), (335, 1190), (333.8, 1180), (279.5, 1195), (280.8, 1182.5), (283.8, 1170)]),
    (L, 78, (0, .7), (-165, 30), (0, .8), (.130, .006), [(263, 1175), (265, 1167.5), (262, 1187), (265, 1197.5), (272.5, 1203.8), (280, 1211.3), (285, 1217.5), (291.3, 1221.3), (302.5, 1222.8), (317.5, 1222), (330, 1220.3), (333.3, 1216.3), (333.8, 1207.5), (333, 1195), (331.3, 1175)]),
    (L, 79, (0, .7), (-150, 30), (0, .8), (.131, .006), [(247.5, 1180), (247, 1190), (250, 1170), (250, 1196.3), (260, 1202.5), (275, 1210), (282.5, 1216.3), (290, 1220.5), (300, 1223), (315, 1223), (327.5, 1221), (334.5, 1218), (335, 1212.5), (333.8, 1202.5), (332, 1185)]),
    (L, 80, (0, .7), (-142, 30), (0, .8), (.132, .006), [(237.5, 1180), (239.5, 1170), (237, 1192.5), (245, 1198.8), (257.5, 1205), (275, 1212), (285, 1218), (295, 1222), (307.5, 1223.8), (322.5, 1222.5), (333.8, 1219.8), (337, 1216.3), (336.3, 1202.5), (333.8, 1185)]),
    (L, 131, (3, 3), (-52, 30), (-3, 3), (.115, .012), [(256.3, 1202.5), (258.8, 1210), (265, 1215), (277.5, 1221.3), (290, 1226.3), (300, 1229), (325, 1229.5), (340, 1226), (352.5, 1222.5), (365, 1220), (380, 1217.5), (389.5, 1215.5), (391.5, 1205), (391.5, 1190)]),
    (L, 132, (4, 3), (-30, 30), (-4, 3), (.095, .012), [(292.5, 1202.5), (293.8, 1210), (300, 1216.3), (310, 1220.5), (325, 1225), (337.5, 1226.8), (360, 1226.3), (370, 1220.5), (380, 1216.3), (390, 1212.5), (396.3, 1208.8), (397.5, 1200), (396.3, 1185)]),
    (L, 133, (5, 3), (-12, 30), (-4, 3), (.065, .012), [(327.5, 1200), (332.5, 1212.5), (342.5, 1218.8), (355, 1221.8), (370, 1222.5), (385, 1221.8), (393.8, 1216.3), (398.8, 1210.5), (403, 1203.8), (404.5, 1190), (403, 1175)]),
    (L, 134, (5, 3), (0, 30), (-3, 3), (.03, .012), [(352.5, 1212.5), (362.5, 1216.3), (375, 1218.8), (390, 1219.3), (402.5, 1217.5), (408.8, 1212), (415, 1205), (416.8, 1195), (416.3, 1182.5), (357.5, 1180)]),
    (L, 135, (4, 3), (5, 10), (-2, 3), (.008, .012), [(368.8, 1212.5), (380, 1215), (395, 1215.5), (410, 1215), (421.3, 1212.5), (426.3, 1206.3), (427.5, 1195), (371, 1178)]),
    (L, 136, (2, 3), (13, 10), (-1, 3), (-.002, .012), [(381.3, 1207.5), (386.3, 1212.5), (397.5, 1215), (412.5, 1214.5), (427.5, 1213.8), (435, 1211.3), (437.5, 1205), (437.5, 1192.5), (378.5, 1172)]),
    (R, 119, (6, 10), (-150, 25), (8, 20), (.115, .02), [(386.3, 1152.5), (412.5, 1200.5), (425, 1199.5), (440, 1197), (457.5, 1194), (471.3, 1191.8), (471.3, 1188.8), (465, 1177.5), (462.5, 1167.5), (458.8, 1150)]),
    (R, 120, (12, 10), (-140, 25), (20, 20), (.105, .02), [(385, 1143.8), (405, 1190), (420, 1186.3), (435, 1182), (450, 1177), (462.5, 1173.3), (476.3, 1168.8), (475, 1165), (465, 1152.5), (457.5, 1137.5), (447.5, 1117.5)]),
    (R, 121, (16, 10), (-128, 25), (30, 20), (.09, .02), [(383.8, 1125), (379.5, 1140), (400, 1180.5), (415, 1173), (430, 1166.3), (445, 1160.5), (460, 1154.3), (472.5, 1148.8), (480, 1144.5), (478.8, 1141.3), (470, 1135), (460, 1120), (455, 1105), (447.5, 1087.5)]),
    (R, 122, (18, 10), (-118, 20), (32, 20), (.065, .02), [(400, 1166.3), (415, 1160), (430, 1153.8), (445, 1148.8), (460, 1140.5), (472.5, 1132), (479.5, 1127), (477.5, 1125.5), (466.3, 1122.5), (460, 1110), (452.5, 1097.5), (446.3, 1090)]),
    (R, 123, (18, 10), (-109, 10), (30, 20), (.042, .02), [(387.5, 1163.8), (400, 1158.8), (415, 1153.8), (430, 1148.8), (442.5, 1143), (455, 1135.5), (467, 1125), (460, 1117.5), (455, 1105), (447.5, 1092.5)]),
    (R, 124, (18, 10), (-101, 8), (25, 20), (.022, .02), [(386.3, 1160), (400, 1155.5), (415, 1150), (430, 1144.5), (440, 1139.5), (448.8, 1131.3), (446.3, 1123.8), (441.3, 1112.5), (436.3, 1100), (430, 1092.5)]),
    (R, 125, (16, 10), (-86, 8), (18, 20), (.003, .02), [(386.3, 1160.8), (400, 1155.5), (412.5, 1151.3), (422.5, 1146.3), (426.3, 1140), (423.8, 1133.8), (417.5, 1120), (410, 1105)]),
    (R, 126, (12, 8), (-66, 8), (8, 8), (-.018, .015), [(386.3, 1160.8), (395, 1156.3), (401.3, 1150), (401.3, 1145), (396.3, 1130), (390, 1115), (386.3, 1100)])],
    'v1': []}
FIXED = ('v3',)   # (films whose lens does not move)
RR, FT, TOE = M.REST, M.FT, M.TOE; Z, WW, HH = 2, 500, 320   # (the silhouettes: so many dots to a dot of the film, so large)
def shoe(D, s): u = np.isin(np.round(D.kind).astype(int), (11, 12, 13, 15)) & (D.V[:, 1] < 4.4) & ((D.V[:, 0] > 0) if s == 0 else (D.V[:, 0] < 0)); f = D.F[u[D.F].all(1)]; k, i = np.unique(f, return_inverse=True); return D.V[k] / 25.5, i.reshape(-1, 3), (D.w[k] * (D.b[k] == TOE[s])).sum(1)
def laid(sh, s, yaw, x, z, pit=0.):
    """a shoe on the floor, turned by yaw, the ankle over (x, z) as if it were flat, its heel up by pit behind the ball (metres)"""
    y_ = lambda a: np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); x_ = np.array([[1, 0, 0], [0, np.cos(pit), -np.sin(pit)], [0, np.sin(pit), np.cos(pit)]]); Rf = y_(yaw) @ x_; J = M.mir(ST.JOINT, s) - RR[FT[s]]; A = np.array([x, ST.JOINT[1] - (Rf @ J)[1], z]); V, _, w = sh; return ((V - RR[FT[s]]) @ Rf.T + A) * (1 - w[:, None]) + ((V - M.mir(ST.JOINT, s)) @ y_(yaw).T + Rf @ J + A) * w[:, None]
def lens(p, cam): fo, a, y_, zc = cam; c, s = np.cos(a), np.sin(a); q = p - [0, y_, zc]; y, z = c * q[:, 1] - s * q[:, 2], -(s * q[:, 1] + c * q[:, 2]); return np.stack([360 + np.exp(fo) * q[:, 0] / z, 640 - np.exp(fo) * y / z, z], 1)
def floor(px, py, cam): fo, a, y_, zc = cam; c, s = np.cos(a), np.sin(a); d = np.stack([(px - 360) / np.exp(fo), (640 - py) / np.exp(fo), -np.ones_like(px)], -1) @ np.array([[1, 0, 0], [0, c, -s], [0, s, c]]); k = -y_ / d[..., 1]; return np.stack([k * d[..., 0], zc + k * d[..., 2]], -1)   # (the place on the floor behind a dot of the picture)
def mask(sh, q, x0, y0, cam): p = lens(q, cam); return (ras.raster(np.c_[(p[:, 0] - x0) * Z, (p[:, 1] - y0) * Z, p[:, 2]], sh[1], WW, HH)[0] >= 0).astype(np.uint8)
def solve(sh, s, pts, pit, q0, cam):
    """yaw and place of a shoe whose silhouette goes through the points; and by how many dots it misses each"""
    n_ = np.array([(*p, 1.)[:3] for p in pts], float); pts, wt = n_[:, :2], n_[:, 2]; at = pts.mean(0) - [WW / Z / 2, HH / Z / 2 + 10]; st = np.array([.03, .004, .012]); best = None
    def miss(q): k = mask(sh, laid(sh, s, *q, pit), *at, cam); a, b = cv2.distanceTransform(k, cv2.DIST_L2, 5), cv2.distanceTransform(1 - k, cv2.DIST_L2, 5); d = np.where(k > 0, a - .5, .5 - b).astype(np.float32) / Z; p = ((pts - at) * Z).astype(np.float32); return cv2.remap(d, p[None, :, 0], p[None, :, 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)[0]
    cost = lambda e: (wt * 18 * np.log1p((e / 6) ** 2)).sum()
    for dy in (0, .4, -.4):
        q = np.array(q0) + [dy, 0, 0]; e = miss(q); c = cost(e); lam = 1e-2
        for _ in range(25):
            J = np.stack([(miss(q + st * u) - miss(q - st * u)) / 2 for u in np.eye(3)], 1); w = wt / (1 + (e / 6) ** 2); H = J.T @ (J * w[:, None]); d = np.linalg.solve(H + np.diag(np.diag(H) * lam + 1e-3), J.T @ (w * e)); n = q - d * st; e2 = miss(n); c2 = cost(e2)
            if c2 < c: q, e, c = n, e2, c2; lam = max(lam * .4, 1e-4)
            else: lam *= 4
            if lam > 1e3 or np.abs(d).max() < .02: break
        if best is None or c < best[0] - .3: best = (c, q, e)
    return best[1], best[2]
STEP = np.array([.03, .004, .012, .03, .004])
def flown(sh, s, yaw, x, z, pit, hi):
    """a shoe in the air, its toes straight: turned by yaw, its heel up by pit, the ankle over (x, z), its lowest place hi over the ground; and how high the ankle is then"""
    y_ = np.array([[np.cos(yaw), 0, np.sin(yaw)], [0, 1, 0], [-np.sin(yaw), 0, np.cos(yaw)]]); x_ = np.array([[1, 0, 0], [0, np.cos(pit), -np.sin(pit)], [0, np.sin(pit), np.cos(pit)]]); V = (sh[0] - RR[FT[s]]) @ (y_ @ x_).T; up = hi - V[:, 1].min(); return V + [x, up, z], up
def carried(sh, s, pts, q0, sg, cam):
    """yaw, place, heel's height and height over the ground (as flown has them) of a shoe whose silhouette goes through the points, no further from q0 than sg tells; and by how many dots it misses each"""
    pts = np.array(pts, float); at = pts.mean(0) - [WW / Z / 2, HH / Z / 2]; best = None; I5 = np.eye(5)
    def miss(q): k = mask(sh, flown(sh, s, *q)[0], *at, cam); a, b = cv2.distanceTransform(k, cv2.DIST_L2, 5), cv2.distanceTransform(1 - k, cv2.DIST_L2, 5); d = np.where(k > 0, a - .5, .5 - b).astype(np.float32) / Z; p = ((pts - at) * Z).astype(np.float32); return cv2.remap(d, p[None, :, 0], p[None, :, 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)[0]
    cost = lambda e, q: 9 * np.log1p((e / 6) ** 2).sum() + (((q - q0) / sg) ** 2).sum()
    for dy, dp in ((0, 0), (.35, 0), (-.35, 0), (0, .2), (.35, .2), (-.35, .2)):
        q = q0 + [dy, 0, 0, dp, 0]; e = miss(q); c = cost(e, q); lam = 1e-2
        for _ in range(40):
            J = np.stack([(miss(q + STEP * u) - miss(q - STEP * u)) / 2 for u in I5], 1); w = .5 / (1 + (e / 6) ** 2); H = J.T @ (J * w[:, None]) + np.diag((STEP / sg) ** 2); d = np.linalg.solve(H + np.diag(np.diag(H) * lam + 1e-3), J.T @ (w * e) + (q - q0) / sg * (STEP / sg)); n = q - d * STEP; e2 = miss(n); c2 = cost(e2, n)
            if c2 < c: q, e, c = n, e2, c2; lam = max(lam * .4, 1e-4)
            else: lam *= 4
            if lam > 1e3 or np.abs(d).max() < .02: break
        if best is None or c < best[0] - .3: best = (c, q, e)
    return best[1], best[2]
def follow(FR, sh, s, q, pit, f0, lo, hi, cam):
    """a standing shoe's own picture found again in every frame from lo to hi: frame -> (shift x, y in dots, growth, likeness); and the middle of what was looked at"""
    from scipy.ndimage import map_coordinates as mc; V = laid(sh, s, *q, pit); p = lens(V, cam)[:, :2]; low = V[:, 1] < .052; a = np.floor(p[low].min(0)).astype(int) - [8, 4]; b = np.minimum(np.ceil(p[low].max(0)).astype(int) + 9, [719, 1279]); k = np.zeros(b[::-1] - a[::-1], np.uint8)
    for t in sh[1][low[sh[1]].all(1)]: cv2.fillConvexPoly(k, (p[t] - a).round().astype(np.int32), 1)
    yy, xx = np.nonzero(cv2.dilate(k, np.ones((9, 9), np.uint8))); X = np.stack([xx + a[0], yy + a[1]], 1).astype(float); c = X.mean(0); I0 = FR[f0][yy + a[1], xx + a[0]]; o = {f0: (0., 0., 0., 1.)}; look = lambda f, y, x: mc(FR[f], [y, x], order=1, mode='nearest')
    for way in (1, -1):
        d = np.zeros(3)
        for f in range(f0 + way, hi + 1 if way > 0 else lo - 1, way):
            for _ in range(30):
                U = c + (1 + d[2]) * (X - c) + d[:2]; x, y = U.T; I = look(f, y, x); gx, gy = look(f, y, x + .5) - look(f, y, x - .5), look(f, y + .5, x) - look(f, y - .5, x); e = I - I0; w = 1 / (1 + (e / (3 * np.median(np.abs(e)) + 2)) ** 2); J = np.stack([gx, gy, gx * (X[:, 0] - c[0]) + gy * (X[:, 1] - c[1])], 1); H = J.T @ (J * w[:, None]) + np.diag([1e-3, 1e-3, 400. * len(X)]); u = np.linalg.solve(H, J.T @ (w * e)); d = d - u
                if np.abs(u[:2]).max() < .005: break
            o[f] = (*d, float((w * I * I0).sum() / np.sqrt((w * I * I).sum() * (w * I0 * I0).sum())))
    return o, c
def drift(T, F):
    """what all the standing shoes do together: how all of her has to be moved, frame by frame, for them to stand still (metres; F, 2)"""
    rows = []
    for j, (k, sh, mv) in enumerate(T):
        for i, f in enumerate(k):
            e = min(f - k[0] + 3 * (k[0] == 0), k[-1] - f + 3 * (k[-1] == F - 1)); w = np.clip((sh[i, 3] - .8) / .12, 0, 1) * (1 if len(k) < 5 else np.clip(e / 3, .05, 1))
            if w > 0: rows.append((f, j, mv[i], w / .003))
    n = len(T); A = np.zeros((len(rows), F + n)); f, j = np.array([(r[0], r[1]) for r in rows]).T; i = np.arange(len(rows)); A[i, f] = 1; A[i, F + j] = -1; Y_ = -np.array([r[2] for r in rows]); w = np.array([r[3] for r in rows]); D = np.zeros((F - 1, F + n)); i = np.arange(F - 2)
    for d, a in ((0, 1), (1, -2), (2, 1)): D[i, i + d] = a / .001
    D[-1, 0] = 1e4; rob = np.ones(len(rows))
    for _ in range(20): x = np.linalg.lstsq(np.r_[A * (w * rob)[:, None], D], np.r_[Y_ * (w * rob)[:, None], np.zeros((F - 1, 2))], rcond=None)[0]; e = np.linalg.norm(A @ x - Y_, axis=1); rob = 1 / (1 + (e / .004) ** 2)
    print('   the drift holds every standing shoe to mm (half, nine tenths)', np.percentile(e[w > 150] * 1e3, [50, 90]).round(1).tolist()); return x[:F]
def both(v, s, f):
    """the frames about f in which heel and ball of a foot stand (or the ball alone)"""
    b = [q for q in ST.STANDS[v][s, 'b'] if q[0] <= f <= q[1]]; h = [q for q in ST.STANDS[v][s, 'h'] if q[0] <= f <= q[1]]; q = b + h; return max(a for a, _ in q), min(b_ for _, b_ in q)
def over(im, sh, V, pts, cam, name):
    a, b = int(np.mean([x[0] for x in pts])) - 95, min(int(max(x[1] for x in pts)) + 14, 1280) - 95; t = cv2.resize(im[b:b + 95, a:a + 190], None, fx=3, fy=3, interpolation=cv2.INTER_CUBIC); [cv2.polylines(t, [(k_ * (3 / Z)).round().astype(np.int32)], True, (0, 0, 255), 1) for k_ in cv2.findContours(mask(sh, V, a, b, cam)[:95 * Z, :190 * Z], cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0]]; cv2.putText(t, name, (480, 24), 0, .7, (200, 0, 0), 2); return t
def soles(v, see=False):
    from scipy.ndimage import gaussian_filter as gf; m = pickle.load(open(W + ('mo_%s_fit.pkl' if os.path.exists(W + 'mo_%s_fit.pkl' % v) else 'mo_%s.pkl') % v, 'rb')); cam = m['cam'].astype(float); D = PD.Model(1, (2, 4)); SH = [shoe(D, 0), shoe(D, 1)]; far = float((ST.JOINT - ST.BACK)[2]); cap = cv2.VideoCapture(Y + 'vid/%s.mp4' % v); C, FR, T, o, tiles = [], [], [], [], []
    while 1:
        ok, q = cap.read()
        if not ok: break
        C.append(q); g = cv2.cvtColor(q, cv2.COLOR_BGR2GRAY).astype(np.float32); FR.append(gf(g, 1.) - gf(g, 9.))
    for s, f, up, pts, *long in EDGE[v]:
        Rf, A = m['G'][FT[s]][f], m['P'][FT[s]][f]; pit = float(np.arcsin(up * 1e-3 / far)); q, e = solve(SH[s], s, pts, pit, (np.arctan2(Rf[0, 2], Rf[2, 2]), A[0], A[2]), cam); lo, hi = both(v, s, f); t, c = follow(FR, SH[s], s, q, pit, f, lo, hi, cam); k = sorted(t); sh = np.array([t[i] for i in k]); mv = floor(c[0] + sh[:, 0], c[1] + sh[:, 1], cam) - floor(*c, cam); T.append((k, sh, mv)); o.append((s, f, q[0], q[1], q[2], pit, *(long or (0, 0)))); print(v, 'LR'[s], f, 'stands %d-%d' % (lo, hi), 'turned %.0f degrees, dots off its outline: half %.1f, most %.1f' % (np.degrees(q[0]), np.median(np.abs(e)), np.abs(e).max()), flush=True)
        if see: tiles.append(over(C[f], SH[s], laid(SH[s], s, *q, pit), pts, cam, '%s %d' % ('LR'[s], f)))
    O2 = drift(T, len(FR)) * (v not in FIXED); O_ = np.c_[O2[:, 0], 0 * O2[:, 0], O2[:, 1]]; o = np.array(o); o[:, 3:5] += O2[o[:, 1].astype(int)]; fl = []
    for s, f, *told, pts in SWUNG[v]:
        (h, y, p, z) = told; q, e = carried(SH[s], s, pts, np.array([np.radians(y[0]), m['P'][FT[s]][f][0], z[0], np.radians(p[0]), h[0] * 1e-3]), np.array([np.radians(y[1]), .15, z[1], np.radians(p[1]), h[1] * 1e-3]), cam); V, up = flown(SH[s], s, *q); fl.append((s, f, q[0], q[1] + O_[f, 0], up, q[2] + O_[f, 2], q[3])); print(v, 'LR'[s], f, 'swings: turned %.0f degrees, heel up %.0f, lowest %.0f mm, ankle' % (np.degrees(q[0]), np.degrees(q[3]), q[4] * 1e3), np.round([q[1], up, q[2]], 3).tolist(), 'dots off its outline: half %.1f, most %.1f' % (np.median(np.abs(e)), np.abs(e).max()), flush=True)
        if see: tiles.append(over(C[f], SH[s], V, pts, cam, '%s %d' % ('LR'[s], f)))
    np.savez(W + 'soles_%s.npz' % v, O=O_, stand=o, swung=np.array(fl).reshape(-1, 7)); print(v, 'the film itself comes nearer by cm (most)', round(float(-O_[:, 2].min() * 100), 1), 'and goes sideways', (O_[:, 0].min() * 100).round(1), 'to', (O_[:, 0].max() * 100).round(1))   # (stand: foot, frame, yaw, ankle x and z in the world, pitch, and the frames it stays so; swung: foot, frame, yaw, ankle x, y, z in the world, pitch)
    if see: tiles += [0 * tiles[0]] * (-len(tiles) % 4); cv2.imwrite(O + 'soles_%s.jpg' % v, np.vstack([np.hstack(tiles[i:i + 4]) for i in range(0, len(tiles), 4)]), [1, 86])
if __name__ == '__main__': [soles(v, 'see' in sys.argv) for v in sys.argv[1:] if v in EDGE]
