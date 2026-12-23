"""작은 z-버퍼 그리기: 사진과 같은 자리의 카메라로 모델을 그려 겹쳐 보고, 사진을 입힐 때 가려짐을 본다."""
import numpy as np, numba as nb
s=3.435/(2095-117); U0=117+2.18/s; V0=1428.0
@nb.njit(cache=True,fastmath=True)
def _r(P,F,W,H,tid,zb,bc):
    for f in range(F.shape[0]):
        a,b,c=F[f,0],F[f,1],F[f,2]
        ax,ay,az=P[a,0],P[a,1],P[a,2]; bx,by,bz=P[b,0],P[b,1],P[b,2]; cx,cy,cz=P[c,0],P[c,1],P[c,2]
        ar=(bx-ax)*(cy-ay)-(by-ay)*(cx-ax)
        if ar==0.0 or not (ar==ar): continue
        x0=int(max(0,np.floor(min(ax,bx,cx)))); x1=int(min(W-1,np.ceil(max(ax,bx,cx)))); y0=int(max(0,np.floor(min(ay,by,cy)))); y1=int(min(H-1,np.ceil(max(ay,by,cy))))
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                w0=((bx-x)*(cy-y)-(by-y)*(cx-x))/ar; w1=((cx-x)*(ay-y)-(cy-y)*(ax-x))/ar; w2=1.0-w0-w1
                if w0<-1e-6 or w1<-1e-6 or w2<-1e-6: continue
                z=w0*az+w1*bz+w2*cz
                if z<zb[y,x]: zb[y,x]=z; tid[y,x]=f; bc[y,x,0]=w0; bc[y,x,1]=w1
def raster(P,F,W,H):
    tid=np.full((H,W),-1,np.int32); zb=np.full((H,W),1e9,np.float32); bc=np.zeros((H,W,2),np.float32)
    _r(P.astype(np.float64),F.astype(np.int32),W,H,tid,zb,bc); return tid,zb,bc
# 카메라: 이름 -> (사진 좌표 u,v, 깊이) ; 앞·뒤는 원근
FR=dict(D=11.1,f=8903.0,vh=938.0,Hc=0.84,uc=1163.5)
BK=dict(D=13.0,f=808*(13.0-1.1),vh=0,Hc=0.0,uc=1166.0)
BK['vh']=1678-BK['f']*0.9/(BK['D']-1.1); BK['Hc']=0.9
ST=3.435/2030; SB=3.435/1866
def project(V,view):
    x,y,z=V[:,0],V[:,1],V[:,2]
    if view=='side': return np.c_[U0-z/s,V0-y/s,-x]
    if view=='front': d=FR['D']-z; return np.c_[FR['uc']+FR['f']*x/d,FR['vh']+FR['f']*(FR['Hc']-y)/d,d]   # 앞에서 보면 왼쪽 몸(+x)이 오른쪽
    if view=='back': d=BK['D']+z; return np.c_[BK['uc']-BK['f']*x/d,BK['vh']+BK['f']*(BK['Hc']-y)/d,d]
    if view=='top': return np.c_[100+(2.18-z)/ST,891+x/ST,-y]    # 사진 아래쪽이 왼쪽 몸(+x)
    if view=='bottom': return np.c_[88+(2.18-z)/SB,878-x/SB,y]
def normals(V,F):
    n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); N=np.zeros_like(V)
    for k in range(3):
        for c in range(3): N[:,c]+=np.bincount(F[:,k],n[:,c],len(V))
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
def shade(V,F,view,W=2336,H=1752,scale=0.5,col=None,N=None,L=(-.35,.8,.5),bg=255):
    P=project(V,view); P[:,:2]*=scale; w,h=int(W*scale),int(H*scale)
    if view=='bottom' or view in('side','front','back','top'): pass
    tid,zb,bc=raster(P,F,w,h); N=normals(V,F) if N is None else N
    m=tid>=0; f=F[tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]
    n=(N[f]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
    ax={'side':(1,0,0),'front':(0,0,1),'back':(0,0,-1),'top':(0,1,0),'bottom':(0,-1,0)}[view]
    # 보는 쪽 기준의 빛: 위-왼쪽에서
    e=np.array(ax,float); up=np.array((0,1,0) if view not in('top','bottom') else (1,0,0),float) if view!='top' else np.array((-1,0,0.)); r=np.cross(up,e); 
    l=e*L[2]+up*L[1]+r*L[0]; l/=np.linalg.norm(l); k=np.clip(n@l,0,1)*0.75+0.25*(0.5+0.5*(n@up))+0.06
    im=np.full((h,w,3),bg,np.float32); c=np.full((m.sum(),3),205.0) if col is None else (col[f]*b[...,None]).sum(1)
    im[m]=c*k[:,None]; return im.clip(0,255).astype(np.uint8),m,tid,bc
def look(V,eye,tgt,fov,w,h):
    e=np.array(eye,float); f=np.array(tgt,float)-e; f/=np.linalg.norm(f); r=np.cross(f,[0,1,0]); r/=np.linalg.norm(r); u=np.cross(r,f); d=V-e; k=(h/2)/np.tan(np.radians(fov)/2)
    z=d@f; return np.c_[w/2+k*(d@r)/z,h/2-k*(d@u)/z,z],(r,u,f)
def view3(V,F,eye,tgt=(0,.85,.35),fov=32,w=1000,h=640,col=None,N=None,sun=(.5,.8,.45),bg=(196,206,214),amb=.42,ss=2,spec=0.0,clay=205):
    W,H=w*ss,h*ss; P,_=look(V,eye,tgt,fov,W,H); tid,zb,bc=raster(P,F,W,H); N=normals(V,F) if N is None else N; m=tid>=0; f=F[tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]
    n=(N[f]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); p=(V[f]*b[...,None]).sum(1)
    l=np.array(sun,float); l/=np.linalg.norm(l); k=np.clip(n@l,0,1)*(1.18-amb)+amb*(.55+.45*n[:,1]); c=np.full((m.sum(),3),float(clay)) if col is None else (col[f]*b[...,None]).sum(1)
    im=np.empty((H,W,3),np.float32); im[:]=bg; im[m]=np.clip(c*k[:,None],0,255); import cv2; return cv2.resize(im.clip(0,255).astype(np.uint8),(w,h),interpolation=cv2.INTER_AREA)

def samp(im,uv):
    """그림에서 점 읽기(쌍선형)"""
    h,w=im.shape[:2]; x=np.clip(uv[:,0],0,w-1.001); y=np.clip(uv[:,1],0,h-1.001); i=x.astype(int); j=y.astype(int); fx=(x-i)[:,None]; fy=(y-j)[:,None]; a=im.reshape(h,w,-1).astype(np.float32)
    return a[j,i]*(1-fx)*(1-fy)+a[j,i+1]*fx*(1-fy)+a[j+1,i]*(1-fx)*fy+a[j+1,i+1]*fx*fy
