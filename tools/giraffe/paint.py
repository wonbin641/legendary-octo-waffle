"""가죽 그림의 마무리: 사진에서 온 색(bake.py의 coat.npz) 위에 눈꺼풀의 검은 테두리, 콧구멍과 입안의 어둠을 칠하고, 빈 네모에 눈·혀·이빨의 작은 그림을 그려 넣는다 -> W/hide.png
   그리고 살의 기울기 그림(bump): 정밀한 겉면의 법선을 낮은 메시의 접선 좌표로, 얼굴과 접힌 살에는 사진의 잔주름을 얕은 골로 더한다 -> W/bump.png
   python paint.py [coat|bump]"""
from place import W, O, U, K, uv as uv_side
import numpy as np, cv2, sys, time, rast, bones as BN, body as B, parts as PT, bake as BK, final as FN
from scipy.ndimage import distance_transform_edt as edt; from scipy.spatial import cKDTree
from unfold import TOR,NEK,STR,HEAD,EO as EIN,EI as EBK,MO,FLO,FLI,HLO,HLI,HOF,SOL,TAI,BEL
from look import cam
ss=B.ss; lin=BK.lin; IX=BN.IX
def fill(q,m): i=edt(~m,return_distances=False,return_indices=True); return q[i[0],i[1]]
def edge(y,z):
    """갈기의 반폭: 사진에서 갈기가 살갗과 만나는 줄이 겉면의 한가운데에서 얼마나 옆인지"""
    import hair as H; s,x=H.width(); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(B.MANE[:,:2],axis=0),axis=1))]; i=cKDTree(np.stack([np.interp(s,d,B.MANE[:,0]),np.interp(s,d,B.MANE[:,1])],1)).query(np.c_[y,z],workers=4)[1]; return x[i]
_L={}
def lid_out(P):
    """뜬 눈의 테두리(옆 사진에서 잰 B.LIDS)에서 바깥으로 얼마나(m, 안은 음수), 눈 둘레의 어느 쪽인지(사인: 위 1, 아래 -1), 뒤 눈꼬리의 검은 줄에서 얼마나(m), 사진의 자리"""
    k=24; o=np.array([240.,235.]); n=(104*k,72*k)
    if not _L:
        q=[np.array(a,float) for a in (B.LIDS['U'],B.LIDS['D'])]; q=[np.stack([np.interp(np.linspace(0,1,70),np.linspace(0,1,len(a)),np.convolve(np.pad(a[:,c],1,'edge'),[.2,.6,.2],'valid') if c else a[:,0]) for c in (0,1)],1) for a in q]; q=np.r_[q[0],q[1][::-1]]; im=np.zeros(n[::-1],np.uint8); cv2.fillPoly(im,[np.round((q-o)*k*16).astype(np.int32)],1,cv2.LINE_8,4); d=(cv2.distanceTransform(1-im,cv2.DIST_L2,5)-cv2.distanceTransform(im,cv2.DIST_L2,5))/k*K; _L['d']=cv2.GaussianBlur(d.astype(np.float32),(0,0),k*.35)
    u=np.stack(uv_side(P[:,2],P[:,1],np.abs(P[:,0])),1); q=(u-o)*k; out=np.where(((q<1)|(q>np.array(n)-2)).any(1),.2,rast.samp(_L['d'],np.clip(q,1,np.array(n)-2))[:,0]); w=u-[297.5,271]; a,b=np.array([314.5,267.]),np.array([326.,261.]); t=np.clip(((u-a)@(b-a))/((b-a)@(b-a)),0,1); tail=(np.linalg.norm(u-a-t[:,None]*(b-a),axis=1)-(2.3-1.7*t))*K
    return out,-w[:,1]/np.maximum(np.linalg.norm(w,axis=1),1e-6),tail,u
def coat(S=2048):
    T=np.load(W+'texel_%d.npz'%S); m,P,L=T['m'],T['P'].astype(float),T['L']; P[:,0]=np.abs(P[:,0]); d=np.load(W+'coat.npz'); C=d['C'].astype(np.float32).copy(); x,y,z=P.T; hd=T['W'][:,[IX[k] for k in('head','jaw','lidu_l','lidl_l','lipu','lipd')]].astype(np.float32).sum(1)
    mix=lambda q,c,k: C.__setitem__(q,C[q]*(1-k[:,None])+np.log(lin(np.array(c[::-1],float)))*k[:,None])
    # 눈꺼풀의 테두리: 아래는 넓고 검은 띠, 위는 흰 눈꺼풀 바로 밑의 가는 줄. 앞 눈구석의 검은 자국은 사진에 있다
    q=np.where((np.linalg.norm(P-B.eye_c(),axis=1)<B.EYE['r']+.030)&(x>.08)&(hd>.5))[0]; out,sn,tl,_=lid_out(P[q]); w=.0062-.0034*sn; ed=w*.45; k=np.maximum(1-ss(out,w-ed,w+ed),.9*(1-ss(tl,-.0015,.0025))); mix(q,(24,21,21),.95*np.clip(k,0,1)); k=np.exp(-((out-.0005)/.00085)**2)*ss(-sn,.05,.5); mix(q,(150,141,134),.72*k)      # (아래 눈꺼풀의 젖은 모서리가 가늘게 빛난다)
    # 갈기 바로 옆: 사진을 쓰지 않은 좁은 띠에는 옆의 얼룩과 크림색이 그대로 이어진다
    sg=T['s'].astype(float); Ps=P*np.c_[np.where(L==STR,sg,1),np.ones((len(P),2))]; up=(x<.085)&(y>2.98)&(z>-.15)&np.isin(L,(STR,NEK,TOR))&(hd<.9); cf=d['cf'].astype(float); g=np.where(up&(cf>.92)&(x>.016))[0]; q=np.where(up&(x<.055)&((cf<.9)|(x<.016)))[0]; S3=np.r_[Ps[g],Ps[g[L[g]!=STR]]*[-1,1,1]]; I3=np.r_[g,g[L[g]!=STR]]; dn,ig=cKDTree(S3).query(Ps[q],k=10,workers=4); wn=np.exp(-.5*((dn-dn[:,:1])/.0016)**2); wn/=wn.sum(1,keepdims=True); k=np.where(x[q]<.016,1,1-ss(cf[q],.5,.9))[:,None]; C[q]=C[q]*(1-k)+(C[I3[ig]]*wn[...,None]).sum(1)*k
    # 갈기의 밑: 짙은 밤색 살갗
    M_=B.MANE[:,:2]; d_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(M_,axis=0),axis=1))]; t_=np.linspace(0,d_[-1],400); ln=np.stack([np.interp(t_,d_,M_[:,i]) for i in (0,1)],1); q=np.where((x<.034)&(y>3.0)&(L!=EIN)&(L!=EBK))[0]; dd,ii=cKDTree(ln).query(np.c_[y[q],z[q]],workers=4); u_=ii/399; mix(q,(82,52,35),.92*(1-ss(x[q],edge(y[q],z[q])-.004,edge(y[q],z[q])+.010))*(1-ss(dd,.05,.09))*ss(u_,.0,.03)*(1-ss(u_,.95,1.0)))
    # 콧구멍: 구멍이 없는 얼굴에서 얼마나 깊은지
    q=np.where((hd>.5)&(L!=MO)&(z>2.17)&(y>4.24))[0]; k=-B.full(P[q],False,False); near=1-ss(np.linalg.norm(P[q]-np.mean(B.NOST_L,0),axis=1),.040,.062); op=BK.ao(P[q],T['Nl'][q].astype(float),64,.045); cfq=d['cf'][q].astype(float); bad=near*np.maximum(1-ss(cfq,.35,.85),ss(k,-.0010,.0008)); g=np.where((cfq>.9)&(k<-.0005)&(near>.02))[0]; dn,ig=cKDTree(P[q[g]]).query(P[q],k=90,workers=4); wn=np.exp(-.5*(dn/(dn[:,:1]+.006))**2); wn/=wn.sum(1,keepdims=True); C[q]=C[q]*(1-bad[:,None])+((C[q[g]][ig]*wn[...,None]).sum(1)-.10)*bad[:,None]; C[q]+=(near*np.log(np.clip(op,.25,1))*1.25)[:,None]; ho=np.maximum(ss(k,.0008,.0060),near*(1-ss(op,.36,.70))); mix(q,(15,10,9),.96*ho)
    # 입안: 입술의 안쪽은 검은 갈색, 더 안은 자줏빛 분홍, 깊을수록 어둡다. 위턱의 단단한 잇몸
    q=np.where(L==MO)[0]; f0=-B.full(P[q],False); dp=1-ss(z[q],2.02,2.20); h=y[q]>B.lipy(x[q],z[q]); ru=np.where(h,np.sin(z[q]*420+np.abs(x[q])*120)*.16*ss(z[q],2.05,2.12),0); lp=1-ss(f0,.010,.030); C[q]=(np.log(lin(np.array([96,88,128.])))*(1-dp[:,None])+np.log(lin(np.array([34,26,48.])))*dp[:,None]+ru[:,None])*(1-lp[:,None])+np.log(lin(np.array([20,19,26.])))*lp[:,None]
    q=np.where((hd>.5)&(z>B.ZC-.02)&(np.abs(y-B.lipy(x,z))<.014))[0]; co=np.exp(-((z[q]-B.ZC)/.010)**2); k=(1-ss(np.abs(y[q]-B.lipy(x[q],z[q])),.0015+.002*co,.0060+.005*co))*ss(z[q],B.ZC-.014,B.ZC+.006); mix(q,(40,26,20),.84*k)      # 입술이 맞닿는 줄
    q=np.where((L==MO)&(z>2.06))[0]; f0=-B.full(P[q],False); q=q[(f0<.0022)&(np.abs(y[q]-B.lipy(x[q],z[q]))>.0035)]; h=np.where((hd>.5)&(L!=MO)&(z>2.0)&(y<4.5))[0]; C[q]=C[h[cKDTree(P[h]).query(P[q],workers=4)[1]]]; print('   겉으로 나온 입안 칸',len(q))      # 입꼬리에서 겉면까지 나온 입안의 세모는 둘레의 털빛으로
    im=np.zeros((S,S,3),np.float32); im[m]=np.exp(np.minimum(C,0)); im=(np.clip(fill(im,m),0,1)**(1/2.2)*255+.5).clip(0,255).astype(np.uint8); PT.layout(); im=PT.paint(im); cv2.imwrite(W+'hide.png',im); cv2.imwrite(O+'hide.jpg',cv2.resize(im,(1400,1400),interpolation=cv2.INTER_AREA),[1,90]); print('가죽 그림')
# 사진의 밝기를 잔주름으로 볼 자리: 보기, 가운데(사진 픽셀), 반지름, 세기
FOLD=[('side',(266,246),(30,15),1.0),('side',(300,256),(24,9),.5),('side',(205,335),(56,30),.8),('side',(372,378),(34,24),.9),('side',(363,245),(16,36),.8),('side',(128,372),(26,26),.5),('front',(696,252),(20,18),.8),('front',(748,884),(78,36),1.0),('front',(670,1504),(24,20),.9),('side',(560,980),(40,60),.6)]
def bump(S=2048):
    T=np.load(W+'texel_%d.npz'%S); m,f,Nh,s=T['m'],T['f'],T['Nh'].astype(float),T['s'].astype(float); P=T['P'].astype(float); D,G,own=FN.load(True); U_=D['U'][G].reshape(-1,2)*[S,-S]+[0,S]-.5; tid,_,bc=rast.raster(np.c_[U_,np.zeros(len(U_))],np.arange(len(U_)).reshape(-1,3),S,S); assert (tid[m]==f).mean()>.999,(tid[m]==f).mean(); b=np.c_[bc[m],1-bc[m].sum(1)]; g=lambda k:(D[k][G[f]]*b[...,None]).sum(1); N=FN.nz(g('N')); t=g('T'); t=FN.nz(t-N*(t*N).sum(1,keepdims=True)); Bn=np.cross(N,t)*np.sign((D['w'][G[f]]*b).sum(1))[:,None]
    A=BK.ao(P,T['Nl'].astype(float),20,.16); C=np.load(W+'coat.npz')['C']; lab=np.load(W+'coat.npz')['lab']; H=np.zeros((S,S),np.float32); H[m]=C@BK.Y; H=fill(H,m); H=cv2.GaussianBlur(H,(0,0),1.0)-cv2.GaussianBlur(H,(0,0),7.0); gx=cv2.Sobel(H,cv2.CV_32F,1,0,ksize=3)/8; gy=-cv2.Sobel(H,cv2.CV_32F,0,1,ksize=3)/8; Q=P.copy(); Q[:,0]=np.abs(Q[:,0]); k=np.full(len(P),.10,np.float32)
    for v,c,r,a in FOLD: u=cam(Q,v)[:,:2]; c=np.array(c,float); c[0]=c[0] if v=='side' or c[0]>750 else 1500-c[0]; d=np.sqrt((((u-c)/np.array(r,float))**2).sum(1)); k=np.maximum(k,a*(1-ss(d,.7,1.25))*(np.abs(T['Nl'][:,0 if v=='side' else 2])>.25))
    k=(k*1.5)[:,None]; q=np.zeros((S,S,3),np.float32); q[m]=np.c_[np.clip((Nh*t).sum(1)-k[:,0]*np.clip(gx[m],-.35,.35),-1,1),np.clip((Nh*Bn).sum(1)-k[:,0]*np.clip(gy[m],-.35,.35),-1,1),A]; q=fill(q,m); q[...,2]=cv2.GaussianBlur(q[...,2],(0,0),2.0); im=(np.dstack([q[...,2],q[...,1]*.5+.5,q[...,0]*.5+.5]).clip(0,1)*255+.5).astype(np.uint8); cv2.imwrite(W+'bump.png',im); cv2.imwrite(O+'bump.jpg',cv2.resize(im,(1400,1400),interpolation=cv2.INTER_AREA),[1,90]); print('기울기 그림')      # (OpenCV는 BGR)
if __name__=='__main__':
    t=time.time(); A=sys.argv[1:] or ['coat','bump']
    for k in A: globals()[k](); print('   %.1fs'%(time.time()-t))
