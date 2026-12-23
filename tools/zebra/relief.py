"""근육과 골: 걷는 영상의 픽셀 위에 곡선으로 그린 골과 불룩함(side), 앞에서 본 것(front), 다리의 힘줄(legs), 입(mouth). 값은 m(밖으로 +)."""
import numpy as np
from scipy.spatial import cKDTree
from scipy.interpolate import PchipInterpolator as PC
from scipy.ndimage import map_coordinates
from place import zy
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
def dense(P,st=.5):
    P=np.array(P,float); d=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; t=np.arange(0,d[-1]+st,st); t[-1]=min(t[-1],d[-1]); return np.c_[PC(d,P[:,0])(t),PC(d,P[:,1])(t)],t/d[-1]
class Map:
    G=1.0
    def __init__(s,x0,x1,y0,y1): s.b=(x0,y0); s.U,s.V=np.meshgrid(np.arange(x0,x1,s.G),np.arange(y0,y1,s.G)); s.R=np.zeros(s.U.shape,np.float32); s.P=np.c_[s.U.ravel(),s.V.ravel()].astype(float)
    def fold(s,P,dep,w,bl=0.,br=0.,bw=12.,ends=(.18,.18),step=0.,sw=16.):
        """dep 골 깊이, w 골의 반폭 px, bl/br 왼쪽·오른쪽(진행 방향 기준) 불룩함, step 오른쪽이 통째로 낮아지는 정도"""
        C,t=dense(P); d,i=cKDTree(C).query(s.P,distance_upper_bound=max(bw*3.2,w*4,sw*3.2 if step else 0)); m=np.isfinite(d); d=d[m]; i=i[m]; T=np.gradient(C,axis=0); T/=np.maximum(np.linalg.norm(T,axis=1,keepdims=True),1e-9); r=s.P[m]-C[i]; sg=np.sign(T[i,0]*r[:,1]-T[i,1]*r[:,0]); a=t[i]; win=ss(a,0,max(ends[0],1e-6))*ss(1-a,0,max(ends[1],1e-6)); win=win*np.exp(-((r*T[i]).sum(1)/max(w,3))**2)
        x=d/bw; b=np.where(sg>0,br,bl)*x*np.exp(.5-.5*x*x); st=np.where(sg>0,-step*np.exp(-(d/sw)**2),0.0); o=np.zeros(len(s.P),np.float32); o[m]=(-dep*np.exp(-np.abs(d/w)**1.6)+b+st)*win; s.R+=o.reshape(s.R.shape)
    def bump(s,c,r,h,ang=0.): a=np.radians(ang); du=s.U-c[0]; dv=s.V-c[1]; p=(du*np.cos(a)+dv*np.sin(a))/r[0]; q=(-du*np.sin(a)+dv*np.cos(a))/r[1]; s.R+=h*np.exp(-(p*p+q*q))
    def at(s,u,v): return map_coordinates(s.R,[(v-s.b[1])/s.G,(u-s.b[0])/s.G],order=1,mode='constant',cval=0.0)
_S=None
def side():
    global _S
    if _S is not None: return _S
    M=Map(330,1130,95,470); f=M.fold; b=M.bump
    # ---- 머리: 눈두덩, 눈 위의 오목, 광대 능선, 뺨 근육, 콧등 옆 골, 입술
    f([(404,226),(409,215),(419,209),(430,210),(439,217),(442,228)],-.0055,4.5,ends=(.3,.3)); b((436,199),(8,9),-.0050); f([(409,239),(420,241.5),(432,239),(441,233)],.0022,2.2,ends=(.3,.3)); f([(446,236),(436,249),(422,259),(408,269),(396,281)],-.0030,4.5,ends=(.25,.5)); f([(441,258),(436,274),(434,291),(436,308),(440,321)],.0026,5.0,br=.0,bl=.0028,bw=7,ends=(.4,.35))
    f([(410,206),(401,228),(392,250),(383,272),(374,292)],.0026,4.0,ends=(.4,.4)); b((456,262),(18,34),.0040,12); b((372,334),(9,12),.0030); b((398,350),(13,7),.0035)
    # ---- 턱 뒤와 목의 골
    f([(482,184),(488,210),(491,240),(490,268),(485,292)],.0062,5.5,bl=.0,br=.0045,bw=12,ends=(.3,.3)); f([(497,291),(520,311),(548,336),(570,362),(588,398)],.0062,5.5,bl=.0038,br=.0050,bw=12,ends=(.25,.22)); f([(500,232),(540,258),(585,300),(616,352)],.0035,7,bl=.0030,br=.0030,bw=17,ends=(.35,.3))
    f([(482,160),(500,169.5),(530,184.5),(560,198.5),(600,211),(640,218)],.0030,3.0,ends=(.1,.2))
    # ---- 어깨: 어깨뼈 앞 가장자리, 가시, 어깨 끝, 세 갈래 근육의 뒤 가장자리, 팔꿈치
    f([(694,226),(672,254),(650,290),(630,330),(616,362)],.0048,8,bl=.0,br=.0062,bw=18,ends=(.3,.25)); f([(702,238),(682,276),(660,316),(642,352)],-.0045,6,ends=(.35,.35)); b((694,300),(17,34),.0035,25); b((618,378),(14,15),.0090); f([(730,268),(722,312),(710,356),(694,396),(676,428)],.0066,9,bl=.0,br=.0070,bw=19,ends=(.4,.15)); b((676,384),(24,28),.0075,-30); b((664,434),(9,8),.0065); f([(640,366),(652,392),(660,418)],.0035,6,ends=(.4,.4))
    f([(604,402),(618,420),(640,436)],.0040,6,bl=.0030,br=.0030,bw=12,ends=(.3,.3))
    # ---- 갈비(아주 옅게), 옆구리의 오목, 배와 뒷다리의 살
    for k,u in enumerate((752,774,796,818,840,862,884)): f([(u+16,268+k*2),(u+10,312),(u-2,356),(u-18,404)],.0006,4.5,bl=.0006,br=.0006,bw=8,ends=(.3,.3))
    b((938,276),(20,30),-.0095,8); f([(978,428),(962,400),(950,370),(944,340)],-.0050,7,ends=(.15,.6)); b((966,254),(15,11),.0085,10)
    # ---- 엉덩이와 넓적다리의 근육
    f([(1000,240),(1016,286),(1022,332),(1012,380),(1000,414)],.0040,9,bl=.0030,br=.0035,bw=20,ends=(.3,.3)); f([(1072,252),(1084,300),(1085,344),(1078,388),(1071,428)],.0070,7,bl=.0035,br=.0050,bw=14,ends=(.3,.2)); b((1101,308),(9,16),.0060); b((988,424),(15,13),.0070); pass
    _S=M; return M
def front(X,Y,Z):
    """가슴의 두 근육과 그 사이의 골(앞을 보는 곳에만)"""
    g=ss(Z,.55,.72)*ss(Y,.70,.80)*(1-ss(Y,1.02,1.16)); return g*(-.012*np.exp(-(X/.020)**2)+.010*np.exp(-(((X-.082)/.052)**2+((Y-.90)/.11)**2)))
def line(Y,Z,P,dep,w):
    P=np.array(P,float); o=np.argsort(P[:,1]); z=PC(P[o,1],P[o,0])(np.clip(Y,P[:,1].min(),P[:,1].max())); lo,hi=P[:,1].min(),P[:,1].max(); return -dep*np.exp(-((Z-z)/w)**2)*ss(Y,lo,lo+min(.07,(hi-lo)*.4))*(1-ss(Y,hi-min(.07,(hi-lo)*.4),hi))
def legs(X,Y,Z):
    """앞팔과 정강이의 근육 골, 대롱뼈와 힘줄 사이의 골(z, y)"""
    r=np.zeros(np.shape(X),np.float32); k=(Y<.90)&(Y>.14)
    if not k.any(): return r
    y,z=Y[k],Z[k]; o=np.zeros(y.shape); f=z>0; a,b=y[f],z[f]; o[f]=line(a,b,[(.612,.86),(.606,.72),(.601,.62),(.600,.52)],.0032,.015)+line(a,b,[(.560,.83),(.556,.70),(.558,.60),(.562,.52)],.0028,.013)+line(a,b,[(.5735,.375),(.5715,.30),(.5695,.195)],.0046,.0090)+line(a,b,[(.601,.51),(.603,.45),(.600,.40)],.0022,.012)
    a,b=y[~f],z[~f]; o[~f]=line(a,b,[(-.728,.86),(-.757,.74),(-.790,.62)],.0028,.017)+line(a,b,[(-.832,.770),(-.866,.68),(-.896,.605)],.0085,.0150)+line(a,b,[(-.895,.42),(-.8935,.32),(-.8935,.195)],.0046,.0090)+line(a,b,[(-.860,.56),(-.880,.50),(-.890,.44)],.0025,.012); r[k]=o; return r
LIP=[(346,341.5),(352,349),(361,353.6),(372,354.6),(383,352.6),(394,347.6),(405,340.8),(414,334.6),(421,330.2)]      # 입술 선(옆에서)
_L=None
def lip(Y,Z):
    """입술 선까지의 거리(아래가 +), 입꼬리까지의 몫"""
    global _L
    if _L is None: P=np.array([zy(u,v) for u,v in LIP]); C,t=dense(P*1000,.5); C/=1000; T=np.gradient(C,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); _L=(cKDTree(C),C,T,t)
    k,C,T,t=_L; d,i=k.query(np.stack([Z,Y],-1).reshape(-1,2)); r=np.stack([Z,Y],-1).reshape(-1,2)-C[i]; s=np.sign(T[i,0]*r[:,1]-T[i,1]*r[:,0]); return (d*s).reshape(np.shape(Y)),t[i].reshape(np.shape(Y)),d.reshape(np.shape(Y))
def mouth(f,X,Y,Z,smax):
    """입: 선을 따라 둥근 골(앞에서 넓고 입꼬리로 갈수록 좁다), 도톰한 윗입술과 조금 들어간 아랫입술"""
    m=(Z>1.29)&(Z<1.68)&(Y>.99)&(Y<1.24)&(X<.12)
    if not m.any(): return f
    f=np.array(f,copy=True); y,z,g=Y[m],Z[m],f[m]; s,t,d=lip(y,z); e=1-ss(t,.80,1); low=ss(s,-.001,.004); g=g-.0032*np.exp(-((s+.011)/.008)**2)*e+low*e*(.0030-.0052*np.exp(-((s-.013)/.008)**2)); r=.0056-.0022*ss(t,.3,1.0); f[m]=smax(g,-(np.hypot(d,np.minimum(g,0)*.75)-r),.0030); return f
