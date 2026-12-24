"""몸과 털을 함께 그려 본다(털은 무늬로 오려 낸다): python hairshot.py <이름> [자세] [단계]"""
from place import W, O
import numpy as np, numba as nb, cv2, sys, rast, seen as SE, pose as PO
@nb.njit(cache=True,fastmath=True)
def _cut(P,F,S,A,cutv,Wd,Hg,tid,zb,bc):
    ah,aw=A.shape
    for f in range(F.shape[0]):
        a,b,c=F[f,0],F[f,1],F[f,2]
        ax,ay,az=P[a,0],P[a,1],P[a,2]; bx,by,bz=P[b,0],P[b,1],P[b,2]; cx,cy,cz=P[c,0],P[c,1],P[c,2]
        if az<.05 or bz<.05 or cz<.05: continue
        ar=(bx-ax)*(cy-ay)-(by-ay)*(cx-ax)
        if ar==0.0 or not (ar==ar): continue
        x0=int(max(0,np.floor(min(ax,bx,cx)))); x1=int(min(Wd-1,np.ceil(max(ax,bx,cx)))); y0=int(max(0,np.floor(min(ay,by,cy)))); y1=int(min(Hg-1,np.ceil(max(ay,by,cy))))
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                w0=((bx-x)*(cy-y)-(by-y)*(cx-x))/ar; w1=((cx-x)*(ay-y)-(cy-y)*(ax-x))/ar; w2=1.0-w0-w1
                if w0<-1e-6 or w1<-1e-6 or w2<-1e-6: continue
                z=w0*az+w1*bz+w2*cz
                if z>=zb[y,x]: continue
                u=w0*S[a,0]+w1*S[b,0]+w2*S[c,0]
                if u>=0:
                    v=1-(w0*S[a,1]+w1*S[b,1]+w2*S[c,1]); i=int(min(max(u*aw,0),aw-1)); j=int(min(max(v*ah,0),ah-1))
                    if A[j,i]<cutv: continue
                zb[y,x]=z; tid[y,x]=f; bc[y,x,0]=w0; bc[y,x,1]=w1
def load(lv=0,fn='mane.npz'):
    d=np.load(W+fn); M={k:d['%s%d'%(k,lv)] for k in('V','N','U','S','W','M','F')}; M['im']=(cv2.imread(W+'mane.png').astype(np.float32)/255)**2.2; s=cv2.imread(W+'strands.png').astype(np.float32)/255; M['A'],M['L']=s[...,2].copy(),s[...,1].copy(); return M
def pose(M,ps):
    if not ps: return M['V'],M['N']
    G,T=PO.world(PO.POSES[ps] if isinstance(ps,str) else ps); V=PO.skin(M['V'],M['W'],G,T); N=np.einsum('nb,bij,nj->ni',M['W'],G,M['N']); return V,N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
def shot(B,Bv,Bn,H,Hv,Hn,eye,tgt,fov,w,h,sun=(.5,.8,.5),ss=2,amb=.42,cut=.42,body=True):
    A_,B_=w*ss,h*ss; tid=np.full((B_,A_),-1,np.int32); zb=np.full((B_,A_),1e9,np.float32); bc=np.zeros((B_,A_,2),np.float32); l=np.array(sun,float); l/=np.linalg.norm(l); im=np.empty((B_,A_,3),np.float32); im[:]=.62
    if body:
        P,_=rast.look(Bv,eye,tgt,fov,A_,B_); rast._r(P,B['F'].astype(np.int32),A_,B_,tid,zb,bc); m=tid>=0; f=tid[m]; b=np.c_[bc[m],1-bc[m].sum(1)]; n=(Bn[B['F'][f]]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=(B['uv'][f]*b[...,None]).sum(1); S=B['im'].shape[0]; c=rast.samp(B['im'],np.c_[t[:,0]*S-.5,(1-t[:,1])*S-.5]); im[m]=c*(np.clip(n@l,0,1)*1.9+amb*(1+.5*n[:,1]))[:,None]
    tid[:]=-1; P,_=rast.look(Hv,eye,tgt,fov,A_,B_); _cut(P,H['F'].astype(np.int32),H['S'],H['A'],cut,A_,B_,tid,zb,bc); m=tid>=0; f=H['F'][tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; g=lambda k: (k[f]*b[...,None]).sum(1); n=g(Hn); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=g(H['U']); q=g(H['M']); s=g(H['S']); h_,w_=H['im'].shape[:2]; c=rast.samp(H['im'],np.c_[t[:,0]*w_-.5,(1-t[:,1])*h_-.5]); ah,aw=H['A'].shape; L=np.where(s[:,0]>=0,H['L'][np.clip(((1-s[:,1])*ah).astype(int),0,ah-1),np.clip((s[:,0]*aw).astype(int),0,aw-1)],.35)
    c=c*(.62+.76*L)[:,None]*(.70+.60*q[:,0])[:,None]*(.45+.55*np.clip(q[:,1]*2.2,0,1))[:,None]; k=np.clip(n@l*.80+.20,0,1)*1.75+amb*(1+.5*n[:,1]); im[m]=c*k[:,None]; return (cv2.resize(im,(w,h),interpolation=cv2.INTER_AREA).clip(0,1)**(1/2.2)*255).astype(np.uint8)
if __name__=='__main__':
    what=sys.argv[1]; ps=sys.argv[2] if len(sys.argv)>2 and sys.argv[2]!='-' else None; lv=int(sys.argv[3]) if len(sys.argv)>3 else 0; B=SE.load(lv); Bv,Bn=SE.posed(B,ps); H=load(lv); Hv,Hn=pose(H,ps); a=lambda *q,**k: shot(B,Bv,Bn,H,Hv,Hn,*q,**k)
    if what=='mane': im=np.vstack([np.hstack([a((-7,1.1,.62),(0,1.02,.62),11.5,760,720),a((0,1.35,6.4),(0,1.05,.8),11.5,760,720)]),np.hstack([a((3.4,1.6,3.2),(0,1.02,.6),17,760,720),a((-2.6,1.9,-3.0),(0,1.02,.4),19,760,720,sun=(-.4,.8,-.5))])])
    if what=='face': im=np.hstack([a((0,1.45,3.2),(0,1.24,1.0),16,760,860),a((2.1,1.45,2.9),(0,1.24,.95),16,760,860)])
    if what=='body': im=np.vstack([np.hstack([a((9,1.0,.1),(0,.80,.1),14,960,600),a((3.6,1.7,4.2),(0,.80,.15),21,960,600)]),np.hstack([a((3.4,1.6,-4.4),(0,.75,-.1),21,960,600,sun=(.6,.8,-.4)),a((-9,1.0,.1),(0,.80,.1),14,960,600,sun=(-.5,.8,.3))])])
    cv2.imwrite(O+'hair_%s.jpg'%what,im,[1,91])
