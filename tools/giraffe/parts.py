"""몸에 붙는 작은 조각들: 눈알, 혀, 이빨, 잇몸. 색은 가죽 그림의 빈 자리에 그려 둔 작은 그림(swatch)에서 가져온다. (사자, 고릴라의 parts.py와 같은 길. 눈꺼풀은 몸의 살갗이 그대로 눈알 위를 미끄러진다)
   혀는 길게 내민 모양 그대로 만들어 묶고, 입안에 있을 때는 뼈를 줄여 접는다(bones.py의 TONGUE)."""
from place import W, O
import numpy as np, cv2, bones as BN, body as B
IX=BN.IX; NB=BN.NB; ss=B.ss; nz=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12); S=2048
SIZE=dict(tongue=(0,0,150,335),eye=(155,0,250,250),gum=(155,255,250,80),tooth=(410,0,95,190),black=(410,195,185,140),dark=(510,0,85,60),rust=(510,65,85,125)); SW={}      # unfold.py가 비워 둔 네모(600 x 340) 안의 자리
def layout():
    """펼친 가죽의 비워 둔 네모 안에 작은 그림들의 자리를 잡는다."""
    import json, unfold as UF; x0,y0,x1,y1=np.load(W+'near_uv.npz')['sheet']; k=np.array([(x1-x0)*S/UF.SHEET[0],(y1-y0)*S/UF.SHEET[1]]); o=np.array([x0*S,(1-y1)*S]); r={}
    for n,(x,y,w,h) in SIZE.items(): a=np.ceil(o+k*[x,y]).astype(int); b=np.floor(o+k*[x+w,y+h]).astype(int); r[n]=[int(a[0]),int(a[1]),int(b[0]-a[0]),int(b[1]-a[1])]
    json.dump(r,open(W+'swatch.json','w')); SW.clear(); SW.update(r); return r
def _sw():
    if not SW: import json; SW.update(json.load(open(W+'swatch.json')))
    return SW
def at(k,u,v,pad=3): x,y,w,h=_sw()[k]; return np.stack(np.broadcast_arrays((x+pad+np.asarray(u,float)*(w-2*pad))/S,1-(y+pad+np.asarray(v,float)*(h-2*pad))/S),-1)      # v: 위에서 아래로
IRIS=63.0; EDGE=88.0      # 홍채의 반각, 그림의 가장자리에 닿는 각
# ---- 작은 그림들
def noise(w,h,f,rs,o=3):
    a=np.zeros((h,w),np.float32); k=1.0
    for i in range(o): g=rs.rand(max(int(h*f*2**i),2)+1,max(int(w*f*2**i),2)+1).astype(np.float32); a+=cv2.resize(g,(w,h),interpolation=cv2.INTER_CUBIC)*k; k*=.5
    return (a-a.mean())/a.std()
def paint(im,seed=5):
    """im: 가죽 그림(sRGB, BGR 8비트). 빈 자리에 그려 넣는다."""
    _sw(); rs=np.random.RandomState(seed); C=lambda *q: np.array(q[::-1],np.float32); mix=lambda a,b,t: a*(1-t[...,None])+b*t[...,None]
    def put(k,a): x,y,w,h=SW[k]; im[y:y+h,x:x+w]=np.clip(a,0,255).astype(np.uint8)
    # 눈: 거의 검은 밤색 홍채에 옆으로 길쭉한 눈동자, 아래쪽은 빛을 받아 조금 밝고, 홍채의 끝에 옅은 잿빛 테(옆 사진), 흰자는 구석에만 짙은 갈색
    x,y,w,h=SW['eye']; X,Y=np.meshgrid(np.linspace(-1,1,w),np.linspace(-1,1,h)); R=np.hypot(X,Y)*EDGE; r=R/IRIS; a=np.arctan2(Y,X); fb=np.zeros_like(r)
    for k in range(5): n=[43,71,109,157,233][k]; am=rs.rand(n); fb+=np.interp((a+np.pi)/(2*np.pi)*n%n,np.arange(n+1),np.r_[am,am[:1]])/(1+.3*k)
    fb=(fb-fb.mean())/fb.std(); cr=noise(w,h,.05,rs); lo=np.clip(Y*EDGE/IRIS*1.25+.10,0,1); s=mix(C(13,12,12),C(60,58,57),lo*ss(r,.30,.66)); s=s*(1+.09*fb*ss(r,.40,.60)+.05*cr)[...,None]; s=mix(s,C(13,11,11),ss(r,.84,.98)*.80)
    px=X*EDGE/IRIS; py=Y*EDGE/IRIS; pu=(np.abs(px)/.66)**2.6+(np.abs(py)/.37)**2.2; s=mix(s,C(7,6,6),1-ss(pu,.55,1.45)); s=s*(1-.55*(1-ss(Y,-.42,-.02)))[...,None]
    ring=np.exp(-((r-1.045)/.030)**2)*ss(Y,-.05,.30); sc=mix(C(13,10,9),C(26,18,15),ss(r,1.05,1.4)); ve=cv2.GaussianBlur((np.abs(noise(w,h,.10,rs,2))<.10).astype(np.float32),(0,0),.8); sc=mix(sc,C(36,18,15),ve*.35*ss(r,1.2,1.6)); s=mix(s,sc,ss(r,1.0,1.10)); s=mix(s,C(52,48,46),ring*.5); put('eye',s)
    # 혀: 앞쪽 절반은 푸르스름한 검은빛, 뿌리로 갈수록 자줏빛 분홍, 잔돌기 (v 0 이 뿌리 -> 1 끝)
    x,y,w,h=SW['tongue']; u=np.linspace(-1,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(140,92,100),C(66,55,72),ss(v+.05*noise(w,h,.03,rs),.28,.62)); t=mix(t,C(44,39,52),ss(v,.62,.95)*.75); t=mix(t,t*.62,np.exp(-(u/.05)**2)*.6*ss(v,.05,.25)*(1-ss(v,.80,.96))); gx=np.sin((v*h/5+np.floor(u*w/2/6)%2*.5)*2*np.pi)*np.sin(u*w/2/6*2*np.pi); t=t*(1+.10*gx*(1-ss(np.abs(u),.80,1))+.08*noise(w,h,.06,rs))[...,None]; put('tongue',t)
    # 잇몸: 짙은 잿빛 자주에 분홍 얼룩 (v 0 이 뿌리 -> 1 살 쪽)
    x,y,w,h=SW['gum']; v=np.linspace(0,1,h)[:,None].repeat(w,1); g=mix(C(150,104,102),C(84,62,66),ss(v,.05,.7)); g=mix(g,C(46,38,42),ss(noise(w,h,.05,rs)+1.5*(v-.5),.35,1.05)*.85); g=g*(1+.05*noise(w,h,.12,rs))[...,None]; put('gum',g)
    # 이빨: 뿌리는 누런 갈색이고 끝은 상앗빛, 세로로 가는 금 (풀물이 들었다)
    x,y,w,h=SW['tooth']; u=np.linspace(0,1,w)[None].repeat(h,0); v=np.linspace(0,1,h)[:,None].repeat(w,1); t=mix(C(112,80,48),C(182,156,112),ss(v,.0,.42)); t=mix(t,C(208,190,150),ss(v,.42,1)); cr=np.interp((u*w)%w,np.arange(w),rs.randn(w)); cr=cv2.GaussianBlur(cr.astype(np.float32),(0,0),1.1); t=t*(1+.04*cr/cr.std()+.03*noise(w,h,.06,rs))[...,None]; t=mix(t,C(84,58,34),ss(noise(w,h,.05,rs),.9,2.1)*.40*(1-ss(v,.5,.9))); put('tooth',t)
    # 꼬리 술과 뿔 끝, 속눈썹의 검은 털 / 눈 속의 어둠 / 갈기의 붉은 밤색(뒤 사진의 갈기)
    x,y,w,h=SW['black']; u=np.linspace(0,1,w)[None].repeat(h,0); put('black',mix(C(25,22,23),C(70,66,65),ss(u,.30,.95))*(1+.12*noise(w,h,.02,rs))[...,None]); x,y,w,h=SW['dark']; put('dark',np.broadcast_to(C(16,12,12),(h,w,3))*1.0); x,y,w,h=SW['rust']; v=np.linspace(0,1,h)[:,None].repeat(w,1); u=np.linspace(-1,1,w)[None].repeat(h,0); ramp=np.stack([np.interp(v,[0,.14,.32,.55,.78,1],k) for k in ([154,156,138,112,84,64],[120,114,86,58,39,27],[92,78,50,29,19,13])],-1)[...,::-1]; put('rust',ramp*(1+.16*u+.05*noise(w,h,.05,rs))[...,None]*np.array([1-.10*u,np.ones_like(u),1+.04*u]).transpose(1,2,0)); return im      # (v 0 뿌리 -> 1 끝: 옆 사진의 갈기에서 잰 색)
# ---- 조각을 모으는 그릇
class Parts:
    def __init__(o): o.V=[];o.N=[];o.U=[];o.W=[];o.M=[];o.F=[];o.n=0
    def add(o,V,N,F,Wt,U,M):
        V=np.asarray(V,float); n=len(V); o.V.append(V); o.N.append(nz(np.asarray(N,float))); o.U.append(np.broadcast_to(np.asarray(U,float),(n,2)).copy()); Wt=np.asarray(Wt,float); o.W.append(np.tile(Wt,(n,1)) if Wt.ndim==1 else Wt); M=np.asarray(M,float); o.M.append(np.tile(M,(n,1)) if M.ndim==1 else M); o.F.append(np.asarray(F,int)+o.n); o.n+=n
    def done(o): return dict(V=np.concatenate(o.V),N=np.concatenate(o.N),U=np.concatenate(o.U),W=np.concatenate(o.W),M=np.concatenate(o.M)),np.concatenate(o.F)
def one(b): w=np.zeros(NB); w[IX[b]]=1; return w
WET,HAIR,HARD,EYE,SKIN=(.35,0,0,0),(.6,0,0,0),(.8,0,0,0),(1.0,0,0,0),(.2,0,0,0)
def outward(V,F,N): k=(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])*N[F].mean(1)).sum(1)<0; F=F.copy(); F[k]=F[k][:,::-1]; return F
def grid(a,b,wrap=False):
    i=np.arange(a*b).reshape(a,b); j=np.roll(i,-1,1) if wrap else i[:,1:]; i=i if wrap else i[:,:-1]; q=[i[:-1],i[1:],j[1:],j[:-1]]; return np.r_[np.stack([q[0],q[1],q[2]],-1).reshape(-1,3),np.stack([q[0],q[2],q[3]],-1).reshape(-1,3)]
def eyeball(p,nu,nv,mx=86.0):
    """눈알: 보는 쪽의 극에서 바깥으로. 홍채 앞은 각막만큼 조금 불룩하다. 눈동자는 눈구석을 잇는 줄을 따라 길쭉하다"""
    c,e,g,n=B.eye_axes(); r=B.EYE['r']; th=np.radians(np.r_[np.linspace(0,IRIS+4,nv//2+1)[1:],np.linspace(IRIS+4,mx,nv-nv//2+1)[1:]]); a=np.linspace(0,2*np.pi,nu,endpoint=False); T,A=np.meshgrid(th,a,indexing='ij'); d=n*np.cos(T)[...,None]+(-e*np.cos(A)[...,None]+g*np.sin(A)[...,None])*np.sin(T)[...,None]; D=np.r_[n[None],d.reshape(-1,3)]
    t=np.degrees(np.r_[0,T.ravel()]); aa=np.r_[0,A.ravel()]; k=t/EDGE; U=at('eye',.5+.5*np.clip(k*np.cos(aa),-1,1),.5-.5*np.clip(k*np.sin(aa),-1,1)); F=grid(nv,nu,True)+1; F=np.r_[np.array([(0,1+j,1+(j+1)%nu) for j in range(nu)]),F]; V=c+D*(r*(1-.004)+.0016*np.clip(1-(t/(IRIS+4))**2,0,1))[:,None]; p.add(V,D,outward(V,F,D),one('head'),U,EYE)
def tooth(p,c,ax,ln,ra,rb,al,bone,bend=(0,0,0),n=7,k=5,blunt=.10,root=.004,pw=1.7):
    """휜 원뿔: c 뿌리의 가운데, ax 끝 쪽, al 줄 방향, ra 줄 방향 반지름, rb 두께 반지름. pw: 클수록 끝이 뭉툭(어금니)"""
    c=np.array(c,float); ax=nz(np.array(ax,float)); al=np.array(al,float); al=nz(al-ax*(al@ax)); sd=np.cross(ax,al); bend=np.array(bend,float); t=np.linspace(0,1,k+1)**(.8 if pw>2 else 1); V=[];N=[];U=[]
    for i,q in enumerate(t):
        r=np.sqrt(max(1-q**pw,0))*(1-blunt*q)+.02*(q<1); C_=c-ax*root*(1-q)+ax*ln*q+bend*ln*q*q
        for j in range(n): a=2*np.pi*j/n; d=al*np.cos(a)*ra+sd*np.sin(a)*rb; V.append(C_+d*r); N.append(nz(al*np.cos(a)/ra+sd*np.sin(a)/rb)+ax*(q**2*1.4)*1.0); U.append((abs(2*j/n-1),q))
    V=np.array(V); N=np.array(N); U=np.array(U); p.add(V,N,outward(V,grid(k+1,n,True),V-(c+ax*ln*.4)),one(bone),at('tooth',U[:,0]*.9+.05,U[:,1]),HARD)
def teeth(p,lv=0):
    """아래턱의 앞니 여덟(주걱 모양)과 위아래의 어금니. 위턱의 앞에는 이가 없고 단단한 잇몸뿐이다(되새김질하는 짐승)"""
    if lv==2: return
    n,k=((9,5),(6,3))[lv]
    for x,z,y,w,l,sp in ((.0055,2.2955,4.1770,.0056,.0175,.06),(.0168,2.2935,4.1775,.0058,.0170,.20),(.0280,2.2880,4.1785,.0058,.0160,.42),(.0385,2.2790,4.1805,.0064,.0145,.70)): tooth(p,(x,y,z),(.10*sp,.72,.60),l,w,.0034,(1.0,0,-sp),'jaw',(0,.10,-.06),n,k,-.25,.006,3.4)      # (끝으로 갈수록 넓어진다)
    for i in range(6 if lv==0 else 3):
        q=i/(5 if lv==0 else 2); z=1.985+.125*q; r=(.0115,.0105) if lv==0 else (.022,.0105)
        tooth(p,(.0350,4.2860,z),(.05,-1,0),.0150,r[0],r[1],(0,0,1),'head',(0,0,0),n,k,.08,.004,5.0); tooth(p,(.0320,4.2455,z),(.05,1,0),.0140,r[0],r[1]*.85,(0,0,1),'jaw',(0,0,0),n,k,.08,.004,5.0)
def gum(p,n=16,m=7):
    """아래 앞니의 뿌리를 감싼 잇몸"""
    Q=np.array([(0,2.2945,4.1745),(.012,2.2935,4.1748),(.0235,2.2895,4.1755),(.0345,2.2815,4.1772),(.0440,2.2690,4.1800),(.0480,2.2540,4.1830)]); t=np.linspace(0,1,len(Q)); s=np.linspace(0,1,n); q=np.stack([np.interp(s,t,Q[:,k]) for k in range(3)],1); d=nz(np.gradient(q[:,[0,1]],axis=0)); o=np.c_[-d[:,1],d[:,0]]; a=np.linspace(0,np.pi,m); V=[];N=[];U=[]
    for i in range(n):
        for j in range(m): c,sn=np.cos(a[j]),np.sin(a[j]); O_=np.array([o[i,0],0,o[i,1]]); V.append([q[i,0],q[i,2],q[i,1]]+O_*c*.0068+np.array([0,.0052*sn-.0022,0])); N.append(O_*c/.0068+np.array([0,sn/.0052,0])); U.append((s[i],min(1,abs(c)**1.4)))
    V=np.array(V); N=np.array(N); U=np.array(U); V[:,0]=np.maximum(V[:,0],0); p.add(V,N,outward(V,grid(n,m),N),one('jaw'),at('gum',U[:,0],U[:,1]),WET)
def tongue_line(s):
    """혀의 가운데 선: s 0 뿌리 ~ 1 끝 -> (y, z)"""
    Q=np.array(list(BN.TONGUE)+[BN.TTIP]); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1))]; return np.interp(s,d/d[-1],Q[:,0]),np.interp(s,d/d[-1],Q[:,1]),d/d[-1]
def tongue(p,n,m):
    """반쪽 혀(거울로 붙인다): 뿌리에서 끝으로. 위는 가운데가 조금 오목하고 끝은 뾰족하게 둥글다"""
    s=np.linspace(0,1,n); s=s-.35*s*(1-s)*(s-.5); yc,zc,J=tongue_line(s); yc=yc-.0045*np.sin(np.pi*np.clip(s/.9,0,1))*0; w=.0275-.0035*ss(s,.25,.60)-.0055*ss(s,.60,.92); w=w*np.sqrt(np.clip(1-np.clip((s-.86)/.14,0,1)**2.2,0,1)); th=(.0105-.0045*ss(s,.1,.7))*np.sqrt(np.clip(1-np.clip((s-.90)/.10,0,1)**2.2,0,1)); a=np.linspace(-np.pi/2,np.pi/2,m); V=[];N=[];U=[];Wt=[]; h=.045
    c=[ss(s,J[i]-h,J[i]+h) for i in range(1,5)]; q=[np.ones(n)]+c+[np.zeros(n)]; bw=np.stack([q[i]-q[i+1] for i in range(5)],1); hd=1-ss(s,0,.10)
    for i in range(n):
        b=np.zeros(NB)
        for k in range(5): b[IX['tong%d'%(k+1)]]=bw[i,k]*(1-hd[i])
        b[IX['jaw']]=hd[i]
        for j in range(m): x=np.cos(a[j])*w[i]; up=np.sin(a[j])*th[i]; up+=(-.0026*np.exp(-(x/.006)**2)*(a[j]>0))*np.sin(a[j])*ss(s[i],.05,.2)*(1-ss(s[i],.84,.98)); V.append((x,yc[i]+up,zc[i])); N.append((np.cos(a[j])/max(w[i],1e-3),np.sin(a[j])/max(th[i],1e-3),.6/.014*ss(s[i],.90,1))); U.append((.5+.5*x/.028,s[i])); Wt.append(b)
    V=np.array(V); N=nz(np.array(N)); U=np.array(U); V[:,0]=np.where(np.abs(np.tile(a,n))>np.pi/2-1e-6,0,V[:,0]); N[V[:,0]<1e-9,0]=0; p.add(V,N,outward(V,grid(n,m),np.c_[V[:,0]+.001,V[:,1]-np.repeat(yc,m),np.zeros(len(V))]),np.array(Wt),at('tongue',U[:,0],U[:,1]),WET)
def build(lv=0):
    """lv 0 가까이, 1 중간, 2 멀리"""
    p=Parts(); eyeball(p,(32,18,9)[lv],(16,8,4)[lv]); teeth(p,lv)
    if lv==0: gum(p)
    tongue(p,(34,14,6)[lv],(11,7,4)[lv]); return p
