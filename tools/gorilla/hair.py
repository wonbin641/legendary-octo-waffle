"""긴 털: 살갗에서 결을 따라 일어선 휜 털 묶음(카드). 색은 묶음이 난 자리의 가죽 그림에서 그대로 가져오고(뿌리의 UV를 겉면을 따라 이어 간다), 모양은 그려 둔 털 무늬(strands)로 오려 낸다.
   길이는 fur.py, 결은 부위마다의 큰 흐름에 옆 사진의 무늬 방향을 섞는다. 좌우는 서로 다르다. 세 단계(가까이·중간·멀리)는 뒤로 갈수록 적고 넓다."""
from place import W, O, U
import numpy as np, cv2, sys, time, rast, bones as BN, body as B, weights as WT, fur as FU, views as VW, parts as PT, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree; from unfold import MO,EO,EI,HAP,FOB
from final import SWAP
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=PT.nz
# ---- 털 무늬: 열여섯 묶음(앞 여덟은 빽빽하고 뒤 여덟은 성기다). 빨강 = 덮은 정도, 초록 = 밝기
NS=16
def strands(w=64,h=512,seed=11,up=4):
    """묶음 하나에 가닥 두셋, 가닥 하나에 털 열몇 올: 뿌리에서 퍼져 있다가 끝으로 가며 바늘처럼 모이고, 사이는 비어 있다. 잎 모양의 덩어리가 되지 않게 성긴 끝과 삐져나온 털을 섞는다"""
    rs=np.random.RandomState(seed); A=np.zeros((h,w*NS),np.float32); L=np.zeros((h,w*NS),np.float32); W_,H_=w*up,h*up; Y=(np.arange(H_)+.5)/H_; Xg=(np.arange(W_)+.5)/W_
    for k in range(NS):
        dense=k<NS//2; a=np.zeros((H_,W_),np.float32); l=np.full((H_,W_),.5,np.float32); hairs=[]; n=3 if dense else 2; cs=(np.arange(n)+.5)/n*.84+.08
        for c in cs+rs.randn(n)*.03:
            tip=rs.uniform(.82,1.0); w0=rs.uniform(.120,.170) if dense else rs.uniform(.100,.150); wv=(rs.randn()*.07+(c-.5)*rs.uniform(-.3,.2),rs.uniform(1.3,2.2),rs.uniform(0,6.28),rs.uniform(3,7)); tone=rs.randn()*.05; m=rs.randint(13,18) if dense else rs.randint(8,12)
            for o in (np.arange(m)+.5)/m*2-1+rs.randn(m)*.06: hairs.append((0,c,o*w0,tip*(1-abs(o)**1.4*rs.uniform(.05,.30))*rs.uniform(.78,1.0),tip,wv,rs.uniform(.011,.017),float(np.clip(.52+tone+.16*rs.randn(),.10,1)),rs.uniform(.45,.90) if rs.rand()<.8 else rs.uniform(-.1,.4),rs.uniform(0,6.28)))
        for _ in range(5 if dense else 7): c=rs.uniform(.08,.92); hairs.append((1,c,0,rs.uniform(.6,1.0),1.0,(rs.randn()*.16+(c-.5)*rs.uniform(-.3,.5),rs.uniform(1.2,2.4),rs.uniform(0,6.28),rs.uniform(3,8)),rs.uniform(.009,.013),float(np.clip(.60+.13*rs.randn(),.2,1)),.5,rs.uniform(0,6.28)))      # 삐져나온 털
        for z in np.argsort([q[0]+rs.rand()*.9 for q in hairs]):
            _,c,o,tj,tip,(be,pw,ph,fr),hw0,g,cv,p2=hairs[z]; t=Y/tj; x=c+o*(1-cv*np.clip(Y/tip,0,1)**.95)+be*Y**pw+.02*np.sin(ph+fr*Y)*Y+.008*np.sin(p2+11*Y)*Y; hw=hw0*np.sqrt(np.clip(1-t**2.2,0,1)); d=np.abs(Xg[None]-x[:,None]); q=np.clip((hw[:,None]-d)*W_+.5,0,1)*np.clip(hw[:,None]*W_*1.3,0,1)*(t<1)[:,None]
            a=np.maximum(a,q); l=l*(1-q)+q*np.clip(g*(.82+.22*np.sin(p2+Y*5))[:,None]*(1.10-.35*np.clip(d/np.maximum(hw[:,None],1e-5),0,1)**2),0,1)
        A[:,k*w:(k+1)*w]=cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA); L[:,k*w:(k+1)*w]=cv2.resize(l*a,(w,h),interpolation=cv2.INTER_AREA)
    M=A>.10; L=np.where(M,L/np.maximum(A,.05),0).astype(np.float32); G=lambda a: cv2.GaussianBlur(a.astype(np.float32),(0,0),6); f=G(L*M); c=G(M); L=np.where(M,L,np.where(c>.01,f/np.maximum(c,.01),.5)); return np.stack([np.zeros_like(A),np.clip(L,0,1),A],-1)      # (빈 곳의 밝기는 둘레의 털에서: 작은 사본에서 얼룩지지 않는다. OpenCV는 BGR: 빨강이 A)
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
def wave(P,rng,lo,hi,n=30):
    """겉면 위의 매끄러운 무늬(흩어짐 1, 물결의 길이 lo~hi m): 이웃한 털은 결도 밝기도 비슷해야 털로 보이고, 제각각이면 잎처럼 보인다"""
    k=nz(rng.randn(n,3))*(2*np.pi/rng.uniform(lo,hi,n))[:,None]; return np.sin(P@k.T+rng.rand(n)*2*np.pi).sum(1)*np.sqrt(2/n)
class Cards:
    def __init__(o): o.V=[];o.N=[];o.U=[];o.S=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,X,NN,Sd,w,uv,kd,Wt,tone,t,stiff):
        """묶음마다 띠 하나: 줄마다 두 점, 끝은 한 점(뾰족하다)"""
        c,m=X.shape[:2]; k=2*m-1; e=np.array([-1.0,1.0]); two=lambda a,z: np.concatenate([a[:,:-1].reshape((c,k-1)+a.shape[3:]),z[:,None]],1); pv=lambda a: np.repeat(a[:,:,None],2,2); V=two(X[:,:,None]+Sd[:,:,None]*(w[...,None]*e)[...,None],X[:,-1]); o.V.append(V.reshape(-1,3)); o.N.append(two(pv(NN),NN[:,-1]).reshape(-1,3)); o.U.append(uv(V).reshape(-1,2))
        o.S.append(two(np.stack([np.broadcast_to((kd[:,None,None]+.5+.45*e)/NS,(c,m,2)),np.broadcast_to(1-t[...,None],(c,m,2))],-1),np.stack([(kd+.5)/NS,1-t[:,-1]],-1)).reshape(-1,2)); o.W.append(np.repeat(Wt[:,None],k,1).reshape(-1,NB)); tt=two(pv(t[...,None]),t[:,-1:]); q=np.ones((c,k,4)); q[...,0]=tone[:,None]; q[...,1]=np.clip(tt[...,0],0,1); q[...,2]=stiff[:,None]*tt[...,0]; o.M.append(q.reshape(-1,4))
        i=np.arange(c*k).reshape(c,k)+o.n; f=[i[:,[k-3,k-2,k-1]]]
        for r in range(m-2): f+=[i[:,[2*r,2*r+1,2*r+3]],i[:,[2*r,2*r+3,2*r+2]]]
        o.F.append(np.concatenate(f)); o.n+=c*k
    def done(o): return dict(V=np.concatenate(o.V),N=nz(np.concatenate(o.N)),U=np.concatenate(o.U),S=np.concatenate(o.S),W=np.concatenate(o.W),M=np.concatenate(o.M)),np.concatenate(o.F)
class Coat:
    """한쪽 몸의 털 하나하나가 어떻게 나는지: 뿌리의 자리만 주면 결, 일어선 각도, 길이, 처짐이 정해진다. 큰 물결은 이웃과 함께, 작은 떨림은 저마다"""
    def __init__(o,S,rng): o.S=S; o.r=rng; k=np.random.RandomState(rng.randint(1<<30)); o.seeds=k.randint(1<<30,size=8)
    def wav(o,P,i,lo,hi): return wave(P,np.random.RandomState(o.seeds[i]),lo,hi)
    def look(o,P,jit=1.0):
        S,rng=o.S,o.r; N,D,L,ba,z=S.at(P); n=len(P); q=dict(N=N,L=L,z=z); arm=q['arm']=np.clip(z['up']+z['fore'],0,1); hd=z['head']; cr=q['cr']=hd*ss(P[:,1],1.44,1.57); belly=ss(-N[:,1],.35,.75)*(1-arm)*(1-hd); leg=np.clip(z['thigh']+z['shank'],0,1); fo=np.clip(z['fore'],0,1)
        hang=np.exp(-(P[:,0]/.085)**2)*ss(-N[:,1],.10,.55)*ss(P[:,2],.02,.14)*(1-ss(P[:,2],.50,.60))*(1-arm); Ln=np.maximum(L,.022)*np.clip(1+.13*o.wav(P,0,.05,.12)+.13*jit*rng.randn(n),.62,1.36)
        lift=np.radians(15+9*ss(L,.018,.030)+10*arm+7*fo+11*hd+13*cr+7*z['neck']+11*belly+17*hang+6*leg+(4+4*arm)*o.wav(P,1,.05,.11)+(3.2+2*fo)*jit*rng.randn(n)); lift=np.clip(lift,np.radians(6),np.radians(70)); lift=np.where(L<.02,np.minimum(lift,np.arcsin(np.clip(L/Ln*.75,0,1))),lift)
        yaw=np.radians((9+8*arm)*o.wav(P,2,.07,.16)+(5+3*arm)*jit*rng.randn(n)); Bn=np.cross(N,D); D=D*np.cos(yaw)[:,None]+Bn*np.sin(yaw)[:,None]; q.update(Ln=Ln,t0=nz(D*np.cos(lift)[:,None]+N*np.sin(lift)[:,None]),sag=(.18+.42*arm+.20*belly+.50*hang-.10*cr)*np.clip(1+.25*o.wav(P,3,.05,.12)+.15*jit*rng.randn(n),.4,1.6),turn=(.70*arm+.2*z['neck']+.25*belly)*o.wav(P,4,.05,.12)); return q
    def curve(o,P,q,m):
        """뿌리에서 끝까지의 점: 처음 결대로 일어섰다가 제 무게로 처진다. turn: 끝으로 가며 옆으로 휘는 정도"""
        N,Ln=q['N'],q['Ln']; seg=m-1; t=np.array([0,.36,.72,1.0] if m==4 else ([0,.62,1.0] if m==3 else [0,1.0])); X=[P-N*.0022]; g=np.array([0,-1.0,0]); Bn=np.cross(N,q['t0'])
        for i in range(1,m): u=(t[i]+t[i-1])/2; dl=Ln*(t[i]-t[i-1]); a=nz(q['t0']+g*(q['sag']*u*1.5)[:,None]+Bn*(q['turn']*(u-.25))[:,None]); h=((X[-1]-P)*N).sum(1)+(a*N).sum(1)*dl; a=nz(a+N*np.maximum(.0025-h,0)[:,None]/dl[:,None]*1.2); X.append(X[-1]+a*dl[:,None])
        return np.stack(X,1),np.broadcast_to(t,(len(P),m))
# 단계마다: 묶음의 수(가까이의 몇 배), 너비, 짧은 털과 긴 털의 마디
LEVEL=((1.0,1.0,2,3),(.26,1.9,1,2),(.065,3.4,1,1))
def grow(C,S,rng,side,lv):
    """한쪽 몸의 털. side: 1 왼쪽, -1 오른쪽(거울)"""
    k_n,k_w,s0,s1=LEVEL[lv]; half=lambda z,arm: (.0058-.0007*arm-.0026*z['head'])*k_w; c=S.V[S.F].mean(1); n0,d0,L0,b0,z0=S.at(c); Lc=np.maximum(L0,.024*(1-b0)); arm=np.clip(z0['up']+z0['fore'],0,1); lay=(1.35+1.45*arm+1.55*z0['head']+.7*z0['neck'])*(.62+.38*ss(L0,.012,.024)); off=~np.isin(S.L,(MO,EO,EI,HAP,FOB)); dens=np.minimum(lay*k_w/(Lc*2*half(z0,arm)+1e-6),17000)*ss(L0,.005,.011)*off*k_n
    f,b,P=scatter(S,rng,dens); coat=Coat(S,rng); q=coat.look(P); long_=q['L']>.034
    # 가닥: 긴 털은 이웃끼리 끝이 모인다(사진의 팔처럼 굵은 가닥들이 되어 흐른다)
    gf,gb,G=scatter(S,rng,ss(L0,.026,.040)*off/.026**2); gq=coat.look(G,.4)
    for m,on in((s0+1,~long_),(s1+1,long_)):
        if not on.any(): continue
        p={k:(v[on] if k!='z' else {a:h[on] for a,h in v.items()}) for k,v in q.items()}; Q,N,Ln=P[on],p['N'],p['Ln']; n=len(Q); X,t=coat.curve(Q,p,m); GX,_=coat.curve(G,gq,4); d,i=cKDTree(np.c_[G,gq['N']*.03]).query(np.c_[Q,N*.03],workers=4); u=np.clip(t*(Ln/gq['Ln'][i])[:,None],0,1)
        ts=np.array([0,.36,.72,1.0]); k=np.clip(np.searchsorted(ts,u,side='right')-1,0,2); fr=((u-ts[k])/(ts[k+1]-ts[k]))[...,None]; to=GX[i[:,None],k]*(1-fr)+GX[i[:,None],k+1]*fr; pull=(.50*ss(p['L'],.030,.050)*ss(-d,-.034,-.022)*rng.uniform(.5,1.2,n))[:,None]*t**1.2; X=X+(to-X)*pull[...,None]
        h=((X-Q[:,None])*N[:,None]).sum(-1); X=X+N[:,None]*np.where(t>0,np.maximum(.0025-h,0),0)[...,None]; T=nz(np.gradient(X,axis=1)); Sd=nz(np.cross(N[:,None],T)); r=(.22+.16*p['arm'])*rng.randn(n); Up=nz(np.cross(T,Sd)); Sd=nz(Sd*np.cos(r)[:,None,None]+Up*np.sin(r)[:,None,None]); w=(half(p['z'],p['arm'])*rng.uniform(.75,1.25,n))[:,None]*np.interp(t,[0,.36,.72,1],[.92,1.0,.56,0]); NN=nz(N[:,None]+T*.18*t[...,None]+Up*.10)
        fi,bi=f[on],b[on]; u0=(S.uv[fi]*bi[...,None]).sum(1)
        def uv(V): o=V-Q[:,None]; o=o-N[:,None]*(o*N[:,None]).sum(-1,keepdims=True); l=np.linalg.norm(o,axis=-1,keepdims=True); return u0[:,None]+np.einsum('njk,nak->naj',S.J[fi],o*np.minimum(1,.030/np.maximum(l,1e-6)))
        Wt=(S.W[S.F[fi]]*bi[...,None]).sum(1); kd=np.where(rng.rand(n)<.30+.30*p['cr'],rng.randint(NS//2,NS,n),rng.randint(0,NS//2,n)); tone=np.clip(.5+.13*coat.wav(Q,5,.03,.09)+.08*rng.randn(n),.05,.95); stiff=np.clip(Ln/.095,.12,1)*(1-.5*p['cr'])
        if side<0: R=np.array([-1,1,1.0]); X,NN,Sd=X*R,NN*R,Sd*R; Wt=Wt[:,SWAP]; u1=uv; uv=lambda V: u1(V*R)
        C.add(X,NN,Sd,w,uv,kd,Wt,tone,t,stiff)
    return len(P)
def main():
    t0=time.time(); S=Skin(); print('결 %.1fs'%(time.time()-t0)); cv2.imwrite(W+'strands.png',(strands()*255+.5).clip(0,255).astype(np.uint8)); out={}
    for lv in range(3):
        C=Cards(); n=[grow(C,S,np.random.RandomState(31+lv*2+(s<0)),s,lv) for s in(1,-1)]; D,F=C.done(); print('단계 %d: 묶음 %s 삼각형 %d  %.1fs'%(lv,n,len(F),time.time()-t0)); out.update({'%s%d'%(k,lv):v.astype(np.float32) for k,v in D.items()}); out['F%d'%lv]=F
    np.savez(W+'hair.npz',**out)
if __name__=='__main__': main()
