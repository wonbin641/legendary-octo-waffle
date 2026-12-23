"""입: 아래에서 본 사진의 입술 선. 주둥이 맨 앞을 가로지른 뒤 양옆으로 돌아 뒤로 가고, 그 안쪽이 아랫입술이다(위에서 내려다본 x, z)."""
import numpy as np
from scipy.spatial import cKDTree
LINE=np.array([(0,1.786),(.04,1.785),(.08,1.782),(.10,1.778),(.116,1.771),(.128,1.761),(.137,1.747),(.143,1.728),(.147,1.70),(.149,1.67),(.151,1.652)])
PHOTO=[(0,290,905),(.05,293,876),(.10,297,846),(.128,303,829),(.143,320,819),(.149,340,817)]      # 그 선이 사진에 있는 자리: x, u, v
YM=([1.30,1.42,1.52,1.60,1.645],[.62,.545,.505,.462,.4446])     # 옆 사진의 입술 선(입꼬리에서 앞으로): z, y
ss=lambda q,a,b: (lambda t:t*t*(3-2*t))(np.clip((q-a)/(b-a),0,1))
_t=np.r_[0,np.cumsum(np.hypot(*np.diff(LINE,axis=0).T))]; _q=np.linspace(0,_t[-1],700); P=np.c_[np.interp(_q,_t,LINE[:,0]),np.interp(_q,_t,LINE[:,1])]; TREE=cKDTree(P)
def plan(x,z):
    """입술 선까지의 거리(안쪽이 +)와 거리"""
    x=np.abs(np.asarray(x,float)); z=np.asarray(z,float); s=x.shape; d=np.full(s,9.0); k=(z>1.50)&(z<1.90)&(x<.26)
    if k.any(): d[k]=TREE.query(np.c_[x[k],z[k]])[0]
    inn=(z<np.interp(x,LINE[:,0],LINE[:,1]))&(x<.151); return np.where(inn,d,-d),d
def carve(f,X,Y,Z,smax,zm,ym):
    """겉면(f)에 입을 판다: 선을 따라 둥근 골, 바깥은 도톰한 윗입술, 안은 골 쪽으로 살짝 들어간 아랫입술"""
    di,du=plan(X,Z); on=(1-ss(Y,.505,.54))*ss(Z,1.60,1.66); f=f+on*(.006*ss(di,0,.016)*(1-ss(di,.035,.090))-.006*np.exp(-((di+.014)/.011)**2))
    f=np.where(Y<.54,smax(f,-(np.hypot(du,f)-(.0065+.004*ss(Z,1.70,1.775))),.005),f);      # (골은 앞에서 넓고 옆으로 갈수록 좁다)
    return np.where(X>.143,smax(f,-(np.hypot(Z-zm,Y-ym)-.010),.010),f)
def jaw(x,y,z):
    """아래턱의 몫: 입술 선 안쪽과, 입꼬리까지는 옆 사진의 선 아래. 앞쪽 끝이 가장 크게 움직이고 입꼬리로 갈수록 줄어든다(양옆이 네모나게 벌어지지 않게)"""
    di,_=plan(x,z); a=ss(np.interp(z,*YM)-y,-.004,.004)*ss(z,1.30,1.50)*(1-ss(z,1.640,1.650)); b=ss(di,-.002,.003)*(y<.535)*ss(z,1.60,1.645); return np.maximum(a,b)*(.25+.75*ss(z,1.58,1.765))
def inside(x,y,z,lo=-.002,hi=.004):
    di,_=plan(x,z); return ss(di,lo,hi)*(y<.535)
def dark(P,head,a=.0062,b=.0062):
    """입 속: 입술 선의 골 바닥과 벽. 턱을 벌리면 넓게 늘어나 보이므로 무늬 없이 어둡게 칠한다"""
    _,du=plan(P[:,0],P[:,2]); k=.42+.58*ss(P[:,2],1.70,1.775); return (1-ss(du,a*k,(a+b)*k))*(P[:,1]<.535)*(P[:,2]>1.6)*head
