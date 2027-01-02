"""뼈대: 이름, 부모, 쉬는 자세(주먹 등을 짚고 네 발로 선 자세)의 관절 자리(x 왼쪽, y 위, z 앞). 왼쪽 것만 적고 오른쪽은 거울."""
import numpy as np, body as B
C=[('pelvis',None,(0,.930,-.340)),('loin','pelvis',(0,.975,-.130)),('back','loin',(0,1.000,.110)),('chest','back',(0,1.070,.340)),
 ('neck1','chest',(0,1.235,.590)),('neck2','neck1',(0,1.310,.705)),('head','neck2',(0,1.335,.815)),('jaw','head',(0,B.JAW[1],B.JAW[0])),('tong1','jaw',(0,1.114,.985)),('tong2','tong1',(0,1.118,1.050)),
 ('lipu','head',(0,1.175,1.095)),('lipd','jaw',(0,1.105,1.085)),('belly','loin',(0,.700,.080))]
_f=lambda k,i: tuple(round(float(q),4) for q in np.array(B.FING[k][i][:3]))
_t=lambda i: tuple(round(float(q),4) for q in np.array(B.THUMB[i][:3]))
_e=tuple(round(float(q),4) for q in B.eye_c()); _ft=lambda s,t,y: tuple(round(float(q),4) for q in B.ft(s,t,y))
L=[('lidu','head',_e),('lidl','head',_e),('brow','head',(.060,1.375,1.060)),('lip','head',(.078,1.140,1.030)),
 ('scap','chest',(.100,1.230,.420)),('sho','scap',(.320,1.135,.600)),('hum','scap',(.320,1.135,.600)),('elb','hum',(.502,.655,.690)),('fore','hum',(.502,.655,.690)),('wri','fore',(.488,.212,.925)),('hand','fore',(.488,.212,.925))]+\
 [('f%d%s'%(k+1,'ab'[i]),'hand' if i==0 else 'f%da'%(k+1),_f(k,(1,3)[i])) for k in range(4) for i in range(2)]+[('t1','hand',_t(1)),('t2','t1',_t(3)),
 ('hip','pelvis',(.165,.860,-.335)),('thigh','pelvis',(.165,.860,-.335)),('kne','thigh',(.254,.465,-.245)),('shank','thigh',(.254,.465,-.245)),('ank','shank',_ft(.006,.072,.112)),('foot','shank',_ft(.006,.072,.112)),('toes','foot',_ft(.026,.258,.032)),('hall','foot',_ft(-.046,.150,.044))]
NAMES=[n for n,_,_ in C]+[n+'_l' for n,_,_ in L]+[n+'_r' for n,_,_ in L]
IX={n:i for i,n in enumerate(NAMES)}
def _p(p,sd): return -1 if p is None else (IX[p] if p in IX else IX[p+sd])
PARENT=[_p(p,'') for _,p,_ in C]+[_p(p,'_l') for _,p,_ in L]+[_p(p,'_r') for _,p,_ in L]
REST=np.array([r for _,_,r in C]+[r for _,_,r in L]+[(-r[0],r[1],r[2]) for _,_,r in L],float)
HALF={'sho':'hum','elb':'fore','wri':'hand','hip':'thigh','kne':'shank','ank':'foot'}      # 관절의 반만큼 도는 뼈(굽힐 때 살이 꺼지지 않게)
NB=len(NAMES)
if __name__=='__main__':
    print(NB)
    for n,p,r in zip(NAMES,PARENT,REST): print('%-8s %-8s %s'%(n,NAMES[p] if p>=0 else '-',np.round(r,3)))
