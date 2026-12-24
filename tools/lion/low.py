"""세 거리의 가죽: 반쪽 덩어리를 곳마다 다른 촘촘함으로 줄인다(머리·입·귀·발은 촘촘, 몸통은 성기게). 법선과 뼈의 몫을 함께 지킨다."""
from place import W, O, zy, uv
import numpy as np, time, rast, bones as BN, body as B
from weights import simp, compact; from scipy.spatial import cKDTree; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
IX=BN.IX
def transfer(V,N,mv,mf,mW,k=5):
    mN=rast.normals(mv,mf); a=cKDTree(np.c_[mv,mN*.05]); d,i=a.query(np.c_[V,N*.05],k=k,workers=4); w=1/(d**2+1e-8); w/=w.sum(1,keepdims=True); return (mW[i]*w[...,None]).sum(1)
_C={}
def load():
    if not _C:
        d=np.load(W+'half.npz'); V,F,N=d['V'].astype(np.float64),d['F'].astype(np.int64),d['N'].astype(np.float64); m=np.load(W+'mid.npz'); Wt=transfer(V,N,m['V'],m['F'],m['W'].astype(np.float64)); x,y,z=V.T
        hd=Wt[:,IX['head']]+Wt[:,IX['jaw']]+Wt[:,IX['lip_l']]
        k=(hd>.9)&(z>B.ZC+.003)&(y<1.27); dn=k&(y<B.lipy(x,z)); q=Wt[dn].copy(); q[:,IX['jaw']]+=q[:,IX['head']]+q[:,IX['lip_l']]; q[:,IX['head']]=q[:,IX['lip_l']]=0; Wt[dn]=q; up=k&~dn; Wt[up,IX['head']]+=Wt[up,IX['jaw']]; Wt[up,IX['jaw']]=0      # (입술의 위아래가 서로의 몫을 옮겨 받지 않게)
        q=(hd>.3)&(z>.90); k=np.full(len(V),9.0); Q=B.body().Q; k[q]=B.full(x[q].astype(np.float32),y[q].astype(np.float32),z[q].astype(np.float32),Q,False); _C.update(V=V,F=F,N=N,Wt=Wt,hd=hd,cav=q&(k<-.0045)); print('입안의 점',_C['cav'].sum())
    return _C
def sheets(f,v):
    """모서리 하나를 면 셋 이상이 나눠 쓰는 자리(맞닿은 윗입술과 아랫입술 따위)를 두 겹으로 가른다: 펴는 일이 그런 모서리에서 망가진다. 돌려주는 것: 면, 점마다 본디 번호"""
    from itertools import permutations
    m=len(f); D=np.r_[f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]; E=np.sort(D,1); t=np.tile(np.arange(m),3); up=D[:,0]<D[:,1]; o=np.lexsort((E[:,1],E[:,0])); cut=np.r_[0,np.where((E[o][1:]!=E[o][:-1]).any(1))[0]+1,len(o)]; near={}; many=[]; at={}
    for i in range(m):
        for c in f[i]: at.setdefault(c,[]).append(i)
    for a,b in zip(cut[:-1],cut[1:]):
        g=o[a:b]; e=tuple(E[g[0]])
        if b-a==2:
            for c in e: near.setdefault(c,[]).append((t[g[0]],t[g[1]]))
        elif b-a>2: many.append((e,[t[i] for i in g if up[i]],[t[i] for i in g if not up[i]]))
    def fans(c,more=()):
        r={i:i for i in at[c]}
        def root(i):
            while r[i]!=i: i=r[i]
            return i
        for i,j in list(near.get(c,[]))+list(more): r[root(i)]=root(j)
        q={}
        for i in at[c]: q.setdefault(root(i),[]).append(i)
        return list(q.values())
    for e,p,q in many:                                  # 짝짓는 길 가운데 두 겹으로 갈라지는 것
        best=max(permutations(q),key=lambda k: sum(len(fans(c,list(zip(p,k)))) for c in e))
        for c in e: near.setdefault(c,[]).extend(zip(p,best))
    f=f.copy(); org=list(range(len(v)))
    for c in list(at):
        for fs in fans(c)[1:]:
            org.append(c)
            for i in fs: f[i][f[i]==c]=len(org)-1
    return f,np.array(org)
def build(nh=5600,nm=1500,nc=900,ne=1100,nf=2600,nb=4300,log=True):
    t=time.time(); C=load(); V,F,N,Wt,hd,cav=[C[k] for k in('V','F','N','Wt','hd','cav')]; Q=Wt.copy()
    for k,p in (('elb_l','fore_l'),('wri_l','paw_l'),('stif_l','shank_l'),('hock_l','meta_l'),('tail7','tail6'),('tail3','tail2')): Q[:,IX[p]]+=Q[:,IX[k]]; Q[:,IX[k]]=0      # (함께 지킬 값은 한 번에 32개까지)
    use=[i for i in range(BN.NB) if Q[:,i].max()>.05]; at=np.c_[N,Q[:,use]]; aw=np.r_[np.full(3,.020),np.full(len(use),.012)]; assert at.shape[1]<=32,at.shape
    x,y,z=V.T; er=Wt[:,IX['ear_l']]>.3; H=(hd>.35)&~er; h=y-B.lipy(x,z); Mo=H&~cav&(np.abs(h)<.013)&(z>B.ZC-.02); Ft=y<.165; f=F; r=[]
    for nm_,Kp,n in (('입안',cav,nc),('귀',er,ne),('입',Mo,nm),('머리',H&~Mo&~cav,nh),('발',Ft,nf),('몸',~H&~er&~Ft&~cav,nb)):
        lock=~Kp; other=(~Kp[f].any(1)).sum(); g,e=simp(V,f,n+other,.02,lock=lock,at=at,aw=aw); r.append((nm_,int(Kp[g].any(1).sum()),round(e*1e3,3))); f=g
    # 나눈 자리에 남은 촘촘한 띠를 한 번 더
    bd=(np.abs(hd-.35)<.33)|(np.abs(y-.165)<.03)|((Wt[:,IX['ear_l']]>.02)&(Wt[:,IX['ear_l']]<.6))|(H&(np.abs(np.abs(h)-.013)<.009)&(z>B.ZC-.04)); g,e=simp(V,f,int(.45*bd[f].any(1).sum())+(~bd[f].any(1)).sum(),.02,lock=~bd,at=at,aw=aw); r.append(('경계',len(g),round(e*1e3,3))); f=g
    if log: print(r,'면',len(f),'%.1fs'%(time.time()-t))
    ar=np.linalg.norm(np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]),axis=1); lg=np.linalg.norm(V[f]-V[np.roll(f,1,1)],axis=2).max(1); bad=ar<lg*lg*2e-3; f=f[~bad]; k=np.sort(f,1); _,i,c=np.unique(k,axis=0,return_inverse=True,return_counts=True); dbl=c[i.ravel()]>1; f=f[~dbl]
    if log: print('버린 가는 면',bad.sum(),'지운 두 겹',dbl.sum())
    f,u,v,n,w=compact(f,V,N,Wt); f,o=sheets(f,v)
    A=coo_matrix((np.ones(len(f)*2),(np.r_[f[:,0],f[:,1]],np.r_[f[:,1],f[:,2]])),(len(o),len(o))); l=connected_components(A,directed=False)[1]; c=np.bincount(l[f[:,0]],minlength=l.max()+1); k=c[l[f[:,0]]]>40      # (줄이다가 떨어져 나온 티끌: 이음매 없이 닫힌 덩어리라 펼 수도 없다)
    if log and (len(o)>len(v) or not k.all()): print('가른 점',len(o)-len(v),'버린 티끌의 면',int((~k).sum()))
    f=f[k]; q,i=np.unique(f,return_inverse=True); o=o[q]; return v[o],i.reshape(-1,3),n[o],w[o],u[o]
if __name__=='__main__':
    import cv2; v,f,n,w,u=build(); np.savez(W+'near.npz',V=v,F=f,N=n,W=w,U=u,cav=load()['cav'][u]); print('점',len(v),'가운데',(v[:,0]<1e-7).sum()); e=np.linalg.norm(v[f]-v[np.roll(f,1,1)],axis=2); print('모서리 cm: 가운데값 %.2f, 95%% %.2f, 최대 %.2f'%tuple(np.percentile(e,[50,95,100])*100))
    from pose import mirror; vv,ff,_=mirror(v,f,w); nn=np.r_[n,n*[-1,1,1]]
    def wire(eye,tg,fov,W_=960,H=760):
        im=rast.view3(vv,ff,eye,tgt=tg,fov=fov,w=W_,h=H,N=nn); P,_=rast.look(vv,eye,tg,fov,W_*2,H*2); tid,zb,bc=rast.raster(P,ff,W_*2,H*2); o=cv2.resize(im,(W_*2,H*2)); cv2.polylines(o,[(P[ff[t],:2]*8).astype(np.int32) for t in np.unique(tid[tid>=0])],True,(60,40,20),1,cv2.LINE_AA,3); return cv2.resize(o,(W_,H),interpolation=cv2.INTER_AREA)
    a=[wire((5.2,1.2,2.6),(0,.78,.10),26),wire((1.6,1.5,3.0),(.02,1.26,1.0),13)]; cv2.imwrite(O+'wire.jpg',np.hstack(a),[1,88])
