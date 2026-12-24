"""만든 덩어리를 여러 쪽에서 그려 본다: python look.py [이름] [쪽: body head legs]"""
from place import W, O, U, WORK, uv, K, H
import numpy as np, cv2, sys, rast
def balls(V,F,eye,n=20,m=36):
    c,r=eye[:3],eye[3]; th=np.linspace(0,np.pi,n); ph=np.linspace(0,2*np.pi,m,endpoint=False); P=np.array([[np.cos(a),np.sin(a)*np.cos(b),np.sin(a)*np.sin(b)] for a in th for b in ph])*r; f=np.array([t for i in range(n-1) for j in range(m) for t in ((i*m+j,(i+1)*m+j,(i+1)*m+(j+1)%m),(i*m+j,(i+1)*m+(j+1)%m,i*m+(j+1)%m))]); o=[V]; g=[F]; k=len(V)
    for s in (1,-1): o.append((P+c)*[s,1,1]); g.append((f if s>0 else f[:,::-1])+k); k+=len(P)
    return np.concatenate(o),np.concatenate(g),len(V)
if __name__=='__main__':
    n=sys.argv[1] if len(sys.argv)>1 else 'draft'; what=sys.argv[2] if len(sys.argv)>2 else 'body'; d=np.load(W+n+'.npz'); V,F,k=balls(d['V'],d['F'],d['eye']); N=rast.normals(V,F); col=np.full((len(V),3),205.0); col[k:]=(60,130,190)
    v=lambda eye,tg,fov,w,h,sun=(.6,.8,.4): rast.view3(V,F,eye,tgt=tg,fov=fov,w=w,h=h,N=N,col=col,sun=sun)
    if what=='body':
        a=v((12,.95,.1),(0,.80,.1),8.4,1000,620); b=v((0,.95,12),(0,.80,.2),8.4,420,620,(.5,.8,.7)); c=v((0,1.0,-12),(0,.80,.2),8.4,420,620,(.5,.8,-.7)); p=v((4.0,1.9,4.0),(0,.75,.15),21,920,620); q=v((3.4,1.7,-4.2),(0,.75,0),21,920,620,(.6,.8,-.3)); cv2.imwrite(O+n+'_body.jpg',np.vstack([np.hstack([a,b,c]),np.hstack([p,q])]),[1,88])
    if what=='head':
        a=v((0,1.33,6),(0,1.30,1.1),7.0,760,760,(.45,.8,.7)); b=v((6,1.32,1.1),(0,1.30,1.08),7.0,760,760); p=v((2.6,1.75,4.2),(0,1.30,1.08),10,760,760); q=v((2.2,.95,4.0),(0,1.27,1.08),10,760,760); cv2.imwrite(O+n+'_head.jpg',np.vstack([np.hstack([a,b]),np.hstack([p,q])]),[1,88])
    if what=='legs':
        a=v((2.6,.75,2.6),(0,.36,.5),20,700,700); b=v((2.6,.75,-2.4),(0,.36,-.5),20,700,700,(.7,.6,-.5)); p=v((1.2,-1.6,2.2),(.05,.05,.5),14,700,500,(.3,-.8,.4)); q=v((0,.35,4.0),(0,.30,.5),14,700,500,(.4,.8,.6)); cv2.imwrite(O+n+'_legs.jpg',np.vstack([np.hstack([a,b]),np.hstack([p,q])]),[1,88])
    if what=='over':      # 옆 사진 위에 모델의 윤곽과 음영을 겹친다
        im=cv2.imread(U+'side.png'); P=np.stack(uv(V[:,2],V[:,1],V[:,0]),1); w,h=im.shape[1],im.shape[0]; tid,zb,bc=rast.raster(np.c_[P,-V[:,0]],F,w,h); m=tid>=0; f=F[tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; n=(N[f]*b[...,None]).sum(1); k=np.clip(n@np.array([.62,.62,.48]),0,1)*200+40; g=im.astype(np.float32); g[m]=g[m]*.45+k[:,None]*.55; e=m^cv2.erode(m.astype(np.uint8),np.ones((3,3),np.uint8)).astype(bool); g[e]=(0,0,255); cv2.imwrite(O+'over.jpg',g[80:1230,130:1770].astype(np.uint8),[1,88])
    if what=='front':     # 앞 사진 옆에 같은 각도로
        im=cv2.imread(U+'front.png')[230:930,430:1130]; a=np.radians(17); e=np.array([0,np.sin(a),np.cos(a)])*7; g=rast.view3(V,F,e+[0,1.262,1.15],tgt=(0,1.262,1.15),fov=2*np.degrees(np.arctan(.350/1.16/7)),w=700,h=700,N=N,col=col,sun=(.35,.8,.75)); cv2.imwrite(O+'front.jpg',np.hstack([im,g]),[1,90])
    if what=='three':     # 동영상의 비스듬한 얼굴(4.6초) 옆에 같은 각도로
        im=cv2.resize(cv2.imread(WORK+'/film/f_4.6.png')[240:460,570:790],(700,700),interpolation=cv2.INTER_CUBIC); a,b=np.radians(52),np.radians(-14); e=np.array([-np.sin(a)*np.cos(b),np.sin(b),np.cos(a)*np.cos(b)])*6; t=np.array([0,1.28,1.02]); g=rast.view3(V,F,t+e,tgt=t,fov=6.6,w=700,h=700,N=N,col=col,sun=(-.2,.9,.5)); cv2.imwrite(O+'three.jpg',np.hstack([im,g]),[1,90])
