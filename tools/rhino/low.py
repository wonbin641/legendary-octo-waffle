"""가까이서 보는 모델: 반쪽 덩어리를 곳마다 다른 촘촘함으로 줄인다(머리·발은 촘촘, 배·안쪽은 성기게). 법선과 가중치를 함께 지킨다."""
import mouth as MO
import numpy as np, time, rast, bones as BN
from head import O; from weights import simp,compact; from scipy.spatial import cKDTree
IX=BN.IX
def transfer(V,N,mv,mf,mW,k=5):
    mN=rast.normals(mv,mf); a=cKDTree(np.c_[mv,mN*.06]); d,i=a.query(np.c_[V,N*.06],k=k,workers=4); w=1/(d**2+1e-8); w/=w.sum(1,keepdims=True); return (mW[i]*w[...,None]).sum(1)
def build(nh=8600,nm_=1500,nf=2900,nb=8200,log=True):
    t=time.time(); d=np.load(O+'../w/half.npz'); V,F,N=d['V'].astype(np.float64),d['F'].astype(np.int64),d['N'].astype(np.float64); m=np.load(O+'../w/mid.npz'); W=transfer(V,N,m['V'],m['F'],m['W'].astype(np.float64))
    use=[i for i in range(BN.NB) if W[:,i].max()>.05]; at=np.c_[N,W[:,use]]; aw=np.r_[np.full(3,.020),np.full(len(use),.012)]
    head=(W[:,IX['head']]+W[:,IX['jaw']]+W[:,IX['ear_l']]); y=V[:,1]; z=V[:,2]
    A=(head>.35); B_=(y<.24); idx=np.arange(len(V)); Mo=A&(y<.545)&(MO.plan(V[:,0],z)[1]<.026)      # 입술 선 둘레는 따로 촘촘하게
    def part(F,keep,n,err=.02):
        lock=~keep; tri=keep[F].any(1); other=(~tri).sum(); f,e=simp(V,F,n+other,err,lock=lock,at=at,aw=aw); return f,e
    f=F; r=[]
    for nm,K,n in (('머리',A&~Mo,nh),('입',Mo,nm_),('발',B_&~A,nf),('몸',~A&~B_,nb)):
        k=K.copy(); g,e=part(f,k,n); r.append((nm,int(K[g].any(1).sum()),round(e*1e3,3))); f=g
    # 경계에 남은 촘촘한 띠를 한 번 더
    bd=np.abs(head-.35)<.33; bd|=np.abs(y-.24)<.035; f2,e=part(f,bd,int(.45*bd[f].any(1).sum())); r.append(('경계',len(f2),round(e*1e3,3))); f=f2
    if log: print(r,'면',len(f),'%.1fs'%(time.time()-t))
    ar=np.linalg.norm(np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]),axis=1); lg=np.linalg.norm(V[f]-V[np.roll(f,1,1)],axis=2).max(1); bad=ar<lg*lg*2e-3; f=f[~bad]      # 실처럼 가는 삼각형은 버린다(틈이 생기지 않는 한 줄짜리)
    if log: print('버린 가는 면',bad.sum())
    k=np.sort(f,1); _,i,c=np.unique(k,axis=0,return_inverse=True,return_counts=True); dbl=c[i.ravel()]>1; f=f[~dbl]      # 앞뒤로 맞붙은 두 겹(같은 세 점)은 둘 다 지운다
    if log: print('지운 두 겹',dbl.sum())
    f,u,v,n,w=compact(f,V,N,W); return v,f,n,w,u
if __name__=='__main__':
    import cv2; v,f,n,w,u=build(); np.savez(O+'../w/near.npz',V=v,F=f,N=n,W=w,U=u); print('점',len(v),'가운데',(v[:,0]<1e-7).sum())
    e=np.linalg.norm(v[f]-v[np.roll(f,1,1)],axis=2); print('모서리 길이 cm: 가운데값 %.2f, 95%% %.2f, 최대 %.2f'%tuple(np.percentile(e,[50,95,100])*100))
    from pose import mirror; vv,ff,_=mirror(v,f,w); 
    def wire(eye,tg,fov,W=960,H=700):
        im=rast.view3(vv,ff,eye,tgt=tg,fov=fov,w=W,h=H); P,_=rast.look(vv,eye,tg,fov,W*2,H*2); tid,zb,bc=rast.raster(P,ff,W*2,H*2); o=cv2.resize(im,(W*2,H*2)); vis=np.unique(tid[tid>=0])
        for t in vis: cv2.polylines(o,[(P[ff[t],:2]*8).astype(np.int32)],True,(60,40,20),1,cv2.LINE_AA,3)
        return cv2.resize(o,(W,H),interpolation=cv2.INTER_AREA)
    a=[wire((5.6,1.2,2.6),(0,.86,.38),33),wire((2.3,1.15,3.6),(.05,.95,1.4),24)]; cv2.imwrite(O+'wire.jpg',np.hstack(a),[1,88])
