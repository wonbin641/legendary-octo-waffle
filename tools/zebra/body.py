"""덩어리 만들기: 몸통(shape.Q) + 다리 + 귀 + 꼬리뼈 + 갈기 밑동을 3D 격자의 거리함수로 합치고 겉면을 뽑는다. 왼쪽 반(+x)만 만들고 거울로 붙인다.
   앞 +z, 동물의 왼쪽 +x, 위 +y, 단위 m. 다리는 네모반듯하게 선 자세, 목은 든 자세(걷는 영상)."""
import numpy as np, sys, time
from scipy.interpolate import PchipInterpolator as PC
from scipy.ndimage import map_coordinates, spline_filter
from scipy.spatial import cKDTree
import shape as SH, relief as RL
from place import K, zy, uv, O, W
def smin(a,b,k): h=np.clip(0.5+0.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
# ---- 다리: 높이 y마다 앞·뒤 끝(z), 안·바깥(x), 모난 정도
FORE=[ # y, z앞, z뒤, x안, x밖, n
 (1.10,.612,.572,.080,.120,2.1),(1.04,.672,.512,.076,.156,2.1),(.98,.706,.468,.073,.186,2.1),(.92,.710,.458,.073,.206,2.1),(.87,.708,.456,.075,.212,2.1),(.82,.700,.459,.077,.210,2.1),(.76,.688,.470,.080,.201,2.1),(.70,.676,.486,.083,.191,2.1),(.64,.665,.504,.086,.182,2.15),(.58,.655,.520,.088,.173,2.2),(.53,.649,.533,.0885,.1685,2.3),
 (.495,.648,.537,.0865,.169,2.5),(.462,.650,.537,.0855,.171,2.7),(.430,.649,.537,.0865,.170,2.7),(.400,.643,.540,.0895,.166,2.5),(.372,.631,.546,.094,.159,2.3),(.34,.620,.552,.0985,.1535,2.2),(.29,.6165,.5535,.0995,.1525,2.2),(.24,.617,.552,.0985,.1535,2.2),(.21,.620,.546,.0955,.1565,2.2),(.185,.624,.541,.092,.160,2.2),
 (.162,.628,.541,.0915,.1605,2.2),(.140,.634,.552,.0955,.1565,2.2),(.115,.645,.572,.0985,.1535,2.2),(.092,.658,.585,.095,.157,2.2),(.070,.668,.590,.090,.162,2.2),(.050,.674,.590,.087,.165,2.2)]
HIND=[
 (1.18,-.715,-.785,.080,.150,2.1),(1.11,-.625,-.872,.058,.195,2.1),(1.04,-.566,-.926,.044,.228,2.1),(.98,-.560,-.922,.043,.252,2.1),(.92,-.566,-.906,.048,.260,2.1),(.86,-.582,-.888,.058,.258,2.1),(.80,-.612,-.876,.070,.244,2.1),(.74,-.648,-.868,.080,.223,2.1),(.69,-.682,-.870,.086,.203,2.1),(.65,-.708,-.878,.0885,.188,2.15),(.615,-.730,-.886,.0885,.180,2.25),
 (.580,-.750,-.900,.087,.177,2.4),(.545,-.769,-.915,.086,.177,2.6),(.510,-.786,-.924,.087,.176,2.6),(.478,-.803,-.928,.090,.172,2.5),(.445,-.819,-.927,.096,.1665,2.3),(.41,-.832,-.922,.1005,.1615,2.2),(.36,-.839,-.917,.103,.159,2.2),(.29,-.8415,-.913,.1035,.1585,2.2),(.24,-.840,-.915,.102,.160,2.2),(.21,-.837,-.921,.0985,.1635,2.2),
 (.185,-.833,-.926,.095,.167,2.2),(.162,-.829,-.926,.0945,.1675,2.2),(.140,-.822,-.914,.098,.164,2.2),(.115,-.811,-.893,.101,.161,2.2),(.092,-.799,-.878,.098,.164,2.2),(.070,-.790,-.872,.094,.168,2.2),(.050,-.784,-.871,.091,.171,2.2)]
# ---- 발굽: 앞·뒤 끝과 안·바깥(앞이 52도로 눕고, 뒤가 낮다)
HOOF={'f':dict(z=.632,x=.126,toe=.712,heel=.596,w=.050),'h':dict(z=-.828,x=.131,toe=-.750,heel=-.864,w=.048)}
def leg(X,Y,Z,T):
    T=np.array(T,float); o=np.argsort(T[:,0]); T=T[o]; y=T[:,0]; c=np.clip(Y,y[0],y[-1]); zf,zr,xi,xo,n=[PC(y,T[:,k])(c) for k in range(1,6)]
    zc=(zf+zr)/2; a=(zf-zr)/2; xc=(xi+xo)/2; b=(xo-xi)/2; q=(np.abs((Z-zc)/a)**n+np.abs((X-xc)/b)**n)**(1/n); return np.maximum(np.maximum((q-1)*np.minimum(a,b),Y-y[-1]),y[0]-Y)
def hoof(X,Y,Z,h):
    """잘린 원뿔: 바닥은 둥근 앞과 갈라진 뒤, 윗선(발굽관)은 앞이 높다"""
    zf=h['toe']-np.clip(Y,-.02,.12)*.70; zr=h['heel']+np.clip(Y,-.02,.12)*.12; w=h['w']-np.clip(Y,-.02,.12)*.16; zc=(zf+zr)/2-.004; a=(zf-zr)/2; q=((np.abs(Z-zc)/a)**2.35+(np.abs(X-h['x'])/w)**2.35)**(1/2.35); d=(q-1)*np.minimum(a,w)
    s=np.clip((Z-zr)/(zf-zr),0,1); top=.036+.043*s**1.2; d=smax(d,Y-top,.004); cl=np.sqrt(((X-h['x'])/.008)**2+((Z-(h['heel']-.006))/.015)**2+((Y+.004)/.024)**2)-1; d=smax(d,-cl*.008,.008); return smax(d,-Y,.004)
def tube(X,Y,Z,T,pad=.09,n=2.0):
    """(z, y, x, 옆면에서의 반두께, 좌우 반폭)을 잇는 휜 대롱"""
    T=np.array(T,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(T[:,:3],axis=0),axis=1))]; t=np.linspace(0,d[-1],1200); C=np.stack([PC(d,T[:,k])(t) for k in range(5)],1); lo=C[:,:3].min(0)-pad; hi=C[:,:3].max(0)+pad; m=(Z>lo[0])&(Z<hi[0])&(Y>lo[1])&(Y<hi[1])&(X>lo[2])&(X<hi[2]); out=np.full(X.shape,9.0,np.float32)
    if not m.any(): return out
    p=np.c_[Z[m],Y[m],X[m]]; k=cKDTree(C[:,:3]).query(p)[1]; r=p-C[k,:3]; e=np.hypot(r[:,0],r[:,1]); q=((e/C[k,3])**n+(np.abs(r[:,2])/C[k,4])**n)**(1/n); out[m]=(q-1)*np.minimum(C[k,3],C[k,4]); return out
def ell(X,Y,Z,c,r,ang=0.0):
    """옆면에서 ang(도)만큼 돈 타원체: c=(x,y,z), r=(x, 위, 앞)"""
    a=np.radians(ang); dy=Y-c[1]; dz=Z-c[2]; p=dz*np.cos(a)+dy*np.sin(a); q=-dz*np.sin(a)+dy*np.cos(a); k=np.sqrt(((X-c[0])/r[0])**2+(q/r[1])**2+(p/r[2])**2); return (k-1)*min(r)
# 힘줄·작은 뼈
TEND_F=[(.560,.415,.127,.013,.016),(.5565,.37,.126,.0125,.0135),(.5535,.30,.126,.0120,.0125),(.550,.235,.126,.0125,.0135),(.546,.19,.126,.0155,.0190),(.553,.155,.126,.0140,.0180)]
TEND_H=[(-.868,.735,.150,.016,.017),(-.893,.675,.142,.0130,.0145),(-.919,.625,.135,.0135,.0155),(-.934,.595,.132,.0165,.0190),(-.936,.55,.131,.0165,.0175),(-.931,.48,.131,.0150,.0150),(-.921,.40,.131,.0125,.0130),(-.914,.30,.131,.0120,.0125),(-.914,.235,.131,.0125,.0135),(-.919,.19,.131,.0155,.0190),(-.912,.155,.131,.0140,.0180)]
WEB_H=[(-.850,.79,.152,.036,.030),(-.866,.73,.147,.034,.022),(-.884,.67,.140,.032,.0155),(-.902,.62,.134,.029,.0150),(-.914,.575,.131,.028,.0200)]
# ---- 꼬리뼈(몸에서 조금 든 자세), (z, y, 반지름)
TAIL=[(-.900,1.372,.050),(-.945,1.350,.047),(-.985,1.312,.0415),(-1.018,1.258,.0360),(-1.047,1.192,.0315),(-1.073,1.118,.0275),(-1.096,1.040,.0240),(-1.116,.958,.0210),(-1.132,.880,.0175),(-1.144,.812,.0130)]
def tail(X,Y,Z): return tube(X,Y,Z,[(z,y,0,r*1.04,r*.94) for z,y,r in TAIL],pad=.07)
# ---- 귀: 뿌리 관에서 벌어지는 둥근 잎. 열린 쪽은 앞-바깥
EAR=dict(base=(.058,1.688,1.206),tip=(.158,1.916,1.236),open_dir=(.80,-.18,.58))
def ear_surface(n=300,m=420,base=EAR['base'],tip=EAR['tip'],open_dir=EAR['open_dir']):
    a=np.array(base); b=np.array(tip); ax=b-a; L=np.linalg.norm(ax); ax/=L; o=np.array(open_dir,float); o-=ax*(o@ax); o/=np.linalg.norm(o); q=np.cross(ax,o); q=q if q[2]>0 else -q       # q: 앞쪽 가장자리
    t=np.linspace(0,1,n); W1=PC([0,.12,.25,.40,.55,.70,.83,.92,.97,1.0],[.030,.034,.044,.061,.0755,.0820,.0760,.0590,.0380,.003])(t); Dp=PC([0,.12,.28,.45,.65,.82,.93,1.0],[.030,.034,.042,.046,.041,.030,.019,.004])(t); G=PC([0,.10,.20,.34,.50,.70,.88,1.0],[0,0,.38,.86,1.14,1.28,1.38,1.50])(t); P=[];U=[]
    for i,ti in enumerate(t): phi=np.linspace(-(np.pi-G[i]),np.pi-G[i],m); c=a+ax*L*ti-o*(.020*np.sin(np.pi*ti)-.010*ti); P.append(c+np.outer(np.sin(phi)*W1[i],q)-np.outer(np.cos(phi)*Dp[i],o)); U.append(np.c_[np.full(m,ti),phi])
    return np.concatenate(P),np.concatenate(U)
_E=None
def ear(X,Y,Z):
    global _E
    if _E is None: P,U=ear_surface(); _E=(cKDTree(P),U,P.min(0)-.03,P.max(0)+.03)
    T,U,lo,hi=_E; out=np.full(X.shape,9.0,np.float32); m=(X>lo[0])&(X<hi[0])&(Y>lo[1])&(Y<hi[1])&(Z>lo[2])&(Z<hi[2])
    if m.any(): d,i=T.query(np.c_[X[m],Y[m],Z[m]]); out[m]=d-np.interp(U[i,0],[0,.3,.7,1],[.0072,.0060,.0046,.0036])
    a=np.array(EAR['base']); b=np.array(EAR['tip']); ax=b-a; L=np.linalg.norm(ax); ax/=L; R=np.stack([X-a[0],Y-a[1],Z-a[2]],-1); al=R@ax; r=np.linalg.norm(R-al[...,None]*ax,axis=-1); return np.minimum(out,np.maximum(r-(.031-.06*np.minimum(al,0)),np.maximum(al-.17*L,-al-.07)))
# ---- 갈기의 밑동: 정수리에서 어깨까지 목 위에 선 솔(털은 이 위에 심는다). (u, 목의 윗선 v, 솔의 윗선 v)
MANE=[(424,178.5,176),(432,170,163),(442,160.5,150),(455,151,137.5),(468,148.5,129),(480,154,124),(490,161,122.5),(505,169.5,124),(520,177,129),(545,189,137.5),(570,200,146),(600,208.5,156),(625,213,166),(645,215.2,177),(658,215.6,189),(670,215,201),(682,213.8,211.5)]
MT=np.array(MANE,float); _mz=np.array([zy(u,v)[0] for u,v,_ in MANE]); _mb=np.array([zy(u,v)[1] for u,v,_ in MANE]); _mt=np.array([zy(u,w)[1] for u,_,w in MANE]); _o=np.argsort(_mz); mane_lo=PC(_mz[_o],_mb[_o]); mane_hi=PC(_mz[_o],_mt[_o]); MZ=(_mz.min(),_mz.max())
def mane(X,Y,Z,cut=.016):
    """솔의 두께: 밑은 2.4 cm, 위로 가며 얇아진다"""
    z=np.clip(Z,*MZ); lo=mane_lo(z); hi=np.maximum(mane_hi(z)-cut,lo-.004); s=np.clip((Y-lo)/np.maximum(hi-lo,.01),-.6,1); w=(.0240-.0135*np.clip(s,0,1))*ss(z,MZ[0],MZ[0]+.05)*ss(MZ[1]-z,-.001,.022)+.0015; d=smax(np.abs(X)-w,np.maximum(Y-hi,lo-.05-Y),.010); return np.maximum(d,np.maximum(Z-MZ[1],MZ[0]-Z))
# ---- 눈
EYE=dict(uv=(421.0,227.0),r=.0285,c=None)
def eye_c(): return np.array(EYE['c'])
_QC=None
def trunk(X,Y,Z,Q):
    global _QC
    if _QC is None or _QC[0] is not Q: _QC=(Q,spline_filter(Q.astype(np.float64),order=3),np.gradient(Q,SH.H*K))
    u,v=uv(Z,Y); gi=(u-SH.U0)/SH.H; gj=(v-SH.V0)/SH.H; q=map_coordinates(_QC[1],[gj,gi],order=3,mode='nearest',prefilter=False); gy,gx=_QC[2]; g=np.hypot(map_coordinates(gx,[gj,gi],order=1,mode='nearest'),map_coordinates(gy,[gj,gi],order=1,mode='nearest')); return (X*X-q)/np.sqrt(4*X*X+g*g+1e-5)
def base(X,Y,Z,Q):
    T=trunk(X,Y,Z,Q); hf=hoof(X,Y,Z,HOOF['f']); hh=hoof(X,Y,Z,HOOF['h'])
    f=smin(leg(X,Y,Z,FORE),tube(X,Y,Z,TEND_F),.010); f=smin(f,ell(X,Y,Z,(.131,.452,.543),(.015,.019,.017)),.014)       # 앞무릎 뒤의 작은 뼈
    h=smin(smin(leg(X,Y,Z,HIND),tube(X,Y,Z,WEB_H),.020),tube(X,Y,Z,TEND_H),.012); h=smin(h,ell(X,Y,Z,(.131,.598,-.932),(.0215,.026,.019)),.016)       # 비절의 끝
    T=smin(T,f,.045); return smin(T,h,.040),hf,hh
def full(X,Y,Z,Q,M,n,parts=False):
    u,v=uv(Z,Y); f,hf,hh=base(X,Y,Z,Q)
    if M is not None: nx=np.abs(n[0]); f=f-M.at(u,v)*ss(nx,.15,.50)-RL.front(X,Y,Z)*ss(n[2],.20,.6)-RL.legs(X,Y,Z)*ss(nx,.25,.6)
    # 콧구멍: 쉼표 모양, 위가 넓다
    zn,yn=zy(361.5,334.0); a=np.radians(62); p=(Z-zn)*np.cos(a)+(Y-yn)*np.sin(a); q=-(Z-zn)*np.sin(a)+(Y-yn)*np.cos(a); q=q+.006*np.clip(p/.02,-1.2,1.2)**2; f=smin(f,ell(X,Y,Z,(.050,yn+.001,zn+.001),(.016,.022,.030),62),.012); f=smax(f,-(np.sqrt((p/.0225)**2+(q/.0125)**2+((X-.060)/.026)**2)-1)*.0125,.006)
    # 눈꺼풀 사이: 앞이 낮은 아몬드
    ue,ve=EYE['uv']; a=np.radians(-6); du=((u-ue)*np.cos(a)+(v-ve)*np.sin(a))/11.0; dv=(-(u-ue)*np.sin(a)+(v-ve)*np.cos(a)+1.8*du*du-.9)/5.0; al=np.maximum((np.sqrt(du*du+dv*dv)-1)*.0165,-(X-.075)); f=smax(f,-np.where(X>.05,al,9.0),.003)
    f=RL.mouth(f,X,Y,Z,smax); f=smin(f,ear(X,Y,Z),.014); f=smin(f,tail(X,Y,Z),.028); g=mane(X,Y,Z); f=smin(f,g,.010); r=np.minimum(smin(f,hf,.0030),smin(f,hh,.0030)); return (r,dict(hf=hf,hh=hh,mane=g)) if parts else r
_SLAB=None
def _slab(i): return _SLAB(i)
class Body:
    def __init__(o,Q,M,hc=.016):
        o.Q,o.M=Q,M; x=np.arange(-.05,.42,hc,dtype=np.float32); y=np.arange(-.05,1.99,hc,dtype=np.float32); z=np.arange(-1.24,1.70,hc,dtype=np.float32); o.c=(x[0],y[0],z[0],hc); X,Y,Z=np.meshgrid(x,y,z,indexing='ij'); X=np.abs(X); f,_,_=base(X,Y,Z,Q); g=np.gradient(f,hc); n=np.sqrt(g[0]**2+g[1]**2+g[2]**2)+1e-6; o.n=[(a/n).astype(np.float32) for a in g]
        if EYE['c'] is None: o.eye_fit()
        o.f0=full(X,Y,Z,Q,None,None).astype(np.float32)
    def _at(o,a,X,Y,Z,k=1): c=o.c; return map_coordinates(a,[(X-c[0])/c[3],(Y-c[1])/c[3],(Z-c[2])/c[3]],order=k,mode='nearest')
    def nrm(o,X,Y,Z): return [o._at(a,np.abs(X),Y,Z) for a in o.n]
    def F(o,X,Y,Z,parts=False): X=np.abs(X); return full(X,Y,Z,o.Q,o.M,o.nrm(X,Y,Z),parts)
    def eye_fit(o,sink=.0045):
        """눈알의 가운데: 겉면의 법선을 따라 안으로"""
        z,y=zy(*EYE['uv']); f=lambda P: base(P[:,0],P[:,1],P[:,2],o.Q)[0]-(0 if o.M is None else o.M.at(*uv(P[:,2],P[:,1]))); x=np.linspace(.05,.16,441); k=f(np.c_[x,np.full(441,y),np.full(441,z)]); X=np.interp(0,k,x); p=np.array([X,y,z]); I=np.eye(3)*.016; g=np.array([f((p+I[i])[None])[0]-f((p-I[i])[None])[0] for i in range(3)]); n=g/np.linalg.norm(g); EYE['c']=tuple(p-n*(EYE['r']+sink)); EYE['n']=tuple(n); print('눈: 겉면',p.round(4),'바깥쪽',n.round(3),'가운데',np.round(EYE['c'],4))
    def grid(o,h,box=((0,.40),(-.010,1.985),(-1.20,1.665)),log=False):
        x=np.arange(-2*h,box[0][1],h,dtype=np.float32); y=np.arange(box[1][0],box[1][1],h,dtype=np.float32); z=np.arange(box[2][0],box[2][1],h,dtype=np.float32); f=np.empty((len(x),len(y),len(z)),np.float32); band=.040+h*1.5
        def slab(i): X,Y,Z=np.meshgrid(x[i:i+6],y,z,indexing='ij'); c=o._at(o.f0,np.abs(X),Y,Z); m=np.abs(c)<band; c[m]=o.F(X[m],Y[m],Z[m]); return i,c.astype(np.float32)
        o.F(np.array([.1]),np.array([1.0]),np.array([.0])); global _SLAB; _SLAB=slab; import multiprocessing as mp
        with mp.get_context('fork').Pool(4) as p:       # 일꾼 넷이 얇은 조각씩
            for i,c in p.imap_unordered(_slab,range(0,len(x),6)): f[i:i+6]=c
        return f,(x,y,z)
def mesh(f,ax):
    from skimage.measure import marching_cubes as mc
    x,y,z=ax; h=x[1]-x[0]; V,F,_,_=mc(f,0.0,spacing=(h,h,h)); return (V+[x[0],y[0],z[0]]).astype(np.float64),F[:,::-1].astype(np.int64)
def cutmirror(V,F):
    """x=0에서 자르고 거울로 붙인다(가운데 점은 함께 쓴다)."""
    V=V.copy(); keep=(V[F][:,:,0]>0).any(1); F=F[keep]; V[V[:,0]<0,0]=0; used=np.unique(F); r=-np.ones(len(V),int); r[used]=np.arange(len(used)); V=V[used]; F=r[F]; a=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1); F=F[a>1e-12]
    mid=V[:,0]<1e-7; M=V.copy(); M[:,0]*=-1; r=np.where(mid,np.arange(len(V)),len(V)+np.cumsum(~mid)-1); return np.r_[V,M[~mid]],np.r_[F,r[F][:,::-1]]
def biggest(V,F):
    from scipy.sparse.csgraph import connected_components as cc; import scipy.sparse as sp
    g=sp.coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),(len(V),)*2); _,l=cc(g,directed=False); c=np.bincount(l[F[:,0]]); F=F[l[F[:,0]]==np.argmax(c)]; return F if np.einsum('ij,ij->i',V[F[:,0]],np.cross(V[F[:,1]],V[F[:,2]])).sum()>0 else F[:,::-1]
def body(): Q,_,_=SH.solved(); return Body(Q,RL.side())
if __name__=='__main__':
    h=float(sys.argv[1]) if len(sys.argv)>1 else .008; name=sys.argv[2] if len(sys.argv)>2 else 'draft'; t=time.time(); B=body(); print('성긴 격자 %.1fs'%(time.time()-t)); f,ax=B.grid(h); print('촘촘한 격자',f.shape,'%.1fs'%(time.time()-t)); V,F=mesh(f,ax); V,F=cutmirror(V,F); F=biggest(V,F); print('점',len(V),'면',len(F),'%.1fs'%(time.time()-t)); np.savez(W+name+'.npz',V=V,F=F,eye=np.r_[EYE['c'],EYE['r']])
