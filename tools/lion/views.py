"""사진 다섯 장의 카메라와 비틀기: 모델의 점 -> 사진 픽셀. 옆 사진으로 만든 몸이라 옆은 거의 그대로이고, 남은 어긋남(눈·콧구멍·입술·엉덩이의 폭)은
기준점으로 부드럽게 편다(박판 스플라인). 왼쪽 반(x>0)만 쓴다: 앞 사진은 화면 오른쪽, 뒤 사진도 화면 오른쪽 엉덩이를 거울로."""
from place import W, O, U, uv as side_uv, zy, K
import numpy as np, cv2, rast, bones as BN, body as B
from scipy.interpolate import RBFInterpolator
IX=BN.IX; ss=B.ss; FILE=dict(side='side.png',front='front.png',back='back.png',top='top.png',under='underside.png')
FA=np.radians(17); FS=1160.0; PH,PP,BS=.20,.15,1100.0; ST,SU=.001388,.001407
def proj(P,view):
    """비틀기 전의 사진 좌표와 깊이(작을수록 가까움)"""
    x,y,z=P.T
    if view=='side': return np.stack(side_uv(z,y,x),1),-x
    if view=='front': c,s=np.cos(FA),np.sin(FA); return np.c_[778+FS*x,580-FS*((y-1.262)*c-(z-1.15)*s)],-(z*c+y*s)
    if view=='back': q=z+.5; a=x*np.cos(PH)+q*np.sin(PH); f=q*np.cos(PH)-x*np.sin(PH); return np.c_[612+BS*a,1905-BS*(y*np.cos(PP)+f*np.sin(PP))],f*np.cos(PP)-y*np.sin(PP)
    if view=='top': return np.c_[448+(z+.63)/ST,581-x/ST],-y
    if view=='under': return np.c_[515+(z+.63)/SU,588+x/SU],y
FACE={'side':lambda N:N[:,0],'front':lambda N:N[:,2]*np.cos(FA)+N[:,1]*np.sin(FA),'back':lambda N:(-N[:,2]*np.cos(PH)+N[:,0]*np.sin(PH))*np.cos(PP)+N[:,1]*np.sin(PP),'top':lambda N:N[:,1],'under':lambda N:-N[:,1]}
class Front:
    """앞에서 본 겉면: (x,y) -> z"""
    def __init__(o,V,F): P=np.c_[(V[:,0]+.02)*500,(1.62-V[:,1])*500,-V[:,2]]; o.t,o.z,_=rast.raster(P,F,220,300)
    def __call__(o,x,y):
        while True:
            j,i=int(round((1.62-y)*500)),int(round((x+.02)*500)); q=o.z[max(j-1,0):j+2,max(i-1,0):i+2]
            if (q<1e8).any(): return np.array([x,y,-q[q<1e8].min()])
            print('  앞에서 비어 있음',x,y); x-=.004
def lip_pt(V,z):
    """입술 선 위에서 앞뒤 자리 z의 겉면 점"""
    x,y,zz=V.T; k=np.where((np.abs(zz-z)<.010)&(np.abs(y-B.lipy(x,zz))<.009)&(y>1.0))[0]; i=k[np.argmax(x[k])]; return np.array([x[i],B.lipy(x[i],zz[i]),zz[i]])
def marks(view,V,F,Wt):
    m,e,f,n,h=B.eye_axes(); a,b=np.array(B.EYE['a']),np.array(B.EYE['b']); S=Front(V,F); L=[]; A=lambda p,q: L.append((proj(np.asarray(p,float)[None],view)[0][0],np.asarray(q,float))); keep=lambda p: A(p,proj(np.asarray(p,float)[None],view)[0][0]); P,_=proj(V,view)
    top,bot=m+f*np.interp(0,*B.EYE['U']),m+f*np.interp(0,*B.EYE['D']); no=[(q[2]+.001,q[1],q[0]) for q in B.NOSE[1:]]
    def edge(rows,sel,sgn=1,yv=None):
        for v,u in rows:
            k=np.where(sel&(np.abs(P[:,1]-v)<8))[0]
            if len(k)>1: i=k[np.argmax(sgn*P[k,0])]; L.append((P[i].copy(),np.array([u,v],float)))
    if view=='front':
        for p in (a,b,top,bot): keep(p)
        for p,q in ((no[0],(817,643)),(no[1],(831,638)),(no[2],(843,627)),(no[3],(854,616)),(S(0,1.277),(778,628)),(S(.034,1.280),(818,621)),(S(0,1.224),(778,691)),(S(0,1.190),(778,707)),(S(0,1.158),(778,722)),(S(.018,1.160),(800,728)),(S(0,1.146),(778,737)),
            (lip_pt(V,1.255),(836,750)),(lip_pt(V,1.225),(866,765)),(S(0,1.110),(778,775)),(S(0,1.080),(778,818)),(S(.050,1.090),(835,812)),(S(0,1.376),(778,472)),(S(0,1.330),(778,545)),(S(.050,1.330),(838,548)),(S(0,1.470),(778,338)),(S(.105,1.190),(900,700)),(S(.060,1.405),(853,412)),(S(.075,1.235),(880,655)),(S(.13,1.30),(938,560)),(S(.12,1.42),(925,400)),(S(.15,1.22),(958,680))): A(p,q)
    if view=='side':
        for p,q in ((a,(1618,303)),(b,(1583,279)),(top,(1598,273)),(bot,(1601,301)),(no[3],(1700,353)),(no[2],(1709,364)),(no[1],(1717,374)),(lip_pt(V,1.120),(1606,439)),(lip_pt(V,1.165),(1632,441)),(lip_pt(V,1.205),(1660,444)),(lip_pt(V,1.245),(1690,436)),((.034,1.150,1.270),(1708,426))): A(p,q)
        for u,v in ((1737,360),(1720,390),(1712,470),(1650,280),(1600,215),(1560,440),(1520,360),(1500,300),(1540,200),(1560,480),(1400,300),(1400,600),(1000,400),(1000,900),(500,400),(500,1100),(1180,1100),(640,480),(800,840)): L.append((np.array([u,v],float),)*2)
    if view=='back':
        A((0,1.044,-.5475),(602,775)); A((0,1.223,-.36),(705,553)); A((0,1.15,-.52),(612,640)); leg=(Wt[:,IX['thigh_l']]+Wt[:,IX['stif_l']]+Wt[:,IX['shank_l']]+Wt[:,IX['hock_l']]+Wt[:,IX['meta_l']])>.55
        edge([(800,902),(900,908),(1000,915),(1100,917),(1200,910),(1300,905),(1400,893),(1500,890),(1560,886),(1640,883),(1700,893),(1780,915)],leg); edge([(1350,760),(1420,775),(1500,779),(1580,772),(1660,776),(1740,792),(1820,812)],leg,-1); A((.02,.80,-.52),(655,1060)); A((.045,.90,-.555),(690,900))
    return np.array([a for a,_ in L]),np.array([b for _,b in L])
# ---- 발바닥: (모델의 발바닥 살 자리 -> 아래 사진) 아핀으로
SOLE={'f':([(0,.548),(-.0556,.605),(-.0195,.629),(.0195,.629),(.0556,.601)],[(1523,797),(1583,738),(1607,783),(1592,822),(1547,840)]),'h':([(0,-.537),(-.0475,-.509),(-.0166,-.488),(.0166,-.488),(.0475,-.512)],[(621,777),(663,734),(686,768),(680,800),(642,816)])}
def sole_uv(P,k):
    m,q=[np.array(a,float) for a in SOLE[k]]; A=np.linalg.lstsq(np.c_[m,np.ones(len(m))],q,rcond=None)[0]; x0=B.PAW[k]['x']; return np.c_[P[:,0]-x0,P[:,2],np.ones(len(P))]@A
class View:
    def __init__(o,name,V,F,Wt):
        o.name=name; o.im=cv2.imread(U+FILE[name]); G=16; hh,ww=o.im.shape[:2]; gx=np.arange(-200,ww+260,G); gy=np.arange(-200,hh+260,G); o.G=G; o.sz=(ww,hh); X,Y=np.meshgrid(gx,gy); q=np.c_[X.ravel(),Y.ravel()].astype(float); o.D=None
        if name in('front','side','back'):
            a,b=marks(name,V,F,Wt); o.a,o.b=a,b
            if name=='front': m=np.array([2*778.0,0]); sg=np.array([-1,1]); k=np.abs(a[:,0]-778)>3; a=np.r_[a,(m+a*sg)[k]]; b=np.r_[b,(m+b*sg)[k]]
            r=RBFInterpolator(a,b-a,kernel='thin_plate_spline',smoothing=3.0,degree=1); o.D=np.clip(r(q).reshape(len(gy),len(gx),2),-90,90).astype(np.float32); o.res=np.linalg.norm(r(a)+a-b,axis=1)
            if name=='side': o.D*=ss(X,1380,1500)[...,None]      # (얼굴에서만)
        M=V.copy(); M[:,0]*=-1; VV=np.r_[V,M]; FF=np.r_[F,F[:,::-1]+len(V)]; P,d=proj(VV,name); o.tid,o.zb,_=rast.raster(np.c_[P*.5,d],FF,ww//2,hh//2); o.VV,o.FF,o.P=VV,FF,P
    def warp(o,p): return p if o.D is None else p+rast.samp(o.D,np.c_[(p[:,0]+200)/o.G,(p[:,1]+200)/o.G])
    def uv(o,P): p,d=proj(P,o.name); return o.warp(p),p,d
    def see(o,p,d,tol=.020):
        z=np.where(o.zb>1e8,1e3,o.zb); z=cv2.erode(z.astype(np.float32),np.ones((3,3),np.uint8)); k=rast.samp(z,p*.5)[:,0]; return np.clip((k+tol-d)/tol,0,1)
if __name__=='__main__':
    d=np.load(W+'mid.npz'); V,F,Wt=d['V'].astype(float),d['F'],d['W'].astype(float); B.eye_fit(B.body().Q); out=[]
    m,e,f,n,h=B.eye_axes(); t=np.linspace(-1,1,40); eye=np.r_[[m+e*h*k+f*np.interp(h*k,*B.EYE['U']) for k in t],[m+e*h*k+f*np.interp(h*k,*B.EYE['D']) for k in t[::-1]]]; lips=np.array([lip_pt(V,z) for z in np.linspace(1.118,1.262,30)]); nos=np.array([(q[2],q[1],q[0]) for q in B.NOSE])
    for nm,(x0,y0,x1,y1),s in (('front',(560,260,1000,880),1.6),('side',(1470,160,1770,510),2.8),('back',(380,540,980,1940),.71)):
        v=View(nm,V,F,Wt); print(nm,'기준점',len(v.a),'움직임 px 가운데 %.0f 최대 %.0f'%(np.median(np.linalg.norm(v.b-v.a,axis=1)),np.linalg.norm(v.b-v.a,axis=1).max()),'남은 어긋남 px 평균 %.1f 최대 %.1f'%(v.res.mean(),v.res.max())); im=v.im.copy(); T=lambda P:(v.warp(proj(P,nm)[0])*8).astype(np.int32)
        for c in (eye,lips,nos): cv2.polylines(im,[T(c)],c is eye,(0,0,255),1,cv2.LINE_AA,3)
        q=v.warp(v.P); tid,_,_=rast.raster(np.c_[q,proj(v.VV,nm)[1]],v.FF,*v.sz); k=(tid>=0).astype(np.uint8); g=cv2.morphologyEx(k,cv2.MORPH_GRADIENT,np.ones((3,3),np.uint8))>0; im[g]=(255,80,0)
        for a,b in zip(v.a,v.b): cv2.circle(im,tuple(int(c) for c in b),2,(0,255,0),-1,cv2.LINE_AA)
        out.append(cv2.resize(im[y0:y1,x0:x1],None,fx=s,fy=s,interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC)[:990])
    h=max(o.shape[0] for o in out); cv2.imwrite(O+'views.jpg',np.hstack([cv2.copyMakeBorder(o,0,h-o.shape[0],0,6,cv2.BORDER_CONSTANT) for o in out]),[1,88])
