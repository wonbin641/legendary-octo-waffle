"""마지막 그림 두 장: 색(그늘을 덜어낸 것)과 결(기울기 둘 + 그늘). 어두운 줄은 깊은 골로 읽어 높이를 만든다."""
import mouth as MO
import numpy as np, cv2, time, sys, rast
from head import O
from blend import pad
from uv import OUT,IN,HEAD,H1,H2,EO,EI,TL,SF,SH_,LF
def tangents():
    """삼각형마다 그림의 u, v 방향(모델 공간)"""
    d=np.load(O+'../w/near_uv.npz'); V,F,uv=d['V'].astype(float),d['F'],d['uv']; P=V[F]; e1=P[:,1]-P[:,0]; e2=P[:,2]-P[:,0]; d1=uv[:,1]-uv[:,0]; d2=uv[:,2]-uv[:,0]; D=d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]; D=np.where(np.abs(D)<1e-14,1e-14,D); tu=(e1*d2[:,1:]-e2*d1[:,1:])/D[:,None]; tv=(e2*d1[:,:1]-e1*d2[:,:1])/D[:,None]; k=lambda a:a/np.maximum(np.linalg.norm(a,axis=1,keepdims=True),1e-12); return k(tu),k(tv)
def ao(P,N,rays=48,far=.55,seed=3):
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; h=np.load(O+'../w/half.npz'); d=np.load(O+'../w/mid.npz'); V,F=d['V'].astype(np.float32),d['F']; M=V*[-1,1,1]; T=np.r_[V[F],M[F[:,::-1]]].astype(np.float32); sc=rs.EmbreeScene(); me=TriangleMesh(sc,T); n=len(P); acc=np.zeros(n,np.float32); a=np.where(np.abs(N[:,:1])<.9,[[1,0,0]],[[0,1,0]]); t=np.cross(a,N); t/=np.linalg.norm(t,axis=1,keepdims=True); b=np.cross(N,t); o=(P+N*.006).astype(np.float32); r=np.random.RandomState(seed)
    for i in range(rays):
        u=(i+r.rand(n))/rays; ph=2*np.pi*((i*.618034)%1+r.rand(n)*.13); s=np.sqrt(u); d_=(t*(s*np.cos(ph))[:,None]+b*(s*np.sin(ph))[:,None]+N*np.sqrt(1-u)[:,None]).astype(np.float32); q=sc.run(o,d_,output=1); hit=(q['primID']>=0)&(q['tfar']<far); acc+=np.where(hit,1-np.clip(q['tfar']/far,0,1)**.7,0)
    return 1-acc/rays
def main(S=2048):
    t0=time.time(); D=np.load(O+'../w/blend.npz'); T=np.load(O+'../w/texel_%d.npz'%S); m,L,P=T['m'],T['L'],T['P']; C,H=pad(D['C'].astype(np.float32),m),pad(D['H'].astype(np.float32),m); Y=(C+H)@np.array([.114,.587,.299],np.float32); lab=np.full((S,S),255,np.uint8); lab[m]=L; lab=pad(lab,m)
    h=np.zeros((S,S),np.float32); prev=Y; gs=lambda s:cv2.GaussianBlur(Y,(0,0),s); 
    for s,c in ((1.3,.80),(2.6,.90),(5.2,.70),(10.4,.22),(20.8,.05)):
        g=gs(s*.5) if s>1.4 else Y; b=g-gs(s); b=np.tanh(b/.45)*.45; h+=c*s*b*.66
    # 뿔과 발톱은 결이 얕고, 귀 속은 거의 없다
    kf=np.ones((S,S),np.float32); 
    for q,v in ((H1,.55),(H2,.55),(EI,.25),(EO,.45),(TL,.8),(SF,.7),(SH_,.7)): kf[lab==q]=v
    h*=kf; gx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3)/8; gy=-cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3)/8; sl=np.dstack([gx,gy]); mag=np.linalg.norm(sl,axis=2); print('기울기 std %.3f 95%% %.3f'%(sl[m].std(),np.percentile(mag[m],95)))
    # 가벼운 모델이 놓친 큰 주름: 정밀한 겉면의 법선을 그림의 축으로
    tu,tv=tangents(); f=T['f']; Nl,Nh=T['Nl'],T['Nh']; tu_,tv_=tu[f],tv[f]; o=lambda a: a-Nl*(a*Nl).sum(1,keepdims=True); a,b=o(tu_),o(tv_); a/=np.linalg.norm(a,axis=1,keepdims=True); b/=np.linalg.norm(b,axis=1,keepdims=True); z=np.clip((Nh*Nl).sum(1),.25,1); r=np.zeros((S,S,2),np.float32); r[m]=np.c_[-(Nh*a).sum(1)/z,-(Nh*b).sum(1)/z]; r=np.clip(r,-1.2,1.2); w=m.astype(np.float32); r=cv2.GaussianBlur(r*w[...,None],(0,0),1.1)/np.maximum(cv2.GaussianBlur(w,(0,0),1.1),1e-3)[...,None]; print('접힌 골 기울기 std %.3f'%r[m].std())
    G=np.clip(sl+r,-1.35,1.35); G[m]*=(1-MO.dark(P,T['L']==HEAD))[:,None]; G=pad(G,m); np.save(O+'../w/slope.npy',G.astype(np.float32)); print('%.1fs'%(time.time()-t0))
    # 그늘: 네 칸에 하나만 쏘고 번지게
    sub=np.zeros((S,S),bool); sub[::2,::2]=True; k=sub[m]; A=ao(P[k].astype(np.float64),Nh[k].astype(np.float64)); a2=np.zeros((S//2,S//2),np.float32); w2=np.zeros_like(a2); a2[m[::2,::2]]=A; w2[m[::2,::2]]=1; a2=cv2.GaussianBlur(a2,(0,0),1.2)/np.maximum(cv2.GaussianBlur(w2,(0,0),1.2),1e-3); a2=pad(a2,w2>0); AO=cv2.resize(a2,(S,S),interpolation=cv2.INTER_LINEAR); print('그늘 가운데 %.2f 5%% %.2f'%(np.median(A),np.percentile(A,5)),'%.1fs'%(time.time()-t0))
    # 색: 결의 그늘은 덜어내고(법선이 다시 만든다) 너무 밝은 얼룩은 눌러 준다
    y=(H@np.array([.114,.587,.299],np.float32))[...,None]; H2_=H-y*.20; base=D['base'].astype(np.float32); X=C+H2_; ly=X@np.array([.114,.587,.299],np.float32); lb=float(base@np.array([.114,.587,.299])); d=ly-lb; nd=np.where(d>0,1.05*np.tanh(d*.80/1.05),np.where(d<0,3.2*np.tanh(d/3.2),0)); ch=X-ly[...,None]; cb=(base-lb)[None,None]; q=np.clip((-d-.5)/1.4,0,1)[...,None]*.85; X=(ly+nd-d)[...,None]+ch*(1-q)+cb*q
    # 깊은 골의 색에 이미 든 그늘은 AO와 겹치지 않게 조금 되돌린다
    im=(np.clip(np.exp(X),0,1)**(1/2.2)*255); im=pad(im,m); cv2.imwrite(O+'../w/col1.png',im.clip(0,255).astype(np.uint8)); np.save(O+'../w/ao.npy',pad(AO,m).astype(np.float32))
    n=1/np.sqrt(1+(G**2).sum(2)); q=np.dstack([pad(AO,m)*255,(G[...,1]*n*.5+.5)*255,(G[...,0]*n*.5+.5)*255]); cv2.imwrite(O+'../w/nrm1.png',q.clip(0,255).round().astype(np.uint8)); print('저장 %.1fs'%(time.time()-t0))
if __name__=='__main__': main()
