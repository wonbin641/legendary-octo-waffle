"""파이썬에서 뼈를 움직여 살이 어떻게 따라오는지 본다(가중치 확인용): python pose.py [mid|near]"""
from place import W, O
import numpy as np, sys, bones as BN
from scipy.spatial.transform import Rotation as Ro
IX=BN.IX; R0=BN.REST; PA=BN.PARENT; D=np.radians
def rot(ax,a): ax=np.array(ax,float); return Ro.from_rotvec(ax/np.linalg.norm(ax)*a).as_matrix()
X_=(1,0,0); Y_=(0,1,0); Z_=(0,0,1)      # X축 +: 앞이 아래로(고개 숙임), 팔다리는 뒤로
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
r=lambda a,ax=X_: rot(ax,D(a))
def both(**k):
    """왼쪽 것을 거울로 오른쪽에도"""
    o={}; M=np.diag([-1.0,1,1])
    for n,m in k.items(): o[n+'_l']=m; o[n+'_r']=M@m@M
    return o
fist=dict(f1a=r(78),f2a=r(80),f3a=r(80),f4a=r(80),f1b=r(6),f2b=r(6),f3b=r(6),f4b=r(6),t1=r(30,(0,0,1))@r(20),t2=r(30))
opn={'f%da'%k:r(6) for k in (1,2,3,4)}; opn.update({'f%db'%k:r(-70) for k in (1,2,3,4)})
up=dict(pelvis=r(-46),loin=r(-6),back=r(-4),chest=r(-2)); legs=both(thigh=r(38),shank=r(16),foot=r(-2))
POSES={'rest':dict(jaw=r(-1.2)),'wide':dict(up,**legs,**both(scap=r(10,Z_),hum=r(62,Z_)@r(36),fore=r(-20),hand=r(-20),**fist),neck1=r(6),neck2=r(4),head=r(2),jaw=r(38),lip_l=r(14),lip_r=r(14)),
 'beat':dict(up,**legs,**both(scap=r(-8),hum=r(-6)@r(34,Z_)@r(-24,Y_),fore=r(-96,(.9,.25,0)),hand=r(18),**fist),neck1=r(0),neck2=r(-6),head=r(-14),jaw=r(42),lip_l=r(16),lip_r=r(16)),
 'slam':dict(up,**legs,**both(scap=r(-26),hum=r(-118)@r(12,Z_),fore=r(-34),hand=r(-10),**fist),neck1=r(10),head=r(6),jaw=r(30)),
 'stretch':dict(pelvis=r(-4),loin=r(-6),back=r(-6),chest=r(-4),neck1=r(6),head=r(6),**both(thigh=r(58),shank=r(-26),foot=r(38),toes=r(-30),scap=r(-22),hum=r(-62),fore=r(18),hand=r(4))),
 'gather':dict(pelvis=r(20),loin=r(14),back=r(12),chest=r(2),neck1=r(-22),neck2=r(-14),head=r(-10),**both(thigh=r(-62),shank=r(20),foot=r(12),scap=r(12),hum=r(34),fore=r(-46),hand=r(44)))}
if __name__=='__main__':
    import rast, cv2, multiprocessing as mp; which=sys.argv[1] if len(sys.argv)>1 else 'mid'; m=np.load(W+which+'.npz'); V,F,Wt=mirror(m['V'].astype(float),m['F'],m['W'].astype(float)); Wt=top4(Wt)
    def one(k): G,T=world(POSES[k]); q=skin(V,Wt,G,T); q[:,1]-=q[:,1].min(); a=k in('wide','beat','slam'); im=np.hstack([rast.view3(q,F,(2.2,1.2,6.2) if a else (3.4,1.3,5.4),tgt=(0,1.0,.1) if a else (0,.75,.2),fov=24,w=560,h=640),rast.view3(q,F,(-5.6,1.6,-3.2) if a else (6.4,.9,.8),tgt=(0,1.0,0) if a else (0,.75,.2),fov=24,w=640,h=640)]); cv2.putText(im,k,(12,30),0,.9,(30,30,30),2,cv2.LINE_AA); return im
    with mp.get_context('fork').Pool(4) as p: a=p.map(one,list(POSES))
    cv2.imwrite(O+'pose.jpg',np.vstack([np.hstack(a[:2]),np.hstack(a[2:4]),np.hstack(a[4:])]),[1,86])
