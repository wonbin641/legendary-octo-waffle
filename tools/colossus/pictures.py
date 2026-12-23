"""His pictures as webp: the skin's two (4096) and the heads' and arms' two (2048).  -> w/*.webp, which pack.gd puts in with the
   meshes (so there is no importer's copy of each with its mipmaps: the game makes those, and a phone takes them at half the size)"""
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
from place import WK
import os
def one(j): a, to, q = j; Image.MAX_IMAGE_PIXELS = None; I = Image.open(WK + a + '.png').convert('RGB'); I.save(WK + to + '.webp', 'WEBP', quality=q, method=6); return to, I.size[0], '%.2f MB' % (os.path.getsize(WK + to + '.webp') / 1e6)
with ThreadPoolExecutor(4) as ex: print(list(ex.map(one, [('col', 'skin', 78), ('bump', 'bump', 72), ('pcol', 'folk', 82), ('pbump', 'folkbump', 82)])))
