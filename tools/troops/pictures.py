"""구운 그림을 게임의 파일로: python pictures.py <나올 폴더>   (<사람>_mask/_skin.webp, para_camo.webp)"""
import os
import sys
from PIL import Image
import look
import form

W, O = form.WORK, sys.argv[1]
os.makedirs(O, exist_ok=True)
for w in look.WHO:
    for k in ('mask', 'skin'):
        Image.open(os.path.join(W, w, k + '.png')).save(os.path.join(O, '%s_%s.webp' % (w, k)), lossless=True, quality=60, method=3, exact=True)
Image.open(os.path.join(W, 'para_camo.png')).save(os.path.join(O, 'para_camo.webp'), lossless=True, quality=90, method=5)
for f in sorted(os.listdir(O)):
    if f.endswith('.webp'):
        print(f, os.path.getsize(os.path.join(O, f)) // 1000, 'kB')
