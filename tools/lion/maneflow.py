"""갈기의 결: 사진의 무늬 방향(구조 텐서)을 읽고, 어느 쪽이 끝인지는 큰 흐름(얼굴에서 뒤·아래로)으로 정한다."""
from place import W, O, U
import numpy as np, cv2
def tensor(im,s0=1.2,s1=11.0):
    g=cv2.GaussianBlur(cv2.cvtColor(im,cv2.COLOR_BGR2GRAY).astype(np.float32),(0,0),s0); x=cv2.Sobel(g,cv2.CV_32F,1,0); y=cv2.Sobel(g,cv2.CV_32F,0,1); b=lambda a: cv2.GaussianBlur(a,(0,0),s1); a,c,d=b(x*x),b(y*y),b(x*y); th=.5*np.arctan2(2*d,a-c)+np.pi/2; coh=np.sqrt((a-c)**2+4*d*d)/(a+c+1e-3); return np.cos(th),np.sin(th),coh
def spread(P,V,shape,step=8,s=120.0):
    """듬성듬성 정한 큰 흐름 (점, 방향)을 화면 전체로 부드럽게"""
    h,w=shape; X,Y=np.meshgrid(np.arange(0,w,step),np.arange(0,h,step)); q=np.zeros(X.shape+(2,)); t=np.zeros(X.shape)
    for p,v in zip(P,V): v=np.array(v,float); v/=np.linalg.norm(v); k=np.exp(-((X-p[0])**2+(Y-p[1])**2)/(2*s*s))+1e-9/((X-p[0])**2+(Y-p[1])**2+1); q+=k[...,None]*v; t+=k
    q/=np.linalg.norm(q,axis=2,keepdims=True)+1e-9; return cv2.resize(q.astype(np.float32),(w,h),interpolation=cv2.INTER_LINEAR)
# 큰 흐름: (사진의 자리, 화면의 방향 오른쪽·아래)
SIDE=[((1560,150),(.2,-1)),((1500,150),(-.7,-.7)),((1420,150),(-1,-.25)),((1330,190),(-1,.15)),((1230,250),(-1,.45)),((1130,320),(-1,.6)),((1040,390),(-.8,1)),((1460,280),(-.8,.6)),((1390,300),(-.7,.8)),((1300,350),(-.6,1)),((1200,400),(-.5,1)),((1100,430),(-.45,1)),((1010,500),(-.05,1)),((1540,380),(-.4,1)),((1470,430),(-.25,1)),((1380,480),(-.1,1)),((1280,520),(-.05,1)),((1180,560),(0,1)),((1080,600),(.05,1)),((1040,720),(.1,1)),((1580,520),(-.3,1)),((1530,580),(-.35,1)),((1460,640),(-.2,1)),((1380,720),(-.05,1)),((1280,740),(0,1)),((1180,700),(0,1)),((1090,820),(0,1)),((1420,820),(.05,1)),((1320,830),(.05,1))]
FRONT=[((778,200),(0,-1)),((700,190),(-.35,-1)),((856,190),(.35,-1)),((620,230),(-.8,-.8)),((936,230),(.8,-.8)),((540,270),(-1,-.3)),((1016,270),(1,-.3)),((600,330),(-1,.1)),((956,330),(1,.1)),((560,430),(-.9,.8)),((996,430),(.9,.8)),((470,430),(-.6,1)),((1086,430),(.6,1)),((540,560),(-.5,1)),((1016,560),(.5,1)),((430,600),(-.25,1)),((1126,600),(.25,1)),((560,720),(-.25,1)),((996,720),(.25,1)),((440,800),(-.05,1)),((1116,800),(.05,1)),((620,860),(.05,1)),((936,860),(-.05,1)),((778,880),(0,1)),((778,1100),(0,1)),((600,1050),(.1,1)),((956,1050),(-.1,1)),((420,1050),(.05,1)),((1136,1050),(-.05,1)),((778,1300),(0,1)),((560,1300),(.05,1)),((996,1300),(-.05,1))]
_C={}
def field(nm):
    if nm not in _C:
        im=cv2.imread(U+nm+'.png'); G=spread(*zip(*(SIDE if nm=='side' else FRONT)),im.shape[:2]); x,y,c=tensor(im); d=np.stack([x,y],-1); s=np.sign((d*G).sum(-1,keepdims=True)); d=d*s; k=np.clip((np.abs((d*G).sum(-1,keepdims=True))-.45)/.35,0,1)*np.clip(c[...,None]/.35,0,1)*.85; q=G*(1-k)+d*k; q=cv2.GaussianBlur(q.astype(np.float32),(0,0),6); _C[nm]=q/np.maximum(np.linalg.norm(q,axis=-1,keepdims=True),1e-6)
    return _C[nm]
if __name__=='__main__':
    a=[]
    for nm,(x0,y0,x1,y1) in (('side',(930,60,1720,960)),('front',(280,90,1280,1290))):
        q=field(nm); im=cv2.addWeighted(cv2.imread(U+nm+'.png'),.55,np.full_like(q[...,0],255,np.uint8)[...,None].repeat(3,2),.45,0)
        for y in range(y0,y1,26):
            for x in range(x0,x1,26): v=q[y,x]*20; cv2.arrowedLine(im,(int(x-v[0]/2),int(y-v[1]/2)),(int(x+v[0]/2),int(y+v[1]/2)),(200,0,0),2,cv2.LINE_AA,0,.35)
        c=im[y0:y1,x0:x1]; a.append(cv2.resize(c,None,fx=900/c.shape[0],fy=900/c.shape[0],interpolation=cv2.INTER_AREA))
    cv2.imwrite(O+'flow.jpg',np.hstack(a),[1,90])
