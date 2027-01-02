"""뼈의 가중치: 거리함수의 조각(몸통, 목, 머리, 다리, 꼬리)마다 어느 뼈의 살인지 정하고, 겉면 위에서 번지게(열 퍼짐) 해서 부드럽게. 왼쪽 반에서 풀고 저장."""
from place import W, O
import numpy as np, time, rast, body as B, bones as BN
from geo import simp, compact, seg, path, smooth
IX=BN.IX; ss=B.ss; R=lambda n: BN.REST[IX[n]]
def lid_share(V):
    """눈알에서 떨어진 거리와, 위아래 눈꺼풀의 몫"""
    Lb,Ea,Et=B.eye_ang(V); Eu,Ed=B.lid_edge(Ea); Ec=Ed+.18*(Eu-Ed); lid=(1-ss(Lb,B.EYE['r']+.0060,B.EYE['r']+.0150))*(np.abs(Ea)<80)*(np.abs(Et)<100); o0=float(np.subtract(*B.lid_edge(np.zeros(1)))[0]); hi=Et>(Eu+Ed)/2
    return Lb,lid*hi*np.clip((Eu-Ec)/(.82*o0),0,1)*(1-ss(Et-Eu,4,40)),lid*~hi*np.clip((Ec-Ed)/(.18*o0),0,1)*(1-ss(Ed-Et,4,30))
def lids(V,W):
    """게임의 메시에서는 눈꺼풀의 몫을 잰 자리대로 다시 적는다: 번진 몫이면 위아래가 서로를 조금씩 물어서, 감을 때 눈알 속으로 파고든다"""
    Lb,wu,wl=lid_share(V); q=np.where(Lb<B.EYE['r']+.0160)[0]; a,b=IX['lidu_l'],IX['lidl_l']; X=W[q].copy(); X[:,[a,b]]=0; k=X.sum(1); X[k<1e-6,IX['head']]=1; X*=((1-wu[q]-wl[q])/np.maximum(X.sum(1),1e-9))[:,None]; X[:,a]=wu[q]; X[:,b]=wl[q]; W=W.copy(); W[q]=X; return W
def prior(V):
    x,y,z=V.T; n=len(V); T=np.zeros((n,BN.NB)); dn=lambda q,a,b: 1-ss(q,a,b)
    def put(k,w): T[:]=T*(1-w)[:,None]; T[:,IX[k]]+=w
    # ---- 몸통: 등뼈를 따라 앞뒤로(z), 목: 목뼈의 꺾은선을 따라
    c=[ss(z,a-h,a+h) for a,h in ((-.440,.15),(-.110,.16),(.230,.15))]; q=[np.ones(n)]+c+[np.zeros(n)]
    for i,k in enumerate(('pelvis','loin','back','chest')): T[:,IX[k]]=q[i]-q[i+1]
    J=[(0,2.72,.38)]+[R('neck%d'%i) for i in range(1,8)]+[R('head')]; s,_=path(V*[0,1,1],J); at=np.r_[0,np.cumsum(np.linalg.norm(np.diff(np.array(J),axis=0),axis=1))]
    for i in range(1,8): h=.17 if i==1 else .125 if i==2 else .105; w=ss(s,at[i]-h,at[i]+h)*ss(y,2.55,2.95)*ss(z,.05,.45); put('neck%d'%i,w)
    # ---- 머리: 머리뼈 덩어리에 가까운 만큼. 목덜미와 목 아래의 살은 마지막 목뼈와 나눈다
    sk=B.SKULL(V); nk=B.NECK(V); hd=np.maximum(ss(nk-sk,-.045,.075),ss(z,1.70,1.84))*(y>4.0)*(z>1.36); hd=np.maximum(hd,((x>.13)|(y>4.80))*(y>4.42)*(z>1.36)*1.0); put('head',hd)
    put('belly',.55*dn(y,2.02,2.34)*ss(z,-.50,-.22)*dn(z,.16,.44)*dn(x,.30,.50))
    # ---- 턱: 입술 사이의 위아래로 딱 갈리고, 입꼬리 뒤는 턱의 축을 돌며 부드럽게
    h=y-B.lipy(x,z); front=z>B.ZC-.002; th=np.degrees(np.arctan2(y-B.JAW[1],z-B.JAW[0])); r=np.hypot(y-B.JAW[1],z-B.JAW[0]); soft=ss(-th,13,44)*(1-.94*ss(-th,64,118))*ss(r,.030,.100); soft=np.where((th<-128)|(th>90),0,soft); jw=np.where(front,(h<0)*1.0,soft); jw=np.where(y>4.45,0,jw); put('jaw',hd*jw)
    blob=lambda c,rr,a,b: 1-ss(np.sqrt((((V-np.array(c,float))/np.array(rr,float))**2).sum(1)),a,b)
    put('lipu',.92*blob((0,4.262,2.300),(.100,.060,.110),.35,1.25)*np.where(front,(h>0)*1.0,0)*hd); put('lipd',.90*blob((0,4.165,2.235),(.085,.050,.090),.35,1.25)*(h<0)*front*hd)
    # ---- 귀: 뿌리의 대롱부터
    er=np.zeros(n); m=(x>.10)&(y>4.42)&(y<4.92)&(z<1.76)&(z>1.36); S,k_,hh,e=B.ear_loc(V[m]); d=np.minimum(B.ear(V[m]),B.EARB(V[m])); er[m]=(1-ss(d,.006,.022))*ss(x[m],.140,.205); put('ear_l',er)
    Lb,wu,wl=lid_share(V); put('lidu_l',wu); put('lidl_l',wl)
    # ---- 앞다리: 어깨뼈는 등과 목의 살을 조금, 위팔은 어깨 끝에서 팔꿈치까지
    sc=.80*dn(seg(V,(.20,3.02,.36),(.34,2.52,.60),.22,.24),.45,1.45)*ss(x,.06,.22)*(1-hd); put('scap_l',sc)
    hu=.90*dn(seg(V,(.34,2.44,.64),(.30,2.02,.52),.22,.17),.55,1.40)*ss(x,.05,.20); put('hum_l',hu)
    lo=ss(-y,-2.14,-1.86)*ss(x,.03,.11)*ss(z,.22,.34); lo=np.where((y<1.80)&(z>.1),1.0,lo)
    def tube(lg,ax,names,cuts):
        T[:]=T*(1-lg)[:,None]; q=np.zeros(n)
        for nm,(c,h) in zip(names,cuts+[(9,.1)]): k=1-ss(ax,c-h,c+h); T[:,IX[nm]]+=lg*np.clip(k-q,0,1); q=k
    cut=lambda nm: -R(nm)[1]
    ax=-y+.10*(z-.47)      # (팔꿈치는 뒤가 먼저, 앞이 나중에 굽는다)
    tube(lo,ax,['hum_l','elb_l','fore_l','car_l','can_l','past_l','hoof_l'],[(cut('elb_l')-.045,.050),(cut('elb_l')+.055,.050),(cut('car_l')-.048,.040),(cut('car_l')+.048,.040),(cut('past_l')+.005,.045),(cut('hoof_l')-.012,.022)])
    # ---- 뒷다리: 넓적다리는 엉덩이와 옆구리의 살까지 물고 간다
    th=.94*dn(seg(V,(.22,2.42,-.72),(.30,2.02,-.58),.26,.20),.55,1.42)*ss(x,.04,.20)*(z<-.15); lo=ss(-y,-2.06,-1.80)*ss(x,.03,.11)*(z<-.10); lo=np.where((y<1.76)&(z<-.10)&(x>.06),1.0,lo); th=np.maximum(np.maximum(th,lo),.94*ss(-y,-2.34,-2.00)*ss(x,.05,.17)*ss(-z,.48,.66)*(z>-.93))
    a_,b_=np.array(R('stif_l')),np.array(R('hock_l')); u=(b_-a_)/np.linalg.norm(b_-a_); g1=(V-a_)@np.array([0,-.80,.60])      # 무릎: 넓적다리와 정강이의 사이를 가르는 면. 뒤로 갈수록 낮아진다(넓적다리 뒤의 살이 무릎 뒤까지 내려와 있다)
    dwn=np.array([.029,-.905,-.042]); dwn/=np.linalg.norm(dwn); ph=dwn+u; ph/=np.linalg.norm(ph); g2=(V-b_)@ph
    L2=np.linalg.norm(b_-a_); ax=np.where(y>1.55,g1,np.where(y<1.50,0,0)+np.maximum(g2+L2,.30)); ax=np.where(y>1.55,np.minimum(g1,.45),ax); ax=np.where(y<.70,L2+(b_[1]-y),ax)
    tube(th,ax,['thigh_l','stif_l','shank_l','hock_l','meta_l','hpast_l','hhoof_l'],[(-.060,.065),(.060,.065),(L2-.050,.042),(L2+.050,.042),(L2+b_[1]-R('hpast_l')[1]+.005,.045),(L2+b_[1]-R('hhoof_l')[1]-.012,.022)])
    # ---- 꼬리
    TJ=[R('tail%d'%i) for i in range(1,9)]; s,d=path(V*[0,1,1],TJ); tl=(1-ss(np.minimum(B.TAIL(V),.2),.012,.040))*ss(-z,.84,.97)*(y>1.4); ta=np.r_[0,np.cumsum(np.linalg.norm(np.diff(np.array(TJ),axis=0),axis=1))]; put('tail1',tl*ss(s,-.05,.09))
    for i in range(1,7): put('tail%d'%(i+1),tl*ss(s,ta[i]-.07,ta[i]+.07))
    # ---- 두 넓적다리 사이, 두 앞다리 사이의 살은 둘을 조금씩 따라간다
    for nm,zz in (('thigh',dn(z,-.55,-.35)),('hum',ss(z,.35,.55)*.6)): md=.30*dn(x,.03,.14)*dn(y,2.02,2.30)*zz*(1-tl); T*=(1-2*md)[:,None]; T[:,IX[nm+'_l']]+=md; T[:,IX[nm+'_r']]+=md
    # 번지는 폭(m): 몸통은 넓게, 다리는 관절에 맞게, 얼굴과 발굽은 좁게
    wd=np.full(n,.130); wd=np.where(y>3.0,.090,wd); wd=np.where(y<1.80,.050,wd); wd=np.where(y<1.50,.034,wd); wd=np.where(y<.45,.024,wd); wd=np.where(y<.16,.006,wd); wd=np.where(tl>.5,.040,wd)
    wd=np.where(hd>.5,.045,wd); wd=np.where(er>.4,.018,wd); wd=np.where((~front)&(hd>.5)&(y<4.36)&(z>1.95),.020,wd); wd=np.where(front&(np.abs(h)<.040)&(hd>.5),.0040,wd); wd=np.where((Lb<B.EYE['r']+.020)&(hd>.5),.0040,wd); wd=np.where((Lb<B.EYE['r']+.0090)&(hd>.5),.0009,wd)      # (눈꺼풀의 테두리는 번지지 않게: 번지면 눈이 끝까지 감기지 않는다)
    return T/np.maximum(T.sum(1,keepdims=True),1e-9),wd
def share(V,X):
    """한가운데 가까이는 왼쪽 뼈와 오른쪽 짝의 몫을 서로 다가가게, 한가운데에서는 똑같이 한다: 두 반쪽이 벌어지지 않게"""
    X=X.copy(); L=[i for i,k in enumerate(BN.NAMES) if k.endswith('_l')]; R_=[IX[BN.NAMES[i][:-2]+'_r'] for i in L]; r=np.stack([.5*(1-ss(V[:,0],0,.020 if BN.NAMES[i].startswith('lid') else .140)) for i in L],1); q=(X[:,L]-X[:,R_])*r
    X[:,L]-=q; X[:,R_]+=q; return X
if __name__=='__main__':
    t=time.time(); d=np.load(W+'half.npz'); V,F=d['V'].astype(np.float64),d['F']; f,e=simp(V,F,110000); f,u,v=compact(f,V); print('면',len(f),'어긋남 %.2g'%e,'%.1fs'%(time.time()-t)); T,wd=prior(v); print('몫 %.1fs'%(time.time()-t)); X=share(v,smooth(v,f,T,wd)); np.savez(W+'mid.npz',V=v,F=f,W=X.astype(np.float32),T=T.astype(np.float32)); print('번짐 %.1fs'%(time.time()-t))
    import cv2, colorsys; col=np.array([[255*q for q in colorsys.hsv_to_rgb((i*.381966)%1,.35+.6*((i*7)%3)/2,.95)] for i in range(BN.NB)]); a=[]
    for eye,tg,fov,w_,h_ in (((12,3.2,3.5),(0,2.5,.3),25,620,900),((6,3.4,10),(0,2.5,.5),25,520,900),((3.6,4.9,3.6),(.05,4.5,1.8),17,760,900)): a.append(rast.view3(v,f,eye,tgt=tg,fov=fov,w=w_,h=h_,col=X@col,amb=.75,ss=1))
    cv2.imwrite(O+'w.jpg',np.hstack(a),[1,86]); print('끝 %.1fs'%(time.time()-t))
