"""덩어리 만들기: 몸통(shape.Q) + 다리 + 뿔 + 귀 + 꼬리를 3D 격자의 거리함수로 합치고 겉면을 뽑는다. 왼쪽 반(+x)만 만들고 거울로 붙인다."""
import mouth as MO
import numpy as np, sys, time
from scipy.interpolate import PchipInterpolator as PC, CubicSpline
from scipy.ndimage import map_coordinates, spline_filter
from scipy.spatial import cKDTree
import shape as SH
s,U0,V0=SH.s,SH.U0,SH.V0
def zy(u,v): return (U0-u)*s,(V0-v)*s
def smin(a,b,k):
    h=np.clip(0.5+0.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
# ---- 다리: 높이(사진 v)마다 앞·뒤 끝(u), 바깥·안쪽(x m), 모난 정도
FORE=[ # v, u앞, u뒤, x안, x밖, n
 (900,975,1225,.15,.35,2.2),(960,978,1230,.14,.40,2.2),(1020,980,1230,.128,.448,2.2),(1060,983,1214,.128,.456,2.2),(1100,989,1198,.135,.446,2.2),(1150,1003,1175,.140,.420,2.2),(1200,1016,1165,.132,.372,2.2),(1250,1024,1152,.124,.326,2.3),(1290,1022,1140,.122,.311,2.3),(1320,1015,1131,.126,.308,2.3),(1345,1003,1129,.122,.318,2.4),(1365,994,1137,.118,.332,2.4),(1385,988,1143,.118,.344,2.4),(1405,986,1147,.120,.350,2.4),(1420,986,1146,.120,.350,2.4),(1430,988,1143,.122,.346,2.4)]
HIND=[
 (840,1890,2030,.15,.32,2.2),(900,1866,2058,.13,.37,2.2),(960,1848,2084,.11,.405,2.2),(1010,1850,2098,.10,.415,2.2),(1060,1888,2083,.105,.378,2.2),(1105,1925,2086,.105,.338,2.2),(1152,1955,2103,.096,.305,2.2),(1200,1975,2127,.080,.275,2.2),(1243,1986,2133,.066,.259,2.2),(1276,1995,2119,.066,.260,2.2),(1305,1996,2101,.074,.268,2.3),(1338,1988,2088,.080,.283,2.4),(1362,1980,2096,.078,.298,2.4),(1381,1968,2100,.076,.308,2.4),(1405,1964,2103,.076,.314,2.4),(1420,1964,2101,.076,.314,2.4),(1430,1966,2098,.078,.310,2.4)]
def leg(X,Y,Z,T):
    T=np.array(T,float); y=(V0-T[:,0])*s; o=np.argsort(y); y=y[o]; T=T[o]
    zf=PC(y,(U0-T[:,1])*s)(Y); zr=PC(y,(U0-T[:,2])*s)(Y); xi=PC(y,T[:,3])(Y); xo=PC(y,T[:,4])(Y); n=PC(y,T[:,5])(Y)
    yc=np.clip(Y,y[0],y[-1]); 
    zc=(zf+zr)/2; a=(zf-zr)/2; xc=(xi+xo)/2; b=(xo-xi)/2
    q=(np.abs((Z-zc)/a)**n+np.abs((X-xc)/b)**n)**(1/n)
    d=(q-1)*np.minimum(a,b)
    # 위 끝과 발바닥
    return np.maximum(np.maximum(d,Y-y[-1]),y[0]-Y)
# ---- 뿔: 중심선 (u,v), 옆면에서의 반두께 px, 좌우 반폭 m
HORN1=[(120,783,3,.004),(130,797,12,.010),(154,828,26,.019),(186,863,41,.030),(230,894,56,.040),(274,923,71,.050),(308,944,82,.064),(336,968,84,.092),(352,986,80,.105),(372,1004,66,.104),(394,1020,48,.088)]
HORN2=[(371,779,3,.004),(378,790,13,.014),(388,806,24,.026),(400,824,38,.043),(412,840,52,.068),(424,856,62,.098),(436,874,62,.106),(452,896,48,.090)]
def horn(X,Y,Z,T):
    T=np.array(T,float); c=np.c_[(U0-T[:,0])*s,(V0-T[:,1])*s]; d=np.r_[0,np.cumsum(np.hypot(*np.diff(c,axis=0).T))]
    t=np.linspace(0,d[-1],4000); C=np.c_[PC(d,c[:,0])(t),PC(d,c[:,1])(t)]; A=PC(d,T[:,2]*s)(t); B=PC(d,T[:,3])(t); G=np.gradient(C,axis=0); G/=np.linalg.norm(G,axis=1,keepdims=True)
    out=np.full(X.shape,9.0,np.float32); lo=C.min(0)-.16; hi=C.max(0)+.16
    m=(Z>lo[0])&(Z<hi[0])&(Y>lo[1])&(Y<hi[1])&(X<.2)
    p=np.c_[Z[m],Y[m]]; k=cKDTree(C).query(p)[1]; r=p-C[k]; al=(r*G[k]).sum(1); pe=np.abs(r[:,0]*G[k,1]-r[:,1]*G[k,0]); a=A[k]; b=B[k]
    q=((pe/a)**2.3+(np.abs(X[m])/b)**2.3)**(1/2.3); e=(q-1)*np.minimum(a,b); e=np.where((k==0)&(al<0),np.maximum(e,-al),e); e=np.where((k==len(C)-1)&(al>0),np.maximum(e,al),e); out[m]=e; return out
# ---- 귀: 받침 관에서 벌어지는 깔때기. 축을 따라 t, 둘레 phi. 열린 쪽은 앞-바깥
def ear_surface(n=300,m=420,base=(.162,1.400,1.205),tip=(.374,1.612,1.335),open_dir=(.38,-.10,.92)):
    """앞 사진에서 잰 잎 모양: 위-안쪽 가장자리(U)는 늦게, 아래-바깥 가장자리(L)는 일찍 부풀고 끝은 바깥 위로 뾰족하다."""
    a=np.array(base); b=np.array(tip); ax=b-a; Ln=np.linalg.norm(ax); ax/=Ln; o=np.array(open_dir,float); o-=ax*(o@ax); o/=np.linalg.norm(o); q=np.cross(ax,o)
    if q[1]<0: q=-q      # q: 위-안쪽
    t=np.linspace(0,1,n)
    WU=PC([0,.18,.32,.47,.66,.83,.94,1.0],[.056,.062,.076,.086,.085,.068,.040,.006])(t); WL=PC([0,.18,.32,.46,.60,.79,.92,1.0],[.056,.058,.068,.082,.068,.036,.014,.004])(t)
    Dp=PC([0,.18,.34,.52,.72,.90,1.0],[.056,.056,.060,.058,.042,.018,.004])(t); G=PC([0,.18,.30,.44,.66,.90,1.0],[0,0,.55,1.02,1.22,1.32,1.38])(t)   # G: 벌어진 각(반), 0이면 닫힌 관
    P=[];U=[]
    for i,ti in enumerate(t):
        phi=np.linspace(-(np.pi-G[i]),(np.pi-G[i]),m); sn=np.sin(phi); w=np.where(sn>0,WU[i],WL[i])      # 0 = 뒤(열린 쪽의 반대)
        c=a+ax*Ln*ti-o*.026*np.sin(np.pi*ti); r=c+np.outer(sn*w,q)-np.outer(np.cos(phi)*Dp[i],o); P.append(r); U.append(np.c_[np.full(m,ti),phi])
    return np.concatenate(P),np.concatenate(U)
def ear(X,Y,Z,**k):
    P,U=ear_surface(**k); lo=P.min(0)-.05; hi=P.max(0)+.05; out=np.full(X.shape,9.0,np.float32)
    m=(X>lo[0])&(X<hi[0])&(Y>lo[1])&(Y<hi[1])&(Z>lo[2])&(Z<hi[2]); d,i=cKDTree(P).query(np.c_[X[m],Y[m],Z[m]]); th=np.interp(U[i,0],[0,.3,.7,1],[.0095,.0085,.0060,.0042]); e=d-th
    out[m]=e
    # 받침은 속이 찬 관
    a=np.array(k.get('base',(.162,1.400,1.205))); b=np.array(k.get('tip',(.374,1.612,1.335))); ax=(b-a); L=np.linalg.norm(ax); ax/=L; R=np.stack([X-a[0],Y-a[1],Z-a[2]],-1); al=R@ax; r=np.linalg.norm(R-al[...,None]*ax,axis=-1)
    core=np.maximum(r-.054,np.maximum(al-.20*L,-al-.07)); return np.minimum(out,core)
# ---- 꼬리(쉬는 자세보다 뒤로 들어 몸과 떨어뜨려 둔다): (z,y), 반지름
TAIL=[(-1.150,1.390,.060),(-1.205,1.350,.056),(-1.262,1.285,.047),(-1.330,1.200,.040),(-1.395,1.110,.034),(-1.455,1.018,.029),(-1.512,.925,.025),(-1.565,.832,.021),(-1.600,.770,.017)]
def tail(X,Y,Z):
    T=np.array(TAIL); d=np.r_[0,np.cumsum(np.hypot(*np.diff(T[:,:2],axis=0).T))]; t=np.linspace(0,d[-1],2000); C=np.c_[PC(d,T[:,0])(t),PC(d,T[:,1])(t)]; R=PC(d,T[:,2])(t)
    out=np.full(X.shape,9.0,np.float32); m=(Z<-1.0)&(X<.16)&(Y>.6); e,i=cKDTree(np.c_[np.zeros(2000),C[:,1],C[:,0]]).query(np.c_[X[m]/1.28,Y[m],Z[m]]); out[m]=e-R[i]; return out
_QC=None
def trunk(X,Y,Z,Q,extra=None):
    global _QC
    if _QC is None or _QC[0] is not Q: _QC=(Q,spline_filter(Q.astype(np.float64),order=3),np.gradient(Q,SH.H*s))      # 3차 곡면으로 읽어 층이 지지 않게
    u,v=U0-Z/s,V0-Y/s; gi=(u-SH.GX0)/SH.H; gj=(v-SH.GY0)/SH.H; q=map_coordinates(_QC[1],[gj,gi],order=3,mode='nearest',prefilter=False)
    gy,gx=_QC[2]; g=np.hypot(map_coordinates(gx,[gj,gi],order=1,mode='nearest'),map_coordinates(gy,[gj,gi],order=1,mode='nearest'))
    return (X*X-q)/np.sqrt(4*X*X+g*g+1e-5)
def grid(h):
    x=np.arange(-2*h,.68,h,dtype=np.float32); y=np.arange(-.012,1.80,h,dtype=np.float32); z=np.arange(-1.66,2.215,h,dtype=np.float32); return x,y,z
def ell(X,Y,Z,c,r):
    q=np.sqrt(((X-c[0])/r[0])**2+((Y-c[1])/r[1])**2+((Z-c[2])/r[2])**2); return (q-1)*min(r)
# 발가락: 가운데, 안쪽, 바깥 (중심, 반지름, 발톱이 보는 쪽 각도: 0=앞, +는 바깥)
TOES={'f':[((.262,.044,.622),(.092,.082,.098),10),((.146,.040,.590),(.054,.070,.088),-26),((.330,.040,.470),(.056,.070,.092),80)],
      'h':[((.208,.044,-1.058),(.088,.080,.090),8),((.104,.040,-1.090),(.050,.067,.080),-26),((.296,.040,-1.165),(.052,.067,.088),80)]}
def toes(X,Y,Z,which):
    o=None; N=None
    for c,r,a in TOES[which]:
        e=ell(X,Y,Z,c,r); a=np.radians(a); d=np.array([np.sin(a),np.cos(a)]); q=np.array([np.cos(a),-np.sin(a)])
        f=(X-c[0])*d[0]+(Z-c[2])*d[1]; l=(X-c[0])*q[0]+(Z-c[2])*q[1]; w=abs(q[0])*r[0]+abs(q[1])*r[2]; l=l/w
        nl=ell(X,Y,Z,c,(r[0]+.006,r[1]+.004,r[2]+.006)); top=.062*(1-.42*np.clip(l,-1.2,1.2)**2)
        nl=smax(smax(nl,Y-top,.005),-(f-.10*w),.006)      # 앞쪽 반, 둥근 윗선
        o=e if o is None else smin(o,e,.006); N=nl if N is None else np.minimum(N,nl)
    return o,N
CLEFT=[(-1.150,1.365,.020),(-1.215,1.26,.034),(-1.262,1.13,.042),(-1.284,1.0,.046),(-1.284,.88,.044),(-1.268,.79,.026),(-1.245,.735,.006)]
def chain(X,Y,Z,T,m,sx=1.0):
    T=np.array(T,float); d=np.r_[0,np.cumsum(np.hypot(*np.diff(T[:,:2],axis=0).T))]; t=np.linspace(0,d[-1],1600); C=np.c_[PC(d,T[:,0])(t),PC(d,T[:,1])(t)]; R=PC(d,T[:,2])(t)
    out=np.full(X.shape,9.0,np.float32); e,i=cKDTree(C).query(np.c_[Z[m],Y[m]]); out[m]=np.hypot(e,X[m]/sx)-R[i]; return out
EYE=dict(uv=(560,900),r=.052,c=(.1601,.9172,1.3949))      # c: 눈알의 가운데(eye_fit이 겉면의 법선을 따라 잰 값)
def eye_c(): return np.array(EYE['c'])
def eye_fit(B,sink=.004):
    z,y=zy(*EYE['uv']); f=lambda P: base(P[:,0],P[:,1],P[:,2],B.Q)[0]-B.M.at(U0-P[:,2]/s,V0-P[:,1]/s)
    x=np.linspace(.12,.26,561); k=f(np.c_[x,np.full(561,y),np.full(561,z)]); X=np.interp(0,k,x); p=np.array([X,y,z]); e=.022; I=np.eye(3)*e; g=np.array([f((p+I[i])[None])[0]-f((p-I[i])[None])[0] for i in range(3)]); n=g/np.linalg.norm(g); return p,n,p-n*(EYE['r']+sink)
def base(X,Y,Z,Q):
    T=smax(trunk(X,Y,Z,Q),-chain(X,Y,Z,CLEFT,(Z<-.9)&(X<.2)&(Y>.5)&(Y<1.5),1.0),.050); fo,fn=toes(X,Y,Z,'f'); ho,hn=toes(X,Y,Z,'h')
    f=smin(T,smin(leg(X,Y,Z,FORE),fo,.020),.040); return smin(f,smin(leg(X,Y,Z,HIND),ho,.020),.045),fn,hn
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
def full(X,Y,Z,Q,M,Mt,nx,ny,parts=False):
    u,v=U0-Z/s,V0-Y/s; f,fn,hn=base(X,Y,Z,Q)
    # 접힌 살: 겉면을 밖으로 R만큼. 옆을 보는 곳은 옆 사진의 곡선, 위를 보는 곳은 위 사진의 곡선
    # (목 아래쪽에서는 옅어진다: 접힌 골이 뚝 끊기면 머리를 들었을 때 가슴에 틈이 난 것처럼 보인다)
    if M is not None: f=f-M.at(u,v)*ss(nx,.12,.45)*(1-(1-ss(Y,.73,.90))*ss(Z,.90,1.01)*(1-ss(Z,1.18,1.30)))-Mt.at(100+(2.18-Z)/ST_,891+X/ST_)*ss(ny,.35,.75)
    f=MO.carve(f,X,Y,Z,smax,*zy(426,1172))       # 입
    zn,yn=zy(413,1117); a=np.radians(48); p=(Z-zn)*-np.cos(a)+(Y-yn)*np.sin(a); q=(Z-zn)*np.sin(a)+(Y-yn)*np.cos(a)
    f=smax(f,-(np.sqrt((p/.044)**2+(q/.0185)**2+((X-.150)/.050)**2)-1)*.0185,.008)     # 콧구멍
    ue,ve=EYE['uv']; du=(u-ue)/24.0; dv=(v-ve+7.0*du*du-1.5)/12.5; al=np.maximum((np.sqrt(du*du+dv*dv)-1)*.022,-(X-.150)); f=smax(f,-np.where(X>.12,al,9.0),.004)   # 눈꺼풀 사이
    f=smin(f,ear(X,Y,Z),.024); f=smin(f,tail(X,Y,Z),.035); h1=horn(X,Y,Z,HORN1); h2=horn(X,Y,Z,HORN2)
    f=smin(smin(np.minimum(np.minimum(f,fn),hn),h1,.004),h2,.004); f=smax(f,-Y+3e-4+.006*np.clip(1-(np.hypot((X-np.where(Z>0,.24,.20))/.085,(Z-np.where(Z>0,.545,-1.115))/.085))**2,0,1),.066)      # 발바닥: 가운데는 조금 오목하고 가장자리는 쿠션처럼 둥글게
    return (f,dict(h1=h1,h2=h2,fn=fn,hn=hn)) if parts else f
class Body:
    def __init__(o,Q,M,Mt,hc=.02):
        o.Q,o.M,o.Mt=Q,M,Mt; x=np.arange(-.06,.72,hc,dtype=np.float32); y=np.arange(-.06,1.84,hc,dtype=np.float32); z=np.arange(-1.70,2.26,hc,dtype=np.float32); o.c=(x[0],y[0],z[0],hc)
        X,Y,Z=np.meshgrid(x,y,z,indexing='ij'); f,_,_=base(np.abs(X),Y,Z,Q); g=np.gradient(f,hc); n=np.sqrt(g[0]**2+g[1]**2+g[2]**2)+1e-6; o.n=[(a/n).astype(np.float32) for a in g]; o.f0=full(np.abs(X),Y,Z,Q,None,None,None,None).astype(np.float32); o.shape=X.shape
    def _at(o,a,X,Y,Z,k=1): c=o.c; return map_coordinates(a,[(X-c[0])/c[3],(Y-c[1])/c[3],(Z-c[2])/c[3]],order=k,mode='nearest')
    def nrm(o,X,Y,Z): return [o._at(a,np.abs(X),Y,Z) for a in o.n]
    def F(o,X,Y,Z,parts=False): X=np.abs(X); n=o.nrm(X,Y,Z); return full(X,Y,Z,o.Q,o.M,o.Mt,n[0],n[1],parts)
    def grid(o,h):
        x,y,z=grid(h); f=np.empty((len(x),len(y),len(z)),np.float32); band=.075+h
        for i in range(0,len(x),24):
            X,Y,Z=np.meshgrid(x[i:i+24],y,z,indexing='ij'); c=o._at(o.f0,np.abs(X),Y,Z); m=np.abs(c)<band; f[i:i+24]=c
            f[i:i+24][m]=o.F(X[m],Y[m],Z[m])
        return f,(x,y,z)
ST_=3.435/2030
def mesh(f,ax):
    from skimage.measure import marching_cubes as mc
    x,y,z=ax; h=x[1]-x[0]; V,F,_,_=mc(f,0.0,spacing=(h,h,h)); V=V+[x[0],y[0],z[0]]; F=F[:,::-1] if True else F
    return V.astype(np.float64),F.astype(np.int64)
def cutmirror(V,F):
    """x=0에서 자르고 거울로 붙인다(가운데 점은 함께 쓴다)."""
    k=V[:,0]>-1e-9; 
    # 가운데를 가로지르는 삼각형: x<0인 점을 x=0으로 밀기
    V=V.copy(); keep=(V[F][:,:,0]>0).any(1); F=F[keep]; V[V[:,0]<0,0]=0
    used=np.unique(F); r=-np.ones(len(V),int); r[used]=np.arange(len(used)); V=V[used]; F=r[F]
    # 찌그러진 삼각형 버리기
    a=np.linalg.norm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),axis=1); F=F[a>1e-12]
    mid=V[:,0]<1e-7; m=np.arange(len(V)); M=V.copy(); M[:,0]*=-1; r=np.where(mid,m,len(V)+np.cumsum(~mid)-1); V2=np.r_[V,M[~mid]]; F2=np.r_[F,r[F][:,::-1]]
    # 거울 반쪽의 순서 매기기
    return V2,F2
if __name__=='__main__':
    import cv2, rast
    h=float(sys.argv[1]) if len(sys.argv)>1 else .01; t=time.time(); Q,ol,e=SH.solved()
    import relief as RL; B=Body(Q,RL.side(),RL.top()); print('성긴 격자 %.1fs'%(time.time()-t)); f,ax=B.grid(h); print('촘촘한 격자 %.1fs'%(time.time()-t)); V,F=mesh(f,ax); V,F=cutmirror(V,F); print('점',len(V),'면',len(F),'%.1fs'%(time.time()-t)); np.savez(SH.O+'../w/draft.npz',V=V,F=F)
    N=rast.normals(V,F); vol=np.einsum('ij,ij->i',V[F[:,0]],np.cross(V[F[:,1]],V[F[:,2]])).sum()/6; print('부피',vol)
    if vol<0: F=F[:,::-1]; N=-N
    ims=[]
    for vw in ('side','front','back','top','bottom'):
        im,m,_,_=rast.shade(V,F,vw,scale=.5,N=N); mk=cv2.imread(SH.O+'mask_%s.png'%vw,0); mk=cv2.resize(mk,(im.shape[1],im.shape[0])); cs,_=cv2.findContours((mk>127).astype(np.uint8),cv2.RETR_LIST,cv2.CHAIN_APPROX_NONE); im=im.copy(); cv2.drawContours(im,cs,-1,(0,0,255),1); ims.append(im)
    cv2.imwrite(SH.O+'d_side.jpg',ims[0][150:760,20:1130],[1,88]); fb=np.hstack([ims[1][40:860,290:880],ims[2][40:860,290:880]]); cv2.imwrite(SH.O+'d_fb.jpg',fb,[1,88]); tb=np.vstack([ims[3][220:680,20:1130],ims[4][240:650,20:1130]]); cv2.imwrite(SH.O+'d_tb.jpg',tb,[1,88])
