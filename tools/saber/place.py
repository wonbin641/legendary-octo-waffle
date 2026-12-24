"""Where things are. SABER_WORK (default build/saber): w/ the arrays between the steps, out/ pictures to look at, photos/ the
   owner's pictures (front.png back.png side.png; kept out of the repository), mh/ MakeHuman's CC0 assets, mhx/ its CC0
   skins, eyes, lashes and teeth, mocap/ the recordings. What the old man's tools (tools/elder) do as well is used from there."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '../..'))
WORK = os.path.abspath(os.environ.get('SABER_WORK', ROOT + '/build/saber'))
W = WORK + '/w/'; O = WORK + '/out/'
PH = os.path.abspath(os.environ.get('SABER_PHOTOS', WORK + '/photos')) + '/'
MH = os.path.abspath(os.environ.get('SABER_MH', WORK + '/mh')) + '/'
MX = os.path.abspath(os.environ.get('SABER_MHX', WORK + '/mhx')) + '/'
MO = os.path.abspath(os.environ.get('SABER_MOCAP', WORK + '/mocap')) + '/'
for d in (W, O): os.makedirs(d, exist_ok=True)
ELDER = os.path.abspath(HERE + '/../elder') + '/'
if ELDER not in sys.path: sys.path.append(ELDER)
