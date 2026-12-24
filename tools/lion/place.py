"""자리: 사진 다섯 장은 LION_PHOTOS(기본 build/lion/photos)에 side.png(옆) front.png(앞) back.png(뒤) top.png(위) underside.png(아래),
   만드는 중의 배열은 LION_WORK(기본 build/lion) 아래 w/, 눈으로 볼 그림은 out/."""
import os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'../..'))
WORK=os.path.abspath(os.environ.get('LION_WORK',ROOT+'/build/lion')); O=WORK+'/out/'; W=WORK+'/w/'; U=os.path.abspath(os.environ.get('LION_PHOTOS',WORK+'/photos'))+'/'
for d in (W,O): os.makedirs(d,exist_ok=True)
sys.path.append(ROOT+'/tools/rhino')      # (작은 그리기 rast.py는 코뿔소의 것을 함께 쓴다)
K=.001538                                 # 옆 사진의 한 픽셀(m): 어깨 높이 1.2 m
D,H=6.0,.66; U1=1000.0; U0=880.0; V0=1175.0; VH=V0-H/K      # 옆 사진의 카메라: 한가운데 면에서 6 m, 높이 66 cm
def zy(u,v,x=0.0):
    """옆 사진의 픽셀 -> 모델의 (앞 z, 위 y). x: 그 점이 한가운데 면에서 사진 쪽으로 나온 거리"""
    k=1-x/D; return (U1-U0)*K+(u-U1)*K*k,H+(VH-v)*K*k
def uv(z,y,x=0.0): k=1-x/D; return U1+(z-(U1-U0)*K)/K/k,VH+(H-y)/K/k
