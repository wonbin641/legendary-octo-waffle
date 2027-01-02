"""자리: 사진 다섯 장은 GIRAFFE_PHOTOS(기본 build/giraffe/photos)에 side.png(옆) front.png(앞) rear.png(뒤) above.png(위) below.png(아래),
   만드는 중의 배열은 GIRAFFE_WORK(기본 build/giraffe) 아래 w/, 눈으로 볼 그림은 out/."""
import os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'../..'))
WORK=os.path.abspath(os.environ.get('GIRAFFE_WORK',ROOT+'/build/giraffe')); O=WORK+'/out/'; W=WORK+'/w/'; U=os.path.abspath(os.environ.get('GIRAFFE_PHOTOS',WORK+'/photos'))+'/'
for d in (W,O): os.makedirs(d,exist_ok=True)
sys.path.append(ROOT+'/tools/rhino')      # (작은 그리기 rast.py는 코뿔소의 것을 함께 쓴다)
K=.00279                                  # 옆 사진의 한 픽셀(m): 뿔 끝까지 4.96 m
D=16.7; UN=955.0; UP=750.0; VH=1000.0; H=2.51      # 옆 사진(왼쪽을 봄): z=0의 자리, 카메라가 보는 자리, 눈높이의 줄, 눈높이(m)
def zy(u,v,x=0.0):
    """옆 사진의 픽셀 -> 모델의 (앞 z, 위 y). x: 그 점이 한가운데 면에서 사진 쪽(동물의 왼쪽)으로 나온 거리"""
    k=1-x/D; return (UN-UP)*K+(UP-u)*K*k,H+(VH-v)*K*k
def uv(z,y,x=0.0): k=1-x/D; return UP-(z-(UN-UP)*K)/K/k,VH+(H-y)/K/k
# 앞뒤 사진: 초점(픽셀), 카메라까지(z=0에서), 눈높이, 눈높이의 줄
FRONT=dict(f=6082.,Z=18.,Y=2.69,v=972.); REAR=dict(f=6714.,Z=18.,Y=2.006,v=1143.)
ABOVE=dict(f=8303.,Y=22.,z=.308); BELOW=dict(f=6050.,Y=9.9,z=1.233,v=577.5)
