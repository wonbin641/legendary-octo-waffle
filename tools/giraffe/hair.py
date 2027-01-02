"""긴 털: 붉은 갈기, 뿔 끝의 검은 술, 꼬리의 긴 술, 속눈썹, 입 둘레의 뻣뻣한 수염.
   모두 휜 띠(카드)이고, 모양은 그려 둔 털 무늬(strands)로 오려 내고, 색은 가죽 그림의 빈 자리에 그려 둔 작은 그림(parts.py)이나 뿌리의 가죽색에서 가져온다.
   띠 하나는 좁고(6~16 mm) 많이 겹친다: 넓은 띠가 몇 장이면 나뭇잎처럼 보인다. 이웃끼리는 방향도 밝기도 비슷하다.
   세 단계(가까이·중간·멀리)는 뒤로 갈수록 적고 넓다.   python hair.py"""
from place import W, O, zy
import numpy as np, cv2, sys, time, rast, bones as BN, body as B, parts as PT
from scipy.spatial import cKDTree
from final import SWAP
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=PT.nz; A3=lambda *q: np.array(q,float)
# ---- 털 무늬: 열여섯 묶음. 0~7 빽빽한 가닥(갈기·술), 8~11 성긴 가닥, 12~13 속눈썹, 14~15 한두 올
NS=16
def strands(w=64,h=512,seed=17,up=4):
    rs=np.random.RandomState(seed); A=np.zeros((h,w*NS),np.float32); L=np.zeros((h,w*NS),np.float32); W_,H_=w*up,h*up; Y=(np.arange(H_)+.5)/H_; Xg=(np.arange(W_)+.5)/W_
    for k in range(NS):
        a=np.zeros((H_,W_),np.float32); l=np.full((H_,W_),.5,np.float32); hairs=[]; U=rs.uniform
        if k<12:
            dense=k<8; n=3 if dense else 2; cs=(np.arange(n)+.5)/n*.82+.09
            for c in cs+rs.randn(n)*.03:
                tip=U(.80,1.0); w0=U(.13,.19) if dense else U(.11,.17); wv=(rs.randn()*.06+(c-.5)*U(-.3,.2),U(1.3,2.2),U(0,6.28),U(3,7)); tone=rs.randn()*.06; m=rs.randint(13,18) if dense else rs.randint(6,10)
                for o in (np.arange(m)+.5)/m*2-1+rs.randn(m)*.07: hairs.append((0,c,o*w0,tip*(1-abs(o)**1.4*U(.05,.32))*U(.76,1.0),tip,wv,U(.010,.016),float(np.clip(.52+tone+.17*rs.randn(),.10,1)),U(.35,.85) if rs.rand()<.8 else U(-.2,.3),U(0,6.28)))
            for _ in range(5 if dense else 7): c=U(.08,.92); hairs.append((1,c,0,U(.6,1.0),1.0,(rs.randn()*.16+(c-.5)*U(-.3,.5),U(1.2,2.4),U(0,6.28),U(3,8)),U(.008,.012),float(np.clip(.60+.13*rs.randn(),.2,1)),.5,U(0,6.28)))      # 삐져나온 털
        elif k<14:      # 속눈썹: 굵고 휘었고 끝이 모인다
            for c in np.linspace(.10,.90,8)+rs.randn(8)*.02: hairs.append((0,c,0,U(.72,1.0),1.0,(rs.randn()*.05+(.5-c)*.12,U(1.5,2.2),U(0,6.28),2.0),U(.022,.030),float(np.clip(.5+.12*rs.randn(),.1,1)),0,U(0,6.28)))
        else:
            for c in ((.5,),(.30,.72))[k-14]: hairs.append((0,c,0,1.0,1.0,(rs.randn()*.10,1.8,U(0,6.28),2.5),.045,.5,0,U(0,6.28)))
        for z in np.argsort([q[0]+rs.rand()*.9 for q in hairs]):
            _,c,o,tj,tip,(be,pw,ph,fr),hw0,g,cv,p2=hairs[z]; t=Y/tj; x=c+o*(1-cv*np.clip(Y/tip,0,1)**.95)+be*Y**pw+.02*np.sin(ph+fr*Y)*Y+.008*np.sin(p2+11*Y)*Y; hw=hw0*np.sqrt(np.clip(1-t**(2.2 if k<12 else 1.6),0,1)); d=np.abs(Xg[None]-x[:,None]); q=np.clip((hw[:,None]-d)*W_+.5,0,1)*np.clip(hw[:,None]*W_*1.3,0,1)*(t<1)[:,None]
            a=np.maximum(a,q); l=l*(1-q)+q*np.clip(g*(.82+.22*np.sin(p2+Y*5))[:,None]*(1.10-.35*np.clip(d/np.maximum(hw[:,None],1e-5),0,1)**2),0,1)
        A[:,k*w:(k+1)*w]=cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA); L[:,k*w:(k+1)*w]=cv2.resize(l*a,(w,h),interpolation=cv2.INTER_AREA)
    M=A>.10; L=np.where(M,L/np.maximum(A,.05),0).astype(np.float32); G=lambda a: cv2.GaussianBlur(a.astype(np.float32),(0,0),6); f=G(L*M); c=G(M); L=np.where(M,L,np.where(c>.01,f/np.maximum(c,.01),.5)); return np.stack([np.zeros_like(A),np.clip(L,0,1),A],-1)      # (OpenCV는 BGR: 빨강이 덮은 정도, 초록이 밝기)
# ---- 띠를 모으는 그릇. 점의 색: 빨강 밝기, 초록 뿌리 0 ~ 끝 1, 파랑 흔들리는 몫(길이/0.5 m에 비례), 알파 무엇(0 갈기, .25 뿔의 술, .5 꼬리 술, .75 속눈썹과 수염)
MANE,HORN,TUFT,LASH=0,.25,.5,.75
class Cards:
    def __init__(o): o.V=[];o.N=[];o.U=[];o.S=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,X,NN,Sd,w,uv,kd,Wt,tone,t,free,kind):
        """X 띠의 가운데 줄(c,m,3), NN 빛을 받는 쪽, Sd 옆, w 반 너비(c,m), uv 색을 가져올 자리(c,m,2), kd 무늬 번호, Wt 뼈의 몫(c,NB)이나 (c,m,NB), t 뿌리 0 ~ 끝 1"""
        c,m=X.shape[:2]; k=2*m-1; e=np.array([-1.0,1.0]); two=lambda a,z: np.concatenate([a[:,:-1].reshape((c,k-1)+a.shape[3:]),z[:,None]],1); pv=lambda a: np.repeat(a[:,:,None],2,2); V=two(X[:,:,None]+Sd[:,:,None]*(w[...,None]*e)[...,None],X[:,-1]); o.V.append(V.reshape(-1,3)); o.N.append(two(pv(NN),NN[:,-1]).reshape(-1,3)); o.U.append(two(pv(uv),uv[:,-1]).reshape(-1,2))
        o.S.append(two(np.stack([np.broadcast_to((kd[:,None,None]+.5+.45*e)/NS,(c,m,2)),np.broadcast_to(1-t[...,None],(c,m,2))],-1),np.stack([(kd+.5)/NS,1-t[:,-1]],-1)).reshape(-1,2)); Wt=np.repeat(Wt[:,None],m,1) if Wt.ndim==2 else Wt; o.W.append(two(pv(Wt),Wt[:,-1]).reshape(-1,NB)); tt=two(pv(t[...,None]),t[:,-1:]); q=np.ones((c,k,4)); q[...,0]=tone[:,None]; q[...,1]=np.clip(tt[...,0],0,1); q[...,2]=two(pv(free[...,None]),free[:,-1:])[...,0]; q[...,3]=kind; o.M.append(q.reshape(-1,4))
        i=np.arange(c*k).reshape(c,k)+o.n; f=[i[:,[k-3,k-2,k-1]]]
        for r in range(m-2): f+=[i[:,[2*r,2*r+1,2*r+3]],i[:,[2*r,2*r+3,2*r+2]]]
        o.F.append(np.concatenate(f)); o.n+=c*k
    def done(o): return dict(V=np.concatenate(o.V),N=nz(np.concatenate(o.N)),U=np.concatenate(o.U),S=np.concatenate(o.S),W=np.concatenate(o.W),M=np.concatenate(o.M)),np.concatenate(o.F)
def wave(P,rng,lo,hi,n=24): k=nz(rng.randn(n,P.shape[1]))*(2*np.pi/rng.uniform(lo,hi,n))[:,None]; return np.sin(P@k.T+rng.rand(n)*2*np.pi).sum(1)*np.sqrt(2/n)      # 이웃과 비슷한 매끄러운 흩어짐
def sides(X,ref,roll):
    """띠의 옆 방향: ref(면이 보는 쪽)에 수직, 저마다 roll만큼 돌린다"""
    T=nz(np.gradient(X,axis=1)); Sd=nz(np.cross(np.broadcast_to(ref[:,None],X.shape),T)); Up=nz(np.cross(T,Sd)); c,s=np.cos(roll)[:,None,None],np.sin(roll)[:,None,None]; return T,nz(Sd*c+Up*s),nz(Up*c-Sd*s)
class Skin:
    def __init__(o):
        d=np.load(W+'near_uv.npz'); o.V,o.F,o.N,o.W=d['V'].astype(float),d['F'],d['N'].astype(float),d['W'].astype(float); o.t=cKDTree(o.V); o.uv=np.zeros((len(o.V),2)); o.uv[o.F.ravel()]=d['uv'].reshape(-1,2); o.lab=np.full(len(o.V),-1); o.lab[o.F.ravel()]=np.repeat(d['L'],3); h=np.load(W+'half.npz'); o.hv,o.hn=h['V'].astype(float),h['N'].astype(float); o.h=cKDTree(o.hv)
    def at(o,P,k=4):
        d,i=o.t.query(P,k=k,workers=4); w=1/(d**2+1e-7); w/=w.sum(1,keepdims=True); W_=(o.W[i]*w[...,None]).sum(1); return W_/W_.sum(1,keepdims=True),o.uv[i[:,0]]
    def on(o,P): d,i=o.h.query(P,workers=4); return o.hv[i],o.hn[i]
# ---- 갈기
_X=[]
def width():
    """갈기의 반폭: 줄의 길이를 따라 (자리, 한가운데에서 옆으로 몇 m). 사진의 줄이 겉면의 등마루보다 낮은 만큼 넓다"""
    if not _X:
        d=np.load(W+'half.npz'); V,N=d['V'].astype(float),d['N'].astype(float); l=np.r_[0,np.cumsum(np.linalg.norm(np.diff(B.MANE[:,:2],axis=0),axis=1))]; s=np.linspace(0,l[-1],160); q=np.stack([np.interp(s,l,B.MANE[:,0]),np.interp(s,l,B.MANE[:,1])],1); k=(V[:,1]>2.95)&(V[:,2]>-.1)&(V[:,0]<.09)&(V[:,0]>.001)&(V[:,1]*.56-V[:,2]*.1>1.5); d_,i=cKDTree(V[k][:,1:]).query(q,k=12,workers=4); x=np.clip(np.where(d_[:,0]<.006,np.median(V[k][:,0][i],1),.010),.011,.024); x=np.convolve(np.pad(x,14,"edge"),np.ones(29)/29,"valid"); _X.append((s,np.clip(x,.011,.024)))
    return _X[0]
def mane(C,S,rng,lv):
    n,kw,m=((3000,1.0,5),(680,2.1,4),(170,4.2,3))[lv]; ROOT=B.MANE[:,:2]; d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(ROOT,axis=0),axis=1))]; s=(np.arange(n)+rng.rand(n))/n; s=s*d[-1]; y,z=np.interp(s,d,ROOT[:,0]),np.interp(s,d,ROOT[:,1]); t=np.gradient(ROOT,axis=0); ty,tz=np.interp(s,d,t[:,0]),np.interp(s,d,t[:,1]); l=np.hypot(ty,tz); ty,tz=ty/l,tz/l; u=s/d[-1]
    xe=np.interp(s,*width()); f=np.clip(rng.randn(n)*.55,-1,1); x=f*xe; up=np.c_[np.zeros(n),-tz,ty]; up*=np.sign(up[:,1:2]-up[:,2:3]*.5)      # 등줄기에서 바깥 쪽
    P=np.c_[x,y,z]+up*.03; Q,_=S.on(np.c_[np.abs(P[:,0]),P[:,1:]]); P=np.c_[np.sign(x)*np.minimum(np.abs(Q[:,0]),xe),Q[:,1:]]-up*.010; Wt,_=S.at(np.c_[np.abs(P[:,0]),P[:,1:]]); Wt=(Wt+Wt[:,SWAP])/2
    lock=wave(np.c_[s,x*1.5],rng,.030,.075); big=wave(s[:,None],rng,.10,.30); Ln=np.interp(s,d,B.MANE[:,3])*(1+.10*lock+.06*big+.07*rng.randn(n))*(1-.14*np.abs(f)**1.5)      # 끝의 높이는 가닥마다 들쭉날쭉하다
    th=np.radians(np.interp(s,d,B.MANE[:,2])+3.5*lock+3.0*big+3.0*rng.randn(n)+7); D=np.c_[np.zeros(n),np.sin(th),-np.cos(th)]; D[:,0]+=f*.05+.040*rng.randn(n)-x*1.5+.020*lock*np.sign(x+1e-9); D=nz(D)
    T=np.linspace(0,1,m)**(.95); X=[P]; g=A3(0,-1,0); cur=(.30+.08*rng.randn(n)+.08*big); sidew=.06*rng.randn(n)+.07*lock
    for i in range(1,m): q=(T[i]+T[i-1])/2; a=nz(D+g*(cur*q*1.3)[:,None]+np.c_[sidew*q,np.zeros(n),np.zeros(n)]); X.append(X[-1]+a*(Ln*(T[i]-T[i-1]))[:,None])
    X=np.stack(X,1); t=np.broadcast_to(T,(n,m)); roll=np.where(rng.rand(n)<.55,rng.randn(n)*.45,rng.uniform(-np.pi/2,np.pi/2,n)); tg,Sd,NN=sides(X,np.tile(A3(1,0,0),(n,1)),roll); w=(.0062*kw*rng.uniform(.75,1.25,n))[:,None]*np.interp(t,[0,.25,.6,1],[.80,1,.85,.12]); ol=np.c_[np.sign(x)*.8+f*.4,np.zeros((n,2))]; NN=nz(np.broadcast_to(nz(ol*ss(np.abs(f),.10,.70)[:,None]+up*.55)[:,None],X.shape)+tg*.25)      # 빛은 갈기 덩어리의 겉을 따라 받는다
    uu=np.clip(.5+.26*wave(np.c_[s,x*3],rng,.012,.05)+.16*rng.randn(n),0,1); tone=np.clip(.5+.20*wave(np.c_[s,x*2],rng,.008,.030)+.14*rng.randn(n),.02,.98); kd=np.where(rng.rand(n)<.22,rng.randint(8,12,n),rng.randint(0,8,n)); C.add(X,NN,Sd,w,PT.at('rust',uu[:,None].repeat(m,1),t),kd,Wt,tone,t,t**1.5*(Ln/.5)[:,None],MANE); return n
# ---- 뿔 끝의 검은 술
def horns(C,S,rng,lv):
    n,kw,m=((520,.85,4),(120,1.9,3),(30,3.6,2))[lv]; c0=A3(B.HX,4.948,1.740); ax=nz(A3(.0,1,-.24)); e1=nz(np.cross(ax,A3(1,0,0))); e2=np.cross(ax,e1)
    for sg in (1,-1):
        a=rng.rand(n)*2*np.pi; h=rng.rand(n); cap=h<.34; r=np.where(cap,.036*np.sqrt(rng.rand(n)),.050); q=c0+(e1*np.cos(a)[:,None]+e2*np.sin(a)[:,None])*r[:,None]+ax*np.where(cap,.02,-.066*(h-.34)/.66)[:,None]; P,N=S.on(q); rad=e1*np.cos(a)[:,None]+e2*np.sin(a)[:,None]; lk=wave(np.c_[np.cos(a),np.sin(a),h]*.05,rng,.03,.08); D=nz(ax*.95+rad*np.where(cap,.30*r/.036,.16)[:,None]+N*.16+A3(0,-.02,-.16)+.10*rng.randn(n,3)+(rad*.12+A3(0,0,-.10))*lk[:,None]); Ln=np.where(cap,.024,.030)*(1+.22*lk+.18*rng.randn(n)).clip(.5,1.7)
        T=np.linspace(0,1,m); X=[P-N*.003]; cv=.18*rng.randn(n,3)
        for i in range(1,m): X.append(X[-1]+nz(D+cv*T[i]+A3(0,0,-.16)*T[i])*(Ln*(T[i]-T[i-1]))[:,None])
        X=np.stack(X,1); t=np.broadcast_to(T,(n,m)); tg,Sd,NN=sides(X,rad,rng.randn(n)*.7); w=(.0052*kw*rng.uniform(.75,1.25,n))[:,None]*np.interp(t,[0,.3,.65,1],[.85,1,.75,.10]); NN=nz(np.broadcast_to(nz(rad+ax*np.where(cap,1.0,.35)[:,None])[:,None],X.shape)+tg*.3); Wt,_=S.at(P); tone=np.clip(.5+.16*lk+.10*rng.randn(n),.05,.95); kd=np.where(rng.rand(n)<.4,rng.randint(8,12,n),rng.randint(0,8,n))
        if sg<0: R=A3(-1,1,1); X,NN,Sd=X*R,NN*R,Sd*R; Wt=Wt[:,SWAP]
        C.add(X,NN,Sd,w,PT.at('black',.55+.45*rng.rand(n)[:,None].repeat(m,1),t),kd,Wt,tone,t,t**1.5*(Ln/.5)[:,None]*.6,HORN)
    return n*2
# ---- 꼬리의 긴 술: 물결치는 가닥 여럿이 가운데에서 모였다가 벌어지고 끝에서 다시 모인다(뒤 사진)
TV=np.array([1340,1360,1390,1420,1455,1480,1500,1520,1545,1565,1580,1600,1620.]); TSP=np.array([5,8,9.5,8,5.5,4.2,3.5,3.1,2.7,2.3,1.9,1.3,.7])      # 뒤 사진의 높이(픽셀)와, 그 높이에서 가닥의 굵기
# 가닥: 꼬리 둘레의 각도(0 뒤, 90 왼쪽), 끝나는 자리(0~1), 높이마다 가운데에서 얼마나, 옆으로 얼마나(픽셀)
LOCKS=[(-90,1.0,[9,22,29,24,16,22,25,20,11,8,6,1,-5],None),(90,.84,[9,22,29,24,16,24,28,24,15,9,6,3,0],None),(-38,.95,[8,17,23,17,14,19,21,13,3,-9,-17,-20,-20],None),(38,.89,[8,17,23,17,13,19,20,10,-1,-3,0,2,2],None),
 (0,.97,[9,20,26,21,15,20,22,16,8,5,3,2,1],[0,0,2,0,2,5,6,4,-2,-9,-7,0,3]),(180,.91,[9,20,26,21,15,20,22,16,8,5,3,2,1],[0,1,-2,1,-2,-4,-5,-3,2,6,5,2,0]),(142,.86,[8,17,23,18,13,18,20,12,4,-2,-3,0,0],None),(-142,.92,[8,18,23,17,14,18,21,14,2,-5,-8,-8,-6],None)]
def tail_w(P):
    """술의 몫: 꼬리뼈의 높이를 따라"""
    ys=np.array([BN.REST[IX['tail%d'%i]][1] for i in range(1,9)]); w=np.zeros((len(P),NB)); k=np.clip(np.interp(-P[:,1],-ys,np.arange(8.0))-.35,0,7); i=np.floor(k).astype(int); f=k-i; f=f*f*(3-2*f)
    for j in range(8): w[:,IX['tail%d'%(j+1)]]+=(i==j)*(1-f)+(np.minimum(i+1,7)==j)*(i<7)*f+((i==7)&(j==7))*f
    return w/w.sum(1,keepdims=True)
def tuft(C,S,rng,lv):
    """꼬리의 술: 뒤 사진의 가닥 여덟을 따라. 위는 종처럼 부풀고, 가운데에서 모였다가 갈라지고, 끝에서 서로 엇갈린다"""
    from scipy.interpolate import CubicSpline
    n,kw,m=((800,1.0,18),(216,2.0,11),(56,3.6,7))[lv]; y0=1.665; px=.00262; zc=-1.039; yv=lambda y: TV[0]+(y0-y)/.80*280; k=rng.randint(0,len(LOCKS),n); th=np.radians(np.array([a[0] for a in LOCKS]))[k]; ends=np.array([a[1] for a in LOCKS])[k]; loose=rng.rand(n)<.17
    a=th+rng.randn(n)*.40; yr=y0-.085*rng.rand(n)**1.2; r=np.interp(yr,[1.56,1.60,1.74],[.010,.0155,.0190]); P=np.c_[np.sin(a)*r,yr,zc+np.cos(a+np.pi)*r]; end=y0-.80*np.clip(ends-np.abs(rng.randn(n))*.05-.22*rng.rand(n)**3,.3,1.02); fr=[CubicSpline(TV,a[2]) for a in LOCKS]; ft=[CubicSpline(TV,a[3]) if a[3] is not None else None for a in LOCKS]; off=rng.randn(n,2)*.52; off/=np.maximum(1,np.linalg.norm(off,axis=1,keepdims=True)/1.15); tw=rng.choice([-1,1],len(LOCKS))[k]*1.5; wob=rng.randn(n,3); T=np.linspace(0,1,m)**.92; X=[]
    for i in range(m):
        q=T[i]; y=yr+(end-yr)*q; v=np.clip(yv(y),TV[0],TV[-1]); R=np.zeros(n); Q=np.zeros(n)
        for h in range(len(LOCKS)): g=k==h; R[g]=fr[h](v[g])*.76; Q[g]=ft[h](v[g]) if ft[h] is not None else 0
        sp=np.interp(v,TV,TSP)*.82*(1+loose*(.5+1.8*q)); ph=tw*(v-TV[0])/140; ox,oz=(off[:,0]*np.cos(ph)-off[:,1]*np.sin(ph))*sp,(off[:,0]*np.sin(ph)+off[:,1]*np.cos(ph))*sp; ox=ox+loose*wob[:,0]*2.6*np.sin(q*4+wob[:,1]*3)*q; oz=oz+loose*wob[:,2]*2.6*q; c=ss(np.full(n,q),0,.15)[:,None]
        tg=np.c_[(np.sin(th)*R+np.cos(th)*Q+ox)*px,y,zc-.003+(-np.cos(th)*R+np.sin(th)*Q)*px*.92+oz*px]; X.append(P*(1-c)*A3(1,0,1)+tg*c*A3(1,0,1)+A3(0,1,0)*y[:,None])
    X=np.stack(X,1); t=np.broadcast_to(T,(n,m)); rad=nz(np.c_[np.sin(a),np.zeros(n),-np.cos(a)]); tg,Sd,NN=sides(X,rad,rng.randn(n)*.9); w=(.0044*kw*rng.uniform(.7,1.3,n)*np.where(loose,.8,1))[:,None]*np.interp(t,[0,.10,.30,.60,.85,1],[.8,1.25,1.15,.85,.6,.12]); ce=X*A3(1,0,1)-A3(0,0,zc); NN=nz(nz(ce+rad[:,None]*.02)+tg*.15+A3(0,.25,0)); Wt=tail_w(X.reshape(-1,3)).reshape(n,m,NB); tone=np.clip(.5+.16*np.sin(k*2.4)+.16*rng.randn(n),.05,.95); kd=np.where(loose,rng.randint(8,12,n),rng.randint(0,8,n)); free=np.clip((1.60-X[...,1])/.5,0,1)**1.5
    C.add(X,NN,Sd,w,PT.at('black',.25*rng.rand(n)[:,None].repeat(m,1),t),kd,Wt,tone,t,free*.9,TUFT); return n
# ---- 속눈썹
def lashes(C,S,rng,lv):
    """위: 눈꺼풀 끝에서 바깥으로 뻗었다가 살짝 처지는 검고 빽빽한 줄(앞 사진에서 눈 밖으로 4~5 cm). 아래: 짧고 성긴 줄"""
    if lv==2: return 0
    n,nl,kw,m=((170,60,1.0,5),(40,0,2.6,3))[lv]; c,e,g,nn=B.eye_axes(); r=B.EYE['r']; o=0
    for low in (0,1):
        k=(n,nl)[low]
        if not k: continue
        a=np.linspace(B.EU[0,0]+6,B.EU[-1,0]-(4 if low else 15),k)+rng.randn(k)*.5; Eu,Ed=B.lid_edge(a); th=np.radians(Ed-1.5 if low else Eu+1.5); ar=np.radians(a); d=nn*(np.cos(ar)*np.cos(th))[:,None]+e*(np.sin(ar)*np.cos(th))[:,None]+g*np.sin(th)[:,None]; P=c+d*(r+.0040); u=(a-a.min())/(a.max()-a.min()); mid=np.sin(np.pi*np.clip(u,0,1))**.5; fan=(u-.5)*2
        if low: D=nz(d*.75-g*.62+e*(fan*.55)[:,None]+.10*rng.randn(k,3)); Ln=.0125*(.55+.45*mid)*rng.uniform(.7,1.2,k); dr=.25
        else: D=nz(A3(.90,-.30,.02)+e*(fan*.22)[:,None]+.04*rng.randn(k,3)); Ln=(.032+.022*ss(u,.25,.80))*(.60+.40*mid)*rng.uniform(.8,1.08,k); dr=.22
        T=np.linspace(0,1,m); X=[P-D*.0015]
        for i in range(1,m): q=(T[i]+T[i-1])/2; X.append(X[-1]+nz(D+(g*(dr*(1.6*q-.9)) if not low else -g*(dr*q)))*(Ln*(T[i]-T[i-1]))[:,None])
        X=np.stack(X,1); t=np.broadcast_to(T,(k,m)); tg=nz(np.gradient(X,axis=1)); Sd=nz(np.broadcast_to(e,X.shape)-tg*(tg@e)[...,None]); roll=rng.randn(k)*.25; Up=nz(np.cross(tg,Sd)); Sd=nz(Sd*np.cos(roll)[:,None,None]+Up*np.sin(roll)[:,None,None]); w=((.0036 if low else .0046)*kw*rng.uniform(.8,1.2,k))[:,None]*np.interp(t,[0,.3,.7,1],[1,1,.8,.15]); NN=nz(np.broadcast_to(g+nn*.3,X.shape)+Up*.0); Wt=np.zeros((k,NB)); Wt[:,IX['lidl_l' if low else 'lidu_l']]=.9; Wt[:,IX['head']]=.1; kd=rng.randint(12,14,k); tone=np.clip(.42+.08*rng.randn(k),.05,.95)
        for sg in (1,-1): R=A3(sg,1,1); C.add(X*R,NN*R,Sd*R,w,PT.at('dark',np.full((k,m),.5),t),kd,Wt if sg>0 else Wt[:,SWAP],tone,t,t*0,LASH); o+=k
    return o
# ---- 입 둘레의 수염
def whisk(C,S,rng,lv):
    if lv: return 0
    n=80; q=np.where((S.W[:,[IX[k] for k in('head','jaw','lipu','lipd')]].sum(1)>.9)&(S.V[:,2]>2.17)&(S.V[:,1]<4.33)&(S.V[:,1]>4.05))[0]; lw=S.V[q,1]<4.19; p=np.where(lw,1.0,.45); i=rng.choice(len(q),n,p=p/p.sum()); P=S.V[q[i]]+rng.randn(n,3)*.006; Q,N=S.on(np.c_[np.abs(P[:,0]),P[:,1:]]); D=nz(N*.8+A3(0,-.55,.10)+.22*rng.randn(n,3)); Ln=rng.uniform(.018,.048,n); m=4; T=np.linspace(0,1,m); X=[Q-N*.001]
    for j in range(1,m): X.append(X[-1]+nz(D+A3(0,-.35,0)*T[j])*(Ln*(T[j]-T[j-1]))[:,None])
    X=np.stack(X,1); t=np.broadcast_to(T,(n,m)); tg,Sd,NN=sides(X,nz(rng.randn(n,3)),rng.rand(n)*6.28); w=np.full((n,1),.0018)*np.interp(t,[0,1],[1,.3]); Wt,_=S.at(Q); kd=rng.randint(14,16,n); tone=np.full(n,.45)
    for sg in (1,-1): R=A3(sg,1,1); C.add(X*R,NN*R,Sd*R,w,PT.at('black',np.full((n,m),.1),t),kd,Wt if sg>0 else Wt[:,SWAP],tone,t,t*0,LASH)
    return n*2
def main():
    t0=time.time(); S=Skin(); cv2.imwrite(W+'strands.png',(strands()*255+.5).clip(0,255).astype(np.uint8)); out={}
    for lv in range(3):
        C=Cards(); n={f.__name__:f(C,S,np.random.RandomState(41+lv*7+j),lv) for j,f in enumerate((mane,horns,tuft,lashes,whisk))}; D,F=C.done(); assert np.isfinite(D['V']).all() and np.isfinite(D['N']).all(); print('단계 %d: %s 삼각형 %d  %.1fs'%(lv,n,len(F),time.time()-t0)); out.update({'%s%d'%(k,lv):v.astype(np.float32) for k,v in D.items()}); out['F%d'%lv]=F
    np.savez(W+'hair.npz',**out)
if __name__=='__main__': main()
