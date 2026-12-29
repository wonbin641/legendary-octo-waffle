"""The guide's face on her plate: the eight small portraits godot/tests/wife_face.tscn takes of her (two moods: calm, urgent; her
lips shut, a little open, open, her eyes shut) put on one picture, 4 across and 2 down, 256 dots each.
python guideface.py <the pictures' name, as in out=> [godot/art/wife/guide_face.webp]"""
import os, sys, numpy as np
from PIL import Image
C = 256; X, Y, W = .06875, .025, .80   # (what is kept of each: her head, down to her collar; shares of it)
def one(path):
    """made smaller with its colour weighed by how solid it is"""
    a = np.asarray(Image.open(path).convert('RGBA')).astype(np.float32) / 255; a[..., :3] *= a[..., 3:]; n = a.shape[0]
    q = np.stack([np.asarray(Image.fromarray(a[..., j], 'F').resize((C, C), Image.LANCZOS, box=(X * n, Y * n, (X + W) * n, (Y + W) * n))) for j in range(4)], -1).clip(0, 1); al = q[..., 3:]
    q[..., :3] = np.where(al > 1e-3, q[..., :3] / np.maximum(al, 1e-3), .06).clip(0, 1); return Image.fromarray((q * 255 + .5).astype(np.uint8), 'RGBA')
if __name__ == '__main__':
    out = Image.new('RGBA', (4 * C, 2 * C)); to = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'art', 'wife', 'guide_face.webp')
    for i in range(8): out.paste(one('%s_%02d.png' % (sys.argv[1], i)), ((i % 4) * C, (i // 4) * C))
    out.save(to, 'WEBP', quality=90, method=6, alpha_quality=95); print(to, out.size, os.path.getsize(to), 'bytes')
