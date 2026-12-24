"""사진과 똑같은 투영으로 몸과 털을 그려 사진 옆에 놓는다: python facecmp.py <front|side> <x0> <y0> <x1> <y1> <배율> [자세] [단계]"""
from place import W, O, U
import numpy as np, cv2, sys, rast, seen as SE, views as VW, hairshot as HS
def draw(view,box,k,ps=None,lv=0,ss=2,cut=.42):
    B=SE.load(lv); Bv,Bn=SE.posed(B,ps); H=HS.load(lv); Hv,Hn=HS.pose(H,ps); x0,y0,x1,y1=box; w,h=int((x1-x0)*k)*ss,int((y1-y0)*k)*ss
    def P(V): q,d=VW.proj(V.astype(float),view); return np.c_[(q[:,0]-x0)*k*ss,(q[:,1]-y0)*k*ss,d+10].astype(np.float64)
    tid=np.full((h,w),-1,np.int32); zb=np.full((h,w),1e9,np.float32); bc=np.zeros((h,w,2),np.float32); im=np.full((h,w,3),.80,np.float32); up=np.array([.25,.85,.48]) if view=='front' else np.array([.62,.75,.25]); l=up/np.linalg.norm(up)
    rast._r(P(Bv),B['F'].astype(np.int32),w,h,tid,zb,bc); m=tid>=0; f=tid[m]; b=np.c_[bc[m],1-bc[m].sum(1)]; n=(Bn[B['F'][f]]*b[...,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=(B['uv'][f]*b[...,None]).sum(1); S=B['im'].shape[0]; c=rast.samp(B['im'],np.c_[t[:,0]*S-.5,(1-t[:,1])*S-.5]); im[m]=c*(np.clip(n@l,0,1)*.85+.50*(1+.45*n[:,1]))[:,None]
    tid[:]=-1; HS._cut(P(Hv),H['F'].astype(np.int32),H['S'],H['A'],cut,w,h,tid,zb,bc); m=tid>=0; f=H['F'][tid[m]]; b=np.c_[bc[m],1-bc[m].sum(1)]; g=lambda q:(q[f]*b[...,None]).sum(1); n=g(Hn); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); t=g(H['U']); q=g(H['M']); s=g(H['S']); h_,w_=H['im'].shape[:2]; c=rast.samp(H['im'],np.c_[t[:,0]*w_-.5,(1-t[:,1])*h_-.5]); ah,aw=H['A'].shape; L=np.where(s[:,0]>=0,H['L'][np.clip(((1-s[:,1])*ah).astype(int),0,ah-1),np.clip((s[:,0]*aw).astype(int),0,aw-1)],.35)
    c=c*(.62+.76*L)[:,None]*(.70+.60*q[:,0])[:,None]*(.45+.55*np.clip(q[:,1]*2.2,0,1))[:,None]; im[m]=c*(np.clip(n@l*.80+.20,0,1)*.85+.50*(1+.45*n[:,1]))[:,None]
    return (cv2.resize(im,(w//ss,h//ss),interpolation=cv2.INTER_AREA).clip(0,1)**(1/2.2)*255).astype(np.uint8)
if __name__=='__main__':
    v=sys.argv[1]; box=[float(a) for a in sys.argv[2:6]]; k=float(sys.argv[6]); ps=sys.argv[7] if len(sys.argv)>7 and sys.argv[7]!='-' else None; lv=int(sys.argv[8]) if len(sys.argv)>8 else 0
    r=draw(v,box,k,ps,lv); p=cv2.imread(U+VW.FILE[v]); x0,y0,x1,y1=map(int,box); q=cv2.resize(p[y0:y1,x0:x1],(r.shape[1],r.shape[0]),interpolation=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC); cv2.imwrite(O+'cmp_%s.jpg'%v,np.hstack([q,r]),[1,92])
