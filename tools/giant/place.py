"""Where things are. GIANT_WORK (default build/giant): w/ the arrays between the steps, out/ pictures to look at,
   ref/ the owner's four pictures (1.jpg from below, 2.jpg from above, 3.jpg his back, 4.jpg his right side; kept out of
   the repository), mh/ MakeHuman's CC0 assets."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '../..'))
WORK = os.path.abspath(os.environ.get('GIANT_WORK', ROOT + '/build/giant'))
W = WORK + '/w/'; O = WORK + '/out/'
REF = os.path.abspath(os.environ.get('GIANT_REF', WORK + '/ref')) + '/'
MH = os.path.abspath(os.environ.get('GIANT_MH', WORK + '/mh')) + '/'
for d in (W, O): os.makedirs(d, exist_ok=True)
