"""뼈의 가중치: 자리로 정한 몫을 겉면 위에서 번지게(열 퍼짐) 해서 부드럽게. 왼쪽 반에서 풀고 저장."""
from place import W, O, K, zy, uv
import numpy as np, time, rast, scipy.sparse as sp, scipy.sparse.linalg as sl, ctypes as ct
from scipy.spatial import cKDTree
import body as B, bones as BN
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
    x,y,z=V.T; u,v=uv(z,y); n=len(V); T=np.zeros((n,BN.NB))
    # ---- 몸통, 목, 머리: 귀 뒤의 골과 어깨 앞의 골 사이를 둘로
    uck=lineu([(1396,190),(1410,240),(1424,300),(1438,360),(1452,420),(1468,480),(1484,530)],v); ush=lineu([(1120,350),(1150,400),(1185,460),(1215,520),(1240,580),(1262,640),(1280,700),(1292,760)],v); q=(u-ush)/np.maximum(uck-ush,40)
    head=ss(q,.86,1.14); trunk=1-ss(q,-.18,.18); m=ss(q,.34,.66); n2=(1-head)*m*(1-trunk); n1=np.maximum(1-head-trunk-n2,0); pel=ss(-z,.13,.42); b1=ss(z,-.16,.10); b2=ss(z,.08,.36); loi=np.clip(1-pel-b1,0,1); bac=np.clip(b1-b2,0,1); che=b2
    for k,w in (('head',head),('neck2',n2),('neck1',n1),('pelvis',trunk*pel),('loin',trunk*loi),('back',trunk*bac),('chest',trunk*che)): T[:,IX[k]]=w
    def put(k,w): T[:]=T*(1-w)[:,None]; T[:,IX[k]]+=w
    put('belly',.60*ss(-y,-.72,-.52)*ss(z,-.34,-.12)*(1-ss(z,.16,.36)))
    # ---- 턱: 입술 사이의 위아래로 딱 갈리고, 입꼬리 뒤는 턱의 축을 돌며 부드럽게
    h=y-B.lipy(x,z); front=z>B.ZC-.002; th=np.degrees(np.arctan2(y-B.JAW[1],z-B.JAW[0])); r=np.hypot(y-B.JAW[1],z-B.JAW[0]); soft=ss(-th,16,58)*ss(r,.020,.070)*ss(z,.900,1.030); soft=np.where((th<-100)|(th>90),0,soft); jw=np.where(front,(h<0)*1.0,soft); jw=np.where(y>1.27,0,jw); put('jaw',head*jw)
    c=np.array([.078,1.158,1.222]); dl=np.sqrt(((V-c)/[.052,.050,.066])@np.ones((3,1))*0+(((V-c)/[.052,.050,.066])**2).sum(1,keepdims=True)).ravel(); put('lip_l',.92*(1-ss(dl,.35,1.25))*np.where(front,(h>0)*1.0,1.0)*head)
    # ---- 어깨: 어깨뼈는 몸통의 살을 조금, 위팔은 어깨 끝에서 팔꿈치까지
    put('scap_l',.74*(1-ss(seg(V,(.11,1.13,.33),(.15,.86,.50),.10,.12),.55,1.55))*ss(x,.04,.12)); hu=.95*(1-ss(seg(V,(.145,.83,.50),(.150,.62,.41),.105,.100),.62,1.70))*ss(x,.012,.080); put('hum_l',hu)
    def tube(lg,ax,names,cuts):
        T[:]=T*(1-lg)[:,None]; q=np.zeros(n)
        for nm,(c,h) in zip(names,cuts+[(9,.1)]): k=1-ss(ax,c-h,c+h); T[:,IX[nm]]+=lg*np.clip(k-q,0,1); q=k
    d=B.leg(x,y,z,B.FORE); lg=(1-ss(d,.010,.045))*(1-ss(y,.56,.70))*(z>.15); lg=np.where((y<.45)&(z>.15),1.0,lg); tube(lg,-(y-.30*(z-.40)*ss(y,.44,.56)),['hum_l','elb_l','fore_l','wri_l','paw_l'],[(-.660,.030),(-.560,.030),(-.258,.016),(-.176,.016)])
    toe=lambda c: ss(z-.35*(y-.05),c-.022,c+.022)*(y<.13); put('toe_l',toe(.572)*(z>.2))
    # ---- 넓적다리와 뒷다리: 허벅지는 옆구리의 살까지 조금 물고 간다
    th=.96*ss(-z,.14,.30)*(1-ss(y,.88,1.10))*ss(x,.015,.10); th=np.maximum(th,.96*(1-ss(seg(V,(.13,.98,-.43),(.155,.70,-.36),.150,.125),.7,1.50))*ss(x,.02,.09)); th=th*(z>-.70)*(1-ss(y,1.02,1.16)); put('thigh_l',th)
    d=B.leg(x,y,z,B.HIND); hl=(1-ss(d,.012,.055))*(1-ss(y,.66,.78))*(z<-.05); hl=np.where((y<.50)&(z<-.10),1.0,hl); hl=np.where((x<.05)&(z<-.60),0,hl); w=ss(y,.46,.58); ah=y+w*.18*(z+.345)+(1-w)*.21*(z+.588); tube(hl,-ah,['thigh_l','stif_l','shank_l','hock_l','meta_l'],[(-.738,.034),(-.640,.034),(-.388,.018),(-.290,.018)]); put('htoe_l',toe(-.528)*(z<-.2)*(x>.05))
    # ---- 두 넓적다리 사이의 살은 둘을 반반 따라간다
    md=.42*(1-ss(x,.02,.075))*ss(-y,-.92,-.74)*ss(-z,.36,.47)*ss(y,.45,.55); T*=(1-2*md)[:,None]; T[:,IX['thigh_l']]+=md; T[:,IX['thigh_r']]+=md
    # ---- 귀와 꼬리
    ax=B.ear_axes()[1]; c=np.array(B.EAR['c']); near=(np.abs(V-c)<.14).all(1); de=np.full(n,9.0); de[near]=B.ear(x[near],y[near],z[near])[0]; al=(V-c)@ax; put('ear_l',(1-ss(de,.006,.018))*ss(al,-.085,-.030))
    Q=B.tail_line(); dq=np.r_[0,np.cumsum(np.hypot(*np.diff(Q[:,:2],axis=0).T))]; tq=np.linspace(0,dq[-1],900); Cq=np.c_[np.interp(tq,dq,Q[:,0]),np.interp(tq,dq,Q[:,1])]; Rq=np.interp(tq,dq,Q[:,2]); m=(z<-.52)&(x<.09)&(y>.3); dd,ii=cKDTree(Cq).query(np.c_[z[m],y[m]]); r=np.hypot(dd,x[m])-Rq[ii]; k=np.zeros(n); at=np.zeros(n); k[m]=(1-ss(r,.004,.022-.013*B.hang(y[m])))*ss(tq[ii],.030,.110); at[m]=tq[ii]
    J=[tq[np.argmin(np.hypot(Cq[:,0]-BN.REST[IX['tail%d'%i]][2],Cq[:,1]-BN.REST[IX['tail%d'%i]][1]))] for i in range(2,8)]; T*=(1-k)[:,None]; c=[ss(at,j-.045,j+.045) for j in J]
    for i,(lo,hi) in enumerate(zip([np.ones(n)]+c,c+[np.zeros(n)])): T[:,IX['tail%d'%(i+1)]]+=k*(lo-hi)
    # 번지는 폭(m): 몸통은 넓게, 다리는 관절에 맞게, 얼굴·귀·발은 좁게
    leg=np.maximum(lg,hl); nk=n1+n2; wd=np.full(n,.075); wd=wd*(1-nk)+.060*nk; wd=wd*(1-hu)+.050*hu; wd=wd*(1-th)+.055*th; wd=wd*(1-leg)+.026*leg; wd=np.where(y<.20,.014,wd); wd=np.where(head>.5,.022,wd); wd=np.where(front&(np.abs(h)<.030)&(y<1.24),.0035,wd); wd=np.where((~front)&(head>.5)&(y<1.24)&(z>1.02),.014,wd); wd=np.where(de<.02,.012,wd); wd=wd*(1-k)+.026*k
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
    t=time.time(); d=np.load(W+'half.npz'); V,F=d['V'].astype(np.float64),d['F']; f,e=simp(V,F,90000); f,u,v=compact(f,V); print('면',len(f),'어긋남 %.2g'%e,'%.1fs'%(time.time()-t)); T,wd=prior(v); X=smooth(v,f,T,wd); np.savez(W+'mid.npz',V=v,F=f,W=X.astype(np.float32),T=T.astype(np.float32)); print('번짐 %.1fs'%(time.time()-t))
    import cv2, colorsys; col=np.array([[255*q for q in colorsys.hsv_to_rgb((i*.381966)%1,.35+.6*((i*7)%3)/2,.95)] for i in range(BN.NB)]); a=[]
    for eye,tg,fov in (((6.2,1.0,1.4),(0,.80,.1),22),((3.2,1.5,4.2),(0,1.0,.55),20)): a.append(rast.view3(v,f,eye,tgt=tg,fov=fov,w=950,h=700,col=X@col,amb=.75,ss=1))
    cv2.imwrite(O+'w.jpg',np.hstack(a),[1,86]); print('끝 %.1fs'%(time.time()-t))
