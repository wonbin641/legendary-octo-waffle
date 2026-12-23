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
def top4(Wt): k=np.argsort(-Wt,1)[:,4:]; Wt=Wt.copy(); np.put_along_axis(Wt,k,0,1); return Wt/Wt.sum(1,keepdims=True)
r=lambda a,ax=X_: rot(ax,D(a))
POSES={'graze':dict(chest=r(6),neck1=r(24),neck2=r(20),neck3=r(14),head=r(-6),scap_l=r(8),hum_l=r(-22),fore_l=r(6),hum_r=r(12),fore_r=r(6),ear_l=r(-30,Y_)),
 'gather':dict(pelvis=r(-9),loin=r(9),chest=r(7),neck1=r(-6),neck2=r(-4),thigh_l=r(-44),shank_l=r(46),meta_l=r(-46),hpast_l=r(24),thigh_r=r(-34),shank_r=r(30),meta_r=r(-30),scap_l=r(10),hum_l=r(26),fore_l=r(-44),can_l=r(88),past_l=r(40),scap_r=r(6),hum_r=r(12),fore_r=r(-60),can_r=r(100),past_r=r(30),tail1=r(-40),tail2=r(-20)),
 'stretch':dict(pelvis=r(8),loin=r(-6),chest=r(-7),neck1=r(6),neck2=r(4),thigh_l=r(32),shank_l=r(6),meta_l=r(-4),hpast_l=r(50),thigh_r=r(22),shank_r=r(16),meta_r=r(-10),scap_l=r(-14),hum_l=r(-46),fore_l=r(-6),can_l=r(2),past_l=r(-20),scap_r=r(-8),hum_r=r(-28),fore_r=r(-20),can_r=r(22),tail1=r(-50),tail2=r(-20)),
 'turn':dict(neck1=r(16,Y_),neck2=r(20,Y_),neck3=r(18,Y_),head=r(16,Y_),jaw=r(12),chest=r(5,Y_),ear_l=r(50,Y_),tail1=r(20,Z_),tail2=r(20,Z_))}
if __name__=='__main__':
    import rast, cv2, multiprocessing as mp; from scipy.spatial import cKDTree
    m=np.load(W+'mid.npz'); h=np.load(W+'half.npz'); c=np.load(W+'coat3d.npz')['u']; s=np.clip(c*4+.5,0,1)[:,None]; col=np.array([30,34,40.])*(1-s)+np.array([205,222,232.])*s; v,f=m['V'],m['F']; from weights import simp,compact
    hv,hf=h['V'].astype(float),h['F'].astype(int); f,_=simp(hv,hf,260000,.01,None,c[:,None],np.array([.05])); f,u,v,col=compact(f,hv,col); d,i=cKDTree(m['V']).query(v,k=3); w=1/(d+1e-5); w/=w.sum(1,keepdims=True); Wt=(m['W'][i]*w[...,None]).sum(1).astype(float); V,F,Wt=mirror(v,f,Wt); Wt=top4(Wt); col=np.r_[col,col]
    def one(k): G,T=world(POSES[k]); q=skin(V,Wt,G,T); e=(6.4,1.15,1.6) if k!='turn' else (4.6,1.5,4.2); im=rast.view3(q,F,e,tgt=(0,.92,.2),fov=27,w=960,h=620,col=col); cv2.putText(im,k,(12,30),0,.9,(30,30,30),2,cv2.LINE_AA); return im
    with mp.get_context('fork').Pool(4) as p: a=p.map(one,list(POSES))
    cv2.imwrite(O+'pose.jpg',np.vstack([np.hstack(a[:2]),np.hstack(a[2:])]),[1,88])
