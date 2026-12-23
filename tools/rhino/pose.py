"""파이썬에서 뼈를 움직여 살이 어떻게 따라오는지 본다(가중치 확인용)."""
import numpy as np, bones as BN
IX=BN.IX; R0=BN.REST; PA=BN.PARENT
def rot(ax,a):
    ax=np.array(ax,float); ax/=np.linalg.norm(ax); K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]); return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*(K@K)
X_=(1,0,0); Y_=(0,1,0); Z_=(0,0,1)      # X축 +: 앞이 아래로(고개 숙임), 다리는 뒤로
def world(loc,move=None):
    """loc: {뼈: 3x3 제 회전}, 반만 도는 뼈는 자식(fore, can, shank, meta)의 반"""
    G=[None]*BN.NB; T=[None]*BN.NB; from scipy.spatial.transform import Rotation as Ro
    hf={'elb':'fore','car':'can','stif':'shank','hock':'meta'}
    for i,n in enumerate(BN.NAMES):
        b,sd=(n[:-2],n[-2:]) if n[-2:] in('_l','_r') else (n,'')
        r=loc.get(n,None)
        if b in hf and hf[b]+sd in loc: r=Ro.from_rotvec(Ro.from_matrix(loc[hf[b]+sd]).as_rotvec()*.5).as_matrix()
        r=np.eye(3) if r is None else r; p=PA[i]
        if p<0: G[i]=r; T[i]=R0[i]+(np.zeros(3) if move is None else np.array(move))
        else: G[i]=G[p]@r; T[i]=T[p]+G[p]@(R0[i]-R0[p])
    return np.array(G),np.array(T)
def skin(V,W,G,T):
    o=np.zeros_like(V)
    for i in range(BN.NB):
        w=W[:,i:i+1]
        if w.max()>1e-4: o+=w*((V-R0[i])@G[i].T+T[i])
    return o
def mirror(v,f,W):
    m=v.copy(); m[:,0]*=-1; ix=np.array([IX[n[:-2]+('_r' if n.endswith('_l') else '_l')] if n[-2:] in('_l','_r') else IX[n] for n in BN.NAMES]); return np.r_[v,m],np.r_[f,f[:,::-1]+len(v)],np.r_[W,W[:,ix]]
def top4(W):
    k=np.argsort(-W,1)[:,4:]; W=W.copy(); np.put_along_axis(W,k,0,1); return W/W.sum(1,keepdims=True)
if __name__=='__main__':
    import rast, cv2; from head import O; d=np.load(O+'../w/mid.npz'); v,f,W=mirror(d['V'],d['F'],d['W'].astype(float)); W=top4(W)
    D=np.radians
    P={ 'gather':({'pelvis':rot(X_,D(-6)),'loin':rot(X_,D(9)),'chest':rot(X_,D(7)),'neck1':rot(X_,D(-4)),'thigh_l':rot(X_,D(-38)),'shank_l':rot(X_,D(38)),'meta_l':rot(X_,D(-40)),'hfoot_l':rot(X_,D(30)),'hum_l':rot(X_,D(20)),'fore_l':rot(X_,D(-10)),'can_l':rot(X_,D(95)),'ffoot_l':rot(X_,D(25)),'scap_l':rot(X_,D(10))},None),
        'stretch':({'pelvis':rot(X_,D(7)),'loin':rot(X_,D(-7)),'chest':rot(X_,D(-6)),'thigh_l':rot(X_,D(30)),'shank_l':rot(X_,D(12)),'meta_l':rot(X_,D(-8)),'hfoot_l':rot(X_,D(45)),'hum_l':rot(X_,D(-28)),'fore_l':rot(X_,D(-8)),'can_l':rot(X_,D(4)),'scap_l':rot(X_,D(-12))},None),
        'low':({'chest':rot(X_,D(6)),'neck1':rot(X_,D(16)),'neck2':rot(X_,D(14)),'head':rot(X_,D(10)),'fore_l':rot(X_,D(-45)),'can_l':rot(X_,D(80)),'hum_l':rot(X_,D(-12)),'tail1':rot(X_,D(-60)),'tail2':rot(X_,D(-40))},None),
        'toss':({'chest':rot(X_,D(-8)),'neck1':rot(X_,D(-16)),'neck2':rot(X_,D(-15)),'head':rot(X_,D(-18)),'jaw':rot(X_,D(14)),'ear_l':rot(Y_,D(-40))},None)}
    a=[]
    for n,(l,m) in P.items():
        G,T=world(l,m); q=skin(v,W,G,T); a.append(rast.view3(q,f,(6.4,1.0,1.6),tgt=(0,.86,.38),fov=30,w=960,h=560)); cv2.putText(a[-1],n,(12,30),0,.9,(30,30,30),2,cv2.LINE_AA)
    cv2.imwrite(O+'pose.jpg',np.vstack([np.hstack(a[:2]),np.hstack(a[2:])]),[1,86])
