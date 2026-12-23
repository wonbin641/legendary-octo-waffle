"""4 mm 덩어리의 왼쪽 반을 거리함수의 겉면에 정확히 붙이고(뉴턴 한두 번) 법선과 함께 저장한다."""
import numpy as np, time, rast, shape as SH, relief as RL, body as B
from head import load,O
t=time.time(); d=np.load(O+'../w/hi.npz'); V,F=d['V'],d['F']; F=F[:len(F)//2]; assert V[F][:,:,0].min()>-1e-9
from scipy.sparse.csgraph import connected_components as cc; import scipy.sparse as sp
g=sp.coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),(len(V),)*2); n,l=cc(g,directed=False); c=np.bincount(l[F[:,0]],minlength=n); F=F[l[F[:,0]]==np.argmax(c)]
u=np.unique(F); r=-np.ones(len(V),int); r[u]=np.arange(len(u)); V=V[u]; F=r[F]; mid=V[:,0]<1e-7
if np.einsum('ij,ij->i',V[F[:,0]],np.cross(V[F[:,1]],V[F[:,2]])).sum()<0: F=F[:,::-1]
print('반쪽 점',len(V),'면',len(F),'가운데 점',mid.sum(),'조각',(c>0).sum(),'%.0fs'%(time.time()-t))
Q,_,_=SH.solved(); b=B.Body(Q,RL.side(),RL.top()); 
def F_(P): 
    o=np.empty(len(P),np.float64)
    for i in range(0,len(P),200000): q=P[i:i+200000].astype(np.float32); o[i:i+200000]=b.F(q[:,0],q[:,1],q[:,2])
    return o
def nrm(V,F):
    N=rast.normals(V,F); N[mid,0]=0; return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
e=[]
for it in range(2):
    N=nrm(V,F); f0=F_(V); h=.0015; f1=F_(V+N*h); g=np.clip((f1-f0)/h,.35,2.0); st=np.clip(-f0/g,-.003,.003); V=V+N*st[:,None]; V[mid,0]=0; e.append(np.abs(f0).mean()*1000); print('어긋남 평균 %.3f mm'%e[-1],'%.0fs'%(time.time()-t))
# 뿔·발톱 경계 같은 꺾인 곳의 작은 떨림만 지우는 아주 약한 다듬기
E=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; A=sp.coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); A.data[:]=1; D=np.asarray(A.sum(1)).ravel()
for lam in (.5,-.52,.5,-.52):
    W=V+lam*((A@V)/D[:,None]-V); W[mid,0]=0; bd=mid; W[bd]=V[bd]; V=W
N=nrm(V,F); np.savez(O+'../w/half.npz',V=V.astype(np.float32),F=F.astype(np.int32),N=N.astype(np.float32),mid=mid); print('끝 %.0fs'%(time.time()-t))
