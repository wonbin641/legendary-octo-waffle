"""위장 무늬 지도: python camo.py 그림폴더 나올곳.png [미리보기.png]

주인의 그림(옆·위)과 영상의 오른쪽 면 한 장에서 색을 네 가지로 나눠, 겉면 지도(form.AREA)의 자리마다 어떤 색인지 적습니다.
나온 지도에는 그림의 화소가 아니라 색의 '자리'만 부드러운 값으로 들어 있고(R 연두, G 갈색, B 회흑, A 아랫면 하늘색, 나머지 진녹), 경계는 게임의 셰이더가 또렷하게 그립니다.
글씨와 표식, 창, 날개에 가린 곳은 비워 두고 둘레의 무늬를 이어서 메웁니다.
"""
import json
import math
import sys
import cv2
import numpy as np
from scipy.ndimage import distance_transform_edt, label
import form
import fit

LG, BR, BK, BL, DG = range(5)
C = form.CELL
sig = lambda x: 1 / (1 + np.exp(-np.clip(x, -40, 40)))


def classes(im, T, dT=None, blue=True):
    """그림의 화소마다 다섯 색일 확률(부드럽게). T: 밝고 어두운 초록을 가르는 밝기."""
    r = cv2.GaussianBlur(im.astype(np.float32), (0, 0), 1.2)[..., ::-1] / 255
    L = r.mean(-1)
    rg, bg = r[..., 0] / (r[..., 1] + 0.02), r[..., 2] / (r[..., 1] + 0.02)
    P = np.zeros(im.shape[:2] + (5,), np.float32)
    b = sig((bg - 1.02) * 40) * sig((0.86 - rg) * 40) if blue else np.zeros_like(L)
    n = sig((rg - 1.10) * 40) * sig((0.80 - bg) * 30)
    k = sig((bg - 0.80) * 40)
    P[..., BL] = b
    P[..., BR] = (1 - b) * n
    rest = (1 - b) * (1 - n)
    P[..., BK] = rest * k * sig((T + 0.06 - L) * 40)
    P[..., LG] = rest * (1 - k) * sig((L - T) * 40) + rest * k * sig((L - T - 0.06) * 40)
    P[..., DG] = rest * (1 - k) * sig((T - L) * 40)
    return P


def look(P, px):
    """확률 그림을 자리 px(…, 2)에서 읽음. 그림 밖은 -1."""
    m = px.astype(np.float32)
    return cv2.remap(P, m[..., 0], m[..., 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=(-1,) * 4) if P.shape[-1] <= 4 else np.concatenate([look(P[..., :4], px), cv2.remap(P[..., 4], m[..., 0], m[..., 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=-1)[..., None]], -1)


def grid(area):
    (x, y), w, h, u0, v0 = form.AREA[area]
    nx, ny = int(round(w / C)), int(round(h / C))
    u, v = np.meshgrid(u0 + (np.arange(nx) + 0.5) * C, v0 + (np.arange(ny) + 0.5) * C)
    return (int(round(x / C)), int(round(y / C))), u, v


def fill(P, ok):
    """모르는 자리를 둘레의 무늬로 메움: 가까운 곳의 색에서 시작해 부드럽게 번지게."""
    P = np.where(ok[..., None], P, 0).astype(np.float32)
    w = ok.astype(np.float32)
    out, done = P.copy(), ok.copy()
    for s in (3, 6, 12, 24, 48, 96, 200):
        a, b = cv2.GaussianBlur(P, (0, 0), s), cv2.GaussianBlur(w, (0, 0), s)
        if a.ndim == 2:
            a = a[..., None]
        m = ~done & (b > 0.16)
        out[m] = a[m] / b[m][:, None]
        done |= m
    m = ~done
    if m.any():
        i = distance_transform_edt(m, return_distances=False, return_indices=True)
        out[m] = out[i[0][m], i[1][m]]
    # 메운 곳은 흐릿하므로 가장 큰 색을 골라 또렷하게
    q = np.eye(5, dtype=np.float32)[out.argmax(-1)]
    return np.where(ok[..., None], out, q)


def tidy(P, small=0.030, s=3.6):
    """잔점을 지움: 다수결로 고르고, small(m²)보다 작은 조각은 둘레의 색으로."""
    P = cv2.GaussianBlur(P, (0, 0), s)
    lb = P.argmax(-1)
    for c in range(5):
        a, n = label(lb == c)
        if not n:
            continue
        sz = np.bincount(a.ravel())
        bad = (sz < small / C ** 2) & (np.arange(n + 1) > 0)
        m = bad[a]
        if m.any():
            i = distance_transform_edt(m, return_distances=False, return_indices=True)
            lb[m] = lb[i[0][m], i[1][m]]
    return np.eye(5, dtype=np.float32)[lb]


def boxes(px, polys):
    """그림에서 가려진 곳(다각형 안)인지."""
    m = np.zeros(px.shape[:2], bool)
    for q in polys:
        q = np.array(q, np.float32)
        x, y = px[..., 0], px[..., 1]
        ins = np.zeros_like(m)
        j = len(q) - 1
        for i in range(len(q)):
            c = (q[i, 1] > y) != (q[j, 1] > y)
            t = (q[j, 0] - q[i, 0]) * (y - q[i, 1]) / np.where(np.abs(q[j, 1] - q[i, 1]) < 1e-6, 1e-6, q[j, 1] - q[i, 1]) + q[i, 0]
            ins ^= c & (x < t)
            j = i
        m |= ins
    return m


K = 1 / 0.62
SIDE_HIDE = [[(x * K, y * K) for x, y in q] for q in (
    [(468, 340), (490, 262), (540, 248), (640, 268), (720, 289), (735, 305), (810, 335), (800, 362), (760, 395), (715, 405), (690, 395), (560, 356), (505, 350)],
    [(535, 335), (630, 348), (610, 380), (603, 440), (607, 500), (640, 548), (535, 535), (550, 500), (558, 440), (555, 380)],
    [(436, 592), (443, 546), (478, 522), (540, 520), (620, 535), (705, 568), (720, 597), (705, 616), (640, 616), (560, 606), (480, 598)],
    [(1240, 444), (1252, 420), (1300, 420), (1505, 458), (1500, 474), (1455, 480), (1405, 484), (1388, 505), (1384, 590), (1335, 590), (1346, 500), (1328, 474), (1250, 460)])]
RIGHT_HIDE = [[(612, 292), (690, 250), (800, 222), (1270, 162), (1262, 204), (1050, 240), (880, 268), (800, 274), (650, 296)], [(682, 478), (745, 432), (930, 398), (1165, 420), (1150, 445), (940, 476), (700, 482)],
              [(930, 235), (1040, 235), (1005, 270), (1000, 400), (1040, 430), (930, 450), (965, 405), (972, 270)],
              [(40, 372), (55, 350), (200, 328), (330, 340), (330, 352), (225, 372), (205, 390), (170, 465), (145, 465), (165, 385), (100, 378)]]
# 윗날개 뿌리의 앞쪽: 윗면에도 하늘색이 칠해져 있음(위와 뒤 그림이 같음). (u, v) m, 왼쪽과 오른쪽
ROOTS = [[(1.37, -0.1), (1.34, 0.27), (1.205, 0.54), (1.07, 0.73), (0.906, 0.78), (0.69, 0.73), (0.47, 0.67), (0.443, 0.40), (0.443, -0.1)],
         [(-1.46, -0.1), (-1.42, 0.377), (-1.30, 0.593), (-1.11, 0.62), (-0.89, 0.52), (-0.70, 0.40), (-0.563, 0.377), (-0.498, 0.19), (-0.509, -0.1)]]
MARKS = [(-5.59, 0.35, 0.42, 0.42), (-4.04, 0.27, 0.52, 0.34), (-4.90, 0.94, 0.12, 0.20), (-4.66, 0.34, 0.10, 0.13), (-5.07, 0.35, 0.10, 0.13), (-4.90, -0.23, 0.10, 0.13)]


def body_like(area, src, side):
    """동체·덮개·꼬리날개: 옆 그림(왼쪽)이나 영상(오른쪽), 그리고 위 그림."""
    org, u, v = grid(area)
    if area == 'body':
        s = np.abs(v) / form.GIRTH
        p = form.body(u, np.clip(s, 0, 1))
        dz, ds = np.gradient(p, axis=1), np.gradient(p, axis=0) * np.sign(v)[..., None]
        n = np.cross(dz, ds)
    elif area == 'cowl':
        a = np.degrees(u / 0.768)
        p = form.cowl(a, v)
        p[..., 0] = np.abs(p[..., 0])
        n = np.stack([np.abs(np.sin(np.radians(a))), np.cos(np.radians(a)), np.zeros_like(a)], -1)
    else:
        u = u + (form.gap(v) - form.FIN0)                                    # (지도의 가로는 틈과 나란하게 기울어 있음)
        p = np.stack([form.fin_half(v, u), v, u], -1)
        n = np.zeros_like(p) + [1.0, 0, 0]
    n = n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
    return org, u, v, p, n


def run(ref):
    img = {k: cv2.imread('%s/%s' % (ref, f)) for k, f in dict(side='side.jpg', top='top.jpg', right='v/r06.png').items()}
    W, H = form.MAP
    out = np.zeros((H, W, 5), np.float32)
    out[..., DG] = 1
    put = lambda org, P: out.__setitem__((slice(org[1], org[1] + P.shape[0]), slice(org[0], org[0] + P.shape[1])), P)
    Ptop = classes(img['top'], 0.415)
    # ---------------------------- 날개의 윗면
    fields = {}
    for area, half, le, sc in (('up_t', 9.09, 421.0, 103.7), ('lo_t', 7.12, 669.8 - 1.355 * 103.7, 103.7), ('tp_t', 3.60, 1168.2, 104.8)):
        org, u, v = grid(area)
        kx = {'up_t': 106.56, 'lo_t': 107.64, 'tp_t': 102.7}[area]
        px = np.stack([1288 - u * kx, le + np.maximum(v, 0.05) * sc], -1)
        P = look(Ptop, px)
        w = form.WINGS[area[:2].upper()]
        a, b = w.edges(np.abs(u))
        au = np.abs(u)
        ok = (P[..., 0] >= 0) & (P[..., BL] < 0.15) & (au < half - 0.10) & (v > a + 0.05) & (v < b - 0.05) & (au > dict(up_t=0.46, lo_t=1.0, tp_t=0.30)[area])
        H_ = form.HINGE[area[:2].upper()]
        ok &= np.abs(v - H_ - 0.004) > 0.035                                  # 조종면의 검은 틈
        if area == 'up_t':
            ok &= np.hypot(np.abs(u) - 7.19, v - 1.05) > 0.60                  # 표식
            ok &= ~((v > 0.24) & (v < 0.33)) & ~boxes(np.stack([u, v], -1), ROOTS)    # 슬랫의 뒤 가장자리, 뿌리의 하늘색
        if area == 'lo_t':
            ok &= v > 1.44
            # 윗날개에 가린 앞쪽: 보이는 띠를 앞으로 접어 잇고, 더 앞은 윗날개의 무늬를 좌우로 뒤집어 빌림(물결 모양으로 만남)
            F = fill(P, ok)
            U = fields['up_t']
            iu = np.clip(((-u * 1.18 + 9.18) / C).astype(int), 0, U.shape[1] - 1)
            iv = np.clip(((1.75 - v * 0.95 + 0.06) / C).astype(int), 0, U.shape[0] - 1)
            Q = U[iv, iu]
            k = np.clip(((1.46 + np.clip(1.46 - v, 0, 0.62) * 0.75 + 0.06) / C).astype(int), 0, F.shape[0] - 1)
            M = np.where((v < 1.46)[..., None], F[k, np.arange(F.shape[1])[None, :]], F)
            rng = np.random.default_rng(7)
            nz = cv2.GaussianBlur(rng.standard_normal(u.shape), (0, 0), 22)
            nz = nz / nz.std() * 0.17
            t = form.smooth(-0.03, 0.03, 0.98 + nz - v)[..., None]
            P = M * (1 - t) + Q * t
            ok = np.ones_like(ok)
        P = tidy(fill(P, ok), s=5.0)
        if area == 'up_t':
            m = boxes(np.stack([u, v], -1), ROOTS)
            P[m] = 0
            P[m, BL] = 1
        fields[area] = P
        put(org, P)
        org, u, v = grid(area[:3] + 'b')                                       # 아랫면: 하늘색, 앞전만 윗면의 색
        B = np.zeros(u.shape + (5,), np.float32)
        B[..., BL] = 1
        t = np.clip((v - 0.030) / C + 0.5, 0, 1)[..., None]
        put(org, B * t + P[:, :] * (1 - t))
    # ---------------------------- 동체, 엔진 덮개, 세로 꼬리날개
    cam = np.array(json.load(open(ref + '/cam.json')))
    R, _ = cv2.Rodrigues(cam[:3])

    def right(p):
        c = (p * [-1, 1, 1]) @ R.T + cam[3:6]
        q = np.stack([640 + cam[6] * c[..., 0] / c[..., 2], 360 + cam[6] * c[..., 1] / c[..., 2]], -1)
        at = np.array([(309.2, 437.7), (717, 348), (201, 560), (104.1, 140.9), (452.6, 417.3), (87.3, 501.3), (786, 333)])
        dv = np.array([(33.8, -1.7), (0, 0), (-14, 17), (-1, -1), (15, -11), (-2, 4), (-2, 4)])
        w = 1 / (((q[..., None, :] - at) ** 2).sum(-1) + 900.0)
        return q + (w[..., None] * dv).sum(-2) / w.sum(-1)[..., None]
    for area in ('body', 'cowl', 'fin_l', 'fin_r'):
        org, u, v, p, n = body_like(area, None, 0)
        lf = (v >= 0) if area == 'body' else (u >= 0) if area == 'cowl' else np.full(u.shape, area == 'fin_l')
        ny = n[..., 1]
        pl = fit.side(p.reshape(-1, 3)).reshape(p.shape[:2] + (2,))
        pr = right(p)
        bri = np.clip(ny, -0.8, 1.0) * 0.10
        cs = {}
        for k, T in (('side', 0.375), ('right', 0.235)):                       # 밝기의 기준이 면의 방향에 따라 달라짐: 세 단계로 나눠 섞음
            lv = [look(classes(img[k], T + d), pl if k == 'side' else pr) for d in (-0.08, 0.0, 0.10)]
            i = np.interp(bri, (-0.08, 0.0, 0.10), (0, 1, 2))[..., None]
            cs[k] = np.where(i < 1, lv[0] * (1 - i) + lv[1] * i, lv[1] * (2 - i) + lv[2] * (i - 1))
        Ps = np.where(lf[..., None], cs['side'], cs['right'])
        ok = (Ps.min(-1) >= -1e-3) & (n[..., 0] > 0.30) & ~np.where(lf, boxes(pl, SIDE_HIDE), boxes(pr, RIGHT_HIDE))
        if area in ('body', 'cowl'):
            z, y = p[..., 2], p[..., 1]
            for a, b, w, h in MARKS:
                ok &= ~((np.abs(z - a) < w) & (np.abs(y - b) < h))
            ok &= ~((np.abs(v) < 0.52 * form.GIRTH) & (Ps[..., BL] > 0.2) & (area == 'body'))    # (어깨 위의 하늘색은 받침대가 비친 것)
            for z0 in (0.28, -0.25, -0.68, -1.13):
                ok &= np.hypot(z - z0, y - 0.388) > 0.22
            ok &= ~((np.hypot(z + 2.50, y - 0.355) < 0.21) & lf)
            ok &= (z > -7.62) & ~((z > 0.60) & (y > 0.52) & (z < 2.32))
            ok &= ~(~lf & (z > 1.45) & (z < 2.8) & (np.abs(y + 0.15) < 0.28))   # 오른쪽 배기관
            ok &= ~(~lf & (z > 2.30))
            # 위 그림
            pt = np.stack([1288 - p[..., 0] * np.where(lf, 1, -1) * 106.6, 87 + (form.PROP - z) * 107.6], -1)
            Pt = look(Ptop, pt)
            okt = (Pt.min(-1) >= -1e-3) & (ny > 0.42) & ~((z > 0.75) & (z < 2.34)) & (z > -6.55) & (np.abs(z - 2.74) > 0.10) & (z < 3.42)
            okt &= ~((z < 0.75) & (z > -1.72) & (p[..., 0] > 0.80))
            nz = cv2.GaussianBlur(np.random.default_rng(3).standard_normal(u.shape), (0, 0), 20)
            w = form.smooth(-0.03, 0.03, ny - 0.60 + nz / nz.std() * 0.11) * okt    # 두 그림이 만나는 줄은 물결 모양으로
            w = np.where(ok, w, okt * 1.0)[..., None]
            P = np.where(w > 0, Pt, 0) * w + np.where(ok[..., None], Ps, 0) * (1 - w)
            ok = ok | okt
            # 배: 하늘색
            blue = np.where(z > 1.6, -0.52 - 0.10 * form.smooth(1.6, 3.2, z), np.where(z > -4, -0.80, -0.80 + 0.0)) + 0.02 * np.sin(z * 2.3) + 0.0
            bot = form.ring(-4.0)[-1, 1]
            m = ny < -0.72
            P[m] = 0
            P[m, BL] = 1
            ok = ok | m
        else:
            P = Ps.copy()
            f, r = form._zf(np.clip(v, 0.6, 3.534)), form._zr(np.clip(v, 0.134, 3.534))
            ok &= (u < f - 0.05) & (u > r + 0.05) & (v > 0.2)
            for zz in (0.0, 0.32):
                ok &= np.abs(u - form.gap(v) - zz) > (0.05 if area == 'fin_l' else 0.13)
        if area == 'cowl':
            # 오른쪽은 가려서 안 보이므로 왼쪽 것을 앞뒤로 뒤집어 조금 돌려 씀. 아래는 하늘색
            deg = np.degrees(u / 0.768)
            ok &= lf & (P[..., BL] < 0.3)
            P = fill(P, ok)
            j = np.clip(((-u * 0.93 - 0.10 + 2.46) / C).astype(int), 0, u.shape[1] - 1)
            i = np.clip(((3.66 - (v - 2.70) - 2.55) / C).astype(int), 0, u.shape[0] - 1)
            P = np.where(lf[..., None] | (np.abs(deg) < 30)[..., None], P, P[i, j])
            m = np.abs(deg) > 138 + 2.5 * np.sin(v * 7)
            P[m] = 0
            P[m, BL] = 1
            ok = np.ones_like(ok)
        P = tidy(fill(P, ok))
        if area == 'body':
            # 배의 하늘색은 옆 그림에 보이는 줄 아래만(기수 쪽은 폭이 넓고 날개 뒤로는 가늘게), 그 위에 번진 것은 둘레의 색으로
            z, y = p[..., 2], p[..., 1]
            bot = form._tab(np.clip(z, -7.8, 2.76))[..., 1]
            m = y < bot + np.interp(z, [-7.8, -6.5, -1.3, 0.9, 1.4, 2.0, 2.7], [0.055, 0.062, 0.070, 0.070, 0.090, 0.13, 0.17]) + 0.010 * np.sin(z * 2.3) + 0.006 * np.sin(z * 6.1)
            bad = (P.argmax(-1) == BL) & ~m
            m |= (y > 0.95) & boxes(np.stack([p[..., 0] * np.where(lf, 1, -1), form.UP.z0 - z], -1), ROOTS)
            i = distance_transform_edt(bad | m, return_distances=False, return_indices=True)
            P[bad] = P[i[0][bad], i[1][bad]]
            P[m] = 0
            P[m, BL] = 1
        put(org, P)
    # 부드러운 값으로
    S = cv2.GaussianBlur(out, (0, 0), 2.4)
    return S


PAINT = np.array([(124, 154, 76), (168, 106, 56), (50, 53, 53), (84, 152, 178), (58, 68, 48)], float)


def show(S):
    w = np.maximum(S, 0) ** 8
    w /= w.sum(-1, keepdims=True)
    return (w @ PAINT)[..., ::-1]


if __name__ == '__main__':
    S = run(sys.argv[1])
    im = np.clip(S[..., [BK, BR, LG, BL]] * 255 + 0.5, 0, 255).astype(np.uint8)          # cv2는 BGRA 차례
    cv2.imwrite(sys.argv[2], im)
    if len(sys.argv) > 3:
        cv2.imwrite(sys.argv[3], show(S).astype(np.uint8))
    print('면적 비율: 연두 %.2f 갈색 %.2f 회흑 %.2f 하늘 %.2f 진녹 %.2f' % tuple(S.reshape(-1, 5).mean(0)))
