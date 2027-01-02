"""고운 덩어리의 왼쪽 반을 거리함수의 겉면에 정확히 붙이고(뉴턴 세 번), 넓은 곳의 잔 물결을 다듬어 법선과 함께 저장한다. (사자, 고릴라의 half.py와 같은 길)"""
from place import W
import numpy as np, time, rast, body as B, scipy.sparse as sp, multiprocessing as mp
def _f(a): return _B.F(a)
def fine(V):
    """1이면 가는 곳(눈, 코, 입, 귀, 발굽): 다듬기를 아주 약하게"""
    x,y,z=np.abs(V[:,0]),V[:,1],V[:,2]; s=B.ss; P=np.c_[x,y,z]; e=B.eye_c()+np.array([.02,0,.008]); g=lambda c,r0,r1,k=(1,1,1): 1-s(np.linalg.norm((P-np.array(c))/np.array(k),axis=1),r0,r1); n=np.mean(B.NOST_L,0)
    ear=np.zeros(len(V)); m=(x>.14)&(y>4.44)&(y<4.92)&(z<1.74)&(z>1.38)
    if m.any(): S,k,h,_=B.ear_loc(P[m]); ear[m]=np.maximum(s(np.abs(k),.62,.92)*s(S,-.16,-.02),s(S,.30,.55))*(1-s(np.abs(h),.012,.030))
    return np.maximum.reduce([g(e,.050,.085),g(n,.032,.055,(1.0,1.1,1.5)),(1-s(np.abs(y-B.lipy(x,z)),.010,.024))*(z>B.ZC-.05)*(y>4.0),(1-s(x,.004,.012))*(z>2.28)*(y>4.1)*(y<4.16),ear,(1-s(y,.13,.20))])
if __name__=='__main__':
    t=time.time(); d=np.load(W+'hi.npz'); V,F=d['V'],d['F']; F=F[(V[F][:,:,0]>-1e-9).all(1)]; u=np.unique(F); r=-np.ones(len(V),int); r[u]=np.arange(len(u)); V=V[u]; F=r[F]; mid=V[:,0]<1e-7; print('반쪽 점',len(V),'면',len(F),'가운데',mid.sum())
    _B=B.Body.__new__(B.Body); pool=mp.get_context('fork').Pool(4); F_=lambda P: np.concatenate(pool.map(_f,np.array_split(P,48)))
    def nrm(V): N=rast.normals(V,F); N[mid,0]=0; return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    for it in range(3): N=nrm(V); f0=F_(V); h=.0015; g=np.clip((F_(V+N*h)-f0)/h,.30,3.0); V=V+N*np.clip(-f0/g,-.0040,.0040)[:,None]; V[mid,0]=0; print('어긋남 평균 %.3f mm'%(np.abs(f0).mean()*1e3),'%.0fs'%(time.time()-t))
    E=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; A=sp.coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); A.data[:]=1; D=np.asarray(A.sum(1)).ravel(); q=fine(V)[:,None]
    for i in range(30): lam=.5 if i%2==0 else -.52; k=1.0 if i<4 else 1-q; Q=V+lam*k*((A@V)/D[:,None]-V); Q[mid,0]=0; V=Q
    # 조각들을 이은 자리의 턱과 띠를 녹인다: 가는 곳을 뺀 겉면을 폭 3cm쯤으로(다리는 1.4, 머리는 0.9cm) 풀어 고르게
    from geo import cotan; from scipy.sparse.linalg import cg
    L,Ar=cotan(V,F); x,y,z=V.T; head=B.ss(y,4.05,4.25)*B.ss(z,1.45,1.60); leg=1-B.ss(y,1.55,1.95); tail=(1-B.ss(B.TAIL(V),.015,.045))*(z<-.9); w=(1-q[:,0])*(.032*(1-np.maximum(head,leg))+.016*leg*(1-head)+.0100*head); w=w*(1-tail)+.007*tail; C=L.tocoo(); k=C.data*np.minimum(w[C.row],w[C.col])**2; G=sp.coo_matrix((k,(C.row,C.col)),C.shape).tocsr(); G=sp.diags(np.asarray(G.sum(1)).ravel())-G; M=sp.diags(Ar)+G; Mx=M+sp.diags(np.where(mid,Ar*1e4,0)); J=sp.diags(1/M.diagonal()); Jx=sp.diags(1/Mx.diagonal())
    S=lambda Q: np.stack([cg(m_,Ar*Q[:,c],x0=Q[:,c],rtol=1e-6,maxiter=300,M=j_)[0] for c,m_,j_ in ((0,Mx,Jx),(1,M,J),(2,M,J))],1)
    for _ in range(2): Q=S(V); V=Q+S(V-Q); V[mid,0]=0      # (풀린 만큼을 한 번 더 더한다: 다리와 목이 가늘어지지 않게)
    print('턱 녹이기 %.0fs'%(time.time()-t))
    N=nrm(V); np.savez(W+'half.npz',V=V.astype(np.float32),F=F.astype(np.int32),N=N.astype(np.float32),mid=mid); M=V.copy(); M[:,0]*=-1; np.savez(W+'smooth.npz',V=np.r_[V,M],F=np.r_[F,F[:,::-1]+len(V)]); print('끝 %.0fs'%(time.time()-t))
