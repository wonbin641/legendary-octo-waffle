"""구운 그림을 입힌 게임 메시를 게임의 셰이더와 같은 셈으로 그려 본다: show.py <이름> [단계 0~2] "눈;보는 곳;화각;너비;높이[;해]" ..."""
from place import W, O
import numpy as np, cv2, rast, sys, os, body as B, multiprocessing as mp
nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9); ss=B.ss; lin=lambda s:(np.asarray(s,float)/255.0)**2.2
class Model:
    def __init__(o,lv=0):
        d=np.load(W+'paint.npz'); o.t={k:d[k].astype(np.float32) for k in ('hair','sd','ao','tint','slope','wet')}; f=np.load(W+'final.npz'); o.V,o.N,o.T,o.w,o.U,o.M,o.F=[f['%s%d'%(k,lv)] for k in ('V','N','T','w','U','M','F')]; o.B=np.cross(o.N,o.T)*o.w[:,None]; o.X=[]
        if os.path.exists(W+'tack.npz') and lv<2: q=np.load(W+'tack.npz'); o.X=[(q['V%d'%min(lv,1)],q['F%d'%min(lv,1)],q['N%d'%min(lv,1)],q['M%d'%min(lv,1)])]
    def draw(o,eye,tgt,fov,w,h,sun=(.55,.8,.35),amb=.42,bg=(150,170,186),k=2,tack=False):
        W_,H=w*k,h*k; V,F,N,M=o.V,o.F,o.N,o.M; n0=len(V); f0=len(F)
        if tack and o.X: v,f,n,m=o.X[0]; V=np.r_[V,v]; F=np.r_[F,f+n0]; N=np.r_[N,n]; M=np.r_[M,m]
        P,_=rast.look(V,eye,tgt,fov,W_,H); a2=(P[F[:,1],0]-P[F[:,0],0])*(P[F[:,2],1]-P[F[:,0],1])-(P[F[:,2],0]-P[F[:,0],0])*(P[F[:,1],1]-P[F[:,0],1]); F_=F[a2*FACE>0]; tk=np.flatnonzero(a2*FACE>0)>=f0; tid,zb,bc=rast.raster(P,F_,W_,H); m=tid>=0; tt=tid[m]; f=F_[tt]; b=np.c_[bc[m],1-bc[m].sum(1)]; b=b/P[f][:,:,2]; b/=b.sum(1,keepdims=True); g3=lambda a: (a[f]*b[...,None]).sum(1); n=nz(g3(N)); p=g3(V); c4=g3(M); kd=M[f[:,0],0]; isT=tk[tt]; hide=(kd<.25)&~isT; hr=(kd>=.25)&(kd<.75)&~isT; ey=(kd>=.75)&~isT; ff=np.where(hide[:,None],f,0); q=(o.U[ff]*b[...,None]).sum(1); Uh=(o.U[np.where(hr[:,None],f,0)]*b[...,None]).sum(1); S=o.t['sd'].shape[0]; uv=np.c_[q[:,0]*S-.5,(1-q[:,1])*S-.5]; g=lambda a: rast.samp(o.t[a],uv); sl=g('slope'); tu,tv=o.T[ff[:,0]],o.B[ff[:,0]]; n=np.where(hide[:,None],nz(n-tu*sl[:,:1]-tv*sl[:,1:2]),n); hair=np.where(hide,g('hair')[:,0],0); sd=g('sd')[:,0]*6; dist=P[f][:,:,2].mean(1); px=dist*2*np.tan(np.radians(fov)/2)/H*1000; wd=np.maximum(px*.7,.35)+.25; s=ss(sd+hair*.45,-wd,wd)[:,None]; wt=g('wet')[:,:1]*2-1; fd=np.clip(-wt,0,1); D0=lin([46,33,29]); L0=lin([216,204,184]); dark=D0*(1-fd)+lin([92,70,58])*fd; c=dark*(1-s)+lin(g('tint'))*s; c=c*(1+.13*hair[:,None])
        gs=ss(c4[:,1:2],.30,.70); h_=c4[:,2:3]; ch=(D0*(1-gs)+L0*gs)*(.62+.45*h_)*(.80+.40*Uh[:,:1]); rk=Uh[:,1:2]*ss(h_,.35,.95); ch=ch*(1-rk)+lin([128,78,50])*(.55+.75*gs*.6+.3*Uh[:,:1])*rk; c=np.where(hr[:,None],ch,c); e2=c4[:,1:3]*2-1; ir=np.hypot(e2[:,0],e2[:,1]); pu=np.hypot(e2[:,0]*.75,e2[:,1]*1.5); ce=lin([33,21,14])*(1-ss(ir,.45,.7))[:,None]+lin([14,10,9])*ss(ir,.45,.7)[:,None]; ce=ce*ss(pu,.22,.30)[:,None]; c=np.where(ey[:,None],ce,c); c=np.where(isT[:,None],lin(c4[:,:3]*255),c)
        a=np.where(hide,g('ao')[:,0],1); wet=np.where(ey,1,np.where(hide,np.clip(wt[:,0],0,1),0)); l=nz(np.array(sun,float)); e=nz(np.array(eye,float)-p); hv=nz(l+e); nl=n@l; df=np.where(hr,np.clip(nl*.7+.3,0,1),np.clip(nl,0,1)); L=c*((df*1.55*(.4+.6*a)+amb*a*(.68+.32*n[:,1]))[:,None])+(np.clip((n*hv).sum(1),0,1)**np.where(ey,300,18)*np.where(ey,.9,np.where(isT,.04+.25*c4[:,3],.035+.25*wet))*(nl>0))[:,None]+c*(.25*np.clip(1-(n*e).sum(1),0,1)**3)[:,None]; im=np.empty((H,W_,3),np.float32); im[:]=lin(np.array(bg,float)); im[m]=L; im=np.clip(im,0,1)**(1/2.2)*255; return cv2.resize(im.astype(np.uint8),(w,h),interpolation=cv2.INTER_AREA)[...,::-1]
FACE=-1      # (화면의 y가 아래로 자라므로 앞면은 음수)
_M=None
def _one(v): p=v.split(';'); f=lambda s: tuple(float(q) for q in s.split(',')); return _M.draw(f(p[0]),f(p[1]),float(p[2]),int(p[3]),int(p[4]),*([f(p[5])] if len(p)>5 and p[5] else []),tack='tack' in p)
if __name__=='__main__':
    a=sys.argv[2:]; lv=0
    if a[0] in '012': lv=int(a[0]); a=a[1:]
    _M=Model(lv)
    with mp.get_context('fork').Pool(min(4,len(a))) as p: a=p.map(_one,a)
    h=max(i.shape[0] for i in a); im=np.hstack([cv2.copyMakeBorder(i,0,h-i.shape[0],0,4,cv2.BORDER_CONSTANT) for i in a]); cv2.imwrite(O+sys.argv[1]+'.jpg',im,[1,92]); print(im.shape)
