"""파이썬에서 뼈를 움직여 살이 어떻게 따라오는지 본다(가중치 확인용)."""
from place import W, O
import numpy as np, bones as BN
from scipy.spatial.transform import Rotation as Ro
IX=BN.IX; R0=BN.REST; PA=BN.PARENT; D=np.radians
def rot(ax,a): ax=np.array(ax,float); return Ro.from_rotvec(ax/np.linalg.norm(ax)*a).as_matrix()
X_=(1,0,0); Y_=(0,1,0); Z_=(0,0,1)      # X축 +: 앞이 아래로(고개 숙임), 다리는 뒤로
def world(loc,move=None):
    G=[None]*BN.NB; T=[None]*BN.NB
    for i,n in enumerate(BN.NAMES):
        b,sd=(n[:-2],n[-2:]) if n[-2:] in('_l','_r') else (n,''); r=loc.get(n)
        if b in BN.HALF and BN.HALF[b]+sd in loc: r=Ro.from_rotvec(Ro.from_matrix(loc[BN.HALF[b]+sd]).as_rotvec()*.5).as_matrix()
        r=np.eye(3) if r is None else r; p=PA[i]
        if p<0: G[i]=r; T[i]=R0[i]+(np.zeros(3) if move is None else np.array(move,float))
        else: G[i]=G[p]@r; T[i]=T[p]+G[p]@(R0[i]-R0[p])
    return np.array(G),np.array(T)
def skin(V,Wt,G,T):
    o=np.zeros_like(V)
    for i in range(BN.NB):
        w=Wt[:,i]; k=w>1e-4
        if k.any(): o[k]+=w[k,None]*((V[k]-R0[i])@G[i].T+T[i])
    return o
SWAP=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in('_l','_r') else IX[n] for n in BN.NAMES])
def mirror(v,f,Wt): m=v.copy(); m[:,0]*=-1; return np.r_[v,m],np.r_[f,f[:,::-1]+len(v)],np.r_[Wt,Wt[:,SWAP]]
def top4(Wt): f=-np.sort(-Wt,1)[:,4:5]; q=np.maximum(Wt-f,0); return q/q.sum(1,keepdims=True)      # 다섯째 몫만큼 모두 덜어 낸다: 넷째와 다섯째가 바뀌는 곳에서 끊기지 않게
r=lambda a,ax=X_: rot(ax,D(a)); LL,LR=(.7285,.1697,-.6637),(.7285,-.1697,.6637)      # 눈꺼풀이 도는 축(두 눈구석을 잇는 줄): +면 아래로
POSES={'shut':dict(jaw=r(-4.6)),'calm':dict(jaw=r(-4.6)),'blink':dict(jaw=r(-4.6),lidu_l=r(58,LL),lidu_r=r(58,LR),lidl_l=r(-14,LL),lidl_r=r(-14,LR)),'roar':dict(chest=r(-6),neck1=r(-10),neck2=r(-12),head=r(-22),jaw=r(46),tong1=r(-8),tong2=r(-10),ear_l=r(-20,Y_),ear_r=r(20,Y_),tail1=r(-8),tail2=r(-10)),
 'stretch':dict(pelvis=r(10),loin=r(-8),back=r(-8),chest=r(-8),neck1=r(8),neck2=r(6),head=r(4),thigh_l=r(50),shank_l=r(-18),meta_l=r(28),htoe_l=r(26),thigh_r=r(40),shank_r=r(-10),meta_r=r(20),htoe_r=r(30),scap_l=r(-18),hum_l=r(-52),fore_l=r(14),paw_l=r(14),scap_r=r(-14),hum_r=r(-38),fore_r=r(0),paw_r=r(30),tail1=r(-40),tail2=r(-10)),
 'gather':dict(pelvis=r(-26),loin=r(18),back=r(16),chest=r(12),neck1=r(-10),neck2=r(-8),thigh_l=r(-50),shank_l=r(28),meta_l=r(-24),thigh_r=r(-38),shank_r=r(34),meta_r=r(-30),scap_l=r(16),hum_l=r(46),fore_l=r(-62),paw_l=r(40),toe_l=r(20),scap_r=r(12),hum_r=r(34),fore_r=r(-30),paw_r=r(30),tail1=r(-30),tail2=r(-20)),
 'turn':dict(neck1=r(-20,Y_),neck2=r(-22,Y_),head=r(-24,Y_),jaw=r(14),chest=r(-4,Y_),thigh_l=r(-14),shank_l=r(20),meta_l=r(-16),hum_l=r(-18),fore_l=r(-30),paw_l=r(40),tail1=r(14,Z_),tail2=r(16,Z_))}
if __name__=='__main__':
    import rast, cv2, multiprocessing as mp; m=np.load(W+'mid.npz'); V,F,Wt=mirror(m['V'].astype(float),m['F'],m['W'].astype(float)); Wt=top4(Wt)
    def one(k): G,T=world(POSES[k]); q=skin(V,Wt,G,T); e={'roar':(3.4,1.5,4.6),'turn':(-3.4,1.5,5.0)}.get(k,(6.6,1.0,1.2)); im=rast.view3(q,F,e,tgt=(0,.95,.45) if k in('roar','turn') else (0,.78,.1),fov=24,w=960,h=620); cv2.putText(im,k,(12,30),0,.9,(30,30,30),2,cv2.LINE_AA); return im
    with mp.get_context('fork').Pool(4) as p: a=p.map(one,list(POSES))
    cv2.imwrite(O+'pose.jpg',np.vstack([np.hstack(a[:2]),np.hstack(a[2:])]),[1,88])
