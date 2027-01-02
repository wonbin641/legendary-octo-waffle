"""가죽을 입힌 모델을 눈으로 본다: python seen.py [보기...]   사진과 나란히: side front rear above below / 자유로운 보기: body head face neck chest legs knees hind back belly under crest
   -n=그림 이름(coat), -lab(사진마다 다른 색으로)"""
from place import W, O, U
import numpy as np, cv2, sys, rast
from look import cam
def shot(V,F,N,uv,C,P,w,h,x0=0,y0=0,k=1.0,bg=205,sun=(.15,.75,.35),col=None,eye=None,amb=.60,rgb=None):
    """P: 사진의 픽셀(u,v,깊이). (x0,y0)부터 k배로 w×h"""
    q=np.c_[(P[:,0]-x0)*k,(P[:,1]-y0)*k,P[:,2]]; kp=(q[F][:,:,2]>.15).all(1)|(eye is None); f=F[kp]; tid,zb,bc=rast.raster(q,f,w,h); M=tid>=0; t=np.where(kp)[0][tid[M]]; b=np.c_[bc[M],1-bc[M].sum(1)]
    if eye: z=q[F[t]][:,:,2]; b=b/z; b/=b.sum(1,keepdims=True)
    n=(N[F[t]]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); q=(uv[t]*b[...,None]).sum(1); S=C.shape[0]; c=rast.samp(C,np.c_[q[:,0]*S-.5,(1-q[:,1])*S-.5]); l=np.array(sun); l=l/np.linalg.norm(l); lit=amb*(.86+.14*n[:,1])+(1.06-amb)*np.clip(n@l*.5+.5,0,1)**1.4; o=np.full((h,w,3),(bg/255)**2.2,np.float32); o[M]=c*lit[:,None]; return o
def done(o,s=1): o=(np.clip(o,0,1)**(1/2.2)*255).astype(np.uint8); return cv2.resize(o,None,fx=1/s,fy=1/s,interpolation=cv2.INTER_AREA) if s>1 else o
def whole(name='near_uv'):
    d=np.load(W+name+'.npz'); V,F,N,uv,ur=d['V'].astype(float),d['F'],d['N'].astype(float),d['uv'].astype(float),d['uvr'].astype(float); n=len(V); R=np.array([-1,1,1.0]); return np.r_[V,V*R],np.r_[F,F[:,::-1]+n],np.r_[N,N*R],np.r_[uv,ur]
FREE={'body':[((9,2.6,4.5),(0,2.3,.1),34),((1.2,2.6,11),(0,2.45,0),28),((-7.5,3.2,-7.5),(0,2.3,0),30)],'head':[((2.6,4.6,2.6),(.05,4.47,1.75),26),((.35,4.42,5.2),(0,4.45,1.8),17),((3.3,4.5,.6),(0,4.48,1.72),22)],'face':[((1.2,4.45,3.1),(.05,4.42,1.95),22),((1.9,4.55,1.9),(.06,4.47,1.9),20)],'neck':[((3.4,3.9,3.4),(0,3.45,.9),36),((.8,3.4,5.0),(0,3.45,.9),28),((-3.2,3.9,-1.9),(0,3.6,.8),38)],
 'chest':[((1.6,2.3,4.6),(0,2.35,.5),30),((3.6,2.6,2.6),(.1,2.4,.3),32)],'legs':[((4.4,1.2,3.0),(.1,1.0,0),34),((.9,.9,5.5),(.1,1.0,0),24),((-3.6,1.0,-4.2),(0,1.05,-.2),30)],'knees':[((1.5,.95,2.2),(.24,.85,.6),34),((1.6,.45,1.8),(.26,.25,.6),30),((1.6,.9,-2.4),(.28,1.0,-.8),34)],'hind':[((2.4,2.1,-3.2),(.1,1.9,-.6),36),((.3,2.3,-4.6),(0,2.0,-.8),30)],'back':[((1.4,5.2,-2.4),(0,2.6,-.2),36),((2.6,4.6,.6),(0,2.7,0),38)],'belly':[((2.4,.7,1.2),(0,1.9,0),44),((1.6,.5,-1.9),(0,1.9,-.2),44)],'under':[((.6,3.6,3.3),(0,4.35,1.9),24),((1.0,2.9,2.4),(0,3.6,1.1),40)],'crest':[((.5,5.25,-.1),(0,3.9,1.15),52),((-.9,4.6,-1.0),(0,3.9,1.0),44)]}
BOX={'side':(80,90,1500,1940),'front':(520,90,980,1940),'rear':(520,110,980,1940),'above':(520,20,980,1620),'below':(520,60,980,1700)}
if __name__=='__main__':
    A=[a for a in sys.argv[1:] if a[0]!='-'] or ['side']; nm=([a[3:] for a in sys.argv[1:] if a.startswith('-n=')] or ['coat'])[0]; C=(cv2.imread(W+nm+'.png').astype(np.float32)/255)**2.2; G=whole()
    for a in A:
        p,*box=a.split(':')
        if p in BOX:
            x0,y0,x1,y1=BOX[p] if not box or not box[0] else [int(q) for q in box[0].split(',')]; k=float(box[1]) if len(box)>1 else .5; s=2; P=cam(G[0],p); o=done(shot(*G,C,P,int((x1-x0)*k*s),int((y1-y0)*k*s),x0,y0,k*s),s); im=cv2.imread(U+p+'.png')[y0:y1,x0:x1]; im=cv2.resize(im,(o.shape[1],o.shape[0]),interpolation=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC); cv2.imwrite(O+'seen_%s.jpg'%p,np.hstack([im,o]),[1,92])
        else:
            L=[]
            for e,t,f in FREE[p]: w,h=640,760; s=2; P,_=rast.look(G[0],e,t,f,w*s,h*s); L.append(done(shot(*G,C,P,w*s,h*s,eye=e),s))
            cv2.imwrite(O+'seen_%s.jpg'%p,np.hstack(L),[1,92])
