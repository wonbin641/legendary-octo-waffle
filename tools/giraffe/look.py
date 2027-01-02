"""만든 덩어리를 사진과 나란히 그려 본다: python look.py [이름] [쪽: body tops head legs three]"""
from place import *
import numpy as np, cv2, sys, rast
def cam(P,view):
    """사진 다섯 장의 어림 카메라: 픽셀과 깊이"""
    x,y,z=np.asarray(P,float).T
    if view=='side': return np.c_[np.stack(uv(z,y,x),1),-x]
    if view in('front','rear'): q=FRONT if view=='front' else REAR; s=1 if view=='front' else -1; d=q['Z']-s*z; return np.c_[750+s*q['f']*x/d,q['v']-q['f']*(y-q['Y'])/d,d]
    if view=='above': q=ABOVE; d=q['Y']-y; return np.c_[750-q['f']*x/d,1000-q['f']*(z-q['z'])/d,d]
    q=BELOW; d=q['Y']+y; return np.c_[750+q['f']*x/d,q['v']-q['f']*(z-q['z'])/d,d]
SUN=dict(side=(.6,.75,.4),front=(.35,.7,.75),rear=(-.35,.7,-.75),above=(.3,.9,.4),below=(.3,-.9,.4))
def pane(V,F,N,view,crop,s,mix=.0,line=True):
    im=cv2.imread(U+view+'.png'); x0,y0,x1,y1=crop; P=cam(V,view); P[:,:2]=(P[:,:2]-[x0,y0])*s; w,h=int((x1-x0)*s),int((y1-y0)*s); im=cv2.resize(im[y0:y1,x0:x1],(w,h),interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC); tid,zb,bc=rast.raster(P,F,w,h); m=tid>=0; f=F[tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; q=(N[f]*b[...,None]).sum(1); q/=np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-9); l=np.array(SUN[view],float); l/=np.linalg.norm(l)
    g=im.astype(np.float32)*mix+np.array([196,206,214],np.float32)*(1-mix); k=np.clip(q@l,0,1)*.72+.40*(.55+.45*q[:,1]); g[m]=(205*k)[:,None]; o=im.copy(); e=m^cv2.erode(m.astype(np.uint8),np.ones((3,3),np.uint8)).astype(bool)
    if line: o[e]=(0,0,255)
    return o.astype(np.uint8),g.clip(0,255).astype(np.uint8)
H_=lambda *a: np.hstack(a)
def fit(rows):
    w=max(r.shape[1] for r in rows); return np.vstack([cv2.copyMakeBorder(r,0,0,0,w-r.shape[1],cv2.BORDER_CONSTANT) for r in rows])
def same(*a): h=max(i.shape[0] for i in a); return np.hstack([cv2.copyMakeBorder(i,0,h-i.shape[0],0,0,cv2.BORDER_CONSTANT) for i in a])
if __name__=='__main__':
    n=sys.argv[1] if len(sys.argv)>1 else 'draft'; what=sys.argv[2] if len(sys.argv)>2 else 'body'; d=np.load(W+n+'.npz'); V,F=d['V'],d['F']; N=rast.normals(V,F); p=lambda *a,**k: pane(V,F,N,*a,**k); v=lambda eye,tg,fov,w,h,sun=(.6,.8,.4): rast.view3(V,F,eye,tgt=tg,fov=fov,w=w,h=h,N=N,sun=sun)
    if what=='body': a,b=p('side',(60,90,1420,1940),.5); c,e=p('front',(520,90,980,1940),.5); f,g=p('rear',(520,90,980,1940),.5); cv2.imwrite(O+n+'_body.jpg',same(a,b,c,e,f,g),[1,88])
    if what=='tops': a,b=p('above',(500,90,1000,1940),.5); c,e=p('below',(500,60,1000,1940),.5); cv2.imwrite(O+n+'_tops.jpg',same(a,b,c,e),[1,88])
    if what=='head': a,b=p('side',(90,100,450,440),2.0); c,e=p('front',(580,100,920,440),2.0); f,g=p('above',(580,100,920,440),2.0); q,r=p('below',(580,70,920,410),2.0); cv2.imwrite(O+n+'_head.jpg',fit([H_(a,b),H_(c,e)]),[1,90]); cv2.imwrite(O+n+'_head2.jpg',fit([H_(f,g),H_(q,r)]),[1,90])
    if what=='legs': a,b=p('side',(600,1100,1400,1930),.9); c,e=p('front',(560,1100,940,1930),.9); f,g=p('rear',(560,1100,940,1930),.9); cv2.imwrite(O+n+'_legs.jpg',fit([H_(a,b),H_(c,e,f,g)]),[1,88])
    if what=='face': cv2.imwrite(O+n+'_face.jpg',np.vstack([H_(v((1.9,4.9,4.4),(.06,4.50,1.84),17,900,760,(.7,.8,.5)),v((.35,4.6,5.3),(.0,4.50,1.84),15,900,760,(.5,.8,.6))),H_(v((3.6,4.7,1.5),(.1,4.50,1.84),17,900,760,(.7,.8,.3)),v((1.6,4.9,-1.3),(.1,4.55,1.70),17,900,760,(.6,.8,-.5)))]),[1,90])
    if what=='feet': cv2.imwrite(O+n+'_feet.jpg',np.vstack([H_(v((1.5,.75,2.2),(.25,.14,.62),13,600,520,(.5,.8,.6)),v((2.2,.5,.9),(.25,.14,.62),13,600,520,(.7,.8,.3)),v((.9,.6,-.9),(.25,.14,.60),16,600,520,(.6,.8,-.5))),H_(v((1.5,.75,.8),(.32,.14,-.80),13,600,520,(.5,.8,.6)),v((2.2,.5,-.6),(.32,.14,-.80),13,600,520,(.7,.8,.3)),v((.9,.6,-2.5),(.32,.14,-.80),16,600,520,(.6,.8,-.5)))]),[1,90])
    if what=='knees': cv2.imwrite(O+n+'_knees.jpg',np.vstack([H_(v((1.8,1.5,2.6),(.23,1.15,.58),17,600,620,(.5,.8,.6)),v((2.8,1.3,.9),(.23,1.15,.58),15,600,620,(.7,.8,.3)),v((1.2,1.3,-1.4),(.23,1.15,.58),17,600,620,(.6,.8,-.5))),H_(v((1.8,1.5,1.3),(.3,1.15,-.78),17,600,620,(.5,.8,.6)),v((2.8,1.3,-.5),(.3,1.15,-.78),15,600,620,(.7,.8,.3)),v((1.2,1.3,-2.8),(.3,1.15,-.78),17,600,620,(.6,.8,-.5)))]),[1,90])
    if what=='three': cv2.imwrite(O+n+'_three.jpg',np.vstack([H_(v((11,4.2,10),(0,2.5,.5),19,760,900),v((10,3.6,-11),(0,2.5,.3),19,760,900,(.6,.8,-.3))),H_(v((3.2,5.3,6.2),(.05,4.45,1.8),10.5,760,640,(.7,.8,.5)),v((-2.5,3.9,7.0),(0,4.45,1.85),9.5,760,640,(-.3,.8,.7)))]),[1,88])
