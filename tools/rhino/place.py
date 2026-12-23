"""자리: 사진 다섯 장은 RHINO_PHOTOS(기본 build/rhino/photos)에 side.png front.png back.png top.png underside.png,
   만드는 중의 배열과 그림은 RHINO_WORK(기본 build/rhino) 아래 w/, 눈으로 볼 그림은 out/."""
import os
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../..'))
WORK=os.path.abspath(os.environ.get('RHINO_WORK',ROOT+'/build/rhino')); O=WORK+'/out/'; U=os.path.abspath(os.environ.get('RHINO_PHOTOS',WORK+'/photos'))+'/'
for d in (WORK+'/w',O): os.makedirs(d,exist_ok=True)
