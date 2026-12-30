"""가죽을 입힌 모델을 눈으로 본다: python seen.py [이름=near_uv] [보기...]  (body face hands feet back pose)
   사진과 견줄 수 있게 부드러운 위쪽 빛으로 그린다. 긴 털(hair.py)은 게임에서 본다."""
from place import W, O, U
import numpy as np, cv2, sys, rast
def frame(yaw,pitch): a,b=np.radians(yaw),np.radians(pitch); f=np.array([np.sin(a)*np.cos(b),np.sin(b),np.cos(a)*np.cos(b)]); r=np.cross([0,1,0],f); r/=np.linalg.norm(r); return r,np.cross(f,r),f      # 오른쪽, 위, 카메라 쪽 (yaw 0 앞, 90 동물의 왼쪽)
def shot(V,F,N,uv,C,at,yaw,pitch,m,w,h,D=9.0,ss_=2,bg=205,sun=(.25,.85,.45),ext=None,spec=.0):
    """V,F: 온몸(거울까지). uv: 면의 세 꼭짓점마다. m: 화면 높이가 몇 m"""
    r,u,f=frame(yaw,pitch); W_,H_=w*ss_,h*ss_; q=V-np.asarray(at,float); d=D-q@f; k=H_/m*D/d; P=np.c_[W_/2+q@r*k,H_/2-q@u*k,d]; tid,zb,bc=rast.raster(P,F,W_,H_); M=tid>=0; t=tid[M]; b=np.c_[bc[M],1-bc[M].sum(1)]; n=(N[F[t]]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); q=(uv[t]*b[...,None]).sum(1); S=C.shape[0]; c=rast.samp(C,np.c_[q[:,0]*S-.5,(1-q[:,1])*S-.5]); l=np.array(sun); l=l/np.linalg.norm(l); lit=.50+.28*n[:,1]+.62*np.clip(n@l,0,1)
    o=np.full((H_,W_,3),(bg/255)**2.2,np.float32); e=c*lit[:,None]
    if spec: hv=l+f; hv/=np.linalg.norm(hv); e=e+spec*np.clip(n@hv,0,1)[:,None]**24
    o[M]=e; o=cv2.resize(o,(w,h),interpolation=cv2.INTER_AREA); return (np.clip(o,0,1)**(1/2.2)*255).astype(np.uint8)
def whole(name='near_uv'):
    d=np.load(W+name+'.npz'); V,F,N,uv=d['V'].astype(float),d['F'],d['N'].astype(float),d['uv'].astype(float); n=len(V); R=np.array([-1,1,1.0]); return np.r_[V,V*R],np.r_[F,F[:,::-1]+n],np.r_[N,N*R],np.r_[uv,uv[:,::-1]]
if __name__=='__main__':
    what=sys.argv[1:] or ['body','face']; C=(cv2.imread(W+'coat.png').astype(np.float32)/255)**2.2; G=whole(); H=np.hstack; J=np.vstack
    try:
        import parts; e=[]; p=parts.Parts(); parts.eyeball(p,28,14); q,f=p.done(); n=len(G[0]); m=len(q['V']); R=np.array([-1,1,1.0]); G=(np.r_[G[0],q['V'],q['V']*R],np.r_[G[1],f+n,f[:,::-1]+n+m],np.r_[G[2],q['N'],q['N']*R],np.r_[G[3],q['U'][f],q['U'][f][:,::-1]])
    except Exception as x: print('눈알 없이',x)
    c=(0,.82,.10)
    if 'body' in what: cv2.imwrite(O+'seen_body.jpg',J([H([shot(*G,C,c,90,2,2.1,820,620),shot(*G,C,c,38,8,2.1,620,620),shot(*G,C,c,0,2,2.1,560,620)]),H([shot(*G,C,c,180,4,2.1,560,620),shot(*G,C,c,140,30,2.1,620,620),shot(*G,C,c,90,78,2.1,820,620)])]),[1,92])
    if 'face' in what: a=(0,1.28,1.0); cv2.imwrite(O+'seen_face.jpg',H([shot(*G,C,a,0,-7,.62,640,700,7,spec=.02),shot(*G,C,a,40,0,.62,640,700,7,spec=.02),shot(*G,C,a,90,0,.62,640,700,7,spec=.02)]),[1,92])
    if 'hands' in what: a=(.49,.14,.94); b=(.27,.06,-.42); cv2.imwrite(O+'seen_hands.jpg',J([H([shot(*G,C,a,0,5,.36,440,440,5),shot(*G,C,a,90,5,.36,440,440,5),shot(*G,C,a,180,5,.36,440,440,5),shot(*G,C,a,10,-80,.36,440,440,5)]),H([shot(*G,C,b,20,40,.42,440,440,5),shot(*G,C,b,90,10,.42,440,440,5),shot(*G,C,b,200,10,.42,440,440,5),shot(*G,C,b,20,-85,.42,440,440,5)])]),[1,92])
    if 'under' in what: cv2.imwrite(O+'seen_under.jpg',H([shot(*G,C,(0,.7,.1),0,-88,2.1,700,900),shot(*G,C,(0,.9,.4),25,-35,1.9,700,900),shot(*G,C,(0,.8,-.3),180,-20,1.5,700,900)]),[1,92])
