"""뼈의 가중치: 거리함수의 조각(몸통, 팔, 손가락, 다리)마다 어느 뼈의 살인지 정하고, 겉면 위에서 번지게(열 퍼짐) 해서 부드럽게. 왼쪽 반에서 풀고 저장."""
from place import W, O
import numpy as np, time, rast, scipy.sparse as sp, scipy.sparse.linalg as sl, ctypes as ct
import body as B, bones as BN
from meshoptimizer._loader import lib as _L
IX=BN.IX; ss=B.ss; R=lambda n: BN.REST[IX[n]]
_L.meshopt_simplifyWithAttributes.restype=ct.c_size_t
_L.meshopt_simplifyWithAttributes.argtypes=[ct.POINTER(ct.c_uint),ct.POINTER(ct.c_uint),ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.POINTER(ct.c_ubyte),ct.c_size_t,ct.c_float,ct.c_uint,ct.POINTER(ct.c_float)]
def simp(V,F,n,err=.02,lock=None,at=None,aw=None,opt=0):
    """n: 남길 삼각형 수, err: 허용 어긋남(크기에 대한 비율), at/aw: 함께 지킬 값과 무게"""
    fp=lambda a: a.ctypes.data_as(ct.POINTER(ct.c_float)); ip=lambda a: a.ctypes.data_as(ct.POINTER(ct.c_uint)); I=np.ascontiguousarray(F,np.uint32).ravel().copy(); d=np.zeros(len(I),np.uint32); V=np.ascontiguousarray(V,np.float32).copy(); e=ct.c_float(0)
    at=np.zeros((len(V),1),np.float32) if at is None else np.ascontiguousarray(at,np.float32).copy(); aw=np.zeros(at.shape[1],np.float32) if aw is None else np.ascontiguousarray(aw,np.float32).copy(); lk=None if lock is None else np.ascontiguousarray(lock,np.uint8).copy()
    k=_L.meshopt_simplifyWithAttributes(ip(d),ip(I),len(I),fp(V),len(V),12,fp(at),4*at.shape[1],fp(aw),at.shape[1],None if lk is None else lk.ctypes.data_as(ct.POINTER(ct.c_ubyte)),int(n)*3,float(err),int(opt),ct.byref(e)); return d[:k].reshape(-1,3).astype(np.int64),float(e.value)
def compact(F,*A): u=np.unique(F); r=-np.ones(F.max()+1,int); r[u]=np.arange(len(u)); return (r[F],u)+tuple(a[u] for a in A)
def seg(V,a,b,ra,rb):
    """뼈 토막에서의 거리 / 반지름"""
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((V-a)@d)/(d@d),0,1); return np.linalg.norm(V-a-t[:,None]*d,axis=1)/(ra+(rb-ra)*t)
def along(T,V): w,s,u,t=T.at(V); return (w+t/(T.len/(len(T.C)-1)))*T.len/(len(T.C)-1)      # 대롱을 따라 잰 자리(m), 끝을 지나서도
def lid_share(V):
    """눈알에서 떨어진 거리와, 위아래 눈꺼풀의 몫"""
    Lb,Ea,Et=B.eye_ang(V); Eu,Ed=B.lid_edge(Ea); Ec=Ed+.22*(Eu-Ed); lid=(1-ss(Lb,B.EYE['r']+.0045,B.EYE['r']+.0115))*(np.abs(Ea)<72)*(np.abs(Et)<100); o0=float(np.subtract(*B.lid_edge(np.zeros(1)))[0]); hi=Et>(Eu+Ed)/2
    return Lb,lid*hi*np.clip((Eu-Ec)/(.78*o0),0,1)*(1-ss(Et-Eu,4,36)),lid*~hi*np.clip((Ec-Ed)/(.22*o0),0,1)*(1-ss(Ed-Et,4,30))
def lids(V,W):
    """게임의 메시에서는 눈꺼풀의 몫을 잰 자리대로 다시 적는다: 번진 몫이면 위아래가 서로를 조금씩 물어서, 감을 때 눈알 속으로 파고든다"""
    Lb,wu,wl=lid_share(V); q=np.where(Lb<B.EYE['r']+.0125)[0]; a,b=IX['lidu_l'],IX['lidl_l']; X=W[q].copy(); X[:,[a,b]]=0; k=X.sum(1); X[k<1e-6,IX['head']]=1; X*=((1-wu[q]-wl[q])/np.maximum(X.sum(1),1e-9))[:,None]; X[:,a]=wu[q]; X[:,b]=wl[q]; W=W.copy(); W[q]=X; return W
def prior(V):
    x,y,z=V.T; n=len(V); T=np.zeros((n,BN.NB)); at1=lambda T_,p: float(along(T_,np.array(p,float)[None])[0])
    ft=B.TRUNK(V); sk=np.minimum(B.SKULL(V),B.MUZ(V)); ha=B.hand(V); fo=B.foot(V)
    # ---- 몸통, 목, 머리: 등뼈를 따라 잰 자리로 나누고, 머리는 머리뼈 덩어리에 가까운 만큼
    g=along(B.TRUNK,V); J=[at1(B.TRUNK,R(k)) for k in ('loin','back','chest','neck1','neck2')]; c=[ss(g,j-h,j+h) for j,h in zip(J,(.09,.09,.09,.075,.055))]; q=[np.ones(n)]+c+[np.zeros(n)]
    for i,k in enumerate(('pelvis','loin','back','chest','neck1','neck2')): T[:,IX[k]]=q[i]-q[i+1]
    def put(k,w): T[:]=T*(1-w)[:,None]; T[:,IX[k]]+=w
    thr=ss(z,.76,.93)*ss(y,1.00,1.10)+(1-ss(z,.76,.93)); hd=np.maximum(ss(ft-sk,-.030,.070)*(y>1.0)*(z>.52)*np.clip(thr,0,1),ss(z,.90,.99)*ss(y,1.02,1.09)); put('head',hd)      # (턱 밑의 목은 가슴과 머리 사이에서 늘어난다)
    put('belly',.60*ss(-y,-.78,-.58)*ss(z,-.24,-.02)*(1-ss(z,.26,.46))*(1-ss(x,.16,.30)))
    # ---- 턱: 입술 사이의 위아래로 딱 갈리고, 입꼬리 뒤는 턱의 축을 돌며 부드럽게
    h=y-B.lipy(x,z); front=z>B.ZC-.002; th=np.degrees(np.arctan2(y-B.JAW[1],z-B.JAW[0])); r=np.hypot(y-B.JAW[1],z-B.JAW[0]); soft=ss(-th,18,56)*(1-.92*ss(-th,64,122))*ss(r,.030,.085)*ss(z,.800,.960); soft=np.where((th<-128)|(th>90),0,soft); jw=np.where(front,(h<0)*1.0,soft); jw=np.where(y>1.26,0,jw); put('jaw',hd*jw)
    blob=lambda c,rr,a,b: 1-ss(np.sqrt((((V-np.array(c,float))/np.array(rr,float))**2).sum(1)),a,b)
    put('lip_l',.90*blob((.082,1.150,1.020),(.050,.052,.055),.35,1.25)*np.where(front,(h>0)*1.0,1.0)*hd)
    put('lipu',.90*blob((0,1.158,1.110),(.080,.040,.070),.45,1.25)*(h>0)*front*hd); put('lipd',.90*blob((0,1.118,1.110),(.075,.030,.060),.45,1.25)*(h<0)*front*hd)
    put('brow_l',.85*blob((.058,1.378,1.070),(.075,.034,.060),.45,1.30)*ss(x,.004,.030))
    # ---- 눈꺼풀: 뜬 눈의 테두리에서 가장 많이, 눈썹과 뺨 쪽으로 갈수록 덜. 눈구석 가까이는 갈 길이 짧은 만큼 덜 돈다
    Lb,wu,wl=lid_share(V); put('lidu_l',wu); put('lidl_l',wl)
    # ---- 어깨: 어깨뼈는 등과 가슴의 살을 조금, 위팔은 어깨 끝에서
    put('scap_l',.74*(1-ss(seg(V,(.12,1.27,.36),(.29,1.15,.55),.17,.15),.55,1.45))*ss(x,.05,.15)*(1-hd))
    ar=B.limbs_arm(V); to=B.torso(V); a=ss(to-ar,-.030,.050)*(1-hd); a=np.where((y<.72)&(x>.34)&(z>.35),1.0,a); s=along(B.ARM,V); s1,s2,s3=[at1(B.ARM,R(k)) for k in ('sho_l','elb_l','wri_l')]
    def tube(lg,ax,names,cuts):
        T[:]=T*(1-lg)[:,None]; q=np.zeros(n)
        for nm,(c,h) in zip(names,cuts+[(9,.1)]): k=1-ss(ax,c-h,c+h); T[:,IX[nm]]+=lg*np.clip(k-q,0,1); q=k
    tube(a,s,['sho_l','hum_l','elb_l','fore_l','wri_l','hand_l'],[(s1+.085,.055),(s2-.055,.032),(s2+.055,.032),(s3-.030,.020),(s3+.026,.018)])
    # ---- 손가락과 엄지: 가장 가까운 손가락의 첫 마디와 그 끝
    m=(y<.26)&(z>.75)&(x>.28); d=np.full((n,5),9.0); d[m]=np.stack([Q(V[m]) for Q in B.FING_]+[B.THUMB_(V[m])],1); k=d[:,:4].argmin(1); w=np.zeros((n,4))
    for i in range(4):
        q=np.where(m&(k==i))[0]; s_=along(B.FING_[i],V[q]); a_,b_=[at1(B.FING_[i],R('f%d%s_l'%(i+1,c))) for c in 'ab']; f1=ss(s_,a_-.010,a_+.010); f2=ss(s_,b_-.007,b_+.010); T[q]*=(1-f1)[:,None]; T[q,IX['f%da_l'%(i+1)]]+=f1-f2*f1; T[q,IX['f%db_l'%(i+1)]]+=f2*f1
    q=np.where(m)[0]; t_=ss(B.HAND_(V[q])-d[q,4],-.006,.012)*(d[q,4]<d[q,:4].min(1)); s_=along(B.THUMB_,V[q]); a_,b_=[at1(B.THUMB_,R(c)) for c in ('t1_l','t2_l')]; f1=t_*ss(s_,a_-.030,a_+.015); f2=f1*ss(s_,b_-.010,b_+.010); T[q]*=(1-f1)[:,None]; T[q,IX['t1_l']]+=f1-f2; T[q,IX['t2_l']]+=f2
    # ---- 다리: 허벅지는 엉덩이와 옆구리의 살까지 조금 물고 간다
    th=.97*(1-ss(seg(V,R('thigh_l')+[.01,-.02,.0],(.262,.54,-.262),.185,.130),.68,1.42))*ss(x,.015,.100)*(z<.0); lo=(y<.58)&(z<.02)&(x>.03); th=np.where(lo,1.0,th); u=np.array(R('kne_l'))-R('thigh_l'); L1=np.linalg.norm(u); e=((V-R('thigh_l'))@u)/L1; s=along(B.SHANK,V); k1,k2=[at1(B.SHANK,R(k)) for k in ('kne_l','ank_l')]; ax=np.where(e<L1-.06,e-L1,np.maximum(s-k1,e-L1))
    # 발목은 정강이와 발의 사이를 가르는 면으로: 정강이가 뒤로 기울어서, 발등이 정강이에 더 가깝다고 정강이를 따라가면 뒤꿈치를 들 때 발등이 일그러진다
    an=np.array(R('ank_l')); ds,df=[(np.array(R(k))-an)/np.linalg.norm(np.array(R(k))-an) for k in ('kne_l','toes_l')]; nk=(ds-df)/np.linalg.norm(ds-df); na=(1-ss(y,.12,.20))*(z<-.10)*(x>.03); ax=ax*(1-na)+(k2-k1-(V-an)@nk)*na
    tube(th,ax,['hip_l','thigh_l','kne_l','shank_l','ank_l','foot_l'],[(-L1+.055,.070),(-.055,.034),(.055,.034),(k2-k1-.030,.020),(k2-k1+.028,.018)])
    fr=(y<.12)&(z<-.10)&(x>.05); q=np.where(fr)[0]; p=V[q][:,[0,2]]-B.HEEL; sf,tf=p@B.FS,p@B.FD; hl=B.HALL_(V[q]); ot=np.minimum(B.FOOT_(V[q]),np.min([Q(V[q]) for Q in B.TOES_],0)); a_=ss(ot-hl,-.006,.012)*ss(tf,.130,.185); b_=ss(tf,.238,.276)*(1-ss(hl-ot,-9,-.004)*0)*(1-a_); T[q]*=(1-a_)[:,None]; T[q,IX['hall_l']]+=a_; T[q]*=(1-b_)[:,None]; T[q,IX['toes_l']]+=b_
    # ---- 두 넓적다리 사이의 살은 둘을 반반 따라간다
    md=.40*(1-ss(x,.02,.085))*ss(-y,-.86,-.68)*ss(-z,.16,.30); T*=(1-2*md)[:,None]; T[:,IX['thigh_l']]+=md; T[:,IX['thigh_r']]+=md
    # 번지는 폭(m): 몸통은 넓게, 팔다리는 관절에 맞게, 얼굴과 손발은 좁게
    wd=np.full(n,.075); arm=1-ss(np.linalg.norm((V-[.27,1.05,.58])/[.24,.30,.30],axis=1),.55,1.15); wd=np.where(T[:,[IX['neck1'],IX['neck2']]].sum(1)>.5,.060,wd); wd=wd*(1-a)+.040*a; wd=wd*(1-th)+.046*th; wd=np.where((y<.60)&(a>.5),.026,wd); wd=np.where((y<.50)&(th>.5),.026,wd); wd=np.where((y<.20)&(z>.7),.0065,wd); wd=np.where((y<.10)&(z<0),.010,wd); wd=wd*(1-arm)+np.maximum(wd,.105)*arm; wd=np.where(hd>.5,.024+.050*(1-ss(z,.80,.97))*(1-ss(y,1.10,1.22)),wd); wd=np.where(front&(np.abs(h)<.030)&(y<1.25)&(hd>.5),.0035,wd); wd=np.where((~front)&(hd>.5)&(y<1.22)&(y>1.12)&(z>.96),.014,wd); wd=np.where((Lb<B.EYE['r']+.014)&(hd>.5),.0028,wd); wd=np.where((Lb<B.EYE['r']+.0065)&(hd>.5),.0007,wd)      # (눈꺼풀의 테두리는 번지지 않게: 번지면 눈이 끝까지 감기지 않는다)
    return T/np.maximum(T.sum(1,keepdims=True),1e-9),wd
def cotan(V,F):
    n=len(V); I=[];J=[];Q=[]; A=np.zeros(n)
    for a,b,c in ((0,1,2),(1,2,0),(2,0,1)): e1=V[F[:,b]]-V[F[:,a]]; e2=V[F[:,c]]-V[F[:,a]]; cr=np.linalg.norm(np.cross(e1,e2),axis=1); w=np.clip((e1*e2).sum(1)/np.maximum(cr,1e-12),-1.0,4.0)*.5; I+=[F[:,b],F[:,c]]; J+=[F[:,c],F[:,b]]; Q+=[w,w]; A+=np.bincount(F[:,a],cr/6,n)
    L=sp.coo_matrix((np.concatenate(Q),(np.concatenate(I),np.concatenate(J))),(n,n)).tocsr(); L.data=np.maximum(L.data,1e-4); return L,np.maximum(A,1e-12)
def smooth(V,F,T,wd):
    L,A=cotan(V,F); C=L.tocoo(); k=C.data*(np.minimum(wd[C.row],wd[C.col])**2); G=sp.coo_matrix((k,(C.row,C.col)),C.shape).tocsr(); G=sp.diags(np.asarray(G.sum(1)).ravel())-G; S=sl.splu((sp.diags(A)+.5*G).tocsc()); X=T
    for _ in range(2): X=S.solve(A[:,None]*X)
    X=np.maximum(X,0); return X/X.sum(1,keepdims=True)
def share(V,X):
    """한가운데 가까이는 왼쪽 뼈와 오른쪽 짝의 몫을 서로 다가가게, 한가운데에서는 똑같이 한다: 두 반쪽이 벌어지지 않게"""
    X=X.copy(); L=[i for i,k in enumerate(BN.NAMES) if k.endswith('_l')]; R_=[IX[BN.NAMES[i][:-2]+'_r'] for i in L]; r=np.stack([.5*(1-ss(V[:,0],0,.020 if BN.NAMES[i].startswith('lid') else .085)) for i in L],1); q=(X[:,L]-X[:,R_])*r      # (눈꺼풀은 바로 제 눈의 것만: 눈은 한가운데서 6 cm다)
    X[:,L]-=q; X[:,R_]+=q; return X
if __name__=='__main__':
    t=time.time(); d=np.load(W+'half.npz'); V,F=d['V'].astype(np.float64),d['F']; f,e=simp(V,F,100000); f,u,v=compact(f,V); print('면',len(f),'어긋남 %.2g'%e,'%.1fs'%(time.time()-t)); T,wd=prior(v); print('몫 %.1fs'%(time.time()-t)); X=share(v,smooth(v,f,T,wd)); np.savez(W+'mid.npz',V=v,F=f,W=X.astype(np.float32),T=T.astype(np.float32)); print('번짐 %.1fs'%(time.time()-t))
    import cv2, colorsys; col=np.array([[255*q for q in colorsys.hsv_to_rgb((i*.381966)%1,.35+.6*((i*7)%3)/2,.95)] for i in range(BN.NB)]); a=[]
    for eye,tg,fov,w_,h_ in (((5.6,1.0,1.6),(0,.80,.2),22,900,680),((3.0,1.5,4.6),(0,.95,.45),22,900,680),((1.6,.6,3.6),(.47,.13,.95),7,600,680)): a.append(rast.view3(v,f,eye,tgt=tg,fov=fov,w=w_,h=h_,col=X@col,amb=.75,ss=1))
    cv2.imwrite(O+'w.jpg',np.hstack(a),[1,86]); print('끝 %.1fs'%(time.time()-t))
