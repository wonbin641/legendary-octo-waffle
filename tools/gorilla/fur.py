"""털이 어디에 얼마나 긴지, 어디가 맨살인지. 얼굴과 가슴의 테두리는 앞 사진에서 그은 선(동물의 왼쪽 반), 손발은 뼈의 몫으로.
   python fur.py 는 길이를 색으로 그려 본다."""
from place import W, O
import numpy as np, cv2, sys, bones as BN, body as B
from look import cam
IX=BN.IX; ss=B.ss
FACE=[(750,466),(790,467),(820,471),(845,480),(858,500),(861,530),(853,560),(839,580),(830,602),(819,625),(823,650),(834,680),(840,702),(837,716),(815,722),(790,724),(750,725)]      # 맨얼굴
CHEST=[(750,842),(790,818),(830,806),(880,822),(935,842),(985,868),(990,890),(972,930),(945,965),(915,992),(880,1012),(840,1025),(790,1024),(750,1012)]      # 맨가슴
MID=[(750,1012),(790,1024),(840,1025),(880,1012),(915,992),(945,1000),(940,1050),(915,1085),(860,1098),(800,1100),(750,1096)]      # 가슴 밑의 주름진 맨살
_D={}
def _dist(name,pts):
    """사진 픽셀마다 테두리까지의 거리(안쪽이 +, 픽셀)"""
    if name not in _D: m=np.zeros((2000,1500),np.uint8); q=np.array(pts,np.int32); cv2.fillPoly(m,[q],1); q2=q.copy(); q2[:,0]=1500-q2[:,0]; cv2.fillPoly(m,[q2],1); _D[name]=cv2.distanceTransform(m,cv2.DIST_L2,5)-cv2.distanceTransform(1-m,cv2.DIST_L2,5)
    return _D[name]
def inside(P,name,pts):
    q=cam(np.c_[np.abs(P[:,0]),P[:,1:]],'front')[:,:2]; d=_dist(name,pts); x=np.clip(np.round(q[:,0]).astype(int),0,1499); y=np.clip(np.round(q[:,1]).astype(int),0,1999); return d[y,x]/960.0      # (m쯤)
def parts_of(Wt):
    S=lambda *q: Wt[:,[IX[k] for k in q]].sum(1)
    return dict(head=S('head','jaw','lip_l','lidu_l','lidl_l','brow_l','lipu','lipd'),neck=S('neck1','neck2'),arm=S('sho_l','hum_l','elb_l','fore_l','wri_l','hand_l'),up=S('hum_l','sho_l'),fore=S('elb_l','fore_l'),hand=S('wri_l','hand_l'),fing=S('f1a_l','f1b_l','f2a_l','f2b_l','f3a_l','f3b_l','f4a_l','f4b_l','t1_l','t2_l'),thigh=S('hip_l','thigh_l'),shank=S('kne_l','shank_l'),foot=S('ank_l','foot_l'),toes=S('toes_l','hall_l'),scap=S('scap_l'))
def bare(P,N,Wt,palm=None):
    """맨살(1)인지 털(0)인지. palm: 손바닥·발바닥으로 펼친 자리(없으면 법선으로)"""
    p=parts_of(Wt); x,y,z=np.abs(P[:,0]),P[:,1],P[:,2]; hd=np.clip(p['head'],0,1); f=ss(inside(P,'face',FACE),-.008,.006)*(hd>.4)*ss(z,.91,.965); e=(P-np.array(B.EAR['c'])*[1,1,1]); e[:,0]=x-B.EAR['c'][0]; q=e@B.EARM; er=1-ss(np.sqrt((q[:,0]/.036)**2+(q[:,1]/.047)**2+(np.minimum(q[:,2]+.004,0)/.012)**2),.92,1.12)
    c=ss(inside(P,'chest',CHEST),-.020,.012)*(N[:,2]>.05)*(z>.35)*(hd<.5)*(1-np.clip(p['arm'],0,1)); c=np.maximum(c,.75*ss(inside(P,'mid',MID),-.020,.012)*(N[:,2]>-.1)*(z>.3)*(hd<.5)*(1-np.clip(p['arm'],0,1)))
    pal=ss(-N[:,2],.30,.70) if palm is None else palm; hn=np.clip(p['hand']+p['fing'],0,1); h=np.maximum(hn*ss(-y,-.150,-.098),hn*pal*ss(-y,-.290,-.235)); ft=np.clip(p['foot']+p['toes'],0,1); so=ss(-N[:,1],.05,.45); d=P-np.array([B.HEEL[0],0,B.HEEL[1]]); t=d[:,0]*np.where(P[:,0]<0,-1,1)*B.FD[0]+d[:,2]*B.FD[1]; g=ft*np.maximum.reduce([so,ss(t,.165,.245),(1-ss(y,.035,.085))*ss(-t,-.05,.02)]); return np.clip(np.maximum.reduce([f,er,c,h,g]),0,1)
def length(P,N,Wt):
    """긴 털의 길이(m): 살갗의 짧은 털 위로 나온 만큼"""
    p={k:np.clip(v,0,1) for k,v in parts_of(Wt).items()}; x,y,z=np.abs(P[:,0]),P[:,1],P[:,2]; up,dn=np.clip(N[:,1],0,1),np.clip(-N[:,1],0,1); back=ss(N[:,1],.10,.60)
    L=np.full(len(P),.028)                                                     # 옆구리
    L=L+(.017-L)*back*(1-ss(z,.16,.34)); L=L+(.010-L)*ss(N[:,1],-.15,.45)*ss(z,-.25,-.16)*(1-ss(z,.0,.10)); L=L+(.026-L)*ss(-z,.22,.30)*(1-ss(dn,.2,.6))      # 은빛 등은 짧고, 허리는 거의 맨살, 엉덩이
    L=L+(.036-L)*ss(z,.22,.44)*ss(N[:,1],-.2,.3); L=L+(.040-L)*ss(dn,.25,.70)*(1-ss(z,.46,.60)); L=L+(.060-L)*ss(dn,.30,.70)*ss(-z,-.02,.14)*(1-ss(-z,.40,.50)); L=L+(.044-L)*ss(-y,-.76,-.70)*ss(z,.30,.42)*(1-ss(x,.20,.28)); L=L+(.066-L)*(1-ss(x,.035,.120))*ss(dn,.25,.60)*ss(z,.06,.16)*(1-ss(z,.30,.46))      # 어깨 사이, 배, 배 끝의 술
    L=L+(.060-L)*np.clip(p['up']+p['scap']*.5*ss(x,.20,.30),0,1)*(1-.45*ss(y,1.20,1.30)); L=L+(.094-L)*p['fore']*(.74+.26*ss(-N[:,2],-.3,.5)); L=L+(.034-L)*p['hand']      # 위팔, 아래팔, 손등
    L=L+(.040-L)*p['thigh']*(1-.25*ss(N[:,2],.2,.7)); L=L+(.040-L)*p['shank']; L=L+(.014-L)*np.clip(p['foot']+p['toes'],0,1)
    hd=p['head']; cr=ss(y,1.43,1.56); H=.022+.013*cr; H=H+(.032-H)*ss(-y,-1.19,-1.08); H=H+(.036-H)*ss(-z,-.80,-.66)*ss(y,1.25,1.40); L=L+(.040-L)*np.clip(p['neck'],0,1); L=L+(H-L)*hd
    d=-inside(P,'face',FACE); L=np.where((hd>.4)&(z>.86),L*(.30+.70*ss(d,.004,.050)),L); return L*(1-ss(bare(P,N,Wt),.15,.70))
def points(V,N,Wt,lab):
    """게임 메시의 점마다: 털(1)·맨살(0), 맨살의 번들거림, 입 속의 깊이"""
    from unfold import MO,EO,EI,HAP,FOB
    palm=np.isin(lab,(HAP,)).astype(float); b=bare(V,N,Wt,palm); hd=parts_of(Wt)['head']; m=lab==MO; b=np.where(m,1,b); x,y,z=np.abs(V[:,0]),V[:,1],V[:,2]; f=(hd>.4)&(z>.95); nose=np.exp(-(((x-.02)/.042)**2+((y-1.232)/.034)**2+((z-1.10)/.05)**2)); lip=(1-ss(np.abs(y-B.lipy(x,z)),.004,.013))*f*(z>B.ZC-.01); L,_,_=B.eye_ang(np.c_[x,y,z]); lid=1-ss(L,B.EYE['r']+.002,B.EYE['r']+.012); w=np.where(f,.42,.26); w=np.maximum.reduce([w,.80*nose*f,.75*lip,.70*lid*f]); w=np.where(m,1.0,w)
    k=np.zeros(len(V)); k[m]=.25+.75*ss(-z[m],-1.10,-.99); return 1-b,w*b,k
if __name__=='__main__':
    import seen, rast; d=np.load(W+'mid.npz'); V,F,Wt=d['V'].astype(float),d['F'],d['W'].astype(float); N=rast.normals(V,F); L=length(V,N,Wt); b=bare(V,N,Wt); print('길이 cm: 최대 %.1f 가운데 %.1f'%(L.max()*100,np.median(L)*100)); n=len(V); R=np.array([-1,1,1.0]); G=(np.r_[V,V*R],np.r_[F,F[:,::-1]+n],np.r_[N,N*R]); q=np.clip(L/.095,0,1); C=cv2.applyColorMap((q*255).astype(np.uint8)[:,None],cv2.COLORMAP_TURBO)[:,0].astype(np.float32)/255; C=np.where((b>.5)[:,None],np.array([.75,.75,.9]),C)**2.2; C=np.r_[C,C]
    def shot(at,yaw,pitch,m,w,h):
        r,u,f=seen.frame(yaw,pitch); q=G[0]-np.asarray(at,float); de=9-q@f; k=h/m*9/de; P=np.c_[w/2+q@r*k,h/2-q@u*k,de]; tid,_,bc=rast.raster(P,G[1],w,h); M=tid>=0; t=tid[M]; a=np.c_[bc[M],1-bc[M].sum(1)]; o=np.full((h,w,3),.8,np.float32); nn=(G[2][G[1][t]]*a[...,None]).sum(1); o[M]=(C[G[1][t]]*a[...,None]).sum(1)*(.55+.45*np.clip(nn@(f*.6+np.array([0,.6,0])),0,1))[:,None]; return (o.clip(0,1)**(1/2.2)*255).astype(np.uint8)
    c=(0,.82,.10); cv2.imwrite(O+'fur.jpg',np.hstack([shot(c,90,5,2.1,760,620),shot(c,20,0,2.1,560,620),shot(c,160,25,2.1,600,620),shot((0,1.32,.95),30,0,.7,560,620)]),[1,90])
