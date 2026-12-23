"""게임에 넣을 메시: 왼쪽 반을 거울로 붙이고, 눈알·눈꺼풀·갈기·꼬리 털을 심고, 세 단계(가까이·중간·멀리)로 줄여 한 파일로 쓴다. 안장과 굴레(tack.py)는 따로."""
from place import W, O, zy
import numpy as np, struct, ctypes, sys, rast, bones as BN, body as B, weights as WT, coat3d as C3
from unfold import OUT,IN,HEAD,EO,EI,TL,HF,HH,MN,LF,LH
from paint import grads, ridge
IX=BN.IX; NB=BN.NB; names=BN.NAMES; SWAP=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in ('_l','_r') else IX[n] for n in names]); LB=[i for i,n in enumerate(names) if n.endswith('_l')]
nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12); ss=B.ss
def load():
    d=np.load(W+'near_uv.npz'); V,F,N,W_,L,uv=[d[k] for k in ('V','F','N','W','L','uv')]; V,N,W_=V.astype(float).copy(),N.astype(float).copy(),W_.astype(float).copy()
    mid=V[:,0]<1e-6; V[mid,0]=0; N[mid,0]=0; N=nz(N); r=.5*(1-ss(V[:,0],0,.09))*(V[:,1]<1.62)      # 한가운데 가까이는 두 다리의 몫을 반씩(벌어지지 않게)
    for b in LB: q=W_[:,b]*r; W_[:,b]-=q; W_[:,SWAP[b]]+=q
    _,_,tu,tv,_=grads(dict(V=V,F=F,uv=uv)); key=np.c_[F.reshape(-1),np.round(uv.reshape(-1,2)*16384).astype(np.int64)]; _,i,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1); vi=F.reshape(-1)[i]; U=uv.reshape(-1,2)[i]; G=inv.reshape(-1,3); P=V[F]; ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)
    T=np.zeros((len(i),3)); Bv=np.zeros((len(i),3)); lab=np.zeros(len(i),int); lab[G.ravel()]=np.repeat(L,3)
    for k in range(3): np.add.at(T,G[:,k],tu*ar[:,None]); np.add.at(Bv,G[:,k],tv*ar[:,None])
    n=N[vi]; T=T-n*(T*n).sum(1,keepdims=True); bad=np.linalg.norm(T,axis=1)<1e-9; T[bad]=np.cross(n[bad],[0,.3,1.0]); T=nz(T); w=np.sign((np.cross(n,T)*Bv).sum(1)); w[w==0]=1; print('점',len(i),'삼각형',len(G),'접선 뒤집힘',(w<0).mean().round(3))
    m=np.zeros((len(i),4)); m[(lab==HF)|(lab==HH),1]=1; m[(lab==EO)|(lab==EI),3]=1; return dict(V=V[vi],N=n,T=T,w=w,U=U,W=W_[vi],M=m,L=lab),G
# ---- 덧붙이는 조각들
class Parts:
    def __init__(o): o.V=[];o.N=[];o.T=[];o.w=[];o.U=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,V,N,F,W,M,U=None,T=None,w=1.0):
        V=np.asarray(V,float);n=len(V); o.V.append(V);o.N.append(nz(np.asarray(N,float)));o.U.append(np.zeros((n,2)) if U is None else np.broadcast_to(U,(n,2)).astype(float)); t=np.cross(o.N[-1],[.31,.01,.95]) if T is None else T; o.T.append(nz(t)); o.w.append(np.full(n,w)); W=np.asarray(W,float); o.W.append(np.tile(W,(n,1)) if W.ndim==1 else W); M=np.asarray(M,float); o.M.append(np.tile(M,(n,1)) if M.ndim==1 else M); o.F.append(np.asarray(F,int)+o.n); o.n+=n
    def done(o): return {k:np.concatenate(getattr(o,k)) for k in 'VNTwUWM'},np.concatenate(o.F)
def one(b): w=np.zeros(NB); w[IX[b]]=1; return w
E_=np.load(W+'half.npz')['eye']; C=np.array(E_[:3]); ER=float(E_[3]); ED=nz(np.array([.964,-.083,.251])); AX=nz(np.array([0.0,.1045,-.9945]))      # 눈알: 가운데, 반지름, 보는 쪽 / 눈꺼풀이 도는 축(앞 끝 -> 뒤 끝)
UPE=nz(np.array([0,1.0,0])-AX*AX[1]); OUTE=nz(np.cross(AX,UPE)); OUTE=OUTE if OUTE[0]>0 else -OUTE
def fit(V,F):
    k=(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])*V[F[:,0]]).sum(1)<0; F[k]=F[k][:,::-1]; return F
def eye(p,r,nu,nv):
    d=ED; e1=nz(np.cross([0,1,0],d)); e2=np.cross(d,e1); th=np.linspace(0,np.radians(78),nv+1); V=[d*r]; A=[(0,0)]; F=[(0,1+j,1+(j+1)%nu) for j in range(nu)]
    for i in range(1,nv+1):
        for j in range(nu): a=2*np.pi*j/nu; V.append(r*(d*np.cos(th[i])+(e1*np.cos(a)+e2*np.sin(a))*np.sin(th[i]))); A.append((th[i],a))
    for i in range(nv-1):
        for j in range(nu): a,b=1+i*nu+j,1+i*nu+(j+1)%nu; F+=[(a,a+nu,b+nu),(a,b+nu,b)]
    V=np.array(V); A=np.array(A); M=np.c_[np.ones(len(V)),.5+.5*np.sin(A[:,0])*np.cos(A[:,1]),.5+.5*np.sin(A[:,0])*np.sin(A[:,1]),np.zeros(len(V))]; p.add(V+C,V,fit(V,np.array(F)),one('head'),M)
LO,HI=36.0,101.0
def lid(p,r,D,nu,nv,lo=LO,hi=HI):
    """위 눈꺼풀: 눈썹 살 밑에 숨어 있다가 축을 따라 돌아 내려온다. 색은 눈가의 검은 살에서"""
    V=[];F=[]
    for i in range(nv+1):
        e=np.radians(lo+(hi-lo)*i/nv)
        for j in range(nu+1): a=np.radians(-74+148*j/nu); q=OUTE*np.cos(e)+UPE*np.sin(e); V.append(r*(q*np.cos(a)+AX*np.sin(a)))
    for i in range(nv):
        for j in range(nu): a=i*(nu+1)+j; F+=[(a,a+1,a+nu+2),(a,a+nu+2,a+nu+1)]
    V=np.array(V); tone=np.repeat(np.linspace(.0,.30,nv+1),nu+1); az=np.tile(np.linspace(-1,1,nu+1),nv+1); dim=.40-.24*ss(np.abs(az),.35,.95)      # 눈가의 살만큼 검고, 양 끝은 더 검게(감을 때 네모난 조각으로 보이지 않게)
    p.add(V+C,V,fit(V,np.array(F)),one('lid_l'),np.c_[np.full(len(V),.5),tone*.4,np.full(len(V),.35),np.ones(len(V))],np.c_[(dim/.7775-.8)/.4,np.zeros(len(V))])
def strand(p,root,dr,ln,wd,W,g,side,bend=(0,-.15,0),seg=2,tip=0.0,nm=None,U=(0,0),pw=1.0):
    """털 한 가닥(가는 띠, 앞뒤 두 면). g: 밑동의 줄무늬(0 검은 털 ~ 1 흰 털), U: (제 나름의 밝기, 끝의 적갈색)"""
    V=[];M=[]; bend=np.array(bend)
    for k in range(seg+1):
        t=k/seg; q=root+(dr*t+bend*t*t)*ln; h=wd*.5*(1-t**pw*(1-tip)); last=k==seg and tip==0; M+=[(.5,g,t,0)]*(1 if last else 2); V+=[q] if last else [q-side*h,q+side*h]
    F=[]
    for k in range(seg): a=2*k; F+=[(a,a+1,a+2)] if k==seg-1 and tip==0 else [(a,a+1,a+3),(a,a+3,a+2)]
    F=np.array(F); V=np.array(V); n=nz(np.cross(side,dr)) if nm is None else nm; n=np.tile(n,(len(V),1)); p.add(V,n,F,W,M,U); p.add(V,n,F[:,::-1],W,M,U)
def card(p,root,dr,ln,wd,W,g,side,bend,nm,U,rng):
    """갈기 한 장: 끝이 둘로 갈라진 털 묶음(앞뒤 두 면)"""
    t=.52+.12*rng.rand(); m=root+(dr*t+bend*t*t)*ln; e=root+(dr+bend)*ln; h=wd*.5; a,b=rng.uniform(.86,1.10,2); V=np.array([root-side*h*.8,root+side*h*.8,m-side*h,m+side*h*rng.uniform(-.25,.25),m+side*h,e*a+root*(1-a)-side*h*rng.uniform(.3,.8),e*b+root*(1-b)+side*h*rng.uniform(.3,.8)]); M=np.array([(.5,g,q,0) for q in (0,0,t,t,t,1,1)]); F=np.array([(0,2,3),(0,3,1),(1,3,4),(2,5,3),(3,6,4)]); n=np.tile(nm,(7,1)); p.add(V,n,F,W,M,U); p.add(V,n,F[:,::-1],W,M,U)
def wave(rng,k,n=5):
    """덩어리진 들쭉날쭉함(-1~1): 갈기가 몇 센티미터씩 뭉친다"""
    f=k*(.6+.9*rng.rand(n)); a=rng.rand(n)*6.283; return lambda z: np.sin(f*z+a).sum()/n*1.5
def mane(p,rng,D,num,wd,seg,ext=1.0):
    R=np.load(W+'coat2d.npz'); R=dict(out=R['out']); zz=np.linspace(B.MZ[0]-.045,B.MZ[1]-.004,600); hi=B.mane_hi(np.clip(zz,*B.MZ)); s_=np.r_[0,np.cumsum(np.hypot(np.diff(zz),np.diff(hi)))]; k=np.flatnonzero(D['L']==MN); from scipy.spatial import cKDTree; tr=cKDTree(D['V'][k][:,1:]); c1,c2,c3=wave(rng,170),wave(rng,120),wave(rng,150)
    for i in range(num):
        z=np.interp((i+rng.rand())/num*s_[-1],s_,zz); zc=np.clip(z,*B.MZ); lo,hg=float(B.mane_lo(zc)),float(B.mane_hi(zc)); H=max(hg-lo,.012); sl=float(B.mane_hi(min(zc+.012,B.MZ[1]))-B.mane_hi(max(zc-.012,B.MZ[0])))/.024; sl=np.clip(sl,-1.2,1.6); t=nz(np.array([0,sl,1.0])); up=nz(np.array([0,1.0,-sl])); s=.10+.86*rng.rand()**.75; sd=1 if i%2 else -1; w=(.0240-.0135*s)*ss(zc,B.MZ[0],B.MZ[0]+.05)*ss(B.MZ[1]-zc,-.001,.022)+.0015; root=np.array([sd*w*.80,lo+s*H,z]); fr=ss(z,1.16,1.33); lean=-.34*(1-ss(z,.50,.74))+.06*ss(z,.85,1.05)+.34*fr+.10*c1(z)+.07*rng.randn(); d=nz(up+t*lean+np.array([sd,0,0])*(.05+.16*rng.rand())*(1-.4*s)+rng.randn(3)*.03)
        ex=(.022+.018*rng.rand())*(1+.28*c2(z))*(.45+.55*ss(z,.47,.62))*(1-.15*fr)*ext; ln=(1-s)*H/max(d@up,.5)+max(ex,.008); g=np.clip(ridge(np.array([zc]),R)[0]*1.5+.30*rng.randn(),-1,1)*.5+.5; ph=rng.uniform(-.75,.75); side=nz(np.cross(d,np.cross(t*np.cos(ph)+np.array([1.0,0,0])*np.sin(ph),d))); nm=nz(np.array([sd*(1-.55*s),.35+.5*s,0])+d*.25+rng.randn(3)*.10); Wt=D['W'][k[tr.query([lo+s*H,zc])[1]]]; rust=(.45+.40*ss(z,.50,.95))*(.7+.5*rng.rand())
        bd=np.array([0,-.03,0])+t*.08*c3(z); (card(p,root,d,ln,wd*(.75+.5*rng.rand()),Wt,g,side,bd,nm,(rng.rand(),min(rust,1)),rng) if seg>1 else strand(p,root,d,ln,wd*(.75+.5*rng.rand()),Wt,g,side,bd,seg,.35,nm,(rng.rand(),min(rust,1)),1.6))
def ears(p,rng,num,wd):
    """귀 가장자리 안쪽의 긴 털"""
    EP,EU=B.ear_surface(); m0=420; R=EP.reshape(-1,m0,3); et=EU[::m0,0]; hw=one('ear_l')
    for a,b_ in ((3,60),(m0-4,m0-61)):
        for t in np.sort(rng.rand(num))**.9*.62+.16: i=np.argmin(np.abs(et-t)); i2=min(i+6,len(et)-1); i1=max(i-6,0); r=R[i,a]; inn=nz(R[i,b_]-r); al=nz(R[i2,a]-R[i1,a]); d=nz(inn*(.75-.3*t)+al*(.55+.5*t)+np.array([.25,0,.18])+rng.randn(3)*.14); ln=(.020+.016*rng.rand())*(1.25-t); strand(p,r,d,ln,wd*(.7+.6*rng.rand()),hw,rng.uniform(.75,1) if rng.rand()<.85 else .1,nz(np.cross(d,rng.randn(3))),(0,.05,0),1,U=(rng.rand(),.15*rng.rand()))
def tail(p,rng,num,wd,seg):
    """꼬리털: 꼬리뼈의 아래쪽 반에서 나와 비절 아래까지. 위쪽은 옅고 가운데는 검고 끝은 갈색"""
    T=np.array(B.TAIL,float); d=np.r_[0,np.cumsum(np.hypot(*np.diff(T[:,:2],axis=0).T))]; tot=d[-1]; J=[(1.118,'tail3'),(.958,'tail4'),(.812,'tail5')]
    for k in range(num):
        t=.36+.64*rng.rand()**.72; q=t*tot; z,y,r=[np.interp(q,d,T[:,c]) for c in range(3)]; j=min(np.searchsorted(d,q),len(d)-1); al=nz(np.array([0,T[j,1]-T[j-1,1],T[j,0]-T[j-1,0]])); a=rng.rand()*2*np.pi; e=nz(np.cross(al,[1,0,0])); o=np.array([1.0,0,0])*np.cos(a)+e*np.sin(a); low=ss(t,.40,.95); ln=(.10+.05*rng.rand())*(1-low)+(.36+.14*rng.rand())*low; ln=min(ln,max((y-(.335+.10*rng.rand()))/.97,.06)); dr=nz(al+o*(.20-.06*low)*(.6+.8*rng.rand())+rng.randn(3)*.03); f=ss(t,.50,.78); w=one('tail5')*f+one('tail4')*(1-f) if t>.50 else one('tail4')*ss(t,.36,.50)+one('tail3')*(1-ss(t,.36,.50)); back=o@np.array([0,.3,-.95]); g=np.clip(.62+.55*back-.75*low+.30*rng.randn(),0,1) if t<.9 else .12*rng.rand(); nm=nz(o+np.array([0,.25,0])); strand(p,np.array([0,y,z])+o*r*.86,dr,ln,wd*(.65+.8*rng.rand())*(.75+.5*low),w,g,nz(np.cross(dr,o*.7+rng.randn(3)*.5)),-o*(.20-.05*low)+np.array([0,-.04,.03]),seg,0.0,nm,(rng.rand(),.55*rng.rand()+.35*low),1.9)
def lashes(p,rng):
    for a in np.linspace(-50,44,15)+rng.randn(15)*1.6: e=np.radians(LO+1); a=np.radians(a); q=(OUTE*np.cos(e)+UPE*np.sin(e))*np.cos(a)+AX*np.sin(a); strand(p,C+q*(ER*1.045),nz(q*.95+OUTE*.45-UPE*.30+AX*np.sin(a)*.5),.012+.005*rng.rand(),.0013,one('lid_l'),.03,nz(np.cross(q,UPE)),(0,.35,0),1)
def mirror(D):
    M={k:v.copy() for k,v in D.items()}
    for k in 'VNT': M[k][:,0]*=-1
    M['w']=-M['w']; M['W']=D['W'][:,SWAP]; return M
def join(a,b): return {k:np.concatenate([a[k],b[k]]) for k in 'VNTwUWM'}
def order(F,n):
    L=WT._L; I=np.ascontiguousarray(F,np.uint32).ravel(); o=np.zeros_like(I); ip=lambda a:a.ctypes.data_as(ctypes.POINTER(ctypes.c_uint)); L.meshopt_optimizeVertexCache.argtypes=[ctypes.POINTER(ctypes.c_uint)]*2+[ctypes.c_size_t]*2; L.meshopt_optimizeVertexCache.restype=None; L.meshopt_optimizeVertexCache(ip(o),ip(I),len(I),n); return o.reshape(-1,3).astype(int)
def four(Wt):
    """다섯 번째부터의 작은 몫은 버리지 않고 부모(없으면 가장 큰 뼈)에게 넘긴다"""
    Wt=Wt.copy(); Wt[Wt<.004]=0
    for i in np.flatnonzero((Wt>0).sum(1)>4):
        w=Wt[i]
        while (w>0).sum()>4:
            b=int(np.argmin(np.where(w>0,w,9))); q=BN.PARENT[b]
            while q>=0 and w[q]<=0: q=BN.PARENT[q]
            v=w[b]; w[b]=0; w[q if q>=0 else int(np.argmax(w))]+=v
    return Wt/Wt.sum(1,keepdims=True)
def pack(D,F,name):
    """쓰이는 점만 남기고 뼈 넷으로 줄인다"""
    F=order(F,len(D['V'])); D=dict(D); D['W']=four(D['W']); u,i=np.unique(F.ravel(),return_index=True); od=u[np.argsort(i)]; mp=np.full(len(D['V']),-1); mp[od]=np.arange(len(od)); D={k:v[od] for k,v in D.items() if k!='L'}; F=mp[F]; Wt=D['W']; ix=np.argsort(-Wt,axis=1)[:,:4]; w=np.take_along_axis(Wt,ix,1); lost=1-w.sum(1); w/=w.sum(1,keepdims=True); q=np.floor(w*255+.5).astype(int); q[:,0]+=255-q.sum(1); D['ix']=ix; D['wq']=q; print('   %s: 점 %d 삼각형 %d, 넷으로 줄이며 잃은 몫 최대 %.3f'%(name,len(od),len(F),lost.max())); return D,F
def write(path,out):
    b=struct.pack('<4sI',b'RHN1',len(out))
    for D_,F_ in out: b+=struct.pack('<II',len(D_['V']),len(F_)*3)+D_['V'].astype('<f4').tobytes()+D_['N'].astype('<f4').tobytes()+np.c_[D_['T'],D_['w']].astype('<f4').tobytes()+np.c_[D_['U'][:,0],1-D_['U'][:,1]].astype('<f4').tobytes()+(D_['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+D_['ix'].astype(np.uint8).tobytes()+D_['wq'].astype(np.uint8).tobytes()+F_[:,::-1].astype('<i4').tobytes()        # Godot는 시계 방향이 앞면
    open(path,'wb').write(b); print('파일 %.0f KB'%(len(b)/1024))
def main():
    D,G=load(); out=[]; h=np.load(W+'half.npz')['V']; q=h[np.linalg.norm(h-C,axis=1)<.048]-C; el=np.degrees(np.arctan2(q@UPE,q@OUTE)); r=np.linalg.norm(q,axis=1); az=np.degrees(np.arcsin(np.clip((q@AX)/r,-1,1))); print('   눈알 반지름 %.4f'%ER,'살의 반지름:',' '.join('%d~%d도 %.4f/%.4f'%(a,b,np.percentile(r[k],1),np.percentile(r[k],50)) for a,b in ((-60,-35),(-35,-20),(20,32),(32,40),(40,50),(50,65),(65,80),(80,100)) for k in [(el>a)&(el<b)&(np.abs(az)<50)] if k.any()))
    for lv,(nt,e,eu,ev) in enumerate(((None,0,20,7),(4600,.02,12,4),(1150,.06,8,3))):
        rng=np.random.RandomState(7+lv); F=G
        if nt: F,er=WT.simp(D['V'],G,nt,e,None,np.c_[D['N'],D['U']*3.0],np.array([.5,.5,.5,.5,.5])*(1.0 if lv==1 else .6),1); print('단계',lv,'반쪽',len(F),'어긋남 %.4f'%er)
        p=Parts(); eye(p,ER*.985,eu,ev)
        if lv<2: lid(p,ER*1.03,D,*((12,6) if lv==0 else (6,3)))
        if lv==0: ears(p,rng,42,.0034); lashes(p,rng)
        E,Ef=p.done(); A=join(D,E); Af=np.r_[F,Ef+len(D['V'])]; M=mirror(A); n=len(A['V']); al=join(A,M); af=np.r_[Af,Af[:,::-1]+n]; p=Parts()
        mane(p,rng,D,*((1050,.0125,2,1.0) if lv==0 else (240,.030,1,1.05) if lv==1 else (64,.062,1,1.0))); tail(p,rng,*((170,.0085,3) if lv==0 else (34,.024,2) if lv==1 else (9,.055,2))); E,Ef=p.done(); af=np.r_[af,Ef+len(al['V'])]; al=join(al,E); out.append(pack(al,af,('가까이','중간','멀리')[lv]))
    write(W+'zebra.bin',out); np.savez(W+'final.npz',**{'%s%d'%(k,i):v for i,(D_,F_) in enumerate(out) for k,v in list(D_.items())+[('F',F_)]})
if __name__=='__main__': main()
