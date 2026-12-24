"""2.4 mm 덩어리의 왼쪽 반을 거리함수의 겉면에 정확히 붙이고(뉴턴 두 번) 법선과 함께 저장한다."""
from place import W
import numpy as np, time, rast, body as B, scipy.sparse as sp, multiprocessing as mp
def _f(a): q=a.astype(np.float32); return _B.F(q[:,0],q[:,1],q[:,2])
def fill(V,F):
    """가운데가 아닌 곳의 바늘구멍(세 모서리)을 메운다."""
    E=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; have={(int(a),int(b)) for a,b in E[(np.unique(np.sort(E,1),axis=0,return_inverse=True,return_counts=True)[2])[np.unique(np.sort(E,1),axis=0,return_inverse=True)[1].ravel()]==1]}; nx={}
    for a,b in have:
        if max(V[a,0],V[b,0])>1e-6: nx[b]=a      # (구멍을 도는 차례는 면의 반대)
    new=[]
    for a in list(nx):
        b=nx.get(a); c=nx.get(b)
        if b is not None and c is not None and nx.get(c)==a: new.append((a,b,c)); [nx.pop(q) for q in (a,b,c)]
    print('메운 바늘구멍',len(new)); return np.r_[F,np.array(new,F.dtype).reshape(-1,3)]
if __name__=='__main__':
    t=time.time(); d=np.load(W+'hi.npz'); V,F=d['V'],d['F']; F=F[(V[F][:,:,0]>-1e-9).all(1)]; u=np.unique(F); r=-np.ones(len(V),int); r[u]=np.arange(len(u)); V=V[u]; F=r[F]; mid=V[:,0]<1e-7; F=fill(V,F); print('반쪽 점',len(V),'면',len(F),'가운데',mid.sum())
    _B=B.body(); pool=mp.get_context('fork').Pool(4); F_=lambda P: np.concatenate(pool.map(_f,np.array_split(P,16))).astype(np.float64)
    def nrm(V): N=rast.normals(V,F); N[mid,0]=0; return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    for it in range(2): N=nrm(V); f0=F_(V); h=.0012; g=np.clip((F_(V+N*h)-f0)/h,.35,2.0); V=V+N*np.clip(-f0/g,-.0025,.0025)[:,None]; V[mid,0]=0; print('어긋남 평균 %.3f mm'%(np.abs(f0).mean()*1e3),'%.0fs'%(time.time()-t))
    E=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; A=sp.coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); A.data[:]=1; D=np.asarray(A.sum(1)).ravel()
    # 작은 떨림을 지우는 다듬기: 눈·콧구멍·입술·발톱 자리처럼 가는 곳은 아주 약하게, 넓은 곳은 1 cm보다 잔 물결까지
    x,y,z=V.T; e=np.array(d['eye'][:3]); fine=np.maximum.reduce([1-B.ss(np.linalg.norm(V-e,axis=1),.040,.060),(1-B.ss(np.abs(y-B.lipy(x,z)),.010,.022))*(z>B.ZC-.04)*(y>1.0),1-B.ss(np.linalg.norm((V-[.034,1.250,1.268])/[1.0,1.0,1.3],axis=1),.022,.036),(1-B.ss(x,.004,.012))*(z>1.20)*(y<1.27)*(y>1.10),1-B.ss(y,.10,.14)])[:,None]
    for i in range(22): lam=.5 if i%2==0 else -.52; k=1.0 if i<6 else 1-fine; Q=V+lam*k*((A@V)/D[:,None]-V); Q[mid,0]=0; V=Q
    N=nrm(V); np.savez(W+'half.npz',V=V.astype(np.float32),F=F.astype(np.int32),N=N.astype(np.float32),mid=mid,eye=d['eye']); print('끝 %.0fs'%(time.time()-t))
