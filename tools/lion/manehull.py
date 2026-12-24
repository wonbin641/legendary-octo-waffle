"""갈기의 덩어리: 옆 사진의 갈기 윤곽과 앞 사진의 폭으로 부풀린 겉면(shape.py와 같은 풀이). hull(X,Y,Z)는 거리함수, 겉면은 w/hull.npz."""
from place import W, O, K, zy, uv
import numpy as np, importlib.util, time
def _own():
    s=importlib.util.find_spec('shape'); m=importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
SH=_own(); SH.U0,SH.U1,SH.V0,SH.V1=940,1650,80,940; SH.NX=int((SH.U1-SH.U0)/SH.H)+1; SH.NY=int((SH.V1-SH.V0)/SH.H)+1
SH.OUT=[(1572,206),(1562,174),(1541,149),(1506,126),(1452,117),(1389,138),(1326,163),(1263,199),(1200,239),(1146,275),(1101,311),(1047,352),(1003,390),(980,432),(981,500),(997,555),(1013,609),(1027,672),(1040,735),(1046,798),(1050,850),(1074,893),(1108,885),(1140,850),(1190,838),(1250,842),(1326,858),(1400,860),(1455,815),(1478,740),(1505,680),(1551,632),(1590,572),(1613,515),(1602,474),(1583,436),(1569,384),(1563,320),(1567,260)]
SH.CP=[ # (u, v, 반폭 m)
 (1550,167,.050),(1550,185,.098),(1550,215,.130),(1550,250,.142),(1550,300,.144),(1550,350,.146),(1550,400,.150),(1550,440,.154),(1570,480,.140),(1570,530,.120),(1570,575,.080),
 (1522,146,.074),(1522,165,.136),(1522,187,.176),(1522,220,.196),(1522,270,.200),(1522,330,.202),(1530,400,.204),(1530,460,.198),(1530,520,.176),(1530,580,.146),(1530,630,.090),
 (1475,132,.076),(1475,150,.138),(1475,187,.194),(1475,230,.224),(1475,280,.244),(1475,340,.256),(1475,420,.262),(1475,500,.248),(1475,580,.238),(1475,650,.200),(1475,710,.120),
 (1400,150,.066),(1400,180,.142),(1400,230,.200),(1400,290,.236),(1400,360,.264),(1400,440,.284),(1400,520,.294),(1400,600,.296),(1400,680,.282),(1400,760,.236),(1400,820,.140),
 (1300,192,.056),(1300,222,.118),(1300,275,.176),(1300,345,.222),(1300,425,.252),(1300,505,.284),(1300,585,.300),(1300,665,.296),(1300,735,.268),(1300,790,.200),(1300,830,.110),
 (1200,254,.048),(1200,284,.100),(1200,335,.154),(1200,405,.205),(1200,485,.248),(1200,565,.274),(1200,640,.278),(1200,700,.256),(1200,745,.215),(1200,790,.130),
 (1100,328,.046),(1100,356,.098),(1100,410,.155),(1100,480,.208),(1100,560,.243),(1100,640,.256),(1100,720,.252),(1100,790,.226),(1100,845,.165),
 (1035,372,.044),(1035,400,.094),(1035,455,.156),(1035,535,.206),(1035,615,.224),(1035,695,.222),(1035,770,.196)]
SH.solve.__defaults__=(SH.CP,)+SH.solve.__defaults__[1:]      # (기본값이 몸통의 조절점에 묶여 있다)
_Q=None
def Q():
    global _Q
    if _Q is None:
        from scipy.ndimage import spline_filter; q,ol,e=SH.solved(); _Q=(spline_filter(q.astype(np.float64),order=3),np.gradient(q,SH.H*K),ol,e)
    return _Q
EARC,EARU,EARO=np.array([.199,1.434,.937]),np.array([.66,.75,-.08]),np.array([.42,-.12,.90])      # 귀의 가운데, 위, 열린 쪽(body.py의 EAR)
def socket(X,Y,Z,r=(.080,.082,.075),d=.060):
    """귀 앞의 빈 자리(안쪽이 음수): 갈기는 귀를 덮지 않고 둘레를 돌아간다"""
    u=EARU/np.linalg.norm(EARU); o=EARO-u*(EARO@u); o=o/np.linalg.norm(o); b=np.cross(u,o); c=EARC+o*d; q=(np.abs(X)-c[0],Y-c[1],Z-c[2]); e=lambda a:q[0]*a[0]+q[1]*a[1]+q[2]*a[2]; return (np.sqrt((e(b)/r[0])**2+(e(u)/r[1])**2+(e(o)/r[2])**2)-1)*min(r)
def hull(X,Y,Z):
    f=mass(X,Y,Z); g=-socket(X,Y,Z); h=np.clip(.5+.5*(f-g)/.018,0,1); return g*(1-h)+f*h+.018*h*(1-h)
def mass(X,Y,Z):
    from scipy.ndimage import map_coordinates as mc; c,(gy,gx),_,_=Q(); u,v=uv(Z,Y); gi=(u-SH.U0)/SH.H; gj=(v-SH.V0)/SH.H; q=mc(c,[gj,gi],order=3,mode='nearest',prefilter=False); g=np.hypot(mc(gx,[gj,gi],order=1,mode='nearest'),mc(gy,[gj,gi],order=1,mode='nearest')); return (X*X-q)/np.sqrt(4*X*X+g*g+1e-5)
def build(h=.006):
    import body as B; x=np.arange(-2*h,.34,h); y=np.arange(.36,1.72,h); z=np.arange(.08,1.22,h); X,Y,Z=np.meshgrid(x,y,z,indexing='ij'); f=hull(np.abs(X),Y,Z).astype(np.float32); V,F=B.mesh(f,(x,y,z)); V,F=B.cutmirror(V,F); F=B.biggest(V,F); u=np.unique(F); r=-np.ones(len(V),int); r[u]=np.arange(len(u)); return V[u],r[F]
if __name__=='__main__':
    t=time.time(); _,_,ol,e=Q(); print('풀이 %.1fs'%(time.time()-t),'조절점 오차 cm: 평균 %.2f 최대 %.2f'%(abs(e).mean()*100,abs(e).max()*100)); V,F=build(); np.savez(W+'hull.npz',V=V,F=F); print('갈기 덩어리: 점',len(V),'면',len(F),'x 최대 %.3f'%V[:,0].max(),'y',V[:,1].min().round(3),V[:,1].max().round(3),'z',V[:,2].min().round(3),V[:,2].max().round(3),'%.1fs'%(time.time()-t))
    import cv2, rast; m=np.load(W+'mid.npz'); v=m['V'].astype(float); f=m['F']; M=v.copy(); M[:,0]*=-1; bv=np.r_[v,M]; bf=np.r_[f,f[:,::-1]+len(v)]; A=np.r_[bv,V]; Fa=np.r_[bf,F+len(bv)]; c=np.r_[np.tile([110.,150,190],(len(bv),1)),np.tile([50.,80,120],(len(V),1))]; N=np.r_[rast.normals(bv,bf),rast.normals(V,F)]
    a=[rast.view3(A,Fa,e_,tgt=g,fov=q,w=640,h=700,col=c,N=N,amb=.7) for e_,g,q in (((-9,1.0,.55),(0,1.0,.55),9),((0,2.6,5.6),(0,1.0,.8),13),((3.2,1.7,3.6),(0,1.0,.6),17))]; cv2.imwrite(O+'hull.jpg',np.hstack(a),[1,90])
