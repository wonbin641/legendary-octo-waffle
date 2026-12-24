"""게임에 넣을 메시: 왼쪽 반을 거울로 붙이고 작은 조각들(parts.py)을 심어 세 단계(가까이·중간·멀리)로 줄여 한 파일로 쓴다. 갈기와 꼬리 술은 따로(mane.py)."""
from place import W, O
import numpy as np, struct, ctypes, sys, rast, bones as BN, body as B, weights as WT, views as VW, parts as PT
from unfold import OUT,IN,HEAD,EO,EI,TL,MO,SF,SH,LF,LH
IX=BN.IX; NB=BN.NB; names=BN.NAMES; ss=B.ss; nz=PT.nz; KEYS='VNTwUWM'
SWAP=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in ('_l','_r') else IX[n] for n in names]); LB=[i for i,n in enumerate(names) if n.endswith('_l')]
def tangents(V,F,N,uv):
    """삼각형마다 다른 uv(F,3,2)를 이음매에서 나눈 점으로, 접선과 함께"""
    key=np.c_[F.reshape(-1),np.round(uv.reshape(-1,2)*16384).astype(np.int64)]; _,i,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); G=inv.reshape(-1,3); vi=F.reshape(-1)[i]; U=uv.reshape(-1,2)[i]; P=V[F]; e1,e2=P[:,1]-P[:,0],P[:,2]-P[:,0]; d1,d2=uv[:,1]-uv[:,0],uv[:,2]-uv[:,0]; dt=d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]; dt=np.where(np.abs(dt)<1e-14,1e-14,dt)[:,None]; tu=nz((e1*d2[:,1:]-e2*d1[:,1:])/dt); tv=nz((e2*d1[:,:1]-e1*d2[:,:1])/dt); ar=np.linalg.norm(np.cross(e1,e2),axis=1)[:,None]; T=np.zeros((len(i),3)); Q=T.copy()
    for k in range(3): np.add.at(T,G[:,k],tu*ar); np.add.at(Q,G[:,k],tv*ar)
    n=N[vi]; T-=n*(T*n).sum(1,keepdims=True); bad=np.linalg.norm(T,axis=1)<1e-9; T[bad]=np.cross(n[bad],[.1,.3,1.0]); T=nz(T); w=np.sign((np.cross(n,T)*Q).sum(1)); w[w==0]=1; return vi,G,U,T,w
def load():
    d=np.load(W+'near_uv.npz'); V,F,N,Wt,L,uv=[d[k] for k in ('V','F','N','W','L','uv')]; V,N,Wt=V.astype(float).copy(),N.astype(float).copy(),Wt.astype(float).copy(); mid=V[:,0]<1e-6; V[mid,0]=0; N[mid,0]=0; N=nz(N); r=.5*(1-ss(V[:,0],0,.05))*np.where(V[:,1]>.62,1,0)      # 한가운데 가까이는 두 쪽 뼈의 몫을 반씩(벌어지지 않게)
    for b in LB: q=Wt[:,b]*r; Wt[:,b]-=q; Wt[:,SWAP[b]]+=q
    x,y,z=V.T; Q=B.body().Q; B.eye_fit(Q); lab=np.full(len(V),-1); lab[F.ravel()]=np.repeat(L,3); hd=(z>.95)&(y>1.0)
    fur=np.ones(len(V)); fur[np.isin(lab,(SF,SH))]=.15; fur[lab==EI]=.55; fur[lab==MO]=0; a,b_,c=x[hd].astype(np.float32),y[hd].astype(np.float32),z[hd].astype(np.float32); dp=np.zeros(len(V)); dp[hd]=-B.full(a,b_,c,Q,False); fur*=1-ss(dp,.0006,.0024); fur*=1-(1-ss(np.sqrt((x/.036)**2+((y-1.253)/.020)**2+((z-1.300)/.030)**2),.75,1.15)); fur*=np.where(hd&(z>B.ZC-.004),ss(np.abs(y-B.lipy(x,z)),.0045,.0095),1); m_,e,f,n,h=B.eye_axes(); fur*=ss(np.linalg.norm((V-m_)/1.0,axis=1),h*.80,h*1.25)
    k=(Wt[:,IX['jaw']]>.5)&(z>1.17); V[k,1]-=.015*(1-ss(np.abs(x[k]),.008,.060))*ss(y[k]-B.lipy(x[k],z[k]),-.040,-.004)*ss(z[k],1.17,1.23)      # 아랫입술의 가운데를 조금 낮춘다: 벌리면 아랫앞니가 보인다
    vi,G,U,T,w=tangents(V,F,N,uv); M=np.zeros((len(vi),4)); M[:,1]=fur[vi]; print('점',len(vi),'삼각형',len(G),'접선 뒤집힘',(w<0).mean().round(3)); return dict(V=V[vi],N=N[vi],T=T,w=w,U=U,W=Wt[vi],M=M),G
def finish(D):
    """조각들에 접선을 붙인다"""
    n=len(D['V']); T=np.cross(D['N'],[.31,.01,.95]); D=dict(D); D['T']=nz(T); D['w']=np.ones(n); return D
def mirror(D):
    M={k:v.copy() for k,v in D.items()}
    for k in 'VNT': M[k][:,0]*=-1
    M['w']=-M['w']; M['W']=D['W'][:,SWAP]; return M
def join(a,b): return {k:np.concatenate([a[k],b[k]]) for k in KEYS}
def order(F,n):
    L=WT._L; I=np.ascontiguousarray(F,np.uint32).ravel(); o=np.zeros_like(I); ip=lambda a:a.ctypes.data_as(ctypes.POINTER(ctypes.c_uint)); L.meshopt_optimizeVertexCache.argtypes=[ctypes.POINTER(ctypes.c_uint)]*2+[ctypes.c_size_t]*2; L.meshopt_optimizeVertexCache.restype=None; L.meshopt_optimizeVertexCache(ip(o),ip(I),len(I),n); return o.reshape(-1,3).astype(int)
def four(Wt):
    """뼈 넷만: 다섯째 몫만큼 모두 덜어 낸다(넷째와 다섯째가 바뀌는 곳에서 끊기지 않게)"""
    f=-np.sort(-Wt,1)[:,4:5]; q=np.maximum(Wt-f,0); return q/q.sum(1,keepdims=True)
def pack(D,F,name):
    F=order(F,len(D['V'])); D=dict(D); D['W']=four(D['W']); u,i=np.unique(F.ravel(),return_index=True); od=u[np.argsort(i)]; mp=np.full(len(D['V']),-1); mp[od]=np.arange(len(od)); D={k:v[od] for k,v in D.items()}; F=mp[F]; Wt=D['W']; ix=np.argsort(-Wt,axis=1,kind='stable')[:,:4]; w=np.take_along_axis(Wt,ix,1); w/=w.sum(1,keepdims=True); q=np.floor(w*255+.5).astype(int); q[:,0]+=255-q.sum(1); D['ix']=ix; D['wq']=q; print('   %s: 점 %d 삼각형 %d'%(name,len(od),len(F))); return D,F
def grid(a,k=8192):
    """1/k 칸에 맞춘 수: 눈에는 같고(0.12 mm), 줄이면 절반쯤 작다"""
    return np.round(np.asarray(a,float)*k)/k
def write(path,out):
    b=struct.pack('<4sI',b'RHN1',len(out))
    for D_,F_ in out: b+=struct.pack('<II',len(D_['V']),len(F_)*3)+grid(D_['V']).astype('<f4').tobytes()+D_['N'].astype('<f4').tobytes()+np.c_[D_['T'],D_['w']].astype('<f4').tobytes()+grid(np.c_[D_['U'][:,0],1-D_['U'][:,1]]).astype('<f4').tobytes()+(D_['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+D_['ix'].astype(np.uint8).tobytes()+D_['wq'].astype(np.uint8).tobytes()+F_[:,::-1].astype('<i4').tobytes()        # Godot는 시계 방향이 앞면
    open(path,'wb').write(b); print('파일 %.0f KB'%(len(b)/1024))
class Side:
    """옆에서 본 겉면 (y,z) -> x, 앞에서 본 겉면 (x,y) -> z"""
    def __init__(o,V,F): P=np.c_[(V[:,2]-.9)*600,(1.62-V[:,1])*600,-V[:,0]]; o.t,o.q,_=rast.raster(P,F,300,400); o.f=VW.Front(V,F)
    def __call__(o,y,z): j,i=int(round((1.62-y)*600)),int(round((z-.9)*600)); q=o.q[max(j-1,0):j+2,max(i-1,0):i+2]; return -q[q<1e8].min()
    def z(o,x,y): return o.f(x,y)[2]
def main():
    D,G=load(); E=PT.eye(); print('눈알',np.round(E.c,4),E.r,'보는 쪽',np.round(E.g,3)); S_=Side(D['V'],G); out=[]
    for lv,(nt,e,eu,ev) in enumerate(((None,0,22,8),(4300,.02,12,4),(1100,.06,8,2))):
        rng=np.random.RandomState(7+lv); F=G
        if nt: F,er=WT.simp(D['V'],G,nt,e,None,np.c_[D['N'],D['U']*3.0],np.array([.5]*5)*(1.0 if lv==1 else .6),1); print('단계',lv,'반쪽',len(F),'어긋남 %.4f'%er)
        p=PT.Parts(); PT.eyeball(p,E,eu,ev); PT.teeth(p,lv)
        if lv<2: PT.lids(p,E,*((12,7) if lv==0 else (6,3))); PT.gum(p,PT.UP,1,'head',*((18,7) if lv==0 else (9,5))); PT.gum(p,PT.LO,-1,'jaw',*((18,7) if lv==0 else (9,5))); PT.claws(p,*((6,3) if lv==0 else (4,1)))
        PT.tongue(p,*((16,10) if lv==0 else (8,6) if lv==1 else (4,4)))
        if lv==0: PT.whiskers(p,S_,rng)
        E_,Ef=p.done(); A=join(D,finish(E_)); Af=np.r_[F,Ef+len(D['V'])]; M=mirror(A); n=len(A['V']); out.append(pack(join(A,M),np.r_[Af,Af[:,::-1]+n],('가까이','중간','멀리')[lv]))
    write(W+'lion.bin',out); np.savez(W+'final.npz',**{'%s%d'%(k,i):v for i,(D_,F_) in enumerate(out) for k,v in list(D_.items())+[('F',F_)]})
if __name__=='__main__': main()
