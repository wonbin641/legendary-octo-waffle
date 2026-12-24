"""몸에 붙는 작은 조각들: 눈알과 눈꺼풀, 잇몸·이빨·혀, 발톱, 수염과 귀 털. 색은 가죽 그림의 빈 자리에 그려 둔 작은 그림(swatch)에서 가져온다."""
from place import W, O
import numpy as np, cv2, bones as BN, body as B
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12); S=2048
SIZE=dict(tongue=(200,330),eye=(250,250),tooth=(110,200),gum=(250,100),lid=(130,130),claw=(60,120),white=(50,50),cream=(50,50),dark=(50,50)); SW={}
def layout(m,gap=10):
    """펼친 가죽(m: 쓰이는 칸)의 빈 자리에 작은 그림들의 자리를 잡는다."""
    import json; g=cv2.dilate(m.astype(np.uint8),np.ones((2*gap+1,)*2,np.uint8)); r={}
    for k,(w,h) in sorted(SIZE.items(),key=lambda q:-q[1][0]*q[1][1]):
        I=np.pad(g.astype(np.int64).cumsum(0).cumsum(1),((1,0),(1,0))); f=I[h:,w:]-I[:-h,w:]-I[h:,:-w]+I[:-h,:-w]; a=np.argwhere(f[4:-4:4,4:-4:4]==0); assert len(a),'자리가 없음 '+k; y,x=a[np.argmin(a@[1.0,1.0])]*4+4; r[k]=[int(x),int(y),w,h]; g[max(y-gap,0):y+h+gap,max(x-gap,0):x+w+gap]=1
    json.dump(r,open(W+'swatch.json','w')); SW.clear(); SW.update(r); print('작은 그림의 자리',r)
def _sw():
    if not SW: import json; SW.update(json.load(open(W+'swatch.json')))
    return SW
def at(k,u,v,pad=3): x,y,w,h=_sw()[k]; return np.stack(np.broadcast_arrays((x+pad+np.asarray(u,float)*(w-2*pad))/S,1-(y+pad+np.asarray(v,float)*(h-2*pad))/S),-1)      # v: 위에서 아래로
# ---- 눈의 자리(테두리 살에 닿게 맞춘 눈알)
class Eye: pass
def eye():
    o=Eye(); m,o.e,o.f,o.n,o.h=B.eye_axes(); o.r=.0270; R=B.RAY; c=B.ray0((885.0,471.5))[0]; o.c=c+R*((-.0174-(c-m)@o.n)/(R@o.n)); import views as VW; o.edge={}
    for k,q in (('U',B.OUTU),('D',B.OUTD)):      # 뜬 눈의 테두리를 눈꺼풀의 공 위로: 가로 각마다 세로 각
        p=B.ray0(q); p=p+R*((o.c-p)@R)[:,None]; w=p-o.c; r2=(o.r*1.04)**2-(w**2).sum(1); d=nz(w+R*np.sqrt(np.maximum(r2,0))[:,None]); a=np.degrees(np.arcsin(d@o.e)); t=np.degrees(np.arctan2(d@o.f,d@o.n)); a,t=a[r2>1e-6],t[r2>1e-6]; i=np.argsort(a); o.edge[k]=(a[i],t[i])
    print('눈꺼풀의 테두리',{k:np.round(np.c_[a,t],0).tolist() for k,(a,t) in o.edge.items()}); from scipy.optimize import fsolve; g=lambda p: np.array([p[0],p[1],np.sqrt(max(1-p[0]**2-p[1]**2,1e-6))]); s=fsolve(lambda p: VW.proj((o.c+o.r*g(p))[None],'front')[0][0]-np.array([778+106.5,471]),[.4,0]); o.g=nz(g(s)); return o
# ---- 작은 그림들
def noise(w,h,f,rs,o=3):
    a=np.zeros((h,w),np.float32); k=1.0
    for i in range(o): g=rs.rand(max(int(h*f*2**i),2)+1,max(int(w*f*2**i),2)+1).astype(np.float32); a+=cv2.resize(g,(w,h),interpolation=cv2.INTER_CUBIC)*k; k*=.5
    return (a-a.mean())/a.std()
def paint(im,seed=5):
    """im: 가죽 그림(sRGB, BGR 8비트). 빈 자리에 그려 넣는다."""
    _sw(); rs=np.random.RandomState(seed); C=lambda *q: np.array(q[::-1],np.float32); mix=lambda a,b,t: a*(1-t[...,None])+b*t[...,None]
    def put(k,a): x,y,w,h=SW[k]; im[y:y+h,x:x+w]=np.clip(a,0,255).astype(np.uint8)
    # 눈: 호박색 홍채(가는 살, 어두운 테), 둥근 눈동자, 갈색 흰자
    x,y,w,h=SW['eye']; q=np.linspace(-1,1,w); X,Y=np.meshgrid(q,q); r=np.hypot(X,Y)/.56; a=np.arctan2(Y,X); fb=np.zeros_like(r)
    for k in range(5): n=[37,61,97,143,211][k]; ph=rs.rand(n)*2*np.pi; am=rs.rand(n); fb+=np.interp((a+np.pi)/(2*np.pi)*n%n,np.arange(n+1),np.r_[am,am[:1]])/(1+.35*k)
    fb=(fb-fb.mean())/fb.std(); cr=noise(w,h,.05,rs); iris=mix(C(132,88,42),C(178,126,64),ss(r,.32,.72)); iris=mix(iris,C(104,68,34),ss(r,.76,.98)*.75); iris=iris*(1+.055*fb*ss(r,.30,.45)+.04*cr)[...,None]; iris=mix(iris,C(84,52,24),(1-ss(r,.335,.42))*.7); iris=mix(iris,C(212,162,92),np.exp(-((r-.62)/.15)**2)*np.clip(Y*1.1+.15,0,.55)); s=mix(iris,C(6,5,5),1-ss(r,.315,.365)); s=mix(s,C(20,13,9),ss(r,.90,1.02)); s=s*(1-.72*(1-ss(Y,-.62,.10)))[...,None]*.80; s=mix(s,C(74,56,44),ss(r,1.10,1.45)*.8); put('eye',s)
    # 혀: 분홍, 가운데 골, 돌기, 뿌리로 갈수록 어둡다
    x,y,w,h=SW['tongue']; u=np.linspace(-1,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(178,106,110),C(200,126,126),ss(v,.3,.95)); t=mix(t,C(120,58,62),(1-ss(v,.05,.55))*.8); t=mix(t,C(142,72,76),np.exp(-(u/.045)**2)*.75*ss(v,.02,.2)*(1-ss(v,.86,.99))); gx=np.sin((v*h/7+np.floor(u*w/2/8)%2*.5)*2*np.pi)*np.sin(u*w/2/8*2*np.pi); t=t*(1+.055*gx*(1-ss(np.abs(u),.82,1))+.05*noise(w,h,.06,rs))[...,None]; put('tongue',t)
    # 잇몸: 분홍 바탕에 검은 얼룩, 이 뿌리 쪽이 옅다 (v 0 이 뿌리 -> 1 살 쪽)
    x,y,w,h=SW['gum']; v=np.linspace(0,1,h)[:,None].repeat(w,1); g=mix(C(196,128,122),C(150,82,82),ss(v,.05,.6)); g=mix(g,C(38,28,30),ss(noise(w,h,.05,rs)+1.7*(v-.52),.35,1.05)*.9); g=g*(1+.05*noise(w,h,.12,rs))[...,None]; put('gum',g)
    # 이빨: 뿌리는 누렇고 끝은 상앗빛, 세로로 가는 금
    x,y,w,h=SW['tooth']; u=np.linspace(0,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(160,116,66),C(219,192,143),ss(v,.0,.42)); t=mix(t,C(236,219,182),ss(v,.45,1)); cr=np.interp((u*w)%w,np.arange(w),rs.randn(w)); cr=cv2.GaussianBlur(cr.astype(np.float32),(0,0),1.1); t=t*(1+.030*cr/cr.std()+.025*noise(w,h,.06,rs))[...,None]; put('tooth',t)
    # 발톱, 눈꺼풀, 털 색
    x,y,w,h=SW['claw']; v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(96,76,58),C(34,27,24),ss(v,.0,.35)); t=mix(t,C(92,78,66),ss(v,.75,1)); put('claw',t*(1+.07*noise(w,h,.10,rs))[...,None])
    x,y,w,h=SW['lid']; v=np.linspace(0,1,h)[:,None].repeat(w,1); u=np.linspace(-1,1,w)[None].repeat(h,0); t=mix(C(150,112,74),C(120,84,54),ss(v,.35,.8)); t=mix(t,C(20,15,13),ss(v,.84,.95)); t=mix(t,C(24,17,14),ss(np.abs(u),.50,.74)*.92); f=cv2.GaussianBlur(rs.randn(h,w).astype(np.float32),(0,0),sigmaX=.9,sigmaY=3.2); put('lid',t*(1+.12*f/f.std())[...,None])
    for k,c in (('white',C(236,230,216)),('cream',C(206,176,132)),('dark',C(44,30,22))): x,y,w,h=SW[k]; put(k,np.broadcast_to(c,(h,w,3))*(1+.05*noise(w,h,.2,rs))[...,None])
    return im
# ---- 조각을 모으는 그릇
class Parts:
    def __init__(o): o.V=[];o.N=[];o.U=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,V,N,F,W,U,M):
        V=np.asarray(V,float); n=len(V); o.V.append(V); o.N.append(nz(np.asarray(N,float))); o.U.append(np.broadcast_to(np.asarray(U,float),(n,2)).copy()); W=np.asarray(W,float); o.W.append(np.tile(W,(n,1)) if W.ndim==1 else W); M=np.asarray(M,float); o.M.append(np.tile(M,(n,1)) if M.ndim==1 else M); o.F.append(np.asarray(F,int)+o.n); o.n+=n
    def done(o): return dict(V=np.concatenate(o.V),N=np.concatenate(o.N),U=np.concatenate(o.U),W=np.concatenate(o.W),M=np.concatenate(o.M)),np.concatenate(o.F)
def one(b): w=np.zeros(NB); w[IX[b]]=1; return w
WET,HAIR,HARD,EYE,SKIN=(.35,0,0,0),(.6,0,0,0),(.8,0,0,0),(1.0,0,0,0),(.2,0,0,0)
def outward(V,F,N): k=(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])*N[F].mean(1)).sum(1)<0; F=F.copy(); F[k]=F[k][:,::-1]; return F
def grid(a,b,wrap=False):
    i=np.arange(a*b).reshape(a,b); j=np.roll(i,-1,1) if wrap else i[:,1:]; i=i if wrap else i[:,:-1]; q=[i[:-1],i[1:],j[1:],j[:-1]]; return np.r_[np.stack([q[0],q[1],q[2]],-1).reshape(-1,3),np.stack([q[0],q[2],q[3]],-1).reshape(-1,3)]
def eyeball(p,E,nu,nv,mx=78.0):
    g=E.g; e1=nz(np.cross([0,1,0],g)); e2=np.cross(g,e1); th=np.radians(np.linspace(0,mx,nv+1))[1:]; a=np.linspace(0,2*np.pi,nu,endpoint=False); T,A=np.meshgrid(th,a,indexing='ij'); d=g*np.cos(T)[...,None]+(e1*np.cos(A)[...,None]+e2*np.sin(A)[...,None])*np.sin(T)[...,None]; D=np.r_[g[None],d.reshape(-1,3)]
    k=np.r_[0,(T/np.radians(68.0)).ravel()]; aa=np.r_[0,A.ravel()]; U=at('eye',.5+.5*np.clip(k*np.cos(aa)*.90,-1,1),.5-.5*np.clip(k*np.sin(aa),-1,1)); F=grid(nv,nu,True)+1; F=np.r_[np.array([(0,1+j,1+(j+1)%nu) for j in range(nu)]),F]; V=E.c+D*E.r*.985; p.add(V,D,outward(V,F,D),one('head'),U,EYE)
_RIM=[]
def rim(E):
    """눈구멍의 테두리(살갗이 끝나는 곳)를 눈꺼풀이 도는 축에서 본 것: s 축을 따라, T 각, q 축에서의 거리. 눈꺼풀은 이 축을 도는 물렛가락 꼴이라 눈구석까지 덮고, 돌아도 눈알과 살 사이를 지난다"""
    if _RIM: return _RIM[0]
    Q=B.body().Q; m,e,g,n,h=B.eye_axes(); f=lambda P: B.face(B.base(P[:,0],P[:,1],P[:,2],Q),P[:,0],P[:,1],P[:,2],False); t=np.linspace(.035,-.035,281); out={}
    for k in 'UD':
        a=np.linspace(-h*.995,h*.995,41); b=np.interp(a,*B.EYE[k])+(.0020 if k=='U' else -.0020); P=[]
        for a_,b_ in zip(a,b): L=m+e*a_+g*b_+B.RAY*t[:,None]; v=f(L); P.append(L[np.argmax(v<0)])
        P=np.array(P)-E.c; y,z=P@E.f,P@E.n; out[k]=(P@E.e,np.degrees(np.arctan2(y,z)),np.hypot(y,z))
    s=np.linspace(max(out['U'][0].min(),out['D'][0].min()),min(out['U'][0].max(),out['D'][0].max()),61); I=lambda k,j: np.interp(s,out[k][0][np.argsort(out[k][0])],out[k][j][np.argsort(out[k][0])]); under=np.minimum(I('U',2),I('D',2))-.0012; ball=np.sqrt(np.maximum((E.r*1.03)**2-s**2,0)); q=np.maximum(ball,np.minimum(under,np.maximum(ball,.010+0*s))); q=np.maximum(q,np.where(np.abs(s)>E.r*.80,under,0)); w=np.hanning(9); w/=w.sum(); q=np.maximum(np.convolve(np.pad(q,4,'edge'),w,'valid'),ball); _RIM.append((s,q,I('U',1),I('D',1),under,ball)); return _RIM[0]
def hidden(E):
    """뜬 눈에서 눈꺼풀의 끝이 테두리 뒤에 숨는 각: 앞 사진을 찍은 쪽(RAY)에서 본 테두리를 눈꺼풀의 물렛가락 면으로 옮긴다(테두리보다 안쪽에 있어 그냥 같은 각이면 아래로 삐져나와 보인다)"""
    s,q,_,_,_,_=rim(E); m,e,g,n,h=B.eye_axes(); Q=B.body().Q; f=lambda P: B.face(B.base(P[:,0],P[:,1],P[:,2],Q),P[:,0],P[:,1],P[:,2],False); t=np.linspace(.035,-.060,381); out=[]
    for k in 'UD':
        a=np.linspace(-h*.995,h*.995,61); b=np.interp(a,*B.EYE[k])+(.0020 if k=='U' else -.0020); S=[]
        for a_,b_ in zip(a,b):
            L=m+e*a_+g*b_+B.RAY*t[:,None]; i=np.argmax(f(L)<0); X=L[i:]-E.c; r=np.hypot(X@E.f,X@E.n)-np.interp(X@E.e,s,q); j=np.where(r<0)[0]
            if len(j): x=X[j[0]]; S.append((x@E.e,np.degrees(np.arctan2(x@E.f,x@E.n))))
        S=np.array(sorted(S)); w=np.hanning(9); w/=w.sum(); v=np.interp(s,S[:,0],S[:,1]); out.append(np.convolve(np.pad(v,4,'edge'),w,'valid'))
    TU,TD=rim(E)[2:4]; return [np.minimum(out[0],TU+15),np.maximum(out[1],TD-6)]      # (너무 깊이 숨기면 감을 때 그만큼 더 돌아야 한다)
def lids(p,E,nu,nv):
    """눈꺼풀: 눈썹 살 속에 숨은 껍질. 위는 아래로, 아래는 위로 돌아 감긴다(lionart.gd의 LID_SHUT)"""
    s,q,TU,TD,_,_=rim(E); hu,hd=hidden(E); c=np.linspace(s[0]-.0010,s[-1]+.0010,nu+1); r=np.interp(c,s,q); sl=np.interp(c,s,np.gradient(q,s))
    for b,T0,by,sg in (('lidu_l',np.interp(c,s,hu)+1.0,90.0,1),('lidl_l',np.interp(c,s,hd)-1.0,-60.0,-1)):
        T=np.radians(T0[None]+by*np.linspace(0,1,nv+1)[:,None]); d=E.n*np.cos(T)[...,None]+E.f*np.sin(T)[...,None]; V=(E.c+E.e*c[None,:,None]+d*(r+(.0004 if sg>0 else 0))[None,:,None]).reshape(-1,3); D=nz((d-E.e*sl[None,:,None]).reshape(-1,3)); t=np.repeat(np.linspace(1,0,nv+1),nu+1); U=at('lid',np.tile(np.linspace(0,1,nu+1),nv+1),t*.98+.01); p.add(V,D,outward(V,grid(nv+1,nu+1),D),one(b),U,SKIN)
def arch(P): from scipy.interpolate import PchipInterpolator as PC; P=np.array(P,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P[:,:2],axis=0),axis=1))]; f=[PC(d,P[:,k]) for k in range(P.shape[1])]; return d[-1],lambda s: np.stack([g(np.clip(s,0,d[-1])) for g in f],-1)
# (x, z, 이 뿌리의 높이 y, 반폭)
UP=arch([(-.012,1.2605,1.1475,.0085),(0,1.2620,1.1475,.0085),(.012,1.2608,1.1470,.0085),(.024,1.2565,1.1455,.0095),(.034,1.2490,1.1430,.0120),(.0415,1.2380,1.1410,.0125),(.0465,1.2220,1.1385,.0095),(.0510,1.2040,1.1370,.0090),(.0550,1.1850,1.1360,.0090),(.0580,1.1650,1.1355,.0095),(.0600,1.1400,1.1360,.0095),(.0600,1.1150,1.1380,.0095)])
LO=arch([(-.010,1.2540,1.1230,.0080),(0,1.2550,1.1230,.0080),(.010,1.2545,1.1230,.0080),(.019,1.2525,1.1220,.0090),(.0275,1.2470,1.1190,.0115),(.0345,1.2350,1.1130,.0110),(.0390,1.2190,1.1085,.0085),(.0430,1.2000,1.1065,.0085),(.0470,1.1800,1.1060,.0085),(.0500,1.1600,1.1060,.0090),(.0520,1.1350,1.1065,.0090),(.0525,1.1100,1.1080,.0090)])
def gum(p,A,sg,bone,n,m=7,h=.017):
    L,f=A; s=np.linspace(.0119 if sg>0 else .0100,L-(.030 if sg>0 else .026),n); q=f(s); d=nz(np.gradient(q[:,:2],axis=0)); o=np.c_[d[:,1],-d[:,0]]; o=np.where((o[:,:1]*q[:,:1]+o[:,1:]*(q[:,1:2]-1.15))<0,-o,o); a=np.linspace(0,np.pi,m); V=[];N=[];U=[]
    for i in range(n):
        for j in range(m): c,sn=np.cos(a[j]),np.sin(a[j]); w=q[i,3]; O_=np.array([o[i,0],0,o[i,1]]); V.append([q[i,0],q[i,2],q[i,1]]+O_*c*w+np.array([0,sg*h*(1-sn),0])); N.append(O_*c/w+np.array([0,-sg*sn/h,0])); U.append((s[i]/L,min(1,abs(c)**1.6)))
    V=np.array(V); N=np.array(N); U=np.array(U); V[:,0]=np.maximum(V[:,0],0); p.add(V,N,outward(V,grid(n,m),N),one(bone),at('gum',U[:,0],U[:,1]),WET)
def tooth(p,c,ax,ln,ra,rb,al,bone,bend=(0,0,0),n=7,k=5,blunt=.10,kind='tooth',root=.004):
    """휜 원뿔: c 뿌리의 가운데, ax 끝 쪽, al 앞뒤(줄) 방향, ra 줄 방향 반지름, rb 두께 반지름"""
    c=np.array(c,float); ax=nz(np.array(ax,float)); al=np.array(al,float); al=nz(al-ax*(al@ax)); sd=np.cross(ax,al); bend=np.array(bend,float); t=np.linspace(0,1,k+1); V=[];N=[];U=[]
    for i,q in enumerate(t):
        r=np.sqrt(max(1-q**1.7,0))*(1-blunt*q)+.02*(q<1); C_=c-ax*root*(1-q)+ax*ln*q+bend*ln*q*q
        for j in range(n): a=2*np.pi*j/n; d=al*np.cos(a)*ra+sd*np.sin(a)*rb; V.append(C_+d*r); N.append(nz(al*np.cos(a)/ra+sd*np.sin(a)/rb)+ax*(q**2*1.4)*1.0); U.append((abs(2*j/n-1),q))
    V=np.array(V); N=np.array(N); U=np.array(U); p.add(V,N,outward(V,grid(k+1,n,True),V-(c+ax*ln*.4)),one(bone),at(kind,U[:,0]*.9+.05,U[:,1]),HARD)
def teeth(p,lv=0):
    n,k=((9,7),(6,3),(4,2))[lv]; F=np.array([0,0,1.0]); g=lambda A,s: A[1](s)
    tooth(p,(.0425,1.1450,1.2390),(.055,-1,.16),.0540,.0098,.0082,F,'head',(.01,0,-.20),n,k+1); tooth(p,(.0290,1.1180,1.2500),(.10,1,.16),.0460,.0086,.0074,F,'jaw',(.03,0,-.18),n,k+1)      # 송곳니
    if lv==2: return
    for x,z,l,r in ((.0043,1.2625,.0125,.0040),(.0130,1.2612,.0135,.0042),(.0228,1.2575,.0205,.0052)): tooth(p,(x,1.1480,z),(0,-1,.10),l,r*.78,r,(1.0,0,-.12),'head',(0,0,-.12),max(n-3,4),max(k-3,2),.25)      # 윗앞니
    for x,z,l,r in ((.0037,1.2560,.0120,.0034),(.0110,1.2555,.0125,.0036),(.0182,1.2530,.0140,.0040)): tooth(p,(x,1.1220,z),(0,1,.12),l,r*.8,r,(1.0,0,-.12),'jaw',(0,0,-.10),max(n-3,4),max(k-3,2),.25)
    for x,y,z,l,a,b in ((.0510,1.1385,1.2010,.0150,.0100,.0048),(.0555,1.1375,1.1760,.0135,.0080,.0050),(.0575,1.1370,1.1600,.0200,.0115,.0055),(.0595,1.1370,1.1420,.0140,.0095,.0048)): tooth(p,(x,y,z),(.05,-1,0),l,a,b,(.18,0,1),'head',(0,0,-.10),max(n-2,4),max(k-3,2),.15)      # 어금니
    for x,y,z,l,a,b in ((.0432,1.1055,1.1980,.0125,.0090,.0044),(.0475,1.1050,1.1760,.0150,.0100,.0046),(.0502,1.1050,1.1560,.0170,.0110,.0048)): tooth(p,(x,y,z),(.05,1,0),l,a,b,(.16,0,1),'jaw',(0,0,-.10),max(n-2,4),max(k-3,2),.15)
def tongue(p,n,m):
    """반쪽 혀(거울로 붙인다): 뿌리에서 끝으로, 위는 가운데가 오목하고 아래는 둥글다"""
    s=np.linspace(0,1,n); z=1.030+.212*s; yc=1.0960+.0105*ss(s,0,.40)+.0040*ss(s,.55,.85)-.0030*ss(s,.88,1); w=.0245+.0065*ss(s,.05,.45)-.0035*ss(s,.55,.8); w=w*np.sqrt(np.clip(1-np.clip((s-.80)/.2,0,1)**2.4,0,1)); th=.0085*np.sqrt(np.clip(1-np.clip((s-.72)/.28,0,1)**2.2,.0,1))*(1-.25*s); a=np.linspace(-np.pi/2,np.pi/2,m); V=[];N=[];U=[];Wt=[]
    for i in range(n):
        for j in range(m): x=np.cos(a[j])*w[i]; up=np.sin(a[j])*th[i]; up+=(-.0032*np.exp(-(x/.0055)**2)*(a[j]>0))*np.sin(a[j])*ss(s[i],.05,.3)*(1-ss(s[i],.8,.98)); V.append((x,yc[i]+up,z[i])); N.append((np.cos(a[j])/max(w[i],1e-3),np.sin(a[j])/max(th[i],1e-3),.6/.02*ss(s[i],.85,1))); U.append((.5+.5*x/.032*(1 if a[j]>=0 else 1),s[i])); q=ss(z[i],1.095,1.170); r=1-ss(z[i],1.030,1.080); v=one('tong2')*q+one('tong1')*(1-q); hd=.5*(1-ss(z[i],1.030,1.115)); Wt.append(v*(1-r)*(1-hd)+one('jaw')*r*(1-hd)+one('head')*hd)      # (뿌리는 반쯤 머리를 따라 올라간다: 입을 벌리면 목구멍의 속살이 그만큼 올라와 덮으므로)
    V=np.array(V); N=nz(np.array(N)); U=np.array(U); V[:,0]=np.where(np.abs(np.tile(a,n))>np.pi/2-1e-6,0,V[:,0]); N[V[:,0]<1e-9,0]=0; p.add(V,N,outward(V,grid(n,m),np.c_[V[:,0]+.001,V[:,1]-np.repeat(yc,m),np.zeros(len(V))]),np.array(Wt),at('tongue',U[:,0],U[:,1]),WET)
def claws(p,n,k):
    for q,b in ((B.PAW['f'],'toe_l'),(B.PAW['h'],'htoe_l')):
        for dx,tip,r in q['toes']: tooth(p,(q['x']+dx*1.02,r*1.02,tip-.0075),(dx*1.4,-.42,1.0),.0200,.0052,.0036,(0,1,.4),b,(0,-.28,0),n,k,.05,'claw')
def strand(p,root,dr,ln,wd,Wt,sw,side,bend=(0,-.15,0),seg=3,nm=None,M=(.6,0,1,0)):
    V=[];U=[];m=[]; bend=np.array(bend,float)
    for i in range(seg+1):
        t=i/seg; q=root+(dr*t+bend*t*t)*ln; h=wd*.5*(1-t**1.6*.97); V+=[q-side*h,q+side*h]; U+=[(.5,.2+.6*t)]*2; m+=[(M[0],M[1],t*M[2],M[3])]*2
    F=grid(seg+1,2); V=np.array(V); N=np.tile(nz(np.cross(side,dr)) if nm is None else nm,(len(V),1)); U=np.array(U); U=at(sw,U[:,0],U[:,1]); p.add(V,N,F,Wt,U,m); p.add(V,N,F[:,::-1],Wt,U,m)
def whiskers(p,S_,rng):
    """콧수염과 눈썹 수염: S_(앞에서 본 겉면)"""
    lip=one('lip_l')*.8+one('head')*.2
    for i,(y,z) in enumerate(((1.196,1.232),(1.193,1.214),(1.190,1.196),(1.181,1.236),(1.178,1.220),(1.175,1.203),(1.172,1.186),(1.163,1.230),(1.161,1.212),(1.159,1.194))):
        x=S_(y,z); b=ss(1.236-z,0,.05); d=nz(np.array([.80+.15*b,.02-.16*rng.rand(),.42-.75*b])+rng.randn(3)*.05); strand(p,np.array([x-.002,y,z]),d,.105+.075*b*rng.uniform(.7,1.1),.0013,lip,'white',nz(np.cross(d,[.2,.9,.4])),(.02,-.42-.30*rng.rand(),-.26),6,nz(np.array([.5,.8,.2])),(.6,0,.35,0))
    for dx,dy in (): x0,y0=.066+dx,1.402+dy; d=nz(np.array([.35+dx*8,.55,.62])+rng.randn(3)*.06); z=S_.z(x0,y0); strand(p,np.array([x0,y0,z-.002]),d,.075+.03*rng.rand(),.0014,one('head'),'dark',nz(np.cross(d,[1,0,.2])),(.10,-.12,-.35),4,nz(np.array([.2,.7,.6])),(.6,0,.3,0))
