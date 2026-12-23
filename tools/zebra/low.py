"""가까이서 보는 모델: 반쪽 덩어리를 곳마다 다른 촘촘함으로 줄인다(머리·귀·발은 촘촘, 몸통은 성기게). 법선과 뼈의 몫을 함께 지킨다."""
from place import W, O, zy, uv
import numpy as np, time, rast, bones as BN, relief as RL, body as B
from weights import simp, compact; from scipy.spatial import cKDTree
IX=BN.IX
def transfer(V,N,mv,mf,mW,k=5):
    mN=rast.normals(mv,mf); a=cKDTree(np.c_[mv,mN*.05]); d,i=a.query(np.c_[V,N*.05],k=k,workers=4); w=1/(d**2+1e-8); w/=w.sum(1,keepdims=True); return (mW[i]*w[...,None]).sum(1)
def build(nh=5200,nm=900,ne=1500,nf=2100,nr=600,nb=5400,log=True):
    t=time.time(); d=np.load(W+'half.npz'); V,F,N=d['V'].astype(np.float64),d['F'].astype(np.int64),d['N'].astype(np.float64); m=np.load(W+'mid.npz'); Wt=transfer(V,N,m['V'],m['F'],m['W'].astype(np.float64)); Q=Wt.copy()
    for k,p in (('elb_l','fore_l'),('car_l','can_l'),('stif_l','shank_l'),('hock_l','meta_l'),('tail5','tail4'),('hoof_l','past_l'),('hhoof_l','hpast_l')): Q[:,IX[p]]+=Q[:,IX[k]]; Q[:,IX[k]]=0      # (함께 지킬 값은 한 번에 32개까지)
    use=[i for i in range(BN.NB) if Q[:,i].max()>.05]; at=np.c_[N,Q[:,use]]; aw=np.r_[np.full(3,.020),np.full(len(use),.012)]; assert at.shape[1]<=32
    x,y,z=V.T; hd=Wt[:,IX['head']]+Wt[:,IX['jaw']]; er=Wt[:,IX['ear_l']]>.3; H=(hd>.35)&~er; s,tt,_=RL.lip(y,z); Mo=H&(np.abs(s)<.012)&(z>1.33)&(y<1.26); Ft=y<.235; mn=(y>B.mane_lo(np.clip(z,*B.MZ))+.004)&(z>B.MZ[0]-.01)&(z<B.MZ[1]+.01)&(np.abs(x)<.05)&~H&~er
    f=F; r=[]
    for nm_,Kp,n in (('귀',er,ne),('입',Mo,nm),('머리',H&~Mo&~mn,nh),('발',Ft,nf),('갈기',mn,nr),('몸',~H&~er&~Ft&~mn,nb)):
        lock=~Kp; other=(~Kp[f].any(1)).sum(); g,e=simp(V,f,n+other,.02,lock=lock,at=at,aw=aw); r.append((nm_,int(Kp[g].any(1).sum()),round(e*1e3,3))); f=g
    # 나눈 자리에 남은 촘촘한 띠를 한 번 더
    bd=(np.abs(hd-.35)<.33)|(np.abs(y-.235)<.03)|((y>B.mane_lo(np.clip(z,*B.MZ))-.02)&(y<B.mane_lo(np.clip(z,*B.MZ))+.03)&(np.abs(x)<.06)&(z>B.MZ[0])&(z<B.MZ[1]))|((Wt[:,IX['ear_l']]>.02)&(Wt[:,IX['ear_l']]<.6)); g,e=simp(V,f,int(.45*bd[f].any(1).sum())+(~bd[f].any(1)).sum(),.02,lock=~bd,at=at,aw=aw); r.append(('경계',len(g),round(e*1e3,3))); f=g
    if log: print(r,'면',len(f),'%.1fs'%(time.time()-t))
    ar=np.linalg.norm(np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]),axis=1); lg=np.linalg.norm(V[f]-V[np.roll(f,1,1)],axis=2).max(1); bad=ar<lg*lg*2e-3; f=f[~bad]; k=np.sort(f,1); _,i,c=np.unique(k,axis=0,return_inverse=True,return_counts=True); dbl=c[i.ravel()]>1; f=f[~dbl]
    if log: print('버린 가는 면',bad.sum(),'지운 두 겹',dbl.sum())
    f,u,v,n,w=compact(f,V,N,Wt); return v,f,n,w,u
if __name__=='__main__':
    import cv2; v,f,n,w,u=build(); np.savez(W+'near.npz',V=v,F=f,N=n,W=w,U=u); print('점',len(v),'가운데',(v[:,0]<1e-7).sum()); e=np.linalg.norm(v[f]-v[np.roll(f,1,1)],axis=2); print('모서리 cm: 가운데값 %.2f, 95%% %.2f, 최대 %.2f'%tuple(np.percentile(e,[50,95,100])*100))
    from pose import mirror; vv,ff,_=mirror(v,f,w); nn=np.r_[n,n*[-1,1,1]]
    def wire(eye,tg,fov,W_=960,H=760):
        im=rast.view3(vv,ff,eye,tgt=tg,fov=fov,w=W_,h=H,N=nn); P,_=rast.look(vv,eye,tg,fov,W_*2,H*2); tid,zb,bc=rast.raster(P,ff,W_*2,H*2); o=cv2.resize(im,(W_*2,H*2)); cv2.polylines(o,[(P[ff[t],:2]*8).astype(np.int32) for t in np.unique(tid[tid>=0])],True,(60,40,20),1,cv2.LINE_AA,3); return cv2.resize(o,(W_,H),interpolation=cv2.INTER_AREA)
    a=[wire((5.6,1.3,2.6),(0,.95,.22),26),wire((2.6,1.6,3.4),(.05,1.52,1.3),14)]; cv2.imwrite(O+'wire.jpg',np.hstack(a),[1,88])
