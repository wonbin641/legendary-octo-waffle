"""게임에 넣을 메시: 왼쪽 반을 거울로 붙이고, 눈알·눈꺼풀·털을 더하고, 세 단계(가까이·중간·멀리)로 줄여 한 파일로 쓴다."""
import mouth as MO
import numpy as np, sys, struct, ctypes, time, rast, bones as BN, body as B, weights as WT
from head import O; from uv import OUT,IN,HEAD,H1,H2,EO,EI,TL,SF,SH_,LF; from maps import tangents
IX=BN.IX; NB=len(IX); names=list(IX); SWAP=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in ('_l','_r') else IX[n] for n in names]); LB=[i for i,n in enumerate(names) if n.endswith('_l')]
nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12); ss=lambda q,a,b:(lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
def load():
    d=np.load(O+'../w/near_uv.npz'); V,F,N,W,L,uv=[d[k] for k in ('V','F','N','W','L','uv')]; V,N,W=V.astype(float).copy(),N.astype(float).copy(),W.astype(float).copy()
    mid=V[:,0]<1e-6; N[mid,0]=0; N=nz(N); r=.5*(1-ss(V[:,0],0,.17))      # 한가운데 가까이는 두 다리의 몫을 반씩(벌어지지 않게)
    for b in LB: q=W[:,b]*r; W[:,b]-=q; W[:,SWAP[b]]+=q
    tu,tv=tangents(); key=np.c_[F.reshape(-1),np.round(uv.reshape(-1,2)*16384).astype(np.int64)]; _,i,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1); vi=F.reshape(-1)[i]; U=uv.reshape(-1,2)[i]; G=inv.reshape(-1,3); P=V[F]; ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)
    T=np.zeros((len(i),3)); Bv=np.zeros((len(i),3)); lab=np.zeros(len(i),int); lab[G.ravel()]=np.repeat(L,3)
    for k in range(3): np.add.at(T,G[:,k],tu*ar[:,None]); np.add.at(Bv,G[:,k],tv*ar[:,None])
    n=N[vi]; T=T-n*(T*n).sum(1,keepdims=True); bad=np.linalg.norm(T,axis=1)<1e-9; T[bad]=np.cross(n[bad],[0,.3,1.0]); T=nz(T); w=np.sign((np.cross(n,T)*Bv).sum(1)); w[w==0]=1; print('점',len(i),'삼각형',len(G),'접선 뒤집힘',(w<0).mean().round(3))
    v=V[vi]; mat=np.zeros((len(i),4)); hn=(lab==H1)|(lab==H2); mat[hn,1]=1; foot=(v[:,1]<.085)&((lab==LF)|(lab==OUT)|(lab==IN)); fr=np.where(v[:,2]>0,v[:,2]-.50,v[:,2]+1.09); mat[:,1]=np.maximum(mat[:,1],foot*ss(fr,.0,.07)*ss(.085-v[:,1],0,.02)*.55)
    mat[:,2]=np.maximum(mat[:,2],MO.dark(v,lab==HEAD,.008,.004))      # 입 속은 젖어 있다
    nos=np.array([.17,.565,1.60]); nz_,ny_=(rast.U0-412)*rast.s,(rast.V0-1118)*rast.s; dn=np.hypot(v[:,2]-nz_,v[:,1]-ny_); mat[:,2]=np.maximum(mat[:,2],(lab==HEAD)*(1-ss(dn,.03,.075))*(v[:,0]>.05)); c=np.array(B.EYE['c']); de=np.linalg.norm(v-c,axis=1); mat[:,2]=np.maximum(mat[:,2],.9*(1-ss(de,.058,.078))*(v[:,0]>.05)); lip=(lab==HEAD)&(v[:,1]<.50)&(v[:,2]>1.52); mat[lip,2]=np.maximum(mat[lip,2],.25); mat[(lab==EI)|(lab==EO),3]=1
    return dict(V=v,N=n,T=T,w=w,U=U,W=W[vi],M=mat,L=lab),G
# --------------------------------------------------------------------------------------------- 덧붙이는 조각들
class Parts:
    def __init__(o): o.V=[];o.N=[];o.T=[];o.w=[];o.U=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,V,N,F,W,M,U=None,T=None,w=1.0):
        V=np.asarray(V,float);n=len(V); o.V.append(V);o.N.append(nz(np.asarray(N,float)));o.U.append(np.zeros((n,2)) if U is None else U); t=np.cross(o.N[-1],[0,.31,.95]) if T is None else T; o.T.append(nz(t)); o.w.append(np.full(n,w)); W=np.asarray(W,float); o.W.append(np.tile(W,(n,1)) if W.ndim==1 else W); M=np.asarray(M,float); o.M.append(np.tile(M,(n,1)) if M.ndim==1 else M); o.F.append(np.asarray(F,int)+o.n); o.n+=n
    def done(o): return {k:np.concatenate(getattr(o,k)) for k in 'VNTwUWM'},np.concatenate(o.F)
def one(b): w=np.zeros(NB); w[IX[b]]=1; return w
C=np.array(B.EYE['c']); AX=nz(np.array([0.0,.10,-1.0]))       # 눈의 한가운데, 눈꺼풀이 도는 축(앞 끝 -> 뒤 끝)
def eye(p,r,nu,nv):
    d=nz(np.array([.0565,-.001,.0170])); e1=nz(np.cross([0,1,0],d)); e2=np.cross(d,e1); th=np.linspace(0,np.radians(74),nv+1); V=[d*r]; A=[(0,0)]; F=[]
    for i in range(1,nv+1):
        for j in range(nu): a=2*np.pi*j/nu; V.append(r*(d*np.cos(th[i])+(e1*np.cos(a)+e2*np.sin(a))*np.sin(th[i]))); A.append((th[i],a))
    for j in range(nu): F.append((0,1+j,1+(j+1)%nu))
    for i in range(nv-1):
        for j in range(nu): a,b=1+i*nu+j,1+i*nu+(j+1)%nu; F+= [(a,a+nu,b+nu),(a,b+nu,b)]
    V=np.array(V); A=np.array(A); F=np.array(F); k=(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])*V[F[:,0]]).sum(1)<0; F[k]=F[k][:,::-1]; M=np.c_[np.ones(len(V)),.5+.5*np.sin(A[:,0])*np.cos(A[:,1]),.5+.5*np.sin(A[:,0])*np.sin(A[:,1]),np.zeros(len(V))]; p.add(V+C,V,F,one('head'),M)
def lid(p,r,D,nu,nv,lo=30.0,hi=99.0):
    """위 눈꺼풀: 눈썹 살 밑에 숨어 있다가 축을 따라 돌아 내려온다"""
    x_=nz(np.cross(AX,[1.0,0,0])); up=nz(np.array([0,1.0,0])-AX*AX[1]); out=nz(np.cross(AX,up)); out=out if out[0]>0 else -out; V=[];F=[]
    for i in range(nv+1):
        e=np.radians(lo+(hi-lo)*i/nv)
        for j in range(nu+1): a=np.radians(-72+144*j/nu); q=out*np.cos(e)+up*np.sin(e); V.append(r*(q*np.cos(a)+AX*np.sin(a)))
    for i in range(nv):
        for j in range(nu): a=i*(nu+1)+j; F+=[(a,a+1,a+nu+2),(a,a+nu+2,a+nu+1)]
    V=np.array(V);F=np.array(F); k=(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])*V[F[:,0]]).sum(1)<0; F[k]=F[k][:,::-1]
    q=np.array([.20,(rast.V0-872)*rast.s,(rast.U0-552)*rast.s]); i=np.argmin(np.linalg.norm(D['V']-q,axis=1)+(D['L']!=HEAD)); u0=D['U'][i]; t,b=D['T'][i],np.cross(D['N'][i],D['T'][i])*D['w'][i]; d=V-V[(nv//2)*(nu+1)+nu//2]; U=u0+np.c_[d@t,d@b]*(793/2048*.8); p.add(V+C,V,F,one('lid_l'),(0,0,.35,0),U,np.tile(t,(len(V),1)),D['w'][i])
def strand(p,root,dr,ln,wd,W,shade,side,bend=(0,-.15,0),seg=2,tip=0.0):
    """털 한 가닥: 가는 띠(두 면)"""
    V=[];M=[];n=len(np.atleast_1d(ln)) and 0
    for k in range(seg+1):
        t=k/seg; q=root+(dr*t+np.array(bend)*t*t)*ln; h=wd*.5*(1-t*(1-tip)); M+=[(.5,shade,t,0)]*(1 if k==seg and tip==0 else 2)
        if k==seg and tip==0: V.append(q)
        else: V+=[q-side*h,q+side*h]
    F=[]
    for k in range(seg):
        a=2*k
        if k==seg-1 and tip==0: F.append((a,a+1,a+2))
        else: F+=[(a,a+1,a+3),(a,a+3,a+2)]
    F=np.array(F); n=nz(np.cross(side,dr)); V=np.array(V); p.add(V,np.tile(n,(len(V),1)),F,W,M); p.add(V,np.tile(n,(len(V),1)),F[:,::-1],W,M)
def ears(p,rng,num,wd,D):
    EP,EU=B.ear_surface(); m0=420; R=EP.reshape(-1,m0,3); et=EU[::m0,0]; hw=one('ear_l')
    for a,b_,cnt in ((0,40,num),(m0-1,m0-41,int(num*1.25))):
        for t in np.sort(rng.rand(cnt))**.8*.70+.30:
            i=np.argmin(np.abs(et-t)); i2=min(i+6,len(et)-1); i1=max(i-6,0); r=R[i,a]; out=nz(r-R[i,b_]); al=nz(R[i2,a]-R[i1,a]) if i2>i1 else nz(R[-1,m0//2]-R[-40,m0//2]); q=rng.randn(3)*.22; d=nz(out*(.95-.35*t)+al*(.35+.55*t)+q); ln=(.014+.020*t+.012*rng.rand())*(.75+.5*rng.rand()); sd=nz(np.cross(d,rng.randn(3)+out*.01)); strand(p,r-out*.004,d,ln,wd*(.7+.6*rng.rand()),hw,rng.uniform(.25,.95),sd,(0,-.10,0),1)
def tuft(p,rng,num,wd,ln0,seg):
    T=np.array(B.TAIL,float); d=np.r_[0,np.cumsum(np.hypot(*np.diff(T[:,:2],axis=0).T))]; tot=d[-1]
    for k in range(num):
        t=1-.40*rng.rand()**1.6; q=t*tot; z,y,r=[np.interp(q,d,T[:,c]) for c in range(3)]; j=min(np.searchsorted(d,q),len(d)-1); al=nz(np.array([0,T[j,1]-T[j-1,1],T[j,0]-T[j-1,0]])); a=rng.rand()*2*np.pi; e=nz(np.cross(al,[1,0,0])); o=np.array([1.0,0,0])*np.cos(a)+e*np.sin(a); o=nz(o*np.array([.8,1,1])); s=ss(np.array(t),.55,.95); w=one('tail4')*s+one('tail3')*(1-s); dr=nz(al*1.0+o*(.30+.20*rng.rand())+rng.randn(3)*.06); strand(p,np.array([0,y,z])+o*r*.9,dr,ln0*(.55+.75*rng.rand())*(.6+.4*t),wd*(.7+.7*rng.rand()),w,rng.uniform(0,.35),nz(np.cross(dr,rng.randn(3))),(0,-.22,.03),seg)
def lashes(p,rng):
    up=nz(np.array([0,1.0,0])-AX*AX[1]); out=nz(np.cross(AX,up)); out=out if out[0]>0 else -out
    for a in np.linspace(-46,46,13)+rng.randn(13)*2: e=np.radians(31); a=np.radians(a); q=(out*np.cos(e)+up*np.sin(e))*np.cos(a)+AX*np.sin(a); strand(p,C+q*.0575,nz(q*.9+out*.5-up*.25+AX*np.sin(a)*.5),.016+.006*rng.rand(),.0016,one('lid_l'),.05,nz(np.cross(q,up)),(0,.35,0),1)
def mirror(D):
    M={k:v.copy() for k,v in D.items()}; 
    for k in 'VNT': M[k][:,0]*=-1
    M['w']=-M['w']; M['W']=D['W'][:,SWAP]; return M
def join(a,b): return {k:np.concatenate([a[k],b[k]]) for k in 'VNTwUWM'}
def order(F,n):
    L=WT._L; I=np.ascontiguousarray(F,np.uint32).ravel(); o=np.zeros_like(I); ip=lambda a:a.ctypes.data_as(ctypes.POINTER(ctypes.c_uint)); L.meshopt_optimizeVertexCache.argtypes=[ctypes.POINTER(ctypes.c_uint)]*2+[ctypes.c_size_t]*2; L.meshopt_optimizeVertexCache.restype=None; L.meshopt_optimizeVertexCache(ip(o),ip(I),len(I),n); return o.reshape(-1,3).astype(int)
def pack(D,F):
    """쓰이는 점만 남기고 뼈 넷으로 줄인다"""
    F=order(F,len(D['V'])); u,i=np.unique(F.ravel(),return_index=True); od=u[np.argsort(i)]; mp=np.full(len(D['V']),-1); mp[od]=np.arange(len(od)); D={k:v[od] for k,v in D.items() if k!='L'}; F=mp[F]; W=D['W']; ix=np.argsort(-W,axis=1)[:,:4]; w=np.take_along_axis(W,ix,1); lost=1-w.sum(1); w/=w.sum(1,keepdims=True); q=np.floor(w*255+.5).astype(int); q[:,0]+=255-q.sum(1); D['ix']=ix; D['wq']=q; print('   점 %d 삼각형 %d, 넷으로 줄이며 잃은 몫 최대 %.3f'%(len(od),len(F),lost.max())); return D,F
def main():
    D,G=load(); out=[]; rng=np.random.RandomState(7); half=len(G)
    # 눈꺼풀이 숨을 자리: 눈썹 살까지의 거리
    h=np.load(O+'../w/half.npz')['V']; q=h[np.linalg.norm(h-C,axis=1)<.085]-C; up=nz(np.array([0,1.0,0])-AX*AX[1]); ou=nz(np.cross(AX,up)); ou=ou if ou[0]>0 else -ou; el=np.degrees(np.arctan2(q@up,q@ou)); az=np.degrees(np.arcsin(np.clip((q@AX)/np.linalg.norm(q,axis=1),-1,1))); r=np.linalg.norm(q,axis=1)
    for a,b in ((-60,-30),(-30,-15),(-15,10),(10,28),(28,36),(36,45),(45,60),(60,80),(80,100)): k=(el>a)&(el<b)&(np.abs(az)<55); print('   눈 높이 %d~%d도: 반지름 %.4f ~ %.4f'%(a,b,np.percentile(r[k],1),np.percentile(r[k],50)))
    for lv,(nt,e,eu,ev) in enumerate(((None,0,18,6),(5000,.02,12,4),(1250,.06,8,3))):
        F=G
        if nt: 
            at=np.c_[D['N'],D['U']*3.0]; F,er=WT.simp(D['V'],G,nt,e,None,at,np.array([.5,.5,.5,.35,.35])*(1.0 if lv==1 else .5),1); print('단계',lv,'반쪽',len(F),'어긋남 %.4f'%er)
        p=Parts(); eye(p,.0558,eu,ev)
        if lv<2: lid(p,.0573,D,*((10,6) if lv==0 else (6,3)))
        if lv==0: ears(p,rng,70,.0036,D); lashes(p,rng)
        E,Ef=p.done(); A=join(D,E); Af=np.r_[F,Ef+len(D['V'])]; M=mirror(A); n=len(A['V']); al=join(A,M); af=np.r_[Af,Af[:,::-1]+n]; p=Parts()
        tuft(p,rng,*((110,.0042,.135,2) if lv==0 else (26,.012,.145,2) if lv==1 else (7,.030,.15,1))); E,Ef=p.done(); af=np.r_[af,Ef+len(al['V'])]; al=join(al,E); out.append(pack(al,af))
    b=struct.pack('<4sI',b'RHN1',len(out))
    for D_,F_ in out: 
        n=len(D_['V']); b+=struct.pack('<II',n,len(F_)*3)+D_['V'].astype('<f4').tobytes()+D_['N'].astype('<f4').tobytes()+np.c_[D_['T'],D_['w']].astype('<f4').tobytes()+np.c_[D_['U'][:,0],1-D_['U'][:,1]].astype('<f4').tobytes()+(D_['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+D_['ix'].astype(np.uint8).tobytes()+D_['wq'].astype(np.uint8).tobytes()+F_[:,::-1].astype('<i4').tobytes()        # Godot는 시계 방향이 앞면
    open(O+'../w/rhino.bin','wb').write(b); np.savez(O+'../w/final.npz',**{'%s%d'%(k,i):v for i,(D_,F_) in enumerate(out) for k,v in list(D_.items())+[('F',F_)]}); print('파일 %.0f KB'%(len(b)/1024))
if __name__=='__main__': main()
