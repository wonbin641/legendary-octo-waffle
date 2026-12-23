"""Where things are. ELDER_WORK (default build/elder): w/ the arrays between the steps, out/ pictures to look at,
   photos/ the owner's pictures (front.png side.jpg back.jpg; kept out of the repository), mh/ MakeHuman's CC0 assets."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
WORK = os.path.abspath(os.environ.get('ELDER_WORK', ROOT + '/build/elder'))
W = WORK + '/w/'; O = WORK + '/out/'
PH = os.path.abspath(os.environ.get('ELDER_PHOTOS', WORK + '/photos')) + '/'
MH = os.path.abspath(os.environ.get('ELDER_MH', WORK + '/mh')) + '/'
for d in (W, O): os.makedirs(d, exist_ok=True)
