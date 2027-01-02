"""거리함수의 연장: 부드러운 합치기와 빼기, 타원체, 휜 대롱(단면이 자리마다 다른 납작한 대롱). 점은 (n,3), 단위 m."""
import numpy as np
from scipy.interpolate import PchipInterpolator as PC
from scipy.spatial import cKDTree
def smin(a,b,k): h=np.clip(0.5+0.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((np.asarray(q)-a)/(b-a),0,1))
unit=lambda v: np.asarray(v,float)/np.linalg.norm(v)
def rot(pitch=0.0,yaw=0.0,roll=0.0):
    """도. pitch: 앞이 들림(옆에서 봄), yaw: 앞이 왼쪽(+x)으로 돎, roll: 왼쪽이 들림. 열이 물체의 x, y, z 축"""
    p,y,r=np.radians([pitch,yaw,roll]); cp,sp,cy,sy,cr,sr=np.cos(p),np.sin(p),np.cos(y),np.sin(y),np.cos(r),np.sin(r)
    X=np.array([[1,0,0],[0,cp,sp],[0,-sp,cp]]); Y=np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]); Z=np.array([[cr,-sr,0],[sr,cr,0],[0,0,1]]); return Y@X@Z
class Ell:
    """타원체: 가운데 c, 반지름 r(물체의 x, y, z), 돌림 R, 모남 n"""
    def __init__(o,c,r,R=None,n=2.0): o.c=np.array(c,float); o.r=np.array(r,float); o.R=np.eye(3) if R is None else np.asarray(R,float); o.n=n; e=np.sqrt(((o.R*o.r)**2).sum(1))*(1.0 if n<=2 else 1.25); o.lo,o.hi=o.c-e,o.c+e
    def __call__(o,P):
        q=np.abs((P-o.c)@o.R); n=o.n; a=(q/o.r)**n; k=np.maximum(a.sum(1),1e-9)**(1/n); g=np.sqrt(((np.maximum(q,1e-6)**(n-1)/o.r**n)**2).sum(1))*k**(1-n); return (k-1)/np.maximum(g,.35/o.r.max())
class Loft:
    """휜 대롱. pts: (x, y, z, 옆 반폭, 위 반두께, 아래 반두께); up: 위쪽(점마다 다를 수 있음); cap: 두 끝의 둥근 길이; n: 모남"""
    def __init__(o,pts,up=(0,1,0),n=2.0,cap=(None,None),m=500,lin=False):
        T=np.array([(*p,p[4]) if len(p)==5 else tuple(p) for p in pts],float); U=np.array(up,float); U=np.tile(U,(len(T),1)) if U.ndim==1 else U
        d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(T[:,:3],axis=0),axis=1))]; t=np.linspace(0,d[-1],m); f=(lambda y:np.interp(t,d,y)) if lin or len(T)<3 else (lambda y:PC(d,y)(t)); o.C=np.stack([f(T[:,k]) for k in range(6)],1); U=np.stack([f(U[:,k]) for k in range(3)],1)
        g=np.gradient(o.C[:,:3],axis=0); g/=np.linalg.norm(g,axis=1,keepdims=True); U-=g*(U*g).sum(1,keepdims=True); U/=np.linalg.norm(U,axis=1,keepdims=True); o.T,o.U,o.S=g,U,np.cross(U,g); o.n=n; o.t=t/d[-1]; o.len=d[-1]
        e=[min(o.C[0,3],o.C[0,4]) if cap[0] is None else cap[0],min(o.C[-1,3],o.C[-1,4]) if cap[1] is None else cap[1]]; o.cap=np.where(np.arange(m)<m//2,e[0],e[1]); o.k=cKDTree(o.C[:,:3]); r=o.C[:,3:].max()*1.05+max(e)*.2; o.lo,o.hi=o.C[:,:3].min(0)-r,o.C[:,:3].max(0)+r
    def at(o,P):
        """가장 가까운 자리(표본 사이까지)와 그 자리에서의 옆, 위, 앞뒤. o.c_: 그 자리의 옆 반폭과 두께들"""
        d,i=o.k.query(P); m=len(o.C)-1; w=i.astype(float); ds=o.len/m
        for _ in range(3):
            j=np.minimum(w.astype(int),m-1); r=(w-j)[:,None]; L=lambda A: A[j]*(1-r)+A[j+1]*r; q=P-L(o.C[:,:3]); t=(q*L(o.T)).sum(1); w=np.clip(w+np.clip(t/ds,-1.5,1.5)*.8,np.maximum(i-3,0),np.minimum(i+3,m))
        j=np.minimum(w.astype(int),m-1); r=(w-j)[:,None]; q=P-L(o.C[:,:3]); return w,(q*L(o.S)).sum(1),(q*L(o.U)).sum(1),(q*L(o.T)).sum(1)
    def of(o,A,w): j=np.minimum(w.astype(int),len(o.C)-2); r=w-j; return A[j]*(1-r)+A[j+1]*r
    def __call__(o,P):
        w,s,u,t=o.at(P); n=o.n; a=o.of(o.C[:,3],w); b=np.where(u>0,o.of(o.C[:,4],w),o.of(o.C[:,5],w)); c=np.where(w<len(o.C)/2,o.cap[0],o.cap[-1]); s,u,t=[np.maximum(np.abs(v),1e-6) for v in (s,u,t)]; k=np.maximum((s/a)**n+(u/b)**n+(t/c)**n,1e-9)**(1/n)
        g=np.sqrt((s**(n-1)/a**n)**2+(u**(n-1)/b**n)**2+(t**(n-1)/c**n)**2)*k**(1-n); return (k-1)/np.maximum(g,.35/np.maximum(a,b))
def _box(f,P,p,pad): return np.where(((P>p.lo-pad)&(P<p.hi+pad)).all(1))[0]
def add(f,P,p,k=.02,pad=None):
    m=_box(f,P,p,max(k*1.8,.015) if pad is None else pad)
    if len(m): f[m]=smin(f[m],p(P[m]),k)
    return f
def cut(f,P,p,k=.01,pad=None):
    m=_box(f,P,p,max(k*1.8,.015) if pad is None else pad)
    if len(m): f[m]=smax(f[m],-p(P[m]),k)
    return f
def union(P,ps,k):
    f=np.full(len(P),.5)
    for p in ps: f=add(f,P,p,k,pad=.10)
    return f
class Slab:
    """높이마다 자른 덩어리: rows = (y, 앞 끝 z, 뒤 끝 z, 옆 반폭, 모남). 위아래로 부풀어 있어도 거리가 맞게 기울기까지 셈한다"""
    def __init__(o,rows,pad=.03):
        T=np.array(sorted(rows),float); o.y=T[:,0]; o.p=[PC(T[:,0],T[:,k],extrapolate=False) for k in range(1,5)]; o.lo=np.array([-T[:,3].max(),T[0,0],T[:,2].min()]); o.hi=np.array([T[:,3].max(),T[-1,0],T[:,1].max()]); o.dp=[q.derivative() for q in o.p]
    def __call__(o,P):
        x,y,z=np.abs(P[:,0]),P[:,1],P[:,2]; c=np.clip(y,o.y[0],o.y[-1]); zf,zr,w,n=[q(c) for q in o.p]; df,dr,dw,_=[q(c) for q in o.dp]; m=(zf+zr)/2; a=(zf-zr)/2; s=np.sign(z-m); u=np.maximum(np.abs(z-m)/a,1e-6); v=np.maximum(x/w,1e-6); k=np.maximum(u**n+v**n,1e-9)**(1/n)
        gu=(u/k)**(n-1); gv=(v/k)**(n-1); du=-(s*(df+dr)/2+u/k*(df-dr)/2)/a; dv=-v/k*dw/w; g=np.sqrt((gu/a)**2+(gv/w)**2+(gu*du+gv*dv)**2); f=(k-1)/np.maximum(g,.3/np.maximum(a,w)); Q=np.c_[x,y,z]; b=np.maximum(np.maximum(o.lo-Q,Q-o.hi),0); b=np.sqrt((b*b).sum(1)); f=np.maximum(f,np.maximum(y-o.y[-1],o.y[0]-y)); return np.where(b>0,np.maximum(f,b),f)

class Hull:
    """앞뒤로 늘어선 단면의 덩어리: rows = (z, 위 y, 아래 y, 가장 넓은 높이, 옆 반폭, 옆 모남 p, 위쪽 모남 q, 아래쪽 모남 r)
       단면은 (|x|/w)^p + (|y-ym|/b)^q = 1. 단면 안에서 잰 거리에, 그 방향의 겉면이 앞뒤로 기운 만큼을 곱한다(겉면에서 멀면 덜: 끝이 좁아지는 곳에서 거리가 터무니없이 작아지지 않게).
       soft: 가운데(x=0) 능선을 둥글게 하는 너비(반폭에 대한 비율)
       ends = (뒤 끝의 z, 앞 끝의 z): 첫 단면과 마지막 단면에서 끝점까지는 타원처럼 둥글게 오므라든다(ey = 두 끝점의 높이)"""
    def __init__(o,rows,ends=None,ey=(None,None),soft=.22):
        o.s=soft; o.sc=1/(np.sqrt(1+soft*soft)-soft)
        T=np.array(sorted(rows),float); o.z=T[:,0]; o.p=[PC(T[:,0],T[:,k],extrapolate=False) for k in range(1,8)]; o.dp=[q.derivative() for q in o.p[:4]]; o.e=ends or (T[0,0],T[-1,0]); o.ey=[T[i,3] if y is None else y for i,y in zip((0,-1),ey)]; o.lo=np.array([-T[:,4].max(),T[:,2].min(),o.e[0]]); o.hi=np.array([T[:,4].max(),T[:,1].max(),o.e[1]])
    def __call__(o,P):
        x,y,z=np.abs(P[:,0]),P[:,1],P[:,2]; c=np.clip(z,o.z[0],o.z[-1]); t,b,m,w,p,q,r=[f(c) for f in o.p]; dt,db,dm,dw=[f(c).copy() for f in o.dp]; t,b,m,w=[a.copy() for a in (t,b,m,w)]; d=np.zeros(len(z))
        for i,s_ in ((0,-1),(1,1)):
            n=(z-o.z[0 if i==0 else -1])*s_>0; l=abs(o.e[i]-o.z[0 if i==0 else -1])
            if l<1e-6 or not n.any():
                if n.any(): d[n]=np.abs(z[n]-o.z[0 if i==0 else -1])
                continue
            D=z[n]-o.z[0 if i==0 else -1]; a=np.abs(D)/l; j=np.minimum(a,.9975); D=np.sign(D)*j*l; k=np.sqrt(1-j*j); g=-j/k/l*s_; e=o.ey[i]; u=ss(j,0,1); du=6*j*(1-j)/l*s_; d[n]=np.maximum(a-.9975,0)*l
            T_,B_,M_,W_=[np.maximum(v[n]+D*dv[n],lo) for v,dv,lo in ((t,dt,-9),(b,db,-9),(m,dm,-9),(w,dw,.01))]; M=M_; y0=M+(e-M)*u; dy=dm[n]*(1-u)+(e-M)*du      # 마지막 단면의 기울기를 이어 가면서 오므라든다(이음매에 모서리가 서지 않게)
            dt[n]=dy+(T_-M)*g+(dt[n]-dm[n])*k; db[n]=dy+(B_-M)*g+(db[n]-dm[n])*k; t[n],b[n]=y0+(T_-M)*k,y0+(B_-M)*k; dm[n]=dy; dw[n]=W_*g+dw[n]*k; w[n]=W_*k; m[n]=y0
        s=np.sign(y-m); up=s>=0; h=np.where(up,t-m,m-b); dh=np.where(up,dt-dm,dm-db); n=np.where(up,q,r); ux=x/w; ur=np.sqrt(ux*ux+o.s**2); uu=ux/ur*o.sc; u=np.maximum((ur-o.s)*o.sc,1e-6); v=np.maximum(np.abs(y-m)/h,1e-6); S=u**p+v**n; e=2/(p+n); k=S**e
        gx=p*u**(p-1)*uu/w; gy=n*v**(n-1)/h; j=e*S**(e-1); gz=(gx*ux*dw+gy*(s*dm+v*dh))/np.maximum(k,.2); a=np.hypot(gx,gy); co=a/np.maximum(np.hypot(a,gz),1e-9); far=ss(k,1.10,1.9); f=(k-1)/np.maximum(a*j,.45/np.maximum(w,h))*(co+(1-co)*far)
        return np.where(d>0,np.hypot(np.maximum(f,0),d),f)
class Leg:
    """높이마다 가로로 자른 다리: rows = (y, 가운데 x, 가운데 z, 옆 반폭, 앞 반깊이, 뒤 반깊이), n = 모남. 단면은 (|x-xc|/w)^n + (|z-zc|/d)^n = 1 이고, 겉면이 위아래로 기운 만큼을 거리에 곱한다.
       굽은 대롱(Loft)은 많이 꺾인 무릎의 오목한 쪽에 금이 가서 다리에는 이것을 쓴다"""
    def __init__(o,rows,n=2.15,pad=.05):
        T=np.array(sorted(rows),float); o.y=T[:,0]; o.n=n; o.p=[PC(T[:,0],T[:,k],extrapolate=False) for k in range(1,6)]; o.dp=[q.derivative() for q in o.p]; o.lo=np.array([(T[:,1]-T[:,3]).min(),T[0,0],(T[:,2]-T[:,5]).min()]); o.hi=np.array([(T[:,1]+T[:,3]).max(),T[-1,0],(T[:,2]+T[:,4]).max()])
    def __call__(o,P):
        x,y,z=P.T; c=np.clip(y,o.y[0],o.y[-1]); X,Z,w,f,b=[q(c) for q in o.p]; dX,dZ,dw,df,db=[q(c) for q in o.dp]; n=o.n; sx,sz=np.sign(x-X),np.sign(z-Z); a=np.where(sz>=0,f,b); da=np.where(sz>=0,df,db); u=np.maximum(np.abs(x-X)/w,1e-6); v=np.maximum(np.abs(z-Z)/a,1e-6); k=np.maximum(u**n+v**n,1e-9)**(1/n); gu=(u/k)**(n-1); gv=(v/k)**(n-1)
        gy=-(gu*(sx*dX+u*dw)/w+gv*(sz*dZ+v*da)/a)/np.maximum(k,.3); h=np.hypot(gu/w,gv/a); far=ss(k,1.15,2.2); g=np.sqrt(h*h+(gy*(1-far))**2); d=np.maximum(y-o.y[-1],o.y[0]-y); r=(k-1)/np.maximum(g,.4/np.maximum(a,w)); return np.where(d>0,np.hypot(np.maximum(r,0),d),np.maximum(r,d))
