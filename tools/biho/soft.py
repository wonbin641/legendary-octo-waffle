"""soft.py <folder> <name...>: biho_show --studio --soft=<n>'s pictures (<name>_00.png ..) laid over one another by their light, as <name>.png: one soft shadow out of n hard ones"""
import glob, os, sys
import numpy as np
from PIL import Image

for name in sys.argv[2:]:
    parts = sorted(glob.glob(os.path.join(sys.argv[1], name + "_[0-9][0-9].png")))
    if not parts: sys.exit("no pictures " + name + "_00.png .. in " + sys.argv[1])
    light = 0.0
    for p in parts:
        c = np.asarray(Image.open(p).convert("RGB")).astype(np.float32) / 255.0
        light = light + np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    light /= len(parts); c = np.where(light <= 0.0031308, light * 12.92, 1.055 * light ** (1 / 2.4) - 0.055)
    Image.fromarray((c * 255.0 + 0.5).clip(0, 255).astype(np.uint8)).save(os.path.join(sys.argv[1], name + ".png")); print(name, len(parts))
