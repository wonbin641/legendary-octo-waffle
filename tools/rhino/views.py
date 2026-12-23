"""사진 다섯 장의 카메라와 비틀기: 모델의 점 -> 사진 픽셀. 고개 각도처럼 사진마다 다른 자세는 먼저 모델을 그 자세로 옮긴 뒤 찍고,
남은 어긋남은 기준점(눈, 콧구멍, 뿔 뿌리, 윤곽)으로 부드럽게 편다(박판 스플라인)."""
import mouth as MO
import numpy as np, cv2, rast, bones as BN
from head import O,U
from scipy.interpolate import RBFInterpolator
IX=BN.IX; s,U0,V0=rast.s,rast.U0,rast.V0; FR=rast.FR; ST=rast.ST; SB=rast.SB
FILE={'side':'side.png','front':'front.png','back':'back.png','top':'top.png','bottom':'underside.png'}
def zy(u,v): return (U0-u)*s,(V0-v)*s
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
def headw(P,W): return np.clip(W[:,IX['head']]+W[:,IX['jaw']]+W[:,IX['ear_l']]+W[:,IX['lid_l']]+.72*W[:,IX['neck2']]+.25*W[:,IX['neck1']],0,1)
# 앞 사진은 옆 사진보다 고개를 9.9도 들고 있다
HA,HZ,HY=np.radians(9.9),-.071,-.008
def pose_front(P,w):
    z=P[:,2]; y=P[:,1]; a=HA*w; c,k=np.cos(a),np.sin(a); dz,dy=z-1.0,y-1.15; o=P.copy(); o[:,2]=1.0+dz*c-dy*k+HZ*w; o[:,1]=1.15+dz*k+dy*c+HY*w; return o
TA=np.radians(7.9)
def proj(P,w,view):
    """비틀기 전의 사진 좌표와 깊이(작을수록 가까움)"""
    x,y,z=P.T
    if view=='side': return np.c_[U0-z/s,V0-y/s],-x
    if view=='front': q=pose_front(P,w); d=FR['D']-q[:,2]; return np.c_[FR['uc']+FR['f']*q[:,0]/d,FR['vh']+FR['f']*(FR['Hc']-q[:,1])/d],d
    if view=='back': return np.c_[1166-800*x,1678-812*(y)+0*z],z      # 대강의 뒤 카메라: 비틀기가 맞춘다
    if view=='top': return np.c_[100+(2.18-z)/ST,893.5+(x*np.cos(TA)+(.85-y)*np.sin(TA))/ST],-(y*np.cos(TA)+x*np.sin(TA))
    if view=='bottom': return np.c_[88+(2.18-z)/SB,878-x/SB],y
class Surf:
    """옆 사진의 (u,v) -> 모델 겉면의 점(왼쪽)"""
    def __init__(o,V,F):
        P,d=proj(V,np.zeros(len(V)),'side'); o.t,o.z,o.b=rast.raster(np.c_[P*.5,d],F,1168,876); o.V,o.F=V,F
    def __call__(o,u,v):
        j,i=int(round(v*.5)),int(round(u*.5)); k=o.t[max(j-1,0):j+2,max(i-1,0):i+2]; assert (k>=0).any(),(u,v); x=-o.z[max(j-1,0):j+2,max(i-1,0):i+2][k>=0].min(); z,y=zy(u,v); return np.array([x,y,z])
def mid_pt(V,u=None,v=None,side=None):
    """가운데 선(x=0)의 점: 옆 사진의 높이 v(또는 u)에서 앞(+z)이나 위(+y) 끝"""
    m=V[V[:,0]<1e-6]; z,y=zy(0 if u is None else u,0 if v is None else v)
    if v is not None: k=m[np.abs(m[:,1]-y)<.012]; return k[np.argmax(k[:,2])]
    k=m[np.abs(m[:,2]-z)<.012]; return k[np.argmax(k[:,1])]
C=1163.5
def marks(view,V,F,W):
    """(모델 점, 사진 px) 목록. 왼쪽 반만 쓰므로 앞 사진은 오른쪽(u>C)의 값을 쓴다."""
    S=Surf(V,F); w=headw(V,W); hd=(W[:,IX['head']]+W[:,IX['jaw']])>.6; ear=W[:,IX['ear_l']]>.4; L=[]; A=lambda p,q: L.append((np.asarray(p,float),np.asarray(q,float)))
    P,_=proj(V,w,view)
    def edge(rows,sel,sgn=1):       # 줄마다 모델 윤곽의 끝점 <- 사진의 u
        for v,u in rows:
            k=sel&(np.abs(P[:,1]-v)<7); 
            if k.sum()<2: continue
            i=np.where(k)[0]; i=i[np.argmax(sgn*P[i,0])]; L.append((P[i].copy(),np.array([u,v],float)))
    if view=='front':
        A(S(560,900),(1350,780)); A(S(430,1098),(1289,1050)); A(S(398,1132),(1271,1106)); A(S(456,1126),(1331,1112)); 
        A(mid_pt(V,v=1163),(C,1147)); A(mid_pt(V,v=1100),(C,1047)); A(mid_pt(V,v=1078),(C,988)); A((0,)+zy(440,1176)[::-1],(C,1176))
        A((0,)+zy(322,1060)[::-1],(C,950)); A((0,)+zy(118,785)[::-1],(C,514)); A((.103,)+zy(345,985)[::-1],(1264,850)); A((.104,)+zy(428,862)[::-1],(1277,722)); A((.030,)+zy(385,800)[::-1],(1200,655))
        A((.045,)+zy(230,894)[::-1],(1205,700)); A((.019,)+zy(154,828)[::-1],(1183,570))
        A((0,)+zy(690,519)[::-1],(C,292)); A((.13,1.440,1.225),(1290,350)); A((.205,1.350,1.235),(1364,437))
        edge([(500,1386),(560,1384),(620,1382),(680,1384),(740,1384),(800,1384),(860,1383),(920,1379),(980,1352)],hd&~ear)
        bd=~hd&~ear; A((0,)+zy(840,424)[::-1],(C,145))
        lf=(W[:,IX['fore_l']]+W[:,IX['can_l']]+W[:,IX['ffoot_l']]+W[:,IX['elb_l']]+W[:,IX['car_l']])>.5
        edge([(1140,1552),(1200,1528),(1250,1497),(1300,1478),(1350,1455),(1400,1437),(1450,1425),(1500,1424),(1550,1436),(1600,1483),(1640,1480)],lf); edge([(1250,1290),(1300,1283),(1350,1276),(1400,1273),(1450,1273),(1500,1278),(1550,1268),(1600,1250),(1640,1262)],lf,-1)
        edge([(450, 1528), (480, 1566), (520, 1600), (560, 1622), (600, 1640), (650, 1655), (700, 1661), (760, 1666), (820, 1662), (880, 1650), (940, 1632), (1000, 1603)],bd)
        for x,q in ((.20,(1330,1035)),(.30,(1425,1016)),(.38,(1500,1018)),(.44,(1565,1030))): L.append((proj(np.array([[x,.715,.70]]),np.zeros(1),view)[0][0],np.array(q,float)))      # 치마 살의 아랫단
    if view=='back':
        rump=(W[:,IX['pelvis']]+W[:,IX['thigh_l']])>.55; sh=(W[:,IX['shank_l']]+W[:,IX['meta_l']]+W[:,IX['hfoot_l']]+W[:,IX['hock_l']]+W[:,IX['stif_l']])>.5
        A((0,1.425,-1.10),(1166,470)); A((0,1.52,-.60),(1166,335)); A((0,1.50,-.80),(1166,360)); A((.075,1.33,-1.20),(1093,560)); A((0,.75,-1.25),(1166,1130)); A((.20,.70,-1.26),(1010,1172)); A((.33,.72,-1.18),(905,1160))
        yv=lambda y:1678-812*y
        for y,u in ((1.42,880),(1.34,800),(1.25,762),(1.13,742),(1.0,742),(.90,762),(.80,795)):
            k=rump&(np.abs(V[:,1]-y)<.012)&(V[:,2]<-.80); i=np.where(k)[0]; i=i[np.argmax(V[i,0])]; L.append((P[i].copy(),np.array([u,yv(y)+{1.42:0,1.34:0,1.25:-5,1.13:-5,1.0:0,.90:20,.80:40}[y]],float)))
        for (y,uo,ui,v) in ((.62,885,1085,1190),(.50,905,1095,1275),(.40,930,1108,1360),(.30,945,1110,1440),(.20,955,1100,1520),(.12,925,1104,1580),(.05,900,1120,1640)):
            k=sh&(np.abs(V[:,1]-y)<.012); i=np.where(k)[0]; a=i[np.argmax(V[i,0])]; b=i[np.argmin(V[i,0])]; L.append((P[a].copy(),np.array([uo,v],float))); L.append((P[b].copy(),np.array([ui,v],float)))
    if view=='top':
        A((.16,1.405,1.212),(675,985)); A((0,)+zy(690,519)[::-1],(745,868)); A((0,)+zy(560,690)[::-1],(612,874)); A((0,)+zy(118,785)[::-1],(102,875)); A((0,)+zy(371,779)[::-1],(366,877)); A((0,)+zy(442,872)[::-1],(500,876)); A((0,)+zy(366,855)[::-1],(372,877)); A((.07,)+zy(500,770)[::-1],(545,935)); A((.10,)+zy(345,985)[::-1],(330,958)); A((.10,)+zy(436,874)[::-1],(440,957))
        for z,u,v in ((1.00,800,850),(.80,905,846),(.40,1140,845),(0.0,1385,843),(-.42,1640,839),(-.70,1800,842),(-.92,1930,850),(-1.10,2060,872)):
            m=V[(V[:,0]<1e-6)&(np.abs(V[:,2]-z)<.07)]; y=m[np.argmax(m[:,1]),1]; A((0,y,z),(u,v))
        bd=~hd&~ear
        for u,v in ((800,1092),(900,1130),(1000,1205),(1100,1240),(1200,1218),(1300,1216),(1400,1240),(1500,1258),(1600,1256),(1700,1232),(1800,1205),(1900,1216),(2000,1190),(2080,1110)):
            k=bd&(np.abs(P[:,0]-u)<7)&(V[:,1]>.55); i=np.where(k)[0]; i=i[np.argmax(P[i,1])]; L.append((P[i].copy(),np.array([u,v],float)))
    if view=='bottom':
        # 아래 사진: 위쪽(v<878)이 왼쪽 몸(+x)
        for x_,u,v in MO.PHOTO:
            z_=np.interp(x_,MO.LINE[:,0],MO.LINE[:,1]) if x_<.145 else 2.18-(u-88)*SB; i=np.where((V[:,1]<.545)&(np.abs(V[:,2]-z_)<.03)&(np.abs(V[:,0]-x_)<.03))[0]; i=i[np.argmin(np.hypot(V[i,0]-x_,V[i,2]-z_))]; L.append((proj(np.array([[x_,V[i,1],z_]]),np.zeros(1),view)[0][0],np.array([u,v],float)))
        for u,v0,v1 in ((380,898,792),(420,890,760),(520,885,748),(620,885,735),(700,885,700),(1000,890,640),(1100,890,600),(1200,890,585),(1300,890,565),(1400,890,558),(1500,890,562),(1600,890,580)):
            k=np.abs(P[:,0]-u)<8; i=np.where(k&(V[:,1]<1.0))[0]; a=i[np.argmin(P[i,1])]; L.append((P[a].copy(),np.array([u,v1],float))); m=i[V[i,0]<.012]
            if len(m): b=m[np.argmin(V[m,1])]; L.append((P[b].copy(),np.array([u,v0],float)))
    q=[]
    for a,b in L: q.append((proj(a[None],np.ones(1) if view=='front' and a[2]>1.0 and not (abs(a[0])<1e-9 and a[1]>1.72) else np.zeros(1),view)[0][0] if a.size==3 else a,b))
    return np.array([a for a,_ in q]),np.array([b for _,b in q])
class View:
    def __init__(o,name,V,F,W,full=None):
        o.name=name; o.im=cv2.imread(U+FILE[name]); G=16; gx=np.arange(-200,2560,G); gy=np.arange(-200,1980,G); o.G=G; X,Y=np.meshgrid(gx,gy); q=np.c_[X.ravel(),Y.ravel()].astype(float)
        if name=='side': o.D=None; o.res=np.zeros(1)
        else:
            a,b=marks(name,V,F,W); o.a,o.b=a,b
            if name in('front',): m=np.array([2*C,0]); sg=np.array([-1,1]); k=np.abs(a[:,0]-C)>3; a=np.r_[a,(m+a*sg)[k]]; b=np.r_[b,(m+b*sg)[k]]       # 거울의 점도(가운데가 비뚤지 않게)
            r=RBFInterpolator(a,b-a,kernel='thin_plate_spline',smoothing=6.0,degree=1); o.D=r(q).reshape(len(gy),len(gx),2).astype(np.float32); lim=140; o.D=np.clip(o.D,-lim,lim); o.res=np.linalg.norm(r(a)+a-b,axis=1)
        # 가려짐: 거울까지 붙인 몸으로 깊이를 잰다
        M=V.copy(); M[:,0]*=-1; VV=np.r_[V,M]; FF=np.r_[F,F[:,::-1]+len(V)]; ww=np.r_[headw(V,W)]*1.0; ww=np.r_[ww,ww]; P,d=proj(VV,ww,name); o.tid,o.zb,_=rast.raster(np.c_[P*.5,d],FF,1168,876)
    def uv(o,P,w):
        p,d=proj(P,w,o.name)
        if o.D is None: return p,p,d
        g=np.c_[(p[:,0]+200)/o.G,(p[:,1]+200)/o.G]; return p+rast.samp(o.D,g),p,d
    def see(o,p,d,tol=.020):
        z=o.zb; z=np.where(z>1e8,1e3,z); z=cv2.erode(z.astype(np.float32),np.ones((3,3),np.uint8)); k=rast.samp(z,p*.5)[:,0]; return np.clip((k+tol-d)/tol*1.0,0,1)
if __name__=='__main__':
    import time; t=time.time(); d=np.load(O+'../w/mid.npz'); V,F,W=d['V'],d['F'],d['W'].astype(float); w=headw(V,W); o=[]
    M=V.copy(); M[:,0]*=-1; VV=np.r_[V,M]; FF=np.r_[F,F[:,::-1]+len(V)]; NN=rast.normals(VV,FF)
    for n in ('front','back','top','bottom'):
        v=View(n,V,F,W); print(n,'기준점',len(v.a),'움직임 px 가운데 %.0f 최대 %.0f'%(np.median(np.linalg.norm(v.b-v.a,axis=1)),np.linalg.norm(v.b-v.a,axis=1).max()),'남은 어긋남 px 평균 %.1f 최대 %.1f'%(v.res.mean(),v.res.max()),'%.1fs'%(time.time()-t))
        im=v.im.copy(); 
        # 모델의 격자선을 사진 위에: 비틀기가 맞는지 본다
        uv,p,dd=v.uv(V,w); vis=v.see(p,dd)>.5; 
        for a,b in zip(v.a,v.b): cv2.circle(im,tuple(int(q) for q in b),7,(0,0,255),-1,cv2.LINE_AA); cv2.arrowedLine(im,tuple(int(q) for q in a),tuple(int(q) for q in b),(255,120,0),2,cv2.LINE_AA)
        cv2.imwrite(O+'v_%s.jpg'%n,cv2.resize(im,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA),[1,86])
