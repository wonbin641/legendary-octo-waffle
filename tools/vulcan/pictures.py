"""구운 그림들을 게임의 그림 파일로: python pictures.py <일터> <godot/art/vulcan>"""
import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bake
import decals
import grain
import mesh
import rig

GROUND = (-2.5, -2.1, 5.0, 6.2)            # 땅 그늘의 자리: x, z에서 너비, 길이(m). vulcanart.gd의 GROUND와 같음


def ground(D):
    """모형이 땅에 드리우는 그늘(하늘이 가려진 만큼 어두움). 포탑은 여러 쪽을 본 평균."""
    m = np.load(D + '/mesh.npz')
    co, st = m['co'], m['start']
    items = [dict(p=type('P', (), dict(co=co[st[i]:st[i + 1]]))(), bone=rig.NAMES[b]) for i, b in enumerate(m['bone'])]
    x0, z0, w, h = GROUND
    W, H = 256, int(round(256 * h / w))
    gx, gz = np.meshgrid(x0 + (np.arange(W) + 0.5) / W * w, z0 + (np.arange(H) + 0.5) / H * h)
    P = np.stack([gx.ravel(), np.full(W * H, 0.0005), gz.ravel()], 1)
    N = np.tile([0.0, 1.0, 0.0], (len(P), 1))
    rest = rig.pose()
    cos = [mesh.posed(dict(co=co), items, rig.pose(turn=t, elev=e), rest) for t, e in ((0, 10), (120, 30), (240, 20))]
    rng = np.random.default_rng(4)
    a = np.mean([bake.ao([c], m['full'], np.zeros(len(P), int), P, N, rng.random((len(P), 2)), 40)[:, 0] for c in cos], 0).reshape(H, W)
    import cv2
    a = cv2.GaussianBlur(a.astype(np.float32), (0, 0), 0.8)
    # 가장자리로 갈수록 사라지게
    ex = np.minimum(np.arange(W) + 0.5, W - np.arange(W) - 0.5) / W * w
    ez = np.minimum(np.arange(H) + 0.5, H - np.arange(H) - 0.5) / H * h
    f = np.clip(np.minimum(ex[None], ez[:, None]) / 0.6, 0, 1)
    return np.clip((1 - a) * f * f * (3 - 2 * f), 0, 1)


IMPORT = '''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://art/vulcan/%s"

[params]

compress/mode=%d
compress/high_quality=false
compress/lossy_quality=%.2f
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=%s
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
'''


def put(im, path, mode, q, fix=False):
    n = os.path.basename(path)
    if mode == 0:
        im.save(path, lossless=True, quality=100, method=6, exact=True)
    else:
        im.save(path, quality=int(q * 100), method=6)
    if not os.path.exists(path + '.import'):
        open(path + '.import', 'w').write(IMPORT % (n, mode, q, 'true' if fix else 'false'))
    print(n, im.size, im.mode, os.path.getsize(path) // 1000, 'kB', flush=True)


if __name__ == '__main__':
    D, out = sys.argv[1], sys.argv[2]
    only = sys.argv[3:] or ['mask', 'grain', 'label', 'ground']
    os.makedirs(out, exist_ok=True)
    if 'mask' in only:
        put(Image.fromarray(np.load(D + '/paint.npy')), out + '/vulcan_mask.webp', 1, 0.90)
    if 'grain' in only:
        grain.main(D + '/grain.png')
        put(Image.open(D + '/grain.png'), out + '/vulcan_grain.webp', 1, 0.86)
    if 'label' in only:
        put(decals.draw(), out + '/vulcan_label.webp', 0, 1.0, True)
    if 'ground' in only:
        put(Image.fromarray((ground(D) * 255 + 0.5).astype(np.uint8)).convert('RGB'), out + '/vulcan_ground.webp', 1, 0.90)
