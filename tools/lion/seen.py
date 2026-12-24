"""게임에 넣을 메시(final.npz)를 가죽 그림과 함께 그려 본다: python seen.py <이름> [자세] [단계]"""
from place import W, O
import numpy as np, cv2, sys, rast, pose as PO, show as SH
def load(lv=0):
    d=np.load(W+'final.npz'); g=lambda k: d['%s%d'%(k,lv)]; n=len(g('V')); Wt=np.zeros((n,PO.BN.NB)); np.add.at(Wt,(np.arange(n)[:,None],g('ix')),g('wq')/255.0); return dict(V=g('V'),N=g('N'),F=g('F'),W=Wt,uv=g('U')[g('F')],M=g('M'),im=(cv2.imread(W+'coat.png').astype(np.float32)/255)**2.2)
def posed(M,ps):
    if not ps: return M['V'],M['N']
    G,T=PO.world(PO.POSES[ps] if isinstance(ps,str) else ps); V=PO.skin(M['V'],M['W'],G,T); N=np.einsum('nb,bij,nj->ni',M['W'],G,M['N']); return V,N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
if __name__=='__main__':
    what=sys.argv[1]; ps=sys.argv[2] if len(sys.argv)>2 and sys.argv[2]!='-' else None; M=load(int(sys.argv[3]) if len(sys.argv)>3 else 0); V,N=posed(M,ps); a=lambda *q,**k: SH.shot(M,V,N,*q,**k)
    if what=='head': im=np.hstack([a((0,1.45,3.2),(0,1.29,1.05),11,640,700),a((2.0,1.45,3.0),(0,1.29,1.05),10,640,700),a((3.2,1.32,1.1),(0,1.29,1.08),11,640,700)])
    if what=='mouth': im=np.hstack([a((0,1.50,3.4),(0,1.44,1.02),11,640,700),a((1.9,1.35,3.6),(0,1.42,1.02),11.5,640,700),a((3.2,1.42,1.6),(0,1.42,1.0),12,640,700)])
    if what=='eye': im=np.hstack([a((.9,1.40,2.2),(.09,1.355,1.10),5,640,640),a((.1,1.40,2.6),(.09,1.355,1.10),4.4,640,640),a((2.2,1.40,1.6),(.09,1.355,1.10),5,640,640)])
    if what=='body': im=np.vstack([np.hstack([a((9,1.0,.1),(0,.72,.1),13,960,560),a((3.6,1.7,4.2),(0,.75,.15),20,960,560)]),np.hstack([a((3.4,1.6,-4.4),(0,.70,-.1),20,960,560,sun=(.6,.8,-.4)),a((0,1.35,4.6),(0,1.05,.8),16,480,560),a((2.6,-1.2,2.6),(0,.45,.1),26,480,560,sun=(.4,-.6,.5))])])
    cv2.imwrite(O+'seen_%s.jpg'%what,im,[1,90])
