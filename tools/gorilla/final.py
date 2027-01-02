"""게임에 넣을 메시: 왼쪽 반을 거울로 붙이고 작은 조각들(parts.py)을 심어 세 단계(가까이·중간·멀리)로 줄여 한 파일로 쓴다. 긴 털은 따로(hair.py). (사자의 final.py와 같은 길)
   점의 색: 빨강 = 무엇(0 가죽, parts.py의 WET·HARD·EYE), 초록 = 털(1)인지 맨살(0)인지, 파랑 = 맨살의 번들거림, 알파 = 입 속의 깊이"""
from place import W, O
import numpy as np, struct, ctypes, sys, rast, bones as BN, body as B, weights as WT, parts as PT, fur as FU
from unfold import TOR,ARO,ARI,HEAD,EO,EI,MO,HAB,HAP,LEO,LEI,FOT,FOB
IX=BN.IX; NB=BN.NB; names=BN.NAMES; ss=B.ss; nz=PT.nz; KEYS='VNTwUWM'
SWAP=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in ('_l','_r') else IX[n] for n in names])
def tangents(V,F,N,uv):
    """삼각형마다 다른 uv(F,3,2)를 이음매에서 나눈 점으로, 접선과 함께"""
    key=np.c_[F.reshape(-1),np.round(uv.reshape(-1,2)*16384).astype(np.int64)]; _,i,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); G=inv.reshape(-1,3); vi=F.reshape(-1)[i]; U=uv.reshape(-1,2)[i]; P=V[F]; e1,e2=P[:,1]-P[:,0],P[:,2]-P[:,0]; d1,d2=uv[:,1]-uv[:,0],uv[:,2]-uv[:,0]; dt=d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]; dt=np.where(np.abs(dt)<1e-14,1e-14,dt)[:,None]; tu=nz((e1*d2[:,1:]-e2*d1[:,1:])/dt); tv=nz((e2*d1[:,:1]-e1*d2[:,:1])/dt); ar=np.linalg.norm(np.cross(e1,e2),axis=1)[:,None]; T=np.zeros((len(i),3)); Q=T.copy()
    for k in range(3): np.add.at(T,G[:,k],tu*ar); np.add.at(Q,G[:,k],tv*ar)
    n=N[vi]; T-=n*(T*n).sum(1,keepdims=True); bad=np.linalg.norm(T,axis=1)<1e-9; T[bad]=np.cross(n[bad],[.1,.3,1.0]); T=nz(T); w=np.sign((np.cross(n,T)*Q).sum(1)); w[w==0]=1; return vi,G,U,T,w
def load():
    d=np.load(W+'near_uv.npz'); V,F,N,Wt,L,uv=[d[k] for k in ('V','F','N','W','L','uv')]; V,N,Wt=V.astype(float).copy(),N.astype(float).copy(),Wt.astype(float).copy(); Wt=WT.lids(V,Wt); mid=V[:,0]<1e-6; V[mid,0]=0; N[mid,0]=0; N=nz(N)
    lab=np.full(len(V),-1); lab[F.ravel()]=np.repeat(L,3); fu,wet,deep=FU.points(V,N,Wt,lab); vi,G,U,T,w=tangents(V,F,N,uv); M=np.c_[np.zeros(len(vi)),fu[vi],wet[vi],deep[vi]]; print('점',len(vi),'삼각형',len(G),'접선 뒤집힘',(w<0).mean().round(3)); return dict(V=V[vi],N=N[vi],T=T,w=w,U=U,W=Wt[vi],M=M),G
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
def grid(a,k=8192):
    """1/k 칸에 맞춘 수: 눈에는 같고(0.12 mm), 줄이면 절반쯤 작다"""
    return np.round(np.asarray(a,float)*k)/k
def write(path,out):
    b=struct.pack('<4sI',b'RHN1',len(out))
    for D_,F_ in out: b+=struct.pack('<II',len(D_['V']),len(F_)*3)+grid(D_['V']).astype('<f4').tobytes()+D_['N'].astype('<f4').tobytes()+np.c_[D_['T'],D_['w']].astype('<f4').tobytes()+grid(np.c_[D_['U'][:,0],1-D_['U'][:,1]]).astype('<f4').tobytes()+(D_['M'].clip(0,1)*255+.5).astype(np.uint8).tobytes()+D_['ix'].astype(np.uint8).tobytes()+D_['wq'].astype(np.uint8).tobytes()+F_[:,::-1].astype('<i4').tobytes()        # Godot는 시계 방향이 앞면
    open(path,'wb').write(b); print('파일 %.0f KB'%(len(b)/1024))
def main():
    D,G=load(); out=[]
    for lv,(nt,e) in enumerate(((None,0),(5200,.02),(1300,.06))):
        F=G
        if nt: F,er=WT.simp(D['V'],G,nt,e,None,np.c_[D['N'],D['U']*3.0],np.array([.5]*5)*(1.0 if lv==1 else .6),1); print('단계',lv,'반쪽',len(F),'어긋남 %.4f'%er)
        E_,Ef=PT.build(lv).done(); A=join(D,finish(E_)); Af=np.r_[F,Ef+len(D['V'])]; M=mirror(A); n=len(A['V']); out.append(pack(join(A,M),np.r_[Af,Af[:,::-1]+n],('가까이','중간','멀리')[lv]))
    write(W+'gorilla.bin',out); np.savez(W+'final.npz',**{'%s%d'%(k,i):v for i,(D_,F_) in enumerate(out) for k,v in list(D_.items())+[('F',F_)]})
if __name__=='__main__': main()
