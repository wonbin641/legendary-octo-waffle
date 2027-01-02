"""메시를 다루는 공용 셈: 삼각형 줄이기(meshoptimizer), 쓰는 점만 남기기, 겉면 위의 퍼짐(코탄젠트 라플라스), 값 옮기기, 겹친 겉면 가르기, 긴 모서리 나누기"""
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sl, ctypes as ct, rast
from scipy.spatial import cKDTree
from meshoptimizer._loader import lib as _L
_L.meshopt_simplifyWithAttributes.restype=ct.c_size_t
_L.meshopt_simplifyWithAttributes.argtypes=[ct.POINTER(ct.c_uint),ct.POINTER(ct.c_uint),ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.POINTER(ct.c_float),ct.c_size_t,ct.POINTER(ct.c_ubyte),ct.c_size_t,ct.c_float,ct.c_uint,ct.POINTER(ct.c_float)]
def simp(V,F,n,err=.02,lock=None,at=None,aw=None,opt=0):
    """n: 남길 삼각형 수, err: 허용 어긋남(크기에 대한 비율), at/aw: 함께 지킬 값과 무게"""
    fp=lambda a: a.ctypes.data_as(ct.POINTER(ct.c_float)); ip=lambda a: a.ctypes.data_as(ct.POINTER(ct.c_uint)); I=np.ascontiguousarray(F,np.uint32).ravel().copy(); d=np.zeros(len(I),np.uint32); V=np.ascontiguousarray(V,np.float32).copy(); e=ct.c_float(0)
    at=np.zeros((len(V),1),np.float32) if at is None else np.ascontiguousarray(at,np.float32).copy(); aw=np.zeros(at.shape[1],np.float32) if aw is None else np.ascontiguousarray(aw,np.float32).copy(); lk=None if lock is None else np.ascontiguousarray(lock,np.uint8).copy()
    k=_L.meshopt_simplifyWithAttributes(ip(d),ip(I),len(I),fp(V),len(V),12,fp(at),4*at.shape[1],fp(aw),at.shape[1],None if lk is None else lk.ctypes.data_as(ct.POINTER(ct.c_ubyte)),int(n)*3,float(err),int(opt),ct.byref(e)); return d[:k].reshape(-1,3).astype(np.int64),float(e.value)
def compact(F,*A): u=np.unique(F); r=-np.ones(F.max()+1,int); r[u]=np.arange(len(u)); return (r[F],u)+tuple(a[u] for a in A)
def seg(V,a,b,ra,rb):
    """뼈 토막에서의 거리 / 반지름"""
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((V-a)@d)/(d@d),0,1); return np.linalg.norm(V-a-t[:,None]*d,axis=1)/(ra+(rb-ra)*t)
def path(V,J):
    """마디들을 이은 꺾은선을 따라 잰 자리(첫 마디 0, 끝을 지나서도)와 선까지의 거리"""
    J=np.array(J,float); d=np.diff(J,axis=0); L=np.linalg.norm(d,axis=1); c=np.r_[0,np.cumsum(L)]; b=np.full(len(V),1e9); s=np.zeros(len(V))
    for i in range(len(d)):
        t=((V-J[i])@d[i])/L[i]**2; q=np.clip(t,-9 if i==0 else 0,9 if i==len(d)-1 else 1); e=np.linalg.norm(V-J[i]-q[:,None]*d[i],axis=1); m=e<b; b[m]=e[m]; s[m]=c[i]+q[m]*L[i]
    return s,b
def cotan(V,F):
    n=len(V); I=[];J=[];Q=[]; A=np.zeros(n)
    for a,b,c in ((0,1,2),(1,2,0),(2,0,1)): e1=V[F[:,b]]-V[F[:,a]]; e2=V[F[:,c]]-V[F[:,a]]; cr=np.linalg.norm(np.cross(e1,e2),axis=1); w=np.clip((e1*e2).sum(1)/np.maximum(cr,1e-12),-1.0,4.0)*.5; I+=[F[:,b],F[:,c]]; J+=[F[:,c],F[:,b]]; Q+=[w,w]; A+=np.bincount(F[:,a],cr/6,n)
    L=sp.coo_matrix((np.concatenate(Q),(np.concatenate(I),np.concatenate(J))),(n,n)).tocsr(); L.data=np.maximum(L.data,1e-4); return L,np.maximum(A,1e-12)
def smooth(V,F,T,wd):
    """겉면 위에서 폭 wd(m)만큼 번지게 하고 합이 1이 되게"""
    L,A=cotan(V,F); C=L.tocoo(); k=C.data*(np.minimum(wd[C.row],wd[C.col])**2); G=sp.coo_matrix((k,(C.row,C.col)),C.shape).tocsr(); G=sp.diags(np.asarray(G.sum(1)).ravel())-G; S=sl.splu((sp.diags(A)+.5*G).tocsc()); X=T
    for _ in range(2): X=S.solve(A[:,None]*X)
    X=np.maximum(X,0); return X/X.sum(1,keepdims=True)
def transfer(V,N,mv,mf,mW,k=5):
    mN=rast.normals(mv,mf); a=cKDTree(np.c_[mv,mN*.05]); d,i=a.query(np.c_[V,N*.05],k=k,workers=4); w=1/(d**2+1e-8); w/=w.sum(1,keepdims=True); return (mW[i]*w[...,None]).sum(1)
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
def cutline(f,V,N,g,ok,snap=.20,tree={}):
    """값 g가 0인 줄을 따라 면을 가른다(솔기가 톱니처럼 들쭉날쭉하지 않게). f: 고운 겉면의 점 번호로 적은 면, g: 점 번호 -> 값, ok(가운데 점, 법선): 가를 곳.
       새 점은 고운 겉면의 가장 가까운 점이고, 줄에 아주 가까운 점은 그 점을 줄 위에 있는 것으로 친다"""
    if 'V' not in tree or tree['V'] is not V: mid=np.where(V[:,0]<1e-7)[0]; tree.update(V=V,ka=cKDTree(np.c_[V,N*.03]),km=cKDTree(V[mid]),mid=mid)
    ka,km,mid=tree['ka'],tree['km'],tree['mid']; u=np.unique(f); G=np.zeros(len(V)); G[u]=g(u); n=np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-15); q=ok(V[f].mean(1),n); E=np.r_[f[q][:,[0,1]],f[q][:,[1,2]],f[q][:,[2,0]]]
    for a,b in ((0,1),(1,0)): i=E[:,a]; c=G[E[:,a]]*G[E[:,b]]<0; near=np.abs(G[i])<snap*np.abs(G[i]-G[E[:,b]]); G[i[c&near]]=0
    E=np.unique(np.sort(E,1),axis=0); E=E[G[E[:,0]]*G[E[:,1]]<0]; used=set(u.tolist()); new={}; open_=V[E[:,0],0]<1e-7; open_&=V[E[:,1],0]<1e-7
    for (a,b),o in zip(E,open_):
        t=G[a]/(G[a]-G[b]); p=V[a]+(V[b]-V[a])*t; m=N[a]*(1-t)+N[b]*t; m/=max(np.linalg.norm(m),1e-9); c=int(mid[km.query(p)[1]]) if o else int(ka.query(np.r_[p,m*.03])[1])
        if c in used: continue
        used.add(c); new[(int(a),int(b))]=c
    out=[]
    for t in f:
        k=[new.get((min(t[i],t[(i+1)%3]),max(t[i],t[(i+1)%3]))) for i in range(3)]; c=sum(e is not None for e in k)
        if c==0: out.append(t); continue
        if c==1: i=[j for j in range(3) if k[j] is not None][0]; a,b,d=t[i],t[(i+1)%3],t[(i+2)%3]; out+=[(a,k[i],d),(k[i],b,d)]; continue
        if c==2:                                        # a-b와 b-d가 갈라졌다
            i=[j for j in range(3) if k[j] is not None and k[(j+1)%3] is not None][0]; a,b,d=t[i],t[(i+1)%3],t[(i+2)%3]; p,r=k[i],k[(i+1)%3]; out.append((p,b,r)); out+=[(a,p,d),(p,r,d)] if np.linalg.norm(V[p]-V[d])<np.linalg.norm(V[a]-V[r]) else [(a,p,r),(a,r,d)]; continue
        a,b,d=t; out+=[(a,k[0],k[2]),(k[0],b,k[1]),(k[2],k[1],d),(k[0],k[1],k[2])]
    return np.array(out),len(new)
