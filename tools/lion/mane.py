"""갈기: 덩어리(manehull) 위에 사진의 결(maneflow)을 따라 휜 털 묶음을 기왓장처럼 겹겹이 얹는다. 묶음마다 사진의 색을 그대로 입고, 모양은 그려 둔 털 무늬(strands)로 오려 낸다.
수사자의 것(mane)은 갈기·턱수염·팔꿈치와 배의 술·귀 털·꼬리 술, 암사자의 것(tuft)은 귀 털·턱·꼬리 술. 좌우가 서로 다르다."""
from place import W, O, U, zy, uv as side_uv
import numpy as np, cv2, sys, os, rast, bones as BN, body as B, views as VW, manehull as MH, maneflow as FL, weights as WT, parts as PT, quilt
from scipy.spatial import cKDTree
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=PT.nz
PW,PH=2048,1024
# ---- 사진 조각들: (사진, 사진의 네모, 그림에서의 자리, 배율)
PAN=dict(side=('side',(960,85,1640,930),(4,4),1.0),front=('front',(290,100,1180,1420),(694,4),.72),back=('back',(540,150,1240,1130),(1344,4),.60),top=('top',(1150,300,1700,900),(1344,602),.62),tail=('side',(128,780,262,908),(1774,4),1.0),belly=('side',(700,730,1010,880),(1694,602),1.0),chin=('front',(672,740,884,848),(1774,150),1.0))
FACEP=[(712,338),(778,342),(844,338),(894,366),(928,410),(954,475),(966,550),(960,606),(946,652),(920,704),(898,757),(884,800),(866,846),(778,858),(690,846),(672,800),(658,757),(636,704),(610,652),(596,606),(590,550),(602,475),(628,410),(662,366)]
WHISK=[[(700,838),(856,838),(852,902),(704,902)],[(560,676),(700,676),(700,800),(560,800)],[(996,676),(856,676),(856,800),(996,800)]]      # 턱 밑의 그늘, 수염(흰 줄)이 지나가는 볼
EARF=[[(486,262),(528,250),(566,280),(574,330),(560,386),(530,400),(496,370),(482,320)],[(1086,262),(1040,250),(996,280),(984,330),(998,386),(1030,400),(1070,370),(1088,320)]]
SFACE=[(1566,130),(1580,190),(1572,240),(1558,290),(1550,345),(1540,396),(1540,452),(1566,500),(1604,530),(1640,556),(1800,560),(1800,100)]; SEAR=[(1462,196),(1482,172),(1512,170),(1532,190),(1530,236),(1500,268),(1470,262)]; SLEG=[(1134,835),(1140,752),(1196,742),(1254,772),(1258,930),(1130,930)]
FIX=dict(front=np.exp(-.62*np.array([.50,.40,.27])),back=np.exp(-.30*np.array([.94,.74,.59])),top=np.exp(-.5*np.array([.02,.10,.06])))
def panels():
    """사진 조각들. 털이 아닌 곳(배경, 얼굴, 다리)은 그 옆의 진짜 털 조각으로 메운다(quilt.py): 털 묶음이 어디에 걸려도 털이 보이게"""
    from scipy.ndimage import distance_transform_edt as edt
    out=np.zeros((PH,PW,3),np.float32); has=np.zeros((PH,PW),bool); good=np.zeros((PH,PW),np.uint8)
    for k,(nm,(x0,y0,x1,y1),(X,Y),s) in PAN.items():
        im=cv2.imread(U+VW.FILE[nm]).astype(np.float32); m=(cv2.imread(O+'mask_%s.png'%VW.FILE[nm][:-4],0)>127).astype(np.uint8); cut=np.zeros_like(m); poly=lambda q: cv2.fillPoly(cut,[np.array(q,np.int32)],1)
        if k=='front': poly(FACEP); [poly(q) for q in WHISK]; poly([(200,640),(352,640),(368,714),(386,930),(410,1170),(424,1290),(446,1500),(200,1500)])
        if k=='side': [poly(q) for q in (SFACE,SEAR,SLEG,[(0,0),(985,0),(968,440),(975,500),(990,555),(1008,609),(1022,672),(1035,735),(1040,798),(1020,930),(0,930)])]
        if k=='belly': poly([(0,0),(3000,0),(3000,742),(0,742)])
        if k=='top': poly([(1150,790),(1290,790),(1290,900),(1150,900)])
        if k=='back': poly([(0,2000),(0,560),(600,500),(720,498),(800,520),(880,585),(940,640),(990,760),(1014,900),(1024,1060),(1034,2000)])
        d=edt(m); lum=im.mean(2); sat=im.max(2)-im.min(2); pale=(d<46)&(lum>105)&(sat<34); m=(m>0)&(cv2.dilate(pale.astype(np.uint8),np.ones((5,5),np.uint8))==0); m=m.astype(np.uint8); m=cv2.erode(m,np.ones((3,3),np.uint8),iterations={'tail':1,'belly':3,'chin':2,'side':12}.get(k,6))&(1-cut); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((5,5),np.uint8)); pad=260
        Y0,Y1,X0,X1=max(y0-pad,0),min(y1+pad,im.shape[0]),max(x0-pad,0),min(x1+pad,im.shape[1]); m=m[Y0:Y1,X0:X1]; a=(im[Y0:Y1,X0:X1]/255)**2.2
        if nm in FIX: a=a*FIX[nm].astype(np.float32)
        if k=='tail': a=a*np.array([.50,.53,.60],np.float32)      # (꼬리 술은 사진에서 꼬리 가죽의 십분의 일 밝기다)
        if k=='chin': a=a*np.array([.50,.60,.68],np.float32)      # (해를 받으면 턱수염만 하얗게 타 버린다)
        cr=lambda q: cv2.resize(q[y0-Y0:y1-Y0,x0-X0:x1-X0],None,fx=s,fy=s,interpolation=cv2.INTER_AREA); ok=cr(m.astype(np.float32)); r=quilt.fill(cr(a.astype(np.float32)),ok>.97,*{'tail':(26,9,90),'chin':(34,12,90),'belly':(40,14,160),'top':(56,20,200)}.get(k,(72,26,300))); good[Y:Y+r.shape[0],X:X+r.shape[1]]=(ok*255).astype(np.uint8); out[Y:Y+r.shape[0],X:X+r.shape[1]]=r; has[Y:Y+r.shape[0],X:X+r.shape[1]]=True
    cv2.imwrite(W+'mane_ok.png',good); i=edt(~has,return_distances=False,return_indices=True); return out[i[0],i[1]]
def puv(k,P):
    """모델의 점 -> 갈기 그림의 UV"""
    nm,(x0,y0,x1,y1),(X,Y),s=PAN[k]; q=VW.proj(np.c_[np.abs(P[:,0]) if nm in('side','back') else P[:,0],P[:,1:]],nm)[0]; u=np.clip(q[:,0],x0+3,x1-3); v=np.clip(q[:,1],y0+3,y1-3); return np.c_[(X+(u-x0)*s)/PW,1-(Y+(v-y0)*s)/PH]
# ---- 털 무늬: 여덟 묶음(앞 넷은 빽빽하고 뒤 넷은 성기다). 빨강 = 덮은 정도, 초록 = 밝기
NS=8; SOFT=(3,7)      # SOFT: 뿌리 쪽도 뾰족한 묶음(뿌리가 보이는 곳에)
def strands(w=128,h=512,seed=5,up=3):
    """머리채처럼 뭉친 가닥: 뿌리는 꽉 차고 끝으로 갈수록 갈라져 뾰족해진다. 가닥 안에는 가는 털의 밝고 어두운 줄"""
    rs=np.random.RandomState(seed); A=np.zeros((h,w*NS),np.float32); L=np.zeros((h,w*NS),np.float32); W_,H_=w*up,h*up; Y=(np.arange(H_)+.5)/H_; Xg=(np.arange(W_)+.5)/W_
    from scipy.ndimage import gaussian_filter1d as g1
    for k in range(NS):
        a=np.zeros((H_,W_),np.float32); l=np.full((H_,W_),.5,np.float32); dense=k<4; n=11 if dense else 6; cs=(np.arange(n)+.5)/n*(.80 if dense else .66)+(.10 if dense else .17); od=rs.permutation(n); lk=[]
        for i in od:
            c=cs[i]+rs.randn()*.018; tip=rs.uniform(.70,1.0) if dense else rs.uniform(.56,.99); w0=(rs.uniform(.060,.105) if dense else rs.uniform(.030,.062)); lk.append((c,tip,w0,rs.randn()*.05+(c-.5)*rs.uniform(-.2,.35),rs.uniform(1.2,2.2),rs.uniform(0,6.28),rs.uniform(3,7),rs.uniform(1.0,1.9) if dense else rs.uniform(.75,1.25),float(np.clip(.5+.05*rs.randn(),.35,.65))))
        for i in range(16 if dense else 18): c=rs.uniform(.06,.94); lk.append((c,rs.uniform(.62,1.0),rs.uniform(.006,.013),rs.randn()*.10+(c-.5)*rs.uniform(-.2,.5),rs.uniform(1.2,2.4),rs.uniform(0,6.28),rs.uniform(3,8),3.0,float(np.clip(.55+.08*rs.randn(),.3,.8))))      # 삐져나온 털
        for c,tip,w0,bend,pw,ph,fr,p,g in lk:
            t=Y/tip; r0=rs.uniform(0,.20) if k in SOFT else -1.0; x=c+bend*Y**pw+.012*np.sin(ph+fr*Y)*Y; hw=w0*np.maximum(1-np.clip(t,0,1)**p,0)*(ss(Y,r0,r0+.24) if k in SOFT else 1); d=(Xg[None]-x[:,None])/np.maximum(hw[:,None],1e-5); q=np.clip((1-np.abs(d))*hw[:,None]*W_/1.6,0,1)*(t<1)[:,None]; m=max(int(w0*W_/1.7),3); st=g1(rs.randn(m),.55); st=st/(np.abs(st).max()+1e-6); s_=np.interp((d*.5+.5).clip(0,1),np.linspace(0,1,m),st); v=np.clip(g+.42*s_-.10*np.clip(np.abs(d),0,1)**3,0,1); l=l*(1-q)+v*q; a=np.maximum(a,q)
        A[:,k*w:(k+1)*w]=cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA); L[:,k*w:(k+1)*w]=cv2.resize(l*a,(w,h),interpolation=cv2.INTER_AREA)
    M=A>.10; L=np.where(M,L/np.maximum(A,.05),0); from scipy.ndimage import distance_transform_edt as edt; i=edt(~M,return_distances=False,return_indices=True); L=np.clip(L[i[0],i[1]],0,1); return np.stack([np.zeros_like(A),L,A],-1)      # (OpenCV는 BGR: 빨강이 A)
# ---- 덩어리의 기울기와 뼈의 몫
_SK={}
def skindist(P):
    """살갗까지의 거리(안쪽이 음수): 가까운 점 여섯의 접평면으로 어림한다"""
    if not _SK: m=np.load(W+'mid.npz'); v,f=m['V'].astype(float),m['F']; n=rast.normals(v,f); _SK['v'],_SK['n']=np.r_[v,v*(-1,1,1)],np.r_[n,n*(-1,1,1)]; _SK['t']=cKDTree(_SK['v'])
    d,i=_SK['t'].query(P,k=6,workers=4); w=1/(d**2+1e-6); w/=w.sum(1,keepdims=True); return (((P[:,None]-_SK['v'][i])*_SK['n'][i]).sum(2)*w).sum(1)
def both(P,k=.024): a=MH.hull(*P.T); b=skindist(P); h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)      # (둘을 부드럽게 잇는다: 털 끝이 등과 어깨에 얹힌다)
def grad(P,f=MH.hull,h=.003):
    f=(lambda q: MH.hull(*q.T)) if f is MH.hull else f; I=np.eye(3)*h; n=len(P); q=np.concatenate([P+I[k] for k in range(3)]+[P-I[k] for k in range(3)]); v=f(q).reshape(6,n); return nz((v[:3]-v[3:]).T)
class Hull:
    def skd(o,P): d,i=o.t.query(P); return o.sk[i]
    def __init__(o):
        d=np.load(W+'hull.npz'); V,F=d['V'],d['F']; f,e=WT.simp(V,F,26000); f,u,v=WT.compact(f,V); h=v[:,0]>=-1e-9; o.V,o.F=v,f; o.N=grad(v); m=np.load(W+'mid.npz'); bv,bw=m['V'].astype(float),m['W'].astype(float); from pose import mirror; mv,_,mw=mirror(bv,m['F'],bw); o.mw0=mw; mw=mw.copy()
        for sd in('_l','_r'):      # 다리의 몫은 어깨뼈와 가슴으로: 갈기는 걸을 때 다리를 따라 접히지 않는다
            for b in('hum','elb','fore','wri','paw','toe'): mw[:,IX['scap'+sd]]+=mw[:,IX[b+sd]]*.45; mw[:,IX['chest']]+=mw[:,IX[b+sd]]*.55; mw[:,IX[b+sd]]=0
            for b in('ear','lidu','lidl','lip'): mw[:,IX['head']]+=mw[:,IX[b+sd]]; mw[:,IX[b+sd]]=0
        for b in('tong1','tong2'): mw[:,IX['head']]+=mw[:,IX[b]]; mw[:,IX[b]]=0
        k=.55*ss(np.abs(mv[:,0]),.070,.125); mw[:,IX['head']]+=mw[:,IX['jaw']]*k; mw[:,IX['jaw']]*=1-k      # 턱 밑의 털은 턱을 그대로 따라간다(아니면 벌린 입 안에 목의 털이 보인다)
        o.mw=mw; o.mt=t=cKDTree(mv); dd,ii=t.query(v,k=24,workers=4); w=np.exp(-((dd-dd[:,:1])/.035)**2); w/=w.sum(1,keepdims=True); T=(mw[ii]*w[...,None]).sum(1); o.W=WT.smooth(v,f,T,np.full(len(v),.055)); o.t=cKDTree(v); o.sk=skindist(v); o.sv,o.sn,o.sw=mv,np.r_[rast.normals(bv,m['F']),rast.normals(bv,m['F'])*(-1,1,1)][:len(mv)] if len(mv)==2*len(bv) else rast.normals(mv,mirror(bv,m['F'],bw)[1]),o.mw0; o.ear0=np.array(B.EAR['c'],float)
    def weights(o,P,k=8): d,i=o.t.query(P,k=k,workers=4); w=1/(d**2+4e-5); w/=w.sum(1,keepdims=True); return (o.W[i]*w[...,None]).sum(1)
    def skin(o,P,k=6): d,i=o.mt.query(P,k=k,workers=4); w=1/(d**2+1e-5); w/=w.sum(1,keepdims=True); return (o.mw0[i]*w[...,None]).sum(1)
def flow(P,N):
    """겉면을 따라가는 결(3차원)"""
    s=FL.field('side'); f=FL.field('front'); u,v=side_uv(P[:,2],P[:,1],np.abs(P[:,0])); a=rast.samp(s,np.c_[u,v]); q=VW.proj(P,'front')[0]; b=rast.samp(f,q); vs=np.c_[np.zeros(len(P)),-a[:,1],a[:,0]]; vf=np.c_[b[:,0],-b[:,1]*.95,np.zeros(len(P))]; t=lambda v: nz(v-N*(v*N).sum(1,keepdims=True)); vs,vf=t(vs),t(vf); ws=np.abs(N[:,:1])**1.5+.12; wf=np.maximum(N[:,2:],0)**1.5*(P[:,2:]>.55); return nz(t(vs*ws+vf*wf*1.15))
def length(P,N):
    x,y,z=np.abs(P[:,0]),P[:,1],P[:,2]; L=np.full(len(P),.225); u=ss(y,1.18,1.50); L=L*(1-u)+.150*u; L=L*(1-ss(z,.86,1.00)*.46); L=np.where(y<.80,np.maximum(L,.21),L); return L*(1-.34*ss(.36-z,0,.14))
class Cards:
    def __init__(o): o.V=[];o.N=[];o.U=[];o.S=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,P,Nr,Sd,w,Uv,k,Wt,tone,t,bare=False):
        """P (장, 마디, 3): 가운데 줄, Sd: 옆, w: 반폭(장, 마디), Uv: 사진(장, 마디, 2, 2), k: 털 무늬 번호, t: 길이를 따라 0~1"""
        c,m=P.shape[:2]; V=np.stack([P-Sd*w[...,None],P+Sd*w[...,None]],2); o.V.append(V.reshape(-1,3)); o.N.append(np.repeat(Nr[:,:,None],2,2).reshape(-1,3)); o.U.append(Uv.reshape(-1,2)); e=np.array([.03,.97]); s=np.stack([np.broadcast_to((k[:,None,None]+e[None,None,:])/NS,(c,m,2)),np.broadcast_to(1-t[...,None],(c,m,2))],-1); o.S.append(s.reshape(-1,2)); o.W.append(np.repeat(Wt[:,:,None],2,2).reshape(-1,NB)); q=np.zeros((c,m,2,4)); q[...,0]=tone[:,None,None]; q[...,1]=1 if bare else np.clip(t,0,1)[...,None]; q[...,2]=np.clip(t,0,1)[...,None]; q[...,3]=1; o.M.append(q.reshape(-1,4))
        i=np.arange(c*m*2).reshape(c,m,2)+o.n; a,b,d,e_=i[:,:-1,0],i[:,:-1,1],i[:,1:,1],i[:,1:,0]; o.F.append(np.r_[np.stack([a,b,d],-1).reshape(-1,3),np.stack([a,d,e_],-1).reshape(-1,3)]); o.n+=c*m*2
    def done(o): return dict(V=np.concatenate(o.V),N=nz(np.concatenate(o.N)),U=np.concatenate(o.U),S=np.concatenate(o.S),W=np.concatenate(o.W),M=np.concatenate(o.M)),np.concatenate(o.F)
_OK=[]
def pick(X,NN,rng,Sd=None):
    """장마다 어느 사진을 입을지: 그 장의 면을 마주 보고 찍은 사진으로(비스듬히 찍힌 것은 줄무늬로 늘어진다), 그 사진에 정말 털이 있는 곳을 조금 더 좋아한다"""
    if not _OK: _OK.append(cv2.imread(W+'mane_ok.png',0).astype(np.float32)/255)
    m=X.shape[1]//2; P,N=X[:,m],nz(NN.mean(1)); z=P[:,2]; C_=N if Sd is None else nz(np.cross(np.gradient(X,axis=1),Sd)).mean(1); C_=C_*np.where((C_*N).sum(1,keepdims=True)<0,-1,1); f=lambda q: np.stack([np.abs(q[:,0]),VW.FACE['front'](q),-q[:,2],q[:,1]],1); a,b=f(N),f(C_); b=np.abs(b); c=(a*.45+b*.55)*np.array([1.0,1.14,.95,.86])-np.stack([-.18*(z<.72),1.5*(z<.50)+.4*(P[:,1]>1.60),1.0*(z>.62),1.0*(z>.80)],1)+rng.randn(len(P),4)*.02
    for j,k in enumerate(('side','front','back','top')):
        o=0
        for i in range(1,X.shape[1]): u=puv(k,X[:,i]); o=o+rast.samp(_OK[0],np.c_[u[:,0]*PW-.5,(1-u[:,1])*PH-.5])[:,0]
        c[:,j]-=(.08 if k=='front' else .30)*(1-o/(X.shape[1]-1))
    return np.array(['side','front','back','top'])[c.argmax(1)]
def clear(X):
    """귀 앞을 가로지르지 않는 털"""
    q=X[:,1:].reshape(-1,3); return (MH.socket(*q.T,r=(.066,.070,.066))>0).reshape(len(X),-1).all(1)
def scatter(H,rng,num,ok,dens=None,even=.62):
    """덩어리 위에 고르게 뿌린 점: 가까운 이웃이 있는 점은 버린다"""
    a,b,c=(H.V[H.F[:,k]] for k in range(3)); A=np.linalg.norm(np.cross(b-a,c-a),axis=1); m=(a+b+c)/3; A=A*ok(m)*(1 if dens is None else dens(m)); f=rng.choice(len(A),num*7,p=A/A.sum()); r=rng.rand(num*7,2); q=np.sqrt(r[:,:1]); P=a[f]*(1-q)+b[f]*(q*(1-r[:,1:]))+c[f]*(q*r[:,1:]); rad=np.sqrt(A.sum()/num)*even*np.sqrt(1/np.maximum(1 if dens is None else dens(P),.2)); keep=np.ones(len(P),bool); t=cKDTree(P); rad=np.broadcast_to(rad,len(P))
    for i in range(len(P)):
        if keep[i]: q=[j for j in t.query_ball_point(P[i],rad[i]) if j>i]; keep[q]=False
    return P[keep][:num]
def walk(P,L,seg,d0,e,rng,way=None,field=both,wob=.20,sag=.10,hang=True,low=None,out=.62):
    """뿌리 P에서 결을 따라 걸어간 가운데 줄과 겉면의 방향. d0: 뿌리가 겉보다 얼마나 깊은가, e: 끝이 얼마나 뜨는가"""
    n=len(P); d0=np.broadcast_to(d0,n); way=flow if way is None else way; p=P-grad(P,field)*field(P)[:,None]; N=grad(p,field); X=[p-N*d0[:,None]]; NN=[N]; low=.36+.13*rng.rand(n) if low is None else np.full(n,low); wb=rng.randn(n)*wob; ph=rng.uniform(0,6.28,n)
    for k in range(1,seg+1):
        nr=grad(p,field); f=way(p,nr); sd=np.cross(nr,f); f=nz(f+sd*(wb*(k/seg)+.10*np.sin(ph+k*1.7))[:,None]); free=ss(-nr[:,1],.18,.55)*(p[:,1]<1.02) if hang else np.zeros(n); f=nz(f*(1-free[:,None])+np.array([0,-1.0,0])*free[:,None]+np.array([0,-sag,0])); st=(L/seg)*np.clip((p[:,1]-low)/.10,.16,1); p=p+f*st[:,None]; h=field(p); p=p-nr*(h*(1-free))[:,None]; q=k/seg; li=-d0*(1-ss(q,.0,out))+e*q**2; g=grad(p,field); X.append(p+g*(li*(1-free))[:,None]); NN.append(nz(g+NN[-1]*.5))
    X=np.stack(X,1); Y=X.copy()
    for _ in range(2): Y[:,1:-1]=Y[:,1:-1]*.5+(Y[:,:-2]+Y[:,2:])*.25
    return Y,np.stack(NN,1)
def calm(X,lim=.25): D=nz(np.diff(X,axis=1)); return (D[:,1:]*D[:,:-1]).sum(2).min(1)>lim if X.shape[1]>2 else np.ones(len(X),bool)
_SD={}
def trim(X,NN,rng,lim=.42):
    """옆과 앞 사진의 윤곽 밖으로 나가는 털은 거기서 끝나게 줄인다(조금씩 다르게 삐져나온다). 너무 짧아지면 버린다"""
    from scipy.ndimage import distance_transform_edt as edt
    if not _SD:
        for k in('side','front'): m=cv2.imread(O+'mask_%s.png'%VW.FILE[k][:-4],0)>127; _SD[k]=cv2.GaussianBlur((edt(~m)-edt(m)).astype(np.float32),(0,0),2.5)
    n,m=X.shape[:2]; f=np.linspace(0,1,25); g=np.linspace(0,1,m); j=np.clip((f*(m-1)).astype(int),0,m-2); a=(f*(m-1)-j)[None,:,None]; Y=X[:,j]*(1-a)+X[:,j+1]*a; q=Y.reshape(-1,3); tc=np.ones(n)
    for k,al in(('side',5.0),('front',8.0)):
        p=VW.proj(np.c_[np.abs(q[:,0]),q[:,1:]] if k=='side' else q,k)[0]; d=rast.samp(_SD[k],p)[:,0].reshape(n,-1); h_,w_=_SD[k].shape; ins=((p[:,0]>2)&(p[:,0]<w_-3)&(p[:,1]>2)&(p[:,1]<h_-3)).reshape(n,-1); o=(d>(al+16*rng.rand(n)**2)[:,None]+(62*ss(q[:,1],1.34,1.48)*ss(q[:,2],.10,.34)).reshape(n,-1))&ins&(f>.12); t=np.where(o.any(1),f[o.argmax(1)],1.0); tc=np.minimum(tc,t)
    e=g[None]*tc[:,None]*(m-1); j=np.clip(e.astype(int),0,m-2); a=(e-j)[...,None]; i=np.arange(n)[:,None]; return X[i,j]*(1-a)+X[i,j+1]*a,nz(NN[i,j]*(1-a)+NN[i,j+1]*a),tc>lim
def sides(X,NN,rng,roll=.36): D=np.gradient(X,axis=1); S=nz(np.cross(NN,D)); r=rng.randn(len(X))*roll; Bn=nz(np.cross(D,S)); return nz(S*np.cos(r)[:,None,None]+Bn*np.sin(r)[:,None,None])
def widths(n,seg,wid,rng,lo=.75,hi=1.25): t=np.broadcast_to(np.linspace(0,1,seg+1),(n,seg+1)); return t,wid*.5*rng.uniform(lo,hi,n)[:,None]*(.82+.33*np.sin(np.pi*np.clip(t*1.1,0,1)))*(1-.48*t**3)      # (끝으로 갈수록 모여 뾰족한 털 뭉치)
def tile(C,H,rng,num,wid,seg,layers,lift=1.0):
    """갈기: 덩어리 위에 뿌리를 고르게 뿌리고 결을 따라 걸어간다"""
    near=lambda m: 1+.8*ss(m[:,2],.80,1.00)+.9*ss(m[:,1],1.36,1.54); P=scatter(H,rng,num,lambda m: H.skd(m)>-.012,near); n=len(P); N=grad(P); L=length(P,N)*rng.uniform(.80,1.18,n); P=P-flow(P,N)*L[:,None]*.30; ly=np.arange(n)%len(layers); d0=np.array(layers)[ly]; N=grad(P,both); top=ss(P[:,1],1.42,1.56)*ss(P[:,2],.62,.86); e=(.004+.018*rng.rand(n)+(.020+.050*rng.rand(n))*top)*lift
    X,NN=walk(P,L,seg,d0,e,rng); k=calm(X); X,NN,kt=trim(X,NN,rng); k&=kt&clear(X); X,NN,P,N=X[k],NN[k],P[k],N[k]; n=len(X); t,w=widths(n,seg,wid,rng); hk=H.skd(P); rim=ss(-hk,-.085,-.030)*ss(-P[:,2],-.70,-.58); w=w*(np.where(P[:,2]>.93,.78,1)*(1-.45*rim))[:,None]*(1-(.55+.3*rim)[:,None]*t**1.6); kd=rng.choice([0,1,2,4,5,6],n) if len(layers)>1 else rng.randint(0,3,n); kd=np.where(rng.rand(n)<rim,rng.randint(4,NS,n),kd); S=sides(X,NN,rng); put(C,H,rng,X,NN,S,w,t,pick(X,NN,rng,S),kd)
def hem(C,H,rng,num,wid,seg):
    """얼굴 가장자리: 짧은 털에서 갈기로 넘어가는 줄. 뿌리는 살갗에"""
    V=H.sv; h=MH.hull(*V.T); fh=ss(V[:,1],1.34,1.42); k=np.where((h>-.010)&(h<.014+.034*fh)&(V[:,1]>1.00)&(V[:,2]>.86)&(np.linalg.norm((V-H.ear0)*(1,1,1),axis=1)>.055)&(np.linalg.norm((V-H.ear0*(-1,1,1)),axis=1)>.055))[0]; c_=rng.choice(k,min(num*8,len(k)),replace=False); P=V[c_]; keep=np.ones(len(P),bool); t=cKDTree(P)
    for i in range(len(P)):
        if keep[i]: q=[j for j in t.query_ball_point(P[i],.0115 if num>150 else .024) if j>i]; keep[q]=False
    k=c_[keep][:num]; P=V[k]; n=len(P); L=rng.uniform(.060,.105,n)*(1-.52*ss(h[k],.008,.046)); N=grad(P,both); X,NN=walk(P,L,seg,.002,.006+.010*rng.rand(n),rng,hang=False,out=.3); t,w=widths(n,seg,wid,rng); W0=H.skin(P); Wt=np.stack([W0*(1-q)+H.weights(X[:,i])*q for i,q in enumerate(np.linspace(0,1,seg+1)**1.3)],1); S=sides(X,NN,rng,.25); put(C,H,rng,X,NN,S,w,t,pick(X,NN,rng,S),rng.choice(SOFT,n),Wt,(.003,.006),True)
def beard(C,H,rng,num,wid,seg,k=1.0):
    """턱수염: 아랫입술에서 한 손가락 아래부터 부챗살로 흘러내리는 흰 털. 입술 가까이는 짧고 턱 끝이 길다. 색은 사진의 흰 수염을 뿌리에서 끝까지 눌러 담는다(수염 밖의 갈기 색이 끝에 묻지 않게)"""
    V=H.sv; N=H.sn; dn=B.lipy(V[:,0],V[:,2])-V[:,1]; q=np.where((dn>.014)&(V[:,1]<1.137)&(V[:,2]>1.130)&(V[:,2]<1.31)&(np.abs(V[:,0])<.062)&(N[:,1]<.55)&(H.sw[:,IX['jaw']]>.6))[0]; i=rng.choice(q,min(num*3,len(q)),replace=False); t_=cKDTree(V[i]); keep=np.ones(len(i),bool); gap=.0042 if num>120 else .009
    for a_ in range(len(i)):
        if keep[a_]: w_=[b_ for b_ in t_.query_ball_point(V[i[a_]],gap) if b_>a_]; keep[w_]=False
    i=i[keep][:num]; P=V[i]; n=len(P); d=nz(np.c_[P[:,0]*(8.5 if k>.8 else 5.2)+.12*rng.randn(n),np.full(n,-1.0),(P[:,2]-1.232)*1.6+.08*rng.randn(n)]); up=ss(dn[i],.012,.046); L=(.014+.019*rng.rand(n))*(.62+.62*up)*k*(1-.30*ss(np.abs(P[:,0]),.034,.062)); t,w=widths(n,seg,wid,rng); a=nz(N[i]*.30+d*.9); X=np.stack([P-N[i]*.0016+(a*(1-q_)+d*q_)*(L*q_)[:,None] for q_ in t[0]],1); NN=np.repeat(nz(N[i]*.45+np.array([0,.40,.75]))[:,None],seg+1,1); S=sides(X,nz(np.repeat(nz(N[i]+np.array([0,.2,.6]))[:,None],seg+1,1)),rng,.6); m=seg+1
    r=VW.proj(P,'front')[0]; u0=r[:,0].clip(690,866); low=836-34*((u0-778)/92)**2; v0=np.minimum(r[:,1].clip(752,900),low-34)-rng.uniform(0,14,n); wq=np.stack([-w,w],-1)*1160*.75; Uv=np.zeros((n,m,2,2)); nm,(x0,y0,x1,y1),(X_,Y_),s_=PAN['chin']; Uv[...,0]=(X_+(u0[:,None,None]+(u0-778)[:,None,None]*.10*t[...,None]+wq-x0).clip(3,x1-x0-3)*s_)/PW; Uv[...,1]=1-(Y_+((v0[:,None]+(low-v0)[:,None]*t)-y0).clip(3,y1-y0-3)*s_)[...,None]/PH
    side=ss(np.abs(P[:,0]),.022,.058)*.22+ss(1.250-P[:,2],0,.075)*.20; tn=np.clip(.10+.06*up-side+.12*rng.randn(n),.0,.6); Wt=np.repeat(H.skin(P)[:,None],m,1); c=np.arange(n)%3==0; C.add(X[c],NN[c],S[c],w[c]*(1-.8*t[c]**1.4),Uv[c],rng.choice([4,5,6],c.sum()),Wt[c],tn[c],t[c],True); f=6 if num>250 else 3 if num>60 else 2
    r=lambda a: np.repeat(a,f,0); q=n*f; X=r(X)*1.0; j=rng.randn(q,2)*.0032; e=rng.randn(q,2)*.0075; D_=nz(np.gradient(X,axis=1)); S_=nz(np.cross(r(NN),D_)); tt=r(t); X=X+S_*(j[:,:1]*(1-.5*tt)+e[:,:1]*tt**1.5)[...,None]+r(NN)*(np.abs(j[:,1:])*.6+e[:,1:]*.5*tt**1.5)[...,None]; X=X[:,:1]+(X-X[:,:1])*rng.uniform(.85,1.45,q)[:,None,None]; ww=.0011*rng.uniform(.7,1.4,q)[:,None]*(1-.93*tt**1.5)*(1 if num>250 else 1.9 if num>60 else 3.2); Uv=r(Uv.mean(2,keepdims=True).repeat(2,2)); b=len(C.S); C.add(X,r(NN),sides(X,r(NN),rng,.7),ww,Uv,np.zeros(q),r(Wt),np.clip(r(tn)+.10+.16*rng.randn(q),0,.9),tt,True); C.S[b][:]=-1.0
def ears(C,H,rng,num,wid,seg):
    """귀 안쪽 가장자리에서 바깥으로 귓구멍을 덮는 털"""
    one=lambda v: v/np.linalg.norm(v); c,u,o,r=(np.array(B.EAR[k],float) for k in('c','up','open','r')); u=one(u); o=one(o-u*(o@u)); b=np.cross(u,o)
    for sg in(1,-1):
        n=num; f=rng.uniform(-.7,1.75,n); rim=c-b*np.cos(f)[:,None]*r[0]*.92-u*np.sin(f)[:,None]*r[1]*.92+o*rng.uniform(.000,.018,n)[:,None]; d=nz(b*(.9+.3*rng.rand(n))[:,None]+u*(.10+.75*np.sin(f)+.25*rng.randn(n))[:,None]+o*(.30+.25*rng.rand(n))[:,None]); L=rng.uniform(.045,.082,n); t,w=widths(n,seg,wid,rng); X=np.stack([rim+d*(L*q)[:,None]-o*.018*q*q+np.array([0,-.010,0])*q*q for q in t[0]],1); NN=np.tile(one(o+np.array([0,.3,0])),(n,seg+1,1)); X=X*(sg,1,1); NN=NN*(sg,1,1); W=np.zeros((n,seg+1,NB)); e=np.clip((np.sin(-f)*.5+.55),0,1)[:,None]*(.45+.55*t); W[...,IX['ear_l' if sg>0 else 'ear_r']]=e; W[...,IX['head']]=1-e; put(C,H,rng,X,NN,sides(X,NN,rng,.4),w,t,np.full(n,'front'),rng.choice(SOFT,n),W,(.004,.006),True)
def belly(C,H,rng,num,wid,seg):
    """배 밑: 사진에는 살에 붙은 어두운 털 띠(가죽 그림에 있음)와 그 아래로 늘어진 가는 몇 올뿐이다"""
    V,N=H.sv,H.sn; q=np.where((N[:,1]<-.80)&(np.abs(V[:,0])<.060)&(V[:,2]>-.24)&(V[:,2]<.26)&(V[:,1]>.40)&(V[:,1]<.75))[0]; i=rng.choice(q,num,replace=False); P=V[i]; n=num; d=nz(np.c_[P[:,0]*1.4+.10*rng.randn(n),np.full(n,-.80),np.full(n,-.45)+.25*rng.randn(n)]); L=.030+.050*rng.rand(n)**1.4; t=np.linspace(0,1,seg+1)[None]
    X=np.stack([P-N[i]*.003+nz(d*(1-.5*q_)+np.array([0,-.45*q_,.16*q_])*1.0)*(L*q_)[:,None] for q_ in t[0]],1); NN=np.repeat(nz(N[i]*.4+np.c_[np.sign(P[:,0]),np.zeros(n),np.zeros(n)]*.8)[:,None],seg+1,1); wisps(C,H,rng,X,NN,np.repeat(H.skin(P)[:,None],seg+1,1),np.full(n,'belly'),wid,.0050,.0024,.2)
def outside(X,d=.004):
    """살 속으로 들어간 마디를 살갗 밖 d까지 밀어낸다"""
    q=X.reshape(-1,3).copy()
    for _ in range(3): s=skindist(q); k=s<d; q[k]+=grad(q[k],skindist)*(d-s[k])[:,None] if k.any() else 0
    return q.reshape(X.shape)
def elbow(C,H,rng,num,wid,seg):
    """팔꿈치 뒤의 소용돌이: 뒤로 말려 나갔다가 아래로 흘러내려 끝이 휘는 검은 털(옆 사진의 1050~1136, 720~920)"""
    V,N=H.sv,H.sn; u,v=side_uv(V[:,2],V[:,1],np.abs(V[:,0])); k=np.where((u>1088)&(u<1140)&(v>716)&(v<822)&(N[:,0]*np.sign(V[:,0])>.15)&(np.abs(V[:,0])>.10))[0]; i=rng.choice(k,min(num,len(k)),replace=False); P=V[i]; n=len(P); sx=np.sign(P[:,0]); a0=np.radians(rng.uniform(165,222,n)); a1=np.radians(rng.uniform(236,318,n)); L=rng.uniform(.090,.205,n); t,w=widths(n,seg,wid,rng); w=w*(1-.85*t**1.3); p=P-N[i]*.004; X=[p]
    for j in range(1,seg+1): q=(j-.5)/seg; a=a0+(a1-a0)*q**.8; p=p+np.c_[sx*(.34*(1-q)**2-.10*q),np.sin(a),np.cos(a)]*(L/seg)[:,None]; X.append(p)
    X=np.stack(X,1); X[:,1:]=outside(X[:,1:],.005); NN=np.repeat(nz(np.c_[sx,np.full(n,.15),np.full(n,-.25)])[:,None],seg+1,1); put(C,H,rng,X,NN,sides(X,NN,rng,.5),w,t,np.full(n,'side'),rng.choice([3,5,6,7],n),np.repeat(H.skin(P)[:,None],seg+1,1),(.008,.014),True); g=rng.rand(n)<.45; wisps(C,H,rng,X[g],NN[g],np.repeat(H.skin(P[g])[:,None],seg+1,1),np.full(g.sum(),'side'),(5,2)[num<60],.0080,.0040)
def wisps(C,H,rng,X,NN,Wt,pn,k,r0,wid,tip=.30,bend=.35):
    """묶음의 가운데 줄 X마다 가는 털 k올: 뿌리는 r0만큼 흩어지고 끝으로 갈수록 모인다. 무늬로 오려 내지 않고 뾰족한 띠 그대로라서 테두리가 매끈하다"""
    n,m=X.shape[:2]; X=np.repeat(X,k,0); NN=np.repeat(NN,k,0); Wt=np.repeat(Wt,k,0); pn=np.repeat(pn,k); N_=n*k; D=nz(np.gradient(X,axis=1)); S=nz(np.cross(NN,D)); t=np.broadcast_to(np.linspace(0,1,m),(N_,m)); a=rng.randn(N_,2)*(.6,.35)*r0; g=(1-(1-tip)*t)+bend*rng.randn(N_,1)*t**2; e=rng.randn(N_,1)*r0*.8*t**2; X=X+S*(a[:,:1]*g+e)[...,None]+nz(NN)*(np.abs(a[:,1:])*g)[...,None]
    c=rng.uniform(.72,1.0,N_)[:,None]; q=c*np.linspace(0,1,m)[None]*(m-1); j=np.clip(q.astype(int),0,m-2); f=(q-j)[...,None]; i=np.arange(N_)[:,None]; X=X[i,j]*(1-f)+X[i,j+1]*f; w=wid*.5*rng.uniform(.6,1.4,N_)[:,None]*(1-.94*t**1.5)
    Sd=sides(X,NN,rng,.6); Uv=np.zeros((N_,m,2,2))
    for p in np.unique(pn): h=pn==p; u=puv(p,X[h].reshape(-1,3)).reshape(-1,m,2); Uv[h,:,0]=u; Uv[h,:,1]=u
    b=len(C.S); C.add(X,NN,Sd,w,Uv,np.zeros(N_),Wt,np.clip(.55+.25*rng.randn(N_),.05,1),t,False); C.S[b][:]=-1.0
def strays(C,H,rng,num,k,seg):
    """갈기 겉에 흩어진 가는 털: 뒤 끝과 아래 끝, 정수리에 더 많이"""
    ok=lambda m: H.skd(m)>-.010
    def dens(m): h=H.skd(m); return .55+1.6*((h<.040)&(m[:,2]<.66)&(m[:,1]<1.42))+1.1*(m[:,1]<.84)+.5*(m[:,1]>1.46)
    P=scatter(H,rng,num,ok,dens,.55); n=len(P); L=rng.uniform(.10,.215,n)*(1-.35*ss(P[:,1],1.05,1.40)); P=P-flow(P,grad(P))*L[:,None]*.30; X,NN=walk(P,L,seg,.004*rng.rand(n),.008+.022*rng.rand(n)**2,rng,wob=.45,out=.35); g=calm(X,.1); X,NN,kt=trim(X,NN,rng); g&=kt&clear(X); X,NN=X[g],NN[g]; wisps(C,H,rng,X,NN,H.weights(X.reshape(-1,3)).reshape(len(X),seg+1,NB),pick(X,NN,rng),k,.0085,.0042)
def fringe(C,H,rng,num,wid,seg):
    """갈기의 뒤 끝과 아래 끝: 몸 위로 흩어지고 가슴 밑으로 늘어지는 가는 털. 넓은 묶음의 끝이 뭉툭하게 잘려 보이지 않게"""
    def ok(m): k=H.skd(m); return ((k>-.010)&(k<.040)&(m[:,2]<.66)&(m[:,1]<1.42))|((k>-.004)&(m[:,1]<.86))
    P=scatter(H,rng,num,ok,None,.55); n=len(P); L=rng.uniform(.085,.190,n)*(1-.35*ss(P[:,1],1.05,1.40)); P=P-flow(P,grad(P))*L[:,None]*.35; X,NN=walk(P,L,seg,.006*rng.rand(n),.006+.016*rng.rand(n)**2,rng,wob=.42,out=.35); k=calm(X,.1); X,NN,kt=trim(X,NN,rng); k&=kt&clear(X); X,NN,P=X[k],NN[k],P[k]; n=len(X); t,w=widths(n,seg,wid,rng,.6,1.4); w=w*(1-.85*t**1.3); S=sides(X,NN,rng,.45); put(C,H,rng,X,NN,S,w,t,pick(X,NN,rng,S),rng.choice([3,4,5,6,7],n))
def tuft(C,H,rng,num,wid,seg):
    """꼬리 끝의 술"""
    T=B.tail_line(); q=np.c_[np.zeros(len(T)),T[:,1],T[:,0]]; s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]; at=rng.uniform(s[-1]-.150,s[-1]-.004,num); P=np.stack([np.interp(at,s,q[:,k]) for k in range(3)],1); r=np.interp(at,s,T[:,2]); D=nz(np.stack([np.interp(at+.01,s,q[:,k],right=q[-1,k]+(q[-1,k]-q[-2,k])/(s[-1]-s[-2])*.01) for k in range(3)],1)-P+1e-9); f=rng.uniform(0,2*np.pi,num); a=np.array([1.0,0,0]); b=np.cross(D,a); R=a*np.cos(f)[:,None]+b*np.sin(f)[:,None]; L=np.where(at>s[-1]-.045,.060+.115*rng.uniform(0,1,num)**1.6,rng.uniform(.075,.120,num)); t,w=widths(num,seg,wid,rng); w=w*(1-.30*t**2); n=num; B_=rng.uniform(.010,.040,num)      # (눈물방울 모양: 가운데가 통통하고 끝은 가운데의 긴 털 몇 가닥으로 뾰족하다)
    X=np.stack([P+R*(r*.8*(1-.85*q_*q_)+B_*np.sin(np.pi*min(q_*1.05,1)))[:,None]+(D*(1-.12*q_)+np.array([0,-.22*q_,0]))*(L*q_)[:,None] for q_ in t[0]],1); NN=np.repeat(nz(R+np.array([0,.2,0]))[:,None],seg+1,1); put(C,H,rng,X,NN,sides(X,NN,rng,.4),w,t,np.full(n,'tail'),rng.randint(0,NS,n),np.repeat(H.skin(P)[:,None],seg+1,1),(.01,.02))
PIC=[]
def stained(X,Uv):
    """갈기 아랫단에서 사진 속 앞다리의 밝은 색이 묻은 묶음(검은 털 사이의 주황 줄): 둘레보다 훨씬 밝으면 뺀다"""
    low=(X[:,:,1].mean(1)<.70)&(X[:,:,2].mean(1)>.25)
    if low.sum()<12: return np.zeros(len(X),bool)
    if not PIC: PIC.append((cv2.GaussianBlur(cv2.imread(W+'mane.png').astype(np.float32),(0,0),2.0)/255)**2.2)
    c=PIC[0]; u=Uv.mean(2)[:,1:]; q=c[np.clip(((1-u[...,1])*c.shape[0]).astype(int),0,c.shape[0]-1),np.clip((u[...,0]*c.shape[1]).astype(int),0,c.shape[1]-1)]; r=q[...,2].max(1); return low&(r>3.2*np.median(r[low]))
def put(C,H,rng,X,NN,Sd,w,t,pn,k,Wt=None,off=(.0025,.004),bare=False):
    n,m=X.shape[:2]; Uv=np.zeros((n,m,2,2)); D=nz(np.gradient(X,axis=1)); j=rng.randn(n,1,1)*off[0]*Sd+rng.randn(n,1,1)*off[1]*D
    for p in np.unique(pn):
        q=pn==p
        for s,sg in enumerate((-1,1)): Uv[q,:,s]=puv(p,(X[q]+j[q]+Sd[q]*sg*w[q][...,None]).reshape(-1,3)).reshape(-1,m,2)
    if Wt is None: Wt=H.weights(X.reshape(-1,3)).reshape(n,m,NB)
    ok=~stained(X,Uv)
    if not ok.all(): X,NN,Sd,w,Uv,k,Wt,t=[np.asarray(a)[ok] for a in (X,NN,Sd,w,Uv,k,Wt,t)]; n=len(X)
    C.add(X,NN,Sd,w,Uv,np.asarray(k),Wt,np.clip(.5+.10*rng.randn(n),.05,.95),t,bare)
def blob(H,nt):
    """털 밑의 덩어리: 살 속에 깊이 묻힌 면은 버린다"""
    V=H.V-H.N*.014; F=H.F[(H.sk[H.F]>-.020).any(1)]; f,e=WT.simp(V,F,nt,.05,None,np.c_[H.N],np.array([.3]*3),0); f,u,v,n,w=WT.compact(f,V,H.N,H.W); c=v[f].mean(1); g=nz(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])); pn=pick(np.repeat(c[:,None],3,1),np.repeat(g[:,None],3,1),np.random.RandomState(1)); D=dict(V=[],N=[],U=[],S=[],W=[],M=[]); Fo=[]; o=0
    for p in np.unique(pn): q=f[pn==p]; k,i=np.unique(q,return_inverse=True); m=len(k); D['V'].append(v[k]); D['N'].append(n[k]); D['U'].append(puv(p,v[k])); D['S'].append(np.full((m,2),-1.0)); D['W'].append(w[k]); D['M'].append(np.tile([.5,.30,0,0],(m,1))); Fo.append(i.reshape(-1,3)+o); o+=m
    return {k:np.concatenate(v) for k,v in D.items()},np.concatenate(Fo)
def join(a,b): n=len(a[0]['V']); return {k:np.concatenate([a[0][k],b[0][k]]) for k in a[0]},np.r_[a[1],b[1]+n]
def tuftset(H,rng,k,male): C=Cards(); f=lambda a: max(int(a*k),4); seg=4 if k>.5 else 2; g=1/np.sqrt(k); ears(C,H,rng,f(64),.013*g,seg); tuft(C,H,rng,f(150 if male else 96),.022*g,seg+(k>.5)); beard(C,H,rng,f(330 if male else 120),.013*g,max(seg-1,2),1.0 if male else .55); return C
if __name__=='__main__':
    import time; t0=time.time()
    if 'pics' in sys.argv or not os.path.exists(W+'mane.png'): out=(np.clip(panels(),0,1)**(1/2.2)*255+.5).astype(np.uint8); cv2.imwrite(W+'mane.png',out); st=(strands()*255+.5).clip(0,255).astype(np.uint8); cv2.imwrite(W+'strands.png',st); print('그림 %.1fs'%(time.time()-t0))
    H=Hull(); print('덩어리의 몫 %.1fs'%(time.time()-t0)); L=[]; T=[]
    for lv,(num,wid,seg,ly,nt,k) in enumerate(((1500,.054,5,(.040,.024,.010),2600,1.0),(420,.104,3,(.028,.010),900,.28),(130,.175,2,(.016,),420,.09))):
        rng=np.random.RandomState(11+lv); C=tuftset(H,rng,k,True); tile(C,H,rng,num,wid,seg,ly,1.0 if lv==0 else 1.2)
        if lv<2: hem(C,H,rng,(520,110)[lv],(.017,.042)[lv],(4,2)[lv]); belly(C,H,rng,(15,8)[lv],(5,2)[lv],3-lv); elbow(C,H,rng,(110,30)[lv],(.024,.046)[lv],(6,4)[lv]); fringe(C,H,rng,(420,130)[lv],(.024,.054)[lv],(5,3)[lv]); strays(C,H,rng,(560,80)[lv],(6,3)[lv],(4,3)[lv])
        D=join(C.done(),blob(H,nt)); L.append(D); T.append(tuftset(H,np.random.RandomState(31+lv),k,False).done()); print('단계',lv,'수사자: 점',len(D[0]['V']),'삼각형',len(D[1]),'암사자:',len(T[-1][0]['V']),len(T[-1][1]),'%.1fs'%(time.time()-t0))
    for nm,Q in (('mane',L),('tuft',T)): np.savez(W+nm+'.npz',**{'%s%d'%(k,i):v for i,(D,F) in enumerate(Q) for k,v in list(D.items())+[('F',F)]})
