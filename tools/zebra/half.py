"""3 mm 덩어리의 왼쪽 반을 거리함수의 겉면에 정확히 붙이고(뉴턴 두 번) 법선과 함께 저장한다."""
from place import W
import numpy as np, time, rast, body as B, scipy.sparse as sp, multiprocessing as mp
def _f(a): q=a.astype(np.float32); return _B.F(q[:,0],q[:,1],q[:,2])
if __name__=='__main__':
    t=time.time(); d=np.load(W+'hi.npz'); V,F=d['V'],d['F']; F=F[(V[F][:,:,0]>-1e-9).all(1)]; u=np.unique(F); r=-np.ones(len(V),int); r[u]=np.arange(len(u)); V=V[u]; F=r[F]; F=B.biggest(V,F) if False else F; mid=V[:,0]<1e-7; print('반쪽 점',len(V),'면',len(F),'가운데',mid.sum())
    _B=B.body(); pool=mp.get_context('fork').Pool(4); F_=lambda P: np.concatenate(pool.map(_f,np.array_split(P,16))).astype(np.float64)
    def nrm(V): N=rast.normals(V,F); N[mid,0]=0; return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    for it in range(2): N=nrm(V); f0=F_(V); h=.0012; g=np.clip((F_(V+N*h)-f0)/h,.35,2.0); V=V+N*np.clip(-f0/g,-.0025,.0025)[:,None]; V[mid,0]=0; print('어긋남 평균 %.3f mm'%(np.abs(f0).mean()*1e3),'%.0fs'%(time.time()-t))
    E=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; A=sp.coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); A.data[:]=1; D=np.asarray(A.sum(1)).ravel()
    for lam in (.5,-.52,.5,-.52,.5,-.52): Q=V+lam*((A@V)/D[:,None]-V); Q[mid]=V[mid]; V=Q      # 꺾인 곳의 작은 떨림만 지우는 아주 약한 다듬기
    N=nrm(V); np.savez(W+'half.npz',V=V.astype(np.float32),F=F.astype(np.int32),N=N.astype(np.float32),mid=mid,eye=d['eye']); print('끝 %.0fs'%(time.time()-t))
