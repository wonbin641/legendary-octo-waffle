"""짧은 털이 눕는 방향과, 그 방향을 따라 편 두 번째 자리(UV2, 미터). 게임은 이 자리에 끝없이 이어지는 잔털 무늬를 깔고,
   털 한 올의 색을 그 올이 난 자리(뿌리)의 가죽 색에서 가져온다: 얼룩의 가장자리가 진짜 털끝처럼 들쭉날쭉해진다.
   python flow.py 는 방향을 줄로 그려 본다."""
from place import W, O
import numpy as np, bones as BN, body as B, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.sparse.csgraph import connected_components as cc
from geo import path, cotan
IX=BN.IX; ss=B.ss; nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12)
def way(V,N,Wt):
    """눕는 방향(뿌리에서 끝 쪽). 얼굴은 코에서 뒤로, 목은 아래로, 몸은 뒤와 아래로, 다리는 아래로, 귀와 뿔은 끝으로"""
    x,y,z=V.T; S=lambda *q: np.clip(Wt[:,[IX[k] for k in q]].sum(1),0,1)[:,None]; n=len(V); mix=lambda a,b,k: a*(1-k)+b*k; c3=lambda *q: np.tile(np.array(q,float),(n,1))
    side=nz(c3(.0,-.55,-.85)); d=mix(side,nz(c3(0,-.10,-1)),ss(N[:,1],.35,.85)[:,None]); d=mix(d,nz(c3(0,-.05,-1)),ss(-N[:,1],.40,.85)[:,None]); d=mix(d,nz(c3(.10,-1,-.10)),(ss(z,.45,.78)*ss(N[:,2],.05,.5))[:,None]); d=mix(d,nz(c3(0,-.95,-.45)),S('scap_l','hum_l')*.85); d=mix(d,nz(c3(0,-.95,-.35)),S('thigh_l')*ss(-y,-2.5,-2.1)[:,None])
    J=np.array([(0,2.72,.38)]+[BN.REST[IX['neck%d'%i]] for i in range(1,8)]+[BN.REST[IX['head']]]); s,_=path(V*[0,1,1],J); at=np.r_[0,np.cumsum(np.linalg.norm(np.diff(J,axis=0),axis=1))]; t=-nz(np.gradient(J,axis=0)); nk=np.stack([np.interp(s,at,t[:,k]) for k in range(3)],1); d=mix(d,nz(nk),S(*['neck%d'%i for i in range(2,8)])); d=mix(d,nz(nk*.6+d*.4),S('neck1')*(1-S(*['neck%d'%i for i in range(2,8)])))
    d=mix(d,c3(0,-1,-.12),S('elb_l','fore_l','car_l','can_l','past_l','hoof_l','stif_l','shank_l','hock_l','meta_l','hpast_l','hhoof_l')); TJ=np.array([BN.REST[IX['tail%d'%i]] for i in range(1,9)]); s,_=path(V*[0,1,1],TJ); at=np.r_[0,np.cumsum(np.linalg.norm(np.diff(TJ,axis=0),axis=1))]; t=nz(np.gradient(TJ,axis=0)); d=mix(d,np.stack([np.interp(s,at,t[:,k]) for k in range(3)],1),S(*['tail%d'%i for i in range(1,9)]))
    nose=np.array([0,4.255,2.36]); hd=S('head','jaw','lipu','lipd','lidu_l','lidl_l'); f=nz((V-nose)*[.8,1,1]); f=mix(f,nz(f+c3(0,.5,0)),(ss(y,4.56,4.66)*ss(z,1.70,1.85))[:,None]); d=mix(d,f,hd); hn=(B.HORN(V)<.03)*ss(y,4.66,4.76); d=mix(d,c3(0,1,-.22),hn[:,None]); d=mix(d,np.tile(B._earax()[1],(n,1)),S('ear_l')); d=d-N*(d*N).sum(1,keepdims=True); return nz(d)
def smoothed(V,F,N,d,it=25):
    """이웃끼리 고르게(같은 자리에 겹친 솔기의 점은 하나로 본다)"""
    u,inv=np.unique(np.round(V*1e5).astype(np.int64),axis=0,return_inverse=True); inv=inv.ravel(); m=len(u); f=inv[F]; A=sp.coo_matrix((np.ones(len(f)*6),(np.r_[f[:,0],f[:,1],f[:,2],f[:,1],f[:,2],f[:,0]],np.r_[f[:,1],f[:,2],f[:,0],f[:,0],f[:,1],f[:,2]])),(m,m)).tocsr(); A.data[:]=1; A=sp.diags(1/np.maximum(np.asarray(A.sum(1)).ravel(),1))@A; av=lambda q: np.stack([np.bincount(inv,q[:,k],m) for k in range(3)],1); n=nz(av(N)); q=nz(av(d))
    for _ in range(it): q=q*.4+(A@q)*.6; q=nz(q-n*(q*n).sum(1,keepdims=True))
    q=q[inv]; return nz(q-N*(q*N).sum(1,keepdims=True))
def chart(V,F,N,d):
    """펼친 조각마다, 세로(v)가 털의 방향을 따라 자라는 자리(미터). F: 솔기에서 나눈 점들의 면"""
    n=len(V); P=V[F]; e1,e2=P[:,1]-P[:,0],P[:,2]-P[:,0]; g=np.cross(e1,e2); A2=np.linalg.norm(g,axis=1); g/=np.maximum(A2,1e-15)[:,None]; fd=d[F].mean(1); fd=nz(fd-g*(fd*g).sum(1,keepdims=True)); fu=np.cross(fd,g); w=A2/2; rows=[];cols=[];vals=[]; Gr=[]
    for k in range(3): a,b=P[:,(k+1)%3],P[:,(k+2)%3]; Gr.append(np.cross(g,b-a)/np.maximum(A2,1e-15)[:,None])
    for i in range(3):
        for j in range(3): rows.append(F[:,i]); cols.append(F[:,j]); vals.append((Gr[i]*Gr[j]).sum(1)*w)
    K=sp.coo_matrix((np.concatenate(vals),(np.concatenate(rows),np.concatenate(cols))),(n,n)).tocsr(); K=K+sp.identity(n)*1e-9; lu=sl.splu(K.tocsc()); o=[]
    for t in (fu,fd): o.append(lu.solve(sum(np.bincount(F[:,i],(Gr[i]*t).sum(1)*w,n) for i in range(3))))
    S=np.stack(o,1); _,l=cc(sp.coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),(n,n)),directed=False); r=np.random.RandomState(4).rand(l.max()+1,2)*3; mn=np.full((l.max()+1,2),1e9); np.minimum.at(mn,l,S); S=S-mn[l]+r[l]
    gv=sum(Gr[i]*S[F[:,i],1:2] for i in range(3)); gu=sum(Gr[i]*S[F[:,i],:1] for i in range(3)); q=np.linalg.norm(gv,axis=1); c=(gv*fd).sum(1)/np.maximum(q,1e-9); o=np.argsort(q); cw=np.cumsum(w[o]); f=lambda p:q[o][min(np.searchsorted(cw,p*cw[-1]),len(o)-1)]; print('털의 자리: 길이의 비 5%% %.2f 가운데 %.2f 95%% %.2f, 방향이 15도 안에 드는 넓이 %.3f'%(f(.05),f(.5),f(.95),w[c>.966].sum()/w.sum())); return S
