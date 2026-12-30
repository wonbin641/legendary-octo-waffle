"""몸에 붙는 작은 조각들: 눈알, 잇몸·이빨·혀, 손톱과 발톱. 색은 가죽 그림의 빈 자리에 그려 둔 작은 그림(swatch)에서 가져온다. (사자의 parts.py와 같은 길. 눈꺼풀은 몸의 살갗이 그대로 눈알 위를 미끄러진다)"""
from place import W, O
import numpy as np, cv2, bones as BN, body as B
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12); S=2048
SIZE=dict(tongue=(0,0,190,330),eye=(195,0,250,250),gum=(195,255,250,75),tooth=(450,0,110,205),nail=(450,210,70,90),dark=(525,210,30,30)); SW={}      # unfold.py가 비워 둔 네모(560 x 330) 안의 자리
def layout(m=None):
    """펼친 가죽의 비워 둔 네모 안에 작은 그림들의 자리를 잡는다."""
    import json, unfold as UF; x0,y0,x1,y1=np.load(W+'near_uv.npz')['sheet']; k=np.array([(x1-x0)*S/UF.SHEET[0],(y1-y0)*S/UF.SHEET[1]]); o=np.array([x0*S,(1-y1)*S]); r={}
    for n,(x,y,w,h) in SIZE.items(): a=np.ceil(o+k*[x,y]).astype(int); b=np.floor(o+k*[x+w,y+h]).astype(int); r[n]=[int(a[0]),int(a[1]),int(b[0]-a[0]),int(b[1]-a[1])]
    json.dump(r,open(W+'swatch.json','w')); SW.clear(); SW.update(r); print('작은 그림의 자리',r)
def _sw():
    if not SW: import json; SW.update(json.load(open(W+'swatch.json')))
    return SW
def at(k,u,v,pad=3): x,y,w,h=_sw()[k]; return np.stack(np.broadcast_arrays((x+pad+np.asarray(u,float)*(w-2*pad))/S,1-(y+pad+np.asarray(v,float)*(h-2*pad))/S),-1)      # v: 위에서 아래로
class Eye: c=B.eye_c(); r=B.EYE['r']; g=nz(np.array([.03,-.07,1.0]))      # (보는 쪽: 앞에서 조금 아래)
IRIS=30.0; EDGE=78.0      # 홍채의 반각, 그림의 가장자리에 닿는 각
# ---- 작은 그림들
def noise(w,h,f,rs,o=3):
    a=np.zeros((h,w),np.float32); k=1.0
    for i in range(o): g=rs.rand(max(int(h*f*2**i),2)+1,max(int(w*f*2**i),2)+1).astype(np.float32); a+=cv2.resize(g,(w,h),interpolation=cv2.INTER_CUBIC)*k; k*=.5
    return (a-a.mean())/a.std()
def paint(im,seed=5):
    """im: 가죽 그림(sRGB, BGR 8비트). 빈 자리에 그려 넣는다."""
    _sw(); rs=np.random.RandomState(seed); C=lambda *q: np.array(q[::-1],np.float32); mix=lambda a,b,t: a*(1-t[...,None])+b*t[...,None]
    def put(k,a): x,y,w,h=SW[k]; im[y:y+h,x:x+w]=np.clip(a,0,255).astype(np.uint8)
    # 눈: 붉은 밤색 홍채(가는 살, 어두운 테), 둥근 눈동자, 짙은 갈색 흰자와 눈구석의 붉은 기
    x,y,w,h=SW['eye']; X,Y=np.meshgrid(np.linspace(-1,1,w),np.linspace(-1,1,h)); R=np.hypot(X,Y)*EDGE; r=R/IRIS; a=np.arctan2(Y,X); fb=np.zeros_like(r)
    for k in range(5): n=[41,67,103,151,223][k]; am=rs.rand(n); fb+=np.interp((a+np.pi)/(2*np.pi)*n%n,np.arange(n+1),np.r_[am,am[:1]])/(1+.3*k)
    fb=(fb-fb.mean())/fb.std(); cr=noise(w,h,.05,rs); iris=mix(C(32,23,17),C(45,33,24),ss(r,.36,.74)); iris=mix(iris,C(19,13,11),ss(r,.74,1.0)*.90); iris=iris*(1+.10*fb*ss(r,.34,.5)+.05*cr)[...,None]; iris=mix(iris,C(30,17,12),(1-ss(r,.36,.46))*.75); iris=mix(iris,C(66,50,37),np.exp(-((r-.62)/.18)**2)*np.clip(Y*2.4+.05,0,.55)); s=mix(iris,C(5,4,4),1-ss(r,.31,.36)); s=mix(s,C(17,10,8),ss(r,.93,1.03)); s=s*(1-.50*(1-ss(Y,-.26,.04)))[...,None]
    sc=mix(C(30,20,16),C(50,34,28),ss(r,1.12,1.8)); sc=mix(sc,C(92,72,64),ss(np.abs(X),.56,.84)*.50); ve=cv2.GaussianBlur((np.abs(noise(w,h,.10,rs,2))<.10).astype(np.float32),(0,0),.8); sc=mix(sc,C(64,28,24),ve*.40*ss(r,1.2,1.7)); s=mix(s,sc,ss(r,1.03,1.14)); s=s*(1-.55*(1-ss(Y,-.55,-.12)))[...,None]; put('eye',s)
    # 혀: 분홍, 가운데 골, 돌기, 뿌리로 갈수록 어둡다
    x,y,w,h=SW['tongue']; u=np.linspace(-1,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(170,92,98),C(196,116,118),ss(v,.3,.95)); t=mix(t,C(98,40,46),(1-ss(v,.05,.55))*.85); t=mix(t,C(136,62,68),np.exp(-(u/.045)**2)*.7*ss(v,.02,.2)*(1-ss(v,.86,.99))); gx=np.sin((v*h/6+np.floor(u*w/2/7)%2*.5)*2*np.pi)*np.sin(u*w/2/7*2*np.pi); t=t*(1+.06*gx*(1-ss(np.abs(u),.82,1))+.06*noise(w,h,.06,rs))[...,None]; put('tongue',t)
    # 잇몸: 짙은 살빛에 검은 얼룩, 이 뿌리 쪽이 옅다 (v 0 이 뿌리 -> 1 살 쪽)
    x,y,w,h=SW['gum']; v=np.linspace(0,1,h)[:,None].repeat(w,1); g=mix(C(172,104,100),C(112,58,60),ss(v,.05,.6)); g=mix(g,C(34,24,26),ss(noise(w,h,.05,rs)+1.7*(v-.42),.35,1.05)*.92); g=g*(1+.05*noise(w,h,.12,rs))[...,None]; put('gum',g)
    # 이빨: 뿌리는 누런 갈색이고 끝은 상앗빛, 세로로 가는 금
    x,y,w,h=SW['tooth']; u=np.linspace(0,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(128,86,48),C(190,162,116),ss(v,.0,.40)); t=mix(t,C(216,195,154),ss(v,.40,1)); cr=np.interp((u*w)%w,np.arange(w),rs.randn(w)); cr=cv2.GaussianBlur(cr.astype(np.float32),(0,0),1.1); t=t*(1+.035*cr/cr.std()+.03*noise(w,h,.06,rs))[...,None]; t=mix(t,C(96,60,34),ss(noise(w,h,.05,rs),1.0,2.2)*.35*(1-ss(v,.5,.9))); put('tooth',t)
    # 손톱: 검은 잿빛, 끝으로 갈수록 옅고 세로 결
    x,y,w,h=SW['nail']; u=np.linspace(-1,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(44,40,39),C(66,60,57),ss(v,.1,.8)); t=mix(t,C(104,96,88),ss(v,.84,.97)); t=mix(t,C(26,23,22),ss(np.abs(u),.80,.98)); cr=cv2.GaussianBlur(rs.randn(w).astype(np.float32),(0,0),1.3)[:,0] if False else rs.randn(w); put('nail',t*(1+.05*np.interp(np.arange(w),np.arange(w),cr)[None]+.05*noise(w,h,.08,rs))[...,None])
    x,y,w,h=SW['dark']; put('dark',np.broadcast_to(C(16,12,12),(h,w,3))*1.0); return im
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
def eyeball(p,nu,nv,mx=84.0):
    """눈알: 보는 쪽의 극에서 바깥으로. 홍채 앞은 각막만큼 조금 불룩하다"""
    E=Eye; g=E.g; e1=nz(np.cross([0,1,0],g)); e2=np.cross(g,e1); th=np.radians(np.r_[np.linspace(0,IRIS+3,nv//2+1)[1:],np.linspace(IRIS+3,mx,nv-nv//2+1)[1:]]); a=np.linspace(0,2*np.pi,nu,endpoint=False); T,A=np.meshgrid(th,a,indexing='ij'); d=g*np.cos(T)[...,None]+(e1*np.cos(A)[...,None]+e2*np.sin(A)[...,None])*np.sin(T)[...,None]; D=np.r_[g[None],d.reshape(-1,3)]
    t=np.degrees(np.r_[0,T.ravel()]); aa=np.r_[0,A.ravel()]; k=t/EDGE; U=at('eye',.5+.5*np.clip(k*np.cos(aa),-1,1),.5-.5*np.clip(k*np.sin(aa),-1,1)); F=grid(nv,nu,True)+1; F=np.r_[np.array([(0,1+j,1+(j+1)%nu) for j in range(nu)]),F]; V=E.c+D*(E.r*(1-.004)+.0011*np.clip(1-(t/(IRIS+3))**2,0,1))[:,None]; p.add(V,D,outward(V,F,D),one('head'),U,EYE)
def arch(P): from scipy.interpolate import PchipInterpolator as PC; P=np.array(P,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P[:,:2],axis=0),axis=1))]; f=[PC(d,P[:,k]) for k in range(P.shape[1])]; return d[-1],lambda s: np.stack([g(np.clip(s,0,d[-1])) for g in f],-1)
# 이가 늘어선 줄: (x, z, 이 뿌리의 높이 y, 반폭)
_in=lambda P,dz,dx: [(x*dx,z-dz*float(np.clip((z-1.02)/.06,0,1)),y,w) for x,z,y,w in P]      # (입술에 닿지 않게 안쪽으로)
UP=arch(_in([(-.012,1.1285,1.1500,.0080),(0,1.1300,1.1500,.0080),(.012,1.1285,1.1500,.0080),(.024,1.1250,1.1495,.0085),(.036,1.1170,1.1490,.0110),(.0455,1.1040,1.1480,.0130),(.0515,1.0880,1.1465,.0105),(.0560,1.0720,1.1455,.0095),(.0590,1.0540,1.1450,.0100),(.0610,1.0340,1.1450,.0105),(.0620,1.0120,1.1455,.0105),(.0622,.9860,1.1460,.0100)],.007,.965))
LO=arch(_in([(-.010,1.1230,1.1235,.0075),(0,1.1240,1.1235,.0075),(.010,1.1230,1.1235,.0075),(.020,1.1200,1.1230,.0080),(.0290,1.1150,1.1225,.0105),(.0370,1.1060,1.1215,.0115),(.0430,1.0900,1.1205,.0095),(.0480,1.0710,1.1200,.0090),(.0520,1.0500,1.1200,.0095),(.0545,1.0300,1.1205,.0100),(.0556,1.0080,1.1210,.0100),(.0558,.9860,1.1215,.0095)],.0095,.965))
def gum(p,A,sg,bone,n,m=7,h=.011):
    L,f=A; s=np.linspace(.0119 if sg>0 else .0100,L-.012,n); q=f(s); d=nz(np.gradient(q[:,:2],axis=0)); o=np.c_[d[:,1],-d[:,0]]; o=np.where((o[:,:1]*q[:,:1]+o[:,1:]*(q[:,1:2]-1.03))<0,-o,o); a=np.linspace(0,np.pi,m); V=[];N=[];U=[]
    for i in range(n):
        for j in range(m): c,sn=np.cos(a[j]),np.sin(a[j]); w=q[i,3]*(1 if sg>0 or c*(1 if s[i]>=0 else 1)<0 else .62); O_=np.array([o[i,0],0,o[i,1]]); V.append([q[i,0],q[i,2],q[i,1]]+O_*c*w+np.array([0,sg*h*(1-sn),0])); N.append(O_*c/w+np.array([0,-sg*sn/h,0])); U.append((s[i]/L,min(1,abs(c)**1.6)))
    V=np.array(V); N=np.array(N); U=np.array(U); V[:,0]=np.maximum(V[:,0],0); p.add(V,N,outward(V,grid(n,m),N),one(bone),at('gum',U[:,0],U[:,1]),WET)
def tooth(p,c,ax,ln,ra,rb,al,bone,bend=(0,0,0),n=7,k=5,blunt=.10,kind='tooth',root=.004,pw=1.7):
    """휜 원뿔: c 뿌리의 가운데, ax 끝 쪽, al 앞뒤(줄) 방향, ra 줄 방향 반지름, rb 두께 반지름. pw: 클수록 끝이 뭉툭(어금니)"""
    c=np.array(c,float); ax=nz(np.array(ax,float)); al=np.array(al,float); al=nz(al-ax*(al@ax)); sd=np.cross(ax,al); bend=np.array(bend,float); t=np.linspace(0,1,k+1)**(.8 if pw>2 else 1); V=[];N=[];U=[]
    for i,q in enumerate(t):
        r=np.sqrt(max(1-q**pw,0))*(1-blunt*q)+.02*(q<1); C_=c-ax*root*(1-q)+ax*ln*q+bend*ln*q*q
        for j in range(n): a=2*np.pi*j/n; d=al*np.cos(a)*ra+sd*np.sin(a)*rb; V.append(C_+d*r); N.append(nz(al*np.cos(a)/ra+sd*np.sin(a)/rb)+ax*(q**2*1.4)*1.0); U.append((abs(2*j/n-1),q))
    V=np.array(V); N=np.array(N); U=np.array(U); p.add(V,N,outward(V,grid(k+1,n,True),V-(c+ax*ln*.4)),one(bone),at(kind,U[:,0]*.9+.05,U[:,1]),HARD)
def teeth(p,lv=0):
    n,k=((11,8),(7,4),(4,2))[lv]; F=np.array([0,0,1.0])
    tooth(p,(.0438,1.1480,1.0965),(.10,-1,.10),.0410,.0092,.0080,F,'head',(.03,0,-.20),n,k); tooth(p,(.0350,1.1215,1.1010),(.14,1,.14),.0370,.0084,.0074,F,'jaw',(.05,0,-.18),n,k)      # 송곳니
    if lv==2: return
    a,b=max(n-3,5),max(k-3,2)
    for x,z,l,r in ((.0066,1.1222,.0165,.0066),(.0201,1.1190,.0150,.0056)): tooth(p,(x,1.1500,z),(0,-1,.12),l,r,r*.68,(1.0,0,-.12-6*x*.5),'head',(0,0,-.10),a,b,.12,pw=3.2)      # 앞니 둘
    for x,z,l,r in ((.0048,1.1140,.0150,.0048),(.0154,1.1118,.0150,.0050)): tooth(p,(x,1.1230,z),(0,1,.12),l,r,r*.75,(1.0,0,-.12-6*x*.5),'jaw',(0,0,-.10),a,b,.12,pw=3.2)
    for i,(x,z,u,v,l) in enumerate(((.0512,1.0765,.0070,.0072,.0145),(.0549,1.0630,.0068,.0074,.0120),(.0572,1.0475,.0085,.0078,.0112),(.0610,1.0330,.0090,.0080,.0108),(.0619,1.0140,.0084,.0078,.0100))): tooth(p,(x,1.1455,z),(.04,-1,0),l,u,v,(.14,0,1),'head',(0,0,0),a,b,.10,pw=5.0 if i>1 else 2.6)      # 작은어금니와 어금니
    for i,(x,z,u,v,l) in enumerate(((.0434,1.0730,.0082,.0056,.0160),(.0476,1.0580,.0068,.0060,.0125),(.0503,1.0430,.0085,.0066,.0115),(.0541,1.0285,.0092,.0068,.0110),(.0554,1.0090,.0090,.0066,.0105))): tooth(p,(x,1.1205,z),(.06,1,0),l,u,v,(.14,0,1),'jaw',(0,0,0),a,b,.10,pw=5.0 if i>1 else 2.6)
def tongue(p,n,m):
    """반쪽 혀(거울로 붙인다): 뿌리에서 끝으로, 위는 가운데가 오목하고 아래는 둥글다"""
    s=np.linspace(0,1,n); z=.955+.152*s; yc=1.1200+.0085*ss(s,0,.45)-.0030*ss(s,.70,1); w=.0300+.0060*ss(s,.05,.45)-.0050*ss(s,.55,.8); w=w*np.sqrt(np.clip(1-np.clip((s-.74)/.26,0,1)**2.4,0,1)); th=.0100*np.sqrt(np.clip(1-np.clip((s-.70)/.30,0,1)**2.2,.0,1))*(1-.25*s); a=np.linspace(-np.pi/2,np.pi/2,m); V=[];N=[];U=[];Wt=[]
    for i in range(n):
        for j in range(m): x=np.cos(a[j])*w[i]; up=np.sin(a[j])*th[i]; up+=(-.0034*np.exp(-(x/.0065)**2)*(a[j]>0))*np.sin(a[j])*ss(s[i],.05,.3)*(1-ss(s[i],.8,.98)); V.append((x,yc[i]+up,z[i])); N.append((np.cos(a[j])/max(w[i],1e-3),np.sin(a[j])/max(th[i],1e-3),.6/.02*ss(s[i],.85,1))); U.append((.5+.5*x/.036*(1 if a[j]>=0 else 1),s[i])); q=ss(z[i],1.010,1.065); r=1-ss(z[i],.955,.990); v=one('tong2')*q+one('tong1')*(1-q); hd=.12*(1-ss(z[i],.955,1.000)); Wt.append(v*(1-r)*(1-hd)+one('jaw')*r*(1-hd)+one('head')*hd)
    V=np.array(V); N=nz(np.array(N)); U=np.array(U); V[:,0]=np.where(np.abs(np.tile(a,n))>np.pi/2-1e-6,0,V[:,0]); N[V[:,0]<1e-9,0]=0; p.add(V,N,outward(V,grid(n,m),np.c_[V[:,0]+.001,V[:,1]-np.repeat(yc,m),np.zeros(len(V))]),np.array(Wt),at('tongue',U[:,0],U[:,1]),WET)
def nail(p,sdf,tip,prev,up,hw,ln,bone,nu,nv,back=.35,lift=.0009):
    """손가락 끝의 등에 얹힌 판: 살의 겉면을 찾아 그 위에 조금 띄우고, 둘레는 살 속으로 묻는다"""
    tip,prev,up=[np.array(q,float) for q in (tip,prev,up)]; d=nz(tip-prev); up=nz(up-d*(up@d)); sd=np.cross(up,d); u=np.linspace(-1,1,nu); v=np.linspace(0,1,nv); V_,U_=np.meshgrid(v,u,indexing='ij'); u,v=U_.ravel(),V_.ravel(); c=tip+d*ln*(v-back)[:,None]+sd*(hw*u*(1-.18*v**4)*np.sqrt(np.clip(1-.35*np.clip((v-.72)/.28,0,1)**2*u*u*2.2,0.05,1)))[:,None]
    t=np.linspace(.040,-.030,141); f=np.stack([sdf(c+up*q) for q in t],1); i=np.argmax(f<0,1); hit=np.take_along_axis(f,i[:,None],1)[:,0]<0; h=np.where(hit,t[i],np.nan); k=np.isnan(h); h=np.where(k,np.interp(np.arange(len(h)),np.where(~k)[0],h[~k]) if (~k).any() else 0,h); H=h.reshape(nv,nu); H=np.maximum(H,H[:,nu//2][:,None]-.55*hw*np.abs(np.linspace(-1,1,nu))[None]**2.2*1.0); mid=H[:,nu//2]; line=np.polyval(np.polyfit(np.linspace(0,1,nv)[:max(nv*2//3,2)],mid[:max(nv*2//3,2)],1),np.linspace(0,1,nv)); H=H+np.maximum(line-mid-.0010,0)[:,None]*.85      # (살은 끝에서 둥글게 꺾이지만 손톱은 곧게 뻗는다)
    H=H+lift; ed=(np.abs(u)>.999)|(v<.001); V=c+up*(H.ravel()-ed*.0024)[:,None]; G=V.reshape(nv,nu,3); N=nz(np.cross(np.gradient(G,axis=0),np.gradient(G,axis=1))).reshape(-1,3); N=np.where((N@up)[:,None]<0,-N,N); F=grid(nv,nu); p.add(V,N,outward(V,F,N),one(bone),at('nail',.5+.5*u*.98,.02+.96*v),HARD)
def nails(p,lv=0):
    nu,nv=((7,6),(5,4),(3,3))[lv]
    for q,b in zip(B.TOES,('toes_l',)*4): nail(p,B.foot,q[-1][:3],q[-2][:3],(0,1,0),q[-1][3]*.74,.0200,b,nu,nv)
    q=B.HALL; nail(p,B.foot,q[-1][:3],q[-2][:3],(-.25,1,0),q[-1][3]*.74,.0250,'hall_l',nu,nv)
    q=B.THUMB; nail(p,B.hand,q[-1][:3],q[-2][:3],(.35,.2,1),q[-1][3]*.80,.0170,'t2_l',nu,nv)
    if lv<2:
        for i,q in enumerate(B.FING): nail(p,B.hand,q[-1][:3],q[-2][:3],(0,-.5,-1),q[-1][3]*.78,.0190,'f%db_l'%(i+1),nu,nv)
def build(lv=0):
    """lv 0 가까이, 1 중간, 2 멀리"""
    p=Parts(); eyeball(p,(28,16,8)[lv],(14,6,3)[lv]); teeth(p,lv)
    if lv<2: gum(p,UP,1,'head',(26,12)[lv],(7,5)[lv]); gum(p,LO,-1,'jaw',(24,11)[lv],(7,5)[lv])
    tongue(p,(18,9,5)[lv],(11,7,4)[lv])
    if lv<2: nails(p,lv)
    return p
