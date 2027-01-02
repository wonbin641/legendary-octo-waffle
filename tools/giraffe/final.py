"""게임에 넣을 메시: 왼쪽 반을 거울로 붙이고(목 앞의 띠만 오른쪽이 제 무늬를 따로 갖는다) 작은 조각들(parts.py)을 심어 세 단계(가까이·중간·멀리)로 줄여 한 파일로 쓴다. 긴 털은 따로(hair.py).
   (사자, 고릴라의 final.py와 같은 길)
   점의 색: 빨강 = 무엇(0 가죽, parts.py의 WET·HARD·EYE), 초록 = 잔털의 길이(0 맨살과 발굽, 1 = 18 mm), 파랑 = 맨살의 번들거림, 알파 = 입 속의 깊이. 둘째 자리(S) = 잔털 무늬의 자리(flow.py)"""
from place import W, O
import numpy as np, struct, ctypes, sys, rast, bones as BN, body as B, weights as WT, parts as PT, flow as FL
from geo import simp, _L
from unfold import TOR,NEK,STR,HEAD,EO,EI,MO,FLO,FLI,HLO,HLI,HOF,SOL,TAI,BEL
IX=BN.IX; NB=BN.NB; names=BN.NAMES; ss=B.ss; nz=PT.nz; KEYS='VNTwUWMS'
SWAP=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in ('_l','_r') else IX[n] for n in names])
def tangents(V,F,N,uv):
    """삼각형마다 다른 uv(F,3,2)를 이음매에서 나눈 점으로, 접선과 함께"""
    key=np.c_[F.reshape(-1),np.round(uv.reshape(-1,2)*16384).astype(np.int64)]; _,i,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); G=inv.reshape(-1,3); vi=F.reshape(-1)[i]; U=uv.reshape(-1,2)[i]; P=V[F]; e1,e2=P[:,1]-P[:,0],P[:,2]-P[:,0]; d1,d2=uv[:,1]-uv[:,0],uv[:,2]-uv[:,0]; dt=d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]; dt=np.where(np.abs(dt)<1e-14,1e-14,dt)[:,None]; tu=nz((e1*d2[:,1:]-e2*d1[:,1:])/dt); tv=nz((e2*d1[:,:1]-e1*d2[:,:1])/dt); ar=np.linalg.norm(np.cross(e1,e2),axis=1)[:,None]; T=np.zeros((len(i),3)); Q=T.copy()
    for k in range(3): np.add.at(T,G[:,k],tu*ar); np.add.at(Q,G[:,k],tv*ar)
    n=N[vi]; T-=n*(T*n).sum(1,keepdims=True); bad=np.linalg.norm(T,axis=1)<1e-9; T[bad]=np.cross(n[bad],[.1,.3,1.0]); T=nz(T); w=np.sign((np.cross(n,T)*Q).sum(1)); w[w==0]=1; return vi,G,U,T,w,i
def marks(V,N,Wt,lab):
    """점마다: 무엇, 잔털의 길이, 번들거림, 입 속의 깊이"""
    n=len(V); x,y,z=np.abs(V[:,0]),V[:,1],V[:,2]; S=lambda *q: np.clip(Wt[:,[IX[k] for k in q]].sum(1),0,1); hd=S('head','jaw','lipu','lipd','lidu_l','lidl_l'); g=np.full(n,.80); leg=S('elb_l','fore_l','car_l','can_l','past_l','hoof_l','stif_l','shank_l','hock_l','meta_l','hpast_l','hhoof_l'); g=g+(.48-g)*leg; g=g+((.42-.20*ss(z,2.05,2.22)+.16*(1-ss(z,1.62,1.80)))-g)*hd; g=g+(.34-g)*S('ear_l'); g=np.where((B.HORN(V)<.03)&(y>4.68),.55,g)
    wet=np.full(n,.15); Lb,out,_,_=PT_lid(V); k=(1-ss(out,.003,.014))*(hd>.5)*(Lb<B.EYE['r']+.03); g*=1-k; wet=np.maximum(wet,.75*k); k=(hd>.5)*np.exp(-(((x-.045)/.040)**2+((y-4.315)/.040)**2+((z-2.285)/.050)**2)); g*=1-.5*k; wet=np.maximum(wet,.5*k); k=(1-ss(np.abs(y-B.lipy(x,z)),.003,.012))*(hd>.5)*(z>B.ZC-.01); g*=1-k; wet=np.maximum(wet,.7*k)
    h=np.isin(lab,(HOF,SOL)); g=np.where(h,0,g); wet=np.where(h,.45,wet); m=lab==MO; g=np.where(m,0,g); wet=np.where(m,1,wet); dp=np.zeros(n); dp[m]=.25+.75*ss(-z[m],-2.20,-1.99); return np.c_[np.zeros(n),g,wet,dp]
def PT_lid(V): import paint as PA; return PA.lid_out(np.c_[np.abs(V[:,0]),V[:,1:]])
_C={}
def load(both=False):
    """왼쪽 반(솔기에서 나눈 점). Ur·Tr·wr: 같은 점이 오른쪽에서 갖는 그림의 자리와 접선. both: 그림(texel.py)의 면 차례대로, 오른쪽 띠까지 함께"""
    if not _C:
        d=np.load(W+'near_uv.npz'); V,F,N,Wt,L,uv,ur=[d[k] for k in ('V','F','N','W','L','uv','uvr')]; V,N,Wt=V.astype(float).copy(),N.astype(float).copy(),Wt.astype(float).copy(); Wt=WT.lids(V,Wt); mid=V[:,0]<1e-6; V[mid,0]=0; N[mid,0]=0; N=nz(N); lab=np.full(len(V),-1); lab[F.ravel()]=np.repeat(L,3); M=marks(V,N,Wt,lab); vi,G,U,T,w,i=tangents(V,F,N,uv)
        R=np.array([-1,1,1.0]); _,G2,_,T2,w2,_=tangents(V*R,F[:,::-1],N*R,ur); c2=G2[:,::-1].reshape(-1)[i]; Ur=ur[:,::-1].reshape(-1,2)[i]; dv=FL.smoothed(V[vi],G,N[vi],FL.way(V[vi],N[vi],Wt[vi])); S=FL.chart(V[vi],G,N[vi],dv); _C.update(D=dict(V=V[vi],N=N[vi],T=T,w=w,U=U,W=Wt[vi],M=M[vi],S=S,Ur=Ur,Tr=T2[c2],wr=w2[c2]),G=G,L=L,way=dv); print('점',len(vi),'삼각형',len(G),'접선 뒤집힘',(w<0).mean().round(3),(w2<0).mean().round(3))
    D,G,L=_C['D'],_C['G'],_C['L']
    if not both: return D,G
    s=L==STR; A=join(D,mirror(D)); return A,np.r_[G,G[s][:,::-1]+len(D['V'])],None
def finish(D):
    """조각들에 접선을 붙인다"""
    n=len(D['V']); T=np.cross(D['N'],[.31,.01,.95]); D=dict(D); D['T']=nz(T); D['w']=np.ones(n); D['S']=np.zeros((n,2)); D['Ur']=D['U'].copy(); D['Tr']=D['T']*[-1,1,1]; D['wr']=-D['w']; return D
def mirror(D): R=np.array([-1,1,1.0]); return dict(V=D['V']*R,N=D['N']*R,T=D['Tr'].copy(),w=D['wr'].copy(),U=D['Ur'].copy(),W=D['W'][:,SWAP],M=D['M'].copy(),S=D['S'].copy())
def join(a,b): return {k:np.concatenate([a[k],b[k]]) for k in KEYS}
def order(F,n):
    I=np.ascontiguousarray(F,np.uint32).ravel(); o=np.zeros_like(I); ip=lambda a:a.ctypes.data_as(ctypes.POINTER(ctypes.c_uint)); _L.meshopt_optimizeVertexCache.argtypes=[ctypes.POINTER(ctypes.c_uint)]*2+[ctypes.c_size_t]*2; _L.meshopt_optimizeVertexCache.restype=None; _L.meshopt_optimizeVertexCache(ip(o),ip(I),len(I),n); return o.reshape(-1,3).astype(int)
def four(Wt):
    """뼈 넷만: 다섯째 몫만큼 모두 덜어 낸다(넷째와 다섯째가 바뀌는 곳에서 끊기지 않게)"""
    f=-np.sort(-Wt,1)[:,4:5]; q=np.maximum(Wt-f,0); return q/q.sum(1,keepdims=True)
def middle(V,Wt):
    """한가운데의 점: 왼쪽 뼈와 오른쪽 뼈의 몫이 꼭 같고, 넷으로 줄일 때 짝은 함께 남거나 함께 빠진다(조금만 달라도 다리를 벌리고 설 때 배 한가운데가 벌어진다)"""
    m=np.where(np.abs(V[:,0])<1e-6)[0]; A=(Wt[m]+Wt[m][:,SWAP])/2; ix=np.zeros((len(m),4),int); q=np.zeros((len(m),4),int)
    for i,a in enumerate(A):
        put,out=[],0.0
        for b in np.argsort(-a,kind='stable'):
            if a[b]<=0: break
            if SWAP[b]<b or b in put: continue
            s=[b] if SWAP[b]==b else [b,SWAP[b]]
            if len(put)+len(s)<=4: put+=s
            else: out=max(out,a[b])
        w=np.maximum(a[put]-out,0); w=np.floor(w/w.sum()*255+.5).astype(int); one=[j for j,b in enumerate(put) if SWAP[b]==b]; w[one[0] if one else 0]+=255-w.sum(); ix[i,:len(put)]=put; q[i,:len(put)]=w
    return m,ix,q
def quant(Wt):
    ix=np.argsort(-Wt,axis=1,kind='stable')[:,:4]; w=np.take_along_axis(Wt,ix,1); w/=w.sum(1,keepdims=True); q=np.floor(w*255+.5).astype(int); q[:,0]+=255-q.sum(1); return ix,q
def pack(D,F,name):
    F=order(F,len(D['V'])); D=dict(D); full=D['W']; D['W']=four(full); u,i=np.unique(F.ravel(),return_index=True); od=u[np.argsort(i)]; mp=np.full(len(D['V']),-1); mp[od]=np.arange(len(od)); D={k:v[od] for k,v in D.items()}; F=mp[F]; D['ix'],D['wq']=quant(D['W']); m,ix,q=middle(D['V'],full[od]); D['ix'][m],D['wq'][m]=ix,q; print('   %s: 점 %d 삼각형 %d'%(name,len(od),len(F))); return D,F
def grid(a,k=4096):
    """1/k 칸에 맞춘 수: 눈에는 같고(0.24 mm), 줄이면 절반쯤 작다"""
    return np.round(np.asarray(a,float)*k)/k
def octo(N):
    """법선을 팔면체 좌표의 8비트 칸에(0.5도쯤): Godot가 16비트로 적을 때 두 바이트가 같아져 잘 줄어든다"""
    q=N/np.abs(N).sum(1,keepdims=True); f=q[:,2]<0; p=q[:,:2].copy(); p[f]=((1-np.abs(q[:,[1,0]]))*np.where(p>=0,1,-1))[f]; p=np.round((p*.5+.5)*255)/255*2-1; z=1-np.abs(p).sum(1); t=np.maximum(-z,0)[:,None]; return nz(np.c_[p-np.where(p>=0,1,-1)*t,z])
def write(path,out):
    b=struct.pack('<4sI',b'RHN2',len(out))
    for lv,(D_,F_) in enumerate(out): b+=struct.pack('<III',len(D_['V']),len(F_)*3,int(lv==0))+grid(D_['V']).astype('<f4').tobytes()+D_['N'].astype('<f4').tobytes()+np.c_[D_['T'],D_['w']].astype('<f4').tobytes()+grid(np.c_[D_['U'][:,0],1-D_['U'][:,1]],8192).astype('<f4').tobytes()+(grid(D_['S'],2048).astype('<f4').tobytes() if lv==0 else b'')+(D_['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+D_['ix'].astype(np.uint8).tobytes()+D_['wq'].astype(np.uint8).tobytes()+F_[:,::-1].astype('<i4').tobytes()        # Godot는 시계 방향이 앞면. 둘째 자리는 가까운 것에만
    open(path,'wb').write(b); print('파일 %.0f KB'%(len(b)/1024))
def main():
    D,G=load(); out=[]; lab=_C['L']
    for lv,(nt,e) in enumerate(((None,0),(4600,.02),(1350,.06))):
        F=G
        if nt: F,er=simp(D['V'],G,nt,e,None,np.c_[D['N'],D['U']*3.0,D['Ur']*3.0],np.array([.5]*3+[.35]*4)*(1.0 if lv==1 else .6),1); print('단계',lv,'반쪽',len(F),'어긋남 %.4f'%er)
        E_,Ef=PT.build(lv).done(); E_=finish(E_); n0=len(D['V']); A={k:np.concatenate([D[k],E_[k]]) for k in D}; Af=np.r_[F,Ef+n0]; n=len(A['V']); R=mirror(A); mid=A['V'][:,0]<1e-6; R['V'][mid,0]=0; out.append(pack(join({k:A[k] for k in KEYS},R),np.r_[Af,Af[:,::-1]+n],('가까이','중간','멀리')[lv]))
    write(W+'giraffe.bin',out); np.savez(W+'final.npz',**{'%s%d'%(k,i):v for i,(D_,F_) in enumerate(out) for k,v in list(D_.items())+[('F',F_)]})
if __name__=='__main__': main()
