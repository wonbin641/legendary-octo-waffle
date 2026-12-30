"""몸과 긴 털을 함께 그려 본다(털은 무늬로 오려 낸다): python hairshot.py [body|face|arm|pose|photo]... [--lv=0]"""
from place import W, O, U
import numpy as np, numba as nb, cv2, sys, rast, pose as PO
@nb.njit(cache=True,fastmath=True)
def cutout(P,F,S,A,cutv,Wd,Hg,tid,zb,bc):
    """세모꼴마다: 무늬가 성긴 곳은 건너뛴다"""
    ah,aw=A.shape
    for f in range(F.shape[0]):
        a,b,c=F[f,0],F[f,1],F[f,2]; ax,ay,az=P[a,0],P[a,1],P[a,2]; bx,by,bz=P[b,0],P[b,1],P[b,2]; cx,cy,cz=P[c,0],P[c,1],P[c,2]
        if az<.05 or bz<.05 or cz<.05: continue
        ar=(bx-ax)*(cy-ay)-(by-ay)*(cx-ax)
        if ar==0.0 or not (ar==ar): continue
        x0=int(max(0,np.floor(min(ax,bx,cx)))); x1=int(min(Wd-1,np.ceil(max(ax,bx,cx)))); y0=int(max(0,np.floor(min(ay,by,cy)))); y1=int(min(Hg-1,np.ceil(max(ay,by,cy))))
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                w0=((bx-x)*(cy-y)-(by-y)*(cx-x))/ar; w1=((cx-x)*(ay-y)-(cy-y)*(ax-x))/ar; w2=1.0-w0-w1
                if w0<-1e-6 or w1<-1e-6 or w2<-1e-6: continue
                z=w0*az+w1*bz+w2*cz
                if z>=zb[y,x]: continue
                u=w0*S[a,0]+w1*S[b,0]+w2*S[c,0]; v=1-(w0*S[a,1]+w1*S[b,1]+w2*S[c,1]); i=int(min(max(u*aw,0),aw-1)); j=int(min(max(v*ah,0),ah-1))
                if A[j,i]<cutv: continue
                zb[y,x]=z; tid[y,x]=f; bc[y,x,0]=w0; bc[y,x,1]=w1
def lin(p): return (cv2.imread(p).astype(np.float32)/255)**2.2
def load(lv=0):
    d=np.load(W+'final.npz'); B={k:d['%s%d'%(k,lv)] for k in('V','N','U','W','M','F')}; B['im']=lin(W+'coat.png'); h=np.load(W+'hair.npz'); H={k:h['%s%d'%(k,lv)] for k in('V','N','U','S','W','M','F')}; H['im']=B['im']; s=cv2.imread(W+'strands.png').astype(np.float32)/255; H['A'],H['L']=s[...,2].copy(),s[...,1].copy(); return B,H
def posed(M,ps):
    if not ps: return M['V'].astype(float),M['N'].astype(float)
    G,T=PO.world(PO.POSES[ps] if isinstance(ps,str) else ps); V=PO.skin(M['V'].astype(float),M['W'],G,T); N=np.einsum('nb,bij,nj->ni',M['W'],G,M['N']); return V,N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
def shot(B,Bv,Bn,H,Hv,Hn,eye,tgt,fov,w,h,sun=(.35,.9,.5),ss=2,amb=.55,cut=.40,hair=True,bg=.62,P=None):
    B_,A_=h*ss,w*ss; tid=np.full((B_,A_),-1,np.int32); zb=np.full((B_,A_),1e9,np.float32); bc=np.zeros((B_,A_,2),np.float32); l=np.array(sun,float); l/=np.linalg.norm(l); im=np.empty((B_,A_,3),np.float32); im[:]=bg; look=(lambda V: rast.look(V,eye,tgt,fov,A_,B_)[0]) if P is None else (lambda V: P(V)*[ss,ss,1])
    rast._r(look(Bv),B['F'].astype(np.int32),A_,B_,tid,zb,bc); m=tid>=0; f=B['F'][tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; g=lambda k: (k[f]*b[...,None]).sum(1); n=g(Bn); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=g(B['U']); S=B['im'].shape[0]; c=rast.samp(B['im'],np.c_[t[:,0]*S-.5,(1-t[:,1])*S-.5]); im[m]=c*(np.clip(n@l,0,1)*1.35+amb*(1+.5*n[:,1]))[:,None]
    if hair:
        tid[:]=-1; cutout(look(Hv),H['F'].astype(np.int32),H['S'].astype(np.float64),H['A'],cut,A_,B_,tid,zb,bc); m=tid>=0; f=H['F'][tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; g=lambda k: (k[f]*b[...,None]).sum(1); n=g(Hn); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=g(H['U']); q=g(H['M']); s=g(H['S']); c=rast.samp(H['im'],np.c_[t[:,0]*S-.5,(1-t[:,1])*S-.5]); ah,aw=H['A'].shape; L=H['L'][np.clip(((1-s[:,1])*ah).astype(int),0,ah-1),np.clip((s[:,0]*aw).astype(int),0,aw-1)]
        c=c*(.32+1.36*L)[:,None]*(.76+.48*q[:,0])[:,None]*np.interp(q[:,1],[0,.15,.3,.45,.6],[.72,.773,.89,1.007,1.06])[:,None]+np.array([.0045,.005,.0055])*(.3+1.4*L)[:,None]; im[m]=c*(np.clip(n@l*.85+.15,0,1)*1.35+amb*(1+.5*n[:,1]))[:,None]
    return (cv2.resize(im,(w,h),interpolation=cv2.INTER_AREA).clip(0,1)**(1/2.2)*255).astype(np.uint8)
if __name__=='__main__':
    lv=int(([a[5:] for a in sys.argv if a.startswith('--lv=')] or ['0'])[0]); what=[a for a in sys.argv[1:] if a[0]!='-'] or ['body']; B,H=load(lv); a_=lambda ps='rest': (lambda q=posed(B,ps),r=posed(H,ps): (lambda *z,**k: shot(B,*q,H,*r,*z,**k)))(); hs,vs=np.hstack,np.vstack
    if 'body' in what: a=a_(); cv2.imwrite(O+'hair_body.jpg',vs([hs([a((9,1.0,.1),(0,.82,.1),13.5,960,620),a((3.4,1.5,5.2),(0,.84,.2),17,760,620)]),hs([a((4.6,2.2,-5.0),(0,.80,.0),17,860,620,sun=(.5,.9,-.4)),a((0,.95,8.5),(0,.84,.3),13,860,620)])]),[1,92])
    if 'face' in what: a=a_(); cv2.imwrite(O+'hair_face.jpg',hs([a((0,1.35,4.6),(0,1.30,.95),11.5,760,860),a((2.7,1.45,3.6),(0,1.30,.9),12.5,760,860)]),[1,92])
    if 'arm' in what: a=a_(); cv2.imwrite(O+'hair_arm.jpg',hs([a((3.4,.7,2.6),(.44,.62,.72),16,700,1000),a((3.6,.8,-.6),(.44,.62,.72),16,700,1000)]),[1,92])
    if 'pose' in what: p=[a_(k) for k in ('beat','stretch')]; cv2.imwrite(O+'hair_pose.jpg',hs([p[0]((1.6,1.5,6.6),(0,1.15,-.2),18,760,860),p[1]((6.5,1.1,2.5),(0,.75,.1),19,980,860)]),[1,92])
    if 'photo' in what:      # 사진의 카메라 자리에서 그려 사진과 나란히
        from look import cam
        a=a_(); out=[]
        for nm,k in (('side',.62),('front',.55)): ph=cv2.imread(U+nm+'.png'); h,w=ph.shape[:2]; f=lambda V,nm=nm,k=k: cam(V,nm)*[k,k,1]; g=a(None,None,None,int(w*k),int(h*k),P=f,bg=1.0); out.append(hs([cv2.resize(ph,(g.shape[1],g.shape[0]),interpolation=cv2.INTER_AREA),g])); cv2.imwrite(O+'hair_photo_%s.jpg'%nm,out[-1],[1,92])
