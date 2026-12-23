"""만든 덩어리를 여러 쪽에서 그려 본다: python look.py [이름]"""
from place import W, O
import numpy as np, cv2, sys, rast
def balls(V,F,eye,n=20,m=36):
    c,r=eye[:3],eye[3]; th=np.linspace(0,np.pi,n); ph=np.linspace(0,2*np.pi,m,endpoint=False); P=np.array([[np.cos(a),np.sin(a)*np.cos(b),np.sin(a)*np.sin(b)] for a in th for b in ph])*r; f=np.array([t for i in range(n-1) for j in range(m) for t in ((i*m+j,(i+1)*m+j,(i+1)*m+(j+1)%m),(i*m+j,(i+1)*m+(j+1)%m,i*m+(j+1)%m))]); o=[V]; g=[F]; k=len(V)
    for s in (1,-1): o.append((P+c)*[s,1,1]); g.append((f if s>0 else f[:,::-1])+k); k+=len(P)
    return np.concatenate(o),np.concatenate(g),len(V)
if __name__=='__main__':
    n=sys.argv[1] if len(sys.argv)>1 else 'draft'; d=np.load(W+n+'.npz'); V,F,k=balls(d['V'],d['F'],d['eye']); N=rast.normals(V,F); col=np.full((len(V),3),205.0); col[k:]=(60,50,46)
    v=lambda eye,tg,fov,w,h,sun=(.6,.8,.4): rast.view3(V,F,eye,tgt=tg,fov=fov,w=w,h=h,N=N,col=col,sun=sun)
    from concurrent.futures import ThreadPoolExecutor
    a=v((14,1.05,.2),(0,.96,.2),8.6,1150,800); b=v((0,1.0,14),(0,.97,.2),8.6,420,800,(.5,.8,.7)); c=v((0,1.1,-14),(0,.97,.2),8.6,420,800,(.5,.8,-.7)); e=v((0,14,.2001),(0,0,.2),8.6,1150,420,(.5,1,.2)) if False else None
    cv2.imwrite(O+n+'_1.jpg',np.hstack([a,b,c]),[1,90]); p=v((4.2,1.9,4.2),(0,.92,.2),25,1000,800); q=v((3.6,1.7,-4.4),(0,.92,0),25,1000,800,(.6,.8,-.3)); cv2.imwrite(O+n+'_2.jpg',np.hstack([p,q]),[1,90])
    p=rast.view3(V,F,(.01,15,.2),tgt=(0,0,.2),fov=9.5,w=1000,h=1000,N=N,col=col,sun=(.5,1,.3)); q=v((2.6,.75,-2.2),(0,.42,-.6),26,700,1000,(.7,.6,-.5)); r=v((2.4,.65,2.0),(0,.42,.6),26,700,1000,(.7,.6,.5)); cv2.imwrite(O+n+'_4.jpg',np.hstack([np.rot90(p)[200:800],np.zeros((600,4,3),np.uint8),cv2.resize(q,(420,600)),cv2.resize(r,(420,600))]),[1,90])
    p=v((2.1,1.55,2.4),(0,1.49,1.30),24,900,900); q=v((3.4,1.5,1.36),(0,1.50,1.30),16,900,900); cv2.imwrite(O+n+'_3.jpg',np.hstack([p,q]),[1,90])
