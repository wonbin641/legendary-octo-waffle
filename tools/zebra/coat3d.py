"""옆에서 안 보이는 곳(등줄기, 가슴 앞, 이마, 다리의 앞뒤)의 줄무늬를 겉면 위에서 이어 그린다.
   영상에서 읽은 곳은 붙들어 두고, 나머지는 스위프트-호엔버그 식(줄무늬가 저절로 생기는 식)을 메시 위에서 푼다: 이웃 줄무늬가 그대로 이어지고 어긋난 곳은 갈라진다."""
from place import W, O, K, zy, uv
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, time, body as B, relief as RL, coat2d as C2, rast
from scipy.ndimage import map_coordinates
from scipy.interpolate import RBFInterpolator as RB
from scipy.spatial import cKDTree
ss=C2.ss
def at(im,u,v): return map_coordinates(im,[(v-C2.BOX[2]+.5)*3-.5,(u-C2.BOX[0]+.5)*3-.5],order=1,mode='nearest')
_D=None
def sil(V,F):
    """옆 윤곽에서 안으로 몇 픽셀인지: 몸 전체와, 다리만(배 밑)"""
    import cv2
    u,v=uv(V[:,2],V[:,1]); P=np.c_[(u-C2.BOX[0]+.5)*3-.5,(v-C2.BOX[2]+.5)*3-.5,-V[:,0]]; t,_,_=rast.raster(P,F,C2.WD,C2.HT); return cv2.distanceTransform((t>=0).astype(np.uint8),cv2.DIST_L2,5)/3
LAM=[ # (z, y, 줄무늬 한 쌍의 너비 mm)
 (-.25,1.15,66),(.10,1.15,66),(-.50,1.15,62),(.38,1.35,58),(.60,1.40,60),(.85,1.45,62),(1.05,1.50,48),(.62,1.0,38),(.75,.95,44),(.85,1.05,50),(-.75,1.40,32),(-.88,1.25,28),(-.62,1.10,48),(-.78,1.0,52),(-.80,.85,48),(-.83,.65,38),(-.88,.50,32),(-.88,.30,28),(-.88,.15,26),(.58,.78,34),(.58,.62,32),(.59,.45,30),(.59,.30,27),(.60,.15,24),
 (1.24,1.45,30),(1.30,1.62,22),(1.40,1.50,20),(1.45,1.35,17),(1.35,1.30,34),(1.45,1.20,34),(1.52,1.25,20),(1.22,1.70,24),(-1.0,1.25,26),(-1.10,1.0,28)]
def lam(V): L=np.array(LAM); return np.clip(RB(L[:,:2],L[:,2],kernel='linear',smoothing=.02)(np.c_[V[:,2],V[:,1]]),15,70)*1e-3
def cotan(V,F):
    n=len(V); I=[];J=[];Q=[]; A=np.zeros(n)
    for a,b,c in ((0,1,2),(1,2,0),(2,0,1)): i,j,k=F[:,a],F[:,b],F[:,c]; p,q=V[i]-V[k],V[j]-V[k]; cr=np.linalg.norm(np.cross(p,q),axis=1); w=np.clip((p*q).sum(1)/np.maximum(cr,1e-14),-.6,8)*.5; I+=[i,j]; J+=[j,i]; Q+=[w,w]; A+=np.bincount(i,cr/6,n)
    M=sp.coo_matrix((np.concatenate(Q),(np.concatenate(I),np.concatenate(J))),(n,n)).tocsr(); return sp.diags(np.asarray(M.sum(1)).ravel())-M,np.maximum(A,1e-12)
def aniso(V,F,T,w):
    """줄이 뻗는 방향(T)으로만 번지는 연산자: 다리의 고리, 목을 두르는 줄이 끊기지 않게"""
    P=[V[F[:,k]] for k in range(3)]; n=np.cross(P[1]-P[0],P[2]-P[0]); a2=np.linalg.norm(n,axis=1); n/=np.maximum(a2,1e-14)[:,None]; g=[np.cross(n,P[(k+2)%3]-P[(k+1)%3])/np.maximum(a2,1e-14)[:,None] for k in range(3)]; t=T[F].mean(1); t-=n*(t*n).sum(1,keepdims=True); t/=np.maximum(np.linalg.norm(t,axis=1,keepdims=True),1e-9); q=[(g[k]*t).sum(1) for k in range(3)]; W_=w[F].mean(1)*a2*.5; I=[];J=[];Q=[]
    for i in range(3):
        for j in range(3): I.append(F[:,i]); J.append(F[:,j]); Q.append(W_*q[i]*q[j])
    return sp.coo_matrix((np.concatenate(Q),(np.concatenate(I),np.concatenate(J))),(len(V),)*2).tocsr()
def along(V,N):
    """줄이 뻗는 방향과 그 세기"""
    x,y,z=V.T; ax=np.zeros_like(V); w=np.full(len(V),.15); leg=(y<.74)&((z>.40)|(z<-.55)); ax[:]=(0,0,1); w[(z<-.5)&~leg]=.0; ax[leg]=(0,1,0); w[leg]=1.6; g=(z<-.55)&leg; ax[g]=(0,1,.45*0); nk=(z>.62)&(y>1.0)&(y<1.9)&(z<1.18); ax[nk]=(0,.62,.78); w[nk]=.5; br=(z>.55)&(y<1.12)&~leg; ax[br]=(0,1,0); w[br]=.8; tl=(z<-.96)&(y>.75)&(np.abs(x)<.06); ax[tl]=(0,.93,.35); w[tl]=1.6; return np.cross(ax,N),w
_P=None
def face(V):
    """이마와 콧등: 옆 윤곽의 앞줄과 나란한 가는 세로줄. 값, 몫"""
    global _P
    if _P is None: import shape as SH; q=np.array([p for p in SH.OUT if p[0]<446 and p[1]<330 and not (p[0]>440 and p[1]>200)],float); q=q[np.argsort(-q[:,1])]; C,_=RL.dense(q,.5); z,y=zy(C[:,0],C[:,1]); _P=(cKDTree(np.c_[z,y]),np.c_[z,y])
    x,y,z=V.T; d,i=_P[0].query(np.c_[z,y]); s=np.hypot(d,x); yy=_P[1][i,1]; la=np.interp(yy,[1.20,1.27,1.36,1.46,1.56,1.66,1.74],[.0072,.0085,.0110,.0138,.0158,.0168,.0180]); wob=.0011*np.sin(yy*31+1)+.0008*np.sin(yy*67); u=np.cos(2*np.pi*(s+wob)/la)*1.0; on=(z>1.18)*(y>1.2)*ss(yy,1.245,1.285)*(1-ss(yy,1.705,1.735)); lim=la*2.4; return u,on*(1-ss(s,lim-.004,lim+.004)),on*(1-ss(s,lim+.008,lim+.022))
def known(V,N,R,D):
    """겉면의 점마다 영상에서 읽은 값과 믿을 만한 정도"""
    x,y,z=V.T; u,v=uv(z,y); d=map_coordinates(D,[(v-C2.BOX[2]+.5)*3-.5,(u-C2.BOX[0]+.5)*3-.5],order=1); leg=(y<.80)&((z>.40)|(z<-.55)); o=at(R['out'],u,v); i=at(R['inn'],u,v); co=at(R['c'],u,v)*np.where(leg,ss(N[:,0],.12,.34),ss(N[:,0],.20,.42))*np.where((y>1.28)&(z<.45),ss(d,4.0,7.5),np.where(leg,ss(d,.3,1.6),np.where((z>.50)&(y<1.20),ss(d,3.5,8.0),ss(d,1.0,3.2)))); ff=np.where(z>0,at(R['ff'],u,v),at(R['fh'],u,v)); co=co*np.where(leg,1-(1-ss(ff,.10,.20)*(1-ss(ff,.84,.94)))*(1-ss(y,.70,.80)),1); ci=(at(R['ci'],u,v)>.98)*ss(-N[:,0],.20,.45)*ss(ff,.06,.16)*(1-ss(ff,.84,.94))*leg*(1-ss(y,.76,.80))
    bl=ss(-N[:,1],.12,.42)*(z>-.60)*(z<.46)*(y>.70)*(1-ss(y,.93,1.0)); co=co*(1-bl)+bl; o=o*(1-bl)+bl      # 배 밑은 흰 털
    fu,fa,fb=face(V); f=np.where(ci>co,i,o); c=np.maximum(co,ci)*(1-fb); return f*(1-fa)+fu*fa,np.maximum(c,fa)
def ventral(V,N):
    """배와 사타구니, 가슴 밑의 흰 털(1)"""
    x,y,z=V.T; belly=ss(-N[:,1],.15,.55)*ss(z,-.80,-.60)*(1-ss(z,.62,.74))*(1-ss(y,.86,.98)); groin=ss(-N[:,0],.0,.4)*ss(y,.70,.82)*(1-ss(z,-.50,-.42))*(1-ss(y,1.05,1.2)); arm=ss(-N[:,0],.0,.4)*ss(y,.66,.76)*ss(z,.40,.46)*(1-ss(z,.66,.74)); return np.maximum(np.maximum(belly,groin),arm)
def dorsal(V):
    """등줄기의 검은 줄(1)"""
    x,y,z=V.T; w=.0150+.0025*np.sin(z*23)+.0015*np.sin(z*61+1); back=B.mane_lo(np.clip(z,*B.MZ)); u,v=uv(z,y); return (1-ss(np.abs(x),w-.003,w+.003))*ss(z,-.945,-.90)*(1-ss(z,.40,.46))*ss(y,1.25,1.3)
def solve(V,F,N,R,steps=70,dt=1.0,r=.75,log=True):
    t=time.time(); D=sil(V,F); f,c=known(V,N,R,D); wh=ventral(V,N); do=dorsal(V); L,A=cotan(V,F); la=lam(V); T,tw=along(V,N); H=aniso(V,F,T,tw); n=len(V); f=np.clip(f*1.15,-1,1)
    # 처음 값: 가장 가까운 아는 점의 값(거리에 z를 더 무겁게: 줄이 곧게 넘어가게)
    k=c>.9; x,y,z=V.T; g=np.empty(n); lg=(y<.76)&((z>.40)|(z<-.55))
    for m,S in ((~lg,np.array([.8,.8,1.6])),(lg,np.array([.35,2.6,.35]))): _,i=cKDTree(V[k&m]*S).query(V[m]*S,k=1 if m is not lg else 6,workers=4); g[m]=f[k&m][i] if i.ndim==1 else f[k&m][i].mean(1)
    u=np.where(c>.5,f,g); u=u*(1-c)+f*c; force=np.maximum(wh*(1-c),do); tgt=np.where(do>wh*(1-c),-1.0,1.0)
    # 모르는 곳과 그 둘레만 푼다
    G=(L!=0).astype(np.int8); a=(c<.97); 
    for _ in range(14): a=(G@a.astype(np.float32))>0
    ix=np.flatnonzero(a); e=sp.diags((la[ix]/(2*np.pi))**2/A[ix]); q=e@L[ix][:,ix]; j=np.sqrt(dt); M=(sp.eye(len(ix))*(1+1j*j)-1j*j*q+dt*e@H[ix][:,ix]).tocsc(); lu=sl.splu(M,permc_spec='MMD_AT_PLUS_A',options=dict(SymmetricMode=True),diag_pivot_thresh=.01)
    if log: print('   모르는 곳',len(ix),'/',n,'분해 %.1fs'%(time.time()-t))
    x=u[ix]; cc=c[ix]; ff=f[ix]; fo=force[ix]; tg=tgt[ix]
    for s in range(steps): b=x+dt*r*x*(1-4/3*x*x*.75); y=lu.solve(b.astype(complex)).real; x=y*(1-cc)+ff*cc; x=x*(1-fo)+tg*fo
    u=u.copy(); u[ix]=x; u=u*(1-c)+f*c
    if log: print('   풀이 %.1fs'%(time.time()-t))
    return u,c
if __name__=='__main__':
    t=time.time(); d=np.load(W+'half.npz'); V,F,N=d['V'].astype(float),d['F'].astype(int),d['N'].astype(float); R=np.load(W+'coat2d.npz'); R={k:R[k] for k in ('out','c','inn','ci','ff','fh')}; u,c=solve(V,F,N,R); np.savez(W+'coat3d.npz',u=u.astype(np.float32),c=c.astype(np.float32)); s=ss(u,-.12,.12)[:,None]; col=np.array([30,34,40.])*(1-s)+np.array([205,222,232.])*s; M=V*[-1,1,1]; np.savez(W+'both.npz',V=np.r_[V,M],F=np.r_[F,F[:,::-1]+len(V)],eye=d['eye'],C=np.r_[col,col]); print('끝 %.1fs'%(time.time()-t))
