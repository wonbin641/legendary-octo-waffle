"""뼈대: 이름, 부모, 쉬는 자세의 관절 자리(x 왼쪽, y 위, z 앞). 왼쪽 것만 적고 오른쪽은 거울."""
import numpy as np
from place import zy
_t=lambda u,v:(0,)+tuple(round(q,4) for q in zy(u,v)[::-1])
C=[('pelvis',None,(0,1.070,-.400)),('loin','pelvis',(0,1.100,-.150)),('back','loin',(0,1.080,.090)),('chest','back',(0,1.040,.320)),
 ('neck1','chest',(0,1.010,.570)),('neck2','neck1',(0,1.165,.715)),('head','neck2',(0,1.300,.835)),('jaw','head',(0,1.222,.958)),('tong1','jaw',(0,1.108,1.045)),('tong2','tong1',(0,1.108,1.140)),
 ('tail1','pelvis',_t(517,503)),('tail2','tail1',_t(476,580)),('tail3','tail2',_t(451,675)),('tail4','tail3',_t(425,762)),('tail5','tail4',_t(373,823)),('tail6','tail5',_t(305,869)),('tail7','tail6',_t(242,883)),('belly','loin',(0,.680,.020))]
L=[('ear','head',(.135,1.394,.930)),('lidu','head',(.0922,1.3421,1.0919)),('lidl','head',(.0922,1.3421,1.0919)),('lip','head',(.072,1.200,1.150)),
 ('scap','chest',(.100,1.170,.300)),('hum','scap',(.138,.840,.515)),('elb','hum',(.148,.605,.400)),('fore','hum',(.148,.605,.400)),('wri','fore',(.140,.215,.478)),('paw','fore',(.140,.215,.478)),('toe','paw',(.142,.062,.572)),
 ('thigh','pelvis',(.108,.995,-.430)),('stif','thigh',(.155,.690,-.345)),('shank','thigh',(.155,.690,-.345)),('hock','shank',(.138,.340,-.588)),('meta','shank',(.138,.340,-.588)),('htoe','meta',(.140,.058,-.528))]
NAMES=[n for n,_,_ in C]+[n+'_l' for n,_,_ in L]+[n+'_r' for n,_,_ in L]
IX={n:i for i,n in enumerate(NAMES)}
def _p(p,sd): return -1 if p is None else (IX[p] if p in IX else IX[p+sd])
PARENT=[_p(p,'') for _,p,_ in C]+[_p(p,'_l') for _,p,_ in L]+[_p(p,'_r') for _,p,_ in L]
REST=np.array([r for _,_,r in C]+[r for _,_,r in L]+[(-r[0],r[1],r[2]) for _,_,r in L],float)
HALF={'elb':'fore','wri':'paw','stif':'shank','hock':'meta'}      # 관절의 반만큼 도는 뼈(굽힐 때 살이 꺼지지 않게)
NB=len(NAMES)
def fix_eye(c): 
    for s,q in (('_l',1),('_r',-1)):
        for n in ('lidu','lidl'): REST[IX[n+s]]=(c[0]*q,c[1],c[2])
if __name__=='__main__': print(NB,NAMES); print(PARENT)
