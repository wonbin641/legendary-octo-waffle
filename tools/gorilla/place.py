"""자리: 사진 다섯 장은 GORILLA_PHOTOS(기본 build/gorilla/photos)에 side.png(옆) front.png(앞) rear.png(뒤) above.png(위) below.png(아래),
   만드는 중의 배열은 GORILLA_WORK(기본 build/gorilla) 아래 w/, 눈으로 볼 그림은 out/."""
import os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'../..'))
WORK=os.path.abspath(os.environ.get('GORILLA_WORK',ROOT+'/build/gorilla')); O=WORK+'/out/'; W=WORK+'/w/'; U=os.path.abspath(os.environ.get('GORILLA_PHOTOS',WORK+'/photos'))+'/'
for d in (W,O): os.makedirs(d,exist_ok=True)
sys.path.append(ROOT+'/tools/rhino')      # (작은 그리기 rast.py는 코뿔소의 것을 함께 쓴다)
K=.0017                                   # 옆 사진의 한 픽셀(m): 네 발로 선 정수리까지 1.69 m
D=6.0; UN=1156.0; UP=1000.0; VG=1056.0; VH=803.0; H=(VG-VH)*K      # 옆 사진(왼쪽을 봄): z=0의 자리, 카메라가 보는 자리, 한가운데 면의 땅, 눈높이
def zy(u,v,x=0.0):
    """옆 사진의 픽셀 -> 모델의 (앞 z, 위 y). x: 그 점이 한가운데 면에서 사진 쪽(동물의 왼쪽)으로 나온 거리"""
    k=1-x/D; return (UN-UP)*K+(UP-u)*K*k,H+(VH-v)*K*k
def uv(z,y,x=0.0): k=1-x/D; return UP-(z-(UN-UP)*K)/K/k,VH+(H-y)/K/k
