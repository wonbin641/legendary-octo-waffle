"""뼈대: 이름, 부모, 쉬는 자세의 관절 자리(x 왼쪽, y 위, z 앞). 왼쪽 것만 적고 오른쪽은 거울."""
import numpy as np
C=[ # 가운데
 ('pelvis',None,(0,1.12,-.86)),('loin','pelvis',(0,1.16,-.46)),('chest','loin',(0,1.14,.12)),
 ('neck1','chest',(0,1.16,.80)),('neck2','neck1',(0,1.15,1.00)),('head','neck2',(0,1.16,1.19)),('jaw','head',(0,.72,1.30)),
 ('tail1','pelvis',(0,1.375,-1.170)),('tail2','tail1',(0,1.285,-1.262)),('tail3','tail2',(0,1.110,-1.395)),('tail4','tail3',(0,.925,-1.512)),
 ('belly','loin',(0,.92,-.22))]
L=[ # 왼쪽: 다리와 귀, 눈꺼풀
 ('ear','head',(.160,1.395,1.205)),('lid','head',(.1601,.9172,1.3949)),
 ('scap','chest',(.26,1.30,.46)),('hum','scap',(.285,.900,.610)),('elb','hum',(.292,.640,.395)),('fore','hum',(.292,.640,.395)),('car','fore',(.226,.385,.480)),('can','fore',(.226,.385,.480)),('ffoot','can',(.232,.120,.515)),
 ('thigh','pelvis',(.24,1.040,-.900)),('stif','thigh',(.27,.690,-.880)),('shank','thigh',(.27,.690,-.880)),('hock','shank',(.180,.345,-1.185)),('meta','shank',(.180,.345,-1.185)),('hfoot','meta',(.190,.120,-1.130))]
NAMES=[n for n,_,_ in C]+[n+'_l' for n,_,_ in L]+[n+'_r' for n,_,_ in L]
IX={n:i for i,n in enumerate(NAMES)}
def _p(p,sd): return -1 if p is None else (IX[p] if p in IX else IX[p+sd])
PARENT=[_p(p,'') for _,p,_ in C]+[_p(p,'_l') for _,p,_ in L]+[_p(p,'_r') for _,p,_ in L]
REST=np.array([r for _,_,r in C]+[r for _,_,r in L]+[(-r[0],r[1],r[2]) for _,_,r in L],float)
HALF=['elb','car','stif','hock']      # 관절의 반만큼 도는 뼈(굽힐 때 살이 꺼지지 않게)
NB=len(NAMES)
if __name__=='__main__':
    import cv2, rast; from head import O,U
    print(NB,NAMES)
    ims=[]
    for f,vw in (('side.png','side'),('front.png','front'),('back.png','back')):
        im=(cv2.imread(U+f).astype(float)*.75).astype(np.uint8); P=rast.project(REST,vw)[:,:2]
        for i,n in enumerate(NAMES):
            if vw=='side' and n.endswith('_r'): continue
            c=(0,255,255) if n.endswith('_l') else ((255,200,0) if n.endswith('_r') else (80,255,80)); p=tuple(int(v) for v in P[i]); 
            if PARENT[i]>=0: q=tuple(int(v) for v in P[PARENT[i]]); cv2.line(im,p,q,c,4,cv2.LINE_AA)
            cv2.circle(im,p,10,(0,0,255),-1,cv2.LINE_AA)
            if not n.endswith('_r'): cv2.putText(im,n.replace('_l',''),(p[0]+12,p[1]-6),0,.9,(255,255,255),2,cv2.LINE_AA)
        ims.append(im)
    a=ims[0][330:1470,60:2260]; b=np.hstack([ims[1][100:1700,600:1740],ims[2][100:1700,600:1740]]); k=a.shape[1]/b.shape[1]; b=cv2.resize(b,(a.shape[1],int(b.shape[0]*k))); o=np.vstack([a,b]); k=1500/o.shape[1]; cv2.imwrite(O+'bones.jpg',cv2.resize(o,None,fx=k,fy=k,interpolation=cv2.INTER_AREA),[1,86])
