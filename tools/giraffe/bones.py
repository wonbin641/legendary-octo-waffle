"""뼈대: 이름, 부모, 쉬는 자세(네 발로 곧게 선 자세)의 관절 자리(x 왼쪽, y 위, z 앞). 왼쪽 것만 적고 오른쪽은 거울."""
import numpy as np, body as B
# 목의 가운데 선 위에 일곱 마디를 고르게(목뼈 일곱 개의 길이가 거의 같다)
_c=np.array([(.560,2.930),(.650,3.040),(.7477,3.132),(.8955,3.269),(1.0463,3.4809),(1.152,3.655),(1.2507,3.856),(1.341,4.0347),(1.4244,4.199),(1.515,4.350),(1.600,4.490)]); _s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(_c,axis=0),axis=1))]
NECKJ=[tuple(round(float(np.interp(t,_s,_c[:,k])),4) for k in(1,0)) for t in np.linspace(0,_s[-1],8)]      # (y, z) 여덟: 목뼈 일곱의 아래 끝과 머리의 관절
TAILJ=[(2.690,-.880),(2.500,-.990),(2.280,-1.027),(2.050,-1.036),(1.820,-1.038),(1.600,-1.041),(1.360,-1.041),(1.120,-1.041)]
TONGUE=[(4.2600,1.985),(4.2590,2.070),(4.2540,2.155),(4.2420,2.240),(4.2280,2.325)]; TTIP=(4.2120,2.415)      # 내민 길이 그대로 묶는다(입안에 있을 때는 뼈를 줄여 접는다)
C=[('pelvis',None,(0,2.560,-.620)),('loin','pelvis',(0,2.600,-.290)),('back','loin',(0,2.640,.050)),('chest','back',(0,2.720,.380))]+\
 [('neck%d'%(i+1),'chest' if i==0 else 'neck%d'%i,(0,*NECKJ[i])) for i in range(7)]+[('head','neck7',(0,*NECKJ[7])),('jaw','head',(0,B.JAW[1],B.JAW[0])),('lipu','head',(0,4.262,2.235)),('lipd','jaw',(0,4.190,2.215))]+\
 [('tong%d'%(i+1),'jaw' if i==0 else 'tong%d'%i,(0,*TONGUE[i])) for i in range(5)]+[('tail%d'%(i+1),'pelvis' if i==0 else 'tail%d'%i,(0,*TAILJ[i])) for i in range(8)]+[('belly','loin',(0,2.050,-.060))]
_e=tuple(round(float(q),4) for q in B.eye_c())
L=[('lidu','head',_e),('lidl','head',_e),('ear','head',(.150,4.600,1.628)),
 ('scap','chest',(.150,3.000,.360)),('hum','scap',(.280,2.400,.760)),('elb','hum',(.252,1.975,.470)),('fore','hum',(.252,1.975,.470)),('car','fore',(.221,1.115,.583)),('can','fore',(.221,1.115,.583)),('past','can',(.244,.315,.573)),('hoof','past',(.254,.125,.625)),
 ('thigh','pelvis',(.170,2.420,-.700)),('stif','thigh',(.280,1.970,-.530)),('shank','thigh',(.280,1.970,-.530)),('hock','shank',(.283,1.205,-.805)),('meta','shank',(.283,1.205,-.805)),('hpast','meta',(.312,.300,-.847)),('hhoof','hpast',(.327,.115,-.795))]
NAMES=[n for n,_,_ in C]+[n+'_l' for n,_,_ in L]+[n+'_r' for n,_,_ in L]
IX={n:i for i,n in enumerate(NAMES)}
def _p(p,sd): return -1 if p is None else (IX[p] if p in IX else IX[p+sd])
PARENT=[_p(p,'') for _,p,_ in C]+[_p(p,'_l') for _,p,_ in L]+[_p(p,'_r') for _,p,_ in L]
REST=np.array([r for _,_,r in C]+[r for _,_,r in L]+[(-r[0],r[1],r[2]) for _,_,r in L],float)
HALF={'elb':'fore','car':'can','stif':'shank','hock':'meta'}      # 관절의 반만큼 도는 뼈(굽힐 때 살이 꺼지지 않게)
NB=len(NAMES)
if __name__=='__main__':
    print(NB)
    for n,p,r in zip(NAMES,PARENT,REST): print('%-8s %-8s %s'%(n,NAMES[p] if p>=0 else '-',np.round(r,3)))
