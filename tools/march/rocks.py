"""최종장3의 바위와 그루터기와 쓰러진 나무: 실물을 재어 만든 모델(Poly Haven, CC0)을 거리마다 세 단계로 줄이고, 그림은 2048 네모 한 장에 모읍니다.

    python rocks.py <받은 곳(ph)> <일하는 곳> <나올 곳>

나오는 것: rocks.webp(빛깔, 틈의 그늘을 곱함), rocks_n.webp(빨강·초록 요철, 파랑 거칠기), 절반 크기 *_s.webp, 일하는 곳의 rocks.npz(pack.gd가 rock_*.res로).
"""
import os
import sys
import cv2
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'field'))
from props import bring, normals  # noqa: E402

N = 2048
# 그림: 모델 -> (놓을 자리 x, y, 크기, 그 그림에서 쓰는 높이의 몫)
SHEET = dict(rock_moss_set_01=(0, 0, 1024, 2 / 3), rock_moss_set_02=(1024, 0, 1024, 1.0), boulder_01=(0, 1024, 1024, 1.0), rock_face_01=(1024, 1024, 1024, 1.0), tree_stump_01=(0, 683, 341, 1.0), dead_tree_trunk=(341, 683, 341, 1.0))
# 이름 -> (모델, 몇째, 삼각형 세 단계, 실제로 쓸 크기의 배수)
LIST = {}
for i in range(6):
    LIST[f'a{i}'] = ('rock_moss_set_01', i, (1300, 260, 48), 1.0)
for i in range(7):
    LIST[f'b{i}'] = ('rock_moss_set_02', i, (900, 200, 40), 1.0)
LIST['boulder'] = ('boulder_01', 0, (1800, 360, 60), 1.0)
LIST['face'] = ('rock_face_01', 0, (2600, 560, 110), 1.0)
LIST['stump'] = ('tree_stump_01', 0, (900, 220, 40), 1.0)
LIST['log'] = ('dead_tree_trunk', 0, (800, 180, 36), 1.6)


def names(path):
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    return sorted(o.name for o in bpy.context.scene.objects if o.type == 'MESH')


def main(ph, work, out):
    A = np.full((N, N, 3), 96, np.uint8)
    B = np.full((N, N, 3), (200, 128, 128), np.uint8)
    for k, (x, y, s, part) in SHEET.items():
        d = f'{ph}/models/{k}/textures/{k}'
        c, n = cv2.imread(d + '_diff_1k.jpg').astype(float), cv2.imread(d + '_nor_gl_1k.jpg').astype(float)
        a = cv2.imread(d + '_arm_1k.jpg')
        ao, r = (a[:, :, 2].astype(float), a[:, :, 1].astype(float)) if a is not None else (np.full(c.shape[:2], 255.), cv2.imread(d + '_rough_1k.jpg', 0).astype(float))
        c = 255 * (((c / 255) ** 2.2) * (.30 + .70 * ao[..., None] / 255)) ** (1 / 2.2)
        q = lambda v: cv2.resize(v, (s, s), interpolation=cv2.INTER_AREA)[:int(s * part)]
        c, n, r = q(c), q(n), q(r)
        h = len(c)
        A[y:y + h, x:x + s] = np.clip(c, 0, 255)
        B[y:y + h, x:x + s] = np.dstack([r, n[:, :, 1], n[:, :, 2]])
    Z, ids = {}, {}
    for k, (m, i, tri, big) in LIST.items():
        p = f'{ph}/models/{m}/{m}.gltf'
        ids.setdefault(m, None)
        if ids[m] is None:
            ids[m] = names(p)
        x, y, s, _ = SHEET[m]
        said = []
        for l, t in enumerate(tri):
            v, u, _, tot = bring(p, '=' + ids[m][i], None, t)
            v = v * big
            u = np.clip(u - np.floor(u.mean(1, keepdims=True)), 1.5 / s, 1 - 1.5 / s)
            n = normals(v, 62.0 if l == 0 else 85.0)
            uv = np.stack([(x + u[..., 0] * s) / N, (y + (1 - u[..., 1]) * s) / N], -1)
            Z[f'{k}_{l}_v'], Z[f'{k}_{l}_n'], Z[f'{k}_{l}_t'] = v.reshape(-1, 3).astype(np.float32), n.reshape(-1, 3).astype(np.float32), uv.reshape(-1, 2).astype(np.float32)
            said.append(len(v))
        b = Z[f'{k}_0_v']
        print(f'{k:8s} {tot:6d} -> {said}  {np.round(np.ptp(b, axis=0), 2)}', flush=True)
    os.makedirs(work, exist_ok=True)
    np.savez_compressed(work + '/rocks.npz', **Z)
    for f, im, q in (('rocks', A, 80), ('rocks_n', B, 84)):
        cv2.imwrite(f'{out}/{f}.webp', im, [cv2.IMWRITE_WEBP_QUALITY, q])
        cv2.imwrite(f'{out}/{f}_s.webp', cv2.resize(im, (N // 2, N // 2), interpolation=cv2.INTER_AREA), [cv2.IMWRITE_WEBP_QUALITY, q])
        print(f, os.path.getsize(f'{out}/{f}.webp') // 1024, 'KB', os.path.getsize(f'{out}/{f}_s.webp') // 1024, 'KB')


if __name__ == '__main__':
    main(*sys.argv[1:4])
