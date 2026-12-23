"""뼈대: 이름, 부모, 쉬는 자세의 관절 자리(x 왼쪽, y 위, z 앞). 왼쪽 것만 적고 오른쪽은 거울."""
import numpy as np
C=[('pelvis',None,(0,1.16,-.74)),('loin','pelvis',(0,1.24,-.40)),('chest','loin',(0,1.22,.02)),
 ('neck1','chest',(0,1.17,.545)),('neck2','neck1',(0,1.345,.785)),('neck3','neck2',(0,1.49,.985)),('head','neck3',(0,1.60,1.165)),('jaw','head',(0,1.475,1.255)),
 ('tail1','pelvis',(0,1.350,-.940)),('tail2','tail1',(0,1.258,-1.018)),('tail3','tail2',(0,1.118,-1.073)),('tail4','tail3',(0,.958,-1.116)),('tail5','tail4',(0,.812,-1.144)),('belly','loin',(0,.90,-.16))]
L=[('ear','head',(.060,1.695,1.206)),('lid','head',(.0743,1.5103,1.3627)),
 ('scap','chest',(.115,1.36,.36)),('hum','scap',(.165,1.000,.655)),('elb','hum',(.145,.845,.585)),('fore','hum',(.145,.845,.585)),('car','fore',(.1285,.450,.592)),('can','fore',(.1285,.450,.592)),('past','can',(.126,.168,.583)),('hoof','past',(.126,.080,.622)),
 ('thigh','pelvis',(.140,1.130,-.800)),('stif','thigh',(.165,.850,-.655)),('shank','thigh',(.165,.850,-.655)),('hock','shank',(.131,.548,-.862)),('meta','shank',(.131,.548,-.862)),('hpast','meta',(.131,.168,-.880)),('hhoof','hpast',(.131,.080,-.838))]
NAMES=[n for n,_,_ in C]+[n+'_l' for n,_,_ in L]+[n+'_r' for n,_,_ in L]
IX={n:i for i,n in enumerate(NAMES)}
def _p(p,sd): return -1 if p is None else (IX[p] if p in IX else IX[p+sd])
PARENT=[_p(p,'') for _,p,_ in C]+[_p(p,'_l') for _,p,_ in L]+[_p(p,'_r') for _,p,_ in L]
REST=np.array([r for _,_,r in C]+[r for _,_,r in L]+[(-r[0],r[1],r[2]) for _,_,r in L],float)
HALF={'elb':'fore','car':'can','stif':'shank','hock':'meta'}      # 관절의 반만큼 도는 뼈(굽힐 때 살이 꺼지지 않게)
NB=len(NAMES)
if __name__=='__main__': print(NB,NAMES); print(PARENT)
