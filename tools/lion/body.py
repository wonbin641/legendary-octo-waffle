"""덩어리 만들기: 몸통(shape.Q) + 다리와 발 + 귀 + 꼬리 + 얼굴(눈구멍, 코, 입)을 3D 격자의 거리함수로 합치고 겉면을 뽑는다. 왼쪽 반(+x)만 만들고 거울로 붙인다.
   앞 +z, 동물의 왼쪽 +x, 위 +y, 단위 m. 옆 사진의 가까운 다리로 네모반듯하게 선 자세. 입은 다문 채로 입술 사이와 입 속이 비어 있어 턱뼈로 벌린다."""
import numpy as np, sys, time
from scipy.interpolate import PchipInterpolator as PC
from scipy.ndimage import map_coordinates, spline_filter
from scipy.spatial import cKDTree
import shape as SH
from place import K, zy, uv, O, W
def smin(a,b,k): h=np.clip(0.5+0.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
# ---- 다리: 옆 사진의 높이 v마다 앞·뒤 끝(u), 안·바깥(x), 모난 정도
LX=.14
FORE=[(470,1190,1184,.090,.096,2.1),(505,1212,1164,.075,.120,2.1),(548,1238,1144,.070,.158,2.1),(595,1262,1122,.067,.190,2.1),(640,1277,1102,.066,.211,2.1),(680,1284,1092,.068,.224,2.1),(720,1281,1090,.073,.226,2.1),(755,1276,1092,.078,.223,2.1),(790,1269,1098,.082,.218,2.15),(820,1263,1108,.085,.213,2.15),(850,1258,1119,.086,.208,2.2),(880,1255,1129,.087,.203,2.2),(910,1252,1134,.087,.199,2.2),(940,1250,1137,.087,.196,2.2),(970,1250,1141,.087,.193,2.25),
 (1000,1251,1146,.086,.191,2.3),(1030,1254,1148,.085,.191,2.4),(1060,1256,1149,.084,.192,2.4),(1085,1260,1152,.083,.193,2.4),(1105,1268,1158,.081,.196,2.4),(1125,1276,1162,.079,.200,2.4),(1146,1280,1165,.078,.202,2.4),(1172,1255,1180,.098,.182,2.3)]
HIND=[(405,580,573,.085,.092,2.1),(428,605,555,.068,.115,2.1),(452,628,530,.059,.138,2.1),(480,650,508,.053,.165,2.1),(515,670,492,.048,.190,2.1),(560,686,482,.044,.212,2.1),(610,694,475,.043,.226,2.1),(660,696,471,.047,.231,2.1),(700,690,470,.053,.229,2.1),(735,680,470,.060,.223,2.1),(765,661,470,.068,.214,2.1),(795,637,470,.076,.203,2.15),(825,611,469,.083,.194,2.15),(855,588,468,.088,.188,2.2),(885,571,467,.092,.184,2.2),
 (915,556,462,.095,.181,2.2),(940,545,449,.096,.180,2.25),(960,536,440,.096,.180,2.3),(980,527,438,.097,.179,2.3),(1000,523,441,.098,.178,2.3),(1030,521,446,.099,.177,2.3),(1060,523,450,.099,.177,2.3),(1090,530,454,.097,.179,2.3),(1115,542,458,.094,.182,2.3),(1138,550,462,.090,.186,2.3),(1164,530,476,.108,.170,2.3)]
def table(T): return np.array([(zy(0,v,LX)[1],zy(f,v,LX)[0],zy(r,v,LX)[0],a,b,n) for v,f,r,a,b,n in T])
FORE,HIND=table(FORE),table(HIND)
def leg(X,Y,Z,T):
    T=T[np.argsort(T[:,0])]; y=T[:,0]; c=np.clip(Y,y[0],y[-1]); zf,zr,xi,xo,n=[PC(y,T[:,k])(c) for k in range(1,6)]
    zc=(zf+zr)/2; a=(zf-zr)/2; xc=(xi+xo)/2; b=(xo-xi)/2; q=(np.abs((Z-zc)/a)**n+np.abs((X-xc)/b)**n)**(1/n); return np.maximum(np.maximum((q-1)*np.minimum(a,b),Y-y[-1]),y[0]-Y)
def ell(X,Y,Z,c,r,ang=0.0):
    """옆면에서 ang(도)만큼 돈 타원체: c=(x,y,z), r=(x, 위, 앞)"""
    a=np.radians(ang); dy=Y-c[1]; dz=Z-c[2]; p=dz*np.cos(a)+dy*np.sin(a); q=-dz*np.sin(a)+dy*np.cos(a); k=np.sqrt(((X-c[0])/r[0])**2+(q/r[1])**2+(p/r[2])**2); return (k-1)*min(r)
def tube(X,Y,Z,T,pad=.09,n=2.0):
    """(z, y, x, 옆면에서의 반두께, 좌우 반폭)을 잇는 휜 대롱"""
    T=np.array(T,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(T[:,:3],axis=0),axis=1))]; t=np.linspace(0,d[-1],1200); C=np.stack([PC(d,T[:,k])(t) for k in range(5)],1); lo=C[:,:3].min(0)-pad; hi=C[:,:3].max(0)+pad; m=(Z>lo[0])&(Z<hi[0])&(Y>lo[1])&(Y<hi[1])&(X>lo[2])&(X<hi[2]); out=np.full(X.shape,9.0,np.float32)
    if not m.any(): return out
    p=np.c_[Z[m],Y[m],X[m]]; k=cKDTree(C[:,:3]).query(p)[1]; r=p-C[k,:3]; e=np.hypot(r[:,0],r[:,1]); q=((e/C[k,3])**n+(np.abs(r[:,2])/C[k,4])**n)**(1/n); out[m]=(q-1)*np.minimum(C[k,3],C[k,4]); return out
# ---- 발: 네 발가락과 발바닥 살. x 가운데, 발가락마다 (옆 자리, 끝 z, 반폭)
PAW={'f':dict(x=.142,heel=.462,mid=.545,w=.083,h=.050,toes=((-.0585,.652,.0265),(-.0205,.676,.0275),(.0205,.676,.0275),(.0585,.648,.0265)),pad=(.548,.054,.040)),
     'h':dict(x=.140,heel=-.600,mid=-.535,w=.071,h=.046,toes=((-.0500,-.462,.0235),(-.0175,-.441,.0245),(.0175,-.441,.0245),(.0500,-.465,.0235)),pad=(-.537,.045,.034))}
def paw(X,Y,Z,p):
    x,hl,md,w,h=p['x'],p['heel'],p['mid'],p['w'],p['h']; b=ell(X,Y,Z,(x,h*.96,md+.010),(w*.97,h*1.02,.066)); b=smin(b,ell(X,Y,Z,(x,h*.90,hl+.050),(w*.74,h*.98,.056)),.030); t=None
    for dx,tip,r in p['toes']:
        c=(x+dx,r*1.28,tip-.044); e=ell(X,Y,Z,c,(r,r*1.18,.047),-10); e=smin(e,ell(X,Y,Z,(x+dx*.97,h*1.16,tip-.064),(r*.93,r*.95,.034),-18),.016); t=e if t is None else smin(t,e,.0045)
    b=smin(b,t,.018); z0,pw,pl=p['pad']; pad=ell(X,Y,Z,(x,.013,z0+.004),(pw*.86,.0150,pl*.86))
    for q in (-1,0,1): pad=smin(pad,ell(X,Y,Z,(x+q*pw*.60,.0125,z0-pl*.42),(pw*.44,.0140,pl*.52)),.007)
    for dx,tip,r in p['toes']: pad=np.minimum(pad,ell(X,Y,Z,(x+dx*.95,.0118,tip-.047),(r*.66,.0130,.0225)))
    return smax(b,.0085-Y,.010),smax(pad,.0005-Y,.003)
# ---- 꼬리(옆 사진 그대로 뒤로 늘어뜨린 자세), (u, v, 반지름)
TAIL=[(524,496,.046),(502,518,.0465),(487,548,.0425),(473,588,.0375),(459,640,.0350),(450,680,.0340),(438,734,.0325),(423,766,.0310),(405,792,.0295),(380,818,.0275),(350,842,.0255),(315,864,.0238),(280,878,.0225),(248,884,.0212),(222,880,.0190),(198,869,.0155),(176,853,.0105)]
def tail_line(): return np.array([(*zy(u,v),r) for u,v,r in TAIL])
# 꼬리 밑: 두 엉덩이 사이로 움푹 들어가 배로 이어진다(가운데가 넓적다리보다 뒤로 나오면 다리가 앞으로 갈 때 살이 뾰족하게 남는다)
def cleft(X,Y,Z): return np.sqrt((1.7*X)**2+(Z+.70)**2)-np.interp(Y,[.52,.60,.62,.70,.78,.85,.92,1.0],[-.10,.180,.185,.150,.125,.105,.085,.0])
def hang(Y): return ss(-np.asarray(Y),-1.00,-.93)      # 0: 엉덩이에 붙은 뿌리, 1: 떨어져 늘어진 데
def tail(X,Y,Z): return tube(X,Y,Z,[(z,y,0,r,r*w) for (z,y,r),w in zip(tail_line(),np.interp(np.arange(len(TAIL)),[0,2,6,12,16],[1.16,1.26,1.22,1.08,1.0]))],pad=.12)      # (뒤 사진에서 옆보다 넓다)
# ---- 귀: 둥근 잔. 앞-바깥으로 열려 있다
EAR=dict(c=(.199,1.434,.937),up=(.66,.75,-.08),open=(.42,-.12,.90),r=(.065,.069,.044),root=(.124,1.384,.930))
def ear_axes():
    u=np.array(EAR['up'],float); u/=np.linalg.norm(u); o=np.array(EAR['open'],float); o-=u*(o@u); o/=np.linalg.norm(o); return np.cross(u,o),u,o
def _el(a,b,e,r): k=np.sqrt((a/r[0])**2+(b/r[1])**2+(e/r[2])**2); g=np.sqrt((a/r[0]**2)**2+(b/r[1]**2)**2+(e/r[2]**2)**2)+1e-6; return (k-1)*k/g
def ear(X,Y,Z):
    """(겉, 속): 겉은 뿌리까지 이어진 덩어리, 속은 파낼 자리"""
    s,u,o=ear_axes(); c=EAR['c']; d=[X-c[0],Y-c[1],Z-c[2]]; a,b,e=[sum(q[i]*d[i] for i in range(3)) for q in (s,u,o)]; r=EAR['r']; w=smax(_el(a,b,e,r),e-.012,.007); R=np.array(EAR['root']); C=np.array(c)-u*.022-o*.012; ax=C-R; L=np.linalg.norm(ax); ax/=L; q=[X-R[0],Y-R[1],Z-R[2]]; al=np.clip(sum(ax[i]*q[i] for i in range(3)),0,L); ra=np.sqrt(sum((q[i]-ax[i]*al)**2 for i in range(3))); w=smin(w,ra-.040,.020)
    return w,_el(a,b-.002,e-.0075,(r[0]-.0065,r[1]-.0075,r[2]-.0045))
# ---- 눈: 뜬 눈의 테두리는 앞 사진의 픽셀(바깥 눈구석에서 안쪽 눈구석으로, 위와 아래), 깊이는 만든 얼굴의 겉에서(eye_fit)
OUTU=np.array([(916.4,465.9),(907.7,460.0),(899.0,453.5),(886.0,450.2),(875.1,453.5),(867.5,462.6),(863.2,474.6),(861.0,493.0)]); OUTD=np.array([(916.4,465.9),(912.1,476.1),(903.4,485.2),(892.5,490.9),(881.7,492.0),(871.9,490.5),(865.5,491.5),(861.0,493.0)])
RAY=np.array([0,np.sin(np.radians(17)),np.cos(np.radians(17))]); EYE=dict(r=.0320,out=.0075)
def ray0(q): q=np.atleast_2d(q); return np.c_[(q[:,0]-778)/1160,1.262+(580-q[:,1])/1160/RAY[2],np.full(len(q),1.15)]      # 앞 사진의 픽셀 -> 그 줄 위의 한 점(z 1.15에서; 줄은 RAY 쪽으로)
def eye_fit(Q):
    s=np.linspace(-.13,.05,361); f=lambda p: face(base(p[:,0],p[:,1],p[:,2],Q),p[:,0],p[:,1],p[:,2],False); I=np.eye(3)*.012; N=[]
    for k,q in (('a',OUTU[-1]),('b',OUTU[0])):
        L=ray0(q)+RAY*s[:,None]; g=f(L); p=L[np.where(g<0)[0].max()]; EYE[k]=tuple(p); N.append([f((p+I[j])[None])[0]-f((p-I[j])[None])[0] for j in range(3)])
    n=np.sum([np.array(q)/np.linalg.norm(q) for q in N],0); EYE['n']=tuple(n/np.linalg.norm(n)); m,e,g,n,h=eye_axes(); print('눈:',np.round(EYE['a'],4),np.round(EYE['b'],4),'보는 쪽',np.round(EYE['n'],3),'눈꺼풀의 축',np.round(e,3))
    for k,O_,mg in (('U',OUTU,(-.0008,-.0014)),('D',OUTD,(.0010,.0008))):      # 눈구멍: 살갗의 모서리가 둥글어 2 mm쯤 넓어 보이므로 그만큼 작게 뚫는다
        p=ray0(O_); p=p+RAY*(((m-p)@n)/(RAY@n))[:,None]; a=(p-m)@e; b=(p-m)@g; o=np.argsort(a); w=np.sqrt(np.clip(1-(a[o]/h)**2,0,1)); EYE[k]=(a[o],b[o]+mg[0]+(mg[1]-mg[0])*w)
def eye_axes():
    a,b=np.array(EYE['a']),np.array(EYE['b']); e=b-a; L=np.linalg.norm(e); e/=L; n=np.array(EYE['n']); n-=e*(n@e); n/=np.linalg.norm(n); f=np.cross(n,e); f=f if f[1]>0 else -f; m=(a+b)/2; return m,e,f,n,L/2
def eye_c(): m,e,f,n,h=eye_axes(); return m-n*(EYE['r']-EYE['out'])
# ---- 입: 입술 선의 높이(가운데가 높고 옆이 낮다), 입꼬리
ZC=1.112      # 입꼬리의 z
def lipy(x,z): x=np.abs(x); return 1.1205+.0330*(1-ss(x,.004,.070))*ss(z,1.195,1.270)+.0065*(1-ss(z,1.110,1.160))
JAW=(.958,1.222)      # 턱의 축 (z, y)
def mouth(f,X,Y,Z):
    m=(Z>.985)&(Z<1.34)&(Y>1.03)&(Y<1.26)&(X<.13); g=np.full(X.shape,9.0,np.float32)
    if not m.any(): return f
    x,y,z=X[m],Y[m],Z[m]; h=y-lipy(x,z); d=-f[m]; slot=np.maximum(np.abs(h)-.0036,ZC-z)      # 입술 사이
    in_=d-.0150; up=.0225*ss(in_,0,.018)+.002; dn=.0230*ss(in_,0,.016)+.002; cav=np.maximum(np.maximum(h-up,-h-dn),-in_*.9); cav=np.maximum(cav,1.000-z); cav=np.where(z<ZC,np.maximum(cav,x-.072+.30*(ZC-z)),cav)
    g[m]=smin(slot,cav,.003); return smax(f,-g,.0022)
_QC=None
def trunk(X,Y,Z,Q):
    global _QC
    if _QC is None or _QC[0] is not Q: _QC=(Q,spline_filter(Q.astype(np.float64),order=3),np.gradient(Q,SH.H*K))
    u,v=uv(Z,Y); gi=(u-SH.U0)/SH.H; gj=(v-SH.V0)/SH.H; q=map_coordinates(_QC[1],[gj,gi],order=3,mode='nearest',prefilter=False); gy,gx=_QC[2]; g=np.hypot(map_coordinates(gx,[gj,gi],order=1,mode='nearest'),map_coordinates(gy,[gj,gi],order=1,mode='nearest')); return (X*X-q)/np.sqrt(4*X*X+g*g+1e-5)
P=lambda u,v,x=0.0:(lambda q:(x,q[1],q[0]))(zy(u,v,x))
def limbs(X,Y,Z):
    f=leg(X,Y,Z,FORE); f=smin(f,ell(X,Y,Z,P(1165,580,.150),(.062,.115,.066),-12),.06); f=smin(f,ell(X,Y,Z,P(1112,806,.150),(.036,.040,.030)),.030)                                  # 팔꿈치
    f=smin(f,ell(X,Y,Z,P(1153,1082,.146),(.017,.020,.016)),.012)      # 손목의 살
    h=leg(X,Y,Z,HIND); h=smin(h,ell(X,Y,Z,P(458,968,.138),(.030,.034,.024)),.022)                                  # 뒤꿈치 뼈
    h=smax(h,-ell(X,Y,Z,P(493,900,.204),(.021,.062,.012),-14),.022); h=smax(h,-ell(X,Y,Z,P(493,900,.074),(.020,.062,.012),-14),.022)      # 힘줄 앞의 골
    return f,h
NOSE=[(1.3065,1.2515,.0235,.0042,.0044),(1.3030,1.2560,.0325,.0056,.0058),(1.2940,1.2600,.0435,.0042,.0048),(1.2790,1.2625,.0530,.0027,.0036),(1.2630,1.2640,.0600,.0015,.0026)]      # 콧구멍: 코끝 옆에서 바깥 위로 돌아가는 쉼표
def nose_hole(X,Y,Z,pad): return smin(ell(X,Y,Z,(.0310,1.2555,1.2970),(.0098,.0074,.0270),20),tube(X,Y,Z,NOSE,pad=pad),.005)
def face(f,X,Y,Z,eyes=True,holes=True):
    f=smin(f,ell(X,Y,Z,(.054,1.182,1.226),(.050,.040,.050)),.030)                                                  # 수염 자리
    f=smin(f,ell(X,Y,Z,(.030,1.095,1.234),(.036,.030,.038)),.024)                                                  # 턱 끝
    f=smin(f,ell(X,Y,Z,(.080,1.3965,1.100),(.036,.012,.018),-14),.040)                                              # 눈썹뼈
    f=smin(f,ell(X,Y,Z,(.104,1.300,1.076),(.030,.024,.044),-14),.045)                                              # 광대뼈
    # 코: 앞이 판판하고 위가 넓은 세모난 코끝, 콧구멍은 쉼표 모양으로 바깥 위로 돌아간다
    f=smin(f,ell(X,Y,Z,(.022,1.254,1.284),(.034,.028,.030)),.014); f=smin(f,ell(X,Y,Z,(.055,1.262,1.258),(.0165,.0215,.030),-10),.012); f=smax(f,(Z+.16*(Y-1.250)+.10*X)-1.3165,.010)
    hole=nose_hole(X,Y,Z,.03); f=smax(f,-hole,.0040) if holes else f
    ph=np.sqrt(X*X+np.maximum(np.abs(Y-1.188)-.034,0)**2); f=f+.0055*np.exp(-(ph/.0042)**2)*ss(Z,1.24,1.27)          # 인중
    if not eyes: return f
    # 눈구멍: 앞이 낮은 아몬드. 앞 사진을 찍은 쪽(RAY)으로 뚫는다: 눈가의 깊이가 달라도 앞에서 본 테두리가 사진과 같다
    m,e,g,n,h=eye_axes(); d=[X-m[0],Y-m[1],Z-m[2]]; c=sum(n[i]*d[i] for i in range(3)); q=e-n*((RAY@e)/(RAY@n)); r=g-n*((RAY@g)/(RAY@n)); a=sum(q[i]*d[i] for i in range(3)); b=sum(r[i]*d[i] for i in range(3)); al=np.maximum(np.maximum(b-np.interp(a,*EYE['U']),np.interp(a,*EYE['D'])-b)*.80,np.abs(a)-h+.0015); al=np.maximum(al,-c-.022); return smax(f,-al,.0030)
def base(X,Y,Z,Q):
    T=trunk(X,Y,Z,Q); f,h=limbs(X,Y,Z); T=smin(T,f,.050); return smin(T,h,.045)
def full(X,Y,Z,Q,slit=True):
    f=base(X,Y,Z,Q); pf,sf=paw(X,Y,Z,PAW['f']); ph,sh=paw(X,Y,Z,PAW['h']); f=smin(f,pf,.022); f=smin(f,ph,.020); f=smax(f,.0085-Y,.006); f=np.minimum(f,np.minimum(sf,sh))
    hd=(Z>.80)&(Y>1.0)
    if hd.any(): f=f.copy(); a,b,c=X[hd],Y[hd],Z[hd]; k=face(f[hd],a,b,c,slit,slit); w,h=ear(a,b,c); k=smax(smin(k,w,.020),-h,.006); f[hd]=mouth(k,a,b,c) if slit else k
    # 꼬리: 뿌리만 엉덩이에 붙고, 그 아래로는 엉덩이 사이의 골에 떨어져 늘어진다(붙어 있으면 꼬리를 들 때 살이 막처럼 벌어진다)
    f=smax(f,-cleft(X,Y,Z),.030); t=tail(X,Y,Z); g=hang(Y); f=smax(f,.014*g-.05*(1-g)-t,.026); return smin(f,t,.030*(1-g)+.005*g)
_SLAB=None
def _slab(i): return _SLAB(i)
class Body:
    def __init__(o,Q,hc=.012):
        o.Q=Q; eye_fit(Q); x=np.arange(-.04,.30,hc,dtype=np.float32); y=np.arange(-.04,1.62,hc,dtype=np.float32); z=np.arange(-1.18,1.40,hc,dtype=np.float32); o.c=(x[0],y[0],z[0],hc); X,Y,Z=np.meshgrid(x,y,z,indexing='ij'); o.f0=full(np.abs(X),Y,Z,Q).astype(np.float32)
    def F(o,X,Y,Z): return full(np.abs(X),Y,Z,o.Q)
    def grid(o,h,box):
        x=np.arange(-2*h,box[0][1],h,dtype=np.float32); y=np.arange(box[1][0],box[1][1],h,dtype=np.float32); z=np.arange(box[2][0],box[2][1],h,dtype=np.float32); f=np.empty((len(x),len(y),len(z)),np.float32); hc=o.c[3]; band=hc*1.2+h*1.5+.006
        def slab(i): X,Y,Z=np.meshgrid(x[i:i+6],y,z,indexing='ij'); c=map_coordinates(o.f0,[(np.abs(X)-o.c[0])/hc,(Y-o.c[1])/hc,(Z-o.c[2])/hc],order=1,mode='nearest'); m=np.abs(c)<band; c[m]=o.F(X[m],Y[m],Z[m]); return i,c.astype(np.float32)
        o.F(np.array([.1]),np.array([1.0]),np.array([.0])); global _SLAB; _SLAB=slab; import multiprocessing as mp
        with mp.get_context('fork').Pool(4) as p:       # 일꾼 넷이 얇은 조각씩
            for i,c in p.imap_unordered(_slab,range(0,len(x),6)): f[i:i+6]=c
        return f,(x,y,z)
def mesh(f,ax):
    from skimage.measure import marching_cubes as mc
    x,y,z=ax; h=x[1]-x[0]; V,F,_,_=mc(f,0.0,spacing=(h,h,h)); return (V+[x[0],y[0],z[0]]).astype(np.float64),F[:,::-1].astype(np.int64)
def weld(V,F):
    """격자점에 딱 걸린 곳에서 생기는 머리카락 같은 면을 없앤다: 아주 짧은 모서리의 두 점을 하나로(그냥 버리면 실금이 남는다)."""
    import scipy.sparse as sp; from scipy.sparse.csgraph import connected_components as cc
    E=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; L=np.linalg.norm(V[E[:,0]]-V[E[:,1]],axis=1); k=L<.04*np.median(L); n=len(V); _,l=cc(sp.coo_matrix((np.ones(k.sum()),(E[k,0],E[k,1])),(n,n)),directed=False); o=np.lexsort((V[:,0]>1e-9,l)); f=np.r_[True,l[o][1:]!=l[o][:-1]]; rep=np.empty(l.max()+1,int); rep[l[o][f]]=o[f]
    G=rep[l][F]; return G[(G[:,0]!=G[:,1])&(G[:,1]!=G[:,2])&(G[:,2]!=G[:,0])]      # (가운데 면의 점이 있으면 그것으로)
def cutmirror(V,F):
    """x=0에서 자르고 거울로 붙인다(가운데 점은 함께 쓴다)."""
    V=V.copy(); keep=(V[F][:,:,0]>0).any(1); F=F[keep]; V[V[:,0]<0,0]=0; F=weld(V,F); used=np.unique(F); r=-np.ones(len(V),int); r[used]=np.arange(len(used)); V=V[used]; F=r[F]; a=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1); F=F[a>1e-12]
    mid=V[:,0]<1e-7; M=V.copy(); M[:,0]*=-1; r=np.where(mid,np.arange(len(V)),len(V)+np.cumsum(~mid)-1); return np.r_[V,M[~mid]],np.r_[F,r[F][:,::-1]]
def biggest(V,F):
    from scipy.sparse.csgraph import connected_components as cc; import scipy.sparse as sp
    g=sp.coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),(len(V),)*2); _,l=cc(g,directed=False); c=np.bincount(l[F[:,0]]); print('덩어리',np.sort(c)[::-1][:6]); F=F[l[F[:,0]]==np.argmax(c)]; return F if np.einsum('ij,ij->i',V[F[:,0]],np.cross(V[F[:,1]],V[F[:,2]])).sum()>0 else F[:,::-1]
BOX=((0,.29),(-.008,1.61),(-1.17,1.36))
def body(): Q,_,_=SH.solved(); return Body(Q)
if __name__=='__main__':
    h=float(sys.argv[1]) if len(sys.argv)>1 else .006; name=sys.argv[2] if len(sys.argv)>2 else 'draft'; box=BOX if len(sys.argv)<4 else ((0,.26),(1.0,1.6),(.84,1.36)); t=time.time(); B=body(); print('성긴 격자 %.1fs'%(time.time()-t)); f,ax=B.grid(h,box); print('촘촘한 격자',f.shape,'%.1fs'%(time.time()-t)); V,F=mesh(f,ax); V,F=cutmirror(V,F); F=biggest(V,F); print('점',len(V),'면',len(F),'%.1fs'%(time.time()-t)); np.savez(W+name+'.npz',V=V,F=F,eye=np.r_[eye_c(),EYE['r']])
