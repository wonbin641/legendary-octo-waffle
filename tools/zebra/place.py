"""자리: 영상 둘은 ZEBRA_FILMS(기본 build/zebra/films)에 walk.mp4(타고 걷기), graze.mp4(풀 뜯기),
   만드는 중의 배열은 ZEBRA_WORK(기본 build/zebra) 아래 w/, 눈으로 볼 그림은 out/."""
import os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'../..'))
WORK=os.path.abspath(os.environ.get('ZEBRA_WORK',ROOT+'/build/zebra')); O=WORK+'/out/'; W=WORK+'/w/'; FILMS=os.path.abspath(os.environ.get('ZEBRA_FILMS',WORK+'/films'))+'/'
for d in (W,O): os.makedirs(d,exist_ok=True)
sys.path.append(ROOT+'/tools/rhino')      # (작은 그리기 rast.py는 코뿔소의 것을 함께 쓴다)
K=.003383                                 # 걷는 영상 첫 장면의 한 픽셀(m): 어깨 높이 1.58 m
def zy(u,v): return -.97+(1113-u)*K,(674+(u-560)*.0098-v)*K      # 걷는 영상 첫 장면의 픽셀 -> 모델의 (앞 z, 위 y)
def uv(z,y): u=1113-(z+.97)/K; return u,674+(u-560)*.0098-y/K
