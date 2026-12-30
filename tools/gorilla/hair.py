"""긴 털: 살갗에서 결을 따라 일어선 휜 털 묶음(카드). 색은 묶음이 난 자리의 가죽 그림에서 그대로 가져오고(뿌리의 UV를 겉면을 따라 이어 간다), 모양은 그려 둔 털 무늬(strands)로 오려 낸다.
   길이는 fur.py, 결은 부위마다의 큰 흐름에 옆 사진의 무늬 방향을 섞는다. 좌우는 서로 다르다. 세 단계(가까이·중간·멀리)는 뒤로 갈수록 적고 넓다."""
from place import W, O, U
import numpy as np, cv2, sys, time, rast, bones as BN, body as B, weights as WT, fur as FU, views as VW, parts as PT, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree; from unfold import MO,EO,EI,HAP,FOB
from final import SWAP
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=PT.nz
# ---- 털 무늬: 여덟 묶음(앞 넷은 빽빽하고 뒤 넷은 성기다). 빨강 = 덮은 정도, 초록 = 밝기
NS=8
def strands(w=128,h=512,seed=11,up=3):
    """젖은 붓처럼 가닥가닥 뭉친 거친 털: 뿌리는 꽉 차고 끝으로 갈수록 갈라져 뾰족해진다. 가닥 안에는 가는 털의 밝고 어두운 줄"""
    rs=np.random.RandomState(seed); A=np.zeros((h,w*NS),np.float32); L=np.zeros((h,w*NS),np.float32); W_,H_=w*up,h*up; Y=(np.arange(H_)+.5)/H_; Xg=(np.arange(W_)+.5)/W_
    from scipy.ndimage import gaussian_filter1d as g1, distance_transform_edt as edt
    for k in range(NS):
        a=np.zeros((H_,W_),np.float32); l=np.full((H_,W_),.5,np.float32); dense=k<4; n=14 if dense else 8; cs=(np.arange(n)+.5)/n*(.82 if dense else .70)+(.09 if dense else .15); lk=[]
        for i in rs.permutation(n): c=cs[i]+rs.randn()*.016; lk.append((c,rs.uniform(.62,1.0) if dense else rs.uniform(.50,.99),rs.uniform(.044,.080) if dense else rs.uniform(.024,.050),rs.randn()*.055+(c-.5)*rs.uniform(-.25,.40),rs.uniform(1.2,2.4),rs.uniform(0,6.28),rs.uniform(3,8),rs.uniform(1.0,1.7) if dense else rs.uniform(.75,1.2),float(np.clip(.5+.06*rs.randn(),.34,.68))))
        for i in range(26 if dense else 26): c=rs.uniform(.05,.95); lk.append((c,rs.uniform(.60,1.0),rs.uniform(.0045,.0105),rs.randn()*.12+(c-.5)*rs.uniform(-.2,.6),rs.uniform(1.2,2.6),rs.uniform(0,6.28),rs.uniform(3,9),3.0,float(np.clip(.58+.10*rs.randn(),.3,.9))))      # 삐져나온 털
        for c,tip,w0,bend,pw,ph,fr,p,g in lk:
            t=Y/tip; x=c+bend*Y**pw+.013*np.sin(ph+fr*Y)*Y; hw=w0*np.maximum(1-np.clip(t,0,1)**p,0); d=(Xg[None]-x[:,None])/np.maximum(hw[:,None],1e-5); q=np.clip((1-np.abs(d))*hw[:,None]*W_/1.6,0,1)*(t<1)[:,None]; m=max(int(w0*W_/1.6),3); st=g1(rs.randn(m),.5); st=st/(np.abs(st).max()+1e-6); s_=np.interp((d*.5+.5).clip(0,1),np.linspace(0,1,m),st); v=np.clip(g+.44*s_-.12*np.clip(np.abs(d),0,1)**3,0,1); l=l*(1-q)+v*q; a=np.maximum(a,q)
        A[:,k*w:(k+1)*w]=cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA); L[:,k*w:(k+1)*w]=cv2.resize(l*a,(w,h),interpolation=cv2.INTER_AREA)
    M=A>.10; L=np.where(M,L/np.maximum(A,.05),0); i=edt(~M,return_distances=False,return_indices=True); L=np.clip(L[i[0],i[1]],0,1); return np.stack([np.zeros_like(A),L,A],-1)      # (OpenCV는 BGR: 빨강이 A)
# ---- 결
def rough(P,N,Wt):
    """부위마다의 큰 흐름(살갗에 붙이기 전)"""
    p={k:np.clip(v,0,1)[:,None] for k,v in FU.parts_of(Wt).items()}; x,y,z=np.abs(P[:,0]),P[:,1],P[:,2]; v=lambda a,b,c: np.stack([np.broadcast_to(np.asarray(q,float),x.shape) for q in (a,b,c)],1)
    up=ss(N[:,1],.1,.8)[:,None]; dn=ss(-N[:,1],.1,.8)[:,None]; bk=ss(-N[:,2],.2,.8)[:,None]; d=v(.05,-.75,-.75); d=d+(v(.9*x,-.1,-1)-d)*up; d=d+(v(-.35*ss(x,0,.2),-.2,-1)-d)*dn; be=(ss(-N[:,1],-.30,.35)*ss(z,.02,.20)*(1-ss(y,.72,.80)))[:,None]*(1-np.clip(p['up']+p['fore']+p['thigh'],0,1)); d=d+(v(-.95*ss(x,.01,.17),-1,-.10)-d)*be; d=d+(v(.15,-1,-.25)-d)*bk
    sh=np.clip(p['scap']+.6*ss(z,.30,.50)[:,None]*(1-p['head']),0,1); d=d+(v(.75*ss(x,.02,.20),-.60,-.55)-d)*sh*(1-dn)*(1-be); d=d+(v(.30,-.90,-.32)-d)*p['up']; d=d+(v(.22,-.90,-.16)-d)*p['fore']; d=d+(v(0,-1,.12)-d)*np.clip(p['hand']+p['fing'],0,1)
    d=d+(v(.10,-1,-.30)-d)*p['thigh']; d=d+(v(.02,-1,-.18)-d)*p['shank']; d=d+(v(.44,-.3,.9)-d)*np.clip(p['foot']+p['toes'],0,1); d=d+(v(.35*ss(x,.02,.15),-.60,-.80)-d)*p['neck']; c=P-np.array([0,1.315,1.13]); c[:,0]=np.abs(P[:,0])*1.25; c=nz(c); c[:,2]-=.30; c=c+(v(0,-1,-.45)-c)*ss(-y,-1.13,-1.07)[:,None]; d=d+(c-d)*p['head']; return d
def tensor(im,s0=1.2,s1=8.0):
    g=cv2.GaussianBlur(cv2.cvtColor(im,cv2.COLOR_BGR2GRAY).astype(np.float32),(0,0),s0); g=np.log(g+6); x=cv2.Sobel(g,cv2.CV_32F,1,0); y=cv2.Sobel(g,cv2.CV_32F,0,1); b=lambda a: cv2.GaussianBlur(a,(0,0),s1); a,c,d=b(x*x),b(y*y),b(x*y); th=.5*np.arctan2(2*d,a-c)+np.pi/2; return np.dstack([np.cos(th),np.sin(th),np.sqrt((a-c)**2+4*d*d)/(a+c+1e-5)]).astype(np.float32)
AX=dict(side=((0,0,-1),(0,-1,0)),front=((1,0,0),(0,-1,0)),rear=((-1,0,0),(0,-1,0)),above=((0,0,-1),(1,0,0)))      # 사진의 오른쪽·아래가 모델의 어느 쪽인지
def flow(V,F,N,Wt):
    t=lambda d: nz(d-N*(d*N).sum(1,keepdims=True)); base=t(rough(V,N,Wt)); m=VW.member(Wt); o=base*.55; 
    for nm in('side','above','rear','front'):
        v=VW.View(nm,V,F,Wt); uv,dd=v.uv(V,m); s=v.see(uv,dd,.022)*np.clip(N@VW.FACE[nm],0,1)**2; ok=rast.samp((cv2.erode(v.mask.astype(np.uint8),np.ones((15,15),np.uint8))).astype(np.float32),uv)[:,0]; q=rast.samp(tensor(v.im),uv); r,d=[np.array(a,float) for a in AX[nm]]; g=t(q[:,:1]*r+q[:,1:2]*d); a=(g*base).sum(1); g=g*np.sign(a)[:,None]; o=o+g*(s*ok*ss(np.abs(a),.25,.60)*ss(q[:,2],.25,.55)*(1.0 if nm!='above' else .6))[:,None]
    L,A=WT.cotan(V,F); C=L.tocoo(); G=sp.coo_matrix((-np.abs(C.data)*(C.row!=C.col),(C.row,C.col)),C.shape).tocsr(); G=sp.diags(-np.asarray(G.sum(1)).ravel())+G; S=sl.splu((sp.diags(A)+G*.016**2).tocsc()); o=np.stack([S.solve(A*o[:,c]) for c in range(3)],1); return t(o)
class Skin:
    """털이 나는 겉면: 가까이 메시의 면(가죽 그림의 UV와 뼈의 몫이 여기 있다)"""
    def __init__(o):
        d=np.load(W+'near_uv.npz'); o.V,o.F,o.N,o.W,o.L,o.uv=[d[k].astype(float) if k not in('F','L') else d[k] for k in ('V','F','N','W','L','uv')]; m=np.load(W+'mid.npz'); o.mv,o.mf,o.mw=m['V'].astype(float),m['F'],m['W'].astype(float); o.mn=rast.normals(o.mv,o.mf); o.d=flow(o.mv,o.mf,o.mn,o.mw); o.len=FU.length(o.mv,o.mn,o.mw); o.bare=FU.bare(o.mv,o.mn,o.mw); o.t=cKDTree(o.mv); p=o.V[o.F]; e1,e2=p[:,1]-p[:,0],p[:,2]-p[:,0]; n=np.cross(e1,e2); o.ar=np.linalg.norm(n,axis=1)/2; n=nz(n); d1,d2=o.uv[:,1]-o.uv[:,0],o.uv[:,2]-o.uv[:,0]; M=np.stack([e1,e2,n],2); I=np.linalg.pinv(M); o.J=np.einsum('nj,nk->njk',d1,I[:,0])+np.einsum('nj,nk->njk',d2,I[:,1])      # 겉면의 움직임(m) -> UV
        o.zone=FU.parts_of(o.mw); lip=np.linalg.norm((o.mv-np.array([.0,B.lipy(np.zeros(1),np.full(1,1.1))[0],1.08]))*[.6,1.6,.6],axis=1); o.len=o.len*ss(lip,.040,.075)
    def at(o,P,k=4):
        d,i=o.t.query(P,k=k,workers=4); w=1/(d**2+1e-7); w/=w.sum(1,keepdims=True); g=lambda a: (a[i]*(w[...,None] if a.ndim>1 else w)).sum(1); return nz(g(o.mn)),nz(g(o.d)),g(o.len),g(o.bare),{k_:np.clip(g(v),0,1) for k_,v in o.zone.items()}
def scatter(S,rng,dens,even=.60):
    """면마다의 빽빽함(장/m2)에 맞춰 고르게 뿌린 뿌리: 가까운 이웃이 있는 점은 버린다"""
    c=S.V[S.F].mean(1); a=S.ar*dens; k=int(a.sum()*4); f=rng.choice(len(a),k,p=a/a.sum()); r=rng.rand(k,2); q=np.sqrt(r[:,:1]); b=np.c_[1-q,q*(1-r[:,1:]),q*r[:,1:]]; P=(S.V[S.F[f]]*b[...,None]).sum(1); rad=even/np.sqrt(dens[f]); t=cKDTree(P); keep=np.ones(k,bool)
    for i in range(k):
        if keep[i]:
            for j in t.query_ball_point(P[i],rad[i]):
                if j>i: keep[j]=False
    return f[keep],b[keep],P[keep]
class Cards:
    def __init__(o): o.V=[];o.N=[];o.U=[];o.S=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,X,NN,Sd,w,Uv,kd,Wt,tone,t,stiff):
        c,m=X.shape[:2]; V=np.stack([X-Sd*w[...,None],X+Sd*w[...,None]],2); o.V.append(V.reshape(-1,3)); o.N.append(np.repeat(NN[:,:,None],2,2).reshape(-1,3)); o.U.append(Uv.reshape(-1,2)); e=np.array([.03,.97]); o.S.append(np.stack([np.broadcast_to((kd[:,None,None]+e[None,None,:])/NS,(c,m,2)),np.broadcast_to(1-t[...,None],(c,m,2))],-1).reshape(-1,2)); o.W.append(np.repeat(Wt[:,None],m*2,1).reshape(-1,NB)); q=np.zeros((c,m,2,4)); q[...,0]=tone[:,None,None]; q[...,1]=np.clip(t,0,1)[...,None]; q[...,2]=stiff[:,None,None]*t[...,None]; q[...,3]=1; o.M.append(q.reshape(-1,4))
        i=np.arange(c*m*2).reshape(c,m,2)+o.n; a,b,d,e_=i[:,:-1,0],i[:,:-1,1],i[:,1:,1],i[:,1:,0]; o.F.append(np.r_[np.stack([a,b,d],-1).reshape(-1,3),np.stack([a,d,e_],-1).reshape(-1,3)]); o.n+=c*m*2
    def done(o): return dict(V=np.concatenate(o.V),N=nz(np.concatenate(o.N)),U=np.concatenate(o.U),S=np.concatenate(o.S),W=np.concatenate(o.W),M=np.concatenate(o.M)),np.concatenate(o.F)
def grow(C,S,rng,side,lv):
    """한쪽 몸의 털. side: 1 왼쪽, -1 오른쪽(거울)"""
    c=S.V[S.F].mean(1); n0,d0,L0,b0,z0=S.at(c); k_n,k_w,seg=((.90,1.0,3),(.145,2.3,2),(.045,4.0,1))[lv]; Lc=np.maximum(L0,.024*(1-b0)); arm=np.clip(z0['up']+z0['fore'],0,1); w0=.0100+.0050*arm-.0030*z0['head']; lay=1.35+.95*arm+.95*z0['head']+.5*z0['neck']; dens=lay/(Lc*2*w0+1e-6)*ss(L0,.005,.011)*(~np.isin(S.L,(MO,EO,EI,HAP,FOB)))*k_n; dens=np.minimum(dens,6500*k_n)
    f,b,P=scatter(S,rng,dens); N,D,L,ba,z=S.at(P); n=len(P); arm=np.clip(z['up']+z['fore'],0,1); hd=z['head']; cr=hd*ss(P[:,1],1.44,1.57); belly=ss(-N[:,1],.35,.75)*(1-arm)*(1-hd); Ln=np.maximum(L,.022)*rng.uniform(.72,1.22,n); hang=np.exp(-(P[:,0]/.085)**2)*ss(-N[:,1],.10,.55)*ss(P[:,2],.02,.14)*(1-ss(P[:,2],.50,.60))*(1-arm); leg=np.clip(z['thigh']+z['shank'],0,1); fo=np.clip(z['fore'],0,1); lift=np.radians(17+10*ss(L,.018,.030)+12*arm+8*fo+14*hd+24*cr+8*z['neck']+14*belly+34*hang+6*leg+(7+4*fo)*rng.randn(n)); lift=np.clip(lift,np.radians(7),np.radians(70)); lift=np.where(L<.02,np.minimum(lift,np.arcsin(np.clip(L/Ln*.75,0,1))),lift)
    yaw=np.radians(15+5*arm)*rng.randn(n); Bn=np.cross(N,D); D=D*np.cos(yaw)[:,None]+Bn*np.sin(yaw)[:,None]; t0=nz(D*np.cos(lift)[:,None]+N*np.sin(lift)[:,None]); sag=(.18+.42*arm+.25*belly+.9*hang-.10*cr)*rng.uniform(.5,1.4,n); m=seg+1; t=np.broadcast_to(np.linspace(0,1,m),(n,m)); X=[P-N*.0022]; T=[t0]; g=np.array([0,-1.0,0])
    for i in range(1,m): a=nz(t0+g*(sag*(i-.5)/seg*1.5)[:,None]); h=((X[-1]-P)*N).sum(1)+(a*N).sum(1)*Ln/seg; a=nz(a+N*np.maximum(.0025-h,0)[:,None]/(Ln/seg)[:,None]*1.2); X.append(X[-1]+a*(Ln/seg)[:,None]); T.append(a)
    X=np.stack(X,1); T=np.stack(T,1); Sd=nz(np.cross(N[:,None],T)); r=(.30+.20*arm)*rng.randn(n); Up=nz(np.cross(T,Sd)); Sd=nz(Sd*np.cos(r)[:,None,None]+Up*np.sin(r)[:,None,None]); w=(.0100+.0050*arm-.0030*hd)*k_w*rng.uniform(.75,1.25,n); w=w[:,None]*(.80+.35*np.sin(np.pi*np.clip(t*1.1,0,1)))*(1-.30*t**3); NN=nz(N[:,None]*1.0+T*.22*t[...,None]+Up*.12)
    u0=(S.uv[f]*b[...,None]).sum(1); off=np.stack([X-Sd*w[...,None],X+Sd*w[...,None]],2)-P[:,None,None]; off=off-N[:,None,None]*(off*N[:,None,None]).sum(-1,keepdims=True); ln=np.linalg.norm(off,axis=-1,keepdims=True); off=off*np.minimum(1,.030/np.maximum(ln,1e-6)); Uv=u0[:,None,None]+np.einsum('njk,nabk->nabj',S.J[f],off); Wt=(S.W[S.F[f]]*b[...,None]).sum(1)
    kd=np.where(rng.rand(n)<.30+.35*cr,rng.randint(4,NS,n),rng.randint(0,4,n)); tone=np.clip(.5+.20*rng.randn(n),.05,.95); stiff=np.clip(Ln/.095,.12,1)*(1-.5*cr)
    if side<0: R=np.array([-1,1,1.0]); X,NN,Sd=X*R,NN*R,Sd*R; Wt=Wt[:,SWAP]
    C.add(X,NN,Sd,w,Uv,kd,Wt,tone,t,stiff); return n
def main():
    t0=time.time(); S=Skin(); print('결 %.1fs'%(time.time()-t0)); cv2.imwrite(W+'strands.png',(strands()*255+.5).clip(0,255).astype(np.uint8)); out={}
    for lv in range(3):
        C=Cards(); n=[grow(C,S,np.random.RandomState(31+lv*2+(s<0)),s,lv) for s in(1,-1)]; D,F=C.done(); print('단계 %d: 묶음 %s 삼각형 %d  %.1fs'%(lv,n,len(F),time.time()-t0)); out.update({'%s%d'%(k,lv):v.astype(np.float32) for k,v in D.items()}); out['F%d'%lv]=F
    np.savez(W+'hair.npz',**out)
if __name__=='__main__': main()
