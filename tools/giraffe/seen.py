"""가죽을 입힌 모델을 눈으로 본다: python seen.py [보기...]   사진과 나란히: side front rear above below / 자유로운 보기: body head face neck chest legs knees hind back belly under crest
   -n=그림 이름(coat, hide, lab: 사진마다 다른 색), -f=0|1|2 눈과 긴 털까지 붙인 메시(final.py와 hair.py의 단계; -bald 털 없이)"""
from place import W, O, U
import numpy as np, numba as nb, cv2, sys, rast
from look import cam
@nb.njit(cache=True,fastmath=True)
def cutout(P,F,S,A,cutv,Wd,Hg,tid,zb,bc):
    """털의 세모꼴마다: 무늬가 성긴 곳은 건너뛴다"""
    ah,aw=A.shape
    for f in range(F.shape[0]):
        a,b,c=F[f,0],F[f,1],F[f,2]; ax,ay,az=P[a,0],P[a,1],P[a,2]; bx,by,bz=P[b,0],P[b,1],P[b,2]; cx,cy,cz=P[c,0],P[c,1],P[c,2]; ar=(bx-ax)*(cy-ay)-(by-ay)*(cx-ax)
        if ar==0.0 or not (ar==ar): continue
        x0=int(max(0,np.floor(min(ax,bx,cx)))); x1=int(min(Wd-1,np.ceil(max(ax,bx,cx)))); y0=int(max(0,np.floor(min(ay,by,cy)))); y1=int(min(Hg-1,np.ceil(max(ay,by,cy))))
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                w0=((bx-x)*(cy-y)-(by-y)*(cx-x))/ar; w1=((cx-x)*(ay-y)-(cy-y)*(ax-x))/ar; w2=1.0-w0-w1
                if w0<-1e-6 or w1<-1e-6 or w2<-1e-6: continue
                z=w0*az+w1*bz+w2*cz
                if z>=zb[y,x]: continue
                u=w0*S[a,0]+w1*S[b,0]+w2*S[c,0]; v=1-(w0*S[a,1]+w1*S[b,1]+w2*S[c,1]); i=int(min(max(u*aw,0),aw-1)); j=int(min(max(v*ah,0),ah-1))
                if A[j,i]<cutv: continue
                zb[y,x]=z; tid[y,x]=f; bc[y,x,0]=w0; bc[y,x,1]=w1
HAIR=None
def hairs(lv):
    global HAIR; h=np.load(W+'hair.npz'); HAIR={k:h['%s%d'%(k,lv)] for k in('V','N','U','S','W','M','F')}; s=cv2.imread(W+'strands.png').astype(np.float32)/255; HAIR.update(A=s[...,2].copy(),L=s[...,1].copy())
def shot(V,F,N,uv,C,P,w,h,x0=0,y0=0,k=1.0,bg=205,sun=(.15,.75,.35),col=None,eye=None,amb=.60,rgb=None,PH=None):
    """P: 사진의 픽셀(u,v,깊이). (x0,y0)부터 k배로 w×h"""
    q=np.c_[(P[:,0]-x0)*k,(P[:,1]-y0)*k,P[:,2]]; kp=(q[F][:,:,2]>.15).all(1)|(eye is None); f=F[kp]; tid,zb,bc=rast.raster(q,f,w,h); M=tid>=0; t=np.where(kp)[0][tid[M]]; b=np.c_[bc[M],1-bc[M].sum(1)]
    if eye: z=q[F[t]][:,:,2]; b=b/z; b/=b.sum(1,keepdims=True)
    n=(N[F[t]]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); q=(uv[t]*b[...,None]).sum(1); S=C.shape[0]; c=rast.samp(C,np.c_[q[:,0]*S-.5,(1-q[:,1])*S-.5]); l=np.array(sun); l=l/np.linalg.norm(l); lit=amb*(.86+.14*n[:,1])+(1.06-amb)*np.clip(n@l*.5+.5,0,1)**1.4; o=np.full((h,w,3),(bg/255)**2.2,np.float32); o[M]=c*lit[:,None]
    if PH is not None:
        H=HAIR; q=np.c_[(PH[:,0]-x0)*k,(PH[:,1]-y0)*k,PH[:,2]]; f=H['F'][(q[H['F']][:,:,2]>.15).all(1)|(eye is None)].astype(np.int32); tid[:]=-1; zb=zb.astype(np.float32); bc=bc.astype(np.float32); cutout(q,f,H['S'].astype(np.float64),H['A'],.40,w,h,tid,zb,bc); M=tid>=0; f=f[tid[M]]; b=np.c_[bc[M],1-bc[M].sum(1)]
        if eye: z=q[f][:,:,2]; b=b/z; b/=b.sum(1,keepdims=True)
        g=lambda a:(a[f]*b[...,None]).sum(1); n=g(H['N']); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=g(H['U']); m=g(H['M']); s=g(H['S']); c=rast.samp(C,np.c_[t[:,0]*S-.5,(1-t[:,1])*S-.5]); ah,aw=H['A'].shape; L=H['L'][np.clip(((1-s[:,1])*ah).astype(int),0,ah-1),np.clip((s[:,0]*aw).astype(int),0,aw-1)]
        lit=amb*(.86+.14*n[:,1])+(1.06-amb)*np.clip(n@l*.5+.5,0,1)**1.4; o[M]=c*((.32+1.36*L)*(.76+.48*m[:,0])*np.interp(m[:,1],[0,.3,.6],[.80,.95,1.06])*lit)[:,None]+(.0050*(.3+1.4*L))[:,None]
    return o
def done(o,s=1): o=(np.clip(o,0,1)**(1/2.2)*255).astype(np.uint8); return cv2.resize(o,None,fx=1/s,fy=1/s,interpolation=cv2.INTER_AREA) if s>1 else o
def final(lv=0):
    """다 붙인 메시(final.py): 눈과 혀까지"""
    d=np.load(W+'final.npz'); g=lambda k: d['%s%d'%(k,lv)]; F=g('F'); import bones as BN; tg=g('W')[:,[BN.IX['tong%d'%i] for i in range(1,6)]].sum(1); F=F[~(tg[F]>.3).any(1)]; return g('V').astype(float),F,g('N').astype(float),g('U').astype(float)[F]
def whole(name='near_uv'):
    d=np.load(W+name+'.npz'); V,F,N,uv,ur=d['V'].astype(float),d['F'],d['N'].astype(float),d['uv'].astype(float),d['uvr'].astype(float); n=len(V); R=np.array([-1,1,1.0]); return np.r_[V,V*R],np.r_[F,F[:,::-1]+n],np.r_[N,N*R],np.r_[uv,ur]
FREE={'lipc':[((.9,4.30,2.25),(.066,4.262,2.14),7),((.7,4.10,2.6),(.066,4.262,2.14),8),((.5,4.5,2.6),(.06,4.27,2.15),8)],'ear':[((1.1,4.65,1.55),(.16,4.50,1.56),16),((1.0,4.75,.9),(.14,4.50,1.56),18),((.9,4.1,1.0),(.14,4.45,1.58),18)],'nose':[((.75,4.45,3.1),(.03,4.30,2.25),15),((.9,4.33,2.3),(.05,4.29,2.24),22),((.05,4.45,3.3),(0,4.30,2.25),14)],'eye':[((1.0,4.58,2.15),(.15,4.52,1.83),14),((1.1,4.53,1.84),(.15,4.52,1.84),12),((.55,4.56,2.75),(.15,4.52,1.84),13)],'body':[((9,2.6,4.5),(0,2.3,.1),34),((1.2,2.6,11),(0,2.45,0),28),((-7.5,3.2,-7.5),(0,2.3,0),30)],'head':[((2.6,4.6,2.6),(.05,4.47,1.75),26),((.35,4.42,5.2),(0,4.45,1.8),17),((3.3,4.5,.6),(0,4.48,1.72),22)],'face':[((1.2,4.45,3.1),(.05,4.42,1.95),22),((1.9,4.55,1.9),(.06,4.47,1.9),20)],'neck':[((3.4,3.9,3.4),(0,3.45,.9),36),((.8,3.4,5.0),(0,3.45,.9),28),((-3.2,3.9,-1.9),(0,3.6,.8),38)],
 'chest':[((1.6,2.3,4.6),(0,2.35,.5),30),((3.6,2.6,2.6),(.1,2.4,.3),32)],'legs':[((4.4,1.2,3.0),(.1,1.0,0),34),((.9,.9,5.5),(.1,1.0,0),24),((-3.6,1.0,-4.2),(0,1.05,-.2),30)],'knees':[((1.5,.95,2.2),(.24,.85,.6),34),((1.6,.45,1.8),(.26,.25,.6),30),((1.6,.9,-2.4),(.28,1.0,-.8),34)],'hind':[((2.4,2.1,-3.2),(.1,1.9,-.6),36),((.3,2.3,-4.6),(0,2.0,-.8),30)],'back':[((1.4,5.2,-2.4),(0,2.6,-.2),36),((2.6,4.6,.6),(0,2.7,0),38)],'belly':[((2.4,.7,1.2),(0,1.9,0),44),((1.6,.5,-1.9),(0,1.9,-.2),44)],'under':[((.6,3.6,3.3),(0,4.35,1.9),24),((1.0,2.9,2.4),(0,3.6,1.1),40)],'crest':[((.5,5.25,-.1),(0,3.9,1.15),52),((-.9,4.6,-1.0),(0,3.9,1.0),44)]}
BOX={'side':(80,90,1500,1940),'front':(520,90,980,1940),'rear':(520,110,980,1940),'above':(520,20,980,1620),'below':(520,60,980,1700)}
if __name__=='__main__':
    A=[a for a in sys.argv[1:] if a[0]!='-'] or ['side']; nm=([a[3:] for a in sys.argv[1:] if a.startswith('-n=')] or ['coat'])[0]; C=(cv2.imread(W+nm+'.png').astype(np.float32)/255)**2.2; lv=[int(a[3:]) for a in sys.argv[1:] if a.startswith('-f=')]; G=final(lv[0]) if lv else whole(); hr=bool(lv) and '-bald' not in sys.argv
    if hr: hairs(lv[0])
    for a in A:
        p,*box=a.split(':')
        if p in BOX:
            x0,y0,x1,y1=BOX[p] if not box or not box[0] else [int(q) for q in box[0].split(',')]; k=float(box[1]) if len(box)>1 else .5; s=2; P=cam(G[0],p); o=done(shot(*G,C,P,int((x1-x0)*k*s),int((y1-y0)*k*s),x0,y0,k*s,PH=cam(HAIR['V'].astype(float),p) if hr else None),s); im=cv2.imread(U+p+'.png')[y0:y1,x0:x1]; im=cv2.resize(im,(o.shape[1],o.shape[0]),interpolation=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC); cv2.imwrite(O+'seen_%s.jpg'%p,np.hstack([im,o]),[1,92])
        else:
            L=[]
            for e,t,f in FREE[p]: w,h=640,760; s=2; P,_=rast.look(G[0],e,t,f,w*s,h*s); L.append(done(shot(*G,C,P,w*s,h*s,eye=e,PH=rast.look(HAIR['V'].astype(float),e,t,f,w*s,h*s)[0] if hr else None),s))
            cv2.imwrite(O+'seen_%s.jpg'%p,np.hstack(L),[1,92])
