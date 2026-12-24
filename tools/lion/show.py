"""가죽 그림을 입힌 몸을 그려 본다: python show.py [body|head] [자세]"""
from place import W, O
import numpy as np, cv2, sys, rast, pose as PO
def load(coat='coat.png'):
    d=np.load(W+'near_uv.npz'); V,F,N,Wt,uv=[d[k] for k in('V','F','N','W','uv')]; n=len(V); vv,ff,ww=PO.mirror(V.astype(float),F,Wt.astype(float)); half=len(F); return dict(V=vv,F=ff,W=PO.top4(ww),uv=np.r_[uv,uv[:,::-1]] if len(ff)==2*half else None,im=(cv2.imread(W+coat).astype(np.float32)/255)**2.2)
def shot(M,V,N,eye,tgt,fov,w,h,sun=(.5,.8,.5),ss=2,amb=.40):
    A,B_=w*ss,h*ss; F=M['F']; P,_=rast.look(V,eye,tgt,fov,A,B_); tid,zb,bc=rast.raster(P,F,A,B_); m=tid>=0; f=tid[m]; b=np.c_[bc[m],1-bc[m].sum(1)]; n=(N[F[f]]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=(M['uv'][f]*b[...,None]).sum(1); S=M['im'].shape[0]; mip=M['im'] if fov<16 else M.setdefault('mip',cv2.resize(M['im'],None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA)); s=mip.shape[0]; c=rast.samp(mip,np.c_[t[:,0]*s-.5,(1-t[:,1])*s-.5]); l=np.array(sun,float); l/=np.linalg.norm(l); k=np.clip(n@l,0,1)*1.9+amb*(1.0+.5*n[:,1]); im=np.empty((B_,A,3),np.float32); im[:]=.62; im[m]=c*k[:,None]; return (cv2.resize(im,(w,h),interpolation=cv2.INTER_AREA).clip(0,1)**(1/2.2)*255).astype(np.uint8)
if __name__=='__main__':
    what=sys.argv[1] if len(sys.argv)>1 else 'body'; ps=sys.argv[2] if len(sys.argv)>2 else None; M=load(); V=M['V']
    if ps: G,T=PO.world(PO.POSES[ps]); V=PO.skin(V,M['W'],G,T)
    N=rast.normals(V,M['F']); a=lambda *q,**k: shot(M,V,N,*q,**k)
    if what=='body': im=np.vstack([np.hstack([a((9,1.0,.1),(0,.72,.1),13,960,560),a((3.6,1.7,4.2),(0,.75,.15),20,960,560)]),np.hstack([a((3.4,1.6,-4.4),(0,.70,-.1),20,960,560,sun=(.6,.8,-.4)),a((0,1.35,4.6),(0,1.05,.8),16,480,560),a((2.6,-1.2,2.6),(0,.45,.1),26,480,560,sun=(.4,-.6,.5))])])
    if what=='head': im=np.hstack([a((0,1.45,3.2),(0,1.29,1.05),11,640,700),a((2.0,1.45,3.0),(0,1.29,1.05),10,640,700),a((3.2,1.32,1.1),(0,1.29,1.08),11,640,700)])
    cv2.imwrite(O+'show_%s.jpg'%what,im,[1,90])
