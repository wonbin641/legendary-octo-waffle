"""영상의 한 장면을 앞뒤 장면과 겹쳐 세 배로 또렷하게 키운다: still.py walk|graze 장면번호 [반폭] -> w/<walk|graze>_<번호>.png
   얼룩말은 천천히 움직이므로 광학 흐름으로 앞뒤 장면을 이 장면의 자리로 옮겨 평균 내고(잡음이 사라짐), 다시 줄였을 때 원래 장면이 되도록 되쏜다."""
from place import W, FILMS
import cv2, numpy as np, sys, os, time
K=3
def frames(n,a,b):
    c=cv2.VideoCapture(FILMS+n+'.mp4'); o={}; i=0
    while True:
        ok,f=c.read()
        if not ok or i>b: break
        if i>=a: o[i]=f
        i+=1
    return o
def run(n,i,h=12):
    t=time.time(); fr=frames(n,i-h,i+h); R=fr[i]; H,Wd=R.shape[:2]; g0=cv2.cvtColor(R,cv2.COLOR_BGR2GRAY); dis=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); dis.setFinestScale(0); dis.setPatchStride(3)
    yy,xx=np.mgrid[0:H*K,0:Wd*K].astype(np.float32); bx=(xx+.5)/K-.5; by=(yy+.5)/K-.5; ref=cv2.remap(R,bx,by,cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE).astype(np.float32); S=ref.copy(); Ws=np.ones((H*K,Wd*K,1),np.float32); rb=cv2.GaussianBlur(ref,(0,0),2.0)
    for s in (1,-1):
        fl=None
        for d in range(1,h+1):
            I=fr.get(i+s*d)
            if I is None: break
            fl=dis.calc(g0,cv2.cvtColor(I,cv2.COLOR_BGR2GRAY),None if fl is None else fl.copy()); f=cv2.resize(cv2.GaussianBlur(fl,(0,0),1.2),(Wd*K,H*K),interpolation=cv2.INTER_LINEAR); q=cv2.remap(I,bx+f[...,0],by+f[...,1],cv2.INTER_LANCZOS4,borderMode=cv2.BORDER_REPLICATE).astype(np.float32); e=np.abs(cv2.GaussianBlur(q,(0,0),2.0)-rb).sum(2); w=np.exp(-(e/22.0)**2)[...,None]; S+=q*w; Ws+=w
    o=S/Ws; base=o.copy()
    for it in range(6): lo=cv2.resize(cv2.GaussianBlur(o,(0,0),1.5),(Wd,H),interpolation=cv2.INTER_AREA); b=cv2.resize(cv2.GaussianBlur(base,(0,0),.41),(Wd,H),interpolation=cv2.INTER_AREA); o+=cv2.resize(b-lo,(Wd*K,H*K),interpolation=cv2.INTER_CUBIC)*.8
    cv2.imwrite(W+'%s_%03d.png'%(n,i),o.clip(0,255).astype(np.uint8)); print(n,i,'겹친 양 가운데값 %.1f'%np.median(Ws),'%.0fs'%(time.time()-t))
if __name__=='__main__': run(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]) if len(sys.argv)>3 else 12)
