"""뼈의 가중치: 자리로 정한 몫을 겉면 위에서 번지게(열 퍼짐) 해서 부드럽게. 왼쪽 반에서 풀고 저장."""
from place import W, O, K, zy, uv
import numpy as np, time, rast, scipy.sparse as sp, scipy.sparse.linalg as sl, ctypes as ct
from scipy.spatial import cKDTree
import body as B, bones as BN, relief as RL
from meshoptimizer._loader import lib as _L
IX=BN.IX; ss=B.ss
_L.meshopt_simplifyWithAttributes.restype=ct.c_size_t
_L.meshopt_simplifyWithAttributes.argtypes=[ct.POINTER(ct.c_uint),ct.POINTER(ct.c_uint),ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.POINTER(ct.c_ubyte),ct.c_size_t,ct.c_float,ct.c_uint,ct.POINTER(ct.c_float)]
def simp(V,F,n,err=.02,lock=None,at=None,aw=None,opt=0):
    """n: 남길 삼각형 수, err: 허용 어긋남(크기에 대한 비율), at/aw: 함께 지킬 값과 무게"""
    fp=lambda a: a.ctypes.data_as(ct.POINTER(ct.c_float)); ip=lambda a: a.ctypes.data_as(ct.POINTER(ct.c_uint)); I=np.ascontiguousarray(F,np.uint32).ravel().copy(); d=np.zeros(len(I),np.uint32); V=np.ascontiguousarray(V,np.float32).copy(); e=ct.c_float(0)
    at=np.zeros((len(V),1),np.float32) if at is None else np.ascontiguousarray(at,np.float32).copy(); aw=np.zeros(at.shape[1],np.float32) if aw is None else np.ascontiguousarray(aw,np.float32).copy(); lk=None if lock is None else np.ascontiguousarray(lock,np.uint8).copy()
    k=_L.meshopt_simplifyWithAttributes(ip(d),ip(I),len(I),fp(V),len(V),12,fp(at),4*at.shape[1],fp(aw),at.shape[1],None if lk is None else lk.ctypes.data_as(ct.POINTER(ct.c_ubyte)),int(n)*3,float(err),int(opt),ct.byref(e)); return d[:k].reshape(-1,3).astype(np.int64),float(e.value)
def compact(F,*A): u=np.unique(F); r=-np.ones(F.max()+1,int); r[u]=np.arange(len(u)); return (r[F],u)+tuple(a[u] for a in A)
def lineu(P,v): P=np.array(sorted(P,key=lambda p:p[1]),float); return np.interp(v,P[:,1],P[:,0])
def seg(V,a,b,ra,rb):
    """뼈 토막에서의 거리 / 반지름"""
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((V-a)@d)/(d@d),0,1); return np.linalg.norm(V-a-t[:,None]*d,axis=1)/(ra+(rb-ra)*t)
def prior(V):
    x,y,z=V.T; u,v=uv(z,y); n=len(V); T=np.zeros((n,BN.NB)); R=lambda b: BN.REST[IX[b]]
    # ---- 몸통, 목, 머리: 뺨 뒤의 골과 어깨 앞의 골 사이를 셋으로
    uck=lineu([(470,100),(474,140),(481,175),(487,215),(489,250),(487,285),(483,320)],v); ush=lineu([(712,190),(692,235),(668,272),(645,315),(626,360),(608,400),(592,450)],v); q=(u-uck)/np.maximum(ush-uck,15)
    head=1-ss(q,-.13,.13); trunk=ss(q,.84,1.16); a=ss(q,.26,.46); b=ss(q,.58,.80); n3=(1-head)*(1-a); n2=(1-head)*a*(1-b); n1=np.maximum((1-head)*b-trunk,0); pel=ss(-z,.40,.76); che=ss(z,-.30,.05); loi=np.clip(1-pel-che,0,1)
    for k,w in (('head',head),('neck3',n3),('neck2',n2),('neck1',n1),('pelvis',trunk*pel),('chest',trunk*che),('loin',trunk*loi)): T[:,IX[k]]=w
    def put(k,w): T[:]=T*(1-w)[:,None]; T[:,IX[k]]+=w
    put('belly',.70*ss(-y,-.98,-.74)*ss(z,-.58,-.36)*(1-ss(z,.08,.34))*(1-ss(x,.30,.42)*0))
    s,t,_=RL.lip(y,z); jl=np.clip(ss(s,-.0015,.0045)*(z>1.33)*(1-ss(t,.985,1.0)),0,1); uj=lineu([(421,330.2),(440,309),(462,284),(480,262)],v); back=ss(v-np.interp(u,[421,440,462,480],[331,311,287,266]),-6,10)*ss(u,417,424)*(1-ss(u,470,488)); put('jaw',head*np.clip(np.maximum(jl,back)*ss(-t,-1.0,-.0)*0+np.maximum(jl,back),0,1))
    # ---- 어깨: 어깨뼈는 몸통의 살을 조금, 위팔은 어깨 끝에서 팔꿈치까지
    sc=.72*(1-ss(seg(V,(.10,1.36,.40),(.17,1.03,.64),.12,.13),.55,1.55))*ss(x,.05,.13); put('scap_l',sc)
    hu=.95*(1-ss(seg(V,(.150,1.00,.66),(.140,.80,.575),.115,.105),.62,1.75))*ss(x,.015,.085); put('hum_l',hu)
    def tube(lg,ax,names,cuts):
        T[:]=T*(1-lg)[:,None]; q=np.zeros(n)
        for nm,(c,h) in zip(names,cuts+[(9,.1)]): k=1-ss(ax,c-h,c+h); T[:,IX[nm]]+=lg*np.clip(k-q,0,1); q=k
    d=B.leg(x,y,z,B.FORE); lg=(1-ss(d,.010,.045))*(1-ss(y,.74,.86))*(z>.2); lg=np.where((y<.66)&(z>.2),1.0,lg); tube(lg,-(y-.25*(z-.58)*ss(y,.6,.75)),['hum_l','elb_l','fore_l','car_l','can_l','past_l','hoof_l'],[(-.875,.02),(-.795,.02),(-.490,.007),(-.412,.007),(-.176,.010),(-.083,.007)])
    # ---- 넓적다리와 뒷다리: 허벅지는 옆구리의 살까지 조금 물고 간다
    th=.96*ss(-z,.50,.68)*(1-ss(y,1.04,1.27))*ss(x,.015,.10); th=np.maximum(th,.96*(1-ss(seg(V,(.15,1.05,-.79),(.16,.84,-.68),.17,.15),.7,1.55))*ss(x,.02,.09)); put('thigh_l',th)
    d=B.leg(x,y,z,B.HIND); hl=(1-ss(d,.012,.060))*(1-ss(y,.80,.92))*(z<-.4); hl=np.where((y<.70)&(z<-.45),1.0,hl); hl=np.where((z<-1.03)|((z<-.985)&(y>.7)),0,hl); w=ss(y,.42,.50)*(1-ss(y,.66,.74)); w2=ss(y,.68,.76); ah=y+w*.9*(z+.862)-w2*.35*(z+.72); tube(hl,-ah,['thigh_l','stif_l','shank_l','hock_l','meta_l','hpast_l','hhoof_l'],[(-.862,.018),(-.785,.018),(-.605,.010),(-.532,.010),(-.176,.010),(-.083,.007)])
    # ---- 귀와 꼬리
    P,U=B.ear_surface(); m=(y>1.62)&(np.abs(z-1.22)<.20); de=np.full(n,9.0); tt=np.zeros(n); dd,ii=cKDTree(P[::3]).query(V[m]); de[m]=dd; tt[m]=U[::3][ii,0]; put('ear_l',(1-ss(de,.010,.020))*ss(tt,.02,.13))
    Q=np.array(B.TAIL); dq=np.r_[0,np.cumsum(np.hypot(*np.diff(Q[:,:2],axis=0).T))]; tq=np.linspace(0,dq[-1],800); Cq=np.c_[np.interp(tq,dq,Q[:,0]),np.interp(tq,dq,Q[:,1])]; Rq=np.interp(tq,dq,Q[:,2]); m=(z<-.90)&(x<.10)&(y>.6); dd,ii=cKDTree(Cq).query(np.c_[z[m],y[m]]); r=np.hypot(dd,x[m])-Rq[ii]; k=np.zeros(n); at=np.zeros(n); k[m]=(1-ss(r,.006,.030))*ss(tq[ii],.045,.095); at[m]=tq[ii]
    J=[tq[np.argmin(np.hypot(Cq[:,0]-R(c)[2],Cq[:,1]-R(c)[1]))] for c in ('tail2','tail3','tail4','tail5')]; T*=(1-k)[:,None]; c=[ss(at,j-.03,j+.03) for j in J]; p=1.0
    for nm,lo,hi in zip(('tail1','tail2','tail3','tail4','tail5'),[np.ones(n)]+c,c+[np.zeros(n)]): T[:,IX[nm]]+=k*(lo-hi)
    # 번지는 폭(m): 몸통은 넓게, 다리는 관절에 맞게, 얼굴·귀·발은 좁게
    leg=np.maximum(lg,hl); nk=n1+n2+n3; wd=np.full(n,.085); wd=wd*(1-nk)+.060*nk; wd=wd*(1-hu)+.055*hu; wd=wd*(1-th)+.065*th; wd=wd*(1-leg)+.026*leg; wd=np.where(y<.24,.013,wd); wd=np.where(head>.5,.030,wd); jj=T[:,IX['jaw']]; wd=np.where((s>-.02)&(s<.03)&(z>1.33)&(y<1.25),.0045,wd); wd=np.where(de<.02,.012,wd); wd=wd*(1-k)+.024*k
    return T/np.maximum(T.sum(1,keepdims=True),1e-9),wd
def cotan(V,F):
    n=len(V); I=[];J=[];Q=[]; A=np.zeros(n)
    for a,b,c in ((0,1,2),(1,2,0),(2,0,1)): e1=V[F[:,b]]-V[F[:,a]]; e2=V[F[:,c]]-V[F[:,a]]; cr=np.linalg.norm(np.cross(e1,e2),axis=1); w=np.clip((e1*e2).sum(1)/np.maximum(cr,1e-12),-1.0,4.0)*.5; I+=[F[:,b],F[:,c]]; J+=[F[:,c],F[:,b]]; Q+=[w,w]; A+=np.bincount(F[:,a],cr/6,n)
    L=sp.coo_matrix((np.concatenate(Q),(np.concatenate(I),np.concatenate(J))),(n,n)).tocsr(); L.data=np.maximum(L.data,1e-4); return L,np.maximum(A,1e-12)
def smooth(V,F,T,wd):
    L,A=cotan(V,F); C=L.tocoo(); k=C.data*(np.minimum(wd[C.row],wd[C.col])**2); G=sp.coo_matrix((k,(C.row,C.col)),C.shape).tocsr(); G=sp.diags(np.asarray(G.sum(1)).ravel())-G; S=sl.splu((sp.diags(A)+.5*G).tocsc()); X=T
    for _ in range(2): X=S.solve(A[:,None]*X)
    X=np.maximum(X,0); return X/X.sum(1,keepdims=True)
if __name__=='__main__':
    t=time.time(); d=np.load(W+'half.npz'); V,F=d['V'].astype(np.float64),d['F']; f,e=simp(V,F,70000); f,u,v=compact(f,V); print('면',len(f),'어긋남 %.2g'%e,'%.1fs'%(time.time()-t)); T,wd=prior(v); X=smooth(v,f,T,wd); np.savez(W+'mid.npz',V=v,F=f,W=X.astype(np.float32),T=T.astype(np.float32)); print('번짐 %.1fs'%(time.time()-t))
    import cv2, colorsys; col=np.array([[255*q for q in colorsys.hsv_to_rgb((i*.381966)%1,.35+.6*((i*7)%3)/2,.95)] for i in range(BN.NB)]); a=[]
    for eye,tg,fov in (((6.2,1.1,1.4),(0,.95,.2),24),((-3.6,.7,3.2),(.1,.85,.2),32)): a.append(rast.view3(v,f,eye,tgt=tg,fov=fov,w=950,h=700,col=X@col,amb=.75,ss=1))
    cv2.imwrite(O+'w.jpg',np.hstack(a),[1,86]); print('끝 %.1fs'%(time.time()-t))
