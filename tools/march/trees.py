"""최종장3 「두돈반 북진」의 나무: 붉은 소나무 셋, 전나무 둘, 넓은잎나무 둘, 어린나무와 덤불. 실물을 찍은 가지와 잎과 껍질(Poly Haven, CC0)을 오려
큰 가지 그림을 만들고(솔잎은 한 올씩 그림), 그것을 가지에 붙여 나무를 짓습니다. 멀리서 쓸 옆모습도 여기서 찍습니다.

    python trees.py <받은 곳(ph)> <넓은잎 사진이 있는 곳(plants)> <일하는 곳> <나올 곳> [atlas] [mesh] [far]

나오는 것: trees.webp(4096 x 2048, 빛깔과 투명도), far.webp(먼 나무의 옆모습: 윗줄 빛깔, 아랫줄 겉이 향하는 쪽과 그늘), 낮음에 쓰는 절반 크기 *_s.webp,
일하는 곳에 trees.npz(모양; pack.gd가 game의 tree_*.res로). 꼭짓점의 색: 빨강 하늘이 보이는 정도, 초록 빛깔의 결(껍질은 붉은 정도), 파랑 잎이면 1,
불투명도 바람에 흔들리는 정도. 크기는 모두 실제 미터.
"""
import math
import os
import sys
import time
import cv2
import numba as nb
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt

W, H = 4096, 2048
CELL = dict(pine1=(0, 0, 1024, 1024), pine2=(1024, 0, 1024, 1024), fir1=(2048, 0, 1024, 1024), fir2=(3072, 0, 1024, 1024),
            leaf1=(0, 1024, 1024, 1024), leaf2=(1024, 1024, 1024, 1024), bark1=(2048, 1024, 1024, 1024), bark2=(3072, 1024, 512, 1024),
            fern=(3584, 1024, 512, 512), tip=(3584, 1536, 512, 512))


# ---------------------------------------------------------------- 그림
def load(c, a):
    c = cv2.cvtColor(cv2.imread(c), cv2.COLOR_BGR2RGB).astype(np.float32) / 255
    m = cv2.imread(a, 0).astype(np.float32) / 255
    if m.shape != c.shape[:2]:
        m = cv2.resize(m, (c.shape[1], c.shape[0]))
    return np.dstack([c, np.clip((m - .30) / .45, 0, 1)])


def bleed(c, a, lim=.6):
    if not (a > lim).any():
        return c
    i = distance_transform_edt(a < lim, return_distances=False, return_indices=True)
    return c[i[0], i[1]]


def cut(im, x, y, w, h, only=None, pad=4):
    """그림에서 한 가지를 오려 냄(only: 그 자리에 이어진 것만)."""
    x0, y0 = max(0, x - pad), max(0, y - pad)
    q = im[y0:y + h + pad, x0:x + w + pad].copy()
    if only is not None:
        m = (q[..., 3] > .35).astype(np.uint8)
        m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
        k, l, s, _ = cv2.connectedComponentsWithStats(m, connectivity=8)
        i = 1 + int(np.argmax(s[1:, 4]))
        q[..., 3] *= cv2.dilate((l == i).astype(np.uint8), np.ones((5, 5), np.uint8))
    q[..., :3] = bleed(q[..., :3], q[..., 3])
    return q


class Card:
    """그림 한 칸: 뒤에서 앞으로 붙여 나감."""
    def __init__(self, w, h, k=2):
        self.w, self.h, self.k = w, h, k
        self.im = np.zeros((h * k, w * k, 4), np.float32)

    def put(self, q, x, y, size, ang, tint=(1, 1, 1), root=(.5, 1.0), flip=False):
        k = self.k
        h, w = q.shape[:2]
        s = size * k / h
        c, n = math.cos(ang), math.sin(ang)
        f = -1.0 if flip else 1.0
        M = np.array([[c * s * f, -n * s], [n * s * f, c * s]])
        t = np.array([x * k, y * k]) - M @ np.array([root[0] * w, root[1] * h])
        src, m3 = q, np.hstack([M, t[:, None]]).astype(np.float32)
        if s < .5:
            z = max(s * 1.6, .1)
            src = cv2.resize(q, None, fx=z, fy=z, interpolation=cv2.INTER_AREA)
            m3 = np.hstack([M / z, t[:, None]]).astype(np.float32)
            h, w = src.shape[:2]
        # 놓일 네모 안에서만 (큰 칸에 작은 조각 수천 개를 붙이므로)
        cor = (m3[:, :2] @ np.array([[0, w, 0, w], [0, 0, h, h]])) + m3[:, 2:]
        x0, y0 = np.floor(cor.min(1)).astype(int) - 1
        x1, y1 = np.ceil(cor.max(1)).astype(int) + 2
        x0, y0, x1, y1 = max(0, x0), max(0, y0), min(self.w * k, x1), min(self.h * k, y1)
        if x1 <= x0 or y1 <= y0:
            return
        m3[0, 2] -= x0
        m3[1, 2] -= y0
        P = src.copy()
        P[..., :3] = P[..., :3] * np.array(tint, np.float32) * P[..., 3:]
        o = cv2.warpAffine(P, m3, (x1 - x0, y1 - y0), flags=cv2.INTER_LINEAR)
        d = self.im[y0:y1, x0:x1]
        d[:] = d * (1 - o[..., 3:]) + o

    def stick(self, pts, r0, r1, col):
        k = self.k
        p = np.array(pts, float) * k
        for i in range(len(p) - 1):
            r = (r0 + (r1 - r0) * i / max(1, len(p) - 1)) * k
            cv2.line(self.im, tuple(int(v * 16) for v in p[i]), tuple(int(v * 16) for v in p[i + 1]), tuple(float(v) for v in col) + (1.0,), max(1, int(round(2 * r))), cv2.LINE_AA, 4)

    def needles(self, x, y, ang, rng, n, long, wide, base, tip, thick=1):
        """솔잎 한 다발: 가지 끝에서 앞으로 벌어진 바늘 n올. 밑은 어둡고 끝은 밝음."""
        k = self.k
        for i in range(n):
            f = rng.uniform(-1, 1)
            a = ang + f * wide * (1 + .15 * rng.normal())
            back = rng.uniform(0, .55) * long * .55
            ox, oy = x - math.sin(ang) * back, y + math.cos(ang) * back
            l = long * rng.uniform(.72, 1.08) * (1 - .18 * abs(f))
            bend = rng.normal(0, .10) + .05 * f
            g = rng.uniform(.78, 1.2)
            hue = rng.uniform(-.03, .03)
            p = (ox, oy)
            for j in range(3):
                a2 = a + bend * j
                q = (p[0] + math.sin(a2) * l / 3, p[1] - math.cos(a2) * l / 3)
                c = (np.array(base) * (1 - (j + .5) / 3) + np.array(tip) * (j + .5) / 3) * g
                cv2.line(self.im, (int(p[0] * k * 16), int(p[1] * k * 16)), (int(q[0] * k * 16), int(q[1] * k * 16)), (float(c[0] + hue), float(c[1]), float(c[2] - hue * .5), 1.0), thick, cv2.LINE_AA, 4)
                p = q

    def out(self):
        q = cv2.resize(self.im, (self.w, self.h), interpolation=cv2.INTER_AREA)
        a = np.clip(q[..., 3], 0, 1)
        c = q[..., :3] / np.maximum(a, 1e-4)[..., None]
        return np.dstack([bleed(np.clip(c, 0, 1), a), a])


def pine_pad(tw, seed, n=11):
    """솔가지 한 아름(1.5 m 네모)을 위에서 본 것: 가지가 갈라지고, 잔가지 끝마다 솔잎 다발. 다발과 다발 사이는 비어서 하늘이 보인다
    (빽빽하게 채웠더니 게임에서 가지가 초록 판으로 보였다)."""
    r = np.random.default_rng(seed)
    C = Card(1024, 1024)
    T = np.linspace(0, 1, 16)
    ax = np.stack([512 + 46 * np.sin(T * 2.6 + seed), 1016 - 860 * T], 1)
    on = lambda t: np.array([np.interp(t, T, ax[:, 0]), np.interp(t, T, ax[:, 1])])
    W, G = [], []                                               # 잔가지, 솔잎 다발 (x, y, 쪽, 나이)
    for i in range(n):
        t = .10 + .80 * i / (n - 1) + r.uniform(-.02, .02)
        p = on(t)
        sd = 1 if i % 2 else -1
        a = sd * r.uniform(.72, 1.05) * (1.12 - .45 * t)
        L = (455 * (1 - t) ** .55 + 40) * r.uniform(.80, 1.05)
        m = p + np.array([math.sin(a * .92), -math.cos(a * .92)]) * L * .5
        e = m + np.array([math.sin(a * .74), -math.cos(a * .74)]) * L * .5
        W.append(([p, (p + 2 * m + e) / 4 + r.normal(0, 4, 2), e], 3.8, 1.8))
        G.append((*e, a * .74, 0))
        k = max(2, int(L / 74))
        for j in range(k):                                      # 곁가지의 잔가지: 번갈아 양쪽으로
            f = (j + .55) / (k + .25)
            c = (1 - f) ** 2 * p + 2 * f * (1 - f) * m + f * f * e
            b2 = a * (1 - .25 * f) + (1 if j % 2 else -1) * r.uniform(.55, .95)
            l = r.uniform(62, 118) * (1.1 - .35 * f)
            q = c + np.array([math.sin(b2), -math.cos(b2)]) * l
            W.append(([c, q], 2.3, 1.2))
            G.append((*q, b2, 0))
            if r.random() < .45:
                G.append((*(c * .45 + q * .55), b2 + r.normal(0, .25), 1))
    for t in (.50, .66, .80, .91, 1.0):
        x = on(t)
        sd = r.choice([-1, 1])
        b2 = r.normal(0, .22) + (sd * .55 if t < 1 else 0)
        q = x + np.array([math.sin(b2), -math.cos(b2)]) * r.uniform(24, 70)
        W.append(([x, q], 2.4, 1.3))
        G.append((*q, b2, 0))
    lay = r.permutation(len(G))
    cut_ = int(len(G) * .42)
    for w, (part, dark) in enumerate(((lay[:cut_], .62), (lay[cut_:], 1.02))):
        if w == 1:
            C.stick(ax, 6.6, 2.4, (.235, .17, .125))
        for k_, (pts, r0, r1) in enumerate(W):
            if k_ % 2 == w:
                C.stick(pts, r0, r1, (.245, .18, .13))
        for i in part:
            x, y, a, old = G[i]
            g = dark * r.uniform(.84, 1.16) * (.80 if old else 1)
            yl = r.uniform(0, 1) ** 3
            base = np.array([.105, .145, .070]) * g
            tip = (np.array([.285, .365, .165]) * (1 - yl) + np.array([.39, .43, .19]) * yl) * g
            # 다발 하나: 앞으로 벌어진 바늘과, 그 뒤 가지를 따라 난 성긴 바늘
            C.needles(x, y, a, r, int(r.integers(34, 46)) if not old else 20, r.uniform(66, 92), .92 if not old else 1.15, base, tip, 2)
            d = np.array([math.sin(a), -math.cos(a)])
            C.needles(x - d[0] * 34, y - d[1] * 34, a, r, 16, r.uniform(60, 78), 1.05, base * .9, tip * .9, 2)
    return C.out()


def fir_bough(tw, seed):
    """전나무 가지 하나(길이 1.8 m, 너비 1.5 m)를 위에서 본 것: 곧은 축의 양쪽에 잔가지가 층층이, 잔가지마다 실물 가지 조각.
    잔가지와 잔가지 사이는 틈이 보인다(메우면 게임에서 가지가 초록 판이 된다)."""
    r = np.random.default_rng(seed)
    C = Card(1024, 1024)
    T = np.linspace(0, 1, 16)
    ax = np.stack([512 + 16 * np.sin(T * 3 + seed), 1018 - 950 * T], 1)
    P = []
    n = 12
    for i in range(n):
        t = .05 + .86 * i / (n - 1)
        for sd in (-1, 1):
            p = np.array([np.interp(t, T, ax[:, 0]), np.interp(t, T, ax[:, 1])]) + [0, sd * 16 + r.uniform(-10, 10)]
            a = sd * r.uniform(.80, 1.0) * (1.06 - .30 * t)
            L = (450 * (1 - t) ** .72 * (.55 + .45 * min(1, t * 5)) + 66) * r.uniform(.74, 1.06)
            P.append((p, a, L, t))
    for w, dark in enumerate((.50, 1.0)):
        if w == 1:
            C.stick(ax, 7, 2.2, (.25, .19, .13))
        for p, a, L, t in P:
            k = max(2, int(L / 84))
            d = np.array([math.sin(a), -math.cos(a)])
            if w == 1:
                C.stick([p, p + d * L * .9], 2.8, 1.2, (.25, .19, .13))
            for j in range(k):
                f = (j + (.15 if w == 1 else .55)) / k
                if w == 0 and r.random() < .35:
                    continue
                q = p + d * L * f * .94 + r.normal(0, 5, 2)
                g = dark * r.uniform(.84, 1.16) * (.86 + .24 * f)
                C.put(tw[r.integers(len(tw))], q[0], q[1], r.uniform(128, 176) * (1.10 - .28 * t), a * (1 - .12 * f) + r.normal(0, .18), (g * .98, g * 1.02, g * .92), (.5, .97), r.random() < .5)
        for t in np.linspace(.12, 1, 11):
            g = dark * r.uniform(.9, 1.1)
            C.put(tw[r.integers(len(tw))], np.interp(t, T, ax[:, 0]), np.interp(t, T, ax[:, 1]) + 50, 160 * (1.05 - .25 * t), r.normal(0, .16), (g, g * 1.03, g * .92), (.5, .97), r.random() < .5)
    return C.out()


def leaf_twig(lv, seed, n, size, tint, stem=(.25, .21, .155)):
    """잎가지 하나(1.5 m 네모): 휘어 오르는 대 하나에서 잔가지가 어긋나게 나오고, 잔가지마다 잎이 어긋나게 붙음. 잎 사이로 하늘이 보인다."""
    r = np.random.default_rng(seed)
    C = Card(1024, 1024)
    T = np.linspace(0, 1, 16)
    ax = np.stack([512 + 60 * np.sin(T * 2.4 + seed * 1.7), 1020 - 860 * T], 1)
    on = lambda t: np.array([np.interp(t, T, ax[:, 0]), np.interp(t, T, ax[:, 1])])
    tw = [(ax, 0.0, 860, .30)]
    for i in range(n):
        t = .14 + .80 * i / (n - 1) + r.uniform(-.02, .02)
        sd = 1 if i % 2 else -1
        a = sd * r.uniform(.66, 1.02) * (1.12 - .40 * t)
        L = (470 * (1 - t) ** .62 * (.62 + .38 * min(1, t * 4)) + 70) * r.uniform(.78, 1.08)
        p = on(t)
        m = p + np.array([math.sin(a), -math.cos(a)]) * L * .5
        e = m + np.array([math.sin(a * .70), -math.cos(a * .70)]) * L * .5
        q = np.array([(1 - f) ** 2 * p + 2 * f * (1 - f) * m + f * f * e for f in np.linspace(0, 1, 9)])
        tw.append((q, a, L, .12))
        for j in range(int(L / 150)):                            # 더 잔 가지
            f = r.uniform(.25, .8)
            c = (1 - f) ** 2 * p + 2 * f * (1 - f) * m + f * f * e
            b = a + (1 if j % 2 else -1) * r.uniform(.5, .9)
            l = r.uniform(90, 170)
            tw.append((np.array([c, c + np.array([math.sin(b), -math.cos(b)]) * l]), b, l, .15))
    leaves = []
    for q, a, L, f0 in tw:
        seg = np.cumsum(np.r_[0, np.linalg.norm(np.diff(q, axis=0), axis=1)])
        k = max(2, int(L / (size * .62)))
        for j in range(k + 1):
            f = f0 + (1 - f0) * j / k
            x, y = np.interp(f * seg[-1], seg, q[:, 0]), np.interp(f * seg[-1], seg, q[:, 1])
            f2 = min(1, f + .05)
            d = math.atan2(np.interp(f2 * seg[-1], seg, q[:, 0]) - np.interp((f2 - .05) * seg[-1], seg, q[:, 0]), -(np.interp(f2 * seg[-1], seg, q[:, 1]) - np.interp((f2 - .05) * seg[-1], seg, q[:, 1])))
            leaves.append((x, y, d + (0 if j == k else (1 if j % 2 else -1) * r.uniform(.6, 1.25)), r.uniform(.72, 1.18)))
    lay = r.permutation(len(leaves))
    for w, (part, dark) in enumerate(((lay[:int(len(lay) * .45)], .58), (lay[int(len(lay) * .45):], 1.0))):
        if w == 1:
            for q, a, L, f0 in tw:
                C.stick(q, 1.0 + L / 210, .9 + L / 900, stem)
        for i in part:
            x, y, a, k = leaves[i]
            g = dark * r.uniform(.78, 1.22)
            yl = r.random() ** 5 * .5
            C.put(lv[r.integers(len(lv))], x, y, size * k, a, (g * tint[0] * (1 + yl), g * tint[1], g * tint[2] * (1 - yl * .5)), (.5, .98), r.random() < .5)
    return C.out()


def fern_frond(seed):
    """고사리 잎 하나(세로로 선 칸): 가운데 줄기 양쪽으로 깃꼴 조각이 마주나고, 조각마다 다시 잘게 갈라짐. 밑에서 3분의 1쯤이 가장 넓음."""
    r = np.random.default_rng(seed)
    k = 3
    im = np.zeros((512 * k, 512 * k, 4), np.float32)
    n = 30
    for w, g0 in enumerate((.62, 1.0)):
        for i in range(n):
            t = .09 + .90 * i / (n - 1)
            y = 508 - 496 * t
            wide = 232 * (min(1, t / .30) ** .7) * (1 - t) ** .62 + 5
            for sd in (-1, 1):
                if (i + (sd > 0)) % 2 != w and w == 0:
                    continue
                a = sd * (1.42 - .50 * t + r.normal(0, .04))
                L = wide * r.uniform(.92, 1.06)
                m = max(4, int(L / 9))
                g = g0 * r.uniform(.84, 1.16)
                for j in range(m + 1):                               # 깃꼴 조각의 조각
                    f = j / m
                    b = a - sd * .30 * f * f
                    x0, y0 = 256 + math.sin(b) * L * f, y - math.cos(b) * L * f
                    l = (30 * (1 - f) ** .8 + 5) * (.55 + .45 * (1 - t))
                    for q in (-1, 1):
                        c = b + q * 1.05
                        x1, y1 = x0 + math.sin(c) * l, y0 - math.cos(c) * l
                        col = np.array([.235, .40, .125]) * g * (.80 + .35 * f) + np.array([.05, .03, 0]) * r.random()
                        cv2.line(im, (int(x0 * k * 16), int(y0 * k * 16)), (int(x1 * k * 16), int(y1 * k * 16)), (*[float(v) for v in col], 1.0), max(1, int(k * 4.6 * (1 - .5 * f))), cv2.LINE_AA, 4)
                e = (256 + math.sin(a - sd * .30) * L, y - math.cos(a - sd * .30) * L)
                cv2.line(im, (int(256 * k * 16), int(y * k * 16)), (int(e[0] * k * 16), int(e[1] * k * 16)), (.27 * g, .38 * g, .14 * g, 1.0), k, cv2.LINE_AA, 4)
    cv2.line(im, (256 * k, 511 * k), (256 * k, 14 * k), (.33, .34, .15, 1.0), 3 * k, cv2.LINE_AA)
    q = cv2.resize(im, (512, 512), interpolation=cv2.INTER_AREA)
    a = np.clip(q[..., 3], 0, 1)
    return np.dstack([bleed(np.clip(q[..., :3] / np.maximum(a, 1e-4)[..., None], 0, 1), a), a])


def parts(im, op, least):
    m = (im[..., 3] > .5).astype(np.uint8)
    if op:
        m = cv2.morphologyEx(m, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (op, op)))
    k, l, s, _ = cv2.connectedComponentsWithStats(m, connectivity=4)
    o = []
    for i in range(1, k):
        if s[i][4] > least:
            q = im.copy()
            q[..., 3] *= cv2.dilate((l == i).astype(np.uint8), np.ones((3, 3), np.uint8))
            o.append(cut(q, *s[i][:4]))
    return o


def upright(q):
    ys, xs = np.nonzero(q[..., 3] > .5)
    p = np.stack([xs, ys], 1).astype(float)
    c = p.mean(0)
    _, v = np.linalg.eigh(np.cov((p - c).T))
    a = math.atan2(v[0, 1], v[1, 1])
    h = int(math.hypot(*q.shape[:2])) + 4
    M = cv2.getRotationMatrix2D((float(c[0]), float(c[1])), -math.degrees(a), 1.0)
    M[:, 2] += [h / 2 - c[0], h / 2 - c[1]]
    P = q.copy()
    P[..., :3] *= P[..., 3:]
    o = cv2.warpAffine(P, M, (h, h))
    y, x = np.nonzero(o[..., 3] > .3)
    o = o[y.min():y.max() + 1, x.min():x.max() + 1]
    o[..., :3] /= np.maximum(o[..., 3:], 1e-3)
    return o


def bark(c, h, w, hh, mean):
    """껍질: 빛깔과, 불투명도 자리에 도드라진 높이."""
    c = cv2.cvtColor(cv2.imread(c), cv2.COLOR_BGR2RGB).astype(np.float32) / 255
    d = cv2.imread(h, 0).astype(np.float32) / 255
    c, d = cv2.resize(c, (w, hh), interpolation=cv2.INTER_AREA), cv2.resize(d, (w, hh), interpolation=cv2.INTER_AREA)
    c = c / c.mean((0, 1)) * np.array(mean, np.float32)
    lo, hi = np.percentile(d, 1), np.percentile(d, 99)
    return np.dstack([np.clip(c, 0, 1), np.clip((d - lo) / max(hi - lo, 1e-3), 0, 1)])


def atlas(ph, old):
    P = ph + '/plants/'
    pt = load(P + 'pine_tree_01/twig_diff.jpg', P + 'pine_tree_01/twig_alpha.png')
    s1, s2 = cut(pt, 72, 90, 378, 815), cut(pt, 1334, 700, 584, 361)
    tw = [s1[:int(s1.shape[0] * .80)], np.rot90(s2, 1).copy()]
    ft = load(P + 'fir_tree_01/twig_diff.jpg', P + 'fir_tree_01/twig_alpha.png')
    fir = [cut(ft, *b, only=1) for b in ((387, 95, 491, 543), (1336, 82, 585, 673), (625, 819, 695, 769), (1298, 926, 663, 774), (1010, 532, 282, 287))]
    lv = [upright(q) for q in parts(load(old + '/tree_small_02/leaves_diff.jpg', old + '/tree_small_02/leaves_alpha.png'), 13, 2500) if q.shape[0] < 220 and q.shape[1] < 260]
    A = np.zeros((H, W, 4), np.float32)

    def cell(n, im):
        x, y, w, h = CELL[n]
        A[y:y + h, x:x + w] = im if im.shape[:2] == (h, w) else cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)
    from concurrent.futures import ThreadPoolExecutor as Ex
    jobs = dict(pine1=lambda: pine_pad(tw, 1), pine2=lambda: pine_pad(tw, 2, 12), fir1=lambda: fir_bough(fir, 3), fir2=lambda: fir_bough(fir, 4),
                leaf1=lambda: leaf_twig(lv, 5, 11, 84, (.86, .98, .66)), leaf2=lambda: leaf_twig(lv, 6, 13, 70, (.78, .92, .62)))
    with Ex(4) as ex:
        for n, q in zip(jobs, ex.map(lambda f: f(), jobs.values())):
            cell(n, q)
    # 솔잎 뭉치 하나(어린 소나무와 가지 끝)
    r, C = np.random.default_rng(9), Card(512, 512)
    C.stick([(256, 508), (256, 250)], 6, 4, (.26, .19, .12))
    for w, g in enumerate((.5, .78, 1.05)):
        for j in range(16):
            C.needles(256 + r.normal(0, 5), 480 - 24 * j, r.normal(0, .75) * (1 - j / 22), r, 46, 180, .62, np.array([.10, .155, .06]) * g, np.array([.30, .41, .14]) * g, 2)
    cell('tip', C.out())
    cell('fern', fern_frond(12))
    cell('bark1', bark(ph + '/surfaces/pine_bark/diff.jpg', ph + '/surfaces/pine_bark/disp.jpg', 1024, 1024, (.43, .38, .34)))
    cell('bark2', bark(P + 'fir_tree_01/bark_diff.jpg', P + 'fir_tree_01/bark_disp.jpg', 512, 1024, (.42, .40, .36)))
    return np.clip(A, 0, 1)


# ---------------------------------------------------------------- 모양
def unit(v):
    return v / max(1e-9, np.linalg.norm(v))


class Mesh:
    def __init__(self):
        self.v, self.n, self.t, self.c, self.i, self.k = [], [], [], [], [], 0

    def add(self, v, n, t, c, i):
        self.v.append(np.asarray(v, float)); self.n.append(np.asarray(n, float)); self.t.append(np.asarray(t, float)); self.c.append(np.asarray(c, float))
        self.i.append(np.asarray(i, int) + self.k)
        self.k += len(v)

    def done(self):
        return [np.concatenate(q) for q in (self.v, self.n, self.t, self.c, self.i)]


def uvc(n, s, t):
    x, y, w, h = CELL[n]
    e = 3.0
    return np.stack([(x + e + (w - 2 * e) * np.asarray(s)) / W, (y + e + (h - 2 * e) * (1 - np.asarray(t))) / H], -1)


def limb(M, pts, r0, r1, cell, red0, red1, n=8, sway=(0, 0), bell=0.0, span=None):
    """줄기와 가지. red: 껍질의 붉은 정도(밑과 끝). bell: 밑동이 벌어지는 정도."""
    p = np.array(pts, float)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    d = np.gradient(p, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    u = np.cross(d[0], [0, 0, 1.0])
    if np.linalg.norm(u) < .1:
        u = np.cross(d[0], [1.0, 0, 0])
    a = np.arange(n + 1) / n * 2 * math.pi
    V, N, T, C = [], [], [], []
    for i in range(len(p)):
        u = u - d[i] * (u @ d[i])
        u /= np.linalg.norm(u)
        w = np.cross(d[i], u)
        f = L[i] / L[-1]
        r = r0 + (r1 - r0) * f ** .9
        r *= 1 + bell * math.exp(-L[i] / .35)
        nn = np.cos(a)[:, None] * u + np.sin(a)[:, None] * w
        V.append(p[i] + r * nn)
        N.append(nn)
        # 무늬는 반 바퀴 돌고 되돌아온다: 되돌아오는 자리가 꼭짓점이어야 줄이 안 생긴다 (홀수 각이면 한 바퀴에 한 번)
        s = np.abs(((a / math.pi) % 2) - 1) if n % 2 == 0 else a / (2 * math.pi)
        v = (i % 2) if span is None else 1 - abs(1 - (L[i] / span) % 2)
        T.append(uvc(cell, s, np.full(n + 1, float(v))))
        C.append(np.tile([1.0, red0 + (red1 - red0) * f, 0.0, sway[0] + (sway[1] - sway[0]) * f], (n + 1, 1)))
    I = []
    for i in range(len(p) - 1):
        for j in range(n):
            q = i * (n + 1) + j
            I += [[q, q + 1, q + n + 2], [q, q + n + 2, q + n + 1]]
    M.add(np.concatenate(V), np.concatenate(N), np.concatenate(T), np.concatenate(C), I)


def card(M, o, up, side, w, h, cell, puff, hue, sway, bow=.10, nu=1, nv=2, roof=0.0, flip=False):
    """잎이 그려진 판 하나: 뿌리 o에서 up 쪽으로. bow: 끝이 처지는 만큼, roof: 양옆이 처지는 만큼, puff(p): 그 자리의 법선."""
    up, side = unit(up), unit(side)
    f = np.cross(side, up)
    if f[1] < 0:
        f = -f
    S, T = np.meshgrid(np.linspace(0, 1, nu + 1), np.linspace(0, 1, nv + 1))
    S, T = S.ravel(), T.ravel()
    P = o + side * ((S - .5) * w)[:, None] + up * (T * h)[:, None] + f * ((bow * h * (.25 * np.sin(T * math.pi) - T * T) - roof * w * np.abs(2 * S - 1) ** 1.5))[:, None]
    nn = np.array([puff(x) for x in P])
    C = np.stack([np.ones(len(P)), np.full(len(P), hue), np.ones(len(P)), sway * (.35 + .65 * T)], 1)
    I = []
    for j in range(nv):
        for i in range(nu):
            q = j * (nu + 1) + i
            I += [[q, q + 1, q + nu + 2], [q, q + nu + 2, q + nu + 1]]
    M.add(P, nn, uvc(cell, 1 - S if flip else S, T), C, I)


@nb.njit(parallel=True, fastmath=True)
def _sky(P, D, lo, cell, dirs, w):
    """점마다 하늘이 얼마나 보이는지: 잎의 빽빽함 D(칸)을 여러 쪽으로 뚫고 나가며 잼."""
    out = np.zeros(len(P))
    nx, ny, nz = D.shape
    for a in nb.prange(len(P)):
        t = 0.0
        for k in range(len(dirs)):
            x, y, z = (P[a] - lo) / cell
            s = 0.0
            x += dirs[k, 0] * .8; y += dirs[k, 1] * .8; z += dirs[k, 2] * .8
            while 0 <= x < nx and 0 <= y < ny and 0 <= z < nz:
                s += D[int(x), int(y), int(z)]
                x += dirs[k, 0]; y += dirs[k, 1]; z += dirs[k, 2]
            t += w[k] * math.exp(-s)
        out[a] = t
    return out


def shade(m, leafy=1.0):
    """나무 스스로의 그늘을 꼭짓점의 빨강에."""
    v, n, t, c, i = m
    lo, hi = v.min(0) - .2, v.max(0) + .2
    cell = max((hi - lo).max() / 56, .12)
    sz = np.ceil((hi - lo) / cell).astype(int) + 1
    D = np.zeros(sz)
    tri = v[i]
    ar = np.linalg.norm(np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]), axis=1) / 2
    leaf = c[i[:, 0], 2]
    for a, b in ((1 / 3, 1 / 3), (.6, .2), (.2, .6), (.2, .2)):
        q = tri[:, 0] * (1 - a - b) + tri[:, 1] * a + tri[:, 2] * b
        k = ((q - lo) / cell).astype(int)
        np.add.at(D, tuple(k.T), ar / 4 * np.where(leaf > .5, .60, .5) / cell ** 2 * leafy)
    r = np.random.default_rng(3)
    d = []
    for _ in range(26):
        x = r.normal(size=3)
        x /= np.linalg.norm(x)
        if x[1] < -.25:
            x[1] *= -1
        d.append(x)
    d = np.array(d)
    w = np.clip(d[:, 1] * .8 + .45, .1, None)
    o = _sky(v + n * .06, D * .55, lo, cell, d, w / w.sum())
    c[:, 0] = np.clip(.10 + .95 * o ** .85, 0, 1)
    return m


def pine(seed, fine):
    """소나무: 길고 붉은 줄기, 위쪽에 구름처럼 층진 가지."""
    r = np.random.default_rng(seed)
    M = Mesh()
    H_ = r.uniform(15.5, 18.5)
    lean, bend, ph = r.uniform(-.7, .7, 2), r.uniform(-.32, .32, 2), r.uniform(0, 6, 2)
    tr = lambda t: np.array([lean[0] * t * t + bend[0] * (math.sin(t * 5 + ph[0]) - math.sin(ph[0])), t * H_ * .94, lean[1] * t * t + bend[1] * (math.sin(t * 5 + ph[1]) - math.sin(ph[1]))])
    R0 = r.uniform(.17, .215)
    limb(M, [tr(t) - [0, .25 * (t == 0), 0] for t in np.linspace(0, 1, 18 if fine else 7)], R0, R0 * .20, 'bark1', .05, 1.0, 12 if fine else 6, (0, .22), .55, None if fine else 2.67)
    lo = r.uniform(.50, .58)
    n = int(r.integers(17, 21))
    pads = []
    a0 = r.uniform(0, 6.28)
    if fine:                                                    # 죽은 아랫가지
        for i in range(9):
            t = r.uniform(.22, lo)
            a = r.uniform(0, 6.28)
            l = r.uniform(.35, 1.1)
            o = tr(t)
            d = np.array([math.cos(a), r.uniform(-.25, .25), math.sin(a)])
            limb(M, [o, o + d * l * .5 + [0, .02, 0], o + d * l + [0, -.08 * l, 0]], .018, .005, 'bark1', .3, .1, 4, (0, .2))
    for i in range(n):
        q = (i + r.uniform(.1, .8)) / n
        t = lo + (1 - lo) * q
        o = tr(min(t, .985))
        a = a0 + i * 2.4 + r.uniform(-.4, .4)
        reach = (3.35 * math.sqrt(max(.05, 1.03 - q)) * (.62 + .38 * min(1, q * 4))) * r.uniform(.62, 1.06)
        dr = np.array([math.cos(a), 0, math.sin(a)])
        up = (.10 + .55 * q) * reach * r.uniform(.5, 1.1)
        side = np.cross(dr, [0, 1, 0]) * r.normal(0, .30)
        m = o + dr * reach * .5 + [0, up * .22, 0] + side
        e = o + dr * reach + [0, up, 0] + side * .6
        if fine:
            limb(M, [o, o * .72 + m * .28 + [0, -.02, 0], m, (m + e) / 2 + side * .25 + [0, .03, 0], e], R0 * (.36 - .14 * q), .012, 'bark1', .8, .45, 6, (.1, .55))
        else:
            limb(M, [o, m, e], R0 * (.34 - .14 * q), .012, 'bark1', .8, .45, 3, (.1, .55))
        k = 2 + int(reach > 1.5) + int(reach > 2.1) + int(reach > 2.7)
        for j in range(k):
            f = .36 + .66 * j / max(1, k - 1)
            c = (1 - f) ** 2 * o + 2 * f * (1 - f) * m + f * f * e
            if 0 < j < k - 1 or k == 2:                          # 곁가지
                sd = 1 if (i + j) % 2 else -1
                b = a + sd * r.uniform(.7, 1.1)
                l = r.uniform(.45, .85)
                c2 = c + np.array([math.cos(b), r.uniform(.05, .35), math.sin(b)]) * l
                if fine:
                    limb(M, [c, (c + c2) / 2 - [0, .02, 0], c2], .020, .008, 'bark1', .6, .4, 4, (.3, .6))
                pads.append((c2, r.uniform(.62, .84), b))
            pads.append((c + [r.normal(0, .12), .05 + r.uniform(0, .10), r.normal(0, .12)], r.uniform(.66, .94) * (1.12 - .30 * abs(f - .8)), a))
    for t, x, z, R in ((1.0, 0, 0, .78), (.965, .30, .12, .82), (.945, -.28, -.2, .84), (.92, .1, -.35, .84)):
        pads.append((tr(t) + [x, .14, z], R, r.uniform(0, 6.28)))
    C = np.array([p[0] for p in pads])
    mid = C.mean(0) - [0, .8, 0]
    span = np.linalg.norm(C - mid, axis=1).max()
    if not fine:
        pads = [p for i, p in enumerate(pads) if i % 2 == 0 or p[1] > .80]
    for c, R, a in pads:
        z = 1.0 if fine else 1.28
        hue = r.uniform(.25, .75)

        def puff(x):
            return unit(unit((x - c) * [1, 1.8, 1]) * .55 + (x - mid) / span * [.55, .35, .55] + [0, .55, 0])
        k = 7 if fine else 3
        for j in range(k):                                      # 둘레로 벌어진 판
            b = a + j * 2 * math.pi / k + r.uniform(-.3, .3)
            d = np.array([math.cos(b), r.uniform(-.02, .50), math.sin(b)])
            s = np.cross(d, [0, 1.0, 0]) + r.normal(0, .20, 3)
            h = R * r.uniform(1.30, 1.65) * z
            card(M, c - unit(d) * h * .30 + [0, r.uniform(-.06, .10), 0], d, s, h * 1.02, h, 'pine1' if r.random() < .5 else 'pine2', puff, hue, .75, .12, 1, 2 if fine else 1, 0, r.random() < .5)
        for j in range(2 if fine else 1):                        # 옆에서 볼 때의 두께
            b = r.uniform(0, 6.28)
            d = np.array([math.cos(b) * .50, 1.0, math.sin(b) * .50])
            h = R * r.uniform(1.0, 1.25) * z
            card(M, c - [0, R * .28, 0], d, np.array([math.cos(b + 1.5), 0, math.sin(b + 1.5)]), h * 1.3, h, 'pine2', puff, hue, .75, .04, 1, 1, 0, r.random() < .5)
    return shade(M.done())


def fir(seed, fine, tall=None, low=.07):
    """전나무: 곧은 줄기에 층층이 처진 가지, 원뿔 모양."""
    r = np.random.default_rng(seed)
    M = Mesh()
    H_ = tall or r.uniform(13.5, 16.5)
    R0 = H_ * .0125
    tr = lambda t: np.array([.12 * math.sin(t * 3 + seed), t * H_, .10 * math.sin(t * 2.4 + 2 * seed)])
    limb(M, [tr(t) - [0, .2 * (t == 0), 0] for t in np.linspace(0, 1, 14 if fine else 5)], R0, .012, 'bark2', .1, .2, 10 if fine else 4, (0, .15), .5, None if fine else 2.0)
    n = int((172 if fine else 84) * (H_ / 15) ** .6)
    big = H_ * .180
    for i in range(n):                                            # 가지는 층이 지지 않게 줄기를 빙 돌아 오름
        q = ((i + r.uniform(0, 1)) / n) ** 1.05
        t = low + (.985 - low) * q
        o = tr(t)
        a = i * 2.39996 + r.uniform(-.35, .35)
        L = (big * (1 - q) ** .78 * (.70 + .30 * min(1, q * 7)) + .20 * H_ / 15) * r.uniform(.74, 1.14)
        tilt = -.34 + .95 * q ** 1.2 + r.uniform(-.13, .13)       # 아래는 처지고 위는 들림
        d = np.array([math.cos(a), tilt, math.sin(a)])
        s = np.array([-math.sin(a), r.normal(0, .22), math.cos(a)])
        hue = r.uniform(.15, .85)
        c0 = np.array([o[0], o[1] - .15, o[2]])

        def puff(x):
            h = (x - c0) * [1, 0, 1]
            return unit(unit(h) * .80 + [0, .62, 0])
        card(M, o, d, s, L * (.86 if fine else 1.05), L * 1.04, 'fir1' if r.random() < .5 else 'fir2', puff, hue, .55 * (.4 + .6 * q), .22 * (1 - q * .7), 2, 3 if fine else 2, .30, r.random() < .5)
        if q < .95 and (fine or i % 3 == 0):                      # 가지 밑으로 늘어진 잔가지: 옆에서 본 두께
            card(M, o + d * L * .18 + [0, .04, 0], d + [0, -.22, 0], np.array([0, 1.0, 0]) + s * r.uniform(-.7, .7), L * .56, L * .80, 'fir2', puff, hue * .8, .5, .14, 1, 2 if fine else 1, 0, r.random() < .5)
    for j in range(3):
        a = j * 2.1
        card(M, tr(.955), [0, 1.0, 0], [math.cos(a), 0, math.sin(a)], .42 * H_ / 15, .88 * H_ / 15, 'fir1', lambda x: np.array([0, 1.0, 0]), .6, .4, 0)
    return shade(M.done(), .8)


def leafy(seed, fine, tall=None, cells=('leaf1', 'leaf2')):
    """넓은잎나무: 낮게 갈라져 둥글게 퍼짐. 잎뭉치를 둥근 수관의 겉에 고르게 놓고, 가까운 큰 가지에서 잔가지를 뻗어 이음."""
    r = np.random.default_rng(seed)
    M = Mesh()
    H_ = tall or r.uniform(10.5, 13.0)
    k = H_ / 12
    fork = r.uniform(.22, .30) * H_
    lean = r.uniform(-.5, .5, 2)
    base = [np.array([lean[0] * t * t, fork * t - .2 * (t == 0), lean[1] * t * t]) for t in np.linspace(0, 1, 6 if fine else 3)]
    limb(M, base, .20 * k, .15 * k, 'bark2', 0, 0, 10 if fine else 5, (0, 0), .5)
    top = base[-1]
    mid = top + [0, .36 * H_, 0]
    span = np.array([r.uniform(.30, .36), .37, r.uniform(.30, .36)]) * H_
    # 수관: 겉이 울퉁불퉁한 둥근 덩이
    lob = [unit(r.normal(size=3) + [0, .2, 0]) for _ in range(7)]
    edge = lambda u: .80 + .20 * max((u @ l) ** 6 if u @ l > 0 else 0 for l in lob)
    C, gap = [], .118 * H_
    for _ in range(4000):
        u = unit(r.normal(size=3))
        f = r.uniform(.45, 1) ** .6 * edge(u)
        c = mid + u * span * f
        if c[1] < top[1] + .10 * H_ - .10 * H_ * (f > .7) or any(np.linalg.norm(c - q) < gap for q in C):
            continue
        C.append(c)
        if len(C) >= 62:
            break
    bones = []
    for i in range(8):                                            # 큰 가지
        a = i * 2.39996 + r.uniform(-.3, .3)
        q = i / 7
        u = unit(np.array([math.cos(a) * (.10 + .95 * q), 1.05 - .85 * q, math.sin(a) * (.10 + .95 * q)]))
        e = mid + u * span * .74
        m = top + (e - top) * .5 + np.array([math.cos(a), 0, math.sin(a)]) * .05 * H_ * (.3 + q)
        pt = [top - [0, .1, 0], top + (m - top) * .45 + [0, .1, 0], m, (m + e) / 2 + r.normal(0, .08, 3), e] if fine else [top - [0, .1, 0], m, e]
        limb(M, pt, .105 * k, .024 * k, 'bark2', 0, 0, 7 if fine else 4, (0, .45))
        for f in np.linspace(.3, 1, 8):
            bones.append((1 - f) ** 2 * top + 2 * f * (1 - f) * m + f * f * e)
    bones = np.array(bones)
    for n, c in enumerate(C):
        o = bones[np.argmin(np.linalg.norm(bones - c, axis=1) + .5 * np.maximum(0, bones[:, 1] - c[1]))]
        if fine:
            limb(M, [o, (o + c) / 2 + r.normal(0, .10, 3), c], .032 * k, .010 * k, 'bark2', 0, 0, 4, (.3, .6))
        elif n % 5 > 2:
            continue
        R = r.uniform(.078, .100) * H_

        def puff(x):
            return unit(unit(x - c) * .40 + (x - mid) / span * .80 + [0, .30, 0])
        hue = r.uniform(.15, .85)
        out = (c - mid) / span
        for j in range(11 if fine else 6):
            d = unit(r.normal(size=3) * .9 + [0, .35, 0] + out * .7)
            s = np.cross(d, unit(r.normal(size=3)))
            h = R * r.uniform(1.45, 2.05) * (1 if fine else 1.22)
            card(M, c - d * h * .30, d, s, h * 1.02, h, cells[int(r.random() < .5)], puff, hue, .8, .12, 1, 2 if fine and j < 5 else 1, 0, r.random() < .5)
    return shade(M.done())


def bush(seed, fine, cells=('leaf1', 'leaf2')):
    """덤불: 땅에서 바로 벌어진 잎가지들. 높이 1.2 m쯤."""
    r = np.random.default_rng(seed)
    M = Mesh()
    cl = [(np.array([r.normal(0, .36), r.uniform(.25, .95), r.normal(0, .36)]), r.uniform(.36, .52)) for _ in range(9 if fine else 5)]
    mid = np.array([0, .25, 0])
    for c, R in cl:
        puff = lambda x: unit((x - mid) * [1, .9, 1] + [0, .35, 0])
        hue = r.uniform(.2, .8)
        for j in range(10 if fine else 6):
            d = unit(np.array([c[0], .55, c[2]]) + r.normal(0, .45, 3))
            if d[1] < 0:
                d[1] *= -.4
            h = R * r.uniform(1.2, 1.7) * (1 if fine else 1.25)
            card(M, c - d * h * .45, d, np.cross(d, unit(r.normal(size=3))), h, h, cells[int(r.random() < .6)], puff, hue, .5, .12, 1, 2 if fine else 1, 0, r.random() < .5)
    return shade(M.done(), 1.2)


def sapling(seed, fine):
    """어린 소나무: 마디마다 솔잎 뭉치. 높이 2.2 m쯤."""
    r = np.random.default_rng(seed)
    M = Mesh()
    H_ = 2.2
    limb(M, [[0, -.05, 0], [.02, H_ * .5, .01], [0, H_, .02]], .028, .006, 'bark1', .2, .5, 5, (0, .5))
    for i in range(7 if fine else 5):
        t = .18 + .80 * i / (6 if fine else 4)
        k = 6 if t < .7 else 4
        for j in range(k):
            a = i * 1.1 + j * 2 * math.pi / k + r.uniform(-.2, .2)
            l = (.95 * (1 - t) + .28) * r.uniform(.85, 1.1)
            d = np.array([math.cos(a), .25 + .6 * t, math.sin(a)])
            o = np.array([0, t * H_ * .96, 0])
            puff = lambda x: unit((x - [0, t * H_ * .7, 0]) + [0, .3, 0])
            s = np.cross(d, [0, 1.0, 0])
            for b in ((0, 1.57) if fine else (0.0,)):
                card(M, o, d, s * math.cos(b) + np.cross(s, unit(d)) * math.sin(b), l * .8, l * 1.1, 'tip' if b else 'pine2', puff, .7, .7, .06, 1, 1)
    return shade(M.done())


KINDS = [('pine0', lambda f: pine(61, f)), ('pine1', lambda f: pine(64, f)), ('pine2', lambda f: pine(67, f)), ('fir0', lambda f: fir(71, f)), ('fir1', lambda f: fir(74, f)),
         ('leaf0', lambda f: leafy(81, f)), ('leaf1', lambda f: leafy(84, f)), ('bush', lambda f: bush(91, f)), ('sap', lambda f: sapling(95, f)), ('firlet', lambda f: fir(77, f, 3.4, .04))]


# ---------------------------------------------------------------- 옆모습 찍기
@nb.njit(parallel=True, fastmath=True)
def _draw(tri, uv, nrm, col, atlas, w, h, ax0, ax1, x0, y0, sx):
    """나무 하나를 앞에서 곧게 본 그림(깊이를 견주며). 세로 줄무늬로 나눠 나란히."""
    Z = np.full((h, w), -1e9)
    C = np.zeros((h, w, 3))
    N = np.zeros((h, w, 3))
    A = np.zeros((h, w, 2))
    th, tw = atlas.shape[:2]
    bands = 16
    for b in nb.prange(bands):
        r0, r1 = h * b // bands, h * (b + 1) // bands
        for t in range(len(tri)):
            px = np.empty(3); py = np.empty(3); pz = np.empty(3)
            for k in range(3):
                px[k] = (tri[t, k, 0] * ax0[0] + tri[t, k, 2] * ax0[1] - x0) * sx
                py[k] = (y0 - tri[t, k, 1]) * sx
                pz[k] = tri[t, k, 0] * ax1[0] + tri[t, k, 2] * ax1[1]
            ya, yb = max(r0, int(math.floor(py.min()))), min(r1 - 1, int(math.ceil(py.max())))
            if ya > yb:
                continue
            xa, xb = max(0, int(math.floor(px.min()))), min(w - 1, int(math.ceil(px.max())))
            d = (py[1] - py[2]) * (px[0] - px[2]) + (px[2] - px[1]) * (py[0] - py[2])
            if abs(d) < 1e-9:
                continue
            for y in range(ya, yb + 1):
                for x in range(xa, xb + 1):
                    a = ((py[1] - py[2]) * (x + .5 - px[2]) + (px[2] - px[1]) * (y + .5 - py[2])) / d
                    e = ((py[2] - py[0]) * (x + .5 - px[2]) + (px[0] - px[2]) * (y + .5 - py[2])) / d
                    g = 1 - a - e
                    if a < 0 or e < 0 or g < 0:
                        continue
                    z = a * pz[0] + e * pz[1] + g * pz[2]
                    if z <= Z[y, x]:
                        continue
                    u = a * uv[t, 0, 0] + e * uv[t, 1, 0] + g * uv[t, 2, 0]
                    v = a * uv[t, 0, 1] + e * uv[t, 1, 1] + g * uv[t, 2, 1]
                    p = atlas[min(th - 1, max(0, int(v * th))), min(tw - 1, max(0, int(u * tw)))]
                    leaf = col[t, 0, 2]
                    if leaf > .5 and p[3] < .42:
                        continue
                    Z[y, x] = z
                    hue = a * col[t, 0, 1] + e * col[t, 1, 1] + g * col[t, 2, 1]
                    for k in range(3):
                        C[y, x, k] = p[k]
                        N[y, x, k] = a * nrm[t, 0, k] + e * nrm[t, 1, k] + g * nrm[t, 2, k]
                    if leaf < .5:                          # 껍질의 붉은 기는 게임의 재질과 같은 식
                        C[y, x, 0] *= 1 + .60 * hue
                        C[y, x, 1] *= 1 - .02 * hue
                        C[y, x, 2] *= 1 - .30 * hue
                    A[y, x, 0] = 1.0
                    A[y, x, 1] = a * col[t, 0, 0] + e * col[t, 1, 0] + g * col[t, 2, 0]
    return C, N, A


def portrait(m, atlas, w, h, wide, tall, yaw, k=3):
    v, n, t, c, i = m
    ax0, ax1 = np.array([math.cos(yaw), -math.sin(yaw)]), np.array([math.sin(yaw), math.cos(yaw)])
    sx = w * k / wide
    C, N, A = _draw(v[i], t[i], n[i], c[i], atlas, w * k, h * k, ax0, ax1, -wide / 2, tall, sx)
    f = lambda q: q.reshape(h, k, w, k, -1).mean((1, 3))
    lin = np.where(C <= .04045, C / 12.92, ((C + .055) / 1.055) ** 2.4)
    a = f(A[..., :1])
    C2, N2, O = f(lin) / np.maximum(a, 1e-4), f(N) / np.maximum(a, 1e-4), f(A[..., 1:]) / np.maximum(a, 1e-4)
    C2 = bleed(C2.astype(np.float32), a[..., 0] * 9)
    N2 = bleed(N2.astype(np.float32), a[..., 0] * 9)
    O = bleed(np.repeat(O, 3, -1).astype(np.float32), a[..., 0] * 9)[..., :1]
    nx, nz = N2[..., 0] * ax0[0] + N2[..., 2] * ax0[1], N2[..., 0] * ax1[0] + N2[..., 2] * ax1[1]
    L = np.sqrt(nx ** 2 + N2[..., 1] ** 2 + nz ** 2) + 1e-6
    srgb = np.where(C2 <= .0031308, C2 * 12.92, 1.055 * np.maximum(C2, 1e-9) ** (1 / 2.4) - .055)
    return np.concatenate([np.clip(srgb, 0, 1), a], -1), np.stack([nx / L * .5 + .5, N2[..., 1] / L * .5 + .5, O[..., 0], a[..., 0]], -1)


# 먼 그림의 칸: 256 x 512(폭 9 m, 높이 18 m), 나무마다 두 쪽에서
FAR = [('pine0', 0.0), ('pine0', 1.6), ('pine1', .4), ('pine1', 2.0), ('pine2', .8), ('pine2', 2.5), ('fir0', 0.0), ('fir0', 1.3), ('fir1', .6), ('fir1', 1.9), ('leaf0', 0.0), ('leaf0', 1.5), ('leaf1', .5), ('leaf1', 2.2), ('bush', 0.0), ('sap', 0.0)]
FW, FH = 9.6, 19.2


def far(S, A, out):
    """한 줄에 여덟 칸씩: 빛깔 두 줄, 그 아래 겉이 향하는 쪽 두 줄. 그리고 숲 덩이(나무 여럿이 선 모습) 넷."""
    P = [portrait(S[n][0], A, 256, 512, FW if n not in ('bush', 'sap') else 2.4, FH if n not in ('bush', 'sap') else 4.8, y) for n, y in FAR]
    im = np.concatenate([np.concatenate([p[j] for p in P[8 * r:8 * r + 8]], 1) for j in range(2) for r in range(2)], 0)
    save(im, out + '/far', 84)
    # 숲 덩이: 폭 48 m, 높이 24 m (1024 x 512): 소나무 숲, 전나무 숲, 섞인 숲, 넓은잎 숲
    r = np.random.default_rng(5)
    o = []
    for names in (('pine0', 'pine1', 'pine2'), ('fir0', 'fir1'), ('pine0', 'fir0', 'leaf0', 'leaf1', 'pine2'), ('leaf0', 'leaf1')):
        M = [[], [], [], [], []]
        k = 0
        for j in range(30):
            v, n, t, c, i = S[names[r.integers(len(names))]][1]
            a, s = r.uniform(0, 6.28), r.uniform(.82, 1.12)
            R = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]])
            x = -21 + 42 * ((j * .618) % 1)
            M[0].append(v * s @ R.T + [x + r.normal(0, 1), 0, r.uniform(-7, 7)]); M[1].append(n @ R.T); M[2].append(t); M[3].append(c * [.72 + .28 * r.random(), 1, 1, 1]); M[4].append(i + k)
            k += len(v)
        o.append(portrait([np.concatenate(q) for q in M], A, 1024, 512, 48.0, 24.0, 0.0, 2))
    im = np.concatenate([np.concatenate([o[0][j], o[1][j]], 1) for j in range(2)] + [np.concatenate([o[2][j], o[3][j]], 1) for j in range(2)], 0)
    save(im, out + '/woods', 84)


def save(im, path, q):
    a = Image.fromarray((np.clip(im, 0, 1) * 255 + .5).astype(np.uint8), 'RGBA')
    a.save(path + '.webp', quality=q, method=4, exact=True)
    b = np.asarray(a).astype(np.float32)
    b = cv2.resize(b, (im.shape[1] // 2, im.shape[0] // 2), interpolation=cv2.INTER_AREA)
    Image.fromarray((b + .5).clip(0, 255).astype(np.uint8), 'RGBA').save(path + '_s.webp', quality=q, method=4, exact=True)
    print(os.path.basename(path), im.shape, os.path.getsize(path + '.webp') // 1024, 'KB', os.path.getsize(path + '_s.webp') // 1024, 'KB', flush=True)


def main(ph, old, work, out, what):
    os.makedirs(work, exist_ok=True)
    t0 = time.time()
    if not what or 'atlas' in what:
        A = atlas(ph, old)
        np.save(work + '/atlas.npy', (A * 255 + .5).astype(np.uint8))
        save(A, out + '/trees', 82)
        print(f'그림 {time.time() - t0:.0f}초', flush=True)
    A = np.load(work + '/atlas.npy').astype(np.float32) / 255
    S = {n: (f(True), f(False)) for n, f in KINDS}
    for n, m in S.items():
        v = m[0][0]
        print(f'{n:7s} 삼각형 {len(m[0][4]):5d} / {len(m[1][4]):4d}  점 {len(v):5d}  너비 {np.ptp(v[:, 0]):.1f} x {np.ptp(v[:, 2]):.1f}  키 {v[:, 1].max():.1f}  그늘 {m[0][3][m[0][3][:, 2] > .5, 0].mean():.2f}')
    if not what or 'mesh' in what:
        np.savez_compressed(work + '/trees.npz', **{f'{n}_{l}_{q}': np.asarray(a, np.int32 if q == 'i' else np.float32) for n, m in S.items() for l in range(2) for q, a in zip('vntci', m[l])})
    if not what or 'far' in what:
        far(S, A, out)
    print(f'{time.time() - t0:.0f}초')


if __name__ == '__main__':
    main(*sys.argv[1:5], sys.argv[5:])
