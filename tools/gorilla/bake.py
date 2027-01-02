"""사진 다섯 장을 한 장의 가죽 그림으로: 사진마다 맞는 자리만 골라 색(넓은 것)은 넓게, 털결과 주름(잔 것)은 좁게 섞는다. 사진의 부드러운 빛은 조금만 지운다
(고릴라는 등이 은빛이고 배가 검어서, 빛을 법선으로 맞춰 지우면 은빛 등까지 지워진다). 어느 사진에도 없는 곳은 겉면을 따라 이웃 색을 번지게 하고 가까운 털결을 입힌다.
엉덩이와 사타구니의 가운데는 사진을 쓰지 않고 둘레의 털로 덮는다."""
from place import W, O, U, K
import numpy as np, cv2, time, sys, rast, bones as BN, body as B, views as VW, weights as WT, scipy.sparse as sp, scipy.sparse.linalg as sl
from scipy.spatial import cKDTree; from scipy.ndimage import distance_transform_edt as edt
from unfold import TOR,ARO,ARI,HEAD,EO,EI,MO,HAB,HAP,LEO,LEI,FOT,FOB
IX=BN.IX; ss=B.ss; lin=lambda a: np.clip((np.asarray(a,np.float32)/255.0)**2.2,8e-4,1); NM=('side','front','rear','above','below')
# 쓰지 않는 자리(사진 픽셀): 엉덩이와 사타구니의 가운데, 아래 사진의 머리
NO={'side':[],'front':[],'rear':[[(690,1236),(812,1236),(812,1420),(690,1420)]],'above':[],'below':[[(0,250),(575,250),(575,880),(0,880)],[(1440,500),(1660,470),(1660,665),(1440,640)]]}
def fillout(im,ok): i=edt(~ok,return_distances=False,return_indices=True); return im[i[0],i[1]]
def eyehole(v):
    """사진 속 눈(뜬 눈의 테두리 안)의 네모난 픽셀 자리"""
    c,e,g,n=B.eye_axes(); r=B.EYE['r']+B.EYE['skin']; o=[]
    for k in('U','D'): a=np.linspace(-66,68,40); T=np.radians(np.interp(a,*B.EYE[k].T)); a=np.radians(a); P=c+r*(np.sin(a)[:,None]*e+np.cos(a)[:,None]*(np.cos(T)[:,None]*n+np.sin(T)[:,None]*g)); o.append(v.uv(P,np.zeros((len(P),4)))[0])
    return np.r_[o[0],o[1][::-1]]
def over(im):
    """뒤 사진의 엉덩이 사이 골과 허리의 골: 바로 옆 털을 부드러운 가장자리로 덮는다"""
    y,x=np.mgrid[:im.shape[0],:im.shape[1]].astype(np.float32); d=ss(np.minimum(y-868,1262-y),0,46)*ss(62-np.abs(x-750),0,40); sh=np.where(x<750,x-116,x+116); q=cv2.remap(im,sh,y+14*np.sin(y*.021),cv2.INTER_LINEAR).astype(np.float32); return (im*(1-d[...,None])+q*d[...,None]).astype(np.uint8)
def feather(MV,MF,ok,far=.06):
    """점마다, 그 사진이 못 쓰는 자리까지 겉면을 따라 얼마나 먼지(m): 사진이 바뀌는 곳을 넓고 부드럽게"""
    from scipy.sparse.csgraph import dijkstra
    e=np.unique(np.sort(np.r_[MF[:,:2],MF[:,1:],MF[:,[2,0]]],1),axis=0); w=np.linalg.norm(MV[e[:,0]]-MV[e[:,1]],axis=1); G=sp.coo_matrix((w,(e[:,0],e[:,1])),(len(MV),)*2).tocsr(); i=np.where(~ok)[0]; return np.minimum(dijkstra(G,directed=False,indices=i,min_only=True,limit=far),far) if len(i) else np.full(len(MV),far)
def photo(v):
    nm=v.name; g=np.ones(v.im.shape[:2],np.uint8)
    if nm=='rear': v.im=over(v.im)
    for p in NO[nm]: cv2.fillPoly(g,[np.array(p,np.int32)],0)
    if nm in('side','front'): h=np.zeros_like(g); cv2.fillPoly(h,[np.round(eyehole(v)).astype(np.int32)],1); g[cv2.dilate(h,np.ones((5,5),np.uint8))>0]=0
    l=cv2.GaussianBlur(cv2.cvtColor(v.im,cv2.COLOR_BGR2GRAY),(0,0),2.0); y=np.arange(g.shape[0])[:,None]; low={'side':985,'front':1640,'rear':1600}.get(nm)
    if low: g[(l>118)&(y>low)]=0      # 땅의 그림자
    X=np.arange(g.shape[1])[None]
    if nm=='above': g[((l>150)&(X<740))|((l>112)&(X>1335)&(y>925))]=0
    if nm=='below': g[(l>140)&(X>1370)&(y<470)]=0
    m=cv2.erode(v.mask.astype(np.uint8),np.ones((7,7),np.uint8)); ok=(g>0)&(m>0); a=fillout(v.im,ok).astype(np.float32); return a,cv2.GaussianBlur(a,(0,0),11.0),np.clip(cv2.distanceTransform(ok.astype(np.uint8),cv2.DIST_L2,5)/14.0,0,1)
def ao(P,N,V,F,n=16,far=.10):
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; sc=rs.EmbreeScene(); M=V.copy(); M[:,0]*=-1; TriangleMesh(sc,np.r_[V,M][np.r_[F,F[:,::-1]+len(V)]].astype(np.float32)); r=np.random.RandomState(3); h=np.zeros(len(P),np.float32); o=(P+N*.0016).astype(np.float32)
    for i in range(n): d=r.normal(size=(len(P),3)).astype(np.float32); d/=np.linalg.norm(d,axis=1,keepdims=True); d=d+N*1.02; d/=np.linalg.norm(d,axis=1,keepdims=True); q=sc.run(o,d.astype(np.float32),query='DISTANCE'); h+=np.clip(1-q/far,0,1)
    return 1-h/n
def spot(h,S=1024,seed=7,p=84,n=2400):
    """사진 한 조각의 결을 끝없이 이어지는 무늬로: 작은 조각들을 부드러운 가장자리로 겹겹이 흩뿌린다(대비가 줄지 않게 나눈다)."""
    r=np.random.RandomState(seed); a,b=h.shape[:2]; p=min(p,a-2,b-2); h=h-h.mean((0,1)); w=(np.outer(np.hanning(p),np.hanning(p))[...,None]**1.5).astype(np.float32); q=np.zeros((S,S,3),np.float32); g=np.zeros((S,S,1),np.float32)
    for i in range(int(n*(84/p)**2)): y,x=r.randint(0,a-p),r.randint(0,b-p); u,v=r.randint(0,S,2); I=np.ix_((u+np.arange(p))%S,(v+np.arange(p))%S); q[I]+=h[y:y+p,x:x+p]*w; g[I]+=w*w
    q/=np.sqrt(np.maximum(g,1e-6)); return (q*(h.std()/q.std())).astype(np.float32)
def main(S=2048):
    t0=time.time(); say=lambda *a: print(*a,'%.1fs'%(time.time()-t0),flush=True); T=np.load(W+'texel_%d.npz'%S); m,P,L=T['m'],T['P'],T['L']; N=T['Nl']*.5+T['Nh']*.5; N/=np.linalg.norm(N,axis=1,keepdims=True); Wt=T['W'].astype(np.float32); n=len(P); x,y,z=P.T; d=np.load(W+'mid.npz'); MV,MF,MW=d['V'].astype(float),d['F'],d['W'].astype(float); mb=VW.member(Wt); arm,leg,hand,foot=mb.T; say('읽기',n)
    hd=Wt[:,[IX[k] for k in('head','jaw','lip_l','lidu_l','lidl_l','lipu','lipd','brow_l')]].sum(1); inn=(np.isin(L,(ARI,LEI))|((L==TOR)&(N[:,0]<-.1)&((leg>.4)|(arm>.4)))); skin=L!=MO; D={}; V_={}; kd=cKDTree(MV); dk,nk=kd.query(P,k=3,workers=4); wk=1/np.maximum(dk,1e-4)**2; wk/=wk.sum(1,keepdims=True); nk0=nk[:,0]; cnt=np.bincount(nk0,skin.astype(float),len(MV)); say('이웃')
    for nm in NM:
        v=VW.View(nm,MV,MF,MW); V_[nm]=v; im,lo,ok=photo(v); uv,dd=v.uv(P,mb); see=v.see(uv,dd,.022); f=np.clip(N@VW.FACE[nm],0,1); c=np.ones(n,np.float32)
        if nm=='side': k=inn&(N[:,0]<.15); f=np.where(k,np.abs(N[:,0])*.42,f); see=np.where(inn,1.0,see); c=np.where(L==HAP,0,c)*(1-.9*ss(z,1.02,1.07)*(hd>.4)*ss(y,1.10,1.13)*(1-ss(y,1.27,1.30))*ss(N[:,2],.38,.66))      # 팔다리의 안쪽은 바깥 살을 비춰 쓰고, 코와 콧구멍은 앞 사진만
        if nm=='front': c=np.where((hd>.4)&(z>.9),1.7,1.0)*np.where(L==HAP,0,1)*(1-.8*foot*(y<.05))*(1-ss(y,1.08,1.15)*(1-np.clip(hd*2,0,1))*(1-ss(N[:,2],.62,.88)))*(1-ss(y,1.17,1.24)*ss(x,.13,.19)*(1-np.clip(hd*2,0,1)))      # (어깨 위는 하얗게 비친 가장자리라 덜 쓴다)
        if nm=='rear': c=np.where(hd>.4,1.0,np.maximum(ss(-z,.16,.30),np.clip(arm+leg,0,1)))*(1-.7*foot)      # (몸통은 엉덩이만: 등은 위 사진이 똑바로 본다)
        if nm=='above': c=ss(y,.55,.75)*(1-arm*.35)*(1-hand)*(1-(hd>.4)*ss(z,.72,.88))+foot*1.1*(y<.35); c*=1-arm*ss(-y,-1.15,-.95); c*=1-ss(z,.48,.60)*(1-np.clip(hd*2,0,1))      # (목과 어깨 사이의 틈으로 바닥이 보이는 자리)
        if nm=='below': c=(1-ss(z,.70,.80))*(1-arm)*(1-.9*ss(N[:,1],-.80,-.55)*ss(z,.10,.35))*(1-.75*leg*ss(z,-.05,-.20))*np.where(hand>.5,0,1)+hand*.5; c=np.where(foot>.5,1.6*ss(-N[:,1],.05,.45),c)*np.where(L==HAP,.3,1)
        if nm=='side': shade=(.80*inn*leg*(N[:,0]<.15)).astype(np.float32)      # (다리 안쪽은 바깥보다 어둡다)
        w=(c*see*f**1.5*rast.samp(ok.astype(np.float32),uv)[:,0]*skin).astype(np.float32); a,l=np.log(lin(rast.samp(im,uv))),np.log(lin(rast.samp(lo,uv))); D[nm]=[a-l,l-shade[:,None] if nm=='side' else l,w]; b0=np.bincount(nk0,w,len(MV))/np.maximum(cnt,1); dd=feather(MV,MF,(b0>.03)|(cnt==0)); g=(dd[nk]*wk).sum(1); D[nm].append((w*ss(g,.002,.056)+1e-4*w).astype(np.float32)); D[nm].append((w*ss(g,.001,.016)+1e-4*w).astype(np.float32)); say(nm,'쓰이는 칸 %.2f'%((w>.05).mean()))
        if nm=='side': flank=(im,lo)
        if nm=='below': sole=(im,lo)
    # 빛: 위에서 오는 부드러운 빛만 조금 지운다
    for nm,k in (('side',.20),('front',.12),('rear',.14),('above',.0),('below',.0)): D[nm][1]=D[nm][1]-(k*np.clip(N[:,1],-1,1)).astype(np.float32)[:,None]
    for nm in NM[1:]:
        k=(D['side'][2]>.06)&(D[nm][2]>.06)&~inn; q=np.median(D[nm][1][k]-D['side'][1][k],0) if k.sum()>500 else np.zeros(3); print(nm,'겹친 칸',k.sum(),'색 차이',np.round(q,2)); D[nm][1]=D[nm][1]-np.clip(q,-.5,.5).astype(np.float32)*{'front':.7,'rear':.9,'above':.9,'below':.8}[nm]
    A=np.stack([D[k][2] for k in NM],1); w2=np.stack([D[k][3] for k in NM],1)**2; w6=np.stack([D[k][4] for k in NM],1).astype(np.float64)**6; dl=w2.sum(1); dh=w6.sum(1); best=A.max(1); lo=sum(D[k][1]*w2[:,i:i+1] for i,k in enumerate(NM))/np.maximum(dl,1e-13)[:,None]; hi=(sum(D[k][0]*w6[:,i:i+1] for i,k in enumerate(NM))/np.maximum(dh,1e-60)[:,None]).astype(np.float32); say('섞기')
    # ---- 안 보이는 곳의 색: 겉면을 따라 번지게(가운데 메시의 점에서 풀고) 부위의 밑그림 쪽으로 조금 끌리게
    med=lambda k: np.median(lo[k&(best>.35)],0); furA=med((arm>.7)); furL=med((leg>.7)&(L==LEO)); hide=med((L==TOR)&(z>.2)&(z<.6)&(N[:,1]<-.3)); fHand=med(L==HAB); print('팔·다리·가슴·손(선형, BGR)',*[np.round(np.exp(q),3) for q in (furA,furL,hide,fHand)])
    MN=rast.normals(MV,MF); mm=VW.member(MW); pr=hide+mm[:,:1]*(furA-hide)+mm[:,1:2]*(furL-hide)+(mm[:,2:3]+mm[:,3:4])*(fHand-hide)
    cnf=np.clip((best-.05)/.25,0,1); s=np.bincount(nk[:,0],cnf*skin,len(MV)); u=np.stack([np.bincount(nk[:,0],cnf*skin*lo[:,c],len(MV)) for c in range(3)],1)/np.maximum(s,1e-9)[:,None]; Lc,Ar=WT.cotan(MV,MF); C_=Lc.tocoo(); G=sp.coo_matrix((-np.abs(C_.data)*(C_.row!=C_.col),(C_.row,C_.col)),C_.shape).tocsr(); G=sp.diags(-np.asarray(G.sum(1)).ravel())+G; cf=np.clip(s/2.0,0,1); sv=sl.splu((sp.diags(Ar*(cf*8.0+.02))+G*.030**2).tocsc()); fill=np.stack([sv.solve(Ar*(cf*8.0*np.nan_to_num(u[:,c])+.02*pr[:,c])) for c in range(3)],1); fz=(fill[nk]*wk[...,None]).sum(1); q=(ss(best,.04,.30)*skin)[:,None]; lo=np.where(q>0,lo,0)*q+fz*(1-q); say('번짐')
    g=np.maximum(np.exp(-(((np.abs(x)-.115)/.085)**2+((y-.565)/.075)**2+((z-.06)/.15)**2)*.5),np.exp(-(((np.abs(x)-.12)/.060)**2+((y-.535)/.075)**2+((z+.17)/.09)**2)*.5))[:,None]; g=np.clip(g*1.6,0,1); lo=lo*(1-g)+np.minimum(lo,np.log(lin(np.array([25,26,27.]))))*g      # 두 허벅지와 배가 만나는 자리는 짙다
    k=(np.exp(-((y-B.lipy(x,z)+.0065)/.0062)**2)*(hd>.4)*ss(z,1.02,1.05))[:,None]; lo=lo-.42*k      # 아랫입술은 위를 보고 있어 게임의 빛을 더 받는다
    k=(np.exp(-(((np.abs(x)-.285)/.075)**2+((y-1.305)/.050)**2+((z-.665)/.075)**2)*.5)*(1-np.clip(hd*2,0,1)))[:,None]; k=np.clip(k*1.5,0,1); lo=lo*(1-k)+np.minimum(lo,furA+.42)*k      # 목 옆의 어깨 위(사진의 하얀 테두리가 묻은 자리)
    k=(hd>.4)*ss(y,1.375,1.43)*ss(z,.80,.90); q=(k>.9)&(D['side'][2]>.25)&(y>1.45); rust=np.median(D['side'][1][q],0); lum=lambda c: c@np.array([.114,.587,.299],np.float32); over=np.maximum(lum(lo)-lum(rust)-.06,0); c0=lo-lum(lo)[:,None]; pull=np.clip(over*2.2,0,.75); lo=lo+(-.72*over[:,None]+pull[:,None]*(rust-lum(rust)-c0))*k[:,None]; print('정수리의 색',np.round(np.exp(rust),3))      # 앞 사진의 정수리는 뒤에서 온 빛에 하얗게 떠 있다: 옆 사진의 붉은 갈색으로(더 어두운 줄무늬는 그대로)
    k=((hd>.4)*np.exp(-(((np.abs(x)-.112)/.032)**2+((y-1.376)/.020)**2+((z-1.03)/.055)**2)*.5))[:,None]; k=np.clip(k*1.6,0,1); lo=lo*(1-k)+np.minimum(lo,np.log(lin(np.array([74,75,76.]))))*k      # 눈썹 끝(앞 사진에서 빛이 되비친 자리)
    # ---- 결: 보이지 않는 곳은 옆구리의 털결을 세 방향에서, 맨살(손바닥)은 발바닥의 살결을
    lg=lambda q,box: (np.log(lin(q[0]))-np.log(lin(q[1])))[box[1]:box[3],box[0]:box[2]]; an=np.abs(N)**5; an/=an.sum(1,keepdims=True); an/=np.sqrt((an**2).sum(1,keepdims=True))
    def wrap(tex,k): f=lambda a,b: rast.samp(np.pad(tex,((0,1),(0,1),(0,0)),'wrap'),np.c_[(a/k)%1024,(b/k)%1024]); return f(z,-y)*an[:,:1]+f(z+.31,x+.17)*an[:,1:2]+f(x+.4,-y+.2)*an[:,2:]
    fur=wrap(spot(lg(flank,(1010,560,1230,700))),K); arms=wrap(spot(lg(flank,(700,420,850,640)),seed=8,p=110),K); ak=np.clip(arm+0*leg,0,1)[:,None]; don=(fur*(1-ak)+arms*ak); don=np.where(don>0,don*.60,don*.80); h=ss(best,.10,.34)[:,None]; hi=np.where(h>0,hi,0)*h+don*(1-h)
    q=L==HAP; g=q&(best<.3); leather=wrap(spot(lg(sole,(1530,190,1640,300)),seed=9,p=64),.62*K); palm=np.median(lo[(L==FOB)&(best>.4)],0)*.55+fHand*.45; fing=ss(Wt[:,[IX[b] for b in ('f1a_l','f2a_l','f3a_l','f4a_l','f1b_l','f2b_l','f3b_l','f4b_l','t2_l')]].sum(1),.3,.8); k=((1-ss(best,.10,.34))*np.maximum((L==HAP)*ss(hand,.35,.85),fing))[:,None]; lo=lo*(1-k)+palm*k; hi=hi*(1-k)+leather*k; say('결')
    # ---- 귀의 뒤, 입 안, 구멍 속
    q=np.where(L==MO)[0]; f0=-B.full(P[q].astype(float),False); dp=1-ss(z[q],1.00,1.11); up=y[q]>B.lipy(x[q],z[q]); ru=np.where(up,np.sin(z[q]*560+np.abs(x[q])*150)*.13*ss(z[q],1.03,1.07),0); lp=1-ss(f0,.007,.014); lo[q]=(np.log([.105,.095,.250])*(1-dp[:,None])+np.log([.010,.008,.030])*dp[:,None]+ru[:,None])*(1-lp[:,None])+np.log([.020,.018,.024])*lp[:,None]; hi[q]=0
    q=np.where((hd>.4)&(L!=MO)&(((np.abs(x)<.062)&(y>1.185)&(y<1.262)&(z>1.045))|(np.linalg.norm(P-B.eye_c(),axis=1)<.046)))[0]; k=-B.full(P[q].astype(float),False,False); ho=ss(k,.0026,.0075)[:,None]      # (구멍이 없는 얼굴에서 얼마나 깊은지)
    lo[q]=lo[q]*(1-ho)+np.log([.0075,.0065,.0080])*ho; hi[q]*=1-.8*ho
    Lb,Ea,Et=B.eye_ang(P[q].astype(float)); Eu,Ed=B.lid_edge(Ea); r0=B.EYE['r']; k=ss(-(Lb-r0-.0016),0,.0010)*(np.abs(Ea)<80); lo[q]=lo[q]*(1-k[:,None])+np.log([.012,.010,.016])*k[:,None]; hi[q]*=1-k[:,None]      # 눈알에 닿는 안쪽과 가장자리는 젖고 어둡다
    j=np.clip((1-ao(P,T['Nh'],MV,MF)-.25)/.60,0,1); lo-=(j*np.where(best>.30,.22,.48))[:,None]; say('그늘')
    C=np.zeros((S,S,3),np.float32); C[m]=np.exp(np.minimum(lo+hi,0)); H=np.zeros((S,S),np.float32); H[m]=hi@np.array([.114,.587,.299],np.float32); BW=np.zeros((S,S),np.float32); BW[m]=best; i=edt(~m,return_distances=False,return_indices=True); C=C[i[0],i[1]]; H=H[i[0],i[1]]; im=(np.clip(C,0,1)**(1/2.2)*255+.5).clip(0,255).astype(np.uint8); import parts; parts.layout(); im=parts.paint(im); cv2.imwrite(W+'coat.png',im); cv2.imwrite(O+'coat.jpg',cv2.resize(im,(1400,1400),interpolation=cv2.INTER_AREA),[1,90]); np.savez(W+'coat_hi.npz',H=H.astype(np.float16),best=BW.astype(np.float16)); say('끝')
if __name__=='__main__': main()
