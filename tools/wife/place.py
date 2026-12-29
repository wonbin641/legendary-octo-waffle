"""Where this tool's things lie: what it reads from (MakeHuman's files, the owner's pictures) and what it makes, all outside the repository"""
import os
Y = os.path.abspath(os.environ.get('WIFE_WORK', os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../build/wife'))) + '/'
W = Y + 'w/'; O = Y + 'out/'; REF = os.path.abspath(os.environ.get('WIFE_REF', Y + 'ref')) + '/'
MH = os.path.abspath(os.environ.get('WIFE_MH', Y + 'mh')) + '/makehuman/data/'; CC0 = os.path.abspath(os.environ.get('WIFE_CC0', Y + 'cc0')) + '/'
PIC = {'a': 'a_34l.jpg', 'b': 'b_backlow.jpg', 'c': 'c_top.jpg', 'd': 'd_high.png', 'e': 'e_low.png', 'f': 'f_side.png', 'g': 'g_front.png', 'h': 'h_back.png'}   # (the owner's eight pictures of her: from half the left, from behind and below, from above, from the front and above, from the front and below, from her left, from the front, from behind)
for d in (W, O): os.makedirs(d, exist_ok=True)
def pic(k):
    """one of them, 1500 by 2000"""
    import cv2, numpy as np; a = cv2.imread(REF + PIC[k]); return a if a.shape[:2] == (2000, 1500) else cv2.copyMakeBorder(a, 0, max(2000 - a.shape[0], 0), 0, max(1500 - a.shape[1], 0), cv2.BORDER_REPLICATE)[:2000, :1500]
