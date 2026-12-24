"""Where things lie. COLOSSUS_WORK (build/colossus) holds what is made on the way, COLOSSUS_MH MakeHuman's CC0 data,
   COLOSSUS_PHOTOS the owner's pictures (only looked at and measured: nothing in the game is painted from them)."""
import os
R = os.path.realpath(os.path.join(os.path.dirname(__file__), '..', '..')) + '/'
def _d(k, d): p = os.path.realpath(os.environ.get(k, d)) + '/'; return p
W = _d('COLOSSUS_WORK', R + 'build/colossus')
MH = _d('COLOSSUS_MH', W + 'mh')
PH = _d('COLOSSUS_PHOTOS', W + 'photos')
WK = W + 'w/'; O = W + 'out/'
for p in (WK, O): os.makedirs(p, exist_ok=True)
