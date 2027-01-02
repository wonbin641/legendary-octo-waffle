"""만든 덩어리를 사진과 나란히 그려 본다: python look.py [이름] [쪽: body over head hands feet]"""
from place import W, O, U, uv, K
import numpy as np, cv2, sys, rast
def cam(P,view):
    """사진 다섯 장의 어림 카메라: 픽셀과 깊이"""
    x,y,z=P.T
    if view=='side': return np.c_[np.stack(uv(z,y,x),1),-x]
    if view in('front','rear'):
        f,Z,Y,a=dict(front=(6045,7.13,.50,np.radians(-3.3)),rear=(6540,6.7,.788,0.0))[view]; d=Z-z if view=='front' else Z+z; h=y-Y; X=x if view=='front' else -x; c,s=np.cos(a),np.sin(a); dd=d*c-h*s; hh=h*c+d*s; return np.c_[750+f*X/dd,1000-f*hh/dd,dd]
    s={'above':1263/1.75,'below':1300/1.75}[view]; d=(6-y+1.15) if view=='above' else (6+y-.6); k=6/d*s
    return np.stack([(953 if view=='above' else 960)-(z-.275)*k,568+(x if view=='above' else -x)*k,d],1)
if __name__=='__main__':
    n=sys.argv[1] if len(sys.argv)>1 else 'draft'; what=sys.argv[2] if len(sys.argv)>2 else 'body'; d=np.load(W+n+'.npz'); V,F=d['V'],d['F']; N=rast.normals(V,F); SUN=dict(side=(.6,.75,.4),front=(.35,.7,.75),rear=(-.35,.7,-.75),above=(.3,.9,.4),below=(.3,-.9,.4))
    def pane(view,crop,s,mix=.0,edge=True):
        im=cv2.imread(U+view+'.png'); x0,y0,x1,y1=crop; P=cam(V,view); P[:,:2]=(P[:,:2]-[x0,y0])*s; w,h=int((x1-x0)*s),int((y1-y0)*s); im=cv2.resize(im[max(y0,0):y1,max(x0,0):x1],(w,h),interpolation=cv2.INTER_AREA); tid,zb,bc=rast.raster(P,F,w,h); m=tid>=0; f=F[tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; q=(N[f]*b[...,None]).sum(1); q/=np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-9); l=np.array(SUN[view]); l=l/np.linalg.norm(l); k=np.clip(q@l,0,1)*190+45; g=np.full((h,w,3),235,np.float32); g[m]=k[:,None]; o=im.astype(np.float32)
        e=(m^cv2.erode(m.astype(np.uint8),np.ones((3,3),np.uint8)).astype(bool)); o[e]=(0,0,255); return o.astype(np.uint8),g.astype(np.uint8)
    H=lambda *a: np.hstack(a)
    if what=='body':
        a,b=pane('side',(440,40,1660,1100),.62); c,e=pane('front',(90,200,1410,1880),.39); p,q=pane('rear',(130,190,1370,1870),.39); w=a.shape[1]; r1=H(a,b); r2=H(c,e,p,q); r2=cv2.resize(r2,(r1.shape[1],int(r2.shape[0]*r1.shape[1]/r2.shape[1])),interpolation=cv2.INTER_AREA); cv2.imwrite(O+n+'_body.jpg',np.vstack([r1,r2]),[1,88])
    if what=='face': a,b=pane('front',(540,170,960,850),1.75); c,e=pane('side',(462,60,882,460),1.8); q=lambda i,t: cv2.copyMakeBorder(i,0,t-i.shape[0],0,0,cv2.BORDER_CONSTANT); t=max(a.shape[0],c.shape[0]); cv2.imwrite(O+n+'_face.jpg',H(q(a,t),q(b,t),q(c,t),q(e,t)),[1,90])
    if what=='tops':
        a,b=pane('above',(300,60,1690,1070),.52); c,e=pane('below',(170,40,1800,1090),.52); w=max(a.shape[1],c.shape[1]); pad=lambda i:cv2.copyMakeBorder(i,0,0,0,w-i.shape[1],cv2.BORDER_CONSTANT); cv2.imwrite(O+n+'_tops.jpg',np.vstack([H(pad(a),pad(b)),H(pad(c),pad(e))]),[1,88])
    v=lambda eye,tg,fov,w,h,sun=(.6,.8,.4): rast.view3(V,F,eye,tgt=tg,fov=fov,w=w,h=h,N=N,sun=sun)
    if what=='three': cv2.imwrite(O+n+'_three.jpg',np.vstack([H(v((4.0,1.9,4.2),(0,.78,.25),24,900,640),v((3.6,1.7,-3.8),(0,.75,.25),24,900,640,(.6,.8,-.3))),H(v((-1.8,.7,5.0),(0,.85,.4),22,900,640,(-.2,.8,.7)),v((5.4,.5,1.0),(0,.75,.25),20,900,640))]),[1,88])
    if what=='head': cv2.imwrite(O+n+'_head.jpg',np.vstack([H(v((0,1.36,6.5),(0,1.36,.9),7.4,760,760,(.45,.8,.7)),v((6.5,1.36,.95),(0,1.36,.90),7.4,760,760)),H(v((2.8,1.8,4.6),(0,1.34,.9),9.0,760,760),v((2.2,.7,4.6),(0,1.28,.95),9.0,760,760))]),[1,88])
    if what=='hands': cv2.imwrite(O+n+'_hands.jpg',np.vstack([H(v((.45,.45,3.6),(.47,.13,.9),7.5,640,640,(.4,.7,.7)),v((2.8,.4,.6),(.47,.13,.9),7.5,640,640)),H(v((.5,.25,-1.9),(.47,.13,.9),7.5,640,640,(.4,.7,-.7)),v((.6,-2.4,1.6),(.47,.08,.9),7.5,640,640,(.3,-.8,.4)))]),[1,88])
    if what=='feet': cv2.imwrite(O+n+'_feet.jpg',np.vstack([H(v((.9,.9,2.6),(.30,.06,-.40),8.5,640,640,(.4,.7,.7)),v((3.0,.5,-.4),(.30,.08,-.42),9,640,640)),H(v((.3,.5,-3.4),(.30,.08,-.45),9.5,640,640,(.4,.7,-.7)),v((.35,-2.6,-.5),(.30,.03,-.42),10,640,640,(.3,-.8,.4)))]),[1,88])
