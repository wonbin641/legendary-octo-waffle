"""가까이의 가죽: 반쪽 덩어리를 곳마다 다른 촘촘함으로 줄인다(얼굴·입·귀·손·발은 촘촘, 몸통은 성기게). 법선과 뼈의 몫을 함께 지킨다. (사자의 low.py와 같은 길)"""
from place import W, O
import numpy as np, time, rast, bones as BN, body as B
from weights import simp, compact; from scipy.spatial import cKDTree; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
IX=BN.IX; ss=B.ss
def transfer(V,N,mv,mf,mW,k=5):
    mN=rast.normals(mv,mf); a=cKDTree(np.c_[mv,mN*.05]); d,i=a.query(np.c_[V,N*.05],k=k,workers=4); w=1/(d**2+1e-8); w/=w.sum(1,keepdims=True); return (mW[i]*w[...,None]).sum(1)
_C={}
def load():
    if not _C:
        d=np.load(W+'half.npz'); V,F,N=d['V'].astype(np.float64),d['F'].astype(np.int64),d['N'].astype(np.float64); m=np.load(W+'mid.npz'); Wt=transfer(V,N,m['V'],m['F'],m['W'].astype(np.float64)); x,y,z=V.T
        hd=Wt[:,[IX[k] for k in('head','jaw','lip_l','lipu','lipd','brow_l')]].sum(1); up_=[IX[k] for k in('head','lip_l','lipu')]; dn_=[IX['jaw'],IX['lipd']]
        k=(hd>.9)&(z>B.ZC+.003)&(y<1.25); dn=k&(y<B.lipy(x,z)); q=Wt[dn].copy(); q[:,IX['jaw']]+=q[:,up_].sum(1); q[:,up_]=0; Wt[dn]=q; up=k&~dn; q=Wt[up].copy(); q[:,IX['head']]+=q[:,dn_].sum(1); q[:,dn_]=0; Wt[up]=q      # (입술의 위아래가 서로의 몫을 옮겨 받지 않게)
        q=(hd>.3)&(z>.90)&(y<1.26)&(y>1.05); k=np.full(len(V),9.0); k[q]=B.full(V[q],False); cav=q&(k<-.0045)
        c=np.where(cav)[0]; h=y[c]-B.lipy(x[c],z[c]); w_=.0035-.0026*ss(z[c],B.ZC-.004,B.ZC+.006)*(1-ss(-k[c],.016,.022)); u=ss(h/w_,-1,1); bk=1-ss(z[c],.957,.972); u=(u*(1-bk)+ss(h,-.019,.017)*bk)[:,None]; q=Wt[c].copy(); al=up_+dn_; s=q[:,al].sum(1,keepdims=True)
        fl=(1-ss(-k[c],.013,.030))[:,None]; lu=q[:,up_[1:]]*fl*u; ld=q[:,dn_[1:]]*fl*(1-u); q[:,al]=0; q[:,up_[1:]]=lu; q[:,dn_[1:]]=ld; q[:,[IX['head']]]+=s*u-lu.sum(1,keepdims=True); q[:,[IX['jaw']]]+=s*(1-u)-ld.sum(1,keepdims=True); Wt[c]=q      # (입천장은 머리를, 입 바닥은 턱을 그대로 따라간다. 입술의 안쪽은 잇몸까지 입술과 함께 말려 올라가야 앞니가 드러난다. 위아래 둘 사이에서 늘어나는 것은 볼 안쪽과 목구멍뿐)
        _C.update(V=V,F=F,N=N,Wt=Wt,hd=hd,cav=cav); print('입안의 점',_C['cav'].sum())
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
def split(f,V,N,top=.075,it=8):
    """너무 긴 모서리를 고운 겉면의 점으로 나눈다: 실루엣과 굽힘이 고르고, 펼친 조각의 가장자리도 덜 들쭉날쭉하다"""
    mid=np.where(V[:,0]<1e-7)[0]; ka,km=cKDTree(np.c_[V,N*.03]),cKDTree(V[mid]); f=f.copy(); n0=len(f)
    for _ in range(it):
        E=np.sort(np.r_[f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]],1); t=np.tile(np.arange(len(f)),3); l=np.linalg.norm(V[E[:,0]]-V[E[:,1]],axis=1); far=l>top
        if not far.any(): break
        k=E[:,0]*len(V)+E[:,1]; u,first,inv=np.unique(k,return_index=True,return_inverse=True); on=[[] for _ in range(len(u))]
        for i in np.where(far)[0]: on[inv[i]].append(t[i])
        used=np.zeros(len(f),bool); new=[]; seen=set(np.unique(f).tolist())
        for j in sorted((j for j in range(len(u)) if on[j]),key=lambda j:-l[first[j]]):
            if used[on[j]].any(): continue
            a,b=E[first[j]]; p=(V[a]+V[b])/2
            if V[a,0]<1e-7 and V[b,0]<1e-7 and len(on[j])==1: c=mid[km.query(p)[1]]
            else: g=N[a]+N[b]; g/=max(np.linalg.norm(g),1e-9); c=ka.query(np.r_[p,g*.03])[1]
            if c in seen: continue
            seen.add(int(c)); used[on[j]]=True
            for q in on[j]:
                r=f[q].copy(); s=r.copy(); r[r==a]=c; s[s==b]=c; f[q]=r; new.append(s)
        if not new: break
        f=np.r_[f,np.array(new)]
    print('긴 모서리 나누기: 면 %d -> %d'%(n0,len(f))); return f
def righted(V,F,N):
    """접힌 조각 위에 있던 점은 법선이 엉뚱하거나 없다: 둘레의 면과 너무 다르면 면의 것으로"""
    P=V[F]; g=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); s=np.zeros_like(V)
    for k in range(3): np.add.at(s,F[:,k],g)
    s[V[:,0]<1e-7,0]=0; s/=np.maximum(np.linalg.norm(s,axis=1,keepdims=True),1e-15); c=(s*N).sum(1); bad=c<.40; N=N.copy(); N[bad]=s[bad]; print('바로잡은 법선',bad.sum()); return N
def build(nh=5800,ny=1500,nm=1900,nc=800,ne=900,ng=4000,nf=2000,nb=5200,log=True):
    t=time.time(); C=load(); V,F,N,Wt,hd,cav=[C[k] for k in('V','F','N','Wt','hd','cav')]; Q=Wt.copy()
    for k,p in (('sho_l','hum_l'),('elb_l','fore_l'),('wri_l','hand_l'),('hip_l','thigh_l'),('kne_l','shank_l'),('ank_l','foot_l'),('f3a_l','f1a_l'),('f3b_l','f1b_l'),('f4a_l','f2a_l'),('f4b_l','f2b_l'),('lidu_l','f1a_l'),('lidl_l','f2a_l'),('lipd','pelvis'),('lip_l','foot_l'),('t2_l','f1b_l'),('brow_l','lipu'),('belly','jaw')): Q[:,IX[p]]+=Q[:,IX[k]]; Q[:,IX[k]]=0      # (함께 지킬 값은 한 번에 32개까지: 멀리 떨어진 뼈끼리 한 칸을 쓴다)
    use=[i for i in range(BN.NB) if Q[:,i].max()>.05]; at=np.c_[N,Q[:,use]]; aw=np.r_[np.full(3,.020),np.full(len(use),.012)]; assert at.shape[1]<=32,at.shape
    x,y,z=V.T; er=(np.linalg.norm((V-np.array(B.EAR['c']))@B.EARM/[.040,.053,.030],axis=1)<1)&(x>.150); Lb=np.linalg.norm(V-B.eye_c(),axis=1); Ey=(Lb<B.EYE['r']+.0145)&(z>B.eye_c()[2]-.006)&(hd>.5); H=(hd>.35)&~er&(z>.90)&(y<1.475)&~Ey; h=y-B.lipy(x,z); Mo=H&~cav&(np.abs(h)<.013)&(z>B.ZC-.02); Hn=(y<.235)&(z>.6); Ft=(y<.135)&(z<0); f=F; r=[]
    for nm_,Kp,n in (('입안',cav,nc),('귀',er,ne),('입',Mo,nm),('눈',Ey,ny),('머리',H&~Mo&~cav,nh),('손',Hn,ng),('발',Ft,nf),('몸',~H&~er&~Hn&~Ft&~cav&~Ey,nb)):
        lock=~Kp; other=(~Kp[f].any(1)).sum(); g,e=simp(V,f,n+other,.02,lock=lock,at=at,aw=aw); r.append((nm_,int(Kp[g].any(1).sum()),round(e*1e3,3))); f=g
    # 나눈 자리에 남은 촘촘한 띠를 한 번 더
    bd=((np.abs(hd-.35)<.33)&(z>.86))|((hd>.35)&((np.abs(z-.90)<.03)|(np.abs(y-1.475)<.03))&(y<1.50)&(z>.87))|((np.abs(y-.235)<.04)&(z>.6))|((np.abs(y-.135)<.035)&(z<0))|((np.linalg.norm(V-np.array(B.EAR['c']),axis=1)<.062)&~er)|((np.abs(Lb-B.EYE['r']-.0145)<.006)&(z>B.eye_c()[2]-.012)&(hd>.5))|(H&(np.abs(np.abs(h)-.013)<.009)&(z>B.ZC-.04)); g,e=simp(V,f,int(.40*bd[f].any(1).sum())+(~bd[f].any(1)).sum(),.02,lock=~bd,at=at,aw=aw); r.append(('경계',len(g),round(e*1e3,3))); f=g
    if log: print(r,'면',len(f),'%.1fs'%(time.time()-t))
    f=split(f,V,N); f=f[~(Lb[f]<B.EYE['r']-.0040).all(1)]      # (눈알 속에 묻힌 바닥은 버린다)
    ar=np.linalg.norm(np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]),axis=1); lg=np.linalg.norm(V[f]-V[np.roll(f,1,1)],axis=2).max(1); bad=ar<lg*lg*2e-3; f=f[~bad]; k=np.sort(f,1); _,i,c=np.unique(k,axis=0,return_inverse=True,return_counts=True); dbl=c[i.ravel()]>1; f=f[~dbl]
    if log: print('버린 가는 면',bad.sum(),'지운 두 겹',dbl.sum())
    f,u,v,n,w=compact(f,V,N,Wt); f,o=sheets(f,v)
    A=coo_matrix((np.ones(len(f)*2),(np.r_[f[:,0],f[:,1]],np.r_[f[:,1],f[:,2]])),(len(o),len(o))); l=connected_components(A,directed=False)[1]; c=np.bincount(l[f[:,0]],minlength=l.max()+1); k=c[l[f[:,0]]]>60      # (줄이다가 떨어져 나온 티끌: 이음매 없이 닫힌 덩어리라 펼 수도 없다)
    if log and (len(o)>len(v) or not k.all()): print('가른 점',len(o)-len(v),'버린 티끌의 면',int((~k).sum()))
    f=f[k]; q,i=np.unique(f,return_inverse=True); o=o[q]; f=i.reshape(-1,3); return v[o],f,righted(v[o],f,n[o]),w[o],u[o]
if __name__=='__main__':
    import cv2; v,f,n,w,u=build(); np.savez(W+'near.npz',V=v,F=f,N=n,W=w,U=u,cav=load()['cav'][u]); print('점',len(v),'가운데',(v[:,0]<1e-7).sum()); e=np.linalg.norm(v[f]-v[np.roll(f,1,1)],axis=2); print('모서리 cm: 가운데값 %.2f, 95%% %.2f, 최대 %.2f'%tuple(np.percentile(e,[50,95,100])*100))
    from pose import mirror; vv,ff,_=mirror(v,f,w); nn=np.r_[n,n*[-1,1,1]]
    def wire(eye,tg,fov,W_=760,H=760):
        im=rast.view3(vv,ff,eye,tgt=tg,fov=fov,w=W_,h=H,N=nn); P,_=rast.look(vv,eye,tg,fov,W_*2,H*2); tid,zb,bc=rast.raster(P,ff,W_*2,H*2); o=cv2.resize(im,(W_*2,H*2)); cv2.polylines(o,[(P[ff[t],:2]*8).astype(np.int32) for t in np.unique(tid[tid>=0])],True,(60,40,20),1,cv2.LINE_AA,3); return cv2.resize(o,(W_,H),interpolation=cv2.INTER_AREA)
    a=[wire((5.2,1.2,2.9),(0,.80,.25),24),wire((1.3,1.45,3.6),(.02,1.30,1.0),11),wire((1.0,.6,3.2),(.47,.12,.95),8)]; cv2.imwrite(O+'wire.jpg',np.hstack(a),[1,88])
