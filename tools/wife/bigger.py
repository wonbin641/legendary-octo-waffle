"""A piece of a picture four times as big (Real-ESRGAN's x4plus, BSD-3: its weights in WIFE_ESR), a tile at a time"""
import os, sys, time, numpy as np, torch, torch.nn as nn, torch.nn.functional as F, cv2
from place import *
class D(nn.Module):
    def __init__(s, n=64, g=32): super().__init__(); s.conv1 = nn.Conv2d(n, g, 3, 1, 1); s.conv2 = nn.Conv2d(n + g, g, 3, 1, 1); s.conv3 = nn.Conv2d(n + 2 * g, g, 3, 1, 1); s.conv4 = nn.Conv2d(n + 3 * g, g, 3, 1, 1); s.conv5 = nn.Conv2d(n + 4 * g, n, 3, 1, 1)
    def forward(s, x): l = lambda a: F.leaky_relu(a, .2); a = l(s.conv1(x)); b = l(s.conv2(torch.cat((x, a), 1))); c = l(s.conv3(torch.cat((x, a, b), 1))); d = l(s.conv4(torch.cat((x, a, b, c), 1))); return s.conv5(torch.cat((x, a, b, c, d), 1)) * .2 + x
class RR(nn.Module):
    def __init__(s): super().__init__(); s.rdb1, s.rdb2, s.rdb3 = D(), D(), D()
    def forward(s, x): return s.rdb3(s.rdb2(s.rdb1(x))) * .2 + x
class Net(nn.Module):
    def __init__(s): super().__init__(); s.conv_first = nn.Conv2d(3, 64, 3, 1, 1); s.body = nn.Sequential(*[RR() for _ in range(23)]); s.conv_body = nn.Conv2d(64, 64, 3, 1, 1); s.conv_up1 = nn.Conv2d(64, 64, 3, 1, 1); s.conv_up2 = nn.Conv2d(64, 64, 3, 1, 1); s.conv_hr = nn.Conv2d(64, 64, 3, 1, 1); s.conv_last = nn.Conv2d(64, 3, 3, 1, 1)
    def forward(s, x): l = lambda a: F.leaky_relu(a, .2); f = s.conv_first(x); f = f + s.conv_body(s.body(f)); f = l(s.conv_up1(F.interpolate(f, scale_factor=2, mode='nearest'))); f = l(s.conv_up2(F.interpolate(f, scale_factor=2, mode='nearest'))); return s.conv_last(l(s.conv_hr(f)))
_n = None
def big(a, tile=160, pad=12):
    global _n
    if _n is None: _n = Net(); _n.load_state_dict(torch.load(os.environ.get('WIFE_ESR', Y + 'models/esr/RealESRGAN_x4plus.pth'), map_location='cpu', weights_only=True)['params_ema']); _n.eval()
    h, w = a.shape[:2]; p = cv2.copyMakeBorder(a, pad, pad, pad, pad, cv2.BORDER_REFLECT); o = np.zeros((h * 4, w * 4, 3), np.float32)
    with torch.inference_mode():
        for y in range(0, h, tile):
            for x in range(0, w, tile): y1, x1 = min(y + tile, h), min(x + tile, w); q = p[y:y1 + 2 * pad, x:x1 + 2 * pad]; t = torch.from_numpy(q[..., ::-1].copy()).permute(2, 0, 1)[None].float() / 255; r = _n(t)[0].permute(1, 2, 0).numpy()[..., ::-1]; o[y * 4:y1 * 4, x * 4:x1 * 4] = r[pad * 4:(pad + y1 - y) * 4, pad * 4:(pad + x1 - x) * 4]
    return (o.clip(0, 1) * 255).round().astype(np.uint8)
BOX = {'g': (560, 90, 920, 480), 'a': (590, 90, 930, 480), 'd': (560, 100, 920, 540), 'e': (600, 90, 890, 420), 'f': (590, 90, 910, 480)}   # (her head in each picture that shows her face)
if __name__ == '__main__':
    for k in sys.argv[1]: t = time.time(); x0, y0, x1, y1 = BOX[k]; cv2.imwrite(W + 'big_%s.png' % k, big(pic(k)[y0:y1, x0:x1])); print(k, '%.0f s' % (time.time() - t), flush=True)
