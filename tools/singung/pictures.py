"""구운 그림들을 게임의 그림 파일로: python pictures.py <godot/art/singung> [mask label ground crew cloth]   (일터는 form.WORK: gun, gunner, helper)

mask, label, ground는 신궁과 땅의 그늘, crew는 두 군인의 옷 그림과 살 그림, cloth는 둘이 함께 쓰는 무늬와 천의 결입니다."""
import os
import sys
import numpy as np
from PIL import Image
from form import *
import rig
import labels
import mesh
import bake
import importlib.util
_s = importlib.util.spec_from_file_location('vulcan_pictures', os.path.join(HERE, '..', 'vulcan', 'pictures.py'))
vp = importlib.util.module_from_spec(_s)
_s.loader.exec_module(vp)
vp.IMPORT = vp.IMPORT.replace('art/vulcan/', 'art/singung/')

GROUND = (-2.40, -2.40, 4.80, 4.80)          # 땅 그늘의 자리: x, z에서 너비, 길이(m). singungart.gd의 GROUND와 같음
GSIZE = 640


def near(a, s):
    """값을 s 간격으로 묶음(어긋남은 s의 절반이라 무늬 위에서는 눈에 안 띔). 손실 없이 담아도 많이 줄고, 손실 압축과 달리 펼친 조각의 가장자리에 옆 조각이 번지지 않음."""
    return ((a.astype(int) + s // 2) // s * s).clip(0, 255).astype(np.uint8)


def whole(im, path, mode=0, q=0.9):
    """손실 없이 담음. mode와 q는 게임에 넣을 때의 압축(0 손실 없이, 1 손실)."""
    im.save(path, lossless=True, quality=60, method=3, exact=True)
    n = os.path.basename(path)
    if not os.path.exists(path + '.import'):
        open(path + '.import', 'w').write(vp.IMPORT % (n, mode, q, 'false'))
    print(n, im.size, im.mode, os.path.getsize(path) // 1000, 'kB', flush=True)


def part(D, bones):
    """신궁에서 그 뼈들의 세모만(자세는 사수가 만들어진 각)."""
    m = np.load(D + '/mesh.npz')
    st = m['start']
    items = [dict(p=type('P', (), dict(co=m['co'][st[i]:st[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
    co = mesh.posed(dict(co=m['co']), items, rig.pose(elev=22.0), rig.pose())
    of = np.repeat(m['bone'], np.diff(st))
    t = m['full']
    return co, t[np.isin(of[t[:, 0]], [rig.NAMES.index(b) for b in bones])]


def man(D):
    """군화는 뺌: 디딘 발은 몸과 따로 움직이므로 그 그늘은 셰이더가 발마다 그림."""
    m = np.load(D + '/mesh.npz')
    co, t = m['co'], m['full']
    return co, t[co[t][:, :, 1].max(1) > 0.21]


def join(*a):
    k = np.cumsum([0] + [len(c) for c, _ in a[:-1]])
    return np.concatenate([c for c, _ in a]), np.concatenate([t + n for (_, t), n in zip(a, k)])


def ground():
    """땅에 드리우는 그늘 셋: 빨강은 서 있는 것(다리, 곁의 예비 발사관), 초록은 도는 것(안장, 발사관), 파랑은 함께 도는 두 군인."""
    import cv2
    x0, z0, w, h = GROUND
    n = GSIZE
    gx, gz = np.meshgrid(x0 + (np.arange(n) + 0.5) / n * w, z0 + (np.arange(n) + 0.5) / n * h)
    P = np.stack([gx.ravel(), np.full(n * n, 0.0005), gz.ravel()], 1)
    N = np.tile([0.0, 1.0, 0.0], (len(P), 1))
    rng = np.random.default_rng(4)
    G, A, B = os.path.join(WORK, 'gun'), os.path.join(WORK, 'gunner'), os.path.join(WORK, 'helper')
    out = []
    for co, t in (part(G, ['base', 'spare']), part(G, ['turn', 'tilt', 'tube']), join(man(A), man(B))):
        a = bake.ao([co], t, np.zeros(len(P), int), P, N, rng.random((len(P), 2)), 56)[:, 0].reshape(n, n)
        a = cv2.GaussianBlur(a.astype(np.float32), (0, 0), 1.0)
        e = np.minimum(np.minimum(np.arange(n) + 0.5, n - np.arange(n) - 0.5) / n * w / 0.5, 1)
        f = np.minimum(e[None], e[:, None])
        out.append(np.clip((1 - a) * f * f * (3 - 2 * f), 0, 1))
    return np.stack(out, 2)


if __name__ == '__main__':
    out = sys.argv[1]
    only = sys.argv[2:] or ['mask', 'label', 'ground', 'crew', 'cloth']
    if 'mask' in only:
        vp.put(Image.fromarray(np.load(os.path.join(WORK, 'gun', 'paint.npy'))), out + '/singung_mask.webp', 1, 0.90)
    if 'label' in only:
        labels.draw(os.path.join(WORK, 'label.png'))
        vp.put(Image.open(os.path.join(WORK, 'label.png')), out + '/singung_label.webp', 0, 1.0, True)
    if 'ground' in only:
        vp.put(Image.fromarray((ground() * 255 + 0.5).astype(np.uint8)), out + '/singung_ground.webp', 1, 0.90)
    if 'crew' in only:
        for w in ('gunner', 'helper'):
            whole(Image.fromarray(near(np.asarray(Image.open(os.path.join(WORK, w, 'mask.png'))), 4)), out + '/%s_mask.webp' % w)
            q = np.asarray(Image.open(os.path.join(WORK, w, 'skin.png'))).copy()
            q[:, :, 3] = np.maximum(q[:, :, 3], 1)          # 알파는 그늘: 0이면 손실 압축이 그 자리의 색을 버림
            whole(Image.fromarray(near(q, 2)), out + '/%s_skin.webp' % w, 1, 0.95)
    if 'cloth' in only:
        for k in ('camo', 'cloth'):
            whole(Image.open(os.path.join(WORK, k + '.png')), out + '/%s.webp' % k)
