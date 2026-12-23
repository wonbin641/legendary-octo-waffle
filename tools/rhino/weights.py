"""뼈의 가중치: 자리로 정한 몫을 겉면 위에서 번지게(열 퍼짐) 해서 부드럽게. 반쪽 가운데 해상도에서 풀고 저장."""
import mouth as MO
import numpy as np, time, rast, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree
from head import O; import body as B, bones as BN, shape as SH
s,U0,V0=SH.s,SH.U0,SH.V0; IX=BN.IX
import ctypes as ct_; from meshoptimizer._loader import lib as _L
_L.meshopt_simplifyWithAttributes.restype=ct_.c_size_t
_L.meshopt_simplifyWithAttributes.argtypes=[ct_.POINTER(ct_.c_uint),ct_.POINTER(ct_.c_uint),ct_.c_size_t,ct_.POINTER(ct_.c_float),ct_.c_size_t,ct_.c_size_t,ct_.POINTER(ct_.c_float),ct_.c_size_t,ct_.POINTER(ct_.c_float),ct_.c_size_t,ct_.POINTER(ct_.c_ubyte),ct_.c_size_t,ct_.c_float,ct_.c_uint,ct_.POINTER(ct_.c_float)]
def simp(V,F,n,err=.02,lock=None,at=None,aw=None,opt=0):
    """n: 남길 삼각형 수, err: 허용 어긋남(크기에 대한 비율), at/aw: 함께 지킬 값과 무게"""
    fp=lambda a: a.ctypes.data_as(ct_.POINTER(ct_.c_float)); ip=lambda a: a.ctypes.data_as(ct_.POINTER(ct_.c_uint))
    I=np.ascontiguousarray(F,np.uint32).ravel().copy(); d=np.zeros(len(I),np.uint32); V=np.ascontiguousarray(V,np.float32).copy(); e=ct_.c_float(0)
    at=np.zeros((len(V),1),np.float32) if at is None else np.ascontiguousarray(at,np.float32).copy(); aw=np.zeros(at.shape[1],np.float32) if aw is None else np.ascontiguousarray(aw,np.float32).copy()
    lk=None if lock is None else np.ascontiguousarray(lock,np.uint8).copy()
    k=_L.meshopt_simplifyWithAttributes(ip(d),ip(I),len(I),fp(V),len(V),12,fp(at),4*at.shape[1],fp(aw),at.shape[1],None if lk is None else lk.ctypes.data_as(ct_.POINTER(ct_.c_ubyte)),int(n)*3,float(err),int(opt),ct_.byref(e))
    return d[:k].reshape(-1,3).astype(np.int64),float(e.value)
def compact(F,*A):
    u=np.unique(F); r=-np.ones(F.max()+1,int); r[u]=np.arange(len(u)); return (r[F],u)+tuple(a[u] for a in A)
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
def lineu(P,v):      # 사진 위의 선(u at v)
    P=np.array(sorted(P,key=lambda p:p[1]),float); return np.interp(v,P[:,1],P[:,0])
def prior(V):
    x,y,z=V.T; u=U0-z/s; v=V0-y/s; n=len(V); W=np.zeros((n,BN.NB)); w=np.zeros((n,BN.NB))      # W: 몫, w: 폭(m)
    def dist(X,Y,Z,f): return f(X,Y,Z)
    # ---- 몸통: 앞뒤로 나눔. 목과 머리의 경계는 사진의 접힌 골을 따라 비스듬
    ush=lineu([(1010,430),(962,520),(938,600),(914,676),(884,750),(862,812),(850,860),(845,914),(852,971),(868,1040),(880,1100)],v)    # 어깨 앞의 골
    uck=lineu([(690,420),(704,560),(730,620),(748,690),(758,760),(762,830),(757,900),(742,960),(731,1010),(735,1100)],v)             # 뺨 뒤의 골
    q=(u-uck)/np.maximum(ush-uck,20)       # 0: 뺨 골, 1: 어깨 골
    head=1-ss(q,-.12,.12); trunk=ss(q,.86,1.14); n2=(1-head)*(1-ss(q,.36,.64)); n1=(1-head)*(1-trunk)-n2; n1=np.maximum(n1,0)
    pel=ss(-z,.55,.95); che=ss(z,-.20,.10); loi=np.clip(1-pel-che,0,1)
    T=np.zeros((n,BN.NB)); T[:,IX['head']]=head; T[:,IX['neck2']]=n2; T[:,IX['neck1']]=n1; T[:,IX['pelvis']]=trunk*pel; T[:,IX['chest']]=trunk*che; T[:,IX['loin']]=trunk*loi
    # 배: 아래쪽 가운데
    b=.75*ss(-y,-.86,-.60)*ss(z,-.75,-.45)*(1-ss(z,.02,.30))*(1-ss(x,.42,.60)); T*=(1-b)[:,None]; T[:,IX['belly']]+=b
    # 아래턱: 입꼬리와 입술선 아래
    j=MO.jaw(x,y,z); T*=(1-j)[:,None]; T[:,IX['jaw']]+=j
    # 어깨뼈: 어깨 판의 가운데에서 가장 크게
    sc=.80*ss(z,.10,.30)*(1-ss(q*0+z,.66,.86))*ss(x,.22,.42)*(1-ss(y,1.22,1.48))*trunk; T*=(1-sc)[:,None]; T[:,IX['scap_l']]+=sc
    # ---- 앞다리: 치마 살 아래의 관
    zs=[-9,.27,.30,.34,.40,.50,.57,.67,.76,.80,9]; ysk=np.interp(z,zs,[.560,.560,.575,.640,.675,.700,.725,.722,.718,.735,.735])      # 치마 아랫단의 높이
    d=B.leg(np.asarray(x),np.asarray(y),np.asarray(z),B.FORE); ins=1-ss(d,.012,.050)            # 다리 관에 가까움
    out=ss(x,.24,.32); yt=ysk*out+(.70)*(1-out)
    lg=ins*(1-ss(y,yt-.012,yt+.012))*ss(z,.05,.15)*(1-ss(z,.84,.95)); fz=(y<.30)&(z>0)&(z<1.0); lg=np.where(fz,1.0,lg)
    sk=.42*(1-lg)*(1-ss(y-ysk,.0,.20))*ss(x,.20,.32)*ss(z,.20,.32)*(1-ss(z,.74,.88))        # 치마 살은 위팔을 조금 따라감
    T*=(1-sk)[:,None]; T[:,IX['hum_l']]+=sk
    def tube(T,lg,ax,names,cuts):       # 축을 따라 나눔
        K=[1-ss(ax,c-h,c+h) for c,h in cuts]+[np.ones(n)]; T*=(1-lg)[:,None]; q=np.zeros(n)      # K: 자른 곳보다 위(축의 작은 쪽)에 있는 몫. 차례로 커진다
        for nm,k in zip(names,K): T[:,IX[nm]]+=lg*np.clip(k-q,0,1); q=k
        return T
    # 앞다리 축: 높이(팔꿈치 둘레는 비스듬)
    af=y+.25*(z-.45)*ss(y,.45,.60)
    T=tube(T,lg,-af,['ffoot_l','can_l','car_l','fore_l','elb_l','hum_l'][::-1],[(-.690,.010),(-.575,.010),(-.430,.008),(-.345,.008),(-.128,.008)])
    # ---- 뒷다리와 넓적다리
    th=ss(-z,.70,.84)*(1-ss(y,.98,1.26))*ss(x,.05,.18); th=np.where(z<-1.2,th*ss(x,.03,.10),th); T*=(1-th*.92)[:,None]; T[:,IX['thigh_l']]+=th*.92
    d=B.leg(np.asarray(x),np.asarray(y),np.asarray(z),B.HIND); ins=1-ss(d,.015,.060); hl=ins*(1-ss(y,.660,.700))*(z<-.55); hl=np.where((y<.34)&(z<-.5)&(z>-1.42),1.0,hl)
    rim=.82*(1-ss(d,.02,.20))*(1-ss(y,.60,.92))*ss(-z,.78,.98); hl=np.maximum(hl,rim)      # 엉덩이 살의 아랫단은 정강이를 따라간다(다리를 내디딜 때 자락처럼 뾰족하게 처지지 않게)
    ah=y+.45*(z+1.02)*ss(y,.42,.60)                 # 정강이는 뒤로 기울어 있다
    T=tube(T,hl,-ah,['thigh_l','stif_l','shank_l','hock_l','meta_l','hfoot_l'],[(-.760,.010),(-.640,.010),(-.405,.008),(-.285,.008),(-.128,.008)])
    # ---- 귀
    P,Uu=B.ear_surface(); m=(np.abs(x-.27)<.22)&(y>1.28)&(np.abs(z-1.27)<.25); de=np.full(n,9.0); tt=np.zeros(n); dd,ii=cKDTree(P[::3]).query(V[m]); de[m]=dd; tt[m]=Uu[::3][ii,0]
    e=(1-ss(de,.012,.022))*ss(tt,.06,.16); T*=(1-e)[:,None]; T[:,IX['ear_l']]+=e
    # ---- 꼬리
    Tq=np.array(B.TAIL); dq=np.r_[0,np.cumsum(np.hypot(*np.diff(Tq[:,:2],axis=0).T))]; tq=np.linspace(0,dq[-1],600); Cq=np.c_[np.interp(tq,dq,Tq[:,0]),np.interp(tq,dq,Tq[:,1])]; Rq=np.interp(tq,dq,Tq[:,2]); m=(z<-1.12)&(x<.14)&(y>.6); dd,ii=cKDTree(Cq).query(np.c_[z[m],y[m]]); r=np.hypot(dd,x[m])-Rq[ii]; k=np.zeros(n); k[m]=(1-ss(r,.010,.030))*ss(tq[ii],.045,.075); at=np.zeros(n); at[m]=tq[ii]
    J=[np.interp(BN.REST[IX[c]][2],Cq[::-1,0],tq[::-1]) for c in ('tail1','tail2','tail3','tail4')]; T*=(1-k)[:,None]
    c=[ss(at,j-.02,j+.02) for j in J[1:]]; T[:,IX['tail1']]+=k*(1-c[0]); T[:,IX['tail2']]+=k*(c[0]-c[1]); T[:,IX['tail3']]+=k*(c[1]-c[2]); T[:,IX['tail4']]+=k*c[2]
    # 번지는 폭: 몸통 넓게, 다리는 관절에서 알맞게, 머리·뿔·귀·발은 좁게
    wd=np.full(n,.10); wd=np.where(head>.5,.028,wd); nk=(n1+n2); wd=wd*(1-nk)+.060*nk; wd=wd*(1-lg)+.036*lg; wd=wd*(1-hl)+.036*hl; wd=np.where(y<.17,.018,wd); wd=wd*(1-j)+.010*j; near=np.abs(ysk-y)<.05; wd=np.where(near&(z>.2)&(z<.85)&(x>.2),.022,wd); wd=wd*(1-e)+.016*e; wd=wd*(1-k)+.030*k
    return T/np.maximum(T.sum(1,keepdims=True),1e-9),wd
def cotan(V,F):
    n=len(V); I=[];J=[];K=[]; A=np.zeros(n)
    for a,b,c in ((0,1,2),(1,2,0),(2,0,1)):
        e1=V[F[:,b]]-V[F[:,a]]; e2=V[F[:,c]]-V[F[:,a]]; cr=np.linalg.norm(np.cross(e1,e2),axis=1); ct=np.clip((e1*e2).sum(1)/np.maximum(cr,1e-12),-1.0,4.0)*.5; I+=[F[:,b],F[:,c]]; J+=[F[:,c],F[:,b]]; K+=[ct,ct]; np.add.at(A,F[:,a],cr/6)
    L=sp.coo_matrix((np.concatenate(K),(np.concatenate(I),np.concatenate(J))),(n,n)).tocsr(); L.data=np.maximum(L.data,1e-4); return L,A
def smooth(V,F,T,wd):
    L,A=cotan(V,F); C=L.tocoo(); k=C.data*(np.minimum(wd[C.row],wd[C.col])**2); G=sp.coo_matrix((k,(C.row,C.col)),C.shape).tocsr(); G=sp.diags(np.asarray(G.sum(1)).ravel())-G; M=sp.diags(A)
    S=sl.splu((M+.5*G).tocsc()); X=T
    for _ in range(2): X=S.solve(A[:,None]*X)      # 두 번: 가장자리가 더 부드러움
    X=np.maximum(X,0); return X/X.sum(1,keepdims=True)
if __name__=='__main__':
    t=time.time(); d=np.load(O+'../w/half.npz'); V,F=d['V'].astype(np.float64),d['F']; f,e=simp(V,F,70000); f,u,v=compact(f,V); print('가운데 해상도 면',len(f),'어긋남 %.2g'%e,'%.1fs'%(time.time()-t))
    T,wd=prior(v); X=smooth(v,f,T,wd); print('번짐 %.1fs'%(time.time()-t)); np.savez(O+'../w/mid.npz',V=v,F=f,W=X.astype(np.float32),T=T.astype(np.float32),wd=wd)
    import cv2; import colorsys; col=np.array([[255*q for q in colorsys.hsv_to_rgb((i*.381966)%1,.35+.6*((i*7)%3)/2,.95)] for i in range(BN.NB)]); a=[]
    for A_ in (T,X):
        c=A_@col
        for eye,tg,fov in (((6.2,1.1,1.4),(0,.86,.35),32),((-4.6,.9,3.2),(0,.80,.35),36)): a.append(rast.view3(v,f,eye,tgt=tg,fov=fov,w=960,h=560,col=c,amb=.75))
    cv2.imwrite(O+'w.jpg',np.vstack([np.hstack(a[:2]),np.hstack(a[2:])]),[1,86]); print('끝 %.1fs'%(time.time()-t))
