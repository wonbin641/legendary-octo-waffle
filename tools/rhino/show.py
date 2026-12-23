"""구운 그림을 입힌 낮은 모델을 그려 본다(그림, 높이 -> 법선, 간단한 빛)."""
import numpy as np, cv2, rast, sys
from head import O
class Model:
    def __init__(o,tex,nrm=None,file='near_uv',ao=None):
        o.ao=ao
        d=np.load(O+'../w/%s.npz'%file); V,F,N,uv=d['V'].astype(float),d['F'],d['N'].astype(float),d['uv']; P=V[F].reshape(-1,3); n=N[F].reshape(-1,3); t=np.arange(len(P)).reshape(-1,3); q=uv.reshape(-1,2); M=P*[-1,1,1]; nm=n*[-1,1,1]
        # 접선: 그림의 u 방향
        e1=P[t[:,1]]-P[t[:,0]]; e2=P[t[:,2]]-P[t[:,0]]; d1=q[t[:,1]]-q[t[:,0]]; d2=q[t[:,2]]-q[t[:,0]]; r=1/np.where(np.abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0])<1e-14,1e-14,d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]); tu=(e1*d2[:,1:]-e2*d1[:,1:])*r[:,None]; tv=(e2*d1[:,:1]-e1*d2[:,:1])*r[:,None]; tu/=np.maximum(np.linalg.norm(tu,axis=1,keepdims=True),1e-12); tv/=np.maximum(np.linalg.norm(tv,axis=1,keepdims=True),1e-12)
        o.V=np.r_[P,M]; o.F=np.r_[t,t[:,::-1]+len(P)]; o.N=np.r_[n,nm]; o.q=np.r_[q,q]; o.tu=np.r_[tu,tu*[-1,1,1]]; o.tv=np.r_[tv,tv*[-1,1,1]]; o.tex=tex; o.nrm=nrm
    def draw(o,eye,tgt,fov,w=960,h=640,sun=(.45,.85,.55),amb=.42,bg=(196,206,214),ss=2,spec=.04,expo=1.0,V=None,N=None):
        V=o.V if V is None else V; N=o.N if N is None else N; W,H=w*ss,h*ss; P,_=rast.look(V,eye,tgt,fov,W,H); tid,zb,bc=rast.raster(P,o.F,W,H); m=tid>=0; tt=tid[m]; f=o.F[tt]; b=np.c_[bc[m],1-bc[m].sum(1)]; iz=1/P[f][:,:,2]; b=b*iz; b/=b.sum(1,keepdims=True)
        n=(N[f]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); q=(o.q[f]*b[...,None]).sum(1); p=(V[f]*b[...,None]).sum(1); S=o.tex.shape[0]; uv=np.c_[q[:,0]*S-.5,(1-q[:,1])*S-.5]; c=(rast.samp(o.tex,uv)/255.0)**2.2
        if o.nrm is not None:
            g=rast.samp(o.nrm,uv); tu=o.tu[tt]; tv=o.tv[tt]; n=n-tu*g[:,:1]-tv*g[:,1:2]; n/=np.linalg.norm(n,axis=1,keepdims=True)
        oc=rast.samp(o.ao[...,None],uv)[:,0] if o.ao is not None else np.ones(len(p)); l=np.array(sun,float); l/=np.linalg.norm(l); e=np.array(eye,float)-p; e/=np.linalg.norm(e,axis=1,keepdims=True); hv=l+e; hv/=np.linalg.norm(hv,axis=1,keepdims=True); k=np.clip(n@l,0,1)*1.45*(.35+.65*oc)+amb*oc*(.62+.38*n[:,1]); sp=np.clip((n*hv).sum(1),0,1)**24*spec*(n@l>0)
        L=(c*k[:,None]+sp[:,None])*expo; im=np.empty((H,W,3),np.float32); im[:]=(np.array(bg)/255.0)**2.2; im[m]=L; im=np.clip(im,0,1)**(1/2.2)*255; return cv2.resize(im.astype(np.uint8),(w,h),interpolation=cv2.INTER_AREA)
VIEWS=[((5.4,1.25,2.6),(0,.84,.42),33),((1.1,1.25,6.0),(0,.86,.9),23),((-3.6,1.9,-4.2),(0,.85,.2),36),((1.7,1.15,3.6),(.04,.95,1.45),25)]
if __name__=='__main__':
    tex=cv2.imread(O+'../w/%s.png'%(sys.argv[1] if len(sys.argv)>1 else 'col0')); nr=np.load(O+'../w/%s.npy'%sys.argv[2]) if len(sys.argv)>2 else None; M=Model(tex,nr); a=[M.draw(*v) for v in VIEWS]; cv2.imwrite(O+'show.jpg',np.vstack([np.hstack(a[:2]),np.hstack(a[2:])]),[1,90])
